extends Node
## Dialogue runner (first-playable S2, 2026-10-29). A lean port of v4.3 scripts/campaign/dialogue_runner.gd for the
## opening only. Data: data/campaign/opening_build_dialogue.json (the authored exchanges, canon
## opening_build_dialogue.csv) and opening_dialogue_states.json (offer/repeat/resume/decline/interrupted lines).
## Speakers: ROLE_* -> the chosen origin's family member (opening_family_cast.json; never a fixed parent),
## NPC### -> opening_npc_names.json, PLAYER -> "You", JOURNAL -> "Journal".
## Subtitles only, the game keeps running. Cursors live in quests.campaign.dialogue_cursors[beat] =
## {"next": n, "done": bool}, written through CampaignState.submit, so a paused or reloaded exchange resumes at the next
## undelivered line with the short "resume" acknowledgement. A subtitle never completes a beat or grants anything
## (55: dialogue states "completion"); the caller does that in on_done.
## Prompts: prompt(title, options[{id, text}], on_choice(id), on_close()). Closing a prompt (Esc / x) calls on_close and
## is never the same as choosing (OPEN03).
## Input goes through InputMap: "use" / "ui_accept" continue, "dialogue_choice_1".."9" choose, "ui_cancel" closes.

signal opened
signal closed

const LINES := "res://data/campaign/opening_build_dialogue.json"
const STATES := "res://data/campaign/opening_dialogue_states.json"
const CAST := "res://data/campaign/opening_family_cast.json"
const NPCS := "res://data/campaign/opening_npc_names.json"
const PanelScript := preload("res://scripts/hud/dialogue_panel.gd")

var campaign: Node = null
var panel: Control = null
var lines: Array = []
var states: Dictionary = {}       ## "beat:state" -> row
var cast: Array = []
var npc_names: Dictionary = {}
## The open session: {"kind": "talk"|"bark"|"prompt", ...}; empty when closed.
var session: Dictionary = {}


func _init() -> void:
	name = "DialogueRunner"
	lines = _json(LINES)
	for r: Variant in _json(STATES):
		states["%s:%s" % [r.beat, r.state]] = r
	cast = _json(CAST)
	for r: Variant in _json(NPCS):
		npc_names[str(r.id)] = str(r.name)


static func _json(path: String) -> Array:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK or not (j.data is Array):
		push_error("DialogueRunner: cannot read " + path)
		return []
	return j.data


func setup(p_campaign: Node, layer: CanvasLayer) -> void:
	campaign = p_campaign
	panel = PanelScript.new()
	if layer != null:
		layer.add_child(panel)
	else:
		add_child(panel)
	panel.continue_pressed.connect(advance)
	panel.choice_pressed.connect(func(i: int) -> void: choose_index(i))
	panel.close_pressed.connect(close)
	for i: int in range(1, 10):
		var a := "dialogue_choice_%d" % i
		if not InputMap.has_action(a):
			InputMap.add_action(a)
			var e := InputEventKey.new()
			e.physical_keycode = KEY_0 + i
			InputMap.action_add_event(a, e)


func busy() -> bool:
	return not session.is_empty()

func current_speaker() -> String:
	if session.is_empty():
		return ""
	if str(session.get("kind", "")) == "talk":
		if bool(session.get("ack", false)):
			return str(state_line(str(session.get("beat", "")), "resume").get("speaker", ""))
		var rows: Array = session.get("rows", [])
		var index := int(session.get("i", 0))
		return str(rows[index].get("speaker", "")) if index >= 0 and index < rows.size() else ""
	return str(session.get("speaker", ""))


# --- names --------------------------------------------------------------------------------------------------------

func origin() -> String:
	var o := str((campaign.state.get("choices", {}) as Dictionary).get("origin", "")) if campaign != null else ""
	return o if o != "" else (str(campaign.state.get("origin", "")) if campaign != null else "")


func cast_row(role: String) -> Dictionary:
	for r: Variant in cast:
		if str(r.origin) == origin() and str(r.role) == role:
			return r
	return {}


func speaker_name(id: String) -> String:
	match id:
		"PLAYER":
			return "You"
		"JOURNAL":
			return "Journal"
	if id.begins_with("ROLE_"):
		var r := cast_row(id)
		return str(r.get("name", id))
	return str(npc_names.get(id, id))


func speaker_kind(id: String) -> String:
	return "player" if id == "PLAYER" else ("journal" if id == "JOURNAL" else "npc")


# --- cursors ------------------------------------------------------------------------------------------------------

func cursor(beat: String) -> Dictionary:
	var c: Variant = (campaign.state.get("dialogue_cursors", {}) as Dictionary).get(beat, {})
	return c if c is Dictionary else {}


func _save_cursor(beat: String, next: int, done: bool) -> void:
	campaign.submit_now("cursor:%s:%d:%s" % [beat, next, str(done)], {"type": "set", "section": "dialogue_cursors", "key": beat,
		"value": {"next": next, "done": done}})


func exchange(beat: String, condition: String = "first") -> Array:
	var out: Array = []
	for r: Variant in lines:
		if str(r.beat) == beat and str(r.condition) == condition:
			out.append(r)
	return out


func state_line(beat: String, st: String) -> Dictionary:
	return states.get("%s:%s" % [beat, st], {})


# --- sessions -----------------------------------------------------------------------------------------------------

## Plays the beat's authored exchange from its cursor (with the resume acknowledgement when it was paused); when
## it was already delivered, plays the short repeat line. on_done() runs once when the exchange is fully delivered.
func talk(beat: String, on_done: Callable = Callable()) -> bool:
	if busy():
		return false
	var ex := exchange(beat)
	var c := cursor(beat)
	if ex.is_empty() or bool(c.get("done", false)):
		var rep := state_line(beat, "repeat" if bool(c.get("done", false)) else "offer")
		if rep.is_empty():
			return false
		bark(str(rep.speaker), str(rep.line), on_done if ex.is_empty() else Callable())
		return true
	var start := clampi(int(c.get("next", 0)), 0, ex.size())
	session = {"kind": "talk", "beat": beat, "rows": ex, "i": start, "on_done": on_done, "ack": start > 0}
	opened.emit()
	_show()
	return true


## One line (a subtitle bark). on_done runs when it is continued.
func bark(speaker_id: String, text: String, on_done: Callable = Callable()) -> void:
	if busy():
		close()
	session = {"kind": "bark", "speaker": speaker_id, "text": text, "on_done": on_done}
	opened.emit()
	_show()


## A choice prompt. options: [{id, text}]. on_choice(id) on a choice; on_close() when closed without one.
func prompt(title: String, options: Array, on_choice: Callable, on_close: Callable = Callable(), speaker_id: String = "") -> void:
	if busy():
		close()
	session = {"kind": "prompt", "title": title, "options": options, "on_choice": on_choice, "on_close": on_close, "speaker": speaker_id}
	Input.mouse_mode = Input.MOUSE_MODE_VISIBLE
	opened.emit()
	_show()


func _show() -> void:
	if panel == null or session.is_empty():
		return
	match str(session.kind):
		"talk":
			var rows: Array = session.rows
			if bool(session.ack):
				var ack := state_line(str(session.beat), "resume")
				panel.call("show_line", speaker_name(str(ack.get("speaker", "JOURNAL"))), speaker_kind(str(ack.get("speaker", "JOURNAL"))), str(ack.get("line", "...")))
				return
			var r: Dictionary = rows[int(session.i)]
			panel.call("show_line", speaker_name(str(r.speaker)), speaker_kind(str(r.speaker)), str(r.line))
		"bark":
			panel.call("show_line", speaker_name(str(session.speaker)), speaker_kind(str(session.speaker)), str(session.text))
		"prompt":
			var texts: Array = []
			for o: Variant in session.options:
				texts.append(str(o.text))
			var sp := str(session.speaker)
			panel.call("show_line", speaker_name(sp) if sp != "" else "Choose", speaker_kind(sp) if sp != "" else "prompt", str(session.title), texts)


## The text on screen now (tests and the journal of what was shown).
func current_text() -> String:
	return str(panel.line.text) if panel != null and busy() else ""


func advance() -> void:
	if session.is_empty():
		return
	match str(session.kind):
		"talk":
			if bool(session.ack):
				session.ack = false
				_show()
				return
			var beat := str(session.beat)
			var n := int(session.i) + 1
			var rows: Array = session.rows
			var done := n >= rows.size()
			_save_cursor(beat, n, done)
			if done:
				var cb: Callable = session.on_done
				_end()
				if cb.is_valid():
					cb.call()
			else:
				session.i = n
				_show()
		"bark":
			var cb: Callable = session.on_done
			_end()
			if cb.is_valid():
				cb.call()


func choose_index(i: int) -> void:
	if session.is_empty() or str(session.kind) != "prompt":
		return
	var opts: Array = session.options
	if i < 0 or i >= opts.size():
		return
	choose(str(opts[i].id))


func choose(option_id: String) -> bool:
	if session.is_empty() or str(session.kind) != "prompt":
		return false
	var cb: Callable = session.on_choice
	_end()
	if cb.is_valid():
		cb.call(option_id)
	return true


## Esc / x: a talk pauses (cursor kept), a bark ends, a prompt closes WITHOUT a choice (on_close, never on_choice).
func close() -> void:
	if session.is_empty():
		return
	var cb: Callable = session.get("on_close", Callable()) if str(session.kind) == "prompt" else Callable()
	_end()
	if cb.is_valid():
		cb.call()


func _end() -> void:
	session = {}
	if panel != null:
		panel.call("close_panel")
	closed.emit()


func _unhandled_input(event: InputEvent) -> void:
	if session.is_empty() or event.is_echo():
		return
	if event.is_action_pressed("ui_cancel"):
		close()
	elif str(session.kind) == "prompt":
		for i: int in range(1, 10):
			if event.is_action_pressed("dialogue_choice_%d" % i):
				choose_index(i - 1)
				break
	elif event.is_action_pressed("use") or event.is_action_pressed("ui_accept"):
		advance()
	else:
		return
	get_viewport().set_input_as_handled()
