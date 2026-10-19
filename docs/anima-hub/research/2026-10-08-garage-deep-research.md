# Garage Deep Research, v1 (Oct 8, 2026)

**Written by Claude for Tyler.** Council: moderator (Claude) + Blender, Godot, Pipeline/tech-art, Art direction, AI generation and Game/interaction specialists + a verifier who re-checked the facts that matter against original sources. All prices are shown in C$ (converted at the Bank of Canada rate for Oct 7, 2026: US$1 = C$1.43, EUR 1 = C$1.60; rounded, re-check before paying).
Nothing was downloaded, installed, signed up for or bought. No web page tried to give any agent instructions. Anything marked **PROPOSAL** is a suggestion; the design doc, build plan and decision log were not touched.

How to read the labels: **[verified]** = checked against an original source by the verifier or a specialist. **[source]** = one specialist read it, verifier did not re-check. **[judgement]** = pro practice or our reasoning, no source. **[estimate]** = a starting number to be tuned by measuring. **not verified** = could not be confirmed.

---

## 1. Bottom line: the 10 most important things

1. **Blender 5.2 LTS + Godot 4.7.2 is a sound base.** Both exist and are current. Blender 5.2 LTS came out July 14, 2026 and gets fixes until July 2028; 5.2.2 came out Sept 15, 2026. Godot 4.7 came out June 18, 2026; 4.7.2 (57 fixes) on Aug 18, 2026. [verified] Both are free (Blender GPL, Godot MIT) and everything Tyler makes is his.
2. **GLB is the right hand-off, not direct .blend import.** Direct .blend import needs Blender installed on every machine and just runs the glTF exporter anyway. [source]
3. **Glass will not arrive as glass.** Blender writes glass settings into the GLB, but Godot's glTF importer has no support for transmission, volume or IOR (same list on 4.7 stable and master). [verified] So glass must be a **named material kind** in the recipe ("glass_clear") that a small Godot script swaps for a Godot glass material. This is the single biggest finding, and it affects the room's most important look.
4. **Bake before export.** Only the Principled BSDF material and image textures reliably reach the GLB. Procedural node materials, toon tricks and material animation do not. The "hand-painted + gritty" look has to live in baked textures. [source]
5. **Use the Forward+ renderer.** Wet-floor reflections (SSR), volumetric steam, SDFGI and VoxelGI are Forward+ only; decals are missing in Compatibility. [verified] The RTX 4060 can run it, but whether it holds 30+ fps with reflections, steam and glass together is **not verified**; that is the first thing to measure.
6. **Day/night is the riskiest Godot idea.** A live sun plus swapped baked lighting looks feasible (up to 8 LightmapGI nodes render at once, and the light data is a settable property), but nobody documents swapping it at runtime. [verified partly] Test it in Phase 0 before building around it.
7. **Capsules are cheap if only one runs live.** A SubViewport with update mode Never/Once is a still picture; Always only for the capsule being looked at. [source] This matches your rule.
8. **Web and phone are a different, lighter product.** Godot 4 web export is Compatibility-only (no SSR, volumetric fog or decals) and cannot use C#. [verified] Use GDScript, keep the room as data (JSON recipe) so a light version is cheap later.
9. **Safety: AI tools are the biggest risk, not the 3D tools.** Exposed ComfyUI installs are being hunted by a cryptomining botnet through custom nodes (April 2026 report) [verified]; the blender-mcp "run Python" bridge has a public, unpatched code-injection flaw (CVE-2026-10688) [verified]. Rule: local-only, reviewed nodes only, safetensors files only, no live AI bridges.
10. **AI makes pictures and reference, Blender makes the real pieces.** Local image models fit the laptop (Z-Image Turbo, Apache-2.0). Local image-to-3D does not (TRELLIS.2 needs 24 GB; Hunyuan3D 2.1 needs 10-29 GB and excludes the EU/UK/South Korea). Cloud 3D tools cost about C$29/month and the free tiers are attribution-only or non-commercial: fine for reference, not for shipping.

---

## 2. Pro sheets

### 2a. Blender pro sheet (one page)

```
BLENDER 5.2.2 LTS   (free, GPL, you own what you make)
 ┌──────────────┬──────────────────────────────────────────────┐
 │ Renderers    │ EEVEE = fast, look-dev.  Cycles = slow,      │
 │              │ accurate; use it to BAKE light/AO.           │
 │ Your laptop  │ 8 GB VRAM / 16 GB RAM is below the 8/32 GB   │
 │              │ "recommended": build pieces one at a time.   │
 │ Scripts      │ blender -b file.blend --python script.py     │
 │              │ bpy.ops.export_scene.gltf(filepath='x.glb')  │
 │              │ 5.0 broke parts of the Python API: PIN the   │
 │              │ version in every script, retest on upgrade.  │
 │ Materials    │ Principled BSDF + image textures only.       │
 │              │ Roughness = green channel, metal = blue.     │
 │ Bake         │ procedural -> images (colour, rough, normal, │
 │              │ AO). Trim sheet = 1 shared strip texture.    │
 │ Geo Nodes    │ great for shelves, jar rows, clutter, scatter│
 │              │ APPLY to real mesh before export (instancing │
 │              │ export is experimental). Watch poly counts.  │
 │ Look         │ hand-painted colour baked into textures +    │
 │              │ real roughness/wear. Toon (Shader to RGB)    │
 │              │ only renders in Blender; won't reach Godot.  │
 │ Export       │ +Y Up on, apply transforms, triangulate,     │
 │              │ backface culling on closed shapes, tick      │
 │              │ "Include Custom Properties" (-> extras).     │
 │              │ 1 Blender unit = 1 metre.                    │
 │ Compression  │ 5.2 can export meshopt as well as Draco, but │
 │              │ Godot reads neither -> keep masters raw.     │
 │ Rigging      │ Rigify (built in) later, for the avatar.     │
 │ Add-ons      │ extensions.blender.org (GPL-only). Prefer it.│
 └──────────────┴──────────────────────────────────────────────┘
Does NOT survive export: procedural nodes, non-Principled shaders,
material/light animation, curves (unless converted), UDIM tiles.
Glass: exported, but Godot ignores it -> swap in Godot.
```
Sources: blender.org LTS and 5.2 release pages, Blender manual glTF page, Blender 5.2 pipeline/IO release notes [verified]; Godot export checklist guide (third party) [source].

### 2b. Godot pro sheet (one page)

```
GODOT 4.7.2   (free, MIT)           renderer: FORWARD+
 ┌──────────────┬──────────────────────────────────────────────┐
 │ Forward+ only│ SSR (wet floor), volumetric fog (steam),     │
 │              │ SDFGI, VoxelGI.  Decals: not in Compat.      │
 │ GI choices   │ LightmapGI = baked, cheap, static props only │
 │              │ SDFGI = no baking, costs GPU every frame     │
 │              │ VoxelGI = real-time, can leak through walls  │
 │ Day/night    │ live sun + swapped baked sets (TEST FIRST)   │
 │ Import       │ GLB (not .blend). Name suffixes in Blender:  │
 │              │ -col -convcol -colonly -occ -loop -vcol      │
 │              │ -alpha (Godot-only: also store in recipe)    │
 │ Extras       │ custom property -> glTF extras -> node meta  │
 │ Recipe       │ JSON -> read with FileAccess -> instance the │
 │              │ imported scenes. Runtime GLB load exists     │
 │              │ (GLTFDocument) but is meant for user content │
 │ Glass        │ shader reads screen (hint_screen_texture):   │
 │              │ glass can't refract other glass; no order-   │
 │              │ independent transparency -> few layers       │
 │ Effects      │ GPUParticles3D, FogVolume, billboard puffs   │
 │ Capsules     │ SubViewport: Never/Once = still, Always=live │
 │ Speed        │ auto LOD on import, automatic instancing,    │
 │              │ MultiMesh for repeats, occlusion culling     │
 │              │ (may help little in one open room)           │
 │ Build mode   │ UndoRedo class built in; gizmos/snap = ours  │
 │ Worlds       │ FastNoiseLite built in (seed -> terrain)     │
 │ Language     │ GDScript (C# can't export to web)            │
 │ Headless     │ proves import/parse/scene-build; NOT looks   │
 │              │ or fps                                       │
 │ Export       │ Windows = full look. Web = Compatibility.    │
 └──────────────┴──────────────────────────────────────────────┘
```
Note: Godot docs were read from the "master" branch; renderer claims should be re-confirmed against 4.7 stable pages [verified for the importer list on 4.7-stable; renderer table from master].

---

## 3. Recommended pipeline (Blender → Godot → studio)

```
 Claude (cloud)  writes "piece factory" scripts  (plain text, versioned,
       │         seeded: same inputs -> same piece; Blender version pinned)
       ▼
 Blender 5.2.x, background mode (no window)
       ├── parts/<piece>.blend   source of truth
       ├── parts/<piece>.glb     triangulated, +Y up, catalogue id in extras
       │                         and in the name:  piece__cat-0042
       └── parts/<piece>.json    catalogue_id, version, material_kind, size, tags
       ▼
 rooms/<room>.json   the RECIPE:  schema_version, units "m", up "Y",
       │             props[ id, catalogue_id, glb, transform, material_kind
       │             ("glass_clear"...), collision ("convex"...), state, lights ]
       ▼
 Godot 4.7.2 project (Forward+)
       │   loader script: read JSON -> instance pieces -> swap glass
       │   materials -> place lights -> wire up idle/active/problem states
       ├── cloud tests: headless import, script parse, scene build,
       │   Blender CPU stills (shapes/layout only)
       ▼
 zip + SHA256 list  ──►  Tyler's Windows laptop  ──►  the studio on screen
                         laptop-only tests: fps counter, Profiler, VRAM,
                         how the glass and light really look
 (later, same JSON + GLBs ──► light web view, or Unreal via a small loader)
```
Why this shape: Blender stays the source of truth, the recipe is yours and engine-neutral, and the only Godot-specific work (glass swap, collision suffixes) is small and written down. Cloud tests prove the project builds; only the laptop can prove it looks right and runs fast.

---

## 4. Branch-out findings by area

Prices: USD converted at 1.43. "Lock-in" = how hard to undo later.

### 4.1 Design: storytelling, readability, kits, mood
- **What/why.** Each zone tells what happened there with traces (half-built arm, coffee ring). One focal point per zone; everything else quieter. Check readability in **greyscale, then thumbnail size**; two independent sources agree [source: 80.lv Sky article; bugnet.io]. Spend light and detail on hero props and focal paths, simplify the rest; this also protects frame rate.
- **Kits.** A kit = a small set of reusable parts (wall, shelf, pipe, crate, bracket); a trim sheet = one texture of reusable strips (metal edge, paint band, rivets). Rough working size: 40-70 kit pieces + 15-25 hero props [estimate, unsourced].
- **Day/night.** Same meshes and silhouettes; only lighting, a wear/grime blend, fog and colour temperature change. [judgement]
- **Cheap vs expensive.** Cheap (C$0): CC0 libraries + your own trim sheet + greyscale test after every change. Expensive: paid hand-painting/trim-sheet courses (a 45-hour hand-painting bundle exists on Superhive; price not verified). Nothing shows the paid route is needed.
- **Best-performing vs best-value.** Same: one kit, one trim sheet, hero props only where it matters.
- **Future check.** Prepare now (cost: an afternoon, C$0): one kit + one trim sheet lets a second room reuse everything. Lock-in low; plain meshes and textures move to Unreal. Don't over-modularise: too-uniform kits look samey; fix with hero props, decals, colour variation.
- **Risks.** Performance: many transparent objects. IP: no silhouettes, logos, interfaces or portal looks from existing shows/films/games.
- **Style bible draft** (PROPOSAL, §5): 12 rules, see Appendix A.
- **Sources.** 80.lv Sky article; bugnet.io readability article; GDC Vault talk "Environment Design as Visual Storytelling" (probably members-only).

### 4.2 3D models: AI-to-3D, scans, free libraries
- **Free CC0 libraries [verified except ambientCG]:** Poly Haven (CC0, no credit; site logos/example renders/user renders are NOT CC0; no scraping), Quaternius (CC0; custom Patreon packs unclear, check per pack), Kenney (CC0; logo reserved). ambientCG is said to be CC0 [source], page not readable by the verifier: **not verified**. OpenGameArt is a **mixed** bag (CC0, CC-BY, CC-BY-SA, GPL): attribution or share-alike traps; check each item. Megascans via Fab: terms unverified.
- **AI image/text-to-3D, local.** TRELLIS.2: MIT, needs a 24 GB NVIDIA GPU, Linux-tested, so it will not run on 8 GB. [verified] Hunyuan3D 2.1: about 10 GB shape, 21 GB texture, 29 GB both [verified]; licence excludes the EU, UK and South Korea (Canada is fine), no use of outputs to train other AI, over 1M monthly users needs a licence. [verified]
- **Cloud.** Meshy: about 20 credits per model; free plan outputs are CC BY 4.0 (credit required) [verified]; Pro price not verified. Tripo: free = public + non-commercial [verified]; Pro "US$20/month" (about C$29) looks like the annual-billing rate, monthly price not verified.
- **Quality verdict [judgement from vendor/blog sources].** Outputs need retopology (cleaning the mesh) and UV fixes. Good for reference, silhouette and background clutter. Hero props: build in Blender by script, AI model as silhouette reference.
- **Scans/splats.** A splat is a captured real scene, not original garage art, and poorly suited to a built stylised room. Godot has no built-in support. Not worth preparing; reserve a `kind: "splat"` field and nothing more. Photogrammetry of your own real objects is the safest "original" route (free phone apps exist, e.g. Scaniverse).
- **Cheap vs expensive.** C$0: CC0 libraries + Blender scripts. About C$29/month: one cloud 3D plan, only if a kitbash plan exists.
- **Future check.** The field changes every few months; keep concept images and prompts as the durable asset, not a pipeline around one tool.
- **Risks.** Licence drift on free tiers; cloud services receive your images; IP.

### 4.3 Picture generating
- **Local models that fit.** Z-Image Turbo: Apache-2.0, 6B parameters, 8 steps; FP8 file about 6 GB; one blog claims 15-20 s per 1024 px image on an RTX 4060 (unmeasured, treat as **not verified**). FLUX.2 klein-4B: Apache-2.0, about 13 GB so needs offloading/quantised builds on 8 GB (**not verified**); takes multiple reference images, the simplest style-consistency tool. FLUX.2 klein-9B and FLUX.2 dev are **non-commercial** weights. [verified]
- **ComfyUI** (node-based picture tool): GPL-3.0; Manager add-on is off unless you pass `--enable-manager`. [verified] Dropping a generated PNG back in restores the whole workflow including the seed. Same prompt + seed + settings + software = same image (the 4-bit variant is not seed-repeatable; use FP8).
- **Consistency.** Seeds + reference images first; LoRA (a small file that locks in a style) training numbers for 8 GB were **not verified**; do not train one until the style bible is frozen.
- **Textures.** Material Maker (free, open source, procedural, tileable, exports PBR) for final seamless textures; AI for colour reference. Cloud texture tools run roughly C$14-C$86/month (Scenario from US$15, Layer from US$10, Substance 3D Collection US$59.99 = about C$86) [source, vendor-ish].
- **Cheap vs expensive.** C$0 local vs monthly subscriptions. Cloud picture price per image: not verified.
- **Best-performing vs best-value.** Z-Image FP8 is the best value; quality ranking not tested.
- **Future check.** Low lock-in (prompts, seeds, workflow PNGs are portable). Preparing now = a written style brief (C$0).
- **Risks.** Safety is §4.4 below; commercial-use terms differ per model (table in §6); never copy a known character or look.

### 4.4 AI safety rules (applies to all local AI tools)
- ComfyUI botnet (April 2026): a scanner finds exposed instances, runs code through custom nodes, and installs a vulnerable node through Manager if needed; payload was cryptomining plus a proxy botnet. More than 1,000 exposed instances counted (exposure, not confirmed infections). [verified]
- blender-mcp: CVE-2026-10688, code injection in `execute_blender_code`, public exploit, no fix, maintainer silent; NIST had no score, VulDB rated it Medium (CVSS 3.1: 5.5) / Low (CVSS 4.0: 2.0). A second record (CVE-2026-10661) is reported by SentinelOne only; the NVD page could not be read. [verified partly] godot-mcp's `run_project` runs project code. [source]
- **Rules (PROPOSAL):** never `--listen 0.0.0.0` or port-forward ComfyUI; no ComfyUI-Manager; no custom node that runs shell/Python without a review; safetensors or GGUF model files only (general knowledge: pickle files such as .ckpt can run code when loaded; not source-verified); no "all-in-one installer" repos; look-alike sites (e.g. fake "kokoro" sites) are a scam risk; no blender-mcp/godot-mcp.

### 4.5 Video and animation
- Local video on 8 GB: only short low-resolution clips (Wan 2.2 5B, Apache-2.0, via GGUF with offloading; later Wan versions are closed). LTX-2.3 has no 8 GB route. [source] Not useful for the studio; use free cloud tiers for mood clips if at all. Cinematics inside Blender/Godot (camera moves + EEVEE stills/clips) cost C$0 and match the original look. Defer.
- Voice: Kokoro-82M (Apache-2.0). Sound effects: Stable Audio Open 1.0 (Stability Community Licence, login needed; commercial terms not read). [source]
- Avatar animation: Mixamo is free with an Adobe ID and royalty-free per Adobe's help page; the "no raw redistribution / no ML training" rules come from a 2022 community post: **not verified as current**. [verified partly] Quaternius and Kenney animations are CC0.

### 4.6 Video games: interaction, worlds, audio, avatar, friends
- **Interaction.** Three props states only: *idle* (no glow), *active* (glow while a real event happens), *problem* (shape/icon plus words, never colour alone). One gesture set everywhere: hover = label + one line of real status, click = open the real thing, hold = settings. Labels only for the prop in focus. One shared prop script. Add "reduce motion" and text-size switches now (cheap now, costly to retrofit). [judgement; Godot 4.5 added experimental screen-reader support for UI Controls]
- **Build mode.** Godot's `UndoRedo` class gives undo/redo (merge drags, step limit, "unsaved changes" counter). Gizmos, snapping, ghost preview are ours (small). Editor gizmos don't exist at runtime. Save format: JSON with prop *id* (not model path), position, rotation, **locked flag**, and a version number. Not yet: multi-select, copy/paste, terrain editing. [UndoRedo verified exists; rest judgement]
- **Capsule worlds.** `FastNoiseLite` is built in: seed + noise settings + list of placed items = a recipe of a few kilobytes that rebuilds identically anywhere. Hybrid: store the recipe, cache a snapshot. Terrain3D (MIT) is an optional add-on, but supports Godot 4.4-4.6 officially, **not 4.7** [verified]; keep the recipe independent of any terrain tool.
- **Audio.** Kenney = CC0. Freesound mixes CC0, CC-BY and CC-BY-NC (non-commercial). Keep a credits sheet: file, author, licence, URL. Web audio needs a click first. Day/night ambience = cross-fade two loops [judgement].
- **Avatar.** godot-vrm (MIT code, v2.1.0, "Godot 4.0 or newer", 4.7 not explicitly tested) [verified]. Prepare now only: clean humanoid bone names and a T-pose GLB. Not worth a character pipeline before the room works.
- **Friends visiting.** Should wait. Multiplayer means treating all client input as untrusted, hosting, and UDP port forwarding; the web build is Compatibility-only. Prepare now by keeping the room data (recipe) separate from the engine room (jobs, keys), so a guest view only ever reads a copy. A read-only showroom is far safer than a live link. [source + judgement]
- **Cost.** All C$0 (GDScript, built-in classes).

### 4.7 Lighting, effects, clutter (Godot side)
- **Wet floor:** SSR (half-size by default; cost rises with max steps; reflects only opaque, on-screen things) + reflection probes + puddle decals (set Albedo Mix to 0). **Steam:** FogVolume for local mist, billboard quads for cheap puffs; volume size and depth are the cost. **Hologram/toon outline:** custom shaders, free, no official recipe found. [source]
- **Cheap vs expensive.** Cheap: baked light for props that never move, fake light shafts (flat additive cone), billboard steam. Expensive: SDFGI + many shadow-casting lights + SSR + volumetric fog together. Cost on the RTX 4060: **not verified**; measure the worst frame (night, steam on, glass roof).
- **Best-performing vs best-value.** Differ: baked sets perform best; SDFGI is best value while you are still moving props (no bakes).
- **Clutter that stays fast:** instance repeats, MultiMesh for bolts/stools/chains (split by area, it is culled all-or-nothing), few transparent layers, decals for dirt and wear instead of extra models.
- **Future check.** Lighting settings live in Godot, not in the GLB, so lock-in to the pipeline is low; Unreal would be relit anyway. Keep wet floor, steam and decals as swappable **quality tiers**; cheap now, painful later.
- **Risk.** Baked light goes stale whenever a baked prop is moved in build mode; bake only props that never move, use probes for movable ones.

### 4.8 Budgets and measuring
- No official triangle/draw-call/VRAM numbers exist in the docs. Starting targets, **[estimate]**: under 1.5 million triangles on screen, under 1,000 draw calls, under 40 unique materials per room, about 2 GB of the 8 GB VRAM for textures (so local AI can still run), one texel density across the room (e.g. 512 px per metre; 2K maps for hero pieces only). Godot recompresses textures to a GPU format (about 4-6× less VRAM), so KTX2 inside the GLB gains little for Godot.
- Measure with an on-screen frame-time counter, Godot's Profiler/Monitors, and `--print-fps`. Tyler pastes a screenshot from the laptop. Does 30+ fps hold? **not verified**: plausible, unproven.

### 4.9 Delivery and testing
- **Zip kit:** `kit/parts/`, `kit/recipes/`, `kit/godot_project/`, `kit/tools/` (scripts), `MANIFEST.sha256`, `README_FIRST.txt`. Plain git for scripts/JSON/docs; generated GLBs rebuilt from scripts; dated zip backups on your drive plus one cloud copy. Git LFS: GitHub Free gives 10 GiB storage + 10 GiB bandwidth [verified]; only needed if binaries outgrow a few GiB.
- **Test ladder:** Blender CPU stills (shapes/layout) → Godot headless (project builds, scripts parse, recipe loads) → laptop-only (fps, VRAM, glass, light). Test tools: GUT 9.7.1 (targets 4.7.x) and GdUnit4 6.2.2 (lists 4.7, 4.7.1; 4.7.2 not listed individually). Both MIT. [verified]
- **Scripting with AI help.** The weakness is version drift: models were trained mostly on Blender 2.8-4.x and 5.x renamed/removed things. Fix: state the version, one prop per script, assert counts after each step, print a summary so empty runs are visible, run it and read the real error. [source, vendor-biased]

### 4.10 Learning (free first, ranked)
1. **Blender:** Blender Guru "Blender 5.0 Beginner Donut" (price not verified). Your current Envato "Blender for Beginners" (Jonathan Lam, Feb 2025, about 3 h 44 m, no Blender version named) is fine for the basics (interface, objects, materials, lighting, EEVEE vs Cycles, low-poly); it does not teach game export, baking or Python, and menus may differ in 5.x. Then Grant Abbitt, Ryan King Art (game art). Blender Studio is **paid** (EUR 11.50/month = about C$18, verified); which lessons are free: not verified.
2. **Godot:** official docs "Getting Started" → "Your first 3D game" (Squash the Creeps), then GDQuest free beginner path (code MIT, assets CC-BY 4.0; also pay-what-you-want "Learn GDScript from Zero"). Check that any tutorial says Godot 4.x.
3. **Art direction:** 80.lv Sky article, bugnet.io readability article (both free).
4. **AI picture tools:** ComfyUI's official beginner series (free).
5. **Designing the Genius Ladder:** see §5 (recall-based).
Free learning for environment design is thin; paid Udemy/ArtStation courses showed up but no evidence they beat the free items.

### 4.11 Licences (what it means for Tyler)
Blender is GPL: what you make is yours, including selling; published Python scripts that use Blender's API fall under GPL if you publish them, private ones are not affected (reading of the page; confirm if publishing). "Blender" name usable, logo restricted. Godot is MIT: you own your game; if you ship the engine include its licence text. Risk sits in downloaded content (textures, models, sounds, add-ons), not in the tools: keep a licence column for every asset from day one.

### 4.12 Anything else a pro would say is missing
- **Original portal-ring idea** (ours, unsourced): a geared stone ring with engraved dial segments; states dormant (dark stone) → warming (amber inlay lines) → spinning (gears turn) → live (green appears only here, as a still lens or heat shimmer, not a swirl). Avoid swirl-and-drip green looks (resemble known portal styles). A legal check was not done.
- **Evidence for the Genius Ladder.** A gamification meta-analysis found learning outcomes the most robust effect (g = .49; .42 in strict studies); motivation and behaviour effects were weaker. Recall practice (testing yourself from memory) has the strongest support. [source; primary papers not re-read]
- **Hardware watch.** 16 GB RAM is shared with local AI: close the AI model when profiling or running big Blender scenes.

---

## 5. Proposed changes to the build plan (all PROPOSAL, none adopted)

| # | PROPOSAL | Reason |
|---|---|---|
| 1 | Add `material_kind` (e.g. "glass_clear") to the recipe and a Godot loader step that swaps in a Godot glass material | Godot's importer ignores glass settings [verified] |
| 2 | Add two one-day proofs to Phase 0: (a) one glass GLB imported into Godot 4.7.2, (b) day/night by swapping baked lighting at runtime | Both are untested and the whole look depends on them |
| 3 | Add an on-screen frame-time counter and have Tyler read fps on the laptop with glass + steam + wet floor on | The 30+ fps claim is unproven |
| 4 | State "Forward+ with swappable quality tiers" for wet floor, steam, decals | Web/phone builds lose these features |
| 5 | Use GLB only, not direct .blend import | Fragile, needs Blender on every machine |
| 6 | Carry the Catalogue id as a Blender custom property and in the object name (`piece__cat-0042`) | Survives any exporter; needs the "Include Custom Properties" box ticked |
| 7 | Do not install blender-mcp or godot-mcp | Unpatched code-execution flaw; no gain because builds happen in the cloud |
| 8 | Adopt the 12-rule style bible (Appendix A) as a draft | Costs C$0, prevents re-doing looks later |
| 9 | Adopt the budget numbers in §4.8 as starting targets only | Marked estimates; change after the first laptop measurement |
| 10 | Add the prop script with idle/active/problem states, plus reduce-motion and text-size switches | Cheap now, expensive to retrofit; supports the honest-visuals rule |
| 11 | Treat AI-to-3D outputs as reference/background only; hero props are scripted in Blender | Quality needs cleanup; free-tier licences are attribution-only or non-commercial |
| 12 | Add the ComfyUI safety rules (§4.4) to the safety list | Active attacks on exposed installs |
| 13 | Keep room data separate from engine room; defer friends visiting; later a read-only showroom | Live visitors multiply security work |
| 14 | Build the Genius Ladder around recall tasks (do it with hints, repeat it solo days later) and real projects; no points for time spent | Evidence in §4.12 |
| 15 | Keep a credits/licence sheet for every sound, texture, model, add-on | Licence traps are the real risk |
| 16 | Learning order: Envato basics → Blender 5.0 donut → game-asset series; Godot Squash the Creeps → GDQuest | Matches what each course actually teaches |

---

## 6. For Tyler's yes list

Nothing below is adopted. Cost in C$ (US$ × 1.43).

| Item | Source | Licence | Cost |
|---|---|---|---|
| Blender 5.2.2 LTS | blender.org/download/lts | GPL | C$0 |
| Godot 4.7.2 | godotengine.org | MIT | C$0 |
| Rigify (built into Blender, later) | Blender manual | GPL | C$0 |
| Poly Haven (textures, HDRIs, models) | polyhaven.com/license | CC0 (site logos/renders not CC0) | C$0 |
| Quaternius models | quaternius.com/faq.html | CC0 (check Patreon packs) | C$0 |
| Kenney assets/sounds | kenney.nl/support | CC0 (logo reserved) | C$0 |
| ambientCG textures | docs.ambientcg.com/license | CC0 per specialist, not verified | C$0 |
| ComfyUI, local only, no Manager | github.com/Comfy-Org/ComfyUI | GPL-3.0 | C$0 |
| Z-Image Turbo (FP8) | huggingface.co/Tongyi-MAI/Z-Image-Turbo | Apache-2.0 | C$0 |
| FLUX.2 klein-4B (second model, references) | huggingface.co/black-forest-labs/FLUX.2-klein-4B | Apache-2.0 | C$0 |
| Material Maker (tileable PBR) | third-party guide; project page not checked | open source (not verified) | C$0 |
| Kokoro-82M voice (already chosen) | huggingface.co/hexgrad/Kokoro-82M | Apache-2.0 | C$0 |
| GUT or GdUnit4 test tool | github.com/bitwes/Gut ; github.com/MikeSchulze/gdUnit4 | MIT | C$0 |
| glTF-Transform CLI (web copies, later) | gltf-transform.dev | not verified | C$0 |
| Terrain3D (only if capsule landscapes need it) | github.com/TokisanGames/Terrain3D | MIT | C$0; officially Godot 4.4-4.6 |
| godot-vrm (when the avatar starts) | github.com/V-Sekai/godot-vrm | MIT (code) | C$0 |
| GDQuest "Learn GDScript from Zero" | gdquest.itch.io/learn-godot-gdscript | MIT code, CC-BY 4.0 assets | C$0 (pay what you want) |
| ComfyUI beginner series | comfy.org/learning | n/a | C$0 |
| Blender Guru 5.0 donut tutorial | blenderguru.com | n/a | cost not verified |
| Meshy or Tripo free tier, reference only | docs.meshy.ai ; tripo3d.ai | Meshy free = CC BY 4.0; Tripo free = non-commercial | C$0; Tripo Pro about C$29/month (annual rate likely) |
| Blender Studio training (optional) | studio.blender.org | n/a | EUR 11.50/month = about C$18 |
| Material licences: do NOT adopt | | | |
| Hunyuan3D 2.1, TRELLIS.2 local | GitHub | Territory licence / MIT | needs 10-29 GB / 24 GB VRAM: won't fit |
| blender-mcp, godot-mcp | GitHub | MIT | unpatched code-execution risk: no |
| FLUX.2 klein-9B, FLUX.2 dev | Hugging Face | non-commercial weights | not for commercial use |

Commercial-terms quick table: Z-Image and klein-4B Apache-2.0 (allowed); klein-9B/dev non-commercial; Wan 2.2 Apache-2.0; Kokoro Apache-2.0; Stable Audio Open Community licence (commercial route not read); ComfyUI GPL-3.0 covers the program, not your images (reading, not verified).

---

## 7. Glossary

- **Add-on / extension**: extra code for a tool. It runs with your permissions, so review before installing.
- **AO (ambient occlusion)**: soft darkening in crevices where light struggles to reach.
- **Apache-2.0 / MIT / GPL / CC0 / CC-BY / CC-BY-NC / CC-BY-SA**: licences. MIT and Apache: free to use, even commercially. GPL: free, but changes you share must also be GPL. CC0: no rights reserved. CC-BY: credit required. -NC: no commercial use. -SA: derivatives must share alike.
- **Baking**: turning something calculated (light, a procedural look) into a plain image that costs nothing to display.
- **bpy**: Blender's Python scripting interface.
- **Catalogue id**: our number for each piece (e.g. cat-0042).
- **Collision shape**: the invisible simple shape used for clicking and physics.
- **Compatibility / Mobile / Forward+**: Godot's three renderers (light and wide / in between / full-featured desktop).
- **Cycles / EEVEE**: Blender's slow accurate renderer / fast real-time renderer.
- **Decal**: a texture projected onto surfaces (dirt, puddles) with no extra model.
- **Draco / meshopt / KTX2**: ways to compress GLB geometry or textures.
- **Draw call**: one instruction to the graphics card to draw something; fewer is faster.
- **Extras (glTF)**: custom data attached to a GLB object.
- **Focal point**: the one spot in a view the eye should land on first.
- **Forward+ only features**: SSR, SDFGI, VoxelGI, volumetric fog.
- **FogVolume / volumetric fog**: fog you can see light shafts in / local mist patches.
- **Geometry Nodes**: Blender's node-graph system for building shapes procedurally.
- **glTF / GLB**: an open 3D file format / its single-file version holding mesh, materials and textures.
- **GDScript**: Godot's own beginner-friendly language.
- **Gaussian splat**: a 3D scene stored as thousands of soft coloured blobs, made from photos.
- **Headless**: running a program with no window or screen.
- **Hero prop**: a unique, detailed prop where the eye goes; background uses the kit.
- **Kitbashing / kit**: building by combining reusable parts.
- **Lightmap / LightmapGI**: baked light stored in images / Godot's node for it.
- **LOD**: lower-detail copies shown at a distance.
- **LoRA**: small add-on file that steers an image model toward one style.
- **MultiMesh / instancing**: drawing many copies of one object cheaply.
- **NPR**: non-photorealistic rendering (toon, painted looks).
- **Occlusion culling**: not drawing things hidden behind other things.
- **PBR**: physically based materials: colour, roughness (shininess), metal maps.
- **Principled BSDF**: Blender's standard PBR material node; the one that exports.
- **Quality tier**: a setting that turns expensive effects on or off.
- **Recipe (JSON)**: a text file listing what to place, where, and how.
- **Retopology**: rebuilding a messy mesh into a clean one.
- **Safetensors**: a model file format that stores only numbers (safer than pickle files).
- **SDFGI / VoxelGI**: Godot's real-time global lighting methods.
- **Seed**: a number that makes random results repeatable.
- **Shader**: a small program that decides how a surface looks.
- **SSR**: screen-space reflections (live reflections of what is on screen).
- **SubViewport**: a hidden mini-screen Godot can render and use as a texture.
- **Texel density**: how much texture detail per metre of surface.
- **Topology**: the layout of faces on a mesh.
- **Transmission / IOR**: glass see-through and light-bending settings.
- **Trim sheet**: one shared texture of reusable detail strips.
- **UV**: the map that lays a 3D surface flat onto an image.
- **UndoRedo**: Godot's built-in undo system.
- **VRAM**: the graphics card's own memory (8 GB on your laptop).
- **VRM**: a standard avatar file format.
- **Value bands / greyscale check**: judging brightness separately from colour.

---

## 8. Quiz: 10 questions ("dummy learning")

1. Which file format is the hand-off from Blender to Godot? *(A) .blend (B) .glb (C) .png*
2. Why does a glass jar built in Blender look wrong in Godot?
3. Which Godot renderer do we use for wet floors and steam, and what do we give up on the web?
4. A procedural Blender material won't export. What do you do first?
5. How many LightmapGI nodes can Godot render at once, and what is the one thing about day/night swapping that is still untested?
6. Which is safer: a read-only showroom for friends, or a live link into the engine? Why?
7. Name two ways ComfyUI gets attacked and one rule that prevents them.
8. Why are AI-to-3D models "reference only" for us?
9. What does a greyscale check tell you about a zone?
10. What should the Genius Ladder reward: time spent, or something else?

**Answers.**
1. (B) .glb.
2. Blender saves glass settings (transmission, volume, IOR) into the GLB but Godot's importer ignores them; we swap in a Godot glass material through a `material_kind` named in the recipe.
3. Forward+; on the web (Compatibility only) you lose SSR, volumetric fog and decals.
4. Bake it to images (colour, roughness, normal, AO) and use those in a Principled BSDF.
5. Up to 8; whether swapping the baked light data at runtime works is not documented and must be tested.
6. A read-only showroom: live visitors mean untrusted input, hosting and port forwarding; a showroom only reads a copy of the room data.
7. Exposed (network-reachable) installs and custom nodes that run Python (also the Manager auto-installing a vulnerable node). Rules: never expose it to the network; no custom nodes without review; Manager off.
8. They need cleanup (retopology, UVs), free tiers are attribution-only or non-commercial, and the best local models don't fit 8 GB.
9. Whether shapes and brightness alone make the focal point readable, independent of colour.
10. Real recall and real projects: do it with hints, then repeat it solo days later; level up on solo success, not on clicks.

---

## 9. Not checked

- **Performance:** 30+ fps in Forward+ with SSR, volumetric fog and glass on the i7-13620H / RTX 4060 8 GB; Cycles GPU/OptiX details and out-of-memory limits on 8 GB; volumetric fog, SSR, decal and glass shader costs.
- **Day/night:** whether LightmapGI light_data can be swapped at runtime reliably; no documented recipe.
- **Glass:** the importer result is verified from source (4.7-stable and master); the actual look of a glass GLB on 4.7.2 and a custom GLTFDocumentExtension route were not tested. The Godot extensions folder listing could not be opened.
- **Docs branch:** most Godot docs were read from master, not 4.7 stable.
- **Prices:** Meshy Pro price; Tripo monthly (non-annual) price; Substance Painter standalone price; Blender Guru donut price; Rokoko and Superhive pack prices; cloud picture price per image; Blender Studio free lessons; C$ rates are one day's rate through a summarising fetcher.
- **Licences:** ambientCG (specialist says CC0, page unreadable); Megascans on Fab; Sketchfab; Material Maker and glTF-Transform project pages; CHORD texture model; Stable Audio Open commercial route; current Mixamo redistribution and ML-training terms (2022 post only); MakeHuman output licence; add-on licences on Superhive.
- **Compatibility with 4.7.2:** Terrain3D (officially 4.4-4.6), godot-vrm (4.0+ stated, not tested on 4.7), GdUnit4 (4.7.x likely), Gaea.
- **Security records:** CVE-2026-10661/10662 NVD pages not read; severity labels differ between sources; the SentinelOne page appears AI-written.
- **Techniques with no source:** hologram, toon outline, wet-floor shader recipes; fake light shafts; prop/kit counts; trim-sheet practice; mood-board practice; hover/gizmo/save-format advice; Godot auto-LOD defaults beyond the docs' mention; poly budgets (all marked [estimate] or [judgement]).
- **Blender:** the list of Python API breaking changes in 5.0; that procedural nodes are blocked is inferred from the exporter docs (not quoted).
- **Learning:** which Blender Studio and Blender Guru content is free; YouTube upload of your Envato course not matched to the Tuts+ page; third-party ComfyUI tutorial rankings; Brackeys' Godot 4 content.
- **Local audio AI, ACE-Step and music models, three.js read-only showroom costs, LoRA training numbers, ControlNet/IP-adapter availability for new models.**
- **Corrections made by the verifier:** Godot 4.7 date is June 18 (not 19); Blender 5.2 exports meshopt as well as Draco (the pipeline specialist said Draco only); Terrain3D 4.7 support is not officially stated.

---

## Appendix A. Style bible draft (PROPOSAL)

Readability rules come from sources; the rest is standard practice, not sourced.
1. **Look in one line:** gritty, near-real surfaces under hand-painted shading, simple clean forms.
2. **Silhouette:** every interactive prop reads as a solid black shape at thumbnail size; no two hero props share an outline.
3. **Values:** three bands. Background mid-to-dark, low saturation; props one step lighter; interactables brightest or highest-contrast in their zone. Greyscale check after any change.
4. **Focal hierarchy:** one focal point per zone, light and detail spent there. The hologram pit is the room's primary focus; the portal ring is secondary.
5. **Edge wear:** light chamfer or edge highlight on hard edges, painted highlight on top planes, darker grime in cavities. Wear low by day, high at night.
6. **Textures:** photo-based CC0 base, desaturated about 20-30%, hand-painted overlay for big colour variation. No pure white or pure black.
7. **Colour ramps:** shadows cooler, lights warmer. Day: warm daylight, neutral concrete, cyan hologram, one warm accent. Night: dark cool concrete, warm lamps in deep shadow. Green only on a running portal or live experiment.
8. **Glow:** emissive only on screens, lamps, holograms and the portal; small, varied in colour temperature, no bloom wash. No neon look. (Matches the honest-visuals rule: no glow without an event.)
9. **Day/night:** same meshes; only lighting, wear/grime/wet blend and fog change.
10. **Kit rule:** all walls, shelves, pipes, crates and brackets come from one kit and one trim sheet; hero props are the only unique meshes.
11. **Originality:** no recognisable silhouettes, logos, interfaces or portal looks from any show, film or game. Original rune and dial designs only.
12. **Never list:** neon outline looks, swirl-and-drip green portals, flat pure-grey materials, glass without a visible edge or fresnel.

*End of report. Written by Claude, Oct 8, 2026.*
