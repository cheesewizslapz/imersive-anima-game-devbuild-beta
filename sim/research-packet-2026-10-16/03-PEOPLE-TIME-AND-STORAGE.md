# People's time, supplies and bodies

**Correction, October 16:** The fixed work allowance, forced water-first order and arbitrary gathering policy described below were rejected by the user. They are now diagnostic-only. See [the corrective review](12-CORRECTIVE-REVIEW.md); labelling assumptions does not authorize imposed decisions.

Elapsed time is a physical quantity. A fixed work allowance is a prescribed limit and is rejected. People may rest, play, help, explore, wait, fail or abandon an activity. The accounting must prevent a person from spending the same hour twice without deciding how they ought to spend it.

## One shared clock for actions

The current implementation partially reduces work for travel and water collection, but those pieces do not form a complete daily schedule. The next design needs one account covering movement, searching, pursuit, collecting, carrying, processing, cooking, tending a fire, constructing, repairing, caring, teaching, experimenting, sleeping and other rest. An unfinished action can continue later if its materials and circumstances still exist.

Implementation update: `11-SAME-DAY-TIME-ACCOUNT.md` records a bounded work-day shared by today's water trips and dispatched work. It removes the previous-day water charge and blocks work when no time remains. It does not yet supply all the processes or persistent partial work described here.

A practical implementation record contains actor, start time, intended action, chosen destination, known alternatives, reserved resources, work done, interruption, result and the resulting observation. This is an engineering proposal, not a sourced model of human motivation. Keep the choice calculation separate from the physical execution so a wrong expectation can meet an honest result.

Action duration must not be chosen to make annual harvest reach a target. A study of total foraging time may already include walking or processing: adding those again would double-charge effort. Conversely, a measurement of active cutting cannot represent an entire wood-collecting trip. Every imported rate needs a clear start, end and participant denominator.

## Carrying and travel

Travel must follow a route that the person knows or discovers. Water crossings, gradients, snow, loads, injuries and companions change what is possible. Arrival cannot be assumed merely because a straight line reaches a habitable endpoint. Waiting for a child or choosing a safer path must remain represented choices rather than unexplained group slowdown bonuses.

Pandolf, Givoni and Goldman provide a primary lead on energy expenditure while standing or walking with loads. The original bibliographic record was checked, but the original equation and calibration range were not fully recovered here. Existing R9 notes include related load-carriage material. Treat the formula as a candidate until units, speed, slope, terrain factors and applicability are verified. [Primary record](https://pubmed.ncbi.nlm.nih.gov/908672/).

Distance measurements in the old physics notes must be read literally: mean daily foraging distance does not necessarily equal radius; a camp-move distance is not automatically a daily walking speed; survival without water does not establish a safe scouting trip duration. These distinctions can change both choices and consequences.

## Food storage is a physical system

Fresh and preserved food already have separate stock categories, but categories alone are too broad. Keep food lots with amount, energy, water content or an appropriate moisture proxy, condition, location, container and processing history. If exact microbiology is infeasible, use a clearly delimited deterioration model appropriate to the food and conditions. The same rate should not automatically apply to dried meat, wet berries, roots and grain.

Controlled biltong-processing research illustrates how preservation outcomes depend on treatment and drying conditions. It cannot supply a universal prehistoric shelf life. Temperature, humidity, airflow, food dimensions and ingredients matter; losing water does not mean losing the same fraction of food energy. This packet does not prescribe an operational food-safety process. [Primary experimental paper](https://pmc.ncbi.nlm.nih.gov/articles/PMC7285303/).

If a daily stock fraction of 0.04 is lost, its mathematical half-life is about 16.98 days. That is only an interpretation of that implemented number. It is not evidence that fresh meat actually lasts that long in a tropical camp. Audit the stored quantity, the rate's source and the climate response before changing it.

Pits, racks, pots and shelters should be world objects with owners or access rules, capacities, condition and locations. Knowing how to make one does not instantiate it. Moving away should leave a represented structure or a documented dismantling process, not silently destroy a fixed fraction of goods. Storage can be stolen, shared, exhausted or forgotten through actual events.

## Bodies, reproduction and illness

The project uses adult food-days as a common energy unit. Retain explicit conversions, but derive individual needs from the represented body and activity. Separate food energy, usable energy, body reserves and thermal costs. Check pregnancy, nursing and child dependence as processes rather than unrelated multipliers. Avoid assuming that a particular age profile is a target the simulation must reproduce.

Gurven and Kaplan's comparative work distinguishes adult longevity from life expectancy at birth. Its adult modal death ages must not become either a forced death age or a universal childhood-survival curve. Regional and historical applicability still matters. [Primary paper](https://gurven.anth.ucsb.edu/sites/secure.lsit.ucsb.edu.anth.d7_gurven/files/sitefiles/papers/GurvenKaplan2007pdr.pdf).

The generic current illness model needs an explicit scope before it is expanded. Different diseases have different exposure routes, durations, immunity and consequences. Clinical numbers cannot be combined simply because they concern sickness. A social response to illness must remain separate from disease transmission: deciding to avoid someone, provide care or leave camp requires a person's information and action.

Acceptance checks should include no duplicate time, no negative inventory, no instantaneous distant delivery, no birth without the represented reproductive process, and no health gain merely from possessing knowledge. Plausible-looking population totals are not substitutes for those checks.
