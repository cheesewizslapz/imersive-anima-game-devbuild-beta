from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
# Ordered shots have local metres, relative to the named focus. They are a
# blockout specification, not fabricated final camera transforms in the map.
scenes=[
('SC01','First night clash','MQ01','chosen origin camp','The player sees two impossible creatures without learning their identity.',[
 ('camp edge',5,[-3,1.6,4],55,'Over the player toward the quiet fire, a moving shadow interrupts ordinary sound.','Crickets and a small fire; a distant pressure sound arrives before the light.'),
 ('clash silhouette',7,[0,1.7,0],68,'From the ground, silhouettes cross above a ridge; show one readable dragon/demon collision, never a cosmic history montage.','Two distinct creature calls, impact then ringing silence; reduced-flash setting replaces the light pulse.'),
 ('escape direction',3,[2,1.8,4],55,'A falling ember reveals the safe ground route beside the player; return to ordinary third-person control.','Music yields to falling debris and the readable route cue.')]),
('SC02','A place at the table','MQ03','P01 gathering green','Ordinary people make the town worth returning to.',[
 ('shared work',4,[-4,1.6,5],55,'A mismatched table is steadied by two people already known to the player.','Tools, quiet joking and cloth moved across timber.'),
 ('empty place',3,[1,1.4,3],50,'Hold the prepared place for the missing worker without an ominous magical effect.','Conversation continues around a brief gap; no revelation sting.'),
 ('invitation',4,[0,1.6,3],50,'A neighbor moves a bowl into reach; the player may sit or keep walking.','Let the invitation finish, then resume local bustle.')]),
('SC03','Confluence arrival','MQ08','R03 arrival stable','The regional city is a reward, with time before the job.',[
 ('approach',6,[-3,2,5],65,'Bartle and the player pass from a narrow road into the moving market.','Cart wheels open into voices and unfamiliar instruments.'),
 ('living scale',5,[0,2,0],68,'Show workshop, market and Guild landmark in a single orienting direction; no fly-through to unseen capitals.','Layer identifiable work sounds rather than one undifferentiated crowd loop.'),
 ('parting',5,[2,1.7,3],52,'Bartle indicates a meeting place and continues his own business; control remains with the player.','Personal voice stays above the market without muting the whole city.')]),
('SC04','Stillwater descent','MQ09','P05 supported visitor route','An ordinary lake contains an inhabited homeland.',[
 ('surface',5,[-3,1.8,4],60,'The capsule starts beside familiar reeds and ordinary water; keep the accessible exit visible.','Ropes and dock creaks give way to water pressure.'),
 ('depth opens',8,[0,1.6,0],70,'Valleys, fauna and Anima-lit routes emerge as visibility changes; the enclosure is visible before entering.','Sound narrows underwater; distant living calls, not an empty silent aquarium.'),
 ('dry threshold',5,[0,1.6,3],55,'Cross the maintained visitor lock into breathable streets with people unloading goods.','Muffled water becomes ordinary footsteps and a nearby work song.')]),
('SC05','The city before the tree','MQ10','P06 public approach','Old streets and later living branches are one layered city.',[
 ('old stone',5,[-2,1.6,4],55,'A root bends around an older doorway rather than replacing every trace of the earlier city.','Broom against stone, leaves and a household greeting.'),
 ('canopy lift',7,[0,2,0],68,'The supported public route reveals inhabited layers and the first distant island feeder proposal after its approved construction.','Wooden lift, wind, birds and a low circulation tone; no electric-cable buzz.'),
 ('public court',5,[3,1.7,4],55,'The player arrives among work and food before the restricted archive.','Nimra welcomes the visitor in ordinary city sound.')]),
('SC06','The archive truth','MQ10','SET05 operations archive','Independent evidence identifies Salarn, without handing out a complete cure.',[
 ('witnesses',6,[-3,1.6,4],52,'Oren and Saelin stand beside the exhibit rather than above a throne-bound interrogation.','Sparse room ambience; testimony is captioned.'),
 ('the strike',7,[0,1.6,3],50,'The recorded final opening, Mother committed to it, and the chaos-infused strike remain spatially legible.','Old battle sound is filtered as recorded material, distinct from a current alarm.'),
 ('two traces',6,[1,1.6,3],50,'One coherent presence becomes two distorted traces; compare with field observations the player already collected.','A paired sound recurs from the opening, now intelligible as a connection.')]),
('SC07','Mother answers','MQ11','R06 isolated terminal','A person returns to limited contact before her battle body is safe.',[
 ('small circuit',5,[-2,1.5,3],50,'Tilli checks the isolated feed while the vast assembly remains dark.',"One relay and the player's movement; no premature triumph swell."),
 ('old question',6,[0,1.6,3],50,'A small answering light asks for remaining evacuees. Show the listener before demanding another answer.','Evacuation route seven. Report remaining persons. Hold through the spoken line.'),
 ('boundary',5,[2,1.6,3],55,'The terminal marks the larger unsafe network while the player retains a usable return route.','A low, steady signal confirms contact, not full awakening.')]),
('SC08','Asgard earned','MQ14','R10 public terraces','A long-teased capital is inhabited, beautiful and politically accountable.',[
 ('lower stairs',6,[-3,1.7,4],55,'Laundry, carrying work and a market precede the broad cliff view.','Footsteps and residents before ceremonial music.'),
 ('capital reveal',8,[0,2,0],70,'The view expands over terraces and sky while the arrival direction remains understandable.','Wind and a restrained melodic arrival; avoid covering speech.'),
 ('ordinary doorway',5,[2,1.6,4],55,'Hesta opens the independent office where evidence can actually be examined.','A latch and an ordinary greeting ground the scale.')]),
('SC09','The guardian stands','MQ16','D11 cleared deployment route','Mother and the young become a coordinated battlefield force.',[
 ('brace',4,[-6,2,7],60,'Ground-level framing shows the armored body find stable support; no weightless pop-in.','Deep physical joints and a controlled network call.'),
 ('waves',6,[0,2,0],65,'Young divide around an obstacle and rejoin at a weak point; the useful crew route remains readable.','Near units have distinct movement; distant swarms use a broader texture.'),
 ('return',4,[3,1.8,5],55,'A damaged unit withdraws through a path held by the player; the battle task continues.','Recall cue is audibly distinct from an attack cue.')]),
('SC10','Western coherence','MQ17','P10 rescue arena','A moment of personhood rewards the rescue without making the threat harmless.',[
 ('refuge first',4,[-3,1.7,4],60,'Frame the occupied shelter and safe route before revealing the creature above it.','Vesk gives a practical readiness report.'),
 ('recognition',4,[0,1.7,0],65,'During a player-earned interruption, the dragon turns its force away from the shelter.','Its call briefly loses the hostile paired undertone.'),
 ('carrier cost',4,[2,1.6,3],55,'Isolated nonliving stone warps while the soul position stabilizes; no corpse or lootable soul gem.','Mother confirms hold; the carrier creaks rather than dissolving into harmless glitter.')]),
('SC11','The second position','MQ18','P11 rescue arena','The same learned method works under a different danger.',[
 ('heat lane',4,[-3,1.8,4],60,"Mazka's secured retreat is visible through the heat, not a group of helpless anonymous extras.",'Human voices remain audible under the elemental roar.'),
 ('interruption',4,[0,1.8,0],65,"The demon's rush stops in the prepared interval created by the player's actions.",'The corruption motif breaks; this does not become a full divine speech.'),
 ('not yet joined',5,[2,1.6,3],55,'Two stable status indicators remain deliberately separate while the second carrier locks into isolation.','Mother: Second position stable. Do not join them.')]),
('SC12','Outside the seal','MQ20','R11 outer battlefield','Ashkarath fully escapes before restoration finishes.',[
 ('fracture',3,[-5,1.8,7],65,'Show the failing prison face and the clear external landing beyond it.','A material fracture precedes the alarm.'),
 ('escape',5,[0,1.8,0],68,'The entire enemy crosses the broken boundary; Mother and the young hold the approach in the same spatial frame.','Containment lost. Ashkarath is outside the seal.'),
 ('player purpose',3,[2,1.8,4],55,'Return behind the player facing the interrupted working and visible objective.','Crew calls identify the rehearsed fallback; control returns before another attack.')]),
('SC13','Salarn reunited','MQ20','R11 protected reunion working','The two soul halves unite, chaos separates, and Salarn survives whole.',[
 ('last reversal',4,[-3,1.8,5],60,'Two responses approach while the curse attempts opposition; the player-restored path remains visible.','The opening clash motif reverses into one coherent phrase.'),
 ('separation',4,[0,1.7,4],60,'Chaos enters the isolated carriers; the two manifestations cease as separate forms. No descendants transform back.','Stone strain stays audible under the changing motif.'),
 ('return',5,[2,1.7,4],55,'Salarn stands exhausted among the working crew, not as an invulnerable replacement protagonist.','I can hear you. All of you. Keep going. I cannot finish this alone.')]),
('SC14','The players strike','MQ20','R11 exposed enemy sustaining pattern','Earned player power kills Ashkarath while allies hold the opening.',[
 ('opening',3,[-2,1.7,4],55,'Mother disrupts the external workings and Salarn prevents their reformation; the weak point is visible.','The opening is yours; the decisive input is never swallowed by the line.'),
 ('class action',4,[2,1.5,4],58,'Use the current class finisher after the player acts. A missed input retries from the phase checkpoint; no NPC takes the blow.','Weapon or technique carries impact; mix avoids a screen-obscuring roar.'),
 ('confirmation',5,[-3,1.7,5],60,'The enemy form fails, crossing closes, foreign stone becomes inert and Salarn remains present alive.','No rising enemy pulse or survival stinger. Salarn confirms the end.')]),
('SC15','A place still here','MQ20','P01 homecoming','Victory returns to the ordinary life that gave the adventure meaning.',[
 ('road open',5,[-3,1.7,4],60,'Travelers use the repaired route while familiar people continue useful work.','Ordinary wagon sound returns from the first region.'),
 ('table',5,[0,1.5,3],50,'Nell offers the place prepared before her rescue; side-story outcomes choose the present guests.','There is a place at the table. No speech unless you insist on ruining the meal.'),
 ('continue living',5,[2,1.7,4],60,'Return control in the town. The next prompt is ordinary available life, not immediate resurrection of the defeated enemy.','The familiar local melody resolves without drowning out nearby conversation.')])]
records=[];shots=[]
for sid,name,q,anchor,purpose,seq in scenes:
 records.append(dict(id=sid,name=name,quest=q,anchor=anchor,purpose=purpose,nominal_seconds=sum(s[1] for s in seq),time_rule='First blocking target; voiced lines may hold the shot. Never cut required speech because a nominal second count elapsed.',presentation='Optional framing accents around playable action; no enemy damage while input is removed.',skip='Skip to the same safe state with a concise journal summary; no missed reward or divergent canon.',party='Private story scene or party-ready boundary. Personal skip does not vote to advance another player; resume at the shared safe checkpoint.',replay='Journal recollection clearly labeled historical; no first-clear reward duplication.',authority='Designer staging for review, not rendered or runtime-tested cinematics.'))
 for j,(focus,seconds,offset,fov,action,sound) in enumerate(seq,1):
  shots.append(dict(id=f'{sid}_SHOT{j:02}',scene=sid,order=j,focus=focus,seconds=seconds,local_camera_offset_m=offset,fov_degrees=fov,action=action,sound=sound,collision='Raycast/sweep from focus to proposed camera, shorten toward focus if obstructed. Preserve horizon and accessible reduced-motion mode.',accessibility='Full captions, speaker labels, reduced flashes, adjustable camera movement and third-person no-cut alternative.'))
save('cinematic_scenes',records);save('cinematic_shots',shots)
doc='# Cinematic blocking and playable scenes\n\nFifteen scenes and forty-five ordered shots provide concrete staging for the accepted story. Durations are first blocking targets, local offsets are metres from the named shot focus and FOV is in degrees. These are design records to fit to the existing map, not fabricated final world-camera transforms or finished animation. The exact central dialogue remains in [the reveal and finale script](23-Reveals-and-Finale-Script.md).\n\n'
for s in records:
 doc+=f'## {s["name"]}\n\n{s["quest"]}; {s["anchor"]}. {s["purpose"]} Nominal framing time {s["nominal_seconds"]} seconds, with speech holds and immediate gameplay return.\n\n'
 for shot in [x for x in shots if x['scene']==s['id']]:doc+=f'- {shot["order"]}. {shot["focus"]}: {shot["action"]} Sound: {shot["sound"]}\n'
 doc+='\n'
doc+='## Implementation handoff\n\nUse [scene state contracts](data/cinematic_scenes.csv) and [ordered shot records](data/cinematic_shots.csv). Check every composition against the final character proportions, source geometry, supported travel and camera collision. Camera control never removes a necessary combat response. In a shared world, stage the private scene or a safe synchronized encounter boundary; never freeze unrelated players or let them damage an unresponsive viewer. Replays preserve historical outcomes and do not resurrect Ashkarath in present-day canon. The archive exhibit sequence remains locally explorable; these short framing shots do not turn it into one mandatory long movie.\n'
(R/'30-Cinematic-Blocking-and-Playable-Scenes.md').write_text(doc,encoding='utf-8')
print(f'{len(records)} scene contracts; {len(shots)} ordered shots')
