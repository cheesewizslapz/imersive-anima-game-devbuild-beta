# Monsters, roaming bosses, the home dome and base defence: the plan (v1, Oct 12, 2026)

A plan for a sit-down review, not a build. Every piece has an ID (T, M, B, G, D, A, S, L, Q) so Tyler can approve it piece by piece, for example "yes T1-T4, M0, B1, S0-S7; change Q3". Nothing here is built yet. Every number is a starting point that lives in a data file, never in code.

Pictures: `pictures/threat_map.png` (the game's own hub map with the dome, the rings, the boss loops and the camps) and `pictures/scale_and_telegraphs.png` (who stands how tall, and what the attack warnings look like). Draft boss loops on real ground: `data/boss_loops_draft.json`. Example data records for the lock-ins: `data/lockin_examples.json`.

**At a glance**
- **The dome:** a home dome (150 m radius at the clearing) that no monster enters. Difficulty rings run outward from its edge, matching the real ground: jungle, then floodplain and river, then the plateau.
- **Monsters:** one family per biome. Eight new concepts sit under one look rule: dark core, hot glow, the warning in the body first.
- **Bosses:** two roaming bosses now, a third later:
  - B1 walks a 2.4 km loop around home through the woods;
  - B2 walks the river bend;
  - B3, later, drifts on the plateau.
  - Each fight has readable ground warnings, a poise bar, a phase 2 at half health and a top-of-screen bar. Bosses scale up when you're Gorran.
- **Base defence:** the dome grows with a construction skill and ward pylons. Sieges come later, and never delete what you built.
- **Cheapest proof first:** S0 to S7 need no new art (measure, dome, rings, warnings, attackable animals, a stand-in boss, then Tyler plays it), so the feel is judged before any model is made.
- **To start, approve:** T1 to T7, M0, B0 and B1, S0 to S7, the lock-ins L1 to L9, and answers (or the defaults) for Q1 to Q6.

## Page 0. Where things stand today (checked in the v3 code, Oct 11 late)

- **Monsters in the world:** two kinds, from life_v3's ambient spawner (`scripts/ambient/ambient_monster.gd`, numbers in `data/life/monsters.json`).
  - The **shardfang** is a quick 2.2 m crystal wolf-like stalker with 120 HP.
  - The **bramblejaw** is a heavy two-legged thorn brute, 5.2 m tall and 9 m long, with 260 HP.
  - They live in 108 zones. 104 small "roam" zones (55 m in radius) sit in six rings 180 to 640 m from the garage; 4 big far zones sit 700 to 1,070 m out.
  - At most 8 are alive at once (raised from 2 on Oct 11). They come back 45 s (shardfang) or 90 s (bramblejaw) after dying.
- **How a monster fights today:** it roams, notices you at 20 to 22 m and roars. It chases, rears back for 0.75 to 1.1 s, then strikes by distance and angle, and recovers. Hit, it flinches; under 20 to 25% health it flees. It dies, comes back later, and leaves a flying god-mode player alone.
- **The two characters:**

  | | Height | Health | Light hit | Reach | Big move |
  |---|---|---|---|---|---|
  | Korvax | 2.05 m | 220 HP | 14 to 16 | 2.6 to 2.9 m | |
  | Gorran | 8 m | 900 HP | 45 to 50 | 9 m | heavy ends in a slam: 110 damage across 11 m |

  Knocked out, you wake at the clearing with full health and nothing lost.
- **Home today:** nothing guards it.
  - Monsters keep 150 m from the garage when they appear, but nothing stops a chase. The nearest zone lets a monster roam to 110 m from the clearing and chase you to **66 m from it**.
  - The 8 zones of the first ring (180 m from the garage) overlap a 150 m dome and its 10 m margin.
  - The clearing's own life is all within about 45 m of the clearing and is not attackable: 3 pets, 2 cleaner bots, 4 flyer flocks, 4 critter herds, 5 beast groups, the mossback giant and 3 visitors. The Sparring Grounds' 8 targets, 42 m out, are the only things near home meant to be hit.
- **The ground:** measured from the habitat grid.
  - **0 to 500 m:** 93 to 99% glowcanopy jungle.
  - **About 650 m:** floodplain jungle starts.
  - **868 m:** the Lumen River's nearest bend, to the south-west.
  - **About 1,000 m:** Veilstep Plateau's mistwood starts, up by the falls to the north-east.
- **Not built:** the dome, the bosses and the monsters_v4 models. The three helpers for them stopped at setup; their folders hold only setup files.
- **Look check:** the two current monsters read colourful and friendly more than fierce: bright teal, magenta and lime with yellow crystals. That's fine for the common and young tiers. "Fierce" needs its own look rule (M0).
- **Frame rate:** not yet checked on Tyler's laptop's graphics card. That check is S0.
- **Combat-feel report** (research_wow `REPORT.md` v1, landed tonight): it proposes targeting, a hotbar, a global cooldown, enemy cast bars, interrupts, a poise bar for bosses, nameplates and threat. This plan's monsters and bosses are shaped to plug into it (B0, L3) rather than invent a second combat system.

---

## Page 1. The world's threat map (T)

See `pictures/threat_map.png`.

**T1. The home dome (safe).**
- A safe zone centred on the clearing (Godot x 0, z 26), radius 150 m (decided Oct 11: about 300 m across).
- It covers the garage, the clearing, the gazebo, the Sparring Grounds and the mossback's glade.
- Inside it:
  - no monster appears, enters or attacks;
  - nothing wild is attackable;
  - a monster chasing you turns back at the edge and goes back to roaming.
- The Sparring Grounds keep working as a training area.

**T2. Rings of difficulty.** Measured from the dome's edge, so they move out when the dome grows. Each ring has a tier number (0 to 3), and one table scales health, damage, notice range and group size by tier.

| Ring (at the start) | Ground | Who lives there | Tier |
|---|---|---|---|
| 0. Edge woods (150 to 300 m) | glowcanopy jungle | young monsters only (0.7 size, half health and damage), alone, slow to notice (14 m), give up a chase 30 m from the dome | 0 |
| 1. Deep glowcanopy (300 to 650 m) | glowcanopy jungle, the glade | normal jungle monsters, pairs; the woods boss's loop runs here (390 m) | 1 |
| 2. Floodplain and river (650 to 1,100 m) | floodplain jungle, river banks, sandbars | the river family, packs of 3; the river boss's loop | 2 |
| 3. Plateau and far shores (1,100 m+) | Veilstep mistwood, the oxbow lakes | elites (gold-trimmed health bar); the plateau boss later | 3 |

- **Goal:** a monster within a minute's walk of the dome edge (S3 tests it). For scale, from the clearing Korvax runs to the edge in 22 s and to the woods boss's loop in 57 s; Gorran takes 14 s and 36 s.

**T3. Monster families, one per biome.**
- Each family has 2 or 3 members (common, brute, elite) that share a look: palette, material and glow colour (designs on page 2).
- **Hub:**
  - **Jungle:** glowcanopy.
  - **River:** floodplain, banks and water.
  - **Plateau:** mistwood.
- **Other regions:**
  - **Canyon:** Hollowmaw.
  - **Snow:** Skyspine.
  - **Desert:** Sefarrun.
- The ring sets how tough a monster is; the biome sets which family it comes from. Today's shardfang joins the jungle family as its common member, and the bramblejaw stays as the jungle and plateau brute.

**T4. Day and night.**
- **Day:**
  - Monsters roam slower, and some sleep: a curled idle you can walk past quietly, which is a hook for sneaking later.
  - Grazers, travellers and fishers are out.
- **Dusk:** a horn-like boss roar rolls across the hub, and the bosses' loops wake up.
- **Night:**
  - **Numbers:** 2 more monsters may be alive, and they notice you from 30% farther.
  - **Who comes out:** the night-only kinds, such as the jungle's lure dropper; the plateau strider's slits turn magenta.
  - **The dome:** monsters may prowl along its edge where you can see them from inside, for show only; they never cross.

**T5. How many alive at once vs the frame budget.** Proposed defaults, to be confirmed by S0's measurement:
- **Ordinary monsters:**
  - At most 5 by day and 7 at night within 150 m of you; the hard ceiling stays at 8, today's number.
  - A pack counts each member.
  - They animate fully within 100 m; past that, their animation pauses.
- **Bosses:**
  - 2 are alive at all times. Far away, each is only a point moving along its loop, so it takes no drawing time.
  - Its body and animation load within 250 m, and the full fight brain runs within 150 m.
- **Attack warnings:** one simple shape each, at most 6 at once.
- **Rough size:** a monster is 5k to 12k triangles with one animation player and a light script tick, and a boss up to 18k. That is small next to the 70 animation players already running at the clearing, but only S0 can say for sure.

**T6. Respawn rules.**

| What | Comes back after | Where |
|---|---|---|
| common or young | 2 min | elsewhere in its zone, out of sight, 60 m or more from you |
| brute | 4 min | same |
| elite | 10 min | same |
| boss | 15 min | the far side of its loop, announced by a distant roar if you are within 500 m |

- **A quiet spell:** clear an area (every monster within 150 m) and no new monster appears there for 5 minutes, so it feels like you made a difference.
- **Knocked out or left behind:** if you are knocked out or leave, monsters walk back to roaming at full health.

**T7. Spawns that feel natural.** Today's rule stays: new life grows in over 1.2 s, behind the camera or 95 m or more away. On top of it, you meet signs before you meet the monster:
- distant calls from monsters within 120 m (sound from the right direction);
- flyers scattering from the canopy when a boss is near;
- a lair prop per family (a nest of bark, a bone pile) where they rest by day;
- clawed "rubbing trees" on boss loops;
- footprints leading to lairs (later).

Monsters also walk in from the treeline toward their roam spot instead of standing up out of nothing, and ordinary monsters stay clear of a passing boss: the woods go quiet near it.

---

## Page 2. Monster design brief (M)

**M0. The fierce-in-bright-toon look rule.** Every new monster follows it.
- **Dark core, hot glow:** body masses in deep, dark tones (ink-navy, bruise-violet, char-green, near-black bark), with small hot accents on eyes, mouths, wounds and weak points (magenta, acid lime, ember orange, cyan). Keep colours saturated: fierce comes from contrast and shape, never from grey mud.
- **Shape:** hooks and triangles (claws, hooked jaws, spikes), asymmetry (one huge limb, a broken antler), and "too many" of one thing (eyes, legs, mouths), yet one clear silhouette at 50 m.
- **Proportions:** change them, don't just add parts. A kit animal with parts added still reads as the kit animal, which was fauna_v3's own weak spot.
- **The warning lives in the body first:** before every attack the glow brightens and the body rears, coils or crouches. The ground marker comes second (shapes in `pictures/scale_and_telegraphs.png`).
- **Weak point:** one per monster, glowing in the family colour. Hitting it deals double damage and staggers faster.
- **Look tags:** flat colours with glow, thicker ink outline (3 to 4 on brutes and bosses), 10 materials at most, monsters up to 12k triangles and bosses up to 18k.
- **Clips:** idle, walk, run, roar, attack(s), hit, stagger, death.
- **Original only:** the mood of dark fantasy, never anyone's boss, creature, name or silhouette.

**Eight new concepts.** Working ids only; names come later. Warning times are the wind-up before the hit lands.

**M1. `jungle_husk_bull`: jungle brute, ring 1 and out.**
- **Body:** 2.6 m at the shoulder, 4.5 m long. A front-heavy charger with small hind legs. Its head is a hollow bark helm, like a hooded skull, with one huge eye glowing deep inside, and a ragged mantle of vines and thorns hangs over its hump.
- **Colours:** char-green bark, bone helm edges, acid-lime eye and hump seams, magenta sap.
- **Behaviour:** grazes on glowing fungus by day (head down: it notices you only at 12 m) and patrols at night.
- **Attacks:**
  - **Charge:** paws the ground three times, throwing lime sparks (1.4 s); a 3 x 16 m lane fills, then it charges. If it hits a tree or rock, it is stunned for 2.5 s.
  - **Helm toss:** lowers its head (0.9 s); a 100 degree cone, 3.5 m.
  - **Stomp, if you are behind it:** rears (1.0 s); a 4 m disc.
- **Weak point:** the eye, open only while it is stunned.
- **Loot hook:** helm plate.
- **Body route:** cheap. The kit bull rig, with the helm and mantle changing the outline.

**M2. `jungle_lure_dropper`: jungle night elite.**
- **Body:** 3.2 m tall and very thin, with six limbs. Too-long forearms fold like blades under a hood of bark plates, and a glowing lure dangles from its brow.
- **Colours:** bruise-violet and black, bone blades, a magenta lure and four magenta eyes.
- **Behaviour:** by day it sleeps hugging a trunk 6 to 10 m up; only the dim lure shows, a hint for sharp eyes. At night it hunts from trunk to trunk.
- **Attacks:**
  - **Drop:** the lure swings over you and a 3 m disc fills under you (1.2 s); it drops onto the spot.
  - **Blade sweep:** rears both blades (0.8 s); a 120 degree cone, 3.2 m.
  - **Climb away:** after 2 hits it leaps back up a trunk and drops again (twice per fight at most).
- **Weak point:** the lure. Hit it during the drop and it falls stunned for 2 s.
- **Loot hook:** lure bulb, a lamp part.
- **Body route:** medium. The characters' humanoid rig stretched, extra arms as rigid parts. The cheap version drops from above without real climbing.

**M3. `river_bank_lurker`: river brute and ambusher.**
- **Body:** 3.2 m wide, 1 m tall. A flat shell-backed ambusher with two huge serrated pincers and a fringe of river weed. Buried, only a row of 8 eyestalks shows, looking like reeds.
- **Colours:** deep teal shell, navy plates, cyan eyestalk tips, coral-pink pincer edges.
- **Attacks:**
  - **Burst:** the eyestalks turn to you and glow (0.8 s); a 4 m disc fills in front, then it bursts out with a snap. It triggers within 8 m.
  - **Crush:** one pincer rises and opens (1.1 s); a 50 degree cone, 3.5 m, heavy.
  - **Dig:** at half health it digs in (2 s) and comes up again 10 s later within 15 m. A moving mud bulge shows where.
- **Weak point:** a heavy hit during the burst flips it over, and its glowing underside takes double for 3 s.
- **Loot hook:** eyestalk lens, weed-shell plate.
- **Body route:** medium. A custom rig; it is mostly rigid parts.

**M4. `river_skimmer`: river common, in packs of 3 to 5.**
- **Body:** 1.7 m tall. A small body slung between six long needle legs, with a hooked beak; the leader has an orange crest.
- **Colours:** ink-navy, with lime glow stripes down the legs.
- **Behaviour:** skates on the river and the shallows and circles you. Only one darts in at a time while the others feint, so a pack stays readable.
- **Attacks:**
  - **Dart stab:** crouches (0.6 s); a 4 m lane.
  - **Spit:** hisses (0.8 s); a 5 m cone, slows you for 2 s.
- **Weakness:** any heavy hit kills one, and when the leader dies the rest scatter.
- **Loot hook:** needle leg.
- **Body route:** medium. Six simple two-bone legs walked in code; it walks on the river using the habitat's water height.

**M5. `plateau_mist_strider`: plateau elite, tall and eerie.**
- **Body:** 4.6 m tall on four stilt legs, with a long drooping neck and a smooth pale mask-face with three glowing slits. It sways as it walks.
- **Colours:** misty lilac-grey, dark joints, a bone mask, violet slits that turn magenta at night.
- **Behaviour:** walks silent loops in the mist. When it "sees" you, it slowly turns its head first: the creepiest moment.
- **Attacks:**
  - **Stilt stomp:** lifts a leg high (1.1 s); a 2.5 m disc where it will land.
  - **Two-step:** two discs fill one after the other.
  - **Wail:** the mask splits open, glowing inside (1.3 s); a 40 degree cone 12 m long that staggers.
- **Weak point:** its legs and mask. Three hits on one leg and it collapses for 3 s, bringing the mask (double damage) down to Korvax's reach; Gorran can reach the mask any time.
- **Loot hook:** mask shard.
- **Body route:** medium. A custom stilt rig, or a kit deer rig stretched until it stops reading as a deer.

**M6. `canyon_slate_gnasher`: canyon brute (Hollowmaw).**
- **Body:** 2.8 m tall. A boulder of layered violet and teal schist plates, like the canyon walls, that uncurls into a wide maw of glowing crystal teeth.
- **Behaviour:** rests curled on ledges, looking like scenery.
- **Attacks:**
  - **Roll:** the plate seams glow (1.0 s); a 2.5 m lane down the slope, then it rolls, bouncing off walls.
  - **Maw clamp:** uncurls (0.9 s); a 70 degree cone, 3 m.
- **Weakness:** curled, it takes only a quarter of the damage. Stone hits (Gorran's element) crack its plates for the rest of the fight.
- **Loot hook:** crystal tooth, schist plate.
- **Body route:** cheap. Mostly rigid plates, and the roll is a turn in code.
- **Needs:** a habitat grid for Hollowmaw.

**M7. `snow_frostbloom`: snow ambush elite (Skyspine).**
- **Body:** 3.5 m tall. A giant ice flower on a stem of knotted roots that it walks on slowly; the bloom of frozen petals hides a toothed mouth.
- **Colours:** cyan-white petals, a navy stem, a magenta glowing throat.
- **Behaviour:** stands still among the summit crystals and unfurls when you pass within 10 m.
- **Attacks:**
  - **Petal volley:** five thin lanes fan out and fill (1.0 s).
  - **Bloom snap:** the bloom bends over you (1.2 s); a 3 m disc.
  - **Whiteout:** in a snowstorm it vanishes and reappears nearby.
- **Weak point:** the stem. A heavy hit low down snaps it, and the bloom falls, stunned for 3 s.
- **Loot hook:** frost petal.
- **Body route:** cheap to medium. A few bone chains.
- **Needs:** a habitat grid for Skyspine.

**M8. `desert_sail_stalker`: desert elite (Sefarrun).**
- **Body:** 5 m tall on long legs, with a 4 m fin-sail of stretched membrane on its back (an echo of Sefarrun's boat sails) and a thin glass-like beak.
- **Colours:** sand-rose with dark violet stripes; the sail glows coral, then white-hot.
- **Behaviour:** drifts under the dunes with only the sail cutting through the sand.
- **Attacks:**
  - **Sail charge:** a moving line of churned sand runs at you (2 s), then a 4 m disc fills in the last 0.8 s and it erupts.
  - **Glass spit:** rears its beak (1.0 s); a disc fills at your spot and leaves a hot puddle for 4 s.
  - **Sail flare:** the sail flashes (1.0 s); a 60 degree cone, 10 m, that blinds and staggers.
- **Weak point:** the sail. Four hits on it and it can't dive for 15 s.
- **Loot hook:** sail membrane, glass beak.
- **Body route:** medium to expensive. A custom rig with sail bones, plus the sand-dive trick.
- **Needs:** a habitat grid for Sefarrun.

**Existing two:**
- **Shardfang:** the jungle family's common member. A **young** version for ring 0 is the shardfang at 0.7 size with half numbers: no new art.
- **Bramblejaw:** the brute. An optional fierce recolour pass (darker body, hotter thorns) is in S9.

**Loot hooks (all of them):** fixed materials and trophies per kind, never random gear (Tyler's no-random-gear rule). For now, a small "+1 helm plate" message and a hunt log; crafting uses them later.

---

## Page 3. Bosses (B) and fighting at 8 m (G)

**B0. Rules every boss shares.**
- **The loop:**
  - Always alive (2 in the hub), walking a long loop of waypoints from data at about 1.4 m/s.
  - It stops at its rubbing trees and never comes within 80 m of the dome, a camp or the Sparring Grounds.
  - Its live skull dot is on the M map.
- **Notice:** within 35 m (45 at night), or when hit.
- **Roar:** about 3 s. Birds scatter, the camera nudges, and the boss bar slides in.
- **The boss bar:**
  - Top centre: the working name, a long bar in the family's colour inside a dark frame, and a notch at 50%.
  - A thin poise (stagger) meter and a cast line naming the attack ("Crown slam") sit under it.
  - It hides when the fight ends.
- **Attacks:**
  - 3 in phase 1 (a quick one, a big one, a signature one), and a 4th in phase 2.
  - Each has a body warning plus a ground marker that fills over 1.2 to 2.0 s; the hit lands when it is full.
  - Then a 1 to 2 s recovery: your opening.
- **Each attack is an enemy cast** in the combat-feel report's sense:
  - its name shows as a cast line under the boss bar;
  - light hits no longer cancel it (the report's Q6);
  - the attacks marked interruptible can be stopped by an interrupt or a weak-point hit.
- **Stagger (the report's "poise" bar):** heavy hits and weak-point hits fill it. When it is full, the boss drops (kneels or flips) for 3 s and takes 1.5x damage. Each later fill needs 30% more. Bosses ignore stuns; poise replaces them.
- **Phase 2 at 50%:**
  - A short roar that pushes you back 6 m, and a new look (a core opens, eyes blaze).
  - 20% faster, wind-ups 15% shorter (never under 1.0 s for big moves), and the 4th attack.
- **Gives up:**
  - **When:** if you get 80 m away from where the fight began, fly (god mode), are knocked out or step into the dome.
  - **Then:** it walks back to its loop, healing, and can't be hurt on the way (the report's "evade").
- **Death:**
  - A big burst (the armoury's ground slam effect, plus motes in the family colour), and the bar reads "defeated".
  - A first-defeat trophy goes in the hunt log.
  - The body stays 20 s, then sinks.
  - It comes back 15 min later.
- **Never:** attacks NPCs, pets or anything inside the dome or a camp ward.

**Lore hook:** the hub's violet cracks are energy leaking in from other worlds, and the bosses are things those cracks have grown through. Their weak points glow with the same violet.

**B1. `boss_woods_a`: the woods boss.**
- **The loop:** 2.4 km around home, 390 m out, all of it on dry, level ground. It crosses the west trail near (-372, 85) and the east trail near (358, -86), about 29 min a lap. The draft is in `data/boss_loops_draft.json`.
- **Body:**
  - 8.5 m tall, hunched to 7 m: a gaunt forest giant of near-black bark split by glowing violet cracks.
  - One arm has long hooked talons; the other is a huge club of roots that drags a furrow behind it.
  - A crown of pale antlers, broken on one side, with ember tips. Its ribcage stands open on a glowing magenta core.
- **Roar:** the cracks flare and sparks burst from the antler tips.
- **Phase 1:**
  - **Root-club sweep:** the glow runs down the club (1.4 s); a 160 degree cone, 9 m, knockback 10.
  - **Crown slam:** rears up with both arms high (1.8 s); a 7 m disc at your spot. It leaves a cracked violet ring that hurts for 3 s.
  - **Talon lunge:** crouches (1.0 s); a 3 x 14 m lane.
- **Phase 2:** the cracks split wider and the core opens. It adds **Root eruption**: 4 discs of 2.5 m fill one after another along your path, 0.8 s each, then roots burst up and hold you for 1 s.
- **Stagger:** it drops to one knee, bringing the core down to 2 m, within Korvax's reach.
- **Death:** the cracks go dark one by one, the core rises and bursts into violet motes, and a ring of glowing mushrooms marks the spot for 15 min.
- **Numbers vs Korvax:**
  - 1,800 HP. Korvax deals about 35 damage a second while swinging; if he swings half the time and dodges the rest, the fight lasts about 100 s.
  - Hits of 28 to 45, so about 5 big hits knock him out.
- **Body route:** cheap. It is a humanoid, so it can use the characters' own rig at 8.5 m (Gorran's proven pipeline) and borrow its animations:

  | Move | Animation from the library |
  |---|---|
  | walk | Zombie_Walk_Fwd_Loop |
  | sweep | Melee_Hook |
  | slam | Sword_Heavy_Combo |
  | lunge | Sword_Dash |
  | kneel | Idle_Shield_Break |
  | death | Death01 |

**B2. `boss_river_a`: the river boss.**
- **The loop:** 2.0 km on the near Lumen River bend (678 to 1,112 m out), along the bank and back through the floodplain. Draft in data; 7% of the path is steep and needs hand-tuning in S10.
- **Body:**
  - 14 m long and 3 m tall at the raised head: a low armoured river serpent with six pairs of jointed legs.
  - Its split jaw opens in four petals over rings of glowing teeth, a row of lamp-eyes runs along its back, and weed trails from its plates.
  - Deep teal plates edged in black, cyan eyes, a coral jaw.
- **Behaviour:** the only boss that crosses water (it swims between the banks).
- **Roar:** rears up its front third, opens the jaw petals, and lights its back-eyes head to tail.
- **Phase 1:**
  - **Lunge bite:** coils into an S (1.0 s); a 2.5 x 12 m lane.
  - **Tail flail:** the tail glows (1.2 s); a 270 degree ring behind and beside it.
  - **Coil crush:** circles you fast while a ring marker shows the circle it will close (1.6 s); roll out across the marker's edge.
- **Phase 2:** all its eyes open, and it adds **Burrow surge**: it dives into mud or water, a ripple line tracks you for 2 s, then a 5 m disc fills in 0.8 s and it erupts under you.
- **Stagger:** it flips onto its side for 3 s, showing its glowing underbelly (double damage).
- **Death:** it thrashes and curls, its eyes go out tail-first, and it sinks with a burst of spray and glowing weed.
- **Numbers:** 2,200 HP, hits of 26 to 40.
- **Body route:** medium to expensive. A chain rig (fauna_v3's river eel already has one, with a travelling wave) and legs stepped in code. The cheaper fallback is a four-legged river beast on a kit rig, but it would be less fierce.

**B3. `boss_plateau_a`: later.**
- **The loop:** 1.6 km on Veilstep Plateau, 1.2 to 1.6 km out.
- **Body:**
  - A 7 m figure floating 1 to 2 m up: layered pale membranes like torn sails over a lantern ribcage, many thin folded arms, and a face of clustered violet eyes.
  - At night its inner lantern shows from far away, like a landmark.
- **Attacks:**
  - **Shriek:** arcs ripple out (1.4 s); a 50 degree cone, 15 m.
  - **Lantern drops:** 3 marked discs fill (1.5 s), then the orbs burst.
  - **Arm rake:** the folded arms open (1.0 s); a 140 degree cone, 6 m.
- **Phase 2:** it splits into 3. Two copies pop on one hit; the real one has the brighter lantern.
- **Weak point:** the lantern.
- **Body route:** cheap. Floating needs no walk cycle; the membranes and arms are short swaying chains.

**How a fight reads at 8 m, playing Gorran (G):**
- **G1. Size classes.**
  - A character record says "normal" or "giant", so code never checks Gorran by name.
  - Monsters under a third of a giant's height (the shardfang is 1.2 m tall) don't start fights with him. They scatter when he comes within 25 m, unless they're a pack of 3 or more, which harass his ankles: the jungle scatters when the giant walks.
- **G2. Footstep quake.** Gorran's steps stagger small monsters within 4 m, with no damage, through the normal hit contract: "every step a quake", made real.
- **G3. Bosses are built at his size.**
  - B1 (8.5 m) and B3 (7 m) stand eye to eye with Gorran, so he exchanges blows while Korvax fights at the ankles and knees.
  - B2 is long and low (14 m long, 3 m tall), so against Gorran it fights by coiling and rearing up at him.
  - Weak points sit where both can reach them at the right moment: 2 m when the boss kneels or flips, 6 to 8 m (chest or core) for Gorran.
- **G4. Scaling to the fighter.**
  - Against a giant, a boss gets 2x health, 4x damage, and 1.3x reach and marker size. Otherwise Gorran's 9 m reach could poke it from outside every attack.
  - Gorran deals about 55 to 62 damage a second when swinging, so with 2x health the fight lasts about 2 minutes, about the same as Korvax's. Five big hits still knock either one out.
  - Switch character mid-fight (K) and the boss keeps its health fraction and rescales.
- **G5. Readable from the giant's camera** (it sits 4x farther back):
  - markers get thicker outlines and an edge arrow when off-screen;
  - slam shake fades with distance;
  - the boss bar is the main readout at both sizes.

---

## Page 4. Base defence loop (D)

**D1. The dome, as you see it** (mock described; see S2):
- **Inside:** you barely see it, just a faint hexagon shimmer like heat haze when you are within 15 m of the edge, teal near the ground fading to violet higher up (the hub's own glow colours).
- **The seam:** a thin glowing line runs where it meets the ground and wraps around tree trunks.
- **Crossing:** a soft chime and a short message: "Entering home dome" or "Leaving home dome: wild area".
- **At night:** a little brighter.
- **Outside:** it reads as a soft glassy wall when you look back at it.
- **Load on the frame:** one draw call, no shadows. It must not hide the sky.

**D2. Structures that extend it: ward pylons.**
- A carved stone-and-metal pylon with the garage door's teal and violet glow strips. Each one projects its own bubble.
- The safe area becomes all the bubbles together, overlapping like soap bubbles, not one perfect sphere.
- A pylon must touch the existing safe area, so the dome grows outward step by step and can't jump to random spots.
- **Bubble size by rank** (Tyler's E to S ladder): E 40 m, D 55 m, C 70 m, B 90 m, A 110 m, S 140 m (placeholders).
- **Other structure ideas** (later, same record format):
  - an outpost camp with a bed: a wake-up point plus a small ward;
  - a watchtower that shows monster dots within 300 m on the map;
  - a lure lamp that draws monsters to a spot, for hunting;
  - a crystal ward that pulses and stuns monsters within 10 m every 6 s;
  - root snares;
  - a turret the cleaner bots maintain.

**D3. The construction skill hook.**
- **A skill in the game:** it levels by building in the game; first builds of a kind give more.
- **Skill levels feed two tables:**
  - the home dome's radius: 150 m at level 1, 200 m at level 5, 250 m at level 10, 320 m at level 20, then +5 m a level;
  - the pylon rank you can build.
- **Growth slows on purpose:** the home dome's own growth flattens past about 400 m so wild woods remain. The skill itself never stops levelling, and later levels improve pylons instead.
- Levels and the dome never shrink (levels are never taken away).
- **One small interface:** `safe_zones.add_zone(record)`, `set_radius(id, r)` and a `zones_changed` signal, so a later build mode just calls it.

**D4. Waves and sieges, later.** Ideas only, to test after the basics feel right.
- **Edge night:**
  - On some nights, or after a big new structure ("the woods noticed"), a horn sounds at dusk.
  - Three waves come at the newest pylon, then a leader elite.
  - The pylon has a charge bar; drained, it goes dark until dawn and its bubble shrinks back for the night. Nothing is ever deleted.
- **Boss at the door:** now and then a boss's loop bends to the dome edge and it roars at the shimmer. It's a set piece: no damage, a reminder that it's out there.
- **Defence pieces:** the D2 extras (crystal ward, snares, turret) become useful.
- **Rewards:** fixed trophies and materials, plus construction XP.

**D5. How pets and NPCs stay safe.**
- **Inside the dome:** nothing hostile ever gets in.
- **Camps outside** (Traveller's fire, Scout's lookout, Fisher camp): each gets a 25 m ward that monsters treat like the dome.
- **NPCs:** never a target for attacks, anywhere. Walkers on the trails step aside and fade out if a boss passes within 40 m.
- **During a siege** (later): pets run inside to the pit, the cleaner bots go to their dock, and the visitors go to the gazebo.

---

## Page 5. Everything attackable (A)

Decided Oct 11: peaceful wild animals can be hit, flee, can die and come back.

**A1. Who can be hit:**
- **Yes:** ambient creatures outside the dome: waders, grazers (lumadeer, lanternback), foragers (tuskmole), night crawlers, and flyers only when low enough to reach.
- **No:**
  - fish, until a fishing feature exists;
  - NPCs, anywhere;
  - the clearing's pets, bots, herds, beasts, mossback and visitors;
  - anything inside the dome or a camp ward.
- **Already their own thing:** the Sparring Grounds' targets.

**A2. How they react:**
- **When hit:** a flinch and a flash. The whole group flees away from the attacker at 1.3x run speed for 8 s, and a small health bar shows once hurt.
- **Toughness:**

  | Size | Health | Examples |
  |---|---|---|
  | small | 20 HP: 1 to 2 light hits | crawlers, reedwader |
  | medium | 60 HP | lumadeer, tuskmole |
  | large | 300 HP | lanternback |

- **Fighting back:** large ones may answer once when cornered, with a telegraphed tail swing for small damage. They never start a fight.

**A3. Death:** they topple and fade, with a puff of petals and sparks in the creature's glow colour. No gore.

**A4. Coming back:** the spawner refills as it does today, but that kind is held back for 5 min within 150 m of where it fell, so hunting a valley makes it quiet for a while.

**A5. Nothing to gain (default):** killing peaceful animals gives nothing, so there's no reason to grind them. A hunting skill with fixed materials can come later (Q8).

**A6. What stays protected is a test, not a promise:** a check fails if any clearing life, NPC or pet is ever in the attack-target group.

---

## Page 6. Build order with test slices (S)

Each slice ends with a pass/fail check (the game's own tests plus `tests/run_all.sh` passing), a time estimate for one Claude helper, and what it opens up. The times lean cautious: the stopped dome helper was given about 90 min for most of S1 to S5 together, and fauna_v3 made 13 models in one run.

| Slice | What | Pass / fail check | Time | Opens |
|---|---|---|---|---|
| **S0** | Measure the frame rate (F3) on Tyler's laptop: at the clearing, then at a monster zone with 0, 4 and 8 monsters forced in (a small debug setting added for this) | 60+ FPS at the clearing with today's life; a number per extra monster written down | 20 min + 5 min of Tyler at the PC | real caps instead of guesses (T5) |
| **S1** | Safe zones as data: home zone 150 m. No spawns inside (+10 m), a chase turns back at the edge, no attacks while you're inside, nothing attackable inside. Move the 8 first-ring zones to 215 m or more from the clearing | `test_dome`: inside/outside checks; a 10-minute simulated walk with 0 spawns inside; a chase stops at the edge; the life_v3 rule test updated to "outside the dome" | 45 min | everything else |
| **S2** | The dome look and crossing chime | a 640x360 picture of the edge from inside and outside; frame time no worse than S0 within 2% | 40 min | Tyler judges the look |
| **S3** | Rings and tiers (data), young shardfang in ring 0, day and night caps | at every ring a monster turns up within 60 s of walking; caps never broken over a 20-minute tour; numbers read from data | 40 min | the difficulty curve |
| **S4** | Attack-warning kit: body glow + ground marker that fills, one attack-record format (L3), fitted to the two existing monsters; one pass with the combat-feel report's enemy-cast slice | every attack shows its marker 0.5 s or more before the hit; a stub player just inside the shape is hit and just outside is not; markers gone after | 60 min | bosses, all new monsters |
| **S5** | Wild animals attackable (page 5) | hit, then flee; enough hits, then death; replaced later; protected list never in the target group | 50 min | "everything attackable" done |
| **S6** | Woods boss B1 on a stand-in body (the bramblejaw scaled up and tinted, or the humanoid stand-in body at 8.5 m): loop, roar, 3 attacks + phase 2, stagger, boss bar, leash, respawn, skull dot | `test_bosses`: stays on dry land outside dome+80 m; notices a stub player; marker before every hit; hits through `take_hit`; staggers, enters phase 2, dies, comes back; leaves a flier alone; bar shows and hides | 1.5 to 2 h | the fight, felt before any art is made |
| **S7** | **Tyler plays it** (gate): S1 to S6 for 20 minutes as both characters | his answers: too easy or hard, warnings readable, dome edge feel, boss fun at 2 m and 8 m | 20 to 30 min of Tyler | permission to make art |
| **S8** | Monster art, round 1: 3 models (Q16 picks; default M1 husk bull, M3 bank lurker, M5 mist strider) with the M0 rule, plugged in by data | within the triangle limit, clips per contract, day and night previews, Tyler okays a contact sheet before they go in | 2 to 2.5 h | full hub families |
| **S9** | Woods boss B1's real model (humanoid rig, 8.5 m), plus the optional fierce recolour of the existing two | S6's tests still pass with the real model; look okayed | 2 h | boss 1 done |
| **S10** | River boss B2: model (chain rig) + swimming + burrow surge | S6's tests + it crosses water only at its crossing points; 0 steep stalls on its loop | 3 to 4 h | boss 2 done |
| **S11** | Construction hook: pylons as records, dome growth by skill level (placed with a debug key, no build menu yet) | placing a pylon record grows the safe area; monsters respect it; it survives a save and load; it never shrinks | 75 min | base building |
| **S12** | One "edge night" siege, only after Tyler says yes to D4 | waves arrive, a drained pylon dims and nothing is deleted, pets hide, rewards given | 2 h | base defence |
| **S13** | Region families: a habitat grid per region (the hub's spawner only knows the hub today) + one model each (M6, M7, M8) | spawns respect each region's ground; same tests as S3 | about 1.5 h per region | canyon, snow and desert life |

**Cheapest proof:** S0 to S7 use no new art. Tyler can feel the dome, the rings, the warnings and a boss fight within a single evening of helper time, then decide on the art.

**Cheap vs expensive routes:**

| Piece | Cheap | Expensive | Pick |
|---|---|---|---|
| Dome look | one see-through shell with a rim glow, a seam ring on the ground | a glow where the bubble cuts through terrain and trees, merging lobes, ripples when a monster touches it | cheap now; ripples later |
| Boss bodies | the characters' humanoid rig at 8.5 m (86 animations ready) | custom rigs with hand-keyed clips | B1 and B3 cheap; B2 medium |
| Monster bodies | kit animal rigs, reshaped | custom rigs | kit rigs, with proportions changed (M0) |
| Monster brains | today's monster script, reading a list of attacks from data | behaviour trees or animation state machines | extend today's script: one for monsters, one for bosses |
| Warnings | flat marker shapes laid on the ground heights, toon outline | projected decals that hug every bump, effects per attack | flat first; decals only if bumps hide markers |
| Natural spawns | fade-in out of sight (exists) + calls + lair props | footprints, walk-ins from the treeline along paths | calls and lairs first |
| Loot | fixed trophy or material per kind + hunt log | inventory and crafting | hunt log only |
| Sieges | one scripted night at one pylon | a planner that picks targets and sizes waves | scripted first |

**Lock-ins (fix these data formats now, before anything else is built on them):**
- **L1. Safe zones are a list of records**, never one radius constant: `{"id", "source": "home"|"structure:<id>"|"camp:<id>", "centre": [x, y, z], "radius", "kind": "home"|"ward"|"camp", "grows_with": "construction"|null}`.
- **L2. Structures are records too**, matching the Oct 11 base-building research: `{"id": stable text, "kind", "pos", "rot", "size", "tier", "settings": {}}` in a list, never objects only placed in a scene.
- **L3. Monster and boss attacks use the combat-feel report's ability record** (`name`, `move`, `cast`, `interruptible`, `cooldown`), plus two extra fields: `"telegraph": {"shape": "disc"|"cone"|"lane"|"ring"|"chain"|"track", "size", "fill_s"}` and `"phase"`.
  - The `move` part lives in `moves.json` like the players' moves (clip, duration, hits, reach, cone, damage, knockback, stagger).
  - `cast` is today's `windup_s`, and the marker's fill time equals it.
  - One record shape then covers players, monsters and bosses, so the report's ability runner can drive monsters later with no rewrite.
  - **One owner for the shared file:** S4 here and the report's slice 6 (enemy casts) both change the monster's wind-up in `ambient_monster.gd`. Build them as one pass, or S4 first with the cast fields already in the data.
- **L4. Numbers by family and tier, not by zone.** `families.json` says biome to kinds by day and night, `rings.json` says tier multipliers, and zones only say where.
- **L5. Bosses:** `{"id", "name", "model", "loop": [[x, z], ...], "speed", "notice_m", "leash_m", "attacks": [...], "phases": [{"below": 0.5, ...}], "stagger": {...}, "respawn_s", "by_size": {"giant": {"hp": 2, "damage": 4, "reach": 1.3}}}`.
- **L6. Stable text ids** for every kind, boss, zone and structure: saves, the hunt log and the map dots refer to them.
- **L7.** `"size_class": "normal"|"giant"` in each character record.
- **L8. The hit dictionary only gains optional fields** (`"attack_id"`, `"weak_point"`); nothing is renamed (the combat contract).
- **L9. Hunt log record:** `{"kind_id", "first_defeat", "defeats"}`, ready for the saved-game work.

---

## Page 7. Questions for Tyler (one list, with recommended defaults)

Already decided (Oct 11, not asked again): the dome is about 300 m across; monsters can't enter; peaceful wild animals can be hit, flee, die and come back.

Asked once in the combat-feel report and shared with this plan: its Q6 (enemy cast bars, and light hits no longer cancelling wind-ups). One answer covers monsters and bosses too.

1. **Bosses in the hub:** 2 now (the woods boss around home, the river boss on the floodplain), the plateau boss later? *Default: yes.*
2. **Boss comes back after:** 5, 15 or 60 minutes, or "at the next dusk"? *Default: 15 min.*
3. **Gorran vs bosses:** should a boss scale up when you fight it as Gorran (2x health, 4x damage), or should the giant crush it? *Default: scale, so both characters get a real fight.*
4. **Small monsters run from the giant** unless they're in a pack? *Default: yes.*
5. **Night is fiercer:** 2 more monsters, notice 30% farther, night-only kinds? *Default: yes.*
6. **Knock-outs stay gentle:** wake at the clearing, full health, nothing lost? *Default: yes.*
7. **Loot:** fixed trophies and materials only, with a hunt log and no random gear, used by crafting later? *Default: yes.*
8. **Peaceful animals give nothing** when killed, for now? *Default: yes; a hunting skill with materials can come later.*
9. **Construction skill:** levels from building in the game, or later from The System's real skill levels? *Default: in the game first; the hook allows both.*
10. **Dome growth slows past about 400 m** so wild woods remain, while the skill never stops? *Default: yes.*
11. **Sieges never destroy what you built**; a drained pylon only goes dark until dawn? *Default: yes.*
12. **Dome look:** barely visible except near the edge, or always visible? *Default: near the edge only.*
13. **Names:** plain working names ("Woods Boss") until you name them at a review? *Default: yes.*
14. **Order:** the hub's three families first, the canyon, snow and desert families after? *Default: yes.*
15. **The fierce look rule (M0):** dark core, hot glow, changed proportions, warnings in the body. Okay for all new monsters, with the existing two kept as the common and young tier? *Default: yes.*
16. **First three models:** which of M1 to M8? *Default: M1 husk bull, M3 bank lurker, M5 mist strider (one per hub family).*

---

*Sources: the v3 game code and data (`scripts/ambient/*`, `scripts/combat/*`, `scripts/sparring/*`, `data/life/*.json`, `data/combat/moves.json`, `data/characters/*.json`, `data/life_layout.json`, `data/map/hub_places.json`), the habitat grid measurements in `data/` here, tonight's briefs and helper notes, and Tyler's project docs (read only): the system leveling foundation (no random gear, levels never taken away, E to S ranks), base-building research (records in a list) and game-design research (hunt-style rares, dusk bosses).*
