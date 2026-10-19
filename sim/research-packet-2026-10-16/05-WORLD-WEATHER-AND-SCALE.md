# World processes, weather and scale

The agreed world is fictional, with geography and latitude drawn from the seed. It is not locked to Saskatchewan or a universal northern climate. Real evidence supplies physical processes and contextual comparisons; the arrangement of the fictional continent remains an initial-condition model.

## Weather needs more than a seasonal average

The annual-history software repair in [section 23](23-ANNUAL-ENVIRONMENT-HISTORY.md) removes dependence on the requested run horizon, the table-end replay and silent calm-weather substitution. The first former canonical 2,000-year block is preserved exactly; later years have distinct addresses. This does not validate the retained independent annual/monthly assumptions or supply daily weather and long-term climate change.

The existing world provides climate and seasonal variation. Daily sequences still need precipitation occurrence and amount, temperature, wind, humidity and their dependencies. Independent random daily values can destroy drought persistence, storm clustering and freeze/thaw sequences even if annual averages look plausible. Those sequences matter to water, plants, bodies, fire, travel and food deterioration.

Richardson's stochastic daily-weather work is a primary methodological lead for coupled weather generation, not a universal coefficient table for this world. Local fitting data, wet/dry transitions, correlations, extremes and the effect of changing baseline climate require separate verification. [Primary publication](https://agupubs.onlinelibrary.wiley.com/doi/10.1029/WR017i001p00182).

Modern ERA5-Land data can help inspect geographic weather patterns, but modern reanalysis is not a direct record of daily weather just after the Ice Age. Its spatial resolution also does not establish weather at every 128-metre cell. [Official dataset documentation](https://cds.climate.copernicus.eu/datasets/reanalysis-era5-land?tab=documentation).

CHELSA-TraCE21k supplies downscaled monthly temperature and precipitation climatologies in 100-year steps for the last 21,000 years, at about one kilometre resolution. It is a climate-model product with explicit assumptions, not recovered daily weather or a local geological truth map. It can inform long-term boundary conditions while a separate weather model generates daily variation. [Dataset paper](https://cp.copernicus.org/articles/19/439/2023/).

## Snow, water and ground

Track precipitation phase, accumulation, melt, runoff and storage with compatible water units. Snow water equivalent is not snow depth; a depth estimate needs density and its evolution. Depth, crust and ice can affect movement differently. A simple temperature-index melt model is a candidate approximation whose parameters and validity vary by setting, not a reason to use one global snow multiplier. [Hock, 2003](https://www.sciencedirect.com/science/article/pii/S0022169403002579).

The current drainage network is generated terrain infrastructure. Wells need a represented groundwater source and access process; knowing about wells cannot make water appear. Water gathered, drunk, stored, evaporated and carried should have origins and destinations. River migration and avulsion need the sediment and water processes identified in the saved decisions before being enabled.

Over thousands of years, fixed terrain and a fixed climate can become substantial assumptions. Climate change, vegetation succession, erosion, soils, sea level and resource extraction should have stated scopes. Nothing requires an invention clock: physical time may change a river or climate while people's knowledge still changes through their own lives.

## Curved mountains are a geometry improvement, not validation

The new curved faults and ranges affect the generated terrain before drainage and erosion. Their procedural bend, spacing and amplitude choices remain assumptions. A mountain-front sinuosity statistic compares the traced front with its baseline, but a useful geological comparison also needs tectonics, lithology and erosion context. One visual target or one ratio cannot validate the whole mountain system. [Sierra Morena primary geomorphic study](https://esurf.copernicus.org/articles/10/1017/2022/).

The next terrain review should compare multiple diagnostic quantities: relief, slope, drainage structure, basin shape, channel profiles, geology relationships and front geometry. Explain the process behind a discrepancy before altering a generator coefficient. Do not confuse the shape of a fault trace with the shape of an eroded mountain front.

## Larger worlds and longer lives

At 128-metre cells, a nominal 220-kilometre side rounds to 1,719 cells and 220.032 kilometres. Ten times the side means about one hundred times the cell count at unchanged resolution. That arithmetic does not include extra people, animals, history or interaction costs.

The existing five-year full-region viewers are earlier development results. They are not 50-year people validation, 100-year nature validation or proof of a 15,000-year laptop run. Preserve source hashes with each result. Measure wall time, peak memory, event growth and save size across increasing world sizes and durations before choosing a long-run speed.

Rendering must read state without changing it. A camera's location must not decide which people remember, reproduce, learn or die. Any future fast summary method needs declared comparison criteria against the detailed simulation, including rare events and distributions, rather than only average population. Save/resume should reproduce the continuation of an uninterrupted run, including random-stream and memory state. These are outstanding acceptance requirements.
