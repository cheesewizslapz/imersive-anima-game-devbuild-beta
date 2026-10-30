extends SceneTree
## One-off (2026-10-29): loads a copy of Tyler's real save (evidence/save_check/checkpoint.json) through the same
## CampaignState path the game uses, after the cooldown loader fix. Prints SAVELOAD RESULT PASS|FAIL.
const CampaignState := preload("res://scripts/core/campaign_state.gd")
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var dir := "user://campaign/tyler_copy"
	DirAccess.make_dir_recursive_absolute(dir)
	var f := FileAccess.open(dir + "/checkpoint.json", FileAccess.WRITE)
	f.store_string(FileAccess.get_file_as_string("res://evidence/save_check/checkpoint.json"))
	f.close()
	var c = CampaignState.new()
	root.add_child(c)
	var o: Dictionary = c.open_profile("tyler_copy")
	var ok: bool = str(o.get("from", "")) == "main" and str(c.state.get("active_beat", "")) != "" and c.revision() > 0
	print("SAVELOAD from=%s beat=%s revision=%d level=%d cooldowns=%s" % [str(o.get("from")), str(c.state.get("active_beat")), c.revision(), int(c.class_progress.level()), JSON.stringify(c.state.get("cooldown_ready_utc_ms"))])
	print("SAVELOAD RESULT ", "PASS" if ok else "FAIL")
	quit(0 if ok else 1)
