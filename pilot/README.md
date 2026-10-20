# Immersive Anima — woodland art pilot

**Early working pilot, not final visual acceptance or a campaign beta.** All project files, editable construction code, copied assets, adapted Blender source and evidence are under `C:\LocalStudio\GameEngine\anima-visual-pilot`.

Double-click `Start-Pilot.cmd` to run with the recorded Godot installation. Open `project.godot` to edit. This is a separate project; it does not load the original game's autoloads or saves. It preserves the measured homestead/trail ground and records the original world origin in `data/pilot.json`.

Controls: WASD move, mouse look, Shift run, Esc release mouse, click capture mouse again. N toggles the day/night lighting study; M fades the forest ambience out/in. F6/F9 save/load pilot position in `evidence/player_checkpoint.json` only. The body is the existing licensed scale/motion reference with the existing shared walking/idle library; it is not the approved final player appearance or an implemented class.

## Gathering motion and work-face dressing — checkpoint 25

Six low foliage clumps now bend down around resource working areas without moving their XZ anchors or changing canopy placement. Quiet CC0 positional wood-hit audio is timed to confirmed single-hand strikes and obeys M mute. Render-time tool attachment checks replace the old timing diagnostic.

Refreshed 41 resource/equipment/save cases, 84 fit samples per resource, actual input/payout review and both gathering encounters with six phase captures. Confirmed strike contact under 3cm in tested encounters; rendered hand attachment origin error 0m at captured phases, 14 debris bursts, 7 wood sound plays and nonzero captured work audio with M-mute verification. Full 17-target GPU walk/save, day/ambience signal and night were refreshed for the lowered foliage; subsequent wood-audio lifecycle passed the focused input/motion runs. Tree/native, deliberate camera and headless route reports retain earlier coverage. No player visual or listening acceptance.

M mutes ambience and wood strikes. Ore impact audio is still pending. The character remains a gray motion reference. Read `CLAUDE-RESUME.md` for the current continuation and known gaps.

## Grip and swing arcs — checkpoint 27

The right hand now holds each tool with a fitted four-finger grip on the measured handle and a separately solved thumb; the arm follows per-tool axe and pick arcs (separate wind-up height, wrist cock, late wrist snap, rebound) instead of the sword clip. `-- --grip-legacy` restores checkpoint 26. All gathering tests and the 130-approach sweep pass; before/after review pairs are in `evidence/grip-review/compare`. The arcs read clearly better; the grip is still loose and the wind-up deforms the reference shoulder. Not visual acceptance. See `CLAUDE-RESUME.md`.

## Independent reach inspection — checkpoint 26

Independent impact-pose sweep checks 130 clear, fitted approaches across all 11 starter resources. No gameplay or scenery change since checkpoint 25; per-node worst positions are recorded for further polish. The headless sweep passed an 8cm target tolerance, with worst measured error 0.0683m. This is one impact phase, not rendered motion or every-angle player approval. Checkpoint-25 evidence remains: 41 resource/equipment cases, two rendered gathering encounters under 3cm, rendered attachment checks, real input/payouts, work sound signal/mute checks, 17-target GPU walk/save and refreshed day/night.

## Profession equipment — checkpoint 21

Ability keys are reserved for combat, not tools. Use the **Tools / profession gear** button (Esc releases the mouse) to equip an owned axe and pick in separate slots. The resource automatically selects its matching equipped implement. Hold the **Use** action (**E** default) to gather once; release before repeating. Combat input, moving, changing equipment or opening the tool panel cancels work. Missing tools explain the requirement. Combat weapons are never swapped.

Equipment, inventory, raw XP and depletion persist together; old pilot saves are backed up on migration. Primary ability defaults remain 1–0/-/=; Shift variants for the second 12-slot bar are recorded for future integration. Combat itself is not implemented in this art pilot. F6/F9 save/load pilot position; F5 is reserved for the planned party binding. See design chapter 60 and `data/input_contract.json`.

## Starter resources — checkpoint 20

Eight permitted young Thaelun trees (three original growth shapes), five protected maturing trees and three surface-fitted Veyrite ore faces. The previous manual 1/2 selector is superseded by profession equipment above; approach within 2.8m and **hold Use (E)** with a clear view. Base gathering is ten seconds, three materials and fifteen skill XP. Inventory/raw XP/depletion persist separately in this pilot; five-minute renewal requires you to leave the immediate area. Giant canopy trees stay protected. These are canonical starter item IDs, with pilot-local node placements, not atlas changes. Tool models/procedural swings now exist as studies (checkpoint 22); polished action animation, skill level advancement and full recipe crafting remain future work.

Sources and exact boundaries: `source/starter-resource-review.json`, `data/starter_resources.json`; editable young-tree files and generator in `source/`. Current views: `evidence/starter_thaelun_grove.png`, `veyrite_ore_face.png`, `woodcutting_input.png`, `mining_input.png`.

## Actual work

- Installed 321×321-metre terrain sample and physics heightfield, with a blended soil/path material; the homestead/trail origin is unchanged.

- Original procedural timber homestead, curved roof, framed windows/shutters, open doorway/threshold, lanterns, pottery, tableware, travel bag and work area. Source is `scripts/pilot.gd`; architecture and interior materials still need polish.

- Adapted licensed canopy with measured trunk-base anchoring, original buttress/vine wrappers, physically based materials, curved native leaf meshes, understory and rocks. Editable sources are `source/thaelun_canopy.blend` and its 37,741-triangle background derivative. Irregular background planting now provides deeper forest layers.

- Walking controller, shared skeletal idle/walk animation, camera collision ray, pilot-only position persistence, canopy wind and restrained pollen.

- In-engine rendered views and physics traversal reports under `evidence`.

- Checkpoint 03 adds original pleated fan plants, clustered low-poly instanced groundcover, upper side-wall infill, exposed rafters, benches, storage and day/night lighting with working porch lights. These plants and household meshes are authored in `scripts/pilot.gd`.

- Checkpoint 04 adds an editable high-crown tree variant, multiscale ground colour variation, translucent window glass and quiet licensed forest ambience with indoor attenuation/filtering. `--capture --audio-proof` checks actual mixed audio, wraps the loop, and sends two M-key events to verify mute/unmute; evidence is in `render-capture.json`. Listening quality is still awaiting review.

- Checkpoint 05 adds original violet cup-flower studies, rear window/wall framing and four additional review views. The flowers are decorative studies, not assigned gathering resources. `--capture-details` saves close foliage, house rear, reverse trail and root-contact views. `--verify-circuit` walks 17 targets around the house, inside/outside, along the trail and back while rotating the camera; its physics report records grounding and camera obstruction handling.

- Checkpoint 06 adds one original Thaelun tree specimen beside the far trail (local x72,z53), following the saved pale segmented trunk/broad fan-leaf direction. Editable Blender source and a deterministic construction script are in `source`; `--capture-native` saves four dedicated in-engine inspection views. It is a shape/material study, not an approved production replacement for the scanned background trees. Current geometry is 139,109 triangles; bark fidelity, fine surface artefacts and canopy growth still need refinement.

- Checkpoint 07 smooths the specimen's branch/root growth curves and scales collars with branch thickness (135,101 triangles). Isolated render comparisons traced the fine pattern primarily to the wide sun shadow penumbra. The pilot now keeps high-quality filtered shadows with zero angular sun penumbra and leaf-card alpha cutouts; viewed bark/ground shadows are cleaner. The native tree still needs art refinement. Audio now stops/releases before quitting; the targeted verbose exit audit is clean. Diagnostic evidence and limits are in `source/native-surface-diagnosis.json`.

- Checkpoint 08 adds shallow bark relief, pale triplanar surface detail from the existing licensed bark maps, irregular fan edges and leaf age/edge colour variation. Godot import inspection confirms colour data on all 21,660 imported fan vertices. The tree remains one art-study specimen; this is not permission to mass replace the canopy. Runtime shaders are part of the material source; the Blender preview alone does not show the final Godot material.

## Acceptance boundary and next work

The first older-asset render was rejected internally for poor scale and flat bright foliage; it is retained under `evidence/iteration-01`. The current scene is still below the chosen forest-v02/Aion-quality target. Do not mark the visual gate accepted or mass-produce from it yet.

Next: improve house material repetition and remaining furnishing/join detail; close low horizon gaps and inspect root/collision fit from more angles; add genuinely distinct canopy species beyond the current silhouette variants; refine low foliage density; replace the reference body after ownership/reference inspection; listen to the ambience and decide whether to replace recognizable source animal calls with original fictional wildlife. The complete visual target still needs work. Review in motion and at gameplay distance, then perform longer performance and navigation/camera checks before expanding.

Audio source/licence/provenance are retained in `assets/audio` and `source/audio-intake.json`. This is a local working project and backup. Do not distribute raw Sonniss sounds as a standalone asset pack or feed them into AI sound tools/training. Build releases must embed sounds under their licence.

Some intake assets are candidates and are no longer instantiated. Presence in `assets` does not mean approval or integration. Keep source provenance and licence files. Do not rewrite source catalogue assets to make a variant.

## Reproduction

Intake: `C:\LocalStudio\Docs\review\full-game-design\production\prepare_visual_pilot.py` (originals copied, never modified). The source-copy of this script is retained here. Keep the stand-in `.import` bone-map settings: `GeneralSkeleton` is required by the shared animation library. The original `.blend` is in a `.gdignore` source folder; runtime uses its exported `.glb`.

Build canopy: Blender 5.2 `--background --python source/adapt_canopy.py`. Import the Godot project with `--headless --editor --path <pilot> --import --quit`. Run `--headless --path <pilot> --fixed-fps 60 -- --verify-interior` for the complete doorway/interior/return/trail test. Run a real rendered Godot session with `-- --capture` for the four review views. Save logs with the build revision.

An editor settings safe-save warning occurred during import on this workstation; imported resources and actual runtime must be checked separately. No antivirus/security or global editor settings were disabled. Headless fixed-timestep results are not frame-rate evidence; actual render data names the adapter and settings and is only a short sample, not a whole-game performance guarantee.

For continuation, read `CLAUDE-RESUME.md`, the full design chapter 59, and the updated checkpoint manifest.

Checkpoint 09: use `--capture-native-motion` for continuous 24–82m camera travel and five GPU samples, including two stationary-camera live-wind frames. `evidence/native-import-inspection.json` now records actual generated LOD triangle counts. Neither generated levels nor a bounded camera pass constitutes final art or motion acceptance. Geometry and gameplay remain unchanged from checkpoint 08.

For unobstructed tree inspection add `--native-isolated`; this hides other geometry only for the motion review. The stored report uses that mode. Prior forest-context captures are preserved separately. Visual review still finds repetitive canopy tiers, so this is not a replacement-ready hero tree.

Checkpoint 10 refines only the original native tree: 15 uneven scaffold limbs, forked twigs, attached petioles and 73 varied fans replace repeated leaf rows. Editable Blender source and generator are retained; current native captures/import/motion evidence refer to the new GLB. Tree art is still a study, not approved for mass forest replacement.

Checkpoint 11 adds smaller inner crown fans (111 total) and specimen-only leaf colour/roughness/backlighting adjustments. Other foliage defaults are retained. Current native import/capture/motion evidence is refreshed. Use the pilot-local APPDATA directory for headless editor imports, matching Start-Pilot.cmd; the previous safe-save warning did not recur in that isolated import.

Checkpoint 12 adds uneven terrain-fitted trail-edge plants and fallen leaves, retaining walking and future-site exclusions. These are decorative only. `--capture-native-ground` renders four tree views at local terrain +1.8m camera height. `source/checkpoint-work.json` records milestone-specific coverage for checkpoint sealing.

Checkpoint 13 adds dimensional exterior boards and closes narrow door-side panel gaps. `Review-Walk.cmd` runs a fully rendered automatic 17-point house/trail route and saves seven camera views plus evidence. It is a repeatable art/navigation review, not a campaign or manual camera acceptance test.

Checkpoint 14 refines interior wall/floor boards and adds `--camera-review` for three obstructed positions plus a clear doorway. Close-camera reference-body fading restores room visibility. The current full rendered route and camera checks pass; contact refinement, art and manual review remain. Authored asset ownership/source pointers are in `source/authored-asset-register.json`.

Checkpoint 15 seats tableware using measured imported table/cloth triangle surfaces. `--capture-table` and `--capture-table --capture-night` produce focused contact views. See source/table-contact-review.json for measured gaps, coverage and remaining art limitations.

Checkpoint 16 adds restrained diffuse-only interior bounce fill (.10 day/.45 night), retaining global forest lighting. Fresh day/night table, night exterior and day/audio views are saved. This is an art lighting approximation, not a GI bake or final visual acceptance. Claude quick-start and exact coverage are current.

Checkpoint 17 adds seven derived CC0 rock shapes, 43 colliding moss outcrops, 46 original cyan fronds and 38 original violet flower spires, composed against forest-v02. `--capture-ecology` produces four detail views. Source attribution, editable rock source, import/LOD checks and complete rendered route evidence are retained. More low foliage overlap is still needed.

Checkpoint 18 fills irregular gaps with overlapping low foliage and improves the moss-rock review angle. Source/forest-reference-comparison.json records specific reference gains and remaining canopy/midstory/lighting gaps. Current rendered route and views pass technical checks; visual acceptance is still pending.

Checkpoint 19 adds bowed/staggered green midstory variants, with position-based wind phase on accent materials. Together with checkpoints 17–18 this provides moss outcrops, cyan/violet accents and dense low foliage in several height layers. Current rendered route/save and views pass technical checks; source/forest-reference-comparison.json records remaining canopy/lighting/art gaps.

