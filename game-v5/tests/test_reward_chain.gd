extends SceneTree
## Codex review #36 finding 8 (2026-10-29): two unclaimed equipment choices (MQ01_06 and MQ02_06).
## Checks: offering MQ02's then closing it goes on to MQ01's; choosing MQ01's claims it and does NOT bring the closed
## MQ02 window straight back; asking again (offer_pending_reward, as the pack / inn do) offers MQ02 again.
## Prints CHAIN RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")


func _initialize() -> void:
	_run.call_deferred()


func _title(L: RefCounted) -> String:
	var s: Dictionary = L.dialogue().get("session")
	return str(s.get("title", "")) if str(s.get("kind", "")) == "prompt" else ""


func _run() -> void:
	var L := Lib.new(self, "CHAIN")
	if not await L.load_scene():
		_finish(L)
		return
	await L.choose_origin_first()
	var c: Node = L.campaign()
	for st: String in ["MQ01_06", "MQ02_06"]:
		c.call("pay_stage", st, "test:" + st)
		L.check(not (c.pending_choice(str(c.receipt_key(st))) as Dictionary).is_empty(), "%s choice pending" % st)
	L.op.call("offer_reward_fresh", "MQ02_06")
	await L.frames(2)
	L.check(_title(L).contains("MQ02"), "MQ02 reward offered first (%s)" % _title(L))
	L.dialogue().call("close")
	await L.frames(3)
	L.check(_title(L).contains("MQ01"), "closing MQ02 goes on to MQ01 (%s)" % _title(L))
	var ids: Array = L.prompt_ids()
	if not ids.is_empty():
		await L.choose(str(ids[0]))
	await L.frames(3)
	L.check((c.pending_choice(str(c.receipt_key("MQ01_06"))) as Dictionary).is_empty(), "MQ01 reward claimed")
	L.check(not bool(L.dialogue().call("busy")), "the closed MQ02 window does not pop straight back (%s)" % _title(L))
	L.op.call("offer_pending_reward")
	await L.frames(2)
	L.check(_title(L).contains("MQ02"), "asking again offers MQ02 (%s)" % _title(L))
	_finish(L)


func _finish(L: RefCounted) -> void:
	var fails: PackedStringArray = L.get("fails")
	print("CHAIN failed=", fails.size(), " ", fails)
	print("CHAIN RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
