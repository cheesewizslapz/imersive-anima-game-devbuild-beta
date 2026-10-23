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
	var flame := _mat(Color(1.0, 0.45, 0.1), 3.0)
	var core := _mat(Color(1.0, 0.85, 0.3), 4.0)
	var smoke := _mat(Color(0.12, 0.12, 0.12, 0.55), 0.0)
	_box(n, Vector3(0.0, 0.6, 0.0), Vector3(1.4, 1.2, 1.4), flame, "Flame")
	_box(n, Vector3(0.0, 1.2, 0.0), Vector3(0.7, 1.4, 0.7), core, "Core")
	for i: int in 5:
		var s := 1.6 + i * 0.7
		_box(n, Vector3(sin(i * 1.3) * 0.6, 3.0 + i * 2.2, cos(i * 1.1) * 0.6), Vector3(s, 1.6, s), smoke, "Smoke%d" % i)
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
		n.visible = false
	_flash("Fire point out.")


func _show_fires(on: bool) -> void:
	for id: String in fires.keys():
		var f: Dictionary = fires[id]
		var n := f["node"] as Node3D
		if is_instance_valid(n):
			n.visible = on and bool(f["lit"])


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
