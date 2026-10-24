extends Node3D
## Quest markers in the world (build-1-40, 2026-10-23; Tyler: "I need to be able to see stuff that I can interact with").
## WoW-style, readable through foliage at any distance up to SHOW_M:
##   gold "!"  over someone who has a quest for you (a side quest on offer, or a main quest waiting to be accepted);
##   gold "?"  over someone your active quest wants you to talk to or hand something to;
##   gold "◆"  over an object your active quest wants you to use, pick up or choose at.
## And over the thing E would act on right now: a key-cap "[E]" with the action ("[E] Talk to Ketta Vell"), so the
## player sees what E does before pressing it. Same gold as the minimap markers; nothing flashes (Reduce Motion safe).
## Mount once from hub_main.gd _ready:  (load("res://scripts/campaign/quest_markers.gd") as GDScript).call("mount", self)
## Reads Interaction.objective_pins and the campaign interactables; changes no quest state.

const Interaction := preload("res://scripts/campaign/interaction.gd")
const SELF_PATH := "res://scripts/campaign/quest_markers.gd"
const NODE_NAME := "QuestMarkers"
const POLL_S := 0.4
const SHOW_M := 140.0
const GOLD := Color(1.0, 0.83, 0.42)
const INK := Color(0.08, 0.05, 0.02)

var markers: Dictionary = {}       ## interactable instance id -> Label3D
var marked: Dictionary = {}        ## canon id -> "!" | "?" | "◆" (tests)
var focus_text: String = ""        ## the [E] prompt shown now (tests)
var _prompt: Label3D
var _poll: float = 0.0


static func mount(host: Node) -> Node3D:
	var have := host.get_node_or_null(NodePath(NODE_NAME)) as Node3D
	if have:
		return have
	var n := (load(SELF_PATH) as GDScript).new() as Node3D
	n.name = NODE_NAME
	host.add_child(n)
	return n


func _ready() -> void:
	top_level = true
	_prompt = _label(46, "")
	_prompt.name = "EPrompt"
	_prompt.outline_size = 14
	_prompt.visible = false
	add_child(_prompt)


func _label(size: int, text: String) -> Label3D:
	var l := Label3D.new()
	l.text = text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true          # readable through leaves and walls
	l.fixed_size = true             # same size on screen near or far
	l.pixel_size = 0.0012
	l.font_size = size
	l.outline_size = 10
	l.modulate = GOLD
	l.outline_modulate = INK
	l.render_priority = 10
	return l


func _process(delta: float) -> void:
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	var c := get_node_or_null(^"/root/Campaign")
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if c == null or not bool(c.call("is_active")) or p == null:
		_clear()
		return
	_update_markers(p)
	_update_prompt(p)


func _clear() -> void:
	for k: Variant in markers.keys():
		var l: Variant = markers[k]
		if is_instance_valid(l):
			(l as Node).queue_free()
	markers.clear()
	marked.clear()
	_prompt.visible = false
	focus_text = ""


func _update_markers(p: Node3D) -> void:
	var want: Dictionary = {}      # canon id -> glyph ("!" beats "?" beats "◆")
	for pin: Dictionary in Interaction.objective_pins(get_tree()):
		var id := str(pin["id"])
		var g := "!" if str(pin["kind"]) == "offer" else ("?" if str(pin["kind"]) == "turn_in" or id.begins_with("NPC") or id.begins_with("ROLE_") else "◆")
		if not want.has(id) or g == "!" or (g == "?" and str(want[id]) == "◆"):
			want[id] = g
	marked = want
	var seen: Dictionary = {}
	for n: Node in get_tree().get_nodes_in_group(Interaction.CAMPAIGN_GROUP):
		var n3 := n as Node3D
		if n3 == null or not n3.is_visible_in_tree() or not n.has_method("ids"):
			continue
		var glyph := ""
		for id: Variant in n.call("ids"):
			if want.has(str(id)):
				glyph = str(want[str(id)])
				break
		if glyph == "" or n3.global_position.distance_to(p.global_position) > SHOW_M:
			continue
		var key := n3.get_instance_id()
		seen[key] = true
		var l: Label3D = markers.get(key) as Label3D if markers.has(key) and is_instance_valid(markers[key]) else null
		if l == null:
			l = _label(72, glyph)
			add_child(l)
			markers[key] = l
		l.text = glyph
		var person: bool = str(n.get("kind")) == "talk" or n.get("person") == true
		l.global_position = n3.global_position + Vector3(0.0, 2.75 if person else 1.5, 0.0)
		l.visible = true
	for k: Variant in markers.keys():
		if not seen.has(k):
			if is_instance_valid(markers[k]):
				(markers[k] as Node).queue_free()
			markers.erase(k)


func _update_prompt(p: Node3D) -> void:
	var f := Interaction.focus(p)
	var dr := get_node_or_null(^"/root/DialogueRunner")
	if f == null or not f.has_method("hint_text") or (dr != null and bool(dr.call("is_open"))):
		_prompt.visible = false
		focus_text = ""
		return
	var h := str(f.call("hint_text"))
	var i := h.find(": ")
	var key := h.substr(0, i) if i > 0 else "E"
	focus_text = "[%s]  %s" % [key, h.substr(i + 2) if i > 0 else h]
	_prompt.text = focus_text
	_prompt.modulate = Color(1, 1, 1)
	var person: bool = str(f.get("kind")) == "talk"
	_prompt.global_position = f.global_position + Vector3(0.0, 2.2 if person else 1.0, 0.0)
	_prompt.visible = true
	# the focused thing's own marker steps aside for the prompt
	var l: Variant = markers.get(f.get_instance_id())
	if l is Label3D and is_instance_valid(l):
		(l as Label3D).visible = false
