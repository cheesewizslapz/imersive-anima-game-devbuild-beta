extends Node3D
## A boss chest (skills helper, Oct 12, 2026) for testing boss loot before any boss exists: god mode's "Drop a boss
## chest" puts one at your feet. Right-click targets it; a left-click or E within reach opens it (the same reach rule
## and "Too far" hint as gathering, no auto-walk). Opening rolls data/inventory/boss_loot.json's test_boss table and
## scatters the drops as normal pickups (scripts/inventory/pickup.gd), glowing brighter for epic and legendary.
## The open chest fades away after a while.

const Loot := preload("res://scripts/skills/boss_loot.gd")
const PICKUP := "res://scripts/inventory/pickup.gd"
const GOLD := Color(0.95, 0.72, 0.25)

var table: String = "test_boss"
var reach: float = 2.5
var radius: float = 0.6
var height: float = 0.9
var opened: bool = false
var rolled: Array = []
var rng := RandomNumberGenerator.new()
var _lid: Node3D
var _life: float = 45.0


func _ready() -> void:
	name = "boss_chest"
	add_to_group(&"boss_chest")
	add_to_group(&"targetable")
	add_to_group(&"usable")
	if rng.seed == 0:
		rng.randomize()
	var wood := _mat(Color(0.45, 0.22, 0.12))
	var gold := _mat(GOLD, 0.6)
	_box(Vector3(1.0, 0.55, 0.65), Vector3(0, 0.275, 0), wood, self)
	for x: float in [-0.45, 0.45]:
		_box(Vector3(0.07, 0.57, 0.67), Vector3(x, 0.285, 0), gold, self)
	_lid = Node3D.new()
	_lid.position = Vector3(0, 0.55, 0.32)
	add_child(_lid)
	_box(Vector3(1.0, 0.25, 0.65), Vector3(0, 0.125, -0.325), wood, _lid)
	_box(Vector3(1.04, 0.06, 0.69), Vector3(0, 0.25, -0.325), gold, _lid)
	_box(Vector3(0.16, 0.18, 0.05), Vector3(0, 0.0, 0.01), gold, _lid)
	var light := OmniLight3D.new()
	light.light_color = GOLD
	light.light_energy = 1.2
	light.omni_range = 3.0
	light.position.y = 1.0
	add_child(light)
	var pick := StaticBody3D.new()
	pick.collision_layer = 1 << 8
	pick.collision_mask = 0
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = Vector3(1.0, 0.8, 0.7)
	cs.shape = bs
	cs.position.y = 0.4
	pick.add_child(cs)
	add_child(pick)


func _mat(c: Color, glow: float = 0.0) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = c
	m.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	m.specular_mode = BaseMaterial3D.SPECULAR_TOON
	if glow > 0.0:
		m.emission_enabled = true
		m.emission = c
		m.emission_energy_multiplier = glow
	return m


func _box(sz: Vector3, at: Vector3, m: Material, parent: Node) -> void:
	var mi := MeshInstance3D.new()
	var b := BoxMesh.new()
	b.size = sz
	mi.mesh = b
	mi.material_override = m
	mi.position = at
	parent.add_child(mi)


func available() -> bool:
	return not opened


func use_hint() -> String:
	return "" if opened else "E: open the chest"


func interact_position() -> Vector3:
	return global_position + Vector3.UP * 0.5


## Opens the chest: rolls the table and scatters the drops. Returns what it rolled.
func use() -> Array:
	if opened:
		return []
	opened = true
	var inv := get_node_or_null(^"/root/Inventory")
	var favour := float((inv.get("rules") as Dictionary).get("drop_favour_active", 0.85)) if inv else 0.85
	var wear := func(id: String) -> bool: return inv == null or str(inv.call("wear_reason", id)) == ""
	rolled = Loot.roll(table, rng, {}, wear, favour)
	var tw := create_tween()
	tw.tween_property(_lid, "rotation_degrees:x", -105.0, 0.5).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var scene := get_tree().current_scene
	var n := 0
	for r: Dictionary in rolled:
		for c: int in int(r["count"]):
			var p: Node3D = load(PICKUP).new()
			p.set("item_id", str(r["item"]))
			p.set("tier", str(r["tier"]))
			p.set("life_left", 180.0)
			(scene if scene else get_tree().root).add_child(p)
			var a := TAU * float(n) / 7.0 + 0.4
			p.global_position = global_position + Vector3(cos(a), 0.0, sin(a)) * (1.2 + 0.25 * floorf(n / 7.0)) + Vector3.UP * 0.3
			n += 1
	var nt := get_node_or_null(^"/root/Notify")
	if nt:
		var best := "common"
		for r: Dictionary in rolled:
			if ["common", "uncommon", "rare", "epic", "legendary"].find(str(r["tier"])) > ["common", "uncommon", "rare", "epic", "legendary"].find(best):
				best = str(r["tier"])
		nt.call("post", "toast", "The chest opens: %d drops (best: %s)" % [n, best], {"key": "chest_" + str(get_instance_id()), "priority": 1})
	return rolled


func _process(delta: float) -> void:
	if opened:
		_life -= delta
		if _life <= 0.0:
			queue_free()
