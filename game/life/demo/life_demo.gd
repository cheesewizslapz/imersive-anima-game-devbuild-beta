extends Node3D
## Life systems demo (Claude, Oct 11, 2026): placeholder shapes showing every life piece working together.
## A stand-in player walks a loop: in through the door (the pet runs to greet), past the terminal (it
## celebrates and the progress rail lights one more orb), the card, the holotable (it presses E: map/globe),
## the workbench, the gear rack and the skill tree, then out again. Night comes every 30 s.
## Keys: N day/night, C camera (overview / follow), F celebrate, + / - progress level, Esc quit.
## Debug: `-- --life-shots=/abs/dir` saves a day and a night picture from two views, then quits.

@export var walker_path: NodePath = ^"Player"
@export var terminal_heartbeat_path: NodePath = ^"Stations/station_terminal/TerminalHeartbeat"
@export var rail_animator_path: NodePath = ^"Stations/station_progress_rail/StationAnimator"
@export var day_night_path: NodePath = ^"DayNight"
## Seconds between automatic day/night flips (0 = off, follow the real clock).
@export var auto_flip_seconds: float = 30.0
## Waypoint index of the walker's stop at the terminal.
@export var terminal_stop: int = 2

var camera: Camera3D
var follow: bool = false
var log_label: Label
var _orbit: float = 0.6
var _flip_timer: float = 0.0
var _lines: PackedStringArray = PackedStringArray()


func _ready() -> void:
	camera = get_node_or_null(^"DemoCamera") as Camera3D
	if camera:
		camera.make_current()
	_flip_timer = auto_flip_seconds
	var walker := get_node_or_null(walker_path) as DemoWalker
	if walker:
		walker.reached.connect(_on_walker_reached)
	LifeEvents.bus().happened.connect(_on_life_event)
	_make_hud()
	for a: String in OS.get_cmdline_user_args():
		if a.begins_with("--life-shots="):
			_shots.call_deferred(a.trim_prefix("--life-shots="))


func _process(delta: float) -> void:
	if auto_flip_seconds > 0.0:
		_flip_timer -= delta
		if _flip_timer <= 0.0:
			_flip_timer = auto_flip_seconds
			var dn := get_node_or_null(day_night_path) as DayNightController
			if dn:
				dn.flip()
	if camera == null:
		return
	var walker := get_node_or_null(walker_path) as Node3D
	if follow and walker:
		var back := walker.global_transform.basis.z.normalized()
		var want := walker.global_position + back * 5.5 + Vector3.UP * 3.2
		camera.global_position = camera.global_position.lerp(want, 1.0 - exp(-3.0 * delta))
		camera.look_at(walker.global_position + Vector3.UP * 1.2, Vector3.UP)
	else:
		_orbit += delta * 0.05
		camera.global_position = Vector3(cos(_orbit) * 24.0, 15.0, sin(_orbit) * 24.0 + 2.0)
		camera.look_at(Vector3(0, 0.5, 2.0), Vector3.UP)


func _unhandled_key_input(event: InputEvent) -> void:
	var k := event as InputEventKey
	if k == null or not k.pressed or k.echo:
		return
	match k.physical_keycode:
		KEY_C:
			follow = not follow
		KEY_F:
			_celebrate()
		KEY_EQUAL, KEY_KP_ADD:
			_level_step(1)
		KEY_MINUS, KEY_KP_SUBTRACT:
			_level_step(-1)
		KEY_ESCAPE:
			get_tree().quit()


func _on_walker_reached(index: int) -> void:
	if index == terminal_stop:
		_celebrate()
		_level_step(1)


func _celebrate() -> void:
	var hb := get_node_or_null(terminal_heartbeat_path) as TerminalHeartbeat
	if hb:
		hb.celebrate()


func _level_step(d: int) -> void:
	var rail := get_node_or_null(rail_animator_path) as StationAnimator
	if rail:
		var n := rail.level + d
		if n > 10:
			n = 1
		rail.level = clampi(n, 0, 10)


func _on_life_event(what: StringName, _source: Node, data: Dictionary) -> void:
	if what != &"spoke" or log_label == null:
		return
	_lines.append("%s: %s" % [data.get("kind", "?"), data.get("text", "")])
	if _lines.size() > 6:
		_lines.remove_at(0)
	log_label.text = "\n".join(_lines)


func _make_hud() -> void:
	var layer := CanvasLayer.new()
	layer.name = "Hud"
	add_child(layer)
	var keys := Label.new()
	keys.text = "LIFE DEMO (placeholders)   N day/night   C camera   F celebrate   + / - progress   Esc quit"
	keys.position = Vector2(14, 10)
	keys.add_theme_font_size_override("font_size", 16)
	keys.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	layer.add_child(keys)
	log_label = Label.new()
	log_label.position = Vector2(14, 40)
	log_label.add_theme_font_size_override("font_size", 14)
	log_label.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	log_label.modulate = Color(1, 1, 1, 0.85)
	layer.add_child(log_label)


## Saves a day and a night picture from two views, then quits (for previews on a headless machine).
func _shots(dir: String) -> void:
	DirAccess.make_dir_recursive_absolute(dir)
	auto_flip_seconds = 0.0
	var dn := get_node_or_null(day_night_path) as DayNightController
	var views: Array[Array] = [[Vector3(16, 11, 22), Vector3(0, 0.5, 3)], [Vector3(-4.5, 3.2, 11), Vector3(0.5, 1.3, 2)]]
	for mood: float in [0.0, 1.0]:
		if dn:
			dn.snap_to(mood)
		# let the scene play for a while so things are mid-motion (and night life has crawled out)
		await get_tree().create_timer(5.0 if mood < 0.5 else 3.0).timeout
		_celebrate()
		await get_tree().create_timer(0.5).timeout
		for i: int in views.size():
			camera.global_position = views[i][0]
			camera.look_at(views[i][1], Vector3.UP)
			set_process(false)
			for f: int in 3:
				await get_tree().process_frame
			await RenderingServer.frame_post_draw
			var path := "%s/life_demo_%d_%s.png" % [dir, i, "night" if mood > 0.5 else "day"]
			get_viewport().get_texture().get_image().save_png(path)
			print("LIFE shot ", path)
	get_tree().quit()
