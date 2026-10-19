extends Node3D
## One gathering node (skills helper, Oct 12, 2026): a real plant, rock or crystal of the hub's flora (one instance of a
## FloraChunk MultiMesh) or a fishing spot on real water. Made by scripts/skills/gather_nodes.gd from
## data/skills/nodes.json. In groups "gather_node" and "targetable" (right-click targets it, left-click or E acts).
## A small pick body on physics layer 9 ("targets") lets the right-click ray find plants that have no collision.
## Running out: a small tree falls (a copy of its mesh tips over and sinks) after its logs, a big one fades; rocks and
## crystals go dull (a grey copy over them) and recharge; plants shrink to a stub and grow back; a fishing spot's
## ripples die down. After respawn_s it fades or grows back in.

signal depleted
signal respawned

const PICK_LAYER := 9
const DULL := Color(0.36, 0.35, 0.37)

var kind: String = ""                 ## the nodes.json kind (a flora species or a fishing spot id)
var def: Dictionary = {}
var skill: String = ""
var level_needed: int = 1
var xp: float = 0.0
var item: String = ""
var reach: float = 2.5
var radius: float = 0.6               ## how wide it is (reach is measured from its edge)
var height: float = 2.0
var left: int = 1                     ## actions before it runs out
var is_depleted: bool = false
var chunk: Node3D                     ## the FloraChunk drawing it (null for a fishing spot)
var index: int = -1                   ## its instance in the chunk's MultiMesh
var local_xf: Transform3D             ## its transform inside the chunk
var fishing: bool = false
var respawn_left: float = 0.0
var times_depleted: int = 0
var times_respawned: int = 0
var twins: Array = []                 ## other plants drawn on the same spot: [[chunk, index, local_xf], ...]
var instance_scale: float = 1.0       ## the scale last given to its MultiMesh instance (a headless run keeps none)
var _rng := RandomNumberGenerator.new()
var _copy: MeshInstance3D
var _ripples: Node3D
var _splash_t: float = 0.0


func setup(k: String, d: Dictionary, reach_m: float) -> void:
	kind = k
	def = d
	skill = str(d.get("skill", "fishing" if d.has("water") else ""))
	fishing = skill == "fishing"
	level_needed = int(d.get("level", 1))
	xp = float(d.get("xp", 0.0))
	item = str(d.get("item", ""))
	reach = float(d.get("reach_m", reach_m))


func _ready() -> void:
	add_to_group(&"gather_node")
	add_to_group(&"targetable")
	_rng.seed = hash(str(name) + kind)   # skills audit: global_position is not set yet in _ready, so every node shared one seed
	_refill()
	var body := StaticBody3D.new()
	body.name = "pick"
	body.collision_layer = 1 << (PICK_LAYER - 1)
	body.collision_mask = 0
	var cs := CollisionShape3D.new()
	var cyl := CylinderShape3D.new()
	cyl.radius = clampf(radius, 0.35, 0.7) if skill == "woodcutting" else maxf(radius, 0.35)   # a tree is picked by its trunk
	cyl.height = maxf(height, 0.6)
	cs.shape = cyl
	cs.position.y = cyl.height * 0.5
	body.add_child(cs)
	add_child(body)
	if fishing:
		_make_ripples()


func _refill() -> void:
	var l: Array = def.get("logs", [1, 1])
	left = _rng.randi_range(int(l[0]), int(l[l.size() - 1]))


## What the target frame shows.
func target_info() -> Dictionary:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	return {"kind": str(def.get("label", kind)), "skill": skill, "skill_label": str(ads.call("skill_label", skill)) if ads else skill,
		"level": level_needed, "depleted": is_depleted, "reach": reach + radius}


func interact_position() -> Vector3:
	return global_position + Vector3.UP * 0.6


func use_hint() -> String:
	return ""


func available() -> bool:
	return not is_depleted


## One successful action: returns true when this one used it up.
## `toward` = where the chopper stands, so a tree falls away from them (skills audit: it used to fall away from the world origin).
func harvest(toward: Vector3 = Vector3.ZERO) -> bool:
	if is_depleted:
		return false
	left -= 1
	if left <= 0:
		deplete(toward)
		return true
	_shake()
	return false


func deplete(toward: Vector3 = Vector3.ZERO) -> void:
	if is_depleted:
		return
	is_depleted = true
	times_depleted += 1
	respawn_left = float(def.get("respawn_s", 10.0))
	if fishing:
		if _ripples:
			var tw := create_tween()
			tw.tween_property(_ripples, "scale", Vector3.ONE * 0.05, 0.6)
	else:
		_hide_instance(true)
		if skill == "woodcutting":
			_fall(toward)
		elif skill == "mining":
			_dull(true)
		else:
			_stub(true)
	depleted.emit()


func respawn() -> void:
	if not is_depleted:
		return
	is_depleted = false
	times_respawned += 1
	_refill()
	if fishing:
		if _ripples:
			var tw := create_tween()
			tw.tween_property(_ripples, "scale", Vector3.ONE, 0.8)
	else:
		if skill == "mining":
			_dull(false)
		elif skill == "foraging":
			_stub(false)
		_grow_back()
	respawned.emit()


func _process(delta: float) -> void:
	if is_depleted:
		respawn_left -= delta
		if respawn_left <= 0.0:
			respawn()
	if _ripples and _ripples.visible:
		_splash_t = maxf(_splash_t - delta, 0.0)
		_ripples.rotation.y += delta * 0.6
		var s := 1.0 + sin(Time.get_ticks_msec() * 0.004) * 0.08 + _splash_t * 1.2
		if not is_depleted:
			_ripples.scale = Vector3(s, 1.0, s)


# --- looks --------------------------------------------------------------------------------------------------------------

func _mm() -> MultiMesh:
	if chunk == null or not is_instance_valid(chunk):
		return null
	var mm: Variant = chunk.get("multimesh")
	return mm as MultiMesh


func _hide_instance(off: bool) -> void:
	var mm := _mm()
	instance_scale = 0.0001 if off else 1.0
	if mm and index >= 0 and index < mm.instance_count:
		mm.set_instance_transform(index, local_xf.scaled_local(Vector3.ONE * instance_scale))
	_set_twins(instance_scale)


## A MeshInstance3D copy of the plant at its place (same mesh and materials).
func _make_copy() -> MeshInstance3D:
	var mm := _mm()
	if mm == null or mm.mesh == null:
		return null
	var mi := MeshInstance3D.new()
	mi.mesh = mm.mesh
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	chunk.add_child(mi)
	mi.transform = local_xf
	return mi


## A small tree tips over away from the player and sinks; a big one shrinks away.
func _fall(toward: Vector3) -> void:
	var mi := _make_copy()
	if mi == null:
		return
	var tw := mi.create_tween()
	if bool(def.get("fall", true)):
		var away := global_position - toward
		away.y = 0.0
		if away.length() < 0.1:
			away = Vector3(1, 0, 0)
		var axis := Vector3.UP.cross(away.normalized()).normalized()
		var start := mi.global_transform
		tw.tween_method(func(a: float) -> void:
			if is_instance_valid(mi):
				var b := Basis(axis, a) * start.basis
				mi.global_transform = Transform3D(b, start.origin), 0.0, deg_to_rad(84.0), 1.1).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
		tw.tween_interval(0.6)
		tw.tween_property(mi, "position:y", mi.position.y - height * 0.4, 0.9)
	else:
		tw.tween_property(mi, "scale", mi.scale * 0.02, 1.2).set_ease(Tween.EASE_IN)
	tw.tween_callback(mi.queue_free)


func _dull(on: bool) -> void:
	if on:
		_copy = _make_copy()
		if _copy:
			var mat := StandardMaterial3D.new()
			mat.albedo_color = DULL
			mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
			mat.roughness = 1.0
			_copy.material_override = mat
	elif _copy and is_instance_valid(_copy):
		_copy.queue_free()
		_copy = null


func _stub(on: bool) -> void:
	if on:
		_copy = _make_copy()
		if _copy:
			var tw := _copy.create_tween()
			tw.tween_property(_copy, "scale", _copy.scale * Vector3(1.0, 0.18, 1.0), 0.4)
	elif _copy and is_instance_valid(_copy):
		_copy.queue_free()
		_copy = null


## Grows (plants, trees) or brightens (rocks) back in over a second.
func _grow_back() -> void:
	var mm := _mm()
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		instance_scale = maxf(k, 0.0001)
		_set_twins(instance_scale)
		if mm and is_instance_valid(chunk) and index >= 0 and index < mm.instance_count:
			mm.set_instance_transform(index, local_xf.scaled_local(Vector3.ONE * instance_scale)), 0.05, 1.0, 1.0).set_ease(Tween.EASE_OUT).set_trans(Tween.TRANS_BACK)


func _set_twins(s: float) -> void:
	for tw: Array in twins:
		var ch := tw[0] as Node
		if ch == null or not is_instance_valid(ch):
			continue
		var tmm: Variant = ch.get("multimesh")
		if tmm is MultiMesh and int(tw[1]) < (tmm as MultiMesh).instance_count:
			(tmm as MultiMesh).set_instance_transform(int(tw[1]), (tw[2] as Transform3D).scaled_local(Vector3.ONE * s))


func _shake() -> void:
	var mm := _mm()
	if mm == null or index < 0 or index >= mm.instance_count:
		return
	var tw := create_tween()
	tw.tween_method(func(k: float) -> void:
		if is_instance_valid(chunk) and not is_depleted:
			var wob := Basis(Vector3(1, 0, 0), sin(k * TAU * 2.0) * 0.04 * (1.0 - k))
			mm.set_instance_transform(index, Transform3D(local_xf.basis * wob, local_xf.origin)), 0.0, 1.0, 0.4)


func _make_ripples() -> void:
	_ripples = Node3D.new()
	_ripples.name = "ripples"
	add_child(_ripples)
	for i: int in 3:
		var ring := MeshInstance3D.new()
		var t := TorusMesh.new()
		t.inner_radius = 0.45 + i * 0.35
		t.outer_radius = 0.52 + i * 0.35
		t.rings = 24
		t.ring_segments = 6
		ring.mesh = t
		ring.scale = Vector3(1, 0.08, 1)
		ring.position.y = 0.05
		var mat := StandardMaterial3D.new()
		mat.albedo_color = Color(0.85, 0.97, 1.0, 0.75 - i * 0.2)
		mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		ring.material_override = mat
		ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		_ripples.add_child(ring)
	for i: int in 4:
		var b := MeshInstance3D.new()
		var s := SphereMesh.new()
		s.radius = 0.06
		s.height = 0.12
		b.mesh = s
		b.position = Vector3(cos(i * 1.7) * 0.5, 0.08, sin(i * 1.7) * 0.5)
		var m := StandardMaterial3D.new()
		m.albedo_color = Color(0.9, 1.0, 1.0)
		m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		b.material_override = m
		_ripples.add_child(b)


## The fishing bite cue: a splash (the ripples jump and a burst of droplets rises).
func splash() -> void:
	_splash_t = 0.6
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 40
	p.lifetime = 0.8
	p.explosiveness = 0.9
	p.direction = Vector3.UP
	p.spread = 35.0
	p.initial_velocity_min = 3.0
	p.initial_velocity_max = 5.0
	p.gravity = Vector3(0, -9.8, 0)
	var s := SphereMesh.new()
	s.radius = 0.09
	s.height = 0.18
	p.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(0.85, 0.97, 1.0)
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p.material_override = m
	add_child(p)
	p.position.y = 0.1
	p.emitting = true
	get_tree().create_timer(1.2).timeout.connect(p.queue_free)
