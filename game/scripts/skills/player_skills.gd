extends Node
## The player's side of the adventure skills (skills helper, Oct 12, 2026). A child of the Player named "skills",
## added by AdventureSkills. One target model for everything (Tyler, 2:02 pm and 5:39 pm):
##  - right-click without a drag (under 4 px, the Player's own test) targets the monster, sparring target, tree, rock,
##    fishing spot, plant, drop or chest under the cursor: a gold ring under it, a bobbing marker over it and the HUD
##    target frame (kind, level needed, health, distance). Esc or right-clicking empty ground clears it; Tab (and a
##    gamepad shoulder) cycles through targets in front of you.
##  - left-click without a drag on the target, E, or the gamepad act button acts on it and keeps going ("one click
##    for auto"): melee auto-attack with the light combo, the gathering loop, or picking up / opening. Melee and
##    gathering work only within reach ("Too far" in the target frame otherwise; no auto-walk: the hook is the hidden
##    setting auto_walk_to_target, off). Moving, Esc or picking something else stops it.
##  - the ability bar: keys 1-9 and 0 run the active bar set's slots (data/abilities/abilities.json); Alt+1/2/3, the
##    bar's gem buttons or a bound "bar_next" button switch sets; V and X fire the magic bolt and the ranged shot.
##    Ranged and magic work at any distance: real projectiles (scripts/skills/projectile.gd) toward the target, or the
##    cursor point when nothing is targeted.

signal target_changed(target: Node)
signal acted(what: String)

const RING_COLOUR := Color(1.0, 0.82, 0.35)
const TAB_RANGE := 40.0
const TAB_CONE_DEG := 140.0
const PICK_RANGE := 120.0
const PICK_MASK := 1 | (1 << 8)        ## world (1) and the target pick bodies (9)
const GATHERING := preload("res://scripts/skills/gathering.gd")
const PROJECTILE := preload("res://scripts/skills/projectile.gd")

var player: CharacterBody3D
var target: Node3D
var auto_attack: bool = false          ## melee loop on the target
var gathering: Node
var cooldowns: Dictionary = {}         ## ability id -> time it is ready again
var clock: float = 0.0
var fired: Array = []                  ## projectiles fired (tests)
var last_ability: String = ""
var _ring: MeshInstance3D
var _marker: MeshInstance3D
var _hud_frame: Control
var _hud_bar: Control
var _guard_until: float = -1.0
var _combo_left: int = 0
var auto_set_from: int = -1          ## the bar set to go back to after an auto-switch


func _ready() -> void:
	player = get_parent() as CharacterBody3D
	gathering = GATHERING.new()
	gathering.name = "gathering"
	add_child(gathering)
	_make_ring()
	_attach_hud.call_deferred()


func ads() -> Node:
	return get_node_or_null(^"/root/AdventureSkills")


func _attach_hud() -> void:
	var scene := get_tree().current_scene
	var hud := scene.get_node_or_null(^"Hud") if scene else null
	if hud == null and scene:
		hud = scene.find_child("Hud", true, false)
	if hud == null:
		return
	_hud_frame = load("res://scripts/skills/target_frame.gd").new()
	_hud_frame.name = "TargetFrame"
	_hud_frame.set("skills", self)
	hud.add_child(_hud_frame)
	_hud_bar = load("res://scripts/skills/ability_bar.gd").new()
	_hud_bar.name = "AbilityBar"
	_hud_bar.set("skills", self)
	hud.add_child(_hud_bar)
	var gt: Control = load("res://scripts/skills/god_tools.gd").new()
	gt.set("skills", self)
	hud.add_child(gt)


func _controls_ok() -> bool:
	return player != null and bool(player.get("controls_enabled")) and not get_tree().paused and not bool(player.get_meta("tree_climbing", false)) and not bool(player.get_meta("tree_building", false))


func _combat() -> Node:
	return player.get_node_or_null(^"combat")


func _avatar() -> Node3D:
	var c := _combat()
	return c.get("avatar") as Node3D if c else null


# --- targeting ----------------------------------------------------------------------------------------------------

## A targetable node from a ray hit's collider (walks up to the node in group "targetable" or "combat_target").
func targetable_from(collider: Object, shape: int = -1) -> Node3D:
	if collider is FloraChunk:
		for n: Node in get_tree().get_nodes_in_group(&"gather_node"):
			if n.get("chunk") == collider and int(n.get("index")) == shape:
				return n as Node3D
		return null
	var n := collider as Node
	while n:
		if n.is_in_group(&"targetable") or n.is_in_group(&"combat_target"):
			return n as Node3D
		n = n.get_parent()
	return null


func ray_pick(screen_pos: Vector2) -> Dictionary:
	var cam: Camera3D = player.call("active_camera")
	if cam == null:
		return {}
	var from := cam.project_ray_origin(screen_pos)
	var q := PhysicsRayQueryParameters3D.create(from, from + cam.project_ray_normal(screen_pos) * PICK_RANGE)
	q.collision_mask = PICK_MASK | 0xFFFF
	q.exclude = [player.get_rid()]
	q.collide_with_areas = true
	return player.get_world_3d().direct_space_state.intersect_ray(q)


## Right-click without a drag: target what is under the cursor, or clear on empty ground.
func right_click(screen_pos: Vector2) -> void:
	var hit := ray_pick(screen_pos)
	var t: Node3D = null
	if not hit.is_empty():
		t = targetable_from(hit["collider"], int(hit.get("shape", -1)))
	if t == null:
		t = _nearest_to_ray(screen_pos)
	set_target(t)


## Things without a collider in the ray (creatures are shapeless: the combat contract is distance-based) are found by
## their screen distance to the cursor.
func _nearest_to_ray(screen_pos: Vector2) -> Node3D:
	var cam: Camera3D = player.call("active_camera")
	var best: Node3D = null
	var best_d := 60.0
	for n: Node in _candidates():
		var n3 := n as Node3D
		var p := n3.global_position + Vector3.UP * 0.8
		if cam.is_position_behind(p) or p.distance_to(player.global_position) > PICK_RANGE:
			continue
		var d := cam.unproject_position(p).distance_to(screen_pos)
		if d < best_d:
			best_d = d
			best = n3
	return best


func _candidates() -> Array:
	var out: Array = []
	for g: StringName in [&"combat_target", &"targetable"]:
		for n: Node in get_tree().get_nodes_in_group(g):
			if n is Node3D and n != player and not out.has(n) and (n as Node3D).is_visible_in_tree():
				if n.has_method("is_alive") and not bool(n.call("is_alive")):
					continue
				out.append(n)
	return out


func set_target(t: Node3D) -> void:
	if t == target:
		return
	stop_acting()
	target = t
	target_changed.emit(t)


func clear_target() -> void:
	set_target(null)


## Tab: the next target in front, nearest first, cycling.
func cycle_target() -> Node3D:
	var fwd := -player.global_transform.basis.z
	fwd.y = 0.0
	var list: Array = []
	for n: Node3D in _candidates():
		var to := n.global_position - player.global_position
		var d := to.length()
		to.y = 0.0
		if d > TAB_RANGE or d < 0.01:
			continue
		if rad_to_deg(fwd.normalized().angle_to(to.normalized())) > TAB_CONE_DEG * 0.5:
			continue
		list.append([d, n])
	list.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) < float(b[0]))
	if list.is_empty():
		return null
	var i := 0
	for k: int in list.size():
		if list[k][1] == target:
			i = (k + 1) % list.size()
	set_target(list[i][1])
	return target


func target_valid() -> bool:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree():
		return false
	if target.has_method("is_alive") and not bool(target.call("is_alive")):
		return false
	return true


func distance_to_target() -> float:
	if not target_valid():
		return INF
	var a := player.global_position
	var b := target.global_position
	return Vector2(a.x - b.x, a.z - b.z).length()


## Reach for acting on the target: melee reach from the combat data, gathering and grabbing from the node data.
func reach_for(t: Node3D) -> float:
	if t == null:
		return 0.0
	var r := float(t.get("hit_radius")) if t.get("hit_radius") != null else float(t.get("radius")) if t.get("radius") != null else 0.4
	if t.is_in_group(&"combat_target"):
		var c := _combat()
		var rec: Dictionary = c.get("record") if c else {}
		var light: Array = (rec.get("moves", {}) as Dictionary).get("light", [])
		var mv: Dictionary = (c.get("moves") as Dictionary).get(str(light[0]), {}) if c and not light.is_empty() else {}
		return float(mv.get("reach", 2.5)) + r
	var reach := float(t.get("reach")) if t.get("reach") != null else float(ads().get("nodes_data").get("reach_m", 2.5)) if ads() else 2.5
	return reach + r


func in_reach(t: Node3D = null) -> bool:
	var tt := t if t else target
	if tt == null:
		return false
	var a := player.global_position
	var b := tt.global_position
	var dy_ok := 9.0 if tt.is_in_group(&"gather_node") and bool(tt.get("fishing")) else 4.0   # a bank stands above the water
	return Vector2(a.x - b.x, a.z - b.z).length() <= reach_for(tt) and absf(a.y - b.y) < dy_ok


func target_kind(t: Node3D = null) -> String:
	var tt := t if t else target
	if tt == null:
		return ""
	if tt.is_in_group(&"gather_node"):
		return "gather"
	if tt.is_in_group(&"combat_target"):
		return "creature"
	if tt.is_in_group(&"boss_chest"):
		return "chest"
	if tt.is_in_group(&"bag_pickup"):
		return "pickup"
	return "thing"


func too_far_hint() -> void:
	var n := get_node_or_null(^"/root/Notify")
	if n:
		n.call("post", "hint", "Too far", {"key": "too_far", "priority": 0})


# --- acting --------------------------------------------------------------------------------------------------------

## Acts on the current target and keeps doing it. Returns true when something started.
func act() -> bool:
	if not target_valid():
		return false
	if not in_reach():
		too_far_hint()
		return false
	match target_kind():
		"gather":
			return bool(gathering.call("start", target))
		"creature":
			auto_attack = true
			acted.emit("attack")
			return true
		"pickup", "chest", "thing":
			if target.has_method("use"):
				target.call("use")
				acted.emit("use")
				clear_target()
				return true
	return false


func stop_acting() -> void:
	auto_attack = false
	if gathering and bool(gathering.call("is_active")):
		gathering.call("stop", "stopped")


## Left-click without a drag: on the current target -> act. Returns true when handled (the Player then skips its own
## click-to-use pick).
func left_click(screen_pos: Vector2) -> bool:
	if not target_valid():
		return false
	var hit := ray_pick(screen_pos)
	var t: Node3D = targetable_from(hit["collider"], int(hit.get("shape", -1))) if not hit.is_empty() else null
	if t == null:
		t = _nearest_to_ray(screen_pos)
	if t != target:
		return false
	act()
	return true


## E: the current target if it is in reach, otherwise the nearest usable thing in reach (fishing: E answers a bite).
## Returns true when handled.
func use_pressed() -> bool:
	if bool(gathering.call("is_active")) and bool(gathering.call("on_use")):
		return true
	if target_valid() and in_reach():
		return act()
	var best: Node3D = null
	var best_d := INF
	for g: StringName in [&"gather_node", &"bag_pickup", &"boss_chest"]:
		for n: Node in get_tree().get_nodes_in_group(g):
			var n3 := n as Node3D
			if n3 == null or not in_reach(n3):
				continue
			if n3.has_method("available") and not bool(n3.call("available")):
				continue
			var d := n3.global_position.distance_to(player.global_position)
			if d < best_d:
				best_d = d
				best = n3
	if best:
		set_target(best)
		return act()
	return false


func _physics_process(delta: float) -> void:
	clock += delta
	if target != null and not target_valid():
		var was := target
		target = null
		stop_acting()
		target_changed.emit(null)
		if was != null and is_instance_valid(was) and was.has_method("is_alive"):
			pass
	_tick_auto_attack()
	_tick_guard()
	_tick_combo()
	_update_ring(delta)


func _moving() -> bool:
	if not _controls_ok():
		return false
	for a: String in ["move_forward", "move_back", "move_left", "move_right", "jump"]:
		if InputMap.has_action(a) and Input.is_action_pressed(a):
			return true
	return Vector3(player.get("auto_dir")).length() > 0.01


func _tick_auto_attack() -> void:
	if not auto_attack:
		return
	if not target_valid() or not target.is_in_group(&"combat_target"):
		auto_attack = false
		return
	if _moving():
		auto_attack = false
		return
	if not in_reach():
		too_far_hint()
		auto_attack = false
		return
	_face(target.global_position)
	var c := _combat()
	if c and str(c.get("move_id")) == "" and not bool(c.call("is_flying")):
		c.call("light")


func _face(p: Vector3) -> void:
	var to := p - player.global_position
	to.y = 0.0
	if to.length() > 0.05:
		player.rotation.y = atan2(-to.x, -to.z)


# --- abilities -------------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if not _controls_ok():
		return
	if event is InputEventKey and (event as InputEventKey).echo:
		return
	var alt := Input.is_key_pressed(KEY_ALT)
	for i: int in 3:
		if event.is_action_pressed("bar_set_%d" % (i + 1)):
			ads().call("switch_set", i)
			get_viewport().set_input_as_handled()
			return
	if event.is_action_pressed("bar_next"):
		ads().call("switch_set", (int(ads().call("active_set")) + 1) % 3)
		get_viewport().set_input_as_handled()
		return
	if not alt:
		for i: int in 10:
			if event.is_action_pressed("skill_%d" % (i + 1)):
				run_slot(i)
				get_viewport().set_input_as_handled()
				return
	if event.is_action_pressed("magic_bolt"):
		run_ability("tide_bolt")
	elif event.is_action_pressed("ranged_shot"):
		run_ability("wind_shot")
	elif event.is_action_pressed("target_next"):
		cycle_target()
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("target_act"):
		if not target_valid():
			cycle_target()
		act()
	elif event.is_action_pressed("skill_book"):
		open_book("")
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("skills_tab"):
		open_skills_tab()
		get_viewport().set_input_as_handled()


## Esc clears the target (and stops the loop) before it opens the menu.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("menu") and _controls_ok() and (target != null or bool(gathering.call("is_active"))):
		var hud := get_tree().current_scene.find_child("Hud", true, false) if get_tree().current_scene else null
		if hud and hud.has_method("is_menu_open") and bool(hud.call("is_menu_open")):
			return
		stop_acting()
		clear_target()
		get_viewport().set_input_as_handled()


func slot(i: int) -> Variant:
	var slots: Array = ads().call("bar_slots", -1)
	return slots[i] if i >= 0 and i < slots.size() else null


## Runs bar slot i of the active set. A macro slot is kept but does nothing yet (no error).
func run_slot(i: int) -> bool:
	var s: Variant = slot(i)
	if not (s is Dictionary):
		return false
	if str((s as Dictionary).get("kind", "")) != "ability":
		return false
	return run_ability(str((s as Dictionary)["id"]))


func ready_in(id: String) -> float:
	return maxf(float(cooldowns.get(id, -1.0)) - clock, 0.0)


## Why an ability can't run right now ("" if it can): locked, cooling down, needs a target, too far.
func blocked_reason(id: String) -> String:
	var a: Dictionary = ads().call("ability", id)
	if a.is_empty():
		return "unknown"
	if not bool(ads().call("is_unlocked", id)) or not bool(ads().call("is_usable_kind", id)):
		return "locked"
	if ready_in(id) > 0.0:
		return "cooldown"
	var does: Dictionary = a.get("does", {})
	var kind := str(does.get("kind", ""))
	if kind == "move" and str(does.get("move", "")) == "special":
		var c := _combat()
		if c and float(c.call("special_ready_in")) > 0.0:
			return "cooldown"
	if bool(a.get("needs_target", false)):
		if not target_valid():
			return "no target"
		if kind == "gather" and (target_kind() != "gather" or str(target.get("skill")) != str(does.get("skill", ""))):
			return "wrong target"
	var rng := str(a.get("range", ""))
	if (rng == "melee" and target_valid() and target_kind() == "creature" and not in_reach()) or (rng == "reach" and target_valid() and not in_reach()):
		return "too far"
	return ""


func run_ability(id: String) -> bool:
	if not _controls_ok():
		return false
	var why := blocked_reason(id)
	if why == "too far":
		too_far_hint()
		return false
	if why != "":
		return false
	var a: Dictionary = ads().call("ability", id)
	var does: Dictionary = a.get("does", {})
	var ok := false
	match str(does.get("kind", "")):
		"move":
			ok = _run_move(does)
		"projectile":
			ok = fire(str(does.get("projectile", "")), str(a.get("skill", ""))) != null
		"gather":
			ok = act()
	if ok:
		last_ability = id
		cooldowns[id] = clock + float(a.get("cooldown_s", 0.0))
		acted.emit(id)
	return ok


func _run_move(does: Dictionary) -> bool:
	var c := _combat()
	if c == null or c.get("avatar") == null or bool(c.call("is_flying")):
		return false
	if target_valid() and target_kind() == "creature" and in_reach():
		_face(target.global_position)
	if does.has("id"):   # Oct 15: a named move from data/combat/moves.json (Warrior Orange's kit)
		return bool(c.call("start_ability_move", str(does["id"])))
	match str(does.get("move", "")):
		"light":
			c.call("light")
		"heavy":
			c.call("heavy")
		"special":
			c.call("special")
		"roll":
			c.call("do_roll")
		"guard":
			c.set("guard_held", true)   # Oct 15: the combat loop re-reads the guard key every frame; this keeps it up
			c.call("_set_guard", true)
			_guard_until = clock + float(does.get("seconds", 1.5))
		"combo":
			_combo_left = int(does.get("hits", 3))
			c.call("light")
			_combo_left -= 1
		_:
			return false
	return true


func _tick_guard() -> void:
	if _guard_until > 0.0 and clock >= _guard_until:
		_guard_until = -1.0
		var c := _combat()
		if c:
			c.set("guard_held", false)
		if c and not Input.is_action_pressed("guard"):
			c.call("_set_guard", false)


func _tick_combo() -> void:
	if _combo_left <= 0:
		return
	var c := _combat()
	if c == null or _moving():
		_combo_left = 0
		return
	if str(c.get("move_id")) == "":
		c.call("light")
		_combo_left -= 1


# --- projectiles --------------------------------------------------------------------------------------------------------

## Fires projectile `pid` from the hands toward the target (solved arc) or the cursor point. Returns it (null if not).
func fire(pid: String, skill_id: String = "") -> Node3D:
	var pd: Dictionary = (ads().get("projectiles") as Dictionary).get(pid, {})
	if pd.is_empty():
		return null
	var from := _hand_point()
	var aim := Vector3.INF
	var aim_node: Node3D = null
	if target_valid():
		aim_node = target
		aim = target.global_position + Vector3.UP * _aim_height(target)
	else:
		aim = _cursor_point()
	if aim == Vector3.INF:
		aim = from - player.global_transform.basis.z * 20.0
	_face(aim)
	var p: Node3D = PROJECTILE.new()
	p.set("data", pd)
	p.set("pid", pid)
	p.set("skill", skill_id if skill_id != "" else str(pd.get("skill", "")))
	p.set("shooter", player)
	p.set("colour", _projectile_colour(pd))
	var v := PROJECTILE.solve_launch(from, aim, float(pd.get("speed", 20.0)), float(pd.get("gravity", 9.8)))
	p.set("velocity", v)
	p.set("aimed_at", aim_node)
	var scene := get_tree().current_scene
	p.position = from   # Oct 15: placed before it enters the scene, so its launch point and path start at the hand, not the world origin
	(scene if scene else get_tree().root).add_child(p)
	p.global_position = from
	fired.append(p)
	if fired.size() > 32:
		fired.pop_front()
	var av := _avatar()
	if av:
		var clips: Dictionary = (ads().get("nodes_data") as Dictionary).get("clips", {})
		var clip := _first_clip(av, clips.get(str(p.get("skill")), ["Spell_Simple_Shoot"]))
		if clip != "":
			av.call("play_action", clip, 1.6, 0.45)
	return p


func _aim_height(t: Node3D) -> float:
	if t.is_in_group(&"gather_node"):
		return minf(float(t.get("height")) * 0.5, 1.2)
	return 0.9


func _hand_point() -> Vector3:
	var av := _avatar()
	if av:
		var sk: Skeleton3D = av.get("skeleton") as Skeleton3D
		if sk:
			for b: String in ["hand_r", "RightHand", "Hand_R", "mixamorig:RightHand"]:
				var i := sk.find_bone(b)
				if i >= 0:
					return sk.global_transform * sk.get_bone_global_pose(i).origin
	return player.global_position + Vector3.UP * 1.3 - player.global_transform.basis.z * 0.5


## The point under the mouse cursor (terrain or anything solid), or INF.
func _cursor_point() -> Vector3:
	var vp := player.get_viewport()
	var hit := ray_pick(vp.get_mouse_position())
	if hit.is_empty():
		return Vector3.INF
	return hit["position"]


func _projectile_colour(pd: Dictionary) -> Color:
	var c: Variant = pd.get("colour", [1, 1, 1])
	if str(c) == "aura":
		var ros := get_node_or_null(^"/root/CharacterRoster")
		var col: Color = ros.call("aura_colour") if ros else Color(0, 0, 0, 0)
		if col.a > 0.0:
			return col
		var da: Array = (ads().get("projectiles") as Dictionary).get("default_aura", [1.0, 0.78, 0.25])
		return Color(float(da[0]), float(da[1]), float(da[2]))
	var a: Array = c
	return Color(float(a[0]), float(a[1]), float(a[2]))


static func _first_clip(av: Node, names: Array) -> String:
	for n: Variant in names:
		if bool(av.call("has_clip", str(n))):
			return str(n)
	return ""


# --- the ring and marker ------------------------------------------------------------------------------------------------

func _make_ring() -> void:
	_ring = MeshInstance3D.new()
	_ring.name = "target_ring"
	var t := TorusMesh.new()
	t.inner_radius = 0.92
	t.outer_radius = 1.0
	t.rings = 48
	t.ring_segments = 4
	_ring.mesh = t
	var mat := StandardMaterial3D.new()
	mat.albedo_color = RING_COLOUR
	mat.emission_enabled = true
	mat.emission = RING_COLOUR
	mat.emission_energy_multiplier = 1.6
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.no_depth_test = false
	_ring.material_override = mat
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.top_level = true
	_ring.visible = false
	add_child(_ring)
	_marker = MeshInstance3D.new()
	_marker.name = "target_marker"
	var pm := PrismMesh.new()
	pm.size = Vector3(0.28, 0.32, 0.08)
	_marker.mesh = pm
	_marker.material_override = mat
	_marker.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_marker.top_level = true
	_marker.visible = false
	_marker.rotation_degrees.z = 180.0
	add_child(_marker)


func _update_ring(_delta: float) -> void:
	var on := target_valid()
	_ring.visible = on
	_marker.visible = on
	if not on:
		return
	var body_r := float(target.get("hit_radius")) if target.get("hit_radius") != null else float(target.get("radius")) if target.get("radius") != null else 0.5
	if target.is_in_group(&"gather_node") and str(target.get("skill")) == "woodcutting":
		body_r = minf(body_r, 0.7)   # a tree's ring hugs its trunk
	var r := maxf(body_r + 0.3, 0.5)
	var red := not in_reach() and target_kind() != "thing"
	var col := Color(1.0, 0.45, 0.35) if red else RING_COLOUR
	(_ring.material_override as StandardMaterial3D).albedo_color = col
	(_ring.material_override as StandardMaterial3D).emission = col
	_ring.global_position = target.global_position + Vector3.UP * 0.06
	_ring.scale = Vector3(r, 0.25, r)
	var h := float(target.get("height")) if target.get("height") != null else 2.0
	if target.is_in_group(&"combat_target"):
		h = 2.4
	_marker.global_position = target.global_position + Vector3.UP * (minf(h, 6.0) + 0.5 + sin(clock * 3.0) * 0.12)
	_marker.rotation.y += _delta * 2.0


# --- screens ---------------------------------------------------------------------------------------------------------------

func open_skills_tab() -> void:
	var ros := get_node_or_null(^"/root/CharacterRoster")
	if ros == null:
		return
	var s: Control = ros.call("open_screen")
	if s and s.has_method("set_tab"):
		s.call("set_tab", "skills")


func open_book(ability_id: String = "", skill_id: String = "") -> void:
	var existing := get_tree().root.find_child("SkillBook", true, false)
	if existing:
		existing.call("close")
		return
	var b: CanvasLayer = load("res://scripts/skills/skill_book.gd").new()
	b.name = "SkillBook"
	b.set("open_ability", ability_id)
	b.set("open_skill", skill_id)
	get_tree().root.add_child(b)
