# Characters and Creation (Immersive Anima) — ONGOING

Status: **ONGOING, nothing decided.** Research done and first mock-up made on Oct 11, 2026. Tyler will revisit shortly. He is the hands-on tester for everything.
Made by Claude.

This section holds four linked game ideas from Oct 11, 2026:
1. **Classes and species (races)**, including different animations for each species and class.
2. **Fully customizable base building**, where everything visible can be moved, edited, swapped and later broken.
3. **Make an item from words**: type or say something (for example "a pickaxe and hatchet mix") and a real, usable, editable, placeable item appears in the game.
4. **Abilities, attributes, gear and rarity**, especially movement (jump, dash, glide, fly, climb, wall-run, grapple), all craftable through the forge.

---

## 1. Classes, species and animation

Full report: `research/2026-10-11-classes-races-animation.md`

What the research points to (a recommendation, not a decision):
- **One shared skeleton for every playable species.** The lizard researcher adds extra tail bones that a "wiggle" node moves. Games that added new body types late paid heavily for it (thousands of gear items refitted).
- **Thin classes.** A class is a tag plus a swappable set of same-named animation clips, often tied to the weapon or tool you hold. One animation brain serves everyone, so clips grow with weapon types, not species × class × weapon.
- **Power lives in the System**, with ranks E to S and infinite levels. Titles can be earned automatically from your highest planet skills.
- **Species** are mostly looks and flavour, plus at most one signature power. Ship one species first.
- **The companion creature** gets its own skeleton family.

The big unknown is whether a tailed, toe-walking lizard looks right on a shared humanoid skeleton in Godot 4.7. A roughly two-week prototype settles it.
Next: answer the 10 questions at the end of the report. Q5 (whether species share a skeleton) is the hardest to undo.

## 2. Base building and 3. Make an item from words

Full report: `research/2026-10-11-base-building-words-to-assets.md`

What the research points to (a recommendation, not a decision):
- **Everything is a record in a list.** Each record is a stable ID, a position and a small bag of settings, never a hand-placed object. One choice gives you move, edit, swap, undo, save, share and later breakage.
- **Building:** snap-point pieces with a grid default, hold a key to place freely, and colour warnings before placing. No voxels.
- **Words to item:** a hybrid that starts cheap.
  - **Route A:** typed words become a short recipe made only from parts you own. The game's rules set the numbers, never the AI.
  - **Route B:** add voice and Echo.
  - **Route C:** your Blender piece factory makes new parts.
  - **Route D (optional, capped):** paid AI 3D models.
- **Cost estimate (prices checked Oct 11, change fast):** roughly a fraction of a cent per creation on the cheap route. A paid AI 3D model is roughly 10 cents to over a dollar each, with messy meshes, no anime-look evidence and licence traps.
- **Balance:** each rank gets a power budget, so a hybrid never beats a specialist at its own job.

Next: answer the 10 questions at the end of the report. Q1 (how new a shape you expect from a sentence) and Q3 (who sees what players make) decide the route. The first test is the one-week "pickaxe and hatchet mix" prototype with its 12 pass/fail tests.

## 4. Abilities, gear and rarity (movement first)

Full report: `research/2026-10-11-movement-abilities-gear-rarity.md`

What the research points to (a recommendation, not a decision):
- **Movement is a small fixed menu of code "verbs"** (jump, double jump, dash, air boost, glide, fly, climb, ledge grab, wall latch, wall-run, grapple, slide). Every number lives in an editable settings file. Gear, ranks and the forge change the numbers and switch verbs on; they never invent new code. So "anything is possible" means any mix of the verbs that are built, and each new verb multiplies what the forge can make.
- **Jump feel is cheap and well sourced:** design the jump from height and time in metres, use stronger gravity falling, and add hidden assists (coyote time, jump buffering, apex hang).
- **Rarity changes what an item can do**, not just bigger numbers: more affix slots, a better roll range, a special effect, or an extra socket. Movement items go in one scarce utility slot with no damage effects allowed. Ranks unlock new capabilities, and levels only move numbers within a capped band, so infinite levels don't inflate numbers.
- **Gating is decided before a power is handed out:**
  - charges for bursts, one shared air timer, stamina only for climbing;
  - rules per zone and dungeon, a sky ceiling, and a speed cap tied to how fast the world loads;
  - never take a power away once it's given.
- **Flight is the riskiest verb** for world design. Whether it exists, and where, is a big early call.
- **First test for Tyler:** a 1 to 2 week "movement gym" (a test course in metres) covering:
  - jump plus assists, double jump, dash on charges, and a 3 s glide;
  - one no-glide zone, a debug readout, A/B settings files, and a bot test;
  - 12 pass/fail checks plus feel scores.
  - Flight, grapple, wall-run and gear come after.

Next: answer the 10 questions at the end of the report. Q2 (does full flight exist) and Q3 (how movement is limited) are the hardest to undo.

---

## Mock-up: the Forge panel

**Forge Panel Mockup** (clickable): https://claude.ai/artifact/6NymYq5eeXtKB5azkHxxeJ

- **Look:** an in-game holographic panel floating over the game view, in the Studio Library's style. Dark greys, white for selected things, warm gold as the one accent, cyan only for hologram previews. Text box first, Echo second.
- **Flow:** Describe → Pick one of three previews → Tune with working sliders, power budget and checks → Forge, where you name it, equip it, hang it on the gear rack, place it, or save it to the Studio Library.
- **Tyler's verdict (Oct 11):** "a good first mock, we will definitely work on this."
- **Open ideas for the next version:**
  - Where the panel lives: from the wrist, a forge station in the garage, or both.
  - A Builder Mode placing screen after "Place in the world".
  - Movement gear in the forge (glide boots, a grapple-glider hybrid) with its utility slot and gate shown.
  - Possibly starring its look as a design card.

## Log
- 2026-10-11: Classes/species/animation research done (6 research helpers).
- 2026-10-11: Base building and words-to-asset research done (9 research helpers).
- 2026-10-11: Forge panel mock-up v1 made in the Studio Library look. Section saved as ongoing.
- 2026-10-11: Movement abilities, gear and rarity research done (5 research helpers). Tyler will be the tester for everything.
