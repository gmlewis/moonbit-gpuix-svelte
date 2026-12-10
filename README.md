# gmlewis/gpuix-svelte (experimental)

![MoonBit × gpuix-svelte mascot](assets/moonbit-gpuix-mascot.png)

MoonBit bindings for [`gpuix-svelte`](https://github.com/khromov/gpuix-svelte):
build native desktop apps in MoonBit, rendered by GPUI (Zed's GPU-accelerated
UI framework) through Svelte, and run them with [Bun](https://bun.sh).

This package is deliberately small and experimental. It gives MoonBit:

- a tiny virtual-tree DSL (`div`, `text`, `button`, `input`, `img`, `code`,
  `markdown`, `diff`, ...);
- the gpuix-svelte components (`Scroller`, `Portal`, `Tooltip`, `Popover`);
- the app-facing native API (window, focus, images, fonts, CSS variables,
  keyboard and selection events, media queries, debug overlays);
- update, build, headless-test and automation helpers;
- `raw_call` as an escape hatch for every other export.

The demo in [`examples/demo`](examples/demo) is a five-page desktop app that
exercises nearly all of it.

## Architecture

```
MoonBit view ──to_json──▶ Svelte host ──gpuix-svelte──▶ GPUI window
     ▲                        │
     └──── event JSON ────────┘
```

1. `@gpuix.mount(view)` registers two closures with `runtime/bootstrap.ts`.
2. A Svelte host component (`runtime/host.svelte`) asks MoonBit for a JSON
   description of the tree and renders it recursively with `<svelte:element>`
   and the four gpuix-svelte components.
3. The host attaches GPUI events with `renderer.addEventListener`; each event
   carries the node's path, is serialized, and is dispatched to the MoonBit
   handler registered while that node was built.
4. Handlers mutate MoonBit state, `notify()` bumps the host's Svelte state, and
   the next `view()` rebuilds the tree.

The FFI is one file, [`ffi.mbt`](ffi.mbt); the matching JavaScript lives in
[`runtime/bootstrap.ts`](runtime/bootstrap.ts), so the two sides are easy to
audit together.

## Requirements

- MoonBit `moon` with the `js` backend (`moon 0.1.2026xxxx` or newer).
- Bun >= 1.4 — the package manager, runtime, test runner and `.svelte` loader.
- macOS or Windows for the headless renderer; Linux can run a real window with
  `gpuix-svelte/automation` instead.

## Run the demo

```bash
bun install
bun run demo               # builds, then opens the native window
```

Screenshots during development:

```bash
GPUIX_SCREENSHOT=/tmp/moonbit-demo.png bun run demo
```

Run the demo's MoonBit self-tests (headless, macOS/Windows):

```bash
bun run demo:test
```

## Package the demo as a desktop app

`assets/moonbit-gpuix-mascot.png` is the demo's icon: the mascot on a rounded
tile, which macOS turns into `AppIcon.icns` during the build.

```bash
bun run app        # builds the .app and opens it
# or, separately:
bun run app:build
open "dist/MoonBit gpuix-svelte Demo.app"
```

The `.app` carries the icon, so the Dock and the minimized window use the
mascot instead of a generic executable icon. macOS reads a process's Dock icon
from its bundle, so a development run (`bun run demo`) still shows the
launcher's icon; the packaged app is what fixes it.

## Use the package

A minimal app:

```moonbit
fn main {
  let mut count = 0
  @gpuix.mount(fn () {
    @gpuix.el("div")
      .attr("style", "padding: 24px; color: #ededed; background: #0b0b0d;")
      .child(@gpuix.text("Count: " + count.to_string()))
      .child(
        @gpuix.button("+", on_click=Some(fn (_) {
          count = count + 1
          @gpuix.notify()
        })),
      )
  })
}
```

`mount` takes a `MountOptions` value:

```moonbit
let options = @gpuix.MountOptions::default()
  .title("My app")
  .size(1000, 700)
  .min_size(640, 480)
  .app("My App", "com.example.my-app", version="1.0.0")
  .root_style("background-color: #0b0b0d;")
@gpuix.mount(view, options=options)
```

Build the app for a real window with Bun through the `gpuix-svelte` bin:

```bash
bunx gpuix-svelte --bun runtime/run.ts _build/js/debug/build/examples/demo/demo.js
```

## API surface

`@gpuix` exports:

| Area | Names |
| --- | --- |
| Tree | `el`, `div`, `text`, `button`, `input`, `textarea`, `text_view`, `code_view`, `markdown_view`, `diff_view`, `img` |
| Builders | `Node::child`, `children`, `content_child`, `attr`, `attr_value`, `class`, `style`, `test_id`, `on`, `on_click`, `on_aux_click`, `on_key_down`, `on_change`, `on_mouse_enter`, `on_mouse_leave`, `sty`, `tab_index` |
| Components | `scroller`, `portal`, `tooltip`, `popover` |
| App | `mount`, `notify`, `render_component`, `render_hot`, `on_window_key`, `on_selection_change`, `is_test_mode` |
| Window | `set_window_title`, `activate_window`, `minimize_window`, `zoom_window`, `toggle_fullscreen`, `blur`, `focus_element`, `focus_next`, `focus_previous`, `focus_next_within`, `focus_previous_within`, `scroll_into_view` |
| Media | `set_image`, `set_image_pixels`, `register_font`, `selected_text`, `clear_selection`, `elements_at` |
| Theme / renderer | `set_css_var`, `set_css_vars`, `reset_css_var`, `set_keyboard_focus_dim`, `set_debug_overlay`, `cycle_debug_overlay`, `debug_overlay`, `debug_overlay_stats`, `reset_debug_overlay_stats` |
| Environment | `is_terminal`, `is_gpuix`, `window_size`, `window_insets_json`, `media_query`, `to_gpui_event`, `gpui_events`, `focused_test_id` |
| Dialogs / timers | `prompt_for_paths`, `start_interval`, `stop_interval`, `start_timeout`, `stop_timeout` |
| Search | `find_ranges`, `TextSearch` (`new`, `set_query`, `set_case_sensitive`, `set_whole_word`, `total`, `active`, `spec`, `next`, `previous`, `go_to`) |
| Updates | `check_for_update`, `UpdateInfo::download`, `UpdateInfo::install`, `app_info`, `compare_versions`, `is_version`, `generate_keys`, `verify_manifest`, `is_public_key`, `sign_manifest`, `build_manifest` |
| Build / tests / automation | `build_app`, `test_mount`, `test_settle`, `test_click`, `test_press`, `test_type`, `test_all_text`, `test_tree`, `test_check`, `test_finish`, `test_screenshot`, `automation_launch`, `AutomationApp::call`, `AutomationApp::close` |
| Escape hatch | `raw_call(name, args_json)`, `raw_call_async` |

Anything exported by `gpuix-svelte` that is not wrapped above is reachable
through `raw_call`. Low-level renderer internals (`set_native`, `commit`,
`create_root`, `dispatch`, ...) are intentionally not part of the normal API;
the host owns them.

## Styling notes

MoonBit produces CSS text, not the renderer's internal style objects.
`Style::new()` has helpers for common properties, plus `set`, `px`, `pct`,
`raw`, and the pseudo-state builders `hover_decl`, `active_decl` and
`focus_decl`.

```moonbit
let s = @gpuix.Style::new()
  .display("flex")
  .direction("row")
  .gap(8)
  .padding_xy(12, 8)
  .bg("#141418")
  .border("#26262c")
  .radius(10)
  .hover_decl("background-color", "#1c1c22")
  .focus_decl("outline-width", "2px")
```

Layout follows GPUI: flexbox, logical pixels, `width`/`height` percentages
only where the renderer supports them. Unlike CSS, the flexbox chain needs
`min-width: 0` / `min-height: 0` on shrinking columns, and a definite height on
the root (the demo sizes it from `window_size()`).

## Events

Handlers take an `Event`:

```moonbit
@my_button.on_click(fn (event) {
  if event.button == 0 {
    @gpuix.focus_element("#search")
  }
})
```

Reads: `key`, `key_char`, `value`, `button`, `x`, `y`, `delta_x`, `delta_y`,
`editing`, `is_held`, `shift`, `ctrl`, `alt`, `cmd`, `paths`. Call
`event.prevent_default()` or `event.stop_propagation()` to apply the matching
action on the real GPUI event.

Mouse events do not bubble in GPUI, and clickable elements need a background
or `hitbox="self"` to be hit; the demo's `primary_button`, `ghost_button` and
cards show the pattern.

Calls that take a node — `focus_element`, `scroll_into_view`, `set_image`,
`set_image_pixels`, `focus_next_within`, ... — accept either a tree path
(`"0.2.1"`, the same id the JSON uses) or `"#testId"` for an element that has a
`test_id`. The host registers both forms when the element attaches.

## Headless tests

The demo runs its own tests through `runtime/test-bootstrap.ts`, which mounts
the real host with `@gpuix/test` and makes the test calls synchronous:

```moonbit
fn main {
  if @gpuix.is_test_mode() {
    let app = App::new()
    @gpuix.mount(fn () { app.view() }, options=@gpuix.MountOptions::default().auto_start(false))
    @gpuix.test_mount(width=1180, height=520)
    @gpuix.test_settle()
    @gpuix.test_click("plus")
    @gpuix.test_settle()
    @gpuix.test_check("counter", "true", "true") |> ignore
    @gpuix.test_finish("demo", 1)
  }
}
```

The macOS headless viewport caps at 538 px tall; the demo's test helper scrolls
a target into view and falls back to dispatching the event directly when the
element is still outside the artificial viewport.

## Limitations

- Desktop only: the runtime imports `gpuix-svelte/update` (and its `node:*`
  dependencies) eagerly, so browser and wasm targets are out of scope.
- Experimental: the bridge protocol (JSON tree, path-keyed handlers) may change.
- The host uses the path of a node as its event id. Unkeyed conditional lists
  can shift paths between renders; the demo keeps node structure stable.
- Only the fields above are copied out of `GpuixEvent`; use `raw_call` if you
  need a handler on a renderer-internal event that is not exposed.
- Packaging uses Bun: `bun run app:build` produces the self-contained `.app`
  with the mascot icon. Development runs do not have a bundle, so macOS shows
  the launcher's Dock icon there.
- Hot reload only applies to `.svelte` files; the MoonBit side needs a rebuild
  and restart.

## Layout

```
moon.mod, moon.pkg          MoonBit module `gmlewis/gpuix-svelte`
node.mbt                    virtual tree, attributes, serialization
style.mbt                   CSS-text style builder
event.mbt                   GpuixEvent parsing and actions
ffi.mbt                     extern "js" declarations
app.mbt                     MountOptions, mount, notify, render helpers
api.mbt                     window, renderer, media, search, timers
components.mbt              Scroller/Portal/Tooltip/Popover constructors
update.mbt, build.mbt       update and build bindings
test.mbt, automation.mbt    test harness and automation bindings
runtime/bootstrap.ts        the JavaScript half of the FFI
runtime/host.svelte         the recursive Svelte host
runtime/run.ts              launcher for a normal run
runtime/test-bootstrap.ts   synchronous launcher for headless tests
examples/demo/              the demo app and its self-tests
examples/demo/standalone.ts package entry that carries the app metadata/icon
scripts/build-app.ts        copies the MoonBit output and runs gpuix-svelte/build
test-all.sh                 fmt/info, tests
update.sh                   install, registry update, fmt/info, tests
assets/                     the mascot/app icon (1024×1024)
```

Apache-2.0.

## Status

Built and tested with this MoonBit toolchain:

```bash
$ moon version --all
moon 0.1.20261207 (454d7df 2026-12-07) ~/.moon/bin/moon
moonc v1.0.0-rc2+ca74ebe6d (2026-12-04) ~/.moon/bin/moonc
moonrun 0.1.20261207 (454d7df 2026-12-07) ~/.moon/bin/moonrun

```
