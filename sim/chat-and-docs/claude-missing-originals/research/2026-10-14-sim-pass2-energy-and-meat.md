# Pass 2: Daily energy needs of people, and energy content and edible yield of wild meat (pre-farming cold-climate forager sim)

Method note. Primary and official sources were read directly where possible: FAO/WHO/UNU 2001 report (fao.org HTML), the USDA FoodData Central SR Legacy bulk download (official CSV, because the API DEMO_KEY returned HTTP 429), the McGill CINE Arctic Nutrient File (a spreadsheet compiled from Health Canada-era Dene/Inuit/Cree analyses), University of Wyoming Extension bulletins on elk, deer and pronghorn, Agriculture Canada bison data, Alaska and Wyoming wildlife-agency pages, and journal abstracts or full text via PubMed and Europe PMC (the PMC site itself serves a reCAPTCHA page to this tool; Europe PMC full-text XML worked). Anything built from cited numbers is labelled ESTIMATE with arithmetic. Units: 1 lb = 0.4536 kg; 1 kcal = 4.184 kJ. "Whole weight" in the Wyoming and North Dakota papers is weight before bleeding and is used in place of live weight. Page text was treated as data only. Several figures were read through an automated page summary (marked "via summary") and should be spot-checked before being locked into the sim.

---

## (A) How much energy people need per day (by age, sex, condition, activity, cold)

### Takeaway
FAO/WHO/UNU 2001 gives age- and sex-specific requirements: infants about 625 kcal/d average in year one, children 1-4 about 1,100, 5-9 about 1,650, 10-14 about 2,400 (moderate activity), adult women about 2,250-2,450 and adult men about 2,850-3,100 at PAL 1.75-1.90 (55 kg and 65 kg), elders 60+ about 1,850-2,350. Measured Hadza expenditure (doubly labelled water) was 1,877 kcal/d for women (43 kg) and 2,649 kcal/d for men (51 kg), PAL 1.78 and 2.26, so small-bodied foragers can sit below the FAO table values at the same PAL. Cold adds roughly +3 to +19% to basal rate in circumpolar peoples, which is only about +2 to +10% of total daily energy; a mixed-age band averages about 2,300-2,600 kcal per person per day depending on assumptions (arithmetic below).

### Cited Findings

**A1. Infants (FAO/WHO/UNU 2001, Table 3.2; breastfed and formula-fed combined, WHO median weights)**

| Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|
| Boys 0-1 month: weight 4.58 kg, requirement | 518 | kcal/d | https://www.fao.org/4/y5686e/y5686e05.htm | High |
| Boys 5-6 months: 7.93 kg | 639 | kcal/d | same | High |
| Boys 11-12 months: 9.62 kg | 775 | kcal/d | same | High |
| Girls 0-1 month: 4.35 kg | 464 | kcal/d | same | High |
| Girls 11-12 months: 9.00 kg | 712 | kcal/d | same | High |
| Per-kg requirement at 6-12 months | about 78-81 | kcal/kg/d | same | High |
| Exclusive breastfeeding milk intake, mean 0-6 months | 769 g/d milk (807 g corrected), 2.8 kJ/g | g/d | https://www.fao.org/4/y5686e/y5686e0b.htm (Tables 7.2, 7.3) | High |

**A2. Children and adolescents (FAO/WHO/UNU 2001, Tables 4.5 boys and 4.6 girls; moderate physical activity; weight at mid-age)**

| Age (y) | Boys kg | Boys kcal/d | Girls kg | Girls kcal/d | Source URL | Confidence |
|---|---|---|---|---|---|---|
| 1-2 | 11.5 | 950 | 10.8 | 850 | https://www.fao.org/4/y5686e/y5686e06.htm | High |
| 2-3 | 13.5 | 1,125 | 13.0 | 1,050 | same | High |
| 3-4 | 15.7 | 1,250 | 15.1 | 1,150 | same | High |
| 4-5 | 17.7 | 1,350 | 16.8 | 1,250 | same | High |
| 5-6 | 19.7 | 1,475 | 18.6 | 1,325 | same | High |
| 6-7 (moderate) | 21.7 | 1,575 | 20.6 | 1,425 | same | High |
| 7-8 | 24.0 | 1,700 | 23.3 | 1,550 | same | High |
| 8-9 | 26.7 | 1,825 | 26.6 | 1,700 | same | High |
| 9-10 | 29.7 | 1,975 | 30.5 | 1,850 | same | High |
| 10-11 | 33.3 | 2,150 | 34.7 | 2,000 | same | High |
| 11-12 | 37.5 | 2,350 | 39.2 | 2,150 | same | High |
| 12-13 | 42.3 | 2,550 | 43.8 | 2,275 | same | High |
| 13-14 | 47.8 | 2,775 | 48.3 | 2,375 | same | High |
| 14-15 | 53.8 | 3,000 | 52.1 | 2,450 | same | High |
| 15-16 | 59.5 | 3,175 | 55.0 | 2,500 | same | High |
| 16-17 | 64.4 | 3,325 | 56.4 | 2,500 | same | High |
| 17-18 | 67.8 | 3,400 | 56.7 | 2,500 | same | High |

- For ages 6-18 the same tables give a light level (15% lower) and a heavy level (15% higher); for example boys 10-11 are 1,825 / 2,150 / 2,475 kcal/d (light / moderate / heavy), and girls 10-11 are 1,700 / 2,000 / 2,300. Ages 1-5 have a single level. — https://www.fao.org/4/y5686e/y5686e06.htm
- FAO's new child values are 16-24% below the 1985 values for ages 1-6 (Table 4.4); do not use older 1,500-2,000 kcal toddler figures. — same URL

**A3. Adults and elders (FAO/WHO/UNU 2001, Tables 5.5, 5.7-5.9; daily kcal at BMR multiple = PAL)**

| Group, body weight | PAL 1.60 | PAL 1.75 | PAL 1.90 | PAL 2.05 | Source URL | Confidence |
|---|---|---|---|---|---|---|
| Women 30-59.9 y, 45 kg | 1,950 | 2,100 | 2,300 | 2,500 | https://www.fao.org/4/y5686e/y5686e08.htm | High |
| Women 30-59.9 y, 55 kg | 2,050 | 2,250 | 2,450 | 2,650 | same | High |
| Women 18-29.9 y, 55 kg | 2,100 | 2,300 | 2,450 | 2,650 | same | High |
| Men 30-59.9 y, 55 kg | 2,400 | 2,650 | 2,850 | 3,100 | same | High |
| Men 30-59.9 y, 65 kg | 2,600 | 2,850 | 3,100 | 3,300 | same | High |
| Men 18-29.9 y, 65 kg | 2,650 | 2,900 | 3,150 | 3,450 | same | High |
| Women 60+ y, 55 kg | 1,850 | 2,050 | 2,200 | 2,350 | same | High |
| Men 60+ y, 65 kg | 2,150 | 2,350 | 2,550 | 2,750 | same | High |

- FAO lifestyle classes: PAL 1.40-1.69 sedentary/light, 1.70-1.99 active, 2.00-2.40 vigorous; "PAL values > 2.40 are difficult to maintain over a long period." — https://www.fao.org/4/y5686e/y5686e07.htm (Table 5.3)
- BMR equations (kcal/d, W = kg): men 18-30 = 15.057W + 692.2; men 30-60 = 11.472W + 873.1; men 60+ = 11.711W + 587.7; women 18-30 = 14.818W + 486.6; women 30-60 = 8.126W + 845.6; women 60+ = 9.082W + 658.5. BMR is 45-70% of total energy expenditure in adults. — https://www.fao.org/4/y5686e/y5686e07.htm (Table 5.2, section 5.2)
- Measured US adults by doubly labelled water (Table 5.10): normal-weight men 20-30 y, 70.7 kg, TEE 3,047 kcal/d, PAL 1.75; men 60-70 y, 67.8 kg, 2,397 kcal/d, PAL 1.61; women 20-30 y, 59.4 kg, 2,428 kcal/d, PAL 1.79; women 60-70 y, 59.0 kg, 2,042 kcal/d, PAL 1.69; at 80+ y men 1,700-1,935 and women 1,356-1,382 kcal/d. — https://www.fao.org/4/y5686e/y5686e09.htm

**A4. Pregnancy and lactation**

| Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|
| Extra energy cost of pregnancy, whole pregnancy | 321 MJ (77,000 kcal) | total | https://www.fao.org/4/y5686e/y5686e0a.htm | High |
| Extra per day, trimester 1 / 2 / 3 | 85 / 285 / 475 | kcal/d | same | High |
| Lactation, exclusive breastfeeding 0-6 months, full cost | 675 | kcal/d | https://www.fao.org/4/y5686e/y5686e0b.htm | High |
| Lactation, well-nourished women using pregnancy fat stores (first 6 months) | 505 | kcal/d | same | High |
| Lactation after 6 months, partial breastfeeding | 460 | kcal/d | same | High |
| Health Canada DRI page, breastfeeding 0-6 months: equation constant "+ 540 - 140" (net +400); 7-12 months "+ 380"; pregnancy constants +200 (normal BMI) added on top of a gestation-week term | as stated | kcal/d | https://www.canada.ca/en/health-canada/services/food-nutrition/healthy-eating/dietary-reference-intakes/tables/equations-estimate-energy-requirement.html (read via summary; canada.ca refused direct curl three times) | Medium-low, verify |

**A5. Hunter-gatherer activity (doubly labelled water)**

| Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|
| Hadza women (n=17, 39.9 y, 43.4 kg, 20.9% fat) TEE | 1,877 +/- 364 | kcal/d | https://pmc.ncbi.nlm.nih.gov/articles/PMC3405064/ (Pontzer et al. 2012, PLoS ONE; text read via https://www.ebi.ac.uk/europepmc/webservices/rest/PMC3405064/fullTextXML) | High |
| Hadza men (n=13, 33.2 y, 50.9 kg, 13.5% fat) TEE | 2,649 +/- 395 | kcal/d | same | High |
| Hadza PAL (TEE / estimated BMR), women / men | 1.78 / 2.26 | ratio | same | High (BMR was estimated, not measured) |
| Western women / men TEE (74.4 / 81.0 kg) | 2,347 / 3,053 | kcal/d | same | High |
| Bolivian farmers, women / men (48.1 / 54.7 kg) | 2,469 / 2,855; PAL 2.11 / 2.08 | kcal/d | same | High |
| Hadza TEE equal to Westerners after controlling for body size and fat-free mass | stated | - | same | High |
| Yakut (Sakha, Siberia, 28 young adults, subsistence plus market foods) TEE men / women | 12,983 / 9,620 kJ/d = 3,103 / 2,299 kcal/d (ESTIMATE conversion /4.184) | kJ/d | https://pubmed.ncbi.nlm.nih.gov/17023706/ (Snodgrass et al. 2006, AJCN) | High |
| Yakut PAL men / women; activity energy men / women | 1.7 / 1.5; 5,248 / 3,203 kJ/d (1,254 / 766 kcal/d) | ratio | same | High |
| Yakut: activity lower than other subsistence groups; those with more traditional subsistence activity had higher TEE and PAL | stated | - | same | High |
| !Kung doubly-labelled-water TEE | not found | - | see Gaps | - |

**A6. Cost of cold**

| Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|
| Indigenous circumpolar BMR above predicted: men | +7 to +19 | % | https://pubmed.ncbi.nlm.nih.gov/12203815/ (Leonard et al. 2002, 109 men, 122 women) | High |
| Same, women | +3 to +17 | % | same | High |
| Non-indigenous northern men / women | +3 to +14 / -7 to +5 | % | same | High |
| Igloolik Inuit BMR above body-surface-area norms; above Schofield body-mass norms | +16-18; +9-10 | % | https://pubmed.ncbi.nlm.nih.gov/28557163/ (Rode and Shephard 1995; 22 women, 30 men, end of winter) | High |
| Inuit BMR higher in older people with more traditional lifestyle and more "country food" | stated | - | same | High |
| Yakut BMR above prediction (n=125, late summer) | +6.5 (6,624 vs 6,218 kJ/d) | % | https://pubmed.ncbi.nlm.nih.gov/15736182/ (Snodgrass et al. 2005) | High |
| Yakut RMR males about 1,780 kcal/d, females about 1,450 kcal/d, 7-18% and 7-23% above prediction | as stated | kcal/d | https://news.nd.edu/assets/397352/ocobock_et_al._2020_ajhb_elevated_rmr_among_female_herders_2_.pdf (secondary quote of Snodgrass 2005) | Medium |
| Finnish reindeer herders RMR (January), women n=5 / men n=15 | 1,798 +/- 216 / 1,753 +/- 503 | kcal/d | same (Ocobock et al. 2020) | Medium (tiny sample) |
| Female herders' RMR under-predicted by equations | by 25.2 +/- 5.9 | % | same | Medium |
| Non-shivering thermogenesis up to +30% of energy expenditure; shivering can lift expenditure 3-5 times above BMR | as stated | - | https://pmc.ncbi.nlm.nih.gov/articles/PMC11486477/ (J Appl Physiol 2024 review; text via Europe PMC) | Medium |
| Cold-weather military field exercise, DLW: total expenditure up to 4,558+ kcal/d at 2,220-3,100 m altitude; ski marching with 45 kg packs 4,732-6,155 kcal/d | as stated | kcal/d | same | Medium (soldiers, heavy loads; an upper bound, not forager life) |
| Heavy cold-weather clothing and load add their own metabolic cost | stated, no number | - | same | Medium |

### Inferences (ESTIMATE, arithmetic shown)

1. Cold surcharge on total daily energy. BMR share of TEE is 1/PAL (FAO: 45-70%). At PAL 1.8 a +7% to +19% BMR rise is +7%/1.8 = +3.9% to +19%/1.8 = +10.6% of TEE; the more conservative +3% to +10% BMR range gives +1.7% to +5.6%. Use +5% as a base cold surcharge and +10% as a hard-winter case. Clothing and snow-walking costs are not quantified in the sources found and could add more.
2. Band average kcal per person per day (assumed age structure, no source: 100 people = 3 infants under 1; 11 aged 1-4; 11 aged 5-9; 10 aged 10-14; 8 aged 15-18; 24 women and 24 men aged 19-59; 4.5 women and 4.5 men aged 60+). Per-group values from tables above: infant 625; 1-4 = 1,122 (mean of boys 1,169 and girls 1,075 over ages 1-4); 5-9 = 1,640; 10-14 = 2,408; 15-18 = 2,900 (boys 3,300, girls 2,500); women 2,450 (55 kg, PAL 1.90); men 3,100 (65 kg, PAL 1.90); women 60+ 1,850 (PAL 1.60); men 60+ 2,150 (PAL 1.60).
   - Sum: 3x625 = 1,875; 11x1,122 = 12,342; 11x1,640 = 18,040; 10x2,408 = 24,080; 8x2,900 = 23,200; 24x2,450 = 58,800; 24x3,100 = 74,400; 4.5x1,850 + 4.5x2,150 = 18,000. Total 230,737 kcal / 100 people = 2,307 kcal per person per day.
   - Pregnancy and nursing add-on (fractions are assumptions, not sourced): 20% of adult women pregnant at an average 77,000 kcal / 280 d = 275 kcal/d, and 20% nursing at about 480 kcal/d: 0.2x275 + 0.2x480 = 151 kcal per adult woman per day; x24 women = 3,624 kcal band total; band mean becomes (230,737 + 3,624)/100 = 2,344. If infants are fed purely by milk (their 625 is already in the mother's lactation cost) drop them from the head count: 2,397 kcal per remaining person.
   - Cold surcharge: x1.05 = 2,461; x1.10 = 2,578. So a defensible sim range is 2,300 (mild) to 2,600 (hard winter) kcal per person per day, with a point value of about 2,450.
3. Sanity check against measurement. The FAO table at 45 kg, PAL 1.75 gives 2,100 kcal for a woman, versus Hadza women measured at 1,877 (43.4 kg): the table is about 10% above the measured value. FAO at 50 kg men, PAL 2.05 gives about 2,950 versus Hadza men measured at 2,649 (50.9 kg): about 10% above. So for small-bodied foragers the FAO-table-based band average is probably a mild overestimate, which roughly offsets a 5-10% cold surcharge.
4. Body weight assumptions to use: Hadza women 43 kg and men 51 kg (Pontzer); FAO tables above use 55 kg women and 65 kg men; FAO mid-age weights for children are in the table in A2.

**Sim use (A):** Food demand per person per day (kcal): infant 625 (milk, charge to mother); age 1-4 1,100; 5-9 1,650; 10-14 2,400; 15-18 girls 2,500 and boys 3,300; adult woman 2,450; adult man 3,100; elder woman 1,850; elder man 2,150; add +85/+285/+475 kcal for pregnancy by trimester and +505 to +675 for nursing under 6 months (+460 after); multiply everything by 1.05 in cold seasons and 1.10 in hard winter; band average about 2,300 (mild) to 2,600 (hard winter), point value 2,450; allow -10% for small-bodied (43-51 kg) adults. A sim "heavy work" ceiling is PAL 2.4 (about 3,500 kcal for a 65 kg man).

### Gaps
- Health Canada / Institute of Medicine DRI age-by-sex EER tables (the 2005 report's life-stage tables): the NAP chapter pages returned only partial text and canada.ca refused three direct requests; only the equations page was read, via a summary. FAO/WHO/UNU was used as the primary table instead.
- !Kung doubly-labelled-water or time-motion energy expenditure: not found (see consolidated list).
- A measured free-living energy expenditure figure for a clothed, cold-climate forager (Inuit or Evenki doubly labelled water): not found; only BMR/RMR elevations and military data were found.
- Age structure of a real forager band: not sourced; the pyramid used above is an assumption.

---

## (B1) Big game: weights, dressed weight, edible meat, and kcal

### Takeaway
Wyoming meat-lab data give the cleanest conversions for cervids: whole weight x 0.70 = field-dressed; field-dressed x 0.83 = skinned carcass; boneless meat = 50% of field-dressed for elk, 48% for mule deer and pronghorn, which is about 34-35% of whole (live-equivalent) weight. Locker-plant yields are lower (43% of field-dressed for elk). Pure lean cervid meat is about 100-125 kcal/100 g (1,000-1,250 kcal/kg), but boneless meat as actually cut with its fat is 155-222 kcal/100 g in the Wyoming analyses; bison carcass dressing is 56-62% and saleable meat about 78% of cold carcass in feedlot animals. Organ, marrow and fat yields per animal were not found.

### Cited Findings

**B1.1 Weights and yield conversions (measured)**

| Animal | Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|---|
| Elk (Wyoming meat lab, 6 bulls, 6 cows) | Field-dressed weight (carcass with head and hide, legs cut at knees, viscera out), bulls / cows | 437 / 339 | lb (198 / 154 kg) | https://www.wyoextension.org/agpubs/pubs/B-594R.pdf | High |
| Elk | Boneless lean, bulls / cows | 218 / 169 | lb (99 / 77 kg) | same | High |
| Elk | Conversions for bull: whole weight 568 lb = 1.42 x field-dressed 400; field-dressed = 0.70 x whole; skinned carcass 332 lb = 0.83 x field-dressed; boneless lean 166 lb = 0.50 x field-dressed | factors | - | same | High |
| Elk | Boneless lean as share of field-dressed weight (study carcasses); locker-plant average (56 carcasses) | 50; 43 | % | same | High |
| Elk | Locker-plant average: clean-dressed weight 305 lb, boneless 159 lb | 305; 159 | lb | same | High |
| Elk | Wyoming 2001 age-weighted average field-dressed 328.2 lb gives 164.1 lb boneless; calves 184 lb (boneless 92); bulls 10.5+ y 540 lb (boneless 270) | lb | - | same | High |
| Elk | Boneless composite (fat and lean ground together), bulls / cows / lean only (USDA 1989) | 155 / 205 / 111 | kcal/100 g | same | High |
| Elk | Composition bulls / cows: protein 23 / 21.8%, fat 4.5 / 7.8%, moisture 72.4 / 68.2%; bull fat reduced by about 40 days of rut | % | - | same | High |
| Mule deer (6 bucks, 6 does) | Field-dressed weight, bucks / does | 113.7 / 92.6 | lb (51.6 / 42.0 kg) | https://www.wyoextension.org/agpubs/pubs/B-589R.pdf | High |
| Mule deer | Conversions: whole 142 lb = 1.42 x field-dressed 100; field-dressed = 0.704 x whole; skinned 84 = 0.84 x field-dressed; boneless 48 = 0.48 x field-dressed | factors | - | same | High |
| Mule deer | Boneless cuts, bucks / does | 54.6 / 44.4 | lb (24.8 / 20.1 kg) | same | High |
| Mule deer | If rib and flank lean (often discarded) is dropped | 43-44 | % of field-dressed | same | High |
| Mule deer | Wyoming 2001 weighted average field-dressed (all deer including fawns) 111.1 lb, boneless 53.3 lb | lb | - | same | High |
| Mule deer | Boneless composite bucks / does / lean only (USDA 1989) | 222 / 206 / 120 | kcal/100 g | same | High |
| Mule deer | Composition: protein 22.3 / 22.6%, fat 10.6 / 9.2% (lean only 2.4%), moisture 66.7 / 68.0% | % | - | same | High |
| Pronghorn (7 males, 6 females) | Field-dressed weight | 76.7 / 68.5 | lb (34.8 / 31.1 kg) | https://www.wyoextension.org/agpubs/pubs/B-565R.pdf | High |
| Pronghorn | Semi-boneless retail cuts: 57.1% of field-dressed; boneless about 48% (Table 3: 30 lb gives 14.4 lb; 50 lb gives 24.0 lb) | % | - | same | High |
| Pronghorn | Skinned carcass separable: lean 76.6%, bone 18.6%, fat 4.8% (males); lean 77.5, bone 19.1, fat 3.9 (females) | % | - | same | High |
| Pronghorn | Composition males: protein 22.1%, ether extract 6.2%, moisture 70.0%, energy 1.8 kcal/g (females 1.7) | as stated | - | same | High |
| Pronghorn | Adult weight, mature males / females | 70 / 56 | kg | https://esask.uregina.ca/tmc_cms/modules/customcode/includes/print_entry.cfm-entryid=73510AE3-1560-95DA-43F26AA5E3D46EFB.html (via summary) | Medium |
| Pronghorn | "On average, pronghorn weigh 90-150 pounds" (41-68 kg) | lb | - | https://wgfd.wyo.gov/wildlive/american-pronghorn (via summary) | Medium |
| Moose (North Dakota, Shiras, adults 4.5+ y) | Whole weight / field-dressed: bulls 485.8 / 357.2 (n=15); cows 452.1 / 321.7 | kg | - | https://alcesjournal.org/index.php/alces/article/download/107/157/706 (via summary; the paper's Table 9 gives bulls 471.3 / 343.2, internally inconsistent) | Medium |
| Moose | Regression whole = 1.28 x field-dressed + 35.5 kg (n=154, r2 0.93) | equation | - | same | Medium |
| Moose (Alaska) | Adults range 800 lb (small female) to 1,600 lb (large male) (363-726 kg); about 7,000 moose and 3.5 million lb of meat harvested per year (about 500 lb meat per animal on average, a harvest-wide figure) | lb | - | https://www.adfg.alaska.gov/index.cfm?adfg=moose.printerfriendly (via summary) | Medium |
| Bison (Alberta feedlot bulls 2-3 y, n=39) | Live 472.5 kg; hot carcass 279.2 kg; dressing 59.1%; cold 274.6 kg; typical bison dressing 56-62% | kg, % | - | https://www.cmsa-ascv.ca/documents/2000June-00Janzpgs3-6.pdf (Janz, Canadian Meat Science Association; table read from page image) | High (feedlot, not wild) |
| Bison | Saleable trimmed meat as % of cold carcass: bison 77.96%, comparable Canada A beef 71.15% | % | - | same | High |
| Bison | Longissimus lumborum composition: fat 1.6% (beef 7.4%); fat 16.1 and protein 216.4 and moisture 748.9 mg/g (feedlot) | % | - | same | High |
| Bison (parks, Northern Great Plains) | Mean weights: females 5.5+ y 473 kg; males 10.5+ y 816 kg; yearling females 307 kg, yearling males 325 kg | kg | https://agris.fao.org/search/ar/records/65dfc1e64c5aef494fe5178d (via summary of abstract) | Medium |
| Bison | "Mature bulls weigh up to 2000 pounds"; cows "as much as 1,000 pounds" (907 and 454 kg) | lb | https://nps.gov/bica/learn/nature/bison.htm (via summary) | Medium |
| Caribou (Alaska, ADF&G) | Adult bulls average 350-400 lb (159-182 kg), record 700 lb; mature females 175-225 lb (the page's metric conversion "80-120 kg" does not match the pounds; use pounds, 79-102 kg) | lb | https://www.adfg.alaska.gov/index.cfm?adfg=caribou.printerfriendly (via summary) | Medium |
| Reindeer (Nunivak Island, Alaska, January slaughter) | Carcass weight adult males 34.9 kg (n=4), adult females 35.5 kg (n=4), calves 18.6-19.4 kg | kg | https://septentrio.uit.no/index.php/rangifer/article/download/258/245/986 (Renecker et al. 2005, Rangifer 25(2)) | High (semi-domestic, small) |
| Reindeer | Side tissue: lean 71.6-74.1%, bone 18.9-26.1%, fat adult males under 2%, adult females about 9% (subcutaneous 4.8%, intermuscular 3.7%, peritoneal 0.9%) | % of side primals | same | High |
| Reindeer | Edible portion after cooking (bone, fat, trim removed) as % of primal: 48-60%; cooking loss 24-31% | % | same | High |
| Bighorn sheep (Wyoming) | Adult rams 175-300 lb (80-136 kg); ewes 125-200 lb (57-91 kg) | lb | https://wgfd.wyo.gov/media/1394/download (via summary) | Medium |
| Mountain goat (Alaska) | Males average about 260 lb, females about 180 lb, large males up to 350 lb | lb | https://adfg.alaska.gov/static/education/wns/mountain_goat.pdf (via summary) | Medium; contradicted by next row |
| Mountain goat (Montana) | Adult males 135-180 lb (61-82 kg), females 125-155 lb (57-71 kg) | lb | https://fwp.mt.gov/hunt/regulations/mountain-goat (via summary) | Medium; contradicts Alaska row, regional difference or different measure |
| White-tailed deer (Pennsylvania) | Average adult buck about 140 lb (live vs field-dressed not stated); breeding bucks 25-30% heavier at start of rut than at end | lb | https://www.pa.gov/agencies/pgc/wildlife/discover-pa-wildlife/white-tailed-deer (via summary) | Medium-low |
| Blog cross-check (not primary) | Rule of thumb about 55% boneless of field-dressed; bighorn ram 230 lb live, 140 lb dressed, about 80 lb meat (34% of live); blacktail 100 lb live, 60 dressed, 35 meat | as stated | https://backfire.tv/meat-yield-from-big-game-animals-with-stats-for-all-game/ | Low (unsourced hunter blog) |

**B1.2 Energy content per 100 g (USDA FoodData Central SR Legacy, official bulk CSV https://fdc.nal.usda.gov/fdc-datasets/FoodData_Central_sr_legacy_food_csv_2018-04.zip, FDC IDs in brackets; per kg = x10)**

| Food | kcal/100 g | Protein g | Fat g | kcal/kg | Confidence |
|---|---|---|---|---|---|
| Bison, separable lean, raw [173851] | 109 | 21.6 | 1.8 | 1,090 | High |
| Bison, top round lean raw [172601] / sirloin [172564] | 122 / 113 | 23.3 / 21.4 | 2.4 / 2.4 | 1,220 / 1,130 | High |
| Bison, ground raw [174421] | 223 | 18.7 | 15.9 | 2,230 | High |
| Bison, ground, grass-fed, raw [175293] | 146 | 20.2 | 7.2 | 1,460 | High |
| Bison, lean roasted [173852] | 143 | 28.4 | 2.4 | 1,430 | High |
| Elk, raw [175301] | 111 | 23.0 | 1.5 | 1,110 | High |
| Elk, ground raw [174425] | 172 | 21.8 | 8.8 | 1,720 | High |
| Deer (venison), raw [173855] | 120 | 23.0 | 2.4 | 1,200 | High |
| Deer, ground raw [172602] | 157 | 21.8 | 7.1 | 1,570 | High |
| Deer, Sitka (Alaska Native), raw [167622] | 116 | 21.5 | 2.7 | 1,160 | High |
| Moose, raw [174344]; Alaska Native raw [167607] | 102; 103 | 22.2; 22.3 | 0.7; 1.5 | 1,020; 1,030 | High |
| Moose, liver, braised (Alaska Native) [167609] | 155 | 24.4 | 4.9 | 1,550 | High |
| Caribou, raw [173853]; hind quarter raw [168050] | 127; 122 | 22.6; 22.6 | 3.4; 3.4 | 1,270; 1,220 | High |
| Caribou, liver raw [168983] | 122 | 15.0 | 3.9 | 1,220 | High |
| Caribou, tongue raw [168985] | 260 | 13.7 | 22.8 | 2,600 | High |
| Caribou, bone marrow, raw [169800] | 786 | 6.7 | 84.4 | 7,860 | High |
| Caribou, shoulder meat, dried [168049] | 271 | 59.4 | 3.7 | 2,710 | High |
| Antelope (pronghorn), raw [175292] | 114 | 22.4 | 2.0 | 1,140 | High |
| Goat (proxy for mountain goat), raw [175303] | 109 | 20.6 | 2.3 | 1,090 | Medium (domestic goat) |
| Beef suet, raw [170193] (proxy for back or kidney fat) | 854 | 1.5 | 94.0 | 8,540 | Medium (domestic) |
| Beef tallow (rendered) [171400]; lard [171401] | 902 | 0 | 100 | 9,020 | High |
| Beef liver raw [169451]; heart raw [168625]; tongue raw [170196] (proxies for wild organ meat) | 135; 112; 224 | 20.4; 17.7; 14.9 | 3.6; 3.9; 16.1 | 1,350; 1,120; 2,240 | Medium (domestic) |

**B1.3 Energy content from Canadian Indigenous food analyses (McGill CINE Arctic Nutrient File, spreadsheet https://www.mcgill.ca/cine/sites/cine/files/traditional_food_composition_nutribase_cine_2025.xlsx; compiled from Kuhnlein et al. 1994, 2002 and related Dene/Inuit/Cree papers; kcal per 100 g, weighted averages)**

| Food | kcal/100 g | Protein g | Fat g | kcal/kg | Confidence |
|---|---|---|---|---|---|
| Caribou meat, raw (many entries, n up to 8) | 127 (range 109-140) | 22.5 | 3.3 | 1,270 | High |
| Caribou meat, dried | 317 (257-333) | 62.8 | 6.1 | 3,170 | High |
| Caribou fat, raw (back/body fat) | 828 | 2.8 | 90.4 | 8,280 | High |
| Caribou bone marrow, cooked | 408 (fat 41 g, water 49 g) | 8.9 | 41 | 4,080 | Medium (cooked, diluted) |
| Caribou liver, raw / heart raw / tongue cooked | 124 / 105 / 326 | 20 / 19.8 / 20 | 2.9 / 2.8 / 27 | 1,240 / 1,050 / 3,260 | High |
| Moose meat, raw | 117 (110-124) | 22.5 | 2.3 | 1,170 | High |
| Moose meat, dried | 375 | 80 | 4.8 | 3,750 | High |
| Moose fat, raw | 834 | 2 | 91 | 8,340 | High |
| Moose bone marrow, cooked / raw (raw row reads kcal 441 with water 7.7 g and fat 44 g, internally inconsistent; do not use) | 822 / 441 | 0.9 / 9 | 91 / 44 | - | Low |
| Moose liver raw / kidney raw | 128 / 86 | 21.8 / 17 | 2.0 / 1.3 | 1,280 / 860 | High |
| Bear meat, raw | 128 | 22 | 4 | 1,280 | Medium |

**Sim use (B1 conversions):** edible boneless meat = 35% of live (whole) weight for elk and deer, 34% for pronghorn; use 45% of live for fat-finished bison and 37% for moose (estimates below); lean-only kcal/kg: bison 1,100, elk 1,100, deer 1,200, moose 1,100, caribou 1,270, pronghorn 1,140; boneless-as-cut kcal/kg with trim fat: elk 1,550-2,050, mule deer 2,060-2,220, pronghorn 1,800; fat 8,300-9,000 kcal/kg; bone marrow 7,900 kcal/kg raw (caribou).

### Inferences (ESTIMATE, arithmetic shown)

1. Elk bull: boneless 218 lb = 98.9 kg x 1,550 kcal/kg (155 kcal/100 g composite) = about 153,000 kcal; cow: 76.7 kg x 2,050 = about 157,000 kcal; lean-only basis (111 kcal/100 g) bull = 98.9 x 1,110 = about 110,000 kcal. Boneless share of whole (live) weight: 218 / (437 x 1.42) = 35.1% for both sexes.
2. Mule deer buck: 54.6 lb = 24.8 kg x 2,220 = about 55,000 kcal; doe: 44.4 lb = 20.1 kg x 2,060 = about 41,500 kcal. Boneless share of whole weight: 0.48 / 1.42 = 33.8%.
3. Pronghorn male: boneless 0.48 x 34.8 kg = 16.7 kg x 1,800 kcal/kg (1.8 kcal/g, Table 2) = about 30,000 kcal; live (whole) weight is not given in B-565R, so whole = 1.42 x field-dressed = 49 kg is an ESTIMATE using the elk and deer factor (Hay et al. 1961, as cited by Wyoming).
4. Moose (ESTIMATE, no measured boneless figure found): North Dakota bull field-dressed 357.2 kg x 0.50 (elk boneless factor) = 178.6 kg boneless = 36.8% of whole 485.8 kg; x 1,100 kcal/kg lean = about 196,000 kcal; cow 321.7 x 0.50 = 160.8 kg, 35.6% of whole. The ADF&G harvest-wide figure (3.5 million lb / 7,000 moose = 500 lb or 227 kg meat per animal, if the numbers describe the same animals) is consistent with this order of magnitude for large Alaska moose.
5. Bison (feedlot bull): 274.6 kg cold carcass x 0.7796 = 214 kg saleable = 45.3% of live 472.5 kg; x 1,090 kcal/kg (lean) = 233,000 kcal, up to x 1,460 (grass-fed ground) = 313,000 kcal. A wild cow (473 kg) with the same ratios gives 473 x 0.591 x 0.7796 = 218 kg, and a wild 816 kg bull gives 376 kg, but wild animals are leaner and carry less hump fat trim, so treat these as an upper bound. Lower bound by Wyoming cervid factor: 35% of live weight = 166 kg (cow) and 286 kg (bull).
6. Caribou: if the Wyoming 35% factor applies, a 159-182 kg bull gives 56-64 kg boneless x 1,270 = 71,000-81,000 kcal; the Nunivak reindeer give a lower anchor: 34.9 kg carcass x 0.741 lean = 25.8 kg x 1,270 = about 33,000 kcal (adult female 35.5 x 0.716 = 25.4 kg lean plus about 1.6 kg trimmable fat x 8,280 = about 13,000 kcal more). Caribou factor is uncertain.
7. Bighorn ram (80-136 kg) x 0.35 = 28-48 kg boneless; ewe (57-91 kg) x 0.35 = 20-32 kg; mountain goat 61-118 kg male x 0.35 = 21-41 kg (low confidence; goat and sheep bone-to-meat ratio not found). The 0.35 factor agrees with the unsourced blog's 34% for bighorn.
8. Person-days at 2,400 kcal/d: elk bull 153,000/2,400 = 64; mule deer buck 55,000/2,400 = 23; pronghorn 30,000/2,400 = 12.5; moose bull 196,000/2,400 = 82; bison 233,000/2,400 = 97.
9. Organs, marrow and fat are on top of boneless meat but their per-animal weights were not found; per-kg energy values are in B1.2 and B1.3.

### Gaps
- Per-animal edible organ, marrow and back-fat weights (liver, heart, kidneys, tongue, marrow, rendered fat) for any of the listed species: not found.
- Measured live weight to field-dressed to boneless yield for wild bison, caribou, bighorn sheep, mountain goat and white-tailed deer: not found; only feedlot bison, farmed-reindeer carcasses and Wyoming elk/mule deer/pronghorn were measured.
- Whether the Alaska caribou weights are live or dressed: the page does not say.

---

## (B2) Small game, waterfowl and fish

### Takeaway
Small mammals dress out at about half of live weight (beaver 54.5% slaughter yield, with carcass 73% meat, 20% bone, 7% fat), and their meat is 120-165 kcal/100 g raw. Wild duck and goose are fatty with skin (210 and 270-290 kcal/100 g) but lean without (123-133 kcal/100 g breast). Freshwater fish are 85-135 kcal/100 g raw with fillets only 30-50% of round weight; yields for pike and whitefish were not found.

### Cited Findings

| Animal | Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|---|
| Snowshoe hare | Adult weight | 1.1-1.8 (2.5-4 lb) | kg | https://www.maine.gov/ifw/docs/species_planning/mammals/snowshoehare/speciesassessment.pdf (via summary) | Medium |
| Snowshoe hare | Wild rabbit/hare meat raw, USDA [174347] | 114 kcal/100 g (protein 21.8, fat 2.3) = 1,140 kcal/kg | - | USDA SR Legacy CSV (URL above) | High (rabbit proxy) |
| Hare (Lepus, Dene food analyses) | Meat raw, weighted average | 88.7 (rows 105, 96, 23: the 23 row is an obvious error) kcal/100 g; protein 21.6; fat 1.1 | - | CINE xlsx (URL above) | Medium |
| Arctic hare | Meat raw: 64 kcal/100 g with 21.5 g protein (internally inconsistent, protein alone is 86 kcal) | do not use | - | https://journalhosting.ucalgary.ca/index.php/arctic/article/download/73390/55203 (Warltier et al. 2021 supplement, via summary) | Low |
| Hare/rabbit | Dressing percentage and meat yield | not found (farmed brown hare study gave carcass weights 2,022-3,391 g and "dressing out percentages did not change" with age, no value) | - | https://www.cambridge.org/core/journals/animal/article/abs/effect-of-age-and-gender-on-carcass-traits-and-meat-quality-of-farmed-brown-hares/AEAF781B45EC2E11E5C787579A43FB2C | Low |
| Beaver (Alaska) | Adult weight | 40-70 lb (17-32 kg), old animals about 100 lb | - | https://www.adfg.alaska.gov/index.cfm?adfg=beaver.printerfriendly (via summary) | Medium |
| Beaver (Polish, 10 animals, 7-19 y, 15.5-20.8 kg) | Slaughter yield 54.5%; carcass 73% meat, 20% bone, 7% fat | % | - | https://food.actapol.net/volume1/issue1/abstract-7.html | Medium (European beaver, Castor fiber; abstract only) |
| Beaver | Meat 20.5-22.1% protein, 3.7-7.2% fat | % | - | https://www.food.actapol.net/volume1/issue1/abstract-8.html | Medium |
| Beaver meat, USDA raw [175294] / roasted [175295] | 146 / 212 kcal/100 g (fat 4.8 / 7.0) | - | USDA SR Legacy CSV | High |
| Beaver meat, Dene analysis raw / dried | 123 / 287 kcal/100 g (fat 4.9 / 7.0) | - | CINE xlsx | High |
| Beaver tail, baked / feet baked / liver raw | 437 (fat 43 g) / 329 / 122 kcal/100 g | - | CINE xlsx | Medium (n=1 each) |
| Muskrat | Adult weight 2-4 lb (0.9-1.8 kg) | - | https://www.adfg.alaska.gov/index.cfm?adfg=muskrat.printerfriendly (via summary) | Medium |
| Muskrat meat | USDA raw [172518] / roasted [172519] | 162 / 234 kcal/100 g (fat 8.1 / 11.7) | - | USDA SR Legacy CSV | High |
| Muskrat meat | CINE raw | 145 kcal/100 g (protein 25, fat 4.1) | - | CINE xlsx | High |
| Muskrat | Dressing and meat yield | not found | - | - | - |
| Mallard | Weight 1,000-1,300 g | - | https://www.allaboutbirds.org/guide/Mallard/id (via summary) | Medium |
| Canada goose | Weight 3,000-9,000 g | - | https://www.allaboutbirds.org/guide/Canada_Goose/id (via summary) | Medium |
| Wild duck | Yield from 1 lb (453.6 g) ready-to-cook duck: meat and skin 239 g (52.7%); breast meat only 73 g (16.1%) | g | - | USDA SR Legacy food_portion table, FDC IDs 174468, 174469 (URL above) | High (RTC weight, not live) |
| Wild duck | Meat and skin raw [174468] / breast meat only raw [174469] | 211 / 123 kcal/100 g (fat 15.2 / 4.3) = 2,110 / 1,230 kcal/kg | - | USDA SR Legacy CSV | High |
| Wild-type mallards reared in captivity | Carcass yield 74.03%; breast 36.41% and thigh 21.33% of carcass | % | - | https://office2.jmbfs.org/index.php/JMBFS/article/view/11148 | Low-medium (captive-reared, abstract only) |
| Canada goose | Breast meat only, skinless, raw [173634] | 133 kcal/100 g (protein 24.3, fat 4.0) | - | USDA SR Legacy CSV | High |
| Canada goose (James Bay Cree analyses) | Flesh only roasted 200 (fat 7.6); breast with skin roasted 291 (fat 18); leg with skin roasted 344 (fat 26.4); smoked/dried flesh 633 (fat 54) kcal/100 g | - | - | CINE xlsx (Belinsky and Kuhnlein 2000) | High |
| Goose fat | 900 kcal/100 g (USDA [173572]) | - | - | USDA SR Legacy CSV | High |
| Lake whitefish | Raw flesh, USDA mixed species [173711] | 134 kcal/100 g (protein 19.1, fat 5.9) | - | USDA SR Legacy CSV | High |
| Lake whitefish | Raw flesh, CINE (Coregonus clupeaformis; 8 sources; weighted average 99.8, flesh-labelled entries up to 121) | 100-121 kcal/100 g; fat 2.5-4.0 g | - | CINE xlsx | High |
| Whitefish | Smoked/dried flesh 402 kcal/100 g; roe raw 202-214 kcal/100 g; liver raw 104 (USDA [167626]) | - | - | CINE xlsx; USDA | High |
| Northern pike | Raw flesh USDA [173680] / CINE | 88 / 84 kcal/100 g (fat 0.7 / 0.6) | - | USDA; CINE | High |
| Pike liver | raw | 116-156 kcal/100 g | - | CINE; USDA [168021] | Medium |
| Walleye (pike-perch) | Raw [175128]; cooked [171997] | 93 / 119 kcal/100 g (fat 1.2 / 1.6) | - | USDA SR Legacy CSV | High |
| Walleye | Fillets average 50.4% of round weight in November (49.3-49.8% loss to filleting); spring-run fish lose about 60%; older reports: 41.2% recovery (2 fish, 1888), 52.9% (loss 47.1%, 1898) | % | - | https://www2.dnr.state.mi.us/publications/pdfs/DNRFishLibrary/ResearchReports/RR0801-RR0900/RR0845.pdf (Michigan Dept of Conservation Report 845, 1943, 239 fish from Saginaw Bay) | Medium-high (old, 15-inch fish about 1.3 lb, fillet species-specific) |
| Walleye | 14-inch fish about 1 lb gives about 0.3 lb fillet (about 30%), ribs out | % | - | https://www.in-fisherman.com/editorial/fillet-weights-fishery-management/521393 (cites SDSU test, via summary) | Medium-low |
| Northern pike | Post-spawn fish fillets about 7.5% of body weight lower than pre-spawn; no absolute yield in abstract | - | - | https://reference-global.com/article/10.1515/aopf-2015-0027 | Low |

### Inferences (ESTIMATE, arithmetic shown)

1. Beaver: 17 kg x 0.545 = 9.3 kg carcass, meat 0.73 x 9.3 = 6.8 kg, fat 0.07 x 9.3 = 0.6 kg; 32 kg gives 17.4 kg carcass, 12.7 kg meat, 1.2 kg fat. Meat plus fat is 0.545 x 0.80 = 43.6% of live weight. Energy: 6.8 kg x 1,220 (CINE raw) + 0.6 kg x 8,000 = about 13,000 kcal for a 17 kg beaver; 12.7 x 1,220 + 1.2 x 8,000 = about 25,000 kcal for a 32 kg beaver. Tail (about 436 kcal/100 g, mass not found) is extra.
2. Duck: using the captive-reared 74% carcass yield as a stand-in for live to ready-to-cook and USDA 52.7% meat-with-skin of RTC: 0.74 x 0.527 = 39% of live weight; mallard 1.15 kg x 0.39 = 450 g meat and skin x 2.11 kcal/g = about 950 kcal (breast only: 0.74 x 0.161 = 11.9% of live = 137 g x 1.23 = about 170 kcal). Wild-bird dressing was not measured, so this is low confidence.
3. Hare: if dressed share is similar to beaver (about 50%) and meat is about 75% of carcass, a 1.4 kg snowshoe hare gives about 0.5 kg meat x 1,140 = about 600 kcal. This is an assumption; hare dressing was not found.
4. Fish: using 30-50% fillet yield, a 1.5 kg walleye gives 0.45-0.75 kg fillet x 930 kcal/kg = 420-700 kcal; a 1.5 kg whitefish at an assumed 40% yield (not sourced) gives 0.6 kg x 1,000-1,340 = 600-800 kcal. Fish eaten whole with head, roe and liver (as in Dene/Inuit practice) would recover more than the fillet.

**Sim use (B2):** muskrat 0.9-1.8 kg live, beaver 17-32 kg live; edible about 40-44% of live weight for beaver (est. 35-45% for muskrat and 30-40% for hare, unsourced); kcal/kg raw meat: beaver 1,220-1,460, muskrat 1,450-1,620, hare 890-1,140, duck breast 1,230 and duck meat-with-skin 2,110, goose breast 1,330 and goose with skin 2,900, whitefish 1,000-1,340, pike 850-880, walleye 930; fish fillet 30-50% of round weight.

### Gaps
- Dressing percentage and edible yield for snowshoe hare, muskrat, wild duck and wild goose (live to edible): not found; only farmed brown hare and captive mallard abstracts without usable numbers.
- Northern pike and lake whitefish fillet or dressed yield: not found.
- Marine and freshwater edible-portion tables from FAO (Torry) cover marine species only; pike, whitefish and walleye were not in the monographs fetched.
- North American beaver slaughter yield: only the European beaver (Castor fiber) was measured.

---

## (B3) Pemmican, the protein ceiling (rabbit starvation), and fat needs

### Takeaway
A person can eat only about 35% of daily energy as protein (about 215 g of protein, or about 1 kg of lean meat, at 2,450 kcal), or about 300 g of protein per day for a 50-80 kg forager (about 5 g per kg body weight), so lean meat alone covers only about 44% of a 2,450 or 3,100 kcal day (arithmetic in Inferences). The rest must be fat (or carbohydrate): at least about 175 g of fat per day for a woman at 2,450 kcal. Pemmican made from dried meat and rendered fat at 1:1 is about 5,800-6,400 kcal/kg (ESTIMATE), roughly 78-80% of its energy from fat.

### Cited Findings

| Item | Number | Unit | Source URL | Confidence |
|---|---|---|---|---|
| Protein capped at about 35% of total energy (Cordain; Speth) following Rudman's urea-synthesis measurements; short-term maximum about 3.8 g/kg/d (190 g amino acids at 50 kg); recommended long-term maximum 2 g/kg/d; "rabbit starvation" from more than about 50% of energy as lean protein | as stated | - | https://pmc.ncbi.nlm.nih.gov/articles/PMC3235142/ (Ben-Dor et al. 2011, PLoS ONE; text via Europe PMC) | Medium-high (secondary synthesis of primary papers) |
| Same 35% ceiling; "intakes above approximately 35% resulting in toxicity ... sometimes referred to as rabbit starvation"; wild animals tend to be lean | 35 | % of energy | https://pmc.ncbi.nlm.nih.gov/articles/PMC11773866/ (Lipids Health Dis 2025, text via Europe PMC) | Medium |
| Total daily protein of a forager living mostly on animal food is limited to not more than about 5 g/kg body weight; at 50-80 kg that is about 300 g/day or about 1,200 kcal, "far short of a forager's daily energy needs"; sustained intake above about 300 g leads to rabbit starvation; fat in most ungulate muscle is very low in every season; the critical fat is in brain, tongue, brisket, ribs, adipose tissue, around the intestines, marrow and bone grease; much of this fat is depleted in undernourished, pregnant, nursing or rutting animals | as stated | - | https://pmc.ncbi.nlm.nih.gov/articles/PMC12219469/ (Sci Adv 2025, includes J. D. Speth as author; text via Europe PMC) | Medium-high |
| Cordain et al. 2000 reviewed plant:animal ratios and macronutrient energy in worldwide hunter-gatherer diets (protein ceiling discussed; the data indicate foragers did not respond by eating more plants) | - | - | https://pubmed.ncbi.nlm.nih.gov/10702160/ (record located; abstract not read in this pass) | Low for numbers; used only as pointer |
| Dietary Reference Intakes acceptable macronutrient ranges quoted: protein 10-35%, fat 20-35%, carbohydrate 45-65% of energy | % of energy | https://pmc.ncbi.nlm.nih.gov/articles/PMC12512147/ (Hess et al. 2025, Table 4, text via Europe PMC) | Medium (quoted DRI values) |
| Pemmican recipes: Turtle Mountain Anishinaabe 5 parts meat to 4 parts fat; Sisseton-Wahpeton Oyate 7.4 parts fat to 12.7 parts protein; popular recipes 1:1; Cordain's 1:1 gives 73.7% of energy from fat, 26.3% from protein; Turtle Mountain recipe gives 74% fat, 26% protein; Sisseton-Wahpeton 57% fat | as stated | - | https://oxfordsymposium.org.uk/wp-content/uploads/2022/06/Shay-Formatted.pdf (Shay, draft marked "not for citation") | Low (draft, secondary) |
| Active person expends 3,000-4,000 kcal/d on the trail (same draft) | - | kcal/d | same | Low |
| Beef tallow 902 kcal/100 g; caribou dried meat 317 kcal/100 g (protein 62.8, fat 6.1); moose dried meat 375 kcal/100 g; USDA dried caribou shoulder 271 kcal/100 g | - | - | USDA SR Legacy CSV; CINE xlsx (URLs above) | High |
| Measured pemmican energy density | not found | - | - | - |

### Inferences (ESTIMATE, arithmetic shown)

1. Pemmican energy density by mass. 1:1 dried caribou meat (317.5 kcal/100 g) and tallow (902): (317.5 + 902)/2 = 609.8 kcal/100 g = 6,098 kcal/kg. With dried moose (375.5): (375.5 + 902)/2 = 638.8 = 6,388 kcal/kg. Turtle Mountain 5:4 (meat:fat): (5 x 317.5 + 4 x 902)/9 = 577 kcal/100 g = 5,773 kcal/kg. With USDA dried caribou (271): (271 + 902)/2 = 586.5 = 5,865 kcal/kg. Range about 5,800-6,400 kcal/kg. Adding dried fruit lowers it slightly (the Shay draft says fruit was routinely added; fruit mass share not found). Energy split for the 1:1 caribou mix: protein 62.75/2 = 31.4 g and fat (6.14 + 100)/2 = 53.1 g per 100 g, so fat is 53.1 x 9 = 478 of 603 kcal = 79% and protein 21%; for 5:4, fat 75.5%.
2. Raw material per kg of pemmican (1:1): 0.5 kg dried meat plus 0.5 kg fat. Fresh lean moose is about 26% solids (74% water, CINE) and the dried product is about 92% solids (7.7% water), so 1 kg fresh makes 0.26/0.923 = 0.28 kg dried; 0.5 kg dried needs 0.5/0.28 = 1.78 kg fresh lean. A person eating 2,450 kcal/d needs 0.41 kg pemmican/d (2,450 / 6,000), which is about 0.73 kg fresh lean plus 0.20 kg fat per day, and about 150 kg of pemmican per year (0.41 x 365).
3. Protein ceiling in lean meat. 35% of 2,450 kcal = 857.5 kcal = 214 g protein; lean bison is 21.62 g protein/100 g, so ceiling = 214/0.2162 = 992 g of lean bison = 1,081 kcal (44% of the day). For a 3,100 kcal man: 271 g protein = 1.25 kg lean = 1,368 kcal (44%). On the 300 g/day ceiling: 300/0.2162 = 1,388 g lean bison = 1,512 kcal. By per-kg rules (3.8-5 g/kg): women 55 kg = 209-275 g, men 65 kg = 247-325 g protein. The two rules agree within about 30%; use 35% of energy for planning (more conservative).
4. Fat floor. If protein is capped at 35% the other 65% of energy (1,593 kcal at 2,450) must be non-protein. As all fat that is 1,593/9 = 177 g fat per day (0.18 kg; about 2.6 kg of rendered fat or about 65 kg of trimmed fat per year) or less fat if carbohydrate fills part. Lean wild meat supplies only 0.7-4 g fat per 100 g, so fat must come from back fat, kidney fat, marrow, tongue and bone grease. Even the boneless elk-bull composite in B1 carries only 4.5% fat (Wyoming Table 4), so back fat, kidney fat, marrow and bone grease have to close the gap.
5. A pure-lean day is infeasible: 2,450 kcal of lean bison at 1,090 kcal/kg is 2.25 kg (about 486 g protein = 79% of energy from protein), more than twice the ceiling.

**Sim use (B3):** cap protein at 35% of a person's daily energy (about 215 g protein or about 1 kg lean meat for an adult woman, 270 g for a man; absolute cap about 300 g); require a fat supply of at least about 175 g/day per adult (about 1,600 kcal) or the equivalent from carbohydrate; apply a rabbit-starvation penalty when lean meat exceeds about 45% of kcal for more than about a week without fat; pemmican = 1:1 dried lean and rendered fat at about 6,000 kcal/kg (5,800-6,400); 1 kg pemmican needs about 1.8 kg fresh lean plus 0.5 kg fat.

### Gaps
- Measured (laboratory) pemmican energy density: not found; the number above is computed from component values.
- Fat per animal that is actually recoverable in autumn versus late winter: not found (Sci Adv paper says fat depots are depleted in undernourished, pregnant, nursing or rutting animals, no kcal).
- Cordain 2000 abstract numbers (percent energy from protein across 229 societies) were not retrieved in this pass.

---

## What still was not found, with the routes tried

### Takeaway
Most energy-requirement numbers were found in primary form; the remaining holes are mostly for per-animal organ, marrow and fat weights, live to edible yields for small wild game and several large species, and !Kung energy data.

### Cited Findings
Retrieval attempts (these are facts about the search, with URLs):
- USDA FoodData Central API (https://api.nal.usda.gov/fdc/v1/foods/search?...&api_key=DEMO_KEY) returned HTTP 429; replaced by the official SR Legacy CSV download listed above, which worked. Retry was not useful because the demo key is shared.
- PMC article pages (https://www.ncbi.nlm.nih.gov/pmc/articles/PMC12365729/ and https://pmc.ncbi.nlm.nih.gov/articles/PMC3405064/) returned a reCAPTCHA challenge page; Europe PMC full-text XML (https://www.ebi.ac.uk/europepmc/webservices/rest/PMC3405064/fullTextXML) returned the text.
- canada.ca Dietary Reference Intakes energy tables (three URLs) failed with HTTP/2 stream errors and an empty reply on retry; the equations page loaded through the fetch tool only.
- NAP DRI chapter pages (https://nap.nationalacademies.org/read/10490/chapter/5 and /8) returned only the opening part of each chapter (no tables).
- ADF&G static PDFs (adfg.alaska.gov/static/...) returned 245-byte error pages to curl; some loaded through the fetch tool.
- Alces journal PDF for Elk Island moose weights (https://alcesjournal.org/index.php/alces/article/view/905 and download links) gave only the abstract (151 moose, whole weights, no means).
- Health Canada Canadian Nutrient File: open.canada.ca API and food-nutrition.canada.ca were not reachable; the CINE Arctic Nutrient File spreadsheet was used instead.
- FAO Torry fish yield monographs (https://www.fao.org/4/T0219E/T0219E03.htm and E04, E05) were read; they cover marine species only (no pike, whitefish or walleye).

### Inferences
- Where one route failed another primary-source route was available for every energy number in section A, and for kcal/100 g of every requested animal except mountain goat, bighorn and pronghorn organs; proxies (domestic goat, beef organs and suet) are labelled.

### Gaps (not found, with at least four routes tried where stated)
1. !Kung doubly-labelled-water or other measured daily energy expenditure. Routes: Europe PMC searches ("Kung San energy expenditure physical activity forager total energy expenditure", Pontzer-related queries) returned no !Kung energy paper; PubMed/Europe PMC "hunter-gatherer total energy expenditure" results were Hadza-only; Pontzer 2012 full text compared Hadza only; no Lee 1979 text was reachable. Not retrieved: Lee (1979) The !Kung San; Kelly (2013) The Lifeways of Hunter-Gatherers.
2. Measured extra energy cost of cold for clothed free-living foragers (percent of TEE). Routes: Europe PMC (Evenki doubly labelled water, circumpolar), Snodgrass 2006 abstract (Yakut, no cold term), the J Appl Physiol 2024 cold-work review, and the Leonard 2002 abstract; only BMR elevations (+3 to +19%) and military expenditures were found. The +5% and +10% surcharges in A are estimates.
3. Health Canada / IOM DRI life-stage EER tables (2005 and the newer equations): the Health Canada equations page was read only through a summary; the numeric EER tables were not retrieved.
4. Per-animal organ, marrow and fat yields (kg per animal) for bison, elk, moose, deer, pronghorn, bighorn, mountain goat, caribou. Routes: Wyoming Extension B-594R/B-589R/B-565R (no organ data), Alces moose paper abstracts (organ data only in the full text, not reachable), ADF&G caribou body-condition PDF (fat figures only in a figure; the summary gave no kg or percent), USDA SR Legacy (composition only), Rangifer 919 PDF (scanned image, no text layer).
5. Wild bison dressed and boneless yield. Routes: Janz (Canadian Meat Science Association, feedlot), AGRIS abstract on park bison weights (no dressing), NPS bica page (weights only), NPS history page (wrong page). Wild-animal yield is therefore estimated from feedlot and cervid ratios.
6. Moose boneless yield. Routes: ADF&G moose page (weights only), North Dakota moose paper (weights and field-dressed conversion only), a web search for Swedish moose carcass studies returned only a Swedish simulation paper and a Wyoming-style blog list; not fetched in full.
7. Caribou, bighorn sheep and mountain goat: live to dressed to boneless yield. Routes: ADF&G caribou and mountain goat pages (weights only; goat PDF has meat-quality comments only), Wyoming Game and Fish bighorn page (weights only), Montana FWP goat page (weights only), COSEWIC woodland caribou chapter 2 (100-250 kg range for all sexes combined), hunter blog (low confidence).
8. White-tailed deer weight and yield for Prairie/boreal Canada: only a Pennsylvania adult buck figure (live or dressed unspecified); Wyoming mule deer ratios used as a stand-in.
9. Snowshoe hare, muskrat, duck and goose: live to edible yield. Routes: ADF&G hares PDF (blocked), brown hare Cambridge abstract (no dressing number), captive mallard abstract (74% carcass yield only), USDA duck portion table (ready-to-cook basis), Polish beaver abstracts (European beaver only).
10. Northern pike and lake whitefish fillet or dressed yield. Routes: FAO Torry monographs (marine only), In-Fisherman article (walleye only), Polish pike abstract (relative difference only), Minnesota DNR whitefish profile (record weights only), Michigan DNR report 845 (walleye only), DFO landings summary (no conversion factors in the text read).
11. Measured pemmican energy density. Routes: Oxford Symposium draft (composition and ratios, no kcal/kg), USDA SR Legacy (no pemmican entry in the file), CINE spreadsheet (dried meat and fat rows only), Lewis and Clark Foundation and eatshistory pages surfaced in search but are not primary and were not read. The kcal/kg value is computed.
12. Age structure of a real hunter-gatherer band for the band average: not sourced; assumed.
13. Data quality flags: CINE moose raw bone marrow row (kcal 441 with water 7.7 g and fat 44 g) is internally inconsistent; Warltier et al. 2021 arctic hare 64 kcal/100 g with 21.5 g protein is internally inconsistent; North Dakota moose bull values differ between text and Table 9; ADF&G mountain goat weights (260/180 lb) contradict Montana FWP (135-180/125-155 lb); the ADF&G caribou page's metric conversion for cows (80-120 kg) does not match 175-225 lb.
