"""Ledger block for ecology.py (owned by helper E).

Every hand-set number the ecology module uses lives here. Names start with "eco.".
Region notes: the research (R1, R2, Project docs) was measured in real places. Each such number is a
STAND-IN for the KIND of land it describes (cold grassland, boreal forest, marsh ...), never a template
of that place. Modern animal densities stand in for the 12 ka fauna (Bison antiquus, horse, camel,
helmeted muskox, caribou); elk arrived late (R2 2.12).

Short source keys used below:
  R1   = /home/claude/livingsim/research2/R1-wild-plant-food.md
  R2   = /home/claude/livingsim/research2/R2-wild-animals.md
  P2G  = Project doc research/2026-10-14-sim-pass2-game-and-pre-horse-plains.md
  P2P  = Project doc research/2026-10-14-sim-pass2-plants.md
  BIO  = Project doc research/2026-10-14-sim-biome-areas-modern-and-scales.md
  D19  = /home/claude/livingsim/designs/19-fuel-limits.md
"""
from land.ledger import add

S, E, A = "SOURCED", "ESTIMATE", "ASSUMPTION"

# --------------------------------------------------------------------------- Holdridge life zones
HOLDRIDGE = ("Holdridge 1947, Science 105:367, https://doi.org/10.1126/science.105.2727.367 ; Holdridge 1967, "
             "Life Zone Ecology (Tropical Science Center, San Jose); restated in Ewel & Whitmore 1973, USDA FS "
             "Res. Pap. ITF-18, https://www.energy.gov/sites/default/files/2024-08/CFE%20ecological%20life%20zones.pdf")
add("eco.holdridge.bt_min_c", 0.0, "C", S,
    "Biotemperature: unit-period temperatures below 0 C count as 0. " + HOLDRIDGE)
add("eco.holdridge.bt_max_c", 30.0, "C", S,
    "Biotemperature: unit-period temperatures above 30 C count as 0 (Holdridge calls 30 C tentative). " + HOLDRIDGE)
add("eco.holdridge.pet_mm_per_c", 58.93, "mm per C of biotemperature per yr", S,
    "Potential evapotranspiration = 58.93 x mean annual biotemperature; PET ratio = PET / precipitation. " + HOLDRIDGE)
add("eco.holdridge.belt_edges_c", (1.5, 3.0, 6.0, 12.0, 24.0), "C biotemperature", S,
    "Belt edges on Holdridge's doubling scale: polar <1.5, subpolar/alpine 1.5-3, boreal/subalpine 3-6, "
    "cool temperate/montane 6-12, warm temperate+subtropical 12-24, tropical >=24. " + HOLDRIDGE)
add("eco.holdridge.belt_top_c", 30.0, "C", S,
    "Upper end of the tropical belt equals the biotemperature cap (30 C), used only for the belt's geometric centre. "
    + HOLDRIDGE)
add("eco.holdridge.polar_centre_c", 0.75, "C", A,
    "Polar belt is 0 to 1.5 C; a geometric centre is undefined at 0, so the arithmetic midpoint is used. Only "
    "scales NPP of polar desert (3 g/m2/yr), so it has no practical effect.")
add("eco.holdridge.per_edges", (0.125, 0.25, 0.5, 1.0, 2.0, 4.0, 8.0, 16.0), "PET ratio", S,
    "Humidity provinces on the doubling PET-ratio scale: superhumid <0.25, perhumid 0.25-0.5, humid 0.5-1, "
    "subhumid 1-2, semiarid 2-4, arid 4-8, perarid 8-16, superarid >16. " + HOLDRIDGE)
add("eco.holdridge.min_province_by_belt", (0, 4, 3, 2, 1, 1, 0), "province index (0 superarid .. 7 superhumid)", S,
    "Driest hexagon per region, in the order polar, subpolar, boreal, cool temperate, warm temperate, "
    "subtropical, tropical: polar = polar desert only; subpolar starts at dry tundra (subhumid); boreal at "
    "desert (semiarid); cool temperate at desert (arid); warm temperate and subtropical at desert (perarid); "
    "tropical at desert (superarid). Drier cells sit in that region's desert hexagon. Zone list as published "
    "by IIASA (Leemans 1990, after Holdridge 1967), https://en.wikipedia.org/wiki/Holdridge_life_zones . "
    + HOLDRIDGE)
add("eco.holdridge.critical_line_c", 16.97, "C biotemperature", E,
    "Frost line / critical temperature line splitting the 12-24 C row into warm temperate (frost) and "
    "subtropical (frost-free); in the tropical region the same line splits lower montane from premontane. "
    "Holdridge defines it by the occurrence of frost (Holdridge 1967; Corlett 2013, Biotropica, "
    "https://doi.org/10.1111/btp.12028 : 'split the 12-24 C zone into two ... at the frost line'; Lugo et al. "
    "1999 / ORNL https://epa-dccs.ornl.gov/documents/Holdridge_LifeZones.pdf : 'the presence of frost defines "
    "the boundary between the warm temperate and subtropical life zones'). This sim has no daily minima, so "
    "the line is placed as on Holdridge's chart, through the middle of the 12-24 C row on its log axis: "
    "12 x sqrt(2) = 16.97 C. Cross-check: Ewel & Whitmore 1973 give subtropical moist forest 'a mean "
    "biotemperature between about 18 and 24 C' and lower montane below it. " + HOLDRIDGE)

add("eco.holdridge.moist_forest_biomes", {"tropical": "tropical_rainforest", "subtropical": "tropical_seasonal_forest"},
    "biome for the humid-province (moist forest) hexagon, by row", E,
    "The same humidity province means different rainfall in the two rows because PET scales with "
    "biotemperature (58.93 mm/C): tropical moist forest at 27 C spans 1,591-3,182 mm, subtropical moist "
    "forest at 20 C spans 1,179-2,358 mm. Whittaker's rain forest / seasonal forest divide sits near "
    "2,500 mm at tropical temperatures (Whittaker 1975, Communities and Ecosystems, fig. 4-10), so the "
    "tropical moist hexagon is mostly rain forest and the subtropical one mostly seasonal forest "
    "(Ewel & Whitmore 1973 describe subtropical moist forest as semi-evergreen with a dry season). The "
    "asymmetry is deliberate, so a world whose biotemperature sits just under 24 C reads as seasonal "
    "forest at 1,400-2,300 mm, which is right for that rainfall. " + HOLDRIDGE)
add("eco.edaphic.surface_codes_from_geology", "geology.surface_names", "rule", A,
    "Surface class codes are read from the geology object's own class list, never assumed from the contract "
    "order. geology.py numbers its classes bare_rock 0, residuum 1, till 2, lake_clay 3, outwash_gravel 4, "
    "dune_sand 5 ...; the contract order would have mislabelled lake clay as droughty outwash gravel and dune "
    "sand as bare rock.")

# --------------------------------------------------------------------------- topographic water redistribution
# Water moves downhill, so a valley floor is wetter than the ridge above it even under the same rain. The
# TOPMODEL topographic wetness index (TWI) says how much: TWI = ln(a / tan b), a = upslope area per unit
# contour length, b = local slope. TOPMODEL ties the local soil-water deficit to the TWI by a straight line
# whose slope is the parameter m (a depth): D_i = D_mean - m (TWI_i - TWI_mean).
TWI = ("Beven & Kirkby 1979, Hydrol. Sci. Bull. 24(1):43-69, https://doi.org/10.1080/02626667909491834 ; "
       "restated with the grid recipe in Tarboton, Rainfall-Runoff Processes ch. 6, "
       "https://hydrology.usu.edu/RRP/pdfs/ch6.pdf (eq. 86-87: D = D_mean - m (ln(a/S) - lambda_mean))")
add("eco.twi.formula", "TWI = ln(a / tan b); a = A / cell_m (m2 per m of contour)", "method", S,
    "Topographic wetness index from the D8 upslope area A and the cell size as contour length (Quinn et al. "
    "1991, Hydrol. Process. 5:59-79, https://doi.org/10.1002/hyp.3360050106 ). " + TWI)
add("eco.twi.min_tan_slope", 0.001, "m/m", A,
    "Flat cells would give an infinite index (division by tan 0). The slope is floored at 0.1 % (1 m per km), "
    "the gradient of a slow lowland river; a steeper floor would hide real valley floors, a smaller one makes "
    "every plain a wetland. No published floor was read; TOPMODEL codes each choose their own.")
add("eco.twi.m_depth_m", 0.026, "m of water per unit of TWI", E,
    "TOPMODEL m (transmissivity decay depth): mean of two published worked values, 0.0125 m (GRASS r.topmodel "
    "sample parameter file, https://grass.osgeo.org/grass78/manuals/r.topmodel.html ) and 0.04 m (Tarboton ch. 6 "
    "worked example, theta_e / f = 0.2 / 5). Calibrated values in the literature spread from about 0.01 to "
    "0.1 m; the mean of the two documented examples is used because no single catchment is a template. " + TWI)
add("eco.twi.deficit_counts_once_a_year", "delta_P (mm/yr) = 1000 x m x (TWI_i - TWI_mean)", "rule", A,
    "TOPMODEL's deficit is a storage (a depth), not a yearly flux. It is read as the extra (or missing) "
    "plant-available water a cell holds over the growing season, refilled once a year, so the moisture "
    "ratio the life-zone lookup sees becomes PET / (P + delta_P). A cell on the landscape-mean TWI is "
    "unchanged. This likely understates run-on in dry country, where valley bottoms can more than double "
    "their water; the direction is right and the size is sourced, the yearly reading is not.")
add("eco.twi.reference", "mean TWI over land cells of the map", "rule", A,
    "TOPMODEL refers the index to the catchment mean. The whole map is treated as the catchment; a per-basin "
    "mean would be truer but makes the result depend on how basins are cut at the map edge.")
add("eco.twi.gain_cap", 1.0, "x annual precipitation", A,
    "Extra water from upslope is capped at the cell's own rainfall (at most doubling it). Cells that would get "
    "more are channel floors and basin bottoms, which the riparian, marsh and lake rules already cover.")
add("eco.twi.loss_cap", "hydro.runoff_mm (the water that actually drains away); P itself without hydro", "rule", E,
    "A ridge cannot lose more water than drains off it, so the TWI penalty is capped at the cell's runoff. "
    "Without a runoff field (unit tests) the cap is the rainfall itself, floored at 0.001 mm.")

# --------------------------------------------------------------------------- aspect and slope: sun on the ground
# A slope that faces the sun gets more radiation than flat ground, one that faces away gets less, so
# evaporative demand (PET) follows the ground. Clear-sky extraterrestrial radiation on a tilted plane is
# integrated over each day from the solar incidence angle; the ratio to flat ground scales PET, as
# Allen et al. (2006) do for the radiation-driven Hargreaves equation.
SOLAR = ("Allen, Trezza & Tasumi 2006, Agric. For. Meteorol. 139:55-73, https://doi.org/10.1016/j.agrformet.2006.05.012 ; "
         "incidence-angle equation also in Duffie & Beckman, Solar Engineering of Thermal Processes, eq. 1.6.2; "
         "declination and inverse relative distance from FAO-56 (Allen et al. 1998) eq. 23-24, "
         "https://www.fao.org/4/x0490e/x0490e07.htm")
add("eco.solar.incidence_formula",
    "cos(theta) = sin d sin lat cos s - sin d cos lat sin s cos g + cos d cos lat cos s cos w "
    "+ cos d sin lat sin s cos g cos w + cos d sin s sin g sin w", "formula", S,
    "Angle between the sun and the normal of a plane of slope s and aspect g (from south, west positive) at "
    "hour angle w and declination d. Beam on the plane counts only while the sun is above the horizon and in "
    "front of the plane. " + SOLAR)
add("eco.solar.declination", "d = 0.409 sin(2 pi J / 365 - 1.39); dr = 1 + 0.033 cos(2 pi J / 365)", "formula", S,
    "FAO-56 eq. 24 (declination) and eq. 23 (inverse relative Earth-Sun distance), J = day of year. " + SOLAR)
add("eco.solar.clear_sky_beam_index", 0.75, "fraction of extraterrestrial radiation", S,
    "Clear-sky shortwave at sea level Rso = 0.75 Ra (FAO-56 eq. 37, https://www.fao.org/4/x0490e/x0490e07.htm ).")
add("eco.solar.diffuse_index", 0.08, "fraction of extraterrestrial radiation", E,
    "Allen et al. 2006 eq. for the diffuse index: K_D = 0.35 - 0.36 K_B when K_B >= 0.15; with K_B = 0.75 "
    "(clear sky, sea level) K_D = 0.08. " + SOLAR)
add("eco.solar.diffuse_fraction", 0.08 / (0.75 + 0.08), "fraction of clear-sky global radiation", E,
    "Diffuse share of clear-sky radiation: K_D / (K_B + K_D) = 0.08 / 0.83 = 0.096. The diffuse part falls "
    "on a slope by its sky view (1 + cos s) / 2 (isotropic sky), the beam part by the incidence-angle ratio.")
add("eco.solar.pet_scales_with_radiation", "PET_slope = PET_Holdridge x Ra_slope / Ra_flat", "rule", E,
    "Radiation-based PET formulas are proportional to Ra (Hargreaves: ET0 = 0.0023 Ra (T + 17.8) sqrt(dT)); "
    "Allen et al. 2006 recommend the slope-adjusted Ra in such equations. Holdridge's PET is a temperature "
    "formula, so the same ratio is applied to it as a stand-in; flat ground is unchanged (ratio 1).")
add("eco.solar.month_weights", "land-mean Holdridge monthly contribution, clip(T_month, 0, 30)", "rule", E,
    "The yearly ratio weights each month by how much evaporative demand it carries (Holdridge PET is "
    "proportional to the positive monthly temperatures), so winter sun on a north wall at high latitude, when "
    "nothing evaporates, does not count. Mid-month days (J = 15 + 30.4 m) stand for each month.")
add("eco.solar.ignores", "cloud, terrain shadowing, ground reflection", "limits", A,
    "Clear-sky radiation overstates the aspect contrast in cloudy climates (diffuse light is larger under "
    "cloud); horizon shading by surrounding ridges and light reflected from nearby ground are left out.")
add("eco.solar.lut_bins", (1.0, 5.0), "degrees (slope step, aspect step)", A,
    "The ratio is tabulated by slope (0 to 70 deg, 1 deg steps) and aspect (5 deg steps) and looked up per "
    "cell, which is exact to within the bin width and keeps the full map under a second. Slopes above 70 deg "
    "use the 70 deg row.")
add("eco.solar.hour_steps", 288, "steps per day", A, "Daily integration of the incidence angle in 5-minute steps.")

# --------------------------------------------------------------------------- treeline (Paulsen & Korner)
PK = ("Paulsen & Korner 2014, Alpine Botany 124:1-12, https://doi.org/10.1007/s00035-014-0124-0 ; criteria as "
      "endorsed by GMBA, https://www.gmba.unibe.ch/services/tools/treeline_definition")
add("eco.treeline.day_threshold_c", 0.9, "C daily mean", S, "Growing-season day = daily mean air temp >= 0.9 C. " + PK)
add("eco.treeline.min_season_days", 94.0, "days", S, "Trees need a growing season of at least 94 days. " + PK)
add("eco.treeline.min_season_mean_c", 6.4, "C", S, "Mean air temperature over the growing season >= 6.4 C. " + PK)
add("eco.treeline.daily_from_monthly", "piecewise-linear between mid-month means", "method", A,
    "Paulsen & Korner used daily data; we interpolate daily means linearly between monthly means. This removes "
    "weather noise, so season length is slightly smoothed. No daily climate exists at map build time.")
add("eco.treeline.isotherm_sd_c", 0.8, "K", S,
    "Spread of the treeline growing-season ground temperature across 46 sites worldwide: 6.7 C +/- 0.8 SD "
    "(Korner & Paulsen 2004, J. Biogeogr. 31:713-732, https://doi.org/10.1111/j.1365-2699.2003.01043.x ; "
    "https://edoc.unibas.ch/8594 ). Used as the width of the forest-tundra band: the share of a cell's "
    "ground that carries trees is the normal probability that the local season mean exceeds the treeline "
    "isotherm, centred on the 6.4 C of Paulsen & Korner 2014 with this SD.")
add("eco.treeline.tree_probability", "Phi((season_mean - 6.4) / 0.8) x Phi((season_days - 94) / 11.75)", "rule", E,
    "Tree presence is continuous, not a cut: the warmth criterion gets the sourced 0.8 K spread; the "
    "season-length criterion gets the same relative spread, 94 x 0.8 / 6.4 = 11.75 days (no published "
    "spread for the 94-day rule was read, so this part is an estimate). The two are multiplied. Tree cover "
    "is the humidity-curve cover times this probability. `treeline_ok` stays true where the probability "
    "is at least one half, which is exactly the old 6.4 C / 94 day test.")
add("eco.treeline.band_probabilities", (0.15866, 0.84134), "tree probability", E,
    "The forest-tundra (open woodland) label spans the treeline isotherm +/- 1 SD: Phi(-1) = 0.159 to "
    "Phi(1) = 0.841, i.e. 1.6 K of season mean. Below it a forest-belt cell is labelled tundra (keeping its "
    "few scattered trees in tree_cover), above it closed forest. Check, not target: 1.6 K is about 250 m of "
    "elevation at 6.5 K/km or 1.5 to 2 degrees of latitude, the width of the real forest-tundra ecotone "
    "(100 to 300 km across northern Eurasia and Canada; e.g. Callaghan et al. 2002, Ambio Special Report 12, "
    "https://doi.org/10.1007/0044-7447-31.si12.3 ); +/- 2 SD would have made it twice as wide.")
add("eco.treeline.aspect_not_in_temperature", "aspect enters the treeline only through moisture", "rule", A,
    "Korner & Paulsen 2004 found the treeline root-zone temperature near 6.7 C on every aspect, the canopy "
    "making its own ground climate, so no aspect offset is added to the growing-season mean. Aspect still "
    "changes PET and so the humidity province (pole-facing slopes are wetter).")
add("eco.treeline.subpolar_belt_with_trees", "forest_tundra where tree probability >= 0.977", "rule", A,
    "Holdridge's subpolar belt (biotemperature 1.5 to 3 C) is tundra on his chart, but the Paulsen & Korner "
    "season test is the better treeline predictor. Where the two disagree the cell is shown as open woodland "
    "rather than closed forest, so the belt edge at 3 C does not draw a hard line.")
add("eco.npp.forest_tundra_mix", "NPP = tundra + tree_probability x (forest - tundra)", "rule", E,
    "Open woodland production is interpolated between the Whittaker & Likens tundra and forest means by the "
    "tree share; both ends are sourced, the straight line is not.")

# --------------------------------------------------------------------------- tree cover
add("eco.tree_cover.log2per_anchors", ((-2.0, 0.85), (-1.0, 0.70), (0.0, 0.30), (1.0, 0.05), (2.0, 0.0)),
    "(log2 PET ratio, canopy fraction)", A,
    "Holdridge names forest only on the humid side of the PET-ratio unity line (PET = precipitation) and "
    "steppe/scrub/desert on the dry side, so the forest-grassland transition (parkland) is centred on PER 1. "
    "The cover values themselves are guesses: no sourced cover-versus-PET-ratio curve was read. Linear in "
    "log2(PER) between anchors, flat outside.")
add("eco.tree_cover.riparian_max_per", 0.5, "PET ratio", A,
    "River and lake margins get water from upstream, so their moisture is treated as at least the humid "
    "province (PER <= 0.5) of their belt. Riverside woods in late-glacial steppe are sourced (R2 2.12, Wilson "
    "2010); the PER value used is not.")
add("eco.edaphic.droughty_per_factor", 2.0, "x PET ratio", A,
    "Holdridge recognised edaphic (soil) associations that differ from the climatic zone. Outwash gravel drains "
    "fast, so its PET ratio is doubled (one humidity province drier). The size of the shift is a guess. "
    "Loess/dune sand is left unchanged because that surface class mixes fertile loess with droughty sand.")

# --------------------------------------------------------------------------- wetland / riparian
add("eco.wetland.max_emergent_depth_m", 0.68, "m", S,
    "Broadleaf cattail grew in a maximum water depth of 27 in (68 cm) (Kellogg Biological Station, Michigan); "
    "stands also reported in about 1 m in SE Alberta. FEIS Typha latifolia, "
    "https://www.fs.usda.gov/database/feis/plants/graminoid/typlat/all.html . Shallower lake water becomes marsh.")
add("eco.riparian.band_m", 128.0, "m from fresh water", A,
    "Land within one 128 m cell of a river or lake is riparian. No sourced riparian width rule was read; one "
    "cell is the smallest band the grid can show.")
add("eco.ocean.sea_level_m", 0.0, "m", A, "Cells below 0 m that are not lakes are sea; terrain heights are above sea level.")

# --------------------------------------------------------------------------- NPP
WL = ("Whittaker & Likens 1973 as tabulated in Ricklefs, Economy of Nature ch. 20, "
      "https://digfir-published.macmillanusa.com/ricklefs7e/ricklefs7e_ch20_7.html (via BIO section 5)")
add("eco.npp.wl.tropical_rainforest", 2000.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.tropical_seasonal_forest", 1500.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.temperate_rainforest", 1300.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.temperate_seasonal_forest", 1200.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.boreal_forest", 800.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.savanna", 700.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.woodland_shrubland", 600.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.temperate_grassland", 500.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.tundra", 140.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.desert_shrub", 70.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.swamp_marsh", 2500.0, "g/m2/yr dry matter", S, WL)
add("eco.npp.wl.lake_stream", 500.0, "g/m2/yr dry matter", S, WL + "; per m2 of water surface")
add("eco.npp.cold_desert_rock", 3.0, "g/m2/yr dry matter", S,
    "Cold desert 0.003 kg/m2/yr, Lieth-style table, FAO https://www.fao.org/4/k1100e/k1100e04.htm (via BIO "
    "section 5; page prints no source). Used for polar desert and bare rock.")
add("eco.npp.ice", 0.0, "g/m2/yr", A, "Active ice sheet carries no rooted plants; physical, not measured.")
add("eco.npp.ocean", 0.0, "g/m2/yr", A, "Marine production is not modelled by this land generator.")
MIAMI = ("Lieth 1973, Human Ecology 1:303-332 (Miami model), https://doi.org/10.1007/BF01536729 ; equations "
         "reproduced in https://www.alice.cnptia.embrapa.br/alice/bitstream/doc/852804/1/ID410252009CBAcd217326.pdf")
add("eco.npp.miami.max", 3000.0, "g/m2/yr dry matter", S, "Miami model ceiling. " + MIAMI)
add("eco.npp.miami.t_a", 1.315, "-", S, "NPP_T = 3000 / (1 + exp(1.315 - 0.119 T)). " + MIAMI)
add("eco.npp.miami.t_b", 0.119, "1/C", S, "NPP_T = 3000 / (1 + exp(1.315 - 0.119 T)). " + MIAMI)
add("eco.npp.miami.p_k", 0.000664, "1/mm", S, "NPP_P = 3000 (1 - exp(-0.000664 P)); NPP = min(NPP_T, NPP_P). " + MIAMI)
add("eco.npp.scaling_rule", "WL_mean x Miami(cell) / Miami(zone centre), Miami fed biotemperature", "method", A,
    "Each biome's level comes from the Whittaker & Likens mean; within a biome the cell is scaled by the Miami "
    "model ratio between the cell's climate and the geometric centre of its Holdridge hexagon (centre fixed by "
    "the classification, not hand-set). Biotemperature replaces annual mean temperature in the Miami T term so "
    "only growing-season warmth counts (months below 0 C add nothing). Marsh and riparian cells use the T term "
    "only (water not limiting). Not modelled: lower CO2 at 12 ka.")

# --------------------------------------------------------------------------- deadwood fuel
add("eco.fuel.closed_forest_cwd_t_ha", 51.1, "t/ha", S,
    "Fallen log load, southeastern Canadian boreal stands, mean 51.1 (17.8 to 111.5) t/ha; Hely et al. 2000, Can. "
    "J. For. Res., https://sites.ualberta.ca/~flanniga/publications/2000%20Hely%20et%20al%20Coarse%20woody%20debris"
    "%20in%20the%20southeastern%20Canadian%20boreal%20forest%20-%20composition%20and%20load%20variations%20in%20"
    "relation%20to%20stand%20replacement.pdf (D19). Stand-in for every closed forest type.")
add("eco.fuel.scale_with_tree_cover", "fuel = 51.1 t/ha x tree_cover", "rule", A,
    "Deadwood assumed proportional to canopy cover, with the Hely stands taken as full cover. Non-boreal forests "
    "borrow the boreal load; no temperate or tropical coarse-woody-debris number was read.")
add("eco.fuel.log_decay_per_yr", (0.013, 0.036), "1/yr", S,
    "Log decay 0.013 to 0.036 per yr; Janisch et al. 2005, Ecoscience, "
    "https://andrewsforest.oregonstate.edu/sites/default/files/lter/pubs/pdf/pub4305.pdf (D19)")
add("eco.fuel.input_rule", "input = load x mean decay (0.0245/yr)", "rule", E,
    "At steady load, deadfall input = decay x load; (0.013 + 0.036)/2 = 0.0245; 51.1 x 0.0245 = 1.25 t/ha/yr "
    "(D19 range 0.66 to 1.84).")

# --------------------------------------------------------------------------- edible plant food (forage)
add("eco.food.kcal_per_kg.blueberry", 610.0, "kcal/kg fresh", S,
    "USDA FDC 167640, Blueberries, wild, raw (Alaska Native), reported calculated energy 61 kcal/100 g. "
    "https://fdc.nal.usda.gov/food-details/167640/nutrients ; retrieved 2026-10-16. "
    "Scientific-name fields conflict; not a universal Vaccinium or biome measurement.")
add("eco.food.kcal_per_kg.bush_cranberry_usda169804", 550.0, "kcal/kg fresh", S,
    "USDA FDC 169804, Cranberries, wild, bush, raw (Alaska Native), reported calculated energy 55 kcal/100 g. "
    "https://fdc.nal.usda.gov/food-details/169804/nutrients ; retrieved 2026-10-16. "
    "Record names Viburnum with conflicting species fields; this is NOT a verified lingonberry datum. "
    "The former lingonberry key was misidentified; numeric crop calculations remain unchanged and provisional.")
add("eco.food.kcal_per_kg.prairie_turnip", 1560.0, "kcal/kg raw", S,
    "USDA FDC 169818, Prairie Turnips, raw (Northern Plains Indians), reported calculated energy 156 kcal/100 g. "
    "https://fdc.nal.usda.gov/food-details/169818/nutrients ; retrieved 2026-10-16. Record-specific raw edible portion.")
add("eco.food.forest_berries_kg_ha", 32.3, "kg/ha/yr fresh", S,
    "Six fruit species pooled (Vaccinium, Shepherdia ...), forest stands, west-central Alberta foothills: about "
    "32.3 kg/ha (22.9 in clearcuts); Nielsen et al. 2004, For. Ecol. Manage. 199:67 (R1 2.1, abstract). "
    "Cross-check: Moola 1997 blueberry 3-yr mean 38.0 kg/ha.")
add("eco.food.peatland_berries_kg_ha", 10.55, "kg/ha/yr fresh", E,
    "Undrained Finnish peatland: bilberry 0 to 11.1, lingonberry 0 to 10.0 kg/ha (Silva Fennica 10573, P2P "
    "section 2); midpoints 5.55 + 5.0 = 10.55.")
add("eco.food.prairie_turnip_plants_ha", 12000.0, "plants/ha", E, "1.2 plants/m2 x 10,000 (Castle 2006, Kansas; R1 2.1)")
add("eco.food.prairie_turnip_take_frac", 0.03, "per yr", A,
    "Retained numerical prototype from R1's report of a Castle 2006 harvest projection; the full table was not "
    "rechecked in this pass. A projected sustainable take is not annual production, standing biomass or a personal quota. "
    "The author's 2016 follow-up cautions against assuming long-run stability: "
    "https://ethnobiology.org/conference/abstracts/39/prairie-turnips-15-good-model-goes-bad . "
    "No replacement demographic rate is established; see research packet section 34.")
add("eco.food.prairie_turnip_root_kg", 0.050, "kg", E,
    "Wild root takes 'several years to become chicken egg sized' (Castle 2006, R1 2.4); a large egg weighs about "
    "50 g (USDA SR Legacy, large egg). Size-to-weight via an egg is a rough proxy (root density assumed near an "
    "egg's); root weight itself is an R1 gap. Low confidence.")
add("eco.food.cattail_rhizome_dry_kg_ha", 19360.0, "kg/ha dry", S,
    "Belowground live biomass 1,936 g/m2 dry, Oak Hammock Marsh, Manitoba; Peterson 2015 (R1 2.1)")
add("eco.food.cattail_take_frac", 0.25, "per yr", S,
    "Taking no more than 1/4 of an area regrows in one good season; USDA NRCS Plant Guide Typha latifolia "
    "(R1 2.4; low confidence, no source given in the guide)")
add("eco.food.cattail_starch_frac", 0.38, "fraction of dry weight", E,
    "Rhizome starch about 30 to 46% (USDA NRCS guide, R1 2.1); midpoint (0.30 + 0.46)/2 = 0.38")
add("eco.food.kcal_per_g_carb", 4.0, "kcal/g", S, "Atwater factor for carbohydrate (R1 method note)")

# forage per biome: kcal per ha per yr of edible wild plant food (sustainable yield or yearly crop)
FB = 32.3 * (610.0 + 550.0) / 2.0          # forest berries, 18,734
PT = 12000.0 * 0.03 * 0.050 * 1560.0      # prairie turnip provisional budget, 28,080
CT = 19360.0 * 0.25 * 0.38 * 4.0 * 1000.0  # cattail rhizome sustainable take, 7,357,000
PB = 10.55 * (610.0 + 550.0) / 2.0         # peatland berries, 6,119
add("eco.forage.boreal_forest", FB, "kcal/ha/yr", A,
    "Forest berries 32.3 kg/ha x mean(610, 550) kcal/kg = 18,734. Mixed-species yield and Alaska blueberry/bush-cranberry "
    "energy records are not matched constituents. Unvalidated transfer; retained numerical prototype, not approved physical biomass.")
add("eco.forage.temperate_forest", FB, "kcal/ha/yr", A,
    "Borrows the forest-berry stand-in (18,734). Hazelnut (13 to 27 kg in-shell/ha in mast years, P2P) and acorns "
    "(red oak 324 kg/ha mean, wildlife takes all below 224) are left out: kernel share and oak share not sourced.")
add("eco.forage.temperate_rainforest", FB, "kcal/ha/yr", A, "No data; borrows the forest-berry stand-in.")
add("eco.forage.riparian", FB, "kcal/ha/yr", A,
    "Riverside shrub berries (saskatoon, chokecherry) have no sourced kg/ha (R1 gap 2); borrows the forest-berry "
    "stand-in. Goosefoot (276 to 2,854 kg/ha, Smith 1987) grows only on disturbed patches and is left to the sim.")
add("eco.forage.steppe", PT, "kcal/ha/yr", A,
    "Retained numerical prototype: 12,000 plants/ha x 0.03/yr x 0.050 kg x 1,560 kcal/kg = 28,080. "
    "Kansas density, a projected harvest fraction and an egg-size root-mass proxy do not establish physical annual "
    "plant production or transferable steppe yield. See research packet section 34. No parameter value or unit changed.")
add("eco.forage.wetland", CT, "kcal/ha/yr", E,
    "Cattail rhizome: 19,360 kg/ha dry x 25% take x 0.38 starch x 4 kcal/g = 7.36 million. Stock never binds; "
    "digging labour does (R1 section 3). Cross-check: Harrington flour 7,257 kg/ha standing.")
add("eco.forage.tundra", PB, "kcal/ha/yr", A,
    "No tundra yield read; borrows boreal peatland berries 10.55 kg/ha x 580 kcal/kg = 6,119. "
    "The 580 averages Alaska blueberry and bush-cranberry records, not the source's Finnish bilberry/lingonberry pair; unvalidated transfer.")
add("eco.forage.forest_tundra", (FB + PB) / 2.0, "kcal/ha/yr", E,
    "Open woodland at the treeline: midpoint of the forest-berry (18,734) and peatland-berry (6,119) stand-ins "
    "= 12,427. Both ends are stand-ins; the midpoint is arithmetic.")
add("eco.forage.cold_desert", PB, "kcal/ha/yr", A, "No data; sparse-cover analog, borrows the peatland-berry figure.")
add("eco.forage.warm_desert", PB, "kcal/ha/yr", A, "No data; sparse-cover analog, borrows the peatland-berry figure.")
add("eco.forage.woodland_shrub", FB, "kcal/ha/yr", A, "No data outside the northern research region; borrows forest berries.")
add("eco.forage.savanna", FB, "kcal/ha/yr", A, "No data outside the northern research region; borrows forest berries.")
add("eco.forage.tropical_seasonal_forest", FB, "kcal/ha/yr", A, "No data; borrows forest berries.")
add("eco.forage.tropical_rainforest", FB, "kcal/ha/yr", A, "No data; borrows forest berries.")
for _b in ("ocean", "lake", "ice", "bare_rock", "polar_desert"):
    add(f"eco.forage.{_b}", 0.0, "kcal/ha/yr", A,
        "No edible land-plant crop counted (water, ice, bare rock, polar desert). Wild rice is absent (R1 4.8).")

# year-to-year swing of the plant crop (multiplier on forage)
add("eco.forage_var.berry_cv_local", 1.43, "CV", E,
    "Blueberry fresh fruit, same plots, 12.10 / 1.57 / 100.35 kg/ha in 3 years: mean 38.0, SD 54.2, CV 1.43, "
    "max/min 64 (Moola 1997; R1 2.2). Only 3 years measured.")
add("eco.forage_var.berry_cv_regional", 0.605, "CV", E,
    "Swedish national bilberry CV 0.57 and lingonberry 0.64 (P2P section 5); mean 0.605. National averaging damps local swings.")
add("eco.forage_var.berry_max_min", 64.0, "ratio", S, "Moola 1997 blueberry 100.35 / 1.57 (R1 2.2)")
add("eco.forage_var.saskatoon_good_crop_yr", (3, 5), "years", S, "FEIS Amelanchier alnifolia (R1 2.2)")
add("eco.forage_var.root_dormant_frac", 0.05, "fraction/yr", S,
    "About 5% of prairie turnip plants unseen above ground in a given year (Castle 2006; R1 2.2); roots are 'last "
    "to succumb to and first to recover from' drought (Weaver 1954).")
add("eco.forage_var.root_cv", 0.05, "CV", A,
    "No yield CV for roots was found; the 5% dormancy share is used as the spread. Drought tolerance supports a small value.")
add("eco.forage_var.cattail_cv", 0.0, "CV", A,
    "Perennial rhizome stock carries between years; no year-to-year yield CV found.")
add("eco.forage_var.shape", "lognormal, mean 1", "distribution", A,
    "Spreads are sourced; the curve shape is not (D20). Lognormal keeps the multiplier positive and heavy-tailed.")

# --------------------------------------------------------------------------- game capacity (animals per km2)
# name pattern: eco.game.<biome>.<group>.<species>; groups: big_grazer, browser, small_game, waterfowl, beaver_colonies
add("eco.game.steppe.big_grazer.bison_antiquus_standin", 9.7, "per km2", E,
    "30 million bison / 3.1 million km2 Plains = 9.68 (Epp & Dyck 2002, pre-contact, range-wide incl. migrants; "
    "P2G 1). Modern bison stand in for Bison antiquus. Extinct horse and camel shared this guild at 12 ka (R2 2.12); "
    "no density exists for them, so they are inside this total, not added to it.")
add("eco.game.steppe.big_grazer.pronghorn", 0.42, "per km2", S,
    "Alberta primary range provincial mean 0.42 (2021 survey, MODERN; P2G 2)")
add("eco.game.steppe.browser.mule_deer", 1.18, "per km2", S,
    "Dry mixed-grass SE Alberta WMU 118, Feb 2019, 1.18 (MODERN; P2G 2)")
add("eco.game.steppe.waterfowl.breeding_ducks", 23.2, "birds per km2", E,
    "11.6 breeding pairs/km2, 10 species, parkland and grassland strata 1960s (Vermeer 1972; P2G 4) x 2 birds. "
    "Breeding season only.")
add("eco.game.steppe.small_game.gap", 0.0, "per km2", A,
    "Jackrabbit, ground squirrel and sharp-tailed grouse densities not found (R2 gaps 5 to 7).")
add("eco.game.temperate_forest.big_grazer.bison_resident", 1.94, "per km2", E,
    "Resident (non-migrant) component 6 million / 3.1 million km2 (Epp & Dyck 2002; P2G 1). Bison antiquus stand-in.")
add("eco.game.temperate_forest.big_grazer.elk", 0.75, "per km2", S,
    "Aspen parkland, Greater Moose Mountain 2024 (MODERN; P2G 2). Elk arrived late after the ice (R2 2.12); kept "
    "as a stand-in mixed feeder.")
add("eco.game.temperate_forest.browser.moose", 0.46, "per km2", S, "Aspen parkland, Greater Moose Mountain 2024 (MODERN; P2G 2)")
add("eco.game.temperate_forest.browser.deer", 2.38, "per km2", E,
    "Agricultural parkland river valley WMU 254 (2016): white-tailed 1.44 + mule 0.94 (MODERN; Project doc "
    "sim-food-yields-PARTIAL). Deer presence at 12 ka unconfirmed (R2 gap 13).")
add("eco.game.temperate_forest.small_game.snowshoe_hare_peak", 180.0, "per km2", E,
    "Kluane spring peak 1.6 to 2.0 hares/ha (Hodges, Krebs et al. 2001; R2 2.2) midpoint x 100. Cycle PEAK; lows "
    "are 1 to 10 per km2.")
add("eco.game.temperate_forest.small_game.ruffed_grouse", 10.75, "per km2", E,
    "Spring 3.5 to 18 per km2 (Meyer 2011 FEIS; R2 2.2) midpoint")
add("eco.game.temperate_forest.waterfowl.breeding_ducks", 23.2, "birds per km2", E, "Vermeer 1972 parkland (see steppe entry)")
add("eco.game.boreal_forest.big_grazer.woodland_caribou", 0.065, "per km2", E,
    "Alberta boreal 0.05 and 0.08 (Edmonds, Rangifer; P2G 2) midpoint. Caribou were present south of the ice (R2 2.12).")
add("eco.game.boreal_forest.browser.moose", 0.87, "per km2", E,
    "Saskatchewan transition/boreal WMZ 56: 0.65 to 1.09 (1998 to 2015; P2G 2) midpoint")
add("eco.game.boreal_forest.small_game.snowshoe_hare_peak", 180.0, "per km2", E, "Kluane spring peak (see temperate_forest)")
add("eco.game.boreal_forest.small_game.forest_grouse", 17.9, "per km2", E,
    "All forest grouse 2.8 to 33 per km2 across a hare cycle, Kluane (Martin et al. 2001; R2 2.2) midpoint")
add("eco.game.boreal_forest.waterfowl.breeding_ducks", 23.2, "birds per km2", A,
    "Boreal breeding-duck density not found; parkland value borrowed (likely high for boreal).")
add("eco.game.tundra.big_grazer.caribou", 0.065, "per km2", A,
    "Barren-ground caribou and helmeted muskox densities not found (R2 gap 3); boreal woodland caribou value borrowed.")
add("eco.game.tundra.small_game.gap", 0.0, "per km2", A, "Ptarmigan and arctic hare densities not found (R2 gap 7).")
add("eco.game.tundra.waterfowl.gap", 0.0, "birds per km2", A, "Tundra waterfowl densities not found (R2 gap 8).")
add("eco.game.wetland.small_game.muskrat_max", 1000.0, "per km2", E,
    "Maximum breeding density 5 pairs/ha (Snyder 1993 FEIS; R2 2.2) = 10 animals/ha x 100. A ceiling, not a mean.")
add("eco.game.wetland.waterfowl.breeding_ducks", 23.2, "birds per km2", A,
    "Vermeer's figure is per km2 of pothole landscape, not per km2 of marsh; used for marsh cells as a floor.")
add("eco.game.riparian.beaver_colonies.per_km_stream", 0.46, "colonies per km of stream", S,
    "Camrose Creek aspen parkland 0.46 colonies/km (Loates & Hvenegaard 2008; P2G 5); literature 0.40 to 0.80. "
    "Per cell: 0.46 x (cell length in km) / cell area km2.")
add("eco.game.temperate_rainforest.borrow", "temperate_forest", "biome", A, "No data; uses temperate_forest animals.")
add("eco.game.forest_tundra.borrow", "boreal_forest", "biome", A,
    "Open woodland at the treeline: no separate densities read; uses the boreal forest animals (caribou, moose, "
    "hare, grouse), which all range into the forest-tundra.")
add("eco.game.cold_desert.borrow", "steppe", "biome", A,
    "No cold-desert density read; steppe animals used. Pronghorn are densest at 254 to 381 mm rain (Howard 1995, R2 2.2).")
# Warm-climate biomes (added Oct 15). Surveys give BIOMASS (kg/km2); it is turned into animals per km2 with a
# representative body mass. The mass cancels out of the food energy (energy = animals x mass x edible share),
# so only the biomass matters for food; the mass only sets how many animals that is.
_HEMPSON = ("Hempson, Archibald & Bond 2015, Science 350:1056-1061, 'A continent-wide assessment of the form and "
            "intensity of large mammal herbivory in Africa', https://biblioteca.biofund.org.mz/wp-content/uploads/2019/01/"
            "1548853729-F0787.1056%201056..1061.pdf")
_MANDUJANO = ("Mandujano & Naranjo 2010, J. Trop. Ecol. 26:13-23, 'Ungulate biomass across a rainfall gradient', "
              "https://doi.org/10.1017/S0266467409990411 (text: https://inecol.repositorioinstitucional.mx/jspui/bitstream/1005/246/1/6361_2010-10005.pdf)")
_PERES = ("Peres 2000, Conserv. Biol. 14:240-253, 'Effects of subsistence hunting on vertebrate community structure in "
          "Amazonian forests', https://biodiversity.tamu.edu/files/2013/05/Peres2000EffectsHuntingAmazonConBio-1.pdf")
add("eco.game.savanna.big_grazer.savanna_herbivore_mix", 17.0, "per km2", E,
    "Wild large herbivores excluding elephants peak at about 1,700 kg/km2 near 700 mm rain (" + _HEMPSON + "). "
    "1,700 / 100 kg representative mass (ASSUMPTION; mass cancels out of food energy) = 17. STAND-IN: modern Africa; "
    "the peak of the curve, so an upper value for drier or wetter savanna.")
add("eco.game.tropical_seasonal_forest.browser.dry_forest_ungulate_mix", 123.3, "per km2", E,
    "Pooled tropical dry-forest ungulate biomass 4,933 kg/km2 (" + _MANDUJANO + "), / 40 kg representative mass "
    "(ASSUMPTION) = 123.3. STAND-IN: modern, pooled across continents including large Asian and African species; the "
    "same paper measured only 618 kg/km2 at a Mexican dry forest (Chamela), so this may be high for a small-bodied fauna.")
add("eco.game.tropical_rainforest.browser.wet_forest_ungulate_mix", 24.9, "per km2", E,
    "Pooled tropical wet-forest ungulate biomass 995 kg/km2 (" + _MANDUJANO + "), / 40 kg (ASSUMPTION) = 24.9. "
    "Cross-check: unhunted Amazonian ungulates 337 kg/km2 (" + _PERES + "). STAND-IN: modern, mixed continents.")
add("eco.game.tropical_rainforest.small_game.forest_game_mix", 154.8, "per km2", E,
    "Unhunted Amazonian game biomass 724 kg/km2 minus ungulates 337 = 387 kg/km2 of primates, large rodents and "
    "large birds (" + _PERES + "), / 2.5 kg representative mass (ASSUMPTION; Peres' all-game mean is about 3.2 kg) "
    "= 154.8. STAND-IN: modern Amazonia.")
add("eco.game.warm_desert.big_grazer.dorcas_gazelle", 1.58, "per km2", E,
    "About 60 dorcas gazelle (15 kg) on a 38 km2 fenced plain, Dghoumes National Park, Tunisia, 2012 sweep census "
    "(Cooke, Woodfine, Petretto & Ezard 2016, Ecol. Evol. 6:6354-6365, https://pmc.ncbi.nlm.nih.gov/articles/PMC5016655): "
    "60 / 38 = 1.58. STAND-IN: modern North Africa, a protected reintroduced herd (likely above wild density); "
    "the reintroduced oryx on the same plain are left out.")
add("eco.game.woodland_shrub.borrow", "savanna", "biome", A,
    "No Mediterranean-type shrubland or woodland ungulate survey with a density per km2 was read (Doñana gives only "
    "transect indices). Borrows the savanna herbivores, the nearest open warm woodland; likely high.")

# --------------------------------------------------------------------------- fish
add("eco.fish.lake_standing_kg_ha", 99.0, "kg/ha of water", E,
    "Total fish standing crop, lakes with normal fish 88 lb/acre x 1.121 = 99 kg/ha (Schneider 1973, 64 Michigan "
    "lakes; R2 2.9). Stand-in: warmer southern lakes.")
add("eco.fish.lake_yield_kg_ha_yr", 2.3, "kg/ha/yr", E,
    "Lake Winnipeg commercial catch by decade 1940s to 2000s: 3.3, 2.5, 1.5, 1.8, 2.4, 2.0, 2.6 kg/ha/yr (P2G 4); "
    "mean 2.3. Within Ryder MEI band 1.1 to 4.9.")
add("eco.fish.river_borrow_lake", True, "flag", A,
    "River and stream fish per ha not found (R2 gap 9, P2G 4); lake values used for river water.")
add("eco.fish.marsh_borrow_lake", True, "flag", A,
    "Shallow-marsh/pond fish not found (winterkill-prone); lake values used.")
add("eco.fish.cold_borrow_lake", True, "flag", A,
    "No cold (tundra/ice-margin) lake fish numbers; the same lake values are used in every belt.")
