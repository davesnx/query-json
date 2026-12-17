import { readFileSync, writeFileSync, readdirSync, mkdirSync, symlinkSync, existsSync } from "node:fs";
import { join } from "node:path";

const args = process.argv.slice(2);
let stdlib, out;
const customs = [];
const fragments = [];
while (args.length > 0) {
  const arg = args.shift();
  if (arg === "--stdlib") stdlib = args.shift();
  else if (arg === "--out") out = args.shift();
  else if (arg === "--custom") customs.push(args.splice(0, 3));
  else fragments.push(arg);
}
if (!stdlib || !out || fragments.length === 0) {
  console.error("usage: patch-runtime.mjs --stdlib DIR --out DIR "
    + "[--custom TYPE COMPARE HASH]... FRAGMENT.wat...");
  process.exit(2);
}

function fail(message) {
  console.error(`patch-runtime: ${message}`);
  process.exit(1);
}

function find(text, anchor) {
  const at = text.indexOf(anchor);
  if (at < 0 || text.indexOf(anchor, at + 1) >= 0) {
    fail(`expected exactly one occurrence of:\n${anchor}`);
  }
  return at;
}

function insertAfter(text, anchor, insertion) {
  const at = find(text, anchor) + anchor.length;
  return text.slice(0, at) + insertion + text.slice(at);
}

function insertBefore(text, anchor, insertion) {
  const at = find(text, anchor);
  return text.slice(0, at) + insertion + text.slice(at);
}

let runtime = readFileSync(join(stdlib, "imports.wat"), "utf8");
const declarations = [];
const definitions = [];
const exported = new Map();
for (const file of fragments) {
  const text = readFileSync(file, "utf8");
  for (const [, name] of text.matchAll(/\(export "([^"]+)"\)/g)) {
    if (exported.has(name)) fail(`${name} is defined by ${exported.get(name)} and ${file}`);
    exported.set(name, file);
  }
  for (const line of text.split("\n")) {
    if (/^  \((type|import) /.test(line)) declarations.push(line);
    else definitions.push(line);
  }
}

for (const name of exported.keys()) {
  runtime = runtime.replaceAll(`(export "${name}")`, "");
}

const firstImport = runtime.indexOf("\n  (import ");
const end = runtime.lastIndexOf(")");
runtime = runtime.slice(0, firstImport + 1) + declarations.join("\n") + "\n"
  + runtime.slice(firstImport + 1, end) + definitions.join("\n") + "\n)\n";

for (const [type, compare, hash] of customs) {
  const is = v => `(ref.test (ref ${type}) (local.get ${v}))`;
  runtime = insertAfter(runtime,
    "\n  (func $compare_custom (param $a (ref eq)) (param $b (ref eq)) (result i32)\n",
    `    (if (i32.and ${is("$a")} ${is("$b")})
      (then (return_call ${compare} (local.get $a) (local.get $b))))
    (if ${is("$a")} (then (return (i32.const 1))))
    (if ${is("$b")} (then (return (i32.const -1))))
`);
  runtime = insertBefore(runtime,
    "        (if (ref.test (ref i31) (local.get $a))\n          (then\n"
    + "            (if (ref.test (ref i31) (local.get $b))\n",
    `        (if
          (i32.or
            (i32.and ${is("$a")} (ref.test (ref i31) (local.get $b)))
            (i32.and (ref.test (ref i31) (local.get $a)) ${is("$b")}))
          (then
            (local.set $res (call ${compare} (local.get $a) (local.get $b)))
            (br_if $equal (i32.eqz (local.get $res)))
            (return (local.get $res))))
`);
  runtime = insertAfter(runtime,
    "\n  (func $custom_hash (param $v (ref eq)) (result i32)\n    (local $bits i64)\n",
    `    (if ${is("$v")} (then (return_call ${hash} (local.get $v))))
`);
}

mkdirSync(out, { recursive: true });
for (const entry of readdirSync(stdlib)) {
  const target = join(out, entry);
  if (entry !== "imports.wat" && !existsSync(target)) symlinkSync(join(stdlib, entry), target);
}
writeFileSync(join(out, "imports.wat"), runtime);
