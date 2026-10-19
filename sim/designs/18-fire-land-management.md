# Design 18: Fire used on purpose to shape land and drive game (DRAFT, not locked)

Date 2026-10-14, research pass 2 folded in the same evening. Layers: L2 Land, L3 Living nature, L5 Minds, L6 Knowledge, L7 Society, L9 Events. Strands: energy, space and movement, memory and culture.

## 1. What it is
Foragers in many places set grass and brush fires on purpose. A fresh burn grows tender, protein-rich shoots, and grazing animals crowd onto it, so hunters know where game will be. Burning also clears trails and deadfall and keeps meadows open. Lightning sets fires too, and any fire can run out of control and burn camps, stores and people.

## 2. Why it matters to the sim
- Without fire as a land tool, the land around a band only ever gets used up. With it, people can push the land toward more game and more plant food. That is the first time humans reshape the map, thousands of years before farming.
- Fire-made openings change where game sits, so they change where bands camp, hunt and fight over ground.
- Escaped fires are a real killer and a source of grudges between bands. Over generations, bands that learn when burning is safe (spring, damp ground, low wind) should out-survive bands that do not. That must emerge from memory of disasters, not from a rule.
- Leaving it out makes every landscape a slow-decline story, which is not what the record shows (see section 7).

## 3. Mechanism (emergent)
**What each cell holds (new fields):**
- `days_since_burn` (whole number; capped). Drives forage quality and quantity.
- `fine_fuel` (kg per hectare of dead grass and litter): grows from the existing plant stock, falls to near zero when burned.
- `curing` (0 to 100%): the share of the grass that is dead and dry. High after snowmelt (last year's grass) and in autumn, low during summer green-up. Comes from the L3 plant layer and daily weather.
- `fuel_moisture` (as a fine-fuel moisture index, FFMC: the Canadian measure of how dry the surface litter is): rises with rain and snow cover, falls with dry, warm, windy days. Comes from L2 real daily weather (decision B2).
- `dead_wood` (shared with design 19). Burned in part when fire passes.

**Each day, for each burning cell (spread now uses a sourced model):**
1. The head of the fire moves downwind at a rate from the Canadian grass fire model (FBP O-1, table): O-1a "matted grass" in spring after snowmelt, O-1b "standing cured grass" in autumn. The rate depends on wind speed, FFMC and curing. Below about 50 to 60% curing the rate is near zero, so green summer grass mostly will not carry fire. Flanks and the back of the fire move much more slowly.
2. One daily tick is too coarse: at 2 to 6 km/h a head fire crosses a 128 m cell in about 1.3 to 4 minutes. So each day, the fire's reach = rate x hours it burns that day, and every cell inside that reach downwind burns (or a short within-day sub-step does the same). Night, rain, a wind drop or a fuel break end the run.
3. Fuel load does not speed the fire up. It only decides whether a cell can burn at all (a minimum load) and how much is consumed. Grazed-down ground uses the slower "eaten-out" class from the Cheney model (about 40% of the natural-pasture rate). Water, bare rock, snow and cells burned recently stop it.
4. A burning cell sets `fine_fuel` to near zero (about 100% consumed in the dormant season, 80 to 95% in the growing season), reduces `dead_wood`, kills part of the standing plant food, and resets `days_since_burn` to 0.
5. People, stores and huts in a burning cell take harm. People nearby can flee if awake and able (children and the sick move slower). Because the head fire can outrun a walker in strong wind, danger is real.
6. A fire goes out when nothing new catches, or when rain arrives.

**Ignitions (where fires come from):**
- Lightning: an L9 event drawn per day per area at the sourced rate (table), 73% of it in July and August. Seeded random draws, so the same seed gives the same fires. Whether a strike becomes a running fire is decided by the spread model above (curing, moisture, wind), not by a separate chance.
- Campfires: a hearth left burning, or a smouldering log, can light dry grass days later (Lewis and Ferguson record people doing this on purpose). No rate exists anywhere (ASSUMPTION, gap).
- People: anyone carrying fire can choose to spend hours on "set fire" on a cell. Carrying fire is the "fire keeping" skill; lighting a new one is "fire making" (decision C2: both known at start, making can be lost). Nothing tells anyone to burn. The value they see in it comes only from memory (below).

**After a burn (regrowth):**
- Forage quality (protein per kg) is high in the first year and falls with time since fire; forage quantity dips at first and rises (Allred et al. 2011). Grasses are usually down for one season and back in 2 to 10 years; one measured case fell 82% in year 1 and 39% in year 2, then fully recovered in year 3. In dry years, burned grass does worse and dries out earlier. The plant layer gets two numbers per cell: amount and quality.
- Grazers choose cells by quality first and amount second, so they crowd onto fresh burns. Bison showed the strongest preference of the species studied (modern bison; Bison antiquus is the 12,000-year-ago animal, so this is a stand-in).
- Moose use of a big burn rose 5 to 6 fold one year after the fire, and moose densities peak 10 to 30 years after fire (browse regrowth).
- Aspen and other sprouting shrubs come back denser after a hot fire (more browse for moose and elk), but browsing can hold sprouts down for years.
- People's plant foods: saskatoon is top-killed but resprouts and fruited in the second summer after a fire; blueberry rose after low-intensity shallow burns and showed no gain after hot ones; buffaloberry and wild licorice resprout. So a light burn can raise berries from year 2; a hot burn gives no berry gain. The exact peak year for parkland berries is still not measured.

**How burning becomes a known practice (never scripted). Decided (E3): burning must be discovered after people see lightning fires, and it may never happen.**
1. A person sees game on ground burned by lightning. The memory list stores an event "game on burned ground" at that place, weighted by how much food came of it. Without such a sighting, no one has a reason to burn.
2. A curious or bold person who holds such memories may value "set fire" above zero on a dry day near grassland. If they do it and later hunt well there, the memory strengthens; it can be taught like any skill.
3. If a fire they set (or saw) burns a camp, kills someone, or burns stores, the memory "fire ran wild" goes in with high weight, plus the weather they remember (summer, dry, windy). That memory lowers the value of burning in similar conditions.
4. The physics already pushes the same way: green summer grass will not carry fire, while spring and autumn grass will. Over people and generations a band may settle on burning only in spring or autumn, as the real record shows (Indigenous fires peaked in April and October), or never burn at all. Both are allowed outcomes.

**Between bands:** a fire that crosses into land another band uses goes into that band's memory as harm done by the burner's band (L7 grudge), if they can tell where it came from.

## 4. Plugs into
- Reads: L2 real daily weather (rain, temperature, snow, wind speed and direction), slope, water; L3 plant stock, curing, dead wood; L4 locations of people; L5 memory, traits (curious, bold, patient); L6 who knows fire keeping and fire making.
- Writes: L3 `days_since_burn`, `fine_fuel`, `dead_wood`, forage amount and quality, game attraction; L4 burns and deaths; L5 memories ("game on burn", "fire ran wild"); L6 skill "burning" (taught, lost when holders die); L7 grudges; L8 stores and huts destroyed; L9 lightning events; L10 viewer burn-scar layer.
- Strands: energy (forage quality), space and movement (game shifts), memory and culture (when to burn), materials (dead wood burned is lost fuel, design 19).

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Lightning fires, eastern North Dakota grassland | 6.0 per 10,000 km2 per year | SOURCED | Higgins 1984, J. Range Mgmt (abstract) https://pubs.usgs.gov/publication/1001501 |
| Lightning fires, south-central and western North Dakota | 22.4 and 24.7 per 10,000 km2 per year | SOURCED | same |
| Lightning fires, pine-savanna SD and MT | 91.7 per 10,000 km2 per year | SOURCED | same |
| Share of lightning ignitions in July and August | 73%; the rest April to June and September | SOURCED | same |
| Size of lightning fires 1940-81 (most were suppressed) | 0.004 to 1,158 ha, mean 10.8 ha (n = 293) | SOURCED | same. Suppression makes this a lower bound for an unmanaged world |
| Lightning fires per year on the 220 km map (48,400 km2), grassland rates | about 29 to 120 | ESTIMATE | 4.84 x 6.0 = 29; 4.84 x 24.7 = 120 |
| Same at pine-savanna rate (forest hills) | up to about 440 | ESTIMATE | 4.84 x 91.7 = 444 (upper bound; only for the wooded share of the map) |
| Modern Boreal Plains: lightning share of large fires and of area burned | 43% of large fires, 69% of area; season about 158 days, peak May | SOURCED | Krezek-Hanes et al. 2011, Canadian Biodiversity Tech Report 6 https://static1.squarespace.com/static/613fb778a76e244eef08775d/t/61b3c862b45919316d3e1598/1717008682603/No.6_Large+Fires_Aug+2011_ERRATUM_E.pdf (modern, suppressed) |
| Canada: lightning fires vs area; size skew | 35% of fires, 85% of area; 3% of fires exceed 200 ha and make 97% of area | SOURCED | Stocks, FAO FRA WP 55 https://www.fao.org/4/AD653E/ad653e86.htm |
| Months of Indigenous-set fires, northern Great Plains accounts | every month but January; peaks March to May (April) and July to early November (October) | SOURCED | Higgins 1986 compendium https://www.usgs.gov/publications/interpretation-and-compendium-historical-fire-accounts-northern-great-plains ; also via FEIS Zouhar 2021 https://www.fs.usda.gov/database/feis/fire_regimes/PlainsGrass_Prairie/all.html |
| Lightning fires in historical Plains accounts | recorded far less often than Indigenous-set fires | SOURCED | Higgins 1986 (above) |
| Boreal Alberta burning season | spring, before all snow melted, before ducks nested; summer burning called "really dangerous" | SOURCED | Lewis and Ferguson 1988, Human Ecology https://www.lakeheadu.ca/sites/default/files/uploads/53/outlines/2014-15/NECU5311/LewisFerguson_1988_HE_HowtoBurnABorealForest.pdf |
| Boreal lightning recycling of forest | about every 80 to 90 years; 35 to 55 years near Fort Smith | SOURCED | same (citing others) |
| Area burned in Peace River prairies vs Fort Vermilion | 30 to 40% vs 2 to 3% of region | SOURCED | same |
| Escape of spring burns | rare; spring fires "go out" at wet ground; summer lightning fires were the main danger | SOURCED | same (informant accounts, no rate) |
| Head-fire spread, Canadian grass model O-1a (matted) | ROS = 190 x (1 - e^(-0.0310 x ISI))^1.4 x CF, in m/min | SOURCED | Forestry Canada Fire Danger Group 1992 (ST-X-3) Eq 36, as coded in the Canadian Forest Service R package cffdrs 1.8.20, ROScalc.r https://cran.r-project.org/src/contrib/Archive/cffdrs/cffdrs_1.8.20.tar.gz |
| Same, O-1b (standing cured grass) | ROS = 250 x (1 - e^(-0.0350 x ISI))^1.7 x CF, in m/min | SOURCED | same |
| Initial Spread Index (wind and litter dryness together) | ISI = 0.208 x e^(0.05039 x wind km/h) x fF; fF = 91.9 x e^(-0.1386 m) x (1 + m^5.31 / 4.93e7), m from FFMC | SOURCED | same, ISIcalc.r |
| Curing factor | CF = 0.005 x (e^(0.061 x C) - 1) for curing C under 58.8%; CF = 0.176 + 0.02 x (C - 58.8) above | SOURCED | same (Wotton et al. 2009 Eq 35b) |
| Example O-1b head-fire speed, FFMC 90, fully cured | wind 10 / 20 / 30 / 40 km/h: 1.1 / 2.4 / 4.5 / 7.7 km/h; at 80% curing 0.7 / 1.4 / 2.7 / 4.6; at 60% curing 0.2 / 0.5 / 0.9 / 1.5 | ESTIMATE | R9 arithmetic on the equations above |
| Spread near zero in green grass | near zero below about 50 to 60% curing; spring (after snowmelt) and autumn grass burn readily | SOURCED | Canadian Wildland Fire Information System curing note https://cwfis.cfs.nrcan.gc.ca/downloads/greenup/Satellite_NDVI_data_for_CWFIS_fire_danger_rating_in_Canada.pdf |
| Second model as a check (CSIRO grass, Cheney et al. 1998) | natural pasture, 5% moisture, fully cured: 2.7 / 5.6 / 8.2 / 10.6 km/h at 10 / 20 / 30 / 40 km/h wind; eaten-out pasture about 40% of that | SOURCED (equations); ESTIMATE (examples) | CSIRO Spark model library https://research.csiro.au/spark/resources/model-library/csiro-grassland-models . Australian grasses (stand-in) |
| Head fire at 20 km/h wind, both models, fully cured | about 2 to 6 km/h | ESTIMATE | from the two example rows above |
| Time for a head fire to cross one 128 m cell | about 1.3 to 4 minutes | ESTIMATE | 0.128 km / 6 km/h = 1.3 min; / 2 km/h = 3.8 min |
| Default grass fuel load (used for fuel consumed, not for spread rate) | 0.35 kg/m2 (3.5 t/ha) | SOURCED | cffdrs FBPcalc.r default (a default, not a measured prairie value) |
| Fuel consumed by grass fires | about 100% in the dormant season; 80 to 95% in the growing season | SOURCED | FEIS Zouhar 2021 (above) |
| Modelled fire return interval, northwestern mixed-grass prairie | 8 to 15 years (LANDFIRE models at 8, 13, 15); central mixed-grass 8 to 23 | SOURCED | FEIS Zouhar 2021, Table A2 (model, not tree-ring data) |
| Fire return interval, fescue grassland at the prairie-boreal edge (Prince Albert NP, SK) | 15 to 40 years | SOURCED | Weir 1996 thesis, cited in Guedo and Lamb 2013, Can. Field-Nat. 127:50 https://www.canadianfieldnaturalist.ca/index.php/cfn/article/download/1407/1401/5588 |
| Boreal fire cycle, Canada, before about 1850 | 30 to 130 years | SOURCED | Zhang and Chen 2007, J. For. Res. 18:55 (abstract) https://journal.hep.com.cn/jfr/EN/10.1007/s11676-007-0010-3 |
| Martu ideal hunting burn | about 5 km2; medium mosaics >20 km2; very large >50 km2 | SOURCED | Bird, Bird and Parker 2003, Arid Lands Newsletter 54 https://cales.arizona.edu/oals/ALN/aln54/bird.html |
| Martu burning season | cool-dry season, May to August | SOURCED | same |
| Lizard (wana) hunting return, with vs without burning | 575 vs 409 kcal per foraging hour | SOURCED | same |
| Martu fires vs lightning fires | Aboriginal fires smaller, more clustered, stay small in wet-dry swings that make huge lightning fires | SOURCED | Bliege Bird et al. 2012, PNAS (abstract) https://pmc.ncbi.nlm.nih.gov/articles/PMC3387077 |
| Hunting fires, Australian desert, other observers | 10 to 3,000 ha (Warburton c.1960); 800 to 2,500 ha (Gould 1980); some burned "five nights" | SOURCED | Wright et al. 2021, Frontiers Ecol. Evol. https://www.frontiersin.org/journals/ecology-and-evolution/articles/10.3389/fevo.2021.666241/pdf |
| After large fires, game and plant foods scarce while land recovers; people left those areas | qualitative | SOURCED | same |
| Grazers prefer recently burned patches over all other site factors except woody cover; bison preference stronger than cattle | qualitative, strong | SOURCED | Allred et al. 2011, Ecology and Evolution https://pmc.ncbi.nlm.nih.gov/articles/PMC3287302 (modern bison, stand-in for Bison antiquus) |
| Forage quality on recent burns vs older ground | 2 to 3 times higher | SOURCED | same (citing Sensenig et al. 2010) |
| Preference unchanged whether one-half or one-eighth of the area was burned | no correlation | SOURCED | same |
| Moose after a 500 km2 burn | use 5 to 6 fold higher 1 year after; densities peak 10 to 30 years after fire | SOURCED | Innes 2010, FEIS Alces americanus https://research.fs.usda.gov/feis/species-reviews/alam (NE Alaska boreal) |
| Grass after fire | usually down one season, back the next; recovery 2 to 10 years; western wheatgrass yield -82% yr 1, -39% yr 2, full yr 3 (Kansas March fire); burned plots worse in below-average rain | SOURCED | Zlatnik 1999, FEIS Hesperostipa comata https://www.fs.usda.gov/database/feis/plants/graminoid/hescom/all.html ; Tirmenstein 1999, FEIS Pascopyrum smithii https://www.fs.usda.gov/database/feis/plants/graminoid/passmi/all.html (ND, AB, KS stand-ins) |
| Aspen sprouts 4 years after fire: unburned / low / high severity | 15,655 / 19,071 / 31,930 per ha | SOURCED | Keyser, Smith and Shepperd 2005, Can. J. For. Res. https://www.fs.usda.gov/rm/pubs_other/rmrs_2005_shepperd_w001.pdf |
| Share of aspen sprouts browsed | 58% | SOURCED | same |
| Aspen at the prairie-boreal edge | spring burns gave higher initial sucker density; burns did not stop aspen spreading long-term | SOURCED | Guedo and Lamb 2013 (above) |
| Saskatoon after fire | all plants resprouted (59 to 90 sprouts per plant, Montana); fruited the 2nd summer after a July wildfire; spring-burned parkland plots 16% frequency vs 8% unburned (Alberta) | SOURCED | Fryer 1997, FEIS Amelanchier alnifolia https://www.fs.usda.gov/database/feis/plants/shrub/amealn/all.html (mostly stand-in regions; one Alberta parkland site) |
| Blueberry after fire | low-intensity shallow burns raised stem density and fruit; medium and high intensity no effect | SOURCED | Duchesne and Wetzel 2004, Can. Field-Nat. 118:195 (abstract) https://canadianfieldnaturalist.ca/index.php/cfn/article/view/913 (eastern Ontario) |
| Plant foods after a burn, desert Australia | peak 1 to 2 years after burning | SOURCED | Bird, Bird and Parker 2003 (Western Desert only) |
| Peak year of parkland berries after a light burn | from year 2 (first fruit); exact peak not set | ASSUMPTION | Saskatoon first fruit in year 2 is sourced; no parkland study gives the peak year |
| Deliberate burning in Australia | about 46,000 years ago (debated) | SOURCED | Project doc research/2026-10-14-sim-era1-stone-to-neolithic.md, item F8 (Wikipedia Prehistory of Australia) |
| Minimum fine fuel load that can carry fire | not set | ASSUMPTION | Neither model gives one; Anderson 1982 short-grass model uses 1.66 t/ha as its standard fuel (https://www.fs.usda.gov/rm/pubs_int/int_gtr122.pdf), a possible starting check |
| Chance a campfire lights surrounding grass | not set | ASSUMPTION | No measured rate anywhere; only Lewis and Ferguson's accounts |
| Forage quality curve shape between year 0 and year 6 since fire | linear fall from 2 to 3x down to 1x | ASSUMPTION | Allred gives direction and the 2 to 3x ratio, not the curve shape |
| Hours to set and watch a burn | about 4 hours of one person's day | ASSUMPTION | Lewis notes trappers "didn't watch over the fire"; no hours measured |

## 6. Cost and performance
- Decided cell size is 128 m (decision A1). The 220 km map (48,400 km2) then has about 2.95 million cells (48,400 / 0.016384). One `uint16` (`days_since_burn`), one `float32` (`fine_fuel`) and one `uint8` (`curing`) per cell is about 7 bytes, so about 21 MB (ESTIMATE). A coarser fire grid (256 m) would cut this 4 times if needed.
- Fire spread only runs on days with a burning cell, over a small active list. Most days cost nothing. The within-day reach step means a big wind-driven fire can touch thousands of cells in one tick; that is a short burst, not a steady cost.
- FFMC needs a running daily dryness calculation per weather region, not per cell; weather systems already roll across the map (decision B2), so this rides on them.
- Grazer attraction to burns is computed only where herds are (decision E1: animals are moving groups), not per cell.
- Lock-in risk: if forage gets only one number (amount), adding quality later means touching every eater. Add the quality field and `curing` now even if fire is built later.

## 7. Test / yardsticks (checking only, never tuning)
- Lightning fires per year on the map should land near 29 to 120 at grassland rates, more if forest is counted, with about three quarters in July and August.
- Without any human burning, mean fire return on mixed-grass cells should come out near 8 to 15 years; on fescue edge grassland 15 to 40 years; on boreal-type forest about 30 to 130 years. Big gaps mean the spread physics or the curing curve is wrong. (Modern suppressed Boreal Plains, about 213 years, is only an outer bound.)
- Fire size should be very skewed: a few fires should make most of the burned area (Canada: 3% of fires make 97% of area).
- If bands burn, their burns should be smaller and more scattered than lightning fires (Martu pattern) and in spring and autumn. If they burn mostly in summer for many generations, check the memory weighting. Note: the curing physics already makes summer burns fail, so a spring and autumn pattern is partly physics, partly memory.
- Hunting returns on fresh burns should rise for grazer hunting (Martu lizard case: about +40%). Moose use of burned ground should jump within a year and peak a decade or more later.
- Fire-scar mosaic near long-used camps should be finer-grained than far from camps.
- Burning may never appear in some runs (decision E3). Count how many runs, and how many generations it takes when it does.

## 8. Open problems for the owner
- **Decided (E3):** burning is discovered only after people see what lightning fires do; it may never happen. Small question left: should a hearth fire that escapes by accident also count as "seeing a fire's effect"? It is not lightning, but it shows the same thing.
- **Decided (C2):** fire keeping and fire making are separate; setting a burn needs either a kept fire or the making skill.
- **Grass fire models are from Canada (O-1, official) and Australia (CSIRO).** Neither was fitted on 12,000-year-old northern prairie. Northern mixed-grass fuel loads were not measured in anything read.
- **Minimum fuel load to carry fire** has no source. The models gate on curing and moisture, not load.
- **Campfire escape probability:** still none anywhere. It must come out of the spread physics plus weather, and be checked against the qualitative record.
- **Parkland berry peak after fire:** first fruit in year 2 is sourced (saskatoon); the peak year and chokecherry response are not.
- **Saskatchewan-specific lightning density and a pre-suppression fire cycle** for Prince Albert NP (Weir, Johnson and Miyanishi 2000) were not read.
- **Animals at 12,000 years ago:** bison data are modern bison standing in for Bison antiquus; horse, camel and caribou also grazed then, with no burn-preference data.
- **Existing code:** the plant layer has one forage number per cell and a fixed regrowth rate in `world_big.regrow`; fire needs quality, curing and time-since-burn fields. Design only; no code changed.

### Changed in research pass 2
- Spread chance ASSUMPTION replaced by the Canadian FBP O-1a/O-1b head-fire model (SOURCED), with CSIRO as a check; added a within-day reach step because fires cross a 128 m cell in minutes.
- New per-cell `curing` field; spread near zero below 50 to 60% curing (SOURCED). Fuel load now gates spread rather than scaling it.
- Return interval: the central-prairie 15 years replaced by northwestern mixed-grass 8 to 15, fescue edge 15 to 40, boreal 30 to 130 (all SOURCED). Open problem closed.
- Plant response: saskatoon fruit in year 2, blueberry gain only after light burns, grass dip and 2 to 10 year recovery, moose 5 to 6 fold use (all SOURCED, stand-in regions). Berry peak year stays ASSUMPTION.
- Added fuel consumed (100% dormant, 80 to 95% growing season) and Canadian lightning area shares.
- Decision E3 applied (lightning sighting needed, may never happen); decision C2 applied (keeping vs making); costs re-done at 128 m cells on the 220 km map; grazer data marked as modern stand-ins.
