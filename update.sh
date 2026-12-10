#!/bin/bash -ex

# This package is JavaScript-only by design: its public API is gpuix-svelte's
# JavaScript FFI, so wasm and native targets do not apply.
bun install

moon update && rm -rf _build .mooncakes
moon fmt && moon info
moon test -j 12 --target js --deny-warn
