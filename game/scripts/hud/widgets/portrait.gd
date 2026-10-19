extends Control
## A round portrait (hud-build, Oct 14, 2026): a gold ring (the theme's "ring" frame), the unit's picture or its
## first letter inside, and a small level badge. Elite and boss units get a brighter, thicker ring (more ornament =
## more important). Static pictures only (no live 3D portrait: that would render the world a second time).

var px: float = 64.0
var tex: Texture2D
var letter: String = "?"
var level: int = 1
var rank: String = "normal"
var dead: bool = false
var reaction: String = "friendly"


func _init() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE


func _get_minimum_size() -> Vector2:
	return Vector2(px, px)


func set_from(u: Dictionary) -> void:
	letter = str(u.get("name", "?")).left(1).to_upper()
	level = int(u.get("level", 1))
	rank = str(u.get("rank", "normal"))
	dead = bool(u.get("dead", false))
	reaction = str(u.get("reaction", "friendly"))
	var p := str(u.get("portrait", ""))
	tex = load(p) as Texture2D if p != "" and ResourceLoader.exists(p) else null
	queue_redraw()


func _draw() -> void:
	var r := Rect2(Vector2.ZERO, Vector2(px, px))
	var c := r.get_center()
	var rad := px * 0.5
	if rank != "normal":
		draw_circle(c, rad + 3.0, get_theme_color("border_gold_bright", "HudColors"))
	draw_style_box(get_theme_stylebox("ring", "HudParts"), r)
	var inner := rad - 6.0
	if tex:
		var ir := Rect2(c - Vector2(inner, inner) * 0.8, Vector2(inner, inner) * 1.6)
		draw_texture_rect(tex, ir, false, Color(0.45, 0.45, 0.45) if dead else Color.WHITE)
	else:
		var f := get_theme_font("font", "HudTitle")
		var fs := int(px * 0.42)
		var col := get_theme_color(reaction, "HudColors")
		draw_string(f, Vector2(0, c.y + fs * 0.36), letter, HORIZONTAL_ALIGNMENT_CENTER, px, fs, col)
	# level badge: a small dark disc with a gold rim, bottom-left
	var bc := Vector2(px * 0.16, px * 0.84)
	var br := px * 0.18
	draw_circle(bc, br, get_theme_color("border_gold", "HudColors"))
	draw_circle(bc, br - 2.0, get_theme_color("panel_inner", "HudColors"))
	var bf := get_theme_font("font", "HudNumber")
	var bfs := int(br * 1.05)
	var txt := "!!" if rank == "boss" else str(level)
	draw_string(bf, Vector2(bc.x - br, bc.y + bfs * 0.36), txt, HORIZONTAL_ALIGNMENT_CENTER, br * 2.0, bfs,
		get_theme_color("health_low" if rank == "boss" else "title_gold", "HudColors"))
	if dead:
		draw_string(get_theme_font("font", "HudTitle"), Vector2(0, c.y + 6), "DEAD", HORIZONTAL_ALIGNMENT_CENTER, px, int(px * 0.22),
			get_theme_color("health_low", "HudColors"))
