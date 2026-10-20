extends SceneTree
## Checkpoint 29 orientation gate: at impact the axe's CUTTING EDGE (not the back of the head) must be the part
## of the head nearest the work face. The edge is found from the mesh itself (the thin side whose outer band
## spans the most height, i.e. the curved bit), independent of the strike-point constant the solver uses.
## Same fitted approaches and impact phase as inspect_gathering_approaches.gd. Headless; no saves or rewards.
func _initialize() -> void:_run.call_deferred()
func _head_sides(tool: Node3D) -> Dictionary:
	var pts=[]
	for mesh in tool.find_children("*","MeshInstance3D",true,false):
		var t=Transform3D.IDENTITY;var n: Node=mesh
		while n and n!=tool:
			if n is Node3D:t=n.transform*t
			n=n.get_parent()
		for s in mesh.mesh.get_surface_count():
			for v in mesh.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p=t*v
				if p.y>.35:pts.append(p)
	var sides={}
	for sgn in [1.0,-1.0]:
		var band=pts.filter(func(p):return p.x*sgn>.085)
		var ymin=9.0;var ymax=-9.0;var c=Vector3.ZERO
		for p in band:ymin=minf(ymin,p.y);ymax=maxf(ymax,p.y);c+=p
		sides[sgn]={"y_span":ymax-ymin,"centroid":c/maxf(band.size(),1),"n":band.size()}
	var edge_sign=1.0 if sides[1.0].y_span>=sides[-1.0].y_span else -1.0
	return {"edge":sides[edge_sign].centroid,"back":sides[-edge_sign].centroid,"edge_y_span":sides[edge_sign].y_span,"back_y_span":sides[-edge_sign].y_span}
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	scene.player.set_physics_process(false);scene.starter_resources.set_process(false);scene.audio_muted=true
	var fit=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/starter-resource-fit.json"))
	var work=scene.player.gathering_visual
	var sides=_head_sides(work.tools["AXE"])
	var rows=[];var checked=0;var wrong=0;var worst_margin=9.0
	for placement in fit.approaches:
		var node=scene.starter_resources.nodes.filter(func(n):return n.id==placement.id)[0]
		if node.item!="M_WOODCUTTING_01":continue
		for point in placement.clear_capsule_and_visible_face_approaches:
			var pos=Vector3(point[0],point[1],point[2]);scene.player.position=pos
			var surface=scene.starter_resources._working_surface(node,pos)
			if not scene.starter_resources._within_work_reach(surface,pos):continue
			work.stop();work.update_work(0,node,scene.starter_resources._tool_for(node),surface)
			work.clock=1.45*.35
			scene.player.animator.seek(scene.player.animator.get_animation(work.WORK_CLIP).length*.35,true)
			await process_frame;await process_frame
			var xf=work.tool.global_transform
			var d_edge=(xf*sides.edge).distance_to(surface.position);var d_back=(xf*sides.back).distance_to(surface.position)
			var margin=d_back-d_edge;worst_margin=minf(worst_margin,margin);checked+=1
			if margin<=0:wrong+=1
			rows.append({"node":node.id,"position":point,"edge_to_face_m":d_edge,"back_to_face_m":d_back})
	var passed=checked>0 and wrong==0
	FileAccess.open("res://evidence/tool-facing.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":passed,"axe_approaches_checked":checked,"backwards":wrong,"worst_edge_margin_m":worst_margin,"edge_y_span_m":sides.edge_y_span,"back_y_span_m":sides.back_y_span,"rows":rows,"boundary":"Axe only (the bronze pick is double-ended). Impact phase, headless, fitted approaches."},"\t"))
	print("TOOL_FACING passed=",passed," checked=",checked," backwards=",wrong," worst_margin_m=",worst_margin)
	scene._finish(0)
