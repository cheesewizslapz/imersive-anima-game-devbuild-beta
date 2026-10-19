# 25. Spatial memory of places

## 1. What it is
Each person carries a mental map: a set of places they have been to or been told about, what they found there, and the routes between them. Places get names when people use them. The map is personal, it fades if not refreshed, and it spreads through talk at camp. A band "knows" a place only through the people in it who remember it.

## 2. Why it matters to the sim
- Foragers move to food they already know about. A camp move, a hunt, a flint trip or a famine escape all depend on remembered places. Kelly, describing the Gwich'in of interior Alaska (a northern forest people, a close match for our region), says one of their most important foraging tools is "a mental map of resource geography": springs, game trails, recent burns, shelter, firewood and raw materials.
- Binford's argument (via Kelly) is that foragers stay mobile partly to keep their information about backup resources fresh. The sim cannot show that without memory that fades unless refreshed.
- Over generations, without this, either everyone knows the whole map (too easy) or no one knows anything beyond today (too hard). Knowledge of land would not die with people, would not be passed down, and old people would not matter as guides.
- Today the band holds one shared dict of scouted sites (`b.sites`), fed by scouts. This design moves that into persons.

## 3. Mechanism

**3.1 Places exist in the land, names exist in heads.** The world is cut into fixed place tiles of 1 km by 1 km (about 48,400 tiles for the decided 220 km by 220 km map). Each tile covers about 7.8 by 7.8 of the decided 128 m cells. A tile is just an address. A person's map holds a tile only after they visit it or hear of it.

**3.2 What a person stores per known place (one small record).**
| Field | Meaning |
|---|---|
| tile id | which 1 km tile |
| kind flags | water, ford, flint or stone outcrop, berry or root patch, game crossing, fish spot, camp site, danger, other people seen, grave |
| value seen | how rich it looked, per kind, last time |
| season seen | which season the value belongs to (a berry patch is worth nothing in winter) |
| day last refreshed | for fading |
| strength | 0 to 1; starts high when seen, lower when told |
| source | seen, or told by (person id) |
| name id | the band's word for it, if named (link to language design 01) |

**3.3 Routes.** A route is a short list of tile ids walked in order, with the days it took and any water legs (item 23). People store routes they walked often. A route is how a person gets somewhere without searching.

**3.4 Seeing.** Every day a person is out (forage, hunt, scout, travel), the tiles they pass through are written or refreshed. Notable finds (a patch, a ford, a stranger's camp) set kind flags. This replaces "scout writes to band.sites". For scouts, the path, the whole-route detection of other bands and what gets written are set out once in the combined scouting design, item 32 section 3.9.

**3.5 Fading.** Strength falls each day with a half-life. Seen places fade slower than told places; places refreshed many times fade slower than places seen once (repeated visits build durable memory). Places tied to strong events (a death, a famine rescue, a great hunt) fade slowest, using the existing "big events fade slower" rule in L5 memory. When strength falls below a floor, the record is dropped.

**3.6 Capacity.** Each person keeps at most a few hundred records. When full, the weakest record is dropped. This is a cost limit, not a claim about the brain; see Open problems.

**3.7 Telling.** Each evening at camp, a few people may each pass one place to one listener. A teller picks what feels worth telling: a rich patch, a danger, a new ford, news of strangers. The listener gets the record at reduced strength, scaled by trust in the teller and language overlap, with "told by" set. Children hear stories from parents and elders; storytellers in the Agta are more often older people. Told places can be wrong (the patch was eaten out, the season was different). Acting on a told place and finding it empty lowers trust in that teller a little.

**3.8 Names.** When a place is talked about often, the band's language process (design 01) gives it a name. Names make telling cheaper and more accurate (a named place is passed with less loss). Named places, routes and graves are the backbone of a band's shared map.

**3.9 Using the map.** Every choice that needs a destination (where to forage today, where to move camp, where to find flint, where the other band lives) reads only the person's own map, or the maps of people present in the camp who are asked. If nobody remembers a place, it does not exist for the band. Leaders and elders with bigger maps get listened to on moves (prestige).

**3.10 Death.** When a person dies, their map dies with them. What survives is only what they told.

**3.11 Animals are moving groups, so sightings go stale.** Decided (E1): every animal species lives as real moving groups (herds, flocks, hare colonies). A "game" flag therefore records where and when a group was seen, not a fixed stock. A berry patch seen last summer is still there next summer; a herd seen last week may be 50 km away. The record keeps the day seen, so the reader can judge its age. Repeated sightings of herds at the same crossing in the same season build a durable "game crossing" record; that is how knowledge of migration routes forms, without a rule.

**3.12 Places beyond the map edge.** Decided (A5): the map edge is open, with modelled outside populations that send travellers. A traveller from outside can tell of places that are off the map (for example a distant stone source; item 27). Those records point to a direction and a rough distance, not a tile. They can be acted on only by walking off the map edge, which the outside-population model handles. How often outside travellers arrive is not yet sourced (see Open problems).

## 4. Plugs into
- **L2 Land:** tile grid (fixed 1 km; independent of the decided 128 m cells).
- **L3 Living nature:** a visit samples the tile's real stocks (forage, game, fish, wood, stone) to set "value seen".
- **L5 Minds:** stores the records; uses existing memory fade rules; trust from relationships.
- **L6 Knowledge:** routes and source locations (flint, ochre, pyrite) are part of what makes a skill usable (item 27, item 28).
- **L7 Society:** telling, prestige of guides, contact (seen strangers' camps), gatherings.
- **L10 Viewer:** draw one person's map, or the union of a band's maps, over the true map.
- **Strands:** memory and culture; space and movement.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Named places in one Inuit region | 400 place names and 37 trails documented for Igloolik | SOURCED | [Aporta, Arctic journal, GPS mapping of Igloolik place names and trails](https://journalhosting.ucalgary.ca/index.php/arctic/article/view/63688) |
| How long told memories can last | Aboriginal coastal stories from 21 places fit sea levels from about 7,250 to 13,070 years ago | SOURCED | [Nunn and Reid 2016, Australian Geographer 47(1)](https://rune.une.edu.au/entities/publication/f30d339b-0b7a-4860-a5ee-cf1a7ad32440) |
| Mobility keeps information fresh | foragers move partly to keep information about backup resources (Binford, via Kelly); visits carry information about people and resources | SOURCED | [Kelly 2013](https://archive.org/download/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge/Robert%20L.%20Kelly%20-%20The%20Lifeways%20of%20Hunter-Gatherers_%20The%20Foraging%20Spectrum-Cambridge%20University%20Press%20%282013%29.pdf) ch.4 and ch.6 |
| Terrain affects learning the map | Hadza children forage among "easily memorized broken hills"; Ju/'hoan children do not forage until early teens partly because featureless dunes risk getting lost | SOURCED | Kelly 2013, ch.7 |
| Who tells stories | Agta: about 70% of stories about social behaviour; older people more often named skilled storytellers | SOURCED | [Smith et al. 2017, Nature Communications](https://www.ebi.ac.uk/europepmc/webservices/rest/PMC5717173/fullTextXML) |
| Annual area used by a boreal band | about 2,000 to 6,000 km2 | SOURCED (Project doc) | research/2026-10-14-sim-forager-densities-for-checking.md, section 6 |
| Tile size | 1 km x 1 km | ASSUMPTION | chosen for cost; finer than a day's foraging radius (5.75 km, Kelly) so patches are distinct |
| Tiles in the world | about 48,400 | ESTIMATE | decided map 220 km x 220 km = 48,400 km2; / 1 km2 |
| Cells per tile | about 61 (7.8 x 7.8) | ESTIMATE | 1,000 m / 128 m = 7.8; 7.8 squared = 61 |
| Records per person (cap) | 400 to 500 | ASSUMPTION | cost cap with no direct source. Floor set at Igloolik's 400 names (a whole region's documented names, not one person's) so the cap rarely binds for adults; whether one person holds that many is unchecked |
| Record size | about 16 to 24 bytes | ESTIMATE | tile id 4, flags 2, value 4 x 1, season 1, day 4, strength 1, source 4, name 2 |
| Half-life, seen place | 6 years (sim memory default) | ASSUMPTION (inherited) | sim.py Memory.recall default. Research pass 2 found no source for landscape-memory retention (R8 gap 7). Side check only: a 6-year half-life keeps about 89% after one year (ESTIMATE: 0.5 to the power 1/6 = 0.891), which is the same direction as the trained-task finding below, but that finding is not about places |
| Unused knowledge fades faster than unused movement skill | thinking (cognitive) tasks d -1.15 vs physical tasks d -0.75; after more than a year without use, performance under 92% of trained level | SOURCED (modern trained tasks, a stand-in) | [Arthur, Bennett, Stanush and McNelly 1998, Human Performance 11(1)](https://Www.Gwern.net/doc/psychology/spaced-repetition/1998-arthur.pdf). Place and route knowledge is a thinking-type skill, so it should fade at least as fast as motor skills (item 26). Gives a direction, not a half-life |
| Half-life, told place | shorter than seen, e.g. half | ASSUMPTION | no source read |
| Strength of a told record | trust x language overlap x a base below 1 | ASSUMPTION | no source read |
| Places told per evening | a few tellers, one item each | ASSUMPTION | Wiessner 2014 on firelight talk could not be read (fetch failed); gap |

## 6. Cost and performance
- Memory: 500 people x 400 records x 20 bytes = about 4 MB (ESTIMATE). 5,000 people: about 40 MB. Fine for a PC.
- Daily writes: a forager passes through perhaps 5 to 15 tiles a day (ASSUMPTION: rough guess near a 5.75 km radius out-and-back of about 11.5 km at 1 km tiles; not measured); refreshing a dict entry each is cheap. Store per person as a dict keyed by tile id, or as two parallel small arrays.
- Reads: destination choices query only the camp's present people; take the union of their records for the needed kind. With 30 to 40 people and a few hundred records each, this is about 10,000 lookups per decision typically and up to about 20,000 at worst (ESTIMATE: 40 people x 500-record cap). Cache per camp per day.
- Fade: do not decay every record every day. Store the day last refreshed and compute strength when read (same trick as L5 Memory.recall). Drop weak records lazily when space is needed.
- Lock-in: the 1 km tile grid is independent of the cell size. Decided: 128 m cells (A1). Every memory and cost figure in this section is unchanged by that, because records are kept per 1 km tile, not per cell. Changing tile size later would invalidate all stored maps; fix it before long runs.
- The existing band-level `b.sites` becomes a derived view (union of members), not stored state.

## 7. Test / yardsticks
- Plot a person's map against the true map: coverage should grow with age and travel, shrink at death.
- An adult's known area should roughly match the band's annual range (Project doc: 2,000 to 6,000 km2 per boreal band). Much more means telling is too strong.
- Count named places per band; compare loosely to Igloolik's 400.
- After an epidemic that kills elders, the band should forget distant backup places and struggle more in the next bad year.
- Two bands that never meet should hold no records of each other's land.
- Same seed, same maps.

## 8. Open problems for the owner
1. **Half-lives and telling strength are unsourced.** The only long-memory source (Nunn and Reid) is an extreme case for very important events, not ordinary patches.
2. **The record cap is a cost choice.** If adults routinely hit it, it starts deciding behaviour. Check in test runs and raise it if so.
3. **Wiessner 2014 (firelight talk) could not be read.** It is the best source for what is told at night and should be retried.
4. **Conflict with today's scouting code:** scouts write to `b.sites` and contact other bands at a fixed radius. This design replaces both with per-person records. The scouting rewrite itself (least-time path, whole-route detection, writes to these records) lives in item 32 section 3.9, shared with item 09; the audit's range problem is handled there.
5. **Telling relies on language overlap** (design 01), which is not built yet. Until then, use full overlap inside a band and low overlap between bands, and flag it.
6. **Outside travellers (A5).** How often travellers from the modelled outside populations arrive, and what they tell, has no source yet. Until it does, their arrival rate is an ASSUMPTION and must be listed as one in the outside-population design.
7. **Remaining gaps after research pass 2.** No source for landscape-memory retention times (R8 gap 7: Nunn and Reid 2016 retention side, Aporta on trail knowledge, Cree and Dene land-use mapping were not tried). Half-lives, told-record strength and places told per evening stay ASSUMPTION.

**Changed in research pass 2**
- Tile count: 48,000 to 48,400 (decided 220 km map, A2). Added cells per tile at the decided 128 m cell size (A1).
- Lock-in note: "recommended 128 m" became "Decided: 128 m".
- Half-life row: still ASSUMPTION, but now notes that no retention source exists and adds a direction check.
- New SOURCED row: thinking-type knowledge fades faster than motor skill (Arthur et al. 1998), a stand-in from modern trained tasks.
- New 3.11: game sightings are of moving groups (E1), so they go stale.
- New 3.12: places beyond the open map edge, told by outside travellers (A5).
