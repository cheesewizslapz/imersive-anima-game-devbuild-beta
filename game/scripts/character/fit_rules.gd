extends RefCounted
## Armour fit rules, first chunk (skills helper, Oct 12, 2026; Tyler's decisions in the lead's EXTRAS, shapes from the
## fit research REPORT section 3). Data and filter only, no 3D.
## Characters: each body record (data/characters/<body>.json) has fit = {cut: fem | masc | neutral (locked per
## character), body_plan: slim | heavy | tailed | squat | giant, has: [tail, horns, claws, ...], class: a soft word}.
## Items (data/gear/items.json): fit = {cuts: [...] (empty = one art for all; "neutral" fits everyone), plans: [...]
## (empty = all), needs: [...], avoids: [...], class: [...], exclusive_to: a body id or roster uid}; the item's
## `appearance` id is a separate field from its id.
## reason() gives "" when the character can wear the piece, otherwise a one-line reason ("masc cut", "needs a clawed
## version", "for Valka"). Class never forbids: it only sorts (class_match) and favours drops.

const Gear := preload("res://scripts/character/gear.gd")
const PLANS: Array[String] = ["slim", "heavy", "tailed", "squat", "giant"]
const CUTS: Array[String] = ["fem", "masc", "neutral"]


static func _json(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


## The fit block of a body (cut, body_plan, has, class) with safe defaults.
static func body_fit(body: String) -> Dictionary:
	var rec := _json("res://data/characters/%s.json" % body)
	var f: Dictionary = rec.get("fit", {}) if rec.get("fit") is Dictionary else {}
	return {"cut": str(f.get("cut", "neutral")) if CUTS.has(str(f.get("cut", ""))) else "neutral",
		"body_plan": str(f.get("body_plan", "slim")), "has": (f.get("has", []) as Array) if f.get("has") is Array else [],
		"class": str(f.get("class", "")), "body": body}


static func item_fit(item_id: String) -> Dictionary:
	var it := Gear.item(item_id)
	return it.get("fit", {}) if it.get("fit") is Dictionary else {}


static func appearance(item_id: String) -> String:
	var a := str(Gear.item(item_id).get("appearance", ""))
	return a if a != "" else item_id


## "" when a character with this fit can wear the piece; otherwise why not (one line). `names` maps body ids and roster
## uids to character names (for "for Valka").
static func reason(item_id: String, cf: Dictionary, uid: String = "", names: Dictionary = {}) -> String:
	var f := item_fit(item_id)
	var ex := str(f.get("exclusive_to", ""))
	if ex != "" and ex != str(cf.get("body", "")) and ex != uid:
		return "for %s" % str(names.get(ex, ex.capitalize()))
	var cuts: Array = f.get("cuts", []) if f.get("cuts") is Array else []
	if not cuts.is_empty() and not cuts.has("neutral") and not cuts.has(str(cf.get("cut", "neutral"))):
		return "%s cut" % str(cuts[0])
	var plans: Array = f.get("plans", []) if f.get("plans") is Array else []
	if not plans.is_empty() and not plans.has(str(cf.get("body_plan", ""))):
		return "doesn't fit a %s body yet" % str(cf.get("body_plan", ""))
	var has: Array = cf.get("has", [])
	for a: Variant in f.get("avoids", []):
		if has.has(str(a)):
			return "needs a %s version" % _feature_word(str(a))
	for n: Variant in f.get("needs", []):
		if not has.has(str(n)):
			return "needs a body with %s" % str(n)
	return ""


static func _feature_word(feature: String) -> String:
	return {"claws": "clawed", "horns": "horned", "tail": "tailed", "wings": "winged"}.get(feature, feature)


## True when the piece's class list holds the character's class (sorts the Gear list; never a lock).
static func class_match(item_id: String, cf: Dictionary) -> bool:
	var cl: Array = item_fit(item_id).get("class", []) if item_fit(item_id).get("class") is Array else []
	return not cl.is_empty() and cl.has(str(cf.get("class", "")))


## The roster character (other than `except_uid`) who can wear the piece first: {"uid", "name"} or {}.
static func wearer(item_id: String, roster: Node, except_uid: String) -> Dictionary:
	if roster == null:
		return {}
	var names := name_map(roster)
	for c: Dictionary in roster.get("characters"):
		if str(c["uid"]) == except_uid:
			continue
		if reason(item_id, body_fit(str(c["body"])), str(c["uid"]), names) == "":
			return {"uid": str(c["uid"]), "name": str(c["name"])}
	return {}


static func name_map(roster: Node) -> Dictionary:
	var out := {}
	if roster == null:
		return out
	for c: Dictionary in roster.get("characters"):
		out[str(c["uid"])] = str(c["name"])
		if not out.has(str(c["body"])):
			out[str(c["body"])] = str(c["name"])
	return out


## The active character's fit (from its body).
static func active_fit(roster: Node) -> Dictionary:
	if roster == null:
		return body_fit("")
	var c: Dictionary = roster.call("active")
	return body_fit(str(c.get("body", "")))
