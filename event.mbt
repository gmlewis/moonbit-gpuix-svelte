// Events GPUI reports, as MoonBit sees them.
//
// The host serialises the relevant fields of a `GpuixEvent` to JSON and hands
// them to the event dispatcher. Handlers can ask for the event to be prevented
// or stopped; the host applies the answer to the real GPUI event afterwards.

///|
/// One GPUI event, flattened to the fields an app usually reads.
pub struct Event {
  mut type_ : String
  mut key : String
  mut key_char : String
  mut value : String
  mut button : Int32
  mut click_count : Int32
  mut x : Double
  mut y : Double
  mut width : Double
  mut height : Double
  mut delta_x : Double
  mut delta_y : Double
  mut editing : Bool
  mut is_held : Bool
  mut shift : Bool
  mut ctrl : Bool
  mut alt : Bool
  mut cmd : Bool
  mut paths : Array[String]
  mut prevented : Bool
  mut stopped : Bool
}

///|
/// An event with every field at its zero value.
pub fn Event::empty() -> Event {
  {
    type_: "",
    key: "",
    key_char: "",
    value: "",
    button: 0,
    click_count: 0,
    x: 0.0,
    y: 0.0,
    width: 0.0,
    height: 0.0,
    delta_x: 0.0,
    delta_y: 0.0,
    editing: false,
    is_held: false,
    shift: false,
    ctrl: false,
    alt: false,
    cmd: false,
    paths: [],
    prevented: false,
    stopped: false,
  }
}

///|
/// Parses the host's JSON payload. A malformed payload becomes an empty event
/// rather than a crash, so a handler always runs.
pub fn Event::from_json(source : String) -> Event {
  let event = Event::empty()
  let json = @json.parse(source) catch { _ => return event }
  match json {
    @json.Json::Object(fields) => {
      event.type_ = json_string(fields, "type")
      event.key = json_string(fields, "key")
      event.key_char = json_string(fields, "keyChar")
      event.value = json_string(fields, "value")
      event.button = json_int(fields, "button")
      event.click_count = json_int(fields, "clickCount")
      event.x = json_double(fields, "x")
      event.y = json_double(fields, "y")
      event.width = json_double(fields, "width")
      event.height = json_double(fields, "height")
      event.delta_x = json_double(fields, "deltaX")
      event.delta_y = json_double(fields, "deltaY")
      event.editing = json_bool(fields, "editing")
      event.is_held = json_bool(fields, "isHeld")
      event.shift = json_bool(fields, "shift")
      event.ctrl = json_bool(fields, "ctrl")
      event.alt = json_bool(fields, "alt")
      event.cmd = json_bool(fields, "cmd")
      event.paths = json_strings(fields, "paths")
    }
    _ => ()
  }
  event
}

///|
/// Asks the host to call `preventDefault()` on the GPUI event.
pub fn Event::prevent_default(self : Event) -> Unit {
  self.prevented = true
}

///|
/// Asks the host to call `stopPropagation()` on the GPUI event.
pub fn Event::stop_propagation(self : Event) -> Unit {
  self.stopped = true
}

///|
/// The action JSON the host applies after the handler returns.
pub fn Event::action_json(self : Event) -> String {
  @json.Json::object(
    [
      ("prevent", @json.Json::boolean(self.prevented)),
      ("stop", @json.Json::boolean(self.stopped)),
    ]
    |> Map::from_array,
  ).stringify()
}

///|
/// The event type (`click`, `change`, `keydown`, ...).
pub fn Event::kind(self : Event) -> String {
  self.type_
}

///|
/// True when a text field had focus for the same keystroke.
pub fn Event::is_editing(self : Event) -> Bool {
  self.editing
}

///|
fn json_string(fields : Map[String, @json.Json], key : String) -> String {
  match fields.get(key) {
    Some(@json.Json::String(s)) => s
    _ => ""
  }
}

///|
fn json_int(fields : Map[String, @json.Json], key : String) -> Int32 {
  match fields.get(key) {
    Some(@json.Json::Number(n, ..)) => n.to_int()
    _ => 0
  }
}

///|
fn json_double(fields : Map[String, @json.Json], key : String) -> Double {
  match fields.get(key) {
    Some(@json.Json::Number(n, ..)) => n
    _ => 0.0
  }
}

///|
fn json_bool(fields : Map[String, @json.Json], key : String) -> Bool {
  match fields.get(key) {
    Some(@json.Json::True) => true
    Some(@json.Json::False) => false
    _ => false
  }
}

///|
fn json_strings(
  fields : Map[String, @json.Json],
  key : String,
) -> Array[String] {
  match fields.get(key) {
    Some(@json.Json::Array(items)) => {
      let result = []
      for item in items {
        match item {
          @json.Json::String(s) => result.push(s)
          _ => ()
        }
      }
      result
    }
    _ => []
  }
}
