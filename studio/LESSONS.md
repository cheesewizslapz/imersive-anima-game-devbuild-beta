# Lessons already paid for
Curated from `game/journal/` (Oct 15–18) and the shared project journal. One line each, general wording. Add new ones at the bottom of the right section with the date and source.

## Proof and honesty
- 2026-11-02: A historical Varesh head note describes a 0.31 m hinge distance but cites a multiplication that yields 0.1752 m; a separate proposed ratio yields a different value. The note now warns against using 0.31 m. Do not turn unverified historical coordinates or arithmetic into a settled anatomy target.
- 2026-11-02: A Laplacian face solver can move the nose while leaving a lip marker behind and can drift at supposedly fixed anchors; neither a bound solver nor a closed mesh proves good anatomy. On one rejected Varesh copy, an explicitly mapped 311-pair weld preserved checked body geometry and reopened as one manifold component, but the face remains rejected. Resolve a real multi-view mouth/jaw target before another deformation. See `journal/2026-11-02-codex-varesh-overnight.md`.
- 2026-11-02: Evaluating a Blender object from a scene that does not link it and its modifier target can silently return the bare mesh. Confirm source and modifier dependencies in the active evaluated scene and compare to the known modifier displacement before treating a render as a baseline. See `journal/2026-11-02-codex-varesh-overnight.md`.
- 2026-10-31: Fast background rendering was already available; slow desktop clicking did not fix anatomical construction. Use images returned by background Blender for observation, and require actual shape improvement before calling workflow work asset progress. See `journal/2026-10-31-codex-offscreen-review.md`.
- 2026-10-28: never guess at what you do not know. The grey mannequin was improvised with the Skin modifier and went blobby three times; Tyler: "stop guessing ... research stuff and get references, see what other people do". Research and references come before any build, and a failed attempt means stop and research, not tune blind.
- A failed close-up or failed contact test outranks an optimistic status message.
- Shape keys, clips and successful imports are parts of the work, not proof of finished quality.
- Keep design requirements separate from implementation claims.
- Representative samples are not full coverage; say which one you have.
- Treat researched guides as procedures awaiting proof in our own engine.
- 2026-10-31: a successful brush/mask control test proves input capability only; neither it nor a polished generated concept proves anatomical judgment, a consistent 3D construction reference or a usable creature. See `journal/2026-10-31-codex-varesh-free-workflow.md`.
- 2026-10-31: tutorial titles and descriptions are not instruction learned. The native skull study used working tools but placed an oversized socket in the cranial block and never established the cheek arch or jaw. Require inspected construction stages and reference correspondence before a further attempt; subdivision cannot repair missing anatomical structure. Same journal.

## Testing
- Test the player's complete route, not only isolated ground hits.
- Use the game's real physics rate in timed tests; time simulation tests in ticks, not wall-clock time.
- Compare saved code and assets before blaming interpolation; separate a changed pose from a broken animation loop.
- Require a generator's own completion marker and inspect stderr: Blender can exit successfully after a Python error.
- Use isolated save folders and disabled autosave in tests; never touch player saves.
- Make test runners resolve their root from their own location; a fixed path silently tests a different copy. (2026-10-19, pilot hip/torso)
- A "flaky" test that fails twice in different ways is a bug until proven otherwise; record the blocking state, not just pass/fail. (2026-10-19, pilot ckpt31)
- A safety timeout must live with the code that waits, not only in a loop that tests or pauses can switch off. (2026-10-19, pilot ckpt31)
- Label frame-time numbers by what they measure (GPU timer or frame delta, vsync, resolution, GPU model); a frame delta is not GPU time. (2026-10-19, pilot hip/torso)

## Performance
- Count separate meshes × render passes (depth, colour, each shadow cascade), not just triangles, when hunting GPU cost. (2026-10-19, pilot GPU plan)
- Creating a material inside a per-object helper silently defeats batching; cache materials by variant. (2026-10-19, pilot GPU plan)
- Check the tessellation of code-generated meshes against their on-screen size; procedural grids drift far above need. (2026-10-19, pilot GPU plan)

## Art and look development
- Judge silhouette, branching and surface transitions together; a convincing texture cannot hide a rigid outline.
- Check the whole asset at several scales; a change at one distance can expose hidden defects at another.
- Reduce structural and material discontinuities before adding more detail; more leaves did not fix angular cores.
- Let the texture alpha define a plant's silhouette; one shared pointed mesh made every leaf look like a spear.
- Judge placement, form, material response and motion separately, then together.
- Inspect every reference view before reconstruction and check geometry from several angles before materials hide defects.
- Inspect body alignment in profile, not only from a front three-quarter view.

## World building
- Measure the actual terrain in the live scene before placing large props or setting altitude guarantees; coarse grids miss peaks.
- Plant on the final deformed surface, including secondary ledges, not the starting primitive.
- Validate attachment along the plant's growth direction and exclude other bodies from the check.
- Moving a floating landmass also moves its plants, collision, routes and water; update them together.
- Freeze the owner's approved layout and record derived choices separately.

## Animation and props
- Use the real prop dimensions in both fitting and testing.
- Keep opposing-thumb movement distinct from finger flexion.
- Close a grip by fitting the handle to natural joint proportions; closing each joint until contact stops on the fingertip and makes a claw. (2026-10-19, pilot grip)
- Measure skeleton-modifier results inside the modifier; the engine restores modifier output after the frame. (2026-10-19, pilot grip)
- Let the torso share an overhead wind-up (open, extend, lift the clavicle) rather than raising the arm further; the shoulder mesh stops crushing. (2026-10-19, pilot hip/torso)
- Check reach (arm length + tool grip-to-tip vs shoulder-to-target) before tuning tool angles; a too-far stance forces arm and tool into one straight line. (2026-10-19, pilot ckpt32)

## Process
- Match the camera before and after a repair, or a removal can look like a viewpoint change.
- Keep independent random streams so unrelated geometry does not move accidentally.
- Specify what a simulation must affect before choosing an expensive solver.
- Keep the editable source next to the runtime data.
- Keep failure evidence alongside attractive captures.
- Freeze review cameras and test positions in a file before changing code; tests may regenerate the files they came from. (2026-10-19, pilot grip)
- Small samples lie: one good run is not a trend.
- A contradiction list goes stale fast; check the newest decision record before treating an item as open. (2026-10-19, open-questions memo)
- Read the decision log before proposing work, not only the status page. (2026-10-19, open-questions memo)
- Before working in a shared master folder, list files changed since the last seal; another session may be mid-change under the same checkpoint number. (2026-10-19, pilot hip/torso)
- Ship engine changes from the cloud as anchor-checked patch scripts with dry runs, not edited copies of PC-owned files that sync would overwrite. (2026-10-19, pilot perf patch 1)
- 2026-10-27: For style or look choices, show Tyler pictures first, then ask. Word-only options stall. Give every rule or option a one-line concrete example.
- 2026-10-27: Code can't fix bad weights or a missing animation clip. The pilot spent 32 checkpoints solving gathering arms in code. Make a real clip on a well-weighted rig; use IK only to correct near contact.
- 2026-10-27: Research means opening and reading the real page. Search summaries alone led to shallow research that Tyler noticed.
- 2026-10-28: Very long sessions get slow and sloppy. Hand off at a natural break with a tight start page instead of pushing on.
- Big sync pushes over a slow link time out (HTTP 408). Git's sparse packing re-sends files GitHub already has at other paths (a copied project folder): check the size with `git -c pack.useSparse=false` and push in small commits on top of the remote branch. Temporary unrelated branches do not reduce the main push. (2026-10-28, v5 sync)
- Laptop GPU timings can be bimodal (power or clock states): read every base sample, not only the median, and measure plugged in on a fixed power profile with no other GPU load. (2026-10-28, v5 speed pass)
- Measure from a fixed camera, not the follow camera: the follow camera lands differently each run, so only within-run A/B comparisons are valid. (2026-10-28, v5 speed pass)
- Godot's automatic mesh LOD drops leaf cards first: a global `mesh_lod/lod_change/threshold_pixels` above about 2 turns distant foliage into bare branches. Raise it only with a same-camera look check, and simplify trunks per mesh instead. (2026-10-28, v5 speed pass)
- Count triangles per surface before choosing a LOD fix: "trunk detail" was the wrong premise, because 85% of each canopy tree was leaf cards. A shadow-only stand-in with thinned, scaled cards kept the dappled shade and saved 2-4 ms. Godot's automatic LOD and per-instance materials did not help. (2026-10-28, v5 speed pass)
- Look references are manly heroic only (DBZ, Solo Leveling, Naruto/Boruto adults, JJK, Slime, WoW, Diablo, Avatar, LOTR). Never open or show cute/feminine anime: an old sheet still holding the dropped Star Resonance images was opened on 2026-10-28 and angered Tyler. Check every reference sheet before opening it, and rebuild old ones. (2026-10-28, mannequin round 2)
- Shape changes made with a script: after 2 failed looks, stop and research (anatomy quotes + council) instead of tuning by eye. v1-v3 failed; v4 from the council spec passed its targets. Region pushes driven by a bone's weights make a ledge where that weight ends sharply (obliques on spine_01). (2026-10-28, mannequin round 2)
- Godot UI: `set_anchors_preset(PRESET_FULL_RECT)` on a Control made in code under a CanvasLayer sets anchors but leaves its size 0x0; children anchored to its bottom draw off screen. Use `set_anchors_and_offsets_preset`. This hid the whole opening's dialogue and made the game look dead. (2026-10-29, opening fix)
- A diagnostic test must FAIL when nothing progresses. diag_play printed PASS while its own log showed every press did nothing; read the log, not the PASS line. (2026-10-29, opening fix)
- A UI test must check what is drawn (the node's on-screen rect and visibility), not only the data behind it: hud_smoke and the flow tests passed while the dialogue box was off screen. (2026-10-29, opening fix)
- Every value the game saves needs a save-then-reload test with that value present. The loader assumed flat cooldowns while combat saved them per class; Tyler's first save with a cooldown would not load at all. (2026-10-29, opening fix)
- "Port the old feel" means the whole stack: the camera rig, the speed numbers in the character record, and how animation playback follows speed, not just the movement script. Measure clip strides on the actual rig; the old record's stride numbers were never measured and still slid. (2026-10-29, movement rebuild)
- Feel work (walk, jump, camera): a render that looks "not broken" is not a pass. Tyler judges feel by playing. Before changing feel, give him the old and new side by side, change one thing per round, and stop after one rejected attempt to ask what exactly is wrong. Four same-day attempts each got worse. (2026-10-29)
- 2026-10-30: Scripted primitive modelling (spheres, lofts, Skin) does not reach the detail bar for organic creatures: the Varesh failed twice, as the mannequin did. What gets approved starts from a professional-quality base that we adapt. For organic models, choose the base route first.
- 2026-10-30: Scripted region edits (delete, smooth, clamp) cannot sculpt organic detail on an AI-generated mesh: four passes on the Varesh ears, mane and tail failed. Keep scripts to the researched cleanup (merge, delete loose, normals, voxel remesh of the closed mesh). Removing or reshaping anatomy needs real sculpting or a different source.
- 2026-10-30: Removing anatomy from a sculpt mesh by script: mask the part, use Mask Slice (fill holes), remesh, then a masked Smooth filter. It stays closed and leaves no folds. Deleting, clamping and unmasked smoothing all failed (Varesh passes 1-4).
- 2026-10-30: The sculpt mesh_filter INFLATE strength is huge on a 1 m creature (0.5 pushed the surface about 0.9 m). For a set amount, push the vertices directly by a measured offset with a smooth falloff. And trust headless renders over the MCP look viewport capture, which can be stale.
- 2026-10-30: Reconcile later owner decisions and PC-master identity before calling an item open or complete; automated, visual, human-play and performance evidence are separate (`journal/2026-10-30-codex-studio-audit.md`).
- 2026-10-30: A hidden-window sculpt brush can move a mesh while a background probe fails, but operator success and manifold geometry do not prove the visual shape; protect originals and avoid review renderers that overwrite same-stem source files (`journal/2026-10-30-codex-varesh-sculpt-part2.md`).
