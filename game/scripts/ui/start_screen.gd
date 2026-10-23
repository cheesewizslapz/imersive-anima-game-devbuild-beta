extends Control
## The start screen (start, Oct 12, 2026): the game's front door, look B (parchment cards and gold frames, deep red for
## the thing you are on). Echo and the title sit over a soft backdrop with drifting petals (Settings > "Petals on the
## Character screen" switches them off). Keyboard, mouse and gamepad all work.
##   Continue     the last played character and their newest save, one click (hidden on a fresh install)
##   Characters   the roster as tall cards: pick one (again to play), or New (name + body) to make one
##   Load         every save (quicksave, autosaves, slots) as a card; pick one to load it
##   Settings     the settings screen over this one;   Quit  asks first. Esc goes back a page and never quits.
## Playing goes through Loader.start_game (the loading screen, then the hub or the save's region). Saves are read only
## through SaveManager and the roster only through CharacterRoster; this file shows them and calls them.
## Skipped at once (straight to the hub, as before) with --skip-start, the project setting
## anima/start/skip_start_screen, or Settings > "Skip the start screen". Tests set meta "no_skip" first.

const Style := preload("res://scripts/character/character_screen_style.gd")
const Kit := preload("res://scripts/ui/ui_kit.gd")
const VersionLabel := preload("res://scripts/ui/version_label.gd")
const MenuStackScript := preload("res://scripts/ui/menu_stack.gd")
const BodySource := preload("res://scripts/ui/start_body_source.gd")
const CHOOSER := "res://scripts/character/body_chooser.gd"
const HUB_SCENE := "res://scenes/hub/hub_main.tscn"
const GAME_NAME := "IMMERSIVE ANIMA"
const CARD_SIZE := Vector2(176, 392)
const CARD_PIC := Vector2(140, 270)
const RAISE := 18.0
const ROW_W := 1000.0
const HINT := "arrows, Enter or the mouse   ·   gamepad: stick, A to pick, B to go back"
const VOID_LOOK := true   ## Oct 14 (Tyler: every screen in the void glass look, like the HUD). false = the old parchment and gold look
const StartVoid := preload("res://scripts/ui/start_void_look.gd")
const EchoActor := preload("res://scripts/ui/echo_actor.gd")
const EchoFollower := preload("res://scripts/companion/echo_follower.gd")
const ADVENTURE_SPAWN := "opening_home"   ## build-1-40 A2: where a new adventure starts (AnimaTravelPoints hub spawn)
const ADVENTURE_CARDS := 2

var page: String = "main"            ## main, characters, load, new
var selected: String = ""            ## the roster uid chosen on the Characters page
var stack: Node                      ## the menu stack that holds the Settings screen
var body_source: Node
var chooser: Node
var new_body: String = ""
## Tests set this to catch what would start the game: Callable(opts: Dictionary). Empty = Loader.start_game.
var launch: Callable = Callable()
var last_launch: Dictionary = {}
var continue_button: Button
var char_buttons: Dictionary = {}    ## uid -> Button (Characters)
var new_card_button: Button
var slot_buttons: Dictionary = {}    ## slot id -> Button (Load)
var main_buttons: Dictionary = {}    ## "characters" / "load" / "settings" / "quit" (+ "new" on a fresh install)
## build-1-40 A2: adventure profiles (Campaign): profile name -> its "Continue adventure" card (main page)
var adventure_buttons: Dictionary = {}
var begin_button: Button             ## Characters: "Begin the adventure" with the picked character's look
## "adventure" when the New page was opened from "Start a new character": Create then begins the adventure in a new
## profile (the main roster is not touched); "" = the Characters page's legacy create
var new_mode: String = ""
var play_button: Button
var name_edit: LineEdit
var name_error: Label
var quit_box: Control

var _content: Control
var _t: float = 0.0
var _shafts: Array[TextureRect] = []
var _petals: Node2D
var _starting: bool = false
var echo: Node3D                     ## Echo beside the menu (void look only)
var _echo_t: float = 0.0
var _title_build: Label
var _echo_view: SubViewportContainer


func _ready() -> void:
	if not has_meta(&"no_skip") and Loader.skip_start_requested():
		get_tree().change_scene_to_file.call_deferred(HUB_SCENE)
		return
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = Style.theme()
	if VOID_LOOK:
		theme = StartVoid.void_theme(theme, _hud_theme())
	set_anchors_preset(Control.PRESET_FULL_RECT)
	_build_backdrop()
	_build_top()
	if VOID_LOOK:
		_build_echo()
	_content = Control.new()
	_content.name = "Content"
	_content.set_anchors_preset(Control.PRESET_FULL_RECT)
	_content.offset_top = 288
	_content.offset_bottom = -70
	_content.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_content)
	var hint := Label.new()
	hint.name = "Hint"
	hint.text = HINT
	hint.theme_type_variation = "CharHint"
	hint.set_anchors_preset(Control.PRESET_BOTTOM_LEFT)
	hint.offset_left = 24
	hint.offset_top = -44
	hint.offset_bottom = -12
	hint.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(hint)
	var ver := Label.new()
	ver.set_script(VersionLabel)
	add_child(ver)
	stack = MenuStackScript.new()
	stack.name = "MenuStack"
	add_child(stack)
	stack.connect("closed", _refocus)
	body_source = BodySource.new()
	body_source.name = "BodySource"
	add_child(body_source)
	CharacterRoster.roster_changed.connect(_on_roster_changed)
	var camp := _campaign()
	if camp and bool(camp.call("is_active")):
		camp.call("leave_profile")   # build-1-40 A2: back at the title: the main roster and saves, until an adventure is picked
	show_page("main")


func _process(delta: float) -> void:
	_t += delta
	_tick_title_intro()
	if echo:
		_echo_t -= delta
		if _echo_t <= 0.0:
			_echo_t = randf_range(4.0, 7.0)
			echo.call("mood", ["Happy", "Curious", "Excited", ""][randi() % 4])
	for i: int in _shafts.size():
		_shafts[i].modulate.a = 0.55 + 0.45 * sin(_t * (0.25 + 0.07 * i) + float(i) * 2.0)


# --- the frame: backdrop and title ------------------------------------------------------------------------------

func _build_backdrop() -> void:
	if VOID_LOOK:
		StartVoid.backdrop(self)
		var vreg := get_node_or_null(^"/root/SettingsRegistry")
		if vreg == null or not bool(vreg.call("has_setting", "stage_petals")) or bool(vreg.call("get_value", "stage_petals")):
			_petals = Style.petals(Vector2(1920, 1080))
			_petals.modulate = Color(0.72, 0.78, 1.0, 0.85)   # the same drifting layer, cooled to the void's violet-blue
			add_child(_petals)
		return
	var g := Gradient.new()
	g.colors = PackedColorArray([Color(0.04, 0.12, 0.13), Color(0.09, 0.27, 0.26), Color(0.42, 0.34, 0.2)])
	g.offsets = PackedFloat32Array([0.0, 0.55, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = g
	gt.fill_from = Vector2(0.5, 0.0)
	gt.fill_to = Vector2(0.5, 1.0)
	gt.width = 8
	gt.height = 256
	var base := TextureRect.new()
	base.name = "Backdrop"
	base.texture = gt
	base.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	base.stretch_mode = TextureRect.STRETCH_SCALE
	base.set_anchors_preset(Control.PRESET_FULL_RECT)
	base.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(base)
	_build_light()
	var shade := TextureRect.new()
	shade.name = "Shade"
	var sg := Gradient.new()
	sg.colors = PackedColorArray([Color(0.02, 0.04, 0.05, 0.0), Color(0.02, 0.04, 0.05, 0.0), Color(0.02, 0.04, 0.05, 0.62)])
	sg.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var st := GradientTexture2D.new()
	st.gradient = sg
	st.fill = GradientTexture2D.FILL_RADIAL
	st.fill_from = Vector2(0.5, 0.45)
	st.fill_to = Vector2(1.0, 1.0)
	st.width = 256
	st.height = 256
	shade.texture = st
	shade.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	shade.stretch_mode = TextureRect.STRETCH_SCALE
	shade.set_anchors_preset(Control.PRESET_FULL_RECT)
	shade.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(shade)
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg == null or not bool(reg.call("has_setting", "stage_petals")) or bool(reg.call("get_value", "stage_petals")):
		_petals = Style.petals(Vector2(1920, 1080))
		add_child(_petals)


## A warm glow behind the emblem and a few soft shafts of light slanting down through the jungle dark.
func _build_light() -> void:
	var glow := TextureRect.new()
	glow.name = "Glow"
	var gg := Gradient.new()
	gg.colors = PackedColorArray([Color(1.0, 0.82, 0.45, 0.42), Color(1.0, 0.7, 0.3, 0.12), Color(1.0, 0.6, 0.2, 0.0)])
	gg.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
	var gt := GradientTexture2D.new()
	gt.gradient = gg
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 256
	gt.height = 256
	glow.texture = gt
	glow.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	glow.stretch_mode = TextureRect.STRETCH_SCALE
	glow.set_anchors_preset(Control.PRESET_CENTER_TOP)
	glow.offset_left = -640
	glow.offset_right = 640
	glow.offset_top = -330
	glow.offset_bottom = 550
	glow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(glow)
	var sg := Gradient.new()
	sg.colors = PackedColorArray([Color(1.0, 0.9, 0.6, 0.0), Color(1.0, 0.9, 0.6, 0.16), Color(1.0, 0.9, 0.6, 0.0)])
	sg.offsets = PackedFloat32Array([0.0, 0.5, 1.0])
	var st := GradientTexture2D.new()
	st.gradient = sg
	st.fill_from = Vector2(0.0, 0.0)
	st.fill_to = Vector2(1.0, 0.0)
	st.width = 128
	st.height = 4
	for e: Array in [[0.32, 210.0], [0.52, 120.0], [0.7, 260.0], [0.86, 150.0]]:
		var shaft := TextureRect.new()
		shaft.name = "Shaft"
		shaft.texture = st
		shaft.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		shaft.stretch_mode = TextureRect.STRETCH_SCALE
		shaft.size = Vector2(float(e[1]), 1900.0)
		shaft.position = Vector2(1920.0 * float(e[0]) - 300.0, -420.0)
		shaft.pivot_offset = Vector2(shaft.size.x * 0.5, 0.0)
		shaft.rotation = 0.38
		shaft.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(shaft)
		_shafts.append(shaft)


func _build_top() -> void:
	var title := Label.new()
	title.name = "Title"
	title.text = GAME_NAME
	title.theme_type_variation = "CharCardTitle"
	title.add_theme_font_size_override("font_size", 72)
	title.add_theme_color_override("font_color", Color(0.86, 0.9, 1.0) if VOID_LOOK else Color(1.0, 0.9, 0.6))
	title.add_theme_color_override("font_outline_color", Color(0.18, 0.1, 0.42) if VOID_LOOK else Color(0.3, 0.07, 0.06))
	title.add_theme_constant_override("outline_size", 14)
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.set_anchors_preset(Control.PRESET_CENTER_TOP)
	title.offset_left = -700
	title.offset_right = 700
	title.offset_top = 154
	title.offset_bottom = 242
	title.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if VOID_LOOK:
		title.set_script(preload("res://scripts/ui/title_build.gd"))
		_title_build = title
	add_child(title)


func _tick_title_intro() -> void:
	if _title_build == null or _echo_view == null or bool(_title_build.get("reduced_motion")):
		return
	var elapsed := float(_title_build.get("elapsed"))
	var build_seconds := 2.4
	var return_seconds := 0.8
	if elapsed >= build_seconds + return_seconds:
		_echo_view.position = Vector2(90, 380)
		_echo_view.scale = Vector2.ONE
		return
	var bounds: Vector2 = _title_build.call("text_bounds")
	var progress := clampf(elapsed / build_seconds, 0.0, 1.0)
	var scan_pos := _title_build.position + Vector2(lerpf(bounds.x, bounds.y, progress) - 63.0, -105.0)
	var home := smoothstep(build_seconds, build_seconds + return_seconds, elapsed)
	_echo_view.position = scan_pos.lerp(Vector2(90, 380), home)
	_echo_view.scale = Vector2.ONE * lerpf(0.3, 1.0, home)
	if echo:
		echo.call("look_at_point", Vector3(0.2, -0.25 * (1.0 - home), 1.8))


# --- data the pages show -----------------------------------------------------------------------------------------

func roster() -> Node:
	return CharacterRoster


## A roster character's portrait: the card maker's picture, else the body's thumbnail or card picture.
func portrait_of(c: Dictionary) -> Texture2D:
	var p := str(c.get("portrait", ""))
	if p != "" and FileAccess.file_exists(p):
		var img := Image.load_from_file(p)
		if img and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return _with_aura(body_portrait(str(c.get("body", ""))), str(c.get("body", "")))


func body_portrait(body: String) -> Texture2D:
	var rec: Dictionary = CharacterRoster.body_record(body)
	body = str(rec.get("id", body))   # merge v3.4: an old body id shows its card body
	for p: String in ["res://assets/characters/portraits/%s.png" % body, "res://assets/characters/cards/%s_thumb.png" % body, str(rec.get("card", ""))]:
		if p != "" and ResourceLoader.exists(p):
			return load(p) as Texture2D
		# Oct 14: a portrait the editor has not imported yet (no .import file) is read straight from the file
		if p != "" and FileAccess.file_exists(p) and not FileAccess.file_exists(p + ".import"):
			var img := Image.load_from_file(ProjectSettings.globalize_path(p))
			if img and not img.is_empty():
				return ImageTexture.create_from_image(img)
	return null


func region_name(id: String) -> String:
	return str(AnimaTravelPoints.get_region(id).get("name", id.capitalize()))


## "Anima Hub  ·  Garage" for a roster character's last known place.
func where_text(c: Dictionary) -> String:
	var w: Dictionary = c.get("where", {})
	var r := region_name(str(w.get("region", c.get("home", "hub"))))
	return r + ("  ·  " + str(w["place"]) if str(w.get("place", "")) != "" else "")


## The Continue card's data, {} when there is nothing to continue (a fresh install).
## {"slot", "uid", "name", "place", "playtime", "saved", "slot_title", "portrait"}; slot is "" when the character was
## never saved (then Play starts them at the hub).
func continue_target() -> Dictionary:
	var id := str(SaveManager.latest_slot())
	if id != "":
		var m: Dictionary = SaveManager.slot_info(id)
		var uid := str(m.get("roster_uid", ""))
		var c: Dictionary = CharacterRoster.get_character(uid)
		var tex: Texture2D = portrait_of(c) if not c.is_empty() else body_portrait(str(m.get("character", "")))
		var nm := str(c["name"]) if not c.is_empty() else str(m.get("character_name", "")).strip_edges()
		return {"slot": id, "uid": uid if not c.is_empty() else "", "name": nm if nm != "" else "Adventurer",
			"place": "%s  ·  %s" % [m.get("location", "?"), m.get("region_name", "")], "playtime": float(m.get("playtime_s", 0.0)),
			"saved": str(m.get("saved_at", "")).substr(0, 16).replace("T", " "), "slot_title": SaveManager.slot_title(id), "portrait": tex}
	var best: Dictionary = {}
	for c: Dictionary in CharacterRoster.characters:
		if best.is_empty() or float(c.get("last_played_unix", 0.0)) > float(best.get("last_played_unix", 0.0)):
			best = c
	if best.is_empty():
		return {}
	return {"slot": "", "uid": str(best["uid"]), "name": str(best["name"]), "place": where_text(best), "playtime": float(best.get("playtime_s", 0.0)),
		"saved": "", "slot_title": "", "portrait": portrait_of(best)}


## Every slot that holds a save (or a damaged one), newest first: [{"id", "info"}].
func save_list() -> Array:
	var out: Array = []
	for id: String in SaveManager.all_ids():
		var info: Dictionary = SaveManager.slot_info(id)
		if not info.is_empty():
			out.append({"id": id, "info": info})
	out.sort_custom(func(a: Dictionary, b: Dictionary) -> bool:
		return float((a["info"] as Dictionary).get("saved_unix", 0.0)) > float((b["info"] as Dictionary).get("saved_unix", 0.0)))
	return out


# --- pages --------------------------------------------------------------------------------------------------------

func show_page(p: String) -> void:
	page = p
	for c: Node in _content.get_children():
		_content.remove_child(c)
		c.queue_free()
	continue_button = null
	play_button = null
	new_card_button = null
	name_edit = null
	char_buttons.clear()
	slot_buttons.clear()
	main_buttons.clear()
	adventure_buttons.clear()
	begin_button = null
	if p != "new":
		new_mode = ""
	match p:
		"characters":
			_build_characters()
		"load":
			_build_load()
		"new":
			_build_new()
		_:
			page = "main"
			_build_main()
	_focus_first.call_deferred()


func _centred(inner: Control) -> void:
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	cc.add_child(inner)
	_content.add_child(cc)


func _build_main() -> void:
	var col := VBoxContainer.new()
	col.add_theme_constant_override("separation", 26)
	col.alignment = BoxContainer.ALIGNMENT_CENTER
	# build-1-40 A2: the newest adventure profiles first (each its own roster and saves)
	var camp := _campaign()
	if camp:
		var shown := 0
		for info: Dictionary in camp.call("profiles"):
			if shown >= ADVENTURE_CARDS:
				break
			var ab := _adventure_card(info)
			adventure_buttons[str(info["name"])] = ab
			col.add_child(ab)
			shown += 1
	var target := continue_target()
	if not target.is_empty():
		continue_button = _continue_card(target)
		col.add_child(continue_button)
	else:
		var b := _pill("Start a new character", 520.0, true)
		b.pressed.connect(_new_adventure_page)
		main_buttons["new"] = b
		col.add_child(b)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	col.add_child(row)
	for e: Array in [["characters", "Characters"], ["load", "Load"], ["settings", "Settings"], ["quit", "Quit"]]:
		var b := _pill(str(e[1]), 220.0)
		b.pressed.connect(_main_pressed.bind(str(e[0])))
		main_buttons[str(e[0])] = b
		row.add_child(b)
	_centred(col)


func _main_pressed(what: String) -> void:
	match what:
		"characters":
			show_page("characters")
		"load":
			show_page("load")
		"settings":
			open_settings()
		"quit":
			ask_quit()


func _pill(text: String, w: float, play: bool = false) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = Vector2(w, 74 if play else 62)
	b.theme_type_variation = "CharPlay" if play else "CharTab"
	b.add_theme_font_size_override("font_size", 32 if play else 26)
	return b


## A wide parchment card as one button; the children are only drawn on it.
func _card_button(min_size: Vector2) -> Button:
	var b := Button.new()
	b.focus_mode = Control.FOCUS_ALL
	b.custom_minimum_size = min_size
	b.clip_contents = true
	var normal := StyleBoxFlat.new()
	normal.bg_color = Color(1.0, 0.96, 0.86)
	normal.border_color = Style.GOLD_B
	normal.set_border_width_all(4)
	normal.set_corner_radius_all(14)
	var hot := normal.duplicate() as StyleBoxFlat
	hot.bg_color = Color(1.0, 0.92, 0.74)
	hot.border_color = Style.RED
	hot.set_border_width_all(5)
	var off := normal.duplicate() as StyleBoxFlat
	off.bg_color = Color(0.86, 0.8, 0.68)
	if VOID_LOOK:
		var vb: Array[StyleBox] = StartVoid.card_boxes(_hud_theme())
		if vb.size() == 3:
			b.add_theme_stylebox_override("normal", vb[0])
			b.add_theme_stylebox_override("hover", vb[1])
			b.add_theme_stylebox_override("pressed", vb[1])
			b.add_theme_stylebox_override("focus", vb[1])
			b.add_theme_stylebox_override("disabled", vb[2])
			return b
	b.add_theme_stylebox_override("normal", normal)
	b.add_theme_stylebox_override("hover", hot)
	b.add_theme_stylebox_override("pressed", hot)
	b.add_theme_stylebox_override("focus", hot)
	b.add_theme_stylebox_override("disabled", off)
	return b


func _fill_card(b: Button, pic: Texture2D, pic_size: Vector2, lines: Array) -> void:
	var h := HBoxContainer.new()
	h.set_anchors_preset(Control.PRESET_FULL_RECT)
	h.offset_left = 16
	h.offset_top = 14
	h.offset_right = -16
	h.offset_bottom = -14
	h.add_theme_constant_override("separation", 20)
	h.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(h)
	var pic_rect := TextureRect.new()
	pic_rect.name = "Picture"
	pic_rect.custom_minimum_size = pic_size
	pic_rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic_rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic_rect.texture = pic
	pic_rect.material = _aura_material(pic)
	pic_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(pic_rect)
	var v := VBoxContainer.new()
	v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	v.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_theme_constant_override("separation", 2)
	v.mouse_filter = Control.MOUSE_FILTER_IGNORE
	h.add_child(v)
	for e: Array in lines:
		var l := Label.new()
		l.text = str(e[0])
		l.theme_type_variation = str(e[1])
		if e.size() > 2:
			l.add_theme_font_size_override("font_size", int(e[2]))
		l.clip_text = true
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		v.add_child(l)


func _continue_card(t: Dictionary) -> Button:
	var b := _card_button(Vector2(860, 200))
	b.name = "Continue"
	var played := "played %s" % Kit.playtime_text(float(t["playtime"])) if float(t["playtime"]) > 0.0 else "just started"
	var saved := ""
	if str(t["slot"]) != "":
		saved = "%s  ·  %s  ·  %s" % [played, t["slot_title"], t["saved"]]
	else:
		saved = "%s  ·  starts at the hub" % played
	var pt := t["portrait"] as Texture2D
	if pt and pt.has_meta(&"aura"):   # Oct 14: a full-body render with an aura shows head to belt on this small card
		var at := AtlasTexture.new()
		at.atlas = pt
		at.region = Rect2(0, 0, pt.get_width(), pt.get_height() * 0.6)
		at.set_meta(&"aura", pt.get_meta(&"aura"))
		pt = at
	_fill_card(b, pt, Vector2(130, 172), [["CONTINUE", "CharHeading", 22], [str(t["name"]), "CharTitle", 42],
		[str(t["place"]), "CharValue", 24], [saved, "CharDim", 20]])
	b.pressed.connect(continue_game)
	return b


## build-1-40 A2: one adventure profile's card ("Continue adventure": its character, class level and beat).
func _adventure_card(info: Dictionary) -> Button:
	var b := _card_button(Vector2(860, 150))
	var pname := str(info.get("name", ""))
	b.name = "Adventure_" + pname
	var camp := _campaign()
	var pic_path := ""
	if camp:
		pic_path = str(camp.call("profile_dir", pname)).path_join("characters/cards").path_join(str(info.get("character_uid", "")) + ".png")
	var tex: Texture2D = null
	if pic_path != "" and FileAccess.file_exists(pic_path):
		var img := Image.load_from_file(pic_path)
		if img and not img.is_empty():
			tex = ImageTexture.create_from_image(img)
	if tex == null:
		tex = body_portrait(str(info.get("body", "")))
	var saved := float(info.get("last_saved_unix", 0.0))
	var when := "not saved yet: starts at home" if saved <= 0.0 else "saved " + Time.get_datetime_string_from_unix_time(int(saved), true).substr(0, 16)
	_fill_card(b, tex, Vector2(100, 122), [["CONTINUE ADVENTURE", "CharHeading", 20], [str(info.get("character_name", "Adventurer")), "CharTitle", 34],
		["Level %d  ·  %s" % [int(info.get("class_level", 1)), str(info.get("active_beat", ""))], "CharValue", 22], [when, "CharDim", 18]])
	b.pressed.connect(continue_adventure.bind(pname))
	return b


## build-1-40 A2: plays an adventure profile (its newest save, or its start at home).
func continue_adventure(profile_name: String) -> void:
	var camp := _campaign()
	if camp == null:
		return
	var info: Dictionary = camp.call("profile_info", profile_name)
	if info.is_empty():
		return
	_start({"profile": profile_name, "uid": str(info.get("character_uid", "")), "spawn": ADVENTURE_SPAWN})


## build-1-40 A2: the picked character's look (name, body, aura, portrait) in a new adventure profile at level 1, then
## into the game at home. The character and the main roster are untouched. Returns "" or why not.
func begin_adventure() -> String:
	var camp := _campaign()
	if camp == null or selected == "" or (CharacterRoster.get_character(selected) as Dictionary).is_empty():
		return "Pick a character first."
	var r: Dictionary = camp.call("create_profile_from", selected)
	if not bool(r.get("ok", false)):
		var info := find_child("Info", true, false) as Label
		if info:
			info.text = str(r.get("error", ""))
		return str(r.get("error", "could not begin"))
	_start({"profile": str(r["profile"]), "uid": str(r["uid"]), "spawn": ADVENTURE_SPAWN})
	return ""


## "Start a new character": the New page in adventure mode.
func _new_adventure_page() -> void:
	show_page("new")
	new_mode = "adventure"


func _campaign() -> Node:
	return get_node_or_null(^"/root/Campaign")


func continue_game() -> void:
	var t := continue_target()
	if t.is_empty():
		return
	_start({"slot": str(t["slot"]), "uid": str(t["uid"])} if str(t["slot"]) != "" else {"uid": str(t["uid"])})


# --- characters ---------------------------------------------------------------------------------------------------

func _board(title: String, count: String = "") -> VBoxContainer:
	var panel := PanelContainer.new()
	panel.theme_type_variation = "CharBoard"
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 14)
	panel.add_child(v)
	var head := HBoxContainer.new()
	v.add_child(head)
	var t := Label.new()
	t.text = title
	t.theme_type_variation = "CharTitle"
	t.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	head.add_child(t)
	if count != "":
		var c := Label.new()
		c.name = "Count"
		c.text = count
		c.theme_type_variation = "CharDim"
		head.add_child(c)
	_centred(panel)
	return v


func _build_characters() -> void:
	var n := int(CharacterRoster.count())
	var v := _board("Characters", "%d of %d" % [n, CharacterRoster.MAX_CHARACTERS])
	if selected == "" or (CharacterRoster.get_character(selected) as Dictionary).is_empty():
		selected = str(CharacterRoster.active_uid)
		if (CharacterRoster.get_character(selected) as Dictionary).is_empty() and n > 0:
			selected = str((CharacterRoster.characters[0] as Dictionary)["uid"])
	var row := HBoxContainer.new()
	row.name = "Cards"
	row.add_theme_constant_override("separation", 14)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	for c: Dictionary in CharacterRoster.characters:
		var uid := str(c["uid"])
		var holder := Control.new()
		holder.name = "card_" + uid
		holder.custom_minimum_size = Vector2(CARD_SIZE.x, CARD_SIZE.y + RAISE)
		holder.mouse_filter = Control.MOUSE_FILTER_PASS
		var b := _portrait_card(c, uid == selected)
		b.position = Vector2(0.0, 0.0 if uid == selected else RAISE)
		b.pressed.connect(_card_pressed.bind(uid))
		holder.add_child(b)
		char_buttons[uid] = b
		row.add_child(holder)
	if not bool(CharacterRoster.is_full()):
		var holder := Control.new()
		holder.name = "card_new"
		holder.custom_minimum_size = Vector2(CARD_SIZE.x, CARD_SIZE.y + RAISE)
		holder.mouse_filter = Control.MOUSE_FILTER_PASS
		var b := Button.new()
		b.name = "New"
		b.focus_mode = Control.FOCUS_ALL
		b.position = Vector2(0.0, RAISE)
		b.size = CARD_SIZE
		b.theme_type_variation = "CharPortrait"
		var col := VBoxContainer.new()
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		col.alignment = BoxContainer.ALIGNMENT_CENTER
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		var plus := Label.new()
		plus.text = "+"
		plus.theme_type_variation = "CharTitle"
		plus.add_theme_font_size_override("font_size", 96)
		plus.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		plus.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(plus)
		var lab := Label.new()
		lab.text = "New character"
		lab.theme_type_variation = "CharCardName"
		lab.add_theme_font_size_override("font_size", 18)
		lab.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		lab.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.add_child(lab)
		b.add_child(col)
		b.pressed.connect(show_page.bind("new"))
		holder.add_child(b)
		new_card_button = b
		row.add_child(holder)
	var info := Label.new()
	info.name = "Info"
	info.theme_type_variation = "CharValue"
	info.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	info.text = what_play_does(selected)
	v.add_child(info)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 24)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(foot)
	var back := _pill("Back", 200.0)
	back.pressed.connect(show_page.bind("main"))
	foot.add_child(back)
	play_button = _pill("Play", 300.0, true)
	play_button.disabled = selected == ""
	play_button.pressed.connect(play_selected)
	foot.add_child(play_button)
	if _campaign():   # build-1-40 A2: a new adventure with this character's look (the character itself is untouched)
		begin_button = _pill("Begin the adventure", 360.0)
		begin_button.name = "BeginAdventure"
		begin_button.disabled = selected == ""
		begin_button.pressed.connect(begin_adventure)
		foot.add_child(begin_button)


func _portrait_card(c: Dictionary, on: bool) -> Button:
	var b := Button.new()
	b.name = "row_" + str(c["uid"])
	b.focus_mode = Control.FOCUS_ALL
	b.size = CARD_SIZE
	b.theme_type_variation = "CharPortraitOn" if on else "CharPortrait"
	b.tooltip_text = "%s  (%s)" % [c["name"], c["body"]]
	var col := VBoxContainer.new()
	col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	col.offset_left = 14
	col.offset_right = -14
	col.offset_top = 14
	col.offset_bottom = -34
	col.add_theme_constant_override("separation", 2)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	b.add_child(col)
	var pic := TextureRect.new()
	pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
	pic.custom_minimum_size = CARD_PIC
	pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.texture = portrait_of(c)
	pic.material = _aura_material(pic.texture)
	col.add_child(pic)
	var nm := Kit.label(str(c["name"]), "CharCardName")
	nm.add_theme_font_size_override("font_size", 19)
	nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	nm.clip_text = true
	col.add_child(nm)
	var wh := Kit.label(where_text(c), "CharCardSmall")
	wh.add_theme_font_size_override("font_size", 13)
	wh.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	wh.clip_text = true
	col.add_child(wh)
	return b


## One line saying where Play will take the chosen character.
func what_play_does(uid: String) -> String:
	var c: Dictionary = CharacterRoster.get_character(uid)
	if c.is_empty():
		return "Pick a character, or make a new one."
	var slot := str(Loader.latest_slot_of(uid))
	if slot != "":
		var m: Dictionary = SaveManager.slot_info(slot)
		return "%s continues from %s: %s" % [c["name"], SaveManager.slot_title(slot), m.get("location", "?")]
	return "%s starts at the hub." % c["name"]


## A card pressed once picks the character; pressed again (Enter, A or a second click) it plays.
func _card_pressed(uid: String) -> void:
	if uid == selected:
		play_selected()
		return
	selected = uid
	show_page("characters")
	_focus_card.call_deferred(uid)


func _focus_card(uid: String) -> void:
	if char_buttons.has(uid) and is_instance_valid(char_buttons[uid]):
		(char_buttons[uid] as Button).grab_focus()


func play_selected() -> void:
	if selected == "" or (CharacterRoster.get_character(selected) as Dictionary).is_empty():
		return
	_start({"uid": selected})


func _on_roster_changed() -> void:
	if page == "characters" and is_inside_tree():
		show_page("characters")


# --- new character ------------------------------------------------------------------------------------------------

func _build_new() -> void:
	var v := _board("New character")
	if new_body == "":
		var recs: Dictionary = body_source.get("records")
		var ids: Array = body_source.get("ids")
		new_body = "warrior_orange" if recs.has("warrior_orange") else (str(ids[0]) if not ids.is_empty() else "")   # Oct 14: Warrior Orange is the only playable body
	v.custom_minimum_size.x = 640
	var pic_row := HBoxContainer.new()
	pic_row.add_theme_constant_override("separation", 22)
	v.add_child(pic_row)
	var pic := TextureRect.new()
	pic.name = "BodyPicture"
	pic.custom_minimum_size = Vector2(130, 190)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	pic.texture = body_portrait(new_body)
	pic_row.add_child(pic)
	var form := VBoxContainer.new()
	form.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	form.add_theme_constant_override("separation", 10)
	pic_row.add_child(form)
	form.add_child(Kit.label("Name", "CharDim"))
	name_edit = LineEdit.new()
	name_edit.name = "NameEdit"
	name_edit.placeholder_text = "1 to %d characters" % CharacterRoster.NAME_MAX
	name_edit.max_length = CharacterRoster.NAME_MAX
	name_edit.text_submitted.connect(func(_text: String) -> void: create_character())
	form.add_child(name_edit)
	var body_label := Kit.label("Body: %s" % (new_body if new_body != "" else "none chosen"), "CharValue")
	body_label.name = "BodyLabel"
	form.add_child(body_label)
	var choose := Button.new()
	choose.name = "ChooseBody"
	choose.text = "Choose a body..."
	choose.focus_mode = Control.FOCUS_ALL
	choose.pressed.connect(open_chooser)
	form.add_child(choose)
	name_error = Kit.label("", "CharError", true)
	name_error.name = "Error"
	v.add_child(name_error)
	var foot := HBoxContainer.new()
	foot.add_theme_constant_override("separation", 24)
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(foot)
	var cancel := _pill("Cancel", 200.0)
	cancel.pressed.connect(show_page.bind("characters" if CharacterRoster.count() > 0 else "main"))
	foot.add_child(cancel)
	var create := _pill("Create", 260.0, true)
	create.name = "Create"
	create.pressed.connect(create_character)
	foot.add_child(create)


func open_chooser() -> Node:
	if chooser and is_instance_valid(chooser):
		return chooser
	chooser = (load(CHOOSER) as GDScript).new()
	chooser.set("controller", body_source)
	chooser.set("mode", "choose")
	chooser.connect("picked", _on_body_picked)
	get_tree().root.add_child(chooser)
	if new_body != "":
		chooser.call("set_highlight", new_body)
	return chooser


func _on_body_picked(id: String) -> void:
	new_body = id
	if page == "new":
		var typed := name_edit.text if name_edit else ""
		show_page("new")
		if name_edit:
			name_edit.text = typed


## Makes the character (the same roster call as the Character screen). Returns "" or why not.
func create_character() -> String:
	if page != "new" or name_edit == null:
		return "not on the New page"
	var camp := _campaign()
	if new_mode == "adventure" and camp:
		# build-1-40 A2: "Start a new character" makes the character in a new adventure profile and begins at home
		var ar: Dictionary = camp.call("create_profile", {"name": name_edit.text, "body": new_body})
		var awhy := str(ar.get("error", "")) if not bool(ar.get("ok", false)) else ""
		if name_error:
			name_error.text = awhy
		if awhy == "":
			new_body = ""
			new_mode = ""
			_start({"profile": str(ar["profile"]), "uid": str(ar["uid"]), "spawn": ADVENTURE_SPAWN})
		return awhy
	var r: Dictionary = CharacterRoster.create(name_edit.text, new_body)
	var why := str(r["error"])
	if name_error:
		name_error.text = why
	if why == "":
		selected = str(r["uid"])
		new_body = ""
		show_page("characters")
		_focus_card.call_deferred(selected)
	return why


# --- load ---------------------------------------------------------------------------------------------------------

func _build_load() -> void:
	var list := save_list()
	var v := _board("Load a save", "%d saved" % list.size())
	var scroll := ScrollContainer.new()
	scroll.name = "Scroll"
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.custom_minimum_size = Vector2(ROW_W, 430)
	v.add_child(scroll)
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 10)
	scroll.add_child(col)
	if list.is_empty():
		var none := Kit.label("No saves yet. Save with F5 or from the pause menu while you play.", "CharValue", true)
		none.name = "Empty"
		col.add_child(none)
	for e: Dictionary in list:
		var id := str(e["id"])
		var info: Dictionary = e["info"]
		var b := _card_button(Vector2(ROW_W - 40.0, 132))
		b.name = "slot_" + id
		if info.has("damaged"):
			b.disabled = true
			_fill_card(b, null, Vector2(192, 104), [[SaveManager.slot_title(id), "CharHeading", 24], ["This save and its backup can't be read.", "CharDim", 20]])
		else:
			var uid := str(info.get("roster_uid", ""))
			var c: Dictionary = CharacterRoster.get_character(uid)
			var tex := _thumb(id)
			if tex == null:
				tex = portrait_of(c) if not c.is_empty() else body_portrait(str(info.get("character", "")))
			var nm := str(c["name"]) if not c.is_empty() else str(info.get("character_name", ""))
			var tag := "   (made by the game)" if id.begins_with("auto_") else ("   (main file damaged: the backup loads)" if bool(info.get("from_bak", false)) else "")
			_fill_card(b, tex, Vector2(192, 104), [[SaveManager.slot_title(id) + tag, "CharHeading", 24],
				[("%s  ·  " % nm if nm != "" else "") + "%s  ·  %s" % [info.get("location", "?"), info.get("region_name", "")], "CharValue", 22],
				["%s  ·  played %s" % [str(info.get("saved_at", "")).substr(0, 16).replace("T", " "), Kit.playtime_text(float(info.get("playtime_s", 0.0)))], "CharDim", 19]])
			b.pressed.connect(load_slot.bind(id))
		slot_buttons[id] = b
		col.add_child(b)
	var foot := HBoxContainer.new()
	foot.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(foot)
	var back := _pill("Back", 200.0)
	back.pressed.connect(show_page.bind("main"))
	foot.add_child(back)


func _thumb(id: String) -> Texture2D:
	var p := str(SaveManager.thumb_path(id))
	if not FileAccess.file_exists(p):
		return null
	var img := Image.load_from_file(p)
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


func load_slot(id: String) -> void:
	_start({"slot": id})


# --- settings, quit, starting -------------------------------------------------------------------------------------

func open_settings() -> Control:
	return stack.call("open_screen", "settings")


func _refocus() -> void:
	_focus_first.call_deferred()


func ask_quit() -> void:
	if quit_box and is_instance_valid(quit_box):
		return
	quit_box = Control.new()
	quit_box.name = "QuitBox"
	quit_box.set_anchors_preset(Control.PRESET_FULL_RECT)
	quit_box.mouse_filter = Control.MOUSE_FILTER_STOP
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.6)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	dim.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quit_box.add_child(dim)
	var cc := CenterContainer.new()
	cc.set_anchors_preset(Control.PRESET_FULL_RECT)
	cc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	quit_box.add_child(cc)
	var panel := PanelContainer.new()
	panel.theme_type_variation = "CharBoard"
	cc.add_child(panel)
	var v := VBoxContainer.new()
	v.add_theme_constant_override("separation", 18)
	panel.add_child(v)
	var t := Kit.label("Quit Immersive Anima?", "CharTitle")
	t.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	v.add_child(t)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 22)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	v.add_child(row)
	var stay := _pill("Stay", 200.0)
	stay.name = "Stay"
	stay.pressed.connect(close_quit)
	row.add_child(stay)
	var yes := _pill("Quit", 200.0)
	yes.name = "Quit"
	yes.theme_type_variation = "CharDanger"
	yes.pressed.connect(func() -> void: get_tree().quit())
	row.add_child(yes)
	add_child(quit_box)
	stay.grab_focus.call_deferred()


func close_quit() -> void:
	if quit_box and is_instance_valid(quit_box):
		quit_box.queue_free()
		quit_box = null
	_focus_first.call_deferred()


## Hands the choice to the Loader (tests catch it in `launch`). Once only.
func _start(opts: Dictionary) -> void:
	if _starting:
		return
	last_launch = opts
	if launch.is_valid():
		launch.call(opts)
		return
	_starting = true
	var ok: bool = await Loader.start_game(opts)
	if not ok:
		_starting = false   # it could not load (the Loader said so on its screen): stay here


# --- keys, focus --------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if stack and bool(stack.call("is_open")):
		return
	if event.is_action_pressed("ui_cancel") or event.is_action_pressed("menu"):
		if quit_box and is_instance_valid(quit_box):
			close_quit()
		elif page != "main":
			show_page("characters" if page == "new" and CharacterRoster.count() > 0 else "main")
		get_viewport().set_input_as_handled()   # on the first page Esc does nothing: it never quits


func first_focus() -> Control:
	match page:
		"characters":
			if char_buttons.has(selected):
				return char_buttons[selected]
			return new_card_button if new_card_button else play_button
		"load":
			var ids: Array = slot_buttons.keys()
			for id: Variant in ids:
				if not (slot_buttons[id] as Button).disabled:
					return slot_buttons[id]
			return null
		"new":
			return name_edit
		_:
			if continue_button:
				return continue_button
			return main_buttons.get("new", main_buttons.get("characters"))


func _focus_first() -> void:
	if not is_inside_tree() or (quit_box and is_instance_valid(quit_box)):
		return
	var f := first_focus()
	if f:
		f.grab_focus()


# --- the void look: the HUD's theme and Echo beside the menu (Oct 14, build lead) ----------------------------------

func _hud_theme() -> Theme:
	var hs := get_node_or_null(^"/root/HudService")
	return hs.get("theme") as Theme if hs else null


## Echo beside the menu: her 3D orb in a see-through view on the left, with a greeting from data/echo/sayings.json.
func _build_echo() -> void:
	var vpc := SubViewportContainer.new()
	_echo_view = vpc
	vpc.name = "EchoView"
	vpc.stretch = true
	vpc.position = Vector2(90, 380)
	vpc.size = Vector2(420, 420)
	vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(vpc)
	var vp := SubViewport.new()
	vp.transparent_bg = true
	vp.own_world_3d = true
	vp.size = Vector2i(420, 420)
	vpc.add_child(vp)
	var cam := Camera3D.new()
	cam.fov = 30.0
	cam.position = Vector3(0, 0, 1.8)
	vp.add_child(cam)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 25, 0)
	key.light_energy = 1.2
	vp.add_child(key)
	var we := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.3, 0.6)
	e.ambient_light_energy = 0.8
	e.glow_enabled = true
	e.glow_intensity = 0.6
	we.environment = e
	vp.add_child(we)
	echo = EchoActor.new()
	echo.name = "Echo"
	vp.add_child(echo)
	echo.call("look_at_point", Vector3(0.4, 0.0, 1.8))
	echo.call("mood", "Happy")
	_echo_t = 3.0
	var lines: Array = EchoFollower.load_lines("start")
	if not lines.is_empty():
		var l := Label.new()
		l.name = "EchoGreeting"
		l.text = str(lines[randi() % lines.size()])
		l.theme_type_variation = "CharValue"
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.position = Vector2(90, 800)
		l.size = Vector2(420, 40)
		l.add_theme_font_size_override("font_size", 24)
		l.mouse_filter = Control.MOUSE_FILTER_IGNORE
		add_child(l)


# --- portrait auras (Oct 14, build lead): a body record's "portrait_aura" ("flame") puts a living aura on its card ---

const AURA_SHADER := preload("res://shaders/ui/portrait_aura.gdshader")


func _with_aura(tex: Texture2D, body: String) -> Texture2D:
	if tex == null:
		return tex
	var rec: Dictionary = CharacterRoster.body_record(body)
	var aura := str(rec.get("portrait_aura", ""))
	if aura != "":
		tex.set_meta(&"aura", aura)
	return tex


func _aura_material(tex: Texture2D) -> Material:
	if tex == null or not tex.has_meta(&"aura") or str(tex.get_meta(&"aura")) != "flame":
		return null
	var m := ShaderMaterial.new()
	m.shader = AURA_SHADER
	var sr := get_node_or_null(^"/root/SettingsRegistry")
	var calm := bool(sr.call("get_value", "reduce_motion")) if sr and sr.has_method("get_value") else false
	m.set_shader_parameter("motion", 0.0 if calm else 1.0)
	return m
