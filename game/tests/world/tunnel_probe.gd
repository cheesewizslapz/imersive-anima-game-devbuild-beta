extends Node
## Tunnel probe (world-build, Oct 14, 2026): after pinning the World Tree at its design height, checks the walk-in
## floor. Casts rays straight down at points from the terrace, through the tunnel, to the chamber, and prints what
## each one hits first (the tree's floor or the land) and at what height. The tunnel and chamber floor should be
## the tree (about 316.7 m) and the terrace about 316.4 m, so the floor meets the terrace with no step.
const C := Vector2(-1859.0, -1220.0)
const YAW := 76.8


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 400:
		await get_tree().physics_frame
	var d := Vector2(sin(deg_to_rad(YAW)), cos(deg_to_rad(YAW)))
	var space := get_viewport().world_3d.direct_space_state
	var tree_y := NAN
	for n: Node in hub.find_children("world_tree*", "Node3D", true, false):
		tree_y = (n as Node3D).global_position.y
		break
	print("PROBE tree origin y ", tree_y)
	for u: float in [760.0, 700.0, 660.0, 640.0, 600.0, 500.0, 350.0, 150.0, 0.0]:
		var p := C + d * u + Vector2(-d.y, d.x) * (40.0 if u < 1.0 else 0.0)
		var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 330.0, p.y), Vector3(p.x, 250.0, p.y))
		var hit := space.intersect_ray(q)
		var who := str((hit["collider"] as Node).get_parent().name) + "/" + str((hit["collider"] as Node).name) if hit.has("collider") and hit["collider"] is Node else ("terrain" if hit.has("position") else "nothing")
		print("PROBE u=%4.0f  hit y=%s  on %s" % [u, str(snappedf((hit["position"] as Vector3).y, 0.01)) if hit.has("position") else "-", who])
	print("PROBE DONE")
	get_tree().quit()
