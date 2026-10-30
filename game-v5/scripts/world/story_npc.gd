extends "res://scripts/quest/interaction.gd".Interactable
## A story NPC (first-playable S2, 2026-10-29). Ported from v4.3 scripts/campaign/story_npc.gd: an Interactable
## (talk, canon 3 m from the chest point) with a labelled STANDIN_ body (standin_actor.gd) and a RouteFollower child for
## walks and escorts (S3). The dialogue runner owns what is said; this node only hands the press to its on_use.

const StandIn := preload("res://scripts/world/standin_actor.gd")
const RouteFollowerScript := preload("res://scripts/world/route_follower.gd")

var role: String = ""            ## ROLE_* or NPC###
var body: Node3D = null
var follower: Node = null


func configure(p_role: String, p_name: String, height: float = 1.85, cloth: Color = Color(0.32, 0.27, 0.22)) -> void:
	role = p_role
	id = p_role
	kind = "talk"
	chest = true
	display_name = p_name
	name = "Npc_" + p_role
	body = StandIn.person(p_role, p_name, height, cloth)
	add_child(body)


func _ready() -> void:
	super()
	follower = RouteFollowerScript.new()
	follower.name = "Route"
	add_child(follower)
	follower.call("setup", self)


func walk(points: PackedVector3Array, speed: float) -> void:
	follower.call("follow", points, speed)


func act(p: Node3D) -> void:
	if p != null:
		var direction := p.global_position - global_position
		direction.y = 0.0
		if direction.length_squared() > 0.0001:
			body.global_rotation.y = atan2(direction.x, direction.z)
	super.act(p)
