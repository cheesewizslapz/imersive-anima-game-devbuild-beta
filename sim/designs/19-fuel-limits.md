# Design 19: Fuel limits (DRAFT, not locked)

Date 2026-10-14, research pass 2 folded in the same evening. Layers: L3 Living nature, L4 Bodies, L6 Knowledge and making, L8 Settlement. Strands: energy, materials, water, space and movement.

## 1. What it is
Every fire eats fuel, and someone has to walk out, pick it up and carry it home. Wood holds a known amount of heat per kilogram, but only dry, dead, hand-sized wood is easy to gather. Around a camp the easy wood runs out, so the walk gets longer each week. On treeless prairie people burned dried dung and, in the Ice Age, bone. In winter, fire also has to melt snow for drinking water.

## 2. Why it matters to the sim
- Fuel is the second hidden cost of winter after food. A band that camps on open prairie in winter will freeze or burn its stores of time, even with food.
- Wood running out near camp is a real push to move camp, separate from food running out. Bands will choose winter camps in wooded valleys for fuel, which the Plains record shows (Brink, see table), without any rule saying so.
- Smoking, pottery, salt boiling and later metal all compete for the same fuel. Without a fuel budget those inventions are free, which breaks rule 4 (everything costs).
- Over generations, long-stay camps strip the deadwood around them; this links to design 20 (overuse).

## 3. Mechanism (emergent)
**What each cell holds:**
- `dead_wood` (kg per hectare of fallen wood). Starts from forest type (table). Two parts: `small` (can be broken and carried by hand) and `large` (needs an axe or fire to cut down). Only `small` is gatherable with stone tools at the start.
- `dead_wood_input` (kg per hectare per year): new deadfall from the living stand. Estimated as decay rate times standing load (table). Fire (design 18) removes part of `dead_wood`.
- `dung` (kg per hectare, dry): laid down by grazers where they graze (bison mainly), drying in sun and wind, rotting slowly. Only on cells grazers used. Grazers are moving groups (decision E1), so dung follows their real paths.
- `bone` is not a cell stock; it is a camp by-product from butchering.

**What each band and household holds:**
- `fuel` store in kg, by kind (wood, dung, bone, later charcoal), kept dry or wet. Wet fuel burns for less heat (green wood about 60% of air-dry heat per kg, table).
- A kept fire (decision C2: fire keeping and fire making are separate skills, both known at start). A kept fire burns fuel all the time it is kept; letting it die is free but then someone must know fire making to light a new one.

**Each day, fuel use is physics:**
1. Cooking and light: a base draw per person per day.
2. Warmth (heat-loss model): heat needed = shelter heat-loss slope (watts per degree) x (inside temperature people keep minus outside temperature from the real daily weather). Fuel burned = heat needed / (heat in the fuel x fire efficiency). For now every skin shelter uses the one measured stand-in: a Mongolian felt tent (ger), about 120 W per degree C (low confidence, table). Shelter type (L8) changes the slope later: each extra insulating layer, such as a tipi liner, cuts loss about 10 to 20%; an open smoke hole and door leak more. Wind raises air leakage (ger air changes jumped 2 to 3 times with a stove draught and more with the door open).
3. Melting snow for water (winter, when no open water is near): about 0.42 MJ per litre to take snow at -20 C to water at +10 C, so about 27 g of air-dry wood per litre at perfect efficiency, divided by real fire efficiency. Water need comes from design 11.
4. Work fires: smoking (kg wood per kg fish or meat; the meat rate is borrowed from fish, an ASSUMPTION, see table), pottery firing (kg fuel per kg clay), salt boiling, later kilns. Each job states its fuel cost up front; if the fuel is not in store, the job cannot start.
5. If the store is short, fires burn smaller: less warmth (cold harm in L4) or uncooked food or less water. Nobody is told to fetch wood; time spent on wood in the day's hours budget (decision B1) rises because people feel cold and remember cold nights.

**Gathering:**
- A person spending hours on wood walks to the nearest cells with `small` dead wood, picks it up and carries a load home. Cost per trip = walking time out and back (both ways, loaded on the way back; snow and bog multiply walking cost through design 32's terrain factors) plus picking time. Load per trip and loads per day are sourced (table).
- Each trip removes wood from cells. Near cells empty first, so walk time grows. That rising cost feeds the existing move decision; no extra rule is needed.
- A hand-axe or later axe opens the `large` pool (felling and splitting cost hours; see design 20 and the survival-numbers doc).
- On open prairie, the same work can pick up dry dung if the person knows it burns (a discovery, see below).

**Discoveries (never scripted):**
- "Dung burns": anyone who sees a dry dung pat catch fire (for example in a grass fire or near a hearth) can remember it. The gain shows up when they use it on a cold night with no wood.
- "Bone burns": fresh, greasy bone thrown on a fire flares. Bone only keeps burning with a small wood start (table), and gives a hot, short fire. Remembered when it saves a cold night.
- "Dry wood burns better than green": learned from smoky, weak fires with green wood.
These enter L6 as knowledge with no prerequisite beyond fire; they spread by teaching and die with their holders.

## 4. Plugs into
- Reads: L2 real daily weather (temperature, wind, rain, snow); L3 forest type, `dead_wood`, grazer group locations; L4 cold harm; L8 shelter type; design 11 water need; design 18 fire events; design 32 terrain factors for walking.
- Writes: L3 `dead_wood`, `dung`; L4 energy spent walking and carrying (kcal), cold harm; L6 knowledge (dung, bone, dry wood); L8 fuel stores; water made from snow; move pressure (via walking cost).
- Strands: energy (heat per kg, kcal spent fetching), materials (fuel kinds), water (snow melting), space and movement (radius of depletion).

## 5. Numbers
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Heat in green wood, 50% moisture | 9.5 MJ/kg | SOURCED | FAO, Energy values table https://www.fao.org/4/T0269e/t0269e0c.htm |
| Heat in air-dried wood, 20% moisture | 15.5 MJ/kg | SOURCED | same |
| Heat in bone-dry wood, non-resinous / resinous | 18 to 20 / 22 to 23 MJ/kg | SOURCED | same |
| Green wood heat as share of air-dry | about 61% | ESTIMATE | 9.5 / 15.5 = 0.61 |
| Ger (felt tent) modelled heating load, plain 2-layer ger | 11,472 kWh per year | SOURCED | Braham, Oskierko-Jeznacki, Hakkarainen 2019, UNICEF report https://www.design.upenn.edu/sites/default/files/files/191011_YearTwo_MongolianGer_UNICEF_rev2.pdf |
| Ger measured average inside temperature (plain ger, electric heat) | 6.6 C | SOURCED | same |
| Ulaanbaatar heating season: mean outdoor temperature and length | -11.8 C; 212 days | SOURCED | Switch Off Air Pollution / GERES / BEEC 2020, Winter Monitoring Report https://www.switch-asia.eu/site/assets/files/2829/winter_monitoring_report_2019-2020_final.pdf |
| Ger heat-loss slope (used as the stand-in for all skin shelters) | about 120 W per degree C | ESTIMATE (low confidence) | 11,472 kWh / (212 d x 24 h) = 2.25 kW; / (6.6 - (-11.8) = 18.4 K) = 122 W/K. Mixes two reports for the same city. A ger is not a tipi or windbreak; stand-in only |
| Where a ger loses heat (with stove) | air leakage 36%, floor edge 20%, walls 17%, roof 16%, roof hole 6%, door 5% | SOURCED | Braham et al. 2019 (above), model |
| Air changes per hour: no stove, roof hole covered / stove burning / door and roof hole open | 0.8 to 1.5 / 2.2 to 3.9 / 5 to 12 | SOURCED | same (tracer gas tests) |
| Each extra insulating layer | cuts heat loss 10 to 20% | SOURCED | same |
| Tipi liner | 1.2 to 1.5 m high, a winter feature that insulates and stops draughts (no thermal number) | SOURCED | Wikipedia "Tipi" https://en.wikipedia.org/wiki/Tipi |
| Heat-loss slope of a tipi or windbreak | above 120 W/K likely (open smoke hole leaks like an open ger) | ASSUMPTION | Reasoning from the ger air-change rows, not a measurement |
| Wood to hold a ger 25 C above outside | about 3 kW = 263 MJ/day = about 17 kg air-dry wood/day at 100% efficiency | ESTIMATE | 122 x 25 = 3.05 kW; x 86,400 s = 263 MJ; / 15.5 MJ/kg |
| Open fire efficiency (share of wood heat that warms the shelter or the water) | not set; about 50% fits the cross-check below | ASSUMPTION | No source found. The cross-check only shows 50% is not absurd |
| Inside temperature people keep | not set; ger yardstick 6.6 C | ASSUMPTION | People choose how much to burn; no forager measurement |
| Energy to take snow at -20 C to water at +10 C | about 0.42 MJ per litre | ESTIMATE (physics) | warm ice 2.1 kJ/kg/K x 20 = 42 kJ; melt 334 kJ (Wikipedia "Enthalpy of fusion" https://en.wikipedia.org/wiki/Enthalpy_of_fusion); warm water 4.19 x 10 = 42 kJ; total 418 kJ (R6) |
| Wood to melt 1 L of snow | about 27 g air-dry wood at 100% efficiency | ESTIMATE | 0.418 / 15.5 MJ/kg = 0.027 kg |
| Band of 35 drinking 2.5 L each from snow | about 2.4 kg wood/day at 100% efficiency | ESTIMATE | 35 x 2.5 L x 27 g = 2.36 kg; divide by real efficiency. 2.5 L from survival-numbers (Howard and Bartram 2003) |
| Fuelwood use, cold mountain village (3,200 m, small families), winter | 4.32 kg per person per day | SOURCED | Rawat et al. 2009, Biomass and Bioenergy (abstract) https://agris.fao.org/search/en/records/65df22eb4c5aef494fe0386d |
| Same, autumn / summer | 2.25 / 1.38 kg per person per day | SOURCED | same |
| Cross-check: Lahaul winter use for a household of 8 vs the ger estimate | about 35 kg/day vs 17 kg/day at 100% efficiency; agree if about half the heat reaches the room | ESTIMATE | 8 x 4.32 = 34.6; R6 cross-check. Check only, not an input |
| Energy spent collecting fuelwood, same villages | 52 to 92 MJ per person per year | SOURCED | Rawat et al. 2009 |
| Same in food terms | about 12,400 to 22,000 kcal per person per year | ESTIMATE | 51.9 MJ / 4.184 = 12,400 kcal; 91.9 / 4.184 = 22,000 |
| Warm-climate household, wood for cooking | 6.7 kg per household per day | SOURCED | Lusambo and Mbeyale 2021, Tanzania (abstract) https://repository.costech.or.tz/items/26f2fb03-9667-40d5-b2cd-906b75bcd6bb/full |
| Yearly wood per person, cold climate, using the Lahaul seasons | about 0.96 t | ESTIMATE | 120 d x 4.32 + 120 d x 2.25 + 125 d x 1.38 = 518 + 270 + 173 = 961 kg. Season lengths are an ASSUMPTION. Yardstick now, not an input |
| Cross-check: early-1800s cold-climate firewood per person | 0.9 to 2.3 t per year | SOURCED | Project doc research/2026-10-14-sim-pass3-settlements-and-limits.md (Kander, as estimated there) |
| Band of 35, wood per year | about 34 t | ESTIMATE | 35 x 0.961 t = 33.6 t |
| Fallen wood a person can gather and carry per day | about 250 kg, in loads of 20 to 25 kg | SOURCED | Project doc research/2026-10-14-sim-survival-numbers.md (Thunder Said Energy) |
| Band labour for wood per year, wood near camp | about 134 person-days | ESTIMATE | 33,600 / 250 = 134. Rises as the walk lengthens |
| Fallen log load, southeastern Canadian boreal stands | 17.8 to 111.5 t/ha, mean 51.1 t/ha | SOURCED | Hely et al. 2000, Can. J. For. Res. https://sites.ualberta.ca/~flanniga/publications/2000%20Hely%20et%20al%20Coarse%20woody%20debris%20in%20the%20southeastern%20Canadian%20boreal%20forest%20-%20composition%20and%20load%20variations%20in%20relation%20to%20stand%20replacement.pdf |
| By type: aspen / birch / spruce and cedar | 17.8 to 89.2 / 26.0 to 111.5 / 26.8 to 52.2 t/ha | SOURCED | same. Aspen loads fall with stand age, birch stay high, spruce lowest |
| Decay rate of logs and stumps (conifers, other species cited) | 0.013 to 0.036 per year (logs); 0.06 (pine stumps); 0.08 (spruce stumps) | SOURCED | Janisch et al. 2005, Ecoscience https://andrewsforest.oregonstate.edu/sites/default/files/lter/pubs/pdf/pub4305.pdf |
| New deadfall per hectare per year (if load is steady) | about 0.7 to 1.8 t/ha/yr | ESTIMATE | log decay rate x mean log load: 51.1 x 0.013 = 0.66; 51.1 x 0.036 = 1.84 |
| Extra deadfall from stumps | not counted | ASSUMPTION | No stump load per hectare read for our forest types; the 0.7 to 1.8 range is a likely underestimate |
| Share of fallen wood that is hand-sized (breakable without an axe) | 20% | ASSUMPTION | No source found for the size split in our forest types |
| Hectares of forest a band strips of small wood in its first year | about 3.3 ha | ESTIMATE | 33,600 kg / (51,100 x 0.20) = 3.3 ha. Depends wholly on the 20% assumption |
| Wood to smoke fish, traditional kiln | 1.41 to 1.81 kg per kg fish | SOURCED | Makawa, Kaunda and Kapute 2019, AJFAND https://ajfand.net/Volume19/No2/Kapute17205doc.pdf |
| Wood to smoke meat | same as fish, 1.41 to 1.81 kg per kg meat | ASSUMPTION | No source read for smoking meat. Borrowed from the fish rate. Research gap |
| Pottery bonfire with dung: 10 firings, 25 small pots from 25 kg clay | about 36 kg camel dung plus about 9 kg sheep dung in all; 1.5 to 3.4 h each; 552 to 689 C peak | SOURCED | Sidoro 2019, EXARC Journal https://exarc.net/sites/default/files/2026-02/Experimental%20Bonfirings%20of%20Pottery%20with%20Camel%20Dung%20Fuel%2C%20Jordan%2C%20July%202018%20_%20The%20EXARC%20Journal.pdf |
| Fuel per kg of clay fired in an open bonfire | about 1.4 to 2.1 kg dung per kg clay (camel dung only) | ESTIMATE, VERIFY | 36 to 52 kg dung / 25 kg clay. Adding the sheep dung gives about 1.8 to 2.4. The paper's own totals conflict; re-read Sidoro 2019 before use |
| Salt from brine springs, wood-fired kettles | 30 gallons of brine per bushel of salt; 2 bushels per kettle per day (7 kettles, 1858); brine pits 4 to 5 ft deep | SOURCED | Petch 2006, Manitoba History 51 https://www.mhs.mb.ca/docs/mb_history/51/saltmaking.shtml (Manitoba springs; Saskatchewan springs not confirmed) |
| Wood per kettle-day of salt boiling | not set | ASSUMPTION | The salt yields are sourced; the wood burned was not given |
| Heat in dried cattle dung | 13.6 to 15.3 MJ/kg (ash 14 to 23%); literature 11.6 to 18.4 | SOURCED | Lee, Ha and Oa 2025, Processes 13:2417 https://www.mdpi.com/2227-9717/13/8/2417 |
| Buffalo chips: no sparks (safe in tents); chips with plum pits burned hot and long | qualitative | SOURCED | Welsch, Encyclopedia of the Great Plains https://plainshumanities.unl.edu/encyclopedia/doc/egp.ii.007.html |
| Dung chips poor fuel inside a tipi; winter camps in wooded valleys for wood | qualitative | SOURCED | Project doc research/2026-10-14-sim-pass2-game-and-pre-horse-plains.md (Brink 2008) |
| Grazer dry-matter intake | 2.5% of body weight per day | SOURCED | Project doc research/2026-10-14-sim-pass3-farming-numbers.md (Alberta Agriculture, cattle) |
| Share of eaten dry matter that comes out as dung | 50% | ASSUMPTION | Digestibility of wild prairie forage not read |
| Dry dung per adult bison cow (473 kg) per day | about 5.9 kg | ESTIMATE | 473 x 0.025 x 0.50 = 5.9 kg. Modern bison weight; Bison antiquus was larger (no weight read) |
| Dry dung laid per km2 per year at 5 to 10 bison per km2 | about 11 to 22 t | ESTIMATE | 5.9 x 365 = 2,150 kg per bison; x 5 to 10. Modern bison density (Project doc pass2-game), a stand-in for 12,000 years ago |
| Bone as fuel: wood needed to start | 5% of the bone's weight; then bone alone keeps burning | SOURCED | Costamagno et al. 2010, P@lethnologie https://blogs.univ-tlse2.fr/palethnologie/wp-content/files/2010/en-GB/Palethnology-2010-GB-14-Costamagno-etalii.pdf |
| Bone fire flame time and heat | 112 to 356 minutes; 561 to 692 C outdoors | SOURCED | same |
| Fast feeding vs slow feeding | fast feeding uses 54% more bone for the same flame time | SOURCED | same |
| Bone mass lost when burned | 65% average | SOURCED | same |
| Peat as fuel | grows about 1 mm a year; burned once cut and dried | SOURCED | Project doc research/2026-10-14-sim-ecosystem-by-terrain.md (Wikipedia Peat) |

## 6. Cost and performance
- Decided cell size is 128 m (decision A1): about 2.95 million cells on the 220 km map. Two `float32` per cell for dead wood (small, large) and one for dung is about 35 MB (ESTIMATE: 12 bytes x 2.95 million). Could live on a coarser grid (256 m) at a quarter of the cost, since gatherers sweep many cells anyway.
- Deadfall input and dung decay are one multiply per cell per season, not per day.
- The heat-loss draw is one multiply per household per day using that day's temperature. Cheap.
- Gathering is already a per-person activity; the only new cost is choosing the nearest non-empty cell, which can reuse the existing nearest-resource search.
- Lock-in: if fuel stays one number (`common["wood"]` today), adding dung, bone and wet versus dry later touches every fire user. Make fuel a small dictionary by kind now. Make shelter heat loss a property of the shelter object now, so tipi, liner and windbreak values can replace the ger stand-in later without touching fire users.

## 7. Test / yardsticks (checking only)
- Yearly wood per person in a cold-season camp should land near 0.9 to 2.3 t (Kander) and per-day winter use near 4 kg per person (Lahaul). These are now yardsticks, not inputs. Large misses point at the heat-loss stand-in or the fire efficiency guess.
- Wood gathering should take roughly 100 to 200 person-days a year per band of 35 near fresh forest, and climb with camp age. (ASSUMPTION: a band drawn around the 134 person-day ESTIMATE; no separate source.)
- On the prairie, bands with dung knowledge should winter farther from trees than bands without it; bands without it should drift to wooded valleys in winter (Plains pattern).
- Fuel shortage, not food, should sometimes be the reason a winter camp moves.
- Snow melting should be a visible but small share of winter wood (a few kg a day per band at the guessed efficiency), not the main draw.

## 8. Open problems for the owner
- **Decided (E2, updated after research pass 2):** shelter firewood now comes from a heat-loss model, using the felt ger at about 120 W per degree C as the stand-in for every skin shelter (low confidence). The Lahaul village numbers move to the yardstick list. Still missing: a measured tipi or windbreak heat loss, open-fire efficiency, and the inside temperature people kept. A 2013 experimental winter-shelter study (Arctic, Antarctic, and Alpine Research 45(3):372) was blocked twice and is the best next source.
- **Decided (C2):** fire keeping and fire making are separate; a kept fire costs fuel all the time it is kept.
- **Hand-sized share of deadwood (20%)** is a guess; the whole depletion radius depends on it.
- **Aspen decay rate** not found; the decay range is from conifers in Oregon and stumps in Europe.
- **Dung digestibility and chip decay** on the prairie are not sourced; prairie fuel supply is therefore only an order of magnitude. Bison antiquus body size and density are not sourced; modern bison stand in.
- **Salt boiling:** brine-to-salt yields are now sourced (Manitoba); wood per kettle-day is not. Surface brine springs in Saskatchewan are an inference, not confirmed.
- **Conflicts with existing code:** `sim.py` uses fixed wood numbers (`need_w = 30 if season in (2, 3) else 10`, a gather amount of `3.0`, burn `0.6` per household) and one regrowth rate in `world_big.regrow`. These are dials under the brief's rules and should be replaced by this design's quantities. Design only; no code changed.

### Changed in research pass 2
- Shelter heat ASSUMPTION ("comfort temperature and heat-loss slope, not set") replaced by a heat-loss model with the ger stand-in, about 120 W/K (ESTIMATE, low confidence), plus sourced ger leak shares, air changes and 10 to 20% per insulating layer. Lahaul figures moved from input to yardstick. Fire efficiency and inside temperature are new ASSUMPTION rows.
- New fuel job: melting snow, 0.42 MJ per litre, 27 g wood per litre at perfect efficiency (ESTIMATE from physics).
- Salt boiling: brine yields added (SOURCED, Manitoba); wood per kettle-day still a gap.
- Decisions E1 (grazers as moving groups lay the dung), C2 (keeping vs making), B1 (hours budget) and B2 (real daily weather) applied; costs re-done at 128 m cells; bison rows marked as modern stand-ins for Bison antiquus.
