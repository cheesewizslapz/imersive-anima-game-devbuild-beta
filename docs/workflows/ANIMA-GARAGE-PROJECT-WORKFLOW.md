# Anima Garage — Whole-Project Workflow

This is the production sequence for the whole game. The goal is to understand and preserve the project that already exists, agree on the intended game, and then build it in small playable steps. The detailed Blender-to-Godot handoff is in [Anima Garage Asset Workflow](ANIMA-GARAGE-ASSET-WORKFLOW.md).

## Project records

- **Godot project:** the playable source of truth. Changes are tested here before they are accepted into the main game.
- **Creative Atlas:** the local inventory of files and reusable assets, with source paths and review notes.
- **Project blueprint:** the agreed game direction, current-state map, milestone plan, acceptance checks, and decisions. Update it when a decision changes.
- **Blender sources:** editable originals for assets we create or modify, kept with their needed dependencies.

## 1. Establish the baseline

Review the existing Godot scenes, scripts, project settings, and assets. Record what opens, what currently works, what is incomplete, and what should be preserved. Use the Atlas to find existing models and art before proposing replacements. This is an inventory and understanding pass; it does not silently redesign or replace working parts.

**Gate:** the current project state and known gaps are written down well enough to plan from.

## 2. Agree on the game

Write a short game brief: what the player is trying to do, what they do repeatedly, what makes the game distinct, the intended platform and controls, and what “finished” means for the first release. Separate confirmed decisions from open questions.

**Gate:** the player experience and core gameplay loop are clear enough to choose a first playable goal.

## 3. Set the first playable milestone

Choose the smallest end-to-end version that proves the core loop. List its scenes, interactions, required art and sound, and a few observable pass checks. Put later ideas in a backlog so they do not interrupt the first playable build.

**Gate:** the milestone has a clear scope and pass checks before implementation begins.

## 4. Confirm visual direction before spending effort on art

Review the actual project, any references the user provides, and a concise style brief: setting, mood, shape language, material treatment, color range, and realism level. Only then produce a small set of visual options for review. A generated render is concept exploration until explicitly approved; it is not evidence of what the current garage looks like and must not be treated as a final asset.

**Gate:** the user approves the visual direction before detailed modeling or large batches of generated art.

## 5. Build the playable slice

Implement the milestone in Godot using suitable assets already in the project first. For gaps, follow the asset workflow: define the need, approve the direction, create or adapt in Blender, import into Godot, and test it in context. Keep experiments separate until they pass their checks.

## 6. Test, revise, and accept

Play through the milestone. Check the core loop, scene transitions, controls, visual readability, interactions, performance, and regressions. Fix failures and retest. Record the result and accept the change only when its pass checks succeed.

## 7. Expand by milestone

After the first playable slice is stable, select the next milestone from the backlog. Repeat design, implementation, and testing in small batches. Keep reusable assets in the Atlas and record approved project decisions in the blueprint.

## 8. Prepare a release

Once the planned content is complete, verify a clean build, controls and settings, saved data if used, performance on the target device, and the full start-to-finish player experience. Fix release-blocking issues before calling the game ready.

## Efficient working rules

- Inspect before replacing; reuse suitable project assets.
- Make one clear decision batch at a time and record approvals in the blueprint.
- Generate concept art only after the real setting and style constraints are established; use a small review set before producing more.
- Keep routine searches and cataloging local. Use AI or generated art only when it materially helps a design decision or requested deliverable.
- Do not mark an idea, asset, or feature approved until it has been reviewed at the appropriate stage.

## Current position

Creative Atlas now displays previews for the project's glTF models. That completes part of the inventory work, not the whole-game baseline. The next project step is to map what currently opens and works in Godot, then write the game brief and choose the first playable milestone. The garage appearance and art direction still need to come from the actual project and the user's references; the recent exploratory render is not the target design.
