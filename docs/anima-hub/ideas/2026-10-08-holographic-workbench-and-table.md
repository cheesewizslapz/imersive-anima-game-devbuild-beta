# The hologram bench and table (idea, Oct 8, 2026)

**Status:** idea from Tyler (voice, late evening). Nothing is decided or built. It needs its own research round with a philosopher lane before any design commitment. Inspiration only: the feel of sci-fi planning tables, never a copied look, name or style. C$0 so far.

Ties to: foundation section 2 ("Real-life tech: the 3D and hologram tools become the place to prototype and pull equipment apart"), section 6 (proof on the bench), section 11 (garage, open world, grid, wipe-and-redraw), and the AI Forge.

---

## What Tyler wants

**One hologram system under the workbench, built in from day one, working at two scales.**

1. **Small scale: pull things apart.**
   - Tyler, or Echo when asked ("go to the workbench and bring up a hologram of this"), pulls up a picture or an assembly from the catalogue.
   - It becomes a hologram that's already exploded into its real parts. Example: a wheel assembly splits into tire, rim, lug nuts, hub and axle.
   - Every piece can be looked at on its own, grabbed and moved by hand.
   - Edits made in the hologram can be sent back to the real design.
   - A menu alongside holds notes and anything related to that object.

2. **Large scale: the planning table.**
   - The same tech scaled up to a big table showing a laid-out landscape as a hologram.
   - He can walk around it and plan on it, and use it to build landscapes and designs.

3. **On top: an image brain that learns.**
   - A trainable image model, taught on Tyler's own catalogue of images.
   - It can turn catalogue parts into holograms, and slowly learn to make new, original images and designs of its own.
   - This is an AI Forge-style project.

---

## Build order (Tyler, late evening)

The research round follows this order instead of treating all three as one open question.

0. **Step zero: ask, and it appears.** Tyler asks Echo for any picture, and it appears over the bench as a hologram he can turn on its axis and zoom in and out of. No pulling apart, no editing, just viewing. (Claude's note: a flat picture shown as a floating see-through card is trivial. A picture shown as a true 3D object needs either a model that already exists or an image-to-3D tool, so at this step a flat picture stays a card, and real models from the kit show in full 3D.)
1. **The planning table next.** It's nearly free: it reuses the world's recipe data, drawn smaller, and editing the table edits the real recipe. Ask for something and it pops up on the table.
2. **Exploded-parts view second.** Works right away for anything already modelled as separate pieces, because nothing has to be recognised automatically.
3. **"Hand it any photo and it splits into real parts" as a slow, long-term training project.** A model trained patiently over time on a large, growing set of reference material (industrial parts, wiring and similar). Nobody expects it to work early.

- **Many features, not one tool (Tyler, late evening).** The bench grows a set of features over time. One of them: **painter mode.** Zoom into a hologram and paint or add fine detail straight onto it in 3D. First version is view and paint only (colour and surface detail), no changing the model's shape; shape editing comes later. (Claude's note: painting onto a 3D model is a mature idea in Blender and doable in Godot, so this is a realistic early feature, and it trains the art skill bar directly.)

---

## Claude's first read (to be checked by research, not decided)

- **The hologram look is the easy part.** Inside the garage, a "hologram" is a see-through glowing material with scan lines in Godot. It's cheap to make, and it's a real light source, so it fits the glow rule.
- **The large table is closer than it sounds.** The open world is stored as recipe data (grid cells, pieces, a seed number), so the table can draw a shrunken copy of that same recipe. Editing on the table is editing the recipe, which is the same mechanism as wipe-and-redraw. This may be the most natural first version.
- **Exploding things into parts is easy when the parts already exist.** Anything built in Blender from separate pieces, which includes our own snap-together kit, can be pulled apart and moved freely. Edits can be saved back as numbers, like the garage recipe.
- **Exploding a single photo into real parts is the hard, frontier part.**
  - Tools that turn one picture into a 3D model exist today, but they usually give one fused shape, not separate parts.
  - Splitting that shape into real working parts (which bolt goes where) is a research question.
  - Likely realistic route: start from things modelled in parts, or from free CAD-style part files, and treat "photo to exploded parts" as a later stretch goal.
- **The image brain:**
  - Teaching a style add-on on his own images was round 2's AI-image rung 5. On 8 GB of graphics memory it was borderline, and untested.
  - A tiny image model trained from scratch is possible as a slow-learning Forge experiment, but it would make rough images for a long time.
  - Research should lay out the cheap route and the expensive route.

---

## Questions for the research round (with a philosopher lane)

1. What exists today for interactive exploded views of assemblies, in CAD tools, repair guides and parts viewers, and which ideas transfer to a Godot garage?
2. How far along is turning one image into a 3D model, and turning that into separate parts? What runs free on an RTX 4060 laptop, and what doesn't?
3. Holographic planning tables in games and real design tools: how do people plan landscapes on a miniature, and what makes it feel good to use?
4. Sending edits back: how does an edited hologram become a real design change (Blender, the recipe file, CAD formats)?
5. The image brain: the cheapest and best ways to train on his own catalogue (a style add-on vs a small model from scratch), the hardware limits, and how it "learns slowly" over time.
6. Philosopher: what does a tool that pulls the world apart teach the person using it? Where's the line between a tool that helps him understand and one that does the understanding for him? (This ties to hands-on learning and proof on the bench.)
7. What is Tyler likely missing? What has been tried and abandoned before, and why?

**Queued with:** the Godot and Blender pass, the activity-log pass and the merge map question. This one is its own job.
