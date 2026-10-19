# Plan: the studio garage build (Oct 8, 2026)

Written by Claude from tonight's decisions, for Tyler's yes and a later ChatGPT review. **Status (Oct 8, about 3:50 am): Phase 0 built and delivered** (anima-garage-phase0.zip: Blender file, 8 stills, Godot project, scripts, recipe.json). Waiting for Tyler's look on the laptop (frame rate, feel) and his yes before Phase 1. Source records: ideas/2026-10-07-studio-garage.md (the design), decisions/decision-log.md (Oct 7–8 lines), the Garage Catalogue page (168 references), research/2026-10-07-living-world-research.md and research/2026-10-07-hands-on-studio-research.md.

## 1. Goal
An original multiversal-genius garage Tyler can open on his laptop in Godot, look around in day and night, where the glass objects (orbs, capsules, jars) show real Catalogue items, and every piece exists as an editable Blender file plus a GLB.

**How we'll know it worked**
- It opens on the laptop and holds at least 30 frames a second (measured, not guessed).
- One button switches day and night; same room, only light, wear and mood change.
- Clicking a capsule, jar or orb shows the Catalogue item it stands for.
- Every object is in the parts folder as `.blend` + `.glb`, and the room layout is a plain JSON recipe.

## 2. Brick and unlocks
- **Brick: the scene kit.** Blender scripts that build each piece from parameters, a Godot scene that loads the GLBs, and a JSON recipe that says what sits where. The same kit builds any later room or world.
- **Unlocks:** build mode (move, lock, save, reload), the build plot outside the roll-up door, worlds behind the portal ring, the Citadel in 3D, and System tasks (Tyler remakes a piece himself; the kit makes the before-and-after easy to compare).

## 3. What's already decided (not reopened here)
| Area | Decision | Source |
|---|---|---|
| Who builds | Claude builds the whole garage; Tyler learns after through System tasks | Decision log, Oct 8 ~1:08 am |
| Tools | Blender 5.2.2 LTS makes the pieces; Godot 4.7.2 is the engine for now; Unreal after a hardware upgrade | Oct 8 ~1:33 am |
| Files | Every piece kept as GLB + `.blend` source | Oct 7 build-3D-ready rule |
| Layout | Hologram pit in the centre with a bench ring; project orbs overhead; capsule shelves; effect jars at the bench | Picks #0121, #0155, #0159 |
| Look | Day = clean, bright, warm; night = grimy, wet, steam, warm lamps in deep shadow | Oct 7 ~7:27 pm |
| Height | Tall glass-roof workshop bay with mezzanine shelving | Oct 8 ~2:16 am |
| Glass | Orbs = projects (tiny capsules and jars inside, #0156); capsules = landscapes, 3–4 size steps; jars = ingredients, effect jars show the effect | Oct 7 ~9:52–9:57 pm |
| Records | One Catalogue record per thing; glass objects are views of it | Oct 7 |
| Rules | Original designs only; no neon look; props do something real, never decoration only; laptop first, phone is a lighter window | Oct 7 |
| Parked | Houdini and TouchDesigner: later | Oct 8 ~2:00 am |

## 4. Options
| Route | What it is | Cost | Gives up |
|---|---|---|---|
| **A. Blender + Godot on the laptop (pick)** | Claude scripts the pieces in Blender, Godot runs the room | C$0 | The phone can't run it; the phone gets stills and the Catalogue |
| B. three.js page in the browser | The living-world research's first pick: runs on laptop and phone | C$0 | Not the engine Tyler chose; weaker editor for hands-on learning later |
| C. Paid shortcut | Buy asset packs or commission a modeller | about C$50–500+ | Money before proof; pieces aren't ours or scriptable |

Why A: it's Tyler's engine call, it matches laptop-first, and Blender scripting makes every piece re-makeable. Route B stays possible later because the GLBs and JSON recipe load in three.js too.

**Lock-in watch:** Godot's own scene files only open in Godot. So the truth lives in the GLBs, the `.blend` files and the JSON recipe; the Godot scene is rebuilt from them. Cost to prepare now: one small loader script (part of Phase 0). Cost to skip: hand-rebuilding the room when moving to Unreal.

## 5. Phases
Each phase ends with Tyler's look and his yes before the next one starts.

### Phase 0: the mockup (cheapest proof)
The thing Tyler asked for. A grey-box room with simple materials, in both tools.
1. **Blender blockout**, built by script in Claude's workspace: shell (glass roof, mezzanine, roll-up door), pit and bench ring, 5 orbs, capsule wall, jar shelf, our own portal ring design (a geared stone ring, no swirl), tool wall, gaming desk, sofa corner, chalkboard, server stack, floor hatch. Simple colours, one day light setup and one night setup.
2. **Stills:** 4 camera angles × day and night = 8 renders, made with Blender's CPU renderer here (checked tonight: works, no graphics card needed).
3. **Godot project:** loads the GLB, orbit and fly camera, a day/night button, click a prop to see its name and its Catalogue number. Claude checks it opens without errors in headless Godot; Tyler is the eyes on the laptop.
4. **Catalogue link:** a small JSON export of the Catalogue (id, title, kind, tags, image), read-only. No live database link yet.
5. **Delivered:** the 8 stills in chat, a zip with the `.blend`, the GLB, the JSON recipe and the Godot project folder, plus one labelled PC window command to unzip it into a folder Tyler picks.

Left out on purpose: real textures, glass shaders, the wet floor, effects, the companion, build mode.

### Phase 1: the look
Materials from free CC0 libraries (Poly Haven, ambientCG: each one listed with its licence and shown to Tyler before it's used); baked light for day and night; wet floor and steam at night; the hologram shader in the pit; glass orbs with snapshot capsules inside (one live view at a time); effect jars as Godot particles (storm, rain, fire, smoke, sparks).

### Phase 2: props that do things
Each zone opens its real part of the studio (where that part doesn't exist yet, it opens a clearly labelled DEMO card, never a fake signal). Set a capsule on the pit and a sample landscape grows. The companion arrives with only the states that are real so far (idle; listening and thinking wait for the voice and AI parts).

### Phase 3: build mode v0
Move, rotate and lock props with a gizmo; undo; save the room to the JSON recipe and reload it exactly. "Type it, I make it": Tyler describes a piece, Claude writes the Blender script, the piece drops into the parts folder.

### Phase 4: out the door
A small build plot outside the roll-up door, and the portal ring opening onto one test world.

### Later (not in this plan)
Tyler's avatar; a live bridge so Claude can drive Blender or Godot on the laptop (blender-mcp, godot-mcp: security review first); the move to Unreal after a hardware upgrade; Houdini and TouchDesigner.

## 6. Must not change
- Anima's main build (server, GitHub, steps 1–3) and its credit: untouched. This work runs on Tyler's Claude plan.
- Catalogue records: read only, nothing deleted; new fields (like a capsule size tier) only with Tyler's yes.
- Nothing installed on the PC beyond Blender and Godot without Tyler's OK; no money spent.
- Original designs only: no show portal swirl, portal gun shape, names or sets.
- No AI tool driving apps on the laptop in this plan.

## 7. Touch points
The Catalogue (read-only export), ideas/2026-10-07-studio-garage.md (zones and look), ideas/2026-10-07-immersive-anima.md (build mode, the living world), claude/our-words.md (garage, day mode, night mode, build plot), the decision log and status ledger (one line each per phase).

## 8. Visuals (honest signals)
In the mockup, every glow is decoration and the room shows a DEMO tag. From Phase 2, a zone glows only when its real event happens (the zone table in the garage idea doc: a job running, a backup done, a new reference pinned).

## 9. Likely failures
| What could hurt | Check |
|---|---|
| Laptop frame rate drops with glass, wet floor and effects | Built-in frame counter from Phase 0; budget per item; snapshot capsules, one live view |
| Materials change between Blender and Godot (glass and glow especially) | Phase 0 test piece of each kind; fall back to Godot-made materials |
| Proportions feel wrong at walking height | Stills plus a walking-height camera in Godot from day one |
| CPU rendering in Claude's workspace is slow | Cap stills to 8 per round at modest quality |
| A free asset turns out not to be free for this use | Licence read and listed before use; CC0 only by default |

## 10. Cost and effort
- **Money:** C$0 for every phase (free tools, CC0 assets). Paid options only if Tyler asks.
- **Effort, low to medium confidence:** Phase 0 about 1–2 Claude sessions plus 20–30 minutes of Tyler looking; Phase 1 about 2–4 sessions; Phase 2 about 2–4; Phase 3 about 3–5; Phase 4 about 2–3.

## 11. Kill signals
- The grey-box room runs under 30 frames a second on the laptop: simplify the look before adding anything.
- Tyler doesn't recognise the garage in the Phase 0 stills twice in a row: stop and redo the style brief from his Catalogue stars.
- Blender-to-Godot loses too much (materials, scale): switch to making materials inside Godot.

## 12. Questions for the ChatGPT review
1. Is anything from the design missing from the phases?
2. Is the JSON recipe enough to rebuild the room in Unreal or three.js later?
3. Which phase is most likely to blow up the laptop's frame rate, and what would you cut first?
4. Any copyright risk left in the portal, jars or companion as described?

## 13. Next action
Tyler says yes to Phase 0, then Claude builds the mockup (Blender stills first, then the Godot project).

## Not checked
Godot's look on the laptop (only checked that Godot 4.7.2 runs headless here; it can't draw pictures without a graphics card); real frame rates; Poly Haven and ambientCG pages (not visited tonight); exact render times for a full room.
