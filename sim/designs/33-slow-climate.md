# 33. Slow long-run climate from 12,000 years ago (a climate time-series driver)

## 1. What it is
A driver that tells the land layer, month by month and year by year, how much warmer or colder and wetter or drier the map is than today, following real pollen reconstructions. Today's climate comes from measured Saskatoon station records (Environment and Climate Change Canada, ECCC). Year-to-year swings come from the measured spread at that station. Two sourced reconstructions disagree on the early Holocene, so the driver has two versions and Tyler's decision is to run and compare both. The land re-zones slowly from it: potential vegetation shifts first, then forest and grass spread or retreat at measured migration speeds. Nothing says "farming starts at date X".

## 2. Why it matters to the sim
- The start (12,000 years ago, ice 400 to 700 km north) is, in the prairie pollen series, about 3.9 C colder in July than today, warming to today's July by 8,000 years ago. The other series says the boreal region north of the prairies was warmer and drier. A frozen modern climate would hide both stories.
- Slow change forces moves: forest creeps, grass expands into drying ground, lakes shrink, game ranges shift.
- Year-to-year noise was 3.5 C in the code, about three times the real annual spread. That overstates hard years and would kill bands for a wrong reason.
- The owner's rule: climate decides when farming is even possible. This driver supplies warmth, frost-free season and water per cell; plant rules decide the rest.

## 3. Mechanism

**3.1 Calendar (lock-in).** Sim years count back in calendar years before 1950 (cal BP). Sources in radiocarbon years are converted with Dalton et al. 2020 Table 1: 13.0 14C ka = 15.5 cal ka; 12.0 = 14.2; 11.5 = 13.5; 11.0 = 12.8; 10.5 = 12.1; 10.25 = 11.8; 10.0 = 11.5; 9.6 = 11.0; 9.5 = 10.9; 9.0 = 10.3; 8.5 = 9.6; 8.0 = 9.0; 7.7 = 8.7; 7.6 = 8.5. Greenland "b2k" dates subtract 50. Start = 12,000 cal BP. Day 0 = 1 January.

**3.2 Driver table (built once at world start).** One row per sim month:
| Field | Meaning |
|---|---|
| `t_july_off` | July offset from today, C (from the version's series) |
| `t_jan_off` | January offset from today, C |
| `p_mult` | precipitation multiplier versus today |
| `noise_t` | this month's random departure, C (seeded, monthly-mode only, see 3.6) |
| `noise_p` | this year's precipitation multiplier departure (seeded) |
| `ice_wind` | 0 to 1: how far the wind-direction table is shifted toward easterlies (3.8) |
| `event` | id of any dated marker (chronicle only, 3.7) |
Slow parts are interpolated from the published 100-year steps to months. 144,000 rows x about 16 bytes is about 2.3 MB (ESTIMATE; format ASSUMPTION).

**3.3 Version A: prairie series (Viau et al. 2006, "CANPR", 141 pollen sites).** July mean, Canadian prairies, as offset from the 0 ka value (17.62 C):
| cal ka | 12.0 | 11.7 | 11.0 | 10.5 | 10.0 | 9.5 | 9.0 | 8.5 | 8.2 | 8.0 | 7 | 6 | 5 | 4 | 2 | 0 |
|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|---|
| July C | 13.77 | 15.06 | 14.85 | 15.74 | 15.16 | 16.52 | 16.84 | 16.95 | 17.23 | 17.60 | | | | | | 17.62 |
| Offset | -3.85 | -2.56 | -2.77 | -1.88 | -2.46 | -1.10 | -0.78 | -0.67 | -0.39 | -0.02 | -0.84 | -0.55 | -0.43 | -0.57 | -0.66 | 0 |
- The build reads every 100-year value straight from the NOAA file (no smoothing choice). Adjacent centuries swing 0.5 to 1.2 C in the file; that is partly method noise and is kept as published.
- Winter in version A: no prairie winter series exists. `t_jan_off` uses the Northern Hemisphere coldest-month series (Marsicek et al. 2018): -3.53 C at 10.9 ka, -1.28 at 10.0, -0.85 at 9.0, -0.41 at 8.0, -0.10 at 6.0. Held at -3.53 from 12.0 to 10.9 ka. Using a hemisphere series for one region is an ASSUMPTION.

**3.4 Version B: central boreal series (Viau and Gajewski 2009, 50 to 70 N, 80 to 120 W, includes central Saskatchewan and Manitoba sites).** Offsets versus 0 ka:
| cal ka | 11.9 / 11.8 | 11.0 | 10.0 | 9.0 | 8.0 |
|---|---|---|---|---|---|
| July offset C | +0.9 (11.9) | +1.8 | +2.8 | +1.9 | +0.7 |
| January offset C | +4.5 (11.8) | +3.0 | +2.8 | +1.2 | +1.4 |
- Held at the 11.9 / 11.8 values from 12.0 ka (ASSUMPTION). After 8 ka, read on from the same NOAA file (R4 read it only to 8 ka; the build must check the file covers later centuries).
- **The conflict is real and unresolved.** Version A says 12 to 10 ka July was 2.5 to 3.9 C COLDER than today; version B says 1.8 to 2.8 C WARMER and January about 3 C warmer. Same method (modern analogue technique), different regions and site sets: prairies vs the boreal belt to the north. The map at 52 N sits at the boundary. Neither is applied blindly; both are run (decision F5, see 8.1).

**3.5 Precipitation (both versions).** The only sourced early Holocene series is Viau and Gajewski 2009 (central boreal), annual anomaly: 11.3 ka -133 mm; 11.0 -62; 10.2 -131; 10.0 -99; 9.0 -44; 8.0 -4. Applied as p_mult = (cell's modern annual + anomaly) / cell's modern annual. Against Saskatoon's 353.7 mm: 0.62, 0.82, 0.63, 0.72, 0.88, 0.99 (ESTIMATE). Held at the 11.3 value from 12.0 ka (ASSUMPTION). Applying a boreal-region mm anomaly to a prairie cell is an ASSUMPTION (the boreal baseline is likely wetter, so the ratio may overstate drying). Mid-Holocene (after 8 ka): the same file if it continues; else the Bartlein et al. 1984 northern Midwest range (10 to 25% below today) as a piecewise ASSUMPTION. Version A uses this same precipitation series, since no prairie precipitation series was found.

**3.6 Today's climate and the year-to-year spread (replaces the 3.5 C assumption).**
1. **Modern field.** Use ECCC 1981 to 2010 Saskatoon monthly normals (primary, not the old secondary values): monthly mean, mean daily max and min, precipitation (table in section 5). Daily values come from interpolating the 12 monthly normals (this replaces the old pure sine wave, so the real spring lag is kept). Elevation by lapse rate 6.5 C/km.
2. **Offsets for every month.** offset(d) = (J + W)/2 + (J - W)/2 x cos(2 pi (d - 196) / 365), with J = `t_july_off`, W = `t_jan_off`, day 196 = 15 July (ESTIMATE rule; the blend shape between July and January is an ASSUMPTION).
3. **Year-to-year spread (monthly mode).** Each month draws `noise_t` from a normal distribution with that month's measured standard deviation: Jan 4.79, Feb 4.08, Mar 3.43, Apr 2.04, May 1.65, Jun 1.69, Jul 1.34, Aug 2.07, Sep 1.58, Oct 1.67, Nov 3.82, Dec 4.57 C. Annual precipitation multiplier draws `noise_p` with coefficient of variation 0.24 (normal shape ASSUMPTION; mean 1). Carry-over from one year to the next is about zero, so draws are independent.
   - Known shortfall: independent monthly draws give an annual-mean spread of about 0.87 C, below the measured 1.16 to 1.17 C (ESTIMATE: sqrt of the sum of the 12 squared SDs, divided by 12). Real months are partly correlated; that correlation is not sourced. Report it in the run log; do not inflate.
4. **Daily mode (when the daily weather generator is on, decision B2).** Do NOT add `noise_t` on top of the daily process. The measured daily anomalies already contain the year-to-year part: a day-to-day carry-over process with January's measured daily spread 8.9 C and carry-over 0.80 gives a monthly-mean spread of about 4.8 C, matching the measured 4.79 (ESTIMATE: sqrt(8.9^2 / 31 x 1.8 / 0.2)). July gives about 1.19 C vs measured 1.34. So in daily mode the ECCC monthly SDs are a CHECK the generator must pass, not an input. Adding both would double the spread.
5. **Frost from real minimum temperature.** Daily min and max come from the monthly mean max and min (diurnal range about 13.6 C in July, 10.6 C in January). This replaces the "daily mean below 0 C" stand-in. Checks: last spring frost about 21 May, first autumn frost about 15 Sep, 117 frost-free days (89 to 149 across years).

**3.7 Abrupt events: markers, not cold.**
- **Younger Dryas** (Greenland 12,896 to 11,703 b2k, so it ends about 11,653 cal BP; the sim starts about 350 years before its end). Neither prairie series shows it; the interior cooling was muted. No extra offset. Its sourced map effect is on the ice and lakes (retreat slowed to 160 m/yr or less; Lake Agassiz fell about 12.9 cal ka), which happen off-map or before the start.
- **8.2 ka event.** No dip in either series (version B's drop at 8.2 ka is within its noise). In Minnesota it shows as a lasting shift to drier, windier, more open conditions with north-westerly dust off the dry Lake Agassiz floor, not a cold pulse. No number exists, so it is a chronicle marker only; the driver does not change.

**3.8 Winds off the distant ice (decision A3 revised).** Dune and lake-shore evidence shows near-ground winds from the NE, E and SE within about 150 km of the ice edge, mainly in winter, spring and fall, driven by the high-pressure area over the ice and cold air draining off it. Above about 912 hPa the flow stayed westerly (a shallow effect). Today the prevailing winds at Saskatoon are S, SW, W and NW.
- **Distance assumption (stated plainly).** At 12 ka the ice edge was about 400 to 700 km north of 52 N, moving away at up to 160 m/yr in the Younger Dryas and faster afterwards, and about 670 to 780 km north by 10.3 cal ka (58 to 59 N, read by eye). So the map is 3 to 5 times farther from the ice than the dune evidence band. The case for easterlies here rests on the iTRACE model box (52 to 58 N, 110 to 120 W: easterly after 16 ka, weaker 14 to 12 ka) and on Saskatchewan and Alberta dunes showing easterly to south-easterly winds 13 to 9 ka, most of them north of 53 N.
- **Rule (switch, run both).** `ice_wind` on: in winter, spring and fall, the modern 8-sector direction table is mirrored east-west (shares of SW, W, NW swap with SE, E, NE), scaled by `ice_wind` from 1 at 12 ka to 0 at 9 ka (linear taper; both the mirror and the taper are ASSUMPTIONS; the 9 ka end comes from the dune record). Summer unchanged. No speed increase (the only katabatic speed, above 14 m/s, is for the much larger Last Glacial Maximum ice) and no extra cold (temperature is already in the pollen series). `ice_wind` off: modern table throughout. Wind direction feeds fire spread (item 18), snow drifting, dune direction (item 30) and the weather signs people can learn (item 24: today an E or SE wind is a rain sign; under an ice-high it may not be, and people must learn that, not be told).

**3.9 What the land layer does with it.**
- **Every month (or day in daily mode):** temperature and precipitation per cell from 3.6 plus the version's offsets. Snowpack, freezing degree-days (for ice and frost, item 32), growing degree days, frost-free days and water balance follow.
- **Every decade, re-zone in two steps.** (1) Potential vegetation from the decade's mean climate (tundra below a warm-month mean of about 10 C; forest where water allows; grass where too dry). (2) Actual vegetation spreads only from existing patches, at most its migration speed x 10 years per decade; retreat comes from normal death of standing plants (rate not sourced). Check: the first cover after ice in the region was a no-modern-match open community, then white spruce parkland with prairie herbs (Saskatchewan about 12.1 to 11.5 cal ka), then grassland in the south.
- **Plants and farming.** Each plant carries its own growing degree day needs, frost-free days and water. Climate gates; people decide.

## 4. Plugs into
- **L1 Clock:** sim year to cal BP. **L2 Land:** temperature and precipitation fields, snowpack, freezing degree-days, biome map. **L3:** capacities, plant needs, game following biomes.
- **Item 31:** snow and rain for floods and lakes. **Item 32:** daily temperature for ice and frozen ground; snow depth. **Item 30:** wind direction for dunes; frost for digging. **Item 18:** wind and dryness for fire. **Item 24:** weather signs. **Item 21:** daily temperature for spoilage.
- **Replaces** in `sim.py`: `year_anom = gauss(0, 3.5)` and `rain = gauss(1.0, 0.25)`; in `world_big.temperature`: the untagged 18 C half-swing peaking at day 137.

## 5. Numbers table
| Quantity | Value | Tag | Source or arithmetic |
|---|---|---|---|
| Prairie July mean (version A), 100-yr steps | 13.0 ka 11.26 ... 12.0 13.77; 10.0 15.16; 8.0 17.60; 0 17.62 C | SOURCED | Viau, Gajewski, Sawada and Fines 2006, JGR 111:D09102, [NOAA data file](https://www.ncei.noaa.gov/pub/data/paleo/pollen/recons/northamerica/viau2006namerica-temp.txt) (re-read in R4) |
| Warming 12 to 8 ka (version A) | about 3.8 C | ESTIMATE | 17.60 - 13.77 |
| Values before 12.9 ka | few sites, swing wildly | SOURCED (data) | same file; not used (start is 12 ka) |
| Central boreal July, January, precipitation anomalies (version B) | see 3.4 and 3.5 | SOURCED | Viau and Gajewski 2009, J. Climate 22:316, [NOAA data file](https://www.ncei.noaa.gov/pub/data/paleo/pollen/recons/northamerica/viau2009boreal-canada.txt) (R4) |
| Hold of version B values from 12.0 to 11.9 / 11.8 ka; precipitation from 12.0 to 11.3 ka | rule | ASSUMPTION | series starts later |
| Precipitation multipliers vs Saskatoon | 0.62 (11.3), 0.82 (11.0), 0.63 (10.2), 0.72 (10.0), 0.88 (9.0), 0.99 (8.0) | ESTIMATE | (353.74 + anomaly) / 353.74 |
| Boreal mm anomaly applied to prairie cells | rule | ASSUMPTION | regional caveat |
| Coldest-month anomaly, NH (version A winter) | -3.53 / -1.28 / -0.85 / -0.41 / -0.10 C at 10.9 / 10 / 9 / 8 / 6 ka | SOURCED | Marsicek et al. 2018, [TemperatureReconstructions2.csv](https://paleo.ltrr.arizona.edu/reconstructions/marsicek2018/TemperatureReconstructions2.csv) |
| Using it for this region; hold at -3.53 before 10.9 ka | rule | ASSUMPTION | no prairie winter series |
| Modern Saskatoon monthly means (C), Jan to Dec | -15.45, -12.54, -5.37, 4.68, 11.18, 15.83, 18.46, 17.63, 11.40, 3.96, -5.96, -13.16 | SOURCED | ECCC normals 1981 to 2010, station 4057120, [GeoMet API](https://api.weather.gc.ca/collections/climate-normals/items?CLIMATE_IDENTIFIER=4057120&f=json&limit=2000) (R4) |
| Mean daily max / min, July and January | 25.26 / 11.61; -10.14 / -20.70 C | SOURCED | same |
| Monthly precipitation (mm), Jan to Dec | 14.77, 8.83, 15.64, 22.74, 42.96, 65.79, 60.33, 42.57, 35.44, 18.78, 13.03, 12.86; year 353.7 | SOURCED | same |
| Year-to-year SD of monthly mean (C), Jan to Dec | 4.79, 4.08, 3.43, 2.04, 1.65, 1.69, 1.34, 2.07, 1.58, 1.67, 3.82, 4.57 | SOURCED | same |
| Year-to-year SD of annual mean | 1.16 to 1.17 C (n = 29); year-to-year carry-over 0.00 to 0.11 | SOURCED (computed from ECCC daily) | R4 2.8; R5 2.2 |
| Annual precipitation CV | 0.24 (mean 351.6, SD 82.8 mm; driest 160, wettest 523) | SOURCED / ESTIMATE | ECCC daily (R4); 82.8 / 351.6 |
| Normal shape for the precipitation draw | rule | ASSUMPTION | no source on distribution shape |
| Annual spread from independent monthly draws | about 0.87 C | ESTIMATE | sqrt(sum of 12 squared SDs) / 12 |
| Daily anomaly SD and carry-over (for the daily-mode check) | January 8.9 C, lag-1 0.80; July 3.2 C, lag-1 0.62 | SOURCED (computed) | R5 2.2, ECCC daily |
| Monthly spread implied by the daily process | January about 4.8 C; July about 1.19 C | ESTIMATE | sqrt(sd^2 / 31 x (1 + r) / (1 - r)) |
| Offset blend between July and January | cosine, peak day 196 | ASSUMPTION (shape) / ESTIMATE (day) | 15 July = day 196 |
| Frost dates (check) | last spring day 141; first autumn day 258; 117 frost-free days; 89 to 149 across years | SOURCED | ECCC normals; R5 2.7 |
| Growing degree-days above 5 C, today | 1,645.7 per year | SOURCED | ECCC normals (R4) |
| Prevailing wind today | SW Dec to Feb; S Apr, May, Oct, Nov; W to NW Jun to Sep | SOURCED | ECCC normals (R4); 8-sector seasonal shares in R5 2.3 |
| Ice-edge winds | NE, E, SE within about 150 km of the ice; 71 of 81 dated records westerly overall; easterlies mostly Alberta and Saskatchewan dunes after about 15 ka | SOURCED | Conroy, Karamperidou and Grimley 2025, [Quaternary Research](https://core-cms.cambridgecore.org/core/services/aop-cambridge-core/content/view/B3F7672CDF24E4368A0064CBE4EE11F1/S0033589424000620a.pdf/near-surface-winds-at-the-southern-laurentide-ice-margin-through-the-last-deglaciation.pdf) (R5) |
| Model box 52 to 58 N, 110 to 120 W | westerly until 16 ka, then easterly, weaker 14 to 12 ka; dunes E to SE 13 to 9 ka | SOURCED (coarse model) | same |
| High Level dunes, 56 to 59 N | NE then SE from 13.4 ka; SE 11.7 to 11.0 ka; stopped about 10.3 ka as forest grew | SOURCED | Wolfe et al. 2007, [GSC CR 2007-B4](https://download-telecharger.services.geo.ca/pub/nrcan_rncan/publications/STPublications_PublicationsST/223/223690/cr_2007_b04.pdf) (R5) |
| Ice edge distance from 52 N | about 400 to 700 km at 12 cal ka; about 670 to 780 km at 10.3 cal ka | SOURCED (fig) / ESTIMATE | Dalton et al. 2020 Fig. 12 by eye (R4); (58 to 59 - 52) x 111 km |
| Retreat rate | 340 to 380 m/yr (Bolling-Allerod); 160 m/yr or less (Younger Dryas) | SOURCED | Norris et al. 2020, [OSTI](https://www.osti.gov/pages/servlets/purl/1837631) (R4) |
| Ice-wind mirror rule and taper to 0 at 9 ka | rule | ASSUMPTION | no direction shares or speed sourced for 12 ka at 400+ km |
| Younger Dryas (Greenland) | 12,896 to 11,703 b2k | SOURCED | Rasmussen et al. 2006, [AWI PDF](https://epic2-clone.awi.de/12532/1/Ras2005a.pdf) |
| Younger Dryas in prairie series | none (11.88 C at 12.9 ka rising to 15.06 at 11.7) | SOURCED (data) | Viau 2006 file (R4) |
| Younger Dryas pattern | strong in north-east US, muted in north-central | SOURCED | [GRL 2020, USGS record](https://pubs.usgs.gov/publication/70224302) |
| 8.2 ka in Minnesota | shift to open, windy, dusty (NW dust from the dry Agassiz floor), lasting; not a cold pulse | SOURCED (abstract) | QSR 21:1763 (2002), [USGS record](https://pubs.usgs.gov/publication/70207733) (R4) |
| 8.2 ka in prairie series | no clear dip (16.89 at 8.4 to 17.60 at 8.0) | SOURCED (data) | Viau 2006 file |
| Mid-Holocene rain, northern Midwest | 10 to 25% below today | SOURCED | Bartlein, Webb and Fleri 1984, [abstract](https://www.cambridge.org/core/journals/quaternary-research/article/abs/holocene-climatic-change-in-the-northern-midwest-pollenderived-estimates/A78408F051E9F19C8F02B544E1FFB5FC) |
| Bartlein et al. 2011 gridded climate | covers only 6 and 21 ka | SOURCED (scope) | [Reading record](https://centaur.reading.ac.uk/29667/) (R4) |
| Tree migration | most trees under 260 m/yr; spruce about 70 m/yr | SOURCED | Feurdean et al. 2013, [PMC3753317](https://pmc.ncbi.nlm.nih.gov/articles/PMC3753317) |
| Crossing the 220 km map | about 850 years (260 m/yr); about 3,100 years (70 m/yr) | ESTIMATE | 220,000 / 260; / 70 |
| First vegetation after ice | non-analog open community, then white spruce parkland (Saskatchewan about 12.1 to 11.5 cal ka) | SOURCED (abstract) | Yansa 2003, [GSA](https://gsa.confex.com/gsa/inqu/webprogram/Paper54712.html) (R4) |
| Tundra limit | warm-month mean below about 10 C | SOURCED (Project doc) | research/2026-10-14-sim-biome-shares-ice-age-to-holocene.md (Binney et al. 2017) |
| Lapse rate | 6.5 C per km | SOURCED (Project doc) | research/2026-10-14-sim-biome-areas-modern-and-scales.md |
| Retreat speed of a biome | from standing-plant death rate, not set | ASSUMPTION | gap |
| GDD thresholds per wild plant | not set | ASSUMPTION | gap |

## 6. Cost and performance
- Monthly mode: one offset and one noise value per month for the whole map, plus a per-cell lapse correction. On 2.95 M cells (128 m) a few array operations per month, about 5 to 10 ms (ESTIMATE: item 34 measured about 22 ms per operation on 11.8 M cells, so about 5.5 ms on 2.95 M). Cheaper still if evaluated lazily for touched cells.
- Daily mode: one regional draw per day (weather crosses the map in 3 to 4.5 h, so the map is nearly in step), negligible.
- Decade re-zone: about 0.12 s at 128 m; about 2.5 minutes over 1,200 decades (ESTIMATE).
- Two versions mean two full runs per seed (or more with the ice-wind switch): double CPU, no extra memory.
- **Lock-ins:** (1) the cal BP calendar and the radiocarbon table; (2) climate stored as offsets from a sourced modern field; (3) monthly vs daily mode must not both add year noise (3.6 step 4).

## 7. Test / yardsticks
- Monthly mode, modern climate, 100 synthetic years: monthly SDs should come back at the ECCC values (code check); report the annual SD (expected about 0.87 vs real 1.17, a known shortfall).
- Daily mode: the generator must reproduce ECCC monthly SDs, frost dates, 110 to 121 wet days a year, annual precipitation CV 0.21 to 0.24 (R5). Real check, not tuned.
- Spruce parkland should arrive in the 12.1 to 11.5 cal ka window or later; forest edges should move over centuries at 70 to 260 m/yr.
- Mid-Holocene: drier ground, lower closed lakes, more salt crust.
- Compare versions A and B on the same seed: biome shares, lake levels, fire, band survival. Report both; never pick the one that "looks right".
- Compare `ice_wind` on and off: dune directions, fire directions, snowdrift patterns.
- GDD5 for today's climate should be near 1,645.7 (code check); the rise over the Holocene compared with Marsicek's more than 300.

## 8. Open problems for the owner
1. **Second version is Viau and Gajewski 2009, not Bartlein.** Decision F5 said "Viau and Bartlein". Bartlein et al. 2011 covers only 6 and 21 ka, so it cannot drive 12 to 8 ka. Version B is the sourced alternative that disagrees with version A. Confirm this substitution.
2. **Winter in version A** uses a hemisphere series held flat before 10.9 ka; version B has a regional winter that says the opposite sign. A regional chironomid (midge fossil) or winter record would settle it; none was found for Saskatchewan or Manitoba.
3. **Ice winds at 400 to 700 km.** The dune evidence is within about 150 km of the ice. Tyler's decision keeps cold winds off the distant ice; this design runs it as a switch with an unsourced mirror rule. Pushback: on the evidence, `ice_wind` off may be the more honest default at 52 N; run both and compare.
4. **Month-to-month correlation of anomalies** is not sourced, so monthly mode undershoots annual spread (0.87 vs 1.17 C).
5. **Spatial modern field.** Only Saskatoon temperatures are fully tabulated. Prince Albert (431 mm) and Regina (388 mm) precipitation tables in R5 could set a north-south gradient across the map (shape ASSUMPTION). Not yet in the spec.
6. **GDD thresholds per plant** and **biome retreat death rates** are not sourced.
7. **Which wild plants exist** decides whether farming can ever happen (content decision).

**Decided (moved out of open problems):** region and start (52 N, 12 ka, no live ice, A3 revised and A7); run two climate versions and compare (F5); convert radiocarbon to calendar years (F5; table in 3.1); yearly noise now sourced (was open problems 7 and 1 of the first pass); real daily weather is the target (B2), with monthly mode as the fallback.

**Changed in research pass 2**
- Year-to-year noise: 3.5 C (untagged) replaced by month-dependent ECCC SDs (July 1.34, January 4.79) and precipitation CV 0.24; in daily mode the SDs become a check, not an input.
- Modern baseline upgraded to primary ECCC normals (July 18.46, January -15.45), and the yearly sine wave replaced by the 12 monthly normals.
- Version B (Viau and Gajewski 2009) added; conflict with version A stated; both run.
- Precipitation 11.3 to 8 ka now sourced (boreal series) instead of an unsourced curve.
- Frost from real daily minimum temperature; frost dates added as checks.
- Younger Dryas and 8.2 ka confirmed absent in the prairie series; 8.2 ka becomes a chronicle marker.
- Ice-wind rule added with the distance assumption; radiocarbon table added.
- Rain-shadow row removed (no mountains on the 52 N template).

**Build spec for S2**
- *Inputs:* master seed; `climate_version` (A or B); `ice_wind` (on or off); start 12,000 cal BP; mode (monthly for S2; daily when the weather generator lands); cell heights for lapse rate.
- *Data files to read at build:* Viau 2006 NOAA file (CANPR column, every 100-yr step from 12.0 ka to 0); Viau and Gajewski 2009 NOAA file (July, January, annual precipitation); Marsicek 2018 CSV (`NH.MTCO.sig`); ECCC Saskatoon normals (monthly mean, max, min, precipitation, monthly SDs). Store each with its URL in the ledger.
- *Rules:* daily base = monthly normals interpolated; offset(d) = (J + W)/2 + (J - W)/2 cos(2 pi (d - 196)/365); lapse 6.5 C/km; p_mult = (P + anomaly) / P; monthly mode noise_t ~ Normal(0, SD of that month), noise_p ~ Normal(1, 0.24), independent years; daily mode adds no noise_t; daily min and max from monthly mean max and min; ice_wind mirror and taper as in 3.8; no Younger Dryas or 8.2 ka offsets.
- *Outputs per cell (lazy where possible):* daily or monthly mean, min, max temperature; precipitation; freezing degree-days since freeze-up (item 32); snowpack (rain vs snow by daily mean below 0 C, ASSUMPTION until the generator's phase rule is set); GDD5; frost-free days; decade biome map; regional wind direction table.
- *Stays ASSUMPTION (flag in run log):* version holds before series start, hemisphere winter in A, boreal precipitation on prairie cells, offset blend shape, normal draw shapes, ice-wind mirror and taper, snow phase rule.
- *S2 checks:* modern run returns ECCC monthly means and SDs; GDD5 near 1,645.7; frost-free near 117 days; no tundra on the plains at 12 ka in version A (Saskatoon July 18.46 - 3.85 = about 14.6 C, above the 10 C limit; ESTIMATE).
