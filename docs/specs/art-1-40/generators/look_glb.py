"""Render read-only previews of existing GLBs (imports a copy into an empty scene; never saves).
blender -b --python look_glb.py -- <out_dir> <glb> [glb ...]"""
import bpy, sys, os, math
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
import art_lib as A
from mathutils import Vector
argv = sys.argv[sys.argv.index("--") + 1:]
out = argv[0]; files = argv[1:]
A.reset_scene()
cam = A.icon_setup(384)
bpy.context.scene.render.film_transparent = False
for f in files:
    before = set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=f)
    new = [o for o in bpy.data.objects if o not in before]
    meshes = [o for o in new if o.type == "MESH"]
    tris = 0
    for o in meshes:
        o.data.calc_loop_triangles(); tris += len(o.data.loop_triangles)
    root = bpy.data.objects.new("root_" + os.path.basename(f), None); bpy.context.scene.collection.objects.link(root)
    for o in new:
        if o.parent is None: o.parent = root
    if meshes:
        # icon_render frames ob + its mesh children; use the biggest mesh as anchor and treat all as children
        if True:
            sc = bpy.context.scene
            for o in sc.objects:
                if o.type == "MESH": o.hide_render = o not in meshes
            # temporary join-free framing: put a bbox empty
            mn = Vector((1e9,) * 3); mx = Vector((-1e9,) * 3)
            for o in meshes:
                for c in o.bound_box:
                    w = o.matrix_world @ Vector(c); mn = Vector(map(min, mn, w)); mx = Vector(map(max, mx, w))
            bpy.ops.mesh.primitive_cube_add(size=1, location=(mn + mx) / 2)
            box = bpy.context.active_object; box.scale = (mx - mn); bpy.context.view_layer.update()
            box.hide_render = True
            a = math.radians(-35); e = math.radians(12)
            d = Vector((math.sin(a) * math.cos(e), -math.cos(a) * math.cos(e), math.sin(e)))
            rot = (-d).to_track_quat("-Z", "Y"); cam.rotation_euler = rot.to_euler()
            ext = max(mx - mn); cam.data.ortho_scale = ext * 1.15
            cam.location = (mn + mx) / 2 + d * (ext * 3)
            cam.data.clip_end = ext * 10
            sc.render.filepath = os.path.join(out, os.path.basename(f) + ".png"); bpy.ops.render.render(write_still=True)
            box.hide_render = True
    print("LOOK", os.path.basename(f), "meshes", len(meshes), "tris", tris, "dims", [round(x, 2) for x in (mx - mn)])
    for o in new: o.hide_render = True
print("LOOK_DONE")
