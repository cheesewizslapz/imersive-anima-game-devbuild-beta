# Plan: two garage proofs (glass, day/night) · Oct 8, 2026, about 10:45 am

Written by Claude. **Tyler's go by voice** (about 10:30 to 10:39 am: "go ahead and do that", building now so it's ready when he's home). Covers research proposals 1, 2 and 3 (research/2026-10-08-garage-deep-research.md, section 5). Size: medium (adds to the Phase 0 mockup; changes nothing else). The other 13 proposals are not adopted; they wait for Tyler one at a time.

## 1. Goal
Prove, on Tyler's laptop, the two riskiest parts of the garage look before more is built on them.
**How we'll know it worked**
- (a) Glass: orbs, capsules and jars look see-through in Godot (not solid white), and the loader reports how many surfaces it swapped.
- (b) Day/night: in a small test corner, pressing N swaps between a baked day lighting set and a baked night lighting set with no visible glitch, and the screen confirms which set is active.
- (c) Speed: Tyler reads the FPS and frame time on the laptop, day and night, in the full garage and in the test corner.

## 2. Brick and unlocks
Brick: the **material kind** rule (the recipe names what a surface is; Godot builds it) and a **bake-and-swap lighting rig**. Unlocks: every later glass piece, Phase 1 lighting, quality tiers for a lighter web or phone view.

## 3. What gets built
1. **Recipe:** `material_kinds` map (e.g. glass → glass_clear, orb glass → glass_tinted, roof → glass_roof) written by the Blender build script.
2. **Godot loader:** reads the map and swaps every matching surface for a Godot glass material (transparency, refraction, rim edge). Prints and shows the count.
3. **Test corner:** a small separate room (floor, two walls, bench, glass jars, a capsule, crates, a lamp) with its own GLB, imported with lightmap UVs made here. Two baking nodes (Day, Night) and a switch in the editor to pick which lights are on while baking.
4. **Runtime swap script:** keeps one lighting node and swaps its baked data on N; B toggles baked vs live lights to compare speed; screen shows FPS, frame time, which set is on, and whether bake data exists.
5. **Night extras in the full garage:** fog on at night, F toggles it (a quality tier), so the worst frame can be measured.

## 4. Options
| Route | Cost | Gives up |
|---|---|---|
| **A. Swap baked data at runtime (pick)** | C$0 | Untested anywhere; that's why we test it |
| B. Live lights only (no bake) | C$0 | Costs frame rate every frame; weaker soft shadows |
| C. SDFGI (live global light) | C$0 | Heavier on the graphics card; no bake step |
Cheapest proof: this whole plan, C$0, small corner instead of the full room.

## 5. Must not change
Phase 0 files stay (this adds a new version, phase0b). No installs, no money, no live AI bridge, Catalogue untouched, build plan and decision log not edited (decision lines go to claude/2026-10-08-records-to-merge.md).

## 6. Likely failures and checks
| Risk | Check |
|---|---|
| Baked data won't swap at runtime | Screen shows the active set; fallback is route B or C |
| Godot's glass looks wrong or costs too much | Count shown; F and a glass-off key to compare FPS |
| Baking can't run here (no graphics card) | Tyler bakes the corner on the laptop: 2 clicks per set, steps in README |
| Lightmap UVs fail on import | Checked here in headless Godot before delivery |

## 7. Cost and effort
C$0. About 1 Claude session; Tyler about 15 to 20 minutes tonight (open, bake twice, run, read numbers). Confidence: medium.

## 8. Kill signals
Swap fails or flickers → drop baked day/night, use live lights or SDFGI. Glass under 30 FPS → fake glass (rim-only, no refraction) as the default tier.

## 9. Not checked
Anything on the laptop: the look in Forward+, real FPS, bake time. My screenshots use Godot's lighter renderer (software, no reflections), so they show shapes and the glass swap only.
