extends Control
## One action button (hud-build, Oct 14, 2026). Shows whatever sits in its bar slot (a spell or an item, looked up
## by id in UiContent): the icon, the key top-left, a count bottom-right, a dark clockwise cooldown sweep with the
## seconds left, a lighter sweep during the global cooldown, red when there is no target in range, blue when there
## isn't enough mana, and a glow border for a proc. Everything is drawn from the theme. Click = use (UiActions),
## right-click = clear, drag = move to another slot, drop a spell or item on it = bind (the drag payload is a small
## dictionary {type, id, from_bar, from_slot}, never a node, so the same request can later go to a server).

const U := preload("res://scripts/hud/widgets/hud_util.gd")

var bar_id: String = "main"
var index: int = 0
var key_text: String = ""
var px: float = 52.0
var proc: bool = false
var _hover: bool = false
var _pressed: bool = false


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_STOP
	focus_mode = Control.FOCUS_NONE


func _get_minimum_size() -> Vector2:
	return Vector2(px, px)


func payload() -> Dictionary:
	return UiState.slot(bar_id, index)


func _notification(what: int) -> void:
	if what == NOTIFICATION_MOUSE_ENTER:
		_hover = true
		var p := payload()
		if not p.is_empty():
			U.show_tip(self, str(p["type"]), str(p["id"]))
		queue_redraw()
	elif what == NOTIFICATION_MOUSE_EXIT:
		_hover = false
		_pressed = false
		U.hide_tip(self)
		queue_redraw()


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_pressed = true
			elif _pressed:
				_pressed = false
				UiActions.request_slot(bar_id, index)
			queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_RIGHT and mb.pressed:
			UiActions.request_clear(bar_id, index)
			U.hide_tip(self)
			accept_event()


## Cooldown left (s) and how much of it is still to go (0..1); the global cooldown counts when it is longer.
func cooldown_state() -> Vector2:
	var p := payload()
	if p.is_empty():
		return Vector2.ZERO
	var id := str(p["id"])
	var left := UiState.cooldown_left(id)
	var frac := UiState.cooldown_frac(id)
	return Vector2(left, frac)


func gcd_frac() -> float:
	var p := payload()
	if p.is_empty() or str(p["type"]) != "spell":
		return 0.0
	if not bool(UiContent.get_def("spell", str(p["id"])).get("gcd", false)):
		return 0.0
	return UiState.gcd_frac()


## "" (fine), "no_resource" or "no_target": why it's tinted.
func usable_state() -> String:
	var p := payload()
	if p.is_empty() or str(p["type"]) != "spell":
		return ""
	var def: Dictionary = UiContent.get_def("spell", str(p["id"]))
	var cost: Dictionary = def.get("cost", {})
	if float(cost.get("amount", 0.0)) > float(UiState.unit("player").get("power", 0.0)):
		return "no_resource"
	if float(def.get("range", 0.0)) > 0.0 and not UiState.has_unit("target"):
		return "no_target"
	return ""


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, Vector2(px, px))
	draw_style_box(get_theme_stylebox("slot_hover" if _hover else "slot", "HudParts"), r)
	var p := payload()
	var inset := r.grow(-3.0)
	if not p.is_empty():
		var tex: Texture2D = UiContent.icon(str(p["type"]), str(p["id"]))
		var why := usable_state()
		var tint := Color.WHITE
		if why == "no_resource":
			tint = Color(0.55, 0.62, 1.0)
		elif why == "no_target":
			tint = Color(1.0, 0.55, 0.5)
		if _pressed:
			tint = tint.darkened(0.25)
		if tex:
			draw_texture_rect(tex, inset, false, tint)
		else:
			var nm := str(UiContent.get_def(str(p["type"]), str(p["id"])).get("name", "?"))
			draw_string(get_theme_font("font", "HudTitle"), Vector2(0, px * 0.62), nm.left(2), HORIZONTAL_ALIGNMENT_CENTER, px, int(px * 0.38), get_theme_color("title_gold", "HudColors"))
		if why == "no_resource":
			draw_rect(inset, get_theme_color("no_resource", "HudColors"), true)
		elif why == "no_target":
			draw_rect(inset, get_theme_color("out_of_range", "HudColors"), true)
		var cd := cooldown_state()
		var g := gcd_frac()
		if cd.y > 0.0 and cd.x >= UiState.gcd_left():
			U.pie(self, inset, cd.y, get_theme_color("cooldown_veil", "HudColors"))
			var f := get_theme_font("font", "HudNumber")
			var fs := int(px * 0.34)
			draw_string_outline(f, Vector2(0, px * 0.5 + fs * 0.36), U.short_time(cd.x), HORIZONTAL_ALIGNMENT_CENTER, px, fs, 4, Color.BLACK)
			draw_string(f, Vector2(0, px * 0.5 + fs * 0.36), U.short_time(cd.x), HORIZONTAL_ALIGNMENT_CENTER, px, fs, get_theme_color("border_gold_bright", "HudColors"))
		elif g > 0.0:
			U.pie(self, inset, g, get_theme_color("gcd_veil", "HudColors"))
		if str(p["type"]) == "item":
			var n := int(UiState.item_counts.get(str(p["id"]), 0))
			if n > 1:
				var nf := get_theme_font("font", "HudNumber")
				var ns := int(get_theme_constant("fs_number", "HudColors"))
				draw_string_outline(nf, Vector2(0, px - 5), str(n), HORIZONTAL_ALIGNMENT_RIGHT, px - 5, ns, 4, Color.BLACK)
				draw_string(nf, Vector2(0, px - 5), str(n), HORIZONTAL_ALIGNMENT_RIGHT, px - 5, ns, get_theme_color("text", "HudColors"))
	if proc:
		var gc := get_theme_color("proc_glow", "HudColors")
		draw_rect(r.grow(1.0), gc, false, 3.0)
		draw_rect(r.grow(4.0), Color(gc, 0.35), false, 3.0)
	if key_text != "":
		var kf := get_theme_font("font", "HudKey")
		var ks := int(get_theme_constant("fs_key", "HudColors"))
		draw_string_outline(kf, Vector2(5, ks + 3), key_text, HORIZONTAL_ALIGNMENT_LEFT, px - 8, ks, 4, Color.BLACK)
		draw_string(kf, Vector2(5, ks + 3), key_text, HORIZONTAL_ALIGNMENT_LEFT, px - 8, ks, get_theme_color("key_label", "HudColors"))


# --- drag and drop ---------------------------------------------------------------------------------------------------

func _get_drag_data(_at: Vector2) -> Variant:
	var p := payload()
	if p.is_empty() or HudService.edit_mode:
		return null
	var prev := TextureRect.new()
	prev.texture = UiContent.icon(str(p["type"]), str(p["id"]))
	prev.custom_minimum_size = Vector2(px, px)
	prev.size = Vector2(px, px)
	prev.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	prev.modulate.a = 0.8
	if get_viewport().gui_is_dragging():
		set_drag_preview(prev)
	else:
		prev.free()   # asked outside a real drag (a test): no preview
	U.hide_tip(self)
	return {"type": str(p["type"]), "id": str(p["id"]), "from_bar": bar_id, "from_slot": index}


func _can_drop_data(_at: Vector2, data: Variant) -> bool:
	return data is Dictionary and str((data as Dictionary).get("type", "")) in ["spell", "item"]


func _drop_data(_at: Vector2, data: Variant) -> void:
	var d: Dictionary = data
	if d.has("from_bar"):
		UiActions.request_move(str(d["from_bar"]), int(d["from_slot"]), bar_id, index)
	else:
		UiActions.request_bind(bar_id, index, {"type": str(d["type"]), "id": str(d["id"])})
