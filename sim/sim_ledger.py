"""The constants ledger for the people-sim on Land v2: every number the adapter and the sim add.

Same style as land/ledger.py. Tags:
  SOURCED    - a published measurement or formula; `source` holds the citation.
  ESTIMATE   - arithmetic from sourced numbers; `source` shows the arithmetic.
  ASSUMPTION - an openly listed guess; `source` says why no source exists.

Older numbers inside sim.py are tracked in constants_ledger.csv (many still UNTAGGED there). This
file holds only what the Land v2 test version added or replaced.
"""
from dataclasses import dataclass


@dataclass(frozen=True)
class Entry:
    value: object
    units: str
    tag: str
    source: str


L = {}
S, E, A = "SOURCED", "ESTIMATE", "ASSUMPTION"
R2 = "research2/R2-wild-animals.md"
SURV = "Project doc research/2026-10-14-sim-survival-numbers.md"
MEAT = "Project doc research/2026-10-14-sim-pass2-energy-and-meat.md"


def add(name, value, units, tag, source):
    assert tag in (S, E, A), tag
    assert name not in L, f"duplicate ledger entry {name}"
    L[name] = Entry(value, units, tag, source)


def get(name):
    return L[name].value


def table():
    return [(k, e.value, e.units, e.tag, e.source) for k, e in sorted(L.items())]


# ===== unified hunting (Oct 16): observations separated from transfer assumptions =====
HILL87 = "Hill et al. 1987, Table 1, https://content.csbs.utah.edu/~hawkes/Hill_al87ForagingAcheOFT.pdf"
HILL03 = "Hill, McMillan & Farina 2003, Tables 1 and 3, https://doi.org/10.1046/j.1523-1739.2003.01135.x"
add("hunt.observed_foraging_kcal_h", 1253.0, "kcal/h including processing", S,
    HILL87 + ": men's forest FORAGING, including gathered foods; NOT a meat-only hunting measurement.")
add("hunt.reference_kcal_h", 1253.0, "kcal/h at reference biomass", A,
    "Provisional transfer of hunt.observed_foraging_kcal_h to hunting alone. Different dates, foods, weapons "
    "and ecosystems; not a validated spear return. Replaces the handoff's 1339 pre-processing proxy.")
add("hunt.work_hours", 7.0, "h per full worker-day", A,
    "Whole-day model retained from the handoff; seven hours is a provisional time budget for any hunter. "
    "Water walking and fitness reduce it. Replace with the planned explicit hours budget.")
add("hunt.handling_kcal_h", 5323.0, "kcal/h after encounter", A,
    "Provisional universal search/handling ceiling, using the handoff's Hill 1987 white-lipped peccary "
    "post-encounter return as a stand-in. Not measured for these species or spear technology. Expected "
    "time cost only: whole carcasses remain lumpy and multi-day parties/carrying are not built.")
add("hunt.reference_area_km2", 600.0, "km2", S, HILL03 + ": area used for stock estimates in Table 3.")
add("hunt.reference_prey", (
    ("armadillo", 16329.6, 10879.0, 2863), ("capuchin", 16320.0, 1536.0, 668),
    ("coati", 8208.0, 672.0, 192), ("collared_peccary", 7272.0, 473.0, 29),
    ("guan", 3956.4, 50.0, 63), ("paca", 2904.3, 4362.0, 651),
    ("tegu", 2016.0, 336.0, 146), ("brocket_deer", 1848.0, 645.0, 25),
    ("white_lipped_peccary", 1507.5, 1245.0, 50), ("tapir", 654.0, 2301.0, 13),
), "(taxon, estimated stock, harvested kg, harvested individuals)", S, HILL03)
add("hunt.biomass_conversion", "sum(stock / 600 * harvested_kg / harvested_individuals)", "kg/km2", E,
    "Uses reported STOCK populations (group sizes already applied); do not mistake group density for "
    "individual density. Harvested mean mass stands in for living mean mass; that transfer is an assumption.")
add("hunt.response_rule", "search + handling time; energy-weighted Poisson kills", "rule", A,
    "Search time per kcal scales inversely with live biomass density. Handling time per kcal stays fixed. "
    "Fit search time algebraically at the observational anchor, never to population outcomes. "
    "Allocate one day's expected energy across all available prey, then draw kills independently. "
    "Cap each count at real availability. Existing fear, skill and weapon transfers remain assumptions.")
add("hunt.small_mass_proxy", "energy / game.kcal_per_kg_live", "live kg", A,
    "Small-game energy stocks use the existing warm-game live-mass conversion until per-species groups "
    "replace them. Whole kills use each cell's capacity-weighted mean energy per animal. Regrowth and "
    "movement still operate on fractional energy stocks; this is not route B individual animals.")
add("forage.person_days_per_worker_day", 3.4, "person-days/day", A,
    "Existing plant collection yield, now labelled. 3.4 x 2450 = 8330 kcal before existing tool/skill/fitness "
    "factors. Not established by the Ache mixed-diet returns; left unchanged pending plant-work research.")
add("forage.memory_visits", 24, "visits retained per person", A,
    "Bounded working record, matching the existing event-cue history length. Not a measured human memory "
    "capacity. Only actual visits enter it; the most recent retained visit informs a site's expected return.")
add("forage.travel_m_per_day", 20000.0, "metres per full work-day", A,
    "Reuses physics.TREK_KM_PER_DAY's 20 km estimate as a temporary flat-ground travel budget for gathering. "
    "Round trip / this budget consumes a work-day fraction before collecting. Not an independently measured "
    "gathering speed; terrain, loads, processing, energy and the shared hourly account remain unfinished.")
add("forage.choice_rule", "personal last return or exploration", "rule", A,
    "Compare remembered food per collecting-day after current round-trip time. Curiosity is used directly "
    "as the probability of exploring an unremembered reachable cell; without remembered positive returns "
    "explore if possible. Unknown yield is an optimistic own-capacity hypothesis, not supplied world truth. "
    "Neither this probability nor task-score comparability is measured psychology. No tuning to survival "
    "or invention outcomes. Retained memories do not refresh, predict seasons or transmit themselves.")


# ===== energy unit =====
add("kcal_per_person_day", 2450.0, "kcal", E,
    "Sim food unit (1.0 = one adult day). Master build plan L4 and " + MEAT + ": about 2,450 kcal per "
    "person per day for a working adult; the all-ages band average of about 1,900 is reached through "
    "eat_need (children 0.4 to 0.7).")

# ===== body fat store (replaces the free +0.5 food, decision D1) =====
add("fat_kcal_per_kg", 7700.0, "kcal/kg", S,
    "Energy in 1 kg of body fat, about 7,700 kcal (3,500 kcal/lb, Wishnofsky 1958); used in design 21 "
    "and audit 35 row 13.")
add("adult_mass_kg", 55.0, "kg", A,
    "Typical adult forager body mass. No forager body-mass table was read this pass; 50 to 80 kg is the "
    "range used in " + MEAT + " (protein ceiling at 50 to 80 kg). Lower half chosen for lean foragers.")
add("start_fat_frac", 0.12, "fraction of body mass", A,
    "Mobilisable body fat at the start, 12% of body mass. Kelly 2013 (via design 21) says Ju/'hoansi are "
    "thin and hungry all year; no measured fat percentage was read. Gives 55 x 0.12 x 7,700 / 2,450 = "
    "about 20.7 adult days.")
add("max_fat_frac", 0.25, "fraction of body mass", A,
    "Upper limit of fat a body stores from eating above need. No forager source read; well-fed adults "
    "rarely exceed this. 55 x 0.25 x 7,700 / 2,450 = about 43 adult days.")
add("start_fat_spread", 0.25, "fraction (+/-)", A,
    "Founders' fat differs person to person by up to +/-25% around the start value (uniform). No source.")
add("extra_eat_frac", 0.5, "fraction of daily need", A,
    "How much more than their need a person eats on a day when food is there and they are below the fat "
    "limit (gut capacity and appetite). No source read; design 21 says intake above need adds to fat in "
    "autumn but gives no daily ceiling.")
add("fat_store_efficiency", 0.8, "fraction", A,
    "Share of surplus food energy that ends up as body fat (the rest is the cost of making fat). "
    "Textbook figures are about 75 to 85%; not read from a source this pass.")
add("newborn_fat_frac", 0.15, "fraction of body mass", A,
    "Fat at birth, about 15% of a 3.4 kg newborn = 0.5 kg = about 1.6 adult days. Taken from the mother's "
    "store (audit 35 row 14). Newborn mass and fat share not read from a source this pass.")
add("newborn_mass_kg", 3.4, "kg", A, "Typical newborn mass; not read from a source this pass.")

# ===== wild plant food on the land =====
add("forage_standing_days", 60.0, "days", A,
    "Mean time an edible plant crop stays on the plant unpicked (berries drop, seed shatters, roots "
    "toughen). Turns a yearly crop into a standing stock that rises in the growing months and fades "
    "after. No source read; berry and seed seasons of one to three months (R1) bracket it.")
add("forage_growth_by_gdd", True, "rule", A,
    "The yearly plant crop ripens month by month in proportion to that month's growing degree days "
    "above the land's 5 C base (clim_gdd_base_c, SOURCED in land/ledger_climate.py). A month with no "
    "degree days ripens nothing. The proportional rule itself is not sourced.")

# ===== game =====
add("game.kcal.bison", 210000.0, "kcal per animal", E,
    R2 + " 2.7: bison cow 180,000 to 240,000 kcal edible; midpoint 210,000. Used for both bison stand-ins.")
add("game.kcal.caribou", 76000.0, "kcal per animal", E, R2 + " 2.7: caribou bull 71,000 to 81,000; midpoint.")
add("game.kcal.elk", 155000.0, "kcal per animal", E, R2 + " 2.7: elk bull 153,000 / cow 157,000; mean.")
add("game.kcal.pronghorn", 30000.0, "kcal per animal", S, R2 + " 2.7: pronghorn male about 30,000.")
add("game.kcal.deer", 34000.0, "kcal per animal", E, R2 + " 2.7: white-tailed buck 41,000 / doe 27,000; mean.")
add("game.kcal.mule_deer", 48250.0, "kcal per animal", E, R2 + " 2.7: mule deer buck 55,000 / doe 41,500; mean.")
add("game.kcal.moose", 186000.0, "kcal per animal", E,
    R2 + " 2.7: moose bull 196,000 at 179 kg edible; cow 161 kg edible x 196,000/179 = 176,000; mean 186,000.")
add("game.kcal.hare", 600.0, "kcal per animal", E, R2 + " 2.7: snowshoe hare about 600 (dressing not measured).")
add("game.kcal.grouse", 300.0, "kcal per animal", A,
    "Grouse edible energy not found. A 0.55 kg bird with about 0.25 kg meat x 1,200 kcal/kg = 300. Bird mass "
    "and meat share are guesses.")
add("game.kcal.muskrat", 830.0, "kcal per animal", E,
    MEAT + ": muskrat 0.9 to 1.8 kg live (mid 1.35) x 40% edible (35 to 45%, unsourced there) x 1,535 kcal/kg "
    "(1,450 to 1,620) = about 830.")
add("game.kcal.duck", 950.0, "kcal per animal", E, R2 + " 2.7: mallard about 950 with skin.")
add("game.r.big_grazer", 0.14, "per year", E,
    R2 + " section 3A: bison r_max 0.11 (wild boreal) to 0.166 (protected); midpoint 0.14.")
add("game.r.browser", 0.27, "per year", S, R2 + " section 3A: moose 0.25 to 0.30, elk 0.27, caribou 0.26.")
add("game.r.small_game", 0.83, "per year", E,
    R2 + " section 3C: hare increase years lambda about 2.3 a year; r = ln 2.3 = 0.83.")
add("game.r.waterfowl", 0.30, "per year", A, "Duck growth rate not read; a mid-range bird value is guessed.")
add("game.spread_per_day", 0.05, "fraction per day", A,
    "Share of a cell's animals that move into the four neighbouring cells each day (applied every 5 days). "
    "Stands in for herd and individual movement until animals become real moving groups (decision E1). "
    "It is the only way animals return to a hunted-out cell: they must come from cells that still have them. "
    "No source; R2 2.6 home ranges (hare 6 to 10 ha, grouse 2 to 14 ha) and herd shifts between valleys "
    "say animals do move at this scale.")

# ===== fish =====
add("fish.edible_kcal_per_kg_round", 440.0, "kcal per kg of whole fish", E,
    MEAT + ": fillet 30 to 50% of round weight (mid 40%) x whitefish 1,000 to 1,340 kcal/kg (about 1,100) = 440.")
add("fish.r", 0.093, "per year", E,
    "Logistic growth whose best sustainable yield matches the land's lake yield: r = 4 x yield / standing "
    "stock = 4 x 2.3 / 99 = 0.093 (land ledger eco.fish.lake_yield_kg_ha_yr and lake_standing_kg_ha).")

# ===== wood =====
add("wood.kg_per_unit", 11.0, "kg", E,
    "One sim wood unit = one person's all-day carry: 20% of body mass (" + SURV + " 1.4) x 55 kg = 11 kg.")
add("start_wood_units", 10.0, "units", A,
    "Wood each band carries in at the start (audit 35 row 12: tagged as carried in). 10 units = 110 kg, "
    "about one carry load for each of ten adults.")

# ===== placement and the map =====
add("bands", 10, "count", A, "Number of founding bands, kept from the old CFG. Decision 3 asks for bands "
    "spread far apart; the count itself was never decided.")
add("band_size", (20, 40), "people", A, "Founding band size range as decided for this test version "
    "(master plan decision 3 says 30 to 40; band sizes of 20 to 50 are " + SURV + " 5.4).")
add("camp_max_slope_deg", 20.0, "degrees", A, "A camp needs ground flatter than this; kept from the old map rule.")
add("camp_max_water_frac", 0.5, "fraction", A, "A camp cell must be at least half dry land.")
add("place_max_tries", 200000, "tries", A, "Placement stops after this many random candidate cells; "
    "it then reports how many bands fit instead of hanging (audit 35 row 45). Spacing is never shrunk.")
add("winter_temp_c", 0.0, "C", A,
    "A camp is in the cold season while its monthly mean temperature is below 0 C (water freezes, "
    "plants dormant). Same threshold the land uses for snow months (land clim snow rule).")
add("fertility_npp_ref", 2000.0, "g/m2/yr", A,
    "Farming only (not reached at the start): ground fertility 0..1 = NPP / 2000. Placeholder until the "
    "farming numbers (research sim-pass3-farming-numbers) are wired; 2000 is near the top of the land's NPP.")

# ===== water hauling =====
add("action.time_scope", "one work-day shared by drinking trips and the selected work task", "rule", A,
    "Accounting foundation, not a complete 24-hour schedule. Today's paid water journeys precede other work. "
    "An exhausted account permits no task output or practice. Fractions retain existing provisional rates. "
    "Camp moves, sleep, care, processing and interruptions still need integration; some legacy task outputs "
    "are not yet proportional to partial work time. Water-first ordering and automatic kin help remain "
    "choice-model shortcuts, not measured or fully individual voluntary behaviour.")
add("water.drink_l_day", 2.5, "L per person per day", S, SURV + " 1.1: drinking need 2.5 L (more in heat or hard work).")
add("water.carry_l", 11.0, "L per trip", E,
    "Safe all-day carry 20% of body mass (" + SURV + " 1.4) x 55 kg = 11 kg = 11 L, in the water container "
    "known at start (decision C4).")
add("water.march_km_day", 32.0, "km per day", A,
    "Retained provisional transfer: R9 cites a 32-km military march in 8 h at 4 km/h, US Army FM 21-18 (1990). "
    "That is not an established water-carrying budget for every adult, child, load and terrain. Original "
    "calibration/applicability not verified here. Trip time = 2 x distance / 32 km; value unchanged by audit.")
add("thirst_overrides", True, "rule", A,
    "A person who went without water yesterday goes for water today, whatever else they planned. Reason: "
    "people die of thirst in about 3 days but of hunger in weeks (" + SURV + " 1.3 and 2.2). The rule is "
    "not itself sourced.")

# ===== walking to water (drinking is not work) =====
add("walk_min_age", 3.0, "years", A,
    "Children from about 3 walk to water with the band; younger ones are carried water by kin. No source read.")
add("walk_min_health", 0.1, "sim health 0..1", A,
    "Below this a person cannot walk to water and needs it carried (working needs 0.25, an older sim threshold). No source.")

# ===== cold night physics for the firewood choice =====
add("cold.met_w_m2", 58.2, "W/m2 per met", S, "1 met = 58.2 W/m2, ASHRAE Standard 55 / ISO 7730 definition.")
add("cold.sleep_met", 0.7, "met", S, "Sleeping 0.7 met, ASHRAE Standard 55 activity table.")
add("cold.clo_m2k_w", 0.155, "m2 K/W per clo", S, "1 clo = 0.155 m2 K/W, ISO 9920 definition.")
add("cold.height_m", 1.65, "m", A, "Adult height for the Du Bois surface area (Du Bois and Du Bois 1916 formula); height not sourced for foragers.")
add("cold.skin_c", 33.0, "C", A,
    "Mean skin temperature held at 33 C (thermal-comfort value). Ignores cooling of the skin in the cold, so the "
    "heat loss is an upper bound. Not read from a source this pass.")
add("cold.clo_clothed", 2.5, "clo", A, "Sewn hide winter clothing and bedding; heavy winter ensembles are about 2 to 3 clo in ISO 9920 tables (not read this pass).")
add("cold.clo_unsewn", 1.0, "clo", A, "A hide robe or wrap without sewn clothing. Guess.")
add("cold.clo_air", 0.7, "clo", A, "Insulation of the still air layer around the body, about 0.7 clo (ISO 9920 style value, not read this pass).")
add("cold.core_c", 37.0, "C", S, "Normal core temperature 37 C.")
add("cold.hypothermia_c", 35.0, "C", S, SURV + " 4.1: hypothermia under 35 C core.")
add("cold.tissue_j_kg_k", 3470.0, "J/(kg K)", A, "Mean specific heat of body tissue, 3.47 kJ/kg/K, the standard thermal-physiology value; not read from a source this pass.")
add("cold.lethal_weighting", "night hours / hours to hypothermia", "rule", A,
    "When the night is lethal without fire and tonight's wood is not on hand, gathering wood scores as the best food "
    "task times this ratio. The form of the comparison is not sourced.")

add("mother_age_gap", (16, 44), "years", A,
    "Founders arrive as families: a founding child's mother is a founding woman 16 to 44 years older (the sim's "
    "own fertile ages, 16 to 44). Without this the founding children had no kin to carry water or share food.")

# ===== warm-climate game (land eco.game entries added Oct 15) =====
add("game.kcal_per_kg_live", 405.6, "kcal per kg live mass", E,
    R2 + " 2.7: boneless meat 0.338 of whole weight (mule deer) x 1,200 kcal/kg venison (USDA) = 405.6. Applied to "
    "all warm-climate game mixes as a stand-in (no edible-yield data for those animals).")
for _sp, _kg, _why in (("savanna_herbivore_mix", 100.0, "representative mass used in the land ledger"),
                       ("dry_forest_ungulate_mix", 40.0, "representative mass used in the land ledger"),
                       ("wet_forest_ungulate_mix", 40.0, "representative mass used in the land ledger"),
                       ("forest_game_mix", 2.5, "representative mass used in the land ledger"),
                       ("dorcas_gazelle", 15.0, "Cooke et al. 2016 (land ledger)")):
    add(f"game.kcal.{_sp}", _kg * 405.6, "kcal per animal", E, f"{_kg} kg ({_why}) x 405.6 kcal/kg live.")

# ======================================================================================================
# ===== big game as moving herds (route A, Oct 15): herds.py and the herd hunting in sim.py =====
# ======================================================================================================
FEIS_ELK = "Innes 2011, FEIS Cervus elaphus, https://research.fs.usda.gov/feis/species-reviews/ceel"
FEIS_MOOSE = "Innes 2010, FEIS Alces americanus, https://research.fs.usda.gov/feis/species-reviews/alam"
FEIS_WTD = "Innes 2013, FEIS Odocoileus virginianus, https://research.fs.usda.gov/feis/species-reviews/odvi"
FEIS_MULE = "Innes 2013, FEIS Odocoileus hemionus, https://research.fs.usda.gov/feis/species-reviews/odhe"
FEIS_PRONG = "Howard 1995, FEIS Antilocapra americana, https://research.fs.usda.gov/feis/species-reviews/anam"
FEIS_CARIBOU = "Luensmann 2007, FEIS Rangifer tarandus, https://research.fs.usda.gov/feis/species-reviews/rata"
MEAGHER = "Meagher 1973, The Bison of Yellowstone National Park, NPS Sci. Monogr. 1, ch. 4, https://npshistory.com/series/science/1/chap4.htm"
HARRIS = "Harris, Kauffman & Mills 2008, J. Wildl. Manage. 72:1143-1151, https://doi.org/10.2193/2007-277"
VANB = "Van Ballenberghe 1983, Alces 19:98-117, https://alcesjournal.scholasticahq.com/article/157051.pdf"
HEARD = "Heard 1990, Rangifer Special Issue 3:169-173, https://septentrio.uit.no/index.php/rangifer/article/download/851/814/3246"
CIUTI = "Ciuti et al. 2012, PLoS ONE 7:e50611, https://doi.org/10.1371/journal.pone.0050611"
RUMBLE = "Rumble, Benkobi & Gamo 2005, Intermountain J. Sci., https://arc.lib.montana.edu/ojs/index.php/IJS/article/view/1872/1534"
OCONNELL = "O'Connell, Hawkes & Blurton Jones 2024, PaleoAnthropology 2024(1):112-138, https://doi.org/10.48738/2024.iss1.1084"
MILKS = "Milks, Parker & Pope 2019, Scientific Reports 9:820, https://doi.org/10.1038/s41598-018-37904-w"
KELLY = ("Kelly 2013, The Lifeways of Hunter-Gatherers, Table 3-6, "
         "https://archive.org/details/robert-l.-kelly-the-lifeways-of-hunter-gatherers-the-foraging-spectrum-cambridge")

# ----- the species that live as herds (land eco.game groups big_grazer and browser)
HERD_SPECIES = ("bison_antiquus_standin", "bison_resident", "caribou", "woodland_caribou", "elk", "pronghorn",
                "savanna_herbivore_mix", "dorcas_gazelle", "moose", "deer", "mule_deer",
                "dry_forest_ungulate_mix", "wet_forest_ungulate_mix")
add("herd.groups", ("big_grazer", "browser"), "land game groups", A,
    "Big game (land groups big_grazer and browser) lives as moving herds (decision E1, route A chosen Oct 15). "
    "Small game, waterfowl and fish stay as per-cell stocks in land_adapter.py for now.")

# ----- body mass (live kg): sets food need (Kleiber) and daily range (Carbone); meat comes from game.kcal.*
for _sp, _kg, _tag, _src in (
        ("bison_antiquus_standin", 644.5, E, R2 + " 2.7: wild bison cow 473 kg, bull 816 kg; mean of the sexes."),
        ("bison_resident", 644.5, E, R2 + " 2.7: wild bison cow 473 kg, bull 816 kg; mean of the sexes."),
        ("caribou", 170.5, E, R2 + " 2.7: caribou bull 159 to 182 kg, midpoint. Cow mass not read, so this is high."),
        ("woodland_caribou", 170.5, E, R2 + " 2.7: caribou bull 159 to 182 kg, midpoint (cows not read)."),
        ("elk", 249.5, E, R2 + " 2.7: elk bull about 281 kg, cow 218 kg; mean."),
        ("pronghorn", 49.0, S, R2 + " 2.7: pronghorn male about 49 kg (female not read)."),
        ("moose", 469.0, E, R2 + " 2.7: moose bull 486 kg, cow 452 kg; mean."),
        ("deer", 83.0, E, R2 + " 2.7: white-tailed buck 100 kg, doe 66 kg; mean."),
        ("mule_deer", 66.4, E, R2 + " 2.7: boneless meat buck 24.8 / doe 20.1 kg, divided by the boneless share 0.338 "
         "of whole weight = 73.4 / 59.5 kg live; mean 66.4."),
        ("savanna_herbivore_mix", 100.0, A, "Representative mass used in the land ledger (eco.game.savanna)."),
        ("dry_forest_ungulate_mix", 40.0, A, "Representative mass used in the land ledger (eco.game.tropical_seasonal_forest)."),
        ("wet_forest_ungulate_mix", 40.0, A, "Representative mass used in the land ledger (eco.game.tropical_rainforest)."),
        ("dorcas_gazelle", 15.0, S, "Cooke et al. 2016 via the land ledger (eco.game.warm_desert)."),
):
    add(f"herd.{_sp}.mass_kg", _kg, "kg live", _tag, _src)

# ----- growth ceiling r_max (per year); births per female are worked out so full food gives exactly this
for _sp, _r, _tag, _src in (
        ("bison_antiquus_standin", 0.14, E, R2 + " 2.1: bison r 0.11 (wild Mackenzie wood bison, WRRB 2025) to 0.166 "
         "(protected herds, ln 1.18); midpoint 0.14 (same as game.r.big_grazer)."),
        ("bison_resident", 0.14, E, "Same as herd.bison_antiquus_standin.r_max."),
        ("caribou", 0.26, S, HEARD + ": mean intrinsic r of 6 reindeer and caribou populations 0.26 (0.21 to 0.29)."),
        ("woodland_caribou", 0.26, S, HEARD + " (as caribou)."),
        ("elk", 0.27, S, VANB + ": elk r_max 0.27 (Murphy 1963, as cited)."),
        ("pronghorn", 0.14, E, R2 + " 2.1: Alberta pronghorn grew 12 to 15% a year 2011 to 2017; r = ln 1.15 = 0.14, "
         "the upper end, used as the ceiling (an observed rate is a floor for r_max)."),
        ("moose", 0.275, E, VANB + ": moose r_max about 0.25 (far north) to 0.30 (centre of range); midpoint."),
        ("deer", 0.30, A, "Deer r_max is a KNOWN GAP (R2 gap 1). Set at the top of the measured cervid range (moose 0.25 to "
         "0.30, elk 0.27, caribou 0.26) because deer breed young and often carry twins (R2 2.4: 85 to 96% of does "
         "pregnant), so they should not be slower than the large cervids. The George Reserve herd (6 deer in 1928 to "
         "about 160 in 1933, McCullough 1979, listed in R2 gaps, not read) would imply about ln(160/6)/5 = 0.66; that "
         "must be read before it is used."),
        ("mule_deer", 0.30, A, "Same gap and reasoning as herd.deer.r_max."),
        ("savanna_herbivore_mix", 0.14, A, "No r_max read for warm-climate mixes; the northern big_grazer rate "
         "(game.r.big_grazer) is borrowed, as the per-cell game stock did before herds."),
        ("dorcas_gazelle", 0.14, A, "As herd.savanna_herbivore_mix.r_max (big_grazer rate borrowed)."),
        ("dry_forest_ungulate_mix", 0.27, A, "No r_max read; the northern browser rate (game.r.browser) is borrowed."),
        ("wet_forest_ungulate_mix", 0.27, A, "As herd.dry_forest_ungulate_mix.r_max (browser rate borrowed)."),
):
    add(f"herd.{_sp}.r_max", _r, "per year", _tag, _src)

# ----- yearly survival at full body condition, by class (calf in first year, yearling, adult female, adult male)
_ELK_SURV = (0.931, 0.998, 0.998, 0.87)
_ELK_SURV_SRC = (HARRIS + ": compiled elk calf survival 0.039 to 0.931 and yearling / prime cow 0.867 to 0.998; the "
                 "upper ends are used as full-condition values because r_max is also a best-condition rate. "
                 "Adult males: unhunted Isle Royale moose males 0.87 (" + FEIS_MOOSE + "), borrowed for all males; "
                 "elk bulls usually live under 10 years unhunted (" + FEIS_ELK + ").")
for _sp, _sv, _tag, _src in (
        ("elk", _ELK_SURV, E, _ELK_SURV_SRC),
        ("moose", (0.80, 0.95, 0.95, 0.87), E, VANB + ": a moose r of 0.35 needs adult survival about 0.95 and calf "
         "survival about 0.8 (best case); males: unhunted Isle Royale 0.87 (" + FEIS_MOOSE + ")."),
        ("caribou", (0.86, 0.96, 0.96, 0.96), E, FEIS_CARIBOU + ": calf mortality 14 to 77% in year one, adult natural "
         "mortality 4 to 16% a year; best ends used (0.86 calves, 0.96 everyone older). Sexes not split in the source."),
        ("woodland_caribou", (0.86, 0.96, 0.96, 0.96), E, "As herd.caribou.surv."),
        ("bison_antiquus_standin", _ELK_SURV, A, "Bison survival by age is a GAP (R2 gap 2); elk best-case values "
         "borrowed (the other large plains grazer with compiled rates)."),
        ("bison_resident", _ELK_SURV, A, "As herd.bison_antiquus_standin.surv."),
        ("deer", _ELK_SURV, A, "No full-condition deer survival read (mule deer fawn mortality averages 66%, " + FEIS_MULE +
         ", is an average with predators, not a best case); elk best-case values borrowed."),
        ("mule_deer", _ELK_SURV, A, "As herd.deer.surv."),
        ("pronghorn", _ELK_SURV, A, "Pronghorn survival not tabled (R2 gap 4; fawn survival 'high' on Alberta shortgrass, "
         + FEIS_PRONG + "); elk best-case values borrowed."),
        ("savanna_herbivore_mix", _ELK_SURV, A, "No survival read for warm-climate mixes; elk best-case values borrowed."),
        ("dorcas_gazelle", _ELK_SURV, A, "As herd.savanna_herbivore_mix.surv."),
        ("dry_forest_ungulate_mix", _ELK_SURV, A, "As herd.savanna_herbivore_mix.surv."),
        ("wet_forest_ungulate_mix", _ELK_SURV, A, "As herd.savanna_herbivore_mix.surv."),
):
    add(f"herd.{_sp}.surv", _sv, "per year: calf, yearling, adult F, adult M", _tag, _src)
add("herd.births_from_r_max", "derived", "rule", E,
    "Calves per adult female per year are not set by hand: herds.py solves for the number that makes a herd in full "
    "condition, with the full-condition survival above, grow at exactly the species' r_max (the ceiling). Births "
    "then fall in proportion to body condition, so growth can never pass r_max. The solved values are printed in "
    "the run log.")

RACEY_G = ("Racey et al. 1991, Rangifer Special Issue 7, "
           "https://septentrio.uit.no/index.php/rangifer/article/download/999/955/3817")
# ----- group size by season: herds merge up to `merge` and split above `split` (summer, winter)
for _sp, _gs, _tag, _src in (
        ("bison_antiquus_standin", (175, 480, 20, 50), S, MEAGHER + ": rut (summer) groups 19 to 480, mean 175; "
         "winter cow groups 10 to 50, mean 20."),
        ("bison_resident", (175, 480, 20, 50), S, MEAGHER + " (as above)."),
        ("elk", (7.2, 100, 100, 5000), A, FEIS_ELK + ": mean 7.2 in openings (2.5 in forest), nursery herds up to 100 "
         "in summer; largest herds in winter, migratory herds over 5,000. SOURCED: summer 7.2 and 100, winter split "
         "5,000. ASSUMPTION: winter herds merge up to 100 (no winter mean was read); openings value used everywhere."),
        ("moose", (1.6, 3, 1.6, 3), E, FEIS_MOOSE + ": 58% alone, 26% in twos, 16% in threes or more; mean = 0.58 x 1 + "
         "0.26 x 2 + 0.16 x 3 = 1.6 (taking 3+ as 3); a group above 3 splits. Rut gatherings not modelled."),
        ("deer", (7.0, 12, 7.0, 12), E, FEIS_WTD + ": family groups 2 to 12; merge to the midpoint 7, split above 12. "
         "Winter yards are crowds of groups, not one herd."),
        ("mule_deer", (7.0, 12, 7.0, 12), A, FEIS_MULE + " gives female family groups only in words; white-tailed "
         "deer sizes borrowed."),
        ("caribou", (7.2, 100, 100, 5000), A, "Caribou group size by season is a GAP (R2 gap 3); elk sizes borrowed."),
        ("woodland_caribou", (1.9, 3, 7.1, 50), E, RACEY_G + ": May to September 'average group size ... is less than "
         "two animals' (summer merge 1.9, so animals stay apart; summer split above 3 is the ASSUMPTION); October to "
         "April mean monthly group size 2.8 to 11.4 across six studies, midpoint 7.1; 'maximum group size seldom "
         "exceeds 50' (winter split)."),
        ("pronghorn", (7.0, 12, 7.0, 12), A, "Pronghorn group size is a GAP (R2 gap 4); deer sizes borrowed."),
        ("savanna_herbivore_mix", (7.2, 100, 100, 5000), A, "No group sizes read for warm-climate mixes; elk sizes "
         "(open-country grazer) borrowed."),
        ("dorcas_gazelle", (7.0, 12, 7.0, 12), A, "No dorcas gazelle group size read; deer sizes borrowed."),
        ("dry_forest_ungulate_mix", (7.0, 12, 7.0, 12), A, "No group sizes read; deer sizes borrowed (forest ungulates)."),
        ("wet_forest_ungulate_mix", (7.0, 12, 7.0, 12), A, "As herd.dry_forest_ungulate_mix.group."),
):
    add(f"herd.{_sp}.group", _gs, "animals: summer merge, summer split, winter merge, winter split", _tag, _src)
add("herd.winter_rule", "month mean below winter_temp_c", "rule", A,
    "A herd uses its winter group sizes while its block's monthly mean temperature is below 0 C (sim winter_temp_c). "
    "Warm worlds never reach winter, so they keep summer sizes all year.")
add("herd.split_merge_rule", "monthly", "rule", A,
    "Once a month, herds of one species in the same feeding block join while the joined herd stays at or below the "
    "season's merge size; a herd above the split size divides in two (each class split by a fair coin per animal). "
    "The sizes are sourced or borrowed (above); the rule itself is not.")
add("herd.start_size_draw", "1 + Poisson(merge size - 1)", "distribution", A,
    "Starting herd sizes scatter around the season's merge size. The spread shape is not sourced.")

# ----- birth timing
add("herd.birth_offset_days", 45.0, "days before the local warmest day", A,
    "Northern deer, elk, moose, caribou, bison and pronghorn give birth in late spring, in about the month that sits "
    "1.5 months before the warmest day (late May to June against a late-July peak). The FEIS reviews hold the exact "
    "calving dates; they were not tabled in R2 and not re-read this pass.")
add("herd.aseasonal_species", ("savanna_herbivore_mix", "dorcas_gazelle", "dry_forest_ungulate_mix",
                               "wet_forest_ungulate_mix"), "species", A,
    "Warm-climate mixes give birth spread evenly over the year (one twelfth of the yearly births each month). Many "
    "tropical ungulates breed all year, but no birth calendar was read for these stand-in mixes.")

# ----- daily range and fear
add("herd.elk_day_range_m", 2880.0, "m per day", E,
    RUMBLE + ": elk daytime movement 120 m/h outside hunting seasons; x 24 h = 2,880 m a day (assumes the daytime "
    "rate holds through the night).")
add("herd.day_range_mass_exp", 0.13, "exponent", S,
    "Day range of herbivores scales with body mass to the 0.13 power: Carbone et al. 2005, Am. Nat. 165:290-297, as "
    "quoted in Cid et al. 2020, Oikos, 'On the scaling of activity in tropical forest mammals', "
    "https://irdash.must.ac.ug/server/api/core/bitstreams/b0277698-6806-4488-986d-a746887932dd/content . Each "
    "species' daily range = 2,880 m x (mass / 249.5 kg)^0.13 (ESTIMATE).")
add("herd.fear_move_ratio", 1.87, "x daily range at full fear", E,
    RUMBLE + ": elk moved 162 to 224 m/h in hunting seasons vs 120 m/h before; 224 / 120 = 1.87 (upper end used at "
    "full fear; daily range x (1 + 0.87 x fear)).")
add("herd.vigilance_unhunted", 0.479, "share of time watching", S,
    CIUTI + ": elk group vigilance 47.9% in a national park in summer.")
add("herd.vigilance_hunted", 0.883, "share of time watching", S,
    CIUTI + ": 88.3% on public land in the hunting season. A herd at full fear watches this much.")
add("herd.cover_vigilance_ratio", 0.834, "ratio", E,
    CIUTI + ": vigilance 58.7% within 10 m of trees vs 70.4% over 500 m from trees; 58.7 / 70.4 = 0.834. Vigilance "
    "in a block = (unhunted + (hunted - unhunted) x fear) x (1 - 0.166 x tree cover).")
add("herd.fear_feed_loss", 0.20, "share of intake lost at full fear in the open", E,
    CIUTI + ": elk where people are busy (near roads) feed at least 20% less; the low end of that is used for a herd "
    "at full fear (vigilance 88.3%). Intake = full need x (1 - 0.20 x fear x (1 - 0.166 x tree cover)): the extra "
    "watching, and so the lost feeding, shrinks under trees by the same 58.7 / 70.4 ratio as vigilance "
    "(herd.cover_vigilance_ratio). The straight-line form is the ASSUMPTION. Not used: intake in proportion to "
    "time not watching, (1 - 0.883) / (1 - 0.479) = 22% of need at full fear, which starved every hunted herd in "
    "about two months in a test run, while hunted elk in the source survive the season (they feed more at night "
    "and in longer bouts).")
add("herd.fear_half_life_days", 30.0, "days", A,
    "How fast a frightened herd calms down is a KNOWN GAP (R2 gap 12; design 20). Ciuti's high vigilance is a "
    "hunting-season level, so fear should last weeks, not days or years; a 30-day half-life is a guess on that scale. "
    "The herd's memory of the place it was attacked fades at the same rate.")
add("herd.fear_on_kill", 1.0, "fear 0..1", A,
    "A kill puts the herd at full hunted-land alertness (vigilance 88.3%) at once; a failed stalk does the same when "
    "the herd notices the hunter, which happens with probability equal to its vigilance at that moment.")
add("herd.flee_radius", "physics.FORAGE_RADIUS_M", "m", A,
    "A frightened herd treats ground within the people's daily foraging radius (5.75 km, physics.py, SOURCED) of the "
    "place it was attacked as worth (1 - danger) of its food. The radius is the hunters' reach; using it for the "
    "animals' avoidance is the assumption.")

# ----- food for herds (density limit from food actually eaten)
add("herd.kleiber_exp", 0.75, "exponent", S,
    "Food need scales with body mass to the 0.75 power (Kleiber 1932, Hilgardia 6:315-353, "
    "https://doi.org/10.3733/hilg.v06n11p315). Lets species of different size share one food supply.")
add("herd.food_supply_rule", "land density x mass^0.75 / use_fraction", "rule", E,
    "The land's sourced animals per km2 (eco.game.<biome>.<group>.<species>) say how many animals the ground feeds "
    "where they were counted. Wild herbivores at such densities eat only part of what grows (herd.use_fraction), so "
    "each feeding block grows, per year, the food that density eats divided by that share (sum of density x "
    "mass^0.75 x 365 / 0.64). Herds then eat what is there: crowded ground runs down, condition falls, births and "
    "survival fall. Grazers (big_grazer) and browsers (browser) eat separate supplies.")
add("herd.use_fraction", 0.64, "share of yearly forage growth eaten at the land's density", E,
    "Native large mammal herbivores eat from about 1% (desert grassland) to about 64% (mesic grassland) of "
    "above-ground plant production: Detling 1988, 'Grasslands and savannas: regulation of energy flow and nutrient "
    "cycling by herbivores', in Pomeroy and Alberts (eds), Concepts of Ecosystem Ecology, Springer, pp. 131-154, as "
    "quoted in Joern and Raynor 2018, Grazer Ecology, Oxford Bibliographies, "
    "https://ars.usda.gov/ARSUserFiles/30123025/1.%20Joern-Raynor-2018-Grazer%20Ecology%20-%20Ecology%20-%20Oxford%20Bibliographies.pdf . "
    "The upper end is used: it gives the LEAST food per counted animal (a desert's 1% would give 64 times more), so "
    "herds can rise to at most about 1 / 0.64 = 1.56 times the land's counted density before food runs short. "
    "One value for every biome and both groups (ASSUMPTION within the ESTIMATE: no per-biome shares were read).")
add("herd.graze_down_days", 30.0, "days", A,
    "However many animals stand on a block, they can eat at most 1/30 of its standing food in a day: as forage gets "
    "sparse, each mouthful takes longer to find, so intake falls smoothly instead of running into a wall when the "
    "last plant is eaten. Without it, a herd a little over the winter's food eats the block bare and every animal "
    "starves in the same week (a test run with no hunting: moose 774, 970, then 4 in two years). The form "
    "(intake proportional to standing food when it is short, a Type I response) and the value are NOT sourced. "
    "A published half-saturation for grazing mammals exists (geometric mean about 86 g/m2, K = 4.9e4 x mass^0.20 "
    "kg/km2, n = 11; Mulder et al. 2013, 'Half-saturation constants in functional responses', arXiv:1305.5533, "
    "https://arxiv.org/pdf/1305.5533 , Table 1), but it is for bite rate while feeding, not food per day, and the "
    "sim's food is not in kg, so it was not used. 30 days is on the scale of a herd's own fat reserve "
    "(herd.reserve_days, 13 to 33 days).")
add("herd.food_follows_npp", "cell share = NPP / biome mean NPP", "rule", E,
    "Inside one game biome the land gives one density everywhere; the food for it is spread by the land's own net "
    "primary productivity (eco.npp_g_m2_yr), so herds find more to eat in productive valleys than on poor ridges. "
    "The biome's total stays exactly the sourced density x its area. That herbivore food rises with plant growth "
    "across ecosystems: McNaughton et al. 1989, Nature 341:142-144, https://doi.org/10.1038/341142a0 (the strict "
    "proportional form is the assumption).")
add("herd.hunted_survival_check", (0.55, 0.91), "yearly survival: hunted, unhunted", S,
    "CHECK only, never a target. Elk survive 55% a year where hunted vs 91% unhunted (New Mexico), " + FEIS_ELK +
    "; R2 table 2.9. Compared with the yearly share of herd animals people kill (run log).")
add("herd.block_cells", 8, "land cells (128 m) per side", A,
    "Herds feed on, and are counted in, blocks of 8 x 8 land cells (1.024 km square). A herd's daily range is 2 to "
    "3.5 km, so it can reach a fresh block every day. The block size is a resolution choice, not sourced.")
add("herd.food_growth_by_gdd", True, "rule", A,
    "Herd food grows month by month in proportion to growing degree days, the same rule as people's plant food "
    "(forage_growth_by_gdd). Months with no degree days grow nothing; herds live on what stands.")
add("herd.food_standing_cap_years", 1.0, "years of growth", A,
    "Standing food in a block is capped at one year's growth: old cured forage is gone by the next growing season. "
    "No source read on standing dead forage decay.")
add("herd.food_start", "two years of even grazing at the land density", "rule", A,
    "Food stocks start where two years of grazing by animals spread evenly at the land's density would leave them "
    "on the start day.")
add("herd.water_max_m", 6000.0, "m from fresh water", A,
    FEIS_PRONG + ": 95% of pronghorn within 6 km of water (Wyoming, SOURCED for pronghorn). Applied to every herd "
    "species as the farthest ground from fresh water a herd will feed on.")
add("herd.kleiber_basal_kcal", 70.0, "kcal per kg^0.75 per day", S,
    "Kleiber's mammal basal metabolic rate, about 70 kcal x kg^0.75 a day (Kleiber 1932, above; not re-read this pass).")
add("herd.field_metabolic_multiple", 2.0, "x basal", A,
    "Daily energy use of a free-living herd animal taken as twice basal. Not read from a source this pass.")
add("herd.fat_frac", 0.12, "fraction of body mass", A,
    "Body fat a well-fed herd animal can live on, borrowed from the people's start_fat_frac (no ungulate value read).")
add("herd.reserve_days", "fat_frac x mass x 7700 / (2 x 70 x mass^0.75)", "days of full need", E,
    "Days a herd can live on its own fat with no food, from fat_kcal_per_kg (7,700, SOURCED), herd.fat_frac and the "
    "two metabolic numbers above: elk 0.12 x 249.5 x 7,700 / (140 x 249.5^0.75) = 26 days; bison 33; dorcas 13.")
add("herd.fat_refill_intake", 2.0, "x daily need", A,
    "A herd below full fat eats up to twice its daily need when the ground and its fear allow; everything above need "
    "goes to fat, so fat refills at most at the rate it burns (one reserve-day a day), and the food for it comes out "
    "of the block. Fear (herd.fear_feed_loss) cuts this ceiling, so a frightened herd on good ground still keeps "
    "itself but fattens more slowly. Ruminants eat well above maintenance when forage is plentiful; the factor 2 is "
    "not sourced (it matches the refill rate the herds already had).")
add("herd.calf_need", 1.0, "x adult need", A,
    "Calves and yearlings are counted as eating a full adult share. Overstates calf need; no source read.")
add("herd.starvation_rule", "daily chance = share of need unmet after the fat is gone / days in month", "rule", A,
    "Once a herd's fat is used up, each animal's chance of starving that day is the share of the day's food need "
    "the herd could not find, divided by the days in the month (every class alike). A month of finding nothing "
    "kills about 63% (1 - e^-1); dead animals stop eating at once, so the rest get more. The form is not sourced.")
add("herd.start_condition", 1.0, "0..1", A, "Herds start the run in full body condition.")
add("herd.step_days", 7, "days", A,
    "A herd re-decides where to go, and is fed and counted, once every 7 days (staggered by herd id, so a seventh "
    "of the herds step each day); a herd a hunter has alarmed steps the very next day. On its step it may walk one "
    "day's range or sqrt(7) = 2.6 days' range in eight directions (the net drift of a 7-day wander that turns "
    "each day; a random walk drifts as the square root of its steps), or up to 7 days' range straight toward its "
    "remembered place for the month, and it eats the days since its last step. This is a computing time step, not a claim about animals: a full 220 km map "
    "can hold about 850,000 herds (tropical seed 1), which cannot all be stepped every day within the run-time "
    "budget on 2 cores. Design 34 (time-scale layering) moves far animal groups only at a 91-day season tick; "
    "7 days is much finer, finer than the viewer's 10-day frames. Checked against a run that steps every herd "
    "every day (herd totals by year, no people; see tests and the build notes).")
add("herd.content_stays", "full fat, fed, unafraid, nothing better remembered", "rule", A,
    "A herd at full fat that ate its full need at its last step, is not afraid and remembers no better place for "
    "this month stays where it is without searching. Marginal value theorem (Charnov 1976, Theoretical Population "
    "Biology 9:129-136, https://doi.org/10.1016/0040-5809(76)90040-X): a forager leaves a patch when its intake "
    "there falls below what it expects elsewhere; a herd already eating all it needs cannot do better by moving. "
    "Applying it as a hard rule (no look around at all) is the assumption; it also saves most of the computing in "
    "the tropics, where herds are many and mostly well fed.")
add("herd.memory_rule", "best place per month", "rule", A,
    "Each herd remembers, for each month of the year, the best feeding block it has stood in during that month "
    "(food per animal x feeding time x safety) and its value. Each day it weighs the eight blocks one day's walk "
    "away and a step toward the remembered place for this month, and walks to the best. Migration is never "
    "scripted: it appears only if remembered places beat the ground nearby. Starting memory is the start block.")
add("herd.migration_check_km", {"elk": (3, 150), "moose": (2, 94), "deer": (6, 89), "mule_deer": (2, 160),
                                "pronghorn": (8, 350), "caribou": (0, 1300)}, "km one way", S,
    "CHECKS only, never targets. " + FEIS_ELK + " (under 3 to over 150 km); " + FEIS_MOOSE + " (2 to 94 km); " + FEIS_WTD +
    " (6 to 89 km means); " + FEIS_MULE + " (2 to 160 km); " + FEIS_PRONG + " (8 to 350 km); " + FEIS_CARIBOU +
    " (up to 1,300 km).")
add("herd.detail_view", "reserved", "field", A,
    "Each herd keeps a spare field (detail seed, -1 now) for a later zoomed-in view that makes individual animals on "
    "demand. Nothing uses it yet.")

# ----- hunting real herds
add("hunt.big_kill_per_hunter_day", 0.0335, "large animals per hunter-day with a herd in sight", A,
    "KNOWN GAP: no kill rate for hand-spear or atlatl hunters was found (R2 gap 10; web searches this pass found none). "
    "Closest published figure, checked in the paper's full text (Oct 15): Hadza base camps, 1985-86, 'we recorded 56 "
    "large carcasses acquired by hunting and aggressive scavenging over 188 days of observations', with '8-10 active "
    "hunters living in those camps' = 56 / 188 / (8 to 10) = 0.030 to 0.037 per hunter-day, midpoint 0.0335 ("
    + OCONNELL + ", PDF https://paleoanthropology.org/ojs/index.php/paleo/article/download/1084/1085/4089 ). The same "
    "paper: late dry season 1985, '6-8 men in our camp took 31 large animals over 47 observation days' (0.08 to 0.11, "
    "a seasonal high), and 43 straight days with no big game in May-July 1986. These are BOW hunters and the count "
    "includes scavenged carcasses, so the figure is probably HIGH for spear hunters (R2: spear success should sit at "
    "or below bow stalking). Other figures: forager hunting trips kill anything on 16 to 75% of trips (" + KELLY +
    "); hand-thrown spears hit 58% at 5 m, 25% at 10 to 15 m, 0% at 25 m (" + MILKS + "). Used as: chance per "
    "hunter-day = 0.0335 x (1 - vigilance) / (1 - 0.479) at the herd x weapon factor x the hunter's working "
    "fitness. The same rate is used for every species (no data by prey size); for small tropical stand-ins "
    "(40 kg) that makes big-game hunting worth little.")
add("hunt.no_spear_ratio", 0.51, "x kill chance", E,
    KELLY + ": Ache meat per hunter-hour by hand 0.27 kg vs bow 0.53 kg; 0.27 / 0.53 = 0.51. Used only for hunters "
    "who do not know the spear.")
add("hunt.reach", "physics.FORAGE_RADIUS_M", "m", S,
    "Hunters find herds by sight within the sourced daily foraging radius (5.75 km, physics.py); scouts on a trek "
    "see herds within the same radius of where they stand. What they see goes into the band's memory.")
add("hunt.target_rule", "herd chosen in proportion to grown animals' meat", "rule", A,
    "A hunter picks a herd in reach in proportion to the meat on its grown animals (yearlings and adults; hunters "
    "strike at grown animals), the way gatherers pick patches in proportion to what is there. The animal killed is "
    "drawn in proportion to the grown classes.")
add("hunt.choice_scale", 3.6, "person-days per hunter-day", A,
    "People weigh a day after big game against a day after small game by expected meat. The old small-game rule "
    "(0.45 success x 8 person-days, untagged in constants_ledger.csv) sets the scale of the hunt score: a herd day "
    "worth 3.6 person-days scores like a full small-game day.")
add("hunt.sighting_stale", "min(1, (radius / (days since seen x daily range))^2)", "weight", E,
    "A remembered herd sighting counts in full until the herd could have walked out of the hunters' radius, then by "
    "the share of the area it could now be in that lies inside the radius (geometry from the herd's daily range).")
add("hunt.forget_weight", 0.05, "weight", A,
    "A remembered herd sighting is dropped once its staleness weight (hunt.sighting_stale) falls below 0.05: the "
    "band then gives it less than a 1 in 20 chance of still being in reach. Bookkeeping cut-off, not sourced; "
    "for an elk herd that is about 2,880 m a day: (5,750 / (days x 2,880))^2 < 0.05 after about 9 days.")
add("hunt.small_vs_big", "expected meat today", "rule", A,
    "A hunter in sight of a herd goes after it if its expected meat today (kill chance x meat per animal, "
    "averaged over the herds in sight by their meat) beats the expected small-game take under the old rule "
    "(0.45 x weapon and season factors x up to 8 person-days, limited by half the small game in the band's range "
    "shared among its hunters; old numbers untagged in constants_ledger.csv). Otherwise the day goes to small game.")

# ===== loners as local populations, feeding grounds, predation (fix pass, Oct 15) =====
RACEY = "Racey, Abraham, Darby, Timmermann & Day 1991, 'Can woodland caribou and the forest industry coexist: the Ontario scene', Rangifer Special Issue 7, https://septentrio.uit.no/index.php/rangifer/article/download/999/955/3817"
TAM = "Tamburello, Cote & Dulvy 2015, 'Energy and the scaling of animal space use', American Naturalist 186(2), https://www.dulvy.com/uploads/2/1/0/4/21048414/tamburello_2015_amnat.pdf (Fig. 1, terrestrial herbivorous mammals, N = 158, R2 = 0.75)"
LINNELL = "Linnell, Aanes & Andersen 1995, 'Who killed Bambi? The role of predation in the neonatal mortality of temperate ungulates', Wildlife Biology 1:209-223, https://doi.org/10.2981/wlb.1995.0026"
LARSEN = "Larsen, Gauthier & Markel 1987, 'Causes and rate of moose mortality in the southwest Yukon 1983-1985', https://emrlibrary.gov.yk.ca/emrlibrary/environment/causes-and-rate-of-moose-mortality-in-the-southwest-yukon-1983-1985.pdf"
add("herd.local_species", ("moose", "deer", "mule_deer", "dry_forest_ungulate_mix", "wet_forest_ungulate_mix"),
    "species", A,
    "Tyler's decision (Oct 15): solitary or pair-living species live as one local population object per home range "
    "(counts by class, a range centre that shifts with the seasons and memory, fear and condition) instead of as "
    "groups. Moose: 58% alone, 26% in twos (" + FEIS_MOOSE + "); deer: family groups 2 to 12 (" + FEIS_WTD + "); "
    "forest duikers and brockets live alone or in pairs (blue duiker in monogamous pairs, Animal Diversity Web "
    "https://animaldiversity.org/accounts/Philantomba_monticola ; red brocket 'often seen alone', "
    "https://animaldiversity.org/accounts/Mazama_americana ). True herders stay herds.")
add("herd.home_range_allometry", (1.32, 1.09), "log10 m2 = a + b x log10 grams", S,
    "Home range of terrestrial herbivorous mammals: log10(area, m2) = 1.32 + 1.09 x log10(body mass, g), " + TAM + ".")
add("herd.moose.home_range_km2", 31.74, "km2", E,
    "Allometry (herd.home_range_allometry) at 469.0 kg (herd.moose.mass_kg): 10^(1.32 + 1.09 x log10(469000)) = 31,737,915 m2 = 31.74 km2. CHECK: moose seasonal ranges stay at or under about 51 km2 between 40 and 60 N (R2 2.6, FEIS); Isle Royale winter 15 km2 at 40 to 65 cm snow.")
add("herd.deer.home_range_km2", 4.81, "km2", E,
    "Allometry (herd.home_range_allometry) at 83.0 kg (herd.deer.mass_kg): 10^(1.32 + 1.09 x log10(83000)) = 4,806,126 m2 = 4.81 km2. No measured white-tailed deer range was read this pass (FEIS blocked to the fetcher).")
add("herd.mule_deer.home_range_km2", 3.77, "km2", E,
    "Allometry (herd.home_range_allometry) at 66.4 kg (herd.mule_deer.mass_kg): 10^(1.32 + 1.09 x log10(66400)) = 3,768,454 m2 = 3.77 km2. No measured mule deer range was read this pass.")
add("herd.dry_forest_ungulate_mix.home_range_km2", 2.17, "km2", E,
    "Allometry (herd.home_range_allometry) at 40.0 kg (herd.dry_forest_ungulate_mix.mass_kg): 10^(1.32 + 1.09 x log10(40000)) = 2,168,929 m2 = 2.17 km2. CHECK: blue duiker (4 to 6 kg) holds 2.5 to 4 ha (ADW, above), the allometry gives 0.22 km2 at 5 kg, about 6 times more; red brocket range unknown ('little is known', ADW). The 40 kg stand-in mass is the land ledger's.")
add("herd.wet_forest_ungulate_mix.home_range_km2", 2.17, "km2", E,
    "Allometry (herd.home_range_allometry) at 40.0 kg (herd.wet_forest_ungulate_mix.mass_kg): 10^(1.32 + 1.09 x log10(40000)) = 2,168,929 m2 = 2.17 km2. As dry_forest_ungulate_mix.")
add("herd.footprint_rule", "local: one home range; herd: its animals / species land density", "rule", E,
    "Every herd and local population feeds over a ground around its centre, not one 1 km block. A local population "
    "uses its home range. A herd ranges over the area that holds its animals at its species' land density "
    "(animals / mean density where it lives), at least one block. CHECK: woodland caribou herd winter ranges "
    "average 427.9 km2, 16.1 km2 per caribou on a herd basis (" + RACEY + "); the land's 0.065 caribou per km2 gives "
    "15.4 km2 per caribou. Root cause it fixes: a 91-caribou winter herd fed from one block got 1.0 caribou-day of "
    "food a day against a need of 95 and starved (woodland caribou 1,454 to 18 in year 1, seed 9). Each block a "
    "herd covers carries an even share of its need, so overlapping grounds compete fairly. The ground is a circle "
    "of whole blocks (ASSUMPTION on shape).")
add("herd.predation_on", True, "switch", A,
    "Background deaths to natural predators, on until wolf packs (design 22) exist; set False to remove them when "
    "real predators replace them. It adds to the full-condition survival (herd.<species>.surv), which stands for "
    "deaths other than predators: elk best-case calf survival 0.931 (7% deaths) is below the 19% newborn deaths "
    "found where predators are absent (Linnell 1995), so the two are not counted twice.")
add("herd.moose.predation", (0.62, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", E,
    "Calves (moose-specific, replaces the 0.37 cross-species mean of Linnell 1995): SW Yukon, 72 of 96 collared "
    "calves died in year one (75%, Table 4); grizzly bears 58% (49/84) and wolves 25% (21/84) of known-cause "
    "deaths: 0.75 x 0.83 = 0.62 a year to predators, " + LARSEN + ". A high-predator site (grizzly + wolf), which "
    "fits a 12 ka world with large carnivores. Cross-check: " + LINNELL + " (37% mean, sd 24). Adults: SW Yukon cow moose 91% survival a year; of 10 collared deaths, 7 were to grizzly, wolf or "
    "unknown predator: 0.09 x 0.7 = 0.063 a year, " + LARSEN + ". Yearlings and bulls take the cow rate (ASSUMPTION).")
add("herd.caribou.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). CHECK: caribou adult natural mortality 4 to 16% a year, calf mortality 14 to 77% (R2 2.4, FEIS); with best-case survival 0.96 / 0.86 this gives about 10% adults, 46% calves, inside both ranges.")
add("herd.woodland_caribou.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). As caribou.")
add("herd.elk.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). CHECK: northern Yellowstone, predation 44% of elk calf deaths (R2 2.4, FEIS).")
add("herd.bison_antiquus_standin.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.bison_resident.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.pronghorn.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). CHECK: pronghorn fawns, 18 of 20 died to predators in Trans-Pecos Texas, high survival in Alberta (R2 2.4): the 37% newborn mean sits between.")
add("herd.deer.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.mule_deer.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.savanna_herbivore_mix.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.dorcas_gazelle.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.dry_forest_ungulate_mix.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("herd.wet_forest_ungulate_mix.predation", (0.37, 0.063, 0.063, 0.063), "per year: calf, yearling, adult F, adult M", A,
    "Newborn rate is the temperate-ungulate mean (Linnell 1995, SOURCED across species); the adult rate is borrowed from SW Yukon moose (Larsen 1987). No predator-caused share read for this species.")
add("hunt.big_kill_bracket", (0.017, 0.040), "large animals per hunter-day, spear stand-in", E,
    "Bracket for hunt.big_kill_per_hunter_day with hand weapons: the bow rate (0.0335, Hadza) x the ratio of meat "
    "per hunter-hour by hand or spear to the bow: Ache by hand 0.27 vs bow 0.53 kg/h = 0.51 -> 0.017; Mbuti spears "
    "0.63 kg/h vs Ache bow 0.53 = 1.19 -> 0.040 (" + KELLY + ", R2 2.10; different peoples, prey and forests, so a "
    "bracket only). No kills-per-hunter-day for spears or spear-throwers was found in this pass: Churchill 1993 "
    "(Archeological Papers of the AAA 4:11-24, https://doi.org/10.1525/ap3a.1993.4.1.11) is qualitative; Hutchings "
    "& Bruchert 1997 (Antiquity 71:890-897) report spear-thrower boar hunts with 51 hits in 109 throws (47%), hits "
    "per throw, not kills per day.")
add("herd.local_fear_share", "usual group / animals in the population", "share", E,
    "In a local population (loners), a hunt frightens only the animals the hunter met: the species' usual group "
    "(herd.<species>.group summer merge size, e.g. moose 1.6 from FEIS) out of the animals the population holds. "
    "Fear there is the share of frightened animals, rising with each hunt, fading as for herds. Without this one "
    "stalk set all 27 or so moose of a home range to full alarm.")
