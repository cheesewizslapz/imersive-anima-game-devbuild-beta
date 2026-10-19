class_name TravelBeacon
extends Node3D
## Makes a travel beacon usable: walk up to it and press E to travel (travel helper, Oct 11, 2026).
## RegionShell attaches one to every node in group "travel_beacon" and to every ReactZone whose react kind is
## "travel" (the beacon models from the landmark builders carry react="travel" on beacon_body). It joins group
## "usable" like everything else the Player can use. Inside the ReactZone's bubble counts as "close enough", so a
## beacon with a big bubble can be used from anywhere in it. Parts named beacon_ring* turn slowly.
##
## Use: TravelBeacon.attach(node, bubble_radius)   or add it to a scene by hand and set `destination`.

## Where the beacon sends you (a region id in planet_view/travel_points.gd; "hub" = home).
@export var destination: String = "hub"
## Optional named spawn point in the destination region ("" = its main arrival point).
@export var spawn: String = ""
## Walk-in bubble radius (metres): inside it the beacon can be used. 0 = the Player's normal reach (3.2 m).
@export var radius: float = 0.0
## Height above the beacon's base that the Player aims at.
@export var height: float = 1.0
## Turn speed of the beacon_ring parts (radians per second).
@export var ring_spin: float = 0.7

var used_count: int = 0
var _rings: Array[Node3D] = []


static func attach(target: Node3D, bubble_radius: float = 0.0) -> TravelBeacon:
	var b := TravelBeacon.new()
	b.name = "TravelBeacon"
	b.radius = bubble_radius
	target.add_child(b)
	return b


func _ready() -> void:
	add_to_group(&"usable")
	# the beacon's own model: the parent, or for a ReactZone the model root above it (zone -> beacon_body -> model)
	var top: Node = get_parent()
	if top is Area3D:
		top = top.get_parent()
		if top and top.get_parent() and top.get_parent() != get_tree().current_scene:
			top = top.get_parent()
	if top == null:
		return
	for n: Node in top.find_children("beacon_ring*", "Node3D", true, false):
		_rings.append(n as Node3D)
	set_process(not _rings.is_empty())


func _process(delta: float) -> void:
	for r: Node3D in _rings:
		if is_instance_valid(r):
			r.rotate_object_local(Vector3.UP, ring_spin * delta)


# --- the Player's E-to-use (group "usable") ---------------------------------------------------------------------

func use() -> void:
	if AnimaTravel.is_busy():
		return
	if AnimaTravel.go(get_tree(), destination, spawn):
		used_count += 1


func use_hint() -> String:
	if AnimaTravel.is_busy():
		return ""
	if destination == "hub":
		return "travel home"
	return "travel to %s" % str(AnimaTravelPoints.get_region(destination).get("name", destination))


## The point the Player measures its reach to. Inside the bubble it is the player's own chest, so anywhere in the
## bubble is close enough.
func interact_position() -> Vector3:
	var aim := global_position + Vector3.UP * height
	if radius > 0.0 and is_inside_tree():
		var p := get_tree().get_first_node_in_group(&"player") as Node3D
		if p:
			var chest := p.global_position + Vector3.UP * 1.0
			if chest.distance_to(global_position + Vector3.UP * minf(height, 1.0)) <= radius:
				return chest
	return aim
