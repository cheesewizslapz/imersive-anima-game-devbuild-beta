extends "res://scripts/campaign/interaction.gd".Interactable
## A story NPC (build-1-40 B3, Claude, 2026-10-20, PROVISIONAL): a campaign interactable (scripts/campaign/interaction.gd
## Interactable: the use_priority and campaign_interactable groups, the canon 3 m range, the hint and the hand-off to
## the dialogue runner) with a labelled stand-in body from res://data/campaign/asset_bindings.json (standin_actor.gd),
## a name tag, and a RouteFollower child for walks and escorts. scripts/campaign/npc_spawner.gd makes and places them
## from res://data/campaign/placements.json. Also used for the unnamed STAND-IN PERSON objects of the side stages
## (person = true, kind "interact"): they read "Talk to" in the hint but report an interact event, as the stage data asks.
## The model is built on first need (ensure_model), so the 28 NPCs do not load their glTF files until the player is near.
## It is deliberately not in the player's "usable" group: the use press reaches it through Interaction.use_pressed,
## and the dialogue runner owns the hint line, so the player's own usable search never shows a second hint.

const StandIn := preload("res://scripts/campaign/standin_actor.gd")
const RouteFollowerScript := preload("res://scripts/campaign/route_follower.gd")
const InteractionScript := preload("res://scripts/campaign/interaction.gd")

## The bindings row the body is built from (asset_bindings.json).
var binding_row: Dictionary = {}
## An unnamed stand-in person (OBJ_S* in the side stages) rather than a canon NPC or family member.
var person: bool = false
var family: bool = false
var body: Node3D = null
var follower: Node = null
## Index of the placements station the spawner put this NPC at (-1 = hidden: no station's requirements hold).
var station: int = -1
var model_failed: bool = false


## Sets the canon ids and the body row; call before adding to the tree.
func configure(p_id: String, p_npc: String, p_kind: String, p_name: String, row: Dictionary) -> void:
	id = p_id
	npc_id = p_npc
	kind = p_kind
	display_name = p_name
	binding_row = row
	name = "Npc_" + p_id


func _ready() -> void:
	super()
	set_meta(&"campaign_owned", true)
	add_to_group(&"campaign_story_npc")
	follower = RouteFollowerScript.new()
	follower.name = "Route"
	follower.set("actor", self)
	add_child(follower)
	follower.connect("moving_changed", _on_moving)


## Builds the stand-in body (once). False when the row has no loadable model.
func ensure_model() -> bool:
	if body != null:
		return true
	if model_failed:
		return false
	body = StandIn.create_from_row(binding_row)
	if body == null:
		model_failed = true
		return false
	body.name = "Body"
	add_child(body)
	body.call("play", "idle")
	var lbl := body.get("label") as Label3D
	tag_height = (lbl.position.y + 0.42) if lbl != null else 2.3
	add_name_tag()
	return true


func has_model() -> bool:
	return body != null


## The canon "use" entry (player.gd's usable contract, also called by tests and directors): hands the press to the
## dialogue runner when there is one (talk, or the object event for a stand-in person), otherwise reports the event to
## QuestRunner directly.
func use() -> void:
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var r: Node = InteractionScript.runner(get_tree())
	if r != null:
		if r.is_inside_tree():
			act(p)
		else:
			act.call_deferred(p)   # the runner was just made; its add_child is deferred and runs first
		return
	var qr := get_node_or_null(^"/root/QuestRunner")
	if qr != null:
		if kind == "talk":
			qr.call("notify", "talk", {"npc": npc_id if npc_id != "" else id, "role": id})
		else:
			qr.call("notify", kind, {"target": id, "object": id})


func use_hint() -> String:
	return hint_text()


## Chest height for people, whatever the kind, so the canon 3 m range is measured as for a conversation.
func interact_position() -> Vector3:
	return global_position + Vector3(0, 1.0, 0)


func hint_text() -> String:
	var t := super()
	if person and kind == "interact":
		t = t.replace(": Use ", ": Talk to ")
	return t


## Walks the polyline (the spawner builds it with RouteFollower.path_between).
func walk(points: PackedVector3Array, speed: float) -> void:
	follower.call("follow", points, speed)


func is_walking() -> bool:
	return follower != null and bool(follower.get("active"))


func _on_moving(on: bool) -> void:
	if body != null:
		body.call("set_moving", on)
