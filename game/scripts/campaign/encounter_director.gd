extends Node
## Campaign encounter director (build-1-40 B4, 2026-10-20, PROVISIONAL). Made by the Drops autoload as its child
## "EncounterDirector" (Drops.encounters()); it does nothing outside an adventure profile.
## It spawns the campaign's hostile individuals with the existing creature runtime (scripts/ambient/ambient_monster.gd,
## the combat contract) from data, through the canon creature adapter (scripts/campaign/canon_creature_adapter.gd):
##   - scripted encounters: the ENC_* specs of the stage scripts (provisional_ids), the canon opening scavengers
##     (OPEN_ENCOUNTER_SCAVENGERS, two waves) and the wilderness bosses (W01, W02). They spawn when a quest record whose
##     encounter_ref names them is active and the player is within ACTIVATE_M of the spec's site; activate() spawns one
##     on demand (the opening director, tests). spawn_room(dungeon, room, origin) spawns a dungeon room's encounters
##     from res://data/campaign/dungeon_encounters.json for the dungeon instance (B8). A stage-script spec that names a
##     room (ENC_D02_WORK_SPINE -> D02_ROOM02) is bound to it: its individuals are the room's ids, spawn_room and
##     activate(ENC_*) spawn the same individuals, and the "survive" event carries the ENC_* id.
##   - ambient campaign wildlife: packs of the catalog species at the canon habitat candidates
##     (natural_wilderness_layout + habitat_plan), only where the species' level lies inside the region's canon level
##     band and never within HOME_KEEP_M of the homestead, spawned near the player and despawned when far.
## Every individual has an id (ENC_X#1, OPEN_SCAVENGER_A, D13_ROOM02#3, AMB:<cell>:<serial>#1) and resolves ONCE:
##   killed     -> its campaign loot roll (Drops.roll_campaign) and canon kill XP (ch20: round(class_xp_to_next / 35),
##                 x2 elite, x5 named boss), granted through Campaign.submit under the receipt character:run:kill:<id>
##   surrendered-> kill XP only (PROVISIONAL), no loot
##   retreated  -> nothing (canon OPEN_RETRY: retreated members resolve the objective without corpse loot or kill XP)
## A creature with a retreat or surrender threshold never dies: the hit that would kill it leaves it at 1 HP and it
## leaves the fight. Scripted individuals are written to the Campaign state section "encounters" in the same batch as
## their grant (one revision, one critical save), so a reload keeps them resolved and never respawns them; ambient ids
## are unique per spawn and never come back. Each resolution reports QuestRunner.notify("kill", ...) (and "survive"
## with the encounter id when its last individual resolves). Legacy Drops / Inventory pay nothing for these actors
## (meta campaign_owned, group campaign_actor).

signal individual_spawned(individual_id: String, node: Node3D)
signal individual_resolved(individual_id: String, outcome: String, result: Dictionary)
signal encounter_resolved(encounter_id: String)

const Adapter := preload("res://scripts/campaign/canon_creature_adapter.gd")
const Monster := preload("res://scripts/ambient/ambient_monster.gd")
const MAIN_STAGES := "res://data/campaign/stage_scripts_main.json"
const SIDE_STAGES := "res://data/campaign/stage_scripts_side.json"
const DUNGEONS := "res://data/campaign/dungeon_encounters.json"
const CANON_OPENING := "res://data/canon/opening_build_encounters.json"
const CANON_LAYOUT := "res://data/canon/natural_wilderness_layout.json"
const CANON_HABITATS := "res://data/canon/habitat_plan.json"
const CANON_REGIONS := "res://data/canon/regions.json"
const CANON_SITES := "res://data/canon/terrain_fit.json"
const SECTION := "encounters"
const HOME_SITE := "SITE_OPEN_HOME"
## PROVISIONAL numbers (logged): poll rate, activation and ambient distances, corpse time, regroup between waves.
const POLL_S := 1.0
const ACTIVATE_M := 150.0
const HOME_KEEP_M := 300.0
const SPAWN_IN_M := 180.0
const NO_SPAWN_NEAR_M := 80.0          ## canon habitat_plan: "never inside eighty metres of active players"
const DESPAWN_M := 320.0
const AMBIENT_RESPAWN_MS := 300000     ## canon habitat_plan: "Five minutes after area is empty"
const MAX_AMBIENT := 12
const CORPSE_S := 8.0
const REGROUP_MS := 3000               ## canon OPEN_ENCOUNTER_SCAVENGERS: "a three-second readable regroup interval"
const LEAVE_S := 2.5
const STATE_ROAM := 0                  ## AmbientMonster.State.ROAM

## Encounter id -> {id, actor, count, level, site_id, room, retreat_at, surrender_at, individuals, waves, retreaters, auto}
var specs: Dictionary = {}
## Eligible ambient habitat cells: [{id, pos, actor, kind, level, region, pack}]
var cells: Array = []
## Cells left out and why (tests and the report): id -> reason
var cells_skipped: Dictionary = {}
var ambient_enabled: bool = true
var auto_activate: bool = true
## Tests (or a scene that is not the hub) set where spawns go; by default the current scene's "CampaignEncounters".
var world_parent: Node = null
var rng := RandomNumberGenerator.new()
## Loot rolls only (tests seed it to reproduce a roll).
var loot_rng := RandomNumberGenerator.new()
var resolutions: Array = []   ## [{id, outcome, result}] (tests)
var notified: Array = []      ## [[event_type, data]] sent to QuestRunner (tests)
var last_error: String = ""

var _live: Dictionary = {}            ## individual id -> {node, enc, actor, canon, humanoid, level, hm, table, scripted, cell, name}
var _local_resolved: Dictionary = {}  ## individual id -> outcome (ambient ids, and scripted ones until the state says so)
var _pending: Dictionary = {}
var _wave_at: Dictionary = {}         ## "<enc>|<wave index>" -> msec when that wave may enter
var _cell_state: Dictionary = {}      ## cell id -> {members: [ids], cooldown_until: msec}
var _serial: int = 0
var _poll_t: float = 0.0
var _terrain: Object = null
var _terrain_scene: int = 0
var _terrain_retry_ms: int = 0
var _sites: Dictionary = {}
var _loaded: bool = false


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	rng.randomize()
	loot_rng.randomize()
	_connect_later.call_deferred()


## Reads the encounter specs and the ambient cells once (lazily: nothing is parsed until an adventure needs it).
func ensure_loaded() -> void:
	if _loaded:
		return
	_loaded = true
	load_specs()
	load_cells()


func _connect_later() -> void:
	var camp := _camp()
	if camp == null:
		return
	camp.call("register_state_section", SECTION, {})
	if not camp.is_connected("state_changed", _on_state_changed):
		camp.connect("state_changed", _on_state_changed)
	if not camp.is_connected("profile_left", _on_profile_changed):
		camp.connect("profile_left", _on_profile_changed)
	if not camp.is_connected("profile_entered", _on_profile_changed):
		camp.connect("profile_entered", _on_profile_changed)


func _camp() -> Node:
	return get_node_or_null(^"/root/Campaign")


func _qr() -> Node:
	return get_node_or_null(^"/root/QuestRunner")


func active() -> bool:
	var c := _camp()
	return c != null and bool(c.call("is_active"))


static func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


# --- data ----------------------------------------------------------------------------------------------------------

## Reads every encounter spec: stage-script ENC_* ids, the canon opening scavengers and the wilderness bosses.
func load_specs() -> void:
	specs.clear()
	for path: String in [MAIN_STAGES, SIDE_STAGES]:
		var d: Variant = _json(path)
		if not (d is Dictionary):
			continue
		var pids: Dictionary = (d as Dictionary).get("provisional_ids", {}) if (d as Dictionary).get("provisional_ids") is Dictionary else {}
		for eid: String in pids.keys():
			var row: Dictionary = pids[eid]
			if str(row.get("kind", "")) != "encounter" or not (row.get("spec") is Dictionary):
				continue
			var sp: Dictionary = row["spec"]
			var actor := str(sp.get("humanoid", "")) if sp.get("humanoid") != null and str(sp.get("humanoid", "")) != "" else str(sp.get("creature", ""))
			_add_spec(eid, actor, int(sp.get("count", 1)), int(sp.get("level", -1)), str(sp.get("site_id", "")),
				str(sp.get("room", "")) if sp.get("room") != null else "", _num(sp.get("retreat_at")), _num(sp.get("surrender_at")))
	# the canon opening fight (OPEN11): individual ids and waves from the catalog's opening variant
	var kinds := Adapter.kinds()
	for kid: String in kinds.keys():
		var k: Dictionary = kinds[kid]
		var variant := str(k.get("variant", ""))
		if variant == "opening_encounter" and str(k.get("encounter", "")) != "":
			var eid := str(k["encounter"])
			var ids: Array = k.get("individual_ids", [])
			_add_spec(eid, kid, ids.size(), int(k.get("level", 3)), _opening_site(eid), "", 0.0, 0.0)
			var s: Dictionary = specs[eid]
			s["individuals"] = ids.duplicate()
			if k.get("waves") is Array and not (k["waves"] as Array).is_empty():
				s["waves"] = (k["waves"] as Array).duplicate(true)
			# PROVISIONAL: canon allows "defeat or an authored retreat after reaching twenty percent"; the last member of
			# the second pair is the one authored to retreat, so the fight shows both outcomes
			if not ids.is_empty() and k.get("retreat_below") != null:
				s["retreaters"] = [str(ids[ids.size() - 1])]
				s["retreat_at"] = float(k["retreat_below"])
		elif variant == "wilderness_boss" and str(k.get("drop_table", "")).begins_with("LOOT_"):
			var ref := str(k["drop_table"]).substr(5)
			_add_spec(ref, kid, 1, int(k.get("level", -1)), ref, "", 0.0, 0.0)


func _num(v: Variant) -> float:
	return float(v) if (v is float or v is int) else 0.0


func _add_spec(eid: String, actor: String, count: int, level: int, site: String, room: String, retreat_at: float, surrender_at: float) -> void:
	var inds: Array = _room_ids(site, room) if room != "" else []
	if inds.is_empty():
		for i: int in maxi(count, 1):
			inds.append("%s#%d" % [eid, i + 1])
	specs[eid] = {"id": eid, "actor": actor, "count": maxi(count, 1), "level": level, "site_id": site, "room": room,
		"retreat_at": retreat_at, "surrender_at": surrender_at, "individuals": inds, "waves": [inds.duplicate()],
		"retreaters": [], "auto": room == "" and site != ""}


## Individual ids of a dungeon room as spawn_room numbers them (<room>#<n>, <room>#BOSS); [] when the room has no data.
func _room_ids(dungeon_id: String, room_id: String) -> Array:
	var out: Array = []
	var d: Variant = _json(DUNGEONS)
	if not (d is Dictionary):
		return out
	var dg: Dictionary = ((d as Dictionary).get("dungeons", {}) as Dictionary).get(dungeon_id, {})
	var room: Dictionary = (dg.get("rooms", {}) as Dictionary).get(room_id, {})
	var n := 0
	for e: Variant in room.get("encounters", []):
		for _i: int in int((e as Dictionary).get("count", 1)):
			n += 1
			out.append("%s#%d" % [room_id, n])
	if room.get("boss") is Dictionary:
		out.append("%s#BOSS" % room_id)
	return out


## The stage-script encounter whose spec names this dungeon room; "" when none.
func _room_spec(room_id: String) -> String:
	var ids := specs.keys()
	ids.sort()
	for eid: Variant in ids:
		var s: Dictionary = specs[eid]
		if str(s.get("room", "")) == room_id and str(eid) != room_id and str(eid).begins_with("ENC_"):
			return str(eid)
	return ""


func _opening_site(eid: String) -> String:
	var v: Variant = _json(CANON_OPENING)
	if v is Array:
		for r: Variant in v:
			if r is Dictionary and str((r as Dictionary).get("id", "")) == eid:
				return str((r as Dictionary).get("site", ""))
	return ""


## Canon site position (terrain_fit survey xyz; floor where one is proposed). null when unknown.
func site_position(id: String) -> Variant:
	var qr := _qr()
	if qr and qr.has_method("site_position"):
		var p: Variant = qr.call("site_position", id)
		if p != null:
			return p
	if _sites.is_empty():
		var d: Variant = _json(CANON_SITES)
		if d is Dictionary:
			for r: Variant in (d as Dictionary).get("records", []):
				var rd: Dictionary = r
				var xyz: Variant = rd.get("survey_xyz")
				if xyz is Array and (xyz as Array).size() == 3 and (xyz as Array)[1] != null:
					_sites[str(rd.get("id", ""))] = Vector3(float((xyz as Array)[0]), float((xyz as Array)[1]), float((xyz as Array)[2]))
	return _sites.get(id)


## The ambient habitat cells this campaign may populate (see the header).
func load_cells() -> void:
	cells.clear()
	cells_skipped.clear()
	var bands := {}
	var rv: Variant = _json(CANON_REGIONS)
	if rv is Array:
		for r: Variant in rv:
			if r is Dictionary and (r as Dictionary).get("level") is Array:
				bands[str((r as Dictionary)["id"])] = (r as Dictionary)["level"]
	var packs := {}
	var creature_of := {}
	var hv: Variant = _json(CANON_HABITATS)
	if hv is Array:
		for h: Variant in hv:
			if h is Dictionary:
				packs[str((h as Dictionary).get("id", ""))] = (h as Dictionary).get("pack_size", [3, 5])
				creature_of[str((h as Dictionary).get("id", ""))] = str((h as Dictionary).get("creature", ""))
	var home: Variant = site_position(HOME_SITE)
	var lv: Variant = _json(CANON_LAYOUT)
	if not (lv is Dictionary):
		return
	for r: Variant in (lv as Dictionary).get("records", []):
		var rd: Dictionary = r
		var id := str(rd.get("id", ""))
		var actor := str(creature_of.get(id, ""))   # the layout gives the place, habitat_plan the species
		if str(rd.get("kind", "")) != "habitat" or actor == "":
			continue
		var kid := Adapter.kind_id(actor)
		if kid == "" or str((Adapter.kinds()[kid] as Dictionary).get("variant", "")) != "species":
			cells_skipped[id] = "no campaign species"
			continue
		var level := int((Adapter.kinds()[kid] as Dictionary).get("level", 1))
		var region := str(rd.get("region", ""))
		var band: Array = bands.get(region, [])
		if band.size() < 2 or level < int(band[0]) or level > int(band[1]):
			cells_skipped[id] = "level %d outside %s band %s" % [level, region, str(band)]
			continue
		var fit: Variant = site_position(id)
		var pos := Vector3(float(rd.get("x", 0.0)), 0.0, float(rd.get("z", 0.0)))
		if fit != null:
			pos = fit
		if home != null and Vector2(pos.x - (home as Vector3).x, pos.z - (home as Vector3).z).length() < HOME_KEEP_M:
			cells_skipped[id] = "inside the homestead keep-out"
			continue
		cells.append({"id": id, "pos": pos, "actor": actor, "kind": kid, "level": level, "region": region,
			"pack": packs.get(id, [3, 5])})


# --- queries -------------------------------------------------------------------------------------------------------

## killed | retreated | surrendered, or "" while unresolved.
func outcome(individual_id: String) -> String:
	var c := _camp()
	var sec: Dictionary = c.call("section", SECTION) if c and active() else {}
	if sec.get(individual_id) is Dictionary:
		return str((sec[individual_id] as Dictionary).get("state", ""))
	return str(_local_resolved.get(individual_id, ""))


func is_resolved(individual_id: String) -> bool:
	return outcome(individual_id) != ""


func is_encounter_resolved(encounter_id: String) -> bool:
	ensure_loaded()
	var s: Dictionary = specs.get(encounter_id, {})
	if s.is_empty():
		return false
	for ind: Variant in s["individuals"]:
		if not is_resolved(str(ind)):
			return false
	return true


func live_node(individual_id: String) -> Node3D:
	var info: Dictionary = _live.get(individual_id, {})
	var n: Variant = info.get("node")
	return n as Node3D if is_instance_valid(n) and n is Node3D else null   # C0: validity first (a freed corpse breaks `is`)


func live_ids() -> Array[String]:
	var out: Array[String] = []
	for k: String in _live.keys():
		if live_node(k) != null:
			out.append(k)
	return out


func set_auto(encounter_id: String, on: bool) -> void:
	ensure_loaded()
	if specs.has(encounter_id):
		(specs[encounter_id] as Dictionary)["auto"] = on


# --- spawning ------------------------------------------------------------------------------------------------------

## Spawns the unresolved individuals of a scripted encounter whose wave is open, around `at` (default its site).
## Returns the nodes spawned by this call.
func activate(encounter_id: String, at: Variant = null) -> Array[Node3D]:
	var out: Array[Node3D] = []
	ensure_loaded()
	var s: Dictionary = specs.get(encounter_id, {})
	if s.is_empty() or not active():
		return out
	var centre: Variant = at if at is Vector3 else site_position(str(s.get("site_id", "")))
	if not (centre is Vector3):
		last_error = "no position for encounter " + encounter_id
		return out
	if str(s.get("room", "")) != "" and not _room_ids(str(s.get("site_id", "")), str(s["room"])).is_empty():
		return spawn_room(str(s.get("site_id", "")), str(s["room"]), centre as Vector3)
	return _spawn_waves(encounter_id, s, centre as Vector3)


func _spawn_waves(encounter_id: String, s: Dictionary, centre: Vector3) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var waves: Array = s["waves"]
	var now := Time.get_ticks_msec()
	var idx := 0
	for wi: int in waves.size():
		var wave: Array = waves[wi]
		if wi > 0:
			var prev_open := true
			for pw: int in wi:
				for p: Variant in waves[pw]:
					if not is_resolved(str(p)):
						prev_open = false
			if not prev_open:
				break
			var key := "%s|%d" % [encounter_id, wi]
			if not _wave_at.has(key):
				_wave_at[key] = now + REGROUP_MS
			if now < int(_wave_at[key]):
				break
		for ind: Variant in wave:
			var iid := str(ind)
			idx += 1
			if is_resolved(iid) or live_node(iid) != null:
				continue
			var opts := {"enc": encounter_id, "scripted": true}
			var retreaters: Array = s.get("retreaters", [])
			if retreaters.is_empty() or retreaters.has(iid):
				opts["retreat_at"] = float(s.get("retreat_at", 0.0))
			else:
				opts["retreat_at"] = 0.0
			opts["surrender_at"] = float(s.get("surrender_at", 0.0))
			var n := spawn_individual(iid, str(s["actor"]), _ring(centre, idx), int(s.get("level", -1)), opts)
			if n:
				out.append(n)
	return out


## Spawns a dungeon room's encounters (ordinary groups and the boss) from dungeon_encounters.json at `origin`.
## Individual ids: <room>#<n> and <room>#BOSS. Resolved ones are skipped. For the dungeon instance (B8).
func spawn_room(dungeon_id: String, room_id: String, origin: Vector3) -> Array[Node3D]:
	var out: Array[Node3D] = []
	ensure_loaded()
	var d: Variant = _json(DUNGEONS)
	if not (d is Dictionary) or not active():
		return out
	var dg: Dictionary = ((d as Dictionary).get("dungeons", {}) as Dictionary).get(dungeon_id, {})
	var room: Dictionary = (dg.get("rooms", {}) as Dictionary).get(room_id, {})
	if room.is_empty():
		last_error = "no room %s in %s" % [room_id, dungeon_id]
		return out
	# a stage-script encounter bound to this room: its id is the encounter id and its thresholds apply to the groups
	var bound := _room_spec(room_id)
	var bs: Dictionary = specs.get(bound, {})
	if bound != "" and _room_ids(dungeon_id, room_id).is_empty():
		return _spawn_waves(bound, bs, origin)   # the room has no data of its own: the stage spec's individuals
	var enc := bound if bound != "" else room_id
	var inds: Array = []
	var n := 0
	for e: Variant in room.get("encounters", []):
		var ed: Dictionary = e
		var actor := str(ed.get("creature", ed.get("actor", "")))
		var dmg: Variant = _first_move_damage(ed.get("timeline", {}))
		for _i: int in int(ed.get("count", 1)):
			n += 1
			var iid := "%s#%d" % [room_id, n]
			inds.append(iid)
			if is_resolved(iid) or live_node(iid) != null:
				continue
			var o := {"enc": enc, "scripted": true, "hp": ed.get("hp"), "damage": dmg}
			for k: String in ["retreat_at", "surrender_at"]:
				if float(bs.get(k, 0.0)) > 0.0:   # the stage spec adds its threshold; a 0 keeps the actor's own
					o[k] = float(bs[k])
			var node := spawn_individual(iid, actor, _ring(origin, n), int(ed.get("level", -1)), o)
			if node:
				out.append(node)
	var boss: Variant = room.get("boss")
	if boss is Dictionary:
		var bd: Dictionary = boss
		var kid := Adapter.kind_for_loot(dungeon_id)
		var actor := kid if kid != "" else str(bd.get("creature", ""))
		var iid := "%s#BOSS" % room_id
		inds.append(iid)
		var phases: Array = (bd.get("timeline", {}) as Dictionary).get("phases", []) if bd.get("timeline") is Dictionary else []
		var dmg: Variant = _first_move_damage(phases[0]) if not phases.is_empty() else null
		if not is_resolved(iid) and live_node(iid) == null:
			var node := spawn_individual(iid, actor, origin, int(bd.get("level", -1)),
				{"enc": enc, "scripted": true, "hp": bd.get("hp"), "damage": dmg, "rank": "boss"})
			if node:
				out.append(node)
	if bound != "":
		bs["individuals"] = inds
		bs["waves"] = [inds.duplicate()]
	elif not specs.has(room_id):
		specs[room_id] = {"id": room_id, "actor": "", "count": inds.size(), "level": -1, "site_id": dungeon_id, "room": room_id,
			"retreat_at": 0.0, "surrender_at": 0.0, "individuals": inds, "waves": [inds.duplicate()], "retreaters": [], "auto": false}
	return out


func _first_move_damage(tl: Variant) -> Variant:
	if tl is Dictionary:
		var mv: Array = (tl as Dictionary).get("moves", [])
		if not mv.is_empty() and mv[0] is Dictionary and (mv[0] as Dictionary).get("damage") != null:
			return float((mv[0] as Dictionary)["damage"])
	return null


func _ring(centre: Vector3, i: int) -> Vector3:
	if i <= 1:
		return centre
	var a := float(i) * 2.4
	var r := minf(3.0 + float(i) * 1.5, 10.0)
	return centre + Vector3(cos(a) * r, 0.0, sin(a) * r)


## Spawns one campaign individual of `actor` (canon creature id, catalog kind id or humanoid id) at `at`.
## opts: enc (encounter id), scripted (true = resolution written to the Campaign state), level, hp, damage,
## retreat_at, surrender_at, cell. Returns null for a resolved or live individual, an unknown actor or no world.
func spawn_individual(individual_id: String, actor: String, at: Vector3, level: int = -1, opts: Dictionary = {}) -> Node3D:
	if individual_id == "" or is_resolved(individual_id) or live_node(individual_id) != null:
		return null
	var cfg := Adapter.kind_for(actor, level, opts)
	if cfg.is_empty():
		last_error = "unknown actor " + actor
		push_warning("EncounterDirector: " + last_error)
		return null
	var holder := _holder()
	if holder == null:
		last_error = "no world to spawn in"
		return null
	cfg["respawn_s"] = CORPSE_S   # managed: the body stays this long, then leaves for good (never respawns)
	var model := str(cfg.get("model", ""))
	if model != "" and not ResourceLoader.exists(model):
		model = ""
	var hab := CampaignHab.new()
	hab.terrain = _terrain_data()
	hab.fallback_y = at.y
	var m: Node3D = Monster.new()
	m.set("managed", true)
	m.set_meta(&"campaign_owned", true)
	m.set_meta(&"campaign_individual", individual_id)
	m.add_to_group(&"campaign_actor")
	holder.add_child(m)
	var zone := {"id": individual_id.validate_node_name(), "centre": [at.x, at.y, at.z], "radius": 30.0}
	m.call("setup", str(cfg.get("kind_id", actor)), cfg, zone, hab, model, rng.randi(), 0.6)
	m.set("level", int(cfg.get("level", 1)))
	_label(m, cfg, model)
	m.connect("died", _on_died.bind(individual_id))
	m.connect("hit_taken", _on_hit.bind(individual_id))
	_live[individual_id] = {"node": m, "enc": str(opts.get("enc", "")), "actor": actor, "canon": str(cfg.get("canon_id", actor)),
		"humanoid": str(cfg.get("humanoid", "")), "level": int(cfg.get("level", 1)), "rank": str(opts.get("rank", Adapter.rank_of(cfg))),
		"table": str(cfg.get("drop_table", "")), "scripted": bool(opts.get("scripted", false)), "cell": str(opts.get("cell", "")),
		"name": str(cfg.get("name", actor)), "retreat_at": float(cfg.get("retreat_at", 0.0)),
		"surrender_at": float(cfg.get("surrender_at", 0.0))}
	individual_spawned.emit(individual_id, m)
	return m


func _label(m: Node3D, cfg: Dictionary, model: String) -> void:
	var l := Label3D.new()
	l.name = "StandInLabel"
	l.text = str(cfg.get("label", "STAND-IN"))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.font_size = 40
	l.pixel_size = 0.004
	l.outline_size = 8
	l.modulate = Color(1.0, 0.86, 0.55)
	var by: Variant = (cfg.get("bar_y", {}) as Dictionary).get(model) if cfg.get("bar_y") is Dictionary else null
	l.position = Vector3(0.0, (float(by) if by != null else 2.6 * float(cfg.get("scale", 1.0))) + 0.35, 0.0)
	m.add_child(l)


func _holder() -> Node:
	if world_parent != null and is_instance_valid(world_parent):
		return world_parent
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null:
		return null
	var h := scene.get_node_or_null(^"CampaignEncounters")
	if h == null:
		h = Node3D.new()
		h.name = "CampaignEncounters"
		scene.add_child(h)
	return h


func _terrain_data() -> Object:
	var scene := get_tree().current_scene if is_inside_tree() else null
	if scene == null:
		return null
	var now := Time.get_ticks_msec()
	if _terrain_scene == scene.get_instance_id():
		if _terrain != null and is_instance_valid(_terrain):
			return _terrain
		if now < _terrain_retry_ms:
			return null   # not found in this scene yet: look again every 10 s (the hub may build its terrain late)
	_terrain_scene = scene.get_instance_id()
	_terrain_retry_ms = now + 10000
	_terrain = null
	for t: Node in scene.find_children("*", "Terrain3D", true, false):
		var d: Object = t.get("data")
		if d and d.has_method("get_height"):
			_terrain = d
			break
	return _terrain


## Spawns are allowed in a world: the test/scene override, or a current scene that has the hub terrain.
func _world_ready() -> bool:
	if world_parent != null and is_instance_valid(world_parent):
		return true
	return _terrain_data() != null


# --- resolution ----------------------------------------------------------------------------------------------------

func _on_hit(_hit: Dictionary, individual_id: String) -> void:
	var info: Dictionary = _live.get(individual_id, {})
	var m := live_node(individual_id)
	if m == null or info.is_empty() or is_resolved(individual_id) or _pending.has(individual_id):
		return
	var mx := maxf(float(m.get("max_hp")), 1.0)
	var frac := float(m.get("hp")) / mx
	var sa := float(info.get("surrender_at", 0.0))
	var ra := float(info.get("retreat_at", 0.0))
	var why := ""
	if sa > 0.0 and frac <= sa:
		why = "surrendered"
	elif ra > 0.0 and frac <= ra:
		why = "retreated"
	if why == "":
		return
	if float(m.get("hp")) <= 0.0:
		m.set("hp", 1.0)   # it leaves the fight instead of dying (take_hit checks hp again after this signal)
	m.set_meta(&"encounter_outcome", why)
	_leave_fight(m, why == "retreated")
	resolve(individual_id, why)


func _on_died(_target: Node, individual_id: String) -> void:
	resolve(individual_id, "killed")


## Out of the fight: no longer a target, no more thinking; a retreat runs off, a surrender stays a moment; then it goes.
func _leave_fight(m: Node3D, run: bool) -> void:
	m.remove_from_group(&"combat_target")
	m.set_process(false)
	var tw := m.create_tween()
	if run:
		var p := LifeUtil.player(get_tree())
		var away := Vector3(sin(m.rotation.y), 0.0, cos(m.rotation.y)) * -1.0
		if p:
			away = LifeUtil.flat(m.global_position - p.global_position).normalized()
		if away.length() < 0.1:
			away = Vector3.FORWARD
		tw.tween_property(m, "global_position", m.global_position + away * 14.0, LEAVE_S)
	else:
		tw.tween_interval(LEAVE_S * 2.0)
	tw.tween_property(m, "scale", Vector3.ONE * 0.01, 0.5)
	tw.tween_callback(m.queue_free)


## Resolves one individual once: writes the outcome (scripted), grants loot and kill XP for a kill (kill XP only for a
## surrender, nothing for a retreat) through one Campaign.submit, reports the quest event. Returns what submit returned
## ({} for a repeat).
func resolve(individual_id: String, how: String) -> Dictionary:
	if is_resolved(individual_id) or _pending.has(individual_id):
		return {}
	var info: Dictionary = _live.get(individual_id, {})
	if info.is_empty():
		return {}
	_pending[individual_id] = true
	var camp := _camp()
	var scripted := bool(info.get("scripted", false))
	var cmds: Array = []
	if scripted:
		cmds.append({"type": "set", "section": SECTION, "key": individual_id, "value": {"state": how,
			"enc": str(info.get("enc", "")), "actor": str(info.get("canon", "")), "level": int(info.get("level", 1))}})
	var roll := {}
	var xp := 0
	if (how == "killed" or how == "surrendered") and camp and active():
		xp = Adapter.kill_xp(int(info.get("level", 1)), int(camp.call("level_of_class")), str(info.get("rank", "ordinary")))
		var g := {"type": "grant", "receipt": str(camp.call("receipt_key", "kill:" + individual_id)), "class_xp": xp}
		if how == "killed":
			roll = _roll(str(info.get("table", "")))
			if not (roll.get("items", []) as Array).is_empty():
				g["items"] = roll["items"]
			if int(roll.get("copper", 0)) > 0:
				g["copper"] = int(roll["copper"])
		cmds.append(g)
		for f: Variant in roll.get("flags", []):   # e.g. the woodland set's first-clear flag, set with the items
			cmds.append({"type": "flag", "flag": str(f), "value": true})
	var res := {}
	if camp and active() and not cmds.is_empty():
		res = camp.call("submit", "enc:" + individual_id, -1, {"type": "batch", "commands": cmds, "save": scripted})
		if not bool(res.get("ok", false)):
			last_error = "resolve %s: %s" % [individual_id, str(res.get("reason", ""))]
			push_warning("EncounterDirector: " + last_error)
	_local_resolved[individual_id] = how
	_pending.erase(individual_id)
	var rec := {"id": individual_id, "outcome": how, "result": res, "roll": roll, "xp": xp}
	resolutions.append(rec)
	_toast(info, how, res)
	_report(individual_id, info)
	individual_resolved.emit(individual_id, how, res)
	var enc := str(info.get("enc", ""))
	if enc != "" and specs.has(enc) and is_encounter_resolved(enc):
		_notify("survive", {"encounter": enc, "event_id": "encounter_done:" + enc})
		encounter_resolved.emit(enc)
	return res


func _roll(table_id: String) -> Dictionary:
	var dr := get_parent() if get_parent() and get_parent().has_method("roll_campaign") else get_node_or_null(^"/root/Drops")
	if dr == null or table_id == "":
		return {}
	var opts := {"rng": loot_rng}
	var ads := get_node_or_null(^"/root/AdventureSkills")
	var camp := _camp()
	if ads and ads.has_method("class_record") and camp:
		opts["class_id"] = str((ads.call("class_record", str(camp.call("character_uid"))) as Dictionary).get("class_id", ""))
	var r: Dictionary = dr.call("roll_campaign", table_id, opts)
	return {} if r.has("error") else r


func _report(individual_id: String, info: Dictionary) -> void:
	var data := {"actor_id": individual_id, "event_id": "kill:" + individual_id}
	if str(info.get("humanoid", "")) != "":
		data["humanoid"] = str(info["humanoid"])
	else:
		data["creature"] = str(info.get("canon", ""))
	if str(info.get("enc", "")) != "":
		data["encounter"] = str(info["enc"])
	_notify("kill", data)


func _notify(event_type: String, data: Dictionary) -> void:
	notified.append([event_type, data.duplicate()])
	var qr := _qr()
	if qr and qr.has_method("notify"):
		qr.call("notify", event_type, data)


func _toast(info: Dictionary, how: String, res: Dictionary) -> void:
	var nt := get_node_or_null(^"/root/Notify")
	if nt == null:
		return
	var nm := str(info.get("name", "Enemy"))
	var text := "%s retreats" % nm if how == "retreated" else ("%s surrenders" % nm if how == "surrendered" else "%s defeated" % nm)
	var parts: Array[String] = []
	if int(res.get("class_xp", 0)) > 0:
		parts.append("+%d XP" % int(res["class_xp"]))
	var results: Array = res.get("results", []) if res.get("results") is Array else []
	for o: Variant in results:
		if o is Dictionary:
			var od: Dictionary = o
			if int(od.get("class_xp", 0)) > 0:
				parts.append("+%d XP" % int(od["class_xp"]))
			if int(od.get("copper", 0)) > 0:
				parts.append(copper_text(int(od["copper"])))
			for it: Variant in od.get("items", []):
				parts.append(_item_name(str((it as Dictionary).get("id", ""))) + (" x%d" % int((it as Dictionary).get("count", 1)) if int((it as Dictionary).get("count", 1)) > 1 else ""))
	if not parts.is_empty():
		text += ": " + ", ".join(parts)
	nt.call("post", "toast", text, {"key": "enc_%d" % Time.get_ticks_msec(), "priority": 1, "seconds": 3.0})


func _item_name(id: String) -> String:
	var inv := get_node_or_null(^"/root/Inventory")
	var rec: Dictionary = inv.call("item", id) if inv else {}
	return str(rec.get("name", id))


## 12000 -> "1 gold 20 silver" (100 copper = 1 silver, 100 silver = 1 gold).
static func copper_text(c: int) -> String:
	var g := int(c / 10000.0)
	var s := int((c - g * 10000) / 100.0)
	var cu := c - g * 10000 - s * 100
	var out: Array[String] = []
	if g > 0:
		out.append("%d gold" % g)
	if s > 0:
		out.append("%d silver" % s)
	if cu > 0 or out.is_empty():
		out.append("%d copper" % cu)
	return " ".join(out)


# --- the beat --------------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_poll_t += delta
	if _poll_t < POLL_S:
		return
	_poll_t = 0.0
	if not active():
		return
	ensure_loaded()
	_prune()
	if not _world_ready():
		return
	var p := LifeUtil.player(get_tree())
	if p == null:
		return
	if auto_activate:
		_poll_scripted(p.global_position)
	if ambient_enabled:
		_poll_ambient(p.global_position)


func _prune() -> void:
	for k: String in _live.keys():
		if live_node(k) == null:
			_live.erase(k)


func _poll_scripted(p: Vector3) -> void:
	var qr := _qr()
	if qr == null:
		return
	var recs: Dictionary = qr.get("records") if qr.get("records") is Dictionary else {}
	var seen := {}
	for rid: String in qr.call("active_records"):
		var r: Dictionary = recs.get(rid, {})
		var ref := str(r.get("encounter_ref", "")) if r.get("encounter_ref") != null else ""
		if ref == "" or seen.has(ref) or not specs.has(ref) or not bool((specs[ref] as Dictionary).get("auto", false)):
			continue
		seen[ref] = true
		var at: Variant = site_position(str((specs[ref] as Dictionary).get("site_id", "")))
		if at is Vector3 and Vector2(p.x - (at as Vector3).x, p.z - (at as Vector3).z).length() <= ACTIVATE_M:
			activate(ref, at)


func _poll_ambient(p: Vector3) -> void:
	var now := Time.get_ticks_msec()
	var live := 0
	for k: String in _live.keys():
		if str((_live[k] as Dictionary).get("cell", "")) != "":
			live += 1
	for c: Variant in cells:
		var cd: Dictionary = c
		var id := str(cd["id"])
		var st: Dictionary = _cell_state.get(id, {"members": [], "cooldown_until": 0})
		_cell_state[id] = st
		var pos: Vector3 = cd["pos"]
		var d := Vector2(p.x - pos.x, p.z - pos.z).length()
		var members: Array = st["members"]
		if not members.is_empty():
			var all_done := true
			var engaged := false
			for ind: Variant in members:
				var n := live_node(str(ind))
				if not is_resolved(str(ind)):
					all_done = false
				if n and int(n.get("state")) != STATE_ROAM:
					engaged = true
			if all_done:
				st["members"] = []
				st["cooldown_until"] = now + AMBIENT_RESPAWN_MS
			elif d > DESPAWN_M and not engaged:
				for ind: Variant in members:
					var n := live_node(str(ind))
					if n and not is_resolved(str(ind)):
						n.queue_free()
					_live.erase(str(ind))
				st["members"] = []
			continue
		if d > SPAWN_IN_M or d < NO_SPAWN_NEAR_M or now < int(st["cooldown_until"]) or live >= MAX_AMBIENT:
			continue
		var pack: Array = cd["pack"]
		var count := rng.randi_range(int(pack[0]), int(pack[maxi(pack.size() - 1, 0)]))
		_serial += 1
		var made: Array = []
		for i: int in count:
			var iid := "AMB:%s:%d-%d#%d" % [id, int(Time.get_unix_time_from_system()), _serial, i + 1]
			var n := spawn_individual(iid, str(cd["kind"]), _ring(pos, i + 1), int(cd["level"]), {"cell": id, "scripted": false})
			if n:
				made.append(iid)
				live += 1
		st["members"] = made


func _on_state_changed(_rev: int) -> void:
	var camp := _camp()
	if camp == null:
		return
	var sec: Dictionary = camp.call("section", SECTION)
	# a reload rolled back: a scripted individual the loaded state does not hold as resolved is unresolved again
	for k: String in _local_resolved.keys():
		var info: Dictionary = _live.get(k, {})
		if not k.begins_with("AMB:") and not sec.has(k) and not _pending.has(k) and (info.is_empty() or bool(info.get("scripted", true))):
			_local_resolved.erase(k)
	# a loaded state that holds an individual as resolved: a living copy of it leaves
	for k: String in _live.keys():
		var n := live_node(k)
		if n and sec.has(k) and not n.has_meta(&"encounter_outcome") and bool(n.call("is_alive")):
			n.queue_free()
			_live.erase(k)


func _on_profile_changed(_profile_name: String) -> void:
	despawn_all()
	_local_resolved.clear()
	_pending.clear()
	_wave_at.clear()
	_cell_state.clear()


## Removes every living campaign individual (nothing is resolved by this).
func despawn_all() -> void:
	for k: String in _live.keys():
		var n := live_node(k)
		if n:
			n.queue_free()
	_live.clear()


## The habitat the creature runtime asks (ground height, walkable ground) for a campaign individual: the hub terrain
## when there is one, else the spawn height.
class CampaignHab extends RefCounted:
	var terrain: Object = null
	var fallback_y: float = 0.0

	func v3(a: Variant) -> Vector3:
		if a is Vector3:
			return a
		if a is Array and (a as Array).size() >= 3:
			return Vector3(float((a as Array)[0]), float((a as Array)[1]), float((a as Array)[2]))
		return Vector3.ZERO

	func ground_y(x: float, z: float) -> float:
		if terrain != null and is_instance_valid(terrain):
			var h: Variant = terrain.call("get_height", Vector3(x, 0.0, z))
			if (h is float or h is int) and not is_nan(float(h)) and float(h) > -1000.0:
				return float(h)
		return fallback_y

	func is_dry(_x: float, _z: float) -> bool:
		return true

	func habitat(x: float, z: float) -> String:
		return "campaign" if is_dry(x, z) else ""

	func has_flag(_x: float, _z: float, _bit: int) -> bool:
		return false
