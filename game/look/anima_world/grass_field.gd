@tool
class_name AnimaGrassField
extends MultiMeshInstance3D
## Scatters anime grass clumps over any terrain mesh (Claude, Oct 11, 2026), drawn in one go as a MultiMesh.
## Point `terrain` at the ground's MeshInstance3D, set the height / steepness limits, press Rebuild
## (Inspector button) and save the scene: the result is stored, nothing is rebuilt while the game runs
## unless build_on_ready is ticked. Material: a toon_grass.gdshader material (e.g. grass_jungle.tres).
## With copy_ground_colours on, the grass copies the terrain material's colours and painted patches.

@export var terrain: MeshInstance3D                 ## the ground to grow on
@export var density := 3.0                          ## clumps per square metre
@export var max_count := 6000                       ## hard cap on clumps (each is one instance)
@export var min_height := 0.0                       ## world heights the grass may grow between
@export var max_height := 1000.0
@export_range(0.0, 1.0) var max_slope := 0.3        ## 0 flat .. 1 vertical (same measure as toon_terrain)
@export var area := Rect2(-100000, -100000, 200000, 200000)  ## world XZ rectangle to fill
@export var seed := 7
@export var copy_ground_colours := true             ## copy colours and patches from the terrain's material
@export var build_on_ready := false
@export_group("Blades")
@export var blades_per_clump := 5
@export var blade_height := 0.55
@export var blade_width := 0.075
@export var blade_segments := 3
@export var clump_radius := 0.14
@export var scale_jitter := 0.3
@export_tool_button("Rebuild") var rebuild_button: Callable = rebuild

## Optional: return true for world points where no grass should grow (paths, rivers...).
var exclude: Callable = Callable()


func _ready() -> void:
	if build_on_ready and not Engine.is_editor_hint():
		rebuild()


func rebuild() -> void:
	if terrain == null or terrain.mesh == null:
		push_warning("AnimaGrassField: set `terrain` first")
		return
	var mesh := AnimaGrassBlade.clump(blades_per_clump, clump_radius, blade_height, blade_width, blade_segments)
	var ground_xform := terrain.global_transform if terrain.is_inside_tree() else terrain.transform
	var own_xform := global_transform if is_inside_tree() else transform
	multimesh = scatter(terrain.mesh, ground_xform, own_xform, mesh, density, max_count,
			min_height, max_height, max_slope, area, seed, scale_jitter, exclude)
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	if copy_ground_colours and material_override is ShaderMaterial and terrain.material_override is ShaderMaterial:
		match_terrain(material_override as ShaderMaterial, terrain.material_override as ShaderMaterial)


## The scatter itself, usable from any script. Picks random points on the mesh's triangles (bigger
## triangles get more), keeps those inside the height, steepness and area limits, and gives each clump a
## random turn and size. Instances are stored relative to `field_xform` (the MultiMeshInstance3D's transform).
static func scatter(ground: Mesh, ground_xform: Transform3D, field_xform: Transform3D, clump: Mesh,
		dens: float, cap: int, min_h: float, max_h: float, slope_max: float, rect: Rect2, rng_seed: int,
		jitter: float, skip: Callable = Callable()) -> MultiMesh:
	var tris: Array[PackedVector3Array] = []
	var cumulative := PackedFloat32Array()
	var total := 0.0
	for s in ground.get_surface_count():
		var arrays := ground.surface_get_arrays(s)
		var verts: PackedVector3Array = arrays[Mesh.ARRAY_VERTEX]
		var idx: PackedInt32Array = arrays[Mesh.ARRAY_INDEX] if arrays[Mesh.ARRAY_INDEX] != null else PackedInt32Array()
		var count := idx.size() if idx.size() > 0 else verts.size()
		for i in range(0, count, 3):
			var a := ground_xform * verts[idx[i] if idx.size() > 0 else i]
			var b := ground_xform * verts[idx[i + 1] if idx.size() > 0 else i + 1]
			var c := ground_xform * verts[idx[i + 2] if idx.size() > 0 else i + 2]
			var cr := (b - a).cross(c - a)
			var area2 := cr.length()
			if area2 < 0.000001:
				continue
			var slope := 1.0 - absf(cr.y) / area2
			var mid := (a + b + c) / 3.0
			if slope > slope_max or mid.y < min_h - 0.5 or mid.y > max_h + 0.5:
				continue
			if not rect.has_point(Vector2(mid.x, mid.z)):
				continue
			total += area2 * 0.5
			cumulative.append(total)
			tris.append(PackedVector3Array([a, b, c]))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = clump
	if tris.is_empty():
		return mm
	var rng := RandomNumberGenerator.new()
	rng.seed = rng_seed
	var wanted := mini(cap, int(total * dens))
	var to_local := field_xform.affine_inverse()
	var xforms: Array[Transform3D] = []
	var tries := 0
	while xforms.size() < wanted and tries < wanted * 3:
		tries += 1
		var pick := rng.randf() * total
		var ti := cumulative.bsearch(pick)
		ti = mini(ti, tris.size() - 1)
		var t := tris[ti]
		var r1 := sqrt(rng.randf())
		var r2 := rng.randf()
		var p := t[0] * (1.0 - r1) + t[1] * (r1 * (1.0 - r2)) + t[2] * (r1 * r2)
		if p.y < min_h or p.y > max_h or not rect.has_point(Vector2(p.x, p.z)):
			continue
		if skip.is_valid() and skip.call(p):
			continue
		var sc := 1.0 + rng.randf_range(-jitter, jitter)
		var basis := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.15), sc))
		xforms.append(to_local * Transform3D(basis, p))
	mm.instance_count = xforms.size()
	for i in xforms.size():
		mm.set_instance_transform(i, xforms[i])
	return mm


## Copy the terrain material's grass colours and patch settings into a grass material, so every clump's
## root matches the painted ground under it.
static func match_terrain(grass_mat: ShaderMaterial, terrain_mat: ShaderMaterial) -> void:
	var pairs := {
		"grass_color": "ground_color", "grass_dark_color": "ground_dark_color",
		"grass_light_color": "ground_light_color", "patch_scale": "patch_scale",
		"patch_dark": "patch_dark", "patch_light": "patch_light", "moss_a_amount": "moss_a_amount",
		"moss_b_amount": "moss_b_amount", "moss_scale": "moss_scale",
	}
	for from: String in pairs:
		var v: Variant = terrain_mat.get_shader_parameter(from)
		if v != null:
			grass_mat.set_shader_parameter(pairs[from], v)
