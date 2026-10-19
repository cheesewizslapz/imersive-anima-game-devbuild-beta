# Food abundance and hunting: investigate the cause, not the preferred result

The tropical run is a reason to investigate, not evidence that the world must be made poorer. A high harvest can come from real abundance, an inappropriate ecological transfer, unrealistic effort, duplicate accounting, or several things together. Each possibility needs a separate check.

## What the existing run actually shows

The pre-audit, five-year, 220-kilometre seed-1 run began with 296 people and approximately 5.32 million large animals. Annual recorded big-game kills were 65,292; 119,054; 126,671; 133,091; and 142,084. These sum to 586,192. The annual hunting activity counts were 54,541; 76,454; 75,708; 79,737; and 80,537 worker-days. Food returns in the saved validation record sum to about 3.91 million adult food-days. These are software results from `../out/build-2026-10-16/validation.json`, not observed anthropology. They include the old decision rules and predate the three new integrity fixes.

The hunting repair already requires actual prey removal before food is deposited. That closes one accounting route to fictional food. It does not establish believable animal abundance, hunting effort or motivation. Annual population snapshots are not exact person-days lived and should not be used as an exact consumption denominator.

## Animal biomass is regional evidence

Mandujano and Naranjo compare tropical ungulate biomass and explicitly warn that pooling different faunal regions can give misleading expectations for Neotropical dry forests. Their abstract and indexed results support treating geography and community composition as part of the measurement. The paper reports local Mexican estimates near 618 and 222 kg/km², whereas broader pooled dry- and wet-forest summaries used by this project are 4,933 and 995 kg/km². The uncertainty convention and full table inclusion rules must be checked before importing these as a dataset. [Publisher abstract](https://www.cambridge.org/core/journals/journal-of-tropical-ecology/article/abs/ungulate-biomass-across-a-rainfall-gradient-a-comparison-of-data-from-neotropical-and-palaeotropical-forests-and-local-analyses-in-mexico/02FEE2349DC24AB6EEC453649A3CBF8E).

The arithmetic ratios, 4,933/618 ≈ 7.98 and 995/222 ≈ 4.48, show the possible importance of transfer choice. They are **not replacement multipliers**. We have not established that the fictional region should resemble either Mexican site. The source includes contexts involving livestock; do not describe every pooled number as a pristine wild-animal baseline or assert that the entire discrepancy is livestock.

Peres's Amazonian study provides another regional comparison: hunted and less-hunted vertebrate communities differ in biomass and composition. Its indexed tables distinguish total vertebrate biomass from ungulate biomass; those are different denominators. This supports keeping prey guilds and hunting history explicit, not replacing all tropical forests with one average. [Primary paper](https://biodiversity.tamu.edu/files/2013/05/Peres2000EffectsHuntingAmazonConBio-1.pdf).

Required dataset fields: region; habitat; rainfall and seasonality; survey years and area; method and detection correction; species; age/sex coverage; density; live mass; edible fraction; hunting history; livestock treatment; mean versus peak stock; uncertainty; source table/page. A ledger label saying “SOURCED” does not supply these missing conditions.

## Returns need the right denominator

The current reference rate, 1,253 kcal/hour, comes from men's mixed foraging in Hill and colleagues' Aché study, not a universal spear-hunting rate. The earlier build inspected the relevant table. Its use in the current hunting equation remains an explicit transfer assumption. This packet does not relabel that observation as prehistoric meat-only productivity. [Primary paper](https://content.csbs.utah.edu/~hawkes/Hill_al87ForagingAcheOFT.pdf).

The current biomass reference of roughly 792 kg/km² was calculated during the earlier build from the project’s Hill–McMillan–Fariña stock/mass reference. Preserve that derivation and its context; it does not become a universal carrying capacity. [Publication identifier](https://doi.org/10.1046/j.1523-1739.2003.01135.x).

Rowcliffe and colleagues model hunting through encounters, attacks, kills and handling across prey species. Their cases include weapon systems and communities different from this simulation. The useful lead is the separation of processes; copying their fitted coefficients into all prehistoric hunters is not justified. [Primary publisher record](https://besjournals.onlinelibrary.wiley.com/doi/10.1046/j.1365-2664.2003.00841.x).

Milks and colleagues' replica-spear experiments concern projectile performance and skilled modern participants. Target accuracy is not the probability that a day of searching produces a carcass. Encounter frequency, approach, prey movement, wounds, recovery and processing remain separate. Exact accuracy percentages from older local notes were not freshly verified in the primary table during this audit. [Primary publication](https://www.nature.com/articles/s41598-018-37904-w).

The Hadza meat-sharing study reports an observation effort and large-animal harvest, allowing contextual return calculations. These describe a particular community, technology and observation window. Wide sharing also means a hunter's acquired carcass and their own household's intake are not interchangeable. [Primary study](https://pubmed.ncbi.nlm.nih.gov/11282309/).

Research on Hadza consumption away from camp further shows why food brought home is not the whole food intake. Count food eaten during collection, carried home, shared, lost and left at the kill separately. [Primary study](https://www.sciencedirect.com/science/article/pii/S1090513816000118).

## What the current equations can produce

The ledger's handling rate of 5,323 kcal/hour, seven work hours and 2,450 kcal per adult food-day produce a high-density ceiling of about 15.21 food-days per hunter-day. That is an implication of the implemented equation, not an independent observation. The activity score also retains a minimum food-seeking incentive of 0.05 before additional drive and skill factors. With a drive factor of one, multiplying those two numbers gives approximately 0.76, while the base rest score starts near 0.05. This simplified comparison explains why full stores do not necessarily stop food work in the current model; it does not establish the actual choice in every context.

Do not “fix” this by choosing a new floor that yields nicer harvests. Determine what the individual believes they need, what food they can access, why they value an activity, and what alternatives cost. Sharing, risk, skill practice and social relationships are possible mechanisms to investigate, not excuses to hardcode permanent hunting.

## Required hunting record

Each completed hunting action should identify the individual or cooperating participants, perceived prey, travel, search, encounter, approach, attack, outcome, wound/recovery, processing, carcass mass, edible energy, carrying, food eaten on-site, deposits and remaining carcass. A failed hunt must still spend the time actually used. A kill cannot automatically deposit its full value at camp regardless of distance or carrying capacity.

For an ecological audit, separately run the same world without hunting. Compare births, deaths, migrations, forage and age structure, without forcing population to stay in a preferred interval. Test size and unit conversions before fitting any ecological relationship. Preserve inconvenient outputs and state whether a discrepancy concerns evidence, code or the thinking model.
