# R9: Winter and rough-ground travel, grass fire, Saskatchewan geology

Research helper output, 2026-10-14. Scope: the three topics in the R9 assignment. Project docs `research/2026-10-14-sim-ecosystem-by-terrain.md` and `research/2026-10-14-sim-era1-stone-to-neolithic.md` were read first, plus design files 18, 30 and 32; numbers they already hold are not repeated unless this pass checked or extended them.

Note on method: partway through this pass the shared web-search budget for this turn ran out (a hard limit across all helpers). After that, only pages already returned by earlier searches, or pages at known addresses, could be read. Topic C (geology) was hit hardest; its gaps are listed with the best next sources.

Tags used in the Confidence column: **High** (primary source or official manual read in full), **Medium** (primary source read as abstract, or a good secondary source read in full), **Low** (Wikipedia or a single weak source, or a stand-in from another region). "ESTIMATE" means my own arithmetic from the sourced numbers, with the working shown.

---

## 1. Summary

- **Snow travel now has sourced equations, not just three table points.** Pandolf, Haisman and Goldman (1976) give terrain factor T = 1.30 + 0.082 x D, with D the footprint depth in cm. That reproduces the Soule and Goldman values (2.5 at 15 cm, 3.3 at 25 cm, 4.1 at 35 cm) and runs smoothly to any depth. Snowshoes cut footprint depth to about 5 cm in a field test (Knapik et al. 1996), so T falls to about 1.7. Each kg on the feet adds roughly 7 to 10% to energy cost. Richmond et al. (2019) refine the snow factor using snow density.
- **Bog:** Soule and Goldman's swamp factor is 1.8 on average, ranging 1.64 to 2.28 by speed and load. Richmond et al. (2015) recommend 3.5 for very soft swamp. No muskeg-specific human study was found.
- **Ice:** the US Army Corps of Engineers manual gives ice growth as h = alpha x sqrt(freezing degree-days), with alpha from 2.7 (windy lake, no snow) down to 0.7 (sheltered small river). A sheet bears P = h squared / 100 (metric tons, cm), which works out to 3 cm in theory for one person. Public safety guidance is 10 cm (Minnesota) or 15 cm (Canadian Red Cross). White snow-ice counts as half.
- **Ground freezing:** the maximum frost table near Saskatoon (St. Denis) is about 1.2 m, deepest in cold winters with little snow.
- **Grass fire:** two sourced spread models give head-fire speeds of about 2 to 6 km/h at 20 km/h wind in fully cured grass. One is CSIRO (Cheney et al. 1998); the other is the Canadian FBP O-1 grass model, with its equations taken from the official Canadian Forest Service code. Fuel load is not an input to the Cheney model. Curing (the share of grass that is dead and dry) and fuel moisture matter most.
- **Fire frequency:** lightning starts 6 to 25 fires per 10,000 km2 per year on the northern plains, with 73% in July and August. The modelled historical fire return interval is 8 to 15 years for northwestern mixed-grass prairie. In the Prince Albert National Park fescue grassland it is 15 to 40 years (Weir 1996). Across the Canadian boreal before about 1850 the fire cycle was 30 to 130 years. On the modern (fire-suppressed) Boreal Plains, 43% of large fires are lightning-caused and they cause 69% of the area burned.
- **After a burn:** saskatoon resprouts vigorously and fruited in the second summer after a fire. Grasses dip for one season and then recover in 2 to 10 years. Aspen suckers about double after a hot fire (design 18 already holds this).
- **Geology:** confirmed so far:
  - Knife River flint origin and spread. It is never found in bedrock, only in terrace gravels in North Dakota. It reached Ohio and Pennsylvania, about 1,700 to 2,000 km from the source.
  - Whitemud kaolin clay, up to 23 m thick, across southern Saskatchewan.
  - Cypress Hills quartzite and chert cobble gravels, typically 40 m and up to 80 m thick.
  - Saline lakes (Little Manitou about 180 g/L salt) and the Manitoba brine springs with their salt yields.
- **Still missing:**
  - Swan River chert.
  - Saskatchewan ochre sources.
  - Till thickness.
  - Silicified wood in Saskatchewan.
  - A measured digging rate in m3 per hour with antler pick or digging stick. Only a Grime's Graves labour estimate was found, about 0.67 t of chalk per person-day including hoisting.
  - Walking speed (rather than energy) in snow and bog, measured directly.

---

## 2. Findings tables

### A. Travel in winter and over rough ground

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read: full/abstract | Confidence |
|---|---|---|---|---|---|---|
| Pandolf load-carriage equation | M = 1.5W + 2.0(W+L)(L/W)^2 + T(W+L)(1.5V^2 + 0.35VG); M watts, W body kg, L load kg, V m/s, G grade %, T terrain factor | W | US Army lab (USARIEM), 1977 | Pandolf, Givoni and Goldman 1977, J Appl Physiol 43:577, as written out in Knapik et al. 1996 [ARL-TR-1175](https://apps.dtic.mil/sti/pdfs/ADA318339.pdf) | full (Knapik report) | High |
| Terrain factors (mean) | blacktop 1.0; dirt road 1.1; light brush 1.2; heavy brush 1.5; swampy bog 1.8; loose sand 2.1 | multiplier on walking term | US Army field trials, about 1970 | Soule and Goldman 1972, J Appl Physiol 32:706, tabled in [Knapik 1996](https://apps.dtic.mil/sti/pdfs/ADA318339.pdf) and [Pandolf equation (Wikipedia)](https://en.wikipedia.org/wiki/Pandolf_equation) | full (secondary tables) | High |
| Spread of the Soule and Goldman factors by speed and load | swamp 1.64 to 2.28; light brush 1.07 to 1.37; heavy brush 1.40 to 1.94 | multiplier | same trials | Richmond, Potter and Santee 2015, J Sport Hum Perf 3(3), Table 1 [PDF](https://jhp-ojs-tamucc.tdl.org/jhp/article/view/67/pdf_17) | full | Medium (the source notes the column layout of the old table is partly inconsistent) |
| Soft snow factor, three points | 2.5 at 15 cm, 3.3 at 25 cm, 4.1 at 35 cm depth | multiplier | US Army, about 1970 | Soule and Goldman 1972 via [Wikipedia Pandolf equation](https://en.wikipedia.org/wiki/Pandolf_equation) | full (secondary) | High |
| Snow factor as a function of footprint depth | T = 1.30 + 0.082 x D (D = depth the foot sinks, cm) | multiplier | US Army snow trials | Pandolf, Haisman and Goldman 1976, Ergonomics 19:683, equation quoted in [Knapik 1996](https://apps.dtic.mil/sti/pdfs/ADA318339.pdf) | full (secondary quote); original not read | High |
| Check: same equation at 15/25/35 cm | 2.53 / 3.35 / 4.17 | multiplier | ESTIMATE | 1.30 + 0.082 x D; matches Soule and Goldman within 2% | n/a | n/a |
| Refined snow factor using snow density | z = h x (1 - rho0/1.186); eta = 0.0005z^3 + 0.0001z^2 + 0.1072z + 1.2604 (h snow depth, rho0 snow density; units not stated in abstract) | multiplier | review of published US Army data | Richmond, Potter, Looney and Santee 2019, Applied Ergonomics 73:48-54, doi 10.1016/j.apergo.2018.08.017 (abstract read via [PubMed 30487109](https://pubmed.ncbi.nlm.nih.gov/30487109/), fetched through the Europe PMC record) | abstract | Medium |
| Hard snow factor | 1.6 (tentative) | multiplier | Givoni and Goldman, 1970s | [Richmond et al. 2015](https://jhp-ojs-tamucc.tdl.org/jhp/article/view/67/pdf_17) | full | Medium |
| Very soft swamp factor (recommended) | 3.5 | multiplier | derived from vehicle trafficability data (very low cone index) | Richmond et al. 2015, Table 11 (same URL) | full | Medium |
| Silt and clay factor by soil strength | eta = 1.0 + 2.5/(CI - 4.8) for cone index CI 7 or more; treat CI under 7 as swamp | multiplier | CRREL trafficability data | Richmond et al. 2015, Eq 17 | full | Medium |
| Mud or slippery ground (wet clay, ice) | 1.7 | multiplier | Crowell et al. 1999 mud average | Richmond et al. 2015, Table 11 | full | Medium |
| Snowshoe footprint depth | 4.9 to 5.6 cm mean (deepest 5.7 to 6.9) in 8 cm new powder over 60 cm base | cm | Marines, US, -3 to 2 C | [Knapik et al. 1996 ARL-TR-1175](https://apps.dtic.mil/sti/pdfs/ADA318339.pdf) | full | High |
| Snowshoe walking oxygen use at 4 km/h | downhill 2.4%: 16.8 to 20.2; uphill 2.4%: 21.0 to 24.5 | mL O2 per kg per min | same, 4 subjects, 73 kg mean, 4 snowshoe models | same | full | High (n = 4) |
| Same, in watts | about 1.22 to 1.78 L O2/min, roughly 425 to 620 W (1 L O2 = 5 kcal) | L/min | same | same | full | High |
| Snowshoe mass | 2.0 to 3.0 | kg per pair | 1990s military models | same | full | High (modern frames; a bentwood and rawhide shoe will differ) |
| Pandolf underestimate with snowshoes | 3 to 16% low | % | same | same | full | High |
| Cost of weight on the feet | +7 to 10% energy per 1 kg added at the foot; foot load costs 5 to 7 times the same load on the back | % | literature cited in Knapik 1996 | same | full | Medium |
| Older snowshoe trials | 9 cm footprint, 3.7 km/h: 35 mL/kg/min (Rodgers et al. 1965); 3.7 km/h: 17.5 mL/kg/min (Buskirk et al. 1956); one subject used more energy on snowshoes than without | mL/kg/min | 1950s-60s US Army | Table 11 in Knapik 1996 | full (secondary) | Medium |
| Walking speed on snowshoes in that trial | 3.9 to 4.2 (held to a target pace) | km/h | Knapik 1996 | same | full | Medium (a set pace, not a free choice) |
| March rate, normal foot march day | 32 km in 8 h at 4 km/h (roads); forced marches up to 56 km/24 h, 96 km/48 h, 128 km/72 h | km/h, km | US Army FM 21-18, 1990 | [FM 21-18 Foot Marches](https://elon.edu/assets/docs/rotc/FM%2021-18%20Foot%20Marches.pdf) | full | High (military, modern loads) |
| Load effect on distance | about 2 km less per 6 h for every 10 lb (4.5 kg) carried above 40 lb (18 kg) | km | same | same | full | Medium |
| Emergency porter loads | up to 120 lb (54 kg) for several days at about 20 km a day | kg, km/day | same | same | full | Medium |
| Tobler hiking function | v = 6 x exp(-3.5 x abs(S + 0.05)) km/h; S = rise/run | km/h | fitted to Imhof's Swiss walking data | Tobler 1993, NCGIA Technical Report 93-1, [PDF](https://escholarship.org/content/qt05r820mz/qt05r820mz.pdf). The report shows the function only as "Figure II", "estimated from empirical data given by Imhof (1950, pp 217-220)". The written formula is as given in [Wikipedia](https://en.wikipedia.org/wiki/Tobler%27s_hiking_function) and the [movecost docs](https://www.rdocumentation.org/packages/movecost/versions/3.0.0/topics/mc_cost_functions) | full (Tobler report; formula only in the figure) | High |
| Original data | Imhof, E. 1950, Gelaende und Karte, Rentsch, Zurich, pp 217-220 | n/a | Swiss mountain walking | cited in Tobler 1993 | not read | Medium |
| Tobler multipliers | off-path x 3/5 (0.6); horseback x 5/4 (1.25) | multiplier | Tobler 1993 | [Wikipedia, citing Tobler 1993](https://en.wikipedia.org/wiki/Tobler%27s_hiking_function) | full (secondary) | Medium (not found in the text of the report itself, which only has the figure) |
| Tobler peak and flat speeds | 6 km/h at about -2.86 degrees; 5.04 km/h on flat | km/h | n/a | same | full | High (follows from formula) |
| Ice growth (Stefan's equation) | h = alpha x sqrt(AFDD) (AFDD = accumulated freezing degree-days since freeze-up) | cm, deg C days | US practice, after Michel 1971 | US Army Corps of Engineers EM 1110-2-1612, Ice Engineering, 2002 with Change 1, 15 Dec 2005, Eq 2-10 [PDF](https://www.damtoolbox.org/images/8/8a/Ice_Engeering_USACE_Document.pdf) | full | High |
| alpha, metric (cm, deg C-days) | windy lake, no snow 2.7; average lake with snow 1.7 to 2.4; average river with snow 1.4 to 1.7; sheltered small river 0.7 to 1.4 | cm per sqrt(deg C day) | same, Table 2-2 | same | full | High |
| alpha, imperial (inches, deg F-days) | 0.80; 0.50 to 0.70; 0.40 to 0.50; 0.20 to 0.40 | in per sqrt(deg F day) | same | same | full | High |
| Freezing degree-days needed for 10 cm / 15 cm ice | lake with snow (alpha 1.7): 35 / 78; river with snow (alpha 1.4): 51 / 115; sheltered small river (alpha 0.7): 204 / 459 | deg C days | ESTIMATE | (h/alpha)^2 | n/a | n/a |
| Ice thickness after 500 / 1,000 / 1,500 AFDD | lake with snow (1.7): 38 / 54 / 66 cm; river with snow (1.4): 31 / 44 / 54 cm | cm | ESTIMATE | alpha x sqrt(AFDD) | n/a | n/a |
| Ice bearing capacity | P = h^2 / 100 (P metric tons, h cm), for clear black ice below 0 C | t | EM 1110-2-1612 Eq 8-8 | same PDF | full | High |
| Minimum ice for one 91 kg person (engineering) | 3 cm (1.26 in) | cm | worked example in EM 1110-2-1612 | same | full | High (no safety margin for flaws, cracks or current) |
| White (snow) ice | counts as half its thickness of clear ice | rule | same; also Canadian Red Cross | same; [Red Cross](https://redcross.ca/blog/2016/1/is-that-ice-safe) | full | High |
| Public safety guidance, one person | 10 cm new clear ice (Minnesota DNR, 2023); 15 cm for walking or skating alone, 20 cm group, 25 cm snowmobile (Canadian Red Cross); grey ice "not safe" | cm | US and Canada | [MN DNR](https://dnr.state.mn.us/news/2023/12/01/caution-paramount-ice-season-gets-underway) (via design 32); [Canadian Red Cross](https://redcross.ca/blog/2016/1/is-that-ice-safe) | full (Red Cross); MN via design 32 | High |
| Ground frost depth near Saskatoon | maximum frost table about 1.2 m; deepest in cold winters with little snow; mean max spring snow water equivalent 62 mm (1994-2017) | m | St. Denis National Wildlife Area, SK, 1990s to 2010s | Bam et al. 2019, Earth Syst Sci Data 11:553 (citing Hayashi et al. 2003) [PDF](https://essd.copernicus.org/articles/11/553/2019/essd-11-553-2019.pdf) | full | High for this site |
| Frost depth controls | each foot of undisturbed snow cuts frost depth by about the same amount; frost goes deeper in silt and sand than in clay | rule | Canada, NRC | Penner 1962, Canadian Building Digest CBD-26 [page](https://web.mit.edu/parmstr/Public/NRCan/CanBldgDigests/cbd026_e.html) | full | Medium (rule of thumb) |
| Wading limits | still water over 1.2 m, or current over 0.8 m/s in shallows, difficult and dangerous for adults | m, m/s | Australian EMA advice | ARR Project 10, People and Vehicle Stability (G. Smith, UNSW WRL) [PDF](https://arr.ga.gov.au/__data/assets/pdf_file/0006/40488/ARR_People_and_Vehicles_stability.pdf) | full | High |
| Depth x velocity limits | children (height x mass 25 to 50 m-kg): 0.4 m2/s; small children (under 25 m-kg) unsafe even at 0.4; adults moderate hazard under 0.6 (Cox, Shand and Blacka 2010); trained adults about 0.8; extreme hazard over 1.2 for all adults | m2/s | flume tests (Abt 1989; Takahashi 1992; RESCDAM 2001; Cox, Yee and Ball 2004) | same | full | High |
| Flume test ranges | Abt et al. 1989: 20 adults, depth 0.4 to 1.2 m, velocity 0.8 to 3 m/s, D x V 0.7 to 2.1 at failure; children aged 6 to 8: D x V 0.3 to 0.6 | m, m/s | lab flumes | same | full | High |

### B. Grass fire

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read: full/abstract | Confidence |
|---|---|---|---|---|---|---|
| CSIRO grassland head-fire spread (Cheney, Gould and Catchpole 1998), wind U at 10 m in km/h | U under 5: R = (a + bU) x phiM x phiC. U 5 or more: R = (c + d x (U-5)^0.844) x phiM x phiC. R in km/h. Natural pasture a, b, c, d = 0.054, 0.269, 1.4, 0.838. Grazed or cut = 0.054, 0.209, 1.1, 0.715. Eaten-out = 0.027, 0.1045, 0.55, 0.3575 | km/h | Australian annual grasslands | Cheney et al. 1998, Int J Wildland Fire 8:1-13; equations as coded by CSIRO [Spark model library](https://research.csiro.au/spark/resources/model-library/csiro-grassland-models) | full (CSIRO code page); paper not read | High |
| Moisture function | phiM = exp(-0.108 x M) for dead fuel moisture M up to 12%; above 12%: 0.684 - 0.0342M (U up to 10) or 0.547 - 0.0228M | factor | same | same | full | High |
| Curing function (Cruz et al. 2015) | phiC = 0 below 20% curing; else 1.036 / (1 + 103.989 x exp(-0.0996 x (C - 20))) | factor | Australia | same | full | High |
| Experimental basis | 121 experimental fires in plots 100 x 100 m to 200 x 300 m; wind 2.9 to 7.1 m/s; dead fuel moisture 2.7 to 12.1%; observed spread 0.29 to 2.07 m/s (1.0 to 7.5 km/h) | count, m/s | Northern Territory, Australia, 1986 | Sullivan 2009 review [arXiv 0706.4128](https://arxiv.org/pdf/0706.4128) | full | High (stand-in region: Australian grasses) |
| Fuel load in Cheney model | not an input; pasture state (natural, grazed, eaten-out) stands in for it | n/a | same | same (inputs listed) | full | Medium (the paper's explicit fuel-load finding was not read) |
| Example Cheney spread, natural pasture, 5% moisture, fully cured | U = 10 / 20 / 30 / 40 km/h gives 2.7 / 5.6 / 8.2 / 10.6 km/h; grazed 2.3 / 4.7 / 6.9 / 9.0; eaten-out 1.1 / 2.4 / 3.5 / 4.5 | km/h | ESTIMATE | equations above | n/a | n/a |
| Same at 10% moisture, natural | U 20 km/h: 3.3 km/h | km/h | ESTIMATE | same | n/a | n/a |
| Canadian FBP grass fuel types | O-1a matted grass: ROS = 190 x (1 - exp(-0.0310 x ISI))^1.4 x CF; O-1b standing grass: 250 x (1 - exp(-0.0350 x ISI))^1.7 x CF; ROS in m/min | m/min | Canada, Forestry Canada Fire Danger Group 1992 (ST-X-3) Eq 36 | official Canadian Forest Service R package cffdrs 1.8.20 (authors Cantin, Wang, Parisien, Wotton and others), file ROScalc.r [CRAN archive](https://cran.r-project.org/src/contrib/Archive/cffdrs/cffdrs_1.8.20.tar.gz) | full (code) | High |
| FBP grass curing factor (Wotton et al. 2009 Eq 35b) | CF = 0.005 x (exp(0.061 x C) - 1) for curing C under 58.8%; CF = 0.176 + 0.02 x (C - 58.8) above | factor | Canada | same | full (code) | High |
| Initial Spread Index | ISI = 0.208 x exp(0.05039 x wind km/h) x fF; fF = 91.9 x exp(-0.1386 m) x (1 + m^5.31 / 4.93e7); m from FFMC | index | Canadian FWI System | same, ISIcalc.r | full (code) | High |
| Default grass fuel load | 0.35 | kg/m2 (3.5 t/ha) | Canadian FBP default | same, FBPcalc.r | full (code) | High (a default, not a measured prairie value) |
| Example FBP O-1b spread, FFMC 90, fully cured | wind 10 / 20 / 30 / 40 km/h: 1.1 / 2.4 / 4.5 / 7.7 km/h; at 80% curing 0.7 / 1.4 / 2.7 / 4.6; at 60% curing 0.2 / 0.5 / 0.9 / 1.5 | km/h | ESTIMATE | equations above | n/a | n/a |
| Prairie curing season | spring: last year's dead grass dries after snowmelt and burns readily (O-1a); summer green-up, spread near zero below 50% curing; autumn: cured standing grass before snow (O-1b) | qualitative | Canadian Wildland Fire Information System | [CWFIS NDVI curing note](https://cwfis.cfs.nrcan.gc.ca/downloads/greenup/Satellite_NDVI_data_for_CWFIS_fire_danger_rating_in_Canada.pdf) | full | High |
| Rothermel-based grass fuel models (Anderson 1982) | FM1 short grass: 0.74 t/ac (1.66 t/ha) fine fuel, depth 1 ft, extinction moisture 12%, spread 78 ch/h (1.57 km/h), flame 4 ft. FM3 tall grass: 3.01 t/ac (6.75 t/ha), depth 2.5 ft, extinction moisture 25%, spread 104 ch/h (2.09 km/h), flame 12 ft. Both at 5 mi/h midflame wind, 8% dead moisture | t/ha, km/h | US, Albini 1976 table | Anderson 1982, USDA INT-GTR-122 [PDF](https://www.fs.usda.gov/rm/pubs_int/int_gtr122.pdf) | full (table) | High |
| Rothermel 1972 model basis | wind tunnel experiments plus Australian grassfire field data; basis of US NFDRS and BEHAVE | n/a | US | Sullivan 2009 [arXiv](https://arxiv.org/pdf/0706.4128) | full (summary) | Medium; Rothermel 1972 itself not read |
| Lightning fires, northern Great Plains | eastern ND 6.0; south-central ND 22.4; western ND 24.7; pine savanna SD/MT 91.7 | fires per 10,000 km2 per year | 1940-1981, 293 fires | Higgins 1984, J Range Mgmt 37(2):100-103 [USGS record](https://pubs.usgs.gov/publication/1001501) | abstract | High |
| Lightning fire season (plains) | 73% in July and August; rest April to June and September | % | same | same | abstract | High |
| Lightning fire size (suppressed) | 0.004 to 1,158 ha, mean 10.8 ha | ha | same | same | abstract | High (lower bound for unmanaged land) |
| Indigenous-set fire season, northern plains | peaks April (March to May) and October (July to early November); grass fuels burned in all seasons | months | historical accounts | Higgins 1986, via FEIS [Zouhar 2021, Fire regimes of plains grassland](https://www.fs.usda.gov/database/feis/fire_regimes/PlainsGrass_Prairie/all.html) | full | High |
| Modelled fire return interval, northwestern Great Plains mixed-grass prairie | 8 to 15 years (several LANDFIRE BpS models at 8, 13, 15); central mixed-grass 8 to 23 | years | LANDFIRE 2008 models | same FEIS synthesis, Table A2 | full | Medium (model, not tree-ring data) |
| Fire return interval, whole northern Great Plains | about 1 to 30 years; 1 to 5 on moist sites | years | review | same | full | Medium |
| Fescue grassland, Prince Albert National Park (prairie-boreal edge, SK) | historical return interval 15 to 40 years | years | Weir 1996 thesis, cited in Guedo and Lamb 2013, Can Field-Nat 127:50 | [Guedo and Lamb 2013 PDF](https://www.canadianfieldnaturalist.ca/index.php/cfn/article/download/1407/1401/5588) | full | Medium |
| Prince Albert NP fire trend | "significant change to less frequent fire disturbance since 1945", partly due to suppression | qualitative | PANP | Weir 1999 [PDF](https://www.cclmportal.ca/sites/default/files/2026-07/Weir.pdf) | full | Medium |
| Boreal fire cycle, Canada | 30 to 130 years before about 1850; 25 to 234 years from about 1850 to 1930s | years | Canada boreal (region-wide) | Zhang and Chen 2007, J For Res 18:55 [abstract](https://journal.hep.com.cn/jfr/EN/10.1007/s11676-007-0010-3) | abstract | Medium |
| Boreal recycling by lightning, northern Alberta | about every 80 to 90 years; 35 to 55 near Fort Smith | years | cited in Lewis and Ferguson 1988 | design 18 (already sourced) | n/a | Medium |
| Boreal Plains ecozone, modern | mean 2,214 km2/yr burned (1959-2007), range under 200 to 18,760 km2; 0.47% of forest per year (corrected value; first printed as 0.15%); 43% of large fires lightning-caused, 69% of area; fire season about 158 days, peak May | km2, % | 1959-2007, with suppression | Krezek-Hanes et al. 2011, Canadian Biodiversity Tech Report 6 [PDF](https://static1.squarespace.com/static/613fb778a76e244eef08775d/t/61b3c862b45919316d3e1598/1717008682603/No.6_Large+Fires_Aug+2011_ERRATUM_E.pdf) | full | High (modern, suppressed) |
| Implied modern Boreal Plains fire cycle | about 213 years | years | ESTIMATE | 100 / 0.47 | n/a | n/a |
| Canada national | lightning 35% of fires but 85% of area burned; 3% of fires exceed 200 ha but make 97% of area | % | 1959-1999 | Stocks, FAO FRA WP 55 [page](https://www.fao.org/4/AD653E/ad653e86.htm) | full | High |
| Fuel consumed | dormant-season grass fires consume about 100%; growing-season fires 80 to 95% | % | review | [FEIS Zouhar 2021](https://www.fs.usda.gov/database/feis/fire_regimes/PlainsGrass_Prairie/all.html) | full | Medium |
| Saskatoon berry after fire | top-killed; resprouts from root crown and rhizomes, "all plants sprouted vigorously" (59 to 90 sprouts per plant, Montana); 100% of regrowth on 21 Idaho burn plots was sprouts; fruited in the 2nd summer after a July wildfire (Montana); good seed crops only every 3 to 5 years anyway | qualitative, counts | US northern Rockies; one Alberta aspen site | Fryer 1997, FEIS Amelanchier alnifolia [page](https://www.fs.usda.gov/database/feis/plants/shrub/amealn/all.html) | full | Medium (stand-in region except Alberta) |
| Saskatoon frequency, annual spring burning | 16% of plots burned annually vs 8% unburned; cover not different | % frequency | Alberta aspen parkland | Anderson and Bailey 1980, via same FEIS | full (secondary) | Medium |
| Saskatoon cover after spring burn | 6.5% vs 5.0% unburned (yr 1), 8.2% vs 4.5% (yr 2) | % cover | British Columbia, Thomson 1988 | same FEIS | full (secondary) | Medium |
| Needle-and-thread grass | usually down for one season, up the next; cover +100% two years after a fire (North Dakota); recovery 2 to 10 years; June burns killed over 90% of plants in Idaho, August none | qualitative, % | ND (Kirsch and Kruse 1973); Idaho | Zlatnik 1999, FEIS Hesperostipa comata [page](https://www.fs.usda.gov/database/feis/plants/graminoid/hescom/all.html) | full | Medium |
| Western wheatgrass | frequency same or higher after May, Aug, Sept fires (ND); annual spring burning increased its density (Alberta aspen parkland, Anderson and Bailey 1980); Kansas March fire: yield -82% yr 1, -39% yr 2, full recovery yr 3 | qualitative, % | ND, AB, KS | Tirmenstein 1999, FEIS Pascopyrum smithii [page](https://www.fs.usda.gov/database/feis/plants/graminoid/passmi/all.html) | full | Medium |
| Burned grass in dry years | after below-average rain, burned plots can have fewer tillers and dry out earlier (less forage after early July) | qualitative | US plains | same | full | Medium |
| Blueberry (Vaccinium myrtillus, Eurasian stand-in) | resprouts from rhizomes after all but hot fires; sprouts per plant 180 at 400 C, 51 at 600 C, 22 at 800 C (Scotland); berry production peaks at stand ages 20 to 70 yr in some areas | counts | Scotland, Sweden, Montana | Tirmenstein 1990, FEIS (fetched URL vacmyr returned V. myrtillus, not V. myrtilloides) [page](https://www.fs.usda.gov/database/feis/plants/shrub/vacmyr/all.html) | full | Low (wrong species for Saskatchewan) |
| Aspen suckering | fire stimulates suckering; spring burns gave higher initial sucker density; cover regains in years as suckers grow; burns did not stop aspen encroachment long-term | qualitative | Prince Albert NP fescue grassland | [Guedo and Lamb 2013](https://www.canadianfieldnaturalist.ca/index.php/cfn/article/download/1407/1401/5588) | full | Medium |

### C. Saskatchewan geology and digging

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read: full/abstract | Confidence |
|---|---|---|---|---|---|---|
| Knife River flint origin | never found in bedrock. Probably formed where silica-rich groundwater met peat (likely source: the Camels Butte Member, Golden Valley Fm, Eocene). Found on Knife River and Spring Creek terraces (Dunn, Mercer, Oliver counties ND) and in preglacial and glacial gravels across SW North Dakota | n/a | North Dakota Geological Survey | Murphy 2014, ND Geo News, Winter 2014 [PDF](https://www.dmr.nd.gov/ndgs/documents/newsletter/2014Winter/Winter2014KnifeRiverFlint.pdf) | full | High |
| KRF piece size | 2 to 16 inches (5 to 40 cm) thick; illustrated block 6 in x 15 in | in | same | same | full | High |
| KRF quarrying | many shallow pits dug by Paleo-Indians into terrace deposits; used at least 13,000 years (Root et al. 1986) | yr | same | same | full | High |
| KRF transport | traded across the western US and as far east as Ohio and Pennsylvania (Yeager 2000) | qualitative | archaeology | same | full | High |
| KRF straight-line distances | quarries to central Ohio about 1,720 km; to Pennsylvania about 2,040 km; to Regina about 400 km; to Saskatoon about 630 km | km | ESTIMATE | great-circle from about 47.35 N, 101.9 W | n/a | n/a |
| Related ND tool stones | Rainy Butte chert (much of it fossil wood; a Clovis biface 8 in long made of it); Taylor Bed silcrete float over SW ND (0.5 to 3 ft thick); HS Bed flint (3 to 12 in thick, float over at least 50 sq mi) | n/a | ND | same | full | High |
| Quartzite and chert cobbles: Cypress Hills Formation | mainly well-rounded quartzite and chert pebbles, cobbles and boulders (some cemented as conglomerate), from the Rockies and the Montana igneous uplifts; typically about 40 m thick, up to 80 m; Middle Eocene to early Miocene; caps Cypress Hills and Swift Current plateaus, often under drift | m | SE Alberta, SW Saskatchewan | [Wikipedia Cypress Hills Formation](https://en.wikipedia.org/wiki/Cypress_Hills_Formation) (citing Leckie and Cheel 1989; Lexicon of Canadian Stratigraphy) | full (secondary) | Low-Medium |
| Clay: Whitemud Formation | white kaolinitic clay, sandstone and siltstone; up to 23 m thick; Maastrichtian; across the plains of southern SK (type locality Dempster's clay pit near Eastend); quarried since before 1920 for stoneware and refractory clay (Davis 1918) | m | southern SK | [Wikipedia Whitemud Formation](https://en.wikipedia.org/wiki/Whitemud_Formation) | full (secondary) | Medium |
| Clay: Claybank | Whitemud clay mined at the foot of the Dirt Hills (Massold Clay Canyons); first recorded 1886; fire brick 1914 to 1989 | n/a | Claybank, SK | [Wikipedia Claybank Brick Plant](https://en.wikipedia.org/wiki/Claybank_Brick_Plant) | full (secondary) | Medium |
| Glacial lake clays and silts | Lake Agassiz covered parts of SK about 13,000 yr ago, with a "Saskatchewan embayment" about 640 km along the Saskatchewan River route; glacial "Lake Saskatchewan" covered about 217 km of the North Saskatchewan River between Saskatoon and Prince Albert (Upham 1895); Agassiz lake silts formed the Red River Valley soils | km | late glacial | [Wikipedia Glacial Lake Agassiz](https://en.wikipedia.org/wiki/Glacial_Lake_Agassiz) | full (secondary) | Low-Medium (Upham 1895 is old) |
| Salt beds (deep) | Prairie Evaporite over 200 m thick near Saskatoon; intact salt usually below 500 m; potash below 950 m; along eastern and southern edges groundwater has dissolved the salt (ongoing); nowhere exposed at surface | m | SK | [Wikipedia Prairie Evaporite Formation](https://en.wikipedia.org/wiki/Prairie_Evaporite_Formation) (citing Holter 1969, Grobe 2000) | full (secondary) | Medium |
| Brine springs and salt-making (Manitoba, closest real analogue) | springs west of Lake Winnipegosis, on the Swan, Red Deer and Shoal rivers; brine pits 4 to 5 ft deep; 30 gallons of brine to 1 bushel salt; 2 bushels per kettle per day, 7 kettles (Monkman, 1858); about 1,000 bushels a year by the 1870s; brine strong enough to preserve meat (Thompson); animals drawn to the springs year-round and Indigenous seasonal hunts built around them | gal, bushel | Manitoba, 1750s-1870s accounts | Petch 2006, Manitoba History 51 [page](https://www.mhs.mb.ca/docs/mb_history/51/saltmaking.shtml) | full | Medium-High |
| Solar salt | crystalline crusts round spring edges in hot dry summers; salt on a pond "an inch thick" (Henday 1754) | in | same | same | full | Medium |
| Saline lakes, Saskatchewan | Little Manitou Lake: about 180 g/L salt, specific gravity 1.06, endorheic (no outlet), 15.2 km2, Na-Mg-K salts. Quill Lakes: about 635 km2, endorheic, Canada's largest saline lake. Chaplin, Frederick, Ingebright and Little Manitou are sodium-magnesium sulphate lakes (Hammer and Cushing 1986) | g/L, km2 | modern | [Little Manitou Lake](https://en.wikipedia.org/wiki/Little_Manitou_Lake); [Quill Lakes](https://en.wikipedia.org/wiki/Quill_Lakes); [Geography of Saskatchewan](https://en.wikipedia.org/wiki/Geography_of_Saskatchewan) | full (secondary) | Low-Medium (sulphate lakes give bitter salts, not table salt) |
| Silicified (petrified) wood | listed in and around the North Saskatchewan River (Edmonton area) and southern Alberta badlands; in ND, Rainy Butte chert is largely fossil wood and was knapped | n/a | AB, ND | [Wikipedia Petrified wood](https://en.wikipedia.org/wiki/Petrified_wood); [ND GS 2014](https://www.dmr.nd.gov/ndgs/documents/newsletter/2014Winter/Winter2014KnifeRiverFlint.pdf) | full | Low (Saskatchewan-specific data not found) |
| Neolithic flint mine labour (stand-in for digging) | larger shafts over 14 m deep, 12 m across; over 2,000 t of chalk removed per large shaft; about 20 men for about 5 months; on average 142.5 antler picks per pit (28 pits) | t, people, months | Grime's Graves, England, Neolithic | [Wikipedia Grime's Graves](https://en.wikipedia.org/wiki/Grime%27s_Graves) (citing Mercer 1981, Longworth et al. 1991 and others) | full (secondary) | Low |
| Implied digging rate | about 0.67 t of chalk per person-day, including hoisting from depth | t per person-day | ESTIMATE | 2,000 t / (20 people x 150 days); the 150 days assumes 5 months of daily work | n/a | n/a |

---

## 3. How the sim should use it

### Design 32 (barriers and travel cost)
- **Section 3.2 and the terrain-factor row.** Keep the Soule and Goldman table, but replace the three fixed snow points with **T = 1.30 + 0.082 x D**. D is the footprint depth in cm, taken from the item 33 snow depth and snow density; this is SOURCED (Pandolf 1976). It matches the old points within 2% and gives a value for any depth. Richmond et al. (2019) give a density-aware option for later.
- **Open problem 3 (snowshoes).** This can now be filled:
  - Snowshoes hold the footprint to about 5 cm in soft snow (SOURCED, Knapik 1996), so T is about 1.7 (ESTIMATE from the Pandolf equation).
  - Add a foot-load cost of +7 to 10% per kg on the feet (SOURCED). A 2 to 3 kg pair adds about 15 to 30% (ESTIMATE).
  - Net: snowshoes in 25 cm-plus soft snow roughly halve walking energy (3.3 down to about 2.0 to 2.2, ESTIMATE).
  - Pandolf still ran 3 to 16% low on snowshoes, so add that margin.
- **Open problem 1 (speed from energy), row "Speed divided by terrain factor at equal effort".** The Pandolf walking term is T x (W+L) x 1.5 x V^2 on the flat. So at a fixed metabolic rate, speed scales with **1/sqrt(T)**, not 1/T (ESTIMATE, from the sourced equation; it ignores the small standing term). Example factors:

  | T | 1.2 | 1.5 | 1.8 | 2.5 | 3.3 | 4.1 |
  |---|---|---|---|---|---|---|
  | Speed factor | 0.91 | 0.82 | 0.75 | 0.63 | 0.55 | 0.49 |

  This replaces the ASSUMPTION "speed = Tobler / terrain factor" with a derived rule. Tag the result ESTIMATE until a measured speed-in-snow study is found. The current rule over-penalises: with it, 35 cm snow cuts speed to 24%, against 49% under the 1/sqrt(T) rule.
- **Bog.**
  - Keep 1.8 as the typical value (SOURCED); its range is 1.64 to 2.28.
  - Add 3.5 for very soft swamp (SOURCED, Richmond 2015).
  - Silt and clay can use the cone-index formula if item 31 ever stores soil wetness as strength.
  - Frozen bog in deep winter: treat it as hard ground (dirt road about 1.1 to 1.2) once the frost table is down. That is an ASSUMPTION; no human trial on frozen muskeg was found.
- **Ice (section 3.4 and open problem 2).** Add a per-water-cell ice thickness, grown daily with **h = alpha x sqrt(AFDD)** (SOURCED). AFDD comes from item 33 daily temperatures.
  - alpha by cell type: 2.7 windy lake with no snow; 1.7 to 2.4 lake with snow; 1.4 to 1.7 river; 0.7 to 1.4 sheltered small stream.
  - Halve the credit for snow-ice (SOURCED).
  - Crossing rule: keep 10 cm clear ice as the "safe" line (MN DNR), or use the stricter 15 cm (Canadian Red Cross). The engineering minimum is only 3 cm, so the band from 3 to 10 cm can be a risk zone where break-through chance rises as ice thins. The shape of that risk curve is an ASSUMPTION.
  - With alpha 1.7, a snowy lake reaches 10 cm after about 35 degree C-days of frost (about a week at -5 C, ESTIMATE). A sheltered stream needs about 200 degree C-days (ESTIMATE).
- **Wading.** No change; this pass re-read and confirmed the ARR numbers already in the design.
- **Tobler.** The original report shows the function only as a figure, "estimated from empirical data given by Imhof (1950, pp 217-220)". The 0.6 off-path factor is attributed to Tobler by secondary sources, but this pass could not find it in the report's text. Change its tag to "SOURCED (secondary)".
- **Open problem 4 (20 km per day).** FM 21-18 gives 32 km in 8 h at 4 km/h on roads for loaded soldiers, which supports 20 km a day off-trail as reasonable. Keep it as an ESTIMATE.

### Design 33 (slow climate) and design 30 (geology), frost
- Use frost depth as an output check, not a target: the maximum near Saskatoon is about 1.2 m in cold, low-snow winters (SOURCED, St. Denis).
- Frozen ground stops digging (pits, caches, graves) and makes bog walkable. The Stefan form (depth proportional to the square root of AFDD, with snow insulation) is physically the same rule as for ice. Calibrating its coefficient for soil is an open gap.

### Design 18 (fire)
- **Row "Spread chance per neighbour cell per day ..." (ASSUMPTION).** Replace it with a sourced head-fire spread rate. Use the Canadian FBP O-1a model (spring, matted dead grass) or O-1b (autumn, standing cured grass), driven by daily wind, fuel moisture (FFMC) and curing.
  - Both are official Canadian equations; this pass read them in the Canadian Forest Service code.
  - Cheney 1998 is a second, independent check.
  - At 20 km/h wind and full curing, both give a head fire of about 2 to 6 km/h. Cross a 128 m cell in about 1.3 to 4 minutes (ESTIMATE). So one daily tick must let a fire cross many cells in a day: run a within-day sub-step, or turn rate x burning hours into a reach distance.
  - Flank and back fires are much slower; the CSIRO code scales the flank by wind direction.
- **Curing and season.** Spread is near zero below about 50 to 60% curing (FBP CF at 50% is about 0.1, ESTIMATE). So summer green grass mostly will not carry fire, while spring (after snowmelt) and autumn will. This fits the Indigenous burning season (April and October peaks, Higgins 1986) and the boreal accounts. The plant layer (L3) needs a "share cured" value per cell.
- **Fuel load.** FBP uses a grass fuel load (default 0.35 kg/m2) only for fuel consumed and intensity, not for spread rate; Cheney has no fuel term. Set `fine_fuel` from L3 biomass, but gate spread on a minimum load instead of scaling it. Fire breaks on grazed-out ground come in through the "eaten-out" class: spread about 40% of natural pasture (Cheney coefficients).
- **Return interval yardstick (section 7).** Expected modelled return intervals:
  - Mixed-grass prairie: 8 to 15 years.
  - Fescue grassland at the boreal edge: 15 to 40 years.
  - Boreal forest: 30 to 130 years before 1850 for Canada as a whole. The northern Alberta figure of 80 to 90 years is already in the design.
  - Modern suppressed Boreal Plains: about 213 years. That is the wrong comparison for a pre-contact world, so use it only as an outer bound.
- **Open problem "plant and berry response".** Partly filled:
  - Saskatoon resprouts and can fruit in year 2.
  - Grasses lose about one season and recover in 2 to 10 years. One measured example is -82% then -39% then full recovery in year 3 (Kansas, a stand-in).
  - Burned grass does worse in drought years.
  - The berry peak timing after fire is still not measured for parkland. Keep that row an ASSUMPTION, but it can now start at "first fruit in year 2".

### Design 30 (seeded geology) and the ecosystem doc
- **Knife River flint row.** Already SOURCED in design 30. Add "quarried for at least 13,000 years" and the straight-line transport distances (ESTIMATE). That gives item 27 a real fall-off range: hundreds of km is common, about 2,000 km at the extreme.
- **Tool stone in plains gravels.** This pass supports the rule "tool stone sits in gravel bars, terraces and lag surfaces, not in bedrock" for KRF and the Cypress Hills cobbles. It also suggests a fossil-wood chert class (Rainy Butte).
- **Clay.** Two sourced kinds:
  - Whitemud kaolin, up to 23 m thick, in the south.
  - Glacial lake silts and clays where a lake stood. Lake Agassiz and glacial "Lake Saskatchewan" are the real cases.
  - Both fit design 30's "secondary clay in calm water" rule.
- **Salt.** Real Saskatchewan salt is deep (over 500 m) and cannot be reached. Surface salt comes from:
  - endorheic (no-outlet) saline lakes (sourced), many of them sulphate, which is bitter and poor for curing meat;
  - brine springs at the dissolving edge of the salt beds. Manitoba has these; for Saskatchewan this is an inference.

  Wood-fired boiling yields are now sourced (30 gal of brine to 1 bushel of salt; 2 bushels per kettle-day), so design 19's fuel cost for salt-making can be tied to them.
- **Open problem 3 (digging cost).** Not filled with a measured m3/h value. The only sourced labour figure is the Grime's Graves estimate: about 0.67 t of chalk per person-day, including hoisting from 14 m, with about 140 antler picks used per shaft. Treat it as a deep-shaft lower bound, Low confidence, until Erasmus 1965 or Ashbee and Cornwall 1961 are read (see Gaps).
- **Row "Till thickness on plains" (ASSUMPTION).** Not filled; see Gaps.

---

## 4. GAPS

**Topic A**
- **Walking speed (not energy) in snow, bog and brush, measured directly.** The 1/sqrt(T) rule above is derived from the Pandolf equation. Next: Pandolf, Haisman and Goldman 1976 (Ergonomics 19:683) full text, which has free-speed data; Ramaswamy et al. 1966 (snow, Indian Army); US Army FM 31-71 / ATTP 3-97.11 march rates on snowshoes and skis (the IRP PDF at https://irp.fas.org/doddir/army/attp3-97-11.pdf came back empty; retry or use https://ciehub.info/ref/FM/31-71.html).
- **Traditional snowshoes** (bentwood and rawhide, Cree or Athapaskan): no energy or sinkage data. All numbers are from 1950s to 1990s military shoes.
- **Muskeg specifically:** no human trial. Next: Radforth's muskeg classification (NRC Canada, 1950s-60s) and CRREL trafficability reports.
- **Freezing degree-day totals for Saskatchewan** (to drive the ice equation): not read. Next: Environment Canada climate normals (freezing degree-days are tabulated for Saskatoon, Regina and Prince Albert). Ice-age values would come from item 33 anyway.
- **Bare-ground frost penetration** for Saskatchewan design maps (deeper than the 1.2 m measured under natural snow). Next: Hayashi, van der Kamp and Schmidt 2003 (J Hydrol 270:214) full text; NRC frost penetration maps.
- **River ice over current** (thinner, weaker): EM 1110-2-1612 Chapter 2 discusses it, but this pass did not extract a correction.

**Topic B**
- **Cheney et al. 1998 paper itself** (the publisher page redirected): the explicit statement about fuel load was not read. Next: CSIRO publishing via a library, or Cheney and Sullivan, "Grassfires" (CSIRO book, 2008).
- **Northern mixed-grass fuel loads, measured** (kg/ha of standing dead and litter in Saskatchewan): not found. Next: Grasslands National Park monitoring reports; Romo, Redmann and others (University of Saskatchewan, Kernen Prairie).
- **Saskatchewan-specific lightning fire density** for parkland and southern boreal, and a pre-suppression fire cycle for Prince Albert NP. Weir, Johnson and Miyanishi 2000 (Ecological Applications 10:1162) and Weir's 1996 Calgary MSc thesis (doi 10.11575/PRISM/15211) hold these but were not read; the search budget ran out first.
- **Berry response in parkland** (saskatoon, chokecherry, velvetleaf blueberry, pin cherry, raspberry): the chokecherry FEIS page failed to load, and the blueberry page returned the Eurasian species. Next: FEIS pages for Prunus virginiana, Vaccinium myrtilloides, Rubus idaeus, Shepherdia canadensis.
- **Saskatchewan grass yield after burning**: Redmann et al. 1993 (Saskatoon mixed prairie) and Erichsen-Arychuk, Bork and Bailey 2002 (JRM 55:164, Alberta dry mixed prairie, summer wildfire and drought) not read; the JRM archive redirected.
- **Campfire escape probability**: still none anywhere.

**Topic C (most affected by the search cutoff)**
- **Glacial till/drift thickness in Saskatchewan:** not found. Next: Saskatchewan Geological Survey drift thickness maps; Christiansen (SRC) glacial geology reports; Alberta Geological Survey Map 601 ("Sediment thickness of Alberta") as a neighbouring stand-in.
- **Swan River chert:** not found (no Wikipedia page; search budget gone). Next: Campling 1980 (Saskatchewan Archaeology), Low 1996 "Swan River chert" (Plains Anthropologist 41:165-174), the Saskatchewan Archaeological Society lithic guide, and Leonoff 1970 (Manitoba).
- **Quartzite cobbles as tool stone in tills** (for example "Cypress Hills quartzite", "Gravel quartzite"): only the geology of the Cypress Hills Fm was sourced, not its archaeological use.
- **Silicified wood and silicified peat in Saskatchewan archaeology:** not found.
- **Ochre sources in Saskatchewan:** not found. Next: Saskatchewan Archaeology journal; Royal Saskatchewan Museum; ethnohistoric "paint" place names (several Saskatchewan creeks and hills carry "paint" names, but this was not checked).
- **Saskatchewan brine springs** (as opposed to Manitoba): not found. Next: Saskatchewan Geological Survey salt and spring inventories; Tyrrell 1893 GSC report.
- **Digging rate in m3 per hour** with digging stick or antler pick: not found in a source read this pass. The best candidates:
  - Erasmus 1965, "Monument building: some field experiments", Southwestern Journal of Anthropology 21:277-301 (digging with digging sticks in Mexico).
  - Ashbee and Cornwall 1961, "An experiment in field archaeology", Antiquity 35:129-134 (antler picks and shoulder-blade shovels on chalk).
  - Jewell (ed.) 1963, The Experimental Earthwork on Overton Down.
  - Abrams 1994, How the Maya Built Their World (labour tables).

  A page that may summarise these, https://the-past.com/feature/testing-times-examining-insights-from-experimental-archaeology, was blocked (its permission request was not answered in time).

**URLs that failed this pass (for retry):** the Wikipedia Knife River flint page (not found under two spellings), the Encyclopedia of Saskatchewan (esask.uregina.ca: client error), the NPS Knife River flint page, the FEIS chokecherry page, and the IRP ATTP 3-97.11 PDF (empty).
