extends SceneTree
# API discovery only. Detailed LOD proof is in inspect_native.gd.
func _initialize():
 for m in ClassDB.class_get_method_list("RenderingServer"):
  if m.name=="mesh_get_surface":print(m.name)
 quit()
