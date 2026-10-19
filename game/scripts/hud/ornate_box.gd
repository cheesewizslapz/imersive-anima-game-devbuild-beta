extends StyleBox
## The HUD's ornate frame (hud-build, Oct 14, 2026): a dark panel with a gold rim, a thin dark line and a faint
## gold line inside it, and small gold diamonds on the corners (and optionally one on the top edge). Drawn from
## numbers, so it stays sharp at any size and any screen. Every colour comes from data/hud/theme_tokens.json
## through themes/hud_theme.gd; nothing here picks a colour of its own.

@export var bg: Color = Color(0.05, 0.04, 0.03, 0.9)
@export var border: Color = Color(0.77, 0.6, 0.27)
@export var border_bright: Color = Color(0.95, 0.83, 0.51)
@export var dark: Color = Color(0.23, 0.16, 0.07)
@export var ornament: Color = Color(0.91, 0.77, 0.42)
@export var width: int = 2
@export var ornament_px: float = 7.0
@export var corners: bool = true
@export var top_gem: bool = false
@export var round_rim: bool = false        ## true: a circle (the minimap rim and portrait rings)


func _draw(ci: RID, rect: Rect2) -> void:
	var rs := RenderingServer
	if round_rim:
		var c := rect.get_center()
		var r := minf(rect.size.x, rect.size.y) * 0.5
		rs.canvas_item_add_circle(ci, c, r, border)
		rs.canvas_item_add_circle(ci, c, r - float(width), dark)
		rs.canvas_item_add_circle(ci, c, r - float(width) - 1.0, Color(border_bright, 0.55))
		rs.canvas_item_add_circle(ci, c, r - float(width) - 2.0, bg)
		return
	var w := float(width)
	rs.canvas_item_add_rect(ci, rect, bg)
	# a soft lighter band along the top: reads as a bevel
	rs.canvas_item_add_rect(ci, Rect2(rect.position + Vector2(w, w), Vector2(rect.size.x - 2.0 * w, rect.size.y * 0.3)), Color(1, 1, 1, 0.025))
	_rim(ci, rect, w, border)
	_rim(ci, rect.grow(-w), 1.0, dark)
	_rim(ci, rect.grow(-w - 1.0), 1.0, Color(border_bright, 0.3))
	# a bright line on the top edge of the rim (light from above)
	rs.canvas_item_add_rect(ci, Rect2(rect.position + Vector2(ornament_px, 0), Vector2(maxf(rect.size.x - 2.0 * ornament_px, 0.0), 1.0)), Color(border_bright, 0.8))
	if corners:
		for p: Vector2 in [rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]:
			_diamond(ci, p, ornament_px)
	if top_gem:
		_diamond(ci, Vector2(rect.get_center().x, rect.position.y), ornament_px * 1.15)


func _rim(ci: RID, r: Rect2, w: float, c: Color) -> void:
	var rs := RenderingServer
	rs.canvas_item_add_rect(ci, Rect2(r.position, Vector2(r.size.x, w)), c)
	rs.canvas_item_add_rect(ci, Rect2(Vector2(r.position.x, r.end.y - w), Vector2(r.size.x, w)), c)
	rs.canvas_item_add_rect(ci, Rect2(r.position, Vector2(w, r.size.y)), c)
	rs.canvas_item_add_rect(ci, Rect2(Vector2(r.end.x - w, r.position.y), Vector2(w, r.size.y)), c)


func _diamond(ci: RID, c: Vector2, s: float) -> void:
	var pts := PackedVector2Array([c + Vector2(0, -s), c + Vector2(s, 0), c + Vector2(0, s), c + Vector2(-s, 0)])
	RenderingServer.canvas_item_add_polygon(ci, pts, PackedColorArray([dark]))
	var s2 := s - 1.5
	var pts2 := PackedVector2Array([c + Vector2(0, -s2), c + Vector2(s2, 0), c + Vector2(0, s2), c + Vector2(-s2, 0)])
	RenderingServer.canvas_item_add_polygon(ci, pts2, PackedColorArray([ornament]))
	var s3 := s2 * 0.4
	var pts3 := PackedVector2Array([c + Vector2(0, -s3), c + Vector2(s3, 0), c + Vector2(0, s3), c + Vector2(-s3, 0)])
	RenderingServer.canvas_item_add_polygon(ci, pts3, PackedColorArray([Color(border_bright.lightened(0.3), 1.0)]))
