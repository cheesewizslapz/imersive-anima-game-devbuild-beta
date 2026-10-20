"""Sourced profiles for mind-loop v1. Claude, Oct 19-20, 2026. Owner approved Oct 19 evening.

Every number here is tagged. SOURCED = read in the named source. ARITHMETIC =
computed from SOURCED numbers (working shown). ASSUMPTION = a modelling choice
with no measurement behind it, listed openly. Nothing here steers an outcome;
these are bodies and a thinking model, not rules about what to do.

Sources (checked Oct 19, 2026):
- Henry CJK 2005, Public Health Nutr 8(7A):1133-1152, Table 12 (Oxford BMR equations).
  https://www.cambridge.org/core/services/aop-cambridge-core/content/view/61A9EA486ABFA478FEF2FCE1E70D5BEE/S1368980005001394a.pdf/basal-metabolic-rate-studies-in-humans-measurement-and-development-of-new-equations.pdf
- 2024 Adult Compendium of Physical Activities (Herrmann et al. 2024), https://pacompendium.com/
- Hall KD 2008, Int J Obes 32:573-576, PMC2376744 (fat 39.5 MJ/kg; adipose rule ~7,700 kcal/kg).
- Pontzer et al. 2012, PLoS ONE 7(7):e40503, Table 1 (Hadza body mass and % fat).
- USDA SR Legacy records retained in data/food-evidence/usda-sr/ (energy per 100 g).
- ACT-R defaults d=0.5, s=0.25 (Anderson & Lebiere), as used by PyIBL and Frontiers 2012.
- Sepple & Read 1989 (Appetite); Sturm et al. 2004 (AJCN 80:656); Flint et al. 2000 (IJO 24:38):
  hunger VAS tracks gastric content/emptying; repeatability 20-61 mm.
"""
from energy_body import EnergyProfile, FoodEnergy
from hunger_sense import HungerSenseProfile
from mind_ibl import MindProfile

# ---- bodies ---------------------------------------------------------------
HADZA = {  # Pontzer 2012 Table 1, SOURCED
    'male':   dict(mass_kg=50.9, fat_fraction=0.135),
    'female': dict(mass_kg=43.4, fat_fraction=0.209),
}
ADIPOSE_KCAL_PER_KG = 7700.   # Hall 2008 whole-adipose rule, SOURCED (overestimates for very lean people)


def henry_bmr_kcal_per_day(sex, mass_kg, age_years=25):
    """Henry 2005 Table 12 Oxford equations, kcal/day. SOURCED."""
    if not 18 <= age_years < 60:
        raise ValueError('Only the 18-30 and 30-60 rows are transcribed')
    young = age_years < 30
    if sex == 'male':
        return (16.0 * mass_kg + 545) if young else (14.2 * mass_kg + 593)
    if sex == 'female':
        return (13.1 * mass_kg + 558) if young else (9.74 * mass_kg + 694)
    raise ValueError('sex must be male or female for these equations')


# 2024 Compendium codes, SOURCED. 1 MET = 1 kcal/kg/h by convention (RMR, not BMR):
# scaling Henry BMR by MET is an ESTIMATE that slightly under-counts resting cost.
ACTIVITY_MET = {
    'idle': 1.0,             # 07021 sitting quietly
    'asleep': 1.0,           # 07030 sleeping (the Compendium lists 1.0; sleep costs slightly less than rest in reality; ESTIMATE)
    'wait': 1.0,             # 07021
    'collect': 2.8,          # 04150 foraging with 0-9.9 kg pack
    'ingest-carried': 1.5,   # 13030 eating, sitting
    'walk': 2.8,             # 17152 walking 2.0-2.4 mph, level, firm surface
    'turn': 1.3,             # 07040 standing quietly (ESTIMATE for turning in place)
}
ABSORPTION_HALF_TIME_S = 3600.   # ASSUMPTION: one first-order half-time for energy from gut to body (no source)

# USDA SR Legacy, energy per 100 g -> kcal/kg. SOURCED (retained records in data/food-evidence/usda-sr/).
FOOD_KCAL_PER_KG = {
    'wild-blueberries': 610.,     # usda-167640: 61 kcal/100 g
    'bush-cranberries': 550.,     # usda-169804: 55 kcal/100 g
    'prairie-turnip': 1560.,      # usda-169818: 156 kcal/100 g
}


def energy_profile(sex, age_years=25):
    body = HADZA[sex]
    return EnergyProfile(
        resting_kcal_per_day=henry_bmr_kcal_per_day(sex, body['mass_kg'], age_years),
        activity_met=dict(ACTIVITY_MET),
        absorption_half_time_seconds=ABSORPTION_HALF_TIME_S,
        source_ref=f'Henry 2005 Table 12 ({sex} 18-30) x 2024 Compendium METs; Hadza mass Pontzer 2012',
        applicability='Adult forager body; MET x BMR scaling is an ESTIMATE; absorption lag ASSUMPTION')


def initial_store_kcal(sex):
    """Fat mass x adipose energy. ARITHMETIC from Pontzer 2012 and Hall 2008."""
    body = HADZA[sex]
    return body['mass_kg'] * body['fat_fraction'] * ADIPOSE_KCAL_PER_KG


def food_energy():
    return FoodEnergy(dict(FOOD_KCAL_PER_KG), 'USDA SR Legacy 167640/169804/169818 energy per 100 g')


# ---- felt hunger -----------------------------------------------------------
# Scale: visual-analogue mm (0-100). Direction SOURCED (gastric content lowers
# hunger; hunger rises as the stomach empties). Every coefficient ASSUMPTION:
#  - baseline 70 mm with an empty gut: no source gives absolute VAS values.
#  - a 750 kcal preload (Sturm 2004) is assumed to pull hunger down about 50 mm
#    -> 0.0667 mm per kcal in the gut.
#  - deficit term 0.001 mm/kcal: no evidence found that hunger tracks the body's
#    energy deficit; kept near zero so a hungry-but-full person is not invented.
#  - noise: Flint 2000 repeatability 20-61 mm; sd ~15 mm per 5 s window
#    -> 15*sqrt(5) = 33.5 mm*sqrt(s).
def hunger_profile(sex):
    return HungerSenseProfile(
        baseline_units=70., units_per_kcal_deficit=0.001, units_per_kcal_in_gut=0.0667,
        reference_store_kcal=initial_store_kcal(sex), noise_units_sqrt_seconds=33.5,
        source_ref='Direction: Sepple&Read 1989, Sturm 2004; noise: Flint 2000. All coefficients ASSUMPTION',
        applicability='VAS-mm scale; linear form and coefficients are modelling assumptions, not measurements')


# ---- mind ----------------------------------------------------------------------
def mind_profile(curiosity=10., foresight_steps=1, foresight_discount=0.):
    """ACT-R defaults d=0.5, s=0.25 SOURCED. Mismatch penalty, curiosity seed and
    attention window ASSUMPTION. Curiosity is per person (temperament) and is the
    only thing that makes an untried option attractive."""
    return MindProfile(decay=0.5, noise_scale=0.25, mismatch_penalty=-0.05, default_value=curiosity,
                       attention_seconds=5., foresight_steps=foresight_steps, foresight_discount=foresight_discount,
                       source_ref='ACT-R defaults d=0.5 s=0.25 (Anderson&Lebiere; PyIBL); rest ASSUMPTION',
                       applicability='IBL on felt-hunger outcomes in VAS mm; decay per decision opportunity')


LEDGER_ROWS = [
    ('sourced_profiles.py', 'henry_bmr_kcal_per_day', '16.0W+545 / 14.2W+593 / 13.1W+558 / 9.74W+694', 'SOURCED', 'Henry 2005 PHN 8(7A) Table 12, Oxford BMR kcal/day, M18-30/M30-60/F18-30/F30-60'),
    ('sourced_profiles.py', 'HADZA', '50.9 kg 13.5% fat (men); 43.4 kg 20.9% fat (women)', 'SOURCED', 'Pontzer et al. 2012 PLoS ONE 7(7):e40503 Table 1'),
    ('sourced_profiles.py', 'ADIPOSE_KCAL_PER_KG', '7700', 'SOURCED', 'Hall 2008 Int J Obes 32:573 (3500 kcal/lb rule; overestimates for lean bodies)'),
    ('sourced_profiles.py', 'ACTIVITY_MET', 'idle 1.0, asleep 1.0, collect 2.8, eat 1.5, walk 2.8, turn 1.3', 'SOURCED', '2024 Adult Compendium codes 07021, 07030, 04150, 13030, 17152, 07040 (turn is an ESTIMATE)'),
    ('sourced_profiles.py', 'MET x BMR scaling', '1 MET = 1 kcal/kg/h (RMR)', 'ESTIMATE', 'Compendium defines MET against RMR not BMR; small under-count'),
    ('sourced_profiles.py', 'ABSORPTION_HALF_TIME_S', '3600', 'ASSUMPTION', 'single first-order lag; no source'),
    ('sourced_profiles.py', 'FOOD_KCAL_PER_KG', '610 / 550 / 1560', 'SOURCED', 'USDA SR Legacy 167640 wild blueberries, 169804 bush cranberries, 169818 prairie turnip, kcal per 100 g x10'),
    ('sourced_profiles.py', 'hunger baseline', '70 mm', 'ASSUMPTION', 'no absolute VAS value found'),
    ('sourced_profiles.py', 'hunger units_per_kcal_in_gut', '0.0667', 'ASSUMPTION', 'direction SOURCED Sepple&Read 1989, Sturm 2004; magnitude assumed (750 kcal -> -50 mm)'),
    ('sourced_profiles.py', 'hunger units_per_kcal_deficit', '0.001', 'ASSUMPTION', 'no evidence hunger tracks body energy deficit; kept near zero'),
    ('sourced_profiles.py', 'hunger noise', '33.5 mm*sqrt(s)', 'ARITHMETIC', 'Flint 2000 repeatability 20-61 mm -> sd ~15 mm over a 5 s window'),
    ('sourced_profiles.py', 'mind decay/noise', '0.5 / 0.25', 'SOURCED', 'ACT-R defaults (Anderson & Lebiere), used by PyIBL and Frontiers 2012'),
    ('sourced_profiles.py', 'mind foresight steps/discount', '3 / 0.7 (scene default)', 'ASSUMPTION', 'an action is valued over the next 3 felt changes, geometrically discounted; no causal attribution'),
    ('sourced_profiles.py', 'mind mismatch/curiosity/attention', '-0.05 / 10 mm / 5 s', 'ASSUMPTION', 'modelling choices; curiosity per temperament'),
]
