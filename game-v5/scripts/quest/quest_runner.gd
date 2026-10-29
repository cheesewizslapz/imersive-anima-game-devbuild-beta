extends Node
## Quest runner (first-playable S2, 2026-10-29). A lean rewrite of v4.3 scripts/campaign/quest_runner.gd: no autoloads,
## no stage scripts; it drives the 17 opening beats (data/campaign/opening_build_beats.json) and the main-quest stages
## (main_quest_stages.json) through CampaignState.submit only, so every change is one revision and one checkpoint.
## Objective of each beat: data/campaign/opening_beat_objectives.json (PROVISIONAL mapping of the canon action text).
## Handled types: talk, interact, choose, goto, rest, survive, kill, collect, escort. Each is "report a target id";
## a beat completes when `count` different targets of its list were reported while its requires_all flags hold.
##
## report(type, target, extra) is the only entry: progress is a flag "<beat>:<target>" (so it survives a reload);
## the completing report submits ONE batch: the extra commands (a choice, a kit grant ...), the beat's grants_flags,
## the stage receipt when completes_stage (CampaignState.stage_grant_command: XP/copper/C choice, paid once), the
## quest-complete flag and the next quest's OFFER flag (never accepted automatically), the next beat and its site.
## Request ids are deterministic ("beat:OPEN05:done"), so a repeated or stale event returns the stored result and
## grants nothing twice.

signal beat_changed(beat: String)
signal beat_completed(beat: String, result: Dictionary)
signal progress_made(beat: String, target: String)

const BEATS := "res://data/campaign/opening_build_beats.json"
const STAGES := "res://data/campaign/main_quest_stages.json"
const OBJECTIVES := "res://data/campaign/opening_beat_objectives.json"
const TYPES: Array[String] = ["talk", "interact", "choose", "goto", "rest", "survive", "kill", "collect", "escort"]
const END_BEAT := "OPEN_DONE"

var campaign: Node = null
var beats: Dictionary = {}       ## id -> beat row
var order: Array[String] = []    ## beat ids in canon order
var stages: Dictionary = {}      ## id -> stage row
var objectives: Dictionary = {}  ## beat -> {type, targets, count, text}


func _init() -> void:
	name = "QuestRunner"
	for r: Variant in _json(BEATS):
		beats[str(r.id)] = r
	var rows: Array = _json(BEATS)
	rows.sort_custom(func(a: Variant, b: Variant) -> bool: return int(a.order) < int(b.order))
	for r: Variant in rows:
		order.append(str(r.id))
	for r: Variant in _json(STAGES):
		stages[str(r.id)] = r
	var o: Variant = _json(OBJECTIVES)
	if o is Dictionary:
		objectives = (o as Dictionary).get("beats", {})


static func _json(path: String) -> Variant:
	var j := JSON.new()
	if j.parse(FileAccess.get_file_as_string(path)) != OK:
		push_error("QuestRunner: cannot read " + path)
		return []
	return j.data


func setup(p_campaign: Node) -> void:
	campaign = p_campaign


# --- reading ------------------------------------------------------------------------------------------------------

func active_beat() -> String:
	return str(campaign.state.get("active_beat", order[0])) if campaign != null else ""


func beat_row(beat: String = "") -> Dictionary:
	return beats.get(beat if beat != "" else active_beat(), {})


func objective(beat: String = "") -> Dictionary:
	return objectives.get(beat if beat != "" else active_beat(), {})


func requires_ok(beat: String) -> bool:
	for f: Variant in beat_row(beat).get("requires_all", []):
		if not campaign.flag(str(f)):
			return false
	return true


func done_targets(beat: String = "") -> Array[String]:
	var b := beat if beat != "" else active_beat()
	var out: Array[String] = []
	for t: Variant in objective(b).get("targets", []):
		if campaign.flag("%s:%s" % [b, t]):
			out.append(str(t))
	return out


func next_beat(beat: String) -> String:
	var i := order.find(beat)
	return order[i + 1] if i >= 0 and i + 1 < order.size() else END_BEAT


func quest_of(beat: String) -> String:
	return str(beat_row(beat).get("quest", ""))


## The tracker line for the HUD: quest, stage objective and this beat's own text with its count.
func tracker() -> Dictionary:
	var b := active_beat()
	if b == END_BEAT or not beats.has(b):
		return {"beat": b, "quest": "", "title": "Opening complete", "text": "", "count": ""}
	var ob := objective(b)
	var st: Dictionary = stages.get(str(beat_row(b).get("stage", "")), {})
	var need := int(ob.get("count", 1))
	return {"beat": b, "quest": quest_of(b), "title": "%s  %s" % [quest_of(b), str(beat_row(b).get("name", ""))],
		"stage_text": str(st.get("objective", "")), "text": str(ob.get("text", "")),
		"count": ("%d / %d" % [done_targets(b).size(), need]) if need > 1 else ""}


func quest_state(quest: String) -> String:
	if campaign.flag(quest + "_complete"):
		return "complete"
	if campaign.flag(quest + "_accepted"):
		return "accepted"
	if campaign.flag(quest + "_offered"):
		return "offered"
	return "none"


# --- the one entry ------------------------------------------------------------------------------------------------

## Reports that the player did `type` at `target` for the active beat. Returns the submit result plus
## {"completed": bool}; {"ok": false, "reason": ...} when it does not apply (wrong beat/type/target, requirements).
## extra: commands that ride in the same revision (only when this report changes something).
func report(type: String, target: String, extra: Array = []) -> Dictionary:
	if campaign == null:
		return {"ok": false, "reason": "no_campaign"}
	if not TYPES.has(type):
		return {"ok": false, "reason": "unsupported_type"}
	var b := active_beat()
	var ob := objective(b)
	if ob.is_empty():
		return {"ok": false, "reason": "no_active_beat"}
	if str(ob.get("type", "")) != type or not (ob.get("targets", []) as Array).has(target):
		return {"ok": false, "reason": "not_this_objective", "beat": b}
	if not requires_ok(b):
		return {"ok": false, "reason": "requirements_missing", "beat": b}
	var have := done_targets(b)
	var progress_flag := "%s:%s" % [b, target]
	var cmds: Array = extra.duplicate(true)
	if not have.has(target):
		cmds.append({"type": "flag", "flag": progress_flag, "value": true})
		have.append(target)
	var completes := have.size() >= int(ob.get("count", 1))
	if not completes:
		if cmds.is_empty():
			return {"ok": true, "completed": false, "duplicate": true}
		var r: Dictionary = campaign.submit_now("beat:%s:prog:%s" % [b, target], {"type": "batch", "commands": cmds})
		r["completed"] = false
		progress_made.emit(b, target)
		return r
	cmds.append_array(completion_commands(b))
	var res: Dictionary = campaign.submit_now("beat:%s:done" % b, {"type": "batch", "commands": cmds})
	res["completed"] = bool(res.get("ok", false))
	if res.completed:
		beat_completed.emit(b, res)
		beat_changed.emit(active_beat())
	return res


## The commands that close a beat: flags, stage receipt, quest complete/offer flags, next beat and site.
func completion_commands(b: String) -> Array:
	var row := beat_row(b)
	var cmds: Array = []
	for f: Variant in row.get("grants_flags", []):
		cmds.append({"type": "flag", "flag": str(f), "value": true})
	var quest := quest_of(b)
	if not campaign.flag(quest + "_accepted"):
		cmds.append({"type": "flag", "flag": quest + "_accepted", "value": true})
	if bool(row.get("completes_stage", false)):
		var g: Dictionary = campaign.stage_grant_command(str(row.stage))
		if not g.is_empty():
			cmds.append(g)
	var nb := next_beat(b)
	if nb == END_BEAT or quest_of(nb) != quest:
		cmds.append({"type": "flag", "flag": quest + "_complete", "value": true})
		var nq := "MQ%02d" % (int(quest.substr(2)) + 1)
		cmds.append({"type": "flag", "flag": nq + "_offered", "value": true})
	cmds.append({"type": "beat", "beat": nb})
	if beats.has(nb):
		cmds.append({"type": "site", "site": str(beats[nb].site)})
	return cmds


## Accepts an offered quest (an explicit player act; never automatic, 55:79).
func accept(quest: String) -> Dictionary:
	if quest_state(quest) != "offered":
		return {"ok": false, "reason": "not_offered"}
	return campaign.submit_now("accept:" + quest, {"type": "flag", "flag": quest + "_accepted", "value": true})
