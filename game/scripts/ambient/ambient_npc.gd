extends Node3D
## An ambient NPC of the far places (life_v3, Claude, Oct 11, 2026): the fisher at the lake, the traveller at
## the trail fire, the scout on the lookout, and walkers who stroll a stretch of trail. Camp folk sit or stand
## at their spot; walkers go back and forth along their stretch. When the player comes close they stop, turn
## to face them and say a line from the sayings book (life/sayings.json) in the hub's speech bubble.
## Placed and freed by ambient_life.gd. No physics: heights from Terrain3D.

const U := preload("res://scripts/ambient/ambient_util.gd")
const TALK_M := 7.0
const TALK_GAP_S := 9.0

var kind: String = ""
var sayings_kind: String = ""
var cfg: Dictionary = {}
var hab: RefCounted
var model: Node3D
var ap: AnimationPlayer
var bubble: SpeechBubble
var camp: Dictionary = {}
var stretch: Dictionary = {}
var animating: bool = true
var lines_said: int = 0            # tests read it
var _s: float = 0.0                # arc length along the stretch
var _dir: float = 1.0
var _pause: float = 0.0
var _talk_cd: float = 0.0
var _facing_player: bool = false
var _home_yaw: float = 0.0
var _rng := RandomNumberGenerator.new()
var _fire_light: OmniLight3D


func setup(kind_name: String, c: Dictionary, h: RefCounted, model_path: String, seed_v: int, fade_s: float) -> void:
	kind = kind_name
	cfg = c
	hab = h
	sayings_kind = str(c.get("sayings", "npc"))
	name = "npc_%s" % kind
	_rng.seed = seed_v
	model = U.instance_model(model_path)
	if model:
		add_child(model)
		ap = U.find_ap(model)
	if c.has("camp"):
		camp = h.find_camp(str(c["camp"]))
		var p: Vector3 = h.v3(camp.get("pos", [0, 0, 0]))
		p.y = h.ground_y(p.x, p.z)
		position = p
		var f: Array = camp.get("face", [0.0, 1.0])
		_home_yaw = atan2(float(f[0]), float(f[1]))
		rotation.y = _home_yaw
		_idle_pose()
		if bool(camp.get("fire", false)):
			_make_fire()
	else:
		stretch = h.find_stretch(str(c.get("stretch", "")))
		_s = _rng.randf_range(float(stretch.get("from_s", 0.0)), float(stretch.get("to_s", 10.0)))
		_dir = 1.0 if _rng.randf() < 0.5 else -1.0
		_place_on_trail(0.0)
		U.play(ap, ["walk"], true, 0.0, true)
	bubble = SpeechBubble.new()
	bubble.position = Vector3(0.0, 2.45, 0.0)
	add_child(bubble)
	if model:
		U.grow_in(model, 1.0, fade_s)


func _idle_pose() -> void:
	var pose := str(cfg.get("pose", "stand"))
	if pose == "fish":
		U.play(ap, ["fish", "sit", "idle"], true, 0.25, true)
	elif pose == "sit":
		U.play(ap, ["sit", "idle"], true, 0.25, true)
	else:
		U.play(ap, ["idle"], true, 0.25, true)


func _make_fire() -> void:
	var f := Node3D.new()
	f.name = "camp_fire"
	f.position = Vector3(0.0, 0.0, 1.6)
	add_child(f)
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.62, 0.25)
	mat.emission_enabled = true
	mat.emission = Color(1.0, 0.55, 0.2)
	mat.emission_energy_multiplier = 3.0
	var flame := MeshInstance3D.new()
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.28
	cone.height = 0.6
	cone.radial_segments = 7
	flame.mesh = cone
	flame.material_override = mat
	flame.position.y = 0.32
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.add_child(flame)
	var stones := MeshInstance3D.new()
	var ring := TorusMesh.new()
	ring.inner_radius = 0.32
	ring.outer_radius = 0.5
	ring.rings = 8
	ring.ring_segments = 6
	stones.mesh = ring
	var sm := StandardMaterial3D.new()
	sm.albedo_color = Color(0.45, 0.44, 0.5)
	stones.material_override = sm
	f.add_child(stones)
	_fire_light = OmniLight3D.new()
	_fire_light.light_color = Color(1.0, 0.62, 0.32)
	_fire_light.light_energy = 1.6
	_fire_light.omni_range = 9.0
	_fire_light.shadow_enabled = false
	_fire_light.position.y = 0.7
	f.add_child(_fire_light)


func _place_on_trail(delta: float) -> void:
	var a: Array = hab.trail_point(str(stretch.get("trail", "")), _s)
	var p: Vector3 = a[0]
	var d: Vector3 = a[1] * _dir
	var side := Vector3(-d.z, 0.0, d.x) * 0.9   # keep to one side of the trail
	p += side
	p.y = hab.ground_y(p.x, p.z)
	position = p
	if delta <= 0.0:
		rotation.y = U.yaw(d)
	else:
		rotation.y = lerp_angle(rotation.y, U.yaw(d), 1.0 - exp(-4.0 * delta))


func set_animating(on: bool) -> void:
	if on == animating:
		return
	animating = on
	if ap:
		ap.active = on
	if _fire_light:
		_fire_light.visible = on


func animated_count() -> int:
	return 1 if animating else 0


func _process(delta: float) -> void:
	_talk_cd -= delta
	var pl := LifeUtil.player(get_tree())
	var near := false
	if pl:
		near = LifeUtil.flat_distance(pl.global_position, global_position) < TALK_M and absf(pl.global_position.y - global_position.y) < 4.0
	if _fire_light:
		_fire_light.light_energy = 1.4 + 0.3 * sin(Time.get_ticks_msec() * 0.011) + 0.15 * sin(Time.get_ticks_msec() * 0.027)
	if near:
		var to := LifeUtil.flat(pl.global_position - global_position)
		if to.length() > 0.1:
			rotation.y = lerp_angle(rotation.y, U.yaw(to), 1.0 - exp(-5.0 * delta))
		if not _facing_player:
			_facing_player = true
			if stretch.is_empty():
				if not str(cfg.get("pose", "")) in ["sit", "fish"]:
					U.play(ap, ["talk", "wave", "idle"])
			else:
				U.play(ap, ["wave", "talk", "idle"])
		if _talk_cd <= 0.0:
			say_line()
		return
	if _facing_player:
		_facing_player = false
		if stretch.is_empty():
			_idle_pose()
		else:
			U.play(ap, ["walk"])
	if stretch.is_empty():
		rotation.y = lerp_angle(rotation.y, _home_yaw, 1.0 - exp(-1.5 * delta))
		return
	# trail walker
	if _pause > 0.0:
		_pause -= delta
		if _pause <= 0.0:
			U.play(ap, ["walk"])
		return
	_s += _dir * 1.1 * delta
	var a := float(stretch.get("from_s", 0.0))
	var b := float(stretch.get("to_s", 10.0))
	if _s < a or _s > b:
		_s = clampf(_s, a, b)
		_dir = -_dir
		_pause = _rng.randf_range(3.0, 7.0)
		U.play(ap, ["idle"])
	elif _rng.randf() < delta * 0.02:
		_pause = _rng.randf_range(2.0, 5.0)
		U.play(ap, ["idle"])
	_place_on_trail(delta)


## Says one line (the player is near). Returns the text ("" when the book has nothing or bubbles are busy).
func say_line() -> String:
	_talk_cd = TALK_GAP_S
	var book := SayingsBook.shared()
	var k := sayings_kind if book.has_kind(sayings_kind) else "npc"
	var r := book.pick(k, {"night": LifeUtil.night_amount(get_tree())})
	var text := str(r.get("text", ""))
	if text == "":
		return ""
	bubble.say(text, 3.6, bool(r.get("rare", false)))
	lines_said += 1
	return text


func leave() -> void:
	set_process(false)
	var tw := create_tween()
	if model:
		tw.tween_property(model, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(queue_free)
