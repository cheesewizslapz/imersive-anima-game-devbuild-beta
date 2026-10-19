class_name ViewRange
extends Node
## Draw distance for a creature (assembly, Oct 11, 2026): on start, every mesh under the parent stops drawing
## beyond `range_end` metres, and small creatures can skip casting shadows. Keeps herds and flyers cheap.

@export var range_end: float = 120.0
@export var cast_shadows: bool = true
## Merged meshes made by the builder: mesh node name -> Mesh with the creature's flat colours merged into a
## few surfaces (same look and skinning, far fewer draw calls). Swapped in when the creature starts.
@export var mesh_swaps: Dictionary = {}


func _ready() -> void:
	if not mesh_swaps.is_empty():
		_swap(get_parent())
	_apply(get_parent())


func _swap(n: Node) -> void:
	if n is MeshInstance3D and mesh_swaps.has(String(n.name)):
		var mi := n as MeshInstance3D
		var m: Mesh = mesh_swaps[String(n.name)]
		if m:
			for i in mi.get_surface_override_material_count():
				mi.set_surface_override_material(i, null)
			mi.mesh = m
	for c: Node in n.get_children():
		_swap(c)


func _apply(n: Node) -> void:
	if n is GeometryInstance3D:
		var g := n as GeometryInstance3D
		if g.visibility_range_end <= 0.0 or g.visibility_range_end > range_end:
			g.visibility_range_end = range_end
			g.visibility_range_end_margin = maxf(2.0, range_end * 0.05)
		if not cast_shadows:
			g.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for c: Node in n.get_children():
		_apply(c)
