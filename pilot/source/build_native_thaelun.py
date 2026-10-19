"""Original native-tree specimen. Geometry built from growth paths, no scanned input."""
from pathlib import Path
import bpy,math,random,json
from mathutils import Vector
from mathutils import noise
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
random.seed(6318)
bpy.ops.object.select_all(action='SELECT');bpy.ops.object.delete(use_global=False)

def material(name,color,rough):
    m=bpy.data.materials.new(name);m.diffuse_color=(*color,1);m.use_nodes=True
    p=m.node_tree.nodes.get('Principled BSDF');p.inputs['Base Color'].default_value=(*color,1);p.inputs['Roughness'].default_value=rough
    return m
bark=material('Native pale fibrous bark',(.43,.49,.35),.83)
leafmat=material('Native layered fan leaves',(.055,.21,.15),.53)
woodparts=[];leafparts=[]

def mesh(name,vertices,faces,mat,uv=None):
    data=bpy.data.meshes.new(name);data.from_pydata(vertices,[],faces);data.update()
    obj=bpy.data.objects.new(name,data);bpy.context.collection.objects.link(obj);data.materials.append(mat)
    for p in data.polygons:p.use_smooth=True
    if uv:
        layer=data.uv_layers.new(name='UVMap')
        for p in data.polygons:
            for index in p.loop_indices:layer.data[index].uv=uv[data.loops[index].vertex_index]
    return obj

def tube(name,points,radii,sides=24,collars=False):
    # Dense interpolation permits continuous ring collars and subtle longitudinal flutes.
    samples=[];rr=[]
    for i in range(len(points)-1):
        a,b=Vector(points[i]),Vector(points[i+1]);steps=max(2,int((b-a).length/.13))
        for j in range(steps):
            t=j/steps;p0=Vector(points[max(0,i-1)]);p3=Vector(points[min(len(points)-1,i+2)])
            curve=.5*(2*a+(-p0+b)*t+(2*p0-5*a+4*b-p3)*t*t+(-p0+3*a-3*b+p3)*t*t*t)
            samples.append(curve);rr.append(radii[i]*(1-t)+radii[i+1]*t)
    samples.append(Vector(points[-1]));rr.append(radii[-1]);verts=[];faces=[]
    for i,p in enumerate(samples):
        tangent=(samples[min(i+1,len(samples)-1)]-samples[max(i-1,0)]).normalized()
        right=tangent.cross(Vector((0,1,0))).normalized();up=tangent.cross(right).normalized()
        ringphase=p.z/1.73+.09*math.sin(p.z*.7)
        collar=.15*min(1,rr[i]/.8)*math.exp(-(math.sin(ringphase*math.pi)/.24)**2) if collars else 0
        for j in range(sides):
            a=j*math.tau/sides;flute=1+.033*math.sin(a*9+p.z*.17)+.014*math.sin(a*17-p.z*.31)
            q=p+(right*math.cos(a)+up*math.sin(a))*(rr[i]*flute+collar)
            verts.append(q)
    for i in range(len(samples)-1):
        for j in range(sides):
            a=i*sides+j;b=i*sides+(j+1)%sides;faces.append((a,b,b+sides,a+sides))
    faces.extend([tuple(reversed(range(sides))),tuple((len(samples)-1)*sides+j for j in range(sides))])
    o=mesh(name,verts,faces,bark);woodparts.append(o);return o

tube('Growing segmented trunk',[(0,0,-.1),(.18,.05,3),(-.35,.26,7),(.2,.42,11),(.55,.15,16),(1.05,.4,21.2)],[1.17,.96,.76,.61,.38,.055],32,True)
# Roots grow out of the trunk rather than being positioned by canopy bounds.
for i in range(7):
    a=math.tau*i/7+random.uniform(-.16,.16);length=random.uniform(2.8,4.3)
    tube('Joined native buttress',[(.1,0,2.9),(math.cos(a)*.85,math.sin(a)*.85,.85),(math.cos(a)*length,math.sin(a)*length,-.12)],[.46,.39,.025],16)

def fan(origin,angle,length,width,tilt,seed):
    # Broad pleated blade, with curved surface and a raised physical midrib.
    verts=[];uv=[];faces=[];rows=18;cols=14
    leaf_rng=random.Random(9801+len(leafparts));age=leaf_rng.uniform(.68,1.0)
    damage=leaf_rng.random()<.28;damage_side=-1 if leaf_rng.random()<.5 else 1
    ca,sa=math.cos(angle),math.sin(angle)
    roll=leaf_rng.uniform(-.28,.28);curl=leaf_rng.uniform(.78,1.28)
    for i in range(rows+1):
        t=i/rows;w=math.sin(math.pi*t)**.68*width
        for j in range(cols+1):
            u=j/cols;side=u*2-1
            outline=1+.065*math.sin(t*8+seed)*side
            if damage and side*damage_side>.7:outline-=.18*math.exp(-((t-.74)/.07)**2)*abs(side)**4
            x=side*w*outline
            y=t*length
            z=(.65*math.sin(math.pi*t)-.26*t*t)*curl+.09*math.cos(side*math.pi*5)*math.sin(math.pi*t)+.15*abs(side)**1.4*math.sin(math.pi*t)
            x,z=x*math.cos(roll)+z*math.sin(roll),-x*math.sin(roll)+z*math.cos(roll)
            # Pitch the fan out from its branch; preserve the central petiole attachment.
            yy=y*math.cos(tilt)-z*math.sin(tilt);zz=y*math.sin(tilt)+z*math.cos(tilt)
            verts.append((origin.x+x*ca-yy*sa,origin.y+x*sa+yy*ca,origin.z+zz));uv.append((u,t))
    for i in range(rows):
        for j in range(cols):
            a=i*(cols+1)+j;faces.append((a,a+1,a+cols+2,a+cols+1))
    obj=mesh('Layered native fan',verts,faces,leafmat,uv)
    colors=obj.data.color_attributes.new(name='NativeLeafTint',type='FLOAT_COLOR',domain='POINT')
    for i,color in enumerate(colors.data):
        u,t=uv[i];edge=abs(u-.5)*2;weather=edge**3*math.sin(math.pi*t)*(.14 if age<.85 else .05)
        color.color=(age+weather,leaf_rng.uniform(.92,.99)-weather*.7,.83+age*.13-weather*.5,1)
    obj.data.color_attributes.active_color=colors
    leafparts.append(obj)

# Irregular scaffold limbs, branching twigs and varied fan group sizes replace
# the repeated four-leaf combs. Every blade retains a physical petiole connection.
canopy_rng=random.Random(77419)
branch_records=[]
branch_paths=[]
for j in range(15):
    z=9.0+10.7*(j/14)**.88+canopy_rng.uniform(-.55,.55)
    a=j*2.399963+canopy_rng.uniform(-.42,.42)
    reach=(6.3-(z-9)*.25)*canopy_rng.uniform(.76,1.22)
    start=Vector((.2,.3,z))
    bend=a+canopy_rng.uniform(-.32,.32)
    mid=start+Vector((math.cos(a)*reach*.49,math.sin(a)*reach*.49,canopy_rng.uniform(.25,1.25)))
    end=start+Vector((math.cos(bend)*reach,math.sin(bend)*reach,canopy_rng.uniform(.55,1.9)))
    radius=max(.12,.36-(z-9)*.018)
    tube('Asymmetric scaffold limb',[start,mid,end],[radius,radius*.57,.035],16,True)
    groups=canopy_rng.randint(2,3);count=0
    for k in range(groups):
        attach=mid.lerp(end,canopy_rng.uniform(.16,.94))
        side=-1 if k%2 else 1
        direction=bend+side*canopy_rng.uniform(.45,1.12)
        twig_length=canopy_rng.uniform(.5,1.5)
        tip=attach+Vector((math.cos(direction)*twig_length,math.sin(direction)*twig_length,canopy_rng.uniform(.2,.8)))
        tube('Forked canopy twig',[attach,attach.lerp(tip,.55)+Vector((0,0,.14)),tip],[.085,.05,.018],10)
        for blade in range(canopy_rng.randint(1,3)):
            origin=attach.lerp(tip,.43+blade*.23)
            orientation=direction+canopy_rng.uniform(-.8,.8)
            petiole_end=origin+Vector((math.cos(orientation)*.26,math.sin(orientation)*.26,.1))
            tube('Fan petiole',[origin,petiole_end],[.034,.012],8)
            size=canopy_rng.uniform(.72,1.14)
            fan(petiole_end,orientation-math.pi/2,canopy_rng.uniform(2.7,3.9)*size,canopy_rng.uniform(1.05,1.65)*size,canopy_rng.uniform(-.38,.29),j*10+k*3+blade)
            count+=1
    branch_records.append(dict(height=z,reach=reach,fan_count=count))
    branch_paths.append((start,mid,end,a,bend))

# Smaller inner fans bridge crown gaps without repeating the outer twig clusters.
# A separate RNG preserves the previously reviewed scaffold and primary fan layout.
inner_rng=random.Random(1106318)
for j,(start,mid,end,a,bend) in enumerate(branch_paths):
    count=inner_rng.randint(2,3)
    for k in range(count):
        t=inner_rng.uniform(.34,.89)
        base=start.lerp(mid,t) if k%2==0 else mid.lerp(end,t*.7)
        direction=bend+(-1 if k%2 else 1)*inner_rng.uniform(.62,1.55)
        reach=inner_rng.uniform(.32,.77)
        tip=base+Vector((math.cos(direction)*reach,math.sin(direction)*reach,inner_rng.uniform(.13,.5)))
        tube('Inner crown petiole',[base,tip],[.045,.012],8)
        fan(tip,direction-math.pi/2,inner_rng.uniform(1.9,2.9),inner_rng.uniform(.85,1.3),inner_rng.uniform(-.16,.42),300+j*3+k)
    branch_records[j]['inner_fan_count']=count

def join(objects,name):
    bpy.ops.object.select_all(action='DESELECT')
    for o in objects:o.select_set(True)
    bpy.context.view_layer.objects.active=objects[0];bpy.ops.object.join();o=bpy.context.object;o.name=name;return o
trunk=join(woodparts,'Thaelun_Native_Bark')
# Fuse intersecting branch/roots, retaining substantial collar geometry.
remesh=trunk.modifiers.new('Joined living wood','REMESH');remesh.mode='VOXEL';remesh.voxel_size=.065;remesh.use_smooth_shade=True
bpy.ops.object.modifier_apply(modifier=remesh.name)
dec=trunk.modifiers.new('Native trunk retained form','DECIMATE');dec.ratio=.65;bpy.ops.object.modifier_apply(modifier=dec.name)
for p in trunk.data.polygons:p.use_smooth=True
trunk.data.update()
# Shallow continuous relief breaks the perfectly smooth procedural tube surface.
for v in trunk.data.vertices:
    p=v.co.copy();n=v.normal.copy()
    broad=noise.noise(Vector((p.x*2.4,p.y*2.4,p.z*.32)))
    fine=noise.noise(Vector((p.x*12,p.y*12,p.z*1.2)))
    trunk_weight=max(0,min(1,(12-p.z)/4))
    v.co+=n*(broad*.065+fine*.012)*trunk_weight
trunk.data.update()
leaves=join(leafparts,'Thaelun_Native_Fans')
for p in leaves.data.polygons:p.use_smooth=True
validation={}
for obj in [trunk,leaves]:
    validation[obj.name]=obj.data.validate(verbose=True,clean_customdata=True)
    obj.data.update()
bpy.ops.object.select_all(action='SELECT')
bpy.ops.wm.save_as_mainfile(filepath=str(root/'source/thaelun_native_specimen.blend'))
kwargs=dict(filepath=str(root/'assets/adapted/thaelun_native_specimen.glb'),export_format='GLB',export_yup=True)
props=bpy.ops.export_scene.gltf.get_rna_type().properties
if 'export_all_vertex_colors' in props:kwargs['export_all_vertex_colors']=True
if 'export_vertex_color' in props:
    choices=[v.identifier for v in props['export_vertex_color'].enum_items]
    if 'ACTIVE' in choices:kwargs['export_vertex_color']='ACTIVE'
bpy.ops.export_scene.gltf(**kwargs)
stats=dict(authorship='Original geometry authored locally from mathematical growth paths; no scanned mesh input.',design_source='native_resource_names.json NAME_M_WOODCUTTING_01: pale segmented trunk, broad layered fans.',parts={o.name:sum(len(p.vertices)-2 for p in o.data.polygons) for o in [trunk,leaves]},base_pivot=[0,0,0],scope='One isolated native-tree specimen; do not mass replace approved composition without review.',accepted=False)
stats['mesh_validation_repairs']=validation
stats['canopy_refinement']=dict(scaffold_limbs=branch_records,fan_count=len(leafparts),method='Uneven scaffold heights/reaches, forked twigs and varied primary fans, plus smaller attached inner fans to bridge crown gaps')
stats['surface_refinement']=['shallow geometric bark relief','asymmetric and lightly damaged fan edges','NativeLeafTint COLOR_0 age/edge variation','runtime pale triplanar bark detail from existing Poly Haven CC0 bark_brown_02 maps']
(root/'source/native-tree-specimen.json').write_text(json.dumps(stats,indent=2),encoding='utf-8')
print(json.dumps(stats))
