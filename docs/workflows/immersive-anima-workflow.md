# Immersive Anima — Whole-Project Workflow

**Status:** working workflow for review. It organizes how we move from an idea to a tested, saved project result; it does not approve changes to Anima’s frozen Master Design.

## What this workflow is for

Use one repeatable path for the whole Immersive Anima project, whether the next work is design, writing, code, a 2D or 3D model, animation, sound, research, or another deliverable. Keep each step understandable, small enough to review, and saved in a place Tyler can find again. For credit-conscious sessions, work on one useful outcome at a time and reuse project material before creating new material.

“Asset” is intentionally broad here: it can mean anything we create across skills. We will define what a particular asset is, what it needs, and how to catalog it when that item is chosen; we do not need to settle a universal catalog schema first.

## Current decisions and boundaries

- The reviewed **Anima — Master Design v2** keeps the **Citadel** as a 2D PixiJS hub. The decision log (AN-15) and status ledger preserve that direction. A walkable 3D Citadel or moving the main project to Godot is not approved unless Tyler explicitly changes the decision.
- Blender and Godot can be used for a separate learning or experimental prototype without changing the main product plan. Keep its files and language distinct from the Citadel.
- **Echo** is Tyler’s proposed working name for the companion in the current prototype. The reviewed project records did not yet list Echo as canonical. The avatar is unnamed until Tyler chooses a name.
- The garage concept render from the earlier detour is not approved art direction for the actual garage.

## New Builder Mode design thought — details still to explore

Tyler’s current thought is that **everything visible in the game should be movable, editable, and swappable while in Builder Mode**. This is a broad design direction to carry into future planning, not yet a complete feature specification or a claim that the existing game already supports it. We still need to map what “everything” includes, how editing works, what players can save/share, and any sensible boundaries or exceptions. Explore those options with Tyler before implementation.

Another future-facing game idea from Tyler: **anything in the game can break, and effects should behave with real-life physics**. Treat this as an idea to explore later, not a requirement for tonight’s prototype. The exact scope of breakable things and how physically realistic the effects should be remain open.

## The repeatable project loop

### 1. Re-anchor in the project

Before a new work item, check the current Master Design, relevant decisions, status notes, and existing files. Identify the relevant user-facing goal, approved names, references, and constraints. Reuse what already exists. If records disagree or a request appears to change a frozen decision, surface that before building on it.

For each chosen item, pull related existing files from the Creative Atlas and only the concept references Tyler has supplied for that item. Treat the current concept PDFs and generated character images as mostly abstract inspiration: their labels, silhouettes, colors, and features are not automatically canonical or approved. Combine the relevant game assets, project purpose, and Tyler’s own direction into a specific brief for that item; keep references attached to the brief so the design can be traced back to its sources.

### 2. Define the work item with Tyler

Ask a short, specific set of questions about the chosen item before creating it. Cover only the decisions that affect the result: what it is and what it should do; where it belongs in Anima; the intended look or behavior and any reference; required format or destination; what “finished” should mean; and anything it must avoid. For a model, ask the relevant form, proportions, materials, rig/animation needs, and engine use. For another kind of deliverable, tailor the questions to that deliverable.

Use known project information and sensible defaults to avoid asking Tyler to repeat himself. Ask about genuine gaps; propose a clear default when a decision is not essential. Confirm the asset definition and its relationship to the project before detailed work. Do not silently turn a broad request into a smaller deliverable just to save credits.

### 3. Choose the smallest useful milestone

Describe the next result in plain language, including how we will check it. Prefer a complete vertical slice—a small piece that can be seen or tried end to end—over a large batch of disconnected polish. Keep optional ideas in a later list so they do not interrupt the selected milestone.

### 4. Make the work visible as it develops

When practical, build in reviewable stages and show Tyler the current result: a sketch or blockout, a first pass, then refinement. Pause at meaningful approval points, especially before expensive polish or a change in visual direction. If live step-by-step viewing is unavailable or cumbersome, make the deliverable directly and show clear previews and progress snapshots. Do not generate extra alternatives unless requested or needed to resolve an open choice.

### 5. Test the result in its intended context

Check the item where it is meant to be used. For interactive work, test the actual interaction and relevant edge cases. For a model, inspect scale, shape, materials, rigging or animation, and import behavior in the target tool. For a document or visual, review readability, layout, and consistency with approved references. Fix the most visible or blocking issue first.

### 6. Save, version, and make it easy to retrieve

Save editable source files as well as useful exports. Use the project repository and a clearly named branch for project changes when that repository is available; keep the main branch untouched until review. For a standalone Blender deliverable, provide the `.blend` source and a suitable export such as `.glb` when useful, with clear download links and a short import note. Keep a recoverable local copy while work is in progress. Never claim a GitHub upload or backup succeeded until it has been verified.

After the item is built, define its catalog entry with Tyler’s needs in mind. At minimum, record its chosen name, what kind of thing it is, why it exists, current status, source and export locations, related project or dependencies, and any decisions still open. Add richer fields only when they help find, use, or maintain that kind of item.

### 7. Review, record, and choose the next step

Show the result and the checks performed. Tyler decides whether it is accepted, needs a focused revision, or stays experimental. Record approved names, decisions, file locations, test results, and follow-up work in the appropriate project notes. Do not promote an experiment into the main project or rewrite the Master Design without an explicit decision.

## Efficient working rules

- Keep one main outcome in focus per session; use a short checklist and stop when that outcome is reviewable.
- Prefer existing project files, references, and established names over new generation or repeated research.
- Ask targeted questions once, grouped around the next real decision. Carry answers forward.
- Use the lightest suitable tool and model for the current step, but preserve the requested quality and scope.
- Make one strong direction, review it, and refine the biggest issue. Avoid unnecessary variations, repeated scans, and decorative polish before the core works.
- Save source and exports as soon as a useful milestone exists, then verify the files are present and open correctly.
- Keep optional work—such as a prototype environment or extra effects—behind the core milestone.

## Current fun milestone: two-character prototype

This is a small exploratory learning project, not a replacement for the main Anima hub:

**Avatar brief in progress:** the avatar is the detailed first model. Tyler selected a stylized version of himself and an original, playful dimensional-traveler direction, with creative freedom because this is meant to be fun. The signature detail is still open; a modular “Idea Compass” wearable is the current recommendation, not an approved choice. The supplied character sheets and generated images are abstract inspiration; match their relevant cues to the actual item rather than copying a full design. Design visible parts so they can be moved, edited, and swapped in Builder Mode as that broader feature is defined.

1. Confirm the intended relationship and visual direction for the companion (working name **Echo**) and Tyler’s avatar. Ask the specific design questions before modeling; choose which one gets the detailed first-model treatment.
2. Make a compact concept brief and approve it before detailed modeling.
3. Build the detailed model in Blender, preserving the editable source; make the second model to complement it without needlessly doubling the workload.
4. Export copies to a separate Godot test scene. Add a few simple, approved features or effects and test the pair.
5. If the pair is working and time remains, make a small unnamed prototype space. Do not call it the Citadel or main hub.
6. Save the source and exports, review the result, and record what is approved, experimental, or still undecided.

## How this workflow can grow with Anima

Use the same loop for future project areas: story and worldbuilding, UI and 2D art, gameplay, characters and gear, audio, tools, documentation, testing, and release preparation. Each area can add a small checklist when its real requirements become clear; keep the shared loop above as the common path so the project stays coherent without forcing every kind of work into the same asset fields.

## Review boundary

This workflow has been checked against the available Master Design v2, decision log, status ledger, kickoff, and project readme. It preserves the 2D PixiJS Citadel decision and treats the Blender/Godot pair as separate exploration. It does not update or supersede those source documents. Before treating this as the project’s canonical workflow, Tyler should review it and request any changes to fit the vision.

## The build pipeline we actually use (Claude, Oct 11, 2026, from today's world build)

How a request becomes something Tyler can play, as it ran today. It is the repeatable loop above made concrete for the game.

```
Tyler's idea -> plan brief (process, routes, risks, future) -> Tyler's go
  -> contract briefs (shared numbers, skeleton, naming) -> helpers build parts (each in its own folder or game copy)
  -> cloud checks (headless tests, software-render pictures, compare sheets) -> lead reviews and art-directs
  -> merge into the next version -> full test run -> ship to the PC (checked parts) -> GPU check on the laptop
  -> Tyler plays -> feedback -> next loop          (records and the Observatory feed are updated all the way through)
```

1. **Brief first:** before building, Claude gives the process, cheap and expensive routes, safety risks and what it unlocks later. Tyler says go.
2. **Contracts:** one shared brief per job family (for example `VISION.md`, `VISION_NILE.md`, `VISION_CHARACTERS.md`). Every helper uses the same coordinates, skeleton, file layout, tags and budgets, so the parts fit together.
3. **Helpers:** one role card each (goal, limits, done-when, cap, stop rule), written with prompt-craft. Each works only in its own folder or its own copy of the game, keeps `PROGRESS.md` current, delivers an early working version and then improves it. Long jobs run as background sessions, so a chat message can't stop them. Heavy jobs share 3 slots (`heavy.sh`); the work Tyler cares most about gets a priority lane.
4. **Cloud checks:** every part comes with headless tests and pictures in the real toon look. Characters are judged beside their card at the card's own framing, round after round, with the lead listing the biggest differences.
5. **Merge and test:** the lead merges each helper's changes into the next version and runs the full suite (`tests/run_all.sh`); nothing ships with a failing test.
6. **Ship:** `ship.py` packs the version, with its import cache, into numbered parts with SHA-1s. They are copied to `LocalStudio\_staging\<version>`, then `apply2.py` unpacks and verifies every file in short steps that survive a dropped link. Each version gets its own folder and launcher (`Play Immersive Anima v2`); the older version stays as the backup. Never reuse a staged file name.
7. **GPU check:** when Tyler isn't playing, the picture tour runs on the RTX 4060 for frame rates and the real look.
8. **Tyler plays and decides:** approved, revise, or experimental. His words are recorded as decisions.
9. **Records, as we go:** the status ledger history, the next list, the handoff, this journal, and the Observatory feed (helper runs and events).

**Update (Claude, Oct 11, late evening, from the v3 build):**
- **Updates ship as a difference:** `ship.py --base <previous manifest>` packs only new and changed files (v3 was 31 MB, not the whole game).
- On the PC, `apply3.py clone <new folder> --from <previous folder>` copies the previous version first, then `extract` and `verify` run as before. Every file of the new version is checked.
- Parts of 9 MB copy straight across. Larger ones needed the file-card route.
- **Merging helpers' copies:** `merge_copies.py` takes single-helper changes as they are and 3-way merges shared text files. Known clashes follow two rules, applied by a small script:
  - the helper that owns a file wins it;
  - one-line additions from every helper are kept.
- **Character likeness loop:** each round renders front, side and back beside the card. The lead sends numbered, measurable notes (angles, ratios, heights), and the helper reports what changed and what's still off. When rounds stop paying off, switch routes (image-to-3D) rather than polishing further.
