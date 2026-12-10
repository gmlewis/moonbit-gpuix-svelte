// Demo application state and actions.

///|
/// A palette is everything the demo needs to paint one theme.
pub struct Palette {
  surface : String
  raised : String
  sunken : String
  ink : String
  dim : String
  faint : String
  line : String
  accent : String
  accent_ink : String
  success : String
  warning : String
  danger : String
}

///|
/// One todo item.
pub struct Todo {
  title : String
  mut done : Bool
}

///|
/// The whole demo's state. Handlers mutate this record and ask the host to
/// re-render; `view()` derives everything else.
pub struct App {
  mut tab : Int32
  mut count : Int32
  todos : Array[Todo]
  mut draft : String
  mut filter : Int32
  mut search : String
  mut theme : String
  mut accent : String
  mut modal : Bool
  mut menu : Bool
  mut timer_ms : Int32
  mut timer_id : Int32
  mut laps : Array[Int32]
  mut logs : Array[String]
  mut selection : String
  mut aux_flip : Bool
  mut progress : Int32
  mut font_scale : Int32
  mut focus_dim : Bool
  mut overlay : String
  mut update : @gpuix.UpdateInfo?
  mut update_state : String
  mut media_narrow : Bool
  mut last_width : Int32
  mut last_height : Int32
  mut toast : String
  mut picks : String
  mut show_welcome : Bool
}

///|
/// The starting state.
pub fn App::new() -> App {
  {
    tab: 0,
    count: 3,
    todos: [
      { title: "Wire MoonBit FFI to gpuix-svelte", done: true, },
      { title: "Render a tree from MoonBit", done: true, },
      { title: "Ship a desktop demo", done: false, },
      { title: "Right-click a card", done: false, },
    ],
    draft: "",
    filter: 0,
    search: "",
    theme: "dark",
    accent: "indigo",
    modal: false,
    menu: false,
    timer_ms: 0,
    timer_id: 0,
    laps: [],
    logs: ["app mounted", "MoonBit state created", "Svelte host registered"],
    selection: "",
    aux_flip: false,
    progress: 35,
    font_scale: 0,
    focus_dim: false,
    overlay: "hidden",
    update: None,
    update_state: "",
    media_narrow: false,
    last_width: 1100,
    last_height: 760,
    toast: "",
    picks: "",
    show_welcome: true,
  }
}

///|
/// The palette for a theme name.
pub fn palette(name : String) -> Palette {
  match name {
    "light" =>
      {
        surface: "#f6f7fb",
        raised: "#ffffff",
        sunken: "#eceef5",
        ink: "#17181c",
        dim: "#5a5d68",
        faint: "#8b8f9b",
        line: "#d9dce6",
        accent: "#4b62e8",
        accent_ink: "#ffffff",
        success: "#1f9d63",
        warning: "#b7791f",
        danger: "#d64545",
      }
    "nord" =>
      {
        surface: "#2e3440",
        raised: "#3b4252",
        sunken: "#272c36",
        ink: "#eceff4",
        dim: "#aeb6c5",
        faint: "#7b8597",
        line: "#4c566a",
        accent: "#88c0d0",
        accent_ink: "#2e3440",
        success: "#a3be8c",
        warning: "#ebcb8b",
        danger: "#bf616a",
      }
    _ =>
      {
        surface: "#0b0b0d",
        raised: "#141418",
        sunken: "#101014",
        ink: "#ededed",
        dim: "#a1a1aa",
        faint: "#71717a",
        line: "#26262c",
        accent: "#7c9cff",
        accent_ink: "#0b0b0d",
        success: "#4ade80",
        warning: "#fbbf24",
        danger: "#f87171",
      }
  }
}

///|
/// The accent colors the Settings page offers.
pub fn accent_hex(name : String) -> String {
  match name {
    "emerald" => "#34d399"
    "amber" => "#fbbf24"
    "rose" => "#fb7185"
    "sky" => "#38bdf8"
    _ => "#7c9cff"
  }
}

///|
/// The ink color that stays readable on an accent background.
pub fn accent_ink(name : String, fallback : String) -> String {
  match name {
    "emerald" => "#062e1f"
    "amber" => "#3a2a00"
    "rose" => "#3b0a14"
    "sky" => "#062a3a"
    "indigo" => "#0b0b0d"
    _ => fallback
  }
}

///|
/// The effective accent: the chosen accent, or the theme's own.
pub fn App::accent_color(self : App) -> String {
  if self.accent == "theme" {
    palette(self.theme).accent
  } else {
    accent_hex(self.accent)
  }
}

///|
/// The active palette: the theme's colors with the chosen accent applied.
/// Every view uses this so an accent change recolors the whole app, not just
/// the CSS variables.
pub fn App::palette(self : App) -> Palette {
  let base = palette(self.theme)
  {
    surface: base.surface,
    raised: base.raised,
    sunken: base.sunken,
    ink: base.ink,
    dim: base.dim,
    faint: base.faint,
    line: base.line,
    accent: self.accent_color(),
    accent_ink: accent_ink(self.accent, base.accent_ink),
    success: base.success,
    warning: base.warning,
    danger: base.danger,
  }
}

///|
/// Prepends a line to the activity log, keeping the newest forty.
pub fn App::log(self : App, message : String) -> Unit {
  self.logs.push(message)
  while self.logs.length() > 40 {
    self.logs.remove(0) |> ignore
  }
}

///|
/// Switches theme, updating the host's CSS variables as well as the inline
/// palette, so both `var(--x)` and inline colors follow.
pub fn App::set_theme(self : App, name : String) -> Unit {
  self.theme = name
  let p = self.palette()
  @gpuix.set_css_vars([
    ("surface", p.surface),
    ("surface-raised", p.raised),
    ("ink", p.ink),
    ("ink-dim", p.dim),
    ("line", p.line),
    ("accent", p.accent),
    ("accent-ink", p.accent_ink),
    ("tooltip-surface", p.raised),
    ("tooltip-ink", p.ink),
    ("popover-surface", p.raised),
    ("popover-border", p.line),
    ("popover-ink", p.ink),
    ("scroller-thumb", p.faint),
  ])
  self.log("theme → " + name)
  @gpuix.notify()
}

///|
/// Cycles dark → light → nord → dark.
pub fn App::cycle_theme(self : App) -> Unit {
  let next = match self.theme {
    "dark" => "light"
    "light" => "nord"
    _ => "dark"
  }
  self.set_theme(next)
}

///|
/// Switches accent.
pub fn App::set_accent(self : App, name : String) -> Unit {
  self.accent = name
  let p = self.palette()
  @gpuix.set_css_vars([("accent", p.accent), ("accent-ink", p.accent_ink)])
  self.log("accent → " + name)
  @gpuix.notify()
}

///|
/// Adds the draft todo, if it has content.
pub fn App::add_todo(self : App) -> Unit {
  let title = self.draft.trim().to_owned()
  if title.is_empty() {
    return
  }
  self.todos.push({ title, done: false, })
  self.draft = ""
  self.log("todo added: " + title)
  @gpuix.notify()
}

///|
/// Toggles a todo by its index in the unfiltered list.
pub fn App::toggle_todo(self : App, index : Int32) -> Unit {
  if index >= 0 && index < self.todos.length() {
    let todo = self.todos[index]
    todo.done = !todo.done
    self.log((if todo.done { "done: " } else { "reopened: " }) + todo.title)
    @gpuix.notify()
  }
}

///|
/// Deletes a todo by its index in the unfiltered list.
pub fn App::delete_todo(self : App, index : Int32) -> Unit {
  if index >= 0 && index < self.todos.length() {
    let todo = self.todos[index]
    self.todos.remove(index) |> ignore
    self.log("removed: " + todo.title)
    @gpuix.notify()
  }
}

///|
/// How many todos are still open.
pub fn App::open_todos(self : App) -> Int32 {
  let mut open = 0
  for todo in self.todos {
    if !todo.done {
      open = open + 1
    }
  }
  open
}

///|
/// Starts or stops the stopwatch.
pub fn App::toggle_timer(self : App) -> Unit {
  if self.timer_id == 0 {
    self.timer_id = @gpuix.start_interval(100, fn() {
      self.timer_ms = self.timer_ms + 100
      @gpuix.notify()
    })
    self.log("stopwatch started")
  } else {
    @gpuix.stop_interval(self.timer_id)
    self.timer_id = 0
    self.log("stopwatch stopped at " + self.timer_ms.to_string() + " ms")
  }
  @gpuix.notify()
}

///|
/// Records a lap.
pub fn App::lap(self : App) -> Unit {
  if self.timer_id != 0 {
    self.laps.push(self.timer_ms)
    self.log("lap " + self.laps.length().to_string())
    @gpuix.notify()
  }
}

///|
/// Clears the stopwatch and its laps.
pub fn App::reset_timer(self : App) -> Unit {
  if self.timer_id != 0 {
    @gpuix.stop_interval(self.timer_id)
    self.timer_id = 0
  }
  self.timer_ms = 0
  self.laps = []
  self.log("stopwatch reset")
  @gpuix.notify()
}

///|
/// Changes the progress amount, clamped to 0–100.
pub fn App::nudge_progress(self : App, delta : Int32) -> Unit {
  let next = self.progress + delta
  self.progress = if next < 0 { 0 } else if next > 100 { 100 } else { next }
}

///|
/// Changes the demo's font scale, clamped to -2–6.
pub fn App::nudge_font(self : App, delta : Int32) -> Unit {
  let next = self.font_scale + delta
  self.font_scale = if next < -2 { -2 } else if next > 6 { 6 } else { next }
}

///|
/// Cycles GPUI's frame overlay.
pub fn App::cycle_overlay(self : App) -> Unit {
  self.overlay = @gpuix.cycle_debug_overlay()
  if self.overlay == "" {
    self.overlay = "hidden"
  }
  self.log("overlay → " + self.overlay)
  @gpuix.notify()
}

///|
/// Toggles GPUI's keyboard-focus dim.
pub fn App::toggle_focus_dim(self : App) -> Unit {
  self.focus_dim = !self.focus_dim
  @gpuix.set_keyboard_focus_dim(self.focus_dim)
  self.log("keyboard focus dim → " + self.focus_dim.to_string())
  @gpuix.notify()
}

///|
/// Asks the update manifest whether a newer version exists.
pub fn App::check_updates(self : App) -> Unit {
  self.update_state = "checking…"
  @gpuix.notify()
  @gpuix.check_for_update(fn(info) {
    match info {
      Some(found) => {
        self.update = Some(found)
        self.update_state = "Version " + found.version + " available"
      }
      None => {
        self.update = None
        self.update_state = "Up to date (or a development run)"
      }
    }
    self.log("update check: " + self.update_state)
    @gpuix.notify()
  })
}

///|
/// Opens the platform file picker.
pub fn App::pick_files(self : App) -> Unit {
  @gpuix.prompt_for_paths(
    "{\"files\":true,\"multiple\":true,\"prompt\":\"Pick files\"}",
    fn(paths) {
      if paths.length() == 0 {
        self.picks = "canceled"
      } else {
        self.picks = paths.join(", ")
        self.log("picked " + paths.length().to_string() + " file(s)")
      }
      @gpuix.notify()
    },
  )
}

///|
/// Updates the window-size readout and the media-query answer.
pub fn App::update_metrics(self : App) -> Unit {
  let (width, height) = @gpuix.window_size()
  self.last_width = width
  self.last_height = height
  self.media_narrow = @gpuix.media_query("(width < 900px)")
}

///|
/// The number of search matches in the demo document, using native's matcher.
pub fn App::search_matches(self : App) -> Int32 {
  if self.search.is_empty() {
    return 0
  }
  @gpuix.find_ranges(demo_text(), self.search).length()
}

///|
/// The demo document the search box scans.
pub fn demo_text() -> String {
  "MoonBit and gpuix-svelte meet through a small, explicit FFI boundary. " +
  "MoonBit builds a virtual tree; Svelte renders it into GPUI; GPUI sends " +
  "events back. The demo exercises scrollers, portals, tooltips, popovers, " +
  "keyboard shortcuts, CSS variables, media queries, images, and updates."
}
