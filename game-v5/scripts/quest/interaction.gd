extends Node
## Interaction driver (first-playable S2, 2026-10-29). Ported from v4.3 scripts/campaign/interaction.gd, cut down:
## no autoloads, no minimap pins. One node in the pilot scene owns the Use press (InputMap action "use", E) whenever a
## campaign interactable is in range (canon 3 m, measured from the player's chest point):
## - every frame it picks the focus (the nearest available Interactable in range) and shows its hint;
## - while there is a focus, or while a conversation/prompt is open, it calls
##   starter_resources.cancel_for_combat_or_ui() so the gathering study never starts work on the same press;
## - on Use it acts on the focus and marks the input handled.
## Combat targeting is separate (S3): a gathering or story press never changes an enemy target (DECISION-LOG:32).
## Interactable (inner class) is a Node3D that joins group "campaign_interactable"; on_use(player) does the work.

const GROUP := &"campaign_interactable"
const RANGE_M := 3.0

var host: Node = null            ## the pilot (player, starter_resources)
var dialogue: Node = null        ## DialogueRunner (busy() while a conversation or prompt is open)
var focus_node: Node3D = null
var hint_label: Label = null
var enabled: bool = true


func _init() -> void:
	name = "Interaction"


func setup(p_host: Node, p_dialogue: Node, layer: CanvasLayer) -> void:
	host = p_host
	dialogue = p_dialogue
	if not InputMap.has_action("use"):
		InputMap.add_action("use")
		var e := InputEventKey.new()
		e.physical_keycode = KEY_E
		InputMap.action_add_event("use", e)
	if layer != null:
		hint_label = Label.new()
		hint_label.name = "InteractHint"
		hint_label.anchor_left = 0.5
		hint_label.anchor_right = 0.5
		hint_label.anchor_top = 1.0
		hint_label.anchor_bottom = 1.0
		hint_label.offset_left = -300
		hint_label.offset_right = 300
		hint_label.offset_top = -150
		hint_label.offset_bottom = -120
		hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint_label.add_theme_font_size_override("font_size", 20)
		hint_label.add_theme_constant_override("outline_size", 5)
		hint_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		layer.add_child(hint_label)


func player() -> Node3D:
	return host.get("player") as Node3D if host != null else null


## The interactable Use would act on now, or null.
func find_focus() -> Node3D:
	var p := player()
	if p == null or not p.is_inside_tree():
		return null
	var at := p.global_position + Vector3(0, 1.0, 0)
	var best: Node3D = null
	var best_d := INF
	for n: Node in get_tree().get_nodes_in_group(GROUP):
		var it := n as Node3D
		if it == null or not it.is_visible_in_tree() or not bool(it.call("is_available")):
			continue
		var d: float = (it.call("interact_position") as Vector3).distance_to(at)
		if d <= float(it.get("range_m")) and d < best_d:
			best_d = d
			best = it
	return best


func busy() -> bool:
	return dialogue != null and bool(dialogue.call("busy"))


func _process(_delta: float) -> void:
	if not enabled:
		return
	focus_node = null if busy() else find_focus()
	if (focus_node != null or busy()) and host != null and host.get("starter_resources") != null:
		host.starter_resources.cancel_for_combat_or_ui()
	if hint_label != null:
		hint_label.text = str(focus_node.call("hint_text")) if focus_node != null else ""


func _unhandled_input(event: InputEvent) -> void:
	if not enabled or busy():
		return
	if event.is_action_pressed("use") and not event.is_echo():
		if press_use():
			get_viewport().set_input_as_handled()


## The Use press (also what tests call). True when an interactable took it.
func press_use() -> bool:
	if busy():
		return false
	var f := find_focus()
	if f == null:
		return false
	if host != null and host.get("starter_resources") != null:
		host.starter_resources.cancel_for_combat_or_ui()
	f.call("act", player())
	return true


class Interactable extends Node3D:
	var id: String = ""
	var kind: String = "interact"      ## talk | interact | choose | rest | collect (hint verb only)
	var display_name: String = ""
	var range_m: float = RANGE_M
	var chest: bool = false            ## measure from 1 m up (people)
	var enabled: bool = true
	var available: Callable = Callable()   ## optional () -> bool
	var on_use: Callable = Callable()      ## (player) -> void

	func _init(p_id: String = "", p_kind: String = "interact", p_name: String = "") -> void:
		id = p_id
		kind = p_kind
		display_name = p_name
		name = "Use_" + p_id

	func _ready() -> void:
		add_to_group(GROUP)

	func is_available() -> bool:
		return enabled and (not available.is_valid() or bool(available.call()))

	func interact_position() -> Vector3:
		return global_position + (Vector3(0, 1.0, 0) if chest else Vector3.ZERO)

	func act(p: Node3D) -> void:
		if on_use.is_valid():
			on_use.call(p)

	func hint_text() -> String:
		var key := "E"
		var ev: Array = InputMap.action_get_events("use") if InputMap.has_action("use") else []
		if not ev.is_empty() and ev[0] is InputEventKey:
			var k := ev[0] as InputEventKey
			key = OS.get_keycode_string(k.physical_keycode if k.physical_keycode != 0 else k.keycode)
		var verb := str({"talk": "Talk to", "rest": "Rest at", "choose": "Choose at", "collect": "Pick up"}.get(kind, "Use"))
		return "%s: %s %s" % [key, verb, display_name if display_name != "" else id]
