from pathlib import Path
import json,re,math,hashlib
R=Path(__file__).parent;D=R/'data';G=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
checks=[];errors=[]
def check(name,condition,detail=''):
 checks.append(dict(name=name,passed=bool(condition),detail=detail))
 if not condition:errors.append(name+': '+detail)
allsets={p.stem:json.loads(p.read_text(encoding='utf-8')) for p in D.glob('*.json')}
for name,rows in allsets.items():
 if isinstance(rows,list) and rows and all(isinstance(r,dict) and 'id' in r for r in rows):
  ids=[(r['catalog'],r['id']) if name=='living_world_location_coverage' else r['id'] for r in rows];check(name+' unique ids',len(ids)==len(set(ids)))
items={r['id']:r for r in load('items')};skills={s['id']:s for s in load('skills')};npcs={n['id']:n for n in load('npcs')};regions={r['id']:r for r in load('regions')}
check('seven classes',len(load('classes'))==7)
check('fifty class tree points',sum(r['grant'] for r in load('class_point_progression'))==50 and load('class_point_progression')[-1]['cumulative']==50)
check('seven peoples',len(load('peoples'))==7)
check('seventeen general skills',len(skills)==17)
for skill in skills:
 levels=[u['level'] for u in load('skill_unlocks') if u['skill']==skill]
 check(skill+' full level coverage',sorted(levels)==list(range(1,101)))
for track in ['class','general']:
 rows=[r for r in load('xp_curves') if r['track']==track]
 check(track+' XP monotonic',all(b['cumulative_xp']>a['cumulative_xp'] for a,b in zip(rows,rows[1:])))
 check(track+' XP arithmetic',all(a['cumulative_xp']+a['to_next']==b['cumulative_xp'] for a,b in zip(rows,rows[1:])))
for recipe in load('recipes'):
 check(recipe['id']+' output exists',recipe['output'] in items)
 check(recipe['id']+' inputs exist',all(i in items and n>0 for i,n in recipe['inputs'].items()))
 check(recipe['id']+' skill exists',recipe['skill'] in skills and 1<=recipe['skill_level']<=100)
graph={r['output']:list(r['inputs']) for r in load('recipes')}
visiting=set();done=set()
def visit(i):
 if i in visiting:return False
 if i in done:return True
 visiting.add(i)
 result=all(visit(j) for j in graph.get(i,[]));visiting.remove(i);done.add(i);return result
check('no self-funding recipe cycle',all(visit(i) for i in graph))
for row in load('vendor_stock'):
 check(row['id']+' valid item',row['item'] in items)
 if row.get('required_item'):check(row['id']+' valid exchange',row['required_item'] in items and row['required_count']>0)
 check(row['id']+' no free reward claim',not row['item'].startswith('BOSS_TOKEN_'))
 check(row['id']+' no free equipment',row['price_copper']>0 or bool(row.get('required_item')))
check('vendor actor references',all(v['actor'] in npcs for v in load('vendors')))
vendorids={v['id'] for v in load('vendors')}
check('stock vendor references',all(s['vendor'] in vendorids for s in load('vendor_stock')))
check('all mounts have storefronts',all(any(s['item']==m['id'] for s in load('vendor_stock')) for m in load('mounts')))
check('first ground and flying mounts require quest and payment',len(load('mount_acquisition_rules'))==2 and all(r['requires_mount_quest'] and r['requires_substantial_payment'] for r in load('mount_acquisition_rules')) and next(m for m in load('mounts') if m['id']=='MOUNT08')['requires_quest_completion'])
check('approved riding milestones 20 45 65',{r['id']:r['overall_level'] for r in load('licenses')}=={'LICENSE_GROUND':20,'LICENSE_ADVANCED':45,'LICENSE_FLIGHT':65})
check('first flight is in the elven hub before late Asgard',any(s['item']=='MOUNT07' and s['vendor']=='VENDOR_FLIGHT_ELVEN' and s.get('acquisition_rule')=='MOUNT_ACQUIRE_FIRST_FLIGHT' for s in load('vendor_stock')) and next(m for m in load('mounts') if m['id']=='MOUNT07')['license_level']==65 and next(v for v in load('vendors') if v['id']=='VENDOR_FLIGHT_ELVEN')['region']=='R05')
ridequests={q['id']:q for q in load('riding_quests')}
check('five riding service quests outside retained side quest count',len(ridequests)==5 and all(not q['main_gate'] and q['skill_gate'] is None for q in ridequests.values()))
check('nineteen concrete riding stages',len(load('riding_quest_stages'))==19 and all(s['quest'] in ridequests and s['actor'] in npcs and not s['loan_grants_ownership'] for s in load('riding_quest_stages')))
check('riding quest prerequisites exist and actors are valid',all(q['actor'] in npcs and all(p in ridequests for p in q['prerequisites']) for q in ridequests.values()))
check('flight quests start at sixty-five without main-story prerequisites',all(ridequests[q]['level']==65 and all(p.startswith('QFLY') for p in ridequests[q]['prerequisites']) for q in ['QFLY01','QFLY02','QFLY03']))
check('flight stages sequential within quest',all([s['order'] for s in load('riding_quest_stages') if s['quest']==q]==list(range(1,len([s for s in load('riding_quest_stages') if s['quest']==q])+1)) for q in ridequests))
flightislands={i['id']:i for i in load('islands')}
check('flight landings preserve eligible installed anchors',len(load('flight_training_landings'))==3 and all(l['island'] in flightislands and flightislands[l['island']]['level']<=65 and not flightislands[l['island']].get('requires') and all(l['source_anchor'][k]==flightislands[l['island']][k] for k in ['x','y','z']) and l['local_landing_transform'] is None and not l['collision_verified'] for l in load('flight_training_landings')))
check('flight route forms a complete three-island circuit',[(r['start'],r['end']) for r in load('flight_training_routes')]==[('ISLAND_12','ISLAND_19'),('ISLAND_19','ISLAND_13'),('ISLAND_13','ISLAND_12')])
check('flight license and ownership use personal qualification',next(l for l in load('licenses') if l['id']=='LICENSE_FLIGHT')['quest']=='QFLY03' and next(r for r in load('mount_acquisition_rules') if r['id']=='MOUNT_ACQUIRE_FIRST_FLIGHT')['loan_grants_ownership'] is False)
death=load('death_recovery_rules')[0]
check('approved gravesite health and no loss',death['respawn_health_fraction']==.25 and all(death[k] for k in ['retain_inventory','retain_equipment','retain_xp']) and not death['corpse_retrieval'] and death['currency_loss']==death['repair_bill']==0)
check('one regional and one dungeon gravesite brief per destination',len(load('gravesite_candidates'))==len(regions)+len(load('dungeons')) and all(g['exact_transform'] is None and not g['collision_verified'] for g in load('gravesite_candidates')))
check('gravesite region and dungeon references valid',all(g.get('region') in regions or g.get('dungeon') in {d['id'] for d in load('dungeons')} for g in load('gravesite_candidates')))
check('all regions keep their authored bands',len(load('world_level_policy'))==11 and all(r['region'] in regions and r['band']==regions[r['region']]['level'] for r in load('world_level_policy')))
check('nineteen new design acceptance cases',len(load('review_resolution_acceptance'))==19)
check('four typed review runtime contracts',len(load('review_runtime_contracts'))==4 and all(r['fields'] and r['authority'] and r['persistence'] and r['existing_ui'] for r in load('review_runtime_contracts')))
opening_beats=load('opening_build_beats')
opening_stageids={f'{q}_{i:02}' for q in ['MQ01','MQ02'] for i in range(1,7)}
opening_sceneids={s['id'] for s in load('opening_scenes')}
opening_siteids={s['id'] for s in load('opening_build_sites')}
known_flags=set()
for beat in opening_beats:
 check(beat['id']+' reachable prerequisites',set(beat['requires_all'])<=known_flags)
 check(beat['id']+' referenced stage scene and site',beat['stage'] in opening_stageids and beat['source_scene'] in opening_sceneids and beat['site'] in opening_siteids)
 check(beat['id']+' flags granted once',not (set(beat['grants_flags']) & known_flags))
 known_flags.update(beat['grants_flags'])
check('opening has seventeen ordered beats',[b['order'] for b in opening_beats]==list(range(1,18)))
check('each opening stage has one terminal beat',all(sum(b['completes_stage'] and b['stage']==s for b in opening_beats)==1 for s in opening_stageids))
check('opening ends in saved first inn rest',{'first_inn_rest','opening_slice_complete','MQ02_06_complete'}<=known_flags)
check('twelve opening reward receipts',len(load('opening_build_rewards'))==12 and {r['stage'] for r in load('opening_build_rewards')}==opening_stageids)
opening_quests={q['id']:q for q in load('main_quests') if q['id'] in ['MQ01','MQ02']}
for qid,q in opening_quests.items():
 rows=[r for r in load('opening_build_rewards') if r['stage'].startswith(qid+'_')]
 check(qid+' opening XP budget preserved',sum(r['class_xp'] for r in rows)==q['class_xp'])
 check(qid+' opening currency budget preserved',sum(r['currency_copper'] for r in rows)==q['reward_currency_copper'])
check('opening loadouts cover seven classes',{r['class_id'] for r in load('opening_build_loadouts')}=={r['id'] for r in load('classes')})
for row in load('opening_build_loadouts'):
 check(row['id']+' item references and counts',all(i in items for i in row['gear']) and all(i in items and n>0 for i,n in row['common_items'].items()))
 check(row['id']+' eligible class gear',all(any(x['class_id']==row['class_id'] and x['item']==i for x in load('class_equipment_index')) for i in row['gear']))
 check(row['id']+' free level one ability',any(a['id']==row['initial_ability'] and a['class_id']==row['class_id'] and a['level']==1 and a['kind']=='signature' for a in load('class_abilities')))
subset=load('opening_content_subset')[0]
check('opening item subset references exist',all(i in items for i in subset['item_ids']))
check('opening recipes close over subset items',all(r['output'] in subset['item_ids'] and set(r['inputs'])<=set(subset['item_ids']) for r in load('recipes') if r['id'] in subset['recipe_ids']))
check('opening recipe and ability references',set(subset['recipe_ids'])<={r['id'] for r in load('recipes')} and set(subset['ability_ids'])<={a['id'] for a in load('class_abilities')})
opening_tasks=load('opening_build_tasks');taskdone=set()
for task in opening_tasks:
 check(task['id']+' dependency order',set(task['depends_on'])<=taskdone);taskdone.add(task['id'])
 check(task['id']+' inspected source paths exist',all(Path(p).is_file() for p in task['inspected_game_paths']))
check('opening build acceptance not falsely executed',len(load('opening_build_acceptance'))==24 and all(r['status']=='not_run' and r['build_id'] is None and r['evidence'] is None for r in load('opening_build_acceptance')))
check('opening dialogue speaker and beat references',all(r['beat'] in {b['id'] for b in opening_beats} and r['speaker'] in set(npcs)|{f['id'] for f in load('opening_family_roles')}|{'PLAYER','JOURNAL'} for r in load('opening_build_dialogue')))
check('opening source anchors preserved',all(s['map_anchor'] in {p['id'] for p in load('placements')} and not s['root_transform_verified'] for s in load('opening_build_sites')))
for row in load('opening_build_sources'):
 p=Path(row['path']);check(row['id']+' inspected source unchanged',p.is_file() and hashlib.sha256(p.read_bytes()).hexdigest()==row['sha256'])
check('opening handoff document exists',(R/'44-Opening-Adventure-Build-Handoff.md').is_file())
check('three safe opening grave candidates',len(load('opening_grave_candidates'))==3 and all(g['site'] in opening_siteids and not g['requires_discovery'] and not g['surface_verified'] for g in load('opening_grave_candidates')))
check('delivery distinguishes design from playable beta',len(load('opening_delivery_gates'))==4 and next(g for g in load('opening_delivery_gates') if g['id']=='OPEN_GATE_FIRST_PLAYABLE')['status']=='Not yet verified' and next(g for g in load('opening_delivery_gates') if g['id']=='OPEN_GATE_FULL_BETA')['status']=='Later milestone')
check('first playable queue card exists',(R/'45-First-Playable-Build-Queue.md').is_file())
check('old automatic checkpoint death text removed','PvE defeat respawns at the latest safe checkpoint' not in (R/'01-Game-Rules.md').read_text(encoding='utf-8'))
check('basic riding needs no reputation',any(s['item']=='MOUNT08' and 'faction' not in s['requirement'].lower() and 'champion' not in s['requirement'].lower() for s in load('vendor_stock')))
check('all vendors have shop experience',{s['vendor'] for s in load('shop_experiences')}==vendorids)
check('eleven basic skill supply counters',len(load('basic_supply_counters'))==11 and all(s['vendor'] in vendorids for s in load('basic_supply_counters')))
check('riding trainers exist',all(l['trainer'] in npcs for l in load('licenses')))
for iid in {s['item'] for s in load('vendor_stock')}:
 priced=[s['price_copper'] for s in load('vendor_stock') if s['item']==iid and s['price_copper']>0 and not s.get('required_item')]
 if priced:check(iid+' no instant buy-resell profit',items[iid]['value_copper']*.25<=min(priced)*.92)
check('all weapon class eligibility defined',all(i.get('allowed_classes') for i in items.values() if i['category']=='weapon'))
check('Mother service correct actor',all(npcs[v['actor']]['name']=='Mother Sentinel' for v in load('vendors') if v['id']=='VENDOR25'))
check('care inputs defined',all(all(i in items and n>0 for i,n in r['inputs'].items()) for r in load('care_jobs')))
check('NPC regional references',all(n['region'] in regions for n in npcs.values()))
for loot in load('loot_tables'):
 check(loot['id']+' base sum',math.isclose(sum(loot['base_roll'].values()),100))
 check(loot['id']+' bonus sum',math.isclose(sum(loot['bonus_roll'].values()),100))
 check(loot['id']+' guaranteed gear',loot['guaranteed_equipment_count']>=1)
for u in load('upgrade_recipes'):
 check(u['id']+' inputs exist',all(i in items for i in u['inputs']))
 check(u['id']+' stat tier updated',u.get('stat_tier_band')==u['target_tier'])
check('basic attacks single target',all(a['max_targets']==1 for a in load('class_abilities') if a['id'].endswith('_A01')))
check('twenty main arcs',len(load('main_quests'))==20)
check('120 main stages',len(load('main_quest_stages'))==120)
check('93 retained side stories',len(load('side_quests'))==93)
opening=load('opening_scenes')
opening_rules=load('opening_continuity_rules')
opening_sides=load('opening_side_details')
opening_objects=load('opening_objects')
check('twenty authored opening scenes',len(opening)==20)
check('thirty-five retained early side details',len(opening_sides)==35)
check('fifteen opening object records',len(opening_objects)==15)
check('four family cast roles',len(load('opening_family_roles'))==4)
check('family cast covers seven households',len(load('opening_family_cast'))==28 and all(len([f for f in load('opening_family_cast') if f['origin']==o['id']])==4 for o in load('origins')))
check('family cast actor references',all(f['actor'] in npcs for f in load('opening_family_cast')))
check('opening main arcs link current reference',all(q.get('detail_reference')=='32-Opening-Campaign-Continuity.md' for q in load('main_quests')[:7]))
check('opening quest links valid',all(s['quest'] in {q['id'] for q in load('main_quests')+load('side_quests')} for s in opening))
check('opening side details reference retained quests',all(s['quest'] in {q['id'] for q in load('side_quests')} for s in opening_sides))
castids=set(npcs)|{p['id'] for p in load('opening_family_roles')}
check('opening scene cast references',all(a in castids for s in opening for a in s['cast']))
check('opening flags unique',len({s['completion_flag'] for s in opening})==len(opening))
check('family origin excludes garage',any(r['topic']=='origin' and 'Garage is a separate' in r['rule'] for r in opening_rules))
bench=load('opening_crafting_access')[0]
check('first workbench recipe exists',any(r['id']==bench['recipe'] and r['output']==bench['item'] for r in load('recipes')))
check('first workbench public access',any('public bench' in s for s in bench['station_access']) and not bench['required_for_main_story'])
check('opening continuity document exists',(R/'32-Opening-Campaign-Continuity.md').is_file())
native=load('native_resource_names')
native_creatures=load('native_creature_names')
check('native labels cover preserved families and new material definitions',len(native)>=110 and all(i['id'] in {n['item'] for n in native} for i in items.values() if i.get('revision')=='2026-10-18-consolidated-v1'))
check('25 native creature labels',len(native_creatures)==25)
check('native resource names agree with item display',all(n['item'] in items and items[n['item']]['name']==n['name'] for n in native))
creature_names={c['id']:c['name'] for c in load('creatures')}
check('native creature names agree with creature display',all(creature_names.get(n['creature'])==n['name'] for n in native_creatures))
check('native resource display names unique',len({n['name'] for n in native})==len(native))
check('native creature display names unique',len(set(creature_names.values()))==len(creature_names))
check('first timber uses native label',items['M_WOODCUTTING_01']['name']=='Thaelun')
check('first stock uses native label',items['M_SMITHING_01']['name']=='Veyrite Stock')
check('native naming document exists',(R/'33-Native-Names-and-Materials.md').is_file())
check('eight native mount labels',len(load('native_mount_names'))==8)
classids={c['id'] for c in load('classes')}
abilities={a['id']:a for a in load('class_abilities')}
nodes={n['id']:n for n in load('class_tree_nodes')}
recipes={r['id']:r for r in load('recipes')}
check('168 class abilities',len(abilities)==168)
check('196 tree nodes',len(nodes)==196)
check('seven complete class level lists',len(load('class_level_book'))==700 and all(sorted(x['level'] for x in load('class_level_book') if x['class_id']==c)==list(range(1,101)) for c in classids))
check('seventeen complete skill book lists',len(load('skill_level_book'))==1700 and all(sorted(x['level'] for x in load('skill_level_book') if x['skill']==s)==list(range(1,101)) for s in skills))
check('skill book recipe links',all(r in recipes and recipes[r]['skill']==row['skill'] and recipes[r]['skill_level']==row['level'] for row in load('skill_level_book') for r in row['new_recipe_ids']))
check('all recipes present in skill book',set(recipes)=={r for row in load('skill_level_book') for r in row['new_recipe_ids']})
check('three field techniques per skill',len(load('skill_utility_actions'))==51 and all(sorted(a['level'] for a in load('skill_utility_actions') if a['skill']==s)==[15,40,75] for s in skills))
for cid in classids:
    ca=[a for a in abilities.values() if a['class_id']==cid]
    check(cid+' free and optional ability counts',sum(a['kind']=='signature' for a in ca)==7 and sum(a['kind']=='tree' for a in ca)==17)
    check(cid+' support choice coverage',sum(a['combat_kind']=='aura' for a in ca)==2 and any(a['combat_kind']=='buff' for a in ca) and any(a['combat_kind']=='debuff' for a in ca))
    check(cid+' 120 possible ranks',sum(n['max_ranks'] for n in nodes.values() if n['class_id']==cid)==120)
check('38 valid status contracts',len(load('status_effects'))==38 and all(e['ability'] in abilities and e['class_id']==abilities[e['ability']]['class_id'] for e in load('status_effects')))
check('twenty-one valid class interaction contracts',len(load('class_interaction_contracts'))==21 and all(len([x for x in load('class_interaction_contracts') if x['class_id']==cid])==3 for cid in classids) and all(a in abilities and abilities[a]['class_id']==row['class_id'] for row in load('class_interaction_contracts') for a in row['abilities']))
check('all class level base stats match rules',all(r['base_max_health']==100+24*(r['level']-1) and r['base_attack_rating']==12+4*(r['level']-1) and r['resource_max']==100 for r in load('class_level_book')))
check('ordinary armor is not duplicate weapon power',all(i['base_power']==0 for i in items.values() if i['category']=='armor'))
check('all support techniques have status record',all(any(e['ability']==a['id'] for e in load('status_effects')) for a in abilities.values() if a.get('extension')=='support_experiments'))
check('21 example class builds',len(load('class_build_examples'))==21)
for build in load('class_build_examples'):
    allocations=build['allocation'];owned={r['node'] for r in allocations}
    check(build['id']+' valid 50 point allocation',sum(r['ranks'] for r in allocations)==50 and len(owned)==len(allocations) and all(r['node'] in nodes and nodes[r['node']]['class_id']==build['class_id'] and 1<=r['ranks']<=nodes[r['node']]['max_ranks'] for r in allocations))
    learned={nodes[n]['ability'] for n in owned if nodes[n]['ability']}|set(build['free_signatures'])
    check(build['id']+' learned aura and improvement targets',build['active_aura'] in learned and all(a in learned for a in build['improvement_targets'].values()))
check('every recipe has a crafting path',{p['recipe'] for p in load('crafting_paths')}==set(recipes))
for path in load('crafting_paths'):
    check(path['id']+' output and ingredients',path['output']==recipes[path['recipe']]['output'] and path['output_count']==recipes[path['recipe']]['count'] and all(i in items and n>0 for i,n in path['raw_inputs'].items()))
check('seventeen mastery rewards',len(load('skill_mastery_rewards'))==17 and all(r['item'] in items and r['skill'] in skills and r['level']==100 and not r['repeat'] for r in load('skill_mastery_rewards')))
check('class gear references and eligibility',all(x['item'] in items and x['class_id'] in classids and ('all' in items[x['item']].get('allowed_classes',['all']) or next(c['name'] for c in load('classes') if c['id']==x['class_id']) in items[x['item']].get('allowed_classes',[])) for x in load('class_equipment_index')))
check('new ability and skill presentation coverage',all(a in {x['entity'] for x in load('asset_requirements')} for a in list(abilities)+[u['id'] for u in load('skill_utility_actions')]))
check('whole design review covers twenty areas',len(load('whole_design_review'))==20)
check('all side conversations',len(load('side_conversations'))==93)
check('all main conversations',len(load('main_conversations'))==20)
check('fifteen scene state contracts',len(load('cinematic_scenes'))==15)
check('forty-five ordered shots',len(load('cinematic_shots'))==45)
check('shot scene references',all(s['scene'] in {c['id'] for c in load('cinematic_scenes')} for s in load('cinematic_shots')))
qids={q['id'] for q in load('main_quests')+load('side_quests')}
for q in load('main_quests')+load('side_quests'):
 check(q['id']+' giver',q['giver'] in npcs)
 check(q['id']+' prerequisite',not q['prerequisite'] or q['prerequisite'] in qids)
for c in load('side_conversations')+load('main_conversations'):check(c['id']+' speaker',c['speaker'] in npcs)
check('all dungeons soloable',all(d['solo'] for d in load('dungeons')))
check('all wilderness bosses soloable',all(d['solo'] for d in load('wilderness_bosses')))
check('129 source mechanics dispositions',len(load('mechanics_coverage'))==129)
ui_screens={r['id']:r for r in load('ui_screens')};ui_models={r['id']:r for r in load('ui_models')};ui_commands={r['id']:r for r in load('ui_commands')}
check('36 interface screen contracts',len(ui_screens)==36)
check('26 typed interface models',len(ui_models)==26 and all(m['fields'] and m['privacy'] and m['invariant'] for m in ui_models.values()))
for m in ui_models.values():
 check(m['id']+' unique fields',len({f['name'] for f in m['fields']})==len(m['fields']) and all(f['type'] for f in m['fields']))
 for f in m['fields']:
  for catalog in re.findall(r'catalog\((\w+)\)',f['type']):check(m['id']+' catalog '+catalog,catalog in allsets)
for s in ui_screens.values():
 check(s['id']+' models exist',all(mid in ui_models for mid in s['model_ids']))
 check(s['id']+' commands exist',all(cid in ui_commands and ui_commands[cid]['screen_id']==s['id'] for cid in s['command_ids']))
 check(s['id']+' controls and recovery',bool(s['controls'] and s['recovery']) and 'stale_revision' in s['common_states'])
for c in ui_commands.values():check(c['id']+' valid guarded command',c['screen_id'] in ui_screens and all(mid in ui_models for mid in c['model_ids']) and bool(c['guard'] and c['accepted'] and c['rejected']))
routes=load('ui_feature_routes')
check('every source feature has exactly one UI disposition',len(routes)==129 and {r['source_feature_id'] for r in routes}=={r['id'] for r in load('mechanics_coverage')})
check('all UI feature routes exist',all(s in ui_screens for r in routes for s in r['screen_ids']))
check('autonomous NPC routes remain future',all(r['disposition']=='future integration only' for r in routes if r['source_feature_id'].startswith('NP')))
check('all interface commands have acceptance cases',{r.get('command_id') for r in load('ui_acceptance_cases') if 'command_id' in r}==set(ui_commands))
check('all interface commands have exact payload fields',{r['command_id'] for r in load('ui_command_payloads')}==set(ui_commands) and all(r['fields'] and r['response_type'] in ui_models for r in load('ui_command_payloads')))
target_modes={'selected_hostile','friendly','ground','directional','movement','self','reactive_attacker','self_aura','self_modifier','triggered_passive'}
check('all 168 abilities have explicit targeting policy',len(load('ability_targeting'))==168 and {r['ability_id'] for r in load('ability_targeting')}==set(abilities) and all(r['mode'] in target_modes and abilities[r['ability_id']]['targeting_policy']['mode']==r['mode'] for r in load('ability_targeting')))
check('targeting includes forward reverse and friendly binds',{'TARGET_BIND_enemy_next','TARGET_BIND_enemy_previous','TARGET_BIND_friendly_next','TARGET_BIND_self','TARGET_BIND_autoattack'}.issubset({r['id'] for r in load('targeting_bindings')}))
check('target selection and focus are separate model fields',{'selected_handle','focus_handle','autoattack_enabled'}.issubset({r['name'] for r in ui_models['UI_MODEL_TargetSelection']['fields']}))
check('twenty targeting acceptance cases',len(load('targeting_acceptance'))==20)
hud_tabs=load('existing_hud_tabs');hud_modules=load('existing_hud_modules')
check('all thirteen existing HUD windows mapped',len({t['window_id'] for t in hud_tabs})==13)
check('all forty existing HUD tabs mapped',len(hud_tabs)==40)
check('all twenty-two existing HUD modules mapped',len(hud_modules)==22)
check('existing HUD maps refer to design catalogs',all(n in allsets for r in hud_tabs+hud_modules for n in r['catalogs']))
check('existing HUD maps refer to known screens',all(s in ui_screens for r in hud_tabs for s in r['screen_ids']))
check('spell projection matches every class technique',{r['id'] for r in load('hud_spell_projection')}==set(abilities))
check('item projection matches catalog not ownership',{r['id'] for r in load('hud_item_projection')}==set(items) and all('Definition only' in r['ownership'] for r in load('hud_item_projection')))
check('aura projection matches structured effects',{r['id'] for r in load('hud_aura_projection')}=={r['id'] for r in load('status_effects')})
check('existing bar capacities preserved',all(next(r for r in hud_modules if r['module_id']==m)['existing_options']['slots']==n for m,n in [('action_bar_1',12),('action_bar_2',12),('stance_bar',4),('pet_bar',6)]))
check('existing HUD inspected sources present',all(Path(s['path']).is_file() for s in load('existing_hud_sources')))
check('reticle-first targeting superseded','Soft aim favors a visible target near the reticle' not in (R/'13-Remaining-Systems-and-Content-Rules.md').read_text(encoding='utf-8'))
check('completion payloads remain authority internal',all(r['origin']=='authority internal event' for r in load('ui_command_payloads') if r['command_id'] in ['UI_CMD_craft_commit','UI_CMD_quest_commit']))
for r in load('ui_command_payloads')+load('ui_value_types'):
 check(r['id']+' named typed fields',len({f['name'] for f in r['fields']})==len(r['fields']) and all(f['type'] for f in r['fields']))
live=json.loads((G/'assets/world_tree_v4/island_layout_plan.json').read_text(encoding='utf-8'))
design={i['id']:i for i in load('islands')}
check('31 islands',len(design)==31)
check('installed island XYZ preserved',all(i['id'] in design and all(design[i['id']][k]==i[k] for k in ['x','y','z']) for i in live['islands']))
check('30 installed links preserved',load('island_connections')==live['connections'] and len(live['connections'])==30)
check('15 receivers preserved',sum(bool(i.get('fall')) for i in design.values())==15 and all(design[i['id']].get('fall')==i.get('fall') for i in live['islands']))
check('postwar island respects finale',all(i['level']==100 and i.get('requires')=='MQ20' for i in design.values() if i['name']=='Water After Victory'))
check('three source-derived feeder proposals',len(load('proposed_tree_feeders'))==3 and all(f['island'] in design and len(f['points_godot'])==25 and f['source_pass']==22 for f in load('proposed_tree_feeders')))
for s in load('feeder_source_manifest'):
 p=Path(s['path']);check('feeder source unchanged '+p.name,p.exists() and hashlib.sha256(p.read_bytes()).hexdigest()==s['sha256'])
check('settlement anchor references',all(s['anchor'] in {p['id'] for p in load('placements')} for s in load('settlements')))
check('settlement block references',all(b['settlement'] in {s['id'] for s in load('settlements')} for b in load('settlement_blocks')))
check('twelve revised settlement plans',len(load('settlement_extents'))==12 and {e['settlement'] for e in load('settlement_extents')}=={s['id'] for s in load('settlements')})
check('all revised blocks supersede circle template',all('Revised after user rejected' in b['authority'] and b.get('geometry_verified') is False for b in load('settlement_blocks')))
settlement_points={p['id']:p for p in load('placements')}
for s in load('settlements'):
 p=settlement_points[s['anchor']];bs=[b for b in load('settlement_blocks') if b['settlement']==s['id']]
 radii=[math.hypot(b['x']-p['x'],b['z']-p['z']) for b in bs]
 check(s['id']+' no fixed-radius service ring',max(radii)-min(radii)>25)
 check(s['id']+' has inhabited districts and streets',any(d['settlement']==s['id'] for d in load('settlement_districts')) and any(t['settlement']==s['id'] for t in load('settlement_streets')))
check('settlement extents stay on existing map',all(-4096<=x<=4096 and -4096<=z<=4096 for e in load('settlement_extents') for x,z in e['polygon_xz']))
asgard_extent=next(e for e in load('settlement_extents') if e['settlement']=='SET10')
check('Asgard reaches northern edge and river below storm territory',min(p[1] for p in asgard_extent['polygon_xz'])==-4096 and max(p[1] for p in asgard_extent['polygon_xz'])>settlement_points['W09']['z'])
check('new Fish-folk settlement is additional and west of Asgard',any(s['id']=='SET04' for s in load('settlements')) and next(s for s in load('settlements') if s['id']=='SET12')['anchor']=='P13' and settlement_points['P13']['x']<min(p[0] for p in asgard_extent['polygon_xz']))
check('elven city protection uses footprint not circular sketch',next(p for p in load('protected_design_zones') if p['id']=='PROTECT_ELF')['shape']=='candidate inhabited footprint')
check('settlement revision documented and pictured',all((R/f).is_file() for f in ['46-Settlement-Scale-and-Asgard-Revision.md','World-Settlement-Review.png','Asgard-and-Western-Fishfolk-Review.png']))
cells=load('surface_coverage');check('64 surface cells',len(cells)==64)
check('surface area',sum((c['x_max']-c['x_min'])*(c['z_max']-c['z_min']) for c in cells)==8192**2)
check('placement map bounds',all(-4096<=p['x']<=4096 and -4096<=p['z']<=4096 for p in load('placements')))
check('all main stages mapped',all(s['id'] in {p['id'] for p in load('quest_placement_bindings')} for s in load('main_quest_stages')))
check('all side stories region mapped',all(s['id'] in {p['id'] for p in load('quest_placement_bindings')} for s in load('side_quests')))
check('resource material cap reachable',any(10 in p['material_bands'] for p in load('resource_patches')))
check('resource candidate map bounds',all(-4096<=p['x']<=4096 and -4096<=p['z']<=4096 for p in load('resource_patches')))
for source in load('map_source_manifest'):
 p=Path(source['path']);check('live source unchanged '+p.name,p.exists() and hashlib.sha256(p.read_bytes()).hexdigest()==source['sha256'])
missing=[]
for p in R.glob('*.md'):
 for link in re.findall(r'\]\(([^)]+)\)',p.read_text(encoding='utf-8')):
  link=link.split('#')[0].strip('<>')
  if not link or re.match('https?://',link):continue
  target=Path(link) if re.match(r'^[A-Za-z]:',link) else p.parent/link
  if not target.exists():missing.append(str(p.name)+' -> '+link)
check('local document links resolve',not missing,'; '.join(missing[:12]))
city_rows=load('underwater_cities')
check('two separate screenshot-selected lake cities',len(city_rows)==2 and {c['settlement'] for c in city_rows}=={'SET04','SET12'} and all(c['surface_anchor']!=c['underwater_anchor'] for c in city_rows))
check('both lake selections preserve supplied references',all(r['available'] and (R/r['path']).is_file() and hashlib.sha256((R/r['path']).read_bytes()).hexdigest()==r['sha256'] for r in load('city_location_references')))
check('first city uses southern lake and second northern lake',settlement_points['P14']['z']>0 and settlement_points['P13']['z']<-3000 and settlement_points['P13']['x']<-3000)
for c in city_rows:
 check(c['id']+' surface and underwater anchors resolve',c['surface_anchor'] in settlement_points and c['underwater_anchor'] in settlement_points)
check('MQ09 retains six stages and all revised anchors',len([s for s in load('main_quest_stages') if s['quest']=='MQ09'])==6 and {b['anchor'] for b in load('quest_placement_bindings') if b['id'].startswith('MQ09_')}=={'P05','P14','D05'})
lake_missions=load('lake_city_missions');lake_ids={q['id'] for q in lake_missions}
check('three optional northern missions with valid stages',len(lake_missions)==3 and all(q['prerequisite'] is None or q['prerequisite'] in lake_ids for q in lake_missions) and all(len(q['stages'])==3 and all(s['anchor'] in settlement_points for s in q['stages']) for q in lake_missions))
check('lake runtime cases not misrepresented as run',len(load('lake_city_acceptance'))==10 and all(c['status']=='not_run' and c['evidence'] is None for c in load('lake_city_acceptance')))
inn_site=next(s for s in load('opening_build_sites') if s['id']=='SITE_OPEN_INN');inn_block=next(b for b in load('settlement_blocks') if b['id']=='SET01_BLOCK03')
check('opening inn agrees with revised Dena block',all(abs(inn_site['source_xyz'][k]+inn_site['candidate_local_offset_metres'][i]-inn_block[k])<0.01 for i,k in enumerate(['x','y','z'])))
jobs=load('production_build_jobs');job_ids={j['id'] for j in jobs};role_ids={r['id'] for r in load('build_workflow_roles')}
check('future build jobs have complete dependency and role references',len(jobs)==12 and all(j['owner_role'] in role_ids and all(d in job_ids for d in j['dependencies']) and all((R/p).is_file() for p in j['documents']) for j in jobs))
check('no job falsely dispatched or assigned',all(j['status']=='planned' and j['assigned_chat'] is None and j['dispatch_authorized'] is False for j in jobs))
visiting=set();visited=set()
def visit_job(jid):
 if jid in visiting:return False
 if jid in visited:return True
 visiting.add(jid)
 if not all(visit_job(d) for d in next(j for j in jobs if j['id']==jid)['dependencies']):return False
 visiting.remove(jid);visited.add(jid);return True
check('build job dependencies are acyclic',all(visit_job(j) for j in job_ids))
register=load('production_asset_register')
check('asset register covers each requirement once',len(register)==len(load('asset_requirements')) and {r['requirement_id'] for r in register}=={a['id'] for a in load('asset_requirements')})
check('asset backlog does not invent completed files or runtime evidence',all(r['state']=='backlog' and r['owner'] is None and not r['source_files'] and not r['export_files'] and r['runtime_evidence'] is None for r in register))
check('gap ledger separates design and production evidence',len(load('design_gap_ledger'))==12 and all(r['owner_role'] in role_ids and (R/r['reference']).is_file() for r in load('design_gap_ledger')))
check('current workflow and map review artifacts exist',all((R/f).is_file() for f in ['47-Fishfolk-Hidden-Lake-Cities.md','48-Build-Orchestration-and-Asset-Management.md','49-Design-Readiness-and-Gap-Ledger.md','Production-Board.html','Stillwater-Lake-Review.png']))
ridge=load('dragonite_homeland')[0]
check('Dragonite homeland follows selected range and separate danger site',ridge['upper_anchor']=='P17' and ridge['lower_anchor']=='P07' and ridge['dragon_anchor']=='P10' and next(s for s in load('settlements') if s['id']=='SET08')['anchor']=='P17')
dragon_point=settlement_points['P10']
check('Dragonite service buildings outside draft dragon reserve',all(math.hypot(b['x']-dragon_point['x'],b['z']-dragon_point['z'])>=ridge['dragon_exclusion_radius_m'] for b in load('settlement_blocks') if b['settlement']=='SET08'))
def segment_distance(a,b,p):
 dx=b[0]-a[0];dz=b[1]-a[1];t=max(0,min(1,((p[0]-a[0])*dx+(p[1]-a[1])*dz)/(dx*dx+dz*dz))) if dx*dx+dz*dz else 0
 return math.hypot(a[0]+t*dx-p[0],a[1]+t*dz-p[1])
check('Dragonite public paths bypass draft danger reserve',all(segment_distance(a,b,[dragon_point['x'],dragon_point['z']])>=ridge['dragon_exclusion_radius_m'] for s in load('settlement_streets') if s['settlement']=='SET08' for a,b in zip(s['points_xz'],s['points_xz'][1:])))
from PIL import Image
terrain_image=Image.open(R/'references/existing-world-terrain.jpg').convert('RGB')
def mapped_water(b):
 red,green,blue=terrain_image.getpixel((int((b['x']+4096)/8192*terrain_image.width),int((b['z']+4096)/8192*terrain_image.height)))
 return blue>red+20 and blue>green+15
check('Dragonite building points avoid mapped lake water',all(not mapped_water(b) for b in load('settlement_blocks') if b['settlement']=='SET08'))
check('Dragonite inhabited anchors relocated north of old source',settlement_points['P17']['z']<settlement_points['R08']['z'] and settlement_points['P07']['z']<settlement_points['R08']['z'])
check('Dragonite revision has seven-culture review and unrun acceptance',len(load('race_city_visual_review_queue'))==7 and len(load('dragonite_ridge_acceptance'))==8 and all(c['status']=='not_run' for c in load('dragonite_ridge_acceptance')))
check('Dragonite reference and review map exist',all((R/p).is_file() for p in ['50-Dragonite-Ridge-Homeland.md','Dragonite-Ridge-and-Valley-Review.png',ridge['reference']]))
check('Dragonite book and screen sources are labeled',len(load('dragonite_architecture_references'))==10 and all(r['url'].startswith('https://') and r['verified'] and r['limit'] and r['medium'] for r in load('dragonite_architecture_references')))
check('Dragonite original architectural brief and interior pilots exist',len(load('dragonite_architecture_brief'))==12 and len(load('mountain_interior_pilots'))==5 and all(p['status']=='not_run' and p['evidence'] is None for p in load('mountain_interior_pilots')))
check('architectural previews remain references not local copied art',len(load('dragonite_reference_images'))==3 and all(i['image_url'].startswith('https://') and i['source_url'].startswith('https://') for i in load('dragonite_reference_images')))
check('selected Dragonite visual direction retained in queue','Valyrian' in next(q for q in load('race_city_visual_review_queue') if q['people']=='Dragonite')['authority'])
check('architecture and production notes are linked deliverables',all((R/p).is_file() for p in ['51-Dragonite-Valyrian-Architecture-References.md','52-Mountain-Interior-Production-Journal.md','Dragonite-Reference-Review.html']))
check('dwarven reference blend approved and connected',load('dwarven_architecture_approval')[0]['status']=='User approved reference direction' and 'Khazad-dum' in next(q for q in load('race_city_visual_review_queue') if q['people']=='Dwarf')['authority'] and (R/'53-Dwarven-Kingdom-Architecture-References.md').is_file())
check('dwarven references and requirements preserve kingdom identity',len(load('dwarven_architecture_references'))==3 and len(load('dwarven_architecture_brief'))==9 and all(r['region']=='R07' and r['settlement']=='SET07' for r in load('dwarven_architecture_brief')))
check('authored links stay portable',all('](../' not in p.read_text(encoding='utf-8') for p in R.glob('*.md')))
beta=load('beta_readiness_snapshot')
check('beta report preserves gameplay evidence boundary',beta['verdict']=='NOT_READY_FOR_BETA' and beta['runtime_tests_run_by_this_audit'] is False and beta['game_files_written'] is False)
check('beta blockers have explicit pass conditions',len(load('beta_blockers'))==12 and all(b['close_when'] and b['owner_role'] and b['status']=='open' for b in load('beta_blockers')))
check('divine power checks preserve unrun status',len(load('divine_power_acceptance'))==10 and all(c['status']=='not_run' and c['evidence'] is None for c in load('divine_power_acceptance')))
check('fresh beta source comparisons cover inspected hooks',len(load('beta_source_audit'))==len(load('opening_build_sources')) and (R/'54-Beta-Readiness-and-Divine-Power.md').is_file())
opening_contracts=load('opening_event_contracts');opening_ids={b['id'] for b in opening_beats}
check('opening final contracts cover every approved beat',{c['beat'] for c in opening_contracts}==opening_ids and len(opening_contracts)==17)
for contract in opening_contracts:
 beat=next(b for b in opening_beats if b['id']==contract['beat'])
 check(contract['id']+' event and prerequisites preserved',contract['event']==beat['completion_event'] and contract['requires_all']==beat['requires_all'])
 check(contract['id']+' terminal receipt matches',bool(contract['stage_receipt'])==beat['completes_stage'] and (not contract['stage_receipt'] or any(r['id']==contract['stage_receipt'] and r['stage']==beat['stage'] for r in load('opening_build_rewards'))))
check('opening dialogue covers interruption and personal party states',len(load('opening_dialogue_states'))==119 and all({r['state'] for r in load('opening_dialogue_states') if r['beat']==b}=={'offer','repeat','resume','decline','interrupted','party_ahead','party_behind'} for b in opening_ids))
check('opening critical saves replace throttled checkpoints',all('Critical atomic' in b['autosave'] for b in opening_beats) and any(r['id']=='OPEN_SAVE_CRITICAL' and '60-second' in r['rule'] for r in load('opening_system_contracts')))
actions={a['id']:a for a in load('class_abilities')}
check('all six opening Warrior actions have execution contracts',len(load('opening_warrior_action_contracts'))==6 and {r['ability'] for r in load('opening_warrior_action_contracts')}=={a['id'] for a in actions.values() if a['class_id']=='CL01' and a['level']<=10})
check('Warrior execution preserves existing costs and levels',all(r['level']==actions[r['ability']]['level'] and r['resource_cost']==actions[r['ability']]['resource_cost'] and r['cooldown_seconds']==actions[r['ability']]['cooldown'] for r in load('opening_warrior_action_contracts')))
check('opening gear menus close over imported class gear',len(load('opening_reward_pools'))==14 and all(set(p['item_ids'])<=set(subset['item_ids']) and p['rarity']=='C' and p['tier']==1 and all(any(e['item']==i and e['class_id']==p['class_id'] for e in load('class_equipment_index')) for i in p['item_ids']) for p in load('opening_reward_pools')))
localmarks=load('opening_local_blocking');safe=next(p for p in localmarks if p['id']=='OPEN_CLASH_SAFE')
check('opening marks stay candidates and reference existing sites',len(localmarks)==30 and all(p['site'] in opening_siteids and not p['transform_verified'] for p in localmarks))
bay_b=next(p for p in localmarks if p['id']=='OPEN_WAGON_BAY_B')
escort_site=next(s for s in load('opening_build_sites') if s['id']==bay_b['site'])
town_site=next(s for s in load('opening_build_sites') if s['id']=='SITE_OPEN_TOWN')
bay_world=[escort_site['source_xyz'][k]+escort_site['candidate_local_offset_metres'][n]+bay_b['local_xyz'][n] for n,k in enumerate(['x','y','z'])]
town_world=[town_site['source_xyz'][k]+town_site['candidate_local_offset_metres'][n] for n,k in enumerate(['x','y','z'])]
check('wagon second leg actually reaches town approach',math.hypot(bay_world[0]-town_world[0],bay_world[2]-town_world[2])<10)
check('clash shelter fits sixteen metre design distance',math.hypot(safe['local_xyz'][0],safe['local_xyz'][2])<=16)
def corridor_distance(p):
 x,z=p['local_xyz'][0],p['local_xyz'][2];sx,sz=safe['local_xyz'][0],safe['local_xyz'][2]
 t=max(0,min(1,(x*sx+z*sz)/(sx*sx+sz*sz)))
 return math.hypot(x-t*sx,z-t*sz)
check('authored debris footprints avoid three metre corridor',all(corridor_distance(p)>2.5 for p in localmarks if p['id'].startswith('OPEN_DEBRIS_') or p['id']=='OPEN_FINAL_IMPACT'))
check('closure tests do not claim gameplay execution',len(load('opening_closure_acceptance'))==18 and all(t['status']=='not_run' and t['build_id'] is None and t['evidence'] is None for t in load('opening_closure_acceptance')))
check('all opening design closure records distinguish runtime',len(load('opening_design_closures'))==18 and all(c['status']=='closed_design' and c['runtime_status']=='implementation_and_test_required' for c in load('opening_design_closures')))
check('ready to queue handoff has valid content hashes',all((R/f['path']).is_file() and hashlib.sha256((R/f['path']).read_bytes()).hexdigest()==f['sha256'] for f in load('opening_handoff_manifest')))
release=load('opening_release_contract')
check('opening release scope and cases are explicit',release['advertised_scope']['class_id']=='CL01' and len(release['required_base_cases'])==24 and len(release['required_closure_cases'])==18 and release['runtime_status']=='not_run')
board_text=(R/'Production-Board.html').read_text(encoding='utf-8');board_start=board_text.index('const D=')+len('const D=');board_end=board_text.index(';let view',board_start)
board_payload=json.loads(board_text[board_start:board_end])
check('production board shows current opening gates and design closures',board_payload['gates']==load('build_readiness_gates') and board_payload['gaps']==load('design_gap_ledger'))
result=dict(status='passed' if not errors else 'failed',checks=len(checks),failed=len(errors),errors=errors,counts={k:len(v) for k,v in allsets.items() if isinstance(v,list)},runtime_tests=False,playtest=False,map_collision_verified=False,meaning='Structural validation of this design data only; not proof of completeness, fun, runtime performance or publication readiness.')
(R/'VALIDATION.json').write_text(json.dumps(result,indent=2),encoding='utf-8')
(R/'VALIDATION-CHECKS.json').write_text(json.dumps(checks,indent=2),encoding='utf-8')
print(json.dumps(result,indent=2));raise SystemExit(bool(errors))
