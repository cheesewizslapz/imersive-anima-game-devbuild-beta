extends Node
## The HUD's service (hud-build, Oct 14, 2026). Autoload "HudService". Holds:
##  - the HUD look: `tokens` (data/hud/theme_tokens.json) and the one `theme` built from them (themes/hud_theme.gd)
##  - the shipped Layout A (data/hud/layouts/layout_a.json) and the player's moved copy
##    (user://layouts/layout_a.json, JSON so a shared file can never run code)
##  - F8 turns Edit Mode on and off (drag modules, snap, save)
##  - one HUD clock (30 times a second, only while something counts down) that cooldown sweeps and cast bars use,
##    so no widget runs its own per-frame script
##  - the hook into the game: Layout A is added over a game scene as a CanvasLayer named "HudV2".
## Settings live in user://hud/settings.json ({preset, health_style}).

signal preset_changed(preset: String)
signal edit_mode_changed(on: bool)
signal tick(now: float)
signal layout_saved(preset: String)
signal theme_changed

const HudTheme := preload("res://themes/hud_theme.gd")
const HudRootScript := preload("res://scripts/hud/hud_root.gd")
const GameBridge := preload("res://scripts/hud/game_bridge.gd")
const PRESETS: Array[String] = ["off", "b", "a"]
const LAYOUT_DIR := "res://data/hud/layouts"
const ANCHORS: Array[String] = ["top_left", "top_center", "top_right", "center_left", "center", "center_right",
	"bottom_left", "bottom_center", "bottom_right"]
const CYCLE_ACTION := "hud_cycle_layout"
const EDIT_ACTION := "hud_edit_mode"

var user_layout_dir: String = "user://layouts"        ## tests point these at their own folder
var settings_path: String = "user://hud/settings.json"
var window_spots_path: String = "user://hud/window_spots.json"   ## where each HUD window was last left (tests point it elsewhere)
var tokens: Dictionary = {}
var theme: Theme
var preset: String = "a"
var health_style: String = "green"
var edit_mode: bool = false
var classic_windows: bool = false     ## true: the menu buttons open the old screens instead of the HUD windows
## HUD window keys (Oct 14 evening, WoW's keys; changeable in Settings > Controls): action -> window id
const WINDOW_ACTIONS := {"win_character": "character", "win_bags": "bags", "win_professions": "professions",
	"win_talents": "talents", "win_achievements": "achievements", "win_quests": "quests", "win_housing": "housing",
	"win_guild": "guild", "win_group": "group", "win_collections": "collections", "win_guide": "guide"}
var auto_attach: bool = true          ## false in tests and the demo scenes (they make their own HUD)
var roots: Array = []                 ## live HudRoot controls (one per HUD on screen)
var _clock: Timer
var _watch: Timer
var _scene: Node = null
var _layer: CanvasLayer = null
var _bridge: Node = null
var _slow: int = 0
# --- the void that came with you (Oct 14 evening): drives the HUD's void glass shader ---------------------------------
const GLASS_SHADER := preload("res://shaders/ui/void_glass_ui.gdshader")
var _glass: ShaderMaterial = null
var _view := Vector2.ZERO          ## the camera's turn, unwrapped (turns), smoothed
var _last_yaw := INF
var _last_pitch := 0.0
var _hit := 0.0                    ## a spike when the player is hit; fades
var _last_hp := -1.0
var _spin := 0.0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	tokens = HudTheme.load_tokens()
	_load_settings()
	rebuild_theme()
	_add_input(EDIT_ACTION, KEY_F8)
	_clock = Timer.new()
	_clock.wait_time = 1.0 / 30.0
	_clock.timeout.connect(_on_clock)
	add_child(_clock)
	_clock.start()
	if DisplayServer.get_name() == "headless":
		auto_attach = false
	_watch = Timer.new()
	_watch.wait_time = 0.5
	_watch.timeout.connect(_check_scene)
	add_child(_watch)
	_watch.start()
	_check_scene.call_deferred()


## The one material every void glass HUD panel shares (scripts/hud/hud_root.gd puts it on them).
func glass_material() -> ShaderMaterial:
	if _glass == null:
		_glass = ShaderMaterial.new()
		_glass.shader = GLASS_SHADER
	return _glass


## Every frame while a HUD is up: feeds the shader the camera's turn (so the void slides when you look around),
## the pull (a hit spikes it, low health holds it) and the cracks (below about a third of health).
func _process(delta: float) -> void:
	if _glass == null or roots.is_empty():
		return
	var cam := get_viewport().get_camera_3d()
	if cam != null:
		var f := -cam.global_transform.basis.z
		var yaw := atan2(f.x, -f.z) / TAU
		var pitch := asin(clampf(f.y, -1.0, 1.0)) / TAU
		if _last_yaw == INF:
			_last_yaw = yaw
			_last_pitch = pitch
		var dy := wrapf(yaw - _last_yaw, -0.5, 0.5)
		_last_yaw = yaw
		var target := _view + Vector2(dy, pitch - _last_pitch)
		_last_pitch = pitch
		_view = target
	var u: Dictionary = UiState.unit("player") if UiState.has_unit("player") else {}
	var hp := float(u.get("hp", -1.0))
	var mx := maxf(float(u.get("hp_max", 1.0)), 1.0)
	if _last_hp >= 0.0 and hp >= 0.0 and hp < _last_hp:
		_hit = clampf(_hit + (_last_hp - hp) / mx * 4.0 + 0.25, 0.0, 1.0)
	_last_hp = hp
	_hit = maxf(_hit - delta * 0.9, 0.0)
	var low := clampf((0.35 - hp / mx) / 0.35, 0.0, 1.0) if hp >= 0.0 else 0.0
	var pull := maxf(_hit, low * 0.55)
	_spin += delta * (0.6 + 2.5 * pull) * pull
	_glass.set_shader_parameter("view", _view)
	_glass.set_shader_parameter("pull", pull)
	_glass.set_shader_parameter("spin", _spin)
	_glass.set_shader_parameter("crack", low)


func _add_input(action: String, key: Key) -> void:
	if InputMap.has_action(action):
		return
	InputMap.add_action(action, 0.2)
	var ev := InputEventKey.new()
	ev.physical_keycode = key
	InputMap.action_add_event(action, ev)


# --- look ------------------------------------------------------------------------------------------------------------

func rebuild_theme() -> void:
	var tk := tokens.duplicate(true)
	tk["health_style"] = health_style
	theme = HudTheme.build(tk)
	for r: Variant in roots:
		if is_instance_valid(r):
			(r as Control).theme = theme
	theme_changed.emit()


func set_health_style(style: String) -> void:
	health_style = style
	_save_settings()
	rebuild_theme()


func rarity_color(tier: int) -> Color:
	return HudTheme.rarity_color(tokens, tier)


func rarity_name(tier: int) -> String:
	return HudTheme.rarity_name(tokens, tier)


# --- settings and presets --------------------------------------------------------------------------------------------

func _load_settings() -> void:
	if not FileAccess.file_exists(settings_path):
		return
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(settings_path))
	if parsed is Dictionary:
		# Older saves could select Layout B or turn the new HUD off. The
		# shipped interface now always opens in the latest Layout A.
		preset = "a"
		health_style = str((parsed as Dictionary).get("health_style", "green"))


func _save_settings() -> void:
	DirAccess.make_dir_recursive_absolute(settings_path.get_base_dir())
	_write_json(settings_path, {"version": 1, "preset": preset, "health_style": health_style})


func set_preset(p: String, save: bool = true) -> void:
	if p not in PRESETS:
		return
	preset = p
	if save:
		_save_settings()
	if edit_mode and p == "off":
		set_edit_mode(false)
	for r: Variant in roots:
		if is_instance_valid(r) and p != "off":
			r.call("build", p)
	preset_changed.emit(p)
	_check_scene(true)


func cycle_preset() -> void:
	set_preset(PRESETS[(PRESETS.find(preset) + 1) % PRESETS.size()])


func set_edit_mode(on: bool) -> void:
	edit_mode = on
	for r: Variant in roots:
		if is_instance_valid(r):
			r.call("set_edit", on)
	edit_mode_changed.emit(on)


# --- layouts ---------------------------------------------------------------------------------------------------------

static func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return parsed if parsed is Dictionary else {}


static func _write_json(path: String, data: Dictionary) -> bool:
	var tmp := path + ".tmp"
	var f := FileAccess.open(tmp, FileAccess.WRITE)
	if f == null:
		return false
	f.store_string(JSON.stringify(data, " "))
	f.close()
	return DirAccess.rename_absolute(tmp, path) == OK


func default_layout(p: String) -> Dictionary:
	return _read_json("%s/layout_%s.json" % [LAYOUT_DIR, p])


func user_layout_path(p: String) -> String:
	return "%s/layout_%s.json" % [user_layout_dir, p]


## The preset's default with the player's saved changes on top. Unknown module ids, bad anchors and wrong types
## in the saved file are ignored, so an old or hand-edited file can never break the HUD.
func load_layout(p: String) -> Dictionary:
	var base := default_layout(p)
	if base.is_empty():
		return {}
	var saved := _read_json(user_layout_path(p))
	var mods: Dictionary = base.get("modules", {})
	var smods: Dictionary = saved.get("modules", {}) if saved.get("modules", {}) is Dictionary else {}
	for id: String in smods.keys():
		if not mods.has(id) or not (smods[id] is Dictionary):
			continue
		var s: Dictionary = smods[id]
		var m: Dictionary = mods[id]
		if s.get("anchor", "") is String and str(s["anchor"]) in ANCHORS:
			m["anchor"] = str(s["anchor"])
		var off: Variant = s.get("offset", null)
		if off is Array and (off as Array).size() == 2:
			m["offset"] = [float((off as Array)[0]), float((off as Array)[1])]
		if s.get("scale", null) is float or s.get("scale", null) is int:
			m["scale"] = clampf(float(s["scale"]), 0.5, 2.0)
		if s.get("visible", null) is bool:
			m["visible"] = bool(s["visible"])
	return base


## Saves only what a player can change (anchor, offset, scale, visible) for every module.
func save_layout(p: String, modules: Dictionary) -> bool:
	DirAccess.make_dir_recursive_absolute(user_layout_dir)
	var out := {}
	for id: String in modules.keys():
		var m: Dictionary = modules[id]
		out[id] = {"anchor": str(m.get("anchor", "top_left")), "offset": m.get("offset", [0, 0]),
			"scale": float(m.get("scale", 1.0)), "visible": bool(m.get("visible", true))}
	var ok := _write_json(user_layout_path(p), {"version": 1, "preset": p, "modules": out})
	if ok:
		layout_saved.emit(p)
	return ok


func reset_layout(p: String) -> void:
	var path := user_layout_path(p)
	if FileAccess.file_exists(path):
		# kept, not deleted: moved aside so a reset can be undone by hand
		DirAccess.rename_absolute(path, path + ".before_reset")
	for r: Variant in roots:
		if is_instance_valid(r) and str(r.get("preset")) == p:
			r.call("build", p)


# --- HUD roots, tooltip and the clock --------------------------------------------------------------------------------

## A new HUD (a CanvasLayer with a HudRoot inside) for a preset. The demo, the gallery and the game hook use this.
func make_hud(p: String, layer_index: int = 9) -> CanvasLayer:
	var layer := CanvasLayer.new()
	layer.name = "HudV2"
	layer.layer = layer_index
	var root: Control = HudRootScript.new()
	root.name = "HudRoot"
	layer.add_child(root)
	root.call("build", p)
	return layer


func register_root(r: Control) -> void:
	if r not in roots:
		roots.append(r)
	r.theme = theme


func unregister_root(r: Control) -> void:
	roots.erase(r)


func _on_clock() -> void:
	UiActions.update()
	if UiState.any_timers() or edit_mode:
		tick.emit(UiState.now())
	_slow += 1
	if _slow >= 3:
		_slow = 0
		if _bridge != null and is_instance_valid(_bridge):
			_bridge.call("poll")


## Esc with a HUD window open closes that window first (like WoW); with none open the game's menu opens as before.
func _input(event: InputEvent) -> void:
	if roots.is_empty() or get_tree().paused:
		return
	if event.is_action_pressed("menu") or event.is_action_pressed("ui_cancel"):
		for r: Variant in roots:
			if is_instance_valid(r) and bool(r.call("any_window_open")):
				r.call("close_top_window")
				get_viewport().set_input_as_handled()
				return


func _unhandled_input(event: InputEvent) -> void:
	if roots.is_empty() and not _game_ok():
		return
	if not roots.is_empty() and not get_tree().paused and event is InputEventKey:
		for a: String in WINDOW_ACTIONS.keys():
			if InputMap.has_action(a) and event.is_action_pressed(a, false, true):
				var r: Variant = roots[-1]
				if is_instance_valid(r):
					r.call("toggle_window", str(WINDOW_ACTIONS[a]))
					get_viewport().set_input_as_handled()
				return
	if event.is_action_pressed(EDIT_ACTION) and preset != "off":
		set_edit_mode(not edit_mode)
		get_viewport().set_input_as_handled()


# --- the game hook ---------------------------------------------------------------------------------------------------

func _game_scene() -> Node:
	var s := get_tree().current_scene
	if s == null or s.get_node_or_null(^"Hud") == null:
		return null
	return s


func _game_ok() -> bool:
	return auto_attach and _game_scene() != null


func _check_scene(force: bool = false) -> void:
	if not auto_attach:
		return
	var s := _game_scene()
	if s != _scene or force:
		_detach()
		_scene = s
	if _scene == null or preset == "off":
		_detach()
		return
	if _layer == null or not is_instance_valid(_layer):
		_bridge = GameBridge.new()
		_bridge.name = "HudBridge"
		add_child(_bridge)
		_bridge.call("attach", _scene)
		_layer = make_hud(preset)
		_scene.add_child(_layer)


func _detach() -> void:
	if _bridge != null and is_instance_valid(_bridge):
		_bridge.call("detach")
		_bridge.queue_free()
	_bridge = null
	if _layer != null and is_instance_valid(_layer):
		# out of the scene now, not at the end of the frame: otherwise the next HUD added this same frame
		# can't take the name "HudV2" and Godot quietly renames it (F7 layout switch, Oct 14 fix)
		if _layer.get_parent() != null:
			_layer.get_parent().remove_child(_layer)
		_layer.queue_free()
	_layer = null
	if edit_mode:
		set_edit_mode(false)
