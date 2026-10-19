extends SceneTree
## Gear grip and character clean-up test (merge v3.4, Oct 12, 2026): the solved weapon grip holds the blade up and the
## edge forward in Idle on the four card bodies (within 20 degrees of the design pose: blade up tilted 20 degrees
## forward, edge forward); picking three weapons changes what is in the hand; an item with no 3D model shows the
## stand-in of its kind; a body switch keeps the gear (also when the roster's own hook is off); the old Korvax and
## Gorran ids map to the card bodies (switching, roster, saves v1/v2/v3) and are hidden from the picker; turntable-only
## bodies can't be worn; every body's picker card and roster card use its portrait; SaveManager.skip_next_autosave.
##   godot --headless --debug --fixed-fps 60 --path <proj> --script res://tests/test_gear_grip.gd
const SCENE := "res://scenes/hub/hub_main.tscn"
const DIR := "user://gear_grip_test"
const CARD_BODIES: Array[String] = ["korvax_card", "gorran_card", "s09_drak", "s19_valka"]
const TILT := 20.0
const LIMIT := 20.0
var fails := 0
var hub: Node3D
var player: CharacterBody3D
var ctl: Node
var roster: Node
var saves: Node


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("GEARGRIP %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n * maxi(roundi(Engine.physics_ticks_per_second / 60.0), 1):
		await physics_frame


func _write(path: String, data: Variant) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	f.store_string(JSON.stringify(data, " "))
	f.close()


func _avatar() -> Node3D:
	return ctl.get("avatar") as Node3D


## The grip node holding something in one hand ("right" / "left"), null when the hand is empty.
func _grip(side: String) -> Node3D:
	for g: Node3D in _avatar().get("weapons"):
		var att := g.get_parent()
		if att and str(att.get_meta(&"hand", "")) == side:
			return g
	return null


## What the hand holds: the name of the grip's first child (the weapon scene's root, or standin_<kind>).
func _held(side: String) -> String:
	var g := _grip(side)
	return str(g.get_child(0).name) if g and g.get_child_count() > 0 else ""


## Degrees between the held item's +Y and the design blade direction, and between its +Z and the design edge, in the
## avatar's frame (the bodies face the avatar's -Z).
func _angles(side: String) -> Vector2:
	var g := _grip(side)
	if g == null:
		return Vector2(180, 180)
	var b := _avatar().global_basis.orthonormalized().inverse() * g.global_basis.orthonormalized()
	var up := Vector3(0, cos(deg_to_rad(TILT)), -sin(deg_to_rad(TILT)))
	var edge := Vector3(0, -sin(deg_to_rad(TILT)), -cos(deg_to_rad(TILT)))
	return Vector2(rad_to_deg(b.y.normalized().angle_to(up)), rad_to_deg(b.z.normalized().angle_to(edge)))


func _run() -> void:
	await process_frame
	root.get_node("Settings").call("set_v", "show_test_bodies", true)   # v4.0 (bugs40): these checks use the test bodies
	roster = root.get_node("CharacterRoster")
	saves = root.get_node("SaveManager")
	var gd := ProjectSettings.globalize_path(DIR)
	OS.execute("rm", ["-rf", gd])
	DirAccess.make_dir_recursive_absolute(gd + "/saves")
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	hub = (load(SCENE) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	player = get_first_node_in_group(&"player") as CharacterBody3D
	ctl = player.get_node("avatar_controller")
	await _frames(90)

	# --- the character list: card bodies playable, old ones hidden, aliases ---
	var ids: Array = ctl.get("ids")
	var names: Dictionary = {}
	var dup := ""
	for id: String in ids:
		var n := str(((ctl.get("records") as Dictionary)[id] as Dictionary).get("name", id))
		if names.has(n):
			dup = n
		names[n] = true
	var pl_ids: Array = ctl.get("playable")   # Oct 15: Warrior Orange is a finished body too (first), so the card bodies are in the list, not the whole list
	# Oct 14 (index.json): Warrior Orange is the one K-playable body; the card bodies moved to the assets group
	_check(pl_ids.has("warrior_orange") and ids.has("korvax_card") and ids.has("gorran_card") and not ids.has("korvax") and not ids.has("gorran") and dup == "",
		"Warrior Orange is playable, the card bodies are listed, the old records are hidden, no duplicate names", "%s playable %s dup '%s'" % [str(ids), str(pl_ids), dup])
	var kr: Dictionary = (ctl.get("records") as Dictionary).get("korvax_card", {})
	var gr: Dictionary = (ctl.get("records") as Dictionary).get("gorran_card", {})
	_check(str(kr.get("name")) == "Korvax Sunfang" and str(gr.get("name")) == "Gorran Skycrusher" and str(kr.get("status")) == "final" and str(gr.get("status")) == "final",
		"the card bodies carry the names, titles and final status", "%s / %s" % [kr.get("name"), gr.get("name")])
	var old_rec: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/characters/korvax.json"))
	_check(old_rec is Dictionary and str((old_rec as Dictionary).get("status")) == "retired" and FileAccess.file_exists("res://assets/characters/korvax/korvax.glb"),
		"the old records stay on disk with status retired")
	ctl.call("switch_to", "gorran", false)
	await _frames(3)
	_check(str(ctl.get("current_id")) == "gorran_card", "switching to an old id wears the card body", str(ctl.get("current_id")))
	ctl.call("switch_to", "korvax_card", false)
	await _frames(3)
	var picker: Node = ctl.call("open_picker")
	await _frames(3)
	var cards := picker.find_children("card_*", "Button", true, false) if picker else []
	var card_ids: Array[String] = []
	for c: Node in cards:
		card_ids.append(str(c.name).trim_prefix("card_"))
	_check(not card_ids.has("korvax") and not card_ids.has("gorran") and card_ids.has("korvax_card") and card_ids.size() == ids.size(),
		"the picker grid shows each body once and no old body", str(card_ids))
	var portraits_ok := true
	var miss := ""
	for id: String in ids:
		var tex: Texture2D = picker.call("picture_of", id) if picker else null
		var want := "res://assets/characters/portraits/%s.png" % id
		if not ResourceLoader.exists(want) or tex == null or tex.resource_path != want:
			portraits_ok = false
			miss = id
	_check(portraits_ok, "every body's picker card is its front cut-out portrait", miss)
	var screen_script: GDScript = load("res://scripts/character/character_screen.gd")
	var cs: Node = screen_script.new()
	cs.set("roster", roster)
	var ptex: Texture2D = cs.call("portrait", "korvax")
	_check(ptex != null and ptex.resource_path.ends_with("portraits/korvax_card.png"), "the roster card's portrait follows the alias too",
		ptex.resource_path if ptex else "none")
	cs.free()
	# --- turntable-only bodies ---
	var tt: Array[String] = []
	for id: String in ids:
		if bool(ctl.call("is_turntable_only", id)):
			tt.append(id)
	var before := str(ctl.get("current_id"))
	var refused := true
	for id: String in tt:
		ctl.call("switch_to", id, false)
		await _frames(2)
		refused = refused and str(ctl.get("current_id")) == before and not bool((roster.call("create", "Look " + id.right(3), id) as Dictionary)["ok"])
	if picker:
		picker.call("close")
	await _frames(2)
	_check(tt.size() == 3 and refused, "turntable-only bodies can't be worn (switch and roster refuse)", str(tt))
	for id: String in ["s21_szyra", "s11_orra", "s12_sable", "s11_vex"]:
		var rec: Dictionary = (ctl.get("records") as Dictionary).get(id, {})
		_check(not rec.is_empty() and str(rec.get("status")) == "test" and bool(ctl.call("has_model", id)) and (rec.get("weapon_grip", {}) as Dictionary).has("finger_m"),
			"%s is imported (assets, TEST badge, model, its own grip)" % id)

	# --- a character with gear ---
	var r: Dictionary = roster.call("create", "Grip Test", "korvax_card")
	var uid := str(r["uid"])
	roster.call("switch_to", uid)
	await _frames(30)
	# --- the grip in Idle on the four card bodies ---
	for body: String in CARD_BODIES:
		roster.call("set_body", uid, body)
		roster.call("equip", uid, "main_hand", "")
		await _frames(60)
		var a := _angles("right")
		_check(a.x < LIMIT and a.y < LIMIT, "%s: in Idle the blade points up and the edge forward (right hand)" % body, "blade %.1f, edge %.1f deg" % [a.x, a.y])
		roster.call("equip", uid, "main_hand", "g01_kingbreaker")
		await _frames(10)
		a = _angles("right")
		_check(a.x < LIMIT and a.y < LIMIT and _held("right") == "standin_sword", "%s: an equipped sword stand-in holds the same way" % body, "blade %.1f, edge %.1f deg" % [a.x, a.y])
	roster.call("set_body", uid, "korvax_card")
	roster.call("equip", uid, "main_hand", "")
	roster.call("equip", uid, "off_hand", "")
	await _frames(60)
	var al := _angles("left")
	_check(al.x < LIMIT and al.y < LIMIT, "korvax_card: the left hand's axe points up with the edge forward", "blade %.1f, edge %.1f deg" % [al.x, al.y])
	# --- three weapons: the mesh in the hand changes each time ---
	var seen: Array[String] = []
	for it: String in ["w_korvax_axe_large", "w_gorran_maul", "g01_thunderjaw"]:
		roster.call("equip", uid, "main_hand", it)
		await _frames(3)
		seen.append(_held("right"))
	_check(seen[0].begins_with("korvax_axe_large") and seen[1].begins_with("gorran_maul") and seen[2] == "standin_axe" and seen[0] != seen[1] and seen[1] != seen[2]
		and (_avatar().get("weapons") as Array).size() <= 2, "picking three weapons changes the mesh in the hand each time", str(seen))
	# --- items with no model show the stand-in of their kind ---
	var kinds := {"g02_gravebell": "standin_hammer", "storm_bow": "standin_bow", "tide_trident": "standin_staff", "cosmic_blade": "standin_sword"}
	var ok_kinds := true
	var got := []
	for it: String in kinds:
		roster.call("equip", uid, "main_hand", it)
		await _frames(2)
		got.append(_held("right"))
		ok_kinds = ok_kinds and _held("right") == str(kinds[it])
	roster.call("equip", uid, "off_hand", "g03_sneezecannon")
	await _frames(2)
	_check(ok_kinds and _held("left") == "standin_gauntlet", "an item with no 3D model shows the stand-in of its kind (hammer, bow, staff, sword; gauntlet in the off hand)", str(got) + " " + _held("left"))
	_check(_avatar().find_children("standin_sword", "", true, false).is_empty() or _held("right") == "standin_sword", "the previous stand-in is gone after a swap")
	# --- a body switch keeps the gear ---
	roster.call("equip", uid, "main_hand", "storm_bow")
	await _frames(2)
	var before_k := str(ctl.get("current_id"))
	var st_k: Node = root.get_node("Settings")
	var was_all := bool(st_k.call("get_v", "k_cycles_all"))
	st_k.call("set_v", "k_cycles_all", true)   # one playable body now: K walks every body for this check
	ctl.call("cycle")
	await _frames(5)
	st_k.call("set_v", "k_cycles_all", was_all)
	_check(str(ctl.get("current_id")) != before_k and _held("right") == "standin_bow" and _held("left") == "standin_gauntlet", "K to another body keeps the held items",
		"%s: %s / %s" % [ctl.get("current_id"), _held("right"), _held("left")])
	var hook: Callable = Callable(roster, "_on_body_changed")
	if ctl.is_connected("character_changed", hook):
		ctl.disconnect("character_changed", hook)
	ctl.call("switch_to", "s21_szyra", false)
	await _frames(5)
	_check(_held("right") == "standin_bow", "a body switch puts the gear back even without the roster's hook (built into switch_to)", _held("right"))
	ctl.connect("character_changed", hook)
	roster.call("set_body", uid, "korvax_card")
	await _frames(3)

	# --- saves: v1, v2 and v3 with an old body id all come out as v3 on the card body ---
	var base := {"meta": {"version": 1, "game": "Immersive Anima", "kind": "manual", "slot": "slot_4", "saved_at": "test", "saved_unix": 1.0,
		"playtime_s": 5.0, "region_id": "hub", "region_name": "Home", "location": "Clearing", "character": "korvax"},
		"player": {"world_id": "anima", "region_id": "hub", "position": [0.0, 0.0, 24.0], "facing_deg": 0.0, "character": "korvax", "health": 100.0,
			"max_health": 220.0, "third_person": true},
		"discoveries": {}, "waypoints": {}, "inventory": {}, "building": {}, "quests": {}}
	var mig_ok := true
	var detail := ""
	for v: int in [1, 2, 3]:
		var d: Dictionary = base.duplicate(true)
		(d["meta"] as Dictionary)["version"] = v
		if v >= 2:
			(d["player"] as Dictionary)["roster_uid"] = uid
			(d["meta"] as Dictionary)["roster_uid"] = uid
		if v >= 3:
			d["adventure"] = {}
		_write(DIR + "/saves/slot_4.json", d)
		var rs: Dictionary = saves.call("read_save", "slot_4")
		var dd: Dictionary = rs.get("data", {})
		var good: bool = not dd.is_empty() and int((dd["meta"] as Dictionary)["version"]) >= 3 and str((dd["player"] as Dictionary)["character"]) == "korvax_card" \
			and dd.get("adventure") is Dictionary and (dd["player"] as Dictionary).has("roster_uid")
		mig_ok = mig_ok and good
		detail += "v%d %s  " % [v, "ok" if good else str(dd.get("player", {}))]
	_check(mig_ok, "one _migrate path takes a v1, v2 or v3 save to v3 and maps the old body", detail)
	var ros_raw := {"version": 1, "active": "chr-0000aa01", "characters": [{"uid": "chr-0000aa01", "name": "Old Body", "body": "gorran"}]}
	_write(DIR + "/roster_old.json", ros_raw)
	roster.set("path", DIR + "/roster_old.json")
	roster.call("load_roster")
	_check(str((roster.call("active") as Dictionary).get("body", "")) == "gorran_card", "a roster entry wearing an old body loads on the card body")
	roster.set("path", DIR + "/roster.json")
	roster.call("load_roster")
	# --- the stage: the clearing's cream stone is hidden behind a live-world stage, Notify waits, both come back ---
	var tp: Node = hub.find_child("TerrainParams", true, false)
	var tmat: Object = (tp.get_node(tp.get("terrain_path") as NodePath) as Node).get("material") if tp else null
	var screen: Node = roster.call("open_screen")
	await _frames(5)
	screen.call("set_backdrop", "world")
	await _frames(5)
	var bd: Node = screen.get("backdrop")
	var why := "mode %s, stone_hidden %s, stone while shown %.2f" % [bd.get("mode"), bd.call("stone_hidden"), _stone(tmat) if tmat else -9.0]
	# a headless run uses the dummy renderer, which keeps no shader values: then only the backdrop's own state is checked
	var readable := tmat != null and _stone(tmat) >= 0.0
	var hid := str(bd.get("mode")) == "world" and bool(bd.call("stone_hidden")) and tmat != null and (not readable or is_zero_approx(_stone(tmat)))
	var nt := root.get_node("Notify") as CanvasLayer
	var nt_hidden := not nt.visible
	bd.call("stop")   # what closing the screen runs (stage_backdrop._exit_tree): the stone comes back
	var restored := not bool(bd.call("stone_hidden"))
	screen.call("close")
	await _frames(5)
	var back_ok := (not readable) or is_equal_approx(_stone(tmat), 1.0)
	_check(hid and nt_hidden and back_ok and restored and nt.visible,
		"the clearing's stone disc is hidden while the live world is the stage backdrop, Notify waits, both come back on close",
		"%s, notify hidden %s, after %s%s" % [why, nt_hidden, str(_stone(tmat)) if tmat else "-", "" if readable else " (shader value not readable headless: backdrop state only)"])
	# --- the Loader's autosave skip goes through a real method ---
	saves.call("skip_next_autosave", true)
	var flag_on := bool(saves.get("_skip_region_autosave"))
	saves.call("skip_next_autosave", false)
	_check(flag_on and not bool(saves.get("_skip_region_autosave")) and FileAccess.get_file_as_string("res://scripts/ui/loader.gd").contains("skip_next_autosave")
		and not FileAccess.get_file_as_string("res://scripts/ui/loader.gd").contains("\"_skip_region_autosave\""), "SaveManager.skip_next_autosave() exists and the Loader uses it")
	_finish()


## The terrain shader's clearing_strength as the renderer has it (-1 when it can't be read).
func _stone(mat: Object) -> float:
	var v: Variant = mat.call("get_shader_param", "clearing_strength") if mat.has_method("get_shader_param") else null
	if v == null and mat.get("_shader_params") is Dictionary:
		v = (mat.get("_shader_params") as Dictionary).get("clearing_strength")
	if v == null and mat.has_method("get_material_rid"):
		v = RenderingServer.material_get_param(mat.call("get_material_rid"), "clearing_strength")
	return float(v) if (v is float or v is int) else -1.0


func _finish() -> void:
	print("GEARGRIP failures: %d" % fails)
	print("GEARGRIP RESULT %s" % ("PASS" if fails == 0 else "FAIL"))
	quit(0 if fails == 0 else 1)
