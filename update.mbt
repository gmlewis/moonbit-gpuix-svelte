// In-app update API: gpuix-svelte/update, exposed to MoonBit.

///|
/// One available update, as returned by `check_for_update`.
pub struct UpdateInfo {
  id : Int32
  version : String
  current : String
  notes : String
  url : String
  platform : String
  installable : Bool
  reason : String
}

///|
/// Checks the update manifest. The callback receives `None` when the running
/// app is current (or when the check fails in a development run).
pub fn check_for_update(
  options~ : String = "{}",
  cb : (UpdateInfo?) -> Unit,
) -> Unit {
  check_for_update_ffi(options, json => {
    let parsed = @json.parse(json) catch { _ => return cb(None) }
    match parsed {
      @json.Json::Object(fields) =>
        if update_json_bool(fields, "found") {
          cb(
            Some({
              id: update_json_int(fields, "id"),
              version: update_json_string(fields, "version"),
              current: update_json_string(fields, "current"),
              notes: update_json_string(fields, "notes"),
              url: update_json_string(fields, "url"),
              platform: update_json_string(fields, "platform"),
              installable: update_json_bool(fields, "installable"),
              reason: update_json_string(fields, "reason"),
            }),
          )
        } else {
          cb(None)
        }
      _ => cb(None)
    }
  })
}

///|
/// Downloads an update's archive. `on_progress` receives bytes received and
/// total (0 when unknown). The final callback receives `true` on success and a
/// message or path on the second element.
pub fn UpdateInfo::download(
  self : UpdateInfo,
  on_progress : (Int32, Int32) -> Unit,
  cb : (Bool, String) -> Unit,
) -> Unit {
  update_download_ffi(self.id, on_progress, json => {
    let (ok, message) = result_of(json, "path")
    cb(ok, message)
  })
}

///|
/// Installs a downloaded update and, by default, relaunches the app.
pub fn UpdateInfo::install(
  self : UpdateInfo,
  cb : (Bool, String) -> Unit,
  relaunch~ : Bool = true,
) -> Unit {
  update_install_ffi(self.id, relaunch, json => {
    let (ok, message) = result_of(json, "error")
    cb(ok, message)
  })
}

///|
/// The metadata the build baked into the executable, as JSON, or `"null"`.
pub fn app_info() -> String {
  app_info_ffi()
}

///|
/// Whether `a` is older than, equal to, or newer than `b`.
pub fn compare_versions(a : String, b : String) -> Int32 {
  compare_versions_ffi(a, b)
}

///|
/// Whether `version` is a version `compare_versions` can read.
pub fn is_version(version : String) -> Bool {
  is_version_ffi(version)
}

///|
/// A fresh ed25519 key pair as JSON: `{"publicKey":...,"privateKey":...}`.
pub fn generate_keys() -> String {
  generate_keys_ffi()
}

///|
/// Verifies a manifest against a base64 public key.
pub fn verify_manifest(manifest_json : String, public_key : String) -> Bool {
  verify_manifest_ffi(manifest_json, public_key)
}

///|
/// Builds a manifest from platform fragments.
pub fn build_manifest(options_json : String) -> String {
  build_manifest_ffi(options_json)
}

///|
/// Whether `key` is a valid base64 ed25519 public key.
pub fn is_public_key(key : String) -> Bool {
  is_public_key_ffi(key)
}

///|
/// Signs a manifest with a PEM private key.
pub fn sign_manifest(
  manifest_json : String,
  private_key_pem : String,
) -> String {
  sign_manifest_ffi(manifest_json, private_key_pem)
}

///|
fn result_of(json : String, message_key : String) -> (Bool, String) {
  let parsed = @json.parse(json) catch {
    _ => return (false, "invalid update result")
  }
  match parsed {
    @json.Json::Object(fields) =>
      (update_json_bool(fields, "ok"), update_json_string(fields, message_key))
    _ => (false, "invalid update result")
  }
}

///|
fn update_json_string(fields : Map[String, @json.Json], key : String) -> String {
  match fields.get(key) {
    Some(@json.Json::String(s)) => s
    _ => ""
  }
}

///|
fn update_json_int(fields : Map[String, @json.Json], key : String) -> Int32 {
  match fields.get(key) {
    Some(@json.Json::Number(n, ..)) => n.to_int()
    _ => 0
  }
}

///|
fn update_json_bool(fields : Map[String, @json.Json], key : String) -> Bool {
  match fields.get(key) {
    Some(@json.Json::True) => true
    _ => false
  }
}
