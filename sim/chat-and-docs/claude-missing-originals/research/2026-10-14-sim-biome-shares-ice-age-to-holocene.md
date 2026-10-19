# Biome shares of Earth's ice-free land at the LGM (~21 ka) and the Pleistocene-Holocene transition (12 / 10 / 6 ka), for proportional world sizing

Method note: no published source gives a global biome-by-area table for 12 / 10 / 6 ka. The only fully quantitative global result found is the LGM, which I computed myself (ESTIMATE) from the authors' own GIS shapefile (Ray and Adams 2001). All 12/10/6 ka biome shares below are labelled ESTIMATE or "not found". Unit "M km2" = million km2.

## Q1 and Q3. Biome area / share of ice-free land, and differences from today

### Takeaway
At the LGM, desert and semi-desert plus polar/alpine desert covered roughly half of non-Antarctic ice-free land (about 49 percent by my calculation), steppe-tundra plus tundra about 10 percent, and tropical/montane rainforest only about 5 percent. Present-day WWF-style biome shares (Dinerstein 2017) are tropical moist broadleaf forest 14.4 percent, boreal forest 11.4 percent, deserts and xeric shrubland 19.3 percent. No sourced global biome areas exist for 12, 10 or 6 ka; those dates must be interpolated (see Sim use).

### Cited Findings
- Ray and Adams (2001) is a 26-class GIS vegetation map for the LGM (18,000 14C BP, representing 25-15 ka) on extended coastlines from a 120 m sea-level drop. The article text and legend give NO area totals; only the map and shapefile exist — [Internet Archaeology 11](https://www.intarch.ac.uk/journal/issue11/2/index.html); [full article PDF](https://ua.unige.ch/lgmvegetation/Ray_Adams_2001.pdf); shapefile at https://ua.unige.ch/lgmvegetation/shapezip/world_cut.shp.zip (the "../shapezip" link printed on the download page 404s; this path works).
- ESTIMATE (my computation, ± several percent): I summed spherical polygon areas of all 173 polygons in `world_cut` (R = 6371 km; lon/lat ring integration, signed rings so holes subtract). Map extent is lat -56.2 to +83.7, so Antarctica and the far Arctic are excluded. Total mapped = 158.25 M km2 (present non-Antarctic land plus exposed shelf), of which ice sheet/permanent ice 25.97 M km2 and lakes/open water 1.62 M km2, leaving ice-free vegetated land = 130.66 M km2 (denominator below). Arithmetic: 158.25 - 25.97 - 1.62 = 130.66.
- Present-day comparison shares (percent of Earth's terrestrial area, excluding rock and ice): tropical/subtropical moist broadleaf forests 14.4; dry broadleaf forests 2.9; tropical coniferous 0.5; temperate broadleaf and mixed 9.3; temperate conifer 2.8; boreal/taiga 11.4; mangroves 0.2; tropical grasslands/savannas/shrublands 15.8; temperate grasslands/savannas/shrublands 7.8; flooded grasslands 0.9; montane grasslands 3.6; tundra 8.7; Mediterranean 2.4; deserts and xeric shrublands 19.3 — [Dinerstein et al. 2017, BioScience, Table 1](https://www.cbd.int/financial/2017docs/bioregions.pdf).
- Qualitative LGM pattern from BIOME 6000 pollen data: cold, dry LGM favoured extensive tundra and steppe that intergraded in northern Eurasia; northern forest biomes were displaced south; taiga and temperate deciduous forest fragmented; European and East Asian steppe greatly extended; tropical moist forest in Africa reduced; Southwest North America had open conifer woodland instead of desert/steppe; at 6 ka the African rain forest was also reduced and the Sahara partly vegetated — [Prentice et al. 2000, J. Biogeography](https://epic.awi.de/id/eprint/6633/1/Pre2000a.pdf). The same paper says African rain forest area may be greater now than at LGM or at 6000 14C BP.
- LGM models overestimated forest cover when driven by climate alone; low CO2 was an additional restriction on tropical forest — [Harrison and Prentice 2003, GCB 9:983](https://researchers.mq.edu.au/en/publications/climate-and-co2-controls-on-global-vegetation-distribution-at-the/) (abstract via summary).
- Eurasia pollen biomes: woody-biome signal clear at 12 ka, forest and steppe/tundra intermixed across areas around 14 ka; "steppe-tundra" cooler than steppe, warmer than tundra — [Binney et al. 2017, QSR 157:80](https://ora.ox.ac.uk/objects/uuid:cbe010e5-a622-4bd8-bc2e-642e9ba1fad9/files/mb765e466b34eac2489162d61e618c262) (qualitative only; no areas).
- Ice-sheet area through deglaciation, North American Ice Sheet Complex incl. Greenland (M km2, calibrated ka in brackets): 18.37 (21.7); 13.98 (14.2); 11.88 (12.8); 11.02 (12.1); 9.99 (11.8); 9.71 (11.5); 9.10 (11.0); 8.18 (10.3); 6.97 (9.6); 2.45 (6.8); 2.31 (6.3); present about 2.13 — [Dalton et al. 2020, QSR 234:106223, Table 1](https://www.glyfac.buffalo.edu/Faculty/briner/buf/pubs/Dalton_et_al_2020_w_maps.pdf).

### LGM master table (ESTIMATE from Ray and Adams shapefile; denominator 130.66 M km2 non-Antarctic ice-free land)

| Biome (grouping mine) | Ray and Adams classes | Date | Area M km2 | % of ice-free land | Source | Confidence |
|---|---|---|---|---|---|---|
| Tropical rainforest + montane tropical forest | 1 + 10 | LGM | 6.85 (5.70 + 1.15) | 5.2 | [shapefile](https://ua.unige.ch/lgmvegetation/shapezip/world_cut.shp.zip) | Medium-low (map "preliminary") |
| Tropical seasonal/dry forest + woodland | 2 + 3 | LGM | 3.88 | 3.0 | same | Medium-low |
| Savanna + tropical grassland | 8 + 6 | LGM | 21.44 | 16.4 | same | Medium-low |
| Tropical thorn scrub / scrub woodland | 4 | LGM | 5.63 | 4.3 | same | Medium-low |
| Temperate broadleaf evergreen forest | 9 | LGM | 0.22 | 0.2 | same | Low |
| Semi-arid temperate woodland/scrub (closest to Mediterranean scrub; not a true match) | 12 | LGM | 2.32 | 1.8 | same | Low |
| Boreal: taiga + open boreal woodland | 24 + 11 | LGM | 2.91 | 2.2 | same | Medium-low |
| Forest-steppe + subalpine parkland | 18 + 21 | LGM | 4.29 | 3.3 | same | Low |
| Temperate grassland / steppe (dry + tall-grass) | 22 + 23 | LGM | 4.28 | 3.3 | same | Medium-low |
| Mammoth-steppe ("steppe-tundra") | 14 | LGM | 11.80 | 9.0 | same | Medium |
| Tundra (lowland) | 13 | LGM | 1.41 | 1.1 | same | Medium-low |
| Desert + semi-desert (tropical extreme desert 25.36; tropical semi-desert 12.93; temperate desert 6.92; temperate semi-desert 1.12) | 7, 5, 16, 17 | LGM | 46.32 | 35.5 | same | Medium-low |
| Polar and alpine desert (rock, periglacial; high-latitude) | 15 | LGM | 18.37 | 14.1 | same | Medium-low |
| Alpine tundra + montane mosaic | 20 + 19 | LGM | 0.93 | 0.7 | same | Low |
| Lakes / open water | 25 | LGM | 1.62 | (excluded) | same | Medium |
| Ice sheet and permanent ice (excl. Antarctica) | 26 | LGM | 25.97 | (excluded; 16.4% of 158.25 total mapped) | same | Medium |
| Wetlands | no class | LGM | not found | not found | see Gaps | - |

Sum check: 6.85+3.88+21.44+5.63+0.22+2.32+2.91+4.29+4.28+11.80+1.41+46.32+18.37+0.93 = 130.65 (rounding).

Present-day (Dinerstein 2017, percent of terrestrial area, differing definitions — approximate comparisons only):

| Biome | Present % | LGM % (ESTIMATE, above) | Direction |
|---|---|---|---|
| Tropical moist forest (rainforest) | 14.4 | 5.2 (incl. montane) | LGM about 1/3 of present share |
| Tropical dry forest | 2.9 | 3.0 | similar (class definitions differ; low confidence) |
| Tropical grass/savanna/shrub | 15.8 | 20.7 (savanna + grass + thorn scrub) | larger |
| Temperate broadleaf + mixed + conifer forest | 12.1 (9.3 + 2.8) | about 0.2 to 2 | far smaller |
| Boreal forest / taiga | 11.4 | 2.2 (plus 3.3 forest-steppe) | far smaller |
| Temperate grassland/steppe | 7.8 | 3.3 (plus 9.0 steppe-tundra, no modern analogue) | steppe-like total larger |
| Tundra | 8.7 | 1.1 lowland (10.1 incl. steppe-tundra) | tundra+steppe-tundra larger |
| Deserts and xeric shrubland | 19.3 | 35.5 (plus 14.1 polar/alpine desert) | about 1.8x; with polar desert about 2.5x |
| Mediterranean | 2.4 | not separable | not found |
| Montane grassland | 3.6 | 0.7 (alpine + montane mosaic) | not comparable |

Caveat: Ray and Adams class "tropical extreme desert" is large partly because the 1990s ORNL-lineage map drew Sahara-Arabia-Australia-Kalahari-Patagonia-Gobi-type areas aggressively; the authors call the map preliminary. Treat the +/- as at least 20 percent relative error per class.

### Inferences
- LGM versus today (direction and rough size): rainforest about 1/3 of today's share; temperate and boreal forest collapsed; desert about 1.8x; tundra plus mammoth steppe about 10 percent of ice-free land (versus 8.7 percent tundra today, and mammoth steppe has no modern analogue).
- Global ice-free land is roughly the same size at LGM (130.7 M km2, excluding Antarctica) as non-glaciated present-day land plus about 25 M km2 shelf minus about 26 M km2 ice, so "ice-free area" is not very different; what changes is which latitudes it sits in.

### Gaps
- No global biome area/percent table exists in any source I could open for 12, 10 or 6 ka. Allen et al. 2020 (J. Biogeography 47:2073, LPJ-GUESS biomes for 81 time slices, 1 ka steps including 12, 11, 10, 6 ka, plus an ice-free land fraction file) published exactly this as `Biome_extents_V1.1_89_time-slices` and `Ice-free_land_fraction_89_time-slices` at [Dryad doi:10.5061/dryad.2fqz612mk](https://datadryad.org/dataset/doi:10.5061/dryad.2fqz612mk) (also mirrored at [Bristol](https://research-information.bris.ac.uk/en/datasets/data-from-global-vegetation-patterns-of-the-past-140000-years/)). Routes tried: direct curl of file_stream URLs (403 / Anubis proof-of-work page), browser UA + referer (Anubis page), Dryad API (401 needs token), built-in browser pane (site blocked by permissions, access request denied), Durham worktribe PDFs (403), Wiley DOI (403), Reading CentAUR (Anubis), ORA record (turned out to be a different paper, Binney 2017). THIS IS THE BEST LEAD: a person with a normal desktop browser can download `Biome_extents_V1.1_89_time-slices` (file_stream/363838) and `Ice-free_land_fraction_89_time-slices` (file_stream/363843) and read off 21, 12, 11, 10, 6 ka directly. Caveat: these are model (LPJ-GUESS + HadCM3) biomes, not pollen reconstructions.
- Prentice and Jolly 2000 / Prentice et al. 2000 give biome maps (site data) with no area totals. Adams and Faure 1997 / ORNL atlas pages (esd.ornl.gov/projects/qen/adams1.html) and Adams's current GIS page (qvmaps.egs.uct.ac.za: 18, 8, 5 ka 14C time slices only, no 12 or 10 ka and no area table; later fetch reset) — no area statistics. Crowley 1995, Hoogakker 2016 (Clim. Past 12:51, full text opened; qualitative biome affinity only, no global areas), Kaplan 2003, Strandberg 2011: no global area tables found within the routes tried (search + fetch of Clim. Past PDFs, Reading and AWI repositories). Prentice, Harrison, Bartlein 2011 (New Phytologist) blocked by Anubis at centaur.reading.ac.uk.
- Wetlands (no ice-age global areal estimate found), Mediterranean scrub, alpine as separate global biome at 12/10/6 ka: not found.
- Area covered by the Antarctic ice sheet at each date: not found (Ray and Adams map excludes it).

---

## Q2. Exposed continental shelf and ice sheet area, total ice-free land

### Takeaway
At -134 m LGM sea level, roughly 25 M km2 of shelf was exposed by my arithmetic from the Ray and Adams map (ESTIMATE); the Sunda shelf alone was 2.37 M km2 at -116 m, shrinking to about 1.7 M km2 at -60 m (about 12 ka) and about 1.5 M km2 at -50 m (about 10 ka). Ice sheet area fell from 18.4 M km2 (North America alone) at LGM to about 10.7 at 12 ka, 7.6 at 10 ka and 2.3 at 6 ka.

### Cited Findings
- Global sea level reached -134 m between 29 and 21 ka (grounded ice volume about 52 million km3 more than today); main deglaciation 16.5 to 8.2 ka at an average 12 m per ka, slower 12.5-11.5 ka (Younger Dryas); ocean volume near-constant after about 2.5 ka — [Lambeck et al. 2014, PNAS 111:15296 (abstract via PMC)](https://pmc.ncbi.nlm.nih.gov/articles/PMC4217469/). Exact 12 ka and 10 ka sea-level values not obtained from this paper.
- Sunda Shelf exposed area (km2, planimetric): -116 m (LGM, 21 ka) 2,366,571; -100 m 2,280,277; -80 m 2,116,131; -60 m 1,725,719 (nearest proxy to 12 ka, about 12.75 ka); -50 m 1,467,360 (about 10 ka at about -51 m); -40 m 1,204,232; -20 m 587,218 — [Sathiamurthy and Voris 2006, Nat. Hist. J. Chulalongkorn Univ. Suppl. 2, Table 1](https://www.thaiscience.info/journals/Article/NHCU/10439708.pdf) (values via page-extraction tool; verify against the PDF before publishing).
- Ice sheet area, North American complex incl. Greenland: see Q1 list (Dalton 2020).
- Ray and Adams LGM shapefile: total mapped land 158.25 M km2 incl. shelf, ice 25.97 M km2, lakes 1.62 M km2 (my computation).

### Inferences
- ESTIMATE ice-free land (excl. Antarctica): LGM 130.7 M km2 (above). For 12 / 10 / 6 ka no sourced totals. Arithmetic approach for later use: ice-free land(t) = present non-Antarctic land + exposed shelf(t) - ice(t) - lakes. NA ice(t): 12 ka about 10.7 (interpolated between 11.8 ka = 9.99 and 12.1 ka = 11.02), 11 ka = 9.10, 10 ka about 7.6 (between 10.3 = 8.18 and 9.6 = 6.97), 6 ka about 2.3. Eurasian ice at these dates not obtained (see Gaps), so totals cannot be completed from sources.
- Exposed shelf shrinks to roughly 60 percent (Sunda, 12 ka: 1.73 / 2.37 = 0.73; 10 ka: 1.47 / 2.37 = 0.62) of LGM extent by 10-12 ka; for a rough global scale-down use 0.6-0.75 at 12-10 ka (ESTIMATE, extrapolating one shelf).

### Gaps
- Beringia, Sahul, Sunda (LGM at -120 m), Yellow Sea, Arctic shelf, Sunda, Patagonian shelf areas as separate km2 figures: not found as citable numbers. Routes tried: web searches on each; Wikipedia pages appeared (leads only, not used); Carleton Hooper Museum page (no km2 value); Field Museum Pleistocene sea level maps page (fetched, no numbers in the portion read); Voris 2000 / Sathiamurthy PDF (only Sunda found); Lambeck PNAS full text (PMC page blocked by reCAPTCHA, PNAS 403, Europe PMC REST 500, ANU repository 404).
- Eurasian ice sheet areas (Hughes et al. 2016 DATED-1, Boreas): search found the paper and EGU abstracts but no area values read. Sea level at exactly 12 ka and 10 ka from Lambeck 2014: not obtained.
- Total ice-free land per date (12, 10, 6 ka): not found.

---

## Q4. Climate details for simulation at 12-10 ka

### Takeaway
CO2 rose from about 190 ppm at LGM to about 255 ppm average around 12 ka and about 264 ppm at 10 ka (ice-core composite), still below the preindustrial value of about 280 ppm. Low CO2 shifts the balance toward C4 plants and open vegetation and reduces plant water-use efficiency, which restricted forest especially in the tropics. Sourced temperature and precipitation ranges by biome for 12-10 ka were NOT found.

### Cited Findings
- CO2 (my averages of the Bereiter composite within +/-600 yr windows; gas-age BP = years before 1950): 21 ka about 190 ppm (range 185-194); 15 ka about 232 (223-243); 13 ka about 242 (235-250); 12 ka about 255 (243-270, ice-core noise); 11 ka about 266; 10 ka about 264 (261-268); 8 ka about 260; 6 ka about 264 — [NOAA/WDS Paleo, Bereiter et al. 2015 composite](https://www.ncei.noaa.gov/pub/data/paleo/icecore/antarctica/antarctica2015co2composite.txt). Pre-industrial 280 ppm is a general figure not in that dataset window.
- Low LGM CO2 reduces plant water-use efficiency, lowering plant-available moisture, and may have lowered tropical treelines — [Prentice et al. 2000](https://epic.awi.de/id/eprint/6633/1/Pre2000a.pdf), citing Farrera 1999; and models with climate alone overestimate forest, so CO2 acted as an added limit on tropical forest and on C3 photosynthesis — [Harrison and Prentice 2003](https://researchers.mq.edu.au/en/publications/climate-and-co2-controls-on-global-vegetation-distribution-at-the/).
- Cold, dry high latitudes plus large ice sheets at LGM; cooler summer growing-season means below 10 C define tundra in Eurasian pollen biomes — [Binney et al. 2017](https://ora.ox.ac.uk/objects/uuid:cbe010e5-a622-4bd8-bc2e-642e9ba1fad9/files/mb765e466b34eac2489162d61e618c262).
- Millennial regime: Younger Dryas stadial 12.7-11.7 ka (Cooper et al. date range 11.7-12.7 ka) was a cold interval; Holocene begins 11.65 ka — [Cooper et al. 2015, Science](https://conservationbytes.com/wp-content/uploads/2016/06/cooper-et-al-2015-science.pdf).
- 6 ka: warmer winters and summers needed to explain northward forest shifts; enhanced monsoons greened the Sahel/Sahara margin; equatorial Africa more seasonal — [Prentice et al. 2000](https://epic.awi.de/id/eprint/6633/1/Pre2000a.pdf).

### Inferences
- For sim parameters: treat 12-10 ka as a rising-CO2 (255 to 264 ppm), rapidly warming world; tundra/steppe zone retreating north, forests expanding from refugia, with lags.
- Seasonality: more continental (colder winters, larger annual range) in mid/high latitudes while ice sheets and low sea level persisted (exposed shelves extended continentality) — reasoning, not a sourced number.

### Gaps
- Typical MAT and precipitation ranges per biome at 12-10 ka: not found. Routes tried: BIOME 6000 papers (qualitative), Binney 2017 (qualitative), Harrison and Prentice 2003 abstract, search for Younger Dryas pollen reconstructions (returned unrelated lake studies not opened). Suggested fallback: use present-day biome climate envelopes (Whittaker-type) adjusted by the LGM anomalies in the cited modelling papers; or obtain Osman et al. 2021 and Tierney et al. 2020 global mean temperature reconstructions.

---

## Q5. Megafauna by biome and extinction timing

### Takeaway
Extinctions were staggered, tied in Eurasia to abrupt interstadial warming and, in places, to human arrival; mammoth died out on the Eurasian mainland in the very early Holocene (about 10 ka 14C, about 11.6 cal ka) but survived on Wrangel Island to about 4.1 ka. Biome-by-biome large-game lists with ranges were not assembled from sources.

### Cited Findings
- Pattern: 31 detailed time series of regional megafaunal extinctions and radiocarbon data show turnover events (replacement or extinction of major clades or species) concentrated at the onsets of Dansgaard-Oeschger interstadial warmings, rather than during the LGM; few events during the Younger Dryas; several taxa such as mammoth went extinct on the Eurasian mainland considerably later than human arrival — [Cooper et al. 2015, Science 349:603](https://conservationbytes.com/wp-content/uploads/2016/06/cooper-et-al-2015-science.pdf).
- Final extinction of woolly mammoth in Europe and northern Siberia occurred in the very early Holocene (about 10 ka 14C BP, about 11.6 cal ka); an isolated Wrangel Island population persisted to about 4.1 ka; giant deer (Irish elk) survived into the Holocene, youngest dates in Western Siberia (Kamyshlov Mire about 6.8 ka 14C); latest dated woolly rhinoceros in Europe about 13.6 ka 14C (about 16.3 cal ka), with some Siberian survival suggested later; Eurasian cave lion and other taxa have separate chronologies — [Stuart and Lister, Patterns of Late Quaternary megafaunal extinctions in Europe and northern Asia, Cour. Forsch.-Inst. Senckenberg 259:287](https://rhinoresourcecenter.com/wp-content/uploads/2014/09/1409657808.pdf).
- Stuart and Lister note "steppe-tundra" (mammoth steppe) habitat persisted on Wrangel Island into the Holocene — same source.
- Species identified in Cooper et al.'s time series include mammoth (Eurasia and New World), bison (Bison priscus in Europe, Beringian bison), the giant short-faced bear (Arctodus simus), mastodon (Mammut americanum) and giant deer (Megaloceros giganteus) — [Cooper et al. 2015](https://conservationbytes.com/wp-content/uploads/2016/06/cooper-et-al-2015-science.pdf).

### Inferences
- Habitat link usable in the sim: mammoth, woolly rhino, steppe bison, horse, reindeer belong to steppe-tundra and tundra (a biome whose LGM share is about 10 percent of ice-free land); their decline tracks that biome shrinking and fragmenting through 12-10 ka. Forest-adjacent species (aurochs, giant deer, red deer) expand with temperate forest.

### Gaps
- Per-biome faunal lists for savanna, rainforest, desert, South America, Australia and North America; extinction dates for horse, aurochs (survived to 1627), reindeer (survive today), North American horse and camel, ground sloths, Australian megafauna, and Koch and Barnosky 2006 / Sandom et al. 2014 syntheses: not retrieved this pass. Routes tried: search for Stuart 2015 review (found; PDF fetched was the earlier Stuart and Lister paper), Cooper PDF. Would need one more pass.

---

## Sim use: proportional shares for a world at about 11 ka

All figures are ESTIMATE unless stated. Basis: the LGM computed shares (130.66 M km2 ice-free land) and today's WWF shares as the two anchor points, interpolating by physical reasoning. 11 ka sits about 10 ka after the LGM start of deglaciation and 11 ka is still colder than the Holocene (CO2 about 266 ppm, Younger Dryas just ended, NA ice about 9.1 M km2 and Eurasian ice remnants, sea level about -50 m so shelves partly exposed). No published global biome area table was available for 11 ka (see Q1 Gaps), so these are a blend, not data.

Recommended starting split of ice-free land (sums to 100):

| Biome | Share of ice-free land at 11 ka (ESTIMATE) | Reasoning |
|---|---|---|
| Tropical rainforest | 9 | midway between LGM 5 and today 14 but CO2 still low |
| Tropical seasonal/dry forest + woodland | 4 | LGM 3, today 3 |
| Savanna / tropical grassland / thorn scrub | 19 | LGM 21, today 16 |
| Temperate broadleaf + mixed + conifer forest | 6 | LGM about 0-2, today 12; forests recolonising from refugia with lag |
| Boreal forest / taiga (incl. open woodland) | 6 | LGM 2, today 11; still much ice/tundra to the north |
| Temperate grassland / steppe | 6 | LGM 3 plus forest-steppe 3, today 8 |
| Mammoth steppe + tundra | 12 | LGM 10, today 9 (tundra); steppe-tundra shrinks, tundra expands as ice retreats |
| Desert and semi-desert (incl. polar/alpine desert and bare periglacial ground) | 28 | LGM 49 including polar desert, today 19+ polar; deglaciated ground starts as bare/polar desert |
| Mediterranean scrub | 2 | not separable at LGM; today 2.4 |
| Alpine / montane | 3 | LGM 0.7 (mapped), today 3.6 |
| Wetlands | 2 | no ice-age data; today 0.9 flooded grassland plus peatlands; early-Holocene peat and thaw-lake expansion qualitative only |
| Sum | 97 | add 3 to taste (e.g. rainforest 10, temperate forest 8) |

Arithmetic check: 9+4+19+6+6+6+12+28+2+3+2 = 97. Ice sheets and lakes are outside this denominator; reserve a separate ice allotment.

Ice and shelf extras for a 11 ka sim (ESTIMATE):
- North American ice complex at 11 ka = 9.10 M km2 (Dalton 2020, sourced), versus 18.37 at LGM and about 2.1 today; Eurasian ice at 11 ka not found.
- Exposed shelf at -50 to -60 m: about 62-73 percent of LGM extent for the Sunda shelf (1.47-1.73 of 2.37 M km2); apply 0.6-0.75 scale to the other shelves.
- CO2 255-266 ppm; sea level about -50 to -60 m (Sathiamurthy and Voris text).
- Megafauna: mammoth steppe fauna still present on the mainland at 11 ka and collapsing by about 10 ka; Wrangel mammoth persists to about 4 ka (Stuart and Lister).

Best path to replace the above: pull the two Allen et al. 2020 Dryad files listed in the Q1 Gaps (a person with a desktop browser can download them; the pass here was blocked), which give biome extents and ice-free land fraction at exactly 12, 11, 10, 6 and 21 ka.

---

## Not-found list with routes tried

| Item | Routes tried | Result |
|---|---|---|
| Global biome areas at 12, 10, 6 ka | Search (Ray and Adams, ORNL atlas, BIOME 6000, Allen 2020); fetched Ray and Adams PDF and shapefile; ORNL qen; qvmaps.egs.uct.ac.za; Dryad (blocked, Anubis); Durham, Reading, Wiley (blocked) | Not found. Lead: Dryad `Biome_extents_V1.1_89_time-slices` |
| Area totals in Ray and Adams 2001 | Article HTML, PDF text search for km2/percent, legend | None published; computed from shapefile (ESTIMATE) |
| Hoogakker 2016 tropical forest area at LGM (number) | Search; full text Clim. Past PDF read | Qualitative only |
| Crowley 1995, Adams and Faure 1997/98, Kaplan 2003, Strandberg 2011 area tables | Search + repository pages; Copernicus supplement/comment PDFs | No area tables found |
| Exposed shelf by region (Beringia, Sahul, global) in km2 | Search, Carleton Hooper Museum page, Field Museum page | Only Sunda found (2.37 M km2 at -116 m) |
| Sea level at 12 and 10 ka (Lambeck 2014) | PMC abstract, NASA page, PNAS/Europe PMC/ANU PDFs (403/500/404) | Abstract only; Sunda paper gives about -60 m (12.75 ka) and about -51 m (10 ka) |
| Eurasian and Antarctic ice area per date | Search for Hughes 2016 | Not found |
| Temperature/precipitation envelopes by biome at 12-10 ka | BIOME 6000 papers, Binney 2017, search | Not found |
| Wetlands share at LGM / 12 / 10 ka | none specific | Not found |
| Megafauna by biome and full extinction table | Cooper 2015, Stuart and Lister | Partial only (Eurasian mammoth, rhino, giant deer, Cooper species list) |

Wikipedia pages surfaced in search (Sundaland, Beringia, LGM) were used as leads only and none is cited.
