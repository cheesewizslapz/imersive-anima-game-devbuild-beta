extends SceneTree
const Lib = preload("res://tests/opening_test_lib.gd")
const Cap = preload("res://tests/capture_lib.gd")
const PHASES = [0.04, 0.20, 0.28, 0.33, 0.60]
const LABELS = ["READY", "WIND-UP", "DOWNSWING", "IMPACT WINDOW", "RECOVERY"]
var L
func _initialize():
	_run.call_deferred()
func _run():
	L = Lib.new(self, "PLAINCHOP")
	if not await L.load_scene():
		_finish(); return
	await L.choose_origin_first()
	var sr = L.scene.get("starter_resources")
	var player = L.player()
	var gv = player.get("gathering_visual")
	var rig: Skeleton3D = player.get("rig")
	var tree = {}
	for n in sr.get("nodes"):
		if str(n.item) == "M_WOODCUTTING_01" and not sr.depleted.has(n.id):
			tree = n; break
	if not L.check(not tree.is_empty(), "starter tree exists"):
		_finish(); return
	await L.teleport(tree.root.global_position + Vector3(0.9, 0, 0))
	await L.frames(30)
	var inv = int(sr.inventory.get("M_WOODCUTTING_01", 0))
	sr.call("start_chop", tree)
	var until = Time.get_ticks_msec() + 30000
	while not gv.working and Time.get_ticks_msec() < until:
		await L.frames(1)
	if not L.check(gv.working, "normal gathering started"):
		_finish(); return
	var mode = "legacy" if OS.get_cmdline_user_args().has("--chop-legacy") else "plain"
	L.check((gv.active_clip == "profession/OneHandWork") if mode == "legacy" else (gv.active_clip == "chop/TreeChopping"), "expected clip active: " + str(gv.active_clip))
	var cap = Cap.new()
	cap.settle_frames = 2
	cap.hide_hud(self)
	var gamecam = root.get_viewport().get_camera_3d()
	var side = Camera3D.new()
	side.fov = 45; side.near = 0.05
	root.add_child(side)
	var axe: Node3D = gv.tools.AXE
	var socket: Node3D = gv.socket
	var folder = "res://evidence/plain_chop_" + mode + "/"
	var keep = [player]
	for mi in tree.growth.find_children("*", "MeshInstance3D", true, false):
		if "Bark" in str(mi.name): keep.append(mi)
	var idx = 0
	while idx < PHASES.size() and gv.working and Time.get_ticks_msec() < until:
		await L.frames(1)
		if gv.clock < 1.45 * (1.0 + PHASES[idx]): continue
		paused = true
		var phase = fmod(gv.clock, 1.45) / 1.45
		var hand = rig.global_transform * rig.get_bone_global_pose(rig.find_bone("RightHand"))
		var blade = axe.global_transform * Vector3(0.115, 0.44, 0)
		var surface: Vector3 = gv.contact_surface.position
		print("PLAINCHOP sample mode=%s phase=%.3f blade_to_target_bark_m=%.4f socket_error_m=%.5f clip=%s" % [mode, phase, blade.distance_to(surface), socket.global_position.distance_to(hand.origin), gv.active_clip])
		var target: Vector3 = player.global_position + Vector3.UP * 1.0
		var box = AABB(target - Vector3(0.65, 0.9, 0.65), Vector3(1.3, 2.1, 1.3))
		var dir: Vector3 = tree.root.global_position - player.global_position
		var side_dir = Vector3(dir.z, 0, -dir.x).normalized()
		Cap.frame(side, target, side_dir, 3.8, 0.3)
		for view in ["game", "side"]:
			var cam: Camera3D = gamecam if view == "game" else side
			cam.current = true
			cap.clear_line(cam, box, keep)
			var path = folder + "%s_%d.png" % [view, idx]
			await cap.shot(self, path, "%s | %s | %s | phase %.3f" % [mode.to_upper(), view.to_upper(), LABELS[idx], phase])
			cap.restore()
		gamecam.current = true
		paused = false
		idx += 1
	L.check(idx == 5, "captured all five moments")
	while Time.get_ticks_msec() < until and not sr.depleted.has(tree.id):
		await L.frames(1)
	L.check(sr.depleted.has(tree.id) and int(sr.inventory.get("M_WOODCUTTING_01", 0)) - inv == 3, "three real gathers complete")
	print("PLAINCHOP clip length=%.4f speed=%.4f max_socket_error=%.5f" % [player.animator.get_animation("profession/OneHandWork" if mode == "legacy" else "chop/TreeChopping").length, player.animator.speed_scale, gv.max_attachment_error])
	cap.restore_hud()
	_finish()
func _finish():
	print("PLAINCHOP RESULT ", "PASS" if L and L.fails.is_empty() else "FAIL")
	quit(0 if L and L.fails.is_empty() else 1)
