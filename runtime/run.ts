// Launcher: install the gpuix-svelte bridge, then run the compiled MoonBit
// entry as an ES module. Bun's plugin (preloaded by `gpuix-svelte --bun`)
// compiles host.svelte on the way in.
import './bootstrap.ts';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const entry = process.argv[2];
if (!entry) {
	console.error('usage: bun runtime/run.ts <compiled-moonbit.js>');
	process.exit(2);
}

await import(pathToFileURL(resolve(entry)).href);
