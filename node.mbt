// The virtual tree MoonBit builds for the host component to render.
//
// A `Node` is intentionally tiny: an element with raw attributes, a list of
// event names whose handlers live in a per-mount registry, and children. The
// JavaScript host turns each node into a gpuix-svelte element (or one of its
// components) and routes GPUI events back by an id made of the node's path.

///|
/// One attribute value. `Str` is by far the common case; `Json` is there for
/// the parts of gpuix-svelte that take structured props, such as a highlight
/// specification or a popover's window position.
pub enum AttrValue {
  Str(String)
  Int(Int32)
  Float(Double)
  Bool(Bool)
  Json(@json.Json)
}

///|
/// The type of a node in the virtual tree.
pub enum Node {
  Element(Element)
  Text(String)
}

///|
/// An element, gpuix-svelte component, or `text`/`markdown`/`code` primitive.
pub struct Element {
  tag : String
  attrs : Array[(String, AttrValue)]
  events : Array[(String, (Event) -> Unit)]
  children : Array[Node]
  content : Array[Node]
}

///|
/// A fresh element with no attributes or children.
pub fn el(tag : String) -> Node {
  Element({ tag, attrs: [], events: [], children: [], content: [], })
}

///|
/// A plain text node.
pub fn text(value : String) -> Node {
  Text(value)
}

///|
/// A `div` element.
pub fn div(children~ : Array[Node] = []) -> Node {
  let node = el("div")
  for child in children {
    node.child(child) |> ignore
  }
  node
}

///|
/// Appends one child and returns the node, for chaining.
pub fn Node::child(self : Node, child : Node) -> Node {
  match self {
    Element(e) => e.children.push(child)
    Text(_) => ()
  }
  self
}

///|
/// Appends several children.
pub fn Node::children(self : Node, children : Array[Node]) -> Node {
  for child in children {
    self.child(child) |> ignore
  }
  self
}

///|
/// Appends children to a component's secondary slot (a popover's panel).
pub fn Node::content_child(self : Node, child : Node) -> Node {
  match self {
    Element(e) => e.content.push(child)
    Text(_) => ()
  }
  self
}

///|
/// Sets a string attribute.
pub fn Node::attr(self : Node, name : String, value : String) -> Node {
  self.attr_value(name, Str(value))
}

///|
/// Sets an attribute of any supported type.
pub fn Node::attr_value(self : Node, name : String, value : AttrValue) -> Node {
  match self {
    Element(e) => {
      let mut found = false
      for i in 0..<e.attrs.length() {
        if e.attrs[i].0 == name {
          e.attrs[i] = (name, value)
          found = true
        }
      }
      if !found {
        e.attrs.push((name, value))
      }
    }
    Text(_) => ()
  }
  self
}

///|
/// Sets `class` to one space-separated class list.
pub fn Node::class(self : Node, names : String) -> Node {
  self.attr("class", names)
}

///|
/// Sets an inline CSS `style` attribute.
pub fn Node::style(self : Node, css : String) -> Node {
  self.attr("style", css)
}

///|
/// Sets the GPUI `testId`, used by headless tests to find the element.
pub fn Node::test_id(self : Node, id : String) -> Node {
  self.attr("testId", id)
}

///|
/// Registers a handler for one gpuix-svelte event name (`click`, `change`,
/// `keydown`, `mouseenter`, `auxclick`, ...).
pub fn Node::on(self : Node, event : String, handler : (Event) -> Unit) -> Node {
  match self {
    Element(e) => e.events.push((event, handler))
    Text(_) => ()
  }
  self
}

///|
/// A `click` handler.
pub fn Node::on_click(self : Node, handler : (Event) -> Unit) -> Node {
  self.on("click", handler)
}

///|
/// A right- or middle-click handler.
pub fn Node::on_aux_click(self : Node, handler : (Event) -> Unit) -> Node {
  self.on("auxclick", handler)
}

///|
/// A keyboard handler; the element needs a `tabIndex` to receive it.
pub fn Node::on_key_down(self : Node, handler : (Event) -> Unit) -> Node {
  self.on("keydown", handler)
}

///|
/// An input-editing handler; gpuix-svelte reports edits through `change`.
pub fn Node::on_change(self : Node, handler : (Event) -> Unit) -> Node {
  self.on("change", handler)
}

///|
/// A mouse-enter handler.
pub fn Node::on_mouse_enter(self : Node, handler : (Event) -> Unit) -> Node {
  self.on("mouseenter", handler)
}

///|
/// A mouse-leave handler.
pub fn Node::on_mouse_leave(self : Node, handler : (Event) -> Unit) -> Node {
  self.on("mouseleave", handler)
}

///|
/// Applies a style builder to the node.
pub fn Node::sty(self : Node, style : Style) -> Node {
  if style.base_css() != "" {
    self.attr("style", style.base_css()) |> ignore
  }
  if style.hover_css() != "" {
    self.attr("hover", style.hover_css()) |> ignore
  }
  if style.active_css() != "" {
    self.attr("active", style.active_css()) |> ignore
  }
  if style.focus_css() != "" {
    self.attr("focus-visible", style.focus_css()) |> ignore
  }
  self
}

///|
/// Makes an element a keyboard tab stop.
pub fn Node::tab_index(self : Node, index : Int32) -> Node {
  self.attr_value("tabIndex", Int(index))
}

///|
/// Builds a `div` that looks and behaves like a button: a tab stop, the
/// button role, and Enter/Space mapped to a click by gpuix-svelte.
pub fn button(label : String, on_click~ : ((Event) -> Unit)? = None) -> Node {
  let node = el("button").child(text(label))
  match on_click {
    Some(handler) => node.on_click(handler) |> ignore
    None => ()
  }
  node
}

///|
/// A single-line text input.
pub fn input(value : String, on_change~ : ((Event) -> Unit)? = None) -> Node {
  let node = el("input").attr("value", value)
  match on_change {
    Some(handler) => node.on_change(handler) |> ignore
    None => ()
  }
  node
}

///|
/// A multi-line text area.
pub fn textarea(value : String, on_change~ : ((Event) -> Unit)? = None) -> Node {
  let node = el("textarea").attr("value", value)
  match on_change {
    Some(handler) => node.on_change(handler) |> ignore
    None => ()
  }
  node
}

///|
/// A non-editable `text` primitive. Unlike a bare text node it can carry a
/// style, a test id, and events.
pub fn text_view(value : String) -> Node {
  el("text").child(text(value))
}

///|
/// A syntax-highlighted `code` primitive. It paints no surface of its own;
/// put it in a card or style the element itself.
pub fn code_view(source : String, language~ : String = "") -> Node {
  let node = el("code").attr("code", source)
  if language != "" {
    node.attr("language", language) |> ignore
  }
  node
}

///|
/// A `markdown` primitive. `source` is GitHub-flavoured markdown.
pub fn markdown_view(source : String) -> Node {
  el("markdown").attr("source", source)
}

///|
/// A `diff` primitive. `patch` is a unified git patch.
pub fn diff_view(patch : String) -> Node {
  el("diff").attr("patch", patch)
}

///|
/// An image. `src` may be a path, a `data:` URL, or an http(s) URL.
pub fn img(src : String, width~ : Int32 = 0, height~ : Int32 = 0) -> Node {
  let node = el("img").attr("src", src)
  if width > 0 {
    node.attr_value("width", Int(width)) |> ignore
  }
  if height > 0 {
    node.attr_value("height", Int(height)) |> ignore
  }
  node
}

///|
/// Renders a node to the JSON the host expects. `handlers` receives every
/// event handler, keyed by `"<path>|<event>"`.
pub fn Node::to_json(
  self : Node,
  handlers : Map[String, (Event) -> Unit],
  path : String,
) -> @json.Json {
  match self {
    Text(value) =>
      @json.Json::object(
        [
          ("kind", @json.Json::string("text")),
          ("value", @json.Json::string(value)),
        ]
        |> Map::from_array,
      )
    Element(e) => {
      let attrs = Map([])
      for pair in e.attrs {
        attrs.set(pair.0, attr_json(pair.1))
      }
      let events = []
      for pair in e.events {
        events.push(@json.Json::string(pair.0))
        handlers.set(path + "|" + pair.0, pair.1)
      }
      let children = []
      let mut index = 0
      for child in e.children {
        children.push(child.to_json(handlers, path + "." + index.to_string()))
        index = index + 1
      }
      let content = []
      let mut content_index = 0
      for child in e.content {
        content.push(
          child.to_json(handlers, path + "*" + content_index.to_string()),
        )
        content_index = content_index + 1
      }
      let fields = [
        ("kind", @json.Json::string("element")),
        ("id", @json.Json::string(path)),
        ("tag", @json.Json::string(e.tag)),
        ("attrs", @json.Json::object(attrs)),
        ("events", @json.Json::array(events)),
        ("children", @json.Json::array(children)),
        ("content", @json.Json::array(content)),
      ]
      @json.Json::object(fields |> Map::from_array)
    }
  }
}

///|
/// Converts an attribute value to JSON.
fn attr_json(value : AttrValue) -> @json.Json {
  match value {
    Str(s) => @json.Json::string(s)
    Int(i) => @json.Json::number(i.to_double())
    Float(d) => @json.Json::number(d)
    Bool(b) => @json.Json::boolean(b)
    Json(j) => j
  }
}
