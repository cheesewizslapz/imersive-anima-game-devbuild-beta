# Alien-world sound design: how the pros do it, and our golden sound set (2026-10-27)

Research only. Nothing was downloaded, installed or bought. Every method here is **untested in our engine** until it passes in Godot.
Builds on `docs/research/2026-10-19-alien-jungle-soundscape.md` (legal sourcing, rainforest time-of-day, layer recipe, Godot nodes). This file does not repeat that one; read both.

Tags: **SOURCED** = a page I opened says it (named in brackets). **INFERRED** = my judgement from those pages.

## Why the pilot "doesn't sound like anything" (INFERRED)

The pilot has one forest ambience file, one CC0 chop, and ten Kenney impact sounds (`anima-visual-pilot/assets/audio/`). That is one flat bed and generic hits. Nothing is placed in 3D, nothing is ours, and nothing says "alien". Every team below did three things we have not done yet:
1. Recorded or chose **real** sources, then changed them just enough to be unfamiliar.
2. Put most of the world in **3D emitters**, not one loop.
3. Gave each creature a **voice with emotions**, not one roar.

**Forest feel (Tyler, 2026-10-27): "deep and alive", with touches of "wet, soft, ringing".** Every forest sound below is judged against those words. Part 1B covers his follow-up: areas and danger need their own sounds.

Canon fit: ch11 says water, foliage, stone and distant creatures carry navigation; enemy signatures need a "distinctive preparatory sound followed by a spatial impact"; work and speech stay clear under music. `TARGET.md` sound pillars: the world leads, music follows; every threat is sound plus sight.

---

## Part 1. The golden reference sound set (homestead + forest)

Goal: one small set Tyler can hear and approve. It becomes the "this is our world" reference that every later sound is matched against. Rough first, labelled stand-ins, then tweak while Tyler listens.

### The 13 items

| # | Item | Variations | How to make it (free) | Where the idea comes from |
|---|---|---|---|---|
| 1 | Forest day bed | 2 stereo layers, 60-180 s, different lengths | Layer A: CC0 forest/insect air (Sonniss bundle already on PC, or Freesound CC0). Layer B: "alien air" = a short slice of a bird or insect call run through Audacity Paulstretch (time resolution above 2 s smears it into a texture), very quiet. Cut 350 Hz-2 kHz out of both so work and speech stay clear. | Paulstretch (Audacity manual); mid cut (Designing Sound); "ethereal" harmonizer layer (Frontiers, prior doc) |
| 2 | Forest spot emitters | 3 kinds | Stream, leaf rustle, glow-plant hum. 3D, inaudible past about 20-40 m. | Prior doc; Frontiers: almost all ambience is 3D emitters |
| 3 | Creature call A: small canopy critter | 8 | Tyler's own voice (chirps, clicks, tongue pops) pitched up 5-12 semitones, plus a bird slice through a granular plugin. | Planet of Lana and Fe used the designer's voice (prior doc); Burtt: alter real sound until unrecognised |
| 4 | Creature call B: mid-size grazer | 8 | Slowed human snores and hums, pitched down 5-8 semitones, plus a CC0 large-mammal layer. Give it 4 moods: calm, curious, alarmed, content. | Frontiers Zakru: slowed team snores plus elephant; Randy Thom: vocals need several emotions |
| 5 | Creature call C: distant threat | 6 calls + 1 wind-up + 1 impact | Rock-scrape "voice" (two thin concave/convex stones as a chamber, scrape with a third) or breath blown through a tube into thick liquid. Add a small "threat" layer at 4-6 kHz. Wind-up must always come before the hit. | Rock creatures (Thomas Rex Beverly); yoghurt-tube breaths and 4-6 kHz threat layer (Returnal); ch11 tell + spatial impact |
| 6 | Farm animal A | 6 | CC0 real farm animal, formant/pitch shifted a little (2-3 semitones) plus one quiet alien layer from item 3 or 4, so it is familiar but "off". | Burtt "alter it just enough"; Dune "believable, not fantastic" |
| 7 | Farm animal B | 6 | Same method, different base animal and a different alien layer. | As above |
| 8 | Axe on wood | 6 hits + 1 "tree falls" | Layers: transient crack + wood body + short dark tail + a few CC0 chip/debris ticks. Last hit gets a bigger body and a creak. | Impact layering (Violet Recording); Avatar hometree from real tree recordings scaled up (Mix) |
| 9 | Pick on stone | 6 hits + 1 "breaks" | Transient clink + stone body + pebble scatter. Add a faint resonant ring: canon names "stone resonance" as a navigation sound. | ch11; Beverly rock resonance |
| 10 | Footsteps: grass/soil | 8 | CC0 or self-recorded (shoe on a tray of soil and leaves). | Variation pools (sources below) |
| 11 | Footsteps: wood (porch, floor) | 8 | Record on a real wooden floor at home. | — |
| 12 | Footsteps: stone path | 8 | Record on a paving slab with grit. Dune added sand and grit to everything. | Dune Foley (Below the Line) |
| 13 | UI reward ("gathered" / "item gained") | 3 (small, medium, rare) | A short rising 2-3 note figure on the homeland's instrument (hand chime, struck stone, plucked string). Same loudness as other UI. Rare = one extra note, not louder. | INFERRED from vendor guidance (low-quality source, see Part 3) |

Total: about 80 short files. Cost: free (own recordings, CC0, tools already free).

### Step-by-step plan

1. **Brief (15 min with Tyler).** Tap-to-answer questions: which farm animals exist in the homestead canon; which instrument belongs to the starting homeland (ch11 says each homeland has a small vocabulary); how scary the forest threat should be at the start. Do not guess these.
2. **Gather sources (1 session).** Use what is on the PC first: the Sonniss GDC bundle and Kenney impacts. Fill gaps from Freesound with the licence filter on CC0 only. Record Tyler's own voice and household objects (phone recorder is fine for a first pass). Log every outside file in `studio/ASSET-LICENCES.md`.
3. **Build in Audacity (free).** One project per item. Layers on separate tracks. Pitch/slow, Paulstretch for textures, EQ to match layers, then a light glue (compressor or ReaPlugs ReaComp). Export WAV for one-shots, Ogg for beds (prior doc).
4. **Make variations.** Not copies with random pitch only. Cut different takes, swap one layer per variant. Pitch randomisation sits on top in Godot.
5. **Level-match.** Beds quietest, spots in the middle, gameplay hits and threat tells on top. Use the prior doc's starting target (about -24 LUFS integrated, peaks at or under -1 dBTP) until we measure our own.
6. **Put it in a listening room in Godot.** A tiny test scene: a clearing, a porch, a stone path, a tree, a rock, two animals, one threat emitter at 30 m. Buses and nodes as in Part 5.
7. **A/B with Tyler.** Play the pilot's current sound, then the golden set, same 60-second walk. Tyler marks each item: keep / redo / cut. Redo only what he flags.
8. **Lock it.** Approved files become the reference. Write the decision in `studio/DECISION-LOG.md`; future sounds are compared against this set.

Definition of done: Tyler says the forest sounds deep, alive and alien, he can tell the three creatures apart with eyes closed, the threat wind-up is heard before the hit, the forest hushes before the predator shows (Part 1B), and the chop and pick feel good to repeat 20 times.

Two items added for Part 1B:

| # | Item | Variations | How to make it |
|---|---|---|---|
| 14 | Wildlife alarm burst | 4 | Small birds or critters taking off: wing flaps (cloth or a book fanned near the mic) plus 2-3 short alarm chirps from item 3, played from the flock's position. |
| 15 | "Something good is near" cue | 1 loop + 1 discovery | A soft 3D chime or hum on the treasure or friendly creature itself, in the homeland instrument's key. Discovery version = a short phrase that sits in tune with the music. |

---

## Part 1B. Zones, danger and "something is near" (Tyler follow-up, 2026-10-27)

Tyler: "different areas need certain sounds as well, like if it's getting dangerous or something's close, good or bad."

### What the forest words mean in sound (INFERRED)
- **Deep**: low drone, distant big creatures, low wind. This layer never goes away.
- **Alive**: many small 3D critters and one-shots all around.
- **Wet**: drips, a stream, frogs, leaf patter.
- **Soft**: highs rolled off. Designing Sound says dense forests should roll off highs heavily.
- **Ringing**: glow-plant tones and stone resonance (canon ch11 names "stone resonance").

Danger recipe (INFERRED): when a predator comes near, take away **alive** and **ringing** first. Keep **deep**. The forest goes quiet and low before the hunter is seen. Frontiers does the same: insects "go silent when they sense threat".

### How shipped games do it

**Each area has its own wildlife (SOURCED).**
- Ghost of Tsushima: the dense south has "the lushest biophony with regards to birdsong", the wetlands bring "a lot more amphibians", and the snowy north has sparse birdsong plus subtle EQ for snow (A Sound Effect).
- Ghost's system lets the team "control what species play when, where, and how often". Hand-placed emitters are kept for missions (A Sound Effect).
- Zelda (Breath of the Wild / Tears of the Kingdom, from a GDC recap): terrain tags mark indoor/outdoor, near water and near forest. Forests and walls absorb or block sound, and reverb is worked out from nearby walls. Even music echoes off canyon walls (A Sound Effect).

**Danger: wildlife goes quiet or raises the alarm (SOURCED).**
- Avatar: Frontiers of Pandora: insects change pattern as you approach or go silent at threat. After gunfire, animals panic and come back slowly, with distant layers recovering first. Animals also go quiet near alien machines (A Sound Effect).
- Hunt: Showdown: barking dogs, the "frantic whinnying" of a hurt horse, and crows taking off all warn players. "If you hear crows taking off... another player caused it" (Florian Füsslin, PlayStation Blog).
- Hunt: silence is a cue too. Quiet in the middle of a fight feels like "It is too quiet to be true!" (Füsslin).
- Hunt: sounds must be "readable to the player": what it is, where it is, and whether it is dangerous (PlayStation Blog).
- Red Dead Redemption 2: I found no developer source on its wildlife reacting to predators. No RDR2 claims are used.

**Music and mix shift near danger (SOURCED).**
- Ghost of Tsushima: when sneaking into an enemy camp, the team "bring down the Foley and ambience a bit" so music tension leads. When combat music rises, combat sounds come forward. Global "mix states" balance sound, music and dialogue (A Sound Effect).
- Frontiers: mix snapshots named Exploration, PreCombat, Combat and PostCombat (A Sound Effect). PreCombat is our "something's close" state.
- Vertical layering = music split into layers that play in sync and fade in and out. It changes intensity without cutting the piece into segments (Game Developer, Winifred Phillips GDC 2021 recap).
- Breath of the Wild changes its combat theme by enemy strength. This came only from a fan video essay found in search results, so treat it as unconfirmed.

**Good things nearby (SOURCED).**
- Ghost of Tsushima: a bird (the black-naped oriole) guides you to objectives and collectibles. Foxes' "howls and yips from afar" act as a beacon to shrines. Biwa strumming leads to storytellers (A Sound Effect).
- Ghost: the guiding wind used a bamboo flute so it would "stand out amongst the environmental wind" without sounding magical (A Sound Effect).
- Sackboy: a short success melody plays on each collectible in "a separate vertical layer that merged harmonically" with the music. Players learn it fast (Game Developer).
- Lesson (INFERRED): good things get a **creature or instrument voice from the world**, in tune with the music. Bad things take sound **away**, then add a wind-up.

### Our three states (INFERRED starting design, untested)

| State | Trigger | Ambience | Music | Visual twin (required) |
|---|---|---|---|---|
| Calm | No hostile within 40 m | All five layers (deep, alive, wet, soft, ringing) | Explore layer only, or silence | Critters visible and moving |
| Something's close | Hostile within 40 m, or hostile aware of player | Over about 3 s: alive layer down to roughly -18 dB, ringing off, critter spawns stop, one alarm burst (item 14) from the side the threat is on | Tension layer fades in (synced stem) | Birds visibly fly up, small creatures hide, grass moves where the predator is |
| Danger | Hostile attacking | Ambience ducked under Threat bus | Switch to combat clip on the next bar | Enemy wind-up animation plus wind-up sound, then impact |

Calm returns when the threat has been gone for about 8 s. Critters come back nearest last. Frontiers brings distant layers back first. Use different on and off distances, for example 40 m to enter and 50 m to leave, so the state does not flicker at the edge.

Good-thing cue: item 15 plays on the object (3D, `max_distance` about 15 m) and always matches a visual glow or shimmer. Never play it as a flat 2D sound with no source.

### Building it in Godot 4.7 (names checked against the stable docs; confirm in the 4.7.2 editor)
- **Zones:** one Area3D per area (homestead, forest edge, deep forest, grove). SOURCED: `audio_bus_override` + `audio_bus_name` send sounds inside to that area's bus. `reverb_bus_enabled`, `reverb_bus_name`, `reverb_bus_amount` and `reverb_bus_uniformity` add reverb. The audio streams tutorial says Area3D sends "dry and wet audio to separate buses". AudioStreamPlayer3D `area_mask` picks which areas apply. INFERRED: a small zone script on `body_entered` fades that area's bed layers in, and the old area's out.
- **Layered ambience bed:** SOURCED: `AudioStreamSynchronized` plays up to 32 sub-streams in sync. `set_sync_stream_volume(index, db)` sets each one's volume. Use one stream per forest word (deep, alive, wet, soft, ringing). The doc does not say whether changes apply mid-playback, so test that first. Fallback: one AudioStreamPlayer per layer, faded with a Tween.
- **Layered music:** SOURCED: `AudioStreamInteractive` holds clips (explore, tension, combat) with `add_transition()`. `TRANSITION_FROM_TIME_NEXT_BAR` and `FADE_CROSS` / `FADE_AUTOMATIC` are available, plus optional filler clips. Switch at runtime with `get_stream_playback().switch_to_clip_by_name(...)`; `switch_to_clip_by_name` exists on `AudioStreamPlaybackInteractive`, but the docs show no full example. Combine both: a Synchronized stream inside each clip for intensity layers, and Interactive for big state changes (the hybrid Phillips describes).
- **Threat value:** INFERRED: one script computes `threat = 1 - clamp(nearest_hostile_distance / 40.0, 0, 1)`, raised by the enemy's aware state. Each frame it drives the critter spawn rate (multiply by `1 - threat`), the alive-layer volume, and the tension stem volume (`linear_to_db`). It also sets the calm/close/danger state with the on and off distances above.
- **Ducking:** SOURCED: `AudioEffectCompressor.sidechain` set to the Threat bus lowers Ambience and Music while wind-ups and impacts play. Add a second one keyed to Voice for speech.
- **Alarm bursts:** play item 14 on an AudioStreamPlayer3D at the flock's real position, so the sound carries direction (Hunt-style).

### Keeping it readable under canon ("a sound cue supplements, never replaces, a visual cue")
- SOURCED: canon ch11 requires both. TARGET pillar 2: every threat is sound plus sight.
- Every audio state change above has a visual twin in the table. If a feature has no visual twin, it does not ship (INFERRED rule).
- Music is mood, not the warning. The warning is the enemy's own wind-up sound plus its wind-up animation (INFERRED, from ch11's "preparatory sound followed by a spatial impact").
- Keep important cues few. Returnal's team found "less than 5 are enough to saturate" understanding (A Sound Effect). Give alarm, wind-up and impact the top priority; ambience always yields.
- Keep the threat sound family consistent everywhere (Returnal: core gameplay sounds stay "strong and consistent"). Area changes alter the bed, never the meaning of a danger sound.
- Accessibility (INFERRED, builds on ch11's subtitle rule): offer optional on-screen captions for alarms and wind-ups, with a direction arrow, for players who cannot hear them.
- Test: play once muted and once with eyes closed. Both runs must still show "something's close". Tyler checks this in the playtest.

---

## Part 2. How sound designers built alien worlds

### Star Wars (Ben Burtt)
- SOURCED: Chewbacca came from animals: "Bears, walruses, dogs, and lions (but mostly bears)" (CDM).
- SOURCED: Ewok speech was "layered, re-edited versions of Tibetan, Mongolian, and Nepali" recordings (CDM).
- SOURCED: R2-D2 mixed an ARP 2600 synth with water pipes, whistles and human voice; a TIE fighter is an altered elephant call (CDM).
- SOURCED: Burtt says "organic real world sounds are much more successful" at selling a creature; listeners hear "complexity and depth" (KJZZ, 2025).
- Lesson (INFERRED): start real, then hide the source. Pure synth sounds fake on creatures.

### Avatar (2009 film)
- SOURCED: Banshee and leonopteryx voices mixed original and library birds, animals and dinosaurs (Mix).
- SOURCED: The viperwolf was hyena + coyote + snake hiss (Mix).
- SOURCED: The falling hometree used real tree-felling recordings and roots twisted under a fallen eucalyptus, then made bigger in Pro Tools (Mix).
- SOURCED: Cameron's rule: "Clarity is king" (Mix). Effects only when they drive story or set place.

### Avatar: Frontiers of Pandora (game)
- SOURCED: Almost every ambient sound is a 3D emitter, not a looping bed. Thousands of light "seeds" in the world; only the nearest become live emitters. Example: only the five plants nearest the player play rain (A Sound Effect).
- SOURCED: Insects change pattern as the player nears, or go silent at threat. After gunfire, animals panic and come back slowly; distant layers recover first. Rain lowers the fauna budget so animals seem to shelter (A Sound Effect).
- SOURCED: The Zakru snore = elephant and large-mammal content plus slowed team snores; each Zakru breathes at its own rhythm, and its breath drives tent creaks and grass rustles (A Sound Effect).
- SOURCED: Playtesters found ambience "too bright and realistic", so ambient layers were down-mixed while gameplay sounds kept full detail (A Sound Effect).
- SOURCED: Mix snapshots (Exploration, PreCombat, Combat, PostCombat) move the emitter budget and bus focus (A Sound Effect).
- SOURCED numbers: ~25 wind layers in one region; ~50 foley surfaces; ~9,000 plant sounds; 24 biomes (A Sound Effect).
- Lesson (INFERRED): we cannot match the size, but we can copy the structure: 3D emitters near the player, wildlife that reacts, and a quieter, softer ambience than "real".

### Dune (2021 film)
- SOURCED: Villeneuve wanted "a very believable science fiction universe", not Star Wars-style fantasy (Below the Line).
- SOURCED: The worm voice had to be "the driest sound on the planet". Processed lion, tiger and elephant roars were too wet, so the team used dry brush bristles and twisted dry branches (Below the Line).
- SOURCED: Microphones buried in Death Valley dunes and struck; the dune resonance became the groans of the thing below (Below the Line).
- SOURCED: Core scaling trick: record the nearest real thing, then scale up and slow down. "We could turn a bird into a dinosaur" (Theo Green, Below the Line).
- SOURCED: Foley put grit into door hinges so sand seems to get into everything (Below the Line).
- Lesson (INFERRED): pick texture words for each place (Dune: "dry"). Tyler chose ours for the forest: "deep and alive", with touches of "wet, soft, ringing".

### No Man's Sky
- SOURCED: Only "creature vocals and background fauna" were procedural; most audio is original recordings (A Sound Effect, Paul Weir).
- SOURCED: VocAlien is a modelled vocal tract run in Wwise. Ambience is built from original weather and nature recordings, switched by biome, weather, caves, water and nearness to trees (A Sound Effect).
- SOURCED: Distance-based voice limiting keeps the nearest sounds (A Sound Effect).
- SOURCED: Vehicles came from everyday machines: contact mics on Weir's car, a desk fan plus an air conditioner for the hovercraft (A Sound Effect).
- Lesson (INFERRED): procedural creature voices are expensive and risky; recorded-and-processed is the right first route for us.

### Returnal (alien planet)
- SOURCED: Big-creature breaths: "blowing air into yoghurt through plastic tubing" (Ash Read, A Sound Effect).
- SOURCED: Large creatures: "resonate the low mids and then the high mids for more 'air'"; small creatures: resonate higher (Ash Read).
- SOURCED: Blend layers into one creature: fix clashing breaths, retime to a real breathing rate, match pitch, then light EQ, modulation, and global distortion plus convolution to glue (Peter Hanson).
- SOURCED: Voice tricks: gargling water, popping candy, fist in the mouth (Peter Hanson).
- SOURCED: Threat layer on each projectile focused on "4kHz – 6kHz", where hearing is most sensitive (Lewis Everest).
- SOURCED: Every enemy sound had a priority; higher ones duck lower ones. "less than 5 are enough to saturate" understanding (Loic Couthier).
- SOURCED: Goal: avoid "comfortable sound design stereotypes" but stay believable (Couthier).

### Creature voice method, from several designers
- SOURCED: Creature vocals "need to have some of the characteristics of a language", and not "always hitting the same note" (Randy Thom, Sound Ideas).
- SOURCED: The source must carry the emotion; size "can be cheated" by processing. The Revenant bear took "at least five species" (Randy Thom).
- SOURCED: Rock "creatures": two thin concave and convex rocks form a resonating chamber; scrape with a third (Mohs 5-7). Copy real animal call shapes (elephant, loon, crane) by performing the rocks. "the perfect sound was in the performance" (Thomas Rex Beverly, A Sound Effect).
- SOURCED: Minecraft's first sounds were homemade: a water hose for spiders, pitched gunshots for creepers, the composer's own flu voice for zombies (Twenty Thousand Hertz via Shore Fire).
- Lesson (INFERRED): a solo developer with a phone recorder, his own voice, rocks and water can make convincing alien creatures. Performance matters more than gear.

### Subnautica
- Not found. I searched for a primary interview on Subnautica's creature sounds and found only fan and student pages. No claims from Subnautica are used here.

---

## Part 3. A living ambience, and satisfying work sounds

### Layers (adds to the prior doc's recipe)
- SOURCED: Build ambience as layers at different distances, "a block away and behind that hill" (Designing Sound).
- SOURCED: Ambience should "blend into the background and not mask any important in game sounds". Cutting about 350 Hz-2 kHz often stops ambience competing; tame bass so later impacts still hit (Designing Sound).
- SOURCED: Space sounds in a "pleasing, but apparently random manner"; "Less is, more often than not, more" (Designing Sound).
- SOURCED: Dense places like forests: roll off highs heavily; reflective places (quarries) stay brighter. Use a short slap delay to suggest nearby walls; EQ the delay for wood vs glass (Designing Sound).
- SOURCED: Returnal culls ambient voices outside their hearing radius so busy fights free up voices (A Sound Effect).
- Day/night, weather and wildlife reactions: see Frontiers above and the prior doc's rainforest table.
- Interiors (INFERRED for Godot): an Area3D on the farmhouse and barn that routes sounds to a small-room reverb bus; the outdoor bed drops 6-10 dB inside. Canon ch11 asks for occlusion on interior transitions without muffling dialogue.

### Mixing so speech and threats stay clear
- SOURCED: Priority ducking (Returnal), mix snapshots (Frontiers), and ambience down-mixed below gameplay (Frontiers).
- SOURCED: Godot's compressor has a `sidechain` bus setting for ducking, which games use to lower music and effects under voice (Godot docs).
- Canon dialogue priority (ch11): cinematic → main story → nearby conversation → work exchange → companion → barks.

### Gathering and work sounds
- SOURCED: Build hits from layers: a short bright transient "the ear something to latch onto", a mid body, an optional 30-60 Hz sub, and a tail (Violet Recording).
- SOURCED: For games, keep hits short and the tail short, because long tails tire the ear on repeated hits; glue layers with bus compression "to glue, not to squash" (Violet Recording).
- SOURCED: Frequent sounds "can sound painfully repetitive very quickly"; small random pitch shifts help and "can improve game feel" (Game Developer). A semitone is a ratio of about 1.06.
- SOURCED: Harder impacts sound higher pitched (Game Developer). INFERRED: a charged or final swing can use a slightly higher, bigger variant.
- SOURCED: Wildlife hush near loud work in Frontiers (gunfire case). INFERRED: chopping should quiet nearby small critters for a few seconds, then they return. This makes work feel like it touches the world.
- INFERRED reward pattern: hit, hit, hit, then a distinct "finish" sound (tree falls, rock splits) and a soft reward chime when the item lands in the pack. Three steps: effort, result, reward.
- Reward chime: I only found vendor pages (Morphic) on why rising tones feel like reward. They say rising pitch "reads as progress" and a reward much louder than other UI "feels pasted on". Treat as opinion, not evidence.

---

## Part 4. Making it for free

### Tools (each checked on its own page)
| Tool | What it is for | Licence or terms as the page states |
|---|---|---|
| Audacity | Edit, layer, pitch, Paulstretch, export | "free for everyone", open source; supports VST3 plugins. Page does not name the licence. |
| Audacity Paulstretch | Stretch a call into an alien texture | Built-in effect. Time resolution above 2 s smears audio into a texture. |
| ReaPlugs | Free compressor, EQ, delay, gate, FFT tools for any host | "Freely usable". VST, Windows. ReaVerb and ReaPitch are not listed. |
| REAPER | Full audio workstation | 60-day evaluation with "full functionality". Then $60 discounted licence (personal use or under $20k yearly revenue). **Paid: ask Tyler, not before 2026-10-30.** |
| Surge XT | Synth with 700+ wavetables and 27 effect types, for alien drones and textures | Open source on GitHub; page does not name the licence. VST3/CLAP. |
| Vital (Basic) | Wavetable synth | Basic tier is free with "The full synth with all features". EULA not read; check it before shipping sounds made with it. |
| jsfxr (sfxr.me) | Fast placeholder UI blips and pickups | "Unrestricted commercial use" listed; source under the UNLICENSE. Retro tone, so placeholder only. |
| Oi Grandad v2 | Granular plugin for turning calls into swarms and shimmer | "100% free and open-source", VST3, Windows. Licence not named on the page I read; check GitHub. |

Not used yet: other free granular plugins (Granulate, Phasereplicant, GRNi Lite) appeared only in search results; not checked.

### Free sound sources
| Source | Licence as the page states | Use |
|---|---|---|
| Kenney | "public domain licensed (CC0)"; "Attribution is not required"; commercial use fine | Impacts, UI |
| Sonniss GDC bundle | Commercial use in games; no attribution; may not supply the sounds "as sound effects" (no redistribution); AI training "expressly prohibited" | Beds, animals, foley; already on PC |
| Freesound | CC0: do what you want, but not claim authorship. CC-BY: credit the creator. CC-BY-NC: no money, so **never use NC**. Search page has a licence filter | Gap-filling; filter to CC0 first, CC-BY only with a credits line |
| Own recordings | Ours | Creature voices, footsteps, farm work |

Remember the prior doc's rule: changing a copyrighted film or game sound does not make it ours.

---

## Part 5. Godot 4.7 setup for the golden set

Checked against the Godot "stable" docs; confirm each name in the 4.7.2 editor.

**Buses (INFERRED layout):** Master ← Music, Voice, UI, SFX (Work, Footsteps, Creatures, Threat), Ambience (Bed, Spots). Reverb buses: Forest (long, dark), Interior (short). Put a compressor on Ambience and on Music with `sidechain` set to Voice, and a second one keyed to Threat, so speech and tells push the world down.
- SOURCED: routing goes from right to left; effects apply in order; Godot disables a silent bus after a few seconds; sound is inaudible around -60 to -80 dB (Godot audio buses doc).

**AudioStreamRandomizer** (one per pool):
- SOURCED: `playback_mode` = `PLAYBACK_RANDOM_NO_REPEATS` (default), `random_pitch_semitones`, `random_volume_offset_db` (3.0 means ±3 dB), per-stream `weight` (Godot docs).
- Starting values (INFERRED, tune by ear): chops and picks 1 semitone, ±2 dB; footsteps 0.8 semitone, ±1.5 dB; creature calls 1.5 semitones; UI reward 0 (rewards should be recognised, not varied). Give the "finish" sounds their own pool.

**AudioStreamPlayer3D:**
- SOURCED defaults: `attenuation_model` inverse distance, `unit_size` 10, `max_distance` 0 (off), `attenuation_filter_cutoff_hz` 5000 (20500 disables), `attenuation_filter_db` -24, `max_polyphony` 1, `area_mask` picks which Area3D reverb applies (Godot docs).
- Starting values (INFERRED): set `max_distance` on every ambient spot (20-40 m) so far ones cost nothing; `max_polyphony` 3-4 on the axe and pick so fast swings overlap; leave the distance filter on so far creatures sound muffled.

**Area3D reverb zones:**
- SOURCED: `reverb_bus_enabled`, `reverb_bus_name`, `reverb_bus_amount` (0-1), `reverb_bus_uniformity` (0-1), `audio_bus_override` (Godot docs).
- Use: one Area3D over the forest (Forest reverb, amount ~0.3), one inside each building (Interior reverb).

**Threat tell (canon):** wind-up sound on the enemy's AudioStreamPlayer3D at the start of the attack animation, impact at the hit frame, and the visual tell always present. Sound never replaces sight.

---

## Open points for Tyler (not resolved here)
- Which farm animals and which starting-homeland instrument? Canon names the rule (a small vocabulary per homeland) but I did not find the specific list for the homestead.
- Forest texture words: **decided by Tyler 2026-10-27** as "deep and alive" with touches of "wet, soft, ringing". Record this in `studio/DECISION-LOG.md`.
- Threat distances (40 m to enter, 50 m to leave, 8 s calm-down) are guesses. Tune them in the playtest.
- REAPER is paid after 60 days. Audacity covers the golden set; REAPER only if Audacity becomes the bottleneck.

## Sources (pages actually opened)
- A Sound Effect, "Avatar: Frontiers of Pandora" game audio: https://www.asoundeffect.com/avatar-frontiers-of-pandora-game-audio/
- A Sound Effect, No Man's Sky procedural audio (Paul Weir): https://www.asoundeffect.com/no-mans-sky-sound-procedural-audio/
- A Sound Effect, Returnal game audio: https://www.asoundeffect.com/returnal-game-audio/
- A Sound Effect, "Why rocks rock for creature sound design" (Thomas Rex Beverly): https://www.asoundeffect.com/why-rocks-rock-for-creature-sound-design-with-thomas-rex-beverly/
- A Sound Effect, creature voice tutorial (outline only; no technique claims used): https://asoundeffect.com/creature-voice-tutorial
- A Sound Effect, creature sound roundtable (intro only; no claims used): https://www.asoundeffect.com/creature-sound-effects-roundtable
- Below the Line, Dune with Mark Mangini and Theo Green: https://mande.net/btl/crafts/sound/dune-mangini-green
- Mix, Avatar (2009) sound: https://www.mixonline.com/?p=66163
- Designing Sound, Avatar featurette post (no technique claims used): https://designingsound.org/2010/01/29/avatar-creating-the-world-of-pandora-sound-design-and-score
- Designing Sound, "Creating the spaces of ambience": https://designingsound.org/2012/12/29/creating-the-spaces-of-ambience/
- CDM, Star Wars and sound design: https://cdm.link/2005/05/25/star-wars-and-sound-design/
- KJZZ, Ben Burtt interview (2025): https://www.kjzz.org/the-show/2025-02-24/meet-the-oscar-winning-sound-designer-behind-iconic-noises-like-the-star-wars-light-saber
- Sound Ideas, Randy Thom, "Designing creature vocals part 1": https://sound-ideas.com/blogs/sound-ideas/designing-creature-vocals-part-1
- Shore Fire Media, Twenty Thousand Hertz on Minecraft: https://shorefire.com/releases/entry/twenty-thousand-hertz-reveals-how-the-music-sounds-of-minecraft-were-made
- Game Developer, "The power of pitch shifting": https://gamedeveloper.com/audio/the-power-of-pitch-shifting
- Game Developer, next-level creature sound design (summary only; no claims used): https://www.gamedeveloper.com/audio/video-next-level-creature-sound-design
- Violet Recording, how to make impact sounds: https://violetrecording.com/how-to-make-impact-sounds/
- Audacity: https://www.audacityteam.org/ and Paulstretch manual: https://manual.audacityteam.org/man/paulstretch.html
- REAPER purchase terms: https://www.reaper.fm/purchase.php ; ReaPlugs: https://www.reaper.fm/reaplugs/
- Vital: https://vital.audio/
- Surge XT: https://surge-synthesizer.github.io/
- jsfxr: https://sfxr.me/
- Synth Anatomy, Oi Grandad v2: https://synthanatomy.com/2024/06/oi-grandad-v2-free-granular-synthesizer.html
- Sonniss GDC bundle licence: https://www.sonniss.com/gdc-bundle-license/
- Kenney support (licence): https://kenney.nl/support
- Freesound FAQ (licences): https://freesound.org/help/faq/
- Godot docs: AudioStreamRandomizer https://docs.godotengine.org/en/stable/classes/class_audiostreamrandomizer.html ; AudioStreamPlayer3D https://docs.godotengine.org/en/stable/classes/class_audiostreamplayer3d.html ; Area3D https://docs.godotengine.org/en/stable/classes/class_area3d.html ; AudioEffectCompressor https://docs.godotengine.org/en/stable/classes/class_audioeffectcompressor.html ; Audio buses https://docs.godotengine.org/en/stable/tutorials/audio/audio_buses.html

Added for Part 1B (zones and danger):
- A Sound Effect, Ghost of Tsushima sound: https://www.asoundeffect.com/ghost-of-tsushima-sound/
- A Sound Effect, Zelda game sound design (GDC recap): https://www.asoundeffect.com/zelda-game-sound-design/
- PlayStation Blog, "Listen Closely" Hunt: Showdown sound design: https://blog.playstation.com/?p=221483
- 80.lv, Crytek on the sound design of Hunt: Showdown: https://80.lv/articles/crytek-on-the-sound-design-of-hunt-showdown
- Game Developer, hybrid horizontal/vertical music structure (Winifred Phillips, GDC 2021): https://www.gamedeveloper.com/game-platforms/hybrid-horizontal-vertical-structure-for-game-music-composers-from-spyder-to-sackboy-gdc-2021-
- Godot docs: AudioStreamInteractive https://docs.godotengine.org/en/stable/classes/class_audiostreaminteractive.html ; AudioStreamPlaybackInteractive https://docs.godotengine.org/en/stable/classes/class_audiostreamplaybackinteractive.html ; AudioStreamSynchronized https://docs.godotengine.org/en/stable/classes/class_audiostreamsynchronized.html ; Audio streams tutorial https://docs.godotengine.org/en/stable/tutorials/audio/audio_streams.html
- Not found: a developer source for Red Dead Redemption 2 wildlife reactions. Breath of the Wild's threat-scaled combat music came from search-result text only (fan video essay); unconfirmed.

Morphic reward-sound claims came from search-result text only (page not opened); they are marked as opinion above.
Could not open (blocked or timed out): Audiokinetic No Man's Sky Q&A and Wwise ambience blog, StarWars.com Burtt interview, NPR Burtt transcript, Twinfinite New World, Minecraft Legends dev diary.
