extends Node3D
## A dropped item (charscreen, Oct 12, 2026): a small glowing toon shape that bobs and turns on the ground.
## Walking over it or pressing E (group "usable") puts it in the Bag with a toast; it disappears after life_left s.

const Style := preload("res://scripts/character/character_screen_style.gd")
## skills (Oct 12): boss loot glows brighter by tier (data/inventory/boss_loot.json "tiers" holds the same numbers)
const TIER_GLOW: Dictionary = {"": 1.0, "common": 1.0, "uncommon": 1.3, "rare": 1.7, "epic": 2.6, "legendary": 3.6}

var item_id: String = ""
var life_left: float = 120.0
var radius: float = 1.4
var collected: bool = false
var tier: String = ""                 ## skills (Oct 12): boss loot tier (common .. legendary): brighter glow
var reach: float = 2.5                ## skills (Oct 12): left-click / E within this (no auto-walk)
var glow: float = 0.0                 ## the glow strength used (tests)
var _t: float = 0.0
var _body: Node3D
var _base_y: float = 0.0


func _ready() -> void:
	name = "pickup_" + item_id
	add_to_group(&"usable")
	add_to_group(&"bag_pickup")
	add_to_group(&"targetable")   # skills (Oct 12): right-click targets it, left-click or E grabs it within reach
	var inv := get_node_or_null(^"/root/Inventory")
	var it: Dictionary = inv.call("item", item_id) if inv else {}
	var c: Array = it.get("colour", [1, 1, 1])
	var col := Color(float(c[0]), float(c[1]), float(c[2]))
	_body = Node3D.new()
	add_child(_body)
	var mi := MeshInstance3D.new()
	match str(it.get("shape", "")):
		"crystal":
			var m := PrismMesh.new()
			m.size = Vector3(0.22, 0.4, 0.22)
			mi.mesh = m
		"scale":
			var m := CylinderMesh.new()
			m.top_radius = 0.16
			m.bottom_radius = 0.16
			m.height = 0.04
			mi.mesh = m
			mi.rotation_degrees.x = 70.0
		"feather":
			var m := BoxMesh.new()
			m.size = Vector3(0.08, 0.36, 0.02)
			mi.mesh = m
		_:
			var m := SphereMesh.new()
			m.radius = 0.13
			m.height = 0.26
			mi.mesh = m
	var mat := StandardMaterial3D.new()
	mat.albedo_color = col
	mat.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	mat.emission_enabled = true
	mat.emission = col
	glow = Style.PICKUP_GLOW * float(TIER_GLOW.get(tier, 1.0))
	mat.emission_energy_multiplier = glow
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_body.add_child(mi)
	var light := OmniLight3D.new()
	light.light_color = col
	light.omni_range = 1.6
	light.light_energy = 0.8 * float(TIER_GLOW.get(tier, 1.0))
	light.omni_range = 1.6 * (1.6 if tier in ["epic", "legendary"] else 1.0)
	_body.add_child(light)
	var pick := StaticBody3D.new()   # skills (Oct 12): a pick body on layer 9 so the right-click ray finds it
	pick.collision_layer = 1 << 8
	pick.collision_mask = 0
	var cs := CollisionShape3D.new()
	var sph := SphereShape3D.new()
	sph.radius = 0.4
	cs.shape = sph
	cs.position.y = 0.2
	pick.add_child(cs)
	add_child(pick)
	_base_y = position.y


func _process(delta: float) -> void:
	_t += delta
	life_left -= delta
	if life_left <= 0.0:
		queue_free()
		return
	_body.position.y = 0.15 + sin(_t * 2.4) * 0.08
	_body.rotation.y += delta * 1.6
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	var walk_loot := reg != null and bool(reg.call("has_setting", "auto_loot_walk")) and bool(reg.call("get_value", "auto_loot_walk"))
	if p and not collected and walk_loot:   # skills (Oct 12): walking over picks up only with "Auto-loot when walking over"
		var d := p.global_position - global_position
		d.y *= 0.5
		if d.length() < radius:
			use()


func use() -> void:
	if collected:
		return
	collected = true
	var inv := get_node_or_null(^"/root/Inventory")
	if inv:
		inv.call("pickup_collected", item_id)
	queue_free()


func use_hint() -> String:
	return "E: pick up"


func available() -> bool:
	return not collected


func interact_position() -> Vector3:
	return global_position
