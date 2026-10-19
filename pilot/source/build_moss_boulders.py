"""Separate existing CC0 rock set into reusable, base-centred unit-height assets."""
from pathlib import Path
import bpy,json
from mathutils import Vector
r=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
records=[]
for source in ['rock_moss_set_01','boulder_01']:
    before=set(bpy.data.objects)
    bpy.ops.import_scene.gltf(filepath=str(r/f'assets/catalogue/{source}/{source}_2k.gltf'))
    objects=sorted([o for o in bpy.data.objects if o not in before and o.type=='MESH'],key=lambda o:o.name)
    for obj in objects:
        matrix=obj.matrix_world.copy()
        positions=[matrix@v.co for v in obj.data.vertices]
        lo=Vector([min(v[i] for v in positions) for i in range(3)])
        hi=Vector([max(v[i] for v in positions) for i in range(3)])
        base=Vector(((lo.x+hi.x)*.5,(lo.y+hi.y)*.5,lo.z));height=hi.z-lo.z
        obj.parent=None;obj.matrix_world.identity()
        for v,point in zip(obj.data.vertices,positions):v.co=(point-base)/height
        obj.data.update();index=len(records)+1;obj.name=f'MossBoulder_{index:02d}'
        bpy.ops.object.select_all(action='DESELECT');obj.select_set(True);bpy.context.view_layer.objects.active=obj
        path=f'assets/adapted/moss_boulder_{index:02d}.glb'
        bpy.ops.export_scene.gltf(filepath=str(r/path),export_format='GLB',use_selection=True,export_yup=True)
        records.append(dict(path=path,source=source,source_height_m=height,unit_dimensions=[(hi[i]-lo[i])/height for i in range(3)],triangles=sum(len(p.vertices)-2 for p in obj.data.polygons),provenance='Adapted from existing Poly Haven CC0 source; UV/materials retained; no source files modified.'))
        obj.location.x=(index-1)*3.5
bpy.ops.wm.save_as_mainfile(filepath=str(r/'source/moss_boulders.blend'))
(r/'source/moss-boulder-intake.json').write_text(json.dumps({'assets':records,'acceptance':'Runtime study, not visual/collision acceptance'},indent=2))
print(json.dumps(records))
