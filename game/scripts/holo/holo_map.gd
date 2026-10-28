class_name HoloMap
extends Node3D
## The holotable's big hologram (holo, Oct 12, 2026): a round relief disc of the region you are in (about 2.6 m
## across), with glowing place markers and labels and you as a pulsing gold dot; one switch morphs it into a
## globe of the whole planet (about 2.4 m across) with every region pinned, and back.
##
##   HoloMap.attach(scene)        finds the holotable, mounts a map on its "holo_anchor" (or over "holotable_map")
##   map.set_globe(true)          morph to the globe (false: back to the disc); map.morph is 0 (disc) .. 1 (globe)
##   map.turn / map.zoom          the disc or globe's turn about its upright axis, and the disc's zoom (1 .. 8)
##   map.zoom_at(z, world_xz)     zoom keeping one spot of the region under the same place on the disc
##   map.markers()                what can be clicked now: [{kind "place"/"region", id, name, node, ...}]
##   map.pick(camera, screen_pos) the marker under a screen point ({} if none)
##
## Everything comes from the region at run time (HoloRegionData): its places file, its Terrain3D and its Water
## meshes. The disc's scale is the region's size, so a bigger region needs no rebuild. Built in slices over the first
## frames.
## Round 2 (Oct 12): relief exaggerated (relief_scale x the map's own scale, 6 by default since the v3.2 merge, 1..12), height bands,
## contours, water from the region's own meshes, a slab side, places by tier with labels that never overlap, a
## player beacon with a direction arrow, the projector mount (holo_anchor = the disc's centre).

signal built
signal morph_finished(globe: bool)

const TYPE_COLOUR := {
	"home": Color(0.71, 0.36, 1.0), "pad": Color(0.25, 0.94, 0.85), "plaza": Color(0.98, 0.72, 0.45),
	"landmark": Color(1.0, 0.58, 0.62), "view": Color(0.62, 0.86, 1.0), "water": Color(0.36, 0.7, 1.0),
	"falls": Color(0.82, 0.97, 1.0), "trail": Color(0.93, 0.82, 0.6), "creature": Color(0.62, 0.95, 0.45),
}
const TYPE_NAME := {
	"home": "Home", "pad": "Travel point", "plaza": "Plaza", "landmark": "Landmark", "view": "Viewpoint",
	"water": "Water", "falls": "Waterfall", "trail": "Trail end", "creature": "Creature home",
}
const GOLD := Color(1.0, 0.83, 0.42)
const TEAL := Color(0.25, 0.94, 0.85)
const VIOLET := Color(0.71, 0.36, 1.0)
const PLANET_FILE := "res://data/map/planet.json"
const SHADER := "res://shaders/holo_map.gdshader"
const BEAM_SHADER := "res://shaders/holo_beam.gdshader"
const SKIRT_SHADER := "res://shaders/holo_skirt.gdshader"
const WATER_BLUE := Color(0.3, 0.62, 1.0)
const MINI_SHADER := "res://shaders/holo_mini.gdshader"
const MINI_OUTLINE_SHADER := "res://shaders/holo_mini_outline.gdshader"
## Round 3: dark, solid marker colours that read against the light disc (the beacon's amber, the marker ink).
const AMBER := Color(0.86, 0.5, 0.02)
const INK := Color(0.02, 0.04, 0.07)
const PALE := Color(0.93, 1.0, 1.0)

@export var disc_radius: float = 1.3
@export var globe_radius: float = 1.2
## Globe centre above the disc plane (its bottom clears the disc by about 5 cm).
@export var globe_lift: float = 1.25
## Disc plane above the old map's own origin on the table (gazebos without a holo_anchor).
@export var lift: float = 0.32
## Disc plane above holo_anchor (the new gazebo puts the anchor where the disc floats, 1.0 m over its projector).
@export var anchor_lift: float = 0.0
## Vertical scale: heights shown at relief_scale x the disc's horizontal scale (at zoom x1; zooming in raises them
## with the square root of the zoom). Shift+wheel in holo mode: relief_scale_min .. relief_scale_max.
@export var relief_scale: float = 6.0
@export var relief_scale_min: float = 1.0
@export var relief_scale_max: float = 12.0
## Ground never rises more than this above the disc plane (tall regions at x8 stay under the globe's spot).
@export var max_relief: float = 1.0
## The slab under the disc (its cut side shows the ground).
@export var skirt_depth: float = 0.09
## Place tiers (the places file's "tier": 0 always, 1 nearer, 2 up close) fade in from these zooms.
@export var tier_zoom: PackedFloat32Array = PackedFloat32Array([0.0, 1.8, 3.4])
@export var max_zoom: float = 8.0
## Tiny place models (round 3): at most this much bigger than true map scale for the modelled places (the garage,
## gazebo, Sparring Grounds) and for the small generic ones; the boost eases off as you zoom in (zoom^-0.35, never
## under mini_boost_min), so close up they stay a little bigger than true size.
@export var mini_boost_real: float = 16.0
@export var mini_boost_generic: float = 60.0
@export var mini_boost_min: float = 1.6
## Minis closer than this on the disc (metres, at zoom x1) are nudged apart, each with a thin leader line back to its
## true spot. Bigger minis keep a gap that grows with their size.
@export var mini_gap: float = 0.06
## How far to the side of the camera the garage's door looks (a three-quarter view, so some of the side shows).
@export var hero_door_side_deg: float = 22.0
@export var morph_seconds: float = 1.6
## Places closer than this on the disc (metres) share one marker.
@export var cluster_gap: float = 0.11
@export var rings: int = 72
@export var segments: int = 144
@export var height_resolution: int = 320
## Rows of heights sampled per frame while building.
@export var rows_per_frame: int = 48

var data: HoloRegionData
var region_id: String = ""
var morph: float = 0.0:
	set(v):
		morph = clampf(v, 0.0, 1.0)
		_apply_morph()
var turn: float = 0.0:
	set(v):
		turn = v
		if _turn:
			_turn.rotation.y = v
var zoom: float = 1.0
## World (x, z) at the disc's centre.
var focus: Vector2 = Vector2.ZERO
var showing_globe: bool = false
var is_built: bool = false
var surface: MeshInstance3D
var table: Node3D
## The old small map and globe of the table (hidden while this one shows).
var old_parts: Array[Node3D] = []

## Light-cone length below the disc (to the projector or the table).
var beam_height: float = 0.32

var _turn: Node3D
var _mat: ShaderMaterial
var _skirt: MeshInstance3D
var _skirt_mat: ShaderMaterial
var _arrow: Node3D
var _edge: Node3D
var _beam: MeshInstance3D
var _ring: MeshInstance3D
var _place_root: Node3D
var _pin_root: Node3D
var _label_root: Node3D
## The default look at the map, in the disc's own frame (x, z): minis that crowd each other are nudged to the sides of it, not behind each other.
var _view_xz: Vector2 = Vector2.ZERO
var _sel_ring: Node3D
var _player_dot: Node3D
var _player: Node3D
var _terrain: Object
var _row: int = 0
var _pic_task: int = -1
var _pic: Image
var _morph_tw: Tween
var _places: Array = []        ## [{p: Dictionary, node: Node3D, label: Label3D, members: int, shown: bool}]
var _pins: Array = []          ## [{id, name, puv: Vector2, node: Node3D, label: Label3D}]
var _mats: Dictionary = {}
var _clock: float = 0.0
var _highlight: Node3D
var _order: Array = []          ## place entries, most important first (for label room)
var _declutter_t: float = 0.0


## Mounts a holo map on the scene's holotable: on a node named "holo_anchor" under the table if there is one (the
## new gazebo), else just above the old "holotable_map". Returns the map (null if the scene has no holotable).
static func attach(scene: Node, region: String = "") -> HoloMap:
	var maps := scene.find_children("holotable_map", "Node3D", true, false)
	var anchors := scene.find_children("holo_anchor", "Node3D", true, false)
	if maps.is_empty() and anchors.is_empty():
		return null
	var tbl: Node3D = (maps[0] as Node3D).get_parent() as Node3D if not maps.is_empty() else (anchors[0] as Node3D).get_parent() as Node3D
	for c: Node in tbl.get_children():
		if c is HoloMap:
			return c as HoloMap
	var m := HoloMap.new()
	m.name = "HoloMap"
	m.table = tbl
	m.region_id = region
	if not maps.is_empty():
		m.old_parts.append(maps[0] as Node3D)
	for g: Node in tbl.find_children("holotable_globe", "Node3D", true, false):
		m.old_parts.append(g as Node3D)
	tbl.add_child(m)
	var anchor: Node3D = anchors[0] as Node3D if not anchors.is_empty() else null
	m.global_transform = Transform3D(Basis.IDENTITY, m.mount_point(anchor))
	m.beam_height = m.lift
	if anchor:
		# the cone reaches down to the projector (the old map node sits in its lens), else 1 m
		var below := 1.0
		if not maps.is_empty() and (maps[0] as Node3D).global_position.y < m.global_position.y - 0.05:
			below = m.global_position.y - (maps[0] as Node3D).global_position.y
		m.beam_height = clampf(below, 0.05, 3.0)
	return m


## Where the disc's centre goes: the anchor + lift, else above the top of the old map's bounds.
func mount_point(anchor: Node3D) -> Vector3:
	if anchor:
		return anchor.global_position + Vector3.UP * anchor_lift
	var top := table.global_position + Vector3.UP * 1.0 if table else Vector3.ZERO
	if not old_parts.is_empty():
		var m := old_parts[0]
		top = m.global_position
		if m is VisualInstance3D:
			var a := (m as VisualInstance3D).get_aabb()
			var c := m.global_transform * a.get_center()
			top = Vector3(c.x, m.global_position.y, c.z)
	return top + Vector3.UP * lift


func _ready() -> void:
	if region_id == "":
		region_id = AnimaTravel.current_region(get_tree())
		if region_id == "":
			region_id = "hub"
	_turn = Node3D.new()
	_turn.name = "Turn"
	add_child(_turn)
	if data == null:
		data = HoloRegionData.from_places_file(region_id, height_resolution)
		data.water_from_scene(_scene_root())
		if data.map_image_path != "" or not data.water_tris.is_empty():
			_pic_task = WorkerThreadPool.add_task(_load_picture, false, "holo map picture and water")
		set_process(true)
	else:
		_build()


## Use a ready-made record (tests, or a region without a Terrain3D). Call before adding to the tree, or after to
## rebuild for a new record.
func use_data(d: HoloRegionData) -> void:
	data = d
	region_id = d.region_id
	if is_inside_tree():
		_build()


## The scene this map is in (its topmost node under the tree's root).
func _scene_root() -> Node:
	var n: Node = self
	while n.get_parent() and n.get_parent() != get_tree().root:
		n = n.get_parent()
	return n


func _find_terrain() -> Object:
	var scene := _scene_root()
	var t := scene.get_node_or_null(^"Terrain/Terrain3D")
	if t == null:
		var found := scene.find_children("*", "Terrain3D", true, false)
		if not found.is_empty():
			t = found[0]
	return t


func _load_picture() -> void:
	data.rasterize_water()
	if data.map_image_path != "":
		var img := Image.load_from_file(data.map_image_path)
		_pic = HoloRegionData.shrink_picture(img, height_resolution * 2)


func _process(delta: float) -> void:
	if not is_built:
		_build_step()
		return
	_clock += delta
	# Oct 14 road walk: the map's labels and markers draw on top of everything (no depth test), so from out in the
	# world they floated over the landscape ("Garage", "Clearing"). Show the table map only when the camera is near it.
	var cam := get_viewport().get_camera_3d()
	var near_table := cam == null or cam.global_position.distance_to(global_position) < 60.0
	if visible != near_table:
		visible = near_table
	if not near_table:
		return
	_update_player_dot()
	_declutter_t -= delta
	if _declutter_t <= 0.0:
		_declutter_t = 0.1
		declutter_labels()
	var pulse := 1.0 + 0.25 * sin(_clock * 4.0)
	for e: Dictionary in _places:
		var n := e["node"] as Node3D
		if n.visible:
			var head := n.get_child(1) as Node3D
			if (e["mini"] as Dictionary).is_empty():
				head.scale = Vector3.ONE * (1.6 if n == _highlight else 1.0) * (1.0 + 0.12 * sin(_clock * 3.0 + float(e["i"])))
			else:
				# a model stands still; the picked one glows (and gets a ring)
				var sm := head.get_node(^"Mini").get("material_override") as ShaderMaterial
				sm.set_shader_parameter("highlight", 1.0 if n == _highlight else 0.0)
	_update_sel_ring()
	for e: Dictionary in _pins:
		var n := e["node"] as Node3D
		n.scale = Vector3.ONE * (1.5 if n == _highlight else 1.0) * (pulse if str(e["id"]) == region_id else 1.0) * maxf(clampf((morph - 0.8) / 0.2, 0.0, 1.0), 0.01)


func _build_step() -> void:
	if _row == 0 and _terrain == null:
		_terrain = _find_terrain()
		if _terrain == null:
			_row = data.resolution   # no terrain here: a flat disc (the picture still shows the region)
	if _terrain and _row < data.resolution:
		data.sample_terrain(_terrain, _row, _row + rows_per_frame)
		_row += rows_per_frame
		return
	if _pic_task >= 0:
		if not WorkerThreadPool.is_task_completed(_pic_task):
			return
		WorkerThreadPool.wait_for_task_completion(_pic_task)
		_pic_task = -1
	data.finish(_pic)
	_pic = null
	_build()


## Finishes building at once (tests, pictures): samples what is left and waits for the picture.
func build_now() -> void:
	while not is_built:
		if _pic_task >= 0 and _row >= data.resolution:
			WorkerThreadPool.wait_for_task_completion(_pic_task)
			_pic_task = -1
		_build_step()


func _exit_tree() -> void:
	if _pic_task >= 0:
		WorkerThreadPool.wait_for_task_completion(_pic_task)
		_pic_task = -1


# --- building -------------------------------------------------------------------------------------------------

func _build() -> void:
	for c: Node in _turn.get_children():
		c.queue_free()
	if _beam:
		_beam.queue_free()
	_places.clear()
	_pins.clear()
	focus = data.centre()
	zoom = 1.0
	_build_surface()
	_build_skirt()
	_build_beam_and_ring()
	_place_root = Node3D.new()
	_place_root.name = "Places"
	_turn.add_child(_place_root)
	_label_root = Node3D.new()
	_label_root.name = "Labels"
	_turn.add_child(_label_root)
	_pin_root = Node3D.new()
	_pin_root.name = "Pins"
	_turn.add_child(_pin_root)
	_build_places()
	_make_sel_ring()
	_build_pins()
	_build_player_dot()
	is_built = true
	set_process(true)
	_layout()
	_apply_morph()
	for p: Node3D in old_parts:
		if is_instance_valid(p):
			p.visible = false
	built.emit()


func _build_surface() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for r: int in rings + 1:
		var rho := float(r) / float(rings)
		for s: int in segments + 1:
			var th := TAU * float(s) / float(segments)
			st.set_uv2(Vector2(float(s) / float(segments), rho))
			st.set_uv(Vector2(float(s) / float(segments), rho))
			st.set_normal(Vector3.UP)
			st.add_vertex(Vector3(rho * disc_radius * cos(th), 0.0, -rho * disc_radius * sin(th)))
	var w := segments + 1
	for r: int in rings:
		for s: int in segments:
			var a := r * w + s
			var b := a + 1
			var c := a + w
			var d := c + 1
			st.add_index(a)
			st.add_index(c)
			st.add_index(b)
			st.add_index(b)
			st.add_index(c)
			st.add_index(d)
	surface = MeshInstance3D.new()
	surface.name = "Surface"
	surface.mesh = st.commit()
	surface.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var span := maxf(disc_radius, globe_radius) + 0.1
	surface.custom_aabb = AABB(Vector3(-span, -0.1, -span), Vector3(span * 2.0, globe_lift + globe_radius + 0.3, span * 2.0))
	_mat = ShaderMaterial.new()
	_mat.shader = load(SHADER) as Shader
	_mat.set_shader_parameter("height_tex", data.height_texture())
	_mat.set_shader_parameter("map_tex", data.colour_texture())
	_mat.set_shader_parameter("planet_tex", _planet_texture())
	_mat.set_shader_parameter("disc_radius", disc_radius)
	_mat.set_shader_parameter("globe_radius", globe_radius)
	_mat.set_shader_parameter("globe_lift", globe_lift)
	_mat.set_shader_parameter("height_res", float(data.resolution))
	_mat.set_shader_parameter("water_tex", data.water_texture())
	_mat.set_shader_parameter("has_water", 1.0 if data.water != null else 0.0)
	_mat.set_shader_parameter("h_min", data.h_min)
	_mat.set_shader_parameter("h_span", data.h_max - data.h_min)
	surface.material_override = _mat
	_turn.add_child(surface)


## The slab's side round the disc's rim (top edge on the ground there) and a dim bottom.
func _build_skirt() -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := segments
	for s: int in n + 1:
		var th := TAU * float(s) / float(n)
		var p := Vector3(disc_radius * cos(th), 0.0, -disc_radius * sin(th))
		for top: int in 2:
			st.set_uv(Vector2(float(s) / float(n), float(top)))
			st.set_normal(Vector3(cos(th), 0.0, -sin(th)))
			st.add_vertex(p)
	for s: int in n:
		var a := s * 2
		st.add_index(a)
		st.add_index(a + 1)
		st.add_index(a + 2)
		st.add_index(a + 2)
		st.add_index(a + 1)
		st.add_index(a + 3)
	# bottom cap (UV.x = 2): a fan at the slab's floor
	var base := (n + 1) * 2
	st.set_uv(Vector2(2.0, 0.0))
	st.set_normal(Vector3.DOWN)
	st.add_vertex(Vector3.ZERO)
	for s: int in n + 1:
		var th := TAU * float(s) / float(n)
		st.set_uv(Vector2(2.0, 0.0))
		st.set_normal(Vector3.DOWN)
		st.add_vertex(Vector3(disc_radius * cos(th), 0.0, -disc_radius * sin(th)))
	for s: int in n:
		st.add_index(base)
		st.add_index(base + 1 + s)
		st.add_index(base + 2 + s)
	_skirt = MeshInstance3D.new()
	_skirt.name = "Skirt"
	_skirt.mesh = st.commit()
	_skirt.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_skirt.custom_aabb = AABB(Vector3(-disc_radius, -skirt_depth - 0.05, -disc_radius), Vector3(disc_radius * 2.0, max_relief + skirt_depth + 0.1, disc_radius * 2.0))
	_skirt_mat = ShaderMaterial.new()
	_skirt_mat.shader = load(SKIRT_SHADER) as Shader
	_skirt_mat.set_shader_parameter("height_tex", data.height_texture())
	_skirt_mat.set_shader_parameter("depth", skirt_depth)
	_skirt.material_override = _skirt_mat
	_turn.add_child(_skirt)


func _planet_texture() -> Texture2D:
	var path := "res://planet_view/textures/planet_colour_4096x2048.png"
	if FileAccess.file_exists(PLANET_FILE):
		var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(PLANET_FILE))
		if js is Dictionary:
			for p: Variant in (js as Dictionary).get("planets", []):
				if p is Dictionary and bool((p as Dictionary).get("enabled", false)) and str((p as Dictionary).get("image", "")) != "":
					path = str((p as Dictionary)["image"])
					break
	return load(path) as Texture2D if ResourceLoader.exists(path) else null


func _build_beam_and_ring() -> void:
	_beam = MeshInstance3D.new()
	_beam.name = "Beam"
	var cyl := CylinderMesh.new()
	cyl.top_radius = disc_radius * 0.98
	cyl.bottom_radius = 0.32 if beam_height < 0.6 else 0.5
	cyl.height = maxf(beam_height - skirt_depth - 0.01, 0.05)
	cyl.cap_top = false
	cyl.cap_bottom = false
	cyl.radial_segments = 48
	cyl.rings = 1
	_beam.mesh = cyl
	_beam.position = Vector3.DOWN * (cyl.height * 0.5 + skirt_depth)
	_beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var bm := ShaderMaterial.new()
	bm.shader = load(BEAM_SHADER) as Shader
	_beam.material_override = bm
	add_child(_beam)
	_ring = MeshInstance3D.new()
	_ring.name = "Rim"
	var tor := TorusMesh.new()
	tor.inner_radius = 0.985
	tor.outer_radius = 1.0
	tor.rings = 96
	tor.ring_segments = 6
	_ring.mesh = tor
	_ring.material_override = _glow(TEAL, 3.2)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_turn.add_child(_ring)


func _glow(c: Color, energy: float = 2.5) -> StandardMaterial3D:
	var key := "%s_%.2f" % [c.to_html(), energy]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.albedo_color = Color(c.r * energy, c.g * energy, c.b * energy, 1.0)
	m.no_depth_test = true
	m.render_priority = 2
	_mats[key] = m
	return m


## A solid, unlit colour (no glow): what the dark markers are made of.
func _solid(c: Color, alpha: float = 1.0) -> StandardMaterial3D:
	var key := "solid_%s_%.2f" % [c.to_html(), alpha]
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	if alpha < 0.999:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.albedo_color = Color(c.r, c.g, c.b, alpha)
	m.render_priority = 1
	_mats[key] = m
	return m


func _label(text: String, c: Color, size: int) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.font = TravelStyle.font(0.35)
	l.font_size = size
	l.pixel_size = 0.0011
	l.fixed_size = true
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.render_priority = 4
	l.outline_render_priority = 3
	# round 3: a thick near-black outline works as the label's dark plate, so the name reads on the light disc
	l.outline_size = 18
	l.modulate = c.lightened(0.5)
	l.outline_modulate = Color(INK, 0.96)
	l.double_sided = true
	l.shaded = false
	l.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	l.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return l


## A pin (no model): a dark stem and a solid dark head in the place's colour, with a pale ring so it reads on both
## the light disc and the dark night globe. Child 1 is the head (what clicks and cards are aimed at).
func _pin_node(c: Color, stem: float, head_r: float) -> Node3D:
	var n := Node3D.new()
	var beam := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = 0.0045
	cm.bottom_radius = 0.0045
	cm.height = stem
	cm.radial_segments = 6
	cm.rings = 1
	beam.mesh = cm
	beam.position = Vector3.UP * stem * 0.5
	beam.material_override = _solid(INK)
	beam.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	n.add_child(beam)
	var head := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = head_r
	sm.height = head_r * 2.0
	sm.radial_segments = 12
	sm.rings = 6
	head.mesh = sm
	head.position = Vector3.UP * stem
	head.material_override = _solid(dark_of(c))
	head.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var halo := MeshInstance3D.new()
	var tm := TorusMesh.new()
	tm.inner_radius = head_r * 1.12
	tm.outer_radius = head_r * 1.5
	tm.rings = 16
	tm.ring_segments = 4
	halo.mesh = tm
	halo.material_override = _solid(PALE)
	halo.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	head.add_child(halo)
	n.add_child(head)
	return n


## A place's colour made dark and saturated (markers and minis against the light disc).
static func dark_of(c: Color) -> Color:
	return Color.from_hsv(c.h, clampf(c.s + 0.35, 0.0, 1.0), 0.8)


func _build_places() -> void:
	var i := 0
	var scene := _scene_root()
	for p: Variant in data.places:
		if not p is Dictionary:
			continue
		var pd: Dictionary = p
		var c: Color = TYPE_COLOUR.get(str(pd.get("type", "")), TEAL)
		var mdl := HoloMinis.for_place(pd, scene)
		var n: Node3D
		# the gazebo is where you stand: its model shows from x1
		var tier := 0 if str(mdl.get("kind", "")) == "gazebo" else int(pd.get("tier", 0))
		var entry := {"p": pd, "members": 0, "shown": false, "i": i, "group": [], "mini": mdl,
			"tier": tier, "colour": c.lightened(0.5), "fade": 1.0, "tris": 0, "nudge": Vector2.ZERO}
		if mdl.is_empty():
			n = _pin_node(c, 0.11, 0.016)
		else:
			n = _mini_node(c, mdl, entry)
		n.name = "Place_%s" % str(pd.get("id", i))
		_place_root.add_child(n)
		var l := _label(str(pd.get("name", "")), c, 30)
		l.position = Vector3.UP * 0.15
		n.add_child(l)
		entry["node"] = n
		entry["label"] = l
		_places.append(entry)
		i += 1
	# the region's area names, lying on the map (water names in water blue), by tier like the places
	for lb: Variant in data.labels:
		if not lb is Dictionary:
			continue
		var ld: Dictionary = lb
		var txt := str(ld.get("text", ""))
		var low := txt.to_lower()
		var wet := low.contains("river") or low.contains("lake") or low.contains("oxbow") or low.contains("pool")
		var t := _label(txt, WATER_BLUE if wet else Color(0.75, 1.0, 0.95), int(22.0 * float(ld.get("size", 1.0))))
		t.set_meta(&"world", Vector2(float(ld.get("x", 0.0)), float(ld.get("z", 0.0))))
		t.set_meta(&"tier", int(ld.get("tier", 0)))
		_label_root.add_child(t)


## A place's tiny model: a thin ground ring (child 0, "Pad"), and the head (child 1) carrying the merged mesh in its
## own colours with a dark outline pass. A leader line (a thin line and a dot at the true spot) shows when the model is
## nudged off its spot. The map sizes and moves them in _layout().
func _mini_node(c: Color, mdl: Dictionary, entry: Dictionary) -> Node3D:
	var n := Node3D.new()
	var pad := Node3D.new()
	pad.name = "Pad"
	var ring := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.975
	tor.outer_radius = 1.0
	tor.rings = 32
	tor.ring_segments = 4
	ring.mesh = tor
	ring.scale = Vector3(1.0, 0.02, 1.0)
	ring.position = Vector3.UP * 0.002
	ring.material_override = _solid(dark_of(c).lightened(0.3))
	ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	pad.add_child(ring)
	n.add_child(pad)
	var head := Node3D.new()
	head.name = "Head"
	var mi := MeshInstance3D.new()
	mi.name = "Mini"
	mi.mesh = mdl["mesh"] as Mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sm := ShaderMaterial.new()
	sm.shader = load(MINI_SHADER) as Shader
	sm.set_shader_parameter("rim_colour", c.lightened(0.6))
	sm.set_shader_parameter("height_m", maxf((mdl["size"] as Vector3).y, 0.5))
	var line := ShaderMaterial.new()
	line.shader = load(MINI_OUTLINE_SHADER) as Shader
	sm.next_pass = line
	mi.material_override = sm
	head.add_child(mi)
	n.add_child(head)
	var leader := Node3D.new()
	leader.name = "Leader"
	var bar := MeshInstance3D.new()
	bar.name = "Bar"
	var bm := BoxMesh.new()
	bm.size = Vector3(1.0, 1.0, 1.0)
	bar.mesh = bm
	bar.material_override = _solid(Color(0.03, 0.03, 0.06))
	bar.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leader.add_child(bar)
	var dot := MeshInstance3D.new()
	dot.name = "Dot"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.011
	cm.bottom_radius = 0.011
	cm.height = 0.004
	cm.radial_segments = 14
	cm.rings = 1
	dot.mesh = cm
	dot.material_override = _solid(dark_of(c).darkened(0.1))
	dot.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	leader.add_child(dot)
	leader.visible = false
	n.add_child(leader)
	entry["tris"] = int(mdl["tris"])
	entry["outline"] = line
	entry["leader"] = leader
	return n


## Disc metres per region metre at zoom x1.
func _scale1() -> float:
	return 2.0 * disc_radius / data.size_m


## How much bigger than the map's true scale a mdl is drawn at zoom x1 (so it is about its `target` wide there),
## and how that eases off with zoom (fast: the garage reads 42 cm at x1 but only about 60 cm at x5).
func mini_boost(mdl: Dictionary, at_zoom: float) -> float:
	var size: Vector3 = mdl["size"]
	var ext := maxf(maxf(size.x, size.z), 0.5)
	var cap := mini_boost_real if bool(mdl["real"]) else mini_boost_generic
	var b0 := clampf(float(mdl["target"]) / (ext * _scale1()), 1.0, cap)
	return maxf(b0 * pow(at_zoom, -0.8), mini_boost_min)


## Disc metres per real metre for this mdl now.
func mini_scale(mdl: Dictionary) -> float:
	return mini_boost(mdl, zoom) * _scale1() * zoom


## How wide a mini reads on the disc now (disc metres).
func mini_extent(mdl: Dictionary) -> float:
	var size: Vector3 = mdl["size"]
	return maxf(size.x, size.z) * mini_scale(mdl)


## Where a mini's model would stand on the disc without any nudge: (x, z) in the disc's frame.
func _mini_true_xz(e: Dictionary) -> Vector2:
	var mdl: Dictionary = e["mini"]
	var off: Vector2 = mdl["offset"]
	var p: Dictionary = e["p"]
	var b := disc_point(float(p.get("x", 0.0)) + off.x, float(p.get("z", 0.0)) + off.y)
	return Vector2(b.x, b.z)


## Pushes minis that sit too close apart (the gap is mini_gap, or more for big models; the garage moves least).
## items: [{e, at: Vector2 (true), w: float (width), m: float (weight)}]; sets e["nudge"] (disc metres).
func _spread(items: Array[Dictionary]) -> void:
	var pos: Array[Vector2] = []
	for it: Dictionary in items:
		pos.append(it["at"])
	var limit := disc_radius * 0.86
	for _round: int in 140:
		var moved := false
		for i: int in items.size():
			for j: int in range(i + 1, items.size()):
				var gap := maxf(mini_gap * 1.08, 0.42 * (float(items[i]["w"]) + float(items[j]["w"])))
				var d := pos[j] - pos[i]
				var dl := d.length()
				if dl >= gap - 0.0002:
					continue
				var dir := d / dl if dl > 0.0001 else Vector2.from_angle(float(i * 7 + j) * 1.3)
				if _view_xz != Vector2.ZERO:
					# two minis lined up with the camera hide each other: push them to the sides of the view instead
					var side := Vector2(-_view_xz.y, _view_xz.x)
					if absf(dir.dot(side)) < 0.55:
						var sgn := 1.0 if (i + j) % 2 == 0 else -1.0
						if dir.dot(side) != 0.0:
							sgn = signf(dir.dot(side))
						dir = (dir * 0.45 + side * sgn * 0.9).normalized()
				var need := gap - dl
				var mi_ := float(items[i]["m"])
				var mj := float(items[j]["m"])
				pos[i] -= dir * need * (mj / (mi_ + mj))
				pos[j] += dir * need * (mi_ / (mi_ + mj))
				moved = true
		for i: int in pos.size():
			if pos[i].length() > limit:
				pos[i] = pos[i].normalized() * limit
		if not moved:
			break
	for i: int in items.size():
		(items[i]["e"] as Dictionary)["nudge"] = pos[i] - (items[i]["at"] as Vector2)


## Real-metre mdl placed on the disc: size, position over the relief and label height. The model stands on the relief
## where it was nudged to; a leader line runs back to its true spot.
func _layout_mini(e: Dictionary) -> void:
	var mdl: Dictionary = e["mini"]
	var n := e["node"] as Node3D
	var k := mini_scale(mdl)
	var size: Vector3 = mdl["size"]
	var off: Vector2 = mdl["offset"]
	var p: Dictionary = e["p"]
	var wx := float(p.get("x", 0.0)) + off.x
	var wz := float(p.get("z", 0.0)) + off.y
	var true_base := disc_point(wx, wz)
	var base := true_base
	var nudge: Vector2 = e["nudge"]
	if nudge.length() > 0.002:
		var w2 := world_of_disc(Vector2(true_base.x, true_base.z) + nudge)
		base = disc_point(w2.x, w2.y)
	var rel := base - n.position   # the model's spot against the place's own
	var h := size.y * k
	var pad := n.get_child(0) as Node3D
	var pr := float(mdl["pad_r"]) * k
	pad.position = Vector3(rel.x, rel.y + 0.002, rel.z)
	pad.scale = Vector3(pr, 1.0, pr)
	var head := n.get_child(1) as Node3D
	head.position = Vector3(rel.x, rel.y + h * 0.5, rel.z)
	var mi := head.get_node(^"Mini") as MeshInstance3D
	mi.position = Vector3(0.0, -h * 0.5, 0.0)
	mi.scale = Vector3.ONE * k
	mi.rotation.y = float(e.get("spin", 0.0))
	(e["outline"] as ShaderMaterial).set_shader_parameter("inv_k", 1.0 / maxf(k, 0.0001))
	var l := e["label"] as Label3D
	l.position = Vector3(rel.x, rel.y + h + 0.075, rel.z)   # clear of the roof, so the name never sits over the model
	# the leader line: from the true spot to the model's foot
	var leader := e["leader"] as Node3D
	var from := true_base - n.position + Vector3.UP * 0.004
	var to := rel + Vector3.UP * 0.004
	var span := to - from
	leader.visible = span.length() > 0.012
	if leader.visible:
		var bar := leader.get_node(^"Bar") as Node3D
		bar.transform = Transform3D(Basis.looking_at(span.normalized(), Vector3.UP) * Basis.from_scale(Vector3(0.0045, 0.0025, span.length())), (from + to) * 0.5)
		(leader.get_node(^"Dot") as Node3D).position = from


## Turns the garage mini (about its own middle) so its big door faces `toward` (a world direction) from a little to the
## side, the way the camera first looks at the map. The other minis keep their turn.
func face_hero(toward: Vector3) -> void:
	var local := _turn.global_basis.inverse() * Vector3(toward.x, 0.0, toward.z)
	if local.length() < 0.01:
		return
	_view_xz = Vector2(local.x, local.z).normalized()
	for e: Dictionary in _places:
		var mdl: Dictionary = e["mini"]
		if mdl.is_empty() or not mdl.has("door_dir"):
			continue
		var dd: Vector2 = mdl["door_dir"]
		var door3 := Vector3(dd.x, 0.0, dd.y)
		e["spin"] = door3.signed_angle_to(local.normalized(), Vector3.UP) + deg_to_rad(hero_door_side_deg)
		# (rotation about the model's own origin, so the building stays on its spot)
	_layout()


func _build_pins() -> void:
	for r: Dictionary in AnimaTravelPoints.list_regions():
		var pl: Dictionary = r.get("planet", {})
		if pl.has("world") and str(pl["world"]) != "anima":
			continue
		var id := str(r["id"])
		var c := GOLD if id == region_id else (VIOLET if id == "hub" else TEAL)
		var n := _pin_node(c, 0.07, 0.026)
		n.name = "Pin_%s" % id
		_pin_root.add_child(n)
		var l := _label(str(r.get("name", id)), c, 34)
		l.position = Vector3.UP * 0.12
		n.add_child(l)
		var puv := Vector2((float(pl.get("lon", 0.0)) + 180.0) / 360.0, (90.0 - float(pl.get("lat", 0.0))) / 180.0)
		_pins.append({"id": id, "name": str(r.get("name", id)), "puv": puv, "node": n, "label": l})
	_place_pins()


## You on the disc: a dark amber, solid beacon (a column, a core in a black ring, a pulsing ring) with an arrow showing
## which way you face. Outside the shown part of the disc (zoomed in elsewhere) an arrow waits at the rim, pointing the
## way to you.
func _build_player_dot() -> void:
	_player_dot = Node3D.new()
	_player_dot.name = "You"
	var core := MeshInstance3D.new()
	var sm := SphereMesh.new()
	sm.radius = 0.024
	sm.height = 0.048
	core.mesh = sm
	core.material_override = _solid(AMBER)
	_player_dot.add_child(core)
	var collar := MeshInstance3D.new()
	var ct := TorusMesh.new()
	ct.inner_radius = 0.026
	ct.outer_radius = 0.037
	collar.mesh = ct
	collar.scale = Vector3(1.0, 0.3, 1.0)
	collar.material_override = _solid(INK)
	_player_dot.add_child(collar)
	var ring := MeshInstance3D.new()
	var tor := TorusMesh.new()
	tor.inner_radius = 0.04
	tor.outer_radius = 0.052
	ring.mesh = tor
	ring.scale = Vector3(1.0, 0.4, 1.0)
	ring.material_override = _solid(AMBER.darkened(0.15))
	ring.name = "Pulse"
	_player_dot.add_child(ring)
	var col := MeshInstance3D.new()
	col.name = "Column"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.003
	cm.bottom_radius = 0.011
	cm.height = 0.42
	cm.radial_segments = 8
	cm.rings = 1
	col.mesh = cm
	col.position = Vector3.UP * 0.21
	col.material_override = _solid(AMBER.darkened(0.1))
	_player_dot.add_child(col)
	_arrow = Node3D.new()
	_arrow.name = "Arrow"
	_arrow.add_child(_arrow_piece(0.05, 0.075, 0.004, AMBER, true))
	_player_dot.add_child(_arrow)
	_turn.add_child(_player_dot)
	_edge = Node3D.new()
	_edge.name = "YouAway"
	_edge.add_child(_arrow_piece(0.07, 0.09, 0.0, AMBER, false))
	_edge.visible = false
	_turn.add_child(_edge)


## A flat arrow in solid colour over a slightly bigger black one, so it reads on light and dark ground.
func _arrow_piece(w: float, length: float, lift_y: float, c: Color, shifted: bool) -> Node3D:
	var n := Node3D.new()
	var under := MeshInstance3D.new()
	under.mesh = _arrow_mesh(w * 1.35, length * 1.3)
	under.material_override = _solid(INK)
	under.position = Vector3(0.0, lift_y, -0.075 if shifted else 0.0)
	n.add_child(under)
	var top := MeshInstance3D.new()
	top.mesh = _arrow_mesh(w, length)
	top.material_override = _solid(c)
	top.position = Vector3(0.0, lift_y + 0.002, -0.075 if shifted else 0.0)
	n.add_child(top)
	return n


## The ring under the picked place: a pale band inside a black one, so it shows on the light disc and the dark night.
func _make_sel_ring() -> void:
	_sel_ring = Node3D.new()
	_sel_ring.name = "SelectRing"
	for cfg: Array in [[0.82, 1.0, INK], [0.9, 0.96, PALE]]:
		var mi := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = float(cfg[0])
		tm.outer_radius = float(cfg[1])
		tm.rings = 40
		tm.ring_segments = 4
		mi.mesh = tm
		mi.scale = Vector3(1.0, 0.18, 1.0)
		mi.material_override = _solid(cfg[2] as Color)
		mi.position = Vector3.UP * (0.004 if float(cfg[0]) < 0.85 else 0.006)
		mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_sel_ring.add_child(mi)
	_sel_ring.visible = false
	_turn.add_child(_sel_ring)


func _update_sel_ring() -> void:
	if _sel_ring == null:
		return
	var on := false
	if _highlight != null and is_instance_valid(_highlight) and _highlight.visible and morph < 0.25:
		for e: Dictionary in _places:
			if e["node"] == _highlight and not (e["mini"] as Dictionary).is_empty():
				var pad := _highlight.get_child(0) as Node3D
				var k := _highlight.scale.x
				_sel_ring.position = _highlight.position + pad.position * k
				var r := pad.scale.x * k * (1.22 + 0.05 * sin(_clock * 5.0))
				_sel_ring.scale = Vector3(r, 1.0, r)
				on = true
				break
	_sel_ring.visible = on


## A flat arrow head pointing along -Z (width w, length `length`), lying in the XZ plane.
func _arrow_mesh(w: float, length: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var tip := Vector3(0.0, 0.0, -length * 0.6)
	var l := Vector3(-w * 0.5, 0.0, length * 0.4)
	var notch := Vector3(0.0, 0.0, length * 0.15)
	var r := Vector3(w * 0.5, 0.0, length * 0.4)
	for v: Vector3 in [tip, l, notch, tip, notch, r]:
		st.set_normal(Vector3.UP)
		st.add_vertex(v)
	return st.commit()


# --- layout: zoom, focus, clusters ----------------------------------------------------------------------------

## World metres per disc metre at the current zoom.
func world_per_disc_m() -> float:
	return data.size_m / (2.0 * disc_radius) / zoom


## Disc metres from the region's lowest to its highest ground now: relief_scale x the map's horizontal scale,
## raised with the square root of the zoom, never above max_relief.
func current_relief() -> float:
	if data == null:
		return 0.0
	var true_scale := (data.h_max - data.h_min) * (2.0 * disc_radius / data.size_m)
	return minf(true_scale * relief_scale * sqrt(zoom), max_relief)


## The vertical scale shown now over the horizontal one at zoom x1 (= relief_scale unless max_relief caps it).
func vertical_exaggeration() -> float:
	var true_scale := (data.h_max - data.h_min) * (2.0 * disc_radius / data.size_m)
	return current_relief() / maxf(true_scale * sqrt(zoom), 1e-6)


func set_relief_scale(v: float) -> void:
	relief_scale = clampf(v, relief_scale_min, relief_scale_max)
	_layout()


## Region (x, z) -> the disc's local point (in the turning frame, on the ground's surface).
func disc_point(x: float, z: float) -> Vector3:
	var l := (Vector2(x, z) - focus) / world_per_disc_m()
	var h := data.height01(x, z) * current_relief()
	return Vector3(l.x, h, l.y)


## The disc's local (x, z) -> region (x, z).
func world_of_disc(local: Vector2) -> Vector2:
	return focus + local * world_per_disc_m()


func set_zoom(z: float) -> void:
	zoom_at(z, focus)


## Zooms keeping region spot `world_xz` at the same place on the disc. The focus stays within the region.
func zoom_at(z: float, world_xz: Vector2) -> void:
	var nz := clampf(z, 1.0, max_zoom)
	var before := (world_xz - focus) / world_per_disc_m()
	zoom = nz
	focus = world_xz - before * world_per_disc_m()
	_clamp_focus()
	_layout()


func set_focus(world_xz: Vector2) -> void:
	focus = world_xz
	_clamp_focus()
	_layout()


func _clamp_focus() -> void:
	var c := data.centre()
	var half := data.size_m * 0.5
	var shown := disc_radius * world_per_disc_m()
	var room := maxf(half - shown * 0.7, 0.0)
	focus = Vector2(clampf(focus.x, c.x - room, c.x + room), clampf(focus.y, c.y - room, c.y + room))


## How far a place or area name of this tier has faded in at the current zoom (0 hidden .. 1 shown).
func tier_fade(tier: int) -> float:
	if tier <= 0:
		return 1.0
	var from := tier_zoom[mini(tier, tier_zoom.size() - 1)] if tier < tier_zoom.size() else tier_zoom[tier_zoom.size() - 1] + 2.0 * float(tier - tier_zoom.size() + 1)
	return clampf((zoom - from) / 0.8, 0.0, 1.0)


func _layout() -> void:
	if not is_built:
		return
	var rel := current_relief()
	for m: ShaderMaterial in [_mat, _skirt_mat]:
		if m:
			m.set_shader_parameter("focus_uv", data.uv_of(focus.x, focus.y))
			m.set_shader_parameter("uv_per_m", 1.0 / (2.0 * disc_radius * zoom))
			m.set_shader_parameter("relief", rel)
	var order := range(_places.size())
	order.sort_custom(func(a: int, b: int) -> bool:
		var ta := int(_places[a]["tier"])
		var tb := int(_places[b]["tier"])
		if ta != tb:
			return ta < tb
		return a < b)
	var leaders: Array[Dictionary] = []
	var minis: Array[Dictionary] = []
	var spread: Array[Dictionary] = []
	_order.clear()
	for k: int in order:
		var e: Dictionary = _places[k]
		var p: Dictionary = e["p"]
		var lp := disc_point(float(p.get("x", 0.0)), float(p.get("z", 0.0)))
		var n := e["node"] as Node3D
		n.position = lp
		e["members"] = 0
		e["group"] = [str(p.get("id", ""))]
		e["shown"] = false
		e["fade"] = tier_fade(int(e["tier"]))
		var has_mini := not (e["mini"] as Dictionary).is_empty()
		e["nudge"] = Vector2.ZERO
		if has_mini:
			minis.append(e)
		if float(e["fade"]) < 0.05 or Vector2(lp.x, lp.z).length() > disc_radius * 0.95:
			continue
		if has_mini:
			var mdl: Dictionary = e["mini"]
			spread.append({"e": e, "at": _mini_true_xz(e), "w": mini_extent(mdl), "m": 3.0 if str(mdl.get("kind", "")) == "garage" else 1.0})
		_order.append(e)
		var joined := false
		# every model stands on its own; only pins (places without a model) share a marker when they are close
		if not has_mini:
			for ld: Dictionary in leaders:
				var q := (ld["node"] as Node3D).position
				if Vector2(q.x - lp.x, q.z - lp.z).length() < cluster_gap:
					ld["members"] = int(ld["members"]) + 1
					(ld["group"] as Array).append(str(p.get("id", "")))
					joined = true
					break
		if not joined:
			e["shown"] = true
			if not has_mini:
				leaders.append(e)
	_spread(spread)
	for e: Dictionary in minis:
		_layout_mini(e)
	for e: Dictionary in _places:
		var nm := str((e["p"] as Dictionary).get("name", ""))
		var l := e["label"] as Label3D
		l.text = nm if int(e["members"]) == 0 else "%s  +%d" % [nm, int(e["members"])]
		var col: Color = e["colour"]
		l.modulate = Color(col, float(e["fade"]))
		l.outline_modulate.a = 0.96 * float(e["fade"])
	for t: Node in _label_root.get_children():
		var lt := t as Label3D
		var wp: Vector2 = lt.get_meta(&"world")
		var lp := disc_point(wp.x, wp.y)
		var tier := int(lt.get_meta(&"tier", 0))
		# area names: tier by tier like the places; the biggest ones give way when zoomed far in
		var f := tier_fade(tier + 1) if tier > 0 else clampf((3.6 - zoom) / 0.8, 0.0, 1.0)
		lt.position = lp + Vector3.UP * 0.03
		lt.modulate.a = 0.85 * f
		lt.outline_modulate.a = 0.9 * f
		lt.visible = Vector2(lp.x, lp.z).length() < disc_radius * 0.85 and f > 0.05
		lt.set_meta(&"allowed", lt.visible)
	_apply_morph()
	if is_inside_tree():
		declutter_labels()


func _update_player_dot() -> void:
	if _player == null or not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(&"player") as Node3D
	if _player_dot == null:
		return
	if _player == null:
		_player_dot.visible = false
		_edge.visible = false
		return
	var lp := disc_point(_player.global_position.x, _player.global_position.z)
	var flat := Vector2(lp.x, lp.z)
	var inside := flat.length() < disc_radius * 0.93
	var on_disc := morph < 0.3
	_player_dot.visible = inside and on_disc
	_edge.visible = not inside and on_disc
	var k := fmod(_clock * 0.8, 1.0)
	var beat := 1.0 + 0.18 * sin(_clock * 6.0)
	if inside:
		_player_dot.position = lp + Vector3.UP * 0.012
		(_player_dot.get_node(^"Pulse") as Node3D).scale = Vector3(1.0 + k * 1.8, 0.4, 1.0 + k * 1.8)
		(_player_dot.get_node(^"Column") as Node3D).scale = Vector3(1.0, beat, 1.0)
		# the arrow points the way you face (the body's forward, -Z), in the disc's turning frame
		var fwd := -_player.global_basis.z
		var yaw := atan2(-fwd.x, -fwd.z)
		_arrow.rotation.y = yaw
	else:
		var dir := flat.normalized()
		var at := dir * disc_radius * 0.9
		_edge.position = Vector3(at.x, current_relief() * 0.5 + 0.03, at.y)
		_edge.rotation.y = atan2(-dir.x, -dir.y)
		_edge.scale = Vector3.ONE * beat


# --- disc <-> globe -------------------------------------------------------------------------------------------

## Morphs to the globe (true) or back to the disc (false).
func set_globe(on: bool, animate: bool = true) -> void:
	showing_globe = on
	if _morph_tw:
		_morph_tw.kill()
	if not animate or not is_inside_tree():
		morph = 1.0 if on else 0.0
		morph_finished.emit(on)
		return
	var secs := morph_seconds * absf((1.0 if on else 0.0) - morph)
	_morph_tw = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
	_morph_tw.tween_property(self, "morph", 1.0 if on else 0.0, maxf(secs, 0.05))
	_morph_tw.tween_callback(func() -> void: morph_finished.emit(on))


func is_morphing() -> bool:
	return _morph_tw != null and _morph_tw.is_running()


## Turns the planet so a region faces the given flat direction (in this map's parent frame).
func face_region(id: String, toward: Vector3) -> void:
	for e: Dictionary in _pins:
		if str(e["id"]) == id:
			var puv: Vector2 = e["puv"]
			var th := puv.x * TAU
			var want := atan2(-toward.z, toward.x)   # azimuth of `toward` in the sphere's (cos, -sin) frame
			turn = want - th
			return


func _sphere_point(puv: Vector2) -> Vector3:
	var th := puv.x * TAU
	var ph := puv.y * PI
	return Vector3(sin(ph) * cos(th), cos(ph), -sin(ph) * sin(th))


func _place_pins() -> void:
	for e: Dictionary in _pins:
		var s := _sphere_point(e["puv"])
		var n := e["node"] as Node3D
		n.position = s * (globe_radius + 0.005) + Vector3.UP * globe_lift
		var up := s
		var side := up.cross(Vector3.UP)
		if side.length() < 0.01:
			side = Vector3.RIGHT
		side = side.normalized()
		n.basis = Basis(side, up, side.cross(up)).orthonormalized()


func _apply_morph() -> void:
	if _mat == null:
		return
	_mat.set_shader_parameter("morph", morph)
	var place_k := clampf(1.0 - morph / 0.25, 0.0, 1.0)
	for e: Dictionary in _places:
		var n := e["node"] as Node3D
		n.visible = bool(e["shown"]) and place_k > 0.0
		n.scale = Vector3.ONE * maxf(place_k * (0.55 + 0.45 * float(e["fade"])), 0.01)
	if _skirt_mat:
		_skirt_mat.set_shader_parameter("morph", morph)
		_skirt.visible = morph < 0.35
	_label_root.visible = place_k > 0.5
	var pin_k := clampf((morph - 0.8) / 0.2, 0.0, 1.0)
	_pin_root.visible = pin_k > 0.0
	for e: Dictionary in _pins:
		(e["label"] as Label3D).modulate.a = pin_k
		(e["node"] as Node3D).scale = Vector3.ONE * maxf(pin_k, 0.01)
	if _ring:
		var r := lerpf(disc_radius, globe_radius * 1.04, smoothstep(0.0, 1.0, morph))
		_ring.position = Vector3.UP * lerpf(0.0, globe_lift, smoothstep(0.2, 1.0, morph))
		_ring.scale = Vector3(r, 1.0, r)
	if _beam:
		(_beam.material_override as ShaderMaterial).set_shader_parameter("fade", 1.0 - morph * 0.5)


## Labels never overlap on screen (most important first: the highlighted marker, then places by tier, then the
## globe's pins, then the area names): a place's label that would touch one already placed tries below, right and
## left of its marker, else it hides (the marker stays). Sizes come from the labels' own font.
func declutter_labels() -> void:
	var cam := get_viewport().get_camera_3d() if is_inside_tree() else null
	if cam == null or not is_built:
		return
	var taken: Array[Rect2] = []
	var labels: Array[Label3D] = []
	for e: Dictionary in _order:
		var l := e["label"] as Label3D
		if e["node"] == _highlight:
			labels.push_front(l)
		else:
			labels.append(l)
	for e: Dictionary in _pins:
		labels.append(e["label"] as Label3D)
	for t: Node in _label_root.get_children():
		labels.append(t as Label3D)
	for l: Label3D in labels:
		if not (l.get_parent() as Node3D).is_visible_in_tree() or not bool(l.get_meta(&"allowed", true)) or l.modulate.a < 0.05:
			l.visible = bool(l.get_meta(&"allowed", true)) and l.modulate.a >= 0.05
			continue
		var tries: Array[Vector2] = [Vector2.ZERO]
		if l.get_parent().get_parent() == _place_root:
			var f: Font = l.font if l.font else ThemeDB.fallback_font
			var sz := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size)
			# Label3D offsets are in its own pixels (y up): under the marker's head, then beside it
			tries = [Vector2.ZERO, Vector2(0.0, -sz.y - 70.0), Vector2(sz.x * 0.5 + 30.0, -40.0), Vector2(-sz.x * 0.5 - 30.0, -40.0)]
		var placed := false
		for off: Vector2 in tries:
			l.offset = off
			var r := label_rect(cam, l)
			if r.size == Vector2.ZERO:
				break
			var free := true
			for q: Rect2 in taken:
				if q.intersects(r):
					free = false
					break
			if free:
				taken.append(r)
				placed = true
				break
		if not placed:
			l.offset = Vector2.ZERO
		l.visible = placed


## A label's box on screen (pixels, with its outline and a small gap); zero size when it is behind the camera.
static func label_rect(cam: Camera3D, l: Label3D) -> Rect2:
	var at := l.global_position
	if cam.is_position_behind(at):
		return Rect2()
	var vp := cam.get_viewport().get_visible_rect().size
	var px := vp.y / (2.0 * tan(deg_to_rad(cam.fov) * 0.5))
	var depth := maxf(-(cam.global_transform.affine_inverse() * at).z, 0.05)
	var k := l.pixel_size * px if l.fixed_size else l.pixel_size * px / depth
	k *= l.global_basis.get_scale().y
	var f: Font = l.font if l.font else ThemeDB.fallback_font
	var sz := f.get_string_size(l.text, HORIZONTAL_ALIGNMENT_LEFT, -1, l.font_size) + Vector2.ONE * float(l.outline_size)
	var wh := sz * k
	var c := cam.unproject_position(at) + Vector2(l.offset.x, -l.offset.y) * k
	return Rect2(c - wh * 0.5, wh).grow(3.0)


## Centre of what is shown now (the disc's centre, rising to the globe's centre) in world space.
func view_centre() -> Vector3:
	return global_position + Vector3.UP * lerpf(current_relief() * 0.35 if data else 0.0, globe_lift, smoothstep(0.0, 1.0, morph))


# --- markers and picking --------------------------------------------------------------------------------------

## What can be clicked now: shown place markers on the disc, region pins on the globe.
func markers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if not is_built:
		return out
	if morph < 0.25:
		for e: Dictionary in _places:
			if bool(e["shown"]):
				var p: Dictionary = e["p"]
				out.append({"kind": "place", "id": str(p.get("id", "")), "name": str(p.get("name", "")),
					"type": str(p.get("type", "")), "members": int(e["members"]), "group": e["group"],
					"node": e["node"], "x": float(p.get("x", 0.0)), "z": float(p.get("z", 0.0)), "place": p})
	elif morph > 0.8:
		for e: Dictionary in _pins:
			out.append({"kind": "region", "id": str(e["id"]), "name": str(e["name"]), "node": e["node"],
				"members": 0, "group": [str(e["id"])]})
	return out


## The place entry for an id ({} if there is none): {p, node, label, mdl, shown, tris ...}.
func place_entry(id: String) -> Dictionary:
	for e: Dictionary in _places:
		if str((e["p"] as Dictionary).get("id", "")) == id:
			return e
	return {}


## Where a mdl stands: the foot of its model on the disc, in world space (the model's own spot, not the label's).
func mini_foot(id: String) -> Vector3:
	var e := place_entry(id)
	if e.is_empty() or (e["mini"] as Dictionary).is_empty():
		return Vector3.ZERO
	var n := e["node"] as Node3D
	var pad := n.get_child(0) as Node3D
	return n.to_global(pad.position) 


## Triangles of the minis drawn now (shown, on the disc, not folded away).
func mini_triangles() -> int:
	var t := 0
	for e: Dictionary in _places:
		if bool(e["shown"]) and (e["node"] as Node3D).visible and not (e["mini"] as Dictionary).is_empty():
			t += int(e["tris"])
	return t


## Where a marker's head is in the world (what the camera sees).
static func marker_head(m: Dictionary) -> Vector3:
	var n := m["node"] as Node3D
	return (n.get_child(1) as Node3D).global_position


## The marker nearest a screen point within `radius_px` ({} if none). Globe pins on the far side don't count.
func pick(cam: Camera3D, screen_pos: Vector2, radius_px: float = 26.0) -> Dictionary:
	var best: Dictionary = {}
	var best_d := radius_px
	for m: Dictionary in markers():
		var at := marker_head(m)
		if cam.is_position_behind(at):
			continue
		if str(m["kind"]) == "region":
			var out := (at - view_centre()).normalized()
			if out.dot((cam.global_position - at).normalized()) < 0.05:
				continue
		var d := cam.unproject_position(at).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = m
	return best


func set_highlight(m: Dictionary) -> void:
	_highlight = m.get("node", null) as Node3D if not m.is_empty() else null


## Disc-plane point under a screen point, in region (x, z); null if the ray misses the disc.
func world_under(cam: Camera3D, screen_pos: Vector2) -> Variant:
	var o := cam.project_ray_origin(screen_pos)
	var d := cam.project_ray_normal(screen_pos)
	var plane := Plane(Vector3.UP, global_position.y + current_relief() * 0.3)
	var hit: Variant = plane.intersects_ray(o, d)
	if hit == null:
		return null
	var local := _turn.global_transform.affine_inverse() * (hit as Vector3)
	if Vector2(local.x, local.z).length() > disc_radius:
		return null
	return world_of_disc(Vector2(local.x, local.z))


## Shows or hides the whole hologram (the old travel view takes the table for a while).
func set_shown(on: bool) -> void:
	visible = on
