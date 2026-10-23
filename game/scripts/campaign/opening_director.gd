extends Node
## Opening director (build-1-40 C1, 2026-10-20, PROVISIONAL). The bespoke parts of the first playable (canon ch44, ch55,
## ch56; OPEN01-OPEN17 from the homestead to the saved town morning). Everything else is data-driven: the stage scripts
## run in QuestRunner, conversations and choices in the DialogueRunner, NPCs and the wagon actor in npc_spawner.gd,
## the scavengers (B4) in the EncounterDirector, defeat in the GraveService. This node adds only what canon makes bespoke:
##   - the dragon/demon clash (OPEN08, CONTRACT_OPEN08, opening_clash_timeline): quiet firelight, warning at 0, debris
##     A/B/C warned at 4/8/12 s and struck once each at 6/10/14 s (2 m footprints, 10% max health per registered hit,
##     0.75 s between registered hits, each impact once per target), no damaging debris after 18 s, an unbounded wait for
##     the shelter, a 4 s uninterrupted hold inside the 4 x 3 x 4 m safe box (leaving resets the hold only), success
##     committed once, a <= 1.5 s fade to dawn. Stand-in copies of the dragon and demon (asset_bindings
##     OPEN_ASSET_DRAGON / OPEN_ASSET_DEMON, never the sources) fly a readable pass and are never targets or damage
##     sources. Menus and an open conversation defer the start; the solo pause menu freezes it (this node pauses with the
##     tree). Reload restarts at the warning from the camp-ready checkpoint; death waits for an explicit camp (hearth) use.
##   - Bartle's wagon (OPEN14, CONTRACT_OPEN14): two legs with stable flags (Campaign "wagon": leg 0/1/2, safe_bay_id),
##     2.2 m/s on the terrain_fit corridors, waits while the player is more than 18 m away, "Regroup wagon" after 8 s
##     blocked (repositions to the last reached safe bay only while that bay is off camera, out of combat and not
##     occupied), Bartle and his pack animal beside it. The npc_spawner yields the wagon (meta "director_owned").
##   - beat glue the stage data cannot express: breakfast or "Ready to pack" (OPEN01 dialogue_branch), the farewell at
##     the garden gate (OPEN04 farewell_seen; crossing early offers it), the camp meal routes (OPEN06 supplied / cooked
##     REC_MEAL_01 / bound cache, meal_route + meal_receipt), evening (OPEN07), dawn (OPEN09 dawn_inspected,
##     pack_recovered), Bartle's acceptance (OPEN10), cargo escrow (OPEN12: Campaign "cargo", independent of bag space),
##     loading (OPEN13: all three aboard atomically), the arrival cursor (OPEN15: canopy first, market after), the toast
##     and the bed (OPEN17: the bed offers the brief acknowledgement first), the town morning (time_segment town_morning,
##     health restored, cooldown deadlines untouched, MQ03 offered by flag "mq03_offered", never accepted here).
##   - the World Tree hide: the layout holder of world_tree_v4_prop gets meta no_islands / no_flora (and no walking
##     collision) before its _ready and stays hidden while an adventure is entered, until MQ07_05 starts (MQ07_04_complete); then (or when
##     the adventure is left) a full instance replaces it.
##   - greybox Old Crown Ford arrival and Dena's inn (scripts/campaign/opening_ford.gd).
## Made by the homestead module (scripts/homestead/homestead_site.gd) with its staging (opening_staging.gd); both are added
## to the hub beside the homestead. Story NPCs need scripts/campaign/npc_spawner.gd mounted in the hub (hub_main.gd has
## no line for it yet: see the C1 report); this node finds it as the hub's "CampaignNpcs" child.

const Ford := preload("res://scripts/campaign/opening_ford.gd")
const Interaction := preload("res://scripts/campaign/interaction.gd")
const RouteFollower := preload("res://scripts/campaign/route_follower.gd")
const StandIn := preload("res://scripts/campaign/standin_actor.gd")
const CraftingStation := preload("res://scripts/campaign/crafting_station.gd")
const WORLD_TREE_SCRIPT := "res://scripts/world/world_tree_v4_prop.gd"
const WORLD_TREE_SCENE := "res://scenes/props/world_tree_v4_prop.tscn"
## Canon OPN20 + ch32: the first broad World Tree view is at the woodland exit, during the MQ07_05 journey (before
## arriving in Confluence), so the tree appears once MQ07_05 is active (MQ07_04_complete). Canon audit 2026-10-20.
const WORLD_TREE_REVEAL := "MQ07_04_complete"
const LINES := "res://data/canon/opening_build_dialogue.json"
const STATES := "res://data/canon/opening_dialogue_states.json"
const SFX_WARN := "res://assets/audio/gathering/kenney-impact/impactMining_002.ogg"
const SFX_IMPACT := "res://assets/audio/gathering/kenney-impact/impactWood_heavy_001.ogg"

const CLASH := "OPEN_ENCOUNTER_CLASH"
## PROVISIONAL: the quiet firelight moment between Rest until evening and the warning (canon: "allow a quiet moment").
const QUIET_S := 5.0
const WARN_AT := {"A": 4.0, "B": 8.0, "C": 12.0}
const HIT_AT := {"A": 6.0, "B": 10.0, "C": 14.0}
const AWAIT_AT := 18.0
const HOLD_S := 4.0
const HIT_FRACTION := 0.10
const HIT_INTERVAL_S := 0.75
const FOOTPRINT_R := 1.0
## PROVISIONAL: the player's capsule radius added to the 2 m footprint for a registered hit.
const BODY_R := 0.35
const FADE_S := 0.6
## The clash prepares only while the player is this close to the hearth (PROVISIONAL).
const CAMP_NEAR_M := 40.0
const ACTIVE_PHASES: Array[String] = ["warning", "passes", "await_shelter", "final_hold"]

const WAGON := "OPEN_WAGON"
const WAGON_SPEED := 2.2
const WAGON_WAIT_M := 18.0
const WAGON_RESUME_M := 15.0
const WAGON_BLOCKED_S := 8.0
const BAY_REACH_M := 4.0
const BAYS: Array[String] = ["OPEN_WAGON", "OPEN_WAGON_BAY_A", "OPEN_WAGON_BAY_B"]

const GATE_FAREWELL_M := 6.0
const GATE_EARLY_M := 3.0
const CARGO_LABEL := {"OPEN_CARGO_A": "lamps", "OPEN_CARGO_B": "food", "OPEN_CARGO_C": "fittings"}
## Day/night mood per campaign time segment (0 day .. 1 night). PROVISIONAL look values.
const MOODS := {"home_morning": 0.05, "evening": 0.6, "clash": 0.92, "dawn": 0.35, "town_evening": 0.62, "town_morning": 0.05}

signal clash_phase_changed(phase: String)
signal wagon_leg_committed(leg: int)

## The woodland staging (set by the homestead before add_child).
var staging: Node3D = null
var ford: Node3D = null
## Tests may speed the clash clock and the wagon (never set in play).
var time_scale: float = 1.0
var clash_phase: String = "idle"
var clash_t: float = 0.0
var clash_attempt: int = 0
var hold_t: float = 0.0
var debris_hits: int = 0
var needs_camp_restart: bool = false
var impacts: Dictionary = {}
var wagon_owned: bool = false
var wagon_leg: int = 0
var wagon_moving_leg: int = -1
var regroup_pending: bool = false
var concealed: Array[Node3D] = []
## What happened, in order (tests read it): "clash:start:1", "debris:A:hit", "wagon:leg:1" ...
var events: Array[String] = []

var _lines: Array = []
var _states: Array = []
var _last_conv_key: String = ""
var _last_debris_hit_t: float = -100.0
var _clash_nodes: Array[Node] = []
var _debris_pos: Dictionary = {}
var _creatures: Dictionary = {}
var _barks: Array[String] = []
var _bark_t: float = 0.0
var _segment_applied: String = ""
var _early_warned: bool = false
var _arrival_t: float = -1.0
var _regroup_use: Node3D = null
var _combat_hooked: Node = null
var _hooked_runner: Node = null
var _seq: int = 0
var _act: Array = []
var _act_frame: int = -1


func _ready() -> void:
	name = "OpeningDirector"
	_lines = _rows(LINES)
	_states = _rows(STATES)
	if staging != null and staging.get("director") == null:
		staging.set("director", self)
	ford = Ford.new()
	ford.set("director", self)
	add_child(ford)
	ford.call("build")
	get_tree().node_added.connect(_on_node_added)
	var camp := _camp()
	if camp:
		camp.connect("state_changed", func(_r: int) -> void: _on_state())
		camp.connect("profile_entered", func(_p: String) -> void: _on_profile(true))
		camp.connect("profile_left", func(_p: String) -> void: _on_profile(false))
	var qr := _qr()
	if qr:
		qr.connect("record_completed", func(rid: String, _res: Dictionary) -> void: _after_record.call_deferred(rid))
		qr.connect("record_progress", func(rid: String, _c: int, _n: int) -> void: _after_progress.call_deferred(rid))
	var sm := get_node_or_null(^"/root/SaveManager")
	if sm and sm.has_signal("loaded"):
		sm.connect("loaded", func(_id: String, ok: bool, _from: String) -> void:
			if ok:
				_on_loaded())
	for n: Node in get_tree().root.find_children("world_tree*", "Node3D", true, false):
		_on_node_added(n)
	_on_state.call_deferred()


# --- access --------------------------------------------------------------------------------------------------------

func _camp() -> Node:
	return get_node_or_null(^"/root/Campaign")


func _qr() -> Node:
	return get_node_or_null(^"/root/QuestRunner")


func _active() -> bool:
	var c := _camp()
	return c != null and bool(c.call("is_active"))


func _flag(f: String) -> bool:
	var c := _camp()
	return c != null and bool(c.call("flag", f))


func _state() -> Dictionary:
	var c := _camp()
	return c.get("state") as Dictionary if c else {}


## True while `rid` is a record that can take progress now (QuestRunner.active_records, cached per frame and
## refreshed on every campaign state change).
func current(rid: String) -> bool:
	var qr := _qr()
	if qr == null or not _active():
		return false
	var fr := Engine.get_process_frames()
	if fr != _act_frame:
		_act_frame = fr
		_act = qr.call("active_records")
	return _act.has(rid)


func _player() -> CharacterBody3D:
	return get_tree().get_first_node_in_group(&"player") as CharacterBody3D if is_inside_tree() else null


func _combat() -> Node:
	var p := _player()
	return p.get_node_or_null(^"combat") if p else null


func _runner() -> Node:
	var r: Node = Interaction.runner(get_tree())
	if r != null and r != _hooked_runner:
		_hooked_runner = r
		r.connect("conversation_started", func(key: String, _s: String) -> void: _last_conv_key = key)
	return r


func _hub() -> Node:
	var h := get_parent()
	return h if h != null else get_tree().current_scene


func _hud() -> Node:
	var scene := get_tree().current_scene
	return scene.get("hud") as Node if scene and scene.get("hud") is Node else null


func spawner() -> Node:
	var h := _hub()
	return h.get_node_or_null(^"CampaignNpcs") if h else null


func canon_pos(id: String) -> Variant:
	var qr := _qr()
	return qr.call("site_position", id) if qr else null


func _ground_at(id: String) -> Variant:
	var p: Variant = canon_pos(id)
	if not (p is Vector3):
		return null
	var v: Vector3 = p
	var t := RouteFollower.terrain_y(self if is_inside_tree() else null, v.x, v.z)
	if is_finite(t):
		v.y = t
	return v


static func _rows(path: String) -> Array:
	if not FileAccess.file_exists(path):
		return []
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	return d if d is Array else []


func _submit(why: String, cmds: Array, save: bool) -> Dictionary:
	var c := _camp()
	if c == null or not _active() or cmds.is_empty():
		return {"ok": false}
	_seq += 1
	var r: Dictionary = c.call("submit", "opening:%s:%s:%d:%d" % [why, str(c.call("run_id")), int(c.call("revision")), _seq], -1,
		{"type": "batch", "commands": cmds, "save": save})
	if not bool(r.get("ok", false)):
		push_warning("OpeningDirector: %s refused (%s)" % [why, str(r.get("reason", ""))])
	return r


# --- lines and barks -----------------------------------------------------------------------------------------------

func line(beat: String, condition: String) -> Dictionary:
	for row: Variant in _lines:
		var d: Dictionary = row
		if str(d.get("beat", "")) == beat and str(d.get("condition", "")) == condition:
			return d
	return {}


func state_line(beat: String, state: String) -> Dictionary:
	for row: Variant in _states:
		var d: Dictionary = row
		if str(d.get("beat", "")) == beat and str(d.get("state", "")) == state:
			return d
	return {}


func _speaker(id: String) -> String:
	var r := _runner()
	return str(r.call("speaker_name", id)) if r else id


## A conversation step the DialogueRunner shows (a line with no cursor).
func _step(d: Dictionary) -> Dictionary:
	var spk := str(d.get("speaker", "JOURNAL"))
	var r := _runner()
	return {"t": "line", "speaker": spk, "name": _speaker(spk), "title": str(r.call("speaker_title", spk)) if r else "",
		"text": str(d.get("line", "")), "id": str(d.get("id", "")), "x": -1}


## Queues a short subtitle on the HUD (barks while moving; canon: brief acknowledgements let the player keep moving).
func bark(d: Dictionary) -> void:
	if d.is_empty():
		return
	var spk := str(d.get("speaker", "JOURNAL"))
	var text := "%s: %s" % [_speaker(spk), str(d.get("line", ""))]
	_barks.append(text)
	events.append("bark:" + str(d.get("id", d.get("line", ""))))


func _flash(text: String, secs: float = 3.0) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, secs)


func _conversation(key: String, steps: Array, node: Node3D, speakers: Array) -> void:
	var r := _runner()
	if r == null or steps.is_empty():
		return
	if bool(r.call("is_open")):
		r.call("close", true)
	r.call("start_conversation", {"key": key, "record": "", "speakers": speakers, "node": node, "steps": steps, "i": 0, "finish": "",
		"target": str(speakers[0]) if not speakers.is_empty() else ""})


# --- uses (every staging / ford interactable reports here) ------------------------------------------------------------

func _use_node(id: String) -> Node3D:
	for holder: Node3D in [staging, ford]:
		if holder != null and (holder.get("uses") as Dictionary).has(id):
			return (holder.get("uses") as Dictionary)[id] as Node3D
	return _regroup_use if id == "OPEN_WAGON_REGROUP" else null


## E on an opening object. Bespoke beats first; otherwise the object's kind decides (the DialogueRunner's prompt for
## choose / rest, a QuestRunner event for interact / collect).
func use(id: String, p: Node3D = null) -> void:
	if not _active():
		return
	var node := _use_node(id)
	match id:
		"OPEN_HOME_TABLE":
			_use_table(node)
		"OPEN_HOME_GATE":
			_use_gate(node)
		"OPEN_CARGO_A", "OPEN_CARGO_B", "OPEN_CARGO_C":
			_use_cargo(id)
		"OPEN_INN_BED":
			_use_bed(node)
		"OPEN_INN_TABLE":
			_use_supper(node)
		"OPEN_PUBLIC_BENCH":
			bark(line("OPEN16", "bench:inspect"))
		"OPEN_WAGON_REGROUP":
			request_regroup()
		"OPEN_CAMP_FIRE":
			if current("OPEN08"):
				_use_fire_clash()
			else:
				_default_use(id, node)
		_:
			_default_use(id, node)
	if p != null:
		events.append("use:" + id)


func _default_use(id: String, node: Node3D) -> void:
	var r := _runner()
	if r == null or node == null:
		return
	var kind := str(node.get("kind"))
	match kind:
		"choose", "rest":
			r.call("open_prompt_for", id, kind, node)
		"interact", "collect":
			r.call("use_object", id, kind, node)
		_:
			_flash("Nothing to do here right now.", 2.0)


func _use_table(node: Node3D) -> void:
	if not current("OPEN01"):
		_flash("The breakfast bowls are scraped clean.", 2.0)
		return
	var r := _runner()
	if r == null:
		return
	var choices := {"t": "choices", "speaker": "ROLE_PARENT_A", "name": _speaker("ROLE_PARENT_A"),
		"title": str(r.call("speaker_title", "ROLE_PARENT_A")), "text": "Breakfast is on the table.",
		"options": [{"text": "Ready to pack", "act": "continue", "value": ""},
			{"text": "Sit with the family first", "act": "later", "value": ""}]}
	if bool(r.call("is_open")):
		r.call("close", true)
	r.call("start_conversation", {"key": "OPEN01:brief", "record": "OPEN01", "speakers": ["ROLE_PARENT_A"], "node": node,
		"steps": [choices], "i": 0, "finish": "", "target": "ROLE_PARENT_A"})


func _use_gate(node: Node3D) -> void:
	if _flag("home_departed"):
		_flash("The path to the trail.", 2.0)
		return
	if not _flag("keepsake_decided"):
		_flash("Ready to leave? Finish packing and choose a keepsake first.", 3.0)
		return
	_farewell(node, true)


## The goodbye at the gate: full (E at the gate: the family's lines as a conversation) or brief (walking up to the gate:
## one line as a subtitle). Either one resolves farewell_seen once.
func _farewell(node: Node3D, full: bool) -> void:
	if not _flag("farewell_seen"):
		_submit("farewell", [{"type": "flag", "flag": "farewell_seen"}, {"type": "choice", "key": "farewell", "value": "full" if full else "brief"}], false)
		events.append("farewell:" + ("full" if full else "brief"))
	if staging:
		staging.call("set_gate_open", true)
	if full:
		var steps: Array = []
		for row: Variant in _lines:
			var d: Dictionary = row
			if str(d.get("beat", "")) == "OPEN04" and str(d.get("condition", "")) == "first":
				steps.append(_step(d))
		_conversation("OPEN04:farewell", steps, node, ["ROLE_PARENT_B"])
	else:
		bark(line("OPEN04", "first"))


func _use_cargo(id: String) -> void:
	var c := _camp()
	var cargo: Dictionary = c.call("section", "cargo")
	if cargo.has(id):
		bark(state_line("OPEN12", "repeat"))
		return
	if not current("OPEN12"):
		_flash("A marked load: %s. Bartle will want it once the road is clear." % str(CARGO_LABEL.get(id, "cargo")), 3.0)
		return
	var r := _submit("cargo:" + id, [{"type": "set", "section": "cargo", "key": id,
		"value": {"state": "escrow", "label": str(CARGO_LABEL.get(id, "")), "beat": "OPEN12"}}], false)
	if not bool(r.get("ok", false)):
		return
	var qr := _qr()
	qr.call("notify", "collect", {"target": id, "object": id, "event_id": "cargo:" + id})
	if staging:
		staging.call("set_cargo_visible", id, false)
	var n := 0
	for k: String in CARGO_LABEL.keys():
		if (c.call("section", "cargo") as Dictionary).has(k):
			n += 1
	events.append("cargo:%s:%d" % [id, n])
	if n == 1:
		bark(line("OPEN12", "cargo:one"))
	elif n == 3:
		bark(line("OPEN12", "cargo:three"))


func _use_bed(node: Node3D) -> void:
	var r := _runner()
	if r == null:
		return
	if current("OPEN17"):
		if _flag("toast_seen"):
			r.call("open_prompt_for", "OPEN_INN_BED", "rest", node)
			return
		# canon: the bed first offers the brief acknowledgement, then rest
		_submit("toast-brief", [{"type": "flag", "flag": "toast_seen"}, {"type": "choice", "key": "toast_route", "value": "brief"}], false)
		events.append("toast:brief")
		var conv: Dictionary = r.call("prompt_conv", "OPEN17", "OPEN_INN_BED", ["OPEN_INN_BED"])
		var steps: Array = [_step(state_line("OPEN17", "offer")), _step(line("OPEN17", "toast")), _step(line("OPEN17", "toast:accept"))]
		steps.append_array(conv.get("steps", []) as Array)
		conv["steps"] = steps
		conv["node"] = node
		if bool(r.call("is_open")):
			r.call("close", true)
		r.call("start_conversation", conv)
		return
	if _flag("first_inn_rest"):
		bark(line("OPEN17", "repeat"))
	else:
		_flash("Not yet.", 2.0)


func _use_supper(node: Node3D) -> void:
	if current("OPEN17") and not _flag("toast_seen"):
		_submit("toast-full", [{"type": "flag", "flag": "toast_seen"}, {"type": "choice", "key": "toast_route", "value": "full"}], false)
		events.append("toast:full")
		_conversation("OPEN17:supper", [_step(line("OPEN17", "first")), _step(line("OPEN17", "toast")),
			_step(line("OPEN17", "toast:accept"))], node, ["NPC323"])
		return
	_flash("Supper is cleared away." if _flag("toast_seen") else "The table is set for later.", 2.0)


func _use_fire_clash() -> void:
	if clash_phase == "idle" and needs_camp_restart:
		needs_camp_restart = false
		_clash_start()
		return
	bark(state_line("OPEN08", "offer"))


# --- state, records, loads -------------------------------------------------------------------------------------------

func _on_profile(entered: bool) -> void:
	_clash_clear()
	clash_phase = "idle"
	needs_camp_restart = false
	_release_wagon()
	_segment_applied = ""
	if entered:
		for n: Node3D in _all_trees():
			_conceal(n)
	else:
		_reveal_all()
	_on_state()


func _on_loaded() -> void:
	events.append("loaded")
	if clash_phase != "idle" and clash_phase != "done":
		events.append("clash:reset_on_load")
	_clash_clear()
	clash_phase = "idle"
	needs_camp_restart = false
	if wagon_owned:
		_release_wagon()
	_segment_applied = ""
	_on_state()


func _on_state() -> void:
	_act_frame = -1
	if not is_inside_tree():
		return
	if not _active():
		return
	_refresh_kinds()
	if staging:
		staging.call("set_gate_open", _flag("farewell_seen") or _flag("home_departed"))
		staging.call("set_camp_damaged", _flag("MQ01_05_complete"))
		var cargo: Dictionary = (_camp().call("section", "cargo") as Dictionary)
		for id: String in CARGO_LABEL.keys():
			staging.call("set_cargo_visible", id, not cargo.has(id))
	if _flag(WORLD_TREE_REVEAL):
		_reveal_all()
	_apply_segment()


## Fire and supplies change meaning with the beat (OPEN06 choose, OPEN07 rest, OPEN09 interact). The objects inside the
## house take E only while their beat is on (PROVISIONAL: the spawn point is within 3 m of all three, and E there belongs
## to the family and the homestead gathering otherwise); the breakfast spot is not a canon interactable and has a
## PROVISIONAL 1.2 m range.
func _refresh_kinds() -> void:
	var pack := _use_node("OPEN_PACK")
	var shelf := _use_node("OPEN_KEEPSAKE_SHELF")
	var table := _use_node("OPEN_HOME_TABLE")
	if pack:
		pack.set("enabled", current("OPEN02"))
	if shelf:
		shelf.set("enabled", current("OPEN03") or ((_state().get("choices", {}) as Dictionary).has("OPEN03")))
	if table:
		table.set("enabled", current("OPEN01"))
		table.set("range_m", 1.2)
	var fire := _use_node("OPEN_CAMP_FIRE")
	var sup := _use_node("OPEN_CAMP_SUPPLIES")
	if fire:
		fire.set("kind", "choose" if current("OPEN06") else ("rest" if current("OPEN07") else "custom"))
	if sup:
		sup.set("kind", "choose" if current("OPEN06") else ("interact" if current("OPEN09") else "custom"))


func _apply_segment() -> void:
	var seg := "clash" if clash_phase in ACTIVE_PHASES else str(_state().get("time_segment", ""))
	if seg == _segment_applied or not MOODS.has(seg):
		return
	_segment_applied = seg
	var scene := get_tree().current_scene
	var dn: Node = scene.get("day_night") as Node if scene and scene.get("day_night") is Node else null
	if dn and dn.has_method("set_manual"):
		dn.call("set_manual", float(MOODS[seg]))


func _after_progress(rid: String) -> void:
	if rid == "OPEN05" and _active():
		_camp().call("critical_save", "OPEN05 inspection")   # canon: each inspection persists immediately


func _after_record(rid: String) -> void:
	if not _active():
		return
	events.append("done:" + rid)
	var st := _state()
	var choices: Dictionary = st.get("choices", {})
	match rid:
		"OPEN01":
			var branch := "brief" if _last_conv_key == "OPEN01:brief" else "breakfast"
			_submit("OPEN01", [{"type": "choice", "key": "dialogue_branch", "value": branch}], false)
		"OPEN04":
			if staging:
				staging.call("set_gate_open", true)
		"OPEN06":
			_meal(str(choices.get("OPEN06", "")))
		"OPEN07":
			_submit("OPEN07", [{"type": "flag", "flag": "evening_confirmed"}, {"type": "time", "segment": "evening"}], true)
			bark(line("OPEN07", "optional"))
		"OPEN08":
			pass
		"OPEN09":
			_submit("OPEN09", [{"type": "flag", "flag": "dawn_inspected"}, {"type": "flag", "flag": "pack_recovered"}], false)
		"OPEN10":
			_submit("OPEN10", [{"type": "flag", "flag": "bartle_offer_accepted"}], false)
		"OPEN11":
			bark(line("OPEN11", "approach_safe"))
		"OPEN13":
			var cmds: Array = []
			for id: String in CARGO_LABEL.keys():
				cmds.append({"type": "set", "section": "cargo", "key": id, "value": {"state": "loaded", "label": str(CARGO_LABEL[id]), "beat": "OPEN13"}})
			cmds.append({"type": "set", "section": "cargo", "key": "load_order", "value": str(choices.get("OPEN13", ""))})
			_submit("OPEN13", cmds, true)   # canon: all loads are marked aboard atomically
		"OPEN14":
			_release_wagon()
		"OPEN15":
			_submit("OPEN15", [{"type": "choice", "key": "arrival_cursor", "value": "canopy"}, {"type": "time", "segment": "town_evening"},
				{"type": "site", "site": "SITE_OPEN_TOWN"}], false)
			_arrival_t = 0.0
		"OPEN16":
			_flash("Bartle points you across the yard to Dena's inn.", 3.0)
		"OPEN17":
			_morning()


## OPEN06: one meal is actually eaten (supplied stew, a cooked REC_MEAL_01 at the hearth) or the bound camp cache is
## used (no item, no XP, no buff). The route the choice names falls back to the cache when its food is not there.
func _meal(option: String) -> void:
	var st := _state()
	if (st.get("choices", {}) as Dictionary).has("meal_route"):
		return
	var c := _camp()
	var eco := get_node_or_null(^"/root/Economy")
	var uid := str(c.call("character_uid"))
	var route := option if option != "" else "cache"
	if route == "cooked":
		var made: Dictionary = CraftingStation.craft("REC_MEAL_01", "OPEN06-meal-" + str(c.call("run_id")), 1, "hearth")
		if not bool(made.get("ok", false)):
			route = "supplied"
	if route == "supplied" or route == "cooked":
		if eco == null or int(eco.call("count_item", "M_COOKING_01", uid)) < 1 or not bool(eco.call("take_items", "M_COOKING_01", 1, uid)):
			route = "cache"
	events.append("meal:" + route)
	_submit("OPEN06-meal", [{"type": "choice", "key": "meal_route", "value": route},
		{"type": "choice", "key": "meal_receipt", "value": str(c.call("receipt_key", "OPEN06:meal"))}], true)


## OPEN17 done: the ordinary town morning (rest restores health; cooldown deadlines and rewards untouched), MQ03
## offered (flag), a critical checkpoint.
func _morning() -> void:
	var cmb := _combat()
	if cmb and cmb.has_method("campaign_heal"):
		cmb.call("campaign_heal", float(cmb.get("max_hp")))
	_submit("OPEN17-morning", [{"type": "time", "segment": "town_morning"}, {"type": "site", "site": "SITE_OPEN_INN"},
		{"type": "flag", "flag": "mq03_offered"}], true)
	bark(line("OPEN17", "rest"))
	bark(line("OPEN17", "morning"))
	_fade()


func _fade() -> void:
	var hud := _hud()
	if hud == null or not hud.has_method("set_fade"):
		return
	var tw := create_tween()
	tw.tween_method(func(a: float) -> void: hud.call("set_fade", a, ""), 0.0, 1.0, FADE_S)
	tw.tween_method(func(a: float) -> void: hud.call("set_fade", a, ""), 1.0, 0.0, FADE_S)


# --- per frame -----------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	if not _active():
		return
	_tick_barks(delta)
	_hook_combat()
	var p := _player()
	if p == null:
		return
	var dt := delta * time_scale
	_tick_gate(p)
	_tick_clash(p, dt)
	_tick_wagon(p)
	if _arrival_t >= 0.0:
		_tick_arrival(delta)


func _tick_barks(delta: float) -> void:
	_bark_t -= delta
	if _bark_t > 0.0 or _barks.is_empty():
		return
	_flash(_barks.pop_front(), 3.2)
	_bark_t = 3.4


func _hook_combat() -> void:
	var cmb := _combat()
	if cmb == null or cmb == _combat_hooked or not cmb.has_signal("knocked_out"):
		return
	_combat_hooked = cmb
	cmb.connect("knocked_out", _on_knocked_out)


func _tick_gate(p: CharacterBody3D) -> void:
	if staging == null or _flag("home_departed"):
		return
	var gate: Vector3 = (staging.get("spots") as Dictionary).get("OPEN_HOME_GATE", Vector3.INF)
	var d := RouteFollower._flat(p.global_position, gate)
	if current("OPEN04"):
		if not _flag("farewell_seen") and d <= GATE_FAREWELL_M:
			_farewell(null, false)   # crossing without the full goodbye: the short farewell
	elif d <= GATE_EARLY_M and not _early_warned:
		_early_warned = true
		_flash("Ready to leave? Finish packing and choose a keepsake first.", 3.0)
	elif d > GATE_EARLY_M * 3.0:
		_early_warned = false


func _tick_arrival(delta: float) -> void:
	var before := _arrival_t
	_arrival_t += delta
	if before < 3.0 and _arrival_t >= 3.0:   # canon: three seconds of canopy first
		_flash("Old Crown Ford", 3.0)
		bark(line("OPEN15", "first"))
		for row: Variant in _lines:
			var d: Dictionary = row
			if str(d.get("beat", "")) == "OPEN15" and str(d.get("speaker", "")) == "NPC001":
				bark(d)
	if _arrival_t >= 7.0:   # then the market layer over the next four (no market audio asset yet: see the C1 report)
		_arrival_t = -1.0
		_submit("OPEN15-market", [{"type": "choice", "key": "arrival_cursor", "value": "market"}], false)


# --- the clash -----------------------------------------------------------------------------------------------------

func _set_phase(ph: String) -> void:
	if ph == clash_phase:
		return
	clash_phase = ph
	events.append("clash:phase:" + ph)
	clash_phase_changed.emit(ph)
	_apply_segment()


func _calm() -> bool:
	var hud := _hud()
	if hud and hud.has_method("is_menu_open") and bool(hud.call("is_menu_open")):
		return false
	var r := get_tree().root.get_node_or_null(^"DialogueRunner")
	if r and bool(r.call("is_open")):
		return false
	var cmb := _combat()
	return cmb == null or not cmb.has_method("is_alive") or bool(cmb.call("is_alive"))


func _tick_clash(p: CharacterBody3D, dt: float) -> void:
	if not current("OPEN08"):
		if clash_phase in ACTIVE_PHASES or clash_phase == "quiet":
			_clash_clear()
			_set_phase("idle")
		return
	var fire: Variant = canon_pos("OPEN_CAMP_FIRE")
	match clash_phase:
		"idle":
			if needs_camp_restart or not (fire is Vector3):
				return
			if RouteFollower._flat(p.global_position, fire as Vector3) <= CAMP_NEAR_M:
				clash_t = 0.0
				_set_phase("quiet")
		"quiet":
			clash_t += dt
			if clash_t >= QUIET_S and _calm():   # canon: menus defer the start; no warning behind a menu or a conversation
				_clash_start()
		"warning", "passes", "await_shelter", "final_hold":
			_clash_step(p, dt)


func _clash_start() -> void:
	var enc: Dictionary = (_camp().call("section", "encounter") as Dictionary).get(CLASH, {}) if (_camp().call("section", "encounter") as Dictionary).get(CLASH) is Dictionary else {}
	clash_attempt = maxi(int(enc.get("attempt_id", 0)), clash_attempt) + 1
	_clash_clear()
	clash_t = 0.0
	hold_t = 0.0
	debris_hits = 0
	_last_debris_hit_t = -100.0
	impacts = {"A": {"warned": false, "hit": false}, "B": {"warned": false, "hit": false}, "C": {"warned": false, "hit": false}}
	_submit("clash-start", [{"type": "set", "section": "encounter", "key": CLASH,
		"value": {"phase": "warning", "attempt_id": clash_attempt, "final_shelter_hold": false}}], false)
	events.append("clash:start:%d" % clash_attempt)
	_set_phase("warning")
	_spawn_creatures()
	_flash("The canopy shudders. Something enormous is moving overhead.", 3.0)


func _clash_step(p: CharacterBody3D, dt: float) -> void:
	clash_t += dt
	for k: String in ["A", "B", "C"]:
		var im: Dictionary = impacts[k]
		if not bool(im["warned"]) and clash_t >= float(WARN_AT[k]):
			im["warned"] = true
			_warn(k)
		if not bool(im["hit"]) and clash_t >= float(HIT_AT[k]):
			im["hit"] = true
			_impact(k, p)
	if clash_phase == "warning" and clash_t >= float(HIT_AT["A"]):
		_set_phase("passes")
	if clash_phase == "passes" and clash_t >= AWAIT_AT:
		_set_phase("await_shelter")
		_submit("clash-await", [{"type": "set", "section": "encounter", "key": CLASH,
			"value": {"phase": "await_shelter", "attempt_id": clash_attempt, "final_shelter_hold": false}}], false)
		bark(state_line("OPEN08", "offer"))
	_move_creatures()
	if clash_phase != "await_shelter" and clash_phase != "final_hold":
		return
	var inside := staging != null and bool(staging.call("in_safe_box", p.global_position))
	if inside:
		if clash_phase != "final_hold":
			hold_t = 0.0
			_set_phase("final_hold")
			_final_impact()
		hold_t += dt
		if hold_t >= HOLD_S:
			_clash_success()
	elif clash_phase == "final_hold":
		hold_t = 0.0   # leaving resets the four-second hold only
		_set_phase("await_shelter")


func debris_position(k: String) -> Vector3:
	if not _debris_pos.has(k):
		var v: Variant = _ground_at("OPEN_DEBRIS_" + k)
		_debris_pos[k] = v if v is Vector3 else Vector3.ZERO
	return _debris_pos[k]


func _warn(k: String) -> void:
	var at := debris_position(k)
	var root := Node3D.new()
	root.name = "DebrisWarning_" + k
	add_child(root)
	_clash_nodes.append(root)
	root.global_position = at
	var ring := MeshInstance3D.new()
	ring.name = "Footprint"
	var tm := TorusMesh.new()
	tm.inner_radius = FOOTPRINT_R - 0.15
	tm.outer_radius = FOOTPRINT_R
	ring.mesh = tm
	var rmat := StandardMaterial3D.new()
	rmat.albedo_color = Color(1.0, 0.45, 0.1)
	rmat.emission_enabled = true
	rmat.emission = Color(1.0, 0.45, 0.1)
	rmat.emission_energy_multiplier = 2.0
	ring.material_override = rmat
	ring.position = Vector3(0, 0.08, 0)
	root.add_child(ring)
	# the non-colour cue: a cross of bars inside the ring and a pulsing "!" marker
	for a: float in [0.0, PI * 0.5]:
		var bar := MeshInstance3D.new()
		var bm := BoxMesh.new()
		bm.size = Vector3(FOOTPRINT_R * 1.7, 0.03, 0.12)
		bar.mesh = bm
		bar.material_override = rmat
		bar.position = Vector3(0, 0.06, 0)
		bar.rotation.y = a + PI * 0.25
		root.add_child(bar)
	var mark := Label3D.new()
	mark.text = "!"
	mark.font_size = 160
	mark.pixel_size = 0.01
	mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	mark.modulate = Color(1.0, 0.9, 0.3)
	mark.outline_size = 16
	mark.position = Vector3(0, 2.2, 0)
	root.add_child(mark)
	var tw := root.create_tween().set_loops(5)
	tw.tween_property(ring, "scale", Vector3(1.15, 1.0, 1.15), 0.2)
	tw.tween_property(ring, "scale", Vector3.ONE, 0.2)
	# the falling branch lands exactly at the hit
	var branch := MeshInstance3D.new()
	branch.name = "FallingBranch"
	var cm := CylinderMesh.new()
	cm.top_radius = 0.15
	cm.bottom_radius = 0.25
	cm.height = 3.0
	branch.mesh = cm
	var bmat := StandardMaterial3D.new()
	bmat.albedo_color = Color(0.32, 0.24, 0.17)
	branch.material_override = bmat
	branch.position = Vector3(0, 30.0, 0)
	branch.rotation = Vector3(0.4, 0.0, 0.9)
	root.add_child(branch)
	var fall := root.create_tween()
	fall.tween_property(branch, "position", Vector3(0, 0.3, 0), (float(HIT_AT[k]) - float(WARN_AT[k])) / maxf(time_scale, 0.01)).set_ease(Tween.EASE_IN).set_trans(Tween.TRANS_QUAD)
	_sound(at, SFX_WARN, 1.6)
	events.append("debris:%s:warn" % k)


func _impact(k: String, p: CharacterBody3D) -> void:
	var at := debris_position(k)
	var w := get_node_or_null(NodePath("DebrisWarning_" + k)) as Node3D
	if w:
		for c: Node in w.get_children():
			if c is Label3D or (c is MeshInstance3D and c.name != "FallingBranch"):
				c.queue_free()
	_sound(at, SFX_IMPACT, 0.8)
	var flat := RouteFollower._flat(p.global_position, at)
	var hit := false
	if flat <= FOOTPRINT_R + BODY_R and absf(p.global_position.y - at.y) < 3.0 and clash_t - _last_debris_hit_t >= HIT_INTERVAL_S:
		var cmb := _combat()
		if cmb and cmb.has_method("take_hit"):
			var mx := float(cmb.get("max_hp"))
			var away := (p.global_position - at)
			away.y = 0.0
			cmb.call("take_hit", {"amount": mx * HIT_FRACTION, "kind": "debris", "dir": away.normalized() if away.length() > 0.01 else Vector3.ZERO, "knockback": 0.0, "stagger": 0.0})
			debris_hits += 1
			_last_debris_hit_t = clash_t
			hit = true
	events.append("debris:%s:%s" % [k, "hit" if hit else "miss"])


func _final_impact() -> void:
	var v: Variant = _ground_at("OPEN_FINAL_IMPACT")
	if not (v is Vector3):
		return
	_sound(v as Vector3, SFX_IMPACT, 0.6)
	events.append("final_impact")   # visual only: outside the shelter and the corridor, no damage


func _sound(at: Vector3, path: String, pitch: float) -> void:
	if not ResourceLoader.exists(path):
		return
	var s := AudioStreamPlayer3D.new()
	s.stream = load(path) as AudioStream
	s.pitch_scale = pitch
	s.unit_size = 12.0
	add_child(s)
	_clash_nodes.append(s)
	s.global_position = at
	s.play()


func _clash_success() -> void:
	_set_phase("done")
	events.append("clash:success:%d" % clash_attempt)
	var qr := _qr()
	qr.call("notify", "survive", {"target": "OPEN_CLASH_SAFE", "encounter": CLASH, "event_id": "clash:%d" % clash_attempt})
	_submit("clash-done", [{"type": "set", "section": "encounter", "key": CLASH,
		"value": {"phase": "done", "attempt_id": clash_attempt, "final_shelter_hold": true}},
		{"type": "time", "segment": "dawn"}, {"type": "site", "site": "SITE_OPEN_CAMP"}], true)
	_clash_clear()
	_fade()
	bark(state_line("OPEN08", "repeat"))


func _on_knocked_out() -> void:
	if not (clash_phase in ACTIVE_PHASES or clash_phase == "quiet"):
		return
	events.append("clash:defeated:%d" % clash_attempt)
	_clash_clear()
	_set_phase("idle")
	needs_camp_restart = true   # canon: death restarts the encounter at the warning after an explicit camp interaction
	_submit("clash-reset", [{"type": "set", "section": "encounter", "key": CLASH,
		"value": {"phase": "reset", "attempt_id": clash_attempt, "final_shelter_hold": false}}], false)


func _clash_clear() -> void:
	for n: Node in _clash_nodes:
		if is_instance_valid(n):
			n.queue_free()
	_clash_nodes.clear()
	for k: Variant in _creatures.keys():
		var c := _creatures[k] as Node
		if c != null and is_instance_valid(c):
			c.queue_free()
	_creatures.clear()
	hold_t = 0.0


func active_hit_volumes() -> int:
	var n := 0
	for c: Node in _clash_nodes:
		if is_instance_valid(c) and c.name.begins_with("DebrisWarning_") and c.get_node_or_null(^"Footprint") != null:
			n += 1
	return n


## Stand-in copies of the dragon and the demon (asset_bindings; never the maker's sources): visual only, no collision,
## never in combat_target; scaled to a readable size above the canopy.
func _spawn_creatures() -> void:
	var fire: Variant = canon_pos("OPEN_CAMP_FIRE")
	if not (fire is Vector3):
		return
	for role: String in ["OPEN_ASSET_DRAGON", "OPEN_ASSET_DEMON"]:
		var a := StandIn.create(role)
		if a == null:
			events.append("creature_missing:" + role)
			continue
		add_child(a)
		_clash_nodes.append(a)
		var box := _aabb(a)
		var size := maxf(maxf(box.size.x, box.size.z), box.size.y)
		var s := 16.0 / size if size > 0.01 else 1.0
		a.scale = Vector3.ONE * s
		for lb: Node in a.find_children("*", "Label3D", true, false):
			(lb as Label3D).scale = Vector3.ONE / s   # keep the STAND-IN label readable, not sky-sized
		_creatures[role] = a
		events.append("creature:" + role)
	_move_creatures()


func _aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		var bb := n.global_transform.affine_inverse() * m.global_transform * m.mesh.get_aabb()
		box = bb if first else box.merge(bb)
		first = false
	return box


func _move_creatures() -> void:
	var fire: Variant = canon_pos("OPEN_CAMP_FIRE")
	if not (fire is Vector3) or _creatures.is_empty():
		return
	var c: Vector3 = fire
	var meet := c + Vector3(-14.0, 34.0, 18.0)   # over the debris side, away from the shelter corridor
	var t := clash_t
	for role: Variant in _creatures.keys():
		var a := _creatures[role] as Node3D
		if a == null or not is_instance_valid(a):
			continue
		var dragon := str(role) == "OPEN_ASSET_DRAGON"
		var from := c + (Vector3(-140.0, 70.0, -50.0) if dragon else Vector3(140.0, 60.0, 70.0))
		var out := c + (Vector3(-60.0, 120.0, 160.0) if dragon else Vector3(170.0, 90.0, -40.0))
		var side := Vector3(-7.0, 2.0, 0.0) if dragon else Vector3(7.0, -2.0, 0.0)
		var pos: Vector3
		if t < 5.0:
			pos = from.lerp(meet + side, clampf(t / 5.0, 0.0, 1.0))
		elif t < 15.0:
			var w := (t - 5.0) * 1.3
			var recoil := 3.0 * sin(w * 2.0) if dragon else -3.0 * sin(w * 2.0 + 0.6)
			pos = meet + side + Vector3(recoil, 2.0 * sin(w), 2.5 * cos(w * 0.7))
		else:
			pos = (meet + side).lerp(out, clampf((t - 15.0) / 6.0, 0.0, 1.0))
		var prev := a.global_position
		a.global_position = pos
		var mv := pos - prev
		if mv.length() > 0.01:
			a.rotation.y = atan2(mv.x, mv.z)
		a.visible = t < 22.0


# --- the wagon -----------------------------------------------------------------------------------------------------

func _bay_pos(id: String) -> Vector3:
	var v: Variant = _ground_at(id)
	return v if v is Vector3 else Vector3.ZERO


func _wagon_actor() -> Node3D:
	var sp := spawner()
	return sp.call("escort_actor", WAGON) as Node3D if sp and sp.has_method("escort_actor") else null


func _wagon_follower() -> Node:
	var a := _wagon_actor()
	return a.get_node_or_null(^"Route") if a else null


func _take_wagon() -> void:
	var a := _wagon_actor()
	var f := _wagon_follower()
	if a == null or f == null:
		return
	a.set_meta(&"director_owned", true)
	var sp := spawner()
	if sp != null and sp.has_method("yield_escort"):   # the spawner must not run its own single-leg escort of this record
		sp.call("yield_escort", "OPEN14")
	wagon_owned = true
	wagon_leg = clampi(int((_camp().call("section", "wagon") as Dictionary).get("leg", 0)), 0, 2)
	a.visible = true
	a.global_position = _bay_pos(BAYS[wagon_leg])
	if not f.is_connected("blocked", _on_wagon_blocked):
		f.connect("blocked", _on_wagon_blocked)
	events.append("wagon:take:%d" % wagon_leg)
	if wagon_leg < 2:
		_start_leg()


func _start_leg() -> void:
	var a := _wagon_actor()
	var f := _wagon_follower()
	if a == null or f == null or wagon_leg >= 2:
		return
	var path := RouteFollower.path_between(a.global_position, _bay_pos(BAYS[wagon_leg + 1]))
	f.set("wait_for", _player())
	f.set("wait_m", WAGON_WAIT_M)
	f.set("resume_m", WAGON_RESUME_M)
	f.set("blocked_s", WAGON_BLOCKED_S)
	f.call("follow", path, WAGON_SPEED * time_scale)
	wagon_moving_leg = wagon_leg
	bark(line("OPEN14", "leg_a" if wagon_leg == 0 else "leg_b"))
	events.append("wagon:start:%d" % wagon_leg)


func _release_wagon() -> void:
	var a := _wagon_actor()
	var f := _wagon_follower()
	if f:
		f.call("stop")
		f.set("wait_for", null)
		if f.is_connected("blocked", _on_wagon_blocked):
			f.disconnect("blocked", _on_wagon_blocked)
	if a and a.has_meta(&"director_owned"):
		a.remove_meta(&"director_owned")
	wagon_owned = false
	wagon_moving_leg = -1
	regroup_pending = false
	_regroup_enable(false)


func _tick_wagon(p: CharacterBody3D) -> void:
	if not current("OPEN14"):
		if wagon_owned:
			_release_wagon()
		return
	if not wagon_owned:
		_take_wagon()
		return
	var a := _wagon_actor()
	if a == null:
		return
	_place_riders(a)
	if wagon_leg >= 2:
		return
	if regroup_pending:
		_try_regroup(p)
	var dest := _bay_pos(BAYS[wagon_leg + 1])
	if RouteFollower._flat(a.global_position, dest) <= BAY_REACH_M and RouteFollower._flat(p.global_position, a.global_position) <= WAGON_WAIT_M:
		_commit_leg()


func _place_riders(a: Node3D) -> void:
	var sp := spawner()
	if sp == null:
		return
	if sp.has_method("place_helpers"):
		sp.call("place_helpers", WAGON)   # the pack animal behind the wagon (B3's helper placement)
	var bartle := sp.call("npc", "NPC001") as Node3D if sp.has_method("npc") else null
	if bartle == null:
		return
	var fwd := Vector3(sin(a.rotation.y), 0.0, cos(a.rotation.y))
	var right := Vector3(fwd.z, 0.0, -fwd.x)
	var at := a.global_position - fwd * 1.5 + right * 1.4
	at.y = RouteFollower.ground_y(self, at.x, at.z, a.global_position.y)
	bartle.global_position = at
	bartle.rotation.y = a.rotation.y


func _commit_leg() -> void:
	wagon_leg += 1
	var bay := BAYS[wagon_leg]
	_submit("wagon-leg-%d" % wagon_leg, [{"type": "set", "section": "wagon", "key": "leg", "value": wagon_leg},
		{"type": "set", "section": "wagon", "key": "safe_bay_id", "value": bay}], true)
	events.append("wagon:leg:%d" % wagon_leg)
	wagon_leg_committed.emit(wagon_leg)
	regroup_pending = false
	_regroup_enable(false)
	if wagon_leg >= 2:
		var f := _wagon_follower()
		if f:
			f.call("stop")
		_qr().call("notify", "escort", {"target": WAGON, "site": "OPEN_WAGON_BAY_B", "event_id": "wagon:legs:" + str(_camp().call("run_id"))})
	else:
		_start_leg()


func _on_wagon_blocked() -> void:
	if not wagon_owned or wagon_leg >= 2:
		return
	events.append("wagon:blocked")
	_flash("The wagon is stuck. Press E at the wagon to regroup it.", 3.0)
	_regroup_enable(true)


func _regroup_enable(on: bool) -> void:
	if on and _regroup_use == null:
		var a := _wagon_actor()
		if a == null:
			return
		_regroup_use = Interaction.Interactable.new("OPEN_WAGON_REGROUP", "custom", "Regroup wagon")
		_regroup_use.set("on_use", func(pl: Node3D) -> void: use("OPEN_WAGON_REGROUP", pl))
		_regroup_use.position = Vector3(0, 1.0, 0)
		a.add_child(_regroup_use)
	if _regroup_use != null:
		_regroup_use.set("enabled", on)


func request_regroup() -> void:
	if wagon_owned and wagon_leg < 2:
		regroup_pending = true
		events.append("wagon:regroup_requested")


## Canon: reposition to the last reached safe bay only while it is off camera, out of combat and not occupied.
func _try_regroup(p: CharacterBody3D) -> void:
	var bay := _bay_pos(BAYS[wagon_leg])
	var cam := get_viewport().get_camera_3d() if get_viewport() else null
	if cam != null and cam.is_position_in_frustum(bay) and cam.global_position.distance_to(bay) < 200.0:
		return
	var cmb := _combat()
	if cmb and cmb.has_method("seconds_since_combat") and float(cmb.call("seconds_since_combat")) < 5.0:
		return
	if RouteFollower._flat(p.global_position, bay) < 4.0:
		return
	var a := _wagon_actor()
	if a == null:
		return
	a.global_position = bay
	regroup_pending = false
	_regroup_enable(false)
	events.append("wagon:regrouped:%d" % wagon_leg)
	_start_leg()


# --- the World Tree hide -------------------------------------------------------------------------------------------

func _is_tree(n: Node) -> bool:
	if not (n is Node3D) or not String(n.name).begins_with("world_tree"):
		return false
	var s := n.get_script() as Script
	return s != null and s.resource_path == WORLD_TREE_SCRIPT


func _all_trees() -> Array[Node3D]:
	var out: Array[Node3D] = []
	for n: Node in get_tree().root.find_children("world_tree*", "Node3D", true, false):
		if _is_tree(n):
			out.append(n as Node3D)
	return out


func _on_node_added(n: Node) -> void:
	if _is_tree(n) and _active() and not _flag(WORLD_TREE_REVEAL):
		_conceal(n as Node3D)


## Before its _ready (node_added fires on entering the tree): no islands, no flora, no walking collision; hidden.
func _conceal(n: Node3D) -> void:
	if n.has_meta(&"campaign_concealed") or n.has_meta(&"campaign_revealed"):
		return
	n.set_meta(&"campaign_concealed", true)
	if not n.is_node_ready():
		n.set_meta(&"no_islands", true)
		n.set_meta(&"no_flora", true)
		n.set("walking_collision_enabled", false)
	n.visible = false
	n.process_mode = Node.PROCESS_MODE_DISABLED
	concealed.append(n)
	events.append("world_tree:concealed")


## MQ07_05 (or leaving the adventure): a full World Tree takes the concealed holder's place.
func _reveal_all() -> void:
	for n: Node3D in concealed:
		if not is_instance_valid(n):
			continue
		var par := n.get_parent()
		var xf := n.global_transform
		var nm := n.name
		var ps := load(WORLD_TREE_SCENE) as PackedScene
		if par == null or ps == null:
			n.visible = true
			continue
		par.remove_child(n)
		n.queue_free()
		var full := ps.instantiate() as Node3D
		full.name = nm
		full.set_meta(&"campaign_revealed", true)
		par.add_child(full)
		full.global_transform = xf
		events.append("world_tree:revealed")
	concealed.clear()


## World Tree prop nodes that are visible in the tree right now (tests read it).
func visible_world_trees() -> int:
	var n := 0
	for t: Node in get_tree().root.find_children("WorldTree", "", true, false):
		if t is Node3D and (t as Node3D).is_visible_in_tree():
			n += 1
	return n
