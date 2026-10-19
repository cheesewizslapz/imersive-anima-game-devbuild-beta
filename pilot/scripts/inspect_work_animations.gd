extends SceneTree
func _initialize() -> void:
 var library=load("res://assets/character/ual1_lib.res")
 print("CLIPS ",library.get_animation_list())
 var node=load("res://assets/character/standin_body.glb").instantiate();root.add_child(node)
 for rig in node.find_children("*","Skeleton3D",true,false):
  for i in rig.get_bone_count():print("BONE ",i," ",rig.get_bone_name(i))
 node.free();quit()
