"""Build reviewable design data, never game resources or live map edits."""
from pathlib import Path
import json, csv, re, math, hashlib

ROOT=Path(__file__).parent
REVIEW=ROOT.parent
GAME=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
DATA=ROOT/'data'
DATA.mkdir(exist_ok=True)
WRITE_ENABLED=__name__=='__main__'

def save(name, rows):
    if not WRITE_ENABLED:return
    (DATA/(name+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    if isinstance(rows,list) and rows and isinstance(rows[0],dict):
        keys=list(dict.fromkeys(k for r in rows for k in r))
        with (DATA/(name+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
            w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
            for row in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in row.items()})

def table(cols,rows):
    def clean(v):return str(v).replace('|','/').replace('\n','<br>')
    return '\n'.join(['| '+' | '.join(cols)+' |','| '+' | '.join('---' for _ in cols)+' |']+['| '+' | '.join(clean(v) for v in r)+' |' for r in rows])

def slug(s):return re.sub('[^a-z0-9]+','_',s.lower()).strip('_')

# Names are authored for this world; progression uses ten material chapters.
MATERIALS={
'Fishing':('fish', ['Brookfin','Reed Perch','Copperbelly','Mist Eel','Glassfin','Rootscale','Deep Lanternfish','Ash Salmon','Cloud Ray','Starwake'], 'water', 'Catch the visible school with a timed tension release; missed timing loses time, not the rod.'),
'Cooking':('meal', ['Brook Stew','Reedleaf Wrap','Travelers Pot','Mist Broth','Lake Feast','Canopy Platter','Deep Hearth Pie','Ash-Spice Roast','Cloudfruit Supper','Homecoming Banquet'], 'hearth', 'Combine a protein and local produce, then stop the heat at the indicated simmer; queued dishes use the same recipe.'),
'Mining':('ore', ['River Copper','Hill Tin','Red Iron','Blue Iron','Mire Silver','Root Quartz','Deep Brass Ore','Embersteel Ore','Storm Nickel','Dawnstone'], 'rock seam', 'Read the seam and strike the exposed face; weak-point hits shorten extraction without increasing the finite seam yield.'),
'Smithing':('metal', ['Copperwork','Bronzework','Ironwork','Tempered Ironwork','Silverwork','Quartzsteel','Deep Brass','Embersteel','Storm Alloy','Dawn Alloy'], 'forge', 'Prepare a metal blank and shape the requested component; correct heat reduces work time without a random failure.'),
'Crafting':('assembly', ['Fieldwork','Reedwork','Hardwood Work','Stonework','Lakework','Livingwood Work','Vaultwork','Ashwork','Cloudwork','Concord Work'], 'bench', 'Select a functional form, preview its components and finish the assembly; building uses the same material ledger.'),
'Runecraft':('rune', ['Anchor Mark','Shelter Mark','Momentum Mark','Echo Mark','Tide Mark','Root Mark','Conduit Mark','Cinder Mark','Storm Mark','Concord Mark'], 'inscription table', 'Trace a bounded circuit and seat prepared ink; marks direct existing Anima and cannot create souls or open dimensional gates.'),
'Gemcutting':('gem', ['River Agate','Moss Jasper','Ember Carnelian','Mist Opal','Tide Sapphire','Root Emerald','Vault Amethyst','Ash Garnet','Cloud Diamond','Dawn Prism'], 'lapidary wheel', 'Inspect inclusions, choose a cut and polish; all standard cuts succeed, with advanced cuts unlocking different attributes.'),
'Woodcutting':('timber', ['River Willow','Reedwood','Ironbark','Mist Cedar','Mire Cypress','Canopy Heartwood','Deepgrain','Ash Pine','Cloudwood','Dawn Willow'], 'managed grove', 'Choose a marked harvest trunk and follow grain; living civic supports and World Tree branches cannot be felled.'),
'Firemaking':('fuel', ['Dry Kindling','Reed Char','Hardwood Charcoal','Cedar Coke','Mire Peat Brick','Root Resin Briquette','Deep Kiln Coke','Ashheart Fuel','Stormglass Heater','Concord Heatcell'], 'kiln', 'Prepare clean fuel and manage draft; controlled heat serves cooking, smithing and ceramics without griefing through spreadable fire.'),
'Foraging':('herb', ['Dewleaf','Reedmint','Coppercap','Mistflower','Mirewort','Root Sage','Cave Thyme','Ash Saffron','Cloud Lichen','Dawn Bloom'], 'plant patch', 'Identify a plant from leaf and habitat, harvest the mature portion and leave the next shoot; no invisible poison coin flip.'),
'Alchemy':('brew', ['Mending Draught','Clearwater Tonic','Trail Salve','Mist Ward','Mire Antidote','Root Renewal','Deep Breath Flask','Ashguard Elixir','Stormsteady Cordial','Concord Draught'], 'alembic', 'Combine prepared extracts and stabilize the visible reaction; a cancelled batch returns ingredients before commitment.'),
'Farming':('produce', ['Field Bean','Reed Rice','Copper Squash','Mist Berry','Lake Lotus','Canopy Plum','Cave Tuber','Ash Pepper','Cloudfruit','Dawn Grain'], 'cultivated bed', 'Prepare soil, plant, water and harvest; irrigation quality changes growth speed, never randomly destroys offline crops.'),
'Hunting':('hide', ['Brush Hide','Reed Hide','Ironback Hide','Mist Pelt','Mire Scale','Canopy Chitin','Deep Plate','Ash Leather','Cloud Feather','Dawn Carapace'], 'wildlife territory', 'Read spoor and wind, then choose a lawful hunt or nonlethal sample objective; kills are not required for every research task.'),
'Relic Recovery':('relic', ['Wayfarer Fitting','Boundary Token','Survey Lens','Watchtower Plate','Drowned Memorial Tile','First City Shard','Vault Coupler','War Foundry Ring','Star Chamber Disc','Concord Archive Seal'], 'survey site', 'Record context, uncover by layers and brace the piece before lifting; civic records go to custodians rather than being sold as loot.'),
'Anima Tending':('conductor', ['Reed Wick','Flow Baffle','Copper Regulator','Mist Condenser','Lake Valve','Root Conduit','Vault Governor','Ash Bypass','Sky Balancer','Concord Distributor'], 'flow workstation', 'Measure pressure, open a bypass and replace a bounded fitting; safety control precedes repair and no action reverses transformed biology.'),
'Agility':('route', ['Bankside Footing','Reed Balance','Quarry Traverse','Mist Scramble','Causeway Passage','Canopy Passage','Vault Traverse','Ash Traverse','Cloud Crossing','Concord Route'], 'marked optional route', 'Read the next foothold and commit a traverse; alternate main paths remain available and falls return to safe footing.'),
'Beastkeeping':('care kit', ['Brush Feed','Reed Feed','Trail Harness','Mist Comfort Kit','Lake Harness','Canopy Roost Kit','Deep Shelter Kit','Ash Cooling Kit','Cloud Saddle','Concord Care Kit'], 'animal shelter', 'Observe a willing animal, meet its care needs and practice a handling cue; ownership, trust and safe habitat matter.')}

regions=[
dict(id='R01',name='First Hearth Country',level=[1,17],anchor='start_human',colour='#6b9c72',role='home, Bartle route, gathering and community',biomes=[5,10,12]),
dict(id='R02',name='Lantern Uplands',level=[14,40],anchor='tower_outpost',colour='#b19762',role='quarry, watchtower rescue and depot reopening',biomes=[7,8,9]),
dict(id='R03',name='Confluence',level=[40,45],anchor='hub',colour='#d6ae64',role='regional city, guild, witnesses and basin expedition',biomes=[0,2,11]),
dict(id='R04',name='Stillwater Reaches',level=[45,51],anchor='fish_town',colour='#438f9d',role='wetlands and submerged homeland, regulated water',biomes=[1,4,18]),
dict(id='R05',name='World Tree Canopy',level=[51,60],anchor='world_tree',colour='#69b787',role='old city, living canopy and archive',biomes=[6,13,14]),
dict(id='R06',name='Foreign Quarter and Cradle',level=[60,65],anchor='sentinel_lair_entrance',colour='#8d78a3',role='human civic struggle, wartime ruins and limited Mother contact',biomes=[10,11,15]),
dict(id='R07',name='East Range Underways',level=[65,70],anchor='dwarf_great_gate',colour='#ae896c',role='mountain capital, engineering archive and deep descent',biomes=[8,9,15]),
dict(id='R08',name='Western Scars',level=[70,89],anchor='dragonite_hold',colour='#7d9dc1',role='Dragonite homeland, glacial routes and dragon rescue',biomes=[7,16,17]),
dict(id='R09',name='Fire Country',level=[71,96],anchor='orc_hold',colour='#c3785f',role='orc choices, refuge defense and demon rescue',biomes=[9,15,17]),
dict(id='R10',name='Asgard Heights',level=[74,90],anchor='asgard_citadel',colour='#b6a6dc',role='late city arrival, political authority, storm galleries',biomes=[14,16,17]),
dict(id='R11',name='Broken Seal Basin',level=[94,100],anchor='volcano_seal',colour='#c87ea9',role='restraint stations, rehearsals and final battle',biomes=[15,17,18])]
save('regions',regions)

skills=[];unlocks=[];xp=[]
for kind in ['class','general']:
    total=0
    for level in range(1,101):
        cost=0 if level==100 else round(180+35*level+4*level*level) if kind=='class' else round(90+12*level+1.8*level*level)
        xp.append(dict(track=kind,level=level,cumulative_xp=total,to_next=cost));total+=cost
for idx,(name,(category,names,station,action)) in enumerate(MATERIALS.items(),1):
    sid=f'SK{idx:02}'
    skills.append(dict(id=sid,name=name,cap=100,scope=category,action=action,station=station,available_to='all seven classes and peoples',main_story_gate=False))
    for level in range(1,101):
        band=(level-1)//10;within=(level-1)%10
        if within==0:result=f'Access {names[band]}; new resource or work family and its standard recipes.'
        elif within==4:result=f'{names[band]} refinement: alternate cut, prepared component or route extension; same family, distinct useful output.'
        elif within==8:result=f'{names[band]} field application: optional regional service or decorative variant, never a compulsory campaign key.'
        else:result=f'{names[band]} practice: +0.5 percentage points action speed, cumulative with earlier practice levels, total speed benefit capped at 30%.'
        if level==100:result='Master field certificate, cosmetic station crest and cap-level variant; no exclusive main-story power.'
        unlocks.append(dict(id=f'{sid}_L{level:03}',skill=sid,level=level,family=names[band],unlock=result,xp_track='general'))
save('skills',skills);save('skill_unlocks',unlocks);save('xp_curves',xp)
(ROOT/'02-Skills-and-Progression.md').write_text('# Skills and progression\n\nThe seventeen universal skills use the rules in [Game rules](01-Game-Rules.md). The linked tables specify every level, not a promise that the increments are already fun. Each ten-level family introduces a meaningful material or activity; intermediate levels improve speed, then add a refinement and field application. No extra combat tiles or profession specializations are introduced.\n\n'+table(['Skill','Ordinary action','Work location'],[(s['name'],s['action'],s['station']) for s in skills])+'\n\nFull level records: [1,700 unlocks](data/skill_unlocks.csv). [XP curves](data/xp_curves.csv) contain both tracks. Practical recipes and cross-skill inputs are in the economy catalog.\n',encoding='utf-8')

# Material families are distinct functional goods rather than recolours with new names.
items=[];recipes=[]
def item(i,name,category,level,value,source,use,**kw):
    row=dict(id=i,name=name,category=category,equip_level=level,value_copper=value,source=source,use=use,**kw);items.append(row);return i
def recipe(i,output,skill,level,station,inputs,seconds=6,count=1):
    recipes.append(dict(id=i,output=output,count=count,skill=skill,skill_level=level,station=station,inputs=inputs,seconds=seconds,xp=round(12+3*level),failure_chance=0))
skillids={s['name']:s['id'] for s in skills}
goods={}
for name,(category,names,station,action) in MATERIALS.items():
    if name=='Agility':continue
    for b,n in enumerate(names,1):
        iid=f'M_{slug(name).upper()}_{b:02}';goods[name,b]=iid
        value=8*b*b+12*b
        item(iid,n,category,(b-1)*10+1,value,name,action,material_band=b,stack=999,tradeable=True)

for b in range(1,11):
    lv=(b-1)*10+1
    for name in ['Fishing','Mining','Woodcutting','Foraging','Hunting','Relic Recovery']:
        # Extracted resources originate in the world, not a material-free recipe.
        pass
    recipe(f'REC_METAL_{b:02}',goods['Smithing',b],skillids['Smithing'],lv,'forge',{goods['Mining',b]:3,goods['Firemaking',b]:1},12)
    recipe(f'REC_FUEL_{b:02}',goods['Firemaking',b],skillids['Firemaking'],lv,'kiln',{goods['Woodcutting',b]:2},10,2)
    recipe(f'REC_MEAL_{b:02}',goods['Cooking',b],skillids['Cooking'],lv,'hearth',{goods['Fishing',b]:1,goods['Farming',b]:2},8,2)
    recipe(f'REC_BREW_{b:02}',goods['Alchemy',b],skillids['Alchemy'],lv,'alembic',{goods['Foraging',b]:3,goods['Farming',b]:1},10,2)
    recipe(f'REC_ASSEMBLY_{b:02}',goods['Crafting',b],skillids['Crafting'],lv,'bench',{goods['Woodcutting',b]:2,goods['Smithing',b]:1},8)
    recipe(f'REC_RUNE_{b:02}',goods['Runecraft',b],skillids['Runecraft'],lv,'inscription table',{goods['Foraging',b]:2,goods['Mining',b]:1},12)
    recipe(f'REC_CONDUIT_{b:02}',goods['Anima Tending',b],skillids['Anima Tending'],lv,'flow workstation',{goods['Crafting',b]:1,goods['Runecraft',b]:1},12)
    recipe(f'REC_CARE_{b:02}',goods['Beastkeeping',b],skillids['Beastkeeping'],lv,'animal shelter',{goods['Farming',b]:2,goods['Hunting',b]:1},8)
    # Rough stones and seeds are gathered; cut stones and produce are their work outputs.
    rough=item(f'RAW_GEM_{b:02}',f'Rough {MATERIALS["Gemcutting"][1][b-1]}','rough gem',lv,15*b*b,'mineral seam', 'Input for the matching gem cut; not a second finished gem.',material_band=b,stack=999,tradeable=True)
    seed=item(f'SEED_{b:02}',f'{MATERIALS["Farming"][1][b-1]} Seed','seed',lv,5*b,'wild seed patch or seed merchant','Plant in a cultivated bed; one seed produces three crop units.',material_band=b,stack=999,tradeable=True)
    recipe(f'REC_GEM_{b:02}',goods['Gemcutting',b],skillids['Gemcutting'],lv,'lapidary wheel',{rough:1},12)
    recipe(f'REC_CROP_{b:02}',goods['Farming',b],skillids['Farming'],lv,'cultivated bed',{seed:1},1200+300*b,3)

weaponforms=['Longsword','Greatblade','Twin Blades','Glaive','Bow','Crossbow','Channel Staff','Channel Focus','Warhammer','Shield','Living Focus','Device Bracer']
armorforms=['Headguard','Coat','Gloves','Legguards','Boots','Mantle']
tiers=[1,10,20,30,40,50,60,70,85,100]
for b in range(1,11):
    lv=(b-1)*10+1;mat=MATERIALS['Smithing'][1][b-1]
    for form in weaponforms+armorforms:
        iid=f'EQ_{b:02}_{slug(form).upper()}'
        category='armor' if form in armorforms else 'weapon'
        item(iid,f'{mat} {form}',category,tiers[b-1],120*b*b,'crafted or eligible boss pool','Customizable base item; rarity and upgrade tier are independent instance fields.',material_band=b,stack=1,tradeable='until equipped',base_rarity='C',tier=b,base_power=round((5+4*b)*(1+0.12*(b-1))),armor=12*b if category=='armor' else 0)
        recipe(f'REC_{iid}',iid,skillids['Crafting'],lv,'bench',{goods['Smithing',b]:3,goods['Crafting',b]:2,goods['Hunting',b]:1},20)
    for form,use in [('Wall','Structural enclosure; support points visible'),('Floor','Walkable supported surface'),('Roof','Weather cover and silhouette'),('Stair','Public-safe vertical circulation'),('Window','View and adjustable shutters'),('Door','Owner-controlled access'),('Bed','Rest point, no mandatory sleep timer'),('Table','Place and share meals'),('Chair','Social seating'),('Storage Chest','Permission-controlled twenty-slot storage'),('Planter','Four cultivated beds'),('Lamp','Dimmable non-damaging light'),('Anchor Platform','Tree or cliff support with validated anchor'),('Workbench','Crafting recipes for unlocked bands'),('Forge','Smithing station, no building fire spread'),('Hearth','Cooking and rest'),('Kiln','Fuel and ceramics'),('Inscription Table','Runecraft station'),('Lapidary Wheel','Gemcutting station'),('Alembic','Alchemy station'),('Flow Workstation','Anima Tending station'),('Animal Shelter','Beastkeeping care'),('Display Case','Relic provenance and cosmetic collection'),('Lift Frame','Optional private lift; public routes cannot be blocked')]:
        iid=f'BUILD_{b:02}_{slug(form).upper()}'
        item(iid,f'{MATERIALS["Crafting"][1][b-1]} {form}','building',lv,70*b*b,'Crafting',use,material_band=b,stack=99,tradeable=True)
        recipe(f'REC_{iid}',iid,skillids['Crafting'],lv,'bench',{goods['Woodcutting',b]:4,goods['Smithing',b]:1,goods['Crafting',b]:1},10)

enhancements=[]
for b in range(1,11):
    for cut,stat in [('Heart','maximum health'),('Edge','attack rating'),('Veil','armor'),('Lens','critical chance')]:
        iid=item(f'GEM_{b:02}_{cut.upper()}',f'{cut}-cut {MATERIALS["Gemcutting"][1][b-1]}','enhancement',1,45*b*b,'Gemcutting',f'{stat} enhancement',material_band=b,stack=99,tradeable=True)
        value={'Heart':12*b,'Edge':2*b,'Veil':5*b,'Lens':round(0.2*b,1)}[cut]
        enhancements.append(dict(id=iid,type='gem',effect=stat,value=value,unit='percentage points' if cut=='Lens' else 'flat',unique_name=cut,swappable=True,consumed_on_swap=False))
        recipe(f'REC_{iid}',iid,skillids['Gemcutting'],(b-1)*10+1,'lapidary wheel',{goods['Gemcutting',b]:1},8)
    for mark,effect in [('Tide','On a direct hit, apply a two-second 10% slow, once per eight seconds.'),('Cinder','Convert 10% of direct damage to fire; no additional damage multiplier.'),('Root','Blocking grants a shield equal to 1% maximum health, once per eight seconds.'),('Storm','An interrupted enemy takes 5% additional damage from the next hit, once per ten seconds.')]:
        iid=item(f'RUNE_{b:02}_{mark.upper()}',f'{mark} {MATERIALS["Runecraft"][1][b-1]}','enhancement',1,50*b*b,'Runecraft',effect,material_band=b,stack=99,tradeable=True)
        enhancements.append(dict(id=iid,type='rune',effect=effect,value=b,unit='band increases proc shield/damage magnitude by 0.2 percentage points only',unique_name=mark,swappable=True,consumed_on_swap=False))
        recipe(f'REC_{iid}',iid,skillids['Runecraft'],(b-1)*10+1,'inscription table',{goods['Runecraft',b]:1,goods['Gemcutting',b]:1},8)
    for deco,effect in [('Trail Bell','Mark a recent gathering node on your local map; no automated collection.'),('Rescue Cord','Assisting a downed ally creates a 3% maximum-health shield for both.'),('Survey Wing','Display approximate distance to a player-selected waypoint.'),('Steady Grip','Reduces incoming knockback distance by 5%, capped at 20% across gear.')]:
        iid=item(f'DECO_{b:02}_{slug(deco).upper()}',f'{MATERIALS["Crafting"][1][b-1]} {deco}','enhancement',1,45*b*b,'Crafting',effect,material_band=b,stack=99,tradeable=True)
        enhancements.append(dict(id=iid,type='decoration',effect=effect,value=b,unit='visual material grade; utility does not stack by repeated copies',unique_name=deco,swappable=True,consumed_on_swap=False))
        recipe(f'REC_{iid}',iid,skillids['Crafting'],(b-1)*10+1,'bench',{goods['Crafting',b]:1,goods['Runecraft',b]:1},8)

save('items',items);save('recipes',recipes);save('enhancements',enhancements)
(ROOT/'03-Items-Crafting-and-Economy.md').write_text('# Items crafting and economy\n\nAll prices are copper; 10,000 copper equals one gold. Rarity and upgrade tier are item-instance fields, not separate duplicate catalog names. Generated material combinations are explicit recipe records, not random craft outcomes. All figures are the proposed initial balance.\n\n[Item catalog](data/items.csv), [recipe catalog](data/recipes.csv), [enhancement catalog](data/enhancements.csv).\n\n'+table(['Skill','Ten work families'],[(n,', '.join(v[1])) for n,v in MATERIALS.items()])+'\n\n## Upgrade recipe\n\nRaising an existing item to tier T consumes `T+1` of the matching Smithing metal, `ceil(T/2)` Crafting assemblies and one relevant regional boss component. It requires Crafting level `1+10*(T-1)`, capped at 91 for T10, and the target character equip level in Game rules. The item cannot skip intermediate tiers. First-tier items require no upgrade component. Upgrading always succeeds and preserves attached enhancements. Regional boss components have a guaranteed choice token on every boss clear; exchange at a public quartermaster for that band\'s component, so a specific rare drop is never required.\n\n## Catalog semantics\n\nMining produces ore and separately has a 20% rough-gem chance. Foraging patches yield herbs with a 25% matching seed chance. Fishing yields one fish per catch; marked ore and wood nodes yield three units per extraction, regrowing after five active-world minutes if nobody is within twenty metres. Hunting yields two hide units and one cooking-compatible protein; nonlethal sample contracts substitute proof. Relic records used as civic evidence have an immutable provenance entry and are not sellable quest objects. Tradeable relic fittings are ordinary workshop salvage. Crops continue toward maturity offline but never wither, and do not grant offline skill XP until harvested. Cooked meals supply 5% maximum health plus 0.5% per material band; potions restore 20% plus 1% per band. Neither replaces healer techniques.\n\nGem and rune effects apply only while installed, and identical named effects do not stack. Decoration utility does not grow invisibly merely because the material grade is higher; its increased cost is aesthetic choice. Every style is previewable before crafting. Recipe categories with identical function remain optional visual choices and must not be advertised as new mechanics.\n',encoding='utf-8')

# Record exact inputs used, so later map changes can be reconciled rather than guessed.
sources=[]
for p in sorted(REVIEW.glob('2026-10-16-*.md')):
    sources.append(dict(path=str(p),bytes=p.stat().st_size,sha256=hashlib.sha256(p.read_bytes()).hexdigest()))
save('source_manifest',sources)
if __name__=='__main__':print(json.dumps(dict(skills=len(skills),unlocks=len(unlocks),items=len(items),recipes=len(recipes),enhancements=len(enhancements))))
