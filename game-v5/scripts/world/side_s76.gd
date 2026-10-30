extends "res://scripts/quest/side_quest.gd"
## S76 Marks on the Pasture Road (canon ch08, ch32:493, side_quests.csv, DIA_S76). Elda Marsh (NPC004) offers it in
## early town-region work (after the first inn night). A herder's short supply path climbs from the Ford's north edge
## to the pasture plateau (terrain survey: -11 m at the town edge to -6 m on the plateau). Stages: follow the herder's
## tracks; defeat the dangerous pack off the supply path (their den is in the hollow east of it); recover the marked
## sack; see the herder use the path. A straightforward combat job; S11's garden animal stays separate.
## The pack (Tyler 2026-10-30): a NEW woodland pack hunter, not the Ruvashi. PROVISIONAL design until Tyler names it:
## level 6, health by the opening formula, 12 damage, 2.6 s between lunges, 0.8 s tell (a low crouch, head down),
## pursuit stops 20 m beyond the den. Body: the labelled box stand-in until the new pack-hunter model is made (Tyler
## 2026-10-30: no old library assets; new, detailed models as we go). Kill XP is 20 + 5 x level, once per individual.

const CreatureScript := preload("res://scripts/combat/creature.gd")
const Adapter := preload("res://scripts/combat/canon_creature_adapter.gd")
const StoryNpc := preload("res://scripts/world/story_npc.gd")
const PATH: Array[Vector2] = [Vector2(421, 240), Vector2(417, 224), Vector2(411, 206), Vector2(406, 188), Vector2(403, 170), Vector2(401, 156)]
const TRACKS: Array[Vector2] = [Vector2(417, 225), Vector2(411, 207), Vector2(407, 190)]
const DEN := Vector2(433, 171)
const PACK := {"S76_HUNTER_A": Vector2(431, 168), "S76_HUNTER_B": Vector2(436, 174), "S76_HUNTER_C": Vector2(429, 176)}
const PACK_LEVEL := 6
const WAKE_M := 15.0
const TRACK_M := 3.5

var hunters: Dictionary = {}
var sack: Node3D
var herder: Node3D


func _init() -> void:
	qid = "S76"
	title = "Marks on the Pasture Road"
	giver = "OPEN_ELDA"
	speaker = "NPC004"
	offer_line = "The pack keeps taking the same short path. Follow it to the den and leave the working road safe."
	return_line = "They have moved the next load themselves. That is the difference I was paying for."
	early_ok = true
	stages = [
		{"flag": "S76_tracks", "text": "Follow the herder's tracks"},
		{"flag": "S76_pack", "text": "Defeat the pack off the supply path"},
		{"flag": "S76_sack", "text": "Recover the marked sack from the den"},
		{"flag": "S76_path", "text": "Watch the herder use the path"},
	]


func ground(p: Vector2) -> Vector3:
	return Vector3(p.x, road.ground_at(p.x, p.y), p.y)


func gate() -> bool:
	return road.beat() == "OPEN_DONE"


func _tracks_done() -> int:
	var n := 0
	for i: int in TRACKS.size():
		if campaign.flag("S76_track_%d" % i):
			n += 1
	return n


func _pack_down() -> int:
	var n := 0
	for id: String in PACK:
		if campaign.flag(id + "_down"):
			n += 1
	return n


func stage_text(i: int) -> String:
	match i:
		0: return "Follow the herder's tracks (%d/3)" % _tracks_done()
		1: return "Defeat the pack off the supply path (%d/3)" % _pack_down()
	return super(i)


func target_for(i: int) -> Vector3:
	match i:
		0:
			var k := _tracks_done()
			return ground(TRACKS[mini(k, 2)]) + Vector3(0, 1.2, 0)
		1:
			for id: String in PACK:
				var c: Node3D = hunters[id]
				if str(c.get("outcome")) == "":
					return c.global_position + Vector3(0, 1.6, 0)
		2: return ground(DEN) + Vector3(0, 1.2, 0)
		3: return herder.global_position + Vector3(0, 2.2, 0) if herder != null else Vector3.ZERO
	return Vector3.ZERO


func _build() -> void:
	var root := Node3D.new()
	root.name = "STANDIN_S76_PastureRoad"
	host.world.add_child(root)
	_path(root)
	for i: int in TRACKS.size():
		_track(root, TRACKS[i], (PATH[i + 2] - PATH[i + 1]).angle())
	# The den: a scraped hollow with gnawed bones and the marked sack.
	var art: RefCounted = load("res://scripts/world/camp_ford_art.gd").new().setup(host, road.sites)
	for k: int in 4:
		var a := TAU * k / 4.0 + 0.4
		host.call("_model", "res://assets/adapted/moss_boulder_%02d.glb" % (k % 5 + 1), ground(DEN + Vector2(cos(a), sin(a)) * 3.4) - Vector3(0, 0.2, 0),
			Vector3.ONE * (0.9 + 0.2 * k), a, "STANDIN_S76_DenRock")
	sack = art.ford_prop(root, "sack", ground(DEN + Vector2(0.6, -0.4)), 0.6, 0.7)
	sack.name = "STANDIN_S76_MarkedSack"
	sack.visible = not campaign.flag("S76_sack")
	road._interactable("S76_SACK", "collect", "the marked sack", ground(DEN + Vector2(0.6, -0.4)) + Vector3(0, 0.3, 0), _take_sack,
		func() -> bool: return campaign.flag("S76_pack") and not campaign.flag("S76_sack"))
	_dress(root)
	_build_pack()
	var names: Variant = road.dialogue.get("npc_names")
	if names is Dictionary:
		(names as Dictionary)["S76_HERDER"] = "Herder"
	herder = StoryNpc.new()
	herder.call("configure", "S76_HERDER", "Herder (stand-in)", 1.8, Color(0.36, 0.3, 0.2))
	herder.set("on_use", func(_p: Node3D) -> void: _talk_herder())
	host.world.add_child(herder)
	herder.global_position = ground(PATH[-1] if campaign.flag("S76_path") else PATH[0])
	if accepted() and campaign.flag("S76_sack") and not campaign.flag("S76_path"):
		_send_herder.call_deferred()   # a reload mid-walk starts the walk again from the town edge


## The forest's own Thaelun canopy trees and ferns frame the pasture road and close the hollow round the den, so the
## job reads as woodland edge rather than open stand-in ground. The path and its 2.5 m verge stay clear.
func _dress(root: Node3D) -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 7676
	for p: Vector2 in [Vector2(430, 225), Vector2(400, 228), Vector2(424, 196), Vector2(394, 192), Vector2(441, 182),
			Vector2(444, 162), Vector2(424, 158), Vector2(388, 160), Vector2(415, 140), Vector2(436, 148)]:
		var tree: Node3D = host.call("_model", "res://assets/adapted/thaelun_canopy.glb", ground(p) - Vector3(0, 0.12, 0),
			Vector3.ONE * rng.randf_range(1.1, 1.6) * Vector3(1, 1.3, 1), rng.randf() * TAU, "STANDIN_S76_Canopy")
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
	for i: int in 140:
		var p := Vector2(rng.randf_range(380, 450), rng.randf_range(150, 242))
		var dp := INF
		for k: int in PATH.size() - 1:
			dp = minf(dp, Geometry2D.get_closest_point_to_segment(p, PATH[k], PATH[k + 1]).distance_to(p))
		if dp < 2.5 or p.distance_to(DEN) < 5.0:
			continue
		if dp > 16.0 and p.distance_to(DEN) > 14.0:
			continue
		var s := rng.randf_range(0.85, 1.8)
		var fern: Node3D = host.call("_model", "res://assets/catalogue/fern_02/fern_02_1k.gltf", ground(p), Vector3.ONE * s, rng.randf() * TAU, "STANDIN_S76_Fern")
		host.call("_adapt_plant", fern, Color(0.58, 0.83, 0.65) if i % 4 else Color(0.64, 0.61, 0.87))


func _path(root: Node3D) -> void:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	for i: int in PATH.size() - 1:
		for s: int in 8:
			var p0 := PATH[i].lerp(PATH[i + 1], s / 8.0)
			var p1 := PATH[i].lerp(PATH[i + 1], (s + 1) / 8.0)
			var d := (p1 - p0).normalized()
			var side := Vector2(-d.y, d.x) * 1.2
			for q: Vector2 in [p0 - side, p0 + side, p1 - side, p0 + side, p1 + side, p1 - side]:
				st.set_normal(Vector3.UP)
				st.add_vertex(ground(q) + Vector3(0, 0.14, 0))   # clears the strip's 2 m visual mesh
	var m := MeshInstance3D.new()
	m.name = "STANDIN_S76_SupplyPath"
	m.mesh = st.commit()
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.32, 0.25, 0.17)
	mat.roughness = 1.0
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(m)


## Paw prints pressed into the path: dark oval pads, four per print, two prints per mark, leading off toward the den.
func _track(root: Node3D, at: Vector2, heading: float) -> void:
	var mat := StandardMaterial3D.new()
	mat.albedo_color = Color(0.12, 0.09, 0.06)
	mat.roughness = 1.0
	var pad := CylinderMesh.new()
	pad.top_radius = 0.06
	pad.bottom_radius = 0.07
	pad.height = 0.02
	pad.radial_segments = 10
	var toward_den := (DEN - at).angle()
	for k: int in 4:
		var c := at + Vector2(cos(toward_den), sin(toward_den)) * (0.55 * k) + Vector2(-sin(toward_den), cos(toward_den)) * (0.16 if k % 2 else -0.16)
		for toe: Vector2 in [Vector2(0, 0), Vector2(0.11, 0.07), Vector2(0.11, -0.07), Vector2(0.15, 0)]:
			var o := toe.rotated(toward_den)
			var mi := MeshInstance3D.new()
			mi.mesh = pad
			mi.material_override = mat
			mi.position = ground(c + o) + Vector3(0, 0.15, 0)
			mi.scale = Vector3(1.4, 1, 1) if toe == Vector2.ZERO else Vector3(0.55, 1, 0.55)
			root.add_child(mi)


func _build_pack() -> void:
	for id: String in PACK:
		var c: Node3D = CreatureScript.new()
		var cfg := {"id": id, "species": "S76_PACK_HUNTER", "level": PACK_LEVEL, "max_hp": Adapter.health_for(PACK_LEVEL),
			"damage": 12, "interval_s": 2.6, "tell_s": 0.8, "lunge_m": Adapter.LUNGE_M, "recover_s": Adapter.RECOVER_S,
			"leash_m": Adapter.LEASH_M, "retreat_fraction": 0.0,
			"label": "pack hunter (STAND-IN box until the new model, level %d)" % PACK_LEVEL}
		c.call("configure", cfg, ground(PACK[id]), "pack hunter")
		host.world.add_child(c)
		c.set("player", road.player())
		c.set("ground", road.ground_at)
		c.set("hurt_player", func(n: int, src: Node3D) -> int: return int(road.graves.call("hurt", n, src)))
		c.visible = false
		c.connect("resolved", _on_resolved)
		if campaign.flag(id + "_down"):
			c.set("outcome", "defeated")
			c.remove_from_group(CreatureScript.GROUP)
		hunters[id] = c
	road.graves.connect("defeated", func(_g: String) -> void:
		for id: String in hunters:
			(hunters[id] as Node3D).call("reset_unresolved"))


func _on_resolved(c: Node3D, outcome: String) -> void:
	var id := str(c.get("id"))
	var cmds: Array = [{"type": "flag", "flag": id + "_down"}]
	if outcome == "defeated":
		cmds.append({"type": "grant", "receipt": str(campaign.receipt_key("KILL_" + id)), "class_xp": 20 + 5 * PACK_LEVEL})
	campaign.submit_now("side:S76:" + id, {"type": "batch", "commands": cmds})
	if _pack_down() >= PACK.size():
		set_stage("S76_pack", "The pack is gone from the supply path. Their den is in the hollow.")
	else:
		road.note("Pack hunter down (%d/3)." % _pack_down())


func _physics_process(_delta: float) -> void:
	if campaign == null or complete() or road.beat() != "OPEN_DONE":
		return
	var p: Node3D = road.player()
	if p == null:
		return
	if accepted() and not campaign.flag("S76_tracks"):
		var k := _tracks_done()
		if p.global_position.distance_to(ground(TRACKS[k])) < TRACK_M:
			campaign.submit_now("side:S76_track_%d" % k, {"type": "flag", "flag": "S76_track_%d" % k})
			if k + 1 >= TRACKS.size():
				set_stage("S76_tracks", "The prints leave the path here and turn east, toward a hollow.")
			else:
				road.note(["Heavy paw prints over the herder's boot marks.", "More prints, closer together. They were running."][k])
	for id: String in hunters:
		var c: Node3D = hunters[id]
		if str(c.get("outcome")) == "" and str(c.get("state")) == "dormant" and p.global_position.distance_to(c.get("home")) <= WAKE_M:
			for other: String in hunters:
				(hunters[other] as Node3D).call("wake")
			road.note("Low growls from the hollow. The pack is here.")
			break


func _take_sack(_p: Node3D) -> void:
	if set_stage("S76_sack", "The herder's mark is burned into the sack. Now the path should be usable again."):
		sack.visible = false
		if accepted():
			_send_herder()


func _on_accepted() -> void:
	if campaign.flag("S76_sack") and not campaign.flag("S76_path"):
		_send_herder()


func _send_herder() -> void:
	var pts := PackedVector3Array()
	for q: Vector2 in PATH:
		pts.append(ground(q))
	herder.call("walk", pts, 1.6)
	var follower: Node = herder.get("follower")
	if follower != null and not follower.is_connected("arrived", _on_herder_arrived):
		follower.connect("arrived", _on_herder_arrived)
	road.note("The herder shoulders a load and starts up the pasture road.")


func _on_herder_arrived() -> void:
	set_stage("S76_path", "The herder reaches the pasture without trouble.")


func _talk_herder() -> void:
	var line := "The pasture road is mine to walk again. Tell Elda."
	if not campaign.flag("S76_path"):
		line = "Something keeps waiting on that path. I am not taking the next load up until it stops."
	road.dialogue.call("bark", "S76_HERDER", line)
