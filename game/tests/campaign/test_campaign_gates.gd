extends SceneTree
## Campaign gates test (build-1-40 A2, 2026-10-20). Suite job "campaign_gates", prefix CGATE, tier smoke.
##   python -I tests/run_suite.py --job campaign_gates
## In the hub, inside an adventure profile (Campaign.is_active()), the sandbox features are closed:
## the map's click-a-place teleport and region travel, Waypoints.travel_to (except between discovered campaign sites,
## PROVISIONAL), god mode flight, the K body swap, the tree builder, the x10 XP multiplier and per-damage XP, and
## legacy Drops/pickups for campaign-owned actors (an ordinary target still pays, so the hook is live).
## After leave_profile the same god mode and tree builder calls work again and the multiplier is back.

const DIR := "user://cgate_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const OURS: Array[String] = ["scripts/campaign/campaign.gd", "scripts/world_map_ui.gd", "scripts/save/waypoints.gd", "scripts/god_mode.gd",
	"scripts/avatar/avatar_controller.gd", "scripts/world/tree_builder.gd", "scripts/economy/drops.gd", "tests/campaign/test_campaign_gates.gd"]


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


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CGATE %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < s:
		await process_frame


## A node that follows the combat contract (group combat_target, a died(target) signal), placed near the player.
func _target(owned: bool, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = "CGateTarget%s" % ("Owned" if owned else "Plain")
	n.add_user_signal("died", [{"name": "target", "type": TYPE_OBJECT}])
	n.add_to_group(&"combat_target")
	if owned:
		n.set_meta(&"campaign_owned", true)
	current_scene.add_child(n)
	n.global_position = at
	return n


func _skill_xp_total(ads: Node) -> float:
	var t := 0.0
	for s: String in ads.get("skill_ids"):
		t += float(ads.call("xp", s))
	return t


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")
	var inv := root.get_node("Inventory")
	var ads := root.get_node("AdventureSkills")
	var drops := root.get_node("Drops")
	var wp := root.get_node("Waypoints")
	var camp := root.get_node_or_null("Campaign")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	camp.set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)
	var legacy_mult := float(ads.call("multiplier"))

	var cr: Dictionary = camp.call("create_profile", {"name": "Gate Tester", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(20)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	_check(bool(cr.get("ok", false)) and ok_start and player != null and current_scene.scene_file_path == HUB and bool(camp.call("is_active")),
		"an adventure profile is playing in the hub", str(cr))
	if player == null:
		return _end()
	var cmb: Node = player.get_node_or_null(^"combat")
	if cmb:
		cmb.set("_invuln_until", 1.0e9)
	var gm: Node = player.get_node_or_null(^"god_mode")
	var ctl: Node = player.get_node_or_null(^"avatar_controller")
	var tb: Node = player.get_node_or_null(^"tree_builder")
	var map: Node = null
	for n: Node in current_scene.get_children():
		if n.get_script() and (n.get_script() as Script).resource_path.ends_with("world_map_ui.gd"):
			map = n
	_check(gm != null and ctl != null and tb != null and map != null and not (map.get("places") as Array).is_empty(), "the player's god mode, body controller, tree builder and the map are there")

	# --- map: click-a-place teleport and region travel ---
	var p0 := player.global_position
	map.call("_travel", 0)
	await _secs(1.0)
	_check(player.global_position.distance_to(p0) < 0.5, "the map's click-a-place teleport does nothing", "moved %.2f m" % player.global_position.distance_to(p0))
	_check(not bool(map.call("travel_to_region", "nile")) and not AnimaTravel.is_busy(), "map region travel is refused")

	# --- waypoints ---
	var wid := "waypoint.hub.clearing"
	(wp.get("unlocked_ids") as Dictionary)[wid] = true
	_check(not (wp.call("get_waypoint", wid) as Dictionary).is_empty() and not bool(wp.call("travel_to", wid)), "waypoint travel to an unlocked legacy waypoint is refused")

	# --- god mode, K, tree builder ---
	gm.call("set_flying", true)
	_check(not bool(gm.get("flying")), "god mode flight is refused")
	var body := str(ctl.get("current_id"))
	ctl.call("cycle")
	await _frames(3)
	_check(str(ctl.get("current_id")) == body, "the K body swap is refused", body)
	tb.call("set_active", true)
	_check(not bool(tb.get("active")), "the tree builder is refused")

	# --- XP ---
	var w0 := float(ads.call("xp", "woodcutting"))
	ads.call("add_xp", "woodcutting", 10.0, "", true)
	var t0 := _skill_xp_total(ads)
	ads.call("on_melee_damage", 5.0)
	ads.call("on_projectile_damage", "ranged", 5.0)
	_check(is_equal_approx(float(ads.call("xp", "woodcutting")) - w0, 10.0) and is_equal_approx(_skill_xp_total(ads), t0) and is_equal_approx(float(ads.call("multiplier")), 1.0),
		"no x10 multiplier and no per-damage XP", "woodcutting +%.1f" % (float(ads.call("xp", "woodcutting")) - w0))

	# --- drops ---
	var near := player.global_position + Vector3(4.0, 0.0, 0.0)
	var owned := _target(true, near)
	var plain := _target(false, near + Vector3(1.0, 0.0, 0.0))
	await _frames(3)
	var paid0 := int(drops.get("kills_paid"))
	var made0 := int(inv.get("drops_made"))
	owned.emit_signal("died", owned)
	await _frames(3)
	_check(int(drops.get("kills_paid")) == paid0 and int(inv.get("drops_made")) == made0, "a campaign-owned actor's death pays no legacy drops", "paid %d -> %d" % [paid0, int(drops.get("kills_paid"))])
	plain.emit_signal("died", plain)
	await _frames(3)
	_check(int(drops.get("kills_paid")) == paid0 + 1, "an ordinary target still pays (the hook is live)", "paid %d -> %d" % [paid0, int(drops.get("kills_paid"))])

	# --- PROVISIONAL: fast travel between discovered campaign sites ---
	var d: Dictionary = camp.call("submit_now", "cgate-discover-1", {"type": "flag", "flag": "discovered:" + wid, "save": false})
	_check(bool(d.get("ok", false)) and bool(camp.call("can_fast_travel", wid)) and bool(wp.call("travel_to", wid)),
		"a discovered campaign site can be travelled to (provisional rule)", str(d))
	await _secs(3.0)

	# --- after leaving: the same calls work again ---
	camp.call("leave_profile")
	gm.call("set_flying", true)
	var flew := bool(gm.get("flying"))
	gm.call("set_flying", false)
	tb.call("set_active", true)
	var built := bool(tb.get("active"))
	tb.call("set_active", false)
	_check(flew and built and is_equal_approx(float(ads.call("multiplier")), legacy_mult), "outside the adventure god mode, the tree builder and the old multiplier are back",
		"flew %s built %s x%.1f" % [flew, built, float(ads.call("multiplier"))])

	_check(catcher.ours.is_empty(), "no script errors or warnings from the campaign or the gated files", " / ".join(catcher.ours).left(800))
	_end()


func _end() -> void:
	print("CGATE RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
