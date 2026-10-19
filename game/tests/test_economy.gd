extends SceneTree
## Economy test (economy helper, Oct 13, 2026): the SceneTree wrapper around tests/economy_runner.gd.
##   godot --headless --path <proj> --script res://tests/test_economy.gd
## (The same logic runs as a scene: res://tests/test_economy.tscn.) Exit code 0 = pass.
const Runner := preload("res://tests/economy_runner.gd")


func _initialize() -> void:
	var r: Node = Runner.new()
	root.add_child(r)
	r.finished.connect(func(ok: bool) -> void: quit(0 if ok else 1))
	r.run.call_deferred()
