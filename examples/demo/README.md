# MoonBit × gpuix-svelte demo

A full desktop demo written in MoonBit and rendered by gpuix-svelte through a
Svelte host. It has five pages, a persistent sidebar and status bar, and a
theme system.

## Run

From the package root:

```bash
bun install
bun run demo
```

Self-tests (headless, macOS/Windows):

```bash
bun run demo:test
```

Run the entry directly to see the compiled JavaScript path:

```bash
moon build --target js
bunx gpuix-svelte --bun runtime/run.ts \
  _build/js/debug/build/examples/demo/demo.js
```

## What it exercises

**Overview**
- counter state and re-render round-trip
- stat cards, live window size and media query
- activity log inside a `Scroller`
- tooltip over a button
- dismissible welcome banner

**Widgets**
- text input with `change` events, Enter to add
- todo list with filters, toggle and delete
- progress bar driven by state
- `onauxclick` (right-click) card
- `Popover` menu, `Portal` modal, `Tooltip`
- `img` + `set_image_pixels` (a generated RGBA gradient)
- `markdown`, `code` and `diff` primitives
- a 40-row `Scroller`

**Timeline**
- `setInterval` FFI → MoonBit callback → `notify()`
- start/stop, laps, reset
- shared event log

**Settings**
- dark / light / nord themes through inline palettes and `set_css_vars`
- accent colours
- font scale
- window title, fullscreen, minimise, zoom
- debug overlay cycle and keyboard focus dim
- window size, media query and terminal mode
- update check (`gpuix-svelte/update`)
- platform file picker
- window selection via `on_selection_change`
- a box that reads `var(--surface-raised)` and `var(--accent)`

**About**
- markdown introduction
- code and diff primitives
- the bound API surface

**Keyboard**
- `⌘K` / `Ctrl+K` focuses the search box
- `⌘1`–`⌘5` switch pages
- `⌘T` cycles the theme
- `Esc` closes the modal or menu
- Enter submits the todo input

## Files

- `app.mbt` — state, actions, palettes, timers, update and file-prompt calls
- `view.mbt` — shared UI helpers, header, sidebar, status bar, root view
- `pages.mbt` — the five pages and the modal overlay
- `main.mbt` — entry point, app-wide shortcuts, gradient painter, self-tests

The demo also serves as a worked example of the conventions the binding
expects: stable node structure, path-keyed handlers, explicit style text, and
`notify()` after state changes that happen outside an event handler.
