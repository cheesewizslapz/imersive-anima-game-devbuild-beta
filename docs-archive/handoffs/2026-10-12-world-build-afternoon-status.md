# World build: where everything stands (Oct 12, 2026, ~2:45 pm)

The world-build chat's afternoon layout: what shipped, what's building, what's queued, every decision Tyler made today, and where things live. It follows `handoffs/2026-10-12-where-everything-stands.md` (morning). The live short list is `handoffs/2026-10-10-next-list.md`, and the mechanics plan is `ideas/2026-10-12-mechanics-test-chunks.md`.

## 1. Shipped today
- **v3.1** (morning): pause menu, settings, save/load, saved locations, keybinds, planet view, picker grid, and Korvax and Gorran painted from their cards.
- **v3.2** (~1:45 pm):
  - **the big gazebo:** 13 m octagon, two-tier thatch and cupola, a **floor projector instead of the table**, moved to (-16, 0, 38), south of the west trail;
  - **the round holo map** on the projector: disc and globe, drag, zoom, relief x6 (Shift+wheel x1-12), water, labels, a you-are-here beacon, click to travel.
  - Folder: `C:\LocalStudio\GameEngine\immersive-anima-v3.2`. Launchers: `Play/Open Immersive Anima v3.2.cmd` in LocalStudio, and **"Anima v3.2 PLAY"** on the Desktop.
  - Tests: 17/17 suites in the cloud; 116 changed files and all 4,229 files checked on the PC; Mother Sentinel's map agrees (19 new, 94 changed, 0 removed, 0 broken links).
  - Kit: `C:\LocalStudio\_staging\v3.2\`.
  - Tyler is playing it now.
  - Note: an older "Play Immersive..." icon from another desktop folder still opens v3.1; delete it when convenient.

## 2. Finished today (not shipped on their own)
- **3D batch chunk 1:** Korvax, Gorran (8 m), Drak and Valka, made with Hunyuan3D-2mv (shape), then cleaned, cut to 45k triangles, painted from the cards and rigged on the 65-bone skeleton. Silhouette match: Drak 0.89/0.87/0.90, Valka 0.90/0.77/0.80, Gorran 0.76/0.87/0.83. Weak: thin cloth strips side-on, streaky paint on angles the cards don't show.
- **Void glass test material:** three layers (obsidian, core with nodes, galaxy) plus the pull eye; 3 colour versions; test scene only. 29/29 tests. Weak: only seen in software renders; the rock reads glossy rather than black. Next: a material library that rolls looks by tags.
- **8 km world, stage 1** (the land shape): 64 regions, the old 16 untouched, the NE range at +1,119 m, tepuis, a pass, river and lake, 14 grottos, 5 tunnel systems and 2 dungeon doors marked. 21/21 + 17 suites.
- **CPU vs GPU explainer:** an inline diagram, for Tyler.

## 3. Building now (helpers)
| Helper | Model | What | Ships in |
|---|---|---|---|
| charscreen | Opus (finishing) | Character screen: roster of 6 named characters, switching, gear doll and real weapon swap, 3 outfits, Look (poses, kept facing, sit at 20 s, group view, animated backdrops, photo mode, card maker, companion slot with Echo reserved), Record (explored %), the **Bag** (no limit) and **drops**, **F12 photos, Shift+F12 without the HUD, F10 recording** through Windows Game Bar into `C:\LocalStudio\GamePhotos\`, **saves v2** with a one-way mirror to `C:\LocalStudio\GameSaves\` and short readable IDs, the 4 card-painted characters as new bodies, look B from the cut UI kit. Key **I**. 48/48 tests so far. | v3.3 |
| terrain8k round 2 | Sonnet | A jagged NE range (4-6 summits, arêtes, cirques, pass, crags), a sharper south ridge, small and medium relief, the tepui 2 height fix, joining the far-ring rivers | v4.0 (later) |
| holo3 | Sonnet | **Tiny 3D models of places** on the holo map instead of pins, darker markers and labels, click a mini to travel | v3.2.1 patch |

## 4. Queued
1. **Adventure skills** (Sonnet; starts as soon as charscreen finishes, after the lead folds v3.2 into its copy). Card: `today/roles/skills.md`.
   - Woodcutting, fishing, mining and foraging, plus attack, strength, defence, magic and ranged. RuneScape XP curve (1-99) with a x10 test speed. Skills tab on **O**.
   - **Target-driven controls:** right-click to target, a left click to auto-act; melee and gathering up close only (no auto-walk); ranged and magic as physics projectiles (arrows drop, magic barely drops); block on the first mouse side button.
   - **Ability bar on 1-0** (ready for macros), a **skill book** (abilities unlock by level, locked ones visible), **3 preset bars** (Shift+1/2/3, optional auto-switch).
   - Separate from Tyler's real System skills.
2. **Sparring Grounds rebuild** (moved: right after skills, built on top of them).
3. **Then:** C crafting and collection log → D movement gym → F Echo orb companion → G construction skill and safe dome. H (Forge panel) and I (gear rarity) wait. At most two chunks at a time.
4. **Alongside:** the 8 km world stages (water, flora spread, home clearing and safe zone, creatures and NPCs, caves and dungeons), and the 3D batch (30 characters and 27 gear pieces left; **chunk 2 waits on Tyler's ComfyUI run**).
5. **Research at 5 pm** (Sonnet, in parallel; brief: `today/roles/research_queue_5pm.md`):
   - (1) inventory, deep;
   - (2) the world look of the Lord of the Rings films and **The Rings of Power** (above all its dungeons), inspiration only;
   - (3) **3D cube maps**: regions as diorama cubes with the underground showing, a cube mode on the holo table, dungeon cubes floor by floor;
   - (4) **dungeon building** from all games, filmmaking and real life: living ecosystems, people living there, horrors, bosses, loot from insane to junk; start with **one test dungeon**;
   - (5) **full UI research and a UI map page**, including a **minimap**, with one map data source for the minimap, M map, holo and cubes. Other games are reference only; ours is to our design.
6. **Garage interior design session:** moved later, once skills and crafting exist, so the garage can represent them (skill trees, gear rack, collection log, crafting station, Echo).

## 5. Tyler's decisions today (for the decision log)
- The 8 km plan: taller mountains (~1,100 m), caves 14/5/2, life spread out, an organic home clearing with no pad, flora spread wide, a safe zone, the old 4 km kept.
- Gazebo first and shipped, then the holo map; together as v3.2.
- Sparring: all 4 options; then moved after adventure skills.
- Void glass: test first, reusable; placement later and random; a material library later.
- Helpers: Opus in the morning; **Sonnet helpers from 2:23 pm**. Usage was near the cap before the 5 pm reset, so big jobs were held until then.
- Character screen: in v3.3 with the new characters, key **I**, every feature plus the research extras, and its look designed concept-first like the characters.
- **The UI look is concept B, "anime adventure"** (cream parchment, gold filigree, deep red). The UI kit is cut into 9-slice pieces. The Bag look is from the two Bag concepts.
- Photos on F12 and Shift+F12, recording on F10 through Windows Game Bar, saved to `GamePhotos` for the Studio Library later.
- Save mirror into `GameSaves` for Mother Sentinel (one-way; the AppData save stays the real one); IDs short and readable.
- Inventory: a Bag tab on the character screen, no carry limit for now, drops to test.
- Adventure skills, target-driven controls, the ability bar, skill book and preset bars (as in section 4).
- The mechanics chunks C, D, F and G picked, in that order.
- Garage design waits for skills.
- Holo map: darker markers, tiny place models instead of pins.

## 6. Where things live
- Concept pictures: `/home/claude/w/ui_concepts/` in the cloud (A holo glass, B anime adventure (the pick), C portals, D cards, the UI kit B full size, Bag B 1 and 2).
- Helper cards: `today/roles/` in the cloud (charscreen, skills, arena, terrain8k_r2, holo_r3, voidglass, research_queue_5pm).
- PC: game versions in `GameEngine\`, install kits in `_staging\`, ComfyUI kit in `_staging\comfy_kit_1012\`, the journal in `Docs\handoffs\2026-10-11-codex-for-claude\Project_Journal.md`.
- Cross-chat: `handoffs/2026-10-12-heads-up-from-world-build.md` (to Mother Sentinel) and her reply `handoffs/2026-10-12-reply-to-world-build.md`.
- Live log: the Observatory, session "world-build".

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
