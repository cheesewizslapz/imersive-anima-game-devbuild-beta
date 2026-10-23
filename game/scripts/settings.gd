extends Node
## Settings autoload (adapted from the test bed's Settings, Oct 11, 2026). Input actions live in project.godot; this
## only adds an action that is missing (so old saves and tests never break).
## Other nodes listen to `changed`.
## menus_v1 (Oct 11): the values now live in the settings registry (autoload SettingsRegistry,
## scripts/ui/settings_registry.gd, file user://settings.cfg with a schema_version). This script is a thin front so
## every existing caller keeps working: get_v / set_v / reset_all, `fov`, `mouse_sensitivity`, `changed`. The old
## file's values are migrated in by the registry. SPEC is kept for anything that still lists the old F2 values.

signal changed

const SAVE_PATH: String = "user://settings.cfg"

## The old F2 values: [key, label, default, min, max, step, section]. They are registry entries now.
const SPEC: Array = [
	["cam_distance", "Camera distance (m)", 2.8, 1.2, 6.0, 0.1, "View"],
	["invert_y", "Invert mouse Y", false, null, null, null, "View"],
	["render_scale", "3D render scale (FSR below 1.0)", 1.0, 0.5, 1.0, 0.05, "Performance"],
	["max_fps", "Max FPS (0 = no cap)", 0.0, 0.0, 240.0, 10.0, "Performance"],
	["vsync", "V-Sync", true, null, null, null, "Performance"],
	["shadows", "Sun shadows", true, null, null, null, "Graphics"],
	["glow", "Bloom on bright emitters", true, null, null, null, "Graphics"],
	["lamps", "Lamp brightness", 1.0, 0.3, 2.5, 0.05, "Light & colour"],
	["ambient", "Ambient light", 1.0, 0.3, 2.5, 0.05, "Light & colour"],
	["sun", "Sunlight", 1.0, 0.0, 2.0, 0.05, "Light & colour"],
	# picker_grid (Oct 11): K normally cycles only the playable group; on = every character
	["k_cycles_all", "K cycles every character (not just playable)", false, null, null, null, "Characters"],
	["show_test_bodies", "Show test bodies (debug)", false, null, null, null, "Characters"],   # v4.0 (bugs40)
]

var fov: float:
	get:
		return float(SettingsRegistry.get_value("fov"))
	set(v):
		SettingsRegistry.set_value("fov", clampf(v, 50.0, 110.0))
var mouse_sensitivity: float:
	get:
		return float(SettingsRegistry.get_value("mouse_sensitivity"))
	set(v):
		SettingsRegistry.set_value("mouse_sensitivity", clampf(v, 0.0005, 0.01))
## The old F2 values by key (a mirror of the registry, kept for old readers).
var values: Dictionary = {}

const ACTIONS: Dictionary = {
	"move_forward": [KEY_W],
	"move_back": [KEY_S],
	"move_left": [KEY_A],
	"move_right": [KEY_D],
	"run": [KEY_SHIFT],
	"jump": [KEY_SPACE],
	"tree_climb": [KEY_Z],
	"tree_build": [KEY_INSERT],
	"tree_place": [KEY_ENTER],
	"tree_rotate": [KEY_PAGEUP],
	"tree_remove": [KEY_DELETE],
	"autorun": [KEY_NUMLOCK],
	"menu": [KEY_ESCAPE],
	"use": [KEY_E],
	"third_person": [KEY_C],
	"help": [KEY_F1],
	"settings_panel": [KEY_F2],
	"perf_overlay": [KEY_F3],
	# avatar (Oct 11): combat test bed and character switching
	"attack": [KEY_F],
	"special": [KEY_R],
	"roll": [KEY_CTRL],
	"guard": [KEY_Q],
	"switch_character": [KEY_K],
	# menus_v1 (Oct 11): saving and the skill slots (slots, so stances can remap what they do later)
	"quicksave": [KEY_F5],
	"quickload": [KEY_F9],
	"mark_location": [KEY_F6],
	"skill_1": [KEY_1],
	"skill_2": [KEY_2],
	"skill_3": [KEY_3],
	"skill_4": [KEY_4],
}


func _ready() -> void:
	_register_actions()
	SettingsRegistry.changed.connect(_on_registry_changed)
	_mirror()


func _register_actions() -> void:
	for action: String in ACTIONS:
		if InputMap.has_action(action):
			continue
		InputMap.add_action(action)
		for key: int in ACTIONS[action]:
			var ev := InputEventKey.new()
			ev.physical_keycode = key as Key
			InputMap.action_add_event(action, ev)


func _on_registry_changed() -> void:
	_mirror()
	changed.emit()


func _mirror() -> void:
	for s: Array in SPEC:
		values[s[0]] = SettingsRegistry.get_value(str(s[0]))


func set_fov(value: float) -> void:
	fov = value


func set_mouse_sensitivity(value: float) -> void:
	mouse_sensitivity = value


func get_v(key: String) -> Variant:
	if SettingsRegistry.has_setting(key):
		return SettingsRegistry.get_value(key)
	for s: Array in SPEC:
		if s[0] == key:
			return s[2]
	return null


func set_v(key: String, value: Variant) -> void:
	if SettingsRegistry.has_setting(key):
		SettingsRegistry.set_value(key, value)
	else:
		push_warning("Settings: unknown key '%s'" % key)


func reset_all() -> void:
	SettingsRegistry.reset_all()


func load_settings() -> void:
	SettingsRegistry.load_file()
	SettingsRegistry.apply_all()
	_on_registry_changed()


func save_settings() -> void:
	SettingsRegistry.save_now()
