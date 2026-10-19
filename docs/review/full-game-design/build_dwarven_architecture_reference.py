"""Record the user's approved Khazad-dum / Erebor architectural blend."""
from pathlib import Path
import csv,json
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for row in rows for k in row))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in row.items()} for row in rows)

refs=[
 dict(id='DW_REF_KHAZAD',name='Khazad-dum as an inhabited underground community',source='Weta FX production account',url='https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power',finding='The creators describe a populated underground realm with waterfalls and modular dwellings/architecture.',application='Immense occupied volumes, many connected levels, water, household activity and useful public circulation.',limit='Scale and atmosphere reference, not a literal copy of the film world or a measured game performance budget.'),
 dict(id='DW_REF_PRODUCTION',name='The Rings of Power production-design presentation',source='Ramsey Avery / Art Directors Guild submission',url='https://assets.adg.org/media/submissions/2022-12-09_15-59-28/2022_RamseyAvery_The_Lord_of_the_Rings_FINAL_221209.pdf',finding='Production notes connect the gate, domestic sets, crafted surfaces and character scale; source text was available in indexed excerpts.',application='Give civic and domestic spaces coherent geometry and craftsmanship, with practical player/race clearance.',limit='Film forced-perspective sets and Tolkien religious/material traditions are not gameplay scale or Immersive Anima lore.'),
 dict(id='DW_REF_EREBOR',name='Front Gate to Erebor',source='Weta Workshop official environment replica and production description',url='https://www.wetanz.com/us/front-gate-to-erebor',finding='The official replica is based on the gate set from The Hobbit: An Unexpected Journey and presents a monumental carved mountainside entrance.',application='A grand gate cut into the mountain, with enormous original guardian figures, deep carved stonework and a memorable approach.',limit='Reference the monumental composition; use our own dwarven figures, markings and history. The collectible dimensions do not specify in-game dimensions.')]
save('dwarven_architecture_references',refs)
images=[
 dict(id='DW_IMAGE_INTERIOR',name='Khazad-dum interior scale and activity',image_url='https://www.wetafx.co.nz/assets/Uploads/images/article/desktop/TXS_article_desktop_960x520px.jpg',source_url=refs[0]['url'],credit='The Rings of Power / Weta FX',role='Large inhabited cavern city, bridges, levels, water and warm points of domestic light.'),
 dict(id='DW_IMAGE_GATE',name='Erebor gate and guardian statues',image_url='https://www.wetanz.com/media/catalog/product/cache/eb4a92b8897ce0036ed4d24ecbe18f37/8/7/87-10-01284_hobbit_front_gate_erebor_002.jpg',source_url=refs[2]['url'],credit='The Hobbit / Weta Workshop official environment replica',role='Monumental mountainside gate and immense carved guardian figures; image shows a collectible model.')]
save('dwarven_reference_images',images)
features=[
 ('DW_ARCH01','Great Gate','Keep the established East Range Great Gate landmark. Give its approach the monumental presence of Erebor: huge recessed doors, heavy geometric stone frames and towering original dwarven guardian figures.'),
 ('DW_ARCH02','Arrival reveal','Pass a usable reception threshold before a broad overlook reveals the inhabited kingdom extending through the mountain. Show distant streets, household windows, working bridges and shafts of light, not a single empty hall.'),
 ('DW_ARCH03','Interior structure','Build connected avenues, tiered districts, major columns, stone bridges and carved side galleries at several levels. Use lifts and stairs to make important civic and domestic places reachable by every class/race.'),
 ('DW_ARCH04','Homes and daily life','Include warm family rooms, kitchens, communal tables, small domestic courtyards and work-adjacent homes. The kingdom is thriving and maintained rather than an abandoned dungeon.'),
 ('DW_ARCH05','Craft and industry','Distinct forge, engineering, market and archive spaces show their inhabitants\' skills. Keep noisy/hot work away from homes and provide readable cargo and pedestrian routes.'),
 ('DW_ARCH06','Light and material','Use textured native stone, precise angular carving, geometric inlays and controlled metal/crystal highlights. Daylight shafts, water and warm work/home light preserve depth, color and visibility in cinematic 3D.'),
 ('DW_ARCH07','Water and deeper routes','Waterfalls and channels make the interior feel connected and inhabited; fit them to the existing circulation design. Dangerous deeper works stay legible and separate from safe public routes and refuge lifts.'),
 ('DW_ARCH08','Cultural identity','Give statues, inscriptions and craft records original in-world meaning. Preserve the established Anima/gnome-lineage origins and mixed ancestral workshop; reference images do not add Tolkien gods, mithril, dynasties or a Balrog to our story.'),
 ('DW_ARCH09','Distinct from Dragonite architecture','Dwarven work emphasizes precise geometric carving and large engineered interior networks; Dragonite work follows the approved sculptural Valyrian/Dragonstone mountain forms. Share technical lessons rather than making the cities identical.')]
save('dwarven_architecture_brief',[dict(id=i,area=a,direction=t,status='User-approved reference blend; original concept/material/runtime acceptance follows',region='R07',settlement='SET07') for i,a,t in features])
save('dwarven_architecture_approval',[dict(id='DW_ARCH_APPROVAL',status='User approved reference direction',date='2026-10-17',evidence='User requested The Rings of Power dwarven kingdom with The Hobbit gate/statues, then confirmed yeah thats exactly what i want.',scope='Khazad-dum inhabited interior scale and atmosphere, Erebor monumental gate and giant guardian statues.',preserve='Existing Great Gate landmark, East Range kingdom placement, level-65-to-70 story, original dwarven lore and shared technical interior workflow.',next_acceptance='Original kingdom concept/blockout, material sample, statue design and gameplay clearance. Final kingdom name remains open.')])
queue=load('race_city_visual_review_queue')
for q in queue:
 if q['people']=='Dwarf':q.update(authority='User approved Rings of Power Khazad-dum for the inhabited interior and The Hobbit Erebor for the gate and giant statues.',status='Reference direction approved; original concept, final materials and runtime art still to review',reference_chapter='53-Dwarven-Kingdom-Architecture-References.md')
save('race_city_visual_review_queue',queue)
assets=load('asset_requirements')
for a in assets:
 if a['id']=='ASSET_R07':a.update(look='Approved Khazad-dum / Erebor reference blend: vast inhabited underground city; precise geometric stonework; monumental Great Gate and enormous original guardian statues; warm homes, forges, bridges, water and light shafts. Chapter 53 governs.',status='Reference direction approved; original models, materials and runtime acceptance remain production work.')
save('asset_requirements',assets)
settlements=load('settlements')
for s in settlements:
 if s['id']=='SET07':s['visual_reference']='53-Dwarven-Kingdom-Architecture-References.md'
save('settlements',settlements)

doc='''# Dwarven kingdom: Khazad-dum interiors and Erebor gate

**Reference direction approved by Tyler on October 17, 2026.** Use the vast inhabited dwarf kingdom from The Rings of Power for the interior, and the monumental gate and giant statues from The Hobbit's Erebor for the entrance. This records a clear architectural blend without moving the existing East Range Great Gate or changing the campaign/lore. East Range Underways remains the planning-region label; a finished kingdom name is still open.

## The player's arrival

An approach through the mountain landscape leads toward a gate large enough to feel like the front of a kingdom. Huge original guardian figures and deeply carved geometric stonework flank the entrance. Beyond reception, a broad overlook reveals streets, homes, bridges, workshops, running water and distant light disappearing into the mountain. The entrance promises immense scale; domestic rooms and ordinary working people make that scale worth exploring.

## Architectural requirements

'''
for _,area,t in features:doc+='- **'+area+':** '+t+'\n'
doc+='\n## Reference images\n\n'
for im in images:doc+='**'+im['name']+'**\n\n!['+im['name']+']('+im['image_url']+')\n\n'+im['credit']+'. '+im['role']+' [Source]('+im['source_url']+').\n\n'
doc+='## Sources and application\n\n'
for ref in refs:doc+='### '+ref['name']+'\n\n['+ref['source']+']('+ref['url']+'). '+ref['finding']+'\n\n'+ref['application']+' '+ref['limit']+'\n\n'
doc+='''## Production and continuity

Use the [shared mountain-interior workflow](52-Mountain-Interior-Production-Journal.md) for terrain openings, shells, collision, lighting/weather, public navigation, source import and performance pilots. These references are an architectural target, not a completed or runtime-proven city. Preserve the existing HUD, current terrain/tree/island geometry and the original dwarven/gnome lineage. No implementation or asset-worker dispatch occurs in this pass.

The [reference records](data/dwarven_architecture_references.csv), [design requirements](data/dwarven_architecture_brief.csv), [approval](data/dwarven_architecture_approval.csv), and [race/city visual queue](data/race_city_visual_review_queue.csv) keep this decision linked to the same kingdom. Images remain external reference links, not copied production assets.
'''
(R/'53-Dwarven-Kingdom-Architecture-References.md').write_text(doc,encoding='utf-8')
print('Dwarven architecture saved: approved Khazad-dum interior / Erebor gate-statue blend, 9 requirements and 3 primary references; original placement and lore preserved.')
