# Review checklist â€” run before Tyler sees anything (Tyler, 2026-10-30)

"Scan this build like a hawk ... this goes for spells, crafting, building, NPCs, mobs, bosses, everything."
Every agent (Claude, Codex, helpers) runs this on every picture, clip and build step. Zoom in (crop and enlarge) â€” a thumbnail hides flaws. A result Tyler catches that this list would have caught is our failure. If anything fails: fix it, or tell Tyler plainly what is still wrong. Never pass work on the builder's own word; read its "Flaws" notes and treat each as a real flaw.

## 1. Every build (all types)
- **Shape:** looks like the real thing it stands for. No boxes, cubes, cylinders or primitive placeholders unless named `STANDIN_*` and said out loud.
- **Belongs:** same material, colour, scale of detail and style as its surroundings and its source (chips match the tree; weapons match the heroic look). Heroic and manly only (DBZ, Solo Leveling, Naruto adults, JJK, Slime, WoW, Diablo, Avatar, LOTR). Nothing toy-like, chunky-cute or plastic.
- **Scale:** believable next to the 1.8 m body (doors, tools, weapons, creatures, props).
- **Clipping:** nothing passes through bodies, limbs, head, ground, walls, trees or each other; nothing floats; feet on the ground; hands really grip.
- **Direction:** blades, axe heads, arrows, faces, spell origins and hit points face and land where they work.
- **Motion:** watch it moving, not just stills: no pops at loop seams, no foot sliding, no snapping blends, no T-pose frames, timing feels fast and clean.
- **Readability at play distance:** from the real gameplay camera at normal distance, in sun and in shade, through the plants. A close-up alone proves nothing.
- **Canon and decisions:** matches `docs/review/full-game-design/` and `studio/DECISIONS-DIGEST.md` (numbers, levels, costs, cooldowns, names, controls: click to use, E only for dialogue).
- **Works in the game:** wired into the real game path (not only a test scene); tests pass (`python -I tests/run_suite.py`, smoke + core + its own job); no errors or warnings in the log; save and reload keeps it.
- **Performance:** no visible hitch; within the 60 fps / 12 ms GPU budget on the 4060 for anything heavy (effects, crowds, foliage, bosses).
- **Picture quality:** subject large and clear (about 70% of the frame), no stray labels, arrows or debug markers, honest captions, old vs new side by side for any change.

## 2. Extra checks by build type
- **Combat abilities:** right clip per ability; hit lands on the canon hit time and visibly connects; weapon in hand, not through the body; cooldown, cost, GCD (1.5 s), range and targeting match canon; locked-in time never longer than the canon motion; cancel rules; hit feedback (sound, flash, number) present.
- **Spells and effects:** start at the hand or weapon, travel to and hit the real target; size and colour readable but not blinding; fade out cleanly; style matches the house look (no generic glow blobs); several at once stay within budget; ground markers show the true area.
- **HUD overlap (every screenshot, not only UI work):** nothing in the world (objective markers, distance labels, names, damage numbers) draws over a HUD panel, card, tooltip or dialogue; panels don't cover each other or the action they describe. Tyler caught "15 m" over the gather card twice on 2026-10-30 â€” check the tour's HUD shots and any play screenshot for this first.
- **Crafting and UI:** canon recipes, inputs, outputs and numbers exactly; icons match the item and the baseline icon style; text readable, no overflow or clipped text; every button works by mouse; costs and results add up; cancelling returns inputs; tooltips true.
- **Building and housing:** pieces snap and line up without gaps or overlaps; no z-fighting; placement preview honest about what is allowed; collision matches the visible shape; costs per canon; saves and reloads exactly.
- **NPCs:** look fits their people and role (never cute); idle life (breathing, looking, small moves); dialogue opens with E only; names, lines and quest hooks per canon; they stand on the ground, path without walking through things, and face the player when talking.
- **Mobs (creatures):** silhouette readable and distinct; scale right; walk/run/attack/hit/death all present with no T-pose; attack tell is visible before damage and matches canon timings; aggro, leash and retreat rules per canon; loot and XP once; corpse and respawn behave.
- **Bosses:** everything for mobs plus every phase change, telegraphed big attacks with clear ground or body warnings, arena fits the fight, camera stays usable, health thresholds and mechanics per canon, rewards and lockouts right, a full fight played start to finish.
- **World and environment:** compare against docs/specs/rebuild/world-references/WORLD-LOOK.md (lush, warm-lit, lived-in, vertical); no floating or buried props, no visible seams or holes, paths walkable, landmarks readable, lighting consistent, foliage does not hide important things.
- **Quests:** every step reachable, objective markers point to the right place, rewards paid once (receipts), save mid-quest resumes correctly, no dead ends.
- **Audio:** each sound matches its action and material, in time with the hit, sensible volume, no sudden loud clips, licence logged.

## 3. Before saying "done"
Ran it (not assumed). Watched it in motion. Looked at a zoomed picture. Checked sections 1 and 2. Wrote the journal, STATUS line and any decision. Then show Tyler â€” with any remaining flaw named.
