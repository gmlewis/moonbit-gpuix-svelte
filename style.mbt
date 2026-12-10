// A tiny CSS-text builder for gpuix-svelte's inline styles.
//
// gpuix-svelte parses the same `style`, `hover`, `active` and `focus-visible`
// attributes a browser would see, so MoonBit builds CSS text rather than the
// renderer's internal camelCase style objects. That keeps the surface stable
// and readable.

///|
/// A style with base declarations and the three pseudo-state variants GPUI
/// handles natively.
pub struct Style {
  base : Array[(String, String)]
  hover : Array[(String, String)]
  active : Array[(String, String)]
  focus : Array[(String, String)]
}

///|
/// An empty style.
pub fn Style::new() -> Style {
  { base: [], hover: [], active: [], focus: [], }
}

///|
/// Sets one declaration in the base state.
pub fn Style::set(self : Style, property : String, value : String) -> Style {
  set_decl(self.base, property, value)
  self
}

///|
/// Sets a `px` length.
pub fn Style::px(self : Style, property : String, value : Int32) -> Style {
  self.set(property, value.to_string() + "px")
}

///|
/// Sets a percentage.
pub fn Style::pct(self : Style, property : String, value : Double) -> Style {
  self.set(property, value.to_string() + "%")
}

///|
/// Sets a raw CSS value.
pub fn Style::raw(self : Style, property : String, value : String) -> Style {
  self.set(property, value)
}

///|
/// A declaration that only applies while the pointer hovers the element.
pub fn Style::hover_decl(
  self : Style,
  property : String,
  value : String,
) -> Style {
  set_decl(self.hover, property, value)
  self
}

///|
/// A declaration that only applies while the element is pressed.
pub fn Style::active_decl(
  self : Style,
  property : String,
  value : String,
) -> Style {
  set_decl(self.active, property, value)
  self
}

///|
/// A declaration that only applies while the element has keyboard focus.
pub fn Style::focus_decl(
  self : Style,
  property : String,
  value : String,
) -> Style {
  set_decl(self.focus, property, value)
  self
}

///|
/// Convenience: `display`.
pub fn Style::display(self : Style, value : String) -> Style {
  self.set("display", value)
}

///|
/// Convenience: `flex-direction`.
pub fn Style::direction(self : Style, value : String) -> Style {
  self.set("flex-direction", value)
}

///|
/// Convenience: `align-items`.
pub fn Style::align(self : Style, value : String) -> Style {
  self.set("align-items", value)
}

///|
/// Convenience: `justify-content`.
pub fn Style::justify(self : Style, value : String) -> Style {
  self.set("justify-content", value)
}

///|
/// Convenience: `gap` in px.
pub fn Style::gap(self : Style, value : Int32) -> Style {
  self.px("gap", value)
}

///|
/// Convenience: `padding` in px.
pub fn Style::padding(self : Style, value : Int32) -> Style {
  self.px("padding", value)
}

///|
/// Convenience: horizontal and vertical padding.
pub fn Style::padding_xy(self : Style, x : Int32, y : Int32) -> Style {
  self.set("padding", y.to_string() + "px " + x.to_string() + "px")
}

///|
/// Convenience: `margin` in px.
pub fn Style::margin(self : Style, value : Int32) -> Style {
  self.px("margin", value)
}

///|
/// Convenience: `width` from a raw CSS value (`100%`, `auto`, `320px`).
pub fn Style::width(self : Style, value : String) -> Style {
  self.set("width", value)
}

///|
/// Convenience: `height` from a raw CSS value.
pub fn Style::height(self : Style, value : String) -> Style {
  self.set("height", value)
}

///|
/// Convenience: `min-width`.
pub fn Style::min_width(self : Style, value : String) -> Style {
  self.set("min-width", value)
}

///|
/// Convenience: `max-width`.
pub fn Style::max_width(self : Style, value : String) -> Style {
  self.set("max-width", value)
}

///|
/// Convenience: `min-height`.
pub fn Style::min_height(self : Style, value : String) -> Style {
  self.set("min-height", value)
}

///|
/// Convenience: `flex-grow`.
pub fn Style::grow(self : Style, value : Double) -> Style {
  self.set("flex-grow", value.to_string())
}

///|
/// Convenience: `flex-basis`.
pub fn Style::basis(self : Style, value : String) -> Style {
  self.set("flex-basis", value)
}

///|
/// Convenience: `border-radius` in px.
pub fn Style::radius(self : Style, value : Int32) -> Style {
  self.px("border-radius", value)
}

///|
/// Convenience: a one-pixel border, spelled the way GPUI wants it.
pub fn Style::border(self : Style, color : String) -> Style {
  self
  .set("border-width", "1px")
  .set("border-style", "solid")
  .set("border-color", color)
}

///|
/// Convenience: `background-color`.
pub fn Style::bg(self : Style, color : String) -> Style {
  self.set("background-color", color)
}

///|
/// Convenience: `color`.
pub fn Style::color(self : Style, color : String) -> Style {
  self.set("color", color)
}

///|
/// Convenience: `font-size` in px.
pub fn Style::font_size(self : Style, value : Int32) -> Style {
  self.px("font-size", value)
}

///|
/// Convenience: `font-weight`.
pub fn Style::font_weight(self : Style, value : Int32) -> Style {
  self.set("font-weight", value.to_string())
}

///|
/// Convenience: `opacity`.
pub fn Style::opacity(self : Style, value : Double) -> Style {
  self.set("opacity", value.to_string())
}

///|
/// Convenience: `overflow`.
pub fn Style::overflow(self : Style, value : String) -> Style {
  self.set("overflow", value)
}

///|
/// Convenience: `position`.
pub fn Style::position(self : Style, value : String) -> Style {
  self.set("position", value)
}

///|
/// Convenience: `cursor`.
pub fn Style::cursor(self : Style, value : String) -> Style {
  self.set("cursor", value)
}

///|
/// The base-state CSS text, or `""`.
pub fn Style::base_css(self : Style) -> String {
  decls_css(self.base)
}

///|
/// The hover-state CSS text, or `""`.
pub fn Style::hover_css(self : Style) -> String {
  decls_css(self.hover)
}

///|
/// The active-state CSS text, or `""`.
pub fn Style::active_css(self : Style) -> String {
  decls_css(self.active)
}

///|
/// The focus-state CSS text, or `""`.
pub fn Style::focus_css(self : Style) -> String {
  decls_css(self.focus)
}

///|
/// Replaces or appends one declaration.
fn set_decl(
  decls : Array[(String, String)],
  property : String,
  value : String,
) -> Unit {
  let mut found = false
  for i in 0..<decls.length() {
    if decls[i].0 == property {
      decls[i] = (property, value)
      found = true
    }
  }
  if !found {
    decls.push((property, value))
  }
}

///|
/// Joins declarations into CSS text.
fn decls_css(decls : Array[(String, String)]) -> String {
  let buffer = StringBuilder()
  for pair in decls {
    buffer.write_string(pair.0)
    buffer.write_string(": ")
    buffer.write_string(pair.1)
    buffer.write_string("; ")
  }
  buffer.to_string()
}
