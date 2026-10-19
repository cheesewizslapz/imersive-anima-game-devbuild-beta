extends CanvasLayer
## Notify (skills, Oct 12, 2026). Autoload "Notify": every on-screen message goes through here, in lanes, so a new
## message never overwrites one that is still being read (the UI research, Part 3.6 "Notify lanes").
##   system  top centre, up to 3 lines: the old single HUD line (Hud.flash is a shim that posts here)
##   toast   top right, a stack of up to 4 parchment cards (pickups, "New ability"); the oldest fades for a new one
##   xp      floating gold numbers that rise beside the character ("+250 Woodcutting"); the same skill adds up
##   banner  centre top, one at a time, queued: level-ups and unlocks (big = levels 10, 50 and 99)
##   hint    the target frame's one-line hint ("Too far")
## Rules: the same key (or text) within MERGE_S merges into one entry ("x3"; xp entries add their amounts) and
## re-times it; each lane has a cap; what does not fit waits in the lane's queue (higher priority first) and only
## low-priority entries are ever dropped (when more than MAX_WAITING wait); everything stays readable for at least
## MIN_READ seconds; everything is copied to `history` (the event log), so nothing is lost.
## Look B: parchment and gold (the UI kit's colours from scripts/character/character_screen_style.gd).

signal posted(entry: Dictionary)
signal shown(entry: Dictionary)

const Style := preload("res://scripts/character/character_screen_style.gd")
const KitFrame := preload("res://scripts/character/kit_frame.gd")
const MIN_READ := 2.5
const MERGE_S := 2.0
const MAX_WAITING := 8
const FADE_S := 0.35
const HISTORY_MAX := 200
## lane -> settings: cap (visible at once), seconds (default time on screen), fade_oldest (a full lane fades its
## oldest entry, once read, to make room).
const LANES: Dictionary = {
	"system": {"cap": 3, "seconds": 2.5, "fade_oldest": true},
	"toast": {"cap": 4, "seconds": 3.5, "fade_oldest": true},
	"xp": {"cap": 5, "seconds": 2.5, "fade_oldest": true},
	"banner": {"cap": 1, "seconds": 3.0, "fade_oldest": false},
	"hint": {"cap": 1, "seconds": 2.5, "fade_oldest": true},
}

var history: Array = []                ## [{"t", "lane", "text"}] newest last
var _visible: Dictionary = {}          ## lane -> Array of entries on screen (oldest first)
var _queue: Dictionary = {}            ## lane -> Array of waiting entries
var _boxes: Dictionary = {}            ## lane -> Container
var _next_id: int = 1
var _clock: float = 0.0
var dropped: int = 0                   ## low-priority entries dropped from a full queue (tests)


func _ready() -> void:
	layer = 11
	process_mode = Node.PROCESS_MODE_ALWAYS
	var root := Control.new()
	root.name = "NotifyRoot"
	root.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(root)
	for lane: String in LANES:
		_visible[lane] = []
		_queue[lane] = []
	_boxes["system"] = _box(root, Vector2(0.5, 0.0), Vector2(-360, 56), Vector2(720, 120), BoxContainer.ALIGNMENT_BEGIN)
	_boxes["toast"] = _box(root, Vector2(1.0, 0.0), Vector2(-400, 120), Vector2(380, 360), BoxContainer.ALIGNMENT_BEGIN)
	_boxes["banner"] = _box(root, Vector2(0.5, 0.0), Vector2(-330, 170), Vector2(660, 150), BoxContainer.ALIGNMENT_BEGIN)
	_boxes["hint"] = _box(root, Vector2(0.0, 0.0), Vector2(30, 196), Vector2(340, 40), BoxContainer.ALIGNMENT_BEGIN)   # under the target frame
	var xp := Control.new()
	xp.name = "lane_xp"
	xp.set_anchors_preset(Control.PRESET_FULL_RECT)
	xp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(xp)
	_boxes["xp"] = xp


func _box(root: Control, anchor: Vector2, pos: Vector2, sz: Vector2, align: BoxContainer.AlignmentMode) -> VBoxContainer:
	var b := VBoxContainer.new()
	b.anchor_left = anchor.x
	b.anchor_right = anchor.x
	b.anchor_top = anchor.y
	b.anchor_bottom = anchor.y
	b.position = pos
	b.size = sz
	b.alignment = align
	b.add_theme_constant_override("separation", 6)
	b.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.add_child(b)
	return b


# --- posting ------------------------------------------------------------------------------------------------------

## Posts a message. opts: key (merge key; default the text), priority (0 low .. 2 high; 0 may be dropped when the
## queue is long), seconds, icon (Texture2D), amount + label (xp lane: "+amount label", amounts add up), big (banner).
## Returns the entry id (the merged entry's id when it merged).
func post(lane: String, text: String, opts: Dictionary = {}) -> int:
	if not LANES.has(lane):
		lane = "system"
	var key := str(opts.get("key", text))
	history.append({"t": _clock, "lane": lane, "text": text})
	if history.size() > HISTORY_MAX:
		history.pop_front()
	var same := _find_same(lane, key)
	if not same.is_empty():
		same["count"] = int(same["count"]) + 1
		if opts.has("amount"):
			same["amount"] = float(same.get("amount", 0.0)) + float(opts["amount"])
		same["merged_at"] = _clock
		same["text"] = text
		if bool(opts.get("replace", false)):
			same["count"] = 1   # a replacing post (the level-up banner) shows the newest text, not "x3"
			if opts.has("big"):
				same["big"] = bool(same.get("big", false)) or bool(opts["big"])
			if opts.has("icon"):
				same["icon"] = opts["icon"]
		if same.get("node") != null:
			same["left"] = maxf(float(same["left"]), float(same["seconds"]))
			_refresh(same)
		posted.emit(same)
		return int(same["id"])
	var e := {"id": _next_id, "lane": lane, "text": text, "key": key, "count": 1, "priority": int(opts.get("priority", 1)),
		"seconds": maxf(float(opts.get("seconds", LANES[lane]["seconds"])), MIN_READ), "icon": opts.get("icon"),
		"amount": float(opts.get("amount", 0.0)), "label": str(opts.get("label", "")), "big": bool(opts.get("big", false)),
		"action": opts.get("action"),
		"created": _clock, "merged_at": _clock, "node": null, "left": 0.0, "shown_at": -1.0, "fading": false}
	_next_id += 1
	_enqueue(e)
	_pump(lane)
	posted.emit(e)
	return int(e["id"])


func _find_same(lane: String, key: String) -> Dictionary:
	for e: Dictionary in _visible[lane]:
		if str(e["key"]) == key and not bool(e["fading"]) and _clock - float(e["merged_at"]) <= MERGE_S + float(e["seconds"]):
			return e
	for e: Dictionary in _queue[lane]:
		if str(e["key"]) == key:
			return e
	return {}


func _enqueue(e: Dictionary) -> void:
	var q: Array = _queue[str(e["lane"])]
	var at := q.size()
	for i: int in q.size():
		if int((q[i] as Dictionary)["priority"]) < int(e["priority"]):
			at = i
			break
	q.insert(at, e)
	if q.size() > MAX_WAITING:
		for i: int in q.size():
			if int((q[i] as Dictionary)["priority"]) <= 0:
				q.remove_at(i)
				dropped += 1
				return


## Shows waiting entries while the lane has room; a full lane fades its oldest read entry to make room.
func _pump(lane: String) -> void:
	var q: Array = _queue[lane]
	var vis: Array = _visible[lane]
	while not q.is_empty():
		var live := 0
		for v: Dictionary in vis:
			if not bool(v["fading"]):
				live += 1
		if vis.size() < int(LANES[lane]["cap"]):
			_show(q.pop_front())
			continue
		if bool(LANES[lane]["fade_oldest"]) and live == vis.size():
			var oldest: Dictionary = vis[0]
			if _clock - float(oldest["shown_at"]) >= MIN_READ:
				_fade(oldest)
		break


func _show(e: Dictionary) -> void:
	var lane := str(e["lane"])
	e["shown_at"] = _clock
	e["left"] = float(e["seconds"])
	e["node"] = _make_node(e)
	(_visible[lane] as Array).append(e)
	_refresh(e)
	shown.emit(e)


func _fade(e: Dictionary) -> void:
	if bool(e["fading"]):
		return
	e["fading"] = true
	e["left"] = FADE_S


func _process(delta: float) -> void:
	_clock += delta
	for lane: String in _visible:
		var vis: Array = _visible[lane]
		for i: int in range(vis.size() - 1, -1, -1):
			var e: Dictionary = vis[i]
			e["left"] = float(e["left"]) - delta
			var n := e["node"] as Control
			if lane == "xp" and n:
				_place_xp(e, n, i)
			if bool(e["fading"]):
				if n:
					n.modulate.a = clampf(float(e["left"]) / FADE_S, 0.0, 1.0)
				if float(e["left"]) <= 0.0:
					vis.remove_at(i)
					if n:
						n.queue_free()
			elif float(e["left"]) <= 0.0:
				_fade(e)
		_pump(lane)


# --- looks -------------------------------------------------------------------------------------------------------

func _make_node(e: Dictionary) -> Control:
	var lane := str(e["lane"])
	var box: Control = _boxes[lane]
	match lane:
		"xp":
			var lab := Label.new()
			lab.add_theme_font_size_override("font_size", 22)
			lab.add_theme_color_override("font_color", Color(1.0, 0.86, 0.42))
			lab.add_theme_constant_override("outline_size", 7)
			lab.add_theme_color_override("font_outline_color", Color(0.22, 0.09, 0.04))
			lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(lab)
			return lab
		"system", "hint":
			var lab := Label.new()
			lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER if lane == "system" else HORIZONTAL_ALIGNMENT_LEFT
			lab.add_theme_font_size_override("font_size", 18 if lane == "system" else 20)
			lab.add_theme_color_override("font_color", Style.CREAM if lane == "system" else Color(1.0, 0.72, 0.45))
			lab.add_theme_constant_override("outline_size", 6)
			lab.add_theme_color_override("font_outline_color", Color(0.15, 0.06, 0.04, 0.95))
			lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
			box.add_child(lab)
			return lab
	var p := PanelContainer.new()
	p.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var act: Variant = e.get("action")
	if act is Callable and (act as Callable).is_valid():
		# a toast that does something when clicked (the "New ability" toast opens the skill book on it)
		p.mouse_filter = Control.MOUSE_FILTER_STOP
		p.mouse_default_cursor_shape = Control.CURSOR_POINTING_HAND
		p.gui_input.connect(func(ev: InputEvent) -> void:
			if ev is InputEventMouseButton and (ev as InputEventMouseButton).pressed and (ev as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
				(act as Callable).call())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	p.add_child(row)
	var tex := e.get("icon") as Texture2D
	if tex:
		var ic := TextureRect.new()
		ic.texture = tex
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		var s := 76.0 if lane == "banner" else 40.0
		if bool(e["big"]):
			s = 96.0
		ic.custom_minimum_size = Vector2(s, s)
		row.add_child(ic)
	var l := Label.new()
	l.name = "text"
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if lane == "banner":
		p.add_theme_stylebox_override("panel", Style.glass_box(16.0) if Style.VOID_LOOK else KitFrame.make("long_bar", [52, 24, 52, 24], [64, 16, 64, 14]))
		l.add_theme_font_size_override("font_size", 40 if bool(e["big"]) else 32)
		l.add_theme_color_override("font_color", Style.RED)
		l.add_theme_constant_override("outline_size", 5)
		l.add_theme_color_override("font_outline_color", Style.CREAM)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	else:
		var sb := StyleBoxFlat.new()
		sb.bg_color = Style.PAPER_BG
		sb.border_color = Style.GOLD_B
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(8)
		sb.set_content_margin_all(10)
		sb.shadow_color = Color(0, 0, 0, 0.35)
		sb.shadow_size = 4
		p.add_theme_stylebox_override("panel", sb)
		l.add_theme_font_size_override("font_size", 18)
		l.add_theme_color_override("font_color", Style.INK_B)
		l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
		l.custom_minimum_size.x = 260.0 if tex else 320.0
	row.add_child(l)
	box.add_child(p)
	return p


func _refresh(e: Dictionary) -> void:
	var n := e.get("node") as Control
	if n == null:
		return
	var l: Label = n as Label if n is Label else n.find_child("text", true, false) as Label
	if l:
		l.text = display_text(e)


## What an entry reads on screen (merges show "x3"; xp entries show their summed amount).
static func display_text(e: Dictionary) -> String:
	if str(e["lane"]) == "xp" and str(e.get("label", "")) != "":
		var a := float(e.get("amount", 0.0))
		return "+%s %s" % [str(int(a)) if is_equal_approx(a, roundf(a)) else "%.1f" % a, str(e["label"])]
	var t := str(e["text"])
	return t + ("  x%d" % int(e["count"]) if int(e["count"]) > 1 else "")


## xp drops rise from beside the character's head (projected through the active camera) and drift up as they age.
func _place_xp(e: Dictionary, n: Control, index: int) -> void:
	var vp := get_viewport()
	var cam := vp.get_camera_3d() if vp else null
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var base := Vector2(vp.get_visible_rect().size.x * 0.5 + 90.0, vp.get_visible_rect().size.y * 0.42)
	if cam and p and not cam.is_position_behind(p.global_position + Vector3.UP * 1.8):
		base = cam.unproject_position(p.global_position + Vector3.UP * 1.8) + Vector2(60, 0)
	var age := _clock - float(e["merged_at"])
	n.position = base + Vector2(0, -34.0 * index - minf(age, 2.0) * 22.0)


# --- reading (tests, the HUD) ---------------------------------------------------------------------------------------

func visible_entries(lane: String) -> Array:
	var out: Array = []
	for e: Dictionary in _visible.get(lane, []):
		if not bool(e["fading"]):
			out.append(e)
	return out


func queued(lane: String) -> Array:
	return (_queue.get(lane, []) as Array).duplicate()


func visible_texts(lane: String) -> Array[String]:
	var out: Array[String] = []
	for e: Dictionary in visible_entries(lane):
		out.append(display_text(e))
	return out


## Clears every lane at once (tests; a scene change keeps the queue).
func clear_all() -> void:
	for lane: String in _visible:
		for e: Dictionary in _visible[lane]:
			if e.get("node") is Node and is_instance_valid(e["node"]):
				(e["node"] as Node).queue_free()
		(_visible[lane] as Array).clear()
		(_queue[lane] as Array).clear()
