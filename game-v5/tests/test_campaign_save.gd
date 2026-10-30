extends SceneTree
## First-playable S1 job "campaign_save": one quest flag, one reward receipt and one level-up survive a restart
## (canon 56:17-22); a second pay of the same receipt is refused; a crash mid-write (bad .tmp, no main file) and a
## corrupt or mixed-revision main file fall back to the verified .bak; a fresh profile is L1, 0 XP, 0 copper; a full
## bag keeps an item reward pending. Prints CAMPAIGN RESULT PASS|FAIL.
const CampaignState := preload("res://scripts/core/campaign_state.gd")
const SafeFile := preload("res://scripts/core/safe_file.gd")
const InventoryAdapter := preload("res://scripts/core/inventory_adapter.gd")
const DIR := "user://test_campaign_save/"
var fails := PackedStringArray()
func _initialize() -> void:_run.call_deferred()
func _eq(what: String, got: Variant, want: Variant) -> void:
	if got != want:fails.append("%s: got %s want %s" % [what, str(got), str(want)])
func _instance():
	var cs = CampaignState.new()
	cs.root_dir = DIR
	root.add_child(cs)
	return cs
func _grant_batch(a) -> Dictionary:
	return {"type": "batch", "commands": [a.stage_grant_command("MQ02_02"), {"type": "beat", "beat": "OPEN12"}, {"type": "set", "section": "cargo", "key": "piece_1", "value": {"escrow": true}}]}
func _run() -> void:
	var a = _instance()
	var o: Dictionary = a.open_profile("p1")
	_eq("fresh from", o.from, "fresh");_eq("fresh level", a.class_progress.level(), 1);_eq("fresh xp", a.class_progress.xp, 0)
	_eq("fresh copper", a.wallet.copper, 0);_eq("fresh beat", a.state.active_beat, "OPEN01");_eq("fresh revision", a.revision(), 0)
	for k in ["schema_version", "run_id", "character_uid", "world_instance_id", "revision", "content_revision", "active_beat", "flags", "choices", "dialogue_cursors", "encounter", "cargo", "wagon", "receipts", "pending_rewards", "time_segment", "cooldown_ready_utc_ms", "recovery", "checkpoint_site"]:
		if not a.state.has(k):fails.append("missing field " + k)
	# one flag (this write becomes the backup), then one receipt that levels up (the main file)
	o = a.submit_now("flag:home_gate", {"type": "flag", "flag": "MQ01_home_gate_crossed"})
	_eq("flag ok", o.ok, true);_eq("flag saved", o.saved, true)
	o = a.submit_now("stage:MQ02_02", _grant_batch(a))
	_eq("grant ok", o.ok, true);_eq("grant saved", o.saved, true)
	_eq("level up", a.class_progress.level(), 2);_eq("xp", a.class_progress.xp, 360)
	var key: String = a.receipt_key("MQ02_02")
	var want_rev: int = a.revision()
	var uid: String = a.character_uid()
	_eq("receipt key form", key, "%s:%s:MQ02_02" % [uid, a.run_id()])
	# a repeat request id returns the stored result; a new request for the same receipt is refused
	o = a.submit_now("stage:MQ02_02", _grant_batch(a))
	_eq("repeat request duplicate", o.get("duplicate", false), true);_eq("repeat revision unchanged", a.revision(), want_rev)
	o = a.submit_now("another", a.stage_grant_command("MQ02_02"))
	_eq("second pay refused", o.ok, false);_eq("second pay reason", o.get("reason"), "receipt_paid")
	o = a.submit("stale", 0, {"type": "flag", "flag": "x"})
	_eq("stale refused", o.get("reason"), "stale_revision")
	_eq("xp after refusals", a.class_progress.xp, 360)
	a.queue_free()
	# restart: a new instance reads the checkpoint
	var b = _instance()
	o = b.open_profile("p1")
	_eq("reload from", o.from, "main");_eq("reload uid", b.character_uid(), uid);_eq("reload revision", b.revision(), want_rev)
	_eq("reload flag", b.flag("MQ01_home_gate_crossed"), true);_eq("reload receipt", b.has_receipt(key), true)
	_eq("reload level", b.class_progress.level(), 2);_eq("reload xp", b.class_progress.xp, 360)
	_eq("reload beat", b.state.active_beat, "OPEN12");_eq("reload cargo", b.state.cargo.get("piece_1", {}).get("escrow", false), true)
	o = b.submit_now("after-reload", b.stage_grant_command("MQ02_02"))
	_eq("second pay after reload refused", o.ok, false);_eq("xp after reload refusal", b.class_progress.xp, 360)
	# the 60 s gap drops an autosave right after a critical save; a critical save is never dropped
	_eq("critical save", b.critical_save("test"), true);_eq("autosave throttled", b.autosave_soon(), false)
	_eq("critical not throttled", b.critical_save("test2"), true)
	b.queue_free()
	# crash mid-write: main already moved to .bak, a corrupt .tmp left behind -> the .bak is used
	var path := DIR + "p1/checkpoint.json"
	var good := FileAccess.get_file_as_string(path)
	DirAccess.remove_absolute(path + ".bak")
	DirAccess.rename_absolute(path, path + ".bak")
	var t := FileAccess.open(path + ".tmp", FileAccess.WRITE);t.store_string("{\"save_schema\":1,\"quests\":");t.close()
	var c = _instance()
	o = c.open_profile("p1")
	_eq("crash fallback from", o.from, "bak");_eq("crash fallback revision", c.revision(), want_rev);_eq("crash fallback xp", c.class_progress.xp, 360)
	c.queue_free()
	# corrupt main -> .bak
	var f := FileAccess.open(path, FileAccess.WRITE);f.store_string("not json");f.close()
	var d = _instance()
	o = d.open_profile("p1")
	_eq("corrupt main from", o.from, "bak");_eq("corrupt main xp", d.class_progress.xp, 360)
	d.queue_free()
	# mixed revision in main -> refused -> .bak
	var doc: Dictionary = SafeFile.parse_json(good)
	doc.economy.campaign_revision = int(doc.economy.campaign_revision) + 7
	f = FileAccess.open(path, FileAccess.WRITE);f.store_string(JSON.stringify(doc));f.close()
	var e = _instance()
	o = e.open_profile("p1")
	_eq("mixed revision from", o.from, "bak")
	e.queue_free()
	# another profile is fresh: L1, 0 XP, 0 copper; a full bag keeps an item reward pending, then it is claimed
	var g = _instance()
	o = g.open_profile("p2")
	_eq("other profile fresh", o.from, "fresh");_eq("other profile xp", g.class_progress.xp, 0);_eq("other profile copper", g.wallet.copper, 0)
	g.inventory = InventoryAdapter.new(null, 1)
	g.inventory.bag["M_WOODCUTTING_01"] = 3
	o = g.submit_now("kit", {"type": "grant", "receipt": g.receipt_key("TEST_KIT"), "items": [{"id": "TOOL_01_AXE", "count": 1}]})
	_eq("full bag grant ok", o.ok, true);_eq("full bag pending", g.wallet.pending.size(), 1);_eq("full bag state pending", g.state.pending_rewards.size(), 1)
	g.inventory.capacity = 0
	_eq("claim pending", g.wallet.claim_pending(g.inventory.adder()), 1);_eq("axe in bag", g.inventory.count("TOOL_01_AXE"), 1)
	g.queue_free()
	print("CAMPAIGN uid=", uid, " revision=", want_rev, " key=", key)
	# Tyler's save 2026-10-29: a saved ability cooldown (per class, as player_melee.gd writes it) crashed the loader.
	var cda = _instance()
	cda.open_profile("p_cooldown")
	var co: Dictionary = cda.submit_now("cooldowns:test", {"type": "set", "section": "cooldown_ready_utc_ms", "key": "CL01", "value": {"CL01_A08": 1793293483826}})
	_eq("cooldown set", co.ok, true);_eq("cooldown saved", cda.critical_save("test"), true)
	cda.queue_free()
	var cdr = _instance()
	co = cdr.open_profile("p_cooldown")
	_eq("reload with cooldown from", co.from, "main")
	_eq("cooldown survives reload", int(((cdr.state.get("cooldown_ready_utc_ms", {}) as Dictionary).get("CL01", {}) as Dictionary).get("CL01_A08", 0)), 1793293483826)
	cdr.queue_free()
	print("CAMPAIGN failed=", fails.size(), " ", fails)
	print("CAMPAIGN RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
