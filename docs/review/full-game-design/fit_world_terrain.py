"""Fit design anchors to read-only installed terrain; never edit game resources.

Survey overrides are authoritative for design positions, but are NOT physics,
navigation, building-interior or player acceptance. Engine-only gaps stay explicit.
"""
from pathlib import Path
import json, math, hashlib, heapq, collections, datetime
import numpy as np
from PIL import Image, ImageDraw
from scipy.ndimage import maximum_filter, minimum_filter, distance_transform_edt

ROOT=Path(__file__).resolve().parent; DATA=ROOT/'data'
OUT=ROOT/'production/terrain-fit'; SRC=OUT/'installed'; OUT.mkdir(parents=True,exist_ok=True)
GAME=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
def read(n):return json.loads((DATA/(n+'.json')).read_text(encoding='utf-8-sig'))
def save(p,v):p.write_text(json.dumps(v,ensure_ascii=False,indent=2,allow_nan=False,default=lambda o:o.item() if isinstance(o,np.generic) else str(o)),encoding='utf-8')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
manifest=json.loads((SRC/'manifest.json').read_text())
assert len(manifest['regions'])==64 and manifest.get('water'), 'Export installed terrain and water first'
cachekey=hashlib.sha256(json.dumps(manifest,sort_keys=True).encode()).hexdigest()
if not (OUT/'cache-key.txt').exists() or (OUT/'cache-key.txt').read_text()!=cachekey:
    print('Assembling installed 1m heights and holes; rasterizing installed water triangles at 4m',flush=True)
    H=np.lib.format.open_memmap(OUT/'height.npy',mode='w+',dtype='float32',shape=(8192,8192))
    holes=np.lib.format.open_memmap(OUT/'holes.npy',mode='w+',dtype='bool',shape=(8192,8192))
    for row in manifest['regions']:
        x,z=row['location']; x=(x+4)*1024;z=(z+4)*1024
        stem=Path(row['file']).stem
        H[z:z+1024,x:x+1024]=np.fromfile(SRC/(stem+'_height.raw'),dtype='<f4').reshape(1024,1024)
        # Installed import_8k.gd documents control 1=auto, 5=auto+hole.
        holes[z:z+1024,x:x+1024]=(np.fromfile(SRC/(stem+'_control.raw'),dtype='<u4').reshape(1024,1024)&4)!=0
    H.flush(); holes.flush()
    water=np.full((2048,2048),-np.inf,dtype=np.float32)
    for row in manifest['water']:
        tris=np.fromfile(SRC/(row['name']+'_water.raw'),dtype='<f4').reshape(-1,3,3)
        for t in tris:
            pts=(t[:,[0,2]]+4096)/4
            x0,z0=np.maximum(np.ceil(pts.min(axis=0)),0).astype(int)
            x1,z1=np.minimum(np.floor(pts.max(axis=0)),2047).astype(int)
            if x0>x1 or z0>z1:continue
            a,b,c=pts; den=(b[1]-c[1])*(a[0]-c[0])+(c[0]-b[0])*(a[1]-c[1])
            if abs(den)<1e-9:continue
            zz,xx=np.mgrid[z0:z1+1,x0:x1+1]
            u=((b[1]-c[1])*(xx-c[0])+(c[0]-b[0])*(zz-c[1]))/den
            v=((c[1]-a[1])*(xx-c[0])+(a[0]-c[0])*(zz-c[1]))/den
            w=1-u-v; inside=(u>=-1e-5)&(v>=-1e-5)&(w>=-1e-5)
            patch=water[z0:z1+1,x0:x1+1]
            ys=u*t[0,1]+v*t[1,1]+w*t[2,1]
            np.maximum(patch,np.where(inside,ys,-np.inf),out=patch)
    np.save(OUT/'water.npy',water)
    (OUT/'cache-key.txt').write_text(cachekey)
H=np.load(OUT/'height.npy',mmap_mode='r'); holes=np.load(OUT/'holes.npy',mmap_mode='r')
water=np.load(OUT/'water.npy'); h4=np.array(H[::4,::4]); wet=np.isfinite(water)&(water>h4+.05)
hole4=holes.reshape(2048,4,2048,4).any(axis=(1,3))
# Maximum 1m gradient within each 4m navigation cell, not a smooth preview slope.
slope=np.zeros((2048,2048),dtype='float32')
for z in range(0,8192,128):
    slab=np.asarray(H[max(z-1,0):min(z+129,8192)])
    dz,dx=np.gradient(slab); sg=np.hypot(dx,dz)
    start=1 if z else 0
    slope[z//4:(z+128)//4]=sg[start:start+128].reshape(32,4,2048,4).max(axis=(1,3))
biome=np.asarray(Image.open(GAME/'data/world8k/maps/biome_8k_2048.png'))
atlas=read('world_visual_atlas'); atlas_by={r['id']:r for r in atlas['records']}
places={r['id']:r for r in read('placements')}; blocks={r['id']:r for r in read('settlement_blocks')}
extents={r['settlement']:r['polygon_xz'] for r in read('settlement_extents')}
node_contracts={r['id']:r for r in read('resource_node_contracts')}
natural={r['id']:r for r in read('natural_wilderness_layout')['records']}
def poly_mask(poly):
    im=Image.new('1',(2048,2048));ImageDraw.Draw(im).polygon([((x+4096)/4,(z+4096)/4) for x,z in poly],fill=1)
    return np.asarray(im,dtype=bool)
region_masks={r['id']:poly_mask(r['geometry']) for r in atlas['records'] if r['kind']=='region'}
extent_masks={k:poly_mask(v) for k,v in extents.items()}
excluded=np.zeros_like(wet)
for p in read('protected_design_zones'):
    if 'polygon_xz' in p:excluded|=poly_mask(p['polygon_xz'])
    elif 'radius' in p:
        z,x=np.ogrid[:2048,:2048];excluded|=((x*4-4096-p['x'])**2+(z*4-4096-p['z'])**2 < (p['radius']+8)**2)
for sid,mask in extent_masks.items():
    if sid not in ['SET04','SET12']:excluded|=maximum_filter(mask,size=17)
road_im=Image.new('1',(2048,2048));road_draw=ImageDraw.Draw(road_im)
for road in read('existing_roads'):
    pts=[((v[0]+4096)/4,(v[2]+4096)/4) for v in road['points']]
    if len(pts)>1:road_draw.line(pts,fill=1,width=math.ceil(max(12,road.get('width_m',6)+12)/4))
excluded|=np.asarray(road_im,dtype=bool)
def pix(x,z):return int(np.clip(round((z+4096)/4),0,2047)),int(np.clip(round((x+4096)/4),0,2047))
def xyz(x,z):
    ix=int(np.clip(round(x+4096),0,8191));iz=int(np.clip(round(z+4096),0,8191))
    return [round(float(x),2),round(float(H[iz,ix]),3),round(float(z),2)]
def circle(mask,x,z,radius):
    iz,ix=pix(x,z);d=math.ceil(radius/4); z0=max(0,iz-d);z1=min(2048,iz+d+1);x0=max(0,ix-d);x1=min(2048,ix+d+1)
    zz,xx=np.mgrid[z0:z1,x0:x1];mask[z0:z1,x0:x1]|=((xx*4-4096-x)**2+(zz*4-4096-z)**2<=radius**2)
# Opening sites use source_xyz + local offset, not nonexistent x/z fields.
opening=read('opening_build_sites'); opening_orig={}
for r in opening:
    x=r['source_xyz']['x']+r['candidate_local_offset_metres'][0];z=r['source_xyz']['z']+r['candidate_local_offset_metres'][2]
    opening_orig[r['id']]=(x,z);circle(excluded,x,z,44)
for r in places.values():
    if r['id'].startswith('W'):circle(excluded,r['x'],r['z'],112)

def survey(x,z,sx=4,sz=4):
    x0=max(0,int(math.floor(x+4096-sx/2)));x1=min(8192,int(math.ceil(x+4096+sx/2))+1)
    z0=max(0,int(math.floor(z+4096-sz/2)));z1=min(8192,int(math.ceil(z+4096+sz/2))+1)
    heights=H[z0:z1,x0:x1];iz,ix=pix(x,z)
    gz0=max(0,z0//4);gz1=min(2048,(z1+3)//4);gx0=max(0,x0//4);gx1=min(2048,(x1+3)//4)
    wp=wet[gz0:gz1,gx0:gx1];sp=slope[gz0:gz1,gx0:gx1]
    surface=water[iz,ix]
    return dict(ground_y=xyz(x,z)[1],min_y=round(float(heights.min()),3),max_y=round(float(heights.max()),3),relief_m=round(float(np.ptp(heights)),3),max_slope_degrees=round(math.degrees(math.atan(float(sp.max()))),2),wet_fraction=round(float(wp.mean()),3),terrain_hole=bool(holes[z0:z1,x0:x1].any()),water_y=round(float(surface),3) if np.isfinite(surface) else None,footprint_m=[sx,sz])

def choose(x,z,sx=4,sz=4,radius=80,grade=.45,relief=3,mask=None):
    iz,ix=pix(x,z);d=int(radius/4);z0=max(2,iz-d);z1=min(2046,iz+d+1);x0=max(2,ix-d);x1=min(2046,ix+d+1)
    zz,xx=np.mgrid[z0:z1,x0:x1];dist=np.hypot(xx*4-4096-x,zz*4-4096-z)
    valid=(dist<=radius)&(~wet[z0:z1,x0:x1])&(~hole4[z0:z1,x0:x1])&(slope[z0:z1,x0:x1]<=grade)
    if mask is not None:valid &=mask[z0:z1,x0:x1]
    order=np.argsort(np.where(valid,dist+15*slope[z0:z1,x0:x1],np.inf),axis=None)
    candidates=[(x,z)]+[(float(xx.ravel()[i]*4-4096),float(zz.ravel()[i]*4-4096)) for i in order[:1600] if valid.ravel()[i]]
    for cx,cz in candidates:
        pz,px=pix(cx,cz)
        if mask is not None and not mask[pz,px]:continue
        if mask is not None:
            rx=math.ceil(sx/8);rz=math.ceil(sz/8)
            if not mask[max(0,pz-rz):min(2048,pz+rz+1),max(0,px-rx):min(2048,px+rx+1)].all():continue
        s=survey(cx,cz,sx,sz)
        if not s['terrain_hole'] and s['wet_fraction']==0 and s['max_slope_degrees']<=math.degrees(math.atan(grade))+.01 and s['relief_m']<=relief:
            return xyz(cx,cz),s
    return None,None

fits=[];routes=[]
def record(id,x,z,kind,position,measure,state,action,original_y=None,**extra):
    old=[float(x),original_y,float(z)]
    row=dict(id=id,kind=kind,original_xyz=old,survey_xyz=position,measurement=measure,status=state,construction_action=action,physics_verified=False,navigation_verified=False,source='Installed Terrain3D 1m heights/control and installed water triangles rasterized at 4m',**extra)
    row['moved_m']=round(math.hypot(position[0]-x,position[2]-z),2) if position else 0
    if kind in ['opening','building'] and state=='surface_fit' and position and measure:
        row['proposed_finished_floor_y']=round(measure['max_y']+.2,3)
        row['maximum_footing_height_m']=round(measure['max_y']-measure['min_y']+.2,3)
    fits.append(row);return row

print('Fitting opening footprints and surface building envelopes',flush=True)
for r in opening:
    x,z=opening_orig[r['id']];sx,sz={'SITE_OPEN_HOME':(24,22),'SITE_OPEN_CAMP':(36,36),'SITE_OPEN_ROAD':(38,32),'SITE_OPEN_TOWN':(24,24),'SITE_OPEN_INN':(18,15)}.get(r['id'],(12,12))
    pos,s=choose(x,z,sx,sz,256 if r['id']=='SITE_OPEN_INN' else 96,.4,4,extent_masks['SET01'] if r['id'] in ['SITE_OPEN_INN','SITE_OPEN_TOWN'] else None)
    record(r['id'],x,z,'opening',pos,s or survey(x,z,sx,sz),'surface_fit' if pos else 'requires_engineering','Use measured floor elevation with stepped footings; retain local staging and conceal late World Tree skyline.' if pos else 'No dry, modest-relief footprint within 96m; needs explicit fitted terrace, not automatic terrain flattening.',original_y=r['source_xyz']['y'],footprint_m=[sx,sz])
fit_by={r['id']:r for r in fits}
occupied=np.zeros_like(wet)
def occupy(pos,sx,sz):
    pz,px=pix(pos[0],pos[2]);rx=math.ceil((sx/2+3)/4);rz=math.ceil((sz/2+3)/4)
    occupied[max(0,pz-rz):min(2048,pz+rz+1),max(0,px-rx):min(2048,px+rx+1)]=True
def water_floor(x,z,sx,sz,height,mask,deck=False):
    pz,px=pix(x,z);d=128;z0=max(0,pz-d);z1=min(2048,pz+d+1);x0=max(0,px-d);x1=min(2048,px+d+1)
    zz,xx=np.mgrid[z0:z1,x0:x1]
    valid=wet[z0:z1,x0:x1]&mask[z0:z1,x0:x1]&(~occupied[z0:z1,x0:x1])
    depth=water[z0:z1,x0:x1]-h4[z0:z1,x0:x1]
    valid&=(depth<18) if deck else (depth>height+4)
    order=np.argsort(np.where(valid,(xx*4-4096-x)**2+(zz*4-4096-z)**2,np.inf),axis=None)
    for i in order[:2000]:
        if not valid.ravel()[i]:continue
        cx=xx.ravel()[i]*4-4096;cz=zz.ravel()[i]*4-4096;iz,ix=pix(cx,cz);rx=math.ceil(sx/8)+1;rz=math.ceil(sz/8)+1
        box=(slice(max(0,iz-rz),min(2048,iz+rz+1)),slice(max(0,ix-rx),min(2048,ix+rx+1)))
        if occupied[box].any() or not mask[box].all():continue
        s=survey(cx,cz,sx,sz);wy=s['water_y']
        if wy is None:continue
        if deck and s['max_y']<=wy+1:
            return [float(cx),round(wy+3,3),float(cz)],s
        if not deck and s['wet_fraction']==1 and s['max_y']+1+height<=wy-3:
            return [float(cx),round(s['max_y']+1,3),float(cz)],s
    return None,None
for r in blocks.values():
    x,z=r['x'],r['z']; sx,_,sz=r['size_m'];layer=r['layer'];sid=r['settlement']
    layered=any(v in layer for v in ['submerged','tree volumes','cliff-capital','cavern','mountain interior','stilt'])
    if r['id']=='SET01_BLOCK03' and fit_by['SITE_OPEN_INN']['survey_xyz']:
        pos=fit_by['SITE_OPEN_INN']['survey_xyz'];s=survey(pos[0],pos[2],sx,sz)
    elif not layered:
        mask=extent_masks[sid]&(~occupied)
        pos,s=choose(x,z,sx,sz,64,.55,max(4,min(sx,sz)*.25),mask)
        if pos is None:pos,s=choose(x,z,sx,sz,256,.55,max(4,min(sx,sz)*.25),mask)
    else:pos,s=None,None
    if layered:
        s=survey(x,z,sx,sz);pos=[x,r['y'],z];state='layered_structure'
        if 'submerged' in layer or 'stilt' in layer:
            deck=r['id'] in ['SET04_BLOCK01','SET12_BLOCK01','SET12_BLOCK02']
            pos,ns=water_floor(x,z,sx,sz,r['size_m'][1],extent_masks[sid],deck)
            s=ns or s;state='engineered_floor_fit' if pos else 'requires_engineering'
            action='Stilt deck 3m above installed water; piles reach measured bed. Deck collision, rails and shore approach need blockout.' if deck else 'Sealed chamber floor 1m above highest bed sample; full designed room height and at least 3m water cover retained. Add paired sealed locks and a free dry return. Waterproof mesh/collision still need blockout.'
            if pos:occupy(pos,sx,sz)
        elif 'tree' in layer:action='Preserve installed World Tree; attach floors to surveyed branch/root geometry, not heightfield.'
        elif 'cliff-capital' in layer:
            pos=[x,round(s['max_y']+.5,3),z];state='engineered_floor_fit';action='Mountain terrace floor clears highest footprint sample by 0.5m; support to lowest sampled terrain, stepped rock footings and public stair/lift connection required. No mountain flattening.'
        else:
            pos=[x,round(s['min_y']-r['size_m'][1]-8,3),z];state='engineered_floor_fit';action='Authored mountain interior floor preserves designed room height and at least 8m terrain roof cover over footprint. Entrance/rock excavation and passage collision must be built and inspected; this is not an existing cavern.'
    else:
        state='surface_fit' if pos else 'requires_engineering'
        action='Footings follow the surveyed relief; preserve district and public access.' if pos else 'Retain district; platform/retaining wall or manually fitted smaller building required. No acceptable whole footprint within 64m.'
        if pos is None:
            pos,s=choose(x,z,sx,sz,256,1.1,12,extent_masks[sid]&(~occupied))
            if pos:
                pos[1]=round(s['max_y']+.5,3);state='engineered_floor_fit'
                action='Small supported terrace clears highest ground by 0.5m; maximum support height is measured relief plus 0.5m. Provide public stairs with landings; no terrain flattening. Foundation and access collision require blockout.'
        if pos:occupy(pos,sx,sz)
    record(r['id'],x,z,'building',pos,s or survey(x,z,sx,sz),state,action,r['y'],layer=layer,settlement=sid)

fit_by={r['id']:r for r in fits}
# Resources never move into cities, opening stages, protected tree/garage or boss arenas.
for r in fits:
    if r['kind']=='opening' and r['survey_xyz']:circle(excluded,r['survey_xyz'][0],r['survey_xyz'][2],44)
dry=(~wet)&(~hole4)&(slope<.45)
dry_clear=minimum_filter(dry,size=3)
bank_distance,bank_index=distance_transform_edt(~dry_clear,return_indices=True)
bank_height=h4[bank_index[0],bank_index[1]]
fishable=wet&(bank_distance*4<=28)&(np.abs(bank_height-water)<3)
for n in natural.values():
    if n['kind'] not in ['resource','habitat']:continue
    x,z=n['x'],n['z'];pz,px=pix(x,z);region=region_masks[n['region']]
    activity=n['activity']; fishing=activity=='Fishing'
    allowed=region&(~excluded)
    if fishing:
        # Actual water polygon and dry accessible bank, rather than biome colour alone.
        d=128;z0=max(0,pz-d);z1=min(2048,pz+d+1);x0=max(0,px-d);x1=min(2048,px+d+1)
        eligible=wet if n['kind']=='habitat' else fishable
        zs,xs=np.where(eligible[z0:z1,x0:x1]&allowed[z0:z1,x0:x1]);order=np.argsort((xs+x0-px)**2+(zs+z0-pz)**2)
        pos=None;s=None;bank=None
        for i in order[:800]:
            iz=zs[i]+z0;ix=xs[i]+x0;cx=ix*4-4096;cz=iz*4-4096
            if n['kind']=='habitat':pos=[cx,round(float(water[iz,ix]-.5),3),cz];s=survey(cx,cz);break
            zz0=max(0,iz-8);zz1=min(2048,iz+9);xx0=max(0,ix-8);xx1=min(2048,ix+9)
            bz,bx=np.where(dry_clear[zz0:zz1,xx0:xx1]&allowed[zz0:zz1,xx0:xx1]);bz+=zz0;bx+=xx0
            distances=np.hypot((bx-ix)*4,(bz-iz)*4)
            ok=(distances<=28)&(np.abs(h4[bz,bx]-water[iz,ix])<3)
            if ok.any():
                j=np.where(ok)[0][np.argmin(distances[ok])];bank=xyz(bx[j]*4-4096,bz[j]*4-4096)
                pos=[cx,round(float(water[iz,ix]),3),cz];s=survey(cx,cz);break
        row=record(n['id'],x,z,n['kind'],pos,s or survey(x,z),'water_fit' if pos else 'requires_engineering','Fishing interaction stands on the recorded dry bank; cast point stays in actual water. Preserve water mesh.' if bank else 'Aquatic habitat; submerged collision and animation still need runtime inspection.' if pos else 'No compatible installed water plus safe bank nearby; keep source contract but do not spawn here before replacement access is designed.',bank_xyz=bank,activity=activity,region=n['region'])
    else:
        ids={'Mining':[8,9,15,17],'Woodcutting':[5,6,7,14],'Foraging':[4,5,6,12,13,14],'Hunting':[5,6,7,12,14,16,17],'Relic Recovery':[10,11,15]}[activity]
        allowed&=np.isin(biome,ids)
        radius=8 if n['kind']=='habitat' else 2
        pos,s=choose(x,z,radius*2,radius*2,120,.65 if activity=='Mining' else .55,6 if n['kind']=='habitat' else 3,allowed)
        if pos is None:pos,s=choose(x,z,radius*2,radius*2,512,.65 if activity=='Mining' else .55,6 if n['kind']=='habitat' else 3,allowed)
        record(n['id'],x,z,n['kind'],pos,s or survey(x,z,radius*2,radius*2),'surface_fit' if pos else 'requires_engineering','Use measured ground and preserve native biome; check harvest reach/creature roaming against final collision.' if pos else 'No eligible dry accessible footprint within 120m under current exclusions; source needs an explicit replacement, not a hidden fallback.',activity=activity,region=n['region'])
    if pos:circle(excluded,pos[0],pos[2],12 if n['kind']=='resource' else 20)

# A failed redundant patch does not justify inventing a pond/ledge or blocking recipes.
# Consolidate only onto another fitted patch of the EXACT same output and skill.
for r in fits:
    if r['kind']!='resource' or r['status']!='requires_engineering':continue
    c=node_contracts[r['id']]
    matches=[v for v in fits if v['kind']=='resource' and v['status'] in ['surface_fit','water_fit'] and node_contracts[v['id']]['output_item_id']==c['output_item_id'] and node_contracts[v['id']]['gathering_skill']==c['gathering_skill']]
    if matches:
        best=min(matches,key=lambda v:math.hypot(v['survey_xyz'][0]-r['original_xyz'][0],v['survey_xyz'][2]-r['original_xyz'][2]))
        r.update(status='consolidated_source',replacement_id=best['id'],construction_action='Do not spawn this rejected patch. Use the referenced fitted patch of the identical material and skill requirement. No duplicate yield or new resource identity.',replacement_region=best['region'])

print('Surveying dungeon thresholds, graves, routes and local staging',flush=True)
for r in places.values():
    if r['kind']!='dungeon':continue
    x,z=r['x'],r['z'];s=survey(x,z,12,12)
    # Entrance approach is distinct from the authored interior; water dungeons retain wet access.
    if r['id']=='D05':pos=[x,s['water_y'] if s['water_y'] is not None else r.get('y'),z];state='layered_structure';action='Drowned entrance: preserve submerged approach; explicit wet/dry chamber transition and breathing recovery required.'
    else:
        pos,ns=choose(x,z,12,12,192,.55,4);s=ns or s;state='surface_fit' if pos else 'requires_engineering';action='Surveyed exterior approach only. Door/portal, interior roof and collision are separate blockout gates.'
        if pos is None:
            pos,ns=choose(x,z,12,12,512,.9,10,region_masks[r['region']]);s=ns or s
            if pos:
                pos[1]=round(s['max_y']+.5,3);state='engineered_floor_fit';action='Supported entry terrace above measured rock; public stair/lift approach required. Preserve the regional dungeon, build a real supported threshold and verify its return path.'
    record(r['id'],x,z,'dungeon',pos,s,state,action,r.get('y'))

fit_by={r['id']:r for r in fits}
graves=[]
for g in read('opening_grave_candidates'):
    origin=fit_by[g['site']]['survey_xyz']
    if origin is None:origin=xyz(*opening_orig[g['site']])
    a=g['candidate_local_offset_metres'];graves.append((g['id'],origin[0]+a[0],origin[2]+a[2],g['site'],'opening'))
for g in read('gravesite_candidates'):
    anchor=g['anchor'];p=fit_by.get(anchor,{}).get('survey_xyz')
    if p is None:
        q=places[anchor];p=[q['x'],q.get('y'),q['z']]
    graves.append((g['id'],p[0]+24,p[2]-24,anchor,'regional_or_dungeon'))
for id,x,z,anchor,scope in graves:
    mask=(~hole4)&(~wet)
    # Never use boss-arena clearance as a grave spawn, even if geometrically flat.
    hazard=np.zeros_like(wet)
    for p in places.values():
        if p['id'].startswith('W'):circle(hazard,p['x'],p['z'],112)
    mask&=~hazard
    pos,s=choose(x,z,8,8,512 if anchor in ['D05','D12'] else 128,.3,1.5,mask)
    record(id,x,z,'grave',pos,s or survey(x,z,8,8),'surface_fit' if pos else 'requires_engineering','Dry return pad; clearance/aggro and measured run-time remain release gates. Buff/death rules unchanged.',anchor=anchor,scope=scope)
fit_by={r['id']:r for r in fits}

# Conservative 4m navigation grid with 1m maximum slopes and one-cell width buffer.
nav=minimum_filter((~wet)&(~hole4)&(slope<.5),size=3)
def pathfind(a,b,margin=128,max_expansions=100000):
    start=pix(a[0],a[2]);goal=pix(b[0],b[2]); z0=max(0,min(start[0],goal[0])-margin//4);z1=min(2047,max(start[0],goal[0])+margin//4);x0=max(0,min(start[1],goal[1])-margin//4);x1=min(2047,max(start[1],goal[1])+margin//4)
    if not nav[start] or not nav[goal]:return None,'Endpoint lacks a three-cell dry slope corridor'
    heap=[(0,start)];prev={};cost={start:0};n=0
    dirs=[(-1,0),(1,0),(0,-1),(0,1),(-1,-1),(-1,1),(1,-1),(1,1)]
    while heap and n<max_expansions:
        _,q=heapq.heappop(heap);n+=1
        if q==goal:
            path=[q]
            while q!=start:q=prev[q];path.append(q)
            path.reverse();return [xyz(x*4-4096,z*4-4096) for z,x in path],None
        for dz,dx in dirs:
            v=(q[0]+dz,q[1]+dx)
            if not (z0<=v[0]<=z1 and x0<=v[1]<=x1) or not nav[v]:continue
            if dx and dz and (not nav[q[0],v[1]] or not nav[v[0],q[1]]):continue
            step=4*math.hypot(dx,dz);dh=abs(float(h4[v]-h4[q]))
            if dh/step>.4:continue
            c=cost[q]+step+dh*3
            if c<cost.get(v,float('inf')):
                cost[v]=c;prev[v]=q;heapq.heappush(heap,(c+4*math.hypot(v[0]-goal[0],v[1]-goal[1]),v))
    return None,'No dry grade-limited corridor within bounded search; engineered crossing or revised local approach required'
def route(id,a,b,category,from_id=None,to_id=None):
    path,reason=pathfind(a,b)
    length=sum(math.dist(p,q) for p,q in zip(path,path[1:])) if path else None
    routes.append(dict(id=id,category=category,from_id=from_id,to_id=to_id,points_xyz=path or [a,b],status='heightfield_corridor' if path else 'requires_engineering',reason=reason,length_m=round(length,1) if length else None,physics_verified=False,navigation_verified=False,walk_seconds_at_5m_s=round(length/5,1) if length else None))
seq=[r['id'] for r in opening]
for a,b in zip(seq,seq[1:]):
    pa=fit_by[a]['survey_xyz'];pb=fit_by[b]['survey_xyz']
    if pa and pb:route('FIT_'+a+'_'+b,pa,pb,'opening',a,b)
for g in [v for v in fits if v['kind']=='grave' and v['survey_xyz']]:
    p=fit_by.get(g['anchor'],{}).get('survey_xyz')
    if p is None and g['anchor'] in places:
        q=places[g['anchor']];p=xyz(q['x'],q['z'])
    if p:route('RETURN_'+g['id'],g['survey_xyz'],p,'grave_return',g['id'],g['anchor'])
for r in read('settlement_streets'):
    if r['surface_layer'] in ['surface','surface preparation camp','surface and lower halls','sheltered upper ridges and lower valley-side terraces','tepui and ash-country approaches']:
        for i,(a,b) in enumerate(zip(r['points_xz'],r['points_xz'][1:])):route(r['id']+'_'+str(i),xyz(*a),xyz(*b),'street',r['id'],r['id'])
    else:routes.append(dict(id=r['id'],category='street',status='layered_structure',points_xyz=[xyz(*p) for p in r['points_xz']],reason='Vertical/stilt/interior street: needs authored deck, gallery or lift. Ground pathfinding would erase the approved city.',physics_verified=False,navigation_verified=False))

# Objects inside rooms use authored floors; outdoor objects sample their own ground.
indoor={'OPEN_PACK','OPEN_KEEPSAKE_SHELF','OPEN_HOME_TABLE','OPEN_DENA','OPEN_INN_TABLE','OPEN_INN_BED'}
for r in read('opening_local_blocking'):
    base=fit_by[r['site']]['survey_xyz'];a=r['local_xyz']
    if base is None:continue
    x,z=base[0]+a[0],base[2]+a[2];pos=xyz(x,z)
    if r['id']=='OPEN_WAGON_BAY_B':
        town=fit_by['SITE_OPEN_TOWN']['survey_xyz'];pos=xyz(town[0]-8,town[2]-8)
    if r['id'] in indoor:pos[1]=round(fit_by[r['site']].get('proposed_finished_floor_y',base[1])+a[1],3)
    action='Use the site floor/storey and prop pivot; do not terrain-snap indoor furniture.' if r['id'] in indoor else 'Outdoor prop has its own ground sample; local vertical offsets are not reused as terrain height.'
    if r['id']=='OPEN_CAMP_WATER':action='Filled water vessel at the trail observation point; no pond or river is invented here. Natural collection must use a surveyed water source.'
    if r['id']=='OPEN_WAGON_BAY_B':action='Town arrival bay follows the corrected dry trading-yard root; supersedes the old escort-relative offset into water.'
    record(r['id'],x,z,'prop',pos,survey(pos[0],pos[2],2,2),'authored_floor' if r['id'] in indoor else 'surface_fit',action,site=r['site'])

# Survey remaining landmark and threat anchors without moving approved narrative landmarks.
covered={r['id'] for r in fits}
for p in places.values():
    if p['id'] in covered or p['kind']=='region':continue
    x,z=p['x'],p['z'];s=survey(x,z,48 if p['id'].startswith('W') else 12,48 if p['id'].startswith('W') else 12)
    record(p['id'],x,z,'landmark', [x,p.get('y'),z],s,'preserved_landmark','Preserve this story anchor. Use the measured terrain profile for arena/approach production; do not move or flatten major landmarks automatically.',p.get('y'))

envelopes=[]
for category,rows,key in [('region',[r for r in atlas['records'] if r['kind']=='region'],'geometry'),('settlement',read('settlement_extents'),'polygon_xz'),('district',read('settlement_districts'),'polygon_xz')]:
    for row in rows:
        m=poly_mask(row[key]);vals=h4[m]
        envelopes.append(dict(id=row['id'],kind=category,ground_min_y=round(float(vals.min()),2),ground_max_y=round(float(vals.max()),2),water_fraction=round(float(wet[m].mean()),3),steep_fraction_over_30deg=round(float((slope[m]>math.tan(math.radians(30))).mean()),3),boundary_unchanged=True,interpretation='Landscape envelope, not a flat build pad. Individual structure fits govern floors.'))

# Give every route exception a concrete engineering requirement, not an unlabeled red line.
for r in routes:
    if r['status']=='heightfield_corridor':continue
    points=r['points_xyz']; samples=[]
    for a,b in zip(points,points[1:]):
        n=max(2,math.ceil(math.hypot(a[0]-b[0],a[2]-b[2])/4))
        samples.extend((a[0]+(b[0]-a[0])*i/n,a[2]+(b[2]-a[2])*i/n) for i in range(n+1))
    ps=[pix(x,z) for x,z in samples]; wetcount=sum(bool(wet[p]) for p in ps);span=abs(points[-1][1]-points[0][1])
    r['terrain_profile']=dict(samples=len(ps),wet_samples=wetcount,height_difference_m=round(span,2),max_slope_degrees=round(math.degrees(math.atan(max(float(slope[p]) for p in ps))),1))
    r['construction_contract']=dict(treatment='Layer-specific sealed gallery, deck or lift' if r['status']=='layered_structure' else 'Bridge or raised boardwalk across measured wet stretches, with dry abutments' if wetcount else 'Contour stair with landings or public lift across steep connection',clear_width_m=6 if r['category']=='street' else 3,minimum_headroom_m=3,wet_deck_clearance_m=2,stairs_max_riser_m=.18,stairs_min_tread_m=.3,maximum_risers_before_landing=12,landing_length_m=2,public_lift_rule='Free and usable without flight, mounts or skill unlock; bidirectional and persistent after death/save/reload.',release_test='Construct and sweep actor capsule; both directions at normal walk; no jumps or unowned mount. A proposed straight chord is never approved navigation.')

source_coverage=[]
fit_by={r['id']:r for r in fits}
for src in read('material_acquisition'):
    valid=[]
    for nid in src['node_ids']:
        row=fit_by.get(nid)
        if row and row['status']=='consolidated_source':row=fit_by[row['replacement_id']]
        if row and row['status'] in ['surface_fit','water_fit']:valid.append(row['id'])
    source_coverage.append(dict(id=src['id'],item=src['item'],fitted_node_ids=sorted(set(valid)),status='fitted_source' if valid else 'public_service_contract' if not src['node_ids'] else 'unresolved_source'))

# Source fingerprints and unchanged protection verification.
changed=[]
for row in manifest['regions']:
    if sha(GAME/'world_data/region_data'/row['file'])!=row['sha256']:changed.append(row['file'])
for row in manifest['water']:
    if sha(GAME/row['mesh'].removeprefix('res://'))!=row['sha256']:changed.append(row['mesh'])
assert not changed, 'Installed terrain changed during survey; re-export before fitting'
counts=dict(collections.Counter(r['status'] for r in fits));rcounts=dict(collections.Counter(r['status'] for r in routes))
result=dict(revision='terrain-fit-installed-2026-10-18-v1',generated_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),source_manifest_sha256=sha(SRC/'manifest.json'),authority='Design transform overrides for surface_fit, water_fit and engineered_floor_fit. Engineered floors require the stated structure to be built. Layered/preserved positions are retained reference elevations, not verified floors. Consolidated resources spawn only at replacement IDs, never twice.',coordinate_system='Godot world X/Z, metres, Y=sea-level elevation minus 60. Installed .res heights already have the offset; do not subtract it again.',limits='1m installed terrain and holes; installed water mesh rasterized at 4m. Does not inspect building/tree/island collision, actor capsules, actual navmesh, camera reveal or gameplay travel time. No game assets or terrain changed.',records=fits,routes=routes,envelopes=envelopes,material_source_coverage=source_coverage,counts=counts,route_counts=rcounts,installed_terrain_unchanged=True,installed_water_unchanged=True)
save(DATA/'terrain_fit.json',result)
save(OUT/'summary.json',{k:v for k,v in result.items() if k not in ['records','routes']})
print(json.dumps(dict(records=len(fits),counts=counts,routes=len(routes),route_counts=rcounts)),flush=True)
