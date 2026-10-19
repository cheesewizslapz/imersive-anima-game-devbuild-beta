extends SceneTree
## Save mirror + short ids test (savemirror, Oct 12, 2026): a save lands in the mirror with an identical SHA-1 (slots,
## quick, autosave, the roster; the picture too), the README is written once, no .bak / .tmp is copied, a failing mirror
## never fails the real save and warns once, the game never reads from the mirror (a source scan, and a runtime check
## with a tampered mirror), the setting turns it off, new uids are "chr-" + 8 hex, an old roster migrates (its saves, bag
## file and card picture follow), and no string in a written save or roster is long unless it is a name, path, date/time
## or body id.
##   godot --headless --debug --path <proj> --script res://tests/test_save_mirror.gd
const DIR := "user://mirror_test"
const UID_RE := "^chr-[0-9a-f]{8}$"
## keys whose values may be long: names, places, paths, date/times, body ids
const LONG_OK: Array[String] = ["name", "character_name", "location", "region_name", "place", "portrait", "saved_at",
	"game_version", "photo", "body", "character", "home", "region", "region_id", "title"]
var fails := 0
var roster: Node
var saves: Node
var mirror: Node
var reg: Node
var gd: String


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("MIRROR %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _sha(p: String) -> String:
	if not FileAccess.file_exists(p):
		return "(missing)"
	var h := HashingContext.new()
	h.start(HashingContext.HASH_SHA1)
	h.update(FileAccess.get_file_as_bytes(p))
	return h.finish().hex_encode()


func _write(p: String, text: String) -> void:
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	var f := FileAccess.open(p, FileAccess.WRITE)
	f.store_string(text)
	f.close()


func _read(p: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(p))


func _files_under(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f: String in DirAccess.get_files_at(dir):
		out.append(f)
	for d: String in DirAccess.get_directories_at(dir):
		for f: String in _files_under(dir.path_join(d)):
			out.append(d + "/" + f)
	return out


## Every string value (and array item) longer than 24 characters whose key is not in LONG_OK: "key=value".
func _long_strings(v: Variant, key: String = "") -> Array[String]:
	var out: Array[String] = []
	if v is String:
		if (v as String).length() > 24 and not LONG_OK.has(key):
			out.append("%s=%s" % [key, v])
	elif v is Dictionary:
		for k: Variant in v:
			out.append_array(_long_strings(v[k], str(k)))
	elif v is Array:
		for e: Variant in v:
			out.append_array(_long_strings(e, key))
	return out


func _run() -> void:
	await process_frame
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	mirror = root.get_node("SaveMirror")
	reg = root.get_node("SettingsRegistry")
	gd = ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	reg.set("path", DIR + "/settings.cfg")
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	var mdir := gd + "/mirror/"
	mirror.set("folder_override", mdir)
	reg.call("set_value", "save_mirror", true)

	# --- off by default without C:/LocalStudio (no folder, no override) ---
	mirror.set("folder_override", "")
	var no_studio := str(mirror.call("mirror_dir")) == "" or OS.get_name() == "Windows"
	_check(no_studio, "with no mirror folder set and no C:/LocalStudio the mirror is off", str(mirror.call("mirror_dir")))
	mirror.set("folder_override", mdir)
	_check(bool(reg.call("get_default", "save_mirror")), "the Save mirror setting is on by default")

	# --- uids ---
	var re := RegEx.create_from_string(UID_RE)
	var seen := {}
	var all_ok := true
	for _i in 500:
		var u := str(roster.call("new_uid"))
		all_ok = all_ok and re.search(u) != null and not seen.has(u)
		seen[u] = true
	_check(all_ok, "500 new uids match ^chr-[0-9a-f]{8}$ and are different")
	var taken: Array = seen.keys()
	_check(not taken.has(str(roster.call("new_uid", taken))), "new_uid skips the uids already in the roster")
	var r1: Dictionary = roster.call("create", "Mira", "korvax_card")
	var r2: Dictionary = roster.call("create", "Tarn", "korvax")
	_check(bool(r1["ok"]) and bool(r2["ok"]) and re.search(str(r1["uid"])) != null and re.search(str(r2["uid"])) != null and str(r1["uid"]) != str(r2["uid"]),
		"a created character gets a short uid", "%s %s" % [r1["uid"], r2["uid"]])
	var outs: Array = (roster.call("active") as Dictionary)["outfits"]
	_check(outs.size() == 3 and str((outs[0] as Dictionary)["id"]) == "out-1" and str((outs[2] as Dictionary)["id"]) == "out-3", "outfits are out-1 .. out-3")

	# --- slot saves are mirrored, byte for byte ---
	# (a headless run has no screen, so the save has no picture; the picture is added by hand further down)
	_check(bool(saves.call("save_slot", "slot_1")), "slot_1 saves")
	_check(_sha(gd + "/saves/slot_1.json") == _sha(mdir + "slot_1.json") and FileAccess.file_exists(mdir + "slot_1.json"), "slot_1.json is in the mirror with an identical SHA-1")
	_check(FileAccess.file_exists(mdir + "README.txt") and FileAccess.get_file_as_string(mdir + "README.txt").contains("does not load from here") and DirAccess.dir_exists_absolute(mdir + "characters"),
		"the README and characters/ were made on first use")
	_write(mdir + "README.txt", "edited by hand")
	saves.call("save_slot", "slot_1")
	_check(FileAccess.get_file_as_string(mdir + "README.txt") == "edited by hand", "the README is written once")
	_check(bool(saves.call("quicksave")) and _sha(gd + "/saves/quick.json") == _sha(mdir + "quick.json") and FileAccess.file_exists(mdir + "quick.json"), "the quicksave is mirrored")
	var aid := str(saves.call("autosave", "test"))
	_check(aid.begins_with("auto_") and _sha(gd + "/saves/%s.json" % aid) == _sha(mdir + aid + ".json") and FileAccess.file_exists(mdir + aid + ".json"), "an autosave is mirrored", aid)
	# the picture
	var img := Image.create(8, 8, false, Image.FORMAT_RGB8)
	img.fill(Color(0.8, 0.3, 0.2))
	img.save_png(gd + "/saves/slot_2.png")
	saves.call("save_slot", "slot_2")     # headless: no picture is taken, so the save removes any old one ...
	img.save_png(gd + "/saves/slot_2.png")   # ... and a real one is put back before the signal, as a windowed run has it
	saves.emit_signal("slot_written", "slot_2", DIR + "/saves/slot_2.json")
	_check(_sha(gd + "/saves/slot_2.png") == _sha(mdir + "slot_2.png") and FileAccess.file_exists(mdir + "slot_2.png"), "the slot picture is mirrored with an identical SHA-1")
	saves.call("save_slot", "slot_2")
	_check(not FileAccess.file_exists(mdir + "slot_2.png"), "a picture the save no longer has leaves the mirror")
	# no .bak / .tmp, nothing but saves and the roster
	saves.call("save_slot", "slot_1")
	saves.call("save_slot", "slot_1")
	_check(FileAccess.file_exists(gd + "/saves/slot_1.json.bak"), "(the real slot has its .bak)")
	var bad := _files_under(mdir).filter(func(f: String) -> bool: return f.ends_with(".bak") or f.ends_with(".tmp") or f.contains("settings") or f.contains("keybind"))
	_check(bad.is_empty(), "no .bak, .tmp, settings or keybinds in the mirror", str(_files_under(mdir)))

	# --- the roster ---
	roster.call("save_roster")
	_check(FileAccess.file_exists(mdir + "characters/roster.json") and _sha(gd + "/characters/roster.json") == _sha(mdir + "characters/roster.json"), "characters/roster.json is mirrored with an identical SHA-1")
	roster.call("rename", str(r1["uid"]), "Mira Two")
	_check(_sha(gd + "/characters/roster.json") == _sha(mdir + "characters/roster.json"), "a roster change is mirrored right away")

	# --- v4.0 (bugs40): characters/inventory.json is mirrored; deleting a slot drops the mirror's own copy only ---
	var inv := root.get_node("Inventory")
	var inv_was := str(inv.get("path"))
	inv.set("path", DIR + "/characters/inventory.json")
	inv.call("save_file")
	_check(FileAccess.file_exists(mdir + "characters/inventory.json") and _sha(gd + "/characters/inventory.json") == _sha(mdir + "characters/inventory.json"),
		"characters/inventory.json is mirrored with an identical SHA-1")
	inv.set("path", inv_was)
	saves.call("save_slot", "slot_5")
	img.save_png(gd + "/saves/slot_5.png")
	saves.emit_signal("slot_written", "slot_5", DIR + "/saves/slot_5.json")
	var had5 := FileAccess.file_exists(mdir + "slot_5.json") and FileAccess.file_exists(mdir + "slot_5.png")
	saves.call("delete_slot", "slot_5")
	_check(had5 and not FileAccess.file_exists(mdir + "slot_5.json") and not FileAccess.file_exists(mdir + "slot_5.png") and not FileAccess.file_exists(gd + "/saves/slot_5.json"),
		"deleting a slot removes its .json and .png from the mirror too", "had %s" % had5)
	saves.call("save_slot", "slot_5")
	_write(mdir + "slot_5.json", "kept by hand")
	saves.call("delete_slot", "slot_5")
	_check(FileAccess.get_file_as_string(mdir + "slot_5.json") == "kept by hand" and FileAccess.file_exists(mdir + "README.txt"),
		"a mirror copy that was changed by hand is left when its slot is deleted (only the game's own copies go)")
	DirAccess.remove_absolute(mdir + "slot_5.json")

	# --- long strings ---
	Inventory_fill()
	saves.call("save_slot", "slot_3")
	roster.call("save_roster")
	var long: Array[String] = []
	for p: String in [DIR + "/saves/slot_3.json", DIR + "/characters/roster.json"]:
		long.append_array(_long_strings(_read(p)))
	_check(long.is_empty(), "no string in a written save or roster is over 24 characters (except names, paths, date/times, body ids)", str(long))
	var s3: Dictionary = _read(DIR + "/saves/slot_3.json")
	_check(str((s3["player"] as Dictionary)["roster_uid"]) == str(roster.get("active_uid")) and re.search(str(roster.get("active_uid"))) != null, "the save holds the short roster uid")

	# --- the game never reads from the mirror: runtime ---
	var real_pos: Variant = ((saves.call("read_save", "slot_1") as Dictionary)["data"] as Dictionary)["player"]["position"]
	var forged: Dictionary = _read(mdir + "slot_1.json")
	forged["player"]["position"] = [999.0, 999.0, 999.0]
	_write(mdir + "slot_1.json", JSON.stringify(forged))
	var again: Variant = ((saves.call("read_save", "slot_1") as Dictionary)["data"] as Dictionary)["player"]["position"]
	_check(str(again) == str(real_pos) and str(again) != "[999.0, 999.0, 999.0]", "a tampered mirror save is not what the game reads")
	saves.call("delete_slot", "slot_4")
	_write(mdir + "slot_4.json", FileAccess.get_file_as_string(mdir + "slot_3.json"))
	_check((saves.call("read_save", "slot_4") as Dictionary).is_empty() and (saves.call("slot_info", "slot_4") as Dictionary).is_empty(), "a save that exists only in the mirror is not loadable")
	var mr: Dictionary = _read(mdir + "characters/roster.json")
	(mr["characters"] as Array).clear()
	_write(mdir + "characters/roster.json", JSON.stringify(mr))
	var n_before := int(roster.call("count"))
	roster.call("load_roster")
	_check(int(roster.call("count")) == n_before and n_before >= 2, "an emptied mirror roster does not change the loaded roster", str(n_before))
	# --- the game never reads from the mirror: source scan ---
	var offenders: Array[String] = []
	var mentions: Array[String] = []
	for f: String in _gd_files("res://scripts"):
		var t := FileAccess.get_file_as_string(f)
		if f.ends_with("/save_mirror.gd"):
			if t.contains("FileAccess.READ") or t.contains("ModeFlags.READ") or RegEx.create_from_string("(?<![a-z_])load\\(").search(t) != null or t.contains("parse_json") or t.contains("JSON.new"):
				offenders.append(f + " (reads or parses in the mirror script)")
			continue
		if t.contains("mirror_dir("):
			mentions.append(f)
		if (t.contains("SaveMirror") and not f.ends_with("settings_screen.gd")) and not f.ends_with("settings_registry.gd"):
			offenders.append(f + " (names SaveMirror)")
	_check(offenders.is_empty() and mentions.is_empty(), "no game script besides the mirror and Settings names the mirror folder; the mirror script never reads or parses", str(offenders) + str(mentions))
	roster.call("load_roster")

	# --- an unwritable mirror never fails the real save, and warns once ---
	_write(gd + "/blocker", "a file where a folder should be")
	mirror.set("folder_override", gd + "/blocker/mirror/")
	mirror.set("warned", false)
	mirror.set("warnings_logged", 0)
	var ok1 := bool(saves.call("save_slot", "slot_5"))
	var ok2 := bool(saves.call("save_slot", "slot_5"))
	roster.call("save_roster")
	_check(ok1 and ok2 and FileAccess.file_exists(gd + "/saves/slot_5.json"), "with an unwritable mirror the real saves still succeed")
	_check(int(mirror.get("warnings_logged")) == 1, "the warning is logged once for several failed copies", str(mirror.get("warnings_logged")))
	# a mirror folder that exists but a blocked file (a folder where slot_1.json should go)
	DirAccess.make_dir_recursive_absolute(gd + "/mirror2/slot_1.json/inner")
	mirror.set("folder_override", gd + "/mirror2/")
	mirror.set("warned", false)
	mirror.set("warnings_logged", 0)
	_check(bool(saves.call("save_slot", "slot_1")) and int(mirror.get("warnings_logged")) <= 1, "a blocked file in the mirror does not fail the save either", str(mirror.get("warnings_logged")))

	# --- the setting turns it off ---
	mirror.set("folder_override", gd + "/mirror3/")
	reg.call("set_value", "save_mirror", false)
	saves.call("save_slot", "slot_1")
	_check(not DirAccess.dir_exists_absolute(gd + "/mirror3") and str(mirror.call("mirror_dir")) == "", "with the setting off nothing is mirrored and no folder is made")
	reg.call("set_value", "save_mirror", true)
	saves.call("save_slot", "slot_1")
	_check(FileAccess.file_exists(gd + "/mirror3/slot_1.json"), "turning it back on mirrors again")
	_check(mirror.has_method("open_save_folder") and mirror.has_method("open_mirror_folder"), "the two Settings buttons have methods")
	var btn: Array = reg.get("BUTTONS")["interface"] if reg.get("BUTTONS") is Dictionary else []
	_check((btn as Array).size() == 2 and str(btn[0][1]) == "open_save_folder" and str(btn[1][1]) == "open_mirror_folder", "Settings > Interface lists Open save folder and Open mirror folder")

	# sync at start: a missing or older mirror copy is brought up to date, an equal one is left alone
	mirror.set("folder_override", gd + "/mirror/")
	DirAccess.remove_absolute(mdir + "slot_1.json")
	_write(mdir + "characters/roster.json", "older copy")
	var n_sync := int(mirror.call("sync_all"))
	_check(n_sync >= 2 and _sha(gd + "/saves/slot_1.json") == _sha(mdir + "slot_1.json") and _sha(gd + "/characters/roster.json") == _sha(mdir + "characters/roster.json"), "the start-up sync brings back a missing slot and an older roster copy", str(n_sync))
	_check(int(mirror.call("sync_all")) == 0, "a second sync copies nothing (all equal)")
	# the folder setting ([creator] mirror_folder in settings.cfg) and the Settings screen's two buttons
	mirror.set("folder_override", "")
	reg.call("set_section", "creator", {"mirror_folder": gd + "/mirror4"})
	_check(str(mirror.call("mirror_dir")) == gd + "/mirror4/", "the mirror_folder setting sets the folder", str(mirror.call("mirror_dir")))
	reg.call("set_section", "creator", {})
	var scr: Control = (load("res://scripts/ui/settings_screen.gd") as GDScript).new()
	scr.set("tab", "interface")
	root.add_child(scr)
	await process_frame
	var btns: Dictionary = scr.get("_buttons")
	_check(btns.has("open_save_folder") and btns.has("open_mirror_folder") and (btns["open_save_folder"] as Button).text == "Open save folder" and (btns["open_mirror_folder"] as Button).text == "Open mirror folder",
		"the Settings screen shows the two buttons on the Interface tab")
	scr.call("_show_tab", "display")
	_check((scr.get("_buttons") as Dictionary).is_empty(), "other tabs have no such buttons")
	scr.queue_free()
	mirror.set("folder_override", gd + "/mirror/")

	# --- migration of an old roster ---
	_migration_test(re)

	print("MIRROR RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)


## Fills the active character's bag so the saves hold real item ids.
func Inventory_fill() -> void:
	var inv := root.get_node_or_null("Inventory")
	if inv:
		inv.call("bag", str(roster.get("active_uid")))


func _gd_files(dir: String) -> Array[String]:
	var out: Array[String] = []
	for f: String in DirAccess.get_files_at(dir):
		if f.ends_with(".gd"):
			out.append(dir.path_join(f))
	for d: String in DirAccess.get_directories_at(dir):
		out.append_array(_gd_files(dir.path_join(d)))
	return out


func _migration_test(re: RegEx) -> void:
	var m := DIR + "/mig"
	DirAccess.make_dir_recursive_absolute(gd + "/mig/saves")
	DirAccess.make_dir_recursive_absolute(gd + "/mig/characters/cards")
	var old_a := "c19a3f2b1c4a1234"
	var old_b := "c19a3f2b1c4aabcd"
	var chars: Array = []
	for pair: Array in [[old_a, "Ana", "korvax"], [old_b, "Bo", "gorran"]]:
		chars.append({"uid": pair[0], "name": pair[1], "body": pair[2], "portrait": DIR + "/mig/characters/cards/%s.png" % pair[0]})
	_write(gd + "/mig/characters/roster.json", JSON.stringify({"version": 1, "active": old_b, "characters": chars}))
	var img := Image.create(4, 4, false, Image.FORMAT_RGB8)
	for u: String in [old_a, old_b]:
		img.save_png(gd + "/mig/characters/cards/%s.png" % u)
	_write(gd + "/mig/characters/inventory.json", JSON.stringify({"version": 1, "bags": {old_a: [], old_b: []}}))
	for slot: String in ["slot_1", "auto_2"]:
		var save: Dictionary = {"meta": {"version": 2, "slot": slot, "roster_uid": old_b}, "player": {"position": [1, 2, 3], "roster_uid": old_b, "character": "gorran"},
			"inventory": {"version": 1, "bags": {old_b: [], old_a: []}}}
		_write(gd + "/mig/saves/%s.json" % slot, JSON.stringify(save, "\t"))
	var unrelated := '{"meta": {"version": 2}, "player": {"position": [1, 2, 3], "roster_uid": "chr-0badc0de"}}'
	_write(gd + "/mig/saves/slot_3.json", unrelated)
	roster.set("path", m + "/characters/roster.json")
	roster.set("saves_dir_override", m + "/saves/")
	roster.call("load_roster")
	var mig: Dictionary = roster.get("last_migration")
	var list: Array = roster.get("characters")
	var na := str((list[0] as Dictionary)["uid"])
	var nb := str((list[1] as Dictionary)["uid"])
	_check(mig.size() == 2 and re.search(na) != null and re.search(nb) != null and na != nb and str(mig[old_a]) == na and str(mig[old_b]) == nb, "an old roster migrates to short uids", "%s %s" % [na, nb])
	_check(str(roster.get("active_uid")) == nb, "the active character follows the migration")
	var disk: Dictionary = _read(gd + "/mig/characters/roster.json")
	_check(str((disk["characters"] as Array)[0]["uid"]) == na and FileAccess.file_exists(gd + "/mig/characters/roster.json.bak") and str(disk["active"]) == nb, "the migrated roster is written, the old one kept as .bak")
	var ok_saves := true
	for slot: String in ["slot_1", "auto_2"]:
		var s: Dictionary = _read(gd + "/mig/saves/%s.json" % slot)
		ok_saves = ok_saves and str(s["player"]["roster_uid"]) == nb and str(s["meta"]["roster_uid"]) == nb \
			and (s["inventory"]["bags"] as Dictionary).has(nb) and (s["inventory"]["bags"] as Dictionary).has(na) \
			and FileAccess.file_exists(gd + "/mig/saves/%s.json.bak" % slot) and FileAccess.get_file_as_string(gd + "/mig/saves/%s.json.bak" % slot).contains(old_b)
	_check(ok_saves, "every save's roster_uid and bag keys point at the new uids, each keeps its .bak")
	_check(FileAccess.get_file_as_string(gd + "/mig/saves/slot_3.json") == unrelated, "a save that already had a short uid is left untouched")
	var inv: Dictionary = _read(gd + "/mig/characters/inventory.json")
	_check((inv["bags"] as Dictionary).has(na) and (inv["bags"] as Dictionary).has(nb) and not (inv["bags"] as Dictionary).has(old_a), "characters/inventory.json follows")
	_check(FileAccess.file_exists(gd + "/mig/characters/cards/%s.png" % na) and not FileAccess.file_exists(gd + "/mig/characters/cards/%s.png" % old_a)
		and str((list[0] as Dictionary)["portrait"]).contains(na) and FileAccess.file_exists(ProjectSettings.globalize_path(str((list[0] as Dictionary)["portrait"]))), "the card picture is renamed and the portrait path follows")
	roster.call("load_roster")
	_check((roster.get("last_migration") as Dictionary).is_empty() and str((roster.get("characters") as Array)[0]["uid"]) == na, "loading again migrates nothing and keeps the uids")
	# a run that stopped half way (saves rewritten, roster still old) gives the same new uids
	_write(gd + "/mig/characters/roster.json", JSON.stringify({"version": 1, "active": old_b, "characters": chars}))
	roster.call("load_roster")
	_check(str((roster.get("characters") as Array)[0]["uid"]) == na and str((roster.get("characters") as Array)[1]["uid"]) == nb, "the same old uid always becomes the same new uid")
	# the real game files are back
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
