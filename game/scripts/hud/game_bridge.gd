extends Node
## The HUD's game bridge (hud-build, Oct 14, 2026): the only HUD part that knows the real game. Made by
## HudService when the new HUD is switched on (F7) in a game scene. It READS the game (player health, the target,
## the game's own ability bar and cooldowns, XP of the active fighting style, the player's spot for the minimap)
## and writes that into UiState; and it answers UiActions requests the game can do (run a game ability, bind it on
## the game's own bar, open the skill book / skills tab / character screen / map / pause menu).
## While the new HUD is on, the game's old ability bar, target frame and health bar are hidden (not removed);
## switching the new HUD off puts them back exactly as they were. No game file is changed.

## build-1-40 B6 (2026-10-20, PROVISIONAL; canon ch39/ch40), while an adventure profile is active:
##  - the 12+12 action bar: main 1-10 mirror the class bar set (AdventureSkills), main 11-12 (- and =) and the 12
##    secondary slots take the class's other known techniques in catalog order; every class technique is registered in
##    UiContent as a "game" spell, so UiActions sends it here (the combat authority runs it), never to the local demo
##    landing; spells or items without a game runner cannot be put on the bars ("unavailable", no simulated success)
##  - the player frame's power bar is the class resource (Resolve, Focus, Flow, Bloom or Charge), the XP bar is the
##    class level and class XP, a purse line shows the adventure's copper ("1 gold 20 silver") above the bags
##  - the target frame's reaction comes from the selection (hostile / friendly / neutral), the focus frame from the
##    focus, and a frame click selects (player = self, focus = the focus unit)
##  - a gathering cast left in the HUD's cast slot when no gathering runs is cleared (the "Already casting" fix), and
##    a class channel shows in the cast bar
## Outside an adventure everything works as before.
## build-1-40 C3 (2026-10-20, PROVISIONAL; ui-ux skill):
##  - the purse is a small HUD panel ("CopperPurse", HudPanel) that sits just above the bag bar module wherever the
##    layout (or F8 edit mode) puts it, and updates the moment the copper changes
##  - once a second during an adventure, vendor and trainer NPCs get their trade window (VendorPanel.hook_npcs)
##  - conversations: the choice buttons take keyboard and controller focus (Up/Down or the D-pad put focus on a choice,
##    Enter or the pad's A picks it; Space never picks: it is jump), the pad's A continues a line, and the "Menu text
##    size" setting (SettingsRegistry.text_scale) sizes the conversation text; the last input device sets
##    VendorPanel.pad_mode

const VendorPanel := preload("res://scripts/hud/widgets/vendor_panel.gd")   ## build-1-40 C3
const TargetFrame := preload("res://scripts/skills/target_frame.gd")
## build-1-40 B2: objective pins for the minimap come from the campaign's tracked stages (once a second).
const Interaction := preload("res://scripts/campaign/interaction.gd")
const PIN_EVERY_POLLS := 10
## build-1-40 B6
const MAIN_SLOTS := 12
const BAR2_SLOTS := 12
const GAME_MAIN_SLOTS := 10          ## main slots that ARE the game's own bar (keys 1-0, AdventureSkills.BAR_SLOTS)
const CLASS_CATALOG := "res://data/campaign/catalog/class_abilities.json"
## The HUD theme's power styles for each class resource (unit_frame knows mana / energy / rage).
const POWER_STYLE := {"Resolve": "rage", "Focus": "energy", "Flow": "mana", "Bloom": "mana", "Charge": "energy"}
const WHY_TEXT := {"cooldown": "Not ready yet", "locked": "Not learned yet", "no target": "No target",
	"too far": "Out of range", "wrong target": "Wrong target", "resource": "Not enough %s", "busy": "Already channelling",
	"dead": "You are defeated", "unknown": "Not available yet"}
const WHY_RESULT := {"cooldown": "cooldown", "locked": "locked", "no target": "no_target", "too far": "out_of_range",
	"gcd": "gcd", "resource": "no_resource", "busy": "busy", "unknown": "unknown"}

var scene: Node
var player: Node3D
var skills: Node
var combat: Node
var hud: Node
var _hidden: Array = []               ## [node, was_visible, old_process_mode, old_modulate_a]
var _moved: Array = []      ## old HUD labels moved out of the new HUD's way: [label, anchors, position, size, align, alpha]
var _typing_off: bool = false
var _places: Dictionary = {}
var _pin_polls: int = PIN_EVERY_POLLS
var purse: Label = null               ## build-1-40 B6: the copper line above the bags (adventure only)
var purse_box: PanelContainer = null  ## build-1-40 C3: the purse's HUD panel (holds `purse`)
var _class_defs_done: bool = false
var _known_sig: String = "-"          ## the class's known techniques last laid out on the 24 places


func attach(s: Node) -> void:
	scene = s
	hud = s.get_node_or_null(^"Hud")
	UiState.reset()
	UiActions.bridge = self
	register_class_defs()
	_find_player()
	_read_region()
	_connect_c3()
	poll()
	UiState.add_chat("system", "HUD ready. F8 moves frames and saves your layout.")


func detach() -> void:
	_restore_old_hud()
	_disconnect_c3()
	if purse_box != null and is_instance_valid(purse_box):
		purse_box.queue_free()
	elif purse != null and is_instance_valid(purse):
		purse.queue_free()
	purse = null
	purse_box = null
	if _typing_off and player and is_instance_valid(player):
		player.set("controls_enabled", true)
	_typing_off = false
	if UiActions.bridge == self:
		UiActions.bridge = null
	UiState.reset()


func _find_player() -> void:
	var p := get_tree().get_first_node_in_group("player")
	if p == null or not (p is Node3D) or p == player:
		return
	player = p as Node3D
	skills = player.get_node_or_null(^"skills")
	combat = player.get_node_or_null(^"combat")
	if combat and combat.has_signal("health_changed") and not combat.is_connected("health_changed", _on_health):
		combat.connect("health_changed", _on_health)
	if skills and skills.has_signal("target_changed") and not skills.is_connected("target_changed", _on_target):
		skills.connect("target_changed", _on_target)
	if skills and skills.has_signal("focus_changed") and not skills.is_connected("focus_changed", _on_focus):
		skills.connect("focus_changed", _on_focus)
	var ads := _ads()
	if ads and ads.has_signal("bars_changed") and not ads.is_connected("bars_changed", _on_bars):
		ads.connect("bars_changed", _on_bars)
	var ros := get_node_or_null(^"/root/CharacterRoster")
	var nm := "You"
	if ros and ros.has_method("active"):
		var rec: Dictionary = ros.call("active")
		nm = str(rec.get("name", "You"))
	var hp := float(combat.get("hp")) if combat else 100.0
	var mhp := float(combat.get("max_hp")) if combat else 100.0
	UiState.set_unit("player", {"name": nm, "level": _style_level(), "hp": hp, "hp_max": mhp, "power": 0, "power_max": 0,
		"power_kind": "mana", "reaction": "friendly", "rank": "normal", "portrait": "", "dead": hp <= 0.0})
	_poll_class()
	_on_bars("")
	_on_target(_selected())


## build-1-40 B6: the player's selection, or null (also when the selected node was freed since the last frame: a
## freed object is never cast).
func _selected() -> Node:
	if skills == null or not is_instance_valid(skills):
		return null
	var v: Variant = skills.get("target")
	return v as Node if is_instance_valid(v) else null


func _ads() -> Node:
	return get_node_or_null(^"/root/AdventureSkills")


func _style_level() -> int:
	var ads := _ads()
	if ads and _campaign() and ads.has_method("class_level"):   # build-1-40 B6: the overall level is the class level
		return int(ads.call("class_level", _camp_uid()))
	if ads == null or not ads.has_method("style_skill"):
		return 1
	return int(ads.call("level", str(ads.call("style_skill"))))


func _read_region() -> void:
	var rid := str(scene.get_meta(&"region_id")) if scene.has_meta(&"region_id") else "hub"
	var path := "res://data/map/%s_places.json" % rid
	_places = {}
	if FileAccess.file_exists(path):
		var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if parsed is Dictionary:
			_places = parsed
	var origin: Array = _places.get("map_origin_godot", [0.0, 0.0])
	UiState.set_minimap({"image": str(_places.get("map_image", "")), "map_size_m": float(_places.get("map_size_m", 1024.0)),
		"origin": origin, "zone": str(_places.get("subtitle", _places.get("title", rid.capitalize()))).get_slice("  ", 0)})


# --- reading the game ------------------------------------------------------------------------------------------------

func _on_health(hp: float, max_hp: float) -> void:
	UiState.set_health("player", hp, max_hp)


func _on_target(t: Node) -> void:
	if t == null or not is_instance_valid(t):
		UiState.set_unit("target", {})
		UiState.screen_pos.erase("target")
		return
	UiState.set_unit("target", _unit_fields(t))


## build-1-40 B6: a selected or focused node as UiState unit fields; the reaction comes from player_skills' lists.
func _unit_fields(t: Node) -> Dictionary:
	if t == player and UiState.has_unit("player"):
		var me: Dictionary = UiState.unit("player").duplicate()
		me["reaction"] = "friendly"
		return me
	var kind := str(skills.call("target_kind", t)) if skills else "creature"
	var nm := str(t.get("display_name")) if t.get("display_name") != null else ""
	if nm == "":
		nm = TargetFrame._creature_kind(t) if kind == "creature" else {"gather": "Resource", "chest": "Boss chest", "pickup": "Dropped item"}.get(kind, "Something")
	var hp := float(t.get("hp")) if t.get("hp") != null else 0.0
	var mhp := float(t.get("max_hp")) if t.get("max_hp") != null else 0.0
	var reaction := "hostile" if kind == "creature" else "neutral"
	if skills and skills.has_method("reaction_of"):
		reaction = str(skills.call("reaction_of", t))
	return {"name": nm, "level": int(t.get("level")) if t.get("level") != null else 1,
		"hp": hp if mhp > 0.0 else 1.0, "hp_max": mhp if mhp > 0.0 else 1.0, "power": 0, "power_max": 0,
		"reaction": reaction, "rank": "normal", "portrait": "", "dead": mhp > 0.0 and hp <= 0.0}


func _on_focus(f: Node) -> void:
	if f == null or not is_instance_valid(f):
		UiState.set_unit("focus", {})
		return
	UiState.set_unit("focus", _unit_fields(f))


func _on_bars(_uid: String) -> void:
	var ads := _ads()
	if ads == null:
		return
	var list: Array = ads.call("bar_slots", -1)
	for i: int in mini(GAME_MAIN_SLOTS, list.size()):
		var s: Variant = list[i]
		var want := {}
		if s is Dictionary and str((s as Dictionary).get("kind", "")) == "ability":
			want = {"type": "spell", "id": str((s as Dictionary).get("id", ""))}
		if UiState.slot("main", i) != want:
			UiState.set_slot("main", i, want)
	if _campaign():
		_class_extra_slots(list)


## build-1-40 B6: main 11-12 and the 12 secondary slots hold the class's known techniques that are not on keys 1-0, in
## catalog order (24 places in all; a class knows at most 14 today). Empty places stay empty: nothing is invented.
func _class_extra_slots(game_slots: Array) -> void:
	var au := _authority()
	var known: Array[String] = []
	if au:
		known = au.call("known_abilities")
	var on_keys: Array[String] = []
	for s: Variant in game_slots:
		if s is Dictionary:
			on_keys.append(str((s as Dictionary).get("id", "")))
	var rest: Array[String] = []
	for id: String in known:
		if not on_keys.has(id):
			rest.append(id)
	var places: Array = []
	for i: int in range(GAME_MAIN_SLOTS, MAIN_SLOTS):
		places.append(["main", i])
	for i: int in BAR2_SLOTS:
		places.append(["bar2", i])
	for k: int in places.size():
		var want: Dictionary = {"type": "spell", "id": rest[k]} if k < rest.size() else {}
		var bar_id := str((places[k] as Array)[0])
		var i := int((places[k] as Array)[1])
		if UiState.slot(bar_id, i) != want:
			UiState.set_slot(bar_id, i, want)


## The 24 action places as UiState shows them: [{bar, slot, id, type}] for the filled ones (tests, the poll).
func action_places() -> Array:
	var out: Array = []
	for b: Array in [["main", MAIN_SLOTS], ["bar2", BAR2_SLOTS]]:
		for i: int in int(b[1]):
			var p: Dictionary = UiState.slot(str(b[0]), i)
			if not p.is_empty():
				out.append({"bar": str(b[0]), "slot": i, "id": str(p.get("id", "")), "type": str(p.get("type", ""))})
	return out


# --- build-1-40 B6: the adventure's class, resource, XP and copper ------------------------------------------------------

func _campaign() -> bool:
	var camp := get_node_or_null(^"/root/Campaign")
	return camp != null and bool(camp.call("is_active"))


func _authority() -> Node:
	var ads := _ads()
	return ads.call("combat") as Node if ads and ads.has_method("combat") else null


func _camp_uid() -> String:
	var camp := get_node_or_null(^"/root/Campaign")
	var u := str(camp.call("character_uid")) if camp and camp.has_method("character_uid") else ""
	if u == "":
		var ads := _ads()
		u = str(ads.call("active_uid")) if ads else ""
	return u


## Every class technique (the 98 catalog rows) as a UiContent spell with source "game": UiActions then sends a press to
## run_spell here (the combat authority runs it), never to its local demo landing. Same id as the bar, book and runner.
func register_class_defs() -> void:
	if not _campaign():   # only an adventure has class techniques; legacy sessions keep UiContent's own game list
		return
	var content := get_node_or_null(^"/root/UiContent")
	var au := _authority()
	if content == null or au == null:
		return
	if content.has_signal("reloaded") and not content.is_connected("reloaded", _on_content_reloaded):
		content.connect("reloaded", _on_content_reloaded)
	var defs: Dictionary = content.get("defs")
	if not (defs.get("spells") is Dictionary):
		defs["spells"] = {}
	var spells: Dictionary = defs["spells"]
	var classes: Dictionary = au.get("classes")
	var rows: Dictionary = au.get("abilities")
	for id: String in rows.keys():
		var row: Dictionary = rows[id]
		var cinfo: Dictionary = classes.get(str(row.get("class_id", "")), {})
		var cost := float(row.get("cost", 0))
		var mode := str((row.get("targeting", {}) as Dictionary).get("mode", ""))
		var rng := ""
		if mode == "selected_hostile":
			rng = "%d m" % int(float(au.call("range_of", id)))
		elif mode == "friendly":
			rng = "Friendly"
		spells[id] = {"id": id, "name": str(row.get("name", id)), "icon": str(row.get("icon", "")),
			"school": str(cinfo.get("name", "Class")), "cast_time": 0.0, "cooldown": float(row.get("cooldown_s", 0)),
			"gcd": bool(au.call("uses_gcd", id)), "cost": {"resource": str(cinfo.get("resource", "")), "amount": cost} if cost > 0.0 else {},
			"range_text": rng, "tooltip": str(row.get("effect", "")), "values": {}, "source": "game", "file": CLASS_CATALOG,
			"unlock_level": int(row.get("level", 1)), "class_id": str(row.get("class_id", "")), "campaign": true}
	_class_defs_done = not rows.is_empty()


func _on_content_reloaded() -> void:
	register_class_defs()


## The class resource and level on the player frame, the class XP bar, the purse, and the cooldowns, GCD and channel
## of the class techniques on the bars. Cheap: UiState emits only on a change.
func _poll_class() -> void:
	if not _campaign():
		if purse_box != null and is_instance_valid(purse_box):
			purse_box.visible = false
		return
	var au := _authority()
	var ads := _ads()
	if au == null or ads == null:
		_purse()   # build-1-40 C3: the purse shows even before the class authority is up
		return
	if not _class_defs_done:
		register_class_defs()
	var known: Array[String] = au.call("known_abilities")
	var sig := ",".join(PackedStringArray(known))
	if sig != _known_sig:   # a technique learned past the 10 keys (or a class change) re-lays the 24 places
		_known_sig = sig
		_on_bars("")
	var res := str(au.call("resource_name"))
	var cur := float(au.call("resource"))
	var mx := float(au.call("resource_max"))
	var lv := int(ads.call("class_level", _camp_uid()))
	var me: Dictionary = UiState.unit("player")
	if not is_equal_approx(float(me.get("power", -1.0)), cur) or not is_equal_approx(float(me.get("power_max", -1.0)), mx) \
			or str(me.get("power_name", "")) != res or int(me.get("level", 0)) != lv:
		UiState.set_unit("player", {"power": cur, "power_max": mx, "power_kind": str(POWER_STYLE.get(res, "mana")),
			"power_name": res, "level": lv})
	# the class XP bar: this level's share of the cumulative canon curve (full at the build's cap)
	var curve: PackedInt64Array = ads.get("class_curve")
	var have := int(ads.call("class_xp", _camp_uid()))
	var lo := int(curve[lv]) if lv < curve.size() else have
	var hi := int(curve[lv + 1]) if lv + 1 < curve.size() and lv < int(ads.call("class_cap")) else lo
	var span := float(maxi(hi - lo, 1))
	var into := float(have - lo) if hi > lo else span
	if int(UiState.xp.get("level", 0)) != lv or not is_equal_approx(float(UiState.xp.get("cur", -1.0)), into) \
			or not is_equal_approx(float(UiState.xp.get("max", -1.0)), span):
		UiState.set_xp(lv, into, span, 0.0)
	# cooldowns and the GCD of the techniques on the bars
	for p: Variant in action_places():
		var id := str((p as Dictionary)["id"])
		if not bool(ads.call("is_class_ability", id)):
			continue
		var left := float(au.call("cooldown_left", id))
		if left > 0.0 and absf(UiState.cooldown_left(id) - left) > 0.3:
			var total := maxf(float((au.call("ability", id) as Dictionary).get("cooldown_s", left)), left)
			UiState.start_cooldown(id, total, UiState.now() - (total - left))
	var g := float(au.call("gcd_left"))
	if g > 0.0 and absf(UiState.gcd_left() - g) > 0.2:
		UiState.start_gcd(g)
	# a class channel shows in the cast bar (and leaves it when the channel ends)
	var ch := str(au.call("channeling"))
	var cast: Dictionary = UiState.cast_of("player")
	if ch != "" and str(cast.get("spell_id", "")) != ch:
		var row_ch: Dictionary = au.call("channel_info")
		var left_ch := maxf(float(int(row_ch.get("end", 0)) - int(au.call("now_ms"))) / 1000.0, 0.05)
		UiState.start_cast("player", ch, left_ch)
	elif ch == "" and not cast.is_empty() and bool(ads.call("is_class_ability", str(cast.get("spell_id", "")))):
		UiState.end_cast("player", true)
	_purse()


## The adventure's copper above the bags ("Purse: 1 gold 20 silver"); also UiState.unit("player").copper.
## build-1-40 C3: a HudPanel ("CopperPurse") that follows the bag bar module (layout and F8 edit mode).
func _purse() -> void:
	var eco := get_node_or_null(^"/root/Economy")
	if eco == null or not eco.has_method("copper") or not _campaign():
		return
	var c := int(eco.call("copper", _camp_uid()))
	var text := str(eco.call("format_copper", c))
	if int(UiState.unit("player").get("copper", -1)) != c:
		UiState.set_unit("player", {"copper": c, "copper_text": text})
	var root := _hud_root()
	if purse == null or not is_instance_valid(purse) or purse_box == null or not is_instance_valid(purse_box):
		purse = null
		purse_box = null
		if root == null:
			return
		purse_box = PanelContainer.new()
		purse_box.name = "CopperPurse"
		purse_box.theme_type_variation = "HudPanel"
		purse_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		purse_box.tooltip_text = "Your copper (100 copper = 1 silver, 100 silver = 1 gold)"
		purse = Label.new()
		purse.name = "Copper"
		purse.theme_type_variation = "HudNumber"
		purse.mouse_filter = Control.MOUSE_FILTER_IGNORE
		purse.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
		purse_box.add_child(purse)
		root.add_child(purse_box)
	purse_box.visible = true
	purse.text = "Purse: " + text
	_place_purse(root)


## The newest HUD root on screen (null when none).
func _hud_root() -> Control:
	var hs := get_node_or_null(^"/root/HudService")
	var roots: Array = hs.get("roots") if hs else []
	for i: int in range(roots.size() - 1, -1, -1):
		if is_instance_valid(roots[i]) and roots[i] is Control:
			return roots[i] as Control
	return null


## Right-aligned just above the bag bar module (its spot in the layout); the bottom right corner when it has none.
func _place_purse(root: Control) -> void:
	if purse_box == null or root == null:
		return
	purse_box.reset_size()
	var sz := purse_box.get_combined_minimum_size()
	var area := root.size if root.size.x > 0.0 else root.get_viewport_rect().size
	var m: Control = null
	if root.has_method("module"):
		m = root.call("module", "bag_bar") as Control
	var at := Vector2(area.x - sz.x - 24.0, area.y - sz.y - 132.0)
	if m != null and is_instance_valid(m) and m.visible:
		at = Vector2(m.position.x + m.size.x - sz.x, m.position.y - sz.y - 4.0)
	if purse_box.position.distance_to(at) > 0.5:
		purse_box.position = at


## A gathering cast (the homestead's "Chopping ..." / "Mining ..." in the player's cast slot) that no running
## gathering owns any more is cleared, so it can never block the cast slot ("Already casting").
func _clear_stale_gather_cast() -> void:
	var cast: Dictionary = UiState.cast_of("player")
	if cast.is_empty() or not is_inside_tree():
		return
	var content := get_node_or_null(^"/root/UiContent")
	if content and bool(content.call("has_def", "spell", str(cast.get("spell_id", "")))):
		return
	for n: Node in get_tree().get_nodes_in_group(&"use_priority"):
		if n.has_method("cancel_for_combat_or_ui") and n.get("active") != null and str(n.get("active")) != "":
			return
	UiState.end_cast("player", false)


## Called by HudService about 10 times a second.
func poll() -> void:
	_find_player()
	_hide_old_hud()
	if player == null or not is_instance_valid(player):
		return
	if combat:
		UiState.set_health("player", float(combat.get("hp")), float(combat.get("max_hp")))
	var t: Node = _selected()
	if t != null and is_instance_valid(t) and UiState.has_unit("target") and t.get("hp") != null and t.get("max_hp") != null:
		UiState.set_health("target", float(t.get("hp")), maxf(float(t.get("max_hp")), 1.0))
	elif (t == null or not is_instance_valid(t)) and UiState.has_unit("target"):
		_on_target(null)
	# the game's cooldowns, mirrored (only when they differ, so the sweep doesn't restart)
	if skills:
		var cds: Dictionary = skills.get("cooldowns")
		for id: String in cds.keys():
			var left := float(skills.call("ready_in", id))
			if left <= 0.0:
				continue
			var total := float(UiContent.get_def("spell", id).get("cooldown", left))
			if absf(UiState.cooldown_left(id) - left) > 0.3:
				UiState.start_cooldown(id, maxf(total, left), UiState.now() - (maxf(total, left) - left))
	# build-1-40 B6: in an adventure the class resource, level, XP, purse and class cooldowns (else the style's XP)
	_clear_stale_gather_cast()
	_poll_class()
	if t != null and is_instance_valid(t) and UiState.has_unit("target"):
		var re := str(skills.call("reaction_of", t)) if skills and skills.has_method("reaction_of") else ""
		if re != "" and str(UiState.unit("target").get("reaction", "")) != re:
			UiState.set_unit("target", {"reaction": re})
	if skills and skills.has_method("focus_valid") and UiState.has_unit("focus") and not bool(skills.call("focus_valid")):
		_on_focus(null)
	# XP of the active fighting style
	var ads := _ads()
	if ads and not _campaign() and ads.has_method("style_skill") and ads.has_method("xp_for_level"):
		var sk := str(ads.call("style_skill"))
		var lv := int(ads.call("level", sk))
		var have := float(ads.call("xp", sk))
		var lo := float(ads.call("xp_for_level", lv))
		var hi := float(ads.call("xp_for_level", lv + 1))
		if int(UiState.xp.get("level", 0)) != lv or not is_equal_approx(float(UiState.xp.get("cur", -1.0)), have - lo):
			UiState.set_xp(lv, have - lo, maxf(hi - lo, 1.0), 0.0)
	# the minimap: where the player is and which way the camera looks
	var pos := player.global_position
	var cam := get_viewport().get_camera_3d()
	var heading := 0.0
	if cam:
		var f := -cam.global_transform.basis.z
		heading = rad_to_deg(atan2(f.x, -f.z))
	var mm := {"player": [pos.x, pos.z], "heading_deg": heading}
	_pin_polls += 1
	if _pin_polls >= PIN_EVERY_POLLS:
		_pin_polls = 0
		mm["pins"] = pin_feed()
		if _campaign():   # build-1-40 C3: vendor and trainer NPCs open their trade window
			VendorPanel.hook_npcs(get_tree())
	UiState.set_minimap(mm)


## build-1-40 B2: the minimap's objective pins ([{x, z, kind, title}]; empty outside an adventure).
func pin_feed() -> Array:
	var out: Array = []
	for p: Dictionary in Interaction.objective_pins(get_tree()):
		out.append({"x": float(p["x"]), "y": float(p["y"]), "z": float(p["z"]), "kind": str(p["kind"]), "title": str(p["title"]), "quest": str(p["quest"]), "id": str(p["id"])})
	return out


func _process(_delta: float) -> void:
	# the target's spot on screen, every frame, for the nameplate (no signal: the nameplates read it)
	var t: Node = _selected()
	var cam := get_viewport().get_camera_3d()
	if t is Node3D and is_instance_valid(t) and cam:
		var wp := (t as Node3D).global_position + Vector3(0, 2.4, 0)
		if cam.is_position_behind(wp):
			UiState.screen_pos.erase("target")
		else:
			UiState.screen_pos["target"] = cam.unproject_position(wp)
	else:
		UiState.screen_pos.erase("target")


# --- hiding the old HUD bits while the new HUD is on ------------------------------------------------------------------

func _hide_old_hud() -> void:
	if hud == null or not is_instance_valid(hud):
		return
	for nm: String in ["AbilityBar", "TargetFrame"]:
		var n := hud.get_node_or_null(NodePath(nm)) as CanvasItem
		if n == null or _is_hidden(n):
			continue
		_hidden.append([n, n.visible, n.process_mode, n.modulate.a])
		n.process_mode = Node.PROCESS_MODE_DISABLED
		n.visible = false
	# Oct 14 evening: the old HUD's corner key strip and version line sit under the new frames: faded out while on
	for prop: String in ["health_bar", "health_label", "corner", "version_label"]:
		var c := hud.get(prop) as CanvasItem
		if c == null or _is_hidden(c):
			continue
		_hidden.append([c, c.visible, c.process_mode, c.modulate.a])
		c.modulate.a = 0.0


	# the old FPS line (and the lines under it, such as "Bouncing light: baked") sat on top of the new minimap:
	# it moves to a small line at the top centre while the new HUD is on, and goes back when it's off
	var st := hud.get("status") as Label
	if st != null and _moved.is_empty():
		_moved.append([st, st.anchor_left, st.anchor_right, st.position, st.size, st.horizontal_alignment, st.modulate.a])
		st.anchor_left = 0.5
		st.anchor_right = 0.5
		st.position = Vector2(-300, 2)
		st.size = Vector2(600, 40)
		st.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		st.modulate.a = 0.55


func _is_hidden(n: Node) -> bool:
	for h: Variant in _hidden:
		if (h as Array)[0] == n:
			return true
	return false


func _restore_old_hud() -> void:
	for h: Variant in _hidden:
		var a: Array = h
		if not is_instance_valid(a[0]): continue
		var n: CanvasItem = a[0] as CanvasItem
		if n == null or not is_instance_valid(n):
			continue
		n.process_mode = a[2]
		n.visible = bool(a[1])
		n.modulate.a = float(a[3])
	_hidden.clear()
	for m: Variant in _moved:
		var b: Array = m
		if not is_instance_valid(b[0]): continue
		var l: Label = b[0] as Label
		if l == null or not is_instance_valid(l):
			continue
		l.anchor_left = float(b[1])
		l.anchor_right = float(b[2])
		l.position = b[3]
		l.size = b[4]
		l.horizontal_alignment = b[5]
		l.modulate.a = float(b[6])
	_moved.clear()


# --- answering UiActions ---------------------------------------------------------------------------------------------

func run_spell(id: String) -> String:
	if skills == null:
		return "refused"
	var why := str(skills.call("blocked_reason", id))
	if why != "":
		# build-1-40 B6: the combat authority's reasons too (gcd is silent, like WoW); no simulated success ever
		if why != "gcd":
			var txt := str(WHY_TEXT.get(why, why.capitalize()))
			if why == "resource":
				var au := _authority()
				txt = txt % (str(au.call("resource_name")) if au else "power")
			UiState.push_error(txt)
		return str(WHY_RESULT.get(why, "refused"))
	var ok := bool(skills.call("run_ability", id))
	if ok and _campaign():
		_poll_class()   # the cost, cooldown and GCD show at once
	return "ok" if ok else "refused"


## Bar slots 1-10 of the main bar ARE the game's own bar: binds there go to the game. Everything else: "pass".
## build-1-40 B6: in an adventure only game techniques go on any bar (main 11-12 and the secondary bar keep them in
## UiState); a spell or item with no game runner is refused, so the HUD never shows a demo-only success.
func bind(bar_id: String, i: int, payload: Dictionary) -> String:
	if _campaign() and not payload.is_empty() and not _game_payload(payload):
		UiState.push_error("Only class techniques go on the bars in an adventure")
		return "refused"
	if bar_id != "main" or i >= GAME_MAIN_SLOTS:
		return "pass"
	var ads := _ads()
	if ads == null:
		return "pass"
	var set_i := int(ads.call("active_set"))
	if payload.is_empty():
		ads.call("set_slot", set_i, i, null)
		return "ok"
	var def: Dictionary = UiContent.get_def(str(payload.get("type", "")), str(payload.get("id", "")))
	if str(payload.get("type", "")) != "spell" or str(def.get("source", "")) != "game":
		UiState.push_error("Keys 1-0 hold game abilities only (use - or =)")
		return "refused"
	return "ok" if bool(ads.call("set_slot", set_i, i, {"kind": "ability", "id": str(payload["id"])})) else "locked"


func move(from_bar: String, from_i: int, to_bar: String, to_i: int) -> String:
	var a_game := from_bar == "main" and from_i < GAME_MAIN_SLOTS
	var b_game := to_bar == "main" and to_i < GAME_MAIN_SLOTS
	if not a_game and not b_game:
		return "pass"
	if a_game != b_game and _campaign():   # build-1-40 B6: class techniques move between keys 1-0 and the other slots
		return _move_class(from_bar, from_i, to_bar, to_i, a_game)
	if a_game != b_game:
		UiState.push_error("Keys 1-0 hold game abilities only (use - or =)")
		return "refused"
	var ads := _ads()
	var set_i := int(ads.call("active_set"))
	var list: Array = ads.call("bar_slots", -1)
	var sa: Variant = list[from_i] if from_i < list.size() else null
	var sb: Variant = list[to_i] if to_i < list.size() else null
	ads.call("set_slot", set_i, to_i, sa)
	ads.call("set_slot", set_i, from_i, sb)
	return "ok"


## A unit frame was clicked (build-1-40 B6: it selects for real): player = self, focus = the focus unit.
func target(unit_id: String) -> String:
	if skills == null or not is_instance_valid(skills):
		return "ok" if UiState.has_unit(unit_id) else "unknown"
	match unit_id:
		"player":
			skills.call("select_self")
			return "ok"
		"target":
			return "ok" if UiState.has_unit("target") else "unknown"
		"focus":
			if bool(skills.call("focus_valid")):
				skills.call("set_target", skills.get("focus"))
				return "ok"
	return "unknown"


## build-1-40 B6: a payload the game can run: a UiContent spell with source "game" (class techniques, game abilities).
func _game_payload(payload: Dictionary) -> bool:
	if str(payload.get("type", "")) != "spell":
		return false
	var content := get_node_or_null(^"/root/UiContent")
	var def: Dictionary = content.call("get_def", "spell", str(payload.get("id", ""))) if content else {}
	return str(def.get("source", "")) == "game"


## build-1-40 B6: swaps a slot of keys 1-0 (the game's bar set) with a slot of main 11-12 or the secondary bar
## (UiState) in an adventure; both payloads must be game techniques (or empty).
func _move_class(from_bar: String, from_i: int, to_bar: String, to_i: int, from_is_game: bool) -> String:
	var pa: Dictionary = UiState.slot(from_bar, from_i).duplicate()
	var pb: Dictionary = UiState.slot(to_bar, to_i).duplicate()
	if (not pa.is_empty() and not _game_payload(pa)) or (not pb.is_empty() and not _game_payload(pb)):
		UiState.push_error("Only class techniques go on the bars in an adventure")
		return "refused"
	var ads := _ads()
	if ads == null:
		return "refused"
	var game_i := from_i if from_is_game else to_i
	var into_game: Dictionary = pb if from_is_game else pa
	var into_ui: Dictionary = pa if from_is_game else pb
	var game_slot: Variant = null
	if not into_game.is_empty():
		game_slot = {"kind": "ability", "id": str(into_game["id"])}
	var ok := bool(ads.call("set_slot", int(ads.call("active_set")), game_i, game_slot))
	if not ok:
		return "locked"
	if from_is_game:
		UiState.set_slot(to_bar, to_i, into_ui)
	else:
		UiState.set_slot(from_bar, from_i, into_ui)
	return "ok"


func open_window(window: String) -> String:
	match window:
		"spellbook":
			if skills and skills.has_method("open_book"):
				skills.call("open_book", "")
				return "ok"
		"skills":
			if skills and skills.has_method("open_skills_tab"):
				skills.call("open_skills_tab")
				return "ok"
		"character":
			if InputMap.has_action("character_screen"):
				_press_action("character_screen")
				return "ok"
		"menu":
			if hud and hud.has_signal("menu_requested"):
				hud.emit_signal("menu_requested")
				return "ok"
		"map":
			var ev := InputEventKey.new()
			ev.keycode = KEY_M
			ev.physical_keycode = KEY_M
			ev.pressed = true
			Input.parse_input_event(ev)
			var up := ev.duplicate() as InputEventKey
			up.pressed = false
			Input.parse_input_event(up)
			return "ok"
	return "later"


func _press_action(a: String) -> void:
	var ev := InputEventAction.new()
	ev.action = a
	ev.pressed = true
	Input.parse_input_event(ev)
	var up := InputEventAction.new()
	up.action = a
	up.pressed = false
	Input.parse_input_event(up)


## The chat line is being typed in: the character's keys pause (and come back afterwards).
func set_typing(on: bool) -> void:
	if player == null or not is_instance_valid(player):
		return
	if on and bool(player.get("controls_enabled")):
		player.set("controls_enabled", false)
		_typing_off = true
	elif not on and _typing_off:
		player.set("controls_enabled", true)
		_typing_off = false


# --- build-1-40 C3: the purse's live updates, conversation focus and text size, the last input device ------------------

func _connect_c3() -> void:
	var eco := get_node_or_null(^"/root/Economy")
	if eco and eco.has_signal("copper_changed") and not eco.is_connected("copper_changed", _on_copper):
		eco.connect("copper_changed", _on_copper)
	var r := get_node_or_null(^"/root/DialogueRunner")
	if r:
		for sg: String in ["choices_shown", "line_shown"]:
			if r.has_signal(sg) and not r.is_connected(sg, _on_dialogue_step):
				r.connect(sg, _on_dialogue_step)
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg and reg.has_signal("setting_changed") and not reg.is_connected("setting_changed", _on_setting):
		reg.connect("setting_changed", _on_setting)


func _disconnect_c3() -> void:
	var eco := get_node_or_null(^"/root/Economy")
	if eco and eco.is_connected("copper_changed", _on_copper):
		eco.disconnect("copper_changed", _on_copper)
	var r := get_node_or_null(^"/root/DialogueRunner")
	if r:
		for sg: String in ["choices_shown", "line_shown"]:
			if r.has_signal(sg) and r.is_connected(sg, _on_dialogue_step):
				r.disconnect(sg, _on_dialogue_step)
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg and reg.is_connected("setting_changed", _on_setting):
		reg.disconnect("setting_changed", _on_setting)


func _on_copper(_uid: String, _copper: int) -> void:
	_purse()


func _on_setting(id: String, _value: Variant) -> void:
	if id == "text_size":
		style_dialogue()


func _on_dialogue_step(_step: Dictionary) -> void:
	style_dialogue()


## The conversation panel of the dialogue runner (null when it has none yet).
func dialogue_panel() -> Control:
	var r := get_node_or_null(^"/root/DialogueRunner")
	var p: Variant = r.get("panel") if r else null
	return p as Control if p is Control and is_instance_valid(p) else null


## The conversation's choice buttons (in order).
func dialogue_choices() -> Array[Button]:
	var out: Array[Button] = []
	var p := dialogue_panel()
	var box := p.find_child("Choices", true, false) if p else null
	if box == null:
		return out
	for c: Node in box.get_children():
		if c is Button and not c.is_queued_for_deletion():
			out.append(c as Button)
	return out


## The "Menu text size" setting on the conversation text, and focusable choice buttons (wrapping Up/Down). With a pad
## in use the first choice takes focus at once.
func style_dialogue() -> void:
	var p := dialogue_panel()
	if p == null:
		return
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	var s := float(reg.call("text_scale")) if reg and reg.has_method("text_scale") else 1.0
	var base := int(p.get("text_size")) if p.get("text_size") != null else 18
	for pair: Array in [["Speaker", 2], ["Role", -4], ["Line", 0], ["Keys", -5]]:
		var c := p.find_child(str(pair[0]), true, false) as Control
		if c != null:
			c.add_theme_font_size_override(&"font_size", roundi(float(base + int(pair[1])) * s))
	var list := dialogue_choices()
	for i: int in list.size():
		var b := list[i]
		b.add_theme_font_size_override(&"font_size", roundi(float(base - 1) * s))
		b.focus_mode = Control.FOCUS_ALL
		b.focus_neighbor_top = b.get_path_to(list[i - 1] if i > 0 else list[-1])
		b.focus_neighbor_bottom = b.get_path_to(list[i + 1] if i + 1 < list.size() else list[0])
	if VendorPanel.pad_mode and not list.is_empty() and p.is_visible_in_tree():
		list[0].grab_focus()


func _input(e: InputEvent) -> void:
	if e is InputEventJoypadButton or (e is InputEventJoypadMotion and absf((e as InputEventJoypadMotion).axis_value) > 0.5):
		VendorPanel.pad_mode = true
	elif e is InputEventKey or e is InputEventMouseButton:
		VendorPanel.pad_mode = false
	var p := dialogue_panel()
	if p == null or not p.is_visible_in_tree():
		return
	var list := dialogue_choices()
	var f := get_viewport().gui_get_focus_owner()
	var on_choice := f is Button and list.has(f as Button)
	var k := e as InputEventKey
	if k != null and k.pressed and not k.echo and k.keycode == KEY_SPACE and on_choice:
		f.release_focus()   # Space is jump: it never picks a choice
		return
	var nav := e is InputEventKey or e is InputEventJoypadButton or e is InputEventJoypadMotion
	if nav and not list.is_empty() and not on_choice and (e.is_action_pressed(&"ui_down") or e.is_action_pressed(&"ui_up")):
		(list[0] if e.is_action_pressed(&"ui_down") else list[-1]).grab_focus()
		get_viewport().set_input_as_handled()
		return
	if list.is_empty() and e is InputEventJoypadButton and e.is_action_pressed(&"ui_accept"):
		var r := get_node_or_null(^"/root/DialogueRunner")
		if r and bool(r.call("is_open")):
			r.call("advance")   # the pad's A continues a line (the keyboard uses E)
			get_viewport().set_input_as_handled()
