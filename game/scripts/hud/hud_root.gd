extends Control
## The HUD's root (hud-build, Oct 14, 2026): a full-screen Control that builds one HUD from a layout preset.
## For every module in the layout it makes the widget (scripts/hud/widgets/<type>.gd), wraps it in a HudModule
## (scripts/hud/hud_module.gd) and places it. It owns the one shared tooltip and the Edit Mode overlay.
## The Theme (HudService.theme) sits here, so everything under it takes the HUD look and nothing else does.

const HudModule := preload("res://scripts/hud/hud_module.gd")
const Tooltip := preload("res://scripts/hud/widgets/tooltip_panel.gd")
const EditOverlay := preload("res://scripts/hud/edit_overlay.gd")
const WindowFrame := preload("res://scripts/hud/window_frame.gd")
const WINDOWS_FILE := "res://data/hud/windows.json"

## Oct 14 evening (void glass look): these panels get the void glass shader, which paints one shared galaxy into
## their glass and drifts their rims between violet and teal. Only when the tokens' frame_style is "void".
const GLASS_SHADER := preload("res://shaders/ui/void_glass_ui.gdshader")
const GLASS_TYPES: Array[String] = ["HudPanel", "HudTooltip", "HudChat", "HudPanelPlain", "HudWindow"]
const WIDGETS := {
	"unit_frame": preload("res://scripts/hud/widgets/unit_frame.gd"),
	"party_frames": preload("res://scripts/hud/widgets/party_frames.gd"),
	"action_bar": preload("res://scripts/hud/widgets/action_bar.gd"),
	"cast_bar": preload("res://scripts/hud/widgets/cast_bar.gd"),
	"xp_bar": preload("res://scripts/hud/widgets/xp_bar.gd"),
	"minimap": preload("res://scripts/hud/widgets/minimap.gd"),
	"quest_tracker": preload("res://scripts/hud/widgets/quest_tracker.gd"),
	"chat": preload("res://scripts/hud/widgets/chat_frame.gd"),
	"micro_menu": preload("res://scripts/hud/widgets/micro_menu.gd"),
	"tooltip_spot": preload("res://scripts/hud/widgets/tooltip_spot.gd"),
	"error_text": preload("res://scripts/hud/widgets/error_text.gd"),
	"aura_row": preload("res://scripts/hud/widgets/aura_row.gd"),
	"bag_bar": preload("res://scripts/hud/widgets/bag_bar.gd"),
	"loot_alert": preload("res://scripts/hud/widgets/loot_alert.gd"),
	"combat_text": preload("res://scripts/hud/widgets/combat_text.gd"),
	"nameplates": preload("res://scripts/hud/widgets/nameplates.gd"),
}

var preset: String = ""
var layout: Dictionary = {}
var modules: Dictionary = {}          ## module id -> HudModule
var tooltip: PanelContainer
var tooltip_mode: String = "cursor"
var _overlay: Control
var _modules_box: Control
var _tip_owner: Control = null
var _windows_box: Control
var windows: Dictionary = {}          ## window id -> open window (window_frame.gd)
var _window_order: Array[String] = [] ## open windows, last = on top


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	HudService.register_root(self)
	tree_exiting.connect(func() -> void: HudService.unregister_root(self))
	get_tree().node_added.connect(_on_node_added)
	_glass_all.call_deferred(self)


func _glass_on() -> bool:
	return str(HudService.tokens.get("frame_style", "ornate")) == "void"


func _glass(n: Node) -> void:
	if n is Control and str((n as Control).theme_type_variation) in GLASS_TYPES and (n as Control).material == null:
		(n as Control).material = HudService.glass_material()


func _glass_all(n: Node) -> void:
	if not _glass_on():
		return
	_glass(n)
	for c: Node in n.get_children():
		_glass_all(c)


func _on_node_added(n: Node) -> void:
	if _glass_on() and is_ancestor_of(n):
		_glass.call_deferred(n)


func build(p: String) -> void:
	if not is_node_ready():
		set_anchors_preset(Control.PRESET_FULL_RECT)
		mouse_filter = Control.MOUSE_FILTER_IGNORE
		theme = HudService.theme
	for c: Node in get_children():
		remove_child(c)
		c.queue_free()
	modules.clear()
	preset = p
	layout = HudService.load_layout(p)
	tooltip_mode = str(layout.get("tooltip_mode", "cursor"))
	_modules_box = Control.new()
	_modules_box.name = "Modules"
	_modules_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_modules_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_modules_box)
	var mods: Dictionary = layout.get("modules", {})
	# full-screen layers first (they sit under the frames)
	var order: Array[String] = []
	for id: String in mods.keys():
		if bool(((mods[id] as Dictionary).get("options", {}) as Dictionary).get("fixed", false)):
			order.append(id)
	for id: String in mods.keys():
		if id not in order:
			order.append(id)
	for id: String in order:
		var data: Dictionary = mods[id]
		var t := str(data.get("type", ""))
		if not WIDGETS.has(t):
			push_warning("HUD layout %s: unknown module type %s (%s), skipped" % [p, t, id])
			continue
		var w: Control = (WIDGETS[t] as GDScript).new()
		w.name = id
		if w.has_method("setup"):
			w.call("setup", data.get("options", {}))
		var m: Control = HudModule.new()
		m.call("setup", id, data, w)
		m.connect("changed", _on_module_changed)
		_modules_box.add_child(m)
		modules[id] = m
	windows.clear()
	_window_order.clear()
	_windows_box = Control.new()
	_windows_box.name = "Windows"
	_windows_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	_windows_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_windows_box)
	tooltip = Tooltip.new()
	tooltip.name = "Tooltip"
	add_child(tooltip)
	if HudService.edit_mode:
		set_edit(true)


func module(id: String) -> Control:
	return modules.get(id, null)


func widget(id: String) -> Control:
	var m := module(id)
	return m.get("widget") as Control if m else null


# --- the shared tooltip --------------------------------------------------------------------------------------------

## kind "spell" | "item" | "aura"; near = the hovered control's screen rect.
func show_tooltip(kind: String, id: String, near: Rect2, who: Control = null) -> void:
	if tooltip == null or HudService.edit_mode:
		return
	_tip_owner = who
	tooltip.call("show_for", kind, id)
	_place_tooltip.call_deferred(near)


func hide_tooltip(who: Control = null) -> void:
	if tooltip == null:
		return
	if who != null and who != _tip_owner:
		return
	tooltip.visible = false
	_tip_owner = null


func _place_tooltip(near: Rect2) -> void:
	if tooltip == null or not tooltip.visible:
		return
	tooltip.reset_size()
	var ts := tooltip.get_combined_minimum_size()
	tooltip.size = ts
	var area := size
	var pos: Vector2
	var spot := module("tooltip")
	if tooltip_mode == "anchored" and spot != null and bool(spot.get("shown")):
		# grows up and to the left from the tooltip spot's bottom-right corner
		var r := Rect2(spot.position, spot.size * float(spot.get("module_scale")))
		pos = r.end - ts
	else:
		pos = Vector2(near.end.x + 12.0, near.position.y - ts.y - 8.0)
		if pos.y < 0.0:
			pos.y = near.end.y + 8.0
		if pos.x + ts.x > area.x:
			pos.x = near.position.x - ts.x - 12.0
	tooltip.position = pos.clamp(Vector2(4, 4), (area - ts - Vector2(4, 4)).max(Vector2(4, 4)))


# --- Edit Mode -----------------------------------------------------------------------------------------------------

func set_edit(on: bool) -> void:
	hide_tooltip()
	for id: String in modules.keys():
		(modules[id] as Control).call("set_edit", on)
	if on and _overlay == null:
		_overlay = EditOverlay.new()
		_overlay.name = "EditOverlay"
		_overlay.set("root", self)
		add_child(_overlay)
		move_child(_overlay, 0)   # under the modules: the dim layer and grid sit behind them, the panel stays clickable
	elif not on and _overlay != null:
		_overlay.queue_free()
		_overlay = null


func layout_data() -> Dictionary:
	var out := {}
	for id: String in modules.keys():
		out[id] = (modules[id] as Control).call("to_data")
	return out


func _on_module_changed(_id: String) -> void:
	HudService.save_layout(preset, layout_data())


# --- windows (Oct 14 evening): Character, Bags, Talents & Spellbook... from data/hud/windows.json -----------------------

static func window_defs() -> Array:
	if not FileAccess.file_exists(WINDOWS_FILE):
		return []
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(WINDOWS_FILE))
	return (v as Dictionary).get("windows", []) if v is Dictionary else []


static func window_def(id: String) -> Dictionary:
	for d: Variant in window_defs():
		if str((d as Dictionary).get("id", "")) == id:
			return d
	return {}


func has_window(id: String) -> bool:
	return not window_def(id).is_empty()


func is_window_open(id: String) -> bool:
	return windows.has(id) and is_instance_valid(windows[id])


func any_window_open() -> bool:
	return not _window_order.is_empty()


## Opens a window (on `tab` when given). Already open: brings it to the front and switches tab.
func open_window(id: String, tab: String = "") -> Control:
	var d := window_def(id)
	if d.is_empty() or _windows_box == null:
		return null
	if is_window_open(id):
		var ow: Control = windows[id]
		if tab != "":
			ow.call("show_tab", tab)
		_raise(id)
		return ow
	var w: Control = WindowFrame.new()
	w.name = "Window_" + id
	w.call("setup", d, tab)
	w.connect("closed", close_window)
	w.connect("focused", _raise)
	_windows_box.add_child(w)
	windows[id] = w
	_window_order.append(id)
	_place_window.call_deferred(w, id)
	return w


func close_window(id: String) -> void:
	if not is_window_open(id):
		return
	var w: Control = windows[id]
	_save_spot(id, w.position)
	windows.erase(id)
	_window_order.erase(id)
	w.queue_free()


func toggle_window(id: String, tab: String = "") -> void:
	if is_window_open(id) and (tab == "" or str(windows[id].get("tab_id")) == tab):
		close_window(id)
	else:
		open_window(id, tab)


## Closes the window on top; false when none was open (Esc then opens the game menu as before).
func close_top_window() -> bool:
	if _window_order.is_empty():
		return false
	close_window(_window_order[-1])
	return true


func _raise(id: String) -> void:
	if not is_window_open(id):
		return
	_window_order.erase(id)
	_window_order.append(id)
	_windows_box.move_child(windows[id], -1)


func _place_window(w: Control, id: String) -> void:
	if not is_instance_valid(w):
		return
	var spots := _spots()
	var area := size if size.x > 0.0 else get_viewport_rect().size
	if spots.has(id) and spots[id] is Array and (spots[id] as Array).size() == 2:
		w.position = Vector2(float(spots[id][0]), float(spots[id][1]))
	elif id == "bags":
		# WoW-style: bags open bottom-right, above the menu buttons
		w.position = Vector2(area.x - w.size.x - 24.0, area.y - w.size.y - 110.0)
	else:
		# WoW-style: windows open from the left, each new one beside the ones already open
		var x := 60.0
		for oid: String in _window_order:
			if oid != id and oid != "bags" and is_window_open(oid):
				x = maxf(x, (windows[oid] as Control).position.x + (windows[oid] as Control).size.x + 12.0)
		if x + w.size.x > area.x - 20.0:
			x = 60.0 + 30.0 * float(_window_order.size() - 1)
		w.position = Vector2(x, clampf(area.y * 0.42 - w.size.y * 0.5, 20.0, area.y))
	w.position = w.position.clamp(Vector2(0, 0), (area - Vector2(120, 80)).max(Vector2.ZERO))


func _spots() -> Dictionary:
	var WINDOW_SPOTS: String = HudService.window_spots_path
	if not FileAccess.file_exists(WINDOW_SPOTS):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(WINDOW_SPOTS))
	return v if v is Dictionary else {}


func _save_spot(id: String, at: Vector2) -> void:
	var WINDOW_SPOTS: String = HudService.window_spots_path
	var spots := _spots()
	spots[id] = [roundf(at.x), roundf(at.y)]
	DirAccess.make_dir_recursive_absolute(WINDOW_SPOTS.get_base_dir())
	var f := FileAccess.open(WINDOW_SPOTS, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(spots, " "))
