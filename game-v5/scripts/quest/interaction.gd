extends Node
## Interaction driver (first-playable S2, 2026-10-29). Ported from v4.3 scripts/campaign/interaction.gd, cut down:
## no autoloads, no minimap pins. One node in the pilot scene owns the Use press (InputMap action "use", E) whenever a
## campaign interactable is in range (canon 3 m, measured from the player's chest point):
## - every frame it picks the focus (the nearest available Interactable in range) and shows its hint;
## - while there is a focus, or while a conversation/prompt is open, it calls
##   starter_resources.cancel_for_combat_or_ui() so the gathering study never starts work on the same press;
## - on Use it acts on the focus and marks the input handled.
## Combat targeting is separate (S3): a gathering or story press never changes an enemy target (DECISION-LOG:32).
## Click controls (Tyler 2026-10-29 "I don't like E as the interact for things"; small council 3/3; canon ch39:9-21
## WoW-style): the cursor is free, hovering a usable thing rings it and names it, and a left or right CLICK uses it
## (a right-mouse camera drag never counts). E still uses the nearest thing as a quiet shortcut. Each Interactable gets
## a pick Area3D on its own physics layer (areas never move the camera's occlusion ray). F1 hides the controls strip.
## Interactable (inner class) is a Node3D that joins group "campaign_interactable"; on_use(player) does the work.

const GROUP := &"campaign_interactable"
const RANGE_M := 3.0
const PICK_LAYER := 1 << 19          ## physics layer 20: click picking only
const CLICK_SLOP_PX := 4.0           ## more mouse travel than this while a button is held is a camera drag (player.gd starts dragging at 4)
const CONTROLS_TEXT := "Click: use  ·  Drag mouse: look (right drag turns you)  ·  W/S: move  ·  A/D: turn  ·  Shift: run  ·  Space: jump / next line  ·  Wheel: zoom  ·  F1: hide"

var host: Node = null            ## the pilot (player, starter_resources)
var dialogue: Node = null        ## DialogueRunner (busy() while a conversation or prompt is open)
var focus_node: Node3D = null
var hint_label: Label = null
var cursor_label: Label = null       ## follows the cursor over a usable thing
var controls_label: Label = null     ## the one-line controls strip (hints switch: F1)
var hover_node: Node3D = null
var hover_ring: MeshInstance3D = null
var flash_text: String = ""          ## "Too far away" and similar, shown in the hint line for a moment
var flash_left: float = 0.0
var press_pos: Dictionary = {}       ## mouse button -> press position
var rmb_drag: float = 0.0            ## mouse travel while any button is held (camera drag)
var enabled: bool = true
var hints_on: bool = true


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
		hint_label.offset_top = -205    # above the two action-bar rows (they start about 145 px up)
		hint_label.offset_bottom = -177
		hint_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		hint_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		hint_label.add_theme_font_size_override("font_size", 20)
		hint_label.add_theme_constant_override("outline_size", 5)
		hint_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		layer.add_child(hint_label)
		controls_label = Label.new()
		controls_label.name = "ControlsStrip"
		controls_label.anchor_left = 0.5
		controls_label.anchor_right = 0.5
		controls_label.anchor_top = 1.0
		controls_label.anchor_bottom = 1.0
		controls_label.offset_left = -560
		controls_label.offset_right = 560
		controls_label.offset_top = -232
		controls_label.offset_bottom = -208
		controls_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		controls_label.add_theme_font_size_override("font_size", 15)
		controls_label.add_theme_constant_override("outline_size", 4)
		controls_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		controls_label.modulate = Color(1, 1, 1, 0.85)
		controls_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		controls_label.text = CONTROLS_TEXT
		layer.add_child(controls_label)
		cursor_label = Label.new()
		cursor_label.name = "CursorHint"
		cursor_label.add_theme_font_size_override("font_size", 17)
		cursor_label.add_theme_constant_override("outline_size", 5)
		cursor_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.95))
		cursor_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		cursor_label.visible = false
		layer.add_child(cursor_label)
	hover_ring = MeshInstance3D.new()
	hover_ring.name = "HoverRing"
	var rm := TorusMesh.new()
	rm.inner_radius = 0.55
	rm.outer_radius = 0.66
	hover_ring.mesh = rm
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = Color(1.0, 0.82, 0.35)
	hover_ring.material_override = mat
	hover_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	hover_ring.visible = false
	add_child(hover_ring)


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


func _process(delta: float) -> void:
	if not enabled:
		return
	focus_node = null if busy() else find_focus()
	# Opening a conversation stops a gather (ch60). (Before 2026-10-29 being near any story thing also cancelled it,
	# because E did both; E no longer gathers.)
	if busy() and host != null and host.get("starter_resources") != null:
		host.starter_resources.cancel_for_combat_or_ui()
	hover_node = null if busy() else pick_at(get_viewport().get_mouse_position())
	_show_hover()
	flash_left = maxf(flash_left - delta, 0.0)
	if hint_label != null:
		if flash_left > 0.0:
			hint_label.text = flash_text
		elif hover_node != null:
			hint_label.text = "Click: %s%s" % [str(hover_node.call("verb_text")), "" if in_range(hover_node) else "  (walk closer)"]
		elif focus_node != null:
			hint_label.text = "Click it: %s" % str(focus_node.call("verb_text"))
		else:
			hint_label.text = ""
	if controls_label != null:
		controls_label.visible = hints_on and not busy()


func _show_hover() -> void:
	var over := hover_node != null
	if hover_ring != null:
		hover_ring.visible = over
		if over:
			hover_ring.global_position = hover_node.global_position + Vector3(0, 0.06, 0)
	if cursor_label != null:
		cursor_label.visible = over
		if over:
			var near := in_range(hover_node)
			cursor_label.text = str(hover_node.call("verb_text")) + ("" if near else "\n(walk closer)")
			cursor_label.modulate = Color(1.0, 0.9, 0.55) if near else Color(0.75, 0.75, 0.75)
			cursor_label.position = get_viewport().get_mouse_position() + Vector2(22, 14)


func in_range(it: Node3D) -> bool:
	var p := player()
	if p == null or it == null:
		return false
	return (it.call("interact_position") as Vector3).distance_to(p.global_position + Vector3(0, 1.0, 0)) <= float(it.get("range_m"))


## The usable thing under a screen point, or null. A wall in front of it blocks the pick; so does the HUD.
func pick_at(screen: Vector2, hover: bool = true) -> Node3D:
	var p := player()
	var cam: Camera3D = p.get("camera") as Camera3D if p != null else null
	if cam == null or not cam.is_inside_tree() or (hover and Input.mouse_mode != Input.MOUSE_MODE_VISIBLE):
		return null
	if hover and get_viewport().gui_get_hovered_control() != null:
		return null
	var from := cam.project_ray_origin(screen)
	var to := from + cam.project_ray_normal(screen) * 60.0
	var space := cam.get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to, PICK_LAYER)
	q.collide_with_areas = true
	q.collide_with_bodies = false
	var hit := space.intersect_ray(q)
	if hit.is_empty():
		return null
	var it := (hit.collider as Node).get_parent() as Node3D
	if it == null or not it.is_in_group(GROUP) or not it.is_visible_in_tree() or not bool(it.call("is_available")):
		return null
	var wq := PhysicsRayQueryParameters3D.create(from, hit.position)
	wq.exclude = [p.get_rid()]
	var wall := space.intersect_ray(wq)
	if not wall.is_empty() and from.distance_to(wall.position) < from.distance_to(hit.position) - 0.3:
		return null
	return it


func flash(text: String, seconds: float = 2.0) -> void:
	flash_text = text
	flash_left = seconds


func _unhandled_input(event: InputEvent) -> void:
	if not enabled:
		return
	if event is InputEventKey and event.pressed and not event.is_echo() and (event as InputEventKey).physical_keycode == KEY_F1:
		hints_on = not hints_on
		get_viewport().set_input_as_handled()
		return
	if event is InputEventMouseMotion and not press_pos.is_empty():
		rmb_drag += (event as InputEventMouseMotion).relative.length()
	if busy():
		return
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.button_index != MOUSE_BUTTON_LEFT and mb.button_index != MOUSE_BUTTON_RIGHT:
			return
		if mb.pressed:
			if press_pos.is_empty():
				rmb_drag = 0.0
			press_pos[mb.button_index] = mb.position
			return
		if not press_pos.has(mb.button_index):
			return
		var start: Vector2 = press_pos[mb.button_index]
		press_pos.erase(mb.button_index)
		# Either button drags the camera (player.gd, v4.3 style) and captures the cursor, so the release position is
		# not the press position: use the mouse travel while a button was held. A drag never counts as a click (ch39:21).
		if rmb_drag <= CLICK_SLOP_PX and click_at(start):
			get_viewport().set_input_as_handled()
		return
	# Tyler 2026-10-29: "I don't like E as the interact for things" (E is for dialogue). The council had kept E as a
	# quiet shortcut; Codex #36 finding 5 flagged it against his words, so E no longer uses world things. press_use()
	# stays for tests and future key-rebinding. Gathering still holds E until the click card (DECISION-LOG 32) is built.
	# 2026-10-30 (DECISION-LOG 98: "E is ONLY for dialogue"): E talks to the person in focus and does nothing else.
	if event is InputEventKey and event.pressed and not event.is_echo() and (event as InputEventKey).physical_keycode == KEY_E:
		if press_talk():
			get_viewport().set_input_as_handled()


## A click at a screen point (also what tests call). True when it hit a usable thing.
func click_at(screen: Vector2) -> bool:
	if busy():
		return false
	var it := pick_at(screen, false)
	if it == null:
		return false
	if not in_range(it):
		flash("Too far away. Walk closer to %s." % str(it.get("display_name")))
		return true
	if host != null and host.get("starter_resources") != null:
		host.starter_resources.cancel_for_combat_or_ui()
	it.call("act", player())
	return true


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


## E: start a conversation with the focused person only (kind "talk"); world things stay click-only.
func press_talk() -> bool:
	if busy():
		return false
	var p := player()
	if p == null or not p.is_inside_tree():
		return false
	var at := p.global_position + Vector3(0, 1.0, 0)
	var best: Node3D = null
	var best_d := INF
	for n: Node in get_tree().get_nodes_in_group(GROUP):
		var it := n as Node3D
		if it == null or str(it.get("kind")) != "talk" or not it.is_visible_in_tree() or not bool(it.call("is_available")):
			continue
		var d: float = (it.call("interact_position") as Vector3).distance_to(at)
		if d <= float(it.get("range_m")) and d < best_d:
			best = it; best_d = d
	if best == null:
		return false
	if host != null and host.get("starter_resources") != null:
		host.starter_resources.cancel_for_combat_or_ui()
	best.call("act", p)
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
		# Click picking: a sphere on the pick layer, never a solid body (no camera or movement effect).
		var a := Area3D.new()
		a.name = "Pick"
		a.collision_layer = PICK_LAYER
		a.collision_mask = 0
		a.monitoring = false
		a.monitorable = false
		var cs := CollisionShape3D.new()
		var sh := SphereShape3D.new()
		sh.radius = 0.75 if chest else 0.6
		cs.shape = sh
		cs.position = Vector3(0, 1.05 if chest else 0.45, 0)
		a.add_child(cs)
		add_child(a)

	func is_available() -> bool:
		return enabled and (not available.is_valid() or bool(available.call()))

	func interact_position() -> Vector3:
		return global_position + (Vector3(0, 1.0, 0) if chest else Vector3.ZERO)

	func act(p: Node3D) -> void:
		if on_use.is_valid():
			on_use.call(p)

	## "Talk to Mother", "Use the travel pack" (the click hint).
	func verb_text() -> String:
		var verb := str({"talk": "Talk to", "rest": "Rest at", "choose": "Choose at", "collect": "Pick up", "chop": "Chop", "mine": "Mine", "inspect": "Inspect", "coax": "Coax", "release": "Let go at"}.get(kind, "Use"))
		return "%s %s" % [verb, display_name if display_name != "" else id]

	func hint_text() -> String:
		var key := "E"
		var ev: Array = InputMap.action_get_events("use") if InputMap.has_action("use") else []
		if not ev.is_empty() and ev[0] is InputEventKey:
			var k := ev[0] as InputEventKey
			key = OS.get_keycode_string(k.physical_keycode if k.physical_keycode != 0 else k.keycode)
		var verb := str({"talk": "Talk to", "rest": "Rest at", "choose": "Choose at", "collect": "Pick up", "chop": "Chop", "mine": "Mine", "inspect": "Inspect", "coax": "Coax", "release": "Let go at"}.get(kind, "Use"))
		return "%s: %s %s" % [key, verb, display_name if display_name != "" else id]
