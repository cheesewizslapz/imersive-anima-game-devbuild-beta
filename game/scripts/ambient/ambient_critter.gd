extends Node3D
## One ambient creature as a combat target (wildlife, Claude, Oct 13, 2026). ambient_pack.gd and fish_school.gd wrap each
## member's model in one of these. It follows the combat contract (group combat_target, take_hit(hit), is_alive(), hit_radius,
## signals hit_taken / died, a 'kind' property and a size tier), so everything in the wild can be attacked.
## Passive by default: hit, it runs from the attacker for a few seconds (the pack moves it); at zero health it falls over,
## is gone for a while and comes back at its pack's home. A few kinds ('temper': "defensive" in ambient_kinds.json) fight
## back: they chase whoever hit them for a few seconds and bite through player.take_hit(hit) (never a flying god-mode player).
## creature-behaviour fix (Oct 14, 2026): now actually used (the packs and fish schools wrap their members). Killed, it pays
## out crafting materials through the Drops autoload: Drops reads `drop_table` (from the kind's "drop_table" in
## ambient_kinds.json, e.g. "critter_hide"; tables in data/economy/drops.json). It comes back at its own size, flee time
## counts down, and `reach_m` is public for the pack.
## Cost: nothing runs per frame unless it is flashing, aggro, fleeing or dead (set_process is off otherwise).

signal hit_taken(hit: Dictionary)
signal died(target: Node)
signal respawned(target: Node)

const U := preload("res://scripts/ambient/ambient_util.gd")

var kind: String = ""
var size_tier: String = "small"
var drop_table: String = ""        # Drops uses this table (data/economy/drops.json) when it exists
var level: int = 1
var hit_radius: float = 0.6
var hp: float = 30.0
var max_hp: float = 30.0
var dead: bool = false
var temper: String = "passive"
var flee_t: float = 0.0
var flee_from: Vector3 = Vector3.ZERO
var aggro: Node3D = null
var aggro_t: float = 0.0
var reach_m: float = 1.8
var bites: int = 0                 # tests read it
var deaths: int = 0
var pack: Node = null
var model: Node3D
var _flash: Material
var _flash_t: float = 0.0
var _respawn_t: float = 0.0
var _bite_cd: float = 0.0
var _damage: float = 5.0
var _respawn_s: float = 60.0
var _flee_s: float = 4.0
var _model_scale: float = 1.0


func setup(kind_name: String, c: Dictionary, owner_pack: Node, m: Node3D, sc: float) -> void:
	kind = kind_name
	pack = owner_pack
	model = m
	_model_scale = sc
	temper = str(c.get("temper", "passive"))
	size_tier = str(c.get("size", "small"))
	drop_table = str(c.get("drop_table", ""))
	max_hp = float(c.get("hp", 30.0))
	hp = max_hp
	hit_radius = float(c.get("hit_radius", 0.7 * maxf(sc, 0.8)))
	_damage = float(c.get("damage", 5.0))
	reach_m = float(c.get("reach_m", 1.8))
	_respawn_s = float(c.get("respawn_s", 60.0))
	_flee_s = float(c.get("flee_s", 4.0))
	name = "critter_%s" % kind
	add_to_group(&"combat_target")
	add_to_group(&"ambient_critter")
	add_child(m)
	set_process(false)


func is_alive() -> bool:
	return not dead


func take_hit(hit: Dictionary) -> void:
	if dead:
		return
	hp = maxf(hp - float(hit.get("amount", 0.0)), 0.0)
	if _flash == null:
		_flash = U.flash_material()
	U.set_overlay(model, _flash)
	_flash_t = 0.12
	set_process(true)
	var src := hit.get("source") as Node3D
	hit_taken.emit(hit)
	if hp <= 0.0:
		_die()
		return
	if src:
		flee_from = src.global_position
		if temper == "defensive" and src.is_in_group(&"player"):
			aggro = src
			aggro_t = 7.0
			flee_t = 0.0
		else:
			flee_t = _flee_s
			aggro_t = 0.0


func _die() -> void:
	dead = true
	deaths += 1
	flee_t = 0.0
	aggro = null
	aggro_t = 0.0
	remove_from_group(&"combat_target")
	_respawn_t = _respawn_s
	set_process(true)
	var tw := create_tween()
	tw.tween_property(model, "rotation:z", 1.4, 0.6).set_trans(Tween.TRANS_QUAD).set_ease(Tween.EASE_IN)
	tw.tween_interval(1.4)
	tw.tween_property(model, "scale", Vector3.ONE * 0.01, 0.6)
	tw.tween_callback(func() -> void: model.visible = false)
	died.emit(self)


func _revive() -> void:
	dead = false
	hp = max_hp
	model.rotation = Vector3.ZERO
	model.visible = true
	U.grow_in(model, _model_scale, 1.0)   # back at its own size (it used to come back at scale 1)
	add_to_group(&"combat_target")
	if pack and pack.has_method("revive"):
		pack.call("revive", self)
	respawned.emit(self)


func _process(delta: float) -> void:
	if _flash_t > 0.0:
		_flash_t -= delta
		if _flash_t <= 0.0:
			U.set_overlay(model, null)
	if dead:
		_respawn_t -= delta
		if _respawn_t <= 0.0:
			_revive()
	else:
		_bite_cd -= delta
		if flee_t > 0.0:
			flee_t = maxf(flee_t - delta, 0.0)
	if not dead and aggro_t > 0.0:
		aggro_t -= delta
		if aggro_t <= 0.0:
			aggro = null
	if not dead and aggro != null and is_instance_valid(aggro) and _bite_cd <= 0.0:
		_try_bite()
	if _flash_t <= 0.0 and not dead and aggro_t <= 0.0 and flee_t <= 0.0:
		set_process(false)


## A bite at the person who hit it: only inside its reach, never a flying (god mode) player.
func _try_bite() -> void:
	var pl := aggro
	var to := LifeUtil.flat(pl.global_position - global_position)
	if to.length() > reach_m + 0.3:
		return
	if pl.has_method("is_alive") and not bool(pl.call("is_alive")):
		return
	var god := pl.get_node_or_null(^"god_mode")
	if god:
		var f: Variant = god.get("flying")
		if f is bool and f:
			return
	_bite_cd = 1.4
	if pl.has_method("take_hit"):
		pl.call("take_hit", {"amount": _damage, "kind": "light", "element": "", "source": self, "point": pl.global_position + Vector3.UP,
			"dir": to.normalized(), "knockback": 2.0, "stagger": 0.15})
		bites += 1
