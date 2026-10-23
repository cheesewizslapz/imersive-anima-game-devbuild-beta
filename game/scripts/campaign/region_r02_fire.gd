extends Node3D
## Depot fire, MQ06 (build-1-40 D3, 2026-10-20, PROVISIONAL, UNTESTED: written in light mode, never run).
## Mounted from scripts/hub_main.gd _ready, after the D2 depot and before the npc spawner:
##   (load("res://scripts/campaign/region_r02_fire.gd") as GDScript).call("mount", self)
## Light mode: no new assets. Fire is greybox (emissive boxes, a flickering light, a smoke column of boxes).
## What it does (only in an adventure):
##   - MQ06_03 (kill 4 HUM_IVEN_ENFORCER, surrender accepted at 10 %): the encounter would auto-spawn on the D02 door;
##     this module turns auto off and starts it on the depot work approach (APPROACH_LOCAL from D02) when the player
##     comes within ENCOUNTER_M. A surrender resolves an individual and reports the kill (encounter_director._report).
##   - MQ06_04 (interact OBJ_MQ06_FIRE_A/B/C): shows the three fire points (from MQ06_03 on, so the smoke is seen during
##     the fight) and puts out the nearest lit one each time MQ06_04 makes progress. The interaction itself is the
##     spawner's quest object; this module only draws the fire.
##   - MQ06_05 (CR005 Vharok, retreat_at 0.3 in the stage spec): drive-off, not a kill farm. Auto off; this module
##     starts it on the escape corridor (CORRIDOR_LOCAL from D02, away from the trapped workers at the door). The
##     director reports retreat as the objective event (no kill XP or corpse loot, canon OPEN_RETRY). CR005 has no
##     habitat row: it is only ever spawned here, never as an ambient creature.
## MQ06_01/02/06, sides S04, S08, S18, S20, S23, S80 and D03 Underford Cistern need nothing here: QuestRunner, the spawner,
## dungeon_instance.gd (D03 door, rooms, 'Active room only' reset) and grave_service.gd (GRAVE_D03) report them.

const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const SELF_PATH := "res://scripts/campaign/region_r02_fire.gd"
const NODE_NAME := "DepotFireR02"
const QUEST := "MQ06"
const SITE := "D02"
const SITE_FALLBACK := Vector3(2917.26, 61.9, 2089.55)   ## back-solved from OBJ_MQ06_FIRE_A (6 m at 57 deg); PROVISIONAL
const FIRES: Array[String] = ["OBJ_MQ06_FIRE_A", "OBJ_MQ06_FIRE_B", "OBJ_MQ06_FIRE_C"]
const FIRE_RECORD := "MQ06_04"
const FIRE_SHOW_FROM: Array[String] = ["MQ06_03", "MQ06_04"]
const ENF_RECORD := "MQ06_03"
const ENF_ENC := "ENC_MQ06_03_ENFORCERS"
const APPROACH_LOCAL := Vector2(24.0, 22.0)      ## toward SET02_BLOCK05 (the work approach); PROVISIONAL
const VHAROK_RECORD := "MQ06_05"
const VHAROK_ENC := "ENC_MQ06_05_VHAROK"
const CORRIDOR_LOCAL := Vector2(-30.0, 26.0)     ## escape corridor, away from the door; PROVISIONAL
const ENCOUNTER_M := 70.0
const POLL_S := 0.5

var fires: Dictionary = {}          ## object id -> {node: Node3D, light: OmniLight3D, lit: bool, pos: Vector3}
var encounter_spots: Dictionary = {}
var told: Dictionary = {}
var notes: Array[String] = []
var _poll: float = 0.0
var _t: float = 0.0
var _connected: bool = false


static func mount(host: Node) -> Node3D:
	var have := host.get_node_or_null(NodePath(NODE_NAME)) as Node3D
	if have:
		return have
	var s := load(SELF_PATH) as GDScript
	var n := s.new() as Node3D
	host.add_child(n)
	return n


func _ready() -> void:
	name = NODE_NAME
	top_level = true
	global_transform = Transform3D.IDENTITY


# --- helpers -------------------------------------------------------------------------------------------------------

func _qr() -> Node:
	return get_node_or_null(^"/root/QuestRunner")


func _director() -> Node:
	var drops := get_node_or_null(^"/root/Drops")
	return drops.call("encounters") as Node if drops and drops.has_method("encounters") else null


func _site(id: String, fallback: Vector3) -> Vector3:
	var qr := _qr()
	var v: Variant = qr.call("site_position", id) if qr else null
	return v as Vector3 if v is Vector3 else fallback


func _flash(text: String) -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	var hud: Node = scene.get("hud") as Node if scene and scene.get("hud") is Node else null
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.5)


func _tell_once(key: String, text: String) -> void:
	if not told.has(key):
		told[key] = true
		_flash(text)


func _local(local: Vector2) -> Vector3:
	var c := _site(SITE, SITE_FALLBACK)
	return Vector3(c.x + local.x, c.y, c.z + local.y)


func _mat(c: Color, emit: float) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	if c.a < 1.0:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED if emit > 0.0 else BaseMaterial3D.SHADING_MODE_PER_PIXEL
	return m


func _box(parent: Node3D, at: Vector3, size: Vector3, mat: Material, nm: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	mi.visibility_range_end = 300.0
	parent.add_child(mi)
	mi.position = at
	return mi


# --- fire points ---------------------------------------------------------------------------------------------------

func _build_fire(id: String) -> void:
	var at := _site(id, Vector3.INF)
	if at == Vector3.INF:
		notes.append("no position for " + id)
		return
	var n := Node3D.new()
	n.name = "Fire_" + id
	add_child(n)
	n.global_position = at
	# 2026-10-23 VFX pass: particle flames, a leaning smoke column and embers replace the greybox boxes; a crackle loop
	n.add_child(_particles("Flames", 70, 0.9, Vector3(0.7, 0.2, 0.7), Vector3(0, 2.6, 0), 0.9, Color(1.0, 0.55, 0.15), Color(1.0, 0.2, 0.02, 0.0), true, 0.9))
	n.add_child(_particles("Core", 30, 0.6, Vector3(0.35, 0.1, 0.35), Vector3(0, 1.8, 0), 0.6, Color(1.0, 0.9, 0.5), Color(1.0, 0.5, 0.1, 0.0), true, 0.5))
	var smoke := _particles("Smoke", 40, 6.0, Vector3(0.8, 0.3, 0.8), Vector3(0.5, 1.6, 0.2), 2.6, Color(0.32, 0.3, 0.29, 0.4), Color(0.45, 0.45, 0.45, 0.0), false, 4.0, 2.4)
	smoke.position = Vector3(0.0, 1.8, 0.0)
	n.add_child(smoke)
	n.add_child(_particles("Embers", 24, 2.5, Vector3(0.6, 0.2, 0.6), Vector3(0, 3.5, 0), 0.07, Color(1.0, 0.7, 0.2), Color(1.0, 0.3, 0.0, 0.0), true, 0.03))
	var snd := AudioStreamPlayer3D.new()
	snd.name = "Crackle"
	snd.bus = &"Effects"
	snd.max_distance = 35.0
	snd.unit_size = 5.0
	var st: AudioStream = load("res://assets/audio/campaign/spot_fire.ogg") as AudioStream if ResourceLoader.exists("res://assets/audio/campaign/spot_fire.ogg") else null
	if st is AudioStreamOggVorbis:
		(st as AudioStreamOggVorbis).loop = true
	snd.stream = st
	n.add_child(snd)
	snd.position = Vector3(0, 0.8, 0)
	var l := OmniLight3D.new()
	l.name = "FireLight"
	l.light_color = Color(1.0, 0.55, 0.2)
	l.light_energy = 3.0
	l.omni_range = 12.0
	l.shadow_enabled = false
	n.add_child(l)
	l.position = Vector3(0.0, 1.6, 0.0)
	var lab := Label3D.new()
	lab.text = "STAND-IN: depot fire (greybox)"
	lab.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lab.pixel_size = 0.005
	lab.font_size = 36
	lab.outline_size = 8
	lab.modulate = Color(1.0, 0.85, 0.2)
	lab.visibility_range_end = 40.0
	n.add_child(lab)
	lab.position = Vector3(0.0, 3.0, 0.0)
	n.visible = false
	fires[id] = {"node": n, "light": l, "lit": true, "pos": at}


## One billboarded particle layer (CPU particles: no GPU readback, works headless and on every renderer).
func _particles(nm: String, amount: int, life: float, box: Vector3, vel: Vector3, size: float, c0: Color, c1: Color,
		glow: bool, size_end: float = 0.0, spread_v: float = 0.4) -> CPUParticles3D:
	var p := CPUParticles3D.new()
	p.name = nm
	p.amount = amount
	p.lifetime = life
	p.preprocess = life   # start mid-burn: every particle slot is live when the fire is first seen
	p.randomness = 0.5
	p.emission_shape = CPUParticles3D.EMISSION_SHAPE_BOX
	p.emission_box_extents = box
	p.direction = vel.normalized()
	p.spread = 18.0
	p.initial_velocity_min = vel.length() * (1.0 - spread_v * 0.5)
	p.initial_velocity_max = vel.length() * (1.0 + spread_v * 0.5)
	p.gravity = Vector3(0.0, 0.6 if glow else 0.25, 0.0)
	p.scale_amount_min = size * 0.7
	p.scale_amount_max = size * 1.2
	var curve := Curve.new()
	curve.add_point(Vector2(0.0, 1.0))
	curve.add_point(Vector2(1.0, (size_end / size) if size_end > 0.0 else 0.2))
	p.scale_amount_curve = curve
	var g := Gradient.new()
	g.set_color(0, Color(c0.r, c0.g, c0.b, 0.0))   # every puff fades in (no hard-edged sprite on its first frame)
	g.set_color(1, c1)
	g.add_point(0.12, c0)
	p.color_ramp = g
	var q := QuadMesh.new()
	q.size = Vector2(1.0, 1.0)
	var m := StandardMaterial3D.new()
	m.albedo_texture = _soft_dot()
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	m.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	m.billboard_keep_scale = true   # without it every billboard draws at 1 m, whatever the particle scale
	m.vertex_color_use_as_albedo = true
	m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	if glow:
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	m.cull_mode = BaseMaterial3D.CULL_DISABLED
	q.material = m
	p.mesh = q
	p.visibility_range_end = 220.0
	return p


static var _dot: GradientTexture2D = null


## A soft round sprite (white centre fading to clear), shared by every fire particle layer.
static func _soft_dot() -> GradientTexture2D:
	if _dot == null:
		var g := Gradient.new()
		g.set_color(0, Color(1, 1, 1, 1))
		g.set_color(1, Color(1, 1, 1, 0))
		g.add_point(0.45, Color(1, 1, 1, 0.55))
		_dot = GradientTexture2D.new()
		_dot.gradient = g
		_dot.fill = GradientTexture2D.FILL_RADIAL
		_dot.fill_from = Vector2(0.5, 0.5)
		_dot.fill_to = Vector2(0.5, 0.0)
		_dot.width = 64
		_dot.height = 64
	return _dot


func _ensure_fires() -> void:
	if fires.size() == FIRES.size():
		return
	for id: String in FIRES:
		if not fires.has(id):
			_build_fire(id)


func _on_progress(record_id: String, _cur: int, _need: int) -> void:
	if record_id != FIRE_RECORD:
		return
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var best := ""
	var best_d := INF
	for id: String in fires.keys():
		var f: Dictionary = fires[id]
		if not bool(f["lit"]):
			continue
		var d := RouteFollower._flat(p.global_position, f["pos"] as Vector3) if p else 0.0
		if d < best_d:
			best_d = d
			best = id
	if best != "":
		_put_out(best)


## The last fire's press completes MQ06_04 without a progress signal: every fire still lit goes out then.
func _on_completed(record_id: String, _res: Dictionary) -> void:
	if record_id != FIRE_RECORD:
		return
	for id: String in fires.keys():
		if bool((fires[id] as Dictionary)["lit"]):
			_put_out(id)


func _put_out(id: String) -> void:
	var f: Dictionary = fires.get(id, {})
	if f.is_empty():
		return
	f["lit"] = false
	var n := f["node"] as Node3D
	if is_instance_valid(n):
		# the last breath: a white steam puff where the fire was (dust slam from combat_fx, reused)
		var fx: Object = (load("res://scripts/combat/combat_fx.gd") as GDScript).new()
		fx.call("slam", get_tree(), n.global_position, 0.6, 2.5)
		n.visible = false
		var c := n.get_node_or_null(^"Crackle") as AudioStreamPlayer3D
		if c:
			c.stop()
	_flash("Fire point out.")


func _show_fires(on: bool) -> void:
	for id: String in fires.keys():
		var f: Dictionary = fires[id]
		var n := f["node"] as Node3D
		if is_instance_valid(n):
			n.visible = on and bool(f["lit"])
			var c := n.get_node_or_null(^"Crackle") as AudioStreamPlayer3D
			if c and c.playing != n.visible:
				if n.visible:
					c.play()
				else:
					c.stop()


# --- per frame -----------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	_t += delta
	for id: String in fires.keys():   # flicker
		var f: Dictionary = fires[id]
		if bool(f["lit"]) and is_instance_valid(f["light"]):
			(f["light"] as OmniLight3D).light_energy = 2.6 + 0.6 * sin(_t * 11.0 + float(id.hash() % 7))
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var c := get_node_or_null(^"/root/Campaign")
	var qr := _qr()
	if c == null or qr == null or not bool(c.call("is_active")):
		_show_fires(false)
		return
	if not _connected and qr.has_signal("record_progress"):
		qr.connect("record_progress", _on_progress)
		qr.connect("record_completed", _on_completed)
		_connected = true
	var ed := _director()
	if ed != null:   # every poll: the director may reload its specs
		ed.call("set_auto", ENF_ENC, false)
		ed.call("set_auto", VHAROK_ENC, false)
	var cur := str(qr.call("current_record", QUEST))
	# fires: seen from the enforcer fight until MQ06_04 is done
	if FIRE_SHOW_FROM.has(cur):
		_ensure_fires()
		_show_fires(true)
	else:
		_show_fires(false)
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null or ed == null:
		return
	if cur == ENF_RECORD:
		_start(ed, ENF_ENC, _local(APPROACH_LOCAL), p,
			"Iven's enforcers hold the work approach. They are paid, not possessed: let them surrender.")
	elif cur == VHAROK_RECORD:
		_start(ed, VHAROK_ENC, _local(CORRIDOR_LOCAL), p,
			"Draw Vharok away from the workers. Drive it off: it breaks off when badly hurt.")


func _start(ed: Node, enc: String, at: Vector3, p: Node3D, text: String) -> void:
	if bool(ed.call("is_encounter_resolved", enc)):
		return
	if RouteFollower._flat(p.global_position, at) > ENCOUNTER_M:
		return
	# re-activate each poll while unresolved: activate() skips live or resolved individuals, so a reload or a
	# despawn brings back only the ones still standing
	var got: Array = ed.call("activate", enc, at)
	if not got.is_empty():
		encounter_spots[enc] = at
		_tell_once(enc, text)
