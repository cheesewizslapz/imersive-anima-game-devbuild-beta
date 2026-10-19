@tool
class_name AnimaGlobe
extends Node3D
## Rotating globe of the alien Earth (Claude, Oct 11, 2026).
##
## Two looks from one scene:
## - holo = false: the big planet view. Painted map on a sphere, lit by its own sun in flat toon bands (day, dusk,
##   night), cel relief from the normal map, a soft atmosphere halo, glowing place markers.
## - holo = true: the holotable globe. See-through hologram (glowing coastlines, grid, scanlines, edge glow, the far
##   side faintly visible), markers glow through it.
## Markers come from places.json (38 settlements, 15 natural wonders and the hub). Places that are travel
## destinations (see travel_points.gd) get a pulsing ring. Labels are optional.
## Everything below the root is built by this script when the scene starts (and in the editor), so changing an
## export rebuilds it. Uses the anima_time shader global (feed it with look/anima_toon/shader_globals_driver.gd).
##
## Orientation: the globe's local +Y is the north pole, longitude 0 faces local +Z, east is +X (seen from +Z the
## map is not mirrored). `focus_on(place_id)` turns a place toward +Z.

const PLACES_PATH := "res://planet_view/textures/places.json"
const COLOUR_TEX := "res://planet_view/textures/planet_colour_4096x2048.png"
const NORMAL_TEX := "res://planet_view/textures/planet_normal_2048x1024.png"
const HOLO_TEX := "res://planet_view/textures/planet_holo_2048x1024.png"
const SURFACE_SHADER := "res://planet_view/shaders/planet_surface.gdshader"
const ATMO_SHADER := "res://planet_view/shaders/planet_atmosphere.gdshader"
const HOLO_SHADER := "res://planet_view/shaders/planet_holo.gdshader"
const MARKER_SHADER := "res://planet_view/shaders/planet_marker.gdshader"
const TravelPoints := preload("res://planet_view/travel_points.gd")

const KIND_COLOURS := {
	"hub": Color(0.71, 0.36, 1.0),            # violet (the multiverse crack colour)
	"settlement": Color(0.25, 0.94, 0.85),    # teal
	"natural_wonder": Color(1.0, 0.72, 0.30), # amber
}

@export var holo := false:
	set(v):
		holo = v
		_queue_rebuild()
@export_range(0.05, 1000.0, 0.01, "or_greater") var radius := 1.0:
	set(v):
		radius = v
		_queue_rebuild()
@export var spin_degrees_per_second := 4.0
@export var spinning := true
@export_range(0.0, 45.0) var axial_tilt_degrees := 23.4:
	set(v):
		axial_tilt_degrees = v
		_queue_rebuild()
@export var show_markers := true:
	set(v):
		show_markers = v
		_queue_rebuild()
@export var show_labels := false:
	set(v):
		show_labels = v
		_queue_rebuild()
@export var marker_size := 1.0:
	set(v):
		marker_size = v
		_queue_rebuild()
## Planet view only: direction toward the sun in world space (the hologram ignores light).
@export var sun_direction := Vector3(0.90, 0.35, 0.30):
	set(v):
		sun_direction = v
		_apply_sun()
## Planet view only: take the sun direction from the first DirectionalLight3D in the scene instead.
@export var use_scene_sun := false
@export var atmosphere := true:
	set(v):
		atmosphere = v
		_queue_rebuild()
@export_range(8, 256) var sphere_segments := 128:
	set(v):
		sphere_segments = v
		_queue_rebuild()
## Place to turn toward +Z when the scene starts ("" = keep the spin angle).
@export var start_focus := "":
	set(v):
		start_focus = v
		_queue_rebuild()

var _tilt: Node3D
var _spin: Node3D
var _surface: MeshInstance3D
var _atmo: MeshInstance3D
var _labels: Array[Label3D] = []
var _markers: Array[MeshInstance3D] = []
var _rebuild_queued := false
var places: Array = []


func _ready() -> void:
	_build()


func _queue_rebuild() -> void:
	if not is_inside_tree() or _rebuild_queued:
		return
	_rebuild_queued = true
	_build.call_deferred()


func _process(delta: float) -> void:
	if _spin == null:
		return
	if spinning and not Engine.is_editor_hint():
		_spin.rotate_y(deg_to_rad(spin_degrees_per_second) * delta)
	if use_scene_sun and not holo:
		var sun := _find_sun(get_tree().root if is_inside_tree() else null)
		if sun:
			sun_direction = sun.global_transform.basis.z
	if show_labels and not _labels.is_empty():
		var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
		if cam:
			var c := global_transform.origin
			for l in _labels:
				var out := (l.global_transform.origin - c).normalized()
				var to_cam := (cam.global_transform.origin - l.global_transform.origin).normalized()
				l.visible = out.dot(to_cam) > 0.15


## Turn the globe so a place (places.json id, e.g. "hub" or "sefarrun") faces local +Z.
func focus_on(place_id: String) -> void:
	for p: Dictionary in places:   # travel (Oct 11): typed, so --debug runs print no warning
		if p["id"] == place_id and _spin:
			_spin.rotation.y = -deg_to_rad(float(p["lon"]))
			return


## Unit direction of a latitude/longitude in the globe's spinning frame (same convention as the shaders).
static func lat_lon_to_dir(lat_deg: float, lon_deg: float) -> Vector3:
	var la := deg_to_rad(lat_deg)
	var lo := deg_to_rad(lon_deg)
	return Vector3(cos(la) * sin(lo), sin(la), cos(la) * cos(lo))


func _find_sun(n: Node) -> DirectionalLight3D:
	if n == null:
		return null
	if n is DirectionalLight3D:
		return n
	for c in n.get_children():
		var r := _find_sun(c)
		if r:
			return r
	return null


func _apply_sun() -> void:
	if _surface and _surface.material_override is ShaderMaterial:
		(_surface.material_override as ShaderMaterial).set_shader_parameter("sun_direction", sun_direction)
	if _atmo and _atmo.material_override is ShaderMaterial:
		(_atmo.material_override as ShaderMaterial).set_shader_parameter("sun_direction", sun_direction)


func _build() -> void:
	_rebuild_queued = false
	var keep_angle := _spin.rotation.y if _spin else 0.0
	for c in get_children():
		if c.has_meta("anima_globe_built"):
			remove_child(c)
			c.queue_free()
	_labels.clear()
	_markers.clear()
	_tilt = Node3D.new()
	_tilt.name = "Tilt"
	_tilt.set_meta("anima_globe_built", true)
	_tilt.rotation_degrees.z = -axial_tilt_degrees
	add_child(_tilt)
	_spin = Node3D.new()
	_spin.name = "Spin"
	_tilt.add_child(_spin)
	_spin.rotation.y = keep_angle

	var sphere := SphereMesh.new()
	sphere.radius = radius
	sphere.height = radius * 2.0
	sphere.radial_segments = sphere_segments
	@warning_ignore("integer_division")   # travel (Oct 11): same value, no --debug warning
	sphere.rings = sphere_segments / 2
	_surface = MeshInstance3D.new()
	_surface.name = "Surface"
	_surface.mesh = sphere
	_surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	if holo:
		m.shader = load(HOLO_SHADER)
		m.set_shader_parameter("holo_map", load(HOLO_TEX))
	else:
		m.shader = load(SURFACE_SHADER)
		m.set_shader_parameter("colour_map", load(COLOUR_TEX))
		m.set_shader_parameter("normal_map", load(NORMAL_TEX))
	_surface.material_override = m
	_spin.add_child(_surface)

	_atmo = null
	if atmosphere and not holo:
		var shell := 1.06
		var s2 := SphereMesh.new()
		s2.radius = radius * shell
		s2.height = radius * shell * 2.0
		s2.radial_segments = 96
		s2.rings = 48
		_atmo = MeshInstance3D.new()
		_atmo.name = "Atmosphere"
		_atmo.mesh = s2
		_atmo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var am := ShaderMaterial.new()
		am.shader = load(ATMO_SHADER)
		am.set_shader_parameter("planet_radius", radius)
		am.set_shader_parameter("shell_ratio", shell)
		_atmo.material_override = am
		_tilt.add_child(_atmo)
	_apply_sun()

	places = _load_places()
	if show_markers:
		_build_markers()
	if start_focus != "":
		focus_on(start_focus)


func _load_places() -> Array:
	if not FileAccess.file_exists(PLACES_PATH):
		push_warning("AnimaGlobe: places.json missing at " + PLACES_PATH)
		return []
	var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLACES_PATH))   # travel (Oct 11): typed
	return js["places"] if js is Dictionary and js.has("places") else []


func _build_markers() -> void:
	var holder := Node3D.new()
	holder.name = "Markers"
	_spin.add_child(holder)
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	var mat := ShaderMaterial.new()
	mat.shader = load(MARKER_SHADER)
	var destinations := {}
	for id in TravelPoints.region_ids():
		destinations[TravelPoints.get_region(id).get("place_id", "")] = true
	var i := 0
	for p: Dictionary in places:   # travel (Oct 11): typed, so --debug runs print no warning
		var kind: String = p.get("kind", "settlement")
		var dir := lat_lon_to_dir(float(p["lat"]), float(p["lon"]))
		var is_hub := kind == "hub"
		var is_dest := destinations.has(p["id"])
		var size := radius * marker_size * (0.10 if is_hub else (0.08 if is_dest else 0.05))
		var mk := MeshInstance3D.new()
		mk.name = "Place_" + String(p["id"])
		mk.mesh = quad
		mk.material_override = mat
		mk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# local +Z points out of the surface (the shader uses it to fade markers on the far side)
		var pos := dir * radius * 1.004
		var up := Vector3.UP if absf(dir.y) < 0.99 else Vector3.RIGHT
		mk.transform = Transform3D(Basis.looking_at(-dir, up), pos).scaled_local(Vector3.ONE * size)
		var col: Color = KIND_COLOURS.get(kind, KIND_COLOURS["settlement"])
		mk.set_instance_shader_parameter("color", col)
		mk.set_instance_shader_parameter("energy", 4.5 if is_hub else (3.6 if is_dest else 2.6))
		mk.set_instance_shader_parameter("ring", 1.0 if (is_hub or is_dest) else 0.0)
		mk.set_instance_shader_parameter("billboard", 1.0)
		mk.set_instance_shader_parameter("phase", float(i) * 1.7)
		mk.set_instance_shader_parameter("hide_far_side", 0.75 if holo else 1.0)
		mk.set_meta("place_id", p["id"])
		holder.add_child(mk)
		_markers.append(mk)
		if show_labels:
			var l := Label3D.new()
			l.name = "Label_" + String(p["id"])
			l.text = String(p.get("alien_name", p["id"]))
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.fixed_size = false
			l.pixel_size = radius * 0.0011 * (1.3 if (is_hub or is_dest) else 1.0)
			l.font_size = 40
			l.outline_size = 10
			l.modulate = col.lightened(0.35)
			l.outline_modulate = Color(0.02, 0.03, 0.10, 0.85)
			l.position = dir * radius * 1.05 + Vector3.UP * radius * 0.035
			l.render_priority = 2
			holder.add_child(l)
			_labels.append(l)
		i += 1
