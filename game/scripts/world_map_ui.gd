extends CanvasLayer
## The M map with fast travel, for the hub and every region (Claude, Oct 11, 2026; v2 by the map helper, Oct 11).
##  M (or T)        open / close the map
##  mouse wheel     zoom, around the mouse (small places, names and icons appear as you zoom in)
##  left drag       pan
##  click a place   fast travel there (teal flash), also from the list on the right
##  C               centre on you          Esc   close
##  TRAVEL          the side panel's buttons travel to the hub or another region (the same portal as the holotable)
##  zoom out past the whole region (or PLANET VIEW, or P): the planet view, every region pinned on the planet
##                  (scripts/map/planet_view.gd, data/map/planet.json; planet_map helper, Oct 11)
## Which map: the region of the scene it is added to (RegionShell's "region_id" meta, else AnimaTravel.current_region,
## else the hub). Data: data/map/<region>_places.json (hub: hub_places.json) with the picture, places (type = icon,
## tier = zoom level they show at), area names and the picture's frame, all in Godot world coordinates. Pictures are
## painted by tools/map/make_maps.py and load once, off the main thread, straight from the file (no import step).
## Outdoor places take their height from Terrain3D when you arrive; the player is held in place until the ground's
## collision exists, so nobody falls through the terrain. Closed, the map does no work at all (no process callbacks).
## Live dots: the giant, beasts, herds and people of the scene, positions read 4 times a second while it is open.
## menus_v1 (Oct 11): a WAYPOINTS tab beside the place list (the saved locations from the Waypoints autoload: the
## ones found here, your own marks with rename / delete, and the ones found in other regions, each with travel), and
## markers on the map: a gold ring on every unlocked place, a violet pin for each of your marks.
## build-1-40 C4 (2026-10-20, PROVISIONAL): while an adventure profile is entered (Campaign.is_active()) the hub map
## reads data/map/hub_places_campaign.json instead (reloaded when a profile is entered or left): the campaign sites and
## waygraves, each shown from its reveal_class_level or once discovered, and the surveyed ROUTE01/ROUTE02 lines once
## revealed (Waypoints.route_revealed). Clicking a place (or its number, or its row) SELECTS it: the side panel says
## whether it is discovered and its FAST TRAVEL button travels there through Waypoints.travel_to (discovered places
## only, under the loading screen). No click-a-place teleport and no region travel in the adventure.

const TEAL := Color(0.25, 0.94, 0.85)
const VIOLET := Color(0.71, 0.36, 1.0)
const GOLD := Color(1.0, 0.83, 0.42)
const INK := Color(0.05, 0.06, 0.1)
const TYPE_COLOUR := {
	"home": Color(0.71, 0.36, 1.0), "pad": Color(0.25, 0.94, 0.85), "plaza": Color(0.98, 0.72, 0.45),
	"landmark": Color(1.0, 0.58, 0.62), "view": Color(0.62, 0.86, 1.0), "water": Color(0.36, 0.7, 1.0),
	"falls": Color(0.82, 0.97, 1.0), "trail": Color(0.93, 0.82, 0.6), "creature": Color(0.62, 0.95, 0.45),
	"grave": Color(0.78, 0.86, 0.74), "town": Color(1.0, 0.78, 0.5),
}
const TYPE_NAME := {
	"home": "Home", "pad": "Travel point", "plaza": "Plaza", "landmark": "Landmark", "view": "Viewpoint",
	"water": "Water", "falls": "Waterfall", "trail": "Trail end", "creature": "Creature home",
	"grave": "Waygrave", "town": "Town",
}
## build-1-40 C4: the adventure's map file (hub only) and the route line colours.
const CAMPAIGN_FILE := "res://data/map/hub_places_campaign.json"
const ROUTE_COLOUR := Color(1.0, 0.83, 0.42, 0.9)
const ROUTE_INK := Color(0.05, 0.06, 0.1, 0.75)
const LABEL_STYLE := {   # kind: [font size, colour]
	"region": [30, Color(1.0, 0.95, 0.82, 0.9)], "area": [20, Color(1.0, 0.94, 0.8)],
	"district": [17, Color(0.78, 1.0, 0.8)], "water": [18, Color(0.72, 0.9, 1.0)],
	"feature": [15, Color(0.95, 0.95, 0.98)], "trail": [14, Color(0.96, 0.86, 0.66)],
	"landmark": [15, Color(1.0, 0.8, 0.78)],
}
## build-1-40 B2: campaign objective pins (the same feed as the minimap: Interaction.objective_pins).
const Interaction := preload("res://scripts/campaign/interaction.gd")
const DOT_GIANT := 0
const DOT_CREATURE := 1
const DOT_NPC := 2
const DOT_HERD := 3

## Region this map shows ("" = find it from the scene when the map enters the tree).
var region_id: String = ""
var player: Node3D
var terrain: Node3D
var hud: Node
var map_tex: Texture2D
var near_tex: Texture2D
var places: Array = []
var labels: Array = []
var title: String = "ANIMA HUB"
var subtitle: String = ""
var origin := Vector2(-2048.0, -2022.0)   ## Godot (x, z) at the picture's top-left pixel
var mpp: float = 2.0                       ## metres per picture pixel
var map_px: int = 2048                     ## picture width and height in pixels
var near_origin := Vector2.ZERO            ## the close-up picture's frame (hub only): top-left (x, z) and size in metres
var near_size: float = 0.0

var _root: Control
var _view: Control
var _list: VBoxContainer
var _travel_list: VBoxContainer
var _flash: ColorRect
var _open: bool = false
var _zoom: float = 1.0
var _center := Vector2(1024, 1024)         ## picture pixel at the middle of the view
var _drag: bool = false
var _press := Vector2.ZERO
var _moved: bool = false
var _hover: int = -1
var _hold_target := Vector3.ZERO
var _hold_time: float = -1.0
var _was_controls: bool = true
var _font: Font
var _clusters: Array = []                  ## places too close to tell apart at this zoom: [[i, j, ...], ...]
var _cluster_of: PackedInt32Array = PackedInt32Array()
var _anchors: PackedVector2Array = PackedVector2Array()
var _shown: PackedInt32Array = PackedInt32Array()   ## places shown at this zoom
var _task: int = -1
var _img: Image
var _near_img: Image
var _map_path: String = ""
var _near_path: String = ""
var _dots: Array[Node3D] = []
var _dot_kind: PackedInt32Array = PackedInt32Array()
var _dot_pos: PackedVector2Array = PackedVector2Array()
var _dot_clock: float = 0.0
var _planet: Control                       ## planet (Oct 11): the planet view, made the first time it opens
var _planet_btn: Button
# menus_v1 (Oct 11): the waypoints tab
var _places_scroll: ScrollContainer
var _wp_scroll: ScrollContainer
var _wp_list: VBoxContainer
var _tab_places: Button
var _tab_wp: Button
var _wp_tab_on: bool = false
## build-1-40 C4: the adventure branch.
var campaign_map: bool = false             ## the places come from the adventure's map file now
var selected: int = -1                     ## the selected place (adventure: click selects, FAST TRAVEL goes)
var _title_label: Label
var _sub_label: Label
var _help_label: Label
var _travel_head: Label
var _sel_box: VBoxContainer
var _sel_label: Label
var _sel_btn: Button


func _ready() -> void:
	layer = 60
	process_mode = Node.PROCESS_MODE_ALWAYS
	_font = ThemeDB.fallback_font
	var scene := _scene()
	if region_id == "":
		if scene and scene.has_meta(&"region_id"):
			region_id = str(scene.get_meta(&"region_id"))
		else:
			region_id = AnimaTravel.current_region(get_tree())
		if region_id == "":
			region_id = "hub"
	_load_data()
	_build_ui()
	if scene:
		hud = scene.get_node_or_null(^"Hud")
	_find_terrain()
	var camp := get_node_or_null(^"/root/Campaign")   # build-1-40 C4: the adventure's own map while a profile is in
	if camp:
		for sig: StringName in [&"profile_entered", &"profile_left"]:
			if camp.has_signal(sig):
				camp.connect(sig, _on_campaign_profile)
	set_physics_process(false)
	set_process(_task >= 0)
	get_tree().create_timer(4.0 if region_id == "hub" else 9.0).timeout.connect(func() -> void:
		if hud and is_instance_valid(hud) and hud.has_method("flash"):
			hud.call("flash", "Press M for the map: fast travel, and travel to the regions", 5.0))


## The scene this map belongs to: its parent (hub_main / RegionShell adds it), else the current scene.
func _scene() -> Node:
	var p := get_parent()
	if p and (p.has_node(^"Terrain") or p.has_node(^"Hud")):
		return p
	return get_tree().current_scene


func _find_terrain() -> void:
	var scene := _scene()
	if scene == null:
		return
	terrain = scene.get_node_or_null(^"Terrain/Terrain3D") as Node3D
	if terrain == null:
		var found := scene.find_children("*", "Terrain3D", true, false)
		if not found.is_empty():
			terrain = found[0] as Node3D


func _places_file() -> String:
	if _wants_campaign_map():
		return CAMPAIGN_FILE
	return "res://data/map/%s_places.json" % region_id


## build-1-40 C4: the hub map uses the adventure's file while a profile is entered.
func _wants_campaign_map() -> bool:
	return region_id == "hub" and _campaign_active() and FileAccess.file_exists(CAMPAIGN_FILE)


func _on_campaign_profile(_profile_name: String) -> void:
	_sync_campaign_map()


## build-1-40 C4: a profile was entered or left while this map exists: reload the places (same picture) and the list.
func _sync_campaign_map() -> void:
	if _wants_campaign_map() == campaign_map or not is_inside_tree():
		return
	var path := _places_file()
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not (d is Dictionary):
		return
	var dd: Dictionary = d
	campaign_map = path == CAMPAIGN_FILE
	places = dd.get("places", [])
	labels = dd.get("labels", [])
	title = str(dd.get("title", region_id.to_upper()))
	subtitle = str(dd.get("subtitle", ""))
	near_size = float(dd.get("near_size_m", 0.0)) if str(dd.get("near_image", "")) != "" else 0.0   # same main picture
	selected = -1
	_hover = -1
	_clusters.clear()
	_anchors.clear()
	_shown.clear()
	_cluster_of = PackedInt32Array()
	if _title_label:
		_title_label.text = title
		_sub_label.text = subtitle
	_fill_place_list()
	if _view:
		_view.queue_redraw()


func _load_data() -> void:
	var path := _places_file()
	campaign_map = path == CAMPAIGN_FILE
	if not FileAccess.file_exists(path):
		push_warning("world map: no map data for region '%s' (%s)" % [region_id, path])
		return
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not d is Dictionary:
		return
	var dd: Dictionary = d
	places = dd.get("places", [])
	labels = dd.get("labels", [])
	title = str(dd.get("title", region_id.to_upper()))
	subtitle = str(dd.get("subtitle", ""))
	var o: Array = dd.get("map_origin_godot", [-2048.0, -2048.0])
	origin = Vector2(float(o[0]), float(o[1]))
	mpp = float(dd.get("meters_per_pixel", 2.0))
	map_px = int(dd.get("map_px", roundi(float(dd.get("map_size_m", 4096.0)) / mpp)))
	_center = Vector2(map_px, map_px) * 0.5
	_map_path = str(dd.get("map_image", ""))
	_near_path = str(dd.get("near_image", ""))
	if _near_path != "":
		var no: Array = dd.get("near_origin_godot", [0.0, 0.0])
		near_origin = Vector2(float(no[0]), float(no[1]))
		near_size = float(dd.get("near_size_m", 0.0))
	# pictures: decoded with mipmaps on a worker thread, made into textures when ready (see _process)
	_task = WorkerThreadPool.add_task(_load_pictures, false, "world map pictures")


func _load_pictures() -> void:
	if _map_path != "":
		var img := Image.load_from_file(_map_path)
		if img and not img.is_empty():
			img.generate_mipmaps()
			_img = img
	if _near_path != "":
		var ni := Image.load_from_file(_near_path)
		if ni and not ni.is_empty():
			ni.generate_mipmaps()
			_near_img = ni


func is_loaded() -> bool:
	return _task < 0


func _finish_load() -> void:
	WorkerThreadPool.wait_for_task_completion(_task)
	_task = -1
	if _img:
		map_tex = ImageTexture.create_from_image(_img)
	if _near_img:
		near_tex = ImageTexture.create_from_image(_near_img)
	_img = null
	_near_img = null
	if _view:
		_view.queue_redraw()


func _build_ui() -> void:
	_root = Control.new()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP
	_root.visible = false
	add_child(_root)
	var dim := ColorRect.new()
	dim.color = Color(0.03, 0.04, 0.08, 0.86)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(dim)
	_view = Control.new()
	_view.clip_contents = true
	_view.anchor_right = 1.0
	_view.anchor_bottom = 1.0
	_view.offset_left = 24
	_view.offset_top = 24
	_view.offset_right = -330
	_view.offset_bottom = -24
	_view.mouse_filter = Control.MOUSE_FILTER_STOP
	_view.texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_view.draw.connect(_draw_map)
	_view.gui_input.connect(_on_view_input)
	_root.add_child(_view)
	var side := PanelContainer.new()
	side.anchor_left = 1.0
	side.anchor_right = 1.0
	side.anchor_bottom = 1.0
	side.offset_left = -310
	side.offset_top = 24
	side.offset_right = -24
	side.offset_bottom = -24
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.07, 0.09, 0.15, 0.92)
	sb.border_color = TEAL
	sb.set_border_width_all(2)
	sb.set_corner_radius_all(10)
	sb.set_content_margin_all(14)
	side.add_theme_stylebox_override("panel", sb)
	_root.add_child(side)
	var box := VBoxContainer.new()
	box.add_theme_constant_override("separation", 7)
	side.add_child(box)
	_title_label = _label(title, 28, TEAL)
	box.add_child(_title_label)
	var sub := _label(subtitle, 14, Color(0.8, 0.85, 0.95))
	sub.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	sub.custom_minimum_size.x = 240
	box.add_child(sub)
	_sub_label = sub
	# menus_v1 (Oct 11): PLACES (fast travel, as before) | WAYPOINTS (saved locations)
	var tabs := HBoxContainer.new()
	tabs.add_theme_constant_override("separation", 4)
	box.add_child(tabs)
	_tab_places = _button("FAST TRAVEL", "Every place on this map")
	_tab_wp = _button("WAYPOINTS", "Saved locations you have found, and your own marks")
	for t: Button in [_tab_places, _tab_wp]:
		t.toggle_mode = true
		t.alignment = HORIZONTAL_ALIGNMENT_CENTER
		t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		t.add_theme_color_override("font_pressed_color", GOLD)
		tabs.add_child(t)
	_tab_places.pressed.connect(_show_waypoints_tab.bind(false))
	_tab_wp.pressed.connect(_show_waypoints_tab.bind(true))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	box.add_child(scroll)
	_places_scroll = scroll
	_wp_scroll = ScrollContainer.new()
	_wp_scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	_wp_scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	_wp_scroll.visible = false
	box.add_child(_wp_scroll)
	_wp_list = VBoxContainer.new()
	_wp_list.add_theme_constant_override("separation", 4)
	_wp_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_wp_scroll.add_child(_wp_list)
	_show_waypoints_tab(false)
	_list = VBoxContainer.new()
	_list.add_theme_constant_override("separation", 4)
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	scroll.add_child(_list)
	_fill_place_list()
	# build-1-40 C4: the selected place and its FAST TRAVEL button (adventure only)
	_sel_box = VBoxContainer.new()
	_sel_box.add_theme_constant_override("separation", 4)
	box.add_child(_sel_box)
	_sel_label = _label("", 14, Color(0.85, 0.92, 1.0))
	_sel_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_sel_label.custom_minimum_size.x = 240
	_sel_box.add_child(_sel_label)
	_sel_btn = _button("➜  FAST TRAVEL", "Travel to the selected place (discovered places only)")
	_sel_btn.alignment = HORIZONTAL_ALIGNMENT_CENTER
	_sel_btn.pressed.connect(func() -> void: fast_travel(selected))
	_sel_box.add_child(_sel_btn)
	_travel_head = _label("TRAVEL", 17, GOLD)
	box.add_child(_travel_head)
	_travel_list = VBoxContainer.new()
	_travel_list.add_theme_constant_override("separation", 4)
	box.add_child(_travel_list)
	for r: Dictionary in AnimaTravelPoints.list_regions():
		var id := str(r.get("id", ""))
		var here := id == region_id
		var b := _button(("◉  %s  (you are here)" if here else "➜  %s") % str(r.get("name", id)), str(r.get("alien_name", "")))
		b.disabled = here
		b.set_meta(&"region_id", id)
		b.pressed.connect(travel_to_region.bind(id))
		_travel_list.add_child(b)
	# planet (Oct 11): the whole planet with every region on it (also: zoom out past the whole region, or P)
	_planet_btn = _button("◎  PLANET VIEW  (zoom out)", "The whole planet with every region pinned on it: click a pin to travel there")
	_planet_btn.pressed.connect(func() -> void: set_planet(not is_planet()))
	box.add_child(_planet_btn)
	var help: Label = _label("", 12, Color(0.75, 0.8, 0.9))
	help.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	help.custom_minimum_size.x = 240
	box.add_child(help)
	_help_label = help
	_update_side()
	_flash = ColorRect.new()
	_flash.color = Color(TEAL.r, TEAL.g, TEAL.b, 0.0)
	_flash.set_anchors_preset(Control.PRESET_FULL_RECT)
	_flash.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_flash)


## The place rows of the FAST TRAVEL tab (adventure: only the places shown on the map, each marked found or not).
func _fill_place_list() -> void:
	if _list == null:
		return
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	var wps := get_node_or_null(^"/root/Waypoints")
	for i in places.size():
		if not _place_visible(i):
			continue
		var p: Dictionary = places[i]
		var key := "%d  " % (i + 1) if i < 9 else ("0  " if i == 9 else "    ")
		var text := key + String(p.get("name", "?"))
		var tip := String(p.get("note", ""))
		if campaign_map and wps:
			var open := bool(wps.call("can_fast_travel", _place_wp_id(i)))
			text = key + ("◆  " if open else "?  ") + String(p.get("name", "?"))
			tip += "\n" + ("Found: select it, then FAST TRAVEL" if open else "Not found yet: walk within 8 m of it to open fast travel")
		var b := _button(text, tip)
		b.pressed.connect(_travel.bind(i))
		b.mouse_entered.connect(func() -> void:
			_hover = i
			_view.queue_redraw())
		_list.add_child(b)


## build-1-40 C4: the Waypoints id of place i ("waypoint.<region>.<id>").
func _place_wp_id(i: int) -> String:
	return "waypoint.%s.%s" % [region_id, str((places[i] as Dictionary).get("id", ""))] if i >= 0 and i < places.size() else ""


## build-1-40 C4: in the adventure a place shows from its reveal level or once found (Waypoints.place_revealed).
func _place_visible(i: int) -> bool:
	if not campaign_map:
		return true
	var wps := get_node_or_null(^"/root/Waypoints")
	if wps == null:
		return true
	var w: Dictionary = wps.call("get_waypoint", _place_wp_id(i))
	return w.is_empty() or bool(wps.call("place_revealed", w))


## The side panel's adventure parts: the selection and its FAST TRAVEL button; region travel hidden; the help line.
func _update_side() -> void:
	if _help_label == null:
		return
	if campaign_map:
		_help_label.text = "M close  ·  wheel zoom  ·  drag to pan  ·  C centre on you\nclick a place (or its number) to select it, then FAST TRAVEL: only places you have found\nthe gold lines are the long roads between regions"
	else:
		_help_label.text = "M close  ·  wheel zoom  ·  drag to pan  ·  C centre on you\nclick a place or a number key to fast travel\nzoom out past the edge, or P: the planet"
	_travel_head.visible = not campaign_map
	_travel_list.visible = not campaign_map
	_sel_box.visible = campaign_map
	if not campaign_map:
		return
	var wps := get_node_or_null(^"/root/Waypoints")
	if selected < 0 or selected >= places.size() or wps == null:
		_sel_label.text = "Select a place on the map or in the list."
		_sel_btn.disabled = true
		return
	var p: Dictionary = places[selected]
	var open := bool(wps.call("can_fast_travel", _place_wp_id(selected)))
	_sel_label.text = "%s\n%s\n%s" % [String(p.get("name", "")), String(p.get("note", "")),
		"Found: fast travel is open." if open else "Not found yet: walk within 8 m of it to open fast travel."]
	_sel_btn.disabled = not open


## build-1-40 C4: select place i (adventure).
func select_place(i: int) -> void:
	selected = i if i >= 0 and i < places.size() and _place_visible(i) else -1
	_update_side()
	if _view:
		_view.queue_redraw()


## build-1-40 C4: fast travel to place i in the adventure (discovered places only, Waypoints.travel_to). False if not.
func fast_travel(i: int) -> bool:
	if not campaign_map or i < 0 or i >= places.size():
		return false
	var wps := get_node_or_null(^"/root/Waypoints")
	var id := _place_wp_id(i)
	if wps == null or not bool(wps.call("can_fast_travel", id)):
		if hud and is_instance_valid(hud) and hud.has_method("flash"):
			hud.call("flash", "You have not found that place yet: walk there first", 3.0)
		return false
	set_open(false)
	return bool(wps.call("travel_to", id))


func _button(text: String, tip: String) -> Button:
	var b := Button.new()
	b.text = text
	b.tooltip_text = tip
	b.alignment = HORIZONTAL_ALIGNMENT_LEFT
	b.clip_text = true
	b.add_theme_font_size_override("font_size", 15)
	var nb := StyleBoxFlat.new()
	nb.bg_color = Color(0.12, 0.16, 0.25, 0.95)
	nb.set_corner_radius_all(6)
	nb.set_content_margin_all(5)
	var hb := nb.duplicate() as StyleBoxFlat
	hb.bg_color = Color(0.16, 0.42, 0.45, 0.98)
	var db := nb.duplicate() as StyleBoxFlat
	db.bg_color = Color(0.1, 0.3, 0.3, 0.7)
	b.add_theme_stylebox_override("normal", nb)
	b.add_theme_stylebox_override("hover", hb)
	b.add_theme_stylebox_override("pressed", hb)
	b.add_theme_stylebox_override("focus", nb)
	b.add_theme_stylebox_override("disabled", db)
	b.add_theme_color_override("font_disabled_color", TEAL)
	return b


func _label(t: String, size: int, c: Color) -> Label:
	var l := Label.new()
	l.text = t
	l.add_theme_font_size_override("font_size", size)
	l.add_theme_color_override("font_color", c)
	return l


func _input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var k := (event as InputEventKey).keycode
		if k == KEY_M or k == KEY_T:
			if _open or not AnimaTravel.is_busy():
				toggle()
				get_viewport().set_input_as_handled()
		elif _open and k == KEY_ESCAPE:
			set_open(false)
			get_viewport().set_input_as_handled()
		elif _open and k == KEY_C:
			set_planet(false)   # planet (Oct 11): C always shows you on the region map
			_center_on_player()
			get_viewport().set_input_as_handled()
		elif _open and k == KEY_P:
			set_planet(not is_planet())   # planet (Oct 11)
			get_viewport().set_input_as_handled()
		elif _open and k >= KEY_1 and k <= KEY_9:
			var i := int(k - KEY_1)
			if i < places.size():
				_travel(i)
			get_viewport().set_input_as_handled()
		elif _open and k == KEY_0 and places.size() >= 10:
			_travel(9)
			get_viewport().set_input_as_handled()


func toggle() -> void:
	set_open(not _open)


func is_open() -> bool:
	return _open


func set_open(on: bool) -> void:
	if on == _open:
		return
	if not on:
		set_planet(false)   # planet (Oct 11): the map always opens on the region again
	_open = on
	_root.visible = on
	_find_player()
	if player:
		if on:
			_was_controls = bool(player.get("controls_enabled"))
			player.set("controls_enabled", false)
			# the player never sees a mouse button let go while the map is open: clear its held buttons
			for k: StringName in [&"_lmb", &"_rmb", &"_dragging"]:
				if player.get(k) != null:
					player.set(k, false)
		else:
			player.set("controls_enabled", _was_controls or _hold_time >= 0.0)
	if on:
		Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
		_refresh_waypoints()   # menus_v1: the waypoints tab shows what is unlocked now
		if campaign_map:   # build-1-40 C4: what is revealed and found changes as you play
			_fill_place_list()
			_update_side()
		_hover = -1
		_zoom = _min_zoom()            # opens on the whole region; wheel zooms in, C centres on you
		_center = Vector2(map_px, map_px) * 0.5
		_scan_life()
		_view.queue_redraw()
	else:
		_dots.clear()
	set_process(on or _task >= 0)


func _find_player() -> void:
	if player == null or not is_instance_valid(player):
		player = get_tree().get_first_node_in_group(&"player") as Node3D


func _center_on_player() -> void:
	_find_player()
	if player:
		_center = _world_to_img(player.global_position)
		_zoom = maxf(_zoom, _min_zoom() * 3.0)
	_view.queue_redraw()


func _min_zoom() -> float:
	var sz := _view.size if _view.size.x > 10.0 else Vector2(1200, 900)
	return minf(sz.x, sz.y) / float(map_px) * 0.96


## 0 = the whole region, 1 = zoomed in, 2 = up close: what shows of the small places, names and icons.
func zoom_tier() -> int:
	var z := _zoom / _min_zoom()
	return 0 if z < 2.2 else (1 if z < 6.0 else 2)


# ----------------------------------------------------------------------------------------- coordinates
func _world_to_img(p: Vector3) -> Vector2:
	return Vector2((p.x - origin.x) / mpp, (p.z - origin.y) / mpp)


func _xz_to_img(x: float, z: float) -> Vector2:
	return Vector2((x - origin.x) / mpp, (z - origin.y) / mpp)


func _img_to_screen(u: Vector2) -> Vector2:
	return (u - _center) * _zoom + _view.size * 0.5


func _screen_to_img(s: Vector2) -> Vector2:
	return (s - _view.size * 0.5) / _zoom + _center


func _place_screen(i: int) -> Vector2:
	var p: Dictionary = places[i]
	return _img_to_screen(_xz_to_img(float(p["x"]), float(p["z"])))


# ----------------------------------------------------------------------------------------- drawing
func _draw_map() -> void:
	var sz := _view.size
	_view.draw_rect(Rect2(Vector2.ZERO, sz), Color(0.06, 0.1, 0.12))
	if map_tex:
		var tl := _img_to_screen(Vector2.ZERO)
		_view.draw_texture_rect(map_tex, Rect2(tl, Vector2(map_px, map_px) * _zoom), false)
	elif _task >= 0:
		_text("painting the map...", sz * 0.5 - Vector2(70, 0), 18, Color.WHITE)
	# up close the hub's close-up picture (8 px per metre) sits over its patch
	if near_tex and near_size > 0.0 and _zoom / mpp > 1.6:
		var a := _img_to_screen(_xz_to_img(near_origin.x, near_origin.y))
		var b := _img_to_screen(_xz_to_img(near_origin.x + near_size, near_origin.y + near_size))
		var fade := clampf((_zoom / mpp - 1.6) / 0.8, 0.0, 1.0)
		_view.draw_texture_rect(near_tex, Rect2(a, b - a), false, Color(1, 1, 1, fade))
	var tier := zoom_tier()
	_draw_labels(tier)
	_draw_routes(tier)      # build-1-40 C4: the revealed long roads (ROUTE01, ROUTE02)
	_draw_dots(tier)
	_draw_places(tier)
	_draw_waypoints(tier)   # menus_v1: unlocked places and your marks
	_draw_objectives(tier)  # build-1-40 B2: the tracked campaign stages
	_draw_player()
	_draw_scale_and_north(sz)
	_draw_legend(sz)


func _draw_labels(tier: int) -> void:
	var sz := _view.size
	for l: Dictionary in labels:
		if int(l.get("tier", 0)) > tier:
			continue
		var kind := str(l.get("kind", "area"))
		if kind == "region" and tier >= 2:
			continue
		var st: Array = LABEL_STYLE.get(kind, LABEL_STYLE["area"])
		var fs := int(float(st[0]) * float(l.get("size", 1.0)))
		var s := _img_to_screen(_xz_to_img(float(l["x"]), float(l["z"])))
		if s.x < -300 or s.y < -40 or s.x > sz.x + 300 or s.y > sz.y + 40:
			continue
		var t := str(l["text"])
		var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
		_text(t, s + Vector2(-w * 0.5, fs * 0.35), fs, st[1] as Color)


func _draw_places(tier: int) -> void:
	_make_clusters(tier)
	for c in _clusters.size():
		var members: Array = _clusters[c]
		var s := _anchors[c]
		var hot := members.has(_hover)
		if members.size() == 1:
			var i: int = members[0]
			var p: Dictionary = places[i]
			if i == selected:   # build-1-40 C4: the selected place
				_view.draw_arc(s, 17.0, 0.0, TAU, 28, GOLD, 3.0)
			_icon(str(p.get("type", "view")), s, 11.0 if hot else 9.0, hot, bool(p.get("interior", false)))
			if i < 10:
				_text(str((i + 1) % 10), s + Vector2(-16, -10), 11, Color(1, 1, 1, 0.8))
			_text(String(p.get("name", "")), s + Vector2(15, 6), 17 if hot else 15, GOLD if hot else Color.WHITE)
			if hot:
				_text("%s  ·  %s" % [String(p.get("note", "")), "click to select" if campaign_map else "click to fast travel"], s + Vector2(15, 25), 13, Color(0.8, 0.95, 1.0))
		else:
			var r2 := 15.0 if hot else 13.0
			_view.draw_circle(s, r2 + 3.0, INK)
			_view.draw_circle(s, r2, GOLD if hot else TEAL)
			_text(str(members.size()), s + Vector2(-4, 5), 13, INK)
			var first: int = members[0]
			var t := "%s + %d more" % [String((places[first] as Dictionary).get("name", "")), members.size() - 1]
			if hot:
				t = String((places[_hover] as Dictionary).get("name", ""))
			_text(t, s + Vector2(20, 6), 17 if hot else 15, GOLD if hot else Color.WHITE)
			if hot:
				_text("%d places here: click to zoom in" % members.size(), s + Vector2(20, 25), 13, Color(0.8, 0.95, 1.0))


## A place's icon: a coloured disc with an ink glyph for its type.
func _icon(type: String, s: Vector2, r: float, hot: bool, interior: bool = false) -> void:
	var col: Color = TYPE_COLOUR.get(type, TEAL)
	if hot:
		col = GOLD
	_view.draw_circle(s, r + 2.5, INK)
	_view.draw_circle(s, r, col)
	var g := r * 0.55
	match type:
		"home":
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g), s + Vector2(g, -g * 0.1), s + Vector2(g * 0.7, g * 0.8), s + Vector2(-g * 0.7, g * 0.8), s + Vector2(-g, -g * 0.1)]), INK)
			if interior:
				_view.draw_rect(Rect2(s + Vector2(-g * 0.22, g * 0.15), Vector2(g * 0.44, g * 0.65)), col)
		"pad":
			_view.draw_arc(s, g, 0.0, TAU, 20, INK, 2.0)
			_view.draw_circle(s, g * 0.35, INK)
		"plaza":
			_view.draw_rect(Rect2(s - Vector2(g, g) * 0.75, Vector2(g, g) * 1.5), INK, false, 2.0)
			_view.draw_circle(s, g * 0.25, INK)
		"landmark":
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g), s + Vector2(g * 0.75, 0), s + Vector2(0, g), s + Vector2(-g * 0.75, 0)]), INK)
		"view":
			_view.draw_arc(s + Vector2(0, g * 0.55), g * 1.05, PI * 1.18, PI * 1.82, 10, INK, 2.0)
			_view.draw_arc(s + Vector2(0, -g * 0.55), g * 1.05, PI * 0.18, PI * 0.82, 10, INK, 2.0)
			_view.draw_circle(s, g * 0.32, INK)
		"water":
			_view.draw_circle(s + Vector2(0, g * 0.25), g * 0.55, INK)
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g), s + Vector2(g * 0.5, g * 0.1), s + Vector2(-g * 0.5, g * 0.1)]), INK)
		"falls":
			for k in 3:
				var x := (float(k) - 1.0) * g * 0.6
				_view.draw_line(s + Vector2(x, -g * 0.8), s + Vector2(x, g * 0.8), INK, 2.0)
		"trail":
			_view.draw_circle(s + Vector2(-g * 0.35, g * 0.3), g * 0.3, INK)
			_view.draw_circle(s + Vector2(g * 0.35, -g * 0.3), g * 0.3, INK)
		"creature":
			_view.draw_circle(s + Vector2(0, g * 0.3), g * 0.4, INK)
			for k in 3:
				_view.draw_circle(s + Vector2((float(k) - 1.0) * g * 0.55, -g * 0.45), g * 0.2, INK)
		"grave":   # build-1-40 C4: a waygrave stone (rounded top) on a ledge
			_view.draw_circle(s + Vector2(0, -g * 0.3), g * 0.45, INK)
			_view.draw_rect(Rect2(s + Vector2(-g * 0.45, -g * 0.3), Vector2(g * 0.9, g * 0.95)), INK)
			_view.draw_line(s + Vector2(-g * 0.85, g * 0.75), s + Vector2(g * 0.85, g * 0.75), INK, 2.0)
		"town":    # build-1-40 C4: two roofs
			for k in 2:
				var o := s + Vector2((float(k) - 0.5) * g * 0.95, g * 0.15 - float(k) * g * 0.25)
				_view.draw_colored_polygon(PackedVector2Array([o + Vector2(0, -g * 0.55), o + Vector2(g * 0.45, -g * 0.1),
					o + Vector2(g * 0.45, g * 0.5), o + Vector2(-g * 0.45, g * 0.5), o + Vector2(-g * 0.45, -g * 0.1)]), INK)
		_:
			_view.draw_circle(s, g * 0.4, INK)


func _draw_player() -> void:
	_find_player()
	if player == null:
		return
	var ps := _img_to_screen(_world_to_img(player.global_position))
	var fwd := -player.global_transform.basis.z
	var cam := get_viewport().get_camera_3d()
	if cam:
		fwd = -cam.global_transform.basis.z
	var dir := Vector2(fwd.x, fwd.z).normalized()
	if dir.length() < 0.1:
		dir = Vector2(0, -1)
	var side := Vector2(-dir.y, dir.x)
	var pulse := 18.0 + 4.0 * sin(Time.get_ticks_msec() * 0.006)
	_view.draw_arc(ps, pulse, 0.0, TAU, 32, Color(GOLD.r, GOLD.g, GOLD.b, 0.6), 2.0)
	var tri := PackedVector2Array([ps + dir * 16.0, ps - dir * 9.0 + side * 9.0, ps - dir * 9.0 - side * 9.0])
	_view.draw_colored_polygon(tri, GOLD)
	_view.draw_polyline(PackedVector2Array([tri[0], tri[1], tri[2], tri[0]]), INK, 2.0)
	_text("YOU", ps + Vector2(-14, 34), 13, GOLD)


func _draw_scale_and_north(sz: Vector2) -> void:
	var metres := 100.0
	for m: float in [10.0, 20.0, 50.0, 100.0, 200.0, 500.0, 1000.0]:
		if m / mpp * _zoom > 90.0:
			metres = m
			break
	var bar := metres / mpp * _zoom
	var b0 := Vector2(sz.x - bar - 40, sz.y - 30)
	_view.draw_rect(Rect2(b0 + Vector2(-8, -26), Vector2(bar + 16, 40)), Color(0.05, 0.06, 0.1, 0.7))
	_view.draw_line(b0, b0 + Vector2(bar, 0), Color.WHITE, 3.0)
	_view.draw_line(b0 + Vector2(0, -5), b0 + Vector2(0, 5), Color.WHITE, 2.0)
	_view.draw_line(b0 + Vector2(bar, -5), b0 + Vector2(bar, 5), Color.WHITE, 2.0)
	_text("%d m" % int(metres), b0 + Vector2(0, -8), 15, Color.WHITE)
	var n0 := Vector2(sz.x - 40, 48)
	_view.draw_circle(n0 + Vector2(0, -2), 22.0, Color(0.05, 0.06, 0.1, 0.6))
	_view.draw_colored_polygon(PackedVector2Array([n0 + Vector2(0, -20), n0 + Vector2(9, 6), n0 + Vector2(0, 1), n0 + Vector2(-9, 6)]), Color(1, 1, 1, 0.95))
	_text("N", n0 + Vector2(-6, 34), 16, Color.WHITE)


## A small legend in the corner: the icon types this map uses, the live dots, the zoom hint.
func _draw_legend(sz: Vector2) -> void:
	var types: Array[String] = []
	for i in places.size():
		var t := str((places[i] as Dictionary).get("type", "view"))
		if not types.has(t) and (not campaign_map or _place_visible(i)):
			types.append(t)
	var rows := types.size() + (1 if not _dots.is_empty() else 0)
	var h := 22.0 * rows + 38.0
	var o := Vector2(14, sz.y - h - 14)
	_view.draw_rect(Rect2(o, Vector2(178, h)), Color(0.05, 0.06, 0.1, 0.72))
	_view.draw_rect(Rect2(o, Vector2(178, h)), Color(TEAL.r, TEAL.g, TEAL.b, 0.5), false, 1.0)
	_text("LEGEND", o + Vector2(10, 18), 13, GOLD)
	var y := o.y + 38.0
	for t: String in types:
		_icon(t, Vector2(o.x + 20, y - 5), 7.0, false)
		_text(str(TYPE_NAME.get(t, t)), Vector2(o.x + 36, y), 13, Color.WHITE)
		y += 22.0
	if not _dots.is_empty():
		_view.draw_circle(Vector2(o.x + 14, y - 5), 4.0, Color(0.62, 0.95, 0.45))
		_view.draw_circle(Vector2(o.x + 26, y - 5), 4.0, Color(1.0, 0.7, 0.85))
		_text("creatures, people", Vector2(o.x + 36, y), 13, Color.WHITE)


## build-1-40 C4: the long roads between regions the adventure has revealed (Waypoints.route_revealed): an ink casing
## and a dashed gold line, the road's name at its middle once zoomed in.
func _draw_routes(tier: int) -> void:
	if not campaign_map:
		return
	var wps := get_node_or_null(^"/root/Waypoints")
	if wps == null:
		return
	for rid: String in revealed_routes():
		var r: Dictionary = wps.call("route", rid)
		var pts: PackedVector3Array = r.get("points", PackedVector3Array())
		if pts.size() < 2:
			continue
		var sp := PackedVector2Array()
		for p: Vector3 in pts:
			sp.append(_img_to_screen(_world_to_img(p)))
		_view.draw_polyline(sp, ROUTE_INK, 5.0, true)
		for k in sp.size() - 1:
			_view.draw_dashed_line(sp[k], sp[k + 1], ROUTE_COLOUR, 2.5, 7.0, false)
		if tier >= 1:
			var mid := sp[sp.size() >> 1]
			_text(str(r.get("name", rid)), mid + Vector2(10, -8), 13, ROUTE_COLOUR)


## build-1-40 C4: the ids of the routes the map draws now (tests).
func revealed_routes() -> Array[String]:
	var out: Array[String] = []
	var wps := get_node_or_null(^"/root/Waypoints")
	if not campaign_map or wps == null:
		return out
	for rid: String in wps.call("route_ids"):
		if bool(wps.call("route_revealed", rid)):
			out.append(rid)
	return out


func _draw_dots(tier: int) -> void:
	for k in _dot_pos.size():
		var kind := _dot_kind[k]
		var s := _img_to_screen(_dot_pos[k])
		match kind:
			DOT_GIANT:
				_view.draw_circle(s, 8.0, INK)
				_view.draw_circle(s, 6.0, Color(1.0, 0.62, 0.3))
				if tier >= 1:
					_text("giant mossback", s + Vector2(10, -6), 13, Color(1.0, 0.8, 0.55))
			DOT_HERD:
				for j in 3:
					_view.draw_circle(s + Vector2(cos(j * 2.1) * 5.0, sin(j * 2.1) * 5.0), 3.2, Color(0.62, 0.95, 0.45))
			DOT_NPC:
				_view.draw_circle(s, 4.5, INK)
				_view.draw_circle(s, 3.3, Color(1.0, 0.7, 0.85))
			_:
				_view.draw_circle(s, 4.0, INK)
				_view.draw_circle(s, 2.8, Color(0.62, 0.95, 0.45))


func _make_clusters(tier: int) -> void:
	_clusters.clear()
	_anchors.clear()
	_shown.clear()
	_cluster_of.resize(places.size())
	_cluster_of.fill(-1)
	var sums: Array[Vector2] = []
	for i in places.size():
		var p: Dictionary = places[i]
		if int(p.get("tier", 0)) > tier and i != _hover:
			continue
		if campaign_map and not _place_visible(i):   # build-1-40 C4: not revealed yet
			continue
		_shown.append(i)
		var s := _place_screen(i)
		var found := -1
		for c in _clusters.size():
			if (sums[c] / float((_clusters[c] as Array).size())).distance_to(s) < 26.0:
				found = c
				break
		if found < 0:
			_clusters.append([i])
			sums.append(s)
			found = _clusters.size() - 1
		else:
			(_clusters[found] as Array).append(i)
			sums[found] += s
		_cluster_of[i] = found
	for c in _clusters.size():
		_anchors.append(sums[c] / float((_clusters[c] as Array).size()))


func _text(t: String, at: Vector2, size: int, c: Color) -> void:
	_view.draw_string_outline(_font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, 4, Color(0.02, 0.03, 0.06, 0.95))
	_view.draw_string(_font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, size, c)


func _process(delta: float) -> void:
	if _task >= 0 and WorkerThreadPool.is_task_completed(_task):
		_finish_load()
		set_process(_open)
	if _open:
		_dot_clock -= delta
		if _dot_clock <= 0.0:
			_dot_clock = 0.25
			_update_dots()
		_view.queue_redraw()


# ----------------------------------------------------------------------------------------- live dots
## Once per opening: find the scene's giant, beasts, herds and people (the scripts that move them).
func _scan_life() -> void:
	_dots.clear()
	_dot_kind.clear()
	var scene := _scene()
	if scene == null:
		return
	for n: Node in scene.find_children("*", "Node3D", true, false):
		var s: Script = n.get_script()
		if s == null:
			continue
		var path := s.resource_path
		var kind := -1
		if path.ends_with("wanderer.gd"):
			if String(n.name).to_lower().contains("giant"):
				kind = DOT_GIANT
			elif str(n.get("kind")) == "npc":
				kind = DOT_NPC
			else:
				kind = DOT_CREATURE
		elif path.ends_with("herd_manager.gd") or path.ends_with("nile_herd.gd"):
			kind = DOT_HERD
		elif n.is_in_group(&"nile_townsfolk"):
			kind = DOT_NPC
		if kind >= 0:
			_dots.append(n as Node3D)
			_dot_kind.append(kind)
	_update_dots()


func _update_dots() -> void:
	_dot_pos.resize(_dots.size())
	for k in _dots.size():
		var n := _dots[k]
		_dot_pos[k] = _world_to_img(n.global_position) if is_instance_valid(n) and n.is_inside_tree() else Vector2(-1e6, -1e6)


func live_dot_count() -> int:
	return _dots.size()


# ----------------------------------------------------------------------------------------- mouse
func _on_view_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_WHEEL_UP or mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			if mb.pressed:
				if mb.button_index == MOUSE_BUTTON_WHEEL_DOWN and _zoom <= _min_zoom() * 1.001:
					set_planet(true)   # planet (Oct 11): already the whole region, one more notch out shows the planet
					return
				var before := _screen_to_img(mb.position)
				var f := 1.25 if mb.button_index == MOUSE_BUTTON_WHEEL_UP else 0.8
				_zoom = clampf(_zoom * f, _min_zoom(), 12.0)
				_center += before - _screen_to_img(mb.position)
				_view.queue_redraw()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_drag = true
				_moved = false
				_press = mb.position
			else:
				_drag = false
				if not _moved:
					var i := _place_at(mb.position)
					if i >= 0 and _cluster_of[i] >= 0 and (_clusters[_cluster_of[i]] as Array).size() > 1:
						_center = _screen_to_img(_anchors[_cluster_of[i]])
						_zoom = clampf(_zoom * 5.0, _min_zoom(), 12.0)
						_view.queue_redraw()
					elif i >= 0:
						_travel(i)
	elif event is InputEventMouseMotion:
		var mm := event as InputEventMouseMotion
		if _drag:
			if mm.position.distance_to(_press) > 4.0:
				_moved = true
			_center -= mm.relative / _zoom
			_view.queue_redraw()
		else:
			var h := _place_at(mm.position)
			if h != _hover:
				_hover = h
				_view.queue_redraw()


func _place_at(s: Vector2) -> int:
	var best := -1
	var bd := 18.0
	for i: int in _shown:
		var d := _place_screen(i).distance_to(s)
		if d < bd:
			bd = d
			best = i
	if best < 0:
		for c in _anchors.size():
			if (_clusters[c] as Array).size() > 1 and _anchors[c].distance_to(s) < 20.0:
				return int((_clusters[c] as Array)[0])
	return best


# ----------------------------------------------------------------------------------------- planet (Oct 11)
## The planet view (scripts/map/planet_view.gd) in place of the region picture: the region shrinks into its pin
## and the whole planet opens around it; its pins travel like the TRAVEL buttons. Off: the whole region again.
func set_planet(on: bool) -> void:
	if on == is_planet() or (on and not _open):
		return
	if on:
		if _planet == null:
			_planet = (load("res://scripts/map/planet_view.gd") as GDScript).new() as Control
			_planet.name = "PlanetView"
			_planet.anchor_right = 1.0
			_planet.anchor_bottom = 1.0
			_planet.offset_left = _view.offset_left
			_planet.offset_top = _view.offset_top
			_planet.offset_right = _view.offset_right
			_planet.offset_bottom = _view.offset_bottom
			_root.add_child(_planet)
			_root.move_child(_planet, _view.get_index() + 1)
			_planet.call("setup", self)
			_planet.connect(&"back_requested", set_planet.bind(false))
		_hover = -1
		_drag = false
		_view.visible = false
		_planet.visible = true
		_planet.call("open_from_region")
	else:
		_planet.call("close_now")
		_planet.visible = false
		_view.visible = true
		_zoom = _min_zoom()   # back on the whole region, the way the planet view flew into it
		_center = Vector2(map_px, map_px) * 0.5
		_view.queue_redraw()
	_planet_btn.text = "◀  BACK TO THE REGION MAP" if on else "◎  PLANET VIEW  (zoom out)"


func is_planet() -> bool:
	return _planet != null and _planet.visible


## The planet view (null until it first opens).
func planet_view() -> Control:
	return _planet


# ----------------------------------------------------------------------------------------- travel
## Travel to another region (or home to the hub) through the same portal as the holotable (AnimaTravel.go).
func travel_to_region(id: String) -> bool:
	if id == region_id or AnimaTravel.is_busy():
		return false
	if _campaign_active():   # build-1-40 A2: no region travel during the adventure
		_campaign_flash()
		return false
	set_open(false)
	var ok := AnimaTravel.go(get_tree(), id)
	if hud and is_instance_valid(hud) and hud.has_method("flash"):
		var nm := str(AnimaTravelPoints.get_region(id).get("name", id))
		hud.call("flash", ("Travelling to %s" if ok else "Can't travel to %s right now") % nm, 3.0)
	return ok


func _travel(i: int) -> void:
	if i < 0 or i >= places.size():
		return
	if campaign_map:   # build-1-40 C4: a click selects; FAST TRAVEL (discovered places only) goes
		select_place(i)
		return
	if _campaign_active():   # build-1-40 A2: no map teleport during the adventure (it skipped the opening)
		_campaign_flash()
		return
	_find_player()
	if player == null:
		return
	var p: Dictionary = places[i]
	var x := float(p["x"])
	var z := float(p["z"])
	var y := float(p.get("y", p.get("ground_y", 0.0)))
	if not bool(p.get("interior", false)):
		var h := _terrain_height(x, z)
		if not is_nan(h):
			y = h
	var target := Vector3(x, y + 0.1, z)
	var look: Array = p.get("look", [])
	set_open(false)
	var tw := create_tween()
	tw.tween_property(_flash, "color:a", 0.9, 0.14)
	tw.tween_callback(_arrive.bind(target, look))
	tw.tween_property(_flash, "color:a", 0.0, 0.5)
	if hud and is_instance_valid(hud) and hud.has_method("flash"):
		hud.call("flash", "Fast travel: %s" % String(p.get("name", "")), 3.0)


func _arrive(target: Vector3, look: Array) -> void:
	_find_player()
	if player == null:
		return
	player.global_position = target
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	if look.size() >= 3:
		var d := Vector3(float(look[0]), target.y, float(look[2])) - target
		if Vector2(d.x, d.z).length() > 0.1:
			player.rotation.y = atan2(-d.x, -d.z)
	if player.get("_cam_yaw") != null:
		player.set("_cam_yaw", 0.0)
	var head := player.get_node_or_null(^"head") as Node3D
	if head:
		head.rotation.y = 0.0
	_hold_target = target
	_hold_time = 0.0
	player.set("controls_enabled", false)
	set_physics_process(true)


func _physics_process(delta: float) -> void:
	if _hold_time < 0.0 or player == null or not is_instance_valid(player):
		set_physics_process(false)
		return
	_hold_time += delta
	player.global_position = _hold_target
	if player is CharacterBody3D:
		(player as CharacterBody3D).velocity = Vector3.ZERO
	var ground := false
	if _hold_time > 0.2:
		var space := (player as Node3D).get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(_hold_target + Vector3(0, 1.5, 0), _hold_target + Vector3(0, -3.0, 0), 1)
		ground = not space.intersect_ray(q).is_empty()
	if ground or _hold_time > 4.0:
		_hold_time = -1.0
		player.set("controls_enabled", true)
		set_physics_process(false)


func _terrain_height(x: float, z: float) -> float:
	if terrain == null or not is_instance_valid(terrain):
		_find_terrain()
	if terrain == null:
		return NAN
	var data: Object = terrain.get("data")
	if data == null or not data.has_method("get_height"):
		return NAN
	var h: Variant = data.call("get_height", Vector3(x, 0.0, z))
	if h == null:
		return NAN
	var hf := float(h)
	if is_nan(hf) or hf < -1000.0 or hf > 3000.0:
		return NAN
	return hf


# ----------------------------------------------------------------------------------------- waypoints (menus_v1, Oct 11)
func _show_waypoints_tab(on: bool) -> void:
	_wp_tab_on = on
	_tab_places.set_pressed_no_signal(not on)
	_tab_wp.set_pressed_no_signal(on)
	_places_scroll.visible = not on
	_wp_scroll.visible = on
	if on:
		_refresh_waypoints()


func _refresh_waypoints() -> void:
	if _wp_list == null:
		return
	for c: Node in _wp_list.get_children():
		_wp_list.remove_child(c)
		c.queue_free()
	var wps := get_node_or_null(^"/root/Waypoints")
	if wps == null:
		_wp_list.add_child(_label("Saved locations are off (no Waypoints autoload).", 13, Color(0.8, 0.85, 0.95)))
		return
	var here: Array = wps.call("in_region", region_id, false)
	if campaign_map:   # build-1-40 C4: places not revealed yet stay off the list too
		here = here.filter(func(w: Dictionary) -> bool: return not bool(w.get("campaign", false)) or bool(wps.call("place_revealed", w)))
	var found := 0
	for w: Dictionary in here:
		if bool(wps.call("is_unlocked", str(w["id"]))):
			found += 1
	_wp_list.add_child(_label("%d of %d found here  ·  %s marks this spot" % [found, here.size(),
		_key_text("mark_location")], 13, Color(0.8, 0.85, 0.95)))
	for w: Dictionary in here:
		_wp_list.add_child(_waypoint_row(wps, w, bool(wps.call("is_unlocked", str(w["id"])))))
	var others := 0
	for r: String in AnimaTravelPoints.region_ids():
		if r == region_id:
			continue
		for w: Dictionary in wps.call("in_region", r, true):
			if others == 0:
				_wp_list.add_child(_label("IN OTHER REGIONS", 15, GOLD))
			others += 1
			_wp_list.add_child(_waypoint_row(wps, w, true))


func _waypoint_row(wps: Node, w: Dictionary, unlocked: bool) -> Control:
	var id := str(w["id"])
	var is_mark := str(w.get("kind", "")) == "mark"
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 3)
	var other_region := str(w["region_id"]) != region_id
	var label := ("✦  " if is_mark else "◆  ") + str(w["name"])
	if other_region:
		label += "  (%s)" % str(wps.call("region_name", str(w["region_id"])))
	var b := _button(label if unlocked else "?  not found yet", "Travel there" if unlocked else "Walk within 8 m of it to unlock it")
	b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	b.disabled = not unlocked
	if not unlocked:
		b.add_theme_color_override("font_disabled_color", Color(0.6, 0.65, 0.75))
	b.pressed.connect(func() -> void:
		set_open(false)
		wps.call("travel_to", id))
	row.add_child(b)
	if is_mark:
		var ren := _button("✎", "Rename this mark")
		ren.pressed.connect(_rename_mark.bind(row, w))
		row.add_child(ren)
		var del := _button("✕", "Delete this mark")
		del.pressed.connect(func() -> void:
			wps.call("delete_mark", id)
			_refresh_waypoints())
		row.add_child(del)
	return row


func _rename_mark(row: HBoxContainer, w: Dictionary) -> void:
	for c: Node in row.get_children():
		c.queue_free()
	var le := LineEdit.new()
	le.text = str(w["name"])
	le.max_length = 48
	le.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	le.select_all_on_focus = true
	row.add_child(le)
	le.text_submitted.connect(func(t: String) -> void:
		var wps := get_node_or_null(^"/root/Waypoints")
		if wps:
			wps.call("rename_mark", str(w["id"]), t)
		_refresh_waypoints())
	le.grab_focus.call_deferred()


func _key_text(action: String) -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", action)) if kb else action


## A gold ring on every unlocked place of this map and a violet pin for each of your marks here.
func _draw_waypoints(tier: int) -> void:
	var wps := get_node_or_null(^"/root/Waypoints")
	if wps == null:
		return
	for w: Dictionary in wps.call("in_region", region_id, true):
		var s := _img_to_screen(_xz_to_img(float(w["x"]), float(w["z"])))
		if str(w.get("kind", "")) == "mark":
			var g := 7.0
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g * 1.6), s + Vector2(g, -g * 0.4), s + Vector2(0, g * 0.8), s + Vector2(-g, -g * 0.4)]), INK)
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g * 1.3), s + Vector2(g * 0.7, -g * 0.4), s + Vector2(0, g * 0.5), s + Vector2(-g * 0.7, -g * 0.4)]), VIOLET)
			if tier >= 1:
				_text(str(w["name"]), s + Vector2(12, -4), 13, Color(0.85, 0.7, 1.0))
		else:
			_view.draw_arc(s, 14.0, 0.0, TAU, 24, Color(GOLD.r, GOLD.g, GOLD.b, 0.85), 2.0)


## Number of rows in the waypoints tab (tests).
func waypoint_rows() -> int:
	return _wp_list.get_child_count() if _wp_list else 0


## build-1-40 A2: true while an adventure profile is entered (Campaign autoload).
func _campaign_active() -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("is_active"))


func _campaign_flash() -> void:
	if hud and is_instance_valid(hud) and hud.has_method("flash"):
		hud.call("flash", "Fast travel is closed during the adventure: walk there", 3.0)


## build-1-40 B2: objective pins of the tracked campaign stages (hub only: canon positions are hub coordinates).
## A gold diamond with an ink "!" for an objective, a gold ring for a hand-in; the quest's name beside it once zoomed
## in (tier 1+; the whole-region view shows the shapes only, to stay readable).
func objective_pins() -> Array[Dictionary]:
	if region_id != "hub" or not _campaign_active() or not is_inside_tree():
		return []
	return Interaction.objective_pins(get_tree())


func _draw_objectives(tier: int) -> void:
	for pin: Dictionary in objective_pins():
		var s := _img_to_screen(_xz_to_img(float(pin["x"]), float(pin["z"])))
		var g := 9.0
		if str(pin["kind"]) == "turn_in":
			_view.draw_circle(s, g + 2.0, INK)
			_view.draw_arc(s, g - 1.0, 0.0, TAU, 24, GOLD, 3.0)
			_view.draw_circle(s, 2.5, GOLD)
		else:
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g - 2), s + Vector2(g + 2, 0), s + Vector2(0, g + 2), s + Vector2(-g - 2, 0)]), INK)
			_view.draw_colored_polygon(PackedVector2Array([s + Vector2(0, -g), s + Vector2(g, 0), s + Vector2(0, g), s + Vector2(-g, 0)]), GOLD)
			_view.draw_line(s + Vector2(0, -5), s + Vector2(0, 1.5), INK, 2.0)
			_view.draw_circle(s + Vector2(0, 4.2), 1.3, INK)
		if tier >= 1:
			_text(str(pin["title"]), s + Vector2(14, -2), 13, GOLD)
