// Playwright-style automation: gpuix-svelte/automation, exposed to MoonBit.

///|
/// A launched app the automation API can drive.
pub struct AutomationApp {
  id : Int32
}

///|
/// Launches an entry under GPUIX_AUTOMATION=1 and connects to it.
pub fn automation_launch(
  options_json : String,
  cb : (AutomationApp?) -> Unit,
) -> Unit {
  automation_launch_ffi(options_json, json => {
    let parsed = @json.parse(json) catch { _ => return cb(None) }
    match parsed {
      @json.Json::Object(fields) =>
        match fields.get("id") {
          Some(@json.Json::Number(n, ..)) => cb(Some({ id: n.to_int(), }))
          _ => cb(None)
        }
      _ => cb(None)
    }
  })
}

///|
/// Closes the app.
pub fn AutomationApp::close(self : AutomationApp) -> Unit {
  automation_close_ffi(self.id)
}

///|
/// Calls a method on the automation `App` object; the callback receives JSON.
pub fn AutomationApp::call(
  self : AutomationApp,
  method_name : String,
  args_json~ : String = "[]",
  cb : (String) -> Unit,
) -> Unit {
  automation_call_ffi(self.id, method_name, args_json, cb)
}
