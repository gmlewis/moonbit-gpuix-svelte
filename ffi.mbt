// The `extern "js"` declarations that reach runtime/bootstrap.ts.
//
// Everything lives on `globalThis.__gpuix_mb`, which the bootstrap installs
// before the MoonBit entry module is imported. Keeping the FFI in one file
// makes the JavaScript side easy to audit against this list.

///|
extern "js" fn register_app_ffi(
  view : () -> String,
  dispatch : (String, String, String) -> String,
  options : String,
  auto_start : Bool,
) -> Unit =
  #| (view, dispatch, options, autoStart) => globalThis.__gpuix_mb.register_app(view, dispatch, options, autoStart)

///|
extern "js" fn start_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.start()

///|
extern "js" fn notify_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.notify()

///|
extern "js" fn is_test_mode_ffi() -> Bool =
  #| () => globalThis.__gpuix_mb.test_mode()

///|
extern "js" fn render_component_ffi(
  entry : String,
  options : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (entry, options, cb) => globalThis.__gpuix_mb.render_component(entry, options, cb)

///|
extern "js" fn render_hot_ffi(
  entry : String,
  options : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (entry, options, cb) => globalThis.__gpuix_mb.render_hot(entry, options, cb)

///|
extern "js" fn set_window_title_ffi(title : String) -> Unit =
  #| (title) => globalThis.__gpuix_mb.set_window_title(title)

///|
extern "js" fn activate_window_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.activate_window()

///|
extern "js" fn minimize_window_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.minimize_window()

///|
extern "js" fn zoom_window_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.zoom_window()

///|
extern "js" fn toggle_fullscreen_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.toggle_fullscreen()

///|
extern "js" fn blur_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.blur()

///|
extern "js" fn focus_element_ffi(path : String) -> Unit =
  #| (path) => globalThis.__gpuix_mb.focus_element(path)

///|
extern "js" fn focused_test_id_ffi() -> String =
  #| () => globalThis.__gpuix_mb.focused_test_id()

///|
extern "js" fn focus_next_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.focus_next()

///|
extern "js" fn focus_previous_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.focus_previous()

///|
extern "js" fn focus_next_within_ffi(path : String) -> Unit =
  #| (path) => globalThis.__gpuix_mb.focus_next_within(path)

///|
extern "js" fn focus_previous_within_ffi(path : String) -> Unit =
  #| (path) => globalThis.__gpuix_mb.focus_previous_within(path)

///|
extern "js" fn scroll_into_view_ffi(path : String) -> Unit =
  #| (path) => globalThis.__gpuix_mb.scroll_into_view(path)

///|
extern "js" fn set_image_ffi(path : String, bytes : Bytes) -> Unit =
  #| (path, bytes) => globalThis.__gpuix_mb.set_image(path, bytes)

///|
extern "js" fn set_image_pixels_ffi(
  path : String,
  width : Int32,
  height : Int32,
  pixels : Bytes,
  format : String,
) -> Unit =
  #| (path, width, height, pixels, format) => globalThis.__gpuix_mb.set_image_pixels(path, width, height, pixels, format)

///|
extern "js" fn register_font_ffi(bytes : Bytes) -> Unit =
  #| (bytes) => globalThis.__gpuix_mb.register_font(bytes)

///|
extern "js" fn selected_text_ffi() -> String =
  #| () => globalThis.__gpuix_mb.selected_text()

///|
extern "js" fn clear_selection_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.clear_selection()

///|
extern "js" fn elements_at_ffi(x : Double, y : Double) -> String =
  #| (x, y) => globalThis.__gpuix_mb.elements_at(x, y)

///|
extern "js" fn set_css_vars_ffi(json : String) -> Unit =
  #| (json) => globalThis.__gpuix_mb.set_css_vars(json)

///|
extern "js" fn set_keyboard_focus_dim_ffi(enabled : Bool) -> Unit =
  #| (enabled) => globalThis.__gpuix_mb.set_keyboard_focus_dim(enabled)

///|
extern "js" fn set_debug_overlay_ffi(mode : String) -> String =
  #| (mode) => globalThis.__gpuix_mb.set_debug_overlay(mode)

///|
extern "js" fn cycle_debug_overlay_ffi() -> String =
  #| () => globalThis.__gpuix_mb.cycle_debug_overlay()

///|
extern "js" fn debug_overlay_ffi() -> String =
  #| () => globalThis.__gpuix_mb.debug_overlay()

///|
extern "js" fn debug_overlay_stats_ffi() -> String =
  #| () => globalThis.__gpuix_mb.debug_overlay_stats()

///|
extern "js" fn reset_debug_overlay_stats_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.reset_debug_overlay_stats()

///|
extern "js" fn is_terminal_ffi() -> Bool =
  #| () => globalThis.__gpuix_mb.is_terminal()

///|
extern "js" fn is_gpuix_ffi() -> Bool =
  #| () => globalThis.__gpuix_mb.is_gpuix()

///|
extern "js" fn window_size_ffi() -> String =
  #| () => globalThis.__gpuix_mb.window_size()

///|
extern "js" fn window_metrics_ffi() -> String =
  #| () => globalThis.__gpuix_mb.window_metrics_now()

///|
extern "js" fn media_query_ffi(query : String) -> Bool =
  #| (query) => globalThis.__gpuix_mb.media_query(query)

///|
extern "js" fn to_gpui_event_ffi(name : String) -> String =
  #| (name) => globalThis.__gpuix_mb.to_gpui_event(name)

///|
extern "js" fn gpui_events_ffi() -> String =
  #| () => globalThis.__gpuix_mb.gpui_events()

///|
extern "js" fn prompt_for_paths_ffi(
  options : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (options, cb) => globalThis.__gpuix_mb.prompt_for_paths(options, cb)

///|
extern "js" fn on_window_key_ffi(
  type_ : String,
  cb : (String) -> String,
) -> Int32 =
  #| (type, cb) => globalThis.__gpuix_mb.on_window_key(type, cb)

///|
extern "js" fn off_window_key_ffi(id : Int32) -> Unit =
  #| (id) => globalThis.__gpuix_mb.off_window_key(id)

///|
extern "js" fn on_selection_change_ffi(cb : (String) -> String) -> Int32 =
  #| (cb) => globalThis.__gpuix_mb.on_selection_change(cb)

///|
extern "js" fn set_interval_ffi(ms : Int32, cb : () -> Unit) -> Int32 =
  #| (ms, cb) => globalThis.__gpuix_mb.set_interval(ms, cb)

///|
extern "js" fn clear_interval_ffi(id : Int32) -> Unit =
  #| (id) => globalThis.__gpuix_mb.clear_interval(id)

///|
extern "js" fn set_timeout_ffi(ms : Int32, cb : () -> Unit) -> Int32 =
  #| (ms, cb) => globalThis.__gpuix_mb.set_timeout(ms, cb)

///|
extern "js" fn clear_timeout_ffi(id : Int32) -> Unit =
  #| (id) => globalThis.__gpuix_mb.clear_timeout(id)

///|
extern "js" fn find_ranges_ffi(
  text : String,
  query : String,
  case_sensitive : Bool,
  whole_word : Bool,
) -> String =
  #| (text, query, caseSensitive, wholeWord) => globalThis.__gpuix_mb.find_ranges(text, query, caseSensitive, wholeWord)

///|
extern "js" fn text_search_new_ffi(options : String) -> Int32 =
  #| (options) => globalThis.__gpuix_mb.text_search_new(options)

///|
extern "js" fn text_search_set_ffi(
  id : Int32,
  field : String,
  json : String,
) -> Unit =
  #| (id, field, json) => globalThis.__gpuix_mb.text_search_set(id, field, json)

///|
extern "js" fn text_search_get_ffi(id : Int32, field : String) -> String =
  #| (id, field) => globalThis.__gpuix_mb.text_search_get(id, field)

///|
extern "js" fn text_search_call_ffi(id : Int32, method_name : String) -> Unit =
  #| (id, method) => globalThis.__gpuix_mb.text_search_call(id, method)

///|
extern "js" fn text_search_go_to_ffi(id : Int32, index : Int32) -> Unit =
  #| (id, index) => globalThis.__gpuix_mb.text_search_call(id, "go_to", index)

///|
extern "js" fn check_for_update_ffi(
  options : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (options, cb) => globalThis.__gpuix_mb.check_for_update(options, cb)

///|
extern "js" fn update_download_ffi(
  id : Int32,
  progress : (Int32, Int32) -> Unit,
  cb : (String) -> Unit,
) -> Unit =
  #| (id, progress, cb) => globalThis.__gpuix_mb.update_download(id, progress, cb)

///|
extern "js" fn update_install_ffi(
  id : Int32,
  relaunch : Bool,
  cb : (String) -> Unit,
) -> Unit =
  #| (id, relaunch, cb) => globalThis.__gpuix_mb.update_install(id, relaunch, cb)

///|
extern "js" fn app_info_ffi() -> String =
  #| () => globalThis.__gpuix_mb.app_info()

///|
extern "js" fn compare_versions_ffi(a : String, b : String) -> Int32 =
  #| (a, b) => globalThis.__gpuix_mb.compare_versions(a, b)

///|
extern "js" fn is_version_ffi(version : String) -> Bool =
  #| (version) => globalThis.__gpuix_mb.is_version(version)

///|
extern "js" fn generate_keys_ffi() -> String =
  #| () => globalThis.__gpuix_mb.generate_keys()

///|
extern "js" fn is_public_key_ffi(key : String) -> Bool =
  #| (key) => globalThis.__gpuix_mb.is_public_key(key)

///|
extern "js" fn verify_manifest_ffi(manifest : String, key : String) -> Bool =
  #| (manifest, key) => globalThis.__gpuix_mb.verify_manifest(JSON.parse(manifest), key)

///|
extern "js" fn sign_manifest_ffi(manifest : String, pem : String) -> String =
  #| (manifest, pem) => globalThis.__gpuix_mb.sign_manifest(JSON.parse(manifest), pem)

///|
extern "js" fn build_manifest_ffi(options : String) -> String =
  #| (options) => globalThis.__gpuix_mb.build_manifest(JSON.parse(options))

///|
extern "js" fn build_app_ffi(options : String, cb : (String) -> Unit) -> Unit =
  #| (options, cb) => globalThis.__gpuix_mb.build_app(options, cb)

///|
extern "js" fn automation_launch_ffi(
  options : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (options, cb) => globalThis.__gpuix_mb.automation_launch(options, cb)

///|
extern "js" fn automation_close_ffi(id : Int32) -> Unit =
  #| (id) => globalThis.__gpuix_mb.automation_close(id)

///|
extern "js" fn automation_call_ffi(
  id : Int32,
  method_name : String,
  args : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (id, method, args, cb) => globalThis.__gpuix_mb.automation_call(id, method, args).then(cb)

///|
extern "js" fn raw_call_ffi(name : String, args : String) -> String =
  #| (name, args) => globalThis.__gpuix_mb.raw(name, args)

///|
extern "js" fn raw_call_async_ffi(
  name : String,
  args : String,
  cb : (String) -> Unit,
) -> Unit =
  #| (name, args, cb) => globalThis.__gpuix_mb.raw_async(name, args, cb)

///|
extern "js" fn test_mount_ffi(width : Int32, height : Int32) -> Unit =
  #| (width, height) => globalThis.__gpuix_mb.test_mount(width, height)

///|
extern "js" fn test_settle_ffi() -> Unit =
  #| () => globalThis.__gpuix_mb.test_settle()

///|
extern "js" fn test_click_ffi(id : String) -> Unit =
  #| (id) => globalThis.__gpuix_mb.test_click(id)

///|
extern "js" fn test_press_ffi(keys : String) -> Unit =
  #| (keys) => globalThis.__gpuix_mb.test_press(keys)

///|
extern "js" fn test_type_ffi(keys : String) -> Unit =
  #| (keys) => globalThis.__gpuix_mb.test_type(keys)

///|
extern "js" fn test_all_text_ffi() -> String =
  #| () => String(globalThis.__gpuix_mb.test_all_text())

///|
extern "js" fn test_tree_ffi() -> String =
  #| () => String(globalThis.__gpuix_mb.test_tree())

///|
extern "js" fn test_check_ffi(
  label : String,
  actual : String,
  expected : String,
) -> Bool =
  #| (label, actual, expected) => globalThis.__gpuix_mb.test_check(label, actual, expected)

///|
extern "js" fn test_finish_ffi(name : String, expected : Int32) -> Unit =
  #| (name, expected) => globalThis.__gpuix_mb.test_finish(name, expected)

///|
extern "js" fn test_screenshot_ffi(path : String) -> Unit =
  #| (path) => globalThis.__gpuix_mb.test_screenshot(path)
