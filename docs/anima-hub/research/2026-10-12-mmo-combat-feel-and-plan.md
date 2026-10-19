# WoW-style fights for Immersive Anima: how the feel works, and how to build it

research_wow, Oct 12, 2026 (night of Oct 11). For Tyler and the world-build lead. Research and plan only: no game files were changed.

**Bottom line.** World of Warcraft's fights feel good because of a few simple rules stacked together: a **global cooldown** (1.5 s, shortened by haste down to 0.75 s) that sets the rhythm, an **input queue** (about 400 ms) that forgives early presses, a **locked target** that every ability acts on, **auto-attacks** that keep damage and resource flowing between presses, **resources** with different personalities, **casts that enemies can be stopped in**, **buffs and debuffs** you keep up, and **threat**, which decides who the enemy hits. All of it is shown through **nameplates, cast bars, cooldown sweeps and floating numbers**. Our game is a good fit already: its camera is an MMO mouse camera, every move is data, and hits go through one contract. So the cheapest route is a **layer on top of `player_combat.gd`**. One new "ability runner" node owns the GCD, queue, cooldowns, charges, casts and costs. It plays the moves that exist today for animation and hit timing. Around it sit targeting, a hotbar on the `skill_1..` slots, an auto-attack timer that drives the existing light combo, a resource bar, status effects, pooled combat text and nameplates. Threat only matters once a companion fights beside Tyler, so it comes late. Eleven test slices (0–10), each shippable and checkable, get there without a rebuild.

**Marks.** **[S]** = sourced (the link is on the line or in section 5), **[I]** = inference (my reasoning from sources and our code), **[NV]** = not verified tonight (common knowledge, no source fetched). Wiki pages are fan-written. Several are flagged "outdated" by the wiki itself; I say so where it matters.

**Copy rule.** We borrow **mechanics** (rules and numbers as ideas). We never copy ability, class or resource names, icons, UI art, colours or skins, sounds or text strings. Every name below (Heat, Quake, Sunfang Chop, Tail Snap…) is invented for this game. The cast bar, sweep and nameplate looks must be our own (dark glass panels, teal and gold, our toon style).

---

## 0. What the game has today (read from the v3 build, `$B/v3_build/v3`)

| Piece | Today | Why it matters for the plan |
|---|---|---|
| Camera and mouse | MMO-style already: cursor stays free, left-drag orbits, right-drag turns the avatar, both buttons run, A/D turn or strafe, wheel zoom, autorun (`scripts/player.gd:186-240`) | The "tab-target camera" question is half answered: the camera is already WoW-like. [S: code] |
| Click picking | Ray from the camera through the cursor, 12 m, finds a node with `click()` (`player.gd:244`) | Click-to-target can reuse the idea, but enemies have no physics shapes, so picking should be done on screen (section 3.5). [S: code] |
| Moves | `data/combat/moves.json`: clip, duration, hit times, reach, cone, damage, knockback, stagger, cooldown (special 6 s), roll invulnerability. F tap = light combo, F hold 0.35 s = heavy, R = special, Ctrl = roll, Q = guard (`scripts/combat/player_combat.gd:142-194`) | These stay as the animation and hit engine. Abilities wrap them. [S: code] |
| Hits | Distance + cone, no physics, `take_hit(hit)` on group `combat_target` (`player_combat.gd:284`) | Single-target abilities need a "this target only" option on `_strike`. [S: code] |
| Feel | Hit sparks, a Label3D number that rises and fades (`combat_fx.gd:64`), hit stop by `Engine.time_scale = 0.05` (`combat_fx.gd:118`), camera shake as random sideways offsets scaled by shake² (`player.gd` `shake()`/`_process`) | Hit stop and shake exist; small upgrades only (section 3.14). [S: code] |
| Enemies | Monsters: ROAM, ROAR, CHASE, WINDUP, RECOVER, STAGGER, FLEE, DEAD (`scripts/ambient/ambient_monster.gd:15`); any hit with stagger breaks a wind-up and every hit staggers (`:175`); a hit makes the player its target (no threat) | A damage-over-time effect would stun-lock monsters today, and light hits cancel wind-ups. Both need a small edit before the WoW layer. [S: code] |
| Bosses (being built tonight) | Long readable wind-ups with ground markers, top-of-screen boss bar, give up at about 80 m (`common/roles/bosses.md`) | Wind-ups become interruptible casts; "give up at 80 m" is WoW's leash. [S: role card] |
| Keys | Menus helper is adding slot actions `attack`, `special`, `skill_1..4` with 2 binds each and Shift chords (`common/roles/menus_v1.md`) | The hotbar reads slots, never key names. No input action uses keys 1–6 or Tab today (checked `project.godot`), but the open map and the card picker read number keys directly (`world_map_ui.gd:328`, `card_picker.gd:77`), so the hotbar must sleep while those panels are open. [S] |

---

## 1. The mechanics, in plain English, with numbers and why each feels good

### 1.1 Targeting: one enemy is "yours"
- **Tab** picks the nearest enemy and cycles on each press; a reverse flag cycles back; it is the Tab key by default [S: [API TargetNearestEnemy](https://warcraft.wiki.gg/wiki/API_TargetNearestEnemy)]. A player guide says it targets "the nearest enemy in front of you" [S: [Allakhazam](https://wow.allakhazam.com/wiki/Target_(WoW))]; an old forum thread describes a forward cone with a range limit [S, weak, 2006: [WoWInterface](https://wowinterface.com/forums/showthread.php?p=17836)].
- **Other targets** the game tracks: `focus` (a second remembered target, since 2.0.1), `mouseover` (the unit under the cursor), and "target of target" (append `target` to any unit) [S: [UnitId](https://warcraft.wiki.gg/wiki/UnitId)].
- **Soft targeting** (Dragonflight, 10.0.0, 2022): the game also keeps an automatic `softenemy` from "an in-world unit scan"; `anyenemy` means "your locked target if you have one, else the soft target" [S: [UnitId](https://warcraft.wiki.gg/wiki/UnitId)]. Blizzard's own post: Action Targeting "automatically targets enemies as you approach them" and "dynamically switches targets based on where you're looking", and it does not replace Tab. The interact key highlights what you face, with a range setting (default 10) and an arc setting (0 = must face directly; 1 or 2 add leeway) [S: [Blizzard, Accessibility Updates in Dragonflight](https://worldofwarcraft.blizzard.com/en-us/news/23876525/)].
- **Why it feels good:** aiming is taken off your hands, so attention goes to *choices* (which enemy, which ability, when). The target frame and the highlight make "who am I fighting" always readable [I].

### 1.2 The global cooldown (GCD): the metronome
- Most abilities start a **1.5 s** GCD; some classes (energy users) mostly use **1.0 s**; a few special ones 0.5 s [S: [Global cooldown](https://warcraft.wiki.gg/wiki/Global_cooldown)].
- **Haste shortens it:** time = base / (1 + haste), e.g. 1.5 / 1.63 = 0.94 s. **Floor 0.75 s** (before Legion the floor was 1.0 s). The 1.0 s GCD of agility energy melee classes is **not** shortened by haste [S: [Haste](https://warcraft.wiki.gg/wiki/Haste), [Global cooldown](https://warcraft.wiki.gg/wiki/Global_cooldown); the Haste page is flagged outdated].
- **Off-GCD abilities** exist and are all instant; interrupts are the classic example [S: [Global cooldown](https://warcraft.wiki.gg/wiki/Global_cooldown), [Interrupt](https://warcraft.wiki.gg/wiki/Interrupt)]. A cast that is interrupted before it finishes also cancels its GCD, so a new one can start at once [S: [Global cooldown](https://warcraft.wiki.gg/wiki/Global_cooldown)].
- **Why it feels good:** Blizzard's Ion Hazzikostas called the GCD "the metronome that governed the rhythm and pacing of WoW combat". When Battle for Azeroth put many cooldowns on it, his reasoning was "If your defensive/escape tool is off the GCD, then there is no decision: You simply do both", while "taking something off the GCD improves responsiveness". Interrupts stayed off it. He also saw an upside in being able to "better telegraph the activation of a major cooldown via animation and visuals" [S: Blizzard Watch quoting the alpha post, [link](https://blizzardwatch.com/2018/03/26/latest-battle-azeroth-alpha-build-puts-many-abilities-global-cooldown); the original forum post was not fetched]. Each press then means something, and buttons get used one at a time [I].

### 1.3 The spell queue window: forgiving early presses
- You may press the next ability **up to 400 ms before** the current GCD or cast ends, and it fires the moment it can. The range is 0–400 ms and the most recent press in the window wins [S, community: [Maxroll](https://maxroll.gg/wow/resources/spell-queue-window)]. A lag-tolerance setting for queued abilities dates back to patch 4.0.3 (2010) [S: [CVar SpellQueueWindow](https://warcraft.wiki.gg/wiki/CVar_SpellQueueWindow); the page is outdated and unclear about the setting's later history]. The 400 ms default rests on community sources, not a Blizzard document [NV officially].
- **Why it feels good:** abilities chain with no dead gaps, and you never have to press on the exact frame. It's the same idea as an action game's input buffer. An earlier project note cites 120–180 ms for melee combos [project doc `archive/research/2026-10-11-game-design-notes-6.md`, not re-checked]. WoW's window is longer because a GCD is longer [I].

### 1.4 Auto-attack and the swing timer: damage between presses
- Auto-attack toggles on when you attack a target or use a hostile melee ability. It lasts until cancelled, stops when the target leaves melee range and resumes when it comes back. Stuns and fears pause it. The swing timer is hidden [S: [Auto Attack](https://warcraft.wiki.gg/wiki/Auto_Attack)].
- **Swing time** = weapon speed / (1 + haste) [S: [Attack speed](https://warcraft.wiki.gg/wiki/Attack_speed)]. **Dual wield:** the off-hand deals 50% damage, and auto-attacks get +19% miss (24% total with the 5% base) while special attacks don't [S: [Dual wield](https://warcraft.wiki.gg/wiki/Dual_wield), flagged outdated].
- Auto-attacks build rage: rage is "normalized per second", so a slow weapon gives more per swing, not more per second [S: [Rage](https://warcraft.wiki.gg/wiki/Rage)].
- **Why it feels good:** the character keeps fighting while you think, so there's always motion and a steady flow of numbers. Each press is an *addition* on top, not the only source of action [I].

### 1.5 Cooldowns, charges and categories
- Three layers: the GCD; each ability's own cooldown; shared cooldowns (all potions share one; two warrior strikes shared one). A **lockout debuff** can stop strong effects stacking: three strong paladin abilities use a 1-minute debuff instead of a shared cooldown [S: [Cooldown](https://warcraft.wiki.gg/wiki/Cooldown)].
- **Rough tiers** from the wiki: GCD = spammable; 10 s = rotation; 90 s = often; 3 min = once a fight; 10 min = tough mini-boss; 30+ min = emergencies [S: [Cooldown](https://warcraft.wiki.gg/wiki/Cooldown)].
- **Charges:** some abilities (e.g., a roll) can be used several times quickly, then regain one charge at a time on a single recharge timer [S: [GetSpellCharges](https://warcraft.wiki.gg/wiki/API_GetSpellCharges)].
- **Hidden cooldowns** on chance effects ("procs"), commonly 45 s [S: [Cooldown](https://warcraft.wiki.gg/wiki/Cooldown)]. Chance per hit for "procs per minute" = PPM × weapon speed / 60 [S: [Proc](https://warcraft.wiki.gg/wiki/Proc)].
- **Why it feels good:** short cooldowns make a rotation; long ones make *moments* you hold back for the right time. Charges let you use several in a burst or keep them for later [I].

### 1.6 Resources: each one has a personality
| Type (WoW idea) | Rules [S] | Feel [I] |
|---|---|---|
| Rage-like (builds from fighting) | From auto-attacks and some abilities, plus **3 per hit taken, at most once per second** (8.0.1). **Decays 1.25 per second** out of combat. Cap 100 [S: [Rage](https://warcraft.wiki.gg/wiki/Rage)] | Starts empty and rewards staying in the fight; taking hits gives something back; a berserker's bar |
| Energy-like (refills at a fixed rate) | **10 per second**, continuous since 3.0.2 (before that, 20 every 2 s). Cap 100. Haste adds about 1/s per 10% [S: [Energy](https://warcraft.wiki.gg/wiki/Energy)] | Steady pacing, pooling for a burst, a precise rhythm |
| Mana-like (big pool, slow refill) | Starts full, spent by casting, refills more slowly in combat (pre-Legion, Spirit set the rate) [S: [Mana (game resource)](https://warcraft.wiki.gg/wiki/Mana_(game_resource)), flagged outdated] | Long-fight planning, "don't run dry" |
| Builder/finisher pips | Max 5 (+1 by talent). Builders add points, finishers spend all of them and grow stronger with each. Stored on the player since 6.0.2 [S: [Combo points](https://warcraft.wiki.gg/wiki/Combo_points)] | A visible count-up, then one big finishing blow that uses it all |

### 1.7 Casting, channels and pushback
- **Cast:** a bar fills and the effect lands **when it completes**. The mana is spent at the end. Moving, jumping or Esc cancels; a few abilities can be cast on the move. An interrupted bar turns red and reads "Interrupted". Haste shortens casts (1.5 s at 10% haste = 1.36 s) [S: [Cast time](https://warcraft.wiki.gg/wiki/Cast_time)].
- **Channel:** starts at once and works in ticks, the first usually after at least 1 s. Being cut short still keeps the ticks already done. Line of sight is checked only at the start [S: [Channeling](https://warcraft.wiki.gg/wiki/Channeling)].
- **Pushback:** each of the **first two hits adds 0.5 s** to a cast (so at most +1 s). For channels, each of the first two hits **removes 25% of the total duration**. Fully absorbed hits and damage-over-time ticks don't push back (rules since 3.0.2) [S: [Pushback](https://warcraft.wiki.gg/wiki/Pushback)].
- **Why it feels good:** a cast is a commitment you can see coming, the cast bar adds tension, and pushback makes "hit the caster" a real tactic without cancelling everything [I].

### 1.8 Interrupts: the "kick" moment
- An interrupt stops the cast or channel at once. It also **locks out that school of spells**: most melee interrupts lock for **3 s** on a **15 s** cooldown; a mage's counter locks 5 s on 24 s; the shortest locks 2 s on 12 s. Interrupts are instant and **off the GCD**, and lockouts have no diminishing returns [S: [Interrupt](https://warcraft.wiki.gg/wiki/Interrupt)]. Since 4.2.0, off-GCD non-damaging interrupts always hit [S: same].
- An **uninterruptible** cast is shown differently on the bar (a shield around the icon). Stuns, fears and knockbacks still cancel any cast, but they give no lockout. Using an interrupt on a target that isn't casting wastes it [S: same].
- **Why it feels good:** a clear, skill-tested reaction. Spot the dangerous cast on the bar, press one button, and be rewarded with a big "Interrupted" [I].

### 1.9 Threat, taunt, aggro and leashing
- **Threat:** 1 per point of damage. Healing gives 0.5 per point, split among the enemies that saw it. Tank modes multiply threat by **5×** (raised from 3× in 2011) [S: [Threat](https://warcraft.wiki.gg/wiki/Threat), flagged outdated].
- **Switching targets:** to pull an enemy off its current target you must beat that target's threat by **10% in melee range** or **30% at range** [S: same].
- **Taunt** forces the enemy onto you regardless of threat. Players can't be taunted [S: [Taunt](https://warcraft.wiki.gg/wiki/Taunt)]. Today's warrior taunt lasts **6 s** on an **8 s** cooldown at 30 yards and raises your threat against that target by 800% (12.0.0, Jan 2026) [S: [Taunt (warrior)](https://warcraft.wiki.gg/wiki/Taunt_(warrior_ability))].
- **Dropping threat:** some abilities remove you from threat lists, set your threat to 0 for a while, or **redirect** your threat to someone else for 4–6 s [S: [Threat](https://warcraft.wiki.gg/wiki/Threat)].
- **Aggro radius:** about **20 yards** for an enemy of your level, changing about 1 yard per level of difference (minimum 5, maximum 45). Nearby enemies of the same kind join in ("co-aggro"); some groups always pull together [S: [Aggro radius](https://warcraft.wiki.gg/wiki/Aggro_radius), from player testing].
- **Leash / evade:** an enemy dragged too far, or one that can't reach you, runs back, is immune to everything and regenerates [S: [Evade](https://warcraft.wiki.gg/wiki/Evade)].
- **Why it feels good:** threat gives tanks a job and makes "who is the enemy hitting" a readable, controllable thing. The leash stops kiting forever [I].

### 1.10 Buffs, debuffs, damage over time, dispels
- Most similar buffs don't stack; heals over time stack across casters [S: [Buff](https://warcraft.wiki.gg/wiki/Buff)].
- **Refreshing early** (players call it "pandemic" [NV]): since 6.0.1, re-applying a periodic effect keeps up to **30% of its normal duration** as a carry-over. A 15 s effect can be refreshed with under 4.5 s left at no loss, and the rule covers many short buffs too [S: [DoT](https://warcraft.wiki.gg/wiki/DoT)].
- **Haste speeds ticks** and adds extra ticks; the last one is a **partial tick**. For example, 15 s at 3 s ticks with 25% haste = 6 full ticks at 2.4 s plus a 25% tick [S: [DoT](https://warcraft.wiki.gg/wiki/DoT), [Haste](https://warcraft.wiki.gg/wiki/Haste)].
- **Dispel types:** magic, curse, poison, disease, bleed (removed from friends) and enrage (removed from enemies). Since 5.0.4, dispels that cleanse friends have an 8 s cooldown [S: [Dispel](https://warcraft.wiki.gg/wiki/Dispel)].
- **Why it feels good:** debuffs you "keep up" add a second track to watch. The 30% rule removes the fussy frame-perfect refresh [I]. Blizzard is now **cutting** how many buffs and debuffs can be active, and reviewing specs whose concentration demands are "excessive, unclear, or don't serve enjoyable gameplay" [S: [Combat for Everyone in Midnight](https://worldofwarcraft.blizzard.com/en-us/news/24235745/developer-insight-combat-for-everyone-in-midnight)].

### 1.11 Crowd control and diminishing returns (DR)
- **Kinds:** stun (can't move or act), incapacitate (a stun that breaks on damage), fear, sleep, disorient, polymorph, banish (immune and can't act), root (can't move but can act), snare/slow, daze (50% move speed). "All raid bosses are immune to all forms of crowd control" [S: [Crowd control](https://warcraft.wiki.gg/wiki/Crowd_control)].
- **DR:** within the reset window, the second use of the same kind lasts **50%**, the third **25%**, then the target is **immune** (a 2026 PvP change brings immunity one step sooner). The window is now **20 s** (12.1.0, Aug 2026; it was 18 s, then 16 s). For creatures DR is tracked per creature, mostly for stuns and taunts; since 12.0.0 creatures **halve each stun down to 1/16** instead of becoming immune [S: [Diminishing returns](https://warcraft.wiki.gg/wiki/Diminishing_returns)].
- **Why it feels good:** control is powerful but can't chain forever, so the fight never freezes [I].

### 1.12 Hit, miss and crit: one roll, as a concept
- A melee or ranged attack is decided by **one roll** against an ordered table: miss, dodge, parry, glancing, block, crit, crushing, ordinary hit. If the entries above add up past 100%, the ones below are "pushed off the table". Spells use two rolls (hit or miss, then crit or not) [S: [Attack table](https://warcraft.wiki.gg/wiki/Attack_table)].
- **For us:** the idea worth keeping is "one roll, ordered outcomes", which is cheap, testable and explainable. Most entries can go (section 2) [I].

### 1.13 Seeing it: floating combat text, nameplates, cast bars
- **Hostile nameplates** show a health bar, a **cast bar that shows whether it can be interrupted**, the debuffs *you* applied, and threat colouring for tanks. An "always show" toggle and a stacking-or-overlapping layout option exist. They were overhauled in 12.0.1 [S: [Nameplate](https://warcraft.wiki.gg/wiki/Nameplate)]. Players on Blizzard's forum say retail nameplates are capped at **60 yards** (2024; a player post, not an official number) [S, weak: [Blizzard forum thread](https://us.forums.blizzard.com/en/wow/t/nameplate-range-capped-at-60-yards/1822140)].
- **Floating combat text:** the game's own combat-text event has separate kinds for normal and **critical** damage and heals; for miss, dodge, parry, evade, immune, deflect, reflect, resist, block and absorb; for periodic heals, resource gains, interrupts, buffs starting and ending, and entering or leaving combat. Blizzard's built-in floating text runs on it [S: [COMBAT_TEXT_UPDATE](https://warcraft.wiki.gg/wiki/Event:COMBAT_TEXT_UPDATE)]. Drawing crits bigger is the usual style [NV: only add-on pages say so].
- **Blizzard's direction (2025–26):** "all information required to use abilities with intention is available in the interface"; a built-in cooldown manager, boss warnings, audio alerts; "much clearer visual and audio telegraphs"; sometimes "an extra second or two to react" [S: [Combat for Everyone](https://worldofwarcraft.blizzard.com/en-us/news/24235745/developer-insight-combat-for-everyone-in-midnight), [Combat Philosophy and Addon Disarmament](https://news.blizzard.com/en-us/article/24246290/combat-philosophy-and-addon-disarmament-in-midnight)].
- **Why it feels good:** each press is confirmed instantly (number, sweep, sound), and danger is readable at a glance (a cast bar on a plate) [I].

### 1.14 Combat feel: what GDC talks say about hits
- **Hitstop:** "the period on an impact where both characters freeze before playing the rest of the animations". It's more code than animation, and "not all games have or need it" [S: Mariel Cartwright, GDC China 2014, [slides](https://www.gdcvault.com/play/mediaProxy.php?sid=1021657)].
- **Anticipation:** "even one frame of anticipation is enough". Player characters "need to move quicker than enemies to be responsive", while enemies "need to give the player time to react, so they need more anticipation". A move is anticipation, smear, attack, return to idle [S: same].
- **Camera shake:** keep a "trauma" level from 0 to 1; damage adds 0.2 or 0.5; it drops linearly; shake = trauma² or trauma³ ("Trauma .30, .60, .90 means 3%, 22%, 73% shake"). In 3D, **rotational** shake feels "nice" and translational is "super lame". Use smooth noise (Perlin), not random values [S: Squirrel Eiserloh, GDC 2016, [slides](https://media.gdcvault.com/gdc2016/Presentations/Eiserloh_Squirrel_JuicingYourCameras.pdf)].
- **Satisfying hits** are "usually achieved with things like hit pause, screen flash, camera shake"; the same talk advises to "transform opportunities to fail into opportunities to feel cool" [S: Until You Fall, GDC 2020, [slides](https://media.gdcvault.com/gdc2020/presentations/Until_You_Fall_Bennett_Dave_Jalbert_Patrick.pdf)].
- **Animation cancelling:** another MMO's team kept its fast, cancel-friendly combat but made sure "if an ability is successful, you should be able to see it impact"; they "obscure the first few milliseconds of the interrupting ability" instead [S: [ZOS staff post, 2016](https://forums.elderscrollsonline.com/en/discussion/comment/2668539)].
- **Camera changes feel:** God of War's close, player-controlled camera "fundamentally changes how combat feels", and old techniques had to be replaced [S: Mihir Sheth, GDC 2019, [page](https://gdcvault.com/play/1026085/Evolving-Combat-in-God-of)]. I found no GDC talk on WoW's own combat [gap].

---

## 2. What a solo game keeps vs drops

| Mechanic | Solo verdict | Why [I unless marked] |
|---|---|---|
| Locked target + Tab + click + soft target | **Keep** | The heart of the WoW feel; works the same solo |
| GCD + queue window | **Keep** (length per character) | The rhythm; cheap to build |
| Auto-attack swing timer | **Keep** (as a mode; see Q4) | Keeps the screen busy between presses |
| Cooldown tiers, charges | **Keep** | Moments to save and spend; charges suit the roll |
| One resource per character | **Keep** | Makes each card play differently, which suits ~25 cards |
| Player casts + pushback | **Keep, light** | Mostly for slow giants and casters (Gorran's slam is already a 3.2 s wind-up) |
| **Enemy** casts + interrupts | **Keep, top priority** | The most "WoW" moment a solo player gets: read the bar, press the interrupt |
| Buffs/debuffs, 30% refresh rule | **Keep, few at a time** | Blizzard itself is cutting the number to track [S: Midnight post] |
| Crowd control + DR | **Keep, simple** | Stuns, slows, knock-ups; one DR rule (100/50/25/immune, 20 s) |
| Threat tables | **Drop raid-style; keep a tiny version** | Alone, the enemy always hits you. Threat matters only for companions or pets: who the enemy hits among Tyler and his helpers |
| Taunt | **Keep for companions** (and maybe tank-style cards) | A companion "tank" taunts what attacks Tyler, as WoW's NPC followers do [S: [Follower Dungeon](https://warcraft.wiki.gg/wiki/Follower_Dungeon)] |
| Hit/miss/parry/glancing/crushing/level tables | **Drop**, keep crits | Misses feel bad in an action game; keep "one roll, ordered outcomes" for crit (and maybe enemy block when hit from the front) |
| Spell-school lockout per school | **Simplify** | Lock out the interrupted *attack* (or that element) for 3 s |
| Stat soup (hit, expertise, ratings) | **Drop** | One haste number and one crit number are enough for now |
| Addons, macros, 40-button bars | **Drop** | Blizzard is moving the same way (fewer buttons, less to track) [S: Midnight posts] |

**How solo WoW content stays fun** (and what to borrow):
- **NPC companions in roles.** Follower dungeons (10.2.5, Jan 2024) fill a group with an NPC tank, healer and damage dealers who are "very reactive as to emulate real dungeon gameplay with other players": the tank taunts, healers dispel the player, they interrupt casts. With "Dungeon Assistance" off, they follow the player and only engage what the player attacks first, and the player always leads [S: [Follower Dungeon](https://warcraft.wiki.gg/wiki/Follower_Dungeon)]. Delves (11.0.2, Aug 2024) are 10–15 minute mini-dungeons for 1–5 players with one levelling companion who can tank, heal or deal damage, and who carries one combat and one utility "curio" [S: [Delve](https://warcraft.wiki.gg/wiki/Delve)].
- **Pet commands:** Attack, Follow, Stay, and modes Assist, Defensive, Passive; the pet's bar sits above the player's [S: [Pet](https://warcraft.wiki.gg/wiki/Pet)].
- **Readable danger instead of reflex tests:** clearer telegraphs, an extra second to react, fewer simultaneous events, less APM [S: Midnight posts].
- **Learning help:** a "next ability" highlight and an optional one-button mode with "a small GCD penalty" (11.1.7) [S: [Blizzard Watch](https://blizzardwatch.com/2025/05/01/wow-combat-assistant-rotation-patch-11-1-7/)]. For us, that's a later accessibility option [I].
- **For Immersive Anima** [I]: enemies that *cast* (interruptible bars), bosses with 2–3 telegraphed attacks and a second phase (already on tonight's bosses card), short rotations of 4–6 buttons, and later one companion in Assist mode. The project's companion research points toward a small cast of recruitable heroes (project doc `research/2026-10-11-game-design-5-town-trade-world.md`), and threat is the system that lets them fight beside Tyler.

---

## 3. Engineering plan for this game

### 3.1 The shape (all new pieces are small scripts; no new `class_name` globals)

```
keys (slot actions: attack, special, skill_1..6, roll, guard, target_next, target_prev, target_clear)
  │
Player (CharacterBody3D)
  ├─ targeting   scripts/combat/targeting.gd      locked target, soft target, mouse-over, Tab cycle
  ├─ abilities   scripts/combat/ability_runner.gd GCD, queue window, cooldowns, charges, casts, channels, costs
  │                 └─ plays moves through ─▶ combat (player_combat.gd, TODAY): animation, hit times, cone strike, hit stop
  ├─ auto_attack scripts/combat/auto_attack.gd    swing timer ─▶ combat.light() on the target
  ├─ resource    scripts/combat/resource_pool.gd  Heat / Quake / later others
  └─ status      scripts/combat/status_host.gd    buffs, debuffs, control, DR
Enemies (group combat_target): + status (added on demand) + threat (threat_table.gd, added on demand) + cast state in their AI
HUD: scripts/ui/hotbar.gd, scripts/ui/target_frame.gd, scripts/ui/nameplates.gd, pooled combat text in combat_fx.gd
Data: res://data/combat/abilities.json, statuses.json, rules.json (+ a "combat" block in each character record)
```

Principles [I]:
1. **Damage stays in `moves.json`** (one place). An ability adds the WoW rules around a move: GCD, cooldown, cost and gain, target rule, cast or channel, and on-hit extras.
2. **One clock.** Each runner counts `_physics_process` delta, as `player_combat.gd` already does with `_clock`. There are no Timer nodes per cooldown: Godot timers update at most once per frame and "may cause the timer to end inconsistently", especially under about 0.05 s [S: [Godot 4.7 Timer](https://docs.godotengine.org/en/stable/classes/class_timer.html)]. The clock uses scaled time, so hit stop (`Engine.time_scale = 0.05`) freezes cooldowns too, which is fair and consistent [I].
3. **Distance and angle only**, as the combat contract requires. No Area3D: its overlap lists update "once during the physics step" [S: [Godot Area3D](https://docs.godotengine.org/en/stable/classes/class_area3d.html)] and add nothing here [I].
4. **JSON, not `.tres`**, for the records. This matches the house rule that numbers live in `res://data/combat/*.json`. Godot Resources load once and are shared [S: [Godot Resources](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html)]; they're fine later as an editor convenience, but are never loaded from `user://` (menus report rule).
5. **The hit contract only grows.** Optional keys `ability`, `crit`, `periodic` and `threat_mult` are added; nothing is renamed. Today's targets read a fixed set of keys (amount, kind, dir, point, knockback, stagger, source) and never loop over the dictionary (`scripts/sparring/*`, `scripts/ambient/*`), so extra keys are safe [S: code].

### 3.2 Ability records (`res://data/combat/abilities.json`, schema 1)

| Field | Meaning | Default |
|---|---|---|
| `name`, `icon` | Display name (original!) and icon id | — |
| `move` | A `moves.json` id that gives animation, hit times, reach, cone, damage; empty = no move | "" |
| `gcd` | `"normal"` (the character's GCD), `"none"` (off-GCD), or seconds | "normal" |
| `cooldown`, `charges`, `recharge` | Own cooldown; charges with one recharge timer | 0, 1, = cooldown |
| `shared` | Shared-cooldown group id (potions etc.) | "" |
| `cast`, `channel`, `ticks` | Cast seconds (effect at the end) or channel seconds with N ticks | 0, 0, 0 |
| `while_moving` | May be used while moving (else movement cancels the cast) | true for instants |
| `interruptible` | Whether enemies can stop it (player abilities: for enemy versions) | true |
| `cost`, `gain` | `{"heat": 20}`; `"spend_all": true` for finishers | {} |
| `target` | `"enemy"`, `"self"`, `"ally"`, `"cone"` (no target needed), `"around"`, `"ground"` | "enemy" |
| `range`, `facing`, `auto_face` | Metres (minus the target's `hit_radius`); allowed arc in degrees; snap to face if within 150° | 3.0, 120, true |
| `strike` | `"target"` (only the locked target), `"cone"` (all in the cone, as today), `"target_first"` | "target" |
| `on_hit` | Extra effects per hit: `apply_status`, `interrupt`, `gain`, `taunt`, `damage_mult` | [] |
| `effects` | Effects at once (for move-less abilities) | [] |
| `threat_mult`, `move_scale`, `cancel_after` | Threat factor; movement speed while it plays; seconds after the last hit when roll/guard may cancel | 1.0, move's, 0.15 |

Example (all names and numbers invented and tunable). Three moves are new entries for `moves.json`, each on a clip the shared library already has: `korvax_chop` (Sword_Attack), `korvax_scar` (Melee_Hook), `korvax_tail_snap` (Punch_Jab, quick, until a tail swing exists). The auto-attack keeps the light combo clips, so abilities look different from plain swings:

```json
{
 "schema": 1,
 "abilities": {
  "korvax_sunfang_chop": {"name": "Sunfang Chop", "icon": "sunfang_chop", "move": "korvax_chop",
    "gcd": "normal", "gain": {"heat": 15}, "target": "enemy", "range": 3.0, "strike": "target_first"},
  "korvax_static_scar": {"name": "Static Scar", "icon": "static_scar", "move": "korvax_scar",
    "gcd": "normal", "cost": {"heat": 20}, "target": "enemy", "range": 3.5,
    "on_hit": [{"type": "apply_status", "status": "static_scar"}]},
  "korvax_tail_snap": {"name": "Tail Snap", "icon": "tail_snap", "move": "korvax_tail_snap",
    "gcd": "none", "cooldown": 15.0, "target": "enemy", "range": 3.5, "facing": 180,
    "on_hit": [{"type": "interrupt", "lockout": 3.0}], "spend_if_wasted": false},
  "korvax_crest_flare": {"name": "Crest Flare", "icon": "crest_flare", "move": "",
    "gcd": "none", "cooldown": 45.0, "target": "self",
    "effects": [{"type": "apply_status", "status": "crest_flare"}, {"type": "taunt", "radius": 8.0, "seconds": 4.0}]},
  "korvax_noon_breaker": {"name": "Noon Breaker", "icon": "noon_breaker", "move": "korvax_special",
    "gcd": "normal", "cooldown": 6.0, "cost": {"heat": 40, "spend_all": true}, "target": "around",
    "on_hit": [{"type": "damage_mult", "per_resource": 0.015}]},
  "korvax_twin_gale": {"name": "Twin Gale", "icon": "twin_gale", "move": "korvax_heavy",
    "gcd": "normal", "channel": 2.6, "ticks": 3, "cost": {"heat": 25}, "target": "cone", "while_moving": false}
 }
}
```

The character record gets one data block, so a new character is still a model plus a record, with no new code:

```json
"combat": {"gcd": 1.0, "gcd_hasted": false, "haste": 0.0, "crit": 0.1, "crit_mult": 2.0,
  "resource": {"id": "heat", "name": "Heat", "max": 100, "start": 0, "decay_per_s": 1.25, "decay_delay": 4.0,
               "on_swing_hit": 8, "on_hit_taken": 3, "on_hit_taken_every": 1.0},
  "auto_attack": {"mode": "auto", "swing": 1.3, "reach": 2.8, "cleave": false},
  "hotbar": ["korvax_sunfang_chop", "korvax_static_scar", "korvax_tail_snap", "korvax_crest_flare", "", ""],
  "special": "korvax_noon_breaker", "heavy": "korvax_twin_gale", "roll": {"charges": 2, "recharge": 4.0}}
```

**A useful mapping from today's moves to WoW ability types** [I]: moves whose hits land inside the GCD are **instants** (light, special). Multi-hit moves are **channels** (Korvax's 2.6 s heavy, 3 hits). Moves whose payoff comes at the end are **casts** (Gorran's heavy: the slam lands at 3.2 s). So Gorran feels like a slow caster-giant (GCD 1.5 s, casts that can be pushed back) and Korvax like a fast berserker (GCD 1.0 s, instants), with no new animation work.

**Korvax starter kit** (example): 1 Sunfang Chop (builder) · 2 Static Scar (damage over time, 12 s) · 3 Tail Snap (interrupt, off-GCD, 15 s) · 4 Crest Flare (defence buff and taunt, off-GCD, 45 s) · R Noon Breaker (finisher, spends all Heat) · F hold Twin Gale (channel) · Ctrl roll (off-GCD, 2 charges). **Gorran** (example): resource "Quake" (builds from every heavy step and hit, slow decay), GCD 1.5 s, heavy = a 3.2 s cast that pushback can delay, a stomp that stuns (with DR), and a wide taunt.

**Status records** (`statuses.json`):

```json
{"schema": 1, "statuses": {
  "static_scar": {"name": "Static Scar", "kind": "debuff", "icon": "static_scar", "duration": 12.0, "tick": 2.0,
    "tick_hasted": true, "refresh": "carry_30", "max_stacks": 1, "dispel": "storm",
    "per_tick": [{"type": "damage", "amount": 6, "element": "storm"}]},
  "crest_flare": {"name": "Crest Flare", "kind": "buff", "duration": 6.0, "mods": {"damage_taken": 0.7}},
  "stun": {"kind": "debuff", "duration": 2.0, "control": "stun", "dr": "stun"},
  "daze": {"kind": "debuff", "duration": 4.0, "control": "slow", "mods": {"speed": 0.5}}
}}
```

`rules.json` holds the shared knobs: `gcd_floor_ratio` 0.5, `queue_window` 0.4, `tab_range` 40, `tab_arc` 150, `soft_arc` 60, `soft_range` 20, `pushback` [0.5, 2], `channel_pushback` [0.25, 2], `dr_steps` [1, 0.5, 0.25, 0], `dr_reset` 20, `threat` {per_damage 1, per_heal 0.5, switch_melee 1.1, switch_ranged 1.3, melee_range 4, leash 80}, `text_pool` 32, `plates_max` 12, `plates_range` 40.

### 3.3 The ability runner: what happens on a press (in this order)
1. **Slot to ability:** `skill_3` pressed → the character's `hotbar[2]` → `korvax_tail_snap`. Rebinding only ever touches the slot action (the menus helper's design) [S: menus report].
2. **Can act?** Not while god mode flies, knocked out, stunned or silenced (status), or while a menu is open. Then fail quietly, with no message spam [I].
3. **Off-GCD** abilities skip the GCD part of step 4 and step 8a. A running cast still blocks them unless the ability says `during_cast: true` (interrupts and defensives may) [I].
4. **Busy?** If a GCD, cast or channel is running: when it ends in ≤ `queue_window` (0.4 s), **queue** the press (one slot; a newer press replaces it; the slot gets an outline), else fail "not ready" (a small red flash on the slot) [S: SQW; I: details].
5. **Cooldown/charges** → fail "on cooldown" (the slot shakes).
6. **Resource** → fail "not enough Heat" (the bar pulses).
7. **Target:** `enemy` resolves `anyenemy` (locked target, else soft target); if none, fall back to `cone` if the ability allows it, else fail "no target". Range = distance − `hit_radius`. Facing: inside `facing`/2 is fine; within 150° with `auto_face`, snap the body round over about 0.08 s; else fail "face your target" [S: idea from UnitId/soft targeting; I: numbers].
8. **Start:** (a) GCD = base / (1 + haste), not below base × 0.5 (and not hasted if `gcd_hasted` is false); (b) instants spend the cost and start the cooldown now, and call `combat.start_move(move, opts)`; (c) casts show the cast bar, then at completion re-check range, spend, start the cooldown and play the move; (d) channels play the move with ticks [S: GCD, cast rules; I: when the cooldown starts for casts, NV in WoW].
9. **Cast or channel interrupted** (roll, stun, moving when `while_moving` is false): no spend, the GCD is cancelled, the bar shows "Interrupted" in our style, and a lockout applies if an enemy interrupt caused it [S: interrupt and GCD rules].
10. **Queued press fires** on the frame the GCD or cast ends, after re-checking 2–7 [I].
11. **Hold to repeat:** holding a skill key keeps re-queueing it, like Blizzard's "Press and Hold Casting" accessibility option [S: Dragonflight accessibility post]. It means fewer presses for the same fight [I].

Signals for the UI and tests: `gcd_started(len)`, `cooldown_started(id, len)`, `cast_started(id, len, interruptible)`, `cast_progress`, `cast_finished(id)`, `cast_interrupted(id)`, `queued(id)`, `failed(id, reason)`, `charges_changed(id, n)`.

### 3.4 `player_combat.gd` edits (additive, keep every current behaviour and test)
- `start_move(id, opts := {})`: `opts.only_target` (strike just that node, still inside reach + cone), `opts.damage_mult`, `opts.on_hit` (Callable per landed hit), `opts.ability` (written into the hit dictionary).
- `move_busy() -> bool`, `move_time_left() -> float` for the runner and auto-attack.
- R and F-hold call into the runner when it exists (`abilities` child present), else fall back to today's `special()`/`heavy()`. Today's `_cooldowns` stays for roll until roll charges move to the runner.
- Crits: roll once per landed hit in `_strike` (`crit` from the record), multiply the amount, set `hit.crit = true` [I].

### 3.5 Targeting (`targeting.gd`, child `targeting` of the Player)
- **Tab / Shift+Tab** (new actions `target_next` / `target_prev`): candidates are live `combat_target` nodes within `tab_range` (40 m) and inside a `tab_arc` (150°) in front of the **camera**. They are sorted nearest first, and repeated presses walk the list. A dead or out-of-range (> 60 m) target clears itself [S: idea from TargetNearestEnemy; I: numbers].
- **Click to target:** project each candidate to the screen with `Camera3D.unproject_position` (skip when `is_position_behind`) and pick the nearest one inside a circle sized from its `hit_radius`. This needs no physics shapes and matches the contract [S: [Godot Camera3D](https://docs.godotengine.org/en/stable/classes/class_camera3d.html); I: method]. It plugs into the existing left-click path in `player.gd` (click without drag), which falls back to today's `_click_pick` for usable things.
- **Mouse-over:** the same screen test each frame gives `mouseover`, highlighted and shown on its plate; abilities may later use it for "cast on mouse-over" [S: `mouseover` token idea; I].
- **Soft target:** when nothing is locked, the best enemy in a 60° arc in front of the avatar within 20 m (score = angle weight + distance). It gets a smaller, dimmer marker than a locked target, so F and abilities still "just work" for action play [S: soft targeting idea; I: numbers].
- **Clear:** `target_clear`. Coordinate with the menus helper: in WoW, Esc first clears the target and only then opens the menu [NV; a 2020 forum thread describes exactly this two-press behaviour, seen in search results only], so either give Esc that two-step behaviour or use another key.
- **Flying (god mode):** targeting may still work, but abilities and auto-attack don't run (header rule) [S: header].
- Target marker: a toon ground ring under the target (our own art) + target frame on the HUD (name, health, cast bar, statuses).

### 3.6 Hotbar (`scripts/ui/hotbar.gd` + scene)
- Bottom centre, 6 slots (`skill_1..skill_6`, default keys 1–6), plus two wider slots showing R (special) and F-hold (heavy), the resource bar above, and the player's cast bar above that [I; slot count is Q2].
- Per slot: icon; **cooldown sweep** with `TextureProgressBar` in `FILL_COUNTER_CLOCKWISE` (or clockwise) mode with `radial_initial_angle` and `radial_fill_degrees` [S: [Godot TextureProgressBar](https://docs.godotengine.org/en/stable/classes/class_textureprogressbar.html)]; a lighter **GCD sweep** on every GCD ability; seconds text from 2 s left; **key label read live** from InputMap (so rebinding updates it); tints for out-of-range (red), not-enough-resource (blue) and on-cooldown (grey); a press flash; queued outline; charges count; a glow when a proc makes it worth pressing (sparingly: Blizzard lists many procs lighting up buttons at once as a problem it is reviewing) [S: Midnight post; I].
- The hotbar sleeps while the M map or the card picker is open, because both read number keys directly today (the menus helper's "context" layer is the clean home for this rule) [S: code, menus report; I].
- Style: the game's HUD look (dark glass, teal/gold), one Theme resource from the menus helper. Icons: simple flat-colour glyphs made in-house [I].

### 3.7 Auto-attack loop (`auto_attack.gd`)
- **Mode "auto" (the WoW feel):** starts when Tyler uses a hostile ability on a target or taps F with a target (F tap = "attack"); stops on target death, target clear, flying or knockout; pauses out of reach (reach + `hit_radius`) or outside 180° facing, and resumes when back in [S: Auto Attack rules].
- **Swing time** = `swing` / (1 + haste) [S]. Each swing calls `combat.light()` with `only_target`, so the **existing light combo plays automatically**, one move per swing, alternating axes. It's dual-wield in look without a second timer, which is cheap [I]. Each landed swing adds `on_swing_hit` Heat.
- **During an ability's move:** the swing still lands as a quick hit (number + spark, no animation), so "white damage" keeps flowing, or it waits until the move ends (data `swing_during_moves`: `"land"` or `"wait"`). Either way the swing timer keeps running [I; WoW detail NV].
- **Mode "manual" (today):** F tap and hold behave exactly as now; every landed light hit counts as a swing for resource gain. A data switch picks the mode per character or in settings (Q4).

### 3.8 Resources (`resource_pool.gd`)
- One pool per actor from the record: `max`, `start`, `regen_per_s` (energy-like), `decay_per_s` + `decay_delay` (rage-like), `on_swing_hit`, `on_hit_taken` (at most once per `on_hit_taken_every`), `on_ability`. Signals `changed(value, max)`. Pip types (`"pips": 5`) for builder/finisher cards [S: rules from Rage/Energy/Combo points; I: shape].
- HUD bar in the character's colour above the hotbar; the target frame shows enemy health only.

### 3.9 Casts, enemy casts and interrupts
- **Player casts:** a cast bar above the hotbar; pushback +0.5 s per hit for the first two hits; channels lose 25% per hit for the first two; Q guard (or a "steady" buff) prevents pushback [S: Pushback; I: guard].
- **Enemy casts (the big one):** each monster or boss attack in its data gets `cast` (= today's `windup_s`), `interruptible`, and a display name. The WINDUP state shows a **cast bar on the nameplate**: interruptible bars in one look, uninterruptible ones in another with a lock or shield glyph, all our own art [S: idea from Interrupt/Nameplate].
- **What breaks a wind-up:** today any hit with stagger does (`ambient_monster.gd:175`). For the WoW feel, only **interrupts, stuns, or hits above a "poise" threshold** should break it (data `windup_breaks_on`). The interrupt button then matters, and light hits stop cancelling everything. Pair it with **periodic hits never staggering** (`hit.periodic`), or a damage-over-time effect would stun-lock monsters [S: code; I: fix].
- **Interrupt result:** the cast stops, the enemy enters RECOVER, a 3 s lockout falls on that attack (or element), and a big "Interrupted!" text with a 0.06 s hit stop plays [S: lockout idea; I: numbers]. A wasted interrupt on a non-caster doesn't spend its cooldown (`spend_if_wasted: false`). That's kinder than WoW, which wastes it [S: Interrupt; I: choice].

### 3.10 Status effects, crowd control, DR (`status_host.gd`)
- Added on demand as child `status` of any combat actor. It holds active statuses `{id, source, ends_at, next_tick, stacks}`, ticks on the shared clock, and applies `mods` (damage_taken, speed, haste) and `control` (stun, root, slow, silence).
- Periodic damage goes through `take_hit` with `periodic: true`, `stagger: 0`, `knockback: 0`, so the targets need no change except the stagger skip above [I].
- **Refresh:** `carry_30` keeps up to 30% of the base duration; haste-scaled ticks with a partial last tick [S: DoT].
- **DR:** per target and category, steps 1, 0.5, 0.25, then immune, reset 20 s after the last one ends [S: DR]. Bosses: WoW makes raid bosses immune to all crowd control [S: CC]; we could keep stuns and fears off bosses but let slows work, and give them a "poise" bar that heavy hits wear down instead [I].
- **AI hooks** (small edits in `ambient_monster.gd` and the boss script): read `status.is_stunned()`, `status.speed_mult()`, `status.can_act()` each tick.
- UI: up to 4 debuffs from the player on plates and target frame (icon, stacks, sweep); player buffs in a short row by the resource bar. Keep it few [S: Midnight post].

### 3.11 Threat and companions (later; solo default = today)
- `threat_table.gd` added to an enemy when anyone damages it. It holds `actor → threat`: damage × `threat_mult` (× 5 for a tank companion), heals × 0.5 split among engaged enemies. The current victim changes only when someone beats it by 10% within melee range or 30% beyond it. Taunt forces the switch for `seconds`. The leash (the give-up distance, about 80 m on the bosses card) clears the table, and the enemy heals and is immune while it walks back (evade) [S: Threat, Taunt, Evade rules].
- **Solo:** the table has one entry, so the behaviour equals today's "the player hit me, chase the player" [I].
- **Companion brain** (when Tyler wants one): the same ability runner with a priority list per role. The tank taunts whatever attacks Tyler; the healer heals Tyler below 60%; the damage dealer attacks Tyler's target; any of them interrupts enemy casts after a reaction delay (0.5–1.0 s). Modes Assist (default: only engage what Tyler attacks, like follower dungeons with assistance off), Defensive and Passive; commands Attack, Follow, Stay [S: Follower Dungeon, Pet; I: numbers]. A cap keeps Tyler the star, e.g. companions interrupt only some of the time [I].
- Aggro radius from monster data (today about 20 m, close to WoW's ~20 yards, about 18 m); co-aggro for packs of the same kind within that radius [S: Aggro radius; I].

### 3.12 Floating combat text (inside `combat_fx.gd`, same `number()` signature + optional style)
- **Pooled `Label3D`s** (32), billboarded, `fixed_size`, `no_depth_test`, outlined [S: [Godot Label3D](https://docs.godotengine.org/en/stable/classes/class_label3d.html)]. Warm up the digit glyphs at load, because big font sizes "require more time to render new characters, which can cause stuttering" [S: same].
- Styles [I]: normal hits (white-gold), **crits** larger with a quick pop (scale 1.6 → 1.0 in 0.12 s) and a tiny hit stop, periodic ticks small and element-tinted, heals green, damage taken red on Tyler, words (Dodge, Immune, Interrupted!, Blocked). Stack offsets so numbers don't overlap; merge ticks within 0.1 s; at most N per second per target.

### 3.13 Nameplates and target frame (`nameplates.gd`)
- 2D Controls on a CanvasLayer, placed with `unproject_position`, hidden when `is_position_behind` (Godot's documented pattern) [S: Godot Camera3D]. The 12 nearest enemies within 40 m get one each from a pool.
- Contents: name, health bar, **cast bar with an interruptible or locked look**, up to 4 of Tyler's debuffs, an edge colour for "attacking you" vs "attacking a companion", and a bigger plate with brackets for the locked target. Plates fade with distance [S: Nameplate contents; I: layout].
- The existing 3D health bars (sparring targets, monsters) stay as fallback; a setting hides them once plates are proven [I].

### 3.14 Feel layer (cheap upgrades to what exists)
- **Hit stop:** keep 0.05 s on heavy hits; add 0.05–0.08 s on crits and interrupts (data) [S: Cartwright; I: numbers].
- **Shake:** swap today's random sideways offsets for **small rotations** (pitch, yaw, roll) driven by smooth noise, amplitude = trauma³, with light hits adding 0.2 and heavy 0.5. Keep the menus helper's camera-shake setting as a multiplier [S: Eiserloh; I: mapping].
- **Anticipation:** player abilities land within 0.1–0.3 s of the press (today's light hits land at 0.18–0.25 s: good); enemy casts run 0.8–2.5 s with a cast bar and ground marker [S: Cartwright, Blizzard "extra second or two"; S: moves.json].
- **Cancel windows:** after a move's last hit + `cancel_after`, roll, guard or the next ability may cut the recovery, so the impact always shows first [S: ZOS principle; I: numbers].
- **Big cooldowns are visible:** play the character's aura on major ones (`play_aura` exists) [S: Watcher on telegraphing cooldowns; I].

### 3.15 How it layers on today's combat (no rebuild)

| Today | With the WoW layer | Files touched |
|---|---|---|
| F tap light combo | "auto": swing timer plays the light combo on the target, F tap = attack. "manual": unchanged | new `auto_attack.gd`; `player_combat.gd` (opts) |
| F hold heavy | The "heavy" ability on the GCD (Korvax: channel; Gorran: 3.2 s cast with pushback) | runner wraps `heavy()` |
| R special | The "special" ability: GCD + 6 s cooldown + cost (finisher) | runner wraps `special()` |
| Ctrl roll | Off-GCD, 2 charges, cancels casts and channels | runner charges; `do_roll()` unchanged |
| Q guard | Off-GCD hold; cancels casts; stops pushback | unchanged; runner listens |
| (new) 1–6 | Hotbar abilities on `skill_1..6` | `hotbar.gd`; menus slot actions (+ `skill_5/6` if wanted) |
| (new) Tab, Shift+Tab, click | Targeting, target frame, marker | `targeting.gd`, `target_frame.gd`, `project.godot` actions |
| Damage number | Pooled text with crit/heal/word styles | `combat_fx.gd` |
| 3D health bars | Nameplates with cast bars and debuffs | `nameplates.gd` (old bars as fallback) |
| Monster/boss WINDUP | Enemy cast: bar on plate, interruptible flag, only interrupt/stun/poise breaks it, periodic hits don't stagger, status hooks, threat table | `ambient_monster.gd`, boss script, `data/life/monsters.json` |
| Camera shake | Rotational noise shake | `player.gd` `_process` |

Every edit is additive. Each new node is looked up with `get_node_or_null`, so scenes without it (tests, old regions) behave as today [I].

### 3.16 Test slices, in order (each ships alone; headless tests in `tests/`, run through `heavy.sh`; the whole `tests/run_all.sh` must stay green)

| # | Slice | Pass when (fail otherwise) |
|---|---|---|
| 0 | Data loader: `abilities.json`, `statuses.json`, `rules.json`, the record's `combat` block | All records load; a bad record (missing move, unknown effect) is reported by name and skipped, never a crash; existing tests pass |
| 1 | Runner core (no UI): GCD, queue, cooldowns, charges, off-GCD | Korvax GCD 1.0 s; a press at 0.7 s fires at 1.0 s ± 1 physics frame; a press at 0.5 s is refused, not queued; a newer press replaces the queued one; an off-GCD ability fires during the GCD; 2 roll charges, the 3rd refused, one back after 4 s; 50% haste: 1.5 s GCD → 1.0 s and never below 0.75 s; unhasted flag respected |
| 2 | Targeting | 3 dummies ahead at 5/10/15 m + 1 behind: Tab ×3 visits 5, 10, 15 and never the one behind; Shift+Tab reverses; a screen click on a dummy targets it; clear works; a dead target clears; a soft target appears with nothing locked |
| 3 | Hotbar UI | 6 slots + R + heavy render; rebinding `skill_1` updates its label within a frame; sweep value = remaining/total ± 2%; out-of-range tint flips at the range edge; queued outline shows |
| 4 | Auto-attack | Target at 2 m: swings every 1.3 s ± 1 frame (0.87 s at 50% haste); at 10 m none; back in range resumes; god-mode flying: none; swing during a move lands per the `swing_during_moves` rule |
| 5 | Resource | Heat +8 per landed swing, +3 per hit taken at most once a second, decays 1.25/s after 4 s out of combat; abilities refused when short; the finisher spends all and scales damage |
| 6 | Casts + enemy casts + interrupts | Player 2 s cast hit once ends at 2.5 s, max +1.0 s; moving cancels unless `while_moving`; a test caster's 2 s cast interrupted at 1 s stops, shows "Interrupted!", 3 s lockout, Tail Snap on 15 s; an uninterruptible cast ignores it but a stun cancels it; a light hit no longer breaks a wind-up |
| 7 | Statuses + CC + DR | 12 s / 2 s debuff = 6 ticks; with 25% haste ticks at 1.6 s plus a partial last tick; refresh with 3 s left gives 15 s; a stun stops monster AI 2 s, then 1 s, 0.5 s, immune; resets 20 s later; periodic ticks never stagger |
| 8 | Combat text + nameplates | 50 hits in 1 s never exceed 32 labels and create no new nodes after warm-up; crit text larger; ≤ 12 plates; a plate hides behind the camera; the cast bar shows on a plate during an enemy cast |
| 9 | Threat + companion stub | Stub companion at 120 vs player 100 in melee: the enemy switches; at 105 it doesn't; a ranged companion needs > 130; taunt switches at once and holds 6 s; leash at 80 m clears and heals; a flying player is never chosen |
| 10 | Feel + speed + Tyler's playtest | Clearing fight with 6 enemies, plates, text and auto-attack keeps the lead's laptop GPU check above 60 FPS; Tyler plays 10 minutes; every change after that is a data edit |

### 3.17 Cheap vs expensive routes

| Route | What | Rough size [I, estimate] | Trade-off |
|---|---|---|---|
| **A: Cheap (recommended)** | Section 3 as written: JSON records, one runner, today's moves for animation, distance checks, 2D plates, built-in Controls, threat only when companions arrive | Slices 0–8: about 6–8 helper runs of 60–120 min each | Fast, testable, reversible; limited to animations we already have (UAL clips) |
| **B: Medium** | + an AnimationTree upper-body layer, so casts can play while the legs keep running. The tree has filters to "control individually which tracks get blended" and OneShot nodes with fade in/out [S: [Godot AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html), [OneShot](https://docs.godotengine.org/en/stable/classes/class_animationnodeoneshot.html)]. Also companion AI with roles, a haste/crit stat line from gear, and an in-game tuning panel | + 4–6 runs | The avatar's AnimationPlayer state machine (`avatar.gd`) has to move to a tree; that's the riskiest edit |
| **C: Expensive** | A full gameplay-ability framework (tags, attributes, effect stacks). The earlier project research lists the GodotGAS addon (MIT) as a *candidate only* [project doc `archive/research/2026-10-11-game-design-notes-6.md`, not verified tonight; no installs]. Also talents, raid-style encounters with roles, networking | Many runs | Powerful but heavy; changes how all combat code is written |

### 3.18 Lock-ins (decide early; hard to change later)
1. **Slot actions** (`skill_N`, `attack`, `special`): already chosen by the menus helper. Keep [S].
2. **Ability record schema:** version it (`"schema": 1`) and migrate step by step, like the saves [I].
3. **One scaled clock:** hit stop freezes cooldowns. Decide now; changing it later re-tunes every timing [I].
4. **GCD length per character:** animations, enemy wind-ups and ability counts are all tuned around it [I].
5. **Targeting model** (locked + soft + cone fallback): enemy density, ranges and encounter design grow around it [I].
6. **Resource per character:** every kit is built on it [I].
7. **Hit contract:** only add optional keys; never rename [I].
8. **Wind-up rule** (only interrupts, stuns or poise break casts): this changes how every monster feels, so keep it as a per-monster data switch [I].

---

## 4. Questions for Tyler (each has a default the build can use until he answers)

1. **Camera:** the current camera is already an MMO mouse camera (left-drag orbit, right-drag steer, free cursor). Keep it and add Tab/click/soft targeting, or also add an "action mode" toggle (mouse-look with a centre soft lock)? *Default: keep today's camera + targeting; action mode later.*
2. **Hotbar slots:** how many? *Default: 6 visible (keys 1–6) with 4 filled per character now, plus R and F-hold shown beside them; later 12 with Shift+1–6 chords.*
3. **Resource per character:** *Default: Korvax "Heat" (builds by hitting and being hit, cools out of combat); Gorran "Quake" (builds slowly, decays slowly). Later: Aldric a mana-like pool, Malrec 5 pips for builders/finishers.*
4. **Does the F combo stay as the "auto-attack"?** (a) auto: the swing timer plays the light combo while a target is locked (closest to WoW); (b) manual: today's F, each landed hit counts as a swing; (c) both, picked in settings. *Default: (c) with (a) on.*
5. **GCD length:** *Default: Korvax 1.0 s (fast berserker), Gorran 1.5 s (slow giant).*
6. **Enemy casts:** give monsters and bosses interruptible cast bars, and stop light hits from cancelling their wind-ups? *Default: yes.*
7. **Companions:** one fighting companion soon (a hub pet or an NPC), and which role first? *Default: none until slice 9; then one damage dealer in Assist mode.*

---

## 5. Sources (fetched by URL on Oct 11–12, 2026, unless marked; web search was used only to find addresses; page text treated as data)

**WoW mechanics (Warcraft Wiki, fan-written; "outdated" = flagged by the wiki):** [Global cooldown](https://warcraft.wiki.gg/wiki/Global_cooldown) · [Cooldown](https://warcraft.wiki.gg/wiki/Cooldown) · [Haste](https://warcraft.wiki.gg/wiki/Haste) (outdated) · [CVar SpellQueueWindow](https://warcraft.wiki.gg/wiki/CVar_SpellQueueWindow) (outdated) · [Auto Attack](https://warcraft.wiki.gg/wiki/Auto_Attack) · [Attack speed](https://warcraft.wiki.gg/wiki/Attack_speed) · [Dual wield](https://warcraft.wiki.gg/wiki/Dual_wield) (outdated) · [Rage](https://warcraft.wiki.gg/wiki/Rage) · [Energy](https://warcraft.wiki.gg/wiki/Energy) · [Mana (game resource)](https://warcraft.wiki.gg/wiki/Mana_(game_resource)) (outdated) · [Combo points](https://warcraft.wiki.gg/wiki/Combo_points) · [Cast time](https://warcraft.wiki.gg/wiki/Cast_time) · [Channeling](https://warcraft.wiki.gg/wiki/Channeling) · [Pushback](https://warcraft.wiki.gg/wiki/Pushback) · [Interrupt](https://warcraft.wiki.gg/wiki/Interrupt) · [Threat](https://warcraft.wiki.gg/wiki/Threat) (outdated) · [Taunt](https://warcraft.wiki.gg/wiki/Taunt) · [Taunt (warrior ability)](https://warcraft.wiki.gg/wiki/Taunt_(warrior_ability)) · [Aggro radius](https://warcraft.wiki.gg/wiki/Aggro_radius) · [Evade](https://warcraft.wiki.gg/wiki/Evade) · [Diminishing returns](https://warcraft.wiki.gg/wiki/Diminishing_returns) · [Crowd control](https://warcraft.wiki.gg/wiki/Crowd_control) · [Attack table](https://warcraft.wiki.gg/wiki/Attack_table) · [DoT](https://warcraft.wiki.gg/wiki/DoT) · [Buff](https://warcraft.wiki.gg/wiki/Buff) · [Dispel](https://warcraft.wiki.gg/wiki/Dispel) · [Proc](https://warcraft.wiki.gg/wiki/Proc) · [API GetSpellCharges](https://warcraft.wiki.gg/wiki/API_GetSpellCharges) · [API TargetNearestEnemy](https://warcraft.wiki.gg/wiki/API_TargetNearestEnemy) · [UnitId](https://warcraft.wiki.gg/wiki/UnitId) · [Nameplate](https://warcraft.wiki.gg/wiki/Nameplate) · [Event COMBAT_TEXT_UPDATE](https://warcraft.wiki.gg/wiki/Event:COMBAT_TEXT_UPDATE) · [Delve](https://warcraft.wiki.gg/wiki/Delve) · [Follower Dungeon](https://warcraft.wiki.gg/wiki/Follower_Dungeon) · [Pet](https://warcraft.wiki.gg/wiki/Pet).

**Blizzard (first-party):** [Accessibility Updates in Dragonflight](https://worldofwarcraft.blizzard.com/en-us/news/23876525/) · [Developer Insight: Combat for Everyone in Midnight](https://worldofwarcraft.blizzard.com/en-us/news/24235745/developer-insight-combat-for-everyone-in-midnight) · [Combat Philosophy and Addon Disarmament in Midnight](https://news.blizzard.com/en-us/article/24246290/combat-philosophy-and-addon-disarmament-in-midnight).

**Secondary and community:** [Blizzard Watch: BfA GCD changes](https://blizzardwatch.com/2018/03/26/latest-battle-azeroth-alpha-build-puts-many-abilities-global-cooldown) (quotes the developer post) · [Blizzard Watch: Combat Assistant 11.1.7](https://blizzardwatch.com/2025/05/01/wow-combat-assistant-rotation-patch-11-1-7/) · [Maxroll: Spell Queue Window](https://maxroll.gg/wow/resources/spell-queue-window) · [Blizzard forum: nameplate range (player posts, 2024)](https://us.forums.blizzard.com/en/wow/t/nameplate-range-capped-at-60-yards/1822140) · [Allakhazam: Target](https://wow.allakhazam.com/wiki/Target_(WoW)) and [WoWInterface 2006 thread](https://wowinterface.com/forums/showthread.php?p=17836) (both seen in search results only, not fetched) · [ZOS staff post on animation prioritisation (2016)](https://forums.elderscrollsonline.com/en/discussion/comment/2668539).

**GDC:** Mariel Cartwright, "Powerful and Effective Animation", GDC China 2014 ([slides](https://www.gdcvault.com/play/mediaProxy.php?sid=1021657)) · Squirrel Eiserloh, "Juicing Your Cameras With Math", GDC 2016 ([page](https://gdcvault.com/play/1023146/Math-for-Game-Programmers-Juicing), [slides](https://media.gdcvault.com/gdc2016/Presentations/Eiserloh_Squirrel_JuicingYourCameras.pdf)) · "Until You Fall: Building Satisfying VR Combat on a Budget", GDC 2020 ([slides](https://media.gdcvault.com/gdc2020/presentations/Until_You_Fall_Bennett_Dave_Jalbert_Patrick.pdf)) · Mihir Sheth, "Evolving Combat in 'God of War' for a New Perspective", GDC 2019 ([page](https://gdcvault.com/play/1026085/Evolving-Combat-in-God-of)) · Nicolae Berbece, "Game Feel: Why Your Death Animation Sucks", GDC Europe 2015 ([page](https://gdcvault.com/play/1022759/Game-Feel-Why-Your-Death)).

**Godot 4.7 docs:** [Timer](https://docs.godotengine.org/en/stable/classes/class_timer.html) · [AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html) · [AnimationNodeOneShot](https://docs.godotengine.org/en/stable/classes/class_animationnodeoneshot.html) · [Label3D](https://docs.godotengine.org/en/stable/classes/class_label3d.html) · [TextureProgressBar](https://docs.godotengine.org/en/stable/classes/class_textureprogressbar.html) · [Camera3D](https://docs.godotengine.org/en/stable/classes/class_camera3d.html) · [Area3D](https://docs.godotengine.org/en/stable/classes/class_area3d.html) · [Resources](https://docs.godotengine.org/en/stable/tutorials/scripting/resources.html).

**Our own files:** `$B/v3_build/v3/scripts/combat/player_combat.gd`, `combat_fx.gd`, `scripts/player.gd`, `scripts/ambient/ambient_monster.gd`, `scripts/sparring/sparring_target.gd`, `scripts/avatar/avatar.gd`, `data/combat/moves.json`, `data/characters/korvax.json`, `project.godot`; role cards `common/roles/menus_v1.md`, `bosses.md`; `$S/research/reports/Game menus settings saves keybinds.md`; project docs named inline. Raw notes: `$B/research_wow/notes/web_notes.md`.

## 6. What's weak in this report
- **Not verified:** that crits are drawn bigger (add-on pages only); Esc clearing the target first; when a cast's cooldown starts; whether WoW lets auto-attacks land during instants.
- **Thin sourcing:** the 400 ms queue default is community-sourced; the 60-yard nameplate cap comes from player posts; the "metronome" quote comes through Blizzard Watch, not the original post; Haste, Threat, Dual wield and Mana pages are flagged outdated by the wiki; the Tab forward cone rests on a 2006 thread and a guide.
- **GDC:** no talk on WoW's own combat was found; three slide decks were read, the rest are session descriptions only.
- **Untested:** every number in section 3 is a proposal. Nothing was built or played tonight; slices 1, 4 and 10 are where the feel gets proven.
