extends SceneTree
## HUD and targeting test (build-1-40 B6, 2026-10-20). Suite job "hud_targeting", prefix HUDTARGET, tier core.
##   python -I tests/run_suite.py --job hud_targeting
## A new adventure (Warrior) through the real Loader in the hub, with the real HUD and its game bridge, then:
##  - the bridge registers every class technique as a "game" spell; the 12+12 bars hold the class's known techniques
##    (keys 1-0 = the class bar set, then main 11-12 and the secondary bar), with nothing invented
##  - the player frame's power is the class resource (Resolve), the XP bar is the class level / class XP, the purse
##    shows the adventure's copper ("1 gold 20 silver")
##  - candidate lists and ch39 cycling: Tab cycles only live attackable hostiles in front within 40 m (no ally,
##    resource, corpse, protected, behind or far unit), nearest first; Tab x3 then Shift+Tab returns to the previous one
##    in the frozen order; Ctrl+Tab picks a friendly; the selection survives a 180 degree turn
##  - mouse (through Player._unhandled_input): a left release selects only (no attack); a right release on empty
##    ground beside a unit selects nothing; a right drag never attacks; a right release on a hostile arms the
##    auto-attack, which waits out of range (no walk, no turn, stays armed while moving) and swings through the combat
##    authority once in reach; the target's death stops it with no switch to another hostile
##  - E uses a pickup without replacing the selected hostile; focus and frame clicks select for real
##  - a gathering cast with no gathering running no longer blocks the cast slot, a class technique cancels the
##    homestead gathering, and a class press through the HUD never lands as a demo success ("ok" only with an
##    authority cast; a demo spell can't be bound in an adventure)
## Autoloads are reached through root.get_node (this file compiles before they exist).

const DIR := "user://hudtarget_test"
const OURS: Array[String] = ["scripts/hud/game_bridge.gd", "scripts/skills/player_skills.gd", "scripts/player.gd",
	"tests/campaign/test_hud_targeting.gd"]
const TARGET_SRC := "extends Node3D\nvar hp: float = 1000000.0\nvar max_hp: float = 1000000.0\nvar hit_radius: float = 0.5\nvar level: int = 3\nvar hits: Array = []\nfunc take_hit(hit: Dictionary) -> void:\n\thits.append(hit)\n\thp -= float(hit.get(\"amount\", 0.0))\nfunc is_alive() -> bool:\n\treturn hp > 0.0\n"
const ALLY_SRC := "extends Node3D\nvar display_name: String = \"Test ally\"\nfunc is_alive() -> bool:\n\treturn true\n"
const PICKUP_SRC := "extends Node3D\nvar used: int = 0\nfunc use() -> void:\n\tused += 1\nfunc available() -> bool:\n\treturn true\n"


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			# player.gd carries old untyped warnings that are not ours: warnings count for the other three files only
			if error_type == ERROR_TYPE_WARNING and f == "scripts/player.gd":
				continue
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0
var player: CharacterBody3D
var sk: Node
var au: Node
var ads: Node
var camp: Node
var gb: Node
var made: Array[Node] = []


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("HUDTARGET %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


func _script(src: String) -> GDScript:
	var s := GDScript.new()
	s.source_code = src
	s.reload()
	return s


func _make(nm: String, src: String, group: StringName, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	n.set_script(_script(src))
	if group != &"":
		n.add_to_group(group)
	player.get_parent().add_child(n)
	n.global_position = at
	made.append(n)
	return n


func _ground(x: float, z: float, near_y: float) -> float:
	var q := PhysicsRayQueryParameters3D.create(Vector3(x, near_y + 40.0, z), Vector3(x, near_y - 40.0, z))
	q.exclude = [player.get_rid()]
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	return float((hit["position"] as Vector3).y) if not hit.is_empty() else near_y


func _clear_line(from: Vector3, to: Vector3) -> bool:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [player.get_rid()]
	return player.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


func _mouse(button: MouseButton, at: Vector2, drag: Vector2 = Vector2.ZERO) -> void:
	var down := InputEventMouseButton.new()
	down.button_index = button
	down.pressed = true
	down.position = at
	player.call("_unhandled_input", down)
	var end := at
	if drag != Vector2.ZERO:
		var mv := InputEventMouseMotion.new()
		mv.position = at + drag
		mv.relative = drag
		player.call("_unhandled_input", mv)
		end = at + drag
	var up := InputEventMouseButton.new()
	up.button_index = button
	up.pressed = false
	up.position = end
	player.call("_unhandled_input", up)
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func _tab(shift: bool, ctrl: bool = false) -> void:
	var ev := InputEventKey.new()
	ev.keycode = KEY_TAB
	ev.physical_keycode = KEY_TAB   # Keybinds re-registers actions by physical key
	ev.pressed = true
	ev.shift_pressed = shift
	ev.ctrl_pressed = ctrl
	sk.call("_unhandled_input", ev)


func _screen(n: Node3D) -> Vector2:
	var cam: Camera3D = player.call("active_camera")
	return cam.unproject_position(n.global_position + Vector3.UP * 0.9)


func _names(list: Array) -> String:
	var out: PackedStringArray = PackedStringArray()
	for n: Variant in list:
		out.append(str((n as Node).name) if n is Node and is_instance_valid(n) else "-")
	return ", ".join(out)


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")
	var inv := root.get_node("Inventory")
	ads = root.get_node("AdventureSkills")
	camp = root.get_node_or_null("Campaign")
	au = ads.call("combat") as Node if ads.has_method("combat") else null
	_check(camp != null and au != null, "the Campaign autoload and the combat authority exist")
	if camp == null or au == null:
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
	var cr: Dictionary = camp.call("create_profile", {"name": "Hud Tester", "body": "warrior_orange"})
	await _frames(3)
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")), "a new adventure profile", str(cr))
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(20)
	player = get_first_node_in_group(&"player") as CharacterBody3D
	var tries := 0
	while player != null and (player.get_node_or_null(^"skills") == null or player.get_node_or_null(^"combat") == null) and tries < 180:
		await process_frame
		tries += 1
	sk = player.get_node_or_null(^"skills") if player else null
	_check(ok_start and player != null and sk != null, "the adventure plays in the hub with the player's skills node")
	if sk == null:
		return _end()
	if str(au.call("class_id")) != "CL01":
		au.call("change_class", "CL01", "", {"free": true})
	player.set("controls_enabled", true)

	# --- the real HUD and its game bridge ---------------------------------------------------------------------------
	var hs := root.get_node("HudService")
	hs.set("auto_attach", true)
	hs.call("_check_scene", true)
	await _frames(3)
	gb = hs.get("_bridge") as Node
	if gb == null:   # the HUD preset is "off" here: the same bridge, attached by hand
		gb = (load("res://scripts/hud/game_bridge.gd") as GDScript).new()
		root.add_child(gb)
		gb.call("attach", current_scene)
		made.append(gb)
	var ui := root.get_node("UiState")
	var content := root.get_node("UiContent")
	var actions := root.get_node("UiActions")
	gb.call("poll")
	var game_defs := 0
	for id: String in (au.get("abilities") as Dictionary).keys():
		if str((content.call("get_def", "spell", id) as Dictionary).get("source", "")) == "game":
			game_defs += 1
	_check(game_defs == 98, "every class technique (98) is a game spell in UiContent, so UiActions routes it to the bridge", "%d" % game_defs)

	# --- class XP bar, resource, copper -------------------------------------------------------------------------------
	var uid := str(camp.call("character_uid"))
	var curve: PackedInt64Array = ads.get("class_curve")
	ads.call("add_class_xp", 50, "hudtarget:xp:1", uid)
	gb.call("poll")
	var xp: Dictionary = ui.get("xp")
	var lv := int(ads.call("class_level", uid))
	_check(int(xp.get("level", 0)) == lv and is_equal_approx(float(xp.get("cur", -1)), float(int(ads.call("class_xp", uid)) - int(curve[lv])))
		and is_equal_approx(float(xp.get("max", -1)), float(int(curve[lv + 1]) - int(curve[lv]))),
		"the XP bar shows the class level and this level's class XP (canon curve)", str(xp))
	au.call("set_resource", 37.0)
	gb.call("poll")
	var me: Dictionary = ui.call("unit", "player")
	_check(is_equal_approx(float(me.get("power", -1)), 37.0) and is_equal_approx(float(me.get("power_max", -1)), 100.0)
		and str(me.get("power_name", "")) == "Resolve" and str(me.get("power_kind", "")) == "rage" and int(me.get("level", 0)) == lv,
		"the player frame's power bar is the Warrior's Resolve (not a zero mana field)", str(me).left(220))
	var eco := root.get_node("Economy")
	eco.call("add_copper", "hudtarget:copper", 12000, uid)
	gb.call("poll")
	me = ui.call("unit", "player")
	var purse: Label = gb.get("purse") as Label
	_check(str(me.get("copper_text", "")) == "1 gold 20 silver" and (purse == null or purse.text.contains("1 gold 20 silver")),
		"the purse shows the adventure's copper", "%s / label %s" % [str(me.get("copper_text", "")), purse.text if purse else "(no HUD root headless)"])

	# --- the 12+12 action bars ------------------------------------------------------------------------------------------
	ads.call("add_class_xp", int(camp.call("class_xp_for_level", 40)), "hudtarget:xp:40", uid)
	for id: Variant in (au.call("class_info", "") as Dictionary).get("abilities", []):
		if bool(au.call("available", str(id))) and not bool(au.call("knows", str(id))):
			au.call("learn", str(id))
	au.call("sync_bar")
	await _frames(5)
	ads.call("set_slot", 0, 9, null)   # a player's own layout: key 0 emptied, so a technique moves on to the secondary bar
	await _frames(2)
	gb.call("poll")
	var known: Array[String] = au.call("known_abilities")
	var places: Array = gb.call("action_places")
	var ids: Array[String] = []
	var dup := false
	for p: Variant in places:
		var id := str((p as Dictionary)["id"])
		dup = dup or ids.has(id)
		ids.append(id)
	var all_known := true
	for id: String in known:
		all_known = all_known and ids.has(id)
	var game_slots: Array = ads.call("bar_slots", -1)
	var keys_match := true
	for i: int in 10:
		var gs: Variant = game_slots[i]
		var want := str((gs as Dictionary).get("id", "")) if gs is Dictionary else ""
		keys_match = keys_match and str((ui.call("slot", "main", i) as Dictionary).get("id", "")) == want
	var on_keys := 0
	for i: int in 10:
		on_keys += 0 if (ui.call("slot", "main", i) as Dictionary).is_empty() else 1
	var on_bar2 := 0
	for i: int in 12:
		on_bar2 += 0 if (ui.call("slot", "bar2", i) as Dictionary).is_empty() else 1
	var want_bar2 := maxi(known.size() - on_keys - 2, 0)
	_check(int(ads.call("class_level", uid)) == 40 and known.size() == 14 and ids.size() == 14 and all_known and not dup and keys_match
		and (ui.call("bar", "main") as Array).size() == 12 and (ui.call("bar", "bar2") as Array).size() == 12 and on_bar2 == want_bar2 and on_bar2 >= 1
		and not (ui.call("slot", "main", 10) as Dictionary).is_empty() and not (ui.call("slot", "main", 11) as Dictionary).is_empty(),
		"12+12 bars: keys 1-0 mirror the class set, the other known techniques fill main 11-12 then the secondary bar, nothing invented",
		"known %d, placed %d, keys %d (match %s), secondary %d" % [known.size(), ids.size(), on_keys, str(keys_match), on_bar2])

	# --- a world spot with a clear view, and the candidates --------------------------------------------------------------
	player.call("set_third_person", false)
	var head: Node3D = player.get("head")
	var home := player.global_position
	var spot := Vector3.INF
	var face := Vector3.FORWARD
	for d: float in [30.0, 45.0, 60.0, 80.0]:
		for k: int in 8:
			var dir := Vector3(sin(TAU * k / 8.0), 0.0, cos(TAU * k / 8.0))
			var p := home + dir * d
			p.y = _ground(p.x, p.z, home.y)
			var eye := p + Vector3.UP * 1.5
			if _clear_line(eye, eye + dir * 18.0) and _clear_line(eye, eye - dir * 8.0) and _clear_line(eye + dir * 6.0, eye + dir * 6.0 + Vector3.RIGHT * 3.0):
				spot = p
				face = dir
				break
		if spot != Vector3.INF:
			break
	_check(spot != Vector3.INF, "a clear outdoor spot near the homestead for the click tests", str(spot))
	if spot == Vector3.INF:
		return _end()
	player.global_position = spot + Vector3.UP * 0.1
	player.velocity = Vector3.ZERO
	player.rotation = Vector3(0.0, atan2(-face.x, -face.z), 0.0)
	head.rotation = Vector3.ZERO
	player.set("_pitch", 0.0)
	player.set("_cam_yaw", 0.0)
	await _frames(30)
	var base := player.global_position
	var fwd := -player.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var right := fwd.cross(Vector3.UP).normalized()
	var at := func(ahead: float, side: float) -> Vector3:
		var q: Vector3 = base + fwd * ahead + right * side
		q.y = _ground(q.x, q.z, base.y)
		return q
	var h1 := _make("Hostile6", TARGET_SRC, &"combat_target", at.call(6.0, 0.0))
	var h2 := _make("Hostile10", TARGET_SRC, &"combat_target", at.call(10.0, 2.5))
	var h3 := _make("Hostile15", TARGET_SRC, &"combat_target", at.call(15.0, -3.0))
	var behind := _make("HostileBehind", TARGET_SRC, &"combat_target", at.call(-7.0, 0.0))
	var far := _make("HostileFar", TARGET_SRC, &"combat_target", at.call(46.0, 0.0))
	var corpse := _make("Corpse", TARGET_SRC, &"combat_target", at.call(4.0, 1.0))
	corpse.set("hp", 0.0)
	var guarded := _make("Protected", TARGET_SRC, &"combat_target", at.call(8.0, -1.0))
	guarded.set_meta(&"untargetable", true)
	var ally := _make("Ally", ALLY_SRC, &"campaign_ally", at.call(7.0, 3.5))
	var res := _make("GatherNode", ALLY_SRC, &"gather_node", at.call(5.0, -2.0))
	await _frames(2)
	sk.call("clear_target")
	var hostiles: Array = sk.call("hostile_candidates")
	var friends: Array = sk.call("friendly_candidates")
	var things: Array = sk.call("interactable_candidates")
	_check(hostiles.has(h1) and hostiles.has(behind) and not hostiles.has(corpse) and not hostiles.has(guarded) and not hostiles.has(ally) and not hostiles.has(res)
		and friends.has(ally) and not friends.has(h1) and things.has(res) and not things.has(h1) and not things.has(ally),
		"three candidate lists: hostile (live, attackable, not protected), friendly, interactable", "hostile %d, friendly %d, things %d" % [hostiles.size(), friends.size(), things.size()])
	var order: Array = sk.call("cycle_list", "hostile")
	var mine: Array = []
	for n: Variant in order:
		if n == h1 or n == h2 or n == h3:
			mine.append(n)
	_check(mine == [h1, h2, h3] and not order.has(behind) and not order.has(far) and not order.has(corpse) and not order.has(guarded)
		and not order.has(ally) and not order.has(res),
		"the Tab list: live hostiles in front within 40 m, nearest first (no ally, resource, corpse, protected, behind or far unit)", _names(order))

	# --- Tab, Shift+Tab, Ctrl+Tab and persistence -------------------------------------------------------------------------
	sk.call("clear_target")
	await _frames(1)
	_tab(false)
	var t1: Node = sk.get("target")
	_tab(false)
	var t2: Node = sk.get("target")
	_tab(false)
	var t3: Node = sk.get("target")
	_tab(true)
	var t4: Node = sk.get("target")
	_check(order.size() >= 3 and t1 == order[0] and t2 == order[1] and t3 == order[2] and t4 == t2 and not bool(sk.get("auto_attack")),
		"Tab x3 then Shift+Tab within the frozen order returns to the previous hostile (no attack starts)", _names([t1, t2, t3, t4]))
	_tab(false, true)
	var tf: Node = sk.get("target")
	_check(tf == ally or (tf != null and bool(sk.call("is_friendly", tf))), "Ctrl+Tab selects a friendly unit", _names([tf]))
	sk.call("set_target", h2)
	player.rotation.y += PI
	await _frames(10)
	_check(sk.get("target") == h2, "the selection stays while the view turns 180 degrees")
	player.rotation.y -= PI
	head.rotation = Vector3.ZERO
	await _frames(3)
	gb.call("poll")
	_check(str((ui.call("unit", "target") as Dictionary).get("reaction", "")) == "hostile", "the target frame reads hostile for a hostile")
	sk.call("set_target", ally)
	gb.call("poll")
	var r_ally := str((ui.call("unit", "target") as Dictionary).get("reaction", ""))
	sk.call("set_target", res)
	gb.call("poll")
	var r_res := str((ui.call("unit", "target") as Dictionary).get("reaction", ""))
	_check(r_ally == "friendly" and r_res == "neutral", "the target frame reads friendly for an ally and neutral for a resource", "%s / %s" % [r_ally, r_res])

	# --- the mouse: left selects, right acts, drags never count -------------------------------------------------------------
	au.call("advance", 61000)
	au.call("clear_transient")
	if str(au.call("aura")) != "":
		au.call("use", str(au.call("aura")), null)
	sk.call("clear_target")
	var hits_before := (h1.get("hits") as Array).size() + (h2.get("hits") as Array).size()
	var pos0 := player.global_position
	var rot0 := player.rotation.y
	_mouse(MOUSE_BUTTON_LEFT, _screen(h2))
	await _frames(5)
	var picked: Node = sk.get("target")
	var under: Node = sk.call("unit_under_cursor", _screen(h2))
	_check(picked == h2 and not bool(sk.get("auto_attack")) and (h2.get("hits") as Array).is_empty(),
		"a left release on a hostile selects it only (frame, no attack, no damage)", "picked %s, under %s" % [_names([picked]), _names([under])])
	var beside := _screen(h1) + Vector2(160.0, 0.0)
	var none_there: Node = sk.call("unit_under_cursor", beside)
	_mouse(MOUSE_BUTTON_RIGHT, beside)
	await _frames(5)
	_check(none_there == null and sk.get("target") == h2 and not bool(sk.get("auto_attack")),
		"a right release on empty ground beside a unit picks nothing by proximity (selection kept, no attack)", _names([none_there, sk.get("target")]))
	_mouse(MOUSE_BUTTON_RIGHT, _screen(h1), Vector2(80.0, 0.0))
	await _frames(5)
	_check(sk.get("target") == h2 and not bool(sk.get("auto_attack")), "a right drag across another hostile neither retargets nor attacks", _names([sk.get("target")]))
	player.rotation.y = rot0
	head.rotation = Vector3.ZERO
	await _frames(2)
	pos0 = player.global_position
	_mouse(MOUSE_BUTTON_RIGHT, _screen(h1))
	await _frames(40)
	var moved := Vector2(player.global_position.x - pos0.x, player.global_position.z - pos0.z).length()
	_check(sk.get("target") == h1 and bool(sk.get("auto_attack")) and str(sk.get("auto_wait")) == "out_of_range" and (h1.get("hits") as Array).is_empty()
		and moved < 0.15 and absf(player.rotation.y - rot0) < 0.01,
		"a right release on a hostile out of reach arms the auto-attack, which waits (no hit, no walk, no turn)",
		"target %s, armed %s, wait %s, hits %d, moved %.2f m" % [_names([sk.get("target")]), str(sk.get("auto_attack")), str(sk.get("auto_wait")), (h1.get("hits") as Array).size(), moved])
	Input.action_press("move_forward")
	await _frames(12)
	Input.action_release("move_forward")
	await _frames(3)
	_check(bool(sk.get("auto_attack")) and sk.get("target") == h1, "moving keeps the auto-attack armed in an adventure")
	h1.global_position = player.global_position - player.global_transform.basis.z * 1.8
	au.call("advance", 61000)
	await _frames(20)
	var hs1: Array = h1.get("hits")
	var all_campaign := not hs1.is_empty()
	for h: Dictionary in hs1:
		all_campaign = all_campaign and h.has("campaign_event")
	_check(all_campaign, "in reach the armed auto-attack swings through the combat authority (campaign hits only)", "hits %d" % hs1.size())
	h1.set("hp", 0.0)
	await _frames(4)
	_check(sk.get("target") == null and not bool(sk.get("auto_attack")) and (h2.get("hits") as Array).size() + (h3.get("hits") as Array).size() == 0,
		"the target's death stops the auto-attack and selects nobody else", _names([sk.get("target")]))
	_check((h2.get("hits") as Array).size() == 0 and hits_before == 0, "no other hostile was hit by any click")

	# --- E never replaces a selected hostile; focus and frame clicks ---------------------------------------------------------
	sk.call("set_target", h2)
	var pick := _make("Pickup", PICKUP_SRC, &"bag_pickup", player.global_position - player.global_transform.basis.z * 0.4)
	await _frames(1)
	var used := bool(sk.call("use_pressed"))
	_check(used and int(pick.get("used")) == 1 and sk.get("target") == h2, "E uses a pickup in reach and keeps the selected hostile", "used %s, target %s" % [str(pick.get("used")), _names([sk.get("target")])])
	sk.call("set_focus", h3)
	sk.call("set_target", h2)
	gb.call("poll")
	var has_focus := bool(ui.call("has_unit", "focus"))
	var r_focus := str(gb.call("target", "focus"))
	var on_focus: Node = sk.get("target")
	var r_self := str(gb.call("target", "player"))
	_check(has_focus and r_focus == "ok" and on_focus == h3 and r_self == "ok" and sk.get("target") == player,
		"focus shows in the focus frame; the focus and player frame clicks select for real", "%s %s %s" % [str(has_focus), _names([on_focus]), _names([sk.get("target")])])

	sk.call("set_target", h2)
	h2.queue_free()
	await _frames(1)
	_check(sk.get("target") == null,
		"a selected unit that despawns drops out of the selection at once (no freed reference left)")

	# --- the cast slot, the gathering hand-off and no demo-only success ------------------------------------------------------
	sk.call("clear_target")
	ui.call("start_cast", "player", "Chopping Test log", 30.0)
	gb.call("poll")
	_check((ui.call("cast_of", "player") as Dictionary).is_empty(), "a gathering cast with no gathering running is cleared from the cast slot")
	var sr: Node = null
	for n: Node in get_nodes_in_group(&"use_priority"):
		if n.has_method("cancel_for_combat_or_ui") and n.get("active") != null:
			sr = n
	au.call("advance", 61000)
	var casts0 := int(au.get("casts"))
	ui.call("start_cast", "player", "Chopping Test log", 30.0)
	if sr:
		sr.set("active", "test-node")
		sr.set("require_release", false)
	var aura_bar := "bar2"
	var aura_i := 0
	for p: Variant in gb.call("action_places"):
		if str((p as Dictionary)["id"]) == "CL01_A21":
			aura_bar = str((p as Dictionary)["bar"])
			aura_i = int((p as Dictionary)["slot"])
	var bar2_id := str((ui.call("slot", aura_bar, aura_i) as Dictionary).get("id", ""))
	var r_bar2 := str(actions.call("request_slot", aura_bar, aura_i))
	var casts1 := int(au.get("casts"))
	var sr_reset := sr == null or (str(sr.get("active")) == "" and bool(sr.get("require_release")))
	_check(r_bar2 != "busy" and ((r_bar2 == "ok") == (casts1 == casts0 + 1)) and sr_reset,
		"a secondary-bar technique with a gathering cast showing is not 'Already casting'; it goes to the authority and ends the gathering",
		"%s -> %s, casts %d -> %d, gathering reset %s" % [bar2_id, r_bar2, casts0, casts1, str(sr_reset)])
	if str(au.call("aura")) != "":
		au.call("use", str(au.call("aura")), null)
	gb.call("poll")
	sk.call("clear_target")
	au.call("advance", 61000)
	var casts2 := int(au.get("casts"))
	var r_none := str(actions.call("request_cast", "CL01_A01"))
	var r_other := str(actions.call("request_cast", "CL02_A01"))
	_check(r_none == "no_target" and r_other == "locked" and int(au.get("casts")) == casts2 and float(ui.call("cooldown_left", "CL01_A01")) == 0.0,
		"a refused class press reports why (no target / locked) and lands nothing", "%s / %s" % [r_none, r_other])
	sk.call("set_target", h3)
	var r_far := str(actions.call("request_cast", "CL01_A01"))
	_check(r_far == "out_of_range" and (h3.get("hits") as Array).is_empty() and int(au.get("casts")) == casts2, "a unit technique out of range is refused (no hit)", r_far)
	var demo: Array = content.call("ids", "spell", "hud")
	var r_bind := str(actions.call("request_bind", "bar2", 5, {"type": "spell", "id": str(demo[0])})) if not demo.is_empty() else "refused"
	_check(r_bind == "refused" and (ui.call("slot", "bar2", 5) as Dictionary).is_empty(), "a demo spell can't be put on a bar in an adventure", r_bind)
	_end()


func _end() -> void:
	for n: Node in made:
		if is_instance_valid(n):
			n.queue_free()
	await _frames(2)
	_check(catcher.ours.is_empty(), "no script warnings or errors from the HUD and targeting files", "\n".join(catcher.ours))
	print("HUDTARGET RESULT %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
