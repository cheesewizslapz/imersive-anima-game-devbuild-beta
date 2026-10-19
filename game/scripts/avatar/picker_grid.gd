extends CanvasLayer
## The character picker grid (picker_grid, Oct 11, 2026): every character in data/characters/index.json as a
## scrolling grid of cards (reference picture, working id, height, status badge, "stand-in" when the model file
## is missing), a filter line (all / playable / assets) and, on the right, a 3D turntable of the highlighted one
## (its card picture when the 3D preview is off). Opened by the garage's card station (E); replaces the two-card
## card_picker.gd. Fully data-driven: a new record in the index shows up here with no code.
## Keys: arrows move, Enter picks, Tab changes the filter, Home/End, Page Up/Down, Esc or E closes.
## Mouse: hover highlights, click picks, the wheel scrolls.

const AVATAR := "res://scripts/avatar/avatar.gd"
const THUMB := "res://assets/characters/cards/%s_thumb.png"
const PORTRAIT := "res://assets/characters/portraits/%s.png"   ## merge v3.4: the body's front cut-out, first everywhere
const FILTERS: Array[String] = ["all", "playable", "assets"]
const TEAL := Color(0.25, 0.94, 0.85)
const GOLD := Color(1.0, 0.8, 0.32)
const INK := Color(0.06, 0.065, 0.09)
const LookB := preload("res://scripts/character/character_screen_style.gd")   ## v4.0: look B (was teal glass)
const CARD_W := 160.0
const THUMB_H := 128.0

var controller: Node
## The 3D turntable of the highlighted character (off = its card picture). Builds one avatar at a time.
var preview_3d: bool = true
var filter: String = "all"
var columns: int = 4
var highlight: String = ""
var cards: Dictionary = {}           ## id -> Button
var preview_builds: int = 0
var _player: Node
var _grid: GridContainer
var _scroll: ScrollContainer
var _filter_buttons: Dictionary = {}
var _count_label: Label
var _detail: Label
var _preview_pic: TextureRect
var _viewport: SubViewport
var _view_box: SubViewportContainer
var _pivot: Node3D
var _cam: Camera3D
var _preview_id: String = ""
var _preview_wait: float = -1.0
var _opened_at: int = 0
var _fitted_w: float = -1.0


func _ready() -> void:
	name = "character_picker"
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_opened_at = Time.get_ticks_msec()
	_player = controller.get("player") if controller else null
	if _player:
		_player.set("controls_enabled", false)
		if _player.has_method("release_mouse_buttons"):
			_player.call("release_mouse_buttons")
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var vp := get_viewport().get_visible_rect().size if get_viewport() else Vector2(1280, 720)
	var panel := PanelContainer.new()
	panel.theme = LookB.theme()
	panel.theme_type_variation = "CharBoard"
	panel.set_anchors_preset(Control.PRESET_FULL_RECT)
	var m := clampf(vp.x * 0.03, 12.0, 48.0)
	panel.offset_left = m
	panel.offset_right = -m
	panel.offset_top = m
	panel.offset_bottom = -m
	add_child(panel)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 18)
	panel.add_child(row)
	# --- left: title, filter line, the grid ---
	var left := VBoxContainer.new()
	left.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	left.add_theme_constant_override("separation", 8)
	row.add_child(left)
	var title := Label.new()
	title.text = "CHOOSE YOUR CHARACTER"
	title.theme_type_variation = "CharTitle"
	left.add_child(title)
	var bar := HBoxContainer.new()
	bar.add_theme_constant_override("separation", 6)
	left.add_child(bar)
	for f: String in FILTERS:
		var b := Button.new()
		b.name = "filter_" + f
		b.text = f.to_upper()
		b.focus_mode = Control.FOCUS_NONE
		b.toggle_mode = true
		b.theme_type_variation = "CharTab"
		b.pressed.connect(set_filter.bind(f))
		bar.add_child(b)
		_filter_buttons[f] = b
	_count_label = Label.new()
	_count_label.theme_type_variation = "CharDim"
	bar.add_child(_count_label)
	var keys := Label.new()
	keys.text = "arrows move   Enter picks   Tab filter   Esc closes"
	keys.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	keys.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	keys.theme_type_variation = "PickKeys"
	bar.add_child(keys)
	_scroll = ScrollContainer.new()
	_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_scroll.follow_focus = false
	left.add_child(_scroll)
	_grid = GridContainer.new()
	_grid.add_theme_constant_override("h_separation", 12)
	_grid.add_theme_constant_override("v_separation", 12)
	_scroll.add_child(_grid)
	# --- right: the preview and the highlighted one's details ---
	var right := VBoxContainer.new()
	var pw := clampf(vp.x * 0.24, 220.0, 360.0)
	right.custom_minimum_size = Vector2(pw, 0)
	right.add_theme_constant_override("separation", 8)
	row.add_child(right)
	var frame := PanelContainer.new()
	frame.theme_type_variation = "PickFrame"
	frame.custom_minimum_size = Vector2(pw, pw * 1.3)
	right.add_child(frame)
	_preview_pic = TextureRect.new()
	_preview_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_preview_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	frame.add_child(_preview_pic)
	if preview_3d:
		_make_turntable(frame, Vector2i(int(pw), int(pw * 1.3)))
	_detail = Label.new()
	_detail.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_detail.custom_minimum_size = Vector2(pw, 0)
	_detail.theme_type_variation = "CharValue"
	right.add_child(_detail)
	columns = maxi(2, int((vp.x - 2.0 * m - 92.0 - pw - 18.0 - 16.0) / (CARD_W + 12.0)))   # 92: the look-B board's margins
	_grid.columns = columns
	_build_cards()
	var cur := str(controller.get("current_id")) if controller else ""
	set_filter("all")
	if cards.has(cur):
		set_highlight(cur)


## Once laid out: as many columns as the grid's real width holds.
func _fit_columns() -> void:
	_fitted_w = _scroll.size.x
	var w := _scroll.size.x - 14.0   # less the scroll bar
	if w > CARD_W:
		columns = maxi(2, int((w + 12.0) / (CARD_W + 12.0)))
		_grid.columns = columns
		var cw := floorf((w - 12.0 * (columns - 1)) / columns)   # cards widen to fill the row
		var k := cw / CARD_W   # v4.0: and keep the card frame's shape (scaled evenly, the text stays inside it)
		for id: String in cards:
			var c: Button = cards[id]
			c.custom_minimum_size = (LookB.PICK_CARD * k).floor()
			var col := c.get_child(0) as Control
			col.offset_left = LookB.PICK_SAFE[0] * k
			col.offset_top = LookB.PICK_SAFE[1] * k
			col.offset_right = -LookB.PICK_SAFE[2] * k
			col.offset_bottom = -LookB.PICK_SAFE[3] * k


func _box(bg: Color, border: Color, width: int, radius: int, margin: float) -> StyleBoxFlat:
	var sb := StyleBoxFlat.new()
	sb.bg_color = bg
	sb.border_color = border
	sb.set_border_width_all(width)
	sb.set_corner_radius_all(radius)
	sb.set_content_margin_all(margin)
	return sb


func _records() -> Dictionary:
	return controller.get("records") if controller else {}


func _all_ids() -> Array:
	return controller.get("ids") if controller else []


func _group(id: String) -> String:
	var g: Dictionary = controller.get("group_of") if controller else {}
	return str(g.get(id, "playable"))


func _has_model(id: String) -> bool:
	return bool(controller.call("has_model", id)) if controller and controller.has_method("has_model") else true


## The grid picture: the body's portrait (its front cut-out, merge v3.4), else the rendered thumbnail when
## tools/characters/thumbs.gd made one, else the card picture.
func picture_of(id: String, prefer_thumb: bool = true) -> Texture2D:
	var rec: Dictionary = _records().get(id, {})
	var paths: Array = [PORTRAIT % id, THUMB % id, str(rec.get("card", ""))] if prefer_thumb else [PORTRAIT % id, str(rec.get("card", "")), THUMB % id]
	for p: String in paths:
		if p != "" and ResourceLoader.exists(p):
			return load(p) as Texture2D
	return null


func _build_cards() -> void:
	var recs := _records()
	var cur := str(controller.get("current_id")) if controller else ""
	for v: Variant in _all_ids():
		var id := str(v)
		var rec: Dictionary = recs.get(id, {})
		var b := Button.new()
		b.name = "card_" + id
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = LookB.PICK_CARD
		b.tooltip_text = "%s  %s" % [rec.get("name", id), rec.get("title", "")]
		b.pressed.connect(choose.bind(id))
		b.mouse_entered.connect(set_highlight.bind(id))
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.set_anchors_preset(Control.PRESET_FULL_RECT)
		col.offset_left = LookB.PICK_SAFE[0]   # v4.0: inside the card frame's parchment
		col.offset_top = LookB.PICK_SAFE[1]
		col.offset_right = -LookB.PICK_SAFE[2]
		col.offset_bottom = -LookB.PICK_SAFE[3]
		col.add_theme_constant_override("separation", 1)
		b.add_child(col)
		var pic := TextureRect.new()
		pic.name = "thumb"
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.custom_minimum_size = Vector2(0.0, THUMB_H)
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		pic.texture = picture_of(id)
		col.add_child(pic)
		if pic.texture == null:
			var none := Label.new()
			none.text = "no picture"
			none.set_anchors_preset(Control.PRESET_FULL_RECT)
			none.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			none.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
			none.theme_type_variation = "PickSmall"
			pic.add_child(none)
		var l := Label.new()
		l.name = "id"
		l.text = id   # v4.0 (bugs40): "now" moved to the height line (the name cut it off; the note line sits on the frame's gem)
		l.clip_text = true
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		l.theme_type_variation = "PickIdNow" if id == cur else "PickId"
		col.add_child(l)
		var info := HBoxContainer.new()
		info.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(info)
		var hl := Label.new()
		hl.text = "%.1f m" % float(rec.get("height_m", 1.8)) + ("  · now" if id == cur else "")
		hl.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		hl.theme_type_variation = "PickSmall"
		info.add_child(hl)
		var status := str(rec.get("status", "test"))
		var badge := Label.new()
		badge.name = "status"
		badge.text = " %s " % status.to_upper()
		badge.theme_type_variation = "PickBadgeFinal" if status == "final" else "PickBadgeTest"
		info.add_child(badge)
		var note := Label.new()
		note.name = "note"
		if not _has_model(id):
			note.text = "stand-in (no model yet)"
			note.theme_type_variation = "PickStandin"
		else:
			note.text = _group(id)
			note.theme_type_variation = "PickNote"
		col.add_child(note)
		_grid.add_child(b)
		cards[id] = b
		_style_card(id)


func _style_card(id: String) -> void:
	var b: Button = cards.get(id)
	if b == null:
		return
	var on := id == highlight
	b.theme_type_variation = "PickCardOn" if on else "PickCard"   # v4.0: look B portrait cards (Style)


## The ids the grid shows now, in order.
func visible_ids() -> Array[String]:
	var out: Array[String] = []
	for v: Variant in _all_ids():
		var id := str(v)
		if filter == "all" or _group(id) == filter:
			out.append(id)
	return out


func set_filter(f: String) -> void:
	filter = f if FILTERS.has(f) else "all"
	for k: String in _filter_buttons:
		(_filter_buttons[k] as Button).button_pressed = k == filter
	var vis := visible_ids()
	for id: String in cards:
		(cards[id] as Button).visible = vis.has(id)
	_count_label.text = "  %d of %d" % [vis.size(), cards.size()]
	if not vis.has(highlight):
		set_highlight(vis[0] if not vis.is_empty() else "")


func next_filter() -> void:
	set_filter(FILTERS[(FILTERS.find(filter) + 1) % FILTERS.size()])


func set_highlight(id: String) -> void:
	var old := highlight
	highlight = id
	_style_card(old)
	_style_card(id)
	var b: Button = cards.get(id)
	if b and b.is_inside_tree():
		_scroll.ensure_control_visible.call_deferred(b)
	_show_details(id)


## Moves the highlight by `step` places among the visible cards (columns for up/down), clamped at the ends.
func move(step: int) -> void:
	var vis := visible_ids()
	if vis.is_empty():
		return
	var i := vis.find(highlight)
	set_highlight(vis[clampi(i + step if i >= 0 else 0, 0, vis.size() - 1)])


func _show_details(id: String) -> void:
	if id == "":
		_detail.text = "Nothing in this group yet."
		_preview_pic.texture = null
		_clear_preview()
		return
	var rec: Dictionary = _records().get(id, {})
	var lines: Array[String] = [id.to_upper()]
	if str(rec.get("name", id)) != id:
		lines.append("%s  %s" % [rec.get("name", ""), rec.get("title", "")])
	lines.append("%.2f m tall    %s    %s" % [float(rec.get("height_m", 1.8)), str(rec.get("status", "test")), _group(id)])
	var tags: Array = rec.get("tags", [])
	if not tags.is_empty():
		lines.append("tags: " + ", ".join(PackedStringArray(tags.map(func(t: Variant) -> String: return str(t)))))
	if str(rec.get("source_sheet", "")) != "":
		lines.append("sheet: " + str(rec.get("source_sheet")))
	if not _has_model(id):
		lines.append("No model file yet: plays as the tinted stand-in.")
	if bool(rec.get("turntable_only", false)):   # merge v3.4: shown on the turntable, not playable yet
		lines.append("Turntable only: %s" % str(rec.get("turntable_reason", "not ready to play yet")))
	else:
		lines.append("Enter or click to play as this one.")
	_detail.text = "\n".join(lines)
	_preview_pic.texture = picture_of(id, false)
	if _viewport and _has_model(id):
		_preview_wait = 0.25   # build the 3D one once the highlight rests
	else:
		_clear_preview()


# --- the 3D turntable (its own small world, so the hub's lights and fog stay out of it) ---

func _make_turntable(frame: Control, px: Vector2i) -> void:
	_view_box = SubViewportContainer.new()
	_view_box.stretch = true
	_view_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_view_box.visible = false
	frame.add_child(_view_box)
	_viewport = SubViewport.new()
	_viewport.own_world_3d = true
	_viewport.transparent_bg = true
	_viewport.size = px
	_viewport.render_target_update_mode = SubViewport.UPDATE_WHEN_VISIBLE
	_view_box.add_child(_viewport)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.62, 0.7)
	env.environment.ambient_light_energy = 0.9
	_viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 150, 0)
	sun.light_energy = 1.3
	_viewport.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-15, -20, 0)
	rim.light_color = TEAL
	rim.light_energy = 0.6
	_viewport.add_child(rim)
	_pivot = Node3D.new()
	_viewport.add_child(_pivot)
	_cam = Camera3D.new()
	_cam.fov = 32.0
	_cam.current = true
	_viewport.add_child(_cam)


func _clear_preview() -> void:
	_preview_wait = -1.0
	_preview_id = ""
	if _view_box:
		_view_box.visible = false
	if _preview_pic:
		_preview_pic.visible = true
	if _pivot:
		for c: Node in _pivot.get_children():
			c.queue_free()


func _build_preview(id: String) -> void:
	_clear_preview()
	var rec: Dictionary = _records().get(id, {})
	var a: Node3D = load(AVATAR).new()
	_pivot.add_child(a)
	a.call("build", rec)
	_preview_id = id
	preview_builds += 1
	var box := bounds(a, float(rec.get("height_m", 1.8)))
	var h := maxf(box.size.y, box.size.x * 0.8)
	var mid := box.get_center()
	_cam.position = Vector3(mid.x, mid.y + h * 0.05, -h * 2.45)   # the avatar faces -Z
	_cam.look_at(mid, Vector3.UP)
	_pivot.rotation.y = 0.5
	_view_box.visible = true
	_preview_pic.visible = false


## The character's box in its own space (meshes at rest), so the camera frames crests, horns and tails too;
## a box of the record's height when there are no meshes.
static func bounds(root: Node3D, fallback_h: float) -> AABB:
	var box := AABB()
	var first := true
	var inv := root.global_transform.affine_inverse()
	for v: Node in root.find_children("*", "VisualInstance3D", true, false):
		var vi := v as VisualInstance3D
		var b := inv * vi.global_transform * vi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	if first or box.size.y < 0.05:
		return AABB(Vector3(-fallback_h * 0.25, 0, -fallback_h * 0.25), Vector3(fallback_h * 0.5, fallback_h, fallback_h * 0.5))
	return box


func _process(delta: float) -> void:
	if _scroll and _scroll.size.x != _fitted_w:
		_fit_columns()
	if _preview_wait >= 0.0:
		_preview_wait -= delta
		if _preview_wait < 0.0 and highlight != "" and highlight != _preview_id:
			_build_preview(highlight)
	if _pivot:
		_pivot.rotation.y += delta * 0.6


func choose(id: String) -> void:
	if is_turntable_only(id):   # merge v3.4: the card stays open and says why
		_show_details(id)
		return
	if controller and controller.get("records").has(id) and id != str(controller.get("current_id")):
		controller.call("switch_to", id)
	close()


## merge v3.4: a body marked "turntable_only" in its record can be looked at but not played or worn.
func is_turntable_only(id: String) -> bool:
	return bool((_records().get(id, {}) as Dictionary).get("turntable_only", false))


func close() -> void:
	if _player:
		_player.set("controls_enabled", true)
	queue_free()


func _input(event: InputEvent) -> void:
	if not (event is InputEventKey) or not (event as InputEventKey).pressed:
		return
	if Time.get_ticks_msec() - _opened_at < 150:   # the E press that opened it
		get_viewport().set_input_as_handled()
		return
	var k := (event as InputEventKey).keycode
	match k:
		KEY_LEFT:
			move(-1)
		KEY_RIGHT:
			move(1)
		KEY_UP:
			move(-columns)
		KEY_DOWN:
			move(columns)
		KEY_PAGEUP:
			move(-columns * 2)
		KEY_PAGEDOWN:
			move(columns * 2)
		KEY_HOME:
			move(-100000)
		KEY_END:
			move(100000)
		KEY_TAB:
			if not (event as InputEventKey).echo:
				next_filter()
		KEY_ENTER, KEY_KP_ENTER, KEY_SPACE:
			if not (event as InputEventKey).echo and highlight != "":
				choose(highlight)
		KEY_ESCAPE:
			close()
		_:
			if event.is_action("use") and not (event as InputEventKey).echo:
				close()
	get_viewport().set_input_as_handled()
