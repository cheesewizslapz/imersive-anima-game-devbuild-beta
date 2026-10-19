extends SceneTree
## Loads every adventure-skills script and reports whether it compiles (skills helper, Oct 12, 2026).
func _initialize() -> void:
	var bad := 0
	var files: Array[String] = ["res://scripts/ui/notify.gd", "res://scripts/ui/keybinds.gd", "res://scripts/player.gd",
		"res://scripts/combat/player_combat.gd", "res://scripts/inventory/inventory.gd", "res://scripts/inventory/pickup.gd",
		"res://scripts/save/save_manager.gd", "res://scripts/character/character_roster.gd", "res://scripts/character/character_screen.gd",
		"res://scripts/ui/settings_registry.gd", "res://scripts/hud.gd", "res://tests/test_adventure_skills.gd"]
	for f: String in DirAccess.get_files_at("res://scripts/skills"):
		if f.ends_with(".gd"):
			files.append("res://scripts/skills/" + f)
	for f: String in files:
		var s: GDScript = load(f)
		var ok := s != null and s.can_instantiate()
		if not ok:
			bad += 1
		print("COMPILE %s %s" % ["ok" if ok else "BAD", f])
	print("COMPILE bad: %d" % bad)
	quit()
