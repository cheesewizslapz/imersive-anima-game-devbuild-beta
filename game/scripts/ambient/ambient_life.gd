extends Node3D
## The ambient life spawner of the hub region (life_v3, Claude, Oct 11, 2026). Keeps a budget of life around
## the player, chosen by habitat and time of day from the baked habitat map (data/life/habitat.json):
##   fish schools in nearby water (80 m), waders on the banks, grazers in open valleys, foragers in the far
##   jungle, flyers over the plateau, crawlers at night (150 m), NPCs at three camps and on three trail
##   stretches, and monsters only in far zones (400 m+ from the garage).
## New life grows in out of sight (behind the camera or far off) and what falls far behind is freed. Only what
## is near animates (nearest first, up to max_animated); nothing here adds physics bodies. Work is spread over
## frames (a few tries and at most one spawn per frame), so god mode's fast flight stays smooth.
## Caps: res://data/life/ambient_budget.json; kinds and models: ambient_kinds.json; monsters: monsters.json.
## The clearing and garage keep their own life: nothing here spawns within clearing_keep_out_m of it.
## wildlife (Oct 13, 2026): monsters now live in zones across the whole 8 km (data/life/zones_8k.json, several slots
## per zone, a kind picked from the zone's own list each time, tier caps, never near the garage); the spot is chosen
## inside the zone, out of sight, within monster_radius_m of the player; a killed slot rests for the kind's respawn
## time and then picks again (so a zone varies); ambient creatures are combat targets too (ambient_critter.gd).
## creature-behaviour fix (Oct 14, 2026): level of detail instead of animate-or-freeze (see _animate_nearest): near
## things and world bosses think every frame; far ones think on their own staggered beat, glide smoothly in between and
## keep a cheap looping clip. A world boss is freed only past boss_free_m (it walks a roam loop). Ambient creatures and
## fish really are combat targets now (ambient_pack.gd / fish_school.gd wrap members in ambient_critter.gd).
## Added by one line in scripts/hub_main.gd _ready().
## build-1-40 C0 (2026-10-20, PROVISIONAL): while an adventure (Campaign profile) is active the legacy wildlife monsters
## neither spawn nor stay (the living ones leave, out of the combat targets), so they pay no legacy drops or XP there;
## the campaign's own creatures come from the EncounterDirector. Packs, fish, NPCs and flora stay as ambience.

const Hab := preload("res://scripts/ambient/habitat_map.gd")
const U := preload("res://scripts/ambient/ambient_util.gd")
const Pack := preload("res://scripts/ambient/ambient_pack.gd")
const School := preload("res://scripts/ambient/fish_school.gd")
const Npc := preload("res://scripts/ambient/ambient_npc.gd")
const Monster := preload("res://scripts/ambient/ambient_monster.gd")
const Flora := preload("res://scripts/ambient/ambient_flora.gd")
const CLEARING := Vector3(0.0, 0.0, 26.0)
const GARAGE := Vector3.ZERO

var budget: Dictionary = {}
var kinds: Dictionary = {}
var monster_cfg: Dictionary = {}
var hab: RefCounted
var flora: Node3D
var packs: Array = []
var schools: Array = []
var npcs: Dictionary = {}       # npc kind -> node
var monsters: Dictionary = {}   # zone id -> node
var spawned_total: int = 0
var _dead_until: Dictionary = {}   # slot key -> msec when the slot may spawn again
var _dying: Array = []             # dead monsters waiting to retire
var freed_total: int = 0
## Tests: follow this point instead of the player (use_focus), and force the time of day (-1 = real).
var use_focus: bool = false
var focus: Vector3 = Vector3.ZERO
var night_override: float = -1.0
var models_used: Dictionary = {}   # kind -> model path actually used
var _rng := RandomNumberGenerator.new()
var _village_keep: Array = []   # [Vector3 centre, keep-out radius] per placed village (villages, Oct 13)
var _slow: float = 0.0
var _turn: int = 0
var _zone_kind: Dictionary = {}    # zone id -> monster kind


func _ready() -> void:
	name = "AmbientLife"
	_rng.randomize()
	budget = _json("res://data/life/ambient_budget.json")
	kinds = _json("res://data/life/ambient_kinds.json")
	monster_cfg = _json("res://data/life/monsters.json").get("kinds", {})
	_load_village_keep()
	hab = Hab.new()
	hab.load_file()
	hab.terrain_data = _find_terrain_data()
	for mk: String in monster_cfg:
		for z: Variant in (monster_cfg[mk] as Dictionary).get("zones", []):
			_zone_kind[str(z)] = mk
	flora = Flora.new()
	flora.name = "ExtraFlora"
	flora.extra_m = float(budget.get("flora_extra_m", 40.0))
	flora.set("swap", kinds.get("flora_models", {}))
	add_child(flora)
	flora.load_file()


func _json(path: String) -> Dictionary:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		push_error("ambient_life: can't open %s" % path)
		return {}
	var d: Variant = JSON.parse_string(f.get_as_text())
	return d if d is Dictionary else {}


func _find_terrain_data() -> Object:
	var scene := get_tree().current_scene if get_tree() else null
	var root: Node = scene if scene else get_parent()
	if root == null:
		return null
	for t: Node in root.find_children("*", "Terrain3D", true, false):
		var d: Object = t.get("data")
		if d and d.has_method("get_height"):
			return d
	return null


## Villages (Oct 13): monsters and creature packs never spawn inside a village or within village_keep_out_m of its fence.
func _load_village_keep() -> void:
	_village_keep.clear()
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/villages.json")) if FileAccess.file_exists("res://data/world8k/villages.json") else null
	if not (data is Dictionary):
		return
	for v: Dictionary in (data as Dictionary).get("villages", []):
		var c: Variant = v.get("centre")
		if c is Array and (c as Array).size() >= 2:
			_village_keep.append([Vector3(float(c[0]), 0.0, float(c[1])), float(v.get("radius_m", 15.0)) + _b("village_keep_out_m", 30.0)])
	# Layout v2 (world-build, Oct 14): the hub, holds and start camps are safe ground too.
	var s: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/layout_v2_sites.json")) if FileAccess.file_exists("res://data/world8k/layout_v2_sites.json") else null
	if s is Dictionary:
		for k: String in (s as Dictionary).keys():
			var e: Variant = (s as Dictionary)[k]
			if e is Dictionary and (e as Dictionary).has("pad_r"):
				_village_keep.append([Vector3(float(e["x"]), 0.0, float(e["z"])), float(e["pad_r"]) + _b("village_keep_out_m", 30.0)])


func _in_village(p: Vector3) -> bool:
	for k: Array in _village_keep:
		if LifeUtil.flat_distance(p, k[0]) < float(k[1]):
			return true
	return false


func _b(key: String, def: float) -> float:
	return float(budget.get(key, def))


func centre() -> Vector3:
	if use_focus:
		return focus
	var p := LifeUtil.player(get_tree())
	return p.global_position if p else CLEARING


func night() -> float:
	return night_override if night_override >= 0.0 else LifeUtil.night_amount(get_tree())


func _process(delta: float) -> void:
	if hab == null or not hab.ok:
		return
	if hab.terrain_data == null:
		hab.terrain_data = _find_terrain_data()
	var at := centre()
	# one kind of spawn work per frame, in turn
	_turn = (_turn + 1) % 4
	match _turn:
		0:
			_try_pack(at)
		1:
			_try_school(at)
		2:
			if _campaign_active():
				_retire_monsters()
			else:
				_try_monster(at)
		3:
			_fixed_spots(at)
	_slow -= delta
	if _slow <= 0.0:
		_slow = 0.25
		_free_far(at)
		_animate_nearest(at)
		flora.update(at)


# --- creatures ---------------------------------------------------------------------------------------------

func creature_count() -> int:
	var n := 0
	for p: Node in packs:
		n += (p as Node).get("members").size()
	return n


func fish_count() -> int:
	var n := 0
	for s: Node in schools:
		n += (s as Node).get("members").size()
	return n


func _out_of_sight(p: Vector3, d: float) -> bool:
	if d >= _b("spawn_in_view_min_m", 95.0):
		return true
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam == null or use_focus:
		return true
	return not cam.is_position_in_frustum(p + Vector3.UP)


func _sample(at: Vector3, r_max: float) -> Vector3:
	var a := _rng.randf() * TAU
	var r_min := _b("spawn_min_m", 45.0)
	var d := sqrt(_rng.randf_range(r_min * r_min, r_max * r_max))
	return at + Vector3(cos(a) * d, 0.0, sin(a) * d)


func _time_ok(t: String) -> bool:
	var n := night()
	return t == "any" or (t == "night" and n >= 0.5) or (t == "day" and n < 0.5)


func _try_pack(at: Vector3) -> void:
	if packs.size() >= int(_b("max_creature_groups", 7)):
		return
	var room := int(_b("max_creatures", 22)) - creature_count()
	if room <= 0:
		return
	var table: Dictionary = kinds.get("creatures", {})
	var r := _b("creature_radius_m", 150.0)
	for _i in int(_b("tries_per_frame", 6)):
		var p := _sample(at, r)
		if LifeUtil.flat_distance(p, CLEARING) < _b("clearing_keep_out_m", 160.0) or _in_village(p):
			continue
		var h: String = hab.habitat(p.x, p.z)
		if h == "":
			continue
		if _near_any(packs, p, 35.0):
			continue
		var options: Array = []
		var total := 0.0
		for k: String in table:
			var kc: Dictionary = table[k]
			if not _time_ok(str(kc.get("time", "any"))):
				continue
			if not hab.matches(p.x, p.z, str(kc.get("habitat", ""))):
				continue
			if _groups_of(packs, k) >= int(kc.get("max_groups", 99)):
				continue
			options.append(k)
			total += float(kc.get("weight", 1.0))
		if options.is_empty():
			continue
		var pick := _weighted(options, table, total)
		var c: Dictionary = table[pick]
		var model := U.first_model(c.get("models", []))
		if model == "":
			continue
		p.y = hab.ground_y(p.x, p.z)
		if not _out_of_sight(p, LifeUtil.flat_distance(p, at)):
			continue
		var g: Array = c.get("group", [1, 2])
		var count := mini(_rng.randi_range(int(g[0]), int(g[1])), room)
		var pack := Pack.new()
		add_child(pack)
		pack.setup(pick, c, p, hab, model, count, _rng.randi(), _b("fade_in_s", 1.2))
		packs.append(pack)
		models_used[pick] = model
		spawned_total += 1
		return


func _weighted(options: Array, table: Dictionary, total: float) -> String:
	var x := _rng.randf() * total
	for k: String in options:
		x -= float((table[k] as Dictionary).get("weight", 1.0))
		if x <= 0.0:
			return k
	return options[-1]


func _near_any(list: Array, p: Vector3, d: float) -> bool:
	for n: Node3D in list:
		if is_instance_valid(n) and LifeUtil.flat_distance((n.get("home") if n.get("home") != null else n.global_position), p) < d:
			return true
	return false


# --- fish ---------------------------------------------------------------------------------------------------

func _try_school(at: Vector3) -> void:
	if schools.size() >= int(_b("max_fish_schools", 6)):
		return
	var room := int(_b("max_fish", 34)) - fish_count()
	if room <= 0:
		return
	var table: Dictionary = kinds.get("fish", {})
	var r := _b("fish_radius_m", 80.0)
	for _i in int(_b("tries_per_frame", 6)):
		var a := _rng.randf() * TAU
		var d := _rng.randf_range(12.0, r)
		var p := at + Vector3(cos(a) * d, 0.0, sin(a) * d)
		if not hab.fishable(p.x, p.z):
			continue
		if LifeUtil.flat_distance(p, CLEARING) < _b("fish_keep_out_m", 120.0):
			continue
		var wn: String = hab.water_name(p.x, p.z)
		var close := false
		for s: Node3D in schools:
			if LifeUtil.flat_distance(s.global_position, p) < 18.0:
				close = true
		if close:
			continue
		var options: Array = []
		var total := 0.0
		for k: String in table:
			var kc: Dictionary = table[k]
			if str(kc.get("needs", "fish")) == "deep" and not hab.fishable(p.x, p.z, true):
				continue
			var only: Array = kc.get("only_in", [])
			if not only.is_empty() and not wn in only:
				continue
			if _groups_of(schools, k) >= int(kc.get("max_groups", 99)):
				continue
			options.append(k)
			total += float(kc.get("weight", 1.0))
		if options.is_empty():
			continue
		var pick := _weighted(options, table, total)
		var c: Dictionary = table[pick]
		var model := U.first_model(c.get("models", []))
		if model == "":
			continue
		var cnt: Array = c.get("count", [1, 1])
		var school := School.new()
		add_child(school)
		school.setup(pick, c, p, hab, model, mini(_rng.randi_range(int(cnt[0]), int(cnt[1])), room), _rng.randi(), _b("fade_in_s", 1.2))
		schools.append(school)
		models_used[pick] = model
		spawned_total += 1
		return


func _groups_of(list: Array, k: String) -> int:
	var n := 0
	for x: Node in list:
		if str(x.get("kind")) == k:
			n += 1
	return n


# --- NPCs and monsters at fixed spots ------------------------------------------------------------------------

func _npc_anchor(c: Dictionary) -> Vector3:
	if c.has("camp"):
		return Hab.v3(hab.find_camp(str(c["camp"])).get("pos", [0, 0, 0]))
	var st: Dictionary = hab.find_stretch(str(c.get("stretch", "")))
	var a: Array = hab.trail_point(str(st.get("trail", "")), (float(st.get("from_s", 0.0)) + float(st.get("to_s", 0.0))) * 0.5)
	return a[0]


func _fixed_spots(at: Vector3) -> void:
	var r := _b("creature_radius_m", 150.0)
	var table: Dictionary = kinds.get("npcs", {})
	for k: String in table:
		if npcs.has(k) or npcs.size() >= int(_b("max_npcs", 6)):
			continue
		var c: Dictionary = table[k]
		var reach := r
		if c.has("stretch"):
			var st: Dictionary = hab.find_stretch(str(c["stretch"]))
			reach += (float(st.get("to_s", 0.0)) - float(st.get("from_s", 0.0))) * 0.5
		if LifeUtil.flat_distance(_npc_anchor(c), at) > reach:
			continue
		var model := U.first_model(c.get("models", []))
		if model == "":
			continue
		var n := Npc.new()
		add_child(n)
		n.setup(k, c, hab, model, _rng.randi(), _b("fade_in_s", 1.2))
		npcs[k] = n
		models_used[k] = model
		spawned_total += 1
		return   # one per frame


## build-1-40 C0: true while an adventure profile is playing (Campaign autoload).
func _campaign_active() -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("is_active"))


## build-1-40 C0: every living legacy monster leaves now (its slot is free again once the adventure ends).
func _retire_monsters() -> void:
	if monsters.is_empty():
		return
	for mv: Variant in monsters.values():
		if is_instance_valid(mv):
			(mv as Node).call("leave")
			freed_total += 1
	monsters.clear()


## Wildlife (Oct 13, 2026): one monster per call at most. Picks a nearby zone with a free slot, a spot inside it
## (dry, walkable, out of sight, outside the garage keep-out) and a kind from the zone's list (tier caps respected).
func _try_monster(at: Vector3) -> void:
	if monsters.size() >= int(_b("max_monsters", 22)):
		return
	var rm := _b("monster_radius_m", 300.0)
	var near: Array = hab.zones_near(at.x, at.z, rm + 100.0)
	if near.is_empty():
		return
	var now := Time.get_ticks_msec()
	var keep := _b("monster_min_from_garage_m", 130.0)
	for _i in int(_b("tries_per_frame", 6)):
		var z: Dictionary = near[_rng.randi() % near.size()]
		var zid := str(z.get("id", ""))
		var key := ""
		for s in int(z.get("slots", 1)):
			var k2 := "%s#%d" % [zid, s]
			if not monsters.has(k2) and int(_dead_until.get(k2, 0)) <= now:
				key = k2
				break
		if key == "":
			continue
		var zc := Hab.v3(z.get("centre", [0, 0, 0]))
		var a := _rng.randf() * TAU
		var d := sqrt(_rng.randf()) * float(z.get("radius", 100.0)) * 0.85
		var p := zc + Vector3(cos(a) * d, 0.0, sin(a) * d)
		var dp := LifeUtil.flat_distance(p, at)
		if dp > rm or dp < _b("spawn_min_m", 45.0) or LifeUtil.flat_distance(p, GARAGE) < keep or _in_village(p):
			continue
		if hab.habitat(p.x, p.z) == "":
			continue
		p.y = hab.ground_y(p.x, p.z)
		if not _out_of_sight(p, dp):
			continue
		var mk := _pick_monster_kind(_zone_kinds(zid, z), z.get("kind_weights", {}))
		if mk == "":
			continue
		var c: Dictionary = monster_cfg[mk]
		var model := U.first_model(c.get("models", []))
		if model == "":
			continue
		var home := {"id": key, "centre": [p.x, p.y, p.z], "radius": minf(float(z.get("radius", 100.0)), 70.0)}
		var m := Monster.new()
		m.managed = true
		m.garage_keep_m = keep
		add_child(m)
		m.setup(mk, c, home, hab, model, _rng.randi(), _b("fade_in_s", 1.2))
		monsters[key] = m
		m.died.connect(_on_monster_died.bind(key, float(c.get("respawn_s", 60.0))))
		m.retired.connect(_on_monster_retired)
		models_used[mk] = model
		spawned_total += 1
		return


func _zone_kinds(zid: String, z: Dictionary) -> Array:
	var ks: Variant = z.get("kinds")
	if ks is Array and not (ks as Array).is_empty():
		return ks
	return [_zone_kind[zid]] if _zone_kind.has(zid) else []


## zw: optional per-zone weight multipliers (zone "kind_weights": {kind: x}); a kind not listed keeps x 1.0.
## Used for signature creatures: full weight in their home biomes, a small share everywhere else (Oct 13, 2026).
func _pick_monster_kind(list: Array, zw: Variant = {}) -> String:
	var mult: Dictionary = zw if zw is Dictionary else {}
	var caps: Dictionary = budget.get("tier_caps", {})
	var tiers := {}
	for m: Node in monsters.values():
		var t := str(m.get("size_tier"))
		tiers[t] = int(tiers.get(t, 0)) + 1
	var options: Array = []
	var total := 0.0
	for k: Variant in list:
		var c: Dictionary = monster_cfg.get(str(k), {})
		if c.is_empty() or U.first_model(c.get("models", [])) == "":
			continue
		var t := str(c.get("size", "medium"))
		if int(tiers.get(t, 0)) >= int(caps.get(t, 99)):
			continue
		var w := float(c.get("weight", 1.0)) * float(mult.get(str(k), 1.0))
		if w <= 0.0:
			continue
		options.append(str(k))
		total += w
	if options.is_empty():
		return ""
	var x := _rng.randf() * total
	for k: String in options:
		x -= float((monster_cfg[k] as Dictionary).get("weight", 1.0)) * float(mult.get(k, 1.0))
		if x <= 0.0:
			return k
	return options[-1]


## A dead monster frees its slot at once (the cap counts the living); the slot rests for the kind's respawn time.
func _on_monster_died(target: Node, key: String, respawn_s: float) -> void:
	_dead_until[key] = Time.get_ticks_msec() + int(respawn_s * 1000.0)
	if monsters.get(key) == target:
		monsters.erase(key)
	_dying.append(target)


func _on_monster_retired(target: Node) -> void:
	_dying.erase(target)

# --- freeing and animating -------------------------------------------------------------------------------

func _free_far(at: Vector3) -> void:
	var f := _b("free_beyond_factor", 1.3)
	var rc := _b("creature_radius_m", 150.0) * f
	var rf := _b("fish_radius_m", 80.0) * f
	for i in range(packs.size() - 1, -1, -1):
		var p: Node3D = packs[i]
		var d := LifeUtil.flat_distance(p.get("home"), at)
		var wrong_time := not _time_ok(str((p.get("cfg") as Dictionary).get("time", "any"))) and d > 40.0
		if d > rc or wrong_time:
			packs.remove_at(i)
			p.call("leave")
			freed_total += 1
	for i in range(schools.size() - 1, -1, -1):
		var s: Node3D = schools[i]
		if LifeUtil.flat_distance(s.global_position, at) > rf:
			schools.remove_at(i)
			s.call("leave")
			freed_total += 1
	var table: Dictionary = kinds.get("npcs", {})
	for k: String in npcs.keys():
		var n: Node3D = npcs[k]
		var reach := rc
		var c: Dictionary = table.get(k, {})
		if c.has("stretch"):
			var st: Dictionary = hab.find_stretch(str(c["stretch"]))
			reach += (float(st.get("to_s", 0.0)) - float(st.get("from_s", 0.0))) * 0.5 * f
		if LifeUtil.flat_distance(_npc_anchor(c), at) > reach:
			npcs.erase(k)
			n.call("leave")
			freed_total += 1
	var rmf := _b("monster_radius_m", 300.0) * f
	for zid: String in monsters.keys():
		var m: Node3D = monsters[zid]
		# a world boss out on its roam loop stays while the player is anywhere near (boss_free_m)
		var lim := maxf(rmf, _b("boss_free_m", 700.0)) if (m.get("is_boss") == true) else rmf
		if LifeUtil.flat_distance(m.global_position, at) > lim:
			monsters.erase(zid)
			m.call("leave")
			freed_total += 1


## Level of detail (creature-behaviour fix, Oct 14, 2026; it used to be animate-or-freeze, which made far creatures move
## in jumps and a boss over 100 m away slide without its clip). Nearest first:
##  - within full_rate_m (fish: fish_animate_m) a thing thinks and animates every frame, until max_animated is used up;
##  - farther ones think every mid_interval_s (up to mid_m) or far_interval_s, each on its own beat, glide smoothly in
##    between, and keep their clip looping at that rate (up to max_cheap_animated; past that the pose holds, still gliding);
##  - world bosses always run every frame and don't count against the caps;
##  - NPCs keep the old on/off (animate_m).
func _animate_nearest(at: Vector3) -> void:
	var full_m := _b("full_rate_m", 60.0)
	var all: Array = []
	for n: Node3D in packs:
		var p: Vector3 = n.get("home")
		all.append([LifeUtil.flat_distance(p, at), n, full_m])
	for n: Node3D in schools:
		all.append([LifeUtil.flat_distance(n.global_position, at), n, minf(_b("fish_animate_m", 40.0), full_m)])
	for n: Node3D in npcs.values():
		all.append([LifeUtil.flat_distance(n.global_position, at), n, _b("animate_m", 70.0)])
	for n: Node3D in monsters.values():
		all.append([LifeUtil.flat_distance(n.global_position, at), n, full_m])
	all.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	var left := int(_b("max_animated", 48))
	var cheap_left := int(_b("max_cheap_animated", 60))
	var mid_m := _b("mid_m", 150.0)
	for e: Array in all:
		var n: Node = e[1]
		var d := float(e[0])
		if not n.has_method("set_lod"):
			# NPCs: on when near, off when far (as before)
			var want := d < float(e[2])
			if want:
				n.call("set_animating", true)
				var c := int(n.call("animated_count"))
				if c > left:
					n.call("set_animating", false)
				else:
					left -= c
			else:
				n.call("set_animating", false)
			continue
		if (n.get("is_boss") == true):
			n.call("set_lod", true, 0.0, true)
			continue
		var cost := int(n.call("lod_cost"))
		var full := d < float(e[2]) and cost <= left
		if full:
			left -= cost
		var anim := full or cost <= cheap_left
		if anim and not full:
			cheap_left -= cost
		n.call("set_lod", full, _b("mid_interval_s", 0.15) if d < mid_m else _b("far_interval_s", 0.3), anim, _b("cheap_anim_interval_s", 0.1))


## Things on the cheap far clip (tests and stats).
func cheap_animated_total() -> int:
	var n := 0
	for list: Array in [packs, schools, monsters.values()]:
		for x: Node in list:
			if x.has_method("cheap_count"):
				n += int(x.call("cheap_count"))
	return n


func animated_total() -> int:
	var n := 0
	for list: Array in [packs, schools, npcs.values(), monsters.values()]:
		for x: Node in list:
			n += int(x.call("animated_count"))
	return n


func stats() -> Dictionary:
	var by_kind := {}
	for p: Node in packs:
		by_kind[p.get("kind")] = int(by_kind.get(p.get("kind"), 0)) + p.get("members").size()
	for s: Node in schools:
		by_kind[s.get("kind")] = int(by_kind.get(s.get("kind"), 0)) + s.get("members").size()
	return {"packs": packs.size(), "creatures": creature_count(), "schools": schools.size(), "fish": fish_count(),
		"npcs": npcs.size(), "monsters": monsters.size(), "dying": _dying.size(), "animated": animated_total(), "cheap_animated": cheap_animated_total(), "flora_chunks": flora.built.size(),
		"flora_plants": flora.instance_count(), "by_kind": by_kind, "spawned": spawned_total, "freed": freed_total}


## Clears everything now (tests, or a scene change).
func clear_all() -> void:
	for list: Array in [packs, schools, npcs.values(), monsters.values()]:
		for x: Node in list:
			x.queue_free()
	for x: Node in _dying:
		if is_instance_valid(x):
			x.queue_free()
	_dying.clear()
	packs.clear()
	schools.clear()
	npcs.clear()
	monsters.clear()
