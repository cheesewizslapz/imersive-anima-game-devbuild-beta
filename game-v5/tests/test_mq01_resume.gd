extends SceneTree
## First-playable S2 job "mq01_resume": play to OPEN05 (one trail marker done, the OPEN04 farewell paused after one
## line), free the whole pilot scene, load a NEW one from the same profile and check nothing moved: beat, flags,
## choices, dialogue cursors, receipts, XP and revision; the player is put back at the trail; the done marker stays
## done and the other one completes the beat without a second payment.
## Prints MQ01RESUME RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "MQ01RESUME")
	if not await L.load_scene():
		_finish(L)
		return
	await L.choose_origin_first()
	await L.use_at("ROLE_PARENT_A")
	await L.advance_all()
	await L.use_at("OPEN_PACK")
	await L.advance_all()
	await L.use_at("OPEN_KEEPSAKE_SHELF")
	await L.choose("letter")
	await L.advance_all()
	# OPEN04 farewell: deliver one line, then pause (Esc) -> cursor {next: 1, done: false}.
	await L.use_at("ROLE_PARENT_B")
	L.check(L.busy(), "farewell conversation opened")
	L.dialogue().call("advance")
	await L.frames(1)
	L.dialogue().call("close")
	await L.frames(1)
	await L.teleport(Vector3(0, float(L.op.get("sites").call("ground", 0.0, 2.5)), 2.5))
	await L.walk([Vector3(0, 0, 6), Vector3(0, 0, 12)])
	await L.wait_beat("OPEN05", 5.0)
	await L.use_at("OPEN_CAMP_WATER")
	var c: Node = L.campaign()
	var before: Dictionary = c.state.duplicate(true)
	var xp0 := L.xp()
	L.check(str(before.active_beat) == "OPEN05", "saved at OPEN05")
	L.check(int((before.dialogue_cursors as Dictionary).get("OPEN04", {}).get("next", -1)) == 1, "OPEN04 cursor at line 1 before reload")
	L.check(int(c.get("checkpoints_written")) > 0 and not bool(c.get("save_pending")), "checkpoints written, none pending")
	await L.unload_scene()
	# --- a fresh scene from the same profile ---
	if not await L.load_scene():
		_finish(L)
		return
	c = L.campaign()
	L.check(str(c.get("last_load_from")) == "main", "reloaded from the main checkpoint (%s)" % str(c.get("last_load_from")))
	for k: String in ["active_beat", "flags", "choices", "dialogue_cursors", "receipts", "revision", "run_id", "character_uid", "checkpoint_site"]:
		# Both sides through JSON once: a reloaded save holds whole numbers as floats (1 -> 1.0), same value.
		L.check(_norm(c.state.get(k)) == _norm(before.get(k)), "%s unchanged after reload" % k)
	L.check(L.xp() == xp0 and xp0 == 120, "class XP unchanged (%d)" % L.xp())
	L.check(not L.busy(), "no origin prompt on a resumed profile")
	L.check((L.op.get("npcs") as Dictionary).size() == 4, "family rebuilt from the saved origin")
	var trail: Vector3 = L.pos("SITE_OPEN_TRAIL")
	L.check(L.player().global_position.distance_to(trail) < 6.0, "player placed back at the trail (%.1f m)" % L.player().global_position.distance_to(trail))
	L.check((L.quest().call("done_targets", "OPEN05") as Array) == ["OPEN_CAMP_WATER"], "water marker still done")
	await L.use_at("OPEN_CAMP_SHELTER")
	L.check(L.beat() == "OPEN06" and L.xp() == 220, "the other marker completes OPEN05 once (xp %d)" % L.xp())
	# The paused farewell resumes at its next undelivered line, after the short resume acknowledgement.
	var d: Node = L.dialogue()
	var ex: Array = d.call("exchange", "OPEN04", "first")
	d.call("talk", "OPEN04")
	L.check(str(d.call("current_text")) == str((d.call("state_line", "OPEN04", "resume") as Dictionary).get("line", "?")), "resume acknowledgement shown first")
	d.call("advance")
	L.check(ex.size() == 2 and str(d.call("current_text")) == str(ex[1].line), "then line 2 of the farewell, not line 1")
	d.call("advance")
	L.check(not L.busy() and bool(c.state.dialogue_cursors.OPEN04.done), "farewell finished, cursor done")
	_finish(L)


func _norm(v: Variant) -> String:
	return JSON.stringify(JSON.parse_string(JSON.stringify(v)), "", true)


func _finish(L: RefCounted) -> void:
	var fails: PackedStringArray = L.get("fails")
	print("MQ01RESUME failed=", fails.size(), " ", fails)
	print("MQ01RESUME RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
