extends SceneTree
## Compile probe (build lead): loads scripts and says whether they compile. Output in the audit runner's out file.
func _init() -> void:
	for p: String in ["res://scripts/avatar/avatar.gd", "res://scripts/combat/flame_fx.gd"]:
		var s := load(p) as GDScript
		print("PROBE ", p, " ", s != null and s.can_instantiate())
	quit()
