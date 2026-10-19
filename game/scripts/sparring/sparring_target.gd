extends Node3D
## Sparring Grounds target base (sparring helper, Oct 11, 2026). Follows the combat contract
## (VISION_CHARACTERS.md section 7): in group "combat_target", take_hit(hit) and is_alive(), a hit_radius in
## metres, and the signals hit_taken(hit) and died(target). The dummy, the crystal construct and the wild
## brawler extend this script and fill in _react(), _die() and their own movement.
## A hit is {"amount", "kind", "element", "source", "point", "dir" (flat, attacker to target), "knockback", "stagger"}.
## Hits may come from far above (an 8 m giant): reactions only use the flat part of the direction.

signal hit_taken(hit: Dictionary)
signal died(target: Node)

const SData := preload("res://scripts/sparring/sparring_data.gd")
const HealthBar := preload("res://scripts/sparring/health_bar.gd")

@export var section_name: String = "dummy"   ## section of data/sparring/targets.json
@export var kind: String = ""                 ## brawler kind (crystalhorn, frillrunner)

var hit_radius: float = 0.7
var max_hp: float = 100.0
var hp: float = 100.0
var cfg: Dictionary = {}
var hits_taken: int = 0
var deaths: int = 0
var last_hit: Dictionary = {}
var home: Vector3 = Vector3.ZERO      ## where it rests and comes back (global)
var grounds: Node = null              ## the Sparring Grounds root (ground heights, player lookup); may be null
var model: Node3D
var bar: Node3D
var rng := RandomNumberGenerator.new()
var _flash_t: float = 0.0
var _flash_len: float = 0.12
var _overlay: StandardMaterial3D
var _glow: float = 0.0               ## extra glow 0..1 (telegraphs), on top of the hit flash
var _glow_col := Color(0.35, 0.95, 1.0)


func _ready() -> void:
	add_to_group("combat_target")
	rng.randomize()
	cfg = SData.section(section_name, kind)
	hit_radius = float(cfg.get("hit_radius", hit_radius))
	max_hp = maxf(1.0, float(cfg.get("hp", max_hp)))
	hp = max_hp
	_flash_len = float(cfg.get("flash_seconds", 0.12))
	if home == Vector3.ZERO:
		home = global_position
	var path := String(cfg.get("model", ""))
	if path != "" and ResourceLoader.exists(path):
		model = (load(path) as PackedScene).instantiate() as Node3D
		model.name = "model"
		add_child(model)
		var s := float(cfg.get("scale", 1.0))
		model.scale = Vector3.ONE * s
	_overlay = StandardMaterial3D.new()
	_overlay.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_overlay.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_overlay.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_overlay.albedo_color = Color(1, 1, 1, 0)
	if model:
		for m: Node in model.find_children("*", "MeshInstance3D", true, false):
			(m as MeshInstance3D).material_overlay = _overlay
	bar = HealthBar.new()
	bar.name = "health_bar"
	add_child(bar)
	bar.position = Vector3(0, float(cfg.get("height", 2.0)) + float(SData.section("health_bar").get("above", 0.45)), 0)
	_setup()


## Kind-specific set-up (models, pivots). Override.
func _setup() -> void:
	pass


func is_alive() -> bool:
	return hp > 0.0


func take_hit(hit: Dictionary) -> void:
	if not is_alive():
		return
	var amount := float(hit.get("amount", 0.0)) if (hit.get("amount", 0.0) is float or hit.get("amount", 0.0) is int) else 0.0
	if is_nan(amount) or amount < 0.0:
		amount = 0.0
	hits_taken += 1
	last_hit = hit
	hp = maxf(0.0, hp - amount)
	_clamp_hp()
	_flash_t = _flash_len
	_react(hit)
	hit_taken.emit(hit)
	if bar:
		bar.call("set_fraction", hp / max_hp, is_alive())
	if hp <= 0.0:
		deaths += 1
		_die(hit)
		died.emit(self)


## Dummies keep a little health (they never die). Override.
func _clamp_hp() -> void:
	pass


func _react(_hit: Dictionary) -> void:
	pass


func _die(_hit: Dictionary) -> void:
	pass


## Full health again (respawn, reform, reset); hides the bar.
func restore() -> void:
	hp = max_hp
	if bar:
		bar.call("set_fraction", 1.0, true)


## The flat push direction of a hit (attacker to target). A hit from straight above (a giant's slam) has no
## flat part: then the direction from the hit point to us, and if that is also straight down, a random one.
func flat_dir(hit: Dictionary) -> Vector3:
	var d: Vector3 = hit.get("dir", Vector3.ZERO) if hit.get("dir") is Vector3 else Vector3.ZERO
	d.y = 0.0
	if d.length() < 0.05 or not d.is_finite():
		var p: Vector3 = hit.get("point", global_position) if hit.get("point") is Vector3 else global_position
		d = global_position - p
		d.y = 0.0
	if d.length() < 0.05 or not d.is_finite():
		var a := rng.randf() * TAU
		d = Vector3(cos(a), 0.0, sin(a))
	return d.normalized()


## True when the hit lands from well above the target's top (an 8 m giant's overhead blow).
func from_above(hit: Dictionary) -> bool:
	var p: Variant = hit.get("point")
	var src: Variant = hit.get("source")
	var top := global_position.y + float(cfg.get("height", 2.0))
	if src is Node3D and is_instance_valid(src) and (src as Node3D).global_position.y > top + 1.0:
		return true
	return p is Vector3 and (p as Vector3).y > top + 1.0


func ground_y(x: float, z: float, fallback: float) -> float:
	if grounds and is_instance_valid(grounds) and grounds.has_method("ground_height"):
		var h: float = grounds.call("ground_height", x, z, fallback)
		if is_finite(h):
			return h
	return fallback


## The player, when there is one and it can be fought: in group "player", alive, and not flying (god mode).
func fightable_player() -> Node3D:
	var p := get_tree().get_first_node_in_group("player") as Node3D
	if p == null or not is_instance_valid(p):
		return null
	if p.has_method("is_alive") and not bool(p.call("is_alive")):
		return null
	var g := p.get_node_or_null("god_mode")
	if g and bool(g.get("flying")):
		return null
	return p


## Hurt the player only through its own take_hit (combat contract); nothing happens if it has none.
func strike_player(p: Node3D, amount: float, kind_name: String, element: String, knockback: float, stagger: float) -> bool:
	if p == null or not p.has_method("take_hit"):
		return false
	var d := p.global_position - global_position
	d.y = 0.0
	var hit := {"amount": amount, "kind": kind_name, "element": element, "source": self,
		"point": p.global_position + Vector3.UP * 1.0, "dir": d.normalized() if d.length() > 0.01 else Vector3.FORWARD,
		"knockback": knockback, "stagger": stagger}
	p.call("take_hit", hit)
	return true


func _process(delta: float) -> void:
	if _flash_t > 0.0 or _glow > 0.0 or _overlay.albedo_color.a > 0.0:
		_flash_t = maxf(0.0, _flash_t - delta)
		var f := (_flash_t / maxf(_flash_len, 0.01)) * 0.85
		var c := Color(1, 1, 1).lerp(_glow_col, clampf(_glow / maxf(f + _glow, 0.001), 0.0, 1.0))
		_overlay.albedo_color = Color(c.r, c.g, c.b, clampf(maxf(f, _glow * 0.75), 0.0, 1.0))
	_tick(delta)


func _tick(_delta: float) -> void:
	pass
