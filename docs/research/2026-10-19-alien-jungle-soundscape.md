# Alien-jungle soundscape research (legal sourcing) — 2026-10-19

Summary for Immersive Anima's glowing jungle. Research only; nothing downloaded. Not legal advice.

## Key decisions this supports
- Modifying copyrighted film/game sounds does NOT make them usable (derivative works; sound-recording owners control altered versions). Recording NEW sounds that imitate a style is fine. Sources: US Copyright Office Circular 14, 17 U.S.C. §114, Canada Copyright Act s.18.
- Legal material: Sonniss GDC bundle already on Tyler's PC (royalty-free in games; no redistribution; AI/ML training prohibited), Freesound CC0 (filter to CC0; avoid NC), Kenney CC0, paid BOOM "Tropical Jungle" (~$139, check its real-time-tool clause first), own recordings/voice.

## How pros built alien jungles (techniques only)
- Avatar: Frontiers of Pandora: almost everything 3D-positional instead of flat loops; only nearby emitters play; insects hush as the player approaches; wildlife thins in heavy rain; "ethereal" layer = harmonizer + reverb on beds, slowed wind instruments; creatures blended from several animals plus slowed human sounds; "readability is king" (too-crisp recordings simplified).
- Planet of Lana: granular synthesis + spectral morphing of real birds to invent species; designer's own voice pitched for creatures; hidden choir; listening layers when the player stands still.
- Fe: no real birds at all to keep it magical; invented calls from the designer's voice.
- Jurassic Park: layered animals, slowed down for size.

## Real rainforest by time of day
| Time | Dominant |
|---|---|
| Dawn | Birds + loudest primates (howlers carry ~3 miles) |
| Midday | Thinner; steady insects |
| Dusk | Cicada wall, then frogs |
| Night | Insects and frogs |
Animals partition pitch (mammals low, birds mid, insects high). Frogs can chorus after first heavy rain.

## Layer recipe (starting points, untested)
- A. Beds: 2–3 stereo loops per time of day (insect air, distant canopy blur, wind), 60–180 s, different lengths. 2D.
- B. Spots: stream, waterfall, frog pond (night), glow-plant hum; 3D, inaudible past ~20–40 m.
- C. One-shots: 8–16 variations per species; spawn 15–60 m away, random direction, every 4–20 s; ±60 cents pitch, no repeat within 10 s, random timing offset.
- D. Reactions: insects hush near player, birds burst on loud noise, less wildlife in rain.
- Cut stand-out calls out of beds and play them as one-shots to hide loops.
- Loudness: −24 LUFS integrated as a safe default (PlayStation console spec), peaks ≤ −1 dBTP; ambience bus several dB under SFX.

## Godot 4 implementation
- AudioStreamPlayer3D (attenuation_model, unit_size, max_distance, attenuation_filter_cutoff_hz for distance muffling, max_polyphony, bus).
- AudioStreamRandomizer per species (random pitch/volume, PLAYBACK_RANDOM_NO_REPEATS) on a timer script.
- Area3D reverb buses for groves/caves.
- Day/night: AudioStreamSynchronized with per-stream volumes, or two players + Tween.
- AudioStreamPlaylist with shuffle to break bed loops. WAV for one-shots, Ogg for beds.
- Buses: Master → Ambience (Beds, Spots, OneShots) / SFX / Music / Reverb.

## Not verified
2009 film techniques; exact frequency bands; a PC loudness standard; Wild Ambience licence; BOOM Section 3 scope; Kenney ambience coverage.

## Sources
asoundeffect.com (Avatar: Frontiers of Pandora audio; Planet of Lana audio); GDC 2024 "Everything is Connected: Ambient Sound in Avatar: Frontiers of Pandora"; ea.com "The Sound of Fe"; btlnews.com (Jurassic Park); Audiokinetic blogs (Yonder ambience, Wwise ambience systems, mastering/loudness); MIT Press Reader (Krause, biophony); JCU research online (soundscape studies); SPbU (Vietnam bird/insect partition); wildambience.com (Borneo soundscapes); NPR (howler monkeys); Game Developer (Eon Altar ambience system); CRI blog (Atom Craft ambience); copyright.gov Circular 14; law.cornell.edu 17 USC 114; laws-lois.justice.gc.ca Copyright Act; freesound.org FAQ; gdc.sonniss.com and sonniss.com/gdc-bundle-license; kenney.nl/support; boomlibrary.com licence; bigfishaudio.com Tropical Jungle; Godot docs (AudioStreamPlayer3D, AudioStreamRandomizer, AudioStreamSynchronized, AudioStreamPlaylist, AudioStreamInteractive, Area3D, audio streams, importing audio).

Neutrality and leak scan: clean.
