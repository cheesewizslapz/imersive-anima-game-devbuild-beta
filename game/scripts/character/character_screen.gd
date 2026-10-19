extends Control
## The Character screen (charscreen, Oct 12, 2026). Opened by I (action "character_screen") or from the card
## station's body chooser; lives on the HUD's menu stack (the world is paused; Esc closes it). A working mock of
## the interface Tyler asked for: four tabs around one 3D view of the character.
##   Roster  up to 6 saved characters: new (name + body from the picker grid), rename, delete (asks first; not the
##           one being played), play as (the body swaps like K, the player keeps their place), change body.
##   Gear    the paper doll: slots from data/gear/slots.json around the body, pieces from data/gear/items.json
##           (pictures and slot only, no names or stats). Weapons with a 3D file swap into the hand for real;
##           pieces without one show their picture and a "3D later" mark. 3 named outfits, switching re-equips.
##   Look    turntable (drag / wheel), clip previews of what the body has, the aura colour (6 presets + hue).
##   Record  real numbers only: playtime, regions, saved locations, saves, made / last played; hooks for later
##           (title, class / species tags from the body record, stats hidden while empty).
## Layout: scenes/ui/character_screen.tscn. Every colour, size and word choice: character_screen_style.gd.

const Style := preload("res://scripts/character/character_screen_style.gd")
const Gear := preload("res://scripts/character/gear.gd")
const Kit := preload("res://scripts/ui/ui_kit.gd")
const CHOOSER := "res://scripts/character/body_chooser.gd"
const Roster := preload("res://scripts/character/character_roster.gd")
const TABS: Array[String] = ["roster", "gear", "look", "record", "bag", "skills"]   # skills (Oct 12): + Skills
const SkillsTab := preload("res://scripts/skills/skills_tab.gd")
const BagTab := preload("res://scripts/character/bag_tab.gd")
const Backdrop := preload("res://scripts/character/stage_backdrop.gd")
const CardMaker := preload("res://scripts/character/card_maker.gd")
const PhotoMode := preload("res://scripts/character/photo_mode.gd")
const PANELS: Array[String] = ["TopBar", "Panels", "Hint", "PlayButton"]

var stack: Node
var tab: String = "roster"
var selected: String = ""            ## the roster uid shown (Roster tab); the other tabs show the active one
var slot_open: String = ""           ## the Gear slot whose item list is open
var name_mode: String = ""           ## "", "new", "rename"
var new_body: String = ""
var slot_buttons: Dictionary = {}    ## slot id -> Button
var chooser: Node
var backdrop: Node
var _group_sig: String = ""
var _backdrop_key: String = ""
var photo_mode: Control
var bag_tab: Node
var skills_tab: Node   ## skills (Oct 12): the adventure skills tab (scripts/skills/skills_tab.gd)
var fit_show_all: bool = false        ## skills helper (Oct 12, fit): the Gear list's "Show all" switch
var shown_items: Array = []           ## the pieces the Gear list offers this character (tests)
const FitRules := preload("res://scripts/character/fit_rules.gd")
var _hud_wanted: Dictionary = {}     ## HUD parts hidden while this screen is up -> whether they were showing
var _notify_was: int = -1   ## merge v3.4: Notify's visibility before the screen opened (-1 = not hidden by us)

@onready var roster: Node = get_node(^"/root/CharacterRoster")
@onready var view: SubViewportContainer = %View


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	theme = Style.theme()
	_dim(false)
	_hide_hud()
	backdrop = Backdrop.new()
	backdrop.set("pic", %BackdropPic)
	add_child(backdrop)
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg == null or not bool(reg.call("has_setting", "stage_petals")) or bool(reg.call("get_value", "stage_petals")):
		var petals := Style.petals(get_viewport_rect().size)
		add_child(petals)
		move_child(petals, 1)   # over the stage, under the panels
	for t: String in TABS:
		var b: Button = get_node("%Tab" + t.capitalize())
		b.focus_mode = Control.FOCUS_ALL
		b.pressed.connect(set_tab.bind(t))
	%CloseButton.pressed.connect(close)
	%NewButton.pressed.connect(begin_new)
	%RenameButton.pressed.connect(begin_rename)
	%DeleteButton.pressed.connect(ask_delete)
	%PlayButton.pressed.connect(play_and_close)
	%BodyButton.pressed.connect(open_chooser.bind("change"))
	%ChooseBodyButton.pressed.connect(open_chooser.bind("new"))
	%SaveNameButton.pressed.connect(submit_name)
	%CancelNameButton.pressed.connect(cancel_name)
	%NameEdit.text_submitted.connect(func(_t: String) -> void: submit_name())
	%EmptySlotButton.pressed.connect(func() -> void: equip_open_slot(""))
	%ItemDoneButton.pressed.connect(close_items)
	%OutfitRenameButton.pressed.connect(rename_outfit)
	%OutfitName.text_submitted.connect(func(_t: String) -> void: rename_outfit())
	%HueSlider.value_changed.connect(_on_hue)
	%AuraOwnButton.pressed.connect(func() -> void: set_aura(Color(0, 0, 0, 0)))
	%AuraPreviewButton.pressed.connect(func() -> void: view.call("show_aura", roster.call("aura_colour")))
	%BagPreviewFrame.texture = load(Style.BAG_PREVIEW_FRAME) as Texture2D
	_build_slots()
	_build_outfit_buttons()
	_build_aura_presets()
	_build_anim_buttons()
	bag_tab = BagTab.new()
	add_child(bag_tab)
	bag_tab.call("setup", self)
	skills_tab = SkillsTab.new()
	add_child(skills_tab)
	skills_tab.call("setup", self)
	view.connect("facing_changed", func(yaw: float) -> void: roster.call("set_stage", shown_uid(), "facing", snappedf(yaw, 0.001)))
	view.connect("group_picked", select)
	%GroupButton.toggled.connect(func(_on: bool) -> void: refresh())
	%PosePicker.item_selected.connect(_on_pose)
	%ResetFacingButton.pressed.connect(reset_facing)
	%CardButton.pressed.connect(make_card)
	%PhotoButton.pressed.connect(open_photo_mode)
	for m: String in Backdrop.MODES:
		%BackdropPicker.add_item(Style.BACKDROP_NAMES.get(m, m))
	%CompanionPicker.add_item(Style.NO_COMPANION)
	for e: Dictionary in view.call("companions"):
		%CompanionPicker.add_item(str(e.get("label", e.get("id", ""))))
	%CompanionPicker.item_selected.connect(_on_companion)
	%BackdropPicker.item_selected.connect(func(i: int) -> void: set_backdrop(Backdrop.MODES[i]))
	roster.connect("roster_changed", refresh)
	selected = str(roster.get("active_uid"))
	set_tab("roster")
	apply_backdrop()


func on_close() -> void:
	if chooser and is_instance_valid(chooser):
		chooser.queue_free()
	_show_hud()
	_dim(true)
	if backdrop:
		backdrop.call("stop")


## The HUD's hint line, health line, key help, FPS and version label are hidden while this screen is up and come
## back when it closes (anything that tries to show one meanwhile, such as the health bar, is held back and kept).
const HUD_PARTS: Array[String] = ["status", "hint", "message", "perf", "corner", "health_bar", "health_label", "help_panel", "version_label"]


func _hud() -> Node:
	return stack.get("hud") if stack else null


func _hide_hud() -> void:
	# merge v3.4: the Notify lanes (system lines, toasts, hints) sat over the top bar; they wait while the screen is up
	var nt := get_node_or_null(^"/root/Notify") as CanvasLayer
	if nt and _notify_was < 0:
		_notify_was = 1 if nt.visible else 0
		nt.visible = false
	# Oct 15 overnight: the new HUD (HudService's layer: bars, player frame, minimap, chat) sat over the stage and the
	# Play button; it waits while the screen is up too
	var hs := get_node_or_null(^"/root/HudService")
	var lay: Variant = hs.get("_layer") if hs else null
	if lay is CanvasLayer and is_instance_valid(lay) and not _hud_wanted.has(lay):
		_hud_wanted[lay] = (lay as CanvasLayer).visible
		(lay as CanvasLayer).visible = false
	var h := _hud()
	if h == null:
		return
	for k: String in HUD_PARTS:
		var c: Variant = h.get(k)
		if c is CanvasItem and not _hud_wanted.has(c):
			_hud_wanted[c] = (c as CanvasItem).visible
			(c as CanvasItem).visible = false


func _show_hud() -> void:
	var nt := get_node_or_null(^"/root/Notify") as CanvasLayer
	if nt and _notify_was >= 0:
		nt.visible = _notify_was == 1
	_notify_was = -1
	for c: Variant in _hud_wanted:
		if is_instance_valid(c):
			(c as Object).set("visible", bool(_hud_wanted[c]))
	_hud_wanted.clear()


## True while the HUD parts are hidden (the tests ask).
func hud_hidden() -> bool:
	if _hud_wanted.is_empty():
		return false
	for c: Variant in _hud_wanted:
		if is_instance_valid(c) and bool((c as Object).get("visible")):
			return false
	return true


func _process(_delta: float) -> void:
	for c: Variant in _hud_wanted:
		if is_instance_valid(c) and bool((c as Object).get("visible")):
			_hud_wanted[c] = true
			(c as Object).set("visible", false)


func _exit_tree() -> void:
	_show_hud()


## Look B shows the world behind the stage: the menu stack's dimmer is off while this screen is up.
func _dim(on: bool) -> void:
	var d: Variant = stack.get("_dim") if stack else null
	if d is CanvasItem:
		(d as CanvasItem).visible = on


## The Play button: plays as the selected character and goes back to the game.
func play_and_close() -> void:
	play_as(selected)
	close()


func first_focus() -> Control:
	return get_node("%Tab" + tab.capitalize())


## Esc: closes the item list or the name box first, then the screen (menu_stack asks before popping).
func back() -> bool:
	if chooser and is_instance_valid(chooser):
		return true
	if photo_mode and is_instance_valid(photo_mode):
		photo_mode.call("leave")
		return true
	if name_mode != "":
		cancel_name()
		return true
	if slot_open != "":
		close_items()
		return true
	return false


func close() -> void:
	if stack:
		stack.call("resume")


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("character_screen") and not (event is InputEventKey and (event as InputEventKey).echo):
		close()
		get_viewport().set_input_as_handled()
	elif event is InputEventJoypadButton and (event as InputEventJoypadButton).pressed:
		var jb := (event as InputEventJoypadButton).button_index
		if jb == JOY_BUTTON_LEFT_SHOULDER or jb == JOY_BUTTON_RIGHT_SHOULDER:   # gamepad bumpers change the tab
			var step := -1 if jb == JOY_BUTTON_LEFT_SHOULDER else 1
			set_tab(TABS[(TABS.find(tab) + step + TABS.size()) % TABS.size()])
			first_focus().grab_focus()
			get_viewport().set_input_as_handled()


# --- tabs -----------------------------------------------------------------------------------------------------------

func set_tab(t: String) -> void:
	tab = t if TABS.has(t) else "roster"
	for k: String in TABS:
		(get_node("%Tab" + k.capitalize()) as Button).button_pressed = k == tab
	var side := tab == "roster" or tab == "look" or tab == "record"
	%LeftColumn.visible = side
	%DetailCard.visible = tab == "roster"
	%RosterLeft.visible = tab == "roster"
	%LookLeft.visible = tab == "look"
	%RecordLeft.visible = tab == "record"
	%RightBoard.visible = tab == "look" or tab == "record"
	%LookRight.visible = tab == "look"
	%RecordRight.visible = tab == "record"
	%GearLeftCol.visible = tab == "gear"
	%GearRightCol.visible = tab == "gear"
	%OutfitCard.visible = tab == "gear"
	%BagBoard.visible = tab == "bag"
	if skills_tab:
		skills_tab.call("show_tab", tab == "skills")
	%BagPreview.visible = tab == "bag" and int(bag_tab.get("chosen")) >= 0 if bag_tab else false
	# the Bag keeps the character on the left of the big panel; every other tab centres it
	view.offset_right = -Style.BAG_VIEW_INSET if tab == "bag" or tab == "skills" else 0.0
	if tab != "gear":
		close_items()
	if tab != "bag" and bag_tab and not (bag_tab.get("trying") as Dictionary).is_empty():
		bag_tab.set("trying", {})
	if tab != "roster" and name_mode != "":
		cancel_name()
	refresh()
	if backdrop:
		apply_backdrop()


func refresh() -> void:
	if not is_inside_tree():
		return
	if roster.call("get_character", selected).is_empty():
		selected = str(roster.get("active_uid"))
	var act: Dictionary = roster.call("active")
	%ActiveName.text = str(act.get("name", ""))
	_refresh_view()   # first: the tabs read what the stage shows (the body's clips)
	match tab:
		"roster":
			_refresh_roster()
		"gear":
			_refresh_gear()
		"bag":
			bag_tab.call("refresh")
		"look":
			_refresh_look()
		"record":
			_refresh_record()
	%ItemBox.visible = tab == "gear" and slot_open != ""
	%Hint.text = _hint()


func _hint() -> String:
	var k := str(Keybinds.call("key_text", "character_screen")) if get_node_or_null(^"/root/Keybinds") else "I"
	return "%s or Esc closes    arrows / Enter or the mouse    gamepad: bumpers change the tab, B goes back" % k


func shown_uid() -> String:
	return selected if tab == "roster" else str(roster.get("active_uid"))


func _refresh_view() -> void:
	if tab == "roster" and name_mode == "" and %GroupButton.button_pressed:
		_show_group()
		return
	_group_sig = ""
	if tab == "bag" and not (bag_tab.get("trying") as Dictionary).is_empty():
		bag_tab.call("show_on_stage")   # trying a piece on: the stage shows it, nothing is equipped yet
		return
	var c: Dictionary = roster.call("get_character", shown_uid())
	var body := new_body if name_mode == "new" and new_body != "" else str(c.get("body", ""))
	var rec: Dictionary = roster.call("body_record", body)
	if rec.is_empty():
		return
	if not rec.has("id"):
		rec = rec.duplicate()
		rec["id"] = body
	var stage: Dictionary = (roster.call("stage_of", str(c.get("uid", ""))) as Dictionary).duplicate()
	stage["uid"] = "new" if name_mode == "new" else str(c.get("uid", ""))
	view.call("show_body", rec, {} if name_mode == "new" else roster.call("gear_of", str(c.get("uid", ""))), stage)
	view.call("show_companion", "" if name_mode == "new" else str(c.get("companion", "")))


## Group view: every roster character on the stage at once (rebuilt only when the roster's bodies or gear change).
func _show_group() -> void:
	var entries: Array = []
	for c: Dictionary in roster.get("characters"):
		var rec: Dictionary = (roster.call("body_record", str(c["body"])) as Dictionary).duplicate()
		rec["id"] = str(c["body"])
		entries.append([str(c["uid"]), rec, roster.call("gear_of", str(c["uid"]))])
	var sig := str(entries.map(func(e: Array) -> String: return "%s:%s:%s" % [e[0], (e[1] as Dictionary)["id"], str(e[2])]))
	if sig != _group_sig:
		_group_sig = sig
		view.call("show_group", entries)


func _input(event: InputEvent) -> void:
	if (event is InputEventKey or event is InputEventMouseButton or event is InputEventJoypadButton) and event.is_pressed():
		view.call("poke")


func _on_companion(i: int) -> void:
	var list: Array = view.call("companions")
	roster.call("set_companion", str(roster.get("active_uid")), "" if i == 0 else str((list[i - 1] as Dictionary).get("id", "")))


func _on_pose(i: int) -> void:
	roster.call("set_stage", str(roster.get("active_uid")), "pose", %PosePicker.get_item_text(i))
	refresh()


## The shown character's backdrop (saved per character).
func apply_backdrop() -> void:
	var c: Dictionary = roster.call("get_character", shown_uid())
	var want := str((c.get("stage", {}) as Dictionary).get("backdrop", "world"))
	var key := "%s/%s" % [c.get("uid", ""), want]
	if key == _backdrop_key and backdrop.get("mode") != "":
		return
	_backdrop_key = key
	var p: Node3D = roster.call("player")
	var h := float((roster.call("body_record", str((roster.call("active") as Dictionary).get("body", ""))) as Dictionary).get("height_m", 1.8))
	backdrop.call("start", p, h, want, str(c.get("home", "hub")))
	var i := Backdrop.MODES.find(want)
	if i >= 0:
		%BackdropPicker.select(i)


func set_backdrop(m: String) -> void:
	roster.call("set_stage", shown_uid(), "backdrop", m)
	apply_backdrop()


func reset_facing() -> void:
	roster.call("set_stage", str(roster.get("active_uid")), "facing", Style.STAGE_FACING)
	view.call("set_facing", Style.STAGE_FACING)


# --- roster tab -----------------------------------------------------------------------------------------------------

func _refresh_roster() -> void:
	var list: HBoxContainer = %RosterList
	for c: Node in list.get_children():
		list.remove_child(c)
		c.queue_free()
	var act := str(roster.get("active_uid"))
	for c: Dictionary in roster.get("characters"):
		var uid := str(c["uid"])
		# the selected card stands raised in its holder (the holder keeps the row's height steady)
		var holder := Control.new()
		holder.name = "card_" + uid
		holder.custom_minimum_size = Vector2(Style.PORTRAIT.x, Style.PORTRAIT.y + Style.PORTRAIT_RAISE)
		holder.mouse_filter = Control.MOUSE_FILTER_PASS
		var b := Button.new()
		b.name = "row_" + uid
		b.focus_mode = Control.FOCUS_ALL
		b.position = Vector2(0.0, 0.0 if uid == selected else Style.PORTRAIT_RAISE)
		b.size = Style.PORTRAIT
		b.theme_type_variation = "CharPortraitOn" if uid == selected else "CharPortrait"
		b.tooltip_text = "%s  (%s)" % [c["name"], c["body"]]
		b.pressed.connect(select.bind(uid))
		var col := VBoxContainer.new()
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		col.offset_left = 12
		col.offset_right = -12
		col.offset_top = 12
		col.offset_bottom = -14
		col.add_theme_constant_override("separation", 2)
		b.add_child(col)
		var pic := TextureRect.new()
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.custom_minimum_size = Style.PORTRAIT_PIC
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
		pic.texture = portrait_of(c)
		col.add_child(pic)
		var nm := Kit.label(str(c["name"]), "CharCardName")
		nm.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		nm.clip_text = true
		col.add_child(nm)
		var ex := Kit.label(Style.EXPLORED_TEXT % int(roster.call("explored_pct", uid)), "CharCardSmall")
		ex.name = "explored"
		ex.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(ex)
		if uid == act:
			# Oct 15: a small badge on the picture's top edge (it used to sit under "explored" and overlap it)
			var tag := Kit.label("PLAYING", "CharActive")
			tag.name = "playing"
			tag.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
			tag.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
			tag.offset_left = -40
			tag.offset_right = 40
			tag.offset_top = 2
			tag.offset_bottom = 20
			var badge := StyleBoxFlat.new()
			badge.bg_color = Color(0.05, 0.03, 0.12, 0.85)
			badge.border_color = Style.RED
			badge.set_border_width_all(1)
			badge.set_corner_radius_all(4)
			tag.add_theme_stylebox_override("normal", badge)
			pic.add_child(tag)
		holder.add_child(b)
		list.add_child(holder)
	# Oct 15 overnight: an open slot shows as a dim "+ New" card (the row used to be one card in an empty box)
	if (roster.get("characters") as Array).size() < Roster.MAX_CHARACTERS:
		var gh := Control.new()
		gh.name = "ghost_new"
		gh.custom_minimum_size = Vector2(Style.PORTRAIT.x, Style.PORTRAIT.y + Style.PORTRAIT_RAISE)
		gh.mouse_filter = Control.MOUSE_FILTER_PASS
		var gb := Button.new()
		gb.name = "new_card"
		gb.focus_mode = Control.FOCUS_ALL
		gb.position = Vector2(0.0, Style.PORTRAIT_RAISE)
		gb.size = Style.PORTRAIT
		gb.theme_type_variation = "CharPortrait"
		gb.text = "+\nNew\ncharacter"
		gb.modulate = Color(1, 1, 1, 0.55)
		gb.add_theme_font_size_override("font_size", 20)
		gb.tooltip_text = "Make a new character (%d of %d slots used)" % [(roster.get("characters") as Array).size(), Roster.MAX_CHARACTERS]
		gb.pressed.connect(begin_new)
		gh.add_child(gb)
		list.add_child(gh)
	var n := int(roster.call("count"))
	%RosterCount.text = "%d of %d" % [n, Roster.MAX_CHARACTERS]
	%NewButton.disabled = bool(roster.call("is_full"))
	%DeleteButton.disabled = selected == act or selected == ""
	%RenameButton.disabled = selected == ""
	var c: Dictionary = roster.call("get_character", selected)
	%PlayButton.disabled = c.is_empty()
	%BodyButton.disabled = c.is_empty()
	%NameBox.visible = name_mode != ""
	%BodyButton.visible = name_mode == ""
	if c.is_empty():
		%RosterDetail.text = ""
		return
	var region := str(c["home"])
	var w: Dictionary = c.get("where", {})
	var now := _region_name(str(w.get("region", region))) + ("  ·  " + str(w["place"]) if str(w.get("place", "")) != "" else "")
	%RosterDetail.text = "%s\nBody: %s\nHome world: %s\nNow: %s\nExplored: %d %%\nOutfit: %s\nMade %s" % [c["name"], c["body"], _region_name(region), now,
		int(roster.call("explored_pct", str(c["uid"]))), ((c["outfits"] as Array)[int(c["outfit"])] as Dictionary)["name"], _date(float(c["created_unix"]))]


func select(uid: String) -> void:
	selected = uid
	if name_mode == "rename":
		cancel_name()
	refresh()
	apply_backdrop()


func begin_new() -> void:
	if bool(roster.call("is_full")):
		return
	name_mode = "new"
	var act: Dictionary = roster.call("active")
	new_body = str(act.get("body", ""))
	%NameBoxTitle.text = "New character"
	%NameEdit.text = ""
	%NameError.text = ""
	%BodyRow.visible = true
	%SaveNameButton.text = "Create"
	_show_body_label()
	refresh()
	%NameEdit.grab_focus()


func begin_rename() -> void:
	var c: Dictionary = roster.call("get_character", selected)
	if c.is_empty():
		return
	name_mode = "rename"
	%NameBoxTitle.text = "Rename"
	%NameEdit.text = str(c["name"])
	%NameError.text = ""
	%BodyRow.visible = false
	%SaveNameButton.text = "Save"
	refresh()
	%NameEdit.grab_focus()
	%NameEdit.select_all()


func cancel_name() -> void:
	name_mode = ""
	refresh()
	(%NewButton as Button).grab_focus.call_deferred()


func _show_body_label() -> void:
	%BodyLabel.text = "Body: %s" % (new_body if new_body != "" else "none chosen")


## Create / rename with the typed name. Returns "" on success, else why not (also shown under the box).
func submit_name() -> String:
	var why := ""
	if name_mode == "new":
		var r: Dictionary = roster.call("create", %NameEdit.text, new_body)
		why = str(r["error"])
		if why == "":
			selected = str(r["uid"])
	elif name_mode == "rename":
		why = str(roster.call("rename", selected, %NameEdit.text))
	%NameError.text = why
	if why == "":
		name_mode = ""
		refresh()
	return why


## mode "new": picks the body of the character being made; "change": changes the selected character's body.
func open_chooser(mode: String) -> Node:
	var ctl: Node = roster.call("controller")
	if ctl == null:
		return null
	chooser = load(CHOOSER).new()
	chooser.set("controller", ctl)
	chooser.set("mode", "choose")
	chooser.connect("picked", _on_body_picked.bind(mode))
	get_tree().root.add_child(chooser)
	if mode == "new" and new_body != "":
		chooser.call("set_highlight", new_body)
	return chooser


func _on_body_picked(id: String, mode: String) -> void:
	if mode == "new":
		new_body = id
		_show_body_label()
		refresh()
	else:
		roster.call("set_body", selected, id)


func play_as(uid: String) -> void:
	if uid != "" and uid != str(roster.get("active_uid")):
		roster.call("switch_to", uid)


func ask_delete() -> void:
	var c: Dictionary = roster.call("get_character", selected)
	if c.is_empty() or selected == str(roster.get("active_uid")):
		return
	var uid := selected
	stack.call("dialog", "Delete %s?" % c["name"], "Their outfits, aura colour and record go too. Saves made as them still load (with their body).",
		[["Delete", func() -> void: delete_now(uid), "DangerButton"], ["Cancel", Callable()]])


func delete_now(uid: String) -> String:
	var why := str(roster.call("delete", uid))
	if why == "" and selected == uid:
		selected = str(roster.get("active_uid"))
	refresh()
	return why


# --- gear tab -------------------------------------------------------------------------------------------------------

func _build_slots() -> void:
	for s: Dictionary in Gear.slots():
		var id := str(s.get("id", ""))
		var b := Button.new()
		b.name = "slot_" + id
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Style.SLOT_SIZE
		b.size_flags_horizontal = Control.SIZE_SHRINK_CENTER
		b.theme_type_variation = "CharGearSlot"
		b.tooltip_text = str(s.get("label", id))
		b.pressed.connect(open_items.bind(id))
		# v4.0 (bugs40): name, picture and state sit inside the frame's parchment area (Style.SLOT_SAFE), never on its art
		var col := VBoxContainer.new()
		col.name = "safe"
		col.mouse_filter = Control.MOUSE_FILTER_IGNORE
		col.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		col.offset_left = Style.SLOT_SAFE[0]
		col.offset_top = Style.SLOT_SAFE[1]
		col.offset_right = -Style.SLOT_SAFE[2]
		col.offset_bottom = -Style.SLOT_SAFE[3]
		col.add_theme_constant_override("separation", 0)
		b.add_child(col)
		var name_l := Kit.label(str(s.get("label", id)), "CharGearName")
		name_l.name = "slot_name"
		name_l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		name_l.clip_text = true
		col.add_child(name_l)
		var pic := TextureRect.new()
		pic.name = "pic"
		pic.mouse_filter = Control.MOUSE_FILTER_IGNORE
		pic.custom_minimum_size = Vector2(Style.SLOT_PIC, Style.SLOT_PIC)
		pic.size_flags_vertical = Control.SIZE_EXPAND_FILL
		pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
		pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
		col.add_child(pic)
		var mark := Kit.label("", "CharGearLater")
		mark.name = "mark"
		mark.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		mark.clip_text = true
		col.add_child(mark)
		var side_box: VBoxContainer = %SlotsLeft if str(s.get("side", "left")) == "left" else %SlotsRight
		# v4.0 (bugs40): staggered like concept B: every other card steps in toward the body (the column is wider)
		var inward := side_box.get_child_count() % 2 == 1
		var left_side := side_box == %SlotsLeft
		b.size_flags_horizontal = Control.SIZE_SHRINK_END if inward == left_side else Control.SIZE_SHRINK_BEGIN
		side_box.add_child(b)
		slot_buttons[id] = b


func _refresh_gear() -> void:
	var uid := str(roster.get("active_uid"))
	var g: Dictionary = roster.call("gear_of", uid)
	for id: String in slot_buttons:
		var b: Button = slot_buttons[id]
		var item := str(g.get(id, ""))
		var pic := b.find_child("pic", true, false) as TextureRect
		var mark := b.find_child("mark", true, false) as Label
		pic.texture = Gear.picture(item) if item != "" else null
		if item == "":
			mark.text = Style.EMPTY_SLOT
			mark.theme_type_variation = "CharGearEmpty"
		elif Gear.has_3d(item):
			mark.text = Style.HAS_3D_MARK
			mark.theme_type_variation = "CharGear3D"
		else:
			mark.text = Style.LATER_MARK
			mark.theme_type_variation = "CharGearLater"
		b.theme_type_variation = "CharGearSlotOn" if id == slot_open else "CharGearSlot"
	var c: Dictionary = roster.call("active")
	var row: HBoxContainer = %OutfitRow
	for i: int in row.get_child_count():
		var ob := row.get_child(i) as Button
		ob.text = str(((c.get("outfits", []) as Array)[i] as Dictionary)["name"]) if not c.is_empty() else ""
		ob.button_pressed = not c.is_empty() and int(c["outfit"]) == i
	if not c.is_empty() and not %OutfitName.has_focus():
		%OutfitName.text = str(((c["outfits"] as Array)[int(c["outfit"])] as Dictionary)["name"])
	%ItemBox.visible = slot_open != ""
	%OutfitNameRow.visible = slot_open == ""
	if slot_open != "":
		_fill_items()


func open_items(slot_id: String) -> void:
	slot_open = slot_id
	refresh()


func close_items() -> void:
	if slot_open == "":
		return
	var was := slot_open
	slot_open = ""
	refresh()
	if slot_buttons.has(was):
		(slot_buttons[was] as Button).grab_focus.call_deferred()


func _fill_items() -> void:
	var grid: GridContainer = %ItemGrid
	grid.columns = Style.ITEM_COLUMNS
	for c: Node in grid.get_children():
		grid.remove_child(c)
		c.queue_free()
	var s := Gear.slot(slot_open)
	%ItemTitle.text = str(s.get("label", slot_open))
	var worn := str((roster.call("gear_of", str(roster.get("active_uid"))) as Dictionary).get(slot_open, ""))
	var first: Button = null
	# skills helper (Oct 12, fit): only what this character can wear (class matches first); "Show all" adds the rest
	# dimmed, each with its reason ("masc cut", "needs a clawed version", "for Valka")
	_fit_switch()
	var cf := FitRules.active_fit(roster)
	var names := FitRules.name_map(roster)
	var uid_now := str(roster.get("active_uid"))
	var ok_ids: Array[String] = []
	var other: Array = []
	for id: String in Gear.items_for(slot_open):
		var why := FitRules.reason(id, cf, uid_now, names)
		if why == "":
			ok_ids.append(id)
		else:
			other.append([id, why])
	ok_ids.sort_custom(func(a: String, b2: String) -> bool: return FitRules.class_match(a, cf) and not FitRules.class_match(b2, cf))
	shown_items = ok_ids.duplicate()
	var listed: Array = ok_ids.duplicate()
	if fit_show_all:
		for o: Array in other:
			listed.append(str(o[0]))
	for id: String in listed:
		var why := ""
		for o: Array in other:
			if str(o[0]) == id:
				why = str(o[1])
		var b := Button.new()
		b.name = "item_" + id
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Style.ITEM_SIZE
		b.theme_type_variation = "CharSlotOn" if id == worn else "CharSlot"
		b.icon = Gear.picture(id)
		b.expand_icon = true
		b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		b.pressed.connect(equip_open_slot.bind(id))
		var mark := Kit.label(Style.HAS_3D_MARK if Gear.has_3d(id) else Style.LATER_MARK, "CharHas3D" if Gear.has_3d(id) else "CharLater")
		mark.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_RIGHT)
		mark.position -= Vector2(4, 2)
		b.add_child(mark)
		if why != "":
			b.disabled = true
			b.modulate = Color(1, 1, 1, 0.45)
			b.tooltip_text = why
			var rl := Kit.label(why, "CharError")
			rl.name = "fit_reason"
			rl.add_theme_font_size_override("font_size", 11)
			rl.set_anchors_and_offsets_preset(Control.PRESET_TOP_LEFT)
			rl.position += Vector2(4, 2)
			b.add_child(rl)
		grid.add_child(b)
		if first == null:
			first = b
	%EmptySlotButton.disabled = worn == ""
	if first and get_viewport() and not grid.is_ancestor_of(get_viewport().gui_get_focus_owner()):
		first.grab_focus.call_deferred()


## The "Show all" switch over the Gear item list (made once, in code).
func _fit_switch() -> void:
	var box: Node = %ItemTitle.get_parent()
	if box.get_node_or_null(^"FitShowAll"):
		return
	var cb := CheckButton.new()
	cb.name = "FitShowAll"
	cb.text = "Show all"
	cb.tooltip_text = "Also show pieces this character can't wear, dimmed, with the reason"
	cb.button_pressed = fit_show_all
	cb.toggled.connect(func(on: bool) -> void:
		fit_show_all = on
		_fill_items())
	box.add_child(cb)
	box.move_child(cb, %ItemTitle.get_index() + 1)


func equip_open_slot(item_id: String) -> bool:
	if slot_open == "":
		return false
	if item_id != "" and FitRules.reason(item_id, FitRules.active_fit(roster), str(roster.get("active_uid")), FitRules.name_map(roster)) != "":
		return false   # skills helper (Oct 12, fit): never equips a piece this character can't wear
	return bool(roster.call("equip", str(roster.get("active_uid")), slot_open, item_id))


func _build_outfit_buttons() -> void:
	var row: HBoxContainer = %OutfitRow
	for i: int in Roster.OUTFITS:
		var b := Button.new()
		b.name = "outfit_%d" % i
		b.toggle_mode = true
		b.focus_mode = Control.FOCUS_ALL
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.clip_text = true
		b.pressed.connect(func() -> void: roster.call("set_outfit", str(roster.get("active_uid")), i))
		row.add_child(b)


func rename_outfit() -> void:
	var c: Dictionary = roster.call("active")
	if not c.is_empty():
		roster.call("rename_outfit", str(c["uid"]), int(c["outfit"]), %OutfitName.text)


# --- look tab -------------------------------------------------------------------------------------------------------

func _build_anim_buttons() -> void:
	for a: Array in Style.ANIMS:
		var b := Button.new()
		b.name = "anim_" + str(a[1]).replace(" ", "_")
		b.text = str(a[1])
		b.focus_mode = Control.FOCUS_ALL
		b.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		b.set_meta(&"clip", str(a[0]))
		b.pressed.connect(preview_anim.bind(str(a[0])))
		%AnimButtons.add_child(b)


func preview_anim(clip: String) -> bool:
	if clip == "#abilities":
		return bool(view.call("own_sequence", Style.SHOWCASE))
	if clip == "#ashfall":
		return bool(view.call("own_sequence", ["ashfall_air", "ashfall_land"]))
	if clip.begins_with("#"):
		return bool(view.call("combo", clip.trim_prefix("#")))
	return bool(view.call("play", clip))


func _build_aura_presets() -> void:
	for i: int in Style.AURA_PRESETS.size():
		var col: Color = Style.AURA_PRESETS[i]
		var b := Button.new()
		b.name = "aura_%d" % i
		b.focus_mode = Control.FOCUS_ALL
		b.custom_minimum_size = Style.SWATCH
		b.tooltip_text = "aura preset %d" % (i + 1)
		var sw := ColorRect.new()
		sw.color = col
		sw.mouse_filter = Control.MOUSE_FILTER_IGNORE
		sw.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
		sw.offset_left = 5
		sw.offset_top = 5
		sw.offset_right = -5
		sw.offset_bottom = -5
		b.add_child(sw)
		b.pressed.connect(set_aura.bind(col))
		%AuraPresets.add_child(b)


func _refresh_look() -> void:
	var cid := str((roster.call("active") as Dictionary).get("companion", ""))
	var list: Array = view.call("companions")
	%CompanionPicker.select(0)
	for i: int in list.size():
		if str((list[i] as Dictionary).get("id", "")) == cid:
			%CompanionPicker.select(i + 1)
	var pp: OptionButton = %PosePicker
	pp.clear()
	var want := str((roster.call("stage_of", str(roster.get("active_uid"))) as Dictionary).get("pose", "Idle"))
	for p: String in view.call("poses"):
		pp.add_item(p)
		if p == want:
			pp.select(pp.item_count - 1)
	var av: Node = view.get("avatar")
	for b: Node in %AnimButtons.get_children():
		var clip := str(b.get_meta(&"clip"))
		var ok := av != null and (clip.begins_with("#") or bool(av.call("has_clip", clip)))
		if clip == "#abilities" or clip == "#ashfall":   # Oct 15 overnight: only on bodies with their own moves
			ok = av != null and bool(av.call("has_clip", "twin_fang" if clip == "#abilities" else "ashfall_air"))
		(b as Button).visible = ok
	var col: Color = roster.call("aura_colour")
	if col.a > 0.0:
		%AuraSwatch.color = col
		%AuraText.text = "Saved colour"
		%HueSlider.set_value_no_signal(col.h)
	else:
		var a: Dictionary = (roster.call("body_record", str((roster.call("active") as Dictionary).get("body", ""))) as Dictionary).get("aura", {})
		var c: Array = a.get("colour", [1, 1, 1])
		%AuraSwatch.color = Color(float(c[0]), float(c[1]), float(c[2]))
		%AuraText.text = "The body's own aura"


func _on_hue(h: float) -> void:
	set_aura(Color.from_hsv(h, Style.AURA_SAT, Style.AURA_VAL))


## Saves the aura colour for the active character (alpha 0 = the body's own) and shows it on the turntable.
func set_aura(col: Color) -> void:
	roster.call("set_aura", str(roster.get("active_uid")), col)
	view.call("show_aura", col, 2.0)


# --- record tab -----------------------------------------------------------------------------------------------------

## The numbers the Record tab shows: label -> text (tests compare them with the saves).
func record_lines() -> Array:
	var c: Dictionary = roster.call("active")
	if c.is_empty():
		return []
	var regions: PackedStringArray = []
	for r: Variant in c["regions"]:
		regions.append(_region_name(str(r)))
	var saves := 0
	for id: String in SaveManager.call("all_ids"):
		var m: Dictionary = SaveManager.call("slot_info", id)
		if str(m.get("roster_uid", "")) == str(c["uid"]):
			saves += 1
	return [
		["Time played", Kit.playtime_text(float(c["playtime_s"]))],
		["Regions visited", "%d  (%s)" % [regions.size(), ", ".join(regions)] if regions.size() > 0 else "0"],
		["Saved locations unlocked", str(int(Waypoints.call("unlocked_count")))],
		["Saves made as them", str(saves)],
		["Made", _date(float(c["created_unix"]))],
		["Last played", _date(float(c["last_played_unix"]))],
		["Home world", _region_name(str(c["home"]))],
	]


func _refresh_record() -> void:
	var grid: GridContainer = %RecordGrid
	for n: Node in grid.get_children():
		grid.remove_child(n)
		n.queue_free()
	for row: Array in record_lines():
		grid.add_child(Kit.label(str(row[0]), "CharDim"))
		var v := Kit.label(str(row[1]), "CharValue", true)
		v.custom_minimum_size.x = Style.RECORD_VALUE_W
		v.size_flags_horizontal = Control.SIZE_EXPAND_FILL
		grid.add_child(v)
	var c: Dictionary = roster.call("active")
	var rec: Dictionary = roster.call("body_record", str(c.get("body", "")))
	var tags: PackedStringArray = []
	for k: String in ["class", "species"]:
		if str(rec.get(k, "")) != "":
			tags.append("%s: %s" % [k, rec[k]])
	%TagsLabel.text = ", ".join(tags) if not tags.is_empty() else "No class or species tags yet."
	%TitleLabel.text = str(c.get("title", ""))
	%TitleLabel.visible = str(c.get("title", "")) != ""
	var stats: Dictionary = c.get("stats", {})
	%StatsBox.visible = not stats.is_empty()
	var sg: GridContainer = %StatsGrid
	for n: Node in sg.get_children():
		sg.remove_child(n)
		n.queue_free()
	for k: String in stats:
		sg.add_child(Kit.label(k, "CharDim"))
		sg.add_child(Kit.label(str(stats[k]), "CharValue"))


## A roster character's portrait: the card maker's picture when there is one, else the body's.
func portrait_of(c: Dictionary) -> Texture2D:
	var p := str(c.get("portrait", ""))
	if p != "" and FileAccess.file_exists(p):
		var img := Image.load_from_file(p)
		if img and not img.is_empty():
			return ImageTexture.create_from_image(img)
	return portrait(str(c.get("body", "")))


## Photo mode: the panels hide, the stage stays (photo_mode.gd has the bar: filters, frames, blur, freeze, save).
func open_photo_mode() -> Control:
	if photo_mode and is_instance_valid(photo_mode):
		return photo_mode
	_panels(false)
	photo_mode = PhotoMode.new()
	photo_mode.set("screen", self)
	photo_mode.set("view", view)
	photo_mode.connect("finished", func() -> void: _panels(true))
	add_child(photo_mode)
	return photo_mode


func _panels(on: bool) -> void:
	for n: String in PANELS:
		(get_node("%" + n) as CanvasItem).visible = on


func panels_visible() -> bool:
	return (get_node("%" + PANELS[0]) as CanvasItem).visible


## Makes the active character's portrait card from the stage (Look tab). Returns the PNG path or "".
func make_card() -> String:
	var maker := CardMaker.new()
	add_child(maker)
	var vp: SubViewport = view.get("_viewport")
	var img := vp.get_texture().get_image() if vp and DisplayServer.get_name() != "headless" else null
	var path: String = await maker.make(roster, str(roster.get("active_uid")), img)
	maker.queue_free()
	%CardNote.text = Style.CARD_SAVED % path if path != "" else Style.CARD_FAILED
	return path


## A body's portrait: its front cut-out (merge v3.4), else its rendered thumbnail, else its card picture.
func portrait(body: String) -> Texture2D:
	var rec: Dictionary = roster.call("body_record", body)
	body = str(rec.get("id", body))
	for p: String in ["res://assets/characters/portraits/%s.png" % body, "res://assets/characters/cards/%s_thumb.png" % body, str(rec.get("card", ""))]:
		if p != "" and ResourceLoader.exists(p):
			return load(p) as Texture2D
		# Oct 15: a portrait the editor has not imported yet is read straight from the file (as the start screen does)
		if p != "" and FileAccess.file_exists(p) and not FileAccess.file_exists(p + ".import"):
			var img := Image.load_from_file(ProjectSettings.globalize_path(p))
			if img and not img.is_empty():
				return ImageTexture.create_from_image(img)
	return null


# --- helpers --------------------------------------------------------------------------------------------------------

func _region_name(id: String) -> String:
	return str(AnimaTravelPoints.get_region(id).get("name", id.capitalize()))


func _date(unix: float) -> String:
	var d := Time.get_datetime_dict_from_unix_time(int(unix + Time.get_time_zone_from_system().get("bias", 0) * 60.0))
	return "%04d-%02d-%02d %02d:%02d" % [d["year"], d["month"], d["day"], d["hour"], d["minute"]]
