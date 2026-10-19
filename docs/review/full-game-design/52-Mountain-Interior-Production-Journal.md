# Mountain interior production journal and shared workflow

Tyler noted that keeping production notes has helped and wants the Dragonite and dwarven mountain work to benefit from the same learning. This is a project journal scaffold and implementation method, not an update to assistant memory and not a claim that the new interiors have already been built.

Use one technical pipeline for entrances, interior shells, collision, public navigation, light/weather boundaries, imports and measured performance. Preserve separate cultural forms, domestic detail, signs, materials and sound for each city. The existing dwarven Great Gate/interior kingdom relationship remains; no final kingdom name is assigned here.

## Representative pilots before repetition

- **Exterior doorway to a small occupied room:** Prove actual terrain/collision opening, metre scale, door clearance and a grounded return in one representative module. Status: not run.
- **Connected hall and gallery:** Prove readable navigation, vertical circulation, camera clearance and room-to-room sightlines before authoring a large maze. Status: not run.
- **Mountain light and weather transition:** Compare exterior daylight, interior light shafts, roof occlusion, rain exclusion and audio transitions at the normal gameplay camera. Status: not run.
- **Representative architecture import and reimport:** Preserve wrappers, authored collision and scene logic when an updated source mesh/material is reimported. Status: not run.
- **Performance and cultural variant:** Measure the module in gameplay with actors and effects, then dress the same technical shell separately for Dragonite and dwarven review without assuming identical architecture. Status: not run.

## Working notes

### Terrain representation

Inspect the actual terrain and collision before choosing a carving method. A room placed below a solid collision surface is not a usable entrance.

### Interior construction choice

Use a supported terrain opening with a closed interior shell, or a clearly documented separate authored interior when appropriate. Do not silently cut or move approved mountains.

### Shells and thresholds

Define floors, walls, ceiling, doors, camera clearance, accessible steps/lifts and collision together. Test the exterior-to-interior threshold both ways.

### Circulation

Provide visible landmarks, useful side rooms and a straightforward public return. Optional exploration branches may add depth without hiding essential doors.

### Lighting and weather

Record interior/exterior exposure, shadow/occlusion behavior, daylight openings, weather leaks and audio transitions with captures in motion.

### Navigation and safety

Test the player, both companions and required NPCs; check falls, crowding, stuck recovery, safe graves and separation from dragon flight/attack space.

### Source and integration

Record editable source, exports, import settings, wrapper scene, collision/LOD choices and content hashes; use the existing single-writer integration workflow.

### Measured budget

Capture frame time, draw calls, transparency/overdraw, actor cost and loading behavior on the actual target machine before copying a module throughout a kingdom.

### Learning record

Each pilot records the problem, intended result, actual build revision, source files, steps tried, evidence, failed assumptions, accepted fix and next reusable rule.

### Honest reuse

Only a tested result becomes a proven production lesson. These notes are planning guidance; no new mountain-interior test was run in this design pass.

## Record each real lesson

For each attempted pilot or fix record: job and build revision; related design requirement; expected result; exact source/export/scene paths; tools/settings actually used; failure reproduction; before/after gameplay evidence; measurements; accepted fix; remaining limitations; reviewer and next reusable instruction. Keep failed attempts so another maker does not repeat them. Never replace a measured value with an unsupported target.

Asset makers deliver their own notes with the existing file manifest. The asset manager links those notes to the register; the build lead owns shared integration; independent review checks the representative module before its method spreads to a city-wide batch. Nonblocking feedback stays queued until the maker's agreed delivery milestone.

[Pilot records](data/mountain_interior_pilots.csv), [technical notes](data/mountain_interior_production_notes.csv), [Dragonite reference brief](51-Dragonite-Valyrian-Architecture-References.md) and [overall production workflow](48-Build-Orchestration-and-Asset-Management.md).

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
