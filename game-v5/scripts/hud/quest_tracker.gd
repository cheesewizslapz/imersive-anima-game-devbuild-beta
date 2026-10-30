extends PanelContainer
## First-playable S4 (2026-10-29): the quest tracker, after v4.3 hud/widgets/quest_tracker.gd (title, objective
## lines, counter) but fed directly by quest_runner.gd (beat_changed / progress_made) and campaign_state.gd
## (state_changed) instead of UiState. Shows the active beat's title, objective and count, and any quest that is
## OFFERED but not accepted (MQ02 after MQ01, MQ03 after the inn night: 55:79 - offered, never auto-accepted).

const Style := preload("res://scripts/hud/hud_style.gd")
const QUESTS: Array[String] = ["MQ01", "MQ02", "MQ03"]

var quest: Node = null        ## quest_runner.gd
var _title: Label
var _body: Label
var _offer: Label
var _side: Label
var _tick: float = 0.0
var lines: Dictionary = {}    ## {title, body, offered: Array} (tests read it)


func _init() -> void:
	name = "QuestTracker"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_theme_stylebox_override("panel", Style.panel(Style.PANEL, Style.EDGE, 10))


func _ready() -> void:
	var box := VBoxContainer.new()
	box.mouse_filter = Control.MOUSE_FILTER_IGNORE
	box.custom_minimum_size = Vector2(380, 0)
	add_child(box)
	_title = Style.label(17, Color(0.95, 0.82, 0.5))
	_title.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_title)
	_body = Style.label(15)
	_body.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_body)
	_offer = Style.label(14, Color(0.7, 0.85, 1.0))
	_offer.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_offer)
	# 2026-10-30 side quests (scripts/quest/side_quest.gd): title and current stage of each active side quest.
	_side = Style.label(14, Color(0.86, 0.9, 0.82))
	_side.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	box.add_child(_side)
	refresh()


func bind(p_quest: Node, campaign: Node) -> void:
	quest = p_quest
	if quest != null:
		quest.connect("beat_changed", func(_b: String) -> void: refresh())
		quest.connect("progress_made", func(_b: String, _t: String) -> void: refresh())
	if campaign != null:
		campaign.connect("state_changed", func(_r: int) -> void: refresh())
	refresh()


func refresh() -> void:
	if _title == null:
		return
	if quest == null:
		lines = {"title": "", "body": "", "offered": []}
	else:
		var t: Dictionary = quest.call("tracker")
		var body := str(t.get("text", ""))
		if str(t.get("count", "")) != "":
			body += "   (%s)" % str(t.count)
		var offered: Array = []
		for q: String in QUESTS:
			if str(quest.call("quest_state", q)) == "offered":
				offered.append(q)
		lines = {"title": str(t.get("title", "")), "body": body, "offered": offered}
	_title.text = str(lines.title)
	_body.text = str(lines.body)
	_body.visible = str(lines.body) != ""
	var offers: Array[String] = []
	for q: Variant in lines.offered:
		offers.append("Offered: %s (not accepted)" % str(q))
	var sides: Array[String] = []
	var side_rows: Array = []
	if is_inside_tree():
		for n: Node in get_tree().get_nodes_in_group(&"side_quest"):
			var e: Dictionary = n.call("tracker_entry")
			if e.has("title"):
				sides.append("%s\n   %s" % [str(e.title), str(e.text)])
				side_rows.append(e)
			elif e.has("offered"):
				offers.append("Offered: %s (not accepted)" % str(e.offered))
	lines["sides"] = side_rows
	_offer.text = "\n".join(offers)
	_offer.visible = not offers.is_empty()
	_side.text = "\n".join(sides)
	_side.visible = not sides.is_empty()


## Side-quest counts are recounts of the bag, which change without a campaign revision.
func _process(delta: float) -> void:
	_tick -= delta
	if _tick <= 0.0:
		_tick = 0.5
		refresh()
