class_name InteriorCull
extends Node3D
## Interior culling (hub_polish, Oct 11, 2026). The garage is closed except for its big door, so when the
## camera is inside and the door opening is not in view, nothing outside can be seen. Then the outdoor groups
## (plants, grass, terrain, water, outdoor creatures) are hidden: they are neither drawn nor drawn into the
## sun's shadow maps. Godot's own occlusion culling cannot do this, because the plant chunks and the terrain
## near the garage are so big that the camera stands inside their boxes (and a box around the camera is
## never culled). Everything shows again in the same frame the door comes into view or the camera leaves.
## Collision is untouched (plants' trunks, the terrain and the creatures keep colliding while hidden).
## The garage sits at the world origin; its door faces +Z (Godot), so these boxes are in world coordinates.

## The inside of the hangar (a camera in here can only see out through the door).
@export var inside_box: AABB = AABB(Vector3(-14.4, -1.5, -13.4), Vector3(28.8, 14.0, 25.6))
## The door opening, a little bigger than the real one (x -5..5, up to 7.5 m), as two rectangles: the inner and
## the outer face of the door ring (z 12.3 and 13.7). Outside is visible only through them.
@export var door_rect: Rect2 = Rect2(-5.7, -0.4, 11.4, 8.6)        # x, y (world) of the opening
@export var door_faces_z: PackedFloat32Array = PackedFloat32Array([12.3, 13.7])
## Groups to hide, relative to the hub root.
@export var outdoor_paths: Array[NodePath] = [^"Flora", ^"Terrain/Terrain3D", ^"Terrain/Water", ^"Outdoor",
	^"Garage/Building/hub_mound", ^"Life/Herds", ^"Life/Beasts", ^"Life/GiantMossback", ^"Life/Visitors"]
## Pieces that are outdoors although they sit under Garage: they move to the outdoor render layer (5), which
## the garage lamps neither light nor take into their shadow maps (the builder kept them out of the batching).
@export var outdoor_layer_paths: Array[NodePath] = [^"Garage/Building/hub_mound"]
const OUTDOOR_BIT := 1 << 4
## Off = never cull (for checks).
@export var enabled: bool = true

var culled: bool = false
var toggles: int = 0
var _nodes: Array[Node3D] = []
var _miss: int = 0


func _ready() -> void:
	var hub := get_parent().get_parent() if get_parent() else null
	if hub == null:
		return
	for p: NodePath in outdoor_paths:
		var n := hub.get_node_or_null(p) as Node3D
		if n:
			_nodes.append(n)
	for p: NodePath in outdoor_layer_paths:
		var o := hub.get_node_or_null(p)
		if o:
			for v: Node in o.find_children("*", "VisualInstance3D", true, false):
				(v as VisualInstance3D).layers = OUTDOOR_BIT
	# flyers that live outside the hangar (the jellies inside stay)
	var flyers := hub.get_node_or_null(^"Life/Flyers")
	if flyers:
		for f: Node in flyers.get_children():
			var p3 := (f as Node3D).global_position if f is Node3D else Vector3.ZERO
			if not inside_box.has_point(p3):
				_nodes.append(f as Node3D)
	process_priority = 1000          # after the player and camera have moved this frame


func _process(_delta: float) -> void:
	var cam := get_viewport().get_camera_3d()
	var want := false
	if enabled and cam and inside_box.has_point(cam.global_position):
		want = not sees_door(cam)
	if want == culled:
		_miss = 0
		return
	if not want:
		_apply(false)              # show at once: no pop-in when turning toward the door
		return
	_miss += 1
	if _miss >= 2:                 # hide after two frames in a row (no flicker at the frustum edge)
		_apply(true)


func _apply(off: bool) -> void:
	culled = off
	_miss = 0
	toggles += 1
	for n: Node3D in _nodes:
		if is_instance_valid(n):
			n.visible = not off


## True when the door opening can be on screen: each face rectangle is clipped against the near plane and its
## corners projected; any overlap with the screen (plus a small margin) counts.
func sees_door(cam: Camera3D) -> bool:
	for z: float in door_faces_z:
		var corners := PackedVector3Array([Vector3(door_rect.position.x, door_rect.position.y, z), Vector3(door_rect.end.x, door_rect.position.y, z),
			Vector3(door_rect.end.x, door_rect.end.y, z), Vector3(door_rect.position.x, door_rect.end.y, z)])
		if rect_on_screen(cam, corners):
			return true
	return false


static func rect_on_screen(cam: Camera3D, corners: PackedVector3Array) -> bool:
	var to_view := cam.global_transform.affine_inverse()
	var near := -maxf(cam.near, 0.01) - 0.01
	var poly: Array[Vector3] = []
	for i in corners.size():
		var a := to_view * corners[i]
		var b := to_view * corners[(i + 1) % corners.size()]
		if a.z <= near:
			poly.append(a)
		if (a.z <= near) != (b.z <= near):
			poly.append(a.lerp(b, (near - a.z) / (b.z - a.z)))
	if poly.is_empty():
		return false             # all of it behind the camera
	var size := cam.get_viewport().get_visible_rect().size
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for p: Vector3 in poly:
		var s := cam.unproject_position(cam.global_transform * p)
		lo = lo.min(s)
		hi = hi.max(s)
	var m := size * 0.05
	return hi.x >= -m.x and lo.x <= size.x + m.x and hi.y >= -m.y and lo.y <= size.y + m.y
