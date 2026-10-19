class_name LifeDirector
extends Node
## One node that wires the hub's signs of life by itself (Claude, Oct 11, 2026). Add it once to the hub scene.
##  - Every ReactZone (group "reactors", made by the import rules from react="<kind>" tags) gets a
##    ProximityTrigger, so every tagged station talks with its own lines from sayings.json.
##  - Every station root with moving parts (terminal_holo, card_frame, holotable_map / holotable_globe,
##    progress_orb_01.., fan_blades) gets a StationAnimator.
##  - The terminal (a root with terminal_holo or a "terminal" zone) gets a TerminalHeartbeat.
## It also catches stations added later (streamed or spawned), and never adds anything twice.

@export var auto_triggers: bool = true
@export var auto_station_animators: bool = true
@export var auto_heartbeat: bool = true
## Everyday cooldown (seconds) for the triggers it makes.
@export var trigger_cooldown: float = 9.0
## Walk-in radius per kind, to override the model's tag, e.g. {"terminal": 4.5} so the terminal also greets
## you on the pit steps. Kinds not listed keep the radius from their tag.
@export var radius_overrides: Dictionary = {}
## Give the player physics layer 2 as well, so ReactZones fire through physics (the trigger's distance check
## works without it). Off by default: it changes the player's collision setup.
@export var put_player_on_layer_2: bool = false

const MOVING_PARTS: PackedStringArray = ["terminal_holo", "card_frame", "holotable_map", "holotable_globe", "progress_orb_01", "progress_fill", "fan_blades"]

var triggers_made: int = 0
var animators_made: int = 0
var heartbeats_made: int = 0


func _ready() -> void:
	get_tree().node_added.connect(_on_node_added)
	_scan.call_deferred()


## Looks over the whole scene again (it also runs by itself at the start).
func rescan() -> void:
	_scan()


func _scan() -> void:
	if put_player_on_layer_2:
		var p := LifeUtil.player(get_tree()) as CollisionObject3D
		if p:
			p.set_collision_layer_value(LifeUtil.LAYER_PLAYER, true)
	for n: Node in get_tree().get_nodes_in_group(&"reactors"):
		_wire_zone(n)
	if auto_station_animators or auto_heartbeat:
		for part: String in MOVING_PARTS:
			for n: Node in get_tree().root.find_children(part, "Node3D", true, false):
				_wire_root(n.get_parent())


func _on_node_added(n: Node) -> void:
	if n is Area3D and n.is_in_group(&"reactors"):
		_wire_zone.call_deferred(n)
	elif n is Node3D and MOVING_PARTS.has(String(n.name)):
		_wire_root.call_deferred(n.get_parent())


func _wire_zone(n: Node) -> void:
	if not auto_triggers or not is_instance_valid(n) or not (n is Area3D):
		return
	var zone := n as Area3D
	var kind := str(zone.get_meta(&"react", ""))
	if kind == "" or LifeUtil.trigger_of(zone) != null:
		return
	var t := ProximityTrigger.new()
	t.name = "Talk"
	t.cooldown = trigger_cooldown
	if radius_overrides.has(kind):
		t.radius = float(radius_overrides[kind])
	zone.add_child(t)
	triggers_made += 1
	if kind == "terminal" and auto_heartbeat:
		_wire_root(_station_root(zone))


func _wire_root(root: Node) -> void:
	if root == null or not is_instance_valid(root) or not root.is_inside_tree():
		return
	var has_moving := false
	for part: String in MOVING_PARTS:
		if root.find_child(part, false, false) != null:
			has_moving = true
			break
	var has_anim := false
	var has_beat := false
	for c: Node in root.get_children():
		if c is StationAnimator:
			has_anim = true
		elif c is TerminalHeartbeat:
			has_beat = true
	if auto_station_animators and has_moving and not has_anim:
		var a := StationAnimator.new()
		a.name = "StationAnimator"
		root.add_child(a)
		animators_made += 1
	var is_terminal := root.find_child("terminal_holo", false, false) != null or root.find_child("terminal_console", false, false) != null
	if auto_heartbeat and is_terminal and not has_beat:
		var h := TerminalHeartbeat.new()
		h.name = "TerminalHeartbeat"
		root.add_child(h)
		heartbeats_made += 1


## The station's root for a zone: zone -> station body mesh -> the imported scene.
func _station_root(zone: Node) -> Node:
	var body := zone.get_parent()
	return body.get_parent() if body else null
