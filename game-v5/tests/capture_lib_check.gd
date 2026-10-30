extends SceneTree
## Proof for tests/capture_lib.gd (2026-10-29, gathering-visuals step 5: "a chop screenshot showed only a big leaf").
## Real pilot scene with the opening on. The player stands 0.9 m from a Thaelun gather tree, facing it; the world is
## paused (pose and plants still). Three views: 3/4 front left and right from 3 m, and the game's own follow camera.
## For each view: normal + cleared pictures (and a side-by-side pair) in evidence/capture_lib_check_<view>_*.png.
## Checks per view:
##  - after clear_line nothing the camera draws is left on the line to the player (line_hits is empty);
##  - measured visibility of the player in the cleared picture >= MIN_VISIBLE (capture_lib.visible_fraction:
##    player-only render vs the real scene, so a leaf in front of the player counts as hidden pixels);
##  - restore() puts every hidden object back exactly (visible, cast_shadow, multimesh instance transforms).
## And overall: at least one view really had something in the way and clearing raised the visible fraction.
## Keep = the player, the tree's bark meshes and its stump (the tree's own leaves may be hidden: a leaf is a leaf).
## Prints CAPLIB RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")
const Cap := preload("res://tests/capture_lib.gd")
const MIN_VISIBLE := 0.95
const OUT := "res://evidence/capture_lib_check"


func _initialize() -> void:
	_run.call_deferred()


func _run() -> void:
	var L := Lib.new(self, "CAPLIB")
	if not await L.load_scene():
		_finish(L, {})
		return
	await L.choose_origin_first()
	var sr: Node = L.scene.get("starter_resources")
	var tree: Dictionary = {}
	for n: Variant in sr.get("nodes"):
		if str(n.item) == "M_WOODCUTTING_01" and not sr.depleted.has(n.id):
			tree = n
			break
	L.check(not tree.is_empty(), "a Thaelun gather tree")
	if tree.is_empty():
		_finish(L, {})
		return
	var root3: Node3D = tree.root
	var trunk := Vector3(tree.point.x, root3.global_position.y, tree.point.z)
	var player := L.player()
	await L.teleport(trunk + Vector3(0.9, 0, 0))
	await L.frames(30)
	var f := trunk - player.global_position
	f.y = 0
	f = f.normalized()
	var visual: Node3D = player.get("visual")
	visual.rotation.y = atan2(f.x, f.z)
	player.set("facing", visual.rotation.y - PI)
	await L.frames(4)
	var game_cam: Camera3D = player.get("camera")
	var game_xf := game_cam.global_transform
	paused = true

	var cap := Cap.new()
	cap.hide_hud(self)
	var cam := Camera3D.new()
	cam.name = "CaptureLibCamera"
	cam.fov = 50.0
	cam.far = 220.0
	root.add_child(cam)
	cam.current = true
	var keep: Array = [player]
	for mi: Variant in (tree.growth as Node).find_children("*", "MeshInstance3D", true, false):
		if "Bark" in str((mi as Node).name):
			keep.append(mi)
	if tree.has("stump"):
		keep.append(tree.stump)
	var subject := Cap.world_aabb([player])
	var chest := player.global_position + Vector3.UP * 1.1
	print("CAPLIB tree=", tree.id, " player=", player.global_position, " facing=", f, " subject=", subject, " keep=", keep.size())

	var views := {
		"front_left": f.rotated(Vector3.UP, PI / 4.0),
		"front_right": f.rotated(Vector3.UP, -PI / 4.0),
		"game_camera": null,
	}
	var rows: Array = []
	var any_cleared := false
	for view: String in views:
		if typeof(views[view]) == TYPE_NIL:
			cam.global_transform = game_xf
		else:
			Cap.frame(cam, chest, views[view], 3.0, 0.4)
		var before := await cap.visible_fraction(self, cam, [player], 0.06, "res://evidence/capture_lib_debug/%s_before" % view)
		var r: Dictionary = await cap.pair(self, cam, subject, keep, "%s_%s" % [OUT, view])
		# clear again to measure the cleared state, then check the restore is exact
		cap.clear_line(cam, subject, keep)
		var recs: Array = cap.hidden.duplicate()
		var remaining := cap.line_hits(cam, subject, keep)
		var after := await cap.visible_fraction(self, cam, [player], 0.06, "res://evidence/capture_lib_debug/%s_after" % view)
		cap.restore()
		var exact := true
		for rec: Dictionary in recs:
			var gi: GeometryInstance3D = rec.node
			if gi.visible != bool(rec.visible) or gi.cast_shadow != int(rec.cast_shadow):
				exact = false
			for i: Variant in rec.instances:
				if (gi as MultiMeshInstance3D).multimesh.get_instance_transform(int(i)) != rec.instances[i]:
					exact = false
		var names: Array = []
		for h: Dictionary in remaining:
			names.append(str((h.node as Node).name))
		var row := {"view": view, "camera": [cam.global_position.x, cam.global_position.y, cam.global_position.z],
			"hidden_count": r.hidden_count, "hidden": r.hidden, "label": r.label, "skipped_large": r.skipped_large,
			"visible_before": before.fraction, "visible_after": after.fraction, "mask_px": after.mask_px,
			"remaining_on_line": names, "restore_exact": exact,
			"pictures": [r.normal, r.cleared, r.pair]}
		rows.append(row)
		print("CAPLIB view=%s hidden=%d visible before=%.3f after=%.3f mask_px=%d remaining=%s restore_exact=%s label='%s'" % [
			view, r.hidden_count, before.fraction, after.fraction, after.mask_px, str(names), str(exact), r.label])
		print("CAPLIB   hidden: ", r.hidden, " | large objects left alone: ", r.skipped_large)
		L.check(after.mask_px > 2000, "%s: the player is on screen (%d px)" % [view, after.mask_px])
		L.check(remaining.is_empty(), "%s: nothing drawn is left on the line after clearing (%s)" % [view, str(names)])
		L.check(after.fraction >= MIN_VISIBLE, "%s: player visible >= %.2f in the cleared picture (%.3f)" % [view, MIN_VISIBLE, after.fraction])
		L.check(exact, "%s: restore() put every hidden object back exactly" % view)
		for p: String in [r.normal, r.cleared, r.pair]:
			L.check(FileAccess.file_exists(p), "%s saved" % p)
		if r.hidden_count > 0 and after.fraction > before.fraction:
			any_cleared = true
	L.check(any_cleared, "at least one view had something in the way and clearing raised the player's visible fraction")
	paused = false
	cap.restore_hud()
	_finish(L, {"tree": str(tree.id), "views": rows, "min_visible": MIN_VISIBLE})


func _finish(L: RefCounted, data: Dictionary) -> void:
	var fails: PackedStringArray = L.get("fails")
	data["fails"] = Array(fails)
	data["passed"] = fails.is_empty()
	var fh := FileAccess.open(ProjectSettings.globalize_path(OUT + ".json"), FileAccess.WRITE)
	if fh != null:
		fh.store_string(JSON.stringify(data, "\t"))
		fh.close()
	print("CAPLIB failed=", fails.size(), " ", fails)
	print("CAPLIB RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
