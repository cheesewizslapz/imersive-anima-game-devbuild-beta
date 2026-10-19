"""Apply the October 17 opening decisions to design data, never live game data."""
from pathlib import Path
import csv, json, re

R=Path(__file__).parent
D=R/'data'
REFERENCE='32-Opening-Campaign-Continuity.md'

def load(n):
    return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))

def save(n,rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    keys=list(dict.fromkeys(k for row in rows for k in row))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        for row in rows:
            w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in row.items()})

rules=[
('OR01','origin','Family woodland homestead; two parents, brother and sister. Garage is a separate personal addition.','user approved'),
('OR02','motive','Leave at adulthood to discover the world and meet different peoples.','user approved'),
('OR03','family','Breakfast, pack, keepsake, goodbyes; family remains alive and returnable. Exact names and lines are authoring details.','approved sequence; detailed staging authored'),
('OR04','visual','Use approved forest v02; giant local trees first on town arrival, market sound second; World Tree concealed early.','user approved'),
('OR05','tone','Welcome and accomplishment at the inn, mixed with anxiety after the clash.','user approved'),
('OR06','animal','Roadside frightened animal and next-morning market escape are distinct events, both resolved safely.','approved additions'),
('OR07','quarry','Optional D01/S27/S78 Lantern Quarry with Quarry Mauler; S77 theft recovery ends separately. No extra missing crew.','existing accepted design'),
('OR08','hermit','Gale optional; route information needed for rescue supplied independently.','existing accepted design'),
('OR09','waystation','MQ04 finds actionable access; MQ05 rescues Nell; MQ06 reclaims depot; MQ07 reopens road and celebrates.','existing accepted design'),
('OR10','antagonist','Iven Rook is the local salvage antagonist. Thieves and smugglers have their own motives.','existing accepted design'),
('OR11','creatures','Quarry Mauler, Cistern Maw, Bracken-Tusk and Briarback are distinct. No Salarn identity reveal before MQ10.','existing accepted design'),
('OR12','pacing','No optional detour gates during known rescue or fire. Rest and save are allowed without hidden starvation timers.','existing accepted design'),
('OR13','milestone','Confluence regional city and paid Guild investigation at forty; later capitals keep later arrivals.','user approved'),
('OR14','construction','Public and family benches provide the bootstrap for the first personal workbench. No durability or repair bills.','designer access clarification under approved crafting rules'),
('OR15','continuity','Levels are pacing targets, essential progress soloable, optional quests remain available after regional departure.','existing accepted design')]
save('opening_continuity_rules',[dict(id=i,topic=t,rule=v,authority=a,reference=REFERENCE) for i,t,v,a in rules])

# A role is a cast requirement, not a secretly approved name, race or new NPC actor.
family=[
('ROLE_PARENT_A','Parent preparing breakfast','Concern expressed through a useful packed item.','You can buy another shirt. Take the food.'),
('ROLE_PARENT_B','Parent asking for contact','Proud of the departure; wants a letter, not a promise to remain home.','Write when you reach town. It need not be a good letter.'),
('ROLE_BROTHER','Brother at the homestead','Teases the traveler and is curious about the wider world.','If you meet something enormous, remember how big it actually was.'),
('ROLE_SISTER','Sister at the homestead','Wants a story or description when the player returns.','Tell me what the people are like. Everyone only talks about the monsters.')]
save('opening_family_roles',[dict(id=i,role=n,relationship=h,sample_line=line,names='Origin-consistent names remain to be selected; do not reuse an unrelated NPC as a parent.',authority='Authored family-role detail under the approved household',reference=REFERENCE) for i,n,h,line in family])

# Each scene has an observable result and explicit behavior on later visits.
scene_specs=[
('OPN01','Home morning','MQ01',['ROLE_PARENT_A','ROLE_PARENT_B','ROLE_BROTHER','ROLE_SISTER'],'homestead','home_morning_seen','Explore the occupied home, share breakfast, finish the pack and hear why the family wants news.','Parent: Find out for yourself. Come home and tell us.','Family talks about the coming journey; do not replay the first greeting.','Player decides when to leave; packing has no mandatory profession quota.'),
('OPN02','Garden gate','MQ01',['ROLE_PARENT_B'],'homestead gate','home_departed','Choose or decline a personal keepsake, finish the goodbye and walk into the woodland.','Parent: Write when you reach town.','Return visits recognize a journey underway; family is alive.','Keepsake and essentials issued once; all origins share the motive.'),
('OPN03','First camp','MQ01',[],'woodland camp','camp_ready','Find usable water and shelter; supplied food or optional local activity allows a quiet evening.','Player optional: I wonder how far the road goes.','The journal remembers the chosen camp; ordinary resting stays possible.','S25 is optional and never reveals the World Tree.'),
('OPN04','Clash and dawn','MQ01',[],'woodland camp','clash_survived','React to the collision, reach stable shelter, then recover reachable belongings at dawn.','Journal: Two enormous creatures collided above the camp. Their identities are unknown.','The camp shows damage; no repeated first survival reward.','Player never fights the manifestations; save at the safe encounter boundary.'),
('OPN05','Road help and first arrival','MQ02',['NPC001','NPC003','NPC004'],'road and Old Crown Ford','ford_arrived','Secure Bartle and cargo, accompany short wagon stages, see giant local trees, then enter the trading yard.','Bartle: This is the one who got us moving again.','Bartle recalls the recovery; Ketta remembers examining the wagon.','The animal is safe before cargo recovery; cinematic framing cannot remove necessary input.'),
('OPN06','Bartles dependable animal','MQ03',['NPC001','NPC003','NPC323'],'town courtyards and stream','market_animal_returned','Follow the escaped animal through the market, resolve the contained outer-edge danger, return deliveries and inspect the torn strap.','Bartle: I checked every box. Did not check what was carrying them.','Animal remains settled; returned parcels are not reissued.','A short town vignette after the first inn night, not another numbered main quest; no repair bill.'),
('OPN07','First supper','MQ02',['NPC001','NPC323'],'Denas inn','first_inn_rest','Eat, hear a modest toast, speak to travelers or retire; leave space for pride and anxiety.','Dena: Wanted to see the world? Decent place to start.','Later stays offer ordinary greetings; first toast is not compulsory again.','Chronologically before OPN06; stable scene IDs do not specify chronological order. Safe bed without an unrelated grind.'),
('OPN08','Hands for the gathering','MQ03',['NPC004','NPC002','NPC003'],'gathering green','gathering_prepared','Compare Jory and Kettas support ideas, test the joint and see a combined solution carry the table.','Ketta: It will hold the weight. Jory: And leave room for people to sit.','The completed support remains visible and later pays off during evacuation.','Public supplies support every essential action; no mandatory crafting threshold.'),
('OPN09','Nells place','MQ03',['NPC203','NPC004'],'gathering table','crew_inquiry_accepted','Notice the kept meal and lamp; compare Ivens dates with the familys last message and accept the inquiry.','Eris: She said not to save the good bowl. I saved it anyway.','Before rescue Eris asks about useful news; after rescue she acknowledges Nells return.','Concern becomes an inquiry, not a hidden timer; avoid exposing private side-story recipients.'),
('OPN10','Stolen material load','S77',['NPC003'],'cart and theft camp','forge_load_returned','Recover the marked load, collect the route record and finish the paid theft job.','Ketta: Those are the right marks. Now we can stop arguing with the delivery date.','Evidence found at the quarry first is accepted; no duplicate load payment.','Separate from scattered market deliveries and Ivens expedition.'),
('OPN11','Quarry assessment','S78',['NPC003'],'D01 Lantern Quarry','quarry_assessed','Hear the former workers account, pass thieves, confront the Mauler, return work crate and personal marker.','Former worker: Tell me whether it is usable. Not whether you were brave.','Reuse report and returned marker stay recorded; later combat uses an explicit replay context.','S27 shares marker recovery instead of duplicating it. Quarry Mauler is not Briarback.'),
('OPN12','Gales records','S02',['NPC005'],'Gales tower','gale_record_copied','After the borrowed kettle, protect exposed marks and copy readable evidence without removing the source.','Gale: I can read that much. The rest, I would be guessing.','Gale acknowledges the preserved record, not an unfulfilled demand.','Optional context; he neither identifies Salarn nor grants mandatory climbing access.'),
('OPN13','Barricade evidence','MQ04',['NPC003'],'waystation outer camp','rescue_route_known','Compare abandoned work, removed recovery tools and a fastening made from outside; summon the supplied rescue team.','Ketta: An animal did not fasten that. We go in with support.','The crew advances to the rescue threshold; no new unrelated invitation.','Once this flag is set proceed to MQ05 without optional quotas.'),
('OPN14','Reach Nells refuge','MQ05',['NPC007'],'D02 lower halls','nell_refuge_reached','Secure the braced approach, overcome the Cistern Maw hazard and reach the accounted-for refuge.','Nell: We counted this morning. I want the same number at the surface.','Refuge conversation recalls known facts without resetting water or provisions.','Recent expedition stores and accessible water explain survival.'),
('OPN15','Everybody at the surface','MQ05',['NPC007','NPC203','NPC204','NPC205'],'surface return threshold','crew_rescued','Protect the marked escape, let Nell lead, count survivors at the surface and reunite households.','Eris: Sit down first. You can tell me after.','Nell and workers remain safe; family meal and optional follow-ups now change state.','No later event silently re-traps Lenn or Mila; old hall exploration waits until this is complete.'),
('OPN16','Contract revoked','MQ06',['NPC004','NPC007'],'town civic worktable','iven_contract_revoked','Compare testimony and physical evidence, revoke Ivens control and assign a supported reclamation crew.','Elda: A claim does not give him the right to abandon people.','Iven is never described as the lawful site owner again.','Paper supplies authority; it does not remove armed resistance by magic.'),
('OPN17','Depot recovery','MQ06',['NPC001','NPC002','NPC003','NPC006'],'waystation upper depot','depot_secured','Face enforcers, allow surrender, respond to Ivens fire and keep the Briarback away from the escape lane.','Jory: This way. Ketta, the brace. I will hold the opening.','The dispatched crew is accounted for and the cleared depot awaits inspection.','Fire and beast escape run continuously. Already rescued workers are home, not trapped a second time.'),
('OPN18','Road in use','MQ07',['NPC001','NPC003','NPC204','NPC205'],'reopened route','road_open','See the scheduled convoy use repaired space and allow chosen livelihoods to continue.','Bartle: Listen. Wheels. That is what we were trying to get back.','Traffic and worker schedules reflect the reopening.','Inspection precedes opening; no ambush in S30 just to cancel the result.'),
('OPN19','The kept place','MQ07',['NPC004','NPC007','NPC001','NPC203'],'gathering green','guild_recommendation_received','Share the regional celebration, receive a deed-based recommendation and settle the equipment choice.','Nell: There is a place here. You do not have to stand in the doorway.','Optional guests reflect completed stories; incomplete side work remains available.','Reward once; inventory overflow remains claimable.'),
('OPN20','World beyond the woodland','MQ07',['NPC001'],'woodland exit and Confluence approach','confluence_arrived','Take in the earned World Tree vista, then arrive at the regional city with time before the Guild job.','Bartle: Take your time. The road is still here when you finish looking.','The vista can be revisited; Guild contract remains available.','Preserve actual Tree/island positions and future capital reveals; no mandatory fly-through.')]
scenes=[]
for i,n,q,cast,loc,flag,action,line,ret,guard in scene_specs:
    scenes.append(dict(id=i,name=n,quest=q,cast=cast,location=loc,completion_flag=flag,action=action,sample_dialogue=line,return_behavior=ret,guard=guard,interruption='Resume the active safe scene step; preserve committed evidence and completed rewards.',reference=REFERENCE))
chronology=['OPN01','OPN02','OPN03','OPN04','OPN05','OPN07','OPN06','OPN08','OPN09','OPN10','OPN11','OPN12','OPN13','OPN14','OPN15','OPN16','OPN17','OPN18','OPN19','OPN20']
for s in scenes:s['sequence_order']=chronology.index(s['id'])+1
scenes.sort(key=lambda s:s['sequence_order'])
save('opening_scenes',scenes)

objects=[
('OP_OBJ01','Personal keepsake','home_keepsake_chosen','Optional personal memory selected at home; no stat or secret key.','Issued once; cannot block main progression if absent.'),
('OP_OBJ02','Bartles marked road cargo','bartle_cargo_recovered','Three identifiable cargo pieces recovered beside the stranded wagon.','Quest escrow; never interchangeable with generic crafting materials.'),
('OP_OBJ03','Scattered town deliveries','market_parcels_returned','Parcels carried during the later market escape; returned to their recipients.','Separate flags from roadside cargo and S77 shipment.'),
('OP_OBJ04','Torn harness strap','market_animal_returned','NPC story prop showing a sore shoulder and the missed check.','No player durability or paid repair service introduced.'),
('OP_OBJ05','Quarry lamp supplies','quarry_lead_heard','A town delivery prompts an optional conversation about the old quarry.','Lead only; no trapped crew or forced dungeon immediately.'),
('OP_OBJ06','Kettas stamped material load','forge_load_returned','Identifiable shipment stolen in S77.','Return once for payment; generic ore cannot satisfy its identity.'),
('OP_OBJ07','Quarry route record','quarry_route_known','Evidence from the theft camp or prior quarry exploration.','Record retained in journal; no repeat camp required.'),
('OP_OBJ08','Quarry workers personal marker','quarry_marker_returned','Personal history for S27 and S78 at the same site.','One recovery can satisfy both accounts; no duplicate physical token.'),
('OP_OBJ09','Reachable quarry work crate','quarry_crate_returned','Lawful recoverable property distinct from the marker and boss loot.','Return to claimant; cannot consume it to construct a bench.'),
('OP_OBJ10','Copied watchtower marks','gale_record_copied','Gales optional preserved record.','Source stays intact; rescue route has independent information.'),
('OP_OBJ11','Outside barricade fastening','rescue_route_known','Physical proof of deliberate closure.','Evidence persists through failed rescue attempts.'),
('OP_OBJ12','Supplied rescue braces','rescue_support_dispatched','Essential expedition stock, not a player profession contribution.','Replenish at checkpoint; not sellable for a softlock.'),
('OP_OBJ13','Nells passage marks','nell_refuge_reached','Directions created by the recent crew in the refuge.','Do not mislabel as ancient food stores or a magic portal key.'),
('OP_OBJ14','Revoked salvage contract','iven_contract_revoked','Evidence-backed local authority for recovery.','Ivens legal status and civic dialogue change together.'),
('OP_OBJ15','Guild recommendation','guild_recommendation_received','Eldas account of completed useful deeds.','Reissuable journal credential; no world-saving title or early archive access.')]
save('opening_objects',[dict(id=i,label=n,state_key=s,purpose=p,persistence=r,reference=REFERENCE) for i,n,s,p,r in objects])

# Propagate the governing reference into the existing records, not just a new prose island.
quests=load('main_quests')
for q in quests[:7]:
    q['detail_reference']=REFERENCE
    q['continuity_source']='October 17 approved opening discussion plus retained campaign spine'
    q['opening_scene_ids']=[s['id'] for s in scenes if s['quest']==q['id']]
quests[0]['starting_home']='Family woodland homestead; parents, brother and sister; garage excluded'
quests[0]['departure_motive']='Discover the world and meet its different peoples'
save('main_quests',quests)
stages=load('main_quest_stages')
for st in stages:
    if st['quest'] in {q['id'] for q in quests[:7]}:st['detail_reference']=REFERENCE
next(st for st in stages if st['id']=='MQ01_01')['objective']='Spend the opening morning at the family woodland homestead, pack, choose or decline a keepsake, say goodbye to parents, brother and sister, then leave to discover the world and meet its peoples'
next(st for st in stages if st['id']=='MQ02_06')['objective']='Arrive under Old Crown Fords giant local trees, receive fair payment, meet Ketta and Elda through the wagon work, then share supper at Denas inn with welcome, pride and uncertainty'
next(st for st in stages if st['id']=='MQ03_01')['objective']='After the first inn night, follow Bartles escaped animal through town, return its deliveries, then help Elda prepare the gathering and notice Nells unclaimed place'
save('main_quest_stages',stages)
side=load('side_quests')
early={f'S{n:02}' for n in list(range(1,31))+list(range(76,81))}
for q in side:
    if q['id'] in early:q['detail_reference']=REFERENCE
save('side_quests',side)
conversations=load('main_conversations')
first=next(q for q in conversations if q['quest']=='MQ01')
first['offer']='You wanted to see what the world has to offer. Write when you reach town, and come back with a story.'
first['speaker_override']='Selected origin parent at the woodland family homestead; existing origin actor is a binding placeholder, not a replacement for both parents and siblings.'
for c in conversations:
    if c['quest'] in {q['id'] for q in quests[:7]}:c['detail_reference']=REFERENCE
save('main_conversations',conversations)
origins=load('origins')
for origin in origins:
    origin['narrative_home']='Woodland family homestead with parents, brother and sister; fit presentation to selected people.'
    origin['transition']='Begin at the woodland family homestead in the opening region, then walk the common forest route. Existing home_anchor is a survey reference, not permission for an early capital tour or a garage opening.'
    origin['detail_reference']=REFERENCE
save('origins',origins)
family_names={
 'Human':['Vessa Varn','Tovin Varn','Iri Varn'],
 'Elf':['Aevira','Lethorin','Saelith'],
 'Dwarf':['Dovran Stonewake','Kerrik Stonewake','Vela Stonewake'],
 'Fish-folk':['Oru Reedwake','Kelu Reedwake','Sova Reedwake'],
 'Dragonite':['Veshara','Koravel','Ilyra'],
 'Orc':['Rovek','Tazren','Ulvai'],
 'Asgardian':['Eshara','Vaelor','Kyrali']}
npcs=load('npcs');npcmap={n['id']:n for n in npcs};cast=[]
for origin in origins:
    parent=npcmap[origin['actor']]
    parent['role']='Origin parent at the woodland family homestead'
    cast.append(dict(id=origin['id']+'_P1',origin=origin['id'],people=origin['people'],role='ROLE_PARENT_A',actor=parent['id'],name=parent['name'],authority='Existing authored origin parent, now bound to the approved family opening.'))
    for suffix,role,name,habit,history in zip(['P2','BROTHER','SISTER'],['ROLE_PARENT_B','ROLE_BROTHER','ROLE_SISTER'],family_names[origin['people']],['Asks for a letter, then pretends the reply can wait.','Measures an unfinished household project against the travelers packed bag.','Keeps asking about the people the traveler hopes to meet.'],['Has made a useful life at the woodland home and supports the departure while worrying about the distance.','Is pursuing a small project at home and wants a future adventure of his own, without abandoning his present life.','Collects accounts of unfamiliar places and wants the traveler to notice ordinary people as well as enormous monsters.']):
        nid='NPC_'+origin['id']+'_'+suffix
        row=dict(id=nid,name=name,people=origin['people'],region='R01',role='Origin '+('other parent' if suffix=='P2' else suffix.lower()),goal='Keep a living family connection while the player discovers the wider world.',history=history,relationships='Selected origin household: parents, brother, sister and the player. No knowledge of Salarns divided soul.',habit=habit,authority='Designer family casting under the October 17 approved household; name is a reviewable default.',postwar_state='Remains available at the homestead and hears the players chosen account of the journey.')
        if nid in npcmap:npcmap[nid].update(row)
        else:npcs.append(row);npcmap[nid]=row
        cast.append(dict(id=origin['id']+'_'+suffix,origin=origin['id'],people=origin['people'],role=role,actor=nid,name=name,authority='Authored default; selected origin only. Does not overwrite the players chosen name.'))
save('npcs',npcs);save('opening_family_cast',cast)
familytext='## Family casting defaults\n\nThese are authored starting names for the four approved family roles, adapted to the selected people. They are editable character details, not a change to the seven playable origins or a forced player surname. Only the selected household appears in the opening. All remain available for later contact.\n\n| People | First parent | Other parent | Brother | Sister |\n| --- | --- | --- | --- | --- |\n'
for origin in origins:
    names_for_origin=[c['name'] for c in cast if c['origin']==origin['id']]
    familytext+='| '+origin['people']+' | '+' | '.join(names_for_origin)+' |\n'
familytext+='\n'
chapter=R/REFERENCE;t=chapter.read_text(encoding='utf-8')
t=re.sub(r'<!-- FAMILY_CAST_START -->.*?<!-- FAMILY_CAST_END -->\n','',t,flags=re.S)
t=t.replace('## Main quest one A Fire of Your Own','<!-- FAMILY_CAST_START -->\n'+familytext+'<!-- FAMILY_CAST_END -->\n\n## Main quest one A Fire of Your Own')
chapter.write_text(t,encoding='utf-8')
branches=load('quest_branches')
for branch in branches:
    if branch['id']=='BR_KEEP':
        branch['options']=['letter','small tool','family token','decline keepsake']
        branch['effect']='Personal memory and optional homecoming acknowledgment; no stat or progression advantage, including if declined.'
save('quest_branches',branches)

# Give each retained optional story a concrete character/detail beat and a pacing home.
flavor={
1:('After first town rest','Different borrowers remember different kindnesses from Gale; the kettle has an identifiable repaired handle, not a glowing quest aura.'),
2:('Before known rescue route','Gale admits which marks he cannot read. Cover and copying supplies are provided; preserve the inscription rather than loot its stone.'),
3:('Gathering preparation','Ari Vale hesitates before handing over the old envelope. Ask permission before reading its address; Bartles route makes delivery plausible.'),
4:('After a natural return interval','A reply is affectionate without promising the family will move back. Ari chooses how to answer; player dialogue cannot force reconciliation.'),
5:('Gathering preparation','Ketta and Orla show the intended loads for their different parts. A practical mismatch explains the disagreement without declaring either incompetent.'),
6:('Later workshop visit','Both marks appear on the completed fitting. Their familiar argument continues with more respect; the result is seen in use.'),
7:('Gathering preparation','Jory lowers his voice when the extra meal proves deliberate. The household is not named to the whole market.'),
8:('Gathering or later shared supper','Place the meal normally and let the household join without a public gratitude scene. A missed festival uses a later supper.'),
9:('Leisurely outward outing','The fish-folk visitor knows the animal; the local fisher knows the bank. Their accounts become complementary rather than a joke about ignorance.'),
10:('Later river outing','An ordinary meal or documented sighting closes the curiosity. The animal is existing regional life, not a new transformation caused by the player.'),
11:('Early town exploration','Small sheltered tracks and damage under the beds reveal a young nuisance animal. Keep it distinct from the dangerous pasture pack and OPN06 threat.'),
12:('Return to the gardener','A boundary protects the vegetables while alternate shelter gives the animal somewhere to go. The creatures altered body stays altered.'),
13:('Regional exploration before urgent rescue','Pem checks his instrument competently; one physical reference post has moved. No new dimensional rupture is invented.'),
14:('Next outing after S13','Place markers and see a worker follow them. The main rescue independently has a viable approach if this chain is skipped.'),
15:('Workshop visit','Osk Reedhands tool needs practical work. Witnesses distinguish carrying an axe from threatening somebody; Osk has his own temper and humor.'),
16:('Safe preparation interval or after road opens','Osk finishes the ordinary job. An apology is offered, but he decides whether to accept it.'),
17:('Regional exploration','Sirin Glassmark discusses what a memorial must withstand before speaking about the person it honors. No dragon identity reveal.'),
18:('After time for the commissioned work','The recipient contributes their own memory. Display happens with consent, not as a compulsory speech at Nells reunion.'),
19:('Regional exploration','Tessa Highroad produces the actual terms of a delivery. Her conduct complicates prejudice while leaving the wider political dispute unresolved.'),
20:('Safe later town visit','Resolve a concrete mismatch of expectation and promise. This is a personal delivery, not an international treaty.'),
21:('Regional exploration','Maelin remembers a route and a song but not a human friends name. Ask about a particular household without turning memory loss into mockery.'),
22:('After the road opens','A living descendant can now make the trip and knows another verse. They have a present life; no automatic restricted archive pass.'),
23:('After crew_rescued','Lenn wants station work; Mila wants surface work. Both choices are valid. Neither must return underground to repay the player.'),
24:('After road_open','Deliver practical supported supplies to their chosen workplaces. Later visits show both people contributing on their own terms.'),
25:('Before the first clash','A visible safe detour leads to an old campsite and a modest cache. It frames mist and nearby forest, never the whole World Tree.'),
26:('After the first inn night','Dena has let a ghost story outgrow a bad latch and a clever animals entrance. Discover the physical explanation; no mandatory pet award.'),
27:('Optional quarry visit','The former workers token has a recognizable personal mark. Share recovery with S78 and preserve where it was found.'),
28:('Quiet interval after rescue or later return','The lamp keeper has ordinary work and a present life beyond grief. A replacement fitting helps; it does not summon a spirit or activate a portal.'),
29:('Gathering leisure','The lost contest trophy has a proportionate comic explanation. Later arrivals encounter another contest or hear the story, not an auto-failed objective.'),
30:('After road_open','Accompany a recovered worker on a useful independent trip. Let their decisions matter. No surprise fight erases the newly safe road.'),
76:('Early town-region work','The herder uses the path after the dangerous pack is removed. Its marked sack is recovered, and the practical payment closes a straightforward combat job.'),
77:('Before known rescue route','The abandoned cart and stamped load make the theft specific. The returned shipment completes the job before the quarry lead begins.'),
78:('Optional level 14–20 outing','Thieves occupy cutting tunnels; falling stone dust warns of the Mauler. Return the work crate and the S27 marker without inventing another missing crew.'),
79:('Optional scouting before rescue urgency','A safe observation point introduces Bracken-Tusks territory. Return when ready; the hunt never gates Nells rescue and does not replace Briarback.'),
80:('Before depot operation or after its completion','Lawful cargo is traced to independent smugglers under the ford. Retain ownership evidence; do not call them Ivens secret worldwide network.')}
details=[]
for q in side:
    if q['id'] not in early:continue
    window,beat=flavor[int(q['id'][1:])]
    details.append(dict(id='DETAIL_'+q['id'],quest=q['id'],name=q['name'],levels=q['levels'],window=window,stages=q['stages'],character_detail=beat,return_state='Acknowledge the actual recorded result; once-only personal rewards do not duplicate.',urgent_behavior='Do not issue a diversion during known trapped-crew rescue or active fire; remain available afterward.',reference=REFERENCE))
save('opening_side_details',details)
doc=(R/REFERENCE).read_text(encoding='utf-8')
section='## Side adventure placement and personal detail\n\nThe original thirty opening side stories and five later-added combat branches remain distinct. These thirty-five detail records are not thirty-five newly added quests. Level bands guide pacing; urgent rescue and evacuation always take precedence.\n\n'
for row in details:
    section+=f'### {row["quest"]} {row["name"]}\n\n**When:** {row["window"]}. Level {row["levels"][0]}–{row["levels"][1]}.\n\n{row["character_detail"]}\n\n'
    for i,step in enumerate(row['stages'],1):section+=f'{i}. {step[0].upper()+step[1:]}.\n'
    section+='\n'
doc=re.sub(r'<!-- SIDE_DETAILS_START -->.*?<!-- SIDE_DETAILS_END -->','<!-- SIDE_DETAILS_START -->\n'+section+'<!-- SIDE_DETAILS_END -->',doc,flags=re.S)
(R/REFERENCE).write_text(doc,encoding='utf-8')

# Regenerate the compact campaign from current records so HTML, prose and CSV agree.
text='# Campaign quest cards\n\nThe twenty main arcs, 120 stages and 93 retained side adventures keep their stable IDs. For the detailed level-one-to-forty sequence, family origin, Bartle scenes and waystation continuity, use [Opening campaign continuity](32-Opening-Campaign-Continuity.md). Its October 17 decisions supersede earlier summaries.\n\n'
for q in quests:
    text+=f'## {q["id"]} {q["name"]}\n\nLevel {q["levels"][0]}–{q["levels"][1]}, {q["region"]}.\n\n'
    for st in stages:
        if st['quest']==q['id']:text+='- '+st['objective']+'.\n'
    text+='\nLasting result: '+q['outcome']+'\n\n'
text+='## Side adventures\n\n'
for q in side:
    text+=f'### {q["id"]} {q["name"]}\n\n{q["region"]}; prerequisite: {q["prerequisite"] or "local discovery"}.\n\n'
    text+=''.join('- '+a[0].upper()+a[1:]+'.\n' for a in q['stages'])+'\n'
text+='## Persistence and pacing\n\nQuest facts commit once. Retain completed evidence, rescued people and pending rewards across saves. Retry only the active failed encounter. Optional work stays available after regional departure, and never delays a known rescue or active evacuation. Main XP, combat and selected side work must be measured in play; the level bands are pacing targets, not hard road gates.\n'
(R/'08-Campaign-and-Side-Quests.md').write_text(text,encoding='utf-8')

for name in ['06-Peoples-NPCs-and-Dialogue.md','15-Quest-Conversations-and-Ambient-Life.md','24-Conversation-State-and-Care.md','30-Cinematic-Blocking-and-Playable-Scenes.md']:
    p=R/name;t=p.read_text(encoding='utf-8')
    t=re.sub(r'\n<!-- OPENING_REFERENCE_START -->.*?<!-- OPENING_REFERENCE_END -->\n','\n',t,flags=re.S)
    first,rest=t.split('\n',1)
    note='\n<!-- OPENING_REFERENCE_START -->\nThe October 17 [opening continuity reference](32-Opening-Campaign-Continuity.md) governs the family homestead, Bartle, Dena, gathering and waystation sequence. Use its scene records with this chapter; earlier origin shorthand or sample exchanges do not override those decisions.\n<!-- OPENING_REFERENCE_END -->\n'
    p.write_text(first+'\n'+note+rest,encoding='utf-8')

# Explicit public access solves the first-bench dependency without silently changing recipe balance.
bootstrap=[dict(id='BOOTSTRAP_WORKBENCH',item='BUILD_01_WORKBENCH',recipe='REC_BUILD_01_WORKBENCH',crafting_level=9,station_access=['family-owned usable bench at the starting homestead','free public bench in Old Crown Ford'],support_stations=['free public forge','free public kiln for starter fuel','family hearth'],forge_access='Public forge for basic Copperwork; ingredients or finished components can also be bought.',recipe_known='Visible from the first workshop visit, with unmet requirements shown.',required_for_main_story=False,reference=REFERENCE)]
save('opening_crafting_access',bootstrap)

assert len(quests)==20 and len(stages)==120 and len(side)==93
assert len(details)==35 and len(scenes)==20 and len(objects)==15
print('Opening continuity: 7 linked arcs, 20 scenes, 35 retained side-detail records, 15 object records; existing quest counts preserved.')
