# MMORPG Asset & Animation Playbook (Blender → Godot 4.6)
Goal: cut down trial and error by setting the rules **before** you build asset #1.

---
## 0. Do these first (they prevent 80% of the pain)
1. **Make a "golden" test asset for each category** (one prop, one weapon, one armor piece, one humanoid, one creature, one building piece). Take each one all the way into Godot: in game, lit, animated, with collision. Write down the exact settings that worked. Every later asset copies that file.
2. **Lock your scale:** 1 Blender unit = 1 m = 1 Godot unit. Scene Units: Metric, Unit Scale 1.0. Put a 1.8 m human reference mesh and a 1 m cube in a template `.blend`.
3. **Lock your axes:** In Blender, -Y is forward. The glTF exporter converts to Godot's +Y up. Your characters should face -Y in Blender so they face +Z (Godot's model "front") or -Z, depending on what your controller expects. Pick one and test it with the golden asset.
4. **Apply transforms** (Ctrl+A → All Transforms) before export. Unapplied scale is the #1 source of broken physics, broken animations and weird normals.
5. **Origin rules:** characters/props at the feet (ground contact). Doors at the hinge. Weapons at the grip point. Modular wall pieces at a grid corner.
6. **Write a naming convention and stick to it:**
   `SM_` static mesh, `SK_` skinned, `A_` animation, `M_` material, `T_` texture (`_D` albedo, `_N` normal, `_ORM` packed), `WPN_`, `ARM_`, `PRP_`, `ENV_`.
   Example: `SK_Human_M_Base`, `A_Human_Sword_Attack01`, `T_Iron_Sword_ORM`.

## 1. Blender → Godot pipeline
**Format:** Use glTF 2.0 `.glb` as the default. Godot can import `.blend` directly, but that needs Blender installed on every machine that opens the project. It works fine for a solo dev. For a team, or to keep builds reproducible, export `.glb`.

**glTF export settings (start here):**
- Include: Selected Objects / Limit to Visible. Custom Properties ON (gives you metadata in Godot).
- Transform: +Y Up ON.
- Mesh: Apply Modifiers ON. UVs, Normals ON. Tangents ON if you use normal maps.
- Armature: Export Deformation Bones Only ON (drops Rigify control bones). Leave "Add Leaf Bones" OFF.
- Animation: Use Actions/NLA tracks. Turn Group by NLA Track ON, or push each Action to the NLA, so every clip exports as a separate named animation. Set Sampling to the scene frame rate. Optimize animation size ON.

**Godot import name suffixes** (put these on object names in Blender):
- `-col` / `-convcol` / `-colonly` / `-convcolonly` → generate collision (trimesh or convex). `-colonly` gives collision only, no visible mesh.
- `-noimp` → not imported (good for reference meshes).
- `-loop` / `-cycle` on animation names → imported as looping.
- `-rigid`, `-navmesh`, `-occ` (occluder) and `-vehicle` also exist.
- Better for many assets: model a simple low-poly collision hull named `MyRock-colonly`.

**Import scripts / Advanced Import:** Use the Advanced Import Settings dialog to save meshes and materials to external files. Use it to set LOD generation and shadow meshes, and to assign a BoneMap. For 16k assets, write an **EditorScenePostImport script** that applies your rules automatically: swap materials to your shared library, set collision layers, add metadata. Also look at `EditorScenePostImportPlugin`. Never fix the same thing by hand twice.

**Batch exporting from Blender:** write a small Python script (bpy) that loops over collections and exports each one to `/export/<category>/<name>.glb` with fixed settings. That turns 16k exports into one click and removes mistakes from the exporter dialog.

## 2. Modeling tips (MMO scale = performance first)
- **Polycount budgets (pick yours, write them down).** Typical stylized/mid-fi MMO numbers: player character 8–20k tris for the full outfit; NPC 5–12k; creature 3–15k; weapon 500–3k; small prop 100–1.5k; building module 500–5k.
- **Many players on screen is the real cost.** In an MMO, 50 players × your character budget is what matters. Draw calls matter more than triangles. Keep characters to 1–3 materials.
- **LODs:** Godot generates mesh LODs automatically on import (enabled by default). Also use visibility ranges (HLOD) on MeshInstance3D for far swaps or impostors.
- **Modular kits:** build environment pieces on a fixed grid (for example 2 m or 4 m). Make a pivot convention and a snapping test scene. Use a **trim sheet** plus tileable textures so hundreds of pieces share 1–3 materials.
- **Bevel + weighted normals** (Weighted Normal modifier, or Auto Smooth/"Smooth by Angle") make low poly look high poly without bakes.
- **Bake vs not bake:** Stylized hand-painted or gradient styles skip high-poly baking entirely. This is a big time saver for a solo dev. Bake only hero assets.
- **Texel density:** pick one (for example 512 px/m for env, 1024 px/m for characters) and check it with the Texel Density Checker add-on. Inconsistent density looks amateur instantly.
- **Mirror + array modifiers** keep things fast. Apply them at export, not before.
- **Kitbash library:** reuse your catalog. Make an Asset Browser library in Blender (mark collections as assets) of bolts, straps, trims and rocks.

## 3. Materials & textures
- Use **one master shader per category** (character, environment, foliage, weapon), with per-item parameters (tint, emission, wear). In Godot, use ShaderMaterial or StandardMaterial3D plus material overrides. Fewer unique shaders means fewer shader-compile stutters.
- **Color-mask tinting:** paint an RGB mask so one iron sword texture gives you bronze, steel, mithril and so on through shader tint. This is huge for crafting tiers: one mesh can cover 5–10 item tiers.
- Pack ORM (Occlusion/Roughness/Metallic) into one texture. Godot's StandardMaterial3D supports ORM.
- Use VRAM compression (default) for 3D textures. Mipmaps ON. Keep power-of-two sizes.
- Atlases or texture arrays for props reduce draw calls.

## 4. Items / equipment pipeline (crafting-heavy games)
- **Weapons:** origin at the grip. Add a `socket`/empty for the trail start/end and VFX points (export empties; they become Node3D). In Godot, attach with **BoneAttachment3D** to a hand bone (`hand_R` plus a dedicated `weapon_R` socket bone that has its own offset).
- **Armor:** model every armor piece on the **same base body, skinned to the same skeleton**. Split the body into regions (head, torso, arms, legs, feet). Each armor piece *replaces* a body region, which avoids clipping and hidden-body z-fighting. In Godot, swap meshes as MeshInstance3D children of the shared Skeleton3D (set `skeleton` path and `skin`).
- **Weight-transfer trick:** use Data Transfer modifier (Vertex Data → Vertex Groups) from the base body to armor for instant skinning. Then fix the trouble spots.
- **Icons:** auto-render inventory icons. Either use a Blender script with a fixed camera, lights and transparent background, or use a Godot SubViewport icon-baker scene that loads each item and saves PNG. Never hand-make thousands of icons.
- **Data separation:** visual (scene/mesh) ≠ item data. Use Godot custom `Resource` (`ItemData.tres`) pointing to the mesh scene, icon, stats and tier tint. Your crafting tables reference IDs, not scenes.

## 5. Rigging
- **Use a game skeleton, not a raw Rigify rig.** Rigify's control/MCH bones and non-hierarchical deform chain cause problems in engines. Options: Mixamo auto-rig (free, quick), Rigodotify (Rigify → game-ready), Auto-Rig Pro (paid, excellent game export + retargeting), or a hand-built deform rig with a separate control rig.
- **One humanoid skeleton for ALL humanoids** (every player race and humanoid NPC), with the same bone names and rest pose. Scale proportions with bone lengths, not object scale.
- **Map to Godot's SkeletonProfileHumanoid via BoneMap** at import. Then animations retarget across models with different proportions. Enable "Rest Fixer" options (Overwrite Axis, Fix Silhouette) as needed.
- Creature families get their own shared skeletons (quadruped, bird, spider and so on). One skeleton plus many meshes gives you wolf/bear/boar variants. Community bone maps exist for canids, equids and felids.
- Keep the bone count reasonable (humanoid ~50–70 with fingers). Max 4 weights per vertex (normalize, limit total = 4).
- Bone roll consistency matters. Use "Recalculate Roll → Global +Z" or match a reference so mirrored poses work.
- Add twist bones on upper arm and thigh if you see candy-wrapper deformation.

## 6. Animation
**Workflow:**
- Block poses with stepped keys first (key poses → breakdowns), then switch to Bezier. Do this before polishing anything.
- Use **one Action per clip**, with a clear naming scheme (`Idle`, `Walk_F`, `Run_F`, `Attack_1H_01`...). Fake user ON so Actions don't get deleted.
- Animate on a **control rig**, bake to the deform skeleton on export (Auto-Rig Pro / Rigodotify / "Bake Action" with Visual Keying).
- Use 30 fps. Make loops seamless: copy the first frame to the last, and use the Cycles F-curve modifier while working.
- **Root motion:** decide early. For an MMO, **in-place animations plus server-driven movement** are usually better, because the server is authoritative over position. Use root motion only for special moves, and sync distance values to the server. Godot supports root motion through AnimationTree `root_motion_track`.

**Minimum MMO animation set per humanoid (shared by all races via retarget):**
Idle, idle-combat, walk/run in 8 directions or blendspace (F, B, L, R + diagonals), sprint, jump start/loop/land, swim idle/move, mount sit, hit react (front/back), stun, knockdown/getup, death, cast start/loop/release, channel loop, per-weapon-type attack chain (1H, 2H, bow, staff, dual, unarmed) × 2–4, block, dodge/roll, emotes, gather (mine, chop, harvest, fish), craft (hammer, cook, alchemy), sit, interact/pickup.
→ Crafting/gathering animations are the ones people forget. Your material/crafting plan should map 1:1 to an animation list.

**Speedups:**
- Mixamo, plus free retarget-ready libraries (Godot4-OpenAnimationLibraries, Quaternius Universal Animation Library). Use them as placeholders, or as bases to edit in Blender.
- Mocap cleanup (Rokoko, Move.ai, phone mocap tools) → retarget in Blender (Auto-Rig Pro remap, Rokoko plugin, or "Expy Kit").
- AI tools like Cascadeur (physics-assisted posing, autopose) are very strong for combat animation by a solo dev.
- **Upper/lower body split:** use AnimationTree with Blend2 filters, so attacks/casts play on the upper body while the legs run. That cuts the clip count a lot.
- **Additive animations** for breathing, hit flinches and aim offsets.

**Godot side:**
- AnimationTree + AnimationNodeStateMachine for locomotion/combat states. BlendSpace2D for directional movement. OneShot nodes for attacks/emotes. TimeSeek/Scale for attack-speed stats.
- Use **AnimationLibrary** resources (`.res`) shared across characters. Retargeted libraries mean one set of animations for all races.
- Call-method tracks or animation markers fire events (hit frame, footstep sound, VFX spawn). Don't hardcode timings.
- Godot 4.6 brings back IK (IKModifier3D: TwoBoneIK, FABRIK, CCDIK). Use it for foot placement on terrain and look-at. Keep it client-side only, and turn it off for distant characters.
- Network: send *state* (anim state id, direction, speed) rather than bone data. Clients drive their own AnimationTrees.
- Performance: lower the AnimationTree update rate or disable it for far players (`AnimationMixer.callback_mode_process`/manual advance). Use VisibleOnScreenNotifier3D to pause off-screen animation.

## 7. Environments & levels
- Use a terrain plugin (Terrain3D is the go-to for Godot 4) for big zones. Scatter foliage with MultiMeshInstance3D (Terrain3D has instancing; others are Spatial Gardener, ProtonScatter).
- Use the GridMap or modular-scene workflow for dungeons/towns.
- Bake occluders (OccluderInstance3D) for cities. Set visibility ranges on everything.
- Plan zones as separate scenes that stream in or out. Keep collision shapes simple (boxes/capsules/convex) — trimesh only for static ground.

## 8. Asset catalog (16k) strategy
1. **Triage:** tag each asset as `ready`, `needs-fix` (scale/pivot/material), `needs-rig` or `reference-only`. A Python script can check scale, triangle count, material count, UVs and applied transforms in bulk and print a CSV.
2. **Normalize materials:** remap catalog materials to your master shaders through the post-import script. Mixed-source assets with mismatched styles are the biggest visual-coherence risk. A shared palette/LUT and the same shader unify them.
3. **Retarget everything humanoid to your one skeleton.** Discard rigs that don't match, or remap them with BoneMap.
4. Use the catalog as **kitbash parts and blockout placeholders**. Ship the game with placeholders in place and replace by priority (what the player sees most first).

## 9. Common pitfalls
- Unapplied scale/rotation → physics, animation and LOD bugs.
- Negative scale (mirroring by scale -1) → flipped normals/backfaces.
- Exporting control bones → skeleton bloat, broken retarget.
- Animation clips merged into one track (NLA not set up) → only one animation imports.
- Different rest poses across characters → animations "fracture" without BoneMap/retargeting.
- Too many unique materials → draw-call death in crowded towns.
- Hand-editing imported scenes → changes lost on reimport. Use inherited scenes or post-import scripts.
- Building 200 assets before testing one in game.
- Polishing animation before the combat timings are finalized. Block everything first, test the game feel, then polish.
- Jolt is the default physics in 4.6, so test collision with it from the start.

## 10. Recommended tools
Blender: Auto-Rig Pro, Texel Density Checker, Hard Ops/Boxcutter (optional), UVPackmaster, Simple Bake/built-in bake, Godot export batch script.
Animation: Cascadeur, Mixamo, Rokoko, Quaternius & OpenAnimationLibraries.
Texturing: Substance Painter / ArmorPaint (open source, Godot-friendly) / Material Maker (made in Godot), Blender texture paint for stylized work.
Godot: Terrain3D, ProtonScatter, Spatial Gardener, custom icon baker, EditorScenePostImport scripts.
