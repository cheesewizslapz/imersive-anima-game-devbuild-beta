extends RefCounted
## The single owner of the 'use' press (E) (build-1-40 A3, 2026-10-20, PROVISIONAL; critic step 6; B2 2026-10-20).
## Player._unhandled_input asks this first. Nodes in group "use_priority" with claims_use() -> bool get the press before
## the game's own gathering (player_skills.use_pressed) and the "usable" search, so one press never triggers two things.
## B2: claimers are asked in order of use_priority() (higher first, 0 when the node has none):
##   PRIORITY_CONVERSATION  an open conversation (scripts/campaign/dialogue_runner.gd): E continues it
##   PRIORITY_CAMPAIGN      the nearest campaign interactable (Interactable below) within its range (canon 3 m)
##   0                      everything else (the homestead gathering, scripts/homestead/starter_resources.gd)
## Also here: Interactable (story NPCs, the pack, the keepsake shelf, the camp fire, the inn bed ... join the group with
## a hint through the HUD and an optional Label3D name tag) and objective_pins(), which the minimap (via the game
## bridge) and the M map read, so both show the same objective pins from QuestRunner's tracked stages.

const GROUP := &"use_priority"
const CAMPAIGN_GROUP := &"campaign_interactable"
const TAG_GROUP := &"campaign_name_tag"
## Canon interaction range (build brief B2; PROVISIONAL default for every campaign interactable).
const RANGE_M := 3.0
const PRIORITY_CONVERSATION := 100
const PRIORITY_CAMPAIGN := 50
const SELF_PATH := "res://scripts/campaign/interaction.gd"
const RUNNER_PATH := "res://scripts/campaign/dialogue_runner.gd"
## Most pins one record may show (a collect over many objects).
const PINS_PER_RECORD := 6

## A runner made on first use but not yet in the tree (its add_child is deferred).
static var _pending_runner: Node = null


## True when a priority claimer owns this press (the caller then does nothing else with it).
static func use_pressed(player: Node) -> bool:
	if player == null or not player.is_inside_tree():
		return false
	var claimers: Array[Node] = []
	for n: Node in player.get_tree().get_nodes_in_group(GROUP):
		if n.has_method("claims_use"):
			claimers.append(n)
	claimers.sort_custom(func(a: Node, b: Node) -> bool: return _prio(a) > _prio(b))
	for n: Node in claimers:
		if bool(n.call("claims_use")):
			return true
	return false


static func _prio(n: Node) -> int:
	return int(n.call("use_priority")) if n.has_method("use_priority") else 0


## The campaign interactable E would act on now: the nearest available one whose range holds the player's chest
## point (feet + 1 m), or null.
static func focus(player: Node3D) -> Node3D:
	if player == null or not player.is_inside_tree():
		return null
	var at := player.global_position + Vector3(0, 1.0, 0)
	var best: Node3D = null
	var best_d := INF
	for n: Node in player.get_tree().get_nodes_in_group(CAMPAIGN_GROUP):
		var n3 := n as Node3D
		if n3 == null or not n3.is_visible_in_tree() or not n.has_method("is_available") or not bool(n.call("is_available")):
			continue
		var p: Vector3 = n.call("interact_position")
		var d := p.distance_to(at)
		if d <= float(n.get("range_m")) and d < best_d:
			best_d = d
			best = n3
	return best


## The dialogue runner node (/root/DialogueRunner), made on first use when no autoload provides it.
static func runner(tree: SceneTree) -> Node:
	if tree == null:
		return null
	var r := tree.root.get_node_or_null(^"DialogueRunner")
	if r != null:
		return r
	if _pending_runner != null and is_instance_valid(_pending_runner):
		return _pending_runner
	var s := load(RUNNER_PATH) as GDScript
	if s == null:
		return null
	r = s.new() as Node
	r.name = "DialogueRunner"
	_pending_runner = r
	tree.root.add_child.call_deferred(r)
	return r


## Objective pins of the tracked campaign stages: [{id, quest, record, title, text, kind ("objective" | "turn_in"),
## x, y, z}]. A live campaign interactable whose id is a target wins over the canon site position (terrain_fit);
## targets already counted are left out; a record with no positioned target falls back to its site_id. Empty when no
## adventure is active.
static func objective_pins(tree: SceneTree) -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	if tree == null:
		return out
	var qr := tree.root.get_node_or_null(^"QuestRunner")
	var camp := tree.root.get_node_or_null(^"Campaign")
	if qr == null or camp == null or not bool(camp.call("is_active")):
		return out
	var live: Dictionary = {}
	for n: Node in tree.get_nodes_in_group(CAMPAIGN_GROUP):
		var n3 := n as Node3D
		if n3 != null and n3.is_inside_tree() and n.has_method("ids"):
			for id: Variant in n.call("ids"):
				live[str(id)] = n3.global_position
	var records: Dictionary = qr.get("records")
	for row: Variant in qr.call("tracker"):
		var t: Dictionary = row
		var rid := str(t.get("record", ""))
		if rid == "" and str(t.get("giver", "")) != "":   # a main quest on offer: its giver
			var gp: Variant = live.get(str(t["giver"]))
			if gp != null:
				out.append(_pin(str(t["giver"]), str(t.get("id", "")), "", str(t.get("title", "")), "", "offer", gp as Vector3))
			continue
		if not records.has(rid) or not bool(qr.call("requires_ok", rid)):
			continue
		var r: Dictionary = records[rid]
		var ob: Dictionary = r.get("objective", {})
		var done: Array = (qr.call("entry", str(r.get("quest", ""))) as Dictionary).get("done", [])
		var want: Array[Array] = []   # [id, kind]
		if str(ob.get("type", "")) == "deliver" and not (r.get("deliver_to", []) as Array).is_empty():
			for to: Variant in r.get("deliver_to", []):
				if not done.has(str(to)):
					want.append([str(to), "turn_in"])
		elif str(ob.get("type", "")) == "deliver" and r.get("turn_in") != null and str(r.get("turn_in")) != "":
			want.append([str(r["turn_in"]), "turn_in"])
		else:
			for tg: Variant in ob.get("targets", []):
				if not done.has(str(tg)):
					want.append([str(tg), "objective"])
		var title := str(t.get("title", ""))
		var objs: Array = t.get("objectives", [])
		var text := str((objs[0] as Dictionary).get("text", "")) if not objs.is_empty() else ""
		var n_rec := 0
		for w: Array in want:
			if n_rec >= PINS_PER_RECORD:
				break
			var id := str(w[0])
			var pos: Variant = live.get(id)
			if pos == null:
				pos = qr.call("site_position", id)
			if pos == null:
				continue
			out.append(_pin(id, str(t.get("id", "")), rid, title, text, str(w[1]), pos as Vector3))
			n_rec += 1
		if n_rec == 0:   # a placed marker that serves this step (the encounter's den or camp) beats the bare site
			for mk: String in _record_markers(rid):
				var mp: Variant = live.get(mk)
				if mp == null:
					mp = qr.call("site_position", mk)
				if mp != null:
					out.append(_pin(mk, str(t.get("id", "")), rid, title, text, "objective", mp as Vector3))
					n_rec += 1
					break
		if n_rec == 0:
			var site := str(ob.get("site_id", ""))
			var sp: Variant = live.get(site)
			if sp == null:
				sp = qr.call("site_position", site)
			if sp != null:
				out.append(_pin(site, str(t.get("id", "")), rid, title, text, "objective", sp as Vector3))
	# side quests on offer: their givers ("!" on the minimap when near, and over the NPC in the world)
	var quests: Dictionary = qr.get("quests")
	for q: String in qr.call("available_quests"):
		var g := str((quests.get(q, {}) as Dictionary).get("giver", ""))
		if str((quests.get(q, {}) as Dictionary).get("kind", "")) == "side" and live.has(g):
			out.append(_pin(g, q, "", str((quests[q] as Dictionary).get("title", q)), "", "offer", live[g] as Vector3))
	return out


static var _markers_by_record: Dictionary = {}


## Placement rows (markers and objects) whose "uses" name a record: record id -> [placement ids].
static func _record_markers(rid: String) -> Array:
	if _markers_by_record.is_empty():
		_markers_by_record["_loaded"] = []
		var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/campaign/placements.json")) if FileAccess.file_exists("res://data/campaign/placements.json") else null
		if doc is Dictionary:
			for row: Variant in (doc as Dictionary).get("objects", []):
				for u: Variant in (row as Dictionary).get("uses", []):
					var k := str((u as Dictionary).get("record", ""))
					if not _markers_by_record.has(k):
						_markers_by_record[k] = []
					(_markers_by_record[k] as Array).append(str((row as Dictionary).get("id", "")))
	return _markers_by_record.get(rid, [])


static func _pin(id: String, quest: String, rid: String, title: String, text: String, kind: String, p: Vector3) -> Dictionary:
	return {"id": id, "quest": quest, "record": rid, "title": title, "text": text, "kind": kind, "x": p.x, "y": p.y, "z": p.z}


## One campaign interactable: a story NPC, an object or a place the player uses with E (build-1-40 B2, PROVISIONAL).
## Add it as a child of the NPC or prop (or anywhere, then set its position). It joins "use_priority" and
## "campaign_interactable"; the dialogue runner shows its hint ("E: Talk to Anel Varn") while it is the focus.
## kind: "talk"                  the dialogue runner opens the conversation for `id` (+ `npc_id`)
##       "interact" | "collect"  QuestRunner.notify(kind, {target: id}); a matching beat's lines play as a bark
##       "choose" | "rest"       the runner opens the choice prompt of the active record that targets `id`
## on_use (optional Callable(player)) replaces all of that for bespoke objects (the C1 opening director).
class Interactable extends Node3D:
	## Canon id: a ROLE_*, NPC###, OPEN_* object or marker, OBJ_* ...
	var id: String = ""
	## The canon NPC behind a ROLE_* (ROLE_PARENT_A -> NPC251); sent with talk events.
	var npc_id: String = ""
	var kind: String = "talk"
	var display_name: String = ""
	var title: String = ""
	var range_m: float = RANGE_M
	var enabled: bool = true
	var on_use: Callable = Callable()
	## Height of the name tag above this node (metres); 0 = just above a stand-in label, else 2.3 m.
	var tag_height: float = 0.0
	var tag: Label3D = null

	func _init(p_id: String = "", p_kind: String = "talk", p_name: String = "", p_npc: String = "") -> void:
		id = p_id
		kind = p_kind
		display_name = p_name
		npc_id = p_npc
		name = "Use_" + (p_id if p_id != "" else "campaign")

	func _outer() -> GDScript:
		return load(SELF_PATH) as GDScript

	func _ready() -> void:
		add_to_group(GROUP)
		add_to_group(CAMPAIGN_GROUP)
		var r: Node = _outer().call("runner", get_tree())
		if r != null and display_name == "":
			display_name = str(r.call("speaker_name", id))
		if r != null and title == "":
			title = str(r.call("speaker_title", id))
		if tag != null and is_instance_valid(tag):
			tag.text = _tag_text()

	## The ids this interactable answers to (its id and its canon NPC).
	func ids() -> Array[String]:
		var out: Array[String] = [id]
		if npc_id != "" and npc_id != id:
			out.append(npc_id)
		return out

	func use_priority() -> int:
		return PRIORITY_CAMPAIGN

	func is_available() -> bool:
		if not enabled or id == "":
			return false
		var c := get_node_or_null(^"/root/Campaign")
		return c != null and bool(c.call("is_active"))

	func interact_position() -> Vector3:
		return global_position + Vector3(0, 1.0, 0) if kind == "talk" else global_position

	## E pressed: acts only when this is the focus (the nearest in range), so one press never acts twice.
	func claims_use() -> bool:
		var p := get_tree().get_first_node_in_group(&"player") as Node3D
		if p == null or _outer().call("focus", p) != self:
			return false
		if p.get("controls_enabled") != null and not bool(p.get("controls_enabled")):
			return false
		act(p)
		return true

	func act(player: Node3D) -> void:
		if on_use.is_valid():
			on_use.call(player)
			return
		var r: Node = _outer().call("runner", get_tree())
		if r == null:
			return
		match kind:
			"talk":
				r.call("talk_to", ids(), self)
			"choose", "rest":
				r.call("open_prompt_for", id, kind, self)
			_:
				r.call("use_object", id, kind, self)

	func hint_text() -> String:
		var key := "E"
		var kb := get_node_or_null(^"/root/Keybinds")
		if kb and kb.has_method("key_text"):
			var k := str(kb.call("key_text", "use"))
			if k != "":
				key = k
		var nm := display_name if display_name != "" else id
		var verb := str({"talk": "Talk to", "rest": "Rest at", "choose": "Choose at", "collect": "Pick up"}.get(kind, "Use"))
		return "%s: %s %s" % [key, verb, nm]

	## A Label3D name tag over a story NPC (friendly green name, the role in <>). Safe to call again.
	func add_name_tag() -> Label3D:
		if tag != null and is_instance_valid(tag):
			tag.text = _tag_text()
			return tag
		tag = Label3D.new()
		tag.name = "NameTag"
		tag.text = _tag_text()
		tag.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		tag.no_depth_test = false
		tag.fixed_size = false
		tag.pixel_size = 0.0035
		tag.font_size = 44
		tag.outline_size = 10
		tag.modulate = Color(0.55, 1.0, 0.55)
		tag.outline_modulate = Color(0, 0, 0, 0.9)
		tag.visibility_range_end = 40.0
		tag.add_to_group(TAG_GROUP)
		var h := tag_height
		if h <= 0.0:
			h = 2.3
			var par := get_parent()
			var sl: Node3D = null
			if par != null:
				sl = par.get_node_or_null(^"StandInLabel") as Node3D
			if sl != null:
				h = sl.position.y + 0.4 - position.y
		tag.position = Vector3(0, h, 0)
		add_child(tag)
		return tag

	func _tag_text() -> String:
		var nm := display_name if display_name != "" else id
		return nm if title == "" else "%s\n<%s>" % [nm, title]
