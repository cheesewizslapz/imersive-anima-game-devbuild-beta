extends RefCounted
const FORD := "res://assets/adapted/ford/"

func _model(parent: Node3D, asset: String, at: Vector3, angle: float = 0.0) -> Node3D:
	var node := (load(FORD + asset + ".glb") as PackedScene).instantiate() as Node3D
	node.name = asset
	node.position = at
	node.rotation.y = angle
	parent.add_child(node)
	_furniture_collision(node)
	return node

func _furniture_collision(node: Node3D) -> void:
	# One conservative box around the visible model, in its own coordinates.
	var bounds := AABB()
	var found := false
	for part in node.find_children("*", "MeshInstance3D", true, false):
		if part.mesh == null: continue
		var box: AABB = (node.global_transform.affine_inverse() * part.global_transform) * part.get_aabb()
		bounds = bounds.merge(box) if found else box
		found = true
	if not found: return
	var body := StaticBody3D.new()
	body.name = "FurnitureCollision"
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = bounds.size
	col.position = bounds.get_center()
	col.shape = shape
	body.add_child(col)
	node.add_child(body)

func _board(parent: Node3D, label: String, size: Vector3, at: Vector3, texture: String, tint: Color, solid: bool = true) -> Node3D:
	var node := MeshInstance3D.new()
	node.name = label
	var mesh := BoxMesh.new()
	mesh.size = size
	node.mesh = mesh
	var material := StandardMaterial3D.new()
	material.albedo_texture = load(FORD + texture)
	material.albedo_color = tint
	material.roughness = 1.0
	node.material_override = material
	node.position = at
	parent.add_child(node)
	if solid: _furniture_collision_mesh(node, size)
	return node

func _furniture_collision_mesh(node: Node3D, size: Vector3) -> void:
	var body := StaticBody3D.new()
	var col := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = size
	col.shape = shape
	body.add_child(col)
	node.add_child(body)

func _fill(parent: Node3D, at: Vector3, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	light.name = "NeutralFill"
	light.position = at
	light.light_color = Color(1.0, 0.94, 0.83)
	light.light_energy = energy
	light.omni_range = radius
	parent.add_child(light)

func _light(parent: Node3D, at: Vector3, energy: float, radius: float) -> void:
	var light := OmniLight3D.new()
	light.position = at
	light.light_color = Color(1.0, 0.56, 0.24)
	light.light_energy = energy
	light.omni_range = radius
	parent.add_child(light)

func _roof_underside(parent: Node3D) -> void:
	# Opaque timber beneath the source shingles: their open gaps otherwise project
	# a grid of daylight through the upstairs room. The two planes sit under the roof.
	var wood := StandardMaterial3D.new()
	wood.albedo_texture = load(FORD + "bld_ocf_inn_dena_T_WoodGrain_D.png")
	wood.albedo_color = Color(0.58, 0.48, 0.33)
	wood.roughness = 0.95
	wood.cull_mode = BaseMaterial3D.CULL_DISABLED
	for edge in [-4.78, 3.22]:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLES)
		var points := [Vector3(-6.16, 6.15, edge), Vector3(5.84, 6.15, edge),
			Vector3(-6.16, 9.15, -0.78), Vector3(5.84, 9.15, -0.78)]
		for index in [0, 1, 2, 2, 1, 3]:
			tool.set_uv(Vector2(points[index].x / 3.0, points[index].z / 3.0))
			tool.add_vertex(points[index])
		tool.generate_normals()
		var panel := MeshInstance3D.new()
		panel.name = "RoofTimberUnderside"
		panel.mesh = tool.commit()
		panel.material_override = wood
		parent.add_child(panel)

func _banner(parent: Node3D) -> void:
	var img := Image.create(128, 192, false, Image.FORMAT_RGBA8)
	for y in 192:
		for x in 128:
			var colour := Color(0.09, 0.25, 0.12)
			if x < 7 or x > 120 or y < 7 or y > 184:
				colour = Color(0.72, 0.53, 0.16)
			# A gold leaf silhouette and its stem.
			var dx := (x - 64.0) / 26.0
			var dy := (y - 83.0) / 47.0
			if dx * dx + dy * dy < 1.0 and absf(dx) < (1.0 - absf(dy)) * 1.25:
				colour = Color(0.81, 0.67, 0.28)
			if absf(x - 64.0) < 2 and y > 80 and y < 150:
				colour = Color(0.81, 0.67, 0.28)
			img.set_pixel(x, y, colour)
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(img)
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.roughness = 1.0
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.75, 1.15)
	mesh.material = material
	var flag := MeshInstance3D.new()
	flag.name = "LeafBanner"
	flag.mesh = mesh
	flag.position = Vector3(-1.4, 2.35, 3.27)
	parent.add_child(flag)

func build(inn: Node3D, visual: Node, host: Node, sites: RefCounted) -> void:
	_roof_underside(inn)
	for part in visual.find_children("*", "MeshInstance3D", true, false):
		for surface in part.mesh.get_surface_count():
			var original = part.mesh.surface_get_material(surface)
			if original is StandardMaterial3D and "LeafShingle" in str(original.resource_name):
				var roof := original.duplicate() as StandardMaterial3D
				roof.albedo_color = Color(0.45, 0.56, 0.32)
				part.set_surface_override_material(surface, roof)
			if original is StandardMaterial3D and "WindowGlass" in str(original.resource_name):
				var glass := original.duplicate() as StandardMaterial3D
				glass.albedo_color = Color(0.57, 0.68, 0.68, 0.38)
				glass.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
				glass.roughness = 0.22
				glass.emission_enabled = false
				glass.emission = Color(0.65, 0.30, 0.08)
				glass.emission_energy_multiplier = 0.0
				part.set_surface_override_material(surface, glass)
			if original is StandardMaterial3D and ("ThaelunPost" in str(original.resource_name)):
				var post := original.duplicate() as StandardMaterial3D
				post.albedo_color = Color(0.30, 0.22, 0.15)
				post.roughness = 0.95
				part.set_surface_override_material(surface, post)
			if original is StandardMaterial3D and "Awning" in str(original.resource_name):
				var canvas := original.duplicate() as StandardMaterial3D
				canvas.albedo_color = Color(0.38, 0.32, 0.24)
				canvas.roughness = 1.0
				part.set_surface_override_material(surface, canvas)
	_fill(inn, Vector3(-2.6, 2.65, -0.9), 0.45, 5.5)
	_fill(inn, Vector3(2.3, 2.65, -1.2), 0.45, 5.5)
	_fill(inn, Vector3(-1.4, 5.1, -0.5), 0.38, 5.0)
	_light(inn, Vector3(-1.1, 2.9, 3.65), 0.25, 2.2)
	_banner(inn)
	# All furniture is on the lower floor. Positions leave the tested stair route clear.
	var site: Vector3 = sites.call("pos", "SITE_OPEN_INN")
	var table: Vector3 = sites.call("pos", "OPEN_INN_TABLE")
	_model(host.world, "build_01_table", table + Vector3(0, 0.54, 0))
	_model(host.world, "build_01_chair", table + Vector3(-0.9, 0.54, 0.8), PI * 0.5)
	_model(host.world, "build_01_chair", table + Vector3(0.8, 0.54, -0.7), -PI * 0.5)
	_model(host.world, "build_01_table", site + Vector3(0.6, 0.54, 1.5))
	_model(host.world, "build_01_chair", site + Vector3(-0.4, 0.54, 1.5), PI * 0.5)
	_model(host.world, "build_01_chair", site + Vector3(1.5, 0.54, 1.5), -PI * 0.5)
	_model(host.world, "build_01_storage_chest", site + Vector3(2.0, 0.54, -4.3))
	_model(host.world, "build_01_lamp", site + Vector3(2.7, 0.54, 3.6))
	var hearth := _model(host.world, "build_01_hearth", site + Vector3(1.55, 0.54, 3.90), 0.0)
	# Firebox at the foot of the source chimney; the dark rear and stepped
	# stone lintel form an opening while the cooking pot stays over the fire.
	var stone_tex := "bld_ocf_inn_dena_T_Stone_D.png"
	_board(host.world, "FireboxBack", Vector3(1.5, 1.25, 0.18), site + Vector3(1.55, 1.18, 4.45), stone_tex, Color(0.16, 0.14, 0.12))
	for x in [0.78, 2.32]:
		_board(host.world, "FireboxPier", Vector3(0.24, 1.38, 0.65), site + Vector3(x, 1.23, 4.08), stone_tex, Color(0.42, 0.38, 0.33))
	_board(host.world, "FireboxLintel", Vector3(1.78, 0.28, 0.65), site + Vector3(1.55, 1.95, 4.08), stone_tex, Color(0.42, 0.38, 0.33))
	for side in [-1.0, 1.0]:
		var shoulder := _board(host.world, "FireboxArchShoulder", Vector3(0.48, 0.20, 0.65), site + Vector3(1.55 + side * 0.54, 1.76, 4.08), stone_tex, Color(0.42, 0.38, 0.33))
		shoulder.rotation.z = -side * 0.6
	var art = load("res://scripts/world/camp_ford_art.gd").new().setup(host, sites)
	art.fire_particles(hearth, "Flames", "flame_01.png", 120, 1.0, Color(1.0, 0.35, 0.035, 0.75), true, 0.85, 1.4)
	_light(hearth, Vector3(0, 0.8, 0), 1.3, 4.0)
	var lantern := (load("res://assets/adapted/camp/wooden_lantern_01/wooden_lantern_01.gltf") as PackedScene).instantiate() as Node3D
	lantern.position = Vector3(-1.1, 2.5, 3.45)
	lantern.scale = Vector3.ONE * 0.5
	inn.add_child(lantern)
	for x in [-1.05, 0.75]:
		var world := inn.to_global(Vector3(x, 0, 3.8))
		world.y = float(sites.call("ground", world.x, world.z))
		var local_y := inn.to_local(world).y
		var pot: Node3D = art.ford_prop(inn, "pot_enamel_01", Vector3(x, local_y, 3.8), 0.45)
		var flower := (load("res://assets/native/flower_trumpet.glb") as PackedScene).instantiate() as Node3D
		flower.position.y = 0.3
		flower.scale = Vector3.ONE * 0.4
		pot.add_child(flower)

	# Further furniture stays to the right side of the stair approach.
	_model(host.world, "build_01_table", site + Vector3(2.2, 0.54, -0.4))
	_model(host.world, "build_01_chair", site + Vector3(2.1, 0.54, 0.55), PI)
	_model(host.world, "build_01_chair", site + Vector3(3.1, 0.54, -0.4), -PI * 0.5)
	# Counter and stores against the back wall.
	_model(host.world, "build_01_workbench", site + Vector3(3.6, 0.54, -2.2), PI * 0.5)
	var chest := _model(host.world, "build_01_storage_chest", site + Vector3(-4.2, 3.0, 0.7))
	var upstairs_lamp := _model(host.world, "build_01_lamp", site + Vector3(-4.1, 3.0, 1.6))
	_light(upstairs_lamp, Vector3(0, 0.9, 0), 0.35, 2.0)
	for i in 2:
		var barrel: Node3D = art.ford_prop(host.world, "wine_barrel_01", site + Vector3(3.1, 0.54, -5.25 + i * 0.65), 0.55)
		_furniture_collision(barrel)

	# Woven floor covering and a pair of stocked wall shelves.
	_board(host.world, "WovenRug", Vector3(2.3, 0.025, 1.4), site + Vector3(2.0, 0.555, 1.5), "bld_ocf_inn_dena_T_Cloth_D.png", Color(0.35, 0.24, 0.16), false)
	for height in [1.45, 2.0]:
		_board(host.world, "WallShelf", Vector3(1.55, 0.09, 0.3), site + Vector3(3.6, 0.54 + height, -4.55), "bld_ocf_inn_dena_T_WoodGrain_D.png", Color(0.48, 0.35, 0.23))
		for x in [-0.45, 0.1, 0.55]:
			var bowl: Node3D = art.ford_prop(host.world, "wooden_bowl_01", site + Vector3(3.6 + x, 0.54 + height + 0.05, -4.55), 0.25)
			_furniture_collision(bowl)
	# Existing hearth model includes the hanging cooking pot; add short real log meshes.
	var source := (load("res://assets/adapted/thaelun_logs.glb") as PackedScene).instantiate()
	for i in 3:
		var log_part := source.find_child("LOG_SPLIT_1", true, false) as MeshInstance3D
		if log_part:
			var firewood := log_part.duplicate() as MeshInstance3D
			firewood.transform = Transform3D.IDENTITY
			var log_bounds := firewood.get_aabb()
			firewood.scale = Vector3(0.45 / log_bounds.size.x, 0.14 / log_bounds.size.y, 0.16 / log_bounds.size.z)
			firewood.position = Vector3((i - 1.0) * 0.17, 0.14, 0.0) - log_bounds.get_center() * firewood.scale
			firewood.rotation.y = i * 1.2
			hearth.add_child(firewood)
	source.free()

	# Bar counter, stocked shelving, and seating on the far side of the room.
	for z in [-3.4, -2.2, -1.0]:
		_model(host.world, "build_01_table", site + Vector3(2.9, 0.54, z), PI * 0.5)
	_board(host.world, "BarCounterFront", Vector3(0.12, 0.88, 2.4), site + Vector3(2.38, 1.0, -2.8), "bld_ocf_inn_dena_T_WoodGrain_D.png", Color(0.72, 0.62, 0.48))
	for z in [-3.2, -1.7]:
		_model(host.world, "build_01_table", site + Vector3(0.2, 0.54, z))
		_model(host.world, "build_01_chair", site + Vector3(-0.75, 0.54, z), PI * 0.5)
		_model(host.world, "build_01_chair", site + Vector3(1.15, 0.54, z), -PI * 0.5)
	var bench: Node3D = art.ford_prop(host.world, "painted_wooden_bench", site + Vector3(0.7, 0.54, -5.55), 1.6, 0.0)
	_furniture_collision(bench)
	_board(host.world, "SecondRug", Vector3(1.5, 0.025, 1.2), site + Vector3(0.2, 0.555, -2.5), "bld_ocf_inn_dena_T_Cloth_D.png", Color(0.45, 0.30, 0.18), false)
	for table_pos in [table, site + Vector3(0.6, 0, 1.5), site + Vector3(2.2, 0, -0.4), site + Vector3(0.2, 0, -3.2), site + Vector3(0.2, 0, -1.7)]:
		var lamp := (load("res://assets/adapted/camp/wooden_lantern_01/wooden_lantern_01.gltf") as PackedScene).instantiate() as Node3D
		lamp.position = table_pos + Vector3(0, 1.35, 0)
		lamp.scale = Vector3.ONE * 0.22
		host.world.add_child(lamp)
		_furniture_collision(lamp)
		_light(lamp, Vector3(0, 0.3, 0), 0.25, 2.0)
	for i in 3:
		var z: float = [-3.0, -2.2, -1.4][i]
		_board(host.world, "BarShelf", Vector3(0.32, 0.09, 0.75), site + Vector3(3.42, 2.05, z), "bld_ocf_inn_dena_T_WoodGrain_D.png", Color(0.48, 0.35, 0.23))
		var vessel_name: String = ["wooden_bowl_01", "mug", "ceramic_pot"][i]
		var vessel: Node3D = art.ford_prop(host.world, vessel_name, site + Vector3(3.42, 2.10, z), 0.23)
		_furniture_collision(vessel)
	var bucket: Node3D = art.ford_prop(host.world, "wooden_bucket_01", site + Vector3(3.42, 2.10, -1.18), 0.25)
	_furniture_collision(bucket)
