# Canon audit: art and audio

Area: art direction, look targets, cinematics, characters and creatures, sound and music, and the records that support them.
Date: 2026-10-28. Written by a council audit agent. No other files were edited.
Canon: `docs/review/full-game-design/` (chapters 00-60, `sources/` dated 2026-10-16 or later, `data/`). Newest dated Tyler decision wins.
Paths below are relative to `docs/review/full-game-design/` unless they start with `docs/`, `studio/` or `OPEN-QUESTIONS.md`.
Every finding was checked by a second pass. Where that pass found part of the first claim wrong or overstated, the text below keeps only what held up.

Order: major first, then minor.

---

## 1. The rebuild records disagree on which project is the master

Type: build-plan. Severity: major.

What is wrong:
No record officially names the new master project. STEP1-REVIEW and STATUS say Tyler restarted from the visual pilot and that v4.3 is only a parts bin. tyler-feedback records only that he "leans" that way. DECISION-LOG L41 holds the Godot add-ons for "the new master project" but never says what or where that project is. Meanwhile START-HERE still names v4.3 as the game master (L25), and says Godot runs only through v4.3's test suite (L17). AGENTS.md rule 7 and DECISION-LOG 2026-10-19 still say to build levels 1-40 into v4.3. TARGET's build check (L39) tests the rolled-back v4.3 build. A new agent that follows AGENTS.md or START-HERE would build into the wrong project. OPEN-QUESTIONS 42-46 sit under a "pilot restart" heading but never log the base decision itself.

A smaller point: START-HERE L41 says step 3 and the position of step 4 are not approved, while TARGET L36 (written later the same day) says Tyler confirmed the full order. START-HERE is most likely just out of date.

This belongs to the build plan more than to art and audio. It is included because every look and sound step depends on knowing where the work goes.

Evidence:
- `docs/specs/rebuild/STEP1-REVIEW.md` L3: "Base under review: the visual pilot... v4.3 is a parts bin only."
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` L25: "Game master: ...immersive-anima-v4.3"
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` L41: "except step 3 and step 4's position"
- `docs/specs/rebuild/TARGET.md` L36: "Tyler confirmed the full order on 2026-10-27"
- `studio/DECISION-LOG.md` L41: "The Godot ones wait for the new master project."

Suggested fix:
Tyler names the base (the pilot folder or a fresh project, with its path). Log it as one DECISION-LOG line. Then update AGENTS.md rule 7, START-HERE (game master, test runner, plan-order line) and TARGET's build check to match.

Question for Tyler: Is the new game base the visual pilot (v4.3 only a parts bin), or a fresh Godot project?

---

## 2. Floating islands are visible from the open spaces of the starting area, and canon has no rule for that

Type: gap (visibility rule). Severity: major.

What is wrong:
Canon has a hiding rule for the World Tree only. It has none for the floating islands. The installed island positions cannot move (ch11 L37 and ch12 L21 say to keep them byte-for-byte). Several R01 islands sit high over the starting area. ISLAND_29 "The Last Clear View" is about 1.47 km across the ground from SITE_OPEN_HOME and about 2.07 km higher, roughly 55 degrees above the horizon. ISLAND_14 is about 2.0 km away and about 39 degrees up. At those angles the islands show from any open clearing: the farm, the gathering green, the Old Crown Ford green and the R02 uplands. The approved v02 canopy is dense overhead and covers the woodland paths, but not those open spaces.

This is a missing rule, not a contradiction. Ch11 L31 says the woodland hides "much of" the wider map, not all of it. Ch32 L164 only limits the woodland-exit vista ("do not show every island... from one ledge"). The sightline tests canon already asks for (ch11 L35, ch58 L36) check only the Tree. Nothing in OPEN-QUESTIONS, DECISION-LOG or the rebuild specs covers early island visibility.

Evidence:
- `data/islands.json` ISLAND_29: "The Last Clear View", region R01, x -226 y 2054 z 1639
- `data/terrain_fit.json` SITE_OPEN_HOME: original_xyz [-1496, -14.33, 904]
- `32-Opening-Campaign-Continuity.md` L7: "Keep the World Tree hidden during the home, camp, first town arrival"
- `11-...md` L31: "Its enclosure hides the World Tree and much of the wider map"
- `58-Installed-Terrain-Fitting.md` L36: "Terrain alone does not prove the World Tree remains hidden."

Suggested fix:
Widen the planned sightline survey (rebuild step 5) to the islands. Sample the home, the farm clearing, the camp, the Old Crown Ford green, the Gale tower top and the R02 high points. List which islands and which parts of the Tree each spot can see. Then pick a rule and log it in OPEN-QUESTIONS. Options:
- (a) Weather or cloud hides the islands until the MQ07 vista. Needs a lore reason, and it must obey the ch11 rule against fog used as a wall.
- (b) The islands are an accepted early tease, and only the Tree stays hidden. Cheapest.
- (c) A permanently closed canopy over all R01 and R02 play spaces. This clashes with the farm, the town green and the uplands.

Question for Tyler: Islands float about 2 km up, nearly overhead at home and town. Early mystery from level 1, or hidden until the level-40 vista?

---

## 3. No body or look design exists for the seven playable peoples

Type: gap. Severity: major.

What is wrong:
Canon gives each people only a height and a rig family (for example "Human compatible rig and body fit", 1.8 m; Dwarf 1.4 m), plus one shared rule in ch11 that anatomy, clothes and gear share a scale and shading language. peoples.csv holds only origin, aptitude and trait. Ch16 L17 mentions Dragonite and Orc "ancestry, bodies", but nothing in canon describes faces, ears, skin and hair ranges, Fish-folk water traits, Dragonite wings or scales, or Orc features. The race and city review queue covers architecture, materials and sound, not bodies.

Rebuild step 3 already has a slot for this ("NPC look approved by Tyler, with a scale check"), but no brief exists to fill it. Open question 5 covers only the pilot's single stand-in character.

Not a problem, and not to be reopened: Gnomes are settled as non-playable world ancestry (`sources/2026-10-16-Mechanics-Review-Decisions.md` L10). Goblins have lore as passage dwellers. "Construct" is Mother Sentinel alone. These NPCs only lack a short look note.

Evidence:
- `data/asset_requirements.csv` character rows: one scale_m per mesh family
- `data/race_city_visual_review_queue.json` review_fields: architecture, materials, sound (no bodies)
- `data/npcs.csv` people counts include Gnome 4, Goblin 1
- `docs/specs/rebuild/tyler-feedback.md` L20: "about 15 ft tall, dressed as dark-skinned construction workers"

Suggested fix:
Write a one-page look brief per people as the input to step 3: silhouette, proportions, height range by body type, faces, hair and skin ranges, signature traits, and what keeps each people distinct. Start with Human for the opening. Add short look notes for the Gnome (1.1 m) and Goblin NPCs.

Question for Tyler: Shall we design each people's body look with you before any NPC is placed, starting with Human?

---

## 4. No creature, attack or asset records for the dragon, the demon, Ashkarath or Salarn

Type: gap. Severity: minor (it was raised as major; these fights are past level 40, so they do not block the current build).

What is wrong:
The three story boss fights (dragon rescue, demon rescue, Ashkarath) are prose only (ch09 L85-99). There is no row in creatures.csv, creature_attacks.csv, special_encounter_actors.csv or wilderness_bosses for any of them, so they have no phases, tell, active or recovery timings, attack bounds, weak points or scale. Every other enemy type has such records. Ch11 L45 asks for readable weak points and attack bounds for every creature. The data also has no asset row and no visual brief for Ashkarath (mortal form, foreign stone, remade arena), and none for Salarn in his original single form (MQ10/SC06 archive) or his reunited form (SC13).

Already covered, so not new: the dragon and demon do have visual authority (visual_authority_updates ART_DRAGON_OCT17 and ART_DEMON_OCT17, plus intake GLBs in beta_model_intake.csv). The demon horn-beam telegraph is in divine_power_acceptance POWER04. Loot rows LOOT_BOSS_DEMON and LOOT_BOSS_ASHKARATH exist. Which source file is authoritative for the dragon and demon is open question 4.

Timing: MQ17-MQ20 are endgame. The earliest need is the Salarn archive look in MQ10, around levels 51-60.

Evidence:
- `data/creatures.csv` CR016: "Orvath,R08,Independent dragon unrelated to Salarn"
- `data/creature_attacks.csv`: ids CR001 to CR024 only
- `11-...md` L45: "A creature also needs readable weak-point locations and attack bounds."
- `23-Reveals-and-Finale-Script.md` L125: "Salarn appears exhausted, visibly alive and recognizably himself."
- `16-Lore-Continuity-and-Knowledge.md` L21: "A momentary second horizon shows shattered towers; foreign stone remains"

Suggested fix:
Add encounter and asset rows for the dragon manifestation, the demon manifestation and Ashkarath (scale, phases, attack timings, weak points, sound). Add Salarn as a character asset with two forms. Write a short visual brief for Ashkarath and the foreign stone before any R11 or MQ10 art. Link this to open question 4.

Question for Tyler: Do you have looks in mind for Salarn (before and after) and Ashkarath, or should we draft options for you?

---

## 5. No performance gate is tied to the forest v02 detail bar in the rebuild plan

Type: scope-risk. Severity: minor.

What is wrong:
The gate rule and the budgets already exist. PLAYBOOK L20 says to gate each step with a playtest and a performance check. Section 9 holds the RTX 4060 budgets. The build council has a tech-and-performance seat. But START-HERE and TARGET never say this gate applies to step 3 (the style room) or to the 30 x 30 m world corner. Nothing ties the v02 density ("ferns and flowers at every height") to a measured cost. Section 9 also has no foliage limits for alpha overdraw, MultiMesh instance counts or shadow-casting foliage. The corner could be approved on looks alone. The council seat reviews; it does not measure.

Evidence:
- `docs/specs/rebuild/TARGET.md` L21: "the level of detail the finished in-game woodland must reach"
- `59-...md` L84: "Set measured texture, geometry, LOD and shadow budgets after testing"
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` L28: "no performance check since the build"

Suggested fix:
Add one line to START-HERE and TARGET. The style room and the world corner must each pass a measured performance check (warmed frames, gameplay camera, v02 density) against PLAYBOOK section 9 before Tyler approves them. Add foliage, overdraw and shadow budgets to section 9 from that measurement.

---

## 6. The visual review queue CSV lost its review fields

Type: data-mismatch. Severity: minor.

What is wrong:
All seven rows (VISUAL_REVIEW_01 to 07) of the CSV have review_fields set to the literal text "System.Object[]". That is what PowerShell writes when an array goes into a CSV without being joined. The JSON copy keeps the real seven-item checklist. Ch57 L27 makes both catalogs canonical, and ch50 L19 and ch53 L59 link readers to the CSV itself. Anyone following those links gets no checklist. No other file under full-game-design has this problem.

Evidence:
- `data/race_city_visual_review_queue.csv` VISUAL_REVIEW_01..07: review_fields "System.Object[]"
- `data/race_city_visual_review_queue.json` review_fields: "Reference images and what each contributes", ...
- `57-...md` L27: "The JSON/CSV catalogs are canonical."

Suggested fix:
Rebuild the CSV from the JSON with list fields joined by "; ". Check whether rebuild_package.py writes this CSV, or the bug will come back. Grep all data/*.csv for "System.Object" in the same pass.

---

## 7. The Stillwater descent cinematic (SC04) contradicts the newer ch47 lake-city reveal

Type: contradiction. Severity: minor.

What is wrong:
Ch30 SC04, cinematic_shots SC04_SHOT01-03 and the ch11 L79 row show the wide underwater vista (valleys, fauna, Anima routes) during an open-water capsule descent, before the lock. Ch47, which says it supersedes earlier placement, has a screened lock and a host-led descent instead: Pellow invites the player below, one intimate living chamber comes first, and the wide galleries come after. ASSET_CITY_STILLWATER_REVEAL agrees with ch47. Ch47 never rewrote SC04, and no open question covers it. SC04 also leaves out Pellow.

P05 is still correct as the surface start. Its row moved to the new lake as the "stilt-town visitor landing", and MQ09_01 still uses it. Only the interior part should point to P14/SET04.

Evidence:
- `30-...md` L37: "The capsule starts beside familiar reeds and ordinary water"
- `47-Fishfolk-Hidden-Lake-Cities.md` L7: "host-led descent reveal one intimate living chamber, then an opening"
- `47-...md` L9: "Pellow invites the player below"
- `data/settlements.csv` SET04: anchor P14

Suggested fix:
Rewrite SC04: shot 1 the stilt-town landing at P05 (dock and hoists); shot 2 Pellow and the screened lock; shot 3 the intimate chamber; then the wide gallery view at P14/SET04. That may need a fourth shot within the 18 s length. Update the ch11 L79 row to match.

---

## 8. Two cinematic and placement records have wrong tags

Type: data-mismatch. Severity: minor.

What is wrong:
- (a) cinematic_scenes SC03 "Confluence arrival" is tagged MQ08. The arrival is MQ07_06 and OPN20 (MQ07). MQ08_01 starts with taking the Guild contract.
- (b) placements P10 Western Fragment Arena is region R05 (World Tree Canopy, 51-60). Its own band is 84-89, and MQ17 and ch50 place it in R08 Western Scars.
Optional wording: SC01's anchor "chosen origin camp" could read "woodland camp (OPN03/04)". Ch30 L4 already says ch32 wins, so this is cosmetic. The SC05 feeder shot is already written to wait for approval and is not a defect.

Evidence:
- `data/cinematic_scenes.csv` SC03: quest MQ08
- `data/main_quest_stages.csv` MQ07_06: "Enter Confluence, gain time to explore shops and services"
- `data/placements.csv` P10: region R05

Suggested fix:
Retag SC03 as MQ07 and link it to OPN20. Change P10's region to R08.

---

## 9. The level 1-40 scope has almost no shot data, including the World Tree vista

Type: gap. Severity: minor.

What is wrong:
In levels 1-40, SC01 covers the clash, SC02 the town table and SC03 the Confluence arrival. The woodland-edge World Tree vista (OPN20, MQ07_05), the departure (OPN02) and the surface reunion (OPN15, MQ05) have no shot records. The vista has a place and rules (ch32 L164: real terrain sightlines, not every island visible, a no-cut camera option), but ch11 L33 leaves its composition "to be designed", and the ch11 sequence table has no row for it. Ch30 shots are all untested designer staging, and the rebuild's next steps are not cinematics, so this does not block current work. The post-40 beats (MQ12 test, MQ19 rehearsal, first flight) are a later gap.

Evidence:
- `data/cinematic_scenes.csv`: SC01 MQ01, SC02 MQ03, then SC03 at MQ08
- `data/opening_scenes.csv` OPN20: "Take in the earned World Tree vista"
- `11-...md` L33: "The exact exit, level and vista composition remain to be designed"

Suggested fix:
Before the woodland-exit build step, add shot records for OPN02, OPN15 and OPN20, and a vista row in the ch11 table. Compose OPN20 on the real terrain, using the island survey from finding 2.

Question for Tyler: For the big World Tree vista, do you want to pick from 2-3 mock views, like the forest concept?

---

## 10. Regional look targets are missing for the rest of levels 1-40, and one ch11 line is out of date

Type: gap and contradiction. Severity: minor.

What is wrong:
- (1) Ch11 L39 says western settlements use "weathered pale stone". The later Dragonite direction (ch50 L3, ch51 L9) uses "monumental dark native stone". The newest-decision rule already settles this for ch51, so it is wording cleanup. The Fire Country line in ch11 broadly fits the atlas and is not a conflict.
- (2) TARGET sets a detail bar only for the woodland. The levels 1-40 build also covers Old Crown Ford (VISUAL_REVIEW_02 is still "review queue"), the R02 uplands and depot, and early dungeons (ch50 L19 says ruins and dungeons need their own treatments). None has a look target like v02.

Evidence:
- `11-...md` L39: "Western settlements use weathered pale stone and protected open views."
- `51-Dragonite-Valyrian-Architecture-References.md` L9: "monumental dark native stone, sculptural towers"
- `docs/specs/rebuild/TARGET.md` L21: "Other regions get their own equivalent bar later."

Suggested fix:
Add a note to ch11 that ch46-53 and the culture profiles replace its regional lines. Before step 5, add golden references for Old Crown Ford, the R02 uplands and depot, and one dungeon interior (D13), each with one approved concept like v02.

Question for Tyler: Should the town, the Lantern Uplands and one dungeon each get an approved concept image before roughing them out?

---

## 11. No colour and effects language; the teal/cyan Anima accent may collide with existing teal and cyan

Type: gap. Severity: minor.

What is wrong:
The only colour fixed so far is the 2026-10-27 HUD decision: Anima is teal/cyan, "used with meaning, not everywhere". Nothing sets colours, shapes or motion cues for chaos-infused Anima, the curse, Mother and her young, class effects, threat telegraphs, interactables or rarity. Ch11 L61 says rarity and threat must never be shown by colour alone, but gives no scheme. No open question covers this.

Collision risks to test: Stillwater's palette is already teal and blue-green. The starting-woodland pilot already uses cyan fern fronds (pilot WORK-STATUS L120 and L138), right where an Anima signal would need to stand out. The cyan dragon model is not shown to conflict, because canon gives its colour no meaning, but that should be decided on purpose.

Evidence:
- `studio/DECISION-LOG.md` L44: "Anima's colour is teal/cyan (its accent glow, used with meaning"
- `data/world_visual_atlas.json` LIFE_STILLWATER palette: "#37696e", "#79a8a0"
- `55-First-Playable-Design-Completion.md` L166: "Use current cyan dragon source and exact mockup."
- `11-...md` L37: "Anima travels in branching veins rather than straight neon wires."

Suggested fix:
Write a one-page effects and colour plan: Anima, chaos and curse, Salarn's two halves, Mother and her young, threat, interact and hint, rarity. Give each a shape or motion cue too. Test it over the woodland pilot, Stillwater and Asgard palettes next to the planned HUD round-2 comparison.

Question for Tyler: Should teal/cyan mean Anima everywhere, and what colour should chaos and the curse be?

---

## 12. No game-wide music plan: boss, story, home and mixed-region themes are missing

Type: gap. Severity: minor.

What is wrong:
Canon sets audio direction (ch11: a small instrument set per homeland, motifs, a restrained return at the homecoming, separate volume sliders). Ch30 and cinematic_shots give music cues per shot. Region kits require "music layers". The project's own research draft (`docs/research/2026-10-27-alien-world-sound-design.md` L106-114) proposes three woodland states (Calm, Something's close, Danger) with timing rules, but it is untested and not adopted. Still missing:
- a boss or set-piece music tier
- how scene cues hand off to and from the state system
- themes for mixed places (Confluence, Foreign Quarter, Coalition camp, R11)
- a home or family theme, though the ch30 homecoming relies on an undefined "familiar local melody"
- a World Tree reveal cue
Other homelands' instruments are already open question 45.

Evidence:
- `11-...md` L65: "Give each homeland a small instrument and environmental vocabulary"
- `30-...md` L127: "The familiar local melody resolves without drowning out nearby conversation."
- `docs/specs/rebuild/TARGET.md` L27: "The world leads, music follows."

Suggested fix:
When the golden sound set is made (after the visual baselines), turn the research three-state model into a one-page music plan. Add a boss and story tier, transition rules, a home theme that returns at the homecoming, and a rule for mixed regions.

Question for Tyler: Should ordinary fights get combat music, or only bosses and story moments?

---

## 13. Enemy tell sounds are required, but attack and creature records have no sound field

Type: gap. Severity: minor.

What is wrong:
Ch11 L65 requires a preparatory sound and a spatial impact for each enemy signature, and TARGET sound pillar 2 repeats it. creature_attacks.csv has tell, active and recovery timings and a warning column, but no sound column. creatures.csv has no vocal set. Audio is covered in bundles elsewhere (region sound kits, ASSET_OPEN_AUDIO, dungeon audio, GAP09), and the adopted sound research covers gather hits, the reward chime, farm animals and the wind-up rule. So the missing piece is only per-attack traceability. Low priority.

Evidence:
- `11-...md` L65: "Enemy signatures need a distinctive preparatory sound followed by a spatial impact."
- `data/creature_attacks.csv` header: "...tell_seconds,active_seconds,recovery_seconds,...,warning,counter..."
- `docs/specs/rebuild/STEP1-REVIEW.md` L12: "Sound: cut and redo."

Suggested fix:
Add optional tell_sound and impact_sound columns to creature_attacks and a vocal_set column to creatures. Fill them when the golden sound set is made. Move the research doc's gathering and farm-animal rows into the gathering contract and asset rows in the same pass.

---

## 14. How much is voiced, and what the player voice covers, is undefined

Type: gap. Severity: minor.

What is wrong:
Ch13 L7 lists "voice" in character creation but never says what it covers: barks, short acknowledgements, or the spoken player lines in ch23. Canon delays voice production on purpose (ch44 L91, the ch55 SOUND row, ch15 L7, ch54 L127), and subtitles must work with no voice files (ch24 L36, OPEN_TEST22), so the current build is not blocked. Still undecided for later: a voice tier (full main scenes, key lines only, or barks plus text), the scope of each player voice preset across 7 peoples and 2 body bases, and who voices Mother, Salarn and Ashkarath now that Tyler plans to record his own voice. These choices size lip-sync and facial rigs.

Evidence:
- `54-Beta-Readiness-and-Divine-Power.md` L127: "Final voice acting... can be tracked as declared beta omissions."
- `23-...md` L15: "Player question: "Why did Salarn need all of them?""
- `studio/DECISION-LOG.md` L38: "Tyler will record his own voice and footsteps later."

Suggested fix:
Add an open question for a voice tier and the player voice scope. Decide it before the audio production pass and before facial rigs are sized.

Question for Tyler: Should the player character speak aloud, or stay silent with text choices while NPCs talk?

---

## 15. TARGET's "anime touch" does not say how characters are shaded

Type: gap. Severity: minor.

What is wrong:
This is not a conflict. Canon leaves exact shading to a visual review on purpose (ch11 L3 and L11, dated 17 Oct, outranks the 16 Oct "controlled cel shading" sources). Step 3 ("character and world shaders, a style room") is where the choice gets made. Two small gaps remain. TARGET's step-3 brief does not say outright that characters and the world must share one shading model. And the existing v4.3 toon shader (`look/anima_toon/toon.gdshader`) forces roughness 1 and metallic and specular 0, which the 16 Oct art research calls not full PBR, so it cannot meet "believable materials and light" as it stands.

Evidence:
- `docs/specs/rebuild/TARGET.md` L8: "25% A: anime character appeal: faces, hair and clean silhouettes"
- `11-...md` L41: "must share a scale and shading language"
- `59-...md` L90: "no obvious mismatch between realistic ground, flat plastic props"

Suggested fix:
Add one line to TARGET's step 3: test (a) a lit PBR character with anime face and hair design against (b) a ramp or toon shader, same camera and light, in the forest corner. Note that the old toon shader needs changing or replacing.

Question for Tyler: For the anime part, lit like the world with anime faces and hair, or a toon/cel shader?

---

## 16. "Long dusk and night" has no approved night look, and its link to the day split is unclear

Type: gap. Severity: minor.

What is wrong:
Tyler's 2026-10-27 world facts include "long dusk and night" and "big pollinators". These are an ecology lens from the world-depth research (glow and night pollinators). They do not clearly contradict ch13's 60/30 split, since a third of the day is already dusk and night. Big signature pollinators can also live alongside R01's small ambient ones. The real gap: every approved target in TARGET is daytime with filtered sun, ch59 asks only for "a restrained night sample", and nothing in the rebuild plan covers a dusk or night look. Yet a third of play time, and the glow ecology Tyler chose, happens in that light.

Evidence:
- `studio/DECISION-LOG.md` L33: "deep shaded floor, long dusk and night, wet air, big pollinators"
- `13-Remaining-Systems-and-Content-Rules.md` L63: "sixty daylight and thirty dusk/night"
- `59-...md` L69: "a restrained night/lighting sample where practical"

Suggested fix:
Add a dusk and a night lighting sample of the 30 x 30 m corner to the world-baseline step, for Tyler to approve. Keep 60/30 as the provisional default and confirm it with Tyler. When R01 fauna is written, add the big pollinators next to the small ones.

Question for Tyler: Does "long dusk and night" change the 60/30 day split, and shall we make an approved night look?

---

## 17. Story-scene time of day is not reconciled with the shared 90-minute world clock

Type: gap. Severity: minor.

What is wrong:
The opening already handles time: ch55 saves a per-character time_segment (L25), and the player moves it by resting ("Rest until evening", "No real-time wait for sunset", L69), with dawn (L71) and town_morning (L79). What is missing is how that private segment fits ch13's shared 90-minute world day once other players share the space, and a general rule for night or dawn beats after the opening (MQ04-MQ20).

Evidence:
- `13-...md` L63: "A day lasts ninety real minutes, with sixty daylight and thirty dusk/night."
- `data/cinematic_scenes.csv` SC01: "First night clash"
- `data/opening_scenes.csv` OPN01: "Home morning"

Suggested fix:
Add one line to ch13 or ch55. While a story beat sets time_segment, that character sees a private sky. At the scene's safe checkpoint the sky blends back to world time. Later story beats reuse the Rest pattern.

Question for Tyler: When a scene needs night or morning, private sky just for you, or rest until that time?

---

## 18. The alien-farm homestead is not reflected in the canon home records

Type: record update. Severity: minor.

What is wrong:
Tyler's 2026-10-27 farm homestead replaces the older LIFE_HOME look (newest decision wins), and it is logged in OQ42. Two canon records were never updated. terrain_fit.json SITE_OPEN_HOME surveys only a 24 x 22 m patch for the house footings; the ground for pens, fields, barn, sheds and water is not surveyed (water_y is null). world_visual_atlas LIFE_HOME still says "small tended clearing" and "modest". The 24 x 22 m is a footing survey, not a size cap, and the 30 x 30 m first corner is only a baseline slice. Shade crops are the expected reading of the world facts (OQ44), not a new question. The open-sky risk links to finding 2.

Evidence:
- `docs/specs/rebuild/STEP1-REVIEW.md` L9: "A family homestead is a farm, not a shed"
- `data/terrain_fit.json` SITE_OPEN_HOME: footprint_m [24, 22]
- `data/world_visual_atlas.json` LIFE_HOME.arrival: "A gate opens onto a small tended clearing."

Suggested fix:
Survey a farm-sized footprint around SITE_OPEN_HOME (slope, water, sky visibility). Pick a layout whose canopy gaps keep the Tree hidden. Add the footprint and layout to OQ42, then update LIFE_HOME and terrain_fit once Tyler confirms.

Question for Tyler: Shade crops under the canopy, or a bigger open clearing even if it shows the sky and islands?

---

## 19. The family is missing from the finale homecoming

Type: gap (story). Severity: minor.

What is wrong:
Canon already has homecoming lines for each origin parent (ch24 "Origin acknowledgments", L55-59), and a keepsake that may be displayed. But the finale staging never uses them. Ch23 Homecoming (L147-151) and SC15 "A place still here" (anchored at Old Crown Ford) list only the town cast and Nell's table. No cinematic row or MQ20_06 stage visits SITE_OPEN_HOME. Ch24 says only "later", so it is unclear whether those lines belong in the finale. The brother and sister have no homecoming lines, though ROLE_SISTER wants a story when the player returns. No open question covers this.

Evidence:
- `32-Opening-Campaign-Continuity.md` L64: "Parent, "Then come home and tell us.""
- `data/asset_requirements.csv` ASSET_ROLE_SISTER: "Wants a story or description when the player returns."
- `23-Reveals-and-Finale-Script.md` L149: "Hal works at his repaired landing."
- `24-Conversation-State-and-Care.md` L44: "origin contact notices the same carried choice at homecoming"

Suggested fix:
Add an optional MQ20_06 beat or follow-up at SITE_OPEN_HOME that uses the ch24 parent lines and the keepsake. Add one return line per sibling. Keep Nell's table scene. Add a cinematic_scenes row.

Question for Tyler: Should the ending include a visit to your family's homestead, or does Old Crown Ford count as home?

---

## 20. Non-woodland families have no reason to live in the woodland, and all wear the woodland palette

Type: gap. Severity: minor.

What is wrong:
Canon already settles that every origin starts at the one woodland homestead (ch32 L7, ch45 L3, ch36 L17), has named family rows per people on their own rigs, and limits the first build to the selected origin with reused bodies (ch55 L57, L162). Two small gaps remain. There is no lore reason why Fish-folk (home: Stillwater Reaches), Dragonite (Western Scars), Orc or Asgardian families live in the woodland. And ch32 L9 says family presentation "must fit the chosen origin", yet all 28 family costumes are "costume from R01 material palette", and the home has a single LIFE_HOME look with no per-people dressing.

Evidence:
- `32-...md` L9: "Family presentation must fit the chosen origin without changing the motive"
- `data/asset_requirements.csv` family rows: "costume from R01 material palette"
- `data/world_visual_atlas.json` cultures: single LIFE_HOME profile

Suggested fix:
Write a one-line lore reason for mixed woodland settlement, in line with `sources/2026-10-16` L96 ("mixed communities and shared institutions"). Then either accept the R01 costumes or add a small set of per-people accent props and dressing.

Question for Tyler: Approve a one-line reason why every people's family lives in the woodland?

---

## 21. Flight at 65 has no rule keeping players out of Asgard before the MQ14 arrival

Type: gap. Severity: minor (past level 40, so not urgent).

What is wrong:
Canon wants Asgard's first arrival earned at MQ14 (74-79). Flight opens at 65, and ch26 rules out blanket no-fly cities. The optional Neravel branch (65-90) sits right next to Asgard (ch47 L11). Canon never says how players, flying or on foot, are kept out before the story arrival. This is a missing mechanism, not two decisions in conflict. Separately, ch11 L35 still says "level-eighty flight"; ch26 L3, ch42 and ch59 L123 set 65. Ch46 L5 and L91 already mention storm territory beside Asgard, which fits a barrier option.

Evidence:
- `26-Travel-Services-and-Ownership.md` L7: "No blanket no-fly cities or arbitrary invisible boss exclusion spheres"
- `42-Riding-and-First-Flight.md` L3: "Asgard's main arrival stays at 74-79"
- `11-...md` L33: "Reserve later destination reveals for their own earned arrivals."

Suggested fix:
Pick one: (a) the storm beside Asgard stays hostile until MQ14, with similar hazards for later areas; (b) allow early visits and make the arrival a first civic welcome; (c) let players fly over but lock services and story until arrival. Update the stale ch11 L35 line to 65.

Question for Tyler: Flight opens at 65 and Asgard's arrival is at 74. Storm barrier until then, or allow early visits?

---

## 22. Target reference images are not in the repo, only their JSON files

Type: build-plan. Severity: minor.

What is wrong:
TARGET L14 says the reference images are in `docs/review/full-game-design/references/`. Git holds only three .json files there. The images (forest v02, the Avatar frame, two Aion stills, the West Studio image) exist only in the PC master folder. This is deliberate: the sync script skips *.png and *.jpg for that folder (Sync-To-GitHub.cmd L43). Local sessions can open the PC path. Cloud agents and GitHub reviewers cannot see the target they are judged against.

Evidence:
- `docs/specs/rebuild/TARGET.md` L14: "Files are in docs/review/full-game-design/references/"
- `git ls-files docs/review/full-game-design/references`: only 3 .json files
- Sync-To-GitHub.cmd L43: "/XF %XF% *.html *.pdf *.png *.jpg"

Suggested fix:
Either (a) add a sync exception for approved targets, or copy the five images (all under 3.5 MB) into an agent-owned folder such as `docs/specs/rebuild/references/`, after logging licence and fair-use notes for the third-party stills in `studio/ASSET-LICENCES.md`; or (b) keep them off GitHub and change TARGET to say they are PC-only, with a short text description of each.

Question for Tyler: Can the reference pictures (forest v02, Avatar, Aion stills) go in the GitHub repo?

---

## 23. The void-glass UI override also needs a note in ch40

Type: record update. Severity: minor.

What is wrong:
OQ46 and DECISION-LOG 2026-10-27 replace ch38's void-glass UI look but name only ch38 for a note. Ch40 L3 also says to preserve the void-glass theme, and its generator scripts (build_existing_hud_mapping.py:77, publish_review.py:165) would rebuild that text. The world-architecture void-glass in Mother's cradle (ch19, ch28 L80, ch46 L47, LIFE_CRADLE) is separate, and the decision already scopes itself to the UI.

Evidence:
- `40-Existing-HUD-Data-Bindings.md` L3: "Preserve Layout A, its void-glass theme, icons"
- `OPEN-QUESTIONS.md` #46: "ch38 needs a note when the theme is approved"

Suggested fix:
Extend OQ46 to ch40 (keep the layout and bindings, drop the theme), update the two generator lines, and optionally add "HUD skin only" to the OQ46 wording.

---

## 24. Five culture briefs still lack a "how we differ" signature

Type: other. Severity: minor.

What is wrong:
Canon has a general originality rule (ch10 L32, ch46 L99/L101, TARGET L10). Dragonite (ch51 "Original adaptation brief") and Dwarf (ch53 L18-19, L53) already have one. The other five queue rows (Human, Elf, Fish-folk with its Gungan reference, Orc with LOTR gates, Asgardian with Marvel Asgard) do not yet name a concrete original signature. The queue marks them still to review, so this is pending work. Velluun's closeness to Pandora is Tyler's chosen direction and is not a finding.

Evidence:
- `data/race_city_visual_review_queue.csv` VISUAL_REVIEW_07: "Marvel movie Asgard grandeur and glamorous divine lifestyles"
- same file, delivery column: "differences from other cultures"

Suggested fix:
Before step 3 work on each of those five, write a short "borrowed feel / our own signature" pair in ch51's format: one original shape motif, one material and one colour rule the reference lacks.

---

## 25. Near-identical names will blur in subtitles and voice lines

Type: other. Severity: minor.

What is wrong:
The main risk is Saelith (elf family sister, ch32 L51) and Queen Saelin (elven queen and archive witness, ch23 L7/13/29, ch28 L72, ch30 L53). Both are elves, so an elf player may read a royal link canon does not intend. Weaker overlaps: Thaelor (elf parent) with the Thaelun tree and the Thaelora crop and dish (ch03 L10, L16, L20), and Vaelor (Asgardian brother, ch32 L56) with the Vaeloran tree. Ch32 L46 marks family names as editable defaults, so renaming is cheap.

Evidence:
- `32-...md` family table: "Elf | Thaelor | Aevira | Lethorin | Saelith"
- `23-...md` L13: "Queen Saelin: "Mother held that crossing.""
- `data/world_visual_atlas.json` NAME_M_WOODCUTTING_01: "Thaelun"

Suggested fix:
Rename Saelith first, and optionally Thaelor and Vaelor. Add a near-duplicate name check (people against people, and people against items and resources) to the design validator.

---

## Coverage note

Read in full: canon ch11, ch23, ch30, ch31, ch57, ch59; rebuild TARGET.md, START-HERE-NEXT-SESSION.md, STEP1-REVIEW.md, tyler-feedback.md; studio/DECISION-LOG.md; OPEN-QUESTIONS.md.

Read in part (targeted sections or grep with context): ch32 (L1-64, L164-166), ch47 (L1-26), ch46 (Asgard and lake-city lines), ch50 and ch51 (stone and colour lines), ch13 L63, ch15 homecoming, ch08 MQ20, ch09 final fights, ch19, ch24 L44, ch26, ch27, ch40 L3, ch42, ch49, ch54, ch55 (asset table), ch58, ch16 L21.

Data checked: cinematic_scenes, cinematic_shots, opening_scenes, main_quests, main_quest_stages (MQ07, MQ08), world_visual_atlas.json (cultures, regions, start of quality_benchmark), islands.json (all 31, with distance to home calculated), terrain_fit.json (home record), placements, settlements, creatures, creature_attacks (header and ids), asset_requirements (families, scales, character and region rows), opening_build_assets, divine_power_acceptance, race_city_visual_review_queue (CSV and JSON), visual_authority_updates, world_visual_gap_review, peoples, npcs (people counts), mounts (Tharuun). Git-tracked files in references/ were compared with the PC master folder.

Not read: ch38 in full (UI belongs to another reviewer), ch05, ch16 and ch33 in full, the rest of visual_quality_benchmark.json, most research docs, and the game and pilot builds. Nothing was run or tested.

Known open questions 4, 5, 42, 44, 45 and 46 are mentioned only where a finding adds something new. No files other than this one were created or edited.
