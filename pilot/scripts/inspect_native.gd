extends SceneTree
func _initialize() -> void:
	var node=load("res://assets/adapted/thaelun_native_specimen.glb").instantiate();root.add_child(node)
	var records=[]
	for mi in node.find_children("*","MeshInstance3D",true,false):
		print("NATIVE_MESH ",mi.name," | parent ",mi.get_parent().name," | ",mi.mesh.get_aabb())
		for i in mi.mesh.get_surface_count():
			print("MATERIAL ",mi.get_active_material(i).resource_name)
			var arrays=mi.mesh.surface_get_arrays(i);var colors=arrays[Mesh.ARRAY_COLOR]
			var count=0;var minimum=Color(1,1,1);var maximum=Color(0,0,0)
			if colors!=null:
				count=colors.size()
				for c in colors:
					minimum=Color(minf(minimum.r,c.r),minf(minimum.g,c.g),minf(minimum.b,c.b))
					maximum=Color(maxf(maximum.r,c.r),maxf(maximum.g,c.g),maxf(maximum.b,c.b))
			var surface_data=RenderingServer.mesh_get_surface(mi.mesh.get_rid(),i)
			var lod_records=[]
			var index_bytes=2 if surface_data.vertex_count<=65536 else 4
			for lod in surface_data.get("lods",[]):
				lod_records.append({"edge_length":lod.edge_length,"triangles":int(lod.index_data.size()/index_bytes/3)})
			records.append({"base_triangles":int(surface_data.index_count/3),"generated_lods":lod_records,"mesh":mi.name,"surface":i,"vertices":arrays[Mesh.ARRAY_VERTEX].size(),"colored_vertices":count,"minimum_rgb":[minimum.r,minimum.g,minimum.b],"maximum_rgb":[maximum.r,maximum.g,maximum.b]})
	var f=FileAccess.open("res://evidence/native-import-inspection.json",FileAccess.WRITE)
	f.store_string(JSON.stringify({"asset_sha256":FileAccess.get_sha256("res://assets/adapted/thaelun_native_specimen.glb"),"surfaces":records},"  "));f.close()
	node.free();quit()
