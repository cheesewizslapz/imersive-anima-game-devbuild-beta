extends SceneTree
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
 var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
 await physics_frame;await physics_frame
 scene.player.set_physics_process(false);scene.starter_resources.set_process(false);scene.audio_muted=true
 var fit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/starter-resource-fit.json"))
 var work=scene.player.gathering_visual
 var rows=[];var worst=0.0;var count=0
 for placement in fit.approaches:
  var node=scene.starter_resources.nodes.filter(func(n):return n.id==placement.id)[0]
  var errors=[];var node_worst=0.0;var worst_position=[]
  for point in placement.clear_capsule_and_visible_face_approaches:
   var position_value=Vector3(point[0],point[1],point[2]);scene.player.position=position_value
   var surface=scene.starter_resources._working_surface(node,position_value)
   if not scene.starter_resources._within_work_reach(surface,position_value):continue
   work.stop();work.update_work(0,node,scene.starter_resources._tool_for(node),surface)
   work.clock=1.45*.35
   work.contact_modifier.contact_samples=0;work.contact_modifier.max_contact_error=0.0
   scene.player.animator.seek(scene.player.animator.get_animation(work.WORK_CLIP).length*.35,true)
   await process_frame;await process_frame
   var error=work.contact_modifier.max_contact_error
   var sampled=work.contact_modifier.contact_samples>0
   if error>node_worst:node_worst=error;worst_position=point
   worst=maxf(worst,error);count+=1
   if not sampled or error>.08:errors.append({"position":point,"error_m":error,"sampled":sampled})
  rows.append({"node":node.id,"sampled_approaches":placement.clear_capsule_and_visible_face_approaches.size(),"failed":errors,"worst_contact_error_m":node_worst,"worst_position":worst_position})
 var passed=count>0 and rows.all(func(row):return row.failed.is_empty())
 FileAccess.open("res://evidence/gathering-approach-sweep.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":passed,"approaches_sampled":count,"worst_contact_error_m":worst,"nodes":rows,"boundary":"Headless pose/solver inspection at impact phase across fitted free-capsule approaches. No new rewards, inventory or saves. Not rendered motion, navmesh proof, every phase or player visual acceptance."},"\t"))
 print("APPROACH_SWEEP passed=",passed," approaches=",count," worst_m=",worst)
 scene._finish(0)
