extends Node3D
## A small group of ambient creatures (life_v3, Claude, Oct 11, 2026): waders on the banks, grazers in open
## valleys, foragers in the far jungle, flyers over the plateau, crawlers at night. Placed and freed by
## ambient_life.gd. No physics: the ground height comes from Terrain3D, and each member wanders around the
## pack's home, staying in its habitat.
## creature-behaviour fix (Oct 14, 2026):
## - Every member is a combat target: its model sits inside an ambient_critter.gd node (hit, it flashes and runs off,
##   or fights back if its kind is "defensive"; killed, it drops crafting materials through the Drops autoload, from
##   its kind's "drop_table" in data/life/ambient_kinds.json, and comes back at the pack's home after a while).
## - Far members no longer jump: the spawner gives the pack a lower think rate (set_lod), each member thinks on its
##   own staggered beat, and between beats it glides smoothly to where its last thought put it. Their walk or idle
##   clip keeps playing at the lower rate (a cheap manual advance) instead of freezing.

const U := preload("res://scripts/ambient/ambient_util.gd")
const Critter := preload("res://scripts/ambient/ambient_critter.gd")

var kind: String = ""
var cfg: Dictionary = {}
var hab: RefCounted        # habitat_map.gd
var home: Vector3
var members: Array = []    # {node (the critter), model, ap, goal, wait, speed, moving, phase, + the glide fields}
var animating: bool = true # true = full rate (every frame); the spawner's max_animated counts these
var lod_full: bool = true
var lod_interval: float = 0.15
var lod_anim: bool = true  # far but still animated (cheap loop); false = frozen pose (over the cheap budget)
var lod_anim_step: float = 0.1   # far: seconds between clip advances (the clip runs at about 10 frames a second)
var _lod_set: bool = false
var _rng := RandomNumberGenerator.new()
var _flyer: bool = false


func setup(kind_name: String, c: Dictionary, at: Vector3, h: RefCounted, model: String, count: int, seed_v: int, fade_s: float) -> void:
	kind = kind_name
	cfg = c
	hab = h
	home = at
	name = "%s_%d" % [kind, seed_v % 100000]
	_rng.seed = seed_v
	_flyer = c.has("fly_m")
	position = Vector3(at.x, 0.0, at.z)
	var sc := float(c.get("scale", 1.0))
	for i in count:
		var m := U.instance_model(model)
		if m == null:
			continue
		var cr: Node3D = Critter.new()
		cr.call("setup", kind, c, self, m, sc)   # the model becomes its child; it joins group combat_target
		add_child(cr)
		var off := Vector3(_rng.randf_range(-4.0, 4.0), 0.0, _rng.randf_range(-4.0, 4.0)) if i > 0 else Vector3.ZERO
		var p := at + off
		if not _flyer and not _ok(p):
			p = at
		p.y = _height(p)
		cr.global_position = p
		cr.rotation.y = _rng.randf() * TAU
		if sc < 0.8 or str(c.get("time", "")) == "night":
			U.no_shadow(m)
		var ap := U.find_ap(m)
		U.play(ap, ["idle"], true, 0.0, true)
		members.append({"node": cr, "model": m, "ap": ap, "goal": p, "wait": _rng.randf_range(0.5, 4.0),
			"speed": float(c.get("speed", 1.0)) * _rng.randf_range(0.8, 1.2), "moving": false, "phase": _rng.randf() * TAU,
			"acc": 0.0, "aacc": 0.0, "gliding": false, "g_from": p, "g_to": p, "g_t": 0.0, "yaw_from": 0.0, "yaw_to": 0.0})
		U.grow_in(m, sc, fade_s)


func _ok(p: Vector3) -> bool:
	return hab.matches(p.x, p.z, str(cfg.get("habitat", "any_dry"))) or (str(cfg.get("habitat", "")) == "open" and hab.is_dry(p.x, p.z) and not hab.has_flag(p.x, p.z, 16))


func _height(p: Vector3) -> float:
	var g: float = hab.ground_y(p.x, p.z)
	if _flyer:
		var fm: Array = cfg.get("fly_m", [14.0, 26.0])
		var ws: float = hab.water_surface(p.x, p.z)
		var w := maxf(g, ws) if not is_nan(ws) else g
		return w + lerpf(float(fm[0]), float(fm[1]), 0.5 + 0.5 * sin(p.x * 0.031 + p.z * 0.027))
	return g


## The spawner's level of detail: full = think and animate every frame; otherwise think every `interval` seconds
## (each member on its own beat) and glide in between; anim = keep the clip looping, advanced every anim_step seconds
## (false: hold the pose).
func set_lod(full: bool, interval: float, anim: bool = true, anim_step: float = 0.1) -> void:
	lod_interval = maxf(interval, 0.02)
	lod_anim_step = maxf(anim_step, 0.0)
	if not _lod_set:
		_lod_set = true
		for m: Dictionary in members:
			m["acc"] = _rng.randf() * lod_interval   # staggered: members never think on the same frame
			m["aacc"] = _rng.randf() * lod_anim_step
	elif full == lod_full and anim == lod_anim:
		return
	lod_full = full
	lod_anim = anim
	animating = full
	for m: Dictionary in members:
		U.set_lod_anim(m["ap"], full, anim)


## Old switch (kept for callers that only know on/off): off now means the cheap far mode, not a frozen pose.
func set_animating(on: bool) -> void:
	set_lod(on, lod_interval, true)


func animated_count() -> int:
	return members.size() if lod_full else 0


## Members animating at the cheap far rate (the spawner's max_cheap_animated counts these).
func cheap_count() -> int:
	return members.size() if (not lod_full and lod_anim) else 0


func lod_cost() -> int:
	return members.size()


## A member that was hit is running off or fighting back: it thinks every frame until it calms down.
func _busy(cr: Node) -> bool:
	return float(cr.get("flee_t")) > 0.0 or float(cr.get("aggro_t")) > 0.0


func _process(delta: float) -> void:
	for m: Dictionary in members:
		var cr: Node3D = m["node"]
		if not is_instance_valid(cr) or bool(cr.get("dead")):
			continue
		if lod_full or _busy(cr):
			if bool(m["gliding"]):
				_glide_finish(m, cr)
			_step(m, delta)
			continue
		m["acc"] = float(m["acc"]) + delta
		if float(m["acc"]) >= lod_interval:
			var dt := float(m["acc"])
			m["acc"] = 0.0
			var vis := cr.global_position
			var vyaw := cr.rotation.y
			if bool(m["gliding"]):
				cr.global_position = m["g_to"]   # think from the true spot, not the one the eye sees
				cr.rotation.y = float(m["yaw_to"])
			_step(m, dt)
			m["g_from"] = vis
			m["g_to"] = cr.global_position
			m["yaw_from"] = vyaw
			m["yaw_to"] = cr.rotation.y
			m["g_t"] = 0.0
			m["gliding"] = true
			cr.global_position = vis
			cr.rotation.y = vyaw
		if lod_anim and m["ap"]:
			m["aacc"] = float(m["aacc"]) + delta
			if float(m["aacc"]) >= lod_anim_step:
				(m["ap"] as AnimationPlayer).advance(float(m["aacc"]))
				m["aacc"] = 0.0
		if bool(m["gliding"]):
			m["g_t"] = float(m["g_t"]) + delta
			var f := clampf(float(m["g_t"]) / lod_interval, 0.0, 1.0)
			cr.global_position = (m["g_from"] as Vector3).lerp(m["g_to"], f)
			cr.rotation.y = lerp_angle(float(m["yaw_from"]), float(m["yaw_to"]), f)


func _glide_finish(m: Dictionary, cr: Node3D) -> void:
	cr.global_position = m["g_to"]
	cr.rotation.y = float(m["yaw_to"])
	m["gliding"] = false


func _step(m: Dictionary, delta: float) -> void:
	var n: Node3D = m["node"]
	var p := n.global_position
	# hit: run from the attacker (fast), or a "defensive" kind goes for whoever hit it
	if float(n.get("flee_t")) > 0.0:
		var away := LifeUtil.flat(p - (n.get("flee_from") as Vector3))
		if away.length() < 0.1:
			away = Vector3(_rng.randf_range(-1.0, 1.0), 0.0, 1.0)
		m["goal"] = p + away.normalized() * 6.0
		m["wait"] = 0.0
		_move(m, n, p, float(m["speed"]) * 3.0, delta, ["run", "walk", "move"])
		return
	var ag: Variant = n.get("aggro")
	if ag is Node3D and is_instance_valid(ag) and float(n.get("aggro_t")) > 0.0:
		var tp := (ag as Node3D).global_position
		m["wait"] = 0.0
		if LifeUtil.flat_distance(tp, p) > float(n.get("reach_m")) * 0.8:
			m["goal"] = tp
			_move(m, n, p, float(m["speed"]) * 2.5, delta, ["run", "walk", "move"])
		else:
			n.rotation.y = lerp_angle(n.rotation.y, U.yaw(LifeUtil.flat(tp - p)), 1.0 - exp(-6.0 * delta))
		return
	if float(m["wait"]) > 0.0:
		m["wait"] = float(m["wait"]) - delta
		if _flyer:
			m["wait"] = 0.0
		elif m["moving"]:
			m["moving"] = false
			U.play(m["ap"], ["eat", "sniff", "idle"] if _rng.randf() < 0.5 else ["idle"])
		if float(m["wait"]) > 0.0:
			return
		m["goal"] = _new_goal(p)
	_move(m, n, p, float(m["speed"]), delta, ["swim", "walk", "move"] if _flyer else ["walk", "move"])


func _move(m: Dictionary, n: Node3D, p: Vector3, speed: float, delta: float, clips: Array) -> void:
	var g: Vector3 = m["goal"]
	var to := Vector3(g.x - p.x, 0.0, g.z - p.z)
	var dist := to.length()
	if dist < 0.4:
		m["wait"] = _rng.randf_range(2.0, 7.0)
		return
	if not m["moving"]:
		m["moving"] = true
		U.play(m["ap"], clips)
	var dir := to / dist
	var step := minf(speed * delta, dist)
	var np := p + dir * step
	if not _flyer and not _ok(np):
		m["goal"] = _new_goal(p)
		return
	var ty := _height(np)
	np.y = lerpf(p.y, ty, 1.0 - exp(-(1.5 if _flyer else 10.0) * delta)) if absf(ty - p.y) < 8.0 else ty
	n.global_position = np
	n.rotation.y = lerp_angle(n.rotation.y, U.yaw(dir), 1.0 - exp(-(1.2 if _flyer else 4.0) * delta))
	if _flyer:
		n.rotation.z = lerpf(n.rotation.z, clampf(wrapf(U.yaw(dir) - n.rotation.y, -PI, PI) * 0.6, -0.4, 0.4), 1.0 - exp(-2.0 * delta))


func _new_goal(p: Vector3) -> Vector3:
	var r := float(cfg.get("roam_m", 12.0))
	for _i in 8:
		var a := _rng.randf() * TAU
		var d := _rng.randf_range(r * 0.3, r)
		var q := home + Vector3(cos(a) * d, 0.0, sin(a) * d)
		if _flyer or _ok(q):
			return q
	return home if _ok(home) or _flyer else p


## A killed member comes back (ambient_critter.gd calls this after its rest): at the pack's home, idle.
func revive(cr: Node) -> void:
	for m: Dictionary in members:
		if m["node"] != cr:
			continue
		var p := home if (_flyer or _ok(home)) else (cr as Node3D).global_position
		p.y = _height(p)
		(cr as Node3D).global_position = p
		m["goal"] = p
		m["g_to"] = p
		m["gliding"] = false
		m["moving"] = false
		m["wait"] = _rng.randf_range(1.0, 4.0)
		U.play(m["ap"], ["idle"])


## Fades out, then frees itself.
func leave() -> void:
	set_process(false)
	var tw := create_tween().set_parallel(true)
	for m: Dictionary in members:
		tw.tween_property(m["node"], "scale", Vector3.ONE * 0.01, 0.6)
	tw.chain().tween_callback(queue_free)
