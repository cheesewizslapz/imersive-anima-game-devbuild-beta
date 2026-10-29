extends Node
## First-playable S4 (2026-10-29): hooks the rough HUD widgets onto the opening (MQ01 + MQ02) and feeds them directly.
## Added by one line in pilot.gd after the S3 hook. Builds nothing when the opening is off (captures, perf, GPU jobs).
## It replaces the two S2/S3 text stand-ins (STANDIN_Objective panel, STANDIN_CombatHUD label) by hiding them; their
## content moves here: objective -> quest tracker, target/auto-attack -> target frame, Resolve and free points -> player
## frame, "Regroup wagon: press G" -> a system hint, "Offered: MQ03" -> quest tracker.
## The whole HUD root is named STANDIN_HUD: the look is a stand-in until the HUD art pass.

const Style := preload("res://scripts/hud/hud_style.gd")
const XPBar := preload("res://scripts/hud/xp_bar.gd")
const QuestTracker := preload("res://scripts/hud/quest_tracker.gd")
const UnitFrame := preload("res://scripts/hud/unit_frame.gd")
const CombatText := preload("res://scripts/hud/combat_text.gd")
const Notify := preload("res://scripts/hud/notify.gd")
const ActionBar := preload("res://scripts/hud/action_bar.gd")
const MeleeScript := preload("res://scripts/combat/player_melee.gd")
const CLASS_NAMES := {"CL01": "Warrior"}

var active: bool = false
var host: Node = null
var op: Node = null          ## OpeningMQ01
var op2: Node = null         ## OpeningMQ02
var campaign: Node = null
var melee: Node = null
var root: Control = null
var xp_bar: Control = null
var tracker: Control = null
var player_frame: Control = null
var target_frame: Control = null
var combat_text: Control = null
var notify: Control = null
var action_bar: Control = null


func _init() -> void:
	name = "FirstPlayableHUD"


func setup(pilot: Node) -> void:
	host = pilot
	op = pilot.get_node_or_null(^"OpeningMQ01")
	op2 = pilot.get_node_or_null(^"OpeningMQ02")
	if op == null or not bool(op.get("active")):
		set_process(false)
		return
	active = true
	campaign = op.get("campaign")
	melee = op2.get("melee") if op2 != null and bool(op2.get("active")) else null
	var layer: CanvasLayer = op.get("layer")
	root = Control.new()
	root.name = "STANDIN_HUD"
	root.mouse_filter = Control.MOUSE_FILTER_IGNORE
	root.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(root)
	layer.move_child(root, 0)   # under the dialogue panel, toasts and the fade
	_hide_old_standins()
	# Order = draw order: combat numbers lowest.
	combat_text = CombatText.new()
	root.add_child(combat_text)
	combat_text.bind(melee, op.get("graves"), func() -> Node3D: return host.get("player"))
	xp_bar = XPBar.new()
	xp_bar.anchor_left = 0.0
	xp_bar.anchor_right = 1.0
	xp_bar.anchor_top = 1.0
	xp_bar.anchor_bottom = 1.0
	xp_bar.offset_left = 8
	xp_bar.offset_right = -8
	xp_bar.offset_top = -22
	xp_bar.offset_bottom = -6
	root.add_child(xp_bar)
	xp_bar.bind(campaign.class_progress)
	action_bar = ActionBar.new()
	action_bar.anchor_left = 0.5
	action_bar.anchor_right = 0.5
	action_bar.anchor_top = 1.0
	action_bar.anchor_bottom = 1.0
	action_bar.offset_left = -330
	action_bar.offset_right = 330
	action_bar.offset_top = -150
	action_bar.offset_bottom = -28
	action_bar.grow_vertical = Control.GROW_DIRECTION_BEGIN
	root.add_child(action_bar)
	action_bar.bind(melee, MeleeScript.NAMES)
	tracker = QuestTracker.new()
	tracker.anchor_left = 1.0
	tracker.anchor_right = 1.0
	tracker.offset_left = -430
	tracker.offset_right = -20
	tracker.offset_top = 20
	tracker.grow_horizontal = Control.GROW_DIRECTION_BEGIN
	root.add_child(tracker)
	tracker.bind(op.get("quest"), campaign)
	player_frame = UnitFrame.new()
	player_frame.name = "PlayerFrame"
	player_frame.position = Vector2(20, 130)
	root.add_child(player_frame)
	player_frame.bind(_player_data)
	target_frame = UnitFrame.new()
	target_frame.name = "TargetFrame"
	target_frame.position = Vector2(300, 130)
	root.add_child(target_frame)
	target_frame.bind(_target_data)
	notify = Notify.new()
	root.add_child(notify)
	notify.bind_progress(campaign.class_progress, campaign.wallet)


func _hide_old_standins() -> void:
	var lbl: Label = op.get("objective_label")
	if lbl != null and lbl.get_parent() is Control:
		(lbl.get_parent() as Control).visible = false
	if op2 != null and op2.get("hud") != null:
		(op2.get("hud") as Control).visible = false


func _player_data() -> Dictionary:
	if op == null or campaign == null:
		return {}
	var cp: Node = campaign.class_progress
	var status: Array[String] = ["Purse " + Style.coins(int(campaign.wallet.copper))]
	if melee != null:
		var free := int(melee.call("points_total")) - int(melee.call("points_spent"))
		if free > 0:
			status.append("Points free: %d (N)" % free)
		if bool(melee.get("auto_attack")):
			status.append("Auto-attack on")
	return {"name": "You (%s)" % str(CLASS_NAMES.get(str(cp.get("class_id")), str(cp.get("class_id")))), "level": int(cp.call("level")),
		"hp": int(op.get("hp")), "max_hp": int(op.get("max_hp")), "res": int(cp.get("resource")), "res_max": int(cp.call("resource_max")),
		"res_name": "Resolve", "status": "   ".join(status)}


func _target_data() -> Dictionary:
	if melee == null or not bool(melee.call("target_valid")):
		return {}
	var t: Node3D = melee.get("target")
	return {"name": str(t.get("display_name")), "level": int(t.get("level")), "hp": int(t.get("hp")), "max_hp": int(t.get("max_hp")),
		"res_max": 0, "status": str(t.get("state"))}


func _process(_delta: float) -> void:
	if not active or notify == null:
		return
	if op2 != null and bool(op2.get("regroup_available")):
		notify.set_hint("regroup", "Regroup wagon: press G")
	else:
		notify.clear_hint("regroup")


## Every widget this hookup built (hud_smoke reads it).
func widgets() -> Dictionary:
	return {"xp_bar": xp_bar, "quest_tracker": tracker, "player_frame": player_frame, "target_frame": target_frame,
		"combat_text": combat_text, "notify": notify, "action_bar": action_bar}
