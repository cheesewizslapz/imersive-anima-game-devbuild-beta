extends SceneTree
## Staged review images of the opening side quests (2026-10-30); not route or human-play evidence. Writes
## evidence/side_quests/*.png. HUD shots keep the real HUD (tracker, giver marks, objective arrows) on screen.
const Lib = preload("res://tests/opening_test_lib.gd")
var lib
var camera: Camera3D
var out := "res://evidence/side_quests"

func _initialize() -> void:
	_run.call_deferred()


func _save(name_: String) -> void:
	for i in 6: await process_frame
	await RenderingServer.frame_post_draw
	root.get_texture().get_image().save_png(ProjectSettings.globalize_path(out.path_join(name_ + ".png")))
	print("SQCAP saved ", name_)


func _shot(name_: String, eye: Vector3, target: Vector3) -> void:
	# Review camera: objective arrows scale with the PLAYER's distance, so hide them here (HUD shots keep them).
	lib.op.set("marker_tick", 9999.0)
	for m: Node in lib.op.get("markers"):
		(m as Node3D).visible = false
	var edge: Node = root.find_child("ObjectiveEdgeArrow", true, false)
	if edge != null:
		edge.visible = false
	camera.current = true
	camera.global_position = eye
	camera.look_at(target, Vector3.UP)
	await _save(name_)


## Player camera behind the player at `at`, facing `face` (the real HUD stays on).
func _play_shot(name_: String, at: Vector3, face: Vector3) -> void:
	var p: Node3D = lib.player()
	lib.op.set("marker_tick", 0.0)
	camera.current = false
	p.get("camera").current = true
	await lib.teleport(at)
	var d := face - p.global_position
	p.set("yaw", atan2(-d.x, -d.z))
	for i in 30: await process_frame
	await _save(name_)


func _side(d: Node, id: String) -> Node:
	for q: Node in d.get("sides"):
		if str(q.get("qid")) == id:
			return q
	return null


func _run() -> void:
	lib = Lib.new(self, "SQCAP")
	if not await lib.load_scene():
		print("SQCAP RESULT FAIL"); quit(1); return
	await lib.choose_origin_first()
	await lib.skip_to_mq02()
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(out))
	var c: Node = lib.campaign()
	var d: Node = lib.op2()
	camera = Camera3D.new(); camera.fov = 62.0; camera.near = 0.05; root.add_child(camera)
	# S25 offered-ready state at the road, HUD on: Bartle's mark and the open offer.
	c.submit_now("cap:met", {"type": "batch", "commands": [{"type": "flag", "flag": "bartle_met"}, {"type": "beat", "beat": "OPEN12"}]})
	var s25: Node = _side(d, "S25")
	var bartle: Node3D = d.get("npcs")["NPC001"]
	await _play_shot("s25_1_bartle_mark_hud", bartle.global_position + Vector3(4, 0, 5), bartle.global_position)
	c.submit_now("cap:s25", {"type": "flag", "flag": "S25_accepted"})
	await _play_shot("s25_2_cairn_hud", s25.ground(s25.START) + Vector3(-6, 0, 6), s25.ground(s25.START))
	await _play_shot("s25_3_path_up", s25.ground(s25.START) + Vector3(2, 0, -1), s25.ground(s25.CAMP))
	var p: Node3D = lib.player()
	p.visible = false
	var camp: Vector3 = s25.ground(s25.CAMP)
	await _shot("s25_4_camp", camp + Vector3(-4.5, 2.2, 5.5), camp + Vector3(0.5, 0.4, -0.5))
	await _shot("s25_5_view_over_mist", camp + Vector3(1.0, 1.75, 1.0), s25.ground(s25.MIST) + Vector3(0, 1.5, 0))
	await _shot("s25_6_from_basin", s25.ground(s25.MIST) + Vector3(18, 2.0, -18), camp + Vector3(0, 2, 0))
	p.visible = true
	# Town after the inn night.
	c.submit_now("cap:town", {"type": "batch", "commands": [{"type": "beat", "beat": "OPEN_DONE"}, {"type": "flag", "flag": "ford_arrived"},
		{"type": "flag", "flag": "toast_seen"}, {"type": "flag", "flag": "S25_complete"}]})
	await lib.unload_scene(); await lib.load_scene()
	c = lib.campaign(); d = lib.op2(); p = lib.player()
	var dena: Node3D = d.get("npcs")["OPEN_DENA"]
	await _play_shot("s26_1_dena_mark_hud", dena.global_position + Vector3(-2.2, 0, -2.0), dena.global_position)
	c.submit_now("cap:s26", {"type": "batch", "commands": [{"type": "flag", "flag": "S26_accepted"}, {"type": "flag", "flag": "S26_inspected"},
		{"type": "flag", "flag": "S26_sign_skin"}, {"type": "flag", "flag": "S26_sign_crumbs"}, {"type": "flag", "flag": "S26_sign_gap"}, {"type": "flag", "flag": "S26_signs"}]})
	var s26: Node = _side(d, "S26")
	(s26.get("lizard") as Node3D).visible = true
	p.visible = false
	await _shot("s26_2_cupboard", s26.at(Vector3(-1.2, 1.6, -2.0)), s26.at(s26.CUPBOARD) + Vector3(0, 0.9, 0))
	await _shot("s26_3_signs_lizard", s26.at(Vector3(-2.2, 1.1, -1.0)), s26.at(s26.SIGNS[2].at))
	await _shot("s26_4_lizard_close", s26.at(Vector3(-3.1, 0.45, -0.2)), s26.at(s26.SIGNS[2].at + Vector3(0.25, 0.05, 0.1)))
	p.visible = true
	# S76 and the Ford-side nodes.
	c.submit_now("cap:s76", {"type": "batch", "commands": [{"type": "flag", "flag": "S76_accepted"}, {"type": "flag", "flag": "SQ_ORE_accepted"}]})
	var s76: Node = _side(d, "S76")
	await _play_shot("s76_1_tracks_hud", s76.ground(s76.TRACKS[0]) + Vector3(2, 0, 6), s76.ground(s76.TRACKS[1]))
	p.visible = false
	await _shot("s76_2_track_close", s76.ground(s76.TRACKS[0]) + Vector3(0.8, 1.3, 1.6), s76.ground(s76.TRACKS[0]))
	for id: String in s76.get("hunters"):
		(s76.get("hunters")[id] as Node3D).call("wake")
	await _shot("s76_3_den_pack", s76.ground(s76.DEN) + Vector3(-9, 2.5, 6), s76.ground(s76.DEN) + Vector3(0, 0.6, 0))
	await _shot("s76_4_pasture_road", s76.ground(Vector2(426, 258)) + Vector3(0, 4.5, 0), s76.ground(Vector2(404, 170)))
	await _shot("ford_nodes", s76.ground(Vector2(380, 196)) + Vector3(0, 2.2, 0), s76.ground(Vector2(397, 196)) + Vector3(0, 1.2, 0))
	print("SQCAP RESULT PASS")
	quit(0)
