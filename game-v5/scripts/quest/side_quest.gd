extends Node
## Shared side quest (2026-10-30; rules in docs/research/2026-10-30-side-quest-flow.md, canon ch08, ch15, ch32,
## data/side_quests.csv, side_conversations.csv, quest_recovery_contracts.csv). Each opening side quest extends this.
## - States from campaign flags: locked -> available (gate passes) -> active ("<id>_accepted") -> ready (every stage
##   flag set) -> done ("<id>_complete"). No timers, no failure; leaving never fails a quest.
## - The giver's offer is the canon line with the canon choices: "I can help." accepts, "I will come back." keeps it
##   open with no penalty. Acceptance commits only on that explicit choice.
## - Stage flags can be recorded before acceptance where the quest allows it (canon early discovery): accepting then
##   acknowledges them instead of making the player redo the trip.
## - Turn-in at the giver: the completion flag and the grant go in ONE batch with the quest receipt (state first, so
##   a repeated press finds it done and pays nothing), then the canon return line plays.
## - Reward (side_quests.csv): class XP round((180 + 35L + 4L^2) * 0.18) at the completion level (none at the cap),
##   15 + 2L silver, three of the local common material.
## - Giver marks (Warcraft-style, research file): gold "!" over a giver with an available offer, gold "?" when ready to
##   return. The tracker shows the exact current stage; marker_points() feeds the shared objective arrows.

const GROUP := &"side_quest"
const LOCAL_MATERIAL := "M_WOODCUTTING_01"   ## PROVISIONAL: Thaelun wood is the opening's local common material

var qid: String = ""
var title: String = ""
var giver: String = ""            ## key in road.npcs (OPEN_DENA, NPC001, ...)
var speaker: String = ""          ## canon NPC id for the dialogue runner
var offer_line: String = ""
var return_line: String = ""
var stages: Array = []            ## [{flag, text}] in order
var early_ok: bool = false        ## stage flags may be set before acceptance
var road: Node = null             ## OpeningMQ02
var campaign: Node = null
var host: Node = null
var mark: Label3D = null


func setup(director: Node) -> void:
	road = director
	campaign = road.campaign
	host = road.host
	name = "SideQuest_" + qid
	add_to_group(GROUP)
	_build()
	_make_mark.call_deferred()


## Virtuals ---------------------------------------------------------------------------------------------------------

func _build() -> void:
	pass


## Whether the giver may offer it now (prerequisite and timing; never during an urgent scene).
func gate() -> bool:
	return true


## World point for stage i (Vector3.ZERO = no arrow).
func target_for(_i: int) -> Vector3:
	return Vector3.ZERO


## Extra tracker text for stage i (a count, for example).
func stage_text(i: int) -> String:
	return str(stages[i].text)


## Checked at turn-in after the stage flags (item quests check the bag).
func can_turn_in() -> bool:
	return true


## Runs after a successful turn-in batch (item quests take their items here).
func _after_turn_in() -> void:
	pass


## State ------------------------------------------------------------------------------------------------------------

func accepted() -> bool:
	return campaign.flag(qid + "_accepted")


func complete() -> bool:
	return campaign.flag(qid + "_complete")


func stage_index() -> int:
	for i: int in stages.size():
		if not campaign.flag(str(stages[i].flag)):
			return i
	return stages.size()


func state() -> String:
	if complete():
		return "done"
	if accepted():
		return "ready" if stage_index() >= stages.size() and can_turn_in() else "active"
	if gate() and not _urgent():
		return "available"
	return "locked"


func _urgent() -> bool:
	return bool(road.call("hostile_active")) or road.beat() in ["OPEN11"]


## Giver ------------------------------------------------------------------------------------------------------------

## Called first by the giver's talk handler. True when this quest used the conversation.
func talk() -> bool:
	match state():
		"available":
			offer()
			return true
		"ready":
			turn_in()
			return true
	return false


func offer() -> void:
	campaign.submit_now("side:%s:offer" % qid, {"type": "flag", "flag": qid + "_offered"})
	road.dialogue.prompt(offer_line, [{"id": "accept", "text": "I can help."}, {"id": "later", "text": "I will come back."}],
		_choose, Callable(), speaker)


func _choose(choice: String) -> void:
	if choice != "accept":
		road.note("%s stays open. Come back any time." % title)
		return
	if state() != "available":
		return
	var r: Dictionary = campaign.submit_now("side:%s:accept" % qid, {"type": "flag", "flag": qid + "_accepted"})
	if not bool(r.get("ok", false)):
		return
	var i := stage_index()
	if i > 0:
		road.note("%s: you have already %s." % [title, _done_summary(i)])
	if i < stages.size():
		road.note("%s: %s." % [title, stage_text(i)])
	else:
		road.note("%s: everything is done already. Tell %s." % [title, giver_name()])
	_on_accepted()


func _on_accepted() -> void:
	pass


func _done_summary(i: int) -> String:
	var done: Array[String] = []
	for k: int in i:
		done.append(str(stages[k].text).to_lower())
	return ", ".join(done)


func giver_name() -> String:
	return str(road.dialogue.call("speaker_name", speaker))


## Record a stage once. Returns true when it was newly set.
func set_stage(flag: String, message: String = "") -> bool:
	if campaign.flag(flag):
		return false
	var r: Dictionary = campaign.submit_now("side:" + flag, {"type": "flag", "flag": flag})
	if not bool(r.get("ok", false)):
		return false
	if message != "":
		road.note(message)
	if accepted() and stage_index() >= stages.size():
		road.note("%s: return to %s." % [title, giver_name()])
	return true


func reward() -> Dictionary:
	var level: int = campaign.class_progress.level()
	var xp: int = 0 if level >= int(campaign.class_progress.cap()) else roundi((180 + 35 * level + 4 * level * level) * 0.18)
	return {"type": "grant", "receipt": campaign.receipt_key(qid), "class_xp": xp, "copper": (15 + 2 * level) * 100,
		"items": [{"id": LOCAL_MATERIAL, "count": 3}]}


func turn_in() -> void:
	if state() != "ready" or campaign.has_receipt(campaign.receipt_key(qid)):
		return
	var g := reward()
	var r: Dictionary = campaign.submit_now("side:%s:complete" % qid, {"type": "batch", "commands": [
		{"type": "flag", "flag": qid + "_complete"}, g]})
	if not bool(r.get("ok", false)):
		return
	_after_turn_in()
	road.dialogue.call("bark", speaker, return_line)
	road.note("%s complete: %d class XP, %d silver%s." % [title, int(g.class_xp), int(g.copper) / 100,
		", 3 Thaelun wood" if not (g.get("items", []) as Array).is_empty() else ""])


## Presentation ----------------------------------------------------------------------------------------------------

func tracker_entry() -> Dictionary:
	match state():
		"active":
			return {"title": title, "text": stage_text(stage_index())}
		"ready":
			return {"title": title, "text": "Return to %s" % giver_name()}
		"available":
			if campaign.flag(qid + "_offered"):
				return {"offered": "%s (%s)" % [title, giver_name()]}
	return {}


func marker_points() -> Array[Vector3]:
	var out: Array[Vector3] = []
	match state():
		"active":
			var p := target_for(stage_index())
			if p != Vector3.ZERO:
				out.append(p)
		"ready":
			var n: Node3D = road.npcs.get(giver) as Node3D
			if n != null and n.is_visible_in_tree():
				out.append(n.global_position + Vector3(0, 2.4, 0))
	return out


func _make_mark() -> void:
	var n: Node3D = road.npcs.get(giver) as Node3D
	if n == null:
		return
	mark = Label3D.new()
	mark.name = "SideMark_" + qid
	mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mark.no_depth_test = true    # readable through beams and crowds, like a quest giver mark
	mark.font_size = 96
	mark.outline_size = 18
	mark.modulate = Color(1.0, 0.82, 0.25)
	mark.outline_modulate = Color(0.08, 0.05, 0.0)
	mark.pixel_size = 0.007
	mark.position = Vector3(0, 2.45, 0)
	n.add_child(mark)


func _process(_delta: float) -> void:
	if mark == null:
		return
	var s := state()
	# One mark per giver: a ready return outranks an offer; a giver's other quests hide theirs.
	var show := s == "ready" or (s == "available" and not _giver_has_ready())
	mark.visible = show and not bool(road.dialogue.call("busy"))
	mark.text = "?" if s == "ready" else "!"


func _giver_has_ready() -> bool:
	for n: Node in get_tree().get_nodes_in_group(GROUP):
		if n != self and str(n.get("giver")) == giver and str(n.call("state")) == "ready":
			return true
	return false
