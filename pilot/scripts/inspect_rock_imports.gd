extends SceneTree
func _initialize():
	_inspect.call_deferred()
func _inspect():
	var records=[];var passed=true
	for index in range(1,8):
		var path="res://assets/adapted/moss_boulder_%02d.glb"%index
		var node=load(path).instantiate();root.add_child(node)
		var bounds=AABB();var found=false;var surfaces=[]
		for mi in node.find_children("*","MeshInstance3D",true,false):
			var box=mi.global_transform*mi.get_aabb();bounds=bounds.merge(box) if found else box;found=true
			for surface in mi.mesh.get_surface_count():
				var data=RenderingServer.mesh_get_surface(mi.mesh.get_rid(),surface)
				surfaces.append({"base_triangles":int(data.index_count/3),"generated_lod_count":data.get("lods",[]).size()})
		var valid=found and absf(bounds.position.y)<.005 and absf(bounds.size.y-1)<.005
		passed=passed and valid
		records.append({"path":path,"sha256":FileAccess.get_sha256(path),"bounds_base_y":bounds.position.y,"height_m":bounds.size.y,"surfaces":surfaces,"passed":valid})
		node.free()
	var file=FileAccess.open("res://evidence/rock-import-inspection.json",FileAccess.WRITE);file.store_string(JSON.stringify({"passed":passed,"assets":records},"  "));file.close()
	print("ROCK_IMPORTS_PASSED ",passed," / ",records.size());quit(0 if passed else 1)
