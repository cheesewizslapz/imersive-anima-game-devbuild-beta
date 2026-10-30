extends SceneTree
func _initialize() -> void:
	var a: Node3D = load("res://assets/adapted/woodland_gather_axe.glb").instantiate()
	root.add_child(a)
	_dump(a,"")
	print("AXETREE RESULT PASS")
	quit()
func _dump(n: Node, prefix: String) -> void:
	if n is Node3D: print("AXETREE ",prefix,n.name," ",n.transform.origin)
	for child: Node in n.get_children(): _dump(child,prefix+"  ")
