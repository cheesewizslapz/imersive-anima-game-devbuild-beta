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
## build-1-40 B6 (2026-10-20, PROVISIONAL; canon ch39 WoW-style targeting). The mouse, Tab, auto-attack and E rules
## below apply while an adventure profile is active; outside one the Oct 12 model above stays (its tests rely on it):
##  - mouse: LEFT release (no drag) only SELECTS the unit or thing under the cursor (no new attack); RIGHT release
##    (no drag) selects it and ACTS: arms the auto-attack on a hostile, uses a friendly service or an object. A drag
##    never counts (the Player's 4 px test). Empty ground never picks a nearby unit: a unit counts only when the cursor
##    is on its projected body (a collider hit, or the screen box of a shapeless creature), never by proximity.
##  - three candidate lists: hostile_candidates (live attackable combat targets), friendly_candidates (allies and
##    story NPCs) and interactable_candidates (resources, drops, chests, campaign objects); reaction_of() names them.
##  - in an adventure Tab cycles hostiles only (40 m, 180 degrees in front of the camera, sorted by distance, then the
##    angle from the screen centre, then the instance id; the order is frozen for 1 s of repeated presses), Shift+Tab
##    reverses, Ctrl+Tab / Ctrl+Shift+Tab cycle friendlies. Outside an adventure Tab keeps the old mixed list (with the
##    reverse added). The selection persists through camera turns, range and movement; death or an explicit clear
##    removes it. focus, last hostile, self and target-of-target are kept here as separate session state.
##  - in an adventure the auto-attack stays armed while moving or out of range (it waits, shows "Out of range" and
##    never auto-walks or turns the player); unit abilities go to the selected target only; class techniques are
##    validated by the combat authority (gcd, resource, range ...) and cancel the homestead gathering first, so the
##    gathering never keeps the HUD cast slot. E (interaction) never replaces a selected hostile.

signal target_changed(target: Node)
signal acted(what: String)
signal focus_changed(focus: Node)   ## build-1-40 B6

const RING_COLOUR := Color(1.0, 0.82, 0.35)
const TAB_RANGE := 40.0
const TAB_CONE_DEG := 140.0
## build-1-40 B6: ch39 cycling defaults (adventure): range, forward search arc, the frozen-order window.
const CYCLE_RANGE := 40.0
const CYCLE_CONE_DEG := 180.0
const CYCLE_FREEZE_S := 1.0
## Extra pixels around a shapeless unit's projected body that still count as "on" it.
const PICK_PAD_PX := 6.0
const HINT_EVERY_S := 1.5
## The combat authority's reasons, in this file's words (blocked_reason / the bridge's error texts).
const CLASS_WHY := {"no_target": "no target", "out_of_range": "too far", "channeling": "busy", "no_campaign": "locked",
	"other_class": "locked", "dead": "dead", "gcd": "gcd", "resource": "resource", "cooldown": "cooldown", "locked": "locked",
	"unknown": "unknown"}
const HOSTILE_GROUPS: Array[StringName] = [&"combat_target"]
const FRIENDLY_GROUPS: Array[StringName] = [&"campaign_ally", &"campaign_story_npc", &"party_member"]
const INTERACT_GROUPS: Array[StringName] = [&"gather_node", &"bag_pickup", &"boss_chest", &"campaign_interactable", &"targetable"]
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
## build-1-40 B6: session-only selection state (never saved; a load starts with auto-attack off).
var focus: Node3D = null
var last_hostile: Node3D = null
var target_gen: int = -1             ## the target's spawn generation when it was selected (generation-safe handle)
var auto_wait: String = ""           ## why the armed auto-attack lands nothing right now ("" = it can swing)
var interactions: int = 0            ## tests: interactions started without touching the selection
var _cycle_order: Array[Node3D] = []
var _cycle_kind: String = ""
var _cycle_until: float = -1.0
var _hint_at: float = -100.0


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
			return n as Node3D if not _protected(n) else null
		# build-1-40 B6: a campaign interactable or story NPC (its stand-in body's collider sits under it)
		if n is Node3D and (n.is_in_group(&"campaign_interactable") or n.is_in_group(&"campaign_story_npc")):
			return n as Node3D if not _protected(n) else null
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


## build-1-40 B6: what is under the cursor: a collider's targetable, or a shapeless unit whose projected body holds the
## cursor and is not behind what the ray hit. Never the nearest unit by proximity (ch39). null = nothing.
func pick_at(screen_pos: Vector2) -> Node3D:
	var cam: Camera3D = player.call("active_camera") if player else null
	if cam == null:
		return null
	var hit := ray_pick(screen_pos)
	var t: Node3D = null
	var hit_d := INF
	if not hit.is_empty():
		t = targetable_from(hit["collider"], int(hit.get("shape", -1)))
		hit_d = cam.global_position.distance_to(hit["position"] as Vector3)
	var u := unit_under_cursor(screen_pos)
	if u != null and u != t:
		var ud := cam.global_position.distance_to(u.global_position)
		if ud <= hit_d + _body_radius(u) + 0.5:
			return u
	return t


## A hostile or friendly unit whose projected body (a box from its feet to its head, its hit radius wide, plus a few
## pixels) holds the cursor; the one nearest the camera. Creatures have no collider (the combat contract is
## distance-based), so this is how a click lands on them.
func unit_under_cursor(screen_pos: Vector2) -> Node3D:
	var cam: Camera3D = player.call("active_camera") if player else null
	if cam == null:
		return null
	var best: Node3D = null
	var best_d := INF
	var units: Array[Node3D] = hostile_candidates()
	units.append_array(friendly_candidates())
	for n: Node3D in units:
		var p := n.global_position
		var d := cam.global_position.distance_to(p)
		if d > PICK_RANGE or d >= best_d:
			continue
		var top := p + Vector3.UP * _body_height(n)
		if cam.is_position_behind(p) or cam.is_position_behind(top):
			continue
		var a := cam.unproject_position(p)
		var b := cam.unproject_position(top)
		var mid := (p + top) * 0.5
		var w := absf(cam.unproject_position(mid + cam.global_transform.basis.x * _body_radius(n)).x - cam.unproject_position(mid).x)
		var box := Rect2(Vector2(minf(a.x, b.x) - w - PICK_PAD_PX, minf(a.y, b.y) - PICK_PAD_PX),
			Vector2(absf(a.x - b.x) + 2.0 * (w + PICK_PAD_PX), absf(a.y - b.y) + 2.0 * PICK_PAD_PX))
		if box.has_point(screen_pos):
			best_d = d
			best = n
	return best


static func _body_radius(n: Node) -> float:
	var r: Variant = n.get("hit_radius")
	if r == null:
		r = n.get("radius")
	return clampf(float(r) if r != null else 0.5, 0.3, 4.0)


static func _body_height(n: Node) -> float:
	var h: Variant = n.get("height")
	if h != null and float(h) > 0.1:
		return minf(float(h), 8.0)
	return clampf(_body_radius(n) * 2.0, 1.8, 6.0)


## Right-click without a drag (ch39): select what is under the cursor and act on it: arm the auto-attack on a hostile,
## use a friendly service or an object. Empty ground does nothing (the selection stays). Returns true when it acted.
## Outside an adventure the old model stays (right-click targets, left-click on the target acts; PROVISIONAL, B6).
func right_click(screen_pos: Vector2) -> bool:
	if not _campaign():
		return _right_click_legacy(screen_pos)
	var t := pick_at(screen_pos)
	if t == null:
		return false
	if t != target:
		set_target(t)
	return act()


## Left-click without a drag (ch39): select only (no new attack). Returns true when something was selected (the
## Player then skips its own click-to-use pick). Outside an adventure: the old act-on-the-target click.
func left_click(screen_pos: Vector2) -> bool:
	if not _campaign():
		return _left_click_legacy(screen_pos)
	var t := pick_at(screen_pos)
	if t == null:
		return false
	set_target(t)
	return true


# --- the old mouse model (outside an adventure, unchanged from Oct 12) --------------------------------------------------

## Right-click without a drag: target what is under the cursor, or clear on empty ground.
func _right_click_legacy(screen_pos: Vector2) -> bool:
	var hit := ray_pick(screen_pos)
	var t: Node3D = null
	if not hit.is_empty():
		t = targetable_from(hit["collider"], int(hit.get("shape", -1)))
	if t == null:
		t = _nearest_to_ray(screen_pos)
	set_target(t)
	return false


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


## Left-click without a drag: on the current target -> act. Returns true when handled.
func _left_click_legacy(screen_pos: Vector2) -> bool:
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


# --- the three candidate lists (build-1-40 B6) ------------------------------------------------------------------------

func _campaign() -> bool:
	var camp := get_node_or_null(^"/root/Campaign")
	return camp != null and bool(camp.call("is_active"))


func _authority() -> Node:
	var a := ads()
	return a.call("combat") as Node if a and a.has_method("combat") else null


static func _alive(n: Node) -> bool:
	if n.has_method("is_alive"):
		return bool(n.call("is_alive"))
	var hp: Variant = n.get("hp")
	return hp == null or float(hp) > 0.0


## Never selectable: protected actors (the canon "never targeted" ones carry the group or meta "untargetable").
static func _protected(n: Node) -> bool:
	return n.is_in_group(&"untargetable") or bool(n.get_meta(&"untargetable", false))


static func generation_of(n: Node) -> int:
	return int(n.get_meta(&"spawn_generation", 0)) if n != null and is_instance_valid(n) else -1


func _live3d(n: Node) -> bool:
	return n != null and is_instance_valid(n) and n is Node3D and n.is_inside_tree() and (n as Node3D).is_visible_in_tree() \
		and not _protected(n)


## A live attackable unit (the combat contract), never an ally, a resource or a protected actor.
func is_hostile(n: Node) -> bool:
	if not _live3d(n) or n == player:
		return false
	if not n.is_in_group(&"combat_target") or not n.has_method("take_hit"):
		return false
	if n.is_in_group(&"campaign_ally") or n.is_in_group(&"gather_node"):
		return false
	return _alive(n)


func is_friendly(n: Node) -> bool:
	if n == player and player != null:
		return true
	if not _live3d(n):
		return false
	for g: StringName in FRIENDLY_GROUPS:
		if n.is_in_group(g):
			return _alive(n)
	return false


func is_interactable(n: Node) -> bool:
	if not _live3d(n) or n == player or is_hostile(n) or is_friendly(n):
		return false
	for g: StringName in INTERACT_GROUPS:
		if n.is_in_group(g):
			return not n.has_method("is_alive") or bool(n.call("is_alive"))
	return false


## "hostile", "friendly", "neutral" (an object or resource) or "" (nothing).
func reaction_of(n: Node) -> String:
	if n == null or not is_instance_valid(n):
		return ""
	if is_hostile(n):
		return "hostile"
	if is_friendly(n):
		return "friendly"
	return "neutral"


func hostile_candidates() -> Array[Node3D]:
	return _gather(HOSTILE_GROUPS, is_hostile)


func friendly_candidates() -> Array[Node3D]:
	return _gather(FRIENDLY_GROUPS, func(n: Node) -> bool: return n != player and is_friendly(n))


func interactable_candidates() -> Array[Node3D]:
	return _gather(INTERACT_GROUPS, is_interactable)


func _gather(groups: Array[StringName], ok: Callable) -> Array[Node3D]:
	var out: Array[Node3D] = []
	if not is_inside_tree():
		return out
	for g: StringName in groups:
		for n: Node in get_tree().get_nodes_in_group(g):
			if n is Node3D and not out.has(n) and bool(ok.call(n)):
				out.append(n as Node3D)
	return out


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
	var old: Node3D = target if is_instance_valid(target) else null
	target = t
	_watch_exit(old, false)
	_watch_exit(t, true)
	target_gen = generation_of(t)
	if t != null and is_hostile(t):
		last_hostile = t
	target_changed.emit(t)


func clear_target() -> void:
	set_target(null)


## build-1-40 B6: a selected (or focused) node that leaves the tree (despawn, free) drops out of the selection at once,
## so nobody (the old ability bar, the combat authority, the HUD bridge) ever reads a freed reference.
func _watch_exit(n: Node, on: bool) -> void:
	if n == null or not is_instance_valid(n) or n == player:
		return
	var have: Callable = Callable()
	for c: Dictionary in n.tree_exiting.get_connections():
		var cc: Callable = c["callable"]
		if cc.get_object() == self and cc.get_method() == &"_on_selected_exiting":
			have = cc
	if on and not have.is_valid():
		n.tree_exiting.connect(_on_selected_exiting.bind(n))
	elif not on and have.is_valid() and n != focus and n != target:
		n.tree_exiting.disconnect(have)


func _on_selected_exiting(n: Node) -> void:
	if n == focus:
		focus = null
		focus_changed.emit(null)
	if n == target:
		stop_acting()
		target = null
		target_gen = -1
		target_changed.emit(null)


## Tab (reverse = Shift+Tab). In an adventure: the ch39 hostile cycle; outside one: the old mixed list.
func cycle_target(reverse: bool = false) -> Node3D:
	if _campaign():
		return _cycle("hostile", reverse)
	return _cycle_legacy(reverse)


## Ctrl+Tab (reverse = Ctrl+Shift+Tab): allies and story NPCs in front (the same order rules).
func cycle_friendly(reverse: bool = false) -> Node3D:
	return _cycle("friendly", reverse)


## The eligible units of a cycle: within CYCLE_RANGE (3D) and the forward CYCLE_CONE_DEG of the camera's view,
## sorted by distance (0.1 m), then the angle from the screen centre (0.1 degree), then the instance id.
func cycle_list(kind: String) -> Array[Node3D]:
	var cam: Camera3D = player.call("active_camera") if player else null
	var eye := cam.global_position if cam else player.global_position
	var fwd := -(cam.global_transform.basis.z if cam else player.global_transform.basis.z)
	var flat := Vector3(fwd.x, 0.0, fwd.z)
	flat = flat.normalized() if flat.length() > 0.01 else Vector3.FORWARD
	var rows: Array = []
	for n: Node3D in (hostile_candidates() if kind == "hostile" else friendly_candidates()):
		var d := n.global_position.distance_to(player.global_position)
		if d > CYCLE_RANGE:
			continue
		var to := n.global_position - player.global_position
		to.y = 0.0
		if to.length() > 0.01 and rad_to_deg(flat.angle_to(to.normalized())) > CYCLE_CONE_DEG * 0.5:
			continue
		var view := (n.global_position + Vector3.UP * 0.9) - eye
		var ang := rad_to_deg(fwd.angle_to(view.normalized())) if view.length() > 0.01 else 0.0
		rows.append([roundi(d * 10.0), roundi(ang * 10.0), n.get_instance_id(), n])
	rows.sort_custom(_row_less)
	var out: Array[Node3D] = []
	for r: Array in rows:
		out.append(r[3] as Node3D)
	return out


static func _row_less(a: Array, b: Array) -> bool:
	for k: int in 3:
		if int(a[k]) != int(b[k]):
			return int(a[k]) < int(b[k])
	return false


func _cycle(kind: String, reverse: bool) -> Node3D:
	var order: Array[Node3D] = []
	if kind == _cycle_kind and clock < _cycle_until:
		for v: Variant in _cycle_order:   # the frozen order, skipping what became invalid (or was freed)
			if is_instance_valid(v) and (is_hostile(v as Node) if kind == "hostile" else is_friendly(v as Node)):
				order.append(v as Node3D)
	if order.is_empty():
		order = cycle_list(kind)
	_cycle_kind = kind
	_cycle_order = order
	_cycle_until = clock + CYCLE_FREEZE_S
	if order.is_empty():
		return null
	var i := order.find(target)
	if i < 0:
		i = order.size() - 1 if reverse else 0
	else:
		i = posmod(i + (-1 if reverse else 1), order.size())
	set_target(order[i])
	return target


## F1 (not bound yet: the ch39 preset is Tyler's call): select yourself.
func select_self() -> void:
	set_target(player)


## G (not bound yet): the last valid hostile.
func select_last_hostile() -> Node3D:
	if last_hostile != null and is_instance_valid(last_hostile) and is_hostile(last_hostile):
		set_target(last_hostile)
		return target
	return null


## The selected unit's own target (F, not bound yet): what a creature is attacking, or null.
func target_of_target() -> Node3D:
	if not target_valid():
		return null
	for prop: String in ["threat_target", "aggro_target", "_target"]:
		var v: Variant = target.get(prop)
		if v is Node3D and is_instance_valid(v):
			return v as Node3D
	return null


## A second unit to watch (ch39 focus): never replaces the selection and never attacks by itself.
func set_focus(n: Node3D) -> void:
	var f: Node3D = n if n != null and (is_hostile(n) or is_friendly(n)) else null
	if f == focus:
		return
	var old: Node3D = focus if is_instance_valid(focus) else null
	focus = f
	_watch_exit(old, false)
	_watch_exit(f, true)
	focus_changed.emit(f)


func focus_valid() -> bool:
	return focus != null and is_instance_valid(focus) and focus.is_inside_tree() and (is_hostile(focus) or is_friendly(focus))


## The old Tab (outside an adventure): the next target in front, nearest first, cycling.
func _cycle_legacy(reverse: bool = false) -> Node3D:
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
	var i := list.size() - 1 if reverse else 0
	for k: int in list.size():
		if list[k][1] == target:
			i = posmod(k + (-1 if reverse else 1), list.size())
	set_target(list[i][1])
	return target


func target_valid() -> bool:
	if target == null or not is_instance_valid(target) or not target.is_inside_tree():
		return false
	if target.has_method("is_alive") and not bool(target.call("is_alive")):
		return false
	if generation_of(target) != target_gen:   # build-1-40 B6: a respawned or reused actor is not the selected one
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
	var dy_ok := 9.0 if tt.is_in_group(&"gather_node") and tt.get("fishing") == true else 4.0   # a bank stands above the water (B6: a node without "fishing" is not one)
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
	if tt == player:   # build-1-40 B6
		return "self"
	if is_friendly(tt):
		return "friendly"
	if tt.is_in_group(&"campaign_interactable"):
		return "object"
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
	if _campaign():   # build-1-40 B6 (ch39): hostile -> arm the auto-attack (waits out of range); friendly -> its service
		if is_hostile(target):
			return arm_auto_attack()
		if target == player:
			return false
		if is_friendly(target) or target.is_in_group(&"campaign_interactable"):
			return _interact(target)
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
	auto_wait = ""
	if gathering and bool(gathering.call("is_active")):
		gathering.call("stop", "stopped")


## build-1-40 B6: arms the auto-attack on the selected hostile (adventure). It stays armed while the target is out of
## reach (no hits, no auto-walk, no turning) until stop, clear, death or another selection. Returns true when armed.
func arm_auto_attack() -> bool:
	if not target_valid() or not is_hostile(target):
		return false
	cancel_gathering_for_combat()
	auto_attack = true
	acted.emit("attack")
	_tick_auto_attack()
	return true


## T (not bound yet: the ch39 preset is Tyler's call): toggles the auto-attack on the selected hostile.
func toggle_auto_attack() -> bool:
	if auto_attack:
		auto_attack = false
		auto_wait = ""
		return false
	return arm_auto_attack()


## build-1-40 B6: the homestead gathering (and the old gathering loop) gives way to a combat action, so it never keeps
## the HUD cast slot (ch60: cancel_for_combat_or_ui from the real dispatch points).
func cancel_gathering_for_combat() -> void:
	if gathering and bool(gathering.call("is_active")):
		gathering.call("stop", "combat")
	if not is_inside_tree():
		return
	for n: Node in get_tree().get_nodes_in_group(&"use_priority"):
		if n.has_method("cancel_for_combat_or_ui") and n.get("active") != null and str(n.get("active")) != "":
			n.call("cancel_for_combat_or_ui")


## build-1-40 B6: uses an interactable (or a friendly's service) WITHOUT touching the selection (ch39: interacting
## never overwrites a valid combat target). Returns true when something started.
func _interact(n: Node3D) -> bool:
	if n == null or not is_instance_valid(n):
		return false
	if n.is_in_group(&"campaign_interactable") and n.has_method("act"):
		if n.has_method("is_available") and not bool(n.call("is_available")):
			return false
		var at: Vector3 = n.call("interact_position") if n.has_method("interact_position") else n.global_position
		var rng: float = float(n.get("range_m")) if n.get("range_m") != null else 3.0
		if at.distance_to(player.global_position + Vector3(0, 1.0, 0)) > rng:
			too_far_hint()
			return false
		n.call("act", player)
		interactions += 1
		acted.emit("use")
		return true
	if not in_reach(n):
		too_far_hint()
		return false
	if n.is_in_group(&"gather_node"):
		var ok := bool(gathering.call("start", n))
		if ok:
			interactions += 1
		return ok
	if n.has_method("use"):
		n.call("use")
		interactions += 1
		acted.emit("use")
		return true
	return false


## E: the current target if it is in reach, otherwise the nearest usable thing in reach (fishing: E answers a bite).
## Returns true when handled. build-1-40 B6: in an adventure a selected hostile is never replaced by what E uses.
func use_pressed() -> bool:
	if bool(gathering.call("is_active")) and bool(gathering.call("on_use")):
		return true
	var keep := _campaign() and target_valid() and is_hostile(target)
	if target_valid() and in_reach() and not keep:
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
		if keep:
			return _interact(best)
		set_target(best)
		return act()
	return false


func _physics_process(delta: float) -> void:
	clock += delta
	if target != null and not target_valid():
		var was := target
		target = null
		target_gen = -1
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
		auto_wait = ""
		return
	if _campaign():
		_tick_campaign_auto_attack()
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


## build-1-40 B6 (ch39): the armed auto-attack in an adventure. The swing is the combat authority's (player_combat.light
## -> CombatAuthority.auto_attack, the class's level-1 technique at its own cadence); here it only waits: out of reach
## it stays armed with a throttled "Out of range" hint, never walks, never turns the player.
func _tick_campaign_auto_attack() -> void:
	if not is_hostile(target):
		auto_attack = false
		auto_wait = ""
		return
	var au := _authority()
	var basic := basic_attack_id()
	if au == null or basic == "":
		auto_wait = "unavailable"
		return
	var why := str(au.call("can_use", basic, target))
	auto_wait = why
	if why == "out_of_range":
		_throttled_hint("Out of range", "too_far")
		return
	if why != "":
		return   # gcd, cooldown, resource, channeling: wait for the next tick
	var c := _combat()
	if c:
		c.call("light")
	else:
		au.call("auto_attack")


## The class's basic attack (its level-1 signature technique), "" outside an adventure.
func basic_attack_id() -> String:
	var au := _authority()
	if au == null or not _campaign():
		return ""
	for id: Variant in (au.call("class_info", "") as Dictionary).get("abilities", []):
		var ab: Dictionary = au.call("ability", str(id))
		if int(ab.get("level", 0)) == 1 and str(ab.get("kind", "")) == "signature":
			return str(id)
	return ""


func _throttled_hint(text: String, key: String) -> void:
	if clock - _hint_at < HINT_EVERY_S:
		return
	_hint_at = clock
	var n := get_node_or_null(^"/root/Notify")
	if n:
		n.call("post", "hint", text, {"key": key, "priority": 0})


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
		# build-1-40 B6 (ch39): Shift+Tab reverses; Ctrl+Tab / Ctrl+Shift+Tab cycle friendly units
		var mods := event as InputEventWithModifiers
		var shift := mods != null and mods.shift_pressed
		if mods != null and mods.ctrl_pressed:
			cycle_friendly(shift)
		else:
			cycle_target(shift)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("target_act"):   # a gamepad button (the mouse goes through left_click / right_click)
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
	if bool(ads().call("is_class_ability", id)):   # build-1-40 B6: a class technique is the combat authority's call
		return class_blocked_reason(id)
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


## build-1-40 B6: the combat authority's verdict on a class technique, in this file's words ("" = it can run now;
## a press in the last 0.15 s of the GCD is accepted: the authority queues it).
func class_blocked_reason(id: String) -> String:
	var au := _authority()
	if au == null:
		return "unknown"
	if not is_instance_valid(target):   # never let the authority read a freed selection
		target = null
		if target_gen != -1:   # it was a real selection (target_gen is -1 only with nothing selected): tell listeners once
			target_gen = -1
			stop_acting()
			target_changed.emit(null)
	var why := str(au.call("can_use", id, null))
	if why == "gcd":
		var q: float = float((au.get_script() as GDScript).get_script_constant_map().get("QUEUE_S", 0.15))
		if float(au.call("gcd_left")) <= q + 0.0001:
			return ""
	return str(CLASS_WHY.get(why, why))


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
	if bool(a.get("campaign", false)):   # build-1-40 B6: a class technique first ends the homestead gathering
		cancel_gathering_for_combat()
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
	if target_valid() and target_kind() == "creature" and in_reach() and not _campaign():   # B6: no auto-turn (ch39)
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
