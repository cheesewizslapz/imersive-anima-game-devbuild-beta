extends Control
## One movable HUD piece (hud-build, Oct 14, 2026). Every HUD element sits inside one of these. It knows only:
## module_id, anchor (one of 9 screen points), offset (pixels from that point, at 1920x1080), scale and visible.
## Where it ends up = the anchor point on the screen + offset, lined up by the same point of the module itself
## (a "bottom_center" module with offset [0, -30] sits centred, 30 px above the bottom), so it stays put on any
## screen size or shape. In Edit Mode it shows an outline and its name, and can be dragged (snaps to an 8 px grid
## and to the screen centre lines), scaled with the mouse wheel and hidden with right-click.

signal changed(module_id: String)

const SNAP := 8.0
const ANCHOR_FRAC := {
	"top_left": Vector2(0, 0), "top_center": Vector2(0.5, 0), "top_right": Vector2(1, 0),
	"center_left": Vector2(0, 0.5), "center": Vector2(0.5, 0.5), "center_right": Vector2(1, 0.5),
	"bottom_left": Vector2(0, 1), "bottom_center": Vector2(0.5, 1), "bottom_right": Vector2(1, 1)}

var module_id: String = ""
var module_type: String = ""
var anchor: String = "top_left"
var offset: Vector2 = Vector2.ZERO
var module_scale: float = 1.0
var shown: bool = true
var fixed: bool = false              ## full-screen layers (combat text, nameplates): not movable
var full_width: bool = false         ## stretches across the screen (the XP bar)
var widget: Control
var editing: bool = false
var _drag: bool = false
var _drag_from: Vector2
var _pos_from: Vector2
var _frame: Control                  ## on top of the widget: catches the mouse and draws the outline in Edit Mode


func setup(id: String, data: Dictionary, w: Control) -> void:
	module_id = id
	name = "M_" + id
	module_type = str(data.get("type", ""))
	anchor = str(data.get("anchor", "top_left"))
	var off: Array = data.get("offset", [0, 0])
	offset = Vector2(float(off[0]), float(off[1])) if off.size() == 2 else Vector2.ZERO
	module_scale = float(data.get("scale", 1.0))
	shown = bool(data.get("visible", true))
	var opts: Dictionary = data.get("options", {})
	fixed = bool(opts.get("fixed", false))
	full_width = bool(opts.get("full_width", false))
	widget = w
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(w)
	w.minimum_size_changed.connect(place)
	_frame = Control.new()
	_frame.name = "EditFrame"
	_frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_frame.draw.connect(_draw_frame)
	_frame.gui_input.connect(_on_frame_input)
	add_child(_frame)


func _ready() -> void:
	var p := get_parent() as Control
	if p:
		p.resized.connect(place)
	place.call_deferred()


func _area() -> Vector2:
	var p := get_parent() as Control
	return p.size if p else get_viewport_rect().size


func place() -> void:
	if widget == null:
		return
	var area := _area()
	if fixed:
		position = Vector2.ZERO
		scale = Vector2.ONE
		size = area
		widget.position = Vector2.ZERO
		widget.size = area
	else:
		var ms := widget.get_combined_minimum_size()
		if full_width:
			ms.x = area.x / module_scale - absf(offset.x) * 2.0
		widget.position = Vector2.ZERO
		widget.size = ms
		size = ms
		scale = Vector2(module_scale, module_scale)
		var f: Vector2 = ANCHOR_FRAC.get(anchor, Vector2.ZERO)
		position = (area * f + offset - ms * module_scale * f).round()
	_frame.position = Vector2.ZERO
	_frame.size = size
	visible = shown or editing
	modulate.a = 1.0 if shown else 0.35
	_frame.queue_redraw()


## The offset that keeps the module where it is now (after a drag).
func _offset_from_position() -> Vector2:
	var f: Vector2 = ANCHOR_FRAC.get(anchor, Vector2.ZERO)
	return position - _area() * f + size * module_scale * f


## The anchor point nearest to where the module's centre is now (so a dragged module sticks to the closest side).
func _nearest_anchor() -> String:
	var c := (position + size * module_scale * 0.5) / _area()
	var col := 0 if c.x < 0.34 else (2 if c.x > 0.66 else 1)
	var row := 0 if c.y < 0.34 else (2 if c.y > 0.66 else 1)
	return ["top_left", "top_center", "top_right", "center_left", "center", "center_right",
		"bottom_left", "bottom_center", "bottom_right"][row * 3 + col]


func to_data() -> Dictionary:
	return {"anchor": anchor, "offset": [offset.x, offset.y], "scale": module_scale, "visible": shown}


func set_edit(on: bool) -> void:
	editing = on and not fixed
	_frame.mouse_filter = Control.MOUSE_FILTER_STOP if editing else Control.MOUSE_FILTER_IGNORE
	_frame.mouse_default_cursor_shape = Control.CURSOR_MOVE if editing else Control.CURSOR_ARROW
	if widget and widget.has_method("set_edit_preview"):
		widget.call("set_edit_preview", on)
	place()


func _on_frame_input(event: InputEvent) -> void:
	if not editing:
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_drag = true
				_drag_from = get_global_mouse_position()
				_pos_from = position
			elif _drag:
				_drag = false
				anchor = _nearest_anchor()
				offset = _offset_from_position().round()
				place()
				changed.emit(module_id)
			_frame.accept_event()
		elif mb.pressed and mb.button_index in [MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN]:
			module_scale = clampf(module_scale + (0.05 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else -0.05), 0.5, 2.0)
			place()
			changed.emit(module_id)
			_frame.accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_RIGHT:
			shown = not shown
			place()
			changed.emit(module_id)
			_frame.accept_event()
	elif event is InputEventMouseMotion and _drag:
		var p := _pos_from + (get_global_mouse_position() - _drag_from)
		var area := _area()
		var w := size * module_scale
		if Input.is_key_pressed(KEY_SHIFT) == false:
			p = (p / SNAP).round() * SNAP
			# stick to the screen's centre lines
			if absf(p.x + w.x * 0.5 - area.x * 0.5) < SNAP * 1.5:
				p.x = area.x * 0.5 - w.x * 0.5
			if absf(p.y + w.y * 0.5 - area.y * 0.5) < SNAP * 1.5:
				p.y = area.y * 0.5 - w.y * 0.5
		position = p.clamp(Vector2.ZERO, (area - w).max(Vector2.ZERO))
		_frame.queue_redraw()
		_frame.accept_event()


func _draw_frame() -> void:
	if not editing:
		return
	var c := get_theme_color("edit_outline_hot" if _drag else "edit_outline", "HudColors")
	_frame.draw_rect(Rect2(Vector2.ZERO, size), Color(c, 0.12), true)
	_frame.draw_rect(Rect2(Vector2.ZERO, size), c, false, 2.0 / module_scale)
	var f := get_theme_font("font", "Label")
	var label := "%s  %d%%%s" % [module_id, roundi(module_scale * 100.0), "" if shown else "  (hidden)"]
	_frame.draw_string(f, Vector2(4, 14), label, HORIZONTAL_ALIGNMENT_LEFT, -1, int(12.0 / module_scale), c)
