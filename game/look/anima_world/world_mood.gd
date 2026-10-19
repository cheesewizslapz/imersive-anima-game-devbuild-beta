class_name AnimaWorldMood
extends Node
## Keeps the world's Environment in step with day and night (Claude, Oct 11, 2026).
## The alien sky darkens itself from the shared night_amount value, so this only moves what the sky can't:
## the flat ambient light, the distance haze colour and, if you want, a sun's colour and strength.
## It also holds the sky's brightness multiplier at 1 (the sky already does its own night),
## so other scripts that dim the background for night don't double-darken it.

@export var environment: Environment                ## empty = the active WorldEnvironment's
@export var sun: DirectionalLight3D                 ## optional
@export var drive_sun := false                      ## also fade the sun's colour and strength
@export var keep_background_energy := true
@export var night_source: Node                      ## optional: any node with a `mood` value (0 day .. 1 night)
@export_group("Day")
@export var day_ambient := Color(0.62, 0.68, 0.86)
@export var day_ambient_energy := 0.4
@export var day_fog := Color(0.70, 0.87, 1.0)
@export var day_sun_color := Color(1.0, 0.96, 0.9)
@export var day_sun_energy := 1.25
@export_group("Night")
@export var night_ambient := Color(0.30, 0.27, 0.56)
@export var night_ambient_energy := 0.5
@export var night_fog := Color(0.13, 0.11, 0.28)
@export var night_sun_color := Color(0.58, 0.62, 0.98)
@export var night_sun_energy := 0.35

var _driver: Node
var _look_again := 0.0


func _process(delta: float) -> void:
	apply(current_night(delta))


## The night amount the shader globals are being fed: night_source's mood if set, otherwise whatever the
## scene's ShaderGlobalsDriver uses (its night_override, or its day_night node's mood).
## (Godot's global_shader_parameter_get() is editor-only, so we ask the driver instead.)
func current_night(delta := 0.0) -> float:
	if night_source and night_source.get("mood") != null:
		return clampf(float(night_source.get("mood")), 0.0, 1.0)
	if _driver == null or not is_instance_valid(_driver):
		_look_again -= delta
		if _look_again > 0.0:
			return 0.0
		_look_again = 1.0
		_driver = _find_driver(get_tree().root)
		if _driver == null:
			return 0.0
	var o: Variant = _driver.get("night_override")
	if o != null and float(o) >= 0.0:
		return clampf(float(o), 0.0, 1.0)
	var dn: Variant = _driver.get("day_night")
	if dn is Node and (dn as Node).get("mood") != null:
		return clampf(float((dn as Node).get("mood")), 0.0, 1.0)
	return 0.0


func _find_driver(n: Node) -> Node:
	if n is ShaderGlobalsDriver:
		return n
	for c: Node in n.get_children():
		var r := _find_driver(c)
		if r:
			return r
	return null


## Set everything for a night amount (0 day .. 1 night). Safe to call from other scripts.
func apply(n: float) -> void:
	var env := environment
	if env == null and is_inside_tree():
		var world := get_viewport().find_world_3d()
		env = world.environment if world else null
	if env:
		env.ambient_light_color = day_ambient.lerp(night_ambient, n)
		env.ambient_light_energy = lerpf(day_ambient_energy, night_ambient_energy, n)
		env.fog_light_color = day_fog.lerp(night_fog, n)
		if keep_background_energy:
			env.background_energy_multiplier = 1.0
	if drive_sun and sun:
		sun.light_color = day_sun_color.lerp(night_sun_color, n)
		sun.light_energy = lerpf(day_sun_energy, night_sun_energy, n)
