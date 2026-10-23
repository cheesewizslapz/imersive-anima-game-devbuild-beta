extends SceneTree
## Campaign profile test (build-1-40 A2, 2026-10-20). Suite job "campaign_profile", prefix CPROFILE, tier smoke.
##   python -I tests/run_suite.py --job campaign_profile
## With a scratch main roster (one legacy character with the legacy kit), a scratch inventory and a v5 save:
## 1) create an adventure profile from the legacy character: its own roster/inventory/saves/mirror subfolder, the look
##    cloned, level 1, 0 copper, no legacy kit, the OPEN_SCHEMA state
## 2) Loader.start_game({profile, uid, spawn: opening_home}): the player stands within 1 m of opening_home, on the ground
## 3) one flag, one copper receipt and class XP through Campaign.submit: granted once (a repeated request or receipt
##    grants nothing), a stale revision is refused, the x10 multiplier is off, the checkpoint save is schema v6
## 4) reload of the checkpoint restores exactly what was saved; a re-grant after the reload still grants nothing; a save
##    with a mixed revision is refused
## 5) leave_profile: every path back, the main roster/inventory/saves byte-identical to before, the legacy kit intact
## 6) the v5 save still loads (migrated to v6 with no campaign) and puts the legacy character on its saved spot
## 7) the start screen: a Continue adventure card per profile (loading it restores the checkpoint), Begin the
##    adventure (clone into a new profile), Start a new character (in a new profile), each launching at opening_home;
##    the main roster, inventory and saves stay byte-identical
## Autoloads are reached through root.get_node (this file compiles before they exist).

const DIR := "user://cprofile_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const HOME := Vector3(-1496.0, -14.125, 904.0)
const V5_SPOT := Vector3(-1490.0, -14.2, 912.0)
const OURS: Array[String] = ["scripts/campaign/campaign.gd", "scripts/save/save_manager.gd", "scripts/inventory/inventory.gd",
	"scripts/economy/economy.gd", "scripts/skills/adventure_skills.gd", "scripts/ui/loader.gd", "scripts/save/save_mirror.gd",
	"scripts/ui/start_screen.gd", "tests/campaign/test_campaign_profile.gd"]
const SCHEMA_KEYS: Array[String] = ["schema_version", "run_id", "character_uid", "world_instance_id", "revision", "content_revision",
	"active_beat", "flags", "choices", "dialogue_cursors", "encounter", "cargo", "wagon", "receipts", "pending_rewards",
	"time_segment", "cooldown_ready_utc_ms", "recovery", "checkpoint_site"]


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
var roster: Node
var saves: Node
var inv: Node
var eco: Node
var ads: Node
var camp: Node
var mirror: Node
var loader: Node


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CPROFILE %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


## Loads a slot and waits for SaveManager.loaded (or 25 s). True when it loaded.
func _load(id: String) -> bool:
	var got: Array = [false, false]
	var cb := func(slot: String, ok: bool, _info: String) -> void:
		if slot == id:
			got[0] = true
			got[1] = ok
	saves.connect("loaded", cb)
	var started := bool(saves.call("load_slot", id))
	var t0 := Time.get_ticks_msec()
	while started and not bool(got[0]) and Time.get_ticks_msec() - t0 < 25000:
		await process_frame
	saves.disconnect("loaded", cb)
	return started and bool(got[1])


## sha256 of every main file a campaign must never write: the roster, the inventory and every save (not .bak/.tmp).
## Paths where two parsed JSON values differ (test diagnostics only).
func _diff(a: Variant, b: Variant, at: String) -> Array[String]:
	var out: Array[String] = []
	if a is Dictionary and b is Dictionary:
		for k: Variant in (a as Dictionary).keys() + (b as Dictionary).keys():
			if out.size() < 12 and not out.has(at + "/" + str(k)):
				out.append_array(_diff((a as Dictionary).get(k), (b as Dictionary).get(k), at + "/" + str(k)))
		return out
	if a is Array and b is Array and (a as Array).size() == (b as Array).size():
		for i: int in (a as Array).size():
			out.append_array(_diff(a[i], b[i], at + "/" + str(i)))
		return out
	if typeof(a) != typeof(b) or a != b:
		out.append("%s: %s -> %s" % [at, str(a).left(60), str(b).left(60)])
	return out


func _hashes() -> Dictionary:
	var out := {}
	for f: String in ["characters/roster.json", "characters/inventory.json"]:
		var p := DIR.path_join(f)
		if FileAccess.file_exists(p):
			out[f] = FileAccess.get_sha256(p)
	for f: String in DirAccess.get_files_at(DIR.path_join("saves")):
		if f.ends_with(".json") or f.ends_with(".png"):
			out["saves/" + f] = FileAccess.get_sha256(DIR.path_join("saves").path_join(f))
	return out


func _write_v5_save(id: String, uid: String, nm: String, pos: Vector3) -> void:
	var d := {"meta": {"version": 5, "game": "Immersive Anima", "game_version": "v4.3", "kind": "manual", "slot": id,
		"saved_at": "2026-10-19 18:00:00", "saved_unix": 1792000000.0, "playtime_s": 120.0, "region_id": "hub", "region_name": "Anima Hub",
		"location": "Test spot", "character": "warrior_orange", "character_name": nm, "roster_uid": uid, "thumbnail": id + ".png"},
		"player": {"world_id": "anima", "region_id": "hub", "position": [pos.x, pos.y, pos.z], "facing_deg": 90.0, "character": "warrior_orange",
			"health": 100.0, "max_health": 100.0, "third_person": true, "roster_uid": uid, "character_name": nm, "character_playtime_s": 120.0},
		"discoveries": {"waypoints": [], "regions_visited": ["hub"]}, "waypoints": {"custom": []}, "inventory": {}, "building": {},
		"quests": {}, "adventure": {}, "economy": {}}
	var f := FileAccess.open(DIR.path_join("saves").path_join(id + ".json"), FileAccess.WRITE)
	f.store_string(JSON.stringify(d, "\t"))
	f.close()


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	inv = root.get_node("Inventory")
	eco = root.get_node("Economy")
	ads = root.get_node("AdventureSkills")
	camp = root.get_node_or_null("Campaign")
	mirror = root.get_node("SaveMirror")
	loader = root.get_node("Loader")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	# isolation (tests/test_start_screen.gd:115-120 pattern, plus inventory, mirror, photos and the profiles folder)
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	mirror.set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	camp.set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)   # a lighter hub for the test
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)

	# --- fixture: one legacy character with the legacy kit, its inventory file and a v5 save ---
	var made: Dictionary = roster.call("create", "Kira Vale", "warrior_orange")
	var legacy_uid := str(made.get("uid", ""))
	var legacy_kit := (inv.call("bag", legacy_uid) as Array).size()
	inv.call("save_file")
	_write_v5_save("slot_1", legacy_uid, "Kira Vale", V5_SPOT)
	var legacy_mult := float(ads.call("multiplier"))
	var before := _hashes()
	_check(bool(made.get("ok", false)) and legacy_kit > 0 and before.size() >= 3, "fixture: a legacy character with the legacy kit, its files and a v5 save",
		"%d kit cards, %d files" % [legacy_kit, before.size()])

	# --- 1) create the profile from the legacy character ---
	var cr: Dictionary = camp.call("create_profile_from", legacy_uid)
	var prof := str(cr.get("profile", ""))
	var uid := str(cr.get("uid", ""))
	var pdir := DIR + "/profiles/" + prof + "/"
	_check(bool(cr.get("ok", false)) and prof != "" and uid != "" and uid != legacy_uid, "an adventure profile is made from the character", str(cr))
	_check(bool(camp.call("is_active")) and str(roster.get("path")) == pdir + "characters/roster.json" and str(inv.get("path")) == pdir + "characters/inventory.json"
		and str(saves.get("save_dir")) == pdir + "saves/" and str(mirror.get("subfolder")) == "profiles/%s/" % prof,
		"entering it points the roster, inventory, saves and mirror at the profile folder", "%s | %s" % [roster.get("path"), saves.get("save_dir")])
	var c: Dictionary = roster.call("get_character", uid)
	_check(int(roster.call("count")) == 1 and c.has("campaign") and str(c.get("body", "")) == "warrior_orange" and str(c.get("name", "")) == "Kira Vale",
		"the profile roster holds one clone with the same look, flagged campaign", str(c.get("campaign", {})))
	_check((inv.call("bag", uid) as Array).is_empty(), "the clone's bag is empty: no legacy starter kit", "%d cards" % (inv.call("bag", uid) as Array).size())
	_check(int(eco.call("copper", uid)) == 0 and int(ads.call("class_level", uid)) == 1 and int(ads.call("class_xp", uid)) == 0 and str(ads.call("class_id_of", uid)) == "CL01",
		"level 1, 0 class XP, 0 copper, class CL01")
	var st: Dictionary = camp.get("state")
	var missing: Array[String] = []
	for k: String in SCHEMA_KEYS:
		if not st.has(k):
			missing.append(k)
	_check(missing.is_empty() and int(st.get("revision", -1)) == 0 and str(st.get("character_uid", "")) == uid, "the campaign state has every OPEN_SCHEMA field at revision 0", str(missing))
	_check((saves.call("all_ids") as Array).has("checkpoint"), "the checkpoint slot is listed while the profile is entered")

	# --- 2) start at opening_home ---
	var ok_start: bool = await loader.call("start_game", {"profile": prof, "uid": uid, "spawn": "opening_home"})
	await _frames(30)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	var cmb: Node = player.get_node_or_null(^"combat") if player else null
	if cmb:
		cmb.set("_invuln_until", 1.0e9)   # the test is about saves: a passing monster must not knock the player out
	var dist := player.global_position.distance_to(HOME) if player else 999.0
	_check(ok_start and current_scene != null and current_scene.scene_file_path == HUB and dist < 1.0, "the adventure starts within 1 m of opening_home",
		"%.2f m, at %s" % [dist, str(player.global_position) if player else "?"])
	var arr: TravelArrival = AnimaTravel.arrival
	_check(arr != null and arr.done and arr.on_ground and player != null and player.is_on_floor(), "...standing on the ground",
		"%s on %s" % [arr.info if arr else "no arrival", arr.ground_name if arr else "?"])
	_check(str(roster.get("active_uid")) == uid and bool(camp.call("is_active")) and (inv.call("bag", uid) as Array).is_empty(),
		"the clone is playing, still in the profile, still no legacy kit")

	# --- 3) commands with receipts ---
	var rev0 := int(camp.call("revision"))
	var f1: Dictionary = camp.call("submit", "cprofile-flag-1", rev0, {"type": "flag", "flag": "home_morning_seen"})
	_check(bool(f1.get("ok", false)) and int(f1.get("revision", -1)) == rev0 + 1 and bool(f1.get("saved", false)), "a quest flag commits at the next revision with a critical save", str(f1))
	var key := str(camp.call("receipt_key", "MQ01_01"))
	var grant := {"type": "grant", "receipt": key, "class_xp": 120, "copper": 12000}
	var g1: Dictionary = camp.call("submit", "cprofile-grant-1", int(camp.call("revision")), grant)
	var copper := int(eco.call("copper", uid))
	_check(bool(g1.get("ok", false)) and copper == 12000 and int(ads.call("class_xp", uid)) == 120 and int(eco.call("balance", uid)) == 0,
		"one receipt grants 120 class XP and 12000 copper (shards untouched)", "copper %d, xp %d, shards %d" % [copper, int(ads.call("class_xp", uid)), int(eco.call("balance", uid))])
	_check(str(eco.call("format_copper", copper)) == "1 gold 20 silver", "12000 copper shows as 1 gold 20 silver", str(eco.call("format_copper", copper)))
	var rev1 := int(camp.call("revision"))
	var g1b: Dictionary = camp.call("submit", "cprofile-grant-1", -1, grant)
	var g2: Dictionary = camp.call("submit", "cprofile-grant-2", -1, grant)
	_check(bool(g1b.get("duplicate", false)) and bool(g2.get("duplicate", false)) and int(camp.call("revision")) == rev1
		and int(eco.call("copper", uid)) == 12000 and int(ads.call("class_xp", uid)) == 120,
		"the same request again, or the same receipt in a new request, grants nothing", "rev %d -> %d" % [rev1, int(camp.call("revision"))])
	var stale: Dictionary = camp.call("submit", "cprofile-stale", 0, {"type": "flag", "flag": "never"})
	_check(not bool(stale.get("ok", true)) and str(stale.get("reason", "")) == "stale_revision", "a stale expected revision is refused", str(stale))
	_check(is_equal_approx(float(ads.call("multiplier")), 1.0) and int(ads.call("add_class_xp", 50, "", uid)) == 0, "no x10 multiplier, and class XP needs a receipt key")
	var rs: Dictionary = saves.call("read_save", "checkpoint")
	var data: Dictionary = rs.get("data", {})
	var q: Dictionary = (data.get("quests", {}) as Dictionary).get("campaign", {})
	_check(not data.is_empty() and int((data["meta"] as Dictionary)["version"]) == 6 and int(q.get("revision", -1)) == rev1
		and int((data["inventory"] as Dictionary).get("campaign_revision", -1)) == rev1 and int((data["economy"] as Dictionary).get("campaign_revision", -1)) == rev1
		and bool((q.get("flags", {}) as Dictionary).get("home_morning_seen", false)) and (q.get("receipts", {}) as Dictionary).has(key),
		"the checkpoint is a v6 save: quests.campaign at the same revision as its stamped sections", "rev %d" % int(q.get("revision", -1)))

	# --- 4) reload: exactly what was saved, and still nothing granted twice ---
	(camp.get("state")["flags"] as Dictionary)["not_saved"] = true
	eco.call("add_copper", "cprofile-unsaved", 5, uid)
	ads.call("add_class_xp", 7, "cprofile-unsaved", uid)
	var reloaded := await _load("checkpoint")
	var fl: Dictionary = camp.get("state")["flags"]
	_check(reloaded and bool(fl.get("home_morning_seen", false)) and not fl.has("not_saved") and int(camp.call("revision")) == rev1,
		"reloading the checkpoint restores the saved quest flag and revision (and drops what was never saved)", str(fl))
	_check(int(eco.call("copper", uid)) == 12000 and int(ads.call("class_xp", uid)) == 120 and bool(camp.call("has_receipt", key)),
		"...and the copper, the class XP and the receipt", "copper %d, xp %d" % [int(eco.call("copper", uid)), int(ads.call("class_xp", uid))])
	var g3: Dictionary = camp.call("submit", "cprofile-grant-3", -1, grant)
	_check(bool(g3.get("duplicate", false)) and int(eco.call("copper", uid)) == 12000 and int(ads.call("class_xp", uid)) == 120,
		"after the reload the receipt still grants nothing", str(g3))
	var bad := data.duplicate(true)
	(bad["inventory"] as Dictionary)["campaign_revision"] = rev1 - 1
	var bf := FileAccess.open(str(saves.call("slot_path", "slot_5")), FileAccess.WRITE)
	bf.store_string(JSON.stringify(bad, "\t"))
	bf.close()
	_check(not bool(saves.call("load_slot", "slot_5")) and int(camp.call("revision")) == rev1, "a save whose sections are at another revision is refused")

	# --- 5) leave: the main files untouched ---
	camp.call("leave_profile")
	await _frames(2)
	_check(not bool(camp.call("is_active")) and str(roster.get("path")) == DIR + "/characters/roster.json" and str(inv.get("path")) == DIR + "/characters/inventory.json"
		and str(saves.get("save_dir")) == DIR + "/saves/" and str(mirror.get("subfolder")) == "", "leaving puts every path back")
	var after := _hashes()
	var changed: Array[String] = []
	for f: String in before:
		if str(after.get(f, "")) != str(before[f]):
			changed.append(f)
	for f: String in after:
		if not before.has(f):
			changed.append(f + " (new)")
	_check(changed.is_empty(), "the main roster, inventory and saves are byte-identical after create, enter, checkpoints and leave", str(changed))
	_check(int(roster.call("count")) == 1 and not (roster.call("get_character", legacy_uid) as Dictionary).is_empty()
		and (inv.call("bag", legacy_uid) as Array).size() == legacy_kit, "the legacy character and its kit are as they were")
	_check(is_equal_approx(float(ads.call("multiplier")), legacy_mult) and (saves.call("gather") as Dictionary).get("quests") == {},
		"legacy play again: the old multiplier, and saves carry no campaign", "x%.1f" % float(ads.call("multiplier")))
	_check(not (saves.call("all_ids") as Array).has("checkpoint"), "the checkpoint slot is not listed outside a profile")

	# --- 6) the v5 save loads ---
	var r5: Dictionary = saves.call("read_save", "slot_1")
	var d5: Dictionary = r5.get("data", {})
	_check(not d5.is_empty() and int((d5["meta"] as Dictionary)["version"]) == 6 and d5.get("quests") == {}, "a v5 save migrates to v6 with an empty campaign")
	var ok5 := await _load("slot_1")
	await _frames(10)
	var p5 := get_first_node_in_group(&"player") as Node3D
	var off5 := Vector2(p5.global_position.x - V5_SPOT.x, p5.global_position.z - V5_SPOT.z).length() if p5 else 999.0
	_check(ok5 and not bool(camp.call("is_active")) and str(roster.get("active_uid")) == legacy_uid and off5 < 2.0,
		"the v5 save loads the legacy character at its saved spot, no campaign", "%.2f m off" % off5)

	# --- 7) the start screen's adventure flows (each launch is caught first; Continue is then loaded for real) ---
	DirAccess.remove_absolute(ProjectSettings.globalize_path(pdir + "saves/slot_5.json"))   # the refused mixed-revision fixture of 4)
	var main_before := _hashes()
	var roster_text0 := FileAccess.get_file_as_string(DIR + "/characters/roster.json")
	var steps7: Array[String] = []   # where the main roster changed, if it did
	var ss := (load("res://scenes/ui/start_screen.tscn") as PackedScene).instantiate() as Control
	ss.set_meta(&"no_skip", true)
	var caught: Array[Dictionary] = []
	ss.set("launch", func(o: Dictionary) -> void: caught.append(o))
	root.add_child(ss)
	await _frames(4)
	var cards: Dictionary = ss.get("adventure_buttons")
	_check(cards.has(prof) and ss.get("continue_button") != null, "the title shows a Continue adventure card for the profile beside the legacy Continue", str(cards.keys()))
	if cards.has(prof):
		(cards[prof] as Button).emit_signal("pressed")
		await _frames(2)
	var last: Dictionary = caught.back() if not caught.is_empty() else {}
	_check(str(last.get("profile", "")) == prof and str(last.get("uid", "")) == uid and str(last.get("spawn", "")) == "opening_home",
		"pressing Continue adventure asks for that profile's character", str(last))
	var ok_cont := false
	if not last.is_empty():
		ok_cont = await loader.call("start_game", last)
		await _frames(20)
	var pc := get_first_node_in_group(&"player") as Node3D
	var dc := pc.global_position.distance_to(HOME) if pc else 999.0
	_check(ok_cont and bool(camp.call("is_active")) and str(camp.get("profile")) == prof and int(camp.call("revision")) == rev1
		and bool((camp.get("state")["flags"] as Dictionary).get("home_morning_seen", false)) and int(eco.call("copper", uid)) == 12000 and dc < 3.0,
		"...and loading it enters the profile at its checkpoint (revision, flag, copper, at home)", "rev %d, %.2f m" % [int(camp.call("revision")), dc])
	steps7.append("continue " + str(FileAccess.get_sha256(DIR + "/characters/roster.json") == str(main_before.get("characters/roster.json", ""))))
	camp.call("leave_profile")
	steps7.append("leave " + str(FileAccess.get_sha256(DIR + "/characters/roster.json") == str(main_before.get("characters/roster.json", ""))))
	ss.set("selected", legacy_uid)
	ss.call("show_page", "characters")
	await _frames(2)
	var begin := ss.get("begin_button") as Button
	_check(begin != null and not begin.disabled, "Characters offers Begin the adventure for the picked character")
	var n_launch := caught.size()
	if begin:
		begin.emit_signal("pressed")
		await _frames(2)
	last = caught.back() if caught.size() > n_launch else {}
	var bprof := str(last.get("profile", ""))
	var bc: Dictionary = roster.call("get_character", str(last.get("uid", "")))
	_check(bprof != "" and bprof != prof and str(last.get("spawn", "")) == "opening_home" and str(camp.get("profile")) == bprof
		and str(bc.get("name", "")) == "Kira Vale" and bc.has("campaign"), "Begin the adventure clones the look into a new profile and launches it at opening_home", str(last))
	camp.call("leave_profile")
	steps7.append("begin " + str(FileAccess.get_sha256(DIR + "/characters/roster.json") == str(main_before.get("characters/roster.json", ""))))
	ss.call("_new_adventure_page")   # what the main "Start a new character" pill calls (that pill shows only with no legacy Continue)
	await _frames(2)
	var ne := ss.get("name_edit") as LineEdit
	if ne:
		ne.text = "Nova Reed"
	ss.set("new_body", "warrior_orange")
	n_launch = caught.size()
	var why_n := str(ss.call("create_character"))
	last = caught.back() if caught.size() > n_launch else {}
	var nc: Dictionary = roster.call("get_character", str(last.get("uid", "")))
	_check(why_n == "" and str(last.get("spawn", "")) == "opening_home" and str(last.get("profile", "")) not in ["", prof, bprof]
		and str(nc.get("name", "")) == "Nova Reed" and nc.has("campaign") and int(roster.call("count")) == 1,
		"Start a new character makes the character in a new adventure profile and launches it at opening_home", "%s %s" % [why_n, str(last)])
	camp.call("leave_profile")
	ss.queue_free()
	await _frames(2)
	var main_after := _hashes()
	# the legacy character was playing in the hub since 6): entering a profile first flushes its play time to the main
	# roster (legacy bookkeeping, not a campaign write), so the roster may differ in playtime_s and nothing else
	var rdiff := _diff(JSON.parse_string(roster_text0), JSON.parse_string(FileAccess.get_file_as_string(DIR + "/characters/roster.json")), "")
	var roster_ok := true
	for d: String in rdiff:
		roster_ok = roster_ok and d.begins_with("/characters/0/playtime_s:")
	var changed7: Array[String] = []
	for f: String in main_before:
		if str(main_after.get(f, "")) != str(main_before[f]) and not (f == "characters/roster.json" and roster_ok):
			changed7.append(f)
	for f: String in main_after:
		if not main_before.has(f):
			changed7.append(f + " (new)")
	_check(changed7.is_empty() and int(roster.call("count")) == 1 and (camp.call("profiles") as Array).size() == 3,
		"after the start-screen flows the main inventory and saves are byte-identical and the main roster differs only in the legacy play time; three profiles exist",
		"%s, %d characters, %d profiles; roster unchanged after %s; roster diff %s" % [str(changed7), int(roster.call("count")),
		(camp.call("profiles") as Array).size(), str(steps7), str(rdiff).left(400)])

	_check(catcher.ours.is_empty(), "no script errors or warnings from the campaign, saves, inventory, economy, skills, loader, mirror or start screen", " / ".join(catcher.ours).left(800))
	_end()


func _end() -> void:
	print("CPROFILE RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
