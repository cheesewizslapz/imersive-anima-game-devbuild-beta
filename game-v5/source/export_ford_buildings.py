"""Run with Blender -b buildings_1-40.blend --python this script; never saves source."""
import bpy
import bmesh
import sys
from pathlib import Path
from mathutils import Matrix
OUT = Path(__file__).resolve().parents[1] / 'assets' / 'adapted' / 'ford'
NAMES = ['BLD_OCF_INN_DENA','BLD_OCF_HOME_A','BLD_OCF_HOME_B','BLD_OCF_RIVER_STORE','BLD_OCF_WORKSHOP','PRP_MARKET_STALL_OCHRE','PRP_MARKET_STALL_RUST','PRP_MARKET_STALL_TEAL','PRP_WAGON_BARTLE','BUILD_01_BED','BUILD_01_TABLE','BUILD_01_CHAIR','BUILD_01_HEARTH','BUILD_01_LAMP','BUILD_01_STORAGE_CHEST','BUILD_01_WORKBENCH']
OUT.mkdir(parents=True, exist_ok=True)

def cut_inn_stairwell(obj):
    """Cut upper floor boards in root coordinates; keep the source blend untouched.

    Stair treads occupy x 4.54..5.64, y -2.74..0.47 in the source.
    Extend the opening to the landing and leave clearance at each side.
    Only connected upper-floor boards and joists in the floor layer are cut.
    """
    bm = bmesh.new()
    bm.from_mesh(obj.data)
    transform = obj.matrix_world.copy()
    inv = transform.inverted()
    for v in bm.verts:
        v.co = transform @ v.co
    remaining = set(bm.faces)
    boards = []
    while remaining:
        seed = remaining.pop()
        stack, component = [seed], [seed]
        while stack:
            for edge in stack.pop().edges:
                for face in edge.link_faces:
                    if face in remaining:
                        remaining.remove(face); stack.append(face); component.append(face)
        verts = {v for face in component for v in face.verts}
        lo = [min(v.co[i] for v in verts) for i in range(3)]
        hi = [max(v.co[i] for v in verts) for i in range(3)]
        if (lo[2] >= 3.40 and hi[2] <= 3.73 and hi[0] > 4.40 and lo[0] < 5.80
                and hi[1] > -2.90 and lo[1] < 1.20):
            boards.extend(component)
    if not boards:
        bm.free()
        return 0
    geom = set(boards)
    geom.update(e for f in boards for e in f.edges)
    geom.update(v for f in boards for v in f.verts)
    for axis, coordinate in ((0, 4.40), (0, 5.80), (1, -2.90), (1, 1.20)):
        normal = [0.0, 0.0, 0.0]; normal[axis] = 1.0
        point = [0.0, 0.0, 0.0]; point[axis] = coordinate
        result = bmesh.ops.bisect_plane(bm, geom=list(geom), dist=0.00001,
                                         plane_co=point, plane_no=normal)
        geom.update(result['geom_cut'])
        # Include newly split faces for subsequent cuts.
        geom.update(f for e in list(geom) if isinstance(e, bmesh.types.BMEdge) and e.is_valid for f in e.link_faces)
        geom.update(e for f in list(geom) if isinstance(f, bmesh.types.BMFace) and f.is_valid for e in f.edges)
        geom.update(v for e in list(geom) if isinstance(e, bmesh.types.BMEdge) and e.is_valid for v in e.verts)
    remove = [f for f in geom if isinstance(f, bmesh.types.BMFace) and f.is_valid
              and 4.40 < f.calc_center_median().x < 5.80
              and -2.90 < f.calc_center_median().y < 1.20]
    bmesh.ops.delete(bm, geom=remove, context='FACES')
    for v in bm.verts:
        v.co = inv @ v.co
    bm.to_mesh(obj.data); bm.free()
    return len(remove)

def remove_inn_bed(obj):
    """Remove the source bed components so a bed can be placed at the canon marker."""
    bm = bmesh.new(); bm.from_mesh(obj.data)
    transform = obj.matrix_world
    remaining = set(bm.faces); remove = []
    while remaining:
        seed = remaining.pop(); stack = [seed]; component = [seed]
        while stack:
            for edge in stack.pop().edges:
                for face in edge.link_faces:
                    if face in remaining:
                        remaining.remove(face); stack.append(face); component.append(face)
        verts = {v for f in component for v in f.verts}
        coords = [transform @ v.co for v in verts]
        lo = [min(v[i] for v in coords) for i in range(3)]
        hi = [max(v[i] for v in coords) for i in range(3)]
        if lo[0] > -5.8 and hi[0] < -3.3 and lo[1] > 2.2 and hi[1] < 3.6 and lo[2] >= 3.65 and hi[2] < 5.0:
            remove.extend(component)
    bmesh.ops.delete(bm, geom=remove, context='FACES')
    bm.to_mesh(obj.data); bm.free()
    return len(remove)

def clear_inn_entrance(obj):
    """Move the central porch post and its rings aside from the door approach."""
    bm = bmesh.new(); bm.from_mesh(obj.data)
    transform = obj.matrix_world.copy(); inv = transform.inverted()
    remaining = set(bm.faces); moved = 0
    while remaining:
        seed = remaining.pop(); stack = [seed]; component = [seed]
        while stack:
            for edge in stack.pop().edges:
                for face in edge.link_faces:
                    if face in remaining:
                        remaining.remove(face); stack.append(face); component.append(face)
        verts = {v for f in component for v in f.verts}
        coords = [transform @ v.co for v in verts]
        lo = [min(v[i] for v in coords) for i in range(3)]
        hi = [max(v[i] for v in coords) for i in range(3)]
        post = lo[0] >= -0.30 and hi[0] <= -0.01 and lo[1] >= -4.55 and hi[1] <= -4.20 and lo[2] >= 0.55 and hi[2] <= 3.70
        sign = lo[0] >= -0.30 and hi[0] <= 0.01 and lo[1] >= -5.50 and hi[1] <= -4.40 and lo[2] >= 2.40 and hi[2] <= 3.30
        lamp = lo[0] >= -0.30 and hi[0] <= -0.01 and lo[1] >= -4.35 and hi[1] <= -4.10 and lo[2] >= 3.20 and hi[2] <= 3.50
        if post or sign or lamp:
            for vert in verts:
                p = transform @ vert.co
                p.x -= 1.0
                vert.co = inv @ p
            moved += len(component)
    bm.to_mesh(obj.data); bm.free()
    return moved

requested = sys.argv[sys.argv.index('--') + 1:] if '--' in sys.argv else NAMES
for name in requested:
    if name not in NAMES:
        raise ValueError('Unknown export: ' + name)
    root = bpy.data.objects[name]
    bpy.ops.object.select_all(action='DESELECT')
    copies = []
    for obj in [root] + list(root.children_recursive):
        if obj.type != 'MESH' or '-colonly' in obj.name.lower():
            continue
        copy = obj.copy(); copy.data = obj.data.copy()
        bpy.context.scene.collection.objects.link(copy)
        copy.parent = None
        copy.matrix_world = root.matrix_world.inverted() @ obj.matrix_world
        copy.hide_render = False; copy.hide_viewport = False; copy.hide_set(False)
        copy.select_set(True); copies.append(copy)
    bpy.context.view_layer.objects.active = copies[0]
    if name == 'BLD_OCF_INN_DENA':
        cut_count = sum(cut_inn_stairwell(copy) for copy in copies)
        if not cut_count:
            raise RuntimeError('Inn stairwell cut did not remove any floor faces')
        print('INN_STAIRWELL removed faces:', cut_count)
        bed_count = sum(remove_inn_bed(copy) for copy in copies)
        if not bed_count:
            raise RuntimeError('Inn source bed was not found')
        print('INN_BED removed faces:', bed_count)
        post_count = sum(clear_inn_entrance(copy) for copy in copies)
        if not post_count:
            raise RuntimeError('Inn central porch post was not found')
        print('INN_PORCH post faces moved:', post_count)
    bpy.ops.object.transform_apply(location=False, rotation=True, scale=True)
    bpy.ops.export_scene.gltf(filepath=str(OUT / (name.lower()+'.glb')), export_format='GLB', use_selection=True, export_apply=True)
    for obj in copies: bpy.data.objects.remove(obj, do_unlink=True)
