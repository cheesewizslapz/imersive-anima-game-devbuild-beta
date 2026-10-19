extends SceneTree
var scene
func _initialize():
 scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
 _inspect.call_deferred()
func _inspect():
 await process_frame
 var table=scene.world.get_node("FamilyTable")
 var results=[]
 for p in [Vector2(-3.1,-1.2),Vector2(-2.73,-1.2),Vector2(-2.36,-1.2),Vector2(-2.5,-.8)]:
  var hits=[]
  for mi in table.find_children("*","MeshInstance3D",true,false):
   var triangle=mi.mesh.generate_triangle_mesh();var inv=mi.global_transform.affine_inverse()
   var hit=triangle.intersect_segment(inv*Vector3(p.x,scene.floor_y+4,p.y),inv*Vector3(p.x,scene.floor_y-.1,p.y))
   if not hit.is_empty():
    var point=mi.global_transform*hit.position
    hits.append({"mesh":mi.name,"world_y":point.y,"gap_from_old_base":scene.floor_y+1.02-point.y})
  results.append({"xz":[p.x,p.y],"hits":hits})
 var f=FileAccess.open("res://evidence/table-contact-before.json",FileAccess.WRITE);f.store_string(JSON.stringify(results,"  "));f.close();print(JSON.stringify(results))
 scene._finish()
