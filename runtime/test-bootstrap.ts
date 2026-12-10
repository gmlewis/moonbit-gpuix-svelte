// Synchronous headless-test bootstrap: import this instead of bootstrap.ts,
// then run a compiled MoonBit test entry. It replaces the bridge's async test
// functions with direct calls so a sequential MoonBit test can rely on them.
import './bootstrap.ts';
import * as test from 'gpuix-svelte/test';
import * as gpuix from 'gpuix-svelte';
import Host from './host.svelte';
import { pathToFileURL } from 'node:url';
import { resolve } from 'node:path';

const bridge = (globalThis as any).__gpuix_mb;
(globalThis as any).__gpuix_mb_test = true;

bridge.test_mount = (width: number, height: number) => {
	bridge.__headless = test.mount_headless(Host as any, { width, height });
};
bridge.test_settle = () => test.settle();
bridge.test_click = (id: string) => {
	const node = bridge.node('#' + id);
	if (node) { try { gpuix.scroll_into_view(node); test.settle(); } catch {} }
	try {
		test.click_test_id(id);
	} catch {
		// The headless viewport is shorter than the real window; an element
		// that still falls outside it gets the event dispatched directly.
		const path = bridge.path_of(node);
		if (path) bridge.element_event(path, 'click', { type: 'click', button: 0 });
		test.settle();
	}
};
bridge.test_press = (keys: string) => test.press(keys);
bridge.test_type = (keys: string) => test.type(keys);
bridge.test_all_text = () => JSON.stringify(test.all_text());
bridge.test_tree = () => JSON.stringify(test.tree());
bridge.test_check = (label: string, actual: string, expected: string) =>
	test.check(label, JSON.parse(actual), JSON.parse(expected));
bridge.test_finish = (name: string, expected: number) => test.finish(name, expected);
bridge.test_screenshot = (path: string) => test.screenshot(path);

const entry = process.argv[2];
if (entry) await import(pathToFileURL(resolve(entry)).href);

export default bridge;
