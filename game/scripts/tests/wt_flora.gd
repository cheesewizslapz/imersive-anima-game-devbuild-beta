extends RefCounted
## Stamps the recorded plants and leaf cards onto each island as MultiMeshes (one draw call per plant kind per island).
## Data comes from island_flora_instances*.json written by the Blender generator. Coordinates there are Blender (Z up); we convert.

const LIB := "res://assets/world_tree_v4/lib/"
const REG := [Vector4(0.05000, 0.04444, 0.18333, 0.43333), Vector4(0.22778, 0.04444, 0.36111, 0.43333), Vector4(0.40222, 0.04444, 0.54111, 0.52222), Vector4(0.56889, 0.04444, 0.70778, 0.52222), Vector4(0.78333, 0.04444, 0.96111, 0.26667), Vector4(0.77444, 0.31667, 0.96667, 0.56111), Vector4(0.01667, 0.45333, 0.28889, 0.98667), Vector4(0.29111, 0.59222, 0.57444, 0.98667), Vector4(0.61444, 0.58111, 0.74667, 0.69778), Vector4(0.61889, 0.70889, 0.75000, 0.83889), Vector4(0.61111, 0.84444, 0.74444, 0.98333), Vector4(0.78889, 0.69444, 0.87778, 0.97778), Vector4(0.89222, 0.69778, 0.98333, 0.97778)]
const ASP := [0.3429, 0.3429, 0.2907, 0.2907, 0.8000, 0.7864, 0.5104, 0.7183, 1.1333, 1.0085, 0.9600, 0.3137, 0.3254]

var plant_cache := {}   # name -> {mesh, c0, dim}
var leaf_mesh: ArrayMesh
var leaf_mat: ShaderMaterial
var vis_end := 7000.0

static func b2g(v: Vector3) -> Vector3:
	return Vector3(v.x, v.z, -v.y)

func _make_leaf() -> void:
	# Curved sheet; the atlas alpha defines each species' outline. A pointed
	# geometric outline forced even round/fan species into the same spear shape.
	var rows := 7
	var vs := PackedVector3Array()
	var uvs := PackedVector2Array()
	var nrm := PackedVector3Array()
	for r in rows:
		var y := float(r) / float(rows - 1)
		for c in 3:
			var x := float(c) - 1.0
			var z := -x * x * 0.18 - y * y * 0.30 + 0.08 * y
			vs.append(Vector3(x, y, z))
			uvs.append(Vector2(0.5 + 0.5 * x, y))
			nrm.append(Vector3(x * 0.36, y * 0.60 - 0.08, 1.0).normalized())
	var idx := PackedInt32Array()
	for r in rows - 1:
		for c in 2:
			var a := r * 3 + c
			idx.append_array([a, a + 1, a + 4, a, a + 4, a + 3])
	var arr := []
	arr.resize(Mesh.ARRAY_MAX)
	arr[Mesh.ARRAY_VERTEX] = vs
	arr[Mesh.ARRAY_TEX_UV] = uvs
	arr[Mesh.ARRAY_NORMAL] = nrm
	arr[Mesh.ARRAY_INDEX] = idx
	leaf_mesh = ArrayMesh.new()
	leaf_mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arr)
	var regs := ""
	for i in REG.size():
		var rg: Vector4 = REG[i]
		regs += "vec4(%f, %f, %f, %f)" % [rg.x, rg.y, rg.z, rg.w]
		if i < REG.size() - 1: regs += ", "
	var sh := Shader.new()
	sh.code = """shader_type spatial;
render_mode cull_disabled;
uniform sampler2D atlas : source_color, filter_linear_mipmap, repeat_disable;
uniform float sway : hint_range(0.0, 1.0) = 0.35;
global uniform float night_amount;
const vec4 REGS[13] = vec4[13](%s);
varying float v_tip;
varying vec2 v_custom;
void vertex() {
	v_tip = UV.y;
	v_custom = INSTANCE_CUSTOM.rg;
	vec3 wp = (MODEL_MATRIX * vec4(0.0, 0.0, 0.0, 1.0)).xyz;
	float field = wp.x * 0.0013 + wp.z * 0.0017;
	float phase = INSTANCE_CUSTOM.g * 6.28;
	float gust = sin(TIME * 0.65 + field) * 0.65 + sin(TIME * 0.31 + field * 1.7) * 0.35;
	float flutter = sin(TIME * 2.1 + phase + field * 3.0);
	float bend = UV.y * UV.y;
	// Rooted bases stay still; large-scale wind is shared, tip flutter varies.
	VERTEX.z += (gust * 0.24 + flutter * 0.045) * bend * sway;
	VERTEX.x += (gust * 0.12 + sin(TIME * 1.4 + phase) * 0.025) * bend * sway;
}
void fragment() {
	int i = clamp(int(v_custom.r + 0.5), 0, 12);
	vec4 r = REGS[i];
	vec2 uv = vec2(mix(r.x, r.z, UV.x), mix(r.w, r.y, UV.y));
	vec4 t = texture(atlas, uv);
	// painted-in depth: dark where the leaf meets the twig, lighter and warmer at the tip, darker along the fold
	float base_dark = mix(0.5, 1.0, smoothstep(0.0, 0.55, v_tip));
	float fold = 1.0 - 0.22 * (1.0 - abs(UV.x - 0.5) * 2.0);
	float tint = 0.82 + 0.36 * v_custom.g;
	ALBEDO = t.rgb * base_dark * fold * tint;
	ALPHA = t.a;
	ALPHA_SCISSOR_THRESHOLD = 0.5;
	ROUGHNESS = 0.85;
	SPECULAR = 0.25;
	SSS_STRENGTH = 0.0;
	BACKLIGHT = t.rgb * vec3(0.55, 0.8, 0.25) * 0.5;
	float living_tip = smoothstep(0.7, 0.98, v_tip) * step(0.84, v_custom.g);
	float breath = 0.91 + 0.09 * sin(TIME * 0.7 + v_custom.g * 6.28);
	EMISSION = mix(t.rgb, vec3(0.2, 0.8, 0.65), 0.65) * living_tip * mix(0.10, 1.1, night_amount) * breath;
	NORMAL = normalize(mix(NORMAL, vec3(0.0, 0.0, FRONT_FACING ? 1.0 : -1.0), 0.0));
}
""" % regs
	leaf_mat = ShaderMaterial.new()
	leaf_mat.shader = sh
	leaf_mat.set_shader_parameter("atlas", load(LIB + "Leaves.png"))

func _plant(name: String) -> Dictionary:
	if plant_cache.has(name):
		return plant_cache[name]
	var res := {}
	var ps := load(LIB + name + ".gltf") as PackedScene
	if ps != null:
		var n: Node = ps.instantiate()
		var mi := _first_mesh(n)
		if mi != null:
			var m: Mesh = mi.mesh
			var bb := m.get_aabb()
			res = {"mesh": m, "c0": Vector3(bb.position.x + bb.size.x * 0.5, bb.position.y, bb.position.z + bb.size.z * 0.5), "dim": maxf(0.01, maxf(bb.size.x, maxf(bb.size.y, bb.size.z)))}
		n.queue_free()
	plant_cache[name] = res
	return res

func _first_mesh(n: Node) -> MeshInstance3D:
	if n is MeshInstance3D: return n
	for c in n.get_children():
		var r := _first_mesh(c)
		if r != null: return r
	return null

func build(islands: Dictionary, json_path: String) -> Dictionary:
	var txt := FileAccess.get_file_as_string(json_path)
	var data: Variant = JSON.parse_string(txt)
	if typeof(data) != TYPE_DICTIONARY:
		push_error("bad flora json " + json_path)
		return {}
	_make_leaf()
	var rng := RandomNumberGenerator.new()
	rng.seed = 11
	var n_leaf := 0
	var n_plant := 0
	for iname: String in (data as Dictionary).keys():
		if not islands.has(iname): continue
		var host: Node3D = islands[iname]
		var rec: Dictionary = data[iname]
		# leaves: one MultiMesh
		var leaves: Array = rec.get("leaves", [])
		if leaves.size() > 0:
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.use_custom_data = true
			mm.mesh = leaf_mesh
			mm.instance_count = leaves.size()
			for i in leaves.size():
				var L: Array = leaves[i]
				var ri := int(L[0])
				var u := b2g(Vector3(L[4], L[5], L[6])).normalized()
				var sd := b2g(Vector3(L[7], L[8], L[9])).normalized()
				var len_: float = L[10]
				var w: float = len_ * ASP[ri] * 0.5
				var bz := sd.cross(u).normalized() * len_ * 0.20
				mm.set_instance_transform(i, Transform3D(Basis(sd * w, u * len_, bz), b2g(Vector3(L[1], L[2], L[3]))))
				mm.set_instance_custom_data(i, Color(float(ri), rng.randf(), 0, 0))
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.material_override = leaf_mat
			mmi.visibility_range_end = vis_end
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			host.add_child(mmi)
			n_leaf += leaves.size()
		# plants: one MultiMesh per kind
		var by_kind := {}
		for P: Array in rec.get("plants", []):
			var k: String = P[0]
			if not by_kind.has(k): by_kind[k] = []
			by_kind[k].append(P)
		for k: String in by_kind.keys():
			var pl := _plant(k)
			if pl.is_empty(): continue
			var arr: Array = by_kind[k]
			var mm := MultiMesh.new()
			mm.transform_format = MultiMesh.TRANSFORM_3D
			mm.mesh = pl["mesh"]
			mm.instance_count = arr.size()
			for i in arr.size():
				var P: Array = arr[i]
				var up := b2g(Vector3(P[4], P[5], P[6])).normalized()
				var s: float = float(P[7]) / float(pl["dim"])
				var b := Basis(Quaternion(Vector3.UP, up)) * Basis(Vector3.UP, float(P[8])) * Basis.from_scale(Vector3(s, s, s))
				var pos := b2g(Vector3(P[1], P[2], P[3]))
				mm.set_instance_transform(i, Transform3D(b, pos - b * pl["c0"]))
			var mmi := MultiMeshInstance3D.new()
			mmi.multimesh = mm
			mmi.visibility_range_end = vis_end
			mmi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			host.add_child(mmi)
			n_plant += arr.size()
	return {"leaves": n_leaf, "plants": n_plant}
