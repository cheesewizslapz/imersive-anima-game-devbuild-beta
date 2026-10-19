class_name ShaderGlobalsDriver
extends Node
## Feeds the shared shader values every frame (Claude, Oct 11, 2026). Add one to a scene or use it as an autoload:
## with no player or day_night set, it finds the first node in the "player" or "day_night" group.
##  anima_time   our own clock in seconds (Godot's built-in shader TIME resets every hour, so wind would jump)
##  player_pos   where the player is, so plants bend away and glows can react
##  night_amount 0 = day, 1 = night, read from a day/night node's `mood` (the garage's DayNight has one)
##  wind_strength / wind_dir  the shared wind every foliage shader reads

@export var player: Node3D
@export var day_night: Node ## any node with a `mood` value from 0 (day) to 1 (night)
@export_range(0.0, 2.0) var wind_strength := 0.35
@export var wind_dir := Vector2(1.0, 0.3)
@export_range(-1.0, 1.0) var night_override := -1.0 ## 0..1 forces night_amount; -1 follows day_night

var _clock := 0.0


func _ready() -> void:
	# Safety net only. A shader that uses a global is compiled when it loads; if the global was not declared
	# then, it fails to compile, and adding the global here afterwards does NOT fix it (it stays broken).
	# So every project must declare these in Project Settings > Globals > Shader Globals (the template does).
	var wanted := {
		"anima_time": [RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0],
		"player_pos": [RenderingServer.GLOBAL_VAR_TYPE_VEC3, Vector3(0, -1000, 0)],
		"night_amount": [RenderingServer.GLOBAL_VAR_TYPE_FLOAT, 0.0],
		"wind_strength": [RenderingServer.GLOBAL_VAR_TYPE_FLOAT, wind_strength],
		"wind_dir": [RenderingServer.GLOBAL_VAR_TYPE_VEC2, wind_dir],
	}
	for key: String in wanted:
		if not ProjectSettings.has_setting("shader_globals/" + key):
			RenderingServer.global_shader_parameter_add(key, wanted[key][0], wanted[key][1])


func _process(delta: float) -> void:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group(&"player") as Node3D   # works as an autoload too
	if day_night == null:
		day_night = get_tree().get_first_node_in_group(&"day_night")
	_clock = fmod(_clock + delta, 86400.0)
	RenderingServer.global_shader_parameter_set("anima_time", _clock)
	if player:
		RenderingServer.global_shader_parameter_set("player_pos", player.global_position)
	var night := night_override
	if night < 0.0:
		night = float(day_night.get("mood")) if day_night and day_night.get("mood") != null else 0.0
	RenderingServer.global_shader_parameter_set("night_amount", clampf(night, 0.0, 1.0))
	RenderingServer.global_shader_parameter_set("wind_strength", wind_strength)
	RenderingServer.global_shader_parameter_set("wind_dir", wind_dir)
