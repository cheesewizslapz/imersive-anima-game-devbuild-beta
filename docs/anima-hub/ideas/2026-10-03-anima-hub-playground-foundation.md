# Anima Hub Playground: foundation (Oct 3, 2026)

**Written by Claude** from a 4-member research council (biology, artificial life, Anima's own design, and a critic), run at Tyler's request ("the bases of this whole thing has to be solid"). Ideas marked **[Tyler]** are Tyler's, from his Oct 3 drive. Sandbox only: nothing here touches the real Anima brain. Every number from outside sources came through summarizing tools and needs a spot-check before it is quoted.

## 1. The answer on roles

The four roles in the first draft (general, starter, fixer, guard) were **made up by Claude**, not researched. The council agreed: **don't hand-assign roles at all.**

- Real multicellular life starts with one split, **germ vs soma**: cells that make the next generation, and cells that keep everyone alive (Volvox; Michod, [KITP talk](https://online.kitp.ucsb.edu/online/multicell_c13/michod/pdf/Michod_Multicell13Conf_KITP.pdf), 2013).
- In the Avida experiments, **division of labour emerged in genetically identical cells** once they could communicate and switching tasks had a cost (Goldsby et al., PNAS 2012, [summary](https://www.sciencedaily.com/releases/2012/08/120807132211.htm)).
- Specialization pays only under three conditions: **accelerating returns, synergy, and position** (Rueffler, Hermisson & Wagner, [PNAS 2012](https://pmc.ncbi.nlm.nih.gov/articles/PMC3277576)). Attack pressure (a need for robustness) pushes the other way.
- Social insects split labour with **response thresholds** with no boss (Bonabeau et al. 1996–98; Beshers & Fewell 2001, snippet only).
- New cell types arise as **sister types** with changed switch settings (Arendt 2008/2016, snippet only), mostly by **amplifying jobs ancestors already did** (Newman, [arXiv 2019](https://arxiv.org/pdf/1907.09551)).

**Decision (proposed):** every cell carries 4 **effort dials** that evolve, grounded in the functions of life: **feed** (earn energy on the task), **breed** (germline: make the next generation), **defend** (barrier and immune), **signal** (pass energy and messages to neighbours). Roles are **detected, not assigned**: the page clusters cells by their effort mix, and a mix that lasts becomes a named **cell type** (for example "Feeder" or "Messenger-Guard"). This is also the first real step toward Tyler's idea of **evolving new cell types [Tyler]**. A fifth dial, **repair**, is parked until the base works.

How these map to Anima (from the Anima-design councillor, checked against design/anima-master-design-v2-frozen-2026-10-03.md):

| Emerging type | Anima counterpart | What the sandbox can tell us |
| --- | --- | --- |
| Feeder | Soldier (make) | Do plain workers carry the colony? |
| Breeder | Grower (idea branches) | Does over-producing then pruning beat narrow growth? |
| Guard | Fast-check guards, safety officer | What false-alarm rate is tolerable? |
| Messenger | Librarian, filing team | Does sharing between neighbours pay? |
| Checker (later) | Reviewer from another maker | Does a different-lineage checker catch more? |

Name clash fixed: "General" means the commander in Anima, so the sandbox never uses it for a cell.

## 2. The critic's warnings, and the fixes adopted

1. **The organism will learn the simulator, not the job (Goodhart).** Fix: score recipes on selection worlds, and show the best recipe's score on **hidden worlds** it never trained on (Lehman et al., [arXiv 2018](https://arxiv.org/abs/1803.03453)).
2. **The starter takeover was a built-in tragedy of the commons.** Fix: no shared well-mixed problem pool. Cooperation (signal) helps **neighbours**, so kin nearby benefit. A switch flips to **well-mixed** to show cooperation collapsing, which reproduces the textbook result (Nowak, Science 2006) and validates the sim.
3. **The no-inbreeding rule can scatter relatives and weaken cooperation.** Fix: it stays as **Tyler's layer**, off in the foundation preset, on in Tyler's preset, so the two can be compared.
4. **Hand-coded roles teach nothing.** Fix: effort dials (above).
5. **Too many selection pressures at once.** Fix: the foundation uses one, energy-threshold splitting plus starvation. The spark loop, reaper and growth menu are layers.
6. **Too many mechanisms to learn from.** Fix: everything beyond the foundation is a switchable layer, added one at a time with an on/off comparison.
7. **The arms race comes too early.** Fix: attackers are layers, off in the foundation preset.
8. **Leaky energy bookkeeping.** Fix: an **energy ledger** checks every step that energy in equals energy out, and shows a warning if not.

## 3. The foundation (always on)

- Cells: an 8-dial recipe (scored by the Bodies engine on selection worlds) plus 4 effort dials.
- Energy: feeding earns energy (more feed gives accelerating returns), signal passes energy to neighbours with a synergy bonus, upkeep grows with crowding, cells starve below zero.
- Germline: breed effort moves energy into a germ store; a cell splits when the store is full. The child appears beside its parent.
- Breeding: crossover with a nearby partner, plus mutation.
- Space: cells live in 3D, pushing and drifting; neighbours matter.
- Readouts: cell types found, hidden-world score, energy ledger, diversity.

Acceptance, before trusting any layer: over 10 or more seeds, (a) the organism does not collapse, (b) the winners hold up on hidden worlds, (c) cooperation survives with neighbours and fails when well-mixed.

## 4. Tyler's ideas, as layers (each switchable)

| Layer | Tyler's idea | Note |
| --- | --- | --- |
| Microscopic spark loop | A successful cell makes several sparks; the best is born and seeds the next loop **[Tyler]** | A hidden tournament; compare on and off |
| Seed meets new idea, no inbreeding | Seed pairs with diverse hosts; fresh outside ideas; kin refused **[Tyler]** | CHC-style bar that lowers when no partner fits (Eshelman 1991) |
| Ever-growing membrane | Grows as a whole with the organism; growth rule menu with the membrane as the pace-setter **[Tyler]** | Default "earned" growth |
| Membrane takes shape | Grows where pushed, not a ball **[Tyler, open thread]** | Off by default |
| Reach back | Sparks can blend an ancestor's recipe **[Tyler]**, read as lineage | Tyler to confirm lineage vs layers |
| Several nuclei | Inherited count, each a helper **[Tyler]** | More effort capacity, more upkeep |
| Death and archive | Cells die to make room; fossils kept **[Tyler]** | Matches Anima: archived, never truly gone |
| Attackers and guards | Attackers hit cells; defence is learned **[Tyler]** | Guards are cells with high defend effort |
| Evolving attackers | Arms race **[Tyler]** | Hall of fame and reduced virulence against cycling (Rosin & Belew 1997) |
| Disguised attackers | Caught only by the damage they do | Danger signal, not appearance (Kim & Bentley 2009) |
| Defence remaps the world | Blocked attacks thicken the membrane; immune memory **[Tyler]** | Niche construction |
| New cell types | Types emerge and get named **[Tyler]** | Built into the foundation as type detection |

## 5. Rules for building here

- Layered, every time: each idea an add-on, nothing removed, everything switchable **[Tyler]**.
- Everything embodies the outward-growing organism from the Living Body mocks **[Tyler]**.
- Fearless in the sandbox, careful at the border: nothing crosses into the real Anima brain without Tyler's approval. In Anima, growth proposes and Tyler approves; death means archive.
- Conflicts with Anima's locked design (from the councillor): Anima splits cells on size, not success; the living brain says "nothing random"; one nucleus per cell. All are fine as **Lab-only variants**, labelled, seeds recorded, never writing to the brain.

## 6. Philosophy it touches (for learning)

- **Germ and soma:** most cells give up reproducing so the whole can live (Michod).
- **Autopoiesis:** a living thing makes its own boundary (Maturana & Varela).
- **Red Queen:** both sides run to stay in place.
- **Niche construction:** living things reshape the world that then reshapes them.
- **Emergence:** the big organism is millions of tiny loops.
- **Goodhart's law:** a measure that becomes a target stops being a good measure.


## 7. Results, Oct 3 (Claude)

Built and published as the **Anima Hub Playground** artifact (Organism tab + Guide tab). Foundation acceptance, 10 seeds × 120 s:

| Check | Result | Verdict |
| --- | --- | --- |
| (a) No collapse | All 10 alive; average 298 cells, lowest 283 | Pass |
| (b) Hidden worlds | Training vs hidden score within about 1–5 points per seed (e.g. 119.7 vs 120.2) | Pass |
| (c) Sharing: neighbours vs mixed | Signal effort 0.110 vs 0.098; neighbours higher on 7 of 10 | Weak pass |

Honest note on (c): with the earlier neighbour radius (3) the gap was larger (0.106 vs 0.076, 8 of 10). Narrowing the radius to 2.2 shrank it. Next: sweep the radius before treating (c) as settled.

Emerging types seen in a full run: Generalist, Feeder, Feeder-Breeder, Feeder-Guard, Feeder-Messenger. Energy books balanced on every run.

Fixes made while testing: cell colours were rendering black (three.js r128 colour buffer sized at zero), Damage was wiping a whole small organism (now capped at 35%), founders now start with staggered germ stores so life gets going at once.

## 8. Goal box (Tyler's design, built by Claude, Oct 3)

Tyler's answers:
- **Steer/Watch switch:** Steer changes which cells earn energy. Watch is a finish line only.
- **Free word reader now, with an empty slot for a real AI reader.** Filling the slot needs Tyler's OK.
- **Flag what can't be read, and never let it go.**
- **Scout loop on each flagged part:** it tests stand-ins in mini-simulations, and Tyler approves one or keeps the part flagged.
- **Show the reading, then Tyler presses Go.**
- **Mic button.**
- **Vocabulary:** size and growth, quality and cost, variety and types, defence and healing.

How it works:
- The reader splits the sentence into parts and matches each part to one of 10 things it can measure.
- "not" flips a direction. "really" makes an aim stronger, and "a bit" makes it gentler.
- Steering only moves energy between cells. The total stays the same.

First tests (4 seeds × 60 s, foundation layers):
- "Many types and really good work": average recipe score about 61 watching vs about 82 steering.
- "Grow big, cheap, stable": steering lowered cost and open problems, but on some seeds it grew fewer cells. Aims can pull against each other.
- An early version removed energy overall and the organism collapsed. The fix was to only move energy between cells.
- A sign bug briefly rewarded *more* open problems. It was caught by the test and fixed.

Open threads: whether to fill the AI reader slot (a few cents per goal, a border crossing); per-aim targets are currently fixed numbers.

## 9. Living Body tab, playground edition (Claude, Oct 3 night)

The Living Body mock (the Immune View, v4) now runs inside the playground, upgraded with this session's findings:
- **Types view.** Each project's job is detected from what it did, never assigned. Same naming rule as the Organism tab.
  - Feed: how much its cells were used.
  - Breed: projects that branch off it.
  - Signal: links to other projects.
  - Defend: problems and outside input it handled.
- **Lab pod.** It floats beside the body, never inside (lock line 7). It never writes to the brain, and one button jumps to the Organism tab.
- **What's new.** The section in the controls guide tags each item with who shaped it.

What it showed on made-up data: most running projects come out Generalist (about 60–70%), followed by Messenger, Guard and Feeder. Long-lived projects that do everything read as Generalists, which is honest.

The original mock page is unchanged.

## 10. Bodies, dissecting and 100-year clocks (Oct 4; Tyler's asks, built by Claude)

**Budding bodies** (Tyler's idea: a full organism starts new organisms). It is a switchable layer. Each rule comes from research:
- Only grown-up bodies bud: they need enough cells and a full membrane first. Source: snowflake yeast, Ratcliff 2012.
- Breeder cells leave and workers stay (germ and soma). Sources: Michod; Goldsby 2014, PLoS Biology.
- Each body carries a budding-style gene: send off a tiny seed, or split in half. These are the two best ways to split (Pichugin 2017). The style is inherited and mutates.
- Food comes in shared patches, with a Scarcity slider (Libby and Rainey: ecological scaffolding).
- Bodies die. Every body ever born stays in a family-tree panel; click one to fly to it.
- **Death makes room, one level up** (Tyler's reaper idea, applied to bodies by Claude). Testing showed the world filled up and then froze, so now a body at least 1.3× fitter can replace the weakest grown body once the world is full. Over a 400 s test, 31 bodies died and new ones took their place, and the energy books stayed balanced. It can be switched off.
- Early finding: the budding style drifts toward small seeds (about 0.3 on the 0 = seed, 1 = halve scale). This is one seed set only and is not yet tested.

**Scale:** up to 30,000 cells and 20–30 bodies. Profiling sped the engine up about 8×; 30k cells still run in slow motion (about 0.14 s per step). Above 3k cells the cells are drawn simpler, and skins and nuclei switch off above 4k.

**Dissecting:**
- Slice (a plane facing you), explode by cell type, show only one kind of cell, and cell size.
- Two real-physics sliders, Room between cells and Pull strength. They loosen the clumping, which is natural packing.

**Colour and labels everywhere:**
- A colour key that lists only what is on screen, with counts.
- Name tags on bodies, the nearest cells, attackers and food patches.
- Colour by Body gives each body its own colour.
- Living Body has a Cell labels button (key L).

**Time:**
- 1 sim second = 1 day. A year cap from 1 to 100 years, a progress bar, and speed from 0.05× to 200×.
- A Real speed readout shows what the computer actually achieves.
- Living Body has spans of 25, 50 and 100 years plus a speed slider (0.5 to 5,000 days/s). 100 years is about 224k cells, because long spans grow more slowly per day on purpose.

**Goal box:**
- Sentences about the outside world (e.g. tying a fishing knot) are now flagged as outside this world instead of being misread.
- A "What can I ask?" list of the ten measurable aims.
- A loop picture: worker → score → energy → split or die.

Correction: the "2D option" was only ever a plan; it was never built.

## 11. Living Body gets the Organism tools (Oct 4; Tyler's go, built by Claude)

These are viewing tools only; nothing in the brain changes.
- **Dissect panel:**
  - Slice: a plane facing you cuts the front away.
  - Explode: pulls the brain apart by category or by cell type.
  - Show only: cells in use, folded cells, open problems, outside input, one cell type, pair types, or one family.
  - Cell size.
- **Goal lens** (Tyler's Goal box, read-only): plain words light up the projects that match best, roughly the top 12%. Words it can't measure are listed, never guessed. It never steers.
- **Family tree panel:** ancestors above and children below, with descendant counts. Click a project to fly to it, or show only that family.
- **Ring bursts** (Tyler's budding idea): during playback, a ring bursts where a project branches off its parent.
- **Live key:** lists only what is on screen, with counts, and notes when the view is lit, sliced, exploded or filtered.
- **Real-speed readout:** says when the computer can't keep up with the chosen speed.

For the real Anima brain, Tyler decided three carry-overs on Oct 4 (about 8:19 am); each has a line in the decision log:
- "Couldn't sort" for the Brain Inbox: yes.
- Splitting whole regions by size: dropped, because it conflicts with lock line 3.
- These view tools on the step 8 living brain page: yes, with three guards (viewing only; explode tagged as drawn; the lens is read-only).

## 12. Nuclei unlimited and settings regrouped (Oct 4, about 9:10 am; Tyler's ask, built by Claude)
- **Nuclei cap** (the dots inside a cell, its control centres): unlimited by default. The slider runs 0 to 100,000 with a multiplier (×10, ×100, ×1,000, or Unlimited), plus a box for typing an exact number; 0 counts as 1.
- **Engine change (Claude):** an extra nucleus now helps less each time (square-root curve) while upkeep stays the same per nucleus. A child's nucleus count changes by a step that grows with the count.
- **First test (10 sim minutes, 4 settings):** the average kept slowly climbing (about 5 to 8, the most about 8 to 15) even at high cost, so cells don't clearly settle yet. Part of the climb is a floor effect: counts can't go below 1. Open question.
- **Labels:** up to 8 dots drawn per cell; name tags and the inspect panel give the real count; Colour by nuclei on a 1 to 1,000+ scale; a new "Nuclei per cell" stat. Living Body's key now names the close-up cell's skin, nucleus and specks (organelles).
- **Settings:** 12 plain-English groups, each marked "look only" or "changes life", with its switches inside it, a grey line saying what each setting does, "on restart" tags, a search box and Open all / Close all.

## 13. Animations, emojis and offline (Oct 4 afternoon; Tyler's asks, built by Claude)
- **Tyler's rule:** every animation must use the same physics and rules the real system uses, so it matches what is happening.
- **Organism:** migration trails at the true centre of travelling breeder cells; a new body's skin wraps only the cells that have arrived; gold threads for real energy gifts; amber threads for each body's real share of a food patch; patches glow by how hard they're eaten; a white bridge after each real split; heartbeat speed set by a cell's energy income; plasma speed set by a body's average energy; banners for buds, body deaths and new years; number bumps. A decorative comet was built and then removed because it broke the rule.
- **Living Body:** sparks when a string forms on its real day; grey rings when a project stops; banners for years, seed projects and the laptop-feed gap.
- **Emojis** on tabs, headings, presets, switches, stats and buttons.
- **Offline copy:** anima-hub-playground-offline.html (about 1.9 MB), with three.js packed inside and no web fonts. Tested with the network fully off: both tabs ran, with zero outside requests. It doesn't update itself.

## 14. Cell splitting and the colony skin (Oct 4, about 2:40 pm; Tyler's ask, built by Claude)
- **Cell splitting, shown:** when a cell really splits, the parent and its new child stay joined by a white neck that pinches shut and snaps. The new cell then sends teal threads to the neighbours it really starts sharing energy with. Who splits, where, and who it wires to all come from the engine; only the timing is slowed (1.6 s) so you can see it. Switch: What you see → Show cells splitting and wiring in.
- **Colony skin:** with 2 or more bodies, a soft violet shell wraps them all. It sits on the world centre the engine already pulls every body toward (0.4% of its distance per day, the rule that keeps a colony together) and reaches the farthest body edge, measured every frame. It is a picture of that pull: it blocks nothing. With one body, that body's own membrane is the outer skin. Switch: What you see → Colony skin around all the bodies.
- **Open idea (not built):** make the colony skin a real rule (for example, it holds buds in, costs upkeep, or can be breached). Needs Tyler's call.

## 15. New looks for the organism (Oct 4 evening; Tyler's ask: "it's ugly, not synced, animations off"; Tyler picked both looks)
- **Look switch** (What you see → Look): 🔬 Under the microscope (default), 🌌 Bioluminescent, 🎨 Classic. Classic is kept unchanged.
- **Fixes in both new looks:** one shared pulse per body (speed set by its real average energy, rippling out from the centre, membrane beating just after); cells glide to their real positions instead of jumping; smooth membranes with a clean edge (no wireframe or facets); see-through cells with outlines (microscope) or inner glow (bioluminescent) instead of overlapping bubbles; curved threads; food shown as a short stub on the body pointing at its patch instead of a line across the screen.
- **Bug fixed in all looks:** a vertical line of plasma dots ran through each body's centre.

## 16. Cell network and spread (Oct 4, about 8:30 pm; Tyler's ask)
- **Hourglass necks removed** from the new looks. A new cell now starts inside its parent and slides out along its real split direction (Classic keeps the neck).
- **Cell connections:** thin steady lines join each cell to the neighbours it really shares energy with (the engine keeps up to 4 nearest, refreshed every few steps). Dots travel along them from giver to receiver, brighter for bigger real gifts. These replace the gold gift threads in the new looks.
- **Spread** (What you see, default 2.2): spaces each body's cells evenly up to its membrane, keeping real neighbours and layout; cells are drawn at half size so the gaps show. Never pushes a cell past its membrane.
- **Bioluminescent background** changed from near-black to deep ocean blue.
- **Process note:** one edit broke the page (a comment swallowed code); it was caught by the syntax check, fixed and retested before publishing. A step Tyler stopped had already applied; it was tested and kept.

## 17. Research render look (Oct 4, about 9:10 pm; Tyler's ask: "look professionally made, like a 3D scientific research model; dark background, more detail")
- **New default look: 🧪 Research render.** Dark lab background with a soft vignette and a faint floor grid; studio lighting on every cell (key light, soft wrap light like tissue, cool rim light) with a fine surface texture; see-through cell shells with a lit nucleus inside; depth fade (far things sink into the dark); textured membranes with a glowing edge.
- **Detail from real data only:** small amber rods inside each cell, one per ~1.5 units of its real stored energy (up to 4). Shown up to 4,000 cells.
- **Research HUD:** scale bar in sim distance units (a cell is about 1 to 1.5 u across) and an XYZ direction marker.
- Microscope, Bioluminescent and Classic all kept and re-checked.
- **Tyler's note:** his internet is unreliable. Work runs in the cloud and keeps going if his connection drops; the offline copy is kept current.

## Checks
Neutrality scan: no trading or past-project wording (re-run Oct 4).
