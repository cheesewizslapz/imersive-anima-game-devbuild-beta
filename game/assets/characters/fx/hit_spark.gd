extends Node3D
## hit_spark.gd: an anime impact flash whose colours follow the hit's element (combat contract, section 7):
## "storm" cyan-gold, "stone" violet-grey with stone chips, "" plain white-gold, "holy" gold, "soul" blue-violet.
## Made by the armoury helper (Claude), Oct 11, 2026.
## API: play(), stop(), set_strength(0..1), set_element(e), and burst(point, dir, element, strength) which places,
## aims and plays it in one call. One burst lasts about 0.5 s. With auto_free on, the node frees itself afterwards.

const U := preload("res://assets/characters/fx/fx_util.gd")
const PALETTE := {
	"storm": [Color(0.85, 1.0, 1.0), Color(0.2, 0.9, 1.0), Color(1.0, 0.78, 0.2)],
	"stone": [Color(0.92, 0.86, 1.0), Color(0.6, 0.42, 0.95), Color(0.6, 0.58, 0.66)],
	"": [Color(1.0, 1.0, 0.92), Color(1.0, 0.86, 0.45), Color(1.0, 0.7, 0.25)],
	"holy": [Color(1.0, 1.0, 0.85), Color(1.0, 0.8, 0.25), Color(0.4, 0.95, 1.0)],
	"soul": [Color(0.85, 0.95, 1.0), Color(0.45, 0.55, 1.0), Color(0.72, 0.4, 1.0)],
	"fire": [Color(1.0, 0.92, 0.6), Color(1.0, 0.32, 0.04), Color(0.9, 0.06, 0.02)],   ## Oct 15: red-orange fire
}
const DURATION := 0.5
const HOT := Color(1.3, 1.3, 1.3)

@export var autoplay := false
@export var element := ""
@export_range(0.0, 1.0) var strength := 0.6
@export var size := 0.4  ## burst radius in metres at strength 1
@export var auto_free := false
@export var time_scale := 1.0
@export var freeze_at := -1.0  ## for previews: hold the effect at this time (s)

var _t := 99.0
var _playing := false
var _rng := RandomNumberGenerator.new()
var _flash: MeshInstance3D
var _star: MeshInstance3D
var _ring: MeshInstance3D
var _sparks: GPUParticles3D
var _chips: GPUParticles3D
var _m_flash: StandardMaterial3D
var _m_star: StandardMaterial3D
var _m_ring: StandardMaterial3D
var _m_spark: StandardMaterial3D
var _pm_spark: ParticleProcessMaterial
var _pm_chip: ParticleProcessMaterial


func _ready() -> void:
	_rng.randomize()
	_build()
	visible = false
	if autoplay:
		play()


func set_element(e: String) -> void:
	element = e if PALETTE.has(e) else ""


func set_strength(s: float) -> void:
	strength = clampf(s, 0.0, 1.0)


func burst(point: Vector3, dir: Vector3 = Vector3.ZERO, e: String = "", s: float = 0.6) -> void:
	set_element(e)
	set_strength(s)
	global_position = point
	if dir.length() > 0.01:
		var d := dir.normalized()
		var up := Vector3.UP if absf(d.y) < 0.95 else Vector3.RIGHT
		global_transform.basis = Basis.looking_at(d, up)  # -Z faces along the hit: sparks fly on through
	play()


func play() -> void:
	_sparks.speed_scale = time_scale
	_chips.speed_scale = time_scale
	var cols: Array = PALETTE.get(element, PALETTE[""])
	var k := 0.55 + 0.75 * strength
	_m_flash.albedo_color = Color(Color(cols[1]).lerp(Color(cols[0]), 0.35), 1.0)
	_m_star.albedo_color = Color(HOT, 1.0)
	_star.mesh = U.star_mesh(10, size * 0.2, size * 1.3, _rng, Color(cols[0]), Color(cols[1], 0.7))
	_m_ring.albedo_color = Color(cols[1], 1.0)
	_m_spark.albedo_color = Color(HOT, 1.0)
	_pm_spark.color = Color(cols[2]).lerp(Color(cols[0]), 0.25)
	_pm_spark.initial_velocity_min = 3.0 * k
	_pm_spark.initial_velocity_max = 8.0 * k
	_pm_spark.scale_min = 0.7 * k
	_pm_spark.scale_max = 1.2 * k
	_sparks.amount_ratio = 0.4 + 0.6 * strength
	U.start_burst(_sparks)
	var stone := element == "stone"
	_chips.visible = stone
	if stone:
		_pm_chip.initial_velocity_min = 2.0 * k
		_pm_chip.initial_velocity_max = 5.0 * k
		U.start_burst(_chips)
	_t = 0.0
	_playing = true
	visible = true
	scale = Vector3.ONE * (0.6 + 0.6 * strength)


func stop() -> void:
	_playing = false
	visible = false
	_sparks.emitting = false
	_chips.emitting = false


func is_playing() -> bool:
	return _playing


func _build() -> void:
	_m_flash = U.glow_mat(Color.WHITE, true, U.soft_tex(0.15), BaseMaterial3D.BILLBOARD_ENABLED)
	var q := QuadMesh.new()
	q.size = Vector2(1, 1)
	_flash = U.mesh_node(q, _m_flash, self)
	_m_star = U.glow_mat(Color.WHITE, false, null, BaseMaterial3D.BILLBOARD_ENABLED)
	_m_star.no_depth_test = true
	_m_star.render_priority = 2
	_star = U.mesh_node(null, _m_star, self)
	_m_ring = U.glow_mat(Color.WHITE, true, null, BaseMaterial3D.BILLBOARD_ENABLED)
	_ring = U.mesh_node(U.ring_mesh(1.0, 0.12, 48, Color.WHITE, true, true, 0, 0.5, true), _m_ring, self)
	# sparks: velocity-aligned streaks, thrown mostly along -Z (the hit direction) and to the sides
	_pm_spark = ParticleProcessMaterial.new()
	_pm_spark.direction = Vector3(0, 0, -1)
	_pm_spark.spread = 75.0
	_pm_spark.gravity = Vector3(0, -6, 0)
	_pm_spark.damping_min = 6.0
	_pm_spark.damping_max = 10.0
	_pm_spark.particle_flag_align_y = true
	_pm_spark.scale_curve = U.curve_tex([[0.0, 1.0], [0.6, 0.7], [1.0, 0.0]])
	_pm_spark.emission_shape = ParticleProcessMaterial.EMISSION_SHAPE_SPHERE
	_pm_spark.emission_sphere_radius = 0.05
	_m_spark = U.glow_mat(Color.WHITE, false)
	var sm := U.streak_mesh(0.22, 0.035)
	sm.surface_set_material(0, _m_spark)
	_sparks = U.particles(self, 22, 0.35, _pm_spark, sm, AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)), true)
	# stone chips (stone element only): toon-shaded bits with gravity
	_pm_chip = ParticleProcessMaterial.new()
	_pm_chip.direction = Vector3(0, 0.5, -1)
	_pm_chip.spread = 60.0
	_pm_chip.gravity = Vector3(0, -14, 0)
	_pm_chip.angular_velocity_min = -400.0
	_pm_chip.angular_velocity_max = 400.0
	_pm_chip.scale_min = 0.6
	_pm_chip.scale_max = 1.3
	_pm_chip.scale_curve = U.curve_tex([[0.0, 1.0], [0.75, 1.0], [1.0, 0.0]])
	_pm_chip.color = Color(0.55, 0.52, 0.62)
	var rock := U.rock_mesh(0.07, 7)
	rock.surface_set_material(0, U.toon_mat(Color.WHITE))
	_chips = U.particles(self, 8, 0.55, _pm_chip, rock, AABB(Vector3(-2, -2, -2), Vector3(4, 4, 4)), true)


func _process(delta: float) -> void:
	if not _playing:
		return
	var dt := minf(delta, 0.05) * time_scale
	if freeze_at >= 0.0 and _t + dt >= freeze_at:
		_t = freeze_at
		_sparks.speed_scale = 0.0
		_chips.speed_scale = 0.0
	else:
		_t += dt
		_sparks.speed_scale = dt / maxf(delta, 0.0001)  # particles follow the same (clamped) clock
		_chips.speed_scale = dt / maxf(delta, 0.0001)  # particles follow the same (clamped) clock
	var f := clampf(_t / 0.14, 0.0, 1.0)  # flash phase
	# flash: pops in fast, shrinks away
	var fs := size * 1.3 * (0.6 + 0.5 * sin(minf(f, 1.0) * PI * 0.5)) * (1.0 - f * 0.85)
	_flash.scale = Vector3.ONE * maxf(fs, 0.001)
	_m_flash.albedo_color.a = 0.8 * (1.0 - f * f)
	# star: sharp, short
	var sf := clampf(_t / 0.13, 0.0, 1.0)
	_star.scale = Vector3.ONE * (0.5 + 0.7 * sf)
	_m_star.albedo_color.a = 1.0 - sf * sf
	_star.visible = sf < 1.0
	# ring: expands and thins out
	var rf := clampf(_t / 0.24, 0.0, 1.0)
	_ring.scale = Vector3.ONE * size * (0.2 + 0.75 * (1.0 - pow(1.0 - rf, 3.0)))
	_m_ring.albedo_color.a = (1.0 - rf) * 0.9
	if _t > 0.05:
		U.end_burst(_sparks)
		U.end_burst(_chips)
	if _t >= DURATION and freeze_at < 0.0:
		_playing = false
		visible = false
		if auto_free:
			queue_free()
