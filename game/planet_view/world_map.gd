@tool
class_name AnimaWorldMap
extends Node3D
## Holographic map table of the alien Earth (Claude, Oct 11, 2026), for the holotable's map mode.
##
## The painted planet map lies flat (north = -Z, east = +X), raised into relief by a vertex shader (land stands
## above a flat sea), with glowing coastlines, a 15-degree grid and a slow scan sweep (holo_map.gdshader). Place
## markers stand on it as glowing pins (a thin beam and a pulsing head); the hub and the travel destinations get a
## ring on the map surface. Labels are optional. Built by this script at start (and in the editor).
## The origin is the centre of the map's sea-level plane; the map spans width x width/2 metres.
## Uses the anima_time shader global.

const PLACES_PATH := "res://planet_view/textures/places.json"
const COLOUR_TEX := "res://planet_view/textures/planet_colour_4096x2048.png"
const DATA_TEX := "res://planet_view/textures/map_data_2048x1024.png"
const MAP_SHADER := "res://planet_view/shaders/holo_map.gdshader"
const MARKER_SHADER := "res://planet_view/shaders/planet_marker.gdshader"
const TravelPoints := preload("res://planet_view/travel_points.gd")

const KIND_COLOURS := {
	"hub": Color(0.71, 0.36, 1.0),
	"settlement": Color(0.25, 0.94, 0.85),
	"natural_wonder": Color(1.0, 0.72, 0.30),
}

@export_range(0.2, 50.0, 0.01, "or_greater") var width := 2.0:
	set(v):
		width = v
		_queue_rebuild()
## Height of the highest mountains above the sea plane, as a share of the map width.
@export_range(0.0, 0.1, 0.001) var relief := 0.025:
	set(v):
		relief = v
		_queue_rebuild()
@export_range(64, 1024) var mesh_detail := 384:
	set(v):
		mesh_detail = v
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
## 0 = pure hologram tint, 1 = the full painted colours.
@export_range(0.0, 1.0) var colour_mix := 0.72:
	set(v):
		colour_mix = v
		_queue_rebuild()

var _map: MeshInstance3D
var _relief_img: Image
var _rebuild_queued := false
var places: Array = []


func _ready() -> void:
	_build()


func _queue_rebuild() -> void:
	if not is_inside_tree() or _rebuild_queued:
		return
	_rebuild_queued = true
	_build.call_deferred()


## Map-local position (on the relief surface) of a latitude / longitude.
func lat_lon_to_local(lat_deg: float, lon_deg: float) -> Vector3:
	var u := (lon_deg + 180.0) / 360.0
	var v := (90.0 - lat_deg) / 180.0
	return Vector3((u - 0.5) * width, _surface_y(u, v), (v - 0.5) * width * 0.5)


func _surface_y(u: float, v: float) -> float:
	if _relief_img == null:
		return 0.0
	var px := Vector2i(clampi(int(u * _relief_img.get_width()), 0, _relief_img.get_width() - 1),
		clampi(int(v * _relief_img.get_height()), 0, _relief_img.get_height() - 1))
	var c := _relief_img.get_pixelv(px)
	if c.b > 0.5:
		return 0.0
	return 0.004 * width * 0.5 + c.r * relief * width


func _build() -> void:
	_rebuild_queued = false
	for c in get_children():
		if c.has_meta("anima_map_built"):
			remove_child(c)
			c.queue_free()
	var data_tex: Texture2D = load(DATA_TEX)
	_relief_img = data_tex.get_image() if data_tex else null
	if _relief_img and _relief_img.is_compressed():
		_relief_img.decompress()
	var plane := PlaneMesh.new()
	plane.size = Vector2(width, width * 0.5)
	plane.subdivide_width = mesh_detail
	plane.subdivide_depth = mesh_detail / 2
	_map = MeshInstance3D.new()
	_map.name = "MapSurface"
	_map.set_meta("anima_map_built", true)
	_map.mesh = plane
	_map.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var m := ShaderMaterial.new()
	m.shader = load(MAP_SHADER)
	m.set_shader_parameter("colour_map", load(COLOUR_TEX))
	m.set_shader_parameter("data_map", data_tex)
	m.set_shader_parameter("relief_height", relief * width)
	m.set_shader_parameter("land_lift", 0.004 * width * 0.5)
	m.set_shader_parameter("colour_mix", colour_mix)
	_map.material_override = m
	_map.custom_aabb = AABB(Vector3(-width * 0.5, -0.01, -width * 0.25), Vector3(width, relief * width + 0.05, width * 0.5))
	add_child(_map)
	places = _load_places()
	if show_markers:
		_build_markers()


func _load_places() -> Array:
	if not FileAccess.file_exists(PLACES_PATH):
		push_warning("AnimaWorldMap: places.json missing at " + PLACES_PATH)
		return []
	var js = JSON.parse_string(FileAccess.get_file_as_string(PLACES_PATH))
	return js["places"] if js is Dictionary and js.has("places") else []


func _build_markers() -> void:
	var holder := Node3D.new()
	holder.name = "Markers"
	holder.set_meta("anima_map_built", true)
	add_child(holder)
	var quad := QuadMesh.new()
	quad.size = Vector2(1, 1)
	var mmat := ShaderMaterial.new()
	mmat.shader = load(MARKER_SHADER)
	var beam_mesh := CylinderMesh.new()
	beam_mesh.top_radius = 0.5
	beam_mesh.bottom_radius = 0.5
	beam_mesh.height = 1.0
	beam_mesh.radial_segments = 6
	beam_mesh.rings = 1
	beam_mesh.cap_top = false
	beam_mesh.cap_bottom = false
	var destinations := {}
	for id in TravelPoints.region_ids():
		destinations[TravelPoints.get_region(id).get("place_id", "")] = true
	var i := 0
	for p in places:
		var kind: String = p.get("kind", "settlement")
		var is_hub := kind == "hub"
		var is_dest := destinations.has(p["id"])
		var col: Color = KIND_COLOURS.get(kind, KIND_COLOURS["settlement"])
		var base := lat_lon_to_local(float(p["lat"]), float(p["lon"]))
		var pin_h := width * marker_size * (0.07 if is_hub else (0.055 if is_dest else 0.03))
		var head := width * marker_size * (0.03 if is_hub else (0.024 if is_dest else 0.014))
		# beam
		var beam := MeshInstance3D.new()
		beam.name = "Beam_" + String(p["id"])
		beam.mesh = beam_mesh
		var bmat := StandardMaterial3D.new()
		bmat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		bmat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		bmat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		bmat.albedo_color = Color(col.r, col.g, col.b, 0.55)
		bmat.no_depth_test = false
		beam.material_override = bmat
		beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		var bw := width * 0.0012 * marker_size * (1.6 if is_hub else 1.0)
		beam.transform = Transform3D(Basis.from_scale(Vector3(bw, pin_h, bw)), base + Vector3.UP * pin_h * 0.5)
		holder.add_child(beam)
		# head (billboard glow)
		var mk := MeshInstance3D.new()
		mk.name = "Place_" + String(p["id"])
		mk.mesh = quad
		mk.material_override = mmat
		mk.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		mk.transform = Transform3D(Basis.from_scale(Vector3.ONE * head), base + Vector3.UP * pin_h)
		mk.set_instance_shader_parameter("color", col)
		mk.set_instance_shader_parameter("energy", 4.5 if is_hub else (3.6 if is_dest else 2.6))
		mk.set_instance_shader_parameter("ring", 0.0)
		mk.set_instance_shader_parameter("billboard", 1.0)
		mk.set_instance_shader_parameter("phase", float(i) * 1.7)
		mk.set_instance_shader_parameter("hide_far_side", 0.0)
		mk.set_meta("place_id", p["id"])
		holder.add_child(mk)
		# ring lying on the map for the hub and travel destinations
		if is_hub or is_dest:
			var ring := MeshInstance3D.new()
			ring.name = "Ring_" + String(p["id"])
			ring.mesh = quad
			ring.material_override = mmat
			ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			var rs := width * marker_size * (0.05 if is_hub else 0.04)
			# QuadMesh faces +Z: turn it to lie flat (facing up)
			ring.transform = Transform3D(Basis(Vector3.RIGHT, -PI * 0.5).scaled(Vector3.ONE * rs), base + Vector3.UP * 0.002 * width)
			ring.set_instance_shader_parameter("color", col)
			ring.set_instance_shader_parameter("energy", 3.0)
			ring.set_instance_shader_parameter("ring", 1.0)
			ring.set_instance_shader_parameter("billboard", 0.0)
			ring.set_instance_shader_parameter("phase", float(i) * 1.7)
			ring.set_instance_shader_parameter("hide_far_side", 0.0)
			holder.add_child(ring)
		if show_labels:
			var l := Label3D.new()
			l.name = "Label_" + String(p["id"])
			l.text = String(p.get("alien_name", p["id"]))
			l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
			l.no_depth_test = true
			l.pixel_size = width * 0.00055 * (1.3 if (is_hub or is_dest) else 1.0)
			l.font_size = 40
			l.outline_size = 10
			l.modulate = col.lightened(0.35)
			l.outline_modulate = Color(0.02, 0.03, 0.10, 0.85)
			l.position = base + Vector3.UP * (pin_h + head * 1.2)
			l.render_priority = 2
			holder.add_child(l)
		i += 1
