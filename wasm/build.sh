#!/usr/bin/env bash
set -euo pipefail

if [ -z "${WASOCAML:-}" ] || [ -z "${WASOCAML_SRC:-}" ]; then
  echo "usage: WASOCAML=<install prefix> WASOCAML_SRC=<checkout> [BINARYEN=<bin dir>] $0 [OUT]" >&2
  exit 2
fi

HERE=$(cd "$(dirname "$0")" && pwd)
ROOT=$(dirname "$HERE")
OUT=$(mkdir -p "${1:-$ROOT/_wasm}" && cd "${1:-$ROOT/_wasm}" && pwd)
export PATH="$WASOCAML/bin:${BINARYEN:+$BINARYEN:}$PATH"
export OCAMLLIB="$WASOCAML/lib/ocaml"
unset OCAMLPATH OCAMLPARAM CAML_LD_LIBRARY_PATH
STDLIB=$OCAMLLIB
OCAML_VERSION=$(ocamlc.opt -version)

DEPS="
zarith 1.14 https://github.com/ocaml/Zarith/archive/release-1.14.tar.gz 5db9dcbd939153942a08581fabd846d0f3f2b8c67fe68b855127e0472d4d1859
re 1.14.0 https://github.com/ocaml/ocaml-re/archive/refs/tags/1.14.0.tar.gz e32eb4c6f319ff74241da9e1b00032f990241347271baf3adb468faaaa616147
gen 1.1 https://github.com/c-cube/gen/archive/v1.1.tar.gz 6893bf156bbaa4254ec5ec2ea5fe539030f2395bc5cd83ccb8fe3930cff89cb0
sedlex 3.8.1 https://github.com/ocaml-community/sedlex/releases/download/v3.8.1/sedlex-3.8.1.tbz b8efae9d2a9a39c2ca2c43a2684f3fb686a8775329f7f9b07c3e3d8a2b7682d6
ppx_deriving 6.2.0 https://github.com/ocaml-ppx/ppx_deriving/releases/download/6.2.0/ppx_deriving-6.2.0.tbz 93fd48d5ac52bb0d0eda8d4fb7037808be57dafc5981db4e662eb916c70df9b1
ppxlib 0.39.0 https://github.com/ocaml-ppx/ppxlib/releases/download/0.39.0/ppxlib-0.39.0.tbz 441a2814dbac3f5dc0c8dcefca263548e9b4d6dda1ef2990ce6a4999e108be3c
sexplib0 v0.17.0 https://github.com/janestreet/sexplib0/archive/refs/tags/v0.17.0.tar.gz 5b0910b5dab8ec63633be5dbf92a3e4863d415d803cad9dddf99dba43ce7498b
ppx_derivers 1.2.1 https://github.com/ocaml-ppx/ppx_derivers/archive/1.2.1.tar.gz b6595ee187dea792b31fc54a0e1524ab1e48bc6068d3066c45215a138cc73b95
ocaml-compiler-libs v0.17.0 https://github.com/janestreet/ocaml-compiler-libs/archive/refs/tags/v0.17.0.tar.gz 9b9644d7351db699e57ddba7c767bb4153e6e988ccf45ead2fb238a3bd75cdc7
alcotest 1.9.1 https://github.com/mirage/alcotest/releases/download/1.9.1/alcotest-1.9.1.tbz 1e29c3b41d4329062105b723dfda3aff86b8cef5e7c7500d0e491fc5fd78e482
astring 0.8.5 https://erratique.ch/software/astring/releases/astring-0.8.5.tbz 865692630c07c3ab87c66cdfc2734c0fdfc9c34a57f8e89ffec7c7d15e7a70fa
cmdliner 2.1.1 https://erratique.ch/software/cmdliner/releases/cmdliner-2.1.1.tbz 05b938d1def4f54c478178f1982822834510431ed98f2ac67cb4d90aa120d6b6
fmt 0.11.0 https://erratique.ch/software/fmt/releases/fmt-0.11.0.tbz 857cfd47a54b52429cd9b3e2665e44173cd1bd3b435bece7172f984ad5376a1b
uutf 1.0.4 https://erratique.ch/software/uutf/releases/uutf-1.0.4.tbz a7a578e6af9149a8894e18e3b4759c8565937a69c6c9ace7a30bbf0484619ca8
"

sha256() {
  if command -v sha256sum > /dev/null; then sha256sum "$1"; else shasum -a 256 "$1"; fi | cut -d' ' -f1
}

fetch() {
  local name=$1 version=$2 url=$3 sum=$4
  local archive="$OUT/downloads/$name-$version.${url##*.}"
  mkdir -p "$OUT/downloads" "$OUT/src"
  if [ ! -f "$archive" ] || [ "$(sha256 "$archive")" != "$sum" ]; then
    curl -sSfL --retry 3 -o "$archive.part" "$url"
    if [ "$(sha256 "$archive.part")" != "$sum" ]; then
      echo "checksum mismatch for $url" >&2
      exit 1
    fi
    mv "$archive.part" "$archive"
  fi
  if [ ! -f "$OUT/src/$name/.version" ] || [ "$(cat "$OUT/src/$name/.version")" != "$version $sum" ]; then
    mkdir -p "$OUT/src/$name.new"
    tar xf "$archive" -C "$OUT/src/$name.new" --strip-components=1
    if [ -e "$OUT/src/$name" ]; then mv "$OUT/src/$name" "$OUT/src/$name.old.$$"; fi
    mv "$OUT/src/$name.new" "$OUT/src/$name"
    echo "$version $sum" > "$OUT/src/$name/.version"
  fi
}

while read -r name version url sum; do
  [ -n "$name" ] && fetch "$name" "$version" "$url" "$sum"
done <<< "$DEPS"
SRC=$OUT/src

dependency_order() {
  awk -F": *" '
    function module_of(f) { sub(/\.mli?$/, "", f); return toupper(substr(f, 1, 1)) substr(f, 2) }
    { deps[$1] = $2; files[module_of($1), ($1 ~ /\.mli$/) ? "mli" : "ml"] = $1 }
    END {
      for (f in deps) {
        print f, f
        self = module_of(f)
        if (f ~ /\.ml$/ && (self, "mli") in files) print files[self, "mli"], f
        n = split(deps[f], ms, " ")
        for (i = 1; i <= n; i++) {
          if (ms[i] == self) continue
          if ((ms[i], "mli") in files) print files[ms[i], "mli"], f
          if ((ms[i], "ml") in files && (f ~ /\.ml$/ || !((ms[i], "mli") in files))) print files[ms[i], "ml"], f
        }
      }
    }' | tsort
}

capitalize() { echo "$(echo "${1:0:1}" | tr a-z A-Z)${1:1}"; }
uncapitalize() { echo "$(echo "${1:0:1}" | tr A-Z a-z)${1:1}"; }

lib() {
  local kind=$1 name=$2 wrap=$3 deps=$4 flags=$5
  shift 5
  local dir="$OUT/$kind/$name" comp obj ext
  if [ "$kind" = byte ]; then comp=ocamlc.opt obj=cmo ext=cma; else comp="ocamlopt.opt -O3" obj=cmx ext=cmxa; fi
  mkdir -p "$dir/src"
  rm -f "$dir"/src/*
  local file
  for file in "$@"; do
    if [ -n "${PRE:-}" ]; then $PRE "$file" > "$dir/src/$(basename "$file")"; else cp "$file" "$dir/src/"; fi
  done
  local includes="-I $dir" dep
  for dep in $deps; do includes="$includes -I $OUT/$kind/$dep"; done
  local open="" objs="" main="" alias=""
  if [ "$wrap" != - ]; then
    local w; w=$(uncapitalize "$wrap")
    local m
    for file in "$dir"/src/*.ml; do
      m=$(uncapitalize "$(basename "$file" .ml)")
      [ "$m" = "$w" ] && main=$m
    done
    if [ -n "$main" ]; then alias="${w}__"; else alias=$w; fi
    : > "$dir/$alias.ml"
    for file in "$dir"/src/*.ml; do
      m=$(capitalize "$(basename "$file" .ml)")
      [ "$(uncapitalize "$m")" = "$main" ] || echo "module $m = ${wrap}__$m" >> "$dir/$alias.ml"
    done
    (cd "$dir" && $comp -w -a -no-alias-deps -w -49 -c "$alias.ml")
    open="-open $(capitalize "$alias")"
    objs="$alias.$obj"
  fi
  local order target base ppx="" next=""
  for file in $flags; do
    [ "$next" = ppx ] && ppx="-ppx $file"
    next=""; [ "$file" = -ppx ] && next=ppx
  done
  order=$(cd "$dir/src" && ocamldep.opt $ppx -modules $(ls *.ml *.mli 2>/dev/null) | dependency_order)
  for file in $order; do
    base=$(basename "$file"); base=${base%.*}
    target=$base
    if [ "$wrap" != - ]; then
      if [ "$(uncapitalize "$base")" = "$main" ]; then target=$main; else target="$(uncapitalize "$wrap")__$(capitalize "$base")"; fi
    fi
    cp "$dir/src/$file" "$dir/$target.${file##*.}"
    (cd "$dir" && $comp -w -a $includes $open $flags -c "$target.${file##*.}")
    [ "${file##*.}" = ml ] && objs="$objs $target.$obj"
  done
  (cd "$dir" && $comp -a $objs -o "$name.$ext")
  echo "built $kind/$name"
}

byte_includes() {
  local dep out=""
  for dep in "$@"; do out="$out -I $OUT/byte/$dep"; done
  echo "$out"
}

PPXLIB=$SRC/ppxlib
CL="-I +compiler-libs"

mkdir -p "$OUT/tools"
ocamllex.opt -q "$PPXLIB/astlib/pp/pp_rewrite.mll" -o "$OUT/tools/astlib_pp_rewrite.ml"
(cd "$OUT/tools" && cp "$PPXLIB/astlib/pp/pp.ml" astlib_pp.ml && cp astlib_pp_rewrite.ml pp_rewrite.ml \
  && ocamlc.opt -w -a pp_rewrite.ml astlib_pp.ml -o astlib_pp.byte)
mkdir -p "$OUT/tools/ast_pp"
cp "$PPXLIB/ast/supported_version/supported_version.ml"* "$PPXLIB/ast/pp/pp.ml" "$OUT/tools/ast_pp/"
ocamllex.opt -q "$PPXLIB/ast/pp/pp_rewrite.mll" -o "$OUT/tools/ast_pp/pp_rewrite.ml"
(cd "$OUT/tools/ast_pp" && ocamlc.opt -w -a supported_version.mli supported_version.ml pp_rewrite.ml pp.ml -o ../ast_pp.byte)

lib byte sexplib0 Sexplib0 "" "" "$SRC"/sexplib0/src/*.ml "$SRC"/sexplib0/src/*.mli
lib byte ppx_derivers - "" "" "$SRC"/ppx_derivers/src/ppx_derivers.ml*
lib byte read_cma Read_cma "" "$CL" "$SRC"/ocaml-compiler-libs/src/read_cma/*.ml*
(cd "$OUT/byte/read_cma" && ocamlc.opt -w -a -I . $CL ocamlcommon.cma ocamlbytecomp.cma read_cma.cma \
  "$SRC/ocaml-compiler-libs/src/shadow/gen/gen.ml" -o "$OUT/tools/shadow_gen.byte")
mkdir -p "$OUT/tools/shadow"
"$OUT/tools/shadow_gen.byte" -dir "$STDLIB/compiler-libs" -o "$OUT/tools/shadow/ocaml_shadow.ml"
lib byte ocaml_shadow - "" "$CL -w -49" "$OUT/tools/shadow/ocaml_shadow.ml"
(cd "$OUT/byte/read_cma" && ocamlc.opt -w -a -I . $CL ocamlcommon.cma ocamlbytecomp.cma read_cma.cma \
  "$SRC/ocaml-compiler-libs/src/gen/gen.ml" -o "$OUT/tools/common_gen.byte")
mkdir -p "$OUT/tools/common"
"$OUT/tools/common_gen.byte" -archive "$STDLIB/compiler-libs/ocamlcommon.cma" -o "$OUT/tools/common/ocaml_common.ml"
lib byte ocaml_common - "" "$CL" "$OUT/tools/common/ocaml_common.ml"
lib byte stdppx Stdppx "sexplib0" "" "$PPXLIB/stdppx/stdppx.ml"
lib byte ppxlib_traverse_builtins - "" "" "$PPXLIB/traverse_builtins/ppxlib_traverse_builtins.ml"
lib byte ppxlib_print_diff - "" "" "$PPXLIB"/print-diff/*.ml*
AST_VERSION=$(cd "$OUT/tools" && ocaml "$PPXLIB/astlib/config/gen.ml" "$OCAML_VERSION" && cat ast-version)
PRE="$OUT/tools/astlib_pp.byte $AST_VERSION" lib byte astlib Astlib "ocaml_common" "$CL -w -9" "$PPXLIB"/astlib/*.ml "$PPXLIB"/astlib/*.mli
mkdir -p "$OUT/tools/ast"
cp "$PPXLIB"/ast/*.ml "$PPXLIB"/ast/*.mli "$OUT/tools/ast/"
for f in versions.ml versions.mli; do "$OUT/tools/ast_pp.byte" "$OCAML_VERSION" "$PPXLIB/ast/$f" > "$OUT/tools/ast/$f"; done
lib byte ppxlib_ast Ppxlib_ast "ocaml_common astlib" "$CL" "$OUT"/tools/ast/*.ml "$OUT"/tools/ast/*.mli
mkdir -p "$OUT/tools/gen"
(cd "$OUT/tools/gen" && cp "$PPXLIB"/src/gen/*.ml* . \
  && ocamlc.opt -w -a $CL $(byte_includes sexplib0 stdppx ppxlib_traverse_builtins ocaml_common astlib ppxlib_ast) \
    ocamlcommon.cma ocaml_common.cma sexplib0.cma stdppx.cma ppxlib_traverse_builtins.cma astlib.cma ppxlib_ast.cma \
    import.ml gen_ast_pattern.mli gen_ast_pattern.ml -o ../gen_ast_pattern.byte \
  && ocamlc.opt -w -a $CL $(byte_includes sexplib0 stdppx ppxlib_traverse_builtins ocaml_common astlib ppxlib_ast) \
    ocamlcommon.cma ocaml_common.cma sexplib0.cma stdppx.cma ppxlib_traverse_builtins.cma astlib.cma ppxlib_ast.cma \
    import.ml gen_ast_builder.mli gen_ast_builder.ml -o ../gen_ast_builder.byte \
  && ../gen_ast_pattern.byte "$PPXLIB/ast/ast.ml" > ast_pattern_generated.ml \
  && ../gen_ast_builder.byte "$PPXLIB/ast/ast.ml" > ast_builder_generated.ml)
ocamllex.opt -q "$PPXLIB/src/skip_hash_bang.mll" -o "$OUT/tools/gen/skip_hash_bang.ml"
PPXLIB_DEPS="sexplib0 ppx_derivers ocaml_common ocaml_shadow stdppx ppxlib_traverse_builtins ppxlib_print_diff astlib ppxlib_ast"
lib byte ppxlib Ppxlib "$PPXLIB_DEPS" "$CL" "$PPXLIB"/src/*.ml "$PPXLIB"/src/*.mli \
  "$OUT"/tools/gen/ast_pattern_generated.ml "$OUT"/tools/gen/ast_builder_generated.ml "$OUT"/tools/gen/skip_hash_bang.ml
lib byte ppxlib_metaquot_lifters - "$PPXLIB_DEPS ppxlib" "$CL" "$PPXLIB/metaquot_lifters/ppxlib_metaquot_lifters.ml"
lib byte ppxlib_metaquot - "$PPXLIB_DEPS ppxlib ppxlib_metaquot_lifters" "$CL" "$PPXLIB/metaquot/ppxlib_metaquot.ml"
lib byte ppxlib_runner - "$PPXLIB_DEPS ppxlib" "$CL" "$PPXLIB/runner/ppx_driver_runner.ml"

PPXLIB_ARCHIVES="ocamlcommon.cma ocaml_common.cma sexplib0.cma ppx_derivers.cma ocaml_shadow.cma stdppx.cma ppxlib_traverse_builtins.cma ppxlib_print_diff.cma astlib.cma ppxlib_ast.cma ppxlib.cma"
driver() {
  local output=$1; shift
  local libs="$PPXLIB_DEPS ppxlib $*" archives="" l
  for l in $*; do archives="$archives $l.cma"; done
  ocamlc.opt -w -a $CL $(byte_includes $libs ppxlib_runner) -linkall \
    $PPXLIB_ARCHIVES $archives ppxlib_runner.cma -o "$output"
}
ppx_command() {
  printf '#!/bin/sh\nexec "%s" --as-ppx "$@"\n' "$2" > "$1"
  chmod +x "$1"
}
driver "$OUT/tools/metaquot.byte" ppxlib_metaquot_lifters ppxlib_metaquot
ppx_command "$OUT/tools/metaquot-ppx" "$OUT/tools/metaquot.byte"
METAQUOT="-ppx $OUT/tools/metaquot-ppx"

mkdir -p "$OUT/tools/gen_shims"
(cd "$OUT/tools/gen_shims" && ocaml "$SRC/gen/src/mkshims.ml")
GEN_FILES="$SRC/gen/src/gen.ml $SRC/gen/src/gen.mli $SRC/gen/src/genLabels.ml $SRC/gen/src/genLabels.mli
  $SRC/gen/src/genM.ml $SRC/gen/src/genM.mli $SRC/gen/src/genClone.ml $SRC/gen/src/genClone.mli
  $SRC/gen/src/genMList.ml $SRC/gen/src/genMList.mli $SRC/gen/src/genM_intf.ml $SRC/gen/src/gen_intf.ml
  $SRC/gen/src/genLabels_intf.ml $OUT/tools/gen_shims/GenShims_.ml"
lib byte gen - "" "-nolabels" $GEN_FILES
lib byte sedlex - "gen" "" "$SRC"/sedlex/src/lib/sedlexing.ml*
lib byte sedlex_compiler Sedlex_compiler "" "" "$SRC"/sedlex/src/compiler/*.ml*
lib byte sedlex_ppx Sedlex_ppx "$PPXLIB_DEPS ppxlib sedlex_compiler gen sedlex" "$CL $METAQUOT" "$SRC"/sedlex/src/syntax/*.ml*

mkdir -p "$OUT/tools/cppo"
for f in ppx_deriving.cppo.ml ppx_deriving.cppo.mli; do
  awk '/^#if OCAML_VERSION >= \(5, 3, 0\)/ { keep = 1; skip = 0; next }
       /^#else/ && keep { skip = 1; next }
       /^#endif/ && keep { keep = 0; skip = 0; next }
       !skip' "$SRC/ppx_deriving/src/api/$f" > "$OUT/tools/cppo/${f/.cppo/}"
done
lib byte ppx_deriving_api - "$PPXLIB_DEPS ppxlib" "$CL $METAQUOT" "$OUT"/tools/cppo/ppx_deriving.ml*
lib byte ppx_deriving_show - "$PPXLIB_DEPS ppxlib ppx_deriving_api" "$CL $METAQUOT" "$SRC/ppx_deriving/src_plugins/show/ppx_deriving_show.ml"
driver "$OUT/tools/query_json_ppx.byte" gen sedlex sedlex_compiler sedlex_ppx ppx_deriving_api ppx_deriving_show
ppx_command "$OUT/tools/query-json-ppx" "$OUT/tools/query_json_ppx.byte"

mkdir -p "$OUT/tools/zarith"
echo 'let version = "1.14"' > "$OUT/tools/zarith/zarith_version.ml"
lib wasm zarith - "" "" "$OUT/tools/zarith/zarith_version.ml" "$SRC"/zarith/{z,q,big_int_Z}.ml "$SRC"/zarith/{z,q,big_int_Z}.mli
lib wasm gen - "" "-nolabels" $GEN_FILES
lib wasm sedlex - "gen" "" "$SRC"/sedlex/src/lib/sedlexing.ml*
lib wasm re Re "" "" "$SRC"/re/lib/*.ml "$SRC"/re/lib/*.mli
lib wasm ppx_deriving_runtime - "" "" "$SRC"/ppx_deriving/src/runtime/*.ml*
lib wasm json Json "re zarith" "" "$ROOT"/source/jotason/*.ml "$ROOT"/source/jotason/*.mli
lib wasm console_style - "" "" "$ROOT"/source/console-style/*.ml
lib wasm core - "json re zarith gen sedlex ppx_deriving_runtime console_style" \
  "-I +unix -ppx $OUT/tools/query-json-ppx" "$ROOT"/source/*.ml "$ROOT"/source/*.mli

lib wasm uutf - "" "" "$SRC"/uutf/src/uutf.ml*
lib wasm astring - "" "" "$SRC"/astring/src/astring{,_base,_char,_escape,_string,_sub,_unsafe}.ml "$SRC"/astring/src/astring.mli
lib wasm cmdliner - "" "" $(ls "$SRC"/cmdliner/src/cmdliner*.ml*)
lib wasm fmt - "" "" "$SRC"/fmt/src/fmt.ml*
lib wasm fmt_cli - "fmt cmdliner" "" "$SRC"/fmt/src/cli/fmt_cli.ml*
lib wasm fmt_tty - "fmt" "-I +unix" "$SRC"/fmt/src/tty/fmt_tty.ml*
ALCOTEST=$SRC/alcotest/src
lib wasm alcotest_stdlib_ext - "astring cmdliner uutf" "" "$ALCOTEST"/alcotest-stdlib-ext/*.ml*
cp "$ALCOTEST/alcotest-engine/callsite_loc.412.ml" "$OUT/tools/callsite_loc.ml"
lib wasm alcotest_engine Alcotest_engine "alcotest_stdlib_ext fmt astring cmdliner fmt_cli re uutf" "" \
  $(ls "$ALCOTEST"/alcotest-engine/*.ml* | grep -v '\.412\.ml$') "$OUT/tools/callsite_loc.ml"
lib wasm alcotest - "alcotest_engine alcotest_stdlib_ext fmt fmt_tty astring cmdliner re fmt_cli" "-I +unix" \
  "$ALCOTEST"/alcotest/*.ml*

node "$HERE/patch-runtime.mjs" --stdlib "$STDLIB" --out "$OUT/runtime" \
  --custom '$Z' '$z_compare' '$z_hash' \
  "$HERE/zarith/caml_z.wat" "$HERE/unix/unix.wat" "$HERE/alcotest/alcotest.wat"
mkdir -p "$OUT/bin"
cp "$HERE/run.mjs" "$HERE/zarith/caml_z.mjs" "$HERE/unix/unix.mjs" "$WASOCAML_SRC/wasm/test/host.mjs" "$OUT/bin/"

WASM_INCLUDES=""
for l in zarith gen sedlex re ppx_deriving_runtime json console_style core uutf astring cmdliner fmt fmt_cli fmt_tty \
  alcotest_stdlib_ext alcotest_engine alcotest; do WASM_INCLUDES="$WASM_INCLUDES -I $OUT/wasm/$l"; done
CORE_ARCHIVES="unix.cmxa zarith.cmxa gen.cmxa sedlex.cmxa re.cmxa ppx_deriving_runtime.cmxa json.cmxa console_style.cmxa core.cmxa"
TEST_ARCHIVES="uutf.cmxa astring.cmxa cmdliner.cmxa fmt.cmxa fmt_cli.cmxa fmt_tty.cmxa alcotest_stdlib_ext.cmxa alcotest_engine.cmxa alcotest.cmxa"

program() {
  local name=$1 archives=$2; shift 2
  local dir="$OUT/programs/$name"
  mkdir -p "$dir"
  cp "$@" "$dir/"
  (cd "$dir" && OCAMLLIB="$OUT/runtime" ocamlopt.opt -O3 -w -a -I +unix $WASM_INCLUDES -I . $archives \
    $(ocamldep.opt -sort -one-line $(ls *.ml *.mli 2>/dev/null)) -o "$OUT/bin/$name.wasm")
  echo "linked bin/$name.wasm"
}

program query-json "$CORE_ARCHIVES" "$HERE/main.ml"
program test "$CORE_ARCHIVES $TEST_ARCHIVES" "$ROOT"/source/test/*.ml "$ROOT"/source/test/*.mli
program test_jotason "unix.cmxa zarith.cmxa re.cmxa json.cmxa $TEST_ARCHIVES" "$ROOT"/source/jotason/test/*.ml
echo "run with: node $OUT/bin/run.mjs $OUT/bin/query-json.wasm '<query>' '<json>'"
