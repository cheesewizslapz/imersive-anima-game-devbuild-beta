extends CanvasLayer
## The loading screen (start, Oct 12, 2026; void glass + Echo, world-build, Oct 14 evening). The Loader
## (scripts/ui/loader.gd) owns one and drives it; nothing else should.
## Look: the HUD's void glass (Tyler: "the loading screen needs this hud sweep"): a galaxy across the whole screen,
## the picture in a rounded glass frame on the left (data/ui/loading_art.json, a new one every few seconds with a
## cross-fade), and on the right where it is going, a tip (data/ui/tips.json, shuffled) and the real progress bar.
## Echo (Tyler: "add echoes 3d model ... that moves around and grabs the screen") drifts around while it loads,
## watching the bar, its shards orbiting faster as the real progress rises; its eyes go curious, thinking, then excited.
## When the Loader takes the screen away, Echo grabs it: wind-up, lunge to the centre, and the screen is pulled
## into a void swirl (shaders/ui/void_swirl.gdshader) and the world unwinds out of it
## (research/2026-10-14-void-swirl-loading-screen.md). With Settings > "Reduce motion" on, nothing spins or zooms:
## the screen darkens into the void and the world fades back in.
##   setup({"title", "caption", "lore"})   fills the words (empty title = the game's name)
##   set_progress(v)                       0..1; the bar eases to it (never more than the Loader says)
##   fade_to(alpha, seconds) -> float      the fade (or, going out, the grab); returns how long it takes

const EchoActor := preload("res://scripts/ui/echo_actor.gd")
const SWIRL := preload("res://shaders/ui/void_swirl.gdshader")
const GLASS := preload("res://shaders/ui/void_glass_ui.gdshader")
const GAUGE := preload("res://shaders/ui/void_gauge.gdshader")
const TIPS_PATH := "res://data/ui/tips.json"
const ART_PATH := "res://data/ui/loading_art.json"
const GAME_NAME := "Immersive Anima"
const TIP_SECONDS := 7.0
const ART_FADE := 0.7
const FALLBACK_TIPS: Array[String] = ["Press C to open the Character window."]
## the grab, in seconds (starting points from the research; tune by eye)
const T_WINDUP := 0.3
const T_LUNGE := 0.25
const T_SWIRL := 0.7
const T_HOLD := 0.2
const T_REVEAL := 0.6
const SHOW_ART := false   ## Tyler, Oct 14: no picture for now ("we will add something else there later"); the space shows the void and Echo
const ECHO_SCALE := 0.7   ## Echo on screen is about 150 px across at 1080p

var title_label: Label
var caption_label: Label
var lore_label: Label
var tip_label: Label
var bar: ProgressBar
var percent_label: Label
var art_caption: Label
var tips: Array[String] = []
var art: Array = []                  ## of {path, caption, fit}
var art_seconds: float = 6.0
var art_index: int = -1
var tip_index: int = -1
var shown_progress: float = 0.0
var target: float = 0.0
var echo: Node3D
var grabbing := false
var motion_override: int = -1     ## -1 = follow Settings > Reduce motion; 0 = calm; 1 = full swirl (tests and pictures)

var _root: Control
var _front: TextureRect
var _back: TextureRect
var _bg_mat: ShaderMaterial
var _swirl: ColorRect
var _swirl_mat: ShaderMaterial
var _echo_vp: SubViewport
var _echo_cam: Camera3D
var _art_t: float = 0.0
var _tip_t: float = 0.0
var _t: float = 0.0
var _fade: Tween
var _tip_order: Array[int] = []
var _spin := 0.0
var _gauge: ColorRect
var _gauge_mat: ShaderMaterial
var _flare := 0.0
var _shown_pct := -1


func _init() -> void:
	layer = 99
	process_mode = Node.PROCESS_MODE_ALWAYS
	name = "LoadingScreen"


func _ready() -> void:
	_load_lists()
	_build()
	visible = false


func _load_lists() -> void:
	tips.clear()
	art.clear()
	var tv: Variant = JSON.parse_string(FileAccess.get_file_as_string(TIPS_PATH)) if FileAccess.file_exists(TIPS_PATH) else null
	if tv is Dictionary:
		for t: Variant in (tv as Dictionary).get("tips", []):
			if str(t).strip_edges() != "":
				tips.append(str(t).strip_edges())
	if tips.is_empty():
		tips.assign(FALLBACK_TIPS)
	var av: Variant = JSON.parse_string(FileAccess.get_file_as_string(ART_PATH)) if FileAccess.file_exists(ART_PATH) else null
	if av is Dictionary:
		art_seconds = clampf(float((av as Dictionary).get("seconds_each", 6.0)), 2.0, 60.0)
		for e: Variant in (av as Dictionary).get("art", []):
			if e is Dictionary and ResourceLoader.exists(str((e as Dictionary).get("path", ""))):
				art.append(e)
	_tip_order.clear()
	for i: int in tips.size():
		_tip_order.append(i)
	_tip_order.shuffle()


func _hud_theme() -> Theme:
	var hs := get_node_or_null(^"/root/HudService")
	return hs.get("theme") as Theme if hs else null


func _label(v: String, size: int = 0) -> Label:
	var l := Label.new()
	l.theme_type_variation = v
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	l.custom_minimum_size.x = 300
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	if size > 0:
		l.add_theme_font_size_override("font_size", size)
	return l


func _build() -> void:
	_root = Control.new()
	_root.name = "Root"
	_root.theme = _hud_theme()
	_root.set_anchors_preset(Control.PRESET_FULL_RECT)
	_root.mouse_filter = Control.MOUSE_FILTER_STOP     # swallows clicks while it shows
	add_child(_root)
	# the void behind everything: the HUD's glass shader on a near-black full-screen rect = one galaxy
	var bg := ColorRect.new()
	bg.name = "Void"
	bg.color = Color(0.025, 0.02, 0.05)
	bg.set_anchors_preset(Control.PRESET_FULL_RECT)
	bg.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_bg_mat = ShaderMaterial.new()
	_bg_mat.shader = GLASS
	_bg_mat.set_shader_parameter("lattice_amount", 0.25)
	_bg_mat.set_shader_parameter("nebula_amount", 0.9)
	bg.material = _bg_mat
	_root.add_child(bg)
	var margin := MarginContainer.new()
	margin.set_anchors_preset(Control.PRESET_FULL_RECT)
	margin.mouse_filter = Control.MOUSE_FILTER_IGNORE
	for side: String in ["left", "right"]:
		margin.add_theme_constant_override("margin_" + side, 110)
	margin.add_theme_constant_override("margin_top", 80)
	margin.add_theme_constant_override("margin_bottom", 80)
	_root.add_child(margin)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 70)
	row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	margin.add_child(row)
	# left: the picture in a rounded void glass frame
	var frame := PanelContainer.new()
	frame.name = "ArtFrame"
	frame.theme_type_variation = "HudWindow"
	frame.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	frame.size_flags_stretch_ratio = 1.3
	frame.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.self_modulate.a = 1.0 if SHOW_ART else 0.0   # the frame keeps its space; hidden, the left side is the open void
	frame.modulate.a = 1.0 if SHOW_ART else 0.0
	row.add_child(frame)
	var clip := Control.new()
	clip.name = "ArtClip"
	clip.clip_contents = true
	clip.mouse_filter = Control.MOUSE_FILTER_IGNORE
	frame.add_child(clip)
	_back = _art_rect("ArtBack")
	_front = _art_rect("ArtFront")
	clip.add_child(_back)
	clip.add_child(_front)
	art_caption = _label("HudDim")
	art_caption.name = "ArtCaption"
	art_caption.set_anchors_preset(Control.PRESET_BOTTOM_WIDE)
	art_caption.offset_top = -40
	clip.add_child(art_caption)
	# right: room for Echo, where to, the tip, the bar
	var col := VBoxContainer.new()
	col.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	col.add_theme_constant_override("separation", 12)
	col.mouse_filter = Control.MOUSE_FILTER_IGNORE
	row.add_child(col)
	var echo_room := Control.new()
	echo_room.name = "EchoRoom"
	echo_room.custom_minimum_size = Vector2(0, 300)
	echo_room.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(echo_room)
	caption_label = _label("HudDim", 20)
	caption_label.name = "Caption"
	col.add_child(caption_label)
	title_label = _label("HudTitle", 60)
	title_label.name = "Title"
	col.add_child(title_label)
	lore_label = _label("HudBody", 22)
	lore_label.name = "Lore"
	col.add_child(lore_label)
	var gap := Control.new()
	gap.size_flags_vertical = Control.SIZE_EXPAND_FILL
	gap.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(gap)
	var tip_panel := PanelContainer.new()
	tip_panel.name = "TipPanel"
	tip_panel.theme_type_variation = "HudSection"
	tip_panel.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(tip_panel)
	var tip_box := VBoxContainer.new()
	tip_box.add_theme_constant_override("separation", 4)
	tip_box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	tip_panel.add_child(tip_box)
	var tip_head := _label("HudName")
	tip_head.text = "TIP"
	tip_box.add_child(tip_head)
	tip_label = _label("HudBody", 21)
	tip_label.name = "Tip"
	tip_label.custom_minimum_size.y = 56
	tip_box.add_child(tip_label)
	var bar_row := HBoxContainer.new()
	bar_row.add_theme_constant_override("separation", 14)
	bar_row.mouse_filter = Control.MOUSE_FILTER_IGNORE
	col.add_child(bar_row)
	bar = ProgressBar.new()
	bar.name = "Bar"
	bar.theme_type_variation = "HudXP"
	bar.min_value = 0.0
	bar.max_value = 1.0
	bar.step = 0.0
	bar.show_percentage = false
	bar.custom_minimum_size = Vector2(0, 26)
	bar.size_flags_horizontal = Control.SIZE_EXPAND_FILL
	bar.size_flags_vertical = Control.SIZE_SHRINK_CENTER
	var back_box := StyleBoxFlat.new()
	back_box.bg_color = Color(0.03, 0.025, 0.07, 0.9)
	back_box.border_color = Color(0.35, 0.29, 0.63)
	back_box.set_border_width_all(2)
	back_box.set_corner_radius_all(11)
	var fill_box := StyleBoxFlat.new()
	fill_box.bg_color = Color(0.46, 0.34, 0.78)
	fill_box.border_color = Color(0.56, 0.82, 0.88, 0.8)
	fill_box.border_width_top = 1
	fill_box.set_corner_radius_all(9)
	fill_box.set_expand_margin_all(-2)
	bar.add_theme_stylebox_override("background", back_box)
	bar.add_theme_stylebox_override("fill", fill_box)
	bar_row.add_child(bar)
	# the animated void gauge draws over the plain bar (the bar keeps its value for anything that reads it)
	bar.self_modulate.a = 0.0
	_gauge = ColorRect.new()
	_gauge.name = "Gauge"
	_gauge.set_anchors_preset(Control.PRESET_FULL_RECT)
	_gauge.offset_top = -4
	_gauge.offset_bottom = 4
	_gauge.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_gauge_mat = ShaderMaterial.new()
	_gauge_mat.shader = GAUGE
	_gauge.material = _gauge_mat
	bar.add_child(_gauge)
	percent_label = _label("HudNumber", 22)
	percent_label.name = "Percent"
	percent_label.custom_minimum_size = Vector2(80, 0)
	percent_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_RIGHT
	bar_row.add_child(percent_label)
	# Echo: a see-through 3D view over the whole screen with Echo in it
	var vpc := SubViewportContainer.new()
	vpc.name = "EchoView"
	vpc.stretch = true
	vpc.set_anchors_preset(Control.PRESET_FULL_RECT)
	vpc.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_root.add_child(vpc)
	_echo_vp = SubViewport.new()
	_echo_vp.transparent_bg = true
	_echo_vp.own_world_3d = true
	_echo_vp.render_target_update_mode = SubViewport.UPDATE_WHEN_PARENT_VISIBLE
	vpc.add_child(_echo_vp)
	_echo_cam = Camera3D.new()
	_echo_cam.fov = 30.0
	_echo_cam.position = Vector3(0, 0, 3)
	_echo_vp.add_child(_echo_cam)
	var key := DirectionalLight3D.new()
	key.rotation_degrees = Vector3(-35, 25, 0)
	key.light_energy = 1.2
	_echo_vp.add_child(key)
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_CLEAR_COLOR
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.35, 0.3, 0.6)
	e.ambient_light_energy = 0.8
	e.glow_enabled = true
	e.glow_intensity = 0.6
	env.environment = e
	_echo_vp.add_child(env)
	echo = EchoActor.new()
	echo.name = "Echo"
	_echo_vp.add_child(echo)
	# the swirl: over everything, off until the grab
	_swirl = ColorRect.new()
	_swirl.name = "Swirl"
	_swirl.set_anchors_preset(Control.PRESET_FULL_RECT)
	_swirl.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_swirl_mat = ShaderMaterial.new()
	_swirl_mat.shader = SWIRL
	_swirl.material = _swirl_mat
	_swirl.visible = false
	add_child(_swirl)
	setup({})


func _art_rect(n: String) -> TextureRect:
	var t := TextureRect.new()
	t.name = n
	t.set_anchors_preset(Control.PRESET_FULL_RECT)
	t.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	t.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	t.mouse_filter = Control.MOUSE_FILTER_IGNORE
	t.modulate.a = 0.0
	return t


## Fills the words and starts the tip and picture lists again from a fresh place.
func setup(opts: Dictionary = {}) -> void:
	var t := str(opts.get("title", ""))
	title_label.text = t if t != "" else GAME_NAME
	caption_label.text = str(opts.get("caption", "")).to_upper()
	lore_label.text = str(opts.get("lore", ""))
	lore_label.visible = lore_label.text != ""
	caption_label.visible = caption_label.text != ""
	target = 0.0
	shown_progress = 0.0
	bar.value = 0.0
	_shown_pct = -1
	_flare = 0.0
	grabbing = false
	_swirl.visible = false
	_root.visible = true
	_update_percent()
	_next_tip()
	_next_art(true)


func set_progress(v: float) -> void:
	target = clampf(v, 0.0, 1.0)


func _update_percent() -> void:
	var pct := int(round(shown_progress * 100.0))
	percent_label.text = "%d%%" % pct
	# each new number pops a little and settles (the void gauge's beat)
	if pct != _shown_pct:
		_shown_pct = pct
		percent_label.pivot_offset = percent_label.size * 0.5
		percent_label.scale = Vector2.ONE * (1.18 if pct < 100 else 1.35)
		if pct >= 100:
			_flare = 1.0


func _animate_gauge(delta: float) -> void:
	if _gauge_mat == null:
		return
	_gauge_mat.set_shader_parameter("value", shown_progress)
	_gauge_mat.set_shader_parameter("size_x", _gauge.size.x)
	_gauge_mat.set_shader_parameter("size_y", _gauge.size.y)
	_flare = maxf(_flare - delta * 1.6, 0.0)
	_gauge_mat.set_shader_parameter("flare", _flare)
	percent_label.scale = percent_label.scale.lerp(Vector2.ONE, 1.0 - exp(-10.0 * delta))
	# the number glows from violet to teal as it fills
	percent_label.add_theme_color_override("font_color", Color(0.72, 0.62, 1.0).lerp(Color(0.6, 0.95, 1.0), shown_progress))


## Screen point (pixels) -> a point in Echo's 3D view on the plane z = 0.
func _to_echo(px: Vector2) -> Vector3:
	var vs := get_viewport().get_visible_rect().size
	if vs.x <= 0.0:
		return Vector3.ZERO
	var half_h := 3.0 * tan(deg_to_rad(_echo_cam.fov * 0.5))
	var half_w := half_h * vs.x / vs.y
	return Vector3((px.x / vs.x - 0.5) * 2.0 * half_w, (0.5 - px.y / vs.y) * 2.0 * half_h, 0.0)


func _reduce_motion() -> bool:
	if motion_override >= 0:
		return motion_override == 0
	var sr := get_node_or_null(^"/root/SettingsRegistry")
	return bool(sr.call("get_value", "reduce_motion")) if sr and sr.has_method("get_value") else false


func _process(delta: float) -> void:
	if not visible:
		return
	_t += delta
	# the void drifts slowly (no camera here: a slow turn)
	if _bg_mat:
		_bg_mat.set_shader_parameter("view", Vector2(_t * 0.01, sin(_t * 0.13) * 0.01))
	# the bar eases toward the real value (never backwards, never past it); at 1.0 it lands at once
	if target >= 1.0:
		shown_progress = 1.0
	else:
		shown_progress = maxf(shown_progress, lerpf(shown_progress, target, 1.0 - exp(-10.0 * delta)))
	bar.value = shown_progress
	_update_percent()
	_animate_gauge(delta)
	if not grabbing and echo:
		_echo_idle(delta)
	_tip_t += delta
	if _tip_t >= TIP_SECONDS:
		_next_tip()
	_art_t += delta
	if _art_t >= art_seconds:
		_next_art(false)


## While loading: Echo wanders over the right side, now and then over to the picture, always watching the bar.
func _echo_idle(delta: float) -> void:
	var room := _root.find_child("EchoRoom", true, false) as Control
	var home := room.get_global_rect().get_center() if room else Vector2(1300, 260)
	var wander := Vector2(sin(_t * 0.45) * 200.0 + sin(_t * 0.17) * 70.0, sin(_t * 0.31 + 1.0) * 40.0 - 95.0)
	# every ~14 s Echo drifts over to look at the picture for a moment
	var visit := clampf(sin(_t * TAU / 14.0) * 2.0 - (0.4 if not SHOW_ART else 1.2), 0.0, 1.0)
	var art_spot := (_root.find_child("ArtFrame", true, false) as Control).get_global_rect().get_center() if _root.find_child("ArtFrame", true, false) else home
	var art_rect := (_root.find_child("ArtFrame", true, false) as Control).get_global_rect() if _root.find_child("ArtFrame", true, false) else Rect2(home, Vector2.ONE)
	var visit_spot := art_rect.get_center() + Vector2(sin(_t * 0.23) * 160.0, cos(_t * 0.19) * 110.0) if not SHOW_ART else Vector2(art_rect.end.x - 40.0, art_rect.position.y + 30.0)
	var want := (home + wander).lerp(visit_spot, visit)
	var p := _to_echo(want)
	echo.position = echo.position.lerp(p, 1.0 - exp(-2.0 * delta))
	echo.scale = Vector3.ONE * ECHO_SCALE
	echo.set("orbit_speed", 0.1 + shown_progress * 0.9)
	echo.call("look_at_point", _to_echo(bar.get_global_rect().get_center()) + Vector3(0, 0, 2.0) if visit < 0.5 else Vector3(0, 0, 3.0))
	echo.call("mood", "Curious" if shown_progress < 0.35 else ("Thinking" if shown_progress < 0.85 else "Excited"))


func _next_tip() -> void:
	_tip_t = 0.0
	tip_index = (tip_index + 1) % _tip_order.size()
	tip_label.text = tips[_tip_order[tip_index]]


func _next_art(first: bool) -> void:
	_art_t = 0.0
	if art.is_empty() or not SHOW_ART:
		return
	art_index = 0 if first else (art_index + 1) % art.size()
	var e: Dictionary = art[art_index]
	var tex := load(str(e["path"])) as Texture2D
	if tex == null:
		return
	var fit := str(e.get("fit", "cover"))
	for r: TextureRect in [_front, _back]:
		r.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED if fit == "contain" else TextureRect.STRETCH_KEEP_ASPECT_COVERED
	_back.texture = _front.texture
	_back.modulate.a = 1.0 if _front.texture != null else 0.0
	_front.texture = tex
	_front.modulate.a = 0.0
	art_caption.text = str(e.get("caption", ""))
	art_caption.visible = art_caption.text != ""
	var tw := create_tween()
	tw.tween_property(_front, "modulate:a", 1.0, 0.01 if first else ART_FADE)
	tw.tween_callback(func() -> void: _back.modulate.a = 0.0)


## Fades the screen to `alpha` and returns how many seconds that takes. Going out from a full screen, Echo grabs it
## (the void swirl) instead of a plain fade; with reduce motion on, the screen darkens into the void and fades.
func fade_to(alpha_to: float, seconds: float) -> float:
	if _fade and _fade.is_valid():
		_fade.kill()
	if alpha_to > 0.0:
		visible = true
		grabbing = false
		_swirl.visible = false
		_root.visible = true
	if seconds <= 0.0:
		_root.modulate.a = alpha_to
		visible = alpha_to > 0.0
		return 0.0
	if alpha_to <= 0.0 and visible and _root.modulate.a > 0.95 and echo != null:
		return _grab()
	_fade = create_tween()
	_fade.tween_property(_root, "modulate:a", alpha_to, seconds)
	if alpha_to <= 0.0:
		_fade.tween_callback(func() -> void: visible = false)
	return seconds


## Echo grabs the screen: wind-up, lunge, swirl in, hold, the world unwinds out. Returns the total seconds.
func _grab() -> float:
	grabbing = true
	_spin = 0.0
	var calm := _reduce_motion()
	var centre_px := get_viewport().get_visible_rect().size * 0.5
	var centre3 := _to_echo(centre_px)
	_swirl_mat.set_shader_parameter("motion", 0.0 if calm else 1.0)
	_swirl_mat.set_shader_parameter("ratio", 1.0)
	_swirl_mat.set_shader_parameter("centre", Vector2(0.5, 0.5))
	_swirl.visible = true
	echo.call("mood", "Excited")
	echo.call("look_at_point", Vector3(0, 0, 3))
	_fade = create_tween()
	if not calm:
		# 1. wind-up: Echo dips back and the shards pull in tight
		_fade.tween_property(echo, "position", echo.position + Vector3(0.12, -0.05, -0.4), T_WINDUP).set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_OUT)
		_fade.parallel().tween_property(echo, "orbit_speed", 2.5, T_WINDUP)
		# 2. lunge to the centre
		_fade.tween_property(echo, "position", centre3 + Vector3(0, 0, 0.6), T_LUNGE).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
		_fade.parallel().tween_property(echo, "scale", Vector3.ONE * 1.4, T_LUNGE)
	else:
		_fade.tween_interval(T_WINDUP)
	# 3. swirl in: the screen folds into the core; Echo spins down into it
	_fade.tween_method(_swirl_step, 1.0, 0.0, T_SWIRL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	if not calm:
		_fade.parallel().tween_property(echo, "scale", Vector3.ONE * 0.01, T_SWIRL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	# 4. hold: the loading screen goes; the world is under the core now
	_fade.tween_callback(func() -> void:
		_root.visible = false)
	_fade.tween_interval(T_HOLD)
	# 5. reveal: the world unwinds out of the swirl
	_fade.tween_method(_swirl_step, 0.0, 1.0, T_REVEAL).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_OUT)
	_fade.tween_callback(_grab_done)
	var total := T_WINDUP + (0.0 if calm else T_LUNGE) + T_SWIRL + T_HOLD + T_REVEAL
	return total


func _swirl_step(r: float) -> void:
	_spin += 0.12
	_swirl_mat.set_shader_parameter("ratio", r)
	_swirl_mat.set_shader_parameter("spin", _spin)


func _grab_done() -> void:
	_swirl.visible = false
	grabbing = false
	visible = false
	_root.visible = true
	_root.modulate.a = 0.0
	if echo:
		echo.scale = Vector3.ONE * ECHO_SCALE
		echo.set("orbit_speed", 0.1)


func alpha() -> float:
	return _root.modulate.a if _root and _root.visible else 0.0
