// Node constructors for gpuix-svelte's Svelte components.

///|
/// A scrolling column with a GPUI-drawn scrollbar.
pub fn scroller(
  children : Array[Node],
  gap~ : Int32 = 8,
  pad~ : String = "0",
  grow~ : Double = 1.0,
  scroll~ : Bool = true,
  follow~ : Bool = false,
  virtual_list~ : Bool = false,
  estimate~ : Int32 = 80,
  test_id~ : String = "",
) -> Node {
  let node = el("Scroller").children(children)
  node.attr_value("gap", Int(gap)) |> ignore
  node.attr("pad", pad) |> ignore
  node.attr_value("grow", Float(grow)) |> ignore
  node.attr_value("scroll", Bool(scroll)) |> ignore
  node.attr_value("follow", Bool(follow)) |> ignore
  node.attr_value("virtual", Bool(virtual_list)) |> ignore
  node.attr_value("estimate", Int(estimate)) |> ignore
  if test_id != "" {
    node.attr("testid", test_id) |> ignore
  }
  node
}

///|
/// A portal: children paint on top of the window wherever they are declared.
pub fn portal(children : Array[Node]) -> Node {
  el("Portal").children(children)
}

///|
/// A hover/focus tooltip around a trigger.
pub fn tooltip(
  trigger : Array[Node],
  content : String,
  side~ : String = "top",
  align~ : String = "center",
  gap~ : Int32 = 6,
  delay~ : Int32 = 300,
  open~ : Bool? = None,
  style~ : String = "",
  test_id~ : String = "",
) -> Node {
  let node = el("Tooltip")
    .children(trigger)
    .attr("content", content)
    .attr("side", side)
    .attr("align", align)
    .attr_value("gap", Int(gap))
    .attr_value("delay", Int(delay))
  match open {
    Some(value) => node.attr_value("open", Bool(value)) |> ignore
    None => node.attr_value("open", Json(@json.Json::null())) |> ignore
  }
  if style != "" {
    node.attr("style", style) |> ignore
  }
  if test_id != "" {
    node.attr("testid", test_id) |> ignore
  }
  node
}

///|
/// An anchored popover. `trigger` opens and closes it in app code; `on_close`
/// fires for Escape and for presses outside the panel.
pub fn popover(
  trigger : Array[Node],
  content : Array[Node],
  open : Bool,
  on_close : (Event) -> Unit,
  side~ : String = "bottom",
  align~ : String = "start",
  gap~ : Int32 = 4,
  position~ : @json.Json? = None,
  style~ : String = "",
  test_id~ : String = "",
) -> Node {
  let node = el("Popover")
    .children(trigger)
    .attr_value("open", Bool(open))
    .attr("side", side)
    .attr("align", align)
    .attr_value("gap", Int(gap))
    .on("close", on_close)
  for child in content {
    node.content_child(child) |> ignore
  }
  match position {
    Some(json) => node.attr_value("position", Json(json)) |> ignore
    None => ()
  }
  if style != "" {
    node.attr("style", style) |> ignore
  }
  if test_id != "" {
    node.attr("testid", test_id) |> ignore
  }
  node
}
