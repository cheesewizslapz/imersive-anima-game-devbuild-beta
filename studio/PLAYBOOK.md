# Studio Playbook — how a professional designer works on this game
Version 1 (2026-10-19). Methods, checklists and budgets. Lessons from our own work live in `LESSONS.md`.

## 1. Vision and pillars
- **Pillars**: 3–5 short statements every feature must serve (for example "the world is alive without you"). A feature that serves no pillar gets cut or parked.
- **Player fantasy**: one sentence on who the player gets to be.
- **Core loop**: the 30-second loop (move, gather, fight), the 5-minute loop (finish an errand, craft, level a skill) and the session loop (reach a place, beat a boss, unlock a region). Every system must feed at least one loop.
- **Experience goals**: what the player should feel at each beat. Write these before mechanics.

## 2. Design documents
- **One-pager** per feature: goal, player-facing description, which pillar and loop it serves, rules, numbers, open questions, what is cut.
- **Spec**: states, inputs, outputs, edge cases, failure cases, UI and feedback, save data, tests.
- Paper design is cheap; code is expensive. Answer "is this fun and clear?" on paper or in greybox first.
- Name the source of truth for each topic. When two docs disagree, log it in `OPEN-QUESTIONS.md`.

## 3. Prototype → vertical slice → production
1. **Greybox**: plain shapes, placeholder numbers, real controls and camera. Test the feel.
2. **Vertical slice**: one small area at final quality across every discipline (art, audio, UI, combat, performance). It proves the pipeline and gives the true cost per area.
3. **Production**: repeat the proven recipe. Do not invent new pipelines mid-production.
Gate each step with a playtest and a performance check.

## 4. Systems and balance
- Keep all tunable numbers in data files or sheets, never hard-coded.
- **Economy**: list every faucet (where things come from) and every sink (where they go). Watch time-to-earn against time-to-spend.
- **Progression curves**: model XP, damage and costs in a sheet first; check level 1, mid and max for broken ratios.
- **Combat numbers**: time-to-kill, damage per second, stagger windows and recovery frames per weapon class.
- Change one variable at a time when tuning; record before and after.

## 5. Combat and game feel
- **Attack phases**: anticipation (wind-up), action (active frames), recovery. Readable wind-ups make enemies fair.
- **Feedback stack** on a hit: hit-stop (a few frames of freeze), camera shake, flash, particles, sound, controller rumble. Small amounts layered beat one big effect.
- **Forgiveness**: input buffering, coyote time (a short jump grace after leaving a ledge), generous hit-boxes for the player, tight ones for enemies.
- **Animation priorities**: responsiveness over realism for player moves; realism for idle, gather and ambient life.
- **Camera**: never let it fight the player; collision pull-in, lock-on framing, readable during big attacks.

## 6. Level and world design
- **Landmarks** visible from far away for orientation; paths lead toward them.
- **Weenies and breadcrumbs**: a big attractive object pulls the player; small rewards lead the way.
- **Gating**: soft gates (difficulty, darkness) before hard gates (keys, abilities). Every gate should hint at its key.
- **Pacing**: tension then release; combat, exploration and rest alternate.
- **Readability**: climbable, breakable and interactable things share one consistent visual language.
- Measure the live terrain before placing large props; plan on the final surface, not the starting shape.

## 7. Narrative
- Lore stays in one locked canon file; every quest checks against it.
- Show through the world (ruins, creature behaviour, item text) before cutscenes.
- Quests: clear goal, a reason to care, a choice or twist, a reward that ties into a loop.
- Each main character gets a want, a fear and a change.

## 8. Art direction and assets
- Reference boards per area: shape language, palette, lighting, materials. Judge new work next to them.
- Judge silhouette first, then values (light and dark), then colour, then detail. Detail cannot fix a weak silhouette.
- Check at three distances (far, mid, close) in the live engine, not only in Blender renders.
- **Blender → Godot**: apply transforms, metres as units, Z-up to Y-up handled by the GLB exporter, sensible names, export GLB, keep the `.blend` and generator as the editable source.
- Log every outside asset (source, licence, link, date) in `ASSET-LICENCES.md` before use.

## 9. Performance budgets (RTX 4060, 1080p target)
| Item | Budget (starting point, tune with real measurements) |
|---|---|
| Frame time | 16.6 ms (60 fps); GPU under 12 ms in busy scenes |
| VRAM | under 6 GB, leaving headroom |
| Draw calls | a few thousand at most; batch with MultiMesh and shared materials |
| Hero character (close-up, single) | about 30–60k triangles (starting point) |
| Player character in a crowd (many on screen) | about 8–20k triangles for the full outfit (from the MMORPG playbook; untested here, confirm by measuring) |
| Weapon / small prop | about 500–3k / 100–1.5k triangles (playbook figures; untested) |
| Large landmark | use LOD; far versions must actually be selected in the live scene |
Tools: Godot profiler and monitors, visibility ranges (LOD), occlusion culling, MultiMesh for foliage, baked lighting where possible. Measure warmed frames over a fixed camera path, and state that it is a local observation.

## 10. Audio
- Every action has a sound; layered sounds (impact + material + tail) beat one sample.
- Mix buses: music, ambience, effects, UI, voice. Duck music under important sounds.
- Respect licences: raw licensed libraries stay off the repo.

## 11. UI and UX
- The player always knows: where am I, what can I do, what just happened, what next.
- Fewer HUD elements; show them only when relevant.
- Accessibility: remappable controls, subtitles, colour-blind-safe signals, adjustable camera shake and text size.

## 12. Playtesting
- Write the question first ("can a new player find the tree entrance without help?").
- Watch, don't explain. Record where the player gets stuck, bored or confused.
- Separate observation (what happened) from interpretation (why) from fix.
- Re-test the same route after a fix.

## 13. Scope and production
- **Definition of done**: works in the live engine, tested at the real physics rate, meets performance budget, journal entry written, untested parts listed.
- **Cut list**: keep a list of features moved out of scope; cutting is a design skill.
- **Risk list**: top risks with likelihood, impact and the cheapest test that would reduce each.
- **Estimates**: give a range and say what drives it; compare with past entries in `journal/`.
- Small, reviewable pull requests; one topic per branch.

## 14. Postmortem (after each milestone)
What went right, what went wrong, what to keep doing, what to stop, what to try. Promote lasting lessons to `LESSONS.md`.

## 15. Tools and tricks (add to this)
- Saved-mesh review (2026-10-31): `docs/specs/rebuild/varesh/review_saved_mesh.py` runs in separate background Blender, renders four views from a detached evaluated mesh, checks source hashes and exits. Tested on the small lesson checkpoint only. It does not see unsaved desktop edits, modify geometry or prove creature quality; per-angle framing is fitted, not a fixed before/after camera.
- Godot: MultiMesh with spatial chunks for foliage; visibility ranges for LOD; isolated save paths and disabled autosave in tests; time tests by simulation ticks, not wall-clock time.
- Blender: run generators headless and require a final `DONE` marker; inspect stderr because Blender can exit with success after a Python error; keep separate random streams so changing one look does not move unrelated geometry.
- Blender mouth-seam technique (2026-10-31): Offset Edge Slide can surround a selected seam with support edges. Explicitly reselect the original seam before recessing and beveling it. Tested only on the disposable patch in `docs/specs/rebuild/varesh/mouth_topology_proof.py`; the same-camera renders and boundary checks prove connectivity, not head anatomy or a complete mouth. The guarded script refuses existing evidence and loaded source files.
- Reviews: same camera before and after a repair; keep a close-up of each problem and re-check it in the live engine.

## 16. Asset and animation pipeline rules (from the MMORPG Asset & Animation Playbook, 2026-10-19)
Source: `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` (written for Godot 4.6; we run 4.7.2). These are procedures awaiting proof in our own engine: adopt each only after the golden asset passes.
- **Golden asset per category** (one prop, weapon, armour piece, humanoid, creature, building piece): take each all the way into Godot (lit, animated, collision) and write down the settings that worked; every later asset copies it. Cost now: about a day per category. Cost later: re-fixing every asset made before the rules existed.
- **Locked scale and axes**: 1 Blender unit = 1 m = 1 Godot unit; apply transforms before export; one facing convention tested with the golden asset. Template `.blend` holds a 1.8 m reference mesh and a 1 m cube.
- **Origin rules**: characters and props at the feet, weapons at the grip point, doors at the hinge, modular pieces at a grid corner. (Matches the candidate weapon axis rule, which is still an open question for Tyler.)
- **Naming**: `SM_` static, `SK_` skinned, `A_` animation, `M_` material, `T_` texture (`_D`, `_N`, `_ORM`), `WPN_`, `ARM_`, `PRP_`, `ENV_`. Do not rename existing files for this; use it for new ones.
- **One humanoid skeleton and one BoneMap** for every humanoid; scale proportions with bone lengths, not object scale. Creature families get one shared skeleton each.
- **Post-import script and batch exporter**: apply collision layers, shared materials and metadata automatically on import; export every collection to `.glb` from one Blender script. Never fix the same thing by hand twice.
- **Master shader per category with a colour-mask tint**: one mesh can cover 5–10 crafting tiers by tinting.
- **Crafting-to-animation list**: every gather and craft action in the recipe tables maps to a named clip or a documented reuse of one. Gathering and crafting clips are the ones people forget.
- **Upper/lower body split** in the AnimationTree so attacks and casts play over locomotion; **in-place clips with server-driven movement**; animation events (hit frame, sound, effect) from markers or method tracks, never hard-coded timings.
- **Open items this does not settle**: frame rate (the playbook says 30 fps; our frame rate is still undecided), root-motion policy, and whether the 8–20k crowd budget or the 30–60k hero budget applies to the player body.

## 17. Asset standard for the rebuild (Tyler made these standard on 2026-10-27)
Sources: `docs/research/2026-10-27-blender-every-area-for-games.md`, `docs/research/2026-10-27-blender-godot-pro-workflow.md`, `docs/research/2026-10-27-animation-rigging-gathering.md`. Every rule is untested until the first golden asset (the grey test mannequin) passes in Godot. Fix a rule in this section the moment the mannequin shows it is wrong.
- **One baseline per asset type, approved by Tyler, before any more of that type.** No bulk build-outs.
- **Template .blend:** metric units, 1 unit = 1 m, a 1.8 m reference person in every file. Origins at the feet for characters and props, at the grip for tools and weapons, at the hinge for doors.
- **Bake procedural materials to image textures.** Godot does not run Blender node materials. AO goes in the glTF occlusion slot.
- **Texel density:** one pixels-per-metre target per asset class, checked with Texel Density Checker. The number gets set on the mannequin baseline.
- **Godot name tags on import:** `-col`, `-convcol`, `-colonly`, `-occ`, `-noimp`, `-vcol`. No collision or materials fixed by hand after import.
- **One shared asset library** through Blender's Asset Browser, for approved kit pieces, rocks and plants.
- **Geometry Nodes makes variants**, which are realized and exported one by one. Scattering happens in Godot (MultiMesh or Terrain3D).
- **Leaves:** alpha scissor (cut-out) with backlight, normals transferred from a sphere or hemisphere, back-face culling on wherever the asset allows.
- **Hand-made LODs** for hero trees, ruins and buildings. Automatic LODs only for small props.
- **Characters:** a game rig with deform bones only, at most 4 weights per vertex (Normalize All, Limit Total = 4), a range-of-motion bend test before any animation, a BoneMap on import.
- **Animation:** real clips (hand-keyed or from mocap reference) blocked in key poses for Tyler's OK, then smoothed. Code only places the player and nudges the hand near contact.
- **Every asset passes a height and scale check** against the 1.8 m reference and its canon description before placement (see `docs/specs/rebuild/tyler-feedback.md`).
- **Sources:** the studio catalogue first (it already holds 2,878 Poly Haven CC0 items), adapted to our world (canon ch59 order); every outside asset logged in `studio/ASSET-LICENCES.md`.

## 18. The build council (Tyler, 2026-10-27)
Every build step (model, scene, UI, sound, animation, area) goes through the build council before Tyler sees it: the saved workflow `.claude/workflows/council-review.js` (args: what, files, images, notes).
- Five seats review independently: canon keeper, Tyler's eye, art director, player and readability, tech and performance.
- A step reaches Tyler only if most seats pass it and no seat finds a blocker. Otherwise fix, then run the council again (at most 2 rounds, then show Tyler honestly with the open problems).
- The council's ranked fixes and questions go into the journal. Its questions for Tyler go to him as tap-to-answer choices.
- The council never replaces Tyler's approval. It makes sure what he sees is worth his time.
