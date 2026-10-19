# Garage P0 (kit): the Claude Code prompt package · v2 · Oct 9, 2026

Written by Claude (Project chat) at about midnight Oct 8 to 9, from Tyler's voice spec (about 11:30 pm) and his text ("carry on from voice chat with the whole prompt plan… put it all together like a nice wrapped up present for claude"). Decisions behind it: foundation v3.29 (ideas/2026-10-08-system-leveling-foundation.md, "Garage P0 (kit) spec"). **C$0. Nothing installed yet.**

**v2 (about 12:30 am, Tyler):** "take this out… Opus 5.5 on high chooses from all images to fully encapsulate my image of what I want… make the prompt speak of my vision for this whole project." Changes:
- The fixed 34-picture shortlist is gone. Claude Code now gets the **whole Catalogue** and picks for itself.
- Part B opens with **the vision** of all of Anima.
- Any Catalogue picture may be used as a **style reference** for blended, original pieces (Tyler, voice).
- Every station from the studio-garage design is added.

**What's in the present:**
1. This doc. Part A is for Tyler, Part B is the prompt to paste into Claude Code, Part C covers what comes after.
2. **garage-p0-present.zip**:
   - `catalogue/`: all 282 Catalogue pictures, plus `CATALOGUE.md`, a searchable index of all 304 items (ID, title, notes, tags, stars, rule flags) grouped by station, plus `catalogue.json`.
   - `GARAGE_P0_PROMPT.md`: this doc.
   - `foundation-v3.29.md`: the design.
3. **The Garage Catalogue page** (the Anima-hub Catalogue artifact): the same items with shelves, search and Ask Claude, for you to browse and star.

---

## Part A: for Tyler, before you paste

### What this build is
A walkable sample of the garage, built in Godot 4.7. You get:
- One kit bay with a glass roof, a mezzanine, a roll-up door and a patch of ground outside.
- Every station standing in its spot as a detailed placeholder.
- The hologram table glowing in the middle.
- Calm, dim light that follows the real clock, with a dial to override it.
- A stand-in you and a stand-in companion.
- An FPS counter, plus a lighting test that answers the SDFGI vs VoxelGI question on your RTX 4060.

Nothing is wired to real data. Everything carries a DEMO tag. It's a sample of the unified garage, not the final look.

### How it runs (the process)
1. **You, in a PC window:** install Git (it includes Git LFS), then make the project folder and turn on version control. Commands are below. This takes about 10 minutes.
2. **You:** unzip `garage-p0-present.zip` into that folder as `_refs` (so you get `_refs/catalogue/…`).
3. **You:** open Claude Code in that folder and paste Part B.
4. **Claude Code** builds in milestones (M0 to M7). It saves a Git checkpoint (a commit) after each one, so a run that gets cut off loses nothing and can pick up where it stopped.
5. **You:** press F5 in Godot, walk around, read the FPS, run the lighting test (one key), and send screenshots and numbers.
6. **Then** the short lesson, then the avatar P0 and Echo P0 (Part C).

### Safety and risks (plain words)
- **Installs:** only Git for Windows, through `winget` (Windows' own app installer). You approved it ("Yes"). Claude Code is told to install **nothing else** without asking you. Blender is used only if it's already on the PC.
- **Your existing work:** the proofs project (`anima-garage-phase0b`) is **not touched**. P0 is a new folder beside it. Claude Code may copy scripts out of phase0b but never edits or deletes it.
- **Deleting:** Claude Code is told never to delete files. If something must go, it moves it into `_to_delete/`.
- **Secrets:** no keys, passwords, addresses or account names go into any file or commit.
- **Git LFS before models:** big files (models, textures, light bakes) go into LFS storage from the very first commit. Adding LFS later means re-adding every file. That's the reason Git comes first.
- **Graphics card:** the lighting test runs your GPU hard for a few minutes. It's normal gaming load. The FPS counter turns red below 30 (the kill signal) and the test can be stopped with Esc.
- **Usage:** you said you're low on weekly usage. The prompt tells Claude Code to stay lean, commit often and stop cleanly at a milestone if it runs short.

### Cheap vs expensive routes
| Route | What | Cost | Trade-off |
|---|---|---|---|
| **Cheap (recommended for P0)** | Stations built from Godot's own shapes (boxes, cylinders, glass) put together as detailed placeholder scenes, one scene per station | C$0, no new installs | Looks like a good blockout, not final art. Each station sits in its own wrapper scene, so a real Blender model drops in later without rebuilding anything |
| **Middle** | Same as cheap, but if Blender 5.2 is already installed, Claude Code writes Blender "piece factory" scripts that output GLB models for the hero stations (table, workbenches, tank) | C$0 if Blender is there | Nicer shapes, a slower build, more usage |
| **Expensive** | Bought asset packs, paid image-to-3D services, or a hand-sculpted look now | C$ dozens to hundreds | Locks in someone else's style; breaks originals-only. **Not recommended** |

### Thinking ahead (what this sets up so we don't tear it out later)
- **Recipe v3** (the plain data file listing what sits where): stable IDs, kit-piece references, a lock flag, a version number and a DEMO flag. The placement tool, the hologram table, wipe-and-redraw and the open world all read this same file later.
- **One wrapper scene per piece:** Godot-only parts (lights, snap markers, labels) live in a small scene around each model, so re-exporting from Blender never wipes them.
- **The wall and origin rule from day one.** This is round 4's proposal A2-1:
  - walls 0.2 m thick, centred on the grid line
  - each piece's origin at the bottom of its start point
  - corner posts fill the overlap
  - floor tops at storey level

  It prevents seams when the kit grows. It's still a proposal; change it now if you want, because changing it after piece 2 means remaking pieces.
- **A Station scene type:** every station is the same kind of object with an ID, a DEMO flag and an empty "data in" hook. When The System is built, each station gets wired up without being rebuilt.
- **Avatar slot and companion slot:** the stand-ins sit in slots, so the real avatar and Echo swap in later. The companion slot is built to hold more companions later (v3.29).
- **Not built now (on purpose):** chunk loading, the walk-in pit, real data feeds, the placement tool (Phase 3), XP numbers. They would add complexity before they're needed.

### Step 1 commands (PC window, PowerShell, one block)
Open **PowerShell** on the PC (Start, type PowerShell, Enter). Paste this whole block:

```powershell
# PC window (PowerShell) — Garage P0 setup, part 1: install Git (includes Git LFS)
winget install --id Git.Git -e --source winget
```

When that finishes, **close PowerShell and open a new one** (so it can find git). Then paste this block. Put your own name and email in the two quoted spots; they stay on your PC and label your checkpoints:

```powershell
# PC window (PowerShell) — Garage P0 setup, part 2: project folder + version control
git --version
git lfs version
git config --global user.name "YOUR NAME"
git config --global user.email "YOUR EMAIL"
git config --global init.defaultBranch main
git lfs install
New-Item -ItemType Directory -Force "$env:USERPROFILE\Anima\anima-garage-p0" | Out-Null
Set-Location "$env:USERPROFILE\Anima\anima-garage-p0"
git init
git status
```

Then unzip `garage-p0-present.zip` into `Anima\anima-garage-p0\_refs\` (right-click the zip, Extract All, type that folder path). You should end up with `_refs\catalogue\CATALOGUE.md`.

Then open Claude Code in `Anima\anima-garage-p0` and paste Part B.

---

## Part B: the prompt (paste everything inside the box into Claude Code)

````text
You are building "Garage P0 (kit)" for Tyler's Anima project: a walkable SAMPLE of his garage in Godot 4.7 (Forward+), on his Windows PC with an RTX 4060 (8 GB). This is a sample of a future unified game where the full garage holds every station and every part of "The System" (his leveling system). Tonight is a first taste, not the final look. Everything is a placeholder and everything is tagged DEMO. Nothing is wired to real data.

== HOW TO WORK (Tyler's standing rules) ==
- Before you build, give Tyler a 5-line brief: what you'll do, safety risks, cost (C$0), and anything that locks us in. Then start; don't wait for approval unless something is risky or can't be undone.
- Install NOTHING without asking Tyler first. Git and Git LFS are already installed and approved. Check if Godot 4.7.x and Blender 5.2.x are on the PC (search Program Files and the Anima folder, or ask Tyler where Godot is); use what's there.
- Never delete files. If something must go, move it to _to_delete/ and tell Tyler.
- Never edit the proofs project at %USERPROFILE%\Anima\anima-garage-phase0b. You may COPY scripts from it (material_kinds.gd glass swap, the "tamed" light settings in main.gd, the FPS/frame-time HUD) into this project.
- No keys, passwords, addresses, account names or personal details in any file or commit.
- Originals only: the reference pictures in _refs/ are for mood, layout, material and light. Never copy a picture, logo, character, brand or show look. No neon look. No swirl portals.
- Explain any jargon in plain words when you talk to Tyler. Prices in C$.
- Usage is tight this week. Work lean: no long explanations, no re-reading big files, reuse code. Commit to Git after EVERY milestone with a clear message, so if the session ends, the next one picks up from the last commit. If you're running short, stop cleanly at a milestone and write NEXT.md saying exactly where to resume.
- Project-neutral words: describe things on their own terms, using building words (stations, builds, tests, deploys).

== TYLER'S VISION (read this first; it is the "why" behind every choice) ==
Anima is Tyler's own living world: a hub, a brain and a game in one, which he will eventually walk around as his own character. The garage you are building is the first room of it, and the heart of it.
- THE GARAGE: a mad multiversal-genius garage lab that is also his studio, playground and classroom. Cluttered and lived-in, with homemade sci-fi tech built from salvage: inventions being built and repaired, high-tech parts and junk side by side, inside a shell that still reads as a real garage. Every prop will one day be a real, working thing (it opens a tool, shows a real status, runs a real job). Nothing is decoration only. Tonight they are placeholders that already look the part.
- THE BRAID: two moods woven through one space. The LIGHT strand is the clean, bright get-work-done studio (white panels, skylights, precise inventions, planters). The GRIMY strand is the evil-genius night lab (dark metal, wet floor, rust, warm lamps in deep shadow, cables, roots). They send offshoots into each other, and real BLENDED zones sit between. Day leans light and night leans grimy, on his real clock, with a dial he can turn.
- THE SYSTEM: a leveling system that turns real learning (Blender, Godot, coding, AI, real-life tech) into quests, XP, skills and gear he builds himself. It shows up as see-through floating panels, three seeds on a table (skill tree, quest tree, progress track) that sprout into trees, a sealed gear rack, a tool wall, and a garage that is literally built from what he has mastered. Honest: no streaks, no guilt, no fake progress.
- ECHO: his companion, an "it". It is the body of Anima's living brain: a small translucent floating creature, born when the seeding starts, raised from a baby, remembering everything, playful and warm. It lives in a companion slot that will hold more companions later.
- THE WORLD: the roll-up door opens onto land that grows into a huge open world. He builds in the studio, places things outside, and watches them come alive (moving, weather, sound, reacting). The hologram table shows the room and the world in miniature. Portals lead to his other worlds. Worlds reload exactly as left.
- THE GOAL OF P0: Tyler wants to SEE his vision in front of him for the first time, walk into it, and feel "that's my garage". Pick and blend the references that best capture that. Be bold with the look, careful with performance, honest about what's a placeholder.

== THE CATALOGUE: choose from ALL of it ==
- _refs/catalogue/CATALOGUE.md indexes all 304 Catalogue items (ID, title, notes, tags, stars, rule flags), grouped by station. The pictures are _refs/catalogue/images/<id>.webp (282 of them). catalogue.json has the same data for scripts.
- YOU choose. Search the index by station, strand (light/grimy/blended), time (day/night) and subject, look at the pictures, and pick the references that together best capture Tyler's vision above. Items tagged use:p0 were an earlier shortlist, a starting point and never a limit. Starred items (★) are favourites.
- Style references from ANY picture are allowed (Tyler): pull mood, shapes, materials, colour, lighting, props and layout ideas from as many pictures as help, and blend them into ORIGINAL pieces. Never clone one picture's exact design. Respect the rule flags: check:third-party-brand (0292–0304, another studio's game) is broad ideas only; check:show-likeness, check:swirl, check:portal and check:tool-shape mean our own shapes (no swirl portals, no show gadgets, no show set).
- Write _refs_used.md as you go: for each station and for the overall look, the Catalogue IDs you drew from and one line on what you took from each. Tyler uses it to see his work and steer.
- Then read _refs/foundation-v3.29.md: section 0 (the look and the mood braid), section 5 (the companion), section 11 (the garage build approach and the seeds) and the "Garage P0 (kit) spec" block. Skim the rest; don't build any System features.

== THE LOOK ==
- A braid, never a split: a LIGHT strand (clean white panels, warm daylight, planters) and a GRIMY strand (genius-lab: dark metal, pipes, cables, worn surfaces) that send offshoots into each other, with real BLENDED zones between (roots and cables crawling over white panels, a white panel half-rusted). Zones stay in fixed places.
- Calm and DIM overall, easy on the eyes. Rich light but not bright: pools of warm light, soft shadows, a cool accent only from the hologram table. The proofs build was too beige and too blown-out: fix both (varied materials, controlled exposure, no white blow-out at the door or windows).
- Glow ONLY on things that truly give off light or energy (hologram projections, the breeding tank fluid, seed cores, power indicators). Plain lamps, screens and trim stay crisp. Per-object effects, never one global glow. Set the glow threshold so only real emitters bloom (glow is blended before tonemapping since 4.6).
- Quality bar: about 4x the proofs build: detailed station pieces (several parts each: legs, tops, trims, handles, cables, screens, glass), never single blocks; the space reads clearly in greyscale; the hologram table is the glowing centrepiece.

== THE SPACE (kit rules) ==
- 2 m grid; storey 3 m; 1 Godot unit = 1 m.
- Wall/origin rule (round 4 proposal A2-1, use it for every piece): walls 0.2 m thick CENTRED on the grid line (0.1 m each side); each piece's origin at the bottom of its start point on the grid line; corner/post pieces fill the 0.2 x 0.2 m overlap; floor tops at storey level with the slab hanging below. Sizes in whole grid cells. Test the kit by snapping only; fix the piece, never nudge a copy.
- Kit pieces (each its own scene): floor tile 2x2, wall 2 m, wall with window, corner post, doorway, roll-up door (animates open/closed with E), glass roof panel, mezzanine floor tile, railing, stair run.
- The bay: about 12 m x 16 m (6 x 8 cells), two storeys tall (about 6 m) open to a glass roof. A partial mezzanine along one long side (about 4 m deep) reached by stairs, with railing. Roll-up door on one short end opening onto the outdoor patch.
- Outdoor patch: about 20 m x 16 m of ground in front of the door (simple ground, a few rocks, grass patches, a path) so he can walk out and around. Invisible boundary walls at the edges.
- Floor ley lines (round 4 A2-7): faint etched seams in the floor material always (no glow), plus a brighter shader grid drawn from world position that shows only in "build view" (toggle with V). Lines keep the same width at any distance and fade far away.

== STATIONS (all present, all placeholders, all DEMO) ==
Make a reusable Station scene: Node3D root with exported station_id, display_name, demo := true, and an empty `func receive_data(_data: Dictionary) -> void: pass` hook (for wiring later). A small floating DEMO label (a crisp, non-glowing Label3D) shows the name when you're within ~3 m.
Place these (exact spots are placeholders; Tyler tunes them later). Light side on one long wall, grimy side on the other, blended zones between:
1. hologram_table: the centre ring. A sit-at planning table (about 2.4 m round or rounded-rectangle), a projected miniature of the garage hovering above it (a 1:20 copy drawn from the recipe, or a simple stand-in). Mark the reserved pit footprint on the floor under/around it (a faint etched ring, no glow). Hologram material (round 4 A2-6): unshaded, additive blend, thin fresnel rim, faint world-height scan lines, rare gentle flicker with a floor (never fully blinks out), one muted cool colour. Put one hidden AreaLight3D in the table that does the real lighting (SDFGI ignores flickering emissive surfaces).
2. workbench_light: sleek future workbench (light side) with a tool wall of hooks (empty hooks are fine: a showcase, not locks).
3. workbench_grimy: grimy genius workbench (grimy side) with tool wall, clutter, cables. Put a Logbook object on it (a bound book or tape reel; non-functional).
4. seeds_table: a table with three seeds on slow turntables, each with a small banner spinning the opposite way: orrery seed (skill tree), Rot-Bloom pod (quest tree), lantern seed (progress track). Gentle glowing cores only.
5. gear_rack: a rack of sealed framed glass cases (some empty, some with a placeholder piece), sealed pieces fully visible behind glass, never question marks.
6. breeding_tank: AI Forge tank, a tall glowing fluid tank with side cylinders and cables (grimy side).
7. merge_map: a stand with a floating glowing brain-tree you'd touch (a simple branching shape).
8. system_panel: a floating see-through System panel by a window (sleek, futuristic, see-through; not retro or pixel). Text "THE SYSTEM — DEMO".
9. companion_upgrade_station: a cosmetic pod/cradle where the companion goes in and an animation plays (looks only). Include a simple demo: press U near it and the companion stand-in floats in, a light ring passes over it, it floats out with a colour change. DEMO.
10. portal_frame: an inactive portal frame on a wall (light frame style). No swirl, no effect beyond a faint edge.
11. placement_ghost: a see-through ghost cube on the floor with green cell squares (just a visual demo of the future placement tool).
12. echo_rest: a small perch/spot where the companion rests when idle.
13. mezzanine: a quiet overlook nook with a couch/chair, a shelf and a window.
14. The studio-garage zones (from the original design; each a placeholder Station): media_corner (mixing desk, mic, camera rig, TV), gaming_pc (desk, monitors), server_stack (a rack with small status lights), chalkboard (studio map and learning paths), todo_board (by the bench), reference_board (a corkboard for the Catalogue), art_corner (easel, drafting table, 3D printer), parts_bin (a junk pile), floor_hatch (a closed hatch where a machine will rise later), pocket_universe_shelf (glass orbs, capsules and jars: orbs for projects in a slow ring above the centre, capsules holding tiny landscapes, jars of ingredients at the bench; tiny glowing cores only). Spread them through the bay and mezzanine so the space still reads clearly; don't crowd the centre.
Each station = several mesh parts (Godot primitives combined, or Blender GLBs if Blender exists), with real materials (painted metal, worn metal, white composite, wood top, rubber, glass via material_kinds). Keep each under ~5,000 triangles.

== LIGHT, DAY/NIGHT, LIGHTING TEST ==
- Day/night follows the real clock by default (sun angle and colour, sky, interior lamps). Manual override: keys [ and ] turn a "mood dial" from full light-lean (day) to full grimy-lean (night); \ returns to real-clock. Zones never move; only light, fog, colour temperature and a small wear/grime blend change. HUD shows "Clock" or "Manual".
- Night: dim warm lamps, a light volumetric fog, the hologram table and emitters carry the mood. No white blow-out anywhere.
- Lighting test (round 4 A2-4 and A2-5), key T cycles modes, HUD names the mode:
  1 SDFGI default; 2 SDFGI min cell 0.1 m; 3 SDFGI half resolution; 4 SDFGI default with occlusion on; 5 VoxelGI baked at runtime (re-bake when leaving build view, show "Baking…" and the bake time); 6 cheap fallback: ambient + reflection probe + SSIL.
  Set all static meshes to GI mode Static. Read Sky Light off indoors. Keep SDFGI bounce feedback at or under 0.5.
  A key (P) runs an automatic 20-second camera path through the room for each mode and writes lighting_test.csv: mode, avg FPS, 1% low FPS, avg frame ms, GPU frame ms if available, VRAM used. Tyler reads the leaks by eye.
- FPS counter always on (top corner): FPS, frame ms, mode, day/night, DEMO. Turns red below 30.

== PLAYER, AVATAR, COMPANION ==
- First-person walker (CharacterBody3D): WASD, mouse look, Shift run, Space jump, eye height about 1.7 m, collision with all walls, stairs climbable (step handling or ramps under stairs). Esc frees the mouse. A settings toggle for field of view and mouse sensitivity.
- Mockup avatar (DEMO): a simple, tidy humanoid stand-in on the 2 m grid scale (about 1.8 m), seen in a mirror panel near the gear rack or with C (third-person camera toggle). Put it in an avatar_slot node so the real avatar swaps in later.
- Mockup companion (DEMO): a small translucent floating creature-like shape with a soft inner glow (particles or a mesh; a living-brain feel under a see-through skin), breathing idle motion, follows a little behind and above the player, rests at echo_rest when the player stands still for a while. Put it in a companion_slot node built to hold more companions later (an array, one active). Not the real Echo; label DEMO.

== DATA (recipe v3) ==
- rooms/garage_p0.json: schema_version 3, units "m", up "Y", recipe_version, pieces[] each with: id (stable, never reused, e.g. "kit.wall.0001", "station.hologram_table"), kind ("kit"|"station"|"prop"|"light"), scene path, catalogue_ref (Garage Catalogue ID or null), transform, material_kind, collision, locked (bool), demo (bool).
- A loader script builds the room from the recipe at start. Hand-placed things are fine for P0 only if they're also listed in the recipe.
- One GLB or primitive scene per piece, each inside a small wrapper scene holding Godot-only parts (lights, labels, snap markers).

== PROJECT HYGIENE ==
- Create the Godot project here (the current folder is already a Git repo with LFS installed). Lowercase snake_case for every file and folder name.
- .gitignore: .godot/ (Godot's cache), _refs/, _to_delete/, *.tmp, exported builds. DO commit the *.import files next to assets (Godot 4 needs them).
- .gitattributes (Git LFS) BEFORE the first model or texture is committed: *.glb *.gltf *.blend *.fbx *.obj *.png *.jpg *.jpeg *.webp *.exr *.hdr *.tga *.wav *.ogg *.mp3 *.lmbake *.res filter=lfs diff=lfs merge=lfs -text. Commit .gitattributes first, alone.
- Typed GDScript everywhere; turn on the "untyped declaration" warning. Signals go up, calls go down. No autoloads except a small Settings one if needed.
- Raw .blend files (if any) in a blender/ folder with a .gdignore file.

== MILESTONES (commit after each; message "P0 Mx: …") ==
M0 Brief to Tyler; project created; .gitattributes and .gitignore committed; copy useful scripts from phase0b; pick references from the Catalogue and start _refs_used.md.
M1 Kit pieces + the bay shell + glass roof + mezzanine + stairs + roll-up door + outdoor patch; walker with collision. Headless check: project imports with no script errors; walker spawns inside.
M2 Look pass: materials, the braid zones, wall panels, roots/cables offshoots, ley lines + build view.
M3 All stations as detailed placeholders with Station scene + DEMO labels; hologram table with hidden AreaLight3D.
M4 Light: real-clock day/night + mood dial override, tamed glow, night fog, exposure fixed.
M5 Mockup avatar + mockup companion (slots), companion upgrade demo.
M6 Lighting test modes + auto camera path + lighting_test.csv + FPS HUD.
M7 Recipe v3 complete; README_P0.md (controls, what's DEMO, how to run the lighting test, known limits); NEXT.md; final commit.
Verify what you can headlessly (import, scene loads, script errors, piece counts, recipe read-back). Be honest: you can't judge the look or real FPS; Tyler checks those on the laptop. Report: what's done (and how checked), what's not, and anything that locks us in.

== CONTROLS SUMMARY (put in README_P0.md and on an F1 help overlay) ==
WASD move, Shift run, Space jump, mouse look, Esc free mouse, E use/open door, V build view (ley grid), [ ] mood dial, \ back to clock, T lighting mode, P run lighting test, C third-person/avatar view, U companion upgrade demo (near station), G glass tier, F1 help.
````

---

## Part C: after the build

### When it runs, Tyler checks (about 15 minutes)
1. Walk the bay, the mezzanine and the outdoor patch. Can you get stuck anywhere, or pass through anything?
2. The look: calm and dim enough? Does the braid read (light side, grimy side, blended in between)? Is the hologram table the centrepiece?
3. FPS by day and by night. Press P for the lighting test and send `lighting_test.csv` plus screenshots of any light leaks.
4. The day/night dial and the real-clock mode.
5. The stand-ins: avatar (C) and companion, plus the upgrade demo (U).

### Short lesson (round 4's first 5 steps; about an evening total)
1. Turn on Blender auto-save and make one 2×2×0.1 m tile with scale applied (rung B1). *Needs Blender installed: ask first.*
2. Do Learn GDScript From Zero lessons 1 to 5 in the browser (no install).
3. Build a Main/World/GUI scene with a button that turns a light on and off (rung G2).
4. Export the tile as `floor_tile_2m-col` GLB and import it. Check it measures 2 m and you can stand on it (rungs B4/G4).
5. Put your own tile in the P0 outdoor patch and walk on it (rung G3).

Each step is written as one quest card with its done test. No System code yet. These are the first seed events: Echo's first memories start here.

### Then: avatar P0 and Echo P0 (each its own Claude Code run)
- **Avatar P0:** a Claude-built stand-in, about 1.8 m on the 2 m grid, with a standard humanoid skeleton (bone names other tools recognise, so ready-made animations work later), exported as a T-pose GLB. It drops into the `avatar_slot` with idle and walk. Tyler's own avatar stays a later Blender rung.
- **Echo P0:** body only. The living-brain look under a see-through skin, with idle and "resting above his head" states, nothing faked. It drops into the `companion_slot`. Echo's body is stored as data (points and links), so the web page version and the Godot version can share it. Cheapest proof: a glowing, breathing shape from Godot particles or a mesh.

### Open (not blocking P0)
- The wall and origin rule is round 4's proposal A2-1. Confirm it, or change it before piece 2.
- Outdoor patch size and contents, and exact station spots, are placeholders. Tyler tunes them.
- Echo's tone wording: "starts a bit whiny" vs "never needy". Suggested fix: early Echo is limited and a little clumsy, never needy or guilt-tripping.

*Word scan: clean, no trading or old-project words. C$0.*
