extends Node3D
## World-boss looks and effects (world-build, Oct 13 2026).
## Swaps in the rift shaders by glTF material name, adds the aura, and drives the big moves:
## dragon: roar flare + GROUND STOMP (shockwave ring, dust burst, ring damage to anyone on the ground)
## demon:  FIRE breath from the jaw (flame stream + cone damage), ember aura, lava glow
## Attach from ambient_monster.setup:  load("res://scripts/bosses/world_boss_fx.gd").attach(self, model, kind, _scale, cfg)

const SH_RIFT := preload("res://look/boss/boss_rift.gdshader")
const SH_CRACK := preload("res://look/boss/boss_crack.gdshader")
const SH_MEM := preload("res://look/boss/boss_membrane.gdshader")
const SH_LAVA := preload("res://look/boss/boss_lava.gdshader")
const SH_WAVE := preload("res://look/boss/shockwave.gdshader")
const SH_PAINT := preload("res://look/boss/boss_paint.gdshader")
const SH_TOON := preload("res://look/anima_toon/toon.gdshader")
const SH_OUTLINE := preload("res://look/anima_toon/toon_outline.gdshader")

var _own: Node3D
var _model: Node3D
var _kind := ""
var _s := 1.0
var _cfg: Dictionary = {}
var _ap: AnimationPlayer
var _mats: Array[ShaderMaterial] = []
var _light: OmniLight3D
var _t := 0.0
var _flare := 0.0
var _fire: CPUParticles3D
var _fire_left := 0.0
var _fire_tick := 0.0
var _fire_dir := Vector3.FORWARD
var _fire_host: Node3D
var _wave: MeshInstance3D
var _wave_t := -1.0
var _wave_hit := false
var _wave_c := Vector3.ZERO
var _wave_r := 20.0
var _busy := 0.0


static func attach(owner_node: Node3D, model: Node3D, kind: String, scale_v: float, cfg: Dictionary) -> void:
	if owner_node == null or model == null:
		return
	var fx := (load("res://scripts/bosses/world_boss_fx.gd") as GDScript).new() as Node3D
	fx.name = "BossFx"
	owner_node.add_child(fx)
	fx.call("setup", owner_node, model, kind, scale_v, cfg)


func setup(owner_node: Node3D, model: Node3D, kind: String, scale_v: float, cfg: Dictionary) -> void:
	_own = owner_node
	_model = model
	_kind = kind
	_s = scale_v
	_cfg = cfg
	_ap = _find_ap(model)
	_apply_materials(model)
	if kind.contains("dragon"):
		_build_dragon_fx()
	else:
		_build_demon_fx()
	if _ap:
		_ap.animation_started.connect(_on_anim)


func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r:
			return r
	return null


func _find_skel(n: Node) -> Skeleton3D:
	if n is Skeleton3D:
		return n
	for c in n.get_children():
		var r := _find_skel(c)
		if r:
			return r
	return null


var _outline_mat: ShaderMaterial


func _outline() -> ShaderMaterial:
	if _outline_mat == null:
		_outline_mat = ShaderMaterial.new()
		_outline_mat.shader = SH_OUTLINE
		_outline_mat.set_shader_parameter("outline_px", 2.6)
		_outline_mat.set_shader_parameter("fade_start", 120.0)
		_outline_mat.set_shader_parameter("fade_end", 400.0)
		_outline_mat.set_shader_parameter("outline_color", Color(0.05, 0.03, 0.06))
	return _outline_mat


func _mk(sh: Shader, params: Dictionary) -> ShaderMaterial:
	var m := ShaderMaterial.new()
	m.shader = sh
	for k: String in params:
		m.set_shader_parameter(k, params[k])
	_mats.append(m)
	return m


func _apply_materials(n: Node) -> void:
	if n is MeshInstance3D:
		var mi := n as MeshInstance3D
		if mi.mesh:
			for i in mi.mesh.get_surface_count():
				var src := mi.mesh.surface_get_material(i)
				var nm := src.resource_name if src else ""
				var m: Material = _material_for(nm)
				if m == null and src:
					m = src.duplicate()
				if m:
					m.next_pass = _outline()
					mi.set_surface_override_material(i, m)
	for c in n.get_children():
		_apply_materials(c)


func _material_for(nm: String) -> ShaderMaterial:
	# v3 bosses: vertex-painted skins (colour + crack mask baked in Blender from Tyler's reference sheets)
	# plain toon parts (armour, horns, spikes, claws) in the reference colours
	var toon := {"M_Dem2_Bronze": Color(0.5, 0.34, 0.15), "M_Dem3_Rivet": Color(0.25, 0.17, 0.09), "M_Dem3_Horn": Color(0.9, 0.85, 0.72),
		"M_Dem3_Leather": Color(0.3, 0.18, 0.1), "M_Dem2_Cloth": Color(0.55, 0.07, 0.06), "M_Drg2_Horn": Color(0.95, 0.68, 0.3),
		"M_Drg2_Spike": Color(0.07, 0.06, 0.08), "M_Drg3_Claw": Color(0.16, 0.1, 0.07), "M_Dem2_Tooth": Color(0.95, 0.92, 0.85),
		"M_Drg2_Tooth": Color(0.95, 0.92, 0.85), "M_Drg3_Mouth": Color(0.8, 0.3, 0.4), "M_Dem3_Mouth": Color(0.5, 0.05, 0.03)}
	for key: String in toon:
		if nm.begins_with(key):
			return _mk(SH_TOON, {"albedo": toon[key]})
	if nm.begins_with("M_BossPaint_Demon"):
		return _mk(SH_PAINT, {"crack_a": Color(1.0, 0.22, 0.04), "crack_b": Color(1.0, 0.55, 0.12), "crack_energy": 4.5, "rim_color": Color(1.0, 0.2, 0.05), "rim_energy": 0.2})
	if nm.begins_with("M_BossPaint_Dragon"):
		return _mk(SH_PAINT, {"crack_a": Color(0.45, 0.2, 1.0), "crack_b": Color(0.85, 0.35, 1.0), "crack_energy": 4.0, "rim_color": Color(0.5, 0.3, 1.0), "rim_energy": 0.18, "albedo_gamma": 1.6})
	# dragon v2 (teal rift dragon, from Tyler's reference sheet)
	if nm.begins_with("M_Drg2_Teal"):
		return _mk(SH_RIFT, {"base_a": Color(0.03, 0.24, 0.27), "base_b": Color(0.01, 0.12, 0.15), "irid_strength": 0.3, "irid_scale": 1.2, "vein_color": Color(0.55, 0.2, 1.0), "vein_energy": 2.5})
	if nm.begins_with("M_Drg2_Belly"):
		return _mk(SH_RIFT, {"base_a": Color(0.9, 0.6, 0.28), "base_b": Color(0.78, 0.48, 0.2), "irid_strength": 0.25, "vein_color": Color(1.0, 0.6, 0.2), "vein_energy": 0.0})
	if nm.begins_with("M_Drg2_Crack"):
		return _mk(SH_CRACK, {"color_a": Color(0.5, 0.15, 1.0), "color_b": Color(1.0, 0.2, 0.85), "energy": 6.5})
	if nm.begins_with("M_Drg2_Wing"):
		return _mk(SH_MEM, {"tint_a": Color(0.02, 0.3, 0.33), "tint_b": Color(0.35, 0.15, 0.8), "tear": 0.12, "glow": 1.2})
	if nm.begins_with("M_Drg2_Eye"):
		return _mk(SH_CRACK, {"color_a": Color(1.0, 0.85, 0.15), "color_b": Color(1.0, 0.4, 0.1), "energy": 9.0, "flow_speed": 2.5})
	if nm.begins_with("M_Boss_ScaleViolet"):
		return _mk(SH_RIFT, {"base_a": Color(0.16, 0.04, 0.34), "base_b": Color(0.03, 0.01, 0.12), "irid_strength": 1.1, "vein_color": Color(1.0, 0.1, 0.85), "vein_energy": 3.5})
	if nm.begins_with("M_Boss_ScaleDark"):
		return _mk(SH_RIFT, {"base_a": Color(0.04, 0.02, 0.1), "base_b": Color(0.01, 0.0, 0.04), "irid_strength": 1.4, "irid_scale": 2.4, "vein_color": Color(0.1, 0.9, 1.0), "vein_energy": 3.0})
	if nm.begins_with("M_Boss_Belly"):
		return _mk(SH_RIFT, {"base_a": Color(0.5, 0.06, 0.4), "base_b": Color(0.9, 0.5, 0.1), "irid_strength": 0.7, "vein_color": Color(1.0, 0.8, 0.2), "vein_energy": 2.0})
	if nm.begins_with("M_Boss_RiftCrack") or nm.begins_with("M_Boss_Rift") or nm.begins_with("M_Boss_Crystal"):
		return _mk(SH_CRACK, {"color_a": Color(1.0, 0.1, 0.8), "color_b": Color(0.1, 0.95, 1.0), "energy": 6.0})
	if nm.begins_with("M_Boss_Eye"):
		return _mk(SH_CRACK, {"color_a": Color(1.0, 0.9, 0.1), "color_b": Color(1.0, 0.2, 0.1), "energy": 9.0, "flow_speed": 2.5})
	if nm.begins_with("M_Boss_WingMem"):
		return _mk(SH_MEM, {})
	if nm.begins_with("M_Dem2_Eye"):
		return _mk(SH_CRACK, {"color_a": Color(1.0, 0.55, 0.05), "color_b": Color(1.0, 0.85, 0.2), "energy": 9.0, "flow_speed": 2.5})
	if nm.begins_with("M_Demon_Skin"):
		return _mk(SH_LAVA, {"rim_energy": 0.45, "heat_a": Color(1.0, 0.32, 0.03), "heat_b": Color(1.0, 0.12, 0.04), "seam_energy": 3.0})
	if nm.begins_with("M_Demon_Lava"):
		return _mk(SH_CRACK, {"color_a": Color(1.0, 0.35, 0.02), "color_b": Color(1.0, 0.9, 0.2), "energy": 7.0, "flow_speed": 1.6})
	if nm.begins_with("M_Demon_Rift") or nm.begins_with("M_Demon_Glow"):
		return _mk(SH_CRACK, {"color_a": Color(0.1, 1.0, 0.9), "color_b": Color(0.7, 0.2, 1.0), "energy": 6.0})
	return null


func _spark_mat(c: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.billboard_mode = BaseMaterial3D.BILLBOARD_ENABLED
	m.vertex_color_use_as_albedo = true
	m.albedo_color = c
	var gt := GradientTexture2D.new()
	var gr := Gradient.new()
	gr.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0)])
	gt.gradient = gr
	gt.fill = GradientTexture2D.FILL_RADIAL
	gt.fill_from = Vector2(0.5, 0.5)
	gt.fill_to = Vector2(1.0, 0.5)
	gt.width = 64
	gt.height = 64
	m.albedo_texture = gt
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	return m


func _particles(amount: int, life: float, size: float, ramp: Array, pos: Vector3, radius: float, vel: float, grav: Vector3) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.amount = amount
	p.lifetime = life
	p.local_coords = false
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	p.emission_sphere_radius = radius
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = vel * 0.5
	p.initial_velocity_max = vel
	p.gravity = grav
	p.scale_amount_min = size * 0.5
	p.scale_amount_max = size
	var q := QuadMesh.new()
	q.size = Vector2.ONE
	q.material = _spark_mat(Color.WHITE)
	p.mesh = q
	var g := Gradient.new()
	g.colors = PackedColorArray(ramp)
	var offs := PackedFloat32Array()
	for i in ramp.size():
		offs.append(float(i) / float(maxi(ramp.size() - 1, 1)))
	g.offsets = offs
	p.color_ramp = g
	p.position = pos
	return p


func _build_dragon_fx() -> void:
	var a := _particles(70, 3.2, 1.4 * _s, [Color(1, 0.1, 0.9, 0.0), Color(1, 0.2, 0.9, 0.9), Color(0.1, 0.9, 1.0, 0.6), Color(0.4, 0.1, 1.0, 0.0)], Vector3(0, 6.0 * _s, 4.0 * _s), 11.0 * _s, 2.0 * _s, Vector3(0, 1.2 * _s, 0))
	add_child(a)
	a.emitting = true
	_light = OmniLight3D.new()
	_light.light_color = Color(1, 0.2, 0.9)
	_light.light_energy = 3.0
	_light.omni_range = 40.0 * _s
	_light.position = Vector3(0, 7.0 * _s, 4.0 * _s)
	add_child(_light)
	_wave = MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(2, 2)
	_wave.mesh = pm
	var wm := ShaderMaterial.new()
	wm.shader = SH_WAVE
	_wave.material_override = wm
	_wave.visible = false
	_wave.top_level = true
	add_child(_wave)


func _build_demon_fx() -> void:
	var e := _particles(90, 3.0, 0.7 * _s, [Color(1, 0.5, 0.05, 0.0), Color(1, 0.45, 0.05, 0.9), Color(1, 0.1, 0.0, 0.5), Color(0.2, 0, 0, 0.0)], Vector3(0, 6.0 * _s, 0), 4.5 * _s, 3.0 * _s, Vector3(0, 2.5 * _s, 0))
	add_child(e)
	e.emitting = true
	_light = OmniLight3D.new()
	_light.light_color = Color(1, 0.4, 0.05)
	_light.light_energy = 4.0
	_light.omni_range = 26.0 * _s
	_light.position = Vector3(0, 6.0 * _s, 0)
	add_child(_light)
	var sk := _find_skel(_model)
	var host: Node3D = _model
	if sk:
		var ba := BoneAttachment3D.new()
		ba.bone_name = "jaw"
		sk.add_child(ba)
		host = ba
	_fire = _particles(260, 1.1, 4.5, [Color(1, 1, 0.6, 0.9), Color(1, 0.55, 0.05, 0.9), Color(1, 0.12, 0.0, 0.6), Color(0.15, 0, 0, 0.0)], Vector3.ZERO, 0.8, 36.0, Vector3(0, 2.0, 0))
	_fire.spread = 9.0
	_fire.emitting = false
	# the jaw swings during the breath clip: the stream lives in world space and only follows the jaw's position
	_fire.scale_amount_min *= _s * 0.7
	_fire.scale_amount_max *= _s * 0.7
	_fire.lifetime = 0.8
	(_fire.mesh as QuadMesh).size = Vector2(3.0, 3.0)
	_fire.spread = 12.0
	_fire_host = host
	add_child(_fire)
	_fire.top_level = true


func _on_anim(an: StringName) -> void:
	if _busy > 0.0:
		return
	if an == &"roar":
		_flare = 2.2
		return
	if an != &"attack" or _ap == null:
		return
	if _kind.contains("dragon") and _ap.has_animation(&"stomp") and randf() < 0.5:
		_busy = 1.6
		_ap.call_deferred("play", &"stomp", 0.05)
		get_tree().create_timer(0.8).timeout.connect(_stomp_impact)
	elif _kind.contains("demon") and _ap.has_animation(&"fire") and randf() < 0.55:
		_busy = 2.4
		_ap.call_deferred("play", &"fire", 0.08)
		get_tree().create_timer(0.8).timeout.connect(_start_fire)


func _player() -> Node3D:
	return get_tree().get_first_node_in_group(&"player") as Node3D


func _stomp_impact() -> void:
	if not is_inside_tree():
		return
	var pl := _player()
	var c := _own.global_position
	if pl:
		var to := pl.global_position - c
		to.y = 0.0
		c += to.normalized() * minf(to.length(), 9.0 * _s)
	_wave_c = c
	_wave_r = 22.0 * _s
	_wave.global_position = c + Vector3(0, 0.25, 0)
	_wave.scale = Vector3(_wave_r, 1.0, _wave_r)
	_wave.visible = true
	_wave_t = 0.0
	_wave_hit = false
	_flare = 3.0
	var d := _particles(120, 1.6, 2.4 * _s, [Color(1, 0.2, 0.9, 0.9), Color(0.5, 0.3, 1.0, 0.7), Color(0.1, 0.1, 0.2, 0.0)], Vector3.ZERO, 3.0 * _s, 14.0 * _s, Vector3(0, -6.0 * _s, 0))
	d.one_shot = true
	d.explosiveness = 0.95
	d.spread = 80.0
	add_child(d)
	d.top_level = true
	d.global_position = c + Vector3(0, 0.5, 0)
	d.emitting = true
	get_tree().create_timer(3.0).timeout.connect(d.queue_free)


func _start_fire() -> void:
	if not is_inside_tree() or _fire == null or _fire_host == null:
		return
	_fire.global_position = _fire_host.global_position
	_fire.global_basis = Basis.IDENTITY
	var pl := _player()
	var dir := -_own.global_transform.basis.z
	if pl:
		dir = (pl.global_position + Vector3.UP - _fire.global_position).normalized()
	_fire_dir = dir
	_fire.direction = dir
	_fire.emitting = true
	_fire_left = 1.5
	_flare = 2.5

func _process(delta: float) -> void:
	_t += delta
	_busy = maxf(_busy - delta, 0.0)
	_flare = maxf(_flare - delta * 1.2, 0.0)
	for m in _mats:
		m.set_shader_parameter("flare", _flare)
	if _light:
		var base := 3.0 if _kind.contains("dragon") else 4.0
		_light.light_energy = base + _flare * 3.0 + sin(_t * 7.0) * 0.5
		if _kind.contains("dragon"):
			_light.light_color = Color.from_hsv(fposmod(_t * 0.07, 1.0), 0.8, 1.0)
	if _wave_t >= 0.0:
		_wave_t += delta / 1.2
		var wm := _wave.material_override as ShaderMaterial
		wm.set_shader_parameter("progress", clampf(_wave_t, 0.0, 1.0))
		if not _wave_hit:
			var pl := _player()
			if pl:
				var r := _wave_t * _wave_r
				var d := Vector2(pl.global_position.x - _wave_c.x, pl.global_position.z - _wave_c.z).length()
				if d <= r and d > r - 6.0 and pl.global_position.y - _wave_c.y < 1.6 and pl.has_method("take_hit"):
					_wave_hit = true
					pl.call("take_hit", {"amount": float(_cfg.get("damage", 40.0)) * 0.6, "kind": "heavy", "element": "", "source": _own,
						"point": pl.global_position + Vector3.UP, "dir": (pl.global_position - _wave_c).normalized(), "knockback": 12.0, "stagger": 0.6})
		if _wave_t >= 1.0:
			_wave_t = -1.0
			_wave.visible = false
	if _fire_left > 0.0:
		_fire_left -= delta
		_fire.global_position = _fire_host.global_position
		_fire_tick -= delta
		if _fire_tick <= 0.0:
			_fire_tick = 0.3
			var pl2 := _player()
			if pl2 and pl2.has_method("take_hit"):
				var to := pl2.global_position - _fire.global_position
				if to.length() < 22.0 * _s and _fire_dir.angle_to(to.normalized()) < 0.5:
					pl2.call("take_hit", {"amount": float(_cfg.get("damage", 30.0)) * 0.2, "kind": "light", "element": "fire", "source": _own,
						"point": pl2.global_position + Vector3.UP, "dir": to.normalized(), "knockback": 2.0, "stagger": 0.0})
		if _fire_left <= 0.0:
			_fire.emitting = false
