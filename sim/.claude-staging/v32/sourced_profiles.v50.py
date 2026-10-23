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
from sleep_physiology import adult_laboratory_reference

# ---- sleep -------------------------------------------------------------------
# Process S kinetics: rise 18.2 h, decay 4.2 h (Borbely & Achermann 1999; Tinguely 2006),
# SOURCED, already in sleep_physiology.adult_laboratory_reference().
# Under a normal 16 h wake / 8 h sleep schedule those kinetics give S ~0.62 at sleep onset
# and ~0.093 at waking (Manca 2016 lecture notes, citing Daan et al. 1984). The body wakes
# when S falls to that lower level: ARITHMETIC from sourced kinetics. The mind is never told
# to sleep at the upper level; lying down is its own choice.
# Two-process thresholds (Daan, Beersma & Borbely 1984): mean upper H = 0.67, mean lower
# L = 0.17, circadian amplitude 0.12 (the UZH two-process model page quotes Daan et al.'s
# amplitude as 0.12), thresholds lowest about 04:00 and highest about 16:00 (Manca 2016).
# Cross-check (ARITHMETIC): these give H(23:00) = 0.64 and L(07:00) = 0.085, matching the
# derived onset/waking levels 0.62 / 0.093 under a 16/8 schedule. H and L means are tagged
# ESTIMATE: taken from the standard model as commonly reported; the 1984 table itself was
# not opened.
SLEEP_H_MEAN, SLEEP_L_MEAN, SLEEP_AMPLITUDE = 0.67, 0.17, 0.12
SLEEP_PEAK_CLOCK_SECONDS = 4 * 3600.      # thresholds lowest at 04:00
INITIAL_S_JUST_WOKEN = 0.093
SCENE_CLOCK_AT_ZERO = 7 * 3600.            # the scene starts at 07:00, people just woken
SLEEP_KINETICS = adult_laboratory_reference
TIREDNESS_UNITS_PER_S = 100.   # ASSUMPTION: S maps linearly onto a 0-100 felt tiredness


def sleep_thresholds():
    from sleep_physiology import SleepThresholds
    return SleepThresholds(SLEEP_H_MEAN, SLEEP_L_MEAN, SLEEP_AMPLITUDE, 86400., SLEEP_PEAK_CLOCK_SECONDS,
                           SCENE_CLOCK_AT_ZERO,
                           'Daan, Beersma & Borbely 1984 two-process thresholds (H 0.67, L 0.17, A 0.12; ESTIMATE), phase per Manca 2016',
                           'adult laboratory model; no light, season or age effects')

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
    'walk-forward': 2.8,     # 17152 walking 2.0-2.4 mph, level, firm surface
    'walk-load': 4.0,        # 17016 carrying a 5-14 lb (2.3-6.4 kg) load, level, moderate pace
    'walk-heavy-load': 4.5,  # 17018 carrying a 15-155 lb load, level, slow pace
    'turn': 1.3,             # 07040 standing quietly (ESTIMATE for turning in place)
    'talk': 1.5,             # 09071 standing, talking in person (ESTIMATE: standing-talk band 1.3-1.8)
    'give': 1.5,             # standing, light handling (ESTIMATE)
    'drink': 1.3,            # standing quietly, drinking (ESTIMATE: 07040 band)
}

# Walking speed: Compendium code 17152 covers 2.0-2.4 mph (3.2-3.9 km/h) on level firm ground;
# 1.0 m/s = 3.6 km/h sits inside that band. ESTIMATE. Turning rate and grade limit are ASSUMPTION.
WALK_SPEED_M_S = 1.0
TURN_RADIANS_S = 1.5
SIGHT_RANGE_M = 120.          # ASSUMPTION: open flat ground, daylight; no screening modelled
SIGHT_FEW_BELOW_KG = 20.      # ASSUMPTION: 'few' vs 'many' bucket for a berry patch
# Gut-to-body half-time. Solid-meal gastric emptying: Tougas 2000 (Am J Gastroenterol 95:1456;
# 123 healthy adults, low-fat egg meal) normal limits <=90% retained at 1 h, <=60% at 2 h, <=10% at 4 h;
# reference half-emptying time about 100 min (Dickman et al., cited in the BJRS scintigraphy review).
# ESTIMATE: a single first-order half-time of 100 min stands in for emptying + absorption together.
ABSORPTION_HALF_TIME_S = 6000.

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
        applicability='Adult forager body; MET x BMR scaling is an ESTIMATE; gut half-time ESTIMATE from Tougas 2000 / Dickman')


# Lean (protein) reserve usable in starvation: Cahill & Owen 1968, Table 1, 24,000 kcal of
# protein for a 70 kg man -> about 343 kcal per kg body mass. ARITHMETIC; death follows when
# fat and this reserve are both gone (Cahill: normal-weight adults survive roughly 2-3
# months with water; hunger-strike deaths at 46-73 days, secondary).
LEAN_RESERVE_KCAL_PER_KG = 24000. / 70.


def lean_reserve_kcal(sex):
    return HADZA[sex]['mass_kg'] * LEAN_RESERVE_KCAL_PER_KG


# ---- body water (mind-loop v1, Claude, Oct 20) ------------------------------------------
# Obligatory losses at rest, thermoneutral: skin ~0.5 + breath ~0.5 + urine minimum ~0.5 L/day
# (Tipton & Montgomery 2025, Exp Physiol review: SOURCED as review figures); metabolic water
# 350-500 mL/day (same review: ESTIMATE 0.4); sweat: ambulatory needs in hot conditions reach
# ~4 L/day (Sawka 2005 via the review), i.e. ~2.5 L/day above rest for a day on foot; a linear
# 0.15 L/h per MET above 1 (walking at 2.8 MET: 0.27 L/h, ~2.2 L over 8 h) is an ESTIMATE from
# that; the 2 L/h sweat ceiling (Anderson 1977) belongs to hard work in heat, not modelled.
# Death at 15 % of body water lost (Wolf 1958 via the review: ESTIMATE, 15-20 % quoted).
# Body water 60 % of mass (men) / 50 % (women): textbook fractions, ESTIMATE.
# Cross-check: 24 h without fluid with food, 18 men lost 2.12 % body mass (Adams 2020 Nutrients 12:2554).
WATER_RESTING_LOSS_KG_PER_DAY = 1.5
WATER_METABOLIC_KG_PER_DAY = 0.4
WATER_SWEAT_KG_PER_HOUR_PER_MET = 0.15
WATER_LETHAL_DEFICIT_FRACTION = 0.15
BODY_WATER_FRACTION = {'male': 0.60, 'female': 0.50}
FOOD_WATER_PER_KG = {               # USDA SR Legacy water g/100 g, SOURCED (167640: 85.5; 169804: 86.0; 169818: 60.7)
    'wild-blueberries': 0.855,
    'bush-cranberries': 0.860,
    'prairie-turnip': 0.607,
}
# Thirst (VAS mm): 24 h without fluid took thirst from 55 +/- 14 to 88 +/- 14 mm with 2.12 % body mass lost
# (~3.5 % of body water for a man): ESTIMATE 9.4 mm per 1 % body water. Base 30 mm ESTIMATE (Adams 2020:
# 34 +/- 23 mm over the 12 h after free rehydration). Relief: thirst falls within 2.5 min of drinking and
# returns toward baseline over the hour (Rolls 1980): 30 mm per kg drunk, fading with a 1 h half-time (ESTIMATE).
THIRST_BASE_MM = 30.
THIRST_MM_PER_PERCENT_BODY_WATER = 9.4
THIRST_RELIEF_MM_PER_KG = 30.
THIRST_RELIEF_HALF_TIME_S = 3600.
DRINK_SECONDS = 300.               # ASSUMPTION: one drinking act (at 0.15 L/min, up to 0.75 L)


def water_profile(sex):
    from water_body import WaterProfile
    return WaterProfile(body_water_kg=HADZA[sex]['mass_kg'] * BODY_WATER_FRACTION[sex],
                        resting_loss_kg_per_day=WATER_RESTING_LOSS_KG_PER_DAY,
                        metabolic_water_kg_per_day=WATER_METABOLIC_KG_PER_DAY,
                        sweat_kg_per_hour_per_met=WATER_SWEAT_KG_PER_HOUR_PER_MET,
                        activity_met=dict(ACTIVITY_MET), lethal_deficit_fraction=WATER_LETHAL_DEFICIT_FRACTION,
                        source_ref='Tipton & Montgomery 2025 Exp Physiol (losses, death via Wolf 1958); sweat slope and body-water fraction ASSUMPTION/ESTIMATE',
                        applicability='temperate rest and light work; no heat, cold or illness')


def food_water():
    from water_body import FoodWater
    return FoodWater(dict(FOOD_WATER_PER_KG), 'USDA SR Legacy 167640/169804/169818 water g per 100 g')


def initial_store_kcal(sex):
    """Fat mass x adipose energy. ARITHMETIC from Pontzer 2012 and Hall 2008."""
    body = HADZA[sex]
    return body['mass_kg'] * body['fat_fraction'] * ADIPOSE_KCAL_PER_KG


def food_energy():
    return FoodEnergy(dict(FOOD_KCAL_PER_KG), 'USDA SR Legacy 167640/169804/169818 energy per 100 g')


# ---- felt hunger -----------------------------------------------------------
# Scale: visual-analogue mm (0-100), SOURCED as the instrument's range (Flint 2000):
# 0 = 'not hungry at all'; the reading cannot go below it (no 'negative hunger'). Direction SOURCED (gastric content lowers
# hunger; hunger rises as the stomach empties). Every coefficient ASSUMPTION:
#  - baseline 70 mm with an empty gut: no source gives absolute VAS values.
#  - a 750 kcal preload (Sturm 2004) is assumed to pull hunger down about 50 mm
#    -> 0.0667 mm per kcal in the gut.
#  - deficit term 0.001 mm/kcal: no evidence found that hunger tracks the body's
#    energy deficit; kept near zero so a hungry-but-full person is not invented.
#  - noise (Oct 20 correction): Flint 2000's repeatability (CR 20-61 mm) is BETWEEN
#    TEST DAYS and so includes the body's day-to-day drift, which the sim's own
#    state already supplies; the moment-to-moment noise of reporting a feeling is
#    the within-minute figure: Bijur, Silver & Gallagher 2001 (Acad Emerg Med
#    8:1153; adult ED patients, pain VAS paired 1 min apart): 50 % of pairs within
#    2 mm, 90 % within 9 mm, 95 % within 16 mm -> per-rating sd ~5 mm (ESTIMATE:
#    pain scale, not appetite). Over a 5 s window: 5*sqrt(5) = 11.2 mm*sqrt(s).
#    (Was 33.5: sd 15 mm per window, three times too noisy for a moment.)
#  - recently absorbed energy lowers hunger: direction SOURCED (Sturm 2004: the
#    effect of a preload on hunger/fullness was energy-dependent at equal volume).
#    Gain 0.03 mm/kcal and a 3 h fade (EnergyProfile.recent_half_time_seconds)
#    are ASSUMPTION: 1,000 kcal absorbed in the last hours feels like -30 mm.
#  - fullness discomfort: direction SOURCED (fullness VAS rises with gastric
#    content, Sturm 2004 antral area r=+0.66). Comfortable gut load 900 kcal of
#    berries (about 1.5 kg, ~1.5 L: ASSUMPTION, a typical meal volume; energy
#    stands in for volume). Gain 0.1 mm/kcal above that (ASSUMPTION), so 500 kcal
#    over comfortable feels like +50 mm, comparable to hunger's range.
def hunger_profile(sex):
    return HungerSenseProfile(
        baseline_units=70., units_per_kcal_deficit=0.001, units_per_kcal_in_gut=0.0667,
        reference_store_kcal=initial_store_kcal(sex), noise_units_sqrt_seconds=11.2,
        comfortable_gut_kcal=900., units_per_kcal_over_full=0.1,
        units_per_kcal_recent=0.03, scale_min=0., scale_max=100.,
        tiredness_units_per_s=TIREDNESS_UNITS_PER_S,
        source_ref='Direction: Sepple&Read 1989, Sturm 2004; noise: Flint 2000. All coefficients ASSUMPTION',
        applicability='VAS-mm scale; linear form and coefficients are modelling assumptions, not measurements')


# ---- mind ----------------------------------------------------------------------
EYE_HEIGHT_M = 1.5                 # ESTIMATE: adult eye height ~ stature - 0.1 m; Hadza men ~1.62 m, women ~1.50 m (Marlowe 2010)
EYE_HEIGHT_NOTE = 'ESTIMATE: stature - 0.1 m, Hadza adults (Marlowe 2010 The Hadza, Table 5.1)'
TARGET_HEIGHT_PERSON_M = 1.0       # ESTIMATE: mid-body of a standing adult is what a look must reach
TARGET_HEIGHT_PLANT_M = 0.3        # ASSUMPTION: a low berry bush
EARSHOT_M = 30.                  # ASSUMPTION: a raised voice outdoors reaches ~30 m
TELL_SECONDS = 60.               # ASSUMPTION: saying what you remember seeing takes about a minute
# Social craving (Tomova et al. 2020, Nat Neurosci 23:1597): after 10 h without social contact,
# craving for company on a 0-100 VAS averaged 66.4 mm (SD 24.5; n = 40). Direction SOURCED, that one
# point ESTIMATE; the start level, linear rise and recovery in company are ASSUMPTIONS.
SOCIAL_CRAVING_BASE_MM = 10.                       # ASSUMPTION: felt want for company while in company
SOCIAL_CRAVING_RISE_MM_PER_S = (66.4 - 10.) / (10. * 3600.)   # ESTIMATE: 10 -> 66.4 mm over 10 h alone (Tomova 2020)
SOCIAL_CRAVING_RECOVERY_HALF_TIME_S = 3600.        # ASSUMPTION: in company the excess halves in an hour
COMPANY_M = 5.                                     # ASSUMPTION: another living person within 5 m is company
GIVE_SECONDS = 30.               # ASSUMPTION: one handing-over
WANDER_M = 100.                  # ASSUMPTION: one bout of walking off in a direction of one's own, when nothing is known
MIND_PRIOR_ACTIVATION = -4.      # ASSUMPTION: curiosity as a never-fading pseudo-memory; a lone memory of an option
                                 # falls below it after ~3,000 decision opportunities (d = 0.5: about ten days), so a
                                 # bad try is retried later. (-1.5 let curiosity outrank most of yesterday's memories:
                                 # every option read as untried and a man chose at random until he died of thirst.)
MIND_MAP_MERGE_M = 5.            # ASSUMPTION: same kind seen within 5 m of a remembered place is that place
MIND_WALK_ERROR_FRACTION = 0.    # ASSUMPTION: perfect path integration until a sourced error figure replaces it
MIND_TURN_ERROR_FRACTION = 0.    # ASSUMPTION: as above


def social_profile():
    from social_craving import SocialCravingProfile
    return SocialCravingProfile(SOCIAL_CRAVING_BASE_MM, SOCIAL_CRAVING_RISE_MM_PER_S, SOCIAL_CRAVING_RECOVERY_HALF_TIME_S,
                                COMPANY_M, 100.,
                                source_ref='Tomova et al. 2020 Nat Neurosci 23:1597 (66.4 mm VAS craving after 10 h isolation); rest ASSUMPTION',
                                applicability='VAS-mm want for company; linear rise and exponential recovery are modelling assumptions')


def mind_profile(curiosity=10., foresight_steps=1, foresight_discount=0., look_seconds=0.):
    """ACT-R defaults d=0.5, s=0.25 SOURCED. Mismatch penalty, curiosity seed and
    attention window ASSUMPTION. Curiosity is per person (temperament) and is the
    only thing that makes an untried option attractive. Cognitive map: merge
    radius, believed sight range and dead-reckoning error ASSUMPTION (error 0
    until sourced; see MIND_MAP_MERGE_M)."""
    return MindProfile(decay=0.5, noise_scale=0.25, mismatch_penalty=-0.05, default_value=curiosity,
                       attention_seconds=5., foresight_steps=foresight_steps, foresight_discount=foresight_discount,
                       look_seconds=look_seconds, merge_m=MIND_MAP_MERGE_M, sight_m=SIGHT_RANGE_M if look_seconds else 0.,
                       prior_activation=MIND_PRIOR_ACTIVATION if look_seconds else None,
                       walk_error_fraction=MIND_WALK_ERROR_FRACTION, turn_error_fraction=MIND_TURN_ERROR_FRACTION,
                       source_ref='ACT-R defaults d=0.5 s=0.25 (Anderson&Lebiere; PyIBL); rest ASSUMPTION',
                       applicability='IBL on felt-hunger outcomes in VAS mm; decay per decision opportunity')


LEDGER_ROWS = [
    ('sourced_profiles.py', 'henry_bmr_kcal_per_day', '16.0W+545 / 14.2W+593 / 13.1W+558 / 9.74W+694', 'SOURCED', 'Henry 2005 PHN 8(7A) Table 12, Oxford BMR kcal/day, M18-30/M30-60/F18-30/F30-60'),
    ('sourced_profiles.py', 'HADZA', '50.9 kg 13.5% fat (men); 43.4 kg 20.9% fat (women)', 'SOURCED', 'Pontzer et al. 2012 PLoS ONE 7(7):e40503 Table 1'),
    ('sourced_profiles.py', 'ADIPOSE_KCAL_PER_KG', '7700', 'SOURCED', 'Hall 2008 Int J Obes 32:573 (3500 kcal/lb rule; overestimates for lean bodies)'),
    ('sourced_profiles.py', 'ACTIVITY_MET', 'idle 1.0, asleep 1.0, collect 2.8, eat 1.5, walk 2.8, walk-load 4.0, walk-heavy-load 4.5, turn 1.3', 'SOURCED', '2024 Adult Compendium codes 07021, 07030, 04150, 13030, 17152, 17016, 17018, 07040 (turn is an ESTIMATE)'),
    ('sourced_profiles.py', 'WALK_SPEED_M_S / TURN_RADIANS_S', '1.0 m/s / 1.5 rad/s', 'ESTIMATE', 'speed inside Compendium 17152 band (3.2-3.9 km/h); turning rate assumed'),
    ('sourced_profiles.py', 'SIGHT_RANGE_M / SIGHT_FEW_BELOW_KG', '120 m / 20 kg', 'ASSUMPTION', 'open flat ground, daylight, no screening; amount buckets'),
    ('sourced_profiles.py', 'MIND_PRIOR_ACTIVATION', '-4', 'ASSUMPTION', 'curiosity as a never-fading pseudo-memory in every blend; one memory of an option fades below it after ~3,000 opportunities (~10 days), so exploration returns; was -1.5, which outranked most day-old memories'),
    ('sourced_profiles.py', 'MIND_MAP_MERGE_M', '5 m', 'ASSUMPTION', 'cognitive map: a sighting of the same kind within 5 m of a remembered place is that place'),
    ('sourced_profiles.py', 'MIND_WALK_ERROR_FRACTION / MIND_TURN_ERROR_FRACTION', '0 / 0', 'ASSUMPTION', 'dead-reckoning error scale per own walk/turn; 0 = perfect path integration until sourced (Loomis 1993 / Etienne & Jeffery 2004 give the mechanism, not a flat-ground figure we adopted)'),
    ('sourced_profiles.py', 'WATER_RESTING_LOSS_KG_PER_DAY / WATER_METABOLIC_KG_PER_DAY', '1.5 / 0.4', 'ESTIMATE', 'losses SOURCED as review figures, metabolic water a mid-range estimate: Tipton & Montgomery 2025 Exp Physiol review: skin ~0.5, breath ~0.5, urine min ~0.5 L/day; metabolic water 350-500 mL/day'),
    ('sourced_profiles.py', 'WATER_SWEAT_KG_PER_HOUR_PER_MET', '0.15', 'ESTIMATE', 'linear with MET above 1: walking 2.8 MET -> 0.27 L/h, ~2.2 L over a day on foot, matching ~4 L/day ambulatory needs in heat (Sawka 2005 via Tipton 2025); was 0.4, which killed a woman in six hours of walking'),
    ('sourced_profiles.py', 'WATER_LETHAL_DEFICIT_FRACTION / BODY_WATER_FRACTION', '0.15 / 0.60 M 0.50 F', 'ESTIMATE', 'death at 15-20 % body water lost (Wolf 1958 via Tipton 2025); textbook body-water fractions'),
    ('sourced_profiles.py', 'FOOD_WATER_PER_KG', '0.855 / 0.860 / 0.607', 'SOURCED', 'USDA SR Legacy 167640 wild blueberries, 169804 bush cranberries, 169818 prairie turnip, water g per 100 g'),
    ('sourced_profiles.py', 'THIRST_BASE_MM / THIRST_MM_PER_PERCENT_BODY_WATER', '30 / 9.4', 'ESTIMATE', 'Adams 2020 Nutrients 12:2554: thirst VAS 55->88 mm over 24 h without fluid with 2.12 % body mass lost (n=18 men); 34 mm after free rehydration'),
    ('sourced_profiles.py', 'THIRST_RELIEF_MM_PER_KG / THIRST_RELIEF_HALF_TIME_S', '30 mm per kg / 1 h', 'ESTIMATE', 'Rolls 1980 Am J Physiol 239:R476: thirst falls within 2.5 min of drinking and returns toward baseline over the hour'),
    ('embodied_actions.py', 'DRINK_KG_PER_S / OVERDRINK_KG / DRINK_SECONDS', '0.15 L/min / 0.3 kg / 300 s', 'ESTIMATE', 'first drink ~0.37 L in 2.5 min (Rolls 1980); 1.46 L in 30 min when deprived (Adams 2020); overdrink cap assumed'),
    ('sourced_profiles.py', 'EYE_HEIGHT_M / TARGET_HEIGHT_PERSON_M / TARGET_HEIGHT_PLANT_M', '1.5 / 1.0 / 0.3 m', 'ESTIMATE', 'eye ~ stature - 0.1 m (Hadza adults ~1.5-1.6 m, Marlowe 2010); mid-body target; low bush (ASSUMPTION)'),
    ('sourced_profiles.py', 'EARSHOT_M / TELL_SECONDS', '30 m / 60 s', 'ASSUMPTION', 'raised voice outdoors; one saying of remembered places'),
    ('embodied_actions.py', 'GIVE_REACH_M / GIVE_PORTION_KG / GIVE_SECONDS', '1.5 m / 1 kg / 30 s', 'ASSUMPTION', 'arm\'s length; one handing-over passes up to a kilogram'),
    ('sourced_profiles.py', "ACTIVITY_MET['give']", '1.5', 'ESTIMATE', 'standing, light handling'),
    ('sourced_profiles.py', 'SOCIAL_CRAVING_RISE_MM_PER_S', '(66.4-10)/10 h', 'ESTIMATE', 'Tomova 2020 Nat Neurosci 23:1597: social craving VAS 66.4 mm (SD 24.5) after 10 h isolation, n=40; direction SOURCED'),
    ('sourced_profiles.py', 'SOCIAL_CRAVING_BASE_MM / RECOVERY_HALF_TIME_S / COMPANY_M', '10 mm / 1 h / 5 m', 'ASSUMPTION', 'start level in company, recovery in company, and what counts as company (ESM "with others" = same place)'),
    ('sourced_profiles.py', 'WANDER_M', '100 m', 'ASSUMPTION', 'one bout of walking in a self-chosen direction; direction from the person\'s own stream'),
    ('sourced_profiles.py', "ACTIVITY_MET['talk']", '1.5', 'ESTIMATE', 'Compendium standing-talking band 1.3-1.8'),
    ('mind_ibl.py', 'abandoned walk credit', '0.5 of planned distance', 'ASSUMPTION', 'a person who stopped partway has no better estimate'),
    ('sourced_profiles.py', 'MET x BMR scaling', '1 MET = 1 kcal/kg/h (RMR)', 'ESTIMATE', 'Compendium defines MET against RMR not BMR; small under-count'),
    ('sourced_profiles.py', 'ABSORPTION_HALF_TIME_S', '6000 s (100 min)', 'ESTIMATE', 'Tougas 2000 normal limits 90/60/10% retained at 1/2/4 h (123 adults); reference T1/2 ~100 min (Dickman et al. via BJRS review); one first-order lag stands in for emptying+absorption'),
    ('sourced_profiles.py', 'FOOD_KCAL_PER_KG', '610 / 550 / 1560', 'SOURCED', 'USDA SR Legacy 167640 wild blueberries, 169804 bush cranberries, 169818 prairie turnip, kcal per 100 g x10'),
    ('sourced_profiles.py', 'hunger baseline', '70 mm', 'ASSUMPTION', 'no absolute VAS value found'),
    ('sourced_profiles.py', 'hunger units_per_kcal_in_gut', '0.0667', 'ASSUMPTION', 'direction SOURCED Sepple&Read 1989, Sturm 2004; magnitude assumed (750 kcal -> -50 mm)'),
    ('sourced_profiles.py', 'hunger units_per_kcal_deficit', '0.001', 'ASSUMPTION', 'no evidence hunger tracks body energy deficit; kept near zero'),
    ('sourced_profiles.py', 'fullness comfortable_gut_kcal / gain', '900 kcal / 0.1 mm per kcal over', 'ASSUMPTION', 'direction SOURCED Sturm 2004 (fullness VAS vs antral area r=+0.66); threshold ~1.5 L meal volume and gain assumed; energy stands in for volume'),
    ('sourced_profiles.py', 'hunger units_per_kcal_recent / recent half-time', '0.03 mm per kcal / 3 h', 'ASSUMPTION', 'direction SOURCED Sturm 2004 (energy-dependent preload effect at equal volume); gain and fade assumed'),
    ('sourced_profiles.py', 'SLEEP_H_MEAN / SLEEP_L_MEAN / SLEEP_AMPLITUDE', '0.67 / 0.17 / 0.12', 'ESTIMATE', 'two-process model thresholds as commonly reported from Daan, Beersma & Borbely 1984 (amplitude 0.12 quoted by the UZH model page); cross-checked against derived onset/wake levels 0.62/0.093; 1984 table not opened'),
    ('sourced_profiles.py', 'SLEEP_PEAK_CLOCK_SECONDS', '04:00', 'SOURCED', 'Process C maximum at 4 h, minimum at 16 h (Manca 2016 citing Daan et al. 1984)'),
    ('sourced_profiles.py', 'INITIAL_S_JUST_WOKEN', '0.093', 'ARITHMETIC', 'S at waking under a 16/8 schedule with the reference kinetics (Manca 2016)'),
    ('sourced_profiles.py', 'TIREDNESS_UNITS_PER_S', '100', 'ASSUMPTION', 'linear map of Process S to a 0-100 felt tiredness; direction from the two-process model'),
    ('sourced_profiles.py', 'LEAN_RESERVE_KCAL_PER_KG', '343 (24,000/70)', 'ARITHMETIC', 'Cahill & Owen 1968 Table 1 protein reserve 24,000 kcal for a 70 kg man; death when fat + lean reserve are spent'),
    ('sourced_profiles.py', 'hunger noise', '11.2 mm*sqrt(s)', 'ESTIMATE', 'Bijur 2001 Acad Emerg Med 8:1153 pain VAS paired 1 min apart: 95% within 16 mm -> sd ~5 mm per rating over a 5 s window (pain scale stands in for appetite; Flint 2000 CR is between days)'),
    ('sourced_profiles.py', 'mind decay/noise', '0.5 / 0.25', 'SOURCED', 'ACT-R defaults (Anderson & Lebiere), used by PyIBL and Frontiers 2012'),
    ('sourced_profiles.py', 'mind foresight steps/discount', '3 / 0.7 (scene default)', 'ASSUMPTION', 'an action is valued over the next 3 felt changes, geometrically discounted; no causal attribution'),
    ('sourced_profiles.py', 'mind mismatch/curiosity/attention', '-0.05 / 10 mm / 5 s', 'ASSUMPTION', 'modelling choices; curiosity per temperament'),
]
