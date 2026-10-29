extends SceneTree
## First-playable S1 job "progress": the Warrior class track against canon (xp_curves.csv:2-11,
## class_level_book.csv:2-11, class_tree_nodes.csv:2-4,15). Prints PROGRESS RESULT PASS|FAIL.
const ClassProgress := preload("res://scripts/core/class_progress.gd")
var fails := PackedStringArray()
func _initialize() -> void:_run.call_deferred()
func _eq(what: String, got: Variant, want: Variant) -> void:
	if got != want:fails.append("%s: got %s want %s" % [what, str(got), str(want)])
func _run() -> void:
	var cp = ClassProgress.new()
	root.add_child(cp)
	var want := [0, 219, 485, 806, 1190, 1645, 2179, 2800, 3516, 4335]
	for lv in range(1, 11):_eq("cumulative L%d" % lv, cp.xp_for_level(lv), want[lv - 1])
	_eq("fresh level", cp.level(), 1);_eq("fresh xp", cp.xp, 0);_eq("fresh resolve", cp.resource, 0)
	_eq("resolve max", cp.resource_max(), 100)
	for lv in range(1, 11):
		_eq("HP L%d" % lv, cp.max_health(lv), 100 + 24 * (lv - 1));_eq("AR L%d" % lv, cp.attack_rating(lv), 12 + 4 * (lv - 1))
	_eq("L10 HP", cp.max_health(10), 316);_eq("L10 AR", cp.attack_rating(10), 48)
	# unlock levels: the first level at which each id appears
	var first := {}
	var points_at := []
	for lv in range(1, 11):
		for id in cp.signatures(lv) + cp.tree_nodes(lv) + cp.gear(lv):
			if not first.has(id):first[id] = lv
		if cp.points(lv) > (cp.points(lv - 1) if lv > 1 else 0):points_at.append(lv)
	for pair in [["CL01_A01", 1], ["CL01_N01", 2], ["CL01_N02", 4], ["CL01_A02", 5], ["CL01_N03", 8], ["CL01_A03", 10], ["CL01_M01", 10], ["EQ_02_LONGSWORD", 10]]:
		_eq("unlock " + pair[0], first.get(pair[0], -1), pair[1])
	_eq("point levels", points_at, [2, 4, 6, 8, 10]);_eq("points at L10", cp.points(10), 5)
	# levelling by receipt: levels and signals, repeat receipt pays nothing
	var ups := []
	cp.class_level_up.connect(func(l): ups.append(l))
	_eq("add 4335", cp.add_xp(4335, "t:r:all"), 4335)
	_eq("level after 4335", cp.level(), 10);_eq("level-up signals", ups, [2, 3, 4, 5, 6, 7, 8, 9, 10])
	_eq("repeat receipt", cp.add_xp(4335, "t:r:all"), 0);_eq("xp after repeat", cp.xp, 4335)
	_eq("current HP", cp.max_health(), 316);_eq("current AR", cp.attack_rating(), 48)
	_eq("4334 is still L9", cp.level_for_xp(4334), 9)
	print("PROGRESS xp=", cp.xp, " level=", cp.level(), " hp=", cp.max_health(), " ar=", cp.attack_rating(), " sig=", cp.signatures(), " nodes=", cp.tree_nodes(), " points=", cp.points())
	cp.queue_free()
	print("PROGRESS failed=", fails.size(), " ", fails)
	print("PROGRESS RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
