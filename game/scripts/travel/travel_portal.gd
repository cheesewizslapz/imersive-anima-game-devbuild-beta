class_name TravelPortal
extends CanvasLayer
## The portal moment (travel helper, Oct 11, 2026): a short teal and violet swirl that sucks the screen into a
## vortex and flashes white, the loading screen (start, Oct 12: the Loader's, with the destination's name and a line
## about it, a tip and a real progress bar) while the next scene loads in the background, then the swirl plays
## backward so the new scene untwists into view. Same effect both ways (out to a region, home). The load itself goes
## through the Loader (scripts/ui/loader.gd): the one place every load goes through. (Reached by node path, not by the
## autoload's global name: tests that compile this script before the autoloads exist would not find the name.)
##
## Start it with AnimaTravel.go(get_tree(), "nile"); this node lives on the SceneTree root (not in the scene), so it
## survives the scene change. It frees itself when done and emits `finished`.
##
## Timing (normal case): swirl 0.75 s, card at least 0.6 s (longer if loading takes longer), untwist 0.65 s.
## The loading screen stays up until the new scene's player stands on the ground and, if the scene has a `bake_finished`
## property (the hub's bounce-light bake), until that is true.

signal finished(region_id: String, ok: bool)
signal stage_changed(stage: String)

const SWIRL_SHADER := preload("res://scenes/travel/portal_swirl.gdshader")

@export var swirl_in_time: float = 0.75
@export var min_card_time: float = 0.6
@export var reveal_time: float = 0.65
@export var settle_timeout: float = 12.0

var region_id: String = ""
var spawn: String = ""
var from_region: String = ""
var scene_path: String = ""
## idle, swirl_in, card, change, arrive, reveal, done, failed
var stage: String = "idle"
var ok: bool = false
## Seconds spent in each stage (for tests and the README).
var timings: Dictionary = {}
var load_progress: float = 0.0
var new_scene: Node = null

var _swirl: ColorRect
var _swirl_mat: ShaderMaterial
var _t_stage: int = 0


func _init() -> void:
	layer = 100
	process_mode = Node.PROCESS_MODE_ALWAYS


func _ready() -> void:
	_build()
	get_viewport().size_changed.connect(_layout)
	_layout()


## The Loader autoload.
func _loader() -> Node:
	return get_node(^"/root/Loader")


## Begins the trip (AnimaTravel.go calls this right after adding the node to the tree root).
func start(to_region: String, spawn_name: String = "") -> void:
	region_id = to_region
	spawn = spawn_name
	from_region = AnimaTravel.current_region(get_tree())
	scene_path = AnimaTravelPoints.scene_path(region_id)
	_run()


func _run() -> void:
	var tree := get_tree()
	_set_controls(tree.current_scene, false)
	# 1) start loading at once, so it overlaps the swirl
	_loader().call("request", scene_path)   # (a request that cannot start is retried as a plain load by Loader.load_packed)
	# 2) the swirl into the vortex, ending in a white flash
	_stage("swirl_in")
	_swirl.visible = true
	_swirl_mat.set_shader_parameter("spin_dir", 1.0)
	var tw := create_tween().set_parallel(true)
	tw.tween_method(_set_progress, 0.0, 1.0, swirl_in_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_method(_set_flash, 0.0, 1.0, 0.18).set_delay(maxf(swirl_in_time - 0.18, 0.0))
	await tw.finished
	# 3) the loading card comes out of the flash
	_stage("card")
	var words: Dictionary = _loader().call("destination_opts", region_id, from_region)
	words["instant"] = true          # it comes up under the white flash
	words["hold_controls"] = false   # this portal holds the player itself (_set_controls)
	_loader().call("show_screen", words)
	var card_t0 := Time.get_ticks_msec()
	var fade_flash := create_tween()
	fade_flash.tween_method(_set_flash, 1.0, 0.0, 0.2)
	fade_flash.tween_callback(func() -> void: _swirl.visible = false)
	var ps: PackedScene = await _wait_for_load()
	while float(Time.get_ticks_msec() - card_t0) / 1000.0 < min_card_time:
		await tree.process_frame
	if ps == null:
		await _fail("The path collapsed: %s could not be loaded." % scene_path)
		return
	_loader().call("set_progress", 0.9)
	# 4) change scene; the arriving scene (RegionShell) or this portal puts the player down
	_stage("change")
	AnimaTravel.arrival_handled = false
	AnimaTravel.arrival = null
	AnimaTravelPoints._pending = {"region": region_id, "spawn": spawn, "transform": AnimaTravelPoints.arrival_transform(region_id, spawn), "from": from_region}
	tree.paused = false   # a menu left open must not freeze the next scene
	var cerr := tree.change_scene_to_packed(ps)
	if cerr != OK:
		AnimaTravelPoints._pending = {}
		await _fail("The path collapsed: scene change failed (error %d)." % cerr)
		return
	await tree.scene_changed
	new_scene = tree.current_scene
	_stage("arrive")
	_set_controls(new_scene, false)
	if not AnimaTravel.arrival_handled:
		var pend := AnimaTravelPoints.pending_arrival()
		var player := _player_in(new_scene)
		if player and not pend.is_empty():
			TravelArrival.place(player, pend["transform"], new_scene)
			AnimaTravel.arrival_handled = true
	await _wait_for_settle()
	# 5) the new scene untwists into view
	_stage("reveal")
	_swirl.visible = true
	_swirl_mat.set_shader_parameter("spin_dir", -1.0)
	_set_progress(1.0)
	_set_flash(1.0)
	var rv := create_tween().set_parallel(true)
	_loader().call("set_progress", 1.0)
	_loader().call("hide_screen", 0.18)
	rv.tween_method(_set_flash, 1.0, 0.0, 0.22)
	rv.tween_method(_set_progress, 1.0, 0.0, reveal_time).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	await rv.finished
	_swirl.visible = false
	ok = true
	AnimaTravel.last_region = region_id
	_end()


## While travelling, keys, buttons and clicks go nowhere: no Esc menu (it would pause the next scene), no use key,
## no walking.
func _input(event: InputEvent) -> void:
	if stage == "idle" or stage == "done":
		return
	if event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton:
		get_viewport().set_input_as_handled()


func _wait_for_load() -> PackedScene:
	var ps: PackedScene = await _loader().call("load_packed", scene_path)
	load_progress = float(_loader().get("progress"))
	return ps


## Waits until the player stands (TravelArrival.settled) and the scene's bake (if any) is done.
func _wait_for_settle() -> void:
	var t0 := Time.get_ticks_msec()
	var tree := get_tree()
	while float(Time.get_ticks_msec() - t0) / 1000.0 < settle_timeout:
		var arr_ok := AnimaTravel.arrival == null or not is_instance_valid(AnimaTravel.arrival) or AnimaTravel.arrival.done
		var bake: Variant = new_scene.get("bake_finished") if is_instance_valid(new_scene) else null
		var bake_ok: bool = bake == null or bool(bake)
		if arr_ok and bake_ok:
			break
		_loader().call("set_progress", 0.9 + 0.1 * minf(float(Time.get_ticks_msec() - t0) / 1500.0, 1.0))
		await tree.process_frame
	# two frames so the first picture of the new scene is drawn before it untwists
	await tree.process_frame
	await tree.process_frame


func _fail(why: String) -> void:
	_stage("failed")
	push_warning("TravelPortal: " + why)
	_loader().call("say", why)
	await get_tree().create_timer(1.4).timeout
	_swirl.visible = true
	_swirl_mat.set_shader_parameter("spin_dir", -1.0)
	var rv := create_tween().set_parallel(true)
	_loader().call("hide_screen", 0.2)
	rv.tween_method(_set_progress, 1.0, 0.0, reveal_time)
	await rv.finished
	ok = false
	_end()


func _end() -> void:
	_set_controls(get_tree().current_scene, true)
	_stage("done")
	if AnimaTravel.portal == self:
		AnimaTravel.portal = null
	finished.emit(region_id, ok)
	queue_free()


func _stage(s: String) -> void:
	var now := Time.get_ticks_msec()
	if stage != "idle":
		timings[stage] = float(now - _t_stage) / 1000.0
	stage = s
	_t_stage = now
	stage_changed.emit(s)


func _set_controls(scene: Node, on: bool) -> void:
	var p := _player_in(scene)
	if p and "controls_enabled" in p:
		p.set("controls_enabled", on)
		if not on and p.has_method("release_mouse_buttons"):
			p.call("release_mouse_buttons")


func _player_in(scene: Node) -> CharacterBody3D:
	if scene == null or not is_instance_valid(scene):
		return null
	for n: Node in get_tree().get_nodes_in_group(&"player"):
		if n is CharacterBody3D and (n == scene or scene.is_ancestor_of(n)):
			return n as CharacterBody3D
	return null


func _set_progress(v: float) -> void:
	_swirl_mat.set_shader_parameter("progress", v)


func _set_flash(v: float) -> void:
	_swirl_mat.set_shader_parameter("flash", v)


# --- building the screens ------------------------------------------------------------------------------------

func _build() -> void:
	_swirl = ColorRect.new()
	_swirl.name = "Swirl"
	_swirl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_swirl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_swirl_mat = ShaderMaterial.new()
	_swirl_mat.shader = SWIRL_SHADER
	_swirl.material = _swirl_mat
	_swirl.visible = false
	add_child(_swirl)


func _layout() -> void:
	var vs := get_viewport().get_visible_rect().size
	if _swirl_mat:
		_swirl_mat.set_shader_parameter("aspect", vs.x / maxf(vs.y, 1.0))
