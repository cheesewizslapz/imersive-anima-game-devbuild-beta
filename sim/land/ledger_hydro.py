"""Ledger block for hydro.py (owned by its helper).

Every hand-set number the water module uses lives here, with where it came from.
Unit conversions (mm to m, seconds per year, m2 per km2) are not ledger entries.
"""
from land.ledger import add  # noqa: F401

# ---------------------------------------------------------------- evapotranspiration, annual-only path (Turc)
_TURC = ("Turc, L. (1954) Le bilan d'eau des sols: relations entre les precipitations, l'evaporation et "
         "l'ecoulement. Annales Agronomiques 5:491-596. Annual actual evaporation E = P / sqrt(0.9 + (P/L)^2), "
         "L = 300 + 25 T + 0.05 T^3 (mm/yr, T annual mean air temperature C, L = 'evaporating power'); the formula "
         "exceeds P when P/L < 0.316, so E is capped at P. Restatements: "
         "https://hydrovlab.utpl.edu.ec/Experimentos/Turc (E form), "
         "https://www.memoireonline.com/08/20/11888/ (L form with T^3)")
add("hydro_turc_L0", 300.0, "mm/yr", "SOURCED", _TURC)
add("hydro_turc_L1", 25.0, "mm/yr per C", "SOURCED", _TURC)
add("hydro_turc_L3", 0.05, "mm/yr per C^3", "SOURCED", _TURC)
add("hydro_turc_c", 0.9, "-", "SOURCED", _TURC)

# ---------------------------------------------------------------- evapotranspiration, monthly path (Thornthwaite + Budyko)
_THW = ("Thornthwaite, C.W. (1948) An approach toward a rational classification of climate. Geographical Review "
        "38(1):55-94, https://doi.org/10.2307/210739. PET_month = 16 (N/12)(d/30)(10 T/I)^a mm; "
        "I = sum (T/5)^1.514; a = 6.75e-7 I^3 - 7.71e-5 I^2 + 1.792e-2 I + 0.49239")
add("hydro_thw_base_mm", 16.0, "mm/month", "SOURCED", _THW)
add("hydro_thw_heat_exp", 1.514, "-", "SOURCED", _THW)
add("hydro_thw_a3", 6.75e-7, "-", "SOURCED", _THW)
add("hydro_thw_a2", -7.71e-5, "-", "SOURCED", _THW)
add("hydro_thw_a1", 1.792e-2, "-", "SOURCED", _THW)
add("hydro_thw_a0", 0.49239, "-", "SOURCED", _THW)
add("hydro_thw_hot_c", 26.5, "C", "SOURCED",
    "Willmott, Rowe & Mintz (1985) Climatology of the terrestrial seasonal water cycle, J. Climatology 5:589-606, "
    "https://doi.org/10.1002/joc.3370050602: above 26.5 C unadjusted PET = -415.85 + 32.24 T - 0.43 T^2 mm/month")
add("hydro_thw_hot_coef", (-415.85, 32.24, -0.43), "mm/month, per C, per C^2", "SOURCED",
    "Willmott, Rowe & Mintz 1985 (as above)")
add("hydro_budyko_curve", "E/P = sqrt(phi tanh(1/phi) (1 - exp(-phi))), phi = PET/P", "formula", "SOURCED",
    "Budyko, M.I. (1974) Climate and Life, Academic Press (parameter-free curve); review: Gentine et al. 2012 "
    "GRL 39 L19404, https://doi.org/10.1029/2012GL053492")
add("hydro_fao56_declination", (0.409, 1.39), "rad, rad", "SOURCED",
    "Allen et al. (1998) FAO Irrigation and Drainage Paper 56, eq. 24-25 and 34: "
    "delta = 0.409 sin(2 pi J/365 - 1.39), ws = arccos(-tan(lat) tan(delta)), N = 24 ws / pi; "
    "https://www.fao.org/4/x0490e/x0490e07.htm")

# ---------------------------------------------------------------- open water (lakes)
add("hydro_lake_evap_equals_pet", True, "flag", "ASSUMPTION",
    "Lake (open water) evaporation is set to the method's own potential evaporation: Turc's L (the limit of E "
    "as P grows without bound) or Thornthwaite PET. Penman (1948) measured grass ET at about 0.6-0.8 of open "
    "water E0, so lakes may evaporate up to ~1.3x more than this; lake heat storage and albedo are not modelled.")
add("hydro_closed_lake_balance", "A_lake (E_lake - P_lake) = inflow from land", "formula", "SOURCED",
    "Langbein, W.B. (1961) Salinity and hydrology of closed lakes. USGS Professional Paper 412, "
    "https://pubs.usgs.gov/publication/pp412: a closed lake's area adjusts until evaporation balances inflow; "
    "closed lakes accumulate salts (same source)")
add("hydro_closed_lake_is_saline", True, "flag", "SOURCED",
    "Langbein 1961 (USGS PP 412): lakes without outflow concentrate dissolved salts; terminal lakes are marked "
    "salty and excluded from dist_fresh_m")
add("hydro_terminal_subbasin_merge", True, "flag", "ASSUMPTION",
    "A shrunken terminal lake grows from its lowest cell like rising water (local flood from the bottom); dry "
    "cells of the basin drain to that lake. Small dry hollows on the basin floor are not given their own ponds.")

# ---------------------------------------------------------------- which channels are drawn as rivers
_HYR = ("Lehner, B. & Grill, G. (2013) Global river hydrography and network routing. Hydrological Processes "
        "27(15):2171-2186, https://doi.org/10.1002/hyp.9740; HydroRIVERS inclusion rule: catchment >= 10 km2 or "
        "mean flow >= 0.1 m3/s, https://www.hydrosheds.org/products/hydrorivers")
add("hydro_river_min_area_km2", 10.0, "km2", "SOURCED", _HYR)
add("hydro_river_min_q_m3s", 0.1, "m3/s", "SOURCED", _HYR)

# ---------------------------------------------------------------- hydraulic geometry (downstream, Leopold & Maddock form)
_MT = ("Moody, J.A. & Troutman, B.M. (2002) Characterization of the spatial variability of channel morphology. "
       "Earth Surface Processes and Landforms 27:1251-1266, https://pubs.usgs.gov/publication/70024149; "
       "global fit w = 7.2 Q^0.50, d = 0.27 Q^0.30 (as restated in NOAA 2024 channel-dimension report, "
       "https://repository.library.noaa.gov/view/noaa/68731). Form after Leopold & Maddock (1953) USGS PP 252.")
add("hydro_hg_width_a", 7.2, "m (m3/s)^-b", "SOURCED", _MT)
add("hydro_hg_width_b", 0.50, "-", "SOURCED", _MT)
add("hydro_hg_depth_c", 0.27, "m (m3/s)^-f", "SOURCED", _MT)
add("hydro_hg_depth_f", 0.30, "-", "SOURCED", _MT)
add("hydro_hg_q_is_mean_annual", True, "flag", "ASSUMPTION",
    "The fit is applied to MEAN annual discharge. Which discharge Moody & Troutman used is not confirmed from the "
    "abstract; design 31 wants bankfull (1.5-year flood) from a climate spin-up, which S2 does not yet have. "
    "Velocity follows from continuity v = Q / (w d), not from a separate fit.")

# ---------------------------------------------------------------- drawing rivers (cosmetic, not physical)
add("hydro_chaikin_passes", 2, "count", "ASSUMPTION",
    "Corner-cutting passes used to round the cell-to-cell path into a smooth line after the sub-cell thalweg "
    "fit. Cosmetic only: each pass moves a vertex at most a quarter of a segment and changes no flow value.")

# ---------------------------------------------------------------- living map hooks (design 31), switched off in S2
_GG = ("Greenberg, E. & Ganti, V. (2024) EPSL 634:118674, https://par.nsf.gov/servlets/purl/10503961: "
       "bend migration 0.057 B^0.75 m/yr (plant-held banks), 0.20 B^0.71 m/yr (bare banks), B = width m")
add("hydro_migr_veg", (0.057, 0.75), "m/yr, exponent", "SOURCED", _GG)
add("hydro_migr_bare", (0.20, 0.71), "m/yr, exponent", "SOURCED", _GG)
add("hydro_migration_enabled", False, "flag", "ASSUMPTION",
    "Design 31 decade tick; the hook exists but is off in S2 (no bank-vegetation input yet)")
add("hydro_avulsion_enabled", False, "flag", "ASSUMPTION",
    "Design 31 decision E4: off until a bed-aggradation source is read")

# ---------------------------------------------------------------- rivers through lakes (continuous lines)
add("hydro_lake_crossing_cost", "step_length / (mean depth of the two cells + channel depth c Q^f at the lake outflow)",
    "formula", "ASSUMPTION",
    "Where a mapped river enters a lake that has an outlet, its line is carried across the lake along the "
    "least-cost route to the outlet so the river draws as one unbroken line. Cost is inverse to depth, so the "
    "route follows the deepest water (the drowned valley, which is where the river channel ran before the lake "
    "formed). The depth floor is the river's own channel depth from the hydraulic geometry in this ledger, so a "
    "lake bed no deeper than the channel adds nothing: no new number, only the sourced d = c Q^f.")
add("hydro_channel_widening_area_widths2", 2.0, "channel widths squared", "ASSUMPTION",
    "A lake in a river's course whose area is no more than this many squared channel widths (w = a Q^b at the "
    "lake outflow, Leopold & Maddock 1953 form with the Moody & Troutman 2002 fit above), or whose greatest "
    "depth is no more than the channel depth (d = c Q^f), is flagged channel_widening: it is the channel itself "
    "exceeding its hydraulic-geometry width for about a width or two of its length, not a lake. 2.0 is the "
    "smallest whole-number factor that still means 'longer than it is wide': a pool one width wide and two "
    "widths long. It only labels lake records; depth, water_frac and distances are unchanged.")

# ---- dry-season flow and perennial rivers
add("hydro_baseflow_recession_days", 45.0, "days", "ESTIMATE",
    "Linear-store recession constant. Beck, H. E. et al. (2013) Global patterns in base flow index and recession "
    "based on streamflow observations from 3394 catchments, Water Resources Research 49, 7843-7863, "
    "https://doi.org/10.1002/2013WR013918: observed recession constants cluster between about 20 and 80 days "
    "across climates; the geometric middle of that spread is used for every cell because the world has no "
    "aquifer map yet. Stream becomes non-perennial where the driest month's routed flow falls below the same "
    "0.1 m3/s HydroRIVERS threshold that defines a mapped river (hydro_river_min_q_m3s), following Messager, "
    "M. L. et al. (2021) Global prevalence of non-perennial rivers and streams, Nature 594, 391-397, "
    "https://doi.org/10.1038/s41586-021-03565-5, where aridity and low-flow are the main controls.")
add("hydro_baseflow_spinup_years", 2, "years", "ESTIMATE",
    "Cycles of the 12-month store before the driest month is read. With a 45-day constant the store forgets "
    "its start within one year (exp(-365/45) < 0.001); two cycles leave no trace at any plausible constant.")
