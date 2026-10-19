"""Save the user-selected Dragonite mountain homeland and its lore limits."""
from pathlib import Path
import csv,hashlib,json,math,shutil
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for row in rows for k in row))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in row.items()} for row in rows)
src=Path('%USERPROFILE%/AppData/Local/Temp/codex-clipboard-6cb8cd42-c7f3-417d-850a-e62789bca572.png');ref=R/'references/dragonite-mountain-user-selection.png'
if src.exists():shutil.copy2(src,ref)
pm={p['id']:p for p in load('placements')}
range_shape=[[-3980,-1800],[-3520,-1800],[-3150,-1570],[-3160,-1250],[-3090,-820],[-3200,-450],[-3130,150],[-3350,260],[-3720,160],[-3970,-250],[-4020,-740],[-3980,-1250]]
save('dragonite_homeland',[dict(id='DRAGONITE_RANGE',name='Dragonite western ridge homeland',region='R08',settlement='SET08',upper_anchor='P17',lower_anchor='P07',dragon_anchor='P10',polygon_xz=range_shape,reference='references/dragonite-mountain-user-selection.png',reference_sha256=hashlib.sha256(ref.read_bytes()).hexdigest(),georeference='Screenshot matched against existing terrain raster; geographical envelope is a design interpretation, not surveyed estate boundaries.',contains='Upper inhabited terraces, lower refuge homes, public bypasses, gathering/hunting habitat, weathered ruins and the separately dangerous dragon valley. The whole range is their environment; not every metre is housing.',origin='The first Dragonites were elves transformed by Anima associated with Salarn\'s dragon half after the splitting; current Dragonites descend from those elves, not from biological dragon reproduction.',threat='The dragon remains chaos-bound and dangerous. Its Anima connection creates neither friendliness nor obedience. Dragonites have their own lives, opinions and protective duties.',historical_limit='Exact ancient exposure scene, mechanism intensity and founders remain open. Do not turn the player\'s recent opening clash into the origin of an already existing people.',safety='Upper inhabited terraces are intended safe areas. Height alone is insufficient against a flying dragon: fit cover, flight approach corridors, encounter boundaries, readable warnings and tested public retreat routes.',dragon_exclusion_radius_m=400,exclusion_status='Design reserve only; expand to match actual flight/attack envelopes and animations. Not a measured combat leash.',flight='Flight-friendly ledges and optional aerial paths fit the culture. Ordinary public switchbacks/lifts serve every player; no new unrestricted racial-flight mechanic is silently granted.',permanence='Restoring Salarn leaves Dragonites and other permanently transformed peoples themselves.',geometry_verified=False)])

bindings=load('quest_placement_bindings')
for b in bindings:
 if b['anchor'] not in ['R08','P07']:continue
 a='P17' if b['anchor']=='R08' else 'P07';p=pm[a]
 b.update(anchor=a,x=p['x'],y=p['y'],z=p['z'],placement_status='Chapter 50 ridge homeland supersedes the old lake-side hold. Fit public routes and dragon safety in blockout.',layer='inhabited mountain terrace; exact altitude needs survey')
save('quest_placement_bindings',bindings)
graves=load('gravesite_candidates')
for g in graves:
 if g['id']=='GRAVE_R08':g.update(anchor='P17',name='Dragonite upper-ridge safe refuge',revision_rule='Place physically in a verified safe dry terrace with a public return. Elevation alone does not establish safety from the flying dragon.')
save('gravesite_candidates',graves)
settlements=load('settlements')
for s in settlements:
 if s['id']=='SET08':s['layout_reference']='50-Dragonite-Ridge-Homeland.md'
save('settlements',settlements)
assets=load('asset_requirements')
for a in assets:
 if a['id']=='ASSET_R08':a.update(look='Dragonite range: recessed upper-ridge houses, protected work terraces, lower valley-side refuges, public switchbacks and optional flight ledges. Preserve former elven craftsmanship as history without copying the present elven city.',collision='Test public grounded access, exposed ledges, camera movement and dragon flight/attack exclusion. No housing in the encounter reserve.',status='Updated requirement; final architecture/material references await the per-race visual review.')
save('asset_requirements',assets)
whole=load('whole_design_review')
for a in whole:
 if a['id']=='REVIEW13':a['finding']+=' The user-selected western mountain range now carries the Dragonite homeland, with separate upper homes, lower refuges and dragon danger space.'
save('whole_design_review',whole)
gaps=load('design_gap_ledger')
for g in gaps:
 if g['id']=='GAP02':g['resolution']+=' Chapter 50 further replaces the western lake-side hold with the screenshot-selected mountain homeland; safe housing and public bypasses exclude the dragon reserve.'
save('design_gap_ledger',gaps)
board=R/'Production-Board.html';t=board.read_text(encoding='utf-8');before,after=t.split('const D=',1);raw,tail=after.split(";let view='jobs'",1);payload=json.loads(raw.replace('<\\/','</'));payload['gaps']=gaps;board.write_text(before+'const D='+json.dumps(payload,ensure_ascii=False).replace('</','<\\/')+";let view='jobs'"+tail,encoding='utf-8')

tests=[('RIDGE01','The settlement uses P17/P07 on the selected range, not the old R08 lake-side source pin.'),('RIDGE02','Upper homes, workshops and safe refuge returns remain outside actual dragon attacks and flight approaches; height alone is not the safety proof.'),('RIDGE03','Every class/race traverses both inhabited tiers without personal flight and without entering the dragon fight.'),('RIDGE04','Warning views of the dragon preserve threat and readable retreat; no automatic taming or friendly patrol is introduced.'),('RIDGE05','MQ13 and MQ17 retain level ranges, rewards, lore knowledge gates and Salarn restoration; no biological reversal occurs.'),('RIDGE06','Dialogue distinguishes transformed elven ancestors, later descendants and the still-dangerous chaos-bound dragon.'),('RIDGE07','Deaths return to a safe dry mountain refuge under the existing recovery rules; no repeated forced fall or flight requirement.'),('RIDGE08','The existing dragon arena stays P10; exact clipping, camera and performance are checked before assigning finished assets.')]
save('dragonite_ridge_acceptance',[dict(id=i,case=c,status='not_run',evidence=None) for i,c in tests])
queue=[]
for i,(race,site,authority) in enumerate([
 ('Dragonite','Western ridge homeland','Ridge location and safe upper/lower settlement structure approved; final architecture/material reference pending.'),
 ('Human','Homestead and Old Crown Ford','Forest v02 and warm maintained settlement approved; inspect architecture/material sample within that setting.'),
 ('Elf','Old ground city and inhabited World Tree','Preserve installed tree/islands; review adapted older courtyards and inhabited branch levels.'),
 ('Dwarf','East Range gate and interior avenues','Preserve the Great Gate and deep kingdom relationship; review occupied monumental interiors.'),
 ('Fish-folk','Stillwater and Neravel','Stilt towns above hidden inhabited networks; review dry/wet transitions and original city shapes.'),
 ('Orc','Fire Country and refuges','Preserve transformed human ancestry and local agency; review climate-suited homes and civic work.'),
 ('Asgardian','Expanded Asgard','City of Gods: one of the grandest capitals, rich detail, magical materials and controlled shine.')],1):
 queue.append(dict(id='VISUAL_REVIEW_'+str(i).zfill(2),people=race,sites=site,authority=authority,status='review queue; not a final visual signoff',review_fields=['Reference images and what each contributes','Terrain/climate and inhabited scale','Architecture, home/work interiors and ordinary life','Materials, palette, day/night light and controlled Anima effects','Creature/plant silhouettes and environmental sound','Public grounded access, optional aerial/wet routes and safety','One original gameplay-camera concept or blockout for approval'],delivery='A concise approved visual brief with exact references, one representative sample and differences from other cultures; send to asset manager/build lead only at the approved handoff.',not_implied='No stock franchise city, finished model, mass-production authorization or new racial ability.'))
save('race_city_visual_review_queue',queue)

doc='''# Dragonite ridge homeland

The user selected the western mountain range in the supplied screenshot as the Dragonite environment. This supersedes the compact western hold footprint down by the lake. Upper ridge homes and sheltered work terraces descend by public paths into lower valley-side refuge neighbourhoods. The wider range includes habitat, exploration and the dangerous dragon valley, rather than continuous buildings.

## Origin and relationship to the dragon

The saved lore establishes elves transformed through Anima connected to Salarn's dragon half after the splitting. Present Dragonites descend from those transformed elves. They are not the dragon's biological offspring, and Anima reshaped existing people rather than creating the original elves from nothing. The exact ancient exposure scene remains open; it is not the player's recent opening clash. Preserve that distinction without inventing founders or a new creation event.

The dragon is still chaos-bound and dangerous. Its connection to their origin grants neither friendship nor control. Some people revere their history; others prioritize protection, and those positions may conflict. Vesk counts occupied homes and keeps safe routes; Elder Skarra remembers the harm from an earlier failed attack. Their community does not exist only to worship a boss or provide a quest key. Restoring Salarn does not undo their permanent bodies or erase their culture.

## Inhabited structure

- **Upper households:** sheltered ridge-side homes, shared stores and ordinary courtyards, with dramatic views through gaps in the rock.
- **Work terraces:** recessed gem/carving workshops, memorial spaces and sheltered communal courts. Preserve traces of elven workmanship adapted across generations, not a copy of the present elven city.
- **Lower refuges:** inhabited valley-side terraces and expedition services beyond the dragon's danger space, with a clear protected return uphill.
- **Public connections:** contouring switchbacks, guarded stairs and lifts where needed. Optional landing ledges and aerial routes suit the culture, but no player needs personal flight or an unapproved racial-flight ability.
- **Wider range:** original mountain vegetation, water, roosts, gathering and optional threats with bypasses. Keep quiet inhabited moments as well as spectacular views.

These architecture ideas are a review brief, not final visual approval. Next, review the appearance of each race and its cities with reference images so the builder receives concrete visual authority. The [seven-culture review queue](data/race_city_visual_review_queue.csv) records that work; mixed cities, Mother’s cradle, ruins and dungeon spaces also need their own site treatments.

## Dragon valley and safety

P10 remains the dragon confrontation site. A provisional 400-metre reserve separates service buildings from it, and public paths pass around the western side. This is a drawing-board exclusion, not a measured leash or a guarantee that a flying dragon cannot reach higher ground. Blockout must check actual approach corridors, attacks, cover, visibility, camera movement and retreat before any home is called safe. Keep the dragon threatening through sound, distant movement and readable warning views without random unavoidable attacks on household streets.

The changed positions do not move the level-70–74 introduction or level-84–89 dragon rescue in the campaign. MQ13/MQ17 and their rewards remain. Regional source R08 stays provenance; P17/P07 now locate the inhabited ridge/refuge areas. Stillwater remains in its selected lake farther south. Nothing here edits live terrain, trees, islands or the current dragon asset.

[Revised ridge map](Dragonite-Ridge-and-Valley-Review.png), [full world](World-Settlement-Review.png), [homeland rules](data/dragonite_homeland.csv), [future gameplay checks](data/dragonite_ridge_acceptance.csv), and [the supplied mountain screenshot](references/dragonite-mountain-user-selection.png).
'''
(R/'50-Dragonite-Ridge-Homeland.md').write_text(doc,encoding='utf-8')
for name in ['46-Settlement-Scale-and-Asgard-Revision.md','49-Design-Readiness-and-Gap-Ledger.md']:
 p=R/name;p.write_text(p.read_text(encoding='utf-8')+'\n## Later Dragonite mountain correction\n\n[Chapter 50](50-Dragonite-Ridge-Homeland.md) supersedes the old lake-side hold placement. The screenshot-selected range is their homeland; safe upper homes and lower refuges stay separate from the chaos-bound dragon\'s danger space.\n',encoding='utf-8')
print('Dragonite mountain homeland saved: ridge houses, lower refuges, preserved Anima ancestry and eight unrun safety/story checks; seven-culture visual review queued.')
