extends RefCounted
## Small shared helpers for the HUD widgets (hud-build, Oct 14, 2026).


## The HudRoot above a widget (it owns the tooltip), or null.
static func root_of(n: Node) -> Node:
	var p := n.get_parent()
	while p != null:
		if p.has_method("show_tooltip"):
			return p
		p = p.get_parent()
	return null


static func show_tip(n: Control, kind: String, id: String) -> void:
	var r := root_of(n)
	if r:
		r.call("show_tooltip", kind, id, n.get_global_rect(), n)


static func hide_tip(n: Control) -> void:
	var r := root_of(n)
	if r:
		r.call("hide_tooltip", n)


## "12" / "1.5" / "2m" for a countdown.
static func short_time(s: float) -> String:
	if s >= 60.0:
		return "%dm" % ceili(s / 60.0)
	if s >= 3.0:
		return "%d" % ceili(s)
	return "%.1f" % s


## A pie wedge covering `frac` (0..1) of the rect, starting at 12 o'clock and going clockwise (the cooldown sweep).
static func pie(ci: CanvasItem, rect: Rect2, frac: float, colour: Color) -> void:
	if frac <= 0.0:
		return
	if frac >= 0.999:
		ci.draw_rect(rect, colour, true)
		return
	var c := rect.get_center()
	var rad := rect.size.length()
	var pts := PackedVector2Array([c])
	var start := -PI * 0.5 + TAU * (1.0 - frac)
	var steps := maxi(int(frac * 48.0), 2)
	for i: int in steps + 1:
		var a := start + TAU * frac * float(i) / float(steps)
		pts.append(c + Vector2(cos(a), sin(a)) * rad)
	# clip the fan to the rect
	var clipped := Geometry2D.intersect_polygons(pts, PackedVector2Array([rect.position, Vector2(rect.end.x, rect.position.y), rect.end, Vector2(rect.position.x, rect.end.y)]))
	for poly: PackedVector2Array in clipped:
		if poly.size() >= 3:
			ci.draw_colored_polygon(poly, colour)
