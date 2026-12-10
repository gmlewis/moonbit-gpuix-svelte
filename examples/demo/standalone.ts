// The entry `bun run app:build` packages. It runs the compiled MoonBit demo
// (copied to demo.generated.js by scripts/build-app.ts), then mounts the host
// with the app options the packager reads: name, identifier, version and icon.
import './standalone-flag.ts';
import '../../runtime/bootstrap.ts';
import './demo.generated.js';
import Host from '../../runtime/host.svelte';
import { render } from 'gpuix-svelte';

render(Host, {
	title: 'MoonBit × gpuix-svelte',
	width: 1180,
	height: 820,
	minWidth: 720,
	minHeight: 560,
	app: {
		name: 'MoonBit gpuix-svelte Demo',
		identifier: 'dev.gmlewis.gpuix-svelte-demo',
		version: '0.1.0',
		icon: '../../assets/moonbit-gpuix-mascot.png',
	},
});
