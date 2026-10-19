extends RefCounted
## Sparring Grounds data (sparring helper, Oct 11, 2026): reads res://data/sparring/*.json once and hands out
## sections, so every number (health, damage, ranges, timings) lives in data files, never in code.
##   const SData := preload("res://scripts/sparring/sparring_data.gd");  SData.section("dummy")

const TARGETS := "res://data/sparring/targets.json"
const GROUNDS := "res://data/sparring/grounds.json"

static var _cache: Dictionary = {}


static func load_file(path: String) -> Dictionary:
	if _cache.has(path):
		return _cache[path]
	var out: Dictionary = {}
	if FileAccess.file_exists(path):
		var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
		if v is Dictionary:
			out = v
	if out.is_empty():
		push_warning("Sparring: could not read %s" % path)
	_cache[path] = out
	return out


## One section of targets.json (dummy, construct, brawler, health_bar), merged with a brawler kind if given.
static func section(name: String, kind: String = "") -> Dictionary:
	var all := load_file(TARGETS)
	var s: Dictionary = (all.get(name, {}) as Dictionary).duplicate(true)
	if kind != "" and s.has("kinds"):
		var k: Dictionary = (s["kinds"] as Dictionary).get(kind, {})
		for key: String in k:
			s[key] = k[key]
	s.erase("kinds")
	return s


static func grounds() -> Dictionary:
	return load_file(GROUNDS)


static func clear_cache() -> void:
	_cache.clear()


## A [min, max] pair or a single number from the data, as a random value in range.
static func pick(v: Variant, rng: RandomNumberGenerator) -> float:
	if v is Array and (v as Array).size() >= 2:
		return rng.randf_range(float(v[0]), float(v[1]))
	return float(v)


static func colour(v: Variant, fallback: Color) -> Color:
	if v is String and Color.html_is_valid(v):
		return Color.html(v)
	return fallback
