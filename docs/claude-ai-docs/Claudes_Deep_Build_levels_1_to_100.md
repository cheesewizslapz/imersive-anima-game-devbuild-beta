# Claude's Deep Build: Immersive Anima, levels 1 to 100 (cap 200)

Oct 14, 2026 · @tyler

## 1. What this is

This is **Claude Proposal B**: a second, separate design of the whole game at World of Warcraft scale, with a level cap of 200, built in from day one and detailed planning only from level 1 to 100. Nothing here is locked. It never edits the draft-lock doc, the vision doc or **Claude Proposal A** ("Claude's Full Build Proposal", saved as claude-proposals/2026-10-14-PROPOSAL-A-full-build-xp-economy-arcs-NOT-LOCKED.md).

**How B differs from A.**

- **Depth.** A sketches each system in a page. B goes boss by boss, quest by quest, race by race and skill by skill.
- **Breadth.** B carries every major feature family that current WoW has, adapted to Anima: dungeons with difficulties, a keystone ladder, a weekly vault, delves, raids, world bosses, battlegrounds and arenas, professions with crafting orders, renown, collections, housing, guilds, holidays, a group finder and account-wide progress.
- **The cap.** It is 200, not 100. Levels 1 to 100 are map one and Arc 1, fully planned here. Levels 101 to 200 are reserved slots with data hooks only, because the story past 100 isn't planned yet.
- **Arc 2 left out.** B doesn't use A's Arc 2 story. Past 100 it only reserves space.

**Tags used.**

- **\[Locked\]** repeats a decision from the draft-lock doc or vision doc.
- **\[A\]** reuses a number or idea from Proposal A.
- **\[B\]** is new in this doc.
- **\[Research\]** is a fact from a page that was read, listed in section 28.

**Rules kept.**

- The lore as locked: Salarn and the tree about 1,000 years ago, the seal and the 500-year peace, the split into dragon and demon, the seven peoples, the three kingdoms, the lost human kingdom and the uprising seed.
- Every placement comes from layout v2.
- Every system lists its cheap and expensive route, with lock-in flags.
- Every name is a placeholder until the asset list is named.

## 2. The cap-200 frame

&#91;B\] The game is built for level 200 from the first line of code, but only levels 1 to 100 get content now. The XP curve already holds 200 safely: about 550 million total XP, under a quarter of the safe whole-number limit. The trap is time. Extended unchanged, level 200 would take about 8,600 hours of play, so every future arc must raise how much XP an hour of its content pays, keeping each 50-level arc to about 500 hours.

&#91;embedded content: Claude's XP model (Proposal A curve), extended with a x2 step at 100 and x1.5 at 150; XP per hour 900 x level^0.85\]

The planned 1 to 100 curve is the one from Proposal A \[A\]. The arc-pacing target holds each future 50-level arc to about 500 to 550 hours by letting higher-level content pay more XP per hour, the way each WoW expansion rescales its quest XP \[Inference\].

**What is built for 200 now (cheap, hours each).**

| Piece | Set up for 200 now | Used to 100 now | Why now |
| --- | --- | --- | --- |
| Character level | Saved as total XP plus curve version; max level a data value | Cap 100 on map one | A new cap never migrates saves \[Locked foundation 7\] |
| XP table | Rows to 200, a per-arc XP-per-hour factor | Rows 1 to 100 active | The cap is lifted by changing one number |
| Gear tiers | Tiers 1 to 20 in the item data, rarity ceilings to 20 | Tiers 1 to 10 | Tier ids never need renumbering |
| Skill levels | 1 to 99 per skill, plus "mastery" 100 to 120 reserved | 1 to 99 | Skills can grow with a later arc without a reset |
| Maps | A map id on every saved position | Map one only | Map two joins without breaking saves \[A\] |
| Level bands | Each region's band in data | Map one's bands | A region can be re-levelled later without moving terrain \[Locked idea\] |
| Talents | Talent rows every 10 levels to 200 | Rows to 100 | Later points slot into the same tree |
| Story flags | Per character and per server | Arc 1 flags | The next arcs can read what each player did |

**The reserved shape of 101 to 200 (structure only, no story).** Four 25-level blocks, each one a future map, arc or expansion: 101 to 125, 126 to 150, 151 to 175 and 176 to 200. Each will need its own regions, tiers (two per block: 11 and 12, 13 and 14, and so on), one raid tier and a set of dungeons. That is a slot list, not a plan; the story is written when Tyler gets there.

## 3. Feature parity map

&#91;B\] Anima gets a version of 61 WoW features. 9 of them are deliberately changed to fit locked decisions (no gear repair, the death rules, skill-based combat, open character creation). 4 are left out: the cash shop, character boosts, timewalking for now, and pet battles as a separate game. "Phase" says when each lands: **MVP** is the friends-server first version, **Y1** is the first year of building, **Later** is after map one is about 80% done \[Locked scope rule\].

**Character and combat.**

| WoW feature | Anima version | Opens | Phase | Cost |
| --- | --- | --- | --- | --- |
| Races | Seven peoples with homelands and racial traits (section 4) \[Locked roster\] | Creation | MVP (2 races), Y1 (all 7) | Middle: bodies and animation per race |
| Classes and specs | Six classes, three specs each, any race any class (section 5) \[Locked: decoupled\] | Creation, specs at 10 | MVP (2 classes) | High: balance |
| Talents | Class tree plus spec tree, a point per level from 10 | 10 | Y1 | Middle |
| Hero talents | "Path" talents at 70 that blend two classes, e.g. warrior-mage \[Locked example\] | 70 | Later | Middle |
| Ability bar, rotations | WoW-style bar plus timed dodge and block \[Locked\] | 1 | MVP | Middle |
| Combat resources | Fury, mana, energy and combo by weapon \[Locked\]; no stamina bar, so dodge and block are limited by timing and short cooldowns \[Locked: no stamina\] | 1 | MVP | Middle |
| Barbershop | Change your look at any town's mirror, small gold cost | 10 | Y1 | Cheap |
| Rested XP | Rested pool, +50% kill and gather XP \[A\] | 1 | MVP | Cheap |
| Heirlooms | "Legacy gear" that scales with level, for alts | Account | Later | Middle |

**World and questing.**

| WoW feature | Anima version | Opens | Phase | Cost |
| --- | --- | --- | --- | --- |
| Zones by level | Regions with level bands (section 9) \[Locked: level-capped regions\] | 1 | MVP | High: content |
| Story campaign | Arc 1 in five chapters (section 10) | 1 to 100 | Y1 onward | High |
| Side quests | Hand-written per hub, plus templated contracts \[A\] | 1 | MVP | High |
| World quests | "Contracts" on town boards, rotating daily | 20 | Y1 | Cheap: data |
| Daily and weekly quests | Faction dailies, a weekly "rift" task per region | 30 | Y1 | Cheap |
| Rare elites | Named rares with a respawn timer and a unique drop | 5 | MVP | Middle |
| Treasures | Hidden chests and Ruin Hunter caches | 1 | MVP | Cheap |
| World events (zone) | Catastrophe flares at S1 to S4, seal tremors | 20 | Y1 | Middle |
| World bosses | The dragon and the demon, plus one per region | 30 to 100 | Y1 | High |
| Achievements | Feats with points and titles | 1 | Y1 | Cheap |
| Map, quest log, tracker | Holo map, journal, tracker \[Locked UI plan\] | 1 | MVP | Middle |
| Hearthstone | "Homeward anima": return to your bound inn, 15-minute cooldown | 1 | MVP | Cheap |
| Flight paths | Waypoint jumps between towns you've walked to \[A\] | 20 | Y1 | Cheap |
| Ground mounts | From level 20 \[Locked\] | 20 | MVP | Middle |
| Flying and skyriding | Flying mount, priority for the first version \[Locked\]; a skyriding-style momentum flight from 50 | 30 / 50 | MVP / Y1 | Middle |

**Group content.**

| WoW feature | Anima version | Opens | Phase | Cost |
| --- | --- | --- | --- | --- |
| Dungeons | 9 dungeons in map-one caves (section 12) | 15 | Y1 | High |
| Normal, heroic, mythic | Three difficulties per dungeon | Heroic at band end, mythic at 100 | Y1 | Middle: tuning |
| Mythic+ | "Fracture keys": endless scaling dungeon keys at 100 (section 14) | 100 | Later | Middle |
| Raids | 3 raids, scaling from 3 to 10 players \[A\] (section 13) | 60 to 100 | Later | High |
| Raid difficulties | Story, Normal, Heroic, Mythic | 60+ | Later | Middle |
| Delves | "Vaults": 1 to 4-player scaling ruins with a companion (section 15) | 15 | Y1 | Middle |
| Great Vault | "The Tithe Chest": one weekly pick from up to 9 slots \[Research\] (section 14) | 100 | Later | Cheap |
| Group finder | Board at the hub plus an in-menu finder | 15 | Y1 | Middle |
| Story-mode raids | Every raid has a solo story mode with NPC allies | 60 | Later | Middle |

**PvP.**

| WoW feature | Anima version | Opens | Phase | Cost |
| --- | --- | --- | --- | --- |
| World PvP | Race and faction open PvP, 3-item loss \[Locked\] | 10 | MVP | Middle |
| War mode | Warfront zones for the two causes after 70 \[A\] | 70 | Later | Middle |
| Battlegrounds | 3 battlegrounds (section 16) | 20 | Later | High |
| Arenas | 2v2 and 3v3 with normalised levels \[A\] | 40 | Later | Middle |
| Honor and ranks | Honor currency and 10 war ranks | 20 | Later | Cheap |
| Duels | Duel invite anywhere; same race or faction is duel-only \[Locked\] | 1 | MVP | Cheap |

**Economy, crafting and social.**

| WoW feature | Anima version | Opens | Phase | Cost |
| --- | --- | --- | --- | --- |
| Gathering professions | 5 gathering skills plus Ruin Hunter (section 17) | 1 | MVP | Middle |
| Crafting professions | 7 making skills plus building | 1 | MVP | High |
| Secondary professions | Cooking and fishing are full skills here | 1 | MVP | Middle |
| Archaeology | Ruin Hunter, a full skill \[Tyler's idea\] | 10 | Y1 | Middle |
| Crafting orders | Commission board: post orders, crafters fill them \[A\] | 20 | Y1 | Middle |
| Auction house | The commission board first; a full market later | 20 / 70 | Y1 / Later | Middle |
| Mail | Courier birds between towns, 1 hour delivery | 10 | Y1 | Cheap |
| Bank, warband bank | Personal vault plus an account vault | 10 | Y1 | Cheap |
| Guilds | Groups at 20, founded factions at 80 \[Locked\] (section 21) | 20 / 80 | Y1 / Later | Middle |
| Communities, chat | Local, group, whisper, guild, trade channels | 1 | MVP | Cheap |
| Reputation, renown | Seven peoples, five ranks each \[Locked\] (section 19) | 10 | Y1 | Middle |
| Gear upgrades | Tier-ups with region rare drops \[Locked\] | 20 | Y1 | Middle |
| Gems, sockets | Gems in high-tier armor, decorations on weapons \[Locked\] | 40 | Y1 | Middle |

**Collections, home and live care.**

| WoW feature | Anima version | Opens | Phase | Cost |
| --- | --- | --- | --- | --- |
| Mount journal | Account-wide mount collection | 20 | Y1 | Cheap |
| Pets | Companions as rare drops with personalities \[Locked\] | 1 | Y1 | Middle |
| Transmog | "Look book": save appearances per slot | 20 | Y1 | Middle |
| Toys, titles | Toys and titles from feats and events | 1 | Y1 | Cheap |
| Player housing | Plots in the open wild land \[A\] (section 21) | 40 | Y1 | Middle |
| Holidays | Eight lore holidays (section 23) | 1 | Y1 | Middle |
| Trading post | Monthly cosmetic track paid with play, not money | 1 | Later | Cheap |
| Seasons | A season every 3 to 4 months at 100 (section 14) | 100 | Later | Middle |
| Edit-mode UI | Movable HUD \[Locked UI plan\] | 1 | Y1 | Middle |

**Changed on purpose.** No repair cost (section 7) \[Locked\]. Death drops a gravestone, and death to players costs up to 3 items \[Locked\]. Targeting is soft, never a lock \[Locked\]. Gear has no wear \[Locked\]. Hints are on a single switch \[Locked\]. Everything is on Earth and the hub is the garage \[Locked\]. Character creation is open \[Locked\]. Raids scale down to 3 players \[A\]. Flying is in from the start \[Locked\].

**Left out.** A cash shop and character boosts don't fit a friends server. Timewalking needs older content to exist first. Pet battles as a separate minigame is a lot of content for a small payoff.

## 4. Races in depth

&#91;B\] Each of the seven peoples gets four things: a homeland and starting camp from layout v2, a body build that sets base speed, two skill aptitudes plus one resistance \[Locked: race identity is speed, aptitudes and resistances\], and one active plus one passive racial ability. Racial bonuses stay small (2% to 5%) so race is flavour and identity, never a lock on class \[Locked: any race, any class\].

| People | Homeland and start camp (x, z) | Build and base run speed | Aptitudes (+5% XP and yield) | Resistance |
| --- | --- | --- | --- | --- |
| Human | Free Towns of the Central Plains; camp (-1496, 904) | Medium, fast: 7.2 m/s | Construction; leather and cloth | None, but Grit (shorter stuns) |
| Dwarf | Dwarven Kingdom, East Range; camp (2040, -328) | Stocky: 6.8 m/s | Mining; smithing | Stone hide: -3% physical damage |
| Elf | Elven Kingdom in the world tree; camp (-1864, -376) | Slender, fast: 7.3 m/s | Woodworking; foraging | Nature and poison |
| Asgardian | Asgardian citadel, Tepui 3; camp (-1992, -2696) | Tall, the game's "giant" build: 6.6 m/s | Runecraft; mining | Storm and lightning |
| Dragonite | Dragonite hold, west snow massif; camp (-2584, 40) | Heavy, winged: 6.9 m/s | Gemcutting; hunting | Fire and cold, half each |
| Orc | Orc hold, Fire Region; camp (3080, 24) | Big, powerful: 7.0 m/s | Hunting; smithing (war-forge) | Heat and burning |
| Fish-folk | Stilt-town, south-west swamp; camp (-2456, 1992) | Lithe: 6.9 m/s on land, 9 m/s swimming | Fishing; alchemy | Poison and disease |

Builds follow the locked speed rule: a giant is slower and gear can close the gap, and a fully speed-stacked giant can end up a hair faster than anyone, at a price \[Locked giant speed cap\]. Asgardians are proposed as the giant build because they are the tall, powerful, god-touched people \[B\].

**Racial abilities.**

| People | Active (2-minute cooldown) | Passive | Lore reason |
| --- | --- | --- | --- |
| Human | Rally: nearby allies hit 5% harder for 10 s | Adaptable: +5% XP to one skill you choose, changeable at an inn | They were the soldiers of the old war \[Locked\] |
| Dwarf | Stone stance: take 20% less damage for 6 s, slowed | Deep sight: see ore veins farther away | They live inside the mountain \[Locked\] |
| Elf | Anima sight: reveal hidden caches and Ruin Hunter glints nearby for 20 s | Tree-born: slowly heal outdoors near living plants | The tree is the anima source \[Locked\] |
| Asgardian | Sky leap: a huge jump that turns into a short glide | Stature: 3% more health | Tied to Salarn's untouched god side \[Locked\] |
| Dragonite | Wing burst: a short dash or a slow fall | Dragon blood: 3% more damage against chaos-touched foes | Their blood traces to the dragon half \[Locked\] |
| Orc | Bloodrage: 8% more damage for 8 s, then 3 s of weakness | Unbroken: once per fight, survive a killing blow on 1 health | Their blood traces to the demon half \[Locked\] |
| Fish-folk | Tide slip: slip out of a hold or root | Gills: breathe under water and swim fast \[Locked lean\] | Swamp people \[Locked\] |

**Starting zones (levels 1 to 9).** Each people starts at its own camp in a small 1 to 9 pocket \[Locked layout\]. The shared opening runs the same way for everyone \[Locked\]: leave home, a quiet day at camp, then the world bosses clash overhead. After that each race has its own flavour:

- **Human:** you leave a plains free town tired of being treated as lesser. The first quests are about scraping a living beside the ruins.
- **Dwarf:** you leave the hold to make your own name above ground. The first quests deal with goat herds spooked by the tremors.
- **Elf:** you leave the court's endless calm. The first quests are about grey patches on the hill, a first sign of strain.
- **Asgardian:** you leave Asgard's strict ranks. The first quests climb down the cliffs with old sky-rope routes.
- **Dragonite:** you leave the clan-hold. The first quests deal with ice cracks spreading from the dragon's bowl.
- **Orc:** you leave the war camp. The first quests are geyser hunts on the edge of the Fire Region.
- **Fish-folk:** you leave the shoal. The first quests deal with rising, souring swamp water.

Each zone holds about 10 quests, 2 rare elites, 3 treasures and a first dig site, then funnels you onto the road to the hub town by level 10.

**Bodies and looks \[Locked\].** Each people has one shared skeleton, with armour built once per people and shared across male and female. Creation uses presets plus sliders in the style of the big MMOs \[Locked direction\]. A barbershop changes your look later (section 3).

**Cost.** Seven bodies, seven animation sets and seven armour fits make this the single largest art job in the game. The MVP is 2 peoples: human (the testbed body exists) plus one more.

## 5. Classes, specializations and talents

&#91;B\] Six classes, three specializations each, give 18 specs that cover every group role. Ninja is locked as a class \[Locked\]. The resource comes from the weapon you fight with, not from the class \[Locked\], so a class is a set of trained techniques and the spec decides which weapons it masters. Any people can be any class \[Locked\].

| Class | Spec | Role | Main weapon and resource | Feel in one line |
| --- | --- | --- | --- | --- |
| Warrior | Berserker | Damage | Two-hander, fury \[Locked\] | Big swings that grow angrier the longer the fight runs |
| Warrior | Bulwark | Tank | Sword and shield, fury | Holds the line, timed blocks turn into counters |
| Warrior | Warblade | Damage | Two swords, fury | Fast combos, cleave packs down |
| Ninja \[Locked\] | Shadow | Damage | Light blades, energy and combo \[Locked\] | Stealth openers, burst from behind |
| Ninja | Storm | Damage | Light blades, energy and combo | Always moving, dash strikes, the dodge class |
| Ninja | Veil | Support | Light blades plus smoke, energy | Blinds, interrupts, smoke that shields allies |
| Mage | Ember | Damage | Staff, mana \[Locked\] | Fire that builds burning over time |
| Mage | Tide | Damage and control | Staff, mana | Water bolts (Tide Bolt exists today), slows and pulls |
| Mage | Anima | Healer | Staff, mana | Draws the land's life-energy to heal and shield |
| Ranger | Hawkeye | Damage | Bow, focus | Long shots, facing and aim matter most \[Locked aim rule\] |
| Ranger | Trapper | Damage and control | Bow plus traps, focus | Lays the field, pins and slows |
| Ranger | Beastbond | Damage | Bow plus a tamed animal, focus | A companion fights beside you |
| Warden | Oath | Tank | Mace and shield, conviction | A holy-style guardian of the old pact |
| Warden | Mercy | Healer | Mace or tome, conviction | Heals by striking foes, then by channels |
| Warden | Judgement | Damage | Two-handed hammer, conviction | Slow, heavy, rewards perfect timing |
| Wildcaller | Grove | Healer | Totem staff, mana | Plants healing groves on the ground |
| Wildcaller | Bear | Tank | Claws (shapeshift), fury | Becomes a beast of the region |
| Wildcaller | Storm-singer | Damage | Totem staff, mana | Calls weather; stronger in storms |

That gives every group 3 tank specs, 3 healers, 1 support (Veil) and 11 damage specs to choose from. Classes beyond Warrior and Ninja are \[B\] proposals.

**Specializations \[Locked rules\].** You choose a spec at level 10. Off-spec gear is penalised: a bow in a melee spec drags your ranged stats down. Switching spec loses the points you invested. The cost dial is open \[Locked\]; the proposal keeps 25% of points on a switch, plus an expensive rare "Memory Lens" item that keeps 75%, so an honest early mistake isn't forever.

**Talents, levels 10 to 100 \[B\].** You get one point per level from 10, which is 91 points by 100.

| Tree | Points by 100 | How earned | Shape |
| --- | --- | --- | --- |
| Class tree | 41 | Odd levels from 11, plus level 10 | 10 rows, one every 9 or 10 levels; utility and survival |
| Spec tree | 40 | Even levels from 12, plus a few main-story beats | 10 rows; the spec's identity and power |
| Path (hero) tree | 10 | From 70: points at 70 to 79 and at story beats | One of two paths that blend your class with another, e.g. warrior-mage \[Locked example\] |

Every class gets two paths. Warrior's could be "Spellblade" (warrior-mage) and "Warlord" (shouts and banners), for example. That makes 12 paths in the game.

**Reserved for 101 to 200.** Talent rows continue every 10 levels, with a second path slot opening in a later arc (section 2).

**Cost and MVP.** The MVP is Warrior (the testbed body) and Ninja (Tyler's own build), with 2 specs each. Each extra class is about 30 to 40 abilities, effects and animations. That's the second-largest art and tuning job after races, so the classes arrive one per update.

## 6. Combat numbers

&#91;B\] Combat uses a 10-slot bar with 3 presets (swapped with Alt+1, 2 and 3 \[Locked\]), a 1.2-second global cooldown, free dodges limited only by timing and a short cooldown (there is no stamina bar \[Locked\]), and time-to-kill targets per enemy rank. Power at level 99 is about three times damage and two times toughness from skill levels \[A, levels research\]. Gear multiplies on top of that.

**The bar and the timing.**

| Rule | Value \[B\] | Why |
| --- | --- | --- |
| Ability slots | 10, plus 3 presets | Resolves the master plan's open "6 vs 10" choice toward WoW depth |
| Global cooldown | 1.2 s (1.0 s with haste cap) | Fast enough for skill, slow enough for a server to keep up |
| Dodge | 0.25 s untouchable window, 1.5 s cooldown, two charges | Free movement \[Locked\], but not spammable |
| Block | Hold to block; a press 0.2 s before a hit is a parry that staggers \[Levels research: parry at Defence 30\] | Rewards reading tells \[Locked boss design\] |
| Interrupts | Every class has one, 15 s cooldown | Casters and bosses can be stopped |
| Crowd control | Repeat stuns and slows get weaker on the same target (halved, then a quarter, then immune for 15 s) | WoW's diminishing-returns lesson, already in the combat research |
| Soft target | A marker, never a lock; aim and facing decide hits \[Locked\] |  |

**Stats \[B\].**

| Stat | Kind | What it does |
| --- | --- | --- |
| Might | Primary | Damage for fury weapons |
| Finesse | Primary | Damage for energy and focus weapons |
| Intellect | Primary | Damage and healing for mana and conviction |
| Vitality | Primary | Health |
| Precision | Secondary | Critical chance |
| Swiftness | Secondary | Faster global cooldown, casts and resource regain |
| Mastery | Secondary | Boosts the spec's signature effect |
| Resolve | Secondary | Small damage done up and damage taken down |
| Armour, resistances | Defensive | Physical cut, and element cuts (racial resistances add here) |

Secondary stats come from gear and gems, and primary stats come from levels and gear. Each spec has a clear best secondary, shown in the talent screen so nobody needs a website to play.

**How long a fight should last (time-to-kill targets at equal level, normal gear) \[B\].**

| Enemy | Solo or group | Target time | Health guide (times a player's damage per second) |
| --- | --- | --- | --- |
| Normal wildlife | Solo | 6 to 10 s | 8× |
| Normal humanoid with mechanics \[Locked\] | Solo | 12 to 18 s | 15× |
| Rare elite | Solo with skill, or 2 to 3 players | 45 to 90 s | 60× |
| Dungeon trash pack (4 players) | Group | 20 to 30 s | 4 × 25× split across the pack |
| Dungeon boss | 4 players | 3 to 5 min | 4 × 240× |
| Raid boss | 3 to 10, scaling | 6 to 9 min | Scales with group (section 13) |
| World boss \[Locked: killable at 80 to 100\] | Up to 10, scaling | 10 to 15 min | Scales with players present |

The health guide gives a designer a quick number: a normal humanoid has about 15 times the damage per second of an equal-level player.

**Group scaling formula \[B, after WoW's flex raids\].** Boss health = base × (0.6 + 0.4 × players ÷ full size), so a 3-player group in a 10-player raid fights about 72% of the full health. Each player past 3 adds about a 20% chance that a boss ability hits one extra target \[Research: WoW flex raids\]. NPC allies fill empty roles in story and normal modes \[A\].

**Power from levels and gear together.** Skill levels give about ×3 damage and ×2 toughness at 99 \[A\]. Gear tiers multiply that: each tier is about +12% base item power (section 7). Enemies keep fixed numbers per zone and never scale up with you \[Levels research: the Oblivion warning\]. Zones show a recommended power instead.

**Lock-in.** Enemy health gets tuned to these targets. Settle the time-to-kill table and the XP knees before boss health goes final \[A\].

## 7. Gear in depth

&#91;B\] A character has 17 gear slots, and every item has one of six rarities and a tier from 1 to 20 (1 to 10 used on map one). One number, item power, comes from tier and rarity and decides its stats. Gear never wears or breaks \[Locked\]; only skilling tools wear, slowly \[Locked\]. Rarity sets the ceiling and tier is how far the item has been pushed \[Locked\].

**Slots.**

| Group | Slots | Notes |
| --- | --- | --- |
| Armour (8) | Head, shoulders, chest, wrists, hands, waist, legs, feet | Shoulder, waist and wrist homes were an open fit question \[Locked open\]; placed here |
| Jewellery (3) | Neck, two rings | Modest until about level 70 \[Locked\] |
| Trinkets (2) | Two trinket slots | Real abilities from tier 8, about level 70 \[Locked timing\] |
| Back (1) | Cloak or wings look | Cosmetic wings ride here later |
| Weapons (2) | Main hand, off hand (or one two-hander) | Decoration slots instead of gems \[Locked\] |
| Tool (1) | Your gathering tool | The only slot that wears \[Locked\] |

**Rarities \[B; this resolves the master plan's open naming clash; names are placeholders\].**

| Rarity | Colour cue | Ceiling tier it can be pushed to | Where it drops |
| --- | --- | --- | --- |
| Common | Grey | Its base tier +1 | Everywhere |
| Fine | Green | Base +2 | Quests, mobs, crafting |
| Rare | Blue | Base +3 | Dungeons, rares, crafting with region drops |
| Epic | Purple | Base +4 | Heroic dungeons, raids, world bosses |
| Legendary | Orange | Base +5 | Raid end bosses, long quest chains |
| Relic | Pale gold | Base +5, plus one unique ability | Ruin Hunter finds, the final raid, very rare |

That matches the locked rule "a low-tier legendary can start weaker than a high-tier rare, but fully tiered it pulls far ahead" \[Locked\].

**Item power \[B\].** Item power = 100 + 12 × (tier − 1) + 6 × rarity step (common 0, relic 5). A tier-1 common is 100, a tier-5 epic is 166 and a tier-10 legendary is 232. Each tier-up adds 12 item power, which is +12% at the bottom and about +5% at the top: a felt spike, not a jump \[Locked feel\]. A slot's stat budget is item power × slot weight (chest and legs 1.0, head and shoulders 0.8, hands, feet and waist 0.7, wrists 0.5, rings and neck 0.6, two-hander 2.0, one-hander 1.0, off hand 1.0).

**Sockets and decorations \[Locked: sockets only on higher-tier armour; decorations on weapons\].**

| Tier pushed to | Armour sockets | Weapon decorations |
| --- | --- | --- |
| 1 to 4 | None | None |
| 5 | 1 (chest, legs, head) | 1 |
| 7 | 2 | 2 |
| 9 | 3 (all main armour) | 3 |

Gems climb their own ladder \[Locked\]: lower gems give flat stats, and higher gems add abilities and elements (a fire-strike gem, for example).

**Sets \[B\].** Each raid and each faction offers a 5-piece set (head, shoulders, chest, hands, legs) with a 2-piece and a 4-piece bonus that changes how the spec plays. Crafted sets come from master stations, one per people. That gives 3 raid sets plus 7 people sets on map one.

**Off-spec penalty \[Locked\].** Gear with the wrong primary stat for your spec gives only 40% of that stat. You can still wear it for looks or utility.

**Looks are separate from power.** Every item has an appearance id apart from its item id \[Locked: id separate from appearance\], so the look book (section 20) can save any appearance you've earned.

**Where gear comes from, by band.**

| Band | Main source | Typical rarity | Full set by |
| --- | --- | --- | --- |
| 1 to 20 | Random drops from early mobs \[Locked\], quests | Common, fine | n/a |
| 20 to 40 | Quests, first dungeons, crafting | Fine, rare | 40 \[Locked\] |
| 40 to 60 | Heroic dungeons, crafted tier-5/6 sets, faction rewards | Rare, epic | 60 |
| 60 to 80 | Dungeons in the deeps, the first raid, world rares | Epic | 80 |
| 80 to 100 | Raids, world bosses, keystone dungeons, the weekly chest | Epic, legendary | 100 |

**Lock-in.** The item power formula and the rarity ceilings. Settle them before the first epic drops, because every enemy and every reward is tuned against them.

## 8. Level 1 to 100 timeline

&#91;B\] Something new opens every 5 levels, so no stretch of play is empty \[Locked: every stretch must pay off\]. Hours are for a normal player on the Proposal A curve \[A\].

| Level | About when | What opens | Story position |
| --- | --- | --- | --- |
| 1 | 0 h | Race starting camp, first abilities, rested XP, gathering, cooking on a camp fire | Leave home, quiet camp, world bosses clash \[Locked\] |
| 5 | 1 h | First rare elites, traveling merchants \[Locked\], first treasure | Starter zone |
| 10 | 3 h | Specialization choice, talents begin, mail, bank, Ruin Hunter skill, barbershop | Reach the hub town road |
| 15 | 6 h | First dungeon (lost-kingdom crypt), first vault (delve), group finder | Central Plains |
| 20 | 10 h | Base mount (200 gold), apprentice license, groups, contracts board, first battleground, the investigation quest \[Locked\] | Main story begins |
| 25 | 18 h | Second dungeon (geyser vents), first faction rank-ups, crafting orders | S1 |
| 30 | 27 h | First flying mount quest, heroic for the first two dungeons, daily rifts | Elven road |
| 35 | 38 h | Third dungeon (Tower Hills cave), looks book (transmog) | S2, outer hills |
| 40 | 50 h | Full armour set \[Locked\], first gem socket, home plots, arenas | Chapter close: the elves tell of the peace |
| 45 | 71 h | Fourth dungeon (storm aerie), the hub bar fight \[Locked seed\] | Asgardian road, S3 |
| 50 | 93 h | Faster mount license \[Locked\], skyriding-style flight, second socket path, mythic for early dungeons | S4, the swamp |
| 55 | 117 h | Fifth dungeon (sunken temple), the free towns organise | The swamp |
| 60 | 144 h | Dwarf depths open, first raid (the deep, story and normal) | Into the deep |
| 65 | 186 h | Sixth dungeon (goblin warrens), master stations | The deeps |
| 70 | 231 h | Trinkets turn strong \[Locked\], path talents, the two causes, warfronts, the kingdoms split | The fracture |
| 75 | 279 h | Seventh dungeon (orc obsidian forge), the human march | Fire Region |
| 80 | 329 h | World bosses become a target \[Locked\], founding factions, group plots, the hoard dragon raid | The hunt |
| 85 | 422 h | Eighth dungeon (the dragon's ice-halls), world boss rotation | West massif |
| 90 | 519 h | Ninth dungeon (the demon's furnace), the seal approach | North-east |
| 95 | 622 h | Raid 2 (the seal vaults) | The seal |
| 100 | 729 h | The final raid, fracture keys, the weekly tithe chest, seasons, prestige | Reseal and the end of Arc 1 |

Past 100, nothing opens until a later arc is written. The cap is a data value (section 2).

## 9. Zones 1 to 100 in depth

&#91;B\] Map one splits into 11 regions plus the three kingdoms. Every region gets at least one town, a set of quest hubs, rare elites, treasures, dig sites and a regional event. This adds 11 new towns and outposts to the 3 villages, the hub and the kingdoms already placed, because 8 km needs more places to stop (Tyler, Oct 14: "I think we need more towns"). New town spots are approximate and must be snapped to flat ground. Every name is a placeholder.

**Places per region.**

| Region (grid) | Levels | Existing places \[Locked layout\] | New towns and outposts \[B\] (approx. x, z) |
| --- | --- | --- | --- |
| Race starter camps | 1 to 9 | Seven camps | Each camp grows a small trader tent |
| Central Plains (D4 to E6) | 10 to 19 | Hub town (648, -632), Glade Hollow, Reedwater Camp, the garage (The Forge) \[Locked name\] | Old Crown Ford, a human free town on the ruins (about -900, 1400); Stonebridge, a river toll town (about 300, 1900) |
| World-Tree Hill (B3 to C4) | 20 to 29 | The tree (-1859, -1220), the Elven door, S2 west falls | Leafwatch, an elven ranger outpost (about -1300, -600) |
| Eastern Lowlands (F4 to H6) | 20 to 29 | Dwarf and orc start camps, the Dwarven road | Millrun, a mill town of dwarves and humans (about 2400, 300) |
| North-West Lakes (A1 to A3) | 30 to 40 | Wild land W2 | Mirrorwater, a fishing village (about -3300, -2200) |
| Southern Hills (B7 to F8) | 30 to 40 | Wild land W3 | Hollow Springs, a spa and herb town (about 400, 3000) |
| Tower Hills (G6 to H8) | 30 to 40 | Tower Hills outpost (2920, 2088), cave dungeon door (3098, 2220), two tunnel systems | Watchtower ruins as a quest hub |
| Tepui Highlands (B1 to F2) | 40 to 60 | Asgard on Tepui 3, Mistwood Watch, S3, S4, three grottos | Cliffstair, a trading town at Asgard's foot (about -1992, -2904) |
| South-West Swamp (A6 to B8) | 40 to 60 | Fish-folk stilt-town (-3128, 2136) | Bogwick, a human-and-fish-folk hamlet on the swamp's edge (about -2300, 2900) |
| East Range (F1 to H4) | 40 to 60 surface, 60 to 80 deep | Great Gate (2200, -1368), goblin door (2178, -1754), the pass (open wild land) | Gatefoot, a dwarven caravan camp (about 1900, -1100) |
| Fire Region (F1 to G2) | 60 to 80 | Orc hold (1976, -2600), the volcano (2930, -3180), the demon's bowl (2700, -3092), hot springs | Ashfall, an orc forward camp (about 2300, -2300) |
| West Snow Massif (A3 to B4) | 80 to 100 | The dragon's bowl (-3380, -760), the dragonite hold (-3096, 696) | Frostgate, a dragonite watch-post (about -2800, -200) |

**Content per region.**

| Region | Quests (hand plus templated) | Rare elites | Treasures | Dig sites | Dungeon or raid | Regional event |
| --- | --- | --- | --- | --- | --- | --- |
| Starter camps (7) | 10 each (70) | 2 each | 3 each | 1 each | none | none |
| Central Plains | 25 | 6 | 10 | 8 (the lost kingdom) | Lost-kingdom crypt (15) | Ruin quake: a buried hall opens for an hour |
| World-Tree Hill | 25 | 5 | 8 | 4 (Salarn era) | none | Anima bloom: rare herbs glow for 30 minutes |
| Eastern Lowlands | 20 | 5 | 8 | 3 | Geyser vents (25) | Caravan raid: protect a dwarven wagon train |
| North-West Lakes | 20 | 5 | 10 | 3 | none | The great catch: a fishing derby |
| Southern Hills | 20 | 5 | 10 | 4 | none | Spring flood: creeks overflow, new caches wash out |
| Tower Hills | 25 | 6 | 8 | 3 | Tower Hills cave (35) | Bandit muster |
| Tepui Highlands | 45 | 8 | 12 | 5 | Storm aerie (45) | Sky-storm: lightning strikes reveal ore |
| South-West Swamp | 40 | 8 | 12 | 4 | Sunken temple (55) | Black tide: the swamp sours and monsters surge |
| East Range and the deeps | 55 | 10 | 12 | 6 (old seal works) | Goblin warrens (65); raid: the deep (60 to 75); hoard dragon raid (80) | Avalanche run |
| Fire Region | 50 | 10 | 10 | 5 | Orc obsidian forge (75); the demon's furnace (90); raid: seal vaults (95); final raid (100) | Ash storm, seal tremor |
| West Snow Massif | 45 | 10 | 10 | 4 | Dragon's ice-halls (85) | Ice crack: the dragon's loop shatters ground |
| **Total** | **440** | **92** | **131** | **56** | **9 dungeons, 3 raids** | **11** |

The 440 quests match Proposal A's estimate of about 450 quest-sized jobs \[A\]. About 150 are hand-written (all main story and named characters) and the rest are templated contracts.

**Signature wildlife per region \[B, to be matched with the flora talk\].**

- **Plains:** grazing herds, river lurkers, ruin crawlers.
- **Tree hill:** anima moths, bark stalkers.
- **Lowlands:** boar packs and hill wolves.
- **Lakes:** shore birds and lake serpents.
- **Southern hills:** spring toads and hill goats.
- **Tower Hills:** cave bats and bandit hounds.
- **Tepui:** cliff raptors and storm elk.
- **Swamp:** bog striders, leeches and crocodilians.
- **East Range:** goats, rock trolls, then goblins below.
- **Fire Region:** ash hounds and magma beetles.
- **Snow massif:** frost wolves and ice drakes.

Predators attack and prey flee, as locked for wildlife behaviour \[Locked\].

**Density check.** 440 quests, 92 rares, 131 treasures and 56 dig sites (719 points) over about 64 km² is about 11 points of interest per km². That is one every 300 m or so, about 45 seconds' walk, within the 60 to 120 seconds between points of interest that the earlier layout research found players expect \[Research, layout v2\]. How much more the map can hold before it breaks is Proposal C's job.

## 10. Main story quest by quest, levels 1 to 100

&#91;B\] Arc 1 runs as five chapters and 64 main-story quests, one or two real beats per region reached \[Locked rule of thumb\], with side content filling the levels between. Every quest name is a placeholder. Gold rewards follow the harder economy (income about 0.725 × level gold an hour \[A\]), so a main quest pays roughly half to one hour of normal income, never more, except the locked level-20 mount top-up.

**The spine in one paragraph.** About 1,000 years ago Salarn planted the world tree. About 500 years ago the three kingdoms, with the human kingdom's soldiers, sealed Ashkarath in the Fire Region volcano using mortal magic plus Salarn's lent power; Ashkarath's last curse split Salarn into the dragon and the demon. The price was peace between the kingdoms, and that peace also kept Salarn's buried soul calm. The peace has just ended, the kingdoms are turning on each other, the two halves rage, and their rampage is cracking Ashkarath's seal \[Locked, sections 25 to 27 and 40\]. The player starts as nobody, follows the disasters to their cause, and at level 100 helps reseal the volcano. Whether Salarn can ever be made whole is left open for the next arc.

**Chapter 1: Leaving home (levels 1 to 19, 10 quests).** Survival first, story in the background \[Locked: earlier levels are about bootstrapping\].

| # | Lvl | Quest | Where | What you do | Reward |
| --- | --- | --- | --- | --- | --- |
| 1.1 | 1 | The road out | Race camp | Opening cutscene: you leave home \[Locked\] | Starter kit |
| 1.2 | 1 | First night | Race camp | Make a fire, set a bedroll; the dragon and demon clash across the sky \[Locked\] | Camp fire recipe |
| 1.3 | 2 | What was that? | Race camp | Climb a lookout and see the scorched trail they left | 1 gold, map unlock |
| 1.4 | 4 | The merchant's road | Starter pocket | Meet a traveling merchant \[Locked\]; he heads for the hub and asks you to follow | Trade unlocked |
| 1.5 | 6 | Your people's trouble | Starter pocket | Race-flavoured chain (section 4): goats, grey patches, ice cracks and so on | Race trinket |
| 1.6 | 9 | Onto the road | Road spur | Walk your footpath to the plains | Rested-XP intro |
| 1.7 | 10 | A town of salvage | Hub town | Arrive; register at the inn; pick a spec \[B\] | Hearth bind |
| 1.8 | 12 | Talk in the taproom | Hub town | Overhear rumours of shaking ground \[Locked rumour chain\] | 2 gold |
| 1.9 | 15 | The ford stones | Old Crown Ford | Help human free-towners; first look at the lost kingdom's ruins | 3 gold |
| 1.10 | 18 | The ground moved again | Hub, Reedwater | A night tremor topples a well; dig out a trapped family | 4 gold, potions |

**Chapter 2: The investigation (levels 20 to 39, 14 quests).** The locked four-townsfolk chain, then the trail outward \[Locked, section 31\].

| # | Lvl | Quest | Where | What you do | Reward |
| --- | --- | --- | --- | --- | --- |
| 2.1 | 20 | Someone has to look | Hub | You are hired to investigate the disasters \[Locked\] | Quest line opens |
| 2.2 | 20 | Townsfolk 1 | Reedwater Camp | A fisher saw the river boil; side favour first \[Locked pattern\] | 2 potions |
| 2.3 | 20 | Townsfolk 2 | Glade Hollow | A herbalist's plants died in a ring | Herb bundle |
| 2.4 | 21 | Townsfolk 3 | Hub | A barkeep saw scorched birds fall | Meal buffs |
| 2.5 | 21 | Townsfolk 4 | Mistwood Watch | A watcher logged the boss flights and heading | Map heading to S1; **+60 gold** \[A, closes the mount gap\] |
| 2.6 | 22 | Geyser plains | S1 (904, -152) | Survivors, a split field, steam vents gone wild | 6 gold |
| 2.7 | 23 | The other investigator | S1 | Meet the traveling investigator \[Locked\]; two companion quests with them \[Locked suggestion\] | Notebook (tracks clues) |
| 2.8 | 25 | Steam from below | Geyser vents dungeon (25) | Find a scorched scale deep in the vents: not natural | Dungeon key item |
| 2.9 | 27 | The elven road | Elven road | Escort the investigator to the tree; elf patrols turn humans back | 8 gold |
| 2.10 | 30 | West falls | S2 (-2104, -488) | The falls ran backwards for an hour; frost-burn on the stones | 9 gold |
| 2.11 | 32 | Both of them | S2 | The marks are from both bosses. They fought here | Clue 2 |
| 2.12 | 35 | Lake memory | North-West Lakes | A fish-folk elder upriver remembers old songs of a god who "kept the land quiet" | Song fragment (Ruin Hunter clue) |
| 2.13 | 37 | The old crown | Central Plains ruins | A dig shows the human kingdom marched under a tree banner | Relic, a lore unlock |
| 2.14 | 40 | Audience at the tree | Elven Kingdom | The eternal king and queen, who lived through the war, tell of the seal and the 500-year peace. It has just ended \[Locked lore, Chapter close\] | Full armour set token \[Locked: full set by 40\] |

**Chapter 3: The broken peace (levels 40 to 59, 14 quests).** The disasters are the world bosses' rage, not nature; the hub flashpoint lights.

| # | Lvl | Quest | Where | What you do | Reward |
| --- | --- | --- | --- | --- | --- |
| 3.1 | 41 | The warning | Elven Kingdom | The court thanks you and does nothing; carry the warning onward | Elven rank 1 |
| 3.2 | 43 | The long climb | Asgardian road | Escort a sky-rope crew up toward Tepui 3 | 12 gold |
| 3.3 | 45 | S3 | S3 (-1400, -3128) | A cliff sheared off; storm-scorch shows the demon struck here | Clue 3 |
| 3.4 | 46 | Stone ears | Asgard citadel | Asgardian lords mock the warning; one archivist listens | Archive access |
| 3.5 | 47 | The bar fight | Hub town | An Asgardian picks on a human; bystanders stand up \[Locked seed\]. You choose to step in or watch | Uprising flag set |
| 3.6 | 48 | The free towns stir | Hub, Old Crown Ford | Humans meet in back rooms; who speaks for them? | Human renown |
| 3.7 | 49 | Mistwood to the falls | Mistwood Watch | Track the boss flight path north | 13 gold |
| 3.8 | 50 | S4, the waterfall foot | S4 (920, -3032) | Both bosses circled here, by the 298 m falls; something under the north pulls them | Clue 4; mount licence quest opens \[Locked\] |
| 3.9 | 51 | Ride faster | Hub stables | Earn the faster mount licence | Licence |
| 3.10 | 53 | What pools in the swamp | South-West Swamp | Anima pools toward the swamp \[Locked lore picture\]; it is souring | 14 gold |
| 3.11 | 55 | The sunken temple | Sunken temple dungeon (55) | A pre-seal shrine to Salarn shows his two-faced idol, dragon and demon | Idol rubbing |
| 3.12 | 56 | The stilt-town council | Fish-folk town | Fish-folk agree to watch the waters for you | Fish-folk rank 2 |
| 3.13 | 58 | The archivist's letter | Asgard | Records say the dwarves forged the seal's locks \[Locked lean, still open\] | Pass to the Great Gate |
| 3.14 | 59 | To the gate | Dwarven road, Great Gate | The statues on goats; the gate opens a crack for you | Chapter close |

**Chapter 4: Into the deep and the fire (levels 60 to 79, 13 quests).** The seal is cracking, and the kingdoms split.

| # | Lvl | Quest | Where | What you do | Reward |
| --- | --- | --- | --- | --- | --- |
| 4.1 | 60 | Under the mountain | Dwarven Kingdom | The upper halls; the dwarf king will not open the old records | Dwarf rank 1 |
| 4.2 | 62 | Goblins in the forge-roads | Goblin warrens dungeon (65) | Clear the way down | 16 gold |
| 4.3 | 64 | The deep | Raid: the deep (60 to 75) | Past the Balrog-type terror \[Locked\] to the record vault | Seal record |
| 4.4 | 66 | The record | Deep vault | Five keys forged by dwarves, one held by each people at the seal, kept since the war \[B\] | Lore unlock |
| 4.5 | 67 | Ash road | Fire Region | Reach the orc hold that watches the seal \[Locked\] | Orc rank 1 |
| 4.6 | 68 | They feel it too | Orc hold | The orcs' blood traces to the demon \[Locked\]; their elders are sick with its rage | 18 gold |
| 4.7 | 69 | Heat in the stone | Volcano foot (2808, -3000) | You see the crack: light leaking from the seal | Clue 5 |
| 4.8 | 70 | Call to unite | Hub | You call the three kingdoms together. They meet and split over the answer \[B\]: the elves want to calm the bosses, the Asgardians want to destroy them, the dwarves want to reforge the seal and stay out | Path talents open \[Locked at 70\] |
| 4.9 | 71 | The two causes | Hub | Pick the cause you'll fight for: "calm" or "cull" \[B\]. Both reach the same ending; the route and rewards differ | Cause flag |
| 4.10 | 73 | The human march | Central Plains | The uprising turns real: humans march on the hub toll gate | Human renown |
| 4.11 | 75 | The obsidian forge | Orc obsidian forge dungeon (75) | Win orc-forged gear and the orc key | Orc key |
| 4.12 | 77 | Dragonite oath | Dragonite hold | The dragon-kin will help only if the dragon isn't killed | Dragonite rank 2 |
| 4.13 | 79 | The fifth key | Old Crown Ford ruins | The human kingdom's key was lost with it. A Ruin Hunter dig finds it \[B\] | Human key |

**Chapter 5: The fracture and the seal (levels 80 to 100, 13 quests).**

| # | Lvl | Quest | Where | What you do | Reward |
| --- | --- | --- | --- | --- | --- |
| 5.1 | 80 | Hunt or calm | Hub | The world bosses become a group target \[Locked: killable at 80 to 100\] | Founding-faction unlock |
| 5.2 | 81 | The hoard below | Raid: hoard dragon (80) | Just for fun, no link to the story \[Locked\]; the gold goes to the human cause | Raid gear |
| 5.3 | 83 | West massif | West Snow Massif | Follow the dragon's loop out of its bowl | 22 gold |
| 5.4 | 85 | Ice-halls | Dragon's ice-halls dungeon (85) | Find the dragon's hoard of Salarn's old gifts | Elf key |
| 5.5 | 87 | First meeting | Dragon's bowl | Face the dragon: calm cause sings the fish-folk song; cull cause fights | Cause step |
| 5.6 | 89 | The burned north-east | Demon territory | Follow the demon's loop | 24 gold |
| 5.7 | 90 | The furnace | Demon's furnace dungeon (90) | The demon's heart-fire; the Asgardian key is here, taken in the last tremor | Asgardian key |
| 5.8 | 92 | Second meeting | Demon's bowl | Face the demon by your cause | Cause step |
| 5.9 | 94 | The dwarf key | Dwarven Kingdom | The dwarf king gives the last key only if the kingdoms swear a new peace | Dwarf key |
| 5.10 | 95 | Seal vaults | Raid: seal vaults (95) | Get inside the volcano's outer vault | Raid gear |
| 5.11 | 97 | A new oath | Hub | All seven peoples, not just three kingdoms, swear the new peace \[B\]. The humans sign as a people for the first time | Uprising resolved |
| 5.12 | 99 | Down to the seal | Volcano | Set the five keys | Final raid opens |
| 5.13 | 100 | Reseal | Final raid (100) | Ashkarath's projection fights you while the seal closes. The dragon and demon calm when the new peace holds | Arc 1 ends; legendary |

**Endings by cause \[B\].** Both causes reseal the volcano; only the flavour differs. Calm: the bosses settle back into their loops, and Salarn's two halves seem to notice each other for a moment. Cull: the bosses are beaten back and sleep, wounded and angrier. That flag is carried into whatever the next arc does with Salarn \[Locked: reunification is a parked thread\].

**Hooks left open for the next arc (no story written).** Ashkarath is resealed, not destroyed. Salarn is still split. The Asgardians' untouched god-side \[Locked seed\] hasn't been explained. The humans now have a seat at the oath but no kingdom.

**Count.** 64 main quests: 10 + 14 + 14 + 13 + 13. With about 86 more hand-written side and character quests, that makes the 150 hand-written total from section 9.

**Cost and lock-in.** Writing: about 64 quests at 2 to 4 hours each to script, voice-line and test. Lock-in: the five keys and the two causes. Decide them before chapter 4 is built, because dungeons hand out keys.

## 11. Side content: contracts, rares, treasures, dailies, world events

&#91;B\] Side content is what makes a region worth lingering in \[Locked density principle\]. Five families share one reward rule so none of them becomes the only sensible way to play: each pays about the same gold per hour as normal questing in its band, and each has one thing only it gives.

| Family | Unique reward | Gold per hour vs questing | Repeats? |
| --- | --- | --- | --- |
| Hand-written side quests | Story, named characters, a cosmetic | 1.0× | Once |
| Contracts | Faction renown | 1.0× | Daily rotation |
| Rare elites | A unique item per rare | 0.8× (plus the drop) | Respawn timer |
| Treasures and caches | Recipes, toys, lore pages | 0.5× (one-off finds) | Once per character |
| World and regional events | Event currency, mounts and titles | 1.2× while running | On a timer |

**Hand-written side chains (86 quests) \[B\].** Each region gets two or three named characters with a 3 to 6 quest arc of their own, on the hermit template \[Locked suggestion\]. Examples (placeholder names):

- **The hermit of the plains** (levels 3 to 8): lives in a collapsed watchtower, teaches you to read ruin glyphs. Reward: a low-power trinket that hums near dig sites \[Locked: unique low-power trinket\].
- **The ferryman of Stonebridge** (12 to 16): his toll town is squeezed by elven patrols. Shows the elves looking down on humans before the story says so.
- **The two smiths of Millrun** (22 to 28): a dwarf and a human smith in a feud that ends in a shared forge. Unlocks the first mixed-people recipe.
- **The lake singer** (32 to 38): a fish-folk elder who teaches the old song used in the calm ending (section 10, quest 5.5).
- **The Asgardian deserter** (44 to 50): an Asgardian who quit the citadel after the bar fight; shows the citadel from inside.
- **The goblin who wants out** (62 to 68): a goblin who guides you through the warrens for a promise of sunlight.
- **The ash-widow** (70 to 76): an orc whose mate was taken by the demon's rage; she hunts it, whichever cause you pick.
- **The ice-carver** (82 to 88): a dragonite artist carving the dragon's past from memory, revealing it was once one being with the demon.

**Contracts (the world-quest system) \[B, after WoW world quests\].** Each town board shows 4 to 8 contracts, refreshed at a fixed server time each day. A contract is a template plus a target:

| Template | Example | Typical time |
| --- | --- | --- |
| Hunt | Thin the boar packs around Millrun | 5 to 8 min |
| Gather | 20 ash-lily for the orc healers | 6 to 10 min |
| Deliver | Courier a sealed letter across the plains | 4 to 7 min |
| Clear | Break a bandit camp | 8 to 12 min |
| Escort | Walk a caravan to Gatefoot | 10 to 15 min |
| Survey | Ruin Hunter: map three glints | 6 to 10 min |
| Repair | Building skill: rebuild a fence after a quake | 5 to 8 min |

Reward = 0.725 × level × (minutes ÷ 60) gold, plus renown with the board's people, plus a small chance at a tier-up material. A daily cap of 12 contracts per character stops anyone from making contracts the only income.

**Rare elites (92) \[B\].** Every rare has a fixed spawn point, a respawn timer of 30 to 90 minutes (longer for higher bands), a mechanic of its own and a unique drop. Drop chance starts at 8% and rises 4 points per kill without it (a pity timer \[A, from stress tests\]), so the drop is guaranteed by the 24th kill. Each rare kill on a character's first time pays a bonus of 1.5 times a normal quest's XP. A world-map icon appears once you've seen a rare, so friends can call it out.

**Treasures (131) \[B\].** Three kinds: plain chests (gold and consumables), puzzle caches (a small environment puzzle, reward a recipe or toy) and Ruin Hunter caches (only visible with Ruin Hunter skill high enough, reward an artifact fragment). Each is once per character, tracked in the collections log.

**Daily and weekly \[B\].** At 30, each region opens one weekly rift: a 15-minute scaling task (close three anima tears) for renown and an upgrade material. Faction dailies come from each people's quartermaster at renown rank 2. A weekly cap on renown from dailies keeps a lazy week from losing ground for good.

**Regional events (11) \[B\].** One per region, from section 9. Each runs on a 2 to 4 hour cycle, lasts 15 to 30 minutes, shows a map marker and a countdown, and scales to the players present. The world-boss tremor event (from 20) is the server-wide one: about every 6 real hours a world boss flies over a region and leaves a scar where a temporary event spawns.

**Cost and MVP.** Contracts and treasures are mostly data: cheap. Rares cost one model rig and one mechanic each: middle. Events need a scheduler and a scaling rule: middle, built once. For MVP: contracts on the hub board, 10 rares, 30 treasures and one regional event (the ruin quake).

## 12. Dungeons boss by boss, with difficulties

&#91;B\] Nine dungeons on map one, each 25 to 40 minutes on normal, built for 4 players and scaling down to 3 with an NPC ally \[A\]. Each has 3 or 4 bosses (31 in all), one mechanic per boss that teaches something used later, and one secret. Door positions use existing caves where one fits; the rest need a new mouth snapped to the terrain.

**Difficulties \[B, after WoW\].**

| Difficulty | Opens | Enemy power vs normal | Loot | Lockout |
| --- | --- | --- | --- | --- |
| Normal | Dungeon's level | 1.0× | Fine and rare, tier of the band | None |
| Heroic | End of the dungeon's band (about +10 levels) | 1.6×, plus one added mechanic per boss | Rare and epic, +1 tier | Daily |
| Mythic | Level 100, for every dungeon | 2.4×, scaled to level 100 | Epic, tier 10 | Weekly |
| Fracture key | Level 100, mythic plus a key level | Mythic × 1.08 per key level | Weekly chest (section 14) | None |

At mythic every old dungeon scales up to 100, which turns 9 dungeons into an endgame pool instead of dead content.

**Boss by boss.**

| Dungeon (level, door) | Boss | Mechanic it teaches | Lore |
| --- | --- | --- | --- |
| 1. Lost-kingdom crypt (15, Central Plains ruins, new mouth) | The tomb warden | Interrupt: stop its rally shout | A human captain still guarding a dead king |
|  | Bone choir | Spread out: rings of sound | Soldiers buried where they fell |
|  | The hollow king | Dodge the slam telegraph \[Locked: boss tells\] | The last human king, risen by tremor-anima |
| 2. Geyser vents (25, near S1) | Steam-mother | Move off pulsing vents | A grub swollen on hot water |
|  | Scorched scavenger | Kill adds before they eat the scale | Found the dragon's scale first |
|  | The boiling heart | Stand in cool pools between waves | Shows a world boss passed under the plains |
| 3. Tower Hills cave (35, door at 3098, 2220) | Bandit chief | Tank swap on stacking bleeds | Runs the bandit muster event |
|  | The tunnel hound pack | Crowd control with diminishing returns |  |
|  | Old watch engine | Hit weak spots from behind (aim matters) \[Locked aim\] | A pre-seal war machine |
|  | Secret: the tunnel queen | Optional, found by a Ruin Hunter glint |  |
| 4. Storm aerie (45, Tepui grotto) | Raptor matriarch | Fight in the air gaps; knock-back toward edges |  |
|  | Storm caller | Lightning chains: stand apart | An Asgardian who went too far into the sky magic |
|  | The thunderhead | Hide behind pillars during the charge | A storm made into a creature by the demon's passing |
| 5. Sunken temple (55, south-west swamp) | Leech priest | Cleanse poison stacks |  |
|  | The two-faced idol | Damage both halves evenly or both heal | Salarn split in stone: dragon and demon \[B\] |
|  | Drowned acolytes | Interrupt three casters at once |  |
|  | The black tide | Climb out of rising water | The swamp's souring anima |
| 6. Goblin warrens (65, goblin door 2178, -1754) | Tinker boss | Disarm bombs on a timer |  |
|  | The pit brute | Kite: too strong to tank face-on |  |
|  | The goblin king's twin heirs | Kill both within 10 seconds | Fighting over who sits closest to the deep |
| 7. Orc obsidian forge (75, Fire Region tunnels) | The slag giant | Cool its armour with water from vats, then strike |  |
|  | War-forge master | Parry his combos into counters \[Locked parry\] | The orc key's keeper |
|  | Bloodrage chieftain | Survive a 20-second enrage | An orc lost to the demon's rage |
| 8. Dragon's ice-halls (85, grotto near the dragon) | Frost-bound guardian | Break ice tombs to free allies |  |
|  | The ice choir | Stay warm near braziers | Dragonite who stayed too close |
|  | Hoard of gifts | Puzzle boss: return Salarn's gifts to their places | Holds the elf key |
|  | Echo of the dragon | A smaller copy of the world boss's moves | Teaches the world boss fight \[B\] |
| 9. Demon's furnace (90, near the demon's bowl) | Cinder hounds | Burst down three linked adds |  |
|  | The flame-tongue | Interrupt chains while dodging fire lines |  |
|  | Heart-fire | Pass the burning mark between players | Holds the Asgardian key |
|  | Echo of the demon | A smaller copy of the world boss's moves | Teaches the world boss fight \[B\] |

**Rules for every dungeon.**

- One boss per dungeon drops a tier-up material for that band \[Locked: tier-ups from region drops\].
- Trash packs are 20 to 30 seconds each (section 6), and there are 5 to 8 packs per dungeon, not 20, so a run stays under 40 minutes.
- A Ruin Hunter secret per dungeon leads to a relic chest.
- Everyone loots their own drop (personal loot), so friends never argue over a drop.

**Cost.** About 31 boss mechanics, 9 interiors and 9 sets of trash. The interiors are the cost: 2 to 4 weeks of blockout and dressing each. The cheap route is to reuse the dungeon kit pieces Tyler is already building for the first dungeon, with a kit per biome (crypt stone, cave, ice, lava). Lock-in: the difficulty multipliers. Tune them once heroic is first played.

## 13. Raids and world bosses phase by phase

&#91;B\] Map one has three full raids, plus the hoard dragon as a one-boss raid lair (the way WoW's early single-boss lairs worked). That clears up sections 8 and 9, which listed the lair beside the raids. Every raid runs in four difficulties and scales from 3 to 10 players with the group formula from section 6.

| Difficulty | Players | Power | NPC allies | Lockout | Loot |
| --- | --- | --- | --- | --- | --- |
| Story | 1 to 10 | 0.6× | Fill every missing role | None | Fine, the story beat |
| Normal | 3 to 10 | 1.0× | Fill missing roles up to 3 | Weekly | Epic, band tier |
| Heroic | 3 to 10 | 1.5× | None | Weekly | Epic, +1 tier |
| Mythic | 5 to 10 | 2.2× | None | Weekly | Epic and legendary, +2 tiers |

Story mode means a solo player still sees the ending of Arc 1 \[B\]. Mythic needs at least 5 because a 3-player mythic is a tuning nightmare.

**Raid 1: The deep (levels 60 to 75, under the East Range).** Five bosses, about 90 minutes on normal.

| Boss | Phases | What it tests |
| --- | --- | --- |
| Goblin war-crane | 1 phase; destroy its bomb hoppers | Target switching |
| The forge-ward golems (2) | Linked health; split the group | Splitting into two teams |
| The deep-root horror | 2 phases; roots grab the healer, then the floor falls | Rescues and movement |
| The lost dwarf lords | Council of three; kill order matters | Priorities |
| The terror of the deep (Balrog-type) \[Locked\] | 3 phases: fire whip on the bridge; the bridge breaks and the fight falls into the dark; a climb back up as it chases | Everything above, on a timer |

**Lair: The hoard dragon (level 80, bottom of the dwarf mountain) \[Locked: just for fun\].** One boss, three phases: on the ground (tank faces it away; tail swipe behind), in the air over the hoard (gold-melt pools, hide behind treasure piles), and enraged on the hoard (all-out burn, coins as shrapnel). Drops the most gold of any fight in the game, but only as a one-time-per-week reward, so it can't become a money farm.

**Raid 2: The seal vaults (level 95, inside the volcano's outer rings).** Six bosses.

| Boss | Phases | What it tests |
| --- | --- | --- |
| Keeper of the first ring | 2 phases; the ring rotates and the safe spot moves | Positioning |
| The cracked sentinels | Pairs; damage one, the other heals | Even damage |
| The ash prophet | Mind-control a player; free them | Crowd control on allies |
| The five locks | Puzzle fight: hold each people's key in its socket while adds come | Coordination |
| The leak | An anima flood boss that grows if nobody stands in the light | Soaking |
| Ashkarath's hand | 3 phases; the first sight of the sealed god's power | Endurance |

**Raid 3: The final reseal (level 100, the volcano's heart).** Four bosses, ending Arc 1.

| Boss | Phases | What it tests |
| --- | --- | --- |
| Ashkarath's herald | 2 phases | Interrupts and movement together |
| The chained echoes of the dragon and demon | Both at once; calm or cull depends on your cause (section 10) | Two-front fight |
| The keeper of the old pact | A spirit of the human captain who fell 500 years ago; he joins you after you beat him | Story turn |
| Ashkarath, through the crack | 4 phases: his projection; the seal sucks the room inward; the five keys turn while you hold; the last burst, and the seal closes | The final test of everything |

**World bosses \[Locked: killable at 80 to 100\].** The dragon and the demon loop out of their bowls and come home. From level 80 each becomes a group fight when it lands.

| Boss | Where | Players | Phases | Respawn |
| --- | --- | --- | --- | --- |
| The dragon | West Snow Massif loop | 3 to 10, scaling | Ground, flight (dodge ice lines), the ice-crack (floor breaks into floes) | Lands every 3 real hours; one loot lockout a week |
| The demon | Fire Region loop | 3 to 10, scaling | Ground, burning trail, the heat-storm (stand in shade) | Lands every 3 real hours, offset from the dragon |

The world bosses never die for good. Beating one makes it fly off wounded until its next landing, which keeps the lore intact: Salarn's halves can't be killed by mortals \[B\].

**Lesser world bosses (6) \[B\].** One in each of the bigger regions from level 30: a lake serpent (lakes, 35), a storm elk king (Tepui, 50), a swamp titan crocodilian (swamp, 55), a rock-troll warlord (East Range surface, 55), a magma behemoth (Fire Region, 75) and an ice drake matriarch (snow massif, 90). Each one appears once every 4 hours, with a 15-minute warning.

**Cost.** A raid boss is about three times a dungeon boss's work. 15 raid bosses, the lair and 8 world bosses are about the same work as 3 more dungeons each. The cheap route is to build the story difficulty first, then scale the numbers; mechanics don't change between difficulties apart from one added mechanic on heroic. Lock-in: the scaling formula, because every boss is tuned against it.

## 14. Endgame loop at 100: keystones, weekly vault, seasons

&#91;B\] At 100 the game changes from "go somewhere new" to "get better at what's here". Four pieces carry it: fracture keys, the weekly tithe chest, seasons and prestige. Together they give a capped player something worth doing every session without needing new zones.

**Fracture keys (Mythic+ style) \[B, after WoW Mythic+\].** Clearing any mythic dungeon gives a key: a dungeon name plus a level, starting at 2.

| Rule | Value |
| --- | --- |
| Enemy power | Mythic × 1.08 per key level (key 10 is about 2.0× mythic) |
| Timer | Par time per dungeon (about 30 minutes); beat it to raise the key 1 to 3 levels |
| Fail | Key drops 1 level, never lost |
| Affixes | From key 4 one weekly twist (for example "tremors": the floor cracks every 30 seconds); from key 7 a second; from key 10 a seasonal one |
| Loot | End chest drops tier-10 epic gear, rising with key level up to key 10, then the weekly chest only |
| Group | 4 players, or 3 with an NPC ally that cuts the chest one level |
| Rating | A score per dungeon, shown on your profile; titles at 1,500, 2,000 and 2,500 |

Key levels have no upper limit, which gives the best players something to chase indefinitely.

**The weekly tithe chest (Great Vault style) \[B, Research: WoW Great Vault\].** Nine slots in three rows. Each slot unlocks by playing, and on reset day you pick one item from whichever slots you unlocked.

| Row | Slot 1 | Slot 2 | Slot 3 |
| --- | --- | --- | --- |
| Raids | 2 bosses | 4 bosses | 6 bosses |
| Dungeons and keys | 1 run | 4 runs | 8 runs |
| World (vaults, events, world bosses) | 2 activities | 4 activities | 8 activities |

The item's power follows the hardest thing done in that row. One choice a week stops gear from flooding, but unlucky players still get something.

**Seasons \[B\].** Each season runs about 3 to 4 months:

- a new set of four keystone affixes;
- dungeon and raid items get one item-power step (+6) so old bests matter but new ones beat them;
- a season track (section 20) with cosmetics only;
- a rotating pool of 6 of the 9 dungeons for keys, so routes stay fresh.

Seasons are the main live-operations rhythm (section 26). Plan a season as a data change (affixes, pool, item level), not new art, so a solo builder can run them.

**Prestige past the cap \[B\].** XP keeps filling after 100. Each full bar (Proposal A's level-100 bar, about 1 million XP) gives one prestige point: a small account-wide reward (a cosmetic, +1% gathering yield up to +10%, or a talent respec). Because the cap is a data value (section 2), prestige points carry over cleanly when the next arc lifts the cap: prestige becomes a head start, not lost time.

**What a capped week looks like (about 12 hours of play) \[B\].** Two to three hours on the raid, three hours of keys, an hour of world bosses and events, two hours of professions and crafting orders, an hour of housing and the rest social and collecting. The weekly chest fills its first slot in each row in about 4 hours, so a casual friend still gets a choice of three.

**Cost.** Keys are a scaling rule plus an affix list: cheap to middle. The weekly chest is a tracker plus a loot table: cheap. Seasons are mostly data: cheap. Lock-in: the key scaling (1.08 per level) and the item-power curve. If they're too generous the gear ladder flattens in one season.

## 15. Solo and small-group delves: Ruin Hunter vaults

&#91;B, after WoW delves\] Vaults are short ruins under the map, 10 to 15 minutes each, for 1 to 4 players with an NPC companion who levels with you. They are the friends-server answer to "nobody else is online tonight": real rewards for solo play, without needing a group. They grow out of the Ruin Hunter skill, so they belong to the lost-kingdom and pre-seal history instead of being generic caves.

**How a vault opens.** Ruin Hunter digs (56 sites, section 9) sometimes turn up a vault entrance. Twelve fixed vaults exist on map one, two per big region from level 15, and each day three are "stirring" (open for full rewards). Higher Ruin Hunter skill shows stirring vaults from farther away and opens their hidden rooms.

**Tiers \[B\].** Each vault has 8 tiers. Tier sets the enemy power and loot.

| Tier | Opens at | Power | Loot |
| --- | --- | --- | --- |
| 1 to 3 | Vault's level | 0.8× to 1.2× band | Fine and rare, band tier |
| 4 to 6 | Level 60 | Scales to your level | Rare and epic |
| 7 to 8 | Level 100 | Mythic-like | Epic, counts for the weekly chest world row |

A "relic key" (one a week from the world row of the weekly chest, plus some from digs) opens the bonus chest at the end of tiers 4 to 8.

**The companion \[B\].** One shared NPC companion for every player: a lost-kingdom scout spirit (placeholder name), bound to the hermit's trinket from section 11. You pick one of three roles for them (tank, healer, damage), and they gain their own levels and talents from vault runs. They also join story-mode raids as one of the NPC allies. One companion with three roles is far cheaper than three companions.

**Vault types (12 vaults, 4 types).**

| Type | Example | Main mechanic |
| --- | --- | --- |
| Crypt | Under the plains ruins | Light a path through dark halls; undead patrols |
| Workshop | Old dwarf seal-works in the East Range | Puzzle machines, steam traps |
| Flooded | Below the swamp's sunken shrines | Water level rises and falls; swim routes |
| Scorched | Pre-seal outposts in the Fire Region | Heat meter, cool pools, lava floors |

Each vault ends with a mini-boss and a story page that fills in the 500 years since the seal, a few lines at a time. All 12 together tell how the kingdoms drifted apart \[B\].

**Why it suits a small server.** 6 to 12 friends rarely line up for raids. Vaults give the solo player about 70% of the gear rate of a dungeon group, which keeps everyone in the same gear range without forcing schedules \[A, stress test on friends drifting apart\].

**Cost.** Middle. Four room kits (one per type) assembled into 12 layouts; the companion is one rig with three skill sets. Lock-in: the solo gear rate. Too high and groups stop meeting; too low and solo players fall behind. 70% is a starting guess to tune.

## 16. PvP: battlegrounds, arenas, warfronts, ranks

&#91;B\] PvP has two halves. The open world follows the locked rules: anyone of another race or faction can be attacked from level 10, death to a player can cost up to 3 items, and your own race or faction is duel-only \[Locked\]. The instanced half (battlegrounds and arenas) is fair and safe: levels and gear are normalised, nothing drops, and it gives honour and looks.

**Open-world rules in numbers \[B on top of Locked\].**

| Rule | Value | Why |
| --- | --- | --- |
| Who can attack whom | Different race or different faction, level 10 and up \[Locked\] | Locked |
| Level gap shield | No attacks on someone 15 or more levels below you | Stops camping new players |
| Item loss | Up to 3 random unequipped bag items, never equipped gear \[B reading of the Locked rule\] | The 3-item loss stings without wiping months of work |
| Protected slot | One item slot you pick is never taken \[A suggestion\] | The stress test found a level-80 loss can cost about 19 hours of income |
| Safe zones | Towns, kingdoms, the hub, start camps |  |
| Bounty | Repeat killers of much weaker players get a bounty any player can collect | Keeps the open world from turning sour |

**Warfronts (from level 70) \[B\].** Once the two causes form (section 10, quest 4.9), two contested zones open: the burned north-east edge and the frozen west edge. Each has five capture points (an old watchtower, a ford, a mine, a shrine, a supply camp). Holding more than half for a week gives your cause a server-wide bonus: +5% gathering yield in that zone and a cause-only vendor. NPC soldiers of each cause fill empty points, so a 6-friend server still has a front to fight on.

**Battlegrounds (3) \[B\].** All open from level 20 with levels scaled to the bracket's top. On a small server NPC fighters fill teams to size, and real players replace them as they join.

| Battleground | Size | Goal | Setting |
| --- | --- | --- | --- |
| Ford of Crowns | 5 v 5 | Capture the flag: carry the old crown banner home | The plains ruins |
| The geyser fields | 8 v 8 | Hold 3 of 5 vents; vents erupt on a timer | Near S1 |
| The burning pass | 10 v 10 | Push a siege engine through three gates | Fire Region pass |

**Arenas \[A\].** 2 v 2 and 3 v 3 from level 40, everyone set to the same level and an even gear score, three arena maps (a ruin courtyard, a stilt-town platform, an ice cave). Rating per bracket, with seasonal titles. On a friends server arenas are mostly for fun: ratings reset each season.

**Honour and war ranks \[B\].** Honour is earned in all PvP (kills, objectives, warfront holds). Ten war ranks unlock in order:

| Rank | Honour total | Unlock |
| --- | --- | --- |
| 1 to 3 | 1,000 to 10,000 | PvP fine gear, a tabard |
| 4 to 6 | 25,000 to 100,000 | Rare PvP set, a war mount look |
| 7 to 9 | 200,000 to 600,000 | Epic PvP set (instanced PvP only) |
| 10 | 1,000,000 | A title and an armoured mount |

PvP gear is strong in instanced PvP and only rare-level outside it, so PvP never becomes the fastest way to raid gear.

**Cost.** Open-world rules are cheap once combat exists. Each battleground is about one dungeon's work, and NPC fighters need decent AI. Arenas are cheap (small maps). Lock-in: the item-loss rule. Settle exactly what can drop before anyone has a level-80 character, because changing it later is a trust problem with friends.

## 17. Professions in depth: 14 skills, milestones, recipes, crafting orders

&#91;B\] Every character can train every skill (no two-profession limit like WoW), because skill levels are part of power \[A\] and friends should be able to play self-sufficiently. What stops one person from doing everything is time: each skill is 1 to 99, and getting all 14 to 99 is a multi-month job. Skill level, not character level, gates what you can gather or make. The tier rule is: to work tier T you need skill about 10 × T \[A ladder\].

**The 14 skills.**

| Group | Skill | Makes or gathers | Station | Racial aptitude \[section 4\] |
| --- | --- | --- | --- | --- |
| Gathering | Mining | Ore, stone, gems in the rough | None (tool: pick) | Dwarf, Asgardian |
| Gathering | Woodcutting | Logs, resin, rare heartwood | None (axe) |  |
| Gathering | Foraging | Herbs, fibres, mushrooms, anima blooms | None (sickle) | Elf |
| Gathering | Hunting | Hides, meat, bone, trophies | None (knife, traps) | Dragonite, Orc |
| Gathering | Fishing | Fish, shells, pearls, rare companions \[Locked\] | None (rod) | Fish-folk |
| Special | Ruin Hunter | Artifacts, relics, vault keys, lore \[Tyler's idea\] | Restoration bench |  |
| Making | Smithing | Plate and mail armour, metal weapons, tools | Forge | Dwarf, Orc |
| Making | Outfitting | Leather and cloth armour, bags | Tanning rack and loom | Human |
| Making | Woodworking | Bows, staves, shields, furniture | Workbench | Elf |
| Making | Alchemy | Potions, elixirs, skill tonics \[Locked\] | Alchemy table | Fish-folk |
| Making | Gemcutting | Gems and weapon decorations \[Locked\] | Lapidary wheel | Dragonite |
| Making | Runecraft | Enchantments, fusion stones \[Locked fusion\] | Rune circle | Asgardian |
| Making | Cooking | Food buffs, feasts | Camp fire or kitchen |  |
| Building | Building | Houses, workshops, town upgrades | Plot or town site | Human |

**Milestones every 10 levels \[B\].**

| Skill level | What opens |
| --- | --- |
| 1 | Tier-1 materials and recipes |
| 10 | Tier 2; first skill tonic recipe (an in-game boost for that skill \[Locked\]) |
| 20 | Tier 3; crafting orders can be filled |
| 30 | Tier 4; a specialisation pick (for example smithing: armour or weapons) |
| 40 | Tier 5; first socket work; the region master station quest |
| 50 | Tier 6; better tool tier, faster gathering |
| 60 | Tier 7; second specialisation |
| 70 | Tier 8; master station recipes, trinkets \[Locked timing\] |
| 80 | Tier 9; set pieces |
| 90 | Tier 10; legendary recipes need raid and dig materials |
| 99 | A cape and title; +5% yield or quality, cosmetic only beyond that |

**Recipes: where they come from \[B\].** About 40% are taught by trainers, 30% come from specialisation and milestone quests, 20% drop (rares, treasures, dungeons) and 10% are found by Ruin Hunter as lost-kingdom designs. That mix means even a top crafter still has to explore.

**Quality \[B\].** Every crafted item rolls a quality of 1 to 5 from skill above the recipe's level, tool tier, station tier and a racial bonus. Quality 5 is the only way to reach the rarity ceiling for crafted gear, which is what makes a dedicated crafter worth asking.

**Crafting orders \[A, after WoW crafting orders\].** A commission board in every town:

- **Public orders:** anyone can fill. The buyer sets a fee and supplies some materials.
- **Personal orders:** sent to one crafter by name.
- **Patron orders:** NPC orders that pay renown, filling the board on a quiet server.

The buyer can supply the rare materials and the crafter's skill decides the quality, so friends trade time for skill instead of everyone grinding everything.

**Master stations \[Locked: one per people\].** Seven master stations, one in each people's home city, each the best place for that people's craft: the dwarf forge, the elven loom-tree, the Asgardian rune circle, the dragonite gem vault, the orc war-forge, the fish-folk brine vats and the human salvage works. A master station adds +1 quality and is required for tier-9 and tier-10 recipes. Using another people's station needs renown rank 3 with them, which ties crafting into reputation.

**Tools \[Locked: the only gear that wears\].** Tools lose 1 durability per gather, 500 to 2,000 durability by tier. Repair costs materials, not gold, so tools don't become a gold sink.

**Cost.** Middle to high. The data is cheap, but 14 skills need hundreds of item icons and models. The cheap route is to ship 6 skills first (mining, woodcutting, fishing, smithing, cooking, building), which already cover the core loop. Lock-in: the tier rule (skill about 10 × tier), because every recipe gets its level from it.

## 18. Currencies and economy in depth

&#91;B on top of A\] The economy uses Proposal A's harder numbers: income about 0.725 × level gold an hour (at least 2), NPCs buy at 30% of value and sell at 130%, and a 5% tax on board sales \[A\]. B adds the currencies its extra features need, keeping the rule that only gold can be traded.

**Gold earned by level (normal play, before spending) \[A curve, recomputed\].**

| Level | Hours played | Gold earned in total | Gold an hour at that level |
| --- | --- | --- | --- |
| 20 | 10 | about 90 | 14.5 |
| 30 | 28 | about 400 | 21.8 |
| 40 | 51 | about 990 | 29.0 |
| 50 | 93 | about 2,370 | 36.2 |
| 60 | 144 | about 4,370 | 43.5 |
| 80 | 329 | about 13,800 | 58.0 |
| 100 | 730 | about 39,800 | 72.5 |

Those totals are before spending. A careful player keeps about half of it.

**Big purchases and when they land \[A\].**

| Purchase | Price | Usually bought at |
| --- | --- | --- |
| Base mount | 200 | Level 21 to 22 (with the +60 quest top-up) |
| Home plot | 1,200 | About 45 |
| Fast mount licence | 1,400 | About 52 |
| Group plot (shared by a guild) | 15,000 | About 80, pooled |
| A luxury (rare mount look, great hall) | 52,000 | Past 100, a long goal |

**All currencies \[B\].**

| Currency | Tradable? | Earned from | Spent on | Cap |
| --- | --- | --- | --- | --- |
| Gold | Yes | Everything | Everything sold by NPCs, board trades | None |
| Anima shards \[A\] | No | Main story, dungeons, raids, rares | Tier-ups and upgrades | 2,000 held |
| Honour | No | PvP (section 16) | PvP gear and looks | 15,000 held |
| Renown | No (it's a rank, not a coin) | Contracts, dailies, quests per people | Unlocks rank rewards (section 19) | Weekly cap on daily sources |
| Relic keys | No | Weekly chest, digs | Vault bonus chests (section 15) | 3 held |
| Season marks | No | Season activities | Season track cosmetics (section 20) | Reset each season |
| Event tokens | No | Holidays (section 23) | That holiday's rewards | Kept a year |

Keeping everything but gold untradable means nobody can buy their way past content, which is the risk once friends start trading.

**Sinks (places gold leaves the game) \[B\].** A sink is any cost that removes gold for good. Without enough of them prices climb over time. B's sinks, roughly from biggest to smallest:

1. Mounts, plots and licences (one-off, large).
2. Crafting station fees: 1% of an item's value per craft at a town station, nothing at your own home station.
3. Board tax: 5% of every sale \[A\].
4. Waypoint travel fees: 1 to 10 gold per jump by distance.
5. Respecs: 25% of points kept free; the Memory Lens costs gold (section 5).
6. Barbershop and looks: small amounts, but frequent.
7. Building upkeep for town upgrades (not for houses or buildings themselves, which never wear \[Locked\]): a small weekly town fund that players can chip into.

There is no repair cost \[Locked\], which removes WoW's biggest steady sink. Station fees and waypoints replace it.

**Faucets (where gold enters) \[B\].** Quests, contracts, selling to NPCs (at 30%), rare drops and the hoard dragon lair. The daily contract cap and the weekly lair cap stop any one faucet from running away.

**The health check \[B\].** Two numbers to watch on the live server (section 26): total gold per active player, and the board price of a tier-5 bar of metal. If either climbs more than 20% in a month, add a sink or cut a faucet.

**Cost.** Cheap: mostly numbers in data. Lock-in: the untradable list. Once a currency is tradable, taking that back angers players, so start strict.

## 19. Reputation and renown per people

&#91;B on the Locked skeleton: seven peoples, five ranks each\] Renown is earned separately with each of the seven peoples. It opens vendors, recipes, master stations, mounts and story, and it is the main thing that makes a region feel like it knows you.

**The five ranks \[B\].** Names are placeholders.

| Rank | Renown to reach | About how long | What it opens everywhere |
| --- | --- | --- | --- |
| 1. Stranger | 0 | Start | Their towns' basic vendors |
| 2. Known | 2,500 | 4 to 6 hours of their content | Daily quests, tier-4 recipes, a tabard |
| 3. Trusted | 8,000 | 15 hours | Their master station (section 17), a ground mount look |
| 4. Honoured | 20,000 | 35 hours | Their set (section 7), housing decor, a title |
| 5. Kin | 45,000 | 70 hours | A unique mount, their legendary recipe, a voice in the story's oath (section 10, quest 5.11) |

Renown sources: their main-story quests (500 each), their contracts (100 to 200), dailies (150), events in their region (250) and their dungeon (300 a run, weekly cap 1,200). An account-wide bonus gives later characters +50% renown with any people a previous character reached Kin with, so alts don't redo it all \[B\].

**Each people: starting stance and signature reward \[B\].**

| People | Starts at | Why (lore) | Rank-5 signature reward |
| --- | --- | --- | --- |
| Humans (free towns) | Stranger, but +1 rank if you're human | Scattered, no kingdom \[Locked\] | The banner of the old crown: a group buff look, and the uprising's last step |
| Dwarves | Stranger | Closed until you prove yourself at the gate | A goat war-mount like the gate statues \[Locked image\] |
| Elves | Stranger, −1 rank for humans | High and mighty \[Locked\] | A living-wood glider (flight look) |
| Asgardians | Stranger, −1 rank for humans | Looked down on humans \[Locked seed\] | A sky-rope grapple toy and a storm-cloud mount |
| Dragonite | Stranger | Insular \[Locked city note\] | An ice drake mount |
| Orcs | Stranger | Built for war and watching the seal \[Locked\] | An ash hound mount |
| Fish-folk | Stranger | Loose and open \[Locked city note\] | A river serpent swimming mount |

The −1 rank for humans with elves and Asgardians starts them at "Wary" (a below-Stranger step that only sells basics), so the human resentment is something you feel, not just read. It fades with one rank of play.

**Cause standing (from level 70) \[B\].** Separate from the seven peoples, each character has standing with their chosen cause (calm or cull, section 10). It opens warfront rewards and the cause ending's cosmetics. Switching cause is allowed once a season and resets cause standing to zero.

**Kingdom politics \[B\].** Because the kingdoms split at 70, a few actions move renown both ways: helping the elven calm cause can cost a little Asgardian renown, and the other way round. The cap on any loss is 10% of a rank, so politics colour play without punishing it.

**Cost.** Cheap: a renown table and rewards per people. The rewards themselves (mounts, sets) are the art cost. Lock-in: the rank thresholds, since every renown source is sized against them.

## 20. Collections: mounts, companions, looks, achievements, titles

&#91;B\] Collections are the long tail: things to chase that never make you stronger but always show what you've done. Everything here is account-wide unless it says otherwise, so a friend's alt doesn't start from nothing.

**Target counts for map one \[B\].**

| Collection | Count at launch of Arc 1 | Main sources |
| --- | --- | --- |
| Mounts | 45 | 7 renown, 6 lesser world bosses, 3 raids plus the lair, PvP ranks, holidays, rares, crafting |
| Companions | 60 | Rares, fishing, digs, dungeons, holidays, the one-in-a-huge-number drops \[Locked\] |
| Looks (appearances) | Every item's look, about 1,200 | Any item you've ever picked up \[Locked: look id separate\] |
| Achievements (feats) | About 400 | Exploration, quests, dungeons, raids, PvP, skills, collections |
| Titles | About 60 | Feats, ranks, Kin with a people, skill 99 capes |
| Toys | About 40 | Treasures, holidays, Ruin Hunter |
| Lore pages | About 150 | Vaults, digs, books in cities |

**Companions \[Locked: rare drops with personality and lore\].** Each companion has a home, a personality line and an element that follows its origin (a fishing companion leans water \[Locked\]). Odds by rarity \[B\]:

| Rarity | Base odds | Rising chance | Expected wait |
| --- | --- | --- | --- |
| Common | 1 in 50 | None | A session |
| Uncommon | 1 in 500 | None | A week of that activity |
| Rare | 1 in 5,000 | +10% of base per 1,000 tries | A month |
| Mythic | 1 in 20,000 | Doubles every 20,000 tries | Months, but it happens \[A suggestion\] |

The locked "one in a million off a random mob" is kept as a single legendary companion with a server-wide announcement when it drops. The stress test showed a straight one-in-a-million is never seen on a small server \[A\], so B proposes the rising chance. Open decision.

**Looks book (transmog) \[B\].** From level 20, at any town mirror. Any look you've unlocked can be put on any item of the same armour type. Changing a look costs a little gold (a sink). Outfits save up to 10 full looks. Hiding head, cloak and shoulders is free.

**Mount journal \[B\].** Pick a favourite ground, flying and swimming mount; a "random favourite" button. Mounts are account-wide unless they are a rank-10 PvP or a Kin reward, which stay with the character who earned them.

**Achievements \[B\].** Points per feat (5 to 50). Categories: Exploration (every region's map), Quests (every region's story), Dungeons and raids (every boss on every difficulty), PvP, Professions (each skill to 50 and 99), Collections (10, 25, 50 mounts and so on), World events, and Feats of strength (one-time, like the first kill of a world boss on the server).

**The trading post \[B, after WoW's\].** A monthly list of about 10 tasks ("finish 5 contracts", "catch a rare fish") that pays a play-only currency for a rotating shop of cosmetics. No real money, ever \[section 3: no cash shop\].

**Cost.** Cheap systems, expensive content: 45 mounts and 60 companions are a lot of models. The cheap route: recolours and variants count, and only the Kin, raid and mythic ones need unique models. Lock-in: the look id being separate from the item id, which is already locked.

## 21. Housing and guilds

&#91;B\] Housing sits in the open wild land the layout keeps empty for it \[Locked: plenty of unclaimed land for players to build on\]. Guilds grow from a friend group at 20 into founded factions at 80 \[Locked\].

**Where houses can go.** The five open wild-land zones W1 to W5. Proposal A's land study found room for about 190 to 376 home plots across them, because W1 and W3 are mostly too steep \[A, land capacity sim\]. For a friends server that is plenty. For a bigger server, B suggests an "instanced neighbourhood" fallback later (the way WoW's housing uses neighbourhoods), flagged as a lock-in choice below.

**Plot sizes \[B\].**

| Plot | Size | Price | Opens | Holds |
| --- | --- | --- | --- | --- |
| Home plot | 24 m × 24 m | 1,200 gold \[A\] | Level 40 | A house, a garden, 1 station |
| Large plot | 40 m × 40 m | 4,000 gold | Level 60 | A bigger house, 3 stations, a stable |
| Group plot | 80 m × 80 m | 15,000 gold, pooled \[A\] | Level 80, guild rank | A hall, 6 stations, guild bank, a portal stone |

**Building \[Locked: buildings never wear\].** Houses are put together from pieces made with the Building skill (section 17): walls, floors, roofs and doors by tier and people style (dwarf stone, elven living wood, human salvage, and so on). Building pieces snap to a 1 m grid on the plot. Decor (about 300 items at launch) comes from crafting, renown, holidays and collections.

**What a house does \[B\].** A personal station of your choice with no station fee, a bound hearth point, a storage chest that links to your bank, a garden for herbs (one harvest a day) and a trophy wall that shows collection items. A rested-XP bonus fills twice as fast at home.

**Guilds \[Locked stages\].**

| Stage | When | Members | Gets |
| --- | --- | --- | --- |
| Group | Level 20 | 2 to 10 | Shared chat, a group banner, shared quest progress |
| Guild | 5 members, all level 40 | Up to 50 | Guild bank, ranks and permissions, a tabard, guild feats |
| Founded faction | Level 80, a group plot, 1 Kin rank between members \[Locked: factions at 80\] | Up to 100 | A claim on an open-wild zone, NPC settlers (see below), a faction renown track of its own, warfront banners |

**Founded factions and NPC towns \[B, links to Proposal D\].** At 80 a founded faction can turn its group plot into the seed of a town. NPC settlers arrive and the town grows by the free-will rules in Proposal D: jobs, food, births and trade, with the 5% daily drain cap protecting it from griefers \[D\]. This is the most ambitious idea in B, so it is a Later item, after map one is about 80% built.

**Cost.** Home plots and building pieces: middle. Group plots and guild systems: middle. Founded-faction towns: high (Proposal D is a project of its own). Lock-in: open-world plots versus instanced neighbourhoods. Open-world housing is part of the vision, but it caps how many players can own land. Decide before selling the first plot.

## 22. Social, group finder, account-wide progress

&#91;B\] On a server of 6 to 12 friends the hardest problem isn't finding strangers; it's that friends play at different times and drift apart in level \[A stress test\]. So B's social tools aim at three things: playing together at any level, finding each other's progress, and not losing your place when you switch characters.

**Playing together at any level \[B\].**

- **Level sync:** join a friend's group and you can scale down to their level (or they up to yours, capped at +10) for the group's content. Rewards match your real level. This was the stress test's fix for friends drifting apart \[A\].
- **Shared quest progress:** in a group, a quest step done by one counts for everyone who has the quest within 100 m.
- **Mentor bonus:** a player helping someone 20+ levels lower earns a small amount of a mentor currency for looks.

**Group finder \[B\].** Two parts:

| Part | What it does | Opens |
| --- | --- | --- |
| Hub board | A physical board at the hub where you post "looking for" notes | Level 15 |
| Finder menu | Queue for any dungeon, vault, battleground or raid; fills missing roles with NPC allies after 5 minutes \[A\] | Level 15 |

The NPC-ally fill after 5 minutes means a group of 2 can always start a dungeon. NPC allies are weaker than players (about 70%), so a full player group is still the best way to go.

**Chat and contact \[B\].** Channels: say, yell, group, guild, whisper, trade (town only), local region, and a looking-for-group channel. A friends list that is account-wide, shows a friend's character and where they are, and a "summon to group" stone at every inn.

**Account-wide progress \[B, after WoW's warband\].**

| Shared across the account | Stays with each character |
| --- | --- |
| Mounts, companions, looks, toys, titles | Level, talents, specs |
| Achievements | Gear and bags |
| Renown discount (+50% after Kin, section 19) | Skill levels (but +10% XP for skills a previous character took to 99) |
| A shared account vault (section 3) | Main story progress (with a skip for a second run, once one character finishes Arc 1) |
| Map exploration and waypoints | Cause choice |
| Prestige points (section 14) |  |

**Cost.** Level sync is the expensive one: every enemy and reward needs to read an "effective level". Everything else is cheap to middle. Lock-in: build level sync into the combat numbers from the start (an effective-level value next to the real one). Adding it later means touching every damage formula.

## 23. World events and the yearly calendar

&#91;B\] The calendar has three layers: the in-game day and season cycle, timed world events from section 11 and 13, and eight lore holidays in real-world time. Every holiday comes from the locked lore, one per people plus one for the seal, so the calendar teaches the history.

**The in-game clock \[B, from Proposal D\].** One game day is 4 real hours (3 hours of day, 1 of night), so evening play sees both. A game season lasts 7 game days (28 real hours), and a game year is 4 seasons (about 4.7 real days). Weather and seasons change what you can gather (winter herbs, spring floods). Game-day length is an open decision because Proposal D's towns run on it.

**Timed world events (repeating).**

| Event | Cycle | Length | From level |
| --- | --- | --- | --- |
| Regional events (11, section 11) | 2 to 4 hours | 15 to 30 min | Region's band |
| World-boss flyover and scar | About 6 hours | 20 min | 20 |
| Lesser world bosses (6, section 13) | 4 hours | Until killed, up to 30 min | 30 |
| Dragon and demon landings | 3 hours, offset | Until beaten | 80 |
| Warfront week | Weekly | All week | 70 |
| Traveling merchant caravan (rare goods) | Game-weekly | 1 game day | 1 |

**The eight lore holidays (real-world time) \[B\].** Each lasts 10 to 14 days with its own quests, a boss or minigame, event tokens (section 18) and a few rewards (a mount or companion, looks, toys, a title).

| Holiday (placeholder) | When | People and lore | Activities |
| --- | --- | --- | --- |
| Planting Day | Spring (March) | Elves: Salarn planted the tree about 1,000 years ago \[Locked\] | Plant anima saplings around the map; a lantern climb up the tree |
| The Tide Moot | Late spring (May) | Fish-folk | A fishing derby, a stilt-town boat race |
| Sky Rope Games | Summer (June) | Asgardians | Grapple and glide races down the tepui |
| Seal Day | Midsummer (July) | All seven peoples: the seal about 500 years ago \[Locked\] | A mock battle of the old war; the hollow king boss returns as a holiday boss |
| The Gate Feast | Late summer (August) | Dwarves | Goat races at the Great Gate, a brewing contest |
| Ash Night | Autumn (October) | Orcs: honouring those lost to the demon's rage | A ghost-walk to the volcano foot, bonfires |
| The Fallen Crown | Late autumn (November) | Humans: remembering the lost kingdom and the soldiers it gave \[Locked\] | Dig the ruins for lost banners; the uprising rally speech |
| Frost Vigil | Winter (December) | Dragonite | Ice sculpting, a frozen-lake festival, snowball fights |

Two things are deliberately left out: there is no holiday for Ashkarath, and Salarn's split has no celebration. The first is a villain, and the second is a wound the next arc may want to use \[B\].

**Cost.** Middle per holiday (a quest set, a boss reuse, a few rewards), and they reuse existing places. Cheap route: launch with two holidays (Seal Day and Planting Day) and add one every couple of months. Lock-in: the in-game clock. Weather, gathering and Proposal D's towns all run on it.

## 24. Travel: mounts, flight, waypoints, hearth

&#91;B\] Map one is 8.2 km across. Travel has to keep it feeling big in the first 20 levels and small enough at 80 that friends can meet up in a couple of minutes. Speeds use the 7 m/s run speed from the layout research \[Layout v2\].

**Speeds and when you get them.**

| Way to travel | Speed | Opens | Crossing the map (8 km) | Cost |
| --- | --- | --- | --- | --- |
| Running (by race, section 4) | 6.6 to 7.3 m/s | 1 | About 19 min | Free |
| Base ground mount | 11 m/s (+60%) | 20 \[Locked\] | About 12 min | 200 gold \[A\] |
| First flying mount | 14 m/s, slow climb | 30 (quest) \[Locked: flying is priority\] | About 10 min, straight line | Quest plus 300 gold |
| Fast ground mount | 14 m/s (+100%) | 50 \[Locked licence\] | About 10 min | 1,400 gold licence \[A\] |
| Momentum flight (skyriding style) | 12 to 40 m/s by dive and climb | 50 | 4 to 6 min | Comes with the licence |
| Swimming mount | 9 to 12 m/s in water | Fish-folk Kin, or a rare | n/a | Renown |
| Waypoint jump | Instant, 5 s cast | 20, between towns you've walked to \[A\] | Instant | 1 to 10 gold by distance (a sink) |
| Homeward anima (hearth) | Instant, 10 s cast | 1 | Instant | Free, 15-minute cooldown |

The 30 to 50 gap (flying slower than a fast ground mount until 50) is deliberate: flying is in early because it's the locked priority, but at first it only beats ground travel over cliffs and lakes.

**Where flying is limited \[B\].** No flying inside cities and kingdoms (land at the gates), inside dungeons, raids and vaults, or within 300 m of an active world boss. Each region's first visit must be on the ground until you've found its waypoint, so exploring still happens on foot. That rule is a WoW lesson: unlimited early flying empties the ground.

**Other ways to move \[Locked\].** Free climbing on any climbable-looking surface with real grip and slope physics. Flight races (dragonite wing-burst, Asgardian sky leap, section 4), movement spells later (an air dash), and buildable flying machines later.

**Waypoints \[A\].** Every town, kingdom and big outpost has one: about 30 on map one. You unlock one by walking to it once. Group plots can build a portal stone to one waypoint of the guild's choice.

**Cost.** Ground mounts: middle (a rig per mount body type, about 6 types). Momentum flight: middle to high, since it is a physics feel job. Waypoints and hearth: cheap. Lock-in: the max flight speed. At 40 m/s the world streams in about 6 times faster than at running speed, and the terrain streaming has to keep up. Test it before promising it.

## 25. Interface and quality of life

&#91;B on the Locked WoW-style UI plan\] WoW-scale features mean WoW-scale screens. The rule B adds: every system in this doc must be reachable in two clicks or one key, and no system may need an outside website to understand (section 6: the best stat shown in the talent screen).

**HUD (always on screen) \[Locked plan, movable in edit mode\].**

| Piece | Where by default | Notes |
| --- | --- | --- |
| Health, resource, target frame | Bottom centre | Resource shape follows the weapon \[Locked\] |
| Action bar, 10 slots plus presets | Bottom centre | Alt+1, 2, 3 swap presets \[Locked\] |
| Dodge charges and cooldown | Above the bar | Two pips (section 6) |
| Minimap with tracking toggles | Top right | Ore, herbs, glints, rares seen |
| Quest tracker | Right | Up to 8 tracked; main story pinned on top |
| Group frames | Left | Up to 10, with NPC allies marked |
| Chat | Bottom left | Tabs per channel |
| Event and boss timers | Top centre | Only while something is live |

**Screens (one key each) \[B\].**

| Key | Screen | Holds |
| --- | --- | --- |
| C | Character | Gear, stats with plain-words help, looks |
| N | Talents and specs | Trees, paths, "best stat" hint |
| P | Abilities | Spellbook with videos of each ability |
| L | Journal | Quests, lore pages, story recap per chapter |
| M | Holo map \[Locked\] | Regions, waypoints, events, friends, rares you've seen |
| K | Skills | 14 skills, milestones, recipe book |
| J | Adventure guide | Every dungeon, raid and boss with a plain-words guide and loot |
| I | Group finder | Section 22 |
| H | Collections | Mounts, companions, looks, toys, feats |
| G | Guild | Members, bank, plot, faction |
| B | Bags | With sort, search and an auto-sell for grey items |

**Quality of life list \[B\].** Each is cheap and each saves real annoyance:

- Area loot (one click loots every corpse in 10 m).
- Auto-stack and a separate material bag that holds 1,000 slots of crafting stuff.
- Shift-click any item, quest or map spot into chat to link it.
- A "why can't I" tooltip: grey buttons say exactly what's missing ("needs Mining 40").
- One switch turns all hints off \[Locked\].
- Colour-blind palettes and text scale.
- Rebind every key; controller support later.
- A recap screen when you log in after more than 3 days: where you were, what you were doing.

**Cost.** The HUD is middle and already being built (the HUD handoff). Each screen is a few days in Godot's UI system. The adventure guide is the most work, because it needs text for every boss. Lock-in: none heavy. Build every screen from one shared panel kit so the art style can change later in one place.

## 26. Server, saves and live operations

&#91;B\] The friends server comes first \[Locked\], but every choice here should survive growing to a few hundred players without a rewrite. That's the line between "prepare now" and "overbuild".

**Server shape \[B\].**

| Piece | Friends server (now) | Growth route (later) | Prepare now? |
| --- | --- | --- | --- |
| Game server | One Godot headless server, authoritative (the server decides hits, loot and gold) | Split by region: one process per few regions, handing players across borders | Yes: keep all game rules on the server from day one. Moving rules off the client later is a rewrite |
| Dungeons, raids, vaults | Instances in the same process | Separate instance processes | Partly: give each instance its own state object now |
| Saves | One database file (SQLite) | A real database server (Postgres) | Yes: write saves through one save layer so the swap is one file |
| Accounts | A simple account list | Proper logins | No: friends server can stay simple |
| Proposal D towns | Run at the lowest detail level when nobody is near (D's four detail levels) | Same | Yes: the fast-forward model costs almost nothing \[D\] |

**Save rules \[Locked foundation and B\].** Level is saved as total XP plus the curve version, so lifting the cap never migrates saves \[Locked\]. Every saved position carries a map id \[A\]. Every item saves its item id, tier, rarity, quality and look id separately \[Locked: look separate\]. Story flags are per character and per server (section 2). Saves happen on every important event (loot, trade, level, quest) and every 60 seconds, with a daily backup kept for 30 days.

**Per-server load budget for map one \[B estimate, to test\].**

| Thing | Budget at once | Why |
| --- | --- | --- |
| Players | 12 now, 100 tested | Friends first; 100 shows where it breaks |
| Active enemies near players | About 300 | Only enemies within 150 m of a player think every tick |
| NPCs in towns | About 500 at full detail near players, thousands more at lower detail | Proposal D's detail levels |
| Server tick | 20 a second for combat, 1 a second for far-off systems | Common for action games of this kind |

How much the map can hold before it breaks is Proposal C's job; these are only B's starting budgets.

**Hosting routes \[B; prices are rough guesses, not checked\].**

| Route | Roughly | Good for | Lock-in |
| --- | --- | --- | --- |
| Tyler's own PC while playing | Free | Testing with 2 to 4 friends | None |
| A small rented server | Low tens of dollars a month | 6 to 30 players | None, it's the same server program |
| A bigger cloud setup with region splitting | Hundreds a month | Hundreds of players | Only if built cloud-specific; keep it a plain program |

**Live operations rhythm \[B\].** A small patch every 2 weeks (fixes and tuning), a content update every 2 to 3 months (a holiday, a vault, a class or a race), and a season every 3 to 4 months at 100 (section 14). The two health numbers from section 18 (gold per player and a reference metal price) plus three more get logged daily: average session length, level spread across friends, and which content nobody touches.

**Cost.** The server-authoritative rule is the expensive part, and it's the one to pay for now. Everything else grows in steps. Lock-in: client-side game rules. If loot or damage is decided on a player's machine, adding a second friend who wants to win is the end of fair play.

## 27. Build order and honest cost for a solo builder

&#91;B\] Everything in sections 3 to 26 is WoW-scale, and WoW took a large studio years. One builder with AI agents can't build all of it at once, so B is ordered so that every step leaves a game friends can play, and each later step adds to it without tearing earlier work out.

**Order of building \[B\].** Weeks are rough solo estimates with AI help, assuming the Blender-agent and single-Godot-agent setup.

| Step | What gets built | Rough weeks | Playable result |
| --- | --- | --- | --- |
| 1. Foundations | Server-authoritative combat, saves (XP plus curve version, map id, look id), effective level for level sync, the item power formula | 6 to 10 | Two friends can fight things together and nothing breaks on save |
| 2. MVP slice | 2 races, Warrior and Ninja with 2 specs each, Central Plains plus the hub, chapter 1, contracts, 6 skills, the crypt dungeon, base and first flying mount | 16 to 24 | Friends server, levels 1 to 20 |
| 3. Chapter 2 | S1 and S2, geyser vents and Tower Hills dungeons, Eastern Lowlands, World-Tree Hill, the elven kingdom (blockout), renown for 3 peoples, vaults (first 4) | 14 to 20 | Levels 20 to 40 |
| 4. Chapter 3 | Tepui and Asgard, the swamp, S3 and S4, 2 dungeons, the bar fight, housing plots, 3 more races | 16 to 24 | Levels 40 to 60 |
| 5. Chapter 4 | The dwarf mountain and the deep raid, Fire Region, 2 dungeons, warfronts, path talents, more classes | 20 to 30 | Levels 60 to 80 |
| 6. Chapter 5 | West massif, the hoard lair, world bosses, 2 dungeons, seal vaults and final raid | 20 to 30 | Levels 80 to 100, Arc 1 ends |
| 7. Endgame | Keys, weekly chest, seasons, prestige, arenas, battlegrounds | 8 to 12 | A capped loop |
| 8. Later | Founded-faction towns (Proposal D), holidays beyond two, collections growth, the trading post | Ongoing | Live game |

Total for steps 1 to 7: about 100 to 150 weeks of focused work, so roughly two to three years for one builder. That is the honest number. The cheap way to shorten it is to cut breadth, not depth: fewer races and classes at launch, every dungeon reusing biome kits, and story-mode raids before heroic tuning.

**Cheap versus expensive routes, the five biggest jobs \[B\].**

| Job | Cheap route | Expensive route | Recommendation |
| --- | --- | --- | --- |
| Races (7 bodies) | One shared base body with per-people proportions and heads | Seven fully separate rigs | Cheap first; it's locked that each people has one skeleton, so share as much as the skeleton allows |
| Classes (6 × 3 specs) | 2 classes at launch, one per update | All 6 at once | Cheap |
| Dungeons and raids | Biome kits reused across interiors | Hand-built interiors | Kits, then hand-dress boss rooms only |
| Quest writing | 150 hand-written, the rest templated contracts | All hand-written | Cheap: the density principle is about places to linger, and contracts do that |
| Voice | Text plus a few voiced lines per main character | Full voice | Cheap |

**Six-month simulation: Proposal A versus B (12 friends) \[B\].** Both proposals use the same XP curve, so the same friends reach the same levels. What differs is how their hours feel. "Fresh" is first-time content, "varied repeat" is repeatable content with rotation (keys, vaults, contracts, events), and "plain grind" is killing the same things to fill the bar.

| Player type (count) | Hours in 6 months | Level reached | A: plain-grind share | B: plain-grind share |
| --- | --- | --- | --- | --- |
| Casual (2) | 121 | 55 | 47% | 17% |
| Regular (4) | 302 | 77 | 57% | 24% |
| Keen (4) | 562 | 92 | 58% | 23% |
| Hardcore (2) | 1,040 | 100 | 46% | 19% |
| **Median** |  | **55 to 100 spread** | **57%** | **23%** |

What it says: the levels are the same, but B's extra systems turn about a third of all play from plain grind into something with variety. The price is the build time above. The level spread (55 to 100) is the same in both, which is why level sync (section 22) matters more than any other social feature. Script: claude-proposals/sims/proposal\_AB\_six\_month\_sim.py.

**What to build first from B even if B isn't chosen \[B\].** Level sync, the item power formula, the effective-level value, server-authoritative rules, and the look id. These five cost little now and are expensive to retrofit.

## 28. Open decisions and sources

**Open decisions B raises, most urgent first.** None of these are made; each one blocks something.

| # | Decision | B's suggestion | Blocks | Lock-in if wrong |
| --- | --- | --- | --- | --- |
| 1 | Server-authoritative rules from day one | Yes | Everything multiplayer | Very high |
| 2 | Item power formula and rarity ceilings (section 7) | 100 + 12(tier−1) + 6 × rarity | Every enemy and reward | High |
| 3 | Level sync and an effective-level value (section 22) | Build it into combat now | Friends playing together | High |
| 4 | Time-to-kill table (section 6) | As written | Enemy health | Middle |
| 5 | The five keys and the calm-or-cull causes (section 10) | As written | Chapters 4 and 5, three dungeons | Middle |
| 6 | What PvP item loss can take (section 16) | Bag items only, one protected slot | Open-world PvP | High (trust) |
| 7 | Rare companion odds (section 20) | 1 in 20,000 with a rising chance; keep one 1-in-a-million legendary | Companion drops | Low |
| 8 | Game-day length (section 23) | 4 real hours | Weather, gathering, Proposal D towns | Middle |
| 9 | Open-world plots or instanced neighbourhoods (section 21) | Open world for friends; instanced later if the server grows | Housing | Middle |
| 10 | Ability slots: 6 or 10 (section 6) | 10 plus 3 presets | Every class kit | Middle |
| 11 | Which people is the "giant" build (section 4) | Asgardians | Body and speed tuning | Low |
| 12 | Classes beyond Warrior and Ninja (section 5) | Mage, Ranger, Warden, Wildcaller | Art and balance plan | Middle |
| 13 | Spec switch cost (section 5) | Keep 25%, Memory Lens keeps 75% | Talents | Low |
| 14 | Max flight speed (section 24) | 40 m/s, after a streaming test | Terrain streaming | Middle |
| 15 | More towns (section 9) | 11 new towns and outposts | Layout v3 | Low (Tyler: "we'll see after the v4.2") |

Lore threads B leans on but doesn't decide: how visible the lost-kingdom ruins are, the dwarves' role in forging the seal (B uses "they forged the five keys"), why the kingdoms sought Salarn's favour, and what Ashkarath wants once free. Those stay with Tyler.

**Sources read for B.** Each was opened and read; all are suggestions to weigh, not rules.

- [The Great Vault Guide (Icy Veins)](https://www.icy-veins.com/wow/great-vault-guide): 9 slots in three rows (raids 2/4/6 bosses, dungeons 1/4/8, world 2/4/8), one pick a week. Used in section 14.
- [Flexible Raid (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Flexible_Raid): raids that scale with group size. Section 6 and 13.
- [Raid lockout (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Raid_lockout): weekly lockouts. Section 13.
- [Level scaling (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Level_scaling): scaling zones and level sync ideas. Section 22.
- [Rest (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Rest): rested XP. Section 3.
- [Movement speed (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Movement_speed) and [Speed (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Speed): run and mount speeds. Section 24.
- [Level squish (Warcraft Wiki)](https://warcraft.wiki.gg/wiki/Level_squish) and [Level squish inevitable (Blizzard Watch)](https://blizzardwatch.com/2019/03/22/level-squish-inevitable/): why a high cap needs XP planning. Section 2.
- [Chromie Time and the new level cap (Laptop Mag interview)](https://www.laptopmag.com/features/wow-dragonflight-game-director-ion-hazzikostas-explains-chromie-time-and-new-level-cap-in-dragonflight): level-scaled zones and caps. Section 2.
- [WoW Archivist: Flight (Engadget)](https://www.engadget.com/2014-06-05-wow-archivist-flight.html): why unlimited early flying empties the ground. Section 24.
- [Mounts guides (Warcraft Tavern)](https://www.warcrafttavern.com/wow-classic/guides/mounts/): mount level and cost pacing. Sections 18 and 24.
- [Too much anima (Mein-MMO)](https://mein-mmo.de/en/wow-after-months-of-complaints-players-now-have-too-much-anima,701033): a capped currency that went wrong. Section 18.
- [The F-words of MMOs: faucets (Game Developer)](https://www.gamedeveloper.com/design/the-f-words-of-mmos-faucets) and [Money sinks (RuneScape Wiki)](https://runescape.wiki/w/Money_Sinks): sinks and faucets. Section 18.
- [Archaeology training (RuneScape Wiki)](https://runescape.wiki/w/Archaeology_training): an archaeology skill done well. Sections 15 and 17.
- [World of Warcraft professions (StrategyWiki)](https://strategywiki.org/wiki/World_of_Warcraft/Professions): profession structure. Section 17.
- [Zone level ranges (Mobalytics)](https://mobalytics.gg/wow-forever/guides/zone-map-level-ranges): zone banding. Section 9.
- [Server-authoritative logic (AccelByte)](https://accelbyte.io/blog/server-authoritative-logic-to-prevent-cheating): why the server should decide. Section 26.

**Wording scan.** Sections 10 to 28 were checked for words from Tyler's older projects. The only hits are the game's own economy words (a trade channel, the trading post, board trades, hoard coins) and they stay.
