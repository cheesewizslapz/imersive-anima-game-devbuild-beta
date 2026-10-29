extends Node
## Player melee, Warrior (first-playable S3, 2026-10-29). Canon: 55 "Warrior execution through the opening range" and
## data/campaign/opening_warrior_action_contracts.json (copy of canon opening_warrior_action_contracts.csv).
## - CL01_A01 Measured Blow: selected hostile within 3 m, hit at 0.22 s of a 0.65 s motion, coefficient 1.0, +12
##   Resolve on a hit. Auto-attack (T or right-click) repeats A01 through the same 1.5 s cadence.
## - CL01_A02 Iron Guard (L5): 3 s self guard, frontal 120 deg, -45 % direct damage. Cost 20, cooldown 12 s.
## - CL01_A08 Shield Turn (L2 node, learned with a point): 0.5 s frontal window; the first frontal melee hit in it is
##   blocked and countered once at 0.8 when the attacker is within 3 m. Cost 10, cooldown 8 s on commit.
## - CL01_A09 Sweeping Reach (L4 node): 120 deg sweep within 3 m at 0.35 s of 0.9 s, up to 5 enemies, 1.1 each.
##   Candidates frozen at the hit moment. Cost 15, cooldown 8 s.
## - CL01_A10 Rallying Call (L8 node): heal pulse at 0.3 s, 0.8 x attack rating to self (no allies yet). Cost 20, cd 20 s.
## - CL01_A03 Driving Charge (L10): visible selected hostile within 12 m on an unobstructed line, 12 m/s, stops 1.5 m
##   short or at collision, one 1.3 hit on contact plus 0.5 s stagger. Cost 20, cooldown 14 s.
## Offensive actions (A01, A03, A09, A10) share the 1.5 s GCD from commit; guards use only their own cooldowns.
## Damage = round(attack_rating x coefficient) (01-Game-Rules: AR from the class table; no gear/mitigation yet,
## PROVISIONAL). Resolve is class_progress.resource (starts 0, max 100).
## Slots: keys 1-0, -, = are the 12 main slots; Shift + key the 12 secondary slots (all empty for now). A slot whose
## ability is not owned reports "unavailable". Tree techniques are learned with class points (stored as the choice
## "learned:<node>"); press N for the STAND-IN learn prompt.
## Left-click selects the hostile under the cursor; Tab cycles hostiles within 30 m. A gathering or story press
## never changes the target (DECISION-LOG:32): only these combat inputs do.
## Cooldown deadlines run on this node's clock; they are mirrored to quests.campaign.cooldown_ready_utc_ms (UTC ms)
## and restored on load; defeat and rest never reset them.

signal action_committed(ability: String)
signal hit_landed(ability: String, target: Node3D, amount: int)
signal target_changed(target: Node3D)

const ACTIONS := "res://data/campaign/opening_warrior_action_contracts.json"
const TREE := "res://data/campaign/class_tree_nodes.json"
const GCD_S := 1.5
const MELEE_M := 3.0
const CHARGE_M := 12.0
const CHARGE_SPEED := 12.0
const CHARGE_STOP_M := 1.5
const FRONT_HALF_DEG := 60.0
const RESOLVE_ON_HIT := 12
const OFFENSIVE: Array[String] = ["CL01_A01", "CL01_A03", "CL01_A09", "CL01_A10"]
## Motion timing per ability: [hit_at_s, total_s] (canon text; A03's hit is on contact).
const TIMING := {"CL01_A01": [0.22, 0.65], "CL01_A09": [0.35, 0.9], "CL01_A10": [0.3, 0.6], "CL01_A02": [0.0, 0.2], "CL01_A08": [0.0, 0.2], "CL01_A03": [0.0, 0.2]}
const COEFF := {"CL01_A01": 1.0, "CL01_A03": 1.3, "CL01_A08": 0.8, "CL01_A09": 1.1, "CL01_A10": 0.8}
const NAMES := {"CL01_A01": "Measured Blow", "CL01_A02": "Iron Guard", "CL01_A03": "Driving Charge", "CL01_A08": "Shield Turn", "CL01_A09": "Sweeping Reach", "CL01_A10": "Rallying Call"}
const SLOT_KEYS: Array[int] = [KEY_1, KEY_2, KEY_3, KEY_4, KEY_5, KEY_6, KEY_7, KEY_8, KEY_9, KEY_0, KEY_MINUS, KEY_EQUAL]

var host: Node = null
var campaign: Node = null
var vitals: Node = null            ## graves.gd (player HP lives on OpeningMQ01; graves applies damage)
var enabled: bool = true
var clock: float = 0.0
var target: Node3D = null
var auto_attack: bool = false
var gcd_ready: float = 0.0
var cooldowns: Dictionary = {}     ## ability -> ready time on clock
var actions: Dictionary = {}       ## ability -> contract row
var node_of: Dictionary = {}       ## ability -> tree node id (techniques)
var slots: Array[String] = ["CL01_A01", "CL01_A02", "CL01_A08", "CL01_A09", "CL01_A10", "CL01_A03", "", "", "", "", "", ""]
var slots2: Array[String] = ["", "", "", "", "", "", "", "", "", "", "", ""]
var pending: Dictionary = {}       ## {ability, t, hit_at, ends_at, target, done}
var guard_until: float = -1.0
var parry_until: float = -1.0
var parry_used: bool = true
var charge: Dictionary = {}        ## {target, from}
var log_lines: Array[String] = []


func _init() -> void:
	name = "PlayerMelee"


func setup(p_host: Node, p_campaign: Node, p_vitals: Node) -> void:
	host = p_host
	campaign = p_campaign
	vitals = p_vitals
	var rows: Variant = JSON.parse_string(FileAccess.get_file_as_string(ACTIONS))
	if rows is Array:
		for r: Variant in rows:
			actions[str(r.ability)] = r
	var tn: Variant = JSON.parse_string(FileAccess.get_file_as_string(TREE))
	if tn is Array:
		for r: Variant in tn:
			if str(r.get("class_id", "")) == "CL01" and r.get("ability") != null:
				node_of[str(r.ability)] = str(r.id)
	_restore_cooldowns()


func player() -> Node3D:
	return host.get("player") as Node3D if host != null else null


func cp() -> Node:
	return campaign.class_progress


func ar() -> int:
	return int(cp().attack_rating())


func facing() -> Vector3:
	var p := player()
	var v: Node3D = p.get("visual") if p != null else null
	var r := v.global_rotation.y if v != null else 0.0
	return Vector3(sin(r), 0, cos(r))


func face(at: Vector3) -> void:
	var p := player()
	var v: Node3D = p.get("visual") if p != null else null
	if v == null:
		return
	var d := at - p.global_position
	d.y = 0
	if d.length() > 0.01:
		v.global_rotation.y = atan2(d.x, d.z)


# --- ownership, cost, readiness ---------------------------------------------------------------------------------

func learned(node_id: String) -> bool:
	return bool((campaign.state.get("choices", {}) as Dictionary).get("learned:" + node_id, false))


func points_total() -> int:
	var n := 0
	for l: int in range(1, int(cp().level()) + 1):
		n += int(cp().points(l))
	return n


func points_spent() -> int:
	var n := 0
	for k: Variant in (campaign.state.get("choices", {}) as Dictionary):
		if str(k).begins_with("learned:") and bool(campaign.state.choices[k]):
			n += 1
	return n


func learnable() -> Array[String]:
	var out: Array[String] = []
	if points_total() - points_spent() <= 0:
		return out
	for n: String in cp().tree_nodes():
		if not learned(n) and node_of.values().has(n):
			out.append(n)
	return out


func learn(node_id: String) -> Dictionary:
	if not learnable().has(node_id):
		return {"ok": false, "reason": "not_learnable"}
	return campaign.submit_now("learn:" + node_id, {"type": "choice", "key": "learned:" + node_id, "value": true})


func owned(ability: String) -> bool:
	if ability == "" or not actions.has(ability):
		return false
	if node_of.has(ability):
		return (cp().tree_nodes() as Array).has(node_of[ability]) and learned(str(node_of[ability]))
	return (cp().signatures() as Array).has(ability)


func cost(ability: String) -> int:
	return int((actions.get(ability, {}) as Dictionary).get("resource_cost", 0))


func cooldown_s(ability: String) -> float:
	return float((actions.get(ability, {}) as Dictionary).get("cooldown_seconds", 0))


func cooldown_left(ability: String) -> float:
	return maxf(float(cooldowns.get(ability, 0.0)) - clock, 0.0)


func slot_state(i: int, secondary: bool = false) -> Dictionary:
	var ab := (slots2 if secondary else slots)[i] if i >= 0 and i < 12 else ""
	if ab == "" or not owned(ab):
		return {"ability": ab, "available": false, "reason": "unavailable"}
	return {"ability": ab, "available": true, "cooldown": cooldown_left(ab), "gcd": maxf(gcd_ready - clock, 0.0) if OFFENSIVE.has(ab) else 0.0}


func hostiles(radius: float) -> Array[Node3D]:
	var out: Array[Node3D] = []
	var p := player()
	if p == null:
		return out
	for n: Node in get_tree().get_nodes_in_group(&"hostile_target"):
		var c := n as Node3D
		if c != null and bool(c.call("targetable")) and c.global_position.distance_to(p.global_position) <= radius:
			out.append(c)
	out.sort_custom(func(a: Node3D, b: Node3D) -> bool: return a.global_position.distance_to(p.global_position) < b.global_position.distance_to(p.global_position))
	return out


func select(t: Node3D) -> void:
	target = t
	target_changed.emit(t)


func target_valid() -> bool:
	return target != null and is_instance_valid(target) and bool(target.call("targetable"))


func cycle_target() -> void:
	var list := hostiles(30.0)
	if list.is_empty():
		select(null)
		return
	var i := list.find(target)
	select(list[(i + 1) % list.size()])


func _flat_dist(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


func _line_clear(a: Vector3, b: Vector3) -> bool:
	var p := player()
	var q := PhysicsRayQueryParameters3D.create(a + Vector3(0, 1.0, 0), b + Vector3(0, 1.0, 0))
	q.exclude = [p.get_rid()]
	return p.get_world_3d().direct_space_state.intersect_ray(q).is_empty()


# --- using abilities ----------------------------------------------------------------------------------------------

func use_slot(i: int, secondary: bool = false) -> Dictionary:
	var st := slot_state(i, secondary)
	if not bool(st.available):
		_note("That slot is unavailable.")
		return {"ok": false, "reason": "unavailable"}
	return try_use(str(st.ability))


func try_use(ability: String) -> Dictionary:
	var r := _check(ability)
	if not bool(r.ok):
		return r
	var p := player()
	if host.get("starter_resources") != null:
		host.starter_resources.cancel_for_combat_or_ui()
	cp().add_resource(-cost(ability))
	if cooldown_s(ability) > 0.0:
		cooldowns[ability] = clock + cooldown_s(ability)
		_mirror_cooldowns()
	if OFFENSIVE.has(ability):
		gcd_ready = clock + GCD_S
	var tm: Array = TIMING.get(ability, [0.0, 0.2])
	pending = {"ability": ability, "t": clock, "hit_at": clock + float(tm[0]), "ends_at": clock + float(tm[1]), "target": target, "done": false}
	match ability:
		"CL01_A02":
			guard_until = clock + 3.0
			pending.done = true
		"CL01_A08":
			parry_until = clock + 0.5
			parry_used = false
			pending.done = true
		"CL01_A03":
			charge = {"target": target, "from": p.global_position}
			pending.ends_at = clock + CHARGE_M / CHARGE_SPEED + 0.3
	if target_valid() and ability != "CL01_A02" and ability != "CL01_A08":
		face(target.global_position)
	log_lines.append("commit:%s@%.3f" % [ability, clock])
	action_committed.emit(ability)
	return {"ok": true, "ability": ability}


func _check(ability: String) -> Dictionary:
	if not enabled:
		return {"ok": false, "reason": "disabled"}
	if not owned(ability):
		return {"ok": false, "reason": "unavailable"}
	if not pending.is_empty() and clock < float(pending.ends_at):
		return {"ok": false, "reason": "busy"}
	if cooldown_left(ability) > 0.0:
		return {"ok": false, "reason": "cooldown"}
	if OFFENSIVE.has(ability) and clock < gcd_ready:
		return {"ok": false, "reason": "gcd"}
	if int(cp().resource) < cost(ability):
		return {"ok": false, "reason": "no_resolve"}
	var p := player()
	if ability == "CL01_A01":
		if not target_valid() or _flat_dist(target.global_position, p.global_position) > MELEE_M:
			return {"ok": false, "reason": "no_target_in_range"}
	if ability == "CL01_A03":
		if not target_valid():
			return {"ok": false, "reason": "no_target"}
		var d := _flat_dist(target.global_position, p.global_position)
		if d > CHARGE_M or not _line_clear(p.global_position, target.global_position):
			return {"ok": false, "reason": "no_clear_path"}
	return {"ok": true}


func _deal(ability: String, t: Node3D, coeff: float) -> int:
	var amount := int(round(ar() * coeff))
	var dealt := int(t.call("take_hit", amount, player()))
	if dealt > 0:
		hit_landed.emit(ability, t, dealt)
		log_lines.append("hit:%s:%s:%d@%.3f" % [ability, str(t.get("id")), dealt, clock])
	return dealt


func _resolve_pending() -> void:
	var ab := str(pending.ability)
	var p := player()
	match ab:
		"CL01_A01":
			var t: Node3D = pending.target
			if t != null and is_instance_valid(t) and bool(t.call("targetable")) and _flat_dist(t.global_position, p.global_position) <= MELEE_M + 0.5:
				if _deal(ab, t, COEFF[ab]) > 0:
					cp().add_resource(RESOLVE_ON_HIT)
		"CL01_A09":
			var fwd := facing()
			var hit := 0
			for c: Node3D in hostiles(MELEE_M):
				if hit >= 5:
					break
				var d := c.global_position - p.global_position
				d.y = 0
				if d.length() < 0.05 or rad_to_deg(fwd.angle_to(d.normalized())) <= FRONT_HALF_DEG:
					if _line_clear(p.global_position, c.global_position):
						_deal(ab, c, COEFF[ab])
						hit += 1
		"CL01_A10":
			if vitals != null:
				vitals.call("heal", int(round(ar() * float(COEFF[ab]))))
	pending.done = true


func _step_charge(delta: float) -> void:
	var p := player()
	var t: Node3D = charge.target
	if t == null or not is_instance_valid(t) or not bool(t.call("targetable")):
		charge = {}
		return
	var to := t.global_position - p.global_position
	to.y = 0
	var left := to.length() - CHARGE_STOP_M
	if left <= 0.0:
		_deal("CL01_A03", t, COEFF["CL01_A03"])
		t.call("stagger", 0.5)
		charge = {}
		pending.done = true
		return
	var stepv := to.normalized() * minf(CHARGE_SPEED * delta, left)
	var col: KinematicCollision3D = (p as CharacterBody3D).move_and_collide(stepv) if p is CharacterBody3D else null
	if col != null:
		# Stopped early by a collision: no hit through terrain, the charge just ends.
		charge = {}
		pending.done = true
		log_lines.append("charge:blocked@%.3f" % clock)


## Incoming direct damage from an attacker (creature lunge). Returns the damage left after guards (0 = blocked).
func incoming(amount: int, attacker: Node3D) -> int:
	var p := player()
	var frontal := true
	if attacker != null and p != null:
		var d := attacker.global_position - p.global_position
		d.y = 0
		frontal = d.length() < 0.05 or rad_to_deg(facing().angle_to(d.normalized())) <= FRONT_HALF_DEG
	if clock <= parry_until and not parry_used and frontal:
		parry_used = true
		log_lines.append("parry@%.3f" % clock)
		if attacker != null and _flat_dist(attacker.global_position, p.global_position) <= MELEE_M and attacker.has_method("take_hit"):
			_deal("CL01_A08", attacker, COEFF["CL01_A08"])
		return 0
	if clock <= guard_until and frontal:
		return int(round(amount * 0.55))
	return amount


## Defeat: every active advantage ends; cooldown deadlines keep running (44:99).
func clear_effects() -> void:
	guard_until = -1.0
	parry_until = -1.0
	parry_used = true
	pending = {}
	charge = {}
	auto_attack = false
	select(null)


func _physics_process(delta: float) -> void:
	clock += delta
	if not enabled:
		return
	if not charge.is_empty():
		_step_charge(delta)
	if not pending.is_empty() and not bool(pending.done) and clock >= float(pending.hit_at) and str(pending.ability) != "CL01_A03":
		_resolve_pending()
	if auto_attack:
		if not target_valid():
			auto_attack = false
		elif pending.is_empty() or clock >= float(pending.ends_at):
			if _flat_dist(target.global_position, player().global_position) <= MELEE_M and clock >= gcd_ready:
				try_use("CL01_A01")


func _busy_ui() -> bool:
	var op: Node = host.get_node_or_null(^"OpeningMQ01") if host != null else null
	return op != null and op.get("dialogue") != null and bool(op.get("dialogue").call("busy"))


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or _busy_ui():
		return
	if event is InputEventKey and event.pressed and not event.echo:
		var k := (event as InputEventKey).physical_keycode
		var i := SLOT_KEYS.find(k)
		if i >= 0:
			use_slot(i, (event as InputEventKey).shift_pressed)
		elif k == KEY_T:
			_auto_on()
		elif k == KEY_TAB:
			cycle_target()
			get_viewport().set_input_as_handled()
		elif k == KEY_N:
			_learn_prompt()
	elif event is InputEventMouseButton and event.pressed:
		var mb := event as InputEventMouseButton
		if mb.button_index == MOUSE_BUTTON_RIGHT:
			_auto_on()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			var t := _pick(mb.position)
			if t != null:
				select(t)


func _auto_on() -> void:
	if not target_valid():
		cycle_target()
	if target_valid():
		auto_attack = true
		try_use("CL01_A01")


## The hostile nearest the cursor ray (within 1.2 m of it), or null. Never clears the current target on a miss.
func _pick(screen: Vector2) -> Node3D:
	var cam := get_viewport().get_camera_3d()
	if cam == null:
		return null
	var o := cam.project_ray_origin(screen)
	var d := cam.project_ray_normal(screen)
	var best: Node3D = null
	var best_d := 1.2
	for c: Node3D in hostiles(40.0):
		var centre := c.global_position + Vector3(0, 0.8, 0)
		var along := (centre - o).dot(d)
		if along <= 0.0:
			continue
		var miss := (o + d * along).distance_to(centre)
		if miss < best_d:
			best_d = miss
			best = c
	return best


func _learn_prompt() -> void:
	var op: Node = host.get_node_or_null(^"OpeningMQ01")
	if op == null:
		return
	var opts: Array = []
	for n: String in learnable():
		for ab: String in node_of:
			if node_of[ab] == n:
				opts.append({"id": n, "text": "Learn %s (1 class point)" % str(NAMES.get(ab, ab))})
	if opts.is_empty():
		_note("No technique to learn right now (%d point(s) free)." % (points_total() - points_spent()))
		return
	op.get("dialogue").call("prompt", "STAND-IN class techniques", opts, func(o: String) -> void: learn(o))


func _note(text: String) -> void:
	var op: Node = host.get_node_or_null(^"OpeningMQ01") if host != null else null
	if op != null:
		op.call("note", text)


# --- cooldown persistence -----------------------------------------------------------------------------------------

func _now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0)


func _mirror_cooldowns() -> void:
	var now := _now_ms()
	var out := {}
	for ab: String in cooldowns:
		var left := float(cooldowns[ab]) - clock
		if left > 0.0:
			out[ab] = now + int(left * 1000.0)
	campaign.submit_now("cooldowns:%d:%d" % [int(campaign.revision()), now], {"type": "set", "section": "cooldown_ready_utc_ms", "key": "CL01", "value": out, "save": false})


func _restore_cooldowns() -> void:
	var saved: Variant = (campaign.state.get("cooldown_ready_utc_ms", {}) as Dictionary).get("CL01", {})
	if not (saved is Dictionary):
		return
	var now := _now_ms()
	for ab: Variant in saved:
		var left := (float(saved[ab]) - now) / 1000.0
		if left > 0.0:
			cooldowns[str(ab)] = clock + left
