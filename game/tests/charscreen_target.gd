extends Node3D
## A bare combat target for tests/test_character_screen.gd (charscreen, Oct 12, 2026): counts hits in meta "hits".

var hit_radius: float = 0.6


func _ready() -> void:
	add_to_group(&"combat_target")


func take_hit(_hit: Dictionary) -> void:
	set_meta(&"hits", int(get_meta(&"hits", 0)) + 1)


func is_alive() -> bool:
	return true
