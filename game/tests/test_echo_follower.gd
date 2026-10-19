extends SceneTree
## Echo in the hub (build lead, Oct 14, 2026): loads the real hub headless (own user folder through
## tests/audit_run.bat, so no real save is touched) and checks that Echo is there, sits at the player's shoulder
## and shows a saying. Prints ECHO PASS/FAIL lines and ECHO RESULT.
##   godot --headless --fixed-fps 60 --path <proj> --script res://tests/test_echo_follower.gd

const HUB := "res://scenes/hub/hub_main.tscn"
var fails: int = 0


func _check(ok: bool, what: String) -> void:
	if not ok:
		fails += 1
	print("ECHO %s  %s" % ["PASS" if ok else "FAIL", what])


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	await process_frame
	change_scene_to_file(HUB)
	for _i: int in 300:
		await process_frame
	var hub: Node = current_scene
	var e := hub.get_node_or_null(^"EchoCompanion") as Node3D if hub else null
	_check(e != null, "Echo is in the hub")
	var p := get_first_node_in_group("player") as Node3D
	_check(p != null, "the player is there")
	if e and p:
		var want: Vector3 = p.global_position + p.global_transform.basis.orthonormalized() * Vector3(0.75, 1.95, 0.35)
		var d: float = e.global_position.distance_to(want)
		_check(d < 1.0, "Echo floats at the player's shoulder (%.2f m from her spot)" % d)
		e.call("say", "test line")
		for _i: int in 60:
			await process_frame
		var b := e.get_node_or_null(^"Saying") as Label3D
		_check(b != null and b.text == "test line" and b.modulate.a > 0.5, "her saying shows above her")
		var lines: Array = (load("res://scripts/companion/echo_follower.gd") as GDScript).call("load_lines", "idle")
		_check(lines.size() >= 10, "her idle lines load from data/echo/sayings.json (%d)" % lines.size())
	print("ECHO RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(1 if fails > 0 else 0)
