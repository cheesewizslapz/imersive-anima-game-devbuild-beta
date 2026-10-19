extends SubViewportContainer
## The Character screen's 3D view (charscreen, Oct 12, 2026): the character on a turntable in its own small world
## (the picker grid's set-up: own lights, framed by picker_grid.bounds). Drag to spin, wheel to zoom (gamepad:
## the right stick spins). show_body() builds the body with its gear; play() previews a clip, combo() the light
## combo, show_aura() the aura in the saved colour. Works while the game is paused (process mode Always).
## Stage (look B extras): the body always plays its chosen idle pose; the facing it was dragged to comes back
## (facing_changed tells the screen to save it); after SIT_AFTER_S with no input it sits (or idles slower when the
## body has no sit clip); show_group() stands every roster character in a shallow arc, a click picks one.

signal facing_changed(yaw: float)
signal group_picked(uid: String)

const AVATAR := "res://scripts/avatar/avatar.gd"
const Picker := preload("res://scripts/avatar/picker_grid.gd")
const Gear := preload("res://scripts/character/gear.gd")
const AuraTint := preload("res://scripts/character/aura_tint.gd")
const Style := preload("res://scripts/character/character_screen_style.gd")
const MOVES := "res://data/combat/moves.json"

var avatar: Node3D
var body_id: String = ""
var builds: int = 0
var clip_now: String = ""
var zoom: float = 1.0
var spinning: bool = false
var pose: String = "Idle"
var idle_t: float = 0.0
var sitting: bool = false
var group: Array = []                ## [[uid, avatar], ...] in group view
var _shown_key: String = ""
var companion: Node3D
var companion_id: String = ""
var _viewport: SubViewport
var _pivot: Node3D
var _cam: Camera3D
var _mid: Vector3
var _h: float = 2.0
var _dragging: bool = false
var _queue: Array = []               ## [clip, speed, seconds] still to play (combo)
var _clip_left: float = -1.0
var _moves: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	mouse_filter = Control.MOUSE_FILTER_STOP
	_viewport = get_child(0) as SubViewport
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Style.VIEW_AMBIENT
	env.environment.ambient_light_energy = Style.VIEW_AMBIENT_ENERGY
	_viewport.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 150, 0)
	sun.light_energy = Style.VIEW_SUN_ENERGY
	_viewport.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-15, -20, 0)
	rim.light_color = Style.VIEW_RIM
	rim.light_energy = Style.VIEW_RIM_ENERGY
	_viewport.add_child(rim)
	_pivot = Node3D.new()
	_pivot.name = "pivot"
	_viewport.add_child(_pivot)
	_cam = Camera3D.new()
	_cam.fov = Style.VIEW_FOV
	_cam.current = true
	_viewport.add_child(_cam)
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(MOVES)) if FileAccess.file_exists(MOVES) else null
	_moves = (v as Dictionary).get("moves", {}) if v is Dictionary else {}


## Builds `rec`'s body with `gear` on it (rebuilds only when the body changes; gear is re-applied every time).
## stage: {"pose", "facing"} of the character (the stage puts it back).
func show_body(rec: Dictionary, gear: Dictionary, stage: Dictionary = {}) -> void:
	var id := str(rec.get("id", ""))
	if not group.is_empty():
		_clear_group()
	if avatar == null or id != body_id:
		for c: Node in _pivot.get_children():
			_pivot.remove_child(c)
			c.queue_free()
		avatar = load(AVATAR).new()
		_pivot.add_child(avatar)
		avatar.call("build", rec)
		body_id = id
		builds += 1
		var box := Picker.bounds(avatar, float(rec.get("height_m", 1.8)))
		_h = maxf(box.size.y, box.size.x * 0.8)
		_mid = box.get_center()
		_frame()
		_place_companion()
		clip_now = "Idle"
	Gear.apply(avatar, gear)
	# a different character (or body) on the stage: its own facing and pose, and the idle timer starts again
	var key := "%s/%s" % [stage.get("uid", ""), id]
	if key != _shown_key:
		_shown_key = key
		_pivot.rotation.y = float(stage.get("facing", Style.STAGE_FACING))
		sitting = false
		idle_t = 0.0
		pose = ""
	var want := str(stage.get("pose", "Idle"))
	if want != pose:
		pose = want if bool(avatar.call("has_clip", want)) else "Idle"
		_queue.clear()
		_clip_left = -1.0
		play(pose)


## Any input on the screen: the idle timer starts again (and a sitting character stands up).
func poke() -> void:
	idle_t = 0.0
	if sitting:
		sitting = false
		play(pose)


func sit() -> void:
	if avatar == null or sitting:
		return
	sitting = true
	if bool(avatar.call("has_clip", Style.SIT_CLIP)):
		avatar.call("_play_loop", Style.SIT_CLIP, 0.5, 1.0)
		clip_now = Style.SIT_CLIP
	else:
		avatar.call("_play_loop", pose, 0.3, Style.SLOW_IDLE)


## The idle poses this body has (from Style.POSES).
func poses() -> Array[String]:
	var out: Array[String] = []
	for p: String in Style.POSES:
		if avatar and bool(avatar.call("has_clip", p)):
			out.append(p)
	return out


func set_pose(p: String) -> void:
	pose = p
	play(p)


func _frame() -> void:
	var d := _h * Style.VIEW_DIST * zoom
	var mid := _mid + Vector3.UP * _h * Style.VIEW_LOOK_Y * zoom
	_cam.position = Vector3(mid.x, mid.y - _h * Style.VIEW_LOW * zoom, -d)   # the avatar faces -Z; the camera sits a little low
	_cam.look_at(Vector3(_mid.x, mid.y, _mid.z), Vector3.UP)


## Loops a clip the body has ("Idle", "Walk", ...). False when the body has no such clip.
func play(clip: String) -> bool:
	if avatar == null or not bool(avatar.call("has_clip", clip)):
		return false
	_queue.clear()
	_clip_left = -1.0
	avatar.call("_play_loop", clip, 0.2, float((avatar.get("record") as Dictionary).get("anim_speed", 1.0)))
	clip_now = clip
	return true


## Oct 15 overnight: the body's own clips one after the other ("abilities": the showcase; "ashfall": air then
## landing), each played to its end, then back to the pose. False when the body has none of them.
func own_sequence(clips: Array) -> bool:
	if avatar == null:
		return false
	_queue.clear()
	for c: Variant in clips:
		if bool(avatar.call("has_clip", str(c))):
			_queue.append([str(c), 1.0, maxf(float(avatar.call("clip_length", str(c))), 0.3)])
	if _queue.is_empty():
		return false
	_next_clip()
	return true


## The record's light combo (or heavy), clip after clip at the moves' speeds, then back to idle.
func combo(kind: String = "light") -> bool:
	if avatar == null:
		return false
	var mv: Dictionary = (avatar.get("record") as Dictionary).get("moves", {})
	var ids: Array = mv.get(kind, []) if mv.get(kind) is Array else [mv.get(kind, "")]
	_queue.clear()
	for id: Variant in ids:
		var m: Dictionary = _moves.get(str(id), {})
		if not m.is_empty() and bool(avatar.call("has_clip", str(m.get("clip", "")))):
			_queue.append([str(m["clip"]), float(m.get("clip_speed", 1.0)), float(m.get("duration", 0.6))])
	if _queue.is_empty():
		return false
	_next_clip()
	return true


func _next_clip() -> void:
	if _queue.is_empty():
		_clip_left = -1.0
		play(pose)
		return
	var q: Array = _queue.pop_front()
	var full: String = (avatar.get("_clip_of") as Dictionary)[q[0]]
	var ap: AnimationPlayer = avatar.get("anim")
	ap.play(StringName(full), 0.08)
	ap.seek(0.0, true)
	ap.speed_scale = q[1]
	clip_now = q[0]
	_clip_left = q[2]


## The body's aura for a few seconds in `col` (alpha 0 = the body's own colours).
func show_aura(col: Color, seconds: float = 3.0) -> void:
	if avatar == null:
		return
	avatar.call("play_aura", seconds)
	var a: Variant = avatar.get("_aura")
	if col.a > 0.0 and a is Node3D:
		AuraTint.apply(a, col)


func _process(delta: float) -> void:
	if _clip_left >= 0.0:
		_clip_left -= delta
		if _clip_left < 0.0:
			_next_clip()
	if avatar and group.is_empty() and _queue.is_empty() and not sitting:
		idle_t += delta
		if idle_t >= Style.SIT_AFTER_S:
			sit()
	if avatar and _pivot:
		if spinning and not _dragging:
			_pivot.rotation.y += delta * Style.VIEW_SPIN
		var stick := Input.get_joy_axis(0, JOY_AXIS_RIGHT_X) if Input.get_connected_joypads().size() > 0 else 0.0
		if absf(stick) > 0.2:
			_pivot.rotation.y += stick * delta * 2.5
			spinning = false
		avatar.call("_tick", delta)
	if companion and is_instance_valid(companion) and bool(companion.get_meta(&"float", false)):
		companion.position.y = float(companion.get_meta(&"base_y", 0.0)) + sin(Time.get_ticks_msec() * 0.002) * 0.06


func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_LEFT:
			if not group.is_empty():
				if mb.pressed:
					_pick_in_group(mb.position)
				accept_event()
				return
			if _dragging and not mb.pressed:
				facing_changed.emit(_pivot.rotation.y)
			_dragging = mb.pressed
			if mb.pressed:
				spinning = false
		elif mb.pressed and (mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN):
			set_zoom(zoom * (0.9 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 1.1))
		accept_event()
	elif event is InputEventMouseMotion and _dragging:
		spin_by((event as InputEventMouseMotion).relative.x * 0.01)
		accept_event()


func spin_by(radians: float) -> void:
	if _pivot:
		_pivot.rotation.y += radians
		spinning = false


func set_zoom(z: float) -> void:
	zoom = clampf(z, Style.VIEW_ZOOM_MIN, Style.VIEW_ZOOM_MAX)
	if avatar:
		_frame()


# --- group view ---

## Stands every [uid, record, gear] in a shallow arc facing the camera. Rebuilds every time it is called.
func show_group(entries: Array) -> void:
	_clear_group()
	show_companion("")
	for c: Node in _pivot.get_children():
		_pivot.remove_child(c)
		c.queue_free()
	avatar = null
	body_id = ""
	_shown_key = ""
	_pivot.rotation.y = 0.0
	var n := entries.size()
	var hmax := 1.0
	var spread := 0.0
	for e: Array in entries:
		hmax = maxf(hmax, minf(float((e[1] as Dictionary).get("height_m", 1.8)), Style.GROUP_MAX_H))
	for i: int in n:
		var e: Array = entries[i]
		var rec: Dictionary = e[1]
		var a: Node3D = load(AVATAR).new()
		_pivot.add_child(a)
		a.call("build", rec)
		Gear.apply(a, e[2])
		var h := float(rec.get("height_m", 1.8))
		if h > Style.GROUP_MAX_H:
			a.scale = Vector3.ONE * Style.GROUP_MAX_H / h   # the giant stands in at a size that fits the row
		var t := (float(i) - (n - 1) * 0.5) / maxf(n - 1, 1)
		var x := t * Style.GROUP_SPACING * maxf(n - 1, 1) * hmax * 0.45
		a.position = Vector3(x, 0.0, absf(t) * hmax * Style.GROUP_ARC)
		a.rotation.y = -t * 0.35
		spread = maxf(spread, absf(x))
		group.append([str(e[0]), a])
		builds += 1
	_h = maxf(hmax, spread * 1.15)   # the whole row fits between the side boards
	_mid = Vector3(0, hmax * 0.5, 0)
	_frame()


func _clear_group() -> void:
	for g: Array in group:
		if is_instance_valid(g[1]):
			(g[1] as Node).queue_free()
	group.clear()


## The roster uid of the group member nearest the click (by screen x at its middle).
func _pick_in_group(at: Vector2) -> void:
	var scale_: Vector2 = Vector2(_viewport.size) / size.max(Vector2.ONE)
	var p: Vector2 = at * scale_
	var best := ""
	var bd := INF
	for g: Array in group:
		var a := g[1] as Node3D
		var sp := _cam.unproject_position(a.global_position + Vector3.UP * _h * 0.4)
		var d := absf(sp.x - p.x)
		if d < bd:
			bd = d
			best = str(g[0])
	if best != "":
		group_picked.emit(best)


# --- the companion ---

const COMPANIONS := "res://data/characters/companions.json"


static func companions() -> Array:
	if not FileAccess.file_exists(COMPANIONS):
		return []
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(COMPANIONS))
	return (v as Dictionary).get("companions", []) if v is Dictionary else []


## Stands the companion `id` beside the character ("" = none). Echo is a glowing orb until its model exists.
func show_companion(id: String) -> void:
	if id == companion_id and (id == "" or is_instance_valid(companion)):
		return
	if companion and is_instance_valid(companion):
		companion.queue_free()
	companion = null
	companion_id = id
	var e: Dictionary = {}
	for c: Dictionary in companions():
		if str(c.get("id", "")) == id:
			e = c
	if e.is_empty():
		return
	var root := Node3D.new()
	root.name = "companion_" + id
	var m := str(e.get("model", ""))
	var want := float(e.get("height_m", 0.5))
	if m != "" and ResourceLoader.exists(m):
		var n := (load(m) as PackedScene).instantiate() as Node3D
		root.add_child(n)
		_viewport.add_child(root)
		var box := Picker.bounds(n, want)
		n.scale = Vector3.ONE * want / maxf(box.size.y, 0.05)
		for ap: Node in n.find_children("*", "AnimationPlayer", true, false):
			var list := (ap as AnimationPlayer).get_animation_list()
			var pick := ""
			for a: StringName in list:
				if str(a).to_lower().contains("idle"):
					pick = str(a)
			if pick == "" and list.size() > 0:
				pick = str(list[0])
			if pick != "":
				(ap as AnimationPlayer).get_animation(pick).loop_mode = Animation.LOOP_LINEAR
				(ap as AnimationPlayer).play(pick)
	else:
		var orb := MeshInstance3D.new()
		var sm := SphereMesh.new()
		sm.radius = want * 0.35
		sm.height = want * 0.7
		orb.mesh = sm
		var col: Array = e.get("orb", [0.6, 0.9, 1.0])
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(col[0], col[1], col[2], 0.85)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.emission_enabled = true
		mat.emission = Color(col[0], col[1], col[2])
		mat.emission_energy_multiplier = 2.5
		mat.rim_enabled = true
		orb.material_override = mat
		root.add_child(orb)
		var glow := OmniLight3D.new()
		glow.light_color = Color(col[0], col[1], col[2])
		glow.omni_range = want * 3.0
		glow.light_energy = 1.2
		root.add_child(glow)
		_viewport.add_child(root)
	root.set_meta(&"float", bool(e.get("float", false)))
	root.set_meta(&"base_y", want * (0.9 if bool(e.get("float", false)) else 0.0))
	companion = root
	_place_companion()


func _place_companion() -> void:
	if companion and is_instance_valid(companion):
		companion.position = Vector3(_mid.x + _h * Style.COMPANION_SIDE, float(companion.get_meta(&"base_y", 0.0)), _mid.z - _h * 0.1)


func set_facing(yaw: float) -> void:
	if _pivot:
		_pivot.rotation.y = yaw


func pivot_yaw() -> float:
	return _pivot.rotation.y if _pivot else 0.0
