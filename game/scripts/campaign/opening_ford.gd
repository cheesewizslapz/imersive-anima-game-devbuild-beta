extends Node3D
## Old Crown Ford arrival and Dena's inn, greybox (build-1-40 C1, 2026-10-20, PROVISIONAL). Just enough town for the
## opening beats OPEN15-OPEN17, built at the canon terrain_fit survey positions (res://data/canon/terrain_fit.json):
##   SITE_OPEN_TOWN  the trading yard: a packed-earth yard ringed by market stalls, the wheel yard (OPEN_KETTA), the
##                   road-report post (OPEN_ELDA) and the public bench (OPEN_PUBLIC_BENCH), framed by giant local trees
##                   (the hub's own "titan buttress" and "lantern twist" flora, unchanged materials) plus rocks and
##                   understory so the yard is enclosed rather than an open plain
##   SITE_OPEN_INN   Dena's inn: a two-storey timber hall, finished floor at the canon -25.982, an upper floor (gallery
##                   over the west half) at floor + 3 m reached by a public stair, the bed (OPEN_INN_BED) upstairs at the
##                   canon (-1027, -22.982, 1190), Dena (OPEN_DENA) and the supper table (OPEN_INN_TABLE) below
## Made by the opening director (scripts/campaign/opening_director.gd) as its child; top_level, world positions.
## Interactables: OPEN_INN_TABLE, OPEN_INN_BED and OPEN_PUBLIC_BENCH; every press goes to the director. NPCs are placed
## by scripts/campaign/npc_spawner.gd (Dena's station is "authored", so it snaps onto this inn floor).
## The full SET01 town (blocks, MQ03, the side quests) is task C2.

const InteractionScript := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const Staging := preload("res://scripts/homestead/opening_staging.gd")
const TREE_A := "res://assets/flora/tree_titan_buttress_a.glb"
const TREE_B := "res://assets/flora/tree_titan_buttress_b.glb"
const TREE_C := "res://assets/flora/tree_lantern_twist_a.glb"
const ROCK := "res://assets/flora/rock_medium_outcrop.glb"
const SHRUB := "res://assets/flora/shrub_jungle_green.glb"
const FERN := "res://assets/flora/fern_giant_green.glb"
## Inn frame (local, metres, relative to SITE_OPEN_INN at its finished floor): footprint x -7..7, z -6..7.
const INN_X := Vector2(-7.0, 7.0)
const INN_Z := Vector2(-6.0, 7.0)
const STOREY := 3.0
const WALL_H := 6.2
const GALLERY_X := -1.0   ## the upper floor covers x -7 .. -1
const OBJECTS := {
	"OPEN_INN_TABLE": ["custom", "Supper table"],
	"OPEN_INN_BED": ["rest", "The bed upstairs"],
	"OPEN_PUBLIC_BENCH": ["custom", "Public assembly bench"],
}

var director: Node = null
var uses: Dictionary = {}
var spots: Dictionary = {}
var inn_origin: Vector3 = Vector3.ZERO
var town_origin: Vector3 = Vector3.ZERO
var built: bool = false
var trees_placed: int = 0
var _mats: Dictionary = {}
var _scenes: Dictionary = {}


func _ready() -> void:
	name = "OpeningFord"
	top_level = true
	global_transform = Transform3D.IDENTITY


func canon_pos(id: String) -> Variant:
	var qr := get_node_or_null(^"/root/QuestRunner")
	return qr.call("site_position", id) if qr else null


func ground(x: float, z: float, fallback: float) -> float:
	var t := RouteFollower.terrain_y(self, x, z)
	return t if is_finite(t) else fallback


func build() -> void:
	if built:
		return
	built = true
	var t: Variant = canon_pos("SITE_OPEN_TOWN")
	var i: Variant = canon_pos("SITE_OPEN_INN")
	if not (t is Vector3) or not (i is Vector3):
		push_warning("opening_ford: no SITE_OPEN_TOWN / SITE_OPEN_INN in terrain_fit")
		return
	town_origin = t
	inn_origin = i   # y = the canon proposed finished floor (-25.982)
	_yard()
	_inn()


# --- helpers -------------------------------------------------------------------------------------------------------

func _mat(key: String, c: Color, emit: float = 0.0) -> StandardMaterial3D:
	if _mats.has(key):
		return _mats[key]
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.85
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


func _holder(nm: String, at: Vector3) -> Node3D:
	var n := Node3D.new()
	n.name = nm
	add_child(n)
	n.global_position = at
	return n


func _use(id: String, holder: Node3D, local: Vector3) -> Node3D:
	var spec: Array = OBJECTS.get(id, ["interact", id])
	var it: Node3D = InteractionScript.Interactable.new(id, str(spec[0]), str(spec[1]))
	it.position = local
	it.set("on_use", func(p: Node3D) -> void:
		if director != null and is_instance_valid(director) and director.has_method("use"):
			director.call("use", id, p))
	it.set_meta(&"campaign_owned", true)
	holder.add_child(it)
	uses[id] = it
	return it


## A flora model scaled so its height is about `height_m` (the hub's own models; their scale is unknown up front).
func _flora(path: String, at: Vector3, height_m: float, yaw: float) -> Node3D:
	if not _scenes.has(path):
		_scenes[path] = load(path) if ResourceLoader.exists(path) else null
	var ps := _scenes[path] as PackedScene
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	if n == null:
		return null
	add_child(n)
	var box := AABB()
	var first := true
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var bb := n.global_transform.affine_inverse() * m.global_transform * m.mesh.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	var s := height_m / box.size.y if not first and box.size.y > 0.01 else 1.0
	n.global_transform = Transform3D(Basis(Vector3.UP, yaw).scaled(Vector3(s, s, s)), at)
	return n


# --- the trading yard ----------------------------------------------------------------------------------------------

func _yard() -> void:
	var o := town_origin
	var yard := _holder("TradingYard", Vector3(o.x, ground(o.x, o.z, o.y), o.z))
	var earth := _mat("earth", Color(0.5, 0.42, 0.32))
	var plank := _mat("plank", Color(0.55, 0.4, 0.26))
	var awning := [_mat("awn_a", Color(0.75, 0.35, 0.25)), _mat("awn_b", Color(0.3, 0.5, 0.6)), _mat("awn_c", Color(0.8, 0.7, 0.35))]
	var pad := _box(yard, Vector3(0, -0.02, 0), Vector3(30.0, 0.06, 26.0), earth, false, "PackedEarthYard")
	pad.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# market stalls around the yard edge (north and south rows), each with a counter and an awning
	var stalls := [Vector3(-9, 0, -11), Vector3(-2, 0, -12), Vector3(6, 0, -11), Vector3(-10, 0, 11), Vector3(9, 0, 11)]
	for k: int in stalls.size():
		var sp: Vector3 = stalls[k]
		var wy := ground(o.x + sp.x, o.z + sp.z, o.y) - yard.global_position.y
		var st := Node3D.new()
		st.name = "MarketStall"
		st.position = Vector3(sp.x, wy, sp.z)
		yard.add_child(st)
		_box(st, Vector3(0, 0.5, 0), Vector3(3.2, 1.0, 1.0), plank, true, "StallCounter")
		for x: float in [-1.5, 1.5]:
			_box(st, Vector3(x, 1.25, -0.6), Vector3(0.12, 2.5, 0.12), plank, false, "StallPost")
		var aw := _box(st, Vector3(0, 2.45, -0.1), Vector3(3.6, 0.08, 1.8), awning[k % 3] as Material, false, "StallAwning")
		aw.rotation.x = deg_to_rad(-12.0 if sp.z < 0.0 else 12.0)
		st.rotation.y = 0.0 if sp.z < 0.0 else PI
	Staging.label(yard, "STAND-IN: Old Crown Ford trading yard (greybox)", 4.0)
	# the wheel yard where Ketta inspects the wagon wheel
	var kp: Variant = canon_pos("OPEN_KETTA")
	if kp is Vector3:
		var kv: Vector3 = kp
		var wheel := _holder("WheelYard", Vector3(kv.x + 1.5, ground(kv.x + 1.5, kv.z - 1.0, kv.y), kv.z - 1.0))
		var rim := MeshInstance3D.new()
		var tm := TorusMesh.new()
		tm.inner_radius = 0.48
		tm.outer_radius = 0.6
		rim.mesh = tm
		rim.material_override = plank
		rim.rotation.x = PI * 0.5
		rim.position = Vector3(0, 0.62, 0)
		wheel.add_child(rim)
		_box(wheel, Vector3(0.9, 0.4, 0), Vector3(1.0, 0.8, 0.8), plank, true, "WheelwrightBlock")
	# the road-report post where Elda takes the warning
	var ep: Variant = canon_pos("OPEN_ELDA")
	if ep is Vector3:
		var ev: Vector3 = ep
		var post := _holder("ReportPost", Vector3(ev.x + 1.2, ground(ev.x + 1.2, ev.z + 0.8, ev.y), ev.z + 0.8))
		_box(post, Vector3(0, 1.0, 0), Vector3(0.16, 2.0, 0.16), plank, true, "ReportPost")
		_box(post, Vector3(0, 1.6, 0.1), Vector3(0.9, 0.6, 0.04), _mat("notice", Color(0.9, 0.86, 0.72)), false, "NoticeBoard")
	# the public bench (optional crafting; the real station is B9's; this one explains it)
	var bp: Variant = canon_pos("OPEN_PUBLIC_BENCH")
	if bp is Vector3:
		var bv: Vector3 = bp
		bv.y = ground(bv.x, bv.z, bv.y)
		spots["OPEN_PUBLIC_BENCH"] = bv
		var bench := _holder("PublicBench", bv)
		_box(bench, Vector3(0, 0.85, 0), Vector3(2.2, 0.12, 0.9), plank, true, "BenchTop")
		for x: float in [-1.0, 1.0]:
			_box(bench, Vector3(x, 0.42, 0), Vector3(0.12, 0.84, 0.8), plank, false, "BenchLeg")
		Staging.label(bench, "STAND-IN: public bench", 1.6)
		_use("OPEN_PUBLIC_BENCH", bench, Vector3(0, 0.9, 0))
	# enclosure: giant local trees and rocks on a ring around yard and inn (gaps left for the road from the wagon bay
	# (west) and the inn door (east)); understory between them
	var ring := [[-20.0, -16.0, TREE_A, 30.0], [-6.0, -21.0, TREE_B, 26.0], [12.0, -19.0, TREE_A, 32.0], [22.0, -6.0, TREE_C, 16.0],
		[21.0, 14.0, TREE_B, 28.0], [4.0, 20.0, TREE_A, 30.0], [-14.0, 18.0, TREE_C, 15.0], [-24.0, 6.0, TREE_B, 24.0],
		[-16.0, -9.0, ROCK, 4.0], [16.0, 9.0, ROCK, 3.5], [-4.0, 16.0, ROCK, 3.0], [8.0, -16.0, SHRUB, 2.5], [-12.0, 14.0, SHRUB, 2.2],
		[18.0, -14.0, FERN, 3.0], [-20.0, 12.0, FERN, 2.8], [0.0, -17.0, FERN, 2.6]]
	for r: Array in ring:
		var x := o.x + float(r[0])
		var z := o.z + float(r[1])
		var n := _flora(str(r[2]), Vector3(x, ground(x, z, o.y) - 0.2, z), float(r[3]), float(trees_placed) * 1.7)
		if n != null:
			trees_placed += 1


# --- Dena's inn ----------------------------------------------------------------------------------------------------

func _inn() -> void:
	var o := inn_origin
	var inn := _holder("DenaInn", o)
	var timber := _mat("timber", Color(0.5, 0.36, 0.24))
	var floor_m := _mat("innfloor", Color(0.6, 0.46, 0.3))
	var stone := _mat("plinth", Color(0.48, 0.47, 0.45))
	var roof := _mat("innroof", Color(0.38, 0.22, 0.16))
	var w := INN_X.y - INN_X.x
	var d := INN_Z.y - INN_Z.x
	var cx := (INN_X.x + INN_X.y) * 0.5
	var cz := (INN_Z.x + INN_Z.y) * 0.5
	# a stone plinth down to the lowest ground under the footprint, the ground floor on top of it
	var low := INF
	for x: float in [INN_X.x, INN_X.y]:
		for z: float in [INN_Z.x, INN_Z.y]:
			low = minf(low, ground(o.x + x, o.z + z, o.y - 1.0))
	var depth := maxf(o.y - low + 0.5, 0.6)
	_box(inn, Vector3(cx, -depth * 0.5 - 0.05, cz), Vector3(w + 0.6, depth, d + 0.6), stone, true, "InnPlinth")
	_box(inn, Vector3(cx, -0.05, cz), Vector3(w, 0.1, d), floor_m, true, "InnGroundFloor")
	# walls: east, north and south full; west wall with the door (2.2 m wide, 2.6 m high) facing the trading yard
	var wt := 0.25
	_box(inn, Vector3(INN_X.y, WALL_H * 0.5, cz), Vector3(wt, WALL_H, d), timber, true, "InnWallEast")
	_box(inn, Vector3(cx, WALL_H * 0.5, INN_Z.x), Vector3(w, WALL_H, wt), timber, true, "InnWallNorth")
	_box(inn, Vector3(cx, WALL_H * 0.5, INN_Z.y), Vector3(w, WALL_H, wt), timber, true, "InnWallSouth")
	var door_z := 3.5
	var door_w := 2.2
	var door_h := 2.6
	var left := (door_z - door_w * 0.5) - INN_Z.x
	var right := INN_Z.y - (door_z + door_w * 0.5)
	_box(inn, Vector3(INN_X.x, WALL_H * 0.5, INN_Z.x + left * 0.5), Vector3(wt, WALL_H, left), timber, true, "InnWallWest")
	_box(inn, Vector3(INN_X.x, WALL_H * 0.5, INN_Z.y - right * 0.5), Vector3(wt, WALL_H, right), timber, true, "InnWallWest")
	_box(inn, Vector3(INN_X.x, door_h + (WALL_H - door_h) * 0.5, door_z), Vector3(wt, WALL_H - door_h, door_w), timber, true, "InnDoorHeader")
	# a ramp from the door sill down to the yard ground
	var gy := ground(o.x + INN_X.x - 2.5, o.z + door_z, o.y - 1.0)
	var ramp := StaticBody3D.new()
	ramp.name = "InnDoorRamp"
	var rcs := CollisionShape3D.new()
	var conv := ConvexPolygonShape3D.new()
	var pts := PackedVector3Array()
	for z: float in [door_z - 1.2, door_z + 1.2]:
		pts.append(Vector3(INN_X.x, -0.02, z))
		pts.append(Vector3(INN_X.x, -depth, z))
		pts.append(Vector3(INN_X.x - 2.8, gy - o.y - 0.05, z))
		pts.append(Vector3(INN_X.x - 2.8, -depth, z))
	conv.points = pts
	rcs.shape = conv
	ramp.add_child(rcs)
	inn.add_child(ramp)
	var rm := MeshInstance3D.new()
	rm.name = "InnDoorRampMesh"
	var am := ArrayMesh.new()
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var a0 := Vector3(INN_X.x, -0.02, door_z - 1.2)
	var a1 := Vector3(INN_X.x, -0.02, door_z + 1.2)
	var b0 := Vector3(INN_X.x - 2.8, gy - o.y - 0.05, door_z - 1.2)
	var b1 := Vector3(INN_X.x - 2.8, gy - o.y - 0.05, door_z + 1.2)
	for v: Vector3 in [a0, b0, a1, a1, b0, b1]:
		st.add_vertex(v)
	st.generate_normals()
	st.commit(am)
	rm.mesh = am
	rm.material_override = stone
	inn.add_child(rm)
	# the upper floor: a gallery over the west half at floor + 3 m (top face exactly at +3.0), with a rail on its edge
	var gw := GALLERY_X - INN_X.x
	_box(inn, Vector3(INN_X.x + gw * 0.5, STOREY - 0.1, cz), Vector3(gw, 0.2, d), floor_m, true, "InnUpperFloor")
	_box(inn, Vector3(GALLERY_X, STOREY + 0.5, cz + 1.2), Vector3(0.1, 1.0, d - 2.4), timber, true, "GalleryRail")
	for z: float in [-3.5, 2.0, INN_Z.y - 0.4]:   # none on the stair landing (z -6 .. -3.6)
		_box(inn, Vector3(GALLERY_X, STOREY * 0.5, z), Vector3(0.3, STOREY, 0.3), timber, true, "GalleryPost")
	# the public stair along the north wall: from the hall floor at x = +4.6 up to the gallery edge at x = -1
	var run := 5.6
	var rise := STOREY
	var sx0 := GALLERY_X + run
	var sz := INN_Z.x + 0.85
	var stair := StaticBody3D.new()
	stair.name = "InnStair"
	var scs := CollisionShape3D.new()
	var sconv := ConvexPolygonShape3D.new()
	var sp := PackedVector3Array()
	for z: float in [sz - 0.7, sz + 0.7]:
		sp.append(Vector3(sx0, 0.0, z))
		sp.append(Vector3(GALLERY_X, rise, z))
		sp.append(Vector3(GALLERY_X, 0.0, z))
	sconv.points = sp
	scs.shape = sconv
	stair.add_child(scs)
	inn.add_child(stair)
	var steps := 14
	for k: int in steps:
		var t := (float(k) + 0.5) / float(steps)
		_box(inn, Vector3(sx0 - run * t, rise * t - rise / float(steps) * 0.5, sz), Vector3(run / float(steps) + 0.02, rise / float(steps), 1.4), timber, false, "Step")
	Staging.label(inn, "STAND-IN: Dena's inn (greybox)", WALL_H + 3.0)
	# roof: two sloped slabs over the hall
	for s: float in [-1.0, 1.0]:
		var slab := _box(inn, Vector3(cx, WALL_H + 1.2, cz + s * d * 0.25), Vector3(w + 1.2, 0.25, d * 0.56), roof, true, "InnRoof")
		slab.rotation.x = s * deg_to_rad(-24.0)
	# the hall: Dena's counter behind her, the supper table, warm light on both floors
	_box(inn, Vector3(1.6, 0.55, 0.0), Vector3(0.7, 1.1, 3.2), timber, true, "DenaCounter")
	var tp: Variant = canon_pos("OPEN_INN_TABLE")
	var tv: Vector3 = (tp as Vector3) - o if tp is Vector3 else Vector3(3, 0, 2)
	tv.y = 0.0
	spots["OPEN_INN_TABLE"] = o + tv
	var table := _box(inn, tv + Vector3(0, 0.38, 0), Vector3(1.8, 0.08, 1.0), timber, true, "SupperTable")
	for x: float in [-0.75, 0.75]:
		for z: float in [-0.4, 0.4]:
			_box(table, Vector3(x, -0.2, z), Vector3(0.08, 0.38, 0.08), timber, false, "TableLeg")
	for z: float in [-0.9, 0.9]:
		_box(inn, tv + Vector3(0, 0.22, z), Vector3(1.8, 0.08, 0.35), timber, false, "SupperBench")
	_use("OPEN_INN_TABLE", inn, tv + Vector3(0, 0.6, 0))
	var bedp: Variant = canon_pos("OPEN_INN_BED")
	var bv: Vector3 = (bedp as Vector3) - o if bedp is Vector3 else Vector3(-3, STOREY, 2)
	bv.y = STOREY
	spots["OPEN_INN_BED"] = o + bv
	_box(inn, bv + Vector3(0, 0.25, 0), Vector3(1.0, 0.5, 2.1), _mat("bed", Color(0.7, 0.66, 0.58)), true, "InnBed")
	_box(inn, bv + Vector3(0, 0.55, -0.85), Vector3(0.8, 0.14, 0.35), _mat("pillow", Color(0.92, 0.9, 0.85)), false, "Pillow")
	_use("OPEN_INN_BED", inn, bv + Vector3(0, 0.6, 0))
	for lp: Vector3 in [Vector3(2.5, 2.4, 2.0), Vector3(-4.0, STOREY + 2.2, 2.0), Vector3(-4.0, 2.2, -3.0)]:
		var l := OmniLight3D.new()
		l.name = "InnLamp"
		l.light_color = Color(1.0, 0.68, 0.38)
		l.light_energy = 1.4
		l.omni_range = 8.0
		l.position = lp
		inn.add_child(l)
		l.add_to_group(&"lamps")


## World position of the inn's upper floor top at the bed (tests read it).
func upper_floor_y() -> float:
	return inn_origin.y + STOREY
