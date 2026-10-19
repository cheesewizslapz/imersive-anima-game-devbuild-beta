class_name TerminalHeartbeat
extends Node3D
## The terminal's heartbeat (Claude, Oct 11, 2026). Add it as a child of the terminal's root (the imported
## station_terminal scene). Calm by default: its glow (terminal_glow, terminal_holo, terminal_beam) and a soft
## teal light breathe in a slow double beat, a little brighter at night. celebrate() plays the big moment:
## a flash, three rings rising and widening, a burst of sparkles, the hologram spinning fast, a happy line,
## and a "celebrate" LifeEvent (the pet joins in).
##   $station_terminal/TerminalHeartbeat.celebrate()

signal celebrated

## Seconds per heartbeat (lub-dub).
@export var beat_period: float = 3.6
## How much the glow swells on each beat (0.25 = 25%).
@export_range(0.0, 1.0) var calm_depth: float = 0.25
@export var light_color: Color = Color(0.25, 0.94, 0.85)
@export var light_energy: float = 0.8
@export var light_range: float = 6.0
## Height of the heart light and the effects above this node (the hologram's centre is 2.35 m up).
@export var effect_height: float = 2.35
@export var ring_colors: Array[Color] = [Color(0.25, 0.94, 0.85), Color(0.71, 0.36, 1.0), Color(0.25, 0.94, 0.85)]
## 1 = full flash. Lower it for players who prefer gentler flashes.
@export_range(0.0, 1.0) var flash_strength: float = 1.0
@export var sparkle_count: int = 90
@export var say_on_celebrate: bool = true
## Parts whose glow pulses (found by name under the parent).
@export var glow_parts: PackedStringArray = PackedStringArray(["terminal_glow", "terminal_holo", "terminal_beam"])

var light: OmniLight3D
var sparkles: CPUParticles3D
var celebrating: bool = false
var clock: float = 0.0

var _mats: Array[Material] = []
var _base_energy: PackedFloat32Array = PackedFloat32Array()
var _flash: float = 0.0
var _night: float = 0.0
var _night_timer: float = 0.0


func _ready() -> void:
	var root := get_parent()
	for part: String in glow_parts:
		var n := LifeUtil.find_part(root, part)
		if n is MeshInstance3D:
			for m: Material in LifeUtil.own_materials(n as MeshInstance3D):
				if m:
					_mats.append(m)
					_base_energy.append(LifeUtil.emission_energy(m))
	light = OmniLight3D.new()
	light.name = "HeartLight"
	light.light_color = light_color
	light.light_energy = light_energy
	light.omni_range = light_range
	light.shadow_enabled = false
	light.light_bake_mode = Light3D.BAKE_DISABLED
	light.position = Vector3.UP * effect_height
	add_child(light)
	sparkles = _make_sparkles()
	add_child(sparkles)


func _process(delta: float) -> void:
	step(delta)


## Advances the heartbeat by `delta` seconds.
func step(delta: float) -> void:
	clock += delta
	_night_timer -= delta
	if _night_timer <= 0.0:
		_night_timer = 1.0
		_night = LifeUtil.night_amount(get_tree())
	_flash = maxf(_flash - delta * 0.9, 0.0)
	var beat := heartbeat(clock)
	var glow := (1.0 + calm_depth * beat) * lerpf(1.0, 1.3, _night) + _flash * 3.0 * flash_strength
	for i: int in _mats.size():
		LifeUtil.set_emission_energy(_mats[i], _base_energy[i] * glow)
	light.light_energy = light_energy * (0.75 + 0.4 * beat) * lerpf(1.0, 1.4, _night) + _flash * 6.0 * flash_strength


## 0..1 double pulse ("lub-dub") repeating every beat_period seconds.
func heartbeat(t: float) -> float:
	var p := fposmod(t, beat_period)
	return exp(-pow((p - 0.15) / 0.09, 2.0)) + 0.6 * exp(-pow((p - 0.45) / 0.1, 2.0))


## The big moment: flash, rising rings, sparkles, a fast spin and a happy line.
func celebrate() -> void:
	celebrating = true
	_flash = 1.0
	sparkles.restart()
	sparkles.emitting = true
	for i: int in 3:
		_ring(i * 0.25, ring_colors[i % ring_colors.size()] if not ring_colors.is_empty() else light_color)
	var root := get_parent()
	for n: Node in root.get_children():
		if n is StationAnimator:
			(n as StationAnimator).boost(1.0)
	if say_on_celebrate:
		var t := _terminal_trigger(root)
		if t:
			t.say_event("celebrate", 0.0)
	LifeEvents.send(&"celebrate", self, {"terminal": self})
	celebrated.emit()
	get_tree().create_timer(2.2).timeout.connect(func() -> void: celebrating = false)


func _ring(delay: float, color: Color) -> void:
	var ring := MeshInstance3D.new()
	ring.name = "CelebrationRing"
	var torus := TorusMesh.new()
	torus.inner_radius = 0.9
	torus.outer_radius = 1.0
	torus.rings = 48
	torus.ring_segments = 8
	ring.mesh = torus
	var mat := LifeUtil.glow_material(color, 4.0, true)
	ring.material_override = mat
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	ring.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	ring.position = Vector3.UP * (effect_height - 1.2)
	ring.scale = Vector3.ONE * 0.6
	ring.visible = false
	add_child(ring, true)   # readable names (CelebrationRing2, 3...) when several are alive at once
	var tw := ring.create_tween()
	tw.tween_interval(delay)
	tw.tween_callback(func() -> void: ring.visible = true)
	tw.set_parallel(true)
	tw.tween_property(ring, "position:y", effect_height + 1.6, 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_property(ring, "scale", Vector3(2.6, 1.0, 2.6), 1.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	tw.tween_method(func(a: float) -> void:
		mat.albedo_color.a = a
		mat.emission_energy_multiplier = 4.0 * a, 1.0, 0.0, 1.6)
	tw.set_parallel(false)
	tw.tween_callback(ring.queue_free)


func _make_sparkles() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "Sparkles"
	p.emitting = false
	p.one_shot = true
	p.amount = maxi(sparkle_count, 1)
	p.lifetime = 1.8
	p.explosiveness = 0.95
	p.position = Vector3.UP * (effect_height - 0.3)
	p.direction = Vector3.UP
	p.spread = 70.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.5
	p.gravity = Vector3(0.0, -2.2, 0.0)
	p.damping_min = 0.5
	p.damping_max = 1.2
	p.scale_amount_min = 0.5
	p.scale_amount_max = 1.2
	var mesh := SphereMesh.new()
	mesh.radius = 0.035
	mesh.height = 0.07
	mesh.radial_segments = 6
	mesh.rings = 3
	mesh.material = LifeUtil.glow_material(light_color, 5.0)
	p.mesh = mesh
	# sparkles shrink away as they fall
	var shrink := Curve.new()
	shrink.add_point(Vector2(0.0, 1.0))
	shrink.add_point(Vector2(0.7, 0.8))
	shrink.add_point(Vector2(1.0, 0.0))
	p.scale_amount_curve = shrink
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return p


func _terminal_trigger(root: Node) -> ProximityTrigger:
	for n: Node in root.find_children("*", "Node3D", true, false):
		if n is ProximityTrigger and (n as ProximityTrigger).kind == "terminal":
			return n as ProximityTrigger
	return null
