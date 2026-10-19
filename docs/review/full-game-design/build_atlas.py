from build_catalogs import ROOT, DATA, GAME, regions, save, table
import build_catalogs
build_catalogs.WRITE_ENABLED=True
import json, math, hashlib, html
from PIL import Image, ImageDraw, ImageFont

sites=json.loads((GAME/'data/world8k/layout_v2_sites.json').read_text(encoding='utf-8'))
installed=json.loads((GAME/'assets/world_tree_v4/island_layout_plan.json').read_text(encoding='utf-8'))
snapshot=json.loads((GAME/'tools/island_planner/scene.json').read_text(encoding='utf-8'))
grid=snapshot['grid'];N=grid['size']
def height(x,z):
    ix=min(N-1,max(0,round((x+4096)/8192*(N-1))))
    iz=min(N-1,max(0,round((z+4096)/8192*(N-1))))
    return grid['heights'][iz*N+ix]
for r in regions:
    r['x']=sites[r['anchor']]['x'];r['z']=sites[r['anchor']]['z']
    r['y']=installed['tree']['y'] if r['anchor']=='world_tree' else sites[r['anchor']].get('y',height(r['x'],r['z']))
save('regions',regions)

def nearest(x,z):return min(regions,key=lambda r:math.hypot(x-r['x'],z-r['z']))
placements=[]
def place(i,name,x,z,role,band,kind,region=None,existing=False,y=None):
    placements.append(dict(id=i,name=name,x=x,y=height(x,z) if y is None else y,z=z,role=role,level=band,kind=kind,region=region or nearest(x,z)['id'],authority='existing anchor' if existing else 'designer candidate',collision_verified=False))
for r in regions:place(r['id'],r['name'],r['x'],r['z'],r['role'],r['level'],'regional anchor',r['id'],True,r['y'])

# Content entrances are candidates around existing terrain, never edits of landmarks.
for i,name,x,z,band in [
('D01','Lantern Quarry',1784,1416,[14,20]),('D02','Watchtower Lower Halls',2920,2088,[24,31]),
('D03','Underford Cistern',1344,1456,[32,40]),('D04','Steamcut Caverns',1200,-1550,[42,45]),
('D05','Drowned Causeway',-2910,1960,[47,51]),('D06','Rootbound Observatory',-2520,-1510,[54,59]),
('D07','Foreign Quarter Approach',250,1654,[61,65]),('D08','Brass and Basalt',2200,-1368,[65,70]),
('D09','Hoard Below',-3420,-620,[70,78]),('D10','Stormward Galleries',-2270,-3280,[75,79]),
('D11','Childrens Forge',3098,2220,[80,84]),('D12','Ashen Spillway',2210,-2690,[90,96])]:
    place(i,name,x,z,'Dungeon entrance; interior is a separate authored space with a safe exit.',band,'dungeon',existing=i in ['D02','D08','D11'])
for i,name,x,z,band in [
('W01','Bracken-Tusk',376,1322,[18,25]),('W02','Lantern Maw',2350,2770,[32,40]),
('W03','Steamcrest',1440,-1830,[44,50]),('W04','Mire Crown',-2740,2440,[48,56]),
('W05','Rootwatch Colossus',-2700,-850,[56,64]),('W06','Glassback',510,1810,[62,70]),
('W07','Hollowhorn',2640,-1900,[68,76]),('W08','Avalanche Roc',-3370,-1800,[72,82]),
('W09','Crown of Storms',-1770,-2780,[78,90]),('W10','Embermaw Ancient',580,-3410,[88,100])]:
    place(i,name,x,z,'Optional hunt territory; signs, bypass and retreat space required.',band,'wilderness boss')
for i,name,x,z,band,role in [
('P01','Old Crown Ford',-1040,1260,[5,40],'First recurring town; Elda, Jory, Ketta, meals, public workshops and homes.'),
('P02','Hal Landing',460,-300,[40,45],'Landing evidence with readable ordinary and surge water marks.'),
('P03','Wenna Growing Ground',830,-820,[40,45],'Curved damage boundary beside healthy plants; no new mutation cure.'),
('P04','Sera Lookout',1050,-1200,[40,45],'Ridge sightline ties witness timing together.'),
('P05','Stillwater Surface Landing',-2770,1770,[45,51],'Air-breather arrival, visitor capsule and public ferry; no compulsory diving skill.'),
('P06','Elven Public Approach',-1187.2,-1062.4,[51,60],'Public access only; current tree geometry must determine final door clearance.'),
('P07','West Refuge',-3028,-408,[70,89],'Vesk shelters residents before dragon confrontation.'),
('P08','Ash Refuge',-200,-3220,[71,94],'Mazka leads residents; on the current Fire Country approach, not the obsolete orc starting marker.'),
('P09','Joint Work Camp',2112,-2518,[94,100],'Crew staging, rehearsal, supplies and isolated carrier handling.'),
('P10','Western Fragment Arena',-3430,-1030,[84,89],'Dragon restraint grounds; prove safe route and no forced flight.'),
('P11','Fire Fragment Arena',350,-3590,[89,94],'Demon restraint ground; local authority and safe evacuation corridor.'),
('P12','Seal Carrier Chamber',2700,-2990,[94,100],'Nonliving warped carriers isolated from water and ordinary circulation; inside authored worksite.')]:
    place(i,name,x,z,role,band,'story service')

islandnames=[
('Raincatch Orchard','Farming','Open fruit terraces collect spray; an irrigation keeper needs two bypass channels compared.'),
('Copper Thunder','Mining','Exposed mineral seams and a storm-sheltered survey camp; ground receiver inspection precedes ascent.'),
('Kites Rest','Beastkeeping','A migratory roost where handling comes from observation, not killing every parent.'),
('Blueglass Garden','Gemcutting','Cloud light reveals inclusions in crystals; choose a cut for a visible ornament.'),
('The Broken Sundial','Relic Recovery','A misaligned old observation plate records seasonal shadows, not a portal coordinate.'),
('Amber Ladder','Agility','Optional short traverses between stable terraces, with a public landing and recovery line.'),
('Ash Above Snow','Anima Tending','A warm flow pocket supports strange reeds above the fire country; a safe baffle prevents seepage.'),
('Menders Perch','Alchemy','A field clinic tends expedition injuries and trades prepared extracts.'),
('The Hanging Kiln','Firemaking','Wind alters kiln draft; test shutters without spreading flame across living growth.'),
('Old Rope Feast','Cooking','An ascent crew holds a shared meal with visitors from three homelands.'),
('Quiet Crown','Foraging','No combat in the central garden; identification and scenic silence are the point.'),
('The Bell That Drinks Rain','Crafting','An ordinary rain gauge bell needs a fabricated clapper and a maintenance log.'),
('Silver Thread Pool','Fishing','A contained rain pool has its own small fish ecology and a nonlethal observation option.'),
('Surveyors Error','Relic Recovery','Two old instruments disagree because one was moved; compare the mounts.'),
('Rootbridge Nursery','Woodcutting','Managed branch litter supplies wood without felling the World Tree or island supports.'),
('The Long Eave','Crafting','A licensed player-building terrace preserves a public landing and view corridor.'),
('Cloudglass Bowl','Gemcutting','Shallow crystal basins amplify the sky; extracting a seam leaves the view intact.'),
('Hearth Without Walls','Cooking','A wind-sheltered communal hearth offers a quiet refuge between demanding hunts.'),
('Feather Archive','Beastkeeping','Keepers record migratory calls; establish a safe roost boundary rather than capture sacred birds.'),
('A Measure of Storm','Runecraft','A bounded mark diverts a measured pulse into a nonliving test plate.'),
('White Orchard','Farming','Cold-tolerant fruit grows beside a warm vein; irrigation must not empty the receiving fall.'),
('The Low Star','Anima Tending','A receiver survey links an island service decision to a downstream household.'),
('Nine Pots','Alchemy','A retired field brewer labels ingredients by smell; verify supplies before mixing.'),
('The Missing Chime','Crafting','A lost ordinary fitting is caught under a safe ledge; rescue gear provides the return.'),
('Weather Ledger','Relic Recovery','A keeper compares current falls against older seasons without predicting divine identity.'),
('Wild Balcony','Hunting','An optional predator territory has a clear bypass and nonlethal survey task.'),
('The Red Lantern','Firemaking','An emergency light service needs clean fuel, not an endlessly attacked village.'),
('Glasswing Rest','Beastkeeping','A tired migrating animal accepts care after a quiet approach; no automatic rare companion.'),
('Concord Bench','Smithing','A multi-culture workbench lets smiths test fittings before final operations.'),
('The Last Clear View','Agility','A marked optional ridge yields a view of the coalition roads and a safe descent.'),
('Water After Victory','Anima Tending','Postwar receiver readings show safer circulation while transformed life persists.')]
islands=[]
for n,(src,(name,skill,adventure)) in enumerate(zip(installed['islands'],islandnames),1):
    r=nearest(src['x'],src['z']);level=max(40,min(95,40+(n%6)*10))
    islands.append(dict(**src,name=name,design_id=f'I{n:02}',region=r['id'],level=100 if name=='Water After Victory' else level,requires='MQ20' if name=='Water After Victory' else None,skill=skill,adventure=adventure,access='Public lift/ferry relay from nearest inspected landing; personal flight optional at sixty-five after its quest and substantial payment.',encounter='Quiet or work activity unless the named adventure explicitly specifies predator danger.',authority='Installed XYZ preserved; names/content are designer completions',collision_verified=False))
save('islands',islands);save('island_connections',installed['connections'])

# Every square kilometre receives an explicit land-use intent; not every square is a quest.
cells=[]
roles=['habitat and resource circuit','quiet scenic traversal','optional survey and small discovery','licensed building clearings','patrol or local work route','watershed stewardship','predator territory with bypass','camp and return route']
for z in range(8):
    for x in range(8):
        cx=-3584+x*1024;cz=-3584+z*1024;r=nearest(cx,cz);role=roles[(x+3*z)%len(roles)]
        cells.append(dict(id=f'CELL_{z+1}{x+1}',x_min=-4096+x*1024,x_max=-3072+x*1024,z_min=-4096+z*1024,z_max=-3072+z*1024,region=r['id'],primary_role=role,terrain_y=height(cx,cz),resource_bands=[max(1,r['level'][0]//10),min(10,1+r['level'][0]//10)],placement_intent='Keep habitat/travel continuous; inspect slope and water before placing any node.',quiet_share_percent=60,collision_verified=False))
save('surface_coverage',cells);save('placements',placements)
routes=[]
order=['R01','R02','R03','R04','R05','R03','R06','R07','R08','R09','R10','R03','R06','R08','R09','R11','R01']
for i,(a,b) in enumerate(zip(order,order[1:]),1):
    ra=next(r for r in regions if r['id']==a);rb=next(r for r in regions if r['id']==b)
    routes.append(dict(id=f'ROUTE{i:02}',origin=a,destination=b,straight_distance_m=round(math.hypot(ra['x']-rb['x'],ra['z']-rb['z'])),geometry='Intent line only; follow existing surveyed roads/ferries and inspect cliffs.',return_shortcut=i>2,walkability_verified=False))
save('campaign_routes',routes)
roads=json.loads((GAME/'data/world8k/roads_v10.json').read_text(encoding='utf-8'))['roads']
roadrows=[]
for i,road in enumerate(roads,1):
    points=road['points'][::8]
    if points[-1]!=road['points'][-1]:points.append(road['points'][-1])
    roadrows.append(dict(id=f'ROAD{i:02}',name=road['name'],origin=road['from'],destination=road['to'],length_m=road['length_m'],width_m=road['width_m'],points=points,authority='Existing road data simplified to approximately sixteen metre samples; live collision not reverified.'))
save('existing_roads',roadrows)
protections=[dict(id='PROTECT_HOME',shape='circle',x=0,z=0,radius=250,rule='Existing keep-free area: no new cave mouths or big features.'),dict(id='PROTECT_ELF',shape='candidate circle',x=-1859,z=-1220,radius=420,rule='Proposed city no-player-build boundary; not a measured canopy boundary or live policy. Replace by surveyed inhabited footprint before placement.'),dict(id='PROTECT_ROUTE',shape='corridor rule',width=12,rule='All public route centreline segments retain six metres clear each side; assess entrances individually.')]
save('protected_design_zones',protections)

# Export a self-contained view with a local map image and clickable design markers.
background=GAME/'data/map/hub_map_8k.jpg'
if background.exists():
    img=Image.open(background).convert('RGB').resize((1200,1200))
else:img=Image.new('RGB',(1200,1200),'#26352e')
draw=ImageDraw.Draw(img,'RGBA')
def xy(x,z):return ((x+4096)/8192*1200,(z+4096)/8192*1200)
for road in roadrows:draw.line([xy(p[0],p[2]) for p in road['points']],fill=(244,236,205,130),width=2)
for c in cells:
    a=xy(c['x_min'],c['z_min']);b=xy(c['x_max'],c['z_max']);draw.rectangle([a,b],outline=(255,255,255,45),width=1)
for rt in routes:
    a=next(r for r in regions if r['id']==rt['origin']);b=next(r for r in regions if r['id']==rt['destination']);draw.line([xy(a['x'],a['z']),xy(b['x'],b['z'])],fill=(255,220,140,100),width=2)
for link in installed['connections']:
    a=next(i for i in islands if i['id']==link['from']);b=next(i for i in islands if i['id']==link['to']);draw.line([xy(a['x'],a['z']),xy(b['x'],b['z'])],fill=(90,240,220,130),width=2)
for p in placements:
    x,z=xy(p['x'],p['z']);colour=(255,195,95,255) if p['kind']=='regional anchor' else (230,190,230,220)
    draw.ellipse((x-5,z-5,x+5,z+5),fill=colour,outline='black');draw.text((x+7,z-7),p['id'],fill='white',stroke_width=2,stroke_fill='black')
for p in islands:
    x,z=xy(p['x'],p['z']);draw.rectangle((x-3,z-3,x+3,z+3),fill=(100,255,220,255));draw.text((x+4,z+3),p['design_id'],fill=(160,255,235,255),stroke_width=1,stroke_fill='black')
draw.rectangle((8,8,750,62),fill=(15,20,25,235));draw.text((18,17),'IMMERSIVE ANIMA DESIGN OVERLAY - NORTH UP',fill='white');draw.text((18,36),'Gold: anchors | Purple: content | Cyan: islands | Thin pale: existing roads | Gold: route intent',fill='white')
img.save(ROOT/'Map-Design-Overview.png')
payload=json.dumps(dict(placements=placements,islands=islands,cells=cells),ensure_ascii=False).replace('</','<\\/')
htmltext='''<!doctype html><html lang="en"><meta charset="utf-8"><title>Immersive Anima design atlas</title><style>body{margin:0;background:#111a20;color:#e6f0eb;font:16px system-ui}header{padding:18px 24px}main{display:grid;grid-template-columns:minmax(500px,1fr) 370px;gap:20px;padding:0 24px 24px}.map{position:relative}img{width:100%;display:block}button{cursor:pointer;background:#173c37;color:white;border:1px solid #91dbb6;border-radius:20px;position:absolute;transform:translate(-50%,-50%);font-size:11px;padding:3px}button:hover,button:focus{background:#b9edcf;color:#14261f}aside{background:#1b292f;padding:20px}select{padding:9px;max-width:100%}p{line-height:1.5}small{color:#bac8c8}@media(max-width:900px){main{display:block}aside{margin-top:20px}}</style><header><h1>Immersive Anima design atlas</h1><p>Existing world coordinates. Select a marker to inspect its role. These are design placements, not verified walking routes.</p></header><main><div class="map" id="map"><img src="Map-Design-Overview.png" alt="Design overlay of the existing 8192 metre world"></div><aside><label for="pick">Find a location</label><p><select id="pick"></select></p><div id="detail">Choose a marker.</div><hr><small>North is negative Z. Godot metres: X east, Y up. Installed island heights supersede the Atlas draft. The city protection circle is a design candidate. No live map edits.</small></aside></main><script>const D=PAYLOAD;const all=[...D.placements,...D.islands];const pick=document.querySelector('#pick'),map=document.querySelector('#map');function show(p){const box=document.querySelector('#detail');box.replaceChildren();for(const [k,v] of Object.entries(p)){let q=document.createElement('p');let b=document.createElement('b');b.textContent=k+': ';q.append(b,document.createTextNode(typeof v==='object'?JSON.stringify(v):String(v)));box.append(q)}pick.value=p.id}for(const p of all){let o=document.createElement('option');o.value=p.id;o.textContent=(p.design_id||p.id)+' '+p.name;pick.append(o);let b=document.createElement('button');b.textContent=p.design_id||p.id;b.title=p.name;b.style.left=((p.x+4096)/8192*100)+'%';b.style.top=((p.z+4096)/8192*100)+'%';b.onclick=()=>show(p);map.append(b)}pick.onchange=()=>show(all.find(p=>p.id===pick.value));show(all[0]);</script></html>'''.replace('PAYLOAD',payload)
(ROOT/'Map-Design-Atlas.html').write_text(htmltext,encoding='utf-8')
(ROOT/'05-World-and-Map-Placement.md').write_text('# World and map placement\n\n[Open the interactive atlas](Map-Design-Atlas.html). [Overview](Map-Design-Overview.png). These overlays use the existing 8192 metre world with north at negative Z. The installed island plan is authoritative for height and position. The older Atlas scene supplies coarse terrain and relative footprints only; its old island centres are not reused.\n\n'+table(['Region','Level window','Existing anchor','Role'],[(r['name'],r['level'],r['anchor'],r['role']) for r in regions])+'\n\n## Complete spatial intent\n\nAll 64 surface kilometre cells have a land-use record in [coverage](data/surface_coverage.csv). All 31 islands have named activities, access intent and skill roles in [islands](data/islands.csv). All 30 installed island links and 15 actual waterfall receivers are preserved in that data. No direct island-to-tree link is invented. Waterfalls carry mixed Anima and water into actual measured receivers; downstream channels must be traced on terrain before claiming which household receives a particular fall.\n\nEvery inch used means continuous ecosystems, useful journeys, views, building space and discoveries, not a quest marker every ten metres. Sixty percent of each cell is reserved for breathing room, habitat and travel before detailed dressing. Resource groups follow surveyed biome patches and do not fill every grid centre. Proposed entrances and encounter circles remain candidates until a collision and water survey confirms them. Straight route lines are relationships between destinations, not buildable roads across cliffs. Existing landmark coordinates are retained.\n\n## Vertical layers\n\nSurface paths, underwater routes, cave interiors, tree branches, island tops and aerial transit use separate navigation layers. At every layer transition, provide an arrival platform, visible return and public access alternative. The underwater homeland uses visitor capsules and dry enclosure paths; Fish-folk may use open-water shortcuts. Dwarven interiors are not literal geometry carved from the coarse terrain sample. The root city protection is a proposed 420 metre circle until the inhabited footprint is surveyed; platforms outside it remain possible. The existing 250 metre origin keep-free area is preserved.\n\n## Starting peoples and late arrivals\n\nThe seven existing start markers represent family homes or lower settlements, not unrestricted first access to each capital. Asgardian characters begin among the lower communities and still earn the full cliff-city arrival later. Their familiarity changes dialogue without spoiling the tour. All origins join the same departure/camp/clash sequence through local travel, then Bartle and Old Crown Ford. The old start_orc marker is geographically separate from the moved hold; retain it as a diaspora roadside origin rather than silently moving the approved hold. User review may choose a new origin later.\n\n## Placement acceptance\n\nBefore implementing a candidate: sample live collision height, inspect the slope, verify local water plane, walk the solo approach and escape, check skyline and protected routes, confirm no player-platform conflict, then record final XYZ and an overview screenshot. Existing anchors with stale Y values must be reconciled against live terrain instead of teleporting a marker blindly. The atlas provides design coverage, not those runtime confirmations.\n',encoding='utf-8')
save('map_source_manifest',[dict(path=str(GAME/p),sha256=hashlib.sha256((GAME/p).read_bytes()).hexdigest()) for p in ['assets/world_tree_v4/island_layout_plan.json','tools/island_planner/scene.json','data/world8k/layout_v2_sites.json','data/world8k/home_zones.json']])
print(json.dumps(dict(placements=len(placements),islands=len(islands),links=len(installed['connections']),falls=sum(bool(i.get('fall')) for i in islands),cells=len(cells),routes=len(routes))))
