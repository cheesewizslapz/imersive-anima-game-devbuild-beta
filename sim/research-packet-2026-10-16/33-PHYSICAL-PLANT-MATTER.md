# Plant parts have physical mass before anyone collects or eats them

October 16, 2026, America/Regina. This adds a physical connection. It does not supply living plant ecology, a production individual chooser or a completed autonomy rebuild. Normal people runs remain blocked.

The old map counts forage in aggregate food-energy units. Those units cannot establish how many kilograms of a particular plant part exist. `plant_matter.py` now provides a separate, explicitly initialized world-owned store of named plant parts in **as-is kilograms**, including any water. No conversion of the old food budget, inferred species distribution or new biomass quantity is supplied to the production map.

Each initial part requires a physical cell, material, initial mass, provenance and applicability. Material carries a separately referenced taxon/part/preparation identity. Its native unit must be kilograms with one kilogram per unit. Preparation states and constituent characterization remain part of immutable material identity; changing an existing key cannot quietly turn raw material into another part or a prepared food. A source reference is not itself proof that the supplied biological identity or mass is valid.

The world owns this matter; people own their separate carried material and private memories. Two people can affect the same physical stock without sharing thoughts or knowledge. Binding the same stock under another name is rejected. Stocks from a different world, a replaced inventory, inconsistent material identity, or a negative/unexplained positive quantity change stop as integration errors before body clocks advance. An initial-versus-removed mass check catches an unauthorized refill through the represented state path. This is integrity checking, not a security boundary against arbitrary Python mutation.

Old aggregate forage/fuel and new physical plant matter cannot both be bound at the same cell without a reconciliation mechanism. That prevents double counting an unresolved representation. The error stops an unsupported model combination; it is not an invisible obstacle or an instruction given to a person. Distinct explicitly defined physical parts can coexist in the same cell.

## The same material reaches the body and private memory

An already selected collection action draws from the actual plant-part reserve and places the exact represented debit in that person's cargo. Its identity and supplied composition travel with it through selected ingestion into retained swallowed matter. There is no discovery, skill or recipe award, automatic eating decision, nutritional fact in memory, energy reward or hydration award.

The generated-terrain wiring example explicitly initializes a **synthetic** 7.25-kilogram fruit reserve at the centre cell. It does not infer habitat suitability or claim a natural abundance measurement. Its initial biomass, taxon identity, rates, gravity, carrying and cognitive profiles and command sequence are fixtures. A reported USDA water characterization is conditional and record-specific; it does not resolve the conflicting source taxonomy described in section 32.

The scripted sequence collects four kilograms and swallows two. It leaves 3.25 kilograms at the source, two kilograms carried and two kilograms retained in the body. Whole-material, reported-water and uncharacterized-matter residuals are exactly zero. The old energy proxy is unchanged. The same individual's actual load signals change from four to two; context, working-store interference and selected episodic recall remain connected, with a reconstructed impression rather than a restored true quantity. Saving midway through ingestion preserves the physical ownership graph, quantities and private-memory continuation. The other individual gets no automatically copied messages. This does not test interperson hearing/visibility or spontaneous human decisions.

## Time and competition follow the represented physical process

The new source path integrates explicitly supplied continuous collection rates and exact represented amounts. Physical source exhaustion and the supplied carrying profile can occur between floating-point timestamps. The joint solver follows those intersections, stops only the affected flow, and lets other active flows continue through the remaining physical interval. It neither overfills cargo nor rescales other people's rates to hide a rounded timestamp.

The same calculation supplies an analytic acquired-load mass–time integral to the existing sensory component. The tested observer partitions therefore preserve both actual matter and the attended load reading. Very small exact amounts are retained where their duration is resolvable. An unresolvable positive event halts as a missing numerical domain, without a minimum bite, altered rate or fabricated zero yield.

This is a **conditional continuous-flow model**, not measured universal harvesting behaviour, equal real-world access, a queue, discrete fruits or complete grip/tool/body mechanics. The already supplied carrying profile remains provisional. There is no annual take fraction, sustainable-harvest quota, workday allowance, water-first order or rest assignment. Reaching an empty source/full load does not assign the next activity or certify the person's knowledge of that condition. Actual sleep pauses the selected motor action; waking does not automatically resume it. Crossing midnight does not replenish the reserve.

## What still needs building

This store represents supplied finite matter, not plant populations. It has no growth, fruit production, phenology, mortality, rooting/survival consequences, decay, regeneration or processing API. It must not be described as a self-renewing ecosystem. Real species/region/part data and uncertainty must establish a suitable plant model before the production map can supply these stocks. Removing roots must eventually affect the represented parent plant through applicable biology, rather than a quota chosen to sustain a desired food supply.

Future renewal must come through represented biological processes and material origins; resetting initial mass or using an annual sustainable-take percentage is not a substitute. Other animals' use of the same plant matter also remains to be integrated. Digestion, absorption, water/energy balance, actual bodily sensing, private motivation/deliberation, complete attention/affect, the raw-callback retention boundary, experimentation, chosen construction, communication, individual social participation and long-run validation remain unfinished.

## Verification record

The exact stage freezes 103 source files and the same four food-data/manifest files from section 32 before testing. Only `embodied_actions.py` changes relative to that stage; `plant_matter.py` and `tests/test_plant_matter.py` are added. Existing ecology parameters, source data and the named historical master/stable baselines are preserved. The source/data census, snapshot, XML, generated-terrain example and explicit working/shortcut/missing continuation record are in `out/autonomy-audit-2026-10-16/plant-matter/`.

Checks cover exact mass transfer, independent cargo, simultaneous competition, source exhaustion, partial carrying intersections, pure queries, tested observation partitions, source/identity/owner integrity, actual sleep and day boundaries without refills, invalid/missing definitions, small amounts, and the selected ingestion/private-memory checkpoint path. Passing these checks does not complete ecological or human realism. See the stage's `verification.json` for completed source-specific test counts.

**223 focused checks passed. The full working-copy suite passed 557 tests, with 1 optional timing test skipped and 2 existing warnings, in 199.73 seconds.** Current source/data hashes match the frozen snapshot after the run. Both named master/stable baseline hashes match; that is not an exhaustive stable-copy census. Exact arithmetic is not a claim that measurement uncertainty is zero, or that long-run fraction/record growth and laptop performance have been validated.
