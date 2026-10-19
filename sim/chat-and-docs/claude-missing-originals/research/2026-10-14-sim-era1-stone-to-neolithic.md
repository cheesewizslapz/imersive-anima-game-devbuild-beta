# Era 1 Catalog: Stone Age to Neolithic (about 3 million to 5,000 years ago)

*Research input for the living-world simulation. Gathered facts only, no design decisions. Written 2026-10-14. Companion to `research/2026-10-14-civilization-tech-and-npc-identity.md`, which already covers the broad tech ladder; this document does not repeat that tree and instead goes one level deeper, entry by entry.*

## How to read this document

- **Dates.** "Ma" means million years ago, "ka" means thousand years ago, "BP" means before present. "BCE" is used where a source gives it. Many early dates are argued over. Anything contested is tagged **DEBATED** in the entry.
- **Size.** About 140 entries (143 IDs; F9, W4 and P17 are short cross-reference stubs). That is above the 60-120 target; the extra entries are mostly regional variants (several farming centres, boat types, medical practices).
- **Entry format.** Every entry has the same fields: *Materials in*, *Needs first* (other entry IDs), *Driving need*, *Payoff*, *Opens up* (entry IDs), *Difficulty* and *Earliest* (date and place). **Difficulty is my own rating** (easy, medium, hard) with a one-line reason; sources do not rate difficulty.
- **Chains.** Entries are grouped into tech chains (letters: S stone, F fire, H hafting and glue, W wood/bone, T hunting, Fi fishing, C hides and clothing, R fibre, Sh shelter, P food processing, V containers and pottery, B boats, A farming and herding, M medicine, O pigment/ornament/trade). Each chain starts with an indented tree. Cross-chain links appear in the *Needs first* field.
- **BIG JUMP** marks an entry where two separate branches had to meet before it was possible (for example heat control plus bark knowledge giving tar). Section 17 lists all of them in one place.
- **Seed assumption.** The brief gives bands a Neanderthal-level start: fire, stone tools, spear hunting, hides, simple shelter. Entries marked **[SEED?]** are things a Neanderthal-level group arguably already had, so you may want to decide whether they start known or must be discovered.
- **Source quality warning.** Most links are Wikipedia articles, news write-ups of papers, and a few primary or museum pages. Where the page I read did not give a date or number, I say so rather than fill it in. Several Wikipedia pages disagree with each other (flagged inline). Section 18 ("Gaps") lists what I could not confirm.
- **Prior doc.** Facts the earlier Project document already sourced (granaries, wells, hafting labour times, loom costs, 20-200 years to domesticate wheat, storage-before-farming) are referred to as "prior doc" and not re-derived.

## Summary: what the record says that a simulation can use

1. **Most "inventions" came in prerequisite stacks, not single ideas.** Birch tar needs fire, bark, and a narrow 350-400 degree C window. A bow needs hafting, cordage, glue, and a springy wood. A fitted coat needs hides, scraping, an awl or needle, and sinew or cord. The catalog below makes each stack explicit.
2. **Knowledge often came long before the need.** Fired clay figurines are dated to 29,000-25,000 BCE ([Pottery](https://en.wikipedia.org/wiki/Pottery)) while the earliest pots are about 20,000-19,000 years old and widespread pottery comes later still. People knew clay hardens in fire for thousands of years before a pressure (cooking, storage, carrying water) made them use it for vessels. This is a direct model for "can discover only when they feel the need."
3. **Many ancient techs were invented more than once in different places** (Levallois, dugouts, pottery, plant domestication in at least seven separate regions). A sim can let different bands find the same thing independently.
4. **Some techs have a hard environmental gate**: birch for tar, flint or obsidian for sharp edges, limestone for plaster, oak for acorns, snow for snow houses, wild grass stands for farming. These gates are listed in *Materials in*.
5. **Some techs cost far more labour than the thing they replace** (a ground flint axe took about 60 hours to grind smooth, per [The Past](https://the-past.com/feature/testing-times-examining-insights-from-experimental-archaeology)). That cost is why they spread late.

## Master map: the big trunks

```
FIRE (F) ------------------------------------------------------------+
  |                                                                    |
STONE (S) --- HAFTING/GLUE (H) --- HUNTING (T) --- FISHING (Fi)        |
  |                |                    |                              |
  |            FIBRE (R) ---- HIDES/CLOTHES (C) --- SHELTER (Sh)       |
  |                |                                                   |
WOOD/BONE (W) ----+---- BOATS (B)                                      |
                                                                       |
FOOD PROCESSING (P) --- CONTAINERS/POTTERY (V) <----------------------+
        |                       |
   FARMING + HERDING (A) --- (bridge to Era 2: kiln, native copper, plough, wheel)
        |
   MEDICINE (M)   PIGMENT/ORNAMENT/TRADE (O)  (side branches that feed social structure)
```

Rough order of the major unlocks, with the dates found in this research pass:

| Step | Rough date | Source |
|---|---|---|
| Simple flaked stone | 2.9 Ma (3.3 Ma is DEBATED) | [Oldowan](https://en.wikipedia.org/wiki/Oldowan) |
| Handaxes | about 1.95 Ma | [Acheulean](https://en.wikipedia.org/wiki/Acheulean) |
| Fire used (first claims) | 1.0-1.79 Ma, DEBATED | [Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans) |
| Hafted stone points | about 500 ka | [Hafting](https://en.wikipedia.org/wiki/Hafting) |
| Wooden throwing spears | 400-300 ka (maybe 200 ka) | [Schöningen](https://en.wikipedia.org/wiki/Sch%C3%B6ningen_spears) |
| Prepared-core flakes | about 400 ka | [Levallois](https://en.wikipedia.org/wiki/Levallois_technique) |
| Heat-treated stone, compound glue, shell beads, engraved ochre | 164 ka; 71 ka; 75 ka; 75 ka | see S8, H3, O3, O2 |
| Bow, bone needle, cordage | 64 ka; 61-50 ka; 52-41 ka | see T4, C7, R1 |
| Boats across open sea (indirect) | 65-48 ka, DEBATED | [Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia) |
| Ground grain, huts, fish hooks | 23 ka; 23 ka; 22.8 ka | see P3, Sh3, Fi3 |
| Pottery | 20-19 ka | [Pottery](https://en.wikipedia.org/wiki/Pottery) |
| Domestic dog, bread, beer (DEBATED) | 17.4 ka; 14.4 ka; 13 ka | see T8, P7, P9 |
| Dugout canoe, nets | about 10 ka | see B3, Fi4 |
| Farming (Near East, China, Mexico, Andes, New Guinea) | 11-8 ka, separately | see A-chain |
| Cheese, salt, lime plaster, mudbrick towns | 9-7 ka | see P10, P14, Sh10 |
| Native copper hammered | up to 6500 BCE (Great Lakes) | [Old Copper Complex](https://en.wikipedia.org/wiki/Old_Copper_Complex) |

---

## 1. STONE CHAIN (S)

```
S1 Core-and-flake percussion (Oldowan)            [SEED?]
 |-- S2 Bifacial handaxe (Acheulean)               [SEED?]
 |    |-- S3 Soft-hammer shaping (bone/antler/wood hammer; needs W3)
 |    '-- S4 Prepared-core flakes (Levallois)       [SEED? Neanderthal-level]
 |         '-- S5 Blade cores (long parallel flakes)
 |              |-- S6 Burins / gravers (work bone, antler, hide edges)
 |              '-- S7 Microliths (needs H5 to be useful)
 |-- S8 Heat treatment of stone  *** BIG JUMP: S1 + F2 ***
 |    '-- S9 Pressure flaking
 |-- S10 Abrading / grinding stone (ground-edge tools)
 |    '-- S11 Ground and polished axe/adze (needs H1)
 |         '-- S12 Flint mining (shafts)
 '-- S13 Chosen-stone sourcing and obsidian exchange (needs O7 contact)
```

**S1. Core-and-flake percussion (Oldowan)** [SEED?]
- *Materials in:* river cobbles of quartz, quartzite, basalt, trachyte, chert, later flint and obsidian; a hammerstone. At Gona, Ethiopia, about 70% of artifacts are trachyte, which suggests makers chose better stone ([Oldowan](https://en.wikipedia.org/wiki/Oldowan)).
- *Needs first:* none (baseline skill).
- *Driving need:* hunger and carcass access (butchery, cracking bones for marrow, cracking nuts), plus woodworking and hide work, all supported by microwear and cut marks ([Oldowan](https://en.wikipedia.org/wiki/Oldowan)).
- *Payoff:* a razor edge from a cobble. Cut-marked bones at Gona show butchery.
- *Opens up:* S2, S10, F-chain uses of fire for stone (S8).
- *Difficulty:* easy. A hammerstone hit on the edge of a suitable cobble produces a flake (conchoidal fracture); no prior tech needed.
- *Earliest:* about 2.9 Ma at Nyayanga, Kenya; about 2.6 Ma at Gona, Ethiopia ([Oldowan](https://en.wikipedia.org/wiki/Oldowan)). **DEBATED:** the 3.3 Ma Lomekwian tools from West Turkana, Kenya, predate the genus Homo, and it is unclear whether they belong to the same tradition. It is also uncertain which hominin made the earliest tools.

**S2. Bifacial handaxe (Acheulean)** [SEED?]
- *Materials in:* any workable stone; flint in western Europe, basalt and mudstone in Africa, quartzite and others elsewhere. Handaxes were usually worked near the stone source ([Acheulean](https://en.wikipedia.org/wiki/Acheulean)).
- *Needs first:* S1.
- *Driving need:* heavy butchery. Wear analysis of handaxes at Boxgrove, England (about 480 ka) suggests butchering animals, not woodworking or digging ([Acheulean](https://en.wikipedia.org/wiki/Acheulean)).
- *Payoff:* a durable, resharpenable edge. Prior doc notes it needed a mental picture of the finished tool. Many sites hold hundreds of apparently unused handaxes, so some use may have been social (display or marking identity); this is argued, not settled.
- *Opens up:* S3, S4.
- *Difficulty:* medium. It needs planned multi-strike shaping, but it was learned by hominins well before modern humans.
- *Earliest:* about 1.95 Ma (Ethiopia, reported 2023); West Turkana about 1.76 Ma; Konso about 1.5 Ma; Athirampakkam, India, about 1.51 Ma ([Acheulean](https://en.wikipedia.org/wiki/Acheulean)). Handaxes from Spain are older than 900 ka. **DEBATED:** who made the first ones (Homo ergaster is a leading candidate), and when they left Africa (somewhere between 1.5 Ma and 800 ka). It persisted to about 130 ka, and possibly to about 50 ka in East Asia.

**S3. Soft-hammer (bone, antler, wood) shaping**
- *Materials in:* a billet of bone, antler or hardwood; a handaxe or core.
- *Needs first:* S2, W3.
- *Driving need:* the need to thin and finish tools and to resharpen blunt ones.
- *Payoff:* more control of shape; blunt tools can be resharpened ([Acheulean](https://en.wikipedia.org/wiki/Acheulean)).
- *Opens up:* finer bifaces, S9.
- *Difficulty:* medium. The material is simple, but it needs the insight that a softer hammer gives a different flake.
- *Earliest:* about 480 ka, Boxgrove, England (oldest Eurasian evidence); possibly about the same time in Africa ([Acheulean](https://en.wikipedia.org/wiki/Acheulean)).

**S4. Prepared-core flakes (Levallois)** [SEED? Neanderthals used it]
- *Materials in:* flint-like stone in nodules big enough to shape a "tortoise" core.
- *Needs first:* S2 (or S3).
- *Driving need:* economy of stone and a need for long cutting edges when good stone is far away.
- *Payoff:* one blow yields a pre-shaped flake (scraper, knife or point). A 2013 study found the method gives the longest cutting edge per unit weight of stone, which may have let people range farther without running short ([Levallois](https://en.wikipedia.org/wiki/Levallois_technique)).
- *Opens up:* S5 by way of the idea of planned core shape.
- *Difficulty:* hard. You must plan several strikes to set up one.
- *Earliest:* about 400 ka, Kapthurin Formation, Kenya; 335-325 ka Nor Geghi, Armenia; Attirampakkam, India transition at 385 ± 64 ka ([Levallois](https://en.wikipedia.org/wiki/Levallois_technique)). **DEBATED:** the page says it likely arose independently in different populations, and that archaeologists disagree on how to define it.

**S5. Blade cores (long, parallel-sided flakes)**
- *Materials in:* high-quality flint or chert nodules; hammerstone and soft hammer.
- *Needs first:* S4, S3.
- *Driving need:* more usable edge from each nodule and standard blanks for specialist tools (burins, endscrapers, backed blades).
- *Payoff:* the Upper Paleolithic is marked by flint industries that shifted to fine blades from shorter flakes ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)). I found no yield figures in the sources read.
- *Opens up:* S6, S7.
- *Difficulty:* hard. It needs setting up a controlled crest and platform.
- *Earliest:* the page dates the Upper Paleolithic to roughly 50-12 ka and gives no site date for blades. **DEBATED/unconfirmed:** blades appear in some earlier African and Levantine contexts, which I did not confirm in this pass.

**S6. Burins and gravers (tools for working bone, antler, hide)**
- *Materials in:* blades (S5).
- *Needs first:* S5.
- *Driving need:* shaping bone and antler needles, points and hooks; scraping hides.
- *Payoff:* made grooved and engraved bone/antler and finer hide work possible ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)).
- *Opens up:* W5, C7, Fi3.
- *Difficulty:* medium. The burin blow (knocking a spall off an edge) is a trick but easy once seen.
- *Earliest:* Upper Paleolithic, no specific date given in the source.

**S7. Microliths (tiny geometric stone inserts)**
- *Materials in:* blades or microblades snapped using the microburin technique; wood, bone, resin or fibre for the handle.
- *Needs first:* S5, H1, H2 or H3 (adhesive).
- *Driving need:* making weapons and tools repairable. The haft is harder to make than the point, so worn stone pieces are swapped out ([Microlith](https://en.wikipedia.org/wiki/Microlith)).
- *Payoff:* about 6-18 microliths per spear or harpoon, 1-2 per arrow; cheap, replaceable edges ([Microlith](https://en.wikipedia.org/wiki/Microlith)).
- *Opens up:* better arrows (T4), harpoons (Fi2), sickle blades (A1).
- *Difficulty:* medium. The cost is in the handle and glue, not the chip.
- *Earliest:* about 48-45 ka, Fa-Hien Lena Cave, Sri Lanka (the earliest known); Mesolithic Europe 8300-6700 BCE for laminar types; Near East Kebaran 22,000-18,000 BP ([Microlith](https://en.wikipedia.org/wiki/Microlith)).

**S8. Heat treatment of stone** *** BIG JUMP: S1 + F2 ***
- *Materials in:* silcrete (a fine-grained, silica-cemented rock) or similar; a hearth.
- *Needs first:* S1, F2 (controlled hearth).
- *Driving need:* poor local stone that flakes badly.
- *Payoff:* heating made silcrete easier to flake ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)). At Blombos, some silcrete blanks were heat-treated first, and silcrete made 72% of the points found ([Blombos Cave](https://en.wikipedia.org/wiki/Blombos_Cave)). I found no temperatures in these sources.
- *Opens up:* S9; later, the idea that fire changes materials in useful ways (V6, F11).
- *Difficulty:* hard. You must notice that stone buried in a fire flakes differently and then repeat it under control.
- *Earliest:* about 164 ka, Pinnacle Point, South Africa, continued through the Still Bay culture to about 72 ka ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)).

**S9. Pressure flaking**
- *Materials in:* a punch of bone or antler tine (later copper); heat-treated stone helps.
- *Needs first:* S3, ideally S8.
- *Driving need:* finer points, and notches so points could be bound securely to shafts.
- *Payoff:* sharper, more finely detailed tools and tighter binding ([Pressure flaking](https://en.wikipedia.org/wiki/Pressure_flaking)).
- *Opens up:* notched and barbed points (T4), later leaf points.
- *Difficulty:* hard. The control skill takes long practice.
- *Earliest:* about 73 ka at Blombos Cave, South Africa. The earlier view was no more than about 20 ka (Solutrean, France and Spain), so this date moved by about 55,000 years ([Pressure flaking](https://en.wikipedia.org/wiki/Pressure_flaking)). Blombos Still Bay points show some of the earliest known pressure flaking ([Blombos Cave](https://en.wikipedia.org/wiki/Blombos_Cave)).

**S10. Abrading and grinding stone (ground-edge tools, grindstones)**
- *Materials in:* a hard abrasive stone slab, sand, water; basalt, greenstone or flint blanks.
- *Needs first:* S1.
- *Driving need:* edges that do not shatter (axes), and flat surfaces to crush seeds (P3).
- *Payoff:* durable edges and a way to turn seeds into flour.
- *Opens up:* S11, P3, R5 (drilled whorls).
- *Difficulty:* medium. It is slow, but the idea (rub stone on stone) is simple.
- *Earliest:* Madjedbebe, northern Australia, has ground-edge axe heads and grindstones, with the occupation dated to about 65 ka ([Madjedbebe](https://en.wikipedia.org/wiki/Madjedbebe)); **DEBATED:** a 2020 study argued termite disturbance could explain that old date, and the broader view is at least 50 ka ([Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia)). A grindstone with wild-grain starch at Ohalo II, Israel, is about 23 ka ([Ohalo II](https://en.wikipedia.org/wiki/Ohalo_II)).

**S11. Ground and polished axe or adze**
- *Materials in:* hard tough stone (greenstone, microdiorite, basalt, or flint); abrasive; a hardwood handle.
- *Needs first:* S10, H1 (hafting), W7 (carpentry need).
- *Driving need:* felling trees, clearing land, shaping timber, hollowing logs.
- *Payoff:* experiments since the 1950s in Denmark and Norway found stone axes very effective at felling large hardwoods, and polished axes lasted much longer than flaked ones ([The Past](https://the-past.com/feature/testing-times-examining-insights-from-experimental-archaeology)). Cost: about 60 hours to grind a flint axe smooth, roughly half that for greenstone or microdiorite (same source). A Pennsylvania experiment found about 8 hours to grind each basalt adze ([PA Historical Commission experiment](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/)).
- *Opens up:* B3, large timber houses (Sh9), field clearance (A-chain), timber for pit and wells.
- *Difficulty:* medium. The time cost is high but the steps are plain.
- *Earliest:* ground-edge axe heads at Madjedbebe (see S10, DEBATED date); the Neolithic European spread is not dated in the sources I read.

**S12. Flint mining (shafts into chalk or limestone)**
- *Materials in:* antler picks and stone mauls (not confirmed in the sources read); good flint seams below ground.
- *Needs first:* S11 (or heavy digging tools), W5, a group large enough to share labour.
- *Driving need:* surface flint is gone or poor.
- *Payoff:* fresh, un-weathered flint in bulk for axes. Neolithic mining sites include Spiennes (Belgium), Grimes Graves (England) and Krzemionki (Poland) ([Flint mining](https://en.wikipedia.org/wiki/Flint_mining)). No depth, date or output figures were in the page I read.
- *Opens up:* axe trade networks (O7).
- *Difficulty:* hard. It needs underground digging, ventilation and shared planning (my rating).
- *Earliest:* Neolithic; exact first dates not confirmed.

**S13. Chosen-stone sourcing and obsidian exchange**
- *Materials in:* obsidian (volcanic glass) or other prized stone; a way to carry it.
- *Needs first:* S1, plus the contact and travel of O7.
- *Driving need:* local stone is poor, or a source has a much sharper material.
- *Payoff:* a well-made obsidian blade can have an edge about three nanometres thick, many times sharper than a surgical steel scalpel, but it is brittle ([Obsidian](https://en.wikipedia.org/wiki/Obsidian)). Obsidian is light and yields many tools per lump, so it is cheap to move ([Obsidian use in Mesoamerica](https://en.wikipedia.org/wiki/Obsidian_use_in_Mesoamerica)). Each source has a chemical fingerprint, so archaeologists can trace pieces back to it.
- *Opens up:* O7 (trade networks), sea voyages (B2).
- *Difficulty:* medium. Knowing where the sources are is the hard part.
- *Earliest:* Acheulean obsidian at Kariandusi, Kenya, put at 700,000 BC by that page (few objects); Anatolian obsidian in the Levant and Iraqi Kurdistan from 12,500 BCE ([Obsidian](https://en.wikipedia.org/wiki/Obsidian)); Melian obsidian at Franchthi Cave, Greece, from 13,000 BCE, treated as the earliest sign of sea travel there ([Franchthi Cave](https://en.wikipedia.org/wiki/Franchthi_Cave)).

---

## 2. FIRE CHAIN (F)

```
F1 Use of natural fire (scavenged flame)              [SEED]
 '-- F2 Habitual hearth and ember-keeping              [SEED]
      |-- F3 Cooking (roasting, smoking)               [SEED]
      |    '-- F10 Hot-rock / earth-oven cooking (needs a pit or V5)
      |         '-- P4 Acorn leaching (hot method)
      |-- F4 Fire-making by percussion (flint + pyrite + tinder)  [SEED?]
      |-- F5 Friction fire (hand drill, plough, bow drill)
      |-- F6 Heat-bending / fire-hardening of wood
      |-- F7 Lamps (fat in stone or shell)
      |-- F8 Landscape burning
      |-- F9 Smoke and heat drying -> P15
      |-- S8 Heat treatment of stone    *** BIG JUMP ***
      |-- H2 Birch tar                  *** BIG JUMP ***
      |-- V6 Pottery                    *** BIG JUMP ***
      '-- F11 Lime burning -> Sh10 plaster   *** BIG JUMP ***
```

**F1. Use of natural fire** [SEED]
- *Materials in:* lightning or bush-fire flames; dry fuel.
- *Needs first:* none.
- *Driving need:* cold, dark, predators.
- *Payoff:* warmth and light; more edible food after burns (see F3).
- *Opens up:* F2.
- *Difficulty:* easy to benefit from, hard to keep alive without F2 habits.
- *Earliest:* **DEBATED.** Wonderwerk Cave, South Africa, 1.0-1.79 Ma (burnt bone and ashed plants deep in the cave, beyond reach of wildfire); Koobi Fora ~1.5 Ma and Chesowanja ~1.4 Ma (reddened sediment that bush-fires can also produce); Gesher Benot Ya'aqov, Israel, 790-690 ka ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)).

**F2. Habitual hearth and ember-keeping** [SEED]
- *Materials in:* a supply of dry fuel; a way to carry or bank embers.
- *Needs first:* F1.
- *Driving need:* the same as F1, now every night; warmth while sleeping.
- *Payoff:* regular fire use at Qesem Cave, Israel (before 382 ka to about 200 ka); a fireplace at Terra Amata, France (380-230 ka); five hearths at Saint-Estève-Janson, France (about 200 ka); at Abric Romaní, Spain, eight evenly spaced hearths along a rock wall, possibly for warmth during sleep ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans); [Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Prior doc dates habitual hearths at about 400 ka.
- *Opens up:* F3-F11, S8, H2.
- *Difficulty:* medium. The hard part is logistics (fuel, keeping embers dry), not insight.
- *Earliest:* about 400-200 ka for habitual hearths.

**F3. Cooking (roasting, smoking)** [SEED]
- *Materials in:* fire, meat, plants, shellfish.
- *Needs first:* F2.
- *Driving need:* tough or toxic foods; spoilage.
- *Payoff:* Neanderthals appear to have roasted pine cones (Gorham's Cave), roasted and smoked meat (El Sidrón), and roasted crabs (Figueira Brava, Portugal) ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Evidence is partial, so treat these as "may have".
- *Opens up:* F10, P8, P15.
- *Difficulty:* easy.
- *Earliest:* **DEBATED.** About 780 ka at Gesher Benot Ya'aqov, Israel (heated fish teeth); some studies suggest cooking began ~1.8 Ma from reduced molar size; critics argue cooking became common only ~250 ka, and a mouse experiment found no calorie gain from cooked meat ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)).

**F4. Fire-making by percussion (flint and iron pyrite)** [SEED?]
- *Materials in:* iron pyrite nodules, flint, dry tinder (tinder fungus is the documented example).
- *Needs first:* F2, plus a pyrite source.
- *Driving need:* a fire that went out in rain or travel was a real loss; fire-making frees the band from guarding flame (prior doc).
- *Payoff:* fire on demand.
- *Opens up:* travel to places without fire sources; F5 as a mineral-free alternative.
- *Difficulty:* medium. Pyrite is not everywhere, and you must connect sparks to tinder.
- *Earliest:* **DEBATED.** Barnham, England, about 400 ka (burnt soil, fire-cracked handaxes and pyrite fragments), described by one expert as largely circumstantial; northern France about 50 ka (use-wear on handaxes suggests pyrite strikes) ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)). Tinder fungus was in use at the Neolithic La Draga site, and Ötzi carried tinder fungus, flint and pyrite around 3300 BCE ([Fire making](https://en.wikipedia.org/wiki/Fire_making); [Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).

**F5. Friction fire (hand drill, fire plough, bow drill)**
- *Materials in:* two dry woods (spindle and hearth board), tinder; for a bow drill, cord (R1) and a bow.
- *Needs first:* F2, W-chain woodworking, R1 for the bow version.
- *Driving need:* regions without pyrite.
- *Payoff:* fire in any wooded place.
- *Opens up:* everyday fire independence; bow drill later gives drilling for beads (O3).
- *Difficulty:* medium to hard to learn the skill, easy to understand.
- *Earliest:* **no dated evidence found** because wood rarely survives. The Control of fire page calls friction methods a later development; the Fire making page gives no dates for hand drill, plough, bow drill or saw. The hand drill is described as the most widespread method among indigenous cultures ([Fire making](https://en.wikipedia.org/wiki/Fire_making)). Treat the first date as unknown.

**F6. Heat-bending and fire-hardening of wood**
- *Materials in:* wood shafts, embers.
- *Needs first:* F2, W1.
- *Driving need:* straighter, harder shafts and spear tips; seating a tool in a shaft.
- *Payoff:* for hafting, the end of the shaft was softened by burning or soaking before the tool was seated ([Hafting](https://en.wikipedia.org/wiki/Hafting)). Kalambo Falls, Zambia (about 180 ka) has charred logs and possibly fire-hardened wooden tools; the page presents it as possible ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)). The Schöningen page does not mention fire hardening of the spears.
- *Opens up:* H1, T4 (bows).
- *Difficulty:* easy to medium (char too much and the wood is ruined).
- *Earliest:* about 180 ka (possible); **DEBATED**.

**F7. Lamps (fat in a hollowed stone or shell)**
- *Materials in:* a hollowed stone or shell, animal fat (butter, fish oil, seal oil in later practice), a wick of moss or cottongrass.
- *Needs first:* F2, P8 (rendering fat).
- *Driving need:* deep caves, polar winter dark, work at night.
- *Payoff:* controlled light. The Inuit qulliq used dried moss or cottongrass wicks, and a slab of blubber could melt over the lamp to feed it ([Oil lamp](https://en.wikipedia.org/wiki/Oil_lamp)).
- *Opens up:* work in snow houses (Sh6), deep cave art (O5).
- *Difficulty:* easy.
- *Earliest:* curved stone lamps are put in the 10th millennium BCE, with the oldest stone-oil lamp found at Lascaux in 1940 ([Oil lamp](https://en.wikipedia.org/wiki/Oil_lamp)). Fuel for the Lascaux lamp is not specified.

**F8. Landscape burning**
- *Materials in:* fire; dry grass or understory.
- *Needs first:* F2.
- *Driving need:* drive game, get fresh plant growth, open dense forest.
- *Payoff:* in Australia, deliberate burning is evidenced about 46 ka and is argued to have reshaped vegetation toward open forest and grassland (Gammage); Josephine Flood describes it as resource management rather than agriculture ([Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia)).
- *Opens up:* easier hunting, grazing, and later field clearance (A-chain).
- *Difficulty:* medium. It needs knowledge of local plant response and fire behaviour.
- *Earliest:* **DEBATED.** Ash deposits in the Coral Sea suggest fire was already important over 100 ka; deliberate burning about 46 ka ([Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia)). Claims of hominin fire-driving of prey 200-100 ka are flagged "citation needed" on the Control of fire page.

**F9. Smoke and heat for drying** (see P15).

**F10. Hot-rock cooking and earth ovens**
- *Materials in:* cobbles that survive heating, a pit, wet leaves or other green cover, earth.
- *Needs first:* F3, a digging tool (W2).
- *Driving need:* cooking big pieces, tough roots, or boiling when no pot exists.
- *Payoff:* an earth oven cooks "several hours to a full day"; a basket of acorn soup can be boiled with hot stones ([Earth oven](https://en.wikipedia.org/wiki/Earth_oven); [Acorn](https://en.wikipedia.org/wiki/Acorn)).
- *Opens up:* P4, P6, P7.
- *Difficulty:* medium. The idea is easy, the timing is not.
- *Earliest:* a Central European earth oven at 29,000 BCE (site not named in the page); heated rocks used for cooking in the PPNA Near East, leaving fire-cracked rock in buildings ([Earth oven](https://en.wikipedia.org/wiki/Earth_oven); [PPNA](https://en.wikipedia.org/wiki/Pre-Pottery_Neolithic_A)).

**F11. Lime burning** *** BIG JUMP: F2 high heat + limestone knowledge + a need for sealed floors and walls ***
- *Materials in:* limestone, a great deal of wood fuel, water for slaking.
- *Needs first:* F2 and enough sustained heat (the plaster page gives about 2200 degrees F, roughly 1200 degrees C, for quicklime).
- *Driving need:* durable floors and walls in settled houses; plaster for statues and storage.
- *Payoff:* plaster, a hard, waterproof wall and floor finish; later cement.
- *Opens up:* Sh10; the high-heat know-how later feeds kilns and smelting (Era 2).
- *Difficulty:* hard. It needs both an understanding of what burning limestone does and the fuel for a very hot fire.
- *Earliest:* lime plaster at Nahal Ein Gev II (Natufian) about 12 ka, 2,000 years earlier than previously thought ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)); 'Ain Ghazal statues, Jordan, about 7200 BCE; widespread in PPNB Jericho, Çatalhöyük and Çayönü ([Lime plaster](https://en.wikipedia.org/wiki/Lime_plaster)). Fuel per kilogram of lime was not given in the sources read.

---

## 3. HAFTING AND ADHESIVES CHAIN (H)

```
H1 Bound haft (sinew / rawhide / fibre wrap, slotted shaft)   [SEED?]
 |-- H2 Birch tar (dry-distilled bark)   *** BIG JUMP: F2 + birch + heat window ***   [SEED? Neanderthal evidence]
 |-- H3 Compound glue (plant gum + ochre; or bitumen + ochre)  *** BIG JUMP: F2 + O1 + gum ***
 |-- H4 Conifer pitch / resin
 |-- H5 Slotted composite haft (microlith inserts)  (needs S7)
 '-- H6 Tar / bitumen sealing (boats, pots, teeth)   (needs H2 or bitumen seeps)
```

**H1. Bound haft (stone point fixed to a handle)** [SEED?]
- *Materials in:* sinew, rawhide strips, split deer gut, plant-fibre cordage (the source names Australian sea-grass cordage); a shaft with bark removed where gripped; flanges or notches in the stone ([Hafting](https://en.wikipedia.org/wiki/Hafting)).
- *Needs first:* S2 or S4 (points), F6 (heat-softening the shaft end), R1 (cord) if fibre is used.
- *Driving need:* stabbing and throwing force; a spear point in the hand is a short knife.
- *Payoff:* a point takes up to about 20 minutes to make, but its binding takes several hours; bindings loosen with use and faster in damp, so tools were re-sharpened and re-hafted ([Hafting](https://en.wikipedia.org/wiki/Hafting)).
- *Opens up:* T1, S11, H5, hafted adzes for B3.
- *Difficulty:* medium. The idea is simple, the time cost is not.
- *Earliest:* about 500 ka, Kathu Pan 1, South Africa (stone points that look like spear tips); wide use of hafted stone tools by Homo heidelbergensis before 125 ka ([Hafting](https://en.wikipedia.org/wiki/Hafting)).

**H2. Birch tar (dry-distilled bark adhesive)** *** BIG JUMP: F2 + birch + controlled heat ***  [SEED? Neanderthal evidence]
- *Materials in:* birch bark; a fire; a flat stone or pit to trap the vapours under low oxygen. The 2019 study found tar can also be made by burning bark under an overhanging rock surface in the open, a simpler and more discoverable route; the Königsaue, Germany, method was underground and technically harder ([Birch bark tar](https://en.wikipedia.org/wiki/Birch_bark_tar)).
- *Needs first:* F2, access to birch (a regional gate: northern forests).
- *Driving need:* glue that holds a stone point to a shaft better than a bare wrap.
- *Payoff:* lab work found tar forms only in a narrow window, at about 350 and 400 degrees C. Nothing usable formed at 300, 450 or 500 degrees C. The best lab yield was about 0.27 g from 1 g of bark (350 degrees C, 90 min), and tar formed in as little as 15 minutes of heating, excluding building the apparatus ([Koch and Schmidt 2021 summary](https://link.springer.com/article/10.1007/s12520-021-01352-x)). Later uses include waterproofing, mending pottery, disinfectant and medicine ([Birch bark tar](https://en.wikipedia.org/wiki/Birch_bark_tar)).
- *Opens up:* H5, H6, M3, stronger bows and spears (T1, T4).
- *Difficulty:* hard. Narrow heat window, though the easy open-air variant lowers the bar.
- *Earliest:* **DEBATED in detail.** The Neanderthal page says Neanderthals may have made it about 200 ka by an underground apparatus; Campitello, Italy, has two small stone tools with a tar backing ([Birch bark tar](https://en.wikipedia.org/wiki/Birch_bark_tar); [Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). The oldest evidence among modern humans is about 20 ka.

**H3. Compound glue (plant gum or bitumen mixed with ochre)** *** BIG JUMP: F2 + O1 (ochre) + gum or bitumen ***
- *Materials in:* a plant gum (Sibudu) or bitumen (Le Moustier), red ochre or goethite, a fire.
- *Needs first:* F2, O1, H1.
- *Driving need:* a glue that stays workable and tough, not brittle, under impact.
- *Payoff:* at Sibudu Cave, South Africa, stone points were set with gum and red ochre by about 71 ka; making it needed controlled heating and reducing acidity ([Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave)). At Le Moustier, France, Neanderthal-linked tools were fixed with an adhesive of about 55% ground goethite ochre and 45% cooked bitumen, 60-35 ka ([Ochre](https://en.wikipedia.org/wiki/Ochre)).
- *Opens up:* T4 (bow), T3 (spear-thrower darts), H6.
- *Difficulty:* hard. It needs a recipe and heat control.
- *Earliest:* about 71 ka (Sibudu) and 60-35 ka (Le Moustier).

**H4. Conifer pitch and resin**
- *Materials in:* pine or fir resin, charcoal, heat.
- *Needs first:* F2.
- *Driving need:* sealing hafts and seams.
- *Payoff:* pine pitch sealed a sinew-and-rawhide haft in the best-performing adze in a modern replication, and pine tar mixed with hot wood ash was the final sealant on that experimental dugout ([PA experiment](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/)). Balsam fir pitch sealed bark canoes ([Bark canoe](https://en.wikipedia.org/wiki/Bark_canoe)).
- *Opens up:* H6, B3, B5.
- *Difficulty:* easy to medium.
- *Earliest:* resin traces on small unretouched tools at Border Cave, South Africa, 44-42 ka, possibly Podocarpaceae resin ([Border Cave](https://en.wikipedia.org/wiki/Border_Cave)). The earliest worldwide date for conifer pitch was not confirmed.

**H5. Slotted composite haft (stone inserts in a grooved handle)**
- *Materials in:* microliths (S7), grooved bone, antler or wood, glue (H2/H3/H4).
- *Needs first:* S7, H2 or H3.
- *Driving need:* sharp edges that can be replaced one chip at a time.
- *Payoff:* worn microliths could be swapped without remaking the haft ([Microlith](https://en.wikipedia.org/wiki/Microlith)).
- *Opens up:* sickles (A1), harpoons (Fi2), light arrows (T4).
- *Difficulty:* medium.
- *Earliest:* Loshult arrows, Sweden, about 8000 BCE; the Natufian geometric microlith tradition a little over 11 ka ([Microlith](https://en.wikipedia.org/wiki/Microlith)). Barbed antler points are from Star Carr, England (see Fi2).

**H6. Tar and bitumen sealing (boats, pots, teeth)**
- *Materials in:* birch tar, pine tar or natural bitumen seeps.
- *Needs first:* H2 or H4 (or bitumen seeps), plus whatever is being sealed (R4, B3, V6).
- *Driving need:* keep water out of boats, baskets and pots; fill cavities.
- *Payoff:* the oldest known reed-boat remains, at site H3 in Kuwait, are of reeds and tar and about 7,000 years old ([Reed boat](https://en.wikipedia.org/wiki/Reed_boat)). The earliest drilled and filled tooth, about 13 ka in Italy, was filled with bitumen, hair and plant fibre ([Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine)).
- *Opens up:* seagoing reed boats (B6), watertight containers (V5).
- *Difficulty:* medium.
- *Earliest:* 60-35 ka for bitumen as glue (Le Moustier); about 13 ka for bitumen filling; about 7 ka for tarred reed boats.

---

## 4. WOOD, BONE AND ANTLER CHAIN (W)

```
W1 Pointed wooden spear                              [SEED]
 '-- W2 Digging stick (tuber digging, planting, pits)
W3 Bone and antler tools (awls, points, billets)
 |-- W4 Soft hammers and retouchers (feeds S3)
 |-- W5 Barbed antler and bone points, harpoons
 |-- C7 Eyed needle (see C-chain)
 '-- W6 Shaft straightener (grooved stone, for arrow and spear shafts)
W7 Heavy woodworking and carpentry (needs S11)
```

**W1. Pointed wooden spear (thrusting and throwing)** [SEED]
- *Materials in:* a straight young tree (spruce, pine); a stone blade to debark and sharpen.
- *Needs first:* S1 or S2 (cutting edge).
- *Driving need:* kill large prey at a distance beyond arm reach.
- *Payoff:* the Schöningen spears, Germany, are 1.84-2.53 m long, 29-47 mm thick, double-pointed, with the thickest part in the front third like a modern javelin and the hard base wood used for the tip. Replica throws reached 15-20 m. They lay among over 12,000 animal bones, mostly extinct horse ([Schöningen spears](https://en.wikipedia.org/wiki/Sch%C3%B6ningen_spears)). Later work suggests many small hunts rather than one mass kill.
- *Opens up:* T1, F6, W2.
- *Difficulty:* easy to medium. Tree choice and balance matter.
- *Earliest:* originally put at 400-380 ka; thermoluminescence of heated flints gave 337-300 ka; a 2025 study suggests about 200 ka and Neanderthal makers (**DEBATED**) ([Schöningen spears](https://en.wikipedia.org/wiki/Sch%C3%B6ningen_spears)).

**W2. Digging stick**
- *Materials in:* a stout hardwood stick, pointed with a blade and fire (F6).
- *Needs first:* S1, F6.
- *Driving need:* tubers, roots, burrowing animals; later planting holes and drainage ditches.
- *Payoff:* wooden digging sticks and a grindstone were recovered from the drainage channels at Kuk Swamp, New Guinea ([Kuk Swamp](https://en.wikipedia.org/wiki/Kuk_Swamp)).
- *Opens up:* A2, A9, hot-rock pits (F10), wells.
- *Difficulty:* easy.
- *Earliest:* the Kuk finds are about 9,000 years old (that page says 9,000, not 10,000). Wood decays, so older digging sticks are not preserved; the first date is unknown.

**W3. Bone and antler tools (awls, points, billets, lissoirs)**
- *Materials in:* long bones, antler, ivory; abrasive stone to shape them.
- *Needs first:* S1 (to cut), S10 (to grind).
- *Driving need:* pierce hide, retouch stone, make points that stone cannot match for flexibility.
- *Payoff:* arrow and spear points, needles, awls and fish hooks were shaped from long-bone fragments by scraping on an abrasive stone ([Bone tool](https://en.wikipedia.org/wiki/Bone_tool)).
- *Opens up:* W4, W5, C7, Fi3.
- *Difficulty:* easy to medium.
- *Earliest:* the page says the oldest excavated bone tools are in Africa, about 1.5 Ma, and calls this widely accepted. Blombos Cave has 28 bone tools at about 70 ka, including awls and projectile points; Neanderthals in south-west France used bone lissoirs (smoothing tools) about 51 ka ([Bone tool](https://en.wikipedia.org/wiki/Bone_tool)).

**W4. Soft hammers and retouchers (bone or antler)** (see S3 for the stone side).
- *Materials in:* dense bone or antler billets.
- *Needs first:* W3.
- *Driving need:* finer edge control.
- *Payoff:* thinner, better-shaped tools (see S3).
- *Opens up:* S3, S9.
- *Difficulty:* easy.
- *Earliest:* about 480 ka at Boxgrove (see S3).

**W5. Barbed antler and bone points, harpoons**
- *Materials in:* antler, bone, a burin (S6) for grooves, cord for tying.
- *Needs first:* W3, S6.
- *Driving need:* hold a fish or seal once struck.
- *Payoff:* Star Carr, England, produced 195 barbed antler points, over 95% of the British Mesolithic total ([Star Carr](https://en.wikipedia.org/wiki/Star_Carr)).
- *Opens up:* Fi2, sea hunting, B3.
- *Difficulty:* medium.
- *Earliest:* Star Carr, about 9335-8440 BCE ([Star Carr](https://en.wikipedia.org/wiki/Star_Carr)). Advanced harpoons and darts are associated with the Upper Paleolithic generally ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)). The famous Katanda (Congo) bone harpoons at about 90 ka are **DEBATED** and I could not confirm them in this pass.

**W6. Shaft straightener (grooved stone for arrow and spear shafts)**
- *Materials in:* a grooved stone, heat (F6).
- *Needs first:* W1, F6.
- *Driving need:* arrows must fly true; bent shafts miss.
- *Payoff:* Natufian shaft straighteners are read as a sign of archery ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)).
- *Opens up:* T4 refinement.
- *Difficulty:* easy.
- *Earliest:* Natufian, about 15-11.5 ka, Levant (interpretation as archery gear is an inference).

**W7. Heavy woodworking and carpentry** (adze, axe, wedge, split timber)
- *Materials in:* polished axes (S11), wedges, split boards.
- *Needs first:* S11, H1, H4 (resin for handles).
- *Driving need:* shore platforms, houses, boats, bridges.
- *Payoff:* Star Carr's wooden platform of split aspen and willow timbers, and a house about 3.5 m wide with up to 18 posts, may be the earliest known carpentry in Europe ([Star Carr](https://en.wikipedia.org/wiki/Star_Carr)).
- *Opens up:* Sh12, B3, long-houses (Sh9).
- *Difficulty:* medium.
- *Earliest:* Star Carr, about 9335-8440 BCE.

---

## 5. HUNTING CHAIN (T)

```
T1 Thrown spear + group ambush                       [SEED]
 |-- T2 Throwing stick (non-returning boomerang)
 |-- T3 Spear-thrower (atlatl)
 |-- T4 Bow and arrow   *** BIG JUMP: H1/H3 + R1 + S9 + wood spring ***
 |    '-- T5 Dart / arrow poison
 |-- T6 Snares, deadfalls, pits (needs R1)
 |-- T7 Mass drives: kites, jumps, corrals (needs many people)
 '-- T8 Dogs as hunting partners
```

**T1. Thrown spear and group ambush** [SEED]
- *Materials in:* W1, hafted stone points (H1), several hunters.
- *Needs first:* W1.
- *Driving need:* hunger and winter stores.
- *Payoff:* at Lazaret, France, about two dozen red deer and other animals may have been hunted in one autumn, possibly to cure and store meat before winter ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Schöningen's record suggests humans reached carcasses first and carnivores scavenged afterward ([Schöningen spears](https://en.wikipedia.org/wiki/Sch%C3%B6ningen_spears)).
- *Opens up:* T3, T7, P15 (curing).
- *Difficulty:* medium.
- *Earliest:* 400-200 ka (see W1).

**T2. Throwing stick (non-returning boomerang)**
- *Materials in:* a curved hardwood stick or a curved tusk piece.
- *Needs first:* W1-level woodworking.
- *Driving need:* birds and small game, where a spear is too slow.
- *Payoff:* hunting types fly about 40-90 m; early hunting boomerangs were mostly non-returning, and the classic returning kind was never used in warfare ([Boomerang](https://en.wikipedia.org/wiki/Boomerang)).
- *Opens up:* small-game hunting in open ground.
- *Difficulty:* easy.
- *Earliest:* Oblazowa Cave, Poland, a mammoth-tusk boomerang-like weapon put at about 40 ka on that page (other sources say about 30 ka, so treat as **DEBATED**); Wyrie Swamp, South Australia, wooden boomerang about 10,000 BCE (the page's own date wording is inconsistent) ([Boomerang](https://en.wikipedia.org/wiki/Boomerang)).

**T3. Spear-thrower (atlatl)**
- *Materials in:* a hooked stick or antler lever, light darts, optional stone weight.
- *Needs first:* T1, H1, W6 (for matched darts).
- *Driving need:* reach and impact against thick-skinned or wary prey.
- *Payoff:* thrown darts can travel over 100 m, though accuracy is best at 20 m or less; replica exit speeds 72-108 km/h; momentum 1.8-2.7 kg-m/s compared with 1.5 kg-m/s for a Catawba bow arrow; women and children could take part because it relies on skill rather than muscle ([Spear-thrower](https://en.wikipedia.org/wiki/Spear-thrower)).
- *Opens up:* big-game hunting, T4 as an alternative path.
- *Difficulty:* medium.
- *Earliest:* the oldest known example is a 17,500-year-old Solutrean reindeer-antler atlatl from Combe Saunière, France; most stratified European finds are Magdalenian. **DEBATED:** "atlatl elbow" in Mungo Man (about 42 ka, Australia) suggests earlier use ([Spear-thrower](https://en.wikipedia.org/wiki/Spear-thrower)).

**T4. Bow and arrow** *** BIG JUMP: bound/glued points (H1, H3) + cord (R1) + notched points (S9) + springy wood (W, F6) ***
- *Materials in:* a flexible stave (self bow; elm at Holmegaard), string (sinew, rawhide, plant fibre), arrow shafts straightened (W6), stone or bone points, glue (H3), optionally feathers (not confirmed in sources read).
- *Needs first:* H1, H3, R1, S9 (notched points), W6, F6.
- *Driving need:* kill from hiding, from a distance, from a small body (children, women), and with less stone.
- *Payoff:* a bow stores most of its energy in the device, not the projectile, so shafts can be smaller and flint knapping more forgiving ([Spear-thrower](https://en.wikipedia.org/wiki/Spear-thrower)). Microlith arrows need only 1-2 chips each ([Microlith](https://en.wikipedia.org/wiki/Microlith)).
- *Opens up:* T5, bird and small-game hunting, warfare, composite bows (Era 2).
- *Difficulty:* hard (five prerequisites).
- *Earliest:* **DEBATED.** Sibudu Cave, South Africa, likely arrowheads 72-60 ka, bow use linked to about 64 ka; Mandrin Cave, France, small points about 54 ka with use damage; Fa-Hien Lena Cave, Sri Lanka, probable bone arrow points about 48 ka (small prey such as monkeys); European fragments at Mannheim-Vogelstang 18-17.5 ka (possible), Stellmoor about 11 ka (the bow fragments were destroyed in WWII before carbon dating, so the age rests on association); oldest surviving one-piece elm bows at Holmegaard, Denmark, about 9000-8000 BCE (the page is inconsistent) ([Bow and arrow](https://en.wikipedia.org/wiki/Bow_and_arrow); [Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave)).

**T5. Dart and arrow poison**
- *Materials in:* a toxic plant (castor-related compound at Border Cave), a stick or applicator.
- *Needs first:* T4 or T3, plant knowledge (M2).
- *Driving need:* small projectiles do not kill fast enough.
- *Payoff:* a notched stick at Border Cave carries ricinoleic acid residues; d'Errico and colleagues read it as a poison applicator ([Border Cave](https://en.wikipedia.org/wiki/Border_Cave)). The page does not mention arrows.
- *Opens up:* hunting large game with small points.
- *Difficulty:* medium. Knowing which plant is lethal is the barrier.
- *Earliest:* about 44-42 ka, Border Cave (interpretation **DEBATED**).

**T6. Snares, deadfalls and pitfalls**
- *Materials in:* cordage (R1) or flexible withes, a propped heavy log or stone, a pit.
- *Needs first:* R1 for snares; W-chain wood for triggers.
- *Driving need:* meat without active hunting, and protecting scarce hunters' time.
- *Payoff:* snares are among the simplest and cheapest traps; deadfalls use a propped weight released by a baited trigger; pitfalls are deep pits that usually do not injure the catch ([Trapping](https://en.wikipedia.org/wiki/Trapping)). Modern snare lines catch many non-target animals (17-69% in the studies cited), and traps need to be checked at least every 24 hours by current rules.
- *Opens up:* fur and pelt production, regular small-game protein, T7.
- *Difficulty:* medium. Cheap to build but needs animal-behaviour knowledge.
- *Earliest:* the page notes the Cucuteni-Trypillia culture (Romania and Ukraine, 5500-2750 BCE) used traps, and some trap types changed little since the Stone Age. Cordage and wood do not survive well, so the first date is unknown.

**T7. Mass drives: desert kites, buffalo jumps, corrals**
- *Materials in:* stone walls or cairn lines, brush, a cliff or pit, many people, optionally fire (F8) and dogs (T8).
- *Needs first:* T1, a large local group, detailed knowledge of herd movement.
- *Driving need:* meat in bulk when herds migrate in predictable seasons.
- *Payoff:* desert kites (two converging low walls feeding a pen) numbered more than 6,000 in Asia and the Middle East; walls mostly under 1 m, median enclosure about 10,000 square metres; early Holocene kites were the most complex human-made structures of their time. Animals tend not to cross low walls ([Desert kite](https://en.wikipedia.org/wiki/Desert_kite)). Head-Smashed-In Buffalo Jump, Alberta, was used for about 5,500 years: hundreds of cairns marked drive lanes, runners guided herds over a drop of about 10 m, and hunters disguised themselves as coyotes and wolves ([Head-Smashed-In](https://en.wikipedia.org/wiki/Head-Smashed-In_Buffalo_Jump)).
- *Opens up:* big food surpluses (P15, P8 pemmican-type products), planning roles, trade.
- *Difficulty:* hard. It needs coordination of dozens of people and years of herd knowledge.
- *Earliest:* kites **DEBATED**: dated examples span the Holocene; most are early to mid Holocene; a minority view says some were for herding. Buffalo jump about 5,500-6,000 years (the page gives both figures).

**T8. Dogs as hunting and guarding partners**
- *Materials in:* tamed wolves, scraps from camp.
- *Needs first:* F2, regular camp life, scraps.
- *Driving need:* help finding and holding prey, warning of predators.
- *Payoff:* early proto-dogs may have scavenged at kill sites, helped catch prey or defended people from big predators. Dogs were the only animal domesticated by mobile hunter-gatherers (prior doc).
- *Opens up:* T7, hauling by dog (C12), herding later.
- *Difficulty:* medium. It is a slow co-evolution rather than an invention.
- *Earliest:* **DEBATED.** Erralla, Spain, about 17,400-17,100 years ago is the most widely accepted; the Goyet dog, Belgium (about 36 ka) and Razboinichya Cave (about 33 ka) are disputed; Bonn-Oberkassel, Germany, about 14,000-14,500 years ago is the oldest dog-human co-burial; genetic divergence estimates range from 11,000-16,000 up to 36,900-41,500 years ago ([Domestication of the dog](https://en.wikipedia.org/wiki/Domestication_of_the_dog)). One Natufian burial, Ain Mallaha, paired an elderly person with a 4-5-month-old puppy about 12,000 BCE ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)). A different list gives dog domestication at 13,000 BCE in China ([List of domesticated animals](https://en.wikipedia.org/wiki/List_of_domesticated_animals)).

---

## 6. FISHING CHAIN (Fi)

```
Fi1 Shore and shallow fishing, shellfish gathering
 |-- Fi2 Fish spear / leister / harpoon (needs W5)
 |-- Fi3 Gorge -> hook (needs W3, R1)
 |-- Fi4 Nets with sinkers and floats (needs R3 netting)
 |-- Fi5 Weirs and fish traps (needs wood or stone, many people)
 |    '-- Fi6 Managed eel aquaculture (channels + traps)
 '-- Fi7 Offshore fishing (needs B-chain)
```

**Fi1. Shore fishing and shellfish gathering**
- *Materials in:* hands, sticks, sharp shells; shallow water, tidal flats.
- *Needs first:* none.
- *Driving need:* hunger, the reliable year-round protein at the coast.
- *Payoff:* fish and shellfish are steady; middens at Jomon coastal villages show the scale ([Jōmon](https://en.wikipedia.org/wiki/J%C5%8Dmon_period)).
- *Opens up:* Fi2-Fi5.
- *Difficulty:* easy.
- *Earliest:* artefacts about 125 ka at Buya, Eritrea, are described as the first evidence of human fishing; Blombos Cave also shows fishing ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)).

**Fi2. Fish spear, leister, harpoon**
- *Materials in:* barbed points of bone or antler (W5), hafted shafts, optional line.
- *Needs first:* W5, H1.
- *Driving need:* spearing larger fish and sea mammals without a net.
- *Payoff:* barbed antler points at Star Carr suggest a lake-shore fishing and hunting toolkit ([Star Carr](https://en.wikipedia.org/wiki/Star_Carr)).
- *Opens up:* sea mammal hunting, Fi7.
- *Difficulty:* medium.
- *Earliest:* Katanda bone harpoons (**DEBATED, unconfirmed here**); Star Carr about 9335-8440 BCE.

**Fi3. Gorge, then fish hook**
- *Materials in:* a double-pointed stick tied at the centre (gorge); shell, bone, wood hooks; cord (R1).
- *Needs first:* W3, R1.
- *Driving need:* take fish without nets or fast spears.
- *Payoff:* a gorge lodges across the fish's throat after swallowing; a hook needs a single barb to hold. Early hooks were barbless; many hooks combined several materials ([Fish hook](https://en.wikipedia.org/wiki/Fish_hook)).
- *Opens up:* line fishing from boats and rocks, Fi7.
- *Difficulty:* medium.
- *Earliest:* shell hooks about 22,400-22,800 years ago, Sakitari Cave, Okinawa; Jerimalai, East Timor, about 23,000-16,000; New Ireland about 20,000-18,000; Americas about 11,000 (Cedros Island, Mexico) ([Fish hook](https://en.wikipedia.org/wiki/Fish_hook)).

**Fi4. Nets with sinkers and floats**
- *Materials in:* plant fibres or willow (R3), stone or clay sinkers, bark or wood floats.
- *Needs first:* R1, R3.
- *Driving need:* take whole shoals at once.
- *Payoff:* mass catches with one cast or set; birch bark served as floats in Scandinavia and Russia ([Fishing net](https://en.wikipedia.org/wiki/Fishing_net)).
- *Opens up:* heavy fishing, fish drying and storage (P15), Fi7.
- *Difficulty:* medium. Netting is a new skill built on cordage.
- *Earliest:* net sinkers from Korea about 27,000 BCE (the page calls them the oldest fishing implements); the Antrea net, Finland, willow, about 8300 BCE ([Fishing net](https://en.wikipedia.org/wiki/Fishing_net)).

**Fi5. Weirs and fish traps**
- *Materials in:* stakes, wattle, stone walls, reed cones, wicker baskets.
- *Needs first:* W7 or stone-moving group, R4 for baskets.
- *Driving need:* catch runs of fish (tidal, seasonal) without constant labour.
- *Payoff:* a low-effort catch that works while people do other things; they were continually rebuilt in the same places, which makes their age hard to pin down ([Fish weir](https://en.wikipedia.org/wiki/Fish_weir)).
- *Opens up:* Fi6, storage economies, claims over fishing sites (disputes among river users noted).
- *Difficulty:* medium.
- *Earliest:* Ireland about 8,000 years ago; Chiloé Island about 6,000; Boston, USA, 5,200-3,700; Austronesian tidal stone weirs about 3000-1500 BCE; **DEBATED:** a possible 14,000-year-old weir off Haida Gwaii, and a possible Acheulean-era stone line in Kenya ([Fish weir](https://en.wikipedia.org/wiki/Fish_weir)).

**Fi6. Managed eel aquaculture (channels and traps)**
- *Materials in:* stone for weirs and dams, volcanic channel landscapes.
- *Needs first:* Fi5, group labour.
- *Driving need:* a dense eel supply for a semi-sedentary people.
- *Payoff:* at Lake Condah, Victoria, channels up to 3 km long fed traps; people lived in semi-permanent stone and bark huts during the eel season ([Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia)). One system has been carbon-dated to about 6,600 years ([Budj Bim](https://en.wikipedia.org/wiki/Budj_Bim)).
- *Opens up:* settled hunter-gatherer villages.
- *Difficulty:* hard (communal engineering).
- *Earliest:* about 6,600-6,500 years ago, south-east Australia.

**Fi7. Offshore and deep-water fishing**
- *Materials in:* boat or raft (B-chain), hooks and lines or nets.
- *Needs first:* Fi3 or Fi4, B1 or B3.
- *Driving need:* tuna and other pelagic fish.
- *Payoff:* a rich protein source beyond the shore.
- *Opens up:* seagoing, island colonisation (B1).
- *Difficulty:* hard (boats and navigation).
- *Earliest:* Jerimalai, East Timor, about 42 ka, "the oldest evidence of fishing far from the shore", including tuna ([Jerimalai](https://en.wikipedia.org/wiki/Jerimalai)); Kilu Cave, Solomon Islands (pelagic fish) ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)); tuna was a major food at Franchthi Cave, Greece, about 7,900-7,500 BCE ([Franchthi Cave](https://en.wikipedia.org/wiki/Franchthi_Cave)).

---

## 7. HIDES AND CLOTHING CHAIN (C)

```
C1 Hide fleshing, scraping, drying                    [SEED]
 |-- C2 Brain tanning (soft, washable leather)
 |    '-- C3 Smoke tanning (keeps leather soft after wetting)
 |-- C4 Bark / vegetable tanning (rot-proof, waterproofing)
 |-- C5 Ochre and fat dressing
 '-- C6 Wearing hides as body covering
      '-- C7 Eyed needle + sewing  *** BIG JUMP: W3 + S6 + R1 + C1 ***
           |-- C8 Tailored, layered cold-climate clothing
           |    '-- C9 Footwear
           |-- C10 Snowshoes   (needs bent wood, rawhide webbing)
           |-- C11 Skis
           '-- C12 Sleds, travois, dog haulage   (needs T8)
```

**C1. Hide fleshing, scraping and drying** [SEED]
- *Materials in:* a fresh hide, scrapers (S1/S4) or bone fleshers, a frame or pegs.
- *Needs first:* S1.
- *Driving need:* a raw hide rots or goes stiff as rawhide; meat animals leave hides every time.
- *Payoff:* a modern process runs: flesh (about 1 hour), dry on a frame (hours to days), scrape (about 2 hours) ([Outdoor Life](https://www.outdoorlife.com/blogs/survivalist/2011/11/survival-skills-brain-tanning-hides/)). Stretching a hide on a frame dries it in about 48 hours ([Métis Museum](https://www.metismuseum.ca/media/document.php/149159.Hide%20Tanning.pdf)). These are modern-tool times, so treat them as order-of-magnitude.
- *Opens up:* C2-C5, C6, rawhide webbing and lacing (C10), skin boats (B4).
- *Difficulty:* easy.
- *Earliest:* the tanning page cites leather-working tools at Hoxne, England, about 400 ka ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))); this is a one-line claim and I could not check it independently. Hide scrapers in Neanderthal sites may have made blanket- or poncho-like wraps, but there is no evidence of fitted clothing from them ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)).

**C2. Brain tanning (soft, washable hide)**
- *Materials in:* a scraped hide, an animal brain (or egg yolks, as a modern substitute), warm water, a frame.
- *Needs first:* C1.
- *Driving need:* a dried hide is stiff and cracks; wearers need it soft.
- *Payoff:* one deer brain per deer hide, mashed in about a gallon of hot water; brain soak 2-8 hours; stretch dry 3-9 hours ([Outdoor Life](https://www.outdoorlife.com/blogs/survivalist/2011/11/survival-skills-brain-tanning-hides/)).
- *Opens up:* C3, C6, C8.
- *Difficulty:* medium. It is a long sequence with no shortcut.
- *Earliest:* not dated in the sources I read. Brain use is an ethnographic technique, and I found no archaeological date. Gap.

**C3. Smoke tanning**
- *Materials in:* a tanned hide, smouldering punky wood or similar, a closed tent or pit.
- *Needs first:* C2 (usually), F2.
- *Driving need:* a brain-tanned hide that is wetted goes stiff again.
- *Payoff:* smoking deposits chemicals, including formaldehyde, that bind into the fibres, gives some water and microbe resistance, and keeps a hide soft after it gets wet. Modern practice takes about 1 hour ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather)); [Outdoor Life](https://www.outdoorlife.com/blogs/survivalist/2011/11/survival-skills-brain-tanning-hides/)).
- *Opens up:* waterproof-ish winter clothing (C8), tent covers (Sh7).
- *Difficulty:* easy once C2 is known.
- *Earliest:* no archaeological date in sources read.

**C4. Bark (vegetable) tanning**
- *Materials in:* tannin-rich bark or leaves (oak and others), water, a vat or pit, hides.
- *Needs first:* C1, a vessel (V-chain) or a large pit.
- *Driving need:* leather that does not rot when wet, for shoes, boat covers, ropes, nets, bags.
- *Payoff:* tannins bind collagen, cut water solubility, and resist bacteria; ancient tanning soaked hides for several weeks in increasingly strong baths; bark-tanned materials included boats, fishing vessels, ropes, nets and sails ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).
- *Opens up:* durable footwear (C9), skin boats (B4), shoes and straps.
- *Difficulty:* medium. It is slow, and needs a tannin source plus containers.
- *Earliest:* tanning at Mehrgarh, Pakistan, 7000-3300 BCE; vegetable-oil-tanned leather shoes at Areni-1 cave, Armenia, about 5,500 years old ([Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).

**C5. Ochre and fat dressing of skins**
- *Materials in:* red ochre (O1), fat or oil.
- *Needs first:* C1, O1.
- *Driving need:* preserve skins and protect skin from sun.
- *Payoff:* Aboriginal Australians used ochre to preserve skins and as sunscreen; one source suggests it may have been among the first medicines ([Ochre](https://en.wikipedia.org/wiki/Ochre)).
- *Opens up:* C6, body painting (O1).
- *Difficulty:* easy.
- *Earliest:* ochre use about 300 ka in Africa (see O1); skin preservation is ethnographic.

**C6. Wearing hides as body covering**
- *Materials in:* hides (C1-C5), cord (R1) for ties.
- *Needs first:* C1.
- *Driving need:* cold. Body hair was lost around 1 Ma, so humans went a long time without hair or clothing ([UF news](https://archive.news.ufl.edu/articles/2011/01/uf-study-of-lice-dna-shows-humans-first-wore-clothes-170000-years-ago.html)).
- *Payoff:* the first clothing was probably skins ([Textile](https://en.wikipedia.org/wiki/Textile)). Body lice, which live in clothing, split genetically from head lice about 170 ka (UF, 2011); an earlier study gave about 107 ka.
- *Opens up:* C7, C8, moving into colder places.
- *Difficulty:* easy.
- *Earliest:* **DEBATED.** About 170 ka (lice DNA; the authors state no archaeological confirmation exists); about 107 ka (2003 study); the UF release notes humans began entering colder latitudes about 100 ka, roughly 70,000 years after the clothing date. Ian Gilligan suggests about 180 ka based on ice-age cooling ([UF news](https://archive.news.ufl.edu/articles/2011/01/uf-study-of-lice-dna-shows-humans-first-wore-clothes-170000-years-ago.html)).

**C7. Eyed needle and sewing** *** BIG JUMP: bone working (W3) + drilled eye (S6) + thread (R1/sinew) + prepared hides (C1) ***
- *Materials in:* a bird or mammal long bone, burin or drill (S6), sinew or plant thread.
- *Needs first:* W3, S6, R1 (thread), C1.
- *Driving need:* cold. Wrapped hides leak air; stitched seams and fitted sleeves hold heat.
- *Payoff:* the Denisova Cave needle is about 7 cm long, from a large bird bone, with an eye; smaller needles are in younger layers there ([Archaeology](https://archaeology.org/news/2016/08/23/160823-denisova-cave-needle/)).
- *Opens up:* C8, C9, hide tents (Sh7), skin boats (B4), bags and water skins (V1), sewn bark canoes (B5).
- *Difficulty:* hard. A needle is an exact tool with a drilled eye, and the thread itself needs R1.
- *Earliest:* about 50 ka, Denisova Cave, Siberia (in a layer that held Denisovan remains; maker not named). A bone needle at Sibudu Cave, South Africa, is about 61 ka ([Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave)). Prior doc cites bone awls at 73 ka.

**C8. Tailored, layered cold-climate clothing**
- *Materials in:* several tanned hides (deer, goat, sheep, bear), sinew thread, grass for padding.
- *Needs first:* C2 or C3, C7.
- *Driving need:* life through winter at sub-freezing temperatures.
- *Payoff:* the best-preserved prehistoric kit is Ötzi (about 3300 BCE): a coat and leggings of goat and sheep leather, a sheepskin loincloth, a bearskin cap, a woven grass cape and a belt with pouch ([Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).
- *Opens up:* year-round life in Arctic and alpine zones, snow shelters (Sh6), long winter hunts (T1).
- *Difficulty:* hard (many linked skills).
- *Earliest:* no direct early evidence found. Indirect: needles by 61-50 ka and colonisation of cold regions (UF release: about 100 ka for first colder-latitude moves). Ötzi is a late, complete example.

**C9. Footwear**
- *Materials in:* sagebrush bark, tule, hide, bark cord.
- *Needs first:* R4 (twining) for plant sandals, or C7 for hide shoes.
- *Driving need:* frozen ground, sharp stone, thorns, long walks.
- *Payoff:* Fort Rock-style sandals, Oregon, are twined sagebrush-bark sandals with a flat sole of five rope warps; dozens were found at Fort Rock Cave in 1938 ([University of Oregon](https://pages.uoregon.edu/connolly/FRsandals.htm)). Ötzi's shoes had bearskin soles, deer-hide uppers and bark netting ([Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).
- *Opens up:* long-distance travel and trade (O7), winter walking.
- *Difficulty:* medium.
- *Earliest:* directly dated Fort Rock sandals 10,500-9,200 BP (they lay under volcanic ash from about 7,500 years ago); leather shoe at Areni-1 about 5,500 years ago ([University of Oregon](https://pages.uoregon.edu/connolly/FRsandals.htm); [Tanning](https://en.wikipedia.org/wiki/Tanning_(leather))).

**C10. Snowshoes**
- *Materials in:* a bent hardwood frame (ash), rawhide webbing (C1), thongs.
- *Needs first:* C1, C6, ability to steam or bend wood (F6).
- *Driving need:* moving and hunting in deep snow.
- *Payoff:* they spread the wearer's weight so the wearer travels on top of the snow. North American peoples developed varied shapes: Athapaskan shoes over 7 ft long for breaking trail for dog sleds, Cree hunting shoes nearly 6 ft, Huron tail-heavy for loads ([Snowshoe](https://en.wikipedia.org/wiki/Snowshoe)).
- *Opens up:* winter trapping lines (T6), caribou and moose hunting.
- *Difficulty:* medium.
- *Earliest:* historians believe invented 4,000-6,000 years ago, probably in Central Asia; the oldest surviving snowshoe is from a melting glacier in the Dolomites, 3800-3700 BCE ([Snowshoe](https://en.wikipedia.org/wiki/Snowshoe)).

**C11. Skis**
- *Materials in:* wooden planks, thongs or cords.
- *Needs first:* W7 (shaping long boards), C6.
- *Driving need:* hunt and travel over snow, including to approach seals at breathing holes.
- *Payoff:* early skis were for staying on top of snow when hunting or at war, not for speed or recreation. Seal hunters on the Gulf of Bothnia used skis 3-4 m long ([Ski](https://en.wikipedia.org/wiki/Ski)).
- *Opens up:* winter hunting range.
- *Difficulty:* medium.
- *Earliest:* oldest wooden skis about 6300-5000 BCE in Russia, about 5200 BCE in Sweden, about 3200 BCE in Norway; the page gives no site names ([Ski](https://en.wikipedia.org/wiki/Ski)).

**C12. Sleds, travois and dog haulage**
- *Materials in:* poles, hide or sinew lashings, dogs (T8) or people for power.
- *Needs first:* C1, R1, W7; T8 for dog traction.
- *Driving need:* move meat, firewood, children and gear when camps move.
- *Payoff:* a pre-contact dog travois could pull "not more than 20 to 30 kg"; horses (after Spanish introduction in the 1500s) pulled much heavier loads and enabled larger tipis; First Nations women typically built the travois and managed the dogs ([Travois](https://en.wikipedia.org/wiki/Travois)).
- *Opens up:* seasonal moves on the plains, bulk hauling (Era 2).
- *Difficulty:* easy to medium.
- *Earliest:* the Sled page gives sledges and skids in North America before 10,000 BCE and Sumer by 3200 BCE ([Sled](https://en.wikipedia.org/wiki/Sled)). **DEBATED:** the Travois page cites travois tracks in New Mexico about 22 ka; I did not find a second source and treat that as unconfirmed.

---

## 8. FIBRE CHAIN (R)

```
R1 Twisted cordage                                   [SEED?]
 |-- R2 Fibre impressions, dyed flax (textile precursors)
 |-- R3 Netting (knotted mesh)
 |-- R4 Basketry (bark container -> twined / woven)
 |-- R5 Spinning (spindle + whorl)
 |    '-- R6 Weaving (loom)
 |-- R7 Beaten barkcloth
 '-- R8 Reed and hemp rope
```

**R1. Twisted cordage** [SEED? the oldest piece is credited to Neanderthals]
- *Materials in:* inner bark, nettle, plant fibres, sinew; fingers.
- *Needs first:* none (a bark strip and a twisting action).
- *Driving need:* tie a point to a shaft, make a bag handle, set a snare, close a bundle.
- *Payoff:* the single known Neanderthal-era fragment is a three-ply cord made of inner bark from an evergreen; the article describes it as intentionally twisted. John Shea notes simple cordage is easy but good string and rope take more skill ([NPR](https://www.npr.org/2020/04/10/828400733/the-oldest-string-ever-found-may-have-been-made-by-neanderthals)).
- *Opens up:* H1, T4, T6, R3-R8, C7.
- *Difficulty:* easy for twisting two strands; medium for a reliable three-ply.
- *Earliest:* about 52-41 ka, Abri du Maras, France, found stuck to a stone tool; **DEBATED** on whether Neanderthals or modern humans made it, and Shea suggests cordage may be 500,000 years old ([NPR](https://www.npr.org/2020/04/10/828400733/the-oldest-string-ever-found-may-have-been-made-by-neanderthals)). The previous oldest cord fragment was about 19,000 years old from Israel, and the oldest fibre impressions about 27,000 years old (same source).

**R2. Fibre impressions and dyed flax (textile precursors)**
- *Materials in:* wild flax, other fibres, clay.
- *Needs first:* R1.
- *Driving need:* binding and carrying bundles; maybe decoration.
- *Payoff:* shows twisting was known by the Upper Paleolithic.
- *Opens up:* R3-R6.
- *Difficulty:* medium.
- *Earliest:* fossilised two-ply rope or its impressions at Lascaux, about 15,000 BCE ([Fishing net](https://en.wikipedia.org/wiki/Fishing_net)); dyed flax fibres in a cave in Georgia dated to 34,000 BCE on one passage of the Textile page and about 36,000 years ago on another, so the date is inconsistent (**DEBATED**) ([Textile](https://en.wikipedia.org/wiki/Textile)).

**R3. Netting (knotted mesh)**
- *Materials in:* plant-fibre cord (flax, grasses, spruce root, pawpaw bark, willow), a shuttle or netting gauge (not confirmed in sources read).
- *Needs first:* R1.
- *Driving need:* fishing, bird catching, carrying loads, bags.
- *Payoff:* nets made from grasses, vines, flax and spruce root fibre; Egyptian rope of water-reed fibre by about 4000-3500 BCE; hemp rope in China about 2800 BCE ([Fishing net](https://en.wikipedia.org/wiki/Fishing_net)).
- *Opens up:* Fi4, bark netting for shoes, game nets (not confirmed).
- *Difficulty:* medium.
- *Earliest:* Korean net sinkers about 27,000 BCE (indirect); the Antrea net, Finland, about 8300 BCE ([Fishing net](https://en.wikipedia.org/wiki/Fishing_net)).

**R4. Basketry (bark container to woven and twined baskets)**
- *Materials in:* tree bark, split roots, grasses, reeds, willow.
- *Needs first:* R1 for lashing; knowledge of splitting fibres.
- *Driving need:* carry food, gather seeds, hold water or acorn flour; make shoes, mats, traps and fish traps.
- *Payoff:* sequence as the Basket page tells it: bark containers (crumbled after a few uses) first, then bark or plant strips woven to reinforce them, then fully woven baskets, then baskets tight enough to hold water (the last step is uncited) ([Basket](https://en.wikipedia.org/wiki/Basket)). Ötzi carried two birch-bark baskets ([Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).
- *Opens up:* V5, Fi5, C9, T6, P4 (hot-stone cooking in baskets).
- *Difficulty:* medium.
- *Earliest:* twined baskets in Oasisamerica about 7000 BCE; interwoven baskets common by about 3000 BCE; Middle East mats around 8000 BCE (that page flags this as uncited). Survival depends on soil, so true origins are older.

**R5. Spinning (spindle and whorl)**
- *Materials in:* flax or wool fibre, a stick spindle, a weighted whorl (a stone or clay disc).
- *Needs first:* R1, S10 (drilling/grinding the whorl).
- *Driving need:* long, even, strong yarn for weaving.
- *Payoff:* the whorl improves the thickness and twist of thread ([Textile](https://en.wikipedia.org/wiki/Textile)). At Butser Ancient Farm, spinning dominates cloth-making time, about 4.8 m of thread per hour (prior doc).
- *Opens up:* R6.
- *Difficulty:* medium.
- *Earliest:* perforated pebbles at Nahal Ein Gev II, Israel, about 12,000 years old, are believed to be the oldest whorls ([Spindle whorl](https://en.wikipedia.org/wiki/Spindle_whorl)). Textiles seldom survive, so evidence is mostly tools.

**R6. Weaving (loom)**
- *Materials in:* spun thread, warp weights, a frame, a stable place to work.
- *Needs first:* R5, R4.
- *Driving need:* cloth for warmth in places where hides are scarce, sails, sacks.
- *Payoff:* cloth is extremely labour-hungry: about 500-600 person-hours for one cloth on a warp-weighted loom with six spinners and a weaver (prior doc).
- *Opens up:* sails and large tents (Era 2); a specialist trade (spinner, weaver).
- *Difficulty:* hard.
- *Earliest:* the Textile page dates early looms to 5000 BCE. Loom weights and net weights were among the first uses of the earliest pottery (see V6).

**R7. Beaten barkcloth**
- *Materials in:* inner bark (paper mulberry and others), a stone beater, water.
- *Needs first:* S10 (beater), water.
- *Driving need:* clothing and bedding in warm, wet places where hides rot.
- *Payoff:* a soft cloth made without spinning or weaving.
- *Opens up:* Pacific cloth economies.
- *Difficulty:* medium.
- *Earliest:* the oldest barkcloth beater is at Dingmo, Guangxi, China, about 7,900 BP ([Domesticated plants and animals of Austronesia](https://en.wikipedia.org/wiki/Domesticated_plants_and_animals_of_Austronesia)).

**R8. Reed and hemp rope**
- *Materials in:* water reeds, hemp.
- *Needs first:* R1.
- *Driving need:* boats, hauling, big nets.
- *Payoff:* heavy rope.
- *Opens up:* big nets, reed boats, hauling stone (Era 2).
- *Difficulty:* medium.
- *Earliest:* Egyptian water-reed rope about 4000-3500 BCE; hemp rope in China about 2800 BCE ([Fishing net](https://en.wikipedia.org/wiki/Fishing_net)).

---

## 9. SHELTER CHAIN (Sh)

```
Sh1 Cave / rock-shelter + hearth camp                 [SEED]
 |-- Sh2 Bedding and pest control
 |-- Sh3 Brush hut
 |-- Sh4 Mammoth-bone dwelling (needs mammoth herds)
 |-- Sh5 Pit house (semi-subterranean)
 |    '-- Sh6 Snow house (needs wind-packed snow)
 |-- Sh7 Hide tent and sod house
 |-- Sh8 Mudbrick round house (needs mud, straw)
 |    '-- Sh9 Rectilinear houses, courtyards, longhouses
 |         '-- Sh10 Plaster floors and walls (F11)
 |-- Sh11 Stilt house over wetland
 '-- Sh12 Timber post house + platform
```

**Sh1. Cave or rock shelter with hearth-centred camp** [SEED]
- *Materials in:* a cave or overhang; hearths; wood stores.
- *Needs first:* F2.
- *Driving need:* rain, cold, predators.
- *Payoff:* Neanderthal groups reused caves across seasons and generations (some sites for more than a century), with zones for knapping, butchery, hearth and wood storage ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Fire was also used to clear caves before moving in ([Control of fire](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans)).
- *Opens up:* Sh2-Sh5.
- *Difficulty:* easy.
- *Earliest:* long before 200 ka.

**Sh2. Bedding and pest control**
- *Materials in:* sedges, grass, insect-repelling leaves, fire.
- *Needs first:* Sh1, F2.
- *Driving need:* insects, parasites, damp.
- *Payoff:* at Sibudu about 77 ka, occupants laid sedges and topped them with Cape laurel leaves, whose compounds are insecticidal ([Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave)). At Border Cave the oldest grass bedding is 227-179 ka, with regular burning by about 170 ka ([Border Cave](https://en.wikipedia.org/wiki/Border_Cave)).
- *Opens up:* longer stays at one camp, lower disease load.
- *Difficulty:* easy to medium (plant knowledge).
- *Earliest:* 227-179 ka, Border Cave, South Africa.

**Sh3. Brush hut**
- *Materials in:* tree branches, brushwood, grass thatch.
- *Needs first:* Sh1 knowledge, S-chain cutting edges.
- *Driving need:* shelter near a lake or river in open country with no cave.
- *Payoff:* Ohalo II, Israel, had six oval huts of branches and brushwood, 2.7-4.9 m long, with outside hearths, about 23,000 years ago ([Ohalo II](https://en.wikipedia.org/wiki/Ohalo_II)).
- *Opens up:* Sh4, Sh5, base camps near wild grain (P3).
- *Difficulty:* easy.
- *Earliest:* about 23 ka, Sea of Galilee.

**Sh4. Mammoth-bone dwelling**
- *Materials in:* mammoth long bones, flat bones, skulls and tusks; a covering is not described in the sources I read.
- *Needs first:* Sh3, T1 (or scavenging of mammoth remains), R1.
- *Driving need:* cold, treeless steppe after the Last Glacial Maximum, where timber is scarce.
- *Payoff:* the largest structure at Mezhyrich, Ukraine, dates to 18,323-17,839 years ago and may have been used for up to 429 years; 5-7 people likely lived in each shelter, doing knapping, hide work and butchering inside; the authors call them "practical solutions for survival rather than permanent settlements" ([Live Science](https://livescience.com/archaeology/18-000-years-ago-ice-age-humans-built-dwellings-out-of-mammoth-bones-in-ukraine)). Circular or oval, about 3.7-4.3 m across, long bones for walls and flat bones for roofs ([Pit-house](https://en.wikipedia.org/wiki/Pit-house)).
- *Opens up:* Sh5.
- *Difficulty:* hard (gathering and carrying a large number of heavy bones; I found no bone counts).
- *Earliest:* **DEBATED:** the Pit-house page says about 15,000 years ago; the Live Science article reports earlier dates at the site from about 19,000 to 12,000 years ago.

**Sh5. Pit house (semi-subterranean house)**
- *Materials in:* a dug pit, post frame, pole or sod roof, soil insulation.
- *Needs first:* W2 (digging), Sh3.
- *Driving need:* winter cold and wind.
- *Payoff:* soil insulates and a low profile cuts wind, so less heat escapes and less fuel is needed; common in cold seasons and northern latitudes; groups using them relied on stored food and moved seasonally ([Pit-house](https://en.wikipedia.org/wiki/Pit-house)). Sizes range from 2 x 1.5 m to Pacific Northwest houses over 20 m across.
- *Opens up:* Sh6, Sh9, winter villages (P15 stored food).
- *Difficulty:* medium.
- *Earliest:* the page names Mezhyrich as the oldest known pit dwellings; independent cases in Jomon Japan, Yellow River Neolithic, Korea, ancestral Pueblo and Pacific Northwest ([Pit-house](https://en.wikipedia.org/wiki/Pit-house); [Jōmon](https://en.wikipedia.org/wiki/J%C5%8Dmon_period)).

**Sh6. Snow house**
- *Materials in:* wind-packed snow cut into blocks with a saw-like blade or machete-like blade; skin lining optional; a lamp (F7).
- *Needs first:* C8 (clothing to work in), F7 (lamp), Sh5 ideas.
- *Driving need:* shelter on the Arctic ice and treeless tundra in winter.
- *Payoff:* with outside air as cold as -45 degrees C, body heat alone can hold the inside between -7 and 16 degrees C; skin linings raised interiors from about 2 degrees C to 10-20 degrees C in the Central Inuit region. Large ones could house about 20 people ([Igloo](https://en.wikipedia.org/wiki/Igloo)).
- *Opens up:* winter hunting trips on sea ice.
- *Difficulty:* hard. Right snow, block cutting and a catenary dome are all skills.
- *Earliest:* the page has no history section; I found no dated archaeology. Gap.

**Sh7. Hide tent and sod house**
- *Materials in:* poles, hides (C3 smoke-tanned), turf, whalebone or driftwood (treeless coasts).
- *Needs first:* C7, W7.
- *Driving need:* portable shelter for moving camps (tents), or heavy insulated winter houses (sod).
- *Payoff:* "iglu" in Inuit usage covers traditional tents, sod houses and driftwood houses as well as snow houses; other Inuit groups built houses of whalebone and hides, banked with snow ([Igloo](https://en.wikipedia.org/wiki/Igloo)). Tipi poles doubled as travois poles ([Travois](https://en.wikipedia.org/wiki/Travois)).
- *Opens up:* seasonal camp cycles.
- *Difficulty:* medium.
- *Earliest:* not dated in the sources read. Gap.

**Sh8. Mudbrick round house**
- *Materials in:* mud, chopped straw as temper, stone foundations.
- *Needs first:* Sh5, a source of clay mud and straw, permanent site.
- *Driving need:* year-round living at a spring or field.
- *Payoff:* Jericho's early houses were small, round, sun-dried mudbrick dwellings about 5 m across, semi-subterranean on stone foundations with terrazzo floors ([PPNA](https://en.wikipedia.org/wiki/Pre-Pottery_Neolithic_A); [Jericho](https://en.wikipedia.org/wiki/Jericho)). Mudbricks were often mixed with chopped straw or chaff ([Mudbrick](https://en.wikipedia.org/wiki/Mudbrick)).
- *Opens up:* Sh9, walled towns, storage rooms (P17).
- *Difficulty:* medium.
- *Earliest:* **DEBATED / inconsistent.** The Mudbrick page puts Jericho dwellings at about 9000 BCE; the Jericho page places the PPNA tower at about 8300-8000 BCE; well-preserved mudbricks at Tel Tsaf (Jordan Valley) are about 5200 BCE, and the page says this may not be the first use.

**Sh9. Rectilinear houses, courtyards and longhouses**
- *Materials in:* mudbrick on stone, timber posts, plaster.
- *Needs first:* Sh8, W7, S11.
- *Driving need:* larger households, stored grain, extended families.
- *Payoff:* PPNB buildings were rectilinear mudbrick on stone foundations around courtyards ([Jericho](https://en.wikipedia.org/wiki/Jericho)). Çatalhöyük (about 7500-5600 BCE) packed mudbrick houses with no streets, entered through roof holes, with an average of 600-800 residents in the Middle phase ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)). Longhouses came with the first farmers of central and western Europe about 5000 BCE, in groups of six to twelve, each housing an extended family ([Longhouse](https://en.wikipedia.org/wiki/Longhouse)).
- *Opens up:* Sh10, village life, household storage (prior doc).
- *Difficulty:* medium.
- *Earliest:* PPNB Levant, about 8800-7000 BCE (rectilinear forms); Çatalhöyük about 7100 BCE start; central Europe about 5000 BCE.

**Sh10. Plastered floors, walls and platforms**
- *Materials in:* lime (F11) or clay plaster.
- *Needs first:* F11.
- *Driving need:* smooth, cleanable, damp-proof interiors.
- *Payoff:* interior walls and platforms at Çatalhöyük were plastered smooth ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)). Jericho PPNB plastered human skulls with modeled faces, some with shell eyes ([Jericho](https://en.wikipedia.org/wiki/Jericho)).
- *Opens up:* statuary, wall art, the know-how that leads to cement.
- *Difficulty:* hard (see F11).
- *Earliest:* about 12 ka (Nahal Ein Gev II); 'Ain Ghazal statues about 7200 BCE.

**Sh11. Stilt house over wetland**
- *Materials in:* timber posts and platforms.
- *Needs first:* W7, S11.
- *Driving need:* live beside fish, rice and reed marsh without flooding.
- *Payoff:* Kuahuqiao villagers built wooden dwellings on stilts over marshy wetlands ([Kuahuqiao](https://en.wikipedia.org/wiki/Kuahuqiao_site)).
- *Opens up:* wet-rice farming (A5), canoe use (B3).
- *Difficulty:* medium.
- *Earliest:* about 6000 BCE, Zhejiang, China; sea level rise may have flooded it about 7,550 years ago.

**Sh12. Post-built timber house and lake platform**
- *Materials in:* split timbers, posts, birch bark.
- *Needs first:* W7.
- *Driving need:* a stable seasonal base at a lake edge.
- *Payoff:* Star Carr had a house about 3.5 m wide with up to 18 posts; fire was found in association; tightly rolled birch bark pieces were recovered ([Star Carr](https://en.wikipedia.org/wiki/Star_Carr)).
- *Opens up:* timber architecture (Era 2).
- *Difficulty:* medium.
- *Earliest:* about 9335-8440 BCE, North Yorkshire.

---

## 10. FOOD PROCESSING AND PRESERVATION CHAIN (P)

```
P1 Hammer-and-anvil cracking (nuts, bones)
P2 Roasting and parching seeds, nuts, shellfish        (F3)
P3 Grinding wild grain and seeds                       (S10)
 |-- P7 Flatbread / bread baking                       (needs F10 or hot surface)
 |-- P9 Fermentation: beer (DEBATED), porridge brew
 '-- P17 Raised-floor granary (prior doc)
P4 Acorn and tannin leaching                           (needs P1 + water; hot method needs F10/V5)
 '-- P5 Underground nut-storage pits
P6 Stone-boiling in basket, hide or pit                (F10 + V5)
P8 Fat rendering, bone grease, pemmican-type food       *** BIG JUMP: drying + pounding + fat ***
P10 Dairy and cheese                                   (needs A11 herds)
P11 Honey harvesting
P12 Nixtamalization (alkali-soaked maize)              (borderline for era end)
P13 Freeze-dried potatoes (chuño)
P14 Salt production                                    (needs V6 for brine boiling)
P15 Drying, smoking, curing
P16 Cold caching, freezing, burying
```

**P1. Hammer-and-anvil cracking (nuts, bone marrow)**
- *Materials in:* hammerstone, stone anvil, nuts or long bones.
- *Needs first:* S1.
- *Driving need:* get fat and calories out of hard shells and bones.
- *Payoff:* Oldowan battered and pitted stones suggest nut and bone cracking ([Oldowan](https://en.wikipedia.org/wiki/Oldowan)). At Neumark-Nord, Germany (about 125 ka), Neanderthals may have rendered fat from bones to offset protein toxicity ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)).
- *Opens up:* P8, P4.
- *Difficulty:* easy.
- *Earliest:* 2.9-2.6 Ma implied by Oldowan tool use; direct evidence is indirect.

**P2. Roasting and parching nuts, seeds, shellfish**
- *Materials in:* fire, hot ashes or stones, pine cones, nuts, crabs, shellfish.
- *Needs first:* F3.
- *Driving need:* soften shells, make hard foods edible, kill toxins in some seeds.
- *Payoff:* Neanderthals may have roasted pine cones to reach pine nuts (Gorham's Cave, Gibraltar) and roasted brown crabs to soften shells (Figueira Brava, Portugal) ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Natufians gathered wild cereals, legumes, almonds, acorns and pistachios ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)).
- *Opens up:* P3, P7.
- *Difficulty:* easy.
- *Earliest:* the Neanderthal examples are Middle to Late Pleistocene (exact dates not on the page).

**P3. Grinding wild grain and seeds**
- *Materials in:* a grinding slab and handstone (S10), wild barley, wheat, oats and other seed.
- *Needs first:* S10, P2.
- *Driving need:* make hard small seeds into flour that cooks, keeps and feeds many.
- *Payoff:* Ohalo II, about 23 ka, has a 40 cm grindstone with starch from wild barley, wheat and oats, and more than 90,000 seeds from over 100 species ([Ohalo II](https://en.wikipedia.org/wiki/Ohalo_II)). Querns appear at Abu Hureyra, Syria, about 9000 BCE; one source claims 23,000 BCE for a quern at Longwangchan, Shaanxi, China (a single-line claim, treat as unconfirmed) ([Quern-stone](https://en.wikipedia.org/wiki/Quern-stone)). Making flour by hand took "several hours" for wheat, often with two people on a quern.
- *Opens up:* P7, P9, A1, A3, sickles, settled villages.
- *Difficulty:* medium.
- *Earliest:* about 23 ka at Ohalo II; grinding stones for plant food possibly as far back as 30 ka in Europe ([Quern-stone](https://en.wikipedia.org/wiki/Quern-stone)).

**P4. Acorn (tannin) leaching**
- *Materials in:* acorns of an oak species, running or standing water or hot stones, a pounding stone or mortar, a basket or sand basin.
- *Needs first:* P1, water, optionally F10/V5 for the hot method.
- *Driving need:* acorns are abundant but bitter because of tannins; people need a calorie crop that does not need farming.
- *Payoff:* raw acorns are about 387 kcal and 24 g fat per 100 g. Cold leaching takes several days; three to four changes of boiling water remove tannin in under an hour; hot leaching cooks the starch and weakens its binding, so cold is preferred for flour ([Acorn](https://en.wikipedia.org/wiki/Acorn)). Native Californian use involved hammerstones, anvils, milling stones and mortars; acorn soup was cooked with hot stones in a basket.
- *Opens up:* P5, acorn flour, dense settled populations in oak country.
- *Difficulty:* medium. The knowledge that water removes the bitterness is the key step.
- *Earliest:* Jomon Japan used acorns that need tannin processing, and stored nuts in underground pits; Neanderthals in Belgium show dental microwear consistent with acorns among hard foods ([Acorn](https://en.wikipedia.org/wiki/Acorn); [Jōmon](https://en.wikipedia.org/wiki/J%C5%8Dmon_period)). No dated first-leaching site was found. Gap.

**P5. Underground nut-storage pits**
- *Materials in:* a dug pit, lining, nuts or acorns.
- *Needs first:* P4, W2.
- *Driving need:* carry a harvest through winter.
- *Payoff:* nuts and acorns stored in underground pits in eastern Jomon Japan ([Jōmon](https://en.wikipedia.org/wiki/J%C5%8Dmon_period)); the Jomon also tended chestnut and lacquer groves, a practice between hunting-gathering and agriculture.
- *Opens up:* winter villages, population growth, P17.
- *Difficulty:* easy to medium.
- *Earliest:* Jomon period (earliest pottery about 14,500 BCE); exact pit dates not stated.

**P6. Stone-boiling (hot rocks in basket, hide or pit)**
- *Materials in:* water-tight container (watertight basket, hide, pit lined with hide), fire-cracked rocks.
- *Needs first:* F10, R4/V1/V5.
- *Driving need:* cooked liquid food (soups, mush) without fire-proof pots.
- *Payoff:* hot stones in baskets cooked acorn soup in California ([Acorn](https://en.wikipedia.org/wiki/Acorn)). In PPNA Near East houses, heated rocks were used for cooking and left fire-cracked rock in the floors ([PPNA](https://en.wikipedia.org/wiki/Pre-Pottery_Neolithic_A)).
- *Opens up:* soups, bone broth, rendering fat (P8), the demand that pots later met (V6).
- *Difficulty:* medium.
- *Earliest:* earth ovens 29,000 BCE (F10); basket-boiling is an ethnographic case.

**P7. Flatbread and bread baking**
- *Materials in:* flour (P3), water, hot stones, ash or an oven.
- *Needs first:* P3, F10.
- *Driving need:* a portable, storable grain food.
- *Payoff:* bread-like food about 14,400 years old at Shubayqa 1, Jordan, roughly 4,000 years before agriculture ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)). At Çatalhöyük, bread and porridge were made in dome ovens ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)).
- *Opens up:* A3 (valuing grain), village ovens.
- *Difficulty:* medium.
- *Earliest:* 14,400 years ago, Jordan.

**P8. Fat rendering, bone grease and pemmican-type food** *** BIG JUMP: drying/pounding (P15) + rendered fat (P6) ***
- *Materials in:* lean meat dried and pounded; melted fat from tallow or bone grease; optionally dried berries; hide bags.
- *Needs first:* P15, P6, hide bags (C1).
- *Driving need:* food that keeps for months and carries a lot of calories per pound for winter and long trips.
- *Payoff:* pemmican is dried pounded meat mixed with melted fat in about a 1:1 ratio by weight; about 5 lb of fresh meat gives about 1 lb dried ([Pemmican](https://en.wikipedia.org/wiki/Pemmican)). Prior doc covers the fur-trade numbers (41 kg bags, about one bag per bison).
- *Opens up:* winter travel, trade, political control over supply.
- *Difficulty:* medium.
- *Earliest:* the Pemmican page says bone grease production on the Great Plains dates to about AD 1 "and may be older" and that pemmican may have arrived via the Bering Strait 4-6 millennia ago (hypothesis). Coronado's 1541 account of dried minced bison with fat is the first written description. A Neanderthal fat-rendering hint is at Neumark-Nord (see P1).

**P9. Fermentation: beer and porridge ferments**
- *Materials in:* malted or sprouted grain, water, wild yeast, a stone mortar or vessel.
- *Needs first:* P3, a container (V5/V6).
- *Driving need:* feast drinks, safe liquid, food that keeps; possibly accidental spoilage turned into a use.
- *Payoff:* a mild alcohol and a safe, calorie-rich grain drink (general; no numbers found in the sources).
- *Opens up:* ritual feasting and social bonding (A3 and the social-hierarchy topics in prior doc).
- *Difficulty:* easy by accident, medium on purpose.
- *Earliest:* **DEBATED.** Raqefet Cave, Israel, about 13,000 years ago: 2018 residue and use-wear study of three mortars proposed beer brewing; David Eitam (2019) argued the mortars dehusked and ground barley for bread; Liu and colleagues replied (2019). Natufian page says the residue may be from spontaneous fermentation ([Raqefet Cave](https://en.wikipedia.org/wiki/Raqefet_Cave); [Natufian](https://en.wikipedia.org/wiki/Natufian_culture)).

**P10. Dairy: milk and cheese**
- *Materials in:* sheep, goat or cattle milk (A11), perforated strainer pots (V6), animal stomach or other rennet source.
- *Needs first:* A11, V6.
- *Driving need:* get lasting food from the herd without killing it; reduce lactose problems.
- *Payoff:* cheese is far more storable than milk; the Cheese page says it may have been found by accident when milk stored in an animal stomach was curdled by rennet.
- *Opens up:* herding economies, storable calories.
- *Difficulty:* medium.
- *Earliest:* the earliest cheesemaking evidence is strainers coated with milk-fat molecules in Kuyavia, Poland, about 5500 BCE; Dalmatia about 5200 BCE; the earliest proposed date is about 8000 BCE with sheep domestication (speculative) ([Cheese](https://en.wikipedia.org/wiki/Cheese)). Milk residues on pottery at Çatalhöyük's Western Mound show dairy use ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)).

**P11. Honey harvesting**
- *Materials in:* smoke (F2), baskets or containers, bark ladders or climbing aids (not confirmed), wild bee nests.
- *Needs first:* F2.
- *Driving need:* sugar and fat-rich food.
- *Payoff:* a calorie-dense food; honeyguide birds lead African honey hunters to wild nests ([Honey](https://en.wikipedia.org/wiki/Honey)).
- *Opens up:* beeswax (glue, sealing), later beekeeping (the page names ancient Egypt for the first written records).
- *Difficulty:* medium (danger from stings).
- *Earliest:* the Cuevas de la Araña (Valencia, Spain) rock painting of honey collection, at least 8,000 years old; the oldest honey remains are on vessels from a Georgian tomb 4,700-5,500 years old ([Honey](https://en.wikipedia.org/wiki/Honey)).

**P12. Nixtamalization (soaking maize in alkali)**
- *Materials in:* maize, wood ash or lime, water, a pot.
- *Needs first:* A7, V6, F11 knowledge.
- *Driving need:* maize diets cause niacin deficiency; the hull is hard to remove.
- *Payoff:* it loosens hulls and releases niacin, which is otherwise not bioavailable ([Maize](https://en.wikipedia.org/wiki/Maize)).
- *Opens up:* tortilla and masa staples, dense maize farming.
- *Difficulty:* medium (you must connect an alkali soak to disease prevention).
- *Earliest:* by at least 1200-1500 BCE in the Americas. This is after the 5,000 BP cutoff; included as the key follow-on for maize.

**P13. Freeze-dried potatoes (chuño)**
- *Materials in:* bitter potatoes, frost nights, sun, trampling to squeeze water out.
- *Needs first:* A8 (potato), high-altitude cold and sun.
- *Driving need:* a stored staple at altitude; detoxify bitter potatoes.
- *Payoff:* a long-keeping food ([Potato](https://en.wikipedia.org/wiki/Potato)). Raw potatoes contain toxic glycoalkaloids (solanine and chaconine), mainly in green parts.
- *Opens up:* highland empires (Era 2).
- *Difficulty:* medium.
- *Earliest:* the page does not date chuño; potato domestication is put at 7,000-10,000 years ago at Lake Titicaca. Gap.

**P14. Salt production**
- *Materials in:* a salt spring, brine, ceramic evaporating vessels (briquetage), wood fuel.
- *Needs first:* V6 for boiling brine; knowledge of salt springs.
- *Driving need:* salt for the body and for preserving food.
- *Payoff:* salt lets societies store food and move it over long distances ([History of salt](https://en.wikipedia.org/wiki/History_of_salt)). Solnitsata in Bulgaria, called the earliest known town in Europe, grew up around a salt works.
- *Opens up:* P15 salting, long-distance trade routes, towns at salt sources.
- *Difficulty:* medium.
- *Earliest:* about 6000 BCE, Poiana Slatinei, Romania ([History of salt](https://en.wikipedia.org/wiki/History_of_salt)). The "Lake Yuncheng 6000 BCE" figure that I expected was not on the page I read.

**P15. Drying, smoking and curing meat and fish**
- *Materials in:* racks, thin-sliced meat or fish, smoke or sun and wind, optionally salt.
- *Needs first:* F2, C1 (hides to cover), R4/W7 racks.
- *Driving need:* spoilage; a glut after a kill or fish run.
- *Payoff:* drying removes water by sun, air, smoke or wind; smoking adds phenols (syringol, guaiacol, catechol) with antimicrobial effect; salt draws water by osmosis ([Food preservation](https://en.wikipedia.org/wiki/Food_preservation)). Lazaret's autumn deer kill may point to curing meat before winter ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Neanderthals at El Sidrón may have roasted and smoked meat.
- *Opens up:* P8, winter stores, stable base camps, T7 surplus use.
- *Difficulty:* easy to medium.
- *Earliest:* the Food preservation page gives 12,000 BCE for drying in Asian and Middle Eastern peoples, with no site. Smoking, salting: no dated first use found. Gap.

**P16. Cold caching, freezing and burying**
- *Materials in:* a cold pit, permafrost, snow, peat bog, root-cellar-like pit.
- *Needs first:* W2 (digging).
- *Driving need:* hold food through warm months without drying.
- *Payoff:* permafrost acts like a freezer; food was stored underground in cool, dark, dry conditions; bog butter was kept in Irish peat for "centuries" ([Food preservation](https://en.wikipedia.org/wiki/Food_preservation)).
- *Opens up:* year-round meat stores in the far north.
- *Difficulty:* easy.
- *Earliest:* no dated first use found. Gap.

**P17. Raised-floor granaries and household storage** (see prior doc, not repeated).
- Granaries with raised, airy floors date to about 11,500 years ago in the PPNA Near East, and storage later moved into houses and then special rooms by about 9,500 BP ([PPNA](https://en.wikipedia.org/wiki/Pre-Pottery_Neolithic_A)).

---

## 11. CONTAINERS, WATER CARRYING AND POTTERY CHAIN (V)

```
V1 Skin / gut / stomach bags                         (C1, C7)
V2 Ostrich eggshell flasks                           (Africa; needs ostriches)
V3 Folded / sewn bark containers                     (needs bark trees)
V4 Gourd bottles                                     (needs bottle gourd plant)
V5 Watertight basketry and waterproofed containers   (R4 + H4/H6)
V9 Fired clay figurines (knowledge long before use)  (F2 + clay)
V6 Pottery   *** BIG JUMP: clay + sustained fire + container need ***
 |-- V7 Pots as processing tools (boiling, brine, dairy, fermenting)
 '-- V8 Pit kiln / trench kiln  -> Era 2 kilns
```

**V1. Skin, gut and stomach bags**
- *Materials in:* a hide or stomach, cord or stitching (C7), sealant (fat, tar H6).
- *Needs first:* C1, R1.
- *Driving need:* carry water on moves where there is no pot.
- *Payoff:* not measured in sources read; the Cheese page suggests early milk may have been kept in an animal stomach. Skin boats show people could sew skins watertight (B4).
- *Opens up:* P6 boiling variant (hot stones in a skin-lined pit), travel across dry lands.
- *Difficulty:* easy.
- *Earliest:* no direct evidence (organic, perishable). Gap.

**V2. Ostrich eggshell flasks**
- *Materials in:* ostrich eggs (African and some Asian ranges), a drilled hole, stopper.
- *Needs first:* none beyond S1 (to drill with a point).
- *Driving need:* thirst in dry country.
- *Payoff:* each flask held about 1 litre on average; about 270 engraved fragments from roughly 25 containers were found at Diepkloof Rock Shelter, South Africa, with spouts or carrying holes possible ([Diepkloof](https://en.wikipedia.org/wiki/Diepkloof_Rock_Shelter)).
- *Opens up:* desert crossings, symbolic marking of ownership or group (the engravings were read as possible identity signs).
- *Difficulty:* easy.
- *Earliest:* about 60 ka, Diepkloof (Howiesons Poort layers).

**V3. Folded and sewn bark containers**
- *Materials in:* birch bark or other bark, bark or root stitching, tar.
- *Needs first:* a bark source, R1.
- *Driving need:* carrying berries, water, coals.
- *Payoff:* bark containers were the first stage of container-making per the Basket page, but crumbled after a few uses. Ötzi carried two birch-bark baskets ([Basket](https://en.wikipedia.org/wiki/Basket); [Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).
- *Opens up:* V5, B5.
- *Difficulty:* easy.
- *Earliest:* tightly rolled birch bark at Star Carr, about 9335-8440 BCE ([Star Carr](https://en.wikipedia.org/wiki/Star_Carr)); container date not found.

**V4. Gourd bottles**
- *Materials in:* bottle gourd (Lagenaria), dried and hollowed.
- *Needs first:* growing the plant (A8); a cutting tool.
- *Driving need:* carry liquids; floats.
- *Payoff:* dried gourds carry water and store food in West Africa; used as swimming floats in India ([Bottle gourd](https://en.wikipedia.org/wiki/Bottle_gourd)).
- *Opens up:* water carrying where pots break, floats for nets.
- *Difficulty:* easy once the plant is cultivated.
- *Earliest:* domesticated first in Asia, with remains in China and Japan at about 8,000-9,000 BP; Africa more than 4,000 years later; in the Americas more than 8,000 years ago (arrival route **DEBATED**: carried by Paleo-Indians or drifted across the ocean) ([Bottle gourd](https://en.wikipedia.org/wiki/Bottle_gourd)).

**V5. Watertight basketry and waterproofed containers**
- *Materials in:* tightly twined or coiled fibre, tar or pitch (H2/H4/H6).
- *Needs first:* R4, H4 or H6.
- *Driving need:* carry water and hold stone-boiled soup.
- *Payoff:* tightly woven baskets hold water (last stage on the Basket page) and tar can seal them ([Birch bark tar](https://en.wikipedia.org/wiki/Birch_bark_tar)); hot-stone cooking in baskets (P6).
- *Opens up:* P6, P4, water supply without pots.
- *Difficulty:* medium.
- *Earliest:* not dated in sources read.

**V9. Fired clay figurines** (a "knowledge ahead of need" entry)
- *Materials in:* clay, hearth fire.
- *Needs first:* F2.
- *Driving need:* art or ritual, not utility.
- *Payoff:* shows people knew clay hardens in fire 10,000 years or more before pots were common; no pots from that period are known.
- *Opens up:* V6 (once a use for vessels appears).
- *Difficulty:* easy.
- *Earliest:* Venus of Dolní Věstonice, Czech Republic, 29,000-25,000 BCE, called the oldest surviving ceramic figurine ([Pottery](https://en.wikipedia.org/wiki/Pottery)).

**V6. Pottery** *** BIG JUMP: clay knowledge (V9) + sustained fire (F2) + need to boil, carry or store ***
- *Materials in:* clay, temper (sand, grit, crushed shell, crushed pottery, or wild rice at Kuahuqiao), fuel for an open fire or pit.
- *Needs first:* F2, V9 knowledge, a driving use (P6, P14, storage, settled life).
- *Driving need:* cook food that stone-boiling cannot, store seeds and grain safe from damp and pests, carry liquids.
- *Payoff:* bonfire or pit firing reaches about 900 degrees C (earthenware can fire at 600 degrees C); temper stops cracks by letting vapour out and restraining shrinkage; early pots are hand-formed, undecorated and often round-based to avoid cracking; loom weights and net weights were among the most common early uses ([Pottery](https://en.wikipedia.org/wiki/Pottery)).
- *Opens up:* V7, V8, P9, P10, P14, R6, plus pot-based cooking and storage.
- *Difficulty:* medium. Drying and temper are the failure modes.
- *Earliest:* **independent invention in several places.** Xianren Cave, Jiangxi, China, about 20,000-19,000 years ago (2012); Yuchanyan, China, from about 16,000 BCE; Russian Far East (Amur basin) about 14,000 BCE; Jomon Japan (Odai Yamamoto I) as early as 14,500 BCE; Ounjougou, Mali, at least 9,400 BCE; Brazil about 9,500-5,000 years ago; Hassuna, Mesopotamia, 7000-6500 BCE; Yelshanka, Russia, about 6700 BCE ([Pottery](https://en.wikipedia.org/wiki/Pottery)).

**V7. Pots as processing tools (boiling, brine, dairy, fermenting)**
- *Materials in:* cooking pots, perforated strainers, evaporation pans.
- *Needs first:* V6.
- *Driving need:* any of: porridge, brine, curds, brew.
- *Payoff:* early salt pans were ceramic (briquetage) ([History of salt](https://en.wikipedia.org/wiki/History_of_salt)); milk residues on pottery at Çatalhöyük ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)); cheese strainers at Kuyavia ([Cheese](https://en.wikipedia.org/wiki/Cheese)); honey residue on Georgian tomb vessels ([Honey](https://en.wikipedia.org/wiki/Honey)).
- *Opens up:* P9, P10, P14.
- *Difficulty:* medium.
- *Earliest:* see each pot use above (7th to 5th millennium BCE for dairy and salt).

**V8. Pit kiln and trench kiln**
- *Materials in:* a dug pit or trench, fuel covering the pots, earth for insulation.
- *Needs first:* V6, W2.
- *Driving need:* stronger, more evenly fired pots, higher heat.
- *Payoff:* better insulation and control than open fires; stoneware and porcelain later needed purpose-built kilns ([Pottery](https://en.wikipedia.org/wiki/Pottery)).
- *Opens up:* Era 2 kilns, smelting (needs furnace heat plus ore knowledge).
- *Difficulty:* medium.
- *Earliest:* prior doc cites the kiln as a hub from 6000 BCE; the Pottery page gives no date for the first pit kiln.

---

## 12. BOATS CHAIN (B)

```
B1 Rafts / log floats / first sea crossings (inferred)   *** DEBATED ***
 |-- B2 Voyages carrying goods (obsidian from Melos)
B3 Dugout canoe  *** BIG JUMP: S11 adze + F2 burn-out + big log ***
B4 Skin-on-frame boats (kayak, umiak)                    (needs C7, W7)
B5 Bark canoe                                            (needs bark trees, H4, R1)
B6 Tarred reed boat                                      (needs H6, reeds)
```

**B1. Rafts, log floats and the first sea crossings** (inferred, no hulls survive)
- *Materials in:* bamboo or logs lashed with cord (R1); paddles. These are guesses; no boat of this age has been found.
- *Needs first:* R1, S-chain cutting tools.
- *Driving need:* islands visible from the shore, fishing, following game.
- *Payoff:* reaching Sahul (Australia and New Guinea) required crossing open sea even when sea level was low; two island-hopping routes are proposed, one between Sulawesi and New Guinea and one via Timor ([Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia)). Wallacea is separated by deep-water straits ([Wallacea](https://en.wikipedia.org/wiki/Wallacea)).
- *Opens up:* Fi7, B2, island colonies.
- *Difficulty:* hard (open water, no way to turn back).
- *Earliest:* **DEBATED.** First arrival in Sahul about 50,000-65,000 years ago, with at least 48,000 years the widely accepted minimum; Madjedbebe's 65 ka is disputed; genomic estimates 43,000-60,000 ([Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia)). Rupert Gerritsen proposed accidental colonisation via tsunami. Fishing far from shore at Jerimalai, Timor, about 42 ka supports a southern route ([Jerimalai](https://en.wikipedia.org/wiki/Jerimalai)).

**B2. Voyages carrying goods**
- *Materials in:* a seaworthy craft (B1/B3), cargo.
- *Needs first:* B1 or B3, S13 (obsidian knowledge).
- *Driving need:* a prized stone only found on an island.
- *Payoff:* proof of navigation: Melian obsidian reached Franchthi Cave on the Greek mainland as early as 13,000 BCE, treated as the earliest sign of sea travel there; tuna fishing at Franchthi about 7900-7500 BCE; Neolithic settlers thought to have arrived by boat about 6900 BCE ([Franchthi Cave](https://en.wikipedia.org/wiki/Franchthi_Cave)).
- *Opens up:* island farming spread, exchange networks (O7).
- *Difficulty:* hard.
- *Earliest:* about 13,000 BCE (Greece).

**B3. Dugout canoe** *** BIG JUMP: ground adze (S11) + controlled burn-out (F2) + a log big enough ***
- *Materials in:* a large straight log (pine at Pesse, elm and others); stone adzes; fire; clay to shield rims; scrapers.
- *Needs first:* S11, F2, H1, W7.
- *Driving need:* cross rivers, lakes and marshes; carry loads; fish.
- *Payoff:* the hull is hollowed by controlled fires with the charred wood scraped out by adze; an alternative cuts parallel notches and splits out the wood between; length is limited by tree size, up to about 12 m in Scandinavia ([Dugout canoe](https://en.wikipedia.org/wiki/Dugout_canoe)). A modern replication of a 20-ft white pine log used five stone adzes (about 8 hours to grind each basalt one), three or more people for 6-8 hours a day over a 17-day public build, burns of 2-4 hours each morning with clay on the rim, and removed under 0.75 inch of char per day; sinew, rawhide and pine pitch hafted the best adze ([PA experiment](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/)).
- *Opens up:* Fi5-Fi7, trade by water, B2.
- *Difficulty:* hard (labour-heavy).
- *Earliest:* Pesse canoe, Netherlands, about 8040-7510 BCE; Dufuna canoe, Nigeria, about 8,000 years (other page gives 8500-8000 BCE); Kuahuqiao, China, about 8,000 years ([Dugout canoe](https://en.wikipedia.org/wiki/Dugout_canoe); [Bark canoe](https://en.wikipedia.org/wiki/Bark_canoe)).

**B4. Skin-on-frame boats (kayak and umiak)**
- *Materials in:* driftwood, whalebone or wood frame; seal or walrus skins sewn watertight; seal oil.
- *Needs first:* C7, C1, W7, H6 or seal oil.
- *Driving need:* hunting seals, whales and caribou in treeless Arctic waters; moving families by sea in summer.
- *Payoff:* a typical kayak is about 5.2 m long and 51-56 cm wide, built by the man who uses it, fitted to his body; skin moves silently, useful for hunting; a 7.3 m umiak weighs about 68 kg, carries up to 15 people, and its skins last two to three years ([Kayak](https://en.wikipedia.org/wiki/Kayak); [Umiak](https://en.wikipedia.org/wiki/Umiak)).
- *Opens up:* whale and walrus hunting, long coastal trade.
- *Difficulty:* hard.
- *Earliest:* kayaks are believed to be at least 4,000 years old (the oldest surviving ones date to 1577); umiak is first associated with Thule times ([Kayak](https://en.wikipedia.org/wiki/Kayak); [Umiak](https://en.wikipedia.org/wiki/Umiak)).

**B5. Bark canoe**
- *Materials in:* birch bark (one piece stripped in early spring with wooden wedges), cedar ribs, spruce root lashings (watap), balsam fir pitch; in Australia, red gum or stringybark.
- *Needs first:* R1, H4, a bark tree.
- *Driving need:* light boats for portaging between lakes and rivers.
- *Payoff:* typical birch canoe about 4.3 m and 23 kg, light enough to portage; Australian bark canoes lasted about two years, were dried over small fires, stitched with hemp, sealed with mud and ochre ([Bark canoe](https://en.wikipedia.org/wiki/Bark_canoe)). Prior doc: 2 people, about 2 weeks, 1-2 seasons lifespan for a freight canoe.
- *Opens up:* fur-trade scale travel (not Era 1), lake and river exploration.
- *Difficulty:* medium.
- *Earliest:* the page gives no early date; the earliest dated boats it cites are dugouts. Gap.

**B6. Tarred reed boat**
- *Materials in:* reeds (papyrus, totora, tule), tar or bitumen, cordage.
- *Needs first:* H6, R8.
- *Driving need:* water travel where there are no big trees.
- *Payoff:* reed boats are waterproofed with tar, which distinguishes them from rafts; Andean boats ranged up to about 30 m ([Reed boat](https://en.wikipedia.org/wiki/Reed_boat)).
- *Opens up:* seagoing in treeless coasts.
- *Difficulty:* medium.
- *Earliest:* remains at site H3, Kuwait, about 7,000 years old; reed boats in petroglyphs at Gobustan, Azerbaijan, about 12,000 years ago ([Reed boat](https://en.wikipedia.org/wiki/Reed_boat)).

---

## 13. FARMING AND HERDING CHAIN (A)

```
S10/P3 grinding + A1 sickle harvest + A2 managed wild stands + P17 storage
 '-- A3 Cultivating wild grain (pre-domestic)
      '-- A4 Domestic cereals and pulses (Fertile Crescent)   *** BIG JUMP ***
Independent centres (no link to A4):
 A5 Rice (Yangtze)    A6 Millet (Yellow River)    A7 Maize + beans + squash (Mesoamerica)
 A8 Potato, squash, gourd (Andes etc.)    A9 Taro, banana, sugarcane (New Guinea)    A10 Other centres
Herds:
 T8 Dogs --> A11 Sheep, goat, pig, cattle --> P10 dairy
 A11 --> A12 Other animals (donkey, horse, camel, reindeer, llama, chicken, bee ...)
```

**A1. Wild cereal harvest with sickle blades**
- *Materials in:* flint blades with sickle gloss, a handle (H5), wild grass stands.
- *Needs first:* S5/S7, H5.
- *Driving need:* gather a seed crop quickly in the short ripening window.
- *Payoff:* glossed flint blades at Ohalo II were used to cut wild cereals, held by hand or hafted ([Ohalo II](https://en.wikipedia.org/wiki/Ohalo_II)). Natufian sickle blades appear "for the first time" with sickle gloss from cutting cereal stems ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)).
- *Opens up:* P3 at scale, A3.
- *Difficulty:* medium.
- *Earliest:* about 23 ka (Ohalo II); Natufian 15,000-11,500 BP, Levant.

**A2. Managing wild plant stands**
- *Materials in:* fire (F8), digging stick (W2), selected wild plants.
- *Needs first:* F2, W2.
- *Driving need:* make a food or fibre plant more abundant near camp.
- *Payoff:* a 2015 study reported "the earliest indications for the presence of proto-weeds" at Ohalo II about 11,000 years before domestication, suggesting small cultivated plots ([Ohalo II](https://en.wikipedia.org/wiki/Ohalo_II)). Candlenut remains on Timor and Morotai are about 13,000 and 11,000 BP ([Austronesia plants](https://en.wikipedia.org/wiki/Domesticated_plants_and_animals_of_Austronesia)). Jomon people tended chestnut and lacquer groves ([Jōmon](https://en.wikipedia.org/wiki/J%C5%8Dmon_period)).
- *Opens up:* A3, A9.
- *Difficulty:* medium.
- *Earliest:* about 23 ka (**DEBATED** weed interpretation).

**A3. Cultivating wild grain (pre-domestic farming)**
- *Materials in:* wild barley, oats, rye; a water source; storage (P17).
- *Needs first:* A1, A2, P17.
- *Driving need:* a staple food near a permanent spring after the Younger Dryas.
- *Payoff:* Jericho PPNA people cultivated barley and wild oats (called pre-domestication) ([PPNA](https://en.wikipedia.org/wiki/Pre-Pottery_Neolithic_A)); Abu Hureyra shows deliberate rye cultivation ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)); wild barley and figs were cultivated at Gilgal I about 11,000 years ago ([Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)).
- *Opens up:* A4, village life.
- *Difficulty:* medium.
- *Earliest:* PPNA 10,000-8800 BCE; Jericho population claims run from 200-300 up to 2,000-3,000 (**DEBATED**).

**A4. Domestic cereals and pulses (Fertile Crescent)** *** BIG JUMP: grinding/baking (P3, P7) + sickle harvest (A1) + storage (P17) + sedentary village + seed selection ***
- *Materials in:* einkorn, emmer, barley; lentil, pea, bitter vetch, chickpea; flax.
- *Needs first:* A3, P17.
- *Driving need:* feed a growing, settled village.
- *Payoff:* a storable staple; prior doc reports domestic wheat could emerge in 20-200 years once farmers picked seed from the best plants. Costs: stature of European men fell from about 178 to 165 cm, tooth decay and infectious disease rose, and diets became more seasonal with famine risk ([Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)).
- *Opens up:* A11, plough and irrigation (Era 2), population growth.
- *Difficulty:* hard. Takes generations of selection.
- *Earliest:* founder crops about 10,000-9,000 years ago (West Asia); barley around 11,000 years ago (about 9000 BCE) ([Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)).

**A5. Rice (Yangtze valley)**
- *Materials in:* wild rice (Oryza rufipogon), wetlands.
- *Needs first:* A2, V6.
- *Driving need:* a staple for wetland villages.
- *Payoff:* both indica and japonica came from a single domestication event; the non-shattering allele is the key domestication marker ([Rice](https://en.wikipedia.org/wiki/Rice)). Paddy rice cultivation at Kuahuqiao was about 7,700 years ago, possibly the earliest ([Kuahuqiao](https://en.wikipedia.org/wiki/Kuahuqiao_site)).
- *Opens up:* dense wet-rice societies.
- *Difficulty:* hard.
- *Earliest:* about 9,000 years ago (the page gives a wider 13,500-8,200 range); reached north China about 6,000-5,600 years ago and Korea/Japan about 5,500-3,200 years ago ([Rice](https://en.wikipedia.org/wiki/Rice)).

**A6. Millet (Yellow River)**
- *Materials in:* foxtail and broomcorn millet.
- *Needs first:* A2.
- *Driving need:* a dry-land staple.
- *Payoff:* a hardy cereal.
- *Opens up:* northern Chinese farming villages.
- *Difficulty:* hard.
- *Earliest:* early domestication about 8,000 years ago; widespread about 7,500 years ago ([Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)).

**A7. Maize, beans and squash (Mesoamerica)**
- *Materials in:* teosinte (Balsas teosinte is the closest wild relative), beans, squash.
- *Needs first:* A2, P3 (milling stones).
- *Driving need:* a calorie crop at the start of settlement.
- *Payoff:* the earliest maize plants produced a single small ear; stone milling tools with maize residue at Iguala, Guerrero, are from an 8,700-year-old layer ([Maize](https://en.wikipedia.org/wiki/Maize)).
- *Opens up:* P12, trade, dense lowland settlement.
- *Difficulty:* hard (the wild ancestor looks very unlike the crop).
- *Earliest:* maize about 9,000 years ago; reached highland Ecuador at least 8,000 years ago, lower Central America 7,600, Colombian Andes 7,000-6,000; Guilá Naquitz ears about 6,250 years old; spread north from about 4,500 years ago; New Mexico and Arizona about 4,100 years ago; large-scale farming in eastern North America about AD 900 ([Maize](https://en.wikipedia.org/wiki/Maize)). Squash ~6000 BCE and beans by ~4000 BCE on the Neolithic Revolution page.

**A8. Potato, squash and bottle gourd (Americas)**
- *Materials in:* tuberous potatoes (Lake Titicaca), Cucurbita pepo (Oaxaca), Lagenaria.
- *Needs first:* A2, W2.
- *Driving need:* high-altitude calories (potato); containers and food (squash, gourd).
- *Payoff:* potatoes domesticated 7,000-10,000 years ago around Lake Titicaca ([Potato](https://en.wikipedia.org/wiki/Potato)). Squash: the Cucurbita page says evidence goes back "at least 8,000 years", with thick peduncles by about 8,000 BP in Oaxaca; in Missouri C. pepo appears at least 4,000 years ago ([Cucurbita](https://en.wikipedia.org/wiki/Cucurbita)).
- *Opens up:* P13, V4, Andean highland settlement.
- *Difficulty:* hard.
- *Earliest:* 10,000-7,000 years ago (potato); at least 8,000 years (squash).

**A9. Taro, banana and sugarcane (New Guinea)**
- *Materials in:* swamp soil, drainage ditches, digging sticks (W2).
- *Needs first:* A2, W2.
- *Driving need:* feed highland settlements.
- *Payoff:* three ditch types converted Kuk Swamp into anthropogenic grassland; taro grown at the edge of its highland limit ([Kuk Swamp](https://en.wikipedia.org/wiki/Kuk_Swamp)).
- *Opens up:* Pacific plant spread (Era 2).
- *Difficulty:* hard (engineering of drained plots).
- *Earliest:* **DEBATED / inconsistent.** The Kuk page says drainage ditches about 9,000 years ago and bananas and sugarcane about 6,900-6,400 years ago; the Austronesia page puts taro at Kuk at 10,200-9,910 cal BP and formal agriculture at about 10,000 BP; the Neolithic Revolution page gives 10,200 cal BP for taro and 6950-6440 BCE for banana and sugarcane (so BCE versus "years ago" differs by thousands of years).

**A10. Other independent centres**
- *Materials in:* sorghum and pearl millet (Sahel); coffee, teff, finger millet (Ethiopian highlands); African rice, yams, oil palm (West Africa); sunflower, sumpweed, goosefoot (eastern North America).
- *Needs first:* A2.
- *Driving need:* local staples.
- *Payoff:* shows agriculture was invented repeatedly, not once.
- *Opens up:* local farming sequences.
- *Difficulty:* hard.
- *Earliest:* eastern North American crops about 2500 BCE; the Sahel and African dates are not given on the page I read ([Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)). Gap.

**A11. Livestock: sheep, goats, pigs, cattle**
- *Materials in:* wild herds (mouflon, bezoar goat, wild boar, aurochs); pens, fodder, dogs (T8).
- *Needs first:* T8, T7 knowledge of herd behaviour, P17 (winter feed).
- *Driving need:* hold meat, hides and later milk near camp when wild game thins.
- *Payoff:* meat, hides, milk (P10), dung (penning and dung evidence at Çatalhöyük, plus cattle and sheep there) ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)). Cost: zoonotic diseases such as influenza, smallpox and measles jumped from herd animals, and Salmonella enterica infected herders up to 5,500 years ago ([Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)).
- *Opens up:* P10, A12, draft animals (Era 2).
- *Difficulty:* hard.
- *Earliest:* sheep 11,000-9000 BCE (Anatolia, Iran); pig about 9400 BCE (China, western Asia); cattle about 8500 BCE (China, western Asia); goat about 8000 BCE (Iran); zebu about 8000 BCE (Indian subcontinent), with local zebu domestication at Mehrgarh 6500-5500 BCE ([List of domesticated animals](https://en.wikipedia.org/wiki/List_of_domesticated_animals); [Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution)). The full set of goats, sheep, cattle and pigs is present at Tell Ramad in the sixth millennium BCE. The source flags all dates as approximate because domestication is gradual.

**A12. Other domestic animals and draft power**
- *Materials in:* donkey, horse, camel, reindeer, llama and alpaca, guinea pig, chicken, water buffalo, yak, honey bee, cat, silkworm.
- *Needs first:* A11 skills.
- *Driving need:* transport, wool or fibre, eggs, rodent control.
- *Payoff:* hauling and riding; the large later gains belong to Era 2.
- *Opens up:* caravans, ploughs, wheeled carts.
- *Difficulty:* hard.
- *Earliest (all approximate, from one list):* cat 8000-7500 BCE (Near East); chicken 6000 BCE or 1650-1250 BCE (the list gives both); guinea pig 5000 BCE (Peru); donkey 5000 BCE (Nubia); horse 4000-3500 BCE (Ukraine or Kazakhstan); dromedary 4000 BCE; water buffalo 4000 BCE; honey bee 4000 BCE (disputed); silkworm 3000 BCE; reindeer 3000 BCE; Bactrian camel and yak 2500 BCE; llama and alpaca 2400 BCE ([List of domesticated animals](https://en.wikipedia.org/wiki/List_of_domesticated_animals)). Several late items fall outside the 5,000-year window.

---

## 14. MEDICINE CHAIN (M)

```
M1 Caregiving, splints, clay casts                     [SEED? Neanderthals did this]
M2 Plant knowledge and self-medication
M3 Natural dressings: clay, tar, ochre; wound closure
M4 Dental treatment (cavity drilling, fillings)
M5 Trepanation (skull surgery)
M6 Amputation
M7 Parasite remedies (fungus)
M8 Therapeutic tattooing
```

**M1. Caregiving, splints and clay casts** [SEED? Neanderthals did this]
- *Materials in:* the group; clay, wood, hide wrap.
- *Needs first:* none.
- *Driving need:* injuries from hunting and falls.
- *Payoff:* an estimated 79-94% of Neanderthal specimens show healed major trauma; they appear to have set splints and dressed wounds, and generally avoided severe infection ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal)). Shanidar 1 (aged about 30-45) survived a blow to the face, probable hearing loss, a withered right arm (possibly amputated) and two broken legs, suggesting others helped him live ([Shanidar Cave](https://en.wikipedia.org/wiki/Shanidar_Cave)). Many peoples set broken bones by covering the injury in clay that hardened ([Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine)).
- *Opens up:* higher survival of injured hunters and a reason to keep non-working members.
- *Difficulty:* easy to medium.
- *Earliest:* Neanderthal healed injuries (before 40 ka). **DEBATED:** the claim that Shanidar's flower burial shows medicinal flowers has been weakened; pollen may have been brought by a rodent (Persian jird) or bees.

**M2. Plant knowledge and self-medication**
- *Materials in:* local plants.
- *Needs first:* trial-and-error and oral transmission.
- *Driving need:* pain, parasites, infection.
- *Payoff:* Weyrich et al. (Nature, 2017) found that a Neanderthal individual from El Sidrón with a dental abscess also carried a gut parasite, and the article's summary reads the individual as self-medicating with poplar (a natural painkiller) and an antibiotic-producing Penicillium mould; the study's text does not name salicylic acid ([Nature](https://www.nature.com/articles/nature21674)). Women mostly gathered and dispensed plant remedies in many cultures, passing knowledge orally ([Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine)).
- *Opens up:* T5 (toxic plant knowledge), M7.
- *Difficulty:* medium.
- *Earliest:* about 48 ka (El Sidrón, an interpretation, **DEBATED**).

**M3. Natural dressings: clay, tar, ochre**
- *Materials in:* clays, birch tar (disinfectant uses), red ochre, ants as wound clips in the Americas.
- *Needs first:* H2 for tar, O1 for ochre.
- *Driving need:* wounds and skin infections.
- *Payoff:* clays may have been among the first medicines, possibly learned by watching animals eat earth, and were used on wounds and after surgery; in the Americas, ant pincers held wounds closed ([Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine)). Birch tar had disinfectant and medicinal uses ([Birch bark tar](https://en.wikipedia.org/wiki/Birch_bark_tar)). "Ochre may have been the first medicament" is quoted on the Ochre page.
- *Opens up:* post-surgical survival.
- *Difficulty:* easy.
- *Earliest:* no dated first use found. Gap.

**M4. Dental treatment**
- *Materials in:* a flint or bone drill, bitumen, fibre, hair.
- *Needs first:* S-chain flint tools, H6 for bitumen.
- *Driving need:* tooth pain; toothache becomes serious once diets are starchy.
- *Payoff:* a molar at Chagyrskaya Cave, southwestern Siberia (about 59 ka), has a deep drilled hole in the chewing surface, likely to relieve pain; wear shows the person survived (a 2026 PLOS One study, as described on the Neanderthal page, which I did not verify against the paper). The earliest filled tooth, about 13,000 years ago in Italy, was filled with bitumen, hair and plant fibre; drilled teeth at Mehrgarh, Pakistan, are from about 7000 BCE ([Neanderthal](https://en.wikipedia.org/wiki/Neanderthal); [Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine)).
- *Opens up:* later dentistry.
- *Difficulty:* hard.
- *Earliest:* about 59 ka (single recent report); 13 ka and 9 ka are better established.

**M5. Trepanation (surgery on the skull)**
- *Materials in:* flint, obsidian or other stone scrapers; sharpened shell in the Pacific; plant dressings.
- *Needs first:* S-chain sharp tools, M3.
- *Driving need:* head injury, headaches, ritual (cause unknown).
- *Payoff:* Neolithic survival was about 40%, rising to about 78% in some Iron Age groups and about 80% in Peru; most prehistoric cases used scraping with flint, other methods were grooving, boring and drilling holes ([Trepanning](https://en.wikipedia.org/wiki/Trepanning)). The Prehistoric medicine page places the first known operation at about 5000 BCE at Ensisheim, France.
- *Opens up:* surgical skills in Era 2.
- *Difficulty:* hard.
- *Earliest:* the Trepanning page says 7,000-10,000 years ago, with 40 of 120 skulls at one French burial site (6500 BCE) showing holes, and more than 1,500 trephined Neolithic skulls across Europe, Siberia, China and the Americas.

**M6. Amputation**
- *Materials in:* sharp stone, ligatures, dressings.
- *Needs first:* M3, M1.
- *Driving need:* crush injury, gangrene.
- *Payoff:* survival after limb removal.
- *Opens up:* surgical care.
- *Difficulty:* hard.
- *Earliest:* a possible amputation about 4900 BCE at Buthiers-Bulancourt, France ([Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine)); the Shanidar 1 arm is a possible Neanderthal case (**DEBATED**).

**M7. Parasite remedies (fungus)**
- *Materials in:* birch polypore (a fungus).
- *Needs first:* M2.
- *Driving need:* gut parasites (the sources read do not name Ötzi's parasite).
- *Payoff:* Ötzi carried birch polypore, suspected to be anti-parasitic ([Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)), and the Prehistoric medicine page suggests it may have been used as a laxative.
- *Opens up:* knowledge of medicinal fungi.
- *Difficulty:* medium.
- *Earliest:* about 3300 BCE (Ötzi).

**M8. Therapeutic tattooing**
- *Materials in:* soot pigment, a puncturing point.
- *Needs first:* none.
- *Driving need:* pain, possibly joint pain.
- *Payoff:* Ötzi had 61 tattoos in 19 groups of lines made with soot-based pigment, probably by puncture; they may have been tied to pain relief ([Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).
- *Opens up:* body marking as identity.
- *Difficulty:* easy.
- *Earliest:* about 3300 BCE (Ötzi); therapeutic purpose is a hypothesis.

---

## 15. PIGMENT, ORNAMENT, SYMBOL AND TRADE CHAIN (O)

```
O1 Ochre processing and use
 |-- O2 Engraved marks and tallies
 |-- O3 Beads and body ornaments (shell, eggshell)
 |-- O4 Ceremonial burial and feasting
 '-- O5 Cave painting and carved figures
O6 Native copper cold-hammering / annealing       *** BIG JUMP TO ERA 2 (bridge) ***
O7 Exchange networks (needs S13, O3, trade goods)
```

**O1. Ochre processing and use**
- *Materials in:* red and yellow iron-oxide earth, grindstones, hammerstones, shells or containers for mixing.
- *Needs first:* S10 (grinding).
- *Driving need:* colour for body and objects; skin care; glue ingredient (H3).
- *Payoff:* uses include pigment, hide preservation, sunscreen, adhesive and perhaps medicine ([Ochre](https://en.wikipedia.org/wiki/Ochre)).
- *Opens up:* H3, O2, O5, C5.
- *Difficulty:* easy.
- *Earliest:* red ochre processing in Africa about 300 ka (Ochre page); Blombos Cave, about 100 ka, has two toolkits for making a liquid pigment mixture stored in abalone shells, with grindstones and hammerstones ([Blombos Cave](https://en.wikipedia.org/wiki/Blombos_Cave)); milk-based ochre paint at Sibudu about 49 ka ([Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave)). Mungo Man (Lake Mungo, Australia) was sprinkled with red ochre; age estimates range from 30 ka to 60 ka (**DEBATED**) ([Ochre](https://en.wikipedia.org/wiki/Ochre)).

**O2. Engraved marks and tallies**
- *Materials in:* a stone or bone point; ochre, bone, ostrich eggshell.
- *Needs first:* S1, O1.
- *Driving need:* record counts, mark identity or ownership (interpretations).
- *Payoff:* engraved cross-hatched ochre at Blombos, about 73-75 ka ("a prime indicator of modern cognition" in the authors' words) ([Blombos Cave](https://en.wikipedia.org/wiki/Blombos_Cave)); about 270 engraved eggshell fragments at Diepkloof, about 60 ka, read as possible group-identity signs ([Diepkloof](https://en.wikipedia.org/wiki/Diepkloof_Rock_Shelter)); the Lebombo bone, a notched bone possibly a tally stick or lunar calendar, 44,000-43,000 BP, Eswatini ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)); notched bones from 44-42 ka at Border Cave ([Border Cave](https://en.wikipedia.org/wiki/Border_Cave)).
- *Opens up:* counting, record keeping (Era 2 scripts).
- *Difficulty:* easy to make, hard to attach meaning.
- *Earliest:* about 75-73 ka.

**O3. Beads and body ornaments**
- *Materials in:* Nassarius shells, ostrich eggshell, ivory, teeth; cord; a piercing point.
- *Needs first:* R1, S1 (a point), O7 for far-source shells.
- *Driving need:* mark group membership or status (interpretation).
- *Payoff:* more than 70 perforated Nassarius kraussianus shells at Blombos, including a cluster of 24 from one string; wear marks show they were worn ([Blombos Cave](https://en.wikipedia.org/wiki/Blombos_Cave)). Possible shell beads at Sibudu about 71 ka ([Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave)); ostrich-eggshell and marine beads at Border Cave ([Border Cave](https://en.wikipedia.org/wiki/Border_Cave)); ornaments at Ksar Akil, Lebanon (undated on the page) ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic)).
- *Opens up:* O7, social identity markers.
- *Difficulty:* easy.
- *Earliest:* about 75-71 ka, southern Africa. Older bead claims (100-142 ka, Skhul, Bizmoune) were in my brief but I could not fetch a source. Gap.

**O4. Ceremonial burial and feasting**
- *Materials in:* graves, flowers or plant linings, food animals.
- *Needs first:* none.
- *Driving need:* grief, group bonding.
- *Payoff:* Raqefet Cave: plant linings in four graves (evidence from impressions and phytoliths), 29 individuals in about 15 square metres ([Raqefet Cave](https://en.wikipedia.org/wiki/Raqefet_Cave)); a Hilazon Tachtit female grave (12,400-12,000 BCE) with 86 tortoises and at least three aurochs from a funeral feast; Ain Mallaha person buried with a puppy ([Natufian](https://en.wikipedia.org/wiki/Natufian_culture)).
- *Opens up:* shared feasts (P9), social rank (prior doc).
- *Difficulty:* easy.
- *Earliest:* Neanderthal burials at Shanidar (about 75 ka for Shanidar Z) are deliberate ([Shanidar Cave](https://en.wikipedia.org/wiki/Shanidar_Cave)); flower burials are **DEBATED** (see M1).

**O5. Cave painting and carved figures**
- *Materials in:* ochre, charcoal, stone lamps (F7), mammoth ivory, clay.
- *Needs first:* O1, F7 for deep caves.
- *Driving need:* ritual or storytelling (interpretation).
- *Payoff:* none quantified.
- *Opens up:* shared myth and symbol.
- *Difficulty:* medium.
- *Earliest:* Caves of Nerja, Spain, about 40,000 BP; the Löwenmensch, Germany, about 40,000-35,000 years old; Pech Merle spotted horses about 25,000 years old; a Lascaux horse about 17,300 years old; Leang Bulu' Sipong, Sulawesi, earliest directly dated figurative cave art ([Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic); [Ochre](https://en.wikipedia.org/wiki/Ochre)).

**O6. Native copper hammering and annealing** *** bridge to Era 2: stone-working skill + heat control ***
- *Materials in:* nuggets of pure native copper (about 99% pure in the Great Lakes), a hammerstone, a fire.
- *Needs first:* S1/S10, F2.
- *Driving need:* a shiny, workable material for ornaments and sharp points.
- *Payoff:* the Old Copper complex made spearpoints, awls, knives and an adze by heating, annealing and hammering; the metal was traded; by about 1000 BCE copper moved to jewellery and status items ([Old Copper Complex](https://en.wikipedia.org/wiki/Old_Copper_Complex)). Ötzi's copper axe head was cast, nearly pure copper ([Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi)).
- *Opens up:* smelting (Era 2: furnace heat + ore knowledge).
- *Difficulty:* medium.
- *Earliest:* Western Great Lakes Old Copper artifacts from about 6500 BCE to 1580 BCE (the page notes the Copper Culture State Park burials about 4000-2000 BCE). Near Eastern native copper use was in my brief but not found on a fetched page. Gap.

**O7. Exchange networks and trade goods**
- *Materials in:* shells, obsidian, flint, copper, salt, ochre; routes and contacts.
- *Needs first:* S13, O3, C9 (travel), B2.
- *Driving need:* a needed material is far; gifts bind alliances (interpretation).
- *Payoff:* Çatalhöyük traded obsidian for Mediterranean seashells and Syrian flint ([Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk)); Lipari obsidian bladelets reached Sicily, the Po valley and Croatia; Chaitén Volcano obsidian found about 400 km either way in Chile ([Obsidian](https://en.wikipedia.org/wiki/Obsidian)); Great Lakes copper was traded ([Old Copper Complex](https://en.wikipedia.org/wiki/Old_Copper_Complex)); salt and long-distance preserved food (P14).
- *Opens up:* specialist traders, markets (prior doc), shared knowledge across bands.
- *Difficulty:* medium.
- *Earliest:* Melian obsidian on mainland Greece from 13,000 BCE; Anatolian obsidian in the Levant from 12,500 BCE ([Obsidian](https://en.wikipedia.org/wiki/Obsidian); [Franchthi Cave](https://en.wikipedia.org/wiki/Franchthi_Cave)).

---

## 16. CROSS-CHAIN INDEXES

### 16a. Pressure-to-technology index (what felt need points at which entries)

| Pressure | Entries that answer it |
|---|---|
| Cold | F2, C6, C7, C8, C9, C3, Sh5, Sh6, Sh7, Sh8, F7 |
| Hunger / protein | W1, T1-T8, Fi1-Fi7, P1-P4, A1-A12 |
| Hunger / calories in lean season | P4, P5, P8, P15, P17, A4, A7 |
| Thirst / water carrying | V2, V3, V4, V5, V6 (wells: prior doc) |
| Spoilage | P15, P14, P16, P17, P8, P10 |
| Sickness / injury | M1-M8, Sh2 (clean bedding), H2 (tar dressing) |
| Defence / predators | F2, T4, Sh1, T8 (dogs), Jericho wall and tower (Jericho page, about 8000 BCE) |
| Crossing water | B1-B6, Fi7 |
| Trade / exchange | S13, O3, O7, C9, B2 |
| Poor local stone | S4, S8, S13, S12 |
| Binding and hafting failures | H1-H6, R1 |
| Status / ritual / group identity | O1-O5, O4, Sh10 |

### 16b. Regional material gates (a tech cannot start unless the thing is nearby)

| Needed thing | Where it is found (from the sources read) | Entries gated |
|---|---|---|
| Birch bark | Boreal and temperate forests (Eurasia, N America) | H2, V3, B5, M3 |
| Flint / chert nodules | Chalk and limestone regions | S4-S9, S12 |
| Obsidian | Volcanic regions (Melos, Anatolia, Lipari, Mexico, Guatemala, Yellowstone, Chile) | S13, O7, M5 |
| Iron pyrite | Mineral deposits (Barnham, England; unspecified elsewhere) | F4 |
| Tinder fungus | Temperate forest (Ötzi, La Draga) | F4 |
| Silcrete | South Africa (Pinnacle Point, Blombos) | S8 |
| Limestone + fuel | Karst areas | F11, Sh10 |
| Ostrich eggs | Africa (Diepkloof) | V2 |
| Bottle gourd | Tropical and warm temperate; first Asia | V4 |
| Oak groves (acorns) | California, Japan, Mediterranean, Belgium | P4, P5 |
| Wild cereal stands | Levant (Ohalo II, Natufian) | A1-A4 |
| Wild rice | Yangtze valley | A5 |
| Teosinte | Balsas River valley, Mexico | A7 |
| Wild potato | Lake Titicaca area | A8, P13 |
| Swamp for ditching | New Guinea highlands (Kuk) | A9 |
| Mammoth herds | Ice-age Eurasian steppe | Sh4, T7 |
| Wind-packed snow | Central Arctic (Canada), Greenland | Sh6 |
| Seal and whale | Arctic coasts | B4, Sh7 |
| Reeds | River marshes (Kuwait, Titicaca, Nile) | B6 |
| Native copper nuggets | Great Lakes (Isle Royale, Keweenaw) | O6 |
| Salt springs / brine | Poiana Slatinei (Romania), others | P14 |
| Large straight logs | Forests (Pesse pine, Scandinavian dugouts to about 12 m) | B3 |
| Bison herds | Northern Great Plains | T7 (Head-Smashed-In), P8 |

### 16c. Labour, yield and time numbers found (for calibration; mostly experiment or modern replication)

| Item | Number | Source |
|---|---|---|
| Stone point | up to about 20 minutes to make | [Hafting](https://en.wikipedia.org/wiki/Hafting) |
| Binding the point to a handle | several hours; loosens, faster in damp | [Hafting](https://en.wikipedia.org/wiki/Hafting) |
| Birch tar | forms only about 350-400 degrees C; at least 15 min heating in lab tubes; best lab yield 0.27 g per 1 g bark | [Springer](https://link.springer.com/article/10.1007/s12520-021-01352-x) |
| Grinding a flint axe smooth | about 60 hours; greenstone or microdiorite about half | [The Past](https://the-past.com/feature/testing-times-examining-insights-from-experimental-archaeology) |
| Grinding a basalt adze | about 8 hours each | [PA experiment](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/) |
| 20-ft dugout, stone tools | 17 public days, 3+ people, 6-8 h/day; burn 2-4 h; under 0.75 inch of char removed per day | [PA experiment](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/) |
| Hide, modern steps | flesh ~1 h; scrape ~2 h; brain soak 2-8 h; stretch 3-9 h; smoke ~1 h; one deer brain per deer hide | [Outdoor Life](https://www.outdoorlife.com/blogs/survivalist/2011/11/survival-skills-brain-tanning-hides/) |
| Vegetable tanning bath | several weeks | [Tanning](https://en.wikipedia.org/wiki/Tanning_(leather)) |
| Acorn leaching | cold: several days; hot: 3-4 changes, under 1 hour | [Acorn](https://en.wikipedia.org/wiki/Acorn) |
| Earth oven | several hours to a full day | [Earth oven](https://en.wikipedia.org/wiki/Earth_oven) |
| Flour by hand (wheat) | "several hours" | [Quern-stone](https://en.wikipedia.org/wiki/Quern-stone) |
| Atlatl dart | exit speed 72-108 km/h; accuracy best at 20 m or less | [Spear-thrower](https://en.wikipedia.org/wiki/Spear-thrower) |
| Thrown wooden spear (replica) | 15-20 m | [Schöningen](https://en.wikipedia.org/wiki/Sch%C3%B6ningen_spears) |
| Throwing stick | 40-90 m | [Boomerang](https://en.wikipedia.org/wiki/Boomerang) |
| Birch canoe | about 4.3 m, 23 kg | [Bark canoe](https://en.wikipedia.org/wiki/Bark_canoe) |
| Kayak / umiak | 5.2 m; umiak 7.3 m = 68 kg, carries up to 15; skins last 2-3 years | [Kayak](https://en.wikipedia.org/wiki/Kayak); [Umiak](https://en.wikipedia.org/wiki/Umiak) |
| Göbekli Tepe | experiments: 12-24 people could build the exposed PPNB structures in under 4 months; 7-14 people with ropes could move a pillar (versus Schmidt's much larger estimates) | [Göbekli Tepe](https://en.wikipedia.org/wiki/G%C3%B6bekli_Tepe) |
| Jericho wall and tower | "100 men more than 100 days" (uncited on page) | [Jericho](https://en.wikipedia.org/wiki/Jericho) |
| Trepanation survival | about 40% Neolithic; about 80% Peru later | [Trepanning](https://en.wikipedia.org/wiki/Trepanning) |
| Pemmican | 1:1 dried meat and fat by weight; 5 lb fresh meat = 1 lb dried | [Pemmican](https://en.wikipedia.org/wiki/Pemmican) |
| Acorn nutrition | 387 kcal, 24 g fat, 41 g carbohydrate per 100 g raw | [Acorn](https://en.wikipedia.org/wiki/Acorn) |
| Snow house warmth | outside -45; inside -7 to 16 on body heat; 10-20 with skin lining | [Igloo](https://en.wikipedia.org/wiki/Igloo) |

---

## 17. THE BIG JUMPS (two separate branches had to meet)

Top tier, where the two branches are clearly separate and the combination is a real sequence in the record:

| # | Entry | Branch A | Branch B | Result | When |
|---|---|---|---|---|---|
| 1 | S8 Heat-treated stone | S1/S3 knapping | F2 controlled hearth | Better flaking | about 164 ka |
| 2 | H2 Birch tar | F2 fire + heat control | Birch bark + low-oxygen trick | First manufactured glue | up to about 200 ka (Neanderthal, DEBATED in detail) |
| 3 | H3 Compound glue | F2 + gum or bitumen | O1 ochre grinding | Impact-proof glue | about 71 ka |
| 4 | T4 Bow and arrow | H1/H3 hafting and glue, S9 notched points | R1 cord, W6/F6 wood bending | Ranged hunting by small bodies | about 64 ka (DEBATED) |
| 5 | C7 Eyed needle | W3 bone working, S6 drill/burin | R1 thread, C1 hide prep | Fitted clothing, sewn tents/boats | about 61-50 ka |
| 6 | V6 Pottery | V9 clay-in-fire knowledge, F2 fire | A container need (P6, P14, storage) | Vessels | about 20 ka |
| 7 | B3 Dugout | S11 ground adze, H1 haft | F2 burn-out + big log | Water transport | about 8000 BCE |
| 8 | F11 Lime plaster | F2 hot, fuel-rich fire | Limestone + sealed-house need | Plaster | about 12 ka |
| 9 | P8 Pemmican | P15 drying and pounding | P6 fat rendering + hide bags | Portable winter calories | Plains, at least about AD 1 (older possible) |
| 10 | A4 Domestic grain | A1 sickle harvest, P3/P7 grinding and baking | P17 storage + sedentary village + seed selection | Farming | about 11-9.8 ka |
| 11 | O6 to Era 2 smelting | S-chain hammering, O6 native copper | V8 kiln heat + ore knowledge (Era 2) | Metal | about 6500 BCE hammering; smelting Era 2 |

Second tier (the combination is real but less clearly "two separate invention paths"):

| # | Entry | Branches |
|---|---|---|
| 12 | T7 Mass drive | T1 spear hunting + dogs T8 or fire F8 + terrain knowledge + dozens of people |
| 13 | Fi4 Net | R3 netting + sinkers (S1 or V6) + floats (V3 bark) |
| 14 | P4/P6 Acorn processing | P1 pounding + water + F10 hot stones or V5 watertight basket |
| 15 | B4 Skin boat | C7 sewing + W7 frame + seal oil or H6 tar |
| 16 | Sh6 Snow house | C8 clothing + F7 lamp + snow knowledge |
| 17 | P10 Cheese | A11 herds + V6 strainer pots + rennet (stomach) |
| 18 | C8 Tailored clothing | C7 sewing + C2/C3 tanning |
| 19 | A5/A8/A9 farming centres | A2 managed stands + local wild ancestor + P3/V6 processing + settlement |

---

## 18. GAPS: what I could not confirm

The sources are mostly Wikipedia summaries, a few news or museum pages, and a handful of primary pages. Several pages were summarised by a small model, so a number could be mis-extracted. Before locking any figure into the sim, check it against the original paper.

**Items in the brief I could not source at all (no page read, or the page lacked the fact):**
- Dates for friction fire (hand drill, plough, bow drill): none found; wood does not survive. Treat as unknown.
- Katanda harpoons (about 90 ka) and the Buya fishing evidence (about 125 ka) rest on one page each, or none.
- Brain-tanning and smoke-tanning prehistoric dates: only modern times found. Hoxne 400 ka "leather-working tools" is a single Wikipedia line, unchecked.
- Skin water bags and gut containers: no archaeological date.
- Snow house origin date, hide tent and sod house dates.
- First acorn-leaching site, chuño date, earliest smoking, salting, freezing or caching dates.
- Conifer pitch earliest date; the Königsaue (Germany) tar date (about 50 ka in my memory) is not on the page read; the Campitello date is also not tied on that page.
- Earliest blade production dates; Howiesons Poort backed pieces and early Levantine blades.
- Flint mining dates, depths and output; antler picks not confirmed.
- Old bead claims (100-142 ka, Skhul, Qafzeh, Bizmoune) and the Lion Cave (Eswatini) ochre mining date.
- Japan Kozushima obsidian voyage (about 38 ka) and the coastal "kelp highway" route into the Americas: pages not retrieved.
- Wool and sheep-fibre dates; Dolní Věstonice textile impressions (the 27 ka impressions are only in the NPR piece); Faiyum and Spirit Cave basketry.
- Near Eastern native copper (for example Çayönü) and the first smelting dates were left to Era 2.
- Xianren Cave cooking-residue details (only Wikipedia's summary of the pottery date was read).
- The Lake Yuncheng salt date.
- Sahel, West African and Ethiopian crop dates (the page gave none).
- Plains-specific details: pre-contact bison-hunting timeline, tipi use, Woodland-period pottery. Only Head-Smashed-In, travois, snowshoes and pemmican were covered.
- Pre-contact Saskatchewan or boreal-specific tech sets in general.

**Conflicts between pages (flagged inline; not resolved):**
- Oblazowa tusk boomerang: 40 ka (Boomerang page) versus about 30 ka in my notes.
- Mezhyrich dates: about 15 ka (Pit-house page) versus 18.3-17.8 ka for the largest structure (Live Science).
- Jericho mudbrick: about 9000 BCE (Mudbrick page) versus tower about 8300 BCE.
- Kuk Swamp: drainage about 9,000 years versus 10,000; banana and sugarcane dated in "years ago" on one page and in BCE on another.
- Dog domestication: about 17.4 ka (Erralla) versus 13,000 BCE (a different Wikipedia list).
- Chicken domestication: two dates in the same list.
- Dyed flax in Georgia: 34,000 BCE versus about 36,000 years ago on the same Textile page.
- Dufuna canoe: about 8,000 years versus 8500-8000 BCE.
- Squash at Guilá Naquitz: "at least 8,000 years" on the Cucurbita page, which does not give 10,000.
- Travois tracks at about 22 ka: single source, treated as unconfirmed.
- Madjedbebe 65 ka: disputed by a 2020 study.
- Neanderthal dental drilling at 59 ka comes from a 2026 study described on Wikipedia; I did not check the paper.

**Things I did not research because they belong elsewhere:**
- Group size, division of labour and leadership (covered in the prior doc).
- Disease and quarantine (prior doc).
- Metals, kilns, wheel, plough, writing (Era 2).

**Source quality note:** no entry here is based on a peer-reviewed paper read in full. If this document feeds a locked spec, the first items to check against primary sources are: the bow date (T4), pottery origins (V6), birch tar temperatures (H2), the 164 ka heat treatment date (S8), the 12 ka lime plaster date (F11) and the farming dates (A-chain).

---

## 19. Source list (pages read)

Wikipedia: [Oldowan](https://en.wikipedia.org/wiki/Oldowan), [Acheulean](https://en.wikipedia.org/wiki/Acheulean), [Levallois technique](https://en.wikipedia.org/wiki/Levallois_technique), [Upper Paleolithic](https://en.wikipedia.org/wiki/Upper_Paleolithic), [Pressure flaking](https://en.wikipedia.org/wiki/Pressure_flaking), [Birch bark tar](https://en.wikipedia.org/wiki/Birch_bark_tar), [Control of fire by early humans](https://en.wikipedia.org/wiki/Control_of_fire_by_early_humans), [Fire making](https://en.wikipedia.org/wiki/Fire_making), [Schöningen spears](https://en.wikipedia.org/wiki/Sch%C3%B6ningen_spears), [Spear-thrower](https://en.wikipedia.org/wiki/Spear-thrower), [Bow and arrow](https://en.wikipedia.org/wiki/Bow_and_arrow), [Trapping](https://en.wikipedia.org/wiki/Trapping), [Desert kite](https://en.wikipedia.org/wiki/Desert_kite), [Fish hook](https://en.wikipedia.org/wiki/Fish_hook), [Fishing net](https://en.wikipedia.org/wiki/Fishing_net), [Fish weir](https://en.wikipedia.org/wiki/Fish_weir), [Domestication of the dog](https://en.wikipedia.org/wiki/Domestication_of_the_dog), [Tanning (leather)](https://en.wikipedia.org/wiki/Tanning_(leather)), [Cordage](https://en.wikipedia.org/wiki/Cordage), [Basket](https://en.wikipedia.org/wiki/Basket), [Pit-house](https://en.wikipedia.org/wiki/Pit-house), [Longhouse](https://en.wikipedia.org/wiki/Longhouse), [Igloo](https://en.wikipedia.org/wiki/Igloo), [Pottery](https://en.wikipedia.org/wiki/Pottery), [Neolithic Revolution](https://en.wikipedia.org/wiki/Neolithic_Revolution), [Dugout canoe](https://en.wikipedia.org/wiki/Dugout_canoe), [Ochre](https://en.wikipedia.org/wiki/Ochre), [Obsidian](https://en.wikipedia.org/wiki/Obsidian), [Obsidian use in Mesoamerica](https://en.wikipedia.org/wiki/Obsidian_use_in_Mesoamerica), [Acorn](https://en.wikipedia.org/wiki/Acorn), [Quern-stone](https://en.wikipedia.org/wiki/Quern-stone), [Ohalo II](https://en.wikipedia.org/wiki/Ohalo_II), [Food preservation](https://en.wikipedia.org/wiki/Food_preservation), [Pemmican](https://en.wikipedia.org/wiki/Pemmican), [Prehistoric medicine](https://en.wikipedia.org/wiki/Prehistoric_medicine), [Trepanning](https://en.wikipedia.org/wiki/Trepanning), [Bone tool](https://en.wikipedia.org/wiki/Bone_tool), [Neanderthal](https://en.wikipedia.org/wiki/Neanderthal), [Bark canoe](https://en.wikipedia.org/wiki/Bark_canoe), [Ski](https://en.wikipedia.org/wiki/Ski), [Snowshoe](https://en.wikipedia.org/wiki/Snowshoe), [Sled](https://en.wikipedia.org/wiki/Sled), [Travois](https://en.wikipedia.org/wiki/Travois), [Textile](https://en.wikipedia.org/wiki/Textile), [Spindle whorl](https://en.wikipedia.org/wiki/Spindle_whorl), [Cheese](https://en.wikipedia.org/wiki/Cheese), [History of salt](https://en.wikipedia.org/wiki/History_of_salt), [Honey](https://en.wikipedia.org/wiki/Honey), [Lime plaster](https://en.wikipedia.org/wiki/Lime_plaster), [Mudbrick](https://en.wikipedia.org/wiki/Mudbrick), [Sibudu Cave](https://en.wikipedia.org/wiki/Sibudu_Cave), [Blombos Cave](https://en.wikipedia.org/wiki/Blombos_Cave), [Raqefet Cave](https://en.wikipedia.org/wiki/Raqefet_Cave), [Ötzi](https://en.wikipedia.org/wiki/%C3%96tzi), [Earth oven](https://en.wikipedia.org/wiki/Earth_oven), [Old Copper Complex](https://en.wikipedia.org/wiki/Old_Copper_Complex), [Head-Smashed-In Buffalo Jump](https://en.wikipedia.org/wiki/Head-Smashed-In_Buffalo_Jump), [Diepkloof Rock Shelter](https://en.wikipedia.org/wiki/Diepkloof_Rock_Shelter), [Border Cave](https://en.wikipedia.org/wiki/Border_Cave), [Boomerang](https://en.wikipedia.org/wiki/Boomerang), [Oil lamp](https://en.wikipedia.org/wiki/Oil_lamp), [Maize](https://en.wikipedia.org/wiki/Maize), [Domesticated plants and animals of Austronesia](https://en.wikipedia.org/wiki/Domesticated_plants_and_animals_of_Austronesia), [List of domesticated animals](https://en.wikipedia.org/wiki/List_of_domesticated_animals), [Rice](https://en.wikipedia.org/wiki/Rice), [Potato](https://en.wikipedia.org/wiki/Potato), [Cucurbita](https://en.wikipedia.org/wiki/Cucurbita), [Bottle gourd](https://en.wikipedia.org/wiki/Bottle_gourd), [Jericho](https://en.wikipedia.org/wiki/Jericho), [Göbekli Tepe](https://en.wikipedia.org/wiki/G%C3%B6bekli_Tepe), [Kuk Swamp](https://en.wikipedia.org/wiki/Kuk_Swamp), [Microlith](https://en.wikipedia.org/wiki/Microlith), [Natufian culture](https://en.wikipedia.org/wiki/Natufian_culture), [Pre-Pottery Neolithic A](https://en.wikipedia.org/wiki/Pre-Pottery_Neolithic_A), [Çatalhöyük](https://en.wikipedia.org/wiki/%C3%87atalh%C3%B6y%C3%BCk), [Jōmon period](https://en.wikipedia.org/wiki/J%C5%8Dmon_period), [Franchthi Cave](https://en.wikipedia.org/wiki/Franchthi_Cave), [Madjedbebe](https://en.wikipedia.org/wiki/Madjedbebe), [Flint mining](https://en.wikipedia.org/wiki/Flint_mining), [Jerimalai](https://en.wikipedia.org/wiki/Jerimalai), [Wallacea](https://en.wikipedia.org/wiki/Wallacea), [Shanidar Cave](https://en.wikipedia.org/wiki/Shanidar_Cave), [Kuahuqiao site](https://en.wikipedia.org/wiki/Kuahuqiao_site), [Mesolithic](https://en.wikipedia.org/wiki/Mesolithic), [Star Carr](https://en.wikipedia.org/wiki/Star_Carr), [Kayak](https://en.wikipedia.org/wiki/Kayak), [Umiak](https://en.wikipedia.org/wiki/Umiak), [Hafting](https://en.wikipedia.org/wiki/Hafting), [Reed boat](https://en.wikipedia.org/wiki/Reed_boat), [Prehistory of Australia](https://en.wikipedia.org/wiki/Prehistory_of_Australia), [Budj Bim](https://en.wikipedia.org/wiki/Budj_Bim).

Other: [UF news on lice and clothing](https://archive.news.ufl.edu/articles/2011/01/uf-study-of-lice-dna-shows-humans-first-wore-clothes-170000-years-ago.html), [Archaeology magazine on Denisova needle](https://archaeology.org/news/2016/08/23/160823-denisova-cave-needle/), [NPR on Neanderthal cord](https://www.npr.org/2020/04/10/828400733/the-oldest-string-ever-found-may-have-been-made-by-neanderthals), [University of Oregon on Fort Rock sandals](https://pages.uoregon.edu/connolly/FRsandals.htm), [Live Science on Mezhyrich](https://livescience.com/archaeology/18-000-years-ago-ice-age-humans-built-dwellings-out-of-mammoth-bones-in-ukraine), [Koch and Schmidt 2021 birch tar](https://link.springer.com/article/10.1007/s12520-021-01352-x), [Métis Museum hide tanning](https://www.metismuseum.ca/media/document.php/149159.Hide%20Tanning.pdf), [Outdoor Life brain tanning](https://www.outdoorlife.com/blogs/survivalist/2011/11/survival-skills-brain-tanning-hides/), [The Past on experimental archaeology](https://the-past.com/feature/testing-times-examining-insights-from-experimental-archaeology), [PA Historical Commission dugout experiment](https://pahistoricpreservation.com/experimental-archaeology-the-historical-and-museum-commission-building-dugout-canoe/), [Nature, Weyrich et al. 2017](https://www.nature.com/articles/nature21674).
