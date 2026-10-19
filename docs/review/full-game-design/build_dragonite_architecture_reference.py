"""Book/screen reference brief and reusable mountain-interior production notes.

References remain external links. No remote media is downloaded, game geometry
edited, artist work redistributed, or unfinished production test called proven.
"""
from pathlib import Path
import csv,json
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for row in rows for k in row))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in row.items()} for row in rows)

refs=[
 dict(id='DG_REF_VALYRIA',name='Old Valyria: the actual city designer',medium='Screen production: House of the Dragon',creator='Beth Elen Roberts, working with production designer Jim Clay',url='https://www.bethelenroberts.com/houseofthedragon',verified='Creator research and design commentary read, including city/landscape relationships and differentiated districts.',takeaway='Mountain-integrated civic forms, layered occupied districts and connected work/domestic spaces.',application='Architectural scale and connected neighbourhoods; retain the user-selected ridge layout.',limit='The screen model uses a radial plan. It is not authority to restore the rejected ring layouts. Its pale physical model is not a final material palette for our world.'),
 dict(id='DG_REF_DRAGONSTONE',name='Dragonstone architecture',medium='Screen concept art',creator='Kieran Belshaw',url='https://kbelshaw.com/projects/DLJ3AG?album_id=7475183',verified='Creator portfolio index identifies the exterior project. Individual project retrieval is intermittent; no claim that every image was inspected.',takeaway='A source gallery for the chosen Dragonstone exterior direction.',application='Review rock-connected silhouettes, entrances and exterior masses against the ridge brief.',limit='Use the stable artist album or production-design PDF if this individual page fails. Do not invent unseen details.'),
 dict(id='DG_REF_DRAGONMONT',name='Dragonmont mountain interiors',medium='Screen concept art: House of the Dragon',creator='Kieran Belshaw',url='https://kbelshaw.com/projects/NqZyAb?album_id=7475183',verified='Creator describes an immense volcanic cave system below Dragonstone; original image URLs were found in public portfolio HTML.',takeaway='A strong visual reference for cavern scale and the relationship between built passages and large natural rock voids.',application='Original civic chambers and connecting galleries inside our ridge, with separate dangerous dragon-space treatment.',limit='This source is a cave/dragon-space reference, not proof that all of our mountain is volcanic or that homes may occupy the hostile dragon encounter.'),
 dict(id='DG_REF_TED',name='Dragonstone: a book-based illustration',medium='Book-world illustration and artist commentary',creator='Ted Nasmith',url='https://www.tednasmith.com/george-r-r-martin/dragonstone/',verified='Artist commentary read: he discusses the difficulty of depicting the author\'s stone dragon-towers and major central tower.',takeaway='Book-inspired architecture can incorporate creature-like forms into the building silhouette itself.',application='Subtle original wing/rib/crest rhythms in entrances, buttresses and vaults.',limit='This is an illustrator interpretation; an exact edition/page appearance was not verified. The final game retains cinematic 3D surfaces rather than the painting\'s brush treatment.'),
 dict(id='DG_REF_ROCK',name='The World of Ice & Fire: official mountain-seat excerpt',medium='Book excerpt',creator='George R. R. Martin official website',url='https://georgerrmartin.com/world-of-ice-and-fire-sample/',verified='The official Westerlands sample was read, including the mountain seat\'s development through internal halls, galleries, stairs and tunnels.',takeaway='A mountain settlement can be conceived as connected occupied volumes within the rock, not only a castle sitting on top.',application='Interior circulation, domestic/service levels and the exterior-to-interior journey.',limit='Casterly Rock is not Valyrian architecture. Borrow the spatial idea, not its identity, heraldry or family history.'),
 dict(id='DG_REF_WORLD_BOOK',name='The World of Ice & Fire',medium='Illustrated book: publisher catalog and official sample',creator='George R. R. Martin, Elio M. Garcia Jr. and Linda Antonsson',url='https://www.penguinrandomhouse.com/books/108360/the-world-of-ice-and-fire-by-george-r-r-martin-elio-m-garcia-jr-and-linda-antonsson/9780553805444/',verified='Official publisher description and author-hosted sample checked; the full volume was not read in this pass.',takeaway='A primary illustrated-book reference to consult for further Valyrian city, regional and architectural material.',application='Book-side reference index, with passage/page verification when a complete edition is available.',limit='The catalog alone does not verify architectural claims or specific interior plates.'),
 dict(id='DG_REF_FIRE_BOOK',name='Fire & Blood',medium='Book: author overview',creator='George R. R. Martin',url='https://georgerrmartin.com/grrm_book/fire-and-blood/',verified='Author overview checked for the Dragonstone/Targaryen setting; the full book was not read in this pass.',takeaway='Supplementary dragon-and-stronghold context for reference selection.',application='Keep book history distinct from screen designs and from Immersive Anima lore.',limit='No copied dynasty, dragon-bond system, ancestral history or unverified passage is adopted.'),
 dict(id='DG_REF_RISE_BOOK',name='The Rise of the Dragon',medium='Illustrated book: publisher preview/catalog',creator='George R. R. Martin, Elio M. Garcia Jr. and Linda Antonsson',url='https://www.penguinrandomhouse.ca/books/654305/the-rise-of-the-dragon-by-george-r-r-martin-elio-m-garcia-jr-and-linda-antonsson/9781984859266',verified='Publisher identifies the illustrated Targaryen history; no claim of reading its full contents or every artwork.',takeaway='An additional illustrated reference collection, separate from the screen production model.',application='Compare specific available illustrations before adopting their forms.',limit='Publisher listing is a bibliography entry, not evidence that the full visual volume has been reviewed.'),
 dict(id='DG_REF_DRAGONS',name='Here There Be Dragons: author commentary',medium='Author commentary on book and screen dragons',creator='George R. R. Martin',url='https://georgerrmartin.com/notablog/2024/07/11/here-there-be-dragons/',verified='Commentary read through the author\'s accessible archive at https://georgerrmartin.com/notablog/page/6/; article permalink may be intermittently unavailable.',takeaway='Weight, territorial behavior and a believable relationship to habitat help give fantastic creatures presence.',application='Environmental scale cues, sound, approach space and territorial warning views.',limit='Martin\'s limb anatomy, speech, rider bonds and magic are rules for his setting. Preserve the user\'s exact dragon mockup and Salarn\'s existing Anima story.'),
 dict(id='DG_REF_MELEYS',name='Meleys development artwork',medium='Creature designer portfolio',creator='Kirill Barybin with the production creature-design team',url='https://kirillbarybin.com/projects/YBG2rV',verified='Creator notes and distinction between an earlier design and final version read.',takeaway='Distinguish development variants from the selected final creature reference.',application='Record our own exact approved dragon revision and retain silhouette/material authority during production.',limit='No replacement of the user\'s dragon by a television dragon; no automatic extra mounts or race abilities.')]
for r in refs:r['checked']='2026-10-17';r['scope']='Reference research and original adaptation, not a franchise lore merge.'
save('dragonite_architecture_references',refs)

images=[
 dict(id='DG_IMAGE_VALYRIA',name='Old Valyria model: city scale',image_url='https://rca-media2.rca.ac.uk/images/model-of-old-valyria.2e16d0ba.fill-1440x530.png',source_url='https://www.bethelenroberts.com/houseofthedragon',credit='Beth Elen Roberts / House of the Dragon; image preview hosted by Royal College of Art',role='Compare monumental city masses and district depth; the circular plan is not our layout.'),
 dict(id='DG_IMAGE_DRAGONMONT',name='Dragonmont: mountain interior',image_url='https://cdnb.artstation.com/p/assets/images/images/082/035/287/large/kieran-belshaw-dragonmont-angle01-wip-v002copyupdate.jpg?1731927078',source_url='https://kbelshaw.com/projects/NqZyAb?album_id=7475183',credit='Kieran Belshaw / House of the Dragon',role='Cavern scale and architectural passage into mountain space; dangerous dragon rooms remain separate from inhabited city rooms.'),
 dict(id='DG_IMAGE_BOOK',name='Dragonstone: book-world interpretation',image_url='https://images.ast.ru/upload/resize_cache/content.constructor/3e4/kso507wrc1fv6kkyxvlfvf8wd92ibd3j/1136_800_1/img_1659628462_5151_101_drakoniy_kamen.png',source_url='https://www.tednasmith.com/george-r-r-martin/dragonstone/',credit='Ted Nasmith; preview hosted by publisher AST',role='Creature-like stone silhouettes and cliff-connected buildings. Painterly finish is not the requested game rendering.')]
for im in images:im['storage']='Remote reference link only; image is not downloaded or included in the archive.'
save('dragonite_reference_images',images)
save('dragonite_architecture_approval',[dict(id='DG_ARCH_APPROVAL',status='User approved reference direction',date='2026-10-17',evidence='User replied love it after the presented Dragonmont and book-world Dragonstone references and saved brief.',scope='Sculptural stone architecture, vast occupied mountain interiors, exterior ridge terraces and cinematic 3D finish.',next_acceptance='Review original concepts, materials and gameplay blockout before final asset acceptance.',preserve='Selected ridge layout, exact user dragon model, original Dragonite lore and the hostile dragon valley.')])

features=[
 ('DG_ARCH01','Exterior silhouette','Heavy ridge-connected stone masses, stepped towers and sculptural draconic curves; allow mountain rock to remain visible between inhabited groups.'),
 ('DG_ARCH02','Stone and detail','Dark native stone, continuous-looking worked surfaces, deep openings and restrained relief. Preserve readable weathering and material variation; avoid a featureless black blob.'),
 ('DG_ARCH03','Inside the ridge','Occupied civic halls, household galleries, work chambers and public passages inside mountain shells, connected to exterior terraces and daylight cuts.'),
 ('DG_ARCH04','Everyday rooms','Warm kitchens, cloth, private sleep spaces, storage, ventilation, water and small gardens make this a living settlement rather than endless throne rooms.'),
 ('DG_ARCH05','Doors and scale','Fit Dragonite bodies, equipment and visitors. Public doors and streets remain reachable by ground; optional aerial ledges do not replace stairs and lifts.'),
 ('DG_ARCH06','Dragon influence','Use original wing, crest and rib-like rhythms in a few important structures. Memorials may acknowledge a dangerous origin without claiming the dragon is tame or every resident worships it.'),
 ('DG_ARCH07','Lighting','Cinematic 3D, daylight shafts, reflected sky and warm occupied-room light; preserve visibility and color. Atmospheric depth is welcome; permanently crushed shadows and blinding glow are not.'),
 ('DG_ARCH08','Civic hierarchy','Monumental shared halls and public overlooks contrast with smaller warm households. Connected work/market/refuge spaces follow the ridge; no identical circular service court.'),
 ('DG_ARCH09','Ruins and history','Optional weathered earlier structures may show time and inherited elven workmanship. Most current homes are maintained; the whole homeland does not become abandoned Valyrian ruins.'),
 ('DG_ARCH10','Dragon valley','Use scale, distant wing movement, weather, sound and protected views to communicate danger. The approved dragon asset and its chaos-bound threat remain unchanged.'),
 ('DG_ARCH11','Culture boundaries','Valyrian/Dragonstone is the approved visual influence. Dragonites keep their transformed-elven ancestry, local names and original social history; no reference dynasty or dragon-rider bloodline is imported.'),
 ('DG_ARCH12','Dwarven distinction','Reuse the construction workflow and technical lessons. Dwarven architecture remains a separate visual review; it does not automatically inherit Dragonite silhouettes or decoration.')]
save('dragonite_architecture_brief',[dict(id=i,area=a,direction=t,authority='User-selected reference family plus designer application for review',status='Direction specified; representative original concept/blockout and runtime art still pending') for i,a,t in features])

pilots=[
 ('MOUNTAIN_PILOT01','Exterior doorway to a small occupied room','Prove actual terrain/collision opening, metre scale, door clearance and a grounded return in one representative module.'),
 ('MOUNTAIN_PILOT02','Connected hall and gallery','Prove readable navigation, vertical circulation, camera clearance and room-to-room sightlines before authoring a large maze.'),
 ('MOUNTAIN_PILOT03','Mountain light and weather transition','Compare exterior daylight, interior light shafts, roof occlusion, rain exclusion and audio transitions at the normal gameplay camera.'),
 ('MOUNTAIN_PILOT04','Representative architecture import and reimport','Preserve wrappers, authored collision and scene logic when an updated source mesh/material is reimported.'),
 ('MOUNTAIN_PILOT05','Performance and cultural variant','Measure the module in gameplay with actors and effects, then dress the same technical shell separately for Dragonite and dwarven review without assuming identical architecture.')]
save('mountain_interior_pilots',[dict(id=i,name=n,acceptance=a,status='not_run',evidence=None,shared='Technical method may be reused across Dragonite and dwarven sites after verification.',owner='Build lead for the future authorized implementation') for i,n,a in pilots])
lessons=[
 ('MOUNTAIN_NOTE01','Terrain representation','Inspect the actual terrain and collision before choosing a carving method. A room placed below a solid collision surface is not a usable entrance.'),
 ('MOUNTAIN_NOTE02','Interior construction choice','Use a supported terrain opening with a closed interior shell, or a clearly documented separate authored interior when appropriate. Do not silently cut or move approved mountains.'),
 ('MOUNTAIN_NOTE03','Shells and thresholds','Define floors, walls, ceiling, doors, camera clearance, accessible steps/lifts and collision together. Test the exterior-to-interior threshold both ways.'),
 ('MOUNTAIN_NOTE04','Circulation','Provide visible landmarks, useful side rooms and a straightforward public return. Optional exploration branches may add depth without hiding essential doors.'),
 ('MOUNTAIN_NOTE05','Lighting and weather','Record interior/exterior exposure, shadow/occlusion behavior, daylight openings, weather leaks and audio transitions with captures in motion.'),
 ('MOUNTAIN_NOTE06','Navigation and safety','Test the player, both companions and required NPCs; check falls, crowding, stuck recovery, safe graves and separation from dragon flight/attack space.'),
 ('MOUNTAIN_NOTE07','Source and integration','Record editable source, exports, import settings, wrapper scene, collision/LOD choices and content hashes; use the existing single-writer integration workflow.'),
 ('MOUNTAIN_NOTE08','Measured budget','Capture frame time, draw calls, transparency/overdraw, actor cost and loading behavior on the actual target machine before copying a module throughout a kingdom.'),
 ('MOUNTAIN_NOTE09','Learning record','Each pilot records the problem, intended result, actual build revision, source files, steps tried, evidence, failed assumptions, accepted fix and next reusable rule.'),
 ('MOUNTAIN_NOTE10','Honest reuse','Only a tested result becomes a proven production lesson. These notes are planning guidance; no new mountain-interior test was run in this design pass.')]
save('mountain_interior_production_notes',[dict(id=i,subject=s,note=n,evidence_state='Planned method; not newly runtime-proven',applies_to=['Dragonite mountain city','Dwarven interior city']) for i,s,n in lessons])

queue=load('race_city_visual_review_queue')
for q in queue:
 if q['people']=='Dragonite':q.update(authority='User approved the presented Valyrian/Dragonstone reference blend, including Dragonmont mountain interiors and book-world architectural illustration.',status='Reference direction approved; original concept, final materials and runtime art still to review',reference_chapter='51-Dragonite-Valyrian-Architecture-References.md')
save('race_city_visual_review_queue',queue)
homes=load('dragonite_homeland');homes[0]['interior_direction']='Homes and civic spaces also extend inside the mountains, linked to exterior ridge terraces. Use the selected Valyrian/Dragonstone reference family and book material; preserve original lore.';save('dragonite_homeland',homes)
assets=load('asset_requirements')
for a in assets:
 if a['id']=='ASSET_R08':
  a['look']='User-selected Valyrian/Dragonstone architectural influence: monumental native stone, sculptural draconic forms, occupied ridge terraces and linked mountain interiors. Chapter 51 governs reference use.'
  a['status']='Architectural reference family selected; final original concept, material treatment and runtime module not yet approved.'
save('asset_requirements',assets)

doc='''# Dragonite architecture: screen and book references

**Reference direction approved by Tyler on October 17, 2026**, after reviewing the presented Dragonmont interior and book-world Dragonstone references. This approves the architectural direction; original concepts, final materials and gameplay blockout remain the next visual acceptance steps.

Tyler selected Game of Thrones and ancient Valyrian/Dragonstone architecture as the visual reference for the Dragonite mountain homeland, then explicitly added book references and inhabited spaces inside the mountains. The user-selected ridge/valley arrangement remains. This chapter defines the architectural influence; it does not change the dragon model, Dragonite ancestry, level progression or chaos-bound threat.

## The resulting direction

Build a living mountain city with monumental dark native stone, sculptural towers and large openings joined to the rock. Some homes and public terraces sit outside; occupied halls, galleries, households and workshops continue within the ridge. A few wing/rib/crest-like structural rhythms provide identity without turning every household into a dragon statue. Public grounded circulation, warm domestic rooms, readable light and ordinary work make the city usable and inhabited.

Keep cinematic 3D material depth. Illustrations inform shapes and composition, not a painted rendering requirement. The screen Valyria model's pale physical material is also not a mandate for the game's final palette. Compare original material samples before producing the full city. The Dragonite and dwarven interiors may share tested construction methods while retaining distinct architectural languages.

## What was actually researched

'''
for r in refs:
 doc+='### '+r['name']+'\n\n'+r['medium']+' — '+r['creator']+'. ['+'Open source]('+r['url']+').\n\n'+r['verified']+' '+r['takeaway']+'\n\n**Our use:** '+r['application']+' **Boundary:** '+r['limit']+'\n\n'
doc+='''## Original adaptation brief

'''
for _,area,text in features:doc+='- **'+area+':** '+text+'\n'
doc+='''
## Evidence and production boundaries

Official samples, author/artist commentary, publisher descriptions and production portfolios were reviewed. Complete editions of The World of Ice & Fire, Fire & Blood and The Rise of the Dragon were not available for a full page-by-page reading in this pass. Catalog entries are marked accordingly; do not cite unseen passages as verified. Exact quotations and copied book text are unnecessary for the original design brief.

The sources are external references, not approved redistributable game assets. Remote preview URLs and creator links are saved; no artwork is downloaded into the package. If an image host blocks a preview, open the named creator/source page. A final original city concept, interior blockout, lighting sample and gameplay check still precede finished asset production.

[Visual reference viewer](Dragonite-Reference-Review.html), [source records](data/dragonite_architecture_references.csv), [architectural requirements](data/dragonite_architecture_brief.csv), [shared interior production notes](52-Mountain-Interior-Production-Journal.md), and [ridge placement](50-Dragonite-Ridge-Homeland.md).
'''
(R/'51-Dragonite-Valyrian-Architecture-References.md').write_text(doc,encoding='utf-8')

doc='''# Mountain interior production journal and shared workflow

Tyler noted that keeping production notes has helped and wants the Dragonite and dwarven mountain work to benefit from the same learning. This is a project journal scaffold and implementation method, not an update to assistant memory and not a claim that the new interiors have already been built.

Use one technical pipeline for entrances, interior shells, collision, public navigation, light/weather boundaries, imports and measured performance. Preserve separate cultural forms, domestic detail, signs, materials and sound for each city. The existing dwarven Great Gate/interior kingdom relationship remains; no final kingdom name is assigned here.

## Representative pilots before repetition

'''
for _,n,a in pilots:doc+='- **'+n+':** '+a+' Status: not run.\n'
doc+='\n## Working notes\n\n'
for _,s,n in lessons:doc+='### '+s+'\n\n'+n+'\n\n'
doc+='''## Record each real lesson

For each attempted pilot or fix record: job and build revision; related design requirement; expected result; exact source/export/scene paths; tools/settings actually used; failure reproduction; before/after gameplay evidence; measurements; accepted fix; remaining limitations; reviewer and next reusable instruction. Keep failed attempts so another maker does not repeat them. Never replace a measured value with an unsupported target.

Asset makers deliver their own notes with the existing file manifest. The asset manager links those notes to the register; the build lead owns shared integration; independent review checks the representative module before its method spreads to a city-wide batch. Nonblocking feedback stays queued until the maker's agreed delivery milestone.

[Pilot records](data/mountain_interior_pilots.csv), [technical notes](data/mountain_interior_production_notes.csv), [Dragonite reference brief](51-Dragonite-Valyrian-Architecture-References.md) and [overall production workflow](48-Build-Orchestration-and-Asset-Management.md).
'''
(R/'52-Mountain-Interior-Production-Journal.md').write_text(doc,encoding='utf-8')

payload=json.dumps(dict(images=images,refs=refs),ensure_ascii=False).replace('</','<\\/')
viewer='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Dragonite architecture references</title><style>body{background:#152025;color:#eef0e6;font:17px system-ui;margin:0}header,main{max-width:1180px;margin:auto;padding:24px}h1,h2{color:#e5c894}a{color:#bce6e1}article{background:#23343a;padding:20px;margin:20px 0;border-left:4px solid #ac91a4}img{width:100%;max-height:700px;object-fit:contain;background:#0f171c}p{line-height:1.6}small{color:#c4cdcc}.refs{display:grid;grid-template-columns:repeat(auto-fit,minmax(260px,1fr));gap:12px}button{font:inherit;background:#425b61;color:white;border:0;padding:10px}</style><header><h1>Dragonite mountain architecture</h1><p>Selected reference family: Game of Thrones / House of the Dragon, Valyrian and Dragonstone architecture, with book material. Keep our ridge layout, occupied mountain interiors, exact dragon model and original lore.</p><p>These are reference artworks. Their painted/model finish does not replace the cinematic 3D game target.</p><a href="51-Dragonite-Valyrian-Architecture-References.md">Detailed brief</a> · <a href="52-Mountain-Interior-Production-Journal.md">Interior production notes</a></header><main><div id="images"></div><h2>Sources and evidence boundaries</h2><div id="sources" class="refs"></div></main><script>const D=PAYLOAD;function node(t,s){let x=document.createElement(t);x.textContent=s;return x}function link(label,url){let a=node('a',label);a.href=url;a.target='_blank';a.rel='noopener';return a}for(let r of D.images){let a=node('article','');a.append(node('h2',r.name));let im=document.createElement('img');im.src=r.image_url;im.alt=r.name+' — '+r.credit;im.loading='lazy';im.onerror=()=>{im.replaceWith(node('p','Preview unavailable from this image host. Open the artwork or creator link below.'))};a.append(im,node('p',r.role),node('small',r.credit),node('p',''));a.lastChild.append(link('Open image',r.image_url),document.createTextNode(' · '),link('Creator/source',r.source_url));document.querySelector('#images').append(a)}for(let r of D.refs){let a=node('article','');a.append(node('h2',r.name),node('p',r.medium),node('p',r.verified),node('p',r.application),node('small',r.limit),node('p',''));a.lastChild.append(link('Open source',r.url));document.querySelector('#sources').append(a)}</script></html>'''.replace('PAYLOAD',payload)
viewer=viewer.replace('<style>','<style>*{box-sizing:border-box}article{min-width:0;overflow-wrap:anywhere}img{max-width:100%}body{overflow-wrap:anywhere}')
(R/'Dragonite-Reference-Review.html').write_text(viewer,encoding='utf-8')
for name in ['50-Dragonite-Ridge-Homeland.md','48-Build-Orchestration-and-Asset-Management.md']:
 p=R/name;t=p.read_text(encoding='utf-8')
 if '\n## Selected architectural references and shared interior method\n' not in t:p.write_text(t+'\n## Selected architectural references and shared interior method\n\nThe user chose Valyrian/Dragonstone influences, including book sources, and occupied mountain interiors. [Chapter 51](51-Dragonite-Valyrian-Architecture-References.md) records the references and original adaptation. [Chapter 52](52-Mountain-Interior-Production-Journal.md) records the shared Dragonite/dwarven interior workflow and unrun pilot checks; no technical method is called proven before gameplay verification.\n',encoding='utf-8')
print(f'Dragonite architecture: {len(refs)} evidence-labeled references, {len(features)} design requirements, {len(pilots)} unrun interior pilots and {len(lessons)} production-note entries.')
