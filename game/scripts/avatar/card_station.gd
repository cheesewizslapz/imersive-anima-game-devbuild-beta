extends Node3D
## E at the garage's floating character card station opens the character picker (avatar helper, Oct 11, 2026).
## avatar_controller.gd adds one of these under the station_card node when the scene starts (no scene edits).

var controller: Node


func _ready() -> void:
	add_to_group(&"usable")


## charscreen (Oct 12): the grid opens as the body chooser with a button to the Character screen (I).
func use() -> void:
	if controller and get_tree().root.get_node_or_null(^"character_picker") == null:
		var p: Node = load("res://scripts/character/body_chooser.gd").new()
		p.set("controller", controller)
		p.set("mode", "station")
		get_tree().root.add_child(p)


func use_hint() -> String:
	return "E: choose your character"


func interact_position() -> Vector3:
	return global_position + Vector3.UP * 1.0
