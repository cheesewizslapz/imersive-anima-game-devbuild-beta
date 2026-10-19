class_name ProximityTrigger
extends Node3D
## Makes something react when the player walks up: a short, warm line in an anime speech bubble
## (Claude, Oct 11, 2026). Different every time: no immediate repeats, a cooldown, rare lines, day and night
## lines, a "first visit of the day" line, and reactions to other life (a bot passing a pet says something).
##
## Where to put it:
##  - Under a ReactZone (the walk-in bubble the import rules make from react="<kind>"; group "reactors",
##    physics layer 4, listening on layer 2 = player). Kind and radius come from the zone.
##    LifeDirector does this for every ReactZone automatically.
##  - Under anything else (a pet, a bot, a door marker): set `kind` and `radius` yourself.
## The lines live in life/sayings.json under the same kind.
##
## The player is noticed two ways, whichever comes first: the zone's physics signal (needs the player on
## physics layer 2) and a cheap distance check every `poll_interval` seconds (works with any player in
## group "player"). So it works even if the player body is still on layer 1 only.

signal spoke(kind: String, text: String, pool: String)
signal player_entered(trigger: ProximityTrigger)
signal player_exited(trigger: ProximityTrigger)

## Which pool in sayings.json to use. Empty = the parent ReactZone's "react" meta, or the parent's life kind.
@export var kind: String = ""
## Walk-in distance in metres. 0 = the ReactZone's sphere radius (or 2.5).
@export var radius: float = 0.0
## Seconds after a line before this trigger may speak again.
@export var cooldown: float = 9.0
## Chance to speak when the player walks in (1 = always, once the cooldown has passed).
@export_range(0.0, 1.0) var say_chance: float = 1.0
## While the player lingers inside, speak again every this many seconds (0 = only on walking in).
@export var linger_repeat: float = 0.0
## Use the kind's "first_visit" lines the first time the player comes by each day.
@export var first_visit_lines: bool = true
## Move a ReactZone that sits far from its own mesh (some stations are built in hub coordinates, so their
## zone lands at the hub origin) to the base centre of that mesh.
@export var fix_zone_position: bool = true

@export_group("Bubble")
## Height of the bubble above this node. -1 = just above the parent's meshes (capped by max_bubble_height).
@export var bubble_height: float = -1.0
@export var max_bubble_height: float = 2.6
## How far the bubble leans toward the player (metres), so it isn't buried inside big stations.
@export var bubble_lean: float = 1.2
@export var bubble_seconds: float = 3.4
@export var bubble_scale: float = 1.0

## Lines that aren't the player's doing (meeting others, bot events) are only said within this distance of
## the player, so the room stays calm and the bubble budget goes to what you can see. 0 = anywhere.
@export var hearing_range: float = 14.0

@export_group("Meeting others")
## Groups of other life to react to, e.g. ["life_actor"] (every pet, bot and creature joins it).
@export var listen_groups: PackedStringArray = PackedStringArray()
@export var meet_radius: float = 2.2
## Seconds before reacting to the same other again.
@export var meet_cooldown: float = 25.0
## Let the other one answer back (if it has a trigger and a "meets" line for this kind).
@export var answer_back: bool = true

@export_group("Door")
## Door mode (on by itself when kind is "door"): only speaks, and sends the "home" event, when the player
## walks in from the outside side.
@export var door_mode: bool = false
## World direction pointing outside. The hub's door faces the clearing: +Z in Godot (-Y in Blender).
@export var outside_direction: Vector3 = Vector3(0.0, 0.0, 1.0)

@export_group("Sound")
## Optional sound played with every line (a chirp, a beep). Listen to `spoke` or the "spoke" LifeEvent for more.
@export var sound: AudioStream
@export var sound_volume_db: float = -6.0
@export var sound_pitch_jitter: float = 0.08

@export_group("Detection")
@export var poll_interval: float = 0.15
## Extra metres the player must step back before counting as gone (stops flicker at the edge).
@export var exit_margin: float = 0.4
@export var enabled: bool = true

var zone: Area3D
var inside: bool = false
var last_text: String = ""
var last_pool: String = ""
var said_count: int = 0
var bubble: SpeechBubble
## This trigger's own clock (seconds). Cooldowns use it, so tests can step time by hand.
var clock: float = 0.0

var _book: SayingsBook
var _last_spoke: float = -1.0e9
var _last_event: float = -1.0e9
var _last_linger: float = 0.0
var _poll_timer: float = 0.0
var _area_inside: bool = false
var _met: Dictionary = {}               # other instance id -> clock time we last reacted
var _pending: Array[Dictionary] = []    # delayed answers: {"at", "meets"}
var _audio: AudioStreamPlayer3D
var _holds_bubble: bool = false


func _ready() -> void:
	_book = SayingsBook.shared()
	_poll_timer = randf() * maxf(poll_interval, 0.01)   # spread the checks over frames
	var p := get_parent()
	if p is Area3D:
		zone = p as Area3D
		if kind == "":
			kind = str(zone.get_meta(&"react", ""))
		if radius <= 0.0:
			radius = _zone_radius(zone)
		if fix_zone_position:
			_fix_zone()
		zone.body_entered.connect(_on_body_entered)
		zone.body_exited.connect(_on_body_exited)
	if kind == "" and p != null:
		kind = LifeUtil.kind_of(p)
	if radius <= 0.0:
		radius = 2.5
	if kind == "door":
		door_mode = true
	if door_mode:
		add_to_group(&"life_door")
	add_to_group(&"life_triggers")


func _process(delta: float) -> void:
	step(delta)


## Advances this trigger by `delta` seconds (called every frame; tests call it by hand).
func step(delta: float) -> void:
	clock += delta
	if not enabled:
		return
	_poll_timer -= delta
	if _poll_timer <= 0.0:
		_poll_timer = maxf(poll_interval, 0.0)
		_poll()
	if not _pending.is_empty():
		_run_pending()
	if bubble and bubble.showing:
		_place_bubble()


## Where the walk-in distance is measured from (the zone or this node).
func centre() -> Vector3:
	return global_position


# --- noticing the player -------------------------------------------------------------------------------

func _poll() -> void:
	var player := LifeUtil.player(get_tree())
	var near := false
	if player:
		var d := player.global_position.distance_to(centre())
		near = d < (radius + exit_margin if inside else radius)
	_set_inside(near or _area_inside, player)
	if inside and linger_repeat > 0.0 and clock - _last_linger >= linger_repeat:
		_last_linger = clock
		try_say()
	if not listen_groups.is_empty():
		_check_others()


func _on_body_entered(body: Node3D) -> void:
	if body.is_in_group(&"player"):
		_area_inside = true
		_set_inside(true, body)


func _on_body_exited(body: Node3D) -> void:
	if body.is_in_group(&"player"):
		_area_inside = false


func _set_inside(now: bool, player: Node3D) -> void:
	if now == inside:
		return
	inside = now
	if now:
		_last_linger = clock
		player_entered.emit(self)
		if door_mode:
			_door_entered(player)
		else:
			try_say()
	else:
		player_exited.emit(self)


func _door_entered(player: Node3D) -> void:
	if player == null:
		return
	var out := outside_direction.normalized() if outside_direction.length() > 0.001 else Vector3.BACK
	var from_outside := (player.global_position - centre()).dot(out) > 0.0
	if not from_outside:
		return
	LifeEvents.send(&"home", self, {"door": self})
	try_say()


# --- speaking --------------------------------------------------------------------------------------------

## Says a line if the cooldown, chance and bubble budget allow. Returns true when it spoke.
func try_say(context: Dictionary = {}) -> bool:
	if not enabled or kind == "":
		return false
	if clock - _last_spoke < cooldown:
		return false
	if say_chance < 1.0 and _book.rng.randf() > say_chance:
		return false
	var ctx := context.duplicate()
	if not ctx.has("night"):
		ctx["night"] = LifeUtil.night_amount(get_tree()) if is_inside_tree() else 0.0
	if first_visit_lines and not ctx.has("first_visit") and is_inside_tree():
		ctx["first_visit"] = _book.first_visit_today("%s|%s" % [kind, get_path()])
	return _speak(_book.pick(kind, ctx), false)


## Says a named event line ("bump", "greet", "low_battery"...). Has its own short 3 s cooldown,
## so events can happen between everyday lines. Returns true when it spoke.
func say_event(event: String, min_gap: float = 3.0) -> bool:
	if not enabled or clock - _last_event < min_gap:
		return false
	return _speak(_book.pick(kind, {"event": event}), true, true)


## Reacts to another kind passing by (uses this kind's "meets" lines for it).
func say_meet(other_kind: String) -> bool:
	if not enabled:
		return false
	return _speak(_book.pick(kind, {"meets": other_kind}), true, true)


## Shows any text in this trigger's bubble (for scripted moments).
func say_text(line: String, rare: bool = false) -> void:
	_speak({"text": line, "pool": "custom", "rare": rare}, true)


func _speak(picked: Dictionary, is_event: bool, ambient: bool = false) -> bool:
	var line := str(picked.get("text", ""))
	if line == "":
		return false
	if ambient and not _player_can_hear():
		return false
	var already := bubble != null and bubble.showing
	if not already and not _book.claim_bubble():
		return false
	if not already:
		_holds_bubble = true
	if is_event:
		_last_event = clock
	else:
		_last_spoke = clock
	last_text = line
	last_pool = str(picked.get("pool", ""))
	said_count += 1
	_show_bubble(line, bool(picked.get("rare", false)))
	_play_sound()
	spoke.emit(kind, line, last_pool)
	LifeEvents.send(&"spoke", self, {"kind": kind, "text": line, "pool": last_pool})
	return true


func _show_bubble(line: String, rare: bool) -> void:
	if bubble == null:
		bubble = SpeechBubble.new()
		bubble.name = "Bubble"
		bubble.top_level = true   # placed in world space each frame, so the station's scale never squashes it
		add_child(bubble)
		bubble.finished.connect(_on_bubble_finished)
	bubble.scale = Vector3.ONE * bubble_scale
	_place_bubble()
	bubble.say(line, bubble_seconds, rare)


func _on_bubble_finished() -> void:
	if _holds_bubble:
		_holds_bubble = false
		_book.release_bubble()


func _place_bubble() -> void:
	if not is_inside_tree():
		return
	var anchor := centre() + Vector3.UP * _bubble_height()
	var player := LifeUtil.player(get_tree())
	if player and bubble_lean > 0.0:
		var to := LifeUtil.flat(player.global_position - anchor)
		var d := to.length()
		if d > 0.01:
			anchor += to / d * minf(bubble_lean, d * 0.4)
	bubble.global_position = anchor


func _bubble_height() -> float:
	if bubble_height >= 0.0:
		return bubble_height
	var owner_node: Node = zone.get_parent() if zone else get_parent()
	var top := LifeUtil.visual_top(owner_node, 3) if owner_node else NAN
	if is_nan(top):
		return minf(1.6, max_bubble_height)
	return clampf(top - centre().y + 0.45, 0.6, max_bubble_height)


func _play_sound() -> void:
	if sound == null:
		return
	if _audio == null:
		_audio = AudioStreamPlayer3D.new()
		_audio.name = "Voice"
		add_child(_audio)
	_audio.stream = sound
	_audio.volume_db = sound_volume_db
	_audio.pitch_scale = 1.0 + _book.rng.randf_range(-sound_pitch_jitter, sound_pitch_jitter)
	_audio.play()


func _player_can_hear() -> bool:
	if hearing_range <= 0.0 or not is_inside_tree():
		return true
	var player := LifeUtil.player(get_tree())
	return player == null or player.global_position.distance_to(global_position) <= hearing_range


# --- other life nearby -----------------------------------------------------------------------------------

func _check_others() -> void:
	var me := get_parent() as Node3D
	if me == null:
		return
	for g: String in listen_groups:
		for n: Node in get_tree().get_nodes_in_group(StringName(g)):
			var other := n as Node3D
			if other == null or other == me or not other.is_inside_tree():
				continue
			var other_kind := LifeUtil.kind_of(other)
			if other_kind == "" or me.global_position.distance_to(other.global_position) > meet_radius:
				continue
			var id := other.get_instance_id()
			if clock - float(_met.get(id, -1.0e9)) < meet_cooldown:
				continue
			_met[id] = clock
			if _book.lines(kind, "meets", other_kind).is_empty():
				continue
			if say_meet(other_kind) and answer_back:
				var their := LifeUtil.trigger_of(other)
				if their:
					their.answer(kind, 1.1)


## Answers a passer-by of `other_kind` after `delay` seconds (called by the other's trigger).
func answer(other_kind: String, delay: float) -> void:
	_pending.append({"at": clock + delay, "meets": other_kind})


func _run_pending() -> void:
	var keep: Array[Dictionary] = []
	for p: Dictionary in _pending:
		if clock >= float(p["at"]):
			var other_kind := str(p["meets"])
			if not _book.lines(kind, "meets", other_kind).is_empty():
				say_meet(other_kind)
		else:
			keep.append(p)
	_pending = keep


# --- zone helpers -----------------------------------------------------------------------------------------

static func _zone_radius(a: Area3D) -> float:
	for c: Node in a.get_children():
		if c is CollisionShape3D and (c as CollisionShape3D).shape is SphereShape3D:
			var s := (c as CollisionShape3D).shape as SphereShape3D
			var sc := (c as CollisionShape3D).global_transform.basis.get_scale() if (c as Node3D).is_inside_tree() else Vector3.ONE
			return s.radius * maxf(sc.x, maxf(sc.y, sc.z))
	return 0.0


## Some stations are built in hub coordinates (skill tree, progress rail), so the import rules put their
## zone at the hub origin, far from the station. Move such a zone to the base centre of its mesh.
func _fix_zone() -> void:
	var mi := zone.get_parent() as MeshInstance3D
	if mi == null or mi.mesh == null:
		return
	var box := mi.global_transform * mi.get_aabb()
	var here := zone.global_position
	var grown := box.grow(0.5)
	if grown.has_point(Vector3(here.x, box.get_center().y, here.z)):
		return
	var c := box.get_center()
	zone.global_position = Vector3(c.x, box.position.y, c.z)
