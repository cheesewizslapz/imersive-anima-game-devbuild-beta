extends PanelContainer
## One HUD window (world-build, Oct 14, 2026): a void glass panel with a title bar (icon, title, close), a row of
## tabs and the page of the chosen tab. Built from one entry of data/hud/windows.json; the page itself comes from
## scripts/hud/window_pages.gd. Drag the title bar to move it (the spot is remembered per window). The page is
## rebuilt when the game data it shows changes (bag, gear, skills, coins, quests), at most once a frame.

signal closed(window_id: String)
signal focused(window_id: String)

const Pages := preload("res://scripts/hud/window_pages.gd")

var def: Dictionary = {}
var window_id: String = ""
var tab_id: String = ""
var _tabs_row: HBoxContainer
var _content: MarginContainer
var _tab_buttons: Dictionary = {}
var _dragging := false
var _dirty := false


func setup(d: Dictionary, start_tab: String = "") -> void:
	def = d
	window_id = str(d.get("id", ""))
	var tabs: Array = d.get("tabs", [])
	tab_id = start_tab if start_tab != "" else (str((tabs[0] as Dictionary).get("id", "")) if not tabs.is_empty() else "")


func _ready() -> void:
	theme_type_variation = "HudWindow"
	mouse_filter = Control.MOUSE_FILTER_STOP
	var sz: Array = def.get("size", [720, 560])
	custom_minimum_size = Vector2(float(sz[0]), float(sz[1]))
	size = custom_minimum_size
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 8)
	add_child(col)
	# title bar
	var bar := HBoxContainer.new()
	bar.name = "TitleBar"
	bar.mouse_filter = Control.MOUSE_FILTER_STOP
	bar.mouse_default_cursor_shape = Control.CURSOR_MOVE
	bar.gui_input.connect(_on_bar_input)
	col.add_child(bar)
	var ip := str(def.get("icon", ""))
	if ip != "" and ResourceLoader.exists(ip):
		var ic := TextureRect.new()
		ic.texture = load(ip) as Texture2D
		ic.custom_minimum_size = Vector2(28, 28)
		ic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		ic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		ic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(ic)
	var title := Label.new()
	title.theme_type_variation = "HudTitle"
	title.text = str(def.get("title", window_id.capitalize()))
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	title.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.add_child(title)
	var key := str(def.get("key", ""))
	if key != "":
		var kl := Label.new()
		kl.theme_type_variation = "HudDim"
		kl.text = "[%s]" % key
		kl.mouse_filter = Control.MOUSE_FILTER_IGNORE
		bar.add_child(kl)
	var x := Button.new()
	x.name = "Close"
	x.text = "✕"
	x.theme_type_variation = "HudMicro"
	x.focus_mode = Control.FOCUS_NONE
	x.custom_minimum_size = Vector2(30, 30)
	x.tooltip_text = "Close (Esc)"
	x.pressed.connect(close)
	bar.add_child(x)
	# tabs
	_tabs_row = HBoxContainer.new()
	_tabs_row.name = "Tabs"
	_tabs_row.add_theme_constant_override("separation", 4)
	col.add_child(_tabs_row)
	var group := ButtonGroup.new()
	for t: Variant in def.get("tabs", []):
		var td: Dictionary = t
		var b := Button.new()
		b.name = str(td.get("id", ""))
		b.text = str(td.get("label", b.name))
		if str(td.get("status", "real")) == "layout":
			b.text += "  ·"
			b.tooltip_text = "Laid out, not built yet"
		b.theme_type_variation = "HudTab"
		b.toggle_mode = true
		b.button_group = group
		b.focus_mode = Control.FOCUS_NONE
		var tid := str(td.get("id", ""))
		b.pressed.connect(func() -> void: show_tab(tid))
		_tabs_row.add_child(b)
		_tab_buttons[tid] = b
	_tabs_row.visible = _tab_buttons.size() > 1
	# content
	_content = MarginContainer.new()
	_content.name = "Content"
	_content.size_flags_vertical = Control.SIZE_EXPAND_FILL
	col.add_child(_content)
	show_tab(tab_id)
	_watch_data()


func tab_def(id: String) -> Dictionary:
	for t: Variant in def.get("tabs", []):
		if str((t as Dictionary).get("id", "")) == id:
			return t
	return {}


func show_tab(id: String) -> void:
	if tab_def(id).is_empty():
		var tabs: Array = def.get("tabs", [])
		if tabs.is_empty():
			return
		id = str((tabs[0] as Dictionary).get("id", ""))
	tab_id = id
	if _tab_buttons.has(id):
		(_tab_buttons[id] as Button).button_pressed = true
	_rebuild()


func _rebuild() -> void:
	_dirty = false
	if _content == null:
		return
	for c: Node in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	var page := Pages.build(tab_def(tab_id), self)
	if page:
		page.size_flags_vertical = Control.SIZE_EXPAND_FILL
		_content.add_child(page)


## Rebuilds the page at the end of this frame (many data signals in one frame make one rebuild).
func refresh() -> void:
	if _dirty:
		return
	_dirty = true
	_rebuild.call_deferred()


func _watch_data() -> void:
	for pair: Array in [["/root/Inventory", "inventory_changed"], ["/root/CharacterRoster", "roster_changed"],
			["/root/AdventureSkills", "data_changed"], ["/root/AdventureSkills", "level_up"], ["/root/Economy", "balance_changed"],
			["/root/UiState", "quests_changed"]]:
		var n := get_node_or_null(NodePath(str(pair[0])))
		if n and n.has_signal(str(pair[1])):
			var argc := 0
			for sg: Dictionary in n.get_signal_list():
				if str(sg["name"]) == str(pair[1]):
					argc = (sg["args"] as Array).size()
			n.connect(str(pair[1]), refresh.unbind(argc) if argc > 0 else refresh)


func close() -> void:
	closed.emit(window_id)


func _on_bar_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).button_index == MOUSE_BUTTON_LEFT:
		_dragging = (e as InputEventMouseButton).pressed
		if _dragging:
			focused.emit(window_id)
	elif e is InputEventMouseMotion and _dragging:
		position += (e as InputEventMouseMotion).relative
		_clamp()


func _gui_input(e: InputEvent) -> void:
	if e is InputEventMouseButton and (e as InputEventMouseButton).pressed:
		focused.emit(window_id)


func _clamp() -> void:
	var area := get_parent_area_size()
	position = position.clamp(Vector2(-size.x + 80.0, 0.0), area - Vector2(80.0, 40.0))
