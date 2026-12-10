// The app-facing gpuix-svelte API, in MoonBit.

///|
/// Sets the window title.
pub fn set_window_title(title : String) -> Unit {
  set_window_title_ffi(title)
}

///|
/// Brings a window opened with `show: false` or `focus: false` forward.
pub fn activate_window() -> Unit {
  activate_window_ffi()
}

///|
/// Minimises the window.
pub fn minimize_window() -> Unit {
  minimize_window_ffi()
}

///|
/// macOS zoom / maximise elsewhere.
pub fn zoom_window() -> Unit {
  zoom_window_ffi()
}

///|
/// Toggles fullscreen.
pub fn toggle_fullscreen() -> Unit {
  toggle_fullscreen_ffi()
}

///|
/// Gives focus back from an input to the window.
pub fn blur() -> Unit {
  blur_ffi()
}

///|
/// Focuses the element at a node path (the path used in the view tree, e.g. `0.1.2`).
pub fn focus_element(path : String) -> Unit {
  focus_element_ffi(path)
}

///|
/// The `testId` of the focused element, or `""`.
pub fn focused_test_id() -> String {
  focused_test_id_ffi()
}

///|
/// Moves focus to the next tab stop.
pub fn focus_next() -> Unit {
  focus_next_ffi()
}

///|
/// Moves focus to the previous tab stop.
pub fn focus_previous() -> Unit {
  focus_previous_ffi()
}

///|
/// Moves focus to the next tab stop inside an element.
pub fn focus_next_within(path : String) -> Unit {
  focus_next_within_ffi(path)
}

///|
/// Moves focus to the previous tab stop inside an element.
pub fn focus_previous_within(path : String) -> Unit {
  focus_previous_within_ffi(path)
}

///|
/// Scrolls the nearest scroll container until an element is visible.
pub fn scroll_into_view(path : String) -> Unit {
  scroll_into_view_ffi(path)
}

///|
/// Draws encoded image bytes (PNG, JPEG, WebP, GIF, SVG) into an `img` node.
pub fn set_image(path : String, bytes : Bytes) -> Unit {
  set_image_ffi(path, bytes)
}

///|
/// Draws packed straight-alpha pixels into an `img` node.
pub fn set_image_pixels(
  path : String,
  width : Int32,
  height : Int32,
  pixels : Bytes,
  format~ : String = "rgba",
) -> Unit {
  set_image_pixels_ffi(path, width, height, pixels, format)
}

///|
/// Registers a TrueType or OpenType font usable by `font-family`.
pub fn register_font(bytes : Bytes) -> Unit {
  register_font_ffi(bytes)
}

///|
/// The window's current text selection, or `""`.
pub fn selected_text() -> String {
  selected_text_ffi()
}

///|
/// Drops the window's text selection.
pub fn clear_selection() -> Unit {
  clear_selection_ffi()
}

///|
/// The native ids painted under a window point, topmost first.
pub fn elements_at(x : Double, y : Double) -> Array[Int32] {
  let json = @json.parse(elements_at_ffi(x, y)) catch { _ => return [] }
  match json {
    @json.Json::Array(items) => {
      let ids = []
      for item in items {
        match item {
          @json.Json::Number(n, ..) => ids.push(n.to_int())
          _ => ()
        }
      }
      ids
    }
    _ => []
  }
}

///|
/// Overrides one CSS custom property for the whole window.
pub fn set_css_var(name : String, value : String) -> Unit {
  let fields = Map([])
  fields.set(name, @json.Json::string(value))
  set_css_vars_ffi(@json.Json::object(fields).stringify())
}

///|
/// Overrides several CSS custom properties at once.
pub fn set_css_vars(vars : Array[(String, String)]) -> Unit {
  let fields = Map([])
  for pair in vars {
    fields.set(pair.0, @json.Json::string(pair.1))
  }
  set_css_vars_ffi(@json.Json::object(fields).stringify())
}

///|
/// Gives one custom property back to the stylesheet.
pub fn reset_css_var(name : String) -> Unit {
  let fields = Map([])
  fields.set(name, @json.Json::null())
  set_css_vars_ffi(@json.Json::object(fields).stringify())
}

///|
/// Dims every other focusable while one has keyboard focus.
pub fn set_keyboard_focus_dim(enabled : Bool) -> Unit {
  set_keyboard_focus_dim_ffi(enabled)
}

///|
/// Sets GPUI's frame overlay mode (`hidden`, `minimal`, `full`).
pub fn set_debug_overlay(mode : String) -> String {
  set_debug_overlay_ffi(mode)
}

///|
/// Cycles hidden → minimal → full → hidden.
pub fn cycle_debug_overlay() -> String {
  cycle_debug_overlay_ffi()
}

///|
/// The current frame overlay mode.
pub fn debug_overlay() -> String {
  debug_overlay_ffi()
}

///|
/// The overlay's recorded statistics as JSON.
pub fn debug_overlay_stats() -> String {
  debug_overlay_stats_ffi()
}

///|
/// Clears the overlay's draw samples.
pub fn reset_debug_overlay_stats() -> Unit {
  reset_debug_overlay_stats_ffi()
}

///|
/// True when rendering into a terminal rather than a native window.
pub fn is_terminal() -> Bool {
  is_terminal_ffi()
}

///|
/// True when running on GPUI (always, for a desktop build).
pub fn is_gpuix() -> Bool {
  is_gpuix_ffi()
}

///|
/// The window's logical size.
pub fn window_size() -> (Int32, Int32) {
  let json = @json.parse(window_size_ffi()) catch { _ => return (800, 600) }
  match json {
    @json.Json::Object(fields) =>
      (json_int(fields, "width"), json_int(fields, "height"))
    _ => (800, 600)
  }
}

///|
/// The safe-area, IME and effective insets as raw JSON.
pub fn window_insets_json() -> String {
  window_metrics_ffi()
}

///|
/// A `matchMedia`-style query against the window. Supported features are width,
/// height and orientation in `px`/`rem`/`em`.
pub fn media_query(query : String) -> Bool {
  media_query_ffi(query)
}

///|
/// The GPUI spelling of a Svelte event name, or `""`.
pub fn to_gpui_event(name : String) -> String {
  to_gpui_event_ffi(name)
}

///|
/// Every element event GPUI reports.
pub fn gpui_events() -> Array[String] {
  let json = @json.parse(gpui_events_ffi()) catch { _ => return [] }
  match json {
    @json.Json::Array(items) => {
      let names = []
      for item in items {
        match item {
          @json.Json::String(s) => names.push(s)
          _ => ()
        }
      }
      names
    }
    _ => []
  }
}

///|
/// Opens the platform file picker. `options` is a PathPromptOptions JSON object
/// such as `{"files":true,"multiple":true,"prompt":"Open"}`.
pub fn prompt_for_paths(options : String, cb : (Array[String]) -> Unit) -> Unit {
  prompt_for_paths_ffi(options, json => {
    let parsed = @json.parse(json) catch { _ => return cb([]) }
    match parsed {
      @json.Json::Array(items) => {
        let paths = []
        for item in items {
          match item {
            @json.Json::String(s) => paths.push(s)
            _ => ()
          }
        }
        cb(paths)
      }
      _ => cb([])
    }
  })
}

///|
/// Starts a repeating timer. The returned id stops it with `stop_interval`.
pub fn start_interval(ms : Int32, cb : () -> Unit) -> Int32 {
  set_interval_ffi(ms, cb)
}

///|
/// Stops a repeating timer.
pub fn stop_interval(id : Int32) -> Unit {
  clear_interval_ffi(id)
}

///|
/// Starts a one-shot timer.
pub fn start_timeout(ms : Int32, cb : () -> Unit) -> Int32 {
  set_timeout_ffi(ms, cb)
}

///|
/// Cancels a one-shot timer.
pub fn stop_timeout(id : Int32) -> Unit {
  clear_timeout_ffi(id)
}

///|
/// Native's matcher in JS: the `[start, end)` ranges of `query` in `text`.
pub fn find_ranges(
  text : String,
  query : String,
  case_sensitive~ : Bool = false,
  whole_word~ : Bool = false,
) -> Array[(Int32, Int32)] {
  let json = @json.parse(
    find_ranges_ffi(text, query, case_sensitive, whole_word),
  ) catch {
    _ => return []
  }
  match json {
    @json.Json::Array(items) => {
      let ranges = []
      for item in items {
        match item {
          @json.Json::Array(pair) =>
            match pair {
              [@json.Json::Number(start, ..), @json.Json::Number(end, ..)] =>
                ranges.push((start.to_int(), end.to_int()))
              _ => ()
            }
          _ => ()
        }
      }
      ranges
    }
    _ => []
  }
}

///|
/// A find-in-text controller backed by gpuix-svelte's `TextSearch`.
pub struct TextSearch {
  id : Int32
}

///|
/// Creates a search. `options` is a TextSearchOptions JSON object.
pub fn TextSearch::new(options~ : String = "{}") -> TextSearch {
  { id: text_search_new_ffi(options), }
}

///|
/// Sets the query.
pub fn TextSearch::set_query(self : TextSearch, query : String) -> Unit {
  text_search_set_ffi(self.id, "query", @json.Json::string(query).stringify())
}

///|
/// Sets case sensitivity.
pub fn TextSearch::set_case_sensitive(
  self : TextSearch,
  enabled : Bool,
) -> Unit {
  text_search_set_ffi(
    self.id,
    "case_sensitive",
    @json.Json::boolean(enabled).stringify(),
  )
}

///|
/// Sets whole-word matching.
pub fn TextSearch::set_whole_word(self : TextSearch, enabled : Bool) -> Unit {
  text_search_set_ffi(
    self.id,
    "whole_word",
    @json.Json::boolean(enabled).stringify(),
  )
}

///|
/// The number of matches.
pub fn TextSearch::total(self : TextSearch) -> Int32 {
  let json = @json.parse(text_search_get_ffi(self.id, "total")) catch {
    _ => return 0
  }
  match json {
    @json.Json::Number(n, ..) => n.to_int()
    _ => 0
  }
}

///|
/// The active match index.
pub fn TextSearch::active(self : TextSearch) -> Int32 {
  let json = @json.parse(text_search_get_ffi(self.id, "active")) catch {
    _ => return 0
  }
  match json {
    @json.Json::Number(n, ..) => n.to_int()
    _ => 0
  }
}

///|
/// The highlight specification, as JSON, for an element's `highlight` attribute.
pub fn TextSearch::spec(self : TextSearch) -> String {
  text_search_get_ffi(self.id, "spec")
}

///|
/// Moves to the next match.
pub fn TextSearch::next(self : TextSearch) -> Unit {
  text_search_call_ffi(self.id, "next")
}

///|
/// Moves to the previous match.
pub fn TextSearch::previous(self : TextSearch) -> Unit {
  text_search_call_ffi(self.id, "prev")
}

///|
/// Jumps to a match index.
pub fn TextSearch::go_to(self : TextSearch, index : Int32) -> Unit {
  text_search_go_to_ffi(self.id, index)
}

///|
/// Any other gpuix-svelte export, called synchronously by name with a JSON
/// argument array. This is the escape hatch for API this binding does not wrap.
pub fn raw_call(name : String, args_json~ : String = "[]") -> String {
  raw_call_ffi(name, args_json)
}

///|
/// Asynchronous `raw_call`; the callback receives the JSON result.
pub fn raw_call_async(
  name : String,
  args_json : String,
  cb : (String) -> Unit,
) -> Unit {
  raw_call_async_ffi(name, args_json, cb)
}
