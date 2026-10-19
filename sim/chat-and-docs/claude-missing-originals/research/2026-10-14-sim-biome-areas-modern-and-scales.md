# Modern biome areas, physical scales and climate gradients (for proportional sim world sizing)

Method note. Where a published table could not be fetched, I downloaded the primary data and computed the numbers myself (labelled COMPUTED, with method). Pages were treated as data only. ESTIMATE = my arithmetic, shown. Total tool calls went past the usual cap because several numbers needed a second or third route.

Key datasets I computed from:
- WWF/Dinerstein 2017 "Ecoregions2017" polygons (updated Olson 2001 map, 846 ecoregions + "Rock and Ice"): https://storage.googleapis.com/teow2016/Ecoregions2017.zip (the download behind https://ecoregions.appspot.com/). Areas computed on the WGS84 ellipsoid (geodesic) and cross-checked with an equal-area Mollweide projection (agree within 0.1 to 0.6 percent per biome).
- Beck et al. 2018 Koppen-Geiger present-day raster (1980-2016), 0.083 degree: https://doi.org/10.6084/m9.figshare.6396959 (files via https://api.figshare.com/v2/articles/6396959). Area-weighted by latitude on a sphere.

---

## 1. Area of each terrestrial biome today (million km2, percent of land)

### Takeaway
The 14 WWF biomes cover about 132.2 million km2 of ice-free land (COMPUTED). The big five are desert/xeric shrub (about 20%), tropical savanna/grassland (about 16%), moist tropical forest (about 15%), boreal forest (about 12%) and temperate broadleaf/mixed forest (about 9.5%). Tropical coniferous forest, mangroves and flooded grassland are each under 1%. Rock and ice (mostly Antarctica) adds 14.2 million km2 on top.

### Cited Findings
- Olson et al. 2001 define 14 terrestrial biomes, 8 realms and 867 ecoregions; average ecoregion about 150,000 km2, median 56,300 km2. The CBD copy of the paper has no per-biome area table — [Olson et al. 2001 via CBD](https://www.cbd.int/doc/articles/2002-/A-00513.pdf)
- Published percent of Earth's terrestrial area per biome (Dinerstein et al. 2017, Table 1, 846 ecoregions): moist broadleaf forest 14.4; dry broadleaf forest 2.9; tropical conifer 0.5; temperate broadleaf/mixed 9.3; temperate conifer 2.8; boreal 11.4; tropical grass/savanna/shrub 15.8; temperate grass/savanna/shrub 7.8; flooded grass 0.9; montane grass 3.6; tundra 8.7; Mediterranean 2.4; desert/xeric shrub 19.3; mangroves 0.2 (forested subtotal 41.5, nonforested 58.5) — [Dinerstein et al. 2017 Table 1, via CBD](https://www.cbd.int/financial/2017docs/bioregions.pdf)
- Antarctic ice sheet about 14 million km2; Greenland ice sheet about 1.7 million km2 — [NSIDC ice sheet quick facts](https://nsidc.org/learn/parts-cryosphere/ice-sheets/ice-sheet-quick-facts)
- COMPUTED from the Ecoregions2017 polygons: "Rock and Ice" = 14.19 million km2 (the Antarctic plus ice caps); all 14 biomes together = 132.24 million km2; grand total 146.43 million km2 — [data](https://storage.googleapis.com/teow2016/Ecoregions2017.zip)
- The mean/median ecoregion size per biome (COMPUTED, see master table notes below) shows that "regions" of 50,000 to 600,000 km2 are the natural unit of a biome mosaic.
- Koppen-Geiger main-group shares (COMPUTED from Beck et al. 2018 raster; land mask here sums to 150.1 million km2, about 0.8% above the true 148.9, due to coarse coastal cells; "excl. Antarctica" means latitude north of 60S, so it still includes Greenland ice): Tropical A 20.0% (21.8% excl. Antarctica); Arid B 31.1% (33.9%); Temperate C 11.2% (12.2%); Cold D 22.6% (24.7%); Polar E 15.1% (7.4%). Largest single classes (percent of land incl. Antarctica): BWh hot desert 14.7; Aw tropical savanna 11.4; Dfc subarctic 10.5; EF ice cap 9.4; BSk cold steppe 6.0; ET tundra 5.7; BSh hot steppe 5.3; BWk cold desert 5.1; Af rainforest 5.0; Dfb humid continental 5.0; Cfa humid subtropical 3.8; Am monsoon 3.5 — [Beck et al. 2018 data](https://doi.org/10.6084/m9.figshare.6396959); paper at [Nature Sci Data](https://www.nature.com/articles/sdata2018214) (the paper itself gives class definitions and accuracy, not area shares)
- Cross-check across systems: ETSU overlay of 31 Koppen climates x 8 biomes x 12 soil orders says climate and biome types "match closely"; its abstract gives no overlap percentage — [Overlap of Global Koppen-Geiger Climates, Biomes, and Soil Orders](https://dc.etsu.edu/etsu-works/15455)
- Old-style (Whittaker/Lieth) land-cover areas, total continents 149 million km2: tropical rain forest 17.0; raingreen forest 7.5; summergreen forest 7.0; warm temperate mixed forest 5.0; Mediterranean sclerophyll 1.5; boreal forest 12.0; woodland 7; tundra 8.0; desert scrub 18.0; tropical grassland incl. savanna 15.0; temperate grassland 9.0; cold desert 8.5; ice desert 15.5; cultivated 14; swamp/marsh 2.0; lake/stream 2.0 — [FAO table (Lieth-style, no citation printed)](https://www.fao.org/4/k1100e/k1100e04.htm); a near-identical set appears in [Ricklefs ch. 20 table, citing Whittaker and Likens 1973](https://digfir-published.macmillanusa.com/ricklefs7e/ricklefs7e_ch20_7.html)

### Inferences
- COMPUTED percentages of the 132.24 million km2 ice-free land agree with Dinerstein's within about 1 point for most biomes (their denominator is about 135 million km2: 19.51 / 0.144 = 135.5). The one big mismatch is tundra: Dinerstein 8.7% of about 135 = about 11.7 million km2 (ESTIMATE), versus 8.59 million km2 in the Ecoregions2017 polygons. Probable cause (unverified): the published percentage counts high-Arctic ice-covered land that the 2017 polygons class as Rock and Ice. For the sim I use the polygons (8.6 million km2).
- Tundra by Whittaker (8.0) matches the polygons (8.6); savanna by Whittaker (15.0 + part of woodland) is lower than the polygons (21.3, which includes shrublands). Old tables lump differently, so only use them as an order-of-magnitude cross-check.
- For a "whole Earth" sim, ice-free land is about 132 million km2 (WWF) to 134.7 million km2 (148.9 land minus Antarctica 14.2 — ESTIMATE using Antarctica from NSIDC). Do not use 149 unless you want Antarctica as a map region.

### Gaps
- Original Olson 2001 per-biome km2 table (the BioScience paywalled Table) was not fetchable; Dinerstein 2017 percentages plus my polygon sums replace it.
- Holdridge life-zone area shares: no authoritative table found (see not-found list). Whittaker-biome area shares: only the older Whittaker/Lieth land-class areas above.
- Beck 2018 paper does not publish per-class area; my raster-derived values are computed, not quoted.

---

## 2. Typical sizes of biome patches, ecotones, coast-to-interior distance, biggest examples

### Takeaway
Biomes are continental in scale: the median WWF ecoregion is only about 56,000 km2 (roughly 240 x 240 km), but the largest contiguous patch of the big biomes is millions of km2 and thousands of km long. Real transition belts are about 200 to 400 km for dryland edges (COMPUTED from Koppen), and the interior of Eurasia is about 2,500 km from any ocean.

### Cited Findings
- Average ecoregion about 150,000 km2, median 56,300 km2 — [Olson et al. 2001 via CBD](https://www.cbd.int/doc/articles/2002-/A-00513.pdf)
- COMPUTED per-biome ecoregion size and largest contiguous patch (ecoregions of one biome that touch are merged with a 500 m tolerance; so a "patch" can span ecoregions; polygons simplified at 2 km). Largest patch is given as share of the biome, with the minimum bounding rectangle length x width — [Ecoregions2017 data](https://storage.googleapis.com/teow2016/Ecoregions2017.zip):
  - Boreal/taiga: mean ecoregion 590,000 km2 (median 333,000); largest patch 9.70 million km2 (63% of biome), about 10,500 x 2,100 km (circumpolar Eurasia-linked belt); largest single ecoregion East Siberian taiga 3.91 million km2
  - Desert/xeric: mean 259,000 (median 133,000); largest patch 15.4 million km2 (58%), about 8,700 x 4,200 km (Sahara-Arabia-Central Asia chain); largest ecoregion South Sahara desert 2.93 million km2
  - Tropical grass/savanna: mean 370,000 (median 167,000); largest patch 15.1 million km2 (70%), about 7,500 x 5,300 km; largest ecoregion Sahelian Acacia savanna 3.69 million km2 (Cerrado 1.92)
  - Moist tropical forest: mean 85,000 (median 32,000); largest patch 7.72 million km2 (39%), about 6,200 x 3,100 km (Amazon-Guianas); largest ecoregion Southwest Amazon moist forests 0.75 million km2
  - Temperate broadleaf/mixed: mean 152,000 (median 94,000); largest patch 3.93 million km2 (31%), about 5,100 x 2,000 km (Europe-Russia)
  - Temperate grass/savanna/shrub: mean 221,000 (median 129,000); largest patch 3.47 million km2 (32%), about 3,100 x 2,700 km (Eurasian steppe); Pontic steppe 1.0 million km2
  - Temperate conifer: mean 80,000; largest patch 1.31 million km2 (34%)
  - Montane grass/shrub: mean 106,000; largest patch 2.95 million km2 (59%), Tibetan Plateau, about 3,900 x 1,700 km
  - Tundra: mean 168,000 (median 51,000); largest patch 1.61 million km2 (18%; very fragmented: 12,800 polygons)
  - Tropical dry broadleaf: mean 69,000; largest patch 0.995 million km2 (25%); Caatinga 0.74 million km2
  - Mediterranean: mean 83,000; largest patch 0.70 million km2 (21%), about 2,400 x 960 km (Mediterranean basin)
  - Flooded grassland: mean 46,000; largest patch 0.19 million km2 (Zambezian 0.20, Sudd 0.19, Pantanal 0.17 million km2 as single ecoregions)
  - Tropical conifer: mean 46,000 (median 11,600); largest patch 0.16 million km2
  - Mangroves: mean 17,500; largest patch 0.021 million km2 (a coast strip about 650 x 180 km); biggest ecoregion Amazon-Orinoco-Southern Caribbean 41,000 km2
- Amazon biome 6.7 million km2; 6.5 million km2 (97%) forested — [WWF Living Amazon Report 2022](https://www.wwf.org.uk/sites/default/files/2023-01/Living%20Amazon%20Report%202022.pdf)
- Eurasian continental pole of inaccessibility (point farthest from any ocean) is about 2,510 km from the nearest ocean (older estimate 2,645 km), in Xinjiang — [inaccessibility.net](https://inaccessibility.net/?p=1169) (an enthusiast site; secondary)
- Sahel lies between the 200 mm and 600 mm annual isohyets (below 200 Saharan, above 600 Sudanian); the 1968-2000 normal shifted isohyets about 100 km south relative to earlier — [Mapping the Sahelian Space, arXiv](https://arxiv.org/pdf/1906.02223)
- Edge effects in forest fragments: microclimate edge effects up to 60 m, strongest within 100 m; wind damage 300-400 m; insect community change 200-400 m; ground fires at least 2,400 m — [Laurance et al. 2002, Conserv. Biol.](https://repository.si.edu/bitstream/handle/10088/1639/Laurance_et_al.pdf)
- COMPUTED transition belt widths from Koppen steppe classes (BSh+BSk) on the 1 km raster, along transects: Sahel/Sudan steppe band N-S about 200-230 km at 0, 10, 20 degrees E (151 km at 10 W); Great Plains steppe band E-W about 200 km at 44N, about 330-410 km at 36N to 48N (e.g. 327 km at 40N, 408 km at 36N, 413 km at 48N), measured between 112W and 85W; subarctic Dfc band N-S about 900 to 1,500 km in Siberia (894 km at 60E, 1,501 km at 90E, 1,017 km at 110E) — [Beck et al. data](https://doi.org/10.6084/m9.figshare.6396959). These are climate zone widths, not vegetation boundaries.
- Forest-savanna as alternative stable states over a mid-rainfall range (Hirota 2011) — only the press summary was found: [phys.org](https://phys.org/news/2011-10-forest-savanna-quickly.html) failed to load; see not-found list.

### Inferences
- A sim region of 100 to 300 km on a side is about the size of one dryland transition belt (200-400 km) or a typical median ecoregion (about 240 km square, ESTIMATE: sqrt(56,300) = 237 km). It is far smaller than a full biome patch (thousands of km). So a single region can show an ecotone, not the whole biome interior; cheap "interior" biome tiles should be tiled or repeated.
- If you want the world at true proportions but on a small map, scale area, not length: a 300 x 300 km region (90,000 km2) is 0.068% of ice-free land (90,000 / 132.24 million = 0.068%, ESTIMATE). One 14-biome map at 1:1 area proportions would give the desert 19.9% and mangroves 0.25% (at 90,000 km2 total, about 225 km2, i.e. 15 x 15 km — too small to show). Recommend a floor of about 1,000 to 2,500 km2 per biome tile.

### Gaps
- Actual treeline ecotone width in km or m: no number retrieved (see not-found).
- Forest-savanna transition width: no number retrieved.
- Sahel isohyet separation in km not stated by the arXiv paper; my Koppen transect (about 200-230 km) is the substitute.

---

## 3. Climate gradients (temperature with latitude and altitude, orographic rainfall, continentality)

### Takeaway
Temperature falls about 6.5 C per 1,000 m (standard) with real mountain values varying with season and weather; north-south, about 0.7 to 0.8 C per degree of latitude (ESTIMATE from Hopkins' law). Rain-shadow contrasts of 3x over 40 km and up to 11x over a few tens of km are documented, so a 100-300 km region can hold several biomes if it contains a mountain range.

### Cited Findings
- Standard environmental lapse rate 6.5 C per km; measured near-surface rates differ by day, month, season — [Mount Washington Observatory lapse rate research](https://mountwashington.org/?p=12251)
- Measured vertical gradients across 297 mountain station pairs worldwide range from +1.16 to -1.84 C per 100 m depending on region and season; the old 0.5 C per 100 m reduction is called inadequate — [Bögel 1956, Erdkunde](https://www.erdkunde.uni-bonn.de/article/view/1182)
- Hopkins' bioclimatic law (US, early 20th c.): events advance about 4 days per degree of latitude and 1 day per 100 ft (30.5 m) — [UW-Madison](https://www.aos.wisc.edu/~hopkins/ECS/spr_18/ECSs18supl11.html)
- Orographic precipitation (Roe 2005 review): Southern Alps NZ 11-12 m/yr peaking about 20 km upwind of the divide, below 1 m/yr on the eastern plains (about 11:1 or more); Hawaii 7.5 m/yr on the windward side versus under 0.5 m/yr on the 4,000 m summits (at least 15:1); European Alps maxima about twice interior values with no clear rain shadow; windward Olympic ridges about 2x adjacent valleys; moisture scale height about 4 km in the tropics, 2 km at high latitudes; fall-out can be advected 1.5-90 km depending on fall speed and wind — [Roe 2005, Annu. Rev. Earth Planet. Sci.](https://earthweb.ess.washington.edu/roe/Publications/Roe_OrogPrec_AnnRev05.pdf)
- Cascades example (USGS Ellensburg folio, historical): North Yakima just over 8 inches/yr, Ellensburg about 10 inches/yr, and Cle Elum, 25 miles away, "more than three times" Ellensburg's rainfall; eastern valleys treeless sagebrush, western half has yellow pine — [USGS Geologic Atlas Folio 86 text](https://pubs.usgs.gov/gf/086/text.pdf)
- Great Plains: land east of the 100th meridian has historically had 20+ inches/yr, west of it less; the line has shifted about 140 miles (225 km) east — [Birds Outside My Window, summarising Yale e360 / Columbia](https://www.birdsoutsidemywindow.org/2019/01/16/the-100th-meridian-is-moving-east/) (secondary; the underlying Columbia and Yale pieces were not fetched)
- Continentality: the Eurasian interior is about 2,500 km from an ocean (see Q2); no authoritative continentality-index numbers retrieved (see gaps).
- COMPUTED land fractions where winter-dry or steppe climates dominate are in Q1; the Great Plains steppe belt is 200-410 km wide, wide enough to hold one ecotone in a 300 km region.

### Inferences
- Latitude gradient ESTIMATE: 4 days/degree latitude = 1 day/100 ft, so 1 degree latitude (111 km) equals about 122 m altitude (4 days x 30.5 m / 1 day per 100 ft = 122 m). At 6.5 C/km that is 122 m x 6.5 = about 0.8 C per degree, or about 0.7 C per 100 km. Treat as a rule of thumb only (US spring phenology, not temperature measurement).
- Altitude vs latitude equivalence: 1,000 m climbs equals about 8 degrees of latitude (1,000 / 122 = 8.2, ESTIMATE), about 900 km of poleward travel. A 2,000 m range inside a 150 km region therefore packs the temperature span of about 1,800 km of latitude (ESTIMATE), enough for forest, subalpine conifer, alpine meadow and snow in one 100-300 km region.
- A mid-latitude mountain range 1.5 to 3 km high with prevailing onshore wind gives a rain-shadow ratio of about 3:1 over 40 km (Cascades) up to 10:1 over 50-100 km (Southern Alps). That alone turns a wet forest into steppe/sagebrush within one sim region.

### Gaps
- No measured latitudinal air temperature gradient (C per degree) from a primary climate dataset was retrieved; the 0.8 C figure is derived.
- Continentality (annual range vs distance from coast) numbers (for example Conrad index) not found.
- Sierra Nevada and Andes rain-shadow numbers: Roe 2005 text gave none.
- The Great Plains precipitation gradient in mm per 100 km: not found (Kansas State page redirected, High Plains Regional Climate Center pages not fetched).

---

## 4. Minimum viable area for biome representation and ecosystem function

### Takeaway
There is no single published minimum patch size for a biome. What exists: tropical forest fragments below about 100-400 ha lose biomass sharply to edge effects, species-area slopes of 0.15-0.4 imply about 10x area per about 1.4-2.5x species, and conservation authors argue for reserves in the 10,000s to 100,000s of km2 for full function. For a game, a biome tile of about 1,000 km2 or more should keep the edge zone minor.

### Cited Findings
- Edge-related biomass losses rise sharply for Amazon fragments under 100-400 ha depending on shape; 1-10 ha fragments lost species rapidly; no single critical size; ideally reserves of "tens to hundreds of thousands of km2" — [Laurance et al. 2002](https://repository.si.edu/bitstream/handle/10088/1639/Laurance_et_al.pdf)
- Species-area power law S proportional to A^z with z between 0.15 and 0.4 (Rosenzweig, as cited) — [arXiv q-bio/0412024](https://arxiv.org/pdf/q-bio/0412024)
- Pickett and Thompson (1978) introduced "minimum dynamic area" (a reserve large enough to survive a natural disturbance and recolonize); only search hits found, no number quoted — [search leads incl. Ambio review](https://www.ncbi.nlm.nih.gov/pmc/articles/PMC8035383/) (not fetched)

### Inferences
- Species-area arithmetic (ESTIMATE): with z = 0.25, a 10x area gives 10^0.25 = 1.78x species; with z = 0.15 it gives 1.41x; z = 0.4 gives 2.51x. Halving the area cuts species by 2^-0.25 = 16% at z = 0.25. So a 14-biome sample does not need proportional area; biodiversity scales sublinearly with area.
- Edge arithmetic (ESTIMATE): with 100 m strong edge zone on all sides, a 1 km2 patch (1 x 1 km) has (0.8 x 0.8)/1 = 64% interior; with the 300-400 m wind/insect zone, a 1 km patch has (0.4 x 0.4)/1 = 16% interior; a 10 x 10 km patch has 94% interior at 300 m. So 100 km2 (10 x 10 km) per biome tile is the practical floor for interior character, and 1,000+ km2 for animal ranges.
- Laurance's 100-400 ha threshold (1-4 km2) is the floor for forest structure only, not a floor for a functioning ecosystem with large animals.

### Gaps
- No peer-reviewed "minimum area to represent biome X" table found; Pickett-Thompson numbers not retrieved.
- Home-range / minimum viable population area for large mammals by biome: not searched.

---

## 5. Net primary productivity (NPP) by biome

### Takeaway
Land NPP averages 426 g C per m2 per yr (ice-free land, Field et al. 1998). By biome, classic Whittaker-style values (dry matter) run from about 2,000 g/m2/yr in tropical rain forest down to about 70 in desert scrub; converting dry matter to carbon at 0.45 (ESTIMATE) gives roughly 900 to 30 g C/m2/yr. Per-biome carbon values from Field 1998 or MODIS could not be fetched; confidence in the per-biome numbers is medium-low.

### Cited Findings
- Average NPP of land without permanent ice cover: 426 g C per m2 per yr (CASA model, satellite) — [BioNumbers 102938, citing Field et al. 1998 Science 281:237](https://bionumbers.hms.harvard.edu/bionumber.aspx?id=102938)
- Field et al. 1998 Table 1 via BioNumbers: tropical rainforests 17.8 Pg C/yr; broadleaf and needleleaf forests 3.1 Pg C/yr (class names are the MODIS/CASA land-cover classes, so ambiguous when mapped to WWF biomes) — [BioNumbers 102960](https://bionumbers.hms.harvard.edu/bionumber.aspx?id=102960), [BioNumbers 102962](https://bionumbers.hms.harvard.edu/bionumber.aspx?id=102962)
- Whittaker and Likens 1973 (as tabulated by Ricklefs), NPP g/m2/yr (dry matter) and area million km2: tropical rainforest 2,000 (17.0); tropical seasonal forest 1,500 (7.5); temperate rainforest 1,300 (5.0); temperate seasonal forest 1,200 (7.0); boreal forest 800 (12.0); savanna 700 (15.0); cultivated land 650 (14.0); woodland/shrubland 600 (8.0); temperate grassland 500 (9.0); tundra 140 (8.0); desert shrub 70 (18.0); swamp and marsh 2,500 (2.0); salt marsh 1,800 (1.4); lake and stream 500 (2.5) — [Ricklefs ch. 20 table](https://digfir-published.macmillanusa.com/ricklefs7e/ricklefs7e_ch20_7.html)
- Lieth-style table, mean NPP kg/m2/yr dry matter and range: tropical rain forest 2.8 (1-3.5); raingreen forest 1.75; summergreen 1.0; Mediterranean sclerophyll 0.8 (0.25-1.5); warm temperate mixed 1.0; boreal 0.65 (0.3-1.2); woodland 0.6; tundra 0.16 (0.06-1.3); desert scrub 0.07 (0.01-0.25); tropical grassland incl. savanna 0.8; temperate grassland 0.8; cold desert 0.003; swamp/marsh 2.0 — [FAO table](https://www.fao.org/4/k1100e/k1100e04.htm) (the page prints no source; OCR flaws). It conflicts with the Whittaker numbers for tropical rain forest (2.8 vs 2.0) and temperate grassland (0.8 vs 0.5). Use ranges, not point values.
- Site-level means (including belowground, ORNL NPP multi-biome): tropical forest total NPP 2,048 g/m2/yr (14 sites); boreal forest 696; C3 grassland 1,283; C4 grassland 1,462 — [ORNL DAAC NPP_MULTIBIOME guide](https://daac.ornl.gov/NPP/guides/NPP_MULTIBIOME.html). Units (dry mass vs carbon) not clearly stated and site sample is small; do not use as a biome average.
- Tundra site NPP 65 (polar desert/alpine tundra) to 120 (wet/moist tundra) g C/m2/yr at Toolik Lake — [ORNL NPP_TEM](https://data.ornldaac.earthdata.nasa.gov/public/npp/multi_biome/NPP_TEM/comp/NPP_TEM.pdf)

### Inferences
- Carbon conversion ESTIMATE: dry matter x 0.45. Tropical rainforest 2,000 x 0.45 = 900; seasonal tropical 1,500 x 0.45 = 675; temperate forest 1,200 x 0.45 = 540; boreal 800 x 0.45 = 360; savanna 700 x 0.45 = 315; temperate grassland 500 x 0.45 = 225; tundra 140 x 0.45 = 63; desert shrub 70 x 0.45 = 32 g C/m2/yr. (The 0.45 factor is a common rule of thumb that I did not verify in a source here.)
- Sanity check against Field 1998: area-weighted Whittaker land mean = sum(NPP x area) / sum(area). Using the Ricklefs rows above (terrestrial rows excluding swamp/lake) the sum is about 2000x17 + 1500x7.5 + 1300x5 + 1200x7 + 800x12 + 700x15 + 650x14 + 600x8 + 500x9 + 140x8 + 70x18 = 34,000 + 11,250 + 6,500 + 8,400 + 9,600 + 10,500 + 9,100 + 4,800 + 4,500 + 1,120 + 1,260 = 101,030 over 120.5 million km2 = 838 g/m2/yr dry matter, which is x 0.45 = about 377 g C/m2/yr (ESTIMATE). That is 11% below Field's 426, consistent in order of magnitude.
- Carrying-capacity ranking for the sim (relative NPP per km2, tropical rainforest = 1.00): seasonal tropical 0.75; temperate forest 0.6; boreal 0.4; savanna 0.35; temperate grass 0.25; Mediterranean about 0.3 (Lieth 0.8 / 2.8 = 0.29; woodland 600 / 2,000 = 0.30); tundra 0.07; desert 0.035. NPP is not edible food: human-usable fraction depends on farmable soil and domesticable plants and is far lower than NPP.

### Gaps
- Per-biome MODIS (MOD17) or Field 1998 Table 1 carbon values with areas: Science paper PDFs were blocked (robots, connection reset); BioNumbers gave only three entries.
- No source for flooded grassland, montane grassland, tropical coniferous forest and mangrove NPP aside from nearest-class mapping (swamp/marsh, woodland/shrubland, etc.).

---

## Master table

Areas: COMPUTED geodesic sums from the Ecoregions2017 polygons (Dinerstein et al. 2017 update of Olson 2001); percent of the 132.24 million km2 ice-free land; Dinerstein published % in brackets. NPP: Whittaker/Likens dry matter (g/m2/yr) -> g C (x 0.45, ESTIMATE); nearest-class mapping noted. Source for area: https://storage.googleapis.com/teow2016/Ecoregions2017.zip (published % at https://www.cbd.int/financial/2017docs/bioregions.pdf). NPP source: https://digfir-published.macmillanusa.com/ricklefs7e/ricklefs7e_ch20_7.html unless stated.

| Biome | Area (million km2) | % of ice-free land (published %) | NPP dry matter / ESTIMATE g C m-2 yr-1 | Mapping used for NPP | Confidence |
|---|---|---|---|---|---|
| 1 Tropical and subtropical moist broadleaf forest | 19.51 | 14.8 (14.4) | 2,000 / 900 | tropical rainforest | Area high; NPP medium |
| 2 Tropical and subtropical dry broadleaf forest | 3.87 | 2.9 (2.9) | 1,500 / 675 | tropical seasonal forest | Area high; NPP medium-low |
| 3 Tropical and subtropical coniferous forest | 0.68 | 0.5 (0.5) | about 1,200 / 540 (ESTIMATE, temperate seasonal forest as proxy) | none direct | Area high; NPP low |
| 4 Temperate broadleaf and mixed forest | 12.58 | 9.5 (9.3) | 1,200 / 540 | temperate seasonal forest | Area high; NPP medium |
| 5 Temperate conifer forest | 3.77 | 2.9 (2.8) | 1,300 / 585 (temperate rainforest) to 800 / 360 (boreal); wide | proxy | Area high; NPP low |
| 6 Boreal forest / taiga | 15.40 | 11.6 (11.4) | 800 / 360 (Lieth 650 / 290) | boreal forest | Area high; NPP medium |
| 7 Tropical grassland, savanna, shrubland | 21.32 | 16.1 (15.8) | 700 / 315 (Lieth 800 / 360) | savanna | Area high; NPP medium |
| 8 Temperate grassland, savanna, shrubland | 10.59 | 8.0 (7.8) | 500 / 225 (Lieth 800 / 360) | temperate grassland | Area high; NPP medium-low (sources conflict) |
| 9 Flooded grassland and savanna | 1.15 | 0.9 (0.9) | 2,500 / 1,125 (swamp and marsh) | proxy | Area high; NPP low |
| 10 Montane grassland and shrubland | 4.87 | 3.7 (3.6) | about 600 / 270 (woodland/shrubland proxy; ESTIMATE) | proxy | Area high; NPP low |
| 11 Tundra | 8.59 | 6.5 (8.7; see note) | 140 / 63 (Lieth 160) | tundra | Area medium (see tundra note); NPP medium |
| 12 Mediterranean forest, woodland, scrub | 3.30 | 2.5 (2.4) | 600-800 / 270-360 | woodland/shrub and sclerophyll (Lieth 800) | Area high; NPP low |
| 13 Desert and xeric shrubland | 26.29 | 19.9 (19.3) | 70 / 32 | desert shrub | Area high; NPP medium |
| 14 Mangroves | 0.33 | 0.25 (0.2) | about 1,800 / 810 (salt marsh as proxy, ESTIMATE) | proxy | Area high; NPP low |
| Subtotal 14 biomes | 132.24 | 100 | | | |
| Rock and Ice (mostly Antarctica) | 14.19 | not in land % | about 0 | | High |
| Grand total of dataset | 146.43 | | | | |
| Reference: Antarctic ice sheet / Greenland ice sheet | about 14 / about 1.7 | | | https://nsidc.org/learn/parts-cryosphere/ice-sheets/ice-sheet-quick-facts | High |
| Reference: Land mean NPP, ice-free land | | | 426 g C | https://bionumbers.hms.harvard.edu/bionumber.aspx?id=102938 | High |

Sum check: 19.51+3.87+0.68+12.58+3.77+15.40+21.32+10.59+1.15+4.87+8.59+3.30+26.29+0.33 = 132.24. Tundra note: Dinerstein publishes 8.7% (about 11.7 million km2 of a roughly 135 million km2 base, ESTIMATE); the polygon sum is 8.59 million km2 (6.5% of 132.24). Probably a treatment difference for ice-covered Arctic land, not verified.

Mean/median ecoregion size, largest patch: see Q2 findings.

---

## Sim use

Proportional sizing options (all ESTIMATE arithmetic unless sourced above):
- Share of land -> share of map. For a map where each biome gets its true share of ice-free land: use the % column. Example for a 300 x 300 km map (90,000 km2): desert 17,900 km2 (19.9%), savanna 14,500 km2 (16.1%), moist forest 13,300 km2 (14.8%), boreal 10,500 km2 (11.6%), temperate broadleaf 8,600 km2 (9.5%), temperate grass 7,200 km2 (8.0%), tundra 5,900 km2 (6.5%), montane 3,300 km2 (3.7%), temperate conifer 2,600 km2 (2.9%), dry tropical forest 2,600 km2 (2.9%), Mediterranean 2,200 km2 (2.5%), flooded grass 800 km2 (0.9%), tropical conifer 450 km2 (0.5%), mangroves 225 km2 (0.25%). (Each = 90,000 x share.)
- Floors: use at least about 100 km2 (10 x 10 km) per biome for interior character and about 1,000 km2 for animal ranges (Q4 arithmetic). Mangroves, tropical conifer and flooded grass fall below the floor and should be given floor-sized or coast-attached tiles, not proportional ones. Mangroves are real coast strips (largest ecoregion 41,000 km2 but patches only 650 x 180 km at most), so a coastal strip a few km wide is the true shape.
- Ecotone widths: dryland (steppe) transition belts are about 200-400 km wide on a real continent (Koppen COMPUTED). In a 100-300 km region, use 20-60 km blend zones if the region is a compressed slice, or one whole belt if it is true scale. Mountain transitions are much shorter: altitude equivalence of about 1,000 m per 8 degrees of latitude means a 2,000 m range can host 4-5 vegetation belts in 20-60 km horizontal distance (ESTIMATE; belts are driven by 6.5 C/km).
- Rain shadow: use 3:1 windward:leeward over about 40-100 km for a mid-latitude range of 1.5-3 km height; up to 10:1 for a very high, wet range (Southern Alps, Roe 2005). This alone gives forest to steppe inside one region.
- Distance to ocean: a 300 km box is "coastal" everywhere; interiors in the real world reach 2,500 km. If you want a continental interior (steppe, cold desert, taiga), either widen the map or fake continentality with a stronger rain shadow and a larger seasonal temperature swing.
- Feeding: the NPP ranking in Q5 gives relative carrying capacity per km2 (desert 0.035, tundra 0.07, temperate grass 0.25, savanna 0.35, boreal 0.4, temperate forest 0.6, seasonal tropical 0.75, rainforest 1.0); do not treat NPP as edible food. Use farmable-land share instead for population; the old table gives cultivated land 650 g/m2/yr dry matter (about 290 g C, ESTIMATE) over 14 million km2 (about 9.4% of the 149 million km2 total there).
- Cheap/expensive tradeoff: all values here are free public data; the computed polygon areas are reproducible from one 150 MB download. A 14-biome world at literal area proportions is cheap to build with noise-based zoning; a world where each biome is big enough to show its interior is expensive in map area (the 14 biomes at a 1,000 km2 floor each already take 14,000 km2 of a 90,000 km2 map). Recommend a hybrid: proportional for the top 6 biomes, floor-sized tiles for the rest.

---

## Not-found list (with routes tried)

| Item | Routes tried | Result |
|---|---|---|
| Olson 2001 BioScience per-biome km2 table | OUP BioScience page (paywall); CBD copy of the paper (no table); Dinerstein 2017 via CBD (percent + ecoregion counts only); WWF source.coop README (degrees2 only); computed from polygons | Replaced by COMPUTED areas and Dinerstein percentages |
| Field et al. 1998 Table 1 (per-biome NPP, area) | Science PDF mirrors at Univ. Lisbon (robots blocked, then connection reset); Oregon State fsl.orst.edu PDF (fetch error, 404 by curl); BioNumbers entries (3 values only); PMC tables (blocked by browser check) | Only land mean 426 g C and two Pg C totals |
| MODIS MOD17 per-biome mean NPP | Search only returned NTSG, Turner 2006, GMD supplements; not fetched | Not obtained |
| Whittaker and Likens original (1973/1975) table | BioNumbers 103491 (PDF link only); used Ricklefs and FAO reprints | Secondary reprints, dry matter basis |
| Holdridge life-zone area shares | One search (Koppen/biome overlap) returned no Holdridge area table | Not obtained |
| Whittaker biome diagram area shares | Not found; only older Lieth/Whittaker land-class areas | Partial |
| Treeline ecotone width (km or m) | Search on Harsch and Bader 2011; Ecography blog (no numbers); papers listed but not fetched | Not obtained |
| Forest-savanna transition width, Hirota 2011 | Search; phys.org page failed to load; PeerJ/BG preprints not fetched | Not obtained |
| Great Plains precipitation gradient (mm per 100 km) | Search; Kansas State page redirected; HPRCC pages not fetched; got only the 20-inch / 100th meridian line from a secondary blog | Not obtained |
| Latitudinal temperature gradient (C per degree) from primary data | NASA/GISS pages (qualitative); search | Derived from Hopkins' law instead (ESTIMATE) |
| Continentality (Conrad index or similar) numbers | Not searched in depth | Not obtained |
| Minimum patch size for a biome to function | Laurance (only for tropical forest); Pickett and Thompson hits not fetched; species-area z from arXiv | Partial |
| Sahara size, Siberian taiga size, Great Plains area (named external sources) | Computed from polygons instead (Sahara, taiga, savanna above) | Computed, no external confirmation |
| Amazon coast-to-interior distance | Not searched | Not obtained |

Notes for the main session: nothing was edited except this notes file. Scripts and downloads live in the scratchpad (/tmp/claude-0/-home-claude/9d23d53a-a153-58a7-a17e-98d8cc885222/scratchpad: area2.py, patch.py, beck/kg.py, beck/tr.py). Pre-existing unrelated files in scratchpad/dl were not touched or used.
