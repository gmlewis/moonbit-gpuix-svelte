<script lang="ts">
	// The one Svelte component a MoonBit gpuix-svelte app needs. It asks the
	// MoonBit bridge for a JSON tree, renders it recursively into GPUI, and
	// routes events back through the same bridge.
	import { onMount, untrack } from 'svelte';
	import renderer from 'gpuix-svelte/renderer';
	import { window_size, window_insets } from 'gpuix-svelte';
	import Scroller from 'gpuix-svelte/components/Scroller.svelte';
	import Portal from 'gpuix-svelte/components/Portal.svelte';
	import Tooltip from 'gpuix-svelte/components/Tooltip.svelte';
	import Popover from 'gpuix-svelte/components/Popover.svelte';

	const bridge = (globalThis as any).__gpuix_mb;

	let version = $state(0);
	let tree = $derived.by(() => {
		version;
		return JSON.parse(bridge.view());
	});

	onMount(() => {
		bridge.host_ready(() => version++);
		return () => bridge.host_gone();
	});

	$effect(() => {
		// Reading these starts gpuix-svelte's window poll; a resize then
		// re-renders the MoonBit tree, where media_query() reads fresh values.
		const width = window_size.width;
		const height = window_size.height;
		const insets = window_insets.effective;
		const insetsIme = window_insets.ime;
		bridge.window_metrics(JSON.stringify({ width, height, insets, ime: insetsIme }));
		untrack(() => version++);
	});

	function attach(node: any, spec: any, injected: any) {
		bridge.register_node(spec.id, node);
		const testId = spec.attrs?.testId ?? spec.attrs?.testid;
		if (testId) bridge.register_node('#' + testId, node);
		const offs: Array<() => void> = [];
		for (const type of spec.events ?? []) {
			const handler = (event: any) => bridge.element_event(spec.id, type, event);
			renderer.addEventListener(node, type, handler);
			offs.push(() => renderer.removeEventListener(node, type, handler));
		}
		// A component like Tooltip hands its trigger hover/focus callbacks;
		// they must live on the trigger element itself, because a child that
		// paints a background occludes a plain wrapper above it.
		for (const [type, handler] of Object.entries(injected ?? {})) {
			if (typeof handler !== 'function') continue;
			renderer.addEventListener(node, type, handler as any);
			offs.push(() => renderer.removeEventListener(node, type, handler as any));
		}
		return () => {
			for (const off of offs) off();
			bridge.unregister_node(spec.id, node);
			if (testId) bridge.unregister_node('#' + testId, node);
		};
	}

	function props(n: any) {
		return n.attrs ?? {};
	}
</script>

{#snippet renderNodes(nodes: any[])}
	{#each nodes ?? [] as child}{@render renderNode(child, null)}{/each}
{/snippet}

{#snippet renderNode(n: any, injected: any)}
	{#if n.kind === 'text'}
		{n.value}
	{:else if n.tag === 'Scroller'}
		<Scroller
			gap={props(n).gap ?? 8}
			pad={props(n).pad ?? '0'}
			grow={props(n).grow ?? 1}
			scroll={props(n).scroll ?? true}
			follow={props(n).follow ?? false}
			virtual={props(n).virtual ?? false}
			estimate={props(n).estimate ?? 80}
			testid={props(n).testid ?? null}
		>
			{@render renderNodes(n.children)}
		</Scroller>
	{:else if n.tag === 'Portal'}
		<Portal>
			{@render renderNodes(n.children)}
		</Portal>
	{:else if n.tag === 'Tooltip'}
		<Tooltip
			content={props(n).content ?? ''}
			side={props(n).side ?? 'top'}
			align={props(n).align ?? 'center'}
			gap={props(n).gap ?? 6}
			delay={props(n).delay ?? 300}
			open={props(n).open ?? null}
			style={props(n).style ?? null}
			testid={props(n).testid ?? null}
		>
			{#snippet children(hover: any, focus: any)}
				{@render renderNode(n.children[0], {
					mouseenter: hover.onmouseenter,
					mouseleave: hover.onmouseleave,
					focus: focus.onfocus,
					blur: focus.onblur,
				})}
				{@render renderNodes(n.children.slice(1))}
			{/snippet}
		</Tooltip>
	{:else if n.tag === 'Popover'}
		<Popover
			open={props(n).open ?? false}
			onclose={() => bridge.component_event(n.id, 'close')}
			side={props(n).side ?? 'bottom'}
			align={props(n).align ?? 'start'}
			gap={props(n).gap ?? 4}
			position={props(n).position ?? null}
			style={props(n).style ?? null}
			testid={props(n).testid ?? null}
		>
			{#snippet children()}{@render renderNodes(n.children)}{/snippet}
			{#snippet content()}{@render renderNodes(n.content)}{/snippet}
		</Popover>
	{:else}
		<svelte:element this={n.tag} {...props(n)} {@attach (node) => attach(node, n, injected)}>
			{@render renderNodes(n.children)}
		</svelte:element>
	{/if}
{/snippet}

<div class="mb-root" testId="host-root">
	{@render renderNode(tree, null)}
</div>

<style>
	:root {
		--surface: #0b0b0d;
		--surface-raised: #141418;
		--ink: #ededed;
		--ink-dim: #a1a1aa;
		--line: #26262c;
		--accent: #7c9cff;
		--accent-ink: #0b0b0d;
	}
	.mb-root {
		display: flex;
		flex-direction: column;
		width: 100%;
		height: 100%;
		background-color: var(--surface);
		color: var(--ink);
	}
</style>
