// The demo's view: a header, sidebar, five pages and a status bar.

///|
fn st() -> @gpuix.Style {
  @gpuix.Style::new()
}

///|
fn vbox(
  children : Array[@gpuix.Node],
  gap~ : Int32 = 10,
  pad~ : Int32 = 0,
) -> @gpuix.Node {
  @gpuix.el("div")
  .sty(st().display("flex").direction("column").gap(gap).padding(pad))
  .children(children)
}

///|
fn hbox(
  children : Array[@gpuix.Node],
  gap~ : Int32 = 10,
  pad~ : Int32 = 0,
) -> @gpuix.Node {
  @gpuix.el("div")
  .sty(
    st().display("flex").direction("row").gap(gap).padding(pad).align("center"),
  )
  .children(children)
}

///|
fn spacer() -> @gpuix.Node {
  @gpuix.el("div").sty(st().grow(1.0).basis("0"))
}

///|
fn text_node(
  text : String,
  colour : String,
  size~ : Int32 = 13,
  weight~ : Int32 = 400,
) -> @gpuix.Node {
  @gpuix.text_view(text).sty(
    st().color(colour).font_size(size).font_weight(weight),
  )
}

///|
fn muted(p : Palette, value : String, size~ : Int32 = 12) -> @gpuix.Node {
  text_node(value, p.dim, size~)
}

///|
fn card(
  p : Palette,
  children : Array[@gpuix.Node],
  pad~ : Int32 = 16,
  gap~ : Int32 = 10,
  min_width~ : String = "",
) -> @gpuix.Node {
  let style = st()
    .display("flex")
    .direction("column")
    .gap(gap)
    .padding(pad)
    .bg(p.raised)
    .border(p.line)
    .radius(12)
  if min_width != "" {
    style.min_width(min_width) |> ignore
  }
  @gpuix.el("div").sty(style).children(children)
}

///|
fn section_title(
  p : Palette,
  value : String,
  hint~ : String = "",
) -> @gpuix.Node {
  let parts = [text_node(value, p.ink, size=16, weight=600)]
  if hint != "" {
    parts.push(muted(p, hint))
  }
  vbox(parts, gap=3)
}

///|
fn primary_button(
  p : Palette,
  label : String,
  handler : (@gpuix.Event) -> Unit,
  test_id~ : String = "",
) -> @gpuix.Node {
  let node = @gpuix.el("button")
    .attr("hitbox", "self")
    .on_click(handler)
    .child(text_node(label, p.accent_ink, size=13, weight=600))
    .sty(
      st()
      .padding_xy(13, 7)
      .radius(8)
      .bg(p.accent)
      .color(p.accent_ink)
      .cursor("pointer")
      .hover_decl("opacity", "0.86")
      .active_decl("opacity", "0.72")
      .focus_decl("outline-width", "2px")
      .focus_decl("outline-color", p.accent),
    )
  if test_id != "" {
    node.test_id(test_id) |> ignore
  }
  node
}

///|
fn ghost_button(
  p : Palette,
  label : String,
  handler : (@gpuix.Event) -> Unit,
  test_id~ : String = "",
) -> @gpuix.Node {
  let node = @gpuix.el("button")
    .attr("hitbox", "self")
    .on_click(handler)
    .child(text_node(label, p.ink, size=13, weight=500))
    .sty(
      st()
      .padding_xy(13, 7)
      .radius(8)
      .bg(p.sunken)
      .border(p.line)
      .cursor("pointer")
      .hover_decl("background-color", p.raised)
      .active_decl("opacity", "0.72")
      .focus_decl("outline-width", "2px")
      .focus_decl("outline-color", p.accent),
    )
  if test_id != "" {
    node.test_id(test_id) |> ignore
  }
  node
}

///|
fn quiet_button(
  p : Palette,
  label : String,
  handler : (@gpuix.Event) -> Unit,
  test_id~ : String = "",
) -> @gpuix.Node {
  let node = @gpuix.el("button")
    .attr("hitbox", "self")
    .on_click(handler)
    .child(text_node(label, p.dim, size=12, weight=500))
    .sty(
      st()
      .padding_xy(9, 5)
      .radius(7)
      .bg("transparent")
      .cursor("pointer")
      .hover_decl("background-color", p.sunken)
      .focus_decl("outline-width", "2px")
      .focus_decl("outline-color", p.accent),
    )
  if test_id != "" {
    node.test_id(test_id) |> ignore
  }
  node
}

///|
fn pill(p : Palette, value : String, colour : String) -> @gpuix.Node {
  @gpuix.text_view(value).sty(
    st()
    .padding_xy(8, 2)
    .radius(999)
    .bg(p.sunken)
    .color(colour)
    .font_size(11)
    .font_weight(600),
  )
}

///|
fn stat_card(
  p : Palette,
  label : String,
  value : String,
  hint : String,
) -> @gpuix.Node {
  card(
    p,
    [
      muted(p, label, size=11),
      text_node(value, p.ink, size=24, weight=700),
      muted(p, hint, size=11),
    ],
    pad=14,
    gap=4,
  )
}

///|
/// The root view.
pub fn App::view(self : App) -> @gpuix.Node {
  self.update_metrics()
  let p = palette(self.theme)
  let root = @gpuix.el("div")
    .sty(
      st()
      .display("flex")
      .direction("column")
      .width("100%")
      .height(
        if self.last_height > 0 {
          self.last_height.to_string() + "px"
        } else {
          "100%"
        },
      )
      .overflow("hidden")
      .bg(p.surface)
      .color(p.ink)
      .font_size(13 + self.font_scale),
    )
    .test_id("app-root")
    .child(self.header(p))
    .child(
      @gpuix.el("div")
      .sty(
        st()
        .display("flex")
        .direction("row")
        .grow(1.0)
        .basis("0")
        .width("100%")
        .min_width("0")
        .min_height("0"),
      )
      .child(self.sidebar(p))
      .child(
        @gpuix.el("div")
        .sty(
          st()
          .display("flex")
          .direction("column")
          .grow(1.0)
          .basis("0")
          .min_width("0")
          .min_height("0"),
        )
        .child(
          @gpuix.scroller(
            [self.page(p)],
            pad="20px",
            gap=0,
            test_id="page-scroll",
          ),
        ),
      ),
    )
    .child(self.status_bar(p))
  if self.modal {
    root.child(self.modal_overlay(p)) |> ignore
  }
  root
}

///|
fn nav_items() -> Array[(String, String)] {
  [
    ("home", "Overview"),
    ("widgets", "Widgets"),
    ("timeline", "Timeline"),
    ("settings", "Settings"),
    ("about", "About"),
  ]
}

///|
fn App::header(self : App, p : Palette) -> @gpuix.Node {
  let logo = @gpuix.el("div")
    .sty(
      st()
      .width("30px")
      .height("30px")
      .radius(9)
      .bg(p.accent)
      .display("flex")
      .align("center")
      .justify("center"),
    )
    .child(text_node("M", p.accent_ink, size=16, weight=700))
  let title = vbox(
    [
      text_node("MoonBit × gpuix-svelte", p.ink, size=15, weight=650),
      muted(
        p,
        "A native desktop demo, built from MoonBit over FFI and Bun",
        size=11,
      ),
    ],
    gap=1,
  )
  let search = @gpuix.input(
      self.search,
      on_change=Some(fn(event) { self.search = event.value }),
    )
    .attr("placeholder", "Search the demo…")
    .test_id("search")
    .sty(
      st()
      .width("230px")
      .padding_xy(10, 6)
      .radius(8)
      .bg(p.sunken)
      .border(p.line)
      .color(p.ink)
      .font_size(12)
      .focus_decl("outline-width", "2px")
      .focus_decl("outline-color", p.accent),
    )
  let matches = if self.search.is_empty() {
    muted(p, "⌘K", size=11)
  } else {
    pill(p, self.search_matches().to_string() + " matches", p.accent)
  }
  let theme_button = ghost_button(
    p,
    match self.theme {
      "dark" => "Dark"
      "light" => "Light"
      _ => "Nord"
    },
    fn(_) { self.cycle_theme() },
    test_id="theme",
  )
  let fullscreen = quiet_button(
    p,
    "⤢",
    fn(_) {
      @gpuix.toggle_fullscreen()
      self.log("toggle fullscreen")
      @gpuix.notify()
    },
    test_id="win-fullscreen",
  )
  let header = hbox(
    [logo, title, spacer(), search, matches, theme_button, fullscreen],
    gap=12,
  ).sty(
    st()
    .display("flex")
    .direction("row")
    .align("center")
    .gap(12)
    .padding_xy(20, 12)
    .bg(p.raised)
    .border(p.line),
  )
  match self.update {
    Some(found) =>
      header.child(
        hbox(
          [
            pill(p, "Update " + found.version, p.warning),
            muted(p, found.notes, size=11),
            spacer(),
            primary_button(
              p,
              "Download & install",
              fn(_) {
                self.update_state = "downloading…"
                @gpuix.notify()
                found.download(
                  fn(received, total) {
                    let pct = if total > 0 {
                      (received * 100 / total).to_string()
                    } else {
                      "?"
                    }
                    self.update_state = "downloading " + pct + "%"
                    @gpuix.notify()
                  },
                  fn(ok, message) {
                    if ok {
                      found.install(fn(installed, note) {
                        self.update_state = if installed {
                          "installed"
                        } else {
                          "install failed: " + note
                        }
                        self.log("update: " + self.update_state)
                        @gpuix.notify()
                      })
                    } else {
                      self.update_state = "download failed: " + message
                      @gpuix.notify()
                    }
                  },
                )
              },
              test_id="update-install",
            ),
          ],
          gap=10,
        ).sty(
          st()
          .display("flex")
          .direction("row")
          .align("center")
          .gap(10)
          .padding_xy(20, 8)
          .bg(p.sunken)
          .border(p.line),
        ),
      )
      |> ignore
    None => ()
  }
  header
}

///|
fn App::sidebar(self : App, p : Palette) -> @gpuix.Node {
  let items = []
  let names = nav_items()
  for index in 0..<names.length() {
    let (key, label) = names[index]
    let active = self.tab == index
    let bg = if active { p.accent } else { "transparent" }
    let fg = if active { p.accent_ink } else { p.dim }
    items.push(
      @gpuix.el("button")
      .attr("hitbox", "self")
      .test_id("nav-" + key)
      .on_click(fn(_) {
        self.tab = index
        self.log("tab → " + label)
        @gpuix.notify()
      })
      .child(
        hbox(
          [
            text_node(
              match index {
                0 => "◈"
                1 => "▦"
                2 => "◔"
                3 => "⚙"
                _ => "ⓘ"
              },
              fg,
              size=14,
            ),
            text_node(label, fg, size=13, weight=600),
          ],
          gap=10,
        ),
      )
      .sty(
        st()
        .display("flex")
        .direction("row")
        .align("center")
        .padding_xy(12, 9)
        .radius(8)
        .bg(bg)
        .cursor("pointer")
        .hover_decl(
          "background-color",
          if active {
            p.accent
          } else {
            p.raised
          },
        )
        .focus_decl("outline-width", "2px")
        .focus_decl("outline-color", p.accent),
      ),
    )
  }
  let footer = vbox(
    [
      @gpuix.el("div").sty(st().height("1px").bg(p.line)),
      muted(p, "gpuix-svelte 0.6.0", size=11),
      muted(p, "MoonBit · Bun · GPUI", size=11),
    ],
    gap=6,
  )
  vbox([], gap=0)
  .sty(
    st()
    .display("flex")
    .direction("column")
    .gap(4)
    .padding(12)
    .width("212px")
    .bg(p.sunken)
    .border(p.line),
  )
  .children(items)
  .child(spacer())
  .child(footer)
}

///|
fn App::page(self : App, p : Palette) -> @gpuix.Node {
  match self.tab {
    0 => self.home_page(p)
    1 => self.widgets_page(p)
    2 => self.timeline_page(p)
    3 => self.settings_page(p)
    _ => about_page(p)
  }
}

///|
fn App::status_bar(self : App, p : Palette) -> @gpuix.Node {
  let dots = hbox(
    [
      pill(p, if @gpuix.is_gpuix() { "GPUI" } else { "DOM" }, p.success),
      pill(
        p,
        self.last_width.to_string() + "×" + self.last_height.to_string(),
        p.dim,
      ),
      pill(
        p,
        if self.media_narrow {
          "narrow"
        } else {
          "wide"
        },
        if self.media_narrow {
          p.warning
        } else {
          p.success
        },
      ),
      pill(p, "tab " + (self.tab + 1).to_string(), p.dim),
      if self.selection.is_empty() {
        muted(p, "no selection", size=11)
      } else {
        muted(p, "selection: " + self.selection, size=11)
      },
    ],
    gap=8,
  )
  hbox(
    [
      dots,
      spacer(),
      muted(p, "⌘K search · ⌘1–5 tabs · Esc close", size=11),
    ],
    gap=8,
  )
  .test_id("status-bar")
  .sty(
    st()
    .display("flex")
    .direction("row")
    .align("center")
    .gap(8)
    .padding_xy(16, 7)
    .bg(p.raised)
    .border(p.line),
  )
}
