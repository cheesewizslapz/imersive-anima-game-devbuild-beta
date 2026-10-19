extends StyleBox
## A 3-piece kit frame (charpolish, Oct 12, 2026): the plain frame as a 9-slice (corners and caps keep their pixels,
## the plain edges stretch) with each middle ornament drawn at its own native size on the edge centre, so no ornament
## ever stretches however wide or tall the panel is. Pieces are cut by tools/ui/split_kit.py.

var base: StyleBoxTexture
var ornaments: Array = []   ## [[Texture2D, "top" | "bottom" | "left" | "right"], ...]


static func make(piece: String, corner: Array, content: Array, mod: Color = Color.WHITE) -> StyleBox:
	var f := (load("res://scripts/character/kit_frame.gd") as GDScript).new() as StyleBox
	var b := StyleBoxTexture.new()
	b.texture = load("res://assets/ui/kit_b/%s_flat_ui.png" % piece) as Texture2D
	b.texture_margin_left = corner[0]
	b.texture_margin_top = corner[1]
	b.texture_margin_right = corner[2]
	b.texture_margin_bottom = corner[3]
	b.modulate_color = mod
	f.set("base", b)
	for side: String in ["top", "bottom", "left", "right"]:
		var p := "res://assets/ui/kit_b/%s_orn_%s.png" % [piece, side]
		if ResourceLoader.exists(p):
			(f.get("ornaments") as Array).append([load(p) as Texture2D, side])
	f.set_content_margin(SIDE_LEFT, content[0])
	f.set_content_margin(SIDE_TOP, content[1])
	f.set_content_margin(SIDE_RIGHT, content[2])
	f.set_content_margin(SIDE_BOTTOM, content[3])
	return f


func _draw(to_canvas_item: RID, rect: Rect2) -> void:
	base.draw(to_canvas_item, rect)
	for o: Array in ornaments:
		var t: Texture2D = o[0]
		var sz := t.get_size()
		var pos := rect.position
		match str(o[1]):
			"top":
				pos += Vector2((rect.size.x - sz.x) * 0.5, 0.0)
			"bottom":
				pos += Vector2((rect.size.x - sz.x) * 0.5, rect.size.y - sz.y)
			"left":
				pos += Vector2(0.0, (rect.size.y - sz.y) * 0.5)
			"right":
				pos += Vector2(rect.size.x - sz.x, (rect.size.y - sz.y) * 0.5)
		t.draw(to_canvas_item, pos.round(), base.modulate_color)


func _get_draw_rect(rect: Rect2) -> Rect2:
	return rect
