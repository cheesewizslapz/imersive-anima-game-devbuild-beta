# Camp v4 - second and last try on this route - 2026-10-30

## What was made
Live game `scripts/world/camp_ford_art.gd`, `scripts/world/camp_fire_light.gd`, three Kenney PNGs in `assets/adapted/camp/particles/`, and `tests/capture_camp_ford.gd`. Review `docs/specs/rebuild/ford/camp_v4.jpg`; backup and full captures in `C:/LocalStudio/Backups/codex-2026-10-30/camp-v4/` and `camp-ford-review/`. Ford function unchanged.

## Wins
The crossed flame card is replaced by 126 GPU particles (flame, embers, smoke) and a flickering six-metre light. Supports use scaled trunk meshes; roof plaster sides are dark, and ridge uses bark. Split pieces are arranged in two tiers with darker cut wood. The forest ring substantially reduces the exposed horizon. No false blanket or tripod was added. Original v3 camera positions are paired in the comparison; the fourth pair is a shelter crop of the approach, since v3 contained only three distinct camp captures.

## Flaws
Not accepted. The low view still shows a dark gap under the fire ring and apparent floating at a seat end. Sampling the lowest footprint height does not prove every contact or the 2 cm penetration limit on sloped terrain; individual rocks are not separately fitted. The approach still reveals the distant ground edge through tree gaps. The pile remains small, with cut faces reading as pale rounded blocks at distance; bark-up and non-intersection are not convincingly demonstrated. The smoke is subtle and the fire looks wispy in the stills; the effect was not watched continuously in normal gameplay. The lean-to is still neat shingles, the new dark panel is flat and lacks cloth texture, and its visible shelter does not establish the existing safe marker. V3's low comparison crop clips a seat and this matching v4 crop does too. Staged pictures are not a gameplay-camera walkthrough. No human route, all interactions, GPU time, 12 ms budget, or complete ground-contact audit was verified. Existing warnings remain; runner accepts warnings. The extra 48 trees have not been performance-profiled.

## Lessons
A lowest-height sample alone cannot fit a rigid object to an uneven surface without gaps or penetration. Check the actual surface at multiple points and measure contact, not only the origin. Dense tree silhouettes can conceal most of an edge while gaps still reveal it. Zoom the pile and examine both contact and material orientation in the engine.

## Numbers
Comparison 1600 x 1880, 644595 bytes. Fire 92 flames + 12 embers + 22 smoke = 126 particles. Smoke and core including import passed 16/16 (`tests/results/20261030-030804`); final playthrough and four-capture job passed 2/2 (`20261030-031249`). Playthrough includes teleports and automated movement. GPU time and frame rate not measured. Kenney sources and licences logged in `studio/ASSET-LICENCES.md`.

## Honest rating
Partial progress, not accepted: roughly 65% toward the requested camp versus v3's 55%. Better fire, posts and forest framing; required ground contact and edge concealment remain unresolved.

## Next
1. Use a different grounding approach that measures actual mesh-to-terrain contacts and fits individual stones; verify under 2 cm in motion.
2. Resolve the forest horizon with a measured, performant background solution and profile on the target GPU.
3. Rebuild and inspect the split pile at play distance; validate the safe marker and a continuous human route.
