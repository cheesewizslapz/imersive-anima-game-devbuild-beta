# Open-world and MMO world layout: paths, towns, landmarks, density, verticality and zone pacing for levels 1-40

Scope note: this covers about 19 tool calls of web research done on 2026-10-27. Most primary GDC/CEDEC slides and recordings were not reachable (GDC Vault is gated, some fan wikis were blocked), so several findings come from reliable secondary write-ups of the talks (Gigazine, Engadget, Game Developer). Where a source is secondary or a fan wiki, it is marked as such. Anything I could not source is under Gaps. Nothing here has been tested in our engine; it is all untested until it passes in Godot/Terrain3D.

## 1. How do BotW/TotK, WoW, FFXIV, GW2, Genshin, Elden Ring and Ghost of Tsushima lay out zones, routes, towns and landmarks?

### Takeaway
The strongest documented method is Nintendo's BotW approach (CEDEC 2017): shape terrain as triangles at three sizes so they hide and reveal goals, use rectangles to fully hide small rewards, and place "pull" objects of different sizes and importance so players scatter instead of all taking one route. Add gravity-style routing (important places sit low, reached by descending roads), weenie-style big landmarks, and for MMOs a top-down zone flowchart drawn before anything is built.

### Cited Findings
**Zelda: Breath of the Wild (Nintendo, CEDEC 2017 talk, as reported)**
- Triangle rule: triangular mountains give the player a choice, to go over the peak or around it, and goals placed behind them pull the player forward and reward exploring. — [Gigazine write-up of the CEDEC talk](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret)
- Triangles are used at three scales: large ones as landmarks, medium ones to hide landmarks and routes, small ones to pace the adventure. A triangle's tip guides the eye, so shrines and Korok seeds are placed there. — [Gigazine](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret)
- Rectangle rule: rectangles (trees, buildings) hide something completely, while triangles reveal it bit by bit. Small rewards like mushrooms and bee nests sit behind rectangles. — [Gigazine](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret)
- Gradual reveal: the first tower is hidden behind a hill, then a bridge, then a building, so it comes into view in stages. — [Gigazine](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret); the Level Design Book also cites this CEDEC 2017 talk for "don't make the route straight; reveal the distant landmark gradually" — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Playtest heat maps showed most testers took similar routes and skipped large areas. Adding events between tower points spread routes out, but testers then said it felt guided and too linear. The final fix was structures of different visibility and importance that pull players in different directions; each object's pull depends on its size and purpose. — [Gigazine](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret)
- The map is split into 120 dynamically loaded areas. — [Gigazine](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret)
- Sources disagree on the venue: most say CEDEC 2017; Zelda Universe says GDC 2017. — [search summary incl. Zelda Universe](https://zeldauniverse.net/2017/10/09/a-deep-dive-into-nintendos-development-of-breath-of-the-wild/)
- "Gravity" (analysis, not a Nintendo statement): important places in BotW sit low (Zora's Domain in a crater lake, Goron City in a crevasse below the peak, Gerudo Town on flat ground ringed by mountains); main roads cut through mountains or follow rivers, so the easy route goes downhill. Climbing is slow and costs stamina, so players climb only when blocked. Rito Village is an exception (on a rock tower). — [Game Developer: "Gravity to go forward"](https://www.gamedeveloper.com/design/breath-of-the-wild-open-world-analysis-gravity-to-go-forward)

**Disney "weenie" (used by game designers)**
- A weenie is a large visual landmark that pulls people towards it (Cinderella Castle at the end of linear Main Street, with more weenies visible from the central hub). Scott Rogers' 2009 GDC talk on Disneyland level design names weenies as navigation points for open worlds. Elden Ring's Erdtree is cited as a game weenie. A related trick is "hide and reveal": the landmark keeps dropping out of view and reappearing from new angles. — [Disney Blog](https://disneyblog.com/blog/the-weenie-walt-disneys-most-important-design-idea/), [Boing Boing on Rogers' GDC talk](https://boingboing.net/2009/03/27/gamedesign-lessons-f.html/amp), [Gamedev.net](https://gamedev.net/blogs/entry/2277800-should-players-be-hand-held) (all secondary/informal)
- Counter-example: a Witcher 3 critique says uniform landscapes and too many similar landmarks make orientation hard and force constant map checks. — [tancoque landmark blog](https://tancoque.design.blog/) (informal)

**World of Warcraft (Blizzard)**
- Tom Chilton (GDC 2011): original zones were built haphazardly, each designer adding content as they saw fit, and quest chains "ping-ponged" players around the world. For Cataclysm, Blizzard drew top-down flowcharts and storyboards for each zone before any level building; this exposed inconsistencies faster and let item and creature teams work in parallel. Without a set flow, those teams struggled. — [Engadget GDC 2011 report](https://www.engadget.com/2011-03-02-gdc-2011-tom-chilton-discusses-cataclysm-design-talent-and-zon.html)
- Chilton: keep each zone's identity. Desolace lost its barren identity when revamped green; Westfall kept its terrain but got a better story flow (Defias) and was his favourite. — [Engadget](https://www.engadget.com/2011-03-02-gdc-2011-tom-chilton-discusses-cataclysm-design-talent-and-zon.html)
- Jeff Kaplan (GDC 2009) named bad flow as a quest mistake: quests clustered by type (four kill quests in a row, then four collect quests). He showed a reworked flow for Loch Modan. — [Engadget GDC 2009](https://www.engadget.com/2009-03-27-kaplan-on-being-the-cruise-director-of-azeroth-at-gdc-09.html), [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- WoW level designers "dictate zone flow, sculpt the terrain and place assets," working with quest designers and artists. — [Blizzard-associated portfolio](https://kristytacular.artstation.com/projects/8QmXO) (secondary)
- Nagrand was planned as a colour-coded region map (brown = impassable mountain, yellow = arid, green = temperate, dark green = wet); the final zone differed in size and shape from the plan. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)

**FFXIV: A Realm Reborn**
- Three regions (La Noscea, Black Shroud, Thanalan) are each split into 4-6 smaller overworld zones; Coerthas and Mor Dhona have one each. All ARR zones are open from the start. Each expansion from Heavensward on has 6 main zones that are much larger than ARR zones. — [FFXIV Console Games Wiki: Zone](https://ffxiv.consolegameswiki.com/wiki/Zone) (fan wiki)
- First mount comes after the level 20 main story quest plus two Grand Company quests; flying in ARR zones only unlocks at the end of the 2.0 story. — [FFXIV wiki: Mount](https://ffxiv.consolegameswiki.com/wiki/Mount) (fan wiki)
- Teleport points (aetherytes) are in every zone and must be visited in person to unlock. — [Engadget ARR starter guide](https://www.engadget.com/2014-04-17-stiq-tips-a-final-fantasy-xiv-a-realm-reborn-starter-guide.html)

**Guild Wars 2**
- Renown hearts are fixed areas with tasks and are the reliable "always on" content; dynamic events chain and cascade across the zone. Hearts hold players in an area long enough for events to start. Some zones (Orr, Southsun Cove, Maguuma Wastes) have no hearts and rely on big meta events instead; ArenaNet said Orr has none because there are few friendly NPCs there. — [GW2 Wiki: Renown Heart](https://wiki.guildwars2.com/wiki/Task), [GW2 Wiki: Zone](https://wiki.guildwars2.com/wiki/Zone), [GameBanshee dynamic events Q&A](https://gamebanshee.com/9xd)
- The number of hearts on the world map went from 232 (first beta weekend) to about 300 by the August 2012 stress tests. — [GW2 Wiki: Renown Heart](https://wiki.guildwars2.com/wiki/Task)

**Genshin Impact**
- A Korean academic study says Genshin uses the triangle rule: mountains and boulders outlined as triangles to guide the eye to landmarks. — [KoreaScience paper](https://koreascience.or.kr/article/JAKO202218852222810.pdf)
- A DiGRA paper compares Genshin and Elden Ring on how points of interest and vistas pull players forward. I could not read its text (PDF was not parseable). — [DiGRA library](https://dl.digra.org/index.php/dl/article/download/2074/2073)

**Elden Ring**
- Miyazaki: dungeons sit inside one large field rather than linking directly; a bigger world needs new systems (e.g., traversal). — [Gematsu, 2019](https://gematsu.com/2019/06/elden-ring-is-an-evolution-of-dark-souls-says-director-hidetaka-miyazaki)
- Boss positions across the map were fixed early; the process was iterative. — [TechRadar summary of Xbox Wire interview](https://www.techradar.com/news/elden-ring-director-reveals-his-favorite-boss-and-open-world-inspiration)
- The Lands Between has six clearly defined areas, each led by a demigod boss. — [Game Informer, 2021](https://gameinformer.com/e3-2021/2021/06/14/how-elden-rings-open-world-works)
- The team named two main challenges: expanding freedom, and pacing the open world against player progression. — [PlayStation Blog interview](https://blog.playstation.com/2022/01/28/an-interview-with-fromsoftwares-hidetaka-miyazki/)

**Ghost of Tsushima**
- Sucker Punch gave two GDC 2021 talks: Parker Hamilton's "Exploration in Ghost of Tsushima: Letting the Island Guide You" (how the world holds content without leaning on UI) and Bill Rockenbeck's wind simulation talk (Guiding Wind replaces waypoint trails and minimap lines). — [GDC Vault: Exploration](https://www.gdcvault.com/play/1027399/Exploration-in-Ghost-of-Tsushima), [GDC Vault: Wind](https://gdcvault.com/play/1027124/Blowing-from-the-West-Simulating), [GDC news](https://gdconf.com/news/see-how-ghost-tsushima%E2%80%99s-guiding-wind-came-life-gdc-2021)
- The wind sim prioritised volume over accuracy and runs on a small slice of PS4 compute. — [Game Developer](https://gamedeveloper.com/design/using-vorticles-to-simulate-wind-in-i-ghost-of-tsushima-i-)

**Skyrim (extra)**
- Todd Howard described about 120 major locations plus many smaller outdoor "POIs" (small encounters such as an altar with necromancers). He later said he would rather points of interest be recognisable from terrain features than map markers, and wants more reactivity rather than more scale. — [interview transcript](https://www.gamesas.com/the-complete-text-interview-t83592.html), [Notebookcheck](https://www.notebookcheck.net/Skyrim-dev-explains-why-it-still-reigns-supreme-Open-world-has-become-a-cliche.1141006.0.html), [Wccftech](https://wccftech.com/elder-scrolls-director-wants-to-see-more-reactivity-in-open-world-games-rather-than-greater-scale/amp/)

### Inferences
- For our 8 km world, the cheapest high-value move is BotW-style: sculpt Terrain3D with triangle masses at three sizes (one big landmark peak per zone, medium ridges that hide the next goal, small rocks/mounds that pace the walk), and put towns and quest hubs in low ground (valleys, lake shores, river crossings) with roads that descend into them.
- Every zone should have one weenie visible from its entry (a tower, giant tree, ruin, waterfall) and the next zone's weenie should be visible from somewhere in the current zone.
- Before building any zone, draw its quest flowchart (hub -> sub-areas -> climax), mixing quest types, as Blizzard did for Cataclysm. A solo dev benefits most because the chart replaces team coordination.
- GW2 gives a cheap density model: fixed "heart"-style task areas as the always-on layer, with timed or random events layered on top later.
- Avoid the Witcher 3 failure: landmarks must be distinct in silhouette and colour, not many similar ones.

### Gaps
- Original CEDEC 2017 slides and recordings were not retrieved; the "three triangle sizes" detail rests on Gigazine's write-up.
- Ghost of Tsushima's exploration talk content (concrete rules, spacing) was gated in GDC Vault.
- The DiGRA paper on Genshin/Elden Ring could not be read.
- No primary source found on how Genshin or TotK lay out towns, or on TotK's sky/depths layering.
- No Elden Ring count of legacy dungeons or landmark spacing.

## 2. Density: points of interest per area, time between interesting things, sightlines, framing, enclosure vs openness, verticality

### Takeaway
I found no reliable published "one POI every X seconds" or "N POIs per km²" rule from any named studio. What is documented is qualitative: vary the size and pull of objects, reveal goals gradually, mix enclosed and open path types, use terrain shapes (plateaus, bowls, switchbacks) for verticality, and measure travel time and distance to fast travel as you build.

### Cited Findings
- BotW: pull depends on size and purpose; mixing visibility and importance spreads players out; evenly spaced events felt guided and linear. — [Gigazine](https://gigazine.net/gsc_news/en/20171004-breath-of-the-wild-design-secret)
- Path types and their feel: ledge paths (open one side, closed the other, good for views and open/closed contrast), cuttings (closed both sides), ridge paths (open both sides, raised, sweeping views), switchbacks (zigzags that pace the climb). Straight paths read as human/efficient, meandering ones as natural/leisurely; hard sharp paths read as maintained, faint soft ones as disused. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Trees work as walls you can walk through; repetition and height create enclosure, which can be thin (garden edge) or thick (glade in a forest). Plant at varied heights. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Terrain shapes: plateaus, terraces, bowls/hollows (terraced bowls work as gathering spots), plateau plus crater makes a volcano-like hideout (BotW). — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Practical checks: leave landing space at the top and bottom of ramps; test survivable fall height and walkable slope; balance shallow and steep slopes; measure travel time and distance to the nearest fast travel point; make walkable boundaries readable. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Biome-driven decoration: define each biome as a palette of plants/props with spawn weights and scale ranges (Alba used overlapping biome markers with priority). Ecotones (biome edges) can be sharp or blurred. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Gravity: downhill is the path of least resistance, so steep slopes funnel movement and gliding/sliding reward descent. — [Game Developer](https://www.gamedeveloper.com/design/breath-of-the-wild-open-world-analysis-gravity-to-go-forward)
- Skyrim's density: about 120 major locations plus many small POIs; one fan opinion says they were placed too close together (opinion only). — [interview transcript](https://www.gamesas.com/the-complete-text-interview-t83592.html)

### Inferences
- A practical, testable rule for us (our own provisional default, not a sourced industry number): walk each route in a greybox with a stopwatch and log the gap between "something to look at or do". Treat long gaps with nothing in view as fail points, and fix them with a reveal (triangle) or a small rectangle-hidden reward rather than with more markers.
- Alternate open and enclosed stretches on purpose: forest cutting -> ledge path with a view -> clearing with a POI. This counters "flat and empty" more cheaply than adding content.
- Use the landscape for verticality even in a mostly walkable world: plateaus for towns or camps, bowls for encounter arenas, switchbacks to reach lookouts that show the next weenie.

### Gaps
- No sourced numeric POI density (per km² or per minute) from Ubisoft, Bethesda, Nintendo, Blizzard or HoYoverse. Commonly repeated numbers online (e.g., "every 30-40 seconds") were not found in any primary source and should not be quoted.
- No numeric sightline distances or enclosure ratios (the Level Design Book mentions Catherine Dee's studies but gives no numbers).

## 3. Greyboxing/blockouts for open worlds; metrics (player scale, path widths, building sizes); greybox-first workflows

### Takeaway
A blockout is a rough 3D level made of simple shapes with no detail art. For landscapes, sculpt a solid blockout and fix metrics early because terrain is hard to resize or move later. Do not copy real-world sizes; tune by walking the space. For a big world built from reused assets, a modular kit (per Joel Burgess's Skyrim talks) is the standard way.

### Cited Findings
- Metrics are "the sense of scale, distance, and measurements across the entire level / game." Avoid copying real-world sizes: too literal architecture makes levels feel too big and complicated. Metrics are not scientific; you only know they feel right by walking and playtesting. — [The Level Design Book: Metrics](https://book.leveldesignbook.com/process/blockout/metrics) (read via search snippets of a mirror; check the original)
- A blockout is a 3D rough-draft level built with simple shapes and no detail or final art. — [The Level Design Book: Blockout](https://book.leveldesignbook.com/process/blockout) (same caveat)
- Modular kits for big open worlds draw on Joel Burgess's GDC talks (Skyrim). The book asks: do you need to reuse limited art many times? Stress-test kits with the Loopback, Stack and Gap tests. — [The Level Design Book: Modular metrics](https://book.leveldesignbook.com/process/blockout/metrics/modular) (same caveat)
- For terrain: sculpt a solid blockout before adding detail, and decide metrics early because terrain is hard to resize or move later. Existing level design theory has largely neglected landscapes. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)
- Blizzard's Cataclysm flow: flowchart and storyboard first, then build. — [Engadget](https://www.engadget.com/2011-03-02-gdc-2011-tom-chilton-discusses-cataclysm-design-talent-and-zon.html)
- Nagrand: colour-coded region plan first (impassable, arid, temperate, wet), and the final map drifted from it. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)

### Inferences
- Greybox-first order for each zone in our world: (1) 2D colour-coded region map on the 8 km heightmap (passable/impassable, biome); (2) quest flowchart; (3) roads and town footprints as flat plates and capsules in Terrain3D; (4) weenies as tall untextured blocks; (5) walk it with a stopwatch; (6) only then art.
- Set our own metrics sheet (player capsule height, road width, door size, step height, max walkable slope, max safe fall) from our actual character controller and camera, and test them in a single metrics gallery scene before using them in the world.

### Gaps
- No sourced numbers for open-world path widths, building sizes or player scale; the Quake/Doom metric pages exist but do not transfer to a third-person anime MMO. Our numbers must come from our own controller and camera.
- Joel Burgess's talks themselves were not fetched.

## 4. Zone pacing across levels 1-40 in MMOs: zone size, quest hubs, travel time, mounts, zones per level band

### Takeaway
Classic MMOs used several overlapping zones per 10-level band (WoW Classic: a 1-10 starter zone, then 10-20 zones such as Westfall, then overlapping zones like Redridge 15-25 and Duskwood 18-30). FFXIV ARR split each region into 4-6 small zones and gave the first mount around level 20; flying came only after the main story. I found no sourced data on zone size in km or travel time.

### Cited Findings
- WoW Classic ranges: Elwynn Forest 1-10 (starter), Westfall 10-20 (also Darkshore, Loch Modan), Redridge 15-25 (another source says 15-27), Duskwood 18-30. No clean Classic range found for Stranglethorn. — [PC Gamer](https://www.pcgamer.com/wow-classic-zone-levels/), [Warcraft Wiki: Zones by level (original)](https://warcraft.wiki.gg/wiki/Zones_by_level_(original)), [Dot Esports](https://dotesports.com/wow/news/all-wow-classic-zones-by-level) (sources disagree on Redridge)
- Westfall's hub (Sentinel Hill) was called inadequate by Chilton: only a few quests, an inn and a food vendor. — [Engadget](https://www.engadget.com/2011-03-02-gdc-2011-tom-chilton-discusses-cataclysm-design-talent-and-zon.html)
- Cataclysm gave each zone a story climax and improved quest flow. — [Engadget Ghostcrawler post-mortem](https://www.engadget.com/2012-03-07-ghostcrawler-talks-game-systems-in-final-cataclysm-post-mortem.html)
- A German outlet reports a view that WoW zones should have only about a dozen quests (opinion piece, not a Blizzard rule). — [Mein-MMO](https://mein-mmo.de/en/wow-quests-dutzend-pro-zone,238504/)
- FFXIV ARR: 4-6 small zones per main region, all open from the start; first mount after the level 20 story quest plus Grand Company quests (a Steam user says closer to level 30 in practice; unofficial); flying only after the 2.0 story. Later expansions use 6 much larger zones each. — [FFXIV wiki: Zone](https://ffxiv.consolegameswiki.com/wiki/Zone), [FFXIV wiki: Mount](https://ffxiv.consolegameswiki.com/wiki/Mount)
- Elden Ring team: pacing the open world against progression was one of its two main challenges. — [PlayStation Blog](https://blog.playstation.com/2022/01/28/an-interview-with-fromsoftwares-hidetaka-miyazki/)

### Inferences
- A provisional 1-40 structure that matches these patterns (our proposal, untested): starter area (homestead, forest, gathering) 1-10; two overlapping zones for about 10-20; two for about 18-30; two for about 28-40. That is 6-7 zones, each with one main hub plus 1-2 small outposts. Overlapping ranges give players a choice without new content.
- Mount around level 20 (FFXIV pattern) means zones for 1-20 should be sized for walking and zones after 20 can be larger; hold flying (if any) until after 40.
- One story climax per zone (Cataclysm) and mixed quest types inside each hub (Kaplan).
- These should go to Tyler as provisional defaults; check them against canon chapters before building (OPEN-QUESTIONS rule).

### Gaps
- No sourced zone sizes (km or m²) or average walking/riding time across a zone for WoW, FFXIV or GW2.
- No sourced number of quests per hub from Blizzard or Square Enix.
- GW2 level bands per zone (e.g., 1-15 starter zones) not confirmed in this pass.

## 5. Town design for MMOs: hubs, services, readability

### Takeaway
Sources mostly speak to what a hub needs to feel adequate (enough quests plus inn plus vendors, per Chilton's Sentinel Hill critique), where towns sit (low ground reached by descending roads, per the BotW gravity analysis), and how they are approached (weenie at the end of a straight street, hub with more landmarks visible, per Disneyland). I found no dedicated, sourced MMO town-layout guide.

### Cited Findings
- A weak hub has only a few quests, an inn, and a food vendor; Cataclysm aimed for richer hub structures. — [Engadget](https://www.engadget.com/2011-03-02-gdc-2011-tom-chilton-discusses-cataclysm-design-talent-and-zon.html)
- Key settlements in BotW sit in valleys, lake craters or plains, not on peaks; roads into them descend. — [Game Developer](https://www.gamedeveloper.com/design/breath-of-the-wild-open-world-analysis-gravity-to-go-forward)
- Disneyland layout: a straight approach street with a weenie at its end leads into a central hub from which more weenies are visible (hub-and-spoke). — [Disney Blog](https://disneyblog.com/blog/the-weenie-walt-disneys-most-important-design-idea/), [Boing Boing on Rogers' GDC 2009 talk](https://boingboing.net/2009/03/27/gamedesign-lessons-f.html/amp)
- FFXIV towns hold the small aetherytes (fast travel), so towns are also travel nodes. — [Engadget ARR guide](https://www.engadget.com/2014-04-17-stiq-tips-a-final-fantasy-xiv-a-realm-reborn-starter-guide.html)
- GW2 keeps hearts where friendly NPCs live and removes them where there are none (Orr), which ties "service" content to settled areas. — [GameBanshee Q&A](https://gamebanshee.com/9xd)
- Elden Ring has no towns, only ruins, which suits its tone but is a deliberate choice. — [GamePro (German)](https://www.gamepro.de/artikel/elden-ring-keine-staedte-nur-ruinen,3345688.html)
- Axial (straight) paths read as human-made and controlled; use them inside and near towns, meandering ones in the wild. — [The Level Design Book: Landscape](https://book.leveldesignbook.com/process/blockout/massing/landscape)

### Inferences
- Town template for greybox (provisional): approach road that descends into the town with a weenie (shrine, tower, big tree) at the end of the main street; a central plaza holding the quest givers, fast-travel point and core services (repair/vendor, crafting, inn/rest); spokes to the zone's sub-areas, each with its own landmark visible from the plaza.
- Keep services clustered and in a fixed order across towns so players learn the layout once.
- Our homestead start area can act as the first "hub" using the same template at small scale.

### Gaps
- No sourced guidance on number of services per MMO hub, town footprint sizes, or NPC/sign readability from Blizzard, Square Enix or ArenaNet.
- Scott Rogers' Disneyland slides and the above-the-garage "wienies" article were not fetched (domain blocked).
