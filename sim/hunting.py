"""Shared hunting returns. Units: live kg, km2, person-days, and worker-days.

The empirical anchors and their transfer assumptions live in sim_ledger.py.
The response includes search and handling time; it is not a population target.
"""
import math

import sim_ledger as SL


def reference_biomass():
    """Stock/area times mean harvested body mass, summed over the reference taxa."""
    area = SL.get("hunt.reference_area_km2")
    return sum(stock / area * kg / kills
               for _, stock, kg, kills in SL.get("hunt.reference_prey"))


def expected_return(biomass_kg, area_km2, effort=1.0):
    """Expected person-days of meat for one worker-day, before stock truncation.

    At reference density search + handling reproduces the reference rate.
    As density vanishes returns vanish; at high density handling bounds them.
    This is a provisional cross-ecosystem proxy, not a measured spear model.
    """
    if not all(math.isfinite(v) for v in (biomass_kg, area_km2, effort)):
        raise ValueError("hunting inputs must be finite")
    if biomass_kg < 0 or area_km2 <= 0 or effort < 0:
        raise ValueError("hunting needs nonnegative biomass/effort and positive area")
    if biomass_kg == 0 or effort == 0:
        return 0.0
    ref = SL.get("hunt.reference_kcal_h")
    handling = SL.get("hunt.handling_kcal_h")
    if not 0 < ref < handling:
        raise ValueError("reference return must be below handling return")
    density_ratio = biomass_kg / area_km2 / reference_biomass()
    search_h_per_kcal = (1.0 / ref - 1.0 / handling) / density_ratio
    kcal_h = 1.0 / (search_h_per_kcal + 1.0 / handling)
    return kcal_h * SL.get("hunt.work_hours") * effort / SL.get("kcal_per_person_day")
