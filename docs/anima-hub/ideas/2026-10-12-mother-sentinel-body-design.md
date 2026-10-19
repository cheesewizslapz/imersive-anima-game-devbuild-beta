# Mother Sentinel: body design v0.1 (her 3D form, mapped to what she really does)

Written Oct 12, 2026, about 10:00 am Saskatchewan time, by Claude with Tyler in an interactive session. Status: **design, not built**. Tyler models and rigs her in Blender, she runs in Godot. Every choice tagged [Tyler] was his pick; [Claude] were proposals he accepted.
Reference board (look only, not to copy): multi-eyed pod machines with trailing tentacle bundles; a multi-legged parasite beetle; a spider-on-text clip where tentacle tips plant on words and the words get boxed. We make **our own creature**: no copy of any film design.

## 1. The rule that matters most
**Nothing she does on screen is decoration.** Every movement is driven by her live play-by-play (`Sentinel-Data\live\trace-*.jsonl`). If her body moves, it is because her software did that thing at that moment. If the software is idle, she is idle. [Tyler: "map Mother Sentinel's function directly into the 3D model so what I'm watching is what she's actively doing"]

## 2. Her form
- **Overall:** a floating machine creature. She hovers and moves wherever her attention is needed; the more something needs her, the closer she moves and the more she turns to it. [Tyler]
- **Head pod (core):** dark gunmetal, ribbed, heavy. The kernel. [Tyler: gunmetal, red eyes]
- **Eye cluster:** on the front face of the pod. **One eye per check**, so the cluster grows when a plug-in is added. Red glow. [Tyler]
- **Arms:** a medium number of tentacles, **every one a working arm**, one per check (secrets, facts, links, duplicates, and each future plug-in). No purely decorative arms. [Tyler]
- **Lens tips:** each arm ends in a lens, so an arm looks at the page **like a magnifying glass**: the text under the lens is shown enlarged as she reads it. [Tyler]
- **Spine:** a segmented spine/tail behind the pod. Her log lives here: each new finding lights a segment; segments for findings that need you stay red until you decide. [Tyler]
- **Little sentinels:** designed now, built later. Small drones that dock into sockets on her body and fly out on their own lanes when children exist in her software. [Tyler]

## 3. Function to body map (the contract)
| Her software does | Trace event | Her body does |
|---|---|---|
| a job starts | `job.start` | eyes open, she rises and turns to the page |
| a check reads a file | `file.read` {check, root, path, lines} | that check's arm reaches to the page; its lens settles on the top line and sweeps down at her real reading pace; that check's eye lights |
| she is on line N | `line` {check, path, n} (to add, see 6) | the lens is over line N, magnifying it |
| a check finds something | `hit` {check, severity, path, line} | the arm's tip grips the line; the word swells and gets boxed in the check's colour; a glow runs up the arm into the pod |
| the finding is logged | `logged` {id, tier} | the glow runs down the spine and lights a segment (red if it needs you) |
| something important appears | hit with severity high (secret) | **attention**: she moves closer, turns her pod and eye cluster to it, other arms pause |
| you press Pause or move the speed slider | speed.json | she slows or freezes in place, exactly as her software does |
| STOP | STOP file | she curls her arms in and dims |
| tripped / error | status.json | red flare, arms go rigid |
| idle | no job | slow drift, eyes scanning side to side, arms coiled |

**Attention order** (who wins when several things happen): secrets > conflicts > broken links > duplicates. [Tyler] A newer, higher item steals her gaze; lower items get a glance from their own arm only.

## 4. The page
She lives in **her own window**. The file she is reading floats in front of her as a glowing page; her arms attach to the real lines. Pages she has finished slide back and fade. [Tyler]

## 5. What Tyler builds in Blender (rig requirements)
So Godot can drive her from the trace without guessing, the rig needs these names (Godot finds them by name):
- `core` (root of the pod), `eye_00`, `eye_01`, ... (one bone or empty per eye socket; spare sockets hidden until a plug-in claims them)
- `arm_00` ... `arm_07`, each a chain of 6 to 8 bones `arm_00_01` ... `arm_00_08`, ending in `arm_00_lens` (the tip). Godot steers each chain with inverse kinematics (the tip goes to a point, the chain follows).
- `spine_01` ... `spine_12` with one emissive segment mesh each (`spine_seg_01` ...), so each can light separately.
- `dock_00` ... (sockets where little sentinels attach later).
- Animations as separate actions: `idle_drift`, `rise`, `curl_stop`, `alarm_rigid`. Reaching, gripping and attention are driven live by code, **not** keyframed, so they always match what she is really doing.
- Materials: gunmetal body, one shared emissive material for eyes, lens rims and spine segments (Godot changes its colour and strength per part).
- Export: glTF (.glb), one file, bones kept as separate tracks.

## 6. Software changes she needs for exact mapping
- **Per-line progress** (`line` event every few lines while a check reads), so the lens position comes from her, not from a guess. Small kernel change.
- **Arm assignment:** each loaded check gets a fixed arm number (stored once in her data folder), so the same check is always the same arm.
- **Attention score** per hit from severity and check order, written in the trace so every view (Tk now, Godot later) agrees.
- The current watch window (2D) stays as the fallback and the test view.

## 7. Not decided yet
Her size on screen; whether pages tilt in 3D; her sound; what the little sentinels look like; how the widget's orb becomes her (a tiny idle version of her?). Her real look and proportions come from Tyler's reference photos and Blender sketches.

## 8. Order of work (proposed)
1. Kernel: `line` events, arm numbers, attention score (Claude; about 1 hour; tests).
2. Godot: a stand-in rig (capsule pod, simple bone arms) driven by the trace, to prove the mapping before the real model exists (Claude; 2 to 4 hours).
3. Blender: Tyler's real model and rig to section 5's names (Tyler, with Claude's help on rigging and export).
4. Swap the stand-in for the real model in Godot; nothing else changes.
