extends SceneTree
## Class combat test (build-1-40 B5, 2026-10-20). Suite job "class_combat", prefix CLASSCOMBAT, tier core.
##   python -I tests/run_suite.py --job class_combat
## Part A (no world; a stand-in caster and training targets that follow the combat contract):
##   every class CL01-CL07 at class levels 1, 10, 20 and 40 (changed free in between) learns every tree node open at
##   that level with its class points, then executes every unlocked technique against a training target:
##   - health and attack rating match canon class_level_book; points = one per even level; locked rows are refused
##   - the cost is paid once (plus the canon on-hit gain), the cooldown deadline is cooldown_s after commit, a second
##     use after the GCD is refused "cooldown", a short resource is refused "resource"
##   - damage, heals and shields equal attack rating x coefficient (x the documented per-hit share), and every hit
##     a training target receives is a campaign-authority event (no legacy damage path)
##   plus: GCD 1.5 s with the 0.15 s input queue, an aura's effect and toggle, the Aftershock prime, the reactive
##   counters, Seed of Return, Flow recovery, trainers and the paid class change (fee, refund, Campaign record),
##   the level cap 40, legacy abilities locked and the class bar.
## Part B (the hub through the real Loader): the player's F and R inputs, a direct _strike, the V and X keys deal
##   nothing; key 1 runs the class technique through the bar (one campaign hit); take_hit passes through the
##   authority (Iron Guard 45% frontal); the auto-attack repeats Measured Blow; max health follows level 40.
## Autoloads are reached through root.get_node (this file compiles before they exist).

const DIR := "user://classcombat_test"
const OURS: Array[String] = ["scripts/campaign/combat_authority.gd", "scripts/skills/adventure_skills.gd",
	"scripts/combat/player_combat.gd", "tests/campaign/test_class_combat.gd"]
const LEVELS: Array[int] = [1, 10, 20, 40]
const CLASSES: Array[String] = ["CL01", "CL02", "CL03", "CL04", "CL05", "CL06", "CL07"]
const BOOK := "res://data/canon/class_level_book.json"
const CATALOG := "res://data/campaign/catalog/class_abilities.json"
## Canon on-hit resource gains (class_abilities effect text).
const GAIN := {"CL01_A01": 12.0, "CL02_A01": 10.0, "CL03_A01": 10.0, "CL04_A01": 10.0, "CL05_A01": 12.0,
	"CL06_A01": 10.0, "CL07_A01": 10.0, "CL02_A13": 10.0, "CL03_A13": 25.0}
## PROVISIONAL per-hit shares (B5 report): Twin Fang is two half hits; over-time rows spread over 1 s ticks.
const SHARE := {"CL02_A01": 0.5, "CL03_A15": 0.25, "CL04_A08": 0.25, "CL06_A03": 0.2}

const CASTER_SRC := "extends Node3D\nvar hp: float = 100.0\nvar max_hp: float = 100.0\nfunc is_alive() -> bool:\n\treturn hp > 0.0\n"
const TARGET_SRC := "extends Node3D\nvar hp: float = 1000000.0\nvar max_hp: float = 1000000.0\nvar hit_radius: float = 0.5\nvar hits: Array = []\nfunc take_hit(hit: Dictionary) -> void:\n\thits.append(hit)\n\thp -= float(hit.get(\"amount\", 0.0))\nfunc is_alive() -> bool:\n\treturn hp > 0.0\n"
const SPOTS: Array[Vector3] = [Vector3(0, 0, -2), Vector3(0.7, 0, -2.3), Vector3(-0.7, 0, -2.3), Vector3(0, 0, -3.2), Vector3(0.4, 0, -4.0)]


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			# pre-existing untyped-loop warnings in player_combat / adventure_skills are not ours: warnings count only
			# for the new files, errors for all four
			if error_type == ERROR_TYPE_WARNING and not (f.contains("combat_authority") or f.contains("test_class_combat")):
				continue
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0
var au: Node
var ads: Node
var camp: Node
var caster: Node3D
var targets: Array[Node3D] = []
var book: Dictionary = {}       ## "CL01:10" -> class_level_book row
var cat: Dictionary = {}        ## ability id -> catalog row
var problems: PackedStringArray = PackedStringArray()


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("CLASSCOMBAT %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


## A per-technique problem (collected; each class/level combination prints one line).
func _want(ok: bool, what: String) -> void:
	if not ok:
		problems.append(what)


func _frames(n: int) -> void:
	for _i: int in n:
		await process_frame


static func _json(p: String) -> Variant:
	return JSON.parse_string(FileAccess.get_file_as_string(p)) if FileAccess.file_exists(p) else null


func _script(src: String) -> GDScript:
	var s := GDScript.new()
	s.source_code = src
	s.reload()
	return s


func _near(a: float, b: float, tol: float = 0.01) -> bool:
	return absf(a - b) <= tol * maxf(1.0, absf(b))


func _reset() -> void:
	au.call("advance", 61000)   # every cooldown (max 45 s), status, field and summon has run out
	au.call("clear_transient")
	caster.global_position = Vector3.ZERO
	caster.rotation = Vector3.ZERO
	caster.set("max_hp", float(au.call("max_health", -1)))
	caster.set("hp", float(au.call("max_health", -1)) * 0.5)
	for i: int in targets.size():
		var t := targets[i]
		t.global_position = SPOTS[i]
		t.set("hp", 1000000.0)
		(t.get("hits") as Array).clear()
		t.set_meta(&"campaign_status", {})
	au.call("set_resource", 50.0)


func _all_hits() -> Array:
	var out: Array = []
	for t: Node3D in targets:
		out.append_array(t.get("hits") as Array)
	return out


func _first_hit(ability_id: String) -> Dictionary:
	for t: Node3D in targets:
		for h: Dictionary in t.get("hits"):
			if str(h.get("ability", "")) == ability_id:
				return h
	return {}


func _events(cast: String, kind: String) -> Array:
	var out: Array = []
	for e: Dictionary in au.get("events"):
		if str(e["cast"]).begins_with(cast) and str(e["kind"]) == kind:
			out.append(e)
	return out


## Executes one technique against the training targets and checks cost, cooldown and damage scale.
func _exercise(id: String, _lv: int) -> void:
	var row: Dictionary = cat[id]
	var sp: Dictionary = au.call("runner", id)
	var typ := str(sp.get("t", ""))
	var cost := float(row.get("cost", 0))
	var cd_ms := int(round(float(row.get("cooldown_s", 0)) * 1000.0))
	var coef := float(row.get("coefficient", 0.0))
	var atk := float(au.call("attack_rating", -1))
	var mode := str((row.get("targeting", {}) as Dictionary).get("mode", ""))
	_reset()
	if cost > 0.0:
		au.call("set_resource", cost - 1.0)
		_want(str(au.call("can_use", id, targets[0])) == "resource", "%s short resource not refused (%s)" % [id, str(au.call("can_use", id, targets[0]))])
		au.call("set_resource", 50.0)
	var tgt: Node3D = null if mode == "friendly" else targets[0]
	var hp0 := float(caster.get("hp"))
	var t0 := int(au.call("now_ms"))
	var r: Dictionary = au.call("use", id, tgt)
	if not bool(r.get("ok", false)):
		_want(false, "%s refused: %s" % [id, str(r.get("reason", ""))])
		return
	var cast := str(r.get("cast", ""))
	var channel := float(sp.get("channel", 0.0))
	# delayed effects (channels, ticks, the sentry): step the clock until the first one lands (at most 3 s)
	var hot := str(sp.get("field", "")) == "hot"
	var wait_hit := coef > 0.0 and typ in ["strike", "multi", "cone", "line", "ground", "charge", "dash", "summon"] and not hot
	var wait_heal := coef > 0.0 and ((typ == "heal" and not bool(sp.get("seed", false))) or hot)
	for _s: int in 7:
		var have := (not wait_hit or not _first_hit(id).is_empty()) and (not wait_heal or not _events(cast, "heal").is_empty()) \
			and (channel <= 0.0 or str(au.call("channeling")) == "")
		if have:
			break
		au.call("advance", 500)
	# cost (paid once, plus the canon on-hit gain)
	var want_res := 50.0 - cost + float(GAIN.get(id, 0.0))
	_want(_near(float(au.call("resource")), want_res, 0.001), "%s resource %.2f, want %.2f" % [id, float(au.call("resource")), want_res])
	# cooldown deadline from commit
	if channel > 0.0:
		var ra := int(au.call("ready_at", id))
		var want_ra := t0 + int(channel * 1000.0) + cd_ms
		_want(cd_ms == 0 or absi(ra - want_ra) <= 600, "%s channel cooldown ready %d, want ~%d" % [id, ra - t0, want_ra - t0])
	elif cd_ms > 0:
		_want(int(r["ready_at_ms"]) - int(r["commit_ms"]) == cd_ms, "%s cooldown %d ms, want %d" % [id, int(r["ready_at_ms"]) - int(r["commit_ms"]), cd_ms])
	else:
		_want(int(au.call("ready_at", id)) == 0, "%s has a cooldown, want none" % id)
	# effect scale
	var share := float(SHARE.get(id, 1.0))
	if typ == "aura":
		_want(str(au.call("aura")) == id, "%s aura not selected" % id)
		au.call("use", id, null)
		_want(str(au.call("aura")) == "", "%s aura not toggled off" % id)
	elif typ == "reactive":
		var left := float(au.call("incoming", {"amount": 10.0, "source": targets[0], "kind": "melee"}, 10.0))
		var h := _first_hit(id)
		_want(left == 0.0 and not h.is_empty() and _near(float(h.get("amount", 0.0)), atk * coef), "%s counter: took %.1f, hit %s, want %.2f" % [id, left, str(h.get("amount", "none")), atk * coef])
	elif typ == "prime":
		au.call("advance", 1600)
		var r2: Dictionary = au.call("use", str(sp["primes"]), targets[0])
		au.call("advance", 1100)
		var h := _first_hit(id)
		_want(bool(r2.get("ok", false)) and not h.is_empty() and _near(float(h.get("amount", 0.0)), atk * coef), "%s second pulse %s, want %.2f" % [id, str(h.get("amount", "none")), atk * coef])
	elif bool(sp.get("seed", false)):
		var big := float(au.call("max_health", -1)) * 0.2
		au.call("incoming", {"amount": big, "source": targets[0], "kind": "melee"}, big)
		au.call("advance", 50)
		var hs := _events(cast, "heal")
		_want(not hs.is_empty() and _near(float((hs[0] as Dictionary)["amount"]), atk * coef), "%s seed heal %s, want %.2f" % [id, str(hs), atk * coef])
	elif typ in ["shield", "rescue"]:
		var sh := float(au.call("shield_total", caster))
		_want(_near(sh, atk * coef), "%s shield %.2f, want %.2f" % [id, sh, atk * coef])
	elif wait_heal:
		var gained := float(caster.get("hp")) - hp0
		_want(_near(gained, atk * coef * share), "%s healed %.2f, want %.2f" % [id, gained, atk * coef * share])
	elif wait_hit:
		var h := _first_hit(id)
		_want(not h.is_empty() and _near(float(h.get("amount", 0.0)), atk * coef * share), "%s hit %s, want %.2f" % [id, str(h.get("amount", "none")), atk * coef * share])
		if bool(sp.get("heal_lowest", false)):
			_want(not _events(cast, "heal").is_empty(), "%s healed nobody" % id)
	else:   # a technique with no damage: an effect happened and nobody was hurt
		_want(_all_hits().is_empty() and not (r.get("events", []) as Array).is_empty(), "%s (coefficient %.1f) hits %d, events %d" % [id, coef, _all_hits().size(), (r.get("events", []) as Array).size()])
	# no legacy damage path: every hit any training target took is a campaign-authority event
	for h: Dictionary in _all_hits():
		_want(h.has("campaign_event") and str(h.get("kind", "")) == "ability", "%s a hit without a campaign event: %s" % [id, str(h)])
	# a second use after the GCD is refused while the cooldown runs
	if cd_ms > 0:
		au.call("advance", 1600)
		_want(str(au.call("can_use", id, tgt)) == "cooldown", "%s second use: %s, want cooldown" % [id, str(au.call("can_use", id, tgt))])


func _run() -> void:
	await process_frame
	var roster := root.get_node("CharacterRoster")
	var saves := root.get_node("SaveManager")
	var inv := root.get_node("Inventory")
	ads = root.get_node("AdventureSkills")
	camp = root.get_node_or_null("Campaign")
	var eco := root.get_node("Economy")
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
	for r: Variant in _json(BOOK):
		var d: Dictionary = r
		book["%s:%d" % [str(d["class_id"]), int(d["level"])]] = d
	for a: Variant in (_json(CATALOG) as Dictionary)["abilities"]:
		cat[str((a as Dictionary)["id"])] = a

	var legacy_open := int(ads.call("level", "magic")) >= int((ads.call("ability", "tide_bolt") as Dictionary).get("unlock_level", 1))
	_check(not bool(camp.call("is_active")) and bool(ads.call("is_unlocked", "tide_bolt")) == legacy_open, "outside an adventure the legacy abilities follow their skill levels as before",
		"tide_bolt unlocked %s" % str(ads.call("is_unlocked", "tide_bolt")))
	var cr: Dictionary = camp.call("create_profile", {"name": "Class Tester", "body": "warrior_orange"})
	await _frames(3)
	var uid := str(cr.get("uid", ""))
	_check(bool(cr.get("ok", false)) and bool(camp.call("is_active")) and str(au.call("class_id")) == "CL01", "a new adventure is a level-1 Warrior", str(cr))
	var missing: PackedStringArray = PackedStringArray()
	for id: String in cat.keys():
		if (au.call("runner", id) as Dictionary).is_empty():
			missing.append(id)
	_check(cat.size() == 98 and missing.is_empty(), "every one of the 98 catalog techniques has a runner", "%d rows, missing %s" % [cat.size(), str(missing)])
	_check(not bool(ads.call("is_unlocked", "tide_bolt")) and not bool(ads.call("is_unlocked", "wind_shot")) and bool(ads.call("is_unlocked", "CL01_A01"))
		and str(((ads.call("ability", "CL01_A01") as Dictionary).get("does", {}) as Dictionary).get("kind", "")) == "move",
		"in an adventure the legacy V/X abilities are locked and the class technique is a bar ability")
	var slots: Array = ads.call("bar_slots", -1)
	_check(slots[0] is Dictionary and str((slots[0] as Dictionary).get("id", "")) == "CL01_A01" and slots[1] == null,
		"bar set 1 holds the class techniques, not the legacy body kit", str(slots.slice(0, 3)))

	# the arena: a stand-in caster facing -Z and five training targets in front of it
	var arena := Node3D.new()
	arena.name = "ClassArena"
	root.add_child(arena)
	caster = Node3D.new()
	caster.name = "Caster"
	caster.set_script(_script(CASTER_SRC))
	arena.add_child(caster)
	var tscript := _script(TARGET_SRC)
	for i: int in SPOTS.size():
		var t := Node3D.new()
		t.name = "Training%d" % i
		t.set_script(tscript)
		t.add_to_group(&"combat_target")
		arena.add_child(t)
		targets.append(t)
	au.set("caster", caster)
	au.set("regen_scale", 0.0)

	var done := 0
	for lv: int in LEVELS:
		var need := int(camp.call("class_xp_for_level", lv)) - int(ads.call("class_xp", uid))
		if need > 0:
			ads.call("add_class_xp", need, "classcombat:level:%d" % lv, uid)
		_check(int(ads.call("class_level", uid)) == lv, "class level %d reached" % lv, "level %d" % int(ads.call("class_level", uid)))
		for cid: String in CLASSES:
			problems = PackedStringArray()
			if str(au.call("class_id")) != cid:
				var ch: Dictionary = au.call("change_class", cid, "", {"free": true})
				_want(bool(ch.get("ok", false)), "class change to %s: %s" % [cid, str(ch)])
			var info: Dictionary = au.call("class_info", "")
			_want(str(au.call("resource_name")) == str(info.get("resource", "?")), "resource name")
			var brow: Dictionary = book.get("%s:%d" % [cid, lv], {})
			_want(_near(float(au.call("max_health", -1)), float(brow.get("base_max_health", -1))) and _near(float(au.call("attack_rating", -1)), float(brow.get("base_attack_rating", -1))),
				"health %.0f / attack %.0f, canon %s / %s" % [float(au.call("max_health", -1)), float(au.call("attack_rating", -1)), str(brow.get("base_max_health")), str(brow.get("base_attack_rating"))])
			_want(int(au.call("points_total", -1)) == int(brow.get("points_earned", -1)), "points %d, canon %s" % [int(au.call("points_total", -1)), str(brow.get("points_earned"))])
			var unlocked: Array[String] = au.call("unlocked_abilities")
			for id: Variant in info.get("abilities", []):
				var row: Dictionary = cat[str(id)]
				if int(row["level"]) > lv:
					_want(str(au.call("can_use", str(id), targets[0])) == "locked", "%s above level %d not locked" % [str(id), lv])
					if str(row["kind"]) == "tree":
						_want(str((au.call("learn", str(id)) as Dictionary).get("reason", "")) == "level", "%s learned above its level" % str(id))
				elif str(row["kind"]) == "tree":
					var l: Dictionary = au.call("learn", str(id))
					_want(bool(l.get("ok", false)), "%s learn: %s" % [str(id), str(l)])
			for id: String in unlocked:
				_exercise(id, lv)
				done += 1
			var known: Array[String] = au.call("known_abilities")
			_check(problems.is_empty() and known.size() == unlocked.size(), "%s level %d: %d techniques execute with canon cost, cooldown and scale" % [cid, lv, unlocked.size()],
				"; ".join(problems) + (" known %d" % known.size()))
		if lv == 10:
			_trainer_checks(uid, eco)
		if lv == 20:
			_gcd_and_aura_checks()
	var expect := 0
	for lv: int in LEVELS:
		for id: String in cat.keys():
			expect += 1 if int((cat[id] as Dictionary)["level"]) <= lv else 0
	_check(done == expect, "every unlocked technique of every class was exercised at levels 1, 10, 20 and 40", "%d of %d" % [done, expect])
	# level cap 40
	ads.call("add_class_xp", 200000, "classcombat:past-cap", uid)
	_check(int(ads.call("class_level", uid)) == 40 and int(ads.call("class_cap")) == 40, "class levels stop at 40", "level %d, cap %d" % [int(ads.call("class_level", uid)), int(ads.call("class_cap"))])
	# Flow recovers by itself (PROVISIONAL 4 per second); the others do not
	au.call("change_class", "CL03", "", {"free": true})
	_check(_near(float(au.call("resource")), 100.0), "Flow starts full", str(au.call("resource")))
	au.call("set_resource", 0.0)
	au.set("regen_scale", 1.0)
	au.call("advance", 1000)
	var flow := float(au.call("resource"))
	au.call("change_class", "CL01", "", {"free": true})
	_check(flow > 3.5 and flow < 4.6 and _near(float(au.call("resource")), 0.0), "Flow recovers over time; Resolve starts at 0", "flow %.2f, resolve %.2f" % [flow, float(au.call("resource"))])
	au.set("regen_scale", 0.0)
	au.set("caster", null)
	arena.queue_free()
	await _frames(2)
	await _hub_checks(cr)
	_end()


func _trainer_checks(uid: String, eco: Node) -> void:
	var trs: Array = au.call("trainers")
	var mapped := 0
	for t: Dictionary in trs:
		mapped += 1 if CLASSES.has(str(t.get("class_id", ""))) else 0
	_check(trs.size() == 7 and mapped == 7, "seven trainers, one per class (vendors_campaign.trainers)", "%d / %d" % [trs.size(), mapped])
	var fee := int(au.call("class_change_fee", -1))
	_check(fee == (20 + 2 * 10) * 10000, "the class change fee at level 10 is 40 gold", str(fee))
	var r0: Dictionary = au.call("change_class", "CL01", "TRAINER01", {})
	var r1: Dictionary = au.call("change_class", "CL01", "TRAINER02", {})
	_check(str(r0.get("reason", "")) == "copper" and str(r1.get("reason", "")) == "wrong_trainer" and str(au.call("class_id")) == "CL07",
		"no switch without the fee or at the wrong trainer", "%s / %s" % [str(r0.get("reason")), str(r1.get("reason"))])
	eco.call("add_copper", "classcombat:fee", fee, uid)
	var rev := int(camp.call("revision"))
	var r2: Dictionary = au.call("change_class", "CL01", "TRAINER01", {})
	_check(bool(r2.get("ok", false)) and int(eco.call("copper", uid)) == 0 and str(au.call("class_id")) == "CL01" and int(au.call("points_spent")) == 0
		and int(ads.call("class_level", uid)) == 10 and str((camp.get("state") as Dictionary).get("class_id", "")) == "CL01" and int(camp.call("revision")) == rev + 1
		and bool(r2.get("recorded", false)),
		"the trainer switch pays 40 gold once, keeps level 10, refunds every point and is recorded by the campaign", str(r2))


func _gcd_and_aura_checks() -> void:
	if str(au.call("class_id")) != "CL01":
		au.call("change_class", "CL01", "", {"free": true})
	for id: String in ["CL01_A08", "CL01_A09", "CL01_A10", "CL01_A11", "CL01_A12", "CL01_A21"]:
		au.call("learn", id)
	_reset()
	var atk := float(au.call("attack_rating", -1))
	var a: Dictionary = au.call("use", "CL01_A01", targets[0])
	var b: Dictionary = au.call("use", "CL01_A01", targets[0])
	au.call("advance", 1360)
	var c: Dictionary = au.call("use", "CL01_A01", targets[0])
	var hits_before := (targets[0].get("hits") as Array).size()
	au.call("advance", 200)
	var hits_after := (targets[0].get("hits") as Array).size()
	_check(bool(a.get("ok", false)) and str(b.get("reason", "")) == "gcd" and bool(c.get("queued", false)) and hits_before == 1 and hits_after == 2,
		"the 1.5 s GCD refuses a repeat, and a press in its last 0.15 s is queued and fires when it ends",
		"%s / %s / %s, hits %d then %d" % [str(a.get("ok")), str(b.get("reason")), str(c.get("queued")), hits_before, hits_after])
	_reset()
	au.call("use", "CL01_A21", null)
	au.call("use", "CL01_A01", targets[0])
	var h := _first_hit("CL01_A01")
	au.call("use", "CL01_A21", null)
	_check(_near(float(h.get("amount", 0.0)), atk * 1.04) and str(au.call("aura")) == "", "Marchers Resolve adds 4% outgoing damage while selected and toggles off",
		"%s, want %.2f" % [str(h.get("amount", "none")), atk * 1.04])
	au.call("change_class", "CL02", "", {"free": true})
	au.call("learn", "CL02_A21")
	_reset()
	au.call("set_resource", 100.0)
	au.call("use", "CL02_A21", null)
	var r: Dictionary = au.call("use", "CL02_A03", targets[0])
	au.call("use", "CL02_A21", null)
	_check(int(r.get("ready_at_ms", 0)) - int(r.get("commit_ms", 0)) == int(round(14000.0 / 1.03)), "Still Thread speeds cooldown recovery by 3%",
		str(int(r.get("ready_at_ms", 0)) - int(r.get("commit_ms", 0))))
	# Iron Guard frontal reduction and a shield absorbing first (stand-in caster)
	au.call("change_class", "CL01", "", {"free": true})
	_reset()
	au.call("use", "CL01_A02", null)
	var front := float(au.call("incoming", {"amount": 100.0, "source": targets[0], "kind": "melee"}, 100.0))
	targets[0].global_position = Vector3(0, 0, 2)
	var back := float(au.call("incoming", {"amount": 100.0, "source": targets[0], "kind": "melee"}, 100.0))
	_check(_near(front, 55.0) and _near(back, 100.0), "Iron Guard cuts frontal damage by 45% and not from behind", "%.1f / %.1f" % [front, back])


func _hub_checks(cr: Dictionary) -> void:
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(20)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	_check(ok_start and player != null and bool(camp.call("is_active")), "the adventure plays in the hub", str(cr.get("profile", "")))
	if player == null:
		return
	var cmb: Node = player.get_node_or_null(^"combat")
	var sk: Node = player.get_node_or_null(^"skills")
	var tries := 0
	while (cmb == null or sk == null or cmb.get("avatar") == null) and tries < 120:
		await process_frame
		tries += 1
		cmb = player.get_node_or_null(^"combat")
		sk = player.get_node_or_null(^"skills")
	if cmb == null or sk == null:
		_check(false, "the player has its combat and skills nodes")
		return
	if str(au.call("class_id")) != "CL01":
		au.call("change_class", "CL01", "", {"free": true})
	await _frames(2)
	_check(_near(float(cmb.get("max_hp")), 1036.0), "the player's maximum health follows class level 40 (canon 1036)", str(cmb.get("max_hp")))
	var fwd := -player.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var t := Node3D.new()
	t.name = "HubTraining"
	t.set_script(_script(TARGET_SRC))
	t.add_to_group(&"combat_target")
	player.get_parent().add_child(t)
	t.global_position = player.global_position + fwd * 2.0
	await _frames(2)
	var landed0 := int(cmb.get("hits_landed"))
	# 2026-10-24 (Tyler: "I couldn't attack"): F now runs the class auto-attack through the combat authority (canon
	# ch39), checked in quest_ui; only the legacy damage paths (R, a direct strike, V/X) must stay silent here
	for act: String in ["special"]:
		Input.action_press(act)
		await _frames(30)
		Input.action_release(act)
		await _frames(40)
	var struck := int(cmb.call("_strike", {}, 8.0, 360.0, 50.0, 0.0, 0.0, "light"))
	var fired0 := (sk.get("fired") as Array).size()
	for act: String in ["magic_bolt", "ranged_shot"]:
		var ev := InputEventAction.new()
		ev.action = act
		ev.pressed = true
		Input.parse_input_event(ev)
		await _frames(3)
		var up := InputEventAction.new()
		up.action = act
		up.pressed = false
		Input.parse_input_event(up)
		await _frames(3)
	_check((t.get("hits") as Array).is_empty() and int(cmb.get("hits_landed")) == landed0 and struck == 0 and (sk.get("fired") as Array).size() == fired0
		and not bool(sk.call("run_ability", "tide_bolt")) and not bool(sk.call("run_ability", "wind_shot")),
		"R, a direct legacy strike and the V/X keys deal no damage in an adventure (F is the class auto-attack)",
		"target hits %d, landed %d->%d, strike %d, fired %d->%d" % [(t.get("hits") as Array).size(), landed0, int(cmb.get("hits_landed")), struck, fired0, (sk.get("fired") as Array).size()])
	au.call("advance", 61000)
	au.call("clear_transient")
	if str(au.call("aura")) != "":
		au.call("use", str(au.call("aura")), null)
	sk.call("set_target", t)
	# key 1 = player_skills.run_slot(0) (headless the HUD action bar has no game bridge and keeps the key itself)
	var slot0: Variant = sk.call("slot", 0)
	var slot_id := str((slot0 as Dictionary).get("id", "")) if slot0 is Dictionary else "empty"
	var why := str(sk.call("blocked_reason", slot_id))
	var ran := bool(sk.call("run_slot", 0))
	await _frames(3)
	var hs: Array = t.get("hits")
	var first: Dictionary = hs[0] if not hs.is_empty() else {}
	_check(hs.size() == 1 and first.has("campaign_event") and _near(float(first.get("amount", 0.0)), 168.0) and int(cmb.get("hits_landed")) == landed0,
		"bar slot 1 (key 1) runs Measured Blow: one campaign hit at attack rating 168 x 1.0", "slot %s (%s), ran %s, hits %d, %s" % [slot_id, why, str(ran), hs.size(), str(first.get("amount", "none"))])
	au.call("advance", 1600)
	cmb.call("light")
	await _frames(2)
	_check((t.get("hits") as Array).size() == 2, "the auto-attack (combat.light) repeats Measured Blow through the authority", "hits %d" % (t.get("hits") as Array).size())
	cmb.set("_invuln_until", -1.0)
	cmb.set("hp", float(cmb.get("max_hp")))
	cmb.call("take_hit", {"amount": 100.0, "source": t, "dir": fwd})
	var plain := float(cmb.get("max_hp")) - float(cmb.get("hp"))
	cmb.set("hp", float(cmb.get("max_hp")))
	au.call("advance", 61000)
	au.call("set_resource", 50.0)
	var g: Dictionary = au.call("use", "CL01_A02", null)
	cmb.call("take_hit", {"amount": 100.0, "source": t, "dir": fwd})
	var guarded := float(cmb.get("max_hp")) - float(cmb.get("hp"))
	_check(_near(plain, 100.0) and bool(g.get("ok", false)) and _near(guarded, 55.0), "take_hit passes through the authority: no legacy defence, Iron Guard 45% frontal",
		"%.1f / %.1f" % [plain, guarded])
	t.queue_free()


func _end() -> void:
	await _frames(2)
	_check(catcher.ours.is_empty(), "no script warnings or errors from the class combat files", "\n".join(catcher.ours))
	print("CLASSCOMBAT RESULT %s (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
