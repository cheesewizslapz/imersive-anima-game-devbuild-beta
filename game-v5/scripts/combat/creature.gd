extends Node3D
## Opening creature (first-playable S3, 2026-10-29). A lean replacement for v4.3 scripts/ambient/ambient_monster.gd
## (waypoints stubbed: it stands at its spawn until engaged). Numbers come from canon_creature_adapter.gd.
## States: dormant -> idle (awake, waits for the player) -> chase -> tell (0.95 s, stands still, lowered body)
## -> lunge (2 m straight ahead, ONE hit check per lunge) -> recover (1.2 s) -> chase ... Attacks start at least
## interval_s (2.8 s) apart. Pursuit past leash_m (20 m) from its fight pocket (spawn) -> leash: walks home, full
## health, idle (only an unresolved creature resets). retreats=true: at <= 20 % health it runs to escape_point; on
## arrival it is "retreated" (resolved, no loot, no XP). Health 0 -> "defeated". Resolved creatures never reaggro.
## It never enters the safe wagon bay (no_go centre/radius).
## All timing runs on its own clock in _physics_process (tests may call step() directly).
## Stand-in body: a low, heavy four-legged block shape (STANDIN_<id>), labelled. No collision (never blocks the road).

signal resolved(creature: Node3D, outcome: String)
signal state_changed(creature: Node3D, state: String)
signal attacked(creature: Node3D, hit: bool)

const StandIn := preload("res://scripts/world/standin_actor.gd")
const GROUP := &"hostile_target"
const AGGRO_M := 12.0          ## PROVISIONAL: wake distance (canon gives none for this encounter)
const CHASE_SPEED := 3.6       ## PROVISIONAL: slower than the player's 4.6 m/s walk
const RETREAT_SPEED := 5.0     ## PROVISIONAL
const LUNGE_TIME := 0.25       ## PROVISIONAL: how long the 2 m lunge takes
const LUNGE_START_M := 2.2     ## starts a tell when the player is this close (lunge reach + a little)
const HIT_RADIUS := 0.9        ## the lunge hits when the player is within this of the swept 2 m line

var cfg: Dictionary = {}
var id: String = ""
var display_name: String = ""
var level: int = 1
var max_hp: int = 1
var hp: int = 1
var state: String = "dormant"
var outcome: String = ""       ## "" | "defeated" | "retreated"
var retreats: bool = false
var home: Vector3 = Vector3.ZERO
var escape_point: Vector3 = Vector3.ZERO
var no_go_centre: Vector3 = Vector3(1e9, 0, 0)
var no_go_radius: float = 0.0
var player: Node3D = null
var ground: Callable = Callable()      ## (x, z) -> y
var hurt_player: Callable = Callable() ## (amount, creature) -> damage taken
var clock: float = 0.0
var state_t: float = 0.0
var last_attack_t: float = -100.0
var stagger_left: float = 0.0
var lunge_from: Vector3 = Vector3.ZERO
var lunge_dir: Vector3 = Vector3.FORWARD
var lunge_hit_done: bool = false
var events: Array[String] = []         ## "<state>@<clock>" (tests read it)
var body: Node3D = null


func configure(p_cfg: Dictionary, at: Vector3, p_name: String) -> void:
	cfg = p_cfg
	id = str(cfg.id)
	display_name = p_name
	level = int(cfg.level)
	max_hp = int(cfg.max_hp)
	hp = max_hp
	home = at
	position = at
	name = "Creature_" + id
	body = Node3D.new()
	body.name = "STANDIN_" + id
	add_child(body)
	if cfg.has("model") and ResourceLoader.exists(str(cfg.model)):
		_model_body()
		return
	var dark := Color(0.22, 0.2, 0.17)
	for part: Array in [[Vector3(0.7, 0.55, 1.5), Vector3(0, 0.72, 0)], [Vector3(0.45, 0.42, 0.5), Vector3(0, 0.95, 0.85)],
			[Vector3(0.16, 0.5, 0.16), Vector3(-0.25, 0.25, 0.5)], [Vector3(0.16, 0.5, 0.16), Vector3(0.25, 0.25, 0.5)],
			[Vector3(0.16, 0.5, 0.16), Vector3(-0.25, 0.25, -0.5)], [Vector3(0.16, 0.5, 0.16), Vector3(0.25, 0.25, -0.5)],
			[Vector3(0.12, 0.12, 0.9), Vector3(0, 0.9, -1.1)]]:
		var m := BoxMesh.new()
		m.size = part[0]
		StandIn._part(body, m, part[1], dark, "Part")
	StandIn.label(body, str(cfg.get("label", "%s (Ruvashi scavenger, level %d)" % [p_name, level])), 1.6)


## 2026-10-30: an animated model instead of the box body (for the new creature models as they are made). cfg: model (scene path),
## model_scale, tint, label, anims {state: clip}. Clips loop; the squash tell is milder so the pose still reads.
var anim: AnimationPlayer = null

func _model_body() -> void:
	var m := (load(str(cfg.model)) as PackedScene).instantiate() as Node3D
	m.scale = Vector3.ONE * float(cfg.get("model_scale", 1.0))
	body.add_child(m)
	var tint: Color = cfg.get("tint", Color.WHITE)
	for mi: Node in m.find_children("*", "MeshInstance3D", true, false):
		var mesh := (mi as MeshInstance3D).mesh
		for i: int in mesh.get_surface_count():
			var old := (mi as MeshInstance3D).get_active_material(i)
			if old is StandardMaterial3D:
				var mat := (old as StandardMaterial3D).duplicate() as StandardMaterial3D
				mat.albedo_color *= tint
				mat.roughness = 0.85
				(mi as MeshInstance3D).set_surface_override_material(i, mat)
	var found := m.find_children("*", "AnimationPlayer", true, false)
	if not found.is_empty():
		anim = found[0] as AnimationPlayer
		for clip: String in anim.get_animation_list():
			anim.get_animation(clip).loop_mode = Animation.LOOP_LINEAR if clip != "Attack" else Animation.LOOP_NONE
		_play("idle")
	StandIn.label(body, str(cfg.get("label", display_name)), 1.4)


func _play(s: String) -> void:
	if anim == null:
		return
	var clip := str((cfg.get("anims", {}) as Dictionary).get(s, ""))
	if clip != "" and anim.has_animation(clip):
		anim.play(clip, 0.15)


func _ready() -> void:
	add_to_group(GROUP)


func alive() -> bool:
	return outcome == "" and state != "dormant" and visible


func targetable() -> bool:
	return outcome == "" and visible


func wake() -> void:
	if outcome == "" and state == "dormant":
		visible = true
		_set_state("idle")


func _set_state(s: String) -> void:
	state = s
	state_t = 0.0
	events.append("%s@%.3f" % [s, clock])
	if body != null:
		body.scale = Vector3(1, 0.88 if anim != null else 0.75, 1) if s == "tell" else Vector3.ONE
	_play(s)
	state_changed.emit(self, s)


func _flat_to(p: Vector3) -> Vector3:
	var d := p - global_position
	d.y = 0
	return d


func _move(dir: Vector3, dist: float) -> void:
	if dir.length() < 0.001 or dist <= 0.0:
		return
	var np := global_position + dir.normalized() * dist
	# Never step into the safe wagon bay.
	var off := Vector2(np.x - no_go_centre.x, np.z - no_go_centre.z)
	if no_go_radius > 0.0 and off.length() < no_go_radius:
		var push := off.normalized() * no_go_radius
		np.x = no_go_centre.x + push.x
		np.z = no_go_centre.z + push.y
	if ground.is_valid():
		np.y = float(ground.call(np.x, np.z))
	global_position = np
	rotation.y = atan2(dir.x, dir.z)


## Damage from the player. Returns the damage applied (0 when not hittable).
func take_hit(amount: int, _from: Node3D = null) -> int:
	if outcome != "" or not visible:
		return 0
	if state == "dormant" or state == "idle" or state == "leash":
		_set_state("chase")
	var applied := mini(amount, hp)
	hp -= applied
	if hp <= 0:
		_resolve("defeated")
	elif retreats and hp <= int(floor(max_hp * float(cfg.get("retreat_fraction", 0.2)))) and state != "retreat":
		_set_state("retreat")
	return applied


func stagger(seconds: float) -> void:
	if outcome == "" and state != "retreat":
		stagger_left = maxf(stagger_left, seconds)
		if state == "tell" or state == "lunge":
			_set_state("recover")


func _resolve(o: String) -> void:
	outcome = o
	_set_state(o)
	visible = false
	remove_from_group(GROUP)
	resolved.emit(self, o)


## Puts an UNRESOLVED creature back at its spawn, full health, dormant (encounter reset after a player defeat).
func reset_unresolved() -> void:
	if outcome != "":
		return
	hp = max_hp
	stagger_left = 0.0
	global_position = home
	visible = false
	_set_state("dormant")


func _physics_process(delta: float) -> void:
	step(delta)


func step(dt: float) -> void:
	clock += dt
	state_t += dt
	if outcome != "" or state == "dormant" or player == null:
		return
	if stagger_left > 0.0:
		stagger_left -= dt
		return
	var to_p := _flat_to(player.global_position)
	var from_home := Vector2(global_position.x - home.x, global_position.z - home.z).length()
	match state:
		"idle":
			if to_p.length() <= AGGRO_M:
				_set_state("chase")
		"chase":
			if from_home > float(cfg.leash_m):
				_set_state("leash")
				return
			if to_p.length() <= LUNGE_START_M and clock - last_attack_t >= float(cfg.interval_s):
				last_attack_t = clock
				rotation.y = atan2(to_p.x, to_p.z)
				_set_state("tell")
			elif to_p.length() > LUNGE_START_M * 0.8:
				_move(to_p, minf(CHASE_SPEED * dt, to_p.length() - LUNGE_START_M * 0.8))
		"tell":
			if state_t >= float(cfg.tell_s):
				lunge_from = global_position
				lunge_dir = Vector3(sin(rotation.y), 0, cos(rotation.y))
				lunge_hit_done = false
				_set_state("lunge")
		"lunge":
			var travelled := minf(state_t / LUNGE_TIME, 1.0) * float(cfg.lunge_m)
			var tgt := lunge_from + lunge_dir * travelled
			var face := rotation.y
			_move(tgt - global_position, (tgt - global_position).length())
			rotation.y = face
			if state_t >= LUNGE_TIME:
				if not lunge_hit_done:
					lunge_hit_done = true
					var hit := _segment_distance(player.global_position, lunge_from, lunge_from + lunge_dir * float(cfg.lunge_m)) <= HIT_RADIUS
					if hit and hurt_player.is_valid():
						hurt_player.call(int(cfg.damage), self)
					attacked.emit(self, hit)
					events.append("hit:%s@%.3f" % [str(hit), clock])
				_set_state("recover")
		"recover":
			if state_t >= float(cfg.recover_s):
				_set_state("chase")
		"leash":
			var back := _flat_to(home)
			if back.length() <= 0.3:
				hp = max_hp
				_set_state("idle")
			else:
				_move(back, minf(RETREAT_SPEED * dt, back.length()))
		"retreat":
			var away := _flat_to(escape_point)
			if away.length() <= 0.5:
				_resolve("retreated")
			else:
				_move(away, minf(RETREAT_SPEED * dt, away.length()))


static func _segment_distance(p: Vector3, a: Vector3, b: Vector3) -> float:
	var p2 := Vector2(p.x, p.z)
	var a2 := Vector2(a.x, a.z)
	var b2 := Vector2(b.x, b.z)
	var ab := b2 - a2
	var t := clampf((p2 - a2).dot(ab) / maxf(ab.length_squared(), 0.0001), 0.0, 1.0)
	return p2.distance_to(a2 + ab * t)
