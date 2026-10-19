"""Terrain-led authoring proposals, separate from installed/game source catalogs.

The old square survey remains provenance, never a density quota or a layout rule.
No game files, accepted locations or original resource records are modified.
"""
from pathlib import Path
from collections import defaultdict, Counter
import hashlib, json
import numpy as np
from PIL import Image, ImageDraw
from scipy import ndimage

GAME=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3/data/world8k')
RULES={
 'Fishing':([0,1,2,18],0,'Shore-accessible water pockets follow actual river bends, pools and lake edges.'),
 'Mining':([8,9,15,17],1.6,'Mineral clusters follow mapped exposed rock, scree and highland geology.'),
 'Woodcutting':([5,6,7,14],.85,'Unequal groves follow mapped woodland outside protected inhabited canopy.'),
 'Foraging':([4,5,6,12,13,14],.75,'Patches favor living ground, woodland edges and wet margins.'),
 'Hunting':([5,6,7,12,14,16,17],.8,'Uneven habitat pockets follow shelter, clearings and nearby water; public lanes stay clear.'),
 'Relic Recovery':([10,11,15],.7,'Recovery candidates stay on mapped work/ruin ground; permission and actual site history still govern.'),
}

def build_layout(root,raw,borders):
    data=root/'data'
    biome_path=GAME/'maps/biome_8k_2048.png'
    height_path=GAME/'maps/height_8k_2048_4cm.png'
    biome=np.asarray(Image.open(biome_path)).astype(np.uint8)
    height=np.asarray(Image.open(height_path)).astype(np.float32)*.04
    size=biome.shape[0]
    assert biome.shape==(2048,2048) and height.shape==biome.shape
    gy,gx=np.gradient(height,4.)
    slope=np.hypot(gx,gy)
    water=np.isin(biome,[0,1,2,18])
    to_land=ndimage.distance_transform_edt(water).astype(np.float32)*4
    to_water=ndimage.distance_transform_edt(~water).astype(np.float32)*4
    wood=np.isin(biome,[5,6,7,14])
    inside_wood=ndimage.distance_transform_edt(wood).astype(np.float32)*4
    legend=json.loads((GAME/'biome_legend_8k.json').read_text(encoding='utf-8-sig'))
    biome_names={b['id']:b['key']for b in legend['biomes']}
    def px(points):return [((x+4096)/4,(z+4096)/4)for x,z in points]
    blocked=Image.new('1',(size,size));draw=ImageDraw.Draw(blocked)
    for e in raw['settlement_extents']:
        points=px(e['polygon_xz']);draw.polygon(points,fill=1)
        draw.line(points+[points[0]],fill=1,width=16)
    settlement_blocked=np.asarray(blocked,dtype=bool)
    # An underwater city's broad planning envelope does not close the entire
    # surface lake to fish and water animals. Protected actual lanes still apply.
    blocked=Image.new('1',(size,size));draw=ImageDraw.Draw(blocked)
    for p in raw['protected_design_zones']:
        if p.get('polygon_xz'):draw.polygon(px(p['polygon_xz']),fill=1)
        elif p.get('radius'):
            x=(p['x']+4096)/4;z=(p['z']+4096)/4;r=p['radius']/4
            draw.ellipse((x-r,z-r,x+r,z+r),fill=1)
    for road in raw['existing_roads']:
        draw.line(px([(p[0],p[2])for p in road['points']]),fill=1,width=max(5,round((road['width_m']+20)/4)))
    for site in raw['opening_build_sites']:
        if site.get('x') is not None:
            x=(site['x']+4096)/4;z=(site['z']+4096)/4
            draw.ellipse((x-12,z-12,x+12,z+12),fill=1)
    for p in raw['placements']:
        if p['id'].startswith('W') and p['id'][1:].isdigit():
            x=(p['x']+4096)/4;z=(p['z']+4096)/4
            draw.ellipse((x-28,z-28,x+28,z+28),fill=1)
    water_clear=~np.asarray(blocked,dtype=bool)
    clear=water_clear&~settlement_blocked
    region_masks={}
    for rid,poly in borders.items():
        image=Image.new('1',(size,size));ImageDraw.Draw(image).polygon(px(poly),fill=1)
        region_masks[rid]=np.asarray(image,dtype=bool)
    rng=np.random.default_rng(2026101802)
    # Correlated density changes continuously across survey-cell boundaries.
    field=ndimage.zoom(rng.random((128,128),dtype=np.float32),16,order=1)
    field=ndimage.gaussian_filter(field,10)
    field=.2+(field-field.min())/(field.max()-field.min())*1.8
    eligible={};weights={}
    for skill,(ids,max_slope,_)in RULES.items():
        mask=np.isin(biome,ids)&clear
        if max_slope:mask &= slope<=max_slope
        weight=field.copy()
        if skill=='Fishing':
            mask=np.isin(biome,ids)&water_clear
            mask &= (to_land>=4)&(to_land<=28)
            weight *= .6+np.exp(-((to_land-12)/12)**2)
        elif skill=='Mining':weight *= .5+np.clip(slope,0,1)*1.7
        elif skill=='Woodcutting':weight *= .5+np.minimum(inside_wood,200)/100
        elif skill=='Foraging':weight *= .6+np.exp(-to_water/100)+np.exp(-inside_wood/60)
        elif skill=='Hunting':weight *= .8+np.exp(-to_water/220)
        eligible[skill]=mask;weights[skill]=weight
    cells={c['id']:c for c in raw['surface_coverage']}
    groups=defaultdict(list)
    for p in raw['resource_patches']:groups[(cells[p['cell']]['region'],p['skill'])].append(p)
    proposals=[];clusters=[];unresolved=[];used_positions=defaultdict(list)
    def choose_group(records,rid,skill,mask,weight,kind):
        family=records[0].get('creature','')
        rng_local=np.random.default_rng(int(hashlib.sha256((rid+skill+kind+family).encode()).hexdigest()[:12],16))
        ys,xs=np.nonzero(mask&region_masks[rid]);pool=np.column_stack((xs,ys)).astype(np.float32)*4-4096+2
        if not len(pool):
            unresolved.extend(dict(id=p['id'],reason='No eligible terrain after regional/exclusion filters')for p in records)
            return
        probability=weight[ys,xs].astype(np.float64);probability/=probability.sum()
        shuffled=list(records);rng_local.shuffle(shuffled)
        pending=len(shuffled);cluster_no=0
        minimum=95 if skill=='Hunting' or kind=='habitat' else 35
        used=used_positions[(rid,skill,kind,family)]
        while pending:
            cluster_no+=1
            n=min(pending,int(rng_local.integers(2,8)))
            root_index=int(rng_local.choice(len(pool),p=probability));centre=pool[root_index]
            if used:
                # Unequal cluster gaps; do not anchor any root to a cell corner.
                for _ in range(15):
                    if min(np.sum((centre-v)**2)for v in used)>180**2:break
                    root_index=int(rng_local.choice(len(pool),p=probability));centre=pool[root_index]
            radius=float(rng_local.uniform(100,310) if kind=='resource' else rng_local.uniform(180,430))
            distance=np.sum((pool-centre)**2,axis=1)
            nearby=np.flatnonzero(distance<radius**2)
            local_prob=probability[nearby]*np.exp(-distance[nearby]/(.55*radius)**2)
            cid=f'NAT_{rid}_{skill.upper().replace(" ","_")}_{kind}_{family}_{cluster_no:02}'
            assigned=[]
            for _ in range(n):
                valid=np.ones(len(nearby),dtype=bool)
                for point in used:valid &= np.sum((pool[nearby]-point)**2,axis=1)>=minimum**2
                available=nearby[valid];pw=local_prob[valid]
                if not len(available):
                    valid=np.ones(len(pool),dtype=bool)
                    for point in used:valid &= np.sum((pool-point)**2,axis=1)>=minimum**2
                    available=np.flatnonzero(valid);pw=probability[available]
                if not len(available):
                    unresolved.append(dict(id=shuffled[pending-1]['id'],reason='Spacing cannot be satisfied on eligible terrain'))
                    pending-=1;continue
                index=int(rng_local.choice(available,p=pw/pw.sum()))
                point=pool[index]+rng_local.uniform(-1.5,1.5,2)
                source=shuffled[pending-1];pending-=1;used.append(point);assigned.append(source['id'])
                iy=int(ys[index]);ix=int(xs[index])
                proposals.append(dict(id=source['id'],kind=kind,region=rid,activity=skill,
                    x=round(float(point[0]),2),z=round(float(point[1]),2),biome=biome_names[int(biome[iy,ix])],
                    cluster=cid,source_cell=source['cell'],
                    old_anchor=[source.get('x',(cells[source['cell']]['x_min']+cells[source['cell']]['x_max'])/2),source.get('z',(cells[source['cell']]['z_min']+cells[source['cell']]['z_max'])/2)],
                    coarse_slope=round(float(slope[iy,ix]),3),
                    terrain_reason='Aquatic habitat follows mapped water. A water animal does not require every habitat anchor to be a fishing access point.'if kind=='habitat'and skill=='Fishing'else RULES[skill][2],
                    status='Revised terrain-led 2D design candidate. Final height, local access, collision and visual review remain open.'))
            clusters.append(dict(id=cid,region=rid,activity=skill,members=assigned))
    for (rid,skill),rows in sorted(groups.items()):
        choose_group(rows,rid,skill,eligible[skill],weights[skill],'resource')
    creatures={c['id']:c for c in raw['creatures']}
    habitat_groups=defaultdict(list)
    for h in raw['habitat_plan']:habitat_groups[(cells[h['cell']]['region'],h['creature'])].append(h)
    for (rid,creature),rows in sorted(habitat_groups.items()):
        role=creatures[creature]['role'].lower()
        skill='Fishing'if ('aquatic'in role or 'channel'in role or 'shallow'in role or creature=='CR025')else 'Hunting'
        mask=water&water_clear if skill=='Fishing'else eligible[skill]
        choose_group(rows,rid,skill,mask,weights[skill],'habitat')
    ids={p['id']for p in proposals}
    checks=[]
    def check(v,label):
        assert v,label
        checks.append(label)
    check(len(ids)==len(proposals),'Revised candidate IDs are unique')
    for p in proposals:
        ix=int((p['x']+4096)/4);iy=int((p['z']+4096)/4)
        mask=water&water_clear if p['kind']=='habitat'and p['activity']=='Fishing'else eligible[p['activity']]
        check(bool(mask[iy,ix] and region_masks[p['region']][iy,ix]),'Biome, exclusion and regional fit: '+p['id'])
    counts=Counter(p['kind']for p in proposals)
    # Quantify the exact old artifact instead of merely declaring an organic look.
    old=raw['resource_patches'];new=[p for p in proposals if p['kind']=='resource']
    def alignment(rows,key):return max(Counter(round(p[key],2)for p in rows).values())
    metrics=dict(original_axis_max={k:alignment(old,k)for k in ['x','z']},
                 revised_axis_max={k:alignment(new,k)for k in ['x','z']},
                 resource_candidates=counts['resource'],habitat_candidates=counts['habitat'],
                 clusters=len(clusters),unresolved=unresolved,
                 source_grid_quotas_used=False,game_runtime='Not run; this is an author-map revision only')
    inputs=[root/'data'/f'{n}.json'for n in ['resource_patches','habitat_plan','surface_coverage','settlement_extents','existing_roads','protected_design_zones']]+[biome_path,height_path]
    manifest=[dict(path=str(p),sha256=hashlib.sha256(p.read_bytes()).hexdigest())for p in inputs]
    result=dict(date='2026-10-18',authority='Tyler: natural world, no straight rows or grid placement',
        method='Sample compatible actual biome pixels within proposed regional envelopes, prefilter slope and exclusions, then form uneven terrain-conditioned clusters across old survey boundaries. No per-square quota or cosmetic jitter of old anchors.',
        records=proposals,clusters=clusters,metrics=metrics,input_manifest=manifest,
        preserved='Original geography, city/site/quest anchors, terrain, installed islands and all original catalogs remain unchanged.',
        remaining='The atlas exposes revised proposals; slopes are coarse image gradients, not engine collision or reachable shore proof. Named nodes, local paths, safe graves and actor placement still need their own terrain fitting.')
    (data/'natural_wilderness_layout.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
    (data/'natural_wilderness_layout_checks.json').write_text(json.dumps(dict(checks_passed=len(checks),metrics=metrics,input_manifest=manifest),indent=2),encoding='utf-8')
    return result
