extends Node3D
## Trial of Flame (build lead, Oct 15 overnight): a ring of low eternal flame at the Sparring Grounds. Stand in it for
## a moment and a 60 second score attack starts: every hit's style from the combo meter adds to the score (so moves,
## abilities, air hits and long combos all count), getting hit costs 25 points. At the end a result card shows the
## score, the trial rank and the best score (kept in user://trial_of_flame.cfg). sparring_grounds.gd places it.

const FLAME := preload("res://scripts/combat/flame_fx.gd")
var best_file := "user://trial_of_flame.cfg"   ## tests point it elsewhere
var length := 60.0            ## seconds (tests shorten or lengthen it)
const HOLD := 1.2            ## seconds standing in the ring to start
const RADIUS := 1.6
const HURT_COST := 25.0
const RANKS := [[0.0, "D"], [400.0, "C"], [900.0, "B"], [1600.0, "A"], [2500.0, "S"], [3600.0, "GODLIKE"]]

var state := "idle"          ## idle / countdown / running / done
var score := 0.0
var best := 0.0
var left := 0.0
var hits := 0
var _hold := 0.0
var _count := 0.0
var _rest := 0.0
var _meter: Node = null
var _combat: Node = null
var _ring: MeshInstance3D
var _light: OmniLight3D
var _sign: Label3D
var _ui: CanvasLayer
var _top: Label
var _card: Label
var _clock := 0.0


func _ready() -> void:
	name = "trial_of_flame"
	var cf := ConfigFile.new()
	if cf.load(best_file) == OK:
		best = float(cf.get_value("trial", "best", 0.0))
	_ring = MeshInstance3D.new()
	_ring.mesh = FLAME._strip(FLAME._circle(RADIUS, 48), 0.45, true)
	_ring.material_override = FLAME._mat(1.6)
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_ring)
	var disc := MeshInstance3D.new()
	var cm := CylinderMesh.new()
	cm.top_radius = RADIUS
	cm.bottom_radius = RADIUS
	cm.height = 0.02
	var dm := StandardMaterial3D.new()
	dm.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	dm.albedo_color = Color(1.0, 0.35, 0.08, 0.22)
	dm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	disc.mesh = cm
	disc.material_override = dm
	disc.position.y = 0.02
	add_child(disc)
	_light = OmniLight3D.new()
	_light.light_color = Color(1.0, 0.5, 0.18)
	_light.light_energy = 1.2
	_light.omni_range = 5.0
	_light.position.y = 0.8
	add_child(_light)
	_sign = Label3D.new()
	_sign.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_sign.font_size = 64
	_sign.pixel_size = 0.004
	_sign.outline_size = 12
	_sign.modulate = Color(1.0, 0.75, 0.4)
	_sign.outline_modulate = Color(0.08, 0.03, 0.1)
	_sign.position.y = 2.3
	add_child(_sign)
	_build_ui()
	_set_sign()


func _build_ui() -> void:
	_ui = CanvasLayer.new()
	_ui.layer = 4
	add_child(_ui)
	_top = Label.new()
	_top.anchor_left = 0.5
	_top.anchor_right = 0.5
	_top.offset_left = -300
	_top.offset_right = 300
	_top.offset_top = 118
	_top.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_top.add_theme_font_size_override("font_size", 34)
	_style(_top)
	_ui.add_child(_top)
	_card = Label.new()
	_card.anchor_left = 0.5
	_card.anchor_right = 0.5
	_card.anchor_top = 0.3
	_card.anchor_bottom = 0.3
	_card.offset_left = -360
	_card.offset_right = 360
	_card.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_card.add_theme_font_size_override("font_size", 40)
	_style(_card)
	var bg := StyleBoxFlat.new()
	bg.bg_color = Color(0.05, 0.03, 0.13, 0.93)
	bg.border_color = Color(1.0, 0.5, 0.18, 0.9)
	bg.set_border_width_all(2)
	bg.set_corner_radius_all(10)
	bg.set_content_margin_all(22)
	bg.shadow_color = Color(1.0, 0.35, 0.05, 0.35)
	bg.shadow_size = 14
	_card.add_theme_stylebox_override("normal", bg)
	_ui.add_child(_card)
	_top.visible = false
	_card.visible = false


func _style(l: Label) -> void:
	l.mouse_filter = Control.MOUSE_FILTER_IGNORE
	l.add_theme_color_override("font_color", Color(1.0, 0.86, 0.6))
	l.add_theme_color_override("font_outline_color", Color(0.06, 0.03, 0.12))
	l.add_theme_constant_override("outline_size", 10)


func _set_sign() -> void:
	_sign.text = "TRIAL OF FLAME\nstand in the ring to start" + ("\nbest %d" % int(best) if best > 0.0 else "")


func _player() -> Node3D:
	return get_tree().get_first_node_in_group(&"player") as Node3D


func _hook(p: Node3D) -> bool:
	if _meter and is_instance_valid(_meter):
		return true
	_combat = p.get_node_or_null(^"combat") if p else null
	_meter = _combat.get_node_or_null(^"combo_meter") if _combat else null
	if _meter == null:
		return false
	_meter.connect("style_added", _on_style)
	_combat.connect("took_hit", _on_hurt)
	return true


func rank_of(s: float) -> String:
	var r := "D"
	for x: Array in RANKS:
		if s >= float(x[0]):
			r = str(x[1])
	return r


func start() -> void:
	state = "countdown"
	_count = 3.0
	score = 0.0
	hits = 0
	_card.visible = false
	_top.visible = true
	FLAME.burst(get_tree().current_scene if get_tree().current_scene else self, global_position, 2.4, 1.4, 0.8)


func finish() -> void:
	state = "done"
	_rest = 4.0
	_top.visible = false
	var new_best := score > best
	if new_best:
		best = score
		var cf := ConfigFile.new()
		cf.set_value("trial", "best", best)
		cf.save(best_file)
	_card.text = "TRIAL OF FLAME\n%d  -  rank %s\n%d hits%s" % [int(score), rank_of(score), hits, "\nNEW BEST!" if new_best else "\nbest %d" % int(best)]
	_card.visible = true
	var p := _player()
	if p:
		FLAME.burst(get_tree().current_scene if get_tree().current_scene else self, p.global_position, 3.2, 1.8, 1.0)
		# an S or better: his blade-flick flourish (when the body has one)
		var rk := rank_of(score)
		var av: Node = p.get_node("avatar_controller").get("avatar") if p.get_node_or_null(^"avatar_controller") else null
		if (rk == "S" or rk == "GODLIKE") and av and bool(av.call("has_clip", "chiburi")) and p is CharacterBody3D and (p as CharacterBody3D).is_on_floor():
			av.call("play_action", "chiburi", 1.0, float(av.call("clip_length", "chiburi")))
	_set_sign()


func _on_style(amount: float) -> void:
	if state == "running":
		score += amount
		hits += 1


func _on_hurt(_amount: float) -> void:
	if state == "running":
		score = maxf(score - HURT_COST, 0.0)


func _process(delta: float) -> void:
	_clock += delta
	_light.light_energy = 1.1 + 0.25 * sin(_clock * 7.0) + (0.8 if state == "running" else 0.0)
	var p := _player()
	var inside := false
	if p:
		var d := p.global_position - global_position
		d.y = 0.0
		inside = d.length() < RADIUS and absf(p.global_position.y - global_position.y) < 2.5
	_sign.visible = state == "idle"
	match state:
		"idle":
			_hold = _hold + delta if inside else 0.0
			if inside and _hook(p):
				_sign.text = "TRIAL OF FLAME\nstarting..." if _hold > 0.2 else _sign.text
			if _hold >= HOLD and _meter != null:
				_hold = 0.0
				start()
			elif not inside and _sign.text.contains("starting"):
				_set_sign()
		"countdown":
			_count -= delta
			_top.text = "TRIAL OF FLAME  -  %d" % ceili(_count) if _count > 0.0 else "FIGHT!"
			if _count <= -0.4:
				state = "running"
				left = length
		"running":
			left -= delta
			_top.text = "%d   |   %d   |   %s" % [ceili(left), int(score), rank_of(score)]
			if left <= 0.0:
				finish()
		"done":
			_rest -= delta
			if _rest <= 0.0:
				_card.visible = false
				if not inside:
					state = "idle"
