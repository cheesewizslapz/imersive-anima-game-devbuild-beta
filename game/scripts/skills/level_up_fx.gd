extends Node3D
## The level-up burst around the character (skills helper, Oct 12, 2026): a ring of light that sweeps out, rays that
## rise around the body and a soft light, in the skill's colour; bigger and longer at levels 10, 50 and 99.
## Frees itself.

var big: bool = false
var colour: Color = Color(1.0, 0.85, 0.4)
var _t := 0.0
var _life := 1.6
var _ring: MeshInstance3D
var _rays: Array[MeshInstance3D] = []
var _light: OmniLight3D


func _ready() -> void:
	name = "level_up_fx"
	_life = 2.6 if big else 1.6
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(colour, 0.9)
	mat.emission_enabled = true
	mat.emission = colour
	mat.emission_energy_multiplier = 4.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD   # light adds up: rays glow instead of standing like planks
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var ray_mat := mat.duplicate() as StandardMaterial3D
	ray_mat.albedo_color = Color(colour.lightened(0.3), 0.45)
	ray_mat.emission_energy_multiplier = 2.0
	_ring = MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.9
	t.outer_radius = 1.0
	t.rings = 48
	t.ring_segments = 4
	_ring.mesh = t
	_ring.material_override = mat
	_ring.position.y = 0.1
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	var n := 16 if big else 10
	for i: int in n:
		var r := MeshInstance3D.new()
		var q := QuadMesh.new()
		q.size = Vector2(0.05 if not big else 0.08, 2.2 if not big else 3.4)
		r.mesh = q
		r.material_override = ray_mat
		var a := TAU * float(i) / n
		r.position = Vector3(cos(a), 1.2, sin(a)) * Vector3(1.1, 1.0, 1.1)
		r.rotation.y = -a + PI * 0.5
		r.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		add_child(r)
		_rays.append(r)
	_light = OmniLight3D.new()
	_light.light_color = colour
	_light.omni_range = 6.0 if big else 4.0
	_light.light_energy = 3.0
	_light.position.y = 1.2
	add_child(_light)
	var sparks := CPUParticles3D.new()
	sparks.one_shot = true
	sparks.amount = 60 if big else 30
	sparks.lifetime = 1.4
	sparks.explosiveness = 0.8
	sparks.direction = Vector3.UP
	sparks.spread = 50.0
	sparks.initial_velocity_min = 2.0
	sparks.initial_velocity_max = 5.0 if big else 3.5
	sparks.gravity = Vector3(0, -2.0, 0)
	var s := SphereMesh.new()
	s.radius = 0.04
	s.height = 0.08
	sparks.mesh = s
	sparks.material_override = mat
	sparks.position.y = 0.5
	add_child(sparks)
	sparks.emitting = true


func _process(delta: float) -> void:
	_t += delta
	var k := clampf(_t / _life, 0.0, 1.0)
	var grow := 1.0 + k * (3.5 if big else 2.2)
	_ring.scale = Vector3(grow, 1.0, grow)
	for i: int in _rays.size():
		var r := _rays[i]
		r.position.y = 1.2 + k * 1.5
		r.scale = Vector3(1.0, 1.0 - k * 0.6, 1.0)
	var fade := 1.0 - k
	(_ring.material_override as StandardMaterial3D).albedo_color.a = fade * 0.9
	if not _rays.is_empty():
		(_rays[0].material_override as StandardMaterial3D).albedo_color.a = fade * 0.45
	_light.light_energy = 3.0 * fade
	if _t >= _life:
		queue_free()
