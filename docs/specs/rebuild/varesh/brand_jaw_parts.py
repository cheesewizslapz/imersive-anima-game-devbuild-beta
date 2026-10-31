"""REJECTED grey assembly experiment. Not a production generator.

Run on face_restored.blend with -- OUTPUT_DIR. No source overwritten.
"""
import bpy
import bmesh
import json
import math
import sys
from pathlib import Path
from mathutils import Vector
from mathutils.bvhtree import BVHTree

if '--allow-rejected-experiment' not in sys.argv:
    raise RuntimeError('Route rejected by Tyler and council; archived for diagnosis only')

out = Path(sys.argv[sys.argv.index('--')+1])
if out.exists():
    raise RuntimeError('Output already exists')
out.mkdir(parents=True)
scene = bpy.context.scene
body = bpy.data.objects['SK_Varesh_ClosedBody']
source = bpy.data.objects['REF_FacialSurface']

def ss(v,a,b):
    t = max(0,min(1,(v-a)/(b-a)))
    return t*t*(3-2*t)

# Preserve the previous editable projection checkpoint; this new copy evaluates
# it once before adding an inspectable Lattice cage for the measured skull depth.
bpy.ops.object.select_all(action='DESELECT')
body.select_set(True); bpy.context.view_layer.objects.active=body
bpy.ops.object.modifier_apply(modifier='Restore_licensed_facial_anatomy')
ld = bpy.data.lattices.new('Head_depth_cage')
ld.points_u=3; ld.points_v=5; ld.points_w=4
ld.interpolation_type_u='KEY_BSPLINE'
ld.interpolation_type_v='KEY_CARDINAL'
ld.interpolation_type_w='KEY_BSPLINE'
lat=bpy.data.objects.new('Head_depth_cage',ld)
scene.collection.objects.link(lat)
# Newly resized lattice point coordinates span (count-1), not one unit.
lat.location=(0,.57,.44); lat.scale=(.24/(ld.points_u-1),.28/(ld.points_v-1),.32/(ld.points_w-1))
bpy.context.view_layer.update()
group=body.vertex_groups.new(name='Head_depth_preserve_body')
buckets={}
for v in body.data.vertices:
    w=ss(v.co.y,.43,.53)*ss(v.co.z,.27,.32)
    b=round(w*100)
    if b: buckets.setdefault(b,[]).append(v.index)
for b,inds in buckets.items(): group.add(inds,b/100,'REPLACE')
target_y=[.43,.47,.50,.58,.71]
for i,p in enumerate(ld.points):
    q=lat.matrix_world @ p.co_deform
    q.y=target_y[(i//ld.points_u)%ld.points_v]
    q.z=.47+(q.z-.45)*.65
    p.co_deform=lat.matrix_world.inverted() @ q
mod=body.modifiers.new('Head_depth_to_reference','LATTICE')
mod.object=lat; mod.vertex_group=group.name
lat.hide_render=True
bpy.context.view_layer.update()
deps=bpy.context.evaluated_depsgraph_get()
ev=body.evaluated_get(deps); em=ev.to_mesh()
bvh=BVHTree.FromPolygons([v.co for v in em.vertices],[list(p.vertices) for p in em.polygons])

def skin_top(x,y):
    loc,normal,index,d=bvh.ray_cast(Vector((x,y,1.3)),Vector((0,0,-1)),1.3)
    if loc is None: raise RuntimeError('No top surface at '+str((x,y)))
    return loc.z

def side_skin(sign,y,z):
    loc,normal,index,d=bvh.ray_cast(Vector((sign*.8,y,z)),Vector((-sign,0,0)),1.0)
    if loc is None: raise RuntimeError('No side surface at '+str((sign,y,z)))
    return loc.x

parts=[]
def mesh_object(name,verts,faces,bevel=0.002):
    me=bpy.data.meshes.new(name); me.from_pydata(verts,[],faces); me.update()
    bm=bmesh.new(); bm.from_mesh(me); bmesh.ops.recalc_face_normals(bm,faces=list(bm.faces)); bm.to_mesh(me); bm.free()
    ob=bpy.data.objects.new(name,me); scene.collection.objects.link(ob)
    if bevel:
        be=ob.modifiers.new('Organic_edge_softening','BEVEL'); be.width=bevel; be.segments=3
        be.affect='EDGES'
        norm=ob.modifiers.new('Weighted_planes','WEIGHTED_NORMAL'); norm.keep_sharp=True
    parts.append(ob)
    return ob

def closed_shell(name,bottom,top,bevel=.002):
    n=len(bottom)
    return mesh_object(name,bottom+top,[tuple(reversed(range(n))),tuple(range(n,2*n))]+[(i,(i+1)%n,(i+1)%n+n,i+n) for i in range(n)],bevel)

# One forward brow shield. V front edge and corners are purposeful planes.
outline=[(-.039,.505),(-.058,.535),(-.069,.593),(-.066,.621),(-.026,.632),(0,.625),(.026,.632),(.066,.621),(.069,.593),(.058,.535),(.039,.505)]
tops=[]; bottoms=[]
# Interior as well as boundary samples prevent the crown piercing a flat roof.
roof_samples=[skin_top(x,y)+math.tan(math.radians(10))*(y-.535)
              for y in [.515,.535,.555,.575,.595,.61]
              for x in [-.025,0,.025]]
rear_roof=max(roof_samples)+.025
for x,y in outline:
    z=rear_roof-math.tan(math.radians(10))*(y-.535)
    z-=.012*(1-min(1,abs(x)/.063))*ss(y,.60,.625)
    depth=.012+.013*ss(y,.54,.62)
    tops.append((x,y,z))
    bottoms.append((x,y,z-depth))
brow=closed_shell('PRP_Brow_BoneBark_Shield',bottoms,tops,.0035)

# Lens is buried under a closed matching lid at rest. No emissive material.
zc=rear_roof-math.tan(math.radians(10))*(.63-.535)-.018
for name,radius,y,z in [('PRP_Lens_Hidden',.0105,.631,zc),('PRP_Lens_Shutter',.0125,.635,zc)]:
    bpy.ops.mesh.primitive_cylinder_add(vertices=24,radius=radius,depth=.004,location=(0,y,z),rotation=(math.radians(70),0,0))
    ob=bpy.context.object; ob.name=name; parts.append(ob)
    be=ob.modifiers.new('Soft_lid_edge','BEVEL'); be.width=.001; be.segments=2

# Radially sampled curved scutes: all surface points seat against the actual
# skin. A corner-only n-gon in pass 1 cut through the cheek's convex middle.
def scute(name,outline,project,depth):
    center=Vector((sum(p[0] for p in outline)/len(outline),sum(p[1] for p in outline)/len(outline)))
    n=len(outline); verts=[]
    for r in [1,.72,.35]:
        for uv in outline:
            p=center+(Vector(uv)-center)*r
            base,normal=project(p)
            h=-.001+depth*(1-r*r)
            verts.append(tuple(base+normal*h))
    base,normal=project(center); verts.append(tuple(base+normal*depth))
    faces=[]
    for ring in range(2):
        for j in range(n): faces.append((ring*n+j,ring*n+(j+1)%n,(ring+1)*n+(j+1)%n,(ring+1)*n+j))
    for j in range(n):faces.append((2*n+j,2*n+(j+1)%n,3*n))
    faces.append(tuple(reversed(range(n))))
    ob=mesh_object(name,verts,faces,0)
    for p in ob.data.polygons:p.use_smooth=True
    sub=ob.modifiers.new('Smooth_scute_ridges','SUBSURF');sub.levels=2
    return ob

for sign in [-1,1]:
    yz=[(.52,.45),(.546,.473),(.586,.46),(.62,.428),(.598,.409),(.545,.407),(.514,.425)]
    def project_side(uv,s=sign):
        y,z=uv;return Vector((side_skin(s,y,z),y,z)),Vector((s,0,0))
    scute('PRP_Cheek_BoneBark_'+str(sign),yz,project_side,.014)

# Short swept-back ears: thin leaves seated into the skull. Smooth ridge and
# narrow top-plane silhouette, not pointed upright dog ears.
for sign in [-1,1]:
    root=Vector((sign*.058,.535,skin_top(sign*.058,.535)-.001))
    pts=[root+Vector((sign*x,y,z)) for x,y,z in [(-.006,.008,0),(.009,.006,0),(.016,-.033,.018),(.012,-.07,.028),(.001,-.057,.032),(-.008,-.02,.019)]]
    bottom=[tuple(p-Vector((0,0,.002))) for p in pts]
    top=[tuple(p+Vector((0,0,.002))) for p in pts]
    closed_shell('PRP_Ear_Swept_'+str(sign),bottom,top,.0015)

# Broad, blunt back shingles. Five only; no quills, glow or tail armor.
for i,yc in enumerate([.16,.055,-.05,-.155,-.26]):
    width=.057-i*.006
    local=[(-.65*width,.056),(-width,.024),(-.9*width,-.028),(-.36*width,-.065),(0,-.075),(.36*width,-.065),(.9*width,-.028),(width,.024),(.65*width,.056)]
    xy=[(x,yc+dy) for x,dy in local]
    def project_top(uv):
        x,y=uv;return Vector((x,y,skin_top(x,y))),Vector((0,0,1))
    scute('PRP_Dorsal_Shingle_'+str(i+1),xy,project_top,.038-i*.005)

for sign in [-1,1]:
    yz=[(.215,.535),(.16,.566),(.103,.548),(.073,.494),(.11,.47),(.184,.48)]
    def project_side(uv,s=sign):
        y,z=uv;return Vector((side_skin(s,y,z),y,z)),Vector((s,0,0))
    scute('PRP_Scapula_Plate_'+str(sign),yz,project_side,.018)

ev.to_mesh_clear()
source.hide_render=True; source.hide_set(True)
scene.render.resolution_x=1400; scene.render.resolution_y=1000
scene.display.shading.studiolight_rotate_z=.3
scene.display.shading.cavity_ridge_factor=1.2
scene.display.shading.cavity_valley_factor=1.0
cam=scene.camera
for name,pos,aim,scale in [
    ('whole',(-1.7,2.4,1.2),(0,.02,.34),1.65),
    ('side',(-3,.02,.38),(0,.02,.38),1.7),
    ('head',(-1.6,2.4,1.0),(0,.56,.455),.46),
    ('front',(0,3,.47),(0,.53,.47),.43),
    ('top',(0,.05,3),(0,.05,.35),1.6)]:
    cam.location=pos
    cam.rotation_euler=(Vector(aim)-cam.location).to_track_quat('-Z','Y').to_euler()
    cam.data.ortho_scale=scale
    scene.render.filepath=str(out/(name+'.png'))
    bpy.ops.render.render(write_still=True)

measure={'parts':len(parts),'body_vertices':len(body.data.vertices),'head_cage_z_scale':.65,'head_cage_y_landmarks':target_y,'brow_rear_top_m':rear_roof,'dorsal_plates':5,'emission_intended':False,'visual_status':'REJECTED'}
with (out/'metrics.json').open('w') as f:json.dump(measure,f,indent=2)
bpy.ops.wm.save_as_mainfile(filepath=str(out/'varesh_brandjaw_grey.blend'),compress=True)
print('DONE BRANDJAW GREY',json.dumps(measure),flush=True)
