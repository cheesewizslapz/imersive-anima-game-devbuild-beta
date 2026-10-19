class_name VoidRoom
extends RegionShell
## The void hall (voidroom, Oct 12, 2026): a boss-room-sized hall, 40 m x 28 m x 15 m (the middle of the dome 17.5 m),
## whose floor, walls, ceiling and boss step are all void glass. The fight area (a 24 m disc) is marked with a soft ring of
## light and a faint lattice under the glass, not by a different material; six pillars and the doors are accents.
## Round 2 (Oct 12): the hall's own surfaces (floor, two wall halves, ceiling, step) share ONE material
## (void_room.tres) in room space: the sky is looked up from the view ray, so every surface that looks the same way
## shows the same stars and the whole hall reads as one piece of endless space, not one galaxy per surface. The pillars
## and the doors stay object-space accents in their own colours. The glass is dark, so the space inside carries the mood.
##
## It is a region-shell scene (the same player, HUD, saves and portal as the regions) with its own sky: the day/night
## rig is removed, ambient light is dim, one soft cool spot lights the fight floor.
##
##   set_pull(0..1)   drives every glass surface at once (the "enrage" swirl): the shared room material (one swirl around
##                    one centre, VOID_CENTRE), the pillars and the doors through their VoidPull (as a floor under
##                    their distance pull). 0 by default.
##   vortex_centre()  the one centre the whole room's space swirls around (world space)
##   room_material()  the shared material of the hall surfaces
##   glass_meshes()   every glass MeshInstance3D in the hall (the draw-call and seed checks read this)
##   set_floor_lattice(0..1)  brightness of the faint lattice under the glass across the fight area (default 0.35; god mode: L)
##
## The shapes come from void_room_geometry.gd (pure maths). Notes and the numbers settled on: README_void_room.md.
## Nothing here writes a save by itself: the scene carries meta "no_autosave" (SaveManager checks it).

signal pull_changed(amount: float)

const LENGTH := 40.0
const WIDTH := 28.0
const HEIGHT := 15.0
const CORNER := 9.0              ## corner radius of the rounded-rectangle outline
const DOME := 2.5                ## the ceiling rises this much over the middle
const FIGHT_RADIUS := 12.0       ## the fight area is 24 m across (marked with light, same glass as the rest of the floor)
const LATTICE_DEFAULT := 0.35    ## floor_lattice default
const RING_HALF_W := 0.5         ## the soft ring of light at the fight area's edge: 1 m wide
const RING_CAP := 0.5            ## its brightest value (never white)
const STEP_EDGE_HALF_W := 0.3
const CONTACT_RADIUS := 2.0      ## the soft pool of light under the player's feet
const CONTACT_CAP := 0.85
const STEP_FROM_X := 13.6        ## the boss step at the east end
const STEP_TIER := 0.2
const VOID_CENTRE := Vector3(17.0, 3.0, 0.0)  ## the one centre the room's space swirls around: over the boss step, chest height
const PULL_EASE := 1.6           ## per second
const SPIN_RATE := 0.35          ## radians per second at full pull (the swirl's turning, added up here so it never jumps)

const ENV_PATH := "res://scenes/dungeon/void_room_environment.tres"
const MATS := {
	"room": "res://materials/void_room.tres",     ## room space: every hall surface (walls, floor ring, ceiling, step)
	"indigo": "res://materials/void_room_indigo.tres", "violet": "res://materials/void_room_violet.tres",   ## object-space accents
	"teal": "res://materials/void_room_teal.tres",
}

var pull: float = 0.0                   ## the eased value now
var pull_goal: float = 0.0
var pillars: Array[MeshInstance3D] = []
var doors: Array[VoidDoor] = []

var spin: float = 0.0                   ## the swirl's turning angle (0..TAU), driven here and read by the room material
var _big: Array[MeshInstance3D] = []     ## the hall's own surfaces (walls, floor ring, ceiling, step): all wear the one room material
var _mats: Dictionary = {}
var _contact: MeshInstance3D            ## the soft glow under the player's feet
var floor_lattice: float = LATTICE_DEFAULT


func _enter_tree() -> void:
	super()
	set_meta(&"no_autosave", true)
	add_to_group(&"void_room")
	# no day and night in here: the sun, the clock and the mood go; the sky is a dark void
	for path: String in ["Sky/DayNight", "Sky/WorldMood", "Sky/SunPivot"]:
		var n := get_node_or_null(NodePath(path))
		if n:
			n.get_parent().remove_child(n)
			n.free()
	var we := get_node_or_null(^"Sky/WorldEnvironment") as WorldEnvironment
	if we:
		we.environment = load(ENV_PATH) as Environment


func _ready() -> void:
	for k: String in MATS:
		_mats[k] = load(MATS[k])
	_build_hall()
	_reset_room_material()
	super()
	# (no M map in here: has_map is off in the scene; the glass door is the way out)
	if hud and hud.help_panel and hud.help_panel.get_child_count() > 0:
		var help := hud.help_panel.get_child(0) as Label
		if help:
			help.text = help.text.replace("(travel beacon: home)", "(the glass door: home)")


func _process(delta: float) -> void:
	_follow_player()
	if not is_equal_approx(pull, pull_goal):
		pull = move_toward(pull, pull_goal, PULL_EASE * delta)
		_apply_pull()
	if pull > 0.0:
		spin = fposmod(spin + SPIN_RATE * pull * delta, TAU)
		room_material().set_shader_parameter(&"room_spin", spin)


func _follow_player() -> void:
	if _contact == null or player == null:
		return
	var at := player.global_position
	_contact.visible = at.y < 1.0 and at.y > -0.5     # on the floor or the step; hidden while flying high in god mode
	_contact.global_position = Vector3(at.x, at.y + 0.03, at.z)


## Brightness (0..1) of the faint lattice under the glass across the fight area. God mode: L.
func set_floor_lattice(amount: float) -> void:
	floor_lattice = clampf(amount, 0.0, 1.0)
	room_material().set_shader_parameter(&"floor_lattice", floor_lattice)


## Sets the "enrage" pull on everything at once (0..1). `instant` skips the ease (tests, pictures).
func set_pull(amount: float, instant: bool = false) -> void:
	pull_goal = clampf(amount, 0.0, 1.0)
	if instant:
		pull = pull_goal
		_apply_pull()
	pull_changed.emit(pull_goal)


func _apply_pull() -> void:
	room_material().set_shader_parameter(&"room_pull", pull)     # one value for every surface that wears the room material
	for p: MeshInstance3D in pillars:
		var vp := p.get_node_or_null(^"VoidPull") as VoidPull
		if vp:
			vp.base_pull = pull
	for d: VoidDoor in doors:
		d.set_base_pull(pull)


## The one material every hall surface (walls, floor ring, ceiling, step) wears.
func room_material() -> ShaderMaterial:
	return _mats["room"] as ShaderMaterial


## The one centre the whole room's space swirls around, in world space.
func vortex_centre() -> Vector3:
	return VOID_CENTRE


## The shared material is a cached resource: start every hall from a calm state and the room's one centre.
func _reset_room_material() -> void:
	var m := room_material()
	m.set_shader_parameter(&"room_vortex", VOID_CENTRE)
	m.set_shader_parameter(&"room_pull", 0.0)
	m.set_shader_parameter(&"room_spin", 0.0)
	m.set_shader_parameter(&"floor_radius", FIGHT_RADIUS)
	set_floor_lattice(LATTICE_DEFAULT)
	spin = 0.0


## Every mesh in the hall that wears the void glass.
func glass_meshes() -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	out.append_array(_big)
	out.append_array(pillars)
	for d: VoidDoor in doors:
		if d.arch:
			out.append(d.arch)
	return out


# --- building ---------------------------------------------------------------------------------------------------

func _build_hall() -> void:
	var world_node := get_node_or_null(^"World") as Node3D
	var glass := Node3D.new()
	glass.name = "Glass"
	world_node.add_child(glass)
	var half := Vector2(LENGTH * 0.5, WIDTH * 0.5)
	var body := StaticBody3D.new()
	body.name = "Collision"
	world_node.add_child(body)

	# the big surfaces
	# (all on the one room material: no per-mesh seed or vortex, the room is one space)
	_big.append(_glass_mesh(glass, "GlassFloor", VoidRoomGeometry.floor_ring(half, CORNER, 0.0), "room"))   # one continuous floor, middle included
	_big.append(_glass_mesh(glass, "GlassWallEast", VoidRoomGeometry.wall(half, CORNER, HEIGHT, -PI * 0.5, PI * 0.5), "room"))
	_big.append(_glass_mesh(glass, "GlassWallWest", VoidRoomGeometry.wall(half, CORNER, HEIGHT, PI * 0.5, PI * 1.5), "room"))
	_big.append(_glass_mesh(glass, "GlassCeiling", VoidRoomGeometry.ceiling(half, CORNER, HEIGHT, DOME), "room"))
	_big.append(_glass_mesh(glass, "GlassStep", VoidRoomGeometry.step(STEP_FROM_X, LENGTH * 0.5 - 0.15, 6.5, STEP_TIER), "room"))

	# collision: a flat floor, the two walls (one-sided triangle meshes, both sides solid), the step's two tiers
	_box_shape(body, "Floor", Vector3(0.0, -0.5, 0.0), Vector3(LENGTH + 4.0, 1.0, WIDTH + 4.0))
	for nm: String in ["GlassWallEast", "GlassWallWest"]:
		var mi := glass.get_node(NodePath(nm)) as MeshInstance3D
		var cs := CollisionShape3D.new()
		cs.name = nm + "Shape"
		var shape := mi.mesh.create_trimesh_shape() as ConcavePolygonShape3D
		shape.backface_collision = true
		cs.shape = shape
		body.add_child(cs)
	var step_len := LENGTH * 0.5 - 0.15 - STEP_FROM_X
	_box_shape(body, "StepLow", Vector3(STEP_FROM_X + step_len * 0.5, STEP_TIER * 0.5 - 0.15, 0.0), Vector3(step_len, STEP_TIER + 0.3, 13.0))
	var t2_len := step_len * 0.62
	_box_shape(body, "StepHigh", Vector3(LENGTH * 0.5 - 0.15 - t2_len * 0.5, STEP_TIER - 0.15, 0.0), Vector3(t2_len, STEP_TIER * 2.0 + 0.3, 13.0 * 0.62))

	# the fight area is marked with light, not a different material: a soft ring where the old stone disc ended
	# (the lattice under the glass is in the shader, `floor_lattice`), the boss step edged with the same light
	var light_col := Color(0.55, 0.78, 1.0)
	_light_band(world_node, "FightRing", VoidRoomGeometry.glow_ring(FIGHT_RADIUS, RING_HALF_W, 0.02, 96), light_col)
	var sx0 := STEP_FROM_X
	var sx1 := LENGTH * 0.5 - 0.15
	var hz := 6.5
	var t2x := sx0 + (sx1 - sx0) * 0.38
	var hz2 := hz * 0.62
	_light_band(world_node, "StepEdge1", VoidRoomGeometry.glow_strip(Vector3(sx0, STEP_TIER + 0.02, -hz), Vector3(sx0, STEP_TIER + 0.02, hz), STEP_EDGE_HALF_W, Vector3.RIGHT), Color(0.7, 0.55, 1.0))
	_light_band(world_node, "StepEdge2", VoidRoomGeometry.glow_strip(Vector3(t2x, STEP_TIER * 2.0 + 0.02, -hz2), Vector3(t2x, STEP_TIER * 2.0 + 0.02, hz2), STEP_EDGE_HALF_W, Vector3.RIGHT), Color(0.7, 0.55, 1.0))
	_contact = _build_contact_glow(world_node)

	# pillars: the two mid-wall ones cover the seams between the wall halves, four more stand in the corners
	var cx := LENGTH * 0.5 - CORNER
	var cz := WIDTH * 0.5 - CORNER
	var spots: Array = [
		[Vector2(0.0, -(WIDTH * 0.5 - 0.8)), "indigo", 601.0], [Vector2(0.0, WIDTH * 0.5 - 0.8), "indigo", 637.0],
		[Vector2(cx + cos(PI * 0.25) * (CORNER - 0.8), cz + sin(PI * 0.25) * (CORNER - 0.8)), "violet", 673.0],
		[Vector2(-(cx + cos(PI * 0.25) * (CORNER - 0.8)), -(cz + sin(PI * 0.25) * (CORNER - 0.8))), "violet", 709.0],
		[Vector2(-(cx + cos(PI * 0.25) * (CORNER - 0.8)), cz + sin(PI * 0.25) * (CORNER - 0.8)), "teal", 743.0],
		[Vector2(cx + cos(PI * 0.25) * (CORNER - 0.8), -(cz + sin(PI * 0.25) * (CORNER - 0.8))), "teal", 787.0],
	]
	var idx := 1
	for s: Array in spots:
		var at: Vector2 = s[0]
		var top := VoidRoomGeometry.ceiling_height(at.x, at.y, half, CORNER, HEIGHT, DOME)
		var pm := _glass_mesh(glass, "Pillar%d" % idx, VoidRoomGeometry.pillar(1.0, top + 0.2), str(s[1]))
		pm.position = Vector3(at.x, 0.0, at.y)
		var vp := VoidPull.new()
		vp.name = "VoidPull"
		vp.pattern_seed = int(s[2])
		vp.radius = 9.0
		vp.full_at = 1.8
		pm.add_child(vp)
		pillars.append(pm)
		var cs := CollisionShape3D.new()
		cs.name = "Pillar%dShape" % idx
		var cyl_shape := CylinderShape3D.new()
		cyl_shape.radius = 1.05
		cyl_shape.height = top
		cs.shape = cyl_shape
		cs.position = Vector3(at.x, top * 0.5, at.y)
		body.add_child(cs)
		idx += 1

	# the way out: the same glass door as in the hub, in the middle of the west wall, opening east
	var door := VoidDoor.new()
	door.name = "VoidDoorEntrance"
	door.target = "hub"
	door.spawn = "void_door"
	door.glass_material = _mats["indigo"] as Material
	door.pattern_seed = 811
	door.light_color = Color(0.5, 0.7, 1.0)
	world_node.add_child(door)
	door.position = Vector3(-LENGTH * 0.5 + 0.65, 0.0, 0.0)
	door.rotation_degrees = Vector3(0.0, 90.0, 0.0)
	doors.append(door)

	_build_lights(world_node)


func _build_lights(parent: Node3D) -> void:
	var spot := SpotLight3D.new()
	spot.name = "FightLight"
	spot.position = Vector3(0.0, 13.5, 0.0)
	spot.rotation_degrees = Vector3(-90.0, 0.0, 0.0)
	spot.light_color = Color(0.72, 0.82, 1.0)
	spot.light_energy = 5.0
	spot.spot_range = 30.0
	spot.spot_angle = 42.0
	spot.spot_angle_attenuation = 0.8
	spot.shadow_enabled = true
	spot.shadow_bias = 0.06
	parent.add_child(spot)
	var fill := OmniLight3D.new()
	fill.name = "FightFill"
	fill.position = Vector3(0.0, 8.0, 0.0)
	fill.light_color = Color(0.7, 0.8, 1.0)
	fill.light_energy = 1.4
	fill.omni_range = 22.0
	fill.shadow_enabled = false
	parent.add_child(fill)
	var glow := OmniLight3D.new()
	glow.name = "StepGlow"
	glow.position = Vector3(LENGTH * 0.5 - 3.5, 2.6, 0.0)
	glow.light_color = Color(0.7, 0.45, 1.0)
	glow.light_energy = 0.9
	glow.omni_range = 11.0
	parent.add_child(glow)
	var door_light := OmniLight3D.new()
	door_light.name = "EntranceGlow"
	door_light.position = Vector3(-LENGTH * 0.5 + 3.0, 2.8, 0.0)
	door_light.light_color = Color(0.55, 0.62, 1.0)
	door_light.light_energy = 0.7
	door_light.omni_range = 9.0
	parent.add_child(door_light)


func _glass_mesh(parent: Node3D, mesh_name: String, mesh: Mesh, mat_key: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = mesh_name
	mi.mesh = mesh
	mi.material_override = _mats[mat_key] as Material
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _box_shape(body: StaticBody3D, shape_name: String, at: Vector3, size: Vector3) -> void:
	var cs := CollisionShape3D.new()
	cs.name = shape_name
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	cs.position = at
	body.add_child(cs)


## A band of soft light (additive gradient, capped brightness, no depth write): the fight ring and the step edges.
func _light_band(parent: Node3D, band_name: String, mesh: Mesh, colour: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = band_name
	mi.mesh = mesh
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/materials/void_door_glow.gdshader") as Shader
	m.set_shader_parameter(&"glow_color", colour)
	m.set_shader_parameter(&"glow_cap", RING_CAP)
	m.set_shader_parameter(&"edge_u", 0.5)
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


## The soft contact glow under the player's feet: the dark glass shows no cast shadow, so a faint pool of light says
## "you are standing here". A flat disc that follows the player's x and z, a hair above the floor under them.
func _build_contact_glow(parent: Node3D) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "ContactGlow"
	mi.mesh = VoidRoomGeometry.glow_ring(CONTACT_RADIUS * 0.5, CONTACT_RADIUS * 0.5, 0.0, 24)
	var m := ShaderMaterial.new()
	m.shader = load("res://shaders/materials/void_door_glow.gdshader") as Shader
	m.set_shader_parameter(&"glow_color", Color(0.6, 0.8, 1.0))
	m.set_shader_parameter(&"glow_cap", CONTACT_CAP)
	m.set_shader_parameter(&"edge_u", 0.0)    # UV.x = 0 at the middle .. 1 at the rim: brightest underfoot, fading to nothing
	mi.material_override = m
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


func _toon(albedo: Color, emission: Color, energy: float) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = load("res://look/anima_toon/toon.gdshader") as Shader
	m.set_shader_parameter(&"albedo", albedo)
	if energy > 0.0:
		m.set_shader_parameter(&"emission", emission)
		m.set_shader_parameter(&"emission_energy", energy)
	return m


## A flat ring between two radii at height y, facing up.
func _annulus(r0: float, r1: float, y: float, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i in segs:
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		VoidRoomGeometry.quad(st, Vector3(cos(a0) * r0, y, sin(a0) * r0), Vector3(cos(a1) * r0, y, sin(a1) * r0),
				Vector3(cos(a1) * r1, y, sin(a1) * r1), Vector3(cos(a0) * r1, y, sin(a0) * r1), Vector3.UP)
	return st.commit()
