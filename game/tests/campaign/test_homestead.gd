extends SceneTree
## Homestead module test (build-1-40 A3, 2026-10-20). Suite job "homestead", prefix HOMESTEAD.
##   python -I tests/run_suite.py --job homestead
## A new adventure (a scratch profile) starts at opening_home in the hub. Checks: the homestead module mounts once at the
## pilot origin (-1496, -14.354, 904); it adds no ground of its own (no HeightMapShape3D, no pilot ground patch, Terrain3D
## is the only ground and its heights match the pilot's terrain.f32 sample); no WorldEnvironment / DirectionalLight / pilot
## audio bus of its own; its lights are in the day/night groups with at most one shadow; the camp_human placeholders are
## gone; the player spawns standing on the house floor; at least 8 trees and 3 ore seams exist and each has a walkable
## stance in tool reach. Saves, roster, inventory and profiles live in a scratch user:// folder.

const DIR := "user://homestead_test"
const HUB := "res://scenes/hub/hub_main.tscn"
const ORIGIN := Vector3(-1496.0, -14.354, 904.0)
const OURS: Array[String] = ["scripts/homestead/", "scripts/gathering_motion/", "scripts/campaign/interaction.gd", "scripts/hub_main.gd",
	"scripts/player.gd", "terrain3d_toon.gdshader", "tests/campaign/test_homestead.gd"]


class Catcher extends Logger:
	var ours: PackedStringArray = PackedStringArray()
	var files: Array[String] = []

	func _log_error(_function: String, file: String, line: int, code: String, rationale: String, _editor_notify: bool, error_type: int, _script_backtraces: Array[ScriptBacktrace]) -> void:
		for f: String in files:
			if file.contains(f) or code.contains(f) or rationale.contains(f):
				ours.append("%s %s:%d %s %s" % ["WARNING" if error_type == ERROR_TYPE_WARNING else "ERROR", file, line, code, rationale])
				return

	func _log_message(_message: String, _error: bool) -> void:
		pass


var catcher: Catcher = Catcher.new()
var fails := 0


func _initialize() -> void:
	catcher.files = OURS
	OS.add_logger(catcher)
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("HOMESTEAD %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _secs(s: float) -> void:
	var t0 := Time.get_ticks_msec()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < s:
		await process_frame


func _isolate() -> void:
	for sub: String in ["characters", "saves", "mirror", "photos", "profiles"]:
		DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR.path_join(sub)))
	var roster := root.get_node("CharacterRoster")
	roster.set("path", DIR + "/characters/roster.json")
	roster.set("saves_dir_override", DIR + "/saves/")
	roster.call("load_roster")
	var inv := root.get_node("Inventory")
	(inv.get("bags") as Dictionary).clear()
	inv.set("path", DIR + "/characters/inventory.json")
	var saves := root.get_node("SaveManager")
	saves.set("save_dir", DIR + "/saves/")
	saves.set("autosave_enabled", false)
	root.get_node("SaveMirror").set("folder_override", DIR + "/mirror/")
	root.get_node("GamePhotos").set("folder_override", DIR + "/photos/")
	root.get_node("Campaign").set("profiles_dir", DIR + "/profiles/")
	ProjectSettings.set_setting("anima/flora/density", 0.25)
	ProjectSettings.set_setting("anima/flora/jungle_radius", 300.0)


func _descendant_of(o: Object, top: Node) -> bool:
	var n := o as Node
	while n:
		if n == top:
			return true
		n = n.get_parent()
	return false


func _ray(from: Vector3, to: Vector3, exclude: Array[RID] = []) -> Dictionary:
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = exclude
	return (current_scene as Node3D).get_world_3d().direct_space_state.intersect_ray(q)


func _run() -> void:
	await process_frame
	var camp := root.get_node_or_null("Campaign")
	_check(camp != null, "the Campaign autoload exists")
	if camp == null:
		return _end()
	_isolate()
	var cr: Dictionary = camp.call("create_profile", {"name": "Homestead Tester", "body": "warrior_orange"})
	var ok_start: bool = await root.get_node("Loader").call("start_game", {"profile": str(cr.get("profile", "")), "uid": str(cr.get("uid", "")), "spawn": "opening_home"})
	await _frames(30)
	var player := get_first_node_in_group(&"player") as CharacterBody3D
	_check(bool(cr.get("ok", false)) and ok_start and player != null and current_scene != null and current_scene.scene_file_path == HUB,
		"a new adventure is playing in the hub", str(cr))
	if player == null or current_scene == null:
		return _end()

	# --- the module: one mount at the pilot origin ---
	var homes: Array[Node] = current_scene.find_children("Homestead", "Node3D", false, false)
	var home := homes[0] as Node3D if homes.size() == 1 else null
	_check(home != null and home.get_parent() == current_scene, "exactly one Homestead module, mounted on the hub", "%d found" % homes.size())
	if home == null:
		return _end()
	_check(home.global_position.distance_to(ORIGIN) < 0.001 and home.global_basis.is_equal_approx(Basis.IDENTITY),
		"the module root is at world (-1496, -14.354, 904), unrotated", str(home.global_position))
	var site_cfg: Dictionary = home.get("cfg")
	var o: Array = site_cfg.get("origin_world_xyz", [])
	_check(o.size() == 3 and Vector3(float(o[0]), float(o[1]), float(o[2])).is_equal_approx(ORIGIN), "site.json origin_world_xyz is the same origin", str(o))

	# --- no second ground ---
	var heightmaps := 0
	var pilot_ground: Array[String] = []
	for c: Node in home.find_children("*", "CollisionShape3D", true, false):
		if (c as CollisionShape3D).shape is HeightMapShape3D:
			heightmaps += 1
	for nm: String in ["InstalledGroundPatch", "GroundCollision"]:
		if home.find_child(nm, true, false):
			pilot_ground.append(nm)
	var all_hm := 0
	for c: Node in current_scene.find_children("*", "CollisionShape3D", true, false):
		if (c as CollisionShape3D).shape is HeightMapShape3D:
			all_hm += 1
	_check(heightmaps == 0 and pilot_ground.is_empty(), "the homestead adds no ground collider or ground mesh of its own (Terrain3D is the ground)",
		"heightmaps in module %d, pilot ground nodes %s, heightmap shapes in the whole scene %d" % [heightmaps, pilot_ground, all_hm])
	var floor_hit := _ray(ORIGIN + Vector3(30.0, 30.0, -20.0), ORIGIN + Vector3(30.0, -30.0, -20.0))
	_check(not floor_hit.is_empty() and not _descendant_of(floor_hit.get("collider"), home),
		"open forest ground 36 m from the house is Terrain3D collision, not a homestead body",
		str(floor_hit.get("collider")) if not floor_hit.is_empty() else "no hit")
	# Terrain3D heights against the pilot's terrain.f32 (pilot-local heights + origin y)
	var t3d: Node = current_scene.get_node_or_null(^"Terrain/Terrain3D")
	var tdata: Object = t3d.get("data") if t3d else null
	var worst := 0.0
	var samples := 0
	if tdata and tdata.has_method("get_height"):
		for i in 60:
			var lx := -120.0 + float((i * 37) % 240)
			var lz := -120.0 + float((i * 53) % 240)
			var expect := float(home.call("height_at", lx, lz)) + ORIGIN.y
			var got := float(tdata.call("get_height", Vector3(ORIGIN.x + lx, 0.0, ORIGIN.z + lz)))
			worst = maxf(worst, absf(got - expect))
			samples += 1
	_check(samples == 60 and worst < 0.05, "Terrain3D heights match the pilot terrain.f32 at 60 points (within 5 cm)", "worst %.4f m over %d" % [worst, samples])

	# --- lighting and audio belong to the game ---
	var envs := current_scene.find_children("*", "WorldEnvironment", true, false).size()
	var suns_in_home := home.find_children("*", "DirectionalLight3D", true, false).size()
	var envs_in_home := home.find_children("*", "WorldEnvironment", true, false).size()
	_check(envs == 1 and suns_in_home == 0 and envs_in_home == 0, "one WorldEnvironment in the scene; the homestead adds no environment or sun", "envs %d" % envs)
	var lights: Array = home.get("lights")
	var shadowed := 0
	var grouped := 0
	for l: Light3D in lights:
		if l.shadow_enabled:
			shadowed += 1
		if l.is_in_group(&"lamps") or l.is_in_group(&"night_lights"):
			grouped += 1
	var all_omni := home.find_children("*", "OmniLight3D", true, false).size()
	_check(lights.size() == 4 and all_omni == 4 and grouped == 4 and shadowed <= 1, "the 4 homestead lights are in the day/night groups, at most one casts shadows",
		"lights %d, omni %d, grouped %d, shadowed %d" % [lights.size(), all_omni, grouped, shadowed])
	_check(AudioServer.get_bus_index("PilotForest") < 0 and AudioServer.get_bus_index("PilotWork") < 0, "no pilot audio buses")
	_check(auto_accept_quit, "the window still closes normally (auto_accept_quit untouched)")

	# --- camp_human placeholders are gone ---
	await _secs(4.0)   # layout_world places a few blocks per frame
	var camps: Array[String] = []
	for n: Node in current_scene.find_children("camp_human*", "Node3D", true, false):
		if (n as Node3D).global_position.distance_to(ORIGIN) < 40.0:
			camps.append(n.name)
	_check(camps.is_empty(), "no camp_human placeholder within 40 m of the house", str(camps))

	# --- the player stands on the house floor ---
	var floor_top := float(home.call("floor_world_y")) + 0.08
	var down := _ray(player.global_position + Vector3(0, 0.5, 0), player.global_position + Vector3(0, -2.0, 0), [player.get_rid()])
	var on_house := not down.is_empty() and _descendant_of(down.get("collider"), home)
	_check(player.is_on_floor() and absf(player.global_position.y - floor_top) < 0.15 and on_house and Vector2(player.global_position.x - ORIGIN.x, player.global_position.z - ORIGIN.z).length() < 1.5,
		"the adventure starts standing on the homestead floor at opening_home",
		"at %s, on_floor %s, floor top %.3f, ground %s" % [player.global_position, player.is_on_floor(), floor_top, str(down.get("collider")) if not down.is_empty() else "none"])
	var y0 := player.global_position.y
	await _secs(1.5)
	_check(absf(player.global_position.y - y0) < 0.05 and player.is_on_floor(), "and stays there (no fall through the floor)", "%.3f -> %.3f" % [y0, player.global_position.y])

	# --- gathering nodes: present and reachable ---
	var res: Node = home.get("starter_resources")
	var nodes: Array = res.get("nodes") if res else []
	var trees := 0
	var ores := 0
	var unreachable: Array[String] = []
	for node: Dictionary in nodes:
		if str(node.item) == "M_WOODCUTTING_01":
			trees += 1
		elif str(node.item) == "M_MINING_01":
			ores += 1
		# Reachable = some walkable spot round the node (16 bearings x 5 distances) puts its work face within tool reach.
		var root3: Vector3 = (node.root as Node3D).global_position
		var why := "no walkable stance in reach"
		for k in 16:
			var dir := Vector3(cos(TAU * k / 16.0), 0.0, sin(TAU * k / 16.0))
			for dist: float in [0.8, 1.0, 1.2, 1.4, 1.7]:
				var stand := root3 + dir * dist
				var g := _ray(stand + Vector3(0, 3.0, 0), stand + Vector3(0, -3.0, 0), [player.get_rid()])
				if g.is_empty() or (g.normal as Vector3).y < 0.7 or _descendant_of(g.get("collider"), node.root):
					continue
				stand.y = (g.position as Vector3).y
				var surf: Dictionary = res.call("_working_surface", node, stand)
				if bool(res.call("_within_work_reach", surf, stand)):
					why = ""
					break
			if why == "":
				break
		if why != "":
			unreachable.append("%s: %s" % [node.id, why])
	_check(trees >= 8 and ores >= 3, "at least 8 Thaelun trees and 3 Veyrite seams", "%d trees, %d ore" % [trees, ores])
	_check(unreachable.is_empty() and nodes.size() == trees + ores and nodes.size() > 0, "every node has a walkable stance (not on the node itself) within tool reach", str(unreachable))

	_check(catcher.ours.is_empty(), "no script errors or warnings from the homestead, gathering, hub or player scripts", " / ".join(catcher.ours).left(900))
	camp.call("leave_profile")
	_end()


func _end() -> void:
	print("HOMESTEAD RESULT %s  (%d failures)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
