"""Join every skill/class level to usable design records and publish a portable book."""
from pathlib import Path
import csv,json,math
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    keys=list(dict.fromkeys(k for x in rows for k in x))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        for x in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in x.items()})

items=load('items');recipes=load('recipes');skills=load('skills');classes=load('classes')
abilities=load('class_abilities');nodes=load('class_tree_nodes');unlocks=load('skill_unlocks')
itemmap={i['id']:i for i in items};skillmap={s['id']:s for s in skills}
points=load('class_point_progression');curves=load('xp_curves')
recipe_output={r['output']:r for r in recipes}

# Friendly authored names for the existing tool families replace numbered placeholder labels.
metal=[itemmap[f'M_SMITHING_{i:02}']['name'].removesuffix(' Stock') for i in range(1,11)]
for item in items:
    if item['category']=='tool' and item['id'].startswith('TOOL_'):
        band=int(item['id'].split('_')[1]);form=item['id'].split('_',2)[2].replace('_',' ').title()
        item['name']=metal[band-1]+' '+form
    if item['category']=='armor':
        item['base_power']=0
        item['combat_contribution']='Armor contributes mitigation; weapon power and explicit eligible enhancements contribute attack rating.'

mastery=[]
for skill in skills:
    iid='MASTERY_'+skill['id']
    if iid not in itemmap:
        item=dict(id=iid,name=skill['name']+' Mastery Crest',category='cosmetic certificate',equip_level=1,value_copper=0,source='Reach '+skill['name']+' level 100',use='Optional visible skill achievement; no extra combat power or main-story access.',stack=1,tradeable=False,pvp_eligible=False,skill_requirement={skill['id']:100},collection='Achievement unlock persists; reclaim its cosmetic display if the physical token is discarded, with no sale value or duplicate reward.')
        items.append(item);itemmap[iid]=item
    mastery.append(dict(id='REWARD_'+skill['id']+'_100',skill=skill['id'],level=100,item=iid,count=1,claim='Once per character at level one hundred in this skill; save pending claim if inventory is full.',power='cosmetic only',repeat=False))
save('items',items);save('skill_mastery_rewards',mastery)

activity_text={
'Fishing':('Observe a native aquatic habitat, choose suitable equipment/bait and complete a catch.','Catch and identify one legitimate native aquatic resource; a cancelled attempt does not consume a completed reward.','FISHING_ROD','Use permitted landing access; do not require the underwater homeland to begin fishing.'),
'Cooking':('Choose a known dish, prepare its listed native ingredients and finish the cook.','Committed recipe completion; each batch uses its actual output count and recipe XP.','COOKING_KIT','Family and public hearths provide first access; no mandatory hunger meter is added by this activity.'),
'Mining':('Read a marked deposit, recover its material and leave a safe face.','Successfully recover a permitted yield; repeated tool swings into an exhausted node give no XP.','PICK','A deposit name does not imply Earth mineral chemistry. Civic structures are not mineable nodes.'),
'Smithing':('Prepare heat and native mineral stock, then shape the selected component.','Finish the recorded recipe; heat interaction changes pacing without random ingredient deletion.','FIRE_KIT','Public forge access precedes private forge ownership.'),
'Crafting':('Select an assembly, equipment or building recipe; preview all parts and complete it.','Committed recipe output or supported construction stage, once per completed result.','FIELD_KNIFE','Building, woodworking, textiles and leather assemblies are recipe categories within Crafting, not extra tiles.'),
'Runecraft':('Prepare an inscription blank and apply the chosen native Anima pattern.','Complete a valid inscribed output, with recipe XP recorded once.','INSCRIPTION_KIT','Existing gems and runes remain freely swappable; training does not introduce destructive removal.'),
'Gemcutting':('Identify native rough crystal, choose its functional cut and complete the piece.','Commit a completed cut; inspect-only and cancelled actions grant no repeated completion XP.','LAPIDARY_KIT','A rough native crystal has its own resource identity; do not substitute an Earth gemstone name.'),
'Woodcutting':('Identify a permitted harvest stand and recover useful native timber.','Successfully collect a mature permitted yield.','AXE','World Tree branches and inhabited support trees are protected. Visible giant trees are not all resource nodes.'),
'Firemaking':('Prepare a fuel recipe or complete a controlled fire-use task.','Award for fuel preparation or the finite completed service, not repeated extinguish/relight packets.','FIRE_KIT','The current game has no item durability/repair bill; fuel use does not add one.'),
'Foraging':('Identify native mature growth and harvest the useful part.','Receive an actual permitted harvest; no hidden random poison roll.','FORAGE_SHEARS','Identification uses form and habitat in addition to color; leave regrowth visible.'),
'Alchemy':('Combine prepared native extracts and stabilize the selected mixture.','Complete the recipe batch once; cancelling before commitment returns reserved ingredients.','COOKING_KIT','A public alembic provides first access. Do not create a class restriction on ordinary alchemy.'),
'Farming':('Prepare a cultivated plot, sow, tend with suitable water and harvest.','Award from completed growth/harvest stages with per-crop state, not repeated water spam.','FARMING_TROWEL','Irrigation affects growth pace; offline time does not randomly destroy crops or demand rent.'),
'Hunting':('Read a lawful native territory, identify the animal and resolve the assigned hunt or sample.','Record legitimate fieldwork and a finite harvest; the same carcass cannot be claimed repeatedly.','FIELD_KNIFE','Nonlethal observation/sample jobs are possible. This skill does not replace class combat XP or require killing every unusual animal.'),
'Relic Recovery':('Survey context, uncover in layers, brace and document the find before lifting.','Complete a documented recovery/work stage once; repeatedly picking up the same relic gives no XP.','SURVEY_BRUSH','Essential history stays on the main path; custodial records are not freely saleable loot.'),
'Anima Tending':('Measure a flow, create a safe bypass and repair a bounded problem.','Complete a legitimate service or supervised practice task; do not reward sabotaging and repairing the same live pipe.','TENDING_GAUGE','Maintain circulation without undoing permanent transformations. Public practice provides safe repeatable training.'),
'Agility':('Read a visible traverse and complete its checkpoints using the supported movement.','Complete a verified optional route or practice lap; teleporting over checkpoints gives no credit.','', 'Main routes retain accessible alternatives. Formal climbing belongs to the later elven introduction; starter ledges do not silently grant that unlock.'),
'Beastkeeping':('Observe an eligible willing animal, meet a real care need and practice handling.','Complete a care/training cycle with its recorded need state; repeated feeding an already satisfied animal gives no farming loop.','', 'Keep two active companions. Care actions do not bypass ownership, habitat or unwilling-player movement rules.')}
activity=[]
for skill in skills:
    action,xp,tool,guard=activity_text[skill['name']]
    tools=[i['id'] for i in items if tool and i['id'].startswith('TOOL_') and i['id'].endswith('_'+tool)]
    activity.append(dict(id='ACTIVITY_'+skill['id'],skill=skill['id'],name=skill['name'],loop=action,xp_award=xp,tools=tools,work_location=skill['station'],guard=guard,recipe_xp='Use each recipe xp value where a recipe produces the output.',field_xp='For nonrecipe actions start at 15 + 30*(material band-1) XP per legitimate yield/task, subject to effort and route tests; a route/task defines its band explicitly.',repeat='Finite objects save completion; renewable mature harvests and supervised repeatable practice remain trainable.',main_story_required=False))
save('skill_activity_specs',activity)

skillrows=[]
for u in unlocks:
    skill=skillmap[u['skill']];level=u['level'];band=min(10,(level-1)//10+1)
    exact=[r['id'] for r in recipes if r['skill']==u['skill'] and r['skill_level']==level]
    family_ids=[i['id'] for i in items if i['id'].startswith('M_') and i.get('source')==skill['name'] and i.get('material_band')==band]
    reward=[r['item'] for r in mastery if r['skill']==u['skill'] and r['level']==level]
    xp=next(x for x in curves if x['track']=='general' and x['level']==level)
    utility=[a['id'] for a in load('skill_utility_actions') if a['skill']==u['skill'] and a['level']==level]
    skillrows.append(dict(id=u['skill']+f'_BOOK_{level:03}',skill=u['skill'],level=level,unlock=u['unlock'],family=u['family'],new_recipe_ids=exact,new_utility_ids=utility,family_item_ids=family_ids if level%10==1 else [],reward_item_ids=reward,recipe_count_at_level=len(exact),available_recipe_count=sum(r['skill']==u['skill'] and r['skill_level']<=level for r in recipes),cumulative_xp=xp['cumulative_xp'],xp_to_next=xp['to_next'],activity_id='ACTIVITY_'+u['skill'],unlock_kind='mastery' if level==100 else 'field technique' if utility else 'recipe' if exact else 'new family' if level%10==1 else 'practice/refinement',class_level_gate=None))
save('skill_level_book',skillrows)

gear=[i for i in items if i['category'] in ['weapon','armor','accessory','jewelry','shield','offhand']]
indices=[];classlevels=[]
for c in classes:
    eligible=[i for i in gear if 'all' in i.get('allowed_classes',['all']) or c['name'] in i.get('allowed_classes',[])]
    for item in eligible:
        indices.append(dict(id=c['id']+'_'+item['id'],class_id=c['id'],item=item['id'],level=item['equip_level'],recipe_ids=[r['id'] for r in recipes if r['output']==item['id']],source=item['source']))
    for level in range(1,101):
        p=next(x for x in points if x['level']==level)
        xp=next(x for x in curves if x['track']=='class' and x['level']==level)
        classlevels.append(dict(id=c['id']+f'_LEVEL_{level:03}',class_id=c['id'],level=level,base_max_health=100+24*(level-1),base_attack_rating=12+4*(level-1),resource_max=c['resource_max'],signature_ids=[a['id'] for a in abilities if a['class_id']==c['id'] and a['kind']=='signature' and a['level']==level],available_tree_node_ids=[n['id'] for n in nodes if n['class_id']==c['id'] and n['level']==level],point_grant=p['grant'],points_earned=p['cumulative'],new_gear_ids=[i['id'] for i in eligible if i['equip_level']==level],upgrade_recipe_ids=[u['id'] for u in load('upgrade_recipes') if u['character_level']==level],cumulative_xp=xp['cumulative_xp'],xp_to_next=xp['to_next'],rule='Tree availability requires spending points; eligible gear still needs acquisition. General skills retain independent levels.'))
save('class_equipment_index',indices);save('class_level_book',classlevels)

# Build a standard acquisition path without counting shared component batches twice.
paths=[]
for root in recipes:
    chosen=dict(recipe_output);chosen[root['output']]=root
    order=[];seen=set();active=set()
    def visit(i):
        if i in active:raise ValueError('recipe cycle '+i)
        if i in seen:return
        active.add(i)
        if i in chosen:
            for j in chosen[i]['inputs']:visit(j)
        active.remove(i);seen.add(i);order.append(i)
    visit(root['output'])
    demand={root['output']:root['count']};raw={};steps=[];levels={};stations=set()
    for iid in reversed(order):
        amount=demand.get(iid,0)
        if not amount:continue
        rec=chosen.get(iid)
        if not rec:raw[iid]=amount;continue
        batches=math.ceil(amount/rec['count'])
        steps.append(dict(recipe=rec['id'],batches=batches,produced=batches*rec['count'],required=amount,surplus=batches*rec['count']-amount))
        levels[rec['skill']]=max(levels.get(rec['skill'],0),rec['skill_level']);stations.add(rec['station'])
        for j,n in rec['inputs'].items():demand[j]=demand.get(j,0)+n*batches
    paths.append(dict(id='PATH_'+root['id'],recipe=root['id'],output=root['output'],output_count=root['count'],raw_inputs=raw,minimum_skill_levels=levels,stations=sorted(stations),preparation_steps=list(reversed(steps)),method='One standard all-self-produced route using the catalog recipe per component. Purchased/traded components can replace preparatory steps; this is not a mandatory profession checklist.'))
save('crafting_paths',paths)

payload={n:load(n) for n in ['classes','class_abilities','class_interaction_contracts','class_tree_nodes','class_point_progression','class_level_book','class_equipment_index','class_build_examples','skills','skill_level_book','skill_activity_specs','skill_utility_actions','skill_mastery_rewards','items','recipes','crafting_paths','upgrade_recipes','enhancements','rarity_rules','equipment_affixes','status_effects','status_rules','native_resource_names','native_creature_names']}
data=json.dumps(payload,ensure_ascii=False).replace('</','<\\/')
page=(R/'skill_book_template.html').read_text(encoding='utf-8').replace('/*BOOK_DATA*/',data)
page=page.replace("p(rows.length+' recipes. Supporting skills", "p(rows.length+' recipe'+(rows.length===1?'':'s')+'. Supporting skills")
page=page.replace("step.batches+' batch(es) of '","step.batches+' '+(step.batches===1?'batch':'batches')+' of '")
page=page.replace('24 tree nodes from the earlier baseline become 28 with the new support options.','Each class has 28 tree nodes, including the new support options.')
page=page.replace("['status','Buffs and auras']]","['status','Buffs and auras'],['interactions','Combos and triggers']]")
page=page.replace("fields({resource_cost:a.resource_cost", "fields({activation:a.activation_mode,priming_window_seconds:a.priming_window_seconds,resource_cost:a.resource_cost")
page=page.replace("fields({activation:a.activation_mode", "fields({targeting:a.targeting_policy,activation:a.activation_mode")
page=page.replace("function renderContent(){let box=$('#content');box.replaceChildren();", "function renderContent(){let box=$('#content');box.replaceChildren();if(tab==='interactions'){for(let row of D.class_interaction_contracts.filter(r=>r.class_id===selected.id&&match(r))){let c=card(row.name,row.contract);p(row.test,c);box.append(c)}return}")
page=page.replace("p('Total track XP: '+r.cumulative_xp", "if(r.class_id)p('Base health: '+r.base_max_health+'. Base attack rating: '+r.base_attack_rating+'. Resource maximum: '+r.resource_max+'.',d);p('Total track XP: '+r.cumulative_xp")
(R/'Skill-Book.html').write_text(page,encoding='utf-8')

doc='''# Skills classes and crafting through level one hundred

The [interactive skill book](Skill-Book.html) joins every class and general skill to its full level list. Choose any of the seven classes or seventeen general-skill tiles. Search by name, choose a level range and open the record for its full details. Each record uses the same IDs as the campaign, material, equipment and recipe catalogs.

## What each class entry shows

All 24 techniques, their unlock levels, whether they are free signatures or optional point purchases, rank rules, resource costs, cooldowns, ranges and targets. Separate panels show tree nodes, all one hundred class-level entries, eligible equipment and its crafting recipes, and three editable fifty-point example builds. The examples are comparison starting points, not required specializations. Buffs, auras and debuffs have structured timers and stacking rules in [the support chapter](35-Class-Builds-Buffs-and-Auras.md).

Overall level remains class level, with the main HUD XP bar. General skill levels do not silently replace it. Class switching retains the overall level and earned points, replaces the old tree and requires the established paid city trainer. Merely reaching a node level does not spend its point or automatically equip its spell.

## What each general skill entry shows

All one hundred level entries, exact recipes unlocked at that level, the current native material family, XP to the next level, the action that earns XP, applicable tools and work location. A level that improves existing practice is identified as practice instead of pretending to add a new unique item. Level one hundred awards a cosmetic mastery crest without adding an exclusive story power.

Recipe cards name every input and quantity, show station, skill and level, time, output count, XP and failure rule. The all-self-produced path expands shared components with correct batch counts, lists raw inputs and supporting skill requirements, and distinguishes that optional route from buying components. This keeps multi-skill depth without requiring every profession for a main quest.

## Equipment and customization

Class gear lists expose eligible weapons and shared armor, item level, native material family, base power/armor, acquisition route and recipe. Rarity, upgraded tier and equip level remain separate. Affix budgets, freely reusable enhancements and tier upgrade recipes stay linked to the same item instances. Equipment labels and recipe material names follow [the original-world naming rules](33-Native-Names-and-Materials.md).

## Coverage and use

The data contains 700 class-level rows and 1,700 general-skill-level rows. The crafting-path catalog covers every recorded recipe, including workstations and structures as well as equipment, consumables, textiles, care goods and enhancements. Exact recipe quantities, XP, cast timing and numerical balance are adjustable test values. A clickable record is a design reference for building and later playtests; it does not establish that the balance has been measured.

Tables: [class levels](data/class_level_book.csv), [skill levels](data/skill_level_book.csv), [class gear](data/class_equipment_index.csv), [skill actions](data/skill_activity_specs.csv), [crafting paths](data/crafting_paths.csv), [mastery rewards](data/skill_mastery_rewards.csv) and [build examples](data/class_build_examples.csv).
'''
(R/'34-Skills-Classes-and-Crafting-to-One-Hundred.md').write_text(doc,encoding='utf-8')
print(f'Skill book: {len(classlevels)} class levels, {len(skillrows)} skill levels, {len(indices)} class-equipment links and {len(paths)} full crafting paths.')
