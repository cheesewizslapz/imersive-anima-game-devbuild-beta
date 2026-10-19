extends "res://scripts/avatar/avatar_controller.gd"
## The body list for the start screen's New character (start, Oct 12, 2026): the avatar controller's records and ids
## without a Player, so the body chooser (scripts/character/body_chooser.gd) can run before any world is loaded.
## Nothing here ever swaps a body.


func _ready() -> void:
	player = null
	_load_records()


func switch_to(_id: String, _announce: bool = true) -> void:
	pass
