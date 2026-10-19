extends Node
## Scene entry for the economy test (economy helper, Oct 13, 2026): tests/test_economy.tscn. Runs the same checks as
## tests/test_economy.gd, then quits (exit code 0 = pass).
const Runner := preload("res://tests/economy_runner.gd")


func _ready() -> void:
	var r: Node = Runner.new()
	add_child(r)
	r.finished.connect(func(ok: bool) -> void: get_tree().quit(0 if ok else 1))
	r.run.call_deferred()
