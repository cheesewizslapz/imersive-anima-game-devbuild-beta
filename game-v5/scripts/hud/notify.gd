extends Control
## First-playable S4 (2026-10-29): a slim Notify (the v4.3 ui/notify.gd is 345 lines with queues, sounds and a
## theme; this keeps only its three lanes). Lanes:
##   system - top centre: level-ups, unlocks, persistent hints (e.g. "Regroup wagon: press G")
##   toast  - upper centre: rewards (copper, items pending)
##   xp     - lower centre, above the action bar: "+120 XP"
## Fed directly by class_progress.gd and wallet.gd signals (bind_progress) and by any caller (push / set_hint).

const Style := preload("res://scripts/hud/hud_style.gd")
const LANES := {"system": [150.0, 19, Color(0.95, 0.82, 0.5)], "toast": [230.0, 17, Color(0.92, 0.9, 0.85)], "xp": [-230.0, 16, Color(0.85, 0.75, 1.0)]}
const LIFE := {"system": 4.0, "toast": 3.5, "xp": 2.5}
const MAX_PER_LANE := 4

var lanes: Dictionary = {}     ## lane -> VBoxContainer
var live: Array = []           ## {lane, label, left}
var hints: Dictionary = {}     ## hint id -> Label (stays until clear_hint)
var history: Dictionary = {"system": [], "toast": [], "xp": []}   ## every message pushed (tests read it)


func _init() -> void:
	name = "Notify"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)   # whole screen (the plain preset left it 0x0, 2026-10-29)


func _ready() -> void:
	for lane: String in LANES:
		var cfg: Array = LANES[lane]
		var box := VBoxContainer.new()
		box.name = "Lane_" + lane
		box.mouse_filter = Control.MOUSE_FILTER_IGNORE
		box.alignment = BoxContainer.ALIGNMENT_CENTER
		box.anchor_left = 0.5
		box.anchor_right = 0.5
		box.offset_left = -360
		box.offset_right = 360
		var y := float(cfg[0])
		if y < 0.0:
			box.anchor_top = 1.0
			box.anchor_bottom = 1.0
			box.grow_vertical = Control.GROW_DIRECTION_BEGIN
			box.offset_top = y
			box.offset_bottom = y
		else:
			box.offset_top = y
		add_child(box)
		lanes[lane] = box


func bind_progress(progress: Node, wallet: Node) -> void:
	if progress != null:
		progress.connect("class_xp_gained", func(amount: int, _r: String) -> void:
			if amount > 0:
				push("xp", "+%s XP" % Style.num(amount)))
		progress.connect("class_level_up", func(lv: int) -> void:
			push("system", "Level %d reached" % lv))
	if wallet != null:
		wallet.connect("copper_changed", func(_total: int, delta: int, _r: String) -> void:
			if delta > 0:
				push("toast", "Received %s" % Style.coins(delta)))
		wallet.connect("pending_changed", func() -> void:
			if not (wallet.get("pending") as Dictionary).is_empty():
				push("toast", "A reward is waiting to be claimed"))


func push(lane: String, text: String, seconds: float = -1.0) -> void:
	if not LANES.has(lane):
		lane = "system"
	(history[lane] as Array).append(text)
	var box: VBoxContainer = lanes.get(lane)
	if box == null:
		return
	var cfg: Array = LANES[lane]
	var l := Style.label(int(cfg[1]), cfg[2])
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text = text
	box.add_child(l)
	live.append({"lane": lane, "label": l, "left": seconds if seconds > 0.0 else float(LIFE[lane])})
	var mine := live.filter(func(e: Dictionary) -> bool: return e.lane == lane)
	if mine.size() > MAX_PER_LANE:
		var old: Dictionary = mine[0]
		(old.label as Label).queue_free()
		live.erase(old)


## A message that stays in the system lane until clear_hint(id).
func set_hint(id: String, text: String) -> void:
	if hints.has(id):
		(hints[id] as Label).text = text
		return
	var l := Style.label(18, Color(0.95, 0.82, 0.5))
	l.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	l.text = text
	var box: VBoxContainer = lanes.get("system")
	if box != null:
		box.add_child(l)
	hints[id] = l
	(history.system as Array).append(text)


func clear_hint(id: String) -> void:
	if hints.has(id):
		(hints[id] as Label).queue_free()
		hints.erase(id)


func _process(delta: float) -> void:
	for i: int in range(live.size() - 1, -1, -1):
		var e: Dictionary = live[i]
		e.left = float(e.left) - delta
		var l: Label = e.label
		if float(e.left) <= 0.0:
			l.queue_free()
			live.remove_at(i)
		elif float(e.left) < 0.6:
			l.modulate.a = float(e.left) / 0.6
