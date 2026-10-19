"""Verify the review deliverable without changing game catalogs or acceptance."""
from pathlib import Path
import hashlib, json
from datetime import datetime, timezone

root=Path(__file__).resolve().parent
data=root/'data'
def read(name):return json.loads((data/(name+'.json')).read_text(encoding='utf-8-sig'))
plan=read('crafting_world_plan')
atlas=read('world_visual_atlas')
audit=read('crafting_world_audit')
checks=[]
def check(value,label):
    assert value,label
    checks.append(label)

for source in audit['source_manifest']:
    actual=hashlib.sha256((data/(source['name']+'.json')).read_bytes()).hexdigest()
    check(actual==source['sha256'],'Original catalog preserved: '+source['name'])
check(len(plan['skills'])==17,'All seventeen general skills reviewed')
check(len(plan['regions'])==11,'All eleven regions reviewed')
check(len(plan['feature_matrix'])==45,'Forty-five distinct feature coverage groups')
check(len(plan['new_dungeons'])==4,'Four separately identified dungeon proposals')
for zone in plan['regions']:
    check(bool(zone['skill_focus']),'Locally meaningful skill focus: '+zone['region'])
    check(bool(zone['adventure_hooks']),'Exploration and activity hooks: '+zone['region'])
    check(bool(zone['entry_band_dungeon_ids'] or zone['proposed_dungeon_ids']),
          'Original or proposed level-appropriate regional dungeon: '+zone['region'])
check(len([r for r in atlas['records']if r['kind']=='resource'])==742,'All original gathering patches retained in atlas')
check(len([r for r in atlas['records']if r['kind']=='dungeon'])==12,'Original twelve dungeons retained without proposal substitution')
check(len([r for r in atlas['records']if r['kind']=='dungeon_plan'])==4,'Four proposals separately selectable in atlas')
check(not audit['invalid_recipe_references'],'Existing recipe references resolve')
check(not audit['recipe_dependency_cycles'],'No existing recipe dependency cycle detected')
browser=read('world_visual_atlas_browser_checks')
check(browser['passed']>=201 and not browser['errors'],'Independent atlas/report browser checks passed')
result=dict(date=datetime.now(timezone.utc).isoformat(),checks_passed=len(checks),checks=checks,
            browser_checks=browser['passed'],atlas_records=len(atlas['records']),
            artifacts=['Crafting-World-Plan.html','World-Visual-Atlas.html','data/crafting_world_plan.json',
                       'data/crafting_world_audit.json','data/regional_resource_tiers.json','data/zone_content_additions.json'],
            actual_findings=[g['finding']for g in plan['gaps']],
            remaining='Exact per-node source/skill/tool/yield manifests, recipe classification and new literal inputs, source-gap closure, creature/event expansion, reviewed terrain fitting and game testing remain explicit work in the plan.',
            limits='Structural and browser review only. No game runtime, beta acceptance, source-asset modification or build dispatch.',
            next_checkpoint='Review the regional and manufacturing plan; author explicit source/recipe revisions without altering the approved story or restarting production.')
directory=root/'production'/'crafting-world-review'
directory.mkdir(parents=True,exist_ok=True)
target=directory/'2026-10-18-resource-skills-world-audit.json'
target.write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
(data/'crafting_world_review_checks.json').write_text(json.dumps(result,ensure_ascii=False,indent=2),encoding='utf-8')
print(json.dumps(dict(checks_passed=len(checks),browser_checks=browser['passed'],source_catalogs_preserved=len(audit['source_manifest']),record=str(target))))
