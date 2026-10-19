from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in r.items()} for r in rows)
assets=[]
for n in load('npcs'):
 assets.append(dict(id='ASSET_'+n['id'],entity=n['id'],name=n['name'],family='character',mesh_family=n['people']+' compatible rig and body fit',look=n['role']+' costume from '+n['region']+' material palette; habit: '+n['habit'],scale_m={'Human':1.8,'Elf':1.9,'Dwarf':1.4,'Fish-folk':1.8,'Dragonite':2.0,'Orc':2.05,'Asgardian':2.1,'Gnome':1.1,'Goblin':1.2,'Construct':18,'Little Sentinel':1.3}.get(n['people'],1.8),animation_set='idle, walk, run, turn, listening, talk gestures, sit, work, hit, downed; role-specific interaction',collision='Capsule and physical support agreed with the compatible movement profile.',material='Cinematic 3D material depth, expressive readable shapes and people-specific palette; match approved forest v02 instead of imposing illustrated surfaces or universal cel bands.',status='Design requirement; reuse existing Catalogue assets only after source/runtime review.'))
for c in load('creatures'):
 scales={'Brushrunner':0.8,'Lantern Wolf':1.1,'Quarry Mauler':4,'Cistern Maw':5,'Briarback':7,'Vent Strider':1.5,'Vent Matriarch':5,'Causeway Stalker':2,'Junction Leviathan':12,'Canopy Broodkeeper':3,'Rootwatch Colossus':14,'Glassback':5,'Vault Burrower':4,'Hollowhorn':10,'Avalanche Roc':12,'Hoard Dragon':18,'Ash Kilnback':12,'Embermaw Ancient':14,'Storm Roost Dominant':6,'Crown of Storms':18,'Bracken-Tusk':7,'Lantern Maw':5,'Steamcrest':6,'Mire Crown':8,'Ripple Newt':0.6}
 assets.append(dict(id='ASSET_'+c['id'],entity=c['id'],name=c['name'],family='creature',mesh_family=c['role'],look=c['tell']+' Habitat: '+c['region'],scale_m=scales[c.get('former_draft_label',c['name'])],scale_convention='Approximate longest body dimension or wingspan, not automatically standing height',animation_set='idle, locomotion, turn, feed, hide, gentle handling, rest' if c.get('combat') is False else 'idle, locomotion, turn, feed, warning, light, signature, committed attack, recovery, hit, retreat, down/death',collision='Separate body, readable hit regions and attack sweeps; align to attack timeline data.',material='Organic armor/flesh separation, permanent Anima traits; avoid generic glowing spikes everywhere.',status='Design requirement; named boss scale adjusts to room clearance, never silently clips.'))
for m in load('mounts'):
 assets.append(dict(id='ASSET_'+m['id'],entity=m['id'],name=m['name'],family='mount',mesh_family=m['type']+' mount and seven race saddle fits',look=m['description'],scale_m=3.2,animation_set='idle, walk, run, turn, mount, dismount, stop; aquatic swim or flight/landing where applicable',collision='Ground clearance, passenger anchors and public landing widths.',material='Regional palette and clear rider silhouette.',status='Design requirement, not an imported or tested mount.'))
for i in load('items'):
 assets.append(dict(id='ASSET_ITEM_'+i['id'],entity=i['id'],name=i['name'],family='item or modular variant',mesh_family=i['category']+' authored form; material/appearance variants may share base mesh',look=i['use'],scale_m='Hand-held, worn or modular-building scale according to form',animation_set='Attachment/hand-use pose if interactive; no independent clip for a simple inventory icon',collision='Building pieces need placement/support collision; worn gear uses fit, no extra navigation obstacle.',material='Material-band palette; preserve rough/cut/prepared distinctions and enhancement anchor readability.',icon=i['category']+' original icon silhouette with readable rarity/tier overlays',status='Design requirement; a variant row is not a claim of a distinct new mesh.'))
for a in load('class_abilities'):
 assets.append(dict(id='ASSET_'+a['id'],entity=a['id'],name=a['name'],family='combat presentation',mesh_family=a['class_id']+' class palette and weapon animation family',look=a['effect'],scale_m='Within the actual authored reach, never larger misleading impact graphics',animation_set='anticipation, commitment, impact/channel, recovery; synchronize with server action',collision='Match the visible effect shape and line of sight; no hidden hit beyond the shown reach.',material='Distinct ally/enemy readability and reduced-flash option.',status='Design requirement; effect reuse permitted when its meaning remains clear.'))
for r in load('regions'):
 assets.append(dict(id='ASSET_'+r['id'],entity=r['id'],name=r['name'],family='region kit',mesh_family='Architecture, working props, flora, terrain dressing and sound kit',look=r['role'],scale_m='Existing world metres; no island or tree relocation',animation_set='Ordinary work, ambient movement and device states',collision='Public routes, entrances, water planes, supports and accessibility verified in the live map.',material='Region palette from visual direction; same character/environment shading language.',status='Design requirement; final dressing follows terrain and playtests.'))
for a in load('skill_utility_actions'):
 assets.append(dict(id='ASSET_'+a['id'],entity=a['id'],name=a['name'],family='general skill presentation',mesh_family='Native tool/work interaction for '+a['skill'],look=a['effect'],scale_m='Within the eligible work surface and stated range; never imply a larger harvest radius',animation_set='prepare, attend work, commit, stop/interruption; ordinary actions remain readable',collision='Use the same permission, reach and output checks as the real work action.',material='Restrained Anima cues, not mandatory glare; distinct outlines and shape cues for accessibility.',status='Authored presentation requirement; no generated or imported asset implied.'))
for role in load('opening_family_roles'):
 assets.append(dict(id='ASSET_'+role['id'],entity=role['id'],name=role['role'],family='origin family casting',mesh_family='Selected people-compatible family rig and costume',look=role['relationship'],scale_m='Fit the chosen origin and family casting; no forced human-male protagonist',animation_set='breakfast, packing, goodbye, ordinary home work, conversation and return greeting',collision='Maintain usable homestead paths and player-camera clearance.',material='Maintained lived-in clothing, cinematic 3D presentation and selected regional palette.',status='Family role requirement; exact names and source models await character review.'))
for obj in load('opening_objects'):
 assets.append(dict(id='ASSET_'+obj['id'],entity=obj['id'],name=obj['label'],family='opening story prop',mesh_family='Existing compatible prop or original story-object variant',look=obj['purpose'],scale_m='Readable at player interaction distance',animation_set='carry, inspect, place or interact where appropriate',collision='Only physical use needs collision; inventory objects cannot obstruct navigation.',material='Match the named native material and authored ownership mark.',status='Requirement; link the opening state key to the same prop identity.'))
save('asset_requirements',assets)

objects=[
('OBJ_KETTLE','Borrowed Kettle','S01','Gale','An ordinary dented kettle with three borrowers\' tied cloth marks; empty when returned.'),
('OBJ_INSCRIPTION','Weathered Inscription','S02','Gale','A physical exposed mark and removable supplied cover; source remains in place.'),
('OBJ_LETTER','Forwarded Family Letter','S03','Ari Vale','Folded address and forwarding mark; permitted reading and delivery flags.'),
('OBJ_REPLY','Family Reply','S04','Ari Vale','A differently folded paper returned with permission; not a magical tracking object.'),
('OBJ_FITTINGS','Two Replacement Fittings','S05','Ketta','Cart and shelter parts show distinct loads and tolerances; both have makers.'),
('OBJ_PIE','The Third Pie','S07','Jory Fen','A discreet covered plate, served rather than thrown into a generic loot chest.'),
('OBJ_GARDEN_BOUNDARY','Garden Boundary','S12','Elda Marsh','Visible chosen shelter arrangement that leaves the beds usable.'),
('OBJ_SURVEY_POST','Moved Survey Post','S13','Pem','Old alignment scratch and fresh base disturbance demonstrate the error.'),
('OBJ_AXE','Damaged Work Axe','S15','Osk Reedhand','A broken working edge and repair receipt distinguish it from a threat.'),
('OBJ_MEMORIAL','Named Memorial Piece','S18','Sirin Glassmark','Fine name marks and permitted display placement; no combat buff.'),
('OBJ_COURIER_PARCEL','Highroad Parcel','S19','Tessa Highroad','Written delivery terms and an ordinary useful fitting inside.'),
('OBJ_OLD_SONG','Family Song Record','S22','Maelin','A remembered tune and living family addition, not a mandatory archive key.'),
('OBJ_MINER_TOKEN','Miner\'s Personal Token','S27','Ketta','Small ordinary keepsake at the workface; its original context is recorded.'),
('OBJ_LAMP','Family Lamp','S28','Eris','A tended light with a replaceable fitting, still used after the victory.'),
('OBJ_TROPHY','Mislaid Contest Prize','S29','Jory Fen','A locally overdecorated cup with a recoverable mundane history.'),
('OBJ_BOAT','Hal\'s Boat','S31','Hal','Broken side, recoverable fitting and later first useful launch state.'),
('OBJ_MAP','Maren\'s Private Map','S34','Maren','Missing village marks and a later living address; corrections remain visible.'),
('OBJ_SHELL','Ooli\'s Recording Shell','S37','Ooli','One bounded sound record with an omitted verse; no divine control ability.'),
('OBJ_DOOR_NAMES','Old Courtyard Door','S40','Leth','Earlier household names exposed when later shelving moves.'),
('OBJ_BREON_LETTER','Breon\'s Answer','S41','Breon','A chosen family response that promises no renewed house service.'),
('OBJ_BANNER','Unauthorized Meeting Banner','S43','Jory Fen','A specific political claim, removable or replaced by an agreed sign.'),
('OBJ_MAKER_PLATE','Shared Maker Plate','S46','Tilli','Small and heavy tool histories named accurately on a functioning machine.'),
('OBJ_LEDGER','Dispatch and Receipt Ledger','S47','Brannoch','The original stays at its recorded location; copies preserve source identity.'),
('OBJ_SNIG_TOOLS','Snig\'s Tool Roll','S49','Snig','A cared-for small tool in a poor-looking roll; remains his property.'),
('OBJ_SCULPTURE','The Unfinished Face','S51','Vesk','An ordinary family reference changes one fine feature without a miraculous artifact.'),
('OBJ_ASH_POSSESSION','Named Possession from the Ash','S53','Mazka','A family-selected object, never a random body-farming token.'),
('OBJ_CLAIM_PAPER','The Claimant\'s Family Paper','S56','Corin Ashby','Ordinary ancestry record whose existence does not create sovereignty.'),
('OBJ_MANTLE','Wind-Taken Mantle','S58','Hesta','An ordinary garment caught on a reachable ledge.'),
('OBJ_WORKER_MARK','Earlier Repair Mark','S61','Tilli','A time, name and result correcting the claim that a space was untouched.'),
('OBJ_RESERVE','Signed Refuge Reserve','S68','Rusk','Marked sacks and a concrete allocation distinct from a speech.'),
('OBJ_TWO_NAMES','Two-Name Letter','S69','Leth','Both family accounts retained with permission.'),
('OBJ_ARRIVAL_LOG','Final Arrival Log','S70','Brannoch','A dispatch closes only after the named crew is counted at arrival.'),
('OBJ_IVEN_CONTRACT','Iven\'s Revoked Contract','MQ06','Elda Marsh','Authority over a site is ended on evidence; worker wages secured first.'),
('OBJ_WITNESS_LEDGER','Four-Witness Ledger','MQ08','Maren','Direct sight, rumor, time, bearing and physical observations remain distinguishable.'),
('OBJ_SEIZURE_ORDER','House Storn Seizure Order','MQ14','Hesta','Accountable copies, named recipients and chain of custody.'),
('OBJ_ALIGNMENT_INSTRUMENT','Recovered Alignment Instrument','MQ14','Hesta','Measures bounded surviving network alignment; no soul-command or universe-portal function.'),
('OBJ_CARRIERS','Isolated Chaos Carriers','MQ19','Tilli','Nonliving stone warps permanently and stays outside normal water/Anima circulation.'),
('OBJ_SOUL_POSITIONS','Protected Soul Positions','MQ19','Mother Sentinel','Two anchored protected workings; not inventory gems, not a tradeable soul.'),
('OBJ_OLD_LANTERN','Awakened Survey Lantern','DISC_LANTERN','Gale','Observed-place knowledge, limited agency and opt-out chatter; no universal secret sensor.')]
interact=[]
for oid,name,quest,custodian,look in objects:
 interact.append(dict(id=oid,name=name,quest=quest,custodian=custodian,look=look,states=['unexamined','examined','authorized work','resolved'],transaction='Quest event stores ownership/permission and proof atomically; no duplicate reward.',pvp_eligible=False,tradeable=False,placement='Associated quest map anchor and room/context record; source context is preserved.'))
save('quest_interactables',interact)

performance=[
dict(id='BUDGET_NEAR',subject='Nearby presentation',target='Profile with up to eighty animated near actors; use distance/importance LOD rather than promise this capacity.',measure='CPU/GPU frame time, animation cost, draw calls, overdraw and camera readability'),
dict(id='BUDGET_SWARM',subject='Mother swarm',target='At most twelve detailed nearby young initially; distant waves use instancing/aggregate motion and readable return paths.',measure='Worst-case glass/transparent overdraw, combat tell visibility and animation cost'),
dict(id='BUDGET_WORLD',subject='Shared world',target='Hundred-player shard is a proposed goal; validate smaller parties first, then load scenarios.',measure='Server step, network latency, AI, navigation, saving and transaction throughput'),
dict(id='BUDGET_ASSET',subject='Asset evidence',target='Every unique source family has a source render and matching runtime approval before multiplication.',measure='Silhouette, approved material/light treatment, clipping, scale, texture quality and movement')]
save('production_budgets',performance)
print(f'{len(assets)} asset/variant requirements; {len(interact)} quest interactables')
