# R5. Daily weather on the Canadian prairies at about 52 N (for a daily weather generator)

Researcher pass: 2026-10-14. Region: Saskatoon (52.2 N), Prince Albert (53.2 N), Regina (50.4 N), Saskatchewan.

## 1. Summary

- **Most numbers here were computed directly from Environment and Climate Change Canada (ECCC) station records, not copied from papers.** Sources: 30 years of daily records (1981 to 2010) for three stations, 20 years of hourly records (1991 to 2010) for Saskatoon, and river-gauge ice flags back to 1911. Where official ECCC 1981-2010 "normals" (the official 30-year averages) exist, the computed numbers match them closely: for example, frost-free season 117 days computed vs 117 official, and 111 vs 110 wet days a year. That match is the check on the method.
- **We now have a full monthly parameter set for a classic weather generator** (Richardson/WGEN type, the standard method for making realistic random daily weather). It covers:
  - wet-day chances (a "Markov chain": tomorrow's chance of rain depends on whether today was wet);
  - rain amount per wet day;
  - daily temperature spread and day-to-day carry-over;
  - the links between daily high and low temperature;
  - wind speed and direction;
  - snow depth;
  - frost dates;
  - river ice dates;
  - year-to-year spread.
- **Weather systems cross the region fast.** Pressure patterns move from Edmonton to Saskatoon to Winnipeg at about 1,200 to 1,650 km per day, so a 220 km map is crossed in about 3 to 4.5 hours.
- **Signs a person can see give only short warning.** Cloud and falling pressure before rain carry real information about 3 to 12 hours ahead. At 24 hours ahead they are close to useless. Wind direction is a real, learnable sign: an east or southeast wind roughly doubles to triples the chance of precipitation the next day in the cold season.
- **The ice age changes the wind most.** Dune evidence and models show that near the retreating ice sheet, winds blew from the northeast, east and southeast, off the ice. Today's winds come mostly from the west, northwest and south. This held within about 150 km of the ice edge, from about 15,000 to 9,000 years ago.
- **Still missing:**
  - an official blizzard climatology, where sources conflict strongly;
  - ethnographic weather signs from Plains or Cree peoples, with any measured accuracy;
  - a peer-reviewed chinook count east of Alberta;
  - lake ice dates for specific Saskatchewan lakes;
  - any number for katabatic wind speed (cold air draining downhill off the ice) at the western ice edge around 12,000 years ago.

## 2. Findings tables

### How the station numbers were made (applies to every row marked "computed")

- **Data.** ECCC bulk CSV downloads:
  - daily records (`timeframe=2`) for SASKATOON DIEFENBAKER INT'L A (station ID 3328, climate ID 4057120), REGINA INT'L A (3002) and PRINCE ALBERT A (3322), 1981 to 2010;
  - hourly records (`timeframe=1`) for Saskatoon, 1991 to 2010.
  - Example URL: https://climate.weather.gc.ca/climate_data/bulk_data_e.html?format=csv&stationID=3328&Year=2000&Month=1&Day=1&timeframe=2
- **Wet day.** Total precipitation of 0.2 mm or more. This is ECCC's own threshold. A 1.0 mm threshold is also given, because many weather generators use it.
- **Markov chain.** First order: tomorrow depends only on today. Counted month by month.
- **Temperature anomaly.** The daily value minus a 31-day smoothed average for that day of the year.
- **Data gaps.**
  - Saskatoon is missing precipitation for most of 2009 and 2010. Regina is missing most of 2008 to 2010. Those years are left out of the precipitation counts.
  - The daily gust field is blank on about 40 to 50% of days at Saskatoon and Regina, so the gust numbers are low-confidence.
- **Checks.** Computed values were compared with the ECCC normals API: https://api.weather.gc.ca/collections/climate-normals/items?f=json&CLIMATE_IDENTIFIER=4057120 (Saskatoon; climate ID 4016560 for Regina, 4056240 for Prince Albert).
- **"Read" column.** "full data" means the whole raw dataset was processed, not a paper.

### 2.1 Precipitation occurrence and amount (Markov chain), by month

**Saskatoon 1981-2008, wet day = 0.2 mm or more** (computed; confidence high; source: ECCC daily data, URL above)

| Month | Wet days per month | P(W\|W) | P(D\|D) | P(W\|D) | Mean amount on a wet day (mm) | Gamma shape (method of moments) | Mean monthly total (mm) |
|---|---|---|---|---|---|---|---|
| Jan | 10.4 | 0.50 | 0.75 | 0.25 | 1.5 | 0.34 | 15.2 |
| Feb | 7.3 | 0.44 | 0.80 | 0.20 | 1.2 | 0.50 | 8.8 |
| Mar | 8.0 | 0.41 | 0.80 | 0.20 | 1.9 | 0.47 | 14.9 |
| Apr | 8.5 | 0.42 | 0.77 | 0.23 | 2.6 | 0.47 | 22.1 |
| May | 9.4 | 0.47 | 0.77 | 0.23 | 4.3 | 0.40 | 40.5 |
| Jun | 12.3 | 0.50 | 0.65 | 0.35 | 5.4 | 0.30 | 66.1 |
| Jul | 11.6 | 0.43 | 0.66 | 0.34 | 5.2 | 0.50 | 60.1 |
| Aug | 9.6 | 0.46 | 0.76 | 0.24 | 4.4 | 0.45 | 42.6 |
| Sep | 8.7 | 0.44 | 0.77 | 0.23 | 4.0 | 0.40 | 34.5 |
| Oct | 7.9 | 0.44 | 0.81 | 0.19 | 2.6 | 0.30 | 20.6 |
| Nov | 8.1 | 0.46 | 0.80 | 0.20 | 1.6 | 0.47 | 13.0 |
| Dec | 9.7 | 0.46 | 0.76 | 0.24 | 1.4 | 0.72 | 13.2 |

Key: P(W|W) is the chance a wet day follows a wet day. P(D|D) is the chance a dry day follows a dry day. P(W|D) = 1 - P(D|D).

**Prince Albert 1981-2010, wet day = 0.2 mm or more** (computed, no precipitation gaps; confidence high)

| Month | Wet days | P(W\|W) | P(D\|D) | Mean wet-day amount (mm) | Monthly total (mm) |
|---|---|---|---|---|---|
| Jan | 9.9 | 0.47 | 0.75 | 1.7 | 16.5 |
| Feb | 7.7 | 0.38 | 0.77 | 1.4 | 11.1 |
| Mar | 8.3 | 0.43 | 0.79 | 2.1 | 17.6 |
| Apr | 9.0 | 0.45 | 0.76 | 3.2 | 28.9 |
| May | 10.2 | 0.52 | 0.77 | 4.3 | 44.0 |
| Jun | 13.0 | 0.54 | 0.65 | 5.4 | 69.6 |
| Jul | 14.0 | 0.52 | 0.60 | 5.6 | 78.2 |
| Aug | 10.9 | 0.46 | 0.71 | 5.5 | 59.8 |
| Sep | 9.6 | 0.45 | 0.74 | 4.7 | 44.7 |
| Oct | 9.1 | 0.43 | 0.76 | 3.0 | 27.7 |
| Nov | 8.4 | 0.45 | 0.79 | 2.0 | 16.7 |
| Dec | 10.3 | 0.45 | 0.72 | 1.6 | 16.4 |

**Regina 1981-2007, wet day = 0.2 mm or more** (computed; confidence high)

| Month | Wet days | P(W\|W) | P(D\|D) | Wet-day amount (mm) | Total (mm) |
|---|---|---|---|---|---|
| Jan | 11.1 | 0.49 | 0.72 | 1.4 | 15.2 |
| Feb | 8.4 | 0.43 | 0.76 | 1.2 | 10.0 |
| Mar | 9.4 | 0.45 | 0.77 | 2.1 | 19.2 |
| Apr | 8.8 | 0.45 | 0.77 | 2.8 | 24.2 |
| May | 10.8 | 0.46 | 0.71 | 4.7 | 50.7 |
| Jun | 13.6 | 0.51 | 0.60 | 5.1 | 69.5 |
| Jul | 11.1 | 0.45 | 0.70 | 6.2 | 68.7 |
| Aug | 9.7 | 0.41 | 0.73 | 4.7 | 45.1 |
| Sep | 9.0 | 0.45 | 0.76 | 3.6 | 32.7 |
| Oct | 8.3 | 0.43 | 0.79 | 3.0 | 24.7 |
| Nov | 8.3 | 0.47 | 0.80 | 1.7 | 14.3 |
| Dec | 10.8 | 0.49 | 0.73 | 1.4 | 15.2 |

**Saskatoon at a 1.0 mm threshold** (for generators that use 1 mm; computed)

| | Jan | Feb | Mar | Apr | May | Jun | Jul | Aug | Sep | Oct | Nov | Dec |
|---|---|---|---|---|---|---|---|---|---|---|---|---|
| Wet days | 5.1 | 2.7 | 4.1 | 5.0 | 6.7 | 8.6 | 8.5 | 6.6 | 5.2 | 4.3 | 3.6 | 4.6 |
| P(W\|W) | 0.30 | 0.22 | 0.29 | 0.30 | 0.37 | 0.38 | 0.32 | 0.36 | 0.33 | 0.26 | 0.24 | 0.23 |
| P(D\|D) | 0.86 | 0.92 | 0.89 | 0.86 | 0.83 | 0.75 | 0.74 | 0.83 | 0.86 | 0.88 | 0.90 | 0.87 |
| Wet-day amount (mm) | 2.5 | 2.6 | 3.2 | 4.1 | 5.9 | 7.5 | 6.9 | 6.3 | 6.3 | 4.5 | 3.2 | 2.4 |

The 1.0 mm tables for Regina and Prince Albert were also computed and are similar (Prince Albert July: P(W|W) 0.40, P(D|D) 0.70).

**Spells, extremes and checks**

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Wet days per year, 0.2 mm or more (official normal) | Saskatoon 109.7; Regina 117.9; Prince Albert 121.3 | days/yr | 1981-2010 normals | [ECCC normals API](https://api.weather.gc.ca/collections/climate-normals/items?f=json&CLIMATE_IDENTIFIER=4057120) | full data | High |
| Annual precipitation | Saskatoon mean 350 (min 160, max 523); Regina 388 (260 to 586); Prince Albert 431 (221 to 647) | mm/yr | 1981-2010 | computed, ECCC daily | full data | High |
| Year-to-year variation (CV, the standard deviation divided by the mean) of annual precipitation | 0.21 to 0.23; May to August 0.27 to 0.30 | ratio | same three stations | computed | full data | High |
| Summer (May to Aug) dry-spell length, under 0.2 mm | mean 3.1 to 3.4 days; 95th percentile 8 to 9; longest 16 to 27 | days | three stations, 1981-2010 | computed | full data | High |
| Winter (Dec to Feb) dry-spell length | mean 3.6 to 4.2 days; 95th percentile 11 to 14; longest 22 to 32 | days | same | computed | full data | High |
| Wet-spell length (summer and winter) | mean 1.8 to 2.0 days; 95th percentile 4 to 5; longest 8 to 11 | days | same | computed | full data | High |
| Days with 10 mm or more | Saskatoon 8.1, Regina 8.5, Prince Albert 11.0 | days/yr | same | computed (official normal for Saskatoon 8.52) | full data | High |
| Days with 25 mm or more | 1.6 to 2.0 | days/yr | same | computed | full data | High |
| Largest single day | Saskatoon 96.6 (24 Jun 1983); Regina 76.0 (16 Jul 2001); Prince Albert 66.3 (5 Jul 1987) | mm | 1981-2010 | computed | full data | High |
| Snowfall days, 0.2 cm or more (official) | Saskatoon 55.4/yr; most in Dec and Jan (10.9 and 11.7 per month) | days | 1981-2010 | ECCC normals API | full data | High |

**Method sources for the generator design**

| Quantity | Value | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| WGEN / ClimGen structure | first-order Markov chain for wet or dry, with monthly P(W\|W) and P(W\|D). Amounts from a Weibull (ClimGen) or gamma (WGEN) distribution. Tmax, Tmin and radiation made as standardized leftovers (residuals, the value minus the mean, divided by the standard deviation), using separate wet-day and dry-day means. The residuals follow a multivariate lag-1 model x_t = A x_(t-1) + B e_t (Matalas 1967), where A = M1 M0^-1 | method | US and other sites | [ClimGen description (Stockle et al., WSU)](https://modeling.bsyse.wsu.edu/ClimGen/documentation/description.pdf), which cites Richardson and Wright 1984 (WGEN, USDA-ARS) and Richardson 1982 | full text | High |
| Richardson 1981, "Stochastic simulation of daily precipitation, temperature, and solar radiation", Water Resources Research 17(1) | the original WGEN paper | method | US | not read; the PDF host blocked fetching | not read | n/a |
| Generator adapted for Canadian climates | correlations re-estimated every 2 months, because they change by season; better wet/dry links to temperature; tested on 3 Canadian stations | method | Canada | [Hayhoe 2000, Climate Research 14:75-87](https://int-res.com/abstracts/cr/v14/n2/p75-87) | abstract | Medium |
| LARS-WG vs AAFC-WG on 3 Canadian stations | adjusting the full second-order Markov transition chances worked better than adjusting only mean spell length. Tmax and Tmin need separate adjustments | method | Canada, 1911-1940 base, 1971-2000 test | [Climate Research 29:3-21 abstract](https://int-res.com/abstracts/cr/v29/n1/p3-21) (authors not shown on the page read) | abstract | Medium |

### 2.2 Daily temperature: spread, carry-over, and the high-low link

**Saskatoon 1981-2010** (computed; confidence high). Prince Albert and Regina are within about 0.1 to 0.6 C on spread and within about 0.05 on carry-over. Full tables for all three stations are in the method output.

Key to columns:
- **sd of anomaly** is how far daily values typically stray from the normal for that date.
- **Lag-1 r** is the carry-over from one day to the next: 1 means tomorrow equals today, 0 means no link.
- **sd of day-to-day change** is the typical size of one day's jump.

| Month | Tmax mean (C) | Tmax sd of anomaly | Tmax lag-1 r | Tmin mean | Tmin sd | Tmin lag-1 r | Tmean sd | Tmean lag-1 r | Tmean sd of day-to-day change | Tmean 5th to 95th percentile (C) | Mean diurnal range (C) |
|---|---|---|---|---|---|---|---|---|---|---|---|
| Jan | -10.1 | 9.0 | 0.77 | -20.7 | 9.3 | 0.76 | 8.9 | 0.80 | 5.6 | -31.3 to -2.6 | 10.6 |
| Feb | -7.4 | 8.1 | 0.80 | -18.1 | 8.9 | 0.78 | 8.3 | 0.82 | 5.0 | -27.8 to -0.8 | 10.7 |
| Mar | -0.2 | 6.6 | 0.78 | -10.6 | 7.5 | 0.80 | 6.7 | 0.83 | 4.0 | -20.5 to 4.4 | 10.4 |
| Apr | 11.2 | 6.6 | 0.71 | -1.9 | 4.7 | 0.71 | 5.2 | 0.76 | 3.6 | -5.6 to 13.7 | 13.1 |
| May | 18.1 | 5.9 | 0.64 | 3.9 | 4.3 | 0.57 | 4.5 | 0.69 | 3.6 | 3.0 to 19.3 | 14.2 |
| Jun | 22.4 | 5.1 | 0.64 | 9.1 | 3.6 | 0.55 | 3.8 | 0.69 | 3.0 | 9.4 to 22.4 | 13.3 |
| Jul | 25.1 | 4.2 | 0.57 | 11.5 | 3.2 | 0.51 | 3.2 | 0.62 | 2.8 | 13.2 to 23.7 | 13.6 |
| Aug | 24.7 | 5.2 | 0.62 | 10.3 | 3.6 | 0.51 | 3.9 | 0.65 | 3.3 | 11.0 to 24.2 | 14.4 |
| Sep | 18.4 | 6.2 | 0.64 | 4.6 | 3.6 | 0.52 | 4.3 | 0.66 | 3.5 | 3.6 to 19.3 | 13.9 |
| Oct | 10.2 | 6.5 | 0.73 | -2.2 | 4.5 | 0.61 | 5.0 | 0.73 | 3.7 | -5.3 to 12.9 | 12.4 |
| Nov | -0.9 | 7.0 | 0.81 | -10.4 | 6.8 | 0.76 | 6.6 | 0.82 | 4.0 | -19.3 to 4.1 | 9.5 |
| Dec | -8.5 | 8.6 | 0.79 | -18.6 | 8.7 | 0.79 | 8.4 | 0.83 | 5.0 | -29.5 to -1.5 | 10.0 |

**Other temperature quantities**

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| WGEN lag-0 link: correlation of Tmax with Tmin residuals on the same day | winter 0.89; spring 0.77; summer 0.62; autumn 0.75 | r | Saskatoon 1981-2008, standardized separately for wet and dry days | computed | full data | High |
| WGEN lag-1 matrix M1, winter (Dec to Feb) | Tmax carry-over 0.77; Tmin 0.77; Tmax(t) with Tmin(t-1) 0.72; Tmin(t) with Tmax(t-1) 0.77 | r | same | computed | full data | High |
| M1, summer (Jun to Aug) | 0.58; 0.55; 0.35; 0.60 | r | same | computed | full data | High |
| M1, spring | 0.70; 0.73; 0.57; 0.73 | r | same | computed | full data | High |
| M1, autumn | 0.67; 0.66; 0.52; 0.64 | r | same | computed | full data | High |
| Wet days are cooler (Tmax on wet days minus dry days) | Apr to Oct: 2.3 to 4.5 C cooler; Dec to Feb: only 0.4 to 2.1 C cooler | C | Saskatoon; same pattern at Regina and Prince Albert | computed | full data | High |
| Year-to-year sd of the annual mean temperature | 1.10 to 1.17 (Saskatoon annual means ranged -0.5 to 5.1 C) | C | three stations, 1981-2010 | computed | full data | High |
| Year-to-year sd of seasonal means | Jun to Aug 1.1 to 1.25; Dec to Feb 2.6 to 2.7; July 1.2 to 1.5; January 4.3 to 4.6 | C | same | computed | full data | High |
| Carry-over from one year to the next (annual mean T) | 0.00 to 0.11, so close to none | r | same | computed | full data | Medium (only 30 years) |
| Cold spells: days a year with Tmax -20 C or colder | Saskatoon 11.6; Regina 10.0; Prince Albert 13.4. Mean run 2.6 to 2.8 days; longest 14 to 19 days | days | 1981-2010 | computed | full data | High |
| Days with Tmin below -30 C (official) | Saskatoon 14.3/yr (Jan 6.4, Dec 4.0, Feb 3.0); Prince Albert, computed, 20.0 | days/yr | 1981-2010 | ECCC normals API; computed | full data | High |
| Record low and high, 1981-2010 | Saskatoon -44.9 and 40.6; Regina -42.2 and 40.6; Prince Albert -46.1 and 38.8 | C | same | computed | full data | High |
| Persistence of temperature at Baker Lake (Arctic) | lag-1 about 0.8 in June | r | Nunavut | Weatherhead, Gearheard and Barry 2010 (already in design 24) | (design 24) | Medium |

### 2.3 Wind

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Mean hourly wind speed by month, Saskatoon | Jan 14.5, Feb 14.5, Mar 15.7, Apr 17.0, May 17.5, Jun 15.9, Jul 14.1, Aug 14.1, Sep 15.3, Oct 15.3, Nov 14.9, Dec 14.5 (the official normal is 15.3 for the year) | km/h | Saskatoon 1991-2010 hourly; official 1981-2010 | computed; [ECCC normals](https://api.weather.gc.ca/collections/climate-normals/items?f=json&CLIMATE_IDENTIFIER=4057120) | full data | High |
| Mean hourly wind speed, other stations (official) | Regina 18.4 for the year (Jul 16.0 to May 20.4); Prince Albert 11.6 (Jan 10.1 to May 14.0) | km/h | 1981-2010 | ECCC normals API (climate IDs 4016560, 4056240) | full data | High |
| Hourly speed distribution: Weibull shape k and scale c (a standard curve for wind speeds; fitted by matching the mean and spread) | k = 1.95 to 2.23 in every month. c: Jan 17.0, Apr 19.5, May 20.1, Jul 16.4, Oct 17.6, Dec 16.7 | k: none; c: km/h | Saskatoon 1991-2010 | computed | full data | High |
| Hourly percentiles | median 13 to 15; 90th 24 to 32; 99th 35 to 44 (highest in Apr and May) | km/h | same | computed | full data | High |
| Calm hours (0 km/h) | 1.8 to 3.4% | % of hours | same | computed | full data | High |
| Direction share, Saskatoon, all year (8 sectors: N, NE, E, SE, S, SW, W, NW; % of non-calm hours) | 10.2, 9.4, 10.2, 12.3, 15.4, 13.0, 14.0, 15.4 | % | 1991-2010 | computed | full data | High |
| Same, winter (Dec to Feb) | 9.0, 8.7, 8.8, 9.6, 15.5, 18.6, 14.4, 15.4. Winter is dominated by south through northwest | % | same | computed | full data | High |
| Same, spring (Mar to May) | 11.5, 12.1, 12.9, 15.0, 15.4, 9.7, 10.6, 12.8. Spring has the most easterly winds | % | same | computed | full data | High |
| Same, summer (Jun to Aug) | 11.1, 9.9, 10.9, 13.1, 13.8, 10.0, 15.1, 16.0 | % | same | computed | full data | High |
| Same, autumn (Sep to Nov) | 9.4, 7.0, 8.0, 11.5, 17.0, 13.8, 15.9, 17.5 | % | same | computed | full data | High |
| Strongest winds come from | NW (mean 18.4 km/h) and N (16.8); S and SW are weakest (about 14) | km/h | Saskatoon, all year | computed | full data | High |
| Most frequent direction by month (official) | Saskatoon: SW in Jan and Feb, SE in Mar, S in Apr and May, NW in Jun, W in Jul, NW in Aug and Sep, S in Oct and Nov, SW in Dec. Prince Albert: W in most months, E from Mar to Jun. Regina: SE (135 degrees) every month | degrees true | 1981-2010 | ECCC normals API | full data | Medium. Regina's flat 135 in every month looks odd, so check it before use |
| Daily mean wind: sd and carry-over | sd 5.0 to 6.6 km/h by month; lag-1 r of the anomaly 0.28 | km/h; r | Saskatoon 1991-2010 | computed | full data | High |
| Days with any hour above 40 km/h (official) | Saskatoon 29.6/yr (May 4.9, Feb 1.6); Regina 74.9; Prince Albert 10.1 | days/yr | 1981-2010 | ECCC normals API | full data | High |
| Days with any hour above 50 km/h (official) | Saskatoon 5.1/yr | days/yr | same | ECCC normals API | full data | High |
| Days with a gust of 63 km/h or more | Saskatoon 8.5, Regina 23.4, Prince Albert 9.2. Days with 90 km/h or more: 0.27, 1.83, 0.33 | days/yr | 1981-2010 daily gust field | computed | full data | Low (gust field 16 to 49% missing, so these are a floor) |

### 2.4 Blizzards and blowing snow

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Days with blowing snow (official) | Saskatoon 9.5/yr (Jan 2.4, Feb 2.1, Dec 2.2); Regina 19.3 (Jan 5.8); Prince Albert 3.5 | days/yr | 1981-2010 | ECCC normals API | full data | High |
| Blizzard hours (map reading) | Swift Current, Moose Jaw, Regina above 25 h/yr; Saskatoon, Kindersley, Estevan 15 to 25 h/yr | hours/yr | Saskatchewan; period not stated (probably the 1953-1997 Lawson data) | [PARC SaskAdapt, winter storms](https://parc.ca/saskadapt/extreme-events/winterstorms.html) (figure; source not named) | full text | Medium |
| Blowing-snow days (map) | Swift Current, Regina, Estevan 17 to 24 days/yr | days/yr | same | same | full text | Medium |
| Blizzard trend | significant downward trend at the western prairie stations; no trend at central and eastern stations | trend | Prairie Ecozone hourly data, 1953-1997 | [Lawson 2003, Natural Hazards 29:123-138](https://ideas.repec.org/a/spr/nathaz/v29y2003i2p123-138.html) | abstract only (no counts or criteria on the page) | Medium |
| Blizzard-like hours computed here (wind 40 km/h or more, visibility 1 km or less, snow in the weather report) | 3.8 h/yr. At visibility 0.4 km or less: 1.9 h/yr. Years differ hugely: 0 to 23 h per winter (2006-07: 23 h) | hours/yr | Saskatoon 1991-2010 | computed from hourly data | full data | Medium. Far below PARC's 15 to 25 h. The cause could be the different period, the observer criteria, or the trend Lawson found |
| Blizzard events computed here (4 or more consecutive hours at wind 40 km/h or more, visibility 1 km or less, snow) | 0.20 events/yr (4 in 20 years); lengths 4 to 17 h; all Dec to Apr | events/yr | same | computed | full data | Medium |
| Historic extremes | 1941 blizzard lasted 7 h (76 deaths); 1947 prairie-wide blizzard lasted 10 days and left a drift 1 km long | events | Saskatchewan and the prairies | PARC page, citing Public Safety Canada 2010, Canadian Disaster Database | full text (secondary) | Medium |
| Freezing rain or drizzle days | Saskatoon 7.9/yr official (Jan 2.2); computed from hourly reports 13.1 | days/yr | 1981-2010 / 1991-2010 | ECCC normals; computed | full data | High (official value) |

### 2.5 Chinooks (warm, dry westerly winds that come down off the Rockies)

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Chinook frequency, southwest Alberta | about 1 in 3 winter days. In northeast Alberta: about 1 in 5 | fraction of winter days | Alberta | [Nkemdirim, Canadian Encyclopedia](https://thecanadianencyclopedia.ca/en/article/chinook) | full text | Medium (encyclopedia, written by the main researcher on the topic) |
| Where chinooks happen | "almost exclusively within southern and central Alberta" | extent | Alberta | same | full text | Medium |
| Calgary chinook days | about 50 per Nov to Feb season (sd 16). December has the most (14.5), February the fewest (11). Events last 1 to 17 days; single-day events are most common | days/season | Calgary 1951-1990 (Nkemdirim 1991, 1997) | [MacDonald, Pomeroy and Essery 2018, Agric. For. Meteorol. 248:372-385](https://research-groups.usask.ca/hydrology/documents/pubs/papers/macdonald_et_al_2018.pdf) | full text | High |
| Chinook definition (Nkemdirim) | steady wind from SSW to WNW above 4.5 m/s, a sharp temperature rise, daily mean above normal, falling humidity | criteria | Alberta | same | full text | High |
| Warming and wind during a chinook | daily maximum 13 to 25 C above normal; a rise of 27 C in 2 minutes once recorded; winds 16 to 60 km/h, gusts to 100; humidity can fall to 25% or less | C; km/h | Alberta | Nkemdirim, Canadian Encyclopedia | full text | Medium |
| Snow loss | chinooks remove over 50% of the seasonal snow in southern Alberta (Steed 1982) | % | southern Alberta | MacDonald et al. 2018 | full text | Medium |
| How a chinook moves (case study) | warm front took up to about 24 h from the mountain front to Calgary; events lasted 3 to 4 days | hours | Calgary area, Jan and Feb 1965 | [Brinkmann and Ashwell 1968, Atmosphere 6(2)](https://www.cmosarchives.ca/Atmosphere/a0602.pdf) | full text (poor scan) | Low to Medium |
| Sudden winter warm-ups at 52 N (a stand-in for chinook-like events; NOT a true chinook count) | winter days where Tmax rose 10 C or more from the day before AND passed 0 C: Saskatoon 1.7, Regina 1.9, Prince Albert 1.4 per winter. Winter days with Tmax above 0 C: 15.8, 17.3, 12.1 | days/winter | 1981-2010 | computed | full data | Medium (the label is only a stand-in) |

### 2.6 Thunderstorms and hail

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Thunderstorm days (official) | Saskatoon 12.9/yr (Jun 3.4, Jul 4.3, Aug 3.6, May 0.9, Sep 0.5); Regina 18.7 (Jul 6.0); Prince Albert 21.7 (Jul 8.0) | days/yr | 1981-2010 | ECCC normals API | full data | High |
| Thunderstorm days, computed from hourly reports | Saskatoon 15.1/yr (Apr 0.3, May 1.0, Jun 3.3, Jul 6.0, Aug 3.6, Sep 0.8, Oct 0.1) | days/yr | 1991-2010 | computed | full data | High |
| Hail days at one station (official) | Saskatoon 0.44/yr; Regina 0.71; Prince Albert 1.07 (May to Sep, peaking Jun and Jul) | days/yr | 1981-2010 | ECCC normals API | full data | High for one point; hail over a 220 km region will be far more frequent (see Gaps) |
| Fog days (official) | Saskatoon 19.9/yr (most Nov to Mar) | days/yr | 1981-2010 | ECCC normals API | full data | High |
| Blowing dust days (official) | Saskatoon 4.6/yr, peak in May (1.9) | days/yr | 1981-2010 | ECCC normals API | full data | High |

### 2.7 Frost dates

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Last spring frost (Tmin 0 C or below), official mean | Saskatoon day 141 (May 21); Regina day 140 (May 20); Prince Albert day 147 (May 27) | date | 1981-2010 | ECCC normals API | full data | High |
| First fall frost, official mean | Saskatoon day 258 (Sep 15); Regina day 255 (Sep 12); Prince Albert day 255 (Sep 12) | date | 1981-2010 | ECCC normals API | full data | High |
| Frost-free period, official | Saskatoon 117; Regina 115; Prince Albert 108 | days | 1981-2010 | ECCC normals API | full data | High |
| Spread from year to year (computed) | Saskatoon last frost sd 10 d (May 6 to Jun 10); first frost sd 10 d (Aug 21 to Oct 6); frost-free 89 to 149 days. Prince Albert: last frost May 6 to Jun 22; first frost Aug 21 to Sep 29; 74 to 145 days. Regina: 56 to 151 days | days | 1981-2010 | computed | full data | High |
| Killing frost (-2 C or below) | last spring about May 12 to 15; first fall about Sep 22 to 26; season 129 to 136 days | date | three stations | computed | full data | High |
| Freezing days a year (official, Tmin 0 C or below) | Saskatoon 200 | days/yr | 1981-2010 | ECCC normals API | full data | High |

### 2.8 River and lake ice

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| North Saskatchewan River at Prince Albert (gauge 05GG001): ice-affected season | starts Nov 6 on average (sd 10 d; Oct 15 to Jan 1). Ends Apr 19 (sd 7 d; Apr 6 to May 5). Lasts 165 days (96 to 201) | dates; days | 112 winters, 1911-2023 | computed from the ECCC hydrometric "Ice Conditions" flag: [hydrometric-daily-mean API](https://api.weather.gc.ca/collections/hydrometric-daily-mean/items?f=json&STATION_NUMBER=05GG001) | full data | High that the gauge was ice-affected; Medium as a stand-in for full freeze-up and break-up |
| Same, before dams (1911-1960) | Nov 6 to Apr 21; 166 days | | 49 winters | computed | full data | High |
| Carrot River near Turnberry (05KH007; small river, about 53 N) | starts Nov 5 (sd 8 d; Oct 20 to Nov 26). Ends Apr 21 (sd 8 d; Mar 31 to May 8). Lasts 168 days (141 to 193) | dates; days | 58 winters, 1966-2024 | computed, same API | full data | High |
| South Saskatchewan River at Saskatoon (05HG001), before dams (1911-1960) | starts Nov 9 (Oct 12 to Dec 21); ends Apr 12 (Mar 30 to Apr 26); 155 days. After Gardiner Dam (1981-2009): Nov 20 to Apr 4, 136 days, with much more spread | dates | Saskatoon | computed, same API | full data | High. Use the pre-1960 numbers for a natural river |
| Lake freeze-over, central Saskatchewan | the mean lies in the band roughly Nov 15 to Dec 1 (isolines) | date | Hydrological Atlas of Canada, published 1978; data years not stated | [Plate 19, Freeze-up and break-up](https://ftp.geogratis.gc.ca/pub/nrcan_rncan/raster/atlas/eng/hydro_1978/water_quantity_temperature_winds/19_Freeze_Break_Up_Rivers_Lakes_1978_150.jpg) | full map (read by eye from the map, about plus or minus 1 week) | Medium |
| Lake ice-free date, central Saskatchewan | the mean lies in the band roughly May 1 to May 15 | date | same | same | full map, by eye | Medium |
| Rivers vs lakes | rivers freeze later and clear earlier than nearby lakes, because current slows freezing | rule | Canada | Plate 19 dataset description | full text | High |
| Open-water season (MacKay) | Saskatoon about 208 days; The Pas about 196; Edmonton about 201 | days | approximate 1921-1950 means, read from figures | [MacKay, Geographical Paper 35, Nelson River drainage](https://download-telecharger.services.geo.ca/pub/nrcan_rncan/publications/STPublications_PublicationsST/315/315624/gid_315624.pdf) | full text | Medium |
| Safe walking ice | 10 cm of new clear ice | cm | Saskatchewan and Minnesota guidance | already in design 32 | (design 32) | High |

### 2.9 Snow depth through the winter

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Mean daily snow depth by month (official) | Saskatoon: Oct 0.7, Nov 2.9, Dec 7.8, Jan 13.7, Feb 13.9, Mar 6.9, Apr 0.5 | cm | 1981-2010 | ECCC normals API | full data | High |
| Same, computed for Prince Albert and Regina | Prince Albert: Nov 5.2, Dec 12.3, Jan 18.5, Feb 20.5, Mar 14.1, Apr 1.5. Regina: Nov 2.9, Dec 9.4, Jan 15.6, Feb 15.3, Mar 9.2, Apr 0.8 | cm | 1981-2010 | computed | full data | High |
| Days with snow cover of 1 cm or more (official) | Saskatoon 127.7; Regina 124.8; Prince Albert 143.8 | days/yr | 1981-2010 | ECCC normals API | full data | High |
| Season's deepest snow (complete winters only) | Saskatoon mean 21.5 (8 to 56); Regina 24.5 (11 to 50); Prince Albert 28.6 (11 to 47) | cm | 23 to 29 winters, 1981-2010 | computed | full data | High |
| Lasting snow cover (2 cm or more, in runs of 14 days or longer) | starts about Dec 2 (Saskatoon, Regina) and Nov 20 (Prince Albert); ends about Mar 17 (Saskatoon, Regina) and Mar 26 (Prince Albert) | date | same | computed | full data | Medium (the definition is ours) |
| Snowfall, Saskatchewan | 145 cm/yr average | cm | provincial | Wikipedia, already in the Project ecosystem-gaps doc | (prior) | Low |

### 2.10 How fast weather systems move, and how much warning the sky gives

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Delay of the pressure pattern, Edmonton to Saskatoon (479 km) | 7 h in Oct to Mar (peak r 0.93); 9 h in Apr to Sep (r 0.87). This means about 1,640 and 1,280 km/day | hours; km/day | hourly station pressure filtered to keep 1 to 6 day swings, UTC-aligned, 2001-2006 | computed (Edmonton Int'l A 1865, Saskatoon 3328, Winnipeg 3698 hourly) | full data | High for the pattern speed along this line |
| Saskatoon to Winnipeg (708 km) | 11 h cold season, 14 h warm season: about 1,550 and 1,210 km/day | hours; km/day | same | computed | full data | High |
| Edmonton to Winnipeg (1,187 km) | 18 h and 24 h: about 1,580 and 1,190 km/day | hours; km/day | same | computed | full data | High |
| Alberta clipper average speed (the storm centre) | about 35 km/h (about 840 km/day). Crossing the continent takes 3 to 5 days. 5 to 20 per season, mostly Dec and Jan. Temperature can drop up to 16 C in 10 to 12 h; winds can top 65 km/h | km/h | prairies | [Canadian Encyclopedia, Alberta clipper (Serralheiro-O'Neill 2021)](https://thecanadianencyclopedia.ca/en/article/alberta-clipper) | full text | Medium (encyclopedia; slower than the pattern speed computed above) |
| One clipper case | the low went from the Rocky Mountain lee to northern Minnesota in about 21 h. Typical clipper snow is 8 to 15 cm in 3 to 6 h. Clippers are hard to forecast more than 12 h ahead | hours; cm | Nov case study | [COMET/NOAA training module](https://www.meted.ucar.edu/norlat/snow/alberta_clipper/print.php) | full text | Medium |
| Real precipitation starts (at least 24 h dry before, then 3 or more of the next 6 h wet) | 46.6 per year | events/yr | Saskatoon 1991-2010 | computed | full data | High |
| Sky "cloudy or mostly cloudy" before a cold-season start | 3 h before: 0.76; 6 h: 0.65; 12 h: 0.54; 24 h: 0.45. All hours on average: 0.39 | fraction | Saskatoon Oct to Mar | computed | full data | High |
| Same, warm season | 3 h: 0.89; 6 h: 0.79; 12 h: 0.62; 24 h: 0.53. All hours: 0.47 | fraction | Apr to Sep | computed | full data | High |
| Pressure falling (more than 0.1 kPa in 12 h) before a start | 0.55 at 3 to 6 h before; 0.46 to 0.51 at 12 h; 0.43 to 0.46 at 24 h. All hours: 0.39 to 0.41 | fraction | same | computed | full data | High |
| Chance of 1 mm or more tomorrow, given today's noon 24 h pressure change (warm season) | fall over 0.8 kPa: 0.30; rise over 0.8 kPa: 0.16. Base chance 0.23 | probability | Saskatoon 1991-2010 | computed | full data | High |
| Same, cold season | fall over 0.8 kPa: 0.18; the steady classes 0.10 to 0.15. Base 0.14 | probability | same | computed | full data | High |
| Chance of 1 mm or more tomorrow, given the noon wind direction (cold season) | E 0.29; SE 0.22; NE 0.18; S 0.14; SW 0.11; N, W, NW 0.08 to 0.09. Base 0.14 | probability | same | computed | full data | High |
| Same, warm season | SE 0.32; E 0.30; NE 0.25; SW 0.22; W 0.21; N and S 0.20; NW 0.16. Base 0.23 | probability | same | computed | full data | High |
| Persistence ("tomorrow like today") | warm season: P(wet tomorrow) 0.35 if today was wet (1 mm or more), 0.19 if dry. Cold season: 0.27 vs 0.12 | probability | same | computed | full data | High |
| Cold-front sign: Tmax drops 10 C or more the next day, cold season | base 0.029. After a noon 24 h pressure fall over 0.8 kPa: 0.047 | probability | same | computed | full data | High (a weak sign) |

### 2.11 Folk and ethnographic weather signs

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Inuit forecasting signs and skill | clouds (11 named forms), wind, stars, sun, moon, ravens, dogs. Forecasts "used to work"; they began failing in the 1990s as day-to-day persistence fell | qualitative; r about 0.8 | Baker Lake and Clyde River | Weatherhead et al. 2010 (in design 24) | (design 24) | Medium |
| Guatemalan traditional rain calls | 22% correct; best single signs 20 to 37% | % | Solola | Wikifarmer summary (in design 24) | (design 24) | Low |
| UK folklore, physical basis (Met Office) | "red sky at night": largely correct (high pressure). Pine cones open in dry air: correct. "Rain before seven, fine by eleven": often correct. "Too cold to snow": not correct in the UK. Cows lying down before rain: false. No measured accuracy given | qualitative | UK, 2017 | [Met Office press release, 18 Jul 2017](https://www.metoffice.gov.uk/about-us/news-and-media/media-centre/weather-and-climate-news/2017/do-cows-really-lie-down-when-its-about-to-rain) | full text | Medium (verdicts only, no numbers) |
| Measured value of the signs a forager can actually see at 52 N | see 2.10: east or southeast wind, thickening cloud and falling pressure all raise the chance of precipitation; their value fades from about 12 h to 24 h ahead | probability | Saskatoon | computed | full data | High |

### 2.12 How an ice-age climate would change these patterns

| Quantity | Value (range) | Units | Where/when | Source | Read | Confidence |
|---|---|---|---|---|---|---|
| Wind direction near the ice edge (dune and lake-shore evidence) | 71 of 81 dated wind records are westerly. The 10 easterlies are mostly Alberta and Saskatchewan dunes after about 15 ka and lake spits. These easterly records lie within about 150 km of the ice margin | count; km | southern Laurentide margin, from the Last Glacial Maximum (about 21,000 years ago) through deglaciation | [Conroy, Karamperidou and Grimley 2025, Quaternary Research](https://core-cms.cambridgecore.org/core/services/aop-cambridge-core/content/view/B3F7672CDF24E4368A0064CBE4EE11F1/S0033589424000620a.pdf/near-surface-winds-at-the-southern-laurentide-ice-margin-through-the-last-deglaciation.pdf) | full text | High |
| Western Canada (52 to 58 N, 110 to 120 W) in the iTRACE model | westerly until 16 ka, then easterly. Weaker between 14 and 12 ka. North-south component northerly until 14 ka, then southerly. Dunes show easterly to southeasterly winds from 13 to 9 ka. Near-surface winds weaker over formerly glaciated land by 12 to 11 ka | direction | model, 1.9 x 2.5 degree grid, monthly | same | full text | Medium (coarse model) |
| Why: katabatic flow plus the ice-sheet high | the northeasterlies come from the anticyclone (high-pressure area) over the ice plus katabatic drainage off the ice. Above 912 hPa the flow stays westerly, which shows the effect is shallow, near the ground. The high weakened and moved northeast as the ice shrank | mechanism | same | same | full text | High |
| Season of strong ice-edge winds | dust and sand moved mainly in winter, spring and fall. Modelled wind speeds in those seasons fell from 16 to 12 ka | season | same | same | full text | Medium |
| Dune-dated winds near 56 to 59 N | High Level, northern Alberta: NE then SE winds from 13.4 ka; SE winds from about 11.7 to 11.0 ka, explained as anticyclonic flow around a high fixed over the ice sheet; E winds later; dunes stopped about 10.3 ka as boreal forest grew. Fontas River, BC: NW winds funnelled between the two ice sheets (katabatic) before about 13 ka; W winds from 12.9 to 11.7 ka | ka; direction | northern Alberta and NE British Columbia | [Wolfe, Paulen, Smith and Lamothe 2007, GSC Current Research 2007-B4](https://download-telecharger.services.geo.ca/pub/nrcan_rncan/publications/STPublications_PublicationsST/223/223690/cr_2007_b04.pdf) | full text | High |
| Post-glacial dunes in Saskatchewan and Alberta | more than 120 dune fields on the Canadian northern Great Plains. Relict post-glacial dunes 17,000 to 11,000 years old survive only in boreal forest north of about 53 N | count; years | Alberta, Saskatchewan, Manitoba | [Wolfe, Ollerhead and Huntley 2004, GSA abstract](https://gsa.confex.com/gsa/2004AM/webprogram/Paper76312.html) | abstract | Medium |
| Katabatic wind speed at the ice margin, Last Glacial Maximum, January | mean above 14 m/s (above 50 km/h) along the margins. South of the ice, winds are weaker but keep a northerly part all the way to the Gulf of Mexico. At a southern-margin site, cold-season winds blew steadily from about 60 degrees (NE), downslope | m/s | 21 ka, Polar MM5 model | [Bromwich et al. 2004, J. Climate 17:3415-3433](https://polarmet.osu.edu/PolarMet/PMGFulldocs/bromwich_toracinta_jc_2004.pdf) | full text | Medium (Last Glacial Maximum ice was far bigger than at 12 ka) |
| Same team, another write-up | January katabatic means "exceed 25 m/s" along the margins | m/s | 21 ka | [Bromwich et al., AMS conference paper](https://ams.confex.com/ams/pdfpapers/61200.pdf) | full text | Low (conflicts with the 14 m/s in the journal paper; use the journal value) |
| Ice-sheet high, storm tracks and temperature, Last Glacial Maximum | a large high centred west of Hudson Bay. Winter jet split around the ice. January cyclones run along the ice edges and south across the US southwest. Winter 2 m temperature below -25 C along the ice axis. In summer, storms form along the cold-warm boundary and cross the southern margin, with about 60% of precipitation falling Jun to Aug there | various | 21 ka | Bromwich et al. 2004 (journal) | full text | Medium |
| Summer at the southern margin, Last Glacial Maximum, June | one 8-day period brought 70 mm of rain; 5 to 10 m/s upslope winds carried Gulf moisture. Days near the ice peaked just above 0 C | mm; m/s | 21 ka, Illinois margin | Bromwich et al., AMS conference paper | full text | Low to Medium |
| How much colder at 12 ka | about 4 C colder in summer on the prairies (pollen). The hemisphere-wide coldest-month series is -3.53 C at 10.9 ka | C | prairies; Northern Hemisphere | from design 33's sources (not re-checked here) | (design 33) | Medium |

## 3. How the sim should use it

Design files read: 24-weather-forecasting.md, 33-slow-climate.md, 23-boats-water-travel.md, 32-barriers-travel-cost.md, 28-fire-keeping.md, 18-fire-land-management.md, 19-fuel-limits.md, 21-spoilage-storage-hungry-season.md, 31-living-map.md. None of them was edited.

### A. The daily weather generator, one region-wide process (meets 00-INDEX decision B2 and design 24's precondition 3.1)

1. **Precipitation occurrence.** Use a first-order Markov chain with the monthly P(W|W) and P(D|D) from 2.1. Use Prince Albert for the parkland and boreal edge (it has no gaps) and Saskatoon for grassland. Smooth between months as ClimGen does.
   - Wet-day amounts: gamma with the mean from 2.1. The fitted gamma shape is about 0.3 to 0.7. Check the sizes of the largest days against 2.1 (8 to 11 days a year of 10 mm or more; 1.6 to 2.0 days of 25 mm or more).
2. **Temperature.** Use the monthly mean plus a residual.
   - Residual spread: the sd from 2.2, set separately for wet and dry days. Wet days are cooler by 2.3 to 4.5 C from April to October.
   - Carry-over and the high-low link: the WGEN lag-0 and lag-1 matrices in 2.2, which change strongly by season (winter carry-over 0.77, summer 0.55 to 0.58).
   - This one choice makes winter cold snaps last several days (mean 2.6 to 2.8 days, up to 19) and summer days more independent.
3. **Wind.**
   - Hourly or daily speed: Weibull with k about 2.0 and the monthly c from 2.3.
   - Daily-mean carry-over is weak (r 0.28).
   - Direction: draw from the seasonal 8-sector table.
4. **Make storms move, rather than drawing each cell at random.** The Markov parameters describe one point. To get "systems roll across the map" (decision B2), move a weather pattern across the 220 km map at 1,200 to 1,650 km/day, so a front crosses in about 3 to 4.5 h. Within one day, the whole map is then nearly in step. Precipitation, cloud, pressure tendency and wind shift should come from the same moving feature, so that design 24's lead-ins are physical rather than planted.
5. **Check the generator against real data.** After 100 synthetic years, every number in 2.1 to 2.3 should come back:
   - wet days a year about 110 to 121;
   - summer dry-spell 95th percentile 8 to 9 days;
   - January Tmean sd about 8.9 C with lag-1 about 0.80;
   - July sd 3.2 C with lag-1 about 0.62.

### B. Design 24 (forecasting): replace the "lead time" ASSUMPTION in 3.1

- **Measured lead time.** Thickening cloud and falling pressure raise the chance of precipitation about 3 to 12 hours ahead, and carry little at 24 hours (2.10). The design's "a day or two" lead is too long for this region. Set it from the generator's physics and test it against these numbers.
- **Information check in design 24 section 7.** Use these targets:
  - "tomorrow like today" moves the chance of a wet tomorrow from 0.19 to 0.35 in summer;
  - an east or southeast noon wind raises it from 0.14 to 0.22 to 0.29 in winter;
  - a fast pressure fall gives only a modest lift (0.23 to 0.30 in summer).
  - A good elder should do about this well and no better.
- **The design's "real-world comparison" row.** These Saskatoon numbers are a stronger, local, primary yardstick than the Guatemala magazine figure.
- **Chinooks.** No peer-reviewed source shows true chinooks at 52 N in Saskatchewan. The sim should not plant them. It can have about 1.5 to 2 sudden winter warm-ups a year (2.5).

### C. Design 33 (slow climate)

- **Replace the "Year-to-year spread (noise_t, noise_p)" ASSUMPTION row** (current code: sd 3.5 C and 0.25). Measured values:
  - annual mean temperature: sd about 1.1 to 1.2 C;
  - summer: 1.1 to 1.25 C;
  - winter: 2.6 to 2.7 C;
  - annual precipitation: CV about 0.21 to 0.23;
  - growing-season precipitation: CV 0.27 to 0.30.
  - Carry-over from one year to the next is about 0.
  - The sim's 3.5 C for a whole year is about three times too large. It is close only to the spread of a single month (January sd 4.3 to 4.6 C).
- **Replace the "First frost stand-in (daily mean below 0 C)" ASSUMPTION row** with real minimum-temperature frost:
  - last frost May 20 to 27;
  - first frost Sep 12 to 15;
  - season 108 to 117 days, ranging from 56 to 151 days between years (2.7);
  - a daily range of 9.5 to 14.4 C by month (2.2) lets the sim get Tmin from Tmean.

### D. Other design files

- **Design 32 (barriers), open problem 2 "Frozen ground and ice thickness".**
  - River ice-affected season (2.8): about Nov 5 to Apr 20, 155 to 168 days, sd 7 to 13 days.
  - Lakes: freeze over about mid-November to early December; clear about May 1 to 15.
  - These are dates to check the model against, not a growth model. A freezing-degree-day ice-growth source is still needed.
- **Design 23 (boats), "Capsize chance per day: function of wind" ASSUMPTION.**
  - Use the wind distributions in 2.3 (99th percentile hourly 35 to 44 km/h; about 30 days a year with an hour above 40 km/h at Saskatoon).
  - Open water exists roughly April 20 to November 5 on rivers, and May to November on lakes.
- **Design 28 (fire keeping), "Hearth out chance per night, by weather" and "Carried ember survival" ASSUMPTION rows.** These now have real weather to read: wet days, wind, freezing rain 8 days a year. The rates themselves are still unsourced.
- **Design 18 (fire land management).** The generator feeds `fuel_moisture` and wind. Spring has the most easterly winds and the highest wind speeds (April and May), and blowing dust peaks in May (2.3, 2.6).
- **Design 31 (living map), snowmelt peak.** The generator supplies a real snowpack:
  - mean deepest snow 21 to 29 cm;
  - cover from about Dec 1 to Mar 20;
  - years range from 8 to 56 cm.
- **Design 19 (fuel) and design 21 (storage).**
  - Cold spells (2.2) set fuel demand.
  - Freezing caches are safe roughly from mid-November to mid-March.
  - Drying needs dry spells: mean 3.1 to 3.4 days in summer, with 95th percentile 8 to 9.

### E. Ice-age version (12,000 years ago, map with the ice margin)

- **Shift the temperature means** by design 33's offsets. Keep the daily spread structure from section 2 unless a source says otherwise. No source was found on daily spread in the Late Glacial.
- **Add an ice-edge wind field.** Within about 150 km of the ice margin, near-surface winds blow off the ice, from the NE, E or SE, mainly in winter, spring and fall (Conroy et al. 2025; Wolfe et al. 2007). The effect is shallow, so upper-level storm steering stays westerly.
  - Strength: no number exists for 12 ka. The only number is from the much larger Last Glacial Maximum ice: monthly means above 14 m/s at the margin in January. Treat any 12 ka value as an ASSUMPTION scaled down from that.
- **Directions at the map.** Saskatchewan dunes show easterly to southeasterly winds from 13 to 9 ka. This reverses today's south, west and northwest winds. It changes:
  - which way fires spread (design 18);
  - which way snow drifts;
  - how dunes form (design 30 geology).
- **Storm tracks.** At the Last Glacial Maximum, cyclones ran along the ice edge, and summer storms formed on the cold-warm boundary at the southern margin. A Late Glacial map can let more summer storms and rain form near the ice edge. That is a direction to aim for, not a number.

## 4. GAPS

1. **Blizzard climatology conflict.** PARC shows 15 to 25 blizzard hours a year for Saskatoon. Hourly data for 1991-2010 give only about 4 hours a year at the loosest criteria. Possible causes are a different period, different criteria, or the downward trend Lawson found. The official ECCC blizzard criteria could not be confirmed this pass, because the web search budget ran out.
   - Next: Lawson 2003 full text (Natural Hazards 29:123-138, DOI 10.1023/A:1023678823191); Stewart et al. on prairie blizzards; ECCC public alerting criteria page.
2. **True chinook frequency at 52 N in Saskatchewan.** Nkemdirim puts the chinook belt almost entirely in Alberta. No count for Saskatoon or Regina was found.
   - Next: Nkemdirim 1996/1997 papers in Atmosphere-Ocean or the Canadian Geographer; ECCC "chinook" days in the Climatic Atlas.
3. **Hail over an area.** Station hail days (0.4 to 1.1 a year) badly undercount hail over a 220 km region.
   - Next: Etkin and Brun 1999 "A note on Canada's hail climatology" (Int. J. Climatology); Saskatchewan Crop Insurance hail claim frequencies; the Northern Hail Project.
4. **Lake ice dates for named Saskatchewan lakes** (Waskesiu, Emma, Lac la Ronge) and ice thickness by date.
   - Next: ECCC Lake Ice Database (https://data-donnees.ec.gc.ca/data/water/scientificknowledge/lake-ice-database/); the Canadian Ice Database; the NSIDC Global Lake and River Ice Phenology database.
5. **Ice growth model** (cm of ice per freezing degree-day).
   - Next: Stefan's law coefficients from Michel 1971, or Ashton 1986 "River and Lake Ice Engineering"; Environment Canada ice thickness program records.
6. **Plains and Cree ethnographic weather signs, and any measured accuracy.** Not found; the search budget ran out.
   - Next: Leighton 1985 (Woods Cree); the Hind and Palliser expedition journals; Mandelbaum "The Plains Cree"; Ewers "The Blackfeet"; studies testing folk forecasts (for example, Garcia et al. on Andean signs; Lefale 2010 on Samoan signs; the Orlove et al. 2010 review).
7. **Katabatic wind speed at the western Laurentide edge around 12 ka.** Only Last Glacial Maximum model values were found (14 m/s in the journal paper, above 25 m/s in the conference paper; the two conflict).
   - Next: regional high-resolution deglacial model runs (the authors of Conroy et al. 2025 call for them); Schaetzl et al. 2018 on ice-marginal winds; the full text of Wolfe et al. 2004 (Geographie physique et Quaternaire 58), which Erudit blocked behind a bot check.
8. **Daily weather variability in the Late Glacial** (whether the spread or carry-over differed). No source found.
9. **Richardson 1981 original paper** not read (the PDF host blocked it). The method is confirmed through the ClimGen documentation.
10. **Warning-sign sources from textbooks** (for example, how far ahead of a warm front cirrus and halos appear) were not found this pass. The empirical Saskatoon numbers in 2.10 stand in for them.
11. **The method scripts** that produced the computed rows are in the session scratchpad (`/tmp/claude-0/-home-claude/9d23d53a-a153-58a7-a17e-98d8cc885222/scratchpad/scripts/`: `daily.py`, `fix.py`, `hourly.py`, `lead.py`, `extra.py`, `lag.py`, `ice.py`). They will not persist after this session. If reproducibility matters, the coordinator should copy them into the project.
