extends SceneTree
## Character grid thumbnails (picker_grid, Oct 11, 2026): renders a small front picture of every character in
## data/characters/index.json that has its model file into res://assets/characters/cards/<id>_thumb.png. The
## picker grid uses it, and falls back to the record's card picture when there is none. Each one is the real
## avatar (avatar.gd: model, weapons, idle pose) in its own little lit world, on a transparent background.
## Needs a renderer (not --headless):
##   xvfb-run godot --rendering-driver vulkan --resolution 640x360 --path . --script res://tools/characters/thumbs.gd -- [--ids=a,b] [--index=<index.json>] [--out=<folder>] [--size=192x240]
## --shot=<png> instead saves a picture of the picker grid itself (for previews; uses --index, default the real one).

const CTL := "res://scripts/avatar/avatar_controller.gd"
const AVATAR := "res://scripts/avatar/avatar.gd"
const PICKER := "res://scripts/avatar/picker_grid.gd"
const CARDS := "res://assets/characters/cards"
## A stand-in controller for the shot: what the picker reads, with no Player.
const FAKE_CTL := """extends Node
var player: Node = null
var ids: Array[String] = []
var playable: Array[String] = []
var group_of: Dictionary = {}
var records: Dictionary = {}
var current_id: String = ""
var models: Dictionary = {}
func has_model(id: String) -> bool:
	return bool(models.get(id, false))
func switch_to(id: String, _announce: bool = true) -> void:
	current_id = id
"""


func _initialize() -> void:
	_run.call_deferred()


func _args() -> Dictionary:
	var a := {}
	for s: String in OS.get_cmdline_user_args():
		if s.begins_with("--") and s.contains("="):
			a[s.substr(2, s.find("=") - 2)] = s.substr(s.find("=") + 1)
	return a


func _wait(n: int) -> void:
	for _i in n:
		await process_frame


func _run() -> void:
	var a := _args()
	var ctl_script: GDScript = load(CTL)
	var ctl: Node = ctl_script.new()   # only its record loading is used (no Player: _ready is never run)
	ctl.set("index_path", str(a.get("index", "res://data/characters/index.json")))
	ctl.call("_load_records")
	if a.has("shot"):
		await _shot(ctl, str(a["shot"]))
		ctl.free()
		quit(0)
		return
	var out := str(a.get("out", CARDS))
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out) if out.begins_with("res://") or out.begins_with("user://") else out)
	var sz := str(a.get("size", "192x240")).split("x")
	var px := Vector2i(int(sz[0]), int(sz[1]))
	var only: PackedStringArray = str(a.get("ids", "")).split(",", false)
	var made := 0
	var skipped := 0
	for id: String in ctl.get("ids"):
		if not only.is_empty() and not only.has(id):
			continue
		if not bool(ctl.call("has_model", id)):
			skipped += 1
			print("THUMBS skip %s (no model yet: the grid shows its card picture)" % id)
			continue
		var img := await _render(ctl.get("records")[id], px)
		var path := out.path_join("%s_thumb.png" % id)
		var err := img.save_png(path)
		made += 1 if err == OK else 0
		print("THUMBS %s %s" % [path, "ok" if err == OK else "failed %d" % err])
	print("THUMBS made %d, skipped %d (run the project's --import once so the game sees new pictures)" % [made, skipped])
	ctl.free()
	quit(0)


func _render(rec: Dictionary, px: Vector2i) -> Image:
	var vp := SubViewport.new()
	vp.size = px
	vp.own_world_3d = true
	vp.transparent_bg = true
	vp.render_target_update_mode = SubViewport.UPDATE_ALWAYS
	root.add_child(vp)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_CLEAR_COLOR
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.55, 0.62, 0.7)
	env.environment.ambient_light_energy = 0.9
	vp.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 160, 0)
	sun.light_energy = 1.3
	vp.add_child(sun)
	var rim := DirectionalLight3D.new()
	rim.rotation_degrees = Vector3(-15, -20, 0)
	rim.light_color = Color(0.25, 0.94, 0.85)
	rim.light_energy = 0.6
	vp.add_child(rim)
	var av: Node3D = load(AVATAR).new()
	vp.add_child(av)
	av.call("build", rec)
	av.rotation.y = 0.35
	var box: AABB = (load(PICKER) as GDScript).call("bounds", av, float(rec.get("height_m", 1.8)))
	var h := maxf(box.size.y, box.size.x * 0.75)
	var mid := box.get_center()
	var cam := Camera3D.new()
	cam.fov = 30.0
	vp.add_child(cam)
	cam.position = Vector3(mid.x, mid.y + h * 0.05, -h * 2.15)   # the avatar faces -Z
	cam.look_at(mid, Vector3.UP)
	cam.current = true
	await _wait(12)
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	vp.queue_free()
	await _wait(2)
	return img


func _shot(ctl: Node, path: String) -> void:
	var fake := GDScript.new()
	fake.source_code = FAKE_CTL
	fake.reload()
	var f: Node = fake.new()
	for k: String in ["ids", "playable", "group_of", "records"]:
		f.set(k, ctl.get(k))
	var models := {}
	for id: String in ctl.get("ids"):
		models[id] = ctl.call("has_model", id)
	f.set("models", models)
	f.set("current_id", (ctl.get("ids") as Array)[0] if not (ctl.get("ids") as Array).is_empty() else "")
	root.add_child(f)
	var bg := ColorRect.new()
	bg.color = Color(0.1, 0.13, 0.16)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	root.add_child(bg)
	var p: Node = load(PICKER).new()
	p.set("controller", f)
	root.add_child(p)
	await _wait(3)
	var ids: Array = ctl.get("ids")
	if ids.size() > 2:
		p.call("set_highlight", ids[2])
	await _wait(40)
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(path)
	print("THUMBS shot %s" % path)
	f.queue_free()
