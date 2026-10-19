extends Node3D
## Grip probe (build lead, Oct 15, 2026): where Warrior Orange's fist hollow is in hand-bone space during Idle, and
## where a katana's and a gear stand-in's handle centre land. Writes captures/grip_probe/grip_probe.txt (GP lines).
const REC := "res://data/characters/warrior_orange.json"
var lines: PackedStringArray = []

func _ready() -> void:
	_run.call_deferred()

func _say(t: String) -> void:
	print(t)
	lines.append(t)

func _run() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://captures/grip_probe"))
	var rec: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(REC))
	var av: Node3D = Node3D.new()
	av.set_script(load("res://scripts/avatar/avatar.gd"))
	add_child(av)
	av.call("build", rec)
	await get_tree().process_frame
	var anim: AnimationPlayer = av.get("anim")
	var full := str((av.get("_clip_of") as Dictionary).get("Idle", ""))
	anim.play(StringName(full))
	anim.seek(0.5, true)
	anim.pause()
	await get_tree().process_frame
	await get_tree().process_frame
	var sk: Skeleton3D = av.get("skeleton")
	for side: String in ["Right", "Left"]:
		var hand := sk.find_bone(side + "Hand")
		var hm := sk.global_transform * sk.get_bone_global_pose(hand)
		var pts: Array[Vector3] = []
		for f: String in ["Index", "Middle", "Ring", "Little"]:
			for j: String in ["Proximal", "Intermediate"]:
				var b := sk.find_bone(side + f + j)
				if b >= 0:
					pts.append((sk.global_transform * sk.get_bone_global_pose(b)).origin)
		var c := Vector3.ZERO
		for p: Vector3 in pts:
			c += p
		c /= maxf(pts.size(), 1)
		var palm := hm.origin.lerp(c, 0.5)
		var hollow := c.lerp(palm, 0.35)
		var hollow_local := hm.affine_inverse() * hollow
		_say("GP %s fist hollow (hand space) %s  bones %d" % [side, str(hollow_local), pts.size()])
		for g: Node3D in av.get("weapons"):
			var att := g.get_parent()
			if str(att.get_meta(&"hand", "")) != side.to_lower():
				continue
			var gl := g.global_transform
			# the katana's handle centre: its file root is shifted (0, -0.005, 0.1); the handle runs 0..-0.27 on its Y
			var kat := gl * Vector3(0.0, -0.005 - 0.135, 0.1)
			var std := gl * Vector3(0.0, 0.08, 0.0)   # a gear stand-in's handle near its own origin
			_say("GP %s katana handle centre is %.3f m from the hollow; a stand-in's is %.3f m" % [side, kat.distance_to(hollow), std.distance_to(hollow)])
			_say("GP %s grip local %s  katana-centre local %s  standin-centre local %s" % [side, str(g.transform.origin), str(hm.affine_inverse() * kat), str(hm.affine_inverse() * std)])
			# the stand-in offset that would put its handle centre in the hollow (grip space = hand space here)
			var need := g.transform.origin + (hm.affine_inverse() * hollow - hm.affine_inverse() * std)
			_say("GP %s stand-in offset to centre it: %s" % [side, str(need)])
	var f := FileAccess.open("res://captures/grip_probe/grip_probe.txt", FileAccess.WRITE)
	f.store_string("\n".join(lines) + "\n")
	f.close()
	get_tree().quit()
