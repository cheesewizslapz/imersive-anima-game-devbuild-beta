extends SceneTree
## Bag test (charscreen, Oct 12, 2026): add, stack and split; drag a piece onto a gear slot and back; try-on changes
## nothing until it is kept; the bag persists through a save and a load; a defeated monster drops its table's items
## (and not inside the home safe zone, where only the sparring targets drop); a pickup lands in the bag; pickups go
## after their 2 minutes.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_bag.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://bag_test"
var fails := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("BAG %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _find(bag: Array, id: String) -> int:
	for i: int in bag.size():
		if str((bag[i] as Dictionary)["id"]) == id:
			return i
	return -1


func _count(bag: Array, id: String) -> int:
	var n := 0
	for e: Dictionary in bag:
		if str(e["id"]) == id:
			n += int(e["count"])
	return n


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	var inv := root.get_node("Inventory")
	var saves := root.get_node("SaveManager")
	var gd := ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	inv.set("path", DIR + "/inventory.json")
	inv.set("bags", {})
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("GamePhotos").set("folder_override", gd + "/photos/")
	var hub: Node3D = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	await _frames(90)
	var uid := str(roster.get("active_uid"))
	var bag: Array = inv.call("bag")
	_check(_count(bag, "g04_rift_treads") == 1 and _count(bag, "w_gorran_maul") == 1 and bag.size() == 30, "a new character starts with the 27 gear pieces and the 3 weapons", "%d cards" % bag.size())
	# --- add, stack, split ---
	inv.call("add", "crystal_shard_teal", 150)
	bag = inv.call("bag")
	var first := _find(bag, "crystal_shard_teal")
	_check(_count(bag, "crystal_shard_teal") == 150 and int((bag[first] as Dictionary)["count"]) == 99, "adding stacks up to the item's stack size (99 + 51)")
	var ni := int(inv.call("split", first, 30))
	bag = inv.call("bag")
	_check(ni == first + 1 and int((bag[first] as Dictionary)["count"]) == 69 and int((bag[ni] as Dictionary)["count"]) == 30 and _count(bag, "crystal_shard_teal") == 150, "split makes a new card and keeps the total")
	var took: Dictionary = inv.call("take", ni, 10)
	_check(int(took.get("count", 0)) == 10 and _count(inv.call("bag"), "crystal_shard_teal") == 140, "take removes from a card")
	var rules: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/inventory/rules.json"))
	_check(rules is Dictionary and str((rules as Dictionary).get("mode")) == "none" and str((inv.get("rules") as Dictionary).get("mode")) == "none", "the capacity rule lives in rules.json (mode none for now)")
	# --- the Bag tab: drag to a gear slot and back ---
	var screen: Control = roster.call("open_screen")
	await _frames(2)
	screen.call("set_tab", "bag")
	await _frames(2)
	var tabn: Node = screen.get("bag_tab")
	bag = inv.call("bag")
	var ti := _find(bag, "g04_rift_treads")
	var data := {"from": "bag", "index": ti}
	var can_feet := bool(tabn.call("_slot_can_drop", Vector2.ZERO, data, "feet"))
	var can_head := bool(tabn.call("_slot_can_drop", Vector2.ZERO, data, "head"))
	tabn.call("_slot_drop", Vector2.ZERO, data, "feet")
	await _frames(2)
	var g: Dictionary = roster.call("gear_of", uid)
	_check(can_feet and not can_head and str(g.get("feet", "")) == "g04_rift_treads" and _count(inv.call("bag"), "g04_rift_treads") == 0, "dragging a piece onto its gear slot equips it (and not onto a wrong slot)")
	tabn.call("_grid_drop", Vector2.ZERO, {"from": "slot", "slot": "feet"})
	await _frames(2)
	g = roster.call("gear_of", uid)
	_check(str(g.get("feet", "")) == "" and _count(inv.call("bag"), "g04_rift_treads") == 1, "dragging the slot back onto the bag takes it off into the bag")
	# --- try on ---
	bag = inv.call("bag")
	var mi := _find(bag, "w_gorran_maul")
	var before := str((roster.call("gear_of", uid) as Dictionary).get("main_hand", ""))
	tabn.call("try_on", mi)
	await _frames(3)
	var view: Node = screen.get("view")
	var shows := false
	for w: Node3D in (view.get("avatar") as Node).get("weapons"):
		shows = shows or w.find_child("gorran_maul*", true, false) != null
	_check(shows and str((roster.call("gear_of", uid) as Dictionary).get("main_hand", "")) == before and _count(inv.call("bag"), "w_gorran_maul") == 1, "try on shows the piece on the stage and changes nothing")
	tabn.call("keep_try_on")
	await _frames(2)
	_check(str((roster.call("gear_of", uid) as Dictionary).get("main_hand", "")) == "w_gorran_maul" and _count(inv.call("bag"), "w_gorran_maul") == 0, "Keep it equips the tried piece")
	stack_resume(screen)
	await _frames(3)
	# --- the bag persists through a save and a load ---
	inv.call("add", "feather_sky", 3)
	saves.call("save_slot", "slot_3")
	var fi := _find(inv.call("bag"), "feather_sky")
	inv.call("take", fi, 0)
	_check(_count(inv.call("bag"), "feather_sky") == 0, "(took the feathers out)")
	var done := [false]
	saves.connect("loaded", func(_s: String, ok: bool, _i: String) -> void: done[0] = ok)
	saves.call("load_slot", "slot_3")
	for _i in 600:
		if done[0]:
			break
		await process_frame
	await _frames(5)
	_check(done[0] and _count(inv.call("bag"), "feather_sky") == 3 and _count(inv.call("bag"), "crystal_shard_teal") == 140, "the bag comes back with the save")
	# --- drops ---
	var kinds: Dictionary = (inv.get("drops") as Dictionary)["kinds"]
	for k: String in kinds:
		for pair: Array in (kinds[k] as Dictionary)["items"]:
			pair[1] = 1.0   # every roll drops, for the test
	var mon := Node3D.new()
	mon.set_script(load("res://tests/bag_test_monster.gd"))
	mon.add_to_group(&"ambient_monster")
	hub.add_child(mon)
	mon.global_position = Vector3(420.0, 0.0, 420.0)
	mon.emit_signal("died", mon)
	await _frames(2)
	var want: Array = ((kinds["ambient_monster"] as Dictionary)["items"] as Array).map(func(p: Array) -> String: return str(p[0]))
	var got: Array = get_nodes_in_group(&"bag_pickup").map(func(n: Node) -> String: return str(n.get("item_id")))
	got.sort()
	want.sort()
	_check(got == want, "a defeated monster drops its table's items as pickups", str(got))
	for n: Node in get_nodes_in_group(&"bag_pickup"):
		n.queue_free()
	await _frames(2)
	mon.global_position = Vector3(0.0, 0.0, 30.0)
	mon.emit_signal("died", mon)
	await _frames(2)
	var none_home := get_nodes_in_group(&"bag_pickup").is_empty()
	var dummy := Node3D.new()
	dummy.set_script(load("res://scripts/sparring/sparring_target.gd"))
	var spar_kind := str(inv.call("drop_kind", dummy))
	dummy.free()
	# skills (Oct 12): each sparring target type has its own table now (sparring_dummy ...), all allowed in the safe zone
	_check(none_home and spar_kind.begins_with("sparring") and bool((kinds[spar_kind] as Dictionary).get("safe_zone_ok", false)), "nothing drops inside the home safe zone, except at the sparring targets", spar_kind)
	# --- a pickup lands in the bag; pickups go after 2 minutes ---
	mon.global_position = Vector3(420.0, 0.0, 420.0)
	mon.emit_signal("died", mon)
	await _frames(2)
	var pks := get_nodes_in_group(&"bag_pickup")
	var pk := pks[0] as Node3D
	var pid := str(pk.get("item_id"))
	var had := _count(inv.call("bag"), pid)
	_check(is_equal_approx(float(pk.get("life_left")), 120.0) or float(pk.get("life_left")) > 119.0, "pickups last 2 minutes", "%.1f s" % float(pk.get("life_left")))
	root.get_node("SettingsRegistry").call("set_value", "auto_loot_walk", true)   # skills (Oct 12): walking over is a setting now (default off)
	player.global_position = pk.global_position
	await _frames(4)
	root.get_node("SettingsRegistry").call("set_value", "auto_loot_walk", false)
	_check(_count(inv.call("bag"), pid) == had + 1 and not is_instance_valid(pk), "walking over a pickup puts it in the bag (auto-loot on)", pid)
	var pk2 := get_nodes_in_group(&"bag_pickup")[0] as Node3D
	pk2.set("life_left", 0.05)
	await _frames(10)
	_check(not is_instance_valid(pk2), "a pickup disappears when its time is up")
	mon.queue_free()
	OS.execute("rm", ["-rf", gd])
	print("BAG failures: %d" % fails)
	print("BAG RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)


func stack_resume(screen: Control) -> void:
	var st: Node = screen.get("stack")
	if st:
		st.call("resume")
