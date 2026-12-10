// Mounting a MoonBit view into a native GPUI window.

///|
/// Window and packaging options handed to gpuix-svelte's `render()`.
pub struct MountOptions {
  mut auto_start : Bool
  mut window_title : String
  mut width : Int32
  mut height : Int32
  mut min_width : Int32
  mut min_height : Int32
  mut resizable : Bool
  mut fullscreen : Bool
  mut terminal : Bool
  mut titlebar : String
  mut tab_navigation : Bool
  mut keyboard_focus_dim : Bool
  mut debug_overlay : String
  mut root_style : String
  mut app_name : String
  mut app_identifier : String
  mut app_version : String
  mut app_icon : String
}

///|
/// Default options: a 1100×760 resizable window titled `MoonBit gpuix-svelte`.
pub fn MountOptions::default() -> MountOptions {
  {
    auto_start: true,
    window_title: "MoonBit gpuix-svelte",
    width: 1100,
    height: 760,
    min_width: 480,
    min_height: 360,
    resizable: true,
    fullscreen: false,
    terminal: false,
    titlebar: "",
    tab_navigation: true,
    keyboard_focus_dim: false,
    debug_overlay: "",
    root_style: "",
    app_name: "",
    app_identifier: "",
    app_version: "",
    app_icon: "",
  }
}

///|
/// Sets the window title.
pub fn MountOptions::title(self : MountOptions, title : String) -> MountOptions {
  self.window_title = title
  self
}

///|
/// Sets the logical window size.
pub fn MountOptions::size(
  self : MountOptions,
  width : Int32,
  height : Int32,
) -> MountOptions {
  self.width = width
  self.height = height
  self
}

///|
/// Sets the minimum window size.
pub fn MountOptions::min_size(
  self : MountOptions,
  width : Int32,
  height : Int32,
) -> MountOptions {
  self.min_width = width
  self.min_height = height
  self
}

///|
/// Controls the platform title bar: `"auto"` (GNOME/Wayland only), `"always"`
/// or `"never"`.
pub fn MountOptions::titlebar(
  self : MountOptions,
  mode : String,
) -> MountOptions {
  self.titlebar = mode
  self
}

///|
/// Turns the native title bar on every platform on or off.
pub fn MountOptions::resizable(
  self : MountOptions,
  enabled : Bool,
) -> MountOptions {
  self.resizable = enabled
  self
}

///|
/// Opens fullscreen.
pub fn MountOptions::fullscreen(
  self : MountOptions,
  enabled : Bool,
) -> MountOptions {
  self.fullscreen = enabled
  self
}

///|
/// Runs in terminal (kitty graphics protocol) mode.
pub fn MountOptions::terminal(
  self : MountOptions,
  enabled : Bool,
) -> MountOptions {
  self.terminal = enabled
  self
}

///|
/// Leaves Tab and Shift+Tab to gpuix-svelte when true (the default).
pub fn MountOptions::tab_navigation(
  self : MountOptions,
  enabled : Bool,
) -> MountOptions {
  self.tab_navigation = enabled
  self
}

///|
/// Dims every other focusable while one has focus.
pub fn MountOptions::keyboard_focus_dim(
  self : MountOptions,
  enabled : Bool,
) -> MountOptions {
  self.keyboard_focus_dim = enabled
  self
}

///|
/// Shows GPUI's frame overlay: `"minimal"`, `"full"` or `"hidden"`.
pub fn MountOptions::debug_overlay(
  self : MountOptions,
  mode : String,
) -> MountOptions {
  self.debug_overlay = mode
  self
}

///|
/// CSS applied to the root node.
pub fn MountOptions::root_style(
  self : MountOptions,
  css : String,
) -> MountOptions {
  self.root_style = css
  self
}

///|
/// Packaging metadata: app name, reverse-DNS identifier and version.
pub fn MountOptions::app(
  self : MountOptions,
  name : String,
  identifier : String,
  version~ : String = "",
  icon~ : String = "",
) -> MountOptions {
  self.app_name = name
  self.app_identifier = identifier
  self.app_version = version
  self.app_icon = icon
  self
}

///|
/// Whether `mount()` opens the window immediately. Set false for headless tests,
/// which call the test harness themselves.
pub fn MountOptions::auto_start(
  self : MountOptions,
  enabled : Bool,
) -> MountOptions {
  self.auto_start = enabled
  self
}

///|
/// Serializes the options to the JSON the runtime expects.
pub fn MountOptions::to_json(self : MountOptions) -> String {
  let fields = Map([])
  fields.set("title", @json.Json::string(self.window_title))
  fields.set("width", @json.Json::number(self.width.to_double()))
  fields.set("height", @json.Json::number(self.height.to_double()))
  fields.set("minWidth", @json.Json::number(self.min_width.to_double()))
  fields.set("minHeight", @json.Json::number(self.min_height.to_double()))
  fields.set("resizable", @json.Json::boolean(self.resizable))
  fields.set("fullscreen", @json.Json::boolean(self.fullscreen))
  fields.set("terminal", @json.Json::boolean(self.terminal))
  fields.set("tabNavigation", @json.Json::boolean(self.tab_navigation))
  fields.set("keyboardFocusDim", @json.Json::boolean(self.keyboard_focus_dim))
  if self.titlebar != "" {
    fields.set("titlebar", titlebar_json(self.titlebar))
  }
  if self.debug_overlay != "" {
    fields.set("debugFrameOverlay", @json.Json::string(self.debug_overlay))
  }
  if self.root_style != "" {
    fields.set("rootStyle", @json.Json::string(self.root_style))
  }
  if self.app_name != "" ||
    self.app_identifier != "" ||
    self.app_version != "" ||
    self.app_icon != "" {
    let app = Map([])
    if self.app_name != "" {
      app.set("name", @json.Json::string(self.app_name))
    }
    if self.app_identifier != "" {
      app.set("identifier", @json.Json::string(self.app_identifier))
    }
    if self.app_version != "" {
      app.set("version", @json.Json::string(self.app_version))
    }
    if self.app_icon != "" {
      app.set("icon", @json.Json::string(self.app_icon))
    }
    fields.set("app", @json.Json::object(app))
  }
  @json.Json::object(fields).stringify()
}

///|
fn titlebar_json(mode : String) -> @json.Json {
  match mode {
    "always" | "true" => @json.Json::boolean(true)
    "never" | "false" => @json.Json::boolean(false)
    _ => @json.Json::string("auto")
  }
}

///|
/// Mounts a MoonBit view in a native window.
///
/// `view` is called on every render and must be cheap: build the tree from
/// current state, registering handlers as a side effect of building nodes.
pub fn mount(
  view : () -> Node,
  options~ : MountOptions = MountOptions::default(),
) -> Unit {
  let handlers : Map[String, (Event) -> Unit] = Map([])
  let view_fn = () => {
    handlers.clear()
    view().to_json(handlers, "0").stringify()
  }
  let dispatch_fn : (String, String, String) -> String = fn(
    path,
    type_,
    payload,
  ) {
    match handlers.get(path + "|" + type_) {
      Some(handler) => {
        let event = Event::from_json(payload)
        handler(event)
        event.action_json()
      }
      None => "{}"
    }
  }
  register_app_ffi(view_fn, dispatch_fn, options.to_json(), options.auto_start)
  start_ffi()
}

///|
/// True when the test bootstrap asked for headless mode. Apps normally do not
/// branch on this; the demo's own entry point uses it to run self-tests.
pub fn is_test_mode() -> Bool {
  is_test_mode_ffi()
}

///|
/// Mounts any compiled `.svelte` component by path, using the same options
/// JSON `MountOptions` builds. This is the escape hatch for apps that keep
/// part of their UI in Svelte.
pub fn render_component(
  entry : String,
  options~ : MountOptions = MountOptions::default(),
  cb~ : (String) -> Unit = fn(_) { () },
) -> Unit {
  render_component_ffi(entry, options.to_json(), cb)
}

///|
/// Opens a window with gpuix-svelte's hot-reloading entry: saves under the
/// entry's directory remount the tree. Development only.
pub fn render_hot(
  entry : String,
  options~ : MountOptions = MountOptions::default(),
  cb~ : (String) -> Unit = fn(_) { () },
) -> Unit {
  render_hot_ffi(entry, options.to_json(), cb)
}

///|
/// Asks the host to re-read the view. Call it after a timer, a promise or any
/// other update outside an event handler.
pub fn notify() -> Unit {
  notify_ffi()
}

///|
/// Registers an app-wide keyboard handler. The returned function unsubscribes.
pub fn on_window_key(type_ : String, handler : (Event) -> Unit) -> () -> Unit {
  let id = on_window_key_ffi(type_, payload => {
    let event = Event::from_json(payload)
    handler(event)
    event.action_json()
  })
  () => off_window_key_ffi(id)
}

///|
/// Registers a window text-selection handler. The returned function unsubscribes.
pub fn on_selection_change(handler : (Event) -> Unit) -> () -> Unit {
  let id = on_selection_change_ffi(payload => {
    let event = Event::from_json(payload)
    handler(event)
    "{}"
  })
  () => off_window_key_ffi(id)
}
