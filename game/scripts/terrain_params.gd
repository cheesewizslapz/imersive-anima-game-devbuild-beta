class_name TerrainParams
extends Node
## Terrain shader settings applied when the game starts (hub_polish, Oct 11, 2026). Terrain3D keeps its shader
## parameters only once its material is running on a terrain, so values set by the builder (headless, before
## the terrain exists) are not saved; this node sets them on the live material instead, a frame after start.
## Used for the hub clearing's cracked cream stone (clearing_strength, see anima_clearing_stone.gdshaderinc).

@export var terrain_path: NodePath = ^"../Terrain3D"
@export var params: Dictionary = {}

var applied: int = 0


func _ready() -> void:
	_apply.call_deferred()


func _apply() -> void:
	var t := get_node_or_null(terrain_path)
	var mat: Object = t.get("material") if t else null
	if mat == null:
		return
	for k: String in params:
		mat.call("set_shader_param", k, params[k])
		applied += 1
