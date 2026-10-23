extends RefCounted
## Canon creature adapter (build-1-40 B4, 2026-10-20, PROVISIONAL). Static helpers only (preload it; no instance).
## Turns a canon actor id into the kind dictionary AmbientMonster.setup reads (the keys of data/life/monsters.json):
##   CR001, CR021 ...           -> the species row of res://data/campaign/catalog/creatures_campaign.json
##   cr001_ruvashi, w01_tervuun -> that catalog kind as it is
##   HUM_*, PROV_*, ENEMY_*     -> a humanoid row of res://data/campaign/humanoid_enemies.json (aliases resolved)
## at any level (canon formulas: health = round((100 + 24*(L-1)) * health multiplier), move damage =
## (12 + 4*(L-1)) * attack multiplier * coefficient), and applies the damage scale below.
##
## Damage scale (PROVISIONAL, logged in DECISION-LOG / OPEN-QUESTIONS by the B4 report). Canon creature damage uses the
## player's own attack formula, so a level-10 Ruvashi hits for 46.1 (Testing Strike) every 1.6 s while it has twice a
## level-10 player's health (632 vs 316). Fought alone with the level-1 signature technique (1.5 s GCD, attack rating
## 12 + 4*(L-1)), that Ruvashi deals about 180% of the player's maximum health before it falls: an ordinary even-level
## animal would kill the player every time. Canon's only explicit ordinary fight, OPEN_ENCOUNTER_SCAVENGERS (level 3,
## 89 HP, basic hit 10 every 2.8 s), costs a level-3 player about 16% of maximum health per member. The adapter keeps
## canon health and every canon timing, and multiplies canon formula damage by one global factor so the catalog's
## ordinary species costs what the canon opening fight costs:
##   cost(kind, L) = (hp / (attack(L) / GCD)) * (damage / attack cycle) / max_health(L)
##   damage_scale  = cost(OPEN_ENCOUNTER_SCAVENGERS) / cost(CR001 species)          (about 0.089)
## Kinds with explicitly authored canon numbers (the opening encounter variant) are not scaled. Tougher kinds keep their
## relative danger: a health multiplier 8 creature costs about 4x an ordinary one, a dungeon boss about 5x.

const CATALOG := "res://data/campaign/catalog/creatures_campaign.json"
const HUMANOIDS := "res://data/campaign/humanoid_enemies.json"
const OPENING := "res://data/canon/opening_build_encounters.json"
const BINDINGS := "res://data/campaign/asset_bindings.json"

## Canon class_level_book (the same numbers combat_authority.gd uses).
const HP_BASE := 100.0
const HP_PER_LEVEL := 24.0
const ATTACK_BASE := 12.0
const ATTACK_PER_LEVEL := 4.0
const GCD_S := 1.5
## Fallbacks when the data is missing (the canon numbers of OPEN_ENCOUNTER_SCAVENGERS and the CR001 species row).
const OPEN_FALLBACK := {"level": 3, "hp": 89.0, "hit": 10.0, "interval": 2.8}
## Variants whose numbers canon authored explicitly: never rescaled.
const EXPLICIT_VARIANTS: Array[String] = ["opening_encounter"]
## Canon kill XP (ch20 "Class XP and income budget"): an equal-level hostile grants round(class_xp_to_next / 35) per
## participant; an elite twice and a named boss five times that; more than ten levels below a quarter; more than ten
## above at most 120%.
const KILL_XP_DIVISOR := 35.0
const KILL_RANK_MULT := {"ordinary": 1.0, "elite": 2.0, "boss": 5.0}
const KILL_LOW_MULT := 0.25
const KILL_HIGH_CAP := 1.2
## Catalog variants that are named bosses.
const BOSS_VARIANTS: Array[String] = ["wilderness_boss", "dungeon_boss"]
## PROVISIONAL humanoid body numbers (canon gives humanoid enemies no body row).
const HUMANOID_BODY := {"temper": "aggressive", "size": "medium", "hit_radius": 0.6, "notice_m": 18.0, "lose_m": 32.0,
	"roar_s": 0.8, "speed_walk": 1.4, "speed_chase": 4.6, "cone_deg": 80.0, "knockback": 3.0, "stagger": 0.3,
	"stagger_s": 0.4, "chase_leash_m": 30.0, "bar_y": 2.3}

static var _catalog: Dictionary = {}
static var _humanoids: Dictionary = {}
static var _bindings: Dictionary = {}
static var _scale: float = -1.0
static var _anchor: float = -1.0


static func _json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


static func catalog() -> Dictionary:
	if _catalog.is_empty():
		_catalog = _json(CATALOG)
	return _catalog


static func kinds() -> Dictionary:
	var k: Variant = catalog().get("kinds")
	return k if k is Dictionary else {}


static func humanoids() -> Dictionary:
	if _humanoids.is_empty():
		_humanoids = _json(HUMANOIDS)
	return _humanoids


## Clears the caches (tests that change data files).
static func reload() -> void:
	_catalog = {}
	_humanoids = {}
	_bindings = {}
	_scale = -1.0
	_anchor = -1.0


# --- canon formulas --------------------------------------------------------------------------------------------------

static func player_max_health(level: int) -> float:
	return HP_BASE + HP_PER_LEVEL * float(maxi(level, 1) - 1)


static func attack_rating(level: int) -> float:
	return ATTACK_BASE + ATTACK_PER_LEVEL * float(maxi(level, 1) - 1)


## Class XP from level L to L+1 (canon ch01 line 17).
static func class_step(level: int) -> int:
	var l := float(maxi(level, 1))
	return roundi(180.0 + 35.0 * l + 4.0 * l * l)


## Seconds between two attacks of a kind as AmbientMonster runs it (wind-up then recovery; one damaging move).
static func attack_cycle(cfg: Dictionary) -> float:
	return maxf(float(cfg.get("windup_s", 0.8)) + float(cfg.get("recover_s", 1.0)), 0.1)


## Share of an even-level player's maximum health one creature deals while the player kills it alone with the level-1
## signature technique (no defence, no movement): the number the damage scale is tuned on.
static func fight_cost(cfg: Dictionary, player_level: int = -1) -> float:
	var lv := player_level if player_level > 0 else int(cfg.get("level", 1))
	var ttk := float(cfg.get("hp", 100.0)) / (attack_rating(lv) / GCD_S)
	return ttk * (float(cfg.get("damage", 0.0)) / attack_cycle(cfg)) / player_max_health(lv)


## The canon anchor: what one OPEN_ENCOUNTER_SCAVENGERS member costs a level-3 player (about 0.16).
static func anchor_cost() -> float:
	if _anchor >= 0.0:
		return _anchor
	var lv := int(OPEN_FALLBACK["level"])
	var hp := float(OPEN_FALLBACK["hp"])
	var hit := float(OPEN_FALLBACK["hit"])
	var interval := float(OPEN_FALLBACK["interval"])
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(OPENING)) if FileAccess.file_exists(OPENING) else null
	if v is Array:
		for row: Variant in v:
			if row is Dictionary and str((row as Dictionary).get("id", "")) == "OPEN_ENCOUNTER_SCAVENGERS":
				var r: Dictionary = row
				lv = int(r.get("level", lv))
				hit = float(r.get("basic_hit_damage", hit))
				interval = float(r.get("attack_interval_seconds", interval))
	var ok: Dictionary = kinds().get("cr001_open_scavenger", {}) if kinds().get("cr001_open_scavenger") is Dictionary else {}
	hp = float(ok.get("hp", hp))
	var ttk := hp / (attack_rating(lv) / GCD_S)
	_anchor = ttk * (hit / interval) / player_max_health(lv)
	return _anchor


## The one global factor on canon formula damage (see the header). 1.0 when the data needed is missing.
static func damage_scale() -> float:
	if _scale >= 0.0:
		return _scale
	var ref: Dictionary = kinds().get("cr001_ruvashi", {}) if kinds().get("cr001_ruvashi") is Dictionary else {}
	var unscaled := fight_cost(ref) if not ref.is_empty() else 0.0
	_scale = clampf(anchor_cost() / unscaled, 0.01, 1.0) if unscaled > 0.0 else 1.0
	return _scale


## Canon kill XP of one individual (ch20): base = round(class_xp_to_next(player level) / 35); x2 elite, x5 named boss;
## x0.25 when the creature is more than ten levels below the player, x1.2 (the canon cap) when more than ten above.
## Inside +-10 levels canon gives no slope, so the grant is flat. player_level <= 0 uses the creature level.
static func kill_xp(creature_level: int, player_level: int, rank: String = "ordinary") -> int:
	var pl := player_level if player_level > 0 else creature_level
	var base := roundi(float(class_step(pl)) / KILL_XP_DIVISOR)
	var mult := float(KILL_RANK_MULT.get(rank, 1.0))
	var diff := creature_level - pl
	if diff < -10:
		mult *= KILL_LOW_MULT
	elif diff > 10:
		mult *= KILL_HIGH_CAP
	return maxi(roundi(float(base) * mult), 1)


## Kill XP rank of a kind config: "boss" for the wilderness / dungeon boss variants, "elite" for a kind marked elite
## (variant "elite" or elite: true), otherwise "ordinary".
static func rank_of(cfg: Dictionary) -> String:
	var v := str(cfg.get("variant", ""))
	if BOSS_VARIANTS.has(v) or bool(cfg.get("boss", false)):
		return "boss"
	if v == "elite" or bool(cfg.get("elite", false)):
		return "elite"
	return "ordinary"


# --- actor resolution ------------------------------------------------------------------------------------------------

## HUM_* id for a humanoid actor id or alias (PROV_*, ENEMY_*); "" when it is not a humanoid.
static func humanoid_id(actor: String) -> String:
	var h := humanoids()
	var en: Dictionary = h.get("enemies", {}) if h.get("enemies") is Dictionary else {}
	if en.has(actor):
		return actor
	var al: Dictionary = h.get("aliases", {}) if h.get("aliases") is Dictionary else {}
	var to := str(al.get(actor, ""))
	return to if en.has(to) else ""


## Catalog kind id for a canon creature id (its "species" row) or a kind id; "" when unknown.
static func kind_id(actor: String) -> String:
	var k := kinds()
	if k.has(actor):
		return actor
	for kid: String in k.keys():
		var row: Dictionary = k[kid]
		if str(row.get("canon_id", "")) == actor and str(row.get("variant", "")) == "species":
			return kid
	for kid: String in k.keys():
		if str((k[kid] as Dictionary).get("canon_id", "")) == actor:
			return kid
	return ""


## The catalog kind of a variant whose drop table is LOOT_<ref> (W01, D13 ...); "" when none.
static func kind_for_loot(ref: String) -> String:
	var k := kinds()
	for kid: String in k.keys():
		if str((k[kid] as Dictionary).get("drop_table", "")) == "LOOT_" + ref:
			return kid
	return ""


## The model row (asset_bindings) of a stand-in role or alias.
static func binding(role: String) -> Dictionary:
	if _bindings.is_empty():
		var d := _json(BINDINGS)
		for r: Variant in d.get("rows", []):
			if r is Dictionary:
				_bindings[str((r as Dictionary).get("role", ""))] = r
		for r: Variant in d.get("rows", []):
			if r is Dictionary:
				for al: Variant in (r as Dictionary).get("aliases", []):
					if not _bindings.has(str(al)):
						_bindings[str(al)] = r
	return _bindings.get(role, {}) if _bindings.get(role) is Dictionary else {}


## The runnable kind dictionary for `actor` at `level` (-1 = its own), with the damage scale applied. Keys added on top
## of the monsters.json set: canon_id, humanoid, variant, kind_id, canon_damage, damage_scale, drop_table, label,
## model, retreat_at, surrender_at, health_multiplier. {} when the actor is unknown.
## opts: hp (this spawn's health, used as given, e.g. a dungeon room row), damage (this spawn's canon first-move damage,
## scaled like the catalog's), retreat_at, surrender_at (share of health; 0 = never).
static func kind_for(actor: String, level: int = -1, opts: Dictionary = {}) -> Dictionary:
	var hum := humanoid_id(actor)
	var cfg: Dictionary = _humanoid_cfg(hum, level) if hum != "" else _creature_cfg(actor, level)
	if cfg.is_empty():
		return {}
	var explicit := EXPLICIT_VARIANTS.has(str(cfg.get("variant", "")))
	if opts.get("hp") != null:
		cfg["hp"] = float(opts["hp"])
	var s := 1.0 if explicit else damage_scale()
	cfg["damage_scale"] = s
	var dmg := float(opts["damage"]) if opts.get("damage") != null else float(cfg.get("canon_damage", cfg.get("damage", 10.0)))
	cfg["canon_damage"] = dmg
	cfg["damage"] = snappedf(dmg * s, 0.1)
	var mv: Array = []
	for m: Variant in cfg.get("moves", []):
		if m is Dictionary:
			var md: Dictionary = (m as Dictionary).duplicate(true)
			if md.get("damage") != null:
				md["canon_damage"] = float(md["damage"])
				md["damage"] = snappedf(float(md["damage"]) * s, 0.1)
			mv.append(md)
	cfg["moves"] = mv
	# an explicit canon attack interval (the opening variant): recovery stretches so wind-up + recovery match it
	if cfg.get("attack_interval_s") != null and float(cfg["attack_interval_s"]) > float(cfg.get("windup_s", 0.8)):
		cfg["recover_s"] = float(cfg["attack_interval_s"]) - float(cfg.get("windup_s", 0.8))
	for k: String in ["retreat_at", "surrender_at"]:
		if opts.get(k) != null:
			cfg[k] = float(opts[k])
	cfg["weight"] = 0
	cfg["rings"] = []
	cfg["biomes"] = []
	cfg["respawn_s"] = 0.0
	return cfg


static func _relevel(cfg: Dictionary, level: int) -> void:
	var own := int(cfg.get("level", 1))
	if level <= 0 or level == own:
		return
	var hm := float(cfg.get("health_multiplier", 2.0))
	var am := float(cfg.get("attack_multiplier", 1.2))
	cfg["level"] = level
	cfg["level_band"] = [level, level]
	cfg["hp"] = float(roundi(player_max_health(level) * hm))
	var mv: Array = cfg.get("moves", [])
	for m: Variant in mv:
		if m is Dictionary and (m as Dictionary).get("coefficient") != null:
			(m as Dictionary)["damage"] = snappedf(attack_rating(level) * am * float((m as Dictionary)["coefficient"]), 0.1)
	if not mv.is_empty() and mv[0] is Dictionary and (mv[0] as Dictionary).get("damage") != null:
		cfg["damage"] = float((mv[0] as Dictionary)["damage"])


static func _creature_cfg(actor: String, level: int) -> Dictionary:
	var kid := kind_id(actor)
	if kid == "":
		return {}
	var cfg: Dictionary = (kinds()[kid] as Dictionary).duplicate(true)
	_relevel(cfg, level)
	var lv := int(cfg.get("level", 1))
	cfg["level_band"] = [lv, lv]
	cfg["kind_id"] = kid
	cfg["humanoid"] = ""
	var st: Dictionary = cfg.get("standin", {}) if cfg.get("standin") is Dictionary else {}
	cfg["label"] = str(st.get("label", "STAND-IN: " + str(cfg.get("name", kid))))
	var models: Array = cfg.get("models", [])
	cfg["model"] = str(models[0]) if not models.is_empty() else str(st.get("model", ""))
	if cfg.get("retreat_below") != null and cfg.get("retreat_at") == null:
		cfg["retreat_at"] = float(cfg["retreat_below"])
	if str(cfg.get("drop_table", "")) == "":
		cfg["drop_table"] = "CAMP_SPECIES_" + str(cfg.get("canon_id", ""))
	return cfg


static func _humanoid_cfg(hum: String, level: int) -> Dictionary:
	var row: Dictionary = ((humanoids().get("enemies", {}) as Dictionary).get(hum, {}) as Dictionary).duplicate(true)
	if row.is_empty():
		return {}
	var used: Array = row.get("levels_used", [])
	var lv := level if level > 0 else (int(used[0]) if not used.is_empty() else 10)
	var hm := float(row.get("hp_multiplier", 1.0))
	var am := float(row.get("attack_multiplier", 1.0))
	var b := binding(str(row.get("standin_role", hum)))
	if b.is_empty():
		b = binding(hum)
	var model := str(b.get("runtime_path", ""))
	var cfg: Dictionary = HUMANOID_BODY.duplicate(true)
	var bar_y := float(cfg["bar_y"])
	cfg.erase("bar_y")
	cfg["name"] = str(row.get("name", hum))
	cfg["canon_id"] = hum
	cfg["humanoid"] = hum
	cfg["kind_id"] = hum.to_lower()
	cfg["variant"] = "humanoid"
	cfg["level"] = lv
	cfg["level_band"] = [lv, lv]
	cfg["health_multiplier"] = hm
	cfg["attack_multiplier"] = am
	var sb: Dictionary = (row.get("stats_by_level", {}) as Dictionary).get(str(lv), {}) if row.get("stats_by_level") is Dictionary else {}
	cfg["hp"] = float(sb.get("hp", roundi(player_max_health(lv) * hm)))
	var moves: Array = []
	for m: Variant in row.get("moves", []):
		if m is Dictionary:
			var md: Dictionary = (m as Dictionary).duplicate(true)
			md["damage"] = snappedf(attack_rating(lv) * am * float(md.get("coefficient", 1.0)), 0.1)
			moves.append(md)
	cfg["moves"] = moves
	var first: Dictionary = moves[0] if not moves.is_empty() else {}
	cfg["damage"] = float(first.get("damage", attack_rating(lv) * am * 0.8))
	cfg["windup_s"] = float(first.get("tell_s", 0.7))
	cfg["recover_s"] = float(first.get("recover_s", 0.9))
	cfg["reach_m"] = minf(float(first.get("reach_m", 3.0)), 3.0)   # PROVISIONAL: a humanoid's first move is melee
	cfg["models"] = [model] if model != "" else []
	cfg["model"] = model
	cfg["model_scale"] = {model: 1.0}
	cfg["bar_y"] = {model: bar_y}
	cfg["scale"] = 1.0
	cfg["label"] = str(row.get("label_text", "STAND-IN: " + str(row.get("name", hum))))
	cfg["drop_table"] = str(row.get("drop_table", "CAMP_" + hum))
	if row.get("surrender_at") != null:
		cfg["surrender_at"] = float(row["surrender_at"])
	if row.get("retreat_at") != null:
		cfg["retreat_at"] = float(row["retreat_at"])
	return cfg
