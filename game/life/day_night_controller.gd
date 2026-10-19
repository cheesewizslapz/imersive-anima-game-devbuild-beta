class_name DayNightController
extends Node
## Day and night for the hub (Claude, Oct 11, 2026). Follows the real clock (sunrise about 6:30, sunset about
## 19:30, soft dusk), with a manual flip key (N by default) that swaps day and night, and a key back to the
## clock (\ by default). Drives a DirectionalLight3D (warm sun by day, violet-blue moon by night), the
## WorldEnvironment (sky, ambient light, fog tint), lamps in group "lamps", lights in group "night_lights"
## (they switch on after dark) and the shared shader global `night_amount`. Changes ease smoothly.
##
## Drop-in for the garage's DayNight: same `mood` (0 day .. 1 night), `manual`, `mood_changed` signal,
## setup(env, sun), set_manual(), clock_mood(), mode_name(), phase_name(); its [ ] dial and \ keys still
## work if those input actions exist. It joins group "day_night" so the ShaderGlobalsDriver and every life
## piece read it.

signal mood_changed(mood: float, manual: bool)

@export var sun_path: NodePath
@export var environment_path: NodePath
@export var use_real_clock: bool = true
## 0 = the real clock; any other number makes one full day last this many minutes (demos).
@export var day_length_minutes: float = 0.0
## Seconds for a full day-to-night change after the flip key.
@export var transition_seconds: float = 3.0
@export var flip_key: Key = KEY_N
@export var clock_key: Key = KEY_BACKSLASH
## Also set the old "grime" shader global (the garage's materials read it).
@export var drive_grime: bool = true
## Take the day colours (sky, ambient, sun) from the scene as it was set up, so the day look is untouched.
@export var use_scene_day_colors: bool = true

@export_group("Day")
@export var day_sun_color: Color = Color(1.0, 0.93, 0.8)
@export var day_sun_energy: float = 1.25
@export var day_sun_pitch: float = -50.0
@export var day_sky_top: Color = Color(0.18, 0.42, 0.86)
@export var day_sky_horizon: Color = Color(0.72, 0.86, 0.98)
@export var day_ground_horizon: Color = Color(0.64, 0.76, 0.7)
@export var day_ground_bottom: Color = Color(0.24, 0.32, 0.3)
@export var day_ambient: Color = Color(0.62, 0.68, 0.86)
@export var day_ambient_energy: float = 0.4

@export_group("Dusk")
@export var dusk_sun_color: Color = Color(1.0, 0.6, 0.45)
@export var dusk_sky_top: Color = Color(0.3, 0.25, 0.55)
@export var dusk_sky_horizon: Color = Color(1.0, 0.62, 0.55)

@export_group("Night")
@export var night_sun_color: Color = Color(0.56, 0.52, 1.0)
@export var night_sun_energy: float = 0.32
@export var night_sun_pitch: float = -35.0
@export var night_sky_top: Color = Color(0.05, 0.04, 0.17)
@export var night_sky_horizon: Color = Color(0.26, 0.18, 0.48)
@export var night_ground_horizon: Color = Color(0.12, 0.1, 0.22)
@export var night_ground_bottom: Color = Color(0.03, 0.03, 0.07)
@export var night_ambient: Color = Color(0.38, 0.34, 0.75)
@export var night_ambient_energy: float = 0.32
## Lamps (group "lamps") brightness by day and by night, times each light's own base energy.
@export var lamps_day: float = 0.9
@export var lamps_night: float = 1.7

var env: Environment
var sun: DirectionalLight3D
var sky_mat: ProceduralSkyMaterial
var manual: bool = false
var mood: float = 0.0
## Same as mood: 0 day .. 1 night.
var night_amount: float:
	get:
		return mood

var _target: float = 0.0
var _clock_timer: float = 0.0
var _applied: float = -1.0
var _sim_hours: float = -1.0
var _has_grime: bool = false
var _has_night: bool = false


func _ready() -> void:
	add_to_group(&"day_night")
	_register_keys()
	_check_globals()
	if env == null:
		var we := get_node_or_null(environment_path) as WorldEnvironment
		var s := get_node_or_null(sun_path) as DirectionalLight3D
		if we and we.environment:
			setup(we.environment, s)
		elif s:
			setup(null, s)
		else:
			_target = clock_mood()
			mood = _target
			_apply()


## Hooks up the environment and the sun (the old DayNight API). Either may be null.
func setup(environment: Environment, sun_light: DirectionalLight3D) -> void:
	env = environment
	sun = sun_light
	sky_mat = null
	if env and env.sky and env.sky.sky_material is ProceduralSkyMaterial:
		sky_mat = env.sky.sky_material as ProceduralSkyMaterial
	if use_scene_day_colors:
		_capture_day()
	_target = _clock_value() if not manual else _target
	mood = _target
	_applied = -1.0
	_apply()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed(&"night_flip"):
		flip()
	elif event.is_action_pressed(&"night_clock") or (InputMap.has_action(&"mood_clock") and event.is_action_pressed(&"mood_clock")):
		follow_clock()


## Swaps day and night by hand (and stays manual until follow_clock()).
func flip() -> void:
	set_manual(0.0 if _target >= 0.5 else 1.0)


## Back to the real clock.
func follow_clock() -> void:
	manual = false
	_target = _clock_value()
	mood_changed.emit(_target, manual)


## Sets the mood by hand (0 day .. 1 night); eases there over transition_seconds.
func set_manual(value: float) -> void:
	manual = true
	_target = clampf(value, 0.0, 1.0)
	mood_changed.emit(_target, manual)


## Jumps straight to a mood with no easing (tests, screenshots, loading a save).
func snap_to(value: float) -> void:
	manual = true
	_target = clampf(value, 0.0, 1.0)
	mood = _target
	_apply()
	mood_changed.emit(_target, manual)


## Night factor from the real local clock: sunrise ~6:30, sunset ~19:30, soft dusk.
static func clock_mood() -> float:
	var t := Time.get_time_dict_from_system()
	return mood_at_hour(float(t.hour) + float(t.minute) / 60.0)


static func mood_at_hour(h: float) -> float:
	var elev := sin(PI * (h - 6.5) / 13.0)
	return 1.0 - smoothstep(-0.12, 0.25, elev)


func mode_name() -> String:
	return "Manual" if manual else "Clock"


func phase_name() -> String:
	if mood < 0.25:
		return "day"
	if mood < 0.75:
		return "dusk"
	return "night"


func _process(delta: float) -> void:
	step(delta)


## Advances by `delta` seconds (called every frame; tests call it by hand).
func step(delta: float) -> void:
	# the garage's [ ] mood dial, if the project has those actions
	if InputMap.has_action(&"mood_light") and InputMap.has_action(&"mood_grimy"):
		var turn := Input.get_action_strength(&"mood_grimy") - Input.get_action_strength(&"mood_light")
		if absf(turn) > 0.0:
			set_manual(_target + turn * 0.33 * delta)
	if day_length_minutes > 0.0:
		if _sim_hours < 0.0:
			var t := Time.get_time_dict_from_system()
			_sim_hours = float(t.hour) + float(t.minute) / 60.0
		_sim_hours = fposmod(_sim_hours + delta * 24.0 / (day_length_minutes * 60.0), 24.0)
	if not manual and use_real_clock:
		_clock_timer -= delta
		if _clock_timer <= 0.0 or day_length_minutes > 0.0:
			_clock_timer = 30.0
			_target = _clock_value()
	if absf(mood - _target) > 0.0005:
		var rate := 4.6 / maxf(transition_seconds, 0.05)   # ~99% of the way in transition_seconds
		mood = lerpf(mood, _target, 1.0 - exp(-rate * delta))
		if absf(mood - _target) < 0.001:
			mood = _target
	if absf(mood - _applied) > 0.0005:
		_apply()


func _clock_value() -> float:
	if not use_real_clock:
		return _target
	if day_length_minutes > 0.0 and _sim_hours >= 0.0:
		return mood_at_hour(_sim_hours)
	return clock_mood()


func _apply() -> void:
	_applied = mood
	var m := mood
	var dusk := 1.0 - absf(m - 0.5) * 2.0   # 0 at day/night, 1 at mid dusk
	if sun:
		sun.rotation_degrees = Vector3(lerpf(day_sun_pitch, night_sun_pitch, m), lerpf(-35.0, 25.0, m), 0.0)
		var c := day_sun_color.lerp(night_sun_color, smoothstep(0.25, 0.85, m))
		sun.light_color = c.lerp(dusk_sun_color, dusk * 0.7)
		sun.light_energy = lerpf(day_sun_energy, night_sun_energy, smoothstep(0.0, 0.85, m)) * _setting("sun")
	if env:
		env.ambient_light_color = day_ambient.lerp(night_ambient, m)
		env.ambient_light_energy = lerpf(day_ambient_energy, night_ambient_energy, m) * _setting("ambient")
		if env.fog_enabled:
			env.fog_light_color = day_sky_horizon.lerp(night_sky_horizon, m)
	if sky_mat:
		var top := day_sky_top.lerp(night_sky_top, m).lerp(dusk_sky_top, dusk * 0.5)
		var hor := day_sky_horizon.lerp(night_sky_horizon, m).lerp(dusk_sky_horizon, dusk * 0.6)
		sky_mat.sky_top_color = top
		sky_mat.sky_horizon_color = hor
		sky_mat.ground_horizon_color = day_ground_horizon.lerp(night_ground_horizon, m).lerp(dusk_sky_horizon, dusk * 0.3)
		sky_mat.ground_bottom_color = day_ground_bottom.lerp(night_ground_bottom, m)
	if is_inside_tree():
		var lamp_scale := lerpf(lamps_day, lamps_night, smoothstep(0.1, 0.8, m)) * _setting("lamps")
		for n: Node in get_tree().get_nodes_in_group(&"lamps"):
			_scale_light(n, lamp_scale)
		var on := smoothstep(0.3, 0.8, m)
		for n: Node in get_tree().get_nodes_in_group(&"night_lights"):
			_scale_light(n, on)
	if _has_night:
		RenderingServer.global_shader_parameter_set(&"night_amount", m)
	if drive_grime and _has_grime:
		RenderingServer.global_shader_parameter_set(&"grime", m)


## The garage's F2 sliders (sun, ambient, lamps) still work when its Settings autoload is there; else 1.
func _setting(key: String) -> float:
	if not is_inside_tree():
		return 1.0
	var st := get_node_or_null(^"/root/Settings")
	if st and st.has_method("get_v"):
		var v: Variant = st.call("get_v", key)
		if v is float or v is int:
			return float(v)
	return 1.0


func _scale_light(n: Node, k: float) -> void:
	var lights: Array[Light3D] = []
	if n is Light3D:
		lights.append(n as Light3D)
	for c: Node in n.get_children():
		if c is Light3D:
			lights.append(c as Light3D)
	for l: Light3D in lights:
		if not l.has_meta(&"base_energy"):
			l.set_meta(&"base_energy", l.light_energy)
		l.light_energy = float(l.get_meta(&"base_energy")) * k
		l.visible = l.light_energy > 0.01


func _capture_day() -> void:
	if sky_mat:
		day_sky_top = sky_mat.sky_top_color
		day_sky_horizon = sky_mat.sky_horizon_color
		day_ground_horizon = sky_mat.ground_horizon_color
		day_ground_bottom = sky_mat.ground_bottom_color
	if env:
		day_ambient = env.ambient_light_color
		day_ambient_energy = env.ambient_light_energy


## Which shader globals the project declares (Project Settings > Globals > Shader Globals). Only those are
## set here (setting an undeclared one is an error). If night_amount isn't declared, the ShaderGlobalsDriver
## still feeds it from this node's `mood`. (Reading the globals' list at runtime stalls the renderer.)
func _check_globals() -> void:
	_has_night = ProjectSettings.has_setting("shader_globals/night_amount")
	_has_grime = ProjectSettings.has_setting("shader_globals/grime")


func _register_keys() -> void:
	for pair: Array in [[&"night_flip", flip_key], [&"night_clock", clock_key]]:
		var action: StringName = pair[0]
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		var ev := InputEventKey.new()
		var key: int = pair[1]
		ev.physical_keycode = key as Key
		InputMap.action_add_event(action, ev)
