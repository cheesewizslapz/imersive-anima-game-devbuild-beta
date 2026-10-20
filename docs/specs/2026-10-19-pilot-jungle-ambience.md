# Spec: woodland pilot jungle ambience and mining hit (checkpoint 28)
Date 2026-10-19. Owner: Tyler. Author: Claude (game-designer). Status: built in the PC pilot, untested by ear.

## Player-facing goal
Walking under the Thaelun trees should feel like standing inside a living, slightly alien rainforest: thick and loud under dense canopy, calmer in the homestead clearing, alive differently at night. Mining should sound like a pick cracking stone, landing on the same frame as the visible impact.

Pillar served: the approved forest look (chapter 31) and the pilot's job of proving the woodland feels like a real place. Loop fed: exploration and gathering (sound marks dense gathering woods vs. the safe home).

## What real rainforests sound like (research, sources in the journal)
- Daytime is dominated by insects (cicada drones and buzzes); birds take the quieter windows, strongest at dawn and dusk.
- At dusk a dense, piercing insect chorus takes over (crickets, katydids, cicadas), joined by frogs. Night is louder but less varied; frogs call from wet places and tree holes.
- Occasional distant mammal calls (howler-type) carry far; water drips and leaf patter sit close.
- Species split the soundscape by pitch and timing (the acoustic niche idea), which is why layering by frequency band works.
- Avatar's Pandora (style reference only): a "rainforest ten times over" with bioluminescent plants, fireflies, insect flybys and animal-like calls that resemble no real animal. Clarity first: ambience is softened so gameplay sounds stay readable. The Frontiers of Pandora game anchors most sounds to 3D emitters, scales layers by nearby tree count, and lowers fauna in rough conditions.

## Legal limit
No film or game audio is sampled, ripped or imitated. Every new sound is synthesised from numbers by `source/generate_jungle_audio.py` (original, no licence risk). No outside recordings are used. Logged in `studio/ASSET-LICENCES.md`.

## Layers
Looping beds (non-positional, stereo, seamless loops):
- Day insect bed: cicada-like swelling drones in 3 to 7 kHz bands.
- Night insect bed: katydid and cricket pulse trains, denser and brighter.
- Leaf wind: broad-leaf rustle with slow gusts and leaf crinkle.
- Night frog chorus: low pulsed croaks plus high tree-frog peeps.
- Night glow hum: very quiet glassy, slowly beating pad (the alien bioluminescent note).
- Existing licensed forest bed: kept underneath, slightly lower, switchable.

Randomised one-shots (3D positioned around the listener, pitch and volume varied, small voice pool):
- Day birds (whistles, trills, two-note calls), canopy height.
- Distant creature calls (low, formant-swept alien hoots), far away.
- Night creature calls (warbling glides and clicks).
- Canopy drips (water plinks and leaf patter), close, dense areas only.
- Insect flybys (short Doppler buzz).

Mining hit: four original stone/ore crack variants (transient, inharmonic ore ring, gravel tail), played at the pick's confirmed impact like the wood chop, positional, muted by M.

## Zones and mixing
Zone weights come from the camera position, updated about ten times a second and smoothed over about two seconds so changes crossfade:
- Density: counted from nearby trees (canopy giants, harvest and young Thaelun, background canopy). Dense areas get the loudest, thickest mix and the most drips and birds.
- Clearing: the homestead area is quieter, with fewer one-shots; inside the house everything is low-passed and lowered (existing shelter rule).
- Water: data hook for frog boost near water. The pilot scene has no water, so this stays inactive (stated honestly).
- Day/night: the N toggle crossfades day and night layers over about three seconds. M mutes everything, including one-shots.
Starting volumes (decibels, tuned by ear later) are in `data/jungle_ambience.json` in the pilot.

## Budget
About 6 looping players plus up to 8 one-shot voices; files are short WAV loops (no file over 5 MB, total under 25 MB). Audio work is negligible against the RTX 4060 frame budget; no GPU cost.

## Done means
Files generated with a completion marker; ambience nodes present; zone volumes differ as specified in a scripted walk (dense > edge > clearing > interior); day/night swap changes layer weights; M silences beds and one-shots; mining sound plays at pick impact; all existing gathering tests still pass. Quality is judged only by Tyler listening.

## Out of scope
Real weather, rain events, creatures that react to the player, music.
