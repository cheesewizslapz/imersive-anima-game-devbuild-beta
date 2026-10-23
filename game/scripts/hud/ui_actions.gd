extends Node
## The HUD's Actions layer (hud-build, Oct 14, 2026). Autoload "UiActions". The ONLY way the HUD changes anything:
## buttons send requests here ("cast this spell", "put this item in slot 3"), never orders to 3D game objects.
## In the gallery and the demo the requests are answered right here (a small local stand-in: costs, cast times,
## cooldowns, the global cooldown). In the real game the HUD's game bridge (scripts/hud/game_bridge.gd) takes the
## game's own abilities and windows; later a server can answer the same requests and the HUD never notices.
## Every request returns a short result word: "ok", "unknown", "cooldown", "gcd", "busy", "no_resource",
## "no_target", "out_of_range", "empty", "locked", "refused", "later" (a window that comes in a later phase).
## build-1-40 C3 (2026-10-20): while a game bridge is attached (the real game) nothing is simulated here any more: a
## spell or item the game has no runner for is refused ("refused", "Not available here") instead of landing on the
## local stand-in, and a cast whose time runs out ends without a local landing (the game owns the result).

signal requested(what: String, args: Dictionary)   ## every request, for tests and logs
signal window_requested(window: String)

var bridge: Object = null                           ## the game bridge while a real game scene runs
var history: Array[Dictionary] = []                 ## the last 50 requests (tests read it)


func _log(what: String, args: Dictionary, result: String) -> String:
	var e := args.duplicate()
	e["what"] = what
	e["result"] = result
	history.append(e)
	if history.size() > 50:
		history.pop_front()
	requested.emit(what, e)
	return result


func _gcd_seconds() -> float:
	var hs := get_node_or_null(^"/root/HudService")
	if hs:
		return float((hs.get("tokens") as Dictionary).get("gcd_seconds", 1.2))
	return 1.2


## Use whatever sits in a bar slot.
func request_slot(bar_id: String, i: int) -> String:
	var p: Dictionary = UiState.slot(bar_id, i)
	match str(p.get("type", "")):
		"spell":
			return request_cast(str(p.get("id", "")))
		"item":
			return request_use_item(str(p.get("id", "")))
	return _log("slot", {"bar": bar_id, "slot": i}, "empty")


func request_cast(spell_id: String, target_id: String = "target") -> String:
	var def: Dictionary = UiContent.get_def("spell", spell_id)
	var args := {"spell": spell_id, "target": target_id}
	if def.is_empty():
		UiState.push_error("Unknown ability")
		return _log("cast", args, "unknown")
	if bridge != null and str(def.get("source", "")) == "game" and bridge.has_method("run_spell"):
		return _log("cast", args, str(bridge.call("run_spell", spell_id)))
	if bridge != null:   # build-1-40 C3: no local stand-in success while the real game is attached
		UiState.push_error("Not available here")
		return _log("cast", args, "refused")
	if not UiState.cast_of("player").is_empty():
		UiState.push_error("Already casting")
		return _log("cast", args, "busy")
	if UiState.cooldown_left(spell_id) > 0.0:
		UiState.push_error("Not ready yet")
		return _log("cast", args, "cooldown")
	var on_gcd := bool(def.get("gcd", false))
	if on_gcd and UiState.gcd_left() > 0.0:
		return _log("cast", args, "gcd")
	var cost: Dictionary = def.get("cost", {})
	var amount := float(cost.get("amount", 0.0))
	var me := UiState.unit("player")
	if amount > 0.0 and float(me.get("power", 0.0)) < amount:
		UiState.push_error("Not enough %s" % str(cost.get("resource", "power")))
		return _log("cast", args, "no_resource")
	if float(def.get("range", 0.0)) > 0.0 and not UiState.has_unit(target_id):
		UiState.push_error("No target")
		return _log("cast", args, "no_target")
	if amount > 0.0:
		UiState.set_power("player", float(me.get("power", 0.0)) - amount, float(me.get("power_max", 0.0)))
	if on_gcd:
		UiState.start_gcd(_gcd_seconds())
	var ct := float(def.get("cast_time", 0.0))
	if ct > 0.0:
		UiState.start_cast("player", spell_id, ct)
		return _log("cast", args, "ok")
	_land(spell_id, target_id)
	return _log("cast", args, "ok")


## A finished spell: its cooldown starts, its numbers fly, its aura goes on.
func _land(spell_id: String, target_id: String = "target") -> void:
	var def: Dictionary = UiContent.get_def("spell", spell_id)
	UiState.start_cooldown(spell_id, float(def.get("cooldown", 0.0)))
	var cb: Dictionary = def.get("combat", {})
	if not cb.is_empty():
		var kind := str(cb.get("kind", "damage"))
		var amt := float(cb.get("amount", 0.0))
		if kind == "heal":
			var me := UiState.unit("player")
			UiState.set_health("player", minf(float(me.get("hp", 0.0)) + amt, float(me.get("hp_max", 1.0))), float(me.get("hp_max", 1.0)))
			UiState.push_combat(amt, "heal", "player")
		elif UiState.has_unit(target_id):
			var tu := UiState.unit(target_id)
			UiState.set_health(target_id, maxf(float(tu.get("hp", 0.0)) - amt, 0.0), float(tu.get("hp_max", 1.0)))
			UiState.push_combat(amt, kind, target_id)
			UiState.add_chat("combat", "Your %s hits %s for %d." % [str(def.get("name", spell_id)), str(tu.get("name", "the target")), int(amt)])
	var aura := str(def.get("applies_aura", ""))
	if aura != "":
		UiState.add_aura(target_id if str(def.get("aura_on", "self")) == "target" else "player", aura)


## Called by the HUD clock: finishes casts whose time is up.
func update() -> void:
	var c := UiState.cast_of("player")
	if not c.is_empty() and UiState.now() >= float(c["start"]) + float(c["duration"]):
		var sid := str(c["spell_id"])
		UiState.end_cast("player", true)
		if bridge == null:   # build-1-40 C3: with the real game attached the game lands its own casts
			_land(sid)
	UiState.expire_auras()


func request_stop_cast() -> String:
	if UiState.cast_of("player").is_empty():
		return _log("stop_cast", {}, "empty")
	UiState.end_cast("player", false)
	return _log("stop_cast", {}, "ok")


func request_use_item(item_id: String) -> String:
	var def: Dictionary = UiContent.get_def("item", item_id)
	var args := {"item": item_id}
	if def.is_empty():
		return _log("use_item", args, "unknown")
	if bridge != null:   # build-1-40 C3: the real game's items go through the game; nothing lands locally
		if bridge.has_method("use_item"):
			return _log("use_item", args, str(bridge.call("use_item", item_id)))
		UiState.push_error("Not available here")
		return _log("use_item", args, "refused")
	if UiState.cooldown_left(item_id) > 0.0:
		UiState.push_error("Not ready yet")
		return _log("use_item", args, "cooldown")
	var n := int(UiState.item_counts.get(item_id, 1))
	if n <= 0:
		UiState.push_error("None left")
		return _log("use_item", args, "empty")
	var heal := float(def.get("use_heal", 0.0))
	if heal <= 0.0:
		return _log("use_item", args, "refused")
	var me := UiState.unit("player")
	UiState.set_health("player", minf(float(me.get("hp", 0.0)) + heal, float(me.get("hp_max", 1.0))), float(me.get("hp_max", 1.0)))
	UiState.push_combat(heal, "heal", "player")
	UiState.item_counts[item_id] = n - 1
	UiState.start_cooldown(item_id, float(def.get("cooldown", 0.0)))
	for b: String in UiState.bars.keys():
		UiState.bar_changed.emit(b)
	return _log("use_item", args, "ok")


## Drag and drop: put a payload ({type, id}) in a slot.
func request_bind(bar_id: String, i: int, payload: Dictionary) -> String:
	var args := {"bar": bar_id, "slot": i, "payload": payload}
	var kind := str(payload.get("type", ""))
	if kind not in ["spell", "item"] or not UiContent.has_def(kind, str(payload.get("id", ""))):
		return _log("bind", args, "unknown")
	if bridge != null and bridge.has_method("bind"):
		var r := str(bridge.call("bind", bar_id, i, payload))
		if r != "pass":
			return _log("bind", args, r)
	UiState.set_slot(bar_id, i, payload)
	return _log("bind", args, "ok")


## Drag a slot onto another: they swap.
func request_move(from_bar: String, from_i: int, to_bar: String, to_i: int) -> String:
	var a: Dictionary = UiState.slot(from_bar, from_i).duplicate()
	var b: Dictionary = UiState.slot(to_bar, to_i).duplicate()
	var args := {"from_bar": from_bar, "from_slot": from_i, "to_bar": to_bar, "to_slot": to_i}
	if bridge != null and bridge.has_method("move"):
		var r := str(bridge.call("move", from_bar, from_i, to_bar, to_i))
		if r != "pass":
			return _log("move", args, r)
	UiState.set_slot(to_bar, to_i, a)
	UiState.set_slot(from_bar, from_i, b)
	return _log("move", args, "ok")


func request_clear(bar_id: String, i: int) -> String:
	if bridge != null and bridge.has_method("bind"):
		var r := str(bridge.call("bind", bar_id, i, {}))
		if r != "pass":
			return _log("clear", {"bar": bar_id, "slot": i}, r)
	UiState.set_slot(bar_id, i, {})
	return _log("clear", {"bar": bar_id, "slot": i}, "ok")


func request_target(unit_id: String) -> String:
	if bridge != null and bridge.has_method("target"):
		return _log("target", {"unit": unit_id}, str(bridge.call("target", unit_id)))
	return _log("target", {"unit": unit_id}, "ok" if UiState.has_unit(unit_id) else "unknown")


## Chat is local only for now: what you type shows in your own chat as "say".
func request_send_chat(text: String) -> String:
	var t := text.strip_edges()
	if t == "":
		return _log("chat", {"text": text}, "empty")
	var who := str(UiState.unit("player").get("name", "You"))
	UiState.add_chat("say", "%s: %s" % [who, t])
	return _log("chat", {"text": t}, "ok")


## A micro-menu button or a bag slot: "character", "bags", "spellbook", "skills", "quests", "map", "menu".
func request_open(window: String) -> String:
	window_requested.emit(window)
	# Oct 14 evening: the HUD's own windows first (data/hud/windows.json); old names map to their new windows.
	# "map" still opens the world map screen. HudService.classic_windows = true goes back to the old screens.
	var alias := {"spellbook": "talents", "skills": "professions"}
	var wid := str(alias.get(window, window))
	if window != "map" and not HudService.classic_windows:
		for r: Variant in HudService.roots:
			if is_instance_valid(r) and bool(r.call("has_window", wid)):
				r.call("toggle_window", wid)
				return _log("open", {"window": wid}, "ok")
	if bridge != null and bridge.has_method("open_window"):
		var r := str(bridge.call("open_window", window))
		if r == "ok":
			return _log("open", {"window": window}, "ok")
	UiState.add_chat("system", "The %s window comes in a later phase." % window.capitalize())
	return _log("open", {"window": window}, "later")
