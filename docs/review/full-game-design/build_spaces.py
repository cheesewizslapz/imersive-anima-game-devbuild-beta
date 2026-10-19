from pathlib import Path
import json,csv,math
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)

# Room topology is local to an authored dungeon, not fabricated collision results
# in the existing world. Entrances stay bound to the separate atlas candidates.
roomdefs=[
('D01',[
('Sorting Yard',42,34,'Abandoned rails and a cart with the delivery mark','Recover a cargo tag from the cart after fighting two thieves','A hanging counterweight points toward the cutting-tunnel entrance'),
('Cutting Gallery',64,18,'Alternating exposed stone and occupied work shelves','Open the freight shutter with an ordinary reachable crank','Side alcove contains the miner\'s personal token; no new lost crew'),
('Dust Court',38,40,'Falling dust and a gouged stone shoulder','Fight Quarry Mauler with two broad lateral escape lanes','A broken cart demonstrates the charge before the arena locks'),
('Return Winch',24,18,'A lift frame visible from the sorting yard','Lower a stable cargo lift to the cleared entrance','Workers can assess reuse without claiming the whole quarry is safe')]),
('D02',[
('Braced Threshold',24,22,'Tools left ready to leave and outside fastenings','Inspect the fastening and secure the retreat checkpoint','Proof of human agency before any animal attack'),
('Work Spine',74,16,'Old labor marks and recent scavenger feeding','Clear packs in two separated work bays','Stable slab color/shape differs from loose burrow rubble'),
('Refuge Cistern',44,42,'Nell\'s ration marks and living voices beyond stone','Defeat Cistern Maw, reach survivors and count them','No decorative corpse replaces a promised survivor'),
('Escape Ramp',58,20,'Nell\'s passage marks and supplied braces','Hold work pauses while crew makes the exit usable','Optional old meeting room only unlocks after rescue completion')]),
('D03',[
('Store Shell',30,24,'Lawful crate marks under an ordinary depot floor','Find the loading stair and confront a lookout','Nothing implies an ancient divine conspiracy'),
('Holding Bays',58,28,'Raised dry ledges beside shallow flooded bays','Clear specific smugglers and retrieve the cargo list','An optional animal bay has safe footing and an exit'),
('Loading Chamber',42,36,'Marked goods tied to a river exit','Confront the lieutenant and recover owned cargo','A surrender ends armed resistance without requiring every guard dead'),
('Lower Dock',32,24,'Daylight and a practical boat tie','Open the return gate from inside','The dockworker identifies goods, not the player\'s ancestry')]),
('D04',[
('Cooling Shelf',30,24,'Steam beyond a dry mineral ledge','Learn pressure warning with a harmless first vent','Maren can mark a safe route before workers enter'),
('Work Reach',62,20,'Old outlet tools and freshly redirected water','Clear Vent Striders from the approach','Hot water comes from the established rockfall diversion'),
('Outlet Room',42,34,'Visible blocked channel and return groove','Protect workers, remove obstruction and verify temperature','First completion leaves the outlet repaired'),
('Deep Vent Pocket',48,42,'An optional lower cavity beyond a clear work boundary','Fight Vent Matriarch and mark the safe boundary','A return ladder opens to the cooling shelf; main repair never requires this')]),
('D05',[
('Old Foundations',48,26,'Human doors now below water with later access fittings','Use the supported dry approach and fight a passage predator','Older stone does not show events centuries before they happened'),
('Memorial Walk',50,24,'A postwar memorial added to older construction','Inspect the permitted account while Pellow checks arrivals','No drowning timer runs during historical reading'),
('Service Junction',56,44,'Flow plates, enclosure supply and an altered animal','Overcome Junction Leviathan and protect the regulation repair','Wide maintenance bays support every class on grounded surfaces'),
('Cargo Side Gallery',38,28,'Working-animal harness marks beside illicit cages','Optional poacher confrontation and safe animal return','Exit connects to the inhabited district after safety')]),
('D06',[
('Caretaker Steps',36,22,'Old inspection posts swallowed by ordinary growth','Make the approach safe without damaging civic supports','Public city remains distinct from this abandoned worksite'),
('Brood Gallery',60,24,'Young retreating from an arthropod guardian','Fight only the territorial guardian in a wide work bay','The young are an environmental warning, not a bonus kill quota'),
('Instrument Court',54,44,'A stopped observation frame under roots','Confront the large canopy animal and retrieve the field book','No magical token grants archive access'),
('Public Return',30,20,'A marked sheltered walkway into tended ground','Open a maintenance gate from inside','A caretaker visibly uses the repaired route later')]),
('D07',[
('House Beneath Towers',40,34,'A human address plate inside foreign stone','Follow local permission and the surviving domestic plan','Residents are partners, not occupants to evict'),
('Fused Street',72,26,'Stairs enter walls that belonged to another capital','Clear a specific extortion crew and mark solid return points','An inert arch never becomes a functioning dimensional shortcut'),
('Mineral Court',50,42,'Exposed seams where a Glassback feeds','Fight the scavenger away from crew supports','Friendly Sentinel lamps use a separate ally shape'),
('Regulated Terminal',32,28,'Earlier repair notes and one isolated circuit','Support Tilli\'s safe communication test','Mother answers from limited power, not an instantly restored battle body')]),
('D08',[
('Loading Floor',56,38,'Workers\' seized tools and mixed ancestral fittings','Confront the specific armed foreman','Goblins outside that crew have neutral routes'),
('Engineering Archive',50,28,'Old machine diagrams and independent experiment records','Recover permitted records with context','The ledger is read here; do not relocate the original as generic loot'),
('Lower Work Boundary',76,26,'A burrow cut across a damaged network run','Protect limited restoration from a deep creature','Snig\'s optional passage is helpful, not the only access'),
('Resonance Hall',64,52,'Solid pillars and the great terror\'s horn warning','Hold access and complete a bounded interruption test','Safe exit and readings matter as much as the boss reward')]),
('D09',[
('Reconnaissance Shelf',46,26,'Discarded treasure pieces beside huge prints','Observe the territory and choose whether to proceed','Retreat remains available before committing'),
('Nest Approach',72,30,'Lesser inhabitants use a broad broken walkway','Clear or bypass lesser nests along the wide route','No forced flight, no secret relation to Salarn'),
('Hoard Chamber',92,70,'A huge independent dragon and layered old treasure','Fight the dragon using three surviving stone shelters','Its first canonical defeat is death; repeats are challenge recollections'),
('Treasure Return',36,28,'A lower return gate and manageable loot cache','Claim earned rewards and open the safe return','Full inventory sends items to the visible reward tray')]),
('D10',[
('Service Threshold',30,22,'Maintained terrace opening into abandoned galleries','Inspect permission and the crew\'s old work marks','A side route, not the capital\'s compulsory public entrance'),
('Roost Galleries',68,28,'Feathers and storm-charged perches above solid walkways','Fight reachable predators from grounded space','No newly required flying ability'),
('Observation Niche',38,30,'An old star plate and a readable facsimile shelf','Recover optional cultural record with permission','It does not replace Hesta\'s custody evidence'),
('Storm Court',66,50,'Grounded alcoves and a storm-roost dominant animal','Confront the roost animal and assess the maintenance route','Return terrace remains intact and inhabited')]),
('D11',[
('Connection Halls',54,34,'Compatible couplers and workers\' marked stop points','Secure a safe connection path','Existing Little Sentinels are identified as allies'),
('Salvage Work Bay',64,42,'A paid intruder crew stripping abandoned equipment','Confront its captain and protect repair crews','No hostile sentient child is offered as scrap'),
('Fault Isolation',56,46,'An independent work assembly repeating a broken pressure cycle','Disable its exposed power feed after the shown warning','The fault is mechanical, not remote command through an intact prison'),
('Deployment Apron',90,62,'A broad field-test exit and a real threatened crew','Help Mother deploy, shield the crew and recall damaged young','The successful restoration remains true after leaving')]),
('D12',[
('Barricade Reach',50,34,'A specific marauder camp across an old work route','Clear the armed barrier with local permission','Residents control the approach decision'),
('Cooling Shelf',66,26,'Safe basalt beside heat-adapted predator trails','Protect a crew passage through alternating safe bays','The main refuge is already moving; no optional hunt delays evacuation'),
('Kilnback Basin',86,70,'Huge plated animal and sequential venting plates','Fight the kilnback with broad lateral routes','This animal is not the demon or a soul fragment'),
('Outer Station',44,36,'An old station connection visible beyond the cleared workface','Inspect, test and open the return route','The result supports the Last Working without immediately failing again')])]
rooms=[];edges=[]
for did,defs in roomdefs:
 for j,(name,w,l,look,action,detail) in enumerate(defs,1):
  # Distinct local rooms with short, readable connecting passages.
  x=[0,60,140,220][j-1];z=[0,18,-12,12][j-1]
  rooms.append(dict(id=f'{did}_ROOM{j:02}',dungeon=did,name=name,local_center=[x,0,z],size_m=[w,48 if did=='D09' and j==3 else 30 if did=='D11' else 18 if j==3 else 12,l],visual_landmark=look,interaction=action,continuity_detail=detail,entry_width_m=6,minimum_combat_clearance_m=8,optional=(did in ['D04','D05'] and j==4),dressing='Three work props showing actual use, one recognizable route marker, one personal/context detail; keep combat floor unobstructed.',light='Readable route silhouette and safe/unsafe contrast without color-only tells.',layer='Local authored space; not a claim of carved live terrain.'))
  if j>1:edges.append(dict(id=f'{did}_EDGE{j-1:02}',dungeon=did,origin=f'{did}_ROOM{j-1:02}',destination=f'{did}_ROOM{j:02}',width_m=6,return_route='Unlock a visible return shortcut after final objective; never trap the player behind a skill gate.'))
save('dungeon_rooms',rooms);save('dungeon_room_connections',edges)

# Three numeric moves per family. These are initial authored attack values,
# not claims that imported animations already match them.
attacks=[]
for c in load('creatures'):
 if c.get('combat') is False:continue
 movement='charge' if any(s in c['name'] for s in ['Mauler','Tusk','Steamcrest','Glassback','Hollowhorn']) else 'dive' if any(s in c['name'] for s in ['Roc','Dragon','Storm']) else 'burrow surge' if any(s in c['name'] for s in ['Maw','Burrower']) else 'territorial sweep'
 for j,(name,tell,active,recovery,coef,reach) in enumerate([
  ('Testing Strike',0.7,0.25,0.9,0.8,4),
  (movement.title(),1.2,0.6,1.6,1.6,14),
  ('Committed '+movement.title(),1.8,0.9,2.4,2.2,18)],1):
  attacks.append(dict(id=f'{c["id"]}_MOVE{j}',creature=c['id'],name=name,tell_seconds=tell,active_seconds=active,recovery_seconds=recovery,damage_coefficient=coef,reach_m=reach,warning=c['tell'],counter=c['counter'],selection='No repeated heavy move without one other action; no lethal unavoidable overlap.',phase='Light in all phases; signature after first teach; committed version below 30% health.',collision='Sweep actual shown attack volume; cover blocks unless explicitly broken by a prior shown action.'))
save('creature_attacks',attacks)

# Dungeon-specific details that must not be flattened into one creature template.
enc=load('dungeons')
for e in enc:
 if e['id']=='D03':e['boss_actor']='ENEMY_SMUGGLER_LIEUTENANT';e['boss_creature']=None
 if e['id']=='D10':e['boss_creature']=next(c['id'] for c in load('creatures') if c['name']=='Storm Roost Dominant')
 if e['id']=='D11':e['boss_actor']='ENEMY_FAILED_ASSEMBLY';e['boss_creature']=None
save('dungeons',enc)
enemies=[
dict(id='ENEMY_SMUGGLER_LIEUTENANT',name='Cistern Lieutenant',motive='Profit from identified stolen cargo; not divine service.',moves=[dict(name='Hooked Sweep',tell=1.0,recovery=1.4,power=1.4,counter='Step outside the shown hook arc.'),dict(name='Loading Signal',tell=1.6,recovery=2,power=0,counter='Interrupt the call or deal with two ordinary reinforcements.'),dict(name='Last Crate',tell=1.8,recovery=2.4,power=2,counter='Leave the marked falling-crate lane.')],surrender='At 10% health, disarm and secure custody; loot/reward comes from recovered cargo and earned payment.'),
dict(id='ENEMY_FAILED_ASSEMBLY',name='Independent Work Assembly',motive='Repeats a damaged local work cycle; no hostile personality or trapped Sentinel child.',moves=[dict(name='Pressure Arm',tell=1.2,recovery=1.6,power=1.6,counter='Move behind the visible arm arc.'),dict(name='Vented Cycle',tell=1.8,recovery=2.2,power=2.2,counter='Reach the marked cool bay before the vent opens.'),dict(name='Exposed Feed',tell=2,recovery=3,power=0,counter='Interact with or attack the ordinary exposed feed during the safe pause.')],surrender='Disabled safely; do not depict a healthy Little Sentinel being dismantled for loot.')]
save('special_encounter_actors',enemies)
text='# Dungeon room plans and enemy attacks\n\nForty-eight authored rooms define the twelve destination routes. Local coordinates are design blockout coordinates, independent of live terrain; entrances remain attached to the atlas. Widths, light, readable props and shortcuts should be tested in a small slice before art dressing. Seventy-two numeric creature moves provide a starting combat contract; animation events must be aligned in the playable build.\n\n'
for did,defs in roomdefs:
 text+=f'## {did}\n\n'
 for room in [r for r in rooms if r['dungeon']==did]:text+=f'### {room["name"]}\n\n{room["size_m"][0]} × {room["size_m"][2]} metres at local {room["local_center"]}. {room["visual_landmark"]}. {room["interaction"]}. {room["continuity_detail"]}.\n\n'
text+='## Attack and checkpoint acceptance\n\nA shown tell must precede its hit volume by the recorded interval. Light pressure cannot occupy every safe response to a heavy. Recovery is a real punish window, not a looping animation with hidden instant damage. Cover has explicit destruction state and a visible warning before losing protection. Boss-room entry shows the retreat/checkpoint rule. Narrative rescue success persists through challenge replay. Solo allies operate parallel supports; no room has a two-real-player switch. Data: [rooms](data/dungeon_rooms.csv), [connections](data/dungeon_room_connections.csv), [creature moves](data/creature_attacks.csv), [special opponents](data/special_encounter_actors.csv).\n'
(R/'18-Dungeon-Rooms-and-Attack-Timelines.md').write_text(text,encoding='utf-8')
print(f'{len(rooms)} rooms, {len(edges)} connections, {len(attacks)} creature moves')
