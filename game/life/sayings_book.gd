class_name SayingsBook
extends RefCounted
## Every little line the hub can say, loaded once from life/sayings.json and shared by all triggers
## (Claude, Oct 11, 2026). Use SayingsBook.shared().
##
## How a line is picked for a kind (see pick()):
##   1. a named event ("bump", "greet") or a meeting with another kind ("meets" -> "pet") uses that pool only;
##   2. the first visit of the day uses "first_visit" when the kind has one;
##   3. about 5% of the time (rare_chance) a "rare" line;
##   4. now and then (context_chance) a "day" or "night" line that fits the light;
##   5. otherwise the everyday "lines".
## Within a pool it never repeats any of the last few lines of that kind (history_size), so two terminals or
## two bots never echo each other.

const DEFAULT_PATH := "res://life/sayings.json"
const VISIT_PATH := "user://life_visits.cfg"

static var _shared: SayingsBook = null

var kinds: Dictionary = {}
var rare_chance: float = 0.05
var context_chance: float = 0.35
## How many recent lines of a kind are avoided (capped at pool size - 1, so a pool of 2 alternates).
var history_size: int = 3
## At most this many speech bubbles on screen at once, so the room never gets noisy.
var max_active_bubbles: int = 3
## Remember "first visit of the day" across game restarts (saved in user://life_visits.cfg).
var persist_visits: bool = true
var rng: RandomNumberGenerator = RandomNumberGenerator.new()
var active_bubbles: int = 0
var loaded_path: String = ""

var _history: Dictionary = {}   # kind -> Array of recent lines
var _visits: Dictionary = {}    # visit key -> "YYYY-MM-DD"
var _visits_loaded: bool = false


static func shared() -> SayingsBook:
	if _shared == null:
		_shared = SayingsBook.new()
		_shared.rng.randomize()
		_shared.load_file(DEFAULT_PATH)
	return _shared


## Swap in another book (a test book, or another language's file).
static func set_shared(book: SayingsBook) -> void:
	_shared = book


func load_file(path: String) -> bool:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("SayingsBook: can't open %s" % path)
		return false
	var parsed: Variant = JSON.parse_string(f.get_as_text())
	if not (parsed is Dictionary):
		push_error("SayingsBook: %s is not valid JSON" % path)
		return false
	var d: Dictionary = parsed
	var k: Variant = d.get("kinds", {})
	kinds = k if k is Dictionary else {}
	rare_chance = float(d.get("rare_chance", rare_chance))
	context_chance = float(d.get("context_chance", context_chance))
	loaded_path = path
	return true


func has_kind(kind: String) -> bool:
	return kinds.has(kind)


## The lines in one pool: lines(kind) is the everyday pool; lines(kind, "events", "bump") a named one.
func lines(kind: String, pool_name: String = "lines", sub: String = "") -> PackedStringArray:
	var entry: Variant = kinds.get(kind)
	if not (entry is Dictionary):
		return PackedStringArray()
	var p: Variant = (entry as Dictionary).get(pool_name)
	if sub != "":
		p = (p as Dictionary).get(sub) if p is Dictionary else null
	if p is Array:
		return PackedStringArray(p as Array)
	return PackedStringArray()


## Picks a line. context (all optional): "night" 0..1, "first_visit" bool, "meets" other kind, "event" name.
## Returns {"text": String, "pool": String, "rare": bool}; text is "" when there is nothing to say.
func pick(kind: String, context: Dictionary = {}) -> Dictionary:
	var event := str(context.get("event", ""))
	if event != "":
		return _result(kind, "events", event)
	var meets := str(context.get("meets", ""))
	if meets != "":
		return _result(kind, "meets", meets)
	if bool(context.get("first_visit", false)) and not lines(kind, "first_visit").is_empty():
		return _result(kind, "first_visit")
	if rng.randf() < rare_chance and not lines(kind, "rare").is_empty():
		return _result(kind, "rare")
	var night := float(context.get("night", -1.0))
	if night >= 0.0 and rng.randf() < context_chance:
		var when := "night" if night >= 0.6 else ("day" if night <= 0.4 else "")
		if when != "" and not lines(kind, when).is_empty():
			return _result(kind, when)
	return _result(kind, "lines")


func _result(kind: String, pool_name: String, sub: String = "") -> Dictionary:
	var text := choose(kind, lines(kind, pool_name, sub))
	var label := pool_name if sub == "" else "%s/%s" % [pool_name, sub]
	return {"text": text, "pool": label, "rare": pool_name == "rare"}


## Random line from `pool`, skipping the last few said by this kind.
func choose(kind: String, pool: PackedStringArray) -> String:
	if pool.is_empty():
		return ""
	var recent: Array = _history.get(kind, [])
	var keep := mini(history_size, pool.size() - 1)
	var avoid: Array = recent.slice(maxi(recent.size() - keep, 0)) if keep > 0 else []
	var options := PackedStringArray()
	for s: String in pool:
		if not avoid.has(s):
			options.append(s)
	if options.is_empty():
		options = pool
	var text := options[rng.randi_range(0, options.size() - 1)]
	recent.append(text)
	while recent.size() > maxi(history_size, 1):
		recent.pop_front()
	_history[kind] = recent
	return text


## The last line said by a kind ("" if none yet).
func last_said(kind: String) -> String:
	var recent: Array = _history.get(kind, [])
	return str(recent.back()) if not recent.is_empty() else ""


## True the first time `key` asks on a given day (local date); remembers the day.
func first_visit_today(key: String) -> bool:
	_load_visits()
	var k := key.md5_text()   # node paths have characters a config file key can't hold
	var today := Time.get_date_string_from_system()
	if str(_visits.get(k, "")) == today:
		return false
	_visits[k] = today
	_save_visits()
	return true


## Forget every visit (tests, or a "new day" debug key).
func reset_visits() -> void:
	_visits.clear()
	_visits_loaded = true


func reset_history() -> void:
	_history.clear()


## Bubble budget: a trigger asks before showing a bubble and gives it back when the bubble is gone.
func claim_bubble() -> bool:
	if active_bubbles >= max_active_bubbles:
		return false
	active_bubbles += 1
	return true


func release_bubble() -> void:
	active_bubbles = maxi(active_bubbles - 1, 0)


func _load_visits() -> void:
	if _visits_loaded:
		return
	_visits_loaded = true
	if not persist_visits:
		return
	var cfg := ConfigFile.new()
	if cfg.load(VISIT_PATH) != OK:
		return
	for key: String in cfg.get_section_keys("visits") if cfg.has_section("visits") else PackedStringArray():
		_visits[key] = str(cfg.get_value("visits", key, ""))


func _save_visits() -> void:
	if not persist_visits:
		return
	var cfg := ConfigFile.new()
	for key: String in _visits:
		cfg.set_value("visits", key, _visits[key])
	cfg.save(VISIT_PATH)
