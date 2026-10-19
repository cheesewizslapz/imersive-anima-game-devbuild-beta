"""Two distinct design passes. These are never runtime/player acceptance."""
from consolidate_design import R,D,REV,load,save
from collections import Counter,defaultdict
import hashlib,json,re,zipfile,datetime

def main():
    results=[]
    def check(phase,name,ok,detail=None):results.append(dict(pass_name=phase,case=name,passed=bool(ok),detail=detail))
    items={i['id']:i for i in load('items')};recipes=load('recipes');skills={s['id'] for s in load('skills')};regions={r['id'] for r in load('regions')};nodes=load('resource_node_contracts');sources=load('material_acquisition');sourceitems={s['item'] for s in sources};stations={s['name'] for s in load('station_contracts')}
    files=[]
    # Entire file contents are consumed and indexed, not just file counts.
    for f in sorted(R.glob('[0-5][0-9]-*.md')):
        text=f.read_text(encoding='utf-8-sig')
        files.append(dict(file=f.name,sha256=hashlib.sha256(f.read_bytes()).hexdigest(),characters=len(text),sections=re.findall(r'^#{1,4} (.+)$',text,re.M),coverage='Complete text scanned for links, revision authority and unresolved markers; not a claim of line-by-line human literary approval.',unresolved_markers=[m.group(0)[:220] for m in re.finditer(r'[^\n]*(?:TBD|TODO|not yet|unverified|authoring queue)[^\n]*',text,re.I)]))
        check('completeness',f.name+' revision authority','57-' in f.name or '57-Consolidated' in text)
    for name in ['items','recipes','skills','classes','dungeons','dungeon_rooms','resource_node_contracts','material_acquisition','regional_content_contracts','regional_event_contracts','skill_band_contracts','quest_recovery_contracts','ability_execution_contracts']:
        rows=load(name);check('completeness',name+' unique IDs',len(rows)==len({r['id'] for r in rows}))
    for r in recipes:
        check('completeness',r['id']+' input/output/station/skill references',r['output'] in items and all(i in items and isinstance(q,int) and q>0 for i,q in r['inputs'].items()) and r['station'] in stations and r['skill'] in skills and 1<=r['skill_level']<=100 and r['count']>0)
    outputs={r['output'] for r in recipes};graph=defaultdict(set)
    for r in recipes:graph[r['output']].update(r['inputs'])
    active=set();done=set();cycles=[]
    def visit(i):
        if i in active:cycles.append(i);return
        if i in done:return
        active.add(i)
        for j in graph[i]:visit(j)
        active.remove(i);done.add(i)
    for i in list(graph):visit(i)
    check('completeness','recipe dependency graph acyclic',not cycles,cycles)
    for it in items.values():
        if it['category'] in ['weapon','armor','tool','building','meal','brew','enhancement','trinket']:
            check('completeness',it['id']+' ordinary manufacturing source',it['id'] in outputs)
    for n in nodes:
        check('completeness',n['id']+' exact node contract',n['output_item_id'] in items and n['region'] in regions and n['gathering_skill'] in skills and n['minimum_skill_level']==1+10*(n['material_tier']-1) and n['tool_rule']['minimum_band']==1 and n['yield_count']>0)
    nodeids={n['id'] for n in nodes}
    for s in sources:check('completeness',s['id']+' guaranteed source',s['item'] in items and s['region'] in regions and s['guaranteed'] and all(n in nodeids for n in s['node_ids']) and (bool(s['node_ids']) or items[s['item']]['category']=='relic'))
    for cat in ['fish','ore','timber','herb','hide','relic','rough gem','seed','fiber','stone','clay','sand','protein']:
        bs={s['tier'] for s in sources if items[s['item']]['category']==cat};check('completeness',cat+' all ten source tiers',bs==set(range(1,11)))
    for s in skills:
        check('completeness',s+' 100 levels',{r['level'] for r in load('skill_level_book') if r['skill']==s}==set(range(1,101)))
        check('completeness',s+' ten actionable bands',{r['band'] for r in load('skill_band_contracts') if r['skill']==s}==set(range(1,11)))
    for c in load('classes'):
        aa=[a for a in load('class_abilities') if a['class_id']==c['id']]
        check('completeness',c['id']+' 100 levels and support',len([r for r in load('class_level_book') if r['class_id']==c['id']])==100 and sum(a.get('combat_kind')=='aura' for a in aa)>=2 and any(a.get('combat_kind')=='buff' for a in aa) and any(a.get('combat_kind')=='debuff' for a in aa))
    places={p['id']:p for p in load('placements')};dungeons=load('dungeons');rooms=load('dungeon_rooms');edges=load('dungeon_room_connections')
    for reg in load('regions'):
        ds=[d for d in dungeons if places[d['id']]['region']==reg['id']]
        check('completeness',reg['id']+' appropriate-level dungeon',any(d['levels'][0]<=reg['level'][0]+8 and d['levels'][1]>=reg['level'][0] for d in ds),[d['id'] for d in ds])
        check('completeness',reg['id']+' life, skills, event and sources',any(r['region']==reg['id'] and r['skills'] and r['everyday_life'] and r['ecology'] and r['local_event'] for r in load('regional_content_contracts')))
    for d in dungeons:
        roomids={r['id'] for r in rooms if r['dungeon']==d['id']};ee=[e for e in edges if e['dungeon']==d['id']]
        check('completeness',d['id']+' room topology and reward',len(roomids)>=3 and all(e['origin'] in roomids and e['destination'] in roomids for e in ee) and any(l['encounter']==d['id'] for l in load('loot_tables')) and d['solo'])
    for q in load('main_quests')+load('side_quests'):
        check('completeness',q['id']+' seven recovery states',len([s for s in load('quest_recovery_contracts') if s['quest']==q['id']])==7)
    # Pass 2: exercise dependency paths as inventory ledgers, not merely joins.
    for path in load('crafting_paths'):
        inventory=dict(path['raw_inputs']);errors=[]
        for step in path['preparation_steps']:
            rec=next(r for r in recipes if r['id']==step['recipe'])
            for iid,qty in rec['inputs'].items():
                inventory[iid]=inventory.get(iid,0)-qty*step['batches']
                if inventory[iid]<0:errors.append(iid)
            inventory[rec['output']]=inventory.get(rec['output'],0)+rec['count']*step['batches']
        check('player journeys',path['id']+' raw-to-output ledger',not errors and inventory.get(path['output'],0)>=path['output_count'],errors or None)
        missing=[i for i in path['raw_inputs'] if i not in sourceitems]
        check('player journeys',path['id']+' obtainable raw inputs',not missing,missing or None)
    check('player journeys','starter workbench retains agreed bootstrap',next(r for r in recipes if r['id']=='REC_BUILD_01_WORKBENCH')['inputs']=={'M_WOODCUTTING_01':4,'M_SMITHING_01':1,'M_CRAFTING_01':1} and bool(load('opening_crafting_access')[0]['station_access']))
    for band in load('skill_band_contracts'):
        check('player journeys',band['id']+' actionable training',bool(band['source_ids'] or band['recipe_ids'] or band['skill'] in ['SK15','SK16','SK17']) and not band['main_story_gate'])
    check('player journeys','six incompatible water sites retired with valid replacements',len(load('resource_retirements'))==6 and all(r['replacement_source'] in {s['id'] for s in sources} for r in load('resource_retirements')))
    check('player journeys','all raw inputs have an actual ordinary vendor fallback',all(any(v['item']==s['item'] for v in load('vendor_stock')) for s in sources))
    backup=R/'production/design-consolidation/pre-consolidation-2026-10-18.zip'
    protected=['opening_build_acceptance','opening_closure_acceptance','opening_release_contract','opening_build_assets','opening_build_rewards','opening_build_beats','islands','island_connections','settlement_extents','settlement_districts','class_abilities','class_tree_nodes']
    with zipfile.ZipFile(backup) as z:
        for n in protected:
            same=z.read('data/'+n+'.json')==(D/(n+'.json')).read_bytes();check('player journeys',n+' existing decisions/evidence preserved',same)
        for n in ['items','recipes','main_quests','side_quests','placements']:
            old=json.loads(z.read('data/'+n+'.json').decode('utf-8-sig'));new=load(n)
            check('player journeys',n+' stable identities retained',{v['id'] for v in old}<={v['id'] for v in new})
    # No layout can pass just by jittering a grid. Preserve the previously
    # terrain-conditioned layout and hide retired candidates in the viewer.
    atlas=load('world_visual_atlas');rr={r['id']:r for r in atlas['records']}
    check('player journeys','atlas includes sixteen canonical dungeons',sum(r['kind']=='dungeon' for r in rr.values())==16)
    check('player journeys','atlas has no proposed duplicate dungeon IDs',sum(r['kind']=='dungeon_plan' for r in rr.values())==0)
    check('player journeys','all active nodes expose exact source contracts',all(rr[n['id']]['local'].get('gathering_contract')==n for n in nodes))
    report=dict(revision=REV,time_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),scope='Two automated full-catalog passes plus source/document authority scan. Not a claim of human review of every sentence, game runtime, asset acceptance or measured balance.',counts=dict(Counter(r['pass_name'] for r in results)),passed=sum(r['passed'] for r in results),failed=[r for r in results if not r['passed']],chapter_coverage=files,checks=results,remaining=['Tyler review of this design and map','Exact terrain, navigation, water depth and camera fitting','Production assets, performance and animation staging','All applicable real-game acceptance cases and exported-build evidence','Measured solo/co-op combat, economy and progression balance'],game_implementation_started=False)
    out=R/'production/design-consolidation';out.mkdir(parents=True,exist_ok=True);(out/'latest-review.json').write_text(json.dumps(report,ensure_ascii=False,indent=2),encoding='utf-8')
    print(json.dumps({k:report[k] for k in ['passed','counts','failed']},ensure_ascii=False))
    if report['failed']:raise SystemExit(1)

if __name__=='__main__':main()
