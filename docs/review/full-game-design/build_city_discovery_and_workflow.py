"""Reconcile screenshot-selected Fish-folk lakes and prepare future build oversight.

Writes design artifacts only. No chat dispatch, workers, game edits or asset creation.
"""
from pathlib import Path
import csv, hashlib, json, shutil
R=Path(__file__).parent; D=R/'data'
def load(n): return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n, rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    keys=list(dict.fromkeys(k for row in rows for k in row))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in row.items()} for row in rows)

refs=[('northern-lake-user-selection.png',r'%USERPROFILE%/AppData/Local/Temp/codex-clipboard-1ea1a6e5-daac-4297-a69a-633068a2b93d.png'),('southern-lake-option-a.png',r'%USERPROFILE%/AppData/Local/Temp/codex-clipboard-86347f60-9b3a-4a08-a5f3-0e817eaec776.png'),('southern-lake-option-b.png',r'%USERPROFILE%/OneDrive/Pictures/Screenshots/Screenshot 2026-10-17 160642.png')]
provenance=[]
for name,path in refs:
    src=Path(path);dst=R/'references'/name
    if src.exists():shutil.copy2(src,dst)
    provenance.append(dict(id='CITY_REF_'+str(len(provenance)+1),path='references/'+name,available=dst.exists(),sha256=hashlib.sha256(dst.read_bytes()).hexdigest() if dst.exists() else None,authority='User screenshot selects a waterbody; it does not measure bathymetry or a final building transform.'))
save('city_location_references',provenance)

pm={p['id']:p for p in load('placements')}
pm['R04'].update(name='Stillwater regional source reference',role='Original region survey reference retained as provenance only. Build inhabited Stillwater at P14/P15; this is not the current city pin.')
save('placements',list(pm.values()))
cities=[
 dict(id='CITY_STILLWATER',settlement='SET04',name='Stillwater',region='R04',surface_anchor='P15',underwater_anchor='P14',visitor_anchor='P05',dungeon_anchor='D05',screenshot='CITY_REF_3',selection='Southern lake below the western hold, the second of the two first-city options. The user allowed either.',levels=[45,51],reveal_event='MQ09_02_complete',network='Local lake galleries, civic chambers, homes, gardens, cargo and waterworks; a vast inhabited network, not a single bubble.'),
 dict(id='CITY_NERAVEL',settlement='SET12',name='Neravel',region='R10',surface_anchor='P16',underwater_anchor='P13',visitor_anchor='P16',dungeon_anchor=None,screenshot='CITY_REF_1',selection='Northern lake west of Asgard, exactly the waterbody identified by the user, replacing the previous adjacent-land proposal.',levels=[65,90],reveal_event='NQ01_03_complete',network='A separate northern network with ridge-side stilt households, submerged receiving halls, family galleries and living gardens.')]
for c in cities:
    c.update(secret='Fish-folk residents and trusted visitors know. Most surface travelers know only the stilt town; the hidden extent is not public map knowledge.',map_rule='Design atlas intentionally exposes authoring information. Player map shows discovered stilt streets first and reveals submerged district names only after its own discovery event.',depth_rule='Y values are water-relative planning offsets. Verify actual lake surface, bed clearance, enclosure roof and pressure/water transition in blockout; do not deepen or move existing terrain silently.',access_rule='A public host and supplied enclosed descent/return serve every race and class. No personal mount, diving skill, consumable payment or optional hunt is required for the campaign.',knowledge_rule='Revealing city extent grants no early knowledge of Salarn, the chaos split or the elven archive.',network_limit='The two lakes have separate physical networks. Exchange uses existing surface travel plus boats/public services; no enormous connecting underwater tunnel is asserted.')
save('underwater_cities',cities)

# Preserve the six-stage quest, its rewards, crew outcome and subsequent archive gate.
objectives=[
 'Meet Pellow in the visible Stillwater stilt town. Follow his invitation through a screened public visitor lock; residents do not announce the hidden city to every passerby.',
 'Descend through the supported visitor gallery. Reveal the first inhabited chamber, then a window onto the much larger network of homes, gardens and waterways. Meet ordinary residents before accepting the district task.',
 'Compare catchment records in the hidden city and help move stores to the already prepared refuge. Keep the refuge reachable without a profession or personal breathing item.',
 'Traverse the relocated Drowned Causeway service galleries beneath this same lake, past older human foundations and the later memorial; keep the visitor route and retreat legible.',
 'Confront the altered junction animal and protect the crew restoring regulated circulation; preserve completed repair progress on a retry and the transformed ecology afterward.',
 'Return to the safe household district, share the meal and receive the documented introduction to Nimra. Acknowledge that the stilt town was only the visible part of the homeland.'
]
stages=load('main_quest_stages')
for s in stages:
    if s['quest']=='MQ09':
        s['objective']=objectives[int(s['id'][-2:])-1];s['detail_reference']='47-Fishfolk-Hidden-Lake-Cities.md'
        s['discovery_rule']='MQ09_02 commits city discovery once; no repeated first reveal, duplicate rewards or premature divine identity information.'
save('main_quest_stages',stages)
bindings=load('quest_placement_bindings')
for b in bindings:
    if b['id'].startswith('MQ09_'):
        i=int(b['id'][-2:]);a='P05' if i==1 else 'D05' if i in [4,5] else 'P14'
    elif b['anchor']=='R04': a='P15' if b['id']=='S82' else 'P14'
    else:continue
    p=pm[a];b.update(anchor=a,x=p['x'],y=p['y'],z=p['z'],layer='surface stilt-town approach' if a in ['P05','P15'] else 'authored submerged interior',placement_status='Screenshot-selected lake; Chapter 47 supersedes old R04/P05 coordinates. Final water/bed/public access survey required.')
save('quest_placement_bindings',bindings)
for name in ['main_quests','main_conversations']:
    rows=load(name)
    for q in rows:
        if q.get('id')=='MQ09' or q.get('quest')=='MQ09':q['detail_reference']='47-Fishfolk-Hidden-Lake-Cities.md'
    save(name,rows)

for name in ['grave_candidates','gravesites','grave_sites','gravesite_candidates']:
    if not (D/(name+'.json')).exists():continue
    rows=load(name)
    for row in rows:
        if row.get('region')=='R04':
            row['anchor']='P15'
            row['revision_rule']='Use the safe dry stilt landing at P15 or a verified dry interior refuge at P14, not the superseded R04 source pin. Chapter 47 governs lake placement.'
            if all(k in row for k in ['x','y','z']):row.update(x=pm['P15']['x'],y=pm['P15']['y'],z=pm['P15']['z'])
    save(name,rows)

chain=[
 ('NQ01','The Landing with No Skyline',[65,90],None,['Read Ooli\'s optional introduction after MQ09; or meet the local quaykeeper independently after reaching level 65.','Help match an ordinary delayed household delivery to the correct stilt home; inspect its cargo seal with permission.','Accept a local invitation and descend with the supplied public host. Reveal Neravel\'s hidden receiving halls and the larger lake network.'],'Neravel discovered; ordinary visitor access remains available.','NPC015'),
 ('NQ02','Names Along the Water',[65,90],'NQ01',['Follow three local addresses across household, garden and civic galleries.','Return a permitted copy of a household water ledger; compare north and south practices without exposing private records.','Join a meal with the receiving household; choose whether to send a factual greeting to Pellow.'],'Northern and southern families become known contacts; no magical or physical tunnel is invented.','NPC016'),
 ('NQ03','A Quiet Route Home',[74,100],'NQ02',['At a safe pause after MQ15, ask whether local crews wish to join the coalition supply effort.','Escort an ordinary cargo transfer between Neravel\'s stilt town and the existing Asgard road connection; clear a bypassable ambush only if encountered.','Confirm delivery and return to the household gallery; afterward its board records the crew\'s actual contribution.'],'Optional material delivery and a later homecoming acknowledgment; the final operation never waits for this branch.','NPC015')
]
missions=[]
for qid,name,band,prereq,steps,outcome,host in chain:
    missions.append(dict(id=qid,name=name,levels=band,prerequisite=prereq,entry='Level 65 and local public arrival; MQ09 introduction is helpful but not a gate.' if qid=='NQ01' else 'Previous local mission complete; NQ03 additionally follows MQ15.',stages=[dict(id=f'{qid}_{i:02}',objective=step,anchor='P16' if qid=='NQ01' and i<3 or qid=='NQ03' and i==2 else 'P13',completion='Authoritative success event saved once; dialogue may be replayed without reward.',retry='Return to last safe dry refuge; retain earlier evidence and completed stages.') for i,step in enumerate(steps,1)],outcome=outcome,host_contact=host,local_speaker='Named quaykeeper/caretaker cast in local scene; established southern contacts provide letters and return responses rather than teleporting into the north.',urgency='Optional at safe pauses only; never during a known rescue or divine battle.',reward=dict(copper=1800 if qid=='NQ01' else 2400 if qid=='NQ02' else 3200,class_xp=0,items=[],first_clear_only=True,meaning='Modest discretionary payment and discovery; no exclusive power, flight license or campaign key.'),co_op='Personal invitation/discovery flags. Host can accompany mixed-progress guests; only eligible players receive their own one-time receipt.',world_change='Personal discovery and household acknowledgment; later arrivals do not erase another player\'s discovery.',scope='Additional optional city story; not a replacement for or gate on the existing campaign.'))
save('lake_city_missions',missions)

lines=[
 ('LAKE_LINE01','MQ09_01','NPC015','You have seen the landing. If you will come as our guest, there is more I would like to show you.'),
 ('LAKE_LINE02','MQ09_02','NPC015','These are the receiving halls. Our homes go much farther than this window lets you see.'),
 ('LAKE_LINE03','MQ09_02','NPC016','Quietly, please. That song is for a child trying to sleep, not for the whole market.'),
 ('LAKE_LINE04','MQ09_06','NPC015','The way back is marked. You are welcome at our table again; you need not wait for another emergency.'),
 ('LAKE_LINE05','NQ01_03','Neravel quaykeeper','Most people count the houses above the water and think they have counted us.'),
 ('LAKE_LINE06','NQ02_02','Neravel caretaker','A shared craft is not a shared front door. Ask before you copy a family record.'),
 ('LAKE_LINE07','NQ03_03','Neravel quaykeeper','We sent a crew because we chose to. Put their names beside the cargo, please.')]
save('lake_city_dialogue',[dict(id=i,stage=s,speaker=n,text=t,repeat='First reveal once; subsequent visits use the ordinary household state.',voice='Calm local conversation; avoid lore exposition before its knowledge gate.') for i,s,n,t in lines])
tests=[
 ('LAKE01','Both city hubs are inside the screenshot-selected blue waterbodies; old land pins do not spawn the cities.'),
 ('LAKE02','Surface stilt homes, docks, work and the lake remain visible before discovery; no submerged labels or quest spoiler appears.'),
 ('LAKE03','Every race/class reaches and leaves both city networks using supplied visitor access, without a personal flyer or swimming skill.'),
 ('LAKE04','MQ09 remains six stages, same class XP/currency and the same Nimra/next-main-quest outcome.'),
 ('LAKE05','Discovery survives reload/death; cinematic skip commits the same state and cannot grant the first reveal twice.'),
 ('LAKE06','Player graves resolve to a dry safe refuge/landing at 25% health, with cleared buffs and continuing cooldown deadlines.'),
 ('LAKE07','Mixed-progress parties may visit together; each player\'s private map and mission receipts stay correct.'),
 ('LAKE08','Windows, roofs and enclosure transitions do not flood/strand visitors; wet and dry routes have readable boundaries.'),
 ('LAKE09','The northern mission chain can be skipped entirely and MQ15 through MQ20, first flight and Salarn\'s reunion still work.'),
 ('LAKE10','Layered city occlusion, LOD and actor budgets are measured in gameplay, not inferred from an overhead PNG.')]
save('lake_city_acceptance',[dict(id=i,case=c,status='not_run',evidence=None) for i,c in tests])

# Future production roles and work ownership. No one is assigned or awakened here.
roles=[
 ('ROLE_TYLER','Tyler','Vision, meaningful visual decisions and final acceptance.','Approve or reject a reviewable milestone, not every small production choice.'),
 ('ROLE_REVIEW','Design and build reviewer','Keep canon, inspect evidence, compare design to delivered gameplay and maintain the issue ledger.','Review snapshots and completed gates. Do not modify an active maker\'s files or run a second competing implementation.'),
 ('ROLE_LEAD','Build lead and integrator','Own game integration, dependency order, versioned builds, saves and rollback.','One integration writer for shared scenes/catalogs. Stage accepted deliveries before mainline integration.'),
 ('ROLE_ASSETS','Asset manager','Turn requirements into exact briefs; reserve IDs/paths; track source, dependencies, deliveries and QA.','One authoritative register writer. Do not claim an asset accepted because its source was generated.'),
 ('ROLE_MAKER','Asset makers','Make assigned models, rigs, animation, materials, VFX, icons or audio to a frozen brief.','Work only in the assigned staging directory/isolated checkout. Do not edit shared game scenes or another maker\'s work.'),
 ('ROLE_QA','Independent QA','Check import, gameplay-scale presentation, mechanics and regressions against the same revision.','Report reproducible defects and evidence; do not silently redesign or repair other owners\' active tasks.')]
save('build_workflow_roles',[dict(id=i,name=n,responsibility=r,boundary=b,assignment=None,status='planned; not dispatched') for i,n,r,b in roles])
states=['backlog','ready','claimed','working','delivered','technical_review','visual_review','accepted','integrated','runtime_verified','released','revision_requested','blocked','superseded']
transitions={
 'backlog':['ready','blocked','superseded'],'ready':['claimed','blocked','superseded'],'claimed':['working','ready','blocked'],
 'working':['delivered','blocked','revision_requested'],'delivered':['technical_review','revision_requested'],
 'technical_review':['visual_review','revision_requested','blocked'],'visual_review':['accepted','revision_requested'],
 'accepted':['integrated','revision_requested','superseded'],'integrated':['runtime_verified','revision_requested'],
 'runtime_verified':['released','revision_requested'],'released':['superseded'],'revision_requested':['ready','blocked','superseded'],'blocked':['ready','superseded'],'superseded':[]}
save('asset_lifecycle',[dict(id='ASSET_STATE_'+s,state=s,next_states=transitions[s],evidence_required='Files, hashes and technical check report' if s=='delivered' else 'Gameplay capture, build revision and reviewer signoff' if s in ['runtime_verified','released'] else 'Role, time, reason and linked evidence for every transition.') for s in states])
assets=load('asset_requirements')
for city in cities:
    for suffix,category,look in [
      ('STILTS','surface settlement kit','Inhabited stilt homes, covered work decks, cargo hoists, supported walkways and a screened visitor entrance; no exposed full-city sign.'),
      ('GALLERIES','underwater architecture kit','Layered original Fish-folk enclosures, domestic/civic rooms, wet lanes, dry refuge and readable visitor circulation.'),
      ('REVEAL','environment reveal presentation','Near domestic chamber first, then a wide view of the much larger network; controlled water light and clear silhouettes, no blinding bloom.')]:
        aid='ASSET_'+city['id']+'_'+suffix
        assets=[a for a in assets if a['id']!=aid]
        assets.append(dict(id=aid,entity=city['settlement'],name=city['name']+' '+category,family=category,mesh_family='Original Fish-folk modular architecture with region-specific dressing',look=look,scale_m='Fit surveyed water level, existing bed and public visitor clearance; broad district scale, not a miniature ring.',animation_set='Cargo movement, doors/locks, household work and water/light loops as appropriate',collision='Dry/wet boundaries, camera clearance, public return and safe refuge must pass runtime checks.',material='Cinematic 3D surfaces, restrained translucent water and varied living materials; profile transparency/overdraw.',status='Design requirement only; no source, mesh or runtime approval claimed.'))
save('asset_requirements',assets)
registry=[dict(id='REG_'+a['id'],requirement_id=a['id'],entity=a['entity'],name=a['name'],family=a['family'],state='backlog',owner=None,job=None,brief_revision=None,source_files=[],export_files=[],dependencies=[],checks=[],technical_reviewer=None,visual_reviewer=None,runtime_evidence=None,accepted_build=None,content_hashes={},provenance='Requirement only; no source/export/runtime acceptance is implied.',dedup_rule='Several requirement variants may reference one verified source family plus materials/attachments; do not commission a fresh full mesh per catalog item.') for a in assets]
save('production_asset_register',registry)
jobspec=[
 ('BUILD_CONTRACT','Freeze opening interfaces and isolated integration copy','ROLE_LEAD',[],['44-Opening-Adventure-Build-Handoff.md','40-Existing-HUD-Data-Bindings.md'],'Stable IDs, action/quest event contract, save version, source manifest and tested rollback point.','Design lock and source intake'),
 ('ASSET_OPEN_ENV','Opening woodland and maintained homestead kit','ROLE_MAKER',['BUILD_CONTRACT'],['31-Approved-Forest-Visual-Blend.md','32-Opening-Campaign-Continuity.md'],'Prove the selected forest material/lighting treatment in one gameplay corner; no early World Tree reveal.','Environment pilot'),
 ('ASSET_OPEN_CAST','Family, Bartle and first-town character fits','ROLE_MAKER',['BUILD_CONTRACT'],['32-Opening-Campaign-Continuity.md','44-Opening-Adventure-Build-Handoff.md'],'Rig-compatible cast, costume fit, talk/work/locomotion clips, usable player camera and retained visual identity.','Character pilot'),
 ('ASSET_OPEN_MOB','First encounter creature pipeline','ROLE_MAKER',['BUILD_CONTRACT'],['44-Opening-Adventure-Build-Handoff.md'],'One complete first-enemy source/export/material/animation/collision/LOD delivery, proven in combat.','Creature pilot'),
 ('ASSET_HERO_DRAGON','Approved dragon source intake and production pass','ROLE_MAKER',['BUILD_CONTRACT'],['11-Interface-Art-Audio-and-Cinematics.md'],'Preserve exact user mockups; intake the current asset from its existing owner without duplicate sculpting. Check wings, joints, mesh artifacts, rig, texture and gameplay scale.','Existing work intake; no restart'),
 ('ASSET_OPEN_FX','Opening ability, clash and readable cue package','ROLE_MAKER',['BUILD_CONTRACT'],['35-Class-Builds-Buffs-and-Auras.md','44-Opening-Adventure-Build-Handoff.md'],'Readable timing and reduced-flash variants; effects match actual action range and events.','Combat presentation pilot'),
 ('ASSET_OPEN_AUDIO','Opening forest, family, wagon and inn audio','ROLE_MAKER',['BUILD_CONTRACT'],['11-Interface-Art-Audio-and-Cinematics.md','44-Opening-Adventure-Build-Handoff.md'],'Loop-safe ambience, clear cue priority, dialogue subtitles and no missing source/license record.','Audio pilot'),
 ('BUILD_OPEN_GAME','Opening campaign, existing HUD, inventory, save and grave wiring','ROLE_LEAD',['BUILD_CONTRACT'],['44-Opening-Adventure-Build-Handoff.md','45-First-Playable-Build-Queue.md'],'Keep existing HUD layout; authoritative actions, all granted IDs loaded, idempotent rewards, resume and 25%-health recovery.','Complete playable section'),
 ('REVIEW_OPEN','Independent opening integration review','ROLE_QA',['ASSET_OPEN_ENV','ASSET_OPEN_CAST','ASSET_OPEN_MOB','ASSET_OPEN_FX','ASSET_OPEN_AUDIO','BUILD_OPEN_GAME'],['44-Opening-Adventure-Build-Handoff.md'],'Run all 24 opening acceptance cases against an identified build; attach video/screens, logs, save roundtrip and defects.','Review snapshot'),
 ('PLAY_OPEN','Tyler plays the opening','ROLE_TYLER',['REVIEW_OPEN'],['45-First-Playable-Build-Queue.md'],'Player notes on class feel, journey, scale, clarity, family attachment and technical failures; feed one prioritized revision queue.','First playable acceptance'),
 ('MAP_CITY_BLOCKOUT','Capital, stilt-town and submerged city blockout','ROLE_LEAD',['BUILD_CONTRACT'],['46-Settlement-Scale-and-Asgard-Revision.md','47-Fishfolk-Hidden-Lake-Cities.md'],'Use screenshot lakes, large Asgard and unique town layouts. Survey dry/wet access, ridges, city scale, occlusion and public return before mass dressing.','World placement pilot'),
 ('MASS_ASSET_BATCHES','Expand accepted asset families in bounded batches','ROLE_ASSETS',['ASSET_OPEN_ENV','ASSET_OPEN_MOB','ASSET_OPEN_FX'],['48-Build-Orchestration-and-Asset-Management.md'],'Gate each family on its own runtime-verified pilot. City kits additionally require MAP_CITY_BLOCKOUT; unrelated family batches do not wait for city work or the entire player review. Prioritize the next complete playable chapter.','Production expansion')]
jobs=[];briefdir=R/'production/briefs';briefdir.mkdir(parents=True,exist_ok=True)
for jid,title,role,deps,docs,done,purpose in jobspec:
    job=dict(id=jid,title=title,owner_role=role,assigned_chat=None,dependencies=deps,documents=docs,acceptance=done,purpose=purpose,status='planned',dispatch_authorized=False,brief_revision=1,staging_directory='production/staging/'+jid,allowed_writes=['production/staging/'+jid+'/**'],shared_write_policy='Build lead owns integration; asset manager owns register; makers never edit other active deliveries.',delivery=['Editable source files','Engine export and materials/textures/audio as applicable','Preview at gameplay scale','Machine-readable file manifest with SHA256','Import/animation/collision/LOD check report','Known defects and deviations'],progress_rule='Update own job status at real milestones; no repeated unchanged polling or chatter. Nonblocking feedback waits for delivery.',change_rule='If dependency/brief changes, record revision impact. Finish safe current work or park only the affected part; no silent restart or cross-owner edits.')
    jobs.append(job);(briefdir/(jid+'.json')).write_text(json.dumps(job,indent=2),encoding='utf-8')
save('production_build_jobs',jobs)
save('build_readiness_gates',[
 dict(id='GATE_DESIGN',name='Design handoff',owner='ROLE_REVIEW',requires=['Validated package hash','User visual map review','Unresolved design exceptions listed'],status='awaiting user review',claim='Does not certify runtime readiness.'),
 dict(id='GATE_PILOT',name='Representative pipeline proof',owner='ROLE_ASSETS',requires=['One creature in combat','One environment corner in gameplay','One effect in motion','Source/export reimport check'],status='not_run',claim='Pass before large batches use the same pipeline.'),
 dict(id='GATE_FIRST_PLAY',name='First complete opening',owner='ROLE_QA',requires=['24 opening cases passed','Playable identified build','Save/reload/recovery verified','No blocking defects'],status='not_run',claim='Complete first adventure, not the full 1-100 beta.'),
 dict(id='GATE_CAMPAIGN',name='Full campaign beta',owner='ROLE_QA',requires=['All main arcs playable solo','Co-op progression and failure cases','Every class/skill has reachable progression','Whole-map route and recovery survey','Ending and postwar state','Known-issues/performance report'],status='not_run',claim='A catalog validation cannot stand in for campaign playthroughs.')])

gaps=[
 ('GAP01','First and second underwater cities were on the wrong candidate sites','closed_design','Screenshot-selected northern lake and southern lake below western hold; stages and site bindings now point to the revised hubs.','47-Fishfolk-Hidden-Lake-Cities.md','ROLE_REVIEW'),
 ('GAP02','Tiny ring template across all towns','closed_design','Twelve distinct street/district plans replace the template. Exact ridge, shore and terrain fit remains a measured blockout task.','46-Settlement-Scale-and-Asgard-Revision.md','ROLE_LEAD'),
 ('GAP03','Underwater city secret, knowledge and return route not explicit','closed_design','Personal discovery flags, invitation/skip/retry rules, public dry access, regional knowledge gates and postwar return specified.','47-Fishfolk-Hidden-Lake-Cities.md','ROLE_REVIEW'),
 ('GAP04','Opening inn used an old local position','closed_design','Opening inn root is derived from the revised Dena service-building record rather than the superseded ring offset.','44-Opening-Adventure-Build-Handoff.md','ROLE_LEAD'),
 ('GAP05','Concurrent makers could overwrite shared files or duplicate current dragon work','closed_design','Role ownership, isolated staging, reservation and single integration writer specified; current asset owner retains work until intake.','48-Build-Orchestration-and-Asset-Management.md','ROLE_ASSETS'),
 ('GAP06','Existing HUD data execution, real inventory definitions and quest saves','implementation_gate','Explicit source-inspected adapters and opening acceptance cases already exist; execute and prove them in the first playable.','44-Opening-Adventure-Build-Handoff.md','ROLE_LEAD'),
 ('GAP07','Every rare dialogue/party interruption is not fully scripted','authoring_queue','Core offers, outcomes and new lake lines exist. Enumerate per-scene interruption/resume/return states in delivery briefs; use neutral factual fallback instead of inventing knowledge.','24-Conversation-State-and-Care.md','ROLE_REVIEW'),
 ('GAP08','Exact attack, camera, spawn and animation staging','blockout_gate','Use existing attack timelines and scene contracts; prove each encounter at gameplay camera distance before choreography polish.','30-Cinematic-Blocking-and-Playable-Scenes.md','ROLE_LEAD'),
 ('GAP09','Models, animation, materials, sound and visual approval','production_gate','Requirements are cataloged but not accepted source assets. Prove representative deliveries before batches; track every file and runtime evidence.','48-Build-Orchestration-and-Asset-Management.md','ROLE_ASSETS'),
 ('GAP10','Solo balance, economy pace, class viability and hardware performance','playtest_gate','Numbers remain starting values. Record clear times, deaths, resource use, income/spend, FPS/frame-time and regression evidence; adjust in one revision queue.','12-Engineering-and-Playtest-Acceptance.md','ROLE_QA'),
 ('GAP11','Terrain coverage mistaken for finished world placement','blockout_gate','Every planning cell has a role, but final paths, doors, water/depth and sightlines need actual survey. Empty breathing space is intentional where habitat/travel warrants it.','05-World-and-Map-Placement.md','ROLE_LEAD'),
 ('GAP12','Scope and completion claims drifted','closed_design','Design-reviewed, source-delivered, integrated, runtime-tested and player-accepted are separate states. Never promote a generated catalog to a beta claim.','49-Design-Readiness-and-Gap-Ledger.md','ROLE_REVIEW')]
save('design_gap_ledger',[dict(id=i,problem=p,status=s,resolution=r,reference=ref,owner_role=o,evidence_status='Design inspected; gameplay not executed') for i,p,s,r,ref,o in gaps])

board_data=json.dumps(dict(jobs=jobs,assets=registry,gaps=load('design_gap_ledger'),gates=load('build_readiness_gates')),ensure_ascii=False).replace('</','<\\/')
board='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Anima production readiness</title><style>body{background:#101d24;color:#edf1e9;font:16px system-ui;margin:0}header,main{padding:24px;max-width:1280px;margin:auto}h1,h2{color:#e8cd91}button,input{font:inherit;background:#263d43;color:white;border:1px solid #78958d;padding:10px;border-radius:5px}button{cursor:pointer;margin:3px}article{background:#20353b;padding:18px;margin:12px 0;border-left:4px solid #c9b784}a{color:#aee2dc}small{color:#b8cac9}.bar{display:flex;flex-wrap:wrap;gap:10px}input{min-width:220px;max-width:90%}pre{white-space:pre-wrap;overflow-wrap:anywhere}table{width:100%;border-collapse:collapse}td,th{text-align:left;border-bottom:1px solid #49616a;padding:12px;overflow-wrap:anywhere}.scroll{overflow:auto}</style><header><h1>Build and asset readiness</h1><p>Prepared workflow for review. No workers are dispatched; no asset row implies a completed model. Existing build and asset owners retain their work.</p><p><a href="48-Build-Orchestration-and-Asset-Management.md">Operating workflow</a> · <a href="World-Settlement-Review.png">World map</a> · <a href="data/production_asset_register.csv">Full asset register</a></p><div class="bar"><button data-view="jobs">Prepared jobs</button><button data-view="assets">Asset requirements</button><button data-view="gaps">Gap ledger</button><button data-view="gates">Build gates</button><input id="search" aria-label="Search records" placeholder="Search records"></div><p id="count"></p></header><main id="content"></main><script>const D=PAYLOAD;let view='jobs';const box=document.querySelector('#content'),query=document.querySelector('#search');function el(tag,text){let n=document.createElement(tag);n.textContent=text;return n}function render(){box.replaceChildren();let all=D[view],rows=all.filter(x=>JSON.stringify(x).toLowerCase().includes(query.value.toLowerCase()));document.querySelector('#count').textContent=rows.length+' matching records of '+all.length+(view==='assets'?' requirements. Showing the first 100; search by name or ID to narrow.':'');for(let r of rows.slice(0,view==='assets'?100:500)){let a=el('article','');a.append(el('h2',r.title||r.name||r.problem));a.append(el('p','State: '+(r.status||r.state)));for(let k of view==='jobs'?['id','owner_role','dependencies','acceptance','staging_directory']:view==='assets'?['requirement_id','family','owner','source_files','export_files','runtime_evidence']:view==='gaps'?['resolution','reference']:['requires','claim']){let v=r[k];a.append(el('p',k.replaceAll('_',' ')+': '+(v==null?'Not assigned / not supplied':typeof v==='object'?JSON.stringify(v):v)))}box.append(a)}if(!rows.length)box.append(el('p','No matching records. Clear the search to return.'))}document.querySelectorAll('[data-view]').forEach(b=>b.onclick=()=>{view=b.dataset.view;query.value='';render()});query.oninput=render;render();</script></html>'''.replace('PAYLOAD',board_data)
(R/'Production-Board.html').write_text(board,encoding='utf-8')

(R/'47-Fishfolk-Hidden-Lake-Cities.md').write_text('''# Fish-folk stilt towns and hidden lake cities

This chapter supersedes earlier placement shorthand for both Fish-folk cities. The user-selected **northern lake west of Asgard** contains the second city. The first uses **the lake south of the western hold**, the second of the two options supplied for it. Both keep visible stilt towns above much larger submerged settlements. These are design placements on existing waterbodies, not changes to the live terrain or verified water depths.

## What players discover

From the shore, homes on tall supports, drying racks, covered work decks, boats and busy cargo hoists suggest an ordinary local town. Fish-folk know the city below; most travelers do not know its extent. A screened visitor lock and a host-led descent reveal one intimate living chamber, then an opening onto layered galleries, distant homes, gardens, moving cargo and light fading through the lake. The city feels like people have always lived there, rather than a boss room waiting for the player.

The first city's main-story reveal belongs to MQ09, levels 45–51. Pellow invites the player below; ordinary meals, family songs and work precede the circulation emergency. Existing six stages, rewards, transformed ecology, Drowned Causeway action and the introduction to Nimra remain. The dungeon and local side-story bindings move with the lake. The original regional source pin is retained only for provenance and is not the new inhabited city location.

Neravel in the northern lake is an additional optional branch at 65–90. Three local missions uncover its receiving halls, connect household stories and optionally arrange a later supply delivery. Southern hosts can provide letters; they do not appear in two cities at once. Local quaykeepers/caretakers deliver the northern conversations. This branch never gates first flight, Asgard's main arrival, Salarn's reunion or the final strike. Both communities have homecoming reactions after the battle.

## Space and daily life

Each network contains a surface landing, screened descent, dry visitor refuges, wet cargo galleries, civic chambers, households and gardens, with service passages to waterworks. Use clusters at different depths and strong recognizable landmarks. Domestic details include containers that keep dry goods dry, sleeping alcoves away from work noise, wet and dry seating, household address marks, school/work routines and disagreements about deliveries. Keep public passages readable alongside swimming lanes.

The two cities share culture, family connections and trade. They are separate lake networks; no physically unverified tunnel spanning the continent is implied. Their local depth, enclosure structure and underground extent require blockout before final placement.

## Rules that prevent gaps

- Every class and race uses supplied public descent and return; neither a personal flyer nor an optional skill can block the story.
- Private map discovery is saved once. Before discovery the player sees stilt streets, not the submerged-city name or full network. The design atlas deliberately shows authoring information.
- Skipping the reveal, reloading or dying does not repeat rewards or erase known districts. Mixed-progress party members retain personal discovery and receipts.
- Dry safe graves/refuges follow the approved 25% health, cleared advantages and continuing cooldown rules. No respawn in open deep water.
- City discovery does not reveal Salarn's identity before the archive. Household privacy is respected without making all outsiders enemies.
- Later return visits acknowledge repairs, songs, family contacts and the final battle; the first reveal does not replay on every visit.

[Current maps](World-Settlement-Review.png), [first lake close-up](Stillwater-Lake-Review.png), [northern lake and Asgard](Asgard-and-Western-Fishfolk-Review.png), [city records](data/underwater_cities.csv), [optional missions](data/lake_city_missions.csv), [authored dialogue](data/lake_city_dialogue.csv) and [ten future gameplay checks](data/lake_city_acceptance.csv).
''',encoding='utf-8')

(R/'48-Build-Orchestration-and-Asset-Management.md').write_text('''# Build orchestration and asset management

This is the proposed operating workflow for when Tyler starts the build. It creates no agents or recurring monitors, sends no chat messages and changes no game files. The existing builder and current asset owners keep their work. Tyler and this design/review chat provide oversight; an asset manager controls intake and scheduling; makers deliver independent assigned pieces; one build lead integrates them.

## Roles and ownership

| Role | Owns | Does not do |
| --- | --- | --- |
| Tyler | Vision, meaningful visual approval, player acceptance | Chase every routine file or answer repeated settled questions |
| Design/build reviewer | Canon, brief consistency, completed-build review, prioritized issue ledger | Rewrite active makers' files or run a competing campaign implementation |
| Build lead | Shared game scenes/catalogs, save migration, integration, builds and rollback | Accept undocumented assets merely because they import |
| Asset manager | Register, exact briefs, source references, path/ID reservations, dependencies and delivery status | Create duplicate commissions for work already owned |
| Makers | Their assigned source/export/preview/check package | Edit shared integration files or another maker's active workspace |
| Independent QA | Reproducible checks and evidence against an identified build | Silently change design or mark untested cases passed |

One person or chat may fill several roles for small batches, but an asset's maker cannot be its only final reviewer. No permanent manager is currently running. Dispatch and later coordination use the approved chat workflow only when Tyler starts it.

## Work sequence

1. Freeze a reviewable design/package revision with its hash, accepted references and exceptions. Record current owners, including existing dragon/model work, before commissioning anything.
2. Build lead records a rollback point and implementation interfaces. Asset manager reserves stable requirement IDs, a job ID, output paths and the exact brief revision. Dependencies must be met before claiming work.
3. Prove one creature, one environment corner and one effect in the real game. Add a character/rig and audio pilot where their pipeline differs. Use those results to set measured budgets; do not mass-produce against an untested style or rig.
4. Makers work in isolated staging folders or managed worktrees. The shared game and main catalogs have one integration writer. Different makers may work concurrently only on independent owned paths.
5. Deliver editable source, engine export, textures/materials/animations/audio, file hashes, preview, technical check report and known deviations. A screenshot alone is not an asset delivery.
6. Technical review checks naming, dependencies, metre scale, transforms, materials, texture size/color space, rig/clip names, collision/hit regions, LOD, loop behavior and reimport. Visual review compares the actual approved reference and checks motion and gameplay camera distance.
7. Integrator imports accepted deliveries into a test build using wrappers/inherited scenes and retained import settings. Keep authored scene logic separate from replaceable generated source files. Attach the build revision to runtime checks before promoting the asset to runtime-verified.
8. Review a complete playable section together, then Tyler plays. Turn feedback into one ordered issue list and update the same design IDs. Expand in bounded batches serving the next playable chapter.

## Prevent interference while work is underway

Review frozen snapshots or delivered milestones. Minor polish notes wait in the job's review queue; they do not trigger repeated mid-task restarts. Interrupt only for a genuine blocking dependency, shared-file collision, corrupt output, major canon violation or failed agreed reference. Explain the problem and send one revision to the owner instead of editing behind them. If a worker disappears, preserve its files and transfer ownership explicitly; do not silently start two writers on the same task.

Design changes get a revision, an impact list and an effective milestone. The manager marks affected undelivered jobs, while unrelated work continues. Failed checks return the smallest affected delivery for correction. A rejected batch does not reset the whole campaign.

## Asset register and delivery states

[The asset register](data/production_asset_register.csv) starts every existing requirement as backlog with no invented source, owner or acceptance. Multiple material/gear variants may reference one verified mesh family. The manager records requirement and job IDs, source/export paths, reference revision, dependencies, hashes, technical and visual reviewers, defects, runtime evidence and accepted build.

The normal path is backlog → ready → claimed → working → delivered → technical review → visual review → accepted → integrated → runtime verified → released. Revision-requested, blocked and superseded are explicit alternate states. Each state change names its owner, reason and evidence. Delivery is not integration; integration is not gameplay approval.

[Twelve prepared jobs](data/production_build_jobs.csv) and their [individual briefs](production/briefs/BUILD_CONTRACT.json) cover interface freeze, opening environment/cast/mob/dragon/effects/audio, campaign wiring, independent review, player test, city blockout and later batch expansion. They are planned and unassigned, not running work. [Role records](data/build_workflow_roles.csv), [lifecycle](data/asset_lifecycle.csv), and [readiness gates](data/build_readiness_gates.csv) support the same workflow.

## Acceptance and reporting

At a real milestone report: what was delivered, what was checked in which build, what failed, who owns the next correction, and the useful next playable result. Do not issue repeated unchanged status messages. Show game captures and a small prioritized defect list. The opening must pass its twenty-four cases before being called a complete first adventure. The full campaign beta has a separate gate covering all main arcs, all classes/skills, personal/co-op saves, the whole-map access survey, ending/postwar state and measured performance.

Godot's [3D import documentation](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html) and [import configuration](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html) support the configurable import/inherited-scene separation used here. The project-specific roles, ownership rules and gates above are our workflow decisions, not claims that Godot supplies a production manager.
''',encoding='utf-8')

doc='# Design readiness and gap ledger\n\nThis pass closes concrete design conflicts without calling unbuilt or untested work complete. It checks the existing campaign, skills, classes, recipes, commerce, companions, social rules, HUD contracts and map records, then separates remaining authoring, production and runtime evidence. No claim of a gap-free release is justified by record counts.\n\n'
for g in load('design_gap_ledger'):
    doc+='## '+g['problem']+'\n\n**'+g['status'].replace('_',' ')+'**. '+g['resolution']+' See ['+g['reference']+']('+g['reference']+').\n\n'
doc+='The next useful gate is a reviewed map/design revision, followed by the complete opening from family homestead to Dena\'s inn. The full level-one-to-one-hundred plan remains the basis for expansion. Production details and playtest findings are expected to improve it; they do not authorize a different story each time.\n\n[Machine-readable ledger](data/design_gap_ledger.csv) and [build gates](data/build_readiness_gates.csv).\n'
(R/'49-Design-Readiness-and-Gap-Ledger.md').write_text(doc,encoding='utf-8')

# Remove contradictory current wording, preserving untouched historical source copies.
p=R/'46-Settlement-Scale-and-Asgard-Revision.md';t=p.read_text(encoding='utf-8');t+='\n## Later screenshot correction\n\nChapter 47 supersedes the original lake candidates in this chapter: both cities now use the user-selected waterbodies and retain stilt towns above hidden networks. Refer to the current overlay and [lake-city chapter](47-Fishfolk-Hidden-Lake-Cities.md), not earlier coordinate prose.\n';p.write_text(t,encoding='utf-8')
p=R/'05-World-and-Map-Placement.md';p.write_text(p.read_text(encoding='utf-8')+'\n## Screenshot-selected Fish-folk lakes\n\nThe source R04 landmark remains provenance. Inhabited city placement, MQ09 and local service access follow the revised P14/P15 and northern P13/P16 anchors in [Chapter 47](47-Fishfolk-Hidden-Lake-Cities.md). Do not build the old southern city pin or old northwestern land candidate.\n',encoding='utf-8')

# Make current atlas payloads agree with final bindings; remove stale initial pins.
p=R/'Map-Design-Atlas.html';t=p.read_text(encoding='utf-8')
before,after=t.split('const D=',1);raw,tail=after.split(';const all=',1);payload=json.loads(raw.replace('<\\/','</'));payload['placements']=list(pm.values())
for k in ['quest_placement_bindings','bindings']:
    if k in payload:payload[k]=bindings
t=before+'const D='+json.dumps(payload,ensure_ascii=False).replace('</','<\\/')+';const all='+tail
p.write_text(t,encoding='utf-8')
print(f'Two screenshot-selected city networks; {len(missions)} optional missions; {len(registry)} asset requirements tracked; {len(jobs)} future build jobs; {len(gaps)} gap dispositions.')
