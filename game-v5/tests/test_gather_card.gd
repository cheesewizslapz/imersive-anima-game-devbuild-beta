extends SceneTree
## Gather card (2026-10-29, Tyler: click only, NO E). In the real pilot scene with the opening on:
## - every tree and ore has a click target ("chop"/"mine"); clicking it opens the card with the native name;
## - E does nothing to a tree (no hold-E gathering any more);
## - far away: Chop is disabled ("Walk closer"); in reach: Chop starts ONE gather;
## - each swing pays +1 item and 15 XP (DECISION-LOG 49: 45 per tree); stopping keeps paid swings, restarting does not pay them again;
## - after 3 swings the node is depleted (stump) and the card shows the regrow timer; XP total +45, items +3.
## Prints GATHER RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")


func _initialize() -> void:
	_run.call_deferred()


func _shot(tag: String) -> void:
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/gather_card_%s.png" % tag))


func _wait_s(L: RefCounted, s: float) -> void:
	var t := Time.get_ticks_msec() + int(s * 1000)
	while Time.get_ticks_msec() < t:
		await L.frames(1)


func _run() -> void:
	var L := Lib.new(self, "GATHER")
	if not await L.load_scene():
		_finish(L)
		return
	await L.choose_origin_first()
	var sr: Node = L.scene.get("starter_resources")
	var tree: Dictionary = {}
	for n: Variant in sr.get("nodes"):
		if str(n.item) == "M_WOODCUTTING_01" and not sr.depleted.has(n.id):
			tree = n
			break
	L.check(not tree.is_empty(), "a Thaelun tree to gather")
	if tree.is_empty():
		_finish(L)
		return
	var targets := 0
	for it: Node in L.scene.get_tree().get_nodes_in_group(&"campaign_interactable"):
		if str(it.get("id")).begins_with("GATHER_"):
			targets += 1
	L.check(targets == (sr.get("nodes") as Array).size(), "every gather node has a click target (%d)" % targets)
	var card: Node = sr.get("card")
	var root3: Node3D = tree.root
	# far: open the card, Chop disabled
	await L.teleport(root3.global_position + Vector3(8, 0, 0))
	var it_node: Node = root3.get_node("Use_GATHER_" + str(tree.id))
	it_node.call("act", L.player())
	await L.frames(3)
	L.check(card.visible and str(card.get("title").text) == "Thaelun", "clicking the tree opens the Thaelun card")
	await _shot("1_far")
	L.check(bool(card.get("chop_btn").disabled) and str(card.get("chop_btn").text).begins_with("Walk closer"), "far away: Chop is 'Walk closer' (%s)" % card.get("chop_btn").text)
	# E does nothing to the tree
	var inv0 := int(sr.inventory.get("M_WOODCUTTING_01", 0))
	var xp0 := int(sr.xp.get("SK08", 0))
	await L.teleport(root3.global_position + Vector3(0.9, 0, 0))
	var e := InputEventKey.new(); e.physical_keycode = KEY_E; e.keycode = KEY_E; e.pressed = true
	Input.parse_input_event(e)
	await _wait_s(L, 1.5)
	var r := e.duplicate() as InputEventKey; r.pressed = false
	Input.parse_input_event(r)
	L.check(str(sr.get("chop_id")) == "" and float(sr.get("progress")) == 0.0, "holding E does not gather")
	# in reach: Chop
	await L.frames(3)
	L.check(not bool(card.get("chop_btn").disabled), "in reach: Chop enabled (%s)" % card.get("chop_btn").text)
	await _shot("2_ready")
	card.get("chop_btn").emit_signal("pressed")
	await _wait_s(L, 2.0)
	await _shot("3_chopping")
	await _wait_s(L, 2.6)
	var one := int(sr.inventory.get("M_WOODCUTTING_01", 0)) - inv0
	L.check(one == 1 and int(sr.xp.get("SK08", 0)) - xp0 == 15, "first swing: +1 wood, +15 XP (DECISION-LOG 49) (got %d, +%d XP)" % [one, int(sr.xp.get("SK08", 0)) - xp0])
	# stop (as moving would) and restart: the paid swing is not paid again
	sr.call("stop_chop")
	await L.frames(3)
	L.check(int((sr.get("swings_paid") as Dictionary).get(tree.id, 0)) == 1, "the node remembers 1 swing paid")
	card.get("chop_btn").emit_signal("pressed")
	await _wait_s(L, 8.5)
	var got := int(sr.inventory.get("M_WOODCUTTING_01", 0)) - inv0
	L.check(got == 3, "three swings in all: +3 wood, not more (%d)" % got)
	L.check(int(sr.xp.get("SK08", 0)) - xp0 == 45, "+45 Woodcutting XP in all (15 per swing) (%d)" % (int(sr.xp.get("SK08", 0)) - xp0))
	L.check(sr.depleted.has(tree.id) and str(sr.get("chop_id")) == "", "the tree is cut back and the gather ended (one Chop = one gather)")
	await L.frames(3)
	L.check(str(card.get("body").text).contains("returns in"), "the card shows the regrow timer")
	await _shot("4_cut")
	_finish(L)


func _finish(L: RefCounted) -> void:
	var fails: PackedStringArray = L.get("fails")
	print("GATHER failed=", fails.size(), " ", fails)
	print("GATHER RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
