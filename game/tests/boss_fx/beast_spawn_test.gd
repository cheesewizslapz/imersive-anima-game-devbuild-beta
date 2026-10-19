extends Node3D
## Real-spawn test: the game's own ambient_monster + habitat data + a stub player, one boss at a time.
## Prints BSPAWN lines; saves tests/boss_fx/spawn_<kind>_<n>.png. Change KIND via the scene's meta or env.
const Hab := preload("res://scripts/ambient/habitat_map.gd")
const Monster := preload("res://scripts/ambient/ambient_monster.gd")

class StubPlayer extends Node3D:
	var hits: Array = []
	func _ready() -> void:
		add_to_group(&"player")
		var g := Node.new()
		g.name = "god_mode"
		add_child(g)
	func take_hit(hit: Dictionary) -> void:
		hits.append(hit)
		print("BSPAWN player hit amount=", hit.get("amount"), " kind=", hit.get("kind"), " element=", hit.get("element"))

var _m: Node3D
var _pl: StubPlayer
var _cam: Camera3D
var _t := 0.0
var _shot := 0
var _kinds := ["razor_raptor","spot_wyvern","sky_serpent"]
var _ki := 0
var _hab: RefCounted
var _cfgs: Dictionary
var _last_state := -1

func _ready() -> void:
	var env := WorldEnvironment.new()
	var e := Environment.new()
	e.background_mode = Environment.BG_COLOR
	e.background_color = Color(0.06, 0.05, 0.12)
	e.glow_enabled = true
	e.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	e.ambient_light_color = Color(0.45, 0.45, 0.55)
	env.environment = e
	add_child(env)
	var sun := DirectionalLight3D.new()
	sun.rotation_degrees = Vector3(-50, 30, 0)
	add_child(sun)
	var floor_m := MeshInstance3D.new()
	var pm := PlaneMesh.new()
	pm.size = Vector2(600, 600)
	floor_m.mesh = pm
	var fm := StandardMaterial3D.new()
	fm.albedo_color = Color(0.12, 0.14, 0.12)
	floor_m.material_override = fm
	add_child(floor_m)
	_hab = Hab.new()
	_hab.call("load_file")
	_hab.set("terrain_data", null)
	_cfgs = JSON.parse_string(FileAccess.get_file_as_string("res://data/life/monsters.json"))["kinds"]
	_cam = Camera3D.new()
	_cam.far = 600.0
	add_child(_cam)
	_spawn()

func _spawn() -> void:
	if _m:
		_m.queue_free()
	if _pl:
		_pl.queue_free()
	var k: String = _kinds[_ki]
	var cfg: Dictionary = _cfgs[k]
	var zid := "w8_boss_dragon" if k.contains("dragon") else "w8_boss_demon"
	if not k.begins_with("world_boss"):
		zid = "w8_00_00"
	var zone: Dictionary = _hab.call("find_zone", zid)
	print("BSPAWN ", k, " zone found=", not zone.is_empty())
	var zc: Vector3 = _hab.call("v3", zone.get("centre", [0, 0, 0]))
	zone = zone.duplicate()
	zone["centre"] = [0, 0, 0]
	_m = Monster.new()
	add_child(_m)
	var mp: String = cfg["models"][0]
	_m.call("setup", k, cfg, zone, _hab, mp, 7, 0.2)
	_m.set("respawn_scale", 0.02)
	_pl = StubPlayer.new()
	add_child(_pl)
	_pl.position = Vector3(0, 0, 40) if k.begins_with("world_boss") else Vector3(0, 0, 14)
	if k.contains("dragon"):
		_cam.position = Vector3(70, 32, 105)
		_cam.look_at(Vector3(0, 14, 15))
	elif k.begins_with("world_boss"):
		_cam.position = Vector3(38, 16, 62)
		_cam.look_at(Vector3(0, 8, 22))
	else:
		_cam.position = Vector3(7, 3.5, 13)
		_cam.look_at(Vector3(0, 0.8, 5))
	_t = 0.0
	_shot = 0
	print("BSPAWN spawned ", k, " pos=", _m.position, " level=", _m.get("level"), " zone_c=", zc)

func _process(d: float) -> void:
	_t += d
	var st: int = _m.get("state")
	if st != _last_state:
		_last_state = st
		print("BSPAWN t=%.1f state=%d" % [_t, st])
	if _t > 8.0 and not has_meta("forced") and _kinds[_ki].contains("demon"):
		set_meta("forced", true)
		var fx := _m.get_node_or_null("BossFx")
		var apn := _find_ap(_m)
		if fx and apn:
			fx.set("_busy", 3.0)
			apn.play("fire", 0.08)
			get_tree().create_timer(0.8).timeout.connect(func() -> void: fx.call("_start_fire"))
			print("BSPAWN forced fire")
	if false and _t > 9.4 and not has_meta("fireshot"):
		set_meta("fireshot", true)
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/boss_fx/spawn_fire.png"))
		var fx2 := _m.get_node_or_null("BossFx")
		var fr: CPUParticles3D = fx2.get("_fire")
		print("BSPAWN FIRE emitting=", fr.emitting, " pos=", fr.global_position, " dir=", fr.direction, " left=", fx2.get("_fire_left"), " scale=", fr.scale_amount_max, " host=", fx2.get("_fire_host"), " mpos=", _m.global_position, " rot=", _m.rotation_degrees)
	if _shot < 12 and _t > 5.0 + 1.7 * _shot:
		_shot += 1
		get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/boss_fx/beast_%s_%d.png" % [_kinds[_ki], _shot]))
		print("BSPAWN shot ", _shot, " mpos=", _m.position, " hits=", _pl.hits.size())
	if _t > 12.0:
		print("BSPAWN done ", _kinds[_ki], " attacks=", _m.get("attacks_made"), " hits=", _m.get("hits_landed"), " player_hits=", _pl.hits.size())
		_ki += 1
		if _ki >= _kinds.size():
			print("BSPAWN ALL DONE")
			get_tree().quit()
		else:
			_spawn()

func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n
	for c in n.get_children():
		var r := _find_ap(c)
		if r:
			return r
	return null
