"""Give native resources/species authored names while preserving all stable data IDs."""
from pathlib import Path
import csv,json,re

R=Path(__file__).parent;D=R/'data'

def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    if not isinstance(rows,list) or not rows or not all(isinstance(x,dict) for x in rows):return
    keys=list(dict.fromkeys(k for x in rows for k in x))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        for x in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in x.items()})

# Permanent authored names are tied to IDs, not chosen again on each regeneration.
names={
'WOODCUTTING':(
 ['River Willow','Reedwood','Ironbark','Mist Cedar','Mire Cypress','Canopy Heartwood','Deepgrain','Ash Pine','Cloudwood','Dawn Willow'],
 ['Thaelun','Oruvai','Kharven','Lysari','Veshura','Aelvori','Druvak','Zharuun','Eshavai','Vaeloran']),
'MINING':(
 ['River Copper','Hill Tin','Red Iron','Blue Iron','Mire Silver','Root Quartz','Deep Brass Ore','Embersteel Ore','Storm Nickel','Dawnstone'],
 ['Veyrite Ore','Neralith Ore','Kharzite Ore','Osvyrite Ore','Ilyrith Ore','Shaerite Ore','Drovant Ore','Zhaurite Ore','Evarite Ore','Aunoryth Ore']),
'SMITHING':(
 ['Copperwork','Bronzework','Ironwork','Tempered Ironwork','Silverwork','Quartzsteel','Deep Brass','Embersteel','Storm Alloy','Dawn Alloy'],
 ['Veyrite','Neralith','Kharzite','Tempered Osvyrite','Ilyrith','Shaerite','Drovant','Zhaurite','Evarite','Aunoryth']),
'GEMCUTTING':(
 ['River Agate','Moss Jasper','Ember Carnelian','Mist Opal','Tide Sapphire','Root Emerald','Vault Amethyst','Ash Garnet','Cloud Diamond','Dawn Prism'],
 ['Aerul','Senovar','Vyrash','Ilyss','Norvane','Thaevin','Druvess','Zhaviel','Eshyra','Auroven']),
'FISHING':(
 ['Brookfin','Reed Perch','Copperbelly','Mist Eel','Glassfin','Rootscale','Deep Lanternfish','Ash Salmon','Cloud Ray','Starwake'],
 ['Uvren','Kelashi','Voruun','Ilveth','Shaelun','Naravai','Drovik','Zhurali','Eshorin','Auveth']),
'FORAGING':(
 ['Dewleaf','Reedmint','Coppercap','Mistflower','Mirewort','Root Sage','Cave Thyme','Ash Saffron','Cloud Lichen','Dawn Bloom'],
 ['Velani','Soravel','Kireth','Oshal','Ylvora','Thaeril','Druvani','Zharessa','Eshali','Auvira']),
'FARMING':(
 ['Field Bean','Reed Rice','Copper Squash','Mist Berry','Lake Lotus','Canopy Plum','Cave Tuber','Ash Pepper','Cloudfruit','Dawn Grain'],
 ['Nerali','Kelovar','Vashori','Ilyren','Omalu','Thaelora','Drovashi','Zhavari','Eshavel','Aunali']),
'CRAFTING':(
 ['Fieldwork','Reedwork','Hardwood Work','Stonework','Lakework','Livingwood Work','Vaultwork','Ashwork','Cloudwork','Concord Work'],
 ['Teral','Orushan','Kharvel','Lysovar','Veshan','Aelvar','Druven','Zharal','Eshvar','Vaelun']),
'HUNTING':(
 ['Brush Hide','Reed Hide','Ironback Hide','Mist Pelt','Mire Scale','Canopy Chitin','Deep Plate','Ash Leather','Cloud Feather','Dawn Carapace'],
 ['Ruvashi Hide','Kelvran Hide','Kharusk Hide','Lysarel Pelt','Veshuk Scale','Aelkir Chitin','Druvok Plate','Zharvak Leather','Esharu Flight Filament','Vaelkir Carapace']),
'FIREMAKING':(
 ['Dry Kindling','Reed Char','Hardwood Charcoal','Cedar Coke','Mire Peat Brick','Root Resin Briquette','Deep Kiln Coke','Ashheart Fuel','Stormglass Heater','Concord Heatcell'],
 ['Thaelun Kindling','Oruvai Char','Kharven Charcoal','Lysari Kiln Fuel','Veshura Fuel Brick','Aelvori Resin Briquette','Druvak Kiln Fuel','Zharuun Heatstone','Eshavai Heater','Vaeloran Heatcell']),
'COOKING':(
 ['Brook Stew','Reedleaf Wrap','Travelers Pot','Mist Broth','Lake Feast','Canopy Platter','Deep Hearth Pie','Ash-Spice Roast','Cloudfruit Supper','Homecoming Banquet'],
 ['Uvren Stew','Soravel Wrap','Voruun Travel Pot','Oshal Broth','Omalu Feast','Thaelora Platter','Drovashi Hearth Pie','Zhavari Roast','Eshavel Supper','Aunali Homecoming Banquet'])}

creature_names=['Ruvashi','Varesh','Khorvask','Oruveth','Vharok','Zhessik','Zhesvara','Ilkareth','Omalvorn','Aelkir','Aelkora','Veyrusk','Druvok','Druvoth','Vaelkir','Orvath','Zharvak','Zharveth','Esharu','Esharuun','Tervuun','Vareshan','Osvarek','Veshuk','Ilurin']
creature_old=['Brushrunner','Lantern Wolf','Quarry Mauler','Cistern Maw','Briarback','Vent Strider','Vent Matriarch','Causeway Stalker','Junction Leviathan','Canopy Broodkeeper','Rootwatch Colossus','Glassback','Vault Burrower','Hollowhorn','Avalanche Roc','Hoard Dragon','Ash Kilnback','Embermaw Ancient','Storm Roost Dominant','Crown of Storms','Bracken-Tusk','Lantern Maw','Steamcrest','Mire Crown','Ripple Newt']
mapping={old:new for old,new in zip(creature_old,creature_names)}
mapping.update({old:new for oldlist,newlist in names.values() for old,new in zip(oldlist,newlist)})
# Earth species/material compounds outside the primary family label also get replaced.
mapping.update({'Copper Regulator':'Veyrite Regulator','Reed Wick':'Oruvai Wick','Reed Feed':'Kelovar Feed','Brush Feed':'Nerali Feed'})
mount_old=['Hearthhorn','Reedskimmer','Canopy Hart','Basalt Ram','Glasswing Courser','Ashstrider','Cloudwing','Roadwalker']
mount_names=['Tharuun','Orushai','Aelruun','Kharuun','Ilyvar','Zharukai','Eshavorn','Varushi']
mapping.update(dict(zip(mount_old,mount_names)))
mapping['Brass Finch']='Tessik'
for band,word in enumerate(['Bankside','Reed','Ironbark','Mist','Lake','Canopy','Vault','Ash','Cloud','Concord'],1):
    for suffix in ['Fiber','Cloth','Leather','Elemental Arrow Bundle']:
        mapping[word+' '+suffix]=names['CRAFTING'][1][band-1]+' '+suffix
pattern=re.compile(r'(?<![\w])(?:'+ '|'.join(re.escape(k) for k in sorted(mapping,key=len,reverse=True))+r')(?![\w])')
biomap={k.lower():v for k,v in mapping.items() if k in creature_old+mount_old or k in names['WOODCUTTING'][0]+names['FISHING'][0]+names['FORAGING'][0]+names['FARMING'][0]}
biopattern=re.compile(r'(?<![\w])(?:'+'|'.join(re.escape(k) for k in sorted(biomap,key=len,reverse=True))+r')(?![\w])',re.I)
def replace(t):return biopattern.sub(lambda m:biomap[m[0].lower()],pattern.sub(lambda m:mapping[m[0]],t))
def walk(v):
    if isinstance(v,str):return replace(v)
    if isinstance(v,list):return [walk(x) for x in v]
    if isinstance(v,dict):return {k:walk(x) for k,x in v.items()}
    return v

# Historical source snapshots/manifests are evidence. Do not rewrite them or claim they used today's names.
exclude={'native_resource_names','native_creature_names','native_mount_names','native_naming_rules','source_manifest','map_source_manifest','feeder_source_manifest'}
for p in sorted(D.glob('*.json')):
    if p.stem in exclude:continue
    old=json.loads(p.read_text(encoding='utf-8'));new=walk(old)
    if old!=new:save(p.stem,new)
for p in R.glob('*.md'):
    if not p.name[:2].isdigit():continue
    t=p.read_text(encoding='utf-8');new=replace(t)
    if t!=new:p.write_text(new,encoding='utf-8')
atlas=R/'Map-Design-Atlas.html'
if atlas.exists():
    t=atlas.read_text(encoding='utf-8');atlas.write_text(replace(t),encoding='utf-8')

items=load('items')
for item in items:
    if item['id'].startswith('M_SMITHING_'):item['name']=names['SMITHING'][1][int(item['id'][-2:])-1]+' Stock'
    if item['id'].startswith('M_CRAFTING_'):item['name']=names['CRAFTING'][1][int(item['id'][-2:])-1]+' Assembly Kit'
save('items',items)

wood_traits=[
'Pale segmented trunks carry broad layered fan leaves. Long inner fibers make the permitted young growth flexible; keep enormous civic and canopy trees intact.',
'Bundled stems grow from submerged anchor plates; folded sail-shaped leaves open above shallow water. Harvested mature stems split into light structural ribs.',
'Interlocking shell ridges protect a dark close-grained core. Roots grip broken slopes; marked smaller growth supplies dense timber.',
'High branches bear overlapping translucent leaf cups that shed mist into root hollows. The timber remains light for its span.',
'Wide breathing collars surround the lower trunk above seasonal floodwater. Mature outer roots leave resilient water-resistant fibers.',
'Large layered leaves shift toward light along articulated stalks. Permitted fallen limbs supply long-grained stock; never cut the World Tree.',
'Low spreading stems follow mineral-lit cavern margins. Broad absorbent fans and shallow anchor webs explain the cave-edge habitat.',
'Thick folded outer tissue shelters moist inner channels from hot winds. Only cooled, permitted stands provide the dense resinous stock.',
'Flexible root webs span sheltered high ledges; small folded leaf sails spill excess wind. The grain bends before splitting.',
'Alternating luminous and dull leaf surfaces mark mature rings. Rare managed growth supplies precise late-work timber without implying universal miracle power.']
resources=[]
for skill,(oldlist,newlist) in names.items():
    for n,(old,new) in enumerate(zip(oldlist,newlist),1):
        iid=f'M_{skill}_{n:02}';item=next(i for i in items if i['id']==iid)
        description=wood_traits[n-1] if skill=='WOODCUTTING' else {
          'MINING':'Native mineral deposit used in the corresponding prepared stock; its extraction, work heat and recipes follow this item ID, not an assumed Earth-metal property.',
          'SMITHING':'Prepared native mineral stock. This material is not simply Earth metal under a renamed label; final alloy behavior follows the defined recipes and tested game balance.',
          'GEMCUTTING':'Native crystal with an Anima response selected for the current enhancement band. Color alone is not the identification cue.',
          'FISHING':'Native aquatic species; use the regional aquatic habitat and a bespoke silhouette rather than importing an Earth fish model as its final design.',
          'FORAGING':'Native harvestable growth; mature part, visible identifying features and regrowth belong in the plant art and harvest record.',
          'FARMING':'Cultivated native food growth; its crop form, irrigation and harvest are authored for this world, not inferred from the replaced Earth crop.',
          'CRAFTING':'Prepared assembly kit with a functional component description; this is an artisan recipe family, not a biological species.',
          'HUNTING':'A prepared product from a native animal lineage. Source anatomy, lawful handling and habitat must match the creature record before final spawning.',
          'FIREMAKING':'Prepared fuel or heat apparatus using the matching native plant/material family. The readable suffix describes its use.',
          'COOKING':'An in-world dish using native ingredients. A readable food-preparation word explains its form without introducing an Earth species.'}[skill]
        resources.append(dict(id='NAME_'+iid,item=iid,name=item['name'],family=skill,material_band=n,former_draft_label=old,description=description,authority='Authored replacement under Tylers October 17 original-world naming instruction',reference='33-Native-Names-and-Materials.md'))
save('native_resource_names',resources)

creatures=load('creatures')
creature_rows=[]
for i,c in enumerate(creatures):
    c['name']=creature_names[i]
    c['species_name']=creature_names[i]
    c['former_draft_label']=creature_old[i]
    c['naming_reference']='33-Native-Names-and-Materials.md'
    c['art_rule']='Design native anatomy from this ecological role; former draft labels are migration references, not instructions to copy an Earth animal.'
    creature_rows.append(dict(id='NAME_'+c['id'],creature=c['id'],name=c['name'],former_draft_label=creature_old[i],ecological_role=c['role'],story_identity='Same existing encounter and creature ID; naming does not create a replacement boss or change an approved outcome.'))
save('creatures',creatures);save('native_creature_names',creature_rows)
mounts=load('mounts');mount_rows=[]
for m in mounts:
    n=int(m['id'][-2:])-1;m['name']=mount_names[n]
    mount_rows.append(dict(id='NAME_'+m['id'],mount=m['id'],name=m['name'],former_draft_label=mount_old[n],use=m['type'],rule='Native species identity; preserve this existing mounts travel, acquisition and license role.'))
save('mounts',mounts);save('native_mount_names',mount_rows)
save('native_naming_rules',[
dict(id='NAME_RULE01',rule='Use authored native names for plants, animals, ores, crystals and their resource products. Do not pass Earth species or Earth mineral names off as native lore.'),
dict(id='NAME_RULE02',rule='Retain readable functional words such as timber, ore, hide, stock, stew and workbench. Skill, class and interface names already approved remain intact.'),
dict(id='NAME_RULE03',rule='Stable item, creature, quest and recipe IDs do not change. Source snapshots and former draft labels are history, not current player-facing names.'),
dict(id='NAME_RULE04',rule='A new name is not enough for a final asset: give native life coherent anatomy, habitat, behavior and material uses. Naming alone does not finish every biology or art record.'),
dict(id='NAME_RULE05',rule='Preserve approved personal names, peoples, places and Anima lore. Do not rename Salarn, Ashkarath, Mother, Bartle, classes or existing cities as a side effect.'),
dict(id='NAME_RULE06',rule='Currency denomination fields remain technical accounting identifiers in this pass; do not infer that their names establish the worlds geology.')])

doc='''# Native names and materials

Tyler established on October 17 that the world's native life and resources need their own names. Earlier Earth-derived plant, animal and mineral labels were draft stand-ins. These records replace them while retaining the IDs that connect gathering, vendors, crafting, equipment, skills, habitats and quests. Source snapshots retain their historical wording.

## Naming and readability

Thaelun is the first timber source, Veyrite is the basic mineral and prepared stock, Aerul is the first cut crystal, Uvren is the first aquatic catch, Velani is a first foraged growth and Nerali is a cultivated food. These are authored names for this setting, not claims about real biological or mineral classifications. Readable descriptions explain what a material does. A player should see a name and a role, not have to memorize a glossary before making a bench.

Functional words such as workbench, timber, ore, stock, hide, stew and assembly kit remain useful. Approved class and skill names, peoples, established personal names and places remain intact. A named resource does not imply a new profession or force the player to train every supporting skill before proceeding with the story.

## First personal workbench example

The current design recipe makes one **Teral Workbench** at Crafting 9 from **four Thaelun timber**, **one Veyrite Stock** and **one Teral Assembly Kit**. A family bench or free public town bench supplies the station. Making the assembly kit uses two further Thaelun timber and one Veyrite Stock. Therefore making everything from prepared stock totals six timber and two stock, without double-counting the kit. Ore and fuel requirements apply only if the player chooses to make that stock rather than buy it. Values and timing remain balance targets.

Thaelun has pale segmented trunks, layered fan leaves and flexible internal fibers. Veyrite belongs to the setting's native geology. Its work properties follow the fictional material and recipe design; it is not automatically copper with a changed label. Native crystal responses also belong to Anima lore rather than Earth's gem folklore.

## Creature identity and continuity

The quarry encounter is now **Khorvask**, the territorial excavator previously labeled Quarry Mauler. **Oruveth** is the burrowing scavenger previously labeled Cistern Maw. **Vharok** is the established smoke-driven forest animal previously called Briarback. **Tervuun** is the separate optional wilderness hunt formerly labeled Bracken-Tusk. They keep their creature IDs, narrative roles and outcomes. No extra bosses, duplicate hunts or new divine origins are introduced by renaming.

The old label is retained only as migration history. New dialogue, item labels and creature displays use the new name with a short useful description. An early traveler need not know a species name before observing it; the journal can say “unidentified large excavator” until a knowledgeable person identifies it.

## Material and species references

The [native resource catalog](data/native_resource_names.csv) covers 110 names across timber, mining, smithing, crystals, fishing, foraging, crops, assembly, hunting products, fuel and food. The [creature name catalog](data/native_creature_names.csv) covers the 25 existing creature families and the [mount names](data/native_mount_names.csv) cover eight travel species. Former draft names are explicit historical fields, not extra available resources. [Naming rules](data/native_naming_rules.csv) govern further authoring.

Each species still needs a coherent final visual, anatomy and behavior contract fitted to its habitat. The ten timber families have distinct form descriptions. Other resources retain functional and ecological direction; naming this catalog does not substitute for the remaining detailed creature and plant art pass. That remaining work must not reintroduce Earth species by default.

## Early materials

| Work | First native family | Player use |
| --- | --- | --- |
| Woodcutting | Thaelun | Flexible timber for first structures and components |
| Mining | Veyrite Ore | Source material for native metal stock |
| Smithing | Veyrite Stock | Metal component stock for recipes |
| Crafting | Teral Assembly Kit | Prepared fittings and assembly parts |
| Gemcutting | Aerul | First native crystal family for enhancements |
| Fishing | Uvren | Aquatic food resource |
| Foraging | Velani | First identified wild harvest |
| Farming | Nerali | Cultivated native food |
| Firemaking | Thaelun Kindling | Prepared starter fuel |
| Cooking | Uvren Stew | Prepared meal from native ingredients |

Use [the opening continuity reference](32-Opening-Campaign-Continuity.md) for when these names appear in the family, workshop, quarry and waystation scenes. Recipe inputs remain ID-based so a display-name change cannot create a second item or strand an existing quest.
'''
(R/'33-Native-Names-and-Materials.md').write_text(doc,encoding='utf-8')
print('Native naming: 110 resource labels and 25 creature labels propagated by stable IDs; original source snapshots retained.')
