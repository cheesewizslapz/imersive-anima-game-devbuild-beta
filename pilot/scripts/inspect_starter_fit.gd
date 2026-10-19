extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	scene.player.set_physics_process(false);scene.starter_resources.set_process(false)
	var records=[];var meshes=[]
	var capsule=CapsuleShape3D.new();capsule.radius=.34;capsule.height=1.8
	for node in scene.starter_resources.nodes:
		var approaches=[]
		for radius in [1.0,1.2,1.4,1.6,1.8,2.0,2.2]:
			for i in 12:
				var angle=TAU*float(i)/12;var p=node.root.position+Vector3(cos(angle)*radius,0,sin(angle)*radius)
				p.y=scene.height_at(p.x,p.z)+.04;scene.player.position=p
				var query=PhysicsShapeQueryParameters3D.new();query.shape=capsule;query.transform=Transform3D(Basis.IDENTITY,p+Vector3.UP*.9);query.exclude=[scene.player.get_rid()]
				var overlap=scene.world.get_world_3d().direct_space_state.intersect_shape(query)
				var surface=scene.starter_resources._working_surface(node,p)
				if overlap.is_empty() and scene.starter_resources._line_clear(node) and scene.starter_resources._within_work_reach(surface,p):approaches.append([p.x,p.y,p.z])
		records.append({"id":node.id,"clear_capsule_and_visible_face_approaches":approaches,"passed":not approaches.is_empty()})
	for variant in range(1,4):
		var path="res://assets/adapted/thaelun_young_%02d.glb"%variant
		var tree=load(path).instantiate();root.add_child(tree)
		for mi in tree.find_children("*","MeshInstance3D",true,false):
			for index in mi.mesh.get_surface_count():
				var data=RenderingServer.mesh_get_surface(mi.mesh.get_rid(),index);var arrays=mi.mesh.surface_get_arrays(index)
				var colors=arrays[Mesh.ARRAY_COLOR]
				meshes.append({"asset":path,"sha256":FileAccess.get_sha256(path),"mesh":mi.name,"triangles":int(data.index_count/3),"vertices":arrays[Mesh.ARRAY_VERTEX].size(),"colored_vertices":0 if colors==null else colors.size(),"lod_count":data.get("lods",[]).size()})
		tree.free()
	var passed=records.all(func(r):return r.passed) and meshes.all(func(m):return m.lod_count>0 and (not "Fans" in m.mesh or m.colored_vertices==m.vertices))
	FileAccess.open("res://evidence/starter-resource-fit.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":passed,"approaches":records,"imported_surfaces":meshes,"coverage":"Physics capsule clearance, terrain-sampled feet and line of sight at 84 sampled approaches per node, including compact tool reach to the host collision surface. This is local interaction fit, not a navigation-mesh reachability proof. Generated LODs and leaf colours inspected; no manual LOD-pop acceptance."},"\t"))
	print("STARTER_RESOURCE_FIT passed=",passed)
	scene._finish(0 if passed else 1)
