extends SceneTree
## Candidate spots for the Character screen's live backdrop (charpolish, Oct 12, 2026): what the backdrop camera sees
## around each spot, with no UI. Same camera as scripts/character/stage_backdrop.gd (fov 55, radius 7, height 1.9).
##   xvfb-run -a godot --rendering-driver vulkan --resolution 640x360 --path <proj> --script res://tools/spot_shots.gd -- --out=<dir> [--spots=glade:28:31,...]
const SCENE := "res://scenes/hub/hub_main.tscn"
var out := "user://spots"
var spots: PackedStringArray = ["glade:28:31", "roots:35.9:26.2", "clearing:2:40", "east:14:62", "west:-22:44", "north:10:-14"]
func _initialize() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="): out = a.trim_prefix("--out=")
		elif a.begins_with("--spots="): spots = a.trim_prefix("--spots=").split(",")
	_run.call_deferred()
func _run() -> void:
	await process_frame
	root.scaling_3d_scale = 0.6
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	root.add_child(hub)
	current_scene = hub
	for _i in 40:
		await process_frame
	DirAccess.make_dir_recursive_absolute(out)
	var ctl: Node = hub.find_child("avatar_controller", true, false)
	var cam := Camera3D.new()
	cam.fov = 55.0
	hub.add_child(cam)
	cam.make_current()
	for sp: String in spots:
		var q := sp.split(":")
		var ground: Vector3 = ctl.call("ground_at", Vector3(float(q[1]), 0.0, float(q[2]))) if ctl else Vector3(float(q[1]), 0.0, float(q[2]))
		var centre := ground + Vector3.UP * 1.0
		for ang: float in [0.0, PI * 0.5, PI, PI * 1.5]:
			cam.global_position = centre + Vector3(sin(ang), 0.0, cos(ang)) * -7.0 + Vector3.UP * 1.9
			cam.look_at(centre, Vector3.UP)
			for _i in 6:
				await process_frame
			await RenderingServer.frame_post_draw
			var fn := out.path_join("%s_%d.png" % [q[0], int(ang / (PI * 0.5))])
			root.get_texture().get_image().save_png(fn)
			print("SHOT ", fn)
	quit(0)
