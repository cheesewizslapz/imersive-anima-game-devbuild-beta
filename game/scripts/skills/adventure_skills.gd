extends Node
## Adventure skills (skills helper, Oct 12, 2026). Autoload "AdventureSkills": RuneScape-style skills you level by
## doing (woodcutting, fishing, mining, foraging; attack, strength, defence, magic, ranged), for testing mechanics.
## These are NOT Tyler's System skills (the skills branch and main skill card); nothing here reads or writes those.
## Owns: the data (data/skills, data/abilities, data/projectiles), the XP curve, each character's XP, combat style,
## ability bar sets and seen unlocks. Per character means per roster uid (CharacterRoster): the record lives in the
## roster entry's "adventure" field (saved with the roster) and every save carries an "adventure" section (SaveManager).
## XP is stored as real XP; the test speed (Settings > Gameplay, default x10) multiplies XP when it is earned.
## Level-ups post a banner (Notify), a light burst around the character (scripts/skills/level_up_fx.gd) and, at an
## ability's unlock level, a "New ability" toast that opens the skill book on it.
## Also hooks the world: a GatherNodes node is added to any scene with hub flora (scripts/skills/gather_nodes.gd), and
## the player gets the targeting, gathering and ability runner nodes (scripts/skills/player_skills.gd).

signal xp_gained(skill: String, amount: float, uid: String)
signal level_up(skill: String, level: int, uid: String)
signal ability_unlocked(id: String, uid: String)
signal bars_changed(uid: String)
signal style_changed(style: String)
signal data_changed(uid: String)
signal class_xp_gained(amount: int, receipt_key: String, uid: String)   ## build-1-40 A2: the canon class track
signal class_level_up(level: int, uid: String)
## build-1-40 B5: the class techniques of an adventure run in scripts/campaign/combat_authority.gd (our child
## "CombatAuthority", reached through combat()). In an adventure the legacy abilities are locked (is_unlocked false),
## the legacy body kit is never applied, the legacy skill multipliers are 1.0, bar set 1 holds the class techniques
## (campaign_bar_sync) and class levels stop at the build's campaign_level_cap (40).

const SKILLS := "res://data/skills/adventure_skills.json"
## build-1-40 A2: canon class XP track (xp_curves.json, track "class"): one class level = the overall level.
const CLASS_CURVE := "res://data/campaign/class_curve.json"
const NODES := "res://data/skills/nodes.json"
const TOOLS := "res://data/skills/tools.json"
const EFFECTS := "res://data/skills/combat_effects.json"
const ABILITIES := "res://data/abilities/abilities.json"
const PROJECTILES := "res://data/projectiles/projectiles.json"
const RECORD_VERSION := 1
const BAR_SLOTS := 10
const BAR_SETS := 3
const COMBAT_AUTHORITY := "res://scripts/campaign/combat_authority.gd"   ## build-1-40 B5
const SET_NAME_MAX := 16

var data: Dictionary = {}
var nodes_data: Dictionary = {}
var tools_data: Dictionary = {}
var effects: Dictionary = {}
var abilities_data: Dictionary = {}
var projectiles: Dictionary = {}
var skill_ids: Array[String] = []
var xp_table: PackedInt64Array = PackedInt64Array()   ## xp_table[L] = XP needed for level L (index 0 unused)
var level_ups_fired: int = 0                         ## tests: one per level gained
var last_unlock: String = ""                         ## the newest unlocked ability (the skill book opens on it)
## Records of characters the roster does not hold (tests, or no roster): uid -> record.
var _loose: Dictionary = {}
var _abilities: Dictionary = {}
## build-1-40 A2: class_curve[L] = cumulative class XP needed for level L (index 0 unused); empty without the file.
var class_curve: PackedInt64Array = PackedInt64Array()
## build-1-40 B5: the highest class level of this build (class_curve.json "campaign_level_cap"; 0 = the curve's top).
var campaign_level_cap: int = 0
var combat_authority: Node = null
var _class_defs: Dictionary = {}   ## B5: class technique id -> its projection as an ability def (ability())


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	data = _json(SKILLS)
	nodes_data = _json(NODES)
	tools_data = _json(TOOLS)
	effects = _json(EFFECTS)
	abilities_data = _json(ABILITIES)
	projectiles = _json(PROJECTILES)
	for s: Dictionary in data.get("skills", []):
		skill_ids.append(str(s["id"]))
	for a: Dictionary in abilities_data.get("abilities", []):
		_abilities[str(a["id"])] = a
	build_table(int(data.get("max_level", 99)))
	_load_class_curve()
	combat_authority = (load(COMBAT_AUTHORITY) as GDScript).new()   # build-1-40 B5
	combat_authority.name = "CombatAuthority"
	add_child(combat_authority)
	get_tree().node_added.connect(_on_node_added)


## build-1-40 B5: the class combat authority (scripts/campaign/combat_authority.gd).
func combat() -> Node:
	return combat_authority


static func _json(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


# --- the XP curve ---------------------------------------------------------------------------------------------------

## RuneScape's table: XP(L) = floor(1/4 * sum_{l=1}^{L-1} floor(l + 300 * 2^(l/7))).
static func xp_for_level_formula(lv: int) -> int:
	var total := 0
	for l: int in range(1, lv):
		total += int(floor(float(l) + 300.0 * pow(2.0, float(l) / 7.0)))
	return int(floor(float(total) / 4.0))


func build_table(top: int) -> void:
	xp_table.resize(top + 2)
	xp_table[0] = 0
	for l: int in range(1, top + 2):
		xp_table[l] = xp_for_level_formula(l)


func max_level() -> int:
	return int(data.get("max_level", 99))


func xp_for_level(lv: int) -> int:
	return xp_table[clampi(lv, 1, max_level())]


func level_for_xp(xp_amount: float) -> int:
	var lv := 1
	while lv < max_level() and float(xp_table[lv + 1]) <= xp_amount:
		lv += 1
	return lv


# --- skills ----------------------------------------------------------------------------------------------------------

func skill(id: String) -> Dictionary:
	for s: Dictionary in data.get("skills", []):
		if str(s["id"]) == id:
			return s
	return {}


func skill_label(id: String) -> String:
	return str(skill(id).get("label", id.capitalize()))


func skill_icon(id: String) -> Texture2D:
	var p := str(skill(id).get("icon", ""))
	return load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null


## The XP multiplier from Settings > Gameplay > "Adventure skills: test speed". Always 1 in an adventure profile.
func multiplier() -> float:
	if _campaign_active():
		return 1.0   # build-1-40 A2: the x10 test speed never applies to the campaign
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg and bool(reg.call("has_setting", "adventure_xp_mult")):
		return maxf(float(str(reg.call("get_value", "adventure_xp_mult"))), 0.0)
	return float(data.get("xp_multiplier_default", 10))


func affects_combat() -> bool:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return reg == null or not bool(reg.call("has_setting", "adventure_combat")) or bool(reg.call("get_value", "adventure_combat"))


# --- per-character records --------------------------------------------------------------------------------------------

func _roster() -> Node:
	return get_node_or_null(^"/root/CharacterRoster")


func active_uid() -> String:
	var r := _roster()
	var u := str(r.get("active_uid")) if r else ""
	return u if u != "" else "local"


## A fresh record: every skill at 0 XP, accurate style, the default bar sets.
func new_record() -> Dictionary:
	var xps := {}
	for s: String in skill_ids:
		xps[s] = 0.0
	var sets: Array = []
	for bs: Dictionary in abilities_data.get("bar_sets", []):
		var slots: Array = []
		for id: Variant in bs.get("slots", []):
			var slot_v: Variant = null
			if str(id) != "":
				slot_v = {"kind": "ability", "id": str(id)}
			slots.append(slot_v)
		sets.append({"name": str(bs.get("name", "Bar")), "slots": slots})
	return normalise({"version": RECORD_VERSION, "xp": xps, "style": "accurate", "bars": {"active": 0, "sets": sets}, "seen": []})


## Every field with safe defaults (an older or hand-edited record still works).
func normalise(r: Dictionary) -> Dictionary:
	var out := r.duplicate(true)
	out["version"] = RECORD_VERSION
	var xps: Dictionary = out.get("xp", {}) if out.get("xp") is Dictionary else {}
	for s: String in skill_ids:
		xps[s] = clampf(float(xps.get(s, 0.0)), 0.0, float(xp_table[max_level()]) * 4.0)
	out["xp"] = xps
	if not (data.get("combat_styles", {}) as Dictionary).has(str(out.get("style", ""))):
		out["style"] = "accurate"
	var bars: Dictionary = out.get("bars", {}) if out.get("bars") is Dictionary else {}
	var sets: Array = bars.get("sets", []) if bars.get("sets") is Array else []
	var defaults: Array = abilities_data.get("bar_sets", [])
	while sets.size() < BAR_SETS:
		var d: Dictionary = defaults[sets.size()] if sets.size() < defaults.size() else {}
		sets.append({"name": str(d.get("name", "Bar %d" % (sets.size() + 1))), "slots": []})
	sets.resize(BAR_SETS)
	for i: int in BAR_SETS:
		var s: Dictionary = sets[i] if sets[i] is Dictionary else {}
		var nm := str(s.get("name", "")).strip_edges().left(SET_NAME_MAX)
		s["name"] = nm if nm != "" else "Bar %d" % (i + 1)
		var slots: Array = s.get("slots", []) if s.get("slots") is Array else []
		slots.resize(BAR_SLOTS)
		for j: int in BAR_SLOTS:
			slots[j] = clean_slot(slots[j])
		s["slots"] = slots
		sets[i] = s
	bars["sets"] = sets
	bars["active"] = clampi(int(bars.get("active", 0)), 0, BAR_SETS - 1)
	out["bars"] = bars
	if not (out.get("seen") is Array):
		out["seen"] = []
	if out.get("class") is Dictionary:   # build-1-40 A2: the class track (only a campaign character has one)
		out["class"] = _clean_class(out["class"])
	return out


## A bar slot is null or {kind: "ability" | "macro", id, ...}. Macros are kept as they are (they run later).
static func clean_slot(v: Variant) -> Variant:
	if not (v is Dictionary):
		return null
	var d: Dictionary = v
	var kind := str(d.get("kind", ""))
	if kind == "ability" and str(d.get("id", "")) != "":
		return {"kind": "ability", "id": str(d["id"])}
	if kind == "macro":
		return d.duplicate(true)
	return null


## The record of `uid` (the active character when ""), made on first use.
func record(uid: String = "") -> Dictionary:
	var u := uid if uid != "" else active_uid()
	var ros := _roster()
	if ros:
		for c: Dictionary in ros.get("characters"):
			if str(c.get("uid", "")) == u:
				if not (c.get("adventure") is Dictionary):
					c["adventure"] = new_record()
				_apply_kit(c)
				return c["adventure"]
	if not _loose.has(u):
		_loose[u] = new_record()
	return _loose[u]


var _kit_cache: Dictionary = {}


## Oct 15 (build lead): a body's own ability kit (its record's "ability_kit") goes into bar set 1 once per kit
## version, so a Warrior Orange character finds Twin Fang, Emberstep, Chain Snare, Cinder Cyclone, Ashfall and the
## test moves on keys 1-9. The old set 1 is kept in set 2 when set 2 is empty. Marked in the record's "kits_given".
func _apply_kit(c: Dictionary) -> void:
	var body := str(c.get("body", ""))
	if body == "" or c.get("campaign") is Dictionary or _campaign_active():   # build-1-40 B5: never in an adventure
		return
	if not _kit_cache.has(body):
		var path := "res://data/characters/%s.json" % body
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
		_kit_cache[body] = (v as Dictionary).get("ability_kit", {}) if v is Dictionary else {}
	var kit: Dictionary = _kit_cache[body]
	if kit.is_empty():
		return
	var adv: Dictionary = c["adventure"]
	var given: Dictionary = adv.get("kits_given", {}) if adv.get("kits_given") is Dictionary else {}
	var ver := int(kit.get("version", 1))
	if int(given.get(body, 0)) >= ver:
		return
	var sets: Array = (adv["bars"] as Dictionary)["sets"]
	var empty2 := true
	for x: Variant in (sets[1] as Dictionary)["slots"]:
		if x != null:
			empty2 = false
	if empty2:
		sets[1] = (sets[0] as Dictionary).duplicate(true)
	var slots: Array = []
	for id: Variant in kit.get("slots", []):
		if str(id) != "" and not ability(str(id)).is_empty():
			slots.append({"kind": "ability", "id": str(id)})
		else:
			slots.append(null)
	slots.resize(BAR_SLOTS)
	sets[0] = {"name": str(kit.get("set_name", "Kit")).left(SET_NAME_MAX), "slots": slots}
	(adv["bars"] as Dictionary)["active"] = 0
	given[body] = ver
	adv["kits_given"] = given
	bars_changed.emit(str(c.get("uid", "")))


func _touched(uid: String) -> void:
	var ros := _roster()
	if ros and ros.has_method("_touch"):
		ros.call("_touch")
	data_changed.emit(uid)


func xp(skill_id: String, uid: String = "") -> float:
	return float((record(uid)["xp"] as Dictionary).get(skill_id, 0.0))


func level(skill_id: String, uid: String = "") -> int:
	return level_for_xp(xp(skill_id, uid))


func total_level(uid: String = "") -> int:
	var t := 0
	for s: String in skill_ids:
		t += level(s, uid)
	return t


## XP still needed for the next level (0 at the top).
func xp_to_next(skill_id: String, uid: String = "") -> float:
	var lv := level(skill_id, uid)
	if lv >= max_level():
		return 0.0
	return float(xp_table[lv + 1]) - xp(skill_id, uid)


## 0..1 through the current level.
func progress(skill_id: String, uid: String = "") -> float:
	var lv := level(skill_id, uid)
	if lv >= max_level():
		return 1.0
	var a := float(xp_table[lv])
	var b := float(xp_table[lv + 1])
	return clampf((xp(skill_id, uid) - a) / maxf(b - a, 1.0), 0.0, 1.0)


## Adds base XP times the test multiplier. Fires level_up once per level gained and the unlock toasts.
## Returns the XP actually added.
func add_xp(skill_id: String, base: float, uid: String = "", quiet: bool = false) -> float:
	if not skill_ids.has(skill_id) or base <= 0.0:
		return 0.0
	var u := uid if uid != "" else active_uid()
	var rec := record(u)
	var before := level(skill_id, u)
	var amount := base * multiplier()
	var cap := float(xp_table[max_level()]) * 4.0   # RuneScape's 200 M cap is far beyond 99; keep a sane ceiling
	(rec["xp"] as Dictionary)[skill_id] = minf(float((rec["xp"] as Dictionary).get(skill_id, 0.0)) + amount, cap)
	var after := level(skill_id, u)
	xp_gained.emit(skill_id, amount, u)
	if not quiet:
		_notify("xp", skill_label(skill_id), {"key": "xp_" + skill_id, "amount": amount, "label": skill_label(skill_id), "priority": 0})
	for lv: int in range(before + 1, after + 1):
		_on_level(skill_id, lv, u, quiet)
	_touched(u)
	return amount


## Sets a skill straight to a level's XP (tests and god mode); fires nothing.
func set_level(skill_id: String, lv: int, uid: String = "") -> void:
	var rec := record(uid)
	(rec["xp"] as Dictionary)[skill_id] = float(xp_for_level(lv))
	_touched(uid if uid != "" else active_uid())


func _on_level(skill_id: String, lv: int, uid: String, quiet: bool) -> void:
	level_ups_fired += 1
	level_up.emit(skill_id, lv, uid)
	if quiet:
		return
	var big := (data.get("big_levels", []) as Array).has(lv) or (data.get("big_levels", []) as Array).has(float(lv))
	# one banner per skill at a time: a burst of level-ups (high test speeds) updates the waiting banner to the newest level
	_notify("banner", "%s  Level %d" % [skill_label(skill_id), lv], {"icon": skill_icon(skill_id), "big": big, "priority": 2,
		"key": "lvl_" + skill_id, "replace": true, "seconds": 3.6 if big else 3.0})
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p:
		var fx: Node3D = load("res://scripts/skills/level_up_fx.gd").new()
		fx.set("big", big)
		fx.set("colour", _skill_colour(skill_id))
		p.add_child(fx)
	_play_sound()
	# abilities that open at this level: a "New ability" toast, once per character
	var seen: Array = record(uid)["seen"]
	for a: Dictionary in abilities_data.get("abilities", []):
		if str(a.get("skill", "")) == skill_id and int(a.get("unlock_level", 1)) == lv and int(a.get("unlock_level", 1)) > 1 \
				and not seen.has(str(a["id"])):
			seen.append(str(a["id"]))
			ability_unlocked.emit(str(a["id"]), uid)
			var tex := ability_icon(str(a["id"]))
			last_unlock = str(a["id"])
			var aid := str(a["id"])
			var later := not is_usable_kind(aid)
			_notify("toast", ("New in the skill book: %s (%s, its move comes later). Click or press %s" if later else "New ability: %s (%s). Click or press %s to see it") % [str(a.get("name", "")), skill_label(skill_id), _book_key()],
				{"icon": tex, "priority": 2, "key": "unlock_" + aid, "seconds": 5.0, "action": func() -> void: open_book_at(aid)})


## Opens the skill book on an ability (the "New ability" toast).
func open_book_at(id: String) -> void:
	var p := get_tree().get_first_node_in_group(&"player")
	var sk := p.get_node_or_null(^"skills") if p else null
	if sk:
		sk.call("open_book", id, str(ability(id).get("skill", "")))


func _book_key() -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", "skill_book")) if kb else "L"


func _skill_colour(skill_id: String) -> Color:
	var c: Array = skill(skill_id).get("colour", [1.0, 0.85, 0.4])
	return Color(float(c[0]), float(c[1]), float(c[2]))


func _play_sound() -> void:
	# The game has no sound effects yet (no audio files in the project); the hook stays here for later.
	pass


func _notify(lane: String, text: String, opts: Dictionary) -> void:
	var n := get_node_or_null(^"/root/Notify")
	if n:
		n.call("post", lane, text, opts)


# --- the class track (build-1-40 A2, PROVISIONAL scaffold) -----------------------------------------------------------------
# The campaign's level: one class (CL01..CL07) with XP on the canon class curve (data/campaign/class_curve.json, copied
# from canon xp_curves.json). Stored in the character's adventure record as "class" {class_id, xp, level, receipts}.
# XP is only added by receipt (add_class_xp): a receipt key counts once, ever, and no multiplier applies.

func _load_class_curve() -> void:
	class_curve = PackedInt64Array()
	var doc := _json(CLASS_CURVE)
	campaign_level_cap = int(doc.get("campaign_level_cap", 0))
	var rows: Array = doc.get("levels", [])
	if rows.is_empty():
		return
	class_curve.resize(rows.size() + 1)
	class_curve[0] = 0
	for r: Variant in rows:
		var lv := int((r as Dictionary).get("level", 0))
		if lv >= 1 and lv < class_curve.size():
			class_curve[lv] = int((r as Dictionary).get("cumulative_xp", 0))


## The top class level: the curve's last level, held at campaign_level_cap (40 in this build; B5).
func class_cap() -> int:
	var top := maxi(class_curve.size() - 1, 1)
	return mini(top, campaign_level_cap) if campaign_level_cap > 0 else top


## The class level for a cumulative class XP (1 without the curve).
func class_level_for_xp(amount: int) -> int:
	var lv := 1
	while lv < class_cap() and class_curve[lv + 1] <= amount:
		lv += 1
	return lv


func _clean_class(v: Variant) -> Dictionary:
	var d: Dictionary = (v as Dictionary).duplicate(true) if v is Dictionary else {}
	d["class_id"] = str(d.get("class_id", ""))
	d["xp"] = maxi(int(d.get("xp", 0)), 0)
	d["level"] = class_level_for_xp(int(d["xp"]))
	var rc: Dictionary = d["receipts"] if d.get("receipts") is Dictionary else {}
	for k: String in rc.keys():
		rc[k] = int(rc[k])
	d["receipts"] = rc
	# build-1-40 B5: learned tree ranks, the class resource, cooldown deadlines (Unix ms), the selected aura
	var rk: Dictionary = d["ranks"] if d.get("ranks") is Dictionary else {}
	for k: String in rk.keys():
		rk[k] = maxi(int(rk[k]), 0)
	d["ranks"] = rk
	var cd: Dictionary = d["cooldown_ready_utc_ms"] if d.get("cooldown_ready_utc_ms") is Dictionary else {}
	for k: String in cd.keys():
		cd[k] = int(cd[k])
	d["cooldown_ready_utc_ms"] = cd
	if d.has("resource"):
		d["resource"] = clampf(float(d["resource"]), 0.0, 100.0)
	d["aura"] = str(d.get("aura", ""))
	d["changes"] = maxi(int(d.get("changes", 0)), 0)
	return d


## The class record of `uid` (made on first use with no class chosen).
func class_record(uid: String = "") -> Dictionary:
	var rec := record(uid)
	if not (rec.get("class") is Dictionary):
		rec["class"] = _clean_class({})
	return rec["class"]


func set_class(class_id: String, uid: String = "") -> void:
	class_record(uid)["class_id"] = class_id
	_touched(uid if uid != "" else active_uid())


## Read-only view of the class record: {} when `uid` has none (a legacy character is never given one by a read).
func _class_peek(uid: String = "") -> Dictionary:
	var c: Variant = record(uid).get("class")
	return c if c is Dictionary else {}


func class_id_of(uid: String = "") -> String:
	return str(_class_peek(uid).get("class_id", ""))


func class_xp(uid: String = "") -> int:
	return int(_class_peek(uid).get("xp", 0))


func class_level(uid: String = "") -> int:
	return class_level_for_xp(class_xp(uid))


## Class XP still needed for the next level (0 at the cap).
func class_xp_to_next(uid: String = "") -> int:
	var lv := class_level(uid)
	if lv >= class_cap():
		return 0
	return int(class_curve[lv + 1]) - class_xp(uid)


## Adds `amount` class XP once for `receipt_key` (no multiplier, ever). Returns the XP added (0 when refused: no
## amount, no key, or the key was already paid).
func add_class_xp(amount: int, receipt_key: String, uid: String = "") -> int:
	if amount <= 0 or receipt_key == "":
		return 0
	var u := uid if uid != "" else active_uid()
	var c := class_record(u)
	var rc: Dictionary = c["receipts"]
	if rc.has(receipt_key):
		return 0
	var before := class_level_for_xp(int(c["xp"]))
	c["xp"] = int(c["xp"]) + amount
	rc[receipt_key] = amount
	var after := class_level_for_xp(int(c["xp"]))
	c["level"] = after
	class_xp_gained.emit(amount, receipt_key, u)
	for lv: int in range(before + 1, after + 1):
		class_level_up.emit(lv, u)
	_touched(u)
	return amount


func _campaign_active() -> bool:
	var camp := get_node_or_null(^"/root/Campaign")
	return camp != null and bool(camp.call("is_active"))


# --- combat style and effects -------------------------------------------------------------------------------------------

func style(uid: String = "") -> String:
	return str(record(uid).get("style", "accurate"))


func set_style(s: String, uid: String = "") -> void:
	if not (data.get("combat_styles", {}) as Dictionary).has(s):
		return
	record(uid)["style"] = s
	_touched(uid if uid != "" else active_uid())
	style_changed.emit(s)


func style_skill(uid: String = "") -> String:
	return str((data.get("combat_styles", {}) as Dictionary).get(style(uid), "attack"))


## Melee damage dealt landed on a target: 4 XP per point to the style's skill.
func on_melee_damage(amount: float) -> void:
	if amount <= 0.0 or _campaign_active():   # build-1-40 A2: no per-damage XP in the campaign
		return
	add_xp(style_skill(), amount * float((data.get("xp_per_damage", {}) as Dictionary).get("melee", 4.0)))


## A projectile hit: ranged 4 XP per point; magic a base amount plus 2 per point.
func on_projectile_damage(skill_id: String, amount: float) -> void:
	if _campaign_active():   # build-1-40 A2: no per-damage XP in the campaign
		return
	var per := float((data.get("xp_per_damage", {}) as Dictionary).get(skill_id, 4.0))
	var base := float(data.get("magic_base_xp", 0.0)) if skill_id == "magic" else 0.0
	add_xp(skill_id, base + amount * per)


## Multiplier on melee damage dealt (strength; attack decides clean vs glancing hits). 1.0 when the setting is off.
func melee_damage_mult(rng_value: float = -1.0) -> float:
	if not affects_combat() or _campaign_active():   # build-1-40 B5: the legacy skills never scale adventure combat
		return 1.0
	var acc: Dictionary = effects.get("accuracy", {})
	var chance := minf(float(acc.get("base", 0.8)) + float(acc.get("per_attack_level", 0.0)) * (level("attack") - 1), float(acc.get("max", 0.99)))
	var r := rng_value if rng_value >= 0.0 else randf()
	var m := 1.0 + float(effects.get("damage_per_strength_level", 0.0)) * (level("strength") - 1)
	return m * (1.0 if r < chance else float(acc.get("glance_mult", 0.5)))


func projectile_damage_mult(skill_id: String) -> float:
	if not affects_combat() or _campaign_active():
		return 1.0
	return 1.0 + float(effects.get("damage_per_%s_level" % skill_id, 0.0)) * (level(skill_id) - 1)


func damage_taken_mult() -> float:
	if not affects_combat() or _campaign_active():
		return 1.0
	return maxf(1.0 - float(effects.get("taken_per_defence_level", 0.0)) * (level("defence") - 1), float(effects.get("taken_min_mult", 0.6)))


# --- abilities and bars -------------------------------------------------------------------------------------------------

func ability(id: String) -> Dictionary:
	if _abilities.has(id):
		return _abilities[id]
	return _class_def(id)


## build-1-40 B5: a class technique (CL01_A01 ..) as an ability def, so the existing bar, book and HUD route reach
## it: its "move" is its own id, which player_combat.start_ability_move hands to the combat authority. Cooldowns, cost
## and range live in the authority (cooldown_s 0 and needs_target false here, so the legacy runner adds nothing).
func _class_def(id: String) -> Dictionary:
	if _class_defs.has(id):
		return _class_defs[id]
	var row: Dictionary = combat_authority.call("ability", id) if combat_authority else {}
	if row.is_empty():
		return {}
	var d := {"id": id, "name": str(row.get("name", id)), "icon": str(row.get("icon", "")), "skill": "class",
		"unlock_level": int(row.get("level", 1)), "cooldown_s": 0.0, "needs_target": false, "range": "",
		"class_id": str(row.get("class_id", "")), "campaign": true, "text": str(row.get("effect", "")),
		"does": {"kind": "move", "id": id}}
	_class_defs[id] = d
	return d


func is_class_ability(id: String) -> bool:
	return not _abilities.has(id) and not _class_def(id).is_empty()


func ability_list() -> Array:
	return abilities_data.get("abilities", [])


func ability_icon(id: String) -> Texture2D:
	var p := str(ability(id).get("icon", ""))
	return load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null


## Unlocked for this character (level reached) and a move that exists now (not "later").
func is_unlocked(id: String, uid: String = "") -> bool:
	if is_class_ability(id):   # build-1-40 B5: a class technique is open when the authority says it is known
		return combat_authority != null and bool(combat_authority.call("knows", id))
	if _campaign_active():   # build-1-40 B5: no legacy ability (V/X bolts, the body kit) runs in an adventure
		return false
	var a := ability(id)
	if a.is_empty():
		return false
	return level(str(a.get("skill", "")), uid) >= int(a.get("unlock_level", 1))


func is_usable_kind(id: String) -> bool:
	return str((ability(id).get("does", {}) as Dictionary).get("kind", "")) != "later"


func active_set(uid: String = "") -> int:
	return int((record(uid)["bars"] as Dictionary)["active"])


func bar_set(i: int, uid: String = "") -> Dictionary:
	return ((record(uid)["bars"] as Dictionary)["sets"] as Array)[clampi(i, 0, BAR_SETS - 1)]


func bar_slots(i: int = -1, uid: String = "") -> Array:
	return bar_set(active_set(uid) if i < 0 else i, uid)["slots"]


func switch_set(i: int, uid: String = "") -> void:
	var u := uid if uid != "" else active_uid()
	(record(u)["bars"] as Dictionary)["active"] = clampi(i, 0, BAR_SETS - 1)
	_touched(u)
	bars_changed.emit(u)


## Puts an ability (or null to clear) into slot `index` of set `set_i`. Locked or "later" abilities are refused.
func set_slot(set_i: int, index: int, slot: Variant, uid: String = "") -> bool:
	var u := uid if uid != "" else active_uid()
	if index < 0 or index >= BAR_SLOTS:
		return false
	var s: Variant = clean_slot(slot)
	if s is Dictionary and str((s as Dictionary)["kind"]) == "ability":
		var id := str((s as Dictionary)["id"])
		if not is_unlocked(id, u) or not is_usable_kind(id):
			return false
	(bar_set(set_i, u)["slots"] as Array)[index] = s
	_touched(u)
	bars_changed.emit(u)
	return true


## build-1-40 B5: bar set 1 of an adventure character holds the techniques its class knows (catalog order, first
## BAR_SLOTS), named after the class; called on entering a profile, a level-up, learning and a class change.
func campaign_bar_sync(uid: String = "") -> void:
	var u := uid if uid != "" else active_uid()
	if combat_authority == null:
		return
	var ids: Array[String] = combat_authority.call("known_abilities")
	var slots: Array = []
	for id: String in ids:
		if slots.size() < BAR_SLOTS:
			slots.append({"kind": "ability", "id": id})
	slots.resize(BAR_SLOTS)
	var nm := str((combat_authority.call("class_info", "") as Dictionary).get("name", "Class")).left(SET_NAME_MAX)
	var rec := record(u)
	var bars: Dictionary = rec["bars"]
	var sets: Array = bars["sets"]
	var now := {"name": nm, "slots": slots}
	if JSON.stringify(sets[0]) == JSON.stringify(now) and int(bars.get("active", 0)) == 0:
		return
	sets[0] = now
	bars["active"] = 0
	_touched(u)
	bars_changed.emit(u)


func rename_set(set_i: int, new_name: String, uid: String = "") -> void:
	var u := uid if uid != "" else active_uid()
	var nm := new_name.strip_edges().left(SET_NAME_MAX)
	if nm != "":
		bar_set(set_i, u)["name"] = nm
		_touched(u)
		bars_changed.emit(u)


func gathering_set() -> int:
	return int(abilities_data.get("gathering_set", 2))


# --- tools -------------------------------------------------------------------------------------------------------------

## The best tool tier this level allows: {tier, level, label, colour}.
func tool_tier(skill_id: String, uid: String = "") -> Dictionary:
	var best: Dictionary = {}
	var lv := level(skill_id, uid)
	for t: Dictionary in tools_data.get("tiers", []):
		if lv >= int(t.get("level", 1)):
			best = t
	return best


# --- saves ---------------------------------------------------------------------------------------------------------------

## What a save's "adventure" section holds: every character's record.
func save_state() -> Dictionary:
	var chars := {}
	var ros := _roster()
	if ros:
		for c: Dictionary in ros.get("characters"):
			if c.get("adventure") is Dictionary:
				chars[str(c["uid"])] = (c["adventure"] as Dictionary).duplicate(true)
	for u: String in _loose:
		chars[u] = (_loose[u] as Dictionary).duplicate(true)
	return {"version": RECORD_VERSION, "characters": chars}


func load_state(d: Dictionary) -> void:
	if not (d.get("characters") is Dictionary):
		return
	var ros := _roster()
	for u: String in d["characters"]:
		var rec: Variant = d["characters"][u]
		if not (rec is Dictionary):
			continue
		var clean := normalise(rec)
		var placed := false
		if ros:
			for c: Dictionary in ros.get("characters"):
				if str(c.get("uid", "")) == u:
					c["adventure"] = clean
					placed = true
		if not placed:
			_loose[u] = clean
		_touched(u)
		bars_changed.emit(u)
	if _campaign_active() and combat_authority:   # build-1-40 B5: a loaded adventure shows its class's bar
		combat_authority.call("sync_bar")


# --- hooking the world ----------------------------------------------------------------------------------------------------

func _on_node_added(n: Node) -> void:
	if n is Player and not n.has_node(^"skills"):
		var ps: Node = load("res://scripts/skills/player_skills.gd").new()
		ps.name = "skills"
		n.add_child.call_deferred(ps)
	elif n.name == &"Flora" and n.get_node_or_null(^"Near") and n.get_parent() and n.get_parent().get_node_or_null(^"Garage"):
		_add_nodes.call_deferred(n.get_parent())
	elif n.name == &"combat" and n.get_parent() is Player and n.has_signal("hit_landed"):
		n.connect("hit_landed", _on_hit_landed)


func _add_nodes(scene: Node) -> void:
	if scene == null or not is_instance_valid(scene) or scene.get_node_or_null(^"GatherNodes"):
		return
	var g: Node = load("res://scripts/skills/gather_nodes.gd").new()
	g.name = "GatherNodes"
	scene.add_child(g)


func _on_hit_landed(_target: Node, hit: Dictionary) -> void:
	if str(hit.get("kind", "")) in ["light", "heavy", "special"]:
		on_melee_damage(float(hit.get("amount", 0.0)))
