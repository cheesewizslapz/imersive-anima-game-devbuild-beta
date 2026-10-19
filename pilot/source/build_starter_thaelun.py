"""Original young Thaelun growth forms; reuses our native specimen geometry helpers."""
from pathlib import Path
import bpy, ast, math, random, json
from mathutils import Vector, noise
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
tree=ast.parse((root/'source/build_native_thaelun.py').read_text())
helpers=ast.Module(body=[n for n in tree.body if isinstance(n,ast.FunctionDef)],type_ignores=[])
exec(compile(helpers,'native_geometry_helpers','exec'))
bark=material('Young Thaelun pale fibrous bark',(.43,.49,.35),.83)
leafmat=material('Young Thaelun layered fans',(.055,.21,.15),.62)
records=[]
for variant in range(1,4):
    bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)
    random.seed(4481+variant);woodparts=[];leafparts=[]
    height=[4.2,5.5,6.7][variant-1]
    lean=[.25,-.5,.32][variant-1]
    tube('Young permitted trunk',[(0,0,-.08),(.12,.06,height*.3),(lean,.12,height*.68),(lean*.8,.18,height)],[.21,.17,.105,.025],16,True)
    for j in range(5):
        a=j*2.399+variant;reach=random.uniform(.45,.85)
        tube('Young rooted base',[(0,0,.5),(math.cos(a)*.28,math.sin(a)*.28,.12),(math.cos(a)*reach,math.sin(a)*reach,-.06)],[.10,.08,.01],8)
    count=[7,10,12][variant-1]
    for j in range(count):
        a=j*2.399+random.uniform(-.32,.32);z=height*(.43+.49*j/(count-1))
        start=Vector((lean*z/height,.12,z))
        reach=random.uniform(.55,1.15)*(1.25 if variant==3 else 1)
        end=start+Vector((math.cos(a)*reach,math.sin(a)*reach,random.uniform(.12,.4)))
        tube('Attached young branch',[start,start.lerp(end,.5)+Vector((0,0,.12)),end],[.065,.042,.012],8)
        fan(end,a-math.pi/2,random.uniform(1.4,2.1),random.uniform(.46,.79),random.uniform(-.25,.3),j+variant*91)
        if j%3==0:
            tip=start.lerp(end,.55)+Vector((math.cos(a+.9)*.4,math.sin(a+.9)*.4,.2))
            tube('Secondary petiole',[start.lerp(end,.55),tip],[.028,.009],6)
            fan(tip,a-.3,1.1,.43,.17,j+410)
    trunk=join(woodparts,'Thaelun_Bark_Young_%02d'%variant)
    leaves=join(leafparts,'Thaelun_Fans_Young_%02d'%variant)
    for obj in [trunk,leaves]:obj.data.validate();obj.data.update()
    blend=root/('source/thaelun_young_%02d.blend'%variant)
    glb=root/('assets/adapted/thaelun_young_%02d.glb'%variant)
    bpy.ops.wm.save_as_mainfile(filepath=str(blend))
    bpy.ops.export_scene.gltf(filepath=str(glb),export_format='GLB',export_yup=True,export_all_vertex_colors=True,export_vertex_color='ACTIVE')
    records.append({'variant':variant,'height_m':height,'fans':count+(count+2)//3,'triangles':sum(len(p.vertices)-2 for o in [trunk,leaves] for p in o.data.polygons),'source':str(blend),'export':str(glb)})
(root/'source/starter-tree-geometry.json').write_text(json.dumps({'authorship':'Original geometry. Uses our native-tree helpers, not scanned giants. Three distinct branch/crown layouts.', 'records':records},indent=2))
print(json.dumps(records))
