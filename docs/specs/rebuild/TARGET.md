# Rebuild target (one page) — step 0

Started 2026-10-27 with Tyler. Every later step and agent prompt points here. It must match canon chapters 11, 31 and 59. Nothing here overrides canon.

## Look keyword
**Bold shapes, real light, with an anime touch, in an alien ancient woodland.**
- 75% **B**: bold, designed shapes and colours with believable materials and light (example game: Avowed).
- 25% **A**: anime character appeal: faces, hair and clean silhouettes. **Updated 2026-10-28 (Tyler): manly, heroic anime and fantasy, not cute/feminine anime.** Examples: Dragon Ball Z, Solo Leveling, Naruto/Boruto, Jujutsu Kaisen, Reincarnated as a Slime, World of Warcraft, Diablo, Avatar, Lord of the Rings/The Hobbit. (Blue Protocol: Star Resonance is no longer an example.) The merged house style built from these references is `docs/specs/rebuild/HOUSE-STYLE.md` ("Heartwood Heroic", proposal until Tyler locks it).
- **C** shapes the world: huge alien growth, filtered canopy light, a hidden wider world (example game: Avatar: Frontiers of Pandora; same feel as the canon Avatar jungle reference).
- The example games show feel only. We copy no assets, designs or names.
- Canon check: matches ch11 ("clean expressive characters and natural materials" in one lush world), ch31 (Avatar jungle leads foliage, light and materials) and ch59 (cinematic 3D; the painted storybook finish is rejected).

## Reference images (Tyler picked, all already in canon)
Files are in `docs/review/full-game-design/references/` (PC master: `C:\LocalStudio\Docs\review\full-game-design\references\`).
1. `forest-visual-target-v02.png`: approved forest target (denser canopy, hanging growth, filtered sun).
2. `forest-cinematic-user-reference.jpg`: Avatar jungle frame (close giant leaves, green and violet life, light through leaves).
3. `aion2-quality-user-reference-01.jpg` and `-02.jpg`: the finish quality bar for creatures, rock, mounts and the whole world.
4. `forest-painterly-user-reference.jpg`: West Studio painterly; used **only** for shapes, scale and depth layers, never the painted finish.

## Finished-game detail bar (Tyler, 2026-10-27)
The forest v02 concept image (`forest-visual-target-v02.png`) is the level of detail the **finished in-game woodland** must reach: dense layered canopy, huge mixed green and violet foliage, moss-covered giant roots and rocks, light shafts, a worn winding path, ferns and flowers at every height. Tyler: "this is one example of how detailed I want the world to look when we're done; this would be like the woodland area." Other regions get their own equivalent bar later.

## Tie-breaker
**Readable play wins.** When beauty and readability clash, the player must always see where to go, what is attacking them, and the HUD. Example: a beautiful fog bank that hides the trail and a wolf's wind-up gets thinned. (Canon ch11: the player silhouette stays clear; VFX never bury characters or warnings.)

## Sound pillars
1. **The world leads, music follows.** Water, foliage, tools and creatures carry the space; music stays restrained and ordinary speech stays clear under it.
2. **Every threat is sound + sight.** An enemy tell has a wind-up sound, then a spatial hit. Sound never replaces the visual cue.

Canon's other audio rules still apply but are not headline pillars: homeland sound sets (a small instrument and environment vocabulary per people) and story motifs (Maren, Mother, Salarn, Ashkarath) from ch11.

## Review routine
One small step at a time. Show it (picture, short clip or quick play), Tyler approves, then the next step. Judge revisions with the same camera and light.

## Plan order
Tyler confirmed the full order on 2026-10-27: 0 target, 1 review, 2 feel, 3 golden references, 4 player guide, 5 paths and towns, 6 story and NPCs, 7 vertical slice.

## Build check
2026-10-27: the rolled-back build passed the headless smoke suite 15/15 (`python -I tests/run_suite.py`, run 20261027-204958; 1 known Terrain3D editor warning tolerated). This proves it loads and the data checks pass, not that it plays or looks right. Step 1 (Tyler plays a short route) covers that.

Step 0 is done.
