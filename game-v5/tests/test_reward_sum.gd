extends SceneTree
## First-playable S1 job "reward_sum" (OPEN_TEST18): the twelve stage receipts carry exactly MQ01 774 XP / 12,000
## copper and MQ02 2,044 XP / 16,000 copper, and paying them all through CampaignState gives 2,818 XP (level 8) and
## 28,000 copper once, with the two C equipment choices kept pending. Prints REWARD RESULT PASS|FAIL.
const CampaignState := preload("res://scripts/core/campaign_state.gd")
var fails := PackedStringArray()
func _initialize() -> void:_run.call_deferred()
func _eq(what: String, got: Variant, want: Variant) -> void:
	if got != want:fails.append("%s: got %s want %s" % [what, str(got), str(want)])
func _run() -> void:
	var cs = CampaignState.new()
	cs.root_dir = "user://test_reward_sum/"
	root.add_child(cs)
	cs.open_profile("rs")
	var sums := {"MQ01": [0, 0], "MQ02": [0, 0]}
	var stages: Array = cs.reward_rows().keys()
	stages.sort()
	_eq("stage count", stages.size(), 12)
	for st in stages:
		var r: Dictionary = cs.reward_rows()[st]
		var q: String = st.substr(0, 4)
		sums[q][0] += int(r.class_xp);sums[q][1] += int(r.currency_copper)
		if str(r.receipt_key) != "character_id:campaign_run:" + st:fails.append("receipt key " + st)
	_eq("MQ01 data", sums.MQ01, [774, 12000]);_eq("MQ02 data", sums.MQ02, [2044, 16000])
	for st in stages:
		var o: Dictionary = cs.pay_stage(st)
		if not o.ok:fails.append("pay %s: %s" % [st, o.get("reason")])
	_eq("paid xp", cs.class_progress.xp, 2818);_eq("level", cs.class_progress.level(), 8)
	_eq("copper", cs.wallet.copper, 28000);_eq("pending choices", cs.wallet.pending.size(), 2)
	for st in stages:
		var o: Dictionary = cs.submit_now("again:" + st, cs.stage_grant_command(st))
		if o.ok:fails.append("second pay accepted " + st)
	_eq("xp after repeats", cs.class_progress.xp, 2818);_eq("copper after repeats", cs.wallet.copper, 28000)
	print("REWARD MQ01=", sums.MQ01, " MQ02=", sums.MQ02, " xp=", cs.class_progress.xp, " level=", cs.class_progress.level(), " copper=", cs.wallet.copper, " (", cs.wallet.format(cs.wallet.copper), ") pending=", cs.wallet.pending.keys())
	cs.queue_free()
	print("REWARD failed=", fails.size(), " ", fails)
	print("REWARD RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
