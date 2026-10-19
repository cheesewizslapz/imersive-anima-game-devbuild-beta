"""Ledger block for geology.py (owned by helper D).

Every hand-set number geology.py uses lives here. Real places named below are only measured
stand-ins for a KIND of rock or landform; the generated world copies no real region.
"""
from land.ledger import add

W = "https://en.wikipedia.org/wiki/"

# ---------------------------------------------------------------- physical constants
add("geo_rho_crust", 2700.0, "kg/m3", "SOURCED",
    "Standard continental crust density used in Airy isostasy; " + W + "Isostasy")
add("geo_rho_mantle", 3300.0, "kg/m3", "SOURCED",
    "Standard upper-mantle density used in Airy isostasy; " + W + "Isostasy")
add("geo_geotherm_c_per_km", 25.0, "degC/km", "SOURCED",
    "Typical continental geothermal gradient near the surface, about 25 degC per km; "
    + W + "Geothermal_gradient")
add("geo_surface_temp_c", 15.0, "degC", "SOURCED",
    "Global mean surface temperature, about 15 degC (starting point of the geotherm); "
    + W + "Global_surface_temperature")
add("geo_meta_low_c", 200.0, "degC", "SOURCED",
    "Lower limit of metamorphism, about 150-200 degC (upper value used: below it rock stays sedimentary); "
    + W + "Metamorphism")
add("geo_meta_high_c", 450.0, "degC", "SOURCED",
    "Onset of amphibolite-facies (medium-high grade: schist, gneiss), about 450-500 degC (lower value); "
    + W + "Metamorphic_facies")

# ---------------------------------------------------------------- sedimentary facies (layer cake)
add("geo_fair_weather_wave_base_m", 10.0, "m", "ESTIMATE",
    "Midpoint of 'fair-weather wave base typically 5-15 m' (Walker 1984 via Stevens & Bradley 2018, "
    "Aust. J. Earth Sci.; https://taylorandfrancis.com/knowledge/Engineering_and_technology/"
    "Chemical_engineering/Wave_base): sand above it, mud below")
add("geo_shelf_break_m", 140.0, "m", "SOURCED",
    "Shelf break at roughly 140 m depth; " + W + "Continental_shelf")
add("geo_shelf_gradient_deg", 0.5, "deg", "SOURCED",
    "Continental shelf slope 'on the order of 0.5 deg' (sets how fast water deepens away from an old shore); "
    + W + "Continental_shelf")
add("geo_chalk_depth_min_m", 100.0, "m", "SOURCED",
    "Chalk deposited on shelves at 100-600 m depth; " + W + "Chalk")
add("geo_chalk_depth_max_m", 600.0, "m", "SOURCED", "same; " + W + "Chalk")
add("geo_gypsum_frac", 0.20, "fraction of water left", "SOURCED",
    "Gypsum starts to precipitate when seawater is evaporated to about 20% of its volume; " + W + "Evaporite")
add("geo_halite_frac", 0.10, "fraction of water left", "SOURCED",
    "Halite follows at about 10%; " + W + "Evaporite")
add("geo_layers_min", 4, "layers", "ASSUMPTION",
    "Design 30: 4 to 8 sedimentary layers; no regional source read")
add("geo_layers_max", 8, "layers", "ASSUMPTION", "same as geo_layers_min")
add("geo_layer_thick_m", (20.0, 200.0), "m (uniform draw)", "ASSUMPTION",
    "Thickness of one seeded layer; no source read for a generic platform, chosen to give a 0.1-1.6 km stack")
add("geo_sea_depth_start_m", (-20.0, 300.0), "m (uniform draw)", "ASSUMPTION",
    "Water depth at map centre when the first layer formed; spans land-swamp to chalk-deep sea so the seed "
    "decides, not the code")
add("geo_sea_depth_step_m", 60.0, "m (std of random-walk step)", "ASSUMPTION",
    "Change of water depth between successive layers (transgression/regression); no source for a rate per layer")
add("geo_flag_prob", 0.5, "probability", "ASSUMPTION",
    "Even odds for each layer's warm / muddy / arid / restricted-basin flag; no prior on deep-time climate")
add("geo_evap_left_frac", (0.05, 0.30), "fraction (uniform draw)", "ASSUMPTION",
    "How far a restricted basin evaporated; compared with the SOURCED gypsum/halite thresholds")
add("geo_platform_dip_deg", (0.0, 0.05), "deg (uniform draw)", "ASSUMPTION",
    "Regional tilt of platform strata; platform beds are near flat, no number sourced")
add("geo_ref_surface_m", 5000.0, "m (gaussian sigma)", "ASSUMPTION",
    "Scale of the regional surface that valleys are measured down from (valley incision = regional - local height)")

# ---------------------------------------------------------------- fold belts, rifts, volcanoes, basement
add("geo_fold_wavelength_m", (4000.0, 15000.0), "m (uniform draw)", "ASSUMPTION",
    "Fold wavelength in a fold belt; buckling theory gives a range set by layer thickness, not sourced here")
add("geo_thrust_repeats", (1, 4), "times (integer draw)", "ASSUMPTION",
    "How many times thrust sheets stack the layer cake in a fold belt (thrusting repeats strata: "
    + W + "Thrust_fault); count not sourced")
add("geo_fold_amp_frac", 0.2, "fraction of wavelength", "ASSUMPTION", "Fold amplitude relative to wavelength")
add("geo_rift_layers", (3, 5), "layers (integer draw)", "ASSUMPTION", "Count of alternating rift-fill units")
add("geo_rift_layer_thick_m", (50.0, 500.0), "m (uniform draw)", "ASSUMPTION", "Thickness of one rift-fill unit")
add("geo_volc_pile_m", (100.0, 1000.0), "m (uniform draw)", "ASSUMPTION",
    "Thickness of a volcanic pile over older rock; no generic source")
add("geo_volc_age_ma", (0.01, 66.0), "Ma (log-uniform draw)", "ASSUMPTION",
    "Age of a volcanic field; log-uniform because volcanic relief that still stands is biased young")
add("geo_rhyolite_share", {"arc": 0.20, "rift": 0.15, "hotspot": 0.10}, "fraction of field", "ASSUMPTION",
    "Share of a volcanic field that is rhyolite. Context rules are SOURCED (andesite is the typical arc rock, "
    + W + "Andesite; rifts and continental hotspots are basalt-dominated with bimodal rhyolite, "
    + W + "Bimodal_volcanism) but the shares are not")
add("geo_pluton_share", 5.6 / (5.6 + 13.9), "fraction of crystalline basement", "ESTIMATE",
    "Plutonic 5.6% / (plutonic 5.6% + metamorphic 13.9%) of exposed rock (Wilkinson et al. 2001, "
    "https://gsa.confex.com/gsa/2001AM/webprogram/Paper21256.html) = 0.287; used as the per-cell chance in the "
    "pluton noise field, so each seed's share varies")
add("geo_pluton_scale_m", 8000.0, "m (noise sigma)", "ASSUMPTION", "Size scale of granite plutons in gneiss")
add("geo_quaternary_ma", 2.58, "Ma", "SOURCED",
    "Base of the Quaternary (ICS); fields younger than this keep a loose ash/tephra cover; "
    + W + "Quaternary")

# ---------------------------------------------------------------- glacial cover
add("geo_drift_thick_m", (50.0, 300.0), "m (uniform per area)", "SOURCED",
    "Glacial drift 50-300 m thick on an ice-sheet lowland south of a shield (stand-in for the KIND: glaciated "
    "sedimentary plain); Dale, Encyclopedia of Saskatchewan via design 30 / R4, "
    "https://esask.uregina.ca/entry/glaciation.html")
add("geo_drift_area_scale_m", 20000.0, "m (noise sigma)", "ASSUMPTION", "Size of areas sharing one drift draw")
add("geo_shield_drift_m", (0.0, 10.0), "m (uniform per area)", "ASSUMPTION",
    "Drift on a glaciated shield is thin and patchy (the shield is the ice's erosion zone, implied by the source "
    "above giving 50-300 m only south of it); no number sourced")
add("geo_kettle_min_m", 1.0, "m", "ASSUMPTION",
    "Smallest closed hollow counted as a kettle when hydro is not given (grey-closing test)")
add("geo_kettle_window_cells", 5, "cells", "ASSUMPTION", "Window of the kettle test (640 m at 128 m cells)")
add("geo_dune_relief_sigma_m", 1000.0, "m (gaussian sigma)", "ASSUMPTION",
    "In outwash/dune ground, cells above the 1 km smoothed surface are dunes, the rest outwash gravel")
add("geo_lgm_end_ka", 19.0, "ka", "SOURCED",
    "Last Glacial Maximum 26.5-19 ka (Clark et al. 2009, Science 325:710); "
    "https://www.science.org/doi/10.1126/science.1172873")
add("geo_exposure_yr_glaciated", "(geo_lgm_end_ka - start_ka) / 2 * 1000", "yr (formula)", "ESTIMATE",
    "Years a glaciated surface has been ice-free at the start era = (geo_lgm_end_ka - start_ka) / 2 x 1000 "
    "(midpoint of deglaciation window); computed in code because start_ka comes from WorldSpec")
add("geo_peat_rate_m_yr", 0.001, "m/yr", "SOURCED",
    "Peat growth about 1 mm per year (Project doc research/2026-10-14-sim-ecosystem-by-terrain.md, via design 30)")

# ---------------------------------------------------------------- slopes and soil
add("geo_colluvium_slope_deg", 30.0, "deg", "SOURCED",
    "Erosion rises with slope up to a threshold of about 30 deg, past which mass wasting takes over "
    "(Binnie et al. 2007 via SERC 'Soil versus rock-dominated landscapes', "
    "https://serc.carleton.edu/vignettes/collection/37906.html). NOTE: 128 m cells average slopes, so real "
    "hillslopes are steeper than the cell value")
add("geo_bare_rock_slope_deg", 35.0, "deg", "SOURCED",
    "Threshold hillslopes 'do not get steeper than about 35 deg'; soil-to-rock transition (DiBiase et al. "
    "2010/2012 via SERC, same URL; DiBiase et al. 2012 ESPL "
    "https://www.public.asu.edu/~aheimsat/publications/DiBiase%20et%20al%20ESPL%2012.pdf)")
add("geo_soil_P0_m_yr", 0.0002, "m/yr", "SOURCED",
    "Maximum soil production rate at zero soil depth, about 200 m/Myr (SERC page above); Wikipedia range "
    "0.08-2.0 mm/yr, " + W + "Soil_production_function")
add("geo_soil_k_per_m", 2.0, "1/m", "SOURCED",
    "Decay of soil production with depth, P = P0 exp(-k h), k = 2-4 per m (low end used; Heimsath et al. 1997); "
    + W + "Soil_production_function")
add("geo_erosion_m_yr", 54e-6, "m/yr", "SOURCED",
    "Global median drainage-basin erosion rate 54 m/Myr from 10Be (Portenga & Bierman 2011, GSA Today 21(8):4), "
    "https://rock.geosociety.org/gsatoday/archive/21/8/abstract/i1052-5173-21-8-4.htm")
add("geo_soil_slope_rule", "linear", "rule", "SOURCED",
    "Soil depth falls linearly with slope to zero at the bare-rock slope (Saulnier, Beven & Obled 1997, "
    "J. Hydrol. 202:158, 'Including spatially variable effective soil depths in TOPMODEL')")

# ---------------------------------------------------------------- rivers
add("geo_belt_to_width", 6.0, "ratio", "SOURCED",
    "Meander-belt width / bankfull width mostly 2-10, mode about 6 (Indiana fluvial erosion hazard study citing "
    "Williams 1986); https://feh.indianapolis.iu.edu/tools/feh-mapping/set-back-distances/")
add("geo_alluvium_thick_m", 5.0, "m", "ASSUMPTION", "Thickness of floodplain alluvium; no generic source")
add("geo_fallback_river_q_m3s", 0.5, "m3/s", "ASSUMPTION",
    "Only used when hydro gives a discharge grid but no river lines: cells above this carry alluvium")

# ---------------------------------------------------------------- deposits
add("geo_dig_limit_m", 14.0, "m", "SOURCED",
    "Deepest hand-dug Neolithic flint shafts about 14 m (Grime's Graves, via R9); bedrock deposits under more "
    "cover than this are not listed; " + W + "Grime%27s_Graves")
add("geo_flint_band_depth_m", (5.0, 10.0), "m below old sea floor", "SOURCED",
    "Flint forms 5-10 m below the sea floor in soft chalk (Clayton, Humberside Geologist 10, "
    "https://hullgeolsoc.co.uk/HG10-14.htm); bands parallel to bedding, " + W + "Chalk")
add("geo_obsidian_max_age_ma", 23.0, "Ma", "SOURCED",
    "'Obsidian older than Miocene in age is rare' (glass devitrifies); Miocene base 23 Ma; " + W + "Obsidian")
add("geo_amygdaloid_top_frac", (0.05, 0.20), "fraction of flow thickness", "SOURCED",
    "Uppermost 5-20% of Keweenawan rift basalt flows is amygdaloidal (host of native copper in the Portage Lake "
    "Volcanics); USGS PP 754-C, https://npshistory.com/publications/geology/pp/754-C/sec1.htm")
add("geo_copper_alteration_prob", 0.25, "probability per rift basalt field", "ASSUMPTION",
    "Chance hydrothermal fluids altered a rift basalt field enough to precipitate native copper; no source")
add("geo_tin_pluton_prob", 0.15, "probability per pluton", "ASSUMPTION",
    "Chance a granite pluton is a late, fractionated, tin-bearing one with a greisen roof (" + W + "Greisen); "
    "share not sourced")
add("geo_dissolution_depth_m", 500.0, "m", "SOURCED",
    "Deep evaporite salt is intact usually below about 500 m; above that groundwater dissolves it at the bed "
    "edges, feeding brine (Prairie Evaporite as stand-in, via R9); " + W + "Prairie_Evaporite_Formation")
add("geo_brine_pit_depth_m", 1.4, "m", "ESTIMATE",
    "Brine pits 4-5 ft deep (Petch 2006, Manitoba History 51, https://www.mhs.mb.ca/docs/mb_history/51/"
    "saltmaking.shtml): 4.5 ft x 0.3048 = 1.37 m")
add("geo_salt_crust_m", 0.025, "m", "ESTIMATE",
    "Salt crust 'an inch thick' (Henday 1754 via Petch 2006, same URL): 1 in = 0.0254 m")
add("geo_playa_catchment_m", 10000.0, "m", "ASSUMPTION",
    "Radius read around a terminal lake to decide its brine type (stand-in for its catchment)")
add("geo_bog_iron_renew_yr", 25, "yr", "ESTIMATE",
    "'The same bog can be harvested about once each generation' (" + W + "Bog_iron) x 25 yr per generation "
    "(ASSUMPTION length of a generation)")
add("geo_mussel_max_slope", 0.001, "m/m", "ASSUMPTION",
    "River reaches gentler than this count as low-shear, stable-bed reaches. Rule SOURCED (mussel beds form "
    "where shear stress is low and substrate stable: Morales et al. 2006, J. N. Am. Benthol. Soc. 25:664); "
    "the number is not")
add("geo_mussel_min_q_m3s", 1.0, "m3/s", "ASSUMPTION", "Smallest mean flow treated as a permanent river")

# Poisson site densities (sites per km2 of eligible ground, or per km of river). None are sourced: they set how
# sparse the list is, never whether a kind exists (eligibility rules decide that).
add("geo_site_density", {
    "chert": 0.05, "quartzite_cobbles": 0.02, "obsidian": 0.10, "clay": 0.01, "ochre": 0.02,
    "pyrite": 0.03, "salt_spring": 0.02, "salt_outcrop": 0.05, "native_copper": 0.02, "tin": 0.10,
    "bog_iron": 0.10, "building_stone": 0.01, "fieldstone": 0.005, "mussel_bed_per_km": 0.10,
}, "sites per km2 (mussels per km of river)", "ASSUMPTION",
    "Abundance of tool stone, ores and licks per area is a gap (design 30 open problem 3)")

# Qualities are 0..1 rankings for recipes, not measurements.
add("geo_quality", {
    "flint": 0.9, "chert": 0.6, "quartzite_cobbles": 0.5, "lake_clay": 0.8, "alluvial_clay": 0.6,
    "ochre_gossan": 0.7, "ochre_bog": 0.5, "pyrite": 0.6, "native_copper": 0.8, "tin": 0.6, "bog_iron": 0.5,
    "fieldstone": 0.4, "mussel": 0.6,
    "salt_chloride": 1.0, "salt_sulfate": 0.4, "salt_carbonate": 0.3,
}, "0..1", "ASSUMPTION", "Chloride (halite) brine preserves meat, sulfate salts are bitter and poor for curing "
    "(Petch 2006; design 30). Relative ranking from textbook descriptions (flint more even-fracturing than chert, etc.)")

# Rock-unit properties used for building stone (hardness on Mohs-like 1-10 rank, splits = splits into slabs,
# lime = burns to lime). Textbook properties; ranks are not measurements.
add("geo_rock_props", {
    "granite": (6, False, False), "gneiss": (6, True, False), "sandstone": (5, True, False),
    "shale": (2, True, False), "limestone": (3, True, True), "chalk": (2, False, True),
    "evaporite": (2, False, False), "coal": (2, False, False), "slate": (4, True, False),
    "schist": (4, True, False), "quartzite": (7, False, False), "marble": (3, False, True),
    "basalt": (6, False, False), "andesite": (6, False, False), "rhyolite": (6, False, False),
    "rift_sediment": (4, True, False),
}, "(hardness rank, splits, burns to lime)", "ASSUMPTION",
    "Textbook rock properties (limestone/chalk/marble are calcium carbonate and burn to lime: " + W + "Lime_(material)); "
    "ranks are qualitative")

add("geo_volc_neighbour_cells", 3, "cells", "ASSUMPTION",
    "How far (384 m) to look beside a volcanic field to read its tectonic context (arc, rift or hotspot)")
add("geo_rhyolite_patch_m", 2000.0, "m (noise sigma)", "ASSUMPTION", "Size scale of rhyolite domes/flows in a field")
add("geo_outcrop_cover_m", 1.0, "m", "ASSUMPTION",
    "Cover thin enough that bedrock counts as outcrop (visible stone, gossan stain); about a root/spade depth")
add("geo_building_min_hardness", 3, "hardness rank", "ASSUMPTION",
    "Rock at least this hard (or slabby, or lime-burning) counts as building stone")
