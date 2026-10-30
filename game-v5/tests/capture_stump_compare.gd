extends SceneTree
## Stump from the real tree (2026-10-29, gathering-visuals step 2; research 2026-10-29-gathering-visuals section 3).
## Real pilot scene with the opening on, world paused, player hidden. For every tree variant the gather nodes really
## use (data/starter_resources.json), the first node of that variant is shown standing and then depleted (stump) from
## the SAME camera, in two views (close: the cut face from above; wide: the whole tree), each normal and cleared of
## foliage with tests/capture_lib.gd. Picture per variant and view: evidence/stump_compare_v0N_<view>.png
## (top row standing normal | cleared, bottom row stump normal | cleared). Numbers: evidence/stump_compare.json.
## Checks per variant:
##  - node.stump is the stump GLB (assets/adapted/thaelun_young_0N_stump.glb), not the old cylinder;
##  - it has bark mesh(es) on the native_bark shader, a StumpCap mesh on a StandardMaterial3D, and no leaf shader;
##  - its transform equals the standing tree's (same position, scale, yaw);
##  - top of the stump 0.28-0.35 m above the node origin (made at 0.30);
##  - standing: stump hidden; depleted: stump shown, tree hidden, collision lowered to 0.28 m (existing behaviour);
##  - in the cleared close view at least MIN_VISIBLE of the cut face is really seen (capture_lib.visible_fraction); the
##    whole stump's fraction is reported, not checked (its root flares run ~0.10 m below the node origin, into the ground).
## The node's saved depleted state is put back afterwards. Prints STUMPCMP RESULT PASS|FAIL. Run only via run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")
const Cap := preload("res://tests/capture_lib.gd")
const MIN_VISIBLE := 0.90
const OUT := "res://evidence/stump_compare"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "STUMPCMP")
	if not await L.load_scene():
		_finish(L, {})
		return
	await L.choose_origin_first()
	var sr: Node = L.scene.get("starter_resources")
	var host: Node = sr.get("host")
	var by_variant := {}
	for n: Variant in sr.get("nodes"):
		if str(n.item) == "M_WOODCUTTING_01" and not by_variant.has(int(n.entry.variant)):
			by_variant[int(n.entry.variant)] = n
	L.check(by_variant.size() >= 1, "gather trees found (%s)" % str(by_variant.keys()))
	var player := L.player()
	await L.teleport((by_variant.values()[0].root as Node3D).global_position + Vector3(14, 0, 0))
	await L.frames(20)
	player.visible = false
	paused = true
	var cap := Cap.new()
	cap.hide_hud(self)
	var cam := Camera3D.new()
	cam.name = "StumpCompareCamera"
	cam.far = 220.0
	root.add_child(cam)
	cam.current = true
	var rows: Array = []
	for variant: int in by_variant.keys():
		var node: Dictionary = by_variant[variant]
		var row := {"variant": variant, "node": str(node.id), "scale": float(node.entry.scale), "yaw": float(node.entry.yaw)}
		var stump: Node3D = node.stump
		var growth: Node3D = node.growth
		var root3: Node3D = node.root
		var was_depleted: bool = sr.depleted.has(node.id)
		# --- structure
		var path := "res://assets/adapted/thaelun_young_%02d_stump.glb" % variant
		row["stump_scene"] = stump.scene_file_path
		L.check(stump.scene_file_path == path, "v%d: stump is %s (%s)" % [variant, path, stump.scene_file_path])
		var bark := 0
		var caps := 0
		var leafy := 0
		for mi: Variant in stump.find_children("*", "MeshInstance3D", true, false):
			var m: Material = (mi as MeshInstance3D).material_override
			if "StumpCap" in str((mi as Node).name):
				if m is StandardMaterial3D:
					caps += 1
			elif m is ShaderMaterial and (m as ShaderMaterial).shader.resource_path.ends_with("native_bark.gdshader"):
				bark += 1
			if m is ShaderMaterial and (m as ShaderMaterial).shader.resource_path.ends_with("native_leaf.gdshader"):
				leafy += 1
		row["meshes"] = {"bark": bark, "cap": caps, "leaf_shader": leafy}
		L.check(bark >= 1 and caps >= 1 and leafy == 0, "v%d: bark on native_bark, cap on StandardMaterial3D, no leaf shader (bark=%d cap=%d leaf=%d)" % [variant, bark, caps, leafy])
		var same := stump.global_transform.is_equal_approx(growth.global_transform)
		row["same_transform_as_tree"] = same
		L.check(same, "v%d: stump has the tree's position, scale and yaw" % variant)
		# --- standing
		sr.call("_set_depleted", node, false)
		L.check(growth.visible and not stump.visible, "v%d: standing -> tree shown, stump hidden" % variant)
		var trunk: Dictionary = node.trunk[0.14]
		var base := root3.global_position + Vector3(trunk.center.x, 0.0, trunk.center.z)
		var keep: Array = [stump]
		for mi: Variant in growth.find_children("*", "MeshInstance3D", true, false):
			if "Bark" in str((mi as Node).name):
				keep.append(mi)
		var views := {
			"close": {"look": base + Vector3.UP * 0.3, "dist": 1.6, "height": 1.15, "fov": 45.0,
				"box": AABB(base + Vector3(-0.45, 0.0, -0.45), Vector3(0.9, 0.5, 0.9))},
			"wide": {"look": base + Vector3.UP * 2.2, "dist": 7.5, "height": 0.4, "fov": 55.0,
				"box": AABB(base + Vector3(-0.45, 0.0, -0.45), Vector3(0.9, 1.2, 0.9))},
		}
		# camera on the open side: away from where the tree leans (the crown), slightly to one side
		var lean: Vector3 = (node.trunk[1.15].center - trunk.center)
		lean.y = 0.0
		var dir := (-lean).normalized() if lean.length() > 0.02 else Vector3(1, 0, 1).normalized()
		dir = dir.rotated(Vector3.UP, 0.5)
		row["views"] = {}
		for view: String in views:
			var v: Dictionary = views[view]
			cam.fov = float(v.fov)
			Cap.frame(cam, v.look, dir, float(v.dist), float(v.height))
			var ground: float = host.call("height_at", cam.global_position.x, cam.global_position.z)
			if cam.global_position.y < ground + 0.5:
				cam.global_position.y = ground + 0.5
				cam.look_at(v.look, Vector3.UP)
			var imgs := {}
			for state: String in ["standing", "stump"]:
				sr.call("_set_depleted", node, state == "stump")
				await L.frames(2)
				var tag := "v%02d %s · %s" % [variant, state, view]
				imgs[state + "_normal"] = await cap.shot(self, "", tag + " · normal view")
				cap.clear_line(cam, v.box, keep)
				var label := cap.describe()
				var hid := cap.hidden_summary()
				imgs[state + "_cleared"] = await cap.shot(self, "", tag + " · " + label)
				var vis := {}
				var vis_all := {}
				if state == "stump" and view == "close":
					var cap_meshes: Array = []
					for mi: Variant in stump.find_children("*StumpCap*", "MeshInstance3D", true, false):
						cap_meshes.append(mi)
					vis = await cap.visible_fraction(self, cam, cap_meshes, 0.06, "res://evidence/stump_compare_debug/v%02d_cap" % variant)
					vis_all = await cap.visible_fraction(self, cam, [stump], 0.06, "res://evidence/stump_compare_debug/v%02d_whole" % variant)
				cap.restore()
				var top := Cap.world_aabb([stump]).end.y - root3.global_position.y if state == "stump" else -1.0
				row["views"][view + "_" + state] = {"hidden": hid, "label": label, "cut_face_visible": vis, "whole_stump_visible": vis_all, "stump_top_m": top,
					"camera": [cam.global_position.x, cam.global_position.y, cam.global_position.z]}
				if state == "stump":
					L.check(stump.visible and not growth.visible, "v%d %s: depleted -> stump shown, tree hidden" % [variant, view])
					var col: CollisionShape3D = node.collision
					L.check(is_equal_approx((col.shape as CylinderShape3D).height, 0.28), "v%d: depleted collision 0.28 m (existing)" % variant)
					if view == "close":
						row["stump_top_m"] = top
						L.check(top >= 0.28 and top <= 0.35, "v%d: stump top %.3f m above the node origin (0.28-0.35)" % [variant, top])
						row["cut_face_visible_fraction"] = vis.get("fraction", 0.0)
						row["whole_stump_visible_fraction"] = vis_all.get("fraction", 0.0)
						L.check(float(vis.get("fraction", 0.0)) >= MIN_VISIBLE and int(vis.get("mask_px", 0)) > 2000,
							"v%d: cut face really visible in the cleared close view (%.3f of %d px)" % [variant, float(vis.get("fraction", 0.0)), int(vis.get("mask_px", 0))])
			var top_row := Cap.side_by_side(imgs.standing_normal, imgs.standing_cleared)
			var bottom := Cap.side_by_side(imgs.stump_normal, imgs.stump_cleared)
			var grid := Image.create_empty(top_row.get_width(), top_row.get_height() * 2 + 8, false, Image.FORMAT_RGBA8)
			grid.fill(Color(0.05, 0.05, 0.05))
			grid.blit_rect(top_row, Rect2i(Vector2i.ZERO, top_row.get_size()), Vector2i.ZERO)
			grid.blit_rect(bottom, Rect2i(Vector2i.ZERO, bottom.get_size()), Vector2i(0, top_row.get_height() + 8))
			var out := "%s_v%02d_%s.png" % [OUT, variant, view]
			Cap.save_png(grid, out)
			L.check(FileAccess.file_exists(out), "%s saved" % out)
			row["views"][view + "_picture"] = out
		sr.call("_set_depleted", node, was_depleted)
		L.check(stump.visible == was_depleted and growth.visible != was_depleted, "v%d: saved state put back" % variant)
		rows.append(row)
		print("STUMPCMP v%d node=%s top=%.3f cut_face_visible=%.3f whole_stump_visible=%.3f same_xf=%s meshes=%s" % [variant, node.id, float(row.get("stump_top_m", -1.0)),
			float(row.get("cut_face_visible_fraction", 0.0)), float(row.get("whole_stump_visible_fraction", 0.0)), str(same), str(row.meshes)])
	paused = false
	player.visible = true
	cap.restore_hud()
	_finish(L, {"variants": rows, "min_visible": MIN_VISIBLE})


func _finish(L: RefCounted, data: Dictionary) -> void:
	var fails: PackedStringArray = L.get("fails")
	data["fails"] = Array(fails)
	data["passed"] = fails.is_empty()
	var fh := FileAccess.open(ProjectSettings.globalize_path(OUT + ".json"), FileAccess.WRITE)
	if fh != null:
		fh.store_string(JSON.stringify(data, "\t"))
		fh.close()
	print("STUMPCMP failed=", fails.size(), " ", fails)
	print("STUMPCMP RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
