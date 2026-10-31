# Offscreen Blender: faster observation, unresolved creature quality

Question: can Codex see and edit Blender work without occupying Tyler's desktop, and does that resolve the failed Varesh work?

**Answer:** saved-file mesh operations and rendering can run without UI. This was already possible in this project. Replacing mouse clicks removes control overhead; it does not establish artistic competence. Tyler has rejected further slow screen exercises. Free-only and canon remain unchanged.

## Sources and boundaries
- **SOURCED:** [Blender command-line rendering](https://docs.blender.org/manual/en/latest/advanced/command_line/render.html) documents background rendering without UI. Page read directly on 2026-10-31.
- **SOURCED:** [Blender operator limitations](https://docs.blender.org/api/current/info_gotchas_operators.html) explains required area, active-object and selection context. Some sculpt operators need a suitable viewport; do not assume every brush works in background mode. Page read directly.
- **SOURCED:** [OpenAI computer use](https://developers.openai.com/api/docs/guides/tools-computer-use) describes an action/observation loop with returned screenshots. **OBSERVED:** this session has discrete image/capture tools, not human-like continuous vision. A renderer can provide images without desktop input. No API application or subscription change is required for our existing local route.
- **EXISTING PROJECT EVIDENCE:** the [free-workflow report](reports/Free%20Varesh%20production%20workflow.md) records successful narrow control/topology tests and failed anatomy. Prior hidden-window brush displacement does not prove useful artistic sculpting.

## Local result
`../specs/rebuild/varesh/review_saved_mesh.py` is a background-only, render-only utility. It copies a named evaluated mesh into a temporary scene, renders four fitted axis/oblique views, records mesh counts and timing, checks the source hash, and exits without saving any blend. It refuses an existing output directory. Saved files only: unsaved desktop work is not included.

Run on the saved head-study checkpoint: four 900-square views in about 5.2 seconds including startup/exit; 2.282 seconds inside the script; 78 vertices and 72 faces; identical before/after SHA256. Parent inspected all outputs. Evidence: `../specs/rebuild/varesh/evidence/2026-10-31/offscreen-review-01/`. These timing figures concern one very small study, not a production sculpt benchmark.

The model fails visual review: tapered slab, tiny diamond sockets, no developed cheek, substantial lower jaw or mouth cavity. The tool produced observations of existing geometry, not a new Varesh model. The desktop session was not changed or closed.

## Operating rule and remaining proof
Use direct Blender data/mesh operations for supported edits on versioned copies; use background renders as the visual feedback. Inspect actual images after each meaningful form change. For comparisons, fix camera parameters rather than independently fitting each revision. Keep a clear distinction between source-file checks, visual anatomy acceptance and in-game acceptance. Do not return to screen clicking unless a specific unsupported operation justifies it and Tyler requests that route.

The next useful deliverable is improved, connected head geometry that matches inspected reference structure across views. A different connector, more research agents or successful rendering is not that deliverable. The independent researcher proposed a bounded reproduction of the illustrated mouth corner/interior/lower jaw; this remains a proposal, not a demonstrated solution. No new asset, installation or further blind primitive-head attempt was made during this check.
