---
name: blender-asset
description: Create or change 3D models, materials and generators in Blender 5.2 and export them to Godot as GLB.
---

# Blender asset pipeline
1. Start from a reference board: silhouette, scale (metres), palette, material. Record references used.
2. Prefer a Python generator script for procedural assets; keep the script and the `.blend` as the editable source next to the export.
3. Run Blender headless: `blender -b <file.blend> --python <script.py>`. The script must print a final `DONE` line; check for it and read stderr, because Blender can exit successfully after a Python error.
4. Use separate random seeds/streams per feature so changing one look does not move other geometry.
5. Before export: apply transforms, real-world scale, clean names, check normals, check triangle count against budget.
6. Export GLB to the matching `game/assets/` folder. Keep LOD versions and check the far version is actually used in the live scene.
7. Judge in Godot at far, mid and close distance (lookdev-review). Log outside assets in studio/ASSET-LICENCES.md.
8. For a new asset category, make one golden asset first and take it all the way into Godot (lit, animated, collision) before making more; every later asset copies its settings. Rules: studio/PLAYBOOK.md section 16.
9. New files: origin by type (feet for characters and props, grip point for weapons), names with `SM_`/`SK_`/`A_`/`M_`/`T_`/`WPN_`/`ARM_`/`PRP_`/`ENV_`, one humanoid skeleton and BoneMap, masks for colour tints. Prefer a batch exporter and an import script over per-asset manual steps.
**Research pointer:** Before step 1: for anything held or worn, read the matching card and the axis rule in `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (origin at main grip, +Y up the haft, +Z toward the edge; add marker empties). The axis rule is PROVISIONAL until OPEN-QUESTIONS 20 is answered.
