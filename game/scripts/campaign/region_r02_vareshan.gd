extends "res://scripts/campaign/region_r02_depot.gd"
## Vareshan's hunt ground, W02 (build-1-40 D5, 2026-10-20, PROVISIONAL). One hub module, mounted from scripts/hub_main.gd
## _ready with one line AFTER the depot and BEFORE the npc spawner:
##   preload("res://scripts/campaign/region_r02_vareshan.gd").mount_vareshan(self)   # build-1-40 D5: W02 arena
## It reuses the depot module's helpers (art lookup, MultiMesh flora scatter, greybox boxes, labels) by extending it;
## it overrides _ready, build, _disable_auto and _process, so none of the depot's own blocks or hooks run here.
## Light mode (Tyler 2026-10-20: no asset building or new imports): greybox ledges plus already imported flora and rocks.
## Why an arena next to the site: the canon W02 point (designer candidate, collision unverified) sits on a 43-degree slope
## with 32 m of relief. This module searches rings around it for the nearest dry spot whose centre and rim are no
## steeper than FLAT_DEG and fights there (PROVISIONAL). Canon response "separate pack pressure using the ravine's broad
## ledges, not a lethal jump requirement": three broad, low greybox ledges on the arena rim (step-up height, no drops).
## Canon warning ("the pack pauses while the dominant animal lifts its muzzle") is shown as a sign line at the arena edge.
## Quest hook (only in an adventure, optional hunt): W02 never auto-starts at its canon point; when the player is within
## ACTIVATE_M of the arena, class level is at least the canon band's low end (32) and W02 is unresolved, this module
## spawns it at the arena (EncounterDirector.activate). Kill XP (x5 named boss) and LOOT_W02 come from the director.
## Not built: the 20-minute respawn of a different individual (canon "repeat") and the 80 m respawn safety; the director
## resolves each scripted individual once (OPEN-QUESTION for the director's owner).

const V_SELF_PATH := "res://scripts/campaign/region_r02_vareshan.gd"
const V_NODE_NAME := "VareshanArenaR02"
const BOSS_ENC := "W02"
const BOSS_IND := "W02#1"
const W02_FALLBACK := Vector3(2350.0, 86.3, 2770.0)
const MIN_LEVEL := 32
const FLAT_DEG := 12.0
const ARENA_R := 14.0
const SEARCH_MAX_M := 220.0
const ACTIVATE_M := 45.0

var arena: Vector3 = Vector3.ZERO
var canon_point: Vector3 = Vector3.ZERO
var arena_offset_m: float = 0.0
var ledges: Array[Vector3] = []
var spawned_here: bool = false
var spawns: int = 0


static func mount_vareshan(host: Node) -> Node3D:
	var have := host.get_node_or_null(NodePath(V_NODE_NAME)) as Node3D
	if have:
		return have
	var s := load(V_SELF_PATH) as GDScript
	var n := s.new() as Node3D
	host.add_child(n)
	return n


func _ready() -> void:
	name = V_NODE_NAME
	top_level = true
	global_transform = Transform3D.IDENTITY
	build()
	_disable_auto.call_deferred()


func _flat_ring(x: float, z: float) -> bool:
	if not is_finite(_dry(x, z, FLAT_DEG)):
		return false
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		if not is_finite(_dry(x + cos(a) * ARENA_R, z + sin(a) * ARENA_R, FLAT_DEG)):
			return false
	return true


func _find_arena(c: Vector3) -> Vector3:
	if _flat_ring(c.x, c.z):
		return Vector3(c.x, _ground(c.x, c.z, c.y), c.z)
	var r := 10.0
	while r <= SEARCH_MAX_M:
		var n := maxi(8, int(TAU * r / 10.0))
		for i: int in n:
			var a := TAU * float(i) / float(n)
			var x := c.x + cos(a) * r
			var z := c.z + sin(a) * r
			if _flat_ring(x, z):
				return Vector3(x, _ground(x, z, c.y), z)
		r += 10.0
	notes.append("no flat ring within %d m of W02; the canon point is used" % int(SEARCH_MAX_M))
	return Vector3(c.x, _ground(c.x, c.z, c.y), c.z)


func build() -> void:
	if built:
		return
	built = true
	var t0 := Time.get_ticks_msec()
	_load_art()
	var s: Variant = _site(BOSS_ENC)
	canon_point = s if s is Vector3 else W02_FALLBACK
	if not (s is Vector3):
		notes.append("no QuestRunner site for W02; placements fallback used")
	arena = _find_arena(canon_point)
	arena_offset_m = Vector2(arena.x, arena.z).distance_to(Vector2(canon_point.x, canon_point.z))
	_keep.append(Vector2(arena.x, arena.z))
	_ledges()
	var rng := _seeded("W02:flora")
	var c := Vector2(arena.x, arena.z)
	_scatter("W02", c, ARENA_R + 10.0, 60.0, 30, "tall", TALLS, 9.0, 16.0, rng)
	_scatter("W02", c, ARENA_R + 4.0, 50.0, 26, "mid", MIDS, 3.5, 6.0, rng)
	_scatter("W02", c, ARENA_R + 1.0, 48.0, 80, "shrub", SHRUBS, 0.8, 1.8, rng)
	_scatter("W02", c, CENTRE_CLEAR_M, 40.0, 40, "ground", GROUNDS, 0.3, 0.6, rng)
	_scatter("W02", c, ARENA_R + 2.0, 55.0, 16, "rock", ROCKS, 1.5, 4.0, rng)
	_flush_mm()
	build_ms = Time.get_ticks_msec() - t0
	stats["build_ms"] = build_ms
	stats["ledges"] = ledges.size()
	stats["arena_offset_m"] = snappedf(arena_offset_m, 0.1)
	stats["canon_slope_deg"] = snappedf(_slope(canon_point.x, canon_point.z), 0.1)
	stats["arena_slope_deg"] = snappedf(_slope(arena.x, arena.z), 0.1)
	stats["missing_assets"] = missing_assets.size()


## Three broad, low ledges on the rim (0.45-0.9 m step, 7 x 4 m tops): space to split the pack, nothing to fall from.
func _ledges() -> void:
	var parent := _holder("Arena")
	var stone := _mat("w02_ledge", Color(0.45, 0.43, 0.4))
	for i: int in 3:
		var a := TAU * (float(i) / 3.0) + 0.4
		var p := Vector2(arena.x, arena.z) + Vector2(cos(a), sin(a)) * (ARENA_R - 2.0)
		var g := _ground(p.x, p.y, arena.y)
		var h := 0.45 + 0.225 * float(i)
		var lo := minf(g, arena.y) - 0.6
		var size := Vector3(7.0, (g + h) - lo, 4.0)
		_box_mesh(parent, Vector3(p.x, lo + size.y * 0.5, p.y), size, stone, true, "Ledge%d" % (i + 1), -a + PI * 0.5)
		ledges.append(Vector3(p.x, g + h, p.y))
	var edge := Vector2(arena.x, arena.z) + Vector2(cos(-0.6), sin(-0.6)) * (ARENA_R + 1.5)
	_label(parent, Vector3(edge.x, _ground(edge.x, edge.y, arena.y) + 2.2, edge.y),
		"Vareshan's ground (W02, optional hunt)\nThe pack pauses while the dominant animal lifts its muzzle.\nSTAND-IN arena", 40.0)


func _disable_auto() -> void:
	var ed := _director()
	if ed:
		ed.call("set_auto", BOSS_ENC, false)


func _process(delta: float) -> void:
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var camp := get_node_or_null(^"/root/Campaign")
	if camp == null or not bool(camp.call("is_active")):
		return
	var ed := _director()
	if ed == null or bool(ed.call("is_encounter_resolved", BOSS_ENC)) or ed.call("live_node", BOSS_IND) != null:
		return
	if int(camp.call("level_of_class")) < MIN_LEVEL:
		return
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null or p.global_position.distance_to(arena) > ACTIVATE_M:
		return
	var got: Array = ed.call("activate", BOSS_ENC, arena + Vector3(0.0, 0.2, 0.0))
	if not got.is_empty():
		spawned_here = true
		spawns += got.size()
		_flash("The pack pauses while the dominant animal lifts its muzzle.")
