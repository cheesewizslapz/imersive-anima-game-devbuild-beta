# Canon audit: names, labels and IDs (area x-names)

Date: 2026-10-28. Read-only audit. No canon file was edited.
Scope: display names, retired labels, name clashes, ID schemes and region tags across canon chapters 00-60, sources dated 2026-10-16 or later, and data/.
Paths are relative to `docs/review/full-game-design/` unless they start with `studio/`, `docs/specs/` or `game/`.

Order: critical (none), then major, then minor.

---

## 1. A level 62-70 wilderness boss is placed in the starting country (R01)
Type: data-mismatch. Severity: major.

What is wrong:
W06 Veyrusk (Glassback) belongs in the human-ruin expedition, which is R06 at levels 62-70. But placements.csv puts it at (510, -9.1, 1810), tagged R01. That is about 500 m from the level 18-25 Tervuun hunt W01, inside or next to the starting area now being rebuilt. If the placement data is used as written, a level 62-70 boss lands near the homestead.
Smaller label issues: the region column in placements.csv looks like nearest-anchor output. So W01 (18-25) is tagged R01, though R01 covers levels 1-17. S79, which sends the player to the Tervuun hunt, is tagged R02. W03 is tagged R07 but canon says Confluence basin uplands (R03). W08 is tagged R05, though its far-west spot fits R08.
Not a problem: Tervuun's creatures.csv level of 30 is its material-band ceiling (band x 10, as for every creature), not a rival level.

Evidence:
- `sources/2026-10-16-Dungeons-Bosses-and-Local-Work.md` (around line 70), W06: "Discover in the human-ruin expedition; challenge around 62-70".
- `data/placements.csv` W06: "Veyrusk,510,-9.1,1810 ... [62, 70],wilderness boss,R01".
- `data/creatures.csv` CR012 Veyrusk: region R06.
- `data/placements.csv` W01 Tervuun: "376,-34.5,1322 ... [18, 25] ... R01".
- `data/placements.csv` W03 Osvarek R07 vs `data/creatures.csv` CR023 R03; W08 Vaelkir R05 vs CR015 R08.
- All placements are marked "designer candidate" with collision_verified False, so they are provisional.

Suggested fix:
Move W06's placement onto R06 ruin ground. Hand-set or recompute the region tags of W01, W03 and W08 from the source record, not from the nearest anchor. Align S79's region with W01. Add a check that every placed boss's level window fits its region's level range.

---

## 2. Two different items share the display name "Zharal Leather"
Type: data-mismatch. Severity: minor.

What is wrong:
M_HUNTING_08 (hide, level 71, value 608) and MAT_08_LEATHER (crafted leather, value 1280) are both named "Zharal Leather". It is the only duplicate display name in items.csv.
Cause: build_native_naming.py line 44 maps "Ash Leather" to "Zharvak Leather" (after creature CR017 Zharvak). The Fiber/Cloth/Leather loop on lines 62-63 then overwrites that with the band-8 crafting prefix "Zharal".
The bad name has spread to native_resource_names.csv (NAME_M_HUNTING_08), ch03 (Hunting row), asset_requirements, hud_item_projection, production_asset_register, skill_level_book and skill_unlocks (csv and json), and to game/data/canon/items.json and skill_level_book.json.
Related: MAT_08_PROTEIN is "Zharal Field Cut" (items.csv line 1093). In bands 1-7 the protein takes the first word of that band's hunting product, so it should probably be "Zharvak Field Cut".

Evidence:
- `data/items.csv` line 129: "M_HUNTING_08,Zharal Leather,hide,71,608".
- `data/items.csv` line 929: "MAT_08_LEATHER,Zharal Leather,leather,1,1280".
- `build_native_naming.py` line 44: HUNTING list authors "Zharvak Leather".
- `build_native_naming.py` lines 62-63: loop maps word + " Leather" to the crafting prefix.
- `03-Items-Crafting-and-Economy.md` Hunting row lists "Zharal Leather".

Suggested fix:
Rename M_HUNTING_08 to "Zharvak Leather" and MAT_08_PROTEIN to "Zharvak Field Cut" in every copy above. Stop the leather suffix loop from overriding the HUNTING mapping. Add a unique-display-name check to items.csv.

---

## 3. Hunting hides are named after creatures that do not exist, or whose band does not match
Type: data-mismatch. Severity: minor.

What is wrong:
Four of the ten hunting products are named after animals with no creature record: Kelvran (band 2), Kharusk (3), Lysarel (4) and Zharal (8, see finding 2). The band 2-5 Field Cut and Trail Meal food rows reuse those names. Three more disagree with the creature's material_band:
- Veshuk Scale is band 5, but CR024 Veshuk is band 6.
- Esharu Flight Filament is band 9 from R09, but CR019 Esharu is band 8 in R10.
- Vaelkir Carapace is band 10 from R11, but CR015 Vaelkir is a band-8 bird in R08 and has no carapace.
Each row's own description says the product must match the creature record.
Hunting still works in levels 1-40: R02 has band-matched families (Varesh and Khorvask at band 2, Oruveth at band 3, Vharok and Vareshan at band 4). Only the product names are wrong. Ch33 keeps words like "hide" free, so this is a rename, not new fauna.

Evidence:
- `data/native_resource_names.csv` NAME_M_HUNTING_02/03/04: "Kelvran Hide", "Kharusk Hide", "Lysarel Pelt".
- `data/creatures.csv`: 25 families, none named Kelvran, Kharusk, Lysarel or Zharal.
- `data/native_resource_names.csv` descriptions: "Source anatomy, lawful handling and habitat must match the creature record".
- `data/creatures.csv` CR024 Veshuk band 6; CR019 Esharu band 8, R10; CR015 Vaelkir band 8, R08.
- `03-Items-Crafting-and-Economy.md`: "Hunting yields two hide units and one cooking-compatible protein".

Suggested fix:
Cheap route: rename the band 2-4 and band 8 hides and meats after existing families in the right band. Re-band or re-source Veshuk, Esharu and Vaelkir rows; give Vaelkir a feather or quill product and take the band-10 carapace from a shelled creature. Alternative: name new ordinary wildlife (the 2026-10-27 "wild cousins" could fill bands 1-4).

Question for Tyler: Should bands 2-4 hides come from new forest wildlife you name, or be renamed after existing creatures?

---

## 4. Retired creature labels still appear in player-facing quest, room and prose text
Type: contradiction. Severity: minor.

What is wrong:
Ch33 says new dialogue, labels and creature displays use the new names. But build_native_naming.py only replaced exact catalogue keys (for example "Quarry Mauler", "Ash Kilnback"), so short, plural and lowercase forms survived. They are in quest objectives, dungeon rooms, prose and companion text, in both CSV and JSON copies.
The v4.3 stage scripts copied "Mauler" into S78's objective, but note it at stage_scripts_side.json line 6, so the build team knows. This is a mechanical cleanup, not a design conflict.

Evidence:
- `33-Native-Names-and-Materials.md` (around line 21): "New dialogue, item labels and creature displays use the new name".
- `data/side_quests.csv` S78 and `08-Campaign-and-Side-Quests.md` line 888: "overcome its dangerous occupants and Mauler".
- `data/opening_scenes.csv` OPN11: "confront the Mauler".
- `32-Opening-Campaign-Continuity.md` line 118: "The Mauler's defeat gives useful materials" (also lines 517, 520).
- `data/main_quest_stages.csv` MQ18_02 and ch08 line 231: "defeat its great plated kilnback".
- `data/dungeon_rooms.csv` D12_ROOM03 room name "Kilnback Basin" (also ch18 line 213).
- `07-Creatures-and-Companions.md` line 24: Zharveth eats "Kilnback young"; line 37 and `data/companions.csv` COMP04: "A rescued young kilnback".
- `data/dungeon_rooms.csv` D04_ROOM02: "Clear Vent Striders from the approach".
- `32-Opening-Campaign-Continuity.md` line 527: "introduces Bracken-Tusks territory".
- `24-Conversation-State-and-Care.md` line 65: "Beastkeeping eleven for brushrunners or twenty-one for newts" (also "ripple-newt").
- `build_native_naming.py` lines 66-68: replace() matches only full labels.
- `game/data/campaign/stage_scripts_side.json` line 5093 carries "Mauler"; line 6 notes it.

Suggested fix:
One mechanical pass: Mauler to Khorvask (CR003), kilnback to Zharvak (CR017), Vent Strider(s) to Zhessik, Bracken-Tusk(s) to Tervuun, brushrunner(s) to Ruvashi, newt / ripple-newt to Ilurin. Rename D12_ROOM03 but keep its ID. Link Ashshell (COMP04) to CR017 Zharvak. Then fix the v4.3 S78 objective. Add a validator that searches every chapter and data file for each former label, its parts, plurals and lowercase forms. Where the player has not yet identified a species, ch33's "unidentified large excavator" style can stand in.

---

## 5. Ch22 still uses the retired Earth metal names
Type: contradiction. Severity: minor.

What is wrong:
Ch22 line 7 still uses copper, bronze, iron, quartzsteel and ironwork. Ch33 replaced these with native names by item ID, and ch59 says not to bring Earth ore names back. Ch22 is the only design chapter left with them.

Evidence:
- `22-Material-Uses-and-Service-Economy.md` line 7: "Bronze work additionally needs earlier copper."
- Same line: "Tempered iron and quartzsteel retain one ironwork input."
- `data/native_resource_names.csv`: Copperwork M_SMITHING_01 = Veyrite Stock; Bronzework M_SMITHING_02 = Neralith Stock; Ironwork M_SMITHING_03 = Kharzite Stock; Tempered Ironwork M_SMITHING_04 = Tempered Osvyrite Stock; Quartzsteel M_SMITHING_06 = Shaerite Stock.
- `59-Claude-Continuation-and-Visual-Pilot.md` line 127: "Do not reintroduce Earth willow/ore names".

Suggested fix:
Rewrite line 7 as: "Neralith Stock work also needs earlier Veyrite Stock. Tempered Osvyrite Stock and Shaerite Stock keep one Kharzite Stock input." Optionally add the item IDs.

---

## 6. Ch28 still names the retired "western hold"; the first lake city is located by it
Type: contradiction. Severity: minor.

What is wrong:
Ch28 was not updated after ch50 and the settlements.csv revision. Its heading still says "Western hold and refuge" and claims the lower hold stays at its landmark. Ch50 retired that hold; SET08 is now the Dragonite ridge homes at P17. Ch28's "Stillwater visitor district" also does not match SET04. Both stale labels come from build_settlements.py lines 16 and 20.
Wording only: ch47, P14, CITY_STILLWATER and GAP01 place the first Fish-folk city "south of the western hold". Ch50 line 25 confirms the lake does not move, so this is a stale reference, not a placement conflict.

Evidence:
- `50-Dragonite-Ridge-Homeland.md` line 3: "supersedes the compact western hold footprint down by the lake".
- `28-Settlements-and-Service-Blockouts.md` line 104: "Western hold and refuge"; text: "The lower hold remains at its existing landmark".
- `28-Settlements-and-Service-Blockouts.md` line 50: "Stillwater visitor district" vs `data/settlements.csv` SET04 "Stillwater stilt town and hidden lake city".
- `47-Fishfolk-Hidden-Lake-Cities.md` line 3: "The first uses the lake south of the western hold".
- `data/placements.csv` P14 and `data/underwater_cities.csv` CITY_STILLWATER: "below the western hold".
- `50-Dragonite-Ridge-Homeland.md` line 25: "Stillwater remains in its selected lake farther south".

Suggested fix:
Rename ch28's headings to match settlements.csv and point its Dragonite section at P17 / P07. Fix the labels in build_settlements.py so a rebuild does not bring them back. Describe P14/P15 by coordinates or a surviving landmark.

---

## 7. Story speakers with no actor record (King Durrak, Salarn, Ashkarath, Neravel locals); speaker fields mix names and IDs
Type: gap-missing. Severity: minor.

What is wrong:
The 2026-10-16 sources give King Durrak a story role: he resists opening the lower workings and authorises dwarven negotiators. He has no npcs.csv row, while the elven rulers do (NPC201 Oren, NPC202 Saelin). The MQ12 card names only Brannoch and has no permission step.
Salarn and Ashkarath speak in main_scene_lines.csv but have no speaker or actor record anywhere.
Ch47 leaves the Neravel quaykeepers and caretakers unnamed on purpose; they only lack speaker IDs.
Speaker fields are inconsistent: dialogue_lines and lake_city_dialogue mostly use NPC IDs, main_scene_lines and ambient_exchanges use display names, and the opening tables use ROLE_ tokens.

Evidence:
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` line 186: "King Durrak resists opening the dangerous lower workings".
- `sources/2026-10-16-Campaign-Player-Review-and-Interview.md` line 25: "The elven rulers and Durrak authorize negotiators".
- `08-Campaign-and-Side-Quests.md` MQ12 card (lines 148-160): only Brannoch named.
- `data/main_scene_lines.csv` speaker column: "Mother Sentinel", "Salarn", "Ashkarath".
- `data/lake_city_dialogue.csv`: "Neravel quaykeeper", "Neravel caretaker".

Suggested fix:
Add an NPC row for King Durrak (R07) and a Durrak permission beat to MQ12. Add actor IDs for Salarn (both manifestations) and Ashkarath, and generic role IDs for the Neravel speakers. Pick one speaker-ID convention for all dialogue tables. Not needed before level 40.

---

## 8. The human parent "Vessa Varn" shares a name with the historical gnome engineer Vessa; family roles note is stale
Type: contradiction. Severity: minor.

What is wrong:
The human family's default Other parent is Vessa Varn. The 2026-10-16 history has Vessa, the gnome engineer who designed Mother and left the lair repair record the player later finds. For human players, lore about "Vessa's records" reads ambiguously. It is a shared first name, not a reused NPC, so the "do not reuse" rule is not broken. Maer (historical envoy) and Maren (NPC014) are also close.
Separately, opening_family_roles.csv still says "names remain to be selected" for all four roles, although ch32 and opening_family_cast.csv chose them. build_opening_continuity.py line 44 still writes that note.
Not raised: Tobin / Tovin / Tovren / Torren and similar pairs are ordinary fantasy-name likeness with no shown confusion.

Evidence:
- `32-Opening-Campaign-Continuity.md` line 50: Human "Anel Varn | Vessa Varn".
- `sources/2026-10-16-World-History-to-Game-Opening.md` line 265: "Vessa, a gnome engineer"; line 485 the repair record.
- `06-Peoples-NPCs-and-Dialogue.md` line 384: "Vessa is a gnome engineer whose work redirects wagons".
- `data/opening_family_roles.csv` lines 2-5: "names remain to be selected".
- Ch32 calls the family names "editable character details".

Suggested fix:
Rename the editable default Vessa Varn and update ch32, opening_family_cast.csv/json, npcs.csv/json, asset_requirements and production_asset_register together. Optionally rename Maren or Maer. Fix the stale note and its generator line.

---

## 9. Goblins appear in quests, a dungeon and a road, but have no origin in the lore
Type: gap-missing. Severity: minor.

What is wrong:
npcs.csv uses people values not in peoples.csv: Goblin, Construct, Little Sentinel, Gnome. Canon already covers gnomes and Sentinel constructs as non-playable inhabitants. Goblins are the only gap. They occupy D08 / MQ12 passages, give quests S45-S50 (Snig, NPC028), and name a Mistwood road (ROAD19 "goblin door"). Ch16 never says where they come from. They are not in its historical chain, its ancestry-records list, or its list of things left deliberately unknown.

Evidence:
- `data/npcs.csv` NPC028 Snig, people "Goblin".
- `18-Dungeon-Rooms-and-Attack-Timelines.md` line 135: "Goblins outside that crew have neutral routes."
- `sources/2026-10-16-Story-Levels-Forty-to-Eighty.md` line 192: "Goblins occupy some passages".
- `16-Lore-Continuity-and-Knowledge.md` lines 15, 27, 45, 57: no goblins.
- `01-Game-Rules.md` line 9: "Gnomes are living inhabitants and ancestral relatives of dwarves".

Suggested fix:
Get a one-line goblin origin from Tyler for ch16, or list it as deliberately unexplained at line 57. Optional: a short "other inhabitants" note (gnome, goblin, Sentinel constructs) beside peoples.csv.

Question for Tyler: Where do goblins come from, in one line, or should they stay a mystery for now?

---

## 10. Some animals have a role but no species: Bartle's pack animal, the wild drakes, and companions Tessik, Ashshell and Glasswing
Type: gap-missing. Severity: minor.

What is wrong:
Bartle's recurring pack animal (MQ02_01, ch32 line 76) is never given a species. The likely fit is MOUNT01 Tharuun, R01, "calm around wagons", but canon never says so. The "wild drake" shelf at ISLAND_13 has no creature row. COMP02 Tessik, COMP04 Ashshell and COMP05 Glasswing have family "Unique or non-breeding helper", while COMP01 and COMP03 name species. This matters now because Bartle's animal is modelled in the opening build.
Not a conflict: "Glasswing" as a personal name and island name is allowed by ch33's rule that established names stay. Its overlap with the retired mount label "Glasswing Courser" is only a confusion risk. The "kilnback" wording in Ashshell's text is covered in finding 4.

Evidence:
- `32-Opening-Campaign-Continuity.md` line 76: "He is holding his frightened pack animal".
- `data/opening_asset_deliveries.csv` DELIVERY_BARTLE: "safe recurring native pack animal".
- `data/flight_training_landings.csv` LANDING_ISLAND_13: "A separate wild-drake resting shelf".
- `data/companions.csv` COMP05 Glasswing family "Unique or non-breeding helper".
- `data/native_mount_names.csv`: Ilyvar former label "Glasswing Courser".

Suggested fix:
Bind Bartle's animal to a canon species (Tharuun is the obvious choice). Link Ashshell to CR017 Zharvak. Give the drakes and Tessik / Glasswing a creature row or a stated family.

Question for Tyler: Is Bartle's pack animal a Tharuun, the calm wagon grazer, or something else?

---

## 11. No naming list yet for ambient plants, animals and scenery, or for the new wild cousins
Type: gap-missing. Severity: minor.

What is wrong:
OQ 43 already plans "names and info for every object" in step 4, and OQ 44 already tracks the missing Velluun records. That part is known. What is new: OQ 43 does not say whether non-gatherable scenery is in scope. That covers the pilot forest's fronds and spires, moss boulders, the planned food-chain animals, and the 2026-10-27 wild cousins of Velluun and Ruvashi. None have IDs or native names, and the wild cousins are not in OQ 44.

Evidence:
- `docs/specs/rebuild/STEP1-REVIEW.md` line 11: "every object needs a name and info".
- `studio/DECISION-LOG.md` 2026-10-27: "a small card opens with the native name".
- `studio/DECISION-LOG.md` 2026-10-27: "The tame Velluun and Ruvashi get bigger, shaggier wild cousins".
- `33-Native-Names-and-Materials.md` line 27: naming "does not substitute for the remaining detailed creature and plant art pass".

Suggested fix:
Add one line to OQ 43 saying whether scenery and wild cousins are in scope. Add the wild cousins to OQ 44's to-do list. Before the 30 x 30 m corner is dressed, draft an "ambient life and objects" table in docs/specs/ (ID, native name, one-line info, gatherable or not), check it against the name registry (finding 13), and have Tyler approve it in one batch.

Question for Tyler: Should agents draft names and one-line info for the forest's plants and animals for you to approve?

---

## 12. "Ruvashi" (pet, farm animal, hide, first boss) and the mount "Varushi" are anagrams, both met early in R01
Type: player-experience. Severity: minor.

What is wrong:
Creature CR001 Ruvashi and the first ground mount MOUNT08 Varushi (renamed from "Roadwalker") use exactly the same letters. Both are in R01 and both are met in the opening levels, with the same NPC (Nalo: MQ03 keeper chain and QRIDE01 "Prepare a willing Varushi"). Players will likely mix them up in quest text and the HUD.
Not a conflict: canon deliberately keeps one species as livestock and also hunts it lawfully (the cattle pattern). But the 2026-10-27 wild cousin still has no name; if it gets one, the band-1 hide, meat and the D13 boss could point at it.

Evidence:
- `data/creatures.csv` CR001 Ruvashi, R01.
- `data/mounts.csv` MOUNT08 Varushi, R01.
- `data/dungeons.csv` D13 boss_name "Rootwarden Ruvashi".
- `data/items.csv` M_HUNTING_01 "Ruvashi Hide"; MAT_01_PROTEIN "Ruvashi Field Cut".
- `studio/DECISION-LOG.md` 2026-10-27: "farm animals = tame Ruvashi".

Suggested fix:
Rename Varushi (a mount label, not a Tyler-confirmed name). Optionally name the wild cousin and point M_HUNTING_01, MAT_01_PROTEIN and D13 at it.

Question for Tyler: Should the wild Ruvashi cousin get its own name, so hides and meat do not come from your farm animal?

---

## 13. Names across categories are one letter apart, which works against ch33's "see a name and a role" goal
Type: player-experience. Severity: minor.

What is wrong:
The native names were built from one shared syllable bank, so several pairs in different categories differ by one letter. This clashes with ch33's aim that players read a role from a name without a glossary.
Limits: the ch32 family names are editable and each playthrough shows only one household. "Thaelun Breath" borrows the tree's name on purpose. Velluun, Tharuun and Ruvashi are Tyler-confirmed (2026-10-27) and should not be rename targets.

Evidence:
- `33-Native-Names-and-Materials.md` line 7: "see a name and a role, not have to memorize a glossary".
- Forage Soravel vs Dragonite parent Koravel; timber Veshura vs parent Veshara (ch03, ch32).
- Crop Eshavel vs NPC Ishavel Rin; creature Esharu vs parent Eshara vs gem Eshyra.
- Creature Zharvak (CR017) vs "Zharvek Stone" (MAT_08_STONE); timber Kharven vs Kharvel kit.
- Timber Druvak vs creatures Druvok (CR013), Druvoth (CR014) and MAT_07 "Druveth".
- Mount Orushai vs Orushan Assembly Kit; Aelush Clay vs Velush Clay.

Suggested fix:
Keep one name registry (a CSV of every display name) with an edit-distance check that flags new names one letter apart in different categories. Offer renames only for pairs met in levels 1-40 and for family defaults, and let Tyler approve them in one batch.

Question for Tyler: May agents propose renames for clashing names, for you to approve in one batch?

---

## 14. Most capitals and homelands have only descriptive placeholder names
Type: gap-missing. Severity: minor.

What is wrong:
No proper names exist for the elven World Tree city (SET05), the dwarven East Range capital (SET07; the Great Gate is only its entrance), the orc fire-country city (SET09), the Dragonite ridge homes (SET08) and the Sentinel cradle (SET06). Neravel is still provisional. The first lake city's hidden name is "Stillwater", which is also region R04, faction FAC02 and MQ09, so ch47's reveal shows nothing new. Asgard, Old Crown Ford, Lantern Depot and Confluence are named. Not needed for levels 1-40; the relevant reveals come at level 45 or later.

Evidence:
- `data/settlements.csv` SET05 "Elven first-city and root streets"; SET07 "East Range civic interior"; SET09 "Fire-country hold".
- `46-Settlement-Scale-and-Asgard-Revision.md` line 5: "provisionally Neravel".
- `data/underwater_cities.csv` CITY_STILLWATER name "Stillwater"; `data/factions.csv` FAC02 "Stillwater Stewardship".
- `47-Fishfolk-Hidden-Lake-Cities.md` line 22: player sees stilt streets, "not the submerged-city name".

Suggested fix:
Before story work past level 40, run one naming pass with Tyler for the five capitals and both lake cities, and confirm Neravel.

Question for Tyler: Name the elven, dwarven, orc and Dragonite cities now, or wait until past level 40?

---

## 15. Dungeon bosses D01-D12 have no individual names, and two species are dungeon bosses twice
Type: gap-missing. Severity: minor.

What is wrong:
Only D13-D16 (2026-10-18) fill boss_name, for example "Quay Zhesvara". D01-D12 name only the species by ID. Reusing a species is intended (ch07 treats creatures as families, and wilderness rows say a repeat is a "different individual"). But CR007 is the boss of D04 and D14, and CR017 of D12 and D15, so without names or variant looks these fights may feel repeated. The room name "Cooling Shelf" is used in both D04 and D12.
Not a finding: S57 "The Hoard Below" matches D09 on purpose ("Expand as D09").

Evidence:
- `data/dungeons.csv`: D01-D12 boss_name empty; D14 "Quay Zhesvara".
- `data/dungeons.csv` D04 / D14 boss CR007; D12 / D15 boss CR017.
- `data/dungeon_rooms.csv` D04_ROOM01 and D12_ROOM02 both "Cooling Shelf".

Suggested fix:
Give D01-D12 bosses individual names in the D13-D16 style (title plus species). Make repeated species differ in title and look. Rename one "Cooling Shelf".

---

## 16. Two opening ID families, OPN## and OPEN##, look alike and share numbers; island alias is off by one
Type: build-plan. Severity: minor.

What is wrong:
OPN01-20 are narrative scenes and OPEN01-17 are build beats. The prefixes look almost the same and the numbers overlap: OPEN06 is the evening meal, OPN06 is Bartle's animal. The data already links them (source_scene column), and ch32 line 90 explains why OPN06 plays after OPN07. So this is a readability hazard, not a broken link. Separately, islands.csv ISLAND_12 has design_id I13 and ISLAND_13 has I14, with no explanation.

Evidence:
- `data/opening_build_beats.csv` OPEN06: "Choose the evening meal" (source_scene OPN03).
- `data/opening_scenes.csv`: OPN07 First supper listed before OPN06.
- `32-Opening-Campaign-Continuity.md` line 90: "Its stable scene ID is OPN06".
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md`: "The opening plays OPEN01-17 to Dena's inn".
- `data/islands.csv` ISLAND_12 design_id I13.

Suggested fix:
Add one line to ch44 and ch56: OPEN beats map to OPN scenes via source_scene, and OPN numbers are not play order. Document or drop the I## island alias. Renaming is not needed.

---

## 17. Display names have lost their possessive apostrophes, so one place is spelled two ways
Type: data-mismatch. Severity: minor.

What is wrong:
The data spells the same dungeon two ways: "Childrens Forge" and "Children's Forge". Other display names also lost apostrophes. Quest titles such as "The Hermit's Borrowed Kettle" keep theirs, so the data is inconsistent.
Not a finding: "Fish-folk" is spelled consistently in display text. "Fishfolk" only appears in the ch47 filename and an image filename.

Evidence:
- `data/dungeons.csv` D11 and `data/gravesite_candidates.csv`: "Childrens Forge".
- `data/main_quest_stages.csv` MQ16_02 and `data/side_quests.csv` S92: "Children's Forge".
- `data/islands.csv`: "Kites Rest", "Menders Perch", "Surveyors Error" (also flight_training_landings.csv).
- `data/opening_scenes.csv`: "Bartles dependable animal", "Nells place"; `data/opening_objects.csv`: "Bartles marked road cargo".
- `living_world_location_coverage.json`: "Dena Marrs road-side inn".

Suggested fix:
Restore apostrophes in display-name fields and in the generator scripts that write them. Keep IDs unchanged.

---

## 18. The rebuild TARGET uses "wolf", which canon renamed
Type: other. Severity: minor.

What is wrong:
TARGET.md's readability example uses "a wolf's wind-up". Canon has no wolves; the old Lantern Wolf is now Varesh (CR002). Cosmetic, but the rebuild docs should use canon words.
Not conflicts: "Teral Concord" is only a HUD mockup's working name. The 2026-10-27 void-glass decision already limits itself to ch38's UI look, so in-world Sentinel void-glass (ch19, SET06) stays.

Evidence:
- `docs/specs/rebuild/TARGET.md` line 24: "a beautiful fog bank that hides the trail and a wolf's wind-up".
- `data/creatures.csv` CR002 Varesh, former draft label "Lantern Wolf".
- `studio/DECISION-LOG.md` line 39: change "overrides only the look part of ch38".

Suggested fix:
Change the example to "a Varesh's wind-up". When ch38 gets its theme note, add "UI skin only; in-world void-glass unchanged".

---

## Coverage note

Read in full: ch33, ch06, ch07, ch16, ch47; ch03 top 40 lines with the full skill-family table; ch22 opening; ch32 lines 1-130 plus search hits; ch28 headings and western-hold section; ch05 region table. Rebuild specs START-HERE-NEXT-SESSION, TARGET, STEP1-REVIEW and tyler-feedback; studio/DECISION-LOG.md; OPEN-QUESTIONS.md; build_native_naming.py.

Data read row by row: native_creature_names, native_mount_names, native_resource_names (300 rows), creatures, mounts, companions, npcs, peoples, classes, regions, settlements, underwater_cities, islands, dungeons, wilderness_bosses, placements (W rows), main_quests, side_quests (givers, S78, S79), opening_scenes, opening_build_beats, opening_family_cast, opening_family_roles, items (names and duplicates).

Scripted scans over all 61 chapters, 34 source files and all data CSVs: every former draft label (plural, lowercase, partial); about 80 Earth species and mineral words; one-edit near-duplicate names; exact display-name collisions across 25 tables; ID integrity of every ID-shaped token (no dangling IDs found); quest and dungeon headings vs data titles (all match); speaker columns vs npcs.csv. Also searched game/data and the pilot data for retired names; only "Mauler" leaked into the v4.3 stage scripts.

Only searched, not read in full: chapters 08, 09, 12-15, 17-21, 23-27, 29-31, 34-46, 48-60; the sources files; large tables (recipes, skill_level_book, asset_requirements, dialogue_lines).

Deliberately not raised: Asgard / Asgardian (Tyler-confirmed 2026-10-16; ch33 keeps established names); Valyrian and Tolkien reference names (reference only); items already in OQ 39 and OQ 44. Findings 1 and 3 overlap the level-placement and economy areas but come from name and ID mismatches. Merged: the kilnback companion and room points from the species-gap finding now sit in finding 4.
