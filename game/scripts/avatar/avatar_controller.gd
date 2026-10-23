extends Node
## Character switching (avatar helper, Oct 11, 2026). A child of the Player named "avatar_controller".
## Reads res://data/characters/index.json and the records, puts the chosen character's avatar
## (scripts/avatar/avatar.gd) into the Player's avatar_slot, and sets everything the record scales: capsule,
## eye height, camera boom, speeds, jump, floor snap, step height. K cycles the playable group (F2 can make it
## cycle everything); E at the garage's character card station opens the grid picker (scripts/avatar/picker_grid.gd).
## The giant does not fit through the garage door: switching to him indoors moves him out to the clearing with a
## flash, and his capsule (7.6 m) is taller than the doorway, so walking into it is blocked by collision.
## His footsteps shake the camera and kick up the armoury's ground_slam at low strength.

signal character_changed(id: String)

const INDEX := "res://data/characters/index.json"
const AVATAR := "res://scripts/avatar/avatar.gd"
const BodyAlias := preload("res://scripts/character/body_alias.gd")   ## merge v3.4: old body ids -> the bodies that replaced them
const PICKER := "res://scripts/avatar/picker_grid.gd"   ## the scrolling grid (picker_grid, Oct 11); card_picker.gd is the old two-card one
const CARD_STATION := "res://scripts/avatar/card_station.gd"
const SLAM_FX := "res://assets/characters/fx/ground_slam.tscn"
## Inside the hub garage (Godot coordinates, the garage floor centre is the origin, the door at z ~ 12).
const GARAGE_MIN := Vector3(-15.0, -4.0, -14.0)
const GARAGE_MAX := Vector3(15.0, 13.0, 12.6)
const CLEARING_DROP := Vector3(0.0, 0.0, 24.0)

var player: CharacterBody3D
var ids: Array[String] = []          ## every character (playable first, then assets)
var playable: Array[String] = []     ## the ones K cycles (unless F2 "K cycles every character" is on)
var group_of: Dictionary = {}        ## id -> "playable" / "assets"
var hidden_test: Array[String] = []  ## v4.0 (bugs40): bodies left out because they aren't final ("Show test bodies" off)
var records: Dictionary = {}
var index_path: String = INDEX       ## tests point this at a fake index (records sit beside it)
var current_id: String = ""
var current: Dictionary = {}
var avatar: Node3D
var switches: int = 0
var moved_outside: int = 0


func _ready() -> void:
	player = get_parent() as CharacterBody3D
	_load_records()
	var first: String = ids[0] if not ids.is_empty() else ""
	var idx := _read_json(index_path)
	if ids.has(BodyAlias.resolve(str(idx.get("default", "")))):
		first = BodyAlias.resolve(str(idx.get("default", "")))
	if first != "":
		switch_to.call_deferred(first, false)
	_hook_card_station.call_deferred()
	get_tree().create_timer(0.5).timeout.connect(_warm_fx)


## The armoury's effects stutter on their first play (shader compile): play each once, tiny, right in front of
## the camera, so the first real hit is smooth.
func _warm_fx() -> void:
	var cam: Camera3D = player.call("active_camera") if player.has_method("active_camera") else null
	if cam == null:
		return
	for n: String in ["hit_spark", "ground_slam", "weapon_trail", "aura_korvax", "aura_gorran"]:
		var path := "res://assets/characters/fx/%s.tscn" % n
		if not ResourceLoader.exists(path):
			continue
		var fx := (load(path) as PackedScene).instantiate() as Node3D
		cam.add_child(fx)
		fx.position = Vector3(0, 0, -2.0)
		fx.scale = Vector3.ONE * 0.002
		if fx.has_method("play"):
			fx.call("play")
		get_tree().create_timer(0.6).timeout.connect(fx.queue_free)


func _read_json(path: String) -> Dictionary:
	if not FileAccess.file_exists(path):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return v if v is Dictionary else {}


func _load_records() -> void:
	ids.clear()
	playable.clear()
	group_of.clear()
	records.clear()
	var idx := _read_json(index_path)
	var groups: Dictionary = idx.get("groups", {})
	if groups.is_empty():   # old index: one flat list, all playable
		groups = {"playable": idx.get("characters", [])}
	var dir := index_path.get_base_dir()
	hidden_test.clear()
	var st: Node = get_node_or_null(^"/root/Settings") if is_inside_tree() else null
	var show_test := st != null and bool(st.call("get_v", "show_test_bodies"))
	for g: String in ["playable", "assets"]:
		for v: Variant in groups.get(g, []):
			var id := str(v)
			if id == "" or records.has(id):
				continue
			var rec := normalise(_read_json("%s/%s.json" % [dir, id]), id)
			if str(rec["status"]) == "retired":   # merge v3.4: kept on disk, hidden from the picker, K and the start screen
				continue
			if str(rec["status"]) != "final" and not show_test:   # v4.0 (bugs40): test bodies only with the debug setting
				hidden_test.append(id)
				continue
			records[id] = rec
			ids.append(id)
			group_of[id] = g
			if g == "playable":
				playable.append(id)


## Re-reads the index and records (tests, or after the importer ran while the game is open).
func reload(path: String = INDEX) -> void:
	index_path = path
	_load_records()


## Safe defaults for every field the picker and avatar read, so a bare record (or none) still works.
## A record whose model file is missing builds the tinted stand-in (avatar.gd) and the picker says so.
static func normalise(rec: Dictionary, id: String) -> Dictionary:
	var r := rec.duplicate(true)
	r["id"] = id
	var h := float(r.get("height_m", (r.get("capsule", {}) as Dictionary).get("height", 1.8)))
	h = clampf(h, 0.3, 40.0)
	r["height_m"] = h
	if not r.has("name"):
		r["name"] = id
	if not r.has("title"):
		r["title"] = ""
	if not r.has("card"):
		r["card"] = ""
	if not r.has("source_sheet"):
		r["source_sheet"] = ""
	if not ["test", "final", "retired"].has(str(r.get("status", ""))):
		r["status"] = "test"
	if not (r.get("tags") is Array):
		r["tags"] = []
	if not r.has("model"):
		r["model"] = "res://assets/characters/%s/%s.glb" % [id, id]
	if not r.has("standin"):
		var c := Color.from_hsv(float(hash(id) % 1000) / 1000.0, 0.55, 0.85)
		r["standin"] = {"model": "res://assets/characters/standin/standin_body.glb", "scale": h / 1.92, "tint": [c.r, c.g, c.b], "accent": [0.9, 0.8, 0.4]}
	if not r.has("capsule"):
		r["capsule"] = {"radius": clampf(h * 0.19, 0.2, 2.0), "height": h * 0.95}
	if not r.has("eye_height"):
		r["eye_height"] = h * 0.9
	if not r.has("camera_scale"):
		r["camera_scale"] = clampf(h / 1.75, 0.6, 5.0)
	if not r.has("fits_indoors"):
		r["fits_indoors"] = h < 4.5
	return r


## True when the record's model file is there (else the avatar is the tinted stand-in).
func has_model(id: String) -> bool:
	var m := str((records.get(id, {}) as Dictionary).get("model", ""))
	return m != "" and ResourceLoader.exists(m)


## The ids K cycles: playable only, or everything when F2 "K cycles every character" is on.
func cycle_ids() -> Array[String]:
	var all := false
	var st: Node = get_node_or_null(^"/root/Settings")
	if st:
		all = bool(st.call("get_v", "k_cycles_all"))
	if not all:
		return playable
	var out: Array[String] = []
	for i: String in ids:
		if not is_turntable_only(i):
			out.append(i)
	return out


## merge v3.4: a body marked "turntable_only" (its record says why) shows in the picker and on the turntable but is
## never worn: switch_to, K and the roster refuse it.
func is_turntable_only(id: String) -> bool:
	return bool((records.get(id, {}) as Dictionary).get("turntable_only", false))


func cycle() -> void:
	if _campaign_active():   # build-1-40 A2: the adventure character keeps its body (no K swap)
		return
	var list := cycle_ids()
	if list.is_empty() or (list.size() == 1 and list[0] == current_id):
		return
	var i := list.find(current_id)   # -1 (an asset picked at the station) -> the first playable
	switch_to(list[(i + 1) % list.size()])


func _unhandled_input(event: InputEvent) -> void:
	if event.is_action_pressed("switch_character") and bool(player.get("controls_enabled")):
		var combat: Node = player.get_node_or_null(^"combat")
		if combat and not bool(combat.call("is_alive")):
			return
		cycle()
		get_viewport().set_input_as_handled()


func switch_to(id: String, announce: bool = true) -> void:
	id = BodyAlias.resolve(id)   # merge v3.4: an old body id wears the body that replaced it
	if not records.has(id) or player == null or is_turntable_only(id):
		return
	var rec: Dictionary = records[id]
	var slot: Node3D = player.get("avatar_slot")
	if slot == null:
		return
	for c: Node in slot.get_children():
		slot.remove_child(c)
		c.queue_free()
	var a: Node3D = load(AVATAR).new()
	slot.add_child(a)
	a.call("build", rec)
	a.connect("footstep", _on_footstep)
	avatar = a
	current_id = id
	current = rec
	_apply_profile(rec)
	# merge v3.4 (Oct 12): the active character's gear goes on every new body, even before the roster has hooked
	# this player (a body switch from the picker or K must never drop what is held)
	var ros := get_node_or_null(^"/root/CharacterRoster")
	if ros and ros.has_method("apply_gear_on"):
		ros.call("apply_gear_on", a)
	switches += 1
	if announce:
		_flash("%s - %s" % [rec.get("name", id), rec.get("title", "")], 2.5)
	if not bool(rec.get("fits_indoors", true)) and _in_garage(player.global_position):
		_move_outside()
	character_changed.emit(id)


func _apply_profile(rec: Dictionary) -> void:
	var cap_d: Dictionary = rec.get("capsule", {})
	var col := player.get_node_or_null(^"capsule") as CollisionShape3D
	if col and col.shape is CapsuleShape3D:
		var cap := (col.shape as CapsuleShape3D).duplicate() as CapsuleShape3D
		cap.radius = float(cap_d.get("radius", 0.3))
		cap.height = float(cap_d.get("height", 1.8))
		col.shape = cap
		col.position = Vector3(0, cap.height * 0.5, 0)
	var head: Node3D = player.get("head")
	var eye := float(rec.get("eye_height", 1.7))
	head.position = Vector3(0, eye, 0)
	var cs := float(rec.get("camera_scale", 1.0))
	player.set("cam_scale", cs)
	var boom: SpringArm3D = player.get("boom")
	boom.position = Vector3(0.4, 0.1, 0) * cs
	boom.margin = 0.15 * cs
	var sp: Dictionary = rec.get("speeds", {})
	player.set("walk_speed", float(sp.get("walk", 4.2)))
	player.set("run_speed", float(sp.get("run", 6.5)))
	player.set("sprint_speed", float(sp.get("sprint", sp.get("run", 6.5))))
	player.set("backpedal", float(sp.get("backpedal", 0.55)))
	player.set("jump_speed", float(rec.get("jump", 4.2)))
	player.set("air_jumps", int(rec.get("air_jumps", 1)))   # Oct 15: double jump for every body unless the record says otherwise
	player.set("step_height", float(rec.get("step_height", 0.42)))
	player.floor_snap_length = float(rec.get("floor_snap", 0.45))
	player.call("_apply_settings")
	var combat: Node = player.get_node_or_null(^"combat")
	if combat and combat.has_method("set_character"):
		combat.call("set_character", rec, avatar)


func _in_garage(p: Vector3) -> bool:
	var scene := get_tree().current_scene
	if scene == null or scene.get_node_or_null(^"Garage") == null:
		return false
	return p.x > GARAGE_MIN.x and p.x < GARAGE_MAX.x and p.y > GARAGE_MIN.y and p.y < GARAGE_MAX.y and p.z > GARAGE_MIN.z and p.z < GARAGE_MAX.z


## Out to the clearing with a flash (the giant does not fit inside).
func _move_outside() -> void:
	var target := ground_at(CLEARING_DROP)
	player.global_position = target
	player.velocity = Vector3.ZERO
	player.rotation.y = 0.0   # facing the garage
	moved_outside += 1
	var hud := _hud()
	if hud and hud.has_method("flash_screen"):
		hud.call("flash_screen", Color(1, 1, 1), 0.5)
	_flash("Too big for the garage: out to the clearing", 3.0)


## Ground height at p (x, z), found by a ray down from high up (Terrain3D has collision near the player).
func ground_at(p: Vector3) -> Vector3:
	var q := PhysicsRayQueryParameters3D.create(Vector3(p.x, 200.0, p.z), Vector3(p.x, -200.0, p.z), 1)
	var hit := player.get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		return (hit["position"] as Vector3) + Vector3.UP * 0.1
	return Vector3(p.x, maxf(p.y, 0.5), p.z)


func _on_footstep(strength: float) -> void:
	var shake := float(current.get("footstep_shake", 0.0))
	if shake <= 0.0:
		return
	player.call("shake", shake * strength)
	var slam := float(current.get("footstep_slam", 0.0))
	if slam > 0.0 and ResourceLoader.exists(SLAM_FX):
		var fx := (load(SLAM_FX) as PackedScene).instantiate() as Node3D
		get_tree().current_scene.add_child(fx)
		fx.global_position = player.global_position
		if fx.has_method("set_strength"):
			fx.call("set_strength", slam * strength)
		if fx.has_method("play"):
			fx.call("play")
		get_tree().create_timer(3.0).timeout.connect(fx.queue_free)


func _hook_card_station() -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	var st := scene.find_child("station_card", true, false) as Node3D
	if st == null or st.get_node_or_null(^"character_picker_use") != null:
		return
	var u: Node3D = load(CARD_STATION).new()
	u.name = "character_picker_use"
	u.set("controller", self)
	st.add_child(u)


## Opens the picker with every character's card (from the card station, or tests).
func open_picker() -> Node:
	var p: Node = load(PICKER).new()
	p.set("controller", self)
	get_tree().root.add_child(p)
	return p


func _hud() -> Node:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var hud := scene.get_node_or_null(^"Hud")
	return hud if hud else scene.find_child("Hud", true, false)


func _flash(text: String, seconds: float) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, seconds)


## build-1-40 A2: true while an adventure profile is entered (Campaign autoload).
func _campaign_active() -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("is_active"))
