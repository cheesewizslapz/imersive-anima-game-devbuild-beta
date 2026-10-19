@tool
extends EditorPlugin
## Registers the Anima import rules with Godot's importer while the plugin is enabled
## (Project > Project Settings > Plugins).

var _rules: EditorScenePostImportPlugin


func _enter_tree() -> void:
	_rules = preload("import_rules.gd").new()
	add_scene_post_import_plugin(_rules)


func _exit_tree() -> void:
	if _rules:
		remove_scene_post_import_plugin(_rules)
		_rules = null
