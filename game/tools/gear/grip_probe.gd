extends SceneTree
## Measures how each body holds its weapon in Idle and solves the grip rotation (merge v3.4, Oct 12, 2026; the method
## of research/r_attach REPORT §4). For each body and hand: the item's +Y (handle -> head) and +Z (edge) in the
## avatar's frame (x right, y up, -z forward: the bodies face the avatar's -Z), their angles to the design pose (blade up tilted 20 degrees forward,
## edge forward), and the grip rotation (degrees, Godot's order) that gives exactly the design pose.
##   godot --headless --path . --script res://tools/gear/grip_probe.gd -- [ids...]
const TILT := 20.0

func _initialize() -> void:
	_run.call_deferred()


static func design_up() -> Vector3:
	return Vector3(0, cos(deg_to_rad(TILT)), -sin(deg_to_rad(TILT)))


static func design_edge() -> Vector3:
	return Vector3(0, -sin(deg_to_rad(TILT)), -cos(deg_to_rad(TILT)))


## The grip's basis in the avatar's frame (columns: item x, y, z).
static func grip_in_avatar(av: Node3D, g: Node3D) -> Basis:
	return (av.global_basis.orthonormalized().inverse() * g.global_basis.orthonormalized())


func _run() -> void:
	await process_frame
	var ids: Array = []
	for a: String in OS.get_cmdline_user_args():
		if not a.begins_with("--"):
			ids.append(a)
	if ids.is_empty():
		ids = ["korvax_card", "gorran_card", "s09_drak", "s19_valka"]
	for id: String in ids:
		var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s.json" % id))
		var av := Node3D.new()
		av.set_script(load("res://scripts/avatar/avatar.gd"))
		root.add_child(av)
		av.call("build", rec)
		for _i in 90:
			await physics_frame
		for side: String in ["right", "left"]:
			var w := {"name": "probe", "file": "", "offset": (rec.get("weapon_grip", {}) as Dictionary).get("offset", [0, 0.05, 0.017]),
				"rotation": (rec.get("weapon_grip", {}) as Dictionary).get("rotation_" + side, [0, 0, 0]), "scale": 1.0, "standin_length": 1.0}
			var g: Node3D = av.call("set_hand_weapon", side, w)
			if g == null:
				print("GRIP ", id, " ", side, " no hand")
				continue
			await process_frame
			var b := grip_in_avatar(av, g)
			var up_deg := rad_to_deg(b.y.normalized().angle_to(design_up()))
			var edge_deg := rad_to_deg(b.z.normalized().angle_to(design_edge()))
			# the rotation that gives the design pose: grip = parent * R  ->  R = parent^-1 * design (in avatar space)
			var design := Basis(design_up().cross(design_edge()), design_up(), design_edge())
			var parent := grip_in_avatar(av, g.get_parent() as Node3D)
			var r := (parent.inverse() * design).orthonormalized()
			var e := r.get_euler() * 180.0 / PI
			print("GRIP %s %s now: up %.2f fwd %.2f | edge fwd %.2f side %.2f | off design: blade %.1f deg, edge %.1f deg | solved [%.1f, %.1f, %.1f]" % [
				id, side, b.y.normalized().y, -b.y.normalized().z, -b.z.normalized().z, b.z.normalized().x, up_deg, edge_deg, e.x, e.y, e.z])
		av.queue_free()
		await process_frame
	quit(0)
