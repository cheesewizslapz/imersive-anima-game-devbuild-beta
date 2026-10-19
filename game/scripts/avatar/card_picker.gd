extends CanvasLayer
## The character picker (avatar helper, Oct 11, 2026): every character's card picture side by side; click one
## (or press its number) to become that character. Esc or E closes it. Opened by the card station.

var controller: Node
var _player: Node


func _ready() -> void:
	name = "character_picker"
	layer = 20
	process_mode = Node.PROCESS_MODE_ALWAYS
	_player = controller.get("player") if controller else null
	if _player:
		_player.set("controls_enabled", false)
		if _player.has_method("release_mouse_buttons"):
			_player.call("release_mouse_buttons")
	var dim := ColorRect.new()
	dim.color = Color(0.02, 0.03, 0.05, 0.72)
	dim.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(dim)
	var box := VBoxContainer.new()
	box.set_anchors_preset(Control.PRESET_CENTER)
	box.alignment = BoxContainer.ALIGNMENT_CENTER
	add_child(box)
	var title := Label.new()
	title.text = "CHOOSE YOUR CHARACTER   (click a card or press its number; Esc closes)"
	title.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	title.add_theme_font_size_override("font_size", 22)
	box.add_child(title)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 28)
	row.alignment = BoxContainer.ALIGNMENT_CENTER
	box.add_child(row)
	var ids: Array = controller.get("ids") if controller else []
	var recs: Dictionary = controller.get("records") if controller else {}
	for i: int in ids.size():
		var id: String = ids[i]
		var rec: Dictionary = recs[id]
		var col := VBoxContainer.new()
		row.add_child(col)
		var b := TextureButton.new()
		b.name = "card_" + id
		var card := str(rec.get("card", ""))
		if ResourceLoader.exists(card):
			b.texture_normal = load(card)
		b.ignore_texture_size = true
		b.stretch_mode = TextureButton.STRETCH_KEEP_ASPECT_CENTERED
		b.custom_minimum_size = Vector2(300, 450)
		b.pressed.connect(choose.bind(id))
		if id == str(controller.get("current_id")):
			b.modulate = Color(1.15, 1.15, 1.0)
		col.add_child(b)
		var l := Label.new()
		l.text = "%d  %s\n%s%s" % [i + 1, rec.get("name", id), rec.get("title", ""), "   (now)" if id == str(controller.get("current_id")) else ""]
		l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		col.add_child(l)
	box.position = -box.get_combined_minimum_size() * 0.5


func choose(id: String) -> void:
	if controller and id != str(controller.get("current_id")):
		controller.call("switch_to", id)
	close()


func close() -> void:
	if _player:
		_player.set("controls_enabled", true)
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var k := (event as InputEventKey).keycode
		var ids: Array = controller.get("ids") if controller else []
		if k >= KEY_1 and k <= KEY_9 and k - KEY_1 < ids.size():
			choose(ids[k - KEY_1])
		elif k == KEY_ESCAPE or event.is_action("use"):
			close()
		get_viewport().set_input_as_handled()
