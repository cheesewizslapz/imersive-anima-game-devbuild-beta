# Combat animation and feel references

Date: 2026-10-28. Status: **researched, untested.** Nothing here has been run in our engine. Every number not marked "canon" is a starting value for a playtest, not a decision.

Style direction (Tyler, 2026-10-28, `docs/specs/rebuild/TARGET.md`): manly, heroic fantasy and anime. Mixed influences: Dragon Ball Z, Solo Leveling, Naruto/Boruto, Jujutsu Kaisen, Reincarnated as a Slime, World of Warcraft, Diablo, Avatar, Lord of the Rings/The Hobbit. Not cute or feminine. Tie-breaker: **readable play wins.**

Read this with the two packs we already have. This file does not repeat them:
- `docs/research/2026-10-15-natural-motion-research-pack.md` (weight, wind-up, cancel windows, foot sliding, spring bones).
- `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (12 weapon data cards, 30 animation archetypes, clip budget of about 80-90, grip sockets, validator, questions Q1-Q25).

This file adds the **style and feel layer**: what the motion should read as, where the shonen touch goes, and where it must not go.

Labels: **SOURCED** = from a page I opened and quote. **INFERRED** = my reasoning, not from a source. **CANON** = from `docs/review/full-game-design/`.

---

## 1. Canon items this file serves

Each reference below must serve one of these. I invented nothing.

| Canon item | What canon says (short) | File |
|---|---|---|
| Phase timing | "Global action recovery is 0.8 seconds; movement continues during most actions." Signature attacks "have authored commitments rather than animation cancellation that erases every risk." | `01-Game-Rules.md` line 37 |
| Enemy tells | Ordinary enemies tell strong attacks for at least 0.7 s, mini-bosses 0.9 s, lethal boss attacks 1.2 s. "Colour is never the only warning." | `01-Game-Rules.md` line 37 |
| Feel effects | "Camera shake, flashes, hit-stop intensity and floating numbers are adjustable." Anima effects "do not cover every floor tell." | `01-Game-Rules.md` line 37 |
| Dodge | Two charges, one back every 5 s. Default invulnerability 0.18 s, final value set by readability and latency tests. | `01-Game-Rules.md` line 25 |
| Movement limits | No double jump, free air dash, wall running, grapple or gliding as universal launch verbs. Short class dash only where listed. | `13-Remaining-Systems-and-Content-Rules.md` line 19 |
| Seven classes | Warrior (strength, deliberate commitment, protection), Ninja (precision, evasive motion, prepared openings), Anima Weaver (directed Anima, readable spell shapes), Ranger (range, terrain reading), Warden (close protection, accountable force), Wildcaller (living terrain, patient control), Artificer (prepared devices). | `data/classes.csv` |
| Twelve weapon forms | Longsword, Greatblade, Twin Blades, Glaive, Bow, Crossbow, Channel Staff, Channel Focus, Warhammer, Shield, Living Focus, Device Bracer, each with a `basic_recovery_multiplier` (Greatblade 1.25, Glaive 1.15, Warhammer 1.1, Crossbow 1.1, Twin Blades 0.9, the rest 1.0). | `data/weapon_profiles.csv` |
| Warrior opening moves | Measured Blow: hit at 0.22 s of a 0.65 s motion. Sweeping Reach: 120-degree sweep, hit at 0.35 s of 0.9 s. Driving Charge: 12 m/s rush, stops 1.5 m short, 0.5 s stagger on ordinary enemies, bosses immune to displacement. Shield Turn: 0.5 s frontal window, one counter. Iron Guard: 3 s frontal 120-degree guard, 45% reduction. "Offensive GCD is 1.5 s starting at commit, minimum input queue 0.15 s." | `data/opening_warrior_action_contracts.csv`; `55-First-Playable-Design-Completion.md` (CL01_A03) |
| Signature feel lines | Falling Constellation: "three visible strikes ... movement can cancel remaining hits." Faultline: "narrow ground wave ... with a readable windup." Patient Opening and Borrowed Moment reward a real dodge. Return to Flow: a "vulnerable one-second recovery". | `04-Classes-and-Abilities.md`; `35-Class-Builds-Buffs-and-Auras.md` |
| Creature attack tiers | Three tiers per creature: light (tell 0.7 s, active 0.25 s, recovery 0.9 s), signature (1.2 / 0.6 / 1.6), committed (1.8 / 0.9 / 2.4). Each has a body warning, e.g. Ruvashi "Raised tail and a short bark". | `data/creature_attacks.csv` |
| Learn and engage | "A dangerous windup gives the player a reason to defend or move, while a recovery gives room for a planned rotation." | `41-Combat-Challenge-and-Monster-Hunts.md` line 20 |
| Minimum clip list | idle, walk, run, turn, hit, attack light, signature tell, signature release, recovery, downed/death, contextual interaction. Creatures add warning, committed attack, retreat. | `11-Interface-Art-Audio-and-Cinematics.md` line 47; `data/asset_requirements.csv` |
| First enemy | Ruvashi (SCAVENGER): "idle, threat/lunge tell, lunge, recovery, hit, retreat and death. One hit event per lunge; warning is readable from gameplay camera." | `55-First-Playable-Design-Completion.md` line 169 |
| Silhouette | "The player silhouette remains clear at maximum normal camera distance." | `11-Interface-Art-Audio-and-Cinematics.md` line 41 |
| Targeting | WoW-style click/Tab target, no camera lock. | `01-Game-Rules.md` line 25; `39-WoW-Style-Targeting.md` |
| Seven peoples | Human, Elf, Dwarf, Fish-folk, Dragonite, Orc, Asgardian. | `data/peoples.csv` |

---

## 2. The phase model: wind-up, hit, recovery

**What it should read as.** Every attack has three parts. The player's wind-up is short so the button feels instant. The enemy's wind-up is long so the player can answer it. The weight lives in the follow-through, not in input delay.

**References (SOURCED).**
- Game Anim, "Basics: Fast vs Slow" (2005): https://www.gameanim.com/?p=115
  - "Anticipation: Section of an animation that leads up to the Apex."
  - "Apex: The frame (or window of frames) when the purpose of the particular animation has been achieved"
  - "Recoil: The remaining section of the animation that returns the character back to a designated pose"
  - "Anticipation lengths are generally longer for NPCs to allow the player time to react" and "they tend to be fast for the PC so as to not delay too long after the joypad input."
  - "the “feel” of the PC should always take precedence over the aesthetics of the animations"
  - "It is a good idea to create a set of timing “rules” early in the prototyping phase"
  - The page does not name its author. The site is Jonathan Cooper's Game Anim site; treat the author as unconfirmed.
- Wikipedia, "Twelve basic principles of animation": https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation
  - "Anticipation is used to prepare the audience for an action, and to make the action appear more realistic."
  - "Timing refers to the number of drawings or frames for a given action, which translates to the speed of the action on film."
  - "It is important to employ a certain level of restraint when using exaggeration."

**How canon already fits (CANON + INFERRED).** Canon already writes this model as data. Measured Blow puts the hit at 0.22 s of 0.65 s: about one third wind-up, two thirds recovery. Creature tells are 0.7 to 1.8 s, three to eight times the player's wind-up. That is exactly the "NPC long, player short" rule above. We do not need new numbers. We need clips whose key poses land on the canon frames.

**Shape notes (INFERRED).**
- Player wind-up: one clear "loaded" pose (weapon back, chest turned, weight on the back foot). Hold it for only 1 to 3 frames.
- Hit: the weapon reaches its full extension on the canon hit frame. The body follows 1 to 2 frames later (overlap).
- Recovery: hold the strongest finished pose briefly, then return to ready. This is where heavy weapons show their mass.
- **One build-up rule (matches `docs/specs/rebuild/HOUSE-STYLE.md` section 7 rule 3).** Basic attacks are instant: the short loaded pose above, with no visible energy build-up, and the glow lands on the hit frame. Visible build-up (energy gathering at the hands, weapon or eyes) is only for abilities with a hold, a cast or a prime, and for capstones. Examples: Convergence's two-second gather (`04-Classes-and-Abilities.md`), and abilities with a `priming_window_seconds` above 0 in `data/class_abilities.csv` (Aftershock, level 40, is the only Warrior one). INFERRED rule, pending Tyler.

**Frame rate and canon timing (INFERRED, pending Tyler).**
- Author combat clips at 30 fps.
- Put the contact key on the nearest frame to the canon hit second. Example: Measured Blow hits at 0.22 s, which is frame 6.6 at 30 fps, so key frame 7 (0.233 s).
- Then time-scale each clip in the engine so contact lands exactly on the canon second (here 0.22 / 0.233 = about 0.94x playback). The data owns the time; the clip bends to fit it.

**What to avoid.** A long player wind-up "for weight". Cooper's page says too slow a reaction "makes the PC seem sluggish and unresponsive." Hiding the hit frame in a blur.

---

## 3. The shonen touch: impact frames, smears, held poses

**What it should read as.** A hit lands like a shonen panel: a sharp, posed, high-energy instant. Then play goes straight on. The anime touch is in **poses, timing accents and effects**, not in breaking the game's rules.

**References (SOURCED).**
- Animetudes, "Current trends in action animation" (2021), on Yutaka Nakamura and modern TV action: https://animetudes.com/2021/08/07/current-trends-in-action-animation-hiroto-nagata-and-ryuki-hashimoto/
  - "impact frames are now a common sight"
  - "sudden and cinematic slow-motion sequences"
  - "an even timing, most often on 1’s and 2’s"
  - "effects are now smooth spreads of bright colors"
  - Nakamura's realism is "a remnant from his earlier period as a “martial arts” action animator oriented towards anatomic realism"
- Animetudes, "The Kanada style now" (2021): https://animetudes.com/2021/07/09/the-kanada-style-now/
  - The style "favors more angular shapes and snappier, unpredictable movement"
  - "Kanada-style lightning relies on straight lines, stark angles, and irregular timings"
  - It names a sequence "from That Time I Got Reincarnated as a Slime" (Kôsuke Katô) "among his best". That is one of Tyler's listed shows, so this lineage is a fair guide to its effects.
- Wikipedia, "Smear frame": https://en.wikipedia.org/wiki/Smear_frame
  - "a smear frame is a frame used to simulate motion blur"
  - "used to stylistically visualize fast movement along a path of motion"
  - "The earliest notable use of smear frames in a computer animated film was in Hotel Transylvania (2012)"
- Kotaku on Arc System Works (Guilty Gear Xrd, Dragon Ball FighterZ), citing "a GDC talk from ArcSys technical animator Junya C. Motomura": https://kotaku.com/breaking-down-the-animation-of-guilty-gear-and-dragonba-1836849279
  - "ArcSys emulates the 'limited animation' of anime."
  - "They need to achieve a fluid look without too many extraneous frames of animation."
  - Talk listing: https://gamedeveloper.com/art/video-behind-the-scenes-of-i-guilty-gear-xrd-i-s-striking-2d-3d-art ("At GDC 2015, Guilty Gear Xrd artist Junya C. Motomura explains how the team rebuilt a classic 2D fighting game"). The slide PDF on ggxrd.com would not load; I could not read Motomura's own words.
- Real-reference practice (secondary report only): JJK Season 2 general director Benjamin Faure filmed himself shadowboxing to animate Itadori's fight, per https://www.animeexplained.com/news/jujutsu-kaisen-season-2s-episode-general-director-explains-how-his-boxing-skills-were-used-to-animate-itadoris-fight . The page paraphrases his post; I have no direct quote.

**Image references to look at (links only, no downloads).**
- Kotaku article above: the embedded NewFramePlus breakdown. Look at how a 3D model holds key poses with few in-between frames.
- Animetudes Kanada article: look at the angular lightning and debris shapes, not the characters.
- Animetudes Nakamura article: look at the black-and-white impact frames and how short they are.

**How it maps into our 3D game (INFERRED).**
| Anime device | Game version | Limit |
|---|---|---|
| Impact frame (1-3 high-contrast frames) | A 1-2 frame hit flash on the **target only**, plus a sharp spark shape at the contact point | Canon: flashes are adjustable. Never full-screen colour inversion in normal combat. Save the stronger version for the seven level-80 capstones. |
| Smear | A weapon trail ribbon from the `trail_start`/`trail_end` markers (already in the 2026-10-19 pack). Optionally stretch the weapon mesh for 1 frame on capstones. | Trail must not hide the enemy's tell. Trail fades within the recovery. |
| Held key pose (limited animation) | Pose-to-pose keys with a short hold on the loaded pose and the hit pose. Smooth curves elsewhere. | Only on attacks. Locomotion stays smooth. Stepped timing on a tell would hide how fast it is coming. |
| Slow-motion moment | Hit-stop (section 4). A longer "finisher stop" on a boss kill. | Never slows other players in a group. |
| Angular Anima effects (Kanada lineage) | Weaver, Dragonite and Anima Surge effects use **angular branching**: sharp turns, but lines that taper and split like frozen-lightning roots. Never straight, even-width lines (canon ch11 line 37: "branching veins rather than straight neon wires"). Wildcaller uses organic, irregular growth shapes. | Canon: effects never cover floor tells; colour is never the only warning. |
| Real martial-arts reference (Faure, Nakamura's early realism) | Film or find real reference for each archetype before keying (AGENTS rule 9). | No trial-and-error keying. |

**What to avoid.**
- One-to-one copies of famous moves or poses: the cupped-hands energy beam, hand-seal sequences, a named black spark, a spinning hand-held energy ball, a hair-colour power-up. We take the **energy and timing**, never the move.
- Teleport-behind dashes, flying or air combos for everyone. Canon bans free air dash and double jump at launch. Driving Charge (12 m/s ground rush) is our "shonen burst".
- Effects so bright that the attacker or the tell disappears. TARGET.md tie-breaker.

---

## 4. Hit-stop: the main "weight" tool

**What it should read as.** On contact, attacker and target freeze for a split second. Strong hits freeze longer. This sells mass far more than slowing the swing.

**References (SOURCED).**
- Source Gaming translation of Masahiro Sakurai's Famitsu column vol. 490 (2015): https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/
  - "When you strike the opponent, both parties momentarily freeze, emphasizing the power of impact."
  - "With hitstop, both you and your opponent freeze for the exact same amount of time."
  - "In general, the more damage an attack inflicts, the longer the hitstop period."
  - "Regardless of how much damage an attack inflicts, the hitstop period will never exceed this limit."
  - "Projectiles have comparatively less hitstop" than other attacks.
  - The column gives no frame counts.
- PlayStation Blog, "Game developers explain what makes God of War (2018)'s combat tick" (2022), Christian Wohlwend (Naughty Dog): https://blog.playstation.com/?p=370399
  - "God of War also employs a rather subtle but powerful technique called ‘hit stop’"
  - Hit stop "on hit actually pops the target to the hit pose and holds both Kratos and the target in that first frame"
  - "Swings have very large arcs with powerful follow throughs."
  - "Camera shake is also significantly reduced."
  - "Hit impact sounds are huge."
- Our own natural motion pack (2026-10-15) already notes the build freezes only fighters and targets, which matches Sakurai.

**Rules for us (INFERRED, tune in play).**
1. Freeze attacker and target only, locally on each client. Never pause the server simulation or other players. In group play, others keep acting (Sakurai notes a third fighter can hit during hitstop).
2. Scale with hit weight, with a hard cap. Ranged and projectile hits get less (Sakurai).
3. Pop the target into its hit pose on the first frame of the freeze (Wohlwend).
4. Starting test values only: light 3-4 frames at 60 fps (about 50-70 ms), heavy 6-8 frames (about 100-130 ms), capstone cap about 10 frames. **No source gave these numbers.** They need Tyler's approval and a playtest.
5. The freeze must not move the canon hit time or the GCD. It is presentation only. One damage event per hit (canon opening contracts).
6. Canon: hit-stop intensity is a player setting.
7. After the freeze, play the rest of the recovery slightly faster so the clip catches up and ends on its canon time. The move's total length never grows.
8. Start the freeze from the authority damage event (the one campaign-authority event in the opening contracts), not from the animation's own hit frame. If the server says no hit, there is no freeze.

**What to avoid.** Big camera shake on every hit (God of War reduced it). Hit-stop on misses. Hit-stop that makes an MMO enemy's next tell arrive "late" and unfair.

---

## 5. Readable telegraphs (WoW and Diablo lineage)

**What it should read as.** The enemy's whole body says "this is coming" first, sound second, and a ground marker third only when the area is not obvious from the body. Routine and lethal attacks look different.

**References (SOURCED).**
- Mike Stout, "Enemy Attacks and Telegraphing", Game Developer (2015): https://gamedeveloper.com/design/enemy-attacks-and-telegraphing
  - "We want to communicate exactly what the enemy is going to do so the player knows exactly what to do to avoid it."
  - "the telegraph is delivered to the player via a combination of animation, sound effects, voice-over, visual effects"
  - "If players don’t know how to play your game, they can’t actually play your game."
- Ion Hazzikostas (WoW game director), "Combat Philosophy and Addon Disarmament in Midnight", Blizzard: https://news.blizzard.com/en-us/article/24246290/combat-philosophy-and-addon-disarmament-in-midnight
  - "we need to give all players the information they need to succeed"
  - "Along with much clearer visual and audio telegraphs"
  - "a new Boss Warnings system which allows players to see which boss mechanics are upcoming"
  - "a built-in Combat Audio Alerts system that allows players to use Text to Speech and other audio cues"
- Diablo IV quarterly update (Dec 2021), developer quote as reported by Gamespace: https://gamespace.com/all-articles/news/blizzard-shared-new-diablo-iv-quarterly-update-gameplay/
  - "we have revamped the way we apply hit effects to monsters, so impacts flow with the direction of a spell or melee attack."
  - "We use data defined in the animation and animated target area to find the most accurate place to hit a monster"
  - (I could not open Blizzard's own post; this is a secondary copy of the quote.)
- Counter-example, For Honor preview, Shacknews: https://www.shacknews.com/article/96339/for-honor-preview-gods-of-war
  - "There's little visual warning when a player is about to strike." Good for PvP mind games, wrong for our PvE monsters.
- Headlines only (bodies did not load, so no claims from them): PC Gamer on WoW "swirlies" https://www.pcgamer.com/games/world-of-warcraft/wows-finally-upgrading-its-dreaded-swirlies-so-players-can-actually-tell-where-its-safe-to-stand and Wowhead "Frontal Visibility in Dungeons and Raids Should Be Improved" (2026-06-04) https://www.wowhead.com/news=381733/frontal-visibility-in-dungeons-and-raids-should-be-improved . Both suggest that even WoW still struggles with ground markers and frontal cones. Treat that as a warning, not a fact.

**Mapping to canon creature tiers (CANON + INFERRED).**
| Canon tier | Tell / active / recovery (s) | Body tell (INFERRED style) | Extra layer |
|---|---|---|---|
| Light ("Testing Strike") | 0.7 / 0.25 / 0.9 | Short head or shoulder dip, one sound | None. Body only. |
| Signature (Sweep, Charge, Burrow Surge) | 1.2 / 0.6 / 1.6 | Full-body coil with the canon warning (raised spines, lowered head, dust) | Wind-up sound + spatial hit sound (TARGET sound pillar 2) |
| Committed (below 30% health) | 1.8 / 0.9 / 2.4 | Biggest coil, held longest | Ground marker showing the "actual shown attack volume" (canon collision rule) |
| Boss lethal | at least 1.2 tell | Unique pose + unique sound | Marker plus Boss Warnings-style text (INFERRED) |

**Shape notes (INFERRED).** A lethal tell uses a different shape family from a routine one (for example routine = body only; lethal = body + hard-edged marker that fills as the timer runs). Markers sit on the ground, never floating. Colour plus shape plus sound, because canon says colour is never the only warning. Recovery must look tired or open (head down, weapon dragging) so the player sees the punish window that ch41 promises.

**What to avoid.** Copying WoW's or Diablo's marker art. Markers that are hidden by spell effects. A tell sound that is just louder music.

---

## 6. Weapon-class move sets: what each form should read as

Real-weapon data and grips are in the 2026-10-19 cards. This table adds the **style read** and the timing class from canon's `basic_recovery_multiplier`.

**Real-weapon references (SOURCED).**
- Wikipedia, "Longsword": https://en.wikipedia.org/wiki/Longsword — "weighing approximately 2 to 3 kg"; "The blade was generally used with both hands on the hilt, one resting close to or on the pommel."
- Wikipedia, "Zweihänder": https://en.wikipedia.org/wiki/Zweih%C3%A4nder — "typically at least 1.4 m (4 ft 7 in) and around 2 kg (4.4 lb)"; it had the "handling characteristics of a polearm rather than a sword"; carried "across the shoulder like a pike or halberd."
- myArmoury, "Spotlight: The Medieval Poleaxe": https://myarmoury.com/feature_spot_poleaxe.html — Royal Armouries VII.1510: "Overall length: 93 1/5 inches. Weight: 7 pounds, 11 ounces"; "The poleaxe is generally accepted to have been the knightly weapon of choice for dismounted combat."
- Note: the 2 to 3 kg longsword range is what the page said when I opened it. Other sources in the 2026-10-19 pack may differ. Check the card before using a mass number.

**Lesson from real weapons (INFERRED).** Real heavy weapons are not slow because they are heavy; 2 kg is light. They look heavy because the whole body drives them: hips turn first, the blade follows, and the follow-through carries the body. So our "heavy" reads come from body mechanics and follow-through, not from slow swings.

| Canon form (classes) | Recovery multiplier (canon) | Timing class | Should read as | Shonen/fantasy touch | Avoid |
|---|---|---|---|---|---|
| Longsword (Warrior, Ninja, Warden) | 1.0 | Medium baseline | Disciplined, practical knightly cuts; hips drive the blade | LotR-style grounded swordplay; a crisp held hit pose | Twirling; one-hand flicks with no body turn |
| Greatblade (Warrior) | 1.25 | Heavy | Polearm-like control, shoulder carry, huge arcs with long follow-through (Wohlwend "very large arcs") | The Solo Leveling / DBZ "massive weapon, calm hero" image: big pose, short hit-stop spike | Sword lighter than its size suggests; blade through the body |
| Glaive (Warrior, Ninja) | 1.15 | Heavy-medium | Reach and sweeps, two-handed leverage | Wide sweeping arcs read well for Sweeping Reach (120 degrees) | Spinning baton tricks |
| Warhammer (Warrior, Warden) | 1.1 | Heavy-medium | Short, brutal, overhead and rising strikes; weight lands into the ground | Dwarf and Orc forge-hammer power; dust on ground hits (Earthbreaker, Faultline) | Bouncy cartoon hammer |
| Shield (Warrior, Warden) | 1.0 | Guard layer | Planted, square, braced; Iron Guard and Shield Turn read as a wall then a snap counter | One heroic brace pose | Shield waved like a fan; guard with feet together |
| Twin Blades (Ninja) | 0.9 | Light, fastest | Low, compact, precise; short cuts chained | Kanada-style snappy timing; Falling Constellation's three visible strikes as held poses | Naruto-style hand seals; arms-back running as default; flips on every attack |
| Bow (Ranger) | 1.0 | Medium | Calm hunter: plant, draw, breathe, release | A held full-draw pose before Aimed Shot | Machine-gun firing without a draw |
| Crossbow (Ranger, Artificer) | 1.1 | Medium-heavy | Mechanical: brace, aim, a hard recoil | A clean reload beat the player can read | Reload hidden off-screen |
| Channel Staff (Weaver, Wildcaller) | 1.0 | Medium | The body drives the Anima: stance, then a push through the staff | Martial-arts casting stance (INFERRED, see Q5); angular Weaver shapes | Static "wand pointing" with no body |
| Channel Focus (Weaver) | 1.0 | Medium | One-hand directed cast; "readable spell shapes" (canon) | Clear shape per spell family | Effects that bury allies' tells |
| Living Focus (Wildcaller) | 1.0 | Medium | Patient, grounded, roots and growth answer the body | Organic, irregular shapes | Transformation (canon has none) |
| Device Bracer (Artificer) | 1.0 | Medium | Precise, practical tinkering motion | Device has its own tell (2026-10-19 DP archetype) | Sci-fi gun-kata |

---

## 7. Heavy vs light timing from canon numbers

Arithmetic only. It assumes the multiplier scales **only the recovery** part of Measured Blow (0.22 s hit, 0.43 s recovery). Canon does not say which part it scales; see Q2.

| Form | Hit time (s) | Recovery (s) | Total (s) |
|---|---|---|---|
| Twin Blades (0.9) | 0.22 | 0.39 | 0.61 |
| Longsword / Shield / casters (1.0) | 0.22 | 0.43 | 0.65 |
| Warhammer / Crossbow (1.1) | 0.22 | 0.47 | 0.69 |
| Glaive (1.15) | 0.22 | 0.49 | 0.71 |
| Greatblade (1.25) | 0.22 | 0.54 | 0.76 |

If this holds, every form hits on the same frame and heavy forms differ only in recovery. That supports section 2: the button always feels instant, and heaviness shows in the follow-through. All totals fit inside the canon 1.5 s GCD of the opening contracts, but Greatblade does not fit inside a 0.8 s action recovery with much margin (see Q1).

**Current recommendation (pending Tyler, see Q1 and Q2):** the multiplier scales the **auto-attack cadence**, not only the clip. Auto-attack repeats Measured Blow "through the same 1.5 s cadence" (opening contracts), so 1.5 s x multiplier gives Greatblade about 1.88 s and Twin Blades 1.35 s. With the canon `power_multiplier` (Greatblade 1.35), heavy weapons hit slower and harder. The table above is kept as the clip-only option.

---

## 8. Locomotion for manly heroes: weight and stance

**What it should read as.** Grounded, confident, heavy feet, chest up. A hero who owns the ground. Responsive, never floaty.

**References (SOURCED).**
- Alex Kanaris-Sotiriou, "Anatomy of a Walk Cycle - Part 2" (2019): https://tom-jones-5wlt.squarespace.com/blog/2019/2/1/walk-pt2
  - "the hips also descend as the weight is taken."
  - "When characters are heavier this transfer or weight and its impact on the body will be more pronounced."
  - "You should make sure that your characters don't just look heavy, they also 'animate heavy'."
  - "an offset of a frame or two is often enough to get away from the robotic feel"
- Game Anim, "Basics: Fast vs Slow": "direct and immediate control via the joypad translates to a weightless PC." This is the core tension: instant control can feel weightless.
- Wikipedia, twelve principles: solid drawing means "giving them volume and weight", and avoid "twins" (mirrored sides).

**How to get weight without lag (INFERRED).** Keep input instant. Put the weight in the hips dropping on each contact, a 1-2 frame offset between hips, chest and head, and a short settle when stopping and turning. Turn-in-place and run-stop clips (canon's "turn") do most of the work.

**Stance by class (INFERRED from canon identities).**
| Class | Stance | Run |
|---|---|---|
| Warrior, Warden | Wide base, low centre, chest square, weapon carried with intent | Heavy contacts, small bounce, shoulders steady |
| Ninja | Narrower, forward lean, knees soft, quiet feet | Lighter, low and fast, still masculine (no skip) |
| Ranger | Upright, scanning head, bow low | Long even stride |
| Anima Weaver, Wildcaller | Upright, calm, grounded; power shown by stillness | Measured stride, not a float |
| Artificer | Practical, slightly hunched over the device arm | Purposeful, compact |

**What to avoid.** Cute or feminine idles (hands to face, knock knees, bouncy skips, head tilts). Arms-back anime run as the default run. Foot sliding (the 2026-10-15 pack covers fixes). Mirrored "twin" poses. A walk that looks heavy but plays sluggish.

**Locomotion gap in our clip source (checked on the PC, 2026-10-28).** The Quaternius Universal Animation Library 1 and 2 GLBs (86 clips, logged in `studio/ASSET-LICENCES.md`) have forward walk, jog, sprint and crouch only. They have **no strafe, no backpedal and no turn-in-place**. Canon needs all three: "movement continues during most actions" (`01-Game-Rules.md` line 37), right-mouse steering (`39-WoW-Style-Targeting.md` line 21), and a "turn" clip in the minimum list (`11-Interface-Art-Audio-and-Cinematics.md` line 47).
- Add (INFERRED, pending Tyler): 4-way in-place locomotion (forward, back, left, right) in a 2D blend space, plus turn-in-place left and right.
- Add a bone-filtered upper-body attack layer (spine up), so attacks play over moving legs. This is the Godot AnimationTree OneShot pattern already sourced in `docs/research/2026-10-19-mmorpg-gathering-animation-methods.md`.
- Weapon forms with **zero** UAL source clips: Greatblade, Glaive, Warhammer, Bow, Crossbow, Channel Staff, Twin Blades. UAL has one-hand sword, shield, punch, pistol and a simple spell only. These seven forms need new clips (keyed from real reference, AGENTS rule 9).

**Per-people locomotion (INFERRED, pending Tyler).** One shared locomotion set for all seven peoples. Scale playback by leg length so feet do not slide: about 1.25x for Dwarves (1.4 m) and about 0.9x for Orcs (2.05 m), against the 1.8 m Human. Rig heights are from `data/asset_requirements.csv` `scale_m`; canon ch13 line 7 lets height range "within ten percent of the race's animation standard", so the range sits inside each people's own standard, not relative to humans. Add one stance pose per people (an additive or override pose for the spine and arms) and foot IK to plant the feet. Untested.

---

## 9. Hit reactions, camera and sound

- **Directional reactions (SOURCED, Diablo IV quote above):** reactions follow the direction of the attack and land where the hit landed. For us: at least front/back/left/right hit-reacts per creature family (INFERRED).
- **Exaggerated enemy reactions (SOURCED, Wohlwend):** "Enemy reactions are allowed to break reality with huge pose changes, flips, and even air juggling". For us: big pose changes yes; launches and juggles are **not** in canon (Driving Charge only staggers 0.5 s; bosses ignore displacement). See Q6.
- **Camera (SOURCED, Wohlwend):** "a further pulled back camera to enable greater field of view" and reduced shake. Fits canon: no camera lock, silhouette clear at max distance.
- **Sound (SOURCED):** "Hit impact sounds are huge." (Wohlwend). Vince Napoli on the God of War axe recall: "we attached the emitter to the Axe itself so that you can actually hear it come closer" and "there are actually 3 separate rumbles used on the recall." https://www.gamedeveloper.com/design/recalling-the-leviathan-axe . For us: tell sounds attach to the creature's attacking body part (INFERRED), matching TARGET sound pillar 2.
- **Weight of a thrown or recalled object (SOURCED, Napoli):** "Hitting an enemy with a solid / large object is just more satisfying than using a projectile/particle effect." Useful for Warrior and Warden throws and for Artificer devices.

### 9.1 Gathering loop (chop, mine)

Gathering uses the same feel rules as combat. Shape (INFERRED, pending Tyler):
- **Enter** clip: raise the tool, set the feet.
- **Strike loop:** one strike per cycle and **one yield event per strike**, fired from the contact frame.
- **Exit** clip: lower the tool, return to ready.
- **Interrupt:** canon says moving, changing node or tool, losing range, entering combat or starting an ability "cancels progress" (`60-Gathering-Tool-Belt-and-Input-Ownership.md` line 31). Blend out to locomotion in about 0.1 to 0.15 s (INFERRED starting value, not in canon), through the one cleanup function in the 2026-10-19 gathering pack.
- **Reuse the pilot's code-driven axe and pick arcs** (`pilot/scripts/gathering_contact_modifier.gd`, arc_mode "tool_arcs") instead of new keyed clips. The UAL TreeChopping_Loop is a fallback only.

---

## 10. How this fits the house style

- **75% bold shapes, real light:** grounded body mechanics, real-weapon handling, believable mass in follow-through, LotR/WoW/Diablo readability.
- **25% manly heroic anime:** held hero poses, short sharp impact flashes, angular Anima effects, a slightly longer stop on big moments. Accents, not rules changes.
- **Readable play wins:** every anime device has a limit in section 3. Tells, silhouettes and floor markers outrank any effect.
- **No copying:** we take timing ideas and shape families. No move, pose, effect design, name or sound is copied from any show or game.

---

## 11. Open questions for Tyler

| # | Question | Options and cost | Recommendation |
|---|---|---|---|
| Q1 | **Inside-canon conflict** (canon-audit question Q96). `01-Game-Rules.md` line 37 says "Global action recovery is 0.8 seconds". `opening_warrior_action_contracts.csv` says "Offensive GCD is 1.5 s". `OPEN-QUESTIONS.md` item 11 (C5) says canon defines neither, which is not right. | A: 0.8 s everywhere (faster, more action-game; Greatblade recovery near the limit). B: 1.5 s (WoW-like, more time for tells; the newer first-playable calibration). C: 1.5 s GCD plus a separate 0.8 s global animation lock. | **Current recommendation (pending Tyler):** 1.5 s offensive GCD. The action lock is set by each move's own motion length, not one global value: Sweeping Reach is a 0.9 s motion, so a 0.8 s global lock would break canon. The weapon `basic_recovery_multiplier` scales the auto-attack cadence, so heavy weapons hit slower and harder (section 7). Tyler decides; then fix item 11. |
| Q2 | What does `basic_recovery_multiplier` scale? | Recovery only: same hit frame for all forms (section 7 table). Whole motion: heavy forms also hit later. Auto-attack cadence: 1.5 s x multiplier between basic hits. | Cadence (pending Tyler, ties to Q1). Inside each clip the hit stays early, so the button still feels instant and the weight shows in the follow-through. |
| Q3 | Hit-stop starting values (section 4) need a yes. | Use them as test values, or set others. | Use as test values, tune in the first Ruvashi fight. |
| Q4 | Default for impact flashes: on, reduced or off? Canon makes them adjustable (`01-Game-Rules.md` line 37) and already requires a "reduced flash mode" (ch11 line 61), but sets no default. | On (more anime), reduced (safer for light-sensitive players). | Reduced by default; full on capstones only. |
| Q5 | Which "Avatar" did you mean in the style list? TARGET.md uses Avatar: Frontiers of Pandora for the world. In an anime list it could mean Avatar: The Last Airbender (martial-arts bending, body drives the element). | Pandora: world feel only. Airbender: a strong reference for Weaver and Wildcaller casting stances. | Ask; Airbender-style stances would suit casters well. |
| Q6 | Are enemy launches or air juggles allowed for any class? Canon only lists staggers and pushes. | No (simpler, MMO-safe). Yes for ordinary enemies only (more shonen, more clips). | No for now. Big hit poses instead. |
| Q7 | Do the seven peoples get their own locomotion sets, or share one with tweaks? Canon says anatomy shares "a scale and shading language". | One shared set plus speed and stride tweaks (cheap). Per-people sets (about 7x locomotion clips). | Shared set, playback scaled by leg length, one stance pose per people and foot IK (section 8). |
| Q8 | Cancel priority (already Q7 in the 2026-10-19 pack): may dodge cancel recovery? Canon says signature moves keep "authored commitments". | Dodge cancels basic recovery only; signatures stay committed. | That option. |

---

## 12. Sources (pages opened 2026-10-28)

1. Game Anim, "Basics: Fast vs Slow" (2005). https://www.gameanim.com/?p=115
2. Wikipedia, "Twelve basic principles of animation". https://en.wikipedia.org/wiki/Twelve_basic_principles_of_animation
3. Wikipedia, "Smear frame". https://en.wikipedia.org/wiki/Smear_frame
4. Source Gaming, translation of Sakurai's Famitsu column on hitstop (2015). https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/
5. PlayStation Blog, "Game developers explain what makes God of War (2018)'s combat tick" (2022). https://blog.playstation.com/?p=370399
6. Vince Napoli, "Recalling the Leviathan Axe", Game Developer (2018). https://www.gamedeveloper.com/design/recalling-the-leviathan-axe
7. Mike Stout, "Enemy Attacks and Telegraphing", Game Developer (2015). https://gamedeveloper.com/design/enemy-attacks-and-telegraphing
8. Ion Hazzikostas, "Combat Philosophy and Addon Disarmament in Midnight", Blizzard. https://news.blizzard.com/en-us/article/24246290/combat-philosophy-and-addon-disarmament-in-midnight
9. Gamespace, Diablo IV quarterly update coverage (Blizzard quote). https://gamespace.com/all-articles/news/blizzard-shared-new-diablo-iv-quarterly-update-gameplay/
10. Shacknews, For Honor preview. https://www.shacknews.com/article/96339/for-honor-preview-gods-of-war
11. Kotaku, "Breaking down the animation of Guilty Gear and Dragon Ball FighterZ". https://kotaku.com/breaking-down-the-animation-of-guilty-gear-and-dragonba-1836849279
12. Game Developer, Guilty Gear Xrd GDC 2015 talk listing. https://gamedeveloper.com/art/video-behind-the-scenes-of-i-guilty-gear-xrd-i-s-striking-2d-3d-art
13. Animetudes, "Current trends in action animation" (2021). https://animetudes.com/2021/08/07/current-trends-in-action-animation-hiroto-nagata-and-ryuki-hashimoto/
14. Animetudes, "The Kanada style now" (2021). https://animetudes.com/2021/07/09/the-kanada-style-now/
15. Anime Explained, JJK S2 director on shadowboxing reference (paraphrase only). https://www.animeexplained.com/news/jujutsu-kaisen-season-2s-episode-general-director-explains-how-his-boxing-skills-were-used-to-animate-itadoris-fight
16. Wikipedia, "Longsword". https://en.wikipedia.org/wiki/Longsword
17. Wikipedia, "Zweihänder". https://en.wikipedia.org/wiki/Zweih%C3%A4nder
18. myArmoury, "Spotlight: The Medieval Poleaxe". https://myarmoury.com/feature_spot_poleaxe.html
19. Alex Kanaris-Sotiriou, "Anatomy of a Walk Cycle - Part 2" (2019). https://tom-jones-5wlt.squarespace.com/blog/2019/2/1/walk-pt2

Opened but body did not load (headline only; no claims taken): PC Gamer WoW swirlies article; Wowhead frontal visibility (2026-06-04); GDC Vault "Attention Overload: Creating Readable VFX"; GamesRadar God of War axe article; ggxrd.com Motomura slides PDF.

Not covered and worth a later pass: a primary GDC talk on MMO telegraphs (GDC Vault blocked here); Jonathan Cooper's book chapters on attack animation (book, not online); Naruto and Dragon Ball Z key-animator interviews in English.
