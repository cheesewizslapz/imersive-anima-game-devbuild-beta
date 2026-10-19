extends Node
## Village fix test (village fixer, Oct 14 2026). Loads the real hub and, for each placed village:
##  - saves three pictures: overview, a close look at a hut roof, and the awning corner with its crates,
##  - fit check: how far each piece sits above the lowest ground under its footprint (float) or below the highest (sink),
##  - wall check: walks a capsule body (same collision mask as the player) at a hut for 2 s and records how close it got
##    to the hut's centre. The hut box is 2.7 m wide, so a blocked walker stops about 1.7 m out; walking through gets ~0.
## Writes res://tests/village/village_fix_result.txt and pictures to res://tests/village/fix_<tag>_<village>_<n>.png.
## The tag (before / after) comes from res://tests/village/fix_tag.txt, or the cmdline arg tag=<name>; default "run".

var _cam: Camera3D
var _tag := "run"


func _ready() -> void:
	for a in OS.get_cmdline_user_args() + OS.get_cmdline_args():
		if a.begins_with("tag="):
			_tag = a.substr(4)
	var f := FileAccess.open("res://tests/village/fix_tag.txt", FileAccess.READ)
	if f:
		_tag = f.get_as_text().strip_edges()
	_run()


func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.35)
	add_child(hub)
	for _i in 90:
		await get_tree().physics_frame
	var vw := hub.get_node_or_null(^"Villages") as Node3D
	var out: Array[String] = []
	out.append("VFIX tag=%s" % _tag)
	if vw == null:
		out.append("VFIX no Villages node")
		_save(out)
		return
	var player: Node3D = hub.get_node("Player")
	var mask := int(player.get("collision_mask"))
	var life := hub.get_node_or_null(^"AmbientLife")
	_cam = Camera3D.new()
	_cam.far = 2000.0
	hub.add_child(_cam)
	for v: Node in vw.get_children():
		var vn := v as Node3D
		var c := vn.global_position
		var gate := -vn.global_transform.basis.z.normalized()
		var spot := c + gate * 30.0
		for _f in 150:
			await get_tree().process_frame
			player.global_position = Vector3(spot.x, c.y + 2.0, spot.z)
			if life:
				life.set("use_focus", true)
				life.set("focus", spot)
		var td: Object = vn.get("terrain_data")
		# fit check
		var worst_float := 0.0
		var worst_sink := 0.0
		var worst_name := ""
		var huts: Array[Node3D] = []
		var awning: Node3D = null
		for p: Node in vn.get_children():
			if not p.has_meta(&"kit") and not str(p.name).begins_with("kit_"):
				continue
			var n3 := p as Node3D
			var kit := str(n3.get_meta(&"kit", str(p.name).rsplit("_", true, 1)[0]))
			if kit == "kit_hut":
				huts.append(n3)
			if kit == "kit_awning" and awning == null:
				awning = n3
			if td == null:
				continue
			var box := _mesh_box(n3)
			var lo := INF
			var hi := -INF
			for o: Vector2 in [Vector2.ZERO, Vector2(0.42, 0.42), Vector2(-0.42, 0.42), Vector2(0.42, -0.42), Vector2(-0.42, -0.42)]:
				var w := n3.global_transform * Vector3(box.get_center().x + o.x * box.size.x, 0.0, box.get_center().z + o.y * box.size.z)
				var h := float(td.call("get_height", w))
				lo = minf(lo, h)
				hi = maxf(hi, h)
			var y := n3.global_position.y
			if y - lo > worst_float:
				worst_float = y - lo
				worst_name = str(p.name)
			worst_sink = maxf(worst_sink, hi - y)
		var body := vn.get_node_or_null(^"VillageCollision")
		var shapes := body.get_child_count() if body else 0
		# wall check on the first hut, walking in from its door side
		var closest := -1.0
		if huts.size() > 0:
			closest = await _walk_into(huts[0], mask, vn)
		var line := "VFIX %s pieces=%d shapes=%d worst_float=%.3f (%s) worst_sink=%.3f wall_walk_closest=%.2f -> %s" % [
			vn.name, vn.get_child_count(), shapes, worst_float, worst_name, worst_sink, closest,
			"BLOCKED" if closest > 1.2 else "WALKED THROUGH"]
		print(line)
		out.append(line)
		# pictures
		var shots: Array = [[c + gate * 30.0 + gate.cross(Vector3.UP) * 22.0 + Vector3(0, 26, 0), c]]
		if huts.size() > 0:
			var h0 := huts[0]
			var fwd := h0.global_transform.basis.z.normalized()
			var side := fwd.cross(Vector3.UP)
			shots.append([h0.global_position + fwd * 6.0 + side * 3.5 + Vector3(0, 3.2, 0), h0.global_position + Vector3(0, 2.2, 0)])
		if awning:
			var af := awning.global_transform.basis.z.normalized()
			var aside := af.cross(Vector3.UP)
			shots.append([awning.global_position + af * 4.5 + aside * 2.5 + Vector3(0, 2.2, 0), awning.global_position + Vector3(0, 1.0, 0)])
		for i in shots.size():
			_cam.global_position = shots[i][0]
			_cam.look_at(shots[i][1])
			_cam.current = true
			for _k in 6:
				await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/village/fix_%s_%s_%d.png" % [_tag, vn.name, i]))
	_save(out)


## Walk a capsule at the hut's centre from 4 m out for 2 s; return the closest flat distance it reached.
func _walk_into(hut: Node3D, mask: int, parent: Node) -> float:
	var cb := CharacterBody3D.new()
	var cs := CollisionShape3D.new()
	var cap := CapsuleShape3D.new()
	cap.radius = 0.35
	cap.height = 1.8
	cs.shape = cap
	cb.add_child(cs)
	cb.collision_layer = 0
	cb.collision_mask = mask
	parent.add_child(cb)
	var fwd := hut.global_transform.basis.z.normalized()
	var target := hut.global_position
	cb.global_position = target + fwd * 4.0 + Vector3(0, 1.4, 0)
	var closest := 99.0
	for _i in 240:
		await get_tree().physics_frame
		var to := target - cb.global_position
		to.y = 0.0
		var vel := to.normalized() * 4.0 if to.length() > 0.05 else fwd * -4.0
		cb.velocity = Vector3(vel.x, cb.velocity.y - 9.8 / 120.0, vel.z)
		cb.move_and_slide()
		var d := Vector2(cb.global_position.x - target.x, cb.global_position.z - target.z).length()
		closest = minf(closest, d)
	cb.queue_free()
	return closest


func _mesh_box(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	var inv := n.global_transform.affine_inverse()
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		var m := mi as MeshInstance3D
		var b := (inv * m.global_transform) * m.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


func _save(out: Array[String]) -> void:
	var f := FileAccess.open("res://tests/village/village_fix_result_%s.txt" % _tag, FileAccess.WRITE)
	for l in out:
		f.store_line(l)
	f.close()
	print("VFIX DONE")
	get_tree().quit()
