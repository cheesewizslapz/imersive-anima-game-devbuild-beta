extends RefCounted
## Fire effects for Warrior Orange's moves (build lead, Oct 15, 2026; Tyler: "eternal flame ... badass", built from
## what the flame trail taught: noise-driven tongues, a red-orange-gold ramp, embers, no texture files).
## All use shaders/fx/flame_wall.gdshader on a strip (base + top edge) and free themselves.
##   burst(root, pos, radius, height, life)        a ring of fire that blasts out from a point (landings, launches)
##   line(root, from, to, height, life)            a fire wall left along the ground (Emberstep's flame cut)
##   ring(root, follow, radius, height, life)      a spinning ring of fire that follows a node (Cinder Cyclone)
##   chain(root, from, to, life)                   a burning chain line from the hand to a point (Chain Snare)
##   puff(root, pos)                               a small ring under the feet (the double jump)
## Every function returns the effect's Node3D. Reduce Motion is respected by the callers (they skip the spin).

const SHADER := "res://shaders/fx/flame_wall.gdshader"
const U := preload("res://assets/characters/fx/fx_util.gd")


static func _mat(intensity: float = 2.0, height: float = 1.0) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load(SHADER) as Shader
	m.set_shader_parameter("seed", randf())
	m.set_shader_parameter("intensity", intensity)
	m.set_shader_parameter("flame_height", height)
	m.render_priority = 1
	return m


## A strip through `pts` (world or local points), `height` tall, straight up (or along `up`).
static func _strip(pts: PackedVector3Array, height: float, closed: bool = false, up: Vector3 = Vector3.UP) -> ArrayMesh:
	var verts := PackedVector3Array()
	var uvs := PackedVector2Array()
	var cols := PackedColorArray()
	var normals := PackedVector3Array()
	var idx := PackedInt32Array()
	var along := 0.0
	var n := pts.size()
	var count := n + (1 if closed else 0)
	const ROWS := 8
	for i in count:
		var p := pts[i % n]
		if i > 0:
			along += p.distance_to(pts[(i - 1) % n])
		var u := along / maxf(height, 0.05)
		var before := pts[(i - 1 + n) % n] if closed else pts[maxi(i - 1, 0)]
		var after := pts[(i + 1) % n] if closed else pts[mini(i + 1, n - 1)]
		var normal := (after - before).cross(up).normalized()
		if normal.length_squared() < 0.01: normal = Vector3.FORWARD
		var edge := 1.0
		if not closed:
			edge = clampf(minf(float(i), float(count - 1 - i)) / 2.0, 0.0, 1.0)   # the ends taper in
		for row in ROWS:
			var v := float(row) / float(ROWS - 1)
			var profile := 0.88 + 0.10 * sin(along * 2.3) + 0.06 * sin(along * 5.1 + 0.8)
			var curl := normal * height * 0.10 * sin(along * 2.0 + v * 4.5) * v * v
			verts.append(p + up * height * v * profile + curl)
			uvs.append(Vector2(u, v))
			normals.append(normal)
			cols.append(Color(1, 1, 1, edge))
	for i in count - 1:
		for row in ROWS - 1:
			var a := i * ROWS + row
			idx.append_array([a, a + 1, a + ROWS, a + 1, a + ROWS + 1, a + ROWS])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = verts
	arr[Mesh.ARRAY_NORMAL] = normals
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_COLOR] = cols
	arr[Mesh.ARRAY_INDEX] = idx
	var m := ArrayMesh.new()
	m.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	return m


static func _circle(radius: float, seg: int = 40) -> PackedVector3Array:
	var pts := PackedVector3Array()
	for i in seg:
		var a := TAU * float(i) / float(seg)
		pts.append(Vector3(cos(a) * radius, 0.0, sin(a) * radius))
	return pts


static func _embers(amount: int, life: float, spread: float, speed: float, box: Vector3 = Vector3.ZERO) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.one_shot = true
	p.explosiveness = 0.85
	p.randomness = 0.6
	p.local_coords = false
	if box != Vector3.ZERO:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
		p.emission_box_extents = box
	else:
		p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
		p.emission_sphere_radius = 0.3
	p.direction = Vector3.UP
	p.spread = spread
	p.initial_velocity_min = speed * 0.4
	p.initial_velocity_max = speed
	p.gravity = Vector3(0, 2.0, 0)
	p.damping_min = 1.0
	p.damping_max = 2.5
	p.scale_amount_min = 0.03
	p.scale_amount_max = 0.09
	var g := Gradient.new()
	g.offsets = PackedFloat32Array([0.0, 0.25, 0.65, 1.0])
	g.colors = PackedColorArray([Color(1.0, 0.95, 0.7, 1.0), Color(1.0, 0.5, 0.08, 1.0), Color(0.9, 0.08, 0.02, 0.8), Color(0.3, 0.0, 0.0, 0.0)])
	p.color_ramp = g
	var q := QuadMesh.new()
	q.material = U.glow_mat(Color(2.4, 2.0, 1.6), true, U.soft_tex(0.35), BaseMaterial3D.BILLBOARD_PARTICLES)
	p.mesh = q
	p.emitting = true
	return p


static func _flash(node: Node3D, energy: float, range_m: float, life: float) -> void:
	var l := OmniLight3D.new()
	l.light_color = Color(1.0, 0.45, 0.12)
	l.light_energy = energy
	l.omni_range = range_m
	l.position = Vector3.UP * 0.8
	node.add_child(l)
	var tw := l.create_tween()
	tw.tween_property(l, "light_energy", 0.0, life)


static func _fade_free(node: Node3D, mats: Array, life: float, grow_from: float = 1.0) -> void:
	var tw := node.create_tween()
	tw.set_parallel(true)
	if grow_from != 1.0:
		node.scale = Vector3(grow_from, 1.0, grow_from)
		tw.tween_property(node, "scale", Vector3.ONE, minf(0.25, life * 0.3)).set_trans(Tween.TRANS_EXPO).set_ease(Tween.EASE_OUT)
	for m: ShaderMaterial in mats:
		var appear := minf(0.06, life * 0.12)
		m.set_shader_parameter("fade", 0.0)
		tw.tween_method(func(v: float) -> void: m.set_shader_parameter("fade", v), 0.0, 1.0, appear).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		tw.tween_method(func(v: float) -> void: m.set_shader_parameter("fade", v), 1.0, 0.0, life - appear).set_delay(appear).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN)
	tw.chain().tween_callback(node.queue_free)


static func _node(root: Node, name: String, pos: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = name
	root.add_child(n)
	n.global_position = pos
	return n


static func _mesh(parent: Node3D, mesh: Mesh, mat: Material) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.layers = 1 << 1
	parent.add_child(mi)
	return mi


static func burst(root: Node, pos: Vector3, radius: float = 4.0, height: float = 1.6, life: float = 0.9) -> Node3D:
	var n := _node(root, "flame_burst", pos)
	var mats := []
	for k in 2:   # an outer wall and a taller, tighter inner one
		var m := _mat(1.7 if k == 0 else 1.9, height * (1.0 if k == 0 else 1.5))
		_mesh(n, _strip(_circle(radius * (1.0 if k == 0 else 0.55)), height * (1.0 if k == 0 else 1.5), true), m)
		mats.append(m)
	n.add_child(_embers(60, 1.4, 70.0, 7.0, Vector3(radius * 0.6, 0.2, radius * 0.6)))
	_flash(n, 6.0, radius * 2.5, life)
	_fade_free(n, mats, life, 0.25)
	return n


static func line(root: Node, from: Vector3, to: Vector3, height: float = 0.9, life: float = 1.4) -> Node3D:
	var n := _node(root, "flame_line", from)
	var pts := PackedVector3Array()
	var steps := maxi(int(from.distance_to(to) / 0.3), 2)
	var sideways := (to - from).cross(Vector3.UP).normalized()
	for i in steps + 1:
		var t := float(i) / steps
		pts.append(from.lerp(to, t) - from + sideways * sin(t * PI) * sin(t * TAU * 1.5) * height * 0.12)
	var m := _mat(1.8, height)
	_mesh(n, _strip(pts, height), m)
	var mid := (to - from) * 0.5
	var e := _embers(40, 1.2, 40.0, 3.0, Vector3(absf(mid.x) + 0.2, 0.1, absf(mid.z) + 0.2))
	e.position = mid
	n.add_child(e)
	_flash(n, 3.0, 5.0, life * 0.6)
	_fade_free(n, [m], life)
	return n


static func ring(root: Node, follow: Node3D, radius: float = 2.6, height: float = 1.3, life: float = 1.6, spin: bool = true) -> Node3D:
	var n := _node(root, "flame_ring", follow.global_position)
	var mats := []
	for k in 2:
		var m := _mat(1.8, height * (1.0 + 0.4 * k))
		var mi := _mesh(n, _strip(_circle(radius * (1.0 - 0.18 * k), 48), height * (1.0 + 0.4 * k), true), m)
		mi.rotation.y = 0.4 * k
		mats.append(m)
	var e := _embers(80, 1.0, 30.0, 4.0, Vector3(radius, 0.2, radius))
	e.one_shot = false
	n.add_child(e)
	_flash(n, 4.0, radius * 3.0, life)
	n.set_meta(&"follow", follow)
	n.set_meta(&"spin", spin)
	var tw := n.create_tween()
	var previous_progress := [0.0]
	tw.tween_method(func(progress: float) -> void:
		if is_instance_valid(follow):
			n.global_position = follow.global_position
		if bool(n.get_meta(&"spin")):
			n.rotate_y((progress - previous_progress[0]) * life * 7.2)
		previous_progress[0] = progress, 0.0, 1.0, life)
	_fade_free(n, mats, life + 0.3, 0.4)
	return n


static func chain(root: Node, from: Vector3, to: Vector3, life: float = 0.5) -> Node3D:
	var n := _node(root, "flame_chain", from)
	var d := to - from
	var side := d.cross(Vector3.UP).normalized()
	if side.length_squared() < 0.01: side = Vector3.RIGHT
	var pts := PackedVector3Array()
	var steps := maxi(int(d.length() / 0.2), 2)
	for i in steps + 1:
		var t := float(i) / steps
		var envelope := sin(t * PI)
		pts.append(d * t + side * sin(t * TAU * 2.0) * envelope * 0.22 + Vector3.UP * envelope * 0.35)
	var m := _mat(2.0, 0.28)
	_mesh(n, _strip(pts, 0.28, false, side), m)
	var e := _embers(30, 0.8, 60.0, 2.5)
	e.position = d
	n.add_child(e)
	_fade_free(n, [m], life)
	return n


static func puff(root: Node, pos: Vector3) -> Node3D:
	var n := _node(root, "flame_puff", pos)
	var m := _mat(1.8, 0.35)
	m.set_shader_parameter("rise", 4.0)
	_mesh(n, _strip(_circle(0.55, 24), 0.35, true), m)
	n.add_child(_embers(24, 0.7, 80.0, 3.5))
	_fade_free(n, [m], 0.45, 0.3)
	return n
