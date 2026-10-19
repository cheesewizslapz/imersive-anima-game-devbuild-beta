extends SceneTree
func _initialize() -> void:
	for p in ProjectSettings.get_property_list():
		if "shadow" in p.name and ("quality" in p.name or "16_bits" in p.name):print(p.name," = ",ProjectSettings.get_setting(p.name)," | ",p.get("hint_string",""))
	quit()
