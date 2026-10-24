# Master checklist: levels 1-40 (build-1-40)

Started 2026-10-23 (Claude, cloud session, branch `agent/build-1-40`). Source of every line: canon data in `game/data/canon/` (main_quests, side_quests, dungeons, creatures, wilderness_bosses, riding_quests, items, recipes) and the campaign layer in `game/data/campaign/`. Updated after every piece.

**Legend**
- `[T]` built and tested: a suite job ran it and passed (job name given). "scripted" = the test fast-forwards or teleports (stated in the test); "real keys" = `watchdog_real`, which presses E like a player.
- `[B]` built but untested: code/data exist, no job exercises it.
- `[ ]` not built.
- `[X]` blocked (see OPEN-QUESTIONS).
- "data only" = the stage records exist and the generic quest runner completes them (jobs `quest_runner`, `quest_side`, `campaign_xref`), but no test walks the world for it.

Baseline after merging main (run 20261023-144826, all tiers): 43/55. Latest full run 20261023-183343: 49/58, then canon_data and scene_load fixed (51/58). The 7 still red are legacy hub checks outside the campaign (life, nile, picker, life3, planet, terrain8k, playthrough grip); see STATUS.md.

## Cross-band systems
| Item | Status | Evidence / note |
|---|---|---|
| Campaign profile, save v6, gates | [T] | campaign_profile, campaign_gates |
| Quest runner, receipts (no double pay) | [T] | quest_runner, quest_side, campaign_xref |
| Dialogue runner | [T] | dialogue |
| NPC spawner and routes | [T] | npcs |
| Encounters, kill XP (class step / 35) | [T] | encounters, cford, d2run |
| Combat, all 7 classes | [T] | class_combat |
| HUD and WoW targeting | [T] | hud_targeting |
| Defeat, graves | [T] | defeat |
| Dungeon instance (doors, rooms, reset, first clear once) | [T] | dungeon_instance, d1run, d2run |
| 17 general skills, professions, stations | [T] | professions, gathering_rules |
| Vendors and the vendor screen | [T] | vendor_ui |
| Campaign fast travel | [T] | campaign_travel |
| Art registry | [T] | art_registry |
| Art manifest wired (real assets, stand-in fallback) | [B] partial | Ford: 13 art buildings + art inn (cford). woodland_dressing now mounted in hub_main (item art, woodland set, homestead set dressing; switch anima/art/woodland_dressing). Not yet looked at rendered; GPU unmeasured. |
| Tyler's woodland set (D13 drop, hatchet+pick at Crafting 10, no abilities) | [T] | art_registry (items, recipes at bench/Crafting 10, drop rule, no abilities, roll_campaign hook); cford (real D13 first clear gives a Warrior the battle-axe) |
| Real-key watchdog | [T] to level 40 | watchdog_real: OPEN01 -> inn morning -> D13 in/out -> MQ03..MQ07 by E (generic tracker-follower), level 40 at Confluence, 0 filler kills |
| Quest reward choices (C/A item choice) claimable in play | [T] | watchdog_real: all 7 main-quest choices taken by E (before 2026-10-23 no player path existed) |
| Audio: place ambience, music cues, enemy wind-up/impact, boss stings, quest chimes, UI clicks | [T] wiring / not listened | campaign_audio job; studio-original synthesised library (docs/specs/build-1-40/audio-pass-1.md) |
| VFX: MQ06 depot fires (particles, smoke, embers, crackle, steam puff) | [T] wiring + isolated render | d3run; refs/build-1-40/2026-10-23-mq06-fire-vfx-isolated.png (software GL; reads as a fire with a smoke column; not yet seen in the depot at game camera) |
| VFX: boss landing dust, death dust, phase shake | [T] wiring | campaign_audio |
| World Tree reveal at MQ07_05 | [T] | d4run |
| Quest guidance: ! ? ◆ world markers, [E] prompt, key-cap hint, minimap ! pins, tracker instruction + distance/direction + description | [T] wiring / not seen on screen | quest_ui (Tyler request 2026-10-24) |
| Performance at the homestead / Ford | [ ] | not measured since the build (no GPU here); TESTS-TO-RUN for Tyler |

## Band 1-5: home (R01)
| Item | Status | Evidence |
|---|---|---|
| Zone: family homestead, woodland, gathering | [T] | homestead, gathering_rules, watchdog_start |
| MQ01 A Fire of Your Own (6 stages, OPEN01-09) | [T] real keys | opening, watchdog_real |
| S25 The Camp Above the Mist (NPC001; opens after Bartle is met) | [T] real E path | sidewalk |
| Family NPCs (ROLE_PARENT_A/B, BROTHER, SISTER) | [T] | opening |
| MQ01 reward: C item choice, 12000 copper, 774 XP | [T] | opening (exact canon XP/copper) |

## Band 5-10: the road (R01)
| Item | Status | Evidence |
|---|---|---|
| MQ02 The Road Without Lanterns (Bartle, the clash) | [T] real keys | opening, watchdog_real |
| S26 The Locked Cupboard (NPC323) | [T] real E path | sidewalk |
| S76 Marks on the Pasture Road (NPC004) | [T] real E path | sidewalk (den pin added) |
| Old Crown Ford arrival + Dena's inn | [T] | opening, cford (art inn since 2026-10-23) |

## Band 10-17: Old Crown Ford (R01, SET01)
| Item | Status | Evidence |
|---|---|---|
| Zone: SET01 blocks, streets, flora, art buildings | [T] | cford |
| MQ03 A Place at the Table | [T] scripted | cford, opening |
| D13 Rootshelter Grotto, boss CR001 Ruvashi | [T] | cford, watchdog_real (door in/out) |
| Sides S01 S03 S05 S06 S07 S09 S11 S15 S16 S28 S29 S77 | [T] real E path | sidewalk (fixed: offered sides could never be accepted; S77 camp pin added) |
| Level 17 by quest sums | [T] | cford |
| Tyler woodland battle-axe + chain blades (D13 first clear by class, 15% after) | [T] | cford, art_registry |
| Woodland hatchet + pickaxe (Crafting 10) | [T] data/rules | art_registry (recipe book, locked below 10); crafting it in play not walked |

## Band 14-24: Lantern Uplands (R02), MQ04
| Item | Status | Evidence |
|---|---|---|
| Zone: R02 quarry, S77 camp | [T] | d1run |
| D01 Lantern Quarry, boss CR003 Khorvask | [T] | d1run |
| S27 S78 | [T] real E path | d1run, sidewalk |
| Zone: Lantern Depot SET02 | [T] | d2run |
| MQ04 Beyond the Warning Stones (Ketta, CR002 pack) | [T] real E path | d2run |
| Sides S02 S10 S12 S13 S14 S17 S19 S21 S79 | [T] real E path | sidewalk |
| W01 Tervuun (CR021, L30) | [T] real E path | sidewalk (S79_2 kills it) |

## Band 24-31: MQ05
| Item | Status | Evidence |
|---|---|---|
| MQ05 Beneath the Watchtower | [T] | d2run |
| D02 Watchtower Lower Halls, boss CR004 Oruveth | [T] | d2run |
| Level 31 by MQ05 end | [T] | d2run: quests reach 28; 79 ordinary L28 kills close the band (stated) |

## Band 31-38: MQ06 (R02)
| Item | Status | Evidence |
|---|---|---|
| MQ06 The Last Lantern: contract, team, enforcers (surrender), fires, Vharok drive-off, Ketta | [T] real E path | d3run (fixed: last fire stayed lit; OP_OBJ14 had no world object) |
| D03 Underford Cistern, boss Cistern Lieutenant (stand-in) | [T] | d3run: rooms 1-3, first clear once |
| S80 A Debt Beneath the Ford | [T] real path | d3run (fixed: two-item hand-over counted only one) |
| Sides S04 S08 S18 S20 S23 | [T] real E path | sidewalk (5 of their objects had no placement; added 2026-10-23) |
| CR005 Vharok drive-off at 30% | [T] | d3run: level 40, outcome retreated |
| Level 38 by the band end | [T] | d3run: quests reach 37, ~22 ordinary kills close it |

## Band 38-40: MQ07 and the road (R01 -> R03)
| Item | Status | Evidence |
|---|---|---|
| MQ07 A Road with Your Name, Confluence arrival | [T] real path | d4run (escorts at stated test speed) |
| World Tree reveal at MQ07_05 start | [T] | d4run |
| Level-40 floor at MQ07_06 | [T] | d4run: 110136 -> 116480 (top-up ~6.3k XP); the module's own top-up report does not capture "before" (minor) |
| Sides S22 S24 S30 | [T] real E path | d4run, sidewalk (S24_2 gained deliver_to; MK_S30_STOP moved onto the reopened road) |
| QRIDE01 A Road Shared (Varushi loan, Z rides 1.6x) | [T] real E path | d4run (Varushi stand-in object added) |
| Basic Riding licence + first Varushi purchase | [T] | d4run: 120000 + 180000 copper, once each; savings at 38 were 41 gold, so affordable (answers OQ 2) |
| W02 Vareshan (CR022) | [T] | d5run |
| MQ08_01-03 (stop line) | [T] | d5run |

## Items, gear, recipes (1-40)
| Item | Status | Evidence |
|---|---|---|
| Canon items/recipes imported (1,145 / 968) | [T] | canon_data, professions |
| Quest rewards (copper, XP, C item choice) | [T] to MQ05 | opening, cford, d2run |
| Loot tables LOOT_D13 / D01 / D02 | [T] | dungeon_instance |
| LOOT_D03 | [B] | |
