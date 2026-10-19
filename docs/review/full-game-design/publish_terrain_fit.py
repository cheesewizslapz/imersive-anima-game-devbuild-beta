"""Keep terrain handoff links and authority intact when the package is rendered."""
from pathlib import Path
import json,hashlib,re
R=Path(__file__).resolve().parent
if not (R/'data/terrain_fit.json').exists():raise SystemExit(0)
note='''

<!-- TERRAIN_FIT_START -->
## Installed terrain survey

Read [chapter 58](58-Installed-Terrain-Fitting.md) and the [interactive terrain review](Terrain-Fit-Review.html) before using placement coordinates. `data/terrain_fit.json` supplies measured design transforms, replacement resource references and construction requirements. The opening has seven dry sites, six terrain corridors and three grave returns. The world survey retains explicit bridge, stair, lift and layered-interior construction gates. Physics, final navigation and player acceptance remain unverified; game implementation has not been dispatched.
<!-- TERRAIN_FIT_END -->
'''
for name in ['00-START-HERE.md','56-First-Playable-Ready-to-Build.md','57-Consolidated-World-and-Production-Design.md','WORK-STATUS.md','COMPLETION-AUDIT.md']:
    p=R/name;s=re.sub(r'\n*<!-- TERRAIN_FIT_START -->.*?<!-- TERRAIN_FIT_END -->\n*','\n',p.read_text(encoding='utf-8'),flags=re.S)
    p.write_text(s.rstrip()+note,encoding='utf-8')
pilot=R/'production/visual-pilot-checkpoint.json'
if pilot.exists():
    status=json.loads(pilot.read_text(encoding='utf-8'))
    message='\n\n<!-- VISUAL_PILOT_STATUS_START -->\n## Authorized woodland art pilot\n\nThe bounded homestead/forest pilot is authorized and working at `'+status['project']+'`. Continue from its `CLAUDE-RESUME.md` and [checkpoint status](production/visual-pilot-checkpoint.json). Actual doorway/interior/trail physics and local position save/restore passed; GPU captures are saved. The visual target is not yet accepted. Older hold language applies to wider adventure integration, not this authorized art pilot.\n<!-- VISUAL_PILOT_STATUS_END -->\n'
    for name in ['00-START-HERE.md','WORK-STATUS.md']:
        p=R/name;s=re.sub(r'\n*<!-- VISUAL_PILOT_STATUS_START -->.*?<!-- VISUAL_PILOT_STATUS_END -->\n*','\n',p.read_text(encoding='utf-8'),flags=re.S)
        p.write_text(s.rstrip()+message,encoding='utf-8')
p=R/'data/opening_handoff_manifest.json';rows=json.loads(p.read_text(encoding='utf-8'))
for path in ['58-Installed-Terrain-Fitting.md','data/terrain_fit.json']:
    if not any(r['path']==path for r in rows):rows.append(dict(id='HANDOFF_TERRAIN_'+str(len(rows)),path=path))
for row in rows:
    f=R/row['path'];row['sha256']=hashlib.sha256(f.read_bytes()).hexdigest();row['bytes']=f.stat().st_size
    if row['path'] in ['58-Installed-Terrain-Fitting.md','data/terrain_fit.json']:row['design_revision']='terrain-fit-installed-2026-10-18-v1'
p.write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
files=['fit_world_terrain.py','terrain_export_readonly.gd','review_terrain_fit.py','publish_terrain_fit.py','58-Installed-Terrain-Fitting.md','data/terrain_fit.json','Terrain-Fit-Review.html','production/terrain-fit/validation.json']
(R/'production/terrain-fit/delivery-manifest.json').write_text(json.dumps([dict(path=p,sha256=hashlib.sha256((R/p).read_bytes()).hexdigest(),bytes=(R/p).stat().st_size) for p in files if (R/p).exists()],indent=2),encoding='utf-8')
print('Terrain survey links, handoff and delivery hashes published')
