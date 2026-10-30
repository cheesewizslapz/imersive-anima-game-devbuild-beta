extends RefCounted
## Review captures that foliage can never block (2026-10-29, gathering-visuals plan step 5).
## Research: docs/research/2026-10-29-gathering-visuals-arm-stump-marker.md section 4. Leaves have no collision, so a
## physics ray cannot see them; this helper tests the RENDERED geometry instead (world AABBs, then the mesh triangles).
##
## Usage from any SceneTree test (every call that renders must be awaited):
##   const Cap := preload("res://tests/capture_lib.gd")
##   var cap := Cap.new()
##   Cap.frame(cam, subject_point, dir, 3.0, 0.4)                    # place the camera
##   var hidden := cap.clear_line(cam, subject, keep)                 # subject = Vector3 or AABB; keep = [player, trunk...]
##   await cap.shot(self, "res://evidence/x.png", cap.describe())     # PNG with a stamped label
##   cap.restore()                                                    # everything back exactly as it was
##   var r: Dictionary = await cap.pair(self, cam, subject, keep, "res://evidence/x")   # x_normal / x_cleared / x_pair.png
##   var v: Dictionary = await cap.visible_fraction(self, cam, [player])  # how much of the subject the camera really sees
##
## Hiding rules (all recorded, restore() puts them back):
## - a MeshInstance3D / other GeometryInstance3D on the line is taken out of the camera pass. If it cast shadows it is
##   switched to SHADOWS_ONLY (its shadow stays, so the light on the subject does not change); otherwise visible=false.
## - a MultiMeshInstance3D: only the instances on the line are hidden (instance transform scaled to zero), unless
##   whole_multimesh is true, then the whole node is hidden like a mesh.
## - never hidden: anything under a keep node, anything whose world AABB is longer than max_size (terrain, ground), and
##   anything the camera's cull_mask does not draw anyway.

const PROBE_LAYER := 1 << 19   ## render layer 20; nothing in the game uses it (grep of scripts/ on 2026-10-29)

var grow := 0.25              ## metres added around the line (Vector3 subject: radius of the ray cone at the subject)
var precise := true           ## false = AABB test only (hides more); true = AABB, then mesh triangles
var keep_shadows := true      ## hide with SHADOWS_ONLY when the object cast shadows
var whole_multimesh := false
var max_size := 30.0
var settle_frames := 12       ## frames rendered before a capture (TAA and volumetric fog are temporal)
var grid := Vector2i(9, 15)   ## rays across an AABB subject's screen rectangle
var hidden: Array = []        ## records of what clear_line hid
var skipped_large: Array = [] ## names of large objects on the line that were left alone
var _tri := {}                ## Mesh -> TriangleMesh cache
var _hud: Array = []


## Places cam at subject + flat(dir) * dist, raised by height, looking at subject.
static func frame(cam: Camera3D, subject: Vector3, dir: Vector3, dist: float, height: float) -> void:
	var d := Vector3(dir.x, 0.0, dir.z)
	if d.length() < 0.001:
		d = Vector3.BACK
	var eye := subject + d.normalized() * dist + Vector3.UP * height
	cam.global_position = eye
	var up := Vector3.UP if absf((subject - eye).normalized().dot(Vector3.UP)) < 0.98 else Vector3.FORWARD
	cam.look_at(subject, up)


## World AABB of every visible GeometryInstance3D under the given nodes (the subject's box for clear_line).
static func world_aabb(nodes: Array) -> AABB:
	var box := AABB()
	var first := true
	for n: Variant in nodes:
		var list: Array = (n as Node).find_children("*", "GeometryInstance3D", true, false)
		if n is GeometryInstance3D:
			list.append(n)
		for g: Variant in list:
			var gi := g as GeometryInstance3D
			if not gi.is_visible_in_tree():
				continue
			var b: AABB = gi.global_transform * gi.get_aabb()
			box = b if first else box.merge(b)
			first = false
	return box


## Rays from the camera (past its near plane) to the subject. Vector3: a cone of 17 rays reaching radius `grow` at the
## subject. AABB: a grid over the box's screen rectangle, ending on the plane through the box centre.
func rays(cam: Camera3D, subject: Variant) -> Array:
	var eye := cam.global_position
	var ends: Array[Vector3] = []
	if subject is AABB:
		var box: AABB = subject
		var depth := (box.get_center() - eye).dot(-cam.global_basis.z)
		var r := screen_rect(cam, box)
		for iy: int in grid.y:
			for ix: int in grid.x:
				var sp := r.position + Vector2(r.size.x * ix / float(grid.x - 1), r.size.y * iy / float(grid.y - 1))
				ends.append(cam.project_position(sp, depth))
	else:
		var p: Vector3 = subject
		var f := (p - eye).normalized()
		var u := f.cross(Vector3.UP)
		if u.length() < 0.01:
			u = f.cross(Vector3.RIGHT)
		u = u.normalized()
		var v := u.cross(f).normalized()
		ends.append(p)
		for ring: float in [grow, grow * 0.5]:
			for k: int in 8:
				var a := TAU * k / 8.0
				ends.append(p + (u * cos(a) + v * sin(a)) * ring)
	var out: Array = []
	for e: Vector3 in ends:
		out.append([eye + (e - eye).normalized() * cam.near, e])
	return out


## Pixel rectangle of a world box on screen (clamped to the viewport).
static func screen_rect(cam: Camera3D, box: AABB) -> Rect2:
	var lo := Vector2(INF, INF)
	var hi := Vector2(-INF, -INF)
	for i: int in 8:
		var s := cam.unproject_position(box.get_endpoint(i))
		lo = Vector2(minf(lo.x, s.x), minf(lo.y, s.y))
		hi = Vector2(maxf(hi.x, s.x), maxf(hi.y, s.y))
	var vs := cam.get_viewport().get_visible_rect().size
	lo = Vector2(clampf(lo.x, 0, vs.x - 1), clampf(lo.y, 0, vs.y - 1))
	hi = Vector2(clampf(hi.x, 0, vs.x - 1), clampf(hi.y, 0, vs.y - 1))
	return Rect2(lo, hi - lo)


## Everything the camera draws that is on the line to the subject, without changing anything.
## Each hit: {"node": GeometryInstance3D, "instances": PackedInt32Array (MultiMesh only)}.
func line_hits(cam: Camera3D, subject: Variant, keep: Array) -> Array:
	var rs := rays(cam, subject)
	var bundle := AABB(rs[0][0], Vector3.ZERO)
	for r: Array in rs:
		bundle = bundle.expand(r[0]).expand(r[1])
	bundle = bundle.grow(grow)
	skipped_large = []
	var out: Array = []
	for g: Variant in cam.get_tree().root.find_children("*", "GeometryInstance3D", true, false):
		var gi := g as GeometryInstance3D
		if not gi.is_visible_in_tree() or (gi.layers & cam.cull_mask) == 0:
			continue
		if gi.cast_shadow == GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY:
			continue
		if _kept(gi, keep):
			continue
		var wb: AABB = (gi.global_transform * gi.get_aabb()).grow(grow)
		if not wb.intersects(bundle) or not _box_hits(wb, rs):
			continue
		if gi is MultiMeshInstance3D and not whole_multimesh and _mm_ok(gi as MultiMeshInstance3D):
			var idx := _mm_hits(gi as MultiMeshInstance3D, rs, bundle)
			if not idx.is_empty():
				out.append({"node": gi, "instances": idx})
			continue
		if wb.get_longest_axis_size() - 2.0 * grow > max_size:
			# terrain, ground sheets: never hidden; named when its triangles really are on the line
			if not precise or not (gi is MeshInstance3D) or _mesh_hits((gi as MeshInstance3D).mesh, gi.global_transform, rs):
				skipped_large.append(str(gi.name))
			continue
		if precise and gi is MeshInstance3D and (gi as MeshInstance3D).skin == null:
			if not _mesh_hits((gi as MeshInstance3D).mesh, gi.global_transform, rs):
				continue
		out.append({"node": gi, "instances": PackedInt32Array()})
	return out


## Hides everything on the line from the camera to the subject (see the rules at the top). Returns the records.
func clear_line(cam: Camera3D, subject: Variant, keep: Array) -> Array:
	for h: Dictionary in line_hits(cam, subject, keep):
		var gi: GeometryInstance3D = h.node
		var rec := {"node": gi, "name": str(gi.name), "path": str(gi.get_path()), "visible": gi.visible,
			"cast_shadow": gi.cast_shadow, "instances": {}}
		var idx: PackedInt32Array = h.instances
		if not idx.is_empty():
			var mm := (gi as MultiMeshInstance3D).multimesh
			for i: int in idx:
				var t := mm.get_instance_transform(i)
				rec.instances[i] = t
				mm.set_instance_transform(i, Transform3D(Basis.from_scale(Vector3.ZERO), t.origin))
		elif keep_shadows and gi.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF:
			gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_SHADOWS_ONLY
		else:
			gi.visible = false
		hidden.append(rec)
	return hidden


## Puts back everything clear_line hid, newest first.
func restore() -> void:
	for k: int in range(hidden.size() - 1, -1, -1):
		var rec: Dictionary = hidden[k]
		var gi: GeometryInstance3D = rec.node
		if not is_instance_valid(gi):
			continue
		if not (rec.instances as Dictionary).is_empty():
			var mm := (gi as MultiMeshInstance3D).multimesh
			for i: Variant in rec.instances:
				mm.set_instance_transform(int(i), rec.instances[i])
		gi.cast_shadow = rec.cast_shadow
		gi.visible = rec.visible
	hidden = []


## "foliage hidden: 3 objects (+12 plant instances)" / "nothing in the way".
func describe() -> String:
	if hidden.is_empty():
		return "nothing in the way (0 hidden)"
	var objects := 0
	var instances := 0
	for rec: Dictionary in hidden:
		if (rec.instances as Dictionary).is_empty():
			objects += 1
		else:
			instances += (rec.instances as Dictionary).size()
	var s := "foliage hidden: %d object%s" % [objects, "" if objects == 1 else "s"]
	if instances > 0:
		s += " + %d plant instance%s" % [instances, "" if instances == 1 else "s"]
	return s + (" (shadows kept)" if keep_shadows else "")


## Short list for logs/JSON.
func hidden_summary() -> Array:
	var out: Array = []
	for rec: Dictionary in hidden:
		var n := (rec.instances as Dictionary).size()
		out.append(rec.name + (" x%d instances" % n if n > 0 else ""))
	return out


## Hides every CanvasLayer (HUD) under root; restore_hud() shows them again.
func hide_hud(tree: SceneTree) -> void:
	for l: Variant in tree.root.find_children("*", "CanvasLayer", true, false):
		if (l as CanvasLayer).visible:
			(l as CanvasLayer).visible = false
			_hud.append(l)


func restore_hud() -> void:
	for l: Variant in _hud:
		if is_instance_valid(l):
			(l as CanvasLayer).visible = true
	_hud = []


## Renders settle_frames frames, saves the viewport as PNG (res:// or user:// or absolute) with `label` stamped at the
## top-left (nothing stamped when label is ""). Returns the Image (without needing the file).
func shot(target: Object, path: String, label: String = "") -> Image:
	var vp: Viewport = target as Viewport if target is Viewport else (target as SceneTree).root
	var tree := vp.get_tree()
	var layer: CanvasLayer = null
	if label != "":
		layer = CanvasLayer.new()
		layer.layer = 128
		var bg := ColorRect.new()
		bg.color = Color(0, 0, 0, 0.72)
		bg.position = Vector2(10, 10)
		var text := Label.new()
		text.text = label
		text.add_theme_font_size_override("font_size", 22)
		text.add_theme_color_override("font_color", Color(1.0, 0.86, 0.35))
		text.position = Vector2(20, 14)
		bg.size = Vector2(text.get_minimum_size().x + 20, 38)
		layer.add_child(bg)
		layer.add_child(text)
		vp.add_child(layer)
	for i: int in settle_frames:
		await tree.process_frame
	await RenderingServer.frame_post_draw
	var img := vp.get_texture().get_image()
	if layer != null:
		layer.queue_free()
	if path != "":
		save_png(img, path)
	return img


static func save_png(img: Image, path: String) -> void:
	var p := ProjectSettings.globalize_path(path) if (path.begins_with("res://") or path.begins_with("user://")) else path
	DirAccess.make_dir_recursive_absolute(p.get_base_dir())
	img.save_png(p)


## Normal shot, then clear_line + cleared shot, then restore(), then both side by side.
## Saves <base>_normal.png, <base>_cleared.png and <base>_pair.png. Returns paths, images and what was hidden.
func pair(target: Object, cam: Camera3D, subject: Variant, keep: Array, base: String) -> Dictionary:
	var normal := await shot(target, base + "_normal.png", "normal view (what the player sees)")
	clear_line(cam, subject, keep)
	var text := describe()
	var summary := hidden_summary()
	var cleared := await shot(target, base + "_cleared.png", text)
	var count := hidden.size()
	restore()
	var both := side_by_side(normal, cleared)
	save_png(both, base + "_pair.png")
	return {"normal": base + "_normal.png", "cleared": base + "_cleared.png", "pair": base + "_pair.png",
		"label": text, "hidden_count": count, "hidden": summary, "skipped_large": skipped_large.duplicate(),
		"normal_image": normal, "cleared_image": cleared}


static func side_by_side(a: Image, b: Image, gap: int = 8) -> Image:
	a.convert(Image.FORMAT_RGBA8)
	b.convert(Image.FORMAT_RGBA8)
	var out := Image.create_empty(a.get_width() + gap + b.get_width(), maxi(a.get_height(), b.get_height()), false, Image.FORMAT_RGBA8)
	out.fill(Color(0.05, 0.05, 0.05))
	out.blit_rect(a, Rect2i(Vector2i.ZERO, a.get_size()), Vector2i.ZERO)
	out.blit_rect(b, Rect2i(Vector2i.ZERO, b.get_size()), Vector2i(a.get_width() + gap, 0))
	return out


## How much of the subject the camera really sees, from three renders using spare render layer 20:
## A = the subject alone in flat unshaded magenta (no fog, no lighting): its exact silhouette = the mask;
## C = the scene as it is; D = the same scene without the subject (its shadow stays).
## visible = mask pixels where C differs from D by more than threshold; fraction = visible / mask
## (1.0 = nothing in front of the subject). Leaves the scene and the camera exactly as found.
## (2026-10-29 first version compared A against an empty render; that failed: the subject's glow/fog shifted the
## whole background by ~0.08, so the "mask" was most of the frame. The magenta silhouette has no such leak.)
func visible_fraction(target: Object, cam: Camera3D, subject_nodes: Array, threshold: float = 0.06, dump: String = "") -> Dictionary:
	var geoms: Array = []
	for n: Variant in subject_nodes:
		var list: Array = (n as Node).find_children("*", "GeometryInstance3D", true, false)
		if n is GeometryInstance3D:
			list.append(n)
		for g: Variant in list:
			if (g as GeometryInstance3D).is_visible_in_tree():
				geoms.append(g)
	var saved := {}
	var saved_mat := {}
	for g: Variant in geoms:
		saved[g] = (g as GeometryInstance3D).layers
		saved_mat[g] = (g as GeometryInstance3D).material_override
	var flat := StandardMaterial3D.new()
	flat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	flat.albedo_color = Color(0.8, 0.0, 0.8)
	flat.disable_fog = true
	var mask0 := cam.cull_mask
	var rect := screen_rect(cam, world_aabb(subject_nodes)).grow(6)
	for g: Variant in geoms:
		(g as GeometryInstance3D).layers = PROBE_LAYER
		(g as GeometryInstance3D).material_override = flat
	cam.cull_mask = PROBE_LAYER
	var a := await shot(target, "")
	for g: Variant in geoms:
		(g as GeometryInstance3D).material_override = saved_mat[g]
		(g as GeometryInstance3D).layers = int(saved[g]) & ~PROBE_LAYER
	cam.cull_mask = mask0 & ~PROBE_LAYER
	var c := await shot(target, "")
	for g: Variant in geoms:
		(g as GeometryInstance3D).layers = PROBE_LAYER
	var d := await shot(target, "")
	for g: Variant in geoms:
		(g as GeometryInstance3D).layers = int(saved[g])
	cam.cull_mask = mask0
	if dump != "":
		save_png(a, dump + "_A_subject_silhouette.png")
		save_png(c, dump + "_C_scene.png"); save_png(d, dump + "_D_scene_without_subject.png")
	var vs := a.get_size()
	var x0 := clampi(int(rect.position.x), 0, vs.x - 1)
	var y0 := clampi(int(rect.position.y), 0, vs.y - 1)
	var x1 := clampi(int(rect.end.x), 0, vs.x - 1)
	var y1 := clampi(int(rect.end.y), 0, vs.y - 1)
	var m := 0
	var v := 0
	for y: int in range(y0, y1 + 1):
		for x: int in range(x0, x1 + 1):
			var p := a.get_pixel(x, y)
			if p.r > 0.4 and p.b > 0.4 and p.g < 0.2 and absf(p.r - p.b) < 0.25:
				m += 1
				if _diff(c.get_pixel(x, y), d.get_pixel(x, y)) > threshold:
					v += 1
	return {"mask_px": m, "visible_px": v, "fraction": (float(v) / m) if m > 0 else 0.0,
		"rect": [x0, y0, x1, y1], "threshold": threshold}


static func _diff(p: Color, q: Color) -> float:
	return maxf(absf(p.r - q.r), maxf(absf(p.g - q.g), absf(p.b - q.b)))


static func _kept(n: Node, keep: Array) -> bool:
	for k: Variant in keep:
		if k != null and is_instance_valid(k) and (n == k or (k as Node).is_ancestor_of(n)):
			return true
	return false


static func _box_hits(box: AABB, rs: Array) -> bool:
	for r: Array in rs:
		if box.has_point(r[0]) or box.intersects_segment(r[0], r[1]) != null:
			return true
	return false


static func _mm_ok(mmi: MultiMeshInstance3D) -> bool:
	return mmi.multimesh != null and mmi.multimesh.mesh != null and mmi.multimesh.transform_format == MultiMesh.TRANSFORM_3D


func _mm_hits(mmi: MultiMeshInstance3D, rs: Array, bundle: AABB) -> PackedInt32Array:
	var mm := mmi.multimesh
	var mesh_box := mm.mesh.get_aabb()
	var count := mm.instance_count if mm.visible_instance_count < 0 else mini(mm.visible_instance_count, mm.instance_count)
	var out := PackedInt32Array()
	for i: int in count:
		var xf := mmi.global_transform * mm.get_instance_transform(i)
		if absf(xf.basis.determinant()) < 1e-9:
			continue
		var ib: AABB = (xf * mesh_box).grow(grow)
		if not ib.intersects(bundle) or not _box_hits(ib, rs):
			continue
		if precise and not _mesh_hits(mm.mesh, xf, rs):
			continue
		out.append(i)
	return out


func _mesh_hits(mesh: Mesh, xf: Transform3D, rs: Array) -> bool:
	if mesh == null:
		return false
	if not _tri.has(mesh):
		_tri[mesh] = mesh.generate_triangle_mesh()
	var tm: TriangleMesh = _tri[mesh]
	if tm == null:
		return true   # no triangles to test: trust the AABB
	var inv := xf.affine_inverse()
	for r: Array in rs:
		if not tm.intersect_segment(inv * (r[0] as Vector3), inv * (r[1] as Vector3)).is_empty():
			return true
	return false
