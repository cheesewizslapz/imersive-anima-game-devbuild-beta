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
36. **Scope: play through to level 40.** Tyler (2026-10-19, in chat): "I want to play through to level 40." The adventure build (chapters 00-60) is on hold under AGENTS.md rule 7; only the woodland pilot is allowed. Options: (a) keep polishing the pilot first; (b) stop pilot polish at "good enough" and plan a playable vertical slice toward level 40 (scope-and-risk plan first). Recommendation: (b) with a scope plan before any build. Tyler decides; no agent widens scope until then.


## Added 2026-10-20 by the art track (branch worktree-agent-a2fe0747393526f45; journal/2026-10-20-art-track.md)
Labelled ART-n so they do not collide with numbers added on other branches the same day.
- **ART-1. Native material colours.** Canon names Veyrite, Neralith, Kharzite, Osvyrite and the gems Aerul, Senovar, Vyrash, Ilyss but gives no colours (and says colour alone is not the identification cue). Built with: Veyrite teal-grey (the pilot's seam study), Neralith lilac-silver, Kharzite oxblood, Osvyrite blue-steel; Aerul amber, Senovar moss green, Vyrash ember red, Ilyss pale opal, each gem also a different cut. Options: keep, or Tyler picks others (cost: change palette.py and rerun one command per family, ~10 min). Provisional default: keep.
- **ART-2. Runtime format for art-track assets.** glTF separate files sharing one texture folder (`assets/art/_textures`) instead of one GLB per item, so ~300 items share textures. Options: keep, or pack GLBs (simpler files, duplicated textures). Provisional default: keep.
- **ART-3. Tool size.** Tools follow Tyler's woodland set proportions (hatchet ~0.89 m, pick ~0.97 m, rod 2.2 m), larger than real tools, in line with the research's 1.1-1.25x anime prop scale. Options: keep, or real-world sizes plus a display_scale in data. Provisional default: keep.
- **ART-4. Tyler's woodland hatchet/pickaxe vs TOOL_01..04_AXE/PICK.** The band tools are a new family in his style; his pair stays the level-10 crafted set (tyler-woodland-weapons.md). Options: keep both, or use his pair as TOOL_01. Provisional default: keep both.
- **ART-5. Building grid and collision.** 4 m modules, 3 m storeys (inn bed at floor + 3 m per canon), collision as `-colonly` boxes in the glTF (Godot import hint). Options: keep, or collision authored in Godot by the build lead. Provisional default: keep.
- **ART-6. Kits' second piece.** Fire, cooking, lapidary and inscription kits carry the off-hand piece as a child mesh `Off_<Family>` with `Grip_Off` in the same file. OQ 34 default (a) wants two items with an off-hand socket row; the child can be split into its own file without remodelling. Provisional default: split when the socket rows exist.
