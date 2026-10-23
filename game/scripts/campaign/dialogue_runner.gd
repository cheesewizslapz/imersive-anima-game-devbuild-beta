extends Node
## DialogueRunner (build-1-40 B2, 2026-10-20, PROVISIONAL). The campaign's conversations: who says what when the
## player talks to a story NPC, uses a quest object or makes one of the opening choices, shown in a non-pausing
## conversation widget (scripts/hud/widgets/dialogue_panel.gd, scenes/hud/dialogue_panel.tscn).
## /root/DialogueRunner: an autoload since build-1-40 C0 (registered last, after HudService, so the panel gets the HUD
## theme); Interaction.runner() still makes one on first use where no autoload exists. It keeps NO story state of its own:
##   - delivered-line cursors live in the Campaign state section "dialogue_cursors" (key -> {line, done, branch}),
##     written through Campaign.submit (save false; the next critical save carries them)
##   - choices go through QuestRunner.notify("choose", ...) (stored as Campaign choices[<record>]) or, for a choice no
##     record owns (OPEN16 clash), a Campaign "choice" command
##   - talk completion goes through QuestRunner.notify("talk", ...); delivery through notify("deliver", ...)
## so a checkpoint load rolls conversations back with the rest of the story, and a repeat grants nothing.
## Canon sources (res://data/canon, read-only): opening_build_dialogue (OPEN01-17 lines by beat and condition),
## opening_dialogue_states (offer / repeat / resume / interrupted per beat), main_conversations (DIA_MQ##),
## side_conversations (DIA_S##); names from npcs, opening_family_cast and opening_family_roles.
## Canon rules kept: a subtitle alone never completes a beat, spends an item or grants XP (the world action or the end
## of the exchange does, through QuestRunner); an interrupted exchange keeps its cursor and resumes at the next
## undelivered line after the short "resume" acknowledgement; unrelated offers wait during an urgent beat.

signal conversation_started(key: String, speaker: String)
signal line_shown(step: Dictionary)
signal choices_shown(step: Dictionary)
signal conversation_ended(key: String, completed: bool)

const Interaction := preload("res://scripts/campaign/interaction.gd")
const SRC_OPEN := "res://data/canon/opening_build_dialogue.json"
const SRC_STATES := "res://data/canon/opening_dialogue_states.json"
const SRC_MAIN := "res://data/canon/main_conversations.json"
const SRC_SIDE := "res://data/canon/side_conversations.json"
const SRC_NPCS := "res://data/canon/npcs.json"
const SRC_CAST := "res://data/canon/opening_family_cast.json"
const SRC_ROLES := "res://data/canon/opening_family_roles.json"
const PANEL_SCENE := "res://scenes/hud/dialogue_panel.tscn"
const CURSORS := "dialogue_cursors"
const DEFAULT_ORIGIN := "ORIGIN_HUMAN"
## A conversation pauses when the player walks this far past the speaker's range.
const LEAVE_EXTRA_M := 3.0
const HINT_POLL_S := 0.1
## PROVISIONAL: the last-resort line for a story NPC with nothing authored for this moment.
const FALLBACK_LINE := "Safe travels."
## The opening choice prompts (record id -> prompt). Option keys are canon (the stage scripts' objective options and
## the opening_build_dialogue conditions); the button labels are PROVISIONAL authored text.
const PROMPTS := {
	"OPEN03": {"title": "Choose a keepsake to carry.", "speaker": "ROLE_SISTER", "beat": "OPEN03", "prefix": "keepsake:",
		"options": [["letter", "The folded letter"], ["tool", "The small tool"], ["token", "The family token"],
			["none", "Nothing. Leave room for something found"]]},
	"OPEN06": {"title": "Choose the evening meal.", "speaker": "JOURNAL", "beat": "OPEN06", "prefix": "meal:",
		"options": [["supplied", "Eat the food from home"], ["cooked", "Cook something over the fire"], ["cache", "Open the camp cache"]]},
	"OPEN07": {"title": "Settle in by the fire?", "speaker": "JOURNAL", "beat": "OPEN07", "rest": true, "after": ["optional"],
		"options": [["rest", "Rest by the fire"], ["later", "Not yet"]]},
	"OPEN13": {"title": "Which load goes on first?", "speaker": "NPC001", "beat": "OPEN13", "prefix": "load:",
		"options": [["lamps", "Lamps first"], ["food", "Food first"], ["fittings", "Fittings first"]]},
	"OPEN16": {"title": "Tell them what happened above the camp?", "speaker": "NPC004", "beat": "OPEN16", "prefix": "clash:",
		"choice_key": "OPEN16_clash", "after_talk": "NPC004", "options": [["describe", "Describe the two creatures"], ["brief", "Keep it brief"]]},
	"OPEN17": {"title": "Take the bed upstairs?", "speaker": "NPC323", "beat": "OPEN17", "rest": true, "before": ["bed"],
		"after": ["rest", "morning"], "options": [["rest", "Sleep until morning"], ["later", "Not yet"]]},
}

var lines_by_beat: Dictionary = {}   ## beat -> Array of opening_build_dialogue rows (canon order)
var states: Dictionary = {}          ## beat -> state -> opening_dialogue_states row
var main_convs: Dictionary = {}      ## quest -> main_conversations row
var side_convs: Dictionary = {}      ## quest -> side_conversations row
var npc_rows: Dictionary = {}        ## NPC id -> npcs row
var family: Dictionary = {}          ## origin -> role -> opening_family_cast row
var family_roles: Dictionary = {}    ## ROLE_* -> opening_family_roles row
var loaded: bool = false
var last_error: String = ""

## The open conversation ({} when none): key, record, speakers, node, steps, i, finish, target, prompt.
var conv: Dictionary = {}
var panel: Control = null
var _layer: CanvasLayer = null
var _hint_t: float = 0.0
var _hint: String = ""
var _seq: int = 0


func _ready() -> void:
	add_to_group(Interaction.GROUP)
	load_data()
	_ensure_panel()
	var qr := _qr()
	if qr and qr.has_signal("quest_completed") and not qr.is_connected("quest_completed", _on_quest_completed):
		qr.connect("quest_completed", _on_quest_completed)


## A quest that ends without a conversation (an object, a rest, a fight) still offers its reward choice: at once, or as
## soon as the conversation on screen ends.
var _reward_queue: Array[String] = []


func _on_quest_completed(q: String) -> void:
	if not _reward_queue.has(q):
		_reward_queue.append(q)
	await get_tree().process_frame
	_offer_queued_reward()


func _offer_queued_reward() -> void:
	if is_open() or not _active():
		return
	while not _reward_queue.is_empty():
		var q: String = _reward_queue.pop_front()
		var rw := _reward_steps([], q)
		if not rw.is_empty():
			_start({"key": "", "record": "", "speakers": ["JOURNAL"], "steps": rw, "i": 0, "finish": "", "target": "JOURNAL"})
			return


func _exit_tree() -> void:
	if Interaction._pending_runner == self:
		Interaction._pending_runner = null


# --- data ----------------------------------------------------------------------------------------------------------

func load_data() -> void:
	if loaded:
		return
	loaded = true
	for row: Variant in _rows(SRC_OPEN):
		var d: Dictionary = row
		var b := str(d.get("beat", ""))
		if not lines_by_beat.has(b):
			lines_by_beat[b] = []
		(lines_by_beat[b] as Array).append(d)
	for row: Variant in _rows(SRC_STATES):
		var d: Dictionary = row
		var b := str(d.get("beat", ""))
		if not states.has(b):
			states[b] = {}
		(states[b] as Dictionary)[str(d.get("state", ""))] = d
	for row: Variant in _rows(SRC_MAIN):
		main_convs[str((row as Dictionary).get("quest", ""))] = row
	for row: Variant in _rows(SRC_SIDE):
		side_convs[str((row as Dictionary).get("quest", ""))] = row
	for row: Variant in _rows(SRC_NPCS):
		npc_rows[str((row as Dictionary).get("id", ""))] = row
	for row: Variant in _rows(SRC_CAST):
		var d: Dictionary = row
		var o := str(d.get("origin", ""))
		if not family.has(o):
			family[o] = {}
		(family[o] as Dictionary)[str(d.get("role", ""))] = d
	for row: Variant in _rows(SRC_ROLES):
		family_roles[str((row as Dictionary).get("id", ""))] = row


func _rows(path: String) -> Array:
	if not FileAccess.file_exists(path):
		last_error = "missing " + path
		return []
	var parsed: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if parsed is Array:
		return parsed
	if parsed is Dictionary and (parsed as Dictionary).get("records") is Array:
		return (parsed as Dictionary)["records"]
	last_error = "unreadable " + path
	return []


## An autoload by name, also while this node is not in the tree yet (made by Interaction.runner, added deferred).
func _root_node(n: String) -> Node:
	var ml := Engine.get_main_loop() as SceneTree
	return ml.root.get_node_or_null(NodePath(n)) if ml != null else null


func _camp() -> Node:
	return _root_node("Campaign")


func _qr() -> Node:
	return _root_node("QuestRunner")


func _active() -> bool:
	var c := _camp()
	return c != null and bool(c.call("is_active"))


func _origin() -> String:
	var c := _camp()
	var o := str((c.get("state") as Dictionary).get("origin", "")) if c else ""
	return o if family.has(o) else DEFAULT_ORIGIN


## The display name of a speaker id: PLAYER (the character's name), JOURNAL, a ROLE_* (the origin's family cast) or
## an NPC### (canon npcs).
func speaker_name(id: String) -> String:
	load_data()
	if id == "PLAYER":
		var ros := _root_node("CharacterRoster")
		if ros and ros.has_method("active"):
			var rec: Dictionary = ros.call("active")
			if str(rec.get("name", "")) != "":
				return str(rec["name"])
		return "You"
	if id == "JOURNAL":
		return "Journal"
	if id.begins_with("ROLE_"):
		var row: Dictionary = (family.get(_origin(), {}) as Dictionary).get(id, {})
		if row.is_empty():
			row = (family.get(DEFAULT_ORIGIN, {}) as Dictionary).get(id, {})
		return str(row.get("name", id.trim_prefix("ROLE_").capitalize()))
	return str((npc_rows.get(id, {}) as Dictionary).get("name", id))


## A short role line under the name tag ("" when canon has none).
func speaker_title(id: String) -> String:
	load_data()
	if id.begins_with("ROLE_"):
		return str((family_roles.get(id, {}) as Dictionary).get("role", ""))
	return str((npc_rows.get(id, {}) as Dictionary).get("role", ""))


func _beat_line(beat: String, condition: String, speakers: Array = []) -> Dictionary:
	for row: Variant in lines_by_beat.get(beat, []):
		var d: Dictionary = row
		if str(d.get("condition", "")) == condition and (speakers.is_empty() or speakers.has(str(d.get("speaker", "")))):
			return d
	return {}


func _beat_lines(beat: String, condition: String) -> Array:
	var out: Array = []
	for row: Variant in lines_by_beat.get(beat, []):
		if str((row as Dictionary).get("condition", "")) == condition:
			out.append(_row_line(row as Dictionary))
	return out


func _state_line(beat: String, state: String) -> Dictionary:
	return ((states.get(beat, {}) as Dictionary).get(state, {}) as Dictionary)


func _line(speaker: String, text: String, id: String = "", x: int = -1) -> Dictionary:
	return {"t": "line", "speaker": speaker, "name": speaker_name(speaker), "title": speaker_title(speaker), "text": text, "id": id, "x": x}


func _row_line(d: Dictionary, x: int = -1) -> Dictionary:
	return _line(str(d.get("speaker", "JOURNAL")), str(d.get("line", "")), str(d.get("id", "")), x)


## Reward choice steps (build-1-40, 2026-10-23): a pending quest equipment choice (QuestRunner.pending_equipment) shown
## as a choice of the items this character's class can use, one pick, claimed through QuestRunner.claim_equipment.
## `quest` = only that quest's choice (right after its completion); else any choice from a quest whose giver or
## turn-in is one of `ids`. [] when there is nothing to choose.
func _reward_steps(ids: Array, quest: String) -> Array:
	var qr := _qr()
	var inv := get_node_or_null(^"/root/Inventory")
	if qr == null or inv == null:
		return []
	var cls := _class_name()
	var records: Dictionary = qr.get("records")
	var pend: Dictionary = qr.call("pending_equipment")
	for key: String in pend.keys():
		var ch: Dictionary = pend[key]
		var rid := str(ch.get("record", ""))
		var r: Dictionary = records.get(rid, {})
		var q := str(r.get("quest", ""))
		if quest != "" and q != quest:
			continue
		if quest == "":
			var giver := str(((qr.get("quests") as Dictionary).get(q, {}) as Dictionary).get("giver", ""))
			if not (ids.has(giver) or (r.get("turn_in") != null and ids.has(str(r["turn_in"])))):
				continue
		var opts: Array = []
		for id: Variant in ch.get("items", []):
			var rec: Dictionary = inv.call("item", str(id))
			if rec.is_empty():
				continue
			var allowed: Array = rec.get("allowed_classes", [])
			if allowed.is_empty() or allowed.has("all") or allowed.has(cls):
				opts.append(_opt(str(rec.get("name", id)), "claim", "%s|%s" % [key, str(id)]))
		if opts.is_empty():
			continue
		opts.append(_opt("Decide later", "later"))
		var title := str(((qr.get("quests") as Dictionary).get(q, {}) as Dictionary).get("title", q))
		return [_choices("JOURNAL", "Choose your reward for %s (%s, level %d)" % [title, str(ch.get("rarity", "")), int(ch.get("equip_level", 1))], opts)]
	return []


func _class_name() -> String:
	var c := _camp()
	var cid := str((c.get("state") as Dictionary).get("class_id", "CL01")) if c else "CL01"
	if FileAccess.file_exists("res://data/canon/classes.json"):
		for row: Variant in JSON.parse_string(FileAccess.get_file_as_string("res://data/canon/classes.json")):
			if str((row as Dictionary).get("id", "")) == cid:
				return str((row as Dictionary).get("name", cid))
	return cid


func _choices(speaker: String, text: String, options: Array) -> Dictionary:
	return {"t": "choices", "speaker": speaker, "name": speaker_name(speaker), "title": speaker_title(speaker), "text": text, "options": options}


func _opt(text: String, act: String, value: String = "") -> Dictionary:
	return {"text": text, "act": act, "value": value}


# --- cursors -------------------------------------------------------------------------------------------------------

## The stored cursor of a conversation key: {line (delivered lines), done, branch}.
func cursor(key: String) -> Dictionary:
	var c := _camp()
	var sec: Dictionary = c.call("section", CURSORS) if c else {}
	var v: Variant = sec.get(key)
	var d: Dictionary = v if v is Dictionary else {}
	return {"line": int(d.get("line", 0)), "done": bool(d.get("done", false)), "branch": str(d.get("branch", ""))}


func _save_cursor(key: String, d: Dictionary) -> void:
	var c := _camp()
	if key == "" or c == null or not _active() or cursor(key) == d:
		return
	_seq += 1
	var res: Dictionary = c.call("submit", "dlg:%s:%d:%d" % [key, int(c.call("revision")), _seq], -1,
		{"type": "set", "section": CURSORS, "key": key, "value": d, "save": false})
	if not bool(res.get("ok", false)):
		last_error = str(res.get("reason", "cursor not stored"))


# --- public entry points -------------------------------------------------------------------------------------------

func is_open() -> bool:
	return not conv.is_empty()


## The hint the runner last put on the HUD hint line ("" = none).
func current_hint() -> String:
	return _hint


## The player talks to a story NPC (its ids: a ROLE_* and/or NPC###). Opens the right conversation; true when one
## opened (or an open one with the same speaker moved on).
func talk_to(speaker_ids: Array, node: Node3D = null) -> bool:
	load_data()
	if not _active():
		return false
	var ids: Array[String] = []
	for s: Variant in speaker_ids:
		ids.append(str(s))
	if is_open():
		if _shares(conv.get("speakers", []), ids):
			advance()
			return true
		close(true)
	var c := build_talk(ids)
	if c.is_empty():
		return false
	c["node"] = node
	_start(c)
	return true


## The conversation talk_to would open, without opening it (tests and tools read it).
func build_talk(ids: Array[String]) -> Dictionary:
	var qr := _qr()
	if qr == null:
		return {}
	var records: Dictionary = qr.get("records")
	# 1) an active record that wants this speaker
	for rid: String in qr.call("active_records"):
		var r: Dictionary = records[rid]
		var ob: Dictionary = r.get("objective", {})
		var typ := str(ob.get("type", ""))
		var targets: Array = ob.get("targets", [])
		if typ == "talk" and _shares(targets, ids):
			return _record_talk(rid, ids)
		if typ == "deliver" and ((r.get("turn_in") != null and ids.has(str(r["turn_in"]))) or _shares(r.get("deliver_to", []), ids)):
			return _record_deliver(rid, ids)
		if typ == "choose" and _shares(targets, ids):
			return _prompt_conv(rid, ids[0], ids)
	# 1b) an unclaimed reward choice from a quest this speaker gave or receives
	var rw := _reward_steps(ids, "")
	if not rw.is_empty():
		return {"key": "", "record": "", "speakers": ids, "steps": rw, "i": 0, "finish": "", "target": ids[0]}
	# 2) a side quest this speaker gives
	if not bool(qr.call("offers_suppressed")):
		for q: String in qr.call("available_quests"):
			if ids.has(str(((qr.get("quests") as Dictionary)[q] as Dictionary).get("giver", ""))):
				return offer_conv(q, ids)
	# 3) the beat's own exchange, a repeat line, a family line
	return _flavour(ids)


## A campaign object was used (kind interact or collect): the event goes to QuestRunner; a beat line plays as a bark.
func use_object(id: String, kind: String, node: Node3D = null) -> Array[String]:
	load_data()
	var moved: Array[String] = []
	var qr := _qr()
	if qr == null or not _active():
		return moved
	var beat_before := str(qr.call("active_beat"))
	var got: Array = qr.call("notify", kind, {"target": id, "object": id})
	for g: Variant in got:
		moved.append(str(g))
	if moved.is_empty():
		_flash("Nothing to do here right now.")
		return moved
	for rid: String in moved:
		var beat := rid if lines_by_beat.has(rid) else beat_before
		var cur := cursor(rid)
		if cur["done"] or not lines_by_beat.has(beat):
			continue
		var steps: Array = []
		var x := 0
		for row: Variant in lines_by_beat[beat]:
			if str((row as Dictionary).get("condition", "")) == "first":
				steps.append(_row_line(row as Dictionary, x))
				x += 1
		if not steps.is_empty():
			if is_open():
				close(true)
			_start({"key": rid, "record": rid, "speakers": [id], "node": node, "steps": steps, "i": 0, "finish": "", "target": id})
			break
	return moved


## A choose or rest object was used (the keepsake shelf, the camp fire, the inn bed): opens the prompt of the active
## record that targets it; an already-made choice shows its line again and never re-opens the choice.
func open_prompt_for(target_id: String, kind: String = "choose", node: Node3D = null) -> bool:
	load_data()
	var qr := _qr()
	if qr == null or not _active():
		return false
	var records: Dictionary = qr.get("records")
	var rid := ""
	for a: String in qr.call("active_records"):
		var ob: Dictionary = (records[a] as Dictionary).get("objective", {})
		if str(ob.get("type", "")) == kind and ((ob.get("targets", []) as Array).has(target_id) or str(ob.get("site_id", "")) == target_id):
			rid = a
			break
	if rid == "":
		# already decided? show the decision again
		var choices: Dictionary = (_camp().get("state") as Dictionary).get("choices", {})
		for k: String in PROMPTS.keys():
			var ob2: Dictionary = (records.get(k, {}) as Dictionary).get("objective", {})
			if choices.has(k) and (ob2.get("targets", []) as Array).has(target_id):
				return _decided(k, str(choices[k]), target_id, node)
		_flash("Not yet.")
		return false
	if is_open():
		close(true)
	var c := _prompt_conv(rid, target_id, [target_id])
	c["node"] = node
	_start(c)
	return true


# --- building conversations ----------------------------------------------------------------------------------------

func _shares(a: Array, b: Array) -> bool:
	for x: Variant in a:
		if b.has(str(x)):
			return true
	return false


## A talk record: its canon exchange (opening beat lines, a main or side conversation, or the record text).
func _record_talk(rid: String, ids: Array[String]) -> Dictionary:
	var qr := _qr()
	var r: Dictionary = (qr.get("records") as Dictionary)[rid]
	var ob: Dictionary = r.get("objective", {})
	var ref := str(r.get("dialogue_ref")) if r.get("dialogue_ref") != null else ""
	var q := str(r.get("quest", ""))
	var multi := int(ob.get("count", 1)) > 1
	var key := rid + (":" + ids[0] if multi else "")
	var base := {"key": key, "record": rid, "speakers": ids, "steps": [], "i": 0, "finish": "talk", "target": ids[0]}
	if lines_by_beat.has(ref):
		var ex: Array = []
		for row: Variant in lines_by_beat[ref]:
			var d: Dictionary = row
			if str(d.get("condition", "")) != "first":
				continue
			if multi and not ids.has(str(d.get("speaker", ""))):
				continue
			ex.append(d)
		if ex.is_empty():
			var offer := _state_line(ref, "offer")
			if not offer.is_empty():
				ex.append(offer)
		var cur := cursor(key)
		var steps: Array = []
		if cur["done"]:
			var rep := _state_line(ref, "repeat")
			steps.append(_row_line(rep) if not rep.is_empty() else _line(ids[0], FALLBACK_LINE))
		else:
			var from := clampi(int(cur["line"]), 0, ex.size())
			if from > 0:
				var res := _state_line(ref, "resume")
				if not res.is_empty():
					steps.append(_row_line(res))
			for x: int in range(from, ex.size()):
				steps.append(_row_line(ex[x] as Dictionary, x))
		base["steps"] = steps
		return base
	var main: Dictionary = main_convs.get(q, {})
	if ref.begins_with("DIA_MQ") and not main.is_empty():
		var ch: Array = main.get("choices", [])
		var spk := ids[0]
		base["steps"] = [_line(spk, str(main.get("offer", ""))), _choices(spk, str(r.get("title", "")), [
			_opt(str(ch[0]) if ch.size() > 0 else "Continue", "continue"),
			_opt(str(ch[1]) if ch.size() > 1 else "Recap", "recap"),
			_opt(str(ch[2]) if ch.size() > 2 else "Later", "later")])]
		return base
	base["steps"] = [_line("JOURNAL", str(r.get("title", r.get("text", "")))),
		_choices(ids[0], str(r.get("text", "")), [_opt("Continue", "continue"), _opt("Not now", "later")])]
	return base


func _record_deliver(rid: String, ids: Array[String]) -> Dictionary:
	var r: Dictionary = (_qr().get("records") as Dictionary)[rid]
	return {"key": "", "record": rid, "speakers": ids, "steps": [_choices(ids[0], "Hand over: %s" % str(r.get("title", "")),
		[_opt("Hand it over", "deliver"), _opt("Not yet", "later")])], "i": 0, "finish": "", "target": ids[0]}


## A side quest's offer (side_conversations offer and its canon choices: accept or come back later).
func offer_conv(q: String, ids: Array[String]) -> Dictionary:
	var qr := _qr()
	var meta: Dictionary = (qr.get("quests") as Dictionary).get(q, {})
	var side: Dictionary = side_convs.get(q, {})
	var spk := str(side.get("speaker", ids[0])) if not side.is_empty() else ids[0]
	var opts: Array = []
	for ch: Variant in side.get("choices", []):
		var d: Dictionary = ch if ch is Dictionary else {"text": str(ch), "result": ""}
		var accept := str(d.get("result", "")).to_lower().begins_with("accept")
		opts.append(_opt(str(d.get("text", "")), "accept" if accept else "later", q))
	if opts.is_empty():
		opts = [_opt("I can help.", "accept", q), _opt("I will come back.", "later")]
	var text := str(side.get("offer", meta.get("title", q)))
	return {"key": "", "record": "", "quest": q, "speakers": ids, "i": 0, "finish": "", "target": ids[0],
		"steps": [_line(spk, text), _choices(spk, str(meta.get("title", q)), opts)]}


## A choice prompt for a record (PROMPTS, or the record's own options for any other choose record).
func _prompt_conv(rid: String, target: String, ids: Array) -> Dictionary:
	var r: Dictionary = (_qr().get("records") as Dictionary).get(rid, {})
	var ob: Dictionary = r.get("objective", {})
	var p: Dictionary = PROMPTS.get(rid, {})
	var steps: Array = []
	var beat := str(p.get("beat", rid))
	for cond: Variant in p.get("before", []):
		steps.append_array(_beat_lines(beat, str(cond)))
	var opts: Array = []
	if not p.is_empty():
		for o: Variant in p["options"]:
			opts.append(_opt(str((o as Array)[1]), "prompt", str((o as Array)[0])))
	elif str(ob.get("type", "")) == "rest":
		opts = [_opt("Rest here", "prompt", "rest"), _opt("Not yet", "later")]
	else:
		for o: Variant in ob.get("options", []):
			opts.append(_opt(str(o).capitalize(), "prompt", str(o)))
	var spk := str(p.get("speaker", "JOURNAL"))
	steps.append(_choices(spk, str(p.get("title", r.get("title", ""))), opts))
	return {"key": rid, "record": rid, "speakers": ids, "steps": steps, "i": 0, "finish": "", "target": target, "prompt": rid}


## A choice already made: its own line again (keepsake:letter ...), never the choice.
func _decided(rid: String, value: String, target: String, node: Node3D) -> bool:
	var p: Dictionary = PROMPTS.get(rid, {})
	var steps := _beat_lines(str(p.get("beat", rid)), str(p.get("prefix", "")) + value)
	if steps.is_empty():
		steps.append(_line("JOURNAL", "Already decided: %s." % value))
	if is_open():
		close(true)
	_start({"key": "", "record": rid, "speakers": [target], "node": node, "steps": steps, "i": 0, "finish": "", "target": target})
	return true


## Nothing the quests need from this speaker: the beat's exchange (once), a repeat line, a family line.
func _flavour(ids: Array[String]) -> Dictionary:
	var qr := _qr()
	var beat := str(qr.call("active_beat"))
	var base := {"key": "", "record": "", "speakers": ids, "steps": [], "i": 0, "finish": "", "target": ids[0]}
	if lines_by_beat.has(beat):
		var ex: Array = []
		var mine := false
		for row: Variant in lines_by_beat[beat]:
			var d: Dictionary = row
			if str(d.get("condition", "")) == "first":
				ex.append(d)
				mine = mine or ids.has(str(d.get("speaker", "")))
		var cur := cursor(beat)
		if mine and not cur["done"]:
			var steps: Array = []
			for x: int in range(clampi(int(cur["line"]), 0, ex.size()), ex.size()):
				steps.append(_row_line(ex[x] as Dictionary, x))
			base["key"] = beat
			base["steps"] = steps
			return base
		var rep := _beat_line(beat, "repeat", ids)
		if rep.is_empty():
			var st := _state_line(beat, "repeat")
			if not st.is_empty() and ids.has(str(st.get("speaker", ""))):
				rep = st
		if not rep.is_empty():
			base["steps"] = [_row_line(rep)]
			return base
	for q: String in side_convs.keys():
		var side: Dictionary = side_convs[q]
		if ids.has(str(side.get("speaker", ""))) and str(qr.call("quest_status", q)) == "complete":
			base["steps"] = [_line(str(side["speaker"]), str(side.get("repeat_line", FALLBACK_LINE)))]
			return base
	for id: String in ids:
		if family_roles.has(id):
			base["steps"] = [_line(id, str((family_roles[id] as Dictionary).get("sample_line", FALLBACK_LINE)))]
			return base
	base["steps"] = [_line(ids[0], FALLBACK_LINE)]
	return base


# --- public API for the bespoke directors (build-1-40 C0; opening_director used the private calls before) ------------

## Starts a prepared conversation {key, record, speakers, node, steps, i, finish, target} (replaces any open one only
## when the caller closed it first).
func start_conversation(c: Dictionary) -> void:
	_start(c)


## The choice prompt conversation for record `rid` at `target` (speakers `ids`), not started.
func prompt_conv(rid: String, target: String, ids: Array) -> Dictionary:
	return _prompt_conv(rid, target, ids)


# --- running a conversation ----------------------------------------------------------------------------------------

func _start(c: Dictionary) -> void:
	if (c.get("steps", []) as Array).is_empty():
		return
	conv = c
	conversation_started.emit(str(c.get("key", "")), str((c.get("speakers", [""]) as Array)[0]))
	_show()


func current_step() -> Dictionary:
	if conv.is_empty():
		return {}
	var steps: Array = conv["steps"]
	var i := int(conv["i"])
	return steps[i] if i >= 0 and i < steps.size() else {}


func _show() -> void:
	var st := current_step()
	if st.is_empty():
		_finish()
		return
	_ensure_panel()
	var last := int(conv["i"]) >= (conv["steps"] as Array).size() - 1
	if str(st["t"]) == "line":
		if panel:
			panel.call("show_line", str(st["name"]), str(st["title"]), str(st["text"]), str(st["speaker"]), "Close" if last and str(conv.get("finish", "")) == "" else "Continue")
		line_shown.emit(st)
	else:
		var labels: Array[String] = []
		for o: Variant in st["options"]:
			labels.append(str((o as Dictionary)["text"]))
		if panel:
			panel.call("show_choices", str(st["name"]), str(st["title"]), str(st["text"]), str(st["speaker"]), labels)
		choices_shown.emit(st)


## Moves past the current line (E, the Continue button). Choices wait for choose().
func advance() -> void:
	var st := current_step()
	if st.is_empty() or str(st["t"]) != "line":
		return
	var x := int(st.get("x", -1))
	var key := str(conv.get("key", ""))
	if x >= 0 and key != "":
		_save_cursor(key, {"line": x + 1, "done": false, "branch": cursor(key)["branch"]})
	conv["i"] = int(conv["i"]) + 1
	_show()


## Picks option `index` of the current choice step.
func choose(index: int) -> void:
	var st := current_step()
	if st.is_empty() or str(st["t"]) != "choices":
		return
	var opts: Array = st["options"]
	if index < 0 or index >= opts.size():
		return
	var o: Dictionary = opts[index]
	var qr := _qr()
	var rid := str(conv.get("record", ""))
	var i := int(conv["i"])
	var steps: Array = conv["steps"]
	match str(o["act"]):
		"continue":
			conv["finish"] = "talk"
			steps.resize(i + 1)
			conv["i"] = i + 1
			_finish()
		"later":
			close(false)
		"recap":
			var r: Dictionary = (qr.get("records") as Dictionary).get(rid, {})
			steps.insert(i, _line("JOURNAL", str(r.get("text", r.get("title", "")))))
			_show()
		"deliver":
			var r: Dictionary = (qr.get("records") as Dictionary).get(rid, {})
			var ob: Dictionary = r.get("objective", {})
			var need := maxi(int(ob.get("count", 1)), 1) - int((qr.call("entry", str(r.get("quest", ""))) as Dictionary).get("count", 0))
			var moved: Array = qr.call("notify", "deliver", {"npc": str(conv["target"]), "role": str(conv["target"]), "item": ob.get("targets", []), "count": maxi(need, 1)})
			if not moved.has(rid):
				steps.resize(i)
				steps.append(_line("JOURNAL", "Not yet: %s." % str(r.get("title", ""))))
				_show()
				return
			_after_record(rid, moved, i)
		"accept":
			var q := str(o["value"])
			var ok := bool(qr.call("accept", q))
			var title := str(((qr.get("quests") as Dictionary).get(q, {}) as Dictionary).get("title", q))
			steps.resize(i)
			steps.append(_line("JOURNAL", ("Quest accepted: %s" % title) if ok else "That can wait for now."))
			_show()
		"prompt":
			_prompt_pick(str(o["value"]))
		"claim":
			var parts := str(o["value"]).split("|")
			var res: Dictionary = qr.call("claim_equipment", parts[0], parts[1]) if parts.size() == 2 else {}
			steps.resize(i)
			var inv := get_node_or_null(^"/root/Inventory")
			var nm := str((inv.call("item", parts[1]) as Dictionary).get("name", parts[1])) if inv and parts.size() == 2 else ""
			steps.append(_line("JOURNAL", ("Received: %s." % nm) if bool(res.get("ok", false)) else "The reward waits for you (bag full?)."))
			_show()


func _prompt_pick(value: String) -> void:
	var qr := _qr()
	var rid := str(conv.get("record", ""))
	var target := str(conv.get("target", ""))
	var p: Dictionary = PROMPTS.get(rid, {})
	var r: Dictionary = (qr.get("records") as Dictionary).get(rid, {})
	var beat := str(p.get("beat", rid))
	var i := int(conv["i"])
	var steps: Array = conv["steps"]
	steps.resize(i + 1)
	var add: Array = []
	var picked := false
	if bool(p.get("rest", false)) or str((r.get("objective", {}) as Dictionary).get("type", "")) == "rest":
		if value == "later":
			close(false)
			return
		var moved: Array = qr.call("notify", "rest", {"target": target, "marker": target})
		picked = moved.has(rid)
		for cond: Variant in p.get("after", []):
			add.append_array(_beat_lines(beat, str(cond)))
	elif p.has("choice_key"):
		var c := _camp()
		var res: Dictionary = c.call("submit_now", "dlg:choice:%s:%s" % [str(p["choice_key"]), str(c.call("run_id"))], {"type": "choice", "key": str(p["choice_key"]), "value": value})
		picked = bool(res.get("ok", false))
	else:
		var moved: Array = qr.call("notify", "choose", {"option": value, "target": target})
		picked = moved.has(rid)
	if picked:
		_save_cursor(str(conv.get("key", rid)), {"line": 0, "done": true, "branch": value})
		if p.has("prefix"):
			var said := _beat_lines(beat, str(p["prefix"]) + value)
			said.append_array(add)
			add = said
	else:
		conv["key"] = ""   # nothing was decided: the prompt stays open for next time
		add = [_line("JOURNAL", "Not yet.")]
	steps.append_array(add)
	conv["finish"] = ""
	conv["i"] = i + 1
	_show()


## The last line was delivered: the cursor is done and the talk event goes to QuestRunner (the end of the exchange,
## never a subtitle alone, completes the record). A finished quest adds its canon completion line.
func _finish() -> void:
	if conv.is_empty():
		return
	var key := str(conv.get("key", ""))
	var rid := str(conv.get("record", ""))
	if key != "" and (str(conv.get("finish", "")) == "talk" or rid == "" or key == rid or key.begins_with(rid + ":")):
		var cur := cursor(key)
		if not bool(cur["done"]):
			_save_cursor(key, {"line": maxi(int(cur["line"]), _exchange_len()), "done": true, "branch": cur["branch"]})
	if str(conv.get("finish", "")) == "talk":
		conv["finish"] = ""
		var ids: Array = conv.get("speakers", [])
		var data := {"target": ids}
		for s: Variant in ids:
			if str(s).begins_with("ROLE_"):
				data["role"] = str(s)
			elif str(s).begins_with("NPC"):
				data["npc"] = str(s)
		var moved: Array = _qr().call("notify", "talk", data)
		_after_record(rid, moved, (conv["steps"] as Array).size())
		return
	close(false)


func _exchange_len() -> int:
	var n := 0
	for st: Variant in conv.get("steps", []):
		n = maxi(n, int((st as Dictionary).get("x", -1)) + 1)
	return n


## After a talk or deliver event: the quest's completion line if it just finished, a follow-up prompt (OPEN16), else
## the conversation closes.
func _after_record(rid: String, moved: Array, at: int) -> void:
	var qr := _qr()
	var steps: Array = conv["steps"]
	steps.resize(at)
	var r: Dictionary = (qr.get("records") as Dictionary).get(rid, {})
	var q := str(r.get("quest", ""))
	if moved.has(rid) and q != "" and str(qr.call("quest_status", q)) == "complete":
		var row: Dictionary = main_convs.get(q, side_convs.get(q, {}))
		if not row.is_empty() and str(row.get("completion", "")) != "":
			steps.append(_line(str(row.get("speaker", conv["target"])), str(row["completion"])))
	if moved.has(rid) and q != "":   # the reward choice right after the completion line (WoW-style turn-in)
		steps.append_array(_reward_steps([], q))
	for k: String in PROMPTS.keys():
		var p: Dictionary = PROMPTS[k]
		if k == rid and p.has("after_talk") and (conv.get("speakers", []) as Array).has(str(p["after_talk"])):
			var choices: Dictionary = (_camp().get("state") as Dictionary).get("choices", {})
			if not choices.has(str(p.get("choice_key", k))):
				var pc := _prompt_conv(k, str(p["after_talk"]), conv["speakers"])
				steps.append_array(pc["steps"])
				conv["prompt"] = k
	conv["i"] = at
	conv["finish"] = ""
	if at >= steps.size():
		close(false)
	else:
		_show()


## Ends the open conversation. interrupted = the player walked off or pressed Escape: the cursor stays where it is
## and the canon "interrupted" note shows briefly.
func close(interrupted: bool = true) -> void:
	if conv.is_empty():
		return
	var key := str(conv.get("key", ""))
	var completed := key != "" and bool(cursor(key)["done"])
	conv = {}
	if panel:
		panel.call("hide_panel")
	if interrupted and not completed:
		_flash("Conversation paused.")
	conversation_ended.emit(key, completed)
	if not _reward_queue.is_empty():
		_offer_queued_reward.call_deferred()


# --- E, hints, walking away ----------------------------------------------------------------------------------------

func use_priority() -> int:
	return Interaction.PRIORITY_CONVERSATION


## E while a conversation is open continues it (and never reaches anything else).
func claims_use() -> bool:
	if conv.is_empty():
		return false
	var st := current_step()
	# a reward-choice pop-up never blocks the world: E on something else sets it aside (still claimable at the giver)
	if str(conv.get("target", "")) == "JOURNAL" and not st.is_empty() and str(st["t"]) == "choices":
		close(false)
		return false
	if not st.is_empty() and str(st["t"]) == "line":
		advance()
	return true


func _process(delta: float) -> void:
	_hint_t += delta
	if _hint_t < HINT_POLL_S:
		return
	_hint_t = 0.0
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if not conv.is_empty():
		var n: Variant = conv.get("node")
		if p != null and n is Node3D and is_instance_valid(n) and (n as Node3D).is_inside_tree():
			var reach := float((n as Node3D).get("range_m")) if (n as Node3D).get("range_m") != null else Interaction.RANGE_M
			if p.global_position.distance_to((n as Node3D).global_position) > reach + LEAVE_EXTRA_M:
				close(true)
	update_hint(p)


## Puts the focused interactable's hint on the HUD hint line (and clears only a hint it set itself).
func update_hint(p: Node3D) -> void:
	var text := ""
	if conv.is_empty() and p != null and _active():
		var f := Interaction.focus(p)
		if f != null and f.has_method("hint_text"):
			text = str(f.call("hint_text"))
	if text == _hint:
		return
	_hint = text
	var hud := _hud()
	if hud and hud.has_method("set_hint"):
		hud.call("set_hint", text)


func _hud() -> Node:
	if not is_inside_tree():
		return null
	var scene := get_tree().current_scene
	return scene.get("hud") as Node if scene and scene.get("hud") is Node else null


func _flash(text: String) -> void:
	var hud := _hud()
	if hud and hud.has_method("flash"):
		hud.call("flash", text, 2.5)


func _ensure_panel() -> void:
	if panel != null and is_instance_valid(panel):
		return
	var ps := load(PANEL_SCENE) as PackedScene
	if ps == null:
		last_error = "missing " + PANEL_SCENE
		return
	_layer = CanvasLayer.new()
	_layer.name = "DialogueLayer"
	_layer.layer = 40
	add_child(_layer)
	panel = ps.instantiate() as Control
	_layer.add_child(panel)
	panel.connect("continue_pressed", advance)
	panel.connect("choice_pressed", choose)
	panel.connect("close_pressed", func() -> void: close(true))
