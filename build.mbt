// Building a standalone desktop executable: gpuix-svelte/build, from MoonBit.
//
// The build runs inside Bun, which is also what packages the result.

///|
/// Builds the app described by a BuildOptions JSON object, for example
/// `{"entry":"./standalone.ts","archive":true}`. The callback receives the
/// BuildResult as JSON, or `{"error": "..."}`.
pub fn build_app(options_json : String, cb : (String) -> Unit) -> Unit {
  build_app_ffi(options_json, cb)
}
