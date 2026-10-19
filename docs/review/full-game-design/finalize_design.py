from pathlib import Path
import json,csv,re,math
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in r.items()} for r in rows)

items=load('items');recipes=load('recipes');skills=load('skills');unlocks=load('skill_unlocks')
skillmap={s['id']:s['name'] for s in skills}
for recipe in recipes:
 rid=recipe['id']
 if rid.startswith('REC_GEM_') and rid.rsplit('_',1)[-1] in ['HEART','EDGE','VEIL','LENS']:
  recipe['skill_level']+=['HEART','EDGE','VEIL','LENS'].index(rid.rsplit('_',1)[-1])*2
 if rid.startswith('REC_RUNE_') and rid.rsplit('_',1)[-1] in ['TIDE','CINDER','ROOT','STORM']:
  recipe['skill_level']+=['TIDE','CINDER','ROOT','STORM'].index(rid.rsplit('_',1)[-1])*2
 if rid.startswith('REC_BUILD_'):
  form=rid.split('_',3)[-1]
  recipe['skill_level']+=8 if any(x in form for x in ['WORKBENCH','FORGE','HEARTH','KILN','TABLE','WHEEL','ALEMBIC','WORKSTATION','SHELTER','CASE','LIFT']) else 4 if any(x in form for x in ['BED','CHAIR','CHEST','PLANTER','LAMP']) else 0
 recipe['skill_level']=min(100,recipe['skill_level'])
 recipe['xp']=round(12+3*recipe['skill_level'])
save('recipes',recipes)

recipeby={}
for rec in recipes:recipeby.setdefault((rec['skill'],rec['skill_level']),[]).append(rec['id'])
perks={
'Fishing':('A missed tension release no longer makes the school flee; the catch still requires completion.','When this skill is pinned, show visible school activity within twenty metres.'),
'Cooking':('Prepare a queued pair of meals in one setup; inputs and XP remain per actual output.','Preview the complete meal/drink effect and remaining overlap before consuming.'),
'Mining':('Choose the next visible seam face without putting the owned tool away.','Pinned tracking highlights exposed ore within twenty metres, never buried treasure through walls.'),
'Smithing':('Prepare a pair of metal blanks in one setup, with unchanged input/output totals.','A forge preview shows the required metal component for a pinned recipe.'),
'Crafting':('Furniture recipes for this material family become available where named below.','Public/home workstation recipes for this family become available where named below.'),
'Runecraft':('The Root-mark recipe for this family becomes available.','A comparison view shows which installed elemental behavior will be replaced.'),
'Gemcutting':('The Veil cut for this family becomes available.','The inspection view highlights the inclusion preserved by the chosen cut.'),
'Woodcutting':('Pack three harvested logs into one material stack without another action; no extra yield.','Pinned tracking identifies managed harvest trunks within twenty metres; civic supports stay protected.'),
'Firemaking':('A clean-draft shutter setting reduces smoke visuals at your own stove, with the same heat output.','Preview the fuel consumption and final heat for a queued process.'),
'Foraging':('An inspected plant can be identified from its visible leaf before entering interaction range.','Pinned tracking shows mature local plants within twenty metres, not every rare plant on the map.'),
'Alchemy':('Prepare paired flasks in one setup; consume ingredients and grant XP per actual output.','Compare the active and proposed brew effect before drinking; identical effects still do not stack.'),
'Farming':('Water four adjacent cultivated beds in one action with an owned kit.','An irrigation preview shows which owned beds share a connected water source.'),
'Hunting':('Track direction from a visible fresh print without repeating the full examination.','Mark a safe observation point on the local map; no omniscient creature location.'),
'Relic Recovery':('Brace a supported piece using a supplied wedge before lifting; context record remains required.','Compare the recovered fitting against its permitted public record without another town return.'),
'Anima Tending':('Hold the measured bypass at its safe setting while replacing a bounded fitting.','The local gauge displays upstream/downstream pressure together, with no universal prediction.'),
'Agility':('Recover to the last safe foothold after a missed optional traverse, without a second long run back.','Show an alternate local descent when a ledge has already been inspected.'),
'Beastkeeping':('Recognize one observed comfort cue for this habitat family.','Display the current companion care need without repeating a dialogue prompt.')}
for u in unlocks:
 name=skillmap[u['skill']];within=(u['level']-1)%10;refs=recipeby.get((u['skill'],u['level']),[])
 u['recipe_ids']=refs
 if u['level']==100:u['unlock']='Master field certificate and cosmetic station crest; retain all previous practical unlocks.'
 elif within==0:u['unlock']='Begin '+u['family']+' work and the explicitly listed matching recipes.'
 elif within==4:u['unlock']=perks[name][0]
 elif within==8:u['unlock']=perks[name][1]
 else:u['unlock']='Practice improves action speed by 0.5 percentage points; combined skill/tool speed capped at 30%.'
 if refs:u['unlock']+=' Recipes: '+', '.join(refs)+'.'
save('skill_unlocks',unlocks)

brew_effects=[('heal',21,30),('poison cleanse',1,30),('physical shield percent max health',8,30),('cold resistance percent',10,30),('poison resistance percent',15,30),('heal over five seconds percent max health',28,30),('supported breath minutes',10,30),('fire resistance percent',15,30),('knockback resistance percent',15,30),('heal percent max health',30,30)]
for it in items:
 if it['id'].startswith('M_ALCHEMY_'):
  b=it['material_band'];effect,value,recovery=brew_effects[b-1];it['effect']=dict(stat=effect,value=value,duration_seconds=600 if effect not in ['heal','heal percent max health','poison cleanse'] else 0,shared_recovery_seconds=recovery)
 if it['category']=='meal':it['effect']=dict(stat='maximum health percent',value=5+0.5*it['material_band'],duration_seconds=1800,stack_group='one meal')
 if it['category']=='tool':it['effect']=dict(stat='work speed percentage points',value=2*(it['material_band']-1),cap_shared=30)
 if it['category']=='trinket':it['effect']=dict(trigger='assist ally',stat='shield percent maximum health',value=3,cooldown_seconds=30,duplicate_stacking=False)
save('items',items)

upgrades=[]
for t in range(2,11):
 upgrades.append(dict(id=f'UPGRADE_T{t:02}',target_tier=t,character_level=[1,10,20,30,40,50,60,70,85,100][t-1],crafting_level=1+10*(t-1),inputs={f'M_SMITHING_{t:02}':t+1,f'M_CRAFTING_{t:02}':math.ceil(t/2),f'BOSS_COMPONENT_{t:02}':1},requires='Existing equipment instance at tier T-1; no skip or duplicate output.',result='Same instance, tier raised by one; all enhancements, dyes and identity retained. Recalculate base power, armor and tier-scaled affix magnitudes from the target tier using the original equipment profile; original material appearance is preserved.',stat_tier_band=t,success_percent=100))
save('upgrade_recipes',upgrades)

# Individual service appearances may move without making a second person.
npcs=load('npcs');dialogue=load('dialogue_lines')
extras=[
('King Oren','Elf','R05','Eternal elven king','Saw the old binding and the cost of lending Salarn\'s power; pride makes sharing dangerous methods difficult.','Keep the city and channels safe without turning memory into unquestionable authority.','I remember the battle. That does not mean I understood every part of it.'),
('Queen Saelin','Elf','R05','Eternal elven queen','Kept refugees\' accounts through the war and recognizes omissions in the court\'s own record.','Let living witnesses and material evidence correct each other.','Ask what we saw. Then read what the workers wrote while we were elsewhere.'),
('Eris','Human','R01','Nell\'s mother','Kept a meal and lamp ready after the contractor stopped answering her questions.','Welcome Nell home without demanding an immediate return to ordinary courage.','You do not have to tell it all tonight. Your place is still here.'),
('Lenn','Human','R02','Rescued worker choosing the station','Learned to repair canvas shelters while waiting under stone; wants a useful public stopping place.','Choose station work with a safe surface route and accountable employer.','I would like to go back. That is not the same as saying it was all right.'),
('Mila','Human','R01','Rescued worker choosing surface work','The refuge ceiling\'s sounds stay with her; she wants daylight and a job she chose.','Make a surface livelihood without being called less brave.','I know how to build a sound wall. I would prefer the sky above it.'),
('Ari Vale','Human','R01','Keeper of the delayed letter','A family moved after a bad harvest and correspondence lost its forwarding address.','Offer contact without forcing a return.','I am not asking them to come back. I am asking where an answer should go.'),
('Osk Reedhand','Orc','R01','Traveling worker with the misread axe','Left a conquest band and learned paid timber work; carries a damaged tool to Orla.','Finish the job and decide whether to accept an apology.','It is a broken axe. I was hoping someone would notice that before the rest of me.'),
('Sirin Glassmark','Dragonite','R01','Traveling memorial craftsperson','Vesk\'s cousin trades work along the early road and carries a small family commission west.','Finish a private memorial without turning grief into a public performance.','The little marks take longest. A name should not look hurried.'),
('Maelin','Elf','R01','Long-lived traveler who forgot a name','Recognizes a path and a song but has lost a human friend\'s name across generations.','Recover a living connection without pretending perfect memory.','I remembered the tree beside the door. I am ashamed that it was easier than remembering who opened it.'),
('Tessa Highroad','Asgardian','R01','Courier keeping a modest promise','Took civilian delivery work to avoid house service and has a parcel delayed by a closed route.','Make the written promise real without speaking for the whole kingdom.','I have one parcel, one promise and several opinions about the road.'),
('Soven','Fish-folk','R04','Second household singer','His family\'s verse was omitted from a recording people now call complete.','Be credited without destroying the other household\'s inheritance.','I do not want their song erased. I want you to hear where ours belongs.'),
('Mira Venn','Human','R03','Independent adventurer companion','Paid field work taught her to interrupt a threat before boasting about damage.','Travel under a mutual agreement and keep her own contacts.','I will take the left approach. If it changes, tell me before you turn it into a heroic surprise.'),
('Tovren','Asgardian','R10','Former terrace guard companion','Left house service after protecting a worker during a disputed order.','Use protection as a profession rather than proof of rank.','I know where they expect you to stand. I am more interested in where the danger is.'),
('Selli','Elf','R05','Wandering caretaker companion','A relative changed permanently in a flow accident; careful maintenance became a chosen vocation.','Help without selling a false cure.','We can stop the next injury. We need not call that a small thing.')]
names={n['name']:n['id'] for n in npcs}
for i,(name,people,region,role,history,goal,line) in enumerate(extras,201):
 nid=f'NPC{i:03}';names[name]=nid
 npcs.append(dict(id=nid,name=name,people=people,region=region,role=role,goal=goal,history=history,relationships='Named local families and the associated quest record',habit='Character-specific conduct follows the stated history and role.',authority='designer supporting character; royal witness role is established canon',postwar_state='Continues chosen ordinary work or relationship after the recorded quest.'))
 dialogue.append(dict(id=f'{nid}_greeting',speaker=nid,state='first_meeting',line=line,interruptible=True,repeat_after_seconds=300,priority='personal'))
originrows=[]
originpeople=[('Human','Anel Varn','start_human','A parent who repairs ferry awnings and measures departures by whether the traveler packed a dry shirt.'),('Elf','Thaelor','start_elf','An older relative who tends an outer garden and encourages a journey beyond familiar branches.'),('Dwarf','Bera Stonewake','start_dwarf','An aunt who keeps a surface workshop and values a sound promise more than a prestigious employer.'),('Fish-folk','Ilu Reedwake','start_fish','A household elder who handles surface trade and knows why a visitor might want dry paper.'),('Dragonite','Yval','start_dragonite','A relative who keeps family carvings and believes ancestry should be carried rather than obeyed.'),('Orc','Nemi','start_orc','A sibling in a roadside diaspora household, making a home apart from conquest-minded warbands.'),('Asgardian','Orun','start_asgard','A sibling among the lower settlements who dreams of a self-chosen journey rather than a house appointment.')]
for i,(people,name,anchor,history) in enumerate(originpeople,251):
 nid=f'NPC{i:03}';names[name]=nid
 npcs.append(dict(id=nid,name=name,people=people,region='R01',role='Origin household contact',goal='Support the player\'s chosen departure and remain a real home connection.',history=history,relationships='The player household; knows public local history, not the restricted archive truth.',habit='Checks an ordinary packed object before saying goodbye.',authority='designer origin variant',postwar_state='Offers a familiar table and hears what the player chooses to tell.'))
 originrows.append(dict(id='ORIGIN_'+people.upper().replace('-','_'),people=people,actor=nid,home_anchor=anchor,common_camp='R01',transition='Optional household scene at the existing origin marker, then a short local travel montage to the common lower-country route; no early full capital tour.',keepsake=['letter','small tool','family token'],class_restriction=None))
save('origins',originrows)
save('npcs',npcs);save('dialogue_lines',dialogue)
side=load('side_quests');convos=load('side_conversations')
giver_changes={3:'Ari Vale',4:'Ari Vale',15:'Osk Reedhand',16:'Osk Reedhand',17:'Sirin Glassmark',18:'Sirin Glassmark',19:'Tessa Highroad',20:'Tessa Highroad',21:'Maelin',22:'Maelin',23:'Nell',24:'Mila',38:'Soven'}
for q in side:
 n=int(q['id'][1:]);q['reward']['class_xp_formula']='round((180 + 35*L + 4*L*L) * 0.18), L = current overall level, no grant past cap'
 if n in giver_changes:q['giver']=names[giver_changes[n]]
sidebands=[(10,17),(17,24),(10,17),(31,40),(10,17),(10,24),(10,17),(31,40),(10,17),(17,24),(10,17),(17,24),(17,24),(17,24),(10,17),(10,24),(17,24),(31,40),(17,24),(31,40),(17,24),(38,40),(31,38),(38,40),(1,5),(5,17),(14,24),(10,24),(10,17),(38,40),(40,45),(45,51),(42,51),(60,80),(45,51),(50,56),(45,51),(50,60),(51,60),(51,60),(61,65),(74,79),(61,65),(61,65),(65,70),(65,70),(65,70),(70,80),(65,70),(70,80),(70,74),(74,80),(71,75),(79,84),(45,56),(60,70),(70,78),(74,79),(79,80),(79,80),(80,84),(80,84),(80,84),(84,89),(84,89),(84,89),(89,94),(89,94),(89,94),(94,97),(94,97),(94,97),(100,100),(100,100),(100,100),(8,12),(10,17),(14,20),(17,24),(32,40),(42,45),(46,51),(53,58),(56,60),(61,65),(62,66),(66,70),(69,74),(70,74),(71,75),(75,79),(80,84),(94,97)]
assert len(sidebands)==93
for q,band in zip(side,sidebands):q['levels']=list(band)
for c in convos:c['speaker']=next(q['giver'] for q in side if q['id']==c['quest'])
save('side_quests',side);save('side_conversations',convos)
main=load('main_quests')
for q in main:
 q['class_xp']=round(q['class_xp']);q['reward_currency_copper']=round(10000*(0.8+0.08*q['levels'][1]))
main[0]['giver']=originrows[0]['actor'];main[0]['giver_override']='Use chosen people\'s origins record.'
main[7]['minimum_overall_level']=40
main[6]['completion_level_floor']=40
main[6]['floor_rule']='At the completed regional journey, grant only any missing class XP to forty as part of the earned chapter reward; never reduce an over-level character. Tune earlier main encounter/objective XP to make this correction small.'
save('main_quests',main)
maincon=load('main_conversations');maincon[0]['speaker']=originrows[0]['actor'];maincon[0]['speaker_override']='Chosen origin actor';save('main_conversations',maincon)
stages=load('main_quest_stages')
for s in stages:
 if s['quest']=='MQ01':s['dialogue_actor']=originrows[0]['actor'];s['dialogue_override']='Chosen origin actor, then player observation.'
save('main_quest_stages',stages)

# Bind each playable stage to an actual existing or proposed map anchor/layer.
placements=load('placements');pm={p['id']:p for p in placements}
bindings=[['R01','R01','R01','R01','R01','P01'],['R01','R01','R01','P01','P01','P01'],['P01']*6,['P01','D01','D01','D02','D02','D02'],['D02']*6,['P01','D02','D02','D02','D02','D02'],['D02','P01','P01','P01','R03','R03'],['R03','P02','P04','D04','D04','D04'],['P05','R04','R04','D05','D05','R04'],['P06','R05','R05','R05','R05','R05'],['R03','R03','R03','D07','R06','R06'],['R07','D08','D08','D08','D08','R07'],['R08','P07','R09','P08','P08','R03'],['R10']*6,['R03','R03','R03','R06','R06','R03'],['R06','D11','D11','D11','R06','R06'],['P07','P10','P10','P10','P10','P07'],['P08','D12','D12','P11','P11','P08'],['P09','P12','P12','P09','P09','R11'],['R11']*6]
stageplacements=[]
for mq,anchors in enumerate(bindings,1):
 for j,anchor in enumerate(anchors,1):
  p=pm[anchor];stageplacements.append(dict(id=f'MQ{mq:02}_{j:02}',anchor=anchor,x=p['x'],y=p['y'],z=p['z'],layer='authored interior/arena' if anchor.startswith('D') or mq==20 else 'surface/service',placement_status='Design anchor; final room coordinates and collision survey before implementation.'))
for q in side:
 p=pm[q['region']];stageplacements.append(dict(id=q['id'],anchor=q['region'],x=p['x'],y=p['y'],z=p['z'],layer='local side-adventure circuit',placement_status='Regional discovery anchor; objective route follows quest and selected content destination, not a pile of actors at the same coordinate.'))
save('quest_placement_bindings',stageplacements)

modules={
'CH':'01-Game-Rules.md','CO':'04-Classes-and-Abilities.md','MV':'13-Remaining-Systems-and-Content-Rules.md','PR':'02-Skills-and-Progression.md','CR':'03-Items-Crafting-and-Economy.md','EQ':'09-Encounters-and-Loot.md','QU':'08-Campaign-and-Side-Quests.md','PV':'01-Game-Rules.md','CP':'07-Creatures-and-Companions.md','SO':'13-Remaining-Systems-and-Content-Rules.md','EC':'14-Vendors-Factions-and-Services.md','BU':'13-Remaining-Systems-and-Content-Rules.md','WO':'16-Lore-Continuity-and-Knowledge.md','NP':'12-Engineering-and-Playtest-Acceptance.md','UI':'11-Interface-Art-Audio-and-Cinematics.md'}
inventory=(R.parent/'2026-10-16-Mechanics-and-Features-Inventory.md').read_text(encoding='utf-8-sig')
coverage=[]
for m in re.finditer(r'^\| ([A-Z]{2}\d{2}) \| ([^|]+)\| ([^|]+)\|',inventory,re.M):
 fid=m[1];prefix=fid[:2]
 if fid in ['CH07','CH08','PR03','CR10']:status='Earlier proposal superseded by latest class/skills/no-repair baseline.'
 elif fid=='PR06':status='Owner real-world learning remains outside this fantasy release.'
 elif prefix=='NP':status='Future autonomous system retained as explicit integration contract, not falsely declared implemented.'
 elif fid in ['CP06','EC08']:status='Selective baseline only: Beastkeeping included; no separate pet-battle system, mandatory seasons or paid-power model.'
 else:status='Addressed by completed baseline rules and linked catalogs; detailed source options are not all independently adopted.'
 coverage.append(dict(id=fid,feature=m[2].strip(),disposition=status,chapter=modules.get(prefix,'01-Game-Rules.md')))
save('mechanics_coverage',coverage)

# Full production requirement groups, distinct from completed assets.
assetreq=[]
for n in npcs:assetreq.append(dict(id='ASSET_'+n['id'],entity=n['id'],family='character',requirements='Race-compatible body/fit, role costume, rig, locomotion, interaction, listening, face/gesture support, collision and source/runtime approval pair.',status='Design requirement; no production asset claimed'))
for c in load('creatures'):assetreq.append(dict(id='ASSET_'+c['id'],entity=c['id'],family='creature',requirements='Distinct silhouette, habitat textures, movement, light/tell/signature/recovery/hit/down animations, hit bounds and readable counterplay.',status='Design requirement; no production asset claimed'))
for r in load('regions'):assetreq.append(dict(id='ASSET_'+r['id'],entity=r['id'],family='region kit',requirements='Modular civic/ordinary architecture, public access, services, material palette, ambient sound, music layers, navigation and water integration.',status='Design requirement; no production asset claimed'))
save('asset_requirements',assetreq)
print(json.dumps(dict(items=len(items),recipes=len(recipes),actors=len(npcs),mechanics=len(coverage),quest_bindings=len(stageplacements),asset_groups=len(assetreq))))
