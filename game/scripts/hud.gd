class_name Hud
extends CanvasLayer
## On-screen bits (adapted from the test bed's HUD, Oct 11, 2026): FPS corner, the use hint ("E: ..."),
## short messages, F1 controls, F2 settings, F3 performance numbers, Esc menu. Built in code.
## menus_v1 (Oct 11): Esc opens the menu stack (scripts/ui/menu_stack.gd: pause menu, Settings, Controls & keys,
## Save / Load); F2 opens its Settings screen (the old F2 panel's values live in the settings registry now); the F1
## help is built from the live keys (Keybinds.help_text()); a version label sits in the bottom-right corner; the FPS
## corner follows "Show the FPS counter"; "reduce motion" softens the full-screen flash; "high-contrast text" outlines
## the HUD's labels.

signal resume_pressed
signal quit_pressed
signal menu_requested

# travel (Oct 11): E at the holotable now opens travel (was "holotable: map / globe")
const HELP := """IMMERSIVE ANIMA: the hub

W / S      forward / back             A / D  turn (strafe while the right mouse button is held)
Left drag  swing the camera around you    Right drag  turn and look
Both mouse buttons  walk forward    Num Lock  autorun    Wheel  zoom (all the way in = first person)
C  first / third person    Shift  run (keep holding: sprint)    Space  jump    E  use (holotable: travel)
F  attack (tap: combo, hold: heavy)    R  special    Ctrl  roll    hold Q  guard
K  next character    E at the card station: choose a character    G  god mode (fly anywhere)
N  flip day and night    \\  back to the real clock
F1 this help    F2 settings    F3 performance numbers    Esc menu"""

var status: Label
var hint: Label
var message: Label
var help_panel: PanelContainer
var settings_panel: PanelContainer
var menu_panel: PanelContainer
var perf: Label
var _msg_time: float = 0.0
var _extra: String = ""
var _fps_timer: float = 0.0
# avatar (Oct 11): the health bar, the knocked-out fade and a quick screen flash
var health_bar: ProgressBar
var health_label: Label
var fade_rect: ColorRect
var fade_label: Label
var flash_rect: ColorRect
# menus_v1 (Oct 11): the menu stack and the version label
const MenuStack := preload("res://scripts/ui/menu_stack.gd")
const VersionLabel := preload("res://scripts/ui/version_label.gd")
var menu_stack: CanvasLayer
var version_label: Label
var corner: Label
var _labels: Array[Label] = []


func _ready() -> void:
	layer = 10
	process_mode = Node.PROCESS_MODE_ALWAYS
	status = _label(Vector2(-460, 12), 15, HORIZONTAL_ALIGNMENT_RIGHT)
	status.anchor_left = 1.0
	status.anchor_right = 1.0
	status.size = Vector2(448, 80)
	hint = _label(Vector2(-300, -90), 20, HORIZONTAL_ALIGNMENT_CENTER)
	hint.anchor_top = 1.0
	hint.anchor_bottom = 1.0
	hint.anchor_left = 0.5
	hint.anchor_right = 0.5
	hint.size = Vector2(600, 30)
	message = _label(Vector2(-300, 60), 18, HORIZONTAL_ALIGNMENT_CENTER)
	message.anchor_left = 0.5
	message.anchor_right = 0.5
	message.size = Vector2(600, 30)
	perf = _label(Vector2(12, 12), 14, HORIZONTAL_ALIGNMENT_LEFT)
	perf.visible = false
	help_panel = _panel(_help_text())
	help_panel.visible = false
	# menus_v1 (Oct 11): the old Esc box and F2 panel are replaced by the menu stack; empty hidden panels keep the
	# old names for anything that still looks them up
	menu_panel = PanelContainer.new()
	menu_panel.visible = false
	add_child(menu_panel)
	settings_panel = PanelContainer.new()
	settings_panel.visible = false
	add_child(settings_panel)
	corner = _label(Vector2(12, -26), 14, HORIZONTAL_ALIGNMENT_LEFT)
	corner.anchor_top = 1.0
	corner.anchor_bottom = 1.0
	corner.size = Vector2(700, 20)
	corner.modulate = Color(1, 1, 1, 0.6)
	_make_health()
	menu_stack = MenuStack.new()
	menu_stack.name = "MenuStack"
	menu_stack.set("hud", self)
	add_child(menu_stack)
	version_label = VersionLabel.new()
	add_child(version_label)
	Keybinds.changed.connect(_refresh_help)
	SettingsRegistry.setting_changed.connect(_on_setting)
	_refresh_help()
	_apply_hud_settings()


func _make_health() -> void:
	health_bar = ProgressBar.new()
	health_bar.anchor_top = 1.0
	health_bar.anchor_bottom = 1.0
	health_bar.position = Vector2(12, -64)
	health_bar.size = Vector2(300, 18)
	health_bar.show_percentage = false
	health_bar.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.06, 0.065, 0.09, 0.8)
	bg.set_corner_radius_all(4)
	var fill := StyleBoxFlat.new()
	fill.bg_color = Color(0.35, 0.9, 0.55)
	fill.set_corner_radius_all(4)
	health_bar.add_theme_stylebox_override("background", bg)
	health_bar.add_theme_stylebox_override("fill", fill)
	health_bar.visible = false
	add_child(health_bar)
	health_label = _label(Vector2(16, -88), 15, HORIZONTAL_ALIGNMENT_LEFT)
	health_label.anchor_top = 1.0
	health_label.anchor_bottom = 1.0
	health_label.size = Vector2(400, 22)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(fade_rect)
	fade_label = _label(Vector2(-300, -20), 34, HORIZONTAL_ALIGNMENT_CENTER)
	fade_label.anchor_left = 0.5
	fade_label.anchor_right = 0.5
	fade_label.anchor_top = 0.5
	fade_label.anchor_bottom = 0.5
	fade_label.size = Vector2(600, 44)
	flash_rect = ColorRect.new()
	flash_rect.color = Color(1, 1, 1, 0)
	flash_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	flash_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(flash_rect)


## The player's health (from scripts/combat/player_combat.gd).
func set_health(hp: float, max_hp: float, who: String = "") -> void:
	health_bar.visible = true
	health_bar.max_value = max_hp
	health_bar.value = hp
	var fill := health_bar.get_theme_stylebox("fill") as StyleBoxFlat
	if fill:
		fill.bg_color = Color(0.35, 0.9, 0.55) if hp > max_hp * 0.35 else Color(0.95, 0.35, 0.3)
	health_label.text = "%s   %d / %d" % [who, int(ceil(hp)), int(max_hp)]


## Black fade over everything (0..1) with a caption (the knocked-out screen).
func set_fade(alpha: float, text: String = "") -> void:
	fade_rect.color.a = clampf(alpha, 0.0, 1.0)
	fade_label.text = text
	fade_label.modulate.a = clampf(alpha * 1.5, 0.0, 1.0)


## A quick full-screen flash that fades out.
func flash_screen(colour: Color = Color.WHITE, seconds: float = 0.5) -> void:
	var peak := 0.3 if bool(SettingsRegistry.get_value("reduce_motion")) else 0.9   # menus_v1: softer with "reduce motion"
	flash_rect.color = Color(colour.r, colour.g, colour.b, peak)
	var tw := create_tween()
	tw.tween_property(flash_rect, "color:a", 0.0, seconds)


func _label(pos: Vector2, font_size: int, align: HorizontalAlignment) -> Label:
	var l := Label.new()
	l.position = pos
	l.horizontal_alignment = align
	l.add_theme_font_size_override("font_size", font_size)
	l.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
	l.add_theme_constant_override("shadow_offset_x", 1)
	l.add_theme_constant_override("shadow_offset_y", 1)
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(l)
	_labels.append(l)
	return l


func _panel(text: String) -> PanelContainer:
	var p := PanelContainer.new()
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.06, 0.065, 0.09, 0.88)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(18)
	sb.border_color = Color(0.25, 0.94, 0.85, 0.5)
	sb.set_border_width_all(1)
	p.add_theme_stylebox_override("panel", sb)
	p.anchor_left = 0.5
	p.anchor_top = 0.5
	p.anchor_right = 0.5
	p.anchor_bottom = 0.5
	p.position = Vector2(-330, -170)
	var l := Label.new()
	l.text = text
	l.add_theme_font_size_override("font_size", 16)
	p.add_child(l)
	add_child(p)
	return p


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("menu"):
		menu_requested.emit()
		get_viewport().set_input_as_handled()
	elif menu_stack and menu_stack.call("is_open"):
		return   # menus_v1: while the menu is up, F1 / F2 / F3 stay out of the way (it handles its own keys)
	elif event.is_action_pressed("help"):
		toggle_help()
	elif event.is_action_pressed("settings_panel"):
		toggle_settings()
	elif event.is_action_pressed("perf_overlay"):
		perf.visible = not perf.visible


func toggle_help() -> void:
	help_panel.visible = not help_panel.visible
	settings_panel.visible = false


## menus_v1: F2 opens the menu straight on its Settings screen (the world pauses like Esc).
func toggle_settings() -> void:
	help_panel.visible = false
	if bool(menu_stack.call("is_open")):
		if str(menu_stack.call("top_name")) == "settings":
			menu_stack.call("resume")
		else:
			menu_stack.call("open_screen", "settings")
		return
	menu_requested.emit()   # the scene pauses and calls open_menu()
	if not bool(menu_stack.call("is_open")):
		open_menu()         # nothing listening (a test scene): open it here
	menu_stack.call("open_screen", "settings")


func open_menu() -> void:
	SaveManager.call("grab_menu_shot")   # the picture for saves made from the menu (taken before the menu shows)
	help_panel.visible = false
	settings_panel.visible = false
	menu_stack.call("open_pause")
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE


func close_menu() -> void:
	menu_panel.visible = false
	help_panel.visible = false
	settings_panel.visible = false
	if menu_stack and bool(menu_stack.call("is_open")):
		menu_stack.call("clear")
	SaveManager.call("clear_menu_shot")


func is_menu_open() -> bool:
	return menu_stack != null and bool(menu_stack.call("is_open"))


## The menu's Resume / Quit (the scene listens: hub_main.gd / region_shell.gd unpause, or quit).
func request_resume() -> void:
	resume_pressed.emit()


func request_quit() -> void:
	quit_pressed.emit()


# --- menus_v1 (Oct 11): live keys in the help, HUD options -----------------------------------------------------

func _help_text() -> String:
	var t: String = Keybinds.call("help_text")
	var scene := get_parent()
	if scene and scene.has_meta(&"region_id") and str(scene.get_meta(&"region_id")) != "hub":
		var rid := str(scene.get_meta(&"region_id"))
		var nm := str(AnimaTravelPoints.get_region(rid).get("name", rid.capitalize()))
		t = t.replace("IMMERSIVE ANIMA: the hub", "IMMERSIVE ANIMA: " + nm).replace("(holotable: travel)", "(travel beacon: home)")
	return t


func _refresh_help() -> void:
	if help_panel and help_panel.get_child_count() > 0 and help_panel.get_child(0) is Label:
		(help_panel.get_child(0) as Label).text = _help_text()
	if corner:
		corner.text = "Esc: menu   %s: controls   %s: settings   %s: performance   %s / %s: quicksave / load" % [
			Keybinds.call("key_text", "help"), Keybinds.call("key_text", "settings_panel"), Keybinds.call("key_text", "perf_overlay"),
			Keybinds.call("key_text", "quicksave"), Keybinds.call("key_text", "quickload")]


func _on_setting(id: String, _v: Variant) -> void:
	if id in ["show_fps", "high_contrast"]:
		_apply_hud_settings()


func _apply_hud_settings() -> void:
	status.visible = bool(SettingsRegistry.get_value("show_fps"))
	var hc := bool(SettingsRegistry.get_value("high_contrast"))
	for l: Label in _labels:
		if is_instance_valid(l):
			l.add_theme_constant_override("outline_size", 6 if hc else 0)
			l.add_theme_color_override("font_outline_color", Color(0.02, 0.03, 0.08))


func set_hint(text: String) -> void:
	hint.text = text   # kept as the full string ("E: Talk to Ketta"); drawn by the key-cap row below
	_hint_row(text)


## 2026-10-23 (Tyler: "show the letter E in a small icon beside the wording of the action"): a key-cap with the key and
## the action beside it, bottom centre. "E: Talk to Ketta" -> [E] Talk to Ketta; text with no "KEY: " prefix shows plain.
var _hint_box: HBoxContainer
var _hint_key: Label
var _hint_cap: PanelContainer
var _hint_text: Label


func _hint_row(text: String) -> void:
	if _hint_box == null:
		_hint_box = HBoxContainer.new()
		_hint_box.alignment = BoxContainer.ALIGNMENT_CENTER
		_hint_box.add_theme_constant_override("separation", 10)
		_hint_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hint_box.anchor_left = 0.5
		_hint_box.anchor_right = 0.5
		_hint_box.anchor_top = 1.0
		_hint_box.anchor_bottom = 1.0
		_hint_box.offset_left = -320.0
		_hint_box.offset_right = 320.0
		_hint_box.offset_top = -96.0
		_hint_box.offset_bottom = -60.0
		add_child(_hint_box)
		_hint_cap = PanelContainer.new()
		var sb := StyleBoxFlat.new()
		sb.bg_color = Color(0.08, 0.07, 0.1, 0.85)
		sb.border_color = Color(1.0, 0.85, 0.45)
		sb.set_border_width_all(2)
		sb.set_corner_radius_all(6)
		sb.content_margin_left = 9
		sb.content_margin_right = 9
		sb.content_margin_top = 2
		sb.content_margin_bottom = 2
		_hint_cap.add_theme_stylebox_override("panel", sb)
		_hint_cap.mouse_filter = Control.MOUSE_FILTER_IGNORE
		_hint_key = Label.new()
		_hint_key.add_theme_font_size_override("font_size", 20)
		_hint_key.add_theme_color_override("font_color", Color(1.0, 0.9, 0.55))
		_hint_cap.add_child(_hint_key)
		_hint_box.add_child(_hint_cap)
		_hint_text = Label.new()
		_hint_text.add_theme_font_size_override("font_size", 20)
		_hint_text.add_theme_color_override("font_shadow_color", Color(0, 0, 0, 0.8))
		_hint_text.add_theme_constant_override("shadow_offset_x", 1)
		_hint_text.add_theme_constant_override("shadow_offset_y", 1)
		_hint_box.add_child(_hint_text)
	var i := text.find(": ")
	var key := text.substr(0, i) if i > 0 and i <= 8 and not text.substr(0, i).contains(" ") else ""
	_hint_cap.visible = key != ""
	_hint_key.text = key
	_hint_text.text = text.substr(i + 2) if key != "" else text
	_hint_box.visible = text != ""
	hint.visible = false


func flash(text: String, seconds: float = 2.5) -> void:
	# skills (Oct 12): a shim: the old single line now posts to the Notify lanes (scripts/ui/notify.gd), so a new
	# message never overwrites one still being read; the old label is the fallback when Notify is missing
	var nt := get_node_or_null(^"/root/Notify")
	if nt:
		nt.call("post", "system", text, {"seconds": seconds})
		return
	message.text = text
	_msg_time = seconds
	message.modulate.a = 1.0


## Extra line under the FPS (for example "Bouncing light: baking...").
func set_extra(text: String) -> void:
	_extra = text


func _process(delta: float) -> void:
	if _msg_time > 0.0:
		_msg_time -= delta
		message.modulate.a = clampf(_msg_time, 0.0, 1.0)
	_fps_timer -= delta
	if _fps_timer > 0.0:
		return
	_fps_timer = 0.25
	var fps := Engine.get_frames_per_second()
	var ms := 1000.0 / maxf(fps, 1.0)
	status.text = "%d FPS - %.1f ms%s" % [fps, ms, ("\n" + _extra) if _extra != "" else ""]
	status.add_theme_color_override("font_color", Color(1.0, 0.35, 0.3) if fps < 30.0 else Color(0.92, 0.92, 0.88))
	if perf.visible:
		var vp := get_viewport().get_viewport_rid()
		perf.text = "draw calls %d   objects %d   triangles %.2f M\nGPU %.2f ms   CPU %.2f ms   video memory %d MB\nplants built %d" % [
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_DRAW_CALLS_IN_FRAME),
			RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_OBJECTS_IN_FRAME),
			float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_TOTAL_PRIMITIVES_IN_FRAME)) / 1000000.0,
			RenderingServer.viewport_get_measured_render_time_gpu(vp),
			RenderingServer.viewport_get_measured_render_time_cpu(vp) + RenderingServer.get_frame_setup_time_cpu(),
			int(float(RenderingServer.get_rendering_info(RenderingServer.RENDERING_INFO_VIDEO_MEM_USED)) / 1048576.0),
			FloraChunk.built_count]
