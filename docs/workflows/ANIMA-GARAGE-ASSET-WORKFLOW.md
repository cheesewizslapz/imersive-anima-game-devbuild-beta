# Anima Garage Asset Workflow

This workflow takes an asset from an idea to a tested addition in the game. Creative Atlas is the local inventory and record of what exists; the Godot project remains the playable source of truth.

## 1. Find and identify

- Open Creative Atlas and scan the Anima Garage project folder.
- Search the library before making anything new. Check the asset name, source path, related files, and preview.
- Mark a suitable existing asset **In use** or **Needs review**. If nothing fits, record the new asset request in the project blueprint.
- Keep the original project files in place. Atlas indexes them and stores catalog notes separately in this browser.

## 2. Define the request and approve the direction

Record the intended use, game location, approximate scale, visual style, reference images, required interactions, and any performance or reuse needs. Decide whether the asset is a prop, environment piece, character, gear item, accessory, vehicle part, effect, sound, or another type. Note what files are expected at delivery.

Review the short design direction before detailed modeling. This is the point to settle visible choices and avoid reworking a finished asset.

## 3. Build or adapt in Blender

- Start from an existing source when it is a good fit; otherwise make or adapt the asset in Blender.
- Use clear names for the project, object, materials, and exported files. Keep the editable `.blend` source with its dependencies.
- Set the origin, scale, orientation, mesh detail, and material setup for the asset's intended use in the game.
- Keep texture maps together and use consistent names. Check that the intended textures are connected to the material before export.
- Export a test copy as `.glb` or `.gltf`. Keep any companion `.bin` and image files together with it.

## 4. Import and assemble in Godot

- Put the approved export in the appropriate project folder and let Godot import it.
- Add it to the intended scene. Set its transform and materials, and add collision or interaction behavior only where needed.
- Check that textures, materials, scale, orientation, and any scripted behavior load correctly.
- Keep reusable source assets separate from scene-specific placement so the same model can be used elsewhere.

## 5. Test in context

Test the asset in its actual game location, then in a normal play session. Check appearance at close and normal viewing distances, scale against nearby objects, collision and interaction, texture loading, performance, and whether it causes regressions in the surrounding scene.

If it fails, return to Blender or Godot, revise, and repeat the test. Do not mark it approved while a known issue remains.

## 6. Approve and catalog

- Review the tested result against the approved direction.
- On approval, add or update the asset in the main Godot scene/project.
- In Creative Atlas, record the final source path, related export and texture files, intended use, dependencies, review status, and useful notes. Mark it **Approved** only after the in-game check passes.
- Save a catalog backup after meaningful batches of changes.

## Repeatable handoff record

For each asset, keep these fields together in the blueprint or Atlas notes:

| Field | Record |
|---|---|
| Asset name and type | What it is and its game category |
| Intended use | Where it appears and what it does |
| Source and export paths | Editable Blender source and Godot-ready file |
| Related files | Textures, materials, scripts, scenes, sounds, or references |
| Direction approval | The agreed visual and functional target |
| Test result | Where it was tested and any issues found |
| Final status | Unreviewed, In use, Needs review, Approved, or Archived |

## First walkthrough

Use the existing `bar_chair_round_01` model shown in the current Atlas scan as the first trial. Trace its source and companion files, import a copy into a test Godot scene, compare its appearance and scale in context, and record the result. This validates the handoffs without changing the main garage first.

## Practical limits

Atlas previews `.gltf` and `.glb` geometry locally with basic material colors; the preview is not a full Godot render. Always make the final appearance and behavior decision in Godot. The folder scan stays in the browser and reads the folder selected by the user; a fresh page load requires choosing that folder again.
