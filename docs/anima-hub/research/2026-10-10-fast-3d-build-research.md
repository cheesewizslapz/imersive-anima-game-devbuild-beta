# Fast, good-quality 3D builds: what we have, how to use it, what to add · Oct 10, 2026

Research by Claude (studio chat) with four helper researchers, at Tyler's ask: "find what will turn us into a slow build into a fast efficient one". Built on what we already have: research/2026-10-08-garage-deep-research.md (piece factory pipeline), research/2026-10-08-research-round4.md (kit rules, Godot and Blender ladders), handoffs/2026-10-09-garage-p0-claude-code-prompt.md (Garage P0), ideas/2026-10-08-holographic-workbench-and-table.md, Tyler's Gemini chat (Oct 10), and what's on the PC tonight. **Status: research only. Nothing installed, changed or bought.** C$ = US$ × 1.43.

## 1. Bottom line
1. **Building is slow because the AI sculpts every piece from nothing, live, one step at a time.** The fix is a switch, not a new tool: the AI writes **saved generator scripts** that Blender runs with no window open (the "piece factory" we already designed on Oct 8), and finished pieces go into a **library** so nothing is ever rebuilt.
2. **Start from free kits, not from zero.** Kenney and Quaternius sci-fi and factory kits (CC0) as base parts, re-skinned with **one shared trim sheet, one colour palette and one look shader**. That is what makes parts from different places read as one original style, and it's about 5 to 10 times faster than modelling from nothing (researcher's estimate).
3. **Keep the live AI links (MCPs) for looking and small fixes, not for building.** Both Blender and Godot links run code on the PC. The Blender one has an unpatched code-execution flaw by design (CVE-2026-10688, checked on NVD tonight), so pin it and keep approvals on.
4. **The image model we installed tonight (FLUX.1-dev) is non-commercial.** Fine for concept art now; for anything that might ship in a game we sell, use Apache-2.0 models (Z-Image Turbo, FLUX.2 klein-4B).
5. **Tyler's "lightsaber assemble" idea fits cleanly** if every asset is tagged from day one (a small explode-ready standard, section 6). Cost now: one script and nine fields. Cost later without it: re-tagging every prop.

## 2. What we already have (checked Oct 10)
| Piece | Where | State |
|---|---|---|
| Blender 5.2, Godot, Git + LFS | PC | Installed (desktop icons, Git checked Oct 9) |
| Piece factory pipeline design | research/2026-10-08-garage-deep-research.md §3 | Designed, never run |
| Kit rules (2 m grid, origin rule, wrapper scenes, collision suffixes, trim sheet) | round 4 §2b | Decided; wall/origin rule A2-1 still a proposal |
| Garage P0 build (M0 to M7 plus pass 4: 23 DEMO stations, hero machines incl. a holo bench that already explodes a part, 64 CC0 Poly Haven models, recipe v3, smoke test) | `OneDrive\Desktop\anima-garage-p0` | **Built Oct 9** (corrected 10:25 pm; the `Anima\anima-garage-p0` folder holds only the prompt and references) |
| Avatar V1 (Codex, Blender over MCP, checkpoints 01 to 08) | `Documents\Codex\2026-10-10\immersive-anima-avatar` | Static blockout-level; its journal says much simpler than the turnaround sheet; no retopology, UVs, rig or Godot test |
| Proofs build (Blender script, .blend, Godot project) | `Anima\anima-garage-phase0b` | Built Oct 8; reusable scripts |
| Empty Godot project | `iimersive-anima-gamedev` | Made Oct 10, nothing in it |
| ComfyUI + FLUX dev (fp8 and GGUF Q4) | `C:\LocalStudio` | Works; GGUF workflow not built yet |
| Blender MCP in Codex | Codex config | Safe mode on, approval on, **unpinned, telemetry not confirmed off in the add-on** |
| DaVinci, OBS, CapCut, Audacity | PC | Installed Oct 10 |

**Gemini's advice checked:** blockout first, free kits, let AI do code and logic, organised folders: all agree with our plan. Corrections: "Play Godot MCP / GDO AI" doesn't exist under that name; Godot AI has 46 tools (120+ operations), not 120 tools; the Blender Studio docs are a film pipeline, not a game one; the Marion Allard "guide" is a GodotCon talk. Its config file was rightly not pasted (Tyler deleted it).

## 3. Why it's slow (the five causes)
1. **Live driving:** every step is a round trip to Blender, and nothing is saved as a reusable recipe.
2. **From scratch:** no kits, no templates, no library, so each session starts at zero.
3. **Token-heavy checks:** full scene dumps and screenshot loops eat time and usage.
4. **One giant job:** a big build fails partway and starts over.
5. **Too many tools loaded:** MCP tool lists fill the AI's working memory.

## 4. The fast loop (recommended)
```
 Tyler: "a workbench, 2 m, scorched top, vise on the left"
   │
 Claude Code / Codex writes or edits  make_<piece>.py   (saved, seeded, versioned in Git)
   │   uses: kit parts + bmesh + modifiers + Geometry Nodes with exposed settings
   ▼
 blender.exe -b --factory-startup -P make_<piece>.py -- --seed 42 --out parts/
   │   no window, seconds per run
   ├── parts/<piece>.glb   (+Y up, collision suffixes, part tags as extras)
   ├── parts/<piece>.json  (catalogue id, size, material kind, tags)
   └── parts/<piece>.png   ONE small preview render
   ▼
 AI looks at the one preview, changes a setting, reruns   (not a screenshot loop)
   ▼
 Godot: godot --headless --import, then an editor tool reads the recipe JSON
        and writes a saved .tscn (open it, check it, change it)
   ▼
 GdUnit4 checks + a small text dump (nodes, sizes, collision counts)
   ▼
 Tyler presses F5 on the laptop: looks, FPS, feel   (only he can judge this)
```
- **Template .blend:** materials, scale, lighting and export settings set once.
- **Asset library:** every finished piece goes into a Blender Asset Browser library, so it's dragged in, never rebuilt.
- **MCP's role:** `look` and `get_scene_info` during review, approved by hand.

## 5. What to add, ranked by quality per hour
| # | Add | Does | Cost | Licence | 8 GB? |
|---|---|---|---|---|---|
| 1 | Shared trim sheet + 8 to 12 colour palette | One texture of reusable strips for every prop | C$0 (ours) | Ours | Yes |
| 2 | Kenney Factory Kit, Kenney Starter Kit FPS, Quaternius Modular Sci-Fi | Base parts and a ready first-person walker | C$0 | CC0 (FPS kit code MIT) | Yes |
| 3 | One Godot look shader (toon ramp + vertex-colour grime) | Makes mixed sources one style | C$0 | CC0 starter | Yes |
| 4 | ambientCG / Poly Haven materials and Godot Decals | Stains, scorch marks, labels with no new geometry | C$0 | CC0 | Yes |
| 5 | GdUnit4 (or GUT) | Automatic checks every build | C$0 | MIT | Yes |
| 6 | Material Maker | Rule-based tileable materials, exports to Godot | C$0 | Open source (name not verified) | Yes |
| 7 | Hunyuan3D-2mini / 2GP (shape only) | Rough base shapes for 3 to 5 hero props | C$0 | Tencent Community (Canada OK; label AI content) | Yes, ~5 to 6 GB |
| 8 | Stable Fast 3D | Fast textured clutter shapes | C$0 | Stability Community (free under US$1M revenue) | Yes, ~6 GB |
| 9 | Z-Image Turbo (quantized) | Commercial-safe concept art and texture tiles | C$0 | Apache-2.0 (checked) | Official page says 16 GB; quantized 8 GB versions exist, **not verified** |
| 10 | Free Blender extensions: Bool Tool, LoopTools, Archimesh, Extra Mesh Objects | Faster hard-surface shapes | C$0 | GPL | Yes |

**Not worth it now:** TRELLIS.2 and Hunyuan3D 2.1 (need 21 to 24 GB), CHORD textures and TRELLIS.2 "Native" mode (non-commercial), Tripo free (non-commercial), BY-GEN (discontinued), Animation Nodes (no Blender 5 support found), Folded Paper Engine (locks gameplay into its nodes).

## 6. The explode-ready asset standard (Tyler's assembly idea)
Do the explode in **Godot at runtime**, not as baked Blender keyframes, so parts stay grabbable and snap back. Blender custom properties (on the object, "Include › Custom Properties" on export) arrive in Godot as `get_meta("extras")` (confirmed in Godot's source by the researcher).

| Field | Example | Note |
|---|---|---|
| `part_id` | `bench_vise.jaw_left` | Stable, never reused, never relies on the node name |
| `assembly_id` | `bench_vise` | Matches the recipe |
| `parent_part` | `bench_vise.body` | Explode by levels |
| `explode_dir` | `[0,0,1]` | Empty = centre-to-part automatically |
| `explode_dist` | `0.4` | Metres |
| `explode_order` | `3` | Lower leaves first; reassembly reverses |
| `explode_group` | `jaws` | Move together |
| `snap` | `true` | Can be grabbed and snapped back |
| `notes` | `"M8 bolt"` | Shown on the bench |

- **Two-level pivot rule (new):** the assembly root keeps the kit rule (bottom corner on the 2 m grid); **parts inside it pivot at their natural joint** (hinge, screw axis or centre). Without this, every exploded part spins around a corner. Kit floor and wall pieces don't change.
- The assembled position is just each part's exported local transform: one source of truth, no copy to drift.
- Godot: a Tween per part, staggered about 40 to 80 ms, ease-out with a little overshoot; reverse order to reassemble; drag-and-release snaps back.
- First prototype (one 5 to 8 part prop exploding, reassembling and grabbable): about 6 to 10 hours with AI writing the code, C$0.
- Tyler's linked video is JL Mussi's "20 Years of Blender 3D Modeling Secrets In 20 Minutes" (general modelling tips), not an exploded-view tutorial.

## 7. Safety: the live links
| Link | Verdict | Fix |
|---|---|---|
| Blender: `mcp-for-blender` (same project as ahujasid/blender-mcp, renamed Sep 2026, MIT, releases every few days) | Medium risk. CVE-2026-10688 (code injection through execute_blender_code, CVSS 3.1 5.5, published Jun 2, 2026, checked on NVD) has no fix by design; the add-on's local port has no password; three other CVEs fixed. **The Oct 8 verdict ("unpatched code-execution risk: don't adopt") still holds for Blender;** it is now in use in Codex anyway, so harden it. | Pin the version (`mcp-for-blender@<version>`, researcher saw 2.1.9 on Oct 6; not re-checked); keep `DISABLE_TELEMETRY=true`, safe mode and approvals; turn off the Poly Haven, Sketchfab, Poly Pizza, Hyper3D and Hunyuan checkboxes in the add-on; start its server only when needed; read every script before approving |
| Godot: Godot AI (hi-godot, MIT, needs 4.7+) | Best option **if** live play-testing becomes the slow part; telemetry on by default | Not needed for P0. Later: project-only install, pinned, `GODOT_AI_DISABLE_TELEMETRY=true`, run-any-code tools off |
| Coding-Solo/godot-mcp | Old flaw fixed (CVE-2026-25546, 0.1.1), so the Oct 8 "unpatched" note is out of date for it; slow upkeep | Skip |
| tugcantopaloglu/godot-mcp | Path-escape CVE-2026-15522, no fix seen | Avoid |

Unpinned uvx takes the newest version on first run and then reuses its cache, so updates land when the cache refreshes (researcher, from the uv docs). Pinning still matters.

## 8. Cheap vs expensive
- **Cheap (C$0, recommended):** everything in sections 4 to 6.
- **Middle (C$0 to ~C$30):** StableGen (paints textures onto models in Blender through ComfyUI, SDXL fits 8 GB, GPL); an explode add-on (ExplodeFlow ~US$19), only if we want Blender renders of explodes.
- **Expensive:** Tripo Pro (~C$29/month) or Meshy paid for better AI shapes (still need cleanup and our trim sheet); StraySpark Blender MCP (~C$114) for guard rails and an audit log; a rented 24 GB cloud GPU for TRELLIS.2 (price not checked); a RAM upgrade to 32 GB (~C$620+, Oct 7 research) is the hardware fix for FLUX-size models.

## 9. Lock-ins and future-proofing
- **Locks in if done later:** the explode fields and two-level pivot rule (retag every prop); the trim sheet and material names (renaming in Blender breaks Godot links); Git LFS (already on).
- **Avoid:** importing `.blend` straight into Godot (every machine needs Blender); building scripts around MCP tool names (they change between versions); Folded Paper Engine.
- **Change suggested:** the recipe loader runs as an editor tool that writes a saved `.tscn`, not only at runtime, so a built room can be opened and checked.
- **Folders:** one game project, not four. The real build is `OneDrive\Desktop\anima-garage-p0`; OneDrive syncs every file change to the cloud, which Godot's many small cache files make slow and risky (the studio blueprint PDF warned about this too), so moving it to a non-synced folder such as `C:\LocalStudio\GameEngine\` is worth a decision. `Anima\anima-garage-p0` (prompt and refs) and `iimersive-anima-gamedev` (empty) fold in or retire; phase0b stays as the proofs record.

## 10. Suggested order (each waits for Tyler's yes)
1. Pin and tidy the Blender MCP config (5 minutes, C$0).
2. Walk the built Garage P0 on the laptop (F5, then P for the lighting test) and use the fast loop (section 4) for its next pass: Blender GLBs for hero pieces inside the existing wrapper scenes, the explode-ready fields and two-level pivot rule on the holo bench part, GdUnit4.
3. Build the shared trim sheet and look shader as P0's first art step.
4. Prototype the explode on one prop (the bench vise) after P0 walks.
5. Later: Hunyuan3D-2mini for hero-prop base shapes; Z-Image for commercial-safe art.

## Not verified
mcp-for-blender's latest version (PyPI blocked our reader; researcher saw 2.1.9 on Oct 6); what Blender safe mode blocks in detail and whether it can be bypassed; Z-Image on 8 GB; FLUX.2 klein-4B on 8 GB; Material Maker's licence name; Kenney Building Kit contents; live script reload in Godot 4.7; Onshape's explode feature; store rules on AI-content disclosure.

## Sources (opened Oct 10, 2026)
Blender bridge: pypi.org/project/mcp-for-blender · github.com/ahujasid/blender-mcp · mcp-for-blender.com/docs · services.nvd.nist.gov (CVE-2026-10688, -10661, -10662, -66004) · sentinelone.com vulnerability database · strayspark.studio blog (vendor; biased) · blender.org/lab/mcp-server · docs.astral.sh/uv (tools) · docs.blender.org (command line arguments; add-ons; glTF 2.0) · extensions.blender.org · blenderartists.org (Blender MCP Pro thread) · superhivemarket.com (BY-GEN, ExplodeFlow, Automatic Exploded Assembly).
Godot: github.com/hi-godot/godot-ai · pypi.org/pypi/godot-ai · github.com/Coding-Solo/godot-mcp · cvelogic.com (CVE-2026-25546) · github.com/tugcantopaloglu/godot-mcp · forum.godotengine.org (Open Godot MCP; Godot MCP Pro; glTF extras) · godotengine.org asset library and 4.7.1 release · Godot docs (importing 3D scenes, command line, decals) · Godot source (gltf_document.cpp, Tween, EditorScenePostImport, GLTFDocumentExtension) · github.com/MikeSchulze/gdUnit4 · github.com/bitwes/Gut · github.com/KenneyNL/Starter-Kit-FPS · folded-paper-engine README · talks.godotengine.org (GodotCon Amsterdam 2026) · studio.blender.org pipeline overview.
Assets: huggingface.co/tencent/Hunyuan3D-2mini · github.com/Tencent-Hunyuan/Hunyuan3D-2 (and LICENSE, 2.1) · github.com/deepbeepmeep/Hunyuan3D-2GP · docs.comfy.org (Hunyuan3D 2) · github.com/microsoft/TRELLIS.2 · huggingface.co/stabilityai/stable-fast-3d · github.com/Stability-AI (stable-fast-3d, SPAR3D) · github.com/VAST-AI-Research/TripoSG · github.com/sakalond/StableGen · huggingface.co/Ubisoft/ubisoft-laforge-chord · materialmaker.org · armorpaint.org · huggingface.co/Tongyi-MAI/Z-Image-Turbo (checked by Claude) · huggingface.co/black-forest-labs/FLUX.2-klein-4B · kenney.nl · quaternius.com · polyhaven.com/license · ambientcg.com · fab.com/eula · sketchfab.com/licenses · godotshaders.com (toon shader) · tripo3d.ai/pricing · meshy.ai/pricing.
Explode: youtube.com oEmbed for the linked video · autodesk.com Fusion animation blog · help.colabsoftware.com exploded views · discourse.threejs.org model explosion · github.com/JacquesLucke/animation_nodes.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
