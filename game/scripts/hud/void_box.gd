extends StyleBox
## The HUD's void glass frame (world-build, Oct 14, 2026; replaces the gold ornate frame, which stays in
## scripts/hud/ornate_box.gd). A rounded panel built from layers, outside in:
##   1. a soft coloured glow just outside the edge (the glass catching light)
##   2. a dark outer rim (separates the panel from the bright world)
##   3. the main rim (the colour the HUD shader drifts from violet to teal)
##   4. a thin inner highlight line
##   5. the glass itself: near-black; the HUD shader (shaders/ui/void_glass_ui.gdshader) paints the galaxy into it
##   6. a faint sheen across the top third (light from above)
## Every colour comes from data/hud/theme_tokens.json through themes/hud_theme.gd.

@export var bg: Color = Color(0.03, 0.025, 0.06, 0.9)
@export var rim_dark: Color = Color(0.02, 0.015, 0.04, 1.0)
@export var rim: Color = Color(0.36, 0.3, 0.62)
@export var rim_inner: Color = Color(0.5, 0.8, 0.9, 0.35)
@export var glow: Color = Color(0.4, 0.3, 0.9, 0.22)
@export var width: int = 2
@export var radius: int = 10
@export var glow_px: int = 6
@export var sheen: float = 0.03
@export var round_rim: bool = false        ## true: a circle (the minimap rim and portrait rings)
@export var nodes: bool = true             ## a small glowing crystal in each rounded corner (the dungeon's crystal nodes)
@export var node_color: Color = Color(0.45, 0.95, 1.0, 0.9)

var _cache: Dictionary = {}


func _box(key: String) -> StyleBoxFlat:
	if not _cache.has(key):
		var s := StyleBoxFlat.new()
		s.anti_aliasing = true
		s.anti_aliasing_size = 0.8
		s.corner_detail = 10
		_cache[key] = s
	return _cache[key]


func _draw(ci: RID, rect: Rect2) -> void:
	if round_rim:
		_draw_round(ci, rect)
		return
	var w := float(width)
	var r := float(radius)
	# 1 + 2: dark outer rim with the glow as its shadow
	var a := _box("outer")
	a.draw_center = false
	a.set_border_width_all(1)
	a.border_color = rim_dark
	a.set_corner_radius_all(int(r))
	a.shadow_color = glow
	a.shadow_size = glow_px
	a.draw(ci, rect)
	# 3: main rim
	var b := _box("rim")
	b.draw_center = false
	b.set_border_width_all(int(w))
	b.border_color = rim
	b.set_corner_radius_all(int(maxf(r - 1.0, 0.0)))
	b.draw(ci, rect.grow(-1.0))
	# 4: inner highlight
	var c := _box("inner")
	c.draw_center = false
	c.set_border_width_all(1)
	c.border_color = rim_inner
	c.set_corner_radius_all(int(maxf(r - 1.0 - w, 0.0)))
	c.draw(ci, rect.grow(-1.0 - w))
	# 5: the glass
	var d := _box("fill")
	d.draw_center = true
	d.set_border_width_all(0)
	d.bg_color = bg
	d.set_corner_radius_all(int(maxf(r - 2.0 - w, 0.0)))
	var inner := rect.grow(-2.0 - w)
	d.draw(ci, inner)
	# 6: sheen on the top third
	if sheen > 0.0 and inner.size.y > 6.0:
		var e := _box("sheen")
		e.draw_center = true
		e.bg_color = Color(0.75, 0.8, 1.0, sheen)
		var rr := int(maxf(r - 2.0 - w, 0.0))
		e.corner_radius_top_left = rr
		e.corner_radius_top_right = rr
		e.corner_radius_bottom_left = 0
		e.corner_radius_bottom_right = 0
		e.draw(ci, Rect2(inner.position, Vector2(inner.size.x, inner.size.y * 0.34)))
	# 7: crystal nodes sitting on the rim at each rounded corner
	if nodes and rect.size.x > 40.0 and rect.size.y > 30.0:
		var k := (r * 0.29) + 1.0          # where a corner's arc is at 45 degrees
		var nr := clampf(w + 1.0, 2.0, 3.5)
		for p: Vector2 in [rect.position + Vector2(k, k), Vector2(rect.end.x - k, rect.position.y + k),
				rect.end - Vector2(k, k), Vector2(rect.position.x + k, rect.end.y - k)]:
			RenderingServer.canvas_item_add_circle(ci, p, nr + 2.5, Color(node_color, node_color.a * 0.18))
			RenderingServer.canvas_item_add_circle(ci, p, nr + 1.0, rim_dark)
			RenderingServer.canvas_item_add_circle(ci, p, nr, node_color)
			RenderingServer.canvas_item_add_circle(ci, p + Vector2(-0.6, -0.6), nr * 0.4, Color(0.9, 1.0, 1.0, 0.85))


func _draw_round(ci: RID, rect: Rect2) -> void:
	# rings are drawn as lines, so the see-through glass in the middle never shows a ring colour through it
	var c := rect.get_center()
	var r := minf(rect.size.x, rect.size.y) * 0.5
	var w := float(width)
	RenderingServer.canvas_item_add_circle(ci, c, r - 1.5 - w, bg)
	for i: int in range(glow_px, 0, -1):
		_ring(ci, c, r + float(i) - 0.5, 1.2, Color(glow, glow.a * (1.0 - float(i) / float(glow_px + 1))))
	_ring(ci, c, r - 0.5, 1.2, rim_dark)
	_ring(ci, c, r - 1.0 - w * 0.5, w, rim)
	_ring(ci, c, r - 1.5 - w, 1.0, rim_inner)


func _ring(ci: RID, c: Vector2, r: float, w: float, col: Color) -> void:
	var n := clampi(int(r * 0.9), 24, 128)
	var pts := PackedVector2Array()
	for i: int in n + 1:
		var a := TAU * float(i) / float(n)
		pts.append(c + Vector2(cos(a), sin(a)) * r)
	RenderingServer.canvas_item_add_polyline(ci, pts, PackedColorArray([col]), w, true)
