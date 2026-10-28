# Base body for the grey mannequin: how others do it, and what we already own (2026-10-28)

Asked by Tyler after the improvised mannequin failed ("stop guessing ... research stuff and get references, see what other people do"). Feeds the decision: what is the grey mannequin baseline built from.

Status: researched, **untested in our engine**. Labels: **SOURCED** = I opened the page and quote it. **LOCAL** = checked on the PC. **INFERRED** = my reasoning.

## Short answer
Do not model a body from scratch. Studios and solo devs start from a proven base mesh with clean deformation topology, on one shared humanoid skeleton, and build every character on it. We already own the right one: **Quaternius Universal Base Characters "Superhero Male"** (CC0, rigged, fingers), which the pilot already uses as its stand-in body and which **Tyler's orange warrior is built on**. Two free animation libraries for the same rig are also on the PC, including a tree-chopping clip.

## What others do (sourced)
- **Base meshes, not from-scratch bodies.** Blender Studio ships free human base meshes for exactly this: "It includes 17 separate meshes", "complete male and female figures", "versions for both photorealistic and stylised characters", "All are closed volumes with clean quad topology", for uses "including animation, motion graphics, game art and VFX", "available free under a Creative Commons CC0 licence" (SOURCED, [CG Channel](https://www.cgchannel.com/2023/06/download-blender-studios-free-human-base-meshes)). The official download page lists "Human Base Meshes v1.4.1", "CC0", "49 MB", "Updated: Jan 20, 2025", "Requires Blender 4.2 LTS or newer" (SOURCED, [blender.org asset bundles](https://www.blender.org/download/demo/)).
- **Rigged game base characters.** Quaternius Universal Base Characters: "6 game-ready character models in Superhero, Regular, and Teen proportions (male and female)", "rigged with a Humanoid rig allowing easy retargeting in any engine", "Compatible with the Universal Animation Library", "Average 13k tris", built in "Godot_v4.3", licence "Creative Commons Zero v1.0 Universal", "Free to use in personal, educational and commercial projects" (SOURCED, [itch.io](https://quaternius.itch.io/universal-base-characters)).
- **MakeHuman** exports: "Can I use exported models in a closed-source game?" "Yes", exports "licensed CC0" (SOURCED, [MakeHuman FAQ](https://static.makehumancommunity.org/oldsite/faq/can_i_sell_models_created_with_makehuman.html)). A separate app; realistic rather than heroic-stylised (INFERRED).
- **One skeleton for all humanoids** and armour modelled on the same base body: our own playbook, `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` §4-5 ("model every armor piece on the same base body, skinned to the same skeleton"; "One humanoid skeleton for ALL humanoids").
- **Heroic proportions.** "A heroic figure, used in the depiction of gods and superheroes, is eight-and-a-half heads tall. Most of the additional length comes from a bigger chest and longer legs." "An ideal figure ... is drawn at 8 heads tall" (SOURCED, [Wikipedia, Body proportions](https://en.wikipedia.org/wiki/Body_proportions)). Shoulder width of about 2-3 head widths comes from search summaries only (not page-verified).
- **Deformation topology.** Search summaries (not page-verified; Polycount pages blocked) agree on about three loops at elbows and knees, circular loops around the deltoid, and more loops on the compression side. Treat as leads; the bend test is the real check.

## What we already own (LOCAL)
- `C:\LocalStudio\Assets\THIRDPARTY\quaternius\universalbasecharacters\` — Superhero Male and Female (glTF for Godot, FBX), textures. Logged CC0 in `C:\LocalStudio\Assets\ASSET_LICENSES.csv` ("downloaded by Tyler from the official Quaternius itch.io page", 2026-10-11, scanned clean).
- Superhero_Male: 1.82 m tall, about 14.3k triangles (measured with the body render, eyes and brows included), skin with 65 joints: UE-style names (`clavicle_l`, `upperarm_l`, `lowerarm_l`, `hand_l`, `neck_01`, `Head`) and full five-finger chains with leaf bones.
- The pilot's `assets/character/standin_body.glb` **is** this Superhero_Male (objects: SuperHero_Male, Eyes, Eyebrows). Now copied into v5.
- **Tyler's orange warrior** (`C:\LocalStudio\3DWorkspace\warrior-orange\WARRIOR_ORANGE_CURRENT.blend`, canon's personal-character benchmark) is built on **SuperHero_Male** plus `arm_warrior_*` armour pieces (37.5k triangles in total).
- Universal Animation Library 1 and 2 (CC0, same rig): 43 + 43 clips, including `TreeChopping_Loop`, `Farm_Harvest`, `Farm_PlantSeed`, `Farm_Watering`, `Sword_Idle`, `Sword_Attack`, `Sword_Regular_A/B/C`, `Sword_Heavy_Combo`, `Sword_Block`, `Idle_Loop`, `Walk_Loop`, `Jog_Fwd_Loop`, `Sprint_Loop`, `Roll`, `Interact`, `PickUp_Table`, `Hit_*`, `Death01`; root-motion and in-place versions.

## Options
| Option | What | Cost | Trade-offs |
|---|---|---|---|
| A (recommended) | Superhero_Male as the grey mannequin, keep its Quaternius humanoid rig and weights; bend test; Godot import with BoneMap; UAL clips as the first motions and references | Lowest; no new download | Same body as Tyler's warrior; proven CC0 rig; their weights still need our bend test; 1.82 m vs our 1.80 m reference (scale check) |
| B | Same mesh, re-rigged with Rigify + Rigodotify (the 2026-10-27 route) | Medium-high | A control rig for hand-keyed animation; loses direct UAL compatibility unless retargeted |
| C | Blender Studio stylised male base mesh, then Rigify | High; needs a 49 MB download (Tyler's OK) | Very clean topology for sculpting; no rig or game clips; not what the warrior uses |

## Gaps and what is untested
- Update 2026-10-28 night: the mannequin imports in Godot 4.7.2 with the BoneMap applied (skeleton `GeneralSkeleton`, humanoid bone names) and the clips play (core tests 4/4). `TreeChopping_Loop` is unarmed and one-handed (hands 0.88-1.16 m apart); see `2026-10-28-two-handed-chop-routes.md`. Not tested: the clips on our player controller.
- The Superhero_Male's head-unit proportions are not measured yet (target from Tyler: 8 heads; Wikipedia's heroic figure is 8.5).
- Deformation-topology rules above are from search summaries only.
