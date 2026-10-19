extends SceneTree
## Lists clips, size (AABB) and triangles of creature models (life_v3, Claude, Oct 11, 2026).
##   godot --headless --path <proj> --script res://tools/life_v3/inspect_models.gd -- res://a.glb res://b.glb


func _initialize() -> void:
	for path: String in OS.get_cmdline_user_args():
		var ps := load(path) as PackedScene
		if ps == null:
			print("MODEL %s missing" % path)
			continue
		var inst := ps.instantiate()
		var clips := PackedStringArray()
		var ap := _find_ap(inst)
		if ap:
			for c: StringName in ap.get_animation_list():
				clips.append("%s:%.1f" % [c, ap.get_animation(c).length])
		var box := AABB()
		var first := true
		var tris := 0
		for mi: Node in inst.find_children("*", "MeshInstance3D", true, false):
			var m := (mi as MeshInstance3D).mesh
			if m == null:
				continue
			var b := (mi as MeshInstance3D).global_transform * m.get_aabb() if mi.is_inside_tree() else _xf(mi as Node3D, inst) * m.get_aabb()
			box = b if first else box.merge(b)
			first = false
			for s in m.get_surface_count():
				var arr := m.surface_get_arrays(s)
				var idx: Variant = arr[Mesh.ARRAY_INDEX]
				tris += int(float((idx as PackedInt32Array).size()) / 3.0) if idx != null else int(float((arr[Mesh.ARRAY_VERTEX] as PackedVector3Array).size()) / 3.0)
		print("MODEL %s size %.2f x %.2f x %.2f (min y %.2f) tris %d clips %s" % [path.get_file(), box.size.x, box.size.y, box.size.z, box.position.y, tris, ",".join(clips)])
		inst.free()
	quit()


func _xf(n: Node3D, top: Node) -> Transform3D:
	var t := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != top:
		if c is Node3D:
			t = (c as Node3D).transform * t
		c = c.get_parent()
	return t


func _find_ap(n: Node) -> AnimationPlayer:
	if n is AnimationPlayer:
		return n as AnimationPlayer
	for c: Node in n.get_children():
		var a := _find_ap(c)
		if a:
			return a
	return null
