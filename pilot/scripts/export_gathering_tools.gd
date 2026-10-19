extends SceneTree
func _initialize() -> void:
	var factory=load("res://scripts/gathering_visual.gd").new();root.add_child(factory);factory.setup(null)
	for family in factory.tools:
		var tool=factory.tools[family]
		for child in tool.get_children():child.owner=tool
		tool.visible=true
		var scene=PackedScene.new();scene.pack(tool)
		ResourceSaver.save(scene,"res://assets/adapted/catalogue_"+str(family).to_lower()+"_staging.tscn")
	factory.free();quit()
