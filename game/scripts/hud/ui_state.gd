extends Node
## The HUD's state stores (hud-build, Oct 14, 2026). Autoload "UiState". The "kitchen tickets": plain data the HUD
## reads (units and their health, auras, cooldowns, the cast in progress, XP, the action bars, bags, quests, chat).
## The HUD never reads a 3D game object; something else writes here (the demo/gallery from data/hud/demo_state.json,
## the game bridge from the real game, later a server) and every change goes out as a narrow signal.
## Units are ids: "player", "target", "focus", "party1".."party3". Times are seconds on one clock: now().

signal unit_changed(unit_id: String)
signal auras_changed(unit_id: String)
signal cooldown_started(spell_id: String, start: float, duration: float)
signal gcd_started(start: float, duration: float)
signal cast_started(unit_id: String, spell_id: String, start: float, duration: float)
signal cast_ended(unit_id: String, ok: bool)
signal xp_changed
signal bar_changed(bar_id: String)
signal bags_changed
signal quests_changed
signal chat_added(entry: Dictionary)
signal combat_event(ev: Dictionary)
signal loot_event(ev: Dictionary)
signal error_text(text: String)
signal minimap_changed

const CHAT_CAP := 500
const BAR_SIZES := {"main": 12, "bar2": 12, "stance": 4, "pet": 6}

var units: Dictionary = {}              ## unit id -> {name, level, hp, hp_max, power, power_max, power_kind, reaction, rank, portrait, dead, screen_pos}
var auras: Dictionary = {}              ## unit id -> Array of {instance, aura_id, start, duration}
var cooldowns: Dictionary = {}          ## spell or item id -> {start, duration}
var gcd: Dictionary = {"start": -100.0, "duration": 0.0}
var casts: Dictionary = {}              ## unit id -> {spell_id, start, duration}
var xp: Dictionary = {"level": 1, "cur": 0, "max": 100, "rested": 0}
var bars: Dictionary = {}               ## bar id -> Array of slot payloads ({} or {type, id})
var bags: Array = ["", "", "", ""]
var item_counts: Dictionary = {}
var quests: Array = []
var chat: Array = []
var minimap: Dictionary = {}
var screen_pos: Dictionary = {}         ## unit id -> Vector2 on screen (nameplates, combat numbers); no signal: read every frame
var _aura_seq: int = 0
var _clock_offset: float = 0.0          ## tests can move the clock forward


func _ready() -> void:
	reset()


func now() -> float:
	return float(Time.get_ticks_msec()) / 1000.0 + _clock_offset


## Tests only: jump the clock forward (cooldowns and casts behave as if that time passed).
func advance_clock(seconds: float) -> void:
	_clock_offset += seconds


func reset() -> void:
	units.clear()
	auras.clear()
	cooldowns.clear()
	gcd = {"start": -100.0, "duration": 0.0}
	casts.clear()
	xp = {"level": 1, "cur": 0, "max": 100, "rested": 0}
	bars.clear()
	for b: String in BAR_SIZES.keys():
		bars[b] = _empty_bar(int(BAR_SIZES[b]))
	bags = ["", "", "", ""]
	item_counts.clear()
	quests.clear()
	chat.clear()
	minimap.clear()
	screen_pos.clear()


func _empty_bar(n: int) -> Array:
	var a: Array = []
	for i: int in n:
		a.append({})
	return a


# --- units ----------------------------------------------------------------------------------------------------------

func has_unit(unit_id: String) -> bool:
	return units.has(unit_id)


func unit(unit_id: String) -> Dictionary:
	return units.get(unit_id, {})


## Merge fields into a unit (makes it if new). An empty dict removes it (for example: no target).
func set_unit(unit_id: String, fields: Dictionary) -> void:
	if fields.is_empty():
		if units.has(unit_id):
			units.erase(unit_id)
			auras.erase(unit_id)
			unit_changed.emit(unit_id)
			auras_changed.emit(unit_id)
		return
	var u: Dictionary = units.get(unit_id, {})
	u.merge(fields, true)
	units[unit_id] = u
	unit_changed.emit(unit_id)


func set_health(unit_id: String, cur: float, max_v: float) -> void:
	if not units.has(unit_id):
		return
	var u: Dictionary = units[unit_id]
	if is_equal_approx(float(u.get("hp", -1.0)), cur) and is_equal_approx(float(u.get("hp_max", -1.0)), max_v):
		return
	u["hp"] = cur
	u["hp_max"] = max_v
	u["dead"] = cur <= 0.0
	unit_changed.emit(unit_id)


func set_power(unit_id: String, cur: float, max_v: float) -> void:
	if not units.has(unit_id):
		return
	var u: Dictionary = units[unit_id]
	u["power"] = cur
	u["power_max"] = max_v
	unit_changed.emit(unit_id)


# --- auras ----------------------------------------------------------------------------------------------------------

## duration 0 = no end. Every aura gets its own instance number, so two of the same kind never mix up.
func add_aura(unit_id: String, aura_id: String, duration: float = -1.0) -> int:
	var def: Dictionary = UiContent.get_def("aura", aura_id)
	if def.is_empty():
		return -1
	_aura_seq += 1
	var d := duration if duration >= 0.0 else float(def.get("duration", 0.0))
	var list: Array = auras.get(unit_id, [])
	list.append({"instance": _aura_seq, "aura_id": aura_id, "start": now(), "duration": d})
	auras[unit_id] = list
	auras_changed.emit(unit_id)
	return _aura_seq


func remove_aura(unit_id: String, instance: int) -> void:
	var list: Array = auras.get(unit_id, [])
	for i: int in range(list.size() - 1, -1, -1):
		if int((list[i] as Dictionary).get("instance", -1)) == instance:
			list.remove_at(i)
	auras_changed.emit(unit_id)


## Drops ended auras; returns true if any went.
func expire_auras() -> bool:
	var t := now()
	var any := false
	for uid: String in auras.keys():
		var list: Array = auras[uid]
		var before := list.size()
		var kept: Array = []
		for a: Variant in list:
			var ad: Dictionary = a
			var dur := float(ad.get("duration", 0.0))
			if dur <= 0.0 or float(ad.get("start", 0.0)) + dur > t:
				kept.append(ad)
		if kept.size() != before:
			auras[uid] = kept
			auras_changed.emit(uid)
			any = true
	return any


func auras_of(unit_id: String, kind: String = "") -> Array:
	var out: Array = []
	for a: Variant in auras.get(unit_id, []):
		var ad: Dictionary = a
		if kind == "" or str(UiContent.get_def("aura", str(ad.get("aura_id", ""))).get("kind", "")) == kind:
			out.append(ad)
	return out


# --- cooldowns, global cooldown and casts ---------------------------------------------------------------------------

func start_cooldown(id: String, duration: float, start: float = -1.0) -> void:
	if duration <= 0.0:
		return
	var s := start if start >= 0.0 else now()
	cooldowns[id] = {"start": s, "duration": duration}
	cooldown_started.emit(id, s, duration)


func cooldown_left(id: String) -> float:
	if not cooldowns.has(id):
		return 0.0
	var c: Dictionary = cooldowns[id]
	return maxf(float(c["start"]) + float(c["duration"]) - now(), 0.0)


## 0..1 of the cooldown still to go (1 = just started).
func cooldown_frac(id: String) -> float:
	if not cooldowns.has(id):
		return 0.0
	var c: Dictionary = cooldowns[id]
	return clampf(cooldown_left(id) / maxf(float(c["duration"]), 0.001), 0.0, 1.0)


func start_gcd(duration: float) -> void:
	gcd = {"start": now(), "duration": duration}
	gcd_started.emit(float(gcd["start"]), duration)


func gcd_left() -> float:
	return maxf(float(gcd["start"]) + float(gcd["duration"]) - now(), 0.0)


func gcd_frac() -> float:
	return clampf(gcd_left() / maxf(float(gcd["duration"]), 0.001), 0.0, 1.0)


func start_cast(unit_id: String, spell_id: String, duration: float, elapsed: float = 0.0) -> void:
	var s := now() - elapsed
	casts[unit_id] = {"spell_id": spell_id, "start": s, "duration": duration}
	cast_started.emit(unit_id, spell_id, s, duration)


func cast_of(unit_id: String) -> Dictionary:
	return casts.get(unit_id, {})


func end_cast(unit_id: String, ok: bool) -> void:
	if casts.has(unit_id):
		casts.erase(unit_id)
		cast_ended.emit(unit_id, ok)


## Anything still counting down? (the HUD clock only ticks while this is true)
func any_timers() -> bool:
	if gcd_left() > 0.0 or not casts.is_empty():
		return true
	for id: String in cooldowns.keys():
		if cooldown_left(id) > 0.0:
			return true
	for uid: String in auras.keys():
		for a: Variant in auras[uid]:
			if float((a as Dictionary).get("duration", 0.0)) > 0.0:
				return true
	return false


# --- XP, bars, bags, quests, chat, minimap --------------------------------------------------------------------------

func set_xp(level: int, cur: float, max_v: float, rested: float = 0.0) -> void:
	xp = {"level": level, "cur": cur, "max": maxf(max_v, 1.0), "rested": rested}
	xp_changed.emit()


func bar(bar_id: String) -> Array:
	if not bars.has(bar_id):
		bars[bar_id] = _empty_bar(int(BAR_SIZES.get(bar_id, 12)))
	return bars[bar_id]


func slot(bar_id: String, i: int) -> Dictionary:
	var b := bar(bar_id)
	return b[i] if i >= 0 and i < b.size() else {}


## payload: {} (empty) or {"type": "spell" | "item", "id": ...}. Only the Actions layer calls this.
func set_slot(bar_id: String, i: int, payload: Dictionary) -> void:
	var b := bar(bar_id)
	if i < 0 or i >= b.size():
		return
	b[i] = {"type": str(payload.get("type", "")), "id": str(payload.get("id", ""))} if not payload.is_empty() else {}
	bar_changed.emit(bar_id)


func set_bags(list: Array) -> void:
	bags = list.duplicate()
	bags_changed.emit()


func set_quests(list: Array) -> void:
	quests = list.duplicate(true)
	quests_changed.emit()


func add_chat(channel: String, text: String) -> void:
	var e := {"channel": channel, "text": text, "time": now()}
	chat.append(e)
	if chat.size() > CHAT_CAP:
		chat = chat.slice(chat.size() - CHAT_CAP)
	chat_added.emit(e)


func push_combat(amount: float, kind: String, unit_id: String = "target") -> void:
	combat_event.emit({"amount": amount, "kind": kind, "unit": unit_id, "time": now()})


func push_loot(item_id: String, count: int = 1) -> void:
	loot_event.emit({"item": item_id, "count": count})


func push_error(text: String) -> void:
	error_text.emit(text)


func set_minimap(fields: Dictionary) -> void:
	minimap.merge(fields, true)
	minimap_changed.emit()


# --- demo state (gallery, demo scene and tests) ---------------------------------------------------------------------

func load_demo(path: String = "res://data/hud/demo_state.json") -> bool:
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not (parsed is Dictionary):
		return false
	var d: Dictionary = parsed
	reset()
	var us: Dictionary = d.get("units", {})
	for uid: String in us.keys():
		var ud: Dictionary = (us[uid] as Dictionary).duplicate()
		var sp: Variant = ud.get("screen_pos", null)
		ud.erase("screen_pos")
		if sp is Array and (sp as Array).size() == 2:
			screen_pos[uid] = Vector2(float((sp as Array)[0]), float((sp as Array)[1]))
		set_unit(uid, ud)
	var au: Dictionary = d.get("auras", {})
	for uid: String in au.keys():
		for pair: Variant in au[uid]:
			var p: Array = pair
			add_aura(uid, str(p[0]), float(p[1]))
	var x: Dictionary = d.get("xp", {})
	set_xp(int(x.get("level", 1)), float(x.get("cur", 0)), float(x.get("max", 100)), float(x.get("rested", 0)))
	var bs: Dictionary = d.get("bars", {})
	for bid: String in bs.keys():
		var list: Array = bs[bid]
		for i: int in list.size():
			var p: Array = list[i]
			set_slot(bid, i, {"type": str(p[0]), "id": str(p[1])} if p.size() >= 2 else {})
	set_bags(d.get("bags", []))
	item_counts = (d.get("item_counts", {}) as Dictionary).duplicate()
	set_quests(d.get("quests", []))
	for c: Variant in d.get("chat", []):
		var ca: Array = c
		add_chat(str(ca[0]), str(ca[1]))
	set_minimap(d.get("minimap", {}))
	return true
