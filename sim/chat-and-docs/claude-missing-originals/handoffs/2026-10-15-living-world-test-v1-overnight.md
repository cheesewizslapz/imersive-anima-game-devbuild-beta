# Living World sim: test version 1 (overnight build, Oct 15)

## Where it is
- PC: C:\LocalStudio\LivingWorldSim (code unpacked, files match the cloud copy). Zips: LivingWorldSim-testv1-code / -maps-a / -maps-b.
- Run steps: README-run.md in that folder (one PowerShell block: pip install, tests, 5-year runs, open viewer).
- Ready-made viewer pages: out\run_5_220000.html, out\run_1_220000.html, out\run_9_220000.html (open in a browser, press Play).
- Map pictures: out\after\world_1..6.png, world_33.png (true ice margin), two 25 km zooms.

## Built tonight
- Land polish: ice follows valleys (Nye profile, terrain-shaped margin), clustered kettle ponds (Thomas process), rivers continuous through lakes, sea no longer counted as lakes, geology surface-code bug fixed.
- Rift and basin-and-range: segmented normal faults, scarps, tilted blocks, sloping basin floors, fans, relay ramps, linked-fault saddles (straight gutters across ranges removed).
- Mountain ice: holes filled, LGM cirques and troughs.
- Hydro: dry-season flow (monthly balance + baseflow store, Beck 2013); streams that dry up are drawn dashed (Messager 2021).
- Ecology: wetness index (Beven & Kirkby), sun on slopes (Allen 2006), treeline gradient (Paulsen & Korner); tropical and dryland game sourced.
- Sim on Land v2: land_adapter.py replaces world_big.py; ECO dial gone; body-fat store replaces free food; seeded streams per purpose; no teleports; placement hang fixed; water walking, kin water carrying, firewood vs real night cold.

## 5-year results, 220 km map (nothing tuned)
- Seed 1 (8 S): 296 -> 343. Seed 5 (18 N): 280 -> 311. Seed 9 (48 N, midwinter start): 304 -> 267, first-winter hunger.

## Known gaps / Tyler's calls
- Animals are still per-cell stocks, not moving herds.
- Faint relay steps along range fronts and a pediment bench remain on seed 5; streams run along range-front bases.
- Viewer background bakes in the map's own title and legend (overlaps viewer legend).
- Most older sim numbers are still untagged in constants_ledger.csv.
- Not built: hours budget, seasonal gatherings, carry limits, daily weather, dogs.
- Map-maker app: planned for next week, not started.
