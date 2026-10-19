extends SceneTree
## Prints each body's hand length (hand bone to the middle finger's last joint, rest pose, metres) for weapon_grip.finger_m
## (merge v3.4, Oct 12, 2026).
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	await process_frame
	for id: String in ["korvax_card", "gorran_card", "s09_drak", "s19_valka", "s21_szyra", "s11_orra", "s12_sable", "s11_vex"]:
		var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/%s.json" % id))
		var av := Node3D.new()
		av.set_script(load("res://scripts/avatar/avatar.gd"))
		root.add_child(av)
		av.call("build", rec)
		await process_frame
		var sk: Skeleton3D = av.get("skeleton")
		var ms: float = (av.get("model") as Node3D).scale.x
		var out := []
		for side: String in ["Right", "Left"]:
			var h := sk.find_bone(side + "Hand")
			var line := "%s:" % side
			for f: String in ["MiddleProximal", "MiddleIntermediate", "MiddleDistal"]:
				var b := sk.find_bone(side + f)
				if h >= 0 and b >= 0:
					line += " %s %.4f" % [f, (sk.get_bone_global_rest(b).origin - sk.get_bone_global_rest(h).origin).length() * ms]
			out.append(line)
		print("FINGER ", id, " h=", rec.get("height_m"), " ms=", ms, " ", " | ".join(out), " recorded=", (rec.get("weapon_grip", {}) as Dictionary).get("finger_m", "-"))
		av.queue_free()
		await process_frame
	quit(0)
