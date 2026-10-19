class_name SpeechBubble
extends Node3D
## Anime-style speech bubble (Claude, Oct 11, 2026): dark lettering with a white outline on a cream bubble
## with an ink border and a tail, always facing the camera. Pops in with a little overshoot, holds, then
## floats up and fades. Rare lines get a violet border. ProximityTrigger makes these for you.
##   bubble.say("Hello!", 3.0)        bubble.say("Psst...", 3.0, true)  # rare style

signal finished

const SHADER := preload("res://life/speech_bubble.gdshader")

@export var font: Font                       ## empty = the project's default font
@export var font_size: int = 40
@export var pixel_size: float = 0.005        ## metres per font pixel (40 px text = 0.2 m tall)
@export var wrap_width_px: float = 480.0     ## longer lines wrap at this width
@export var text_color: Color = Color(0.09, 0.07, 0.13)
@export var outline_color: Color = Color(1.0, 1.0, 1.0)
@export var outline_size: int = 4
@export var show_backing: bool = true        ## off = text only (white letters with a dark outline)
@export var fill_color: Color = Color(1.0, 0.98, 0.93)
@export var border_color: Color = Color(0.09, 0.07, 0.13)
@export var rare_fill_color: Color = Color(0.98, 0.93, 1.0)
@export var rare_border_color: Color = Color(0.62, 0.3, 0.95)
@export var draw_on_top: bool = true         ## bubbles show through props (they only appear near the player)
@export var pop_time: float = 0.28
@export var fade_time: float = 0.45
@export var rise: float = 0.15               ## metres it floats up while fading

var label: Label3D
var backing: MeshInstance3D
var showing: bool = false
var text: String = ""

var _mat: ShaderMaterial
var _quad: QuadMesh
var _tween: Tween
var _alpha: float = 0.0
var _float: Node3D   # inner pivot: pops (scale) and floats up (position) while the bubble itself stays put


func _ready() -> void:
	_build()
	visible = false


func _build() -> void:
	if label:
		return
	_float = Node3D.new()
	_float.name = "Float"
	add_child(_float)
	backing = MeshInstance3D.new()
	backing.name = "Backing"
	backing.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	backing.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
	_quad = QuadMesh.new()
	backing.mesh = _quad
	_mat = ShaderMaterial.new()
	_mat.shader = SHADER
	_mat.render_priority = 10
	backing.material_override = _mat
	_float.add_child(backing)
	label = Label3D.new()
	label.name = "Text"
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.double_sided = true
	label.no_depth_test = draw_on_top
	label.fixed_size = false
	label.shaded = false
	label.alpha_cut = Label3D.ALPHA_CUT_DISABLED
	label.render_priority = 12
	label.outline_render_priority = 11
	label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.vertical_alignment = VERTICAL_ALIGNMENT_CENTER
	label.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_float.add_child(label)


## Shows `line` for `seconds`, then fades. A new line replaces the old one at once.
func say(line: String, seconds: float = 3.4, rare: bool = false) -> void:
	_build()
	text = line
	var f: Font = font if font else ThemeDB.fallback_font
	label.font = f
	label.font_size = font_size
	label.pixel_size = pixel_size
	label.outline_size = outline_size if show_backing else outline_size + 6
	label.width = wrap_width_px
	label.text = line
	label.modulate = text_color if show_backing else Color(1, 1, 1)
	label.outline_modulate = outline_color if show_backing else text_color
	label.no_depth_test = draw_on_top
	# size the bubble to the wrapped text
	var px := f.get_multiline_string_size(line, HORIZONTAL_ALIGNMENT_CENTER, wrap_width_px, font_size)
	var body := Vector2(px.x, px.y) * pixel_size + Vector2(0.2, 0.13)
	body.x = maxf(body.x, 0.34)
	var tail := clampf(body.y * 0.45, 0.1, 0.18)
	var quad := body + Vector2(0.06, tail + 0.06)
	_quad.size = quad
	_quad.center_offset = Vector3(0.0, -tail * 0.5, -0.01)
	_mat.set_shader_parameter(&"quad_size", quad)
	_mat.set_shader_parameter(&"box_size", body)
	_mat.set_shader_parameter(&"tail_height", tail)
	_mat.set_shader_parameter(&"fill_color", rare_fill_color if rare else fill_color)
	_mat.set_shader_parameter(&"border_color", rare_border_color if rare else border_color)
	backing.visible = show_backing
	# pop in, hold, float up and fade
	if _tween:
		_tween.kill()
	visible = true
	showing = true
	_float.position = Vector3.ZERO
	_float.scale = Vector3.ONE * 0.25
	_set_alpha(0.0)
	_tween = create_tween()
	_tween.tween_property(_float, "scale", Vector3.ONE, pop_time).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	_tween.parallel().tween_method(_set_alpha, 0.0, 1.0, pop_time * 0.5)
	_tween.tween_interval(maxf(seconds - pop_time - fade_time, 0.3))
	_tween.tween_method(_fade_step, 0.0, 1.0, fade_time)
	_tween.tween_callback(_done)


## Hides at once (no fade).
func hide_now() -> void:
	if _tween:
		_tween.kill()
	if showing:
		_done()


func _fade_step(k: float) -> void:
	_set_alpha(1.0 - k)
	_float.position.y = rise * k


func _set_alpha(a: float) -> void:
	_alpha = a
	label.modulate.a = a
	label.outline_modulate.a = a
	_mat.set_shader_parameter(&"alpha", a)


func _done() -> void:
	showing = false
	visible = false
	_float.position = Vector3.ZERO
	finished.emit()
