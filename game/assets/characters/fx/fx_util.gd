extends RefCounted
## fx_util.gd: shared builders for the character effects (armoury helper, Claude, Oct 11, 2026).
## Glow materials, soft sprites, curves and small procedural meshes, all made at runtime,
## so the fx folder needs no texture files. Use with: const U := preload("res://assets/characters/fx/fx_util.gd")


## Flat glow material (unshaded, vertex colour x albedo). additive=true for halos, false for crisp solid shapes.
static func glow_mat(color: Color, additive: bool = true, tex: Texture2D = null,
		billboard: BaseMaterial3D.BillboardMode = BaseMaterial3D.BILLBOARD_DISABLED) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD if additive else BaseMaterial3D.BLEND_MODE_MIX
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = color
	m.disable_receive_shadows = true
	m.disable_fog = true
	if tex:
		m.albedo_texture = tex
	m.billboard_mode = billboard
	if billboard == BaseMaterial3D.BILLBOARD_PARTICLES:
		m.billboard_keep_scale = true
	return m


## Two-band toon material for solid bits (stone chips, rocks): Godot's built-in toon diffuse, no textures.
static func toon_mat(color: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = color
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	m.roughness = 1.0
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.vertex_color_use_as_albedo = true
	m.rim_enabled = true
	m.rim = 0.35
	m.rim_tint = 0.6
	return m


## Round soft sprite. hardness 0..0.9 keeps a solid core of that radius fraction.
static func soft_tex(hardness: float = 0.0) -> GradientTexture2D:
	var g := Gradient.new()
	if hardness > 0.0:
		g.offsets = PackedFloat32Array([0.0, hardness, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.85), Color(1, 1, 1, 0)])
	else:
		g.offsets = PackedFloat32Array([0.0, 1.0])
		g.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	var t := GradientTexture2D.new()
	t.gradient = g
	t.fill = GradientTexture2D.FILL_RADIAL
	t.fill_from = Vector2(0.5, 0.5)
	t.fill_to = Vector2(0.5, 0.0)
	t.width = 64
	t.height = 64
	return t


static func curve_tex(points: Array) -> CurveTexture:
	var c := Curve.new()
	for p: Array in points:
		c.add_point(Vector2(p[0], p[1]))
	var t := CurveTexture.new()
	t.curve = c
	return t


static func grad_tex(offsets: Array, colors: Array) -> GradientTexture1D:
	var g := Gradient.new()
	g.offsets = PackedFloat32Array(offsets)
	g.colors = PackedColorArray(colors)
	var t := GradientTexture1D.new()
	t.gradient = g
	return t


static func shade(c: Color, k: float) -> Color:
	return Color(c.r * k, c.g * k, c.b * k, c.a)


## Flat ring band on the ground (XZ plane). Soft edges fade to alpha 0. dashes>0 cuts it into segments.
static func ring_mesh(radius: float, width: float, segs: int, col: Color, soft_in: bool = true,
		soft_out: bool = true, dashes: int = 0, duty: float = 0.5, xy: bool = false) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rs := PackedFloat32Array([maxf(radius - width * 0.5, 0.0), radius, radius + width * 0.5])
	var al := PackedFloat32Array([0.0 if soft_in else 1.0, 1.0, 0.0 if soft_out else 1.0])
	for i in segs:
		if dashes > 0 and fmod(float(i) / segs * dashes, 1.0) > duty:
			continue
		var a0 := TAU * i / segs
		var a1 := TAU * (i + 1) / segs
		var d0 := Vector3(cos(a0), sin(a0), 0) if xy else Vector3(cos(a0), 0, sin(a0))
		var d1 := Vector3(cos(a1), sin(a1), 0) if xy else Vector3(cos(a1), 0, sin(a1))
		for k in 2:
			var ca := Color(col, col.a * al[k])
			var cb := Color(col, col.a * al[k + 1])
			_tri(st, d0 * rs[k], d1 * rs[k], d1 * rs[k + 1], ca, ca, cb)
			_tri(st, d0 * rs[k], d1 * rs[k + 1], d0 * rs[k + 1], ca, cb, cb)
	return st.commit()


## Filled disc on the ground: centre colour to edge colour.
static func disc_mesh(radius: float, segs: int, c_centre: Color, c_edge: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var a0 := TAU * i / segs
		var a1 := TAU * (i + 1) / segs
		_tri(st, Vector3.ZERO, Vector3(cos(a0), 0, sin(a0)) * radius, Vector3(cos(a1), 0, sin(a1)) * radius,
				c_centre, c_edge, c_edge)
	return st.commit()


## Ring of small diamond rune ticks on the ground, between r0 and r1.
static func tick_mesh(r0: float, r1: float, count: int, width: float, col: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in count:
		var a := TAU * i / count
		var d := Vector3(cos(a), 0, sin(a))
		var s := Vector3(-d.z, 0, d.x) * width
		var p0 := d * r0
		var p1 := d * r1
		var m := d * lerpf(r0, r1, 0.45)
		var c1 := Color(col, col.a * 0.6)
		_tri(st, p0, m + s, p1, col, col, c1)
		_tri(st, p0, p1, m - s, col, c1, col)
	return st.commit()


## Six-sided crystal (bipyramid) with faceted vertex shading so it reads unshaded. Long axis +Y.
static func crystal_mesh(h: float, w: float, top: Color, bottom: Color, sides: int = 6) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var up := Vector3(0, h * 0.62, 0)
	var dn := Vector3(0, -h * 0.38, 0)
	for i in sides:
		var a0 := TAU * i / sides
		var a1 := TAU * (i + 1) / sides
		var p0 := Vector3(cos(a0) * w, 0, sin(a0) * w)
		var p1 := Vector3(cos(a1) * w, 0, sin(a1) * w)
		var k := 0.7 + 0.3 * cos(a0 + 0.9)
		var ct := shade(top, k * 1.15)
		var cm := shade(top.lerp(bottom, 0.5), k)
		var cb := shade(bottom, k * 0.9)
		_tri(st, up, p1, p0, ct, cm, cm)
		_tri(st, dn, p0, p1, cb, cm, cm)
	return st.commit()


## Faceted rock: a jittered icosahedron with flat outward normals (for toon_mat).
static func rock_mesh(size: float, seed_value: int, squash: float = 0.8) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = seed_value
	var t := (1.0 + sqrt(5.0)) / 2.0
	var v: Array[Vector3] = [Vector3(-1, t, 0), Vector3(1, t, 0), Vector3(-1, -t, 0), Vector3(1, -t, 0),
		Vector3(0, -1, t), Vector3(0, 1, t), Vector3(0, -1, -t), Vector3(0, 1, -t),
		Vector3(t, 0, -1), Vector3(t, 0, 1), Vector3(-t, 0, -1), Vector3(-t, 0, 1)]
	var f := [[0, 11, 5], [0, 5, 1], [0, 1, 7], [0, 7, 10], [0, 10, 11], [1, 5, 9], [5, 11, 4], [11, 10, 2],
		[10, 7, 6], [7, 1, 8], [3, 9, 4], [3, 4, 2], [3, 2, 6], [3, 6, 8], [3, 8, 9], [4, 9, 5], [2, 4, 11],
		[6, 2, 10], [8, 6, 7], [9, 8, 1]]
	for i in v.size():
		var p := v[i].normalized() * size * 0.5 * rng.randf_range(0.72, 1.15)
		v[i] = Vector3(p.x, p.y * squash, p.z)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for face: Array in f:
		var a := v[face[0]]
		var b := v[face[1]]
		var c := v[face[2]]
		var n := (b - a).cross(c - a).normalized()
		if n.dot((a + b + c) / 3.0) < 0.0:
			n = -n
		for p: Vector3 in [a, b, c]:
			st.set_normal(n)
			st.add_vertex(p)
	return st.commit()


## Streak mesh for velocity-aligned particles: two crossed quads along +Y, bright head, faded tail.
static func streak_mesh(length: float, width: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var head := Color(1, 1, 1, 1)
	var tail := Color(1, 1, 1, 0)
	for s: Vector3 in [Vector3(width * 0.5, 0, 0), Vector3(0, 0, width * 0.5)]:
		var top := Vector3(0, length * 0.5, 0)
		var mid := Vector3(0, length * 0.2, 0)
		var bot := Vector3(0, -length * 0.5, 0)
		_tri(st, top, mid + s, mid - s, head, head, head)
		_tri(st, mid - s, mid + s, bot, head, head, tail)
	return st.commit()


## Anime starburst (flat, in the XY plane, for a billboard): n sharp spikes around a core.
static func star_mesh(n: int, r_in: float, r_out: float, rng: RandomNumberGenerator, col: Color,
		col_tip: Color) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in n:
		var a := TAU * (i + rng.randf_range(-0.2, 0.2)) / n
		var ro := r_out * rng.randf_range(0.55, 1.0) * (1.0 if i % 2 == 0 else 0.6)
		var hw := TAU / n * 0.32
		var tip := Vector3(cos(a), sin(a), 0) * ro
		var l := Vector3(cos(a - hw), sin(a - hw), 0) * r_in
		var r := Vector3(cos(a + hw), sin(a + hw), 0) * r_in
		_tri(st, Vector3.ZERO, l, tip, col, col, col_tip)
		_tri(st, Vector3.ZERO, tip, r, col, col_tip, col)
	return st.commit()


## Points from a to b with random sideways jitter (lightning), strongest in the middle.
static func jag(a: Vector3, b: Vector3, rng: RandomNumberGenerator, amount: float, steps: int) -> PackedVector3Array:
	var pts := PackedVector3Array()
	var d := b - a
	var dl := d.length()
	var dn := d / maxf(dl, 0.0001)
	var ref := Vector3.UP if absf(dn.y) < 0.9 else Vector3.RIGHT
	var s1 := dn.cross(ref).normalized()
	var s2 := dn.cross(s1).normalized()
	for i in steps + 1:
		var t := float(i) / steps
		var p := a + d * t
		if i > 0 and i < steps:
			var k := amount * dl * (0.35 + 0.65 * sin(PI * t))
			p += s1 * rng.randf_range(-k, k) + s2 * rng.randf_range(-k, k)
		pts.append(p)
	return pts


## Adds a tapering ribbon along pts to an ImmediateMesh surface (two crossed strips so it reads from any side).
static func ribbon(im: ImmediateMesh, pts: PackedVector3Array, width: float, c0: Color, c1: Color,
		taper: float = 0.6) -> void:
	var n := pts.size()
	for i in n - 1:
		var p0 := pts[i]
		var p1 := pts[i + 1]
		var dir := (p1 - p0).normalized()
		var ref := Vector3.UP if absf(dir.y) < 0.9 else Vector3.RIGHT
		var s1 := dir.cross(ref).normalized()
		var s2 := dir.cross(s1).normalized()
		var t0 := float(i) / (n - 1)
		var t1 := float(i + 1) / (n - 1)
		var ca := c0.lerp(c1, t0)
		var cb := c0.lerp(c1, t1)
		var w0 := width * (1.0 - taper * t0)
		var w1 := width * (1.0 - taper * t1)
		for s: Vector3 in [s1, s2]:
			quad(im, p0 - s * w0, p0 + s * w0, p1 + s * w1, p1 - s * w1, ca, ca, cb, cb)


## Quad a-b-c-d (a,b one edge; d,c the opposite edge) into an open ImmediateMesh triangle surface.
static func quad(im: ImmediateMesh, a: Vector3, b: Vector3, c: Vector3, d: Vector3, ca: Color, cb: Color,
		cc: Color, cd: Color) -> void:
	itri(im, a, b, c, ca, cb, cc)
	itri(im, a, c, d, ca, cc, cd)


static func itri(im: ImmediateMesh, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	im.surface_set_color(ca)
	im.surface_add_vertex(a)
	im.surface_set_color(cb)
	im.surface_add_vertex(b)
	im.surface_set_color(cc)
	im.surface_add_vertex(c)


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, ca: Color, cb: Color, cc: Color) -> void:
	st.set_color(ca)
	st.add_vertex(a)
	st.set_color(cb)
	st.add_vertex(b)
	st.set_color(cc)
	st.add_vertex(c)


static func mesh_node(mesh: Mesh, mat: Material, parent: Node) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.mesh = mesh
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	parent.add_child(mi)
	return mi


## A GPUParticles3D with sane defaults for these effects.
static func particles(parent: Node, amount: int, lifetime: float, pm: ParticleProcessMaterial, draw: Mesh,
		aabb: AABB, one_shot: bool = false) -> GPUParticles3D:
	var p := GPUParticles3D.new()
	p.amount = amount
	p.lifetime = lifetime
	p.process_material = pm
	p.draw_pass_1 = draw
	p.visibility_aabb = aabb
	# Bursts use a looping emitter that the effect switches off after its first emission (see end_burst):
	# real one_shot emitters drew nothing in our tests on Godot 4.7.1 with this setup.
	p.one_shot = false
	p.emitting = false
	p.local_coords = false
	p.fixed_fps = 0
	p.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if one_shot:
		p.explosiveness = 1.0
	parent.add_child(p)
	return p


## Start a burst emitter from fresh (pair with end_burst a moment later).
static func start_burst(p: GPUParticles3D) -> void:
	p.restart()
	p.emitting = true


static func end_burst(p: GPUParticles3D) -> void:
	if p.emitting:
		p.emitting = false
