"""Ledger block for terrain.py (owned by helper A).

Every hand-set number used by land/terrain.py lives here. Names start with "terrain.".
Unit conversions (1000 m per km, 111,195 m per degree of latitude on a 6,371 km sphere) and array
indices are not listed. Ranges are stored as (low, high) tuples and are drawn uniformly unless the
entry says otherwise; the draw shape itself is listed as an ASSUMPTION where it matters.
"""
from land.ledger import add

_CM95 = ("Christensen & Mooney 1995, JGR 100(B6):9761-9788, text p.9765 and Table 3, "
         "https://escweb.wr.usgs.gov/share/mooney/1995_Seismic%20Velocity%20Structure%20Composition%20of%20the%20Continental%20Crust.pdf")
_MB02 = ("Montgomery & Brandon 2002, EPSL 201:481-489, p.486 (mean local relief in a 10-km-diameter circle), "
         "https://repository.geologyscience.ru/bitstream/handle/123456789/28097/Mont_02.pdf?sequence=1")
_MORAP = ("Hammond-style land-surface classes as modified by MoRAP and applied by USGS SIM 3085 "
          "(gently sloping = >50% of 1 km2 under 8% slope; relief classes 0-15, 15-30, 30-90, 90-150, 150-400, >400 m), "
          "https://pubs.usgs.gov/sim/3085/downloads/SIM3085.pdf")
_GROSSE = ("Grosse et al. 2014, 'A global database of composite volcano morphometry', Bull. Volcanol. 76:784, "
           "759 edifices from SRTM, https://ri.conicet.gov.ar/handle/11336/7280")
_R4 = "research2/R4-ice-and-climate.md (project research pass 2), which cites the primary source named here"

# ---------------------------------------------------------------- tectonic setting frequencies
add("terrain.share_shield_and_platform", 0.69, "fraction of continental area", "SOURCED",
    _CM95 + ": 'We estimate the following proportions of continental crust by area: 69% shield and platform; "
    "15% old and young orogens; 9% extended crust; 6% magmatic arc; 1% rift.'")
add("terrain.share_orogen", 0.15, "fraction of continental area", "SOURCED", _CM95)
add("terrain.share_extended", 0.09, "fraction of continental area", "SOURCED", _CM95)
add("terrain.share_arc", 0.06, "fraction of continental area", "SOURCED", _CM95)
add("terrain.share_rift", 0.01, "fraction of continental area", "SOURCED", _CM95)
add("terrain.surface_crystalline_pct", 19.5, "% of land surface", "SOURCED",
    "metamorphic 13.9 + plutonic 5.6 % of exposed rock (sedimentary 68.1, volcanic 12.3); Wilkinson et al. 2001, "
    "https://gsa.confex.com/gsa/2001AM/webprogram/Paper21256.html (as tabled in designs/30-seeded-geology.md)")
add("terrain.surface_sedimentary_pct", 68.1, "% of land surface", "SOURCED", "Wilkinson et al. 2001, as above")
add("terrain.shield_fraction_of_craton", 0.223, "fraction", "ESTIMATE",
    "share of stable crust with crystalline basement at the surface (a shield) rather than under sedimentary cover "
    "(a platform): 19.5 / (19.5 + 68.1) = 0.223. So shield 0.69 x 0.223 = 15.4% and platform 53.6% of land.")
add("terrain.provinces_mean", 2.49, "provinces per 220 km window", "ESTIMATE",
    "Mean number of geologic provinces a 220 x 220 km window crosses. USGS defines 937 geologic provinces covering "
    "the world's land and adjoining waters to 2,000 m depth (Klett, Ahlbrandt, Schmoker & Dolton 1997, USGS OFR "
    "97-463, https://pubs.usgs.gov/of/1997/ofr-97-463/index.html). Area covered: land about 149 M km2 plus shelf and "
    "upper slope about 40 M km2 (ESTIMATE) = about 190 M km2, so mean province area A = 190e6 / 937 = about 200,000 "
    "km2. Miles' formula for the mean number of cells of a stationary random tessellation hit by a convex window "
    "(Miles 1970; Stoyan, Kendall & Mecke, Stochastic Geometry): N = 1 + L_w x L_c / (2 pi A) + A_w / A, with window "
    "perimeter L_w = 880 km, window area A_w = 48,400 km2 and cell perimeter L_c = 4 sqrt(A) = 1,789 km (Poisson-"
    "Voronoi mean): N = 1 + 1.25 + 0.24 = 2.49. The count per world is drawn as 1 + Poisson(N - 1) (ASSUMPTION on "
    "the shape of the spread around that mean).")
add("terrain.provinces_max", 4, "provinces", "ASSUMPTION",
    "cap on regions per world (keeps the blend and texture cost bounded; P(more than 4) with mean 2.49 is about 6%).")
add("terrain.neighbour_rules", {
    "shield": ("platform", "rift"),
    "platform": ("orogen", "shield", "rift"),
    "orogen": ("platform", "shield"),
    "volcanic": ("orogen", "platform"),
    "rift": ("shield", "platform", "volcanic"),
}, "class names", "ASSUMPTION",
    "which provinces border which: fold belts face a foreland basin (platform) or craton; rifts cut cratons and "
    "platforms and can carry volcanism; arcs sit beside orogens and basins. Textbook plate-tectonic geography; "
    "the neighbour is then drawn in proportion to its global share above.")
add("terrain.front_width_m", 15000.0, "m", "ASSUMPTION",
    "width of the blend between two provinces (e.g. a mountain front). Not sourced; mountain fronts rise over "
    "a few tens of km in real belts.")
add("terrain.front_warp_m", 12000.0, "m", "ASSUMPTION",
    "amplitude of the low-frequency bend of the province boundary so it is not a ruler line.")
add("terrain.front_width_factor", (1.0, 2.0), "x province transition width", "ASSUMPTION",
    "Spatially varying transition breadth around the existing 15 km province blend; a procedural "
    "stand-in for varying geological contacts, not a measured universal range.")
add("terrain.fault_local_bend_spacing_frac", 0.2, "x minimum range spacing", "ASSUMPTION",
    "Maximum independent lateral bend about a fault's broad regional curve. Less than half the "
    "minimum spacing keeps neighbouring traces ordered; no displacement or sinuosity target is fitted.")
add("terrain.fault_curve_sampling", 8, "samples per shortest fault segment", "ASSUMPTION",
    "Numerical resolution of the smooth trace table, not a physical length or geological observation.")
add("terrain.fault_curve_rule", "ordered curved traces with variable spacing and fan", "rule", "ASSUMPTION",
    "Geometric approximation to non-planar segmented fault systems; see Manighetti et al. 2015, "
    "https://doi.org/10.1002/2014GC005691. Physical spacing and segment lengths use existing sourced "
    "ranges. Smooth bends use the existing assumed angle bound. Curvature and fan distribution are "
    "not measured. Sinuosity is reported, never used to tune erosion or draw a desired result.")

# ---------------------------------------------------------------- elevation from the setting
add("terrain.crust_craton_km", 41.5, "km", "SOURCED", _CM95 + ", Table 3: shields and platforms 41.5 +/- 5.8 km")
add("terrain.crust_orogen_km", (46.3, 9.5), "km (mean, s.d.)", "SOURCED", _CM95 + ", Table 3: orogens 46.3 +/- 9.5 km")
add("terrain.crust_orogen_max_km", 72.0, "km", "SOURCED", _CM95 + ": 'Orogens show ... from about 30 km to 72 km'")
add("terrain.rho_crust", 2800.0, "kg/m3", "SOURCED",
    "standard continental crust density used in Airy isostasy, Turcotte & Schubert, Geodynamics (2nd ed.) ch.2; "
    "course notes https://topex.ucsd.edu/geodynamics/")
add("terrain.rho_mantle", 3300.0, "kg/m3", "SOURCED", "standard upper-mantle density, Turcotte & Schubert, as above")
add("terrain.rho_ice", 917.0, "kg/m3", "SOURCED", "density of glacier ice, Cuffey & Paterson, The Physics of Glaciers (4th ed.)")
add("terrain.airy_factor", 0.1515, "m elevation per m extra crust", "ESTIMATE",
    "Airy isostasy: (rho_mantle - rho_crust) / rho_mantle = (3300 - 2800) / 3300 = 0.1515. Used only for fold "
    "belts; it fails for hot extended crust and arcs, so those use their own entries.")
add("terrain.craton_base_m", (150.0, 600.0), "m above sea level", "ASSUMPTION",
    "general height of stable low-relief continental interiors at the map's downhill edge (the regional tilt "
    "rises from there; modern datum); typical of shields and platforms worldwide, but no global table of craton "
    "elevations was read (Wikipedia 'Craton' gives none).")
add("terrain.arc_base_m", (500.0, 1500.0), "m above sea level", "ASSUMPTION",
    "volcanic arcs stand high because of hot mantle, not thick crust (arc crust is thinner, 38.7 km, CM95), "
    "so Airy cannot be used; range not sourced.")
add("terrain.relief_window_m", 8862.0, "m (square side)", "ESTIMATE",
    "square with the same area as Montgomery & Brandon's 10-km-diameter circle: sqrt(pi x 5000^2) = 8862 m")
add("terrain.relief_active_orogen_m", (1000.0, 2000.0), "m (mean local relief, 10 km window)", "SOURCED",
    _MB02 + ": 'tectonically active mountain belts having mean local relief of 1000-2000 m'; '<2% of land has Rz>1500 m'")
add("terrain.relief_old_orogen_m", (400.0, 1000.0), "m", "ESTIMATE",
    "old (inactive) fold belts: above the MoRAP 'high mountains' threshold of 400 m and below the active-belt "
    "minimum of 1000 m (MB02). Bounds sourced, the old-belt placement between them is the estimate.")
add("terrain.p_orogen_active", 0.5, "probability", "ASSUMPTION",
    "CM95 lumps 'old and young orogens' at 15% with no split given.")
add("terrain.relief_shield_m", (30.0, 150.0), "m", "ASSUMPTION",
    "shields: MoRAP irregular plains to breaks (30-150 m) in a 10 km window; scoured cratons are low relief, "
    "class choice not sourced per province.")
add("terrain.relief_platform_m", (15.0, 90.0), "m", "ASSUMPTION",
    "MoRAP smooth to irregular plains (15-90 m). Kept for rift-floor fill only; sedimentary platforms now use "
    "terrain.relief_platform_lognormal (measured).")
add("terrain.relief_platform_lognormal", (4.41, 0.71, 38.5, 251.0), "ln m (mean, s.d.), clip min, clip max m", "ESTIMATE",
    "mean local relief (8.9 km window) measured for this build on six ~160 km windows of sedimentary platform "
    "and plain in the AWS/Mapzen Terrain Tiles (terrarium z9 resampled to 256 m; https://registry.opendata.aws/terrain-tiles/): "
    "cuesta-basin type 150.8, high-plains type 59.5, platform-upland type 77.2, glaciated-plain type 46.9, "
    "tropical-platform type 251.4, arid-platform type 38.5 m. ln values mean 4.41, s.d. 0.71; draws clipped to the "
    "measured min-max. Stand-ins for the KIND of land, no window is copied.")
add("terrain.relief_volcanic_m", (90.0, 400.0), "m", "ASSUMPTION",
    "lava plateau between the cones: MoRAP breaks to low mountains; not sourced. Cones are added on top.")
add("terrain.relief_hammond_mountain_m", 400.0, "m", "SOURCED", _MORAP + " (high mountains > 400 m local relief)")
add("terrain.gentle_slope", 0.08, "m/m", "SOURCED", _MORAP + " (gently sloping = slope under 8%)")
add("terrain.topo_beta_profile", 2.0, "power-spectrum exponent of a 1-D profile", "SOURCED",
    "S(k) ~ k^-2 for topographic profiles at scales below 10,000 km (Turcotte 1987/1992; Huang & Turcotte 1989; "
    "Matsushita & Ouchi 1989 H~0.55), summarised by Pelletier 1997, https://arxiv.org/pdf/physics/9705033")
add("terrain.topo_beta_surface", 3.0, "radial power-spectrum exponent of a 2-D surface", "ESTIMATE",
    "for an isotropic self-affine surface the 2-D radial spectrum falls one power faster than a profile: 2 + 1 = 3 "
    "(Hurst exponent H = (beta_profile - 1)/2 = 0.5, fractal dimension 2.5, matching Turcotte's 'close to 2.5')")
add("terrain.rollover_wavelength_m", 2000.0, "m", "ESTIMATE",
    "below about this wavelength real landscapes are smoother than a self-affine fractal (hillslopes are smooth "
    "below the valley spacing; Perron, Kirchner & Dietrich 2008 JGR 113:F04003 and Perron et al. 2009 Nature "
    "460:502, valley spacing 30-321 m at five sites). Measured for this build on four ~80 km windows of the "
    "AWS/Mapzen Terrain Tiles (SRTM-based, z10, ~105 m; https://registry.opendata.aws/terrain-tiles/): radial "
    "2-D slope about -3 at 4-40 km, steepening to -4 to -5 at 1-2 km in mountains (Alps-type, Rockies-type, "
    "Appalachian-type) and plains. Part of the steepening near 200 m is DEM smoothing.")
add("terrain.topo_beta_short", 4.5, "radial 2-D spectral exponent below the rollover", "ESTIMATE",
    "from the same measurement: local slopes -3.9 to -4.8 between 2 km and 0.5 km wavelength")
add("terrain.strike_anisotropy", 2.5, "ratio", "ASSUMPTION",
    "fold belts are made of ridges and valleys parallel to the belt; their along-strike length is taken as 2.5x "
    "the across-strike spacing. Shape only, not sourced.")
add("terrain.ridge_wavelength_m", (8000.0, 40000.0), "m", "ASSUMPTION",
    "band of the ridged 'fold-belt' texture (ridge spacing); typical range spacing in fold belts, not sourced.")
add("terrain.warp_m", 3000.0, "m", "ASSUMPTION",
    "domain-warp amplitude that bends noise contours so the land is not statistically Gaussian (real terrain "
    "is not). A texture choice, not a physical quantity.")
add("terrain.stream_power_theta", 0.45, "m/n", "SOURCED",
    "concavity index; m/n 'frequently assumed to be 0.5' with n = 1, reference value 0.45 in Mudd et al. 2018, "
    "Earth Surf. Dynam. 6:505, https://esurf.copernicus.org/articles/6/505/2018/esurf-6-505-2018.pdf")
add("terrain.stream_power_n", 1.0, "-", "SOURCED", "slope exponent n = 1, Mudd et al. 2018 (as above)")
add("terrain.erosion_cell_m", 256.0, "m", "ASSUMPTION",
    "grid on which local relief is measured and matched to its targets (2 x 128 m); cost vs detail.")
add("terrain.valley_cell_m", 128.0, "m", "ASSUMPTION",
    "grid size for the river-cutting pass (the map cell): small valleys a few hundred metres apart need the full "
    "grid; cost vs detail.")
add("terrain.incision_ref_area_km2", 100.0, "km2", "ASSUMPTION",
    "rivers draining at least this area are cut to the full valley depth (see valley_depth_frac); smaller "
    "streams shallower as (A / A_ref)^theta")
add("terrain.ss_pad", 0.12, "fraction of map width", "ASSUMPTION",
    "the mountain steady-state run uses a margin this wide on each side so the map edges are not forced to be the "
    "lowest ground (real rivers leave a map window only at a few points)")
add("terrain.ss_steps", 150, "iterations", "ASSUMPTION", "uplift-erosion steps toward steady state; cost vs convergence")
add("terrain.ss_fill_every", 2, "iterations", "ASSUMPTION", "lakes are re-filled and the flow order rebuilt every this many steps; cost")
add("terrain.ss_ref_area_frac", 0.01, "fraction of the run's area", "ASSUMPTION",
    "drainage area used to put the mountain run's erodibility into model units (numerical scale only)")
add("terrain.ss_k_factor", 20.0, "-", "ASSUMPTION",
    "erodibility in model units. Steady-state shape (S ~ U A^-theta) does not depend on it, only how fast the run "
    "converges; relief is set afterwards from the sourced targets.")
add("terrain.ss_uplift_contrast", 0.5, "ln units", "ASSUMPTION",
    "spread of rock-uplift rate across a mountain province (U = exp(c x pattern)); sets how distinct ranges and "
    "basins are; not sourced")
add("terrain.ss_diffusion", 0.1, "per step (grid units)", "ASSUMPTION",
    "hillslope creep relative to river cutting (D/K sets valley spacing, Perron et al. 2009); not sourced at this grid")
add("terrain.ss_jitter", 0.5, "-", "ASSUMPTION",
    "random spread on candidate flow directions to stop the 8 grid directions showing as straight channels; numerical")
add("terrain.erosion_maturity", 0.8, "fraction of local relief", "ASSUMPTION",
    "depth of a fully developed river valley as a share of the province's local relief. On the plains reference "
    "window (AWS Terrain Tiles, prairie-type) the river valleys make most of the 49 m local relief; not sourced "
    "as a rule.")

# ---------------------------------------------------------------- rifts and extended crust
add("terrain.rift_width_m", (35000.0, 70000.0), "m", "SOURCED",
    "Rhine graben 35-45 km wide (Weissel & Karner 1989, JGR 94:13919, "
    "https://topex.ucsd.edu/pub/class/geodynamics/HW7_papers/H_rift_wessel_karner.pdf); western East African rift "
    "basins 40-70 km wide (Ebinger 1989, GSA Bull. 101:885, https://cichlidae.com/reference.php?id=7417)")
add("terrain.rift_segment_m", 100000.0, "m", "SOURCED", "~100-km-long en echelon border-fault segments, Ebinger 1989 (as above)")
add("terrain.rift_shoulder_width_m", 70000.0, "m", "SOURCED",
    "'Rift shoulders are typically about 70 km wide', https://en.wikipedia.org/wiki/Rift (secondary)")
add("terrain.rift_shoulder_relief_m", (500.0, 2000.0), "m", "ASSUMPTION",
    "height of rift flanks above the rift floor; flexural uplift of flanks is real (Weissel & Karner 1989) but no "
    "global height range was read.")
add("terrain.fault_scarp_width_m", 2000.0, "m", "ASSUMPTION", "horizontal width of a border-fault escarpment at map scale")
_WATERLOO = ("Basin-and-Range: high ranges spaced 25 to 35 km crest to crest, the low basins between them 10 to 20 km "
             "wide (summary of Stewart 1978-style descriptions), University of Waterloo 'Wat on Earth', "
             "https://uwaterloo.ca/wat-on-earth/news/tripping-through-basin-and-range-country-southwestern-united")
add("terrain.basin_range_spacing_m", (25000.0, 35000.0), "m", "SOURCED", _WATERLOO)
add("terrain.basin_floor_width_m", (10000.0, 20000.0), "m", "SOURCED",
    _WATERLOO + ". Used as the width of the flat sediment-filled floor of each half-graben.")
add("terrain.fault_dmax_over_length", 0.03, "m/m", "SOURCED",
    "normal-fault maximum displacement vs length, D = 0.03 L^1.06 for 346 faults (Schlische et al. 1996), "
    "as quoted with D = 0.03 L^0.92 for 4,035 faults by Lathrop et al. 2022, Front. Earth Sci. 10:907543, "
    "https://frontiersin.org/articles/10.3389/feart.2022.907543/full. Taken as linear: range length = throw / 0.03.")
add("terrain.fault_segment_m", (9000.0, 14000.0), "m", "SOURCED",
    "segment length along a large normal-fault mountain front: seven segments 'about 9 to 14 km long', Aksehir "
    "fault, SW Turkey (tectonic geomorphology study, METU), https://avesis.metu.edu.tr/yayin/"
    "ad53eb2a-9797-4943-9457-37f76e55720d/tectonic-geomorphology-of-a-large-normal-fault-aksehir-fault-sw-turkey. "
    "(Jackson & White 1989 report similar 10-25 km segments; not re-read.)")
add("terrain.range_front_slope_deg", (6.0, 22.0), "degrees", "SOURCED",
    "slope of range-front triangular facets, 'facet slopes range from 6 to 22 degrees', Aksehir fault (as above). "
    "Drawn once per fault: the steep end is a young, active front, the gentle end an old, worn one.")
add("terrain.relay_aspect_ratio", 4.2, "overlap / separation", "SOURCED",
    "relay-zone overlap-to-separation ratio, global mean 4.2 over nearly 8 orders of magnitude (R^2 = 0.98), Long & "
    "Imber 2011 as summarised in 'Geological controls on fault relay zone scaling', Geospatial Research, "
    "https://geospatial-research.com/research-archive/article/geological-controls-on-fault-relay-zone-scaling/")
add("terrain.relay_overlap_frac", (0.1, 0.3), "of segment length", "ASSUMPTION",
    "overlap of two segment tips at an open relay as a share of segment length; relays are small next to the "
    "segments they join (Soliva & Benedicto 2004; Fossen & Rotevatn 2016, not re-read). With 9-14 km segments this "
    "gives 0.9-4.2 km overlap and 0.2-1.0 km separation.")
add("terrain.relay_breached_share", 0.5, "fraction of segment boundaries", "ASSUMPTION",
    "share of segment boundaries that are hard-linked (relay breached, fault continuous with no step). Mature "
    "faults with km-scale throw are mostly linked (Fossen & Rotevatn 2016), but no measured share was read.")
add("terrain.fault_throw_profile", "sin^2 / cos^2 halves", "shape", "ASSUMPTION",
    "throw along a range is greatest mid-length and falls smoothly (zero slope at peak and junction) to the "
    "junction with the next range on the same fault; the sin^2 half-profiles are assumed, not fitted to a dataset.")
add("terrain.linked_fault_min_throw_frac", (0.3, 0.7), "of the smaller neighbouring range's peak throw", "ASSUMPTION",
    "displacement minimum where two linked fault segments meet. Linked normal faults show throw lows, not zeros, "
    "at former tips (Peacock & Sanderson 1991, J. Struct. Geol. 13, 721-733; Cartwright, Trudgill & Mansfield 1995, "
    "J. Struct. Geol. 17, 1319-1326, https://doi.org/10.1016/0191-8141(95)00033-A); the depth of the low depends "
    "on how far linkage has gone. No measured distribution was read, so a wide middle range is assumed.")
add("terrain.scarp_kappa_m2_ka", 1.1, "m^2/ka", "SOURCED",
    "fault-scarp / shoreline-scarp diffusivity, Lake Bonneville shoreline scarps kappa = 1.1 m^2/ka; 'kappa = 1 "
    "may be generally applicable' to semiarid alluvial scarps; Hanks, Bucknam, Lajoie & Wallace 1984, JGR 89:5771, "
    "https://www.usgs.gov/publications/modification-wave-cut-and-faulting-controlled-landforms. Rounds the "
    "range-front profile over the start-era age (sqrt(kappa t) is about 4 m at 12 ka, so at a 128 m cell the "
    "shape of a front comes from its facet slope, not from post-glacial scarp decay).")
add("terrain.basin_range_relief_m", (500.0, 1500.0), "m", "ASSUMPTION", "range-to-basin relief in extended crust; not sourced")

# ---------------------------------------------------------------- volcanoes
add("terrain.volcano_height_m", (100.0, 1020.0, 3100.0), "m (min, median, max)", "SOURCED",
    _GROSSE + ": heights 0.1-3.10 km, median 1.02 km")
add("terrain.volcano_height_sigma", 0.45, "ln units", "ESTIMATE",
    "log-normal spread so the sourced min-max sits about 2.5 s.d. from the median: ln(3100/1020)/2.5 = 0.44")
add("terrain.volcano_hw_ratio", (0.01, 0.12, 0.30), "height / basal width (min, mean, max)", "SOURCED",
    _GROSSE + ": H/WB mean and median 0.12, range 0.01-0.30")
add("terrain.volcano_hw_sd", 0.05, "-", "ASSUMPTION", "spread of H/WB; Grosse shows a 'flat and symmetric' distribution, s.d. not read")
add("terrain.volcano_basal_width_m", (2000.0, 34000.0), "m", "SOURCED", _GROSSE + ": basal widths 2-34 km")
add("terrain.volcano_summit_ratio", 0.19, "summit width / basal width", "SOURCED", _GROSSE + ": median 0.19")
add("terrain.volcano_flank_exponent", 1.6, "-", "ASSUMPTION",
    "concave-up flank profile h ~ (1 - r/R)^p; composite cones have concave flanks, exponent not sourced.")
add("terrain.volcano_gully_spacing_m", (300.0, 800.0), "m", "ASSUMPTION",
    "spacing of radial ravines around a cone's mid-flank; not sourced")
add("terrain.volcano_gully_depth_frac", 0.06, "fraction of cone height", "ASSUMPTION",
    "depth of those ravines at mid-flank as a share of cone height; not sourced")
add("terrain.arc_spacing_m", (50000.0, 70000.0), "m", "SOURCED",
    "arc volcanoes 'spaced roughly 70 km apart' (Cook Inlet) and 'about 50 km' (Alaska Peninsula), B.D. Marsh via "
    "https://www.gi.alaska.edu/alaska-science-forum/volcano-spacing (secondary)")

# ---------------------------------------------------------------- sea and coast
add("terrain.p_coast", 0.175, "probability", "SOURCED",
    "share of land lying within 155 km (the 220 km map's half-diagonal) of the sea, computed from the Ray & Adams "
    "2001 LGM land map (https://ua.unige.ch/lgmvegetation/shapezip/world_cut.shp.zip) at 0.1 deg: 17.5% (13.0% "
    "within 110 km). The map centre is a random land point, so this is the chance a coastline lies within reach.")
add("terrain.coast_reach_m", 155000.0, "m", "ESTIMATE",
    "distance band used with p_coast. Given a coast within 155 km, the centre-to-coast distance is drawn uniformly "
    "over 0-155 km: land area within d of the coast grows ~linearly with d (13.0%/110 km = 0.118 per 100 km vs "
    "17.5%/155 km = 0.113 per 100 km). The map centre is always land; a far coast may miss the map entirely. "
    "The same rule holds at any map size (a small map sees the sea rarely, as on Earth).")
add("terrain.coast_stat_era", "LGM", "-", "ASSUMPTION",
    "the coast-distance statistic comes from the LGM land map (sea ~128 m lower); it is used unchanged for the "
    "12 ka shoreline, i.e. continental shape, not the exact shoreline, sets how much land lies near a coast.")
add("terrain.sea_level_table", ([0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12, 13, 14, 15, 16, 17, 18, 19, 20, 21, 22],
    [0.0, -0.9, -4.5, -4.1, -5.4, -8.5, -12.5, -14.6, -17.6, -24.3, -33.1, -44.3, -59.5, -74.8, -85.1, -95.1,
     -106.5, -115.8, -121.5, -125.2, -126.0, -128.5, -134.3]), "(ka, m relative to present)", "SOURCED",
    "global sea level stack, Spratt & Lisiecki 2016, Clim. Past 12:1079, shortPC1 column, "
    "https://www.ncei.noaa.gov/pub/data/paleo/contributions_by_author/spratt2016/spratt2016.txt; re-zeroed to the "
    "stack's own 0 ka value (+8.49 m), ESTIMATE step. 12 ka = -59.5 m, consistent with ~-60 m in Lambeck et al. 2014 "
    "PNAS 111:15296. Province heights in this ledger are modern-datum values, so land stands this much higher "
    "above the start-era sea.")
add("terrain.shelf_slope", 0.0017, "m/m", "ASSUMPTION",
    "seaward slope of the drowned land beyond the coast, ~0.1 degree, the usual textbook continental-shelf gradient; not re-read.")
add("terrain.coastal_plain_m", 25000.0, "m", "ASSUMPTION", "width over which land falls to sea level toward a coast; not sourced")

# ---------------------------------------------------------------- ice sheets vs latitude
_BANDS = [-59, -57, -55, -53, -51, -49, -47, -45, -43, -41, -39, -37, -35, -33, -31, -29, -27, -25, -23, -21, -19,
          -17, -15, -13, -11, -9, -7, -5, -3, -1, 1, 3, 5, 7, 9, 11, 13, 15, 17, 19, 21, 23, 25, 27, 29, 31, 33, 35,
          37, 39, 41, 43, 45, 47, 49, 51, 53, 55, 57, 59, 61, 63, 65, 67, 69, 71, 73, 75, 77, 79, 81, 83]
_FLGM = [0.0, 0.0, 0.582, 0.548, 0.244, 0.36, 0.312, 0.182, 0.011] + [0.0] * 40 + [
    0.003, 0.087, 0.135, 0.181, 0.259, 0.314, 0.328, 0.414, 0.465, 0.452, 0.442, 0.457, 0.561, 0.605, 0.616, 0.627,
    0.553, 0.494, 0.484, 0.529, 0.689, 0.715, 0.685]
_F12 = [0.0] * 51 + [0.023, 0.058, 0.13, 0.193, 0.232, 0.276, 0.298, 0.304, 0.3, 0.31, 0.267, 0.378, 0.481, 0.401,
                     0.294, 0.316, 0.286, 0.241, 0.323, 0.188, 0.0]
add("terrain.ice_band_lat", _BANDS, "deg (2-degree band centres)", "ESTIMATE", "band centres for the two rows below")
add("terrain.ice_frac_lgm", _FLGM, "fraction of land under an ice sheet", "ESTIMATE",
    "computed by rasterising the Ray & Adams 2001 LGM map (https://ua.unige.ch/lgmvegetation/shapezip/world_cut.shp.zip, "
    "class 26) at 0.1 deg: ice-sheet polygons >= 0.1 M km2 (Laurentide-Cordilleran 13.86, Eurasian 7.69, Greenland "
    "2.23, Patagonian 0.41, British-Irish 0.38, Iceland 0.15 M km2) over all land incl. exposed shelf, per 2-deg band. "
    "Mountain ice fields (Alps etc.) excluded: the snowline rule makes those. A rule over latitude, not a place map.")
add("terrain.ice_frac_12ka", _F12, "fraction of land under an ice sheet", "ESTIMATE",
    "the LGM ice above shrunk by a uniform inward margin retreat (218 km) until total area fell to the Dalton 2020 "
    "ratio 12 ka / LGM = 10.68 / 18.37 = 0.581 (North American complex, Table 1, via " + _R4 + "). Applying the "
    "same ratio to the Eurasian, Patagonian and British-Irish sheets is an ASSUMPTION (Hughes et al. 2016 DATED-1 "
    "areas at 12 ka were not obtained).")
add("terrain.dalton_area_mkm2", (18.37, 10.68), "M km2 (LGM 21.7 ka, 12.0 ka)", "SOURCED",
    "Dalton et al. 2020, QSR 234:106223, Table 1: 18.37 at 21.7 ka; 12.0 ka interpolated between 11.02 (12.1 ka) and "
    "9.99 (11.8 ka) = 10.68 (ESTIMATE step); https://www.glyfac.buffalo.edu/Faculty/briner/buf/pubs/Dalton_et_al_2020_w_maps.pdf")
add("terrain.antarctic_lat", -60.0, "deg", "ASSUMPTION",
    "land poleward of 60 S is Antarctica, ice-covered at LGM and 12 ka; treated as ice fraction 1.0 (outside the "
    "Ray & Adams map). Near-total ice cover of Antarctica is common knowledge, not re-read.")
add("terrain.deglaciation_onset_ka", 19.5, "ka", "SOURCED",
    "'The onset of Northern Hemisphere deglaciation 19 to 20 ka', Clark et al. 2009, Science 325:710, "
    "https://pubs.usgs.gov/publication/70036965 (mid-point)")
add("terrain.retreat_ba_m_per_yr", 360.0, "m/yr", "SOURCED",
    "Bolling-Allerod retreat 340-380 m/yr (mid 360), Norris et al. 2020, Geology, via " + _R4)
add("terrain.retreat_yd_m_per_yr", 160.0, "m/yr", "SOURCED",
    "Younger Dryas retreat 160 m/yr or less, Norris et al. 2020, via " + _R4)
add("terrain.ba_window_ka", (14.9, 12.9), "ka", "SOURCED", "Bolling-Allerod 14.9 to 12.9 ka, then Younger Dryas from 12.9 ka; " + _R4)
add("terrain.retreat_early_m_per_yr", 160.0, "m/yr", "ASSUMPTION",
    "retreat before the Bolling-Allerod (19.5-14.9 ka) is not in R4; taken equal to the slow Younger Dryas rate.")
add("terrain.margin_tilt_deg", 45.0, "deg (max)", "ASSUMPTION",
    "the ice margin runs roughly east-west but sheets have lobate, oblique margins; tilt drawn within +/- this.")
add("terrain.lobe_amplitude_m", 20000.0, "m", "ASSUMPTION", "amplitude of ice-margin lobes (s.d.); real lobes are tens of km, not sourced")
add("terrain.lobe_wavelength_m", 120000.0, "m", "ASSUMPTION", "shortest wavelength of margin lobes; not sourced")
add("terrain.lobe_topo_steer", 20.0, "m of margin shift per m of relief", "ASSUMPTION",
    "ice runs further down lowlands and stops early against highs (regional relief smoothed over a quarter "
    "lobe wavelength); strength not sourced")
add("terrain.nye_lambda_m", (8.0, 15.0), "m (lambda = 2 tau0 / (rho g))", "SOURCED",
    "perfectly plastic ice-sheet profile h = sqrt(lambda x) (Nye 1952); 'typical values for lambda are 8-15' (Weertman), "
    "https://personal.ems.psu.edu/~dmb53/DaveSTELLA/Glaciers/Ice%20Sheet%20Model.pdf")
add("terrain.rebound_tau_yr", 4400.0, "yr", "SOURCED",
    "post-glacial rebound relaxation time 4400 yr (Angerman River, Turcotte & Schubert fig. 6.16), "
    "https://topex.ucsd.edu/geodynamics/PGR_sea_level.pdf")
add("terrain.flexural_rigidity_nm", 1e25, "N m", "SOURCED",
    "lithosphere flexural rigidity used in the ELRA bedrock model, Le Meur & Huybrechts 1996, Ann. Glaciol. 23:309, "
    "https://doi.org/10.3189/S0260305500013586 (standard value, not re-read)")
add("terrain.flexural_length_m", 132600.0, "m", "ESTIMATE",
    "radius of relative stiffness L = (D / (rho_mantle g))^(1/4) = (1e25 / (3300 x 9.81))^0.25 = 132.6 km; the plate's "
    "spreading of the load is approximated by a Gaussian of this s.d. (shape ASSUMPTION; the true kernel is a Kelvin function)")
add("terrain.history_steps", 32, "time steps 19.5 to 12 ka", "ASSUMPTION", "cost vs resolution of the ice-retreat history (~234 yr steps)")
add("terrain.ice_surface_smooth_m", 20000.0, "m", "ASSUMPTION",
    "an ice sheet's surface ignores bed bumps narrower than many ice thicknesses; the bed is smoothed over this "
    "scale before the Nye profile is added. Not sourced.")
add("terrain.history_cell_m", 512.0, "m", "ASSUMPTION", "grid for ice history, rebound and glacial-lake ponding (4 x 128 m); cost")

# ---------------------------------------------------------------- remnant ice sheet shaped by the bed
_NYE = ("perfectly plastic ice-sheet profile h = sqrt(lambda x) from the margin: Nye 1952, J. Glaciol. 2(12):82-93 "
        "'The mechanics of glacier flow' https://doi.org/10.3189/S0022143000033967; Vialov 1958, IAHS Publ. 47:266-275 "
        "(the viscous version with the same parabolic form); Cuffey & Paterson 2010, The Physics of Glaciers 4th ed., "
        "ch. 8.5 (ice-sheet profiles)")
add("terrain.ice_profile_rule", "margin_nye", "-", "SOURCED",
    "the remnant ice surface is the margin profile S = regional bed + sqrt(lambda x d) measured from the ice front, "
    "and ice exists only where S is above the bed, so hills near the margin stand out as nunataks and ice lingers "
    "in valleys and basins (thickness = S - bed). " + _NYE + ". Deglacial margins of the Laurentide sheet were lobate, "
    "with lobes down lowlands and ice-free uplands and nunataks between them: Dalton et al. 2020, QSR 234:106223 "
    "(12 ka margin maps, https://doi.org/10.1016/j.quascirev.2020.106223); Margold, Stokes & Clark 2015, "
    "Earth-Sci. Rev. 143:117-146 (ice streams fed lobes along topographic troughs, https://doi.org/10.1016/j.earscirev.2015.01.011).")
add("terrain.lobe_advance_rule", "delta_squared_over_lambda", "m", "ESTIMATE",
    "how far the ice front moves beyond (or short of) the regional margin line where the regional bed lies delta m "
    "below (above) the lowland level the margin rests on: with the Nye profile the surface regains the margin level "
    "after sqrt(lambda a) = delta, so a = delta^2 / lambda (a 200 m deep lowland with lambda 12 m pushes the front "
    "3.3 km forward; a 200 m upland holds it 3.3 km back). Derived from the sourced profile, not read.")
add("terrain.margin_band_m", 30000.0, "m", "ESTIMATE",
    "half-width of the band around the regional margin line over which the lowland level the ice rests on is read: "
    "a quarter of the shortest lobe wavelength (120 km / 4), the same scale used to steer the lobes.")
add("terrain.margin_floor_window_m", 60000.0, "m", "ESTIMATE",
    "window over which the lowland floor level (the local minimum of the regional bed) is read along the margin band: "
    "half the shortest lobe wavelength, so one lobe reads one floor level.")
add("terrain.glacier_thickness_cap", "perfect_plastic", "-", "SOURCED",
    "a glacier body can be no thicker than the perfectly plastic profile sqrt(lambda x distance from its edge) "
    "allows (yield stress tau0 = lambda rho g / 2 = 54 kPa at lambda 12 m, inside the usual 50-150 kPa; Cuffey & "
    "Paterson 2010 ch. 8). The Bahr volume-area law stays for small valley glaciers; this cap stops it giving "
    "ice-cap-sized bodies (10^4 km2) a thickness of several km, which the valley-glacier exponent 1.375 does.")

# ---------------------------------------------------------------- end-moraine ridges and clustered kettles
_MORAN = ("Moran, Clayton, Hooke, Fenton & Andriashek 1980, 'Glacier-bed landforms of the prairie region of North America', "
          "J. Glaciol. 25(93):457-476, Table 1 and text, "
          "https://www.cambridge.org/core/services/aop-cambridge-core/content/view/2037C2F2BAD8F3622D24D6DCC65F34CF/S0022143000015306a.pdf/glacier-bed-landforms-of-the-prairie-region-of-north-america.pdf")
_EPA = ("US EPA, 'Condition, values and loss of natural functions of prairie wetlands of the north-central United States' "
        "(citing Smith et al. 1964; Stewart & Kantrud 1973), "
        "https://19january2021snapshot.epa.gov/wetlands/condition-values-and-loss-natural-functions-prairie-wetlands-north-central-united-states_.html")
_BASU = ("Basu et al., 'Prairie potholes: size distributions and hydrologic connectivity' (INTECOL 2012 slides, LiDAR depression "
         "counts on five Des Moines Lobe watersheds), https://conference.ifas.ufl.edu/INTECOL/presentations/076/1140%20N.Basu.pdf")
add("terrain.moraine_ridge_belt_m", (2000.0, 5000.0), "m (uniform draw)", "SOURCED",
    _MORAN + ": thrust (end-moraine) belts '2-3 km wide' at an advance limit and 'a 3-5 km wide zone of thrust terrain' near Calgary")
add("terrain.moraine_ridge_height_m", (6.0, 30.0), "m (uniform draw)", "SOURCED",
    _MORAN + ": composite thrust ridges 'height 6-15 m' and '< 150 m wide, 30 m high' (larger blocks 30-90 m are not ridges)")
add("terrain.moraine_ridge_wavelength_m", (150.0, 300.0), "m", "SOURCED", _MORAN + ": composite thrust ridges 'wavelength 150-300 m'")
add("terrain.moraine_ridge_jitter", 0.25, "fraction of a wavelength (s.d. of the ridge phase)", "ASSUMPTION",
    "ridges run parallel to the margin but are not perfectly regular; the phase is warped by noise of this size. Shape only.")
add("terrain.kettle_density_km2", 0.8, "per km2 inside hummocky dead-ice moraine", "ESTIMATE",
    "pothole basins 'commonly occur at densities exceeding 20 per square mile' (7.7 per km2) in the Prairie Pothole "
    "Region, with 92% of basins under 10 acres (4 ha) (" + _EPA + "). Basins larger than 4 ha are therefore ~8% x 7.7 = "
    "0.62 per km2; scaled to the 2.5 ha (90 m radius) that a 128 m cell can show with the size power law below, "
    "(2.5/4)^-0.6 x 0.62 = 0.82 per km2. The semipermanent (lake-forming) basins sit 'mainly on dead-ice and terminal "
    "moraines', so this density is applied inside the hummocky belts only.")
add("terrain.pothole_area_powerlaw_b", 1.6, "exponent b in N(A) ~ A^-b (number of basins per area class)", "SOURCED",
    _BASU + ": LiDAR fits b = 1.5-1.76 over five watersheds (R2 0.94-0.97), compared with Zhang et al. 1.6-1.8. Radii are "
    "drawn from the matching bounded power law P(R > r) ~ r^-2(b-1) between the radius limits.")
add("terrain.kettle_cluster_sd_m", 1000.0, "m", "ASSUMPTION",
    "spread (s.d.) of the ponds around a cluster centre in the Thomas cluster process. 'Wetland complexes tend to occur "
    "in hummocky terrain' (" + _EPA + ") but no fitted cluster scale was found; a 1 km spread puts a complex inside "
    "one group of hummocks.")
add("terrain.kettle_cluster_mean", 12.0, "ponds per cluster (Poisson mean)", "ASSUMPTION",
    "size of a pothole complex; not sourced. Cluster-centre density is the pond density divided by this, so the mean "
    "pond density stays at terrain.kettle_density_km2.")
add("terrain.kettle_density_till_frac", 0.05, "fraction of the moraine density", "ASSUMPTION",
    "smooth till plains and drained lake floors carry few lake-forming basins: 'temporary and seasonal basins occur more "
    "often on ground moraines and lake plains' while semipermanent ones sit on dead-ice moraine (" + _EPA + "); the "
    "share is not sourced.")
add("terrain.kettle_radius_outwash_m", (150.0, 1000.0), "m", "ASSUMPTION",
    "kettles in pitted outwash come from larger buried ice blocks left near meltwater routes and so run larger than "
    "moraine ponds; the range is not sourced (textbook statement, e.g. Benn & Evans, Glaciers and Glaciation).")

# ---------------------------------------------------------------- deglaciated landforms
add("terrain.drift_m", (50.0, 300.0), "m", "SOURCED",
    "glacial drift 50-300 m thick on sedimentary plains south of the shield; Dale, Encyclopedia of Saskatchewan, "
    "via " + _R4 + ". Stand-in for the KIND of land (glaciated sedimentary plain).")
add("terrain.drift_shield_m", (0.0, 20.0), "m", "ASSUMPTION",
    "ice scours shields and leaves thin, patchy drift (areal scouring); thickness not sourced.")
add("terrain.drape_scale_m", 1500.0, "m", "ASSUMPTION",
    "till fills bedrock hollows narrower than about this, up to the drift thickness; not sourced")
add("terrain.lake_min_depth_m", 2.0, "m", "ASSUMPTION", "ponded water shallower than this is not counted as a glacial lake")
add("terrain.lake_min_area_km2", 4.0, "km2", "ASSUMPTION", "smaller ponds are not kept as glacial-lake floors")
add("terrain.spillway_lake_km2", 500.0, "km2", "ASSUMPTION",
    "a drained lake cuts a spillway trench only if at least this large (~1% of the map; Lake Regina-type lakes were thousands of km2); no source links lake size to spillways (design 30). CHECK: Christiansen 1977 lists 21 well-developed spillways across the whole Prairie Provinces, i.e. a few per 220 km map at most.")
add("terrain.spillway_width_m", (1000.0, 4000.0), "m", "SOURCED",
    "spillways 1-4 km wide, Kehew & Lord, SERC vignette https://serc.carleton.edu/vignettes/collection/36631.html, via " + _R4)
add("terrain.spillway_depth_m", (25.0, 150.0), "m", "SOURCED", "spillways 25-150 m deep, Kehew & Lord (as above)")
add("terrain.spillway_wall_slope", 0.35, "m/m", "ASSUMPTION", "'steep sides' only; angle not sourced (design 30 gap)")
add("terrain.lake_floor_relief_kept", 0.15, "fraction", "ASSUMPTION",
    "drained lake floors are 'flat' (lake clay fills hollows); share of the old relief left is not sourced")
add("terrain.deadice_belt_m", (3000.0, 15000.0), "m", "ASSUMPTION",
    "width of the hummocky stagnation belt behind a stillstand margin; not sourced (design 30 gap)")
add("terrain.adverse_slope", 0.004, "m/m", "ASSUMPTION",
    "ice climbing a rise steeper than this (along flow, smoothed over 5 km) tends to stagnate into dead-ice "
    "moraine (as on escarpments); threshold not sourced")
add("terrain.hummock_relief_m", (3.0, 15.0), "m", "ASSUMPTION", "hummocky moraine relief; not sourced (design 30 gap)")
add("terrain.hummock_wavelength_m", (150.0, 700.0), "m", "ASSUMPTION", "hummock size band; not sourced")
add("terrain.kettle_radius_m", (90.0, 500.0), "m", "ASSUMPTION",
    "kettle radius limits in moraine (90 m = the smallest bowl a 128 m cell shows; the size law between the limits is "
    "sourced, terrain.pothole_area_powerlaw_b); the upper limit is not sourced")
add("terrain.kettle_depth_m", (2.0, 15.0), "m", "ASSUMPTION", "kettle depth range; not sourced")
add("terrain.outwash_reach_m", (2000.0, 12000.0), "m", "ASSUMPTION", "how far an outwash plain spreads in front of a stillstand margin; not sourced")
add("terrain.delta_radius_m", (1500.0, 5000.0), "m", "ASSUMPTION", "radius of a sand delta where meltwater entered a glacial lake; not sourced")
add("terrain.dune_relief_m", (2.0, 10.0), "m", "ASSUMPTION", "dune height on outwash and delta sand; not sourced")
add("terrain.dune_wavelength_m", (150.0, 450.0), "m", "ASSUMPTION", "dune spacing; not sourced")
add("terrain.dune_cover", 0.45, "fraction of sand ground", "ASSUMPTION", "share of outwash and delta sand reworked into dunes; not sourced")
add("terrain.ice_wind_rule", "anticyclonic", "-", "ASSUMPTION",
    "winds near an ice sheet blow out of its cold high: clockwise (NH) / anticlockwise (SH) around the ice, so "
    "along the margin they come from the ice-ward side turned 90 deg. Matches the E/SE winds R4 reports at the "
    "Laurentide margin, but as a rule.")

# ---------------------------------------------------------------- snowline and alpine glaciers
add("terrain.north_t0_c", 14.9, "C", "SOURCED",
    "symmetrised NH zonal sea-level temperature T(x,t) = T0 + (A11 cos 2pi t + B11 sin 2pi t) P1(x) + T2 P2(x), "
    "x = sin(lat); North, Cahalan & Coakley 1981, Rev. Geophys. 19:91, Table 1, "
    "https://eisenman.ucsd.edu/courses/2024-sioc224/files/north-1981.pdf")
add("terrain.north_a11_c", -13.2, "C", "SOURCED", "North et al. 1981 Table 1 (as above)")
add("terrain.north_b11_c", -8.1, "C", "SOURCED", "North et al. 1981 Table 1 (as above)")
add("terrain.north_t2_c", -28.0, "C", "SOURCED", "North et al. 1981 Table 1 (as above)")
add("terrain.summer_mean_factor", 0.9003, "-", "ESTIMATE",
    "mean of a cosine over its warmest three months relative to its peak: sin(pi/4)/(pi/4) = 0.9003")
add("terrain.lapse_rate_c_per_m", 0.0065, "C/m", "SOURCED",
    "International Standard Atmosphere tropospheric lapse rate, https://en.wikipedia.org/wiki/International_Standard_Atmosphere")
add("terrain.summer_dt_12ka_c", -3.9, "C", "SOURCED",
    "July 12 ka minus today, Viau et al. 2006 Canadian-prairie pollen series (13.77 vs 17.62 C), via " + _R4 +
    ". Regional stand-in for the 12 ka summer offset until climate.py supplies one.")
add("terrain.ohmura_coeffs", (645.0, 296.0, 9.0), "P = a + bT + cT^2 (mm w.e., C)", "SOURCED",
    "climate at the equilibrium line of 70 glaciers, Ohmura, Kasser & Funk 1992, J. Glaciol. 38:397, "
    "https://www.cambridge.org/core/services/aop-cambridge-core/content/view/8DCF1C24E32A6781CC365853535CD16F/S0022143000002276a.pdf/climate-at-the-equilibrium-line-of-glaciers.pdf")
add("terrain.ela_precip_mm", 1000.0, "mm/yr", "ASSUMPTION",
    "precipitation at the equilibrium line, used ONLY for the Ice Age (LGM) snowline and the first-pass start-era "
    "glaciers; build_world() then redraws start-era glaciers from each place's own precipitation and summer "
    "temperature (redraw_glaciers), so this value no longer decides start-era ice.")
add("terrain.ela_regional_smooth_m", 10000.0, "m", "ASSUMPTION",
    "smoothing length that turns the cell-by-cell ELA into a regional snowline surface. Snowlines vary over tens "
    "of km with climate, not cell to cell; 10 km (about one valley-and-ridge wavelength) is assumed.")
add("terrain.ela_lgm_depression_m", 900.0, "m", "SOURCED",
    "LGM snowline ~900 m lower than today (tropical ELAs 800-1000 m lower), Porter 2001 QSR 20:1067, as cited by "
    "Stansell et al. 2007, https://people.ucsc.edu/~ppolissa/stansell_et_al_2007_qr_last.pdf")
add("terrain.aar", 0.6, "accumulation area / glacier area", "ASSUMPTION",
    "widely quoted steady-state AAR ~0.6 (Meier & Post 1962); not re-read for this build.")
add("terrain.bahr_c_km", 0.034, "km^(3-2 gamma)", "SOURCED",
    "glacier volume-area scaling V = c A^gamma (Bahr, Meier & Peckham 1997, JGR 102:20355), "
    "https://pubs.usgs.gov/publication/70019230; values as commonly quoted, full text not re-read")
add("terrain.bahr_gamma", 1.375, "-", "SOURCED", "Bahr et al. 1997 valley-glacier exponent (as above)")
add("terrain.ice_max_slope", 0.8, "m/m", "ASSUMPTION", "slopes steeper than ~39 deg shed snow and hold no glacier; not sourced")
add("terrain.trough_scale_m", (600.0, 250.0), "m (floor half-width, wall height scale)", "ASSUMPTION",
    "U-shaped trough carving where LGM glaciers flowed; floor half-width not sourced. The wall height scale is "
    "now the LGM ice thickness (the U part of a trough is the part the glacier filled); 250 m is only the floor "
    "used where that thickness is unknown.")
_EC15 = ("Evans & Cox 2015, 'Size and shape of glacial cirques', Geomorphometry 2015, 1,593 cirques: median length "
         "625 m (regional medians 545-730 m), amplitude 260 m (185-312 m), headwall maximum gradient 57 deg, floor "
         "minimum gradient 7.7 deg, https://geomorphometry.org/uploads/pdf/pdf2015/EvansCox2015geomorphometry.pdf")
add("terrain.cirque_length_m", (545.0, 730.0), "m", "SOURCED", _EC15 + ". One regional median drawn per world.")
add("terrain.cirque_amplitude_m", (185.0, 312.0), "m", "SOURCED", _EC15 + ". Height of the headwall above the floor.")
add("terrain.cirque_floor_at_ela", 1.0, "-", "ASSUMPTION",
    "cirque floors lie close to the snowline of the glaciers that cut them; the standard cirque-floor method of "
    "reconstructing palaeo-ELAs (Porter 1989 and later) rests on this. Used as: cirques sit where a valley head "
    "crosses the LGM ELA; source not re-read for this build.")
add("terrain.overdeepening_frac", 0.25, "of LGM ice thickness", "ASSUMPTION",
    "glacial troughs are overdeepened, their floors cut below the valley's outlet into rock basins tens to "
    "hundreds of metres deep under ice several hundred metres thick (Cook & Swift 2012, Earth-Sci. Rev. "
    "115:332); the share of ice thickness is assumed, not read.")

# ---------------------------------------------------------------- smoothing scales and numerics
add("terrain.regional_smooth_m", 5000.0, "m", "ASSUMPTION",
    "scale of 'regional' ground used for ice steering, the ice-sheet surface and the adverse-slope test; not sourced")
add("terrain.valley_smooth_m", 2000.0, "m", "ASSUMPTION",
    "scale used to tell valley floors (below the 2 km mean) from uplands, and the upland level a spillway is cut from")
add("terrain.relief_per_sd", 4.0, "s.d. per relief", "ESTIMATE",
    "a Gaussian texture spans about +/- 2 s.d. (95%), so a relief R is drawn as s.d. R / 4")
add("terrain.kettle_density_other_frac", 0.33, "fraction", "ASSUMPTION",
    "kettle density on pitted outwash relative to dead-ice moraine; not sourced")
add("terrain.fill_epsilon_m", 1e-4, "m", "ASSUMPTION",
    "numerical tie-breaker that gives flat filled areas a tiny slope so water can be routed (Barnes et al. 2014); not physical")

# ---------------------------------------------------------------- numerics (shape the grid work, not the physics)
add("terrain.fft_pad", 0.15, "fraction", "ASSUMPTION",
    "random surfaces are synthesised on a grid this much larger than the map and cropped, so the map edges do not wrap")
add("terrain.mask_blend_cells", 1.5, "cells (Gaussian s.d.)", "ASSUMPTION",
    "soft edge applied where a landform mask (lake clay, hummocks, dunes, valley walls, spillway route) meets the "
    "ground around it, so no 1-cell steps appear")
add("terrain.ss_initial_roughness", 0.1, "model units", "ASSUMPTION",
    "small random start surface for the mountain uplift-erosion run (it only seeds where valleys begin)")
add("terrain.bisection_steps", 14, "iterations", "ASSUMPTION", "steps used to find the glacier tongue level that meets the AAR")

# ---------------------------------------------------------------- lowland structure (plains and platforms)
_DEM = ("measured for this build on AWS/Mapzen Terrain Tiles (terrarium z9 resampled to 256 m, "
        "https://registry.opendata.aws/terrain-tiles/), seven ~160 km windows of low-relief land: cuesta-basin, "
        "high-plains, platform-upland, glaciated-plain, tropical-platform, arid-platform and shield types")
add("terrain.plain_tilt_m_per_km", (0.26, 2.01), "m per km (uniform draw)", "ESTIMATE",
    "regional gradient of a least-squares plane over each window: 0.74, 1.74, 0.26, 0.70, 2.01, 1.06, 0.31 m/km; "
    "range = measured min-max. " + _DEM + ". Plains slope toward their drainage outlet; toward the sea if there is one.")
add("terrain.relief_cv", 0.29, "coefficient of variation", "ESTIMATE",
    "spread of local relief between 20 km blocks of one window (s.d./mean): 0.22, 0.29, 0.13, 0.42, 0.36, 0.53, "
    "0.27, median 0.29. " + _DEM + ". Applied as a log-normal amplitude field, ln s.d. = sqrt(ln(1 + 0.29^2)) = 0.284.")
add("terrain.relief_cv_scale_m", 20000.0, "m", "ESTIMATE", "the block size the CV above was measured on (78 x 256 m)")
add("terrain.resistant_fraction", (0.2, 0.4), "fraction of sedimentary thickness (uniform draw)", "SOURCED",
    "sandstone 10-30% plus carbonate ~10% of sedimentary rock (mudrock 50-80%), LibreTexts / SUNY Potsdam "
    "'Sedimentary Geology' ch.1, https://geo.libretexts.org/Courses/SUNY_Potsdam/Sedimentary_Geology%3A_Rocks_Environments_and_Stratigraphy/01%3A_Introduction")
add("terrain.resistant_erodibility_ratio", 0.2, "erosion of resistant / weak rock", "ASSUMPTION",
    "sandstone and limestone caprock erodes several times slower than shale; ratio not sourced. Inside a resistant "
    "bed the ground stays this close to the bed top, which makes benches, mesas and cuesta scarps.")
add("terrain.valley_width_law", (0.4, 8.0, 160.0), "(c_v, K_v min, K_v max): W_m = K_v A_km2^c_v", "SOURCED",
    "valley-floor width vs drainage area, Brocard & van der Beek 2006 (c_v 0.3-0.4, K_v 8-160 m km^-0.8 at c_v 0.4), "
    "as reported by Clubb, Weir & Mudd 2022, Earth Surf. Dynam. 10:437, https://esurf.copernicus.org/articles/10/437/2022 "
    "(their own Appalachian Plateau fit c_v = 0.3 +/- 0.06). K_v drawn log-uniformly per map (rock and climate set it).")
add("terrain.terrace_height_frac", (0.2, 0.5), "fraction of valley depth (uniform draw)", "ASSUMPTION",
    "one river terrace (an older, higher floodplain left when the river cut down) stands this share of the valley "
    "depth above the floor, over a belt twice the floor width; not sourced.")
add("terrain.closed_basin_rule", "fluvial_fill", "-", "ASSUMPTION",
    "unglaciated, non-rift land is drained by integrated river networks: hollows in the bedrock relief are filled "
    "with alluvium to their spill level. Closed basins then come only from rifts and from the ice age (kettles, "
    "isostatic depression, moraine dams). Arid playas on platforms are lost by this rule.")
add("terrain.plain_valley_wall_slope", 0.08, "m/m", "ASSUMPTION",
    "valley sides on low-relief ground are capped at 8% (the MoRAP gently-sloping limit). Basis: on the measured "
    "platform windows only 0.1-0.6% of land is steeper than 8% (four of six; cuesta-basin 12%, tropical-platform 20%, "
    "both mostly scarps), so plains valleys open out rather than forming trenches. Resistant-bed scarps are added "
    "after this cap and may be steeper. " + _DEM)
add("terrain.cap_slope_max_iter", 40, "iterations", "ASSUMPTION",
    "upper bound on the cone-erosion passes that open lowland valley sides (each pass reaches one more cell); cost")
add("terrain.channel_head_area_km2", 1.0, "km2", "ESTIMATE",
    "drainage area at which a valley starts: hillslopes are smooth below the measured spectral rollover (2 km, "
    "terrain.rollover_wavelength_m), i.e. valleys lie ~2 km apart, so a channel head drains a square half that "
    "wide each side: (2 km / 2)^2 = 1 km2. Below it valley depth tapers linearly to zero.")
add("terrain.ice_hole_passes", 8, "iterations", "ASSUMPTION",
    "numerical: passes of the 'enclosed bare patch below the ice surface is ice' rule; each pass re-measures the "
    "rim of what is left. Stops early when nothing changes.")
add("terrain.basin_axial_gradient", (0.001, 0.005), "m/m", "ASSUMPTION",
    "gradient of a half-graben's axial floor, along strike toward its low point (playa) and across toward the "
    "master fault: of order 0.1-0.5 percent as given by the project brief for Basin-and-Range / East African "
    "basins; no primary measurement was read for this build.")
add("terrain.fan_gradient_deg", (1.0, 5.0), "degrees", "ASSUMPTION",
    "alluvial-fan surface gradient, 1-5 deg for fluvial-dominated fans (Bull 1977; Blair & McPherson 1994 give "
    "steeper debris-flow fans); range from the project brief, sources not re-read. One value drawn per world.")
add("terrain.fan_area_rule", (0.5, 0.9), "(c, exponent) in Af = c Ad^e, km^2", "ASSUMPTION",
    "fan area grows with drainage area, Af = c Ad^e with e about 0.9 (Bull 1964 form); c and e taken as "
    "typical, not read from a table.")
add("terrain.fan_min_catchment_km2", 1.0, "km^2", "ASSUMPTION",
    "smallest range canyon whose mouth builds a mappable fan at a 128 m cell; not sourced.")
add("terrain.fault_trace_max_bend_deg", 35.0, "degrees", "ASSUMPTION",
    "Largest local departure from regional strike for the curving/fanning geometry requested in the Oct 15 "
    "handoff. Procedural bound, not a measured universal fault angle. Replaces the old 15-degree constraint; "
    "tectonic fronts can still contain straight segments. No sinuosity or population outcome is fitted.")
add("terrain.relay_probe_m", 2000.0, "m", "ASSUMPTION",
    "check only: distance into the footwall at which the range is sampled along strike to look for notches at "
    "segment boundaries (the coordinator's test line).")
add("terrain.relay_max_dip_frac", 0.25, "of local throw", "ASSUMPTION",
    "check only: deepest dip allowed along a range at a relay ramp. A relay ramp is a tilted sliver between "
    "overlapping tips (Peacock & Sanderson 1994) whose surface lies between the two footwalls; with stepovers of "
    "1-3 km against facet-slope scarps a dip of up to about a quarter of the throw is assumed tolerable. Not sourced.")
add("terrain.throw_profile_samples", 257, "points per range", "ASSUMPTION",
    "numerical: points used to tabulate each range's along-strike throw profile (odd, so one sits at the centre); "
    "fine enough that the linear interpolation between them shows no kinks at 128 m cells.")
