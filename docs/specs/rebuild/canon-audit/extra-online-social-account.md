# Canon audit: online, social and account layer

Area: extra-online-social-account. Audit date: 2026-10-28. No files were edited.

Summary: canon is written for a shared online world, but the online model itself is still an open decision inside canon. Nobody has carried that decision into OPEN-QUESTIONS.md. Most other findings here come from that one gap. None of them blocks the current solo build of levels 1-40.

Duplicates merged: the hosting, cost and moderation finding is folded into finding 1. The HUD "hide or offline" question was dropped, because ch40 and Tyler's 2026-10-27 UI decision already settle it.

## Critical

None. Nothing in this area blocks the solo levels 1-40 rebuild.

## Major

### 1. The online model is still open in canon, has no hosting, cost or moderation plan, and was never filed as an open question
Type: decision-conflict and scope-risk. Severity: major.

What is wrong: canon's own sources say the online model is not chosen. Hosting, authority, persistence and player count are all open, and so are server population and instance policy. Several chapters are still worded as if a model were chosen: 100-player shards, server validation of combat and trade, host/guest restart tests. These are not strictly incompatible, because one player hosting can still be authoritative. But they assume a choice nobody has made. Canon also requires moderation and reporting tools for release, and it has no business model. Nothing in canon says who pays for always-on servers, where they run, or who reads player reports. OPEN-QUESTIONS 1-46 and DECISION-LOG have no networking entry. OQ3 covers only the ending in a shared world. The 2026-10-27 research recommends single-player first. The current v4.3 build has no networking code.

Evidence:
- sources/2026-10-16-Mechanics-and-Features-Inventory.md:232, UI08: "Open scope decision... Choose initial authority, hosting, persistence and player count".
- sources/2026-10-16-Mechanics-Review-Decisions.md:65: "Server population, raid party size, dynamic scaling formula and instance policy remain open."
- 01-Game-Rules.md:85: "Initial online world capacity target is 100 concurrent players per shard". The same line also calls this a target "requiring load tests".
- 12-Engineering-and-Playtest-Acceptance.md:9: "The server validates combat hits, XP grants, recipes, inventory, trade".
- 12-Engineering-and-Playtest-Acceptance.md:39: "content moderation/reporting tools, performance on named minimum hardware".
- 54-Beta-Readiness-and-Divine-Power.md:91, BETA10: "host/guest restart, loot eligibility".
- 38-HUD-Menus-and-Interaction-Design.md:281: "Invite, Accept, Decline, Leave, Promote, Mute, Block, Report."
- 13-Remaining-Systems-and-Content-Rules.md:7: "immutable account/character identity for saves and moderation".
- 13-Remaining-Systems-and-Content-Rules.md:41: "Real-money monetization is outside this baseline".
- docs/research/2026-10-27-solo-mmorpg-build-method.md:69: "optional small co-op only after 1-40 is fun solo".
- OPEN-QUESTIONS.md:10, OQ3: covers only the ending in a shared world.

Suggested fix: add OQ 47, "Online model", with costs for each option.
- A) Single-player first, then 2-5 friend co-op hosted by one player once levels 1-40 are fun. No server bill and very little moderation. Dedicated shards would become a separate, funded project.
- B) Dedicated 100-player shards as ch01 states. This needs an approved hosting budget, a host and a named moderation owner before any work starts.
- C) Single-player only, with the social layer cut.
Recommend A. It matches the research, the ch55 solo-first rule and "nothing requires a group". Note that A and C scale back the shared world Tyler confirmed (ch01:85, ch17:9), so this is Tyler's call, not a default. Keep ch12's request-ID and atomic-commit save design now so co-op stays possible. Once Tyler chooses, align ch01 line 85, ch12 and ch54 BETA10.

Question for Tyler: How should the game run online: solo first with friend co-op later (recommended), paid 100-player servers, or solo only?

### 2. No list of which social features work solo, which need online play, and which already have both modes
Type: scope-risk. Severity: major.

What is wrong: the decision in finding 1 touches a lot of canon, and nothing records what each option would break. A solo-first build risks half-building online-only features without knowing it.

Online-only, so dead in a solo build:
- parties, raids and the group scaling formula (ch01:85-89)
- Need/Greed rolls, contribution eligibility and the 2-minute reconnect grace (ch01:57-59)
- guilds and guild halls (ch13:39, ch01:71)
- friends, presence and moderation (ch38, ch12:39)
- the player market, mail, direct trade and player shops (ch29:25, ch13:41-43)
- all of PvP (ch01:97-99)
- shared homes and their permissions (ch01:71-73)
- the 100-player shard and multiplayer publication gates (ch12:33, ch12:39)

Already works solo: personal boss loot, companions and auras, the local profile, personal node depletion, one-owner homes, and player-founded factions (ch13:59).

Already dual-mode in canon, so these are not gaps: pause (ch55:41), rest and time skips (ch24:75), cooldowns (ch55:29), offline and empty menu states (ch38:67, ch40:15, ch40:149), the solo-first release case (ch55:178), and a market that survives being empty (ch29:27).

Still open: who owns saves (local slots or a server store; ch12:5-9 against ch44 and ch60), and the party column in cinematic_scenes.csv.

Evidence:
- 01-Game-Rules.md:85: "The world is shared. Parties support up to five players".
- 29-Shops-and-Player-Trade.md:27: "self-earned materials remain alternatives to an empty player market".
- 12-Engineering-and-Playtest-Acceptance.md:39: "multiplayer synchronization, anti-duplication tests, permission abuse tests".
- 55-First-Playable-Design-Completion.md:178: "A solo-first candidate records co-op case 24 as not applicable".
- v4.3 scripts/hud/widgets/chat_frame.gd:2: "local only for now".

Suggested fix: attach this list to OQ 47. Tag every social rule in ch01, ch13, ch29, ch38 and ch40 as solo-safe, online-only or dual-mode, so the solo build skips the online-only items on purpose.

Question for Tyler: none. The list supports finding 1.

## Minor

### 3. Ch01 states party, raid, shard and scaling numbers in rule voice, but Tyler's record says they are open
Type: contradiction. Severity: minor.

What is wrong: ch01's header marks every number as a designer proposal, so the chapter does not claim approval. But lines 85-89 give party 5, raid 20, 100 per shard, health scaling 1+0.65*(n-1) and damage scaling 1+0.08*(n-1) with no label at paragraph level. The PvP paragraph at line 99 has one. Tyler's 2026-10-16 record lists these as open. None of them is tracked in OPEN-QUESTIONS or DECISION-LOG.

Evidence:
- sources/2026-10-16-Mechanics-Review-Decisions.md:59: "group credit, loot and enemy scaling are not yet settled."
- sources/2026-10-16-Mechanics-Review-Decisions.md:59: "instancing and player-specific story-state recommendations are proposals".
- 01-Game-Rules.md:89: "Group encounter health scales by 1 + 0.65*(players-1)".
- 01-Game-Rules.md:99: "designer completion of the existing three-item rule". This shows the label lines 85-89 do not have.

Suggested fix: label ch01 lines 85-89 "designer completion, PROVISIONAL pending Tyler". Log the values (5, 20, 100, 0.65, 0.08) under OQ 47.

Question for Tyler: Do you approve party 5, raid 20, 100 per world and 0.65 health scaling, or keep them provisional?

### 4. The player market fee is 2% in ch01 but 3% in ch29 and the data, and ch38 adds bidding that canon never defines
Type: contradiction. Severity: minor.

What is wrong: neither fee rule is newer than the other. The 3% rule is more detailed and is already in the data. Separately, ch38 has a "Bid or buy" control, but canon defines only fixed-price sales and funded buy orders. Auctions only ever appear as proposal EC04. The "Commission" control is fine: commissions with escrow are defined in data/crafting_world_plan.json.

Evidence:
- 01-Game-Rules.md:61: "Board fee is 2 percent of sale value, paid on success".
- 29-Shops-and-Player-Trade.md:25: "a three-percent fee only on completed sales".
- data/commerce_rules.csv, COMMERCE_FRACTION: "floor(total copper times 0.03)".
- 13-Remaining-Systems-and-Content-Rules.md:41: "fixed-price sales and buy orders, all funded in escrow".
- 38-HUD-Menus-and-Interaction-Design.md:265: "Controls: List, Search, Inspect, Bid or buy, Commission".

Suggested fix: use 3% and change ch01 line 61. Rename ch38's "Bid or buy" to "Buy or fill order". Optionally add a commerce_rules row that points to the commission rules.

Question for Tyler: Should the player market fee be 3% (ch29 and the data) or 2% (ch01)?

### 5. The family homestead is not marked as personal or shared
Type: plot-hole. Severity: minor.

What is wrong: ch01:87 already gives the general rule. Story content lives in private or party instances, the party leader's scene sets the presentation, and personal relationships use local presentation layers. Canon never applies that rule to the homestead as a place you walk around. The house, yard, farm and family could be a shared open-world landmark or a personal instance, and canon does not say which. Each family is also re-skinned to match the player's people, which only works if presentation is per player. OQ42 covers the farm's content, not who sees it.

Evidence:
- 32-Opening-Campaign-Continuity.md:7: "begins at the character's woodland family homestead, with their parents".
- 32-Opening-Campaign-Continuity.md:9: "The family remains alive and available for later contact."
- 40-Existing-HUD-Data-Bindings.md:29: "The housing tab presents personal campaign homes".
- data/cinematic_scenes.csv, party column: "Private story scene or party-ready boundary".
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md, step 5: "The homestead and forest first".

Suggested fix: add one line to ch32 saying the homestead (house, yard, farm and family) is a personal story location under the ch01:87 rule. Visitors see the host's family, and nobody else sees it. Build it as its own scene so it can be instanced later. This costs nothing in the solo build.

Question for Tyler: If friends join later, should each homestead be private, with visitors seeing the host's family?

### 6. The rare-creature "wait option" skips time in a shared world, with no rule for how
Type: contradiction. Severity: minor.

What is wrong: story time skips such as MQ01 "Rest until evening" are already covered, because they happen inside private story scenes. The remaining gap is ch13's open-world wait option for rare-creature hunters. The world is shared and runs a 90-minute day. Canon does not say whether waiting changes only that player's sky and spawns, whether a party has to agree, or what other nearby players see.

Evidence:
- 13-Remaining-Systems-and-Content-Rules.md:63: "a local wait option reaches the next safe period".
- 55-First-Playable-Design-Completion.md:29: "an online world is not paused by one player menu".
- 44-Opening-Adventure-Build-Handoff.md:27: "choose Rest until evening when ready".
- 55-First-Playable-Design-Completion.md:69: "evening_confirmed; time_segment=evening".

Suggested fix: rule that the wait option shifts only the player's own presentation and rare-spawn phase. In co-op it needs the host's agreement. Add one line saying story-beat time_segment values are local to their scene. Record both under OQ 47.

Question for Tyler: none.

### 7. Visible story changes to the world are not sorted into shared or personal (extends OQ3)
Type: gap-missing. Severity: minor.

What is wrong: the principle is already set. Quest completion is per character, landmarks show stable shared conditions, and personal changes use local layers (ch01:87). Late joiners rebuild what they see (ch55:49). OQ3 already asks about per-player phases. What is missing is the list that applies this rule to each visible story change:
- the road blocked in MQ06 and reopened in MQ07
- Confluence's level-40 expansion
- the 12 regional-event results, such as the quay seals
- the postwar NPC dialogue variants

Evidence:
- 08-Campaign-and-Side-Quests.md:79: "Secure the depot... before announcing the road open."
- 08-Campaign-and-Side-Quests.md:87: "Walk the reopened road with the first scheduled convoy".
- 20-World-Activities-and-Pacing.md:33: "Confluence expands shops and training as the forty milestone."
- 01-Game-Rules.md:87: "Open-world landmarks show stable shared conditions".
- data/regional_event_contracts.csv, consequence: "Working quay gains visible inspected seals".

Suggested fix: add a world-state table under OQ3 or ch55. Mark each change as a personal phase, a stable shared state, or a local presentation layer. The solo build should read each state per character so co-op stays possible.

Question for Tyler: none new. This is covered by OQ3.

### 8. No rule for friends at different levels playing together
Type: gap-missing. Severity: minor.

What is wrong: canon deliberately lets outlevelled content stay easy, so a high-level friend making ordinary content trivial is intended. What is missing is any opt-in level sync or mentor mode for dungeons and story instances. There is also no rule for gating instance entry or limiting rewards when party levels are far apart. Inventory rows PR05 and SO07 raise this question, but no chapter adopts an answer.

Evidence:
- sources/2026-10-16-Mechanics-and-Features-Inventory.md:77: "Decide... how friends at different levels stay together."
- data/world_level_policy.csv: "do not replace the creature's level with the highest party member".
- data/mechanics_coverage.csv, SO07: "Shared quest credit, level sync, mentor support", marked Addressed.

Suggested fix: when co-op is scheduled, add a provisional rule. In dungeons and story instances, higher players are scaled down to the content band. In the open world, there is no sync. Log it under OQ 47.

Question for Tyler: none now.

### 9. The coverage table marks open social and online items as "Addressed"
Type: data-mismatch. Severity: minor.

What is wrong: every row in mechanics_coverage.csv uses the same "Addressed" text, with a caveat that not every option was adopted. Some rows point at the wrong chapter: UI08 and UI09 point at ch11, which says nothing about hosts, servers or co-op. The real material is in ch01:85, ch01:99, ch36 and ch44:117. PV06 is actually cut by ch17:15. The real gaps hidden behind "Addressed" are:
- PV04: there is no 300 m safe-start rule anywhere in canon
- PR05: no level sync or catch-up
- SO07: no level sync, mentor support or NPC dungeon allies
- PV05: no conflict areas are placed (see finding 10)

Evidence:
- data/mechanics_coverage.csv, UI08: "Addressed by completed baseline rules", pointing at chapter 11.
- data/mechanics_coverage.csv, PV04: "Safe starting zones roughly 300 metres across."
- A grep of 11-Interface-Art-Audio-and-Cinematics.md for host, server, shard and co-op finds nothing.

Suggested fix: point UI08 and UI09 at ch01, ch36 and ch44. Mark PV06 "cut (ch17)". Re-tag PV04, PV05, PR05 and SO07 as open or partial, with a pointer to OQ 47.

Question for Tyler: none.

### 10. PvP has loss rules but no places, and a PvP finder page is planned anyway
Type: gap-missing. Severity: minor.

What is wrong: ch01 makes PvP opt-in "in marked conflict areas or agreed challenges". No data file marks a conflict area, and regions, placements and settlements have no PvP field. The Group Finder PvP tab is only a layout stub, and its data links are copied from the dungeon finder. Having no PvP rewards or honour ranks is intentional (ch17:15). The two-companion default has its own balance profile (ch01:99). Neither of those is a gap.

Evidence:
- 01-Game-Rules.md:97: "PvP is opt-in in marked conflict areas or agreed challenges."
- 40-Existing-HUD-Data-Bindings.md:177: "Group Finder — Player vs. Player". data/existing_hud_tabs.csv HUD_TAB_group_pvp has the status "layout".
- 17-Launch-Scope-and-Implementation-Order.md:15: "large competitive battleground rules... are not independent launch systems".
- 13-Remaining-Systems-and-Content-Rules.md:17: "Later competitive PvP retains two active companions".

Suggested fix: record that launch PvP means agreed duels and challenges only, with no conflict areas placed. Either give the PvP finder its own job (posting and accepting challenges) or hide it. Re-tag PV05 as partial.

Question for Tyler: For launch, should PvP be agreed duels only, leaving conflict areas and caravan raids for later?

### 11. Guilds have commands and screens but no founding cost, creation gate, storage location or shard scope
Type: gap-missing. Severity: minor.

What is wrong: guild commands, payloads and tests exist (ui_commands.csv lines 34-35 and their matching files), and so do the guild tabs. Four things are still unset:
- the founding price and minimum member count, which Tyler's record leaves open
- whether "guild registration" at Confluence (a level 40-45 hub) means you must reach Confluence or level 40 to create a guild
- where guild shared storage physically lives when there is no hall
- whether a 100-member guild can span more than one 100-player shard

Evidence:
- sources/2026-10-16-Mechanics-Review-Decisions.md:67: "No exact guild founding price... was specified."
- 13-Remaining-Systems-and-Content-Rules.md:39: "player market, appearance service and guild registration."
- 01-Game-Rules.md:85: "100 concurrent players per shard, matching a guild's initial member cap".

Suggested fix: park guilds as online-only. When co-op is planned, write a one-page guild spec with the feature-spec skill.

Question for Tyler: none now.

### 12. No player cap for instances, and a 20-player group with companions could put 60 fighters in a small room
Type: gap-missing. Severity: minor.

What is wrong: groups cap at 20, and ch12 plans a twenty-player performance test. Three things are still unspecified:
- whether a 20-player raid group may enter instanced dungeons and story instances, or only a 5-player party (dungeons.csv has no max-player column)
- how many companions each player keeps in a large group: group scaling counts players only, while two companions each stays the default, so 20 players could field 60 combatants in a 30 x 24 m room
- who gets the aura first, given its eight-recipient cap: a full party already has 15 eligible recipients

Evidence:
- 01-Game-Rules.md:85: "a raid-style group can join up to twenty for convenience".
- data/dungeons.csv header: "solo,party,checkpoints", with no max-player column.
- 18-Dungeon-Rooms-and-Attack-Timelines.md:63: "30 × 24 metres at local [0, 0, 0]."
- 35-Class-Builds-Buffs-and-Auras.md:13: "with an eight-recipient tuning cap".

Suggested fix: add provisional rules.
- Instanced dungeons allow at most 5 players. Raid-size groups are for open-world bosses only.
- Players come first for auras, then the nearest companions.
- Companions per player may drop in large groups, but Tyler must confirm, because ch01:99 calls two companions the default.
Count actors in the ch12 twenty-player test.

Question for Tyler: none now.

### 13. The rebuild plan has no co-op checkpoint and no standing rule that keeps game state apart from scenes
Type: build-plan. Severity: minor.

What is wrong: START-HERE-NEXT-SESSION steps 0-7 never mention multiplayer. They also never state the cheap standing rule that would keep co-op possible later: game state lives in services and data, scenes only display it, and transactions commit once with an ID. Canon already has the parts. Ch40 has the UiContent / UiState / UiActions / game_bridge split, and ch36 has commit-once transactions. The plan just does not point at them. The HUD's social pages are not a problem: ch40:15 and Tyler's 2026-10-27 decision keep them, showing an honest offline state.

Evidence:
- docs/specs/rebuild/START-HERE-NEXT-SESSION.md:32-39: steps 0-7, with no networking step.
- docs/research/2026-10-27-solo-mmorpg-build-method.md:69: "single-player first, with game state kept apart from presentation".
- 40-Existing-HUD-Data-Bindings.md:15: "Offline social panels retain an honest connection state".
- studio/DECISION-LOG.md, 2026-10-27: "every ch40 data binding".

Suggested fix: add a standing rule to the plan that points at the ch40 split and the ch36 commit-once rule. Add step 8: a co-op checkpoint after the 1-40 vertical slice.

Question for Tyler: none.

### 14. The v4.3 HUD shows 3 party frames, but canon needs 4, and chat has no guild channel
Type: data-mismatch. Severity: minor.

What is wrong: a five-player party means four other members, and F2-F5 select them. The v4.3 HUD prototype handles only party1 to party3. That limit appears in the widget default, ui_state, layout_a.json and the demo state. Chat has only General, Combat and Party tabs, and no guild channel id exists, although canon lists guild chat.

Evidence:
- v4.3 scripts/hud/widgets/party_frames.gd:7: units list of "party1", "party2", "party3".
- 40-Existing-HUD-Data-Bindings.md:29: "must represent all four other members of a five-player party".
- 39-WoW-Style-Targeting.md:15: "F2–F5: Select party member in stable displayed order."
- v4.3 scripts/hud/widgets/chat_frame.gd:7: only General, Combat and Party tabs.

Suggested fix: when the HUD re-skin reaches these frames, add party4 to ui_state, layout_a.json, the widget default and demo_state.json. Add a guild channel id to the chat data, even if it stays hidden. setup() already accepts a units override, so this is cheap.

Question for Tyler: none.

### 15. Account rules are missing character slots and name rules
Type: gap-missing. Severity: minor.

What is wrong: bank contents are already per character, because account_scope.csv shares only collections. Moving items between your own characters is covered by mail (ch13:41) and the transfer transactions in ch26:9. Two gaps remain. Canon never says how many character slots an account has. It also has no rule on whether names must be unique or which characters, such as Unicode, are allowed.

Evidence:
- data/account_scope.csv, ACCOUNT_OWNERSHIP: "Transfers are explicit server transactions".
- 13-Remaining-Systems-and-Content-Rules.md:23: "A home or public bank starts with 120 slots".
- sources/2026-10-16-Mechanics-and-Features-Inventory.md:162, SO08: "Account-wide mounts, looks, collections, banks". This was a proposal and was not adopted.

Suggested fix: add rows to account_scope.csv:
- character slots: provisional 7, one per people
- names: unique only when online, with an allowed-character list
- bank: personal (an explicit row)
Also say outright that mail can go to your own characters.

Question for Tyler: none now.

### 16. "Server invasions" and caravan raids appear in ch13 but are never defined
Type: gap-missing. Severity: minor.

What is wrong: ch13:57 promises homes are safe from "ordinary server invasions", but no canon file defines an invasion. Ch17:15 already rules out sieges on player homes at launch, so this is loose wording. Ch13:43 states caravan cargo, route events and player raiding as a current rule. The inventory source calls caravans a future proposal (EC05), and no caravan route or cargo data exists. Caravans do appear as quest content, for example C01 Caravan Margin.

Evidence:
- 13-Remaining-Systems-and-Content-Rules.md:57: "not destroyed by ordinary server invasions while the owner is away".
- 13-Remaining-Systems-and-Content-Rules.md:43: "Caravans have explicit cargo and route events".
- data/mechanics_coverage.csv, BU06: "Siege damage, invasions, repairs and restoration quests."

Suggested fix: reword ch13:57 to "hostile events or sieges (not a launch system, see ch17)". Mark caravan cargo, route events and raiding as future and online-only, or point ch13:43 at the C01 quest as the launch version. Add "invasions: not a launch system" to the BU06 and QU10 notes.

Question for Tyler: none.

## Coverage note

Audited the MMO-style social and online layer. Grepped chapters 01, 04, 11, 12, 13, 17, 26, 29, 35, 36, 38, 39, 40, 43, 44, 54, 55, 57 and 59 for PvP, guild, party, group, server, instance, account, trade and chat.

Read in full:
- ch01 lines 55-100
- ch13
- ch17 lines 5-25
- ch26 lines 1-15
- ch29 lines 1-30
- ch43
- ch12
- the ch38 social screens
- the ch40 party, guild and group-finder bindings
- ch44
- ch54 BETA10
- the ch55 clocks and menus

Sources: sources/2026-10-16-Mechanics-Review-Decisions.md, and Mechanics-and-Features-Inventory rows UI08, UI09, PR05, SO04-08, PV01-06, EC04, BU04 and QU12.

Data: account_scope, commerce_rules, mechanics_coverage, regional_event_contracts, world_level_policy, the dungeons header, the cinematic_scenes party column, resource_node_contracts ownership, ui_screens and ui_commands.

Also checked:
- OPEN-QUESTIONS 1-46 (only OQ3 touches the shared world)
- DECISION-LOG through 2026-10-27
- the rebuild START-HERE plan
- the HUD round 1-2 mockups
- the 2026-10-27 solo build-method research
- v4.3 code for networking (none found), party frames (3 units) and chat (local only)

Not read in depth:
- the ch18 room list beyond D04
- ch24 conversation states
- the mixed-party text in each of the 113 quest records
- ch19 and ch23 world changes. These are covered only through the OQ3 extension in finding 7.

No files were edited apart from this audit file.
