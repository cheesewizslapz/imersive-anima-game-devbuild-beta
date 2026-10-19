extends SceneTree
func _initialize() -> void:run.call_deferred()
func run() -> void:
 var scene=load("res://pilot.tscn").instantiate();root.add_child(scene);await physics_frame
 var actor=scene.player;actor.set_physics_process(false);scene.starter_resources.set_process(false)
 var rig=actor.rig;print("RIG global ",rig.global_transform)
 for name in ["RightUpperArm","RightLowerArm","RightHand"]:
  var i=rig.find_bone(name);print(name," rest ",rig.get_bone_rest(i)," global ",rig.get_bone_global_pose(i))
 var node=scene.starter_resources.nodes[0]
 actor.gathering_visual.update_work(.6,node,scene.starter_resources._tool_for(node))
 for name in ["RightUpperArm","RightLowerArm","RightHand"]:
  var i=rig.find_bone(name);print("AFTER ",name," global ",rig.get_bone_global_pose(i)," pose ",rig.get_bone_pose_rotation(i))
 print("target ",rig.global_transform.affine_inverse()*actor.gathering_visual.tool.to_global(Vector3(0,-.16,0)))
 print("error ",actor.gathering_visual.max_grip_error)
 scene._finish()
