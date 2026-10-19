# Research round 4: tools, activity page, merge map, hologram bench, gear and extras · v1 · Oct 8, 2026

Run by Claude (Project chat) at about 9:30 to 10:30 pm on Oct 8, on Tyler's go ("go ahead and research before the merge"). Seven researchers (jobs A1, A2, B, C, D, F and the philosopher, E) plus one independent checker who did none of the research and re-checked 18 key claims against their original sources: 14 confirmed, 4 fixed for wording (date, merge status, two summaries), none wrong. **Nothing here is adopted.** C$0 spent; nothing downloaded, installed or built.

**How this research is used (Tyler, Oct 8, about 9:20 pm):** the foundation doc (ideas/2026-10-08-system-leveling-foundation.md, v3.24) stays whole. The only changes to it come from this research, as additions or corrections, after Tyler goes through them. The later merge and Claude Code review check how everything fits together. They are not a redesign of decisions already made.

Job F (gear bonuses, equippable extras, small perks, previewing locked pieces) was added to the original round 4 brief from tonight's checklist items 18 to 20. Job D also covers the new "sit-at table vs walk-through pit" question.

Words used below: **SDFGI** = Godot's live bounce lighting. **VoxelGI** = a bounce lighting that is baked in a few seconds and can be re-baked while running. **VRAM** = the graphics card's own memory (Tyler's is 8 GB). **LoRA** = a small style add-on trained on top of an image model. **Image-to-3D** = an AI that guesses a 3D model from one picture.

---

## 1. Bottom line

1. **SDFGI catches up on edits late:** it only refreshes when the camera moves between zones, so a wall placed while standing still can light wrongly until you walk away. Our 0.2 m walls also match its default 0.2 m detail size, which risks light leaking. Measure it on the 4060 against "re-bake VoxelGI when you leave build mode" before treating the lighting choice as final.
2. **The activity page should be one event record with calm views:** a daily sheet first, then a logbook object in the garage. No unread counters, no day-grid calendars, no "while you were away".
3. **The merge map looks new** (no tool colours a child by parent). Start with NEAT, where parentage is exact by design. Add a "blended" colour and a behaviour test so the picture never looks more certain than the brain.
4. **Hologram bench:** build the planning table first. "Both table and pit from one recipe" fits the research, with a quick cut between views. Photo-into-parts gives looks, not engineering parts. Some reference sources forbid AI training (iFixit, Hunyuan3D outputs).
5. **Gear:** keep a piece's look and its perk separate, make perks swappable pairs, and never let gear touch XP or skill checks. Show sealed pieces fully, with an exact "how close" line.
6. **Philosopher's main warning:** a bench that explains before Tyler tries does the understanding for him. Add "guess first", "lift the hood" and "machine splits earn no XP".

---

## 2. Job A: Godot and Blender, the starting tools

### 2a. Learning paths (Job A1)

All free (C$0):
- **Godot:** official "Step by step" and "Your first 3D game" tutorials (docs.godotengine.org). **Learn GDScript From Zero** (GDQuest; free, open source, made for Godot 4, runs in a browser, about half an hour a session) is the best fit for a "foggy start, then it clicks" learner, because you type and see the result straight away.
- **Blender:** Grant Abbitt's free "Get Started With Blender" (about 2 hours, ends in **exporting**, so it is closer to game work). Blender Guru's Donut (Blender 4.0, about 5 hours) is the most recommended but aimed at renders, which don't carry into Godot. Michael Campbell's free 18-hour Blender 4 course on YouTube is a deeper option.
- **Later rungs:** The GameDev Tavern's free Godot 4 3D series (July 2026, intermediate). Kenney's free Godot starter kits, including a grid-placing City Builder kit, to compare against our own placement tool.
- **How to spot an old Godot 3 tutorial:** it uses KinematicBody (now CharacterBody3D), Spatial (now Node3D), SpatialMaterial (now StandardMaterial3D), `move_and_slide(` with values in the brackets, or `connect("signal", self, "method")`. Godot 4 came out in early 2023, so older videos are suspect.

**Godot ladder** (each rung builds a real garage part; the done test is the rung's success target):

| # | Rung | Done test |
|---|---|---|
| G1 | Code basics (Learn GDScript From Zero) | A typed script prints "Garage online" plus the date |
| G2 | Nodes, scenes, signals | A Main scene with World and GUI under it; a button turns a light on and off through a signal |
| G3 | Walk around in 3D | A first-person walker crosses a 10 m floor and can't pass a wall that has collision |
| G4 | Bring Blender parts in | The kit floor tile imports as GLB with name-based collision, measures 2 m, and can be stood on |
| G5 | The kit as reusable scenes | A 6×4-tile floor with walls on the 2 m grid, no gaps |
| G6 | Placement tool v1 (mouse ray plus grid snap) | A workbench ghost follows the mouse in 2 m steps; a click places it |
| G7 | Placement tool v2 (green/red ghost plus undo) | Red over a taken cell and won't place; Ctrl+Z and Ctrl+Y work 5 times in a row |
| G8 | Hologram material | A see-through, edge-glowing material over the bench, steady frame rate on the 4060 |

**Blender ladder:**

| # | Rung | Done test |
|---|---|---|
| B1 | Move around and select | A 2×2×0.1 m tile with scale applied (reads 1, 1, 1) |
| B2 | Edit mode, modifiers, materials | A simple toolbox with a bevel and one material; no flipped faces |
| B3 | Kit pieces on the 2 m grid | Floor, straight wall, corner and doorway pieces with matching origins; snapped side by side with no gaps |
| B4 | Export properly | GLB with apply modifiers, +Y up, one UV map, collision name endings; correct size in Godot |
| B5 | Workbench prop | About 2 m long and 0.9 m high (Tyler's mechanic eye is the check), under 5,000 triangles |
| B6 | Personal kit library | A "Garage Kit" asset library with 8 or more pieces; drag one into a new file and it snaps to the floor |
| B7 | Unwrap and texture | A wood-grain bench top that isn't stretched, same in Godot |
| B8 | Hologram projector prop | A projector base with a named emitter slot the Godot hologram material drops onto |

**Habits top users have that beginners miss** (sourced to the Godot docs unless noted):
- **Version control from day one.** Let Godot generate the ignore files. Turn on Git LFS (big-file storage) before the first model is committed, because adding it later means re-adding files.
- **Lowercase snake_case for every file name.** Windows ignores capital letters but exported builds don't, so a mismatch works while building and breaks after export.
- Keep each asset next to the scene that uses it. Raw .blend files go in a folder Godot ignores.
- **"Signals go up, calls go down."** Each scene should work on its own.
- **Autoloads** (scripts every part can reach) only for self-contained systems. The System's quest and XP manager is the textbook good case; don't make everything one.
- **Typed GDScript**, with the "untyped declaration" warning switched on.
- Apply scale (Ctrl+A) before bevels and export (blendkit.com). Keep modifiers live in Blender and let export apply them, so a bevel can be changed later.

**Beginner traps:** following a Godot 3 tutorial; unapplied scale; flipped normals (black faces); two UV maps, so Godot picks the wrong one; backface culling left off; children reaching up to parents by path; running the mouse ray outside the physics step; using the editor-only undo class in the game.

**First 5 steps, easiest first:**
1. Turn on Blender auto-save and make one 2×2×0.1 m tile with scale applied (B1).
2. Do Learn GDScript From Zero lessons 1 to 5 in the browser (no install).
3. Create the Godot project with Git chosen at creation, then build the Main/World/GUI scene with a light-switch button (G2).
4. Export the tile as `floor_tile_2m-col` GLB, import it, and check it measures 2 m and has collision (B4/G4).
5. Do the first chapters of "Your first 3D game", then swap its floor for Tyler's own tile, so he walks on something he made (G3).

### 2b. Pipeline, lighting, hologram material, ley lines (Job A2)

**Kit pipeline:**
- **One origin rule for every piece**, usually a bottom corner on the grid. Mixed origins are "the single biggest cause of seams" (StraySpark). Sizes in whole grid cells. Faces exactly on the footprint edge. Test the kit by building a room with snapping only: fix the piece, never nudge a copy.
- **How 0.2 m walls sit on a 2 m grid** wasn't covered by any source. PROPOSAL A2-1 below gives a convention.
- **Shared trim-sheet material** (one texture of repeating strips that many pieces use), extracted once in Godot and pointed at by every piece. Godot keeps edits to extracted materials across re-imports, **but renaming a material in Blender breaks the link.** Treat material names as permanent once in use.
- **What survives a Blender re-export:** Godot re-imports the whole file. Godot-only additions belong in a small wrapper scene around each imported piece (PROPOSAL A2-2).
- Simple boxes (`-colonly`) for collision; per-triangle collision only on things that never move. Automatic import LOD (simpler far-away copies) is enough in a room this size.
- **Godot 4.5 to 4.7 changes that help:** edit import settings on many files at once (4.5); better automatic LOD and cheaper reflection probes (4.6); **AreaLight3D** (rectangular lights), vertex-to-vertex snapping in the editor, an axis ruler and live shader previews (4.7, released **June 18, 2026**, confirmed by the checker against the official blog, the GitHub release and a news article).

**SDFGI in a garage that keeps changing** (official docs, confirmed by the checker):
- **It only refreshes when the camera moves in and out of a cascade** (one of the nested detail zones around the camera). A moved door or a new wall shows wrong lighting "until the camera moves away". **This matters for the decision that chose SDFGI because baked light can't follow edits** (section 11). SDFGI follows edits too, just late.
- It doesn't support dynamic occluders (things that move and block light) or dynamic emissive surfaces. Meshes must be set to GI mode Static to count. Read Sky Light should be off in fully indoor scenes.
- Defaults: 0.2 m minimum cell size (**the same as our wall thickness**, which risks leaking), 12.8 m nearest zone, 204.8 m max, 4 cascades. Bounce Feedback above 0.5 can run away to blinding brightness, which is a real risk with a bright hologram.
- **Measured cost:** only one number exists, 2.43 ms per frame on a GTX 1650 with a still camera (Godot's lighting developer, pull request #86267). **No RTX 4060 figure exists.** "About 1 to 1.5 ms on a 4060" is a guess, not confirmed. The planned replacement (HDDAGI, 0.93 ms on the same card) doesn't appear to be merged; don't plan around it.
- **VoxelGI is now a real alternative:** "can be baked in an exported project, which makes it suitable for procedurally generated or user-built levels" (class reference). A bake takes about 5 to 20 seconds, and the geometry must exist before baking. Its glowing materials update live. It also leaks through thin walls.
- **Cheap options:** ambient light plus reflection probes plus SSIL (screen-space bounce light), or half-resolution SDFGI. LightmapGI (fully baked) only suits frozen parts.

**Hologram material:**
- The usual pieces are an edge glow (fresnel), scan lines in world height, flicker with a floor so it never fully blinks out, a slight wobble, a height fade, and output to emission. Unshaded (ignores scene lighting) is cheap and suits something that makes its own light.
- Godot sorts see-through objects per object, not per pixel, so layered holograms can draw in the wrong order. Additive blending sidesteps most of it.
- **SDFGI won't pick up a flickering emissive surface,** so the hologram won't light the room on its own. Put a real hidden light in the bench, an AreaLight3D in 4.7.
- **Keeping it off the neon look:** since 4.6, glow is blended before tonemapping, so set the glow threshold so only real emitters bloom. One muted colour, a thin rim, faint lines, rare flicker.

**Floor ley lines:** the cheapest and cleanest is a grid drawn by the floor's own shader from world position. Lines keep the same apparent width at any distance and fade far away. One shared switch can show it only in build mode. Decals and line meshes cost more and suit only a few axis lines.

**Job A PROPOSALs (none adopted):**
- **A1-1** Every ladder rung becomes a quest whose done test is its success target, using the existing help ladder.
- **A1-2** Alternate the tools: a Blender rung, then the Godot rung that uses it, so each session ends with something visible in the garage.
- **A1-3** Make the quest and XP system an autoload; everything else stays as normal scenes.
- **A2-1 Wall convention:** walls centred on the grid line (0.1 m each side), origin at the bottom of the wall's start point on the line, corner and post pieces fill the 0.2×0.2 m overlap, floor tops at storey level with the slab hanging below.
- **A2-2** One GLB per piece, each wrapped in a small Godot scene that holds Godot-only parts (snap markers, lights, metadata), so they survive every re-export.
- **A2-3** One shared trim-sheet material, names frozen once in use.
- **A2-4 Measure before trusting the lighting choice.** With the first room, run Godot's profiler on the 4060: SDFGI at default, 0.1 m cells and half resolution, each with occlusion on and off. Then **A2-5**, the same test with "re-bake VoxelGI when build mode ends", comparing cost, leaks and the edit lag. C$0, about an evening.
- **A2-6** Hologram: unshaded, additive, thin rim, faint lines, rare flicker, one muted colour, plus one hidden AreaLight3D doing the real lighting.
- **A2-7** Ley lines in two layers: faint etched seams in the floor texture always (no glow), plus a brighter shader grid only in build mode.

---

## 3. Job B: activity page, inbox or feed

### Findings
- **Batching beats a live drip, and showing nothing is worse than both.** In a two-week field study with 200+ people, notifications delivered three times a day (9 am, 3 pm, 9 pm) left people happier, more attentive and less stressed. The no-notification group felt *more* anxious, and hourly batches barely helped (Fitz et al., confirmed by the checker).
- **People switch off what floods them.** 43% of people who got no news alerts had turned them off on purpose (Reuters Institute 2025).
- **Short-lived pop-ups need a lasting, findable history** (a colony-sim's message tab that players didn't know existed). **Blinking alerts that need dismissing anger players** (a strategy game; they asked for a short flash and "clear all").
- **"New item" red dots were rejected almost unanimously** in one online game, partly because they flagged things the player had just done themselves. A count that never clears trains people to ignore it.
- **Nielsen Norman Group:** interrupt only for urgent, action-needed events; never let a passive message be the only home of important info; every out-of-context message must make sense on its own. This matches the existing popup rule.
- **The user owns the loudness.** Phone systems let the app set a starting level per message type, then only the user can change it, and quiet types still land in the drawer (Android channels). iOS adds a "preview the next summary" button, which fits the previewable rule. iOS also shows per-app daily counts, which Anima should not copy.
- **Removing a streak counter changed behaviour.** When GitHub dropped streaks in 2016, long streaks and token one-change days faded. That is outside support for the no-streaks rule.
- **Changelogs are for people:** newest first, dated, grouped by Added, Changed, Removed and Fixed, complete (keepachangelog.com). Difficulty and rule changes fit this shape.
- **A log of what you learned beats a log of what you did** (a space game's ship log that "connects the dots"). **Recaps that only repeat totals feel thin** (a fitness app's year recap). **Expiring rewards and "we haven't seen you" messages** create guilt and are listed as dark patterns (designs that work against the player) in game research.

### Patterns that work (checked against Anima's rules)
- **One event record, many views.** Each change is saved once (type, what happened, the "why it counted" line, time, links). The pop-up card, the room object, the log and any digest all read from it. That satisfies "never the only home" and "the room holds the state, the card holds the moment".
- Grouped by type, newest first, dated. Difficulty and rule changes written as plain patch notes with the reason, which also feeds the monthly "still the game?" check.
- A loudness setting per event type that Tyler owns (card plus room, room only, or log only). Quiet types still land in the log.
- Small events rolled into one entry ("+40 XP across 3 sessions on Godot"), with the reasons expandable underneath.
- Entries describe what was learned or built, never time spent. Milestones stand out in an otherwise calm list. Nothing expires.

### Patterns to avoid
- Any unread counter or red dot (a usage signal, and badge anxiety).
- Day-grid calendars: the gaps read as broken streaks.
- "Since you were last here", "while you were away", "it's been N days".
- Expiring rewards; blinking alerts; per-day volume numbers; recaps that only restate totals.
- Mixing Echo's voice into the System's records. Only Echo notices; the log only records.

### Job B PROPOSALs (none adopted)
All three share the one event record, which is the foundational part and gets built once.
- **B-1 The Logbook:** a real object in the garage (a bound logbook or a tape reel on the bench) plus the same view as a page. Newest first, filters, search, pins, a patch-notes tab for rule and difficulty changes. **No unread count:** Tyler moves his own bookmark ribbon, so nothing tracks what he has viewed. Effort: medium.
- **B-2 Day Sheet and Week Sheet:** one summary card at the daily quest-batch moment, rolled up by skill with reasons expandable and a "preview the next sheet" button; a weekly sheet of what was learned and built and why anything changed. Old sheets file into the Logbook. **A day with nothing logged makes no sheet**, never an empty one that looks like a gap. Effort: low once the record exists, and the cheapest thing to show before the 3D garage exists.
- **B-3 Two linked lanes:** "What changed" (System, neutral recording voice) and "What Echo noticed" (belief changes only, on the existing "What Echo knows about me" page), each linking to the other. Kept as two places so the System never feels like it's watching. Effort: medium.

Researcher's recommendation: build the event record, start with B-2, add B-1 once the garage exists, and fold in B-3's links later.

---

## 4. Job C: the merge map

### Findings
- **Merging tools merge but don't draw maps.** mergekit (the main toolkit; runs on a normal processor or a GPU with 8 GB) supports SLERP and per-layer "gradient" settings, but produces no visual or per-layer report. A point-and-click merging app shows history only.
- **The closest thing found is for image models:** a ComfyUI node draws a heatmap of how far apart two image models are, block by block. It compares two models, not a child against two parents.
- **Papers draw it, tools don't.** Sakana AI's evolutionary merging paper colours the evolved layer path blue for model A and red for model B, but only as static figures.
- **modelDNA (July 2026)** estimates a merge's mix proportions and per-layer blend curves from weights sampled alone (about 100 to 300 MB per model), reporting r = 0.999 on a SLERP merge's curve (abstract, confirmed by the checker). It shows "how much of each parent is in each layer" can be measured.
- **NEAT gives parentage for free:** every gene has a permanent innovation number. Matching genes come randomly from either parent; genes only one parent has come from the fitter one (Stanley and Miikkulainen 2002, confirmed). neat-python's drawing tools don't colour by parent. **No tool was found that does** (not confirmed absent).
- **Cheap ways to measure "closer to A or B":** the SLERP blend value itself (known, free); cosine similarity or relative distance per weight block (processor, seconds to minutes for a 0.5B model); CKA, which compares what layers *do* on the same inputs (GPU, minutes); knocking out one layer and measuring the score drop (the honest importance test, but one run per layer).
- **Warning:** being close to a parent isn't the same as mattering. A 2026 paper shows a layer can look very different by cosine and still be crucial. The map should show "closeness" and "importance" as two different things.
- **Automatic per-layer search is proven** (Sakana; a 2025 paper finding good merges in under 500 tries). **No published tool or study was found where a person picks layers from a parent-coloured map** (not confirmed absent). Neighbouring layers tend to cluster, and an early-layer change ripples into later ones.
- **Why merges break when parents start from different places:** networks trained from different random starts can do the same job with units in a different order, so averaging mixes mismatched parts. That's why practical SLERP merges use two fine-tunes of the same base.

### Licences for the planned Qwen merge (Hugging Face model pages, confirmed by the checker)
- Qwen2.5-0.5B-Instruct and Qwen2.5-Coder-0.5B-Instruct: both Apache-2.0, both 24 layers, same base. **A clean pair.**
- Qwen2.5-3B-Instruct: "qwen-research", a different, more restrictive licence.
- Qwen3-0.6B: Apache-2.0 but 28 layers, so it can't merge with Qwen2.5.
- **A quick licence check should look at:** each parent's licence field (read the link if it says "other"); each parent's base-model chain upward; naming and credit rules; use-policy and user-count clauses; and same architecture and layer count (a compatibility check, but it belongs at the same gate). All the same permissive licence = pass; anything mixed, "other" or research-only = stop and show Tyler.

### What's proven, what's new
- **Proven:** NEAT parentage is exact; SLERP's per-layer value is known; mix proportions can be recovered from weights; automatic per-layer search beats one uniform blend; closeness is a poor stand-in for importance.
- **Looks new (not confirmed):** a 3D child map coloured by parent; a person choosing layers from it; a fair test of person-guided vs automatic search with the same number of tries.

### Job C PROPOSALs (none adopted)
- **C-1 NEAT merge map first** (C$0, processor only). Draw a NEAT child in the living-brain style: A-only, B-only, matched-from-A and matched-from-B colours, with thickness showing how far a weight moved. The colours are exact, not estimated.
- **C-2 Qwen "closeness ribbon" plus licence gate:** for the clean 0.5B pair, show per layer the blend value set, weight closeness to each parent, and (middle route) CKA on about 50 fixed prompts. The expensive route, knock-out tests, runs only on chosen children. The licence gate runs before any merge.
- **C-3 "Paint the layers" with a fair test:** Tyler paints per-layer blend values on the map (mergekit already accepts per-layer settings), in groups of neighbouring layers, compared fairly against random and a simple automatic search with the same number of tries. **Researcher's pushback:** don't assume the map steers better than a simple search. If it doesn't, its job becomes "explain what the search did", which is still useful.
- **Philosopher's addition (E-5):** a third colour, "blended / not one parent", a permanent label ("shows where parts came from, not what the child does"), and a behaviour test beside it (the same small tasks on parent A, parent B and the child).

### First NEAT-tank experiment (free, small)
Run neat-python's XOR example (usually solves in 50 to 150 generations, a few seconds). Take the two fittest genomes from different species, cross them 20 times, label every child gene (A, B or matched), score each child and draw it in those colours. Bonus lesson for the blend slider: cross the winners of two separate runs, whose gene IDs don't line up, and watch the children do worse.
**Done test:** every gene has one label and the counts add up; all 20 children have a score and a picture; one line reports how many children matched or beat the weaker parent, same-run vs separate-run.
**Check first:** how neat-python actually stores gene IDs (possibly by connection end-points within a run, not global numbers). Not confirmed.

---

## 5. Job D: the hologram bench and table, by stage

**Stage 0, ask and it appears.** A flat see-through card is trivial (a flat rectangle with a glowing, see-through material). Godot can load images and models while running. True 3D from one picture on 8 GB:
- **Hunyuan3D 2.0 shape only:** at least 6 GB for shape; adding texture needs about 24.5 GB, so no texture on this laptop. **Licence (confirmed):** it doesn't apply in the EU, UK or South Korea (Canada is fine) and **forbids using its outputs to improve any other AI model**, so its outputs can never go into Stage 3 training.
- **Stable Fast 3D:** a rough, low-detail, textured, unwrapped mesh in under a second. VRAM not stated. Free under US$1M yearly revenue.
- **TRELLIS.2 (MIT licence):** officially needs 24 GB. A community fork claims to fit 8 GB, not confirmed.
- Hunyuan3D 2.1 (10 GB shape, 21 GB texture) doesn't fit.

**Stage 1, the planning table.**
- The 1995 "Worlds in Miniature" study (a hand-held small copy of the world you edit) found people picked it up fast. **Corrected wording from the checker:** instant updating caused clutter and things hiding each other, and moving the camera live was "highly disorienting", so the full-size world updated after the user finished. A rotation grid coarser than about 45° made some people think they couldn't rotate at all.
- Later work: cutaways beat see-through walls for seeing inside; quick jumps beat slow animated fly-ins.
- A real-world sand table with projected maps (NCSU's Tangible Landscape) feels powerful because an edit instantly shows a **consequence** (water flow, flooding), not just a moved piece.
- How edits go back: the table *is* a drawing of the recipe, so moving a piece changes the recipe, then the world redraws. Low cost, C$0.

**Stage 2, exploded parts plus painter mode.**
- CAD exploded views exist in Fusion (personal plan, from a 2020 post: 10 editable documents, STEP export kept, current terms not confirmed) and FreeCAD.
- **The free Blender STEP Importer** (GPL, Blender 5.1 and newer) brings in CAD assembly structure as collections. **It can't export STEP back** (confirmed). Edits therefore go back as per-part position offsets and notes in a small recipe-style file. A true round trip to CAD needs Fusion or FreeCAD.
- **iFixit's terms forbid AI training without written permission** (confirmed). It's fine to read as reference, not to collect.
- **Painter mode:** a free GPU Texture Painter add-on exists for Godot 4.4 (MIT licence; paints while running). Whether it saves textures back out is not confirmed. Painting needs clean UV maps: our own Blender parts will have them, but AI meshes often don't.

**Stage 3, photo into parts plus his own image model.**
- Part-aware 3D research (2025): PartCrafter (about 8 GB recommended, licence not stated), OmniPart (built on TRELLIS), NVIDIA PartPacker (non-commercial licence), PartField (cuts an existing 3D shape into parts), HoloPart (fills in hidden parts).
- **Reality check:** all of them produce visual parts, not engineering parts with real joints, threads or fit. Nothing found gives CAD-accurate parts from a photo. The fastest real route to exploded parts is still CAD files.
- **His own image model:** the kohya training docs say an SDXL LoRA "can be done with 8GB GPU memory (10GB recommended)" with specific memory-saving settings (confirmed). A 2026 hardware guide says 10 to 12 GB minimum. So: SD 1.5 LoRA fits, SDXL is borderline, Flux doesn't fit.

### Table vs pit vs both (the new scale question)

| | Sit-at table | Walk-through pit | Both |
|---|---|---|---|
| Good for | Overview, layout edits, notes, painting small things | Sense of scale, standing inside, checking sightlines | Plan small, check big |
| Problems | Small pieces hard to pick (needs zoom and snapping) | Navigation, clutter around you, more drawing work | The two views must never disagree (one recipe solves it); the switch is the risky moment |
| Cost on this laptop | Low | Medium to high (basically drawing the real world inside the garage) | Medium: the pit reuses the world drawing |

- **Research verdict:** "both, from one recipe" fits the evidence and the existing design. Build the table first.
- Switch with a quick cut or short fade, never a long forced zoom. A 30-person study rated picking the scale *as part of the jump* more comfortable than a separate "pick your scale" step.
- Cutaways, not see-through walls. Update after the edit finishes. Offer a field-of-view setting (a mismatched one can cause motion sickness even on a flat screen).

### Cheap vs expensive routes
- **Cheap (C$0):** flat cards; Hunyuan3D 2.0 shape-only or Stable Fast 3D; the recipe table; our own Blender parts for exploded view; the GPU Texture Painter; the Blender STEP Importer; Fusion personal; an SD 1.5 LoRA.
- **Expensive (outside the C$0 rule, not recommended now):** rented cloud GPUs (24 GB+) for TRELLIS.2, Hunyuan 2.1 texturing or Flux training; paid image-to-3D services; a VR headset for a true walk-in pit. Prices weren't looked up.

### Dataset licences (for Stage 3 training)

| Source | Licence | OK for a personal model? |
|---|---|---|
| CGHD (hand-drawn circuit diagrams) | CC0 public domain | **Yes** |
| Objaverse 1.0 | ODC-By overall; per-object Creative Commons, including about 77K non-commercial objects (confirmed) | **Yes, if the non-commercial objects are filtered out** |
| Objaverse-XL | ODC-By overall; many per-object licences unmarked | Unclear for unmarked objects |
| ABC (CAD models from Onshape) | Copyright stays with each creator under Onshape's terms | Unclear, mixed |
| Fusion 360 Gallery | Non-commercial research only (confirmed) | Non-commercial; is hobby use "research"? Unclear |
| ShapeNet, PartNet | Non-commercial research and education (confirmed) | Non-commercial |
| iFixit | All rights reserved; AI training forbidden | **No** |
| Hunyuan3D outputs | May not improve other AI models | **No** |
| Manufacturer parts diagrams | Not researched | Assume no |

### What Tyler is likely missing
1. Hunyuan3D's output rule: its models must never enter the Stage 3 training set.
2. iFixit is off-limits for training even though it's the obvious repair source.
3. Photo-into-parts gives looks, not engineering. Real exploded parts come fastest from CAD files.
4. STEP is one-way in the free Blender route.
5. Painter mode needs clean UV maps.
6. The table's payoff is showing consequences, not just moving pieces.
7. Open wiring data is scarce: CGHD is hand-drawn schematics, not real harness photos.

### Job D PROPOSALs (none adopted)
- **D-A One recipe, two views:** table first; the pit later reuses the world drawing; a quick cut with the scale picked as you jump.
- **D-B "Giant's view" pit first:** a walk-*around* miniature at about 1:20 on the pit floor before a true walk-*inside* view. Cheaper, and less clutter around the camera.
- **D-C A Stage 0 ladder:** flat card, then Stable Fast 3D, then Hunyuan 2.0 shape-only, then a TRELLIS.2 8 GB fork trial, each tested before the next.
- **D-D A licence tag on every catalogue item** (owned / CC0 / CC-BY / non-commercial / no-train), so Stage 3 can only ever train on cleared items.
- **D-E** Stage 2 starts from CAD imports through the STEP Importer; edits save as a per-part offset and notes file.

---

## 6. Job E: the philosopher

1. **The garage is his soap sculpture.** Papert's learning-by-making grew from children carving soap over weeks; building the garage is the same, the place is both classroom and carving (Papert and Harel 1991; Bret Victor's "create by reacting"). Risk: polishing too early and swapping his rough pieces for nicer ready-made ones. **PROPOSAL E-1:** keep the first rough version of every garage piece he builds, with a "first build" tag on the improved version that opens the original beside it. *Fits; extends the decided "first-attempt versions kept" rule from gear to garage pieces.*
2. **Struggle first, then the bench explains.** A review of 53 studies found that trying before being taught builds deeper understanding, even when the try fails (Sinha and Kapur 2021). Bjork's "desirable difficulties" says the same, and handing the answer over too early kills curiosity (Loewenstein). **PROPOSAL E-2:** an optional "guess first" step on the bench: predict the parts, then the bench reveals the breakdown and shows what he got right, missed or invented. Skipping moves down the help ladder. *Fits the help ladder; must never be forced (no guilt).*
3. **When the tool does the understanding for him.** Automation leaves people with only the hardest cases, out of practice (Bainbridge 1983). In Anthropic's 52-person study, learners using AI scored 17 percentage points lower on a follow-up quiz (50% vs 67%), with debugging hit hardest; people who only asked concept questions kept their learning. In a high-school maths study (PNAS 2025), a plain chatbot group did 17% worse once AI was removed, while a hints-only tutor group did about the same as no AI (both confirmed by the checker). **PROPOSAL E-3:** machine-made splits are marked "machine split" and earn no XP; the XP-worthy work is Tyler correcting them, and those corrections become the training examples. Echo and the bench default to concept-question help, never the finished answer. *Fits XP-only-for-checked-work.*
4. **A tool he can open, judged by something that doesn't flatter.** Illich's "convivial" tools extend what a person can do on their own terms; Crawford argues a machine is an honest judge: it runs or it doesn't. **PROPOSAL E-4:** every bench tool has a "lift the hood" view showing how a result was made (which rule or model, how sure) and lets him redo the step by hand. Proof checks report like a test stand: works or doesn't, and why, with no praise and no blame. *Fits.*
5. **The merge map looks tidier than the brain it shows.** James C. Scott's managed forests: only what could be counted was "seen", so messy forests became neat, fragile rows. Networks store more ideas than they have units (superposition, Anthropic 2022), so "this part came from parent A" can mislead. **PROPOSAL E-5** is in Job C above. *Fits the honest-visuals rule.*
6. **The record: a notebook for looking back, not a scoreboard.** Schön's reflection after the work is what a good activity page gives; Goodhart's law (as restated by Strathern) warns that "when a measure becomes a target, it ceases to be a good measure". Tracking an activity can make people do more of it but enjoy it less (Etkin 2016). **PROPOSAL E-6:** the activity page opens on a story view ("what changed, why, what surprised you"), never hours, session counts or week-vs-week; Tyler can tag anything "tinkering, don't count", kept in the record but never scored. *Fits; open tension: Echo remembers everything, and the feeling of being tracked depends on how often Echo brings it up.*
7. **Make XP feel like information, not wages.** Expected rewards for finishing tasks can undermine enjoyment (Deci, Koestner and Ryan 1999; Cameron and Pierce argue the harm is smaller, so it's debated); feedback about new ability tends to help. **PROPOSAL E-7:** lead every XP award with a "what this shows you can now do" line, number second, and keep pure tinkering unpriced. *Fits; possible clash if any gear bonus ever multiplied XP (see Job F).*
8. **Show what's ahead, not how to do it.** The evidence on spoilers is split, but curiosity research is clearer: knowing roughly what's coming builds curiosity, being handed the answer ends it. **PROPOSAL E-8:** two preview rules. Gear and cosmetics are fully previewable (try anything on). Learning content gets a "silhouette preview": the finished thing and what it unlocks, not the steps. *Refines the new "everything viewable" rule; a full how-to preview would act as a walkthrough while still earning solo XP.*

---

## 7. Job F: gear bonuses, equippable extras, small perks, previews

### Findings
- **Two kinds of progress:** vertical (stronger, bigger numbers) and horizontal (more options at about the same strength, called sidegrades). Horizontal is healthier, but sidegrades are rarely truly equal, and content that only gives sidegrades can feel dead, so games run both side by side (MassivelyOP 2025). In a one-player world nobody competes, so the main risk is a bonus that feels pointless. That's why keeping "bonus" broad (information, creative options, looks) matters.
- **Power creep** (each new item slightly stronger until old ones are useless) is fixed by adding tools rather than making them bigger, and by giving old pieces new uses. Watch for **complexity creep**: too many stacked effects make the card hard to read.
- **Say your limits early and keep them:** one online game's president, on a new gear tier: "Some progression is OK, but pushing players onto a gear treadmill isn't OK."
- **Gear that changes how you play, not how strong you are** (inspiration only: a hand-drawn platformer's charm system): movement charms (faster run, more dashes), info charms (shows your map position, marks missed items), trade-off charms, limited slots, and swapping only at rest spots. Another game pairs every upgrade as a red/green choice, swappable freely, with refunds.
- **Look and power kept separate** (a superhero game): once a suit's power is unlocked, it works with any suit.
- **Why people chase looks with no power:** achievement, belonging, status and novelty (a 2025 interview study). In one-player Anima, achievement and novelty remain, which fits "I built this".
- **Fake progress backfires.** Lasting motivation needs autonomy, competence and relatedness (self-determination theory); telling players they've improved when they haven't backfires. That backs XP only for checked work.
- **Extras categories found** (inspiration only): name cards and banners, titles, charms, voice lines, sprays, poses and intros; back items, pets, trails, surface skins, music; boost trails, goal effects, engine sounds, anthems, borders.
- **Clutter fixes:** a wardrobe where a learned look stays forever without keeping the item, sets showing which pieces are missing, filters, saved outfits, and auto-switching outfits by situation. **"New" markers that never clear** cause "red dot blindness", and players asked for an off switch.
- **Small perks:** some armor pieces make you faster on sand or quieter, with set bonuses that switch on only after upgrading twice, so the perk rewards mastery. A scanner reveals extra lore into a logbook and is never needed to finish. Perks are spaced by tiered gates. They're kept from breaking things by limited slots, swapping at one set place, trade-offs, and a cost for going over the cap. No source gave numbers for how much a movement perk can boost before it breaks a space; that needs playtesting.
- **Showing locked items:** one game shows a grey box with a question mark until the level; another hides some items until you get them. The **goal-gradient effect** means people push harder as a goal gets closer (Kivetz et al. 2006; a 2022 survey of 1,724 players). Rewards can also feel like chores or manipulation when tied to time pressure (Frommel and Mandryk 2022), which Anima avoids with no time limits and no streaks.

### Job F PROPOSALs (none adopted)
- **F-1 "Look + Knack":** every built piece has a look and one knack (a small perk) from four families: **Stride** (move faster, jump a bit higher), **Insight** (extra detail on a panel), **Craft** (an extra tool option) and **Flair** (cosmetic). Once unlocked, a knack can be worn with any look. Knacks come in swappable A/B pairs at the workbench, and card slots limit how many are worn. Upgrading a piece twice can switch on a small set knack. *Rule check: nothing gatekept, refunds kept, no randomness. **Close call:** an Insight knack may only add detail, never hide something a level-1 user needs. **Hard line:** no knack touches XP or skill checks, so ranks stay honest.*
- **F-2 Glass rack with a try-on mirror:** sealed pieces sit fully visible behind glass, never a question mark (he built them). Tapping one gives an inspect view, a mirror to try it on the avatar and Echo, and an exact line ("Level 14 in Modelling: you're 12, 60% to 13"). The glass clears a little as the level gets close. *Fits item 19 and the viewable rule; the glass is a property of the object, not a badge.*
- **F-3 Wardrobe catalogue with saved Looks:** everything built and unlocked, kept forever, first attempts shown as a version line. Filters (category, slot, family, skill, project), favourites, sets showing what's missing, saved whole-card Looks with optional auto-switch per garage zone, drag-and-drop onto the card. "New" is a quiet glow that clears once seen, with no counter and a global off switch. *Fits; the glow must stay quiet and switchable or it acts like a badge.*

---

## 8. Proposed additions and corrections to the foundation (NOT applied; for Tyler's yes, one at a time)

Each would go into ideas/2026-10-08-system-leveling-foundation.md only with Tyler's yes, with a dated records line. Nothing else in the doc changes.

| # | Kind | Section | Proposed change | From |
|---|---|---|---|---|
| 1 | Correction | 11, lighting | Keep SDFGI as the current pick, but record that it refreshes only when the camera moves between cascades and that 0.2 m walls match its default cell size; the first room includes the SDFGI vs "VoxelGI re-baked on leaving build mode" profiler test before the choice is final. | A2 |
| 2 | Addition | 11 / hologram | The hologram's real light comes from a hidden AreaLight3D (Godot 4.7), because SDFGI ignores flickering emissive surfaces. | A2 |
| 3 | Addition | 6, gear | Gear bonuses never touch XP or skill checks (keeps ranks honest); an information bonus only ever adds detail, never hides something level 1 needs. | F, E-7 |
| 4 | Addition | 6, card | Perk shape: look and perk kept separate, perks as swappable pairs at the workbench, limited slots (F-1 in some form). | F |
| 5 | Addition | 6, sealed pieces | Sealed pieces shown fully (no question marks), with an exact "how close" line and a try-on mirror (F-2). | F |
| 6 | Refinement | 6, standing rule | "Everything viewable": gear and cosmetics fully previewable; learning content previewed as the finished thing and what it unlocks, not the steps. | E-8 |
| 7 | Addition | 6, activity page | Built on one event record; no unread counters, day-grid calendars or "while you were away" wording; start with the Day/Week Sheet, add the Logbook object later (B-1, B-2). | B |
| 8 | Addition | 2, AI Forge | Merge map adds a "blended" colour, a "where parts came from, not what it does" label and a behaviour test; first experiment is the NEAT crossover above; licence gate checks the base-model chain. | C, E-5 |
| 9 | Addition | 2 / hologram idea | Bench learning rules: optional "guess first" before a reveal; "lift the hood" on every tool; machine-made splits earn no XP, Tyler's corrections do. | E-2, E-3, E-4 |
| 10 | Addition | 11 / hologram idea | Table first, both table and pit from one recipe, quick cut between views; licence tag on every catalogue item so training only uses cleared items. | D |
| 11 | Addition | 6 or 11 | First rough version of every garage piece kept, with a "first build" tag on the improved one. | E-1 |
| 12 | Flag for the merge pass | 6, Unlocks | "New tools gated until the basics are earned" sits next to item 18 ("gear never gatekeeps real tools"). Probably not a clash (level unlocks vs gear), but the merge pass should word it so the two can't be read as contradicting. | consistency |

---

## 9. Questions for Tyler (one line each)

1. Will you mostly edit standing still in one spot? If yes, SDFGI's late refresh matters more.
2. Is a 5 to 20 second lighting update when you leave build mode acceptable (the VoxelGI route)?
3. Should the hologram actually light the bench and your face, or only look lit?
4. Should the floor ley lines ever glow, or stay as etched seams except in build mode?
5. Is the garage flat-screen only for good, or is a VR headset ever in the plan? (It changes the pit's cost.)
6. Is Stage 3 strictly personal and non-commercial forever? (It decides which datasets are usable.)
7. Do you have CAD (STEP) files of real equipment you work on that could seed the exploded view?
8. When you walk into the pit, what do you want to check that the table can't show?
9. When you strip down an unfamiliar part, do you guess what's inside first, or open it and look?
10. Should machine-made photo splits ever count toward a level, or only your corrections to them?
11. Merge map: colour by where parts came from, by measured closeness, or both side by side?
12. Is the licence gate a hard stop, or a warning you can override?
13. Activity log: every XP award as its own line, or rolled up per session or day by default?
14. Daily sheet with each quest batch, weekly only, or both?
15. Any numbers on the activity page at all, or a story view only?
16. Knacks: swap only at the workbench, or anywhere?
17. Should movement knacks (jump, speed) work everywhere, or only in play areas so the workspace stays calm?
18. Sealed pieces: always fully visible, or are some surprise reveals OK?
19. First tutorial style: a build-a-scene course (Grant Abbitt) or a watch-along (Donut)?
20. Should garage sizes like bench height and door width come from your real shop?

---

## 10. Not confirmed / not covered

- **No RTX 4060 SDFGI timing exists.** The only measured number is a GTX 1650. Whether any trick forces SDFGI to refresh after an edit is unknown, as is whether static see-through emissive materials count in SDFGI.
- HDDAGI's merge status (very likely not merged; the thread is locked).
- The TRELLIS.2 8 GB fork; VRAM for Stable Fast 3D, Hunyuan 2.0 mini, OmniPart, PartField and HoloPart; licences for PartCrafter, OmniPart, HoloPart, PartField and Hunyuan 2.1.
- Whether the Godot GPU Texture Painter saves textures out; Onshape free-plan exploded views; FreeCAD 1.x's built-in exploded view; current Fusion personal terms.
- How neat-python stores gene IDs; modelDNA's hardware needs; exact run times on the laptop; whether a map-guided merge tool or a NEAT parent-colouring tool already exists somewhere.
- The batching study's sample was in India; red-dot advice is from a vendor blog without studies; the GitHub streak paper's numbers weren't in the abstract.
- How much a movement perk can boost before it breaks a space (no numbers anywhere; playtest).
- Papert was read through a secondary site; Sennett's point came from a reader's notes page.
- Prices for cloud GPUs, a VR headset and paid image-to-3D services weren't looked up.
- Not covered: weekly summaries in strategy games and fitness apps; Brackeys' current Godot 4 series; which Blender 4.x tutorials still work in 5.x.

---

## 11. Sources

**Job A (tools)**
- https://docs.godotengine.org/en/stable/getting_started/step_by_step/index.html
- https://gdquest.com/tutorial/godot/learning-paths/
- https://gdquest.itch.io/learn-godot-gdscript
- https://www.blenderguru.com/tutorials/blender-4-beginner-donut-tutorial
- https://gamedev.tv/courses/get-started-blender
- https://blenderartists.org/t/the-most-complete-blender-4-course-is-now-available-for-free-on-youtube/1541123
- https://www.creativebloq.com/3d/video-game-design/video-tutorial-series-shows-how-to-make-a-3d-game-in-free-godot-engine
- https://store.godotengine.org/publisher/kenney/
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/migrating/upgrading_to_godot_4.rst
- https://www.surmado.com/blog/ai-mistakes-in-godot-4-code
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/best_practices/version_control_systems.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/best_practices/project_organization.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/best_practices/scene_organization.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/best_practices/autoloads_versus_regular_nodes.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/scripting/gdscript/static_typing.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/scripting/gdscript/gdscript_styleguide.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/node_type_customization.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/available_formats.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/assets_pipeline/importing_3d_scenes/advanced_import_settings.rst
- https://forum.godotengine.org/t/import-process-ignores-scales-and-uvs/109528
- https://www.blendkit.com/docs/tutorials/most-common-upload-problems/why-applying-scale-matters/
- https://uhiyama-lab.com/en/notes/blender/common-mistakes-troubleshooting/
- https://styly.cc/tips/blender-asset-browser-efficient-scene-creation/
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/physics/ray-casting.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/classes/class_undoredo.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/shaders/your_first_shader/your_second_3d_shader.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/global_illumination/using_sdfgi.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/global_illumination/introduction_to_global_illumination.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/global_illumination/using_voxel_gi.rst
- https://raw.githubusercontent.com/godotengine/godot/master/doc/classes/Environment.xml
- https://raw.githubusercontent.com/godotengine/godot/master/doc/classes/VoxelGI.xml
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/visibility_ranges.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/3d_rendering_limitations.rst
- https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/using_decals.rst
- https://godotengine.org/releases/4.5/
- https://godotengine.org/releases/4.6/
- https://godotengine.org/releases/4.7/
- https://github.com/godotengine/godot/releases/tag/4.7-stable
- https://www.gamedev.net/news/godot-47-released-r4011/
- https://godotengine.org/article/rendering-priorities-january-2024/
- https://github.com/godotengine/godot/pull/86267
- https://godotforums.org/d/32969/6
- https://bugnet.io/blog/how-to-fix-sdfgi-light-leaking-into-interiors-godot
- https://www.strayspark.studio/learn/tutorials/build-modular-levels-that-snap-together
- https://polycount.com/discussion/comment/2369119
- https://www.artstation.com/a/34267016
- https://godotshaders.com/shader/scifi-hologram/
- https://godotshaders.com/shader/3d-hologram-shader/
- https://godotshaders.com/shader/infinite-ground-grid/

**Job B (activity page)**
- https://communities.springernature.com/posts/batching-notifications-can-improve-attention-well-being-and-productivity
- https://scholars.duke.edu/publication/1402953
- https://www.newscaststudio.com/2025/06/23/study-finds-majority-of-mobile-users-avoid-news-alerts-due-to-overload/
- https://steamcommunity.com/app/294100/discussions/0/1744483505471441142
- https://steamcommunity.com/app/281990/discussions/0/3828666806669716505
- https://forums.eveonline.com/t/new-item-notification/219547
- https://www.dolfy.ai/blog/notification-badge-problem-red-dot-mobile-apps
- https://nngroup.com/articles/indicators-validations-notifications
- https://www.howtogeek.com/751402/how-to-set-up-notification-summary-on-iphone-and-ipad/
- https://developer.android.com/training/notify-user/channels
- https://physics.paperswithcode.com/paper/how-gamification-affects-software-developers
- https://thenextweb.com/news/github-streaks-dead-thank-the-sun-god
- https://keepachangelog.com/en/1.1.0/
- https://greglobanov.substack.com/p/game-musings-quest-logs
- https://www.gamedeveloper.com/design/clearly-and-considerately-ux-designing-of-quest
- https://steamcommunity.com/app/753640/discussions/0/3194739612545860731
- https://dwarffortresswiki.org/index.php/v0.34:Reports
- https://forums.elderscrollsonline.com/en/discussion/comment/8103018/
- https://www.universityxp.com/news/2025/7/25/we-havent-seen-you-in-a-while-duolingos-passive-aggressive-strategy-for-keeping-users-hooked
- https://arxiv.org/html/2412.05039v1
- https://www.deceptive.design/articles/dark-patterns-in-the-design-of-games
- https://kotaku.com.au/2022/10/call-of-duty-modern-warfare-2-players-abhor-the-new-hulu-like-menus
- https://gadgetsandwearables.com/2025/12/20/strava-year-in-sport/
- https://us.forums.blizzard.com/en/blizzard/t/concerns-about-api-changes-for-progress/1583

**Job C (merge map)**
- https://github.com/arcee-ai/mergekit
- https://arxiv.org/html/2403.13257v3
- https://raw.githubusercontent.com/arcee-ai/mergekit/main/examples/gradient-slerp.yml
- https://github.com/flowritecom/flow-merge-ui
- https://comfy.icu/node/ModelDiffViewer
- https://arxiv.org/html/2403.13187v2
- https://arxiv.org/abs/2607.10617
- https://huggingface.co/docs/hub/model-cards
- https://arxiv.org/abs/2508.06811
- https://iclr.cc/virtual/2025/poster/29687
- https://neat-python.readthedocs.io/en/latest/xor_example.html
- https://nn.cs.utexas.edu/downloads/papers/stanley.ec02.pdf
- https://arxiv.org/abs/1905.00414
- https://arxiv.org/abs/2605.14075
- https://arxiv.org/abs/2501.16650
- https://arxiv.org/abs/2502.04030
- https://arxiv.org/abs/2510.20479
- https://arxiv.org/abs/2503.03874
- https://arxiv.org/abs/2403.17887
- https://arxiv.org/abs/2508.21421
- https://arxiv.org/abs/2209.04836
- https://huggingface.co/Qwen/Qwen2.5-0.5B-Instruct
- https://huggingface.co/Qwen/Qwen2.5-Coder-0.5B-Instruct
- https://huggingface.co/Qwen/Qwen2.5-3B-Instruct
- https://huggingface.co/Qwen/Qwen3-0.6B
- https://proceedings.mlr.press/v267/duan25d.html

**Job D (hologram bench)**
- https://www.cise.ufl.edu/research/lok/teaching/dcvef05/papers/wim.htm
- https://www.cs.cmu.edu/~stage3/publications/95/conferences/chi/paper.html
- https://downloads.hci.informatik.uni-wuerzburg.de/Truman2020ab.pdf
- https://graphics.rwth-aachen.de/publication/02252
- https://www.pcgamer.com/gearbox-blog-fov/
- https://news.ncsu.edu/2017/02/tangible-landscape
- https://huggingface.co/microsoft/TRELLIS.2-4B/blob/main/README.md
- https://github.com/IgorAherne/TRELLIS.2-stableprojectorz
- https://huggingface.co/tencent/Hunyuan3D-2/blob/main/LICENSE
- https://huggingface.co/cocktailpeanut/sf3d
- https://arxiv.org/html/2507.06165v1
- https://huggingface.co/nvidia/PartPacker
- https://research.nvidia.com/labs/toronto-ai/partfield-release
- https://arxiv.org/pdf/2504.07943
- https://github.com/kohya-ss/sd-scripts/blob/main/docs/train_SDXL-en.md
- https://vrlatech.com/stable-diffusion-lora-training-hardware-requirements/
- https://godotengine.org/asset-library/asset/edit/21443
- https://extensions.blender.org/add-ons/step-importer/
- https://www.autodesk.com/products/fusion-360/blog/changes-to-fusion-360-for-personal-use/
- https://wiki.freecad.org/ExplodedAssembly_Workbench
- https://www.ifixit.com/Info/Terms_of_Use
- https://deep-geometry.github.io/abc-dataset/
- https://www.onshape.com/en/legal/terms-of-use
- https://github.com/AutodeskAILab/Fusion360GalleryDataset/blob/master/LICENSE.md
- https://www.huggingface.co/datasets/ShapeNet/PartNet-archive/blob/main/README.md
- https://huggingface.co/datasets/allenai/objaverse
- https://huggingface.co/datasets/allenai/objaverse-xl
- https://github.com/DFKI/cghd

**Job E (philosopher)**
- https://dailypapert.com/?p=1737
- https://worrydream.com/LearnableProgramming
- https://www.weforum.org/stories/2021/09/students-who-productively-fail-learn-more/
- https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/07/RBjork_inpress.pdf
- https://www.pbs.org/wgbh/nova/article/how-to-stimulate-curiosity/
- https://blog.acolyer.org/2020/01/08/ironies-of-automation/
- https://www.anthropic.com/research/AI-assistance-coding-skills
- https://knowledge.wharton.upenn.edu/article/without-guardrails-generative-ai-can-harm-education
- https://en.wikipedia.org/wiki/Tools_for_Conviviality
- https://digfir-published.macmillanusa.com/languageofcomp2e/languageofcomp2e_ch7_20.html
- https://aworkinglibrary.com/reading/craftsman
- https://www.ribbonfarm.com/2010/07/26/a-big-little-idea-called-legibility/
- https://transformer-circuits.pub/2022/toy_model/
- https://infed.org/mobi/donald-schon-learning-reflection-change/
- https://en.wikipedia.org/wiki/Goodhart%27s_law
- https://www.fuqua.duke.edu/duke-fuqua-insights/etkin-counting-steps
- https://en.wikipedia.org/wiki/Overjustification_effect
- https://www.onfiction.ca/2017/04/research-bulletin-spoiler-alert-not-all.html?m=1

**Job F (gear and extras)**
- https://massivelyop.com/2025/04/03/vague-patch-notes-whats-so-hopeless-about-horizontal-progression-in-mmos/
- https://www.engadget.com/2012-11-26-guild-wars-2-staff-tackles-the-ascended-gear-controversy-head-on.html
- https://nerdsomnia.com/2026/09/05/power-creep-and-why-numbers-go-big/
- https://hollowknight.wiki/w/Charms
- https://hades.fandom.com/wiki/Mirror_of_Night
- https://www.accelerated-ideas.com/news/spiderman-ps4-how-to-unlock-all-suits.aspx
- https://www.ebsco.com/articles/marketing/becb6ccf-79c6-5afc-8ef3-d88c921d55d1/how-players-make-use-of-cosmetic-items-in-video-games-a-persona-approach
- https://selfdeterminationtheory.org/player-experience-of-needs-satisfaction-pens/
- https://www.gamedeveloper.com/design/why-do-we-really-play-
- https://dotesports.com/overwatch/news/all-new-cosmetic-types-in-overwatch-2-explained
- https://fortnite-archive.fandom.com/wiki/Locker
- https://rocket-league.com/items
- https://warcraft.wiki.gg/wiki/Wardrobe
- https://news.blizzard.com/en-us/article/24247155/dress-for-every-situation-with-the-updated-transmog-system
- https://www.braze.com/resources/articles/beware-red-dot-badging
- https://zeldawiki.wiki/wiki/Armor
- https://metroid.fandom.com/wiki/Scan_Visor
- https://www.destinypedia.com/Collections
- https://uxdesign.cc/designing-for-motivation-with-the-goal-gradient-effect-c873cdf58beb
- https://research.polyu.edu.hk/en/publications/drawing-goals-nearer-using-the-goal-gradient-perspective-to-incre/
- https://www.universityxp.com/research/2024/2/24/daily-quests-or-daily-pests-the-benefits-and-pitfalls-of-engagement-rewards-in-games

*C$0. Nothing downloaded, installed, adopted or built.*
