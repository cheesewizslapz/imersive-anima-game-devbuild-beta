"""Replace rejected circular settlement sketches with distinct terrain-led plans."""
from pathlib import Path
import csv, hashlib, json, math, shutil
from PIL import Image, ImageDraw, ImageFont

R=Path(__file__).parent;D=R/'data';G=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    keys=list(dict.fromkeys(k for row in rows for k in row))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in row.items()} for row in rows)
snapshot=json.loads((G/'tools/island_planner/scene.json').read_text(encoding='utf-8'))['grid'];N=snapshot['size']
def height(x,z):
    ix=min(N-1,max(0,round((x+4096)/8192*(N-1))));iz=min(N-1,max(0,round((z+4096)/8192*(N-1))))
    return snapshot['heights'][iz*N+ix]

# Ordered service positions are authored per place. They are not points on a
# circle, an identical grid, or a scaled version of a shared town template.
# Extents describe inhabited fabric and landscape between buildings, not walls.
plans={
 'SET01':dict(form='Roadside ford town with offset garden lanes',size=[700,600],points=[[-210,-70],[-60,-35],[55,55],[170,-130],[-130,80],[210,130],[-250,145],[100,220],[-300,-190]],streets=[[[-340,-160],[-190,-95],[-40,-35],[130,65],[290,170]],[[-210,190],[-135,90],[-40,-35],[110,-165]],[[80,220],[135,65],[245,-40]]],districts=[('Road and trading frontage',[-130,0],[390,160]),('Workshop yards',[180,-115],[240,210]),('Garden homes',[-220,-160],[250,240]),('Waterside homes',[160,170],[280,220])],look='Maintained timber and stone, giant trees between uneven plots, covered stalls, kitchens and gardens. Branch streets follow the ford and dry ground.'),
 'SET02':dict(form='Long depot road with separate refuge and work yards',size=[650,560],points=[[-200,-110],[-50,-70],[80,-160],[190,-80],[230,120],[-170,170]],streets=[[[-310,-150],[-150,-95],[10,-65],[200,-40],[310,65]],[[-170,170],[-110,30],[-50,-70]],[[230,170],[215,80],[200,-40]]],districts=[('Road stores',[-100,-100],[420,150]),('Crew shelter',[-170,145],[220,170]),('Secured work yard',[200,95],[240,250])],look='A practical route stop grown in stages. Lower refuge passages stay distinct from the occupied surface yard.'),
 'SET03':dict(form='Four uneven city quarters around working roads and water',size=[1400,1150],points=[[-420,-180],[-90,-280],[130,20],[360,190],[-200,210],[310,-170],[480,-50],[-350,40],[50,-100],[-80,90],[-470,250],[170,-360],[50,300],[-500,-330],[390,340]],streets=[[[-630,-400],[-420,-200],[-200,-100],[20,-80],[260,70],[540,190]],[[-470,300],[-340,60],[-200,-100],[-100,-320]],[[100,470],[60,300],[20,-80],[170,-390]],[[260,70],[350,-150],[530,-250]]],districts=[('Guild and civic quarter',[-330,-200],[540,380]),('Working waterfront',[-240,190],[520,400]),('Market streets',[300,140],[600,440]),('Homes and gardens',[320,-270],[450,350]),('Arrival and service yards',[-480,-340],[300,250])],look='A busy regional city with several useful streets, bankside activity, roofed courts and ordinary homes. The central hub is larger than a collection of counters.'),
 'SET04':dict(form='Layered lake settlement with a surface approach and branching submerged galleries',size=[1000,850],points=[[-220,-150],[-120,45],[85,-60],[240,25],[10,100],[-230,230],[110,270],[310,215],[-340,70]],streets=[[[-350,-180],[-210,-130],[-40,-50],[80,80],[260,200]],[[-290,230],[-120,130],[10,100],[240,25]],[[-340,70],[-180,40],[-40,-50],[80,-170]]],districts=[('Visitor arrival',[-200,-135],[320,230]),('Submerged households',[-180,140],[410,410]),('Wet work and stores',[190,100],[350,390]),('Gardens and performance',[90,315],[390,180])],look='Gungan-inspired sheltered underwater chambers, homes and swimming lanes at different depths. Organic enclosures vary in size; the whole city is not arranged around one bubble.'),
 'SET05':dict(form='Old ground streets branching into inhabited tree levels',size=[1300,1100],points=[[470,90],[250,150],[30,50],[-240,-40],[-115,220],[-320,180],[100,-260],[330,-110],[-340,-180]],streets=[[[570,150],[350,120],[120,65],[-80,45],[-340,-80]],[[250,150],[100,240],[-120,220],[-320,180]],[[120,65],[100,-170],[-100,-240],[-340,-180]]],districts=[('Old ground courtyards',[270,130],[540,320]),('Records and testimony',[-210,170],[440,360]),('Root markets',[230,-160],[420,340]),('Branch households',[-270,-170],[430,360])],look='Ancient masonry in irregular courtyards, later roots and branch houses above, and public lifts joining actual inhabited levels. Preserve the finished World Tree and its supports.'),
 'SET06':dict(form='Asymmetric three-level cavern with service wings',size=[650,550],points=[[-220,-100],[-70,-150],[-170,80],[55,-90],[145,30],[205,165],[5,160],[270,-80]],streets=[[[-280,-110],[-120,-120],[45,-90],[190,-20],[275,95]],[[-170,80],[-65,80],[5,160],[205,165]]],districts=[('Upper reception',[-150,-100],[320,160]),('Cradle overlook',[100,0],[260,220]),('Lower regulation',[120,155],[300,220])],look='Large void-glass service spaces and connected levels around Mother, with side workshops and controlled exits. This is a working lair, not a miniature surface town.'),
 'SET07':dict(form='Mountain gate leading to long interior avenues and lower lifts',size=[1550,1050],points=[[-570,20],[-250,-90],[-30,150],[300,80],[140,-280],[520,-80],[330,360],[-320,300]],streets=[[[-710,10],[-510,5],[-250,-90],[0,-20],[260,80],[590,-80]],[[0,-20],[140,-280],[350,-350]],[[-320,300],[-110,200],[40,160],[330,360]]],districts=[('Gate and reception',[-520,0],[400,320]),('Great work avenues',[-40,80],[620,400]),('Upper records',[210,-280],[440,280]),('Lower households',[80,340],[760,240])],look='A substantial dwarven interior with inhabited side galleries, deep work floors and a genuine monumental gate. Fit the authored interior behind the existing landmark.'),
 'SET08':dict(form='Mountain homeland with upper ridge homes and sheltered valley-side terraces',size=[650,2000],points=[[180,1180],[-100,810],[40,-50],[-40,90],[-90,-240],[110,-150],[140,1200]],streets=[[[160,1640],[140,1200],[-20,1030],[-170,720],[-170,310],[-40,90],[40,-50],[110,-150]],[[-90,-240],[40,-50],[-40,90],[-170,310]]],districts=[('Upper ridge households',[-20,-160],[450,300]),('Sheltered craft terraces',[-40,90],[340,300]),('Lower refuge neighbourhoods',[70,1110],[400,360])],look='Dragonite homes follow the user-selected western mountain range. Protected upper terraces, recessed workshops, public switchbacks and lower refuge neighbourhoods face the dragon valley without occupying its encounter space. Anima ancestry is not friendship with the chaos-bound dragon.'),
 'SET09':dict(form='Tepui city with wind-sheltered courts and outer supply streets',size=[1250,1100],points=[[-360,40],[-110,-220],[190,-150],[380,80],[170,270],[-130,210],[-440,310],[420,-260]],streets=[[[-540,350],[-360,40],[-110,-220],[170,-150],[420,-260]],[[-360,40],[-130,210],[170,270],[380,80]]],districts=[('Hold and commitments',[-140,-130],[540,350]),('Refuge and homes',[10,220],[680,300]),('Workshop and reserves',[340,70],[380,470]),('Supply approach',[-420,260],[260,280])],look='A sizable inhabited fire-country city shaped by shelter, work and tepui access, with covered lanes and safe public routes.'),
 'SET10':dict(form='City of Gods spanning river, ridges and the northern skyline',size=[1900,1700],points=[[250,850],[90,610],[0,390],[-80,10],[-170,360],[320,300],[420,-130],[-240,-340],[-370,190]],streets=[[[250,850],[110,660],[40,460],[0,250],[-80,10],[-150,-220],[-240,-470]],[[40,460],[-230,360],[-370,190],[-440,-70]],[[-80,10],[180,-70],[420,-130],[550,-360]]],districts=[('Riverward arrival',[130,720],[650,340]),('Public city and craft',[100,430],[750,420]),('Council and records',[-80,60],[700,400]),('Cliff households',[-420,80],[420,700]),('Flight terraces',[440,-120],[400,520]),('High gardens',[-250,-330],[550,300]),('Northern palace crown',[-70,-500],[640,260])],look='One of the most detailed and magical capitals: pale stone, luminous inlay, controlled gold and crystal reflections, gardens and elegant bridges. Rich shine without eye-searing bloom.'),
 'SET11':dict(form='Coalition camp with offset work lanes and separated care areas',size=[760,630],points=[[-250,-80],[-100,-140],[100,-80],[-140,130],[90,190],[260,40],[260,-210],[-320,210]],streets=[[[-370,-100],[-180,-100],[30,-60],[250,20],[340,100]],[[-320,210],[-140,130],[90,190],[260,40]],[[30,-60],[160,-180],[260,-210]]],districts=[('Arrival and dispatch',[-170,-90],[430,180]),('Shared care and rest',[-60,170],[490,250]),('Tools and rehearsal',[260,-110],[260,400])],look='Practical temporary lanes and sheltered work, with medical and rest spaces away from machinery and carrier access.'),
 'SET12':dict(form='Western ridge-side shore town and a second underwater city',size=[820,720],points=[[-210,-150],[-70,-60],[130,-130],[200,80],[20,200],[-190,150],[270,220],[-310,40]],streets=[[[-310,-190],[-170,-130],[-70,-60],[130,-130]],[[130,-130],[200,80],[20,200],[-190,150]],[[20,200],[140,220],[270,220]]],districts=[('Shore landing and homes',[-130,-120],[420,240]),('Submerged civic chambers',[110,100],[410,380]),('Underwater gardens',[-190,170],[340,300])],look='Additional Fish-folk community west of Asgard\'s ridge, with a shore village above and a luminous Gungan-inspired submerged city below. Stillwater remains its own homeland.')
}

places=load('placements');pm={p['id']:p for p in places}
town=dict(id='P13',name='Neravel concealed lake city',x=-3520,z=-3320,y=-35,role='Second submerged Fish-folk city in the northern lake selected in the user screenshot, west of Asgard; not on the previous land candidate.',level=[65,90],kind='story service',region='R10',authority='User screenshot selects the lake; exact depth and internal transform are designer candidates',collision_verified=False)
places=[p for p in places if p['id']!='P13']+[town];pm['P13']=town;save('placements',places)
for pid,name,x,z,y,region,role in [
 ('P14','Stillwater concealed lake city',-3500,1280,-35,'R04','First submerged city in the user-selected lake south of the western hold; existing regional source anchor is retained only as provenance.'),
 ('P15','Stillwater stilt town',-3160,1440,3,'R04','Visible stilt town and visitor reception above the eastern part of the lake; shore connection requires blockout.'),
 ('P16','Neravel stilt town',-3040,-3260,3,'R10','Visible ridge-side stilt settlement and concealed visitor descent into the northern lake city.')]:
    row=dict(id=pid,name=name,x=x,y=y,z=z,region=region,role=role,level=[45,51] if region=='R04' else [65,90],kind='story service',authority='Screenshot-selected waterbody; design position and water-relative Y, not verified water level or depth',collision_verified=False)
    places=[p for p in places if p['id']!=pid]+[row];pm[pid]=row
pm['P05'].update(x=-3160,y=3,z=1440,name='Stillwater stilt-town visitor landing',authority='Superseded surface-landing candidate moved to screenshot-selected lake; water-relative design Y',collision_verified=False)
pm['D05'].update(x=-3420,y=-45,z=1430,authority='Drowned Causeway entrance relocated with the inhabited lake; authored underwater interior depth is unverified',collision_verified=False)
save('placements',places)
ridge=dict(id='P17',name='Dragonite upper ridge homes',x=-3720,y=height(-3720,-1460),z=-1460,region='R08',role='Main Dragonite settlement on the screenshot-selected range, replacing the compact lake-side hold candidate; descend by sheltered public routes to lower refuge terraces.',level=[70,89],kind='story service',authority='User selected the whole mountain range; exact terraces and safe corridors are blockout candidates',collision_verified=False)
places=[p for p in places if p['id']!='P17']+[ridge];pm['P17']=ridge
pm['P07'].update(x=-3580,y=height(-3580,-260),z=-260,name='Dragonite lower refuge terraces',authority='User ridge-and-valley homeland revision; dry-ground and safety fit unverified',collision_verified=False)
pm['R08'].update(name='Western Dragonite regional source reference',role='Retained original region landmark, not the current inhabited city pin. P17 and P07 govern the ridge settlement.')
save('placements',places)
settlements=[s for s in load('settlements') if s['id']!='SET12']
settlements.append(dict(id='SET12',name='Neravel shore and submerged city',anchor='P13',layer='surface village and new submerged interiors',vertical_offset=0,functions=['Public shore landing','Shore household street','Visitor descent lock','Wet cargo gallery','Submerged civic hall','Underwater households','Living gardens','Visitor refuge'],purpose=plans['SET12']['look']))
save('settlements',settlements)
next(s for s in settlements if s['id']=='SET04').update(anchor='P14',name='Stillwater stilt town and hidden lake city',layer='visible stilt town and concealed submerged chambers',vertical_offset=0)
next(s for s in settlements if s['id']=='SET12').update(name='Neravel stilt town and hidden lake city',layer='visible stilt town and concealed submerged chambers')
next(s for s in settlements if s['id']=='SET08').update(anchor='P17',name='Dragonite ridge homes and valley refuges',layer='sheltered upper ridges and lower valley-side terraces')
plans['SET04']['points']=[[340,150],[-120,45],[85,-60],[240,25],[10,100],[-230,230],[110,270],[310,215],[-340,70]]
plans['SET08']['points'][4]=[50,-160]
plans['SET08']['streets'][1][0]=[50,-160]
plans['SET08']['districts'][0]=('Upper ridge households',[70,-160],[300,230])
plans['SET08']['districts'][1]=('Sheltered craft terraces',[-120,70],[180,160])
plans['SET12']['points']=[[480,60],[410,100],[340,50],[180,120],[130,-130],[60,-290],[150,320],[70,200]]
plans['SET12']['streets']=[[[480,60],[410,100],[340,50],[180,120]],[[180,120],[130,-130],[60,-290]],[[180,120],[70,200],[150,320]]]
plans['SET12']['districts']=[('Stilt-town visitor approach',[450,90],[300,220]),('Concealed civic galleries',[160,-150],[330,450]),('Households and living gardens',[150,270],[420,330])]
plans['SET04']['look']='Visible inhabited stilt town above a much larger concealed Fish-folk city. Branching living chambers, household galleries, wet routes and sheltered visitor passages form a vast local network; reveal its scale through trusted access.'
plans['SET12']['look']='A second stilt settlement above the northern lake city west of Asgard. Its hidden civic chambers and household galleries are a distinct inhabited network, not an unverified tunnel connecting distant lakes.'
blocks=load('settlement_blocks');blocks=[b for b in blocks if b['settlement']!='SET12']
for i,name in enumerate(settlements[-1]['functions'],1):
    blocks.append(dict(id=f'SET12_BLOCK{i:02}',settlement='SET12',name=name,anchor='P13',x=town['x'],y=town['y'],z=town['z'],size_m=[24,12,20],layer=settlements[-1]['layer'],source_placeholder=None,authority='Designer blockout candidate',clearance='Fit real shore/depth, safe public entry and return before constructing.',interior='Useful work, an ordinary-life space and a visible return route.',purpose=plans['SET12']['look']))

districts=[];streets=[];extents=[]
palette=['#d4a36c','#c4b185','#e8c481','#65c9d7','#9fcb89','#aab4e0','#c4a49d','#d29fc2','#e5a46d','#f5d36d','#a6bfa4','#65c9d7']
def irregular_rect(cx,cz,w,h):
    return [[cx-w*.50,cz-h*.27],[cx-w*.30,cz-h*.50],[cx+w*.27,cz-h*.44],[cx+w*.50,cz-h*.10],[cx+w*.39,cz+h*.36],[cx+w*.08,cz+h*.50],[cx-w*.38,cz+h*.36]]
asgard_boundary=[[-2820,-4096],[-1120,-4096],[-1180,-3820],[-1280,-3560],[-1180,-3320],[-1280,-3050],[-1450,-2830],[-1640,-2550],[-1940,-2480],[-2200,-2510],[-2450,-2535],[-2710,-2450],[-2870,-2600],[-2770,-2890],[-2850,-3170],[-2730,-3460],[-2860,-3760]]
outlines={
 'SET01':[[-360,-240],[-90,-240],[140,-190],[280,-240],[330,-120],[260,30],[330,200],[190,310],[-100,270],[-330,230],[-300,0]],
 'SET02':[[-325,-220],[50,-200],[280,-140],[325,60],[280,250],[100,200],[10,70],[-230,250],[-310,140]],
 'SET03':[[-680,-430],[-350,-570],[-110,-400],[100,-540],[520,-400],[690,-60],[580,180],[650,460],[240,550],[-100,490],[-320,610],[-620,360],[-580,20]],
 'SET04':[[-470,-270],[-160,-310],[60,-220],[410,-130],[450,170],[280,390],[-10,430],[-140,330],[-380,390],[-500,70]],
 'SET05':[[630,240],[310,370],[40,310],[-210,440],[-490,300],[-570,50],[-480,-320],[-180,-420],[140,-310],[450,-300],[570,-80]],
 'SET06':[[-320,-190],[-80,-250],[80,-190],[300,-170],[330,80],[250,260],[-10,250],[-80,160],[-290,180]],
 'SET07':[[-750,-140],[-400,-240],[-110,-180],[220,-450],[600,-380],[710,-120],[590,170],[520,450],[170,520],[-150,400],[-440,490],[-680,270]],
 'SET08':[[-230,-330],[200,-330],[260,-10],[-30,110],[-130,230],[-150,660],[-40,870],[250,960],[410,1160],[380,1510],[60,1670],[-180,1430],[-270,1030],[-300,480],[-280,10]],
 'SET09':[[-580,390],[-530,110],[-350,-160],[-210,-400],[60,-390],[230,-290],[500,-440],[590,-120],[480,110],[350,420],[40,480],[-230,350]],
 'SET11':[[-380,-210],[-110,-260],[160,-180],[360,-280],[400,-20],[330,220],[160,300],[-90,250],[-380,310]],
 'SET12':[[-160,-440],[140,-440],[190,-240],[230,-120],[460,20],[550,60],[520,170],[460,200],[380,410],[160,520],[-90,440],[0,240],[-60,-40],[-80,-220]]
}
for si,s in enumerate(settlements):
    plan=plans[s['id']];root=pm[s['anchor']];sx,sz=root['x'],root['z']
    shape=asgard_boundary if s['id']=='SET10' else [[sx+x,sz+z] for x,z in outlines[s['id']]]
    extents.append(dict(id='EXTENT_'+s['id'],settlement=s['id'],name=s['name'],form=plan['form'],polygon_xz=[[round(x,1),round(z,1)] for x,z in shape],colour=palette[si],look=plan['look'],boundary_status='North edge and river/ridge intent approved; exact west ridge trace is an interpretation to review on the overlay.' if s['id']=='SET10' else 'Authoring candidate fitted around the existing anchor; not a surveyed occupied boundary.',contains='Districts, streets, household fabric, public work, gardens and terrain gaps; not a wall or one giant building.',geometry_verified=False))
    s['layout_reference']='46-Settlement-Scale-and-Asgard-Revision.md';s['form']=plan['form'];s['purpose']=plan['look']
    sb=sorted([b for b in blocks if b['settlement']==s['id']],key=lambda b:b['id'])
    assert len(sb)==len(plan['points']),s['id']
    for b,(dx,dz) in zip(sb,plan['points']):
        b['anchor']=s['anchor']
        b['previous_candidate']={k:b[k] for k in ['x','y','z']}
        b['x']=round(sx+dx,2);b['z']=round(sz+dz,2)
        if s['id']=='SET04' and sb.index(b)==0:b['y']=3
        elif s['id'] in ['SET04','SET06','SET07']:
            b['y']=round(root['y']+s['vertical_offset']-10*(sb.index(b)%3),2)
        elif s['id']=='SET05':
            b['y']=round(root['y']+(50 if 'lift' in b['name'].lower() or 'market' in b['name'].lower() else 0),2)
        elif s['id']=='SET12':
            b['y']=3 if sb.index(b)<2 else round(root['y']-8*(sb.index(b)%3),2)
        else:b['y']=round(height(b['x'],b['z']),2)
        large=any(t in b['name'].lower() for t in ['hall','market','court','forge','cradle','archive'])
        b['size_m']=[90,40,75] if large and s['id'] in ['SET07','SET10'] else [45,20,36] if large else [18,10,15]
        b['authority']='Revised after user rejected small circular settlement plans; explicit street/district candidate.'
        b['layout_rule']=plan['form'];b['purpose']=plan['look'];b['geometry_verified']=False
        b['clearance']='Fit slope, water, foundations and accessible doors in engine. These locations supersede the rejected ring; they do not certify terrain or bathymetry.'
    for i,line in enumerate(plan['streets'],1):
        streets.append(dict(id=f'{s["id"]}_STREET{i:02}',settlement=s['id'],points_xz=[[sx+x,sz+z] for x,z in line],purpose='A distinct public circulation route joining the settlement\'s districts; fit to contour, bridge, lift or gallery at blockout.',surface_layer=s['layer'],walkability_verified=False))
    for i,(name,(dx,dz),(w,h)) in enumerate(plan['districts'],1):
        districts.append(dict(id=f'{s["id"]}_DISTRICT{i:02}',settlement=s['id'],name=name,centre_xz=[sx+dx,sz+dz],polygon_xz=irregular_rect(sx+dx,sz+dz,w,h),purpose='Inhabited neighbourhood, not a solitary service counter. Include several connected blocks, doors, work, storage, domestic details and quiet public space.',population='A mixture of residents, workers and visitors suited to the district. NPC density and building counts follow measured performance, not one identical prefab copied at every pin.',footprint_verified=False))
save('settlement_blocks',blocks);save('settlements',settlements)
save('settlement_extents',extents);save('settlement_streets',streets);save('settlement_districts',districts)

policy=[
 dict(id='CITY_RULE_SCALE',rule='Each settlement has its own scale and inhabited fabric. Major capitals span districts; ordinary towns follow roads, water and work. No universal 44/64 metre ring.'),
 dict(id='CITY_RULE_ASGARD',rule='Asgard is the grand magical City of Gods. Extend from the river below W09 to the north map edge and west to the second ridge. Keep existing Asgard story arrival, level window, anchor and history; the boundary trace is a draft interpretation of the spoken landmarks.'),
 dict(id='CITY_RULE_SHINE',rule='Use rich material detail, pale stone, gold and crystal accents, controlled specular reflection and restrained magical light. Avoid clipped whites, full-screen glare and bloom that hides architecture.'),
 dict(id='CITY_RULE_FISH',rule='Add a Fish-folk shore town and a second underwater city beyond Asgard\'s western ridge. Keep Stillwater. Public dry access and supported return routes serve all races; exact depth is a new authored interior proposal.'),
 dict(id='CITY_RULE_LORE',rule='Asgard is tied to Salarn and his people. This review does not decide the previously open details of the Asgardian ancestral world or make every citizen literally a god.'),
 dict(id='CITY_RULE_HAZARDS',rule='W09 remains a wilderness-boss landmark and hazard territory. Keep public city streets and ordinary housing away from its attack/pursuit space; trace the southern city edge and wild reserve during blockout.'),
 dict(id='CITY_RULE_ACCESS',rule='Connect useful hubs within a large city, with public lifts, galleries, ferries or local transit appropriate to its culture. Personal flying, a mount or a profession cannot be the only main-story route.'),
 dict(id='CITY_RULE_OWNERSHIP',rule='These are design changes only. Preserve live geometry, installed island positions, current character and HUD. No implementation dispatch is implied.')
]
save('settlement_revision_rules',policy)
protected=load('protected_design_zones')
for row in protected:
    if row['id']=='PROTECT_ELF':
        row['shape']='candidate inhabited footprint';row['polygon_xz']=next(e['polygon_xz'] for e in extents if e['settlement']=='SET05');row.pop('radius',None)
        row['rule']='Protect surveyed inhabited ground and vertical city volumes and public routes. This asymmetric planning footprint replaces the old city circle; final tree geometry governs the actual policy.'
save('protected_design_zones',protected)

ref=R/'references/existing-world-terrain.jpg';shutil.copy2(G/'data/map/hub_map_8k.jpg',ref)
manifest=load('map_source_manifest');src=G/'data/map/hub_map_8k.jpg'
if not any(m['path']==str(src) for m in manifest):manifest.append(dict(path=str(src),sha256=hashlib.sha256(src.read_bytes()).hexdigest()))
save('map_source_manifest',manifest)

# A visual overlay on the actual terrain image. Streets are proposed local
# connections; existing inter-city roads remain visibly separate.
im=Image.open(ref).convert('RGBA').resize((1800,1800));layer=Image.new('RGBA',im.size);draw=ImageDraw.Draw(layer)
try:font=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',19);titlefont=ImageFont.truetype('C:/Windows/Fonts/segoeuib.ttf',25);small=ImageFont.truetype('C:/Windows/Fonts/segoeui.ttf',15)
except OSError:font=titlefont=small=ImageFont.load_default()
def xy(x,z):return ((x+4096)/8192*1800,(z+4096)/8192*1800)
def rgb(s):return tuple(int(s[i:i+2],16) for i in [1,3,5])
for road in load('existing_roads'):draw.line([xy(p[0],p[2]) for p in road['points']],fill=(240,232,205,115),width=2)
for e in extents:
    col=rgb(e['colour']);pts=[xy(x,z) for x,z in e['polygon_xz']]
    draw.polygon(pts,fill=col+(65,),outline=col+(235,),width=3)
for dist in districts:
    e=next(e for e in extents if e['settlement']==dist['settlement']);col=rgb(e['colour'])
    draw.polygon([xy(x,z) for x,z in dist['polygon_xz']],fill=col+(85,),outline=col+(140,),width=1)
for street in streets:draw.line([xy(x,z) for x,z in street['points_xz']],fill=(255,242,198,230),width=3)
for b in blocks:
    x,y=xy(b['x'],b['z']);rx=max(2,b['size_m'][0]/8192*900);ry=max(2,b['size_m'][2]/8192*900)
    draw.rectangle((x-rx,y-ry,x+rx,y+ry),fill=(245,233,205,235),outline=(35,32,40,240))
map_geometry=Image.alpha_composite(im,layer).convert('RGB')
# The mountain-range envelope includes wilderness, not continuous housing.
homeland=[[-3980,-1800],[-3520,-1800],[-3150,-1570],[-3160,-1250],[-3090,-820],[-3200,-450],[-3130,150],[-3350,260],[-3720,160],[-3970,-250],[-4020,-740],[-3980,-1250]]
draw.line([xy(x,z) for x,z in homeland+[homeland[0]]],fill=(233,193,224,190),width=2)
boss_pos=pm['P10'];bx,by=xy(boss_pos['x'],boss_pos['z']);draw.polygon([(bx,by-9),(bx-9,by+8),(bx+9,by+8)],fill=(236,134,114,255))
draw.text((bx+12,by-5),'Dragon valley - danger',font=small,fill='white',stroke_width=2,stroke_fill='#281a20')
ridge_layer=Image.alpha_composite(im,layer).convert('RGB')
ridge_crop=ridge_layer.crop((0,480,450,1100)).resize((900,1240));ridge_canvas=Image.new('RGB',(900,1380),'#101c26');ridge_canvas.paste(ridge_crop,(0,80));rd=ImageDraw.Draw(ridge_canvas);rd.text((20,20),'DRAGONITE RIDGES AND DRAGON VALLEY',font=titlefont,fill='white')
for pos,label in [((180,140),'Protected upper households'),((180,310),'Sheltered ridge work terraces'),((190,900),'Lower refuge neighbourhoods')]:rd.text(pos,label,font=font,fill='white',stroke_width=3,stroke_fill='#101c26')
rd.text((20,1330),'Housing and bypasses are proposals; dragon flight/attacks require safety tests.',font=small,fill='white');ridge_canvas.save(R/'Dragonite-Ridge-and-Valley-Review.png')
for s in settlements:
    p=pm[s['anchor']];x,y=xy(p['x'],p['z']);label='ASGARD - CITY OF GODS' if s['id']=='SET10' else s['name']
    if s['id']=='SET12':label='NERAVEL - SHORE + UNDERWATER'
    if s['id']=='SET04':label='STILLWATER - SURFACE + UNDERWATER'
    tx=x+10;ty=y-28
    if s['id']=='SET10':tx=x-115;ty=90
    if s['id']=='SET12':tx=35;ty=y+45
    if s['id']=='SET02':tx=1400;ty=y-70
    if s['id']=='SET06':tx=1400;ty=y+35;label='Sentinel cradle'
    tx=min(tx,1780-draw.textbbox((0,0),label,font=font)[2]);tx=max(20,tx)
    draw.text((tx,ty),label,font=font,fill=(255,255,247,255),stroke_width=3,stroke_fill=(20,28,32,240))
boss=pm['W09'];x,y=xy(boss['x'],boss['z']);draw.polygon([(x,y-8),(x-7,y+6),(x+7,y+6)],fill=(224,165,214,255),outline=(15,20,28,255))
draw.text((x+10,y-5),'W09 - existing storm territory',font=small,fill=(255,235,255,255),stroke_width=2,stroke_fill=(20,20,30,255))
draw.rectangle((12,12,1510,68),fill=(14,22,30,235))
draw.text((25,20),'SETTLEMENT REVISION - DISTINCT STREETS, DISTRICTS AND VERTICAL CITIES',font=titlefont,fill='white')
draw.rectangle((12,1740,1788,1790),fill=(14,22,30,235));draw.text((25,1751),'Colour: inhabited extent  |  Light lines: local street proposals  |  Thin pale: existing roads  |  Exact terrain/ridge fit still to verify',font=font,fill='white')
combined=Image.alpha_composite(im,layer).convert('RGB');combined.save(R/'World-Settlement-Review.png');combined.save(R/'Map-Design-Overview.png')
# The northwestern close-up is the same image at full source scale, not an
# invented perspective. Include the entire specified river-to-edge extent.
close=map_geometry.crop((0,72,850,600)).resize((1700,1056));canvas=Image.new('RGB',(1700,1200),'#101c26');canvas.paste(close,(0,100));cd=ImageDraw.Draw(canvas);cd.text((24,22),'ASGARD AND THE NORTHERN FISH-FOLK LAKE',font=titlefont,fill='white')
cd.line([(190,640),(285,520),(330,350)],fill='#b8eff2',width=3)
for pos,label in [((650,130),'ASGARD - CITY OF GODS'),((28,650),'NERAVEL - HIDDEN LAKE NETWORK'),((440,300),'Stilt town / visitor descent')]:cd.text(pos,label,font=font,fill='white',stroke_width=3,stroke_fill='#101c26')
cd.text((24,1168),'Lake selected by user; ridge trace, galleries and depths remain blockout candidates.',font=font,fill='white');canvas.save(R/'Asgard-and-Western-Fishfolk-Review.png')
south=map_geometry.crop((0,910,600,1400)).resize((1200,980));canvas=Image.new('RGB',(1200,1100),'#101c26');canvas.paste(south,(0,80));sd=ImageDraw.Draw(canvas);sd.text((20,20),'STILLWATER - STILTS ABOVE, HIDDEN CITY BELOW',font=titlefont,fill='white')
sd.line([(490,692),(410,692)],fill='#b8eff2',width=3)
for pos,label in [((150,160),'Dragonite ridge homeland lies farther north'),((55,620),'Hidden city galleries'),((500,670),'Stilt town / visitor landing')]:sd.text(pos,label,font=font,fill='white',stroke_width=3,stroke_fill='#101c26')
canvas.save(R/'Stillwater-Lake-Review.png')

# Update the existing atlas data and background. Its later blockout controls
# will use these non-circular service positions and the additional settlement.
p=R/'Map-Design-Atlas.html';text=p.read_text(encoding='utf-8')
before,after=text.split('const D=',1);raw,tail=after.split(';const all=',1);data=json.loads(raw.replace('<\\/','</'))
data['placements']=places
text=before+'const D='+json.dumps(data,ensure_ascii=False).replace('</','<\\/')+';const all='+tail
text=text.replace('src="Map-Design-Overview.png"','src="World-Settlement-Review.png"').replace('The city protection circle is a design candidate.','City boundaries follow the revised inhabited footprint candidates.').replace('Existing world coordinates. Select a marker to inspect its role. These are design placements, not verified walking routes.','Revised settlement shapes on the existing world. Select a location or settlement below for its services. The old circular service arrangements are superseded; exact terrain and route fitting remains.')
p.write_text(text,encoding='utf-8')

doc='''# Settlement scale and Asgard revision

The user rejected the small circular arrangements across the settlements, not merely Asgard. This revision replaces the shared ring with a different street, district and inhabited-space plan for every settlement. The original story roles and service identities remain. A named service building is only one part of its surrounding neighbourhood.

Asgard is now a broad City of Gods extending from the river below the existing storm territory to the north map edge and west to the second ridge. Its exact western ridge trace on this overlay is an interpretation of the spoken landmarks for visual review. A new Fish-folk shore community, provisionally Neravel, and a second underwater city sit beyond that ridge. Stillwater remains the established southern homeland. Asgard's existing anchor, main visit at 74–79 and the elven flight unlock at 65 remain.

## Review the map

[Whole-world settlement revision](World-Settlement-Review.png), [Asgard and western Fish-folk close-up](Asgard-and-Western-Fishfolk-Review.png), and [the updated interactive atlas](Map-Design-Atlas.html).

The coloured areas are inhabited planning extents containing streets, homes, work, gardens and terrain gaps. They are not city walls or a promise of one building filling the shape. Pale local lines propose streets/galleries. Existing inter-city roads stay separate. Exact shoreline, slope, ridge, pass, collision and underwater depth remain terrain/blockout checks. No live game geometry is edited.

## Different settlement forms

'''
for s in settlements:
    plan=plans[s['id']]
    doc+='### '+s['name']+'\n\n'+plan['form']+'. '+plan['look']+'\n\n'
    doc+='Neighbourhoods: '+', '.join(d[0] for d in plan['districts'])+'.\n\n'
doc+='''## Asgard appearance and daily life

Asgard should be one of the most beautiful, detailed and magical places in the game. Use pale worked stone, controlled gold/crystal reflections, fine luminous inlay, elegant bridges, gardens and water. Keep architectural texture and colour visible; avoid clipped highlights or broad bloom that blinds the player. A ceremonial northern crown connects to civic streets, public craft and markets, cliff households, gardens and flight terraces. Ordinary homes, laundry, kitchens, deliveries, workshops and disagreement make the city inhabited rather than a collection of empty temples.

Preserve the historical bond between Salarn and his people. City of Gods is the user's identity and aesthetic direction; this change does not settle the previously open Asgardian homeworld or make every ordinary resident a god. The existing storm-creature territory stays a separate hazard pocket; public streets and homes must avoid its attack and pursuit space. Public lifts and local transport make the large city usable without mandatory personal flight.

## Fish-folk beyond the western ridge

Neravel is an additional community, with shore households and public landing above a branching submerged city. Vary the size and depth of living enclosures, civic rooms and gardens; use sheltered visitor routes alongside open-water movement. The lake and ridge relationship is a drawing-board proposal requiring exact shoreline and depth checks. The existing Stillwater arc is not moved or replaced, and this new community is not a new compulsory campaign gate.

## Research and adaptation

Blizzard's [Valdrakken city preview](https://news.blizzard.com/en-us/article/23837375/dragonflight-city-preview-valdrakken) describes a mountain city with distinct cultural/service areas, gardens, ordinary leisure and craft activity. The lesson used here is connected districts with daily life and a strong terrain relationship; our city boundaries, history and visual designs remain original.

The official [Gungan overview](https://www.starwars.com/news/much-to-learn-you-still-have-8-things-you-might-not-know-about-gungans) describes water-excluding living enclosures and naturally powered city infrastructure. It supplies the requested underwater visual reference. Our Fish-folk culture, Anima circulation, names and visitor rules remain their own design.

## Records and acceptance

[Settlement extents](data/settlement_extents.csv), [districts](data/settlement_districts.csv), [street proposals](data/settlement_streets.csv), [revised service building candidates](data/settlement_blocks.csv), and [governing rules](data/settlement_revision_rules.csv) retain the detail behind the overlay. The old small circular arrangement is superseded. Look for distinct route shapes and occupied neighbourhoods, not merely larger empty spacing between the same counters. Verify each candidate against slope, water, public access, sightlines, source assets and performance during blockout.
'''
(R/'46-Settlement-Scale-and-Asgard-Revision.md').write_text(doc,encoding='utf-8')
p=R/'28-Settlements-and-Service-Blockouts.md';t=p.read_text(encoding='utf-8');t=t.replace('Eleven settlement/workplace plans','Twelve settlement/workplace plans').replace('Other new spaces use explicit local arrangements around existing/proposed anchors and separate interior layers.','The previous small circular arrangements have been rejected. Chapter 46 replaces them with settlement-specific streets, districts and larger inhabited footprints around the existing anchors.');t+='\n## Settlement revision\n\nThe [whole-world settlement revision](46-Settlement-Scale-and-Asgard-Revision.md) governs positions and scale, including a broad Asgard and an additional western Fish-folk community. Earlier lists describe useful functions, not a circular layout or the total building count.\n';p.write_text(t,encoding='utf-8')
p=R/'05-World-and-Map-Placement.md';t=p.read_text(encoding='utf-8');t=t.replace('The root city protection is a proposed 420 metre circle until the inhabited footprint is surveyed; platforms outside it remain possible.','The elven city protection now follows the revised asymmetric inhabited footprint candidate and its vertical volumes; final survey still governs, and platforms outside inhabited protection remain possible.');t+='\n## Superseding settlement scale\n\nThe [settlement revision](46-Settlement-Scale-and-Asgard-Revision.md) replaces the rejected small circular service arrangements across the world. Current overview images show larger inhabited districts and distinct street plans.\n';p.write_text(t,encoding='utf-8')
print(f'Revised {len(settlements)} settlements, {len(blocks)} service positions, {len(districts)} districts and {len(streets)} street proposals; Asgard and additional underwater city included.')
