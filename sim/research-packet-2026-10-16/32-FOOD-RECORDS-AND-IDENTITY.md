# Food records keep their identity, limits and missing information

October 16, 2026, America/Regina. This continues the body/data connection. The production individual mind, actual plant-mass ecology and whole autonomy rebuild remain unfinished; normal people runs remain blocked.

## What is connected

`food_evidence.py` reads explicitly selected, saved USDA SR Legacy records offline. It verifies the supplied local checksum, exact record identifier and food description/preparation, supported data type, water definition and gram units. It retains the reported amount, available minimum/maximum, analysis count, derivation, scientific-name fields and footnotes. It does not infer a species, match a biome, fetch more data or choose a food.

The caller must explicitly select the reported water value or an available reported minimum/maximum and supply applicability. There is no default statistic, automatic random sampling or invented uncertainty distribution. A missing field is not zero. Reported limits are not universal population bounds. The emitted composition contains water and leaves the rest uncharacterized; it does not classify all remaining mass as glucose, carbohydrate, protein, fat or waste.

That record-specific composition follows the existing material/swallowing connection. An integration check uses the blueberry record's reported value in the existing scripted collection → load sensation → private context → working store → ingestion → changed load → episodic reconstruction sequence. The initial stock, conversion to kilograms, rates, physical/cognitive profiles and commands in that check remain synthetic. It is not a real blueberry patch, a field calibration or spontaneous daily life. Hidden water content does not become personal nutritional knowledge. Swallowing water still does not replenish body hydration or energy.

## Original data retained

Three small original JSON responses, totalling **48,349 bytes**, were retrieved directly from the public USDA FoodData Central API and copied unchanged into `data/food-evidence/usda-sr/`. Their original captures and retrieval manifest are retained under `out/autonomy-audit-2026-10-16/food-records/`. These are data, not software. No downloaded code was executed. Local SHA-256 values check copy integrity; they are not publisher-signed authenticity checks. No antivirus scan or risk-free claim is made. The sandbox initially blocked the existing AVG HTTPS keylog path; the approved rerun succeeded without altering or bypassing that configuration.

| USDA record | Exact description | Reported water, g/100 g | Available water min–max | Analyses |
|---|---|---:|---|---:|
| [167640](https://fdc.nal.usda.gov/food-details/167640/nutrients) | Blueberries, wild, raw (Alaska Native) | 85.48 | 85.03–85.93 | 2 |
| [169804](https://fdc.nal.usda.gov/food-details/169804/nutrients) | Cranberries, wild, bush, raw (Alaska Native) | 86.0 | Not supplied | 1 |
| [169818](https://fdc.nal.usda.gov/food-details/169818/nutrients) | Prairie Turnips, raw (Northern Plains Indians) | 60.69 | 57.18–64.2 | 2 |

These are rounded, record-specific estimates. The [USDA SR Legacy documentation, section 4.5](https://www.ars.usda.gov/ARSUserFiles/80400525/Data/SR-Legacy/SR-Legacy_Doc.pdf), specifies the edible-portion 100-gram basis and describes analysis counts, rounding and optional statistics. It also says absent nutrient values are unavailable, rather than zero. Exact rational bookkeeping preserves the chosen reported value; it does not remove measurement uncertainty or establish an actual plant's composition. The [FoodData Central data-type documentation](https://fdc.nal.usda.gov/data-documentation/) distinguishes SR Legacy from other datasets; this adapter does not assume branded serving data have the same basis.

## Source claims corrected, numerical crop values preserved

The old ecology ledger called USDA 169804 a lingonberry source. The actual record says wild **bush cranberry** and names *Viburnum edule* in its top-level scientific-name field, but *Viburnum trilobum* in an attribute. Neither is a verified *Vaccinium vitis-idaea* record; the [US Forest Service lingonberry review](https://research.fs.usda.gov/feis/species-reviews/vacvit) identifies that species. The blueberry response also conflicts internally: `Vaccinium alaskaenese` at top level versus `Vaccinium angustifolium` in an attribute. The original wording and spelling remain intact. The importer preserves both fields and does not select a preferred species.

The misleading ecology key is now `eco.food.kcal_per_kg.bush_cranberry_usda169804`, with the exact record description, calculated-energy provenance, source URL and identity limitation. There is no false lingonberry alias. The blueberry and turnip source notes also point to their exact records. The existing 610, 550 and 1,560 kcal/kg values agree with the records' 61, 55 and 156 kcal/100 g by unit conversion. These are reported food-energy values, not digestion rates or immediately usable energy.

An important unresolved transfer remains: the forest/peatland calculations combine mixed-species regional yield studies with these Alaska food records. The Finnish bilberry/lingonberry pair is not the Alaska blueberry/bush-cranberry pair. The boreal crop claim is now marked as an assumption and its source mismatch is stated, rather than presenting the arithmetic as matched biological evidence. **Changing the label does not justify the transfer.** Every ecology parameter value and unit was compared against the preserved section-31 source, accounting for the renamed key; all remain unchanged. This does not prove identical whole-world histories or validate the old crop model.

The existing map's forage stock is an aggregate person-day food budget (`land_adapter.py`), not a measured mass of an identified plant. No record-based conversion of that budget to kilograms, or automatic assignment of these species to cells, was added. Named plant parts, actual mass stocks, preparation, applicable regional data and uncertainty still need mechanisms before a realistic digestive path can consume them.

## Verification and continuation

The stage freezes 101 source files and four primary-data/manifest files before testing in `source-and-data-snapshot.zip`. The source census, data census, XML, record-specific retained-matter examples, full ecology-value comparison and verification/continuation records sit beside it. Historical stage-31 results remain tied to their own 99-file snapshot.

**128 focused checks passed. The latest full working-copy suite passed 531 tests, with 1 optional timing test skipped and 2 existing warnings, in 218.92 seconds.** After the run, all current source/data hashes matched the frozen snapshot and both named protected master/stable baseline hashes matched. This is a named-file check, not an exhaustive stable-copy census.

Checks cover original record integrity and identity, explicit statistics, absent-versus-zero values, incompatible units/data types, conflicting/duplicate water rows, invalid amounts, retained scientific-name conflicts, exact constituent conservation and the real-record/private-memory integration. They do not establish a human diet, body hydration model, arbitrary food digestibility, independent choices or whole-simulation realism.

Continue with actual plant/part/preparation mass identities and compatible evidence. Then connect applicable digestion, absorption, water balance, energy and limited bodily sensing to private motivation and deliberation. The remaining attention/raw-input-retention boundary, affect, experimentation, chosen construction, real communication, individual participation and long-run validation remain open. Do not substitute script commands or task-priority scores for the missing person.
