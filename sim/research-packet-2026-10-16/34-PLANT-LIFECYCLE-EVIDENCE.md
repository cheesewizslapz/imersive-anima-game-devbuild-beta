# Plant lifecycle evidence: what the old yield budget cannot establish

October 16, 2026, America/Regina. Research and provenance correction, not a new plant-growth model. Each person's soul tree stays private; no choices, quotas or schedules are supplied here.

## A primary follow-up the earlier packet missed

Lisa Castle's [2016 conference abstract](https://ethnobiology.org/conference/abstracts/39/prairie-turnips-15-good-model-goes-bad) describes three populations monitored in 2001–2004 and used for 2006 projections. On revisiting plots in the largest population, the author reported 80% fewer plants in 2014 than 2004. The abstract supplies neither causal findings nor replacement demographic rates. It also notes slow growth, long life and brief aboveground visibility.

**Engineering inference:** this is reason to question a universal long-run renewal interpretation of the older projection. It does not establish a new death rate, prove every old projection wrong, or justify forcing the simulated plants to crash.

The [University of Kansas announcement](https://calendar.ku.edu/event/friday-ecology-seminars-prairie-turnips) for Castle's January 31, 2025 seminar mentions 24 years of monitoring. Only the announcement was reviewed; the talk, underlying records and newer numerical findings were not obtained.

The [2006 dissertation repository](https://ematerials.ulethbridge.ca/items/b46a441a-f028-4b4b-b415-562f174fa073) identifies Castle's dissertation and provides an abstract. This pass reviewed that landing page, not the full PDF or its tables. The previous local R1 report claims a full-text/OCR review; that is inherited evidence, not a new verification of the original table.

## What changes now

The old ledger used a projected sustainable-harvest fraction as part of an annual steppe food budget. A sustainable-take scenario is different from the amount of plant material that exists, grows, becomes visible, ripens, dies or is actually removed. The local R1 report itself says prairie-turnip root weight is missing; the current 50-gram value is an egg-size proxy, not measured root mass.

`land/ledger_ecology.py` now marks `eco.food.prairie_turnip_take_frac` and `eco.forage.steppe` as assumptions in their current uses, with those limitations. All ledger values, units and runtime expressions are unchanged. This corrects the evidence claim; it does not repair the old ecological budget. No human action is restricted by a harvesting percentage. The old person-day forage array is still not a physical plant inventory.

The stage-33 finite plant-part store remains useful for accounting, but its initial mass and identities are supplied test conditions. It has no growth, regeneration, decay or production ecology. Neither this note nor a label change turns that fixture into a calibrated living population.

## Requirements for the next physical connection

- Keep the living parent plant, its physical parts and their actual mass distinct from whether an observer can see or identify them. An unseen plant is not automatically dead. A record in the world's inventory is not information in anyone's head.
- Track actual growth, part formation, loss and removal with material origins and destinations. Digging out a storage organ, picking fruit and clipping shoots need different supported consequences. Do not restore a harvested amount on an annual timer.
- Before choosing a demographic equation, obtain compatible species, site, life-stage, census and harvest-method data; distinguish observations from projections and explain any transfer. Do not fit a rate to a desired food surplus, human survival result or historical trajectory.
- Establish fresh edible-part mass separately from dry roots-plus-rhizomes, food energy or a head-count. The old cattail belowground-dry-mass row does not provide fresh edible rhizome mass. Missing water/edible-share evidence must remain missing.
- Use phenology as a physical response to applicable conditions. Do not turn a historical calendar or regional harvest custom into a personal instruction, universal ripening date or compulsory division of labour.

These are build requirements, not implemented equations or new facts about every species. The earlier research documents' “sim use” suggestions remain proposals; their task assignments and take limits are not authorization to impose behaviour.

## Verification and remaining limits

The prepared source was compared with all 103 current stage-33 source files and the same four food-data/manifest files. An inert local collector verifies equality of every ledger value and unit. An AST comparison permits differences only in the two evidence tags/source descriptions. Syntax, frozen snapshots, file hashes and the two named master/stable baselines are checked. No full simulation test was rerun for this metadata-only change, and the earlier 557-pass result belongs to the preserved stage-33 source.

Evidence lives in `out/autonomy-audit-2026-10-16/plant-lifecycle-evidence/`. Its application record distinguishes a prepared review from an applied change. No new research file or software was downloaded in this stage; the three primary pages were read using the web tool.

**The full autonomy rebuild is unfinished. Normal people runs remain blocked.** Living plant ecology, bodily transfer processes, complete individual perception/motivation/deliberation, social participation and making still need implementation and validation.
