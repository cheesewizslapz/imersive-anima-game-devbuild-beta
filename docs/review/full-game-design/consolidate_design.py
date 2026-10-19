"""Author the accepted October 18 systems revision. Never writes game files.

This is an idempotent migration over the authored catalogs, not a recreation
from the superseded legacy generators. The pre-migration ZIP is retained.
"""
from pathlib import Path
from collections import Counter, defaultdict
import csv, json, hashlib, math, re

R=Path(__file__).resolve().parent; D=R/'data'
REV='2026-10-18-consolidated-v1'
def load(n): return json.loads((D/(n+'.json')).read_text(encoding='utf-8-sig'))
def save(n, rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2)+'\n',encoding='utf-8')
    if isinstance(rows,list) and rows and isinstance(rows[0],dict):
        keys=list(dict.fromkeys(k for row in rows for k in row))
        with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
            w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
            for row in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in row.items()})
def merge(name, rows):
    old={r['id']:r for r in load(name)} if (D/(name+'.json')).exists() else {}
    old.update({r['id']:r for r in rows});save(name,list(old.values()))
def mid(f,b):return f'M_{f}_{b:02}'
def mat(f,b):return f'MAT_{b:02}_{f}'
def level(b):return 1+10*(b-1)

def production():
    items={x['id']:x for x in load('items')};recipes={x['id']:x for x in load('recipes')}
    newitems=[];newrecipes=[]
    stone=['Tharvek','Oravel','Keshvar','Lurath','Veshkal','Aelthar','Druveth','Zharvek','Eshkyr','Auneth']
    clay=['Velush','Orumel','Kharali','Lyshel','Veshal','Aelush','Druval','Zharush','Eshmel','Aunush']
    sand=['Seravi','Oshari','Kireva','Luravi','Veshiri','Aelavi','Druviri','Zhaviri','Eshavi','Aunavi']
    def item(iid,name,cat,b,skill,use):
        newitems.append(dict(id=iid,name=name,category=cat,equip_level=1,value_copper=20+40*(b-1),source=skill,use=use,material_band=b,stack=999,tradeable=True,revision=REV))
    def recipe(rid,out,skill,b,station,inputs,count=1,seconds=12,category='preparation'):
        newrecipes.append(dict(id=rid,output=out,count=count,skill=skill,skill_level=level(b),station=station,inputs=inputs,seconds=seconds,xp=15+30*(b-1),failure_chance=0,recipe_category=category,revision=REV))
    for b in range(1,11):
        timber=items[mid('WOODCUTTING',b)]['name'];metal=items[mid('SMITHING',b)]['name'];herb=items[mid('FORAGING',b)]['name'];hide=items[mid('HUNTING',b)]['name']
        for f,name,cat,skill,use in [
            ('STONE',stone[b-1]+' Stone','stone','Mining','Stable construction, hearths, cutting and masonry.'),
            ('CLAY',clay[b-1]+' Clay','clay','Mining','Permitted sediment collection; fired ceramic containers and kiln linings.'),
            ('SAND',sand[b-1]+' Silica Grit','sand','Mining','Dry mineral grit screened from permitted mineral deposits; native vitrifying feedstock.'),
            ('PROTEIN',hide.split()[0]+' Field Cut','protein','Hunting','Finite field dressing yield from lawful wildlife; prepared at a public hearth.'),
            ('PLANK',timber+' Board','board','Crafting','Joinery, handles, furniture and structural framing.'),
            ('GRIP',timber+' Shaped Grip','grip','Crafting','Prepared haft or grip bought or self-made for a hybrid weapon.'),
            ('BLADE',metal+' Forged Blank','forged blank','Smithing','Metal cutting edge or tool blank; final form specified by recipe.'),
            ('PLATE',metal+' Formed Plate','plate','Smithing','Armor, shields, reinforced mechanisms and enclosures.'),
            ('FITTING',metal+' Fastening Set','fastening','Smithing','One counted set of non-reusable fasteners for construction.'),
            ('BRICK',clay[b-1]+' Fired Block','ceramic','Crafting','Heat-resistant station shell and building masonry.'),
            ('GLASS',sand[b-1]+' Clear Pane','glass','Crafting','Window and display-case panel; not a universal magical lens.'),
            ('VESSEL',clay[b-1]+' Vessel','vessel','Crafting','Batch container for advanced brews and meals; consumed exactly as listed.'),
            ('EXTRACT',herb+' Extract','extract','Alchemy','Prepared stable reagent for advanced utility brews.'),
            ('INK',herb+' Tracing Ink','ink','Runecraft','Bounded inscription medium. No soul creation or dimensional opening.')]:
            item(mat(f,b),name,cat,b,skill,use)
        recipe(f'REC_BOARD_{b:02}',mat('PLANK',b),'SK05',b,'bench',{mid('WOODCUTTING',b):2},2,10,'carpentry')
        recipe(f'REC_GRIP_{b:02}',mat('GRIP',b),'SK05',b,'bench',{mat('PLANK',b):1,mat('LEATHER',b):1},2,10,'joinery')
        recipe(f'REC_BLANK_{b:02}',mat('BLADE',b),'SK04',b,'forge',{mid('SMITHING',b):2,mid('FIREMAKING',b):1},1,14,'forging')
        recipe(f'REC_PLATE_{b:02}',mat('PLATE',b),'SK04',b,'forge',{mid('SMITHING',b):2,mid('FIREMAKING',b):1},2,14,'forming')
        recipe(f'REC_FITTING_{b:02}',mat('FITTING',b),'SK04',b,'forge',{mid('SMITHING',b):1},4,8,'fasteners')
        recipe(f'REC_BRICK_{b:02}',mat('BRICK',b),'SK05',b,'kiln',{mat('CLAY',b):3,mid('FIREMAKING',b):1},3,16,'ceramics')
        recipe(f'REC_GLASS_{b:02}',mat('GLASS',b),'SK05',b,'kiln',{mat('SAND',b):3,mid('FIREMAKING',b):1},2,18,'glasswork')
        recipe(f'REC_VESSEL_{b:02}',mat('VESSEL',b),'SK05',b,'kiln',{mat('CLAY',b):2,mid('FIREMAKING',b):1},4,12,'pottery')
        recipe(f'REC_EXTRACT_{b:02}',mat('EXTRACT',b),'SK11',b,'alembic',{mid('FORAGING',b):2},2,10,'extraction')
        recipe(f'REC_INK_{b:02}',mat('INK',b),'SK06',b,'inscription table',{mat('EXTRACT',b):1,mat('SAND',b):1},2,10,'inscription medium')
        for f,title,inputs in [
            ('TRAIL_MEAL',hide.split()[0]+' Trail Meal',{mat('PROTEIN',b):1,mid('FARMING',b):1}),
            ('GARDEN_MEAL',herb+' Garden Plate',{mid('FARMING',b):2,mid('FORAGING',b):1}),
            ('FEAST',timber+' Hearth Sharing Pot',{mat('PROTEIN',b):2,mid('FISHING',b):2,mid('FARMING',b):4,mat('VESSEL',b):1})]:
            item(mat(f,b),title,'meal',b,'Cooking','One meal slot: trail food improves out-of-combat travel, garden food improves incoming healing, and the sharing pot gives the standard health meal. Replacing food trades its benefit; effects do not stack.')
            recipe(f'REC_{f}_{b:02}',mat(f,b),'SK02',b,'hearth',inputs,5 if f=='FEAST' else 2,20 if f=='FEAST' else 8,'cuisine')
        for f,title in [('WARD_BREW','Ward Infusion'),('RECOVERY_BREW','Restorative Infusion')]:
            item(mat(f,b),herb+' '+title,'brew',b,'Alchemy','One preparation slot and shared potion cooldown; effect is defined in consumable_contracts.')
            recipe(f'REC_{f}_{b:02}',mat(f,b),'SK11',b,'alembic',{mat('EXTRACT',b):2,mat('VESSEL',b):1,mid('FARMING',b):1},2,12,'utility preparation')
    items.update({x['id']:x for x in newitems});recipes.update({x['id']:x for x in newrecipes})
    # Reassign actual existing records; retain equipment identities and statistics.
    for r in recipes.values():
        out=items[r['output']];b=min(10,out.get('material_band',max(1,(r['skill_level']-1)//10+1)));cat=out['category'];iid=out['id']
        if cat=='weapon':
            form=iid.split('_',2)[-1]
            if any(k in form for k in ['BOW','STAFF','FOCUS']):
                r.update(skill='SK05',station='bench',recipe_category='ranged and focus assembly',inputs={mat('PLANK',b):2,mat('CLOTH',b):1,mid('CRAFTING',b):1})
                if 'FOCUS' in form or 'STAFF' in form:r['inputs'][mid('GEMCUTTING',b)]=1
                if 'CROSSBOW' in form:r['inputs'][mat('FITTING',b)]=2
            else:
                r.update(skill='SK04',station='forge',recipe_category='weapon forging',inputs={mat('BLADE',b):2 if 'TWIN' in form or 'GREAT' in form else 1,mat('GRIP',b):1,mat('FITTING',b):1})
                if 'SHIELD' in form:r['inputs']={mat('PLATE',b):2,mat('PLANK',b):2,mat('LEATHER',b):1}
                if 'DEVICE' in form:r['inputs'][mid('ANIMA_TENDING',b)]=1
        elif cat=='armor':
            if iid.endswith(('MANTLE','GLOVES','BOOTS')):
                r.update(skill='SK05',station='bench',recipe_category='textile and leatherwork',inputs={mat('CLOTH',b):2,mat('LEATHER',b):2,mat('FITTING',b):1})
            else:r.update(skill='SK04',station='forge',recipe_category='armor forming',inputs={mat('PLATE',b):3,mat('CLOTH',b):2,mat('LEATHER',b):1})
            if iid.startswith('SENTINEL_'):r['inputs'][mid('ANIMA_TENDING',b)]=1
        elif cat=='tool':
            metaltool=any(iid.endswith('_'+x) for x in ['PICK','AXE','FIELD_KNIFE','FORAGE_SHEARS','FARMING_TROWEL'])
            r.update(skill='SK04' if metaltool else 'SK05',station='forge' if metaltool else 'bench',recipe_category='tools',inputs={mat('BLADE',b):1,mat('GRIP',b):1} if metaltool else {mat('PLANK',b):1,mat('FITTING',b):1,mat('CLOTH',b):1})
        elif cat=='building':
            form=iid.split('_',2)[-1]; inp={mat('PLANK',b):4,mat('FITTING',b):2}
            if form in ['FORGE','HEARTH','KILN','ANCHOR_PLATFORM','LAPIDARY_WHEEL']:inp={mat('STONE',b):8,mat('BRICK',b):4,mat('FITTING',b):2}
            if form in ['BED','CHAIR','ANIMAL_SHELTER']:inp[mat('CLOTH',b)]=3
            if form in ['WINDOW','DISPLAY_CASE','ALEMBIC']:inp[mat('GLASS',b)]=2
            if form in ['LAMP','INSCRIPTION_TABLE','FLOW_WORKSTATION','LIFT_FRAME']:inp[mid('ANIMA_TENDING',b)]=1
            if form=='PLANTER':inp={mat('CLAY',b):4,mat('PLANK',b):2}
            # Keep the explicitly agreed starter workbench cost and public bootstrap.
            if iid=='BUILD_01_WORKBENCH':inp={mid('WOODCUTTING',1):4,mid('SMITHING',1):1,mid('CRAFTING',1):1}
            r.update(inputs=inp,recipe_category='construction / '+form.lower().replace('_',' '))
        elif cat=='cloth':r.update(recipe_category='weaving',inputs={mat('FIBER',b):3})
        elif cat=='leather':r['recipe_category']='curing'
        elif cat=='rune':r['inputs'][mat('INK',b)]=1;r['recipe_category']='inscription'
        elif cat=='special ammunition':r['inputs']={mid('CRAFTING',b):1,mid('ALCHEMY',b):1};r['recipe_category']='special ammunition'
        r.setdefault('recipe_category',cat)
        r.update(material_tier=b,station_capability=r['recipe_category'],unlock_rule=r.get('story_requirement','Public recipe book at the listed skill level; preview earlier with unmet requirements.'),queue_contract='CRAFT_TRANSACTION_V1',failure_chance=0)
        r['revision']=REV
    # Prevent ordinary craft-to-vendor arbitrage using conservative known raw costs.
    costs={i:it['value_copper'] for i,it in items.items()}; producers=defaultdict(list)
    for r in recipes.values():producers[r['output']].append(r)
    for _ in range(20):
        changed=False
        for iid,rs in producers.items():
            c=min(sum(costs[x]*q for x,q in r['inputs'].items())/r['count'] for r in rs)
            if c<costs[iid]:costs[iid]=c;changed=True
        if not changed:break
    for iid in producers:items[iid]['vendor_purchase_cap_copper']=max(0,math.floor(costs[iid]*.20))
    save('items',list(items.values()));save('recipes',list(recipes.values()))
    names=[dict(id='NATIVE_'+x['id'],item=x['id'],name=x['name'],family=x['category'],material_band=x['material_band'],description=x['use'],authority=REV) for x in newitems]
    merge('native_resource_names',names)
    # Recipe lists on levels are authoritative joins, not stale copies of old ownership.
    unlocks=load('skill_unlocks')
    for u in unlocks:u['recipe_ids']=[r['id'] for r in recipes.values() if r['skill']==u['skill'] and r['skill_level']==u['level']]
    save('skill_unlocks',unlocks)
    consum=[]
    for it in items.values():
        if it['category'] not in ['meal','brew']:continue
        b=it.get('material_band',1);iid=it['id']
        effect={'max_health_percent':5+.5*b} if it['category']=='meal' else {'instant_restore_max_health_percent':20+b}
        duration=1200 if it['category']=='meal' else 0
        if 'TRAIL_MEAL' in iid:effect={'out_of_combat_movement_speed_percent':3+.2*b}
        if 'GARDEN_MEAL' in iid:effect={'incoming_healing_percent':3+.2*b}
        if 'WARD_BREW' in iid:effect={'incoming_elemental_damage_reduction_percent':3+.2*b};duration=180
        if 'RECOVERY_BREW' in iid:effect={'restore_max_health_percent_over_6_seconds':30+b};duration=6
        consum.append(dict(id='USE_'+iid,item=iid,effect=effect,duration_seconds=duration,shared_cooldown_seconds=60 if it['category']=='brew' else 0,stack_group='meal' if it['category']=='meal' else 'potion',refresh='Replace the same slot after confirmation; never add two meal maxima or concurrent potion effects.',death='Clear active effect; retain original cooldown deadline.',use_time_seconds=3 if it['category']=='meal' else 0,combat_use=it['category']=='brew',receipt='Consume one item once at accepted use; interrupted meal before commit consumes nothing.',revision=REV))
    save('consumable_contracts',consum)
    return items,recipes

def sources(items):
    natural=load('natural_wilderness_layout');patches=load('resource_patches');byid={r['id']:r for r in natural['records']};regions=load('regional_resource_tiers')
    tiers={r['region']:r['dominant_material_tiers'] for r in regions}
    family={'Fishing':('FISHING','SK01','FISHING_ROD'),'Mining':('MINING','SK03','PICK'),'Woodcutting':('WOODCUTTING','SK08','AXE'),'Foraging':('FORAGING','SK10','FORAGE_SHEARS'),'Hunting':('HUNTING','SK13','FIELD_KNIFE'),'Relic Recovery':('RELIC_RECOVERY','SK14','SURVEY_BRUSH')}
    pools=defaultdict(list)
    for n in natural['records']:
        if n['kind']=='resource':pools[(n['region'],n['activity'])].append(n)
    contracts=[];counts=Counter()
    for p in patches:
        if p['id'] not in byid:
            p.update(allocation_status='retired incompatible fishing candidate',replacement_policy='Use nearest approved public transport to an existing fishing region; do not invent local water.',active=False)
            continue
        n=byid[p['id']];rid=n['region'];activity=p['skill'];idx=counts[(rid,activity)];counts[(rid,activity)]+=1
        options=tiers[rid];b=options[idx%len(options)]
        # Experienced fishers return to real Stillwater water, rather than spawning
        # water in dry upper regions. Distinct schools preserve fixed identity.
        if activity=='Fishing' and rid=='R04':b=1+idx%10
        fam,sk,tool=family[activity];iid=mid(fam,b)
        assert iid in items,iid
        contract=dict(id=p['id'],region=rid,source_cell=p['cell'],x=n['x'],z=n['z'],biome=n['biome'],cluster=n['cluster'],output_item_id=iid,gathering_skill=sk,minimum_skill_level=level(b),material_tier=b,tool_rule={'required_family':tool,'minimum_band':1,'higher_band_effect':'2% faster per band after first, within global 30% cap; no resource unlock bypass'},yield_count=3 if activity in ['Mining','Woodcutting'] else 2 if activity in ['Hunting','Foraging'] else 1,seconds={'Mining':10,'Woodcutting':10,'Hunting':8,'Foraging':6,'Fishing':8,'Relic Recovery':12}[activity],xp=15+30*(b-1),ownership='Personal per-character depletion; nearby players do not steal reserved yield.',renewal_seconds=300,renewal_condition='Out of combat; do not pop visible mature growth into existence within 20m. Depletion timestamp persists.',placement_status='Terrain-conditioned 2D candidate; exact ground, approach and visibility remain blockout tests.',supporting_source_ids=[],revision=REV)
        if activity=='Relic Recovery':contract.update(renewal_seconds=0,renewal_condition='Finite contextual discovery; renewable practice uses issued workshop samples, never respawns the same civic evidence.')
        if activity=='Hunting':contract['extra_outputs']={mat('PROTEIN',b):1};contract['renewal_condition']='Finite carcass receipt. Later habitat renewal represents a different animal; never clone a killed individual.'
        contracts.append(contract)
        p.update(active=True,region=rid,x=n['x'],z=n['z'],biome=n['biome'],material_bands=[b],output_item_id=iid,gathering_skill=sk,minimum_skill_level=level(b),tool_rule=contract['tool_rule'],renewal=contract['renewal_condition'],ownership=contract['ownership'],exact_transform_status='candidate only',design_contract=p['id'])
        p['yield']=contract['yield_count']
    save('resource_patches',patches);save('resource_node_contracts',contracts)
    src=[]
    rawcats={'fish','ore','timber','herb','hide','relic','rough gem','seed','fiber','stone','clay','sand','protein'}
    bandregion={1:'R01',2:'R02',3:'R02',4:'R02',5:'R04',6:'R05',7:'R07',8:'R08',9:'R09',10:'R11'}
    for it in items.values():
        if it['category'] not in rawcats:continue
        iid=it['id'];b=it.get('material_band',1);cat=it['category'];rid=bandregion[b]
        nodes=[n['id'] for n in contracts if n['output_item_id']==iid or iid in n.get('extra_outputs',{})]
        skill={'fish':'SK01','ore':'SK03','timber':'SK08','herb':'SK10','hide':'SK13','relic':'SK14','rough gem':'SK03','seed':'SK10','fiber':'SK10','stone':'SK03','clay':'SK03','sand':'SK03','protein':'SK13'}[cat]
        if cat=='fish':rid='R04' if b>=5 else bandregion[b]
        activity='Foraging' if cat in ['seed','fiber'] else 'Mining' if cat in ['rough gem','stone','clay','sand'] else None
        if activity and not nodes:
            choices=[n for n in contracts if n['region']==rid and n['gathering_skill']==('SK10' if activity=='Foraging' else 'SK03')]
            if not choices:choices=[n for n in contracts if n['gathering_skill']==('SK10' if activity=='Foraging' else 'SK03') and n['material_tier']==b]
            chosen=choices[(b+len(cat))%len(choices)];nodes=[chosen['id']];rid=chosen['region']
        method='Fixed output school or harvest node' if cat in ['fish','ore','timber','herb','hide','protein'] else {
            'rough gem':'Select visible crystal pocket at the seam: one guaranteed rough gem for a 20-second extraction. Ordinary ore retains its optional 20% bonus.',
            'seed':'Select mature seed heads: one guaranteed matching seed for a 12-second harvest. Ordinary herbs retain their optional 25% bonus.',
            'fiber':'Select native fibrous growth beside the designated plant patch; three fiber per eight-second harvest.',
            'stone':'Collect exposed stable quarry fragments beside the permitted seam; three stone per eight-second extraction.',
            'clay':'Collect the marked sediment tray at the quarry wash station, supplied from this deposit; two clay per twelve-second separation. Never assumed on a dry cliff face.',
            'sand':'Screen native mineral grit at the deposit wash station; three grit per twelve-second separation.',
            'relic':'Complete a three-step context, brace and record commission at the public custodian station; one tradeable salvage fitting from issued non-civic material after 45 seconds. No sale of memorials.'}[cat]
        src.append(dict(id='SOURCE_'+iid,item=iid,region=rid,tier=b,skill=skill,skill_level=level(b),node_ids=nodes,site_anchor=rid,method=method,guaranteed=True,count=3 if cat in ['fiber','stone','sand','ore','timber'] else 2 if cat in ['hide','clay','herb'] else 1,respawn_seconds=300 if cat!='relic' else 60,main_story_gate=False,permission='Only marked permitted resources. Protected architecture and civic evidence excluded.',fallback='Public material exchange sells this ordinary input at catalog value; trade is optional.',survey_status='Linked habitat or public-service design location; precise subnode transform unverified.',revision=REV))
        for n in contracts:
            if n['id'] in nodes:n['supporting_source_ids'].append('SOURCE_'+iid)
    # Resolve six impossible local-water markers through an explicit source link.
    migrations=[]
    for p in patches:
        if p.get('active') is False:
            rid='R06' if p['cell']=='CELL_68' else 'R08';b=7 if rid=='R06' else 8
            migrations.append(dict(id='RETIRE_'+p['id'],old_id=p['id'],status='Retained searchable provenance, no physical node',replacement_source='SOURCE_'+mid('FISHING',b),route='Public travel back to Stillwater visitor quay; use the marked expert shoreline school. No personal flight or submerged-city discovery needed.',reason='No suitable local water in the current proposed region envelope.'))
    save('resource_node_contracts',contracts);save('material_acquisition',src);save('resource_retirements',migrations)
    return contracts,src

def dungeons():
    ds=load('dungeons');dm={d['id']:d for d in ds};rooms=load('dungeon_rooms');edges=load('dungeon_room_connections');placements=load('placements');graves=load('gravesite_candidates');loot=load('loot_tables')
    detail={
      'D13':('CR001','Rootwarden Ruvashi',[(32,9,24),(48,12,22),(18,8,16),(42,18,36)],[(0,0,0),(39,-6,17),(24,-3,39),(77,-10,31)],'Root dust rises and the head lowers for 1.8s; dash 12m along a fixed 3m lane, then recover for 2.5s. Sidestep, guard or use the outer refuge. At 65% add one juvenile every 25s, cap two; At 30% two sequential rushes separated by 1.5s. No unavoidable overlap.', 'Food disturbed by runoff has drawn a territorial brood below the orchard. Restore the bypass and leave its nesting cavity intact.'),
      'D14':('CR007','Quay Zhesvara',[(36,12,26),(54,18,30),(22,10,18),(52,22,42)],[(0,0,0),(30,-8,38),(59,-4,20),(73,-12,69)],'Steam vents hiss for 2s with a white rim and sound cue; only one 90-degree sector erupts for 3s. Creature charges after a 1.6s shoulder tell; recover 3s after striking a guarded pillar. At 65% alternate vent and charge; At 30% add a second vent only after the first ends. A manual lever is usable by every class.', 'Maintenance staff isolated a damaged countercurrent chamber. Clear it without interrupting the working quay or stealing civic records.'),
      'D15':('CR017','Ashplate Crucible Keeper',[(44,16,32),(60,18,26),(25,12,20),(64,24,54)],[(0,0,0),(47,-7,22),(28,-3,52),(88,-15,57)],'A 2.2s glowing joint windup precedes a 120-degree slam; retreat behind the shoulder. Cooling shutters vent for 4s every 20s with 3s warning; two dry corridors remain. At 65% a charge opens a joint for 4s. At 30% cycle both patterns with at least 2s recovery, never seal both corridors. Regular damage always works; breaking a plate speeds the clear.', 'Refuge craftspeople need their abandoned foundry made safe. Local marauders and a territorial beast are individual threats; this does not turn all orcs into enemies.'),
      'D16':('CR012','Seamwalker Collector',[(30,12,24),(52,16,28),(24,12,24),(48,22,42)],[(0,0,0),(34,-5,27),(12,-9,52),(65,-13,58)],'A 2s resonant pulse marks a 6m ring, then a 1s seam slam; move beyond the rim. The exposed seam lasts 3s. At 65% two inert collectors alternate warnings, never overlap across the whole floor. At 30% the beast repeats its slam after a visible 1.5s reset. Supplied isolation controls stop one collector; no Anima skill required.', 'Authorized crews inspect one isolated service spur. Its scavengers are native animals, not Little Sentinels. Work opens no access to Mother’s later deployment.')}
    additions=load('zone_content_additions')
    for a in additions:
        did=a['id'];cr,boss,sizes,centers,mechanics,story=detail[did]
        d=dict(id=did,name=a['name'],levels=a['levels'],sequence=' → '.join(r.split(':')[0] for r in a['rooms']),minor_threats=story,boss_creature=cr,boss_name=boss,first_teach=mechanics,optional_depth=a['rooms'][2],solo=True,party=True,checkpoints=['entrance','secured mid-route','pre-boss'],boss_health_multiplier=10 if did=='D13' else 12,boss_damage_multiplier=1.3 if did=='D13' else 1.4,reset='Failed room on wipe; preserve documented records, opened return routes and claimed receipts.',loot=a['reward'],replay='Later ordinary inhabitants; named first-clear narrative is not repeated. Unique clear available in explicit recollection.',boss_phases=[{'hp':'100–65%','objective':mechanics.split('At 65%')[0]},{'hp':'65–30%','objective':mechanics.split('At 65%')[1].split('At 30%')[0]},{'hp':'30–0%','objective':mechanics.split('At 30%')[1]}],entry=a['entry'],region=a['region'],main_story_gate=False,skill_options=a['skill_options'],revision=REV)
        dm[did]=d
        if did=='D15':
            # Fire Country is explorable well before its 89–94 main arc.
            # Supply a genuinely earlier optional mode, not a level-94 wall.
            d['levels']=[71,94]
            d['variants']=[dict(id='D15_SURVEY',name='Refuge survey',levels=[71,78],encounter_level=74,material_tier=8,access='Public refuge expedition; no MQ18 completion required.',boss='A smaller territorial ashplate, with the same readable base tells and no final paired vent cycle.',rooms=['D15_ROOM01','D15_ROOM02','D15_ROOM03','D15_ROOM04']),dict(id='D15_RECLAIM',name='Foundry reclamation',levels=[89,94],encounter_level=91,material_tier=10,access='Visible optional harder expedition when prepared; main demon rescue remains separate.',boss='Later larger inhabitant with all three authored phases; not the already defeated survey individual.',rooms=['D15_ROOM01','D15_ROOM02','D15_ROOM03','D15_ROOM04'])]
            d['variant_rule']='Select mode and preview level/rewards at entry; freeze for the attempt. No automatic player-level scaling or duplicate first-clear story.'
        for j,description in enumerate(a['rooms'],1):
            rooms=[r for r in rooms if r['id']!=f'{did}_ROOM{j:02}']
            rooms.append(dict(id=f'{did}_ROOM{j:02}',dungeon=did,name=description.split(':')[0],local_center=centers[j-1],size_m=sizes[j-1],visual_landmark=description,interaction=description.split(':',1)[-1],continuity_detail=story,entry_width_m=6,minimum_combat_clearance_m=10,optional=j==3,dressing='Readable occupied or abandoned work traces and contextual possessions outside fight lanes; use the regional culture.',light='Readable floor, warning rim, shelter silhouette and sound cue; no color-only mechanic.',layer='Authored interior design offsets, not surveyed terrain.',encounter={'ordinary_packs':0 if j in [1,3] else 2 if j==2 else 0,'pack_size':2 if did=='D13' else 3,'family':cr,'boss':j==4},skill_fallback='Supplied part and reachable manual control; optional skill awards only its own practice/material bonus.',revision=REV))
        edges=[e for e in edges if e['dungeon']!=did]
        for j,(fr,to) in enumerate([(1,2),(2,3),(2,4),(4,1)],1):edges.append(dict(id=f'{did}_EDGE{j:02}',dungeon=did,origin=f'{did}_ROOM{fr:02}',destination=f'{did}_ROOM{to:02}',width_m=6,return_route='Last edge is a clear-triggered shortcut; side room is never required for the boss.',requires_clear=fr==4,geometry_status='Local topology only; fit passage curves during blockout.'))
        placements=[p for p in placements if p['id']!=did];placements.append(dict(id=did,name=a['name'],x=a['x'],y=None,z=a['z'],role='Optional regional dungeon entrance; separate authored interior',level=d['levels'],kind='dungeon',region=a['region'],authority=REV,collision_verified=False))
        gid='GRAVE_'+did;graves=[g for g in graves if g['id']!=gid];graves.append(dict(id=gid,region=a['region'],dungeon=did,anchor=did,name=a['name']+' sheltered memorial',type='dungeon grave',exact_transform=None,collision_verified=False,respawn_health_fraction=.25,purpose='Reachable physical respawn with a 20–60 second return target.',return_target=did,placement='Entrance shelter first; activate secured inner shelter without an optional skill gate.',map_rule='Reveal locally on use; no undiscovered map reveal.'))
        loot=[l for l in loot if l['id']!='LOOT_'+did];copy=dict(loot[0]);copy.update(id='LOOT_'+did,encounter=did);loot.append(copy)
        a.update(status='incorporated',catalog_id=did,boss=mechanics,entry=d['entry'],reason='Regional appropriate-level gap closed in the authoritative dungeon catalog; terrain and gameplay validation remain required.')
    # Explicit geographic resolution: the southern Foreign Quarter is a remote
    # service approach, not an accidental teleport or a moved city.
    dm['D07']['geography_contract']='GEO_FOREIGN_APPROACH';dm['D16']['geography_contract']='GEO_FOREIGN_APPROACH'
    save('geography_resolution',[dict(id='GEO_FOREIGN_APPROACH',surface_entrance='D07',surface_region='R01',story_region='R06',destination='D16',rule='D07 is the southern remote approach to the same old service network. After MQ11 clearance, a supervised freight transfer connects its secured terminal to the R06 public inspection platform. This is a separately loaded transit journey with an explicit departure prompt, not a continuous underground corridor drawn across the map.',return_rule='Free return to the last visited terminal; do not strand a visitor. D16 is an optional spur from the R06 platform; D11/Mother contact remains gated to MQ16.',discovery='World map labels surface entrance and remote destination separately. The first trip does not reveal unrelated underground space.',required_skill=None,personal_flight_required=False)])
    for name,rows in [('dungeons',list(dm.values())),('dungeon_rooms',rooms),('dungeon_room_connections',edges),('placements',placements),('gravesite_candidates',graves),('loot_tables',loot),('zone_content_additions',additions)]:save(name,rows)

def main():
    items,recipes=production();nodes,src=sources(items);dungeons()
    save('consolidation_revision',dict(id=REV,scope='Authored design only; no gameplay implementation or dispatch',items=len(items),recipes=len(recipes),active_resource_candidates=len(nodes),raw_material_sources=len(src),dungeons=len(load('dungeons')),backup='production/design-consolidation/pre-consolidation-2026-10-18.zip',authority='User: implement the proposed design consolidation',runtime_acceptance='Preserved, not run or promoted'))
    print(json.dumps(load('consolidation_revision')))
if __name__=='__main__':main()
