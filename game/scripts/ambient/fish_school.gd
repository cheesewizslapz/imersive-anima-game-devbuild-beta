extends Node3D
## A school of fish in the hub's water (life_v3, Claude, Oct 11, 2026): glinting darts in small schools,
## sail jumpers that now and then leap out, and the slow river giant. The school's centre swims only through
## cells the habitat map marks as fish water (1.2 m deep or more all round; the giant needs 2.5 m), looks a
## few metres ahead and turns smoothly before a bank. Each fish keeps its own place in the school and swims
## a little sine path around it, so the members never touch the terrain. Placed and freed by ambient_life.gd.
## creature-behaviour fix (Oct 14, 2026): each fish sits inside an ambient_critter.gd node, so fish can be hit and
## killed (they drop scales through the Drops autoload, table from the kind's "drop_table"). Far schools think on
## their own beat (set_lod from the spawner) and the school glides smoothly in between; clips keep looping cheaply.

const U := preload("res://scripts/ambient/ambient_util.gd")
const Critter := preload("res://scripts/ambient/ambient_critter.gd")
const LOOK_M := 3.5

var kind: String = ""
var cfg: Dictionary = {}
var hab: RefCounted
var surface_y: float = 0.0
var centre: Vector3
var heading: float = 0.0           # radians, direction of travel in x-z (atan2(x, z))
var members: Array = []            # {node, ap, off: Vector3, depth: float, phase: float, leap: float, leap_t: float}
var animating: bool = true
var deep: bool = false
var leaps: int = 0                 # leaps done (tests read it)
var _rng := RandomNumberGenerator.new()
var _turn_to: float = 0.0
var _think: float = 0.0
var _speed: float = 1.0
var lod_full: bool = true
var lod_interval: float = 0.15
var lod_anim: bool = true
var _lod_set: bool = false
var _gliding: bool = false
var _g_from: Vector3
var _g_to: Vector3
var _g_t: float = 0.0
var lod_anim_step: float = 0.1
var _anim_acc: float = 0.0


func setup(kind_name: String, c: Dictionary, at: Vector3, h: RefCounted, model: String, count: int, seed_v: int, fade_s: float) -> void:
	kind = kind_name
	cfg = c
	hab = h
	_rng.seed = seed_v
	name = "%s_%d" % [kind, seed_v % 100000]
	deep = str(c.get("needs", "fish")) == "deep"
	surface_y = h.water_surface(at.x, at.z)
	centre = Vector3(at.x, surface_y, at.z)
	position = centre
	heading = _rng.randf() * TAU
	_turn_to = heading
	_speed = float(c.get("speed", 1.0))
	var dm: Array = c.get("depth_m", [0.4, 1.0])
	var sc := float(c.get("scale", 1.0))
	var spread := 1.6 if count > 3 else 3.0
	for i in count:
		var m := U.instance_model(model)
		if m == null:
			continue
		var cr: Node3D = Critter.new()
		cr.call("setup", kind, c, self, m, sc)   # the model becomes its child; fish are combat targets too
		add_child(cr)
		U.no_shadow(m)
		var off := Vector3(_rng.randf_range(-spread, spread), 0.0, _rng.randf_range(-spread, spread)) if count > 1 else Vector3.ZERO
		var ap := U.find_ap(m)
		U.play(ap, ["swim", "idle"], true, 0.0, true)
		var lv: Array = c.get("leap_every_s", [])
		members.append({"node": cr, "model": m, "ap": ap, "off": off, "depth": _rng.randf_range(float(dm[0]), float(dm[1])), "phase": _rng.randf() * TAU,
			"leap": _rng.randf_range(float(lv[0]), float(lv[1])) if lv.size() == 2 else -1.0, "leap_t": -1.0})
		cr.position = off + Vector3(0.0, -float(members[-1]["depth"]), 0.0)
		U.grow_in(m, sc, fade_s)


## Level of detail from the spawner (see ambient_pack.gd set_lod).
func set_lod(full: bool, interval: float, anim: bool = true, anim_step: float = 0.1) -> void:
	lod_interval = maxf(interval, 0.02)
	lod_anim_step = maxf(anim_step, 0.0)
	if not _lod_set:
		_lod_set = true
		_think = _rng.randf() * lod_interval   # its own beat
	elif full == lod_full and anim == lod_anim:
		return
	lod_full = full
	lod_anim = anim
	animating = full
	for m: Dictionary in members:
		U.set_lod_anim(m["ap"], full, anim)


func set_animating(on: bool) -> void:
	set_lod(on, lod_interval, true)


func animated_count() -> int:
	return members.size() if lod_full else 0


func cheap_count() -> int:
	return members.size() if (not lod_full and lod_anim) else 0


func lod_cost() -> int:
	return members.size()


func _water_ok(x: float, z: float) -> bool:
	return hab.fishable(x, z, deep)


## True when every fish of the school is over fish water (tests use it).
func all_in_water() -> bool:
	for m: Dictionary in members:
		var p: Vector3 = (m["node"] as Node3D).global_position
		if float(m["leap_t"]) >= 0.0:
			continue
		if not hab.code_at(p.x, p.z) in [1, 2, 4]:
			return false
		if p.y > surface_y + 0.05 or p.y < hab.ground_y(p.x, p.z) + 0.1:
			return false
	return true


func _process(delta: float) -> void:
	if lod_full:
		_gliding = false
		_swim(delta)
		return
	# far: think on the beat, glide the school in between
	_think -= delta
	if _think <= 0.0:
		var dt := lod_interval - _think
		_think = lod_interval
		var vis := position
		_swim(dt)
		_g_from = vis if _gliding else position
		_g_to = position
		_g_t = 0.0
		_gliding = true
		position = _g_from
	if lod_anim:
		_anim_acc += delta
		if _anim_acc >= lod_anim_step:
			for m: Dictionary in members:
				if m["ap"]:
					(m["ap"] as AnimationPlayer).advance(_anim_acc)
			_anim_acc = 0.0
	if _gliding:
		_g_t += delta
		position = _g_from.lerp(_g_to, clampf(_g_t / lod_interval, 0.0, 1.0))


## One swim step of the school and its members.
func _swim(delta: float) -> void:
	# steer: look ahead along the heading and a little to each side; turn away from banks
	var fwd := Vector3(sin(heading), 0.0, cos(heading))
	var ahead := centre + fwd * LOOK_M
	if not _water_ok(ahead.x, ahead.z) or _rng.randf() < 0.004:
		var best := heading + PI
		for k in 10:
			var a := heading + (float(k + 1) / 10.0) * PI * (1.0 if k % 2 == 0 else -1.0)
			var q := centre + Vector3(sin(a), 0.0, cos(a)) * LOOK_M
			if _water_ok(q.x, q.z):
				best = a
				break
		_turn_to = best
	heading = lerp_angle(heading, _turn_to, 1.0 - exp(-1.6 * delta))
	if absf(wrapf(_turn_to - heading, -PI, PI)) < 0.05:
		_turn_to = heading
	fwd = Vector3(sin(heading), 0.0, cos(heading))
	var np := centre + fwd * _speed * delta
	if _water_ok(np.x, np.z):
		centre = np
	position = centre
	# members
	var t := Time.get_ticks_msec() * 0.001
	var cs := cos(heading)
	var sn := sin(heading)
	for m: Dictionary in members:
		var n: Node3D = m["node"]
		var off: Vector3 = m["off"]
		var ph := float(m["phase"])
		var rot := Vector3(off.x * cs + off.z * sn, 0.0, -off.x * sn + off.z * cs)
		var wob := Vector3(sin(t * 0.9 + ph) * 0.35, sin(t * 1.3 + ph) * 0.12, cos(t * 0.7 + ph) * 0.35)
		var target := rot + wob + Vector3(0.0, -float(m["depth"]), 0.0)
		if float(m["leap_t"]) >= 0.0:
			_leap_step(m, n, target, delta)
			continue
		var gp := centre + target
		# never below the bed: keep at least 0.15 m above the ground, and under the surface
		var bed: float = hab.ground_y(gp.x, gp.z)
		if gp.y < bed + 0.15:
			target.y = bed + 0.15 - centre.y
		target.y = minf(target.y, -0.12)
		var old := n.position
		n.position = old.lerp(target, 1.0 - exp(-2.5 * delta))
		var mv := n.position - old
		var yaw := atan2(mv.x, mv.z) if Vector2(mv.x, mv.z).length() > 0.0005 else heading
		n.rotation.y = lerp_angle(n.rotation.y, yaw, 1.0 - exp(-5.0 * delta))
		if float(m["leap"]) > 0.0 and animating:
			m["leap"] = float(m["leap"]) - delta
			if float(m["leap"]) <= 0.0:
				var ahead2 := global_position + n.position + fwd * 3.0
				if _water_ok(ahead2.x, ahead2.z):
					m["leap_t"] = 0.0
					m["leap_from"] = n.position
					leaps += 1
					U.play(m["ap"], ["jump", "swim"], false, 0.1)
				var lv: Array = cfg.get("leap_every_s", [8.0, 16.0])
				m["leap"] = _rng.randf_range(float(lv[0]), float(lv[1]))


## A leap: an arc 3 m forward and about 1.1 m over the surface, then back to its place in the school.
func _leap_step(m: Dictionary, n: Node3D, target: Vector3, delta: float) -> void:
	var dur := 1.1
	var lt := float(m["leap_t"]) + delta / dur
	m["leap_t"] = lt
	var from: Vector3 = m["leap_from"]
	var fwd := Vector3(sin(heading), 0.0, cos(heading))
	var f := clampf(lt, 0.0, 1.0)
	var p := from.lerp(target + fwd * 3.0, f)
	p.y = lerpf(from.y, target.y, f) + sin(f * PI) * (1.1 + float(m["depth"]))
	n.position = p
	n.rotation.y = heading
	n.rotation.x = lerpf(-0.7, 0.7, f)
	if lt >= 1.0:
		m["leap_t"] = -1.0
		n.rotation.x = 0.0
		U.play(m["ap"], ["swim", "idle"], true, 0.2)


func leave() -> void:
	set_process(false)
	var tw := create_tween().set_parallel(true)
	for m: Dictionary in members:
		tw.tween_property(m["node"], "scale", Vector3.ONE * 0.01, 0.5)
	tw.chain().tween_callback(queue_free)
