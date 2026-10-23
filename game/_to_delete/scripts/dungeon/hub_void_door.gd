class_name HubVoidDoor
extends Node3D
## The glass door in the hub (voidroom, Oct 12, 2026): a void-glass arch beside the Sparring Grounds. Walking into it
## takes you to the void hall; coming back you stand a few steps in front of it (travel_points.gd, spawn "void_door").
## hub_main.gd adds it with one line. It sets the door on the terrain, faces it toward the clearing and hides the plants
## that grew where it stands (their MultiMesh instances and trunk colliders only; the plant files are untouched), the
## same way the Sparring Grounds do.

const CLEAR_RADIUS := 5.0
const FACE_TOWARD := Vector3(0.0, 0.0, 26.0)    ## the clearing centre

var door: VoidDoor
var plants_hidden: int = 0


func _ready() -> void:
	name = "hub_void_door"
	var at := Vector3(AnimaTravelPoints.VOID_DOOR_X, 0.0, AnimaTravelPoints.VOID_DOOR_Z)
	at.y = _ground(at)
	door = VoidDoor.new()
	door.name = "VoidDoorHub"
	door.target = "voidroom"
	door.spawn = ""
	door.glass_material = load("res://materials/void_room_violet.tres") as Material
	door.pattern_seed = 859
	add_child(door)
	door.global_position = at
	var yaw := deg_to_rad(AnimaTravelPoints.VOID_DOOR_YAW)
	door.rotation = Vector3(0.0, yaw, 0.0)
	_clear_plants.call_deferred(at)


func _ground(at: Vector3) -> float:
	var t := get_tree().root.find_child("Terrain3D", true, false)
	if t and "data" in t:
		var data: Object = t.get("data")
		if data and data.has_method("get_height"):
			var h: float = data.call("get_height", Vector3(at.x, 0.0, at.z))
			if is_finite(h) and absf(h) < 5000.0:
				return h
	return at.y


func _clear_plants(centre: Vector3) -> void:
	var hub := get_parent()
	if hub == null:
		return
	for n: Node in hub.find_children("*", "MultiMeshInstance3D", true, false):
		if not ("data_file" in n) or n.is_ancestor_of(self):
			continue
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.instance_count == 0:
			continue
		var xf := mmi.global_transform
		var near := xf.origin - centre
		near.y = 0.0
		if near.length() > 200.0:
			continue
		var body: Variant = n.get("_body")
		var shapes := 0
		if body is RID and (body as RID).is_valid():
			shapes = PhysicsServer3D.body_get_shape_count(body)
		for i in mm.instance_count:
			var it := mm.get_instance_transform(i)
			var w := xf * it.origin
			if Vector2(w.x - centre.x, w.z - centre.z).length() < CLEAR_RADIUS:
				mm.set_instance_transform(i, Transform3D(it.basis.scaled(Vector3.ONE * 0.0001), it.origin))
				plants_hidden += 1
				if i < shapes:
					PhysicsServer3D.body_set_shape_disabled(body, i, true)
