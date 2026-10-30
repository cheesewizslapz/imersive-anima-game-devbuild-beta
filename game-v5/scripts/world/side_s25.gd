extends "res://scripts/quest/side_quest.gd"
## S25 The Camp Above the Mist (canon ch08, ch32:433, side_quests.csv, side_conversations.csv DIA_S25). Bartle
## (NPC001) offers it once you have met him (Tyler 2026-10-30), at a safe pause. Stages: notice a visible detour
## above the mist; reach it on ordinary footing; inspect the earlier camp and take a modest cache; then tell Bartle.
## The camp sits on the rise north-east of his road (terrain survey: about 3 m above the road, 8 m above the basin to
## the south-west where the mist lies), so the view frames mist and nearby forest, never the whole World Tree.
## Early discovery (canon): walking up or inspecting before the offer is recorded and acknowledged on acceptance; the
## cache itself waits for acceptance. PROVISIONAL: exact place, props and mist (labelled STANDIN_S25_*).

const START := Vector2(270, 202)      ## the cairn where the detour leaves the road
const BEND := Vector2(286, 190)
const CAMP := Vector2(301, 177)
const MIST := Vector2(236, 252)       ## centre of the low basin
const NOTICE_M := 7.0
const REACH_M := 6.0

var cache: Node3D


func _init() -> void:
	qid = "S25"
	title = "The Camp Above the Mist"
	giver = "NPC001"
	speaker = "NPC001"
	offer_line = "There is an old camp above the mist. You can see the ridge from here if you want the longer view."
	return_line = "Someone else slept there and looked this way. I like that about a good stopping place."
	early_ok = true
	stages = [
		{"flag": "S25_noticed", "text": "Find the detour that climbs above the mist"},
		{"flag": "S25_reached", "text": "Climb the path to the old camp"},
		{"flag": "S25_inspected", "text": "Inspect the old camp"},
		{"flag": "S25_cache", "text": "Take the modest cache"},
	]


func ground(p: Vector2) -> Vector3:
	return Vector3(p.x, road.ground_at(p.x, p.y), p.y)


func gate() -> bool:
	# After the roadside meeting; Bartle's own beats (help, load choice, escort) keep priority in his talk handler.
	return campaign.flag("bartle_met")


func target_for(i: int) -> Vector3:
	match i:
		0: return ground(START) + Vector3(0, 1.6, 0)
		1: return ground(CAMP) + Vector3(0, 1.8, 0)
		2: return ground(CAMP) + Vector3(0, 1.4, 0)
		3: return cache.global_position + Vector3(0, 1.2, 0) if cache != null else Vector3.ZERO
	return Vector3.ZERO


func _build() -> void:
	var art: RefCounted = load("res://scripts/world/camp_ford_art.gd").new().setup(host, road.sites)
	var root := Node3D.new()
	root.name = "STANDIN_S25_OldCamp"
	host.world.add_child(root)
	_path(root)
	# The cairn at the road: a visible reason to leave it.
	for k: int in 4:
		var s := 0.8 - 0.16 * k
		host.call("_model", "res://assets/adapted/moss_boulder_%02d.glb" % (k + 1),
			ground(START) + Vector3(0.05 * k, -0.1 + 0.42 * k, 0), Vector3.ONE * s, float(k) * 1.3, "STANDIN_S25_Cairn")
	# The earlier camp: a cold fire ring, a log seat, a stump, a weathered lean-to and the cache crate.
	art.scanned(root, "stone_fire_pit", CAMP.x, CAMP.y, Vector3(1.2, 0.25, 1.2))
	art.camp_log(root, "LOG_SEAT_1", CAMP.x - 1.8, CAMP.y + 0.4, 0.5)
	art.scanned(root, "tree_stump_01", CAMP.x + 1.6, CAMP.y - 1.5, Vector3(0.6, 0.4, 0.6))
	art.scanned(root, "wooden_bucket_01", CAMP.x - 0.9, CAMP.y - 1.6, Vector3(0.35, 0.35, 0.35))
	var lean: Node3D = host.call("_model", "res://assets/adapted/camp/awning.glb", ground(CAMP + Vector2(-0.5, -3.4)) - Vector3(0, 0.05, 0),
		Vector3.ONE * 0.8, 0.35, "STANDIN_S25_LeanTo")
	if lean != null:
		lean.rotation.z = 0.06   # a sag: nobody has kept it up
	cache = art.scanned(root, "wooden_crate_01", CAMP.x + 1.5, CAMP.y + 0.9, Vector3(0.8, 0.34, 0.42), 0.4)
	cache.name = "STANDIN_S25_CACHE"
	cache.visible = not campaign.flag("S25_cache")
	_trees(root)
	_mist()
	road._interactable("S25_CAMP", "inspect", "the old camp", ground(CAMP) + Vector3(0, 0.5, 0), _inspect,
		func() -> bool: return campaign.flag("S25_reached") and not campaign.flag("S25_inspected"))
	road._interactable("S25_CACHE", "collect", "the camp cache", cache.global_position + Vector3(0, 0.3, 0), _take,
		func() -> bool: return accepted() and campaign.flag("S25_inspected") and not campaign.flag("S25_cache"))


## A worn foot path from the cairn up to the camp: terrain following, wider at the bottom, with a soft dirt edge.
func _path(root: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var pts: Array[Vector2] = []
	for i: int in 33:
		var t := float(i) / 32.0
		pts.append(START.lerp(BEND, t * 2.0) if t < 0.5 else BEND.lerp(CAMP, t * 2.0 - 1.0))
	for i: int in pts.size() - 1:
		var d := (pts[i + 1] - pts[i]).normalized()
		var side := Vector2(-d.y, d.x)
		var w0 := lerpf(1.1, 0.75, float(i) / pts.size())
		var w1 := lerpf(1.1, 0.75, float(i + 1) / pts.size())
		var a := pts[i] - side * w0
		var b := pts[i] + side * w0
		var c := pts[i + 1] - side * w1
		var e := pts[i + 1] + side * w1
		for q: Vector2 in [a, b, c, b, e, c]:
			st.set_normal(Vector3.UP)
			st.set_uv(q * 0.25)
			st.add_vertex(ground(q) + Vector3(0, 0.14, 0))   # clears the strip's 2 m visual mesh
	var m := MeshInstance3D.new()
	m.name = "STANDIN_S25_WornPath"
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.30, 0.23, 0.15)
	mat.roughness = 1.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(m)


## Full Thaelun canopy trees with buttress roots (pilot._tree) behind and beside the camp, leaving the view to the
## south-west open; ferns along the path. Same species and dressing as the home forest.
func _trees(root: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 2510
	var spots := [Vector2(312, 168), Vector2(296, 163), Vector2(318, 184), Vector2(283, 171), Vector2(309, 196),
		Vector2(327, 172), Vector2(291, 150), Vector2(276, 186), Vector2(322, 157)]
	for i: int in spots.size():
		var p: Vector2 = spots[i]
		var tree: Node3D = host.call("_model", "res://assets/adapted/thaelun_canopy.glb", ground(p) - Vector3(0, 0.12, 0),
			Vector3.ONE * rng.randf_range(1.1, 1.6) * Vector3(1, 1.3, 1), rng.randf() * TAU, "STANDIN_S25_Canopy")
		if tree == null:
			continue
		host.call("_adapt_plant", tree, Color(0.70, 0.91, 0.76))
		var body := StaticBody3D.new()
		var col := CollisionShape3D.new()
		var cyl := CylinderShape3D.new()
		cyl.radius = 1.9
		cyl.height = 6.0
		col.shape = cyl
		body.position = ground(p) + Vector3(0, 3, 0)
		body.add_child(col)
		root.add_child(body)
	for i: int in 60:
		var t := rng.randf()
		var along := START.lerp(BEND, t * 2.0) if t < 0.5 else BEND.lerp(CAMP, t * 2.0 - 1.0)
		var p := along + Vector2(rng.randf_range(-7, 7), rng.randf_range(-7, 7))
		if _path_distance(p) < 2.4 or p.distance_to(CAMP) < 4.5 or p.distance_to(START) < 3.0:
			continue
		var s := rng.randf_range(0.85, 1.7)
		var fern: Node3D = host.call("_model", "res://assets/catalogue/fern_02/fern_02_1k.gltf", ground(p), Vector3.ONE * s, rng.randf() * TAU, "STANDIN_S25_Fern")
		host.call("_adapt_plant", fern, Color(0.58, 0.83, 0.65) if i % 4 else Color(0.64, 0.61, 0.87))


func _path_distance(p: Vector2) -> float:
	return minf(Geometry2D.get_closest_point_to_segment(p, START, BEND).distance_to(p), Geometry2D.get_closest_point_to_segment(p, BEND, CAMP).distance_to(p))


func _mist() -> void:
	var fog := FogVolume.new()
	fog.name = "STANDIN_S25_BasinMist"
	fog.size = Vector3(90, 6, 80)
	fog.shape = RenderingServer.FOG_VOLUME_SHAPE_ELLIPSOID
	fog.position = ground(MIST) + Vector3(0, 0.8, 0)
	var fm := FogMaterial.new()
	fm.density = 0.6
	fm.albedo = Color(0.82, 0.88, 0.84)
	fm.edge_fade = 0.6
	fog.material = fm
	host.world.add_child(fog)


func _physics_process(_delta: float) -> void:
	if campaign == null or complete() or not campaign.flag("bartle_met"):
		return
	var p: Node3D = road.player()
	if p == null:
		return
	if not campaign.flag("S25_noticed") and p.global_position.distance_to(ground(START)) < NOTICE_M:
		set_stage("S25_noticed", "A worn path climbs away from the road, above the mist." if accepted() else "")
	if campaign.flag("S25_noticed") and not campaign.flag("S25_reached") and p.global_position.distance_to(ground(CAMP)) < REACH_M:
		set_stage("S25_reached", "An old camp, long cold. Someone stopped here and looked out over the mist." if accepted() else "")


func _inspect(_p: Node3D) -> void:
	set_stage("S25_inspected", "A cold fire ring, a sagging lean-to and a crate someone left for the next traveler.")


func _take(_p: Node3D) -> void:
	if set_stage("S25_cache", "You take the cache, still wrapped for the next traveler. Bartle will want to hear about this place."):
		cache.visible = false
