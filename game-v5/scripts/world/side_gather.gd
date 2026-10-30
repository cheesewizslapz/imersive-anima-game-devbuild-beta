extends "res://scripts/quest/side_quest.gd"
## Provisional opening skill quests (Tyler 2026-10-30, DECISION-LOG): "Firewood for the inn" (Dena, 6 Thaelun wood)
## and "Ore for the smith" (Ketta, 4 Veyrite ore). Canon has no opening gathering side quests, so the lines are
## PROVISIONAL and written in the givers' canon voices (NPC323: practical welcome; NPC003: blunt smith). Reward is the
## canon side-quest formula. Progress is a recount of the bag (items carried before accepting count at once); the
## items are handed over at the turn-in, after the reward batch commits.
## The Ford-side nodes (FORD_*) stand by the pasture road so neither quest sends the player back to the homestead.

var item: String = ""
var need: int = 0
var item_name: String = ""
var after_beat: String = "OPEN_DONE"
var node_hint: Vector2 = Vector2.ZERO


static func firewood() -> Node:
	var q: Node = load("res://scripts/world/side_gather.gd").new()
	q.qid = "SQ_FIREWOOD"
	q.title = "Firewood for the inn"
	q.giver = "OPEN_DENA"
	q.speaker = "NPC323"
	q.item = "M_WOODCUTTING_01"
	q.need = 6
	q.item_name = "Thaelun wood"
	q.node_hint = Vector2(398, 204)
	q.offer_line = "The hearth eats more than the guests. Six lengths of Thaelun wood would see us through the week, if you have an axe and an hour."
	q.return_line = "That will keep the fire honest until the next cart. Sit by it tonight; you cut it."
	return q


static func ore() -> Node:
	var q: Node = load("res://scripts/world/side_gather.gd").new()
	q.qid = "SQ_ORE"
	q.title = "Ore for the smith"
	q.giver = "OPEN_KETTA"
	q.speaker = "NPC003"
	q.item = "M_MINING_01"
	q.need = 4
	q.item_name = "Veyrite ore"
	q.node_hint = Vector2(389, 176)
	q.offer_line = "My last load of Veyrite went into Bartle's wheel. There is a seam showing by the pasture road. Bring me four pieces and I will not ask how you swung the pick."
	q.return_line = "Good stone. Clean breaks. You can come and watch it become something useful."
	return q


func _init() -> void:
	stages = [{"flag": "", "text": ""}]


func setup(director: Node) -> void:
	stages = [{"flag": qid + "_gathered", "text": "Gather %s" % item_name}]
	super(director)


func gate() -> bool:
	return road.beat() == after_beat


func have() -> int:
	return int(campaign.inventory.count(item)) if campaign.inventory != null else 0


func stage_index() -> int:
	return 0 if have() < need else 1


func can_turn_in() -> bool:
	return have() >= need


func stage_text(_i: int) -> String:
	return "Gather %s (%d/%d)" % [item_name, mini(have(), need), need]


func target_for(_i: int) -> Vector3:
	# The nearest standing node of the right kind; else the Ford-side group.
	var sr: Node = host.get("starter_resources")
	var best := Vector3.ZERO
	var best_d := INF
	var p: Node3D = road.player()
	if sr != null and p != null:
		for n: Variant in sr.get("nodes"):
			var node: Dictionary = n
			if str(node.item) != item or (sr.get("depleted") as Dictionary).has(node.id):
				continue
			var at: Vector3 = (node.root as Node3D).global_position
			var d := at.distance_to(p.global_position)
			if d < best_d:
				best_d = d
				best = at + Vector3(0, 2.4 if item == "M_WOODCUTTING_01" else 1.6, 0)
	if best == Vector3.ZERO:
		best = Vector3(node_hint.x, road.ground_at(node_hint.x, node_hint.y) + 1.6, node_hint.y)
	return best


func _after_turn_in() -> void:
	var inv: Dictionary = campaign.inventory.items()
	inv[item] = maxi(0, int(inv.get(item, 0)) - need)
	campaign.inventory.flush()


func turn_in() -> void:
	if can_turn_in():
		super()
		if complete():
			road.note("You hand over %d %s." % [need, item_name])


## The canon "three of the local common material" would hand Thaelun wood back for a firewood delivery; that quest
## takes the XP and silver only (PROVISIONAL).
func reward() -> Dictionary:
	var g := super()
	if item == LOCAL_MATERIAL:
		g.erase("items")
	return g
