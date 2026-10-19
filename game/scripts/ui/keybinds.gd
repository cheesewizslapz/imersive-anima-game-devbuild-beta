extends Node
## Keybinds (menus_v1, Oct 11, 2026). Autoload "Keybinds".
## Game code asks about actions ("attack", "skill_1"), never keys; this keeps the keys behind each action:
##  - 2 slots per action (keyboard keys by physical location, so WASD stays WASD on AZERTY; or a mouse button).
##  - The project's own binds are copied at start as the defaults (reset per action or all), so an action added in
##    a later version keeps its default even if the player's file does not mention it.
##  - Saved in settings.cfg's [input] section as small text records with binds_version, only for actions the
##    player changed: {"t":"key","code":<physical keycode>,"s":<Shift chord>} or {"t":"mouse","btn":<button>}.
##  - Conflicts: binding a key another action uses offers a swap (find_conflict + rebind(..., swap)). Conflicts only
##    count inside one context (all rebindable actions are "gameplay" in v1; the menu keys are fixed).
##  - Reserved keys can't be bound: Esc (menu), M and T (map), G (god mode); the left/right mouse buttons and the
##    wheel move the camera.
##  - Shift chords: "Shift+1" is its own bind. While Shift is held, plain keys that also have a Shift chord are taken
##    out of the input map, so Shift+1 never fires plain 1 as well (the chord blocker).
##  - Hold or toggle: with "Run key" / "Guard key" set to toggle, a press of the bound key turns the action on or off
##    (the keys are handled here instead of by the input map).
## Labels use the keyboard's own layout (DisplayServer.keyboard_get_label_from_physical). help_text() is the F1
## help with the live keys. Keys trigger slots (attack, special, skill_1..4) so stances can remap them later.

signal changed

const BINDS_VERSION := 1
const SLOTS := 2
## Rebindable actions in the order the Controls screen lists them: [id, label, group, note].
const ACTIONS: Array[Array] = [
	["move_forward", "Move forward", "Movement", ""],
	["move_back", "Move back", "Movement", ""],
	["move_left", "Turn left (strafe with right mouse)", "Movement", ""],
	["move_right", "Turn right (strafe with right mouse)", "Movement", ""],
	["run", "Run (keep running forward: sprint)", "Movement", ""],
	["jump", "Jump (god mode: fly up)", "Movement", ""],
	["tree_climb", "Hold to climb tree wood or island rock", "Movement", "W/S climbs; A/D traverses; Jump pushes off"],
	["tree_build", "Toggle branch platform placement", "World", ""],
	["tree_place", "Place platform (while building)", "World", ""],
	["tree_rotate", "Rotate platform (while building)", "World", ""],
	["tree_remove", "Remove your platform (while building)", "World", ""],
	["autorun", "Autorun", "Movement", ""],
	["attack", "Attack slot (tap: combo, hold: heavy)", "Combat", ""],
	["special", "Special slot", "Combat", ""],
	# skills (Oct 12): the ability bar's 10 slots (1-9, 0), its 3 bar sets (Alt+1/2/3) and the adventure skill keys
	["skill_1", "Ability bar slot 1", "Abilities", ""],
	["skill_2", "Ability bar slot 2", "Abilities", ""],
	["skill_3", "Ability bar slot 3", "Abilities", ""],
	["skill_4", "Ability bar slot 4", "Abilities", ""],
	["skill_5", "Ability bar slot 5", "Abilities", ""],
	["skill_6", "Ability bar slot 6", "Abilities", ""],
	["skill_7", "Ability bar slot 7", "Abilities", ""],
	["skill_8", "Ability bar slot 8", "Abilities", ""],
	["skill_9", "Ability bar slot 9", "Abilities", ""],
	["skill_10", "Ability bar slot 10", "Abilities", ""],
	["bar_set_1", "Ability bar set 1", "Abilities", ""],
	["bar_set_2", "Ability bar set 2", "Abilities", ""],
	["bar_set_3", "Ability bar set 3", "Abilities", ""],
	["bar_next", "Next ability bar set (bind a mouse button)", "Abilities", ""],
	["magic_bolt", "Magic bolt", "Abilities", ""],
	["ranged_shot", "Ranged shot", "Abilities", ""],
	["target_next", "Target the next thing in front", "Abilities", ""],
	["target_act", "Act on the target (gamepad)", "Abilities", ""],
	["skills_tab", "Old skills tab", "Interface", ""],
	["skill_book", "Old skill book (drag abilities to the bar)", "Interface", ""],
	["roll", "Roll (in the air: flame dash)", "Combat", ""],
	["guard", "Guard", "Combat", ""],
	["use", "Use / talk / travel", "World", ""],
	["switch_character", "Next character", "World", ""],
	["third_person", "First / third person", "World", ""],
	["night_flip", "Flip day and night", "World", ""],
	["night_clock", "Back to the real clock", "World", ""],
	["quicksave", "Quicksave", "Saving", ""],
	["quickload", "Quickload", "Saving", ""],
	["mark_location", "Mark this spot (a saved location)", "Saving", ""],
	["help", "Controls help", "Interface", ""],
	["settings_panel", "Settings", "Interface", ""],
	["perf_overlay", "Performance numbers", "Interface", ""],
	["character_screen", "Full character screen (look, roster, photo mode)", "Interface", ""],
	# HUD windows (Oct 14 evening): World of Warcraft's menu windows and keys
	["win_character", "Character window", "Windows", ""],
	["win_bags", "Bags", "Windows", ""],
	["win_professions", "Professions", "Windows", ""],
	["win_talents", "Talents & Spellbook", "Windows", ""],
	["win_achievements", "Achievements", "Windows", ""],
	["win_quests", "Quest log", "Windows", ""],
	["win_housing", "Housing", "Windows", ""],
	["win_guild", "Guild & Communities", "Windows", ""],
	["win_group", "Group Finder", "Windows", ""],
	["win_collections", "Collections", "Windows", ""],
	["win_guide", "Adventure Guide", "Windows", ""],
	["photo", "Photo (Game Photos library)", "Interface", ""],
	["photo_clean", "Clean photo (no HUD)", "Interface", ""],
	["record_clip", "Record a clip (Windows Game Bar)", "Interface", ""],
]
## Fixed keys (shown on the Controls screen, not rebindable in v1): [what, keys].
const FIXED: Array[Array] = [
	["Pause menu / back", "Esc (gamepad: Start / B)"],
	["Map", "M or T"],
	["God mode: fly anywhere", "G (fly down: Ctrl)"],
	["God mode in the void hall: room pull, floor lattice", ", (comma), . (period)"],
	["Camera", "left drag orbit, right drag turn, wheel zoom"],
	["Menus", "arrows / gamepad stick, Enter / A"],
]
const RESERVED_KEYS: Dictionary = {KEY_ESCAPE: "Esc opens the menu", KEY_M: "M opens the map", KEY_T: "T opens the map",
	KEY_G: "G is god mode", KEY_COMMA: "comma is god mode's room pull (void hall)", KEY_PERIOD: "period is god mode's floor lattice (void hall)"}
const CAMERA_BUTTONS: Array[int] = [MOUSE_BUTTON_LEFT, MOUSE_BUTTON_RIGHT, MOUSE_BUTTON_WHEEL_UP, MOUSE_BUTTON_WHEEL_DOWN,
	MOUSE_BUTTON_WHEEL_LEFT, MOUSE_BUTTON_WHEEL_RIGHT]
const MOUSE_NAMES: Dictionary = {MOUSE_BUTTON_MIDDLE: "Middle mouse", MOUSE_BUTTON_XBUTTON1: "Mouse back",
	MOUSE_BUTTON_XBUTTON2: "Mouse forward"}
## Actions with a hold / toggle choice -> the setting that picks it.
const TOGGLE_SETTING: Dictionary = {"run": "sprint_mode", "guard": "guard_mode"}
const MODIFIERS: Array[int] = [KEY_SHIFT, KEY_CTRL, KEY_ALT, KEY_META]

## action -> [record or null, record or null]: the project's binds at start.
var defaults: Dictionary = {}
## action -> [record or null, record or null]: what the player uses.
var binds: Dictionary = {}
## Where the binds came from at start: "file" or "defaults".
var loaded_from: String = "defaults"

var _labels: Dictionary = {}
var _groups: Dictionary = {}
var _chord_codes: Dictionary = {}               ## physical codes that have a Shift chord somewhere
var _blocked: Array[Array] = []                 ## [action, event] plain events out of the map while Shift is held
var _shift_down: bool = false
var _toggled: Dictionary = {}                   ## toggle-mode action -> on


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for a: Array in ACTIONS:
		_labels[a[0]] = a[1]
		_groups[a[0]] = a[2]
	_snapshot_defaults()
	load_binds()
	_apply_all()


# --- records --------------------------------------------------------------------------------------------------

## A bind record from an input event ({} if the event can't be a bind). The modifier keys themselves never carry
## their own modifier flag (pressing Shift reports shift_pressed = true; a bare Shift bind must not need it).
func record_from_event(ev: InputEvent) -> Dictionary:
	if ev is InputEventKey:
		var k := ev as InputEventKey
		var code := int(k.physical_keycode)
		var physical := true
		if code == 0:
			code = int(k.keycode)
			physical = false
		if code == 0:
			return {}
		var r := {"t": "key", "code": code}
		if not physical:
			r["p"] = false
		if k.shift_pressed and not MODIFIERS.has(code):
			r["s"] = true
		if k.alt_pressed and not MODIFIERS.has(code):
			r["a"] = true   # skills (Oct 12): Alt chords (the bar sets on Alt+1/2/3)
		return r
	if ev is InputEventMouseButton:
		return {"t": "mouse", "btn": int((ev as InputEventMouseButton).button_index)}
	return {}


func event_from_record(r: Dictionary) -> InputEvent:
	if str(r.get("t", "")) == "mouse":
		var m := InputEventMouseButton.new()
		m.button_index = int(r.get("btn", 0)) as MouseButton
		return m
	var k := InputEventKey.new()
	if bool(r.get("p", true)):
		k.physical_keycode = int(r.get("code", 0)) as Key
	else:
		k.keycode = int(r.get("code", 0)) as Key
	k.shift_pressed = bool(r.get("s", false))
	k.alt_pressed = bool(r.get("a", false))
	return k


func same(a: Variant, b: Variant) -> bool:
	if not (a is Dictionary and b is Dictionary):
		return false
	var da: Dictionary = a
	var db: Dictionary = b
	if str(da.get("t", "")) != str(db.get("t", "")):
		return false
	if str(da.get("t", "")) == "mouse":
		return int(da.get("btn", -1)) == int(db.get("btn", -2))
	return int(da.get("code", -1)) == int(db.get("code", -2)) and bool(da.get("s", false)) == bool(db.get("s", false)) \
		and bool(da.get("a", false)) == bool(db.get("a", false)) \
		and bool(da.get("p", true)) == bool(db.get("p", true))


func _valid(r: Variant) -> bool:
	if not (r is Dictionary):
		return false
	var d: Dictionary = r
	match str(d.get("t", "")):
		"key":
			return (d.get("code") is float or d.get("code") is int) and int(d["code"]) > 0
		"mouse":
			return (d.get("btn") is float or d.get("btn") is int) and int(d["btn"]) > 0
	return false


func _clean_record(r: Dictionary) -> Dictionary:
	var out := {"t": str(r["t"])}
	if out["t"] == "mouse":
		out["btn"] = int(r["btn"])
	else:
		out["code"] = int(r["code"])
		if bool(r.get("s", false)):
			out["s"] = true
		if bool(r.get("a", false)):
			out["a"] = true
		if not bool(r.get("p", true)):
			out["p"] = false
	return out


# --- defaults, loading, saving ----------------------------------------------------------------------------------

func _snapshot_defaults() -> void:
	defaults.clear()
	for a: Array in ACTIONS:
		var id: String = a[0]
		var slots: Array = [null, null]
		if InputMap.has_action(id):
			var i := 0
			for ev: InputEvent in InputMap.action_get_events(id):
				var r := record_from_event(ev)
				if r.is_empty() or i >= SLOTS:
					continue
				slots[i] = r
				i += 1
		defaults[id] = slots


func load_binds() -> void:
	binds.clear()
	loaded_from = "defaults"
	var sec := SettingsRegistry.get_section("input")
	var version := int(float(sec.get("binds_version", 0)))
	for id: String in defaults:
		var slots: Array = (defaults[id] as Array).duplicate(true)
		if version >= 1 and sec.get(id) is Array:
			var saved: Array = sec[id]
			for i in SLOTS:
				var r: Variant = saved[i] if i < saved.size() else null
				slots[i] = null
				if _valid(r):
					slots[i] = _clean_record(r)
			loaded_from = "file"
		binds[id] = slots


func save_binds() -> void:
	var sec := {"binds_version": BINDS_VERSION}
	for id: String in binds:
		if not _slots_equal(binds[id], defaults.get(id, [null, null])):
			sec[id] = binds[id]
	SettingsRegistry.set_section("input", sec)


func _slots_equal(a: Array, b: Array) -> bool:
	for i in SLOTS:
		var ra: Variant = a[i] if i < a.size() else null
		var rb: Variant = b[i] if i < b.size() else null
		if (ra == null) != (rb == null):
			return false
		if ra != null and not same(ra, rb):
			return false
	return true


## Re-reads the hold/toggle choices and puts the binds back into the input map (the registry calls this).
func refresh() -> void:
	_apply_all()


func _apply_all() -> void:
	_unblock_plain()
	_chord_codes.clear()
	for id: String in binds:
		if not InputMap.has_action(id):
			InputMap.add_action(id)
		for ev: InputEvent in InputMap.action_get_events(id):
			if ev is InputEventKey or ev is InputEventMouseButton:
				InputMap.action_erase_event(id, ev)
		var toggle := is_toggle(id)
		if not toggle and _toggled.get(id, false):
			_toggled.erase(id)
			Input.action_release(id)
		for r: Variant in binds[id]:
			if r == null:
				continue
			var rd: Dictionary = r
			if bool(rd.get("s", false)):
				_chord_codes[int(rd["code"])] = true
			if not toggle:
				InputMap.action_add_event(id, event_from_record(rd))
	if _shift_down:
		_block_plain()
	changed.emit()


func is_toggle(id: String) -> bool:
	if not TOGGLE_SETTING.has(id):
		return false
	return str(SettingsRegistry.get_value(str(TOGGLE_SETTING[id]))) == "toggle"


# --- rebinding --------------------------------------------------------------------------------------------------

## Why this record can't be bound ("" if it can).
func reserved_reason(r: Dictionary) -> String:
	if str(r.get("t", "")) == "mouse":
		if CAMERA_BUTTONS.has(int(r.get("btn", 0))):
			return "The left and right mouse buttons and the wheel move the camera"
		return ""
	var code := int(r.get("code", 0))
	if RESERVED_KEYS.has(code) and not bool(r.get("s", false)):
		return "%s (fixed for now)" % RESERVED_KEYS[code]
	if bool(r.get("s", false)) and MODIFIERS.has(code):
		return "A chord needs a key after Shift"
	return ""


## [action, slot] of another bind that uses this record in the same context, or [] if none.
func find_conflict(action: String, slot: int, r: Dictionary) -> Array:
	for id: String in binds:
		var slots: Array = binds[id]
		for i in SLOTS:
			if id == action and i == slot:
				continue
			if same(slots[i], r) and _context(id) == _context(action):
				return [id, i]
	return []


func _context(_id: String) -> String:
	return "gameplay"   # v1: every rebindable action is live while playing (menus use their own fixed keys)


## Puts the record into action's slot. With a conflict: swap = true gives the other action this slot's old bind,
## swap = false clears the other one. Returns "" or the reason it was refused.
func rebind(action: String, slot: int, r: Dictionary, swap: bool = true) -> String:
	if not binds.has(action) or slot < 0 or slot >= SLOTS:
		return "Unknown action"
	if not _valid(r):
		return "Not a key or button"
	var why := reserved_reason(r)
	if why != "":
		return why
	var rec := _clean_record(r)
	var old: Variant = (binds[action] as Array)[slot]
	var c := find_conflict(action, slot, rec)
	if not c.is_empty():
		var other: Array = binds[c[0]]
		other[c[1]] = null
		if swap and old is Dictionary:
			other[c[1]] = (old as Dictionary).duplicate()
	(binds[action] as Array)[slot] = rec
	_after_change()
	return ""


func clear_slot(action: String, slot: int) -> void:
	if binds.has(action) and slot >= 0 and slot < SLOTS:
		(binds[action] as Array)[slot] = null
		_after_change()


func reset_action(action: String) -> void:
	if defaults.has(action):
		binds[action] = (defaults[action] as Array).duplicate(true)
		_after_change()


func reset_all() -> void:
	for id: String in defaults:
		binds[id] = (defaults[id] as Array).duplicate(true)
	_after_change()


func _after_change() -> void:
	_apply_all()
	save_binds()


# --- labels -----------------------------------------------------------------------------------------------------

func action_label(id: String) -> String:
	return str(_labels.get(id, id.capitalize()))


func action_group(id: String) -> String:
	return str(_groups.get(id, ""))


func action_note(id: String) -> String:
	for a: Array in ACTIONS:
		if a[0] == id:
			return str(a[3])
	return ""


func record_text(r: Variant) -> String:
	if not (r is Dictionary):
		return "—"
	var d: Dictionary = r
	if str(d.get("t", "")) == "mouse":
		var b := int(d.get("btn", 0))
		return str(MOUSE_NAMES.get(b, "Mouse %d" % b))
	var code := int(d.get("code", 0))
	var shown := code
	if bool(d.get("p", true)) and DisplayServer.get_name() != "headless":
		var lab := int(DisplayServer.keyboard_get_label_from_physical(code as Key))
		if lab != 0:
			shown = lab
	var t := OS.get_keycode_string(shown as Key)
	t = str({"Escape": "Esc", "NumLock": "Num Lock", "BackSlash": "\\", "Backslash": "\\", "Control": "Ctrl"}.get(t, t))
	if t.length() == 1:
		t = t.to_upper()
	return ("Shift+" if bool(d.get("s", false)) else "") + ("Alt+" if bool(d.get("a", false)) else "") + t


## "W" or "W / Up" for an action (the keys in both slots).
func keys_text(id: String, sep: String = " / ") -> String:
	var parts := PackedStringArray()
	for r: Variant in binds.get(id, []):
		if r != null:
			parts.append(record_text(r))
	return sep.join(parts) if not parts.is_empty() else "(unbound)"


## The first key of an action ("W"), for compact help lines.
func key_text(id: String) -> String:
	for r: Variant in binds.get(id, []):
		if r != null:
			return record_text(r)
	return "(unbound)"


## The F1 help with the live keys. Keeps the phrases region_shell.gd rewrites for a region.
func help_text() -> String:
	var run_note := "run on / off (keep running forward: sprint)" if is_toggle("run") else "run (keep holding: sprint)"
	var guard_note := ("%s  guard on / off" if is_toggle("guard") else "hold %s  guard") % key_text("guard")
	return """IMMERSIVE ANIMA: the hub

%s / %s      forward / back             %s / %s  turn (strafe while the right mouse button is held)
Left drag  swing the camera around you    Right drag  turn and look
Both mouse buttons  walk forward    %s  autorun    Wheel  zoom (all the way in = first person)
%s  first / third person    %s  %s    %s  jump    %s  use (holotable: travel)
%s  attack (tap: combo, hold: heavy)    %s  special    %s  roll    %s
%s  next character    %s at the card station: choose a character    G  god mode (fly anywhere)
%s  flip day and night    %s  back to the real clock
%s  quicksave    %s  quickload    %s  mark this spot    M  map
Right-click  target    Left-click target / %s  act on it    %s  next target    1-0  ability bar    %s / %s / %s  bar sets
%s  skills tab    %s  skill book    %s / %s  magic bolt / ranged shot
%s this help    %s settings    %s performance numbers    Esc menu""" % [
		key_text("move_forward"), key_text("move_back"), key_text("move_left"), key_text("move_right"),
		key_text("autorun"), key_text("third_person"), key_text("run"), run_note, key_text("jump"), key_text("use"),
		key_text("attack"), key_text("special"), key_text("roll"), guard_note,
		key_text("switch_character"), key_text("use"), key_text("night_flip"), key_text("night_clock"),
		key_text("quicksave"), key_text("quickload"), key_text("mark_location"),
		key_text("use"), key_text("target_next"), key_text("bar_set_1"), key_text("bar_set_2"), key_text("bar_set_3"),
		key_text("skills_tab"), key_text("skill_book"), key_text("magic_bolt"), key_text("ranged_shot"),
		key_text("help"), key_text("settings_panel"), key_text("perf_overlay")]


# --- live input: the chord blocker and toggle mode ----------------------------------------------------------------

func _input(event: InputEvent) -> void:
	if event is InputEventKey:
		var k := event as InputEventKey
		if k.echo:
			return
		if k.physical_keycode == KEY_SHIFT:
			_set_shift(k.pressed)
		if k.pressed:
			_toggle_press(event)
	elif event is InputEventMouseButton and (event as InputEventMouseButton).pressed:
		_toggle_press(event)


func _process(_delta: float) -> void:
	# a Shift let go while the window was not looking (alt-tab) must not leave plain keys blocked
	if _shift_down and not Input.is_physical_key_pressed(KEY_SHIFT):
		_set_shift(false)


func _notification(what: int) -> void:
	if what == NOTIFICATION_APPLICATION_FOCUS_OUT:
		_set_shift(false)


func _set_shift(down: bool) -> void:
	if down == _shift_down:
		return
	_shift_down = down
	if down:
		_block_plain()
	else:
		_unblock_plain()


func _block_plain() -> void:
	_unblock_plain()
	if _chord_codes.is_empty():
		return
	for id: String in binds:
		if is_toggle(id) or not InputMap.has_action(id):
			continue
		for ev: InputEvent in InputMap.action_get_events(id):
			if not (ev is InputEventKey):
				continue
			var k := ev as InputEventKey
			if k.shift_pressed or not _chord_codes.has(int(k.physical_keycode)):
				continue
			InputMap.action_erase_event(id, ev)
			_blocked.append([id, ev])
			if Input.is_action_pressed(id):
				Input.action_release(id)


func _unblock_plain() -> void:
	for b: Array in _blocked:
		if InputMap.has_action(b[0]):
			InputMap.action_add_event(b[0], b[1])
	_blocked.clear()


## Number of plain binds taken out of the input map right now (tests).
func blocked_count() -> int:
	return _blocked.size()


func _toggle_press(event: InputEvent) -> void:
	if get_tree().paused:
		return
	var r := record_from_event(event)
	if r.is_empty():
		return
	for id: String in TOGGLE_SETTING:
		if not is_toggle(id):
			continue
		for b: Variant in binds.get(id, []):
			if b is Dictionary and _record_hits(b, r):
				var on := not bool(_toggled.get(id, false))
				_toggled[id] = on
				if on:
					Input.action_press(id)
				else:
					Input.action_release(id)
				return


## A pressed event hits a bind: same key or button; a Shift chord bind needs Shift, a plain bind ignores it.
func _record_hits(bind: Dictionary, pressed: Dictionary) -> bool:
	if str(bind.get("t", "")) != str(pressed.get("t", "")):
		return false
	if str(bind.get("t", "")) == "mouse":
		return int(bind.get("btn", -1)) == int(pressed.get("btn", -2))
	if int(bind.get("code", -1)) != int(pressed.get("code", -2)):
		return false
	if bool(bind.get("a", false)) != bool(pressed.get("a", false)):
		return false
	return not bool(bind.get("s", false)) or bool(pressed.get("s", false))


func is_toggled_on(id: String) -> bool:
	return bool(_toggled.get(id, false))
