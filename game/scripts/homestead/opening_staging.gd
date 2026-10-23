extends Node3D
## Opening staging (build-1-40 C1, 2026-10-20, PROVISIONAL greybox). The chapter 55 "Local staging" objects of the
## woodland part of the opening, at their canon terrain_fit survey positions (res://data/canon/terrain_fit.json via
## QuestRunner.site_position), as labelled greybox props with campaign interactables (scripts/campaign/interaction.gd):
##   home   OPEN_PACK, OPEN_KEEPSAKE_SHELF, OPEN_HOME_TABLE, OPEN_HOME_GATE (the garden gate, posts and fence runs)
##   trail  OPEN_CAMP_WATER (a small spring), OPEN_CAMP_SHELTER (the route marker to the sheltered camp)
##   camp   OPEN_CAMP_FIRE (hearth), OPEN_CAMP_SUPPLIES (pack and packed-meal cache), a tent, OPEN_CLASH_SAFE (a roofed
##          rock shelter whose interior safe box is 4 x 3 x 4 m), the dawn damage look
##   road   OPEN_CARGO_A/B/C (lamp crate, food parcel, fittings bundle), the wagon bay markers A and B
## Made by the homestead module (scripts/homestead/homestead_site.gd) and added to the hub beside it as "OpeningStaging"
## (it builds itself in _ready from `home_floor`); top_level, so every position here is a world position. Nothing here keeps story state: every use goes to the opening director
## (scripts/campaign/opening_director.gd, `director`), which decides what the press means for the active beat.
## Every prop is a stand-in (STAND-IN label on the larger ones); no outside asset is used.

const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
## PROVISIONAL default kinds; the director switches fire/supplies per active record.
const OBJECTS := {
	"OPEN_PACK": ["interact", "The half-ready travel pack"],
	"OPEN_KEEPSAKE_SHELF": ["choose", "Keepsake shelf"],
	"OPEN_HOME_TABLE": ["custom", "Family breakfast table"],
	"OPEN_HOME_GATE": ["custom", "Garden gate"],
	"OPEN_CAMP_WATER": ["interact", "Spring water"],
	"OPEN_CAMP_SHELTER": ["interact", "Shelter route marker"],
	"OPEN_CAMP_FIRE": ["choose", "Camp hearth"],
	"OPEN_CAMP_SUPPLIES": ["choose", "Supplies and packed-meal cache"],
	"OPEN_CARGO_A": ["collect", "Lamp stock crate"],
	"OPEN_CARGO_B": ["collect", "Sealed food parcel"],
	"OPEN_CARGO_C": ["collect", "Workshop fittings bundle"],
}
## Interior safe box of the clash shelter (canon: 4 by 3 by 4 m).
const SAFE_BOX := Vector3(4.0, 3.0, 4.0)

## The opening director (set by whoever builds both).
var director: Node = null
## id -> Interactable
var uses: Dictionary = {}
## id -> world position of the canon marker (on the floor or the ground)
var spots: Dictionary = {}
var gate_leaves: Array[Node3D] = []
var gate_open: bool = false
var shelter_centre: Vector3 = Vector3.ZERO
var built: bool = false
## The house's finished floor (set before add_child; _ready builds from it).
var home_floor: float = NAN
var _home_floor: float = NAN
var _mats: Dictionary = {}
var _tent: Node3D = null
var _damage: Node3D = null
var _cargo_props: Dictionary = {}


func _ready() -> void:
	name = "OpeningStaging"
	top_level = true
	global_transform = Transform3D.IDENTITY
	if is_finite(home_floor):
		build(home_floor)


## Builds everything (call once, after the homestead floor exists). home_floor_y: the house's finished floor.
func build(home_floor_y: float) -> void:
	if built:
		return
	built = true
	_home_floor = home_floor_y
	_home()
	_trail()
	_camp()
	_road()


# --- positions -----------------------------------------------------------------------------------------------------

## Canon survey position of a marker (terrain_fit), or null.
func canon_pos(id: String) -> Variant:
	var qr := get_node_or_null(^"/root/QuestRunner")
	return qr.call("site_position", id) if qr else null


## Ground height at (x, z): Terrain3D, else the survey height.
func ground(x: float, z: float, fallback: float) -> float:
	var t := RouteFollower.terrain_y(self, x, z)
	return t if is_finite(t) else fallback


func _spot(id: String, indoors: bool) -> Vector3:
	var p: Variant = canon_pos(id)
	var v: Vector3 = p if p is Vector3 else Vector3.ZERO
	v.y = _home_floor if indoors and is_finite(_home_floor) else ground(v.x, v.z, v.y)
	spots[id] = v
	return v


# --- building helpers ----------------------------------------------------------------------------------------------

func _mat(key: String, c: Color, emit: float = 0.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	_mats[key] = m
	return m


func _box(parent: Node3D, pos: Vector3, size: Vector3, mat: Material, collide: bool = false, nm: String = "Box", yaw: float = 0.0) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.position = pos
	mi.rotation.y = yaw
	parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		body.name = nm + "Body"
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)
	return mi


func _cyl(parent: Node3D, pos: Vector3, r: float, h: float, mat: Material, nm: String = "Cyl", collide: bool = false) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var cm := CylinderMesh.new()
	cm.top_radius = r
	cm.bottom_radius = r
	cm.height = h
	cm.radial_segments = 12
	mi.mesh = cm
	mi.material_override = mat
	mi.position = pos
	parent.add_child(mi)
	if collide:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		var sh := CylinderShape3D.new()
		sh.radius = r
		sh.height = h
		cs.shape = sh
		body.add_child(cs)
		mi.add_child(body)
	return mi


static func label(parent: Node3D, text: String, h: float, colour: Color = Color(1.0, 0.85, 0.2)) -> Label3D:
	var l := Label3D.new()
	l.name = "StandInLabel"
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.004
	l.font_size = 36
	l.outline_size = 10
	l.modulate = colour
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.visibility_range_end = 30.0
	l.position = Vector3(0, h, 0)
	parent.add_child(l)
	return l


func _holder(id: String, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = "Stage_" + id
	add_child(n)
	n.global_position = at
	return n


## The campaign interactable for a canon object; every press goes to the director.
func _use(id: String, holder: Node3D, h: float) -> Node3D:
	var spec: Array = OBJECTS.get(id, ["interact", id])
	var it: Node3D = InteractionScript.Interactable.new(id, str(spec[0]), str(spec[1]))
	it.position = Vector3(0, h, 0)
	it.set("on_use", func(p: Node3D) -> void: _pressed(id, p))
	it.set_meta(&"campaign_owned", true)
	holder.add_child(it)
	uses[id] = it
	return it


func _pressed(id: String, p: Node3D) -> void:
	if director != null and is_instance_valid(director) and director.has_method("use"):
		director.call("use", id, p)


# --- home ----------------------------------------------------------------------------------------------------------

func _home() -> void:
	var wood := _mat("wood", Color(0.52, 0.36, 0.22))
	var cloth := _mat("cloth", Color(0.42, 0.5, 0.32))
	var paper := _mat("paper", Color(0.93, 0.9, 0.8))
	var brass := _mat("brass", Color(0.78, 0.6, 0.25))
	# the half-ready pack: a canvas bag with a rolled blanket, on the floor
	var pk := _holder("OPEN_PACK", _spot("OPEN_PACK", true))
	_box(pk, Vector3(0, 0.3, 0), Vector3(0.5, 0.6, 0.34), cloth, false, "PackBody")
	var roll := _cyl(pk, Vector3(0, 0.66, 0), 0.12, 0.62, _mat("blanket", Color(0.62, 0.3, 0.22)), "Bedroll")
	roll.rotation.z = PI * 0.5
	_use("OPEN_PACK", pk, 0.5)
	# the keepsake shelf: a low stand with the letter, the small tool and the family token
	var sh := _holder("OPEN_KEEPSAKE_SHELF", _spot("OPEN_KEEPSAKE_SHELF", true))
	_box(sh, Vector3(0, 0.45, 0), Vector3(0.9, 0.06, 0.34), wood, false, "ShelfBoard")
	for x: float in [-0.42, 0.42]:
		_box(sh, Vector3(x, 0.22, 0), Vector3(0.06, 0.45, 0.3), wood, false, "ShelfLeg")
	_box(sh, Vector3(-0.25, 0.5, 0), Vector3(0.22, 0.02, 0.15), paper, false, "KeepsakeLetter")
	var tool := _cyl(sh, Vector3(0.02, 0.51, 0), 0.025, 0.24, wood, "KeepsakeTool")
	tool.rotation.z = PI * 0.5
	_cyl(sh, Vector3(0.28, 0.5, 0), 0.06, 0.02, brass, "KeepsakeToken")
	_use("OPEN_KEEPSAKE_SHELF", sh, 0.6)
	# the breakfast spot: a tray with three bowls (the pilot's dining table stays where the family stands)
	var tb := _holder("OPEN_HOME_TABLE", _spot("OPEN_HOME_TABLE", true))
	_box(tb, Vector3(0, 0.25, 0), Vector3(0.7, 0.5, 0.5), wood, false, "BreakfastStool")
	for i: int in 3:
		_cyl(tb, Vector3(-0.2 + 0.2 * i, 0.53, 0), 0.07, 0.06, _mat("bowl", Color(0.85, 0.8, 0.7)), "Bowl")
	_use("OPEN_HOME_TABLE", tb, 0.6)
	_gate()


func _gate() -> void:
	var at := _spot("OPEN_HOME_GATE", false)
	var g := _holder("OPEN_HOME_GATE", at)
	var wood := _mat("gatewood", Color(0.46, 0.32, 0.2))
	var half := 1.5
	for s: float in [-1.0, 1.0]:
		var px := at.x + s * half
		var py := ground(px, at.z, at.y)
		_box(g, Vector3(s * half, py - at.y + 0.8, 0), Vector3(0.18, 1.6, 0.18), wood, true, "GatePost")
		# the leaf: hinged on its post, swings outward (towards the trail) when the family has said goodbye
		var pivot := Node3D.new()
		pivot.name = "GateLeaf"
		pivot.position = Vector3(s * (half - 0.1), py - at.y + 0.15, 0)
		g.add_child(pivot)
		for j: int in 4:
			_box(pivot, Vector3(-s * (0.1 + 0.36 * j), 0.5, 0), Vector3(0.08, 1.0, 0.05), wood, false, "Picket")
		_box(pivot, Vector3(-s * 0.65, 0.3, 0), Vector3(1.3, 0.08, 0.06), wood, false, "Rail")
		_box(pivot, Vector3(-s * 0.65, 0.85, 0), Vector3(1.3, 0.08, 0.06), wood, false, "Rail")
		gate_leaves.append(pivot)
		# low fence runs from each post towards the pilot's garden fence (posts every ~1.3 m, one rail with collision)
		var to := Vector3(at.x + s * 5.6, 0.0, at.z - 0.9)
		var from := Vector3(px, 0.0, at.z)
		var n := 4
		for k: int in range(1, n + 1):
			var t := float(k) / float(n)
			var q := from.lerp(to, t)
			q.y = ground(q.x, q.z, at.y)
			_box(g, q - at + Vector3(0, 0.6, 0), Vector3(0.12, 1.2, 0.12), wood, true, "FencePost")
		var mid := from.lerp(to, 0.5)
		mid.y = ground(mid.x, mid.z, at.y)
		var seg := Vector2(to.x - from.x, to.z - from.z)
		_box(g, mid - at + Vector3(0, 0.75, 0), Vector3(seg.length(), 0.1, 0.06), wood, true, "FenceRail", -seg.angle())
	_use("OPEN_HOME_GATE", g, 1.0)


## Swings the garden gate open (or closed). Visual only; the gate never blocks the path.
func set_gate_open(on: bool) -> void:
	gate_open = on
	for i: int in gate_leaves.size():
		var leaf := gate_leaves[i]
		var s := -1.0 if i == 0 else 1.0
		leaf.rotation.y = (s * deg_to_rad(80.0)) if on else 0.0


# --- trail ---------------------------------------------------------------------------------------------------------

func _trail() -> void:
	var stone := _mat("stone", Color(0.5, 0.52, 0.5))
	var w := _holder("OPEN_CAMP_WATER", _spot("OPEN_CAMP_WATER", false))
	var pool := _cyl(w, Vector3(0, 0.04, 0), 1.1, 0.04, _mat("spring", Color(0.25, 0.45, 0.6, 0.75)), "SpringPool")
	pool.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	for i: int in 7:
		var a := TAU * float(i) / 7.0
		_box(w, Vector3(cos(a) * 1.3, 0.12, sin(a) * 1.3), Vector3(0.4, 0.25, 0.3), stone, false, "SpringStone", a)
	_use("OPEN_CAMP_WATER", w, 0.5)
	var m := _holder("OPEN_CAMP_SHELTER", _spot("OPEN_CAMP_SHELTER", false))
	var wood := _mat("signwood", Color(0.5, 0.36, 0.24))
	_box(m, Vector3(0, 0.8, 0), Vector3(0.14, 1.6, 0.14), wood, true, "MarkerPost")
	# the arrow board points at the camp shelter (the safe route the player will need at night)
	var target: Variant = canon_pos("OPEN_CLASH_SAFE")
	var yaw := 0.0
	if target is Vector3:
		var d := (target as Vector3) - m.global_position
		yaw = atan2(d.x, d.z)
	var arrow := _box(m, Vector3(0, 1.4, 0), Vector3(0.1, 0.25, 0.9), _mat("arrow", Color(0.85, 0.75, 0.45)), false, "ArrowBoard", yaw)
	arrow.position += Vector3(sin(yaw), 0, cos(yaw)) * 0.3
	label(m, "Shelter route", 2.0, Color(0.9, 0.95, 0.8))
	_use("OPEN_CAMP_SHELTER", m, 1.0)


# --- camp ----------------------------------------------------------------------------------------------------------

func _camp() -> void:
	var stone := _mat("stone", Color(0.5, 0.52, 0.5))
	var wood := _mat("logwood", Color(0.42, 0.3, 0.2))
	var f := _holder("OPEN_CAMP_FIRE", _spot("OPEN_CAMP_FIRE", false))
	for i: int in 8:
		var a := TAU * float(i) / 8.0
		_box(f, Vector3(cos(a) * 0.7, 0.1, sin(a) * 0.7), Vector3(0.28, 0.2, 0.22), stone, false, "HearthStone", a)
	for i: int in 3:
		var lg := _cyl(f, Vector3(0, 0.12, 0), 0.07, 0.8, wood, "FireLog")
		lg.rotation = Vector3(PI * 0.5, TAU * float(i) / 3.0, 0)
	var flame := MeshInstance3D.new()
	flame.name = "Flame"
	var cone := CylinderMesh.new()
	cone.top_radius = 0.0
	cone.bottom_radius = 0.28
	cone.height = 0.7
	flame.mesh = cone
	flame.material_override = _mat("flame", Color(1.0, 0.55, 0.15), 2.5)
	flame.position = Vector3(0, 0.45, 0)
	flame.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	f.add_child(flame)
	var fl := OmniLight3D.new()
	fl.name = "Firelight"
	fl.light_color = Color(1.0, 0.6, 0.3)
	fl.light_energy = 1.6
	fl.omni_range = 9.0
	fl.position = Vector3(0, 1.0, 0)
	f.add_child(fl)
	for i: int in 2:   # two log seats beside the hearth, off the shelter corridor
		var a := deg_to_rad(120.0 + 70.0 * i)
		var seat := _cyl(f, Vector3(cos(a) * 1.9, 0.2, sin(a) * 1.9), 0.2, 1.2, wood, "LogSeat")
		seat.rotation = Vector3(PI * 0.5, a, 0)
	_use("OPEN_CAMP_FIRE", f, 0.5)
	var s := _holder("OPEN_CAMP_SUPPLIES", _spot("OPEN_CAMP_SUPPLIES", false))
	_box(s, Vector3(0, 0.3, 0), Vector3(0.5, 0.6, 0.34), _mat("cloth", Color(0.42, 0.5, 0.32)), false, "OwnedPack")
	_box(s, Vector3(0.6, 0.18, 0.1), Vector3(0.45, 0.36, 0.35), _mat("cache", Color(0.55, 0.45, 0.3)), false, "PackedMealCache")
	label(s, "STAND-IN: supplies and packed-meal cache", 1.0)
	_use("OPEN_CAMP_SUPPLIES", s, 0.5)
	# a small tent behind the hearth (south-west, away from the corridor to the shelter)
	var fire: Vector3 = spots["OPEN_CAMP_FIRE"]
	var tp := Vector3(fire.x - 5.0, 0.0, fire.z + 4.0)
	tp.y = ground(tp.x, tp.z, fire.y)
	_tent = _holder("CampTent", tp)
	var canvas := _mat("tent", Color(0.7, 0.62, 0.45))
	for s2: float in [-1.0, 1.0]:
		var panel := _box(_tent, Vector3(s2 * 0.55, 0.65, 0), Vector3(0.05, 1.5, 2.2), canvas, false, "TentPanel")
		panel.rotation.z = s2 * deg_to_rad(38.0)
	_shelter()


## The roofed shelter: four posts, a heavy roof slab and two back walls (east and north), open towards the hearth.
func _shelter() -> void:
	var at := _spot("OPEN_CLASH_SAFE", false)
	var sh := _holder("OPEN_CLASH_SAFE", at)
	shelter_centre = at + Vector3(0, SAFE_BOX.y * 0.5, 0)
	var rock := _mat("shelterrock", Color(0.45, 0.43, 0.4))
	var hx := SAFE_BOX.x * 0.5 + 0.25
	var hz := SAFE_BOX.z * 0.5 + 0.25
	var low := INF
	for x: float in [-hx, hx]:
		for z: float in [-hz, hz]:
			low = minf(low, ground(at.x + x, at.z + z, at.y))
	var base := low - at.y - 0.3
	var roof_y := SAFE_BOX.y + 0.4
	for x: float in [-hx, hx]:
		for z: float in [-hz, hz]:
			var h := roof_y - base
			_box(sh, Vector3(x, base + h * 0.5, z), Vector3(0.45, h, 0.45), rock, true, "ShelterPillar")
	_box(sh, Vector3(0, roof_y + 0.25, 0), Vector3(hx * 2.0 + 0.8, 0.5, hz * 2.0 + 0.8), rock, true, "ShelterRoof")
	var wall_h := roof_y - base
	_box(sh, Vector3(hx, base + wall_h * 0.5, 0), Vector3(0.35, wall_h, hz * 2.0), rock, true, "ShelterWallEast")
	_box(sh, Vector3(0, base + wall_h * 0.5, -hz), Vector3(hx * 2.0, wall_h, 0.35), rock, true, "ShelterWallNorth")
	label(sh, "STAND-IN: rock shelter", roof_y + 1.0)


## The dawn look: the tent knocked flat and scattered branches (on), or the evening camp (off).
func set_camp_damaged(on: bool) -> void:
	if _tent != null:
		_tent.rotation = Vector3(deg_to_rad(70.0), 0.4, 0.0) if on else Vector3.ZERO
	if on and _damage == null:
		var fire: Vector3 = spots.get("OPEN_CAMP_FIRE", Vector3.ZERO)
		_damage = _holder("DawnDamage", fire)
		var bark := _mat("branch", Color(0.32, 0.24, 0.17))
		var rng := RandomNumberGenerator.new()
		rng.seed = 5501
		for i: int in 9:
			var a := rng.randf() * TAU
			var r := rng.randf_range(2.5, 7.0)
			var p := Vector3(cos(a) * r, 0.0, sin(a) * r)
			p.y = ground(fire.x + p.x, fire.z + p.z, fire.y) - fire.y + 0.15
			var b := _cyl(_damage, p, 0.09, rng.randf_range(1.2, 2.6), bark, "FallenBranch")
			b.rotation = Vector3(PI * 0.5, rng.randf() * TAU, 0)
	if _damage != null:
		_damage.visible = on


# --- road ----------------------------------------------------------------------------------------------------------

func _road() -> void:
	var crate := _mat("crate", Color(0.6, 0.45, 0.28))
	var mark := _mat("mark", Color(0.85, 0.2, 0.15))
	var a := _holder("OPEN_CARGO_A", _spot("OPEN_CARGO_A", false))
	_box(a, Vector3(0, 0.28, 0), Vector3(0.8, 0.56, 0.55), crate, false, "LampCrate")
	_cyl(a, Vector3(0.15, 0.62, 0), 0.08, 0.14, _mat("glass", Color(0.9, 0.85, 0.5, 0.7)), "LampGlass")
	_box(a, Vector3(0, 0.3, 0.28), Vector3(0.3, 0.2, 0.01), mark, false, "CargoMark")
	label(a, "STAND-IN: lamp stock (marked)", 1.1)
	_use("OPEN_CARGO_A", a, 0.5)
	var b := _holder("OPEN_CARGO_B", _spot("OPEN_CARGO_B", false))
	_box(b, Vector3(0, 0.22, 0), Vector3(0.6, 0.44, 0.45), _mat("parcel", Color(0.75, 0.68, 0.52)), false, "FoodParcel")
	_box(b, Vector3(0, 0.22, 0), Vector3(0.62, 0.06, 0.47), _mat("twine", Color(0.35, 0.25, 0.15)), false, "Twine")
	_box(b, Vector3(0, 0.25, 0.23), Vector3(0.25, 0.18, 0.01), mark, false, "CargoMark")
	label(b, "STAND-IN: food parcel (marked)", 1.0)
	_use("OPEN_CARGO_B", b, 0.5)
	var c := _holder("OPEN_CARGO_C", _spot("OPEN_CARGO_C", false))
	for i: int in 4:
		var rod := _cyl(c, Vector3(0, 0.12 + 0.1 * (i % 2), -0.15 + 0.1 * i), 0.05, 1.1, _mat("iron", Color(0.4, 0.4, 0.45)), "Fitting")
		rod.rotation.z = PI * 0.5
	_box(c, Vector3(0, 0.2, 0.3), Vector3(0.25, 0.18, 0.01), mark, false, "CargoMark")
	label(c, "STAND-IN: workshop fittings (marked)", 1.0)
	_use("OPEN_CARGO_C", c, 0.5)
	for id: String in ["OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C"]:
		_cargo_props[id] = get_node("Stage_" + id)
	for bay: String in ["OPEN_WAGON_BAY_A", "OPEN_WAGON_BAY_B"]:
		var bp := _spot(bay, false)
		var h := _holder(bay, bp)
		_box(h, Vector3(0, 0.02, 0), Vector3(6.0, 0.04, 4.0), _mat("gravel", Color(0.55, 0.5, 0.42)), false, "BayGravel")
		_box(h, Vector3(3.2, 0.9, -2.2), Vector3(0.14, 1.8, 0.14), _mat("signwood", Color(0.5, 0.36, 0.24)), true, "BayPost")
		_cyl(h, Vector3(3.2, 1.9, -2.2), 0.1, 0.2, _mat("bay_lamp", Color(1.0, 0.8, 0.4), 1.5), "BayLantern")
		label(h, "Wagon bay %s" % bay.right(1), 2.4, Color(0.9, 0.95, 0.8))


## Shows a cargo prop on the road (false once it is in quest escrow or aboard).
func set_cargo_visible(id: String, on: bool) -> void:
	var n := _cargo_props.get(id) as Node3D
	if n != null:
		n.visible = on


## True when a world point is inside the shelter's 4 x 3 x 4 m interior safe box.
func in_safe_box(p: Vector3) -> bool:
	var d := p - (shelter_centre - Vector3(0, SAFE_BOX.y * 0.5, 0))
	return absf(d.x) <= SAFE_BOX.x * 0.5 and absf(d.z) <= SAFE_BOX.z * 0.5 and d.y >= -1.0 and d.y <= SAFE_BOX.y
