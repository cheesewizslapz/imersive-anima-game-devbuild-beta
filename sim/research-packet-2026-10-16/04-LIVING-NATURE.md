# Living nature: food webs before population targets

This is a mechanism and evidence review, not a new set of calibrated ecological constants. Current animal accounting is useful, but a balanced animal ledger can still describe an unrealistic ecosystem. Keep those conclusions separate.

## Independent plant and animal budgets

The current herd initialization partly derives food production from the density of animals the land is expected to support. That is not an independent test of carrying capacity. The human edible-plant stocks also need comparison with herbivore consumption: two representations of vegetation must not spend the same production twice. The audit has identified the risk, not established that every cell currently duplicates the same edible material.

Build an explicit budget with area, plant functional group, edible tissues, seasonal production, standing living biomass, dead material, consumption and losses. Human food, herbivore forage and firewood can share a plant origin while drawing from different parts of it. Roots and fruit are not interchangeable with total primary production. Keep dry mass, wet mass and usable food energy separate.

Before changing numbers, trace `land/ledger_ecology.py`, `land_adapter.py` and the feeding budget in `herds.py`. Check each stock's units and each update's time interval. Harvest can reduce current stock without reducing future growth by an identical fraction. Long-term grazing effects require a mechanism, not an automatic multiplier chosen to maintain animals.

## Survival, recruitment and predation

Age-specific survival, maximum population growth and fecundity are different measurements. A maximum growth rate can constrain a proposed life history; it does not directly specify how many females conceive, how many young are born or which animals die. Distinguish gross births, recruitment into an observed age class, and the net change of a population. Keep immigration separate.

Several current predation entries borrow between species and regions. The code's claim that background mortality excludes predation needs evidence for each source, rather than a comparison of two unrelated survival percentages. Construct a mortality table with cause, age, sex, period, denominator, location and competing risks. Reject combinations that count predator deaths once in survival and again in an added predation term.

The Yellowstone annual wolf/cougar/elk report is a useful example of monitoring definitions. Its observed carcasses, monitored packs and population estimates have different coverage; a list of detected kills is not automatically an annual per-wolf kill census. Read the relevant monitoring windows before fitting any rate. [NPS 2024 report](https://www.nps.gov/yell/learn/nature/upload/2024-YELL-Wolf-Cougar-and-Elk-Report.pdf).

An eight-year Yukon factorial experiment manipulated food and predator access and found interacting effects on snowshoe hares. This supports investigating multiple mechanisms together. It does not justify adding a ten-year sine wave to every small-animal population. [Krebs and colleagues, 1995, abstract](https://pubmed.ncbi.nlm.nih.gov/17755536/).

## Movement is not a fixed annual destination

GPS research on migrating mule deer found that animals could adjust movement along the route relative to green-up. This is evidence for a response to changing forage conditions, not a universal migration timetable. The studied population and animal classes cannot stand for every deer, tropical ungulate or extinct species. [Primary study](https://www.nature.com/articles/s41467-023-37750-z).

For each represented species or explicitly declared functional group, record social grouping, home range versus migration, diet, seasonal condition, breeding, dispersal, predators and response to disturbance. A solitary population object and a cohesive herd need different observation and alarm footprints. A failed hunt must not frighten animals that neither encountered the hunters nor received an animal-level signal.

Route memory is allowed to be imperfect. Food sensing must have a represented range. Rivers, steep slopes, snow and barriers need movement consequences. Introduce outside immigration only with a stated external population and movement process; do not add animals whenever a regional stock falls below a desired value.

## Small animals and fish

Small game currently remains a renewable energy stock even where harvesting removes whole-animal equivalents. It does not yet provide discrete flocks, nests, eggs, reproduction, migration or local extinction/recolonization. Grouped cohorts can be a valid computational representation if they preserve those processes and expose their assumptions; every insect does not need an individual object.

For fish, keep standing biomass in kg per water area, annual production in kg per area per year, and catch in kg per person-hour separate. River habitat, flood access, water temperature, oxygen, life stage and gear affect different parts of the process. Richter and colleagues' production-model paper is a relevant primary lead, but its fitted equation and transfer limits have not been extracted here; no coefficient from it is approved for implementation. [Publisher record](https://onlinelibrary.wiley.com/doi/10.1111/eff.12708).

## Next evidence and checks

The priority dataset is a small number of well-described ecological communities, with compatible plant production, animal density, body mass, survival and reproduction measurements. Species from unrelated continents should not be pooled into a supposedly measured community. A fictional world can combine defensible mechanisms, but that combination remains a model assumption.

Run matched nature-only and human-present worlds. Record mass and animal accounts, age structure, condition, movement and uncertainty. Tests should catch duplicate deaths, births without eligible parents, negative stores and unexplained immigration. They should not require equilibrium, plentiful prey, collapse or survival. The planned 100-year nature-only validation remains outstanding.
