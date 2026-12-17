import { readFileSync, writeSync } from "node:fs";
import { setFlagsFromString } from "node:v8";
import { createHost } from "./host.mjs";
import { zarith } from "./caml_z.mjs";
import { unix } from "./unix.mjs";

const args = process.argv.slice(2);
const stackSize = process.execArgv.join(" ").match(/--stack[-_]size[= ](\d+)/);
if (stackSize) setFlagsFromString(`--wasm-stack-switching-stack-size=${stackSize[1]}`);
const pause = new Int32Array(new SharedArrayBuffer(4));

function write(fd, bytes) {
  let written = 0;
  while (written < bytes.length) {
    try {
      written += writeSync(fd, bytes, written);
    } catch (error) {
      if (error.code !== "EAGAIN") throw error;
      Atomics.wait(pause, 0, 0, 1);
    }
  }
}

const host = createHost({
  args,
  env: process.env,
  write,
  exit: code => process.exit(code),
});
const js_runtime = host.imports.js_runtime;
const context = { memory: js_runtime.memory, env: process.env };
Object.assign(js_runtime, zarith(context), unix(context));

try {
  const { instance } = await WebAssembly.instantiate(readFileSync(args[0]), host.imports);
  await host.run(instance);
  host.flush();
} catch (error) {
  host.flush();
  console.error(error);
  process.exitCode = 1;
}
