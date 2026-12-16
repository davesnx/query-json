# Unreleased

- [PERF] **The reader builds only what the query can inspect**: the query is analysed before the input is read. `map(.a.b)`, `.[] | select(.x > 1) | .name`, `map({name, id})`, `length` and `map(.price) | add` skip the rest of the document without allocation. A root `.[] | f`, `map(f)`, `[.[] | f]` or `.` on an array is evaluated one element at a time, so the document is never held in memory. Output, errors and exit codes do not change
- [FIX] **`|=` and `path` follow every element**: `.[].a |= f` changed the first of two equal elements twice and skipped the second, and nested paths such as `.a[].b |= f` or `(.[] | select(.x)) |= f` changed nothing. `path(...)` had the same errors. `.[-1] |= f` changed nothing. A missing key is still skipped, where jq creates it
- [FIX] **`=` and `delete` work on nested paths**: `.a.b = 1`, `.[].a = 1`, `delete(.a.b)` and `delete(.[] | select(.x))` returned their input unchanged. `if`, `first(f)`, `last(f)`, `get_path`, `recurse`, `descend`, type filters such as `numbers`, `as` and functions work inside a path too. `=` creates missing keys, as in jq
- [BREAKING] **`=` and `delete` report a path they cannot follow**: `5 | .a = 1` is now a type error instead of returning `5`. Slices, `limit` and other expressions that are not paths, as in `delete(.[0:2])`, are an error too instead of returning the input. `try` catches both
- [FIX] **`delete_paths` removes the paths of the original input**: `[1,2,3] | delete_paths([[0],[1]])` gives `[3]` (was `[2]`). Negative indexes work
- [FIX] **`get_path` accepts indexes from `range` and `keys`**: `[range(3) as $i | get_path([$i])]` returned the whole array for each index
- [FIX] **An index too large for an integer is out of bounds**: `[1,2] | .[1e30]` returned the first element
- [FIX] **Setting an index past the end of an array** fills the gap with `null`, instead of changing nothing. Adding to an array at an index above 10,000,000 is an error
- [FIX] **`nth(n; f)` stops at the requested result**, so `nth(2; infinite)` returns instead of running forever
- [PERF] **Linear time for `|=`, `path`, `paths(f)`, `transpose`, `. - other`, and `index`, `last_index` and `find_indices` with an array**: they took time proportional to the square of the input. `to_string` no longer allocates a 4 KB buffer per value
- [PERF] **Reading many indexes of one array**, as in `[range(1000) as $i | .[$i]]`, no longer walks the array each time
- [PERF] **`add` and `reduce` no longer copy the result at every step**: `map([.]) | add` and `reduce .[] as $x ([]; . + [$x])` took time proportional to the square of the input. On 40,000 elements they go from about 9 seconds to about 14 milliseconds. Objects and strings gain too
- [PERF] **Repeated object keys share one string**: queries that keep the whole document, such as `sort_by`, run about 6% faster and use about 9% less memory on arrays of similar objects. A document where every key is different reads up to 17% slower
- [FEATURE] **`--stream-output`**: prints each result of a root `.[] | f` as soon as its element is read, instead of after the whole input is valid. The first query error or `halt` ends the run at once; a JSON error found later follows the results already printed
- [BREAKING] **Color output now follows `jq`'s rules**: colored output is on only when stdout is a terminal (or `-C`/`--color` forces it), off when piped/redirected or when `NO_COLOR` is set (`-c`/`--no-color` still forces it off; `-C` wins over `NO_COLOR`)
- [BREAKING] **Empty-needle search now matches `jq`**: `index("")` returns `null` (was `0`); `rindex("")` and `find_indices("")` return `null`/`[]` (previously looped forever)
- [BREAKING CHANGE] **`?` and `try` give no output on a type mismatch**: As in jq, `"x" | .a?`, `1 | .[]?`, `null | .[]?` and `123 | keys?` now give no output instead of `null`. A missing key, a key or an index on `null` (`null | .[0]?`), an index out of bounds and `first?`/`last?` on an empty array still give `null`. An undefined function is no longer hidden: `foo?` and `try foo` now report the error. `.users[].metadata?.preferences?[]?.notifications?.email?` now prints only the matching emails (#62)

## 1.0.0~beta-1

- [FIX] **`pow` requires two arguments**: Bare `pow` no longer silently squares the input — it now produces a helpful error pointing to the correct `pow(x; y)` usage
- [FIX] **Nested `fn` parameter shadowing**: Inner `fn` definitions that reuse an outer parameter name no longer have the outer argument leak into the inner body
- [FIX] **`Int + Int` arithmetic stays `Int`**: Small integer arithmetic no longer unnecessarily promotes to `Int64`; overflow is detected and promotes only when needed
- [FIX] **`fn` without rest expression**: `fn double: . * 2;` no longer errors at EOF, defaults rest to identity
- [FIX] **Multiline error locations**: Error pointers now show the correct line and column for multi-line queries
- [REFACTOR] Replace `Str` regex engine with `Re.Pcre` for native PCRE syntax support
- [FEATURE] **Pattern destructuring in `as` bindings**: `reduce .[] as [$i,$j] (0; . + $i * $j)`, `. as [$a, $b, {c: $c}] | ...`
- [FEATURE] **Regex flags**: `test("abc"; "i")`, `test("a b c"; "ix")` with case-insensitive and extended mode
- [FEATURE] **Named capture groups**: `capture("(?<a>[a-z]+)-(?<n>[0-9]+)")` returns `{"a": "xyzzy", "n": "14"}`
- [FEATURE] **Date functions**: `from_date`, `parse_date(fmt)`, `to_unix`, `to_local_time`, `to_utc`
- [FEATURE] **`sort_by` with multiple keys**: `sort_by(.foo, .bar)` for multi-level sorting
- [FEATURE] **`try` without `catch`**: `[.[]|try .a]` suppresses errors without requiring `catch`
- [FIX] **`?` only catches runtime errors, not user errors**: `.foo?` and `keys?` catch missing keys/type mismatches, but `error("msg")?` correctly propagates user errors
- [FIX] **Division by zero raises a runtime error**: `1 / 0` now raises an error (caught by `?`) instead of producing platform-dependent undefined behavior via `Float.to_int infinity`
- [FIX] **Pretty-printer handles `infinity` and `NaN`**: `Pretty.write_float` now serializes non-finite floats as `null` instead of calling `Float.to_int` on them
- [FIX] **Bare `error()` produces formatted output**: `error("msg")` without `try`/`?` now shows a proper `[user_error]` message instead of a raw OCaml exception
- [FIX] **Bare `recurse`**: `recurse` and `recurse(.foo[])` work correctly
- [REFACTOR] Replace menhir-based parser with hand-written recursive descent parser
- [FIX] **Big_int arithmetic support**: All arithmetic, comparison, and math operations now handle arbitrary-precision integers
- Rename functions for clarity
- Deprecate `..` syntax, use `descend`
- Improve REPL completions
- Update REPL demo
- [FEATURE] **Full Int64 precision for large integers**: Numbers are now stored in the smallest fitting type
  - Small integers (63-bit) use native `int` for fast arithmetic
  - Large integers (64-bit) use `Int64` for values outside native int range
  - Huge integers use arbitrary precision (`zarith`) for values beyond Int64
  - `1152921504606846976 + 1` now correctly returns `1152921504606846977` (jq returns `1152921504606847000`)
  - Removed `Intlit`/`Floatlit`/`Stringlit` variants (string representations no longer needed)
- [BREAKING CHANGE] **Stricter null handling**: Operations on null now error instead of silently propagating
  - `null + 1` errors instead of returning `1`
  - `.missing.key` errors instead of returning `null`
  - Use `?` for optional access: `.missing?`, `.foo.bar?`
- [BREAKING CHANGE] **`group_by` returns an object**: Keys are the grouped values, not nested arrays
- [BREAKING CHANGE] **`keys` preserves insertion order**: Use `keys | sort` if you need sorted keys
- [BREAKING CHANGE] **`unique` preserves insertion order**: Use `unique | sort` if you need sorted unique values
- [BREAKING CHANGE] **`first`/`last`/`min`/`max` error on empty**: Use `first?` for optional access
- [BREAKING CHANGE] **Deprecated functions removed**: Use snake_case versions (`to_string` not `tostring`)
- [BREAKING CHANGE] **`fn` keyword** for user-defined functions (replaces jq's `def`)
  - `fn double: . * 2;`
  - `fn add(x; y): x + y;`
- [BREAKING CHANGE] **Snake_case naming convention** for all functions
  - `to_string`, `to_number` (not `tostring`, `tonumber`)
  - `starts_with`, `ends_with` (not `startswith`, `endswith`)
  - `get_path`, `set_path`, `delete_paths` (not `getpath`, `setpath`, `delpaths`)
  - `find_indices` (not `indices`)
  - `is_nan`, `is_normal`, `is_empty` (not `isnan`, `isnormal`, `isempty`)
- [BREAKING CHANGE] **Clearer function names**
  - `trim_start`, `trim_end` (not `ltrimstr`, `rtrimstr`)
  - `to_uppercase`, `to_lowercase` (not `ascii_upcase`, `ascii_downcase`)
  - `byte_length` (not `utf8bytelength`)
  - `descend` (readable name for `..`)
- [FEATURE] **Optional access on functions**: `?` works on any expression
  - `first?`, `last?`, `keys?` return null instead of error
  - `first?(expr)`, `nth(n; expr)?` for optional generator access
  - `(expr)?` for optional parenthesized expressions
- [FEATURE] **Interactive REPL with autocomplete**: `query-json --repl data.json`
  - Context-aware suggestions based on data type
  - Tab completion for functions and keys
  - Supports stdin input: `cat data.json | query-json --repl`
- [FEATURE] **Built-in function reference**: `query-json --functions [category]`
- [FEATURE] **`--null-input` / `-n` flag**: Run filter with `null` as input, useful for constructing JSON or as a calculator
- [FEATURE] **Helpful error messages** with context, hints, and suggestions
  - Key not found shows available keys and suggests `?`
  - Type mismatch shows expected vs found types
  - Missing argument shows usage and examples
- [FEATURE] Functions added
  - **Traversal**: `descend`, `dive`, `find_all(expr)`, `find_first(expr)`, `paths_to(expr)`
  - **Collection**: `filter(expr)` (alias for `map(select(expr))`), `flat_map(expr)`, `find(expr)`, `some(expr)`, `pluck(expr)`, `partition(expr)`
  - **Predicates**: `is_empty`, `is_blank`
  - **Control flow**: `assert(cond)`, `assert(cond; msg)`, `raise(kind; msg)`
- Remove easy-format dependency
- Add `=` assignment operator (`.a = .b`, `(.a, .b) = expr`)
- Fix `|=` to create paths that don't exist (`.a |= 42` on `null` creates `{"a": 42}`)
- Fix `|=` to take first value when transform produces multiple results
- Add `+=`, `-=`, `*=`, `/=` compound assignment operators
- Add `??=` alternative assignment operator
- Add `foreach expr as $var (init; update; extract)` loop construct
- Add `skip(n; expr)` to skip first n results from generator
- Add `combinations` and `combinations(n)` for cartesian products
- Add `repeat(f)` for infinite repetition until error
- Add `add(expr)` variant that takes expression
- Add `env` object for accessing all environment variables
- Add `$ENV.VAR` syntax for environment variable access
- Add `"\(expr)"` string interpolation syntax
- Add string key access syntax: `.["key"]` and `.["key"]?`
- Improve error messages for unimplemented jq builtins
- Better error surfacing for parser semantic errors

## 0.6.1

- Make sure cmdliner is >= 1.1.0
- Make sure ocaml 5.3.0

## 0.6.0

- [bench] Create a minimum benchmark against jq 1.8
- [cli] Add --raw-output
- [core] **BREAKING:** Requires OCaml 5.0+ (uses effect handlers for control flow)
- [core] Add `try(expr)` and `try(expr; handler)` for error handling
- [core] Add `break` for loop exit (via Break effect)
- [core] Add `limit(n; expr)` to limit generator output
- [core] Add `error(msg)` for custom errors
- [core] Add `halt` / `halt_error(code)` for program termination
- [core] Add `isempty(expr)` to check empty streams
- [core] Add `match(regex)` for pattern matching with captures
- [core] Add `scan(regex)` to find all matches
- [core] Add `capture(regex)` to extract capture groups
- [core] Add `sub(regex; replacement)` for single replacement
- [core] Add `gsub(regex; replacement)` for global replacement
- [core] Add `del(path)` to delete keys/indices
- [core] Add `getpath(path_array)` for path navigation
- [core] Add `setpath(path_array; value)` for path updates
- [core] Add `paths` to enumerate all paths
- [core] Add `paths(filter)` for filtered path enumeration
- [core] Add trig functions: `sin`, `cos`, `tan`, `asin`, `acos`, `atan`
- [core] Add `log`, `log10`, `exp` for logarithms/exponentials
- [core] Add `ceil`, `round` for rounding
- [core] Add `pow` for power operations
- [core] Add `infinite` - infinite generator (use with `limit`!)
- [core] Add `now` for current Unix timestamp
- [core] Support [.[] | {...}]
- [core] Support |=
- [core] Support ?? (alternative operator)
- [core] Add `nan` and `is_nan` functions for NaN handling
- [core] Add `transpose` function for matrix transposition
- [core] Add `flat_map` function for mapping and flattening
- [core] Add `find` function for finding first matching element
- [core] Add `some` function for checking if some elements match a condition
- [core] Add `any(condition)` and `all(condition)` with conditions
- [core] Add `recurse_down` for depth-first recursion
- [core] Add `test(pattern)` for regex pattern matching using Str module
- [core] Add `path(expr)` for JSON pointer path tracking
- [core] Add variable support with `$variable` syntax
- [core] Add full `reduce` with variables: `reduce EXPR as $VAR (INIT; UPDATE)`
- [cli] Remove --kind

## 0.5.52

- Remove melange-webapi
- Make development work in 5.3.0

## 0.5.51

- Enable 32 bits but disable for bytecode

## 0.5.50

- Disable project for 4.13 and 32bits

## 0.5.49

- Update lowerbound for ocaml and menhir

## 0.5.48

- Fix auto publish
- Remove lib app, melange-emit website and output.css from package

## 0.5.42

- Add verbose flag support for deprecation warnings
- Implement type function
- Implement floor function
- Implement sqrt function
- Implement to_number/tonumber with deprecation warning
- Implement to_string/tostring with deprecation warning
- Implement min and max functions
- Implement flatten and flatten(n) functions
- Implement sort, unique, any, and all functions
- Implement starts_with/startswith/startwith and ends_with/endswith/endwith with deprecation warnings
- Implement to_entries and from_entries functions
- Implement contains, explode, and implode functions
- Implement modulo (%) operator
- Implement sort_by, min_by, max_by, and unique_by functions
- Implement index and rindex string functions
- Implement group_by function
- Implement while and until control flow
- Implement recurse with parameters
- Implement walk function
- Add cram tests for deprecation warnings (test/warnings.t)

## 0.5.24

- Fix #36: Implement indexes correctly (https://github.com/davesnx/query-json/issues/36)

## 0.5.23

- Refactor to use Safe.from_string
- Support integers bigger than 63bit
- Functorize Chalk
- Fix loading dependencies
- Remove weird characters from output errors
- Update dependencies
- Put name in dune-project
- Cleanup parser
- Turn all tokens as _case
- More expressive on the ast/compiler
- Update ocamlformat-mlx
- Fix Windows build (disable website build on Windows as mlx isn't supported)
- Specify node running tailwind
- Remove flatten
- Add new builtins
- Add array/obj iterator support
- Add optional expression
- Add new functions and more tests
- Fix range
- Add iterator base
- Remove prerelease, fix deprecation warning
- Slices are now supported
- Refactor iters into matches

## 0.5.13

- Fix: Index can't make out of bounds and crash

## 0.5.12

- Refactor: Rename json to payload and input to json
- Fix: Don't check for the payload until there's a query
- Update documentation and logo
- Web: Finish header and UI improvements
- CI: Enable windows/mac builds
- CI: Disable send to coveralls
- Fix: Remove control characters from error
- Feat: Allow to share URL with query/json
- Fix: Adapt to multiple outputs
- Feat: Add monaco editor
- Feat: Add styled-ppx

## 0.5.10

- Bring query-json closer to jq
- Package return (was pure), bind, lift2 and collect in a Results local module
- Update the README file

## 0.5.9

- Refactor: Rename stuff
- Feat: Add reason -> jsoo -> js -> bs
- Feat: Add www with webpack
- Feat: Add web in BS
- Feat: Improve stdin without kind inline
- Refactor: Move web to Js
- Fix: Remove warnings of shadowing Some
- Feat: Add web executable
- Add more benchmarks
- Setup jsoo with dune

## 0.5.8

- CI: Remove -rf flags from rf
- CI: Fix snapshot folder
- Refactor: Add recurse as a token
- Fix #19
- CI: Enable global cache and dependency cache
- Fix: Remove warnings regarding openness shadowing Some
- Feat: Add key with numbers work fine

## 0.5.7

- Enable Windows build
- Add snapshot test
- Enable e2e in windows under a different invocation of bats

## 0.5.6

- Feat: Add documentation on empty cmd

## 0.5.5

- Feat: Improve messages and fix stdin active waiting

## 0.5.0

- Feat: Add reading from stdin
- Test: Add test coverage with bisect_ppx
- Test: Add stdin test
- Fix: Add a few error messages
- Fix typos in README.md
- Rename to query-json
- Feat: Improve quality of errors
- Feat: Colorized output and --no-color
- Fix: Keys
- Feat: Add error message clean
- Fix: Key optional
- Feat: Support json parsing
- Feat: Add all functions
- Feat: Add all identifier fns
- Feat: Add formatting into errors
- Feat: Improved compiled errors
- Feat: Improved parser/lexer errors
- Add logo

## 0.2.5

- Publish 0.2.5
- Add performance benchmarks
- Improve documentation

## 0.2.0

- CI: Make q available on CI
- Add testing coverage
- Add LICENCE

## 0.1.5

- Distro: Remove extension exe for binary

## 0.1.2

- Initial release
