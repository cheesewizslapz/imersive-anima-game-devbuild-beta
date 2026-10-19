extends SceneTree
## Full-body pictures of one or more bodies in Idle, front and back, optionally holding gear (merge v3.4, Oct 12, 2026).
##   godot --rendering-driver opengl3 --resolution 640x360 --path . --script res://tools/gear/body_shot.gd -- --out=<dir>
##       [--bodies=a,b] [--views=front,back,side] [--gear=main_hand:item,off_hand:item] [--glb=<path to a model to use instead>]
##       [--zoom=1.0] [--focus=0.5]   (focus = height fraction the camera looks at)
var out := "user://body_shots"
var bodies: PackedStringArray = ["korvax_card"]
var views: PackedStringArray = ["front", "back"]
var gear := ""
var glb := ""
var zoom := 1.0
var focus := 0.5
var tag := ""


func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
		elif a.begins_with("--bodies="): bodies = a.trim_prefix("--bodies=").split(",")
		elif a.begins_with("--views="): views = a.trim_prefix("--views=").split(",")
		elif a.begins_with("--gear="): gear = a.trim_prefix("--gear=")
		elif a.begins_with("--glb="): glb = a.trim_prefix("--glb=")
		elif a.begins_with("--zoom="): zoom = float(a.trim_prefix("--zoom="))
		elif a.begins_with("--focus="): focus = float(a.trim_prefix("--focus="))
		elif a.begins_with("--tag="): tag = a.trim_prefix("--tag=")
	_run.call_deferred()


func _run() -> void:
	await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var env := WorldEnvironment.new()
	env.environment = Environment.new()
	env.environment.background_mode = Environment.BG_COLOR
	env.environment.background_color = Color(0.42, 0.52, 0.6)
	env.environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	env.environment.ambient_light_color = Color(0.75, 0.75, 0.75)
	root.add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-40, 25, 0)
	root.add_child(sun)
	var cam := Camera3D.new()
	cam.fov = 30
	root.add_child(cam)
	cam.current = true
	var Gear: GDScript = load("res://scripts/character/gear.gd")
	for id: String in bodies:
		var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s.json" % id))
		if glb != "":
			rec["model"] = glb
		var av := Node3D.new()
		av.set_script(load("res://scripts/avatar/avatar.gd"))
		root.add_child(av)
		av.call("build", rec)
		if gear != "":
			var gd := {}
			for pair: String in gear.split(","):
				var kv := pair.split(":")
				gd[kv[0]] = kv[1]
			Gear.call("apply", av, gd)
		for _i in 60:
			await physics_frame
		var h := float(rec.get("height_m", 2.0))
		var d := h * 2.3 / zoom
		var look := Vector3(0, h * focus, 0)
		for v: String in views:
			# the bodies face the avatar's -Z
			var dir := Vector3(0, 0.12, -1.0) if v == "front" else (Vector3(0, 0.12, 1.0) if v == "back" else Vector3(1.0, 0.12, 0))
			if v == "front34":
				dir = Vector3(0.7, 0.12, -0.7)
			elif v == "back34":
				dir = Vector3(0.7, 0.25, 0.7)
			elif v == "backhigh":
				dir = Vector3(0.0, 0.8, 0.6)
			cam.position = look + dir.normalized() * d
			cam.look_at(look)
			sun.rotation_degrees = Vector3(-40, 25 if v != "back" else 205, 0)
			for _i in 4:
				await process_frame
			var img := root.get_viewport().get_texture().get_image()
			var p := "%s/%s%s_%s.png" % [out, id, tag, v]
			img.save_png(p)
			print("SHOT ", p)
		av.queue_free()
		await process_frame
	quit(0)
