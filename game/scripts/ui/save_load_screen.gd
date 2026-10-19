extends Control
## The Save / Load screen (menus_v1, Oct 11, 2026). mode = "save" or "load" (MenuStack sets it).
## One card per slot: its picture (the moment it was saved, 320x180 beside the save), where, when, play time and
## character. Save: the five manual slots and the quicksave slot (overwriting asks first); autosaves are made by the
## game and listed only for loading. Load: every slot that has a save; a slot whose main file is damaged loads from
## its backup (the card says so). Delete asks first. All the work is SaveManager's; this only shows and calls it.

const Kit := preload("res://scripts/ui/ui_kit.gd")
const PANEL_SIZE := Vector2(1120, 820)

var stack: Node
var mode: String = "load"
var _list: VBoxContainer
var _first: Control
var _panel: PanelContainer
var _status: Label
## slot id -> its main button (tests and screenshots).
var slot_buttons: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	var parts := Kit.centred_panel(PANEL_SIZE)
	add_child(parts[0])
	var box: VBoxContainer = parts[1]
	_panel = parts[2]
	box.add_child(Kit.label("SAVE GAME" if mode == "save" else "LOAD GAME", "MenuTitle"))
	box.add_child(Kit.label("Saves and settings are separate: loading never changes your settings or keys. Autosaves (every 5 min, on arriving in a region, on reaching a saved location) rotate through 3 slots and never touch yours.", "MenuDim", true))
	var scroll := ScrollContainer.new()
	scroll.size_flags_vertical = Control.SIZE_EXPAND_FILL
	scroll.horizontal_scroll_mode = ScrollContainer.SCROLL_MODE_DISABLED
	scroll.follow_focus = true
	scroll.custom_minimum_size.y = 200   # the panel's own height (fitted to the window) gives it the rest
	box.add_child(scroll)
	_list = VBoxContainer.new()
	_list.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	_list.add_theme_constant_override("separation", 8)
	scroll.add_child(_list)
	_status = Kit.label("", "MenuValue", true)
	box.add_child(_status)
	var foot := HBoxContainer.new()
	var gap := Control.new()
	gap.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	foot.add_child(gap)
	foot.add_child(Kit.button("Back", func() -> void: stack.call("back"), "", 140.0))
	box.add_child(foot)
	_build()
	SaveManager.slots_changed.connect(_build)
	get_viewport().size_changed.connect(_fit)
	_fit.call_deferred()


func _fit() -> void:
	if is_instance_valid(_panel):
		Kit.fit_panel(_panel, PANEL_SIZE)


func first_focus() -> Control:
	return _first


func _ids() -> Array[String]:
	var out: Array[String] = []
	if mode == "save":
		out.append_array(SaveManager.manual_ids())
		out.append("quick")
		out.append_array(SaveManager.auto_ids())
	else:
		out.append("quick")
		out.append_array(SaveManager.auto_ids())
		out.append_array(SaveManager.manual_ids())
	return out


func _build() -> void:
	if not is_inside_tree():
		return
	var had_focus := ""
	var f := get_viewport().gui_get_focus_owner()
	for id: String in slot_buttons:
		if slot_buttons[id] == f:
			had_focus = id
	for c: Node in _list.get_children():
		_list.remove_child(c)
		c.queue_free()
	slot_buttons.clear()
	_first = null
	for id: String in _ids():
		_list.add_child(_card(id))
	if had_focus != "" and slot_buttons.has(had_focus):
		(slot_buttons[had_focus] as Control).grab_focus.call_deferred()


func _card(id: String) -> Control:
	var info: Dictionary = SaveManager.slot_info(id)
	var empty := info.is_empty()
	var damaged := info.has("damaged")
	var is_auto := id.begins_with("auto_")
	var card := PanelContainer.new()
	card.theme_type_variation = "MenuCard"
	var h := HBoxContainer.new()
	h.add_theme_constant_override("separation", 16)
	card.add_child(h)
	var pic := TextureRect.new()
	pic.custom_minimum_size = Vector2(192, 108)
	pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var tex: Texture2D = null
	if not empty:
		tex = _thumb(id)
	if tex:
		pic.texture = tex
	h.add_child(_framed(pic, empty or tex == null, "empty" if empty else ("no picture" if not damaged else "damaged")))
	var text := VBoxContainer.new()
	text.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	text.add_theme_constant_override("separation", 2)
	h.add_child(text)
	var title := HBoxContainer.new()
	title.add_theme_constant_override("separation", 10)
	title.add_child(Kit.label(str(SaveManager.slot_title(id)), "MenuHeading"))
	if is_auto:
		title.add_child(Kit.label("made by the game", "MenuTag"))
	if bool(info.get("from_bak", false)):
		title.add_child(Kit.label("main file damaged: the backup will load", "MenuTag"))
	text.add_child(title)
	if empty:
		text.add_child(Kit.label("Empty slot", "MenuDim"))
	elif damaged:
		text.add_child(Kit.label("This save and its backup can't be read.", "MenuDim"))
	else:
		text.add_child(Kit.label("%s  ·  %s" % [info.get("location", "?"), info.get("region_name", "")]))
		var line := "%s   ·   play time %s" % [info.get("saved_at", "?"), Kit.playtime_text(float(info.get("playtime_s", 0.0)))]
		if str(info.get("character_name", "")) != "":
			line += "   ·   " + str(info["character_name"])
		text.add_child(Kit.label(line, "MenuDim"))
	var btns := VBoxContainer.new()
	btns.add_theme_constant_override("separation", 6)
	btns.alignment = BoxContainer.ALIGNMENT_CENTER
	h.add_child(btns)
	var main: Button
	if mode == "save":
		main = Kit.button("Save here", _save.bind(id, empty), "", 170.0)
		main.disabled = is_auto
		if is_auto:
			main.tooltip_text = "Autosave slots are written by the game only."
	else:
		main = Kit.button("Load", _load.bind(id), "", 170.0)
		main.disabled = empty or damaged
	btns.add_child(main)
	slot_buttons[id] = main
	if not empty:
		btns.add_child(Kit.button("Delete", _delete.bind(id), "DangerButton", 170.0))
	if _first == null and not main.disabled:
		_first = main
	return card


func _framed(pic: TextureRect, show_word: bool, word: String) -> Control:
	var frame := PanelContainer.new()
	frame.theme_type_variation = "MenuRow"
	var stack_c := Control.new()
	stack_c.custom_minimum_size = pic.custom_minimum_size
	frame.add_child(stack_c)
	pic.set_anchors_preset(Control.PRESET_FULL_RECT)
	stack_c.add_child(pic)
	if show_word:
		var l := Kit.label(word, "MenuDim")
		l.set_anchors_preset(Control.PRESET_FULL_RECT)
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		l.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
		stack_c.add_child(l)
	return frame


## The slot's picture, read as a plain PNG image (never as a Godot resource from user://).
func _thumb(id: String) -> Texture2D:
	var p := str(SaveManager.thumb_path(id))
	if not FileAccess.file_exists(p):
		return null
	var img := Image.load_from_file(p)
	if img == null or img.is_empty():
		return null
	return ImageTexture.create_from_image(img)


func _save(id: String, empty: bool) -> void:
	if empty:
		_do_save(id)
		return
	var info: Dictionary = SaveManager.slot_info(id)
	stack.call("dialog", "Overwrite %s?" % SaveManager.slot_title(id),
		"It holds %s, saved %s (play time %s)." % [info.get("location", "?"), info.get("saved_at", "?"), Kit.playtime_text(float(info.get("playtime_s", 0.0)))],
		[["Overwrite", _do_save.bind(id), "DangerButton"], ["Cancel", Callable()]])


func _do_save(id: String) -> void:
	var ok: bool = SaveManager.save_slot(id, "quick" if id == "quick" else "manual")
	_status.text = ("Saved to %s." if ok else "Could not save to %s.") % SaveManager.slot_title(id)


func _load(id: String) -> void:
	var info: Dictionary = SaveManager.slot_info(id)
	stack.call("dialog", "Load %s?" % SaveManager.slot_title(id),
		"%s, saved %s. Anything since your last save that is not saved is lost." % [info.get("location", "?"), info.get("saved_at", "?")],
		[["Load", func() -> void: SaveManager.load_slot(id)], ["Cancel", Callable()]])


func _delete(id: String) -> void:
	stack.call("dialog", "Delete %s?" % SaveManager.slot_title(id), "The save, its backup and its picture are removed for good.",
		[["Delete", func() -> void:
			SaveManager.delete_slot(id)
			_status.text = "Deleted %s." % SaveManager.slot_title(id), "DangerButton"], ["Cancel", Callable()]])
