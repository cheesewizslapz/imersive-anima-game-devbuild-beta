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
	town = Node3D.new()
	town.name = "STANDIN_TOWN"
	host.world.add_child(town)
	load("res://scripts/world/camp_ford_art.gd").new().setup(host, sites).ford(town)
	var b: Vector3 = sites.call("pos", "OPEN_PUBLIC_BENCH")
	var art = load("res://scripts/world/camp_ford_art.gd").new().setup(host, sites)
	var bench: Node3D = art.ford_prop(town, "painted_wooden_bench", b, 2.0)
	bench.name = "PublicBench"



func _entry_ground(site: Vector3) -> void:
	# A graded earth patch joins the street to the first tread without a stone slab.
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for ix in range(13):
		var x := -8.0 + ix * 0.225
		for iz in range(13):
			var z := -1.65 + iz * 0.25
			var ground: float = sites.call("ground", site.x + x, site.z + z)
			var along := smoothstep(-8.0, -5.3, x)
			var across := 1.0 - smoothstep(0.65, 1.5, absf(z + 0.15))
			var y := lerpf(ground + 0.015, maxf(ground + 0.015, site.y + 0.02), along * across)
			st.set_uv(Vector2(x, z) / 2.0)
			st.add_vertex(Vector3(site.x + x, y, site.z + z))
	for ix in range(12):
		for iz in range(12):
			var a := ix * 13 + iz
			for index in [a, a + 1, a + 13, a + 1, a + 14, a + 13]: st.add_index(index)
	st.generate_normals()
	var patch := MeshInstance3D.new()
	patch.name = "GradedEarthApproach"
	patch.mesh = st.commit()
	# Match the road strip's world-space ground shader so the graded earth
	# blends with its surroundings instead of reading as a pale slab.
	var material := ShaderMaterial.new()
	material.shader = load("res://shaders/ford_ground.gdshader")
	material.set_shader_parameter("forest_colour", load("res://assets/materials/forest_floor/forest_floor_diff_2k.jpg"))
	material.set_shader_parameter("forest_normal", load("res://assets/materials/forest_floor/forest_floor_nor_gl_2k.jpg"))
	material.set_shader_parameter("path_colour", load("res://assets/materials/brown_mud_leaves_01/brown_mud_leaves_01_diff_2k.jpg"))
	material.set_shader_parameter("path_normal", load("res://assets/materials/brown_mud_leaves_01/brown_mud_leaves_01_nor_gl_2k.jpg"))
	patch.material_override = material
	host.world.add_child(patch)
	# Smooth walkable collision follows the grade; the visible surface is earth.
	var body := StaticBody3D.new()
	body.name = "EntryGroundCollision"
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = Vector3(2.50, 0.12, 1.35)
	col.shape = shape
	col.position = site + Vector3(-6.54, -0.36, -0.155)
	col.rotation.z = atan2(0.64, 2.40)
	body.add_child(col)
	host.world.add_child(body)

func _inn() -> void:
	var r: Vector3 = sites.call("pos", "SITE_OPEN_INN")
	floor_y = r.y
	inn = Node3D.new()
	inn.name = "DenaInn"
	# Face the source door toward the yard. The horizontal adjustment leaves room
	# for the fixed bed marker inside the front wall.
	inn.position = Vector3(r.x - 1.2, r.y - 0.72, r.z)
	inn.rotation.y = -PI / 2.0
	host.world.add_child(inn)
	var visual := (load("res://assets/adapted/ford/bld_ocf_inn_dena.glb") as PackedScene).instantiate()
	visual.name = "InnVisual"
	inn.add_child(visual)
	var collisions = load("res://scripts/world/inn_collision.gd").new()
	collisions.build(inn)
	collisions.camera_obstacles(visual)
	_entry_ground(r)
	var stone := StandardMaterial3D.new()
	stone.albedo_texture = load("res://assets/adapted/ford/bld_ocf_inn_dena_T_Stone_D.png")
	stone.albedo_color = Color(0.48, 0.43, 0.36)
	stone.roughness = 0.95
	# Reuse the exact source footing material, including its normal map and tint.
	for part in visual.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var original = part.mesh.surface_get_material(surface)
			if original is StandardMaterial3D and "PatchedStone" in str(original.resource_name):
				stone = original
	for i in range(3):
		var top := 0.90 + 0.18 * i
		var step := MeshInstance3D.new()
		step.name = "EntryStep%d" % (i + 1)
		var shape := BoxMesh.new()
		shape.size = Vector3(1.39, top - 0.72, 0.30)
		step.mesh = shape
		step.material_override = stone
		step.position = Vector3(-0.155, (top + 0.72) * 0.5, 4.02 - 0.30 * i)
		inn.add_child(step)
		var body := StaticBody3D.new()
		var collider := CollisionShape3D.new()
		var box := BoxShape3D.new()
		box.size = shape.size
		collider.shape = box
		body.add_child(collider)
		step.add_child(body)
	var bed: Vector3 = sites.call("pos", "OPEN_INN_BED")
	var bed_visual := (load("res://assets/adapted/ford/build_01_bed.glb") as PackedScene).instantiate() as Node3D
	bed_visual.name = "InnBed"
	bed_visual.position = bed
	host.world.add_child(bed_visual)
	var dressing = load("res://scripts/world/inn_dressing.gd").new()
	dressing._furniture_collision(bed_visual)
	dressing.build(inn, visual, host, sites)


## True when p stands inside the inn footprint (any storey).
func in_inn(p: Vector3) -> bool:
	var r: Vector3 = sites.call("pos", "SITE_OPEN_INN")
	var d := p - r
	return d.x >= INN_X.x and d.x <= INN_X.y and d.z >= INN_Z.x and d.z <= INN_Z.y
