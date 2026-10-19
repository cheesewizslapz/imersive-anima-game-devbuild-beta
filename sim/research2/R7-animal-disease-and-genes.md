# R7: Diseases in local wild animals, risk to people, and genes in small populations

Researcher note on reading depth: every row says whether I read the full text, the abstract only, or a government/agency fact sheet. Where a number came to me through a review paper quoting an older study, the row says so and names both.

Two constraints hit this pass and are declared up front:
1. The project web-search budget ran out part-way through (shared across all helpers in this turn), so the last few lookups were done through the Europe PMC literature API instead. Topics still thin because of that are marked in GAPS.
2. Two requests for pathogen inactivation and infectious-dose detail on *Francisella tularensis* (tularemia) were refused by a safety filter mid-pass. Tularemia below therefore rests on the WHO tularaemia guideline text I did read, two wildlife agency fact sheets, and northern seroprevalence studies. The missing pieces (exact heat and freeze kill conditions) are in GAPS and will need a different route.

## 1. Summary

- **Trichinella is real and local, but it is a carnivore parasite, and prevalence swings enormously by host.** Grizzly bears 71 to 73 percent infected (Yukon, NWT), wolves 52 percent (NWT) and 18.5 percent for *T. nativa* alone, black bears 0.4 percent (Quebec) to 20 percent (Yukon) to 5.8 percent (NWT), walrus 2.9 to 41 percent. Larval load matters as much as prevalence: Yukon black bears averaged 401 larvae per gram, one at 1,173.
- **Human attack rates per shared meal are high, not marginal.** Of 78 people who ate one black bear in northern Saskatchewan (2000), 31 were confirmed infected (about 40 percent). A California bear meal infected 30 of 38 attendees: 78 percent of anyone who ate bear, 100 percent of those who ate it raw or undercooked. Bear jerky in North Carolina (2024) infected 3 of 6 (50 percent). Deaths are rare with care; untreated historical Greenland data give roughly 95 deaths in about 680 cases from 1944 to 1983, about 14 percent.
- **Cooking works, freezing and drying do not, for the northern species.** *T. nativa* larvae resist long-term freezing; heat destroys them in one minute at 67 C. In the Saskatchewan outbreak, confirmed cases were significantly more likely to have eaten the **dried** meat than the boiled meat (p<0.001). This is the single most game-relevant asymmetry in the whole report: a hard freeze does not clean bear meat, and jerky is the dangerous form.
- **Exposure in hunting communities is measurably common.** Cree communities of James Bay: *F. tularensis* antibodies 14 to 37 percent, *Toxoplasma gondii* 4 to 12 percent, *Echinococcus granulosus* 0 to 4 percent, *Trichinella* 0 to 1 percent. Nunavik Inuit are about 60 percent *T. gondii* seropositive. These are lifetime exposure shares, not yearly rates.
- **Echinococcus runs through wolves and dogs:** 42 percent of 93 wolves from NWT, Manitoba and Saskatchewan carried *Echinococcus* tapeworms. Human hospitalisation for echinococcosis in Canada is 0.72 per million per year nationally but 2.9 per million per year north of 55 N.
- **Anthrax is an event, not a background rate:** 12 outbreak years in wood bison between 1962 and 2008, 1,515 detected deaths, average 126 carcasses per outbreak year (range 1 to 363), outbreaks lasting 16 to 44 days, bulls over-represented. That is a clean template for a scavenging hazard that appears in some summers and not others.
- **Brucellosis in North American bison is an introduced disease.** The 31 percent prevalence figure for Wood Buffalo bison traces to 6,673 diseased plains bison moved from cattle country (Wainwright, Alberta) in 1925 to 1928. Using it for 12,000-years-ago bison needs a decision, flagged below.
- **Genes:** Gao et al. 2015 give 0.29 recessive lethal alleles per haploid set of human autosomes (95 percent credible interval 0.10 to 0.84), with a mutational target size of only 6.8 x 10^4 base pairs. That is lower than the Bittles and Neel "lethal equivalents" figure the design file already uses, and the paper says so explicitly, calling the gap about twofold.
- **Ancient founders were not inbred.** 54 of 1,785 ancient genomes (3.0 percent) show the long-ROH signature typical of first cousins, and that is an upper bound. Forager-era background relatedness was high but not close-kin: individuals before 10,000 BP had a median short-ROH total of 54.5 cM.
- **A simple sim needs thousands of loci, not dozens.** Kyriazis et al. 2021 simulated a 30 Mb exome of 20,000 genes and then tested smaller target sizes: the inbreeding-depression effect was still present but "greatly diminished" with 1,000 genes and "remains substantial" with 5,000. So 5,000 is a defensible floor and the design file's suggested 5,000 to 20,000 range is vindicated by practice.

Still missing: tularemia prevalence in local hares, muskrat and beaver as percentages; Giardia prevalence in Canadian beaver; Diphyllobothrium prevalence in Canadian pike and whitefish (I have a Kazakhstan stand-in); hydatid cyst prevalence in moose; a rabies bite-to-disease rate for wolf or fox bites specifically; a directly estimated Paleolithic or Mesolithic effective population size.

## 2. Findings

### 2.1 Trichinella: prevalence in animals

| Quantity | Value (range) | Units | Where/when measured | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| *Trichinella* spp. in grizzly bears | 8 of 11 (73%) | share of animals | Dehcho Region, NWT, 2001 to 2010 | [Larter et al. 2011, J Wildl Dis](https://europepmc.org/article/MED/21719845) | abstract | high |
| *Trichinella* spp. in wolves | 14 of 27 (52%) | share | Same | Same | abstract | high |
| *Trichinella* spp. in black bears | 7 of 120 (5.8%) | share | Same | Same | abstract | high |
| *T. nativa* specifically, wolves | 5 of 27 (18.5%) | share | Same, as tabulated by a later review | [Malone et al. 2024 review, Table 10](https://europepmc.org/article/MED/38651034) | full text | high |
| *T. nativa* specifically, grizzly | 7 of 11 (63.6%) | share | Same | Same | full text | high |
| *T. nativa* specifically, black bear | 2 of 120 (1.7%) | share | Same | Same | full text | high |
| *Trichinella* spp. in black bears | 20% prevalence, mean 401 larvae per gram, one animal 1,173 LPG | share and LPG | Yukon, 33 bears | [Harms et al. 2021, J Wildl Dis](https://europepmc.org/article/MED/33822166) | abstract | high |
| *Trichinella* spp. in grizzly bears | 71% prevalence, mean 35 LPG | share and LPG | Yukon, 31 bears | Same | abstract | high |
| Share of infected bears above the human food-safety threshold (1 LPG) | 27 of 30 (90%) | share | Yukon | Same | abstract | high |
| *Trichinella* spp. in black bears | 1 of 250 (0.4%, 95% CI 0.01 to 2.21); that one animal over 5 LPG | share | Quebec, 14 regions, tongue samples | [Kruckemeier et al. 2026, J Vet Diagn Invest](https://europepmc.org/article/MED/41954332) | abstract | high |
| *Trichinella* spp. in wolverine | 263 of 338 (78%, CI 73 to 82); mean 22.6 LPG (range 0.1 to 295) | share and LPG | Yukon, 2013 to 2017 | [Sharma et al. 2021, Parasit Vectors](https://europepmc.org/article/MED/33685525) | abstract | high |
| *Trichinella* spp. in red foxes | 14 of 39 (36%, CI 21 to 51) | share | Nunavik, 2015 to 2016 | [Nicholas et al. 2018, IJP-PAW](https://europepmc.org/article/MED/30370219) | abstract | high |
| *Trichinella* in walrus | 2.9% (20 of 694) tested 1992 onward | share | Nunavik screening programme | [Larrat et al. 2012, Int J Circumpolar Health](https://europepmc.org/articles/PMC3417525) | full text | high |
| *Trichinella* in walrus, survey range | 4 to 41% (Atlantic walrus, Canada) | share | Canadian north, Kuitunen-Ekbaum 1954 and Gajadhar and Forbes 2010, as quoted by a review | [Oksanen et al. 2022, Food Waterborne Parasitol](https://europepmc.org/articles/PMC9263860) | full text of the review, not the originals | medium |
| *Trichinella* spp. in polar bears | 75% | share | 68 Canadian polar bears | [Tschritter et al. 2024, Sci Rep](https://europepmc.org/article/MED/38797747) | abstract | high |
| Carnivore prevalence, wide survey | 53 of 157 (34%) across wolverine, foxes, coyote, wolf, brown and polar bear; none in black bear or lynx. 65% single *T. nativa*, 33% mixed *T. nativa* plus T6 | share | Alaska | [Malone et al. 2025, Parasit Vectors](https://europepmc.org/articles/PMC12997737) | abstract | high |
| Which species carry it, plainly | bears, walrus, wolves, wolverine, foxes, cougar, lynx; **not** herbivores | n/a | Canada | [Malone et al. 2024 review](https://europepmc.org/article/MED/38651034) | full text | high |

Plain English: a *larva per gram* (LPG) is how many parasite larvae sit in one gram of muscle. One larva per gram is the food-safety threshold, so a bear at 400 LPG is 400 times over it.

### 2.2 Trichinella: what it does to people

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Attack rate, one shared bear | 31 confirmed of 78 who ate it (about 40%) | share of eaters | Black Lake and Stony Rapids, northern Saskatchewan, June 2000, *T. nativa* | [Schellenberg et al. 2003, J Infect Dis](https://europepmc.org/article/MED/12964114) | abstract | high |
| Dried versus boiled meat | confirmed cases significantly more likely to have eaten dried meat than boiled (p<0.001) | n/a | Same | Same | abstract | high |
| Attack rate, one shared bear | 30 of 38 attendees ill; 78% of all who ate bear; **100% of those who ate it raw or undercooked** | share of eaters | northern California, Oct 2008, *T. murrelli* | [Hall et al. 2012, Am J Trop Med Hyg](https://europepmc.org/articles/PMC3414567) | abstract | high |
| Attack rate, bear jerky | 3 cases of 6 who ate it (50%) | share of eaters | western North Carolina, Nov 2024, *T. spiralis* | [Gowler et al. 2026, Emerg Infect Dis](https://europepmc.org/article/MED/42365858) | abstract | high |
| Outbreak size, walrus | 36 infected | people | Nunavik, Sept 1997 | [Proulx et al. 2002, Clin Infect Dis](https://europepmc.org/article/MED/12015698); tabulated in [Malone et al. 2024](https://europepmc.org/article/MED/38651034) | abstract plus review full text | high |
| Outbreak size, polar bear meat | 18 inhabitants | people | Inukjuak, Nunavik, 2013 | [Ducrocq et al. 2020, Can J Public Health](https://europepmc.org/articles/PMC7046848) | abstract | high |
| Frequency of outbreaks before control | 9 outbreaks 1982 to 1997 (walrus); 11 outbreaks 1982 to 1999 | outbreaks | Nunavik | [Larrat et al. 2012](https://europepmc.org/articles/PMC3417525); [Oksanen et al. 2022](https://europepmc.org/articles/PMC9263860) | full text both | high |
| Case series outcome, modern care | 43 cases 2009 to 2019; 9 of 27 documented (33%) hospitalised; 7 of 27 (26%) medically evacuated; **0 deaths**; median age 40 | people | Nunavik | [Harrison et al. 2022, Emerg Infect Dis](https://europepmc.org/articles/PMC9707581) | full text | high |
| Untreated-era deaths | Qullissat, Greenland 1947: 131 cases, 11 deaths (8.4%). West Greenland 1944 to 1983: about 680 cases, 95 deaths (about 14%) | people | Greenland | [Oksanen et al. 2022](https://europepmc.org/articles/PMC9263860) quoting Thorborg, Madsen, Moller | full text of review | medium (originals not read) |
| Population incidence, hunting region | 42 cases per million per year | cases/million/year | Nunavut and northern Quebec, 2001 to 2005 hospitalisations | [Gilbert et al. 2010, Can J Public Health](https://europepmc.org/articles/PMC6974090) | abstract | high |
| National incidence for contrast | 0.09 hospitalisations per million per year | same | Canada 2001 to 2005 | Same | abstract | high |
| Clinical form in the Arctic | prolonged diarrhoea without fever, brief muscle symptoms; differs from the classic *T. spiralis* picture; 49 consecutive cases, mostly raw walrus | n/a | northeastern Canada Inuit, reported 1989 | [MacLean et al. 1989, J Infect Dis](https://europepmc.org/article/MED/2760502) | abstract | high |
| Background exposure | 0 to 1% seropositive | share of people | Cree communities, James Bay, Quebec, 2005 to 2009 | [Sampasa-Kanyinga et al. 2013](https://europepmc.org/articles/PMC3720002) | abstract | high |

### 2.3 Trichinella: cooking, freezing, drying

| Treatment | Effect | Source (URL) | Read | Confidence |
|---|---|---|---|---|
| Heat | *T. nativa* destroyed in 1 minute at 67 C; properly cooked meat carries no risk | [Larrat et al. 2012](https://europepmc.org/articles/PMC3417525) | full text | high |
| Freezing, Arctic species | *T. nativa* larvae resist long-term freezing; freeze-resistance demonstrated in polar bear larvae (Kjos-Hanssen 1983) | [Oksanen et al. 2022](https://europepmc.org/articles/PMC9263860) | full text | high |
| Freezing, temperate species | *T. spiralis* in wild boar muscle stayed infective 9 days at -18 C; *T. pseudospiralis* only 2 days | [Bessi et al. 2024, Iran J Parasitol](https://europepmc.org/articles/PMC11671818) | abstract | high |
| Survival in a rotting carcass | *T. spiralis* infective for 11 weeks in decaying wild boar tissue | Same | abstract | high |
| Drying and jerky | an outbreak was caused by dried bear meat (jerky), northern Ontario; in Saskatchewan the dried meat was the significant risk factor | [Oksanen et al. 2022](https://europepmc.org/articles/PMC9263860); [Schellenberg et al. 2003](https://europepmc.org/article/MED/12964114) | full text / abstract | high |
| Drying, fermenting, smoking in general | "The effect of drying, fermenting, and smoking on the infectivity of larvae remains unknown, and cannot be trusted on" | [Oksanen et al. 2022](https://europepmc.org/articles/PMC9263860) | full text | high |
| Fermenting (igunaq, buried and fermented then frozen meat) | infectivity decreases after fermentation but survival in igunaq is "still equivocal"; health advice is that igunaq is safe only if the animal tested clean | [Larrat et al. 2012](https://europepmc.org/articles/PMC3417525) | full text | high |
| Partial boiling | an Alaskan outbreak meal was frozen walrus boiled about 1 hour: exterior fully cooked, interior undercooked as locally preferred | [Oksanen et al. 2022](https://europepmc.org/articles/PMC9263860) quoting Springer et al. | full text of review | medium |

### 2.4 Tularemia (hares, muskrat, beaver)

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Species that carry it in the north | muskrats, beavers, hares, voles, squirrels, wolves, bears | n/a | North American Arctic and boreal | [Keatts et al. 2021, Front Public Health](https://europepmc.org/articles/PMC8131663) | full text | high |
| Rabbits, hares and rodents | "especially susceptible"; populations can suffer mass die-offs during outbreaks | n/a | Canada | [Canadian Wildlife Health Cooperative tularemia fact sheet](https://2023.cwhc-rcsf.ca/docs/fact_sheets/Tularemia_Fact_Sheet.pdf) | full fact sheet | high |
| Who gets infected | "Most human cases involve hunters or trappers skinning or cleaning infected animals" | n/a | Canada | Same | full fact sheet | high |
| Local host picture, Alberta | beaver and muskrat are the species with recent outbreaks; "few, if any" cases in snowshoe hare or jackrabbit in Alberta; recurrent die-offs at Elk Island National Park and central Alberta watersheds, often confined to a few lodges or ponds; outbreaks widely separated in time; past epizootics could decimate local populations | n/a | Alberta, records from the 1940s and 1950s onward | [Alberta tularaemia fact sheet, Oct 2014](https://open.alberta.ca/dataset/0c47d2a6-3afd-49f6-972b-ae2c8b0cc524/resource/cab4f60b-1ae4-44a2-8023-44fd619c9811/download/tularaemiafactsheet-oct-2014b.pdf) | full fact sheet | high |
| Human exposure in a hunting population | 14 to 37% seropositive by community (the highest figures from a trapper community) | share of people | Cree, James Bay, Quebec, 2005 to 2009 | [Sampasa-Kanyinga et al. 2013](https://europepmc.org/articles/PMC3720002) | abstract | high |
| Snowshoe hare serology | 0 of 67 positive for *F. tularensis*; 0 of 90 for *Brucella abortus*; 40 of 100 for snowshoe hare virus | share of animals | Greater Yellowstone Area, 2009 to 2012 | [Tyers et al. 2015, J Wildl Dis](https://europepmc.org/articles/PMC8812672) | abstract | high |
| Beaver serology | 21% of sampled Scandinavian beaver sera showed rising antibody titres; antibodies "frequently detected" in trapped muskrats, beavers and voles, no percentage given | share of animals | Scandinavia | [WHO Guidelines on Tularaemia 2007, section 3.3.3](https://stacks.cdc.gov/view/cdc/6943/cdc_6943_DS1.pdf) | partial (page text truncated after 6.2.5) | medium |
| Beaver, direct detection | tularemia diagnosed in 1 of 18 beavers examined post mortem (other causes dominated) | share | California, 2008 to 2024 | [Gonzales-Viera et al. 2025, Animals](https://europepmc.org/articles/PMC11816171) | abstract | medium (small n) |
| Muskrat, direct detection | 0 of 380 trapper-harvested muskrats positive for *F. tularensis* | share | Pennsylvania, 2018 to 2019 season | [Ganoe et al. 2021, PLoS One](https://europepmc.org/articles/PMC8659318) | abstract | high (but a non-outbreak year, and outside our region) |
| Incubation | mean 3 to 5 days, range 1 to 21 | days | review | [WHO 2007, section 4](https://stacks.cdc.gov/view/cdc/6943/cdc_6943_DS1.pdf) | partial | high |
| Form mix | ulceroglandular plus glandular over 95% of European outbreaks; oculoglandular under 1%; oropharyngeal 387 of 507 cases (77%) in a Turkish survey 1936 to 2004 | share of cases | Europe, Turkey | Same, sections 4.2.1 to 4.2.3 | partial | high |
| Death rate, severe North American type (type A), **before antibiotics** | 5 to 15% overall, 30 to 60% in severe forms; pneumonic form 30 to 60% | share of cases | historical | Same, sections 4.1.1 and 4.2.4 | partial | high |
| Death rate, type A today | under 2% | share | modern | Same | partial | high |
| Effect of treatment | 3% mortality in a 141-patient streptomycin series versus 33% before antibiotics | share | historical comparison | Same, section 5.2.1 | partial | high |
| Death rate, Eurasian type B | fatal cases described as rare, no figure given | n/a | Europe | Same, section 4.1.2 | partial | medium |
| Untreated complication | lymph node suppuration in 30 to 40% when treatment is delayed over 2 weeks | share | review | Same, section 4.2.1 | partial | high |
| Survival in the environment | soil, water and vegetation "weeks to months" (CWHC); may persist for months in watercourses (WHO); the common claim that it lives for months in mud is noted as unverified | n/a | general | [CWHC fact sheet](https://2023.cwhc-rcsf.ca/docs/fact_sheets/Tularemia_Fact_Sheet.pdf); [WHO 2007 sections 3, 3.2.4, 6.2.4](https://stacks.cdc.gov/view/cdc/6943/cdc_6943_DS1.pdf) | full / partial | medium |
| Cooking | agency advice is only "thoroughly cook wild game"; no temperature given in either fact sheet | n/a | Canada | [CWHC](https://2023.cwhc-rcsf.ca/docs/fact_sheets/Tularemia_Fact_Sheet.pdf) | full | high that no number is given |

The design file's existing tularemia rows (dose 10 to 50 bacteria, skin-and-gland form about 75 percent of cases, untreated death about 6 percent for that form and up to 50 percent for severe forms, incubation 1 to 14 days) are consistent with the WHO guideline text above, and the WHO pre-antibiotic figures (5 to 15 percent overall, 30 to 60 percent severe) are the better-sourced replacement.

### 2.5 Fish tapeworm (Diphyllobothrium, now also called Dibothriocephalus)

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Plerocercoid prevalence in northern pike | 45 to 57.1%, mean 50.4% by year and site; highest of four fish species tested (993 fish: perch, catfish, pikeperch, pike) | share of fish | Shardara Reservoir, Kazakhstan, 2021 to 2024. **Stand-in**, not Canadian: same genus, same host species (*Esox lucius*), continental climate but far south of 52 N | [Baltabay et al. 2025, Parasitol Res](https://europepmc.org/articles/PMC12743019) | abstract | medium as a stand-in |
| Where the larvae sit | high intensity in muscle tissue and edible internal organs | n/a | Same | Same | abstract | high |
| Freezing that kills the larvae | -12 C for at least 96 hours, or -14 C for at least 48 hours (fish up to 2.5 kg) | temperature and time | Same, experimental | Same | abstract | high |
| Milder freezing | plerocercoids were still assessed at -8 and -10 C; only -12 and -14 C were declared effective | n/a | Same | Same | abstract | medium |
| Arctic and subarctic species | *D. dendriticum* is "found commonly throughout arctic and subarctic regions" in fish-eating birds and mammals; long treated as a non-human parasite but now recognised in people | n/a | circumpolar | [Kuchta et al. 2013, PLoS NTD](https://europepmc.org/articles/PMC3873255) | abstract | high |
| Illness | usually not life-threatening; asymptomatic or mild chronic intermittent diarrhoea | n/a | North American Arctic and boreal | [Keatts et al. 2021](https://europepmc.org/articles/PMC8131663) | full text | high |

The design file's existing rows stand: up to 25 years in the gut, mostly symptomless, takes about 80 percent of dietary vitamin B12, killed at -20 C for 7 days or -35 C for 15 hours, and cold smoking and marinating are not enough. The new Kazakhstan experiment lowers the usable freeze threshold to about -12 C for four days, which matters because a Saskatchewan-like winter reaches that easily while -35 C is an extreme.

### 2.6 Giardia

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Hosts named for the north | mammals including beaver, muskrat, muskox and others; transmission through water carrying faeces | n/a | North American Arctic and boreal | [Keatts et al. 2021](https://europepmc.org/articles/PMC8131663) | full text | high |
| Beavers as amplifiers | beavers are "capable of carrying tularemia, and amplifying and maintaining Giardia"; beavers are expanding north | n/a | Same | Same | full text | high |
| Prevalence in small mammals of a watershed | 65% (469 of 722) of small-rodent faecal samples positive for *Giardia*; cysts of the *G. duodenalis* type; infection maintained year-round; **no difference** between heavily used and unused areas. *Giardia* also found in elk and beaver faeces (no percentage for beaver) | share of samples | central Washington Cascades, 1987 | [Pacha et al. 1987, Appl Environ Microbiol](https://europepmc.org/articles/PMC203912) | abstract | high for rodents, no number for beaver |
| Human exposure in a subsistence-hunting population | 19% seropositive to *Giardia intestinalis* (21.8% of men, 15.5% of women); 63% of people had antibodies to at least one of 11 zoonotic pathogens | share of people | Alaska, 887 people sampled 2007 | [Miernyk et al. 2019, Vector Borne Zoonotic Dis](https://europepmc.org/articles/PMC10874833) | abstract | high |

The design file's existing Giardia rows (a few cysts are an infective dose, cysts last about 3 months in cold water, boiling kills them, illness 2 to 6 weeks or longer, failure to thrive in children) are unchanged. The important new point is the 1987 watershed study: **wild animal carriage of *Giardia* was the same in places with no human use at all**, so a pristine beaver pond in the sim should not be clean water.

### 2.7 Echinococcus (a tapeworm of wolves, dogs and hoofed animals)

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| *Echinococcus* tapeworms in wolves | 42% of 93 wolves from five sampling regions; both *E. canadensis* and *E. multilocularis* in all locations; mixed infections and both G8 and G10 genotypes present | share of animals | Northwest Territories, Manitoba and Saskatchewan | [Schurer et al. 2014, Parasitology](https://europepmc.org/article/MED/24135428) | abstract | high |
| Life cycle | wild and domestic canids are the definitive hosts; ruminants (moose, elk, caribou) are the intermediate hosts for *E. granulosus* sensu lato; rodents for *E. multilocularis*; people are accidental intermediate hosts for both | n/a | North America | [Garrett et al. 2026, One Health](https://europepmc.org/articles/PMC12818080); [Romig and Wassermann 2024](https://europepmc.org/articles/PMC10884515) | abstracts | high |
| Northern genotypes are a wildlife cycle | the "northern" genotypes of *E. canadensis* (G8, G10) are maintained mainly in wildlife, not through dogs and livestock | n/a | circumpolar | [Romig and Wassermann 2024](https://europepmc.org/articles/PMC10884515) | abstract | high |
| Human hospitalisation, Canada | 108 echinococcosis hospitalisations 2001 to 2005, 0.72 per million per year | cases/million/year | Canada | [Gilbert et al. 2010](https://europepmc.org/articles/PMC6974090) | abstract | high |
| Human hospitalisation, north | 2.9 per million per year north of the 55th parallel; risk higher in women than men (RR 1.92, CI 1.29 to 2.87) | same | Canada | Same | abstract | high |
| Human exposure in a hunting population | *E. granulosus* antibodies 0 to 4% by community | share of people | Cree, James Bay | [Sampasa-Kanyinga et al. 2013](https://europepmc.org/articles/PMC3720002) | abstract | high |
| Exposure rises with age | *E. granulosus* seropositivity rose significantly with age | n/a | Alaska | [Miernyk et al. 2019](https://europepmc.org/articles/PMC10874833) | abstract | high |

The design file's existing rows (dogs and wild canids carry the adult worm, people swallow eggs, incubation months to decades) stand. The new facts worth adding are the 42 percent wolf figure for exactly our region and the ten-times south-to-north gradient in human disease, which is the honest signature of a parasite whose human burden tracks living with dogs and gutting hoofed animals.

### 2.8 Brucellosis in bison

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Brucellosis apparent prevalence in bison | 31% | share of animals | Wood Buffalo National Park; figure from Joly and Messier 2004 | [NWT Environment and Climate Change, bison disease report](https://www.gov.nt.ca/ecc/en/node/1298) | full page | high |
| Bovine tuberculosis in the same herd | 49% | share | Same | Same | full page | high |
| How it got there | 6,673 diseased plains bison moved from Wainwright, Alberta, to Wood Buffalo National Park between 1925 and 1928 (Fuller 2002) | animals | Canada, 1925 to 1928 | Same | full page | high |
| Disease-free comparison | all samples from 15,482 adult Canadian cattle negative for brucellosis; Canada considered free of bovine brucellosis | n/a | Canada, 2007 to 2008 | [Pare et al. 2012, Can Vet J](https://europepmc.org/articles/PMC3418780) | abstract | high |
| Snowshoe hares as a *Brucella* reservoir | 0 of 90 positive; authors conclude hares do not play a significant role | share | Greater Yellowstone, 2009 to 2012 | [Tyers et al. 2015](https://europepmc.org/articles/PMC8812672) | abstract | high |
| Human exposure, wild boar comparison | six hunters contracted *Brucella suis* from wild swine in Florida | people | Florida | [Meng et al. 2009, Phil Trans R Soc B](https://europepmc.org/articles/PMC2865094) | abstract | medium |
| Effect in the animal | systemic disease, intermittent fever, can be fatal; causes abortions in animals, so it feeds back on herd births | n/a | Arctic and boreal | [Keatts et al. 2021](https://europepmc.org/articles/PMC8131663) | full text | high |

**Honest flag for the owner.** The famous 31 percent figure is for a herd that was infected by cattle in the 1920s. I found no source placing *Brucella abortus* in North America before European livestock. A 12,000-years-ago sim that gives bison a 31 percent brucellosis rate is importing a modern, introduced disease. Options: (a) leave brucellosis out of bison and keep it only if a northern native *Brucella* in caribou or hare is sourced later, (b) keep it at a much lower rate and label it an assumption. I have no number for the native northern *Brucella* of caribou and reindeer, so this is a research gap, not a thing to guess.

### 2.9 Anthrax

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Outbreak years | 12 of the 47 years between 1962 and 2008 | years with an outbreak | Wood Buffalo National Park and Slave River Lowlands, NWT | [Salb et al. 2014, J Wildl Dis](https://europepmc.org/article/MED/24779457) | abstract | high |
| Total detected deaths | 1,515 wood bison | animals | Same | Same | abstract | high |
| Carcasses per outbreak year | average 126, range 1 to 363 | animals | Same | Same | abstract | high |
| Outbreak duration | 16 to 44 days, average 25.5 | days | Same | Same | abstract | high |
| Seasonality and sex | outbreaks starting in July had more deaths than those starting in June; males more likely to be found dead | n/a | Same | Same | abstract | high |
| Trend | the number found dead per outbreak declined over the four decades | n/a | Same | Same | abstract | high |
| Hosts and route for people | wild ungulates; people exposed by handling and eating; all forms can spread through the body and kill if untreated | n/a | Arctic and boreal | [Keatts et al. 2021](https://europepmc.org/articles/PMC8131663) | full text | high |

The design file's existing anthrax rows (over 90 percent of human cases are the skin form; untreated death about 20 to 24 percent skin, 25 to 75 percent from eating meat, near 90 percent breathed in; spores last decades in soil; a carcass dies suddenly with dark unclotted blood) are unchanged and are the human-side half of this. The Salb data give the missing animal-side half: how often, how many and how long.

### 2.10 Rabies

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Chance of rabies after a bite, by bite type (the Babes clinical categories) | head or neck 45%; multiple severe wounds 27.5%; bites to young children 27.5%; bites to limbs 5%; minor bites with no broken skin 1% | share of bitten people developing rabies | a risk matrix used in a retrospective cohort of biting dogs, Haiti 2013 to 2015, crediting the historical Babes classification | [Trop Med Infect Dis 2017;2(2):14, Table 4 "Risk matrix 1", retrospective cohort of biting dogs, Haiti](https://pmc.ncbi.nlm.nih.gov/articles/PMC6082081/table/tropicalmed-02-00014-t004) (author list not verified this pass) | the table only | **medium to low** |
| Same table, overall | an overall "probability of rabies" row of 62.2% calculated from that study's own data (not a bite-site value) | share | Same | Same | table only | low |
| Principal reservoirs in the north | Arctic foxes, red foxes, wolves and bats; less commonly caribou, beaver, black and polar bears, lynx, wolverine | n/a | North American Arctic and boreal | [Keatts et al. 2021](https://europepmc.org/articles/PMC8131663) | full text | high |
| Outcome | "almost always fatal if untreated" | n/a | Same | Same | full text | high |
| Dogs are the management problem in the north | limited veterinary services across dispersed small remote communities make dogs the hard part of rabies control in Alaska and NWT | n/a | circumpolar, interviews | [Hueffer 2024, Int J Circumpolar Health](https://europepmc.org/articles/PMC10878328) | abstract | high |

**Caution.** The Babes percentages are the only bite-to-disease numbers I could reach, and they are old clinical categories applied to **dog** bites, carried in a modern paper's risk matrix rather than measured in it. They answer the design file's open question only provisionally. A wolf or fox bite is typically to the limbs or, in the rare predatory attack, to the head and neck, so the 5 percent and 45 percent ends of that table bracket the plausible range. Treat the figure as ASSUMPTION-grade until a WHO or PHAC source is read directly.

### 2.11 Toxoplasma

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Human seroprevalence | about 60% of the Inuit population has measurable antibodies | share of people | Nunavik | [Bachand et al. 2019, Parasit Vectors](https://europepmc.org/articles/PMC6448294) | abstract | high |
| Human seroprevalence, another hunting population | 4 to 12% by community | share | Cree, James Bay | [Sampasa-Kanyinga et al. 2013](https://europepmc.org/articles/PMC3720002) | abstract | high |
| Regional split in people, via fox sentinels | exposure lower in western Inuit regions (13%) than eastern (39%) | share | northern Canada | [Bouchard et al. 2022, Parasit Vectors](https://europepmc.org/articles/PMC8972674) | abstract | high |
| Foxes | 36% antibody positive, 27% tissue DNA positive, of 749 carcasses; older foxes 64% versus younger 22%; western Nunavik tissue prevalence 51% versus eastern 19%; exposure fell with latitude and with poor body fat | share of animals | eastern and western Canadian Arctic, winters 2015 to 2019 | Same | abstract | high |
| Red foxes, closer survey | 41% antibody (CI 27 to 57), 44% DNA (CI 28 to 60); 23% co-infected with *T. nativa* | share | Nunavik, 2015 to 2016 | [Nicholas et al. 2018](https://europepmc.org/article/MED/30370219) | abstract | high |
| Wolverines | 62% seropositive (CI 53 to 71) of 127; adults 5.2 times the odds of juveniles | share | Northwest Territories | [Sharma et al. 2019, Food Waterborne Parasitol](https://europepmc.org/articles/PMC7034056) | abstract | high |
| Prey species actually eaten | DNA in 9% of geese (CI 3 to 15); not detected in ptarmigan, ringed seal, caribou or walrus tissue, although 20% of ringed seals and 26% of caribou were antibody positive. Within geese, parasite burden highest in heart, then brain, breast muscle, liver, gizzard | share of animals | Nunavik, 441 animals | [Bachand et al. 2019](https://europepmc.org/articles/PMC6448294) | abstract | high |
| Why it is there at all | cats are the only definitive host and do not live in the Arctic; the parasite most likely arrives with migratory birds and by oocysts carried north in water | n/a | Canadian Arctic | [Reiling and Dixon 2019, CCDR](https://europepmc.org/articles/PMC6615440) | abstract | high |
| Most likely human route | eating traditionally prepared country foods, including raw meat and organs of intermediate hosts | n/a | Same | Same | abstract | high |

For the sim this is the cleanest "high prevalence, low acute harm, real harm in pregnancy" disease: serology says most people in a hunting population meet it, tissue testing says the dose comes from specific organs of specific prey, and carnivore meat carries far more of it than herbivore meat.

### 2.12 Genes: how much harmful recessive load a person carries

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Recessive lethal alleles per haploid set of human autosomes | 0.29 (95% credible interval 0.10 to 0.84; 0.060 to 0.70 on a log-uniform prior) | alleles per gamete | estimated from the S-leut Hutterite pedigree, 1,642 genotyped living people, 64 to 78 founders | [Gao et al. 2015, Genetics](https://europepmc.org/articles/PMC4391560) | full text | high |
| What counts as "lethal" there | complete sterility or death by reproductive age when homozygous | n/a | Same | Same | full text | high |
| Mutational target size, fully recessive lethals | 6.8 x 10^4 base pairs (using 0.29, a mutation rate of 1.2 x 10^-8 per bp per generation, and a diploid Ne of 20,000) | bp | Same | Same | full text | high |
| Mutational target size, nearly recessive (h = 0.01) | 2.4 x 10^5 bp | bp | Same | Same | full text | high |
| Comparison with the older "lethal equivalents" figure | Gao's estimate is "lower than the previous estimates of the total number of lethal equivalents per haploid genome (0.7 in Bittles and Neel 1994)"; the authors call the gap "only about twofold", and say even their lower credible bound is about one sixth of the total lethal-equivalent load | n/a | Same | Same | full text | high |
| Definition the authors use | a lethal equivalent is a locus, or set of loci, that when homozygous would cause on average one death: one lethal mutation, or two mutations each with a 50% chance of killing (Morton, Crow and Muller 1956) | n/a | Same | Same | full text | high |
| Why the two numbers differ | lethal equivalents bundle all recessive damage including mild effects; Gao counts only alleles that are outright lethal or sterilising, so a "substantial fraction" but not all of the inbreeding burden is single lethal mutations | n/a | Same | Same | full text | high |
| Purging is visible in the data | in the gene-dropping simulations, a founder recessive lethal was lost in 68.7% of replicates and showed up as a homozygote in 8.19%; the loss rate for recessive lethals is higher than for neutral variants (60.0%), which the authors read as drift plus some selection | share of replicates | Same | Same | full text | high |
| Habsburg inbreeding load, for contrast | inbreeding load for child survival fell from 3.98 (SE 0.87) in 1450 to 1600 to 0.93 (SE 0.62) in 1600 to 1800, in a dynasty with mean kinship 0.0628 | lethal equivalents | European royalty, 71 marriages 1450 to 1800 | [Ceballos and Alvarez 2013, Heredity](https://europepmc.org/articles/PMC3716267) | abstract | high |

**What this does to the design file.** Design 17 sets founders at 0.7 lethal equivalents per inherited copy, from Bittles and Neel. Gao et al. 2015 is the newer, better-controlled estimate and it says 0.29 **outright lethals** per copy, with the older 0.7 figure being the broader lethal-equivalent total. Both can be kept honestly: use 0.7 as the total damage weight if harmful copies are allowed to be partly mild, or 0.29 if every harmful copy in the model kills. Using 0.7 with every copy fully lethal, as the cheap version does, roughly doubles the real death rate from this cause. The Habsburg row is the warning that this load is not a constant: a lineage that keeps inbreeding burns through its own lethals in a few generations, so the sim should expect purging, and the design file's existing purging note is right.

### 2.13 Genes: how related were small-population founders

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Share of ancient genomes with the long-ROH signature of close-kin parents | 54 of 1,785 (3.0%, CI 2.3 to 3.9) have sum of ROH over 20 cM exceeding 50 cM; not concentrated in any region or period | share of people | worldwide, last 45,000 years | [Ringbauer, Novembre and Steinrucken 2021, Nat Commun](https://europepmc.org/articles/PMC8440622) | full text | high |
| How that threshold maps to real pedigrees | 88% of first-cousin offspring and 20% of second-cousin offspring cross it; under 1% of third-cousin-or-more-distant offspring do | share | simulation in the same paper | Same | full text | high |
| The same threshold from small mating pools alone, with random mating | 34% of individuals in a population of 250; 8% in a population of 500 | share | simulation | Same | full text | high |
| Therefore | the 3.0% figure is an **upper bound** on the rate of first-cousin unions, not a measurement of it | n/a | Same | Same | full text | high |
| Background relatedness, before farming | every one of 43 individuals dated before 10,000 BP had a non-zero short-ROH total; **median sROH(4 to 8 cM) = 54.5 cM** | cM | worldwide | Same | full text | high |
| Background relatedness, western Eurasian foragers | sROH(4 to 8) ranging 13 to 66 cM | cM | western Eurasia | Same | full text | high |
| Background relatedness, early farmers | about 17 cM in Aegean, Levantine and Central Asian aceramic farmers; significant decline in all 8 regional transects that contain both foragers and farmers | cM | western Eurasia | Same | full text | high |
| What a short-ROH total is measuring | ROH of 4 to 8 cM come from parental lineages that met on average 10 to 30 generations back, so they reflect the size of the mating pool over roughly the previous half millennium (at 30 years per generation) | n/a | Same | Same | full text | high |
| Steppe and Baikal transects | forager-to-pastoralist transitions show the same drop (Western Pontic-Caspian median 14-something; Eastern Steppe median 32-something falling) | cM | Ukraine, Moldavia, Lake Baikal, Mongolia | Same | full text | medium (the exact medians were split across sentences in the text I read) |
| Sunghir, about 34,000 years ago | the individuals derive from a population of small effective size, with limited kinship and inbreeding levels similar to living hunter-gatherer populations; reads as a residential group embedded in a larger mating network | n/a | Sunghir, Russia | [Sikora et al. 2017, Science](https://europepmc.org/article/MED/28982795) | abstract | high |
| The design file's existing Sunghir claim | four individuals no closer than second cousins | n/a | Same | the Cambridge press summary already cited in design 17 | not re-read this pass | medium |

**What this does to the design file.** Design 17 already uses the 54 of 1,785 figure. Two things it should add. First, the 3.0 percent is an upper bound, and the paper gives the reason: a randomly mating band-network of 250 people produces that signature in 34 percent of its members with no cousin marriage at all. So if the sim's bands are genuinely small and closed, long-ROH-equivalent inbreeding should appear **without** anyone pairing with a cousin, and the sim should not treat a high F as evidence of broken avoidance rules. Second, the forager-versus-farmer short-ROH contrast (median about 54.5 cM before 10,000 BP, dropping to about 17 cM in early farmers) is a direct, datable yardstick for "how related is this band", better than any rule of thumb, and it is exactly the era the sim starts in. A sim run whose bands end up at farmer-level background relatedness at the start is wrong.

### 2.14 Genes: effective population size, and how many loci a simulation needs

| Quantity | Value (range) | Units | Where/when | Source (URL) | Read | Confidence |
|---|---|---|---|---|---|---|
| Long-term human diploid effective population size used in the load calculation | 20,000 | individuals | used by Gao et al. as the long-term human Ne | [Gao et al. 2015](https://europepmc.org/articles/PMC4391560) | full text | high (as a standard working value, not as a Paleolithic regional figure) |
| Effect of population size on load, at equilibrium | an individual in a population with larger Ne carries **more** expected recessive lethals; the recent human growth from small Ne to large Ne therefore raises the average number per person | n/a | theory in the same paper | Same | full text | high |
| Upper Paleolithic group structure | Sunghir people came from a population of small effective size; limited within-band relatedness sustained by a wider mating network, as in living hunter-gatherers | n/a | 34,000 BP | [Sikora et al. 2017](https://europepmc.org/article/MED/28982795) | abstract | high (no number) |
| Mating-pool sizes that the ROH data can distinguish | the ROH simulations are anchored at panmictic sizes of 250 and 500, and the paper plots expectations for panmictic population sizes against the data | individuals | Ringbauer simulation | [Ringbauer et al. 2021](https://europepmc.org/articles/PMC8440622) | full text (the per-size expectation curves are in Supplementary Note 4, which I did not read) | medium |
| Loci in a standard load simulation | 20,000 genes of 1,500 bp each (about 30 Mb of coding sequence) on 38 autosomes, recombination 1 x 10^-3 between genes, none within genes; mutation rate 1 x 10^-8 per site; deleterious to neutral mutation ratio 2.31 | loci | SLiM 3 non-Wright-Fisher model of a wolf-like exome | [Kyriazis, Wayne and Lohmueller 2021, Evol Letters](https://europepmc.org/articles/PMC7857301) | full text | high |
| How few loci still reproduce the effect | the authors cut the number of genes to 1,000 / 5,000 / 10,000 / 15,000. The effect of ancestral demography on extinction risk "is still present, although greatly diminished, with as few as 1000 genes, and remains substantial with as few as 5000 genes" | loci | Same | Same | full text | high |
| Dominance matters more than count | strongly deleterious mutations are the primary determinant of extinction risk, because they hide in heterozygotes in large populations and are exposed by later inbreeding; the authors model dominance as inversely related to selection strength (most harmful mutations most recessive) | n/a | Same | Same | full text | high |
| A practical warning from the same paper | simulations using the full continuous dominance-selection relationship were "extremely computationally intensive" and only ran for the smallest ancestral population sizes, so they used a two-class mixture instead | n/a | Same | Same | full text | high |

## 3. How the sim should use this

All of the below point at rows in `/home/claude/livingsim/designs/15-parasites-zoonoses.md` and `/home/claude/livingsim/designs/17-genetic-drift-inbreeding.md`. I have not edited either file.

### Design 15 (parasites and zoonoses), section 5 numbers table

These rows are currently ASSUMPTION and can now be filled:

| Current ASSUMPTION row | Replace with | From |
|---|---|---|
| "Prevalence of each germ in each local animal species: not set" | *Trichinella*: grizzly 71 to 73%, wolf 52% (18.5% for *T. nativa* alone), black bear 0.4% to 20% (use 5.8% for a boreal default), wolverine 66 to 78%, red fox 36%, polar bear 75%, walrus 2.9 to 41%, **herbivores zero**. *Echinococcus*: wolf 42%. *Toxoplasma*: fox 27 to 44% tissue, wolverine 62% sero, goose 9% tissue, caribou and ringed seal antibody-positive but tissue-negative. Tularemia: hosts known, percentages still missing | 2.1, 2.7, 2.11, 2.4 |
| "Larvae per gram in infected bear meat: not set" | mean 401 LPG in Yukon black bears, max 1,173; grizzly mean 35 LPG; wolverine mean 22.6 (range 0.1 to 295); 90% of infected bears over 1 LPG; the one positive Quebec bear over 5 LPG | 2.1 |
| "Rabies after a bite, untreated: not given" | provisional: limb bite about 5%, head or neck about 45%, multiple severe wounds about 27.5%, minor bite about 1%. Keep tagged ASSUMPTION because the source is a dog-bite risk matrix carrying the historical Babes categories | 2.10 |

New rows the design file does not yet have, and which change behaviour:

- **Cooking threshold for *T. nativa*: 1 minute at 67 C.** This is more forgiving than the 74 C for 15 seconds the file currently lists from CDC, and it is the Arctic-species figure. Use 67 C core sustained for a minute as the kill, which an ordinary cooking fire clears easily.
- **Dried meat is the dangerous preparation state, and this is measured, not inferred.** In the Saskatchewan outbreak the confirmed cases ate the dried meat (p<0.001); an Ontario outbreak came from bear jerky; a 2024 North Carolina outbreak came from bear jerky with a 50% attack rate. The sim should let a band dry bear meat, store it well, and then get sick in the hungry season from its own good preserved food. That is the kind of emergent irony the project wants, and it is real.
- **Attack rate per shared meal, for the exposure roll: 40 to 78% of everyone who eats an infected carcass, and effectively 100% of those who eat it raw or barely cooked.** Because meat from one kill is shared across the band, one infected bear should sicken most of a band of 30 to 40 at once, not one person. This is a much stronger event than a per-person independent roll would give.
- **Freezing does not clean bear meat but does clean fish.** *T. nativa* resists long-term freezing; *Dibothriocephalus* plerocercoids in pike are killed by -12 C for 96 hours or -14 C for 48 hours. A Saskatchewan-like winter supplies both routinely, so design 15's prediction that winter-frozen lake fish become safe to eat raw while frozen bear does not is now quantified at a temperature the map's weather will actually hit.
- **A parasite can survive in a carcass longer than the carcass is worth scavenging:** *T. spiralis* stayed infective 11 weeks in decaying tissue. So a scavenged carcass is not safer for being old.
- **Giardia carriage in wild animals was the same in human-free areas as in heavily used ones** (1987 watershed study). Beaver ponds should not be modelled as clean until people foul them; the animals are the reservoir.
- **Anthrax should be an event generator, not a per-day probability.** Template from wood bison: an outbreak in roughly 1 year in 4, lasting 16 to 44 days (mean 25.5), killing on the order of 1 to 363 animals (average 126), skewed to July rather than June, hitting bulls hardest. Design 15 already makes scavenging a found-dead animal the anthrax hot spot; this gives the hot spot a calendar.
- **Brucellosis in bison needs a decision before it ships.** See the flag in 2.8. This is the one row in design 15 I would not switch on as written.

### Design 15, section 8 open problems

- Open problem 1 ("animal prevalence rates are missing, the biggest research gap") is now largely closed for *Trichinella*, *Echinococcus* and *Toxoplasma*, and still open for tularemia, Giardia and fish tapeworm in local species.
- Open problem 3 (rabies bite-to-disease rate) is provisionally answered and should stay flagged.
- Open problem 4 (dogs) gets a push from the *Echinococcus* data: 42 percent of regional wolves carry it, so a band that keeps dogs that eat moose offal gets a parasite with a months-to-decades fuse, and the human disease gradient is already ten times higher in the north than the Canadian average. The decision on whether dogs exist at start is a real hazard decision, not a flavour one.
- Open problem 6 (cooking temperatures for tularemia and brucellosis in meat) is still open: both the Canadian Wildlife Health Cooperative and Alberta fact sheets say only "thoroughly cook", with no number.

### Design 17 (drift and inbreeding), section 5 numbers table

- **"Lethal equivalents per inherited copy: about 0.7, ESTIMATE"** can become a sourced pair: 0.7 lethal equivalents per haploid genome (Bittles and Neel 1994, as quoted by Gao) if harmful copies carry mixed severity, or **0.29 outright recessive lethals per haploid genome (95 percent CI 0.10 to 0.84, Gao et al. 2015)** if the cheap version keeps every harmful copy fully lethal. The design file's own ASSUMPTION row "all harmful copies fully lethal" is what forces the choice, and using 0.7 together with full lethality roughly doubles the real effect.
- **"Number of gene places L: not set (suggest 5,000 to 20,000), ASSUMPTION"** can be upgraded to a sourced practice figure: standard load simulations use 20,000 genes; the effect survives at 5,000 and is much weaker at 1,000. So the file's suggested range is right, and 5,000 is the defensible floor rather than a guess.
- **Add a row for the mutational target size:** 6.8 x 10^4 bp for fully recessive lethals, 2.4 x 10^5 bp for nearly recessive ones. This is the honest reason L cannot be a handful of loci: the target is tens of thousands of bases spread across the genome.
- **Add the dominance point:** strongly deleterious, highly recessive mutations drive extinction risk, and they are the ones that hide in large populations and get exposed when a group contracts. For the sim this means a band that splits off from a big healthy network should look fine for a generation and then get worse, which is a better story than a steady decline.
- **Add Ringbauer's upper-bound caveat and the panmictic-size anchors.** 34 percent of a randomly mating 250-person pool and 8 percent of a 500-person pool cross the first-cousin ROH threshold without any cousin marriage. Design 17's test section currently says "much higher than about 3 percent means bands are too isolated or attraction rules are too loose" — that test needs the caveat, because at the project's total population of 300 to 500 people the expected rate is well above 3 percent from pool size alone.
- **Add the forager background-relatedness yardstick:** median short-ROH total 54.5 cM before 10,000 BP, forager range 13 to 66 cM, early farmers about 17 cM, measuring the mating pool over the previous 10 to 30 generations. This is a direct validation target for the sim's own output at the right date, and it is the single best check in this report on whether the band network is the right size.

### Design 17, section 8 open problems

- Open problem 2 (L and founder relatedness are ASSUMPTION) is half closed: L now has a practice-backed floor. Founder relatedness is still a decision, but the Ringbauer forager figures say founders should start with substantial **background** relatedness and almost no **close-kin** relatedness, which is a specific and achievable starting condition rather than "unrelated".
- Open problem 4 (Ne for humans, borrowed from wildlife) is still open; I found no directly estimated Paleolithic or Mesolithic regional Ne.

## 4. GAPS

1. **Tularemia prevalence in snowshoe hare, muskrat and beaver as a percentage, for the northern plains or boreal.** Both Canadian fact sheets describe die-offs qualitatively with no numbers; the only hare serology I found (Greater Yellowstone) was 0 of 67. Next: Canadian Wildlife Health Cooperative regional reports and the Alberta and Saskatchewan wildlife disease annual summaries; the older Canadian muskrat literature (Labzoffsky, Hadwen) through a library proxy; a Journal of Wildlife Diseases search restricted to *Ondatra zibethicus* and *Lepus americanus*.
2. **Tularemia heat and freeze inactivation, and infectious dose, from a primary source.** Two attempts were refused by a safety filter mid-pass. The design file's existing dose row (10 to 50 bacteria) came from a general encyclopaedia entry. Next: the WHO tularaemia guideline sections after 6.2.5, which the page text truncated, read as a downloaded PDF rather than through a text extractor.
3. **Tularemia infection rate per exposure for hunters and trappers.** The WHO guideline explicitly gives no numeric risk for skinning hares, muskrats or beavers, and no hunter seroprevalence. The Cree 14 to 37 percent figures are the closest thing I have, and they are lifetime, not per-exposure.
4. **Diphyllobothrium prevalence in Canadian pike and whitefish.** The only pike figure I could reach is Kazakhstan (50.4 percent). Next: Canadian Journal of Zoology and Journal of Parasitology surveys of *Esox lucius* and *Coregonus clupeaformis*; the University of Manitoba thesis repository item that kept surfacing in searches (mspace.lib.umanitoba.ca item 5e70ee44) which I could not open; Fisheries and Oceans Canada fish parasite inspection data.
5. **Giardia prevalence in beaver as a percentage.** The 1987 Cascades study found *Giardia* in beaver faeces but reported no beaver-specific percentage. Next: Canadian municipal watershed surveillance reports; Environmental Health Review and Journal of Wildlife Diseases beaver surveys.
6. **Hydatid cyst prevalence in moose, elk and caribou.** The Journal of Wildlife Diseases papers on *E. granulosus* in moose (Alberta, and a cervid helminth survey) were both blocked by bot protection on two different hosts. Next: those same papers through an institutional repository, the Alces journal (which is open and had a Maine moose G8 paper), or the Alberta open-data wildlife disease reports.
7. **A rabies bite-to-disease rate measured for wolf or fox bites.** Only a dog-bite risk matrix was reachable. Next: the WHO rabies position paper and technical report series, and PHAC's rabies guidance; Russian and Scandinavian literature on Arctic fox rabies attacks.
8. **A native northern *Brucella* for caribou, reindeer or hare, with a prevalence.** Needed before brucellosis can honestly exist in a 12,000-years-ago sim, since the bison figures trace to a 1920s cattle introduction.
9. **Directly estimated effective population size for Upper Palaeolithic or Mesolithic regional populations.** Sikora et al. say "small effective size" without a figure in the abstract; Gao uses 20,000 as a long-term human value, which is a species-wide figure, not a regional one. Next: the Sikora 2017 full text and supplement; Ringbauer's Supplementary Note 4, which holds the panmictic-size expectation formulas that would let the sim convert its own ROH output into a mating-pool size; the Gravel and Schiffels demographic-inference literature.
10. **Reading depth.** Several prevalence rows (walrus 4 to 41 percent, Greenland outbreak deaths, the Alaskan walrus series) reached me through the Oksanen 2022 and Malone 2024 reviews quoting older papers, and are marked as such. The Yukon bear and wolverine papers, the Saskatchewan outbreak, the wolf *Echinococcus* survey and the Sikora paper were read as abstracts only.
11. **Web search budget.** The shared search budget ran out during this pass, so items 1, 4, 5, 6 and 7 could not get the second round of lookups they needed. A follow-up pass with search available should close most of them.
