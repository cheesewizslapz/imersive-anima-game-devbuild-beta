extends Node3D
## One timed ability effect (world-build, Oct 15, 2026), first used by Warrior Orange's X-slash.
## setup(f) with a move's "fx" entry: {"scene": GLB path, "life": s, "flame_offset": s, "blade_tint": [r,g,b],
## "blade_intensity": n, "intensity": n}. Loads the GLB (the imported scene when Godot has imported it, otherwise read
## straight from the file at run time), gives its pieces the fire shader (shaders/fx/fx_master.gdshader: pieces whose
## name holds "cut" are the crisp X blades), plays its one clip from the start, drives flame_time and frees itself
## after `life` seconds. It is placed once (world space) and does not follow the caster.
const SHADER := "res://shaders/fx/fx_master.gdshader"

var life: float = 2.6
var t: float = 0.0
var flame_offset: float = 0.0
var mats: Array[ShaderMaterial] = []
var player: AnimationPlayer


func setup(f: Dictionary) -> bool:
	var path := str(f.get("scene", ""))
	var inst: Node3D = load_glb(path)
	if inst == null:
		return false
	add_child(inst)
	life = float(f.get("life", 2.6))
	flame_offset = float(f.get("flame_offset", 0.0))
	var sh: Shader = load(SHADER)
	var main := ShaderMaterial.new()
	main.shader = sh
	main.set_shader_parameter("intensity", float(f.get("intensity", 0.9)))
	mats.append(main)
	var bt: Array = f.get("blade_tint", [1.0, 0.8, 0.3])
	for m: Node in inst.find_children("*", "MeshInstance3D", true, false):
		var mi := m as MeshInstance3D
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		if "cut" in String(mi.name):
			var cm := ShaderMaterial.new()
			cm.shader = sh
			cm.set_shader_parameter("crisp", 1.0)
			cm.set_shader_parameter("tint", Color(bt[0], bt[1], bt[2]))
			cm.set_shader_parameter("intensity", float(f.get("blade_intensity", 1.2)))
			mi.material_override = cm
			mats.append(cm)
		else:
			mi.material_override = main
	var aps := inst.find_children("*", "AnimationPlayer", true, false)
	player = aps[0] as AnimationPlayer if not aps.is_empty() else null
	if player:
		var names := player.get_animation_list()
		if not names.is_empty():
			player.play(names[0])
			player.seek(0.0, true)
	_set_time()
	return true


## The GLB as a scene: the imported resource when there is one, else GLTFDocument at run time (no editor import needed).
static func load_glb(path: String) -> Node3D:
	if path == "":
		return null
	if ResourceLoader.exists(path):
		var ps := load(path) as PackedScene
		if ps:
			return ps.instantiate() as Node3D
	var abs_path := ProjectSettings.globalize_path(path)
	if not FileAccess.file_exists(abs_path):
		return null
	var doc := GLTFDocument.new()
	var st := GLTFState.new()
	if doc.append_from_file(abs_path, st) != OK:
		return null
	return doc.generate_scene(st) as Node3D


## Seconds into the effect (tests seek with this).
func seek(seconds: float) -> void:
	t = seconds
	if player and player.current_animation != "":
		player.seek(t, true)
	_set_time()


func _set_time() -> void:
	for m: ShaderMaterial in mats:
		m.set_shader_parameter("flame_time", t + flame_offset)


func _process(delta: float) -> void:
	t += delta
	_set_time()
	if t >= life:
		queue_free()
