# Immersive Anima: studio plan

**Oct 11, 2026.** Tyler's go: "yes go ahead". Updated the same night. **This doc owns how things get built.** What the game is (hub, worlds, look, avatar, rules) lives in `immersive-anima-game-design.md`, which wins where they differ; the map of all docs is `immersive-anima-hub.md`. This plan merges Codex's three workflow docs (Oct 9 to 10, `C:\LocalStudio\Docs\workflows`) with what Tyler decided by voice on Oct 11. The copies are kept: this file in the Project, and `C:\LocalStudio\Docs\immersive-anima-studio-plan.md` on the PC. Codex's three docs stay where they are as the source drafts.

**Name:** the whole project is called **Immersive Anima** (Tyler, Oct 11).

## 1. Decided

- **Order:** (1) the big free catalogue, (2) the hub's look, decided together, (3) build the hub and one world, (4) then the avatar, in its own chat (Tyler, Oct 11; game design section 11).
- **How things get made: kits plus the factory** (Tyler picked routes B and C mixed, Oct 11):
  - **Kits first:** grab a ready-made free part when one fits.
  - **Factory for the gaps:** describe a piece and the piece factory builds it, or combines kit parts into something new.
  - Hands-on Blender work (route A) is for learning and for hero pieces, when Tyler wants it.
- **No single style for the game** (Tyler, Oct 11, correcting this plan's first version): the world is creative across a broad spectrum, with no set realism or cartoon look; a mix of everything, each dimension its own look. Game design section 10.
- **Remodel later:** catalogue parts can be tweaked once each area's look is picked (Tyler, Oct 11), but a cartoon part can stay cartoon where that fits.
- **Godot is the engine; the world can be walkable 3D.** Since Oct 7, nothing is locked to 2D. Codex's workflow line saying Godot and a 3D world aren't approved is out of date; it is corrected here.

## 1b. What a mixed look means for building

- The look itself is in the game design doc (sections 5 and 10). Build-side consequences:
- **No single palette, trim sheet or look shader for everything.** Each piece carries a small style tag and a **home-dimension tag** (where it's from); at night the hub shows that tag as the machine's aura (game design section 5).
- **Kits of any style are usable as they are** where they fit.
- **Shared rules (suggestion, not decided):** real-world scale, readable lighting, a clear edge where styles meet.

## 1c. Build decisions and the look kit (Oct 11, from the round 2 research)

Tyler's go: "do it all" on Claude's picks. Research: `research/2026-10-11-blender-godot-deep-tricks-round2.md`.

**The five decisions (expensive to undo, so made now):**
1. **The anime look lives in Godot shaders.** Blender (and the piece factory) send flat colours, names and tags; Godot draws the toon bands, ink outlines and sky. Opt-in per piece or world, because the game has no single style.
2. **One import rule add-on applies our rules to every model** as it's imported (`addons/anima_import_rules`, tag list in its README). Untagged models import unchanged.
3. **Plants and creatures are data:** one model plus a list of positions, drawn many at a time (`AnimaPlantPatch`). Tested: a Blender scatter exported as copies arrives in Godot as one plant, the rest silently dropped, so this is a must.
4. **Hub lighting: VoxelGI (live bounce light) with real-time toon key lights,** not baked lightmaps. The hub changes (day and night, progress, Builder Mode later), and a toon-aware VoxelGI bake takes about 0.3 s, so it can even re-bake when the layout changes. VoxelGI only understands Godot's standard material, so toon scenes bake with `AnimaToonBake.bake_voxelgi()` (look-alike twins during the bake).
5. **Set once, never flip:** glTF naming version stays "Godot 4.5 or later" (pinned in Import Defaults). Correction from the engine's own docs: the new 4.7 texture option **stays on its default (Remap)**; "Do Not Remap" would make ordinary models display wrong, and our toon swap only reads base colour.

**Tested Oct 11 (Blender 5.2 to Godot 4.7):** `-col`, `-colonly`, `-convcolonly`, `-noimp` work; a duplicated `Wall-col.001` still gets collision; the code word must be last (`Crate-col-lod0` gets none); Blender custom properties arrive as Godot metadata (object ones on the node, mesh ones on the mesh).

**The look test on the RTX 4060 laptop (1920x1061, Vulkan):** toon look about 2 ms of GPU time per frame, with VoxelGI about 2.6 ms; 54 draw calls; 280 ferns in one draw call. Pictures: `scenes/look_test/captures/` in the garage, and `ArtReferences\hub-concepts-oct11\look_test_rtx4060.jpg`.

**What's set up in the garage (`GameEngine\anima-garage`):**
- Settings: Jolt physics, MSAA 4x, physics layer names (1 world, 2 player, 3 creatures, 4 reactors), shader globals (`wind_strength`, `wind_dir`, `player_pos`, `night_amount`, `anima_time`). Backup: `project.godot.bak-oct11-before-dayone`.
- `look/anima_toon/`: the toon shaders (shared band logic, outline, foliage), ready materials, the anime lighting setup, the shader-values driver, the plant patch, the toon-aware bake. README there.
- `addons/anima_import_rules/`: switched on.
- `scenes/look_test/`: open and press F6; it saves pictures and frame times and closes itself.
- To start a new project with the look: copy `look/anima_toon` and `addons/anima_import_rules`, then add the five shader globals.

**Piece factory (Oct 11):** recipes can pin `schema` and `blender`, pass `tags` to the import rules, ask for a `collision` stand-in (box by default, hull or none; convex, so it still works if pieces move or break later), and use flat colours. The named palette is the dropped old garage palette, kept only so older recipes build. Backup: `piece-factory\_backup-oct11-before-tags`.

**Cheap wins adopted:** shader globals for wind, player position and night; cut-out leaves (alpha scissor) with alpha-to-coverage, never see-through blending; our own clock (Godot's shader TIME resets hourly); Linear tonemap, MSAA 4x, no TAA; glow only above brightness 1.0.

**Later, not now:** big creature crowds (baked animation textures), world streaming and far-tree stand-ins, a startup warm-up scene once real scenes exist, smoothed outline normals from the factory, D3D12 versus Vulkan speed check, a new palette once each area's look is set.

## 1d. The overnight build (Oct 11): a first full draft of the hub

Tyler asked for the garage and its surroundings done very professionally with helper agents, then an alien Earth. Built while he slept; a draft for his look check, nothing approved yet. Full write-up: `Docs\handoffs\2026-10-11-overnight-hub-build-handoff.md`.
- **New game project:** `LocalStudio\GameEngine\immersive-anima` (open in Godot 4.7, F5). The P0 garage stays the test bed.
- **In it:** the garage in its moss mound (inside: a mix of the Loft and Pit layouts; outside: reference 11 B), all stations and lounge props, the alien jungle and clearing (about 56,000 plants), 25 animated creatures, bots and NPCs with life systems, the painted sky with day and night, a 4 km hub region with river and waterfall, the planet views (globe, hologram globe, map table) and region 2's terrain (Sefarrun, the alien Giza/Cairo).
- **Speed on the RTX 4060 laptop:** 58 to 359 FPS across 14 views; the heaviest is inside the door at night.
- **Look-kit fix found on the GPU:** lamps in the ground, grass and water shaders lit whole screen tiles (stair-stepped night patches). Fixed the same way as the toon kit.
- **Choices Claude made** (Tyler can overrule): new project; the hub's planet is the alien Earth with the garage in its alien Amazon; no downloads, only kits on the PC plus generated models.

## 2. The make loop (one path for every kind of work)

From Codex's whole-project workflow, kept as written in spirit. It works for a model, a sound, a page, a mechanic or a doc.

1. **Check what exists.** Search the Studio Library and the project before making anything new. Reuse first.
2. **Ask Tyler a few questions about the item:** what it is, where it goes, the look, what "finished" means, anything to avoid. Only the questions that change the result; sensible defaults for the rest.
3. **Pick the smallest piece that can be tried end to end.** Extra ideas go on a later list.
4. **Show it in stages:** rough first, then refined. Stop at approval points before expensive polish.
5. **Test it where it will be used:** in the game, at real scale, with its real interaction.
6. **Save both files:** the editable source (.blend, recipe) and the game file (.glb), checked present and opening.
7. **Tyler approves, then it's recorded:** name, status, where the files live, test result, open questions.

**Claude's rule from tonight:** nothing gets built past step 2 without Tyler's yes. Ideas Tyler says to leave for later stay on the later list (the Oct 11 slip: the explode tags were added to the piece factory before he asked).

## 3. The game plan (big steps)

From Codex's game workflow. Each step has a gate before the next.

1. **Map what works now** in the garage build (what opens, what works, what's missing; it's a test bed now, not the design). Gate: written down.
2. **Game brief:** written as `immersive-anima-game-design.md` (Oct 11). Still to settle there: the core loop of the first playable. Gate: the core loop is clear.
3. **First playable goal:** the hub plus one skill world, with pass checks. Gate: scope agreed and the first world picked.
4. **Pick the looks before any art:** the hub's look (a lived-in home on its own planet; day and night moods) and the first world's look. Gate: Tyler approves.
5. **Build the playable piece** with catalogue parts first, the factory for gaps.
6. **Test, fix, accept.**
7. **Grow one goal at a time.**
8. **Get it ready to release:** clean build, settings, performance on the laptop, start to finish.

## 4. Features to prepare for (build side)

The features themselves are in the game design doc (section 9). What the build does now so nothing is torn out later:
- **Builder Mode:** every piece is separate, named parts with clean pivots (the piece factory does this), placed from data files (the garage's room recipe does this).
- **Breakable later:** keep parts separate and give pieces simple collision shapes. Builds stay fixed for now (Tyler, Oct 11). Real physics on everything costs a lot of speed on the laptop; scope it before building.
- **Explode and reassemble:** parked. The piece factory's tags sit unused and can come out.

## 5. The catalogue (step one): done Oct 11

**The Studio Library** is the one merged catalogue (Tyler, Oct 11). It replaces the Garage Catalogue page and Creative Atlas; both are kept as history, and their old tags stay on each card under "Old garage labels".

- **What it is:** a small app that runs on the PC (desktop icon "Studio Library"; it opens in its own window and works offline). Nothing is uploaded anywhere. Home: `C:\LocalStudio\Catalogue` (how to use it: `README.md` there).
- **What's in it (Oct 11):** about 15,500 cards: Kenney 4,875, Quaternius 3,522, ambientCG 2,633 (surfaces, decals and 433 skies), Poly Haven 2,384, KayKit 903, garage build files 620, Garage Catalogue pictures 404, sound packs 122, art references 12. 205 exact duplicates merged into one card each. All 426 Creative Atlas records present.
- **Tags say what a thing is,** never zone, project or mood: type, what, for, material, look, genre, light, source, licence. Tyler's own edits (stars, notes, sets, tags) are stored apart and survive every rescan.
- **Useful features:** search with typo forgiveness, include/exclude filters, search by colour, collections and saved searches, duplicates and look-alikes, "more like this", whole pack, copy credits, open the file's folder, spin 3D models in the card (blue hologram on hover), big view.
- **Previews:** about 5,100 models have a made preview; about 2,000 still need one. The Library's "Open preview maker" button finishes them (leave it open; it can be stopped and resumed).
- **Licences:** everything downloaded is CC0 (free for anything, no credit) except the **Quaternius Bestiary Dungeon Monsters Kit**: Quaternius Asset License 1.0 (free in games, no credit, but never share or resell the raw files; keep them out of public repos). The Library reads each pack's licence file and shows it on the card. Sonniss sounds: no AI training or AI-sound use, don't sell raw sounds. Garage Catalogue reference pictures are references only, not cleared to ship.

**How new things get in (the intake path):**
1. Ask Tyler before downloading anything new; official sources only.
2. Download into `Assets\_quarantine` (the bulk tool is `Assets\_tools\get_assets.ps1`; it unzips safely and skips anything that runs).
3. Run `Assets\_tools\intake_sort.py --go`: it blocks anything that runs (.exe, .bat, .ps1, .lnk, .scr, .url and the like) and .blend files, sorts by creator into `Assets\third_party\<creator>`, and writes one line per pack in `ASSET_LICENSES.csv`.
4. Microsoft Defender scans the sorted folder.
5. Press **Rescan** in the Library (or run `Catalogue\Scan-Library.cmd`). New cards appear with an "added" date; then the preview maker makes their pictures.

## 6. Where things live

- Studio: `C:\LocalStudio` (map in its README.txt).
- **Studio Library (the catalogue):** `LocalStudio\Catalogue`.
- **The game:** `LocalStudio\GameEngine\immersive-anima` (hub, jungle, planet views, region 2). Its README explains every folder.
- Garage build (P0 test bed): `LocalStudio\GameEngine\anima-garage`.
- Piece factory: `LocalStudio\3DWorkspace\piece-factory`.
- Free parts and licences: `LocalStudio\Assets\third_party\<creator>` (`ASSET_RULES.md`, `ASSET_LICENSES.csv`); download and intake tools in `Assets\_tools`.
- Sounds: `LocalStudio\Audio\sonniss-gdc2026` (no AI training or AI-sound use).
- Workflows (Codex's drafts): `LocalStudio\Docs\workflows`.
- Live overview: the Observatory page.

## 7. Next, in order

The live list is `handoffs/2026-10-10-next-list.md`. In short:
1. ~~Asset chat: finish the download, then build the merged catalogue.~~ Done Oct 11 (the Studio Library). Tyler: let the preview maker finish.
2. ~~Build the hub.~~ First full draft built Oct 11 (section 1d). Tyler: play it and judge the look.
3. Region 2 made real (city, crystal pyramids, plants, creatures, townsfolk) and holotable travel: in progress.
4. Decide the first skill world (game design section 14).
5. Avatar in its own chat.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
