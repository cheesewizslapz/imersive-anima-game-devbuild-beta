extends Node
## Preview pictures of travel (travel helper, Oct 11, 2026): plays a trip and saves a picture at each step.
##   godot --path <project> res://scenes/tools/capture_travel.tscn -- --no-bake --day --out=<folder> [--part=hub|nile|home|all]
## Pictures: 00 the holotable's hint, 01 the travel panel with the globe turned to Sefarrun, 02 the confirm box,
## 03/04 the portal swirl (held at 45 % and 85 %), 05 the loading card, 06 arriving in Sefarrun, 07 the beacon with
## its "E: travel home" hint, 08 the loading card on the way home, 09 back at the hub.
## The portal is held still for the swirl pictures (a software renderer draws a frame far slower than the swirl).
## --part splits the trip into three runs so a small machine never holds two big scenes at once: hub (00-05, stops
## at the loading card), nile (starts in region 2: 06-08), home (starts in the hub at its arrival point: 09).

const HUB := "res://scenes/hub/hub_main.tscn"
const NILE := "res://scenes/regions/nile_main.tscn"

var out_dir: String = "user://travel_previews"
var part: String = "all"
var density: float = 0.1
var reach: float = 300.0


func _ready() -> void:
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--out="):
			out_dir = a.trim_prefix("--out=")
		elif a.begins_with("--part="):
			part = a.trim_prefix("--part=")
		elif a.begins_with("--density="):
			density = a.trim_prefix("--density=").to_float()
	DirAccess.make_dir_recursive_absolute(out_dir)
	if part == "nile":
		_run_nile.call_deferred()
	elif part == "home":
		_run_home.call_deferred()
	else:
		_run.call_deferred()


func _start(path: String) -> Node:
	var tree := get_tree()
	var scene := (load(path) as PackedScene).instantiate()
	scene.set_meta(&"flora_density", density)
	scene.set_meta(&"flora_reach", reach)
	tree.root.add_child(scene)
	tree.current_scene = scene
	return scene


func _run_nile() -> void:
	var shell := _start(NILE) as RegionShell
	await _wait(3.0, 10)
	await _nile_part(shell)
	print("CAPTURE done: ", out_dir)
	get_tree().quit()


func _run_home() -> void:
	var hub := _start(HUB)
	await _wait(2.0, 8)
	_quiet_hud(hub)
	var p := hub.get_node("Player") as Player
	p.global_transform = AnimaTravelPoints.arrival_transform("hub")
	await _wait(2.0, 8)
	await _shot("09_home_arrival")
	print("CAPTURE done: ", out_dir)
	get_tree().quit()


func _run() -> void:
	var tree := get_tree()
	var hub := _start(HUB) as Node3D
	await _wait(2.0, 8)
	var player := hub.get_node("Player") as Player
	_quiet_hud(hub)
	player.global_position = Vector3(-14.0, 0.6, 37.1)   # gazebo v2 (Oct 12): on the deck, by the floor projector
	player.rotation.y = deg_to_rad(132.0)
	await _wait(1.5, 6)
	await _shot("00_holotable_hint")
	var ht := hub.find_child("HolotableTravel", true, false) as HolotableTravel
	ht.open()
	await _wait(2.5, 8)
	await _shot("01_travel_panel")
	ht.panel.pick()
	await _wait(0.8, 4)
	await _shot("02_travel_confirm")
	ht.panel.confirm()
	await tree.process_frame
	var portal := AnimaTravel.portal
	await _swirl_shots(portal, "03_portal_swirl", "04_portal_swirl_deep")
	await _card_shot(portal, "05_portal_card")
	if part == "hub":
		print("CAPTURE done: ", out_dir)
		tree.quit()
		return
	while is_instance_valid(portal):
		await tree.process_frame
	await _wait(2.0, 6)
	await _nile_part(tree.current_scene as RegionShell)
	print("CAPTURE done: ", out_dir)
	tree.quit()


func _nile_part(shell: RegionShell) -> void:
	var tree := get_tree()
	_quiet_hud(shell)
	await _shot("06_nile_arrival")
	if shell and not shell.beacons.is_empty():
		var b := shell.beacons[0]
		var p := shell.player
		var away := Vector3(-575.0 - b.global_position.x, 0.0, -48.0 - b.global_position.z).normalized()
		p.global_position = b.global_position + away * 2.6 + Vector3.UP * 0.05
		p.look_at(Vector3(b.global_position.x, p.global_position.y, b.global_position.z), Vector3.UP)
		p.rotate_y(deg_to_rad(-28.0))
		await _wait(1.5, 6)
		await _shot("07_nile_beacon")
		b.use()
		await tree.process_frame
		var portal := AnimaTravel.portal
		await _card_shot(portal, "08_portal_card_home")
		if part == "nile":
			return
		while is_instance_valid(portal):
			await tree.process_frame
		await _wait(2.0, 6)
		_quiet_hud(tree.current_scene)
		await _shot("09_home_arrival")


## Holds the portal still at two points of the swirl and takes a picture of each.
func _swirl_shots(portal: TravelPortal, a: String, b: String) -> void:
	if portal == null:
		return
	portal.process_mode = Node.PROCESS_MODE_DISABLED
	portal.call("_set_progress", 0.45)
	portal.call("_set_flash", 0.0)
	await _wait(0.3, 3)
	await _shot(a)
	portal.call("_set_progress", 0.85)
	portal.call("_set_flash", 0.25)
	await _wait(0.3, 3)
	await _shot(b)
	portal.process_mode = Node.PROCESS_MODE_ALWAYS


## Waits for the loading card (after the flash) and takes its picture.
func _card_shot(portal: TravelPortal, name_: String) -> void:
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(portal) and Time.get_ticks_msec() - t0 < 60000:
		var swirl := portal.get("_swirl") as Control
		if bool(get_node("/root/Loader").call("is_showing")) and swirl and not swirl.visible:
			break
		await get_tree().process_frame
	if is_instance_valid(portal):
		portal.process_mode = Node.PROCESS_MODE_DISABLED
		await _wait(0.4, 3)
		await _shot(name_)
		portal.process_mode = Node.PROCESS_MODE_ALWAYS


func _quiet_hud(scene: Node) -> void:
	var hud := scene.get_node_or_null(^"Hud") as Hud if scene else null
	if hud:
		hud.status.visible = false
		hud.message.visible = false


func _wait(seconds: float, frames: int) -> void:
	var t0 := Time.get_ticks_msec()
	var n := 0
	while n < frames or float(Time.get_ticks_msec() - t0) / 1000.0 < seconds:
		await get_tree().process_frame
		n += 1


func _shot(file: String) -> void:
	await RenderingServer.frame_post_draw
	var img := get_viewport().get_texture().get_image()
	var path := out_dir.path_join(file + ".png")
	img.save_png(path)
	print("CAPTURE ", path, " ", img.get_size())
