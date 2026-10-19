extends "res://scripts/avatar/picker_grid.gd"
## The picker grid as the body chooser (charscreen, Oct 12, 2026).
##  mode "station": E at the garage's card station. Picking a card swaps the body as before (the active character
##    wears it); a "Character screen" button in the filter line opens the Character screen.
##  mode "choose": opened by the Character screen (Roster tab, new character or change body). Picking emits
##    `picked(id)` and closes; nothing on the player changes here. It sits above the menu layer.

signal picked(id: String)

const Style := preload("res://scripts/character/character_screen_style.gd")

var mode: String = "station"
var _controls_before: bool = true


func _ready() -> void:
	var p: Node = controller.get("player") if controller else null
	_controls_before = bool(p.get("controls_enabled")) if p else true
	super._ready()
	if mode == "choose":
		layer = Style.CHOOSER_LAYER
		for l: Node in find_children("*", "Label", true, false):
			if (l as Label).text == "CHOOSE YOUR CHARACTER":
				(l as Label).text = Style.CHOOSER_TITLE
		return
	var bar: Node = (_filter_buttons["all"] as Button).get_parent()
	var b := Button.new()
	b.name = "open_character_screen"
	b.text = Style.CHOOSER_SCREEN_BUTTON % _key_text()
	b.focus_mode = Control.FOCUS_NONE
	b.pressed.connect(open_character_screen)
	bar.add_child(b)
	bar.move_child(b, _filter_buttons.size())


func _key_text() -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", "character_screen")) if kb else "I"


func open_character_screen() -> void:
	name = "character_picker_closing"   # the screen opens only when no picker is up
	close()
	var roster := get_node_or_null(^"/root/CharacterRoster")
	if roster:
		roster.call_deferred("open_screen")


func choose(id: String) -> void:
	if is_turntable_only(id):   # merge v3.4: look only
		_show_details(id)
		return
	if mode == "choose":
		picked.emit(id)
		close()
		return
	super.choose(id)


func close() -> void:
	if mode == "choose":
		if _player:
			_player.set("controls_enabled", _controls_before)
		queue_free()
		return
	super.close()
