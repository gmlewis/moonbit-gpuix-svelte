// Package the MoonBit demo as a self-contained desktop app with Bun.
//
// The compiled MoonBit entry is a plain script, so copy it next to
// standalone.ts and let the build bundle it as a static import. The app icon
// lives at assets/moonbit-gpuix-mascot.png and is read from standalone.ts's directory.
import { copyFileSync, existsSync } from 'node:fs';
import { resolve } from 'node:path';
import { build } from 'gpuix-svelte/build';

const generated = resolve('_build/js/release/build/examples/demo/demo.js');
const staged = resolve('examples/demo/demo.generated.js');

if (!existsSync(generated)) {
	console.error(`missing ${generated}; run: moon build --target js --release`);
	process.exit(1);
}

copyFileSync(generated, staged);

const result = await build({ entry: 'examples/demo/standalone.ts' });
console.log(`built ${result.output}`);
