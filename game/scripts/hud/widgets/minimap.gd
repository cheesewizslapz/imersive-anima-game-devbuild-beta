extends Control
## The round minimap (hud-build, Oct 14, 2026): a pre-made top-down map picture (the region's map from data/map),
## cut to a circle by a small shader, north up, with the player arrow in the middle, a gold ring, the zone name
## above, a clock below and four side buttons (zoom in, zoom out, world map, tracking). No second 3D render: the map
## is a picture, so it costs almost nothing. Reads UiState.minimap: image, map_px, map_size_m, origin [x, z],
## player [x, z], heading_deg, zone.
## build-1-40 B2 (2026-10-20, PROVISIONAL): objective pins from UiState.minimap.pins ([{x, z, kind, title}], written by
## the game bridge from Interaction.objective_pins). A pin inside the circle is a gold diamond ("objective") or a gold
## ring with a dot ("turn_in"), outlined in ink so shape and colour both read; a pin beyond the edge sits on the rim
## as a small arrow pointing its way.

const MAP_PX := 200.0
const SHADER := """shader_type canvas_item;
uniform sampler2D map_tex : filter_linear_mipmap, repeat_disable;
uniform vec2 center_uv = vec2(0.5);
uniform float span = 0.07;
uniform vec4 empty_col : source_color = vec4(0.05, 0.04, 0.03, 1.0);
void fragment() {
	vec2 d = UV - vec2(0.5);
	float r = length(d);
	vec2 uv = center_uv + d * span;
	vec4 c = texture(map_tex, uv);
	if (uv.x < 0.0 || uv.y < 0.0 || uv.x > 1.0 || uv.y > 1.0) { c = empty_col; }
	float inside = 1.0 - smoothstep(0.485, 0.5, r);
	float vignette = mix(1.0, 0.72, smoothstep(0.25, 0.5, r));
	COLOR = vec4(c.rgb * vignette, inside);
}
"""
const ZOOMS: Array[float] = [150.0, 250.0, 400.0, 700.0]

static var _tex_cache: Dictionary = {}

var _map: ColorRect
var _mat: ShaderMaterial
var _zone: Label
var _clock: Label
var _zoom_i: int = 1
var _arrow: Control


func _ready() -> void:
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	custom_minimum_size = Vector2(MAP_PX + 44.0, MAP_PX + 64.0)
	var zp := PanelContainer.new()
	zp.theme_type_variation = "HudPanelPlain"
	zp.position = Vector2(22, 0)
	zp.custom_minimum_size = Vector2(MAP_PX, 26)
	zp.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(zp)
	_zone = Label.new()
	_zone.theme_type_variation = "HudTitle"
	_zone.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_zone.clip_text = true
	zp.add_child(_zone)
	_map = ColorRect.new()
	_map.position = Vector2(22, 34)
	_map.size = Vector2(MAP_PX, MAP_PX)
	_map.mouse_filter = Control.MOUSE_FILTER_IGNORE
	var sh := Shader.new()
	sh.code = SHADER
	_mat = ShaderMaterial.new()
	_mat.shader = sh
	_map.material = _mat
	add_child(_map)
	_arrow = Control.new()
	_arrow.position = _map.position
	_arrow.size = _map.size
	_arrow.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_arrow.draw.connect(_draw_ring)
	add_child(_arrow)
	_clock = Label.new()
	_clock.theme_type_variation = "HudNumber"
	_clock.position = Vector2(22 + MAP_PX * 0.5 - 40, 34 + MAP_PX - 6)
	_clock.size = Vector2(80, 20)
	_clock.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	add_child(_clock)
	var c := _map.position + _map.size * 0.5
	var rad := MAP_PX * 0.5 + 8.0
	var specs: Array = [["+", -50.0, func() -> void: _zoom(-1)], ["-", -20.0, func() -> void: _zoom(1)],
		["M", 200.0, func() -> void: UiActions.request_open("map")], ["T", 230.0, func() -> void: UiActions.request_open("tracking")]]
	for sp: Array in specs:
		var b := Button.new()
		b.text = str(sp[0])
		b.theme_type_variation = "HudMicro"
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(26, 26)
		b.size = Vector2(26, 26)
		var ang := deg_to_rad(float(sp[1]))
		b.position = c + Vector2(cos(ang), sin(ang)) * rad - Vector2(13, 13)
		b.pressed.connect(sp[2])
		b.tooltip_text = {"+": "Zoom in", "-": "Zoom out", "M": "World map", "T": "Tracking"}.get(str(sp[0]), "")
		add_child(b)
	UiState.minimap_changed.connect(refresh)
	var t := Timer.new()
	t.wait_time = 10.0
	t.autostart = true
	t.timeout.connect(_update_clock)
	add_child(t)
	_update_clock()
	refresh()


func _zoom(step: int) -> void:
	_zoom_i = clampi(_zoom_i + step, 0, ZOOMS.size() - 1)
	refresh()


func _update_clock() -> void:
	var tm := Time.get_time_dict_from_system()
	_clock.text = "%02d:%02d" % [int(tm["hour"]), int(tm["minute"])]


static func load_map(path: String) -> Texture2D:
	if path == "":
		return null
	if _tex_cache.has(path):
		return _tex_cache[path]
	var tex: Texture2D = null
	if ResourceLoader.exists(path):
		tex = load(path) as Texture2D
	elif FileAccess.file_exists(path):
		var img := Image.load_from_file(ProjectSettings.globalize_path(path))
		if img:
			img.generate_mipmaps()
			tex = ImageTexture.create_from_image(img)
	_tex_cache[path] = tex
	return tex


func refresh() -> void:
	var m: Dictionary = UiState.minimap
	_zone.text = str(m.get("zone", "Unknown lands"))
	var tex := load_map(str(m.get("image", "")))
	_mat.set_shader_parameter("map_tex", tex)
	_mat.set_shader_parameter("empty_col", get_theme_color("panel_inner", "HudColors"))
	var size_m := maxf(float(m.get("map_size_m", 1024.0)), 1.0)
	var origin: Array = m.get("origin", [0.0, 0.0])
	var pl: Array = m.get("player", [0.0, 0.0])
	if origin.size() == 2 and pl.size() == 2:
		var uv := Vector2((float(pl[0]) - float(origin[0])) / size_m, (float(pl[1]) - float(origin[1])) / size_m)
		_mat.set_shader_parameter("center_uv", uv)
	_mat.set_shader_parameter("span", ZOOMS[_zoom_i] / size_m)
	_map.visible = tex != null
	_arrow.queue_redraw()


func _draw_ring() -> void:
	var s := _arrow.size
	var c := s * 0.5
	if not _map.visible:
		_arrow.draw_circle(c, s.x * 0.5, get_theme_color("panel_inner", "HudColors"))
		_arrow.draw_string(get_theme_font("font", "HudDim"), Vector2(0, c.y), "No map here", HORIZONTAL_ALIGNMENT_CENTER, s.x, 13, get_theme_color("text_dim", "HudColors"))
	# the gold ring: a thick rim, a dark line inside it, studs at N / E / S / W
	var gold := get_theme_color("map_ring", "HudColors")
	var bright := get_theme_color("border_gold_bright", "HudColors")
	var dark := get_theme_color("border_dark", "HudColors")
	var r := s.x * 0.5
	_arrow.draw_arc(c, r + 3.0, 0.0, TAU, 96, gold, 7.0, true)
	_arrow.draw_arc(c, r - 0.5, 0.0, TAU, 96, dark, 1.5, true)
	_arrow.draw_arc(c, r + 6.5, 0.0, TAU, 96, Color(bright, 0.7), 1.0, true)
	for i: int in 4:
		var a := TAU * float(i) / 4.0 - PI * 0.5
		var p := c + Vector2(cos(a), sin(a)) * (r + 3.0)
		_arrow.draw_circle(p, 5.0, dark)
		_arrow.draw_circle(p, 3.5, bright)
	_arrow.draw_string(get_theme_font("font", "HudKey"), c + Vector2(-6, -r + 16), "N", HORIZONTAL_ALIGNMENT_LEFT, -1, 12, bright)
	_draw_pins(c, r)
	# the player arrow
	var h := deg_to_rad(float(UiState.minimap.get("heading_deg", 0.0)))
	var fwd := Vector2(sin(h), -cos(h))
	var side := Vector2(-fwd.y, fwd.x)
	var pts := PackedVector2Array([c + fwd * 10.0, c - fwd * 7.0 + side * 7.0, c - fwd * 3.0, c - fwd * 7.0 - side * 7.0])
	_arrow.draw_colored_polygon(pts, Color.BLACK)
	var pts2 := PackedVector2Array([c + fwd * 8.0, c - fwd * 5.5 + side * 5.5, c - fwd * 2.0, c - fwd * 5.5 - side * 5.5])
	_arrow.draw_colored_polygon(pts2, bright)


## B2: where each objective pin sits on the minimap drawing: [{p: Vector2 (in the map square), edge: bool, kind,
## title}]. Empty without a player position or a map frame.
func pin_points() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var m: Dictionary = UiState.minimap
	var pins: Variant = m.get("pins", [])
	var origin: Array = m.get("origin", [])
	var pl: Array = m.get("player", [])
	if not (pins is Array) or origin.size() != 2 or pl.size() != 2:
		return out
	var size_m := maxf(float(m.get("map_size_m", 1024.0)), 1.0)
	var span := ZOOMS[_zoom_i] / size_m
	var r := MAP_PX * 0.5
	var c := Vector2(r, r)
	for v: Variant in pins:
		if not (v is Dictionary):
			continue
		var pin: Dictionary = v
		# the shader shows uv = center_uv + (UV - 0.5) * span, so a world offset d (in uv) sits at d / span of the square
		var d := Vector2(float(pin.get("x", 0.0)) - float(pl[0]), float(pin.get("z", 0.0)) - float(pl[1])) / size_m / span * MAP_PX
		var edge := d.length() > r - 9.0
		if edge:
			d = d.normalized() * (r - 9.0)
		out.append({"p": c + d, "edge": edge, "kind": str(pin.get("kind", "objective")), "title": str(pin.get("title", ""))})
	return out


func _draw_pins(c: Vector2, r: float) -> void:
	# a "quest_marker" token when the HUD look has one; else an opaque quest gold (the void rim colours are see-through)
	var gold := Color(1.0, 0.83, 0.42)
	if has_theme_color("quest_marker", "HudColors"):
		gold = get_theme_color("quest_marker", "HudColors")
	var ink := Color(0.05, 0.04, 0.03)
	for pp: Dictionary in pin_points():
		var p: Vector2 = pp["p"]
		if str(pp["kind"]) == "offer":   # 2026-10-23: someone with work for you, shown only when near (no rim arrows)
			if not bool(pp["edge"]):
				_arrow.draw_circle(p, 7.5, ink)
				_arrow.draw_circle(p, 6.0, gold)
				_arrow.draw_line(p + Vector2(0, -3.8), p + Vector2(0, 1.2), ink, 2.0)
				_arrow.draw_circle(p + Vector2(0, 3.4), 1.1, ink)
			continue
		if bool(pp["edge"]):
			var out_dir := (p - c).normalized()
			var side := Vector2(-out_dir.y, out_dir.x)
			var tip := p + out_dir * 6.0
			var tri := PackedVector2Array([tip, p - out_dir * 3.0 + side * 5.0, p - out_dir * 3.0 - side * 5.0])
			_arrow.draw_colored_polygon(PackedVector2Array([tip + out_dir * 1.5, tri[1] + (tri[1] - p).normalized() * 1.5, tri[2] + (tri[2] - p).normalized() * 1.5]), ink)
			_arrow.draw_colored_polygon(tri, gold)
		elif str(pp["kind"]) == "turn_in":
			_arrow.draw_circle(p, 7.0, ink)
			_arrow.draw_arc(p, 5.0, 0.0, TAU, 20, gold, 2.5, true)
			_arrow.draw_circle(p, 1.8, gold)
		else:
			var g := 7.0
			_arrow.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -g - 1.5), p + Vector2(g + 1.5, 0), p + Vector2(0, g + 1.5), p + Vector2(-g - 1.5, 0)]), ink)
			_arrow.draw_colored_polygon(PackedVector2Array([p + Vector2(0, -g), p + Vector2(g, 0), p + Vector2(0, g), p + Vector2(-g, 0)]), gold)
			_arrow.draw_line(p + Vector2(0, -3.5), p + Vector2(0, 1.0), ink, 1.6)
			_arrow.draw_circle(p + Vector2(0, 3.0), 0.9, ink)
