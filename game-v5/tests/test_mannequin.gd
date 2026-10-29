extends SceneTree
## v5 core job: the grey mannequin GLB imports into Godot with its skeleton, skin and clips, stands about 1.80 m,
## and its clips really move the body. Prints MANNEQUIN RESULT PASS|FAIL. Run through tests/run_suite.py (job "mannequin").
## Facts learned from Godot's own output (not assumed): glTF clip names ending in "_Loop" arrive without the suffix
## and loop; the library has 86 clips of which 85 are unique (two A_TPose).
const PATH := "res://assets/characters/mannequin/mannequin_grey.glb"
## clips later steps depend on (names as Godot imports them)
const REQUIRED := ["TreeChopping", "Idle", "Walk", "Jog_Fwd", "Sprint", "Sword_Idle", "Sword_Attack", "Roll", "Interact", "Farm_Harvest"]
## clips that must loop (imported from "_Loop" names)
const LOOPING := ["TreeChopping", "Idle", "Walk", "Jog_Fwd", "Sprint"]
func _initialize() -> void:_run.call_deferred()
func _find(n: Node, cls: String) -> Array:
	var out := []
	if n.is_class(cls):out.append(n)
	for c in n.get_children():out.append_array(_find(c, cls))
	return out
func _run() -> void:
	var fails := PackedStringArray()
	# optional user args (round 2 candidate check): --glb=res://... --bones=N
	var path := PATH;var want_bones := 67  # round 2 approved 2026-10-29: 65 + 2 knee helpers
	for a in OS.get_cmdline_user_args():
		if a.begins_with("--glb="):path=a.substr(6)
		elif a.begins_with("--bones="):want_bones=int(a.substr(8))
	var packed: PackedScene = load(path)
	if packed == null:
		print("MANNEQUIN RESULT FAIL (did not load ", path, ")");quit(1);return
	var inst := packed.instantiate()
	root.add_child(inst)
	var skels := _find(inst, "Skeleton3D")
	var meshes := _find(inst, "MeshInstance3D")
	var players := _find(inst, "AnimationPlayer")
	var skel: Skeleton3D = skels[0] if skels.size() > 0 else null
	var bones := skel.get_bone_count() if skel else 0
	if bones != want_bones:fails.append("bones=%d (want %d)" % [bones, want_bones])
	# BoneMap to SkeletonProfileHumanoid (mannequin_bone_map.tres via the .import file): unique GeneralSkeleton,
	# mapped bones renamed to the humanoid profile names
	var retargeted := skel != null and skel.name == "GeneralSkeleton"
	for hb in ["Hips", "Spine", "Head", "LeftUpperArm", "RightHand", "LeftUpperLeg", "RightFoot"]:
		if skel == null or skel.find_bone(hb) < 0:retargeted = false
	if not retargeted:fails.append("BoneMap not applied (skeleton '%s')" % (str(skel.name) if skel else "none"))
	var skinned := meshes.filter(func(m): return m.skin != null).size()
	if skinned == 0:fails.append("no skinned mesh")
	var ap: AnimationPlayer = players[0] if players.size() > 0 else null
	var names: PackedStringArray = ap.get_animation_list() if ap else PackedStringArray()
	if names.size() != 86:fails.append("clips=%d (want 86)" % names.size())
	for r in REQUIRED:
		if not ap or not ap.has_animation(r):fails.append("missing clip " + r)
	for l in LOOPING:
		if ap and ap.has_animation(l) and ap.get_animation(l).loop_mode == Animation.LOOP_NONE:fails.append(l + " does not loop")
	var h := 0.0
	for m in meshes:
		var mi := m as MeshInstance3D
		if mi.name.begins_with("Mannequin"):h = mi.get_aabb().size.y
	if abs(h - 1.80) > 0.03:fails.append("height=%.3f (want 1.80 +/- 0.03)" % h)
	# the chop must really move the right hand (not just report is_playing)
	var moved := 0.0
	if skel and ap and ap.has_animation("TreeChopping"):
		var hand := skel.find_bone("RightHand") if skel.find_bone("RightHand") >= 0 else skel.find_bone("hand_r")
		ap.play("TreeChopping");ap.seek(0.0, true)
		await process_frame
		var p0 := skel.get_bone_global_pose(hand).origin
		var anim := ap.get_animation("TreeChopping")
		ap.seek(anim.length * 0.5, true)
		await process_frame
		var p1 := skel.get_bone_global_pose(hand).origin
		moved = p0.distance_to(p1)
		if hand < 0:fails.append("no hand_r bone")
		elif moved < 0.05:fails.append("hand_r moved only %.3f m at mid-clip" % moved)
		for i in 30:await process_frame
		if not ap.is_playing():fails.append("TreeChopping stopped playing")
	print("MANNEQUIN skeleton=", str(skel.get_path()) if skel else "none", " retargeted=", retargeted)
	print("MANNEQUIN bones=", bones, " skinned_meshes=", skinned, " clips=", names.size(), " height=", snappedf(h, 0.001), " hand_r_moved=", snappedf(moved, 0.001))
	print("MANNEQUIN failed=", fails.size(), " ", fails)
	print("MANNEQUIN RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
