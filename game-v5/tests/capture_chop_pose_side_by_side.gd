extends SceneTree
## Chop pose step 4 (2026-10-29): legacy vs v2 chop pose, side by side, same frames, same cameras, foliage cleared.
## Reads the recorded real-chop poses written by tests/measure_chop_arm.gd (jobs measure_chop_arm_legacy and
## measure_chop_arm): evidence/chop_arm_poses_<mode>.bin + evidence/chop_arm_angles_<mode>.json. Run those first.
## Rows: legacy's worst frames, v2's worst frames, and mid-swing phases (0.10 wind-up, 0.20 wind-up top, 0.24 cock,
## 0.28 downswing, 0.33 impact, 0.60 recovery), each matched by swing number and nearest phase in both modes.
## Each pose is put back exactly (animation and modifiers off, world paused) at the recorded rig transform next to the
## same standing tree; one camera per row and view is computed from the union of both poses' arm boxes, foliage on the
## line is cleared once (tests/capture_lib.gd) and both poses are shot under it. Left half legacy, right half v2.
## Writes evidence/chop_pose_sbs/*.png and evidence/chop_pose_side_by_side.png. Prints CHOPSBS lines and
## CHOPSBS RESULT PASS|FAIL. Run only through tests/run_suite.py.

const Lib := preload("res://tests/opening_test_lib.gd")
const Cap := preload("res://tests/capture_lib.gd")
const Meas := preload("res://tests/measure_chop_arm.gd")
const EV := "res://evidence/"
const DIR := "res://evidence/chop_pose_sbs/"
const MODES := ["legacy", "v2"]
const VIEWS := ["front34", "side"]
const MID := [[0.10, "mid wind-up"], [0.20, "wind-up top"], [0.24, "cock"], [0.28, "downswing"], [0.33, "impact"], [0.60, "recovery"]]
const TILE := Vector2i(480, 270)

var L: RefCounted
var rig: Skeleton3D
var data := {}   # mode -> {"bin": Dictionary, "json": Dictionary}
var axe_node: Node3D


func _initialize() -> void:
	_run.call_deferred()


func _load_mode(mode: String) -> bool:
	var bp := ProjectSettings.globalize_path(EV + "chop_arm_poses_%s.bin" % mode)
	var jp := ProjectSettings.globalize_path(EV + "chop_arm_angles_%s.json" % mode)
	if not FileAccess.file_exists(bp) or not FileAccess.file_exists(jp):
		return L.check(false, "%s pose + angle files exist (run measure_chop_arm%s first)" % [mode, "_legacy" if mode == "legacy" else ""])
	var f := FileAccess.open(bp, FileAccess.READ)
	var b: Dictionary = f.get_var()
	f.close()
	var j: Dictionary = JSON.parse_string(FileAccess.get_file_as_string(jp))
	data[mode] = {"bin": b, "json": j}
	return L.check((b.poses as Array).size() > 200 and str(j.get("chop_pose", "")) == mode, "%s: %d recorded working poses, json mode '%s'" % [mode, (b.poses as Array).size(), j.get("chop_pose", "")])


## Index into the mode's pose file of the frame in the given swing nearest the given phase.
func _nearest(mode: String, cycle: int, phase: float) -> int:
	var b: Dictionary = data[mode].bin
	var best := -1
	var bd := 9.0
	for k: int in (b.frames as Array).size():
		if int(b.cycle[k]) != cycle:
			continue
		var d := absf(float(b.phase[k]) - phase)
		if d < bd:
			bd = d
			best = k
	return best


func _row_numbers(mode: String, k: int) -> String:
	var fi := int(data[mode].bin.frames[k])
	var r: Dictionary = data[mode].json.frames[fi]
	var a: Dictionary = r.arms.Right
	var la: Dictionary = r.arms.Left
	return "%s f%d %.3f: R elev %.0f elbow-up %+.2fm clav %+.0f elbow %.0f FAtw %.0f hand-tw %.0f wrist %.0f | skin sh %.2f elb %.2f/%.2f | L elev %.0f" % [
		mode.to_upper(), fi, float(r.phase), a.upper_arm_elevation_deg, a.elbow_above_shoulder_m, a.clavicle_elevation_deg, a.elbow_bend_deg,
		a.forearm_twist_deg, a.hand_twist_deg, a.wrist_bend_deg, r.skin.Right_shoulder.area_p5, r.skin.Right_elbow.area_p5, r.skin.Right_elbow.dist_p5,
		la.upper_arm_elevation_deg]


func _pose(mode: String, k: int) -> void:
	var b: Dictionary = data[mode].bin
	rig.global_transform = b.xf[k]
	Meas.apply_pose(rig, b.poses[k])


func _arm_box() -> AABB:
	var box := AABB()
	var first := true
	for nm: String in ["RightShoulder", "RightUpperArm", "RightLowerArm", "RightHand", "LeftShoulder", "LeftHand", "Neck", "UpperChest", "Head"]:
		var p := rig.global_transform * rig.get_bone_global_pose(rig.find_bone(nm)).origin
		box = AABB(p, Vector3.ZERO) if first else box.expand(p)
		first = false
	# the whole axe in frame (lead 2026-10-29: the hand must be seen holding it): shaft end and head, tool +Y -0.12..0.53
	if axe_node and axe_node.is_visible_in_tree():
		for y: float in [-0.12, 0.53]:
			box = box.expand(axe_node.global_transform * Vector3(0, y, 0))
	return box.grow(0.10)


func _view_dir(view: String, basis: Basis) -> Vector3:
	var b := basis.orthonormalized()
	var fwd := b.z; fwd.y = 0; fwd = fwd.normalized()
	var right := -b.x; right.y = 0; right = right.normalized()
	return (fwd + right).normalized() if view == "front34" else right


func _text_image(text: String, w: int, h: int) -> Image:
	var layer := CanvasLayer.new()
	layer.layer = 129
	var bg := ColorRect.new()
	bg.color = Color(0.06, 0.06, 0.06)
	bg.size = Vector2(w, h)
	var t := Label.new()
	t.text = text
	t.add_theme_font_size_override("font_size", 15)
	t.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
	t.position = Vector2(8, 4)
	layer.add_child(bg)
	layer.add_child(t)
	root.add_child(layer)
	for i: int in 2:
		await process_frame
	await RenderingServer.frame_post_draw
	var img := root.get_texture().get_image()
	layer.queue_free()
	img.convert(Image.FORMAT_RGBA8)
	return img.get_region(Rect2i(0, 0, mini(w, img.get_width()), mini(h, img.get_height())))


func _run() -> void:
	L = Lib.new(self, "CHOPSBS")
	if not await L.load_scene():
		_finish()
		return
	await L.choose_origin_first()
	var ok := true
	for m: String in MODES:
		ok = _load_mode(m) and ok
	if not ok:
		_finish()
		return
	var sr: Node = L.scene.get("starter_resources")
	var player: Node3D = L.player()
	var gv: Node = player.get("gathering_visual")
	rig = player.get("rig")
	var tree: Dictionary = {}
	for n: Variant in sr.get("nodes"):
		if str(n.id) == str(data.legacy.bin.tree):
			tree = n
	L.check(not tree.is_empty() and str(data.legacy.bin.tree) == str(data.v2.bin.tree), "same tree in both recordings (%s)" % str(data.legacy.bin.tree))
	L.check(int((data.legacy.bin.bone_names as Array).size()) == rig.get_bone_count(), "pose files match the game skeleton (%d bones)" % rig.get_bone_count())
	# ---- rows: [label, cycle, phase]
	var rows: Array = []
	for m: String in MODES:
		for wr: Dictionary in data[m].json.worst:
			var fi := int(wr.frame)
			var r: Dictionary = data[m].json.frames[fi]
			rows.append(["%s worst: %s" % [m, str(wr.why)], int(r.cycle), float(r.phase)])
	for p: Array in MID:
		rows.append(["mid-swing: %s" % p[1], 1, float(p[0])])
	var unique: Array = []
	for rr: Array in rows:
		var dup := false
		for u: Array in unique:
			if int(u[1]) == int(rr[1]) and absf(float(u[2]) - float(rr[2])) < 0.015:
				dup = true
		if not dup:
			unique.append(rr)
	print("CHOPSBS rows: ", unique)
	# ---- capture
	paused = true
	sr.call("_set_depleted", tree, false)
	var animator: Node = player.get("animator")
	if animator: animator.set("active", false)
	for c: Node in rig.get_children():
		if c is SkeletonModifier3D:
			(c as SkeletonModifier3D).active = false
	var axe: Node3D = (gv.get("tools") as Dictionary).get("AXE")
	if axe: axe.visible = true
	axe_node = axe
	L.check(axe != null and axe.is_visible_in_tree(), "the in-game AXE tool is shown in the right hand for every shot")
	var socket: Node3D = gv.get("socket")
	var cap := Cap.new()
	cap.hide_hud(self)
	var cam := Camera3D.new()
	cam.fov = 40.0
	cam.near = 0.05
	cam.far = 200.0
	root.add_child(cam)
	cam.current = true
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR))
	var sheet_rows: Array = []   # [label text, [legacy imgs], [v2 imgs]]
	for ri: int in unique.size():
		var row: Array = unique[ri]
		var ks := {}
		for m: String in MODES:
			ks[m] = _nearest(m, int(row[1]), float(row[2]))
		if int(ks.legacy) < 0 or int(ks.v2) < 0:
			L.check(false, "row %d (%s): both modes have swing %d" % [ri, row[0], int(row[1])])
			continue
		# one camera per view from the union of both poses' boxes
		var box := AABB()
		for mi: int in MODES.size():
			_pose(MODES[mi], int(ks[MODES[mi]]))
			for i: int in 2:
				await process_frame
			box = _arm_box() if mi == 0 else box.merge(_arm_box())
		var basis: Basis = data.legacy.bin.xf[int(ks.legacy)].basis
		var imgs := {"legacy": [], "v2": []}
		for view: String in VIEWS:
			var r := box.size.length() * 0.5
			Cap.frame(cam, box.get_center(), _view_dir(view, basis), r / tan(deg_to_rad(cam.fov * 0.5)) * 0.62, 0.1)
			cap.clear_line(cam, box, [player])
			var cleared := cap.describe()
			for m: String in MODES:
				_pose(m, int(ks[m]))
				for i: int in 3:
					await process_frame
				if socket:
					var want := rig.global_transform * rig.get_bone_global_pose(rig.find_bone("RightHand")).origin
					L.check(socket.global_position.distance_to(want) < 0.002, "row %d %s: the axe follows the recorded hand" % [ri, m])
				var fi := int(data[m].bin.frames[int(ks[m])])
				var path := "%srow%02d_%s_%s.png" % [DIR, ri + 1, m, view]
				var img: Image = await cap.shot(self, path, "%s | %s | f%d phase %.3f | %s | %s" % [m.to_upper(), view, fi, float(data[m].bin.phase[int(ks[m])]), row[0], cleared])
				L.check(FileAccess.file_exists(path), "%s saved" % path)
				var t := img.duplicate() as Image
				t.resize(TILE.x, TILE.y, Image.INTERPOLATE_LANCZOS)
				t.convert(Image.FORMAT_RGBA8)
				(imgs[m] as Array).append(t)
			cap.restore()
		var text := "ROW %d  %s  (swing %d, phase %.2f)\n%s\n%s" % [ri + 1, row[0], int(row[1]), float(row[2]), _row_numbers("legacy", int(ks.legacy)), _row_numbers("v2", int(ks.v2))]
		print("CHOPSBS ", text.replace("\n", " || "))
		sheet_rows.append([text, imgs.legacy, imgs.v2])
	# ---- sheet: header, then per row a 3-line strip and legacy | v2 tiles
	var strip_h := 84
	var gap := 8
	var w := TILE.x * 4 + gap
	var head_h := 36
	var sheet := Image.create_empty(w, head_h + sheet_rows.size() * (TILE.y + strip_h), false, Image.FORMAT_RGBA8)
	sheet.fill(Color(0.05, 0.05, 0.05))
	var head := await _text_image("LEGACY (left: front 3/4, side)    |    V2 candidate (right: same frames, same cameras)    foliage on the line cleared, world paused", w, head_h)
	sheet.blit_rect(head, Rect2i(Vector2i.ZERO, head.get_size()), Vector2i.ZERO)
	for k: int in sheet_rows.size():
		var y := head_h + k * (TILE.y + strip_h)
		var strip := await _text_image(str(sheet_rows[k][0]), w, strip_h)
		sheet.blit_rect(strip, Rect2i(Vector2i.ZERO, strip.get_size()), Vector2i(0, y))
		for c: int in 2:
			var a: Image = sheet_rows[k][1][c]
			sheet.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i(c * TILE.x, y + strip_h))
			var b: Image = sheet_rows[k][2][c]
			sheet.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(2 * TILE.x + gap + c * TILE.x, y + strip_h))
		sheet.fill_rect(Rect2i(2 * TILE.x, y + strip_h, gap, TILE.y), Color(1.0, 0.86, 0.35))
	var sp := EV + "chop_pose_side_by_side.png"
	Cap.save_png(sheet, sp)
	L.check(FileAccess.file_exists(sp), "sheet saved %s (%d rows)" % [sp, sheet_rows.size()])
	cap.restore_hud()
	_finish()


func _finish() -> void:
	var fails: PackedStringArray = L.get("fails") if L else PackedStringArray(["no lib"])
	print("CHOPSBS failed=", fails.size(), " ", fails)
	print("CHOPSBS RESULT ", "PASS" if fails.is_empty() else "FAIL")
	quit(0 if fails.is_empty() else 1)
