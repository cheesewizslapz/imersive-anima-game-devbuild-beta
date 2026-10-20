"""Art track 1-40 shared Blender library (Blender 5.2.2, run headless with -b).
- Shared material registry: neutral textures + per-band tint (glTF baseColorFactor), cached by key.
- bmesh builders with explicit UVs (no edit-mode ops): lathe, tube/rope, box, rock, lens-extrude, leaf.
- Item assembly, origin rules (props at feet, held items at Grip_Main), marker empties, glTF export
  (GLTF_SEPARATE with one shared texture folder), icon render.
Units: 1 Blender unit = 1 m. Blender Z up (exporter converts to Godot Y up).
"""
import bpy, bmesh, math, os, random
from mathutils import Vector, Matrix, noise

ROOT = os.path.dirname(os.path.abspath(__file__))
TEX_KIT = os.path.normpath(os.path.join(ROOT, "..", "textures", "kit"))
TEX_TY = os.path.normpath(os.path.join(ROOT, "..", "textures", "tyler_woodland"))

# ----------------------------------------------------------------------------- scene
def reset_scene():
    bpy.ops.wm.read_factory_settings(use_empty=True)
    sc = bpy.context.scene
    sc.unit_settings.system = "METRIC"; sc.unit_settings.scale_length = 1.0
    return sc

def collection(name, parent=None):
    c = bpy.data.collections.get(name) or bpy.data.collections.new(name)
    p = parent or bpy.context.scene.collection
    if c.name not in [x.name for x in p.children]:
        p.children.link(c)
    return c

# ----------------------------------------------------------------------------- materials
_IMG = {}
def img(name, colorspace="sRGB"):
    key = (name, colorspace)
    if key in _IMG: return _IMG[key]
    for d in (TEX_KIT, TEX_TY):
        p = os.path.join(d, name + ".png")
        if os.path.exists(p):
            im = bpy.data.images.load(p, check_existing=True)
            im.colorspace_settings.name = colorspace
            _IMG[key] = im
            return im
    raise FileNotFoundError(name)

_MAT = {}
def mat(name, tex=None, tint=(1, 1, 1), rough=0.8, metal=0.0, normal=None, nstrength=0.6,
        emit_tex=None, emit=(0, 0, 0), emit_strength=1.0, alpha=1.0, double=False, cut=False):
    """One material per unique key. tex = colour texture name (neutral), tint = baseColorFactor."""
    if name in _MAT: return _MAT[name]
    m = bpy.data.materials.new(name)
    m.use_nodes = True
    nt = m.node_tree
    bsdf = next(n for n in nt.nodes if n.type == "BSDF_PRINCIPLED")
    tint4 = (tint[0], tint[1], tint[2], 1.0)
    if tex:
        t = nt.nodes.new("ShaderNodeTexImage"); t.image = img(tex)
        mix = nt.nodes.new("ShaderNodeMix"); mix.data_type = "RGBA"; mix.blend_type = "MULTIPLY"
        ins = {s.identifier: s for s in mix.inputs}; outs = {s.identifier: s for s in mix.outputs}
        ins["Factor_Float"].default_value = 1.0
        nt.links.new(t.outputs["Color"], ins["A_Color"])
        ins["B_Color"].default_value = tint4
        nt.links.new(outs["Result_Color"], bsdf.inputs["Base Color"])
    else:
        bsdf.inputs["Base Color"].default_value = tint4
    bsdf.inputs["Roughness"].default_value = rough
    bsdf.inputs["Metallic"].default_value = metal
    if normal:
        tn = nt.nodes.new("ShaderNodeTexImage"); tn.image = img(normal, "Non-Color")
        nm = nt.nodes.new("ShaderNodeNormalMap"); nm.inputs["Strength"].default_value = nstrength
        nt.links.new(tn.outputs["Color"], nm.inputs["Color"]); nt.links.new(nm.outputs["Normal"], bsdf.inputs["Normal"])
    if emit_tex:
        te = nt.nodes.new("ShaderNodeTexImage"); te.image = img(emit_tex)
        nt.links.new(te.outputs["Color"], bsdf.inputs["Emission Color"])
        bsdf.inputs["Emission Strength"].default_value = emit_strength
    elif max(emit) > 0:
        bsdf.inputs["Emission Color"].default_value = (emit[0], emit[1], emit[2], 1)
        bsdf.inputs["Emission Strength"].default_value = emit_strength
    if cut and tex:  # alpha-clip foliage: texture alpha -> Round -> BSDF alpha (glTF exporter writes alphaMode MASK)
        rnd = nt.nodes.new("ShaderNodeMath"); rnd.operation = "ROUND"
        nt.links.new(t.outputs["Alpha"], rnd.inputs[0]); nt.links.new(rnd.outputs[0], bsdf.inputs["Alpha"])
        try: m.surface_render_method = "DITHERED"
        except Exception: pass
    if alpha < 1.0:
        bsdf.inputs["Alpha"].default_value = alpha
        try: m.surface_render_method = "BLENDED"
        except Exception: pass
    m.use_backface_culling = not double
    _MAT[name] = m
    return m

# Tyler woodland materials (re-created from his extracted textures; his file is never touched)
def ty_bark():   return mat("M_TyBark", "T_Bark_Color", (0.55, 0.5, 0.48), 0.92)
def ty_fiber():  return mat("M_TyFiber", "T_Fiber_Color", (1, 1, 1), 0.9, normal="T_Fiber_Normal", nstrength=0.8)
def ty_leaf():   return mat("M_TyLeaf", "T_Leaf2_Color", (1, 1, 1), 0.55, double=True)
def ty_vine():   return mat("M_TyVine", "T_Vine2_Color", (1, 1, 1), 0.6)
def ty_moss():   return mat("M_TyMoss", "T_Moss2_Color", (1, 1, 1), 0.95, normal="T_Moss2_Normal")
def ty_heart():  return mat("M_TyHeartwood", "T_Heartwood_Color", (1, 1, 1), 0.6)
def ty_bead():   return mat("M_TyBead", None, (0.1, 0.055, 0.03), 0.45)
def ty_bone():   return mat("M_TyBoneBead", None, (0.78, 0.72, 0.56), 0.5)
def ty_glow():   return mat("M_TyGlowTeal", None, (0.05, 0.5, 0.45), 0.4, emit=(0.05, 0.9, 0.8), emit_strength=2.0)

# ----------------------------------------------------------------------------- mesh building
class Part:
    """Accumulates geometry into one bmesh with per-face material slots."""
    def __init__(self, name):
        self.name = name; self.bm = bmesh.new(); self.mats = []
        self.uv = self.bm.loops.layers.uv.new("UVMap")
    def mi(self, m):
        if m not in self.mats: self.mats.append(m)
        return self.mats.index(m)
    def face(self, verts, uvs, m, smooth=True):
        try:
            f = self.bm.faces.new(verts)
        except ValueError:
            return None
        f.material_index = self.mi(m); f.smooth = smooth
        for l, uv in zip(f.loops, uvs): l[self.uv].uv = uv
        return f
    def to_object(self, coll=None):
        me = bpy.data.meshes.new(self.name)
        bmesh.ops.remove_doubles(self.bm, verts=self.bm.verts, dist=1e-6)
        self.bm.normal_update()
        self.bm.to_mesh(me); self.bm.free()
        for m in self.mats: me.materials.append(m)
        ob = bpy.data.objects.new(self.name, me)
        (coll or bpy.context.scene.collection).objects.link(ob)
        return ob

def _xf(p, M):
    return M @ Vector(p) if M is not None else Vector(p)

def lathe(P, profile, m, seg=12, M=None, smooth=True, cap_bottom=True, cap_top=True, scale_xy=(1, 1),
          phase=0.0, jitter=0.0, seed=0, vscale=1.0):
    """profile: list of (radius, z) bottom->top. Revolves around Z."""
    rnd = random.Random(seed)
    rings = []
    total = sum((Vector((profile[i + 1][0] - profile[i][0], profile[i + 1][1] - profile[i][1])).length for i in range(len(profile) - 1))) or 1
    acc = [0.0]
    for i in range(len(profile) - 1):
        acc.append(acc[-1] + Vector((profile[i + 1][0] - profile[i][0], profile[i + 1][1] - profile[i][1])).length)
    for (r, z) in profile:
        ring = []
        for s in range(seg):
            a = phase + 2 * math.pi * s / seg
            rr = r * (1 + (rnd.uniform(-jitter, jitter) if jitter else 0))
            ring.append(P.bm.verts.new(_xf((math.cos(a) * rr * scale_xy[0], math.sin(a) * rr * scale_xy[1], z), M)))
        rings.append(ring)
    for i in range(len(rings) - 1):
        for s in range(seg):
            s2 = (s + 1) % seg
            u0 = s / seg; u1 = (s + 1) / seg
            v0 = acc[i] / total * vscale; v1 = acc[i + 1] / total * vscale
            P.face([rings[i][s], rings[i][s2], rings[i + 1][s2], rings[i + 1][s]], [(u0, v0), (u1, v0), (u1, v1), (u0, v1)], m, smooth)
    def cap(ring, top, z):
        if ring[0].co == ring[1].co: return
        uvs = [(0.5 + 0.5 * math.cos(phase + 2 * math.pi * s / seg), 0.5 + 0.5 * math.sin(phase + 2 * math.pi * s / seg)) for s in range(seg)]
        vs = ring if top else list(reversed(ring)); us = uvs if top else list(reversed(uvs))
        P.face(vs, us, m if not isinstance(cap_top, bpy.types.Material) else m, smooth=False)
    if cap_bottom and profile[0][0] > 1e-5:
        cm = cap_bottom if isinstance(cap_bottom, bpy.types.Material) else m
        uvs = [(0.5 + 0.48 * math.cos(phase + 2 * math.pi * s / seg), 0.5 + 0.48 * math.sin(phase + 2 * math.pi * s / seg)) for s in range(seg)]
        P.face(list(reversed(rings[0])), list(reversed(uvs)), cm, smooth=False)
    if cap_top and profile[-1][0] > 1e-5:
        cm = cap_top if isinstance(cap_top, bpy.types.Material) else m
        uvs = [(0.5 + 0.48 * math.cos(phase + 2 * math.pi * s / seg), 0.5 + 0.48 * math.sin(phase + 2 * math.pi * s / seg)) for s in range(seg)]
        P.face(rings[-1], uvs, cm, smooth=False)
    return rings

def tube(P, pts, radii, m, seg=8, closed_ends=True, uv_len=1.0, smooth=True, twist=0.0):
    """Tube along polyline pts with per-point radius."""
    pts = [Vector(p) for p in pts]
    n = len(pts)
    if not isinstance(radii, (list, tuple)): radii = [radii] * n
    rings = []
    prev_nrm = None
    acc = 0.0; accs = [0.0]
    for i in range(1, n): acc += (pts[i] - pts[i - 1]).length; accs.append(acc)
    for i, p in enumerate(pts):
        if i == 0: t = pts[1] - pts[0]
        elif i == n - 1: t = pts[-1] - pts[-2]
        else: t = pts[i + 1] - pts[i - 1]
        t.normalize()
        if prev_nrm is None:
            up = Vector((0, 0, 1)) if abs(t.z) < 0.9 else Vector((1, 0, 0))
            nrm = t.cross(up).normalized()
        else:
            nrm = (prev_nrm - t * prev_nrm.dot(t)).normalized()
        prev_nrm = nrm
        bin_ = t.cross(nrm)
        ring = []
        for s in range(seg):
            a = 2 * math.pi * s / seg + twist * accs[i]
            ring.append(P.bm.verts.new(p + (nrm * math.cos(a) + bin_ * math.sin(a)) * radii[i]))
        rings.append(ring)
    for i in range(n - 1):
        for s in range(seg):
            s2 = (s + 1) % seg
            v0 = accs[i] * uv_len; v1 = accs[i + 1] * uv_len
            P.face([rings[i][s], rings[i][s2], rings[i + 1][s2], rings[i + 1][s]], [(s / seg, v0), ((s + 1) / seg, v0), ((s + 1) / seg, v1), (s / seg, v1)], m, smooth)
    if closed_ends:
        for ring, rev in ((rings[0], True), (rings[-1], False)):
            uvs = [(0.5 + 0.4 * math.cos(2 * math.pi * s / seg), 0.5 + 0.4 * math.sin(2 * math.pi * s / seg)) for s in range(seg)]
            P.face(list(reversed(ring)) if rev else ring, list(reversed(uvs)) if rev else uvs, m, False)
    return rings

def helix_wrap(P, z0, z1, R, turns, r, m, seg=6, center=(0, 0), steps_per_turn=14, M=None):
    """Tyler-style twisted fibre lashing: a helix rope around a shaft of radius R (along Z)."""
    pts = []
    N = max(4, int(turns * steps_per_turn))
    for i in range(N + 1):
        t = i / N
        a = 2 * math.pi * turns * t
        p = Vector((center[0] + math.cos(a) * (R + r * 0.7), center[1] + math.sin(a) * (R + r * 0.7), z0 + (z1 - z0) * t))
        pts.append(_xf(p, M))
    return tube(P, pts, r, m, seg=seg, uv_len=6.0)

def box(P, size, m, center=(0, 0, 0), M=None, bevel=0.0, smooth=False, uvscale=1.0):
    """Axis box; optional chamfer by insetting top/bottom rings (cheap bevel look)."""
    sx, sy, sz = [s / 2 for s in size]
    cx, cy, cz = center
    b = min(bevel, sx * 0.9, sy * 0.9, sz * 0.9)
    if b <= 0:
        layers = [(-sz, sx, sy), (sz, sx, sy)]
    else:
        layers = [(-sz, sx - b, sy - b), (-sz + b, sx, sy), (sz - b, sx, sy), (sz, sx - b, sy - b)]
    rings = []
    for z, hx, hy in layers:
        ring = [P.bm.verts.new(_xf((cx + x, cy + y, cz + z), M)) for x, y in ((-hx, -hy), (hx, -hy), (hx, hy), (-hx, hy))]
        rings.append(ring)
    per = 2 * (size[0] + size[1])
    for i in range(len(rings) - 1):
        z0 = layers[i][0]; z1 = layers[i + 1][0]
        u = 0
        for s in range(4):
            s2 = (s + 1) % 4
            w = size[0] if s % 2 == 0 else size[1]
            P.face([rings[i][s], rings[i][s2], rings[i + 1][s2], rings[i + 1][s]],
                   [(u * uvscale, (z0 + sz) * uvscale), ((u + w) * uvscale, (z0 + sz) * uvscale), ((u + w) * uvscale, (z1 + sz) * uvscale), (u * uvscale, (z1 + sz) * uvscale)], m, smooth)
            u += w
    top = rings[-1]; bot = rings[0]
    tuv = [((v.co.x - cx + sx) * uvscale, (v.co.y - cy + sy) * uvscale) for v in top]
    P.face(top, tuv, m, smooth)
    P.face(list(reversed(bot)), list(reversed([((v.co.x - cx + sx) * uvscale, (v.co.y - cy + sy) * uvscale) for v in bot])), m, smooth)

def boxproj_uv(P, faces=None, scale=1.0):
    faces = faces or P.bm.faces
    for f in faces:
        n = f.normal
        ax = max(range(3), key=lambda i: abs(n[i]))
        for l in f.loops:
            c = l.vert.co
            if ax == 0: uv = (c.y, c.z)
            elif ax == 1: uv = (c.x, c.z)
            else: uv = (c.x, c.y)
            l[P.uv].uv = (uv[0] * scale, uv[1] * scale)

def rock(P, radius, m, center=(0, 0, 0), stretch=(1, 1, 0.75), subdiv=2, rough=0.35, seed=1, flat_bottom=True, facet=True, uvscale=2.0, sharp_plane=0.0):
    """Painterly chunk: icosphere, large-scale noise displacement, optional flattened facets."""
    bm2 = bmesh.new()
    bmesh.ops.create_icosphere(bm2, subdivisions=subdiv, radius=radius)
    off = Vector((seed * 7.31, seed * 3.17, seed * 1.93))
    for v in bm2.verts:
        d = v.co.normalized()
        n1 = noise.noise(d * 1.4 + off); n2 = noise.noise(d * 3.5 + off * 2)
        k = 1 + n1 * rough + n2 * rough * 0.35
        v.co = Vector((v.co.x * stretch[0], v.co.y * stretch[1], v.co.z * stretch[2])) * k
        if sharp_plane > 0:  # quantise toward a few planes for a cut/fractured read
            pass
        if flat_bottom and v.co.z < -radius * stretch[2] * 0.45:
            v.co.z = -radius * stretch[2] * 0.45 + (v.co.z + radius * stretch[2] * 0.45) * 0.15
        v.co += Vector(center)
    vm = {}
    for v in bm2.verts: vm[v] = P.bm.verts.new(v.co)
    newfaces = []
    for f in bm2.faces:
        nf = P.face([vm[v] for v in f.verts], [(0, 0)] * len(f.verts), m, smooth=not facet)
        if nf: newfaces.append(nf)
    bm2.free()
    P.bm.normal_update()
    boxproj_uv(P, newfaces, uvscale)
    return newfaces

def lens_shape(P, outline, thick_edge, thick_mid, m, M=None, inner=0.55, uvscale=None, smooth=False, side_m=None):
    """Extrude a 2D outline (x, z in the XZ plane, y = thickness) with a thin edge and a thick middle:
    blades, plates, tokens, leaves. Outline must be star-shaped around its centroid."""
    n = len(outline)
    cx = sum(p[0] for p in outline) / n; cz = sum(p[1] for p in outline) / n
    minx = min(p[0] for p in outline); maxx = max(p[0] for p in outline)
    minz = min(p[1] for p in outline); maxz = max(p[1] for p in outline)
    span = max(maxx - minx, maxz - minz) or 1
    def uvp(x, z): return ((x - minx) / span, (z - minz) / span) if uvscale is None else ((x - minx) * uvscale, (z - minz) * uvscale)
    rings = {}
    for side in (1, -1):
        o = [P.bm.verts.new(_xf((x, side * thick_edge / 2, z), M)) for x, z in outline]
        ii = [(cx + (x - cx) * inner, cz + (z - cz) * inner) for x, z in outline]
        i = [P.bm.verts.new(_xf((x, side * thick_mid / 2, z), M)) for x, z in ii]
        c = P.bm.verts.new(_xf((cx, side * thick_mid / 2, cz), M))
        rings[side] = (o, i, c, ii)
    for side in (1, -1):
        o, i, c, ii = rings[side]
        for k in range(n):
            k2 = (k + 1) % n
            q = [o[k], o[k2], i[k2], i[k]]
            uq = [uvp(*outline[k]), uvp(*outline[k2]), uvp(*ii[k2]), uvp(*ii[k])]
            t = [i[k], i[k2], c]; ut = [uvp(*ii[k]), uvp(*ii[k2]), uvp(cx, cz)]
            if side == 1: q = q[::-1]; uq = uq[::-1]; t = t[::-1]; ut = ut[::-1]
            P.face(q, uq, m, smooth); P.face(t, ut, m, smooth)
    if thick_edge > 1e-5:
        o1 = rings[1][0]; o2 = rings[-1][0]
        for k in range(n):
            k2 = (k + 1) % n
            P.face([o1[k], o1[k2], o2[k2], o2[k]], [(k / n, 0), ((k + 1) / n, 0), ((k + 1) / n, 0.05), (k / n, 0.05)], side_m or m, smooth)

def leaf(P, length, width, m, M=None, fold=0.25, seg=6, tip_curl=0.15):
    """Tyler-style mesh leaf: pointed oval with midrib fold and curl, double-sided material."""
    pts_l = []; pts_r = []
    vs = []
    for i in range(seg + 1):
        t = i / seg
        w = math.sin(math.pi * min(1, t * 1.05)) * width / 2 * (1 - t * 0.25)
        z = t * length
        curl = (t ** 2) * tip_curl * length
        mid = P.bm.verts.new(_xf((0, -curl, z), M))
        if 0 < i < seg:
            l = P.bm.verts.new(_xf((-w, -curl + w * fold, z), M)); r = P.bm.verts.new(_xf((w, -curl + w * fold, z), M))
        else:
            l = r = mid
        vs.append((l, mid, r, t, w))
    for i in range(seg):
        l0, m0, r0, t0, w0 = vs[i]; l1, m1, r1, t1, w1 = vs[i + 1]
        def uv(side, t, w): return (0.5 + side * w / width, t)
        for a, b, c, d, sa, sb in ((l0, m0, m1, l1, -1, 0), (m0, r0, r1, m1, 0, 1)):
            quad = [a, b, c, d]
            uq = [uv(sa, t0, w0), uv(sb, t0, w0), uv(sb, t1, w1), uv(sa, t1, w1)]
            uniq = []; uu = []
            for v, u in zip(quad, uq):
                if v not in uniq: uniq.append(v); uu.append(u)
            if len(uniq) >= 3: P.face(uniq, uu, m, True)

ATLAS_CELLS = {0: (0.0, 0.5), 1: (0.5, 0.5), 2: (0.0, 0.0), 3: (0.5, 0.0)}  # u0, v0 of each 0.5 cell (TL, TR, BL, BR)
def card(P, w, h, m, cell, M=None, bend=0.0, segs=2, anchor="bottom"):
    """Alpha-cut foliage card (local plane XZ, grows +Z), UVs into one atlas cell, optional bend toward -Y."""
    u0, v0 = ATLAS_CELLS[cell]
    rows = []
    for i in range(segs + 1):
        t = i / segs
        z = t * h if anchor == "bottom" else -t * h
        y = -bend * h * t * t
        rows.append([P.bm.verts.new(_xf((x, y, z), M)) for x in (-w / 2, w / 2)])
    for i in range(segs):
        t0 = i / segs; t1 = (i + 1) / segs
        if anchor == "bottom":
            uvs = [(u0, v0 + 0.5 * t0), (u0 + 0.5, v0 + 0.5 * t0), (u0 + 0.5, v0 + 0.5 * t1), (u0, v0 + 0.5 * t1)]
        else:
            uvs = [(u0, v0 + 0.5 * (1 - t0)), (u0 + 0.5, v0 + 0.5 * (1 - t0)), (u0 + 0.5, v0 + 0.5 * (1 - t1)), (u0, v0 + 0.5 * (1 - t1))]
        P.face([rows[i][0], rows[i][1], rows[i + 1][1], rows[i + 1][0]], uvs, m, True)

def bead(P, center, r, m, seg=8, M=None):
    c = Vector(center)
    prof = [(r * math.sin(math.pi * i / 6) + 1e-4 * (i in (0, 6)), c.z - r * math.cos(math.pi * i / 6)) for i in range(7)]
    prof[0] = (0.0, prof[0][1]); prof[-1] = (0.0, prof[-1][1])
    MM = (M or Matrix()) @ Matrix.Translation((c.x, c.y, 0))
    lathe(P, prof, m, seg=seg, M=MM, cap_bottom=False, cap_top=False)

def dangle(P, top, length, mats, M=None):
    """Tyler's bead dangle: fibre cord with wood/bone beads and one teal glow bead, ending in a tassel."""
    t = Vector(top)
    tube(P, [_xf(t, M), _xf(t - Vector((0, 0, length)), M)], 0.0025, ty_fiber(), seg=4)
    seq = mats or [ty_bead(), ty_bone(), ty_bead(), ty_glow()]
    for k, bm_ in enumerate(seq):
        z = t.z - length * (0.25 + 0.6 * k / max(1, len(seq) - 1))
        bead(P, (t.x, t.y, z), 0.008 if bm_ is not ty_glow() else 0.011, bm_, seg=6, M=M)
    for k in range(4):
        a = k * math.pi / 2
        tube(P, [_xf(t - Vector((0, 0, length)), M), _xf(t - Vector((-math.cos(a) * 0.006, -math.sin(a) * 0.006, length + 0.04)), M)], 0.0012, ty_fiber(), seg=3, closed_ends=False)

def surface_vein(P, start, direction, length, width, m, steps=10, seed=0, branch=1, out=0.003):
    """Branching vein that hugs the current P surface (BVH raycast toward the item centre)."""
    from mathutils.bvhtree import BVHTree
    P.bm.normal_update()
    tree = BVHTree.FromBMesh(P.bm)
    rnd = random.Random(seed)
    def walk(p, d, L, w, depth):
        pts = []; rad = []
        for i in range(steps + 1):
            hit = tree.find_nearest(p)
            if hit[0] is None: break
            loc, nrm = hit[0], hit[1]
            pts.append(loc + nrm * out); rad.append(max(0.0015, w * (1 - i / (steps + 1))))
            d = (d - nrm * d.dot(nrm)).normalized()
            d = (d + Vector((rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4), rnd.uniform(-0.4, 0.4)))).normalized()
            p = loc + d * (L / steps)
            if depth > 0 and i == steps // 2 and rnd.random() < 0.9:
                walk(loc, (d + nrm.cross(d) * rnd.choice([-1, 1])).normalized(), L * 0.5, w * 0.7, depth - 1)
        if len(pts) > 2:
            tube(P, pts, rad, m, seg=4, smooth=True)
    walk(Vector(start), Vector(direction).normalized(), length, width, branch)

# ----------------------------------------------------------------------------- items
def finish(objs, name, coll, origin="feet", markers=None, merge=True):
    """Join parts, put origin at feet (props) or keep (held items: Grip_Main at 0), add marker empties.
    Returns the root object (mesh) with markers parented."""
    if merge and len(objs) > 1:
        ctx = {"active_object": objs[0], "selected_editable_objects": objs, "selected_objects": objs}
        with bpy.context.temp_override(**ctx):
            bpy.ops.object.join()
    ob = objs[0]; ob.name = name; ob.data.name = name
    if origin == "feet":
        mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
        for v in ob.data.vertices:
            mn = Vector(map(min, mn, v.co)); mx = Vector(map(max, mx, v.co))
        off = Vector(((mn.x + mx.x) / 2, (mn.y + mx.y) / 2, mn.z))
        ob.data.transform(Matrix.Translation(-off))
    for c in list(ob.users_collection): c.objects.unlink(ob)
    coll.objects.link(ob)
    for mk, pos in (markers or {}).items():
        e = bpy.data.objects.new(mk, None); e.empty_display_type = "PLAIN_AXES"; e.empty_display_size = 0.03
        e.location = pos; e.parent = ob; coll.objects.link(e)
    return ob

def tri_count(ob):
    me = ob.data; me.calc_loop_triangles(); return len(me.loop_triangles)

def export_gltf(ob, path, tex_dir_rel):
    os.makedirs(os.path.dirname(path), exist_ok=True)
    bpy.ops.object.select_all(action="DESELECT")
    ob.select_set(True)
    for c in ob.children: c.select_set(True)
    bpy.context.view_layer.objects.active = ob
    bpy.ops.export_scene.gltf(filepath=path, export_format="GLTF_SEPARATE", export_texture_dir=tex_dir_rel,
                              use_selection=True, export_apply=True, export_yup=True, export_cameras=False,
                              export_lights=False, export_extras=False, export_animations=False)

# ----------------------------------------------------------------------------- icon render
def icon_setup(res=512):
    sc = bpy.context.scene
    try: sc.render.engine = "BLENDER_EEVEE"
    except TypeError: sc.render.engine = "BLENDER_EEVEE_NEXT"
    sc.render.resolution_x = res; sc.render.resolution_y = res
    sc.render.film_transparent = True
    sc.render.image_settings.file_format = "PNG"; sc.render.image_settings.color_mode = "RGBA"
    try: sc.view_settings.view_transform = "Standard"
    except Exception: pass
    sc.view_settings.look = "None"
    w = bpy.data.worlds.new("IconWorld"); sc.world = w; w.use_nodes = True
    bg = next(n for n in w.node_tree.nodes if n.type == "BACKGROUND")
    bg.inputs[0].default_value = (0.42, 0.45, 0.5, 1); bg.inputs[1].default_value = 0.7
    cam_d = bpy.data.cameras.new("IconCam"); cam_d.type = "ORTHO"
    cam = bpy.data.objects.new("IconCam", cam_d); sc.collection.objects.link(cam); sc.camera = cam
    def light(name, kind, energy, rot, color):
        ld = bpy.data.lights.new(name, kind); ld.energy = energy; ld.color = color
        if kind == "SUN": ld.angle = math.radians(8)
        lo = bpy.data.objects.new(name, ld); lo.rotation_euler = [math.radians(a) for a in rot]
        sc.collection.objects.link(lo); return lo
    light("Key", "SUN", 3.2, (50, 0, -35), (1.0, 0.95, 0.86))
    light("Rim", "SUN", 3.0, (-60, 0, 160), (0.6, 0.85, 1.0))
    light("Fill", "SUN", 1.0, (70, 0, 80), (0.85, 0.9, 1.0))
    return cam

def icon_render(ob, cam, path, az=-35, el=28, margin=1.24, obs=None):
    sc = bpy.context.scene
    bpy.context.view_layer.update()  # matrix_world must reflect any rotation set just before the render
    obs = obs or ([ob] + [c for c in ob.children if c.type == "MESH"])
    for o in sc.objects:
        if o.type == "MESH": o.hide_render = o not in obs
    a = math.radians(az); e = math.radians(el)
    d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
    rot = (-d).to_track_quat("-Z", "Y")
    cam.rotation_euler = rot.to_euler()
    R = rot.to_matrix()
    right = R @ Vector((1, 0, 0)); up = R @ Vector((0, 1, 0))
    pts = [o.matrix_world @ Vector(c) for o in obs for c in o.bound_box]
    xs = [p.dot(right) for p in pts]; ys = [p.dot(up) for p in pts]; zs = [p.dot(d) for p in pts]
    cx = (max(xs) + min(xs)) / 2; cy = (max(ys) + min(ys)) / 2
    ext = max(max(xs) - min(xs), max(ys) - min(ys))
    cam.data.ortho_scale = ext * margin
    cam.location = right * cx + up * cy + d * (max(zs) + 5)
    cam.data.clip_end = 100
    sc.render.filepath = path
    bpy.ops.render.render(write_still=True)
