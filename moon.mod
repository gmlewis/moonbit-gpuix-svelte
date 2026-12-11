// gmlewis/gpuix-svelte — experimental MoonBit bindings for gpuix-svelte.
//
// Build MoonBit apps for native desktop windows through GPUI, by way of
// gpuix-svelte's JavaScript API and the Bun runtime. The MoonBit side builds a
// small virtual tree; the JS runtime in `runtime/` mounts it inside a Svelte
// host component and wires GPUI events back into MoonBit.

name = "gmlewis/gpuix-svelte"

version = "0.1.0"

preferred_target = "js"

readme = "README.md"

repository = "https://github.com/gmlewis/moonbit-gpuix-svelte"

license = "Apache-2.0"

keywords = [ "gpuix", "svelte", "gpui", "desktop", "gui", "ffi", "bun" ]

description = "Experimental MoonBit bindings for gpuix-svelte desktop apps."
