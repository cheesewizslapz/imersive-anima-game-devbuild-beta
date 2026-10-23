extends SceneTree
## Homestead gathering rules (build-1-40 A3, 2026-10-20). Suite job "gathering_rules", prefix GATHER.
##   python -I tests/run_suite.py --job gathering_rules
## The woodland pilot's scripts/verify_starter_resources.gd cases, ported to the game: the hub, a scratch adventure
## profile, the game Player through the gathering actor adapter, WORLD positions, tools owned through Inventory and the
## yield paid through the Campaign authority (one receipt per depletion). Cases: missing / wrong-family tool blocks,
## unowned tool cannot be equipped, tool band and skill gates, range / line of sight / reach, release and movement
## cancel, no early payout, 10 s gives 3 Thaelun into Inventory and 15 Woodcutting XP once, depletion shows the stump,
## a repeat never pays twice, depletion survives a state reload, renewal rules, mining, combat actions cancel without
## touching equipment, an emptied slot stays empty, an unequipped higher tool is never chosen, a band-2 tool is faster,
## the Use prompt follows a rebind, E is claimed by the homestead first. The work-motion path in use is reported.

const DIR := "user://gather_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const OURS: Array[String] = ["scripts/homestead/", "scripts/gathering_motion/", "scripts/campaign/interaction.gd", "scripts/campaign/campaign.gd",
	"scripts/inventory/inventory.gd", "tests/campaign/test_gathering_rules.gd"]
const Interaction := preload("res://scripts/campaign/interaction.gd")


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0
var inv: Node


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("GATHER %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _isolate() -> void:
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	inv = root.get_node("Inventory")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	var saves := root.get_node("SaveManager")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	root.get_node("Campaign").set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)


func _count(id: String) -> int:
	var n := 0
	for e: Dictionary in inv.call("bag"):
		if str(e.get("id", "")) == id:
			n += int(e.get("count", 0))
	return n


func _press(action: String) -> InputEventAction:
	var ev := InputEventAction.new()
	ev.action = action
	ev.pressed = true
	return ev


func _run() -> void:
	await process_frame
	var camp := root.get_node_or_null("Campaign")
	if camp == null:
		_check(false, "the Campaign autoload exists")
		return _end()
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Gather Tester", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(20)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	var home: Node3D = current_scene.find_child("Homestead", false, false) as Node3D if current_scene else null
	var r: Node = home.get("starter_resources") if home else null
	_check(ok_start and player != null and r != null and bool(camp.call("is_active")), "an adventure is playing in the hub with the homestead gathering", str(cr))
	if r == null:
		return _end()
	r.set_process(false)
	r.set("save_path", DIR + "/homestead_gathering_test.json")
	r.call("reload_state")
	var nodes: Array = r.get("nodes")
	var tree: Dictionary = nodes[0]
	var ore: Dictionary = nodes[8]
	var p: Vector3 = (tree.root as Node3D).global_position + Vector3(1.1, 0, 0)
	var now := Time.get_unix_time_from_system()
	var actor: Node = r.get("actor")
	actor.call("refresh")   # _process (which rebinds to a rebuilt avatar each frame) is off in this test
	var gv: Node = actor.get("gathering_visual")

	_check(nodes.size() == 11, "eight young trees and three ore seams", str(nodes.size()))
	_check(str(tree.contract.output_item_id) == "M_WOODCUTTING_01" and str(tree.contract.gathering_skill) == "SK08" and str(ore.contract.gathering_skill) == "SK03"
		and int(tree.contract.seconds) == 10 and int(ore.contract.yield_count) == 3, "canonical item, skill and tool contracts")
	_check(((tree.root as Node3D).global_position - home.global_position).is_equal_approx(Vector3(13, float(home.call("height_at", 13, 10)), 10)),
		"node positions are world positions: site origin + pilot local", str((tree.root as Node3D).global_position))

	# --- ownership through Inventory ---
	_check((r.get("owned_tools") as Dictionary).is_empty() and not bool(r.call("_step", tree, true, 11.0, now, p)) and _count("M_WOODCUTTING_01") == 0,
		"with no tool in the bag nothing can be gathered")
	inv.call("add", "TOOL_01_AXE", 1)
	inv.call("add", "TOOL_01_PICK", 1)
	await _frames(2)
	var eq: Dictionary = r.get("equipped_tools")
	_check(str(eq.get("AXE", "")) == "TOOL_01_AXE" and str(eq.get("PICK", "")) == "TOOL_01_PICK", "owned tools (in the bag) fill their never-set empty belt slots", str(eq))
	eq["AXE"] = ""
	_check(not bool(r.call("_step", tree, true, 11.0, now, p)) and _count("M_WOODCUTTING_01") == 0, "missing axe blocks wood even with an equipped pick")
	eq["AXE"] = "TOOL_01_PICK"
	_check(not bool(r.call("_step", tree, true, 11.0, now, p)), "wrong-family gear cannot satisfy the node")
	eq["AXE"] = "TOOL_01_AXE"
	_check(not bool(r.call("set_equipped_tool", "AXE", "NOT_OWNED")), "a foreign unowned tool cannot be equipped")
	_check(not bool(r.call("set_equipped_tool", "AXE", "TOOL_01_PICK")), "a pick cannot occupy the axe slot")
	tree.contract.tool_rule.minimum_band = 2
	_check(not bool(r.call("_step", tree, true, 11.0, now, p)), "insufficient tool band denied")
	tree.contract.tool_rule.minimum_band = 1
	(r.get("levels") as Dictionary)["SK08"] = 0
	_check(not bool(r.call("_step", tree, true, 11.0, now, p)), "insufficient skill denied")
	(r.get("levels") as Dictionary)["SK08"] = 1
	_check(not bool(r.call("_step", tree, true, 11.0, now, p + Vector3(10, 0, 0))), "out of range denied")
	_check(not bool(r.call("_step", tree, true, 11.0, now, p, false)), "blocked line of sight denied")
	_check(not bool(r.call("_step", tree, true, 11.0, now, (tree.root as Node3D).global_position + Vector3(2.0, 0, 0))) and float(r.get("progress")) == 0.0 and _count("M_WOODCUTTING_01") == 0,
		"selection distance cannot start a swing beyond compact tool reach")

	# --- hold, release, move, finite yield ---
	r.call("_step", tree, true, 5.0, now, p)
	var started := float(r.get("progress")) > 0.0
	r.call("_step", tree, false, 0.0, now, p)
	_check(started and float(r.get("progress")) == 0.0 and _count("M_WOODCUTTING_01") == 0, "release cancels progress without reward", "started %s" % started)
	r.call("_step", tree, true, 5.0, now, p)
	r.call("_step", tree, true, 1.0, now, p + Vector3(0.5, 0, 0))
	_check(float(r.get("progress")) == 0.0 and _count("M_WOODCUTTING_01") == 0, "moving cancels progress")
	r.call("_step", tree, false, 0.0, now, p)
	r.call("_step", tree, true, 9.0, now, p)
	_check(_count("M_WOODCUTTING_01") == 0 and bool(gv.get("working")), "no early payout (and the work visual runs)", "motion_ok %s clip %s" % [gv.get("motion_ok"), gv.get("active_clip")])
	var xp0 := int((r.get("xp") as Dictionary).get("SK08", 0))
	var rev0 := int(camp.call("revision"))
	var done := bool(r.call("_step", tree, true, 1.0, now, p))
	var grant: Dictionary = r.get("last_grant")
	_check(done and _count("M_WOODCUTTING_01") == 3 and int((r.get("xp") as Dictionary).get("SK08", 0)) == xp0 + 15,
		"ten seconds gives three Thaelun in the bag and fifteen Woodcutting XP", "bag %d, xp %d, grant %s" % [_count("M_WOODCUTTING_01"), int((r.get("xp") as Dictionary).get("SK08", 0)), str(grant).left(200)])
	var receipt := str(grant.get("receipt", ""))
	_check(bool(grant.get("ok", false)) and receipt.begins_with("HOMESTEAD:" + str(tree.id)) and bool(camp.call("has_receipt", receipt)) and int(camp.call("revision")) > rev0,
		"the yield went through the Campaign authority with a receipt", receipt)
	var again: Dictionary = camp.call("submit_now", "homestead-yield-" + receipt, {"type": "grant", "receipt": receipt, "items": [{"id": "M_WOODCUTTING_01", "count": 3}]})
	_check(bool(again.get("duplicate", false)) and _count("M_WOODCUTTING_01") == 3, "replaying that grant pays nothing", str(again).left(160))
	_check(not bool(gv.get("working")) and (gv.get("tools") as Dictionary).values().all(func(n: Node3D) -> bool: return not n.visible),
		"completing work hides the tool and ends the work clip")
	_check(not (tree.growth as Node3D).visible and (tree.stump as Node3D).visible and is_equal_approx(((tree.collision as CollisionShape3D).shape as CylinderShape3D).height, 0.28),
		"the depleted tree shows its stump and lowers its collision")
	_check(not bool(r.call("_step", tree, true, 30.0, now, p)) and _count("M_WOODCUTTING_01") == 3, "a repeated hold cannot duplicate the reward")
	var cd: Dictionary = (camp.get("state") as Dictionary).get("cooldown_ready_utc_ms", {})
	_check(cd.has("homestead:" + str(tree.id)), "the depletion clock is Campaign state", str(cd.keys()))
	(r.get("depleted") as Dictionary).clear()
	r.call("reload_state")
	_check((r.get("depleted") as Dictionary).has(tree.id) and int((r.get("xp") as Dictionary).get("SK08", 0)) == xp0 + 15, "depletion and XP reload together")

	# --- renewal ---
	r.call("_renew", now + 301.0, p)
	_check((r.get("depleted") as Dictionary).has(tree.id), "renewal cannot pop up beside the player")
	r.set("in_combat", true)
	r.call("_renew", now + 301.0, p + Vector3(30, 0, 0))
	_check((r.get("depleted") as Dictionary).has(tree.id), "combat prevents renewal")
	r.set("in_combat", false)
	r.call("_renew", now + 299.0, p + Vector3(30, 0, 0))
	_check((r.get("depleted") as Dictionary).has(tree.id), "renewal waits the full five minutes")
	r.call("_renew", now + 301.0, p + Vector3(30, 0, 0))
	cd = (camp.get("state") as Dictionary).get("cooldown_ready_utc_ms", {})
	_check(not (r.get("depleted") as Dictionary).has(tree.id) and (tree.growth as Node3D).visible and not (tree.stump as Node3D).visible and not cd.has("homestead:" + str(tree.id)),
		"distant mature renewal restores the tree (and clears the Campaign clock)")

	# --- mining ---
	r.call("_step", ore, false, 0.0, now, p)
	var op: Vector3 = (ore.root as Node3D).global_position + Vector3(1.1, 0, 0)
	var mined := bool(r.call("_step", ore, true, 10.0, now, op))
	_check(mined and _count("M_MINING_01") == 3 and int((r.get("xp") as Dictionary).get("SK03", 0)) == 15, "mining gives Veyrite Ore and Mining XP",
		"mined %s, ore %d, last_block %s" % [mined, _count("M_MINING_01"), r.get("last_block")])
	_check(not (ore.growth as Node3D).visible and (ore.body as Node).get_child_count() > 0, "mining depletes the seam while the host rock remains")
	_check(str((r.call("_tool_for", tree) as Dictionary).get("instance", "")) == "TOOL_01_AXE" and str((r.call("_tool_for", ore) as Dictionary).get("instance", "")) == "TOOL_01_PICK",
		"the resource chooses its axe or pick without an equipment swap")

	# --- combat cancels ---
	r.call("_step", tree, false, 0.0, now, p)
	r.call("_step", tree, true, 3.0, now, p)
	var before: Dictionary = (r.get("equipped_tools") as Dictionary).duplicate(true)
	var cancelled: Array[String] = []
	for action: String in ["attack", "special", "skill_1", "skill_5", "skill_10"]:
		if InputMap.has_action(action):
			r.call("_step", tree, false, 0.0, now, p)
			r.call("_step", tree, true, 3.0, now, p)
			r.call("_unhandled_input", _press(action))
			if float(r.get("progress")) == 0.0 and bool(r.get("require_release")):
				cancelled.append(action)
	_check(not cancelled.is_empty() and r.get("equipped_tools") == before, "combat and ability actions cancel gathering and never change profession equipment", str(cancelled))
	_check(bool(r.get("require_release")) and not bool(r.call("_step", tree, true, 11.0, now, p)), "after a cancel the held Use must be released first")
	r.call("_step", tree, false, 0.0, now, p)
	r.call("_step", tree, true, 3.0, now, p)
	r.call("set_equipped_tool", "AXE", "")
	_check(str(r.get("active")) == "" and bool(r.get("require_release")) and not bool(gv.get("working")), "equipment edits cancel in-progress work")
	r.call("reload_state")
	_check(str((r.get("equipped_tools") as Dictionary).get("AXE", "x")) == "", "an intentionally emptied slot stays empty after a reload")
	r.call("set_equipped_tool", "AXE", "TOOL_01_AXE")
	r.call("_step", tree, false, 0.0, now, p)
	(r.get("owned_tools") as Dictionary)["TOOL_02_AXE"] = "TOOL_02_AXE"
	_check(str(((r.call("_tool_for", tree) as Dictionary).get("definition", {}) as Dictionary).get("id", "")) == "TOOL_01_AXE", "an unequipped higher-tier tool is not silently chosen")
	(r.get("equipped_tools") as Dictionary)["AXE"] = "TOOL_02_AXE"
	var later := now + 400.0   # a later depletion (each depletion has its own receipt)
	r.call("_step", tree, true, 9.79, later, p)
	_check(not (r.get("depleted") as Dictionary).has(tree.id), "a higher equipped tool uses the catalog speed without early payout")
	_check(bool(r.call("_step", tree, true, 0.02, later, p)) and _count("M_WOODCUTTING_01") == 6, "a band-two tool completes at 9.8 seconds (and pays its own receipt)", "bag %d" % _count("M_WOODCUTTING_01"))

	# --- input ---
	var use_events := InputMap.action_get_events("use")
	InputMap.action_erase_events("use")
	var alt := InputEventKey.new()
	alt.physical_keycode = KEY_Y
	InputMap.action_add_event("use", alt)
	_check("Y" in str(r.call("_use_label")), "the interaction prompt reads the rebound action")
	InputMap.action_erase_events("use")
	for ev: InputEvent in use_events:
		InputMap.action_add_event("use", ev)
	# build-1-40 C0: hub_main now mounts the story NPCs; the family stands beside the opening_home spawn and claims E at
	# priority 50, so the E checks run beside the ore seam, 4 m or more from every campaign interactable.
	player.global_position = op + Vector3(0, 0.2, 0)
	player.velocity = Vector3.ZERO
	for _i in 4:
		await physics_frame
	var near_ia: Array[String] = []
	for n: Node in get_nodes_in_group(Interaction.CAMPAIGN_GROUP):
		var n3 := n as Node3D
		if n3 != null and n3.is_visible_in_tree() and n3.global_position.distance_to(player.global_position) < 4.0:
			near_ia.append(str(n3.name))
	_check(near_ia.is_empty() and Interaction.focus(player) == null, "the E checks stand 4 m or more from every campaign interactable", str(near_ia))
	var dep: Dictionary = r.get("depleted")
	var dep_saved := dep.duplicate()
	dep.erase(ore.id)
	r.set("selected", ore)
	var claimed := Interaction.use_pressed(player)
	dep[ore.id] = now
	var claimed_depleted := Interaction.use_pressed(player)
	dep.erase(ore.id)
	var pick_slot := str((r.get("equipped_tools") as Dictionary).get("PICK", ""))
	(r.get("equipped_tools") as Dictionary)["PICK"] = ""
	var claimed_no_pick := Interaction.use_pressed(player)
	(r.get("equipped_tools") as Dictionary)["PICK"] = pick_slot
	r.set("selected", {})
	_check(claimed and not Interaction.use_pressed(player), "E belongs to the homestead gathering while a workable node is selected, and not otherwise")
	_check(not claimed_depleted and not claimed_no_pick, "a depleted node or an ore seam without a pick does not swallow E",
		"depleted %s, no pick %s" % [claimed_depleted, claimed_no_pick])
	# The HUD cast bar starts once per work cycle, not every frame (watcher nit, fix round).
	var ui := root.get_node_or_null("UiState")
	if ui:
		var starts: Array[int] = [0]
		var on_start := func(_u: String, _s: String, _t: float, _d: float) -> void: starts[0] += 1
		ui.connect("cast_started", on_start)
		r.set("selected", ore)
		r.set("active", str(ore.id))
		r.set("progress", 0.5)
		for i: int in 5:
			r.call("_update_hud", true, op)
			r.set("progress", 0.5 + 0.1 * float(i + 1))
		r.set("progress", 0.0)   # a new cycle restarts the bar
		r.call("_update_hud", true, op)
		r.call("_reset_action")
		r.set("selected", {})
		r.call("_update_hud", false, op)
		ui.disconnect("cast_started", on_start)
		_check(starts[0] == 2 and (ui.call("cast_of", "player") as Dictionary).is_empty(), "the HUD cast starts once per work cycle and ends with the work", "starts %d" % starts[0])
	r.set("depleted", dep_saved)

	# --- the work motion actually in use (reported, not a pass condition beyond 'something plays') ---
	var mok := bool(gv.get("motion_ok"))
	_check(mok or str(gv.get("fallback_clip")) != "", "a work animation exists for this body (pilot motion chain or the game's own chop clip)",
		"motion chain %s; missing bones %s; fallback clip '%s'" % [mok, str(gv.get("missing_bones")).left(300), gv.get("fallback_clip")])
	print("GATHER INFO motion_ok=%s rebuilds=%d body=%s" % [mok, int(actor.get("rebuilds")), str(root.get_node("CharacterRoster").call("active_character").get("body", "?")) if root.get_node("CharacterRoster").has_method("active_character") else "?"])

	_check(catcher.ours.is_empty(), "no script errors or warnings from the gathering, campaign or inventory scripts", " / ".join(catcher.ours).left(900))
	camp.call("leave_profile")
	_end()


func _end() -> void:
	print("GATHER RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
