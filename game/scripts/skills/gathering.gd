extends Node
## The gathering loop (skills helper, Oct 12, 2026), a child of the player's "skills" node. start(node) checks reach
## and the level, puts the best tool the level allows in the main hand (the weapon attach code: avatar.set_hand_weapon,
## then Gear.apply puts the character's own gear back when it stops) and loops:
##   chop / mine / forage: every swing_s a clip plays and a roll decides success (level against the node's level, plus
##   the tool tier, data/skills/nodes.json "roll"); a success puts the item in the Bag, adds XP (a floating XP drop)
##   and uses the node up a little; when it runs out the loop stops.
##   fishing: cast, wait for a bite (a splash on the water and "Bite! Press E"), then E or a click inside the bite
##   window lands the fish; a missed window says it got away and casts again.
## Moving, Esc, another target or another action stops it.

signal started(node: Node)
signal stopped(reason: String)
signal succeeded(item: String)
signal bite(window: float)

const Gear := preload("res://scripts/character/gear.gd")

var node: Node3D
var skill: String = ""
var state: String = "idle"            ## idle, working, casting, waiting, bite
var t: float = 0.0
var bite_left: float = 0.0
var successes: int = 0
var attempts: int = 0
var tool_equipped: bool = false
var last_stop: String = ""
var bites_missed: int = 0
## Tests set this to force the roll (0..1, -1 = random).
var force_roll: float = -1.0
var rng := RandomNumberGenerator.new()


func _ready() -> void:
	rng.randomize()


func ads() -> Node:
	return get_node_or_null(^"/root/AdventureSkills")


func skills() -> Node:
	return get_parent()


func player() -> CharacterBody3D:
	return skills().get("player") as CharacterBody3D


func is_active() -> bool:
	return state != "idle"


func _nd() -> Dictionary:
	return ads().get("nodes_data")


func start(n: Node3D) -> bool:
	if n == null or not n.is_in_group(&"gather_node"):
		return false
	if is_active() and n == node:
		return true
	if is_active():
		stop("switched")
	if not bool(n.call("available")):
		_hint("It has run out: it grows back soon")
		return false
	var sk := str(n.get("skill"))
	var need := int(n.get("level_needed"))
	if int(ads().call("level", sk)) < need:
		_hint("Needs %s level %d" % [str(ads().call("skill_label", sk)), need])
		return false
	if not bool(skills().call("in_reach", n)):
		skills().call("too_far_hint")
		return false
	node = n
	skill = sk
	attempts = 0
	_equip_tool()
	skills().call("_face", n.global_position)
	_maybe_auto_bar(true)
	if skill == "fishing":
		_cast()
	else:
		state = "working"
		t = 0.0
		_swing()
	started.emit(n)
	return true


func stop(reason: String = "stopped") -> void:
	if not is_active():
		return
	state = "idle"
	last_stop = reason
	_unequip_tool()
	var av: Node3D = skills().call("_avatar")
	if av:
		av.call("stop_action")
	_maybe_auto_bar(false)
	node = null
	stopped.emit(reason)


func _physics_process(delta: float) -> void:
	if not is_active():
		return
	if node == null or not is_instance_valid(node):
		stop("gone")
		return
	if bool(skills().call("_moving")):
		stop("moved")
		return
	if not bool(skills().call("in_reach", node)):
		stop("too far")
		return
	t += delta
	match state:
		"working":
			var swing := float((_nd().get("swing_s", {}) as Dictionary).get(skill, 1.5))
			if t >= swing:
				t = 0.0
				_attempt()
				if is_active():
					_swing()
		"casting":
			if t >= 0.9:
				state = "waiting"
				t = 0.0
				var be: Array = _nd().get("bite_every_s", [1.5, 4.0])
				bite_left = rng.randf_range(float(be[0]), float(be[1]))
				_play(_clip("fishing_wait"), 1.0, 0.0)
		"waiting":
			bite_left -= delta
			if bite_left <= 0.0:
				_bite()
		"bite":
			bite_left -= delta
			if bite_left <= 0.0:
				bites_missed += 1
				_hint("It got away")
				_cast()


## E or a click while fishing: lands the fish inside the bite window. Returns true when E was used for fishing.
func on_use() -> bool:
	if skill != "fishing" or not is_active():
		return false
	if state == "bite":
		_land_fish()
		return true
	return state in ["casting", "waiting"]   # E while waiting does nothing (and does not stop the line)


func _cast() -> void:
	state = "casting"
	t = 0.0
	_play(_clip("fishing_cast"), 1.0, 0.9)


func _bite() -> void:
	state = "bite"
	bite_left = float(_nd().get("bite_window_s", 1.1))
	if node and node.has_method("splash"):
		node.call("splash")
	var n := get_node_or_null(^"/root/Notify")
	if n:
		n.call("post", "hint", "Bite! Press %s" % _use_key(), {"key": "bite", "priority": 1, "seconds": 2.5})
	bite.emit(bite_left)


func _land_fish() -> void:
	attempts += 1
	_play(_clip("fishing_reel"), 1.2, 0.8)
	_success()
	if is_active():
		state = "casting"
		t = -0.6   # a short pause while the fish comes in, then cast again


func _attempt() -> void:
	attempts += 1
	if _roll():
		_success()


## Level against the node's level, plus the tool tier.
func chance() -> float:
	var r: Dictionary = _nd().get("roll", {})
	var lv := int(ads().call("level", skill))
	var tier := int((ads().call("tool_tier", skill) as Dictionary).get("tier", 1))
	return clampf(float(r.get("base", 0.4)) + float(r.get("per_level", 0.012)) * (lv - int(node.get("level_needed"))) \
		+ float(r.get("per_tier", 0.06)) * (tier - 1), float(r.get("min", 0.1)), float(r.get("max", 0.95)))


func _roll() -> bool:
	var v := force_roll if force_roll >= 0.0 else rng.randf()
	return v < chance()


func _success() -> void:
	var item := str(node.get("item"))
	var inv := get_node_or_null(^"/root/Inventory")
	if inv and item != "":
		inv.call("add", item, 1)
	ads().call("add_xp", skill, float(node.get("xp")))
	successes += 1
	var n := get_node_or_null(^"/root/Notify")
	if n and inv:
		var it: Dictionary = inv.call("item", item)
		var tex: Texture2D = load(str(it.get("picture", ""))) as Texture2D if ResourceLoader.exists(str(it.get("picture", ""))) else null
		n.call("post", "toast", "Into the Bag", {"key": "got_" + item, "icon": tex, "priority": 0})
	succeeded.emit(item)
	var used_up := bool(node.call("harvest", player().global_position if player() else Vector3.ZERO))
	if used_up:
		if node.has_method("deplete"):
			pass
		stop("ran out")


func _swing() -> void:
	var clip := _clip(skill)
	_play(clip, 1.0, float((_nd().get("swing_s", {}) as Dictionary).get(skill, 1.5)))


func _play(clip: String, speed: float, seconds: float) -> void:
	var av: Node3D = skills().call("_avatar")
	if av and clip != "":
		av.call("play_action", clip, speed, seconds)


func _clip(key: String) -> String:
	var av: Node3D = skills().call("_avatar")
	if av == null:
		return ""
	var names: Array = (_nd().get("clips", {}) as Dictionary).get(key, [])
	for nm: Variant in names:
		if bool(av.call("has_clip", str(nm))):
			return str(nm)
	return ""


# --- the tool in the hand ------------------------------------------------------------------------------------------

func tool_model() -> String:
	return str((((ads().get("tools_data") as Dictionary).get("kinds", {}) as Dictionary).get(skill, {}) as Dictionary).get("model", ""))


func _equip_tool() -> void:
	var av: Node3D = skills().call("_avatar")
	if av == null or not av.has_method("set_hand_weapon"):
		return
	var tier: Dictionary = ads().call("tool_tier", skill)
	var rec: Dictionary = av.get("record")
	var h := float(rec.get("height_m", 1.8))
	var grip: Dictionary = rec.get("weapon_grip", {})
	var off: Array = grip.get("offset", [0.0, 0.02 * h / 1.8, 0.0])
	var rot: Variant = grip.get("rotation_right", [0, 0, 0])
	var c: Array = tier.get("colour", [0.7, 0.5, 0.3])
	var spec := {"name": "tool_" + skill, "file": "", "hand": "RightHand", "offset": off, "rotation": rot,
		"scale": h / 1.8, "standin_length": 0.8 * h / 1.8, "colour": c}
	var grip_node: Node3D = av.call("set_hand_weapon", "right", spec)
	if grip_node:
		for ch: Node in grip_node.get_children():
			ch.queue_free()
		var model := tool_model()
		if model != "" and ResourceLoader.exists(model):
			var m: Node3D = (load(model) as PackedScene).instantiate()
			_tint_head(m, Color(float(c[0]), float(c[1]), float(c[2])))
			grip_node.add_child(m)
		grip_node.set_meta(&"adventure_tool", skill)
	tool_equipped = true


func _tint_head(m: Node, col: Color) -> void:
	for mi: Node in m.find_children("head*", "MeshInstance3D", true, false):
		var mat: Material = (mi as MeshInstance3D).material_override
		if mat is ShaderMaterial:
			mat = mat.duplicate()
			(mat as ShaderMaterial).set_shader_parameter("albedo", col)
			(mi as MeshInstance3D).material_override = mat
		elif mat is StandardMaterial3D:
			mat = mat.duplicate()
			(mat as StandardMaterial3D).albedo_color = col
			(mi as MeshInstance3D).material_override = mat


func _unequip_tool() -> void:
	if not tool_equipped:
		return
	tool_equipped = false
	var av: Node3D = skills().call("_avatar")
	if av == null:
		return
	var ros := get_node_or_null(^"/root/CharacterRoster")
	var gear: Dictionary = ros.call("gear_of", str(ros.get("active_uid"))) if ros and str(ros.get("active_uid")) != "" else {}
	Gear.apply(av, gear)


## The tool now in the right hand ("" = none of ours).
func tool_in_hand() -> String:
	var av: Node3D = skills().call("_avatar")
	if av == null:
		return ""
	for w: Node3D in av.get("weapons"):
		if is_instance_valid(w) and w.has_meta(&"adventure_tool"):
			return str(w.get_meta(&"adventure_tool"))
	return ""


# --- helpers ---------------------------------------------------------------------------------------------------------

func _maybe_auto_bar(on: bool) -> void:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	if reg == null or not bool(reg.call("has_setting", "auto_bar_switch")) or not bool(reg.call("get_value", "auto_bar_switch")):
		return
	var a := ads()
	if on:
		var cur := int(a.call("active_set"))
		if cur != int(a.call("gathering_set")):
			skills().set("auto_set_from", cur)
			a.call("switch_set", int(a.call("gathering_set")))
	else:
		var back := int(skills().get("auto_set_from"))
		if back >= 0:
			a.call("switch_set", back)
			skills().set("auto_set_from", -1)


func _hint(text: String) -> void:
	var n := get_node_or_null(^"/root/Notify")
	if n:
		n.call("post", "hint", text, {"key": "g_" + text, "priority": 1})


func _use_key() -> String:
	var kb := get_node_or_null(^"/root/Keybinds")
	return str(kb.call("key_text", "use")) if kb else "E"
