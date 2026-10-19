extends SceneTree
func _initialize():
 for method in ClassDB.class_get_method_list("TriangleMesh"):
  if method.name=="intersect_segment":print(method)
 quit()
