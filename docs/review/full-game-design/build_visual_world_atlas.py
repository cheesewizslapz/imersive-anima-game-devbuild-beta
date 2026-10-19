"""Read-only assembly of the existing game design into a separate visual-review atlas.

Never imports old catalog builders or writes to the game. Writes World-Visual-*
review deliverables, data/world_visual_* and the separate terrain-led wilderness
proposal beside the design package. Original source catalogs remain read-only.
"""
from pathlib import Path
import json, html, hashlib, re, base64, math, collections
from natural_wilderness_layout import build_layout

ROOT = Path(__file__).resolve().parent
DATA = ROOT / 'data'
def read(name):
    return json.loads((DATA / (name + '.json')).read_text(encoding='utf-8-sig'))
def index(rows):
    return {v['id']: v for v in rows}
def dump(name, value):
    (DATA / (name + '.json')).write_text(json.dumps(value, ensure_ascii=False, indent=2), encoding='utf-8')

SOURCES = [
 ('avatar','Avatar — official Pandorapedia','https://www.avatar.com/pandorapedia/helicoradian','Official flora entry consulted. Responsive alien vegetation provides a reference for discovery; our flora uses its own names and anatomy.'),
 ('hobbit','The Hobbit — publisher chapter excerpt','https://penguinrandomhousesecondaryeducation.com/book/?isbn=9780345339683','Opening excerpt consulted for comfortable household specificity. Domestic attention informs our own homes; no copied Hobbit architecture or cultural canon.'),
 ('ac','Assassin’s Creed — Discovery Tour','https://www.ubisoft.com/en-us/game/assassins-creed/discovery-tour','Official daily-life research approach: examine work, households and civic activity as well as landmarks.'),
 ('acbook','Discovery Tour — official topic list','https://static2.cdn.ubi.com/gamesites/assassinscreed/discoverytour/DTAG_Tours_List_Overview_English.pdf','Official topic overview consulted for household, food/economy and civic research coverage.'),
 ('rivendell','Wētā Workshop — Rivendell environment','https://www.wetanz.com/rivendell-environment-placeholder','Official environment reference for graceful built form in a natural setting. Reference candidate, not approval of a new elven concept.'),
 ('dwarf','Wētā FX — The Rings of Power','https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power','Production account consulted: occupied cavern scale, dwellings, water and animated inhabitants. Existing approved dwarven direction.'),
 ('erebor','Wētā Workshop — Front Gate to Erebor','https://www.wetanz.com/us/front-gate-to-erebor','Existing approved chapter 53 reference: monumental mountain entrance and guardian sculpture.'),
 ('valyria','Beth Elen Roberts — House of the Dragon','https://www.bethelenroberts.com/houseofthedragon','Existing chapter 51 creator research for differentiated districts and mountain architecture. Do not copy the radial layout.'),
 ('dragonstone','Ted Nasmith — Dragonstone','https://www.tednasmith.com/george-r-r-martin/dragonstone/','Existing chapter 51 book-world illustration reference for sculptural stone silhouettes. Painterly image is not our rendering style.'),
 ('martinbook','The World of Ice & Fire — official sample','https://georgerrmartin.com/world-of-ice-and-fire-sample/','Selected official text consulted for an inhabited mountain-seat network. No transfer of its families, conflicts or history.'),
 ('orc','Wētā design studio — Isengard','https://wetaworkshopdesignstudio.artstation.com/projects/2BQE4y','Creator gallery description checked; reference for formidable fortress mass. Individual image comparison is still a visual-review task.'),
 ('orthanc','Wētā Workshop — Orthanc','https://www.wetanz.com/us/orthanc','Official dark monumental stone reference. Our plateau city keeps its irregular terrain-led districts and huge gates.'),
 ('fish','Star Wars Databank — Otoh Gunga','https://www.starwars.com/databank/otoh-gunga','Official entry consulted for a submerged civic settlement and wet/dry transitions; retain our own city technology and lore.'),
 ('market','Star Wars Databank — Mos Espa','https://www.starwars.com/databank/mos-espa','Official settlement entry consulted as a reference for a varied inhabited trading crossroads; not a desert palette mandate.'),
 ('marvel','Marvel Studios Visual Dictionary — publisher','https://dk.com/products/9780241429464-marvel-studios-visual-dictionary','Publisher confirms Asgard coverage. Full book not accessed; use accessible previews rather than attributing unseen details.'),
 ('edda','The Prose Edda — public text','https://www.gutenberg.org/cache/epub/18947/pg18947-images.html','Selected passages consulted for divine halls, council, skilled craft and household wealth. Mythology is an influence, not game canon.'),
 ('diablo','Diablo IV — environment-art development','https://news.blizzard.com/en-us/article/23788294/diablo-iv-quarterly-updatemarch-2022','Official environment discussion consulted for weather, material wear, lighting and readable mood. Darker treatment belongs to danger spaces, not every town.'),
 ('hunt','Monster Hunter Wilds — Capcom development feature','https://blog.playstation.com/2024/08/20/monster-hunter-wilds-all-the-news-from-gamescom-opening-night-live/','Developer feature consulted for environment-shaped communities, food and optional hunt ecology. Preserve the user’s side-content-only hunt rule.'),
]
REF = {v[0]:dict(id=v[0],title=v[1],url=v[2],evidence=v[3]) for v in SOURCES}

# These details are original proposals under Tyler's instruction to fill routine
# visual decisions. They elaborate accepted directions, not new plot outcomes.
CULTURES = {
 'LIFE_HOME': dict(title='Woodland family home', palette=['#243d2b','#73894b','#bda171','#845f48','#9b78ad'],
  materials='Warm native timber with visible grain and repaired joints; rough practical stone beneath the house, woven cloth, dull worked metal and glazed household vessels.',
  arrival='A gate opens onto a small tended clearing. The home is comfortable and modest beside enormous growth; breakfast light and a half-packed bag establish a real life before the journey.',
  silhouette='Low irregular rooflines, deep sheltering eaves, a work lean-to and garden beds shaped around roots. Giant upper foliage dominates the view.',
  light='Filtered canopy sun and warm reflected kitchen light. Night is intimate: a handful of occupied windows and restrained lamps, with a navigable threshold.',
  vegetation='Overhead leaves and hanging growth match approved forest v02. Smaller cultivated beds use existing native resource identities. Preserve canopy gaps for light, not a premature World Tree view.',
  details=['Coat hooks at different heights and a scuffed family table','Useful pantry storage, drying provisions and covered water','A workbench with held tools, not decorative random clutter','A route from kitchen to garden and covered working area'],
  refs=['avatar','hobbit','ac'],approval='Approved family opening and forest; newly authored household dressing for review.'),
 'LIFE_FORD': dict(title='Warm woodland trading life', palette=['#385341','#c3a77b','#946a48','#76688b','#d8bd79'],
  materials='Maintained timber, patched stone footings, worn woven awnings, darkened workshop metal and planted boundary edges. Surfaces keep cinematic depth and natural roughness.',
  arrival='First notice the immense local trees above the streets. Market voices and work sounds arrive next; Bartle’s recognition gives this strange place a welcoming human scale.',
  silhouette='Uneven roof heights and offset garden lanes around the ford. Workshops have useful side yards; homes are not all copies of the inn.',
  light='Leaf-filtered daylight catches awnings and open workrooms. Evening windows and kitchen smoke make the return to town feel welcoming without lighting the whole forest.',
  vegetation='Giant trees punctuate occupied plots; native groundcover, edible garden beds and damp riverside growth leave public routes clear.',
  details=['Loaded carts with destination marks and secured loads','Drying cloth below eaves, household pots and threshold wear','Cooks preparing actual ingredients near clean stores','Personal shop repairs and neighborhood benches facing work'],
  refs=['avatar','hobbit','ac'],approval='Forest, maintained town tone and canopy-first arrival approved; material sample and exact construction remain review proposals.'),
 'LIFE_DEPOT': dict(title='A dependable working road stop',palette=['#6f7157','#a29472','#514e42','#b4a677','#e0bd78'],
  materials='Weathered heavy timber, braced native stone, covered cargo cloth, rubbed handrails and practical metal fittings. New repairs sit visibly beside older work.',
  arrival='A long road widens into a working yard. Carriers unload under shelter while a duty worker keeps a clear lane through; the depot feels useful before its older passages become a mystery.',
  silhouette='Long low roofs, staggered loading shelters and a watch structure; protected crew spaces stand apart from heavy cargo and lower-hall access.',
  light='Broad daylight at the loading frontage, warm lamps under deep roofs and a quieter chain of wayfinding lights after dark.',
  vegetation='Hard-worn working ground with native growth beyond drainage margins. Keep vegetation away from moving loads, while the wider giant woodland still frames the road.',
  details=['Crew hooks and individual belongings above bunks','Load tallies paired with the actual stored goods','A separate drying room and wash area','Maintained lamps, spare fittings and a kitchen for late arrivals'],
  refs=['ac','acbook','hobbit'],approval='Long depot layout and existing rescue story retained; new work and domestic staging proposed.'),
 'LIFE_CONFLUENCE':dict(title='A city of meetings and exchange',palette=['#697e73','#b9a78b','#775f51','#658694','#ba915b'],
  materials='Several construction traditions joined through real use: stone civic fronts, timber galleries, cloth markets, working quays and repaired shared infrastructure.',
  arrival='After the road, layers of roofs, quays and moving people reveal a regional city. Arrivals flow into service yards while the street ahead opens toward guild and market activity.',
  silhouette='Uneven quarters following roads and water; a few civic landmarks orient the player above ordinary roofs. Cultural influences mingle on the same useful streets.',
  light='Open civic daylight, shaded market passages and brighter waterfront reflection. At night, lit public routes lead past quieter homes to inns and duty services.',
  vegetation='Household plots, courtyard trees and working river margins. Greenery softens the dense city but does not turn every street into a garden exhibit.',
  details=['Goods arriving, being counted, worked and displayed','Public notices placed where crews actually gather','Shared kitchens and wash courts between homes','Different clothes, meals and greetings without disconnected racial theme parks'],
  refs=['market','ac','acbook'],approval='Diverse regional-city role and irregular quarters established; detailed art proposed.'),
 'LIFE_STILLWATER':dict(title='Quiet stilt streets above a hidden inhabited world',palette=['#37696e','#79a8a0','#7a8e75','#c4c6ac','#aa8bbd'],
  materials='Above: worn wet timber, woven screens and tied landing fittings. Below: older layered stone, living organic surfaces, sealed visitor furniture and translucent enclosure light.',
  arrival='An ordinary working stilt town gives little hint of what lies below. Trusted descent gradually exposes neighborhood after neighborhood rather than a single isolated room.',
  silhouette='Offset platforms on the surface; branching chambers, galleries and wet routes below. Frame deeper lights through openings so the underwater scale unfolds.',
  light='Surface sky and water reflections above. Below, softer filtered water light and local warm occupied rooms keep faces and exits readable.',
  vegetation='Shoreline growth gives way to maintained aquatic gardens and wilder outer water. Preserve clear separation between garden cultivation and wildlife habitat.',
  details=['Wet goods arriving in a separate cargo gallery','Dry guest rooms with practical beds and sealed stores','Community performance alcoves and household tables','Water maintenance visible outside ceremonial spaces'],
  refs=['fish','acbook'],approval='Selected lake, stilt town and concealed network approved; depth, enclosure treatment and visual sample remain to verify.'),
 'LIFE_ELF':dict(title='An older city embraced by a living giant',palette=['#84988a','#c2c4a5','#5b7a59','#8d779f','#9abdc0'],
  materials='Flowing carved native stone and living wood, weather-softened old masonry, hanging gardens, fine cloth and restrained Anima inlay with material depth.',
  arrival='Reach grounded old streets before ascending. Roots cross older courtyards; lift terminals and distant occupied branches gradually reveal how people inhabit the tree.',
  silhouette='Graceful but load-bearing arches below, later supported branch houses above; hanging gardens and public platforms follow the installed tree rather than replacing its form.',
  light='Soft daylight in the older courts, layered canopy light higher up and small pools of Anima wayfinding at night. Glow outlines useful form instead of flooding every surface.',
  vegetation='Cultivated hanging plants, large established root systems and tended channels; attach growth to actual surfaces and keep public circulation legible.',
  details=['Lift passengers with goods and personal destinations','Garden caretakers measuring channels rather than waving at plants','Domestic balconies, drying textiles and communal kitchens','Old stone damage preserved beside newer supported woodwork'],
  refs=['rivendell','avatar','acbook'],approval='Flowing stone, living wood, gardens and soft light accepted in conversation; installed tree and old-city relationship preserved.'),
 'LIFE_CRADLE':dict(title='A living service cavern around Mother',palette=['#273d49','#637f8a','#8aa9ab','#a78c75','#93bfc1'],
  materials='Existing void-glass identity, worked cavern rock, repair seams and controlled mechanical surfaces. Clean service bays contrast with visibly damaged historical sections.',
  arrival='An upper threshold opens onto a large occupied working void. Movement and quiet signals reveal Mother’s scale before close contact; useful service wings remain readable.',
  silhouette='Asymmetric upper reception, an overlook and lower regulation spaces around Mother. Leave deployment volume separate from visitor circulation.',
  light='Sparse service light traces safe routes; repairs and attention appear as local changes, not constant triumphant neon. Faces and essential work remain visible.',
  vegetation='Sparse growth only where existing conditions support it. Avoid random cave plants on active machinery; clean water and food belong in visitor areas.',
  details=['Repair histories beside actual service stations','Small units returning damaged parts and receiving attention','Visitor rest and tool stores apart from deployment lanes','Old marks and controlled temporary repairs'],
  refs=['ac','diablo'],approval='Mother identity and service-cavern function established; this extends environmental storytelling without redesigning her.'),
 'LIFE_DWARF':dict(title='A vast mountain kingdom built to work and live',palette=['#5c6770','#aaa68e','#9b794c','#744f3b','#c8a06b'],
  materials='Precisely carved native stone, engineered joints, heavy worked metal, decorative geometric craft and warm household materials. Fine wear records generations of use.',
  arrival='A monumental mountain entrance and enormous original statues lead into a much larger inhabited interior: avenues, water, bridges, distant homes and working levels.',
  silhouette='Grand load-bearing piers and long useful avenues connect finer side galleries. Scale changes from gateway to workshop to family room without making every room a throne hall.',
  light='Shafts of admitted daylight where terrain allows, warm domestic windows, controlled forge heat and distinct public-route light. The city stays readable beyond the entrance.',
  vegetation='Planned growing spaces near suitable light and water; food supply and ventilation are visible infrastructure, not assumed magic solving every domestic need.',
  details=['Lifts carrying materials on a route separate from rest areas','Forge teams and small ancestral fittings side by side','Household galleries with kitchens, wash spaces and personal ornament','Water channels, ventilation and visible maintenance access'],
  refs=['dwarf','erebor','martinbook','acbook'],approval='Rings of Power occupied kingdom plus Hobbit gate/statues selected; final original artwork and terrain fit still to review.'),
 'LIFE_DRAGONITE':dict(title='Sculptural mountain homes above a hostile valley',palette=['#4c5059','#84848c','#a99b84','#654a48','#c2a06f'],
  materials='Dark native mountain stone sculpted into halls and terraces, weathered exterior faces, warm interior surfaces, metal fittings and protected textiles.',
  arrival='Public switchbacks reveal occupied ledges and large entrances cut into the ridge. The valley’s threatening scale remains visible from protected viewpoints without becoming a normal residential route.',
  silhouette='Valyrian/Dragonstone-inspired sculptural mass merges with rock. Restrained wing, rib and crest rhythms identify important buildings; everyday homes have their own simpler shapes.',
  light='Raking mountain light across exterior carving; warm recessed households and shielded path lamps at night. Keep danger-space effects separate from city lighting.',
  vegetation='Weather-tough native plants on ledges, sheltered household beds and sparse growth near exposed rock. Do not declare the whole range volcanic without evidence.',
  details=['Stores secured for wind and mountain weather','Warm rooms fitted to established Dragonite anatomy','Carvers preparing memorials and useful household goods','Refuge provision and watch practices showing real respect for the hostile dragon'],
  refs=['valyria','dragonstone','martinbook'],approval='Western ridge and Valyrian/Dragonstone blend approved; Anima ancestry and hostile-dragon separation retained.'),
 'LIFE_ORC':dict(title='An imposing martial city in Fire Country',palette=['#3c4141','#726854','#967748','#754f45','#bea26d'],
  materials='Heavy volcanic stone, worked dark metal, reinforced gate mechanisms, heat-suited cloth and dusty sheltering plaster in household areas.',
  arrival='The supply approach leads toward an enormous gate with layered defenses. Watch positions and drill space make the city’s military force obvious before quieter inhabited courts appear within.',
  silhouette='Huge gates, strong walls, command structures and broad supply ways dominate the skyline. Irregular sheltered districts fit the plateau; no repeated small ring template.',
  light='Hard exterior daylight yields to covered shade. Forge glow and watch lamps punctuate night; residents’ homes have warmth without making the whole city an inferno.',
  vegetation='Heat-suited native growth around managed water and protected courtyards. Leave clear supply and emergency lanes in exposed ash-country approaches.',
  details=['Watch relief and actual equipment inspection','Loads moved from reserves toward lawful work and defense','Household markets, public meals and cared-for refuge rooms','Personal possessions that distinguish people beyond uniforms'],
  refs=['orc','orthanc','acbook'],approval='Tyler selected ominous martial presence, heavy fortification, huge gates and LOTR references; existing individual motives remain canon.'),
 'LIFE_ASGARD':dict(title='The glamorous City of Gods',palette=['#d0c7aa','#b9a16b','#8bacae','#72718e','#e0d6b9'],
  materials='Pale carved stone, finely worked gold accents, restrained crystal reflections, luxurious textiles, polished household objects and luminous inlay with controlled highlights.',
  arrival='Several inhabited riverward and cliff terraces build toward a broad capital reveal. Palace crowns, elegant bridges, water and occupied gardens establish an exceptional City of Gods.',
  silhouette='A city spanning the approved northern extent, with successive districts and major ceremonial forms above ordinary inhabited streets. Avoid a tiny palace-island standing in for a capital.',
  light='Rich warm reflection and clear pale silhouettes by day; soft inlay, glowing occupied halls and reflected garden water after dark. Bloom never erases detail or blinds the player.',
  vegetation='Lavish maintained gardens, shaded promenades and household planting, with visible crews, water routing and storage supporting their upkeep.',
  details=['Banquets supplied through kitchens and service passages','Fine craft arcades, musicians and household gardens','Ceremonial clothing with practical everyday alternatives','Ordinary laundry, maintenance and personal homes alongside divine grandeur'],
  refs=['marvel','edda','acbook'],approval='Marvel grandeur/glamorous lifestyles added by Tyler; broad approved footprint, Salarn history and ordinary Asgardian residents preserved.'),
 'LIFE_COALITION':dict(title='Shared work before the final operation',palette=['#6b796e','#998e74','#706c66','#a98862','#baa67c'],
  materials='Temporary timber and cloth shelter, practical native stone bases, secured tools and visibly different crews’ repaired equipment.',
  arrival='An organized preparation camp, busy with purposeful movement rather than a city pretending to be a tent circle. Care and rest are clearly sheltered from machinery.',
  silhouette='Offset work lanes and varied shelters around existing terrain; the shared kitchen and dispatch board orient arrivals without a palace-sized command tent.',
  light='Useful daylight and shielded evening work lights; medical rest stays calm. Keep hazardous carrier effects isolated from ordinary activity.',
  vegetation='Protect existing groundcover outside work lanes; keep water and drainage clear of dangerous machinery or spills.',
  details=['Crews signing out tools and returning them','Shared food prepared away from dust and chemicals','Resting workers and visible shift handovers','Rehearsal equipment with wear from safe repeated practice'],
  refs=['acbook','hunt'],approval='Existing joint-camp function retained; new activity dressing proposed.'),
 'LIFE_NERAVEL':dict(title='A second hidden lake civilization',palette=['#486e7b','#7fa6a7','#929d79','#b0b6a5','#8e8ca8'],
  materials='Ridge-side stilt timber and shoreline fittings above; submerged stone, living garden structures and carefully maintained dry civic rooms below.',
  arrival='A northern lake town sheltered beyond Asgard’s second western ridge. The submerged network reveals civic galleries, gardens and household streets distinct from Stillwater.',
  silhouette='Shoreline platforms remain modest beside the lake and ridge. Beneath them, layered living galleries extend through a local inhabited network, not a tunnel across the world.',
  light='Cool open water light and sheltered surface interiors; garden-filtered blue-green ambient light below with warm dry visitor rooms.',
  vegetation='More emphasis on maintained living gardens and local cultivation than Stillwater’s performance/visitor frontage. Preserve natural lake habitats outside occupied chambers.',
  details=['Garden harvests moved toward household stores','Civic attendants, cargo workers and visiting families','Separate wet and dry meal preparation','Shore residents maintaining ordinary trade without advertising secret city extent'],
  refs=['fish','acbook'],approval='User-selected northern lake and separate hidden city approved; exact depth and original enclosure design await review.'),
 'LIFE_FOREIGN':dict(title='Domestic history beneath impossible foreign forms',palette=['#696b70','#9f9888','#4f6570','#81695f','#8a9b9d'],
  materials='Old human masonry and domestic foundations interrupted by tall unfamiliar structural material, war damage and carefully recorded temporary repairs.',
  arrival='Recognizable worn thresholds and household remains make the foreign structures feel more unsettling. Investigation and safe work routes gradually reveal what happened.',
  silhouette='Tall impossible forms pass through the smaller surviving human fabric. Keep the skyline distinct from the functioning Sentinel service cavern.',
  light='Broken daylight, controlled practical work lights and shadowed depth, with clear routes and readable evidence even in dangerous areas.',
  vegetation='Selective native regrowth through abandoned domestic spaces; keep active machinery and protected evidence surfaces clear.',
  details=['An intact household object in a damaged context','Temporary braces placed for a visible structural reason','Recovery labels that identify custody and context','A route from former domestic spaces toward larger foreign intrusions'],
  refs=['diablo','acbook'],approval='Existing civic struggle and war-history direction preserved; archaeological dressing proposed.'),
 'LIFE_FIELD':dict(title='Purposeful wilderness and dangerous places',palette=['#4f6655','#8d9472','#8a8171','#667a83','#aca080'],
  materials='Local rock, native growth, water and only context-appropriate remains of work or travel.',
  arrival='The terrain, habitat and existing purpose of this site determine the first impression. Not every clearing receives a village or a fight.',
  silhouette='Large landforms and native growth orient travel; preserve meaningful open space and safe bypasses.',
  light='Local day/night and weather variation preserve navigation and readable encounter tells. Use stronger drama in authored danger spaces.',
  vegetation='Follow the existing biome and habitat record. New shapes remain native to the world and do not reuse Earth-species labels.',
  details=['Clear signs of the local activity or creature','A visible safe return or bypass','A useful view that does not spoil a protected reveal','Selective personal or work traces where history justifies them'],
  refs=['avatar','hunt','diablo'],approval='Existing terrain layout and activity purpose retained; visual treatment is a proposal.'),
}

# Each district has an individual centerpiece, activity and environmental detail.
DISTRICT_DETAILS = [
 ('Trade wagons beneath an immense tree arch','Porters separate arriving goods from departures','Cloth shade moves across stacked, marked loads'),
 ('Open workshop doors around offset yards','Ketta and Orla compare a real fitting between tasks','A protected rack shows finished work beside returned repairs'),
 ('Narrow garden lanes between maintained homes','Neighbors share cultivation, washing and household errands','Different planted thresholds distinguish families'),
 ('Homes above the damp working river edge','Residents dry gear and tend safe waterside access','Water marks and raised storage explain practical choices'),
 ('Deep-roofed receiving stores beside the depot road','Crews count supplies into matching storage bays','A clear loading lane stays free of loose props'),
 ('A protected bunkhouse frontage facing a shared kitchen','Workers wash, eat, mend clothing and change shifts','Personal hooks and varied bedding make each bunk occupied'),
 ('A braced yard with an unmistakable safe public edge','Repair crews check lamps, braces and loads','Lower-hall access is controlled without disguising its presence'),
 ('A civic approach opening toward the guild hall','Applicants practice while residents pursue ordinary civic business','Notice boards and seating sit along the real waiting route'),
 ('Quays and roofed stores forming a working water frontage','Carriers unload, sort and dispatch goods','Wet boots, tie points and high-water marks connect water to city life'),
 ('Overlapping cloth shade above irregular market lanes','Craft and food sellers share the street with returning customers','Stock changes by authored availability rather than random empty stalls'),
 ('Quieter planted courts behind busy city streets','Residents cook, mend and talk around useful shared spaces','Private thresholds and shared water mark neighborhood boundaries'),
 ('Arrival shelters with clear routes to stable and services','Crews transfer goods and visitors find their bearings','Wear and signs follow actual traffic, not decorative paths'),
 ('A modest surface landing and dry visitor threshold','Attendants receive people and sort dry provisions','Trust-based descent preserves the concealed scale'),
 ('Successive submerged household galleries','Families carry food and personal items along local routes','Warm dry rooms contrast with passing wet traffic'),
 ('Wet cargo frontage joining protected storage chambers','Goods transfer between aquatic carriers and dry shelves','Floor and threshold materials change where wet becomes dry'),
 ('Living gardens around a small performance space','Residents gather for an ordinary evening performance','Seats and access remain usable without erasing garden work'),
 ('Old masonry courts embraced by later roots','Garden and kitchen crews work beneath supported growth','Repairs show which stonework predates the tree'),
 ('A quiet witness and records frontage','Attendants help visitors use public records while restricted testimony stays protected','Personal reading light and custody shelves support actual work'),
 ('Root-lined market passages that remain wide enough to use','Carriers arrive from lifts with goods for lower-city traders','Stall brackets and drains adapt to the living structure'),
 ('Supported branch houses and hanging domestic gardens','Residents return from lifts to household porches','Drying cloth and garden tools give canopy homes everyday scale'),
 ('Upper service reception with a controlled view inward','Tilli handles bounded visitor work and commissions','Tools and information displays show specific current tasks'),
 ('A sheltered overlook facing Mother’s large working volume','Visitors and crews watch service without entering deployment lanes','Scale comes from movement and useful comparison objects'),
 ('Regulation galleries separated from household traffic','Service units inspect fittings and repair damaged systems','Warning boundaries protect real work space'),
 ('A mountain gate framed by enormous original guardians','Reception crews direct visitors toward public interior avenues','Threshold wear and cargo scale make the gate feel used'),
 ('Long engineered work avenues with connected side workshops','Forge crews, gem workers and carriers operate on distinct lanes','Load-bearing joints, vents and maintenance access remain visible'),
 ('Sheltered archive balconies above heavier work floors','Record keepers and engineers compare actual plans','Fine tools and old fittings reveal craft across generations'),
 ('Warm household galleries branching away from machinery','Residents share meals, wash and teach smaller craft','Doors and kitchen light break the vast cavern into lived-in homes'),
 ('Homes recessed into protected upper ledges','Households secure stores and use grounded public paths','Wind exposure changes shutters, screens and planted pockets'),
 ('Carved workrooms opening onto sheltered ridge terraces','Carvers prepare useful goods and memorial pieces','Waste and finished stock stay behind wind screens'),
 ('Lower refuge neighborhoods facing away from unsafe valley routes','Residents provision shelter and organize safe travel','Public routes visibly avoid the dragon encounter reserve'),
 ('An immense defended hold and commitments courtyard','Watch changes and command work share space with accountable supply records','Martial authority reads clearly without erasing residents'),
 ('Sheltered homes and refuge rooms behind the defenses','Households cook and Mazka’s refuge work protects ordinary lives','Water, shade and personal belongings show care in a harsh place'),
 ('Heavy workshops beside controlled reserves','Workers sign goods in and inspect equipment before dispatch','Useful stock and forge-clear lanes replace random weapon clutter'),
 ('Broad supply approach climbing toward the huge gate','Caravans queue, loads are checked and crews find shelter','The monumental gate is visible well before the entrance'),
 ('Riverward terraces building anticipation of the northern capital','Arrivals pass carriers, water attendants and inhabited streets','Glimpses of later palace crowns reward continued ascent'),
 ('Rich craft arcades and public city streets','Fine craftspeople, traders and ordinary households share useful routes','Luxury is visible in workmanship and upkeep, not constant glare'),
 ('A dignified council and records precinct','Civic staff receive visitors and maintain accountable custody','Waiting spaces and service passages make authority feel inhabited'),
 ('Cliffside homes along protected stairs and balconies','Residents tend plants, prepare meals and do ordinary household work','Laundry and private thresholds coexist with extravagant views'),
 ('Broad public flight terraces with sheltered preparation rooms','Crews inspect landings and maintain equipment','Keep level-65 first-flight training at its established elven islands, not here'),
 ('Expansive high gardens with water and shaded promenades','Garden teams maintain channels while residents socialize','Controlled reflections and warm rest spaces support the glamorous tone'),
 ('A distant-to-near sequence of grand northern palace forms','Ceremonial and household service work support banquets and court life','Kitchens, stores and staff access make the spectacle credible'),
 ('A practical arrivals lane opening toward dispatch','Crews confirm people, loads and current assignments','Readable signs lead directly to rest and duty spaces'),
 ('Quiet shelters and a shared kitchen away from heavy work','Medical care, meals and real rest support the operation','Personal possessions distinguish traveling crews'),
 ('Separated tool stores and safe rehearsal lanes','Teams practice the approved operation and return equipment','Dangerous carriers stay isolated from ordinary water and care'),
 ('Northern stilt streets following the sheltered lake shore','Boat crews, households and visitors share a modest visible frontage','No surface sign casually advertises the hidden city'),
 ('Concealed submerged civic galleries opening into a local network','Attendants manage visitor access and ordinary community business','Dry visitor refuge remains clearly reachable from wet public routes'),
 ('Submerged homes surrounding cultivated living gardens','Families collect garden produce and carry provisions home','Different light and garden texture distinguish Neravel from Stillwater'),
]

ISLAND_DETAILS = [
 ('Spray-fed cultivation terraces','Low screened growing beds curve around the receiving water; sheltered baskets and soil tools show repeated care.'),
 ('Storm-worn exposed mineral shelf','Native dark seams contrast with pale weathered rock; a modest windbreak holds the survey crew’s gear.'),
 ('Migratory roost with quiet observation cover','Keep perch approaches open and nests undisturbed; discarded feathers and landing wear explain activity.'),
 ('Garden of naturally fractured crystal','Fine cutting work happens under shade beside, rather than on top of, living growth and fragile specimens.'),
 ('Weathered observation plate among low growth','The old fitting and its misalignment remain legible; small protective work props support careful interpretation.'),
 ('Terraced traverse above a safe landing','Handholds and stable rock frame optional movement; the public rest surface stays calm and accessible.'),
 ('Warm-flow reed pocket against cooler upland air','Show the limited warm channel and the safe baffle; do not turn this entire island into a volcano.'),
 ('Sheltered field clinic on a quiet perch','Prepared extracts, clean cloth and resting spaces replace a decorative potion stall with useful care.'),
 ('A suspended-feeling kiln terrace supported by real rock','Draft shutters and protected fuel stores make the wind problem visible while keeping flame clear of growth.'),
 ('A shared crew table beside an old ascent fitting','Cooking and travel objects from several homelands mix around a real meal; the rope is work history, not a mandatory bridge.'),
 ('An intentionally peaceful high garden','Low movement, careful identification and an unobstructed scenic pause; no forced ambush in the central quiet space.'),
 ('A rain-measuring bell at a maintained work shelter','Water stains and a missing ordinary clapper make the task readable; the maintenance log stays with the instrument.'),
 ('A small contained rain pool and sheltered aerie','The pool ecology remains intact beside a modest household porch and approved level-65 training landing.'),
 ('Two instrument bases telling different histories','Compare actual mounts and moved fittings; survey cloth and notes stay outside the player’s clear walking route.'),
 ('A nursery for permitted managed wood','Visible collected branch litter and propagated growth distinguish gathering from damaging installed island supports.'),
 ('A licensed building terrace with a long sheltering edge','Clearly preserve the public landing and view corridor; show the boundary as a planning constraint, not a fenced finished village.'),
 ('Shallow crystal basins holding sky reflections','Material samples sit at the working edge; extraction retains the broad reflective composition.'),
 ('A sheltered communal hearth beneath a wide sky','Low wind screens, a useful cooking surface and places to rest create a quiet return point between harder outings.'),
 ('A recording hide facing migratory perches','Keepers compare calls and mark safe roost boundaries; sacred birds are not presented as harvestable clutter.'),
 ('A bounded storm-measuring workplate','A nonliving test surface, shields and clear local markers make safe measured work visible beside the flight-training landing.'),
 ('Cold-adapted fruit beside a limited warm vein','Frost-like edge textures meet protected growing beds; the receiving fall remains visibly supplied.'),
 ('A receiver-service platform above distant households','The local fitting and downstream water destination belong to one readable maintenance problem.'),
 ('A retired brewer’s modest working shelter','Distinct labeled native ingredients and clean mixing spaces show experience; scent comparison is optional descriptive feedback.'),
 ('A small missing fitting above a protected ledge','Show rescue gear and the safe return clearly; this is an ordinary maintenance story in a spectacular location.'),
 ('A weather keeper’s table with seasonal records','Water and wind traces reveal comparison across seasons without revealing hidden divine identity.'),
 ('Wild edge habitat with an obvious bypass','Tracks and an observation shelter establish the optional predator territory before the player enters it.'),
 ('A maintained emergency light and clean-fuel stores','Inspection and relighting are practical work; the shelter is not another settlement under endless attack.'),
 ('A quiet recovery perch for a migrating animal','A broad respectful approach, modest care kit and open departure route show partnership rather than capture.'),
 ('A shared smithing test bench on a broad shelf','Tools from different traditions, sample fittings and safe work screens support cooperation before final operations.'),
 ('A marked ridge with a meaningful long view','Optional handholds lead to a pause and safe descent; preserve the approved story timing of what the view can reveal.'),
 ('A postwar receiver garden with steadier circulation','Useful maintenance continues after victory; calmer water and returning ordinary work show change without undoing transformed life.'),
]

DUNGEON_DETAILS = {
 'D01':('A quarry still legible as a former workplace','Rails, sorting equipment, abandoned lamps and dust connect the cutting tunnels to the deep workface. Fresh theft signs contrast with older extraction wear.','diablo'),
 'D02':('A working refuge beneath the watchtower','Braces, crew supplies and cistern routes explain survival and evacuation. Safe refuge is visually distinct from hostile passages; keep rescue momentum uninterrupted.','diablo'),
 'D03':('Water infrastructure below inhabited ground','Old masonry channels, maintenance access and visible water levels establish function; damp mineral wear and useful thresholds tell which spaces can be crossed.','diablo'),
 'D04':('Steam-shaped passages and engineered safe work','Condensation, heat stains, braced work bays and visible vents make the thermal landscape readable. Safe paths remain legible against steam.','dwarf'),
 'D05':('An older crossing now beneath lake water','Broken road alignments and supported underwater thresholds connect it to its past; preserve the relocated lake relationship and dry visitor retreat.','fish'),
 'D06':('Old observation work overtaken by later roots','Light apertures, observation fittings and masonry predate the living growth. Restricted archive knowledge is not scattered as casual wall text.','rivendell'),
 'D07':('A human approach disrupted by foreign structures','Domestic-scale thresholds collide with unfamiliar tall forms. The catalog entrance and regional relation require review; the atlas keeps both records visible.','diablo'),
 'D08':('Heavy mountain industry with precise public boundaries','Engineered joints, metal stock, regulated work heat and deep rock establish purposeful use; retain safe crew routes and the authored room sequence.','dwarf'),
 'D09':('Deep occupied-history spaces near the western danger','Worked stone and carefully limited valuable deposits carry context; distinguish lawful recovery, personal memory and dangerous habitat from generic treasure clutter.','dragonstone'),
 'D10':('Refined highland galleries meeting severe weather','Asgardian craft remains evident through wind and storm damage; protected niches and readable fixtures guide movement through larger exposed volumes.','marvel'),
 'D11':('Sentinel-related service history rather than a generic furnace','Parts, records and bounded service fixtures explain the place’s original purpose. Preserve Mother’s established identity and the personal meaning of recovered units.','acbook'),
 'D12':('A dangerous spillway with evidence of failed restraint','Ash deposits, channel scars and engineered remnants explain the route. Keep warning contrast and recovery zones readable without a wall of bloom.','diablo'),
}

# Region envelopes are authoring proposals following broad geographic corridors;
# unlike settlement polygons, these are new and not user-approved political borders.
REGION_BORDERS = {
 'R01':[[-4096,230],[-2500,100],[-1600,-100],[-350,-200],[1000,100],[1650,950],[1450,2300],[1700,4096],[-4096,4096]],
 'R02':[[1600,450],[2450,600],[3300,900],[4096,500],[4096,4096],[1700,4096],[1450,2300]],
 'R03':[[-350,-200],[-350,-1350],[650,-1640],[1380,-1450],[1650,-600],[1550,300],[1000,100]],
 'R04':[[-4096,420],[-3200,500],[-2860,1000],[-2840,1900],[-3340,2240],[-4096,2180]],
 'R05':[[-3200,-2420],[-2050,-2180],[-1240,-1840],[-350,-1350],[-350,-200],[-1600,-100],[-2500,100],[-3300,-100]],
 'R06':[[2450,1600],[3350,1600],[3900,2000],[3900,2870],[3100,3080],[2420,2780],[2330,2200]],
 'R07':[[1380,-1450],[1240,-2300],[1700,-3080],[2240,-3070],[2580,-2450],[3300,-2300],[4096,-2400],[4096,500],[3300,900],[2450,600],[1650,-600]],
 'R08':[[-4096,-2320],[-3550,-2340],[-3140,-1750],[-3220,-900],[-3000,-230],[-3100,400],[-4096,420]],
 'R09':[[-1120,-4096],[680,-4096],[1060,-3320],[800,-2620],[-200,-2470],[-1120,-2760]],
 'R10':[[-2940,-4096],[-1120,-4096],[-1120,-2760],[-1500,-2450],[-2430,-2450],[-2880,-2700]],
 'R11':[[1700,-4096],[4096,-4096],[4096,-2400],[3300,-2300],[2580,-2450],[2240,-3070],[1700,-3080]],
}

def centroid(poly): return [sum(p[0] for p in poly)/len(poly),sum(p[1] for p in poly)/len(poly)]

def main():
    names=['regions','settlements','settlement_extents','settlement_districts','settlement_blocks','settlement_streets','placements','islands','island_connections','existing_roads','campaign_routes','dungeons','dungeon_rooms','dungeon_room_connections','wilderness_bosses','creatures','npcs','main_quests','main_quest_stages','side_quests','quest_placement_bindings','quest_interactables','surface_coverage','resource_patches','habitat_plan','gravesite_candidates','opening_build_sites','opening_local_blocking','opening_build_beats','opening_build_dialogue','flight_training_landings','flight_training_routes','underwater_cities','native_resource_names','native_creature_names','classes','skills','items','recipes','class_abilities','vendors','mounts','companions','factions','design_gap_ledger']
    raw={n:read(n) for n in names}
    for name in ['riding_quests','riding_quest_stages','lake_city_missions','special_discoveries','local_contracts','agility_routes','opening_grave_candidates','protected_design_zones']:
        names.append(name);raw[name]=read(name)
    # Authored revision is canonical. A viewer rebuild must never re-sample or
    # relocate approved candidates, or restore the legacy square survey layout.
    natural_layout=read('natural_wilderness_layout')
    material_sources=read('material_acquisition') if (DATA/'material_acquisition.json').exists() else []
    node_contracts=index(read('resource_node_contracts')) if (DATA/'resource_node_contracts.json').exists() else {}
    region_contracts={v['region']:v for v in read('regional_content_contracts')} if (DATA/'regional_content_contracts.json').exists() else {}
    natural_by_id=index(natural_layout['records'])
    event_contracts={v['region']:v for v in read('regional_event_contracts')}
    for rid,c in region_contracts.items():c['event_details']=event_contracts.get(rid)
    profiles=index(read('living_world_profiles')['profiles'])
    places=index(raw['placements']); settlements=index(raw['settlements']); islands=index(raw['islands']); regions=index(raw['regions'])
    extents={v['settlement']:v for v in raw['settlement_extents']}
    region_culture={'R01':'LIFE_FORD','R02':'LIFE_DEPOT','R03':'LIFE_CONFLUENCE','R04':'LIFE_STILLWATER','R05':'LIFE_ELF','R06':'LIFE_FOREIGN','R07':'LIFE_DWARF','R08':'LIFE_DRAGONITE','R09':'LIFE_ORC','R10':'LIFE_ASGARD','R11':'LIFE_FIELD'}
    set_culture={f'SET{i:02}':v for i,v in enumerate(['LIFE_FORD','LIFE_DEPOT','LIFE_CONFLUENCE','LIFE_STILLWATER','LIFE_ELF','LIFE_CRADLE','LIFE_DWARF','LIFE_DRAGONITE','LIFE_ORC','LIFE_ASGARD','LIFE_COALITION','LIFE_NERAVEL'],1)}
    records=[]
    def add(id,name,kind,x=None,z=None,region=None,culture=None,parent=None,geometry=None,local=None,**extra):
        culture=culture or region_culture.get(region,'LIFE_FIELD')
        record=dict(id=id,name=name,kind=kind,x=x,z=z,region=region,culture=culture,parent=parent,geometry=geometry,local=local or {},**extra)
        records.append(record); return record
    def reg_for_set(s):
        return {'SET04':'R04','SET08':'R08','SET12':'R10'}.get(s,places.get(settlements[s]['anchor'],{}).get('region'))
    for r in raw['regions']:
        name=r['name']
        add(r['id'],name,'region',r['x'],r['z'],r['id'],geometry=REGION_BORDERS[r['id']],local=dict(purpose=r['role'],level=r['level'],border='Proposed broad influence / landscape envelope, not a surveyed political frontier. Overlapping communities and wilderness remain intentional.',arrival=CULTURES[region_culture[r['id']]]['arrival'],content_contract=region_contracts.get(r['id'])),source='regions')
    basin=next(v for v in records if v['id']=='R11')
    basin['local'].update(landmark='An immense broken highland basin around the final restraint and seal operation',architecture='Large scarred rock, surviving restraint structures and fractured approaches dwarf the temporary crews. Preparation shelters remain visibly separate from the final encounter and dangerous carrier work.',light='Severe highland daylight and selective Anima activity around existing operation structures. During the finale, reserve strong effects for readable causes and attacks; maintain silhouettes, safe routes and recovery space.',dressing='Crew marks, repaired work platforms and secured equipment explain a current operation within an older catastrophe. After victory, calmer work and safer water provide an ordinary future rather than an endlessly replayed crisis.')
    for s in raw['settlements']:
        e=extents[s['id']]; x,z=centroid(e['polygon_xz'])
        add(s['id'],s['name'],'settlement',x,z,reg_for_set(s['id']),set_culture[s['id']],geometry=e['polygon_xz'],local=dict(purpose=s['purpose'],shape=s['form'],services=s['functions'],border=e['boundary_status'],layer=s['layer']),source='settlements')
    assert len(DISTRICT_DETAILS)==len(raw['settlement_districts'])
    for d,detail in zip(raw['settlement_districts'],DISTRICT_DETAILS):
        sid=d['settlement']; x,z=d['centre_xz']
        add(d['id'],d['name'],'district',x,z,reg_for_set(sid),set_culture[sid],sid,d['polygon_xz'],dict(landmark=detail[0],activity=detail[1],dressing=detail[2],purpose=d['purpose'],border='Candidate district footprint; edges are design, not finished walls.'),source='settlement_districts')
    for b in raw['settlement_blocks']:
        sid=b['settlement']; label=b['name'].lower()
        if any(t in label for t in ['kitchen','inn','meal','tobins','table']):
            local=['A welcoming threshold leads to a public table and useful food service. Staff access connects storage, preparation and washing without crossing every guest.','Food preparation, shared meals, travelers arriving and staff cleaning between service.','Cups left for washing, personal seating wear, covered ingredients and occupied upstairs or back rooms where appropriate.']
        elif any(t in label for t in ['workshop','forge','craft','carving','enhancement','equipment','smith']):
            local=['A visibly specialized work surface with source material, tools, finished output and a safe customer edge. Use local architectural craft rather than a universal shop prefab.','Workers inspect, measure, shape and compare real pieces while customers bring existing repair or commission stories.','Tool wear, offcuts contained outside navigation, examples of finished craft and personal maker marks.']
        elif any(t in label for t in ['home','household','bunk','refuge','shelter','rest','medical']):
            local=['An inhabited shelter with a threshold, individual storage, a place to rest and practical access to food and washing.','Household tasks, care, mending and rest appropriate to current story state.','Personal possessions, varied bedding, drying cloth and protected provisions distinguish occupants.']
        elif any(t in label for t in ['market','store','reserve','exchange','bank','trade','cargo','quartermaster']):
            local=['An organized receiving edge, useful storage and a counter or work surface facing the public route.','Receiving, checking, pricing and moving the actual local goods; follow existing inventory and vendor catalogs.','Goods grouped by use and weather protection, visible tallies and clear handling lanes.']
        elif any(t in label for t in ['landing','stable','lift','flight','arrival','approach','exit','dispatch']):
            local=['A readable arrival and departure route with room to wait and prepare; preserve emergency access and installed geometry.','Crews guide arrivals, check equipment and prepare the established form of transport.','Tie points or appropriate transport fittings, inspected gear, weather shelter and a visible return route.']
        elif any(t in label for t in ['record','archive','council','civic','hall','history','memorial','hearing','office','custody']):
            local=['A distinct civic threshold, public waiting/inspection space and a quieter protected area for existing records or commitments.','Attendants receive visitors, compare records and conduct the established civic work.','Seating and task lighting, custody shelves or memorial craft, and private work access where needed.']
        else:
            local=['A useful public or work space connected to its surrounding district, shaped by its named function and local culture.','Residents use this place for its existing purpose rather than a universal idle animation.','One trace of current work, one personal detail and clear public circulation.']
        add(b['id'],b['name'],'building',b['x'],b['z'],reg_for_set(sid),set_culture[sid],sid,local=dict(architecture=local[0],activity=local[1],dressing=local[2],purpose=b['interior'],size=b['size_m'],layer=b['layer'],fit=b['clearance']),source='settlement_blocks')
    for p in raw['placements']:
        if p['id'].startswith('R'): continue
        if p['id'].startswith('D'):
            d=next(v for v in raw['dungeons'] if v['id']==p['id']); title,look,ref=DUNGEON_DETAILS.get(p['id'],(d['name'],d.get('minor_threats','Regional optional expedition'),'hunt'))
            add(p['id'],p['name'],'dungeon',p['x'],p['z'],p['region'],local=dict(landmark=title,architecture=look,sequence=d['sequence'],purpose=d['optional_depth'],level=d['levels'],first_teach=d['first_teach'],checkpoints=d['checkpoints'],variants=d.get('variants',[]),refs=[ref],danger='Authored combat space; keep tells, return and recovery legible. Preserve solo access and existing outcomes.'),source='dungeons')
        elif p['id'].startswith('W'):
            w=next(v for v in raw['wilderness_bosses'] if v['id']==p['id']); c=next(v for v in raw['creatures'] if v['id']==w['creature'])
            add(p['id'],p['name'],'hunt',p['x'],p['z'],p['region'],local=dict(landmark='Optional native creature territory',purpose=c['role'],warning=w['warning'],activity=w['response'],creature=c,level=p['level'],danger=w['spawn_safety'],refs=['hunt'],border='Habitat / encounter space with a visible bypass; not a kingdom border.'),source='wilderness_bosses')
        else:
            cult={'P05':'LIFE_STILLWATER','P06':'LIFE_ELF','P07':'LIFE_DRAGONITE','P08':'LIFE_ORC','P09':'LIFE_COALITION','P10':'LIFE_FIELD','P11':'LIFE_FIELD','P12':'LIFE_FIELD','P13':'LIFE_NERAVEL','P14':'LIFE_STILLWATER','P15':'LIFE_STILLWATER','P16':'LIFE_NERAVEL','P17':'LIFE_DRAGONITE'}.get(p['id'])
            local=dict(purpose=p['role'],level=p['level'])
            overrides={
             'P01':('The first familiar town beyond the giant forest','Wagon deliveries, workshop activity and inn hospitality preserve the approved arrival.'),
             'P02':('An ordinary working landing with readable water marks','Tie fittings, damp cargo edges and ordinary/surge marks support Hal’s evidence without a giant new town.'),
             'P03':('Cultivated native growth beside a visible damaged edge','Healthy planted rows and the curved damage boundary support Wenna’s observation; there is no invented mutation cure.'),
             'P04':('A practical ridge lookout with a framed sightline','A place to stop, compare the observed landscape and understand Sera’s timing; keep the view tied to actual terrain.'),
             'P08':('Cared-for refuge behind Fire Country’s harsher frontage','Protected water, family belongings and maintained shade show what Mazka is defending.'),
             'P10':('Dangerous western fragment encounter space','Keep household travel and safe ridge views outside the encounter reserve; preserve the exact approved dragon asset.'),
             'P11':('Dangerous Fire Country fragment encounter space','Scale and effects serve the established encounter and exact current demon/mask asset, not a routine city spectacle.'),
             'P12':('Controlled seal-carrier operation space','Dangerous machinery stays separated from public paths, kitchens and ordinary water; no casual browsing NPC traffic.'),
            }
            if p['id'] in overrides:local.update(landmark=overrides[p['id']][0],dressing=overrides[p['id']][1])
            if p['id'] in ['P13','P14']:local.update(secret='Author-view spoiler. The player discovers this submerged network through existing trust/story rules.',layer='underwater')
            add(p['id'],p['name'],'site',p['x'],p['z'],p['region'],cult,local=local,source='placements')
    for i,(isle,detail) in enumerate(zip(raw['islands'],ISLAND_DETAILS)):
        add(isle['id'],isle['name'],'island',isle['x'],isle['z'],isle['region'],local=dict(landmark=detail[0],architecture=detail[1],purpose=isle['adventure'],activity=isle['skill'],access=isle['access'],height=isle['y'],danger=isle['encounter'],level=isle['level'],requires=isle['requires'],refs=['avatar','hunt']),source='islands',design_id=isle['design_id'])
    for f in raw['flight_training_landings']:
        isle=islands[f['island']]; a=f['source_anchor']
        add(f['id'],f['name'],'landing',a['x'],a['z'],isle['region'],parent=f['island'],local=dict(architecture=f['use'],purpose=f['ecology'],fit=f['placement_rule'],level=65,refs=['avatar','hunt']),source='flight_training_landings')
    for s in raw['opening_build_sites']:
        a=s['source_xyz']; offset=s['candidate_local_offset_metres']; cult='LIFE_HOME' if s['id']=='SITE_OPEN_HOME' else ('LIFE_FORD' if s['id'] in ['SITE_OPEN_TOWN','SITE_OPEN_INN'] else 'LIFE_FIELD')
        add(s['id'],s['name'],'opening',a['x']+offset[0],a['z']+offset[2],'R01',cult,local=dict(purpose=s['purpose'],fit=s['placement_rule'],reveal=s['world_tree_visibility'],refs=['avatar','hobbit']),source='opening_build_sites')
    recordmap=index(records)
    for o in raw['opening_local_blocking']:
        s=recordmap[o['site']]; a=o['local_xyz']
        add(o['id'],o['role'].replace('_',' ').title(),'prop',s['x']+a[0],s['z']+a[2],'R01',s['culture'],o['site'],local=dict(purpose=o['role'],fit=o['rule'],placement='Unverified local offset; follows site rotation and fitted ground before construction.'),source='opening_local_blocking')
    # Local room drawings use a separate schematic; they are not fake world-space rooms.
    for room in raw['dungeon_rooms']:
        d=recordmap[room['dungeon']]
        add(room['id'],room['name'],'room',d['x'],d['z'],d['region'],d['culture'],room['dungeon'],local=dict(landmark=room['visual_landmark'],activity=room['interaction'],purpose=room['continuity_detail'],dressing=room['dressing'],light=room['light'],size=room['size_m'],local_center=room['local_center'],optional=room['optional'],placement='Local interior schematic; world entrance only is mapped.'),source='dungeon_rooms')
    biome_words={'hill_crest':('Exposed native grass, low growth and long rock-backed views','Wind, birds and distant routes; shelter belongs below the crest.'),'glade':('Light breaks through giant growth onto native groundcover','A pause in dense cover for quiet observation and a readable return.'),'scree':('Broken native stone and sparse weather-tough plants','Loose stone, wind and small runoff traces; safe footpaths follow stable ground.'),'plateau_mistwood':('Mist among high-standing native trunks and deep sheltering roots','Layered silhouettes, drips and reduced long views; do not hide every nearby path.'),'cliff':('Large exposed rock faces and protected ledges','The edge is readable before approach; routes seek actual passes, bridges or lifts.'),'water':('Existing water body and connected shore habitats','Reflections, wavelets and visible access; underwater districts require authored enclosures.'),'forest':('Dense native woodland with layered overhead and hanging foliage','Filtered daylight and close wildlife sounds; preserve protected major reveals.')}
    for cell in raw['surface_coverage']:
        b=cell.get('biomes',[]); dominant=b[0]['key'] if b else 'forest'; desc=biome_words.get(dominant,('Native '+dominant.replace('_',' ')+' surfaces and plant families','Follow existing biome conditions, water and slope before placing props.'))
        x=(cell['x_min']+cell['x_max'])/2;z=(cell['z_min']+cell['z_max'])/2
        patches=[v for v in raw['resource_patches'] if v['cell']==cell['id']];hab=[v for v in raw['habitat_plan'] if v['cell']==cell['id']]
        add(cell['id'],dominant.replace('_',' ').title()+' · legacy survey record','open_area',x,z,cell['region'],local=dict(landmark=desc[0],architecture=desc[1],purpose='Diagnostic survey provenance, not an authored natural area or density quota.',fit=cell['placement_intent'],quiet=cell['quiet_share_percent'],biomes=b,resource_count=len(patches),habitat_count=len(hab),border='Legacy survey bounds retained in source data only. No square outline or cell-center habitat is drawn as a world feature.'),source='surface_coverage')
    recordmap=index(records)
    for p in raw['resource_patches']:
        c=recordmap[p['cell']]
        n=natural_by_id.get(p['id'])
        x,z=(n['x'],n['z'])if n else(p['x'],p['z'])
        biome=n['biome']if n else p['biome']
        add(p['id'],p['skill']+' patch · '+biome.replace('_',' '),'resource',x,z,c['region'],'LIFE_FIELD',c['region'],local=dict(activity=p['skill'],purpose=p['yield_rule'],biome=biome,bands=p['material_bands'],fit=n['status']if n else 'Unresolved: legacy survey anchor retained for inspection, not a natural-placement proposal.',radius=p['patch_radius_m'],landmark=n['terrain_reason']if n else 'Needs terrain-led reassignment',placement='Terrain-led revision from actual biome, coarse slope, shore and exclusion masks. Original survey-cell ID is provenance only.'if n else 'Unresolved old survey record. No marker is shown because compatible regional water was not found.',source_cell=p['cell'],cluster=n['cluster']if n else None),map_unplaced=not bool(n),source='natural_wilderness_layout / resource_patches')
        if p['id'] in node_contracts:
            contract=node_contracts[p['id']]
            records[-1]['name']=next(i['name'] for i in raw['items'] if i['id']==contract['output_item_id'])+' · tier '+str(contract['material_tier'])
            records[-1]['local']['gathering_contract']=contract
            records[-1]['local']['sources']=[s for s in material_sources if s['id'] in contract['supporting_source_ids']]
        elif p.get('active') is False:
            records[-1]['local']['fit']='Retired incompatible water candidate. Use the linked existing Stillwater expert school.'
            records[-1]['local']['replacement']=[v for v in read('resource_retirements') if v['old_id']==p['id']]
    for h in raw['habitat_plan']:
        c=recordmap[h['cell']]; creature=next((v for v in raw['creatures'] if v['id']==h['creature']),{})
        n=natural_by_id.get(h['id']);x,z=(n['x'],n['z'])if n else(c['x'],c['z'])
        add(h['id'],creature.get('name',h['creature'])+' habitat','habitat',x,z,c['region'],'LIFE_FIELD',c['region'],local=dict(purpose=creature.get('role','Habitat'),creature=creature,packs=h['active_packs'],pack_size=h['pack_size'],exclusions=h['exclusions'],respawn=h['respawn'],source_cell=h['cell'],landmark=n['terrain_reason']if n else 'Unresolved habitat survey record',placement=n['status']if n else 'Legacy cell-level placeholder; needs terrain-led reassignment.'),source='natural_wilderness_layout / habitat_plan')
    for g in raw['gravesite_candidates']:
        p=places.get(g.get('anchor'),places.get(g.get('region')))
        if not p:continue
        add(g['id'],g['name'],'grave',p['x'],p['z'],g.get('region'),local=dict(purpose=g['purpose'],access=g['placement'],return_target=g['return_target'],placement='Safety requirement at coarse regional anchor; exact grave transform not yet surveyed.',recovery='Physical return with gear intact and 25% health; buffs clear and existing cooldowns continue.'),source='gravesite_candidates')
    for st in raw['settlement_streets']:
        sid=st['settlement'];x,z=centroid(st['points_xz'])
        add(st['id'],settlements[sid]['name']+' · public route '+st['id'].split('STREET')[-1],'street',x,z,reg_for_set(sid),set_culture[sid],sid,local=dict(purpose=st['purpose'],layer=st['surface_layer'],placement='Candidate public route; walkability is unverified.'),source='settlement_streets',line=st['points_xz'])
    for road in raw['existing_roads']:
        pts=[[p[0],p[2]] for p in road['points']];x,z=pts[len(pts)//2]
        add(road['id'],road['name'],'road',x,z,local=dict(purpose='Existing road geometry used as layout reference, not the approved final road surface.',length=road['length_m'],width=road['width_m'],fit=road['authority'],architecture='Refinish by adjacent culture and terrain: drainage, stable surface, appropriate bridge/retaining work and occasional useful wayfinding; retain protected public clearance.'),source='existing_roads',line=pts)
    # Quest entries use existing anchors; they never pretend to have final room positions.
    bindings=raw['quest_placement_bindings']
    for q in raw['main_quests']+raw['side_quests']:
        bound=next((v for v in bindings if v['id']==q['id'] or v['id'].startswith(q['id']+'_')),None)
        reg=q.get('region');p=places.get(reg)
        x,z=(bound['x'],bound['z']) if bound else ((p['x'],p['z']) if p else (None,None))
        objectives=[v['objective'] for v in raw['main_quest_stages'] if v['quest']==q['id']] or q.get('stages',[])
        add(q['id'],q['name'],'main_quest' if q['id'].startswith('MQ') else 'side_quest',x,z,reg,local=dict(purpose=q.get('outcome',q.get('source_activity','')),objectives=objectives,level=q.get('levels'),urgency=q.get('urgency','Follow current stage urgency.'),placement='Existing design anchor; see source bindings for stage-specific candidates. Exact local staging remains.'),source='main_quests' if q['id'].startswith('MQ') else 'side_quests')
    for q in raw['riding_quests']+raw['special_discoveries']+raw['local_contracts']:
        p=places.get(q['region']);stages=[v['objective'] for v in raw['riding_quest_stages'] if v['quest']==q['id']]
        kind='mount_quest' if q in raw['riding_quests'] else 'discovery' if q in raw['special_discoveries'] else 'contract'
        if q['id'].startswith('QFLY'):p=next(v for v in records if v['id']=='SET05')
        add(q['id'],q['name'],kind,p['x'],p['z'],q['region'],local=dict(purpose=q.get('purpose',q.get('objective','Optional discovery through the existing steps.')),objectives=stages or q.get('steps',[]),level=q.get('level'),access=q.get('purchase_rule',q.get('prerequisite','Optional regional work.')),repeat=q.get('repeat','Follow existing first-completion rules.'),placement='Existing regional assignment / training origin; detailed stages retain their own source records.'),source='riding_quests' if kind=='mount_quest' else 'special_discoveries' if kind=='discovery' else 'local_contracts')
    for q in raw['lake_city_missions']:
        p=places[q['stages'][0]['anchor']]
        add(q['id'],q['name'],'lake_quest',p['x'],p['z'],p['region'],'LIFE_NERAVEL',local=dict(purpose=q.get('entry','Existing optional lake-city mission.'),objectives=[v['objective'] for v in q['stages']],level=q['levels'],placement='Stage anchors follow the selected northern lake settlement; discovery knowledge remains gated in the player map.'),source='lake_city_missions')
    for route in raw['agility_routes']:
        p=places.get(route['anchor']) or islands.get(route['anchor'])
        if not p:continue
        points=[[p['x']+v[0],p['z']+v[2]] for v in route['local_route']]
        add(route['id'],route['name'],'activity',p['x'],p['z'],p.get('region'),local=dict(purpose=route['surface'],activity=route['reward'],access=route['failure'],level=route['skill_level'],placement='Local optional foothold proposal at the existing anchor; survey ground and support before building.'),source='agility_routes',line=points)
    for g in raw['opening_grave_candidates']:
        p=next(v for v in records if v['id']==g['site']);a=g['candidate_local_offset_metres']
        add(g['id'],g['purpose'].split(';')[0],'grave',p['x']+a[0],p['z']+a[2],'R01',parent=g['site'],local=dict(purpose=g['purpose'],placement='Opening gravesite local candidate, not a surveyed safe point.',recovery='Physical return, retained gear, 25% health, cleared buffs and continuing cooldowns.'),source='opening_grave_candidates')
    for area in raw['protected_design_zones']:
        geometry=area.get('polygon_xz');x,z=centroid(geometry) if geometry else (area.get('x',0),area.get('z',0))
        add(area['id'],{'PROTECT_HOME':'Existing personal keep-free reserve','PROTECT_ELF':'World Tree inhabited protection boundary','PROTECT_ROUTE':'Public route clearance rule'}[area['id']],'protected_area',x,z,'R05' if area['id']=='PROTECT_ELF' else None,geometry=geometry,local=dict(purpose=area['rule'],placement='Existing protection policy / candidate footprint. The personal reserve is separate from the campaign homestead; route clearance applies along public paths, not just this coarse reference pin.',radius=area.get('radius'),width=area.get('width')),source='protected_design_zones')
    questmap=index(records)
    for stage in raw['main_quest_stages']:
        bound=next((v for v in bindings if v['id']==stage['id']),None)
        q=questmap[stage['quest']]
        x,z=(bound['x'],bound['z']) if bound else (q['x'],q['z'])
        add(stage['id'],q['name']+' · objective '+stage['id'].split('_')[-1],'objective',x,z,q['region'],parent=q['id'],local=dict(purpose=stage['objective'],urgency=stage['urgency'],activity=stage['world_consequence'],access=stage['failure'],placement=bound.get('placement_status','Design anchor; exact scene fit remains.') if bound else 'Regional quest anchor, not a precise spawn.'),source='main_quest_stages')
    for n in raw['npcs']:
        p=places.get(n['region'])
        if not p:continue
        add(n['id'],n['name'],'person',p['x'],p['z'],n['region'],local=dict(purpose=n['role'],activity=n['habit'],history=n['history'],goal=n['goal'],relationships=n['relationships'],postwar=n['postwar_state'],placement='Regional cast assignment only; this pin does not claim a final home, schedule or spawn position.'),source='npcs')
    for obj in raw['quest_interactables']:
        q=questmap.get(obj['quest'])
        if not q:continue
        add(obj['id'],obj['name'],'quest_object',q['x'],q['z'],q['region'],parent=q['id'],local=dict(architecture=obj['look'],purpose=obj['placement'],activity=obj['transaction'],custodian=obj['custodian'],states=obj['states'],placement='Associated quest anchor; final placement follows the authored local scene.'),source='quest_interactables')
    display_names={'SET04':'Stillwater · Fish-folk city','SET05':'Elven Kingdom · World Tree city','SET06':'Mother Sentinel’s Cradle','SET07':'Dwarven Kingdom · East Range','SET08':'Dragonite Kingdom · Western Ridges','SET09':'Orc Kingdom · Fire Country','SET10':'Asgard · City of Gods','SET12':'Neravel · Northern Fish-folk city'}
    map_names={'SET04':'Stillwater','SET05':'Elven Kingdom','SET06':'Mother’s Cradle','SET07':'Dwarven Kingdom','SET08':'Dragonite Kingdom','SET09':'Fire Country','SET10':'Asgard','SET12':'Neravel'}
    for record in records:
        if record['id'] in display_names:
            record['source_name']=record['name'];record['name']=display_names[record['id']]
        if record['id'] in map_names:record['map_name']=map_names[record['id']]
    # Coarse relationship pins are useful in author view; source provenance is retained.
    recordmap=index(records)
    routes=[]
    route_anchor_override={'R04':'P14','R08':'P17'}
    for rt in raw['campaign_routes']:
        a=recordmap[route_anchor_override.get(rt['origin'],rt['origin'])];b=recordmap[route_anchor_override.get(rt['destination'],rt['destination'])]
        routes.append(dict(id=rt['id'],name=a['name']+' → '+b['name'],points=[[a['x'],a['z']],[b['x'],b['z']]],kind='story_route',purpose=rt['geometry'],origin=a['id'],destination=b['id']))
    for link in raw['island_connections']:
        a=islands[link['from']];b=islands[link['to']]
        routes.append(dict(id='LINK_'+a['id']+'_'+b['id'],name=a['name']+' ↔ '+b['name'],points=[[a['x'],a['z']],[b['x'],b['z']]],kind='island_link',purpose='Installed connection relationship; not an automatically walkable bridge.',origin=a['id'],destination=b['id']))
    for rt in raw['flight_training_routes']:
        a=islands[rt['start']];b=islands[rt['end']]
        routes.append(dict(id=rt['id'],name=rt['purpose'],points=[[a['x'],a['z']],[b['x'],b['z']]],kind='flight_route',purpose=rt['safety'],origin=a['id'],destination=b['id']))
    # New optional content is kept separate from the original dungeon catalogue.
    for d in read('zone_content_additions'):
        if d.get('status')=='incorporated':continue
        add(d['id'],d['name']+' · proposed','dungeon_plan',d['x'],d['z'],d['region'],parent=d['region'],local=dict(
            landmark='Optional regional dungeon proposal — review candidate',
            purpose=d['reason'],level=d['levels'],access=d['entry'],
            sequence=d['rooms'],skill_options=d['skill_options'],boss=d['boss'],reward=d['reward'],
            fit='Coarse authoring candidate only. Exact entrance, terrain clearance and encounter production remain unverified. Not added to the original dungeon catalogue.'),source='zone_content_additions')
    # Regional family rosters and quest links remain source records, not new spawn positions.
    for r in records:
        r['npcs']=[v['id'] for v in raw['npcs'] if v['region']==r.get('region')]
        r['quests']=[q['id'] for q in raw['main_quests']+raw['side_quests'] if q.get('region')==r.get('region')]
        r['refs']=list(dict.fromkeys(CULTURES[r['culture']]['refs']+r['local'].get('refs',[])))
        r['status']='Design proposal / author review; existing approved directions retained. No runtime acceptance implied.'
    # Every coarse route and border has a selectable record.
    for route in routes:
        x,z=centroid(route['points'])
        add(route['id'],route['name'],route['kind'],x,z,local=dict(purpose=route['purpose'],placement='Relationship line, not a surveyed walking or flying trajectory.'),line=route['points'],source='route_relationships')
    # Installed-terrain survey overrides are design authority, never runtime acceptance.
    terrain_fit=read('terrain_fit') if (DATA/'terrain_fit.json').exists() else None
    if terrain_fit:
        fit_index=index(terrain_fit['records'])
        for r in records:
            fit=fit_index.get(r['id'])
            if fit:
                r['local']['terrain_fit']=fit
                if fit['survey_xyz'] and fit['status'] in ['surface_fit','water_fit','authored_floor','engineered_floor_fit']:
                    r['previous_atlas_xz']=[r['x'],r['z']]
                    r['x'],r['z']=fit['survey_xyz'][0],fit['survey_xyz'][2]
                    r['local']['survey_height']=fit['survey_xyz'][1]
                if fit['status']=='consolidated_source':
                    replacement=fit_index[fit['replacement_id']]
                    r['local']['placement']='No physical spawn at this rejected patch. Use '+fit['replacement_id']+'; identical material and skill unlock, without duplicate yield.'
                    r['x'],r['z']=replacement['survey_xyz'][0],replacement['survey_xyz'][2]
                    r['map_unplaced']=True
        for route in terrain_fit['routes']:
            points=[[p[0],p[2]] for p in route['points_xyz']]
            x,z=centroid(points)
            add('TERRAIN_'+route['id'],route['id'].replace('_',' '),'terrain_route',x,z,
                local=dict(purpose='Measured terrain corridor' if route['status']=='heightfield_corridor' else 'Unresolved or layered route; dashed relationship is not walkability proof',terrain_route=route),
                line=points,source='terrain_fit.json')
    all_items=index(records)
    assert len(records)==len(all_items), 'Duplicate atlas IDs'
    for r in records:
        if 'refs' not in r:r['refs']=CULTURES[r['culture']]['refs']
        for ref in r['refs']:assert ref in REF
        if r.get('parent'):assert r['parent'] in all_items,(r['id'],r['parent'])
        assert r['x'] is not None and r['z'] is not None,r['id']
    # Honest cross-source gap review: these are author-view findings, not reset runtime results.
    findings=[
      dict(id='ATLAS01',state='needs visual review',title='Present terrain appearance is not the new art target',detail='The current terrain image preserves geography only. Palette, architecture, vegetation, lighting and routines in these dossiers define the proposed visual rebuild. Review representative art before production batches.'),
      dict(id='ATLAS02',state='proposed borders',title='Regional borders are new planning envelopes',detail='Settlement and district extents come from revised design records; broader region envelopes are new terrain-corridor proposals. They are not measured political frontiers, walls or approved travel restrictions. Unclaimed/interstitial terrain remains visible.'),
      dict(id='ATLAS03',state='design resolved',title='Foreign Quarter remote approach is explicit',detail='D07 remains the southern surface approach. After MQ11 permission, supervised freight transit reaches the R06 public platform and optional D16 spur. Return is free; later Mother access remains gated. See geography_resolution.json; exact transit staging is a build task.'),
      dict(id='ATLAS04',state='production gate',title='Scene recovery contracts supplied; staging still needs the game',detail='All 113 quests now have offer, active, interruption, mixed-party, pending reward, return and postwar contracts. Existing authored lines remain; neutral topic-menu fallback avoids invented lore. Bespoke performance, camera fit and exact spawn transforms require production and gameplay evidence.'),
      dict(id='ATLAS05',state='construction gate',title='Installed terrain fitting is recorded; final structures and navigation remain build gates',detail='The terrain review supplies measured ground, lake-city floors, resource replacements and opening corridors from installed geometry resources. Bridges, stairs, lifts, tree attachments, interior meshes, door clearance and safe actor navigation still need construction and engine checks. See Terrain-Fit-Review.html and chapter 58.'),
      dict(id='ATLAS06',state='preserved player mystery',title='This author map intentionally exposes the whole campaign',detail='Underwater cities, all islands and later revelations are visible here for Tyler’s review. The player map must retain discovery flags and the deferred World Tree reveal.'),
      dict(id='ATLAS07',state='scope held',title='Full-game design view; implementation still starts in sections',detail='This atlas does not launch makers or begin adventure/map implementation. Existing creature production remains separate. After Tyler’s review and go-ahead, build the opening beta first and improve later scenes through playtests.'),
      dict(id='ATLAS08',state='reference limit',title='Book research uses accessible passages and verified descriptions',detail='The Hobbit publisher excerpt, selected Edda passages and Martin’s official sample were consulted. The full Marvel visual dictionary and every referenced novel were not read. Source entries label this explicitly.'),
    ]
    culture_for_region={rid:CULTURES[cid] for rid,cid in region_culture.items()}
    payload=dict(title='Immersive Anima · whole-world visual atlas',date='2026-10-18',records=records,cultures=CULTURES,profiles=profiles,references=REF,regions=raw['regions'],npcs=raw['npcs'],main_quests=raw['main_quests'],side_quests=raw['side_quests'],creatures=raw['creatures'],native_materials=raw['native_resource_names'],findings=findings,prior_gaps=raw['design_gap_ledger'],dungeon_edges=raw['dungeon_room_connections'],system_counts={k:len(raw[k]) for k in ['classes','skills','items','recipes','class_abilities','vendors','mounts','companions','factions']},source_counts={k:len(v) for k,v in raw.items()},shared_rules=read('living_world_profiles')['shared_rules'])
    payload['quality_benchmark']=read('visual_quality_benchmark')
    payload['crafting_review']=read('crafting_world_plan')
    payload['natural_layout']={k:v for k,v in natural_layout.items()if k not in ['records','input_manifest','clusters']}
    if terrain_fit:payload['terrain_fit_summary']={k:v for k,v in terrain_fit.items() if k not in ['records','routes']}
    dump('world_visual_atlas',payload)
    dump('world_visual_gap_review',dict(date=payload['date'],findings=findings,preserved_gap_ledger=raw['design_gap_ledger'],runtime_tests='Not performed or reset by this authoring review',source_counts=payload['source_counts']))
    # Existing terrain image is embedded to keep the review portable and offline.
    image_path=ROOT/'references/existing-world-terrain.jpg'
    terrain='data:image/jpeg;base64,'+base64.b64encode(image_path.read_bytes()).decode()
    forest=ROOT/'references/forest-visual-target-v02.png'
    forest_uri='data:image/png;base64,'+base64.b64encode(forest.read_bytes()).decode() if forest.exists() else ''
    template=(ROOT/'world_visual_atlas_template.html').read_text(encoding='utf-8')
    text=template.replace('__ATLAS_DATA__',json.dumps(payload,ensure_ascii=False).replace('</','<\\/')).replace('__TERRAIN_IMAGE__',terrain).replace('__FOREST_IMAGE__',forest_uri)
    (ROOT/'World-Visual-Atlas.html').write_text(text,encoding='utf-8')
    # A genuine readable full list, also available when browser scripting is disabled.
    esc=html.escape
    parts=['<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Immersive Anima — complete visual location catalogue</title><style>body{max-width:1050px;margin:40px auto;padding:0 24px;font:16px/1.65 system-ui;color:#25352f;background:#f4f1e8}h1,h2,h3{line-height:1.25}article{border-top:1px solid #bdc6b9;padding:22px 0}small{color:#52645b}a{color:#245b52}.palette{display:flex;gap:8px}.palette i{width:44px;height:20px;display:block}@media print{article{break-inside:avoid}a{color:inherit}}button{padding:10px}</style><h1>Immersive Anima — whole-world visual catalogue</h1><p>Current map layout; proposed new appearance. Full campaign author view, including secrets. Dated October 18, 2026.</p><p><a href="World-Visual-Atlas.html">Open interactive atlas</a> · <button onclick="print()">Print / save as PDF</button></p><p>Every current mapped record is included below. Cultural details are shared deliberately; each record retains its own local purpose. Proposed geography and runtime checks remain labeled.</p>']
    kind_order=['region','settlement','district','building','opening','prop','site','island','landing','dungeon','dungeon_plan','room','hunt','open_area','grave','protected_area','road','street','story_route','flight_route','island_link','activity','main_quest','objective','side_quest','mount_quest','lake_quest','discovery','contract','person','quest_object','resource','habitat']
    parts.append('<nav>'+ ' · '.join('<a href="#kind-'+k+'">'+esc(k.replace('_',' ').title())+'</a>' for k in kind_order)+'</nav>')
    for kind in kind_order:
        rows=[r for r in records if r['kind']==kind]
        if not rows:continue
        parts.append('<h2 id="kind-'+kind+'">'+esc(kind.replace('_',' ').title())+' · '+str(len(rows))+'</h2>')
        for r in rows:
            c=CULTURES[r['culture']];p=profiles[r['culture']]
            parts.append('<article id="'+esc(r['id'])+'"><h3>'+esc(r['name'])+'</h3><small>'+esc(r['id'])+' · '+esc(regions.get(r['region'],{}).get('name','Local route / field'))+'</small>')
            for key,value in r['local'].items():
                if value is None or key in ['refs','creature']:continue
                label=key.replace('_',' ').title();v=json.dumps(value,ensure_ascii=False) if not isinstance(value,str) else value
                parts.append('<p><b>'+esc(label)+':</b> '+esc(v)+'</p>')
            if kind in ['region','settlement','district','building','site','island','dungeon','opening']:
                parts.append('<p><b>Look and materials:</b> '+esc(c['materials'])+'</p><p><b>Atmosphere:</b> '+esc(c['arrival'])+'</p><p><b>Light:</b> '+esc(c['light'])+'</p>')
                if kind in ['region','settlement','district','opening']:
                    parts.append('<p><b>Daily life:</b> '+' '.join(esc(k.title()+': '+v) for k,v in p['routines'].items())+'</p>')
            parts.append('<p><b>References:</b> '+' · '.join('<a href="'+esc(REF[k]['url'])+'">'+esc(REF[k]['title'])+'</a>' for k in r['refs'])+'</p></article>')
    parts.append('<h2>Recap and gap check</h2>')
    for f in findings:parts.append('<h3>'+esc(f['title'])+'</h3><p>'+esc(f['state']+': '+f['detail'])+'</p>')
    parts.append('<h2>Reference evidence</h2>')
    for s in REF.values():parts.append('<p><a href="'+esc(s['url'])+'">'+esc(s['title'])+'</a> — '+esc(s['evidence'])+'</p>')
    parts.append('</html>')
    (ROOT/'World-Visual-Catalogue.html').write_text(''.join(parts),encoding='utf-8')
    source_manifest=[dict(name=n,count=len(raw[n]),sha256=hashlib.sha256((DATA/(n+'.json')).read_bytes()).hexdigest()) for n in names]
    checks=dict(date=payload['date'],records=len(records),unique_ids=len(all_items),by_kind=dict(collections.Counter(r['kind'] for r in records)),references=len(REF),input_manifest=source_manifest,checks=['Unique record IDs','All parent IDs resolve','All references resolve','All records have map anchors or labeled coarse/schematic anchors','Original game source files were read only'],browser='Pending independent browser interaction check',runtime='Game not run; no acceptance results reset')
    dump('world_visual_atlas_checks',checks)
    print(json.dumps(dict(records=len(records),by_kind=checks['by_kind'],atlas_bytes=(ROOT/'World-Visual-Atlas.html').stat().st_size,catalogue_bytes=(ROOT/'World-Visual-Catalogue.html').stat().st_size),ensure_ascii=False))

if __name__=='__main__': main()
