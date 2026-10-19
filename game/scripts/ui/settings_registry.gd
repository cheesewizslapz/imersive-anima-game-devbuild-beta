extends Node
## The settings registry (menus_v1, Oct 11, 2026). Autoload "SettingsRegistry".
## Every option is one data entry (id, label, type, default, range or options, category, apply step, help line)
## made in _build_defs(): the Settings screen builds its tabs and rows from this list, so a new option is one more
## _def() line (plus an apply method if it changes the engine). Types: "toggle", "slider", "choice".
## Values live in user://settings.cfg, their own file (never inside a save), written safely (temp file, .bak,
## rename) with a schema_version. On load, missing keys take their defaults, wrong types fall back to defaults and
## unknown keys are kept as they are, so later versions can add or drop options without breaking anyone's file.
## The file is read by a strict reader of our own ("key=<plain JSON value>"), never by ConfigFile / str_to_var,
## so a shared settings file can't create objects or load scripts.
## The old Settings autoload (scripts/settings.gd) is now a thin front for this one: its F2 values, field of view
## and mouse sensitivity are migrated in (schema 1 -> 2) and its API (get_v, set_v, fov, changed...) keeps working.
## "confirm": true marks the risky options (window mode, window size, UI scale): the Settings screen applies them
## with a 15 s "keep these settings?" countdown that reverts by itself.
## "wired": false marks options that are stored but that nothing in the game uses yet (shown as "not used yet").

signal changed                                   ## any value changed (scripts/settings.gd re-emits it)
signal setting_changed(id: String, value: Variant)

const SafeFile := preload("res://scripts/save/safe_file.gd")
const PATH := "user://settings.cfg"
const SCHEMA_VERSION := 2
## Tabs of the Settings screen, in order: [id, title].
const CATEGORIES: Array[Array] = [["display", "Display"], ["graphics", "Graphics"], ["audio", "Audio"],
	["gameplay", "Gameplay"], ["interface", "Interface"]]
## Audio buses the volume sliders drive (made at start if the project has none; they send to Master).
const BUSES: Array[String] = ["Music", "Effects", "Voice", "UI"]
## What each graphics preset sets. Choosing a preset writes these; changing one of them by hand makes it "custom".
const PRESETS: Dictionary = {
	"low": {"render_scale": 0.75, "shadows": true, "shadow_quality": "low", "msaa": "off", "screen_aa": "fxaa", "glow": false},
	"medium": {"render_scale": 0.9, "shadows": true, "shadow_quality": "medium", "msaa": "2x", "screen_aa": "fxaa", "glow": true},
	"high": {"render_scale": 1.0, "shadows": true, "shadow_quality": "high", "msaa": "4x", "screen_aa": "fxaa", "glow": true},
}
## Buttons the Settings screen adds at the end of a tab: category -> [[label, SaveMirror method, help line], ...].
## They hold no value, so nothing is stored for them.
const BUTTONS: Dictionary = {
	"interface": [
		["Open save folder", "open_save_folder", "Opens the folder the game saves to (and loads from)."],
		["Open mirror folder", "open_mirror_folder", "Opens the folder the save mirror copies to. Off when it has no folder."],
	],
}
const SAVE_DELAY := 0.4                          ## seconds after the last change before the file is written

## The option list (see _build_defs). Each entry: {id, label, category, type, default, min, max, step, options,
## apply (Callable), confirm, wired, hidden, desc, format}.
var defs: Array[Dictionary] = []
var values: Dictionary = {}
## Where the values came from at start: "main", "bak" (main file was damaged) or "" (defaults, no file).
var loaded_from: String = ""
## Schema of the file found at start (-1 = none; 1 = the old F2 file, migrated).
var migrated_from: int = -1
## The file in use (tests point it at a scratch file).
var path: String = PATH

var _by_id: Dictionary = {}
var _unknown: Dictionary = {}                    ## section -> {key: value} for keys this version doesn't know
var _sections: Dictionary = {}                   ## extra sections owned by others ("input" = Keybinds)
var _explicit: Dictionary = {}                   ## ids the file named (window options only apply at start if set)
var _dirty: bool = false
var _save_in: float = 0.0
var _last_shake: float = -1.0
var _quiet: bool = false                         ## true while a preset writes its members


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	# The project stretches its 2D (canvas_items, 1920x1080 base) so menus and UI scale fit any window. Headless runs
	# (tests, tools) have a 100x100 dummy window: stretching that would rescale every layout and synthetic click, so
	# they keep the old 1:1 coordinates.
	if DisplayServer.get_name() == "headless":
		get_tree().root.content_scale_mode = Window.CONTENT_SCALE_MODE_DISABLED
	_build_defs()
	_ensure_buses()
	load_file()
	apply_all(true)


func _notification(what: int) -> void:
	if what == NOTIFICATION_WM_CLOSE_REQUEST or what == NOTIFICATION_PREDELETE:
		if _dirty:
			save_now()


# --- the list -------------------------------------------------------------------------------------------------

func _def(id: String, label: String, category: String, type: String, default: Variant, extra: Dictionary = {}) -> void:
	var d := {"id": id, "label": label, "category": category, "type": type, "default": default,
		"confirm": false, "wired": true, "hidden": false, "desc": "", "apply": Callable()}
	d.merge(extra, true)
	defs.append(d)
	_by_id[id] = d


func _build_defs() -> void:
	defs.clear()
	_by_id.clear()
	var smaa := ClassDB.class_has_integer_constant(&"Viewport", &"SCREEN_SPACE_AA_SMAA")
	# Display
	_def("window_mode", "Window mode", "display", "choice", "windowed", {"options": [["windowed", "Windowed"],
		["borderless", "Borderless fullscreen"], ["fullscreen", "Exclusive fullscreen"]], "confirm": true,
		"apply": _apply_window, "desc": "Borderless fullscreen is the easiest to alt-tab out of."})
	_def("window_size", "Window size", "display", "choice", "1920x1080", {"options": [["1280x720", "1280 x 720"],
		["1600x900", "1600 x 900"], ["1920x1080", "1920 x 1080"], ["2560x1440", "2560 x 1440"]], "confirm": true,
		"apply": _apply_window, "desc": "Used in windowed mode. Fullscreen uses the monitor's own size."})
	_def("vsync", "V-Sync", "display", "toggle", true, {"apply": _apply_vsync,
		"desc": "Waits for the monitor between frames: no tearing, a little more input delay."})
	_def("max_fps", "Frame rate cap", "display", "choice", 0.0, {"options": [[0.0, "No cap"], [30.0, "30"], [60.0, "60"],
		[90.0, "90"], [120.0, "120"], [144.0, "144"], [165.0, "165"], [240.0, "240"]], "apply": _apply_fps})
	_def("fov", "Field of view", "display", "slider", 75.0, {"min": 50.0, "max": 110.0, "step": 1.0, "format": "deg",
		"desc": "How wide the camera sees (first and third person)."})
	# Graphics
	_def("graphics_preset", "Quality preset", "graphics", "choice", "high", {"options": [["low", "Low"], ["medium", "Medium"],
		["high", "High"], ["custom", "Custom"]], "apply": _apply_preset,
		"desc": "Sets the options below. Change any of them and this becomes Custom."})
	_def("render_scale", "Render scale", "graphics", "slider", 1.0, {"min": 0.5, "max": 1.0, "step": 0.05, "format": "pct",
		"apply": _apply_render_scale, "desc": "Below 100 % the 3D view renders smaller and FSR 2 upscales it (faster)."})
	_def("shadows", "Sun shadows", "graphics", "toggle", true, {"apply": _apply_scene_side})
	_def("shadow_quality", "Shadow quality", "graphics", "choice", "high", {"options": [["low", "Low"], ["medium", "Medium"],
		["high", "High"]], "apply": _apply_shadow_quality, "desc": "Low: smaller, hard-edged shadow maps. High: soft edges."})
	_def("msaa", "Anti-aliasing (MSAA)", "graphics", "choice", "4x", {"options": [["off", "Off"], ["2x", "2x"], ["4x", "4x"],
		["8x", "8x"]], "apply": _apply_aa, "desc": "Smooths the edges of models. 8x is slow on most graphics cards."})
	var saa: Array = [["off", "Off"], ["fxaa", "FXAA"]]
	if smaa:
		saa.append(["smaa", "SMAA"])
	_def("screen_aa", "Screen smoothing", "graphics", "choice", "fxaa", {"options": saa, "apply": _apply_aa,
		"desc": "A light, blur-free pass over the whole picture (also smooths outlines)."})
	_def("glow", "Bloom on bright glows", "graphics", "toggle", true, {"apply": _apply_scene_side})
	# Audio (0..1 as the player sees it; decibels only when applied)
	_def("vol_master", "Master volume", "audio", "slider", 1.0, {"min": 0.0, "max": 1.0, "step": 0.05, "format": "pct",
		"apply": _apply_volumes})
	_def("vol_music", "Music", "audio", "slider", 0.8, {"min": 0.0, "max": 1.0, "step": 0.05, "format": "pct",
		"apply": _apply_volumes, "wired": false, "desc": "The Music bus. No music plays on it yet."})
	_def("vol_effects", "Sound effects", "audio", "slider", 1.0, {"min": 0.0, "max": 1.0, "step": 0.05, "format": "pct",
		"apply": _apply_volumes, "wired": false, "desc": "The Effects bus. The game's few sounds still play on Master."})
	_def("vol_voice", "Voices", "audio", "slider", 1.0, {"min": 0.0, "max": 1.0, "step": 0.05, "format": "pct",
		"apply": _apply_volumes, "wired": false, "desc": "The Voice bus. No voiced lines yet."})
	_def("vol_ui", "Menu sounds", "audio", "slider", 0.8, {"min": 0.0, "max": 1.0, "step": 0.05, "format": "pct",
		"apply": _apply_volumes, "wired": false, "desc": "The UI bus. The menus have no sounds yet."})
	# Gameplay
	_def("mouse_sensitivity", "Mouse sensitivity", "gameplay", "slider", 0.0025, {"min": 0.0005, "max": 0.01, "step": 0.0001,
		"format": "x1000", "desc": "How far the camera turns per mouse move."})
	_def("invert_y", "Invert mouse Y", "gameplay", "toggle", false)
	_def("cam_distance", "Camera distance", "gameplay", "slider", 2.8, {"min": 1.2, "max": 6.0, "step": 0.1, "format": "m",
		"desc": "Third-person distance (the giant's camera is scaled up from this)."})
	_def("camera_shake", "Camera shake", "gameplay", "slider", 1.0, {"min": 0.0, "max": 1.0, "step": 0.05, "format": "pct",
		"desc": "Heavy hits and the giant's footsteps shake the camera this much."})
	_def("sprint_mode", "Run key", "gameplay", "choice", "hold", {"options": [["hold", "Hold to run"], ["toggle", "Press to toggle"]],
		"apply": _apply_input_modes, "desc": "Toggle: tap the run key once to keep running (keep moving forward 1 s to sprint)."})
	_def("guard_mode", "Guard key", "gameplay", "choice", "hold", {"options": [["hold", "Hold to guard"], ["toggle", "Press to toggle"]],
		"apply": _apply_input_modes, "desc": "Toggle: tap the guard key to raise or lower your guard."})
	# picker_grid + menus_v1 merge (v3.1, Oct 12): the picker's K setting, registered here so the Settings screen shows it
	_def("k_cycles_all", "K cycles every character", "gameplay", "toggle", false,
		{"desc": "Off: K switches between the playable characters only. On: K steps through every character, assets too."})
	# v4.0 (bugs40): bodies not marked final (test fits) stay out of the picker, K, the start screen and the roster
	_def("show_test_bodies", "Show test bodies", "gameplay", "toggle", false, {"apply": _apply_test_bodies,
		"desc": "Debug. Off: only finished bodies show in the picker, K, the start screen and the roster. On: the test bodies too."})
	# skills (Oct 12): adventure skills (separate from the System skills)
	_def("adventure_xp_mult", "Adventure skills: test speed", "gameplay", "choice", "10", {"options": [["1", "x1 (normal)"],
		["2", "x2"], ["5", "x5"], ["10", "x10 (testing)"], ["50", "x50"]],
		"desc": "Multiplies adventure skill XP when it is earned (the real XP is stored). x10 while testing mechanics."})
	_def("adventure_combat", "Adventure skills affect combat", "gameplay", "toggle", true,
		{"desc": "Small effects: attack lands cleaner hits, strength and ranged/magic hit harder, defence takes less."})
	_def("auto_loot_walk", "Auto-loot when walking over", "gameplay", "toggle", false,
		{"desc": "Off: target a drop (right-click) and left-click or E it within reach. On: walking over a drop picks it up."})
	_def("auto_bar_switch", "Gathering bar while gathering", "gameplay", "toggle", false,
		{"desc": "Switches to the Gathering ability bar when you start gathering and back when you stop."})
	_def("auto_walk_to_target", "Walk to the target when out of reach", "gameplay", "toggle", false,
		{"hidden": true, "wired": false, "desc": "A hook for later: off means you must be within reach yourself."})
	_def("second_ability_bar", "A second ability bar", "interface", "toggle", false,
		{"hidden": true, "wired": false, "desc": "A hook for later: a second visible bar at the bottom right."})
	# Interface and accessibility
	_def("ui_scale", "UI scale", "interface", "slider", 1.0, {"min": 0.75, "max": 2.0, "step": 0.05, "format": "pct",
		"confirm": true, "apply": _apply_ui_scale, "desc": "Scales every on-screen panel and label."})
	_def("text_size", "Menu text size", "interface", "choice", "normal", {"options": [["small", "Small"], ["normal", "Normal"],
		["large", "Large"], ["xlarge", "Extra large"]], "desc": "Text in these menus (normal = 20 px at 1080p)."})
	_def("subtitles", "Subtitles", "interface", "toggle", true, {"wired": false, "desc": "On by default. No voiced lines yet."})
	_def("show_fps", "Show the FPS counter", "interface", "toggle", true)
	_def("show_version", "Show the version label", "interface", "toggle", true)
	_def("high_contrast", "High-contrast text outline", "interface", "toggle", false,
		{"desc": "Thick dark outlines on menu and HUD text, solid panels behind menus."})
	_def("reduce_motion", "Reduce motion and flashes", "interface", "toggle", false,
		{"desc": "No camera shake, softer full-screen flashes. (The game has no motion blur to turn off.)"})
	_def("combo_meter", "Combo meter and style rank", "interface", "toggle", true,
		{"desc": "Hit count and a style rank (D to GODLIKE) on the right while you fight."})
	# charscreen (Oct 12): creator tools (Game Photos: F12 / Shift+F12 photos, F10 Game Bar clips; the library folder
	# lives in the [creator] section as photos_folder) and the Character screen's drifting petals
	_def("creator_tools", "Creator tools (photos and clips)", "interface", "toggle", true,
		{"desc": "F12 saves a photo, Shift+F12 a clean one without the HUD, F10 records a clip with Windows Game Bar."})
	_def("save_mirror", "Save mirror (a copy of the saves for watching and backup)", "interface", "toggle", true,
		{"desc": "Copies every save and the character roster to a second folder (C:/LocalStudio/GameSaves when it exists, or [creator] mirror_folder in settings.cfg). The game never loads from it."})
	_def("stage_petals", "Petals on the Character screen", "interface", "toggle", true,
		{"desc": "Soft drifting petals and light motes in front of the Character screen's backdrop."})
	# start (Oct 12): boots straight into the hub, as before the start screen existed (also: the --skip-start flag)
	_def("skip_start_screen", "Skip the start screen", "interface", "toggle", false,
		{"desc": "Start the game straight in the hub instead of showing the start screen (handy for testing)."})
	# Kept from the old F2 panel; nothing reads them yet, so they are stored but not shown.
	_def("lamps", "Lamp brightness", "graphics", "slider", 1.0, {"min": 0.3, "max": 2.5, "step": 0.05, "hidden": true, "wired": false})
	_def("ambient", "Ambient light", "graphics", "slider", 1.0, {"min": 0.3, "max": 2.5, "step": 0.05, "hidden": true, "wired": false})
	_def("sun", "Sunlight", "graphics", "slider", 1.0, {"min": 0.0, "max": 2.0, "step": 0.05, "hidden": true, "wired": false})


# --- reading and writing values -------------------------------------------------------------------------------

func has_setting(id: String) -> bool:
	return _by_id.has(id)


func get_def(id: String) -> Dictionary:
	return _by_id.get(id, {})


func get_value(id: String) -> Variant:
	if values.has(id):
		return values[id]
	var d: Dictionary = _by_id.get(id, {})
	return d.get("default")


func get_default(id: String) -> Variant:
	var d: Dictionary = _by_id.get(id, {})
	return d.get("default")


## Sets one option (checked against its definition), applies it and schedules the file write.
func set_value(id: String, value: Variant, apply: bool = true) -> void:
	if not _by_id.has(id):
		push_warning("SettingsRegistry: unknown setting '%s'" % id)
		return
	var d: Dictionary = _by_id[id]
	var v: Variant = _clean(d, value)
	if values.has(id) and values[id] == v:
		return
	values[id] = v
	_explicit[id] = true
	if apply:
		_apply_one(d)
	if not _quiet and PRESETS["high"].has(id):
		_update_preset_name()
	_mark_dirty()
	setting_changed.emit(id, v)
	changed.emit()


func reset_category(category: String) -> void:
	for d: Dictionary in defs:
		if d["category"] == category and not bool(d["hidden"]):
			set_value(str(d["id"]), d["default"])


func reset_all() -> void:
	for d: Dictionary in defs:
		set_value(str(d["id"]), d["default"])


## Options of one tab, in order (hidden ones left out).
func defs_in(category: String) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for d: Dictionary in defs:
		if d["category"] == category and not bool(d["hidden"]):
			out.append(d)
	return out


## A section of settings.cfg owned by another system (Keybinds keeps "input"); a copy.
func get_section(section: String) -> Dictionary:
	return (_sections.get(section, {}) as Dictionary).duplicate(true)


func set_section(section: String, data: Dictionary) -> void:
	_sections[section] = data.duplicate(true)
	_mark_dirty()


## The value as the screen shows it ("75°", "80 %", "2.5"...).
func format_value(id: String, value: Variant) -> String:
	var d: Dictionary = _by_id.get(id, {})
	match str(d.get("type", "")):
		"toggle":
			return "On" if bool(value) else "Off"
		"choice":
			for o: Array in d.get("options", []):
				if _same_option(o[0], value):
					return str(o[1])
			return str(value)
	var f := float(value)
	match str(d.get("format", "")):
		"pct":
			return "%d %%" % roundi(f * 100.0)
		"deg":
			return "%d°" % roundi(f)
		"m":
			return "%.1f m" % f
		"x1000":
			return "%.1f" % (f * 1000.0)
	return str(snappedf(f, float(d.get("step", 0.01))))


## Camera shake multiplier (0 with "reduce motion").
func shake_scale() -> float:
	if bool(get_value("reduce_motion")):
		return 0.0
	return clampf(float(get_value("camera_shake")), 0.0, 1.0)


## Menu text multiplier from "text_size".
func text_scale() -> float:
	return float({"small": 0.85, "normal": 1.0, "large": 1.2, "xlarge": 1.4}.get(str(get_value("text_size")), 1.0))


func _clean(d: Dictionary, value: Variant) -> Variant:
	var def_v: Variant = d["default"]
	match str(d["type"]):
		"toggle":
			if value is bool:
				return value
			if value is int or value is float:
				return float(value) != 0.0
			return def_v
		"slider":
			if not (value is int or value is float):
				return def_v
			var f := clampf(float(value), float(d["min"]), float(d["max"]))
			return snappedf(f, float(d["step"])) if float(d["step"]) >= 0.01 else f
		"choice":
			var best: Variant = null
			var best_gap := INF
			for o: Array in d.get("options", []):
				if _same_option(o[0], value):
					return o[0]
				# numeric options (the frame cap): snap an old in-between value to the nearest choice
				if (o[0] is float or o[0] is int) and (value is float or value is int):
					var gap := absf(float(o[0]) - float(value))
					if gap < best_gap:
						best_gap = gap
						best = o[0]
			return best if best != null else def_v
	return def_v


func _same_option(a: Variant, b: Variant) -> bool:
	if (a is float or a is int) and (b is float or b is int):
		return absf(float(a) - float(b)) < 0.0001
	return str(a) == str(b) and typeof(a) == typeof(b)


func _mark_dirty() -> void:
	_dirty = true
	_save_in = SAVE_DELAY


func _process(delta: float) -> void:
	if _dirty:
		_save_in -= delta
		if _save_in <= 0.0:
			save_now()
	_shake_tick()


# --- the file -------------------------------------------------------------------------------------------------

## Reads the file (or its .bak), migrates old schemas, fills missing keys with defaults. Returns true if a file was used.
func load_file() -> bool:
	values.clear()
	_unknown.clear()
	_sections.clear()
	_explicit.clear()
	migrated_from = -1
	var got := SafeFile.read_text(path, func(t: String) -> bool: return not _parse_cfg(t).is_empty())
	loaded_from = str(got["from"])
	if loaded_from == "":
		_fill_defaults()
		return false
	var cfg := _parse_cfg(str(got["text"]))
	var meta: Dictionary = cfg.get("meta", {})
	var schema := int(float(meta.get("schema_version", 1)))
	migrated_from = schema
	if schema < 2:
		cfg = _migrate_1_to_2(cfg)
	var sec: Dictionary = cfg.get("settings", {})
	for key: String in sec:
		if _by_id.has(key):
			values[key] = _clean(_by_id[key], sec[key])
			_explicit[key] = true
		else:
			if not _unknown.has("settings"):
				_unknown["settings"] = {}
			(_unknown["settings"] as Dictionary)[key] = sec[key]
	for s: String in cfg:
		if s != "meta" and s != "settings":
			_sections[s] = cfg[s]
	_fill_defaults()
	if schema < SCHEMA_VERSION or loaded_from == "bak":
		save_now()   # upgrade the file now (the old one stays as the .bak)
	return true


func _fill_defaults() -> void:
	for d: Dictionary in defs:
		if not values.has(d["id"]):
			values[d["id"]] = d["default"]


## Schema 1 (the old F2 file from scripts/settings.gd): [view] fov, mouse_sensitivity; [tweak] the F2 values.
func _migrate_1_to_2(cfg: Dictionary) -> Dictionary:
	var out := {"meta": {"schema_version": 2}, "settings": {}}
	var s: Dictionary = out["settings"]
	var view: Dictionary = cfg.get("view", {})
	for k: String in ["fov", "mouse_sensitivity"]:
		if view.has(k):
			s[k] = view[k]
	var tweak: Dictionary = cfg.get("tweak", {})
	for k: String in tweak:
		s[k] = tweak[k]
	for sec: String in cfg:
		if not sec in ["meta", "view", "tweak", "settings"]:
			out[sec] = cfg[sec]
	return out


func save_now() -> Error:
	_dirty = false
	var lines := PackedStringArray()
	lines.append("; Immersive Anima settings (written by the settings registry, scripts/ui/settings_registry.gd).")
	lines.append("; One value per line, each plain JSON. Delete this file to go back to the defaults.")
	lines.append("[meta]")
	lines.append("schema_version=%d" % SCHEMA_VERSION)
	lines.append("")
	lines.append("[settings]")
	for d: Dictionary in defs:
		lines.append("%s=%s" % [d["id"], JSON.stringify(get_value(str(d["id"])))])
	var unk: Dictionary = _unknown.get("settings", {})
	for k: String in unk:
		lines.append("%s=%s" % [k, JSON.stringify(unk[k])])
	for s: String in _sections:
		lines.append("")
		lines.append("[%s]" % s)
		var sec: Dictionary = _sections[s]
		for k: String in sec:
			lines.append("%s=%s" % [k, JSON.stringify(sec[k])])
	var e := SafeFile.write_atomic(path, "\n".join(lines) + "\n")
	if e != OK:
		push_warning("SettingsRegistry: could not write %s (error %d)" % [path, e])
	return e


## The strict reader: "[section]" lines and "key=<JSON value>" lines; anything else is skipped.
## Returns {} when nothing at all could be read (so the .bak is tried).
func _parse_cfg(text: String) -> Dictionary:
	var out := {}
	var section := ""
	var good := 0
	for raw: String in text.split("\n"):
		var line := raw.strip_edges()
		if line == "" or line.begins_with(";") or line.begins_with("#"):
			continue
		if line.begins_with("[") and line.ends_with("]"):
			section = line.substr(1, line.length() - 2).strip_edges()
			if not out.has(section):
				out[section] = {}
			continue
		var eq := line.find("=")
		if eq <= 0 or section == "":
			continue
		var key := line.substr(0, eq).strip_edges()
		var vt := line.substr(eq + 1).strip_edges()
		var j := JSON.new()
		if j.parse(vt) != OK:
			continue
		(out[section] as Dictionary)[key] = j.data
		good += 1
	return out if good > 0 else {}


# --- applying -------------------------------------------------------------------------------------------------

## Applies every option (at start: window options only when the file chose them, so a resized window stays).
func apply_all(at_start: bool = false) -> void:
	var done := {}
	for d: Dictionary in defs:
		var c: Callable = d["apply"]
		if not c.is_valid() or done.has(c):
			continue
		if at_start and (d["id"] == "window_mode" or d["id"] == "window_size") and not (_explicit.has("window_mode") or _explicit.has("window_size")):
			continue
		if at_start and d["id"] == "graphics_preset":
			continue   # the members carry their own values; re-applying the preset would overwrite custom picks
		done[c] = true
		c.call(get_value(str(d["id"])))


func _apply_one(d: Dictionary) -> void:
	var c: Callable = d["apply"]
	if c.is_valid():
		c.call(get_value(str(d["id"])))


func _has_window() -> bool:
	return DisplayServer.get_name() != "headless"


func _apply_window(_v: Variant = null) -> void:
	if not _has_window():
		return
	match str(get_value("window_mode")):
		"fullscreen":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_EXCLUSIVE_FULLSCREEN)
		"borderless":
			DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_FULLSCREEN)
		_:
			if DisplayServer.window_get_mode() != DisplayServer.WINDOW_MODE_WINDOWED:
				DisplayServer.window_set_mode(DisplayServer.WINDOW_MODE_WINDOWED)
			var parts := str(get_value("window_size")).split("x")
			if parts.size() == 2:
				var want := Vector2i(parts[0].to_int(), parts[1].to_int())
				var screen := DisplayServer.screen_get_usable_rect(DisplayServer.window_get_current_screen())
				var sz := Vector2i(mini(want.x, screen.size.x), mini(want.y, screen.size.y))
				DisplayServer.window_set_size(sz)
				DisplayServer.window_set_position(screen.position + Vector2i(Vector2(screen.size - sz) * 0.5))


func _apply_vsync(_v: Variant = null) -> void:
	if _has_window():
		DisplayServer.window_set_vsync_mode(DisplayServer.VSYNC_ENABLED if bool(get_value("vsync")) else DisplayServer.VSYNC_DISABLED)


func _apply_fps(_v: Variant = null) -> void:
	Engine.max_fps = int(float(get_value("max_fps")))


## The same rule as hub_main.gd / region_shell.gd (they re-apply it on `changed`).
func _apply_render_scale(_v: Variant = null) -> void:
	var vp := get_tree().root
	var s := float(get_value("render_scale"))
	vp.scaling_3d_scale = s
	vp.scaling_3d_mode = Viewport.SCALING_3D_MODE_FSR2 if s < 0.99 else Viewport.SCALING_3D_MODE_BILINEAR


## Sun shadows and bloom belong to the scene's own sun and environment: hub_main.gd and region_shell.gd apply them
## whenever `changed` fires. Nothing to do here.
func _apply_scene_side(_v: Variant = null) -> void:
	pass


func _apply_shadow_quality(_v: Variant = null) -> void:
	var q := str(get_value("shadow_quality"))
	RenderingServer.directional_shadow_atlas_set_size(2048 if q == "low" else 4096, true)
	RenderingServer.directional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_VERY_LOW if q == "high" else RenderingServer.SHADOW_QUALITY_HARD)
	# high = the project's own defaults (sun: soft very low, lamps: soft low), so the default look is unchanged
	RenderingServer.positional_soft_shadow_filter_set_quality(RenderingServer.SHADOW_QUALITY_SOFT_LOW if q == "high" else RenderingServer.SHADOW_QUALITY_HARD)
	get_tree().root.positional_shadow_atlas_size = 1024 if q == "low" else 2048


func _apply_aa(_v: Variant = null) -> void:
	var vp := get_tree().root
	vp.msaa_3d = {"off": Viewport.MSAA_DISABLED, "2x": Viewport.MSAA_2X, "4x": Viewport.MSAA_4X, "8x": Viewport.MSAA_8X}.get(str(get_value("msaa")), Viewport.MSAA_4X)
	var saa := str(get_value("screen_aa"))
	if saa == "smaa" and ClassDB.class_has_integer_constant(&"Viewport", &"SCREEN_SPACE_AA_SMAA"):
		vp.screen_space_aa = ClassDB.class_get_integer_constant(&"Viewport", &"SCREEN_SPACE_AA_SMAA") as Viewport.ScreenSpaceAA
	else:
		vp.screen_space_aa = Viewport.SCREEN_SPACE_AA_FXAA if saa == "fxaa" else Viewport.SCREEN_SPACE_AA_DISABLED


func _apply_preset(v: Variant = null) -> void:
	var p := str(v)
	if not PRESETS.has(p):
		return
	_quiet = true
	var members: Dictionary = PRESETS[p]
	for id: String in members:
		set_value(id, members[id])
	_quiet = false


## After a hand change to a preset member: the preset that matches every member, else "custom".
func _update_preset_name() -> void:
	var name_now := "custom"
	for p: String in PRESETS:
		var ok := true
		var members: Dictionary = PRESETS[p]
		for id: String in members:
			if not _same_option(members[id], get_value(id)):
				ok = false
				break
		if ok:
			name_now = p
			break
	if str(get_value("graphics_preset")) != name_now:
		values["graphics_preset"] = name_now
		setting_changed.emit("graphics_preset", name_now)


func _ensure_buses() -> void:
	for b: String in BUSES:
		if AudioServer.get_bus_index(b) < 0:
			AudioServer.add_bus()
			var i := AudioServer.bus_count - 1
			AudioServer.set_bus_name(i, b)
			AudioServer.set_bus_send(i, &"Master")


func _apply_volumes(_v: Variant = null) -> void:
	_set_bus("Master", float(get_value("vol_master")))
	_set_bus("Music", float(get_value("vol_music")))
	_set_bus("Effects", float(get_value("vol_effects")))
	_set_bus("Voice", float(get_value("vol_voice")))
	_set_bus("UI", float(get_value("vol_ui")))


func _set_bus(bus: String, v: float) -> void:
	var i := AudioServer.get_bus_index(bus)
	if i < 0:
		return
	AudioServer.set_bus_volume_db(i, linear_to_db(maxf(v, 0.0001)))
	AudioServer.set_bus_mute(i, v <= 0.001)


func _apply_ui_scale(_v: Variant = null) -> void:
	get_tree().root.content_scale_factor = float(get_value("ui_scale"))


## v4.0 (bugs40): re-read the body list in every avatar controller (and the start screen's body source).
func _apply_test_bodies(_v: Variant = null) -> void:
	if not is_inside_tree():
		return
	for n: Node in get_tree().root.find_children("*", "", true, false):
		if n.has_method("reload") and n.has_method("is_turntable_only"):
			n.call("reload", str(n.get("index_path")))


func _apply_input_modes(_v: Variant = null) -> void:
	var kb := get_node_or_null(^"/root/Keybinds")
	if kb and kb.has_method("refresh"):
		kb.call("refresh")


## Camera shake setting without touching player.gd: when the player's shake level jumps up (a new shake), the
## jump is scaled by shake_scale(). Runs before the player's own _process (autoloads come first in the tree).
func _shake_tick() -> void:
	var k := shake_scale()
	if k >= 0.999:
		_last_shake = -1.0
		return
	var p := get_tree().get_first_node_in_group(&"player")
	if p == null:
		return
	var s: Variant = p.get("_shake")
	if s == null:
		return
	var now := float(s)
	if _last_shake >= 0.0 and now > _last_shake + 0.0001:
		now = _last_shake + (now - _last_shake) * k
		p.set("_shake", now)
	_last_shake = now
