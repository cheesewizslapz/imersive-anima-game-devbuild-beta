extends SceneTree
## First-playable S4 job "hud_smoke": every HUD widget instantiates on its own (unbound, no crash) and inside the real
## pilot scene (bound by FirstPlayableHUD under STANDIN_HUD); the S2/S3 text stand-ins are hidden; the XP bar, quest
## tracker, player frame, notify lanes and combat numbers follow the real systems; every empty or not-owned action
## slot, every stance pip and every companion command reports "unavailable", and activating one changes no XP,
## copper or bag (OPEN_EXTRA_17, action part).
## Prints HUDSMOKE RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")
const SCRIPTS := ["res://scripts/hud/xp_bar.gd", "res://scripts/hud/quest_tracker.gd", "res://scripts/hud/unit_frame.gd",
	"res://scripts/hud/combat_text.gd", "res://scripts/hud/notify.gd", "res://scripts/hud/action_bar.gd"]


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "HUDSMOKE")
	# 1. Each widget alone, unbound.
	var holder := Control.new()
	root.add_child(holder)
	for path: String in SCRIPTS:
		var lone: Control = (load(path) as GDScript).new()
		holder.add_child(lone)
		L.check(lone.is_inside_tree(), "standalone %s instantiates" % path.get_file())
	await L.frames(3)
	var lone_bar: Node = holder.get_child(5)
	var lone_unavail := 0
	for row: String in ["main", "secondary", "stance", "command"]:
		for i: int in (12 if row in ["main", "secondary"] else (4 if row == "stance" else 6)):
			if not bool((lone_bar.call("slot_report", row, i) as Dictionary).get("available", true)):
				lone_unavail += 1
	L.check(lone_unavail == 34, "unbound action bar: all 34 slots report unavailable (%d)" % lone_unavail)
	holder.queue_free()
	await L.frames(2)
	# 2. In the real scene.
	if not await L.load_scene():
		_finish(L)
		return
	var hud: Node = L.scene.get_node_or_null("FirstPlayableHUD")
	L.check(hud != null and bool(hud.get("active")), "FirstPlayableHUD active")
	if hud == null:
		_finish(L)
		return
	var w: Dictionary = hud.call("widgets")
	for k: String in w:
		var n: Control = w[k]
		L.check(n != null and n.is_inside_tree() and str(n.get_parent().name) == "STANDIN_HUD", "%s built under STANDIN_HUD" % k)
	L.check(not (L.op.get("objective_label") as Label).get_parent().visible, "S2 STANDIN_Objective panel hidden (tracker replaces it)")
	L.check(not (L.op2().get("hud") as Label).visible, "S3 STANDIN_CombatHUD label hidden")
	var c: Node = L.campaign()
	var xb: Node = w.xp_bar
	L.check(str(xb.get("shown_text")).begins_with("Level 1") and str(xb.get("shown_text")).contains("0 / 219 XP"), "XP bar: Level 1, 0 / 219 (%s)" % str(xb.get("shown_text")))
	# Tracker follows the runner.
	var qt: Node = w.quest_tracker
	var t: Dictionary = L.quest().call("tracker")
	L.check(str((qt.get("lines") as Dictionary).get("title", "")) == str(t.title) and str(t.title).contains("MQ01"), "tracker shows the active beat (%s)" % str(t.title))
	# Action bar against the real melee state at level 1.
	var bar: Node = w.action_bar
	var m: Node = L.melee()
	var avail: Array[String] = []
	var unavail := 0
	for row: String in ["main", "secondary"]:
		for i: int in 12:
			var st: Dictionary = bar.call("slot_report", row, i)
			var direct: Dictionary = m.call("slot_state", i, row == "secondary")
			L.check(bool(st.get("available", false)) == bool(direct.get("available", false)), "%s slot %d matches melee slot_state" % [row, i])
			if bool(st.available):
				avail.append(str(st.ability))
			else:
				unavail += 1
				L.check(str(st.get("reason", "")) == "unavailable", "%s slot %d reason 'unavailable'" % [row, i])
	for i: int in 4:
		L.check(str((bar.call("slot_report", "stance", i) as Dictionary).get("reason", "")) == "unavailable", "stance pip %d unavailable" % i)
	for i: int in 6:
		L.check(str((bar.call("slot_report", "command", i) as Dictionary).get("reason", "")) == "unavailable", "companion command %d unavailable" % i)
	L.check(avail == ["CL01_A01"], "at L1 only Measured Blow is available (%s)" % str(avail))
	L.check(unavail == 23, "23 of 24 action slots drawn disabled at L1 (%d)" % unavail)
	await L.frames(8)
	var slot0: Node = bar.get("main_slots")[0]
	var slot6: Node = bar.get("main_slots")[6]
	L.check(bool((slot0.get_meta("state") as Dictionary).get("available", false)) and not bool((slot6.get_meta("state") as Dictionary).get("available", true)), "slot widgets painted from the reports")
	# Activating an unavailable slot changes nothing.
	var xp0 := L.xp()
	var cu0 := int(c.wallet.copper)
	var bag0 := JSON.stringify(c.inventory.items())
	var r: Dictionary = m.call("use_slot", 6)
	var r2: Dictionary = m.call("use_slot", 3, true)
	await L.frames(3)
	L.check(not bool(r.get("ok", false)) and not bool(r2.get("ok", false)), "empty main / secondary slot refuses (%s / %s)" % [str(r.get("reason", "")), str(r2.get("reason", ""))])
	L.check(L.xp() == xp0 and int(c.wallet.copper) == cu0 and JSON.stringify(c.inventory.items()) == bag0, "no XP, copper or items from an unavailable action")
	# Player frame, notify and the XP bar follow a real grant.
	var pf: Node = w.player_frame
	await L.frames(8)
	L.check(int((pf.get("data") as Dictionary).get("hp", -1)) == int(L.op.get("hp")) and int((pf.get("data") as Dictionary).get("max_hp", -1)) == int(L.op.get("max_hp")), "player frame shows the real HP")
	L.check(not (w.target_frame as Control).visible, "target frame hidden with no target")
	var g: Dictionary = c.submit_now("hudsmoke:grant", {"type": "grant", "receipt": str(c.receipt_key("TEST_HUD_SMOKE")), "class_xp": 230, "copper": 150})
	await L.frames(3)
	var nh: Dictionary = (w.notify as Node).get("history")
	L.check(bool(g.get("ok", false)) and (nh.xp as Array).has("+230 XP"), "XP lane shows +230 XP (%s)" % str(nh.xp))
	L.check((nh.system as Array).has("Level 2 reached"), "system lane shows the level-up (%s)" % str(nh.system))
	L.check((nh.toast as Array).has("Received 1s 50c"), "toast lane shows the copper (%s)" % str(nh.toast))
	L.check(str(xb.get("shown_text")).begins_with("Level 2") and str(xb.get("shown_text")).contains("11 / 266 XP"), "XP bar moved to Level 2, 11 / 266 (%s)" % str(xb.get("shown_text")))
	# Combat numbers.
	var ct: Node = w.combat_text
	ct.call("pop", "12", L.player().global_position + Vector3(0, 2, 0), Color.WHITE)
	L.check(int(ct.get("popped")) == 1 and (ct.get("live") as Array).size() == 1, "combat number shown")
	await L.frames(90)
	L.check((ct.get("live") as Array).is_empty(), "combat number gone after its 1.1 s life")
	_finish(L)


func _finish(L: RefCounted) -> void:
	var fails: PackedStringArray = L.get("fails")
	print("HUDSMOKE failed=", fails.size(), " ", fails)
	print("HUDSMOKE RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
