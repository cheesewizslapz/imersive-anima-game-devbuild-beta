extends SceneTree
## Prints the hand bones, finger bones and weapon grips of each body (charpolish, Oct 12, 2026).
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	await process_frame
	for id: String in ["korvax", "gorran", "korvax_card", "gorran_card", "s09_drak", "s19_valka"]:
		var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s.json" % id))
		var av := Node3D.new()
		av.set_script(load("res://scripts/avatar/avatar.gd"))
		root.add_child(av)
		av.build(rec)
		await process_frame
		var sk: Skeleton3D = av.skeleton
		print("== ", id, " bones=", sk.get_bone_count(), " model_scale=", av.model.scale.x, " h=", rec.get("height_m"))
		for side: String in ["right", "left"]:
			var hb: String = av.find_hand_bone("RightHand" if side == "right" else "LeftHand")
			if hb == "": print(" no hand bone ", side); continue
			var hi := sk.find_bone(hb)
			var gp := sk.get_bone_global_rest(hi)
			print(" ", side, " hand=", hb, " rest_origin=", gp.origin, " basis_euler_deg=", gp.basis.get_euler() * 180.0 / PI)
			print("   hand y axis(in skel)=", gp.basis.y, " x=", gp.basis.x, " z=", gp.basis.z)
			for c: int in sk.get_bone_children(hi):
				var cp := sk.get_bone_global_rest(c)
				print("   child ", sk.get_bone_name(c), " at ", cp.origin - gp.origin, " (hand-local ", gp.basis.inverse() * (cp.origin - gp.origin), ")")
		for g: Node3D in av.weapons:
			var att: Node = g.get_parent()
			var mi := g.find_children("*", "MeshInstance3D", true, false)
			var aabb := AABB()
			var first := true
			for m: Node in mi:
				var a: AABB = (m as MeshInstance3D).global_transform * (m as MeshInstance3D).get_aabb()
				aabb = a if first else aabb.merge(a)
				first = false
			print(" weapon ", att.name, " bone=", att.get("bone_name"), " grip_pos=", g.position, " scale=", g.scale.x, " rot=", g.rotation_degrees)
			print("   aabb(world) pos=", aabb.position, " size=", aabb.size, " handle origin world=", g.global_position, " hand world=", (att as Node3D).global_position)
		av.queue_free()
		await process_frame
	quit(0)
