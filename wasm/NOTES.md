# query-json on Wasocaml: notes on the zarith replacement

## Build and run

```sh
WASOCAML=<wasocaml install prefix> WASOCAML_SRC=<wasocaml checkout> \
BINARYEN=<binaryen bin dir> wasm/build.sh [OUT]        # OUT defaults to _wasm
node OUT/bin/run.mjs OUT/bin/query-json.wasm '.a + 1' '{"a":41}'
node --stack-size=200000 OUT/bin/run.mjs OUT/bin/test.wasm -v    # with ulimit -s unlimited
```

- `build.sh` downloads 14 pinned release archives, checks their sha256, and builds everything without Dune. A fresh build took 206 s.
- `source/` is compiled unchanged. Its ppx (`ppx_deriving.show`, `sedlex.ppx`) runs as a bytecode driver. The script builds that driver with Wasocaml's own `ocamlc` from ppxlib 0.39.0 sources, so the AST matches the compiler. ppxlib needs metaquot for sedlex and ppx_deriving, so the script first builds a metaquot-only driver.
- Dune features that the script replaces by hand:
  - wrapped libraries: an alias module plus `-open`;
  - generated files: `ocaml_common.ml`, `ocaml_shadow.ml`, `ast_pattern_generated.ml`, `ast_builder_generated.ml`, `GenShims_.ml` and `zarith_version.ml`;
  - ppxlib's two source preprocessors;
  - the one `#if` in `ppx_deriving.cppo.ml`, kept in its OCaml ≥ 5.3 branch;
  - `callsite_loc.412.ml` in Alcotest.
- Module order comes from `ocamldep -modules` and `tsort`, not `ocamldep -sort`. sedlex's `utf8.ml` mentions `Utf8` after `open Sedlexing`, and `-sort` reports that as a cycle. Dune ignores it.
- Alcotest needs `-v`. Without it, Alcotest writes logs to files, and Wasocaml has no file system.

## Files

| File | Role |
| --- | --- |
| `zarith/caml_z.wat` | Wasm glue: the `ml_z_*` exports, conversions, exceptions. |
| `zarith/caml_z.mjs` | The arithmetic, on JavaScript `BigInt`. |
| `unix/unix.wat`, `unix/unix.mjs` | 5 real `unix` functions, 3 harmless ones, 130 that raise. |
| `alcotest/alcotest.wat` | Alcotest's C stubs, plus `caml_sys_getcwd`. |
| `patch-runtime.mjs` | The link-time hack: writes a copy of the runtime with the fragments in it. |
| `run.mjs` | Node host: Wasocaml's `host.mjs` plus the JavaScript of the replacements. |
| `main.ml` | A small `query-json QUERY JSON` program around `Core.run`. |

## The link-time hack

Wasocaml links `runtime.wat`, `imports.wat` and the program with `wasm-merge`. It rejects any import that is not from `js_runtime`. There is no way to add functions, so `patch-runtime.mjs` writes `OUT/runtime/`. That folder symlinks the standard library and holds a patched `imports.wat`. Linking runs with `OCAMLLIB=OUT/runtime`. The patch does four things:

1. **Declarations.** It moves the fragments' `(type …)` and `(import …)` lines before the first import of `imports.wat`. In the text format, imports must precede definitions.
2. **Definitions.** It appends everything else at the end of the module. Fragments use the runtime's private names: `$String`, `$Int32`, `$Int64`, `$Float`, `$Gen_block`, `$Array`, `$int`, `$float`, `$int_field`, `$string_to_memory`, `$of_memory`, `$caml_raise`, `$caml_invalid_argument`, `$caml_failwith`, `$unsupported`, `$named_values`, `$Named`, `$string_eq` and `$unit`.
3. **Overrides.** If a fragment exports a name that `imports.wat` already exports, the patch removes the old export. This is needed for `caml_sys_getcwd`, which raises in the runtime, but Alcotest calls it even with `-v`. The patch rejects two fragments that export the same name.
4. **Custom operations.** `--custom '$Z' '$z_compare' '$z_hash'` adds three hooks to the runtime (see below). Each anchor must occur exactly once, or the patch fails.

A missing function is already a link error:

```
Error: The Wasm runtime has no definition of these functions:
       imports.ml_z_fac
```

## How values cross between Wasm and JavaScript

| OCaml value | In Wasm | Passed to JavaScript as |
| --- | --- | --- |
| `int` | `i31ref`, 31 bits | `i32`, so a JavaScript number (`$int` unboxes it) |
| small `Z.t` (fits 31 bits) | `i31ref`, as in zarith | converted to a `BigInt` by `z_of_int` before each call |
| big `Z.t` | `(struct (field externref))`, named `$Z`, holding a `BigInt` | the `externref`, so the `BigInt` itself |
| `int64` | `$Int64` struct | `i64`, which the JS API turns into a `BigInt` |
| `int32`, `nativeint` | `$Int32` struct (`nativeint` is 32 bits) | `i32` |
| `float` | `$Float` struct | `f64` |
| `bool` | `i31ref` 0 or 1 | `i32`; results are wrapped with `ref.i31` |
| `string` | `$String` (`array i8`) | copied to linear memory at offset 0, then passed as a length; JavaScript reads bytes |
| string result | — | JavaScript writes bytes at offset 0, returns the length, and Wasm copies them out with `$of_memory` |
| tuples, records (`div_rem`, `Unix.tm`) | `$Gen_block` with tag 0 in slot 0 | built on the Wasm side from multiple results; JavaScript returns an array |

Rules that matter:

- **Normal form.** zarith's OCaml code tests `Obj.is_int` and relies on a normal form: a value that fits an `int` is never boxed. With Wasocaml, `int` has 31 bits, so values in [-2^30, 2^30) must be `i31ref`. Every JavaScript result goes through `z(x)`, which returns `[1, n, null]` for small values and `[0, 0, x]` for big ones. `$z_out` builds the `i31ref` or the `$Z`.
- **A value can be big in Wasm but small in native.** Values in [2^30, 2^62) are custom blocks in Wasm and ints in native code. zarith's OCaml code is written against `Sys.word_size` and `max_int`, so it works unchanged. Only `ml_z_mul_overflows` needed a 31-bit version, written in Wasm with `i64.mul`.
- **The custom-block tag comes free.** The runtime's `$tag` returns 255 for any type it does not know, so `$Z` is a custom block for `Obj.tag`, compare and hash.
- **Results are multi-value.** A JavaScript function returns an array. The `(result i32 i32 externref)` import type turns it into Wasm values. The glue is mostly `(return_call $z_out (call $js_z_add (call $z_in a) (call $z_in b)))`.

## How a JavaScript function raises an OCaml exception

Wasocaml uses `Multi_return` exceptions: `$caml_raise` sets a pending flag and returns. A JavaScript `throw` would not be an OCaml exception, and nothing in OCaml could catch it. So JavaScript returns a kind code in the first result, and `$z_out` raises:

| Kind | Meaning | How Wasm raises it |
| --- | --- | --- |
| 0 / 1 | big / small result | no raise |
| 2 | `Division_by_zero` | imports the runtime global `caml_exn_Division_by_zero` and calls `$caml_raise` |
| 3 | `Z.Overflow` | looks up the named value `"ml_z_overflow"`, which `z.ml` registers with `Callback.register_exception`, then calls `$caml_raise` |
| 4 | `Invalid_argument msg` | JavaScript writes `msg` to memory; `$caml_invalid_argument` |
| 5 | `Failure msg` | as above, with `$caml_failwith` |
| 6 | string result | not an exception; the string is in memory |

- The overflow lookup walks `$named_values` itself. The runtime's `caml_named_value` export has no `$name`, so the fragment cannot call it.
- Conversions to `int32` and `int64` return `(ok, value)`, and `$z_int32` and `$z_int64` raise `Overflow`.
- The messages are zarith's, for example `Z.of_substring_base: invalid digit` and `Z.shift_left: count argument must be positive`.

## Custom compare and hash

In C, `ml_z_init` registers custom operations: compare, `compare_ext` for an int against a custom block, and hash. Wasocaml's runtime picks compare and hash by type tests in `$compare_custom`, `$compare_val` and `$custom_hash`. `ml_z_init` is a no-op, and `patch-runtime.mjs --custom TYPE COMPARE HASH` inserts three hooks:

1. **`$compare_custom`.** For two `$Z` values, call `$z_compare`. A `$Z` against another custom type returns 1 or -1, as native does by comparing the identifiers (`"_z"` sorts after `"_i"`, `"_j"` and `"_n"`).
2. **`$compare_val`.** Before the "an `i31` is less than any block" branch, an `i31` against a `$Z` calls `$z_compare`. This is native's `compare_ext`. Without it, `compare (Z.of_int 5) (Z.neg big)` returns -1 instead of 1.
3. **`$custom_hash`.** A `$Z` calls `$z_hash`.

`$z_hash` matches native 64-bit hashing bit for bit. On Wasm, values in [2^30, 2^62) are custom blocks, but native code hashes them as ints. For those, JavaScript computes `caml_hash_mix_intnat`'s `n` from `2x+1`. For bigger values, it mixes 64-bit limbs as `ml_z_custom_hash` does, then adds 1 if negative. In both cases the runtime then does the same single `mix` and `num--` that native `caml_hash` does. The test program printed the same `Hashtbl.hash` as native for 9007199254740991, 2^62, -2^62-1, 10^20, -10^20, 12345 and a tuple.

## Coverage

- **zarith.** 58 of zarith's 82 externals are provided. The other 24 give the link error above: `bin`, `congruent`, `fac`, `fac2`, `facM`, `fib`, `gcdext_intern`, `invert`, `jacobi`, `kronecker`, `legendre`, `lucnum`, `nextprime`, `of_bits`, `perfect_power`, `perfect_square`, `powm`, `powm_sec`, `primorial`, `probab_prime`, `remove`, `rootrem`, `sqrt_rem` and `to_bits`.
- **unix.** These have real implementations: `environment`, `gettimeofday_unboxed`, `gmtime`, `localtime` and `mktime`. Three more are harmless:
  - `time_unboxed`;
  - `isatty`, which returns false;
  - `inet_addr_of_string`, which returns its argument. Startup calls it four times, from the `unix` module block.

  The 130 others, including `caml_channel_descriptor` and `caml_sys_unsafe_getenv`, raise `Failure "primitive not supported in Wasm"`. Startup code keeps the whole `unix` block alive, and so do Alcotest's `include Unix` and `unix.cmxa`'s `-linkall`. So each of these functions needs a definition.
- **Alcotest.** `alcotest_before_test` and `alcotest_after_test` do nothing. `ocaml_alcotest_get_terminal_dimensions` returns `None`. `caml_sys_getcwd` returns `"/"`.

## What this build found outside zarith

- **`Stack_overflow` is not an OCaml exception.** Deep recursion ends the program with JavaScript's `RangeError: Maximum call stack size exceeded`, and `try … with Stack_overflow` cannot catch it.
  - Reproduction, with `wasm/test/main_node.mjs`: on default Node it prints `depth 10000` for 10000 and `RangeError` for 100000. With `ulimit -s unlimited` and `node --stack-size=200000`, it prints `depth 1000000` for 1000000.

    ```ocaml
    let rec depth n = if n = 0 then 0 else 1 + depth (n - 1)

    let () =
      match depth (int_of_string Sys.argv.(1)) with
      | d -> Printf.printf "depth %d\n" d
      | exception Stack_overflow -> print_endline "Stack_overflow"
    ```

  - `source/test`'s `deep_nesting` (depth 10,000) aborts the run without those settings. `run.mjs` passes `--stack-size` to `--wasm-stack-switching-stack-size`, as `main_node.mjs` does, because `test.wasm` runs on a JSPI stack.
- **query-json assumed 63-bit `int` in four places.** zarith was not involved in any of them. This branch fixes them in `source/`, so Wasm output now matches native output for these cases:
  - `Write.write_float` printed an integral float with `Float.to_int`. So `7 / 3 * 3e9` printed `557549056` in Wasm, `pow(2; 40)` printed 0, and `9007199254740993 + pow(2; 0.5)` printed 2. It now uses `Float.to_int` only when the float fits in `int`, and `%.0f` otherwise. Native output changes only for floats of magnitude 2^62 or more, which used to print wrapped values: `pow(2; 64)` printed 0 and now prints `18446744073709551616`.
  - `Decimal`'s fast path parsed up to 18 digits into an `int`. So `9007199254740993 + 1.4142135623730951` lost the fraction digits beyond 31 bits. The limit is now one less than the digit count of `max_int`: 18 on native, 9 on Wasocaml.
  - `range` counted with `int`, so `[limit(3; range(1073741822; 1073741830))]` printed `[]`. It now counts with `int64`, which it already yielded. `limit` clamps an `Int64` or `Float` count to the `int` range.
  - `Fixtures.ml:50` wrote `` `Int 9007199254740991 ``, which became -1 on Wasocaml. The fixture now picks `Int` or `Int64` the way `Read.ml` does.

## Open questions for link-time replacement files

1. **ABI for Wasm fragments.** These fragments are spliced into `imports.wat` and use about 20 of its private names. A real feature needs a documented set of types and helpers, or separate modules that import them under stable export names.
2. **Where the JavaScript lives.** `run.mjs` merges `zarith(...)` and `unix(...)` into `js_runtime` by hand. A replacement needs a way to ship its `.mjs` with the `.wasm` so that the host loads it: a manifest, or one import module per replacement instead of the shared `js_runtime`.
3. **Custom blocks.** The runtime needs a registry from type to compare, compare_ext and hash, instead of fixed `ref.test` chains. GC types are structural, so a replacement type must not be equal to another module's type by accident. `(struct (field externref))` is unique today only by luck.
4. **Exceptions from JavaScript.** Should the kind-code convention become the standard? The alternative is to let JavaScript throw and have glue catch the throw and convert it, which needs exception handling and does not fit `Multi_return`.
5. **Strings and memory.** Offset 0 of one shared memory is not reentrant, and copying costs O(n) both ways. Options: pass `$String` with exported accessors, or use JS string builtins.
6. **Overrides.** May a replacement replace a function that the runtime defines, as `caml_sys_getcwd` does here? If so, how is that made visible?
7. **Type checking.** The compiler's import type for each primitive is known at link time. Mismatches, for example `_unboxed` variants returning `f64`, should be reported with the primitive's name, not as a `wasm-merge` failure.
8. **Startup-reachable primitives.** One `inet_addr_of_string` call at startup forces 138 `unix` definitions. Either `unix` should compute those constants lazily, or the linker could accept a "raise if called" default for one library.
