extends SceneTree

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var node=load("res://assets/adapted/thaelun_canopy.glb").instantiate();root.add_child(node)
	var points=PackedVector3Array();var bounds=AABB();var found=false
	for mi in node.find_children("*","MeshInstance3D",true,false):
		var t=node.global_transform.affine_inverse()*mi.global_transform
		var box=t*mi.get_aabb();bounds=bounds.merge(box) if found else box;found=true
		for surface in mi.mesh.get_surface_count():
			var arrays=mi.mesh.surface_get_arrays(surface)
			for v in arrays[Mesh.ARRAY_VERTEX]:points.append(t*v)
	var sum=Vector3.ZERO;var count=0
	for v in points:
		if v.y<bounds.position.y+.10:sum+=v;count+=1
	var mean=sum/maxi(count,1);mean.y=bounds.position.y
	var d={"pivot_source_xyz":[mean.x,mean.y,mean.z],"bounds_center_xz":[bounds.get_center().x,bounds.get_center().z],"bounds_size":[bounds.size.x,bounds.size.y,bounds.size.z],"base_vertices":count,"method":"Installed GLB vertex sample in Godot scene space, lowest 10cm. Use trunk base, not canopy bounds centre."}
	var f=FileAccess.open("res://assets/adapted/thaelun-pivot.json",FileAccess.WRITE);f.store_string(JSON.stringify(d,"  "));f.close();print(JSON.stringify(d));quit()
