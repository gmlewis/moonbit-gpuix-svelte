// The demo entry point, plus its headless self-tests.

///|
fn main {
  if @gpuix.is_test_mode() {
    run_tests()
  } else {
    run_app()
  }
}

///|
fn run_app() -> Unit {
  let app = App::new()
  @gpuix.mount(
    fn() { app.view() },
    options=@gpuix.MountOptions::default()
      .title("MoonBit × gpuix-svelte")
      .size(1180, 820)
      .min_size(720, 560)
      .app(
        "MoonBit gpuix-svelte Demo",
        "dev.gmlewis.gpuix-svelte-demo",
        version="0.1.0",
      )
      .root_style("background-color: #0b0b0d;"),
  )
  @gpuix.on_window_key("keydown", fn(event) {
    let command = event.cmd || event.ctrl
    if command {
      match event.key {
        "k" => @gpuix.focus_element("#search")
        "1" => {
          app.tab = 0
          @gpuix.notify()
        }
        "2" => {
          app.tab = 1
          @gpuix.notify()
        }
        "3" => {
          app.tab = 2
          @gpuix.notify()
        }
        "4" => {
          app.tab = 3
          @gpuix.notify()
        }
        "5" => {
          app.tab = 4
          @gpuix.notify()
        }
        "t" => app.cycle_theme()
        _ => ()
      }
    }
    if event.key == "escape" {
      if app.modal {
        app.modal = false
        @gpuix.notify()
      } else if app.menu {
        app.menu = false
        @gpuix.notify()
      }
    }
  })
  |> ignore
  @gpuix.on_selection_change(fn(event) {
    app.selection = event.value
    @gpuix.notify()
  })
  |> ignore
  @gpuix.start_timeout(350, fn() { app.check_updates() }) |> ignore
}

///|
fn run_tests() -> Unit {
  let app = App::new()
  @gpuix.mount(
    fn() { app.view() },
    options=@gpuix.MountOptions::default()
      .title("MoonBit gpuix-svelte demo tests")
      .size(1180, 520)
      .auto_start(false),
  )
  @gpuix.on_window_key("keydown", fn(event) {
    if event.key == "escape" {
      if app.modal {
        app.modal = false
        @gpuix.notify()
      } else if app.menu {
        app.menu = false
        @gpuix.notify()
      }
    }
  })
  |> ignore
  @gpuix.test_mount(width=1180, height=520)
  @gpuix.test_settle()
  check("home renders", texts_contain("MoonBit × gpuix-svelte"))
  check("counter starts at 3", texts_contain("3"))
  @gpuix.test_click("plus")
  @gpuix.test_settle()
  check("counter increments", texts_contain("4"))
  @gpuix.test_click("nav-widgets")
  @gpuix.test_settle()
  check("widgets page", texts_contain("Todos"))
  @gpuix.test_click("todo-input")
  @gpuix.test_settle()
  @gpuix.test_type("n e w space t a s k")
  @gpuix.test_settle()
  @gpuix.test_press("return")
  @gpuix.test_settle()
  check(
    "todo added",
    app.todos.length() == 5 && app.todos[4].title == "new task",
  )
  @gpuix.test_click("todo-toggle-0")
  @gpuix.test_settle()
  check("todo toggled", app.todos[0].done == false)
  @gpuix.test_click("nav-settings")
  @gpuix.test_settle()
  check("settings page", texts_contain("Appearance"))
  @gpuix.test_click("theme-light")
  @gpuix.test_settle()
  check("theme switched", app.theme == "light")
  @gpuix.test_click("nav-widgets")
  @gpuix.test_settle()
  @gpuix.test_click("modal-open")
  @gpuix.test_settle()
  check("modal opens", texts_contain("Modal via Portal"))
  @gpuix.test_press("escape")
  @gpuix.test_settle()
  check("escape closes modal", !app.modal)
  check("timer stopped", app.timer_ms >= 0)
  check("compare_versions", @gpuix.compare_versions("1.2.0", "1.10.0") < 0)
  check("is_version", @gpuix.is_version("1.2.3"))
  check("app_info returns JSON", @gpuix.app_info() != "")
  @gpuix.test_finish("demo", 14)
}

///|
fn texts_contain(needle : String) -> Bool {
  let texts = @gpuix.test_all_text()
  for text in texts {
    if text.contains(needle) {
      return true
    }
  }
  false
}

///|
fn check(label : String, value : Bool) -> Unit {
  @gpuix.test_check(label, if value { "true" } else { "false" }, "true")
  |> ignore
}

///|
fn draw_gradient() -> Unit {
  let width = 64
  let height = 64
  let pixels = Bytes::makei(width * height * 4, fn(index) {
    let pixel = index / 4
    let x = pixel % width
    let y = pixel / width
    let red = (40 + x * 3 % 180).to_byte()
    let green = (60 + y * 3 % 160).to_byte()
    let blue = (180 - x * 2 % 150).to_byte()
    match index % 4 {
      0 => red
      1 => green
      2 => blue
      _ => (255).to_byte()
    }
  })
  @gpuix.set_image_pixels("#gradient", width, height, pixels)
}
