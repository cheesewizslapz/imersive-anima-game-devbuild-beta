"""Author the opening implementation handoff; never write to the game project."""
from pathlib import Path
import csv, hashlib, json

R = Path(__file__).parent
D = R / 'data'
G = Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')

def load(n):
    return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))

def save(n, rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    keys=list(dict.fromkeys(k for row in rows for k in row))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in row.items()} for row in rows)

def table(head, rows):
    clean=lambda x:str(x).replace('|','/').replace('\n','<br>')
    return '\n'.join(['| '+' | '.join(head)+' |','| '+' | '.join('---' for _ in head)+' |']+['| '+' | '.join(clean(x) for x in row)+' |' for row in rows])

sources=[]
for rel, finding in [
 ('scripts/save/save_manager.gd','gather currently writes quests as an empty dictionary; load_slot restores inventory/adventure/economy but has no campaign quest restoration.'),
 ('scripts/inventory/inventory.gd','add returns zero for unknown definitions, no active owner, invalid count or a full bag; callers must handle failure.'),
 ('scripts/economy/economy.gd','The current currency is a configurable placeholder stored as shards; campaign copper formatting and idempotent reward receipts need an explicit compatible adapter.'),
 ('data/inventory/items.json','Inventory loads this item-definition catalog, not the HUD definition projection. Import or map the opening subset before granting its item IDs.'),
 ('scripts/hud/game_bridge.gd','run_spell delegates to the existing skill runner; bind currently bridges only the first ten main slots, and target only checks UiState membership.'),
 ('scripts/hud/ui_actions.gd','Only source=game definitions delegate to the gameplay bridge; other definitions can call local demonstration _land.'),
 ('scripts/hud/ui_state.gd','set_xp, set_bags, set_quests and health/power/status methods already provide projection hooks.'),
 ('scripts/combat/player_combat.gd','_wake currently restores full health via nearest unlocked waypoint/fallback; it needs the approved grave and 25-percent-health policy.'),
 ('scripts/hud/content_db.gd','Use existing definition loading with explicit authoritative execution ownership; folder source tags alone do not make gameplay.'),
 ('data/hud/layouts/layout_a.json','Preserve current anchors, widget sizing and installed bar capacities.'),
 ('project.godot','Existing autoloads include SaveManager, Inventory, AdventureSkills, Economy, UiContent, UiState, UiActions and HudService; no campaign autoload is registered here.')]:
    p=G/rel
    sources.append(dict(id='OPEN_SOURCE_'+str(len(sources)+1).zfill(2),path=str(p),sha256=hashlib.sha256(p.read_bytes()).hexdigest(),finding=finding,inspection='Read-only source inspection on 2026-10-17; not a runtime test.'))
save('opening_build_sources',sources)

sites=[]
placements={p['id']:p for p in load('placements')}
for sid, name, anchor, offset, purpose in [
 ('SITE_OPEN_HOME','Family homestead','R01',[0,0,0],'Occupied woodland home, family kitchen, pack, keepsake shelf, gate and usable family bench.'),
 ('SITE_OPEN_TRAIL','Covered woodland path','R01',[55,0,45],'Dense overhead and hanging foliage; water and shelter observations lead naturally toward camp.'),
 ('SITE_OPEN_CAMP','First camp','R01',[120,0,100],'A modest dry clearing, usable water, supplied-food alternative and a stable escape shelter within sixteen metres.'),
 ('SITE_OPEN_ROAD','Bartle wagon bend','R01',[260,0,210],'A sheltered wagon bay, a 30 by 24 metre fight pocket, three reachable cargo props and an open bypass.'),
 ('SITE_OPEN_ESCORT','Road between wagon and town','R01',[355,0,285],'Two short player-led wagon stretches with visible resting bays; fit to terrain rather than force a straight road.'),
 ('SITE_OPEN_TOWN','Old Crown Ford trading yard','P01',[0,0,0],'Local giant trees frame arrival; maintained workshops, market sound and Ketta at the damaged wagon.'),
 ('SITE_OPEN_INN','Dena inn and bed','P01',[55,0,55],'Meal and toast downstairs, reachable quiet bed upstairs, ordinary safe morning state.')]:
    src=placements[anchor]
    if sid=='SITE_OPEN_INN':
        inn=next(b for b in load('settlement_blocks') if b['id']=='SET01_BLOCK03')
        offset=[round(inn['x']-src['x'],2),round(inn['y']-src['y'],2),round(inn['z']-src['z'],2)]
    sites.append(dict(id=sid,name=name,map_anchor=anchor,source_xyz={k:src[k] for k in ['x','y','z']},candidate_local_offset_metres=offset,root_transform_verified=False,purpose=purpose,placement_rule='Blockout candidate relative to the existing anchor. Survey terrain height, water, path and camera clearance before committing the root transform; preserve installed tree/island geometry.',world_tree_visibility='Conceal the World Tree and late capital skyline. The first broad reveal remains the later approved woodland exit, not this first arrival.'))
save('opening_build_sites',sites)

# Every main stage has one terminal beat. Intermediate beats carry only local
# flags, so re-entering a scene cannot award the same stage twice.
specs=[
 ('OPEN01','Family morning','MQ01_01','OPN01','SITE_OPEN_HOME',[], 'family_morning_finished',['home_morning_seen'],False,'Speak at breakfast or choose Ready to pack. Optional family conversations remain available; never require exhausting every dialogue branch.','The family is alive, affectionate and curious about the journey.'),
 ('OPEN02','Pack for departure','MQ01_01','OPN01','SITE_OPEN_HOME',['home_morning_seen'],'starter_pack_committed',['home_packed'],False,'Interact with the half-ready pack. Grant the selected class starter kit and common supplies once by receipt.','Show actual bag entries and one class-level ability; a catalog preview does not count as owned equipment.'),
 ('OPEN03','Choose a keepsake','MQ01_01','OPN02','SITE_OPEN_HOME',['home_packed'],'keepsake_decision_committed',['keepsake_decided'],False,'Choose the family letter, small tool or token, or explicitly leave them here. All four outcomes satisfy the same non-power decision.','Only one optional keepsake instance; no secret key, stat boost or penalty for declining.'),
 ('OPEN04','Say goodbye and leave','MQ01_01','OPN02','SITE_OPEN_HOME',['keepsake_decided'],'homestead_gate_crossed',['home_departed'],True,'Say goodbye or use the brief farewell, then cross the garden gate. Commit the first main stage after the actual crossing.','Family remains reachable; no forced gender, race, surname or garage origin.'),
 ('OPEN05','Find a usable camp','MQ01_02','OPN03','SITE_OPEN_TRAIL',['MQ01_01_complete'],'camp_site_inspected',['camp_water_known','camp_shelter_known'],True,'Inspect both the water and dry shelter markers. Optional discoveries do not block the usable path.','Do not reveal the World Tree through a scenic camera cut.'),
 ('OPEN06','Choose the evening meal','MQ01_03','OPN03','SITE_OPEN_CAMP',['MQ01_02_complete'],'camp_food_resolved',['camp_food_ready'],True,'Set aside supplied food, cook from supplied ingredients, or resolve a local optional food activity. Supplied food always provides a non-hunt route.','No mandatory Hunting, Fishing, Cooking or crafting level.'),
 ('OPEN07','Settle into camp','MQ01_04','OPN03','SITE_OPEN_CAMP',['MQ01_03_complete'],'camp_evening_confirmed',['camp_ready'],True,'Use the prepared camp and choose Rest until evening when ready. Allow a quiet moment with firelight and forest sound before the event.','Wait for player confirmation; no event starts while a bag/menu obscures the escape prompt.'),
 ('OPEN08','Reach shelter during the clash','MQ01_05','OPN04','SITE_OPEN_CAMP',['MQ01_04_complete'],'clash_shelter_secured',['clash_shelter_reached'],True,'React to readable falling debris, reach solid shelter, and remain safe through the final visible impact.','Neither divine manifestation is an attack target or identified as Salarn.'),
 ('OPEN09','Recover at dawn','MQ01_06','OPN04','SITE_OPEN_CAMP',['MQ01_05_complete'],'dawn_recovery_finished',['clash_survived'],True,'Inspect the damaged camp and recover the visible personal pack, then take the road. Its inventory is retained ownership, not another starter grant.','Complete MQ01 once; store any pending equipment choice rather than dropping it into scenery.'),
 ('OPEN10','Meet Bartle','MQ02_01','OPN05','SITE_OPEN_ROAD',['MQ01_06_complete'],'bartle_road_offer_accepted',['bartle_met'],True,'Approach the wagon and speak to Bartle while he holds the already-safe frightened animal.','Accept when ready; no escort clock or cargo decay.'),
 ('OPEN11','Secure the wagon approach','MQ02_02','OPN05','SITE_OPEN_ROAD',['MQ02_01_complete'],'road_scavenger_group_resolved',['bartle_approach_safe'],True,'Resolve all three members of the local dangerous scavenger group. Use the specified first encounter; defeat or a completed retreat resolves an individual once.','Bartle and his animal remain in the safe bay. The later market escape is a different event.'),
 ('OPEN12','Recover marked cargo','MQ02_03','OPN05','SITE_OPEN_ROAD',['MQ02_02_complete'],'bartle_three_cargo_secured',['bartle_cargo_recovered'],True,'Recover the three uniquely identified cargo props beside the road. Record each identity in quest escrow, independent of bag capacity.','Generic materials cannot replace quest cargo, and cargo cannot be sold or consumed in crafting.'),
 ('OPEN13','Choose the first load','MQ02_04','OPN05','SITE_OPEN_ROAD',['MQ02_03_complete'],'bartle_load_order_committed',['bartle_load_order_set'],True,'Choose lamp stock, food parcel or workshop fittings first. Bartle acknowledges that choice and all three are loaded.','Only a short reaction changes; no hidden starving-household consequence.'),
 ('OPEN14','Share the road','MQ02_05','OPN05','SITE_OPEN_ESCORT',['MQ02_04_complete'],'bartle_two_road_legs_finished',['wagon_leg_a_done','wagon_leg_b_done'],True,'Complete two short active stretches. Wagon waits at each visible bay, catches up safely after path interruption and never traps a player behind it.','No added ambush, forced miles-long escort or repeated combat reward.'),
 ('OPEN15','Arrive beneath the town trees','MQ02_06','OPN05','SITE_OPEN_TOWN',['MQ02_05_complete'],'ford_trading_yard_entered',['ford_arrived'],False,'Enter the trading yard. Frame giant local trees first, then bring in market sounds. Bartle introduces the help he received.','Confluence and its Guild investigation still arrive around forty; this is Old Crown Ford.'),
 ('OPEN16','Meet Ketta and reach the inn','MQ02_06','OPN05','SITE_OPEN_TOWN',['ford_arrived'],'wagon_introductions_finished',['ketta_met','inn_invitation_received'],False,'Ketta checks the damaged wheel, Elda hears the useful road account and Bartle directs the player to Dena. Explain the public bench if inspected.','No one explains the divine identities. The first room and meal are available without an unrelated money grind.'),
 ('OPEN17','Supper and first safe night','MQ02_06','OPN07','SITE_OPEN_INN',['inn_invitation_received'],'first_inn_rest_finished',['first_inn_rest','opening_slice_complete'],True,'Share or briefly acknowledge the toast, optionally talk with travelers, then use the bed. Save a safe town morning with the next story hook available.','Warmth, pride and uncertainty coexist. Later visits use ordinary greetings and do not repeat the first toast.')
]
beats=[]
for order,(bid,name,stage,scene,site,req,event,flags,terminal,action,guard) in enumerate(specs,1):
    if terminal:flags=flags+[stage+'_complete']
    beats.append(dict(id=bid,order=order,name=name,quest=stage.split('_')[0],stage=stage,source_scene=scene,site=site,requires_all=req,completion_event=event,grants_flags=flags,completes_stage=terminal,action=action,guard=guard,interaction='Actual world actor/prop within three metres, or a reached authored trigger. Pause the prompt while typing or in modal dialogue. Server/host validates the relevant entity and active stage.',event_policy='One authoritative event ID and monotonic campaign revision. Duplicate or stale events return the original result without reissuing XP, items or dialogue outcomes.',autosave='Commit durable state at the beat boundary, then request SaveManager.autosave_soon. Failed disk writes retain a visible unsaved state and retry; do not announce success early.',retry='Preserve committed flags, cargo identities and receipts. Genuine death uses chapter 43 and a safe physical grave; failed choreography resumes only its active attempt.'))
save('opening_build_beats',beats)

classgear={
 'CL01':['EQ_01_LONGSWORD','EQ_01_SHIELD'], 'CL02':['EQ_01_TWIN_BLADES'],
 'CL03':['EQ_01_CHANNEL_STAFF'], 'CL04':['EQ_01_BOW'],
 'CL05':['EQ_01_WARHAMMER','EQ_01_SHIELD'], 'CL06':['EQ_01_LIVING_FOCUS'],
 'CL07':['EQ_01_DEVICE_BRACER']
}
loadouts=[]
for c in load('classes'):
    loadouts.append(dict(id='OPEN_LOADOUT_'+c['id'],class_id=c['id'],gear=classgear[c['id']]+['EQ_01_COAT','EQ_01_BOOTS'],rarity='D',upgrade_tier=1,equip_level=1,initial_ability=c['id']+'_A01',common_items={'M_COOKING_01':2,'M_FISHING_01':1,'M_FARMING_01':2,'M_WOODCUTTING_01':2,'M_SMITHING_01':1,'TOOL_01_COOKING_KIT':1,'TOOL_01_AXE':1},grant_event='starter_pack_committed',grant_rule='One owner-specific receipt for the selected class and profile. Do not grant all seven kits. The intended starting kit must fit before confirming the new campaign; full inventory stores the unclaimed kit safely.',resource=c['resource'],resource_rule='Use the existing class-specific progression contract; no generic mana label or regeneration rule applied to every class.',presentation='Retain the user\'s existing chosen character and appearance. Creating a campaign test profile does not overwrite their existing roster, gear or saves.',runtime_status='Authored baseline for all seven classes; certify each implemented runner separately. First user playtest prioritizes their existing Warrior.'))
save('opening_build_loadouts',loadouts)

questmap={q['id']:q for q in load('main_quests')}
stage_xp={'MQ01':[120,100,120,100,200,134],'MQ02':[160,360,240,200,400,684]}
rewards=[]
for qid,values in stage_xp.items():
    assert sum(values)==questmap[qid]['class_xp']
    for i,xp in enumerate(values,1):
        rewards.append(dict(id=f'OPEN_XP_{qid}_{i:02}',stage=f'{qid}_{i:02}',class_xp=xp,general_skill_xp=0,currency_copper=questmap[qid]['reward_currency_copper'] if i==6 else 0,equipment_choice_rarity='C' if i==6 else None,equipment_choice_tier=1 if i==6 else None,equipment_choice_pool='Usable family-one weapon or armor from the selected class equipment index; equip level one. Rarity is an item-instance property.' if i==6 else None,receipt_key=f'character_id:campaign_run:{qid}_{i:02}',grant_rule='Apply this stage XP once. Do not add the quest\'s total XP again at turn-in. Credit each currency entitlement once; if equipment is unchosen or the bag is full, retain its pending choice receipt without blocking the story.'))
save('opening_build_rewards',rewards)

recipe_ids=['REC_ASSEMBLY_01','REC_MEAL_01','REC_BUILD_01_WORKBENCH']
recipe_rows=[r for r in load('recipes') if r['id'] in recipe_ids]
subset_items=set()
for row in loadouts:
    subset_items.update(row['gear']);subset_items.update(row['common_items'])
for row in recipe_rows:
    subset_items.add(row['output']);subset_items.update(row['inputs'])
save('opening_content_subset',[dict(id='OPEN_CONTENT',item_ids=sorted(subset_items),recipe_ids=recipe_ids,executable_recipe_ids=['REC_ASSEMBLY_01','REC_MEAL_01'],preview_recipe_ids=['REC_BUILD_01_WORKBENCH'],ability_ids=[a['id'] for a in load('class_abilities') if a['level']<=10],ability_rule='Import definitions for the opening level range; grant only actually learned level signatures and invested tree nodes. A definition is not ownership or runtime implementation.',creature_ids=['CR001'],quest_ids=['MQ01','MQ02'],stage_ids=[f'{q}_{i:02}' for q in ['MQ01','MQ02'] for i in range(1,7)],currency_unit='integer copper',currency_rule='A new named campaign test profile begins at zero copper. Use a versioned campaign adapter over the existing Economy service; preserve original placeholder shard records and original saves. Do not assume one old shard equals one new gold.',universal_skills='All seventeen visible and trainable from level one in the design; first test connects the selected optional actions without granting every recipe.',runtime_mapping='Bind these stable IDs to actual Inventory/Gear definitions and action runners. The HUD projection folder alone is insufficient.')])

objects=[
 ('OPEN_PACK','SITE_OPEN_HOME','The half-ready travel pack','Pack interaction grants OPEN_LOADOUT for the selected class once.'),
 ('OPEN_KEEPSAKE_SHELF','SITE_OPEN_HOME','Letter, small tool and family token','Explicit choose or decline records OP_OBJ01; no stat benefit.'),
 ('OPEN_HOME_GATE','SITE_OPEN_HOME','Garden gate and departure path','Triggers departure after the pack and keepsake decision, with a short farewell option.'),
 ('OPEN_CAMP_WATER','SITE_OPEN_TRAIL','Reachable usable water','Record inspection; no bottle or profession prerequisite.'),
 ('OPEN_CAMP_SHELTER','SITE_OPEN_TRAIL','Dry camp and nearby stable rock shelter','Record inspection and make the safe escape destination readable.'),
 ('OPEN_CAMP_FIRE','SITE_OPEN_CAMP','Prepared camp hearth','Supplied basic means to light it; no Firemaking level gate.'),
 ('OPEN_CAMP_SUPPLIES','SITE_OPEN_CAMP','Supplied food and retained belongings','Meal alternative stays available; dawn recovery never duplicates owned items.'),
 ('OPEN_CARGO_A','SITE_OPEN_ROAD','Lamp stock crate','First unique OP_OBJ02 cargo unit; quest escrow, not ordinary bag inventory.'),
 ('OPEN_CARGO_B','SITE_OPEN_ROAD','Sealed food parcel','Second unique OP_OBJ02 cargo unit; no spoil timer.'),
 ('OPEN_CARGO_C','SITE_OPEN_ROAD','Workshop fittings bundle','Third unique OP_OBJ02 cargo unit; generic fittings cannot substitute.'),
 ('OPEN_WAGON','SITE_OPEN_ROAD','Bartle\'s damaged working wagon','Cargo state and two road leg flags persist; no free player mount ownership.'),
 ('OPEN_PUBLIC_BENCH','SITE_OPEN_TOWN','Public assembly bench','Optional REC_ASSEMBLY_01 at Crafting one; display the level-nine personal bench recipe honestly.'),
 ('OPEN_INN_TABLE','SITE_OPEN_INN','Dena\'s first meal and modest toast','Resolve supper once, with a short acknowledgement option.'),
 ('OPEN_INN_BED','SITE_OPEN_INN','The promised first safe bed','Complete first rest and save the ordinary morning; no purchase prerequisite.')
]
save('opening_build_objects',[dict(id=i,site=s,label=l,interaction=a,range_metres=3,save_scope='Character campaign instance; stable world object identity.') for i,s,l,a in objects])

encounters=[
 dict(id='OPEN_ENCOUNTER_CLASH',beat='OPEN08',site='SITE_OPEN_CAMP',type='Survival scene',combat_targets=[],required_class_ability=None,phases=[{'name':'sky warning','seconds':6,'action':'Hold the safe route in view; allow free camera and optional reduced camera motion.'},{'name':'debris passes','seconds':12,'action':'Three impacts at phase seconds 0, 4 and 8. Each ground patch has a two-second warning and a visible two-metre footprint. Keep a walkable corridor to solid shelter.'},{'name':'shelter and final impact','seconds':4,'action':'Final impact stays outside the shelter. Record success only once the character is inside and the pass ends.'}],damage='A debris hit deals ten percent maximum health before any applicable mitigation, with 0.75 seconds between registered debris hits; no unavoidable cinematic damage. Real death uses the local physical grave.',shelter='Within sixteen metres of the camp start after terrain fit; normal movement alone reaches it. No dash, class, mount or Agility unlock required.',camera='Player control remains available. No panoramic World Tree reveal. Dragon and demon silhouettes/effects use the user\'s supplied visual authority when ready.',failure='Reset the active clash attempt, not the family goodbye, camp preparation or starter items. Preserve original cooldown deadlines. Do not trap a respawning character inside falling debris.'),
 dict(id='OPEN_ENCOUNTER_SCAVENGERS',beat='OPEN11',site='SITE_OPEN_ROAD',type='First required ordinary fight',species='CR001',variant='Dangerous roadside Ruvashi group; this explicit early encounter variant does not change the species catalog\'s level-ten specimen.',level=3,individual_ids=['OPEN_SCAVENGER_A','OPEN_SCAVENGER_B','OPEN_SCAVENGER_C'],waves=[['OPEN_SCAVENGER_A'],['OPEN_SCAVENGER_B','OPEN_SCAVENGER_C']],spawn_trigger='Second pair enters only after the first member resolves and a three-second readable regroup interval.',health='round((100+24*(3-1))*0.60) = 89 per member before existing party scaling.',basic_hit_damage=10,attack_interval_seconds=2.8,tell_seconds=.95,behavior='Lowered forebody and a short cry precede a two-metre lunge. Move aside, defend or use a valid learned technique; recover for 1.2 seconds after the lunge. No mandatory interrupt before its class unlock.',leash='Stop pursuit twenty metres beyond the fight pocket; no attack on the safe wagon bay. A reset restores unresolved members only.',resolution='Defeat or an authored retreat after reaching twenty percent health resolves that member once; all three resolution flags satisfy the approach. Successful retreat prevents the same individual from immediately reaggroing.',loot='Ordinary enemy material/equipment rules, not guaranteed boss gear. Use the first-family Hunting material where appropriate and one receipt per resolved individual per attempt. No unique boss token or divine fragment.',support='Apply approved party scaling at attempt start; up to two companions remain optional and are not additional players. Solo basic attacks and movement provide a viable starting route.',tuning='Concrete first blockout numbers; measure all seven implemented class runners before declaring balanced.')
]
save('opening_build_encounters',encounters)

lines=[
 ('OPEN01','ROLE_BROTHER','first','How far are you actually going?'),
 ('OPEN01','PLAYER','first','Far enough to meet people we have only heard about.'),
 ('OPEN01','ROLE_SISTER','first','Then remember their names. You always forget the best part.'),
 ('OPEN01','ROLE_PARENT_A','first','Eat before you decide how enormous your adventure is.'),
 ('OPEN01','ROLE_PARENT_B','first','Find out for yourself. Come home and tell us.'),
 ('OPEN02','ROLE_PARENT_A','first','You can buy another shirt. Take the food.'),
 ('OPEN02','ROLE_BROTHER','repeat','The pack is ready. You have checked it three times.'),
 ('OPEN03','ROLE_SISTER','keepsake:letter','That one folds small. Read it when the road feels too quiet.'),
 ('OPEN03','ROLE_SISTER','keepsake:tool','Try to bring it back with a better story than a broken handle.'),
 ('OPEN03','ROLE_SISTER','keepsake:token','Keep it somewhere you will actually find it.'),
 ('OPEN03','ROLE_SISTER','keepsake:none','Then leave room for something you find yourself.'),
 ('OPEN04','ROLE_PARENT_B','first','Write when you reach town.'),
 ('OPEN04','PLAYER','first','I will. And I will come back with stories.'),
 ('OPEN04','ROLE_PARENT_A','return','Back for something, or back to tell us? Either way, come in.'),
 ('OPEN07','PLAYER','optional','I wonder how far the road goes.'),
 ('OPEN09','JOURNAL','first','Two enormous creatures collided above the camp. I reached shelter. I do not know what they were.'),
 ('OPEN10','NPC001','first','Easy now. We are both still here. You there—mind the bend. Something is after the spilled food.'),
 ('OPEN10','PLAYER','first','Is the animal hurt?'),
 ('OPEN10','NPC001','first','Frightened. I have it. Clear that approach and I can see to the wagon.'),
 ('OPEN11','NPC001','approach_safe','That gives us room. Thank you. The marked loads are close; leave the loose scraps.'),
 ('OPEN12','NPC001','cargo:one','That is one. The mark on the side tells me who is waiting for it.'),
 ('OPEN12','NPC001','cargo:three','All three. Nothing important left under the wheels, then.'),
 ('OPEN13','NPC001','load:lamps','Lamps first. Sensible. Someone is expecting to finish work after sunset.'),
 ('OPEN13','NPC001','load:food','Food first. You will get along with the people waiting for that parcel.'),
 ('OPEN13','NPC001','load:fittings','Fittings first. Ketta would approve, then tell us we stacked them badly.'),
 ('OPEN14','NPC001','leg_a','We will stop at the broad patch ahead. No use rushing a wheel I do not trust.'),
 ('OPEN14','NPC001','leg_b','Listen. Hammers. We are close enough for someone else to complain about this wheel.'),
 ('OPEN15','NPC003','first','Bartle! Is that wheel leaning, or have you improved the road again?'),
 ('OPEN15','NPC001','first','Neither. This is the one who got us moving again.'),
 ('OPEN16','NPC003','first','Good work getting the load off it. Leave it here while I look underneath.'),
 ('OPEN16','NPC004','first','Tell me where it happened when you have had a breath. We can warn the next cart.'),
 ('OPEN16','PLAYER','clash:describe','There were two creatures above my camp. Bigger than anything I have seen. They struck each other.'),
 ('OPEN16','NPC004','clash:describe','I will write down what you saw. I will not pretend I know what it means.'),
 ('OPEN16','PLAYER','clash:brief','The road was dangerous. I would rather talk after I have eaten.'),
 ('OPEN16','NPC004','clash:brief','Then eat. The warning can start with the bend and the wagon.'),
 ('OPEN16','NPC003','bench:inspect','Those benches are for shared work. Make something useful if you like. We do not charge you for a battered sword.'),
 ('OPEN17','NPC323','first','Wanted to see the world? You picked a decent place to start. Sit down.'),
 ('OPEN17','NPC001','toast','To someone who stopped when they could have kept walking.'),
 ('OPEN17','PLAYER','toast:accept','To finding the road less lonely than I expected.'),
 ('OPEN17','NPC323','bed','There is a bed upstairs. No account to settle tonight; Bartle has explained enough.'),
 ('OPEN17','JOURNAL','rest','I reached Old Crown Ford. They made room for me. I still cannot explain what happened above the camp.'),
 ('OPEN17','NPC323','morning','Morning. There is food left, and Bartle has already started arguing with a basket.'),
 ('OPEN17','NPC323','repeat','Welcome back. Your usual corner is free.')
]
save('opening_build_dialogue',[dict(id=f'OPEN_LINE_{i:03}',beat=b,speaker=a,condition=c,line=l,interrupt='Keep the selected branch and delivered line cursor; resume a safe exchange without replaying rewards. Brief acknowledgement remains available.',voice='Text and subtitles required for first test; voice asset assignment follows the normal production pass.') for i,(b,a,c,l) in enumerate(lines,1)])

tasks=[
 ('OPEN_TASK01','Confirm a non-destructive campaign test profile',[],['scripts/character/character_roster.gd','scripts/save/save_manager.gd'],'Use the existing chosen character appearance. Start a named campaign test run with separate save/receipt scope; preserve existing roster, progress and garage.', 'Old saves still open; campaign start chooses the woodland home rather than the existing garage spawn.'),
 ('OPEN_TASK02','Add persistent campaign state',['OPEN_TASK01'],['scripts/save/save_manager.gd'],'Add a campaign authority service and serialize it into the existing quests section. Keep character UID, quest stage flags, receipts, choices, escrow, encounters and world-instance ID.', 'Saving after each opening beat and reloading resumes that beat; no empty quest dictionary or repeated grants.'),
 ('OPEN_TASK03A','Load real item definitions and campaign currency',['OPEN_TASK02'],['scripts/inventory/inventory.gd','data/inventory/items.json','scripts/economy/economy.gd'],'Import or map opening_content_subset into the actual Inventory/Gear catalogs with correct equipment slot semantics. Add versioned integer-copper display/reward handling over the current placeholder currency service; preserve legacy records.', 'Inventory.item resolves every granted ID, item additions are checked for success, 12,000 copper displays as one gold twenty silver, and no existing shard save is silently revalued.'),
 ('OPEN_TASK03','Route real class actions and XP',['OPEN_TASK03A'],['scripts/hud/ui_actions.gd','scripts/hud/game_bridge.gd','scripts/skills/player_skills.gd'],'Resolve design IDs to actual implemented actions. Send all campaign actions to the gameplay authority. Populate class XP/resource from real character state and use the existing class point schedule.', 'A working display cannot pass if only the UI model takes damage. First user session certifies the existing Warrior; each additional class is tested independently.'),
 ('OPEN_TASK04','Connect persistent WoW targeting',['OPEN_TASK03'],['scripts/skills/player_skills.gd','scripts/hud/game_bridge.gd'],'Implement chapter 39 click/Tab selection, target/focus frames and separate action range checks. game_bridge.target must change the actual gameplay target.', 'A clicked hostile stays selected while the camera turns; friendly selection does not attack; Tab cycles eligible targets.'),
 ('OPEN_TASK05','Fit opening blockout and safe graves',['OPEN_TASK02'],['scripts/save/waypoints.gd','scripts/combat/player_combat.gd'],'Survey the seven candidate site roots and place nearby safe physical graves. Implement 25% health, cleared active advantages and original cooldown deadlines; replace full-health waypoint wake for campaign defeat.', 'No water/cliff/hostile spawn, reasonable run back, full inventory survives and an unavailable long ability does not prevent a retry.'),
 ('OPEN_TASK06','Build home, trail and camp interactions',['OPEN_TASK03','OPEN_TASK05'],[], 'Bind OPEN01 through OPEN07 to stable actors/props and authoritative world events; issue one starter kit and handle all keepsake branches.', 'All selected origins cast their four relatives correctly; declining a keepsake and using supplied food still progress.'),
 ('OPEN_TASK07','Stage clash and dawn',['OPEN_TASK06'],[], 'Use OPEN_ENCOUNTER_CLASH with the supplied dragon/demon visual authority. Preserve movement, safe shelter and the hidden World Tree.', 'The event is survivable through movement alone, retries retain prior state, and dawn restores access without duplicating the pack.'),
 ('OPEN_TASK08','Build Bartle road encounter and cargo',['OPEN_TASK04','OPEN_TASK07'],['scripts/inventory/inventory.gd'],'Stage OPEN10 through OPEN14, the specified scavenger variant, three escrow cargo identities and two wagon legs. Use safe regrouping and one receipt per entitlement.', 'No animal escort timer, no generic-material cargo substitution, no required bag slot and no rewards from repeated resolved events.'),
 ('OPEN_TASK09','Stage town arrival and first inn night',['OPEN_TASK08'],[], 'Implement OPEN15 through OPEN17, Ketta, Elda, Dena and the safe bed. Keep the later market-animal scene separate.', 'Canopy comes before market sound, both main arcs complete, pending gear remains claimable and loading reaches an ordinary town morning.'),
 ('OPEN_TASK10','Populate the existing HUD and sample workshop',['OPEN_TASK03','OPEN_TASK09'],['scripts/hud/ui_state.gd','scripts/hud/content_db.gd','data/hud/layouts/layout_a.json'],'Project actual gear, bags, quest progress, class XP, resource, targeting and cooldowns. Preserve 12 main and 12 secondary slots; remove the first-ten-slot bridge split for executed abilities. Connect optional REC_ASSEMBLY_01 at the public bench.', 'Final two main slots execute real actions, all tooltips show real requirements, the level-nine personal bench stays locked at Crafting one, and one assembly grants one output/15 Crafting XP.'),
 ('OPEN_TASK11','Run the opening acceptance session',['OPEN_TASK05','OPEN_TASK10'],[], 'Run the documented cases on the chosen build and record build ID, class, save, inputs, observed result, captures and defects.', 'Only executed passing cases count as verified; the milestone is a playable opening, not the whole-campaign beta.')
]
save('opening_build_tasks',[dict(id=i,name=n,depends_on=d,inspected_game_paths=[str(G/p) for p in paths],implementation=a,acceptance=e,status='Designed; implementation awaits reviewed handoff.',runtime_tested=False) for i,n,d,paths,a,e in tasks])

cases=[
 ('OPEN_TEST01','Start a new campaign test with the current character','Homestead start preserves appearance and original saves; no garage campaign opening.'),
 ('OPEN_TEST02','Select each of the seven origin families','Exactly the corresponding parents, brother and sister appear; no forced human identity.'),
 ('OPEN_TEST03','Choose each keepsake and then decline on a fresh run','All four branches progress; one or zero non-power keepsake instances are saved.'),
 ('OPEN_TEST04','Reload immediately after packing and interact again','One selected class kit, not another kit or all seven. Inventory and campaign receipt agree.'),
 ('OPEN_TEST05','Reach camp with no gathering or profession XP','Supplied food completes preparation; optional discovery or hunt never blocks the clash.'),
 ('OPEN_TEST06','Walk the clash route without using an ability','Warning, movement corridor and shelter provide a viable route for every body size.'),
 ('OPEN_TEST07','Die during the clash and reload after recovery','Physical safe grave, 25% health, unchanged possessions, cleared active effects and original cooldown deadlines.'),
 ('OPEN_TEST08','Turn the camera and move through home, camp and town','World Tree remains concealed; no late-capital reveal. Approved forest reference guides representative views.'),
 ('OPEN_TEST09','Click, Tab, turn the camera, then attack beyond range','Persistent actual selection; clear range failure; no UI-only damage or automatic unrelated target swap.'),
 ('OPEN_TEST10','Use an implemented action in main slots 11 and 12','Both execute through authority rather than the local demonstration path.'),
 ('OPEN_TEST11','Resolve the roadside group solo in ordinary starting gear','One enemy then two with clear tells; route viable without a companion, rare gear or long cooldown.'),
 ('OPEN_TEST12','Retry the roadside group after defeating one member','Committed resolution persists and unresolved individuals reset coherently; no repeated first-clear receipt.'),
 ('OPEN_TEST13','Fill all ordinary bag slots before collecting cargo','All three distinct quest cargo identities enter escrow and continue the quest; nothing is discarded.'),
 ('OPEN_TEST14','Try the same cargo interaction/event twice','Counter increments only once and remains between zero and three.'),
 ('OPEN_TEST15','Try every load-order choice in fresh runs','The chosen short response plays, all loads travel and no hidden food punishment occurs.'),
 ('OPEN_TEST16','Leave and reload during each wagon leg','Wagon returns to its safe leg state without blocking the player or replaying the completed leg.'),
 ('OPEN_TEST17','Accept equipment with a full bag and reload','Pending choice survives; gold and XP are each granted once; claim completes when space is available.'),
 ('OPEN_TEST18','Finish both main quests and compare XP','Their stage grants total exactly 774 and 2044; no duplicate whole-quest XP is added. Combat XP stays separate.'),
 ('OPEN_TEST19','Craft and cancel a Teral assembly at the public bench','Successful commit consumes two Thaelun and one Veyrite stock for one kit and 15 Crafting XP; pre-commit cancellation returns inputs.'),
 ('OPEN_TEST20','Inspect the personal workbench at Crafting one','Level nine and actual missing inputs are shown; the public bench is usable without owning one.'),
 ('OPEN_TEST21','Sleep, save, restart and revisit Dena','Ordinary morning loads, first toast does not loop and MQ03 remains the next hook, not a completed quest.'),
 ('OPEN_TEST22','Interrupt dialogue with a menu, exit and return','Controls/focus recover; branch and reward state remain consistent; subtitles can be read without voice assets.'),
 ('OPEN_TEST23','Exercise unreadable save, disk failure and backup recovery on disposable test copies','Visible failure or verified backup recovery; no silent fresh campaign, empty quest overwrite or lost item receipt.'),
 ('OPEN_TEST24','Run a party with different opening progress when co-op is implemented','Credit is personal and opt-in for eligible stages; friends cannot consume each other\'s keepsake/cargo or overwrite later progress.')
]
save('opening_build_acceptance',[dict(id=i,setup=s,expected=e,status='not_run',build_id=None,evidence=None,scope='Future game test; design graph checks are separate.') for i,s,e in cases])

assets=[
 ('OPEN_ASSET_FOREST','Approved forest v02','references/forest-visual-target-v02.png','Huge solid 3D vegetation, dense upper and hanging canopy, sunlight openings, mixed natural and unfamiliar color. Keep the wider tree concealed.'),
 ('OPEN_ASSET_FAMILY','Four family actors per chosen origin',None,'Reuse suitable bodies with origin-consistent names, apparel and four roles. Only the selected household spawns.'),
 ('OPEN_ASSET_HOME','Maintained homestead and practical props',None,'Occupied kitchen, shared bench, used furnishings, half-packed bag, keepsake shelf and garden gate.'),
 ('OPEN_ASSET_CAMP','Camp, shelter and debris effects',None,'Clear dry resting spot, readable stable shelter and ground warnings; preserve safe control and visibility.'),
 ('OPEN_ASSET_DRAGON','User-approved dragon mockup/model',None,'The supplied exact mockup controls appearance. Source/model path must come from the character workflow; do not invent a verified asset assignment.'),
 ('OPEN_ASSET_DEMON','User mask-based demon direction',None,'Use the supplied mask/mockup authority and approved redesign. Track the final model/animation path when delivered.'),
 ('OPEN_ASSET_BARTLE','Bartle, wagon and old pack animal',None,'The animal is a recurring working companion, safe during the road fight. No automatic player mount ownership.'),
 ('OPEN_ASSET_SCAVENGER','Native roadside Ruvashi variant',None,'Bind an approved suitable mob model to CR001 and its early variant; preserve telegraph readability and native anatomy.'),
 ('OPEN_ASSET_TOWN','Old Crown Ford trading yard and inn',None,'Giant local trees, maintained timber/stone, colorful awnings, warm occupied inn and accessible bed.'),
 ('OPEN_ASSET_GRAVE','Safe physical waygraves',None,'Visible local memorials with traversable return routes; no implied death of the living family.'),
 ('OPEN_ASSET_SOUND','Forest, home, road and town sound',None,'Quiet home work, canopy movement, distinct clash warnings, cart noise and market layers. Music leaves dialogue and danger cues audible.')
]
save('opening_build_assets',[dict(id=i,subject=s,design_reference=ref,reference_verified=bool(ref and (R/ref).is_file()),production_file=None,requirement=need,assignment_status='Reference verified' if ref and (R/ref).is_file() else 'Production source assignment required') for i,s,ref,need in assets])

save('opening_grave_candidates',[
    dict(id='OPEN_GRAVE_HOME',site='SITE_OPEN_HOME',candidate_local_offset_metres=[12,0,32],requires_discovery=False,purpose='Safe homestead-path return; an existing waygrave does not imply the living family has died.',surface_verified=False),
    dict(id='OPEN_GRAVE_CAMP',site='SITE_OPEN_CAMP',candidate_local_offset_metres=[-36,0,-15],requires_discovery=False,purpose='Sheltered path outside all clash debris footprints; walking route back to the retained camp state.',surface_verified=False),
    dict(id='OPEN_GRAVE_ROAD',site='SITE_OPEN_ROAD',candidate_local_offset_metres=[-48,0,-28],requires_discovery=False,purpose='Outside scavenger pursuit and lunge reach; clear return path to the safe wagon bay.',surface_verified=False)
])
save('opening_delivery_gates',[
    dict(id='OPEN_GATE_DESIGN',name='Design handoff',status='Prepared for review and user queueing',requirement='Current story, WoW targeting, existing HUD, reward budgets, save contracts and physical gravesite recovery agree. Structural checks must pass before packaging.',evidence_scope='Design documents and data only.'),
    dict(id='OPEN_GATE_BUILD_START',name='Begin implementation',status='User will queue with build chat',requirement='Builder checks inspected hooks, preserves current work, fits candidate site roots and graves, assigns the actual asset files and starts persistent campaign integration.',evidence_scope='Not a promise that the map or game is already integrated.'),
    dict(id='OPEN_GATE_FIRST_PLAYABLE',name='First user playable adventure',status='Not yet verified',requirement='Current chosen character can finish the homestead-to-inn sequence, fight through real authority, receive rewards once, recover physically at a grave and resume after restart. Execute the opening game acceptance cases appropriate to this build.',evidence_scope='Requires actual build ID, game tests and user play; all saved game-test cases remain not_run.'),
    dict(id='OPEN_GATE_FULL_BETA',name='Complete campaign beta',status='Later milestone',requirement='Implement and test the full campaign, region travel, supported classes/skills and systems, including the approved ending. Use the wider completion audit and measured playtests.',evidence_scope='The first opening adventure does not establish whole-campaign beta readiness.')
])

stages=load('main_quest_stages')
for row in stages:
    linked=[b['id'] for b in beats if b['stage']==row['id']]
    if linked:
        row['opening_build_beats']=linked
        row['opening_handoff_reference']='44-Opening-Adventure-Build-Handoff.md'
save('main_quest_stages',stages)
mq=load('main_quests')
for q in mq:
    if q['id'] in ['MQ01','MQ02']:q['opening_handoff_reference']='44-Opening-Adventure-Build-Handoff.md'
save('main_quests',mq)

doc='''# Opening adventure build handoff

The first playable adventure runs from the family homestead through camp, the dragon–demon clash, helping Bartle and the first night in Old Crown Ford. It ends in a saved ordinary town morning with the next adventure available. This is the implementation checklist for that milestone; the full campaign remains in the wider package. Review here precedes sending implementation instructions to the build chat.

## What the first session contains

Use the current chosen character and existing HUD. Give control at home, establish the family and departure motive, support optional exploration and a supplied meal, then make the clash an active escape. The roadside encounter teaches targeting and reading an enemy. Cargo recovery and short wagon stages earn a welcome in town. Ketta, Elda and Dena make that welcome practical. The quiet bed closes a complete session with working saves, rewards and recovery.

The first user session prioritizes the current Warrior. All seven class starter definitions are retained; only classes with implemented, tested action runners may be advertised as playable in that build. The entire one-to-one-hundred campaign is not the acceptance scope for this first session. The later escaped market animal, quarry, gathering, waystation rescue and level-forty city retain their saved order.

## Findings in the existing game

Read-only source inspection found a save, inventory, combat and HUD foundation. The inspected save gather method writes an empty quests section and its load route does not restore campaign quest state. Defeat still wakes the character at full health at a waypoint/fallback. The HUD action bridge executes source-tagged game abilities, while other definitions can use a local demonstration path. Its main bar bridge currently covers only ten slots even though the installed interface has twelve. These are concrete integration tasks below, not reasons to redesign the interface.

The [source inspection manifest](data/opening_build_sources.csv) records paths and hashes. Recheck those hooks if the builder changes them. No runtime functionality is established by reading their source.

## Playable sequence

'''
doc+=table(['Beat','Main stage','Player action and completion'],[(b['id']+' '+b['name'],b['stage'],b['action']) for b in beats])+'\n\n'
doc+='''Every beat has one authoritative completion event, explicit prerequisites, persistent flags, an autosave boundary and a retry contract in [the machine-readable sequence](data/opening_build_beats.csv). Intermediate home/town beats do not separately award the main stage. The twelve existing stage IDs remain unchanged.

## Actors and dialogue

Resolve the four family role IDs through the selected origin's saved family cast. Do not always instantiate the human parent from an older MQ01 shorthand. Bartle is NPC001, Ketta NPC003, Elda NPC004 and Dena NPC323. Old Tobin belongs to the later Confluence investigation. Keep family affection, curiosity, Bartle's practical concern and the inn's welcome rather than granting an unexplained chosen-one status.

'''
doc+=table(['When','Speaker','Line'],[(b+' / '+c,a,l) for b,a,c,l in lines])+'\n\n'
doc+='''Subtitles and readable text are sufficient for the first session; voice production remains a separate assignment. Offers, optional replies, repeated visits and interruptions must use the saved branch/line cursor, not restart a reward-bearing scene. Brief acknowledgements let the player keep moving.

## Encounter instructions

The clash gives six seconds of warning, then three debris passes over twelve seconds, followed by a four-second shelter beat. Ground warnings last two seconds, damaging patches have a two-metre footprint, and the safe shelter is within sixteen metres after terrain fitting. Each hit is ten percent maximum health with a 0.75-second repeat-hit interval. Normal movement alone must reach safety. These are first blockout values. Neither manifestation is a damage target; the scene reveals no divine identity or World Tree panorama.

Bartle's fight uses three roadside Ruvashi at authored level three, introduced as one then two. This is an explicit encounter variant, not the catalog's level-ten specimen silently reduced everywhere. Each starts at 89 health before party scaling, deals ten base damage, waits 2.8 seconds between attacks and gives a 0.95-second lunge tell with 1.2 seconds of recovery. A completed retreat below twenty percent health can resolve an individual. Keep the animal safe and keep combat off the road bypass. These ordinary enemies use ordinary loot, not boss guarantees. The [encounter records](data/opening_build_encounters.csv) define retries and attribution.

The player can physically respawn at a safe nearby grave with 25% health, intact gear/items, cleared active advantages and continuing cooldown deadlines. Follow chapter 43; do not let the current full-health waypoint code override it. Keep the failed encounter's reset separate from already completed story facts. A grave must provide a normal way back without a purchased mount or profession shortcut.

## Items and progression

Packing gives one selected class kit: appropriate family-one D/T1 weapon equipment, coat and boots, plus the modest shared supplies in [the seven loadouts](data/opening_build_loadouts.csv). Grant it once to the campaign owner. Preserve the current character appearance and existing saves through a separate named test profile; do not wipe a roster to start the campaign.

The three cargo pieces have separate quest identities and live in escrow, so a full bag cannot block Bartle's recovery. The keepsake is optional personal memory. Recovering the pack at dawn restores access to the already-owned inventory rather than issuing another kit.

The existing MQ01 budget is 774 class XP and 12,000 copper; MQ02 is 2,044 class XP and 16,000 copper. Twelve stage receipts distribute those exact totals. Do not award the aggregate quest XP again. Each final stage retains its existing C-quality family-one equipment choice. Pending equipment survives a full bag; currency and XP entitlements still commit once. Current level bands are pacing targets, so the road is accessible even if main-only XP has not reached the next suggested band.

Load [the opening content subset](data/opening_content_subset.csv) into the actual Inventory/Gear definition paths before granting it. Inventory currently rejects unknown item IDs, regardless of what the HUD displays. Map slot semantics and supported model paths explicitly. The existing Economy service uses placeholder shards; use versioned campaign copper handling, with 100 copper per silver and 100 silver per gold. The new test profile starts with zero campaign copper. Preserve original shard records and original saves instead of silently converting their value.

The optional public-bench sample uses REC_ASSEMBLY_01: two Thaelun and one Veyrite stock produce one Teral assembly kit in eight seconds for fifteen Crafting XP. Supplied starter materials allow trying it without training every gathering skill. An optional permitted timber stand and starter axe can demonstrate Woodcutting. The personal workbench still requires Crafting nine and its actual ingredients; show that requirement instead of pretending it is a level-one recipe. Cancel before craft commitment returns inputs. No crafting objective gates the opening story.

## Existing HUD and saves

Fill existing bars and windows through their current state hooks: health/resource to the player frame, real class XP to set_xp, owned inventory to set_bags, and campaign objectives to set_quests. Use the existing targeting, aura and cooldown displays. Keep the current twelve main and twelve secondary slots, four stance slots and six companion-command slots; six commands do not mean six companions. No locally simulated HUD attack or demo quest action can count as campaign progress.

Persist campaign run ID, character UID, quest and beat flags, origin/keepsake/load choices, cargo identities, scene cursors, encounter resolution, original cooldown deadlines, death recovery, owned item instances, pending reward choices and receipt IDs. Use an atomic save snapshot compatible with the existing inventory/economy records. Loading must restore one consistent revision rather than merging future inventory with earlier quest state. Old saves with an empty quests section stay usable and do not silently start a campaign. Online co-op uses authoritative personal progress; client save rollback cannot mint shared rewards.

## Map and asset blockout

'''
doc+=table(['Site','Existing anchor','Candidate local offset metres'],[(s['id']+' '+s['name'],s['map_anchor'],s['candidate_local_offset_metres']) for s in sites])+'\n\n'
doc+='''These offsets are drawing-board candidates. Survey terrain height, water, slopes, bodies of different sizes and camera clearance before committing the seven roots. Use the installed world as the board and preserve tree/island positions. Place the camp shelter and physical graves on supported reachable surfaces. The opening contains no broad World Tree reveal; the later woodland exit owns that moment.

Forest concept v02 controls foliage coverage, material presence, light and scale. The new dragon follows the user's exact mockup; the demon follows the supplied mask-based redesign. Production model paths are not assigned by guessing. Use [the asset list](data/opening_build_assets.csv) to bind delivered creature work to these roles and record visual review. A temporary labelled model may support an internal mechanics test, but does not pass an exact-reference visual review.

## Build order and acceptance

'''
doc+=table(['Order','Task','Completion condition'],[(t[0],t[1],t[5]) for t in tasks])+'\n\n'
doc+='''[The task dependency graph](data/opening_build_tasks.csv) names current hooks and future integration work. The builder should first prove a persistent quest flag and a real action through the existing HUD, then fit the blockout, connect the sequence and run the acceptance session. This avoids producing a complete-looking quest tracker while the real campaign still has no saved state.

'''
doc+=table(['Case','Test','Expected result'],cases)+'\n\n'
doc+='''All [twenty-four game acceptance cases](data/opening_build_acceptance.csv) start as not_run. Each executed result needs a build ID, chosen class, reproduction steps and evidence. Structural catalog checks do not change these statuses. Record missing actors, collision faults, fake UI-only effects, lost saves and blocked mandatory steps as release blockers for this milestone. Record balance, animation and aesthetic improvements separately when the adventure remains playable.

## Review and delivery

Review the sequence, forest sample, first encounter and source-asset assignments here. Then send this chapter, its linked records and the agreed package to the build chat. A first playable session passes when the user can finish home through the first inn night, use real combat and rewards, recover from death and resume after restarting. Expand toward forty and then the complete campaign using the retained IDs and playtest findings. No fixed completion date is established until the builder has checked the integration tasks against the current build.
'''
(R/'44-Opening-Adventure-Build-Handoff.md').write_text(doc,encoding='utf-8')
queue='''# First playable build queue

Use this card when queueing the agreed opening with the build chat. The story beats have already been approved. Keep the existing character appearance, HUD and installed world layout. Start the first playable adventure from the family woodland homestead and end after the first safe night at Dena's inn in Old Crown Ford.

## What is ready

The [opening handoff](44-Opening-Adventure-Build-Handoff.md) contains seventeen beats, forty-three dialogue lines, two encounters, seven class starter definitions and twelve stage reward receipts. Its dependencies, actual source hooks, minimal content subset and twenty-four game acceptance cases are linked there. The first user test prioritizes the existing Warrior. Additional classes remain part of the design and need their own executable runner checks.

The [actual-map atlas](Map-Design-Atlas.html) links all 120 main stages and 93 retained side adventures to regional or site anchors across eleven regions. It preserves all 31 installed islands and includes resource and settlement candidates. Those links are the drawing-board map layer. Exact actor, resource, doorway and trigger transforms still require terrain, collision and route fitting.

## Build in this order

1. Preserve the current game and character; create a separate campaign test profile and compatible save version. Prove one real campaign flag survives save and reload.
2. Load the opening item definitions into Inventory/Gear, connect integer-copper rewards and route class abilities through real gameplay. Connect persistent click/Tab targeting and all twelve main action slots.
3. Fit the seven opening site roots onto the real terrain. Place the [three local grave candidates](data/opening_grave_candidates.csv) on safe supported ground outside pursuit and debris. Verify walkable return paths, body/camera clearance, water and the hidden World Tree sightline.
4. Assign the real delivered actor and creature models to the opening roles. Use the approved forest reference and exact dragon/demon visual authority. Record missing production files instead of treating a screenshot or catalog entry as a ready asset.
5. Connect home, camp, clash, Bartle, cargo, two short wagon legs, town introductions and the first inn rest. Use the existing stage IDs, dialogue and receipts. Include the public-bench sample as an optional test; no profession grind gates the story.
6. Run the opening game acceptance cases and record actual results, saves and build evidence. Fix progress blockers, fake HUD-only actions, missing collision, duplicate rewards and failed recovery before the user's first complete session. Tune combat, art and pacing from the resulting playthrough.

## Preserve these decisions

Physical PvE respawn uses the nearest eligible grave at 25% health with items and gear intact. Active advantages clear and existing cooldown deadlines continue. No repair costs or corpse retrieval. Class level drives the overall XP bar. The existing UI is filled with real state. The first camp supplies a non-hunting food route. Bartle's roadside animal is already safe; its later market escape is a separate scene. Family remains alive, keepsakes are optional and no early scene identifies Salarn. First town trees are local giants; the broad World Tree reveal stays later.

The first playable session must be labelled by what actually works: the chosen class and origin, home through first inn rest, supported optional workshop activity and verified save/recovery. The complete level-one-to-one-hundred beta remains a later milestone. [Delivery gates](data/opening_delivery_gates.csv) distinguish design readiness, implementation start, first playable and full beta.

## Timing and next checkpoint

The user's target is to begin the build within the next four to five hours. This is a scheduling target, not a measured completion estimate. The builder's first checkpoint is evidence that one campaign flag, one item reward and one real combat action survive a restart through the existing HUD. Continue the approved sequence from that foundation. Do not replace it with a new story outline or wait for every endgame asset to be polished before proving campaign integration.

The user will queue this work with the build chat. This card does not record a dispatch, an implemented map or a passing game test.
'''
(R/'45-First-Playable-Build-Queue.md').write_text(queue,encoding='utf-8')
print(f'Opening handoff: {len(beats)} beats, {len(rewards)} reward receipts, {len(lines)} dialogue lines, {len(tasks)} build tasks, {len(cases)} unrun game acceptance cases.')
