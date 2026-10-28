# Studio review of the look plan (2026-10-28)

Tyler asked: "go over everything again and make sure nothing was missed and its all doable for us", then "use more agents and more experts pretend we are a actually 400 man gaming studio".

Seventeen read-only reviewers checked the house style (`HOUSE-STYLE.md`), the reference library (`docs/research/references/`), canon and the v5 master:
- **Three cross-checks:** canon coverage, whether we can build it, and whether the docs agree.
- **Fourteen department leads:** art direction, character art, tech art and rigging, animation, environment, lighting and rendering, VFX, hard surface (weapons, armour and props), creatures, UI/UX, game design, production, world and narrative, and performance and QA.

Claude then checked the biggest claims against the files before writing this page (see "Verified" below). Nothing was built or run in Godot or Blender, so every number on this page is untested.

## Bottom line

- **The direction is right and doable for one developer plus agents**, but only on the scripted, reuse-heavy route:
  - part kits for weapons;
  - band materials instead of new meshes;
  - 4 body families;
  - one shared animation library;
  - rarity shown in the UI only;
  - icons rendered from the game model.

  Hand-sculpting and hand-painting every item, people and creature is not doable.
- **Performance comes first.** The v5 master is a copy of the pilot, which measured 26.5 ms of GPU time against a 12 ms budget; with shadows off it drops to 13.7 ms (STATUS line 33). Four reviewers raised this independently. Fix it before any look baseline, or every later number is meaningless.
- **The house style was a research summary, not yet an art bible.**
  - It had no world, render, creature or interface sections.
  - It had no budgets, no approval gates and no shape or value rules.
  - It contained number errors and several wrong citations.
- **The reference library had plain errors:**
  - heights it said canon lacks;
  - Neralith in the wrong colour;
  - House Storn filed under the wrong people;
  - the Dragonites built on fire, where canon says cold light;
  - a farm direction that reverses Tyler's decision.

## Verified by Claude in the files

- **Canon gives people rig heights** in `data/asset_requirements.csv`: Human 1.8 m, Elf 1.9, Dragonite 2.0, Orc 2.05, Asgardian 2.1, Dwarf 1.4, Gnome 1.1 and Goblin 1.2 (NPC rows such as Varrek 2.1, Mazka 2.05, Ketta 1.4). The library said canon had none, and the house-style table disagreed with them.
- **Neralith:** the approved icon makes it darker blue-grey with dark stone veins (DECISION-LOG 58-62). The weapons file said gold-brown and the armour file said bronze.
- **The global cooldown is a contradiction inside canon.** ch01 line 37 says 0.8 s, while `opening_warrior_action_contracts.csv` says the offensive GCD is 1.5 s. OPEN-QUESTIONS item 11 wrongly said canon defines neither.
- **The level-1 Warrior** carries Longsword, Shield, Coat and Boots (`opening_build_loadouts.csv`). The house style had given it a greatblade or glaive.
- **House Storn is Asgardian:** `npcs.csv` lists NPC023, High Lord Varrek.
- **Canon's dragon formed "amid cold and chaotic light"** (World-History source line 431). Heat belongs to the demon.
- **The house style said to keep "the smooth head"**, but Tyler picked "keep the sculpted face" (DECISION-LOG line 68).
- **The thigh target could not physically fit.** 0.80-0.85 H per leg means 1.6-1.7 H for two legs, wider than the 1.49 H hips. `measure_limbs.py` measures one leg.

## A mistake of Claude's, corrected

Claude's briefs to some reviewers said "the homestead is the only home the player builds". Tyler's record says something else (DECISION-LOG line 51; canon audit answers): the homestead is the story home, and players can **also build their own homes anywhere on the map**. Every fix below uses Tyler's version. The environment lead's advice still holds: build the family homestead from the same Teral snap kit that players use.

## What was fixed today

- **HOUSE-STYLE.md** (38 corrections):
  - Proportions, now with canon heights in metres.
  - Hands 0.88-0.90 H; thighs capped by the hips; waist 1.45-1.55 H.
  - Civilians use the same skeleton with a low-muscle shape key.
  - Orc and Asgardian heights; Dragonite cold light.
  - The level-1 Warrior and the Warden silhouettes.
  - The class signal comes from weapon, stance and idle.
  - Band versus upgrade tier.
  - Solid hair clumps; eyes at most 1.1x.
  - A zoned woodland colour that matches the approved forest v02.
  - The dye-channel note.
  - "Teal = Anima" relabelled as a Tyler decision.
  - The glow rule split into surfaces and combat effects.
  - The build-up rule, enemy tells and reduced flash.
  - The sculpted face kept.
  - The mannequin order now adds edge loops before bulking, and a timebox.
- **New HOUSE-STYLE sections** (drafted by the review workflow, then merged): world, render baseline and budgets, creatures, interface, and shape, value and approval gates.
- **Reference library errata** (three agents, each owning its own files). See the workflow notes in the journal.
- **OPEN-QUESTIONS:**
  - Item 11 corrected.
  - New items 57-62: Vharok predator or browser; first-camp distance against the 150 m area; no element list; "deer" as an Earth name; Bartle's pack-animal species; no compass.

## Decisions for Tyler

Tyler answered all of these on 2026-10-28, each with the recommended option (item 17: the CMU download "as long as its safe"; item 16 lighting and face order stay Claude's defaults inside his outline choice).

1. **DECIDED (Tyler):** **Performance first:** fix the GPU budget in v5 before any look baseline. Every baseline then reports its ms and VRAM cost. Target: 60 fps at 1080p on an RTX 4060.
2. **DECIDED (Tyler):** **Timebox the mannequin bends:** two measured passes per joint, then judge "good under armour".
3. **DECIDED (Tyler):** **Mannequin bulk reference:** try Claude's numbers as a side-by-side first.
4. **DECIDED (Tyler):** **Global cooldown:** a 1.5 s offensive GCD. The lock is each move's own length, and heavier weapons auto-attack slower.
5. **DECIDED (Tyler):** **The house style stays a proposal** until one in-engine style frame is approved: the mannequin hero in a forest vignette, at day and at dusk, at play distance.
6. **DECIDED (Tyler):** **Face:** Solo Leveling is the primary owner, with JJK and adult Naruto/Sasuke as secondary. Solo Leveling: Arise is the 3D proof.
7. **DECIDED (Tyler):** **Female base:** an athletic warrior about 7.75-8 H and 1.68 m. The first slice needs her (Vessa, Iri).
8. **DECIDED (Tyler):** **Body families:** 4 families (a human base for Human, Elf, Asgardian and Fish-folk; Dwarf; Orc; Dragonite), all with the same 65 bone names. One shared animation library, retargeted through the BoneMap.
9. **DECIDED (Tyler):** **Rarity is shown in the UI only.** The model and icon are the same for every grade. Each grade gets its own frame shape and a corner letter.
10. **DECIDED (Tyler):** **Band palette for levels 1-40,** rebuilt around the approved Neralith:
    - Veyrite: orange-tan
    - Neralith: blue-grey
    - Kharzite: charcoal-red
    - Osvyrite: gunmetal with gold edges
    - Ilyrith: pale silver
11. **DECIDED (Tyler):** **Colour reservations:**
    - Teal is Anima only.
    - Red-orange is for enemy warnings only.
    - Tyler's orange stays his own Warrior's look and is not the class colour.
    - Combat effects may glow in their own colour; surfaces and items do not.
12. **DECIDED (Tyler):** **Dragonites** use cold light and gems.
13. **DECIDED (Tyler):** **Six legs** only on the Velluun line.
14. **DECIDED (Tyler):** **One Teral snap kit** for the family homestead and for player builds. One shared house, with props that change per origin.
15. **DECIDED (Tyler):** **Lighting:**
    - No real-time GI. SDFGI only if it measures 1.5 ms or less; VoxelGI indoors only.
    - AgX tonemapping.
    - Night moonlight blue-grey, so teal stays Anima's.
16. **DECIDED (Tyler):** **Faces under real light,** tried in this order:
    - real light plus a rim light;
    - normals copied from a stand-in head;
    - a face shadow map, only if the first two fail.

    Outlines on the player and the current target only, fading out past about 25 m.
17. **DECIDED (Tyler):** **Downloads** (Tyler's yes needed for each):
    - CMU mocap for the chop (79-1, already approved) plus a small strafe and backpedal set;
    - a CC0 head for the face tests.
18. **DECIDED (Tyler):** **Which Avatar:** Cameron's Pandora for the world, plus The Last Airbender only for elemental motifs.

## Critical path (production lead)

0. **Paperwork:**
   - Open a PR for this branch.
   - Tyler runs Sync-To-GitHub.
   - Push the local "PC sync" commit.
1. **Performance pass on v5.** This runs in parallel with step 2 and does not wait for it.
2. **Mannequin round 2** (rig baseline). Everything else waits on it.
3. **Chop clip and two-handed axe.**
4. **Forest zone baseline** at the forest v02 bar, after step 1.
5. **Character look:**
   - the face-shading test;
   - the T1 Veyrite Coat on the Human male;
   - the Veyrite longsword in the world.
6. **First effect:**
   - Measured Blow / Driving Charge, built from the existing `ground_slam.gd` kit;
   - Ruvashi beside Khorvask for creature scale.
7. **Code track, in parallel:** port saves, inventory, the quest runner and the HUD from v4.3.
8. **Kits:**
   - the Teral snap kit and homestead;
   - the female, civilian and dwarf bases.
9. **First playable:** home to inn, MQ01-02, about level 8-10.

## Cut or defer

- **Defer:**
  - bodies for the elf, orc, Dragonite, Asgardian and Fish-folk;
  - 6 of the 7 classes;
  - bands 6-10;
  - the full fit matrix;
  - the 8.5 H side-by-side;
  - the 50-player town stress scene;
  - creatures and bosses past level 40.
- **Cut for the first slice:** 6 of the 7 origins. Clash VFX polish stays as labelled stand-ins.

## Gaps nobody had tracked

- **Animation:**
  - no strafe, backpedal or turn-in-place, and no upper-body attack layer;
  - no source clips for 7 weapon forms;
  - no clip list per class for levels 1-40;
  - no face shape keys.
- **Gathering:**
  - feel and states: swing cadence, hit feedback on nodes, how a harvestable node reads, depleted and regrowing looks;
  - gathering effects.
- **Non-combat animation:** talk, sit, work, inn meal and bed.
- **Environment:**
  - Terrain3D layers, water (168 installed meshes), wind;
  - far silhouettes of the World Tree and the islands;
  - a metrics sheet and a scale lineup.
- **People and places:**
  - waygraves, Bartle's wagon, human enemies;
  - dungeon interiors D01-D03 and D13;
  - the family cast's faces.
- **Interface:**
  - icon families beyond items;
  - a type sheet;
  - world-space text over foliage;
  - a colour-blind check on the grade colours (D and C look almost the same).
- **QA:**
  - an automated look-QA suite (asset budget, weight sanity, texel density, ROM image diff, silhouette, glow and contrast, performance scene);
  - the test runner does not fail on ERROR lines.
- **Records:** STATUS lines, a stale START-HERE, and no PR for this branch.

## Where the reports live

The full reviewer reports are in this session's transcript. This page keeps the conclusions; the details now live in HOUSE-STYLE.md, the reference files and OPEN-QUESTIONS.
