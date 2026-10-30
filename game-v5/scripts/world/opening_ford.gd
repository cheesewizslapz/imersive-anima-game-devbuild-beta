extends RefCounted
## Old Crown Ford and Dena's inn, STAND-IN greybox (first-playable S3, 2026-10-29). Ported from the layout of v4.3
## scripts/campaign/opening_ford.gd (inn footprint x -7..7, z -6..7, storey 3 m, gallery over x -7..-1 reached by a
## public stair, the bed upstairs at OPEN_INN_BED) without its asset dependencies: everything here is a labelled
## STANDIN_ primitive. Built at the canon 55:108-139 markers (opening_sites.gd, on the road strip).
## STANDIN_TOWN: the trading yard (a packed-earth disc), four giant local trees (very tall, broad trunks with high
## crowns: the canopy the arrival frames; no World Tree skyline), the wheel yard by OPEN_KETTA, the road-report post at
## OPEN_ELDA and the public bench at OPEN_PUBLIC_BENCH. STANDIN_INN: floor, walls with a door gap on the yard side,
## gallery floor, stair ramp (26.6 deg, under the player's 43 deg floor limit), roof, supper table and the bed.
## Floors, walls, gallery and stair have collision; trees and props do not (never block the path).
## NPCs (Ketta, Elda, Dena) are created by opening_mq02.gd, which owns what they say.

const StandIn := preload("res://scripts/world/standin_actor.gd")
const INN_X := Vector2(-7.0, 7.0)
const INN_Z := Vector2(-6.0, 7.0)
const STOREY := 3.0
const WALL_H := 6.2
const GALLERY_X := -1.0
const WALL_T := 0.3
const DOOR_HALF := 1.5
const TREE_SPOTS := [Vector2(-22, -14), Vector2(20, -18), Vector2(-18, 20), Vector2(26, 14)]

var host: Node = null
var sites: RefCounted = null
var town: Node3D = null
var inn: Node3D = null
var floor_y: float = 0.0


func build(p_host: Node, p_sites: RefCounted) -> RefCounted:
	host = p_host
	sites = p_sites
	_town()
	_inn()
	return self


func _static_box(parent: Node3D, nm: String, size: Vector3, at: Vector3, colour: Color, collide: bool = true) -> Node3D:
	var root := StandIn.box(nm, "", size, colour)
	root.get_node("STANDIN_Label").queue_free()
	root.position = at - Vector3(0, size.y, 0)   ## at = top centre
	parent.add_child(root)
	if collide:
		var body := StaticBody3D.new()
		body.name = "Collision"
		var col := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		col.shape = sh
		col.position = Vector3(0, size.y * 0.5, 0)
		body.add_child(col)
		root.add_child(body)
	return root


func _town() -> void:
	var c: Vector3 = sites.call("pos", "SITE_OPEN_TOWN")
	town = Node3D.new()
	town.name = "STANDIN_TOWN"
	host.world.add_child(town)
	var yard := StandIn.ring(22.0, Color(0.36, 0.3, 0.22, 0.85))
	yard.name = "STANDIN_TradingYard"
	yard.position = c + Vector3(0, 0.06, 0)
	town.add_child(yard)
	StandIn.label(yard, "Old Crown Ford trading yard", 3.0)
	for s: Vector2 in TREE_SPOTS:
		var x := c.x + s.x
		var z := c.z + s.y
		var tree := Node3D.new()
		tree.name = "STANDIN_GiantTree"
		tree.position = Vector3(x, float(sites.call("ground", x, z)) - 0.5, z)
		town.add_child(tree)
		var trunk := CylinderMesh.new()
		trunk.top_radius = 1.6
		trunk.bottom_radius = 2.6
		trunk.height = 42.0
		StandIn._part(tree, trunk, Vector3(0, 21, 0), Color(0.3, 0.24, 0.18), "Trunk")
		var crown := SphereMesh.new()
		crown.radius = 13.0
		crown.height = 12.0
		StandIn._part(tree, crown, Vector3(0, 44, 0), Color(0.18, 0.26, 0.16), "Crown")
		StandIn.label(tree, "giant local tree", 6.0)
	var k: Vector3 = sites.call("pos", "OPEN_KETTA")
	var wheel := StandIn.box("WheelYard", "wheel yard", Vector3(1.4, 0.3, 1.4), Color(0.33, 0.27, 0.2))
	wheel.position = k + Vector3(-1.5, 0, -1.5)
	town.add_child(wheel)
	var e: Vector3 = sites.call("pos", "OPEN_ELDA")
	var post := StandIn.box("RoadReportPost", "road-report post", Vector3(0.25, 2.0, 0.25), Color(0.3, 0.25, 0.18))
	post.position = e + Vector3(1.2, 0, -0.6)
	town.add_child(post)
	var b: Vector3 = sites.call("pos", "OPEN_PUBLIC_BENCH")
	var bench := StandIn.box("PublicBench", "public work bench", Vector3(2.2, 0.9, 0.8), Color(0.38, 0.3, 0.2))
	bench.position = b
	town.add_child(bench)


func _inn() -> void:
	var r: Vector3 = sites.call("pos", "SITE_OPEN_INN")
	floor_y = r.y
	inn = Node3D.new()
	inn.name = "STANDIN_INN"
	inn.position = Vector3(r.x, 0, r.z)
	host.world.add_child(inn)
	var w := INN_X.y - INN_X.x
	var d := INN_Z.y - INN_Z.x
	var cx := (INN_X.x + INN_X.y) * 0.5
	var cz := (INN_Z.x + INN_Z.y) * 0.5
	var wood := Color(0.36, 0.28, 0.2)
	var dark := Color(0.27, 0.21, 0.15)
	# Floor slab down into the ground so no terrain pokes through.
	_static_box(inn, "InnFloor", Vector3(w, 3.0, d), Vector3(cx, floor_y, cz), dark)
	# Walls: back (-z), west, east, and the yard side (-x faces the town) with a door gap.
	_static_box(inn, "InnWallBack", Vector3(w, WALL_H, WALL_T), Vector3(cx, floor_y + WALL_H, INN_Z.x), wood)
	_static_box(inn, "InnWallFront", Vector3(w, WALL_H, WALL_T), Vector3(cx, floor_y + WALL_H, INN_Z.y), wood)
	_static_box(inn, "InnWallEast", Vector3(WALL_T, WALL_H, d), Vector3(INN_X.y, floor_y + WALL_H, cz), wood)
	var seg := (d * 0.5 - DOOR_HALF)
	_static_box(inn, "InnWallWestA", Vector3(WALL_T, WALL_H, seg), Vector3(INN_X.x, floor_y + WALL_H, INN_Z.x + seg * 0.5), wood)
	_static_box(inn, "InnWallWestB", Vector3(WALL_T, WALL_H, seg), Vector3(INN_X.x, floor_y + WALL_H, INN_Z.y - seg * 0.5), wood)
	_static_box(inn, "InnLintel", Vector3(WALL_T, WALL_H - 2.6, DOOR_HALF * 2), Vector3(INN_X.x, floor_y + WALL_H, cz), wood)
	# Gallery (upper floor) over x -7..-1 and the stair ramp up to it along x from +5 down to -1.
	_static_box(inn, "InnGallery", Vector3(GALLERY_X - INN_X.x, 0.25, d), Vector3((INN_X.x + GALLERY_X) * 0.5, floor_y + STOREY, cz), dark)
	# Tyler's play 2026-10-29: the old ramp stopped 0.27 m under the gallery and the player cannot jump, so the bed
	# was unreachable. The ramp's top surface now meets the gallery top at x -1 and is flush with the floor at x +5.3.
	var ramp := _static_box(inn, "InnStair", Vector3(7.4, 0.25, 1.8), Vector3(0, 0, 0), dark)
	ramp.position = Vector3(2.0, floor_y + STOREY * 0.5 + 0.125 - 0.125 / cos(atan2(STOREY, 6.0)), INN_Z.x + 1.4)
	ramp.rotation.z = -atan2(STOREY, 6.0)   ## high end at the gallery (x -1), low end on the floor (x 5)
	var roof := _static_box(inn, "InnRoof", Vector3(w + 1.0, 0.4, d + 1.0), Vector3(cx, floor_y + WALL_H + 0.4, cz), Color(0.22, 0.17, 0.13), false)
	StandIn.label(roof, "Dena's inn", 1.2)
	var t: Vector3 = sites.call("pos", "OPEN_INN_TABLE")
	var table := StandIn.box("InnTable", "supper table", Vector3(2.0, 0.8, 1.0), wood)
	table.position = t
	host.world.add_child(table)
	var bed: Vector3 = sites.call("pos", "OPEN_INN_BED")
	var bedbox := StandIn.box("InnBed", "bed", Vector3(1.0, 0.5, 2.0), Color(0.42, 0.36, 0.3))
	bedbox.position = bed
	host.world.add_child(bedbox)


## True when p stands inside the inn footprint (any storey).
func in_inn(p: Vector3) -> bool:
	var r: Vector3 = sites.call("pos", "SITE_OPEN_INN")
	var d := p - r
	return d.x >= INN_X.x and d.x <= INN_X.y and d.z >= INN_Z.x and d.z <= INN_Z.y
