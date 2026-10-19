class_name NileHerd
extends HerdManager
## A herd of small Sefarrun critters (orb rollers, dune hoppers) (nile assembly, Oct 11, 2026). The life systems'
## HerdManager finds the ground with a ray; in a 4 km region the ground only has collision near the player, so far
## from the player that ray finds nothing and every critter would sit at the herd's own height. This one asks the
## region's Terrain3D heights instead when the ray misses, so herds on slopes stand on the sand wherever they are.

var _terrain_data: Object


func _ready() -> void:
	var n: Node = get_parent()
	while n and _terrain_data == null:
		var t := n.find_child("Terrain3D", true, false)
		if t:
			_terrain_data = t.get("data")
		n = n.get_parent()
	super._ready()


func _ground_at(p: Vector3) -> float:
	var probe := Vector3(p.x, global_position.y, p.z)
	var h := LifeUtil.ground_height(self, probe, ground_ray_up, 4.0, ground_mask)
	if not is_nan(h):
		return h
	if _terrain_data:
		var t := float(_terrain_data.call("get_height", Vector3(p.x, 0.0, p.z)))
		if not is_nan(t):
			return t
	return global_position.y
