// The JavaScript half of the MoonBit FFI.
//
// It imports gpuix-svelte once, installs `globalThis.__gpuix_mb`, and mounts
// the Svelte host component that paints the MoonBit-built tree. MoonBit calls
// the functions on that object through `extern "js"` declarations in ffi.mbt.
import * as gpuix from 'gpuix-svelte';
import { parse_css_text } from 'gpuix-svelte';
import * as updateApi from 'gpuix-svelte/update';
import Host from './host.svelte';

type App = {
	view: () => string;
	dispatch: (path: string, type: string, payload: string) => string;
};

const state: {
	app: App | null;
	options: any;
	invalidate: (() => void) | null;
	mounted: boolean;
	autoStart: boolean;
	nodes: Map<string, any>;
	paths: WeakMap<object, string>;
	search: Map<number, any> | undefined;
	handles: Map<number, () => void>;
	nextHandle: number;
	updates: Map<number, any>;
	nextUpdate: number;
	apps: Map<number, any>;
	nextApp: number;
	metrics: string;
	headless: any;
} = {
	app: null,
	options: {},
	invalidate: null,
	mounted: false,
	autoStart: true,
	nodes: new Map(),
	paths: new WeakMap(),
	search: undefined,
	handles: new Map(),
	nextHandle: 1,
	updates: new Map(),
	nextUpdate: 1,
	apps: new Map(),
	nextApp: 1,
	metrics: '{"width":800,"height":600}',
	headless: null,
};

function parse(text: string | undefined, fallback: any = {}) {
	if (!text) return fallback;
	try {
		return JSON.parse(text);
	} catch {
		return fallback;
	}
}

function payload(event: any): string {
	const modifiers = event?.modifiers ?? {};
	const paths = event?.paths;
	return JSON.stringify({
		type: event?.type ?? event?.eventType ?? '',
		key: event?.key ?? '',
		keyChar: event?.keyChar ?? '',
		value: event?.value ?? '',
		button: event?.button ?? 0,
		clickCount: event?.clickCount ?? 0,
		x: event?.x ?? 0,
		y: event?.y ?? 0,
		width: event?.width ?? 0,
		height: event?.height ?? 0,
		deltaX: event?.deltaX ?? 0,
		deltaY: event?.deltaY ?? 0,
		editing: event?.editing ?? false,
		isHeld: event?.isHeld ?? false,
		shift: modifiers.shift ?? false,
		ctrl: modifiers.ctrl ?? false,
		alt: modifiers.alt ?? false,
		cmd: modifiers.cmd ?? false,
		paths: Array.isArray(paths) ? paths : [],
	});
}

function apply_action(event: any, action: string) {
	const a = parse(action, {});
	try {
		if (a.prevent) event.preventDefault?.();
		if (a.stop) event.stopPropagation?.();
	} catch {
		// A synthetic event may not carry the methods; nothing to apply.
	}
}

function notify() {
	state.invalidate?.();
}

function node_of(path: string) {
	return state.nodes.get(path);
}

function render_options(raw: any): any {
	const options: any = {};
	for (const key of [
		'title', 'titlebar', 'tabNavigation', 'keyboardFocusDim', 'debugFrameOverlay',
		'width', 'height', 'minWidth', 'minHeight', 'resizable', 'fullscreen',
		'transparent', 'titlebarTransparent', 'windowBackground', 'trafficLightX',
		'trafficLightY', 'focus', 'show', 'appId', 'terminal', 'appName',
	]) {
		if (raw[key] !== undefined) options[key] = raw[key];
	}
	if (typeof raw.rootStyle === 'string' && raw.rootStyle.length > 0) {
		options.rootStyle = parse_css_text(raw.rootStyle);
	}
	if (raw.app && typeof raw.app === 'object') options.app = raw.app;
	return options;
}

const bridge: any = {
	// --- app registration and lifecycle ---------------------------------
	register_app(view: () => string, dispatch: any, optionsJson: string, autoStart: boolean) {
		state.app = { view, dispatch };
		state.options = raw_options(optionsJson);
		state.autoStart = autoStart;
	},

	start() {
		if ((globalThis as any).__gpuix_mb_no_window) return;
		if (state.mounted || state.autoStart === false) return;
		state.mounted = true;
		gpuix.render(Host, render_options(state.options));
	},

	// Mount any compiled .svelte component, or hot-reload one, using the same
	// option JSON MountOptions builds. Useful when part of the UI stays Svelte.
	render_component(entry: string, optionsJson: string, cb: (json: string) => void) {
		import(entry).then(
			(module) => {
				gpuix.render(module.default, render_options(parse(optionsJson)));
				cb('{"ok":true}');
			},
			(error) => cb(JSON.stringify({ ok: false, error: String(error) })),
		);
	},
	render_hot(entry: string, optionsJson: string, cb: (json: string) => void) {
		gpuix.render_hot(entry, render_options(parse(optionsJson))).then(
			() => cb('{"ok":true}'),
			(error: any) => cb(JSON.stringify({ ok: false, error: String(error) })),
		);
	},

	view() {
		return state.app ? state.app.view() : '{"kind":"text","value":""}';
	},

	notify,

	host_ready(invalidate: () => void) {
		state.invalidate = invalidate;
	},

	host_gone() {
		state.invalidate = null;
	},

	window_metrics(json: string) {
		state.metrics = json;
	},

	register_node(path: string, node: any) {
		state.nodes.set(path, node);
		if (!path.startsWith('#')) state.paths.set(node, path);
	},
	unregister_node(path: string, node: any) {
		if (state.nodes.get(path) === node) state.nodes.delete(path);
	},
	node(path: string) { return state.nodes.get(path); },
	path_of(node: any) { return state.paths.get(node) ?? ''; },

	element_event(path: string, type: string, event: any) {
		const action = state.app ? state.app.dispatch(path, type, payload(event)) : '{}';
		apply_action(event, action);
		notify();
		return action;
	},

	component_event(path: string, type: string) {
		const action = state.app ? state.app.dispatch(path, type, '{}') : '{}';
		notify();
		return action;
	},

	// --- window and renderer API ----------------------------------------
	set_window_title(title: string) { gpuix.set_window_title(title); },
	activate_window() { gpuix.activate_window(); },
	minimize_window() { gpuix.minimize_window(); },
	zoom_window() { gpuix.zoom_window(); },
	toggle_fullscreen() { gpuix.toggle_fullscreen(); },
	blur() { gpuix.blur(); },
	focus_element(path: string) { const n = node_of(path); if (n) gpuix.focus_element(n); },
	focus_next() { gpuix.focus_next(); },
	focused_test_id() {
		try {
			const node = gpuix.focused_element();
			return (node as any)?.attrs?.testId ?? '';
		} catch { return ''; }
	},
	focus_previous() { gpuix.focus_previous(); },
	focus_next_within(path: string) { const n = node_of(path); if (n) gpuix.focus_next_within(n); },
	focus_previous_within(path: string) { const n = node_of(path); if (n) gpuix.focus_previous_within(n); },
	scroll_into_view(path: string) { const n = node_of(path); if (n) gpuix.scroll_into_view(n); },
	set_image(path: string, bytes: Uint8Array) { const n = node_of(path); if (n) gpuix.set_image(n, bytes); },
	set_image_pixels(path: string, width: number, height: number, pixels: Uint8Array, format: string) {
		const n = node_of(path);
		if (n) gpuix.set_image_pixels(n, width, height, pixels, format === 'bgra' ? 'bgra' : 'rgba');
	},
	register_font(bytes: Uint8Array) { gpuix.register_font(bytes); },
	selected_text() { return gpuix.selected_text() ?? ''; },
	clear_selection() { gpuix.clear_selection(); },
	elements_at(x: number, y: number) {
		return JSON.stringify(gpuix.elements_at(x, y).map((n: any) => n?.nativeId ?? null));
	},
	set_css_vars(json: string) { gpuix.set_css_vars(parse(json)); },
	set_keyboard_focus_dim(enabled: boolean) { gpuix.set_keyboard_focus_dim(enabled); },
	set_debug_overlay(mode: string) { return gpuix.set_debug_overlay(mode as any) ?? ''; },
	cycle_debug_overlay() { return gpuix.cycle_debug_overlay() ?? ''; },
	debug_overlay() { return gpuix.debug_overlay() ?? ''; },
	debug_overlay_stats() { return JSON.stringify(gpuix.debug_overlay_stats() ?? null); },
	reset_debug_overlay_stats() { gpuix.reset_debug_overlay_stats(); },
	is_terminal() { return gpuix.is_terminal(); },
	test_mode() { return (globalThis as any).__gpuix_mb_test === true; },
	is_gpuix() { return gpuix.IS_GPUIX; },
	window_size() {
		return JSON.stringify({ width: gpuix.window_size.width, height: gpuix.window_size.height });
	},
	window_metrics_now() { return state.metrics; },
	media_query(query: string) {
		try { return gpuix.media_query(query).current; } catch { return false; }
	},
	to_gpui_event(name: string) { return gpuix.to_gpui_event(name) ?? ''; },
	gpui_events() { return JSON.stringify(gpuix.GPUI_EVENTS); },
	parse_css_text(css: string) { return JSON.stringify(parse_css_text(css)); },

	prompt_for_paths(optionsJson: string, cb: (json: string) => void) {
		gpuix.prompt_for_paths(parse(optionsJson)).then(
			(paths: any) => cb(JSON.stringify(paths)),
			(error: any) => cb(JSON.stringify({ error: String(error) })),
		);
	},

	on_window_key(type: string, cb: (json: string) => string) {
		const off = gpuix.on_window_key(type as any, (event: any) => {
			const action = cb(payload(event));
			apply_action(event, action);
			notify();
		});
		const id = state.nextHandle++;
		state.handles.set(id, off);
		return id;
	},
	off_window_key(id: number) {
		const off = state.handles.get(id);
		if (off) { off(); state.handles.delete(id); }
	},
	on_selection_change(cb: (json: string) => string) {
		const off = gpuix.on_selection_change((event: any) => {
			cb(payload(event));
			notify();
		});
		const id = state.nextHandle++;
		state.handles.set(id, off);
		return id;
	},

	// --- timers ----------------------------------------------------------
	set_interval(ms: number, cb: () => void) { return setInterval(cb, ms) as any; },
	clear_interval(id: any) { clearInterval(id); },
	set_timeout(ms: number, cb: () => void) { return setTimeout(cb, ms) as any; },
	clear_timeout(id: any) { clearTimeout(id); },

	// --- search ----------------------------------------------------------
	find_ranges(text: string, query: string, caseSensitive: boolean, wholeWord: boolean) {
		return JSON.stringify(gpuix.find_ranges(text, query, { case_sensitive: caseSensitive, whole_word: wholeWord }));
	},
	text_search_new(optionsJson: string) {
		const id = state.nextHandle++;
		state.search = state.search ?? new Map();
		state.search.set(id, new gpuix.TextSearch(parse(optionsJson)));
		return id;
	},
	text_search_set(id: number, field: string, json: string) {
		const search = state.search?.get(id);
		if (!search) return;
		(search as any)[field] = parse(json);
	},
	text_search_get(id: number, field: string) {
		const search = state.search?.get(id);
		if (!search) return '';
		return JSON.stringify((search as any)[field] ?? null);
	},
	text_search_call(id: number, method: string, arg?: any) {
		const search = state.search?.get(id);
		if (search && typeof (search as any)[method] === 'function') (search as any)[method](arg);
	},

	// --- updates ---------------------------------------------------------
	check_for_update(optionsJson: string, cb: (json: string) => void) {
		updateApi.check_for_update(parse(optionsJson)).then(
			(found: any) => {
				if (!found) return cb(JSON.stringify({ found: false }));
				const id = state.nextUpdate++;
				state.updates.set(id, found);
				cb(JSON.stringify({
					found: true,
					id,
					version: found.version,
					current: found.current,
					notes: found.notes ?? '',
					url: found.url ?? '',
					platform: found.platform,
					installable: found.installable,
					reason: found.reason ?? '',
				}));
			},
			(error: any) => cb(JSON.stringify({ found: false, error: String(error) })),
		);
	},
	update_download(id: number, progressJson: any, cb: (json: string) => void) {
		const found = state.updates.get(id);
		if (!found) return cb(JSON.stringify({ ok: false, error: 'unknown update' }));
		const progress = typeof progressJson === 'function' ? progressJson : null;
		found.download({ onProgress: (received: number, total: number | null) => progress?.(received, total ?? 0) }).then(
			(path: string) => cb(JSON.stringify({ ok: true, path })),
			(error: any) => cb(JSON.stringify({ ok: false, error: String(error) })),
		);
	},
	update_install(id: number, relaunch: boolean, cb: (json: string) => void) {
		const found = state.updates.get(id);
		if (!found) return cb(JSON.stringify({ ok: false, error: 'unknown update' }));
		found.install({ relaunch }).then(
			() => cb(JSON.stringify({ ok: true })),
			(error: any) => cb(JSON.stringify({ ok: false, error: String(error) })),
		);
	},
	app_info() {
		return JSON.stringify(updateApi.app_info() ?? null);
	},
	compare_versions(a: string, b: string) { return updateApi.compare_versions(a, b); },
	is_version(version: string) { return updateApi.is_version(version); },
	generate_keys() { return JSON.stringify(updateApi.generate_keys()); },
	is_public_key(key: string) { return updateApi.is_public_key(key); },
	verify_manifest(manifest: any, key: string) { return updateApi.verify_manifest(manifest, key); },
	sign_manifest(manifest: any, privateKeyPem: string) {
		return JSON.stringify(updateApi.sign_manifest(manifest, privateKeyPem));
	},
	build_manifest(options: any) { return JSON.stringify(updateApi.build_manifest(options)); },

	// --- build / automation ----------------------------------------------
	build_app(optionsJson: string, cb: (json: string) => void) {
		import('gpuix-svelte/build').then(async (mod) => {
			try {
				const result = await mod.build(parse(optionsJson));
				cb(JSON.stringify(result));
			} catch (error) {
				cb(JSON.stringify({ error: String(error) }));
			}
		}, (error) => cb(JSON.stringify({ error: String(error) })));
	},
	automation_launch(optionsJson: string, cb: (json: string) => void) {
		import('gpuix-svelte/automation').then(async (mod) => {
			try {
				const app = await mod.launch(parse(optionsJson));
				const id = state.nextApp++;
				state.apps.set(id, app);
				cb(JSON.stringify({ id, pid: (app as any).process?.pid ?? null }));
			} catch (error) {
				cb(JSON.stringify({ error: String(error) }));
			}
		}, (error) => cb(JSON.stringify({ error: String(error) })));
	},
	automation_close(id: number) {
		const app = state.apps.get(id);
		if (app) {
			app.close?.();
			state.apps.delete(id);
		}
	},
	async automation_call(id: number, method: string, argsJson: string) {
		const app = state.apps.get(id);
		if (!app) return JSON.stringify(null);
		const args = parse(argsJson, []);
		const value = await (app as any)[method]?.(...args);
		return JSON.stringify(value ?? null);
	},

	// --- escape hatch: any other gpuix-svelte export ---------------------
	raw(name: string, argsJson: string) {
		const fn = (gpuix as any)[name];
		if (typeof fn !== 'function') return JSON.stringify(null);
		try {
			return JSON.stringify(fn(...parse(argsJson, [])) ?? null);
		} catch (error) {
			return JSON.stringify({ error: String(error) });
		}
	},

	raw_async(name: string, argsJson: string, cb: (json: string) => void) {
		const fn = (gpuix as any)[name];
		if (typeof fn !== 'function') return cb(JSON.stringify(null));
		try {
			Promise.resolve(fn(...parse(argsJson, []))).then(
				(value) => cb(JSON.stringify(value ?? null)),
				(error) => cb(JSON.stringify({ error: String(error) })),
			);
		} catch (error) {
			cb(JSON.stringify({ error: String(error) }));
		}
	},

	// --- headless test harness -------------------------------------------
	async test_mount(width: number, height: number) {
		const test = await import('gpuix-svelte/test');
		state.headless = test.mount_headless(Host, { width, height });
		return true;
	},
	async test_settle() { (await import('gpuix-svelte/test')).settle(); },
	async test_click(id: string) { (await import('gpuix-svelte/test')).click_test_id(id); },
	async test_press(keys: string) { (await import('gpuix-svelte/test')).press(keys); },
	async test_type(keys: string) { (await import('gpuix-svelte/test')).type(keys); },
	async test_all_text() { return JSON.stringify((await import('gpuix-svelte/test')).all_text()); },
	async test_tree() { return JSON.stringify((await import('gpuix-svelte/test')).tree()); },
	async test_check(label: string, actualJson: string, expectedJson: string) {
		const test = await import('gpuix-svelte/test');
		const actual = parse(actualJson, null);
		const expected = parse(expectedJson, null);
		return test.check(label, actual, expected);
	},
	async test_finish(name: string, expected: number) { (await import('gpuix-svelte/test')).finish(name, expected); },
	async test_screenshot(path: string) { (await import('gpuix-svelte/test')).screenshot(path); },
	async test_screenshot_png(path: string) { (await import('gpuix-svelte/test')).screenshot(path); },
};

function raw_options(json: string) {
	return parse(json, {});
}

(globalThis as any).__gpuix_mb = bridge;
export default bridge;
