extends SceneTree
## 2026-10-30 (Tyler: "axe goes into the tree"): how deep the axe blade enters the trunk during the plain
## TreeChopping clip at the current chop stance. Per frame of one swing: blade point (gathering tool tip, the same
## point the old contact code used) -> horizontal distance to the trunk axis minus the trunk radius at the bark
## contact point. Negative = inside the tree. Prints the deepest frame and the stance that would put the deepest
## point on the bark (CHOPREACH lines). Run only through tests/run_suite.py.
const Lib = preload("res://tests/opening_test_lib.gd")
var L
func _initialize():
	_run.call_deferred()
func _run():
	L = Lib.new(self, "CHOPREACH")
	if not await L.load_scene():
		_finish(); return
	await L.choose_origin_first()
	var sr = L.scene.get("starter_resources")
	var player = L.player()
	var gv = player.get("gathering_visual")
	var tree = {}
	for n in sr.get("nodes"):
		if str(n.item) == "M_WOODCUTTING_01" and not sr.depleted.has(n.id):
			tree = n; break
	if not L.check(not tree.is_empty(), "starter tree exists"):
		_finish(); return
	await L.teleport(tree.root.global_position + Vector3(0.38 if OS.get_cmdline_user_args().has("--close") else 0.9, 0, 0))  # --close: start pressed against the bark
	await L.frames(30)
	sr.call("start_chop", tree)
	var until = Time.get_ticks_msec() + 30000
	while not gv.working and Time.get_ticks_msec() < until:
		await L.frames(1)
	if not L.check(gv.working, "gathering started"):
		_finish(); return
	await L.frames(45)
	var surface: Vector3 = gv.contact_surface.position
	var axis: Vector3 = tree.root.global_position + Vector3(tree.trunk[sr.STRIKE_HEIGHT].center.x, 0, tree.trunk[sr.STRIKE_HEIGHT].center.z)
	var flat = func(v: Vector3) -> Vector2: return Vector2(v.x - axis.x, v.z - axis.z)
	var radius: float = flat.call(surface).length()
	var stance: float = flat.call(player.global_position).length()
	var deepest := 9.0; var deepest_phase := 0.0; var deepest_h := 0.0
	var start = gv.clock
	while gv.working and gv.clock < start + 1.45 and Time.get_ticks_msec() < until:
		await L.frames(1)
		var blade: Vector3 = gv.tools.AXE.global_transform * Vector3(0.115, 0.44, 0)
		var depth: float = flat.call(blade).length() - radius
		if depth < deepest:
			deepest = depth; deepest_phase = fmod(gv.clock, 1.45) / 1.45; deepest_h = blade.y - player.global_position.y
	print("CHOPREACH stance_m=%.3f trunk_radius_m=%.3f deepest_m=%.3f at_phase=%.3f height_m=%.2f" % [stance, radius, deepest, deepest_phase, deepest_h])
	print("CHOPREACH stance_for_touch_m=%.3f" % (stance - deepest))
	L.check(deepest > -0.03, "blade stays within 3 cm of the bark (deepest %.3f m)" % deepest)
	_finish()
func _finish():
	print("CHOPREACH RESULT ", "PASS" if L and L.fails.is_empty() else "FAIL")
	quit(0 if L and L.fails.is_empty() else 1)
