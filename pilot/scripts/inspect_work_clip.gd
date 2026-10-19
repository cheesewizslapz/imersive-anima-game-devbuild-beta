extends SceneTree
func _initialize():_run.call_deferred()
func _run():
 var scene=load("res://pilot.tscn").instantiate();root.add_child(scene);await physics_frame;await physics_frame
 scene.starter_resources.set_process(false)
 for index in [0,8,9,10]:
  var node=scene.starter_resources.nodes[index]
  for distance in [1.2,1.6,2.0,2.4]:
   var p=node.root.position+Vector3(distance,0,0);p.y=scene.height_at(p.x,p.z)
   var surface=scene.starter_resources._working_surface(node,p)
   print(index," distance ",distance," point ",node.point," surface ",surface," reach ",scene.starter_resources._within_work_reach(surface,p))
 scene._finish(0)
