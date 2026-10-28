# Open questions (inside canon only)
Canon = `docs/review/full-game-design/` (see AGENTS.md > Canon). Conflicts with older history docs are not listed here; canon wins.

## Closed 2026-10-19 by the canon rule
The 11 earlier items were canon vs older history, so canon's answer stands: 7 classes; 17 general skills (levels 1–100); level cap 100 for Arc One's region, raised in Arc Two; up to 2 active companions; functional, swappable weapon gems; investigation starts at level 40; peace lasted 500 years; the chapter-36 ending; orange warrior is Tyler's personal character and benchmark, not the universal template; loot = WoW-style distribution plus Diablo IV-style item structure; Dragonite and orc origins per chapter 59. Analysis: [docs/decisions/2026-10-19-open-questions-1-to-11.md](docs/decisions/2026-10-19-open-questions-1-to-11.md).

## Still open (gaps found while checking)
1. **Skill data migration:** the game prototype has 9 skills on a 1–99 curve; canon has 17 skills on 1–100. Plan the migration before saves depend on it.
2. **First-mount affordability:** the old level-20 investigation used to pay for the first mount; with the investigation at 40, what pays for it?
3. **Ending in a shared world:** how a killed final villain fits repeatable content and players at different chapters (per-player story phases vs a world event).
4. **Creature source files:** name the one authoritative source file for the dragon and the demon (the demon uses `arm_warrior_skullmask`); the current exports have no skins or animation clips.
5. **Pilot representative character:** canon asks for "one representative character"; the pilot uses a grey reference body. Pick it (orange warrior benchmark vs a creator-preset person).
6. **Pilot checkpoint 28 clash (process, not canon):** two pieces of work both call themselves checkpoint 28: (a) tree work face moved onto the measured bark + assisted step-in, unsealed, in the master pilot folder; (b) hip/torso weight for the swings, tested, in an isolated copy with a port bundle in Backups (journal/2026-10-19-pilot-hip-torso-weight.md). A jungle-ambience spec also uses the number. Options: A) seal (a) as 28 first, then port (b), rerun every gate on the master (strike points move, so numbers change) and seal as 29; B) port (b) first as 28, then (a) reruns against it as 29; C) merge both and seal once. Recommendation: A. The work face changes where strikes land, and (b)'s body motion should be tuned against the final strike points, not the old ones; C mixes two unproven changes, against the one-change-at-a-time rule. Renumber the ambience spec to whatever comes next. Needs Tyler; it also needs someone at the PC to see if (a) is finished.

## Weapon, skill and tool handling (added 2026-10-19 from `docs/research/2026-10-19-weapon-skill-tool-handling-data.md`)
Source: that report (read its cards before acting). Every row is inside canon or a gap canon does not cover. Tyler decides. **Provisional default** = what an agent may use meanwhile so work is not blocked; label it "PROVISIONAL (OQ n)" in the journal, keep it as data (not baked into many assets), and change it freely once Tyler rules.

### Conflicts (C1-C5)
7. **C1 Longsword vs arming sword.** Canon Longsword is one-handed; a historical longsword fits the Greatblade. Options: keep the name and build to arming-sword proportions, or rename the form. Cost of renaming later: every item, skill and doc string. Provisional default: keep name, build to ~0.95 m total (band 0.86-1.05).
8. **C2 Anima Tending.** Canon 02 defines it as pressure, bypass and fitting maintenance, not plant or creature care. Options: pressure-gauge analogue (follows canon) or change canon. Provisional default: follow canon.
9. **C3 Living Focus shape.** Canon: two-handed, staff numbers, shape unstated. Options: (a) bough-staff, (b) cradled heart/seed, (c) bound creature on a branch. A perched pet is stow/idle flavour only. Recommendation: (a), cheapest (reuses staff clips, one small extra skeleton). Provisional default: (a).
10. **C4 Bow vs crossbow aim axes differ.** Recommendation: code reads named `Muzzle` / `ArrowRest` markers for aim and spawn, never raw axes. Provisional default: markers.
11. **C5 Global cooldown and animation lock.** Canon defines neither; FFXIV sources disagree (~0.6 vs ~0.7 s lock). Recommendation: pick this game's own budget; provisional default 1.5 s global cooldown with at most 0.7 s lock, kept as one data value.

### Questions Q1-Q25 (numbers are the report's; C1-C5 above cover Q1-Q5)
| OQ | Report Q | Question | Recommended provisional default | Blocks |
|---|---|---|---|---|
| 12 | Q6 | Author clips at 24 or 30 fps? | 30 fps (finer parry/cancel control); 24 = x0.8 | every frame count |
| 13 | Q7 | May movement/dodge cancel recovery for all archetypes or only after active frames? | After active frames only; priority dodge > guard > skill | cancel tags in every clip |
| 14 | Q8 | Can players move while casting? | Yes for light casts (upper-body clip, bone filter); heavy channels stand still | upper-body vs full-body clips |
| 15 | Q9 | 30 archetypes or merge to ~24? | Keep 30 until clips exist; merge later if budget bites | clip count, data codes |
| 16 | Q10 | Motion for the 7 level-95 debuffs (own 12 m targeted actions, not primes)? | Point/mark gesture + VFX (cheapest); revisit | 7 skill rows |
| 17 | Q11 | Accept the canon-data resolutions in the report (Breaking Rhythm, Grounding Pin, others)? Still-open rows? | Accept resolved rows; leave open rows on their shown default | skill-to-motion map |
| 18 | Q12 | Bespoke clip budget: 7 capstones only, or also 7 level-1 basics, or all 49 signatures? | 7 capstones, then 7 basics | biggest swing in clip count |
| 19 | Q13 | Can Longsword and Warhammer share 1H clips (retime/additive)? | Share first; split only if close-up looks wrong | 1H clip count |
| 20 | Q14 | Confirm axis rule: origin = main-hand grip, +Y up the haft, +Z toward the edge (Blender: upright, edge facing you in Front view). | Confirm (main lock-in) | every item |
| 21 | Q15 | Author sockets in Godot on the imported skeleton, or in Blender then convert? | In Godot (one conversion fewer) | socket table |
| 22 | Q16 | One socket per hand per hold class enough? | Yes; add per-weapon only if the validator shows misses | socket table size |
| 23 | Q17 | Validator thresholds (off hand 4 cm before IK, edge 35 deg on strikes, blade 60 deg of up in carry)? | Use as starting values; tune from results | validator |
| 24 | Q18 | Runtime TwoBoneIK3D for two-handers, or fix clips in Blender? | Clips first; IK only where validator shows misses | Route C |
| 25 | Q19 | Draw/stow: instant swap at a keyed frame, or ~0.1 s blend? | Instant until a pop is visible | Route D |
| 26 | Q20 | New hold classes (bow, shield) wait for a clip set, falling back to plain idle? | Yes | shipping wrong guards |
| 27 | Q21 | Which hand for Channel Focus and Device Bracer; focus off-hand only?; bracer with crossbow? | Bracer on left forearm; focus either hand; bracer + crossbow not together until designed | sockets, clip holds |
| 28 | Q22 | What does Hook and Haul hook with? | Chain prop (project already lists a chain on Chain Snare); VFX if no prop | prop list |
| 29 | Q23 | Profession props scaled 1.1-1.25x for anime proportions, as data? | Yes, test in-engine | tool scale |
| 30 | Q24 | Shared kits (cooking, field knife, fire): one hold variant per skill served? | One variant per skill | hold variants |
| 31 | Q25 | First life-skill showcase loop = fishing? | Yes | build order |

Skill-data note: the report says the skill-to-motion map should be generated from canon data files (`class_abilities.csv`, `ability_targeting.csv`, `ability_execution_contracts.csv`) rather than kept by hand. Agents building the map do that.

## Added 2026-10-19 by nonstop-1 (agent/nonstop-1)
32. **Pilot tool frame vs the axis rule (OQ 20).** Pilot tools use +X = edge, +Y = shaft; the provisional rule puts the edge on +Z. Options: (a) data-side correction in the socket/marker files (no asset change, reversible); (b) re-export the axe and pick to the rule (switch off the code's 180 deg axe flip, rerun every pilot gate). Recommendation: (a). Provisional default: (a). Detail: `docs/specs/2026-10-19-weapon-marker-socket-format.md` section 11.
33. **Canon contradiction: seven level-55 abilities.** Gathered Courage, Borrowed Moment, Gathering Spectrum, Patient Release, Hands Unshaken, Flourishing Interval, Reserve Routing: the targeting mode names a target in all three canon data files, but target_shape is self. Options: self buff (SB/PI clips) or targeted action (class attack clip). Recommendation: self (matches their effect text). Provisional default: self, labelled in `docs/specs/2026-10-19-skill-to-motion-map.md`.
34. **Two-piece profession kits** (fire: rod + striker; cooking: pan + utensil; lapidary: loupe + dop). Options: (a) two items, the second seated by an off-hand socket row (no IK); (b) one item with an off-hand marker and off-hand IK. Recommendation: (a), cheaper and no IK (fits OQ 24). Provisional default: (a).
35. **Pick strike angle vs the validator threshold.** The new hold validator reads the pick tine 38.9 deg off its strike line against the provisional 35 deg (OQ 23); the axe reads 26.2. Options: raise the pick threshold, or tune the pick angle. Recommendation: judge it live first; tie to OQ 23.
36. **DECIDED 2026-10-19 by Tyler: option (b), build 1-40 into v4.3 with the pilot start (DECISION-LOG).** **Scope: play through to level 40.** Tyler (2026-10-19, in chat): "I want to play through to level 40." The adventure build (chapters 00-60) is on hold under AGENTS.md rule 7; only the woodland pilot is allowed. Options: (a) keep polishing the pilot first; (b) stop pilot polish at "good enough" and plan a playable vertical slice toward level 40 (scope-and-risk plan first). Recommendation: (b) with a scope plan before any build. Tyler decides; no agent widens scope until then.
    Canon already has the plan (docs/specs/2026-10-19-play-plan-to-level-40.md): pilot -> visual OK -> home-to-inn first playable (ch56) -> expand toward forty (ch44, ch17). The release Tyler gives is the one COMPLETION-AUDIT para 4 names: authorize the build lead to use chapters 44/55/56 and the chapter 48 workflow. After that, ch59 line 107 says ask Tyler only for real design conflicts.


## Added 2026-10-20 by the build 1-40 canon audit (inside canon only; provisional choice applied, Tyler decides)
37. **Dungeon boss multipliers.** dungeons.json gives D01/D02 bosses 12 HP / 1.4 damage; creatures.json gives the same CR003/CR004 8 / 1.2. Applied (PROVISIONAL): species row when it is boss-class (D01, D02 = 8 / 1.2), dungeon values for D13 (10 / 1.3) and D03 (12 / 1.4). Option: use dungeons.json everywhere (+50% boss HP). Recommend keeping the species row until a playtest.
38. **Vharok (CR005, level 40) in MQ06 (band 31-38).** Canon fixes Vharok at 40 but MQ06 drives it off at 31-38. Applied: level 40, retreats at a threshold (drive-off, not a kill). Options: keep (hard but no kill needed), or an explicit MQ06 variant level 38. Recommend keep.
39. **Givers outside their home region.** Gale (NPC005, R02) gives S01 in R01; Pellow (NPC015, R04) gives S09/S10 in R01 at levels 10-17. Applied: both stand in Old Crown Ford (SET01) while those quests run. Tyler to confirm they visit the ford.
40. **QRIDE01 licence purchase.** The loan now ends at ground_qualified and no longer grants LICENSE_GROUND; the Basic Riding licence (120000 copper, canon "draft test price") still has no purchase step built. Needed before owned mounts work.
41. **S31 (levels 40-45)** sits on the level-40 line and is not built; MQ08 is. Build with MQ08 or leave for 40+?

## Added 2026-10-27 by the rebuild step 1 review (Tyler, pilot restart)
42. **Homestead as an alien farm (canon gap).** Canon ch32: the home feels occupied "without implying a mandatory farming or maintenance simulation". Tyler wants the homestead to be a farm: alien livestock pens, crop fields and gardens, barn, workshop and sheds, a water source. Applied (PROVISIONAL, Tyler agreed): livestock and crops are living scenery and not interactable unless a quest uses them. Player farming comes later with player plots and building (canon BU02, still a research proposal). Tyler to confirm when BU02 is designed.
43. **Select-to-interact menu (canon gap).** Tyler wants to select a world object (tree, ore, NPC) and get a small menu with its name and actions (for example "Chop"). Canon ch11/ch60 cover the HUD and the tool belt but not this menu. Design it in step 4 (player guide) together with names and info for every object.
44. **New farm-only animal (canon gap).** Tyler wants one invented farm animal beside the canon tame Ruvashi and Tharuun. Needs a name, look and job, all answering the world facts (deep shade, long dusk, wet air, big pollinators). Tyler decides; then add it to the canon creature list as a domestic, non-combat family like the Ilurin. Picked so far (2026-10-27): medium (goat/sheep size), six legs, fibre animal; direction C "moss-fleece" (low, wide, shaggy green fleece, stubby legs, translucent pink fan ears); fleece is sheared. Blockout: docs/specs/rebuild/concepts/2026-10-27-farm-animal-blockouts.png. Named **Velluun** by Tyler (2026-10-27); its fibre is Velluun Fleece. Still to do: canon creature record and item record.
45. **Woodland homeland instrument (canon gap).** Ch11 gives each homeland a small instrument vocabulary but names none. Tyler picked hollow-wood chimes for the family's woodland homeland (PROVISIONAL). It plays the reward chime and the "good thing near" cue. The other homelands are still open.
46. **UI theme overrides ch38 void-glass (decided by Tyler 2026-10-27).** Canon ch38 locked "Layout A, void-glass materials, theme, icons, window structure". Tyler keeps the layout, structure and bindings but wants a new theme that fits the world. Recorded as his newest decision; ch38 needs a note when the theme is approved.

## Added 2026-10-28 (HUD rounds 3-4 and canon audit topic B)
47. **Online model (decided by Tyler 2026-10-28).** Staged to the MMO: server-ready code from day one (game state apart from presentation, receipt IDs kept), solo first, then friend co-op, then canon's 100-player worlds. Party 5 / raid 20 / 100 per world / 0.65 scaling stay PROVISIONAL until co-op is playable. Canon audit Q17-18.
48. **Woodcutting XP (decided by Tyler 2026-10-28).** Canon disagreed (R01 node data "15 XP per tree" vs the skill spec "15 XP per yield"). Tyler: 15 per timber, so 45 per tree (15 per swing). Update the node data on the PC master.
49. **Stopping a chop (decided by Tyler 2026-10-28).** Follow ch60: any interruption cancels the progress. Reverses the round-2 "keep progress" default.
50. **Hints key (decided by Tyler 2026-10-28).** F1 turns the hint slips on and off; H stays Housing.
51. **Item grade colours (decided by Tyler 2026-10-28, mapping PROVISIONAL).** Classic full-strength rarity colours, except grade D is a warm off-white (canon ch01: D/C are ordinary, honest rewards, not junk): D off-white, C white, B green, A blue, S purple, Legendary orange. The grade is always written too (ch11: never colour only). Open: bonus lines share grade B's green; keep it or change it.
52. **Item tier: base item or instance? (canon gap).** The catalog ties tier to the base item (Veyrite = T1, Neralith = T2), but ch01 says tier is a separate instance value and "a D T5 weapon is possible". This decides what an upgraded Veyrite sword is called and shows. Options: (a) tier is per instance and the catalog tier is only the starting tier (recommended, matches ch01); (b) tier is fixed per base item. Tyler decides.
53. **Encounter epithets on dropped item names (canon gap).** Ch09 says names derive from the family and the earned encounter epithet. Is that every drop or only Legendary items? Recommendation: Legendary only, so ordinary drops keep plain readable names. Tyler decides.
54. **Item picture per weapon shape (canon gap).** One shared picture per weapon shape with a material tint, or a unique picture per item? Recommendation: one painted picture per shape and material family, made after Tyler approves a first painted baseline icon.
55. **Icon widening rule (decided by Tyler 2026-10-28).** Item icons may be drawn up to 1.4x wider than the true model so they read at 64/48 px; the 3D model stays true to its data card. Set per asset type, never above 1.4x.
