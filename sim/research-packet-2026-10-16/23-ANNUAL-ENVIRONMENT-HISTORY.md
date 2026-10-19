# The requested run length must not change nature's past

October 16, 2026. This is a reproducibility and missing-model repair in the active nature path, not a new climate theory or a completed autonomy rebuild.

## Reproduced defects

`LandMap` formerly chose its annual table length as `max(2000, requested_years + 2)`. In `YearNoise.draw_years`, all monthly temperature draws came before rainfall draws. A longer request therefore changed rainfall for earlier years. The crop generator likewise drew each biome's whole sequence before proceeding to the next biome: changing the requested duration changed earlier crop draws for later biomes. The old one-year/two-year run check stayed below the allocation threshold and did not catch this.

`LandMap.new_year` also used `year % table_length`. Continuing past the saved table replayed its start, introducing a software-imposed repeating environment. Finally, any exception while obtaining annual weather was caught and replaced with zero temperature anomalies and unit rainfall. An unconnected or broken source could therefore appear as calm conditions.

Three focused regressions failed on the previous source, reproducing the changing rainfall prefix, changing crop prefix and year-2000 wraparound. Both the failed XML and that source are preserved in `../out/autonomy-audit-2026-10-16/annual-environment/`.

## Repair and compatibility

`land/config.py` defines absolute annual random-address blocks. Climate and crop generators accept a starting absolute year. Requests for overlapping years now return the same draws regardless of request length, ordering or segmentation. Later blocks use distinct purpose-derived streams instead of looping. The first canonical 2,000-year block preserves the former corresponding temperature, rainfall and crop arrays **exactly**. This is checked against the former draw algorithm, not inferred from a similar-looking outcome.

The block size is a fixed random-address convention and cache allocation, not a physical cycle. No temperature spread, crop variability, mean production, survival rate or human choice coefficient was adjusted. Reproducibility does not establish the scientific validity of the retained independent monthly and biome-level distributions.

`LandMap` keeps one block at a time, records the actual absolute year, and loads the relevant block when needed. The constructor's historical `years` argument is accepted but no longer sizes the physical history. Repeated queries and save/resume preserve conditions. Requesting years around 15,000 checks addressing only; it is not an actual 15,000-year simulation or laptop performance demonstration.

Unsupported daily-weather mode now stops explicitly. Provider errors are propagated, invalid source arrays are rejected, and a failed block load leaves the installed year intact. No calm replacement environment is fabricated. This does not connect a daily weather model. Saved adapters without the new scheme identifier also stop before annual queries or regrowth; silently migrating an old history is not supported. Existing files are preserved.

## Evidence and open work

The stage's `verification.json`, focused/full test XML, exact source inventory/snapshot and `connected-example.json` identify the checked implementation. Checks include canonical-prefix preservation, arbitrary overlapping ranges, boundary crossing, query order, planned duration, unsupported sources, old-save rejection, bounded cache and checkpoint continuation. A real generated-land regrowth example crosses a cache boundary; its artificially placed starting year is a software fixture, not an accumulated ecological history.

Daily weather, persistence, extremes, changing background climate, plant-specific production, coupled food budgets and the wider ecology evidence remain open. Read section 05 and the source ledger for those scientific limitations. This repair neither validates the older people dispatcher nor provides a production person's mind. Normal people runs remain blocked and whole readiness remains false.
