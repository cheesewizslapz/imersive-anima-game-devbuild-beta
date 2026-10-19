# Mechanics test layer: the plan in chunks (Oct 12, 2026; order updated 2:20 pm)

**What this is:** everything Tyler asked for today on the character, bag and skills side, plus the related ideas already in the Project (the game design ideas ledger, Characters and Creation, the movement and gear research, and the monsters and dome plan), sorted into chunks we build and test one at a time. It's all a **test layer for mechanics**, made while Tyler builds Mother Sentinel, and gets refined like everything else. Tyler picked chunks C, D, F and G on Oct 12; H and I wait.

**Chunk rules** (from the roadmap research in the ideas ledger, B6):
- each chunk adds a system that plugs into at least two existing ones;
- it saves and reloads;
- its content lives in data files;
- it has a written pass/fail test list and ships as its own game version;
- **at most two chunks are in progress at once.**

## Running or decided
### Chunk A: character screen, Bag and photos (v3.3, building now)
- Roster of up to 6 named characters; switching; the gear doll with a real weapon swap; 3 outfits.
- Look tab: poses, kept facing, idle and sitting, a group view, animated backdrops, photo mode, a card maker, and a companion slot with Echo reserved.
- Record tab with explored %.
- **Bag tab** (no carry limit yet), plus **drops** from monsters and sparring targets.
- **Photos and recording:** F12 and Shift+F12 photos, F10 records through Windows Game Bar, saved to `C:\LocalStudio\GamePhotos\`.
- Saves v2, with a one-way mirror to `C:\LocalStudio\GameSaves\` and short, readable IDs.
- Also: look B (anime adventure) from the cut-up UI kit, the 4 card-painted characters as new bodies, and the void glass test material (test scene only).

### Chunk B: adventure skills and controls (v3.4; starts as soon as chunk A's helper finishes)
- **Gathering:** woodcutting, fishing, mining and foraging. **Combat:** attack, strength, defence, magic and ranged.
- RuneScape XP curve (1-99) with a x10 test speed. Skills tab on **O**.
- **Target-driven controls:**
  - right-click to target, a left click to auto-act;
  - melee and gathering only up close, with no auto-walk;
  - ranged and magic as physics projectiles (arrows drop, magic barely drops);
  - block on the first mouse side button.
- **Ability bar on 1-0**, with slots ready for macros. A **skill book** where abilities unlock by level. **3 preset bars** (Shift+1/2/3, optional auto-switch to the gathering bar).
- Separate from Tyler's real System skills.

### Chunk E: Sparring Grounds rebuild (moved: right after chunk B)
- An arena about 3x bigger, a console, damage numbers, toggles, behaviour modes, a wave pit, a movement course and a hit-range view.
- Built on top of B, so it tests targeting, projectiles, combat skills and drops from the start.

### The 8 km world (v4.0, from this morning's plan, in stages)
- Stage 1 (the land shape) is done and tested.
- Next: mountains round 2 (a jagged northeast range, a sharper south ridge, small and medium relief), then water, the flora spread, the home clearing and safe zone, creatures and NPCs, caves and dungeons, and the map.
- It shares the helper slots with the chunks, at most two building at once.

### The 3D character and gear batch (light, ongoing)
- Chunk 1 is done (Korvax, Gorran, Drak, Valka). Chunk 2 is waiting on Tyler's ComfyUI run. 30 characters and 27 gear pieces remain.

## Next chunks (picked by Tyler, in this order)
### Chunk C: crafting bones and a collection log
- A simple workbench (one station) with **3-5 recipes** that turn chunk B's logs, ore, herbs and fish into cosmetic items, with no stats.
- Built on the "bones" from the crafting research: an item *definition* versus an item *instance*, tags and numbers, one `craft()` entry point, stable text IDs.
- A **collection log**: the first time you get each item, it's recorded and shown in Record or Keepsakes. This is one of the seven shared engines from the research.
- Plugs into: the Bag, adventure skills and drops. Size: medium.

### Chunk D: movement gym and the movement slot
- From the movement research: **jump assists** (coyote time, jump buffering, apex hang), **double jump**, a **dash on charges**, and a **3 s glide**, with every number in a settings file.
- The **Movement gear slot really works**: for example, glide boots switch the glide on.
- The arena's movement course is where it's tested.
- Flight stays parked, because it's the riskiest choice for world design.
- Plugs into: gear slots, the arena and controls. Size: medium.

### Chunk F: companion and Echo's stand-in
- A soft glowing orb (Echo's stand-in) **follows you in the world**, idles beside you, and points to drops and nodes.
- A tiny **banter table**: 20-30 lines with triggers, cooldowns and a Chatter setting (Off, Rare, Normal, Chatty).
- The anti-annoyance rules from the talking-items research apply.
- Plugs into: the companion slot, targeting and drops. Size: small to medium.

### Chunk G: construction skill and the safe dome
- A **construction** adventure skill.
- The **safe dome around home grows with it** (Tyler's dome idea, from `ideas/2026-10-12-monsters-bosses-dome-plan.md`).
- A first taste of **placing pieces from data** (snap points, a grid by default): the base-building research route.
- Plugs into: skills, crafting outputs and monster spawns. Size: medium to large.

## Waiting
- **Chunk H, the Forge panel** (words to item, route A): type a description, and the game builds a short **recipe from parts you own**. The game's rules set every number, never the AI. It builds on the Forge panel mock (Oct 11) and **needs chunk C first**.
- **Chunk I, gear rarity and abilities on gear:** rarity changes what an item *can do*, not just bigger numbers. It **needs Tyler to lift the "no names or stats yet" rule.**
- **Parked:**
  - mounts; a quest or bounty board; titles earned from the highest skills;
  - classes and species as a thin layer (a tag plus the animation set of the weapon you hold);
  - talking living items; town, settlers and trade; procedural seeds; co-op through a command log.

## Garage interior design session: moved later (Tyler, 2:19 pm)
It waits until the skills and more of these chunks exist: "the more we add, the more I want represented in there". That means the skill trees, the gear rack, the collection log, the crafting station, Echo and the dome controls each get a home in the garage.

## Order
**A (finishing)** → **B (next)** → **E** → **C** → **D** → **F** → **G** → then H and I, with the 8 km world stages and the 3D batch alongside. Two at a time at most, each shipped and tested before the next. The garage session happens once B and C exist.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
