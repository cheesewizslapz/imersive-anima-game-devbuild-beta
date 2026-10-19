extends Node3D
## A stand-in defeated monster for tests/test_bag.gd (charscreen, Oct 12, 2026): only the died signal (the test emits it).

@warning_ignore("unused_signal")
signal died(target: Node)
