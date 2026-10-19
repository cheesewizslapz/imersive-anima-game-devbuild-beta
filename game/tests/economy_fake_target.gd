extends Node3D
## A fake combat_target for tests/economy_runner.gd (economy helper, Oct 13, 2026): the signals and properties of the
## combat contract that Drops reads (kind, hit_radius, level, drop_table). The test emits died by hand.

@warning_ignore("unused_signal")
signal hit_taken(hit: Dictionary)
@warning_ignore("unused_signal")
signal died(target: Node)

var kind: String = ""
var hit_radius: float = 1.0
var level: int = 1
var drop_table: String = ""
