# Idle, flame and menu polish — October 15, 2026

## What was made

Restored Warrior Orange's relaxed standing idle through `data/characters/warrior_orange.json` and `scripts/avatar/avatar.gd`. Refined flame surfaces and Chain Snare in `scripts/combat/flame_fx.gd` and `shaders/fx/`. Removed Echo's hard orb highlight locally and added the title build/scan in `scripts/ui/`.

## Wins

- Compared checkpoints: the 07:42 avatar used the shared relaxed idle; the later update introduced an automatic raised-blade pose. Current body and extra-animation GLBs match the 11:01 checkpoint. The guard clip has no obvious rotation jump at its loop boundary. The changed default pose was the clearest match to Tyler's idle complaint.
- GPU checks confirm lowered arms at rest, both swords present, the combat pose still callable, and an attack returning to relaxed idle. Explicit guard remains available.
- Flame strips now have intermediate rows and curl away from their planes; uneven flame height and softer edges break up uniform bands. Chain Snare bends between its endpoints. Ring rotation now follows elapsed tween progress instead of adding a fixed turn per rendered frame. Attack timing, damage and hit areas were not changed.
- Echo's hard white highlight is disabled on her material instance. The shared world glass remains unchanged. The title reveals in place with a scan and Echo sweep; reduced motion skips it and menus remain usable.

## Flaws

- Flame work is a first visual pass. Some rings still read as bands, bright overlap can obscure the body, and attack animation poses need further motion review. Restoring idle does not prove every combat animation is refined.
- The title is a conservative geometric font treatment; it has not received Tyler's visual sign-off as the final sci-fi/cartoon identity. Echo's sweep passes close to the emblem.
- The new idle was checked in a dedicated Godot character stage, not a long player-controlled combat session in the live map.
- No broad claim that every historic test or every studio project is healthy.

## Lessons

Compare saved code and assets before blaming interpolation. Separate a changed pose from a broken animation loop. Time simulation tests using simulation ticks: the older ability test mixed wall time with accelerated fixed-FPS execution and missed landing/glide windows. Keep original captures and backups for comparison.

## Numbers

6 idle checks passed on the GPU. 10 menu/Echo checks passed on the GPU. The existing ability kit check passed all 25 checks after its two wall-time waits were corrected to simulation ticks; the original run had 2 timing failures. Flame ribbons now use 6 rows instead of 2, increasing their geometry; representative live-game performance still needs measurement. Test saves are isolated under `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/userdata`.

## Honest rating

Idle restoration: 100% of the narrow regression target in the dedicated test, not 100% of character animation quality. Flame appearance: approximately 60% toward the requested organic, living-fire goal, a subjective first-pass assessment with no prior comparable numeric baseline. Menu title: approximately 75% toward the stated brief, also subjective. These scores are not user approval.

## Next

1. Review Warrior Orange's idle and combat in the live map, focusing on transitions, arm positions and effect/body readability.
2. Refine flame volume, trail shape and ability poses without losing clear hit timing.
3. Continue the saved map art and gameplay brief using Studio Library materials.

Evidence: `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/idle-gpu.log`, `polish-gpu-final.log`, `combat-gpu-timed.log`, `warrior-relaxed-idle.png`, `warrior-after-attack.png`, `title-building.png`, `title-finished.png`, and the `combat-after/` captures.

Original changed files are backed up under `C:/LocalStudio/GameEngine/_checkpoints_v43/codex-fixes-20261015/`.
