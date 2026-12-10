// The five pages of the demo.

///|
fn format_ms(ms : Int32) -> String {
  let seconds = ms / 1000
  let tenths = ms % 1000 / 100
  seconds.to_string() + "." + tenths.to_string() + "s"
}

///|
fn App::home_page(self : App, p : Palette) -> @gpuix.Node {
  let hero = card(
    p,
    [
      hbox(
        [
          vbox(
            [
              muted(p, "COUNTER", size=11),
              text_node(self.count.to_string(), p.ink, size=56, weight=700),
            ],
            gap=0,
          ),
          spacer(),
          hbox(
            [
              ghost_button(
                p,
                "−",
                fn(_) {
                  self.count = self.count - 1
                  self.log("counter → " + self.count.to_string())
                  @gpuix.notify()
                },
                test_id="minus",
              ),
              primary_button(
                p,
                "+",
                fn(_) {
                  self.count = self.count + 1
                  self.log("counter → " + self.count.to_string())
                  @gpuix.notify()
                },
                test_id="plus",
              ),
              quiet_button(
                p,
                "Reset",
                fn(_) {
                  self.count = 0
                  self.log("counter reset")
                  @gpuix.notify()
                },
                test_id="reset",
              ),
            ],
            gap=8,
          ),
        ],
        gap=16,
      ).sty(
        st()
        .display("flex")
        .direction("row")
        .align("center")
        .justify("space-between"),
      ),
      muted(
        p,
        "Each click crosses GPUI → Svelte → MoonBit and back. State lives in a MoonBit record.",
        size=11,
      ),
    ],
    pad=20,
  )
  let stats = hbox(
    [
      stat_card(
        p,
        "OPEN TODOS",
        self.open_todos().to_string(),
        self.todos.length().to_string() + " total",
      ),
      stat_card(p, "STOPWATCH", format_ms(self.timer_ms), "100 ms ticks"),
      stat_card(
        p,
        "SEARCH MATCHES",
        self.search_matches().to_string(),
        "in the demo text",
      ),
      stat_card(
        p,
        "WINDOW",
        if self.media_narrow {
          "narrow"
        } else {
          "wide"
        },
        self.last_width.to_string() + "×" + self.last_height.to_string(),
      ),
    ],
    gap=12,
  )
  let activity = card(p, [
    hbox(
      [
        section_title(p, "Activity", hint="newest first"),
        spacer(),
        quiet_button(
          p,
          "Clear",
          fn(_) {
            self.logs = []
            self.log("log cleared")
            @gpuix.notify()
          },
          test_id="clear-log",
        ),
      ],
      gap=8,
    ),
    @gpuix.el("div")
    .sty(st().display("flex").direction("column").height("200px"))
    .child(
      @gpuix.scroller(self.log_nodes(p), pad="4px", gap=6, test_id="activity"),
    ),
  ])
  let tip = @gpuix.tooltip(
    [
      ghost_button(
        p,
        "What is this?",
        fn(_) {
          self.toast = "A MoonBit app rendered by Svelte into GPUI."
          @gpuix.notify()
        },
        test_id="tip-trigger",
      ),
    ],
    "Tooltips are gpuix-svelte components; MoonBit passes content and props.",
    side="bottom",
    test_id="tip",
  )
  vbox(
    [
      self.welcome_banner(p),
      hero,
      stats,
      hbox(
        [
          activity,
          card(p, [
            section_title(p, "Tooltip"),
            tip,
            @gpuix.el("div").sty(st().height("1px").bg(p.line)),
            muted(
              p,
              "Hover or focus the button to see a native tooltip layer.",
              size=11,
            ),
          ]),
        ],
        gap=12,
      ),
    ],
    gap=16,
  )
}

///|
fn App::log_nodes(self : App, p : Palette) -> Array[@gpuix.Node] {
  let nodes = []
  let mut index = self.logs.length() - 1
  while index >= 0 {
    let line = self.logs[index]
    nodes.push(
      hbox(
        [pill(p, (index + 1).to_string(), p.faint), muted(p, line, size=12)],
        gap=8,
      ),
    )
    index = index - 1
  }
  if nodes.length() == 0 {
    nodes.push(muted(p, "Nothing logged yet.", size=12))
  }
  nodes
}

///|
fn App::welcome_banner(self : App, p : Palette) -> @gpuix.Node {
  if self.show_welcome {
    card(p, [
      hbox(
        [
          vbox(
            [
              text_node(
                "Welcome to the MoonBit desktop demo",
                p.ink,
                size=15,
                weight=650,
              ),
              muted(
                p,
                "A MoonBit view, five pages, and nearly every gpuix-svelte surface.",
                size=12,
              ),
              muted(
                p,
                "Events, scrollers, portals, tooltips, popovers, CSS variables, media queries, images, updates and file dialogs.",
                size=12,
              ),
            ],
            gap=4,
          ),
          spacer(),
          quiet_button(
            p,
            "Dismiss",
            fn(_) {
              self.show_welcome = false
              self.log("welcome dismissed")
              @gpuix.notify()
            },
            test_id="dismiss-welcome",
          ),
        ],
        gap=12,
      ),
    ])
  } else {
    @gpuix.el("div")
  }
}

///|
fn App::filtered_todos(self : App) -> Array[(Int32, Todo)] {
  let result = []
  for index in 0..<self.todos.length() {
    let todo = self.todos[index]
    let keep = match self.filter {
      1 => !todo.done
      2 => todo.done
      _ => true
    }
    if keep {
      result.push((index, todo))
    }
  }
  result
}

///|
fn App::widgets_page(self : App, p : Palette) -> @gpuix.Node {
  // Native forgets pixels when an img node is recreated, so repaint the
  // gradient after every render of this page. It is a cheap 64×64 upload.
  @gpuix.start_timeout(60, fn() { draw_gradient() }) |> ignore
  let composer = @gpuix.input(
      self.draft,
      on_change=Some(fn(event) { self.draft = event.value }),
    )
    .attr("placeholder", "What needs doing?")
    .test_id("todo-input")
    .on_key_down(fn(event) {
      if event.key == "enter" || event.key == "return" {
        self.add_todo()
      }
    })
    .sty(
      st()
      .grow(1.0)
      .basis("0")
      .padding_xy(11, 7)
      .radius(8)
      .bg(p.sunken)
      .border(p.line)
      .color(p.ink)
      .font_size(12)
      .focus_decl("outline-width", "2px")
      .focus_decl("outline-color", p.accent),
    )
  let todo_rows = []
  for pair in self.filtered_todos() {
    let (index, todo) = pair
    let mark = if todo.done { "☑" } else { "☐" }
    let title_colour = if todo.done { p.faint } else { p.ink }
    let toggle = @gpuix.el("button")
      .attr("hitbox", "self")
      .test_id("todo-toggle-" + index.to_string())
      .on_click(fn(_) { self.toggle_todo(index) })
      .child(text_node(mark + "  " + todo.title, title_colour, size=13))
      .sty(
        st()
        .grow(1.0)
        .basis("0")
        .display("flex")
        .direction("row")
        .align("center")
        .padding_xy(8, 6)
        .radius(7)
        .bg("transparent")
        .cursor("pointer")
        .hover_decl("background-color", p.sunken)
        .focus_decl("outline-width", "2px")
        .focus_decl("outline-color", p.accent),
      )
    todo_rows.push(
      hbox(
        [
          toggle,
          quiet_button(
            p,
            "✕",
            fn(_) { self.delete_todo(index) },
            test_id="todo-del-" + index.to_string(),
          ),
        ],
        gap=4,
      ),
    )
  }
  if todo_rows.length() == 0 {
    todo_rows.push(muted(p, "No todos in this filter.", size=12))
  }
  let filter_row = hbox(
    [
      quiet_button(
        p,
        "All",
        fn(_) {
          self.filter = 0
          @gpuix.notify()
        },
        test_id="filter-all",
      ),
      quiet_button(
        p,
        "Open",
        fn(_) {
          self.filter = 1
          @gpuix.notify()
        },
        test_id="filter-open",
      ),
      quiet_button(
        p,
        "Done",
        fn(_) {
          self.filter = 2
          @gpuix.notify()
        },
        test_id="filter-done",
      ),
    ],
    gap=6,
  )
  let todo_card = card(p, [
    section_title(p, "Todos", hint="input, Enter, filters, toggle and delete"),
    hbox(
      [
        composer,
        primary_button(p, "Add", fn(_) { self.add_todo() }, test_id="todo-add"),
      ],
      gap=8,
    ),
    filter_row,
    vbox(todo_rows, gap=2),
  ])
  let progress_bar = @gpuix.el("div")
    .sty(st().height("10px").radius(999).bg(p.sunken))
    .child(
      @gpuix.el("div").sty(
        st()
        .height("10px")
        .radius(999)
        .bg(self.accent_color())
        .width(self.progress.to_string() + "%"),
      ),
    )
  let progress_card = card(p, [
    hbox(
      [
        section_title(p, "Progress"),
        spacer(),
        muted(p, self.progress.to_string() + "%", size=12),
      ],
      gap=8,
    ),
    progress_bar,
    hbox(
      [
        ghost_button(
          p,
          "−10",
          fn(_) {
            self.nudge_progress(-10)
            @gpuix.notify()
          },
          test_id="progress-minus",
        ),
        ghost_button(
          p,
          "+10",
          fn(_) {
            self.nudge_progress(10)
            @gpuix.notify()
          },
          test_id="progress-plus",
        ),
        ghost_button(p, "Reset", fn(_) {
          self.progress = 35
          @gpuix.notify()
        }),
      ],
      gap=8,
    ),
  ])
  let aux_card = card(p, [
    section_title(p, "Right click", hint="onauxclick"),
    @gpuix.el("div")
    .attr("hitbox", "self")
    .test_id("aux-card")
    .on_aux_click(fn(event) {
      if event.button == 2 {
        self.aux_flip = !self.aux_flip
        self.log("auxclick (right)")
        @gpuix.notify()
      }
    })
    .on_click(fn(_) {
      self.log("left click on the aux card")
      @gpuix.notify()
    })
    .child(
      text_node(
        if self.aux_flip {
          "Right-click changed me!"
        } else {
          "Right-click me"
        },
        if self.aux_flip {
          p.warning
        } else {
          p.ink
        },
        size=13,
        weight=600,
      ),
    )
    .sty(
      st()
      .padding(14)
      .radius(9)
      .bg(if self.aux_flip { p.sunken } else { p.raised })
      .border(p.line)
      .cursor("pointer"),
    ),
  ])
  let menu_content = [
    quiet_button(
      p,
      "Duplicate",
      fn(_) {
        self.toast = "Duplicate chosen"
        self.menu = false
        @gpuix.notify()
      },
      test_id="menu-duplicate",
    ),
    quiet_button(p, "Archive", fn(_) {
      self.toast = "Archive chosen"
      self.menu = false
      @gpuix.notify()
    }),
    quiet_button(p, "Delete", fn(_) {
      self.toast = "Delete chosen"
      self.menu = false
      @gpuix.notify()
    }),
  ]
  let popover_node = @gpuix.popover(
    [
      ghost_button(
        p,
        "Open menu ▾",
        fn(_) {
          self.menu = !self.menu
          @gpuix.notify()
        },
        test_id="menu-trigger",
      ),
    ],
    menu_content,
    self.menu,
    fn(_) {
      self.menu = false
      @gpuix.notify()
    },
    test_id="menu",
  )
  let interactions = card(p, [
    section_title(p, "Overlays", hint="tooltip, popover, modal portal"),
    hbox(
      [
        popover_node,
        ghost_button(
          p,
          "Open modal",
          fn(_) {
            self.modal = true
            @gpuix.notify()
          },
          test_id="modal-open",
        ),
      ],
      gap=10,
    ),
    @gpuix.el("div").sty(st().height("1px").bg(p.line)),
    hbox(
      [
        @gpuix.img("", width=96, height=96)
        .test_id("gradient")
        .sty(
          st()
          .width("96px")
          .height("96px")
          .radius(10)
          .bg(p.sunken)
          .border(p.line),
        ),
        vbox(
          [
            text_node("Raw pixels", p.ink, size=13, weight=600),
            muted(
              p,
              "set_image_pixels() paints packed RGBA straight into the img node, no data URL.",
              size=11,
            ),
          ],
          gap=4,
        ),
      ],
      gap=12,
    ),
  ])
  let docs = card(p, [
    section_title(p, "Primitives", hint="markdown, code, diff"),
    @gpuix.el("div")
    .sty(st().padding(4).radius(8).bg(p.sunken))
    .child(
      @gpuix.markdown_view(
        "**markdown** renders headings, lists, `code` and links.\n\n- one\n- two\n- three",
      ),
    ),
    @gpuix.el("div")
    .sty(st().padding(4).radius(8).bg(p.sunken))
    .child(
      @gpuix.code_view(
        "let app = App::new()\n@gpuix.mount(app.view)\n// GPUI window opens",
      ),
    ),
    @gpuix.el("div")
    .sty(st().padding(4).radius(8).bg(p.sunken))
    .child(
      @gpuix.diff_view(
        "--- a/main.mbt\n" +
        "+++ b/main.mbt\n" +
        "@@ -1,3 +1,3 @@\n" +
        "-fn main {\n" +
        "-  println(\"hi\")\n" +
        "-}\n" +
        "+fn main {\n" +
        "+  println(\"hello from MoonBit\")\n" +
        "+}\n",
      ),
    ),
  ])
  let long_rows = []
  for index in 0..<40 {
    long_rows.push(
      hbox(
        [
          pill(p, "#" + (index + 1).to_string(), p.faint),
          muted(
            p,
            "Scroller row " +
            (index + 1).to_string() +
            " — drag the native scrollbar.",
            size=12,
          ),
        ],
        gap=10,
      ),
    )
  }
  let long_card = card(p, [
    section_title(p, "Scroller", hint="40 rows, native scrollbar"),
    @gpuix.el("div")
    .sty(st().display("flex").direction("column").height("220px"))
    .child(@gpuix.scroller(long_rows, pad="2px", gap=4, test_id="long-list")),
  ])
  let toast = if self.toast.is_empty() {
    @gpuix.el("div")
  } else {
    card(p, [
      hbox(
        [
          pill(p, "toast", p.success),
          muted(p, self.toast, size=12),
          spacer(),
          quiet_button(p, "Dismiss", fn(_) {
            self.toast = ""
            @gpuix.notify()
          }),
        ],
        gap=10,
      ),
    ])
  }
  vbox(
    [
      hbox([todo_card, vbox([progress_card, aux_card], gap=12)], gap=12),
      interactions,
      docs,
      long_card,
      toast,
    ],
    gap=16,
  )
}

///|
fn App::timeline_page(self : App, p : Palette) -> @gpuix.Node {
  let running = self.timer_id != 0
  let clock = card(
    p,
    [
      hbox(
        [
          section_title(
            p,
            "Stopwatch",
            hint="setInterval through the FFI bridge",
          ),
          spacer(),
          pill(
            p,
            if running {
              "running"
            } else {
              "stopped"
            },
            if running {
              p.success
            } else {
              p.dim
            },
          ),
        ],
        gap=10,
      ),
      text_node(format_ms(self.timer_ms), p.ink, size=52, weight=700).test_id(
        "timer",
      ),
      hbox(
        [
          primary_button(
            p,
            if running {
              "Stop"
            } else {
              "Start"
            },
            fn(_) { self.toggle_timer() },
            test_id="timer-toggle",
          ),
          ghost_button(p, "Lap", fn(_) { self.lap() }, test_id="timer-lap"),
          quiet_button(
            p,
            "Reset",
            fn(_) { self.reset_timer() },
            test_id="timer-reset",
          ),
        ],
        gap=8,
      ),
      muted(
        p,
        "A JS interval calls back into MoonBit with notify(), which re-renders this page.",
        size=11,
      ),
    ],
    pad=20,
  )
  let lap_rows = []
  if self.laps.length() == 0 {
    lap_rows.push(muted(p, "No laps yet.", size=12))
  }
  let mut index = self.laps.length() - 1
  while index >= 0 {
    lap_rows.push(
      hbox(
        [
          pill(p, "Lap " + (index + 1).to_string(), p.accent),
          muted(p, format_ms(self.laps[index]), size=12),
        ],
        gap=10,
      ),
    )
    index = index - 1
  }
  let laps = card(
    p,
    [section_title(p, "Laps"), vbox(lap_rows, gap=6)],
    min_width="300px",
  )
  let log = card(p, [
    hbox([section_title(p, "Event log", hint="shared with Overview")]),
    @gpuix.el("div")
    .sty(st().display("flex").direction("column").height("220px"))
    .child(
      @gpuix.scroller(
        self.log_nodes(p),
        pad="2px",
        gap=6,
        test_id="timeline-log",
      ),
    ),
  ])
  vbox(
    [
      clock,
      hbox([laps, log], gap=12).sty(
        st().display("flex").direction("row").gap(12).align("start"),
      ),
    ],
    gap=16,
  )
}

///|
fn App::settings_page(self : App, p : Palette) -> @gpuix.Node {
  let theme_buttons = []
  for pair in [("dark", "Dark"), ("light", "Light"), ("nord", "Nord")] {
    let (key, label) = pair
    let handler = fn(_) { self.set_theme(key) }
    if self.theme == key {
      theme_buttons.push(
        primary_button(p, label, handler, test_id="theme-" + key),
      )
    } else {
      theme_buttons.push(
        ghost_button(p, label, handler, test_id="theme-" + key),
      )
    }
  }
  let accent_buttons = []
  for
    pair in [
      ("theme", "Theme"),
      ("indigo", "Indigo"),
      ("emerald", "Emerald"),
      ("amber", "Amber"),
      ("rose", "Rose"),
      ("sky", "Sky"),
    ] {
    let (key, label) = pair
    let handler = fn(_) { self.set_accent(key) }
    if self.accent == key {
      accent_buttons.push(
        primary_button(p, label, handler, test_id="accent-" + key),
      )
    } else {
      accent_buttons.push(
        ghost_button(p, label, handler, test_id="accent-" + key),
      )
    }
  }
  let appearance = card(p, [
    section_title(
      p,
      "Appearance",
      hint="set_css_vars() and inline palette together",
    ),
    muted(p, "Theme", size=11),
    hbox(theme_buttons, gap=8),
    muted(p, "Accent", size=11),
    hbox(accent_buttons, gap=6),
  ])
  let typography = card(p, [
    section_title(p, "Typography", hint="font scale"),
    hbox(
      [
        ghost_button(
          p,
          "A−",
          fn(_) {
            self.nudge_font(-1)
            @gpuix.notify()
          },
          test_id="font-minus",
        ),
        text_node((13 + self.font_scale).to_string() + "px", p.ink, size=13),
        ghost_button(
          p,
          "A+",
          fn(_) {
            self.nudge_font(1)
            @gpuix.notify()
          },
          test_id="font-plus",
        ),
      ],
      gap=10,
    ),
  ])
  let windowing = card(p, [
    section_title(p, "Window", hint="native window calls"),
    hbox(
      [
        ghost_button(
          p,
          "Fullscreen",
          fn(_) {
            @gpuix.toggle_fullscreen()
            self.log("toggle fullscreen")
            @gpuix.notify()
          },
          test_id="win-toggle-fullscreen",
        ),
        ghost_button(
          p,
          "Minimize",
          fn(_) {
            @gpuix.minimize_window()
            self.log("minimize")
            @gpuix.notify()
          },
          test_id="win-minimize",
        ),
        ghost_button(
          p,
          "Zoom",
          fn(_) {
            @gpuix.zoom_window()
            self.log("zoom")
            @gpuix.notify()
          },
          test_id="win-zoom",
        ),
        ghost_button(
          p,
          "Set title",
          fn(_) {
            @gpuix.set_window_title("MoonBit demo · " + self.theme)
            self.log("window title set")
            @gpuix.notify()
          },
          test_id="win-title",
        ),
      ],
      gap=8,
    ),
    muted(
      p,
      "Size " +
      self.last_width.to_string() +
      "×" +
      self.last_height.to_string(),
      size=11,
    ),
  ])
  let diagnostics = card(p, [
    section_title(p, "Diagnostics", hint="GPUI frame overlay and focus dim"),
    hbox(
      [
        ghost_button(
          p,
          "Cycle overlay",
          fn(_) { self.cycle_overlay() },
          test_id="overlay",
        ),
        pill(p, self.overlay, p.accent),
        ghost_button(
          p,
          if self.focus_dim {
            "Focus dim on"
          } else {
            "Focus dim off"
          },
          fn(_) { self.toggle_focus_dim() },
          test_id="focus-dim",
        ),
      ],
      gap=8,
    ),
    muted(
      p,
      "Media query (width < 900px): " + self.media_narrow.to_string(),
      size=11,
    ),
    muted(p, "Terminal mode: " + @gpuix.is_terminal().to_string(), size=11),
  ])
  let updates = card(p, [
    section_title(p, "Updates", hint="gpuix-svelte/update"),
    muted(
      p,
      if self.update_state.is_empty() {
        "Not checked yet."
      } else {
        self.update_state
      },
      size=12,
    ),
    hbox(
      [
        ghost_button(
          p,
          "Check for updates",
          fn(_) { self.check_updates() },
          test_id="update-check",
        ),
        match self.update {
          Some(found) => pill(p, found.version, p.warning)
          None => @gpuix.el("div")
        },
      ],
      gap=10,
    ),
    muted(
      p,
      "In a development run check_for_update() resolves to null.",
      size=11,
    ),
  ])
  let files = card(p, [
    section_title(p, "Files", hint="platform file picker"),
    hbox(
      [
        ghost_button(
          p,
          "Pick files…",
          fn(_) { self.pick_files() },
          test_id="pick-files",
        ),
        muted(
          p,
          if self.picks.is_empty() {
            "nothing picked"
          } else {
            self.picks
          },
          size=11,
        ),
      ],
      gap=10,
    ),
  ])
  let selection = card(p, [
    section_title(p, "Selection", hint="on_selection_change"),
    text_node(demo_text(), p.ink, size=13),
    muted(
      p,
      if self.selection.is_empty() {
        "Select some text above."
      } else {
        "Selected: " + self.selection
      },
      size=11,
    ),
  ])
  let vars = card(p, [
    section_title(p, "CSS variables", hint="var(--accent) from set_css_vars"),
    @gpuix.el("div")
    .sty(
      st()
      .padding(14)
      .radius(10)
      .bg("var(--surface-raised)")
      .border("var(--accent)")
      .color("var(--accent)"),
    )
    .child(
      text_node(
        "This box reads var(--surface-raised) and var(--accent).",
        "var(--accent)",
        size=12,
      ),
    ),
  ])
  vbox(
    [
      hbox([appearance, typography], gap=12),
      hbox([windowing, diagnostics], gap=12),
      hbox([updates, files], gap=12),
      selection,
      vars,
    ],
    gap=16,
  )
}

///|
fn about_page(p : Palette) -> @gpuix.Node {
  let intro = card(p, [
    section_title(p, "MoonBit × gpuix-svelte", hint="experimental bindings"),
    @gpuix.markdown_view(
      "# Desktop apps from MoonBit\n\n" +
      "This demo is a **MoonBit** program. It builds a virtual tree with a small DSL, " +
      "and a Svelte host (`runtime/host.svelte`) paints it into a native GPUI window " +
      "through **gpuix-svelte**.\n\n" +
      "- Events: GPUI → Svelte → MoonBit → re-render\n" +
      "- Components: Scroller, Portal, Tooltip, Popover\n" +
      "- Native API: window, focus, images, fonts, selection, media queries\n" +
      "- Packaging: update checks, file prompts, build and automation escape hatches",
    ),
  ])
  let snippet = card(p, [
    section_title(p, "Hello, window", hint="the whole entry point"),
    @gpuix.el("div")
    .sty(st().padding(6).radius(8).bg(p.sunken))
    .child(
      @gpuix.code_view(
        "fn main {\n" +
        "  let app = App::new()\n" +
        "  @gpuix.mount(fn () { app.view() })\n" +
        "}",
      ),
    ),
  ])
  let api = card(p, [
    section_title(p, "Bound surface", hint="in addition to raw_call()"),
    vbox(
      [
        muted(
          p,
          "mount, notify, MountOptions, on_window_key, on_selection_change",
          size=12,
        ),
        muted(
          p,
          "window: title, activate, minimize, zoom, fullscreen, focus, scroll",
          size=12,
        ),
        muted(
          p,
          "renderer: CSS variables, focus dim, debug overlay, media queries",
          size=12,
        ),
        muted(
          p,
          "media: set_image, set_image_pixels, register_font, selection",
          size=12,
        ),
        muted(
          p,
          "components: Scroller, Portal, Tooltip, Popover, all GPUI tags",
          size=12,
        ),
        muted(p, "search: find_ranges, TextSearch", size=12),
        muted(
          p,
          "update, build, test harness, automation, raw_call escape hatch",
          size=12,
        ),
      ],
      gap=6,
    ),
  ])
  let diff = card(p, [
    section_title(p, "Diff primitive"),
    @gpuix.diff_view(
      "--- a/count.mbt\n" +
      "+++ b/count.mbt\n" +
      "@@ -1,2 +1,3 @@\n" +
      "-let count = 0\n" +
      "-println(count)\n" +
      "+let mut count = 0\n" +
      "+count = count + 1\n" +
      "+println(count)\n",
    ),
  ])
  vbox(
    [
      intro,
      hbox([snippet, api], gap=12),
      diff,
      muted(
        p,
        "Apache-2.0 · gmlewis/gpuix-svelte · built with Bun and MoonBit",
        size=11,
      ),
    ],
    gap=16,
  )
}

///|
fn App::modal_overlay(self : App, p : Palette) -> @gpuix.Node {
  let dialog = card(
      p,
      [
        hbox(
          [
            section_title(
              p,
              "Modal via Portal",
              hint="paints on top of the window",
            ),
            spacer(),
            quiet_button(
              p,
              "✕",
              fn(_) {
                self.modal = false
                @gpuix.notify()
              },
              test_id="modal-close-x",
            ),
          ],
          gap=10,
        ),
        muted(
          p,
          "Portal hangs this card off the root natively. Escape closes it, and so does a click on the backdrop.",
          size=12,
        ),
        hbox(
          [
            primary_button(
              p,
              "Close",
              fn(_) {
                self.modal = false
                self.log("modal closed")
                @gpuix.notify()
              },
              test_id="modal-close",
            ),
            ghost_button(p, "Stay", fn(_) {
              self.modal = false
              @gpuix.notify()
            }),
          ],
          gap=8,
        ),
      ],
      pad=20,
      gap=14,
    )
    .attr("hitbox", "self")
    .sty(
      st()
      .width("420px")
      .bg(p.raised)
      .border(p.line)
      .radius(14)
      .padding(20)
      .display("flex")
      .direction("column")
      .gap(14),
    )
  @gpuix.portal([
    @gpuix.el("div")
    .on_click(fn(_) {
      self.modal = false
      @gpuix.notify()
    })
    .sty(
      st()
      .width("100%")
      .height("100%")
      .bg("rgba(0, 0, 0, 0.55)")
      .display("flex")
      .align("center")
      .justify("center"),
    )
    .child(dialog),
  ])
}
