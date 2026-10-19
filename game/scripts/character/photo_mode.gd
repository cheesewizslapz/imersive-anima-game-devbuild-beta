extends Control
## Photo mode on the Character screen (charscreen, Oct 12, 2026; Look tab, "Photo mode"). The screen's panels hide;
## the stage stays: drag to orbit and wheel to zoom (the turntable), freeze the pose or pick a clip, 6 colour filters,
## brightness, 4 frame overlays and a background blur (depth of field). "Save photo" hides this bar for that frame
## and saves to the Game Photos library (tags type:photo, source:photo-mode). Esc or "Done" leaves photo mode.

signal finished

const Style := preload("res://scripts/character/character_screen_style.gd")
const FILTER := preload("res://scripts/character/photo_filter.gdshader")
const BLUR := preload("res://scripts/character/photo_blur.gdshader")

var screen: Control
var view: Control
var filter: int = 0
var frame: int = 0
var blur_on: bool = false
var frozen: bool = false
var brightness: float = 1.0
var ui_hidden_at_capture: bool = false
var last_saved: String = ""
var _filter_rect: ColorRect
var _blur_rect: ColorRect
var _frame_root: Control
var _bar: PanelContainer


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	process_mode = Node.PROCESS_MODE_ALWAYS
	# the blur goes in the screen right under the stage, so only the backdrop softens
	_blur_rect = ColorRect.new()
	_blur_rect.name = "photo_blur"
	_blur_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_blur_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var bm := ShaderMaterial.new()
	bm.shader = BLUR
	bm.set_shader_parameter("amount", Style.PHOTO_BLUR)
	_blur_rect.material = bm
	_blur_rect.visible = false
	screen.add_child(_blur_rect)
	screen.move_child(_blur_rect, view.get_index())
	_filter_rect = ColorRect.new()
	_filter_rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	_filter_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var fm := ShaderMaterial.new()
	fm.shader = FILTER
	_filter_rect.material = fm
	add_child(_filter_rect)
	_frame_root = Control.new()
	_frame_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_frame_root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(_frame_root)
	_build_bar()
	set_filter(0)
	set_frame(0)


func _build_bar() -> void:
	_bar = PanelContainer.new()
	_bar.theme_type_variation = "CharBar"
	_bar.anchor_left = 0.5
	_bar.anchor_right = 0.5
	_bar.anchor_top = 1.0
	_bar.anchor_bottom = 1.0
	_bar.offset_left = -Style.PHOTO_BAR_W * 0.5
	_bar.offset_right = Style.PHOTO_BAR_W * 0.5
	_bar.offset_top = -96
	_bar.offset_bottom = -14
	add_child(_bar)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 8)
	_bar.add_child(row)
	var f := OptionButton.new()
	f.name = "filter"
	for x: Array in Style.PHOTO_FILTERS:
		f.add_item(str(x[0]))
	f.item_selected.connect(set_filter)
	row.add_child(f)
	var fr := OptionButton.new()
	fr.name = "frame"
	for x: String in Style.PHOTO_FRAMES:
		fr.add_item(x)
	fr.item_selected.connect(set_frame)
	row.add_child(fr)
	var br := HSlider.new()
	br.name = "brightness"
	br.min_value = 0.6
	br.max_value = 1.5
	br.step = 0.01
	br.value = 1.0
	br.custom_minimum_size.x = 120
	br.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	br.tooltip_text = "Brightness"
	br.value_changed.connect(set_brightness)
	row.add_child(br)
	var bl := CheckButton.new()
	bl.text = "Blur"
	bl.toggled.connect(set_blur)
	row.add_child(bl)
	var fz := CheckButton.new()
	fz.text = "Freeze"
	fz.toggled.connect(set_frozen)
	row.add_child(fz)
	var sv := Button.new()
	sv.name = "save"
	sv.text = "Save photo"
	sv.pressed.connect(capture)
	row.add_child(sv)
	var dn := Button.new()
	dn.text = "Done"
	dn.pressed.connect(leave)
	row.add_child(dn)


func set_filter(i: int) -> void:
	filter = clampi(i, 0, Style.PHOTO_FILTERS.size() - 1)
	var x: Array = Style.PHOTO_FILTERS[filter]
	var m := _filter_rect.material as ShaderMaterial
	m.set_shader_parameter("tint", x[1])
	m.set_shader_parameter("saturation", x[2])
	m.set_shader_parameter("contrast", x[3])
	m.set_shader_parameter("sepia", x[4])
	m.set_shader_parameter("brightness", brightness)
	_filter_rect.visible = filter != 0 or not is_equal_approx(brightness, 1.0)


func set_brightness(v: float) -> void:
	brightness = v
	set_filter(filter)


func set_blur(on: bool) -> void:
	blur_on = on
	_blur_rect.visible = on


## Freezes the pose where it is (or lets it play again).
func set_frozen(on: bool) -> void:
	frozen = on
	var av: Node = view.get("avatar")
	var ap: AnimationPlayer = av.get("anim") if av else null
	if ap:
		ap.speed_scale = 0.0 if on else 1.0


func set_frame(i: int) -> void:
	frame = clampi(i, 0, Style.PHOTO_FRAMES.size() - 1)
	for c: Node in _frame_root.get_children():
		c.queue_free()
	match frame:
		1, 2:
			var n := NinePatchRect.new()
			n.texture = load(Style.PHOTO_FRAME_TEX[frame]) as Texture2D
			var mg: int = Style.PHOTO_FRAME_MARGIN[frame]
			n.patch_margin_left = mg
			n.patch_margin_right = mg
			n.patch_margin_top = mg
			n.patch_margin_bottom = mg
			n.draw_center = false
			n.set_anchors_preset(Control.PRESET_FULL_RECT)
			n.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_frame_root.add_child(n)
		3:
			for top: bool in [true, false]:
				var d := TextureRect.new()
				d.texture = load(Style.PHOTO_FRAME_TEX[3]) as Texture2D
				d.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
				d.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
				d.anchor_right = 1.0
				d.anchor_top = 0.0 if top else 1.0
				d.anchor_bottom = 0.0 if top else 1.0
				d.offset_top = 12 if top else -70
				d.offset_bottom = 70 if top else -12
				d.mouse_filter = Control.MOUSE_FILTER_IGNORE
				_frame_root.add_child(d)
		4:
			var v := TextureRect.new()
			var g := Gradient.new()
			g.colors = PackedColorArray([Color(0, 0, 0, 0), Style.PHOTO_VIGNETTE])
			g.offsets = PackedFloat32Array([0.55, 1.0])
			var t := GradientTexture2D.new()
			t.gradient = g
			t.fill = GradientTexture2D.FILL_RADIAL
			t.fill_from = Vector2(0.5, 0.5)
			t.fill_to = Vector2(1.0, 1.0)
			v.texture = t
			v.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
			v.set_anchors_preset(Control.PRESET_FULL_RECT)
			v.mouse_filter = Control.MOUSE_FILTER_IGNORE
			_frame_root.add_child(v)


## Saves the photo: this bar hides for the frame. Headless runs have no frame to read: a stand-in picture of the
## same size is saved instead (so the file path is still tested). Returns the PNG path.
func capture() -> String:
	_bar.visible = false
	ui_hidden_at_capture = not _bar.visible and not screen.call("panels_visible")
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame   # no frames are drawn headless
	else:
		await RenderingServer.frame_post_draw
	var img: Image = null
	if DisplayServer.get_name() != "headless":
		img = get_viewport().get_texture().get_image()
	if img == null or img.is_empty():
		img = Image.create(320, 180, false, Image.FORMAT_RGB8)
		img.fill(Color(0.5, 0.5, 0.5))
	_bar.visible = true
	var gp := get_node_or_null(^"/root/GamePhotos")
	last_saved = str(gp.call("save_photo", img, true, "photo-mode")) if gp else ""
	return last_saved


func leave() -> void:
	set_frozen(false)
	if is_instance_valid(_blur_rect):
		_blur_rect.queue_free()
	finished.emit()
	queue_free()


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("ui_cancel"):
		leave()
		get_viewport().set_input_as_handled()
