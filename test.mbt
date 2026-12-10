// Headless testing on the real GPUI pipeline, driven from MoonBit.
//
// Under the normal runtime these calls are asynchronous (they import
// gpuix-svelte/test on demand). Run with `runtime/test-bootstrap.ts` to get
// synchronous versions, which is what a sequential MoonBit test wants.

///|
/// Mounts the host headlessly at the given size.
pub fn test_mount(width~ : Int32 = 400, height~ : Int32 = 300) -> Unit {
  test_mount_ffi(width, height)
}

///|
/// Runs effects, ships the batch and lets GPUI lay out and paint.
pub fn test_settle() -> Unit {
  test_settle_ffi()
}

///|
/// Clicks the element with this `testId`.
pub fn test_click(test_id : String) -> Unit {
  test_click_ffi(test_id)
}

///|
/// Presses one key in GPUI keystroke syntax (`escape`, `cmd-k`, `shift-tab`).
pub fn test_press(keys : String) -> Unit {
  test_press_ffi(keys)
}

///|
/// Types space-separated keystrokes into the focused field.
pub fn test_type(keys : String) -> Unit {
  test_type_ffi(keys)
}

///|
/// Every text string in the painted tree.
pub fn test_all_text() -> Array[String] {
  match (@json.parse(test_all_text_ffi()) catch { _ => @json.Json::null() }) {
    @json.Json::Array(items) => {
      let texts = []
      for item in items {
        match item {
          @json.Json::String(s) => texts.push(s)
          _ => ()
        }
      }
      texts
    }
    _ => []
  }
}

///|
/// The painted tree as JSON.
pub fn test_tree() -> String {
  test_tree_ffi()
}

///|
/// Records one assertion. `actual` and `expected` are JSON values.
pub fn test_check(label : String, actual : String, expected : String) -> Bool {
  test_check_ffi(label, actual, expected)
}

///|
/// Prints the verdict and exits; `expected` is how many checks should have run.
pub fn test_finish(name : String, expected : Int32) -> Unit {
  test_finish_ffi(name, expected)
}

///|
/// Writes a screenshot of the headless view to `path`.
pub fn test_screenshot(path : String) -> Unit {
  test_screenshot_ffi(path)
}
