"""Ledger block for render.py (owned by helper F).

Presentation numbers that decide WHAT the map shows from the world's own fields (which relief scales
are exaggerated, which fields tint the vegetation, how wide a riparian corridor is drawn, what counts
as wet ground). Pure styling (hex colours, fonts, panel layout) stays in render.py's STYLE tables.
Names start with "render.".
"""
from land.ledger import add

S, E, A = "SOURCED", "ESTIMATE", "ASSUMPTION"

# --------------------------------------------------------------------------- relief on low ground
PATTERSON = ("Patterson, 'Shaded relief: ideas and techniques', https://shadedrelief.com/shaded_relief/ ; "
             "Patterson, 'Resolution bumping', https://shadedrelief.com/bumping/ ")
add("render.relief.local_window_m", 1500.0, "m", E,
    "Window of the high-pass (height minus its 1.5 km mean) whose residual is shaded as a separate 'local' "
    "relief layer. Chosen to hold the landforms a plain has: river terraces, levees and gentle swells are "
    "5-20 m high and 0.3-3 km across (Leopold, Wolman & Miller 1964, Fluvial Processes in Geomorphology, "
    "ch. 7, floodplain and terrace dimensions), so a 1.5 km window keeps them and drops the regional slope. "
    "Multi-scale shading of this kind is Patterson's resolution bumping and Kennelly & Stewart 2014 "
    "'General sky models for illuminating terrains', IJGIS 28(2), texture shading. " + PATTERSON)
add("render.relief.local_slope_quantile", 0.80, "quantile of the local-layer slope", A,
    "The main layer scales its exaggeration from the 98th-percentile slope, so the steepest 2% of ground "
    "(valley sides) set it and a plain whose median slope is 1% gets no shading at all (seed 1: median slope "
    "0.011, 98th percentile 0.081). The local layer scales from the 80th percentile of the ground that has any local relief "
    "instead, the slope most ordinary ground has (a dead-flat plain with a few terraces is scaled by the "
    "terraces); the steepest 20% then saturates in this layer, which the main layer still draws "
    "correctly.")
add("render.relief.local_target_slope_deg", 20.0, "deg", A,
    "The render.relief.local_slope_quantile slope of the local layer is exaggerated to read at 20 deg, a little over half the "
    "35 deg used for the main relief, so terraces show as soft steps rather than as cliffs.")
add("render.relief.local_ve_max", 40.0, "x", A,
    "Cap on the exaggeration of the local layer. The main layer is capped at 5x (Patterson, Jenny 2001) "
    "because exaggerating a whole plain turns height noise into false hills; the local layer only carries "
    "the residual after the 1.5 km mean, so 5-20 m steps need up to 40x at 107 m per pixel to reach 20 deg. "
    "Above this the layer would amplify single-cell noise.")
add("render.relief.local_weight", 0.35, "share of the shade signal", A,
    "The local layer carries 35% of the final shade signal and the broad+fine Swiss blend 65%, so big forms "
    "still dominate where they exist and the local layer fills in where they do not.")
add("render.relief.local_floor_m", 2.0, "m", A,
    "Local relief under 2 m (one part in 50 of the 100 m used to scale the layer) is not exaggerated: the "
    "terrain grid's own rounding noise is below this, real levees and terraces are above it.")

# --------------------------------------------------------------------------- vegetation mottling
add("render.veg.cover_darken", 0.16, "fraction of lightness", A,
    "Closed canopy (tree_cover 1) is drawn 16% darker than open ground of the same biome, so the canopy "
    "density the ecology computed is visible. Dense forest reads darker green in true-colour imagery "
    "(e.g. Natural Earth II land-cover shading); the strength is a presentation choice.")
add("render.veg.npp_lighten", 0.10, "fraction of lightness", A,
    "Within one biome, ground at the biome's 10th-percentile net primary productivity is drawn 10% paler "
    "(more yellow-grey) than at its 90th percentile, as poorer ground is in true-colour imagery.")
add("render.veg.moisture_range_m", 1500.0, "m from water", E,
    "Distance over which the moist-ground tint fades out. Mean floodplain width of medium rivers is of "
    "the order of 1-3 km (Leopold, Wolman & Miller 1964, ch. 7); 1.5 km is the middle of that range.")
add("render.veg.moisture_strength", 0.10, "fraction", A,
    "Ground at the water's edge is tinted 10% toward the biome's wet-ground colour (darker, bluer green), "
    "fading to 0 at render.veg.moisture_range_m.")
add("render.surface.tints", {
    "alluvium": ("#8fa77a", 0.35), "lake_clay": ("#9aa08d", 0.45), "outwash_gravel": ("#c9c2a0", 0.45),
    "dune_sand": ("#d9cc9e", 0.55), "kettle_peat": ("#7d8d78", 0.45), "bare_rock": ("#b4ab9d", 0.50),
    "colluvium": ("#a8a98a", 0.20), "volcanic_ash": ("#9d968c", 0.35), "residuum": None, "till": None,
    "glacier_ice": None, "sea_floor": None}, "(#hex colour, blend weight) per surface class", A,
    "Surface geology classes (from geology.surface_names) shift the land tint toward a surface colour: "
    "alluvium a fresh floodplain green, lake clay a grey-green flat, outwash gravel and dune sand pale "
    "yellow-greys, peat a dark olive, bare rock a stone grey. The colours follow the land-cover tints of "
    "Natural Earth II (Patterson); the weights are a presentation choice. None = no shift (the biome colour "
    "already describes the ground).")
add("render.surface.dark_mult", 0.55, "x lightness", A,
    "In the dark theme the surface tints are multiplied by 0.55 so they sit in the night palette.")

# --------------------------------------------------------------------------- riparian corridors
add("render.riparian.belt_width_mult", 4.3, "x channel width", S,
    "Meander belt width B = 4.3 w^1.12 (metres) for w the bankfull channel width: Williams 1986, "
    "'River meanders and channel size', J. Hydrology 88:147-164, https://doi.org/10.1016/0022-1694(86)90202-7 ."
    " The riparian corridor is drawn as wide as the meander belt, the zone a river's floodplain forest fills.")
add("render.riparian.belt_width_exp", 1.12, "exponent on channel width (m)", S,
    "Exponent of the Williams 1986 meander-belt relation (see render.riparian.belt_width_mult).")
add("render.riparian.min_px", 2.5, "px at 2048 px output", A,
    "A corridor narrower than 2.5 px is drawn 2.5 px wide so small streams still carry a faint green "
    "line of riparian wood at map scale; the minimum scales with output size.")
add("render.riparian.strength", 0.45, "fraction", A,
    "The corridor tints 45% toward the riparian colour at the river, feathered to 0 at the belt edge.")

# --------------------------------------------------------------------------- wet ground
add("render.wet.slope_max", 0.005, "m/m", E,
    "Ground with slope under 0.5% beside fresh water is drawn as wet: floodplain and marsh surfaces have "
    "slopes of 0.0001-0.005 (Leopold, Wolman & Miller 1964, ch. 7, Table 7-4 style floodplain gradients); "
    "steeper ground drains.")
add("render.wet.dist_fresh_max_m", 400.0, "m", A,
    "Only flat ground within 400 m of fresh water (about three cells) is drawn wet: the band in which a "
    "shallow water table is likely. Not a hydrology rule, a drawing rule: the world has no water-table field.")
add("render.wet.lake_clay_counts", True, "bool", A,
    "Flat lake-clay plains count as wet ground at any distance from water: a drained glacial-lake floor is "
    "poorly drained clay.")
add("render.wet.strength", 0.22, "fraction", A, "Wet ground tints 22% toward the wet colour (a dark blue-green).")
add("render.wet.hatch_period_px", 6.0, "px at 2048 px output", S,
    "Marsh is shown by short horizontal dashes (the marsh / swamp symbol of USGS and Swisstopo topographic "
    "maps, e.g. USGS Topographic Map Symbols sheet, https://pubs.usgs.gov/gip/TopographicMapSymbols/ ). "
    "The dash rows repeat every 6 px at 2048 px; the spacing scales with output size.")
add("render.wet.hatch_strength", 0.16, "fraction", A, "Dash rows darken the wet tone by a further 16%.")

add("render.river.dash_px", 9.0, "px at 2048 px output", S,
    "Intermittent watercourse symbol: dashes about 2 to 3 mm long at print scale, after the USGS topographic "
    "map symbol sheet (US Geological Survey, Topographic Map Symbols, 'Intermittent stream': dash and dot "
    "pattern) and the Swiss national map specification; at 2048 px for 220 km one dash is about 1 km of river.")
add("render.river.gap_px", 5.0, "px at 2048 px output", A,
    "Gap a little over half the dash, so the broken line still reads as one course at a glance.")
