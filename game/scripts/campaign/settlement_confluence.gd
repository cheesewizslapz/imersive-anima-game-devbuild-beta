extends Node3D
## Confluence (SET03) arrival, MQ07 (build-1-40 D4, 2026-10-20, PROVISIONAL, UNTESTED: written in light mode, never run).
## Mounted from scripts/hub_main.gd _ready, after the D3 fire module and before the npc spawner:
##   (load("res://scripts/campaign/settlement_confluence.gd") as GDScript).call("mount", self)
## Light mode: no new assets. Each of the 15 canon blocks is a greybox: a floor slab at the terrain_fit finished floor
## (proposed_finished_floor_y, collision), four low corner posts, a name board and a lamp. Shown only in an adventure,
## from MQ07_05 (the road toward the city) on, so the city is not seen during the opening.
## What already exists elsewhere and is NOT done here:
##   - MQ07_01..06 stage records, the escort and goto objectives: QuestRunner + npc_spawner (stage_scripts_main.json).
##   - The World Tree reveal when MQ07_05 starts (MQ07_04_complete): opening_director.gd (WORLD_TREE_REVEAL).
##   - The completion_level_floor_40 top-up at MQ07_06: quest_runner.gd grant -> campaign.gd floor_level.
##   - VENDOR05-08 and TRAINER01-07: placements.json rows (after confluence_arrived); vendor_panel.gd hooks them.
## This module adds: the block greybox, an arrival message at MQ07_06, and a one-time report of how big the level-40
## top-up was (canon wants it small; the build brief asks D4RUN to check it). The report is in `topup_report`.

const SELF_PATH := "res://scripts/campaign/settlement_confluence.gd"
const NODE_NAME := "Confluence"
const QUEST := "MQ07"
const BLOCKS := "res://data/canon/settlement_blocks.json"
const FIT := "res://data/canon/terrain_fit.json"
const SHOW_FROM: Array[String] = ["MQ07_05", "MQ07_06"]
const ARRIVED_FLAG := "confluence_arrived"
const FLOOR_LEVEL := 40
const SMALL_TOPUP_XP := 5000        ## PROVISIONAL: above this the top-up is reported as "not small"
const SLAB_T := 3.0                 ## slab thickness below the floor (covers terrain dips under the footing)
const VIS_END := 400.0
const POLL_S := 1.0

var blocks: Array[Dictionary] = []  ## {id, name, pos: Vector3, size: Vector3}
var built: bool = false
var topup_report: Dictionary = {}
var notes: Array[String] = []
var _poll: float = 0.0
var _connected: bool = false
var _xp_before: int = -1


static func mount(host: Node) -> Node3D:
	var have := host.get_node_or_null(NodePath(NODE_NAME)) as Node3D
	if have:
		return have
	var n := (load(SELF_PATH) as GDScript).new() as Node3D
	host.add_child(n)
	return n


func _ready() -> void:
	name = NODE_NAME
	top_level = true
	global_transform = Transform3D.IDENTITY
	visible = false
	_load_blocks()


static func _json(path: String) -> Variant:
	if not FileAccess.file_exists(path):
		return null
	return JSON.parse_string(FileAccess.get_file_as_string(path))


static func _rows(v: Variant) -> Array:
	if v is Array:
		return v
	if v is Dictionary:
		return (v as Dictionary).get("records", [])
	return []


func _load_blocks() -> void:
	var fit := {}
	for r: Variant in _rows(_json(FIT)):
		if r is Dictionary and str((r as Dictionary).get("id", "")).begins_with("SET03_BLOCK"):
			fit[str(r["id"])] = r
	for r: Variant in _rows(_json(BLOCKS)):
		if not (r is Dictionary):
			continue
		var d: Dictionary = r
		var id := str(d.get("id", ""))
		if not id.begins_with("SET03_BLOCK"):
			continue
		var pos := Vector3(float(d.get("x", 0.0)), float(d.get("y", 0.0)), float(d.get("z", 0.0)))
		if fit.has(id):   # terrain_fit moves several blocks a long way (scout map): build from survey_xyz
			var f: Dictionary = fit[id]
			var s: Variant = f.get("survey_xyz")
			if s is Array and (s as Array).size() == 3:
				pos = Vector3(float(s[0]), float(s[1]) if s[1] != null else pos.y, float(s[2]))
			if f.get("proposed_finished_floor_y") != null:
				pos.y = float(f["proposed_finished_floor_y"])
		else:
			notes.append("no terrain_fit row for " + id)
		var sz: Variant = d.get("size_m", [18, 10, 15])
		var size := Vector3(18, 10, 15)
		if sz is Array and (sz as Array).size() == 3:
			size = Vector3(float(sz[0]), float(sz[1]), float(sz[2]))
		blocks.append({"id": id, "name": str(d.get("name", id)), "pos": pos, "size": size})
	if blocks.size() != 15:
		notes.append("expected 15 SET03 blocks, found %d" % blocks.size())


func _mat(c: Color, emit: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.roughness = 0.9
	if emit > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = emit
	return m


func _box(parent: Node3D, at: Vector3, size: Vector3, mat: Material, nm: String, collide: bool) -> void:
	var mi := MeshInstance3D.new()
	mi.name = nm
	var bm := BoxMesh.new()
	bm.size = size
	mi.mesh = bm
	mi.material_override = mat
	mi.visibility_range_end = VIS_END
	parent.add_child(mi)
	mi.position = at
	if collide:
		var body := StaticBody3D.new()
		body.name = nm + "_Body"
		var cs := CollisionShape3D.new()
		var sh := BoxShape3D.new()
		sh.size = size
		cs.shape = sh
		body.add_child(cs)
		parent.add_child(body)
		body.position = at


func build() -> void:
	if built:
		return
	built = true
	var slab := _mat(Color(0.55, 0.52, 0.47))
	var post := _mat(Color(0.35, 0.28, 0.2))
	var lamp := _mat(Color(1.0, 0.8, 0.45), 2.0)
	for b: Dictionary in blocks:
		var n := Node3D.new()
		n.name = str(b["id"])
		add_child(n)
		var c: Vector3 = b["pos"]
		n.global_position = c
		var s: Vector3 = b["size"]
		# slab: top face at the finished floor
		_box(n, Vector3(0, -SLAB_T * 0.5, 0), Vector3(s.x, SLAB_T, s.z), slab, "Floor", true)
		for sx: float in [-1.0, 1.0]:
			for sz: float in [-1.0, 1.0]:
				_box(n, Vector3(sx * (s.x * 0.5 - 0.3), 1.2, sz * (s.z * 0.5 - 0.3)), Vector3(0.4, 2.4, 0.4), post, "Post", true)
		_box(n, Vector3(0, 2.6, s.z * 0.5 - 0.3), Vector3(0.3, 0.3, 0.3), lamp, "Lamp", false)
		var light := OmniLight3D.new()
		light.light_energy = 1.2
		light.omni_range = 9.0
		light.shadow_enabled = false
		light.distance_fade_enabled = true
		light.distance_fade_begin = 80.0
		n.add_child(light)
		light.position = Vector3(0, 2.6, s.z * 0.5 - 0.3)
		var lb := Label3D.new()
		lb.text = "%s\n(%s, greybox)" % [b["name"], b["id"]]
		lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		lb.font_size = 48
		lb.pixel_size = 0.01
		lb.outline_size = 10
		lb.visibility_range_end = 120.0
		n.add_child(lb)
		lb.position = Vector3(0, 4.0, 0)


func _flash(text: String) -> void:
	var scene := get_tree().current_scene if is_inside_tree() else null
	var hud: Node = scene.get("hud") as Node if scene and scene.get("hud") is Node else null
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 3.0)


func _class_xp() -> int:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	var c := get_node_or_null(^"/root/Campaign")
	if ads == null or c == null or not ads.has_method("class_xp"):
		return -1
	return int(ads.call("class_xp", str(c.call("character_uid"))))


func _process(delta: float) -> void:
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var c := get_node_or_null(^"/root/Campaign")
	var qr := get_node_or_null(^"/root/QuestRunner")
	if c == null or qr == null or not bool(c.call("is_active")):
		visible = false
		return
	if not _connected and qr.has_signal("record_completed"):
		qr.connect("record_completed", _on_completed)
		_connected = true
	var cur := str(qr.call("current_record", QUEST))
	var on := SHOW_FROM.has(cur) or bool(c.call("flag", ARRIVED_FLAG))
	if on and not built:
		build()
	visible = on
	if cur == "MQ07_06" and _xp_before < 0:
		_xp_before = _class_xp()   # class XP just before the arrival grant, for the top-up report


## MQ07_06 done: arrival message and the top-up size. Grants land in the same submit, so read XP a frame later.
func _on_completed(record_id: String, _result: Dictionary) -> void:
	if record_id != "MQ07_06":
		return
	_flash("Confluence. Shops, trainers and the Guild hall are open; the Guild is paying for an investigation.")
	await get_tree().process_frame
	var after := _class_xp()
	var c := get_node_or_null(^"/root/Campaign")
	var need := int(c.call("class_xp_for_level", FLOOR_LEVEL)) if c and c.has_method("class_xp_for_level") else -1
	var stage_xp := 1939   # MQ07_06 class_xp (stage_scripts_main.json)
	var topup := -1
	if _xp_before >= 0 and after >= 0:
		topup = maxi(after - _xp_before - stage_xp, 0)
	topup_report = {"xp_before": _xp_before, "xp_after": after, "level40_xp": need, "topup": topup,
		"small": topup >= 0 and topup <= SMALL_TOPUP_XP}
	print("D4 Confluence: level-40 top-up ", topup_report)
