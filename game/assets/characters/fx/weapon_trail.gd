extends Node3D
## weapon_trail.gd: a fading anime ribbon behind a swinging weapon. Made by the armoury helper (Claude), Oct 11, 2026.
## Feed it two world points per frame with add_points(base, tip) (e.g. the grip end and the blade tip), or set
## base_node / tip_node and it follows them by itself while playing. Bright at the tip edge, fading toward the base
## and with age; smoothed with Catmull-Rom so slow frame rates still give a clean arc.
## API: play(), stop() (stops adding; what is there fades out), set_strength(0..1), set_colors(main, edge), clear().

const U := preload("res://assets/characters/fx/fx_util.gd")
const HOT := Color(1.6, 1.6, 1.6)

@export var autoplay := false
@export var base_node: NodePath
@export var tip_node: NodePath
@export var color := Color(0.2, 0.9, 1.0)  ## body colour (storm cyan by default)
@export var edge_color := Color(1.0, 0.95, 0.7)  ## the bright tip edge
@export var life := 0.2  ## seconds one sample stays visible
@export var max_samples := 32
@export var subdivide := 4  ## smoothing steps between samples
@export_range(0.0, 1.0) var strength := 1.0
@export var use_frames := false  ## previews: age samples by frames (life = frames) instead of seconds
## Oct 15 (build lead): "flame" = a living red fire trail (shaders/fx/flame_trail.gdshader) with flame tongues
## licking past the blade tip and embers shed from the tip. Set before the node enters the tree.
@export var style := ""
@export var tongue := 0.26  ## flame: how far the tongues reach past the blade tip, in metres
const FLAME_SHADER := "res://shaders/fx/flame_trail.gdshader"

var _on := false
var _samples: Array = []  # each: [base: Vector3, tip: Vector3, born: float]
var _clock := 0.0
var _im := ImmediateMesh.new()
var _mesh: MeshInstance3D
var _mat: Material
var _embers: CPUParticles3D


func _ready() -> void:
	if style == "flame":
		var sm := ShaderMaterial.new()
		sm.shader = load(FLAME_SHADER) as Shader
		sm.render_priority = 1
		_mat = sm
		life = maxf(life, 0.34)
		max_samples = maxi(max_samples, 40)
		_embers = _make_embers()
		add_child(_embers)
	else:
		_mat = U.glow_mat(HOT, false)
		_mat.render_priority = 1
	_mesh = U.mesh_node(_im, _mat, self)
	_mesh.top_level = true  # points are in world space
	_mesh.global_transform = Transform3D.IDENTITY
	_mesh.custom_aabb = AABB(Vector3(-1e4, -1e4, -1e4), Vector3(2e4, 2e4, 2e4))
	if autoplay:
		play()


func play() -> void:
	_on = true
	if _embers:
		_embers.emitting = true


func stop() -> void:
	_on = false
	if _embers:
		_embers.emitting = false


## Embers shed from the blade tip while the swing runs: small hot sparks that rise, cool from gold to red and die.
func _make_embers() -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = "embers"
	p.top_level = true
	p.emitting = false
	p.amount = 48
	p.lifetime = 0.9
	p.explosiveness = 0.0
	p.randomness = 0.6
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = 0.08
	p.direction = Vector3(0, 1, 0)
	p.spread = 180.0
	p.initial_velocity_min = 0.6
	p.initial_velocity_max = 2.4
	p.gravity = Vector3(0, 2.6, 0)
	p.damping_min = 1.5
	p.damping_max = 3.0
	p.scale_amount_min = 0.025
	p.scale_amount_max = 0.07
	p.scale_amount_curve = U.curve_tex([[0.0, 1.0], [0.7, 0.7], [1.0, 0.0]]).curve
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.65, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.95, 0.7, 1.0), Color(1.0, 0.5, 0.08, 1.0), Color(0.9, 0.08, 0.02, 0.8), Color(0.3, 0.0, 0.0, 0.0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = U.glow_mat(Color(2.4, 2.0, 1.6), true, U.soft_tex(0.35), BaseMaterial3D.BILLBOARD_PARTICLES)
	p.mesh = q
	return p


func clear() -> void:
	_samples.clear()
	_im.clear_surfaces()


func set_strength(s: float) -> void:
	strength = clampf(s, 0.0, 1.0)


func set_colors(main: Color, edge: Color) -> void:
	color = main
	edge_color = edge


func is_playing() -> bool:
	return _on


func add_points(base: Vector3, tip: Vector3) -> void:
	if not _on:
		return
	if not _samples.is_empty():
		var last: Array = _samples[-1]
		if (last[1] as Vector3).distance_squared_to(tip) < 0.0001:
			last[2] = _clock
			return
	_samples.append([base, tip, _clock])
	if _embers:
		_embers.global_position = tip
	while _samples.size() > max_samples:
		_samples.pop_front()


func _process(delta: float) -> void:
	_clock += 1.0 if use_frames else delta
	if _on and not base_node.is_empty() and not tip_node.is_empty():
		var b := get_node_or_null(base_node) as Node3D
		var t := get_node_or_null(tip_node) as Node3D
		if b and t:
			add_points(b.global_position, t.global_position)
	while not _samples.is_empty() and _clock - float(_samples[0][2]) > life:
		_samples.pop_front()
	_draw()


func _cr(p0: Vector3, p1: Vector3, p2: Vector3, p3: Vector3, t: float) -> Vector3:
	var t2 := t * t
	var t3 := t2 * t
	return 0.5 * ((2.0 * p1) + (-p0 + p2) * t + (2.0 * p0 - 5.0 * p1 + 4.0 * p2 - p3) * t2
			+ (-p0 + 3.0 * p1 - 3.0 * p2 + p3) * t3)


func _draw() -> void:
	_im.clear_surfaces()
	var n := _samples.size()
	if n < 2 or strength <= 0.0:
		return
	if style == "flame":
		_draw_flame()
		return
	# smooth the samples into a denser strip
	var bases := PackedVector3Array()
	var tips := PackedVector3Array()
	var ages := PackedFloat32Array()
	for i in n - 1:
		var i0: int = maxi(i - 1, 0)
		var i3: int = mini(i + 2, n - 1)
		for k in subdivide:
			var t := float(k) / subdivide
			bases.append(_cr(_samples[i0][0], _samples[i][0], _samples[i + 1][0], _samples[i3][0], t))
			tips.append(_cr(_samples[i0][1], _samples[i][1], _samples[i + 1][1], _samples[i3][1], t))
			ages.append(lerpf(_clock - float(_samples[i][2]), _clock - float(_samples[i + 1][2]), t) / life)
	bases.append(_samples[n - 1][0])
	tips.append(_samples[n - 1][1])
	ages.append((_clock - float(_samples[n - 1][2])) / life)
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var m := bases.size()
	for i in m - 1:
		var a0 := pow(clampf(1.0 - ages[i], 0.0, 1.0), 1.5) * strength
		var a1 := pow(clampf(1.0 - ages[i + 1], 0.0, 1.0), 1.5) * strength
		# three bands from tip to base: hot edge, body, fade
		var e0 := tips[i]
		var e1 := tips[i + 1]
		var mid0 := tips[i].lerp(bases[i], 0.18)
		var mid1 := tips[i + 1].lerp(bases[i + 1], 0.18)
		var b0 := tips[i].lerp(bases[i], 0.85)
		var b1 := tips[i + 1].lerp(bases[i + 1], 0.85)
		U.quad(_im, e0, e1, mid1, mid0, Color(edge_color, a0), Color(edge_color, a1), Color(color, a1 * 0.95),
				Color(color, a0 * 0.95))
		U.quad(_im, mid0, mid1, b1, b0, Color(color, a0 * 0.95), Color(color, a1 * 0.95), Color(color, 0.0),
				Color(color, 0.0))
	_im.surface_end()


## The flame strip: the smoothed samples as columns (UV.x = age), four rows from the flame tips past the blade tip
## to the grip end (UV.y 0, tip_line, 0.55, 1). The shader does the fire; COLOR.a carries strength and fade.
func _draw_flame() -> void:
	var n := _samples.size()
	var cols: Array = []   # each: [tongue point, tip, mid, base, age]
	for i in n - 1:
		var i0: int = maxi(i - 1, 0)
		var i3: int = mini(i + 2, n - 1)
		for k in subdivide:
			var t := float(k) / subdivide
			var b := _cr(_samples[i0][0], _samples[i][0], _samples[i + 1][0], _samples[i3][0], t)
			var p := _cr(_samples[i0][1], _samples[i][1], _samples[i + 1][1], _samples[i3][1], t)
			var age := lerpf(_clock - float(_samples[i][2]), _clock - float(_samples[i + 1][2]), t) / life
			cols.append(_flame_col(b, p, age))
	cols.append(_flame_col(_samples[n - 1][0], _samples[n - 1][1], (_clock - float(_samples[n - 1][2])) / life))
	cols.reverse()   # newest first, so UV.x runs from the blade (0) back along the trail (1)
	var vs := [0.0, 0.22, 0.55, 1.0]
	_im.surface_begin(Mesh.PRIMITIVE_TRIANGLES)
	var m := cols.size()
	for i in m - 1:
		var c0: Array = cols[i]
		var c1: Array = cols[i + 1]
		var u0 := float(i) / float(m - 1)
		var u1 := float(i + 1) / float(m - 1)
		var a0 := clampf(1.0 - float(c0[4]), 0.0, 1.0) * strength
		var a1 := clampf(1.0 - float(c1[4]), 0.0, 1.0) * strength
		for r in 3:
			_fv(c0[r], u0, vs[r], a0)
			_fv(c1[r], u1, vs[r], a1)
			_fv(c1[r + 1], u1, vs[r + 1], a1)
			_fv(c0[r], u0, vs[r], a0)
			_fv(c1[r + 1], u1, vs[r + 1], a1)
			_fv(c0[r + 1], u0, vs[r + 1], a0)
	_im.surface_end()


func _flame_col(base: Vector3, tip: Vector3, age: float) -> Array:
	var dir := tip - base
	var dl := dir.length()
	var out := dir / dl if dl > 0.0001 else Vector3.UP
	var reach := tongue * (1.0 - 0.45 * clampf(age, 0.0, 1.0))
	return [tip + out * reach, tip, tip.lerp(base, 0.35), tip.lerp(base, 0.8), age]


func _fv(p: Vector3, u: float, v: float, a: float) -> void:
	_im.surface_set_color(Color(1, 1, 1, a))
	_im.surface_set_uv(Vector2(u, v))
	_im.surface_add_vertex(p)
