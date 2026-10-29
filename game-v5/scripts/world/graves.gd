extends Node
## Graves and player defeat (first-playable S3, 2026-10-29). Canon 43, 44:99, 55:37 and
## data/campaign/opening_grave_candidates.json (copy of canon opening_grave_candidates.csv):
## three STANDIN_GRAVE memorials, HOME [12,0,32], CAMP [-36,0,-15] and ROAD [-48,0,-28] from their site roots
## (ordinary waygraves; no implication the family died). Player HP still lives on OpeningMQ01 (hp / max_hp); every
## damage to the player goes through hurt() here:
## - guards first (PlayerMelee.incoming: Shield Turn block/counter, Iron Guard -45 % frontal);
## - at 0 HP: respawn at the NEAREST grave with 25 % health, items kept, active effects cleared, cooldown deadlines
##   still running; listeners (the encounter, the clash) reset only their own active attempt.
## Optional rest at a grave: 8 s uninterrupted, heals to full, stops on damage; no XP, resource or cooldown change.
## recovery.hp is written to quests.campaign on defeat (critical checkpoint).

signal defeated(grave_id: String)
signal damaged(amount: int)

const StandIn := preload("res://scripts/world/standin_actor.gd")
const InteractionScript := preload("res://scripts/quest/interaction.gd")
const CANDIDATES := "res://data/campaign/opening_grave_candidates.json"
const RESPAWN_FRACTION := 0.25
const REST_S := 8.0

var host: Node = null
var op: Node = null              ## OpeningMQ01 (hp, max_hp, sites, note)
var melee: Node = null
var graves: Dictionary = {}      ## grave id -> world position (ground)
var resting_left: float = -1.0
var deaths: int = 0
var last_grave: String = ""


func _init() -> void:
	name = "Graves"


func setup(p_host: Node, p_op: Node, p_melee: Node) -> void:
	host = p_host
	op = p_op
	melee = p_melee
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(CANDIDATES))
	var sites: RefCounted = op.get("sites")
	for r: Variant in (rows if rows is Array else []):
		var root: Vector3 = sites.call("pos", str(r.site))
		var off: Array = JSON.parse_string(str(r.candidate_local_offset_metres)) if r.candidate_local_offset_metres is String else r.candidate_local_offset_metres
		var x := root.x + float(off[0])
		var z := root.z + float(off[2])
		var at := Vector3(x, float(sites.call("ground", x, z)), z)
		graves[str(r.id)] = at
		var g := StandIn.box("GRAVE_" + str(r.id).trim_prefix("OPEN_GRAVE_"), "waygrave (respawn, rest)", Vector3(0.6, 1.1, 0.25), Color(0.42, 0.42, 0.4))
		g.position = at
		host.world.add_child(g)
		var it: Node3D = InteractionScript.Interactable.new(str(r.id), "rest", "the waygrave")
		it.position = at
		it.set("on_use", func(_p: Node3D) -> void: start_rest())
		it.set("available", func() -> bool: return int(op.get("hp")) < int(op.get("max_hp")) and resting_left < 0.0)
		host.world.add_child(it)


func player() -> Node3D:
	return host.get("player") as Node3D


func nearest(at: Vector3) -> String:
	var best := ""
	var bd := INF
	for id: String in graves:
		var d := (graves[id] as Vector3).distance_to(at)
		if d < bd:
			bd = d
			best = id
	return best


## Damage to the player from `source` (a creature or null for scene damage like debris). Returns damage taken.
func hurt(amount: int, source: Node3D = null) -> int:
	var dmg := amount
	if melee != null and source != null:
		dmg = int(melee.call("incoming", amount, source))
	if dmg <= 0:
		return 0
	if resting_left >= 0.0:
		resting_left = -1.0
		op.call("note", "Rest interrupted.")
	op.set("hp", maxi(int(op.get("hp")) - dmg, 0))
	damaged.emit(dmg)
	if int(op.get("hp")) <= 0:
		_defeat()
	return dmg


func heal(amount: int) -> int:
	var before := int(op.get("hp"))
	op.set("hp", mini(before + maxi(amount, 0), int(op.get("max_hp"))))
	return int(op.get("hp")) - before


func _defeat() -> void:
	var p := player()
	var g := nearest(p.global_position)
	last_grave = g
	deaths += 1
	if melee != null:
		melee.call("clear_effects")
	op.set("hp", maxi(int(round(int(op.get("max_hp")) * RESPAWN_FRACTION)), 1))
	var at: Vector3 = graves[g] + Vector3(0, 0, 1.5)
	at.y = float(op.get("sites").call("ground", at.x, at.z)) + 0.15
	p.global_position = at
	p.velocity = Vector3.ZERO
	var c: Node = op.get("campaign")
	c.submit_now("defeat:%d:%d" % [int(c.revision()), deaths], {"type": "set", "section": "recovery", "key": "hp", "value": int(op.get("hp"))})
	op.call("note", "You were defeated. You wake at the waygrave with a quarter of your health. Everything you carry is still yours.")
	defeated.emit(g)


func start_rest() -> void:
	resting_left = REST_S
	op.call("note", "Resting at the waygrave (8 s). Damage stops the rest.")


func _physics_process(delta: float) -> void:
	if resting_left < 0.0:
		return
	resting_left -= delta
	if resting_left < 0.0:
		heal(int(op.get("max_hp")))
		op.call("note", "Rested. Health restored.")
