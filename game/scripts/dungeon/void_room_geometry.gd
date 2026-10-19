class_name VoidRoomGeometry
extends RefCounted
## The void hall's shapes (voidroom, Oct 12, 2026): a rounded-rectangle hall (long side along X, width along Z) built
## from plain triangles, every surface its own mesh. All static, all pure maths, so a test can check the shapes alone.
## Winding: Godot's front face is clockwise seen from the front, so `tri()` flips any triangle whose winding disagrees
## with the normal it was asked to face.
## The hall's outline is star-shaped around the centre; `outline_point(theta)` finds the wall along any direction.

const SEGMENTS := 128            ## outline samples around the hall (walls, floor ring, ceiling)


## Signed distance to a rounded rectangle (half-extents `half`, corner radius `r`); negative inside.
static func sd_round_box(p: Vector2, half: Vector2, r: float) -> float:
	var q := p.abs() - half + Vector2(r, r)
	return Vector2(maxf(q.x, 0.0), maxf(q.y, 0.0)).length() + minf(maxf(q.x, q.y), 0.0) - r


## Where the wall is along direction `theta` (radians; x along the length, y along the width), as (x, z).
static func outline_point(theta: float, half: Vector2, r: float) -> Vector2:
	var d := Vector2(cos(theta), sin(theta))
	var lo := 0.0
	var hi := half.length() + 1.0
	for _i in 40:
		var mid := 0.5 * (lo + hi)
		if sd_round_box(d * mid, half, r) < 0.0:
			lo = mid
		else:
			hi = mid
	return d * lo


## Unit normal of the wall at an outline point, pointing into the hall.
static func inward_normal(pt: Vector2, half: Vector2, r: float) -> Vector2:
	var e := 0.01
	var g := Vector2(sd_round_box(pt + Vector2(e, 0), half, r) - sd_round_box(pt - Vector2(e, 0), half, r),
			sd_round_box(pt + Vector2(0, e), half, r) - sd_round_box(pt - Vector2(0, e), half, r))
	return -g.normalized()


## All outline points for SEGMENTS evenly spaced directions starting at `theta0`.
static func outline(half: Vector2, r: float, theta0: float = 0.0) -> PackedVector2Array:
	var out := PackedVector2Array()
	for i in SEGMENTS:
		out.append(outline_point(theta0 + TAU * float(i) / float(SEGMENTS), half, r))
	return out


## Adds one triangle facing `n` (winding corrected), with a normal per vertex (`na`, `nb`, `nc`).
static func tri(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, n: Vector3, na: Vector3, nb: Vector3, nc: Vector3) -> void:
	if (b - a).cross(c - a).dot(n) > 0.0:   # counter-clockwise from the front: swap to clockwise
		var t := b
		b = c
		c = t
		var tn := nb
		nb = nc
		nc = tn
	st.set_normal(na)
	st.add_vertex(a)
	st.set_normal(nb)
	st.add_vertex(b)
	st.set_normal(nc)
	st.add_vertex(c)


## A quad a-b-c-d (in order around it) facing n, flat-shaded.
static func quad(st: SurfaceTool, a: Vector3, b: Vector3, c: Vector3, d: Vector3, n: Vector3) -> void:
	tri(st, a, b, c, n, n, n, n)
	tri(st, a, c, d, n, n, n, n)


## An axis-aligned box from `lo` to `hi`, flat-shaded, outward faces (top, sides; the bottom is left out).
static func box(st: SurfaceTool, lo: Vector3, hi: Vector3) -> void:
	quad(st, Vector3(lo.x, hi.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3.UP)
	quad(st, Vector3(lo.x, lo.y, hi.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3.BACK)
	quad(st, Vector3(lo.x, lo.y, lo.z), Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, hi.y, lo.z), Vector3(lo.x, hi.y, lo.z), Vector3.FORWARD)
	quad(st, Vector3(hi.x, lo.y, lo.z), Vector3(hi.x, lo.y, hi.z), Vector3(hi.x, hi.y, hi.z), Vector3(hi.x, hi.y, lo.z), Vector3.RIGHT)
	quad(st, Vector3(lo.x, lo.y, lo.z), Vector3(lo.x, lo.y, hi.z), Vector3(lo.x, hi.y, hi.z), Vector3(lo.x, hi.y, lo.z), Vector3.LEFT)


## The outer floor: a ring from the fight floor's edge (circle of `inner_r`) out to the wall, at height 0, facing up.
static func floor_ring(half: Vector2, corner: float, inner_r: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var n := SEGMENTS
	for i in n:
		var t0 := TAU * float(i) / float(n)
		var t1 := TAU * float(i + 1) / float(n)
		var o0 := outline_point(t0, half, corner)
		var o1 := outline_point(t1, half, corner)
		var a := Vector3(cos(t0) * inner_r, 0.0, sin(t0) * inner_r)
		var b := Vector3(cos(t1) * inner_r, 0.0, sin(t1) * inner_r)
		var c := Vector3(o1.x, 0.0, o1.y)
		var d := Vector3(o0.x, 0.0, o0.y)
		quad(st, a, b, c, d, Vector3.UP)
	return st.commit()


## The wall between direction angles `t_from` and `t_to` (radians, t_to > t_from), from y = 0 to `height`, facing in.
static func wall(half: Vector2, corner: float, height: float, t_from: float, t_to: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var steps := int(round(float(SEGMENTS) * (t_to - t_from) / TAU))
	for i in steps:
		var t0 := lerpf(t_from, t_to, float(i) / float(steps))
		var t1 := lerpf(t_from, t_to, float(i + 1) / float(steps))
		var p0 := outline_point(t0, half, corner)
		var p1 := outline_point(t1, half, corner)
		var n0 := inward_normal(p0, half, corner)
		var n1 := inward_normal(p1, half, corner)
		var v0 := Vector3(n0.x, 0.0, n0.y)
		var v1 := Vector3(n1.x, 0.0, n1.y)
		var nm := (v0 + v1).normalized()
		var b0 := Vector3(p0.x, 0.0, p0.y)
		var b1 := Vector3(p1.x, 0.0, p1.y)
		var t0v := b0 + Vector3.UP * height
		var t1v := b1 + Vector3.UP * height
		tri(st, b0, b1, t1v, nm, v0, v1, v1)
		tri(st, b0, t1v, t0v, nm, v0, v1, v0)
	return st.commit()


## Height of the ceiling at an (x, z) spot: `height` at the wall rising to `height + dome` over the middle.
static func ceiling_height(x: float, z: float, half: Vector2, corner: float, height: float, dome: float) -> float:
	var p := Vector2(x, z)
	if p.length() < 0.001:
		return height + dome
	var wall_pt := outline_point(atan2(p.y, p.x), half, corner)
	var f := clampf(p.length() / maxf(wall_pt.length(), 0.001), 0.0, 1.0)
	return height + dome * (1.0 - f * f)


## The ceiling: a shallow dome (rings from the wall inward), facing down.
static func ceiling(half: Vector2, corner: float, height: float, dome: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rings := 6
	var n := SEGMENTS
	for r in rings:
		var f0 := 1.0 - float(r) / float(rings)
		var f1 := 1.0 - float(r + 1) / float(rings)
		for i in n:
			var t0 := TAU * float(i) / float(n)
			var t1 := TAU * float(i + 1) / float(n)
			var w0 := outline_point(t0, half, corner)
			var w1 := outline_point(t1, half, corner)
			var a := _ceil_vertex(w0, f0, height, dome)
			var b := _ceil_vertex(w1, f0, height, dome)
			var c := _ceil_vertex(w1, f1, height, dome)
			var d := _ceil_vertex(w0, f1, height, dome)
			var n_a := _ceil_normal(w0, f0, dome)
			var n_b := _ceil_normal(w1, f0, dome)
			var n_c := _ceil_normal(w1, f1, dome)
			var n_d := _ceil_normal(w0, f1, dome)
			var nf := (n_a + n_b + n_c + n_d).normalized()
			if f1 <= 0.0001:
				tri(st, a, b, d, nf, n_a, n_b, n_d)
			else:
				tri(st, a, b, c, nf, n_a, n_b, n_c)
				tri(st, a, c, d, nf, n_a, n_c, n_d)
	return st.commit()


static func _ceil_vertex(wall_pt: Vector2, f: float, height: float, dome: float) -> Vector3:
	return Vector3(wall_pt.x * f, height + dome * (1.0 - f * f), wall_pt.y * f)


static func _ceil_normal(wall_pt: Vector2, f: float, dome: float) -> Vector3:
	# y = H + dome (1 - f^2), f = r / R: slope along the radial direction is -2 dome f / R
	var rr := maxf(wall_pt.length(), 0.001)
	var slope := -2.0 * dome * f / rr
	var dir := wall_pt / rr
	return Vector3(slope * dir.x, -1.0, slope * dir.y).normalized()


## The boss step: two low tiers at the far (east) end, flat-shaded boxes in one mesh.
static func step(x_from: float, x_to: float, half_z: float, tier: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	box(st, Vector3(x_from, -0.3, -half_z), Vector3(x_to, tier, half_z))
	box(st, Vector3(x_from + (x_to - x_from) * 0.38, -0.3, -half_z * 0.62), Vector3(x_to, tier * 2.0, half_z * 0.62))
	return st.commit()


## A round pillar from y = 0 to `height`, `sides` flat faces, a slightly wider foot and capital (one mesh).
static func pillar(radius: float, height: float, sides: int = 10) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var bands := [[0.0, 1.22], [0.5, 1.22], [0.5, 1.0], [height - 0.5, 1.0], [height - 0.5, 1.22], [height, 1.22]]
	for k in range(bands.size() - 1):
		var y0: float = bands[k][0]
		var y1: float = bands[k + 1][0]
		var r0 := radius * float(bands[k][1])
		var r1 := radius * float(bands[k + 1][1])
		for i in sides:
			var a0 := TAU * float(i) / float(sides)
			var a1 := TAU * float(i + 1) / float(sides)
			var am := 0.5 * (a0 + a1)
			var nrm := Vector3(cos(am), 0.0, sin(am))
			var b0 := Vector3(cos(a0) * r0, y0, sin(a0) * r0)
			var b1 := Vector3(cos(a1) * r0, y0, sin(a1) * r0)
			var t1 := Vector3(cos(a1) * r1, y1, sin(a1) * r1)
			var t0 := Vector3(cos(a0) * r1, y1, sin(a0) * r1)
			if absf(y1 - y0) > 0.001:
				quad(st, b0, b1, t1, t0, nrm)
			else:   # a flat ledge between two radii: facing up or down
				var up := Vector3.UP if r1 < r0 else Vector3.DOWN
				quad(st, b0, b1, t1, t0, up)
	return st.commit()


## The glass door: an arch frame with the opening filled by a thin pane (front and back), one surface. Local origin at
## the middle of the foot, the opening faces +Z. Returns the mesh; `opening_half_w` and `opening_h` size the hole.
static func door_arch(opening_half_w: float, opening_h: float, frame: float, depth: float) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arc_n := 18
	var straight := opening_h - opening_half_w
	var inner: Array[Vector2] = []
	var outer: Array[Vector2] = []
	var ro := opening_half_w + frame
	for prof in 2:
		var r := opening_half_w if prof == 0 else ro
		var pts: Array[Vector2] = []
		pts.append(Vector2(-r, -0.3))
		pts.append(Vector2(-r, straight))
		for k in range(1, arc_n):
			var a := PI - PI * float(k) / float(arc_n)
			pts.append(Vector2(cos(a) * r, straight + sin(a) * r))
		pts.append(Vector2(r, straight))
		pts.append(Vector2(r, -0.3))
		if prof == 0:
			inner = pts
		else:
			outer = pts
	var hd := depth * 0.5
	var m := inner.size()
	# front and back bands between the outer and inner profiles
	for k in range(m - 1):
		for side in 2:
			var z := hd if side == 0 else -hd
			var nz := Vector3(0, 0, 1.0 if side == 0 else -1.0)
			quad(st, Vector3(outer[k].x, outer[k].y, z), Vector3(outer[k + 1].x, outer[k + 1].y, z),
					Vector3(inner[k + 1].x, inner[k + 1].y, z), Vector3(inner[k].x, inner[k].y, z), nz)
	# the tunnel (inner profile) and the outer skin
	for k in range(m - 1):
		var di := inner[k + 1] - inner[k]
		var ni := Vector3(di.y, -di.x, 0.0).normalized()   # perpendicular, towards the opening's middle
		if Vector2(ni.x, ni.y).dot(Vector2(0, straight) - inner[k]) < 0.0:
			ni = -ni
		quad(st, Vector3(inner[k].x, inner[k].y, -hd), Vector3(inner[k + 1].x, inner[k + 1].y, -hd),
				Vector3(inner[k + 1].x, inner[k + 1].y, hd), Vector3(inner[k].x, inner[k].y, hd), ni)
		var dout := outer[k + 1] - outer[k]
		var no := Vector3(dout.y, -dout.x, 0.0).normalized()
		if Vector2(no.x, no.y).dot(Vector2(0, straight) - outer[k]) > 0.0:
			no = -no
		quad(st, Vector3(outer[k].x, outer[k].y, -hd), Vector3(outer[k + 1].x, outer[k + 1].y, -hd),
				Vector3(outer[k + 1].x, outer[k + 1].y, hd), Vector3(outer[k].x, outer[k].y, hd), no)
	# the pane: a fan over the opening (front and back), set a little inside the frame
	var pane_z := 0.0
	for side in 2:
		var nz := Vector3(0, 0, 1.0 if side == 0 else -1.0)
		var bottom_l := Vector3(-opening_half_w, 0.0, pane_z)
		var bottom_r := Vector3(opening_half_w, 0.0, pane_z)
		# lower rectangle
		quad(st, bottom_l, bottom_r, Vector3(opening_half_w, straight, pane_z), Vector3(-opening_half_w, straight, pane_z), nz)
		# the arch cap, a fan from the middle of the springing line
		var base := Vector3(0.0, straight, pane_z)
		for k in range(0, arc_n):
			var a0 := PI - PI * float(k) / float(arc_n)
			var a1 := PI - PI * float(k + 1) / float(arc_n)
			var p0 := Vector3(cos(a0) * opening_half_w, straight + sin(a0) * opening_half_w, pane_z)
			var p1 := Vector3(cos(a1) * opening_half_w, straight + sin(a1) * opening_half_w, pane_z)
			tri(st, base, p0, p1, nz, nz, nz, nz)
	return st.commit()


## A soft glowing band along the opening's edge on both faces of the door (so the arch reads as a door in a dark wall).
## Same local space as door_arch. It reaches `out` metres outside the opening edge and `width` inside it, a hair proud of the
## frame faces, and carries UV.x = 0 (far outside) .. 1 (far inside), so the glow shader can fade it smoothly on both sides.
static func door_trim(opening_half_w: float, opening_h: float, width: float, depth: float, out: float = 0.0) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var arc_n := 18
	var straight := opening_h - opening_half_w
	var hd := depth * 0.5 + 0.015
	var ro := opening_half_w + out
	var ri := opening_half_w - width
	var outer: Array[Vector2] = [Vector2(-ro, 0.0), Vector2(-ro, straight)]
	var inner: Array[Vector2] = [Vector2(-ri, 0.0), Vector2(-ri, straight)]
	for k in range(1, arc_n):
		var a := PI - PI * float(k) / float(arc_n)
		outer.append(Vector2(cos(a) * ro, straight + sin(a) * ro))
		inner.append(Vector2(cos(a) * ri, straight + sin(a) * ri))
	outer.append_array([Vector2(ro, straight), Vector2(ro, 0.0)])
	inner.append_array([Vector2(ri, straight), Vector2(ri, 0.0)])
	for k in range(outer.size() - 1):
		for side in 2:
			var z := hd if side == 0 else -hd
			var nz := Vector3(0, 0, 1.0 if side == 0 else -1.0)
			var a0 := Vector3(outer[k].x, outer[k].y, z)
			var b0 := Vector3(outer[k + 1].x, outer[k + 1].y, z)
			var c0 := Vector3(inner[k + 1].x, inner[k + 1].y, z)
			var d0 := Vector3(inner[k].x, inner[k].y, z)
			# (the strip runs outer -> inner, so u is 0 on the outer edge and 1 on the inner edge)
			for tri_pts: Array in [[a0, b0, c0, 0.0, 0.0, 1.0], [a0, c0, d0, 0.0, 1.0, 1.0]]:
				for j in 3:
					st.set_normal(nz)
					st.set_uv(Vector2(tri_pts[3 + j], 0.0))
					st.add_vertex(tri_pts[j])
	return st.commit()


## A flat ring of soft light for the fight area's edge: centred on radius `r_mid`, `half_w` to each side, at height y, facing up.
## UV.x runs 0 (inner edge) .. 1 (outer edge), so void_door_glow.gdshader fades it smoothly on both sides.
static func glow_ring(r_mid: float, half_w: float, y: float, segs: int) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var r0 := r_mid - half_w
	var r1 := r_mid + half_w
	for i in segs:
		var a0 := TAU * float(i) / float(segs)
		var a1 := TAU * float(i + 1) / float(segs)
		var p00 := Vector3(cos(a0) * r0, y, sin(a0) * r0)
		var p01 := Vector3(cos(a1) * r0, y, sin(a1) * r0)
		var p11 := Vector3(cos(a1) * r1, y, sin(a1) * r1)
		var p10 := Vector3(cos(a0) * r1, y, sin(a0) * r1)
		for t: Array in [[p00, p01, p11, 0.0, 0.0, 1.0], [p00, p11, p10, 0.0, 1.0, 1.0]]:
			for j in 3:
				st.set_normal(Vector3.UP)
				st.set_uv(Vector2(t[3 + j], 0.0))
				st.add_vertex(t[j])
	return st.commit()


## A flat strip of soft light along the segment a-b (both at height y), `half_w` to each side, facing up. UV.x runs 0 on the
## `side` (a unit xz direction) edge .. 1 on the opposite edge.
static func glow_strip(a: Vector3, b: Vector3, half_w: float, side: Vector3) -> ArrayMesh:
	var st := SurfaceTool.new()
	st.begin(Mesh.PRIMITIVE_TRIANGLES)
	var o := side.normalized() * half_w
	var a0 := a + o
	var b0 := b + o
	var a1 := a - o
	var b1 := b - o
	for t: Array in [[a0, b0, b1, 0.0, 0.0, 1.0], [a0, b1, a1, 0.0, 1.0, 1.0]]:
		for j in 3:
			st.set_normal(Vector3.UP)
			st.set_uv(Vector2(t[3 + j], 0.0))
			st.add_vertex(t[j])
	return st.commit()
