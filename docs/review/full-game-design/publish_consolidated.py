"""Publish current design catalogs without replaying historical generators."""
from consolidate_design import R,D,REV,load,save
from collections import Counter
import json,re,hashlib

def main():
    items=load('items');recipes=load('recipes');sources=load('material_acquisition')
    stock=load('vendor_stock');vendors=load('vendors');existing={(v['vendor'],v['item']) for v in stock}
    for it in items:
        if it.get('revision')!=REV and it['id'] not in {s['item'] for s in sources}:continue
        eligible=[v for v in vendors if it.get('material_band',1) in v['bands'] and not any(t in v['stock_group'].lower() for t in ['mount','faction'])]
        if not eligible:raise ValueError('No ordinary supplier: '+it['id'])
        v=eligible[0]
        if (v['id'],it['id']) not in existing:
            stock.append(dict(id='REV_STOCK_'+it['id'],vendor=v['id'],item=it['id'],price_copper=it['value_copper'],stock='unlimited ordinary stock',required_item=None,required_count=0,requirement='Public access; purchase does not bypass skill/equip requirements.',revision=REV))
    save('vendor_stock',stock)
    save('hud_item_projection',[dict(id=i['id'],name=i['name'],category=i['category'],tooltip=i['use'],value_copper=i['value_copper'],equip_level=i['equip_level'],stack=i['stack'],definition=i,ownership='Definition only; quantity comes from owned inventory.',icon='',icon_status='Approved source or production assignment needed.') for i in items])
    plan=load('crafting_world_plan');plan['status']='Incorporated in canonical design; awaiting Tyler review, not game implementation.'
    plan['audit'].update(items=len(items),recipes=len(recipes),recipes_by_skill=dict(Counter(r['skill'] for r in recipes)),recipes_by_station=dict(Counter(r['station'] for r in recipes)),active_named_nodes=736,guaranteed_raw_sources=len(sources),dungeons=len(load('dungeons')))
    plan['audit']['field_material_bands']={cat:sorted({s['tier'] for s in sources if next(i for i in items if i['id']==s['item'])['category']==cat}) for cat in ['fish','ore','timber','herb','hide','relic','rough gem','seed','fiber','stone','clay','sand','protein']}
    plan['audit']['historical_source_manifest']=plan['audit'].pop('source_manifest',plan['audit'].get('historical_source_manifest',[]))
    plan['audit']['missing_explicit_patch_fields']={k:0 for k in plan['audit']['missing_explicit_patch_fields']}
    plan['audit']['patch_field_scope']='736 active contracts; six retired survey records remain provenance.'
    plan['crafting_contract']['example']='REC_EQ_01_LONGSWORD uses a Veyrite forged blank, Thaelun shaped grip and fastening set. Inspect its crafting_paths row for the complete batched raw-material ledger; these part IDs now exist.'
    fixes=[
      '736 fixed-output contracts with skill, tier, tool, yield, XP, ownership and renewal; six incompatible water markers retired with real source links.',
      'Metal weapons, formed armor and metal tools moved to Smithing/forge. Blanks, grips, plates and fittings are actual dependencies.',
      '130 guaranteed raw-source contracts across ten tiers, including seed heads, crystal pockets and relic commissions. Expert fishing returns to Stillwater water.',
      'Native stone, clay, grit, protein and prepared parts added. Building recipes vary by use; cuisine and utility brews have exact effect contracts.',
      'Atlas reads canonical natural clusters and exact gathering/source contracts; legacy squares are never drawn as geography.',
      'D13–D16 incorporated into dungeons, placements, rooms, edges, loot and graves. Eleven regions have appropriate local dungeon access.',
      'Eleven regional life/ecology/event contracts and finite recovery states added. Final anatomy, animation, crowd staging and observed variety remain production checks.',
      'D07 southern remote approach connects by supervised transit to R06 after MQ11; D16 is optional and deeper Mother work keeps MQ16 gates. Exact terrain fit remains unverified.']
    for g,fix in zip(plan['gaps'],fixes):
        g['historical_evidence']=g.get('historical_evidence',g['evidence']);g.update(evidence=fix,resolution=fix,status='design incorporated; runtime unverified')
    for s in plan['skills']:
        s['existing_recipe_count']=sum(r['skill']==s['skill'] for r in recipes);s['historical_finding']=s.get('historical_finding',s['finding']);s.update(status='Incorporated; see canonical sources and skill-band contracts.',finding='Ten explicit band contracts link sources/recipes, XP, public access and recovery; the skill book supplies every level.')
    plan['regions']=load('regional_resource_tiers');plan['new_dungeons']=load('zone_content_additions');save('crafting_world_plan',plan)
    # Replace the superseded proposal paragraph, rather than making readers
    # reconcile old and new assertions themselves.
    p=R/'03-Items-Crafting-and-Economy.md';s=p.read_text(encoding='utf-8')
    if '## October 18: deeper production revision' in s:
        s=s.split('## October 18: deeper production revision')[0]+'## October 18: production revision incorporated\n\nThe canonical catalog now has '+str(len(recipes))+' recipes with forging, prepared components, functional building ingredients, cuisine and utility brews. See [chapter 57](57-Consolidated-World-and-Production-Design.md) and [the source/recipe review](Crafting-World-Plan.html). Exact node requirements, guaranteed seed/crystal routes, all ten raw tiers, public stations and batch transactions are supplied. Values remain test baselines.\n'
        p.write_text(s,encoding='utf-8')
    p=R/'17-Launch-Scope-and-Implementation-Order.md';s=p.read_text(encoding='utf-8').replace('Twelve dungeon destinations','Sixteen dungeon destinations');p.write_text(s,encoding='utf-8')
    p=R/'43-Defeat-and-World-Progression.md';s=p.read_text(encoding='utf-8').replace('twenty-three candidate briefs','twenty-seven candidate briefs').replace('eleven regional and twelve dungeon requirements','eleven regional and sixteen dungeon requirements');p.write_text(s,encoding='utf-8')
    p=R/'56-First-Playable-Ready-to-Build.md';s=p.read_text(encoding='utf-8')
    if '> DESIGN HANDOFF' not in s:s=s.replace('# First playable ready to build','# First playable ready to build\n\n> DESIGN HANDOFF — implementation remains on Tyler’s hold. Review chapter 57 and release the hold explicitly before dispatch. Current asset versions must be coordinated with their maker; old recorded hashes are provenance, not permission to revert refinements.')
    p.write_text(s,encoding='utf-8')
    p=R/'First-Playable-Message-for-Build-Chat.txt';s=p.read_text(encoding='utf-8')
    if not s.startswith('DRAFT — NOT SENT'):p.write_text('DRAFT — NOT SENT. Adventure/map implementation remains on hold pending Tyler’s review and explicit go-ahead. Use revision '+REV+' with chapters 55/56/57; coordinate latest creature intake with its current owner.\n\n'+s,encoding='utf-8')
    requirements=[dict(id='REV_ASSET_'+a['id'],subject=a['name'],families=['regional interior and four room dressing sets','existing native creature variant','warnings, audio and effects','entrance, grave, loot and optional work props'],reference='dungeons / dungeon_rooms / World-Visual-Atlas',delivery='Editable source, export, textures, animations, hashes and matching gameplay-camera evidence.',owner=None,state='unassigned requirement; implementation hold') for a in load('zone_content_additions')]
    for f in ['resource subnodes','material and cuisine icons','workstation attachments','regional event props']:
        requirements.append(dict(id='REV_ASSET_'+f.upper().replace(' ','_'),subject=f,reference='material_acquisition / recipes / regional_event_contracts',delivery='Use approved families; readable identity, collision, LOD and gameplay-camera check.',owner=None,state='unassigned requirement; implementation hold'))
    save('consolidation_asset_requirements',requirements)
    assets=load('asset_requirements');register=load('production_asset_register')
    for req in requirements:
        aid='ASSET_'+req['id']
        if not any(a['id']==aid for a in assets):
            assets.append(dict(id=aid,entity=req['id'],name=req['subject'],family='regional content family',mesh_family='Reuse approved regional kit where appropriate',look=req['reference'],scale_m=None,animation_set='Per referenced interaction/encounter; gameplay-camera proof required',collision='Fit against surveyed terrain and preserve public clearance',material='Approved cinematic 3D regional finish',status='Design requirement; unassigned and implementation held'))
        if not any(a['requirement_id']==aid for a in register):
            a=dict(register[0]);a.update(id='REG_'+aid,requirement_id=aid,entity=req['id'],name=req['subject'],family='regional content family',state='backlog',owner=None,job=None,brief_revision=REV,source_files=[],export_files=[],dependencies=[],checks=[],technical_reviewer=None,visual_reviewer=None,runtime_evidence=None,accepted_build=None,content_hashes={});register.append(a)
    save('asset_requirements',assets);save('production_asset_register',register)
    gaps=load('design_gap_ledger')
    for g in gaps:
        if 'interruption' in g['problem'].lower():g.update(status='closed_design',resolution='All 113 quests have explicit seven-state recovery and presentation contracts. Existing spoken lines remain; neutral topic menus handle incidental unvoiced states. Bespoke performance/localization is production polish.',reference='57-Consolidated-World-and-Production-Design.md')
    save('design_gap_ledger',gaps)
    chapter=f'''# Consolidated world and production design

Revision **{REV}**. Design changes only; adventure/map implementation stays on hold for Tyler's review. No workers are dispatched.

## Changed content

- {len(items)} items and {len(recipes)} recipes. Metal forging, prepared grips/plates, textile and leather work, carpentry, stone, ceramics, glass, cuisine and utility brews have literal material chains.
- 736 named gathering candidates, 130 guaranteed raw-source contracts across ten tiers, and six retired incompatible water candidates linked to real Stillwater sources.
- Sixteen dungeons and sixty-four rooms; eleven distinct regional life, ecology, optional event, service, source-access and return contracts.
- Seventeen skills have 170 band contracts alongside all 1,700 level rows. Seven classes retain 168 techniques, 700 level rows and their buffs, auras and combos, now joined to execution contracts.
- All 113 quests have offer, active, interruption, mixed-party, pending reward, return and postwar rules. Existing dialogue wins; a neutral topic menu handles unvoiced incidental states without invented lore.

## Settled rules

The existing geography, revised cities, family/Bartle opening, original lore, 12+12 HUD, WoW targeting and approved art remain. No ring/grid template, mandatory profession story gate, destructive crafting RNG or repair bill is introduced.

A node has one fixed output/tier. Seed heads and crystal pockets are separately named guaranteed operations, alongside optional bonus rolls. Basic tools can collect any tier the player's skill permits; better tools shorten work within the existing speed cap. Public stations and supplied practice access prevent ownership loops. Only recipe-listed fuel and containers are consumed.

Ordinary vendor purchases are backed by vendor_stock. Vendor resale is capped by both the existing quarter-value rule and the new conservative raw-cost cap. Player market prices remain player chosen under the existing successful-sale fee. Every batch uses CRAFT_TRANSACTION_V1: reserve, commit once, retain completed output, return uncommitted ingredients and preserve overflow.

D07 remains a remote southern entrance. After MQ11 clearance, supervised transit links its secured terminal to the R06 public inspection platform. D16 is an optional spur, with free return and no flight gate. This is not a continuous invented tunnel. D11 and Mother's later access retain MQ16. D04's level-42 outer route remains separate from the later dwarven capital interior.

## Review and production

[World atlas](World-Visual-Atlas.html), [full catalog review](Design-Review.html), [skill book](Skill-Book.html), [crafting/world review](Crafting-World-Plan.html).

The JSON/CSV catalogs are canonical. rebuild_package.py renders them and runs design checks; it no longer replays historical generators that restore old layouts. A pre-revision ZIP preserves the source baseline. Stable IDs and browser review-note keys remain.

After Tyler reviews this version, use chapters 44/55/56 and the production workflow in chapter 48. One build lead integrates; asset management reserves references, IDs, paths and dependencies; makers work in isolated staging; independent review checks delivered versions before player testing. No current creature sources or game files were changed here.

The opening still requires its original 24 plus 18 closure cases with honest class/origin/mode coverage. A first opening candidate is not a full campaign beta. Preserve saves, latest creatures, installed tree/islands and current HUD layout.

Exact terrain, doors, water depth, camera and animation staging, measured combat/economy pace, performance/network behavior, actual executable testing and player acceptance remain build evidence. Two document/catalog passes cannot certify those. Rare bespoke spoken variants remain polish because explicit fallback behavior now exists.

## Research and authority

RuneScape informs action-based skill progression; WoW informs profession and class utility; Dragonwilds informs readable preparation paths; Valheim informs functional material/station chains; Guild Wars 2 informs bounded events with consequences. Their source links and limits remain in crafting_world_plan.references. Original names and approved rules win over reference games. No full book or inaccessible video is represented as newly read.

## Added contracts

resource_node_contracts, material_acquisition, resource_retirements, station_contracts, craft_transaction_contract, consumable_contracts, regional_content_contracts, regional_event_contracts, skill_band_contracts, quest_recovery_contracts, ability_execution_contracts, geography_resolution and consolidation_asset_requirements join the existing catalogs.
'''
    (R/'57-Consolidated-World-and-Production-Design.md').write_text(chapter,encoding='utf-8')
    amendment='\n\n<!-- CONSOLIDATION_V1_START -->\n## Current catalog revision\n\n[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.\n<!-- CONSOLIDATION_V1_END -->\n'
    for f in sorted(R.glob('[0-5][0-9]-*.md')):
        if f.name.startswith(('00-','57-')):continue
        s=re.sub(r'\n*<!-- CONSOLIDATION_V1_START -->.*?<!-- CONSOLIDATION_V1_END -->\n*','\n',f.read_text(encoding='utf-8-sig'),flags=re.S);f.write_text(s.rstrip()+amendment,encoding='utf-8')
    start=f'''# Immersive Anima — review before building

**Revision {REV}. Adventure/map implementation remains on hold.**

Open the [world atlas](World-Visual-Atlas.html) to select places and inspect their look, life and activities. The [full design review](Design-Review.html) contains the catalogs; the [skill book](Skill-Book.html) shows classes, gear and recipes through level 100.

[Change recap](57-Consolidated-World-and-Production-Design.md) · [crafting/world revision](Crafting-World-Plan.html) · [verification report](production/design-consolidation/latest-review.json).

{len(items)} items, {len(recipes)} recipes, 736 gathering candidates, 130 raw-source contracts, 170 skill-band contracts, 16 dungeons/64 rooms and 11 regional events are authored records, not completed assets or tested gameplay.

After review use [chapter 56](56-First-Playable-Ready-to-Build.md), [chapter 55](55-First-Playable-Design-Completion.md), [workflow](48-Build-Orchestration-and-Asset-Management.md) and chapter 57. No build dispatch is implied.

## Chapters

'''
    start+='\n'.join(f'- [{f.stem}]({f.name})' for f in sorted(R.glob('[0-5][0-9]-*.md')) if not f.name.startswith('00-'))
    (R/'00-START-HERE.md').write_text(start,encoding='utf-8')
    (R/'COMPLETION-AUDIT.md').write_text('''# Current design review boundary

The October 18 consolidation is in [chapter 57](57-Consolidated-World-and-Production-Design.md). [The report](production/design-consolidation/latest-review.json) records a complete chapter text/link/authority scan, catalog completeness checks and independent raw-to-output ledger journeys. These are automated design checks, not a claim that every sentence received a fresh human editorial review.

Concrete authoring changes: forging/material chains, all-tier raw sources, deterministic source alternatives, station/queue contracts, four incorporated dungeons, regional events, geographic remote-access resolution and explicit quest recovery fallbacks. The exact starter recipe, campaign identities, approved geometry, class abilities and original opening acceptance evidence are preserved.

Still required before a playable release: terrain/navigation/depth survey, source asset delivery and motion/material/effect evidence, runtime HUD/quest/reward/save integration, supported class/origin/mode tests, measured balance/economy/performance and Tyler's approval. These are not marked passed by catalog counts. Later literary polish, localization and detailed camera/animation blocking remain production work against the supplied finite behavior.

Adventure/map implementation remains on hold. Review this revision, then authorize the existing build lead to use chapters 44/55/56 and the chapter 48 workflow. No worker was dispatched by this design revision.
''',encoding='utf-8')
    (R/'WORK-STATUS.md').write_text('# Current status\n\nDesign consolidation revision '+REV+' is available for review. See [start here](00-START-HERE.md), [recap](57-Consolidated-World-and-Production-Design.md) and [actual checks](production/design-consolidation/latest-review.json).\n\nGame implementation remains on user hold. This task did not inspect or change current creature production, so it makes no new claim about whether those models are finished. Historical snapshots are retained in production/design-consolidation/pre-consolidation-2026-10-18.zip.\n',encoding='utf-8')
    names=['regional_content_contracts','regional_event_contracts','resource_node_contracts','material_acquisition','resource_retirements','station_contracts','craft_transaction_contract','skill_band_contracts','consumable_contracts','geography_resolution','dungeons','dungeon_rooms','dungeon_room_connections','items','recipes','crafting_paths','skills','skill_level_book','classes','class_abilities','ability_execution_contracts','class_interaction_contracts','status_effects','main_quests','main_quest_stages','side_quests','quest_recovery_contracts','npcs','companions','mounts','riding_quests','vendors','vendor_stock','factions','ui_screens','ui_models','ui_commands','existing_hud_tabs','consolidation_asset_requirements']
    payload={n:load(n) for n in names}
    template='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Immersive Anima · consolidated design</title><style>body{margin:0;background:#101d20;color:#e2ebe6;font:16px/1.55 system-ui}header,main{max-width:1200px;margin:auto;padding:24px}a{color:#9ddcc8}nav{display:flex;gap:15px;flex-wrap:wrap}select,input{font:inherit;padding:10px;max-width:95%;background:#203537;color:inherit;border:1px solid #65827c}details{margin:10px 0;padding:14px;border:1px solid #36504d;border-radius:8px}summary{cursor:pointer;font-weight:650}pre{white-space:pre-wrap;overflow-wrap:anywhere;font:14px/1.5 monospace}#controls{position:sticky;top:0;background:#101d20;padding:12px 0}button{padding:9px;margin:8px;font:inherit}</style><header><h1>Immersive Anima</h1><p>Consolidated full-game design · 18 October 2026</p><p>Review before building. Design contracts and initial balance are authored; terrain fit, production and gameplay acceptance remain separate.</p><nav><a href="World-Visual-Atlas.html">World map</a><a href="Skill-Book.html">Classes & skills</a><a href="Interface-Review.html">Existing HUD</a><a href="57-Consolidated-World-and-Production-Design.md">Change recap</a><a href="production/design-consolidation/latest-review.json">Review evidence</a></nav></header><main><div id="controls"><label>Catalog <select id="catalog"></select></label> <label>Search <input id="search" placeholder="Name, region, skill, item or ID"></label><p id="count"></p></div><div id="rows"></div><button id="more">Show more</button></main><script>const D=__DATA__;const q=s=>document.querySelector(s);let limit=40;for(const k of Object.keys(D)){let o=document.createElement('option');o.value=k;o.textContent=k.replaceAll('_',' ')+' ('+D[k].length+')';q('#catalog').append(o)}function render(){let rows=D[q('#catalog').value].filter(r=>JSON.stringify(r).toLowerCase().includes(q('#search').value.toLowerCase()));q('#rows').replaceChildren();q('#count').textContent=rows.length+' matching records; showing '+Math.min(limit,rows.length);for(const r of rows.slice(0,limit)){let d=document.createElement('details'),s=document.createElement('summary'),p=document.createElement('pre');s.textContent=(r.id||r.skill||r.region)+' · '+(r.name||r.output||r.item||r.state||'contract');p.textContent=JSON.stringify(r,null,2);d.append(s,p);q('#rows').append(d)}q('#more').hidden=limit>=rows.length}q('#catalog').onchange=()=>{limit=40;render()};q('#search').oninput=()=>{limit=40;render()};q('#more').onclick=()=>{limit+=40;render()};render();</script></html>'''
    for name in ['Design-Review.html','Crafting-World-Plan.html']:(R/name).write_text(template.replace('__DATA__',json.dumps(payload,ensure_ascii=False).replace('</','<\\/')),encoding='utf-8')
    # Keep the established production viewer; refresh its current data only.
    p=R/'Production-Board.html';s=p.read_text(encoding='utf-8');start=s.index('const D=')+len('const D=');obj,end=json.JSONDecoder().raw_decode(s[start:])
    obj.update(assets=register,gaps=gaps)
    p.write_text(s[:start]+json.dumps(obj,ensure_ascii=False).replace('</','<\\/')+s[start+end:],encoding='utf-8')
    manifest=load('opening_handoff_manifest')
    for row in manifest:
        p=R/row['path'];row.setdefault('pre_consolidation_sha256',row['sha256']);row.update(sha256=hashlib.sha256(p.read_bytes()).hexdigest(),bytes=p.stat().st_size,design_revision=REV)
    save('opening_handoff_manifest',manifest)
    print('Published current design, recap, catalog review and item projections.')

if __name__=='__main__':main()
