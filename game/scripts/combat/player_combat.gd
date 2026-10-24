extends Node
## The player's side of the combat test bed (avatar helper, Oct 11, 2026). A child of the Player named "combat".
## Keys (input actions, rebindable): F tap = next hit of the light combo, F hold (heavy_hold s) = heavy,
## R = special (aura + area hit, cooldown), Ctrl = roll (a short no-damage window), hold Q = guard (takes less).
## Every number comes from res://data/combat/moves.json and the character record (stats, move names).
## Hits follow the combat contract (VISION_CHARACTERS section 7): targets are nodes in group "combat_target"
## with take_hit(hit) / is_alive() / hit_radius; detection is distance plus a cone in front, no physics shapes.
## Health: take_hit lowers HP (guard and roll windows reduce or skip it), regen after a few seconds out of
## combat, and at 0 HP a "Knocked out" fade, then waking at the clearing (hub) or the arrival spot with full HP
## (menus_v1, Oct 11: at the nearest unlocked saved location, see _wake).
## While god mode flies there is no combat input and take_hit does nothing.
## Oct 15 (world-build): bodies whose record has "stow" carry their weapons on the back out of combat (after
## stow.after s, default 8) and draw them for any move or guard. Optional move keys (data/combat/moves.json):
##   draw_at / stow_at (s): the weapons leave / return to the back at these times (otherwise drawn at the start)
##   grip_set: the hand grips from the record's "grip_sets" while the weapons are drawn in this move
##   fx: {"scene", "at", ...}: a timed effect (scripts/combat/move_fx.gd) placed where the body stands at `at`
##   shake_at: {"time", "strength"}: a camera shake at a set time whether or not anything is hit
##   freeze (s): on the first hit, only the caster, the effect and the targets hit pause (not the whole game)
## Oct 15 (build lead; Tyler: "a lot more movement in abilities ... that god feel"): movement and fire keys.
##   move_scale: walking speed during the move (0 rooted .. 1 free; Cinder Cyclone steers)
##   clips: [[t, clip, speed], ...] more body clips at set times (jump start, then the strike)
##   dash: [{"at", "time", "speed", "up", "iframes", "input"}] a burst along the facing (or the keys' direction)
##   leap: {"at", "up", "forward", "time"} into the air; hover: {"from", "to", "gravity"} hang time
##   dive: {"at", "down", "forward"} straight down; land: {"radius", "damage", "knockback", "stagger", "shake",
##         "clip", "fire"} the impact when the feet touch (the move waits in the air for it, up to its duration)
##   spin: {"from", "to", "turns"} the body spins (skipped with Reduce Motion: a slower spin instead)
##   glide: {"seconds", "gravity"} after the move ends, a slow fall until landing
##   fire: [{"at", "kind": burst|line|ring|chain|puff, ...}] flames from scripts/combat/flame_fx.gd
##   air_ok: false keeps a move on the ground
## build-1-40 B5 (2026-10-20, PROVISIONAL), adventure path only (Campaign.is_active()): this runner only PRESENTS.
## Class damage, heals and shields come from the combat authority (scripts/campaign/combat_authority.gd, through
## AdventureSkills.combat()): F (light/heavy) and R (special) do nothing, _strike deals no damage, light() from the
## auto-attack runs the class's level-1 technique, start_ability_move(CLxx_Ayy) hands the technique to the authority,
## take_hit passes through the authority (guards, shields, reactive windows), max health follows the canon class level
## (100 + 24 per level) and out of combat health returns after 8 s at 10% of maximum per second (ch43). _wake is B7's.

signal health_changed(hp: float, max_hp: float)
signal hit_landed(target: Node, hit: Dictionary)
signal knocked_out
signal took_hit(amount: float)   # Oct 15 overnight: the combo meter drops on a hit taken
signal woke_up

const MOVES := "res://data/combat/moves.json"
const FX := "res://scripts/combat/combat_fx.gd"
const WAKE_HUB := Vector3(0.0, 0.0, 22.0)

var player: CharacterBody3D
var avatar: Node3D
var record: Dictionary = {}
var data: Dictionary = {}
var moves: Dictionary = {}
var hp: float = 100.0
var max_hp: float = 100.0
var guarding: bool = false
var knocked: bool = false
var hits_landed: int = 0
var last_move: String = ""
## the move now running
var move_id: String = ""
var move: Dictionary = {}
var move_t: float = 0.0
var _pending_hits: Array = []
var _slam_done: bool = true
var _combo: int = 0
var _combo_until: float = 0.0
var _queued_light: bool = false
var _cooldowns: Dictionary = {}
var _f_down: bool = false
var _f_time: float = 0.0
var _f_heavy_fired: bool = false
var _prev: Dictionary = {}
var _clock: float = 0.0
var _last_combat: float = -100.0
var _invuln_until: float = -1.0
var _stagger_left: float = 0.0
var _spawn: Vector3
var _spawn_set: bool = false
var _fx: Object
var _trail: Node3D
var _fx_done: bool = true
var _shake_done: bool = true
var _froze: bool = false
var _drawn: bool = false
var _stowed_back: bool = false
var _move_fx: Node3D
const MOVE_FX := "res://scripts/combat/move_fx.gd"
const FLAME := preload("res://scripts/combat/flame_fx.gd")
var _done_keys: Dictionary = {}       ## Oct 15: which timed motion / fire / clip entries already ran this move
var _await_land: Dictionary = {}
var _dash_from: Vector3
var _model_yaw: float = 0.0
var _spinning: bool = false
var _stow_at: float = -1.0     ## Oct 15: when the blade flick ends and the blades go on his back
var chiburis: int = 0          ## tests read it
var guard_held: bool = false   ## Oct 15: true while an ability holds the guard (player_skills.gd sets and clears it)
var _glide_left: float = 0.0
var _glide_gravity: float = 1.0
var _glide_hold: bool = false   ## Oct 15: the glide pose is held and must be let go


func _ready() -> void:
	player = get_parent() as CharacterBody3D
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(MOVES)) if FileAccess.file_exists(MOVES) else null
	data = v if v is Dictionary else {}
	moves = data.get("moves", {})
	_fx = load(FX).new()
	if player and player.has_signal("air_jumped"):
		player.connect("air_jumped", _on_air_jump)
	var cm: CanvasLayer = (load("res://scripts/combat/combo_meter.gd") as GDScript).new()   # Oct 15 overnight: combo + style rank
	cm.name = "combo_meter"
	add_child(cm)
	cm.call("setup", self)


func set_character(rec: Dictionary, av: Node3D) -> void:
	var frac := hp / maxf(max_hp, 1.0) if not record.is_empty() else 1.0
	record = rec
	avatar = av
	max_hp = float((rec.get("stats", {}) as Dictionary).get("hp", 100.0))
	hp = maxf(max_hp * frac, 1.0) if not knocked else max_hp
	_cancel_move()
	health_changed.emit(hp, max_hp)
	_hud_health()
	apply_campaign_stats()


# --- build-1-40 B5: the adventure path ---------------------------------------------------------------------------------

func _campaign() -> bool:
	var camp := get_node_or_null(^"/root/Campaign")
	return camp != null and bool(camp.call("is_active"))


func _authority() -> Node:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	return ads.call("combat") as Node if ads and ads.has_method("combat") else null


## In an adventure: maximum health from the canon class level (the same share of health is kept).
func apply_campaign_stats() -> void:
	if not _campaign():
		return
	var au := _authority()
	if au == null:
		return
	var frac := hp / maxf(max_hp, 1.0)
	max_hp = float(au.call("max_health", -1))
	if not knocked:
		hp = clampf(max_hp * frac, 1.0, max_hp)
	health_changed.emit(hp, max_hp)
	_hud_health()


## The authority's heal on the player. Returns the health actually restored.
func campaign_heal(amount: float) -> float:
	if knocked or hp <= 0.0 or amount <= 0.0:
		return 0.0
	var got := minf(amount, max_hp - hp)
	hp += got
	health_changed.emit(hp, max_hp)
	_hud_health()
	if got > 0.0:
		_fx.call("number", get_tree(), player.global_position + Vector3.UP * 2.0, got, "light")
	return got


## A class technique was committed: the regen delay restarts.
func mark_combat() -> void:
	_last_combat = _clock


## Presenter only (the authority already dealt the damage): the body's light or heavy move, no hits.
func present(kind: String) -> void:
	if avatar == null or knocked or is_flying() or move_id != "":
		return
	var ms: Dictionary = record.get("moves", {})
	var id := ""
	if kind == "heavy":
		id = str(ms.get("heavy", ""))
	else:
		var list: Array = ms.get("light", [])
		id = str(list[0]) if not list.is_empty() else ""
	if moves.has(id):
		_set_guard(false)
		start_move(id)
	_last_combat = _clock


func show_number(point: Vector3, amount: float, kind: String) -> void:
	_fx.call("number", get_tree(), point, amount, kind)


func is_alive() -> bool:
	return hp > 0.0 and not knocked


func is_flying() -> bool:
	var god := player.get_node_or_null(^"god_mode")
	return god != null and bool(god.get("flying"))


func _pressed(action: String) -> bool:
	return InputMap.has_action(action) and Input.is_action_pressed(action)


## Edge detection of our own (works with real keys and with Input.action_press from tests).
func _edge(action: String) -> int:
	var now := _pressed(action)
	var before := bool(_prev.get(action, false))
	_prev[action] = now
	return 1 if now and not before else (-1 if before and not now else 0)


func _physics_process(delta: float) -> void:
	_clock += delta
	if not _spawn_set and player.is_on_floor():
		_spawn = player.global_position
		_spawn_set = true
	var flying := is_flying()
	var f := _edge("attack")
	var r := _edge("special")
	var roll := _edge("roll")
	var q := _pressed("guard")
	var tree_busy := bool(player.get_meta("tree_climbing", false)) or bool(player.get_meta("tree_building", false))
	var can_act := bool(player.get("controls_enabled")) and not flying and not tree_busy and not knocked and avatar != null
	if flying:
		if move_id != "" or guarding:
			_cancel_move()
		_f_down = false
	if can_act and _stagger_left <= 0.0:
		if not _campaign():   # build-1-40 B5: no F/R damage inputs in an adventure (class techniques only)
			_read_attack(f, delta)
			if r == 1:
				special()
		elif f == 1 or (f == 0 and _pressed("attack") and _clock >= _next_auto):
			campaign_attack()   # 2026-10-24 (Tyler: "I couldn't attack"): the attack key works in an adventure too
		if roll == 1:
			do_roll()
		_set_guard(q or guard_held)   # Oct 15: an ability (Stone Guard) can hold the guard up without the key
	_stagger_left = maxf(_stagger_left - delta, 0.0)
	if player.is_on_floor():
		_air_dashes_left = int(record.get("air_dashes", 1 if str(record.get("element", "")) == "fire" else 0))
	_run_move(delta)
	if _glide_left > 0.0 and move_id == "":
		_glide_left -= delta
		player.set("gravity_scale", _glide_gravity if not player.is_on_floor() and _glide_left > 0.0 else 1.0)
		if player.is_on_floor():
			_glide_left = 0.0
		if _glide_hold and (_glide_left <= 0.0 or player.is_on_floor()):
			_glide_hold = false
			avatar.call("stop_action")
	_regen(delta)
	_update_trail()
	_auto_stow()


## Oct 15: weapons back on the body after a while out of combat.
func _auto_stow() -> void:
	if seconds_since_combat() < float((record.get("stow", {}) as Dictionary).get("after", 8.0)):
		_stow_at = -1.0   # fighting again: a flick that was under way starts over next time
	if avatar == null or move_id != "" or guarding or knocked or not bool(avatar.call("can_stow")) or bool(avatar.get("stowed")):
		return
	if seconds_since_combat() >= float((record.get("stow", {}) as Dictionary).get("after", 8.0)):
		# Oct 15 overnight: standing still, he flicks the blades clean first (his own "chiburi" clip), then sheathes
		var still := Vector2(player.velocity.x, player.velocity.z).length() < 0.4 and player.is_on_floor()
		if still and bool(avatar.call("has_clip", "chiburi")):
			if _stow_at < 0.0:
				var ln := float(avatar.call("clip_length", "chiburi"))
				avatar.call("play_action", "chiburi", 1.0, ln)
				_stow_at = _clock + ln * 0.92
				chiburis += 1
				return
			if _clock < _stow_at:
				return
		_stow_at = -1.0
		avatar.call("set_stowed", true)


func _read_attack(f: int, delta: float) -> void:
	var hold := float(data.get("heavy_hold", 0.35))
	if f == 1:
		_f_down = true
		_f_time = 0.0
		_f_heavy_fired = false
	elif _f_down and _pressed("attack"):
		_f_time += delta
		if not _f_heavy_fired and _f_time >= hold:
			_f_heavy_fired = true
			heavy()
	if f == -1 and _f_down:
		_f_down = false
		if not _f_heavy_fired:
			light()


var _next_auto: float = 0.0


## The attack key in an adventure (2026-10-24): with no living hostile selected it selects the nearest one in front
## (the same rule as Tab), then runs the class's level-1 technique through the combat authority (canon auto-attack,
## same 1.5 s cadence). Holding the key repeats it. When it cannot, the reason shows as red error text, like WoW.
func campaign_attack() -> bool:
	_next_auto = _clock + 0.25
	var au := _authority()
	var sk := player.get_node_or_null(^"skills")
	if au == null:
		return false
	if au.call("selected") == null and sk != null and sk.has_method("cycle_target"):
		sk.call("cycle_target", false)
	if au.call("selected") == null:
		_attack_error("No enemy in front of you")
		return false
	var ok := bool(au.call("auto_attack"))
	if not ok:
		var why := ""
		for id: Variant in (au.call("class_info") as Dictionary).get("abilities", []):
			var ab: Dictionary = au.call("ability", str(id))
			if int(ab.get("level", 0)) == 1 and str(ab.get("kind", "")) == "signature":
				why = str(au.call("can_use", str(id), null))
				break
		var words := {"out_of_range": "Too far away: get closer", "no_target": "No enemy selected (Tab)", "resource": "Not enough energy",
			"cooldown": "", "gcd": "", "channeling": ""}
		_attack_error(str(words.get(why, why)))
	return ok


func _attack_error(text: String) -> void:
	if text == "":
		return
	var ui := get_node_or_null(^"/root/UiState")
	if ui and ui.has_signal("error_text"):
		ui.emit_signal("error_text", text)


## Next hit of the light combo (queued if a light move is still running).
func light() -> void:
	if _campaign():   # build-1-40 B5: the auto-attack repeats the class's level-1 technique (one authority event)
		var au := _authority()
		if au:
			au.call("auto_attack")
		return
	var list: Array = (record.get("moves", {}) as Dictionary).get("light", [])
	if list.is_empty():
		return
	if move_id != "":
		if str(move.get("kind", "")) == "light" and move_t > float(move.get("duration", 0.5)) * 0.35:
			_queued_light = true
		return
	if _clock > _combo_until:
		_combo = 0
	start_move(str(list[_combo % list.size()]))
	_combo = (_combo + 1) % list.size()


func heavy() -> void:
	if _campaign() or (move_id != "" and str(move.get("kind", "")) != "light"):
		return
	_cancel_move()
	start_move(str((record.get("moves", {}) as Dictionary).get("heavy", "")))
	_combo = 0


func special() -> void:
	if _campaign():
		return
	var id := str((record.get("moves", {}) as Dictionary).get("special", ""))
	if id == "" or move_id != "" or float(_cooldowns.get(id, -1.0)) > _clock:
		if float(_cooldowns.get(id, -1.0)) > _clock:
			_flash("Special ready in %.1f s" % (float(_cooldowns[id]) - _clock))
		return
	start_move(id)


func special_ready_in() -> float:
	var id := str((record.get("moves", {}) as Dictionary).get("special", ""))
	return maxf(float(_cooldowns.get(id, -1.0)) - _clock, 0.0)


func do_roll() -> void:
	if not player.is_on_floor():
		air_dash()
		return
	var id := str((record.get("moves", {}) as Dictionary).get("roll", "roll"))
	if not moves.has(id) or move_id != "" or not player.is_on_floor() or float(_cooldowns.get(id, -1.0)) > _clock:
		return
	var m: Dictionary = moves[id]
	_set_guard(false)
	start_move(id)
	var dir := Vector3(player.velocity.x, 0, player.velocity.z)
	if dir.length() < 0.5:
		dir = -player.global_transform.basis.z
	dir = dir.normalized()
	player.rotation.y = atan2(-dir.x, -dir.z)
	player.set("forced_velocity", dir * float(m.get("speed", 7.0)))
	player.set("forced_left", float(m.get("duration", 0.9)) * 0.8)
	var inv: Array = m.get("invulnerable", [0.0, 0.5])
	_invuln_until = _clock + float(inv[1])


func start_move(id: String) -> void:
	if not moves.has(id) or avatar == null:
		return
	var m: Dictionary = moves[id]
	move_id = id
	move = m
	move_t = 0.0
	last_move = id
	_queued_light = false
	_pending_hits = (m.get("hits", []) as Array).duplicate()
	_slam_done = not m.has("slam")
	avatar.call("play_action", str(m.get("clip", "Idle")), float(m.get("clip_speed", 1.0)), float(m.get("duration", 0.6)))
	if m.has("cooldown"):
		_cooldowns[id] = _clock + float(m["cooldown"])
	if m.has("aura"):
		avatar.call("play_aura", float(m["aura"]))
		_tint_aura()
	player.set("move_scale", float(m["move_scale"]) if m.has("move_scale") else (0.0 if str(m.get("kind", "")) in ["heavy", "special"] else (1.0 if id.begins_with("roll") else 0.25)))
	_done_keys.clear()
	_await_land = {}
	_glide_left = 0.0
	player.set("gravity_scale", 1.0)
	if m.get("trail", false):
		_start_trail()
	if m.has("kind"):
		_last_combat = _clock
	_fx_done = not m.has("fx")
	_shake_done = not m.has("shake_at")
	_froze = false
	_drawn = false
	_stowed_back = not m.has("stow_at")
	if not m.has("draw_at"):
		_draw(m)


func _run_move(delta: float) -> void:
	if move_id == "":
		return
	move_t += delta
	if can_cancel() and _wants_out():
		_end_move()
		return
	if not _drawn and move_t >= float(move.get("draw_at", 0.0)):
		_draw(move)
	if not _stowed_back and move_t >= float(move["stow_at"]):
		_stowed_back = true
		avatar.call("set_grip_set", "")
		avatar.call("set_stowed", true)
	if not _fx_done and move_t >= float((move["fx"] as Dictionary).get("at", 0.0)):
		_fx_done = true
		_spawn_move_fx(move["fx"])
	_run_motion()
	if move_id == "":
		return
	if not _shake_done and move_t >= float((move["shake_at"] as Dictionary).get("time", 0.0)):
		_shake_done = true
		player.call("shake", float((move["shake_at"] as Dictionary).get("strength", 0.4)))
	while not _pending_hits.is_empty() and move_t >= float(_pending_hits[0]):
		_pending_hits.pop_front()
		_strike(move, float(move.get("reach", 2.5)), float(move.get("cone", 120.0)), float(move.get("damage", 10.0)), float(move.get("knockback", 3.0)), float(move.get("stagger", 0.3)), str(move.get("kind", "light")))
	if not _slam_done:
		var s: Dictionary = move["slam"]
		if move_t >= float(s.get("time", 1.0)):
			_slam_done = true
			_strike(move, float(s.get("radius", 8.0)), 360.0, float(s.get("damage", 50.0)), float(s.get("knockback", 10.0)), float(s.get("stagger", 1.0)), "heavy")
			var front := player.global_position - player.global_transform.basis.z * float(record.get("capsule", {}).get("radius", 0.5)) * 2.0
			_fx.call("slam", get_tree(), front, float(s.get("strength", 1.0)), float(s.get("radius", 8.0)))
			player.call("shake", float(s.get("shake", 0.6)))
	if not _await_land.is_empty() and move_t < float(move.get("duration", 0.6)) + 1.5:
		return   # still falling: the move ends on the landing
	if move_t >= float(move.get("duration", 0.6)):
		var was_light := str(move.get("kind", "")) == "light"
		var window := float(move.get("chain_window", 0.0))
		var queued := _queued_light
		_end_move()
		if was_light:
			_combo_until = _clock + window
			if queued and window > 0.0:
				light()
			elif window <= 0.0:
				_combo = 0


## Oct 15: weapons into the hands (and this move's grips).
func _draw(m: Dictionary) -> void:
	_drawn = true
	if avatar == null:
		return
	avatar.call("set_stowed", false)
	avatar.call("set_grip_set", str(m.get("grip_set", "")))


## Oct 15: the move's effect, placed where the body stands now and facing the way it faces.
func _spawn_move_fx(f: Dictionary) -> void:
	var host := player.get_parent()
	var model: Node3D = avatar.get("model") if avatar else null
	if host == null or model == null:
		return
	var node := Node3D.new()
	node.name = "move_fx"
	node.set_script(load(MOVE_FX))
	host.add_child(node)
	node.global_transform = Transform3D(model.global_transform.basis.orthonormalized(), model.global_position)
	if not bool(node.call("setup", f)):
		node.queue_free()
		return
	_move_fx = node


## Oct 15: per-character hit freeze: the listed nodes stop processing for `seconds` (real time), then carry on.
func freeze_nodes(nodes: Array, seconds: float) -> void:
	var held: Array = []
	for n: Variant in nodes:
		if is_instance_valid(n) and n is Node and not (n as Node).has_meta(&"frozen_mode"):
			(n as Node).set_meta(&"frozen_mode", (n as Node).process_mode)
			(n as Node).process_mode = Node.PROCESS_MODE_DISABLED
			held.append(n)
	if held.is_empty():
		return
	get_tree().create_timer(seconds, true, false, true).timeout.connect(func() -> void:
		for n: Variant in held:
			if is_instance_valid(n) and (n as Node).has_meta(&"frozen_mode"):
				(n as Node).process_mode = (n as Node).get_meta(&"frozen_mode")
				(n as Node).remove_meta(&"frozen_mode"))


func _end_move() -> void:
	if avatar and move.has("grip_set"):
		avatar.call("set_grip_set", "")
	if avatar and move.has("stow_at") and not _stowed_back:
		avatar.call("set_stowed", true)
	_stowed_back = true
	if _spinning and avatar and avatar.get("model"):
		(avatar.get("model") as Node3D).rotation.y = wrapf(_model_yaw, -PI, PI)
	_spinning = false
	if move.has("glide") and not player.is_on_floor():
		_glide_left = float((move["glide"] as Dictionary).get("seconds", 1.5))
		_glide_gravity = float((move["glide"] as Dictionary).get("gravity", 0.3))
		# Oct 15 overnight: a glide with its own pose ("hold_clip", e.g. Phoenix Rise's wings) holds that pose's
		# last frame until the glide ends or he lands
		var hc := str((move["glide"] as Dictionary).get("hold_clip", ""))
		if hc != "" and avatar and bool(avatar.call("has_clip", hc)):
			var hl := float(avatar.call("clip_length", hc))
			avatar.call("play_action", hc, 1.0, _glide_left, 0.12, maxf(hl - 0.02, 0.0))
			_glide_hold = true
	else:
		player.set("gravity_scale", 1.0)
	_await_land = {}
	move_id = ""
	move = {}
	_pending_hits.clear()
	player.set("move_scale", 0.6 if guarding else 1.0)
	_stop_trail()
	if avatar and not guarding and not _glide_hold:   # Oct 15: a held glide pose stays (the glide lets it go)
		avatar.call("stop_action")


func _cancel_move() -> void:
	if move_id != "":
		_end_move()
	_queued_light = false
	if guarding:
		guarding = false
		player.set("move_scale", 1.0)
	if avatar:
		avatar.call("stop_action")


func _set_guard(on: bool) -> void:
	if on == guarding:
		return
	if on and move_id != "":
		return
	guarding = on
	if on:
		avatar.call("set_stowed", false)
	var g: Dictionary = moves.get(str((record.get("moves", {}) as Dictionary).get("guard", "guard")), {})
	if on:
		avatar.call("play_action", str(g.get("clip", "Sword_Block")), 1.0, 0.0, 0.1, float(g.get("hold_time", 0.45)))
		player.set("move_scale", 0.35)
	else:
		avatar.call("stop_action")
		player.set("move_scale", 1.0)

func cancel_for_tree_activity() -> void:
	_cancel_move()
	_set_guard(false)
	_f_down = false


## Hit every live target within reach (plus its own radius) and inside the cone in front.
func _strike(m: Dictionary, reach: float, cone: float, damage: float, knockback: float, stagger: float, kind: String) -> int:
	if _campaign():   # build-1-40 B5: presenter only; the combat authority deals every adventure hit
		return 0
	var origin := player.global_position
	var fwd := -player.global_transform.basis.z
	fwd.y = 0.0
	fwd = fwd.normalized()
	var height := float((record.get("capsule", {}) as Dictionary).get("height", 1.8))
	var n := 0
	var heavy_hit := false
	var hit_nodes: Array = []
	for t: Node in get_tree().get_nodes_in_group(&"combat_target"):
		var t3 := t as Node3D
		if t3 == null or t == player or not t.has_method("take_hit"):
			continue
		if t.has_method("is_alive") and not bool(t.call("is_alive")):
			continue
		var to := t3.global_position - origin
		var dy := to.y
		to.y = 0.0
		var r := float(t.get("hit_radius")) if t.get("hit_radius") != null else 0.5
		if to.length() > reach + r or dy < -height or dy > height * 1.2:
			continue
		if cone < 359.0 and to.length() > 0.05 and rad_to_deg(fwd.angle_to(to.normalized())) > cone * 0.5:
			continue
		var dir := to.normalized() if to.length() > 0.05 else fwd
		var point := t3.global_position - dir * r + Vector3.UP * minf(height * 0.55, 1.2 + dy)
		var ads := get_node_or_null(^"/root/AdventureSkills")   # skills (Oct 12): strength / attack effects (setting)
		var dealt := damage * (float(ads.call("melee_damage_mult")) if ads else 1.0)
		var hit := {"amount": dealt, "kind": kind, "element": str(record.get("element", "")), "source": player,
			"point": point, "dir": dir, "knockback": knockback, "stagger": stagger}
		t.call("take_hit", hit)
		n += 1
		hits_landed += 1
		hit_landed.emit(t, hit)
		_fx.call("spark", get_tree(), point, str(record.get("element", "")), kind)
		_fx.call("number", get_tree(), point + Vector3.UP * 0.4, dealt, kind)
		heavy_hit = heavy_hit or kind != "light"
		hit_nodes.append(t)
	if n > 0:
		_last_combat = _clock
		if m.has("freeze") and not _froze:
			_froze = true
			freeze_nodes(hit_nodes + [self, avatar, _move_fx], float(m["freeze"]))
		elif heavy_hit and not m.has("freeze"):
			_fx.call("hit_stop", get_tree(), float(data.get("hit_stop", 0.05)))
		if m.has("shake"):
			player.call("shake", float(m["shake"]))
	return n


## The combat contract: enemies hurt the player only through this.
func take_hit(hit: Dictionary) -> void:
	if is_flying() or knocked or hp <= 0.0 or _clock < _invuln_until:
		return
	var amount := float(hit.get("amount", 0.0))
	if guarding:
		amount *= float((record.get("stats", {}) as Dictionary).get("guard_taken", 0.3))
	var au: Node = _authority() if _campaign() else null
	if au:   # build-1-40 B5: guards, shields, wards and reactive windows of the class techniques
		amount = float(au.call("incoming", hit, amount))
	else:
		var ads := get_node_or_null(^"/root/AdventureSkills")   # skills (Oct 12): defence lowers damage taken (setting)
		if ads:
			amount *= float(ads.call("damage_taken_mult"))
	hp = maxf(hp - amount, 0.0)
	_last_combat = _clock
	took_hit.emit(amount)
	var ph: Dictionary = data.get("player_hit", {})
	_fx.call("number", get_tree(), player.global_position + Vector3.UP * float((record.get("capsule", {}) as Dictionary).get("height", 1.8)), amount, "taken")
	health_changed.emit(hp, max_hp)
	_hud_health()
	if hp <= 0.0:
		_knock_out()
		return
	var dir: Vector3 = hit.get("dir", Vector3.ZERO)
	var kb := float(hit.get("knockback", 0.0)) * (0.2 if guarding else 1.0)
	if au and bool(au.call("knock_immune")):
		kb = 0.0
	if kb > 0.1 and dir.length() > 0.01:
		player.set("forced_velocity", Vector3(dir.x, 0, dir.z).normalized() * kb)
		player.set("forced_left", 0.15)
	if guarding:
		return
	var stagger := float(hit.get("stagger", 0.0))
	if stagger > 0.05 and move_id == "" or stagger >= float(ph.get("knockdown_stagger", 0.9)):
		_cancel_move()
		var down := stagger >= float(ph.get("knockdown_stagger", 0.9))
		avatar.call("play_action", str(ph.get("heavy" if down else "light", "Hit_Chest")), 1.0, maxf(stagger, 0.35))
		_stagger_left = stagger


func _knock_out() -> void:
	knocked = true
	_cancel_move()
	knocked_out.emit()
	player.set("controls_enabled", false)
	var ph: Dictionary = data.get("player_hit", {})
	var ko: Dictionary = data.get("knockout", {})
	avatar.call("play_action", str(ph.get("knockdown_clip", "Death01")), 1.0, 9.0)
	_flash("Knocked out")
	var hud := _hud()
	var fade := float(ko.get("fade", 1.2))
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void:
		if hud and hud.has_method("set_fade"):
			hud.call("set_fade", a, "Knocked out"), 0.0, 1.0, fade)
	tw.tween_interval(float(ko.get("hold", 1.0)))
	tw.tween_callback(_wake)
	tw.tween_method(func(a: float) -> void:
		if hud and hud.has_method("set_fade"):
			hud.call("set_fade", a, ""), 1.0, 0.0, fade * 0.8)


## Wake at the clearing (hub) or where this place was entered, with full HP.
## menus_v1 (Oct 11): at the nearest unlocked saved location of this region instead (the Waypoints autoload; the
## hub's Clearing is unlocked from the start), held there until its ground exists. The old spots are the fallback.
func _wake() -> void:
	if _campaign() and _wake_at_grave():
		return
	var scene := get_tree().current_scene
	var ctl := player.get_node_or_null(^"avatar_controller")
	var p := _spawn if _spawn_set else player.global_position
	if scene and scene.get_node_or_null(^"Garage") and ctl:
		p = ctl.call("ground_at", WAKE_HUB)
	var wps := get_node_or_null(^"/root/Waypoints")
	var spot: Dictionary = wps.call("respawn_spot", player.global_position) if wps else {}
	if not spot.is_empty():
		TravelArrival.place(player, spot["transform"], scene if scene else player.get_parent())
	else:
		player.global_position = p
	player.velocity = Vector3.ZERO
	hp = max_hp
	knocked = false
	_invuln_until = _clock + 2.0
	player.set("controls_enabled", true)
	health_changed.emit(hp, max_hp)
	_hud_health()
	var ph: Dictionary = data.get("player_hit", {})
	avatar.call("play_action", str(ph.get("wake_clip", "LayToIdle")), 1.2)
	woke_up.emit()


## build-1-40 B7 (2026-10-20, PROVISIONAL), adventure path only: canon PVE_DEATH. The grave service
## (scripts/campaign/grave_service.gd) picks the nearest eligible grave by walking distance (or the instance memorial);
## the player wakes there outside combat at 25% health with every cooldown deadline kept, the active advantages
## cleared (guard, combo, move here; buffs, shields, summons and the aura in the authority), gear and the whole bag
## kept, the failed encounter reset and the recovery stored in Campaign with a critical checkpoint.
## False (the legacy wake runs) when no grave is known.
func _wake_at_grave() -> bool:
	var gs_script := load("res://scripts/campaign/grave_service.gd") as GDScript
	var gs: Node = gs_script.call("service", self) as Node if gs_script else null
	if gs == null:
		return false
	var plan: Dictionary = gs.call("plan_defeat", player.global_position)
	if plan.is_empty():
		return false
	var scene := get_tree().current_scene
	_cancel_move()
	guard_held = false
	_set_guard(false)
	_combo = 0
	_combo_until = 0.0
	_queued_light = false
	_glide_left = 0.0
	_glide_hold = false
	player.set("gravity_scale", 1.0)
	TravelArrival.place(player, plan["transform"] as Transform3D, scene if scene else player.get_parent())
	player.velocity = Vector3.ZERO
	apply_campaign_stats()
	hp = maxf(max_hp * float(plan.get("health_fraction", 0.25)), 1.0)
	knocked = false
	_invuln_until = _clock + 2.0
	_last_combat = _clock   # canon: respawn outside combat; the 8 s safe rest counts from here
	player.set("controls_enabled", true)
	health_changed.emit(hp, max_hp)
	_hud_health()
	var ph: Dictionary = data.get("player_hit", {})
	avatar.call("play_action", str(ph.get("wake_clip", "LayToIdle")), 1.2)
	gs.call("commit_defeat", plan, hp, max_hp)
	woke_up.emit()
	return true


func _regen(delta: float) -> void:
	if knocked or hp >= max_hp:
		return
	var st: Dictionary = record.get("stats", {})
	var wait := float(st.get("regen_delay", 4.0))
	var per_s := float(st.get("regen_per_s", 10.0))
	if _campaign():   # build-1-40 B5 (PROVISIONAL, ch43 ordinary safe rest): after 8 s, 10% of maximum per second
		wait = 8.0
		per_s = max_hp * 0.1
	if _clock - _last_combat >= wait:
		hp = minf(hp + per_s * delta, max_hp)
		health_changed.emit(hp, max_hp)
		_hud_health()


func seconds_since_combat() -> float:
	return _clock - _last_combat


## charscreen (Oct 12): the active character's saved aura colour (Character screen, Look tab) on the R special's aura.
## No colour saved = the body's own aura, untouched.
func _tint_aura() -> void:
	var roster := get_node_or_null(^"/root/CharacterRoster")
	if roster == null or avatar == null:
		return
	var c: Color = roster.call("aura_colour")
	var aura: Variant = avatar.get("_aura")
	if c.a > 0.0 and aura is Node3D and is_instance_valid(aura):
		load("res://scripts/character/aura_tint.gd").call("apply", aura, c)


# --- the weapon trail: the armoury's weapon_trail.tscn on each weapon when it exists, otherwise a ribbon -------

func _start_trail() -> void:
	_stop_trail()
	if avatar == null:
		return
	_trail = _fx.call("trail", get_tree(), avatar) as Node3D


func _update_trail() -> void:
	if _trail and is_instance_valid(_trail) and _trail.has_method("tick"):
		_trail.call("tick")


func _stop_trail() -> void:
	if _trail and is_instance_valid(_trail):
		if _trail.has_method("finish"):
			_trail.call("finish")
		else:
			_trail.queue_free()
	_trail = null


func _hud() -> Node:
	var scene := get_tree().current_scene
	if scene == null:
		return null
	var hud := scene.get_node_or_null(^"Hud")
	return hud if hud else scene.find_child("Hud", true, false)


func _hud_health() -> void:
	var hud := _hud()
	if hud and hud.has_method("set_health"):
		hud.call("set_health", hp, max_hp, str(record.get("name", "")))


func _flash(text: String) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.0)


# --- Oct 15 (build lead): movement, fire and extra clips inside a move ------------------------------------------------

## An ability from the bar or the skill book: a move id in data/combat/moves.json. A running light combo gives way.
func start_ability_move(id: String) -> bool:
	if _campaign() and not moves.has(id):   # build-1-40 B5: a class technique (CLxx_Ayy) runs in the authority
		var au := _authority()
		return au != null and not knocked and bool((au.call("use", id, null) as Dictionary).get("ok", false))
	if not moves.has(id) or avatar == null or knocked or is_flying():
		return false
	var m: Dictionary = moves[id]
	if move_id != "":
		if str(move.get("kind", "")) != "light" and not can_cancel():
			return false
		_cancel_move()
	if not bool(m.get("air_ok", true)) and not player.is_on_floor():
		return false
	_set_guard(false)
	start_move(id)
	return true


func _once(key: String) -> bool:
	if _done_keys.has(key):
		return false
	_done_keys[key] = true
	return true


func _facing() -> Vector3:
	var f := -player.global_transform.basis.z
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


func _input_dir() -> Vector3:
	var fwd := Input.get_action_strength("move_forward") - Input.get_action_strength("move_back") if InputMap.has_action("move_forward") else 0.0
	var side := Input.get_action_strength("move_right") - Input.get_action_strength("move_left") if InputMap.has_action("move_right") else 0.0
	if absf(fwd) + absf(side) < 0.1:
		return _facing()
	return (player.global_transform.basis * Vector3(side, 0, -fwd)).normalized()


func _root_node() -> Node:
	var t := get_tree()
	return t.current_scene if t.current_scene else t.root


func _reduce_motion() -> bool:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return reg != null and bool(reg.call("get_value", "reduce_motion"))


func _run_motion() -> void:
	var m := move
	# extra clips
	var clips: Array = m.get("clips", [])
	for i in clips.size():
		var c: Array = clips[i]
		if move_t >= float(c[0]) and _once("clip%d" % i):
			avatar.call("play_action", str(c[1]), float(c[2]) if c.size() > 2 else 1.0, maxf(float(m.get("duration", 1.0)) - move_t, 0.2))
	# dashes
	var dashes: Array = m.get("dash", [])
	for i in dashes.size():
		var d: Dictionary = dashes[i]
		if move_t >= float(d.get("at", 0.0)) and _once("dash%d" % i):
			var dir := _input_dir() if bool(d.get("input", false)) else _facing()
			player.rotation.y = atan2(-dir.x, -dir.z)
			_dash_from = player.global_position
			player.set("forced_velocity", dir * float(d.get("speed", 12.0)))
			player.set("forced_left", float(d.get("time", 0.2)))
			if d.has("up"):
				player.velocity.y = float(d["up"])
			if bool(d.get("iframes", false)):
				_invuln_until = _clock + float(d.get("time", 0.2)) + 0.08
	# leap, hover, dive
	if m.has("leap"):
		var l: Dictionary = m["leap"]
		if move_t >= float(l.get("at", 0.0)) and _once("leap"):
			if player.is_on_floor() or bool(l.get("air", false)):
				player.velocity.y = float(l.get("up", 9.0))
			if float(l.get("forward", 0.0)) != 0.0:
				player.set("forced_velocity", _facing() * float(l["forward"]))
				player.set("forced_left", float(l.get("time", 0.4)))
	if m.has("hover"):
		var h: Dictionary = m["hover"]
		var on := move_t >= float(h.get("from", 0.0)) and move_t < float(h.get("to", 0.0))
		if on:
			player.set("gravity_scale", float(h.get("gravity", 0.2)))
			if player.velocity.y < -1.0 and float(h.get("gravity", 0.2)) < 0.3:
				player.velocity.y = lerpf(player.velocity.y, -1.0, 0.2)
		elif move_t >= float(h.get("to", 0.0)) and _once("hover_off"):
			player.set("gravity_scale", 1.0)
	if m.has("dive"):
		var dv: Dictionary = m["dive"]
		if move_t >= float(dv.get("at", 0.0)) and _once("dive"):
			player.set("gravity_scale", 1.0)
			player.velocity.y = -float(dv.get("down", 30.0))
			if float(dv.get("forward", 0.0)) != 0.0:
				player.set("forced_velocity", _facing() * float(dv["forward"]))
				player.set("forced_left", 0.6)
			_await_land = m.get("land", {"radius": 4.0})
	if not _await_land.is_empty() and player.velocity.y < 0.0:
		_ground_guard()
	if not _await_land.is_empty() and move_t > float((m.get("dive", {}) as Dictionary).get("at", 0.0)) + 0.04 and player.is_on_floor():
		_land(_await_land)
		_await_land = {}
		move_t = maxf(move_t, float(m.get("duration", 1.0)) - float(_land_rest(m)))
	# spin
	if m.has("spin") and avatar and avatar.get("model"):
		var sp: Dictionary = m["spin"]
		var mdl := avatar.get("model") as Node3D
		var a := float(sp.get("from", 0.0))
		var b := float(sp.get("to", 1.0))
		if move_t >= a and move_t < b:
			if not _spinning:
				_spinning = true
				_model_yaw = mdl.rotation.y
			var turns := float(sp.get("turns", 3.0)) * (0.35 if _reduce_motion() else 1.0)
			mdl.rotation.y = _model_yaw + TAU * turns * (move_t - a) / maxf(b - a, 0.01)
		elif move_t >= b and _spinning:
			_spinning = false
			mdl.rotation.y = wrapf(_model_yaw, -PI, PI)
	# fire
	var fire: Array = m.get("fire", [])
	for i in fire.size():
		var f: Dictionary = fire[i]
		if move_t >= float(f.get("at", 0.0)) and _once("fire%d" % i):
			_spawn_fire(f)


## Oct 15: a dive is fast enough to step through thin ground in one physics tick. Look ahead along this tick's fall;
## if the ground is there, put the feet on it now (the landing then fires on the floor check).
func _ground_guard() -> void:
	var space := player.get_world_3d().direct_space_state
	var dt := 1.0 / float(Engine.physics_ticks_per_second)
	var from := player.global_position + Vector3.UP * 0.5
	var to := player.global_position + Vector3(player.velocity.x, player.velocity.y, player.velocity.z) * dt * 2.0 + Vector3.DOWN * 0.3
	var q := PhysicsRayQueryParameters3D.create(from, to)
	q.exclude = [player.get_rid()]
	q.collision_mask = player.collision_mask
	var hit := space.intersect_ray(q)
	if not hit.is_empty():
		player.global_position.y = (hit["position"] as Vector3).y + 0.02
		player.velocity.y = 0.0
		player.set("forced_left", 0.0)
		_land(_await_land)
		_await_land = {}
		move_t = maxf(move_t, float(move.get("duration", 1.0)) - _land_rest(move))


func _land_rest(m: Dictionary) -> float:
	return float((m.get("land", {}) as Dictionary).get("recover", 0.45))


func _land(l: Dictionary) -> void:
	player.set("forced_left", 0.0)
	player.set("gravity_scale", 1.0)
	if l.has("clip"):
		avatar.call("play_action", str(l["clip"]), float(l.get("clip_speed", 1.0)), float(l.get("recover", 0.45)))
	_strike(move, float(l.get("radius", 4.0)), 360.0, float(l.get("damage", 30.0)), float(l.get("knockback", 8.0)), float(l.get("stagger", 1.0)), "heavy")
	player.call("shake", float(l.get("shake", 0.6)))
	if bool(l.get("fire", true)):
		FLAME.burst(_root_node(), player.global_position, float(l.get("radius", 4.0)), 1.6, 1.0)


func _spawn_fire(f: Dictionary) -> void:
	var root := _root_node()
	var pos := player.global_position
	match str(f.get("kind", "burst")):
		"burst":
			FLAME.burst(root, pos + _facing() * float(f.get("ahead", 0.0)), float(f.get("radius", 2.5)), float(f.get("height", 1.4)), float(f.get("life", 0.8)))
		"line":
			FLAME.line(root, _dash_from if bool(f.get("from_dash", true)) else pos - _facing() * float(f.get("length", 4.0)), pos, float(f.get("height", 0.9)), float(f.get("life", 1.4)))
		"ring":
			FLAME.ring(root, player, float(f.get("radius", 2.6)), float(f.get("height", 1.3)), float(f.get("life", 1.6)), not _reduce_motion())
		"chain":
			var from := pos + Vector3.UP * 1.3
			if avatar and avatar.has_method("weapon_base"):
				from = avatar.call("weapon_base", 0)
			FLAME.chain(root, from, pos + Vector3.UP * 1.1 + _facing() * float(f.get("reach", 9.0)), float(f.get("life", 0.5)))
		"puff":
			FLAME.puff(root, pos)


## The double jump: a little ring of fire under the feet (fire bodies) and the jump clip again.
## Oct 15 overnight (Tyler: "a lot more movement... god feel"): dodge in the air = a short flame dash forward (the
## way he is steering, else the way he faces), gravity almost off for the dash, once per jump (the record's
## "air_dashes", default 1 on bodies whose element is fire, else 0), refilled on landing.
var _air_dashes_left: int = 0
var air_dashes_used: int = 0   ## tests read it

func air_dash() -> bool:
	var allowed := int(record.get("air_dashes", 1 if str(record.get("element", "")) == "fire" else 0))
	if allowed <= 0 or move_id != "" or _air_dashes_left <= 0:
		return false
	_air_dashes_left -= 1
	air_dashes_used += 1
	var dir := Vector3(player.velocity.x, 0, player.velocity.z)
	if dir.length() < 1.0:
		dir = -player.global_transform.basis.z
	dir.y = 0.0
	dir = dir.normalized()
	player.rotation.y = atan2(-dir.x, -dir.z)
	var spd := float(record.get("air_dash_speed", 16.0))
	var t := float(record.get("air_dash_time", 0.22))
	player.set("forced_velocity", dir * spd)
	player.set("forced_left", t)
	player.velocity.y = maxf(player.velocity.y, 1.5)
	_glide_left = t
	_glide_gravity = 0.12
	var from := player.global_position + Vector3.UP * 0.9
	FLAME.line(_root_node(), from, from + dir * spd * t, 0.7, 0.8)
	if avatar and bool(avatar.call("has_clip", "emberstep")):
		avatar.call("play_action", "emberstep", 1.6, t + 0.08)
	return true


func _on_air_jump(pos: Vector3) -> void:
	if str(record.get("element", "")) == "fire":
		FLAME.puff(_root_node(), pos)


## Oct 15 (research/2026-10-15-natural-character-motion.md: keep the weight early, let the player cut the tail):
## a move with "cancel_from" (s) can be ended from then on by moving, jumping, rolling or another ability, so the
## recovery never holds a fast character in place. Never while airborne-and-waiting for a landing.
func can_cancel() -> bool:
	return move_id != "" and move.has("cancel_from") and move_t >= float(move["cancel_from"]) and _await_land.is_empty()


func _wants_out() -> bool:
	for a: String in ["move_forward", "move_back", "move_left", "move_right", "jump", "roll"]:
		if InputMap.has_action(a) and Input.is_action_pressed(a):
			return true
	return false
