class_name AnimaGrassBlade
extends RefCounted
## Builds anime grass meshes in code (Claude, Oct 11, 2026). No Blender needed.
## UV.y runs 0 at the root to 1 at the tip: toon_grass.gdshader reads it for the 2 colour tones and the wind.
## Normals point straight up, so blades light like the ground they stand on.
## Example:  var mesh := AnimaGrassBlade.clump(5, 0.14, 0.55)


## One tapered, gently curved blade. Root at the origin, growing up +Y.
static func blade(height := 0.6, width := 0.07, segments := 3, curve := 0.12) -> ArrayMesh:
	return clump(1, 0.0, height, width, segments, curve, 0.0, 1)


## A tuft of blades in one mesh, fanning outward, so a MultiMesh draws fewer, chunkier instances.
## Triangles: blades * (2 * segments - 1).
static func clump(blades := 5, radius := 0.12, height := 0.6, width := 0.07, segments := 3,
		curve := 0.15, height_jitter := 0.35, clump_seed := 1) -> ArrayMesh:
	var rng := RandomNumberGenerator.new()
	rng.seed = clump_seed
	segments = maxi(segments, 1)
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for b in blades:
		var spread := TAU * float(b) / float(maxi(blades, 1)) + rng.randf_range(-0.5, 0.5)
		var out := Vector3(cos(spread), 0.0, sin(spread))
		var r := radius * sqrt(rng.randf_range(0.1, 1.0)) if blades > 1 else 0.0
		var root := out * r
		var face := spread + PI * 0.5 + rng.randf_range(-0.6, 0.6)   # blades mostly face around the tuft
		var side := Vector3(cos(face), 0.0, sin(face))
		var lean := out * curve * rng.randf_range(0.6, 1.3) if blades > 1 else Vector3(0.0, 0.0, curve)
		var h := height * (1.0 - height_jitter * rng.randf())
		var w := width * rng.randf_range(0.8, 1.2)
		var left := PackedVector3Array()
		var right := PackedVector3Array()
		var vs := PackedFloat32Array()
		for s in segments:
			var f := float(s) / float(segments)
			var c := root + Vector3(0.0, h * f, 0.0) + lean * h * f * f
			var half := w * 0.5 * (1.0 - f * 0.8)
			left.append(c - side * half)
			right.append(c + side * half)
			vs.append(f)
		var tip := root + Vector3(0.0, h, 0.0) + lean * h
		for s in segments - 1:
			_tri(st, left[s], right[s], right[s + 1], vs[s], vs[s], vs[s + 1], 0.0, 1.0, 1.0)
			_tri(st, left[s], right[s + 1], left[s + 1], vs[s], vs[s + 1], vs[s + 1], 0.0, 1.0, 0.0)
		var l := segments - 1
		_tri(st, left[l], right[l], tip, vs[l], vs[l], 1.0, 0.0, 1.0, 0.5)
	return st.commit()


static func _tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, va: float, vb: float, vc: float,
		ua: float, ub: float, uc: float) -> void:
	for p: Array in [[a, ua, va], [b, ub, vb], [c, uc, vc]]:
		st.set_normal(Vector3.UP)
		st.set_uv(Vector2(p[1], p[2]))
		st.add_vertex(p[0])
