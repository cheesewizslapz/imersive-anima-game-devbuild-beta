extends Node3D
## Echo (world-build, Oct 14, 2026): Tyler's companion orb, as one reusable actor (loading screen now; the game later).
## Loads Assets' echo_orb.glb (copied to res://assets/characters/echo/echo_orb.glb) at run time through GLTFDocument
## (no editor import needed), puts the game's void glass on the body, and drives:
##   mood(name)       one of the six eye shapes: Happy, Curious, Thinking, Excited, Sleepy, Annoyed (or "" = calm)
##   look_at_point(p) turns the body (and so the eyes) toward a point
##   orbit_speed      laps per second of the four shards (idle 0.1 = one lap in 10 s)
##   blink            every few seconds the lids close for a moment
## Bob and sway come from code (the GLB's actions are reference only, per the Echo notes).

const MODEL := "res://assets/characters/echo/echo_orb.glb"
const GLASS := "res://materials/void_glass.tres"
const MOODS := ["Happy", "Curious", "Thinking", "Excited", "Sleepy", "Annoyed"]

var orbit_speed: float = 0.1
var bob: float = 0.012
var root3d: Node3D
var ring: Node3D
var eyes: Array[MeshInstance3D] = []
var _mood: String = ""
var _mood_w: Dictionary = {}
var _look := Vector3.ZERO
var _t := 0.0
var _blink_t := 2.5
var _blink := 0.0


func _ready() -> void:
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	var path := ProjectSettings.globalize_path(MODEL)
	if doc.append_from_file(path, st) != OK:
		push_warning("Echo: could not read %s" % MODEL)
		return
	var scene := doc.generate_scene(st)
	if scene == null:
		return
	add_child(scene)
	root3d = scene.find_child("Echo_Root", true, false) as Node3D
	ring = scene.find_child("Echo_ShardRing", true, false) as Node3D
	for nm: String in ["Echo_Eye_L", "Echo_Eye_R"]:
		var e := scene.find_child(nm, true, false) as MeshInstance3D
		if e:
			eyes.append(e)
	var body := scene.find_child("Echo_Body", true, false) as MeshInstance3D
	if body and ResourceLoader.exists(GLASS):
		# Echo keeps the shared glass look, without its hard white highlight blob.
		# Duplicate it so world glass, weapons and the void room are unchanged.
		var m := (load(GLASS) as ShaderMaterial).duplicate() as ShaderMaterial
		m.set_shader_parameter("toon_spec_amount", 0.0)
		for i: int in body.get_surface_override_material_count():
			body.set_surface_override_material(i, m)
	for a: AnimationPlayer in scene.find_children("*", "AnimationPlayer", true, false):
		a.stop()
	for m: String in MOODS:
		_mood_w[m] = 0.0


func mood(name_: String) -> void:
	_mood = name_ if name_ in MOODS else ""


func look_at_point(p: Vector3) -> void:
	_look = p


func _process(delta: float) -> void:
	if root3d == null:
		return
	_t += delta
	root3d.position.y = sin(_t * TAU / 10.0 * 1.0) * bob + sin(_t * 2.1) * bob * 0.25
	root3d.rotation.z = sin(_t * 0.7) * 0.05
	if ring:
		ring.rotation.z += delta * TAU * orbit_speed
	# turn toward what Echo looks at (gently)
	if _look != Vector3.ZERO:
		var to := (_look - global_position)
		var yaw := atan2(to.x, to.z)
		var pitch := -atan2(to.y, Vector2(to.x, to.z).length())
		root3d.rotation.y = lerp_angle(root3d.rotation.y, clampf(yaw, -0.9, 0.9), 1.0 - exp(-6.0 * delta))
		root3d.rotation.x = lerp_angle(root3d.rotation.x, clampf(pitch, -0.6, 0.6), 1.0 - exp(-6.0 * delta))
	# moods ease in and out; a blink every few seconds
	_blink_t -= delta
	if _blink_t <= 0.0:
		_blink = 0.14
		_blink_t = randf_range(2.5, 5.5)
	_blink = maxf(_blink - delta, 0.0)
	for m: String in MOODS:
		var want := 1.0 if m == _mood else 0.0
		if m == "Sleepy" and _blink > 0.0:
			want = 1.0
		_mood_w[m] = lerpf(float(_mood_w[m]), want, 1.0 - exp(-(30.0 if m == "Sleepy" else 8.0) * delta))
	for e: MeshInstance3D in eyes:
		for i: int in MOODS.size():
			var idx := e.find_blend_shape_by_name(MOODS[i])
			if idx >= 0:
				e.set_blend_shape_value(idx, float(_mood_w[MOODS[i]]))
