class_name AnimaWorldBackdrop
extends Node3D
## The distant world around a walkable region (Claude, Oct 11, 2026): the root of backdrop_<region>.tscn.
## Drop the scene into a region's world scene at the world origin (no offset, no rotation). It
##   1. makes sure the active camera can see past the region (raises its far plane to `camera_far_m`; the
##      backdrop itself fits inside any far plane, but the region's own ground needs about 6 km),
##   2. keeps the backdrop's material in step with the scene every frame: sun direction, colour and strength,
##      ambient light, the Environment's depth fog and the alien sky's horizon colours (day and night),
##   3. optionally puts invisible walls along the region's terrain edge so nobody walks off the map.
## Everything runs in _process and costs a handful of property reads per frame.
## regions (Oct 11): loop variables typed (same behaviour), so --debug runs print no untyped-declaration warnings.

@export var camera_far_m := 9000.0          ## raise the current camera's far plane to at least this (0 = never touch cameras)
@export var sync_with_scene := true         ## copy sun, ambient, fog and sky colours into the material each frame
@export var sun: DirectionalLight3D         ## optional; empty = the first visible DirectionalLight3D in the scene
@export var edge_walls := true              ## invisible walls along the terrain edge (collision layer 1, "world")
@export var terrain_rect := Rect2(-2048.0, -2048.0, 4095.0, 4095.0)   ## the region's terrain square (world x, z)
@export var wall_bottom := -800.0
@export var wall_top := 3000.0

var _mats: Array[ShaderMaterial] = []
var _look_for_sun := 0.0
var _sky_read := false


func _ready() -> void:
	for c: Node in find_children("*", "GeometryInstance3D", true, false):
		var m: Material = (c as GeometryInstance3D).material_override
		if m is ShaderMaterial and not _mats.has(m):
			_mats.append(m)
	if edge_walls:
		_make_walls()


func _process(delta: float) -> void:
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam and camera_far_m > 0.0 and cam.far < camera_far_m:
		cam.far = camera_far_m
	if sync_with_scene:
		_sync(cam, delta)


func _sync(cam: Camera3D, delta: float) -> void:
	var env: Environment = null
	if cam and cam.environment:
		env = cam.environment
	elif get_world_3d():
		env = get_world_3d().environment
	if sun == null or not is_instance_valid(sun):
		_look_for_sun -= delta
		if _look_for_sun <= 0.0:
			_look_for_sun = 2.0
			sun = _find_sun(get_tree().root)
	var p := {}
	if sun:
		p["sun_direction"] = sun.global_transform.basis.z.normalized()
		p["sun_color"] = sun.light_color
		p["sun_energy"] = sun.light_energy if sun.is_visible_in_tree() else 0.0
	if env:
		if env.ambient_light_source == Environment.AMBIENT_SOURCE_COLOR:
			p["ambient_color"] = env.ambient_light_color
		p["ambient_energy"] = env.ambient_light_energy
		p["fog_on"] = env.fog_enabled
		p["fog_mode"] = int(env.fog_mode)
		p["fog_color"] = env.fog_light_color * env.fog_light_energy
		p["fog_density"] = env.fog_density
		p["fog_begin"] = env.fog_depth_begin
		p["fog_end"] = env.fog_depth_end
		p["fog_curve"] = env.fog_depth_curve
		if not _sky_read and env.sky and env.sky.sky_material is ShaderMaterial:
			_sky_read = true
			var sm := env.sky.sky_material as ShaderMaterial
			for k: String in ["day_zenith", "day_mid", "day_horizon", "day_below", "night_zenith", "night_mid",
					"night_horizon", "night_below", "horizon_reach", "zenith_curve"]:
				var v: Variant = sm.get_shader_parameter(k)
				if v != null:
					for m: ShaderMaterial in _mats:
						m.set_shader_parameter(k, v)
	for m: ShaderMaterial in _mats:
		for k: String in p:
			m.set_shader_parameter(k, p[k])


func _find_sun(n: Node) -> DirectionalLight3D:
	if n is DirectionalLight3D and (n as DirectionalLight3D).is_visible_in_tree() \
			and (n as DirectionalLight3D).sky_mode != DirectionalLight3D.SKY_MODE_SKY_ONLY:
		return n
	for c: Node in n.get_children():
		var r := _find_sun(c)
		if r:
			return r
	return null


func _make_walls() -> void:
	var body := StaticBody3D.new()
	body.name = "EdgeWalls"
	body.collision_layer = 1
	body.collision_mask = 0
	add_child(body)
	var x0 := terrain_rect.position.x
	var z0 := terrain_rect.position.y
	var x1 := terrain_rect.end.x
	var z1 := terrain_rect.end.y
	var h := wall_top - wall_bottom
	var yc := (wall_top + wall_bottom) * 0.5
	var t := 4.0
	var walls := [
		[Vector3(x0 - t * 0.5, yc, (z0 + z1) * 0.5), Vector3(t, h, z1 - z0 + 2.0 * t)],
		[Vector3(x1 + t * 0.5, yc, (z0 + z1) * 0.5), Vector3(t, h, z1 - z0 + 2.0 * t)],
		[Vector3((x0 + x1) * 0.5, yc, z0 - t * 0.5), Vector3(x1 - x0 + 2.0 * t, h, t)],
		[Vector3((x0 + x1) * 0.5, yc, z1 + t * 0.5), Vector3(x1 - x0 + 2.0 * t, h, t)],
	]
	for w: Array in walls:
		var cs := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = w[1]
		cs.shape = box
		cs.position = w[0]
		body.add_child(cs)
