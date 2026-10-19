class_name GrassPatch
extends MultiMeshInstance3D
## Anime grass (sky_water's toon_grass blades) scattered on the Terrain3D ground at runtime (assembly,
## Oct 11, 2026). A disc around `centre` whose density rises from `density_inner` (middle) to
## `density_outer` (from `full_radius` on), skipping the path, trails, gazebo and building.
## MultiMesh data only exists with a real renderer, so this builds when the game starts (about 10 ms).

@export var terrain: Node3D                            ## the Terrain3D node
@export var centre: Vector2 = Vector2(0.0, 26.0)       ## world x, z
@export var radius: float = 36.0
@export var full_radius: float = 22.0
@export var density_inner: float = 0.12                ## clumps per square metre in the middle
@export var density_outer: float = 2.4
@export var max_count: int = 9000
@export var scatter_seed: int = 5
## Things to keep clear: circles (x, z, r) and polylines (pairs of points with a half width in `keep_paths_width`).
@export var keep_circles: PackedVector3Array = PackedVector3Array()
@export var keep_paths: PackedVector2Array = PackedVector2Array()
@export var keep_paths_width: PackedFloat32Array = PackedFloat32Array()
@export var keep_boxes: PackedVector4Array = PackedVector4Array()   ## x0, z0, x1, z1
@export var blade_height: float = 0.55
## Where the density starts rising toward density_outer (metres from centre; below 0 = 55 % of full_radius).
@export var ramp_start: float = -1.0   # polish (Oct 11): grass only at the stone's mossy edge

static var density_scale: float = 1.0


func _ready() -> void:
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build.call_deferred()


func _build() -> void:
	if terrain == null or terrain.get("data") == null:
		return
	var data: Object = terrain.get("data")
	var clump := AnimaGrassBlade.clump(5, 0.14, blade_height, 0.075, 3)
	var rng := RandomNumberGenerator.new()
	rng.seed = scatter_seed
	var area := PI * radius * radius
	var wanted := mini(max_count, int(area * density_outer * 0.75 * density_scale))
	var xf: Array[Transform3D] = []
	var tries := 0
	while xf.size() < wanted and tries < wanted * 4:
		tries += 1
		var r := sqrt(rng.randf()) * radius
		var a := rng.randf() * TAU
		var p := centre + Vector2(cos(a), sin(a)) * r
		var dens := lerpf(density_inner, density_outer, smoothstep(ramp_start if ramp_start >= 0.0 else full_radius * 0.55, full_radius, r))   # polish (Oct 11): ramp_start
		if rng.randf() * density_outer > dens:
			continue
		if _kept_clear(p):
			continue
		var h: float = data.call("get_height", Vector3(p.x, 0.0, p.y))
		if is_nan(h):
			continue
		var sc := rng.randf_range(0.75, 1.3)
		var bas := Basis(Vector3.UP, rng.randf() * TAU).scaled(Vector3(sc, sc * rng.randf_range(0.85, 1.2), sc))
		xf.append(Transform3D(bas, Vector3(p.x, h - 0.02, p.y) - global_position))
	var mm := MultiMesh.new()
	mm.transform_format = MultiMesh.TRANSFORM_3D
	mm.mesh = clump
	mm.instance_count = xf.size()
	for i in xf.size():
		mm.set_instance_transform(i, xf[i])
	multimesh = mm


func _kept_clear(p: Vector2) -> bool:
	for c: Vector3 in keep_circles:
		if p.distance_to(Vector2(c.x, c.y)) < c.z:
			return true
	for b: Vector4 in keep_boxes:
		if p.x >= b.x and p.x <= b.z and p.y >= b.y and p.y <= b.w:
			return true
	var i := 0
	while i + 1 < keep_paths.size():
		var k := i >> 1
		var w := keep_paths_width[k] if k < keep_paths_width.size() else 1.0
		if _seg_dist(p, keep_paths[i], keep_paths[i + 1]) < w:
			return true
		i += 2
	return false


static func _seg_dist(p: Vector2, a: Vector2, b: Vector2) -> float:
	var ab := b - a
	var t := 0.0 if ab.length_squared() == 0.0 else clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return p.distance_to(a + ab * t)
