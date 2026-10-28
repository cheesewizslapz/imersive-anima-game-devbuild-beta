# Engagement design for MMORPGs and RPGs (levels 1-40, solo developer)

Researched 2026-10-27. 15 tool calls. Source quality note: the strongest primary material is Jeffrey Kaplan's GDC 2009 quest talk (via Game Developer coverage), Blizzard developer quotes on the Cataclysm revamp, the Aion churn data-mining article, and two academic retention studies. Stardew, Valheim and Albion findings are mostly secondary commentary; no developer-authored loop breakdowns were found for those three (see Gaps).

## 1. Core loop and secondary loops in successful MMOs/RPGs

### Takeaway
The successful games do not rely on one loop. They run a short repeatable core action (fight, gather, farm) inside several interlocking secondary loops (skills, crafting, economy, home/base, story), and each loop feeds the others; Koster argues an MMO needs "many individual subgames", of which combat is only one.

### Cited Findings
- Koster's theory: fun is essentially pattern mastery; players stop having fun once they have mastered a pattern and gain nothing from repeating it — [Zen of Design (Damion Schubert) on Koster](https://zenofdesign.com/pattern-breaking-metapatterns-and-a-theory-of-fun)
- A third-party summary of Koster's talk lists as ingredients of fun: a repeatable core verb, growing competence, challenges at the edge of ability, consequences for failure — [Windley summary of Koster talk](https://windley.com/archives/2007/03/the_core_of_fun_ralph_koster.shtml) (secondary write-up, not Koster's own text)
- Koster argues a successful MMO probably needs many individual subgames (combat being one), and that MMO combat, when correctly executed, keeps players captivated for months even though it is not deep on its own; his team later broke MMO combat into pieces to design a deeper crafting system — [Engadget, GDC Online 2012 Koster keynote](https://www.engadget.com/2012-10-10-gdc-online-2012-raph-kosters-keynote-on-a-theory-of-fun-10-ye.html); [raphkoster.com](https://raphkoster.com/gaming/futuredev.shtml) (exact page for the "subgames" quote not verified; came via search summary)
- WoW: Blizzard made quests the spine of levelling. Plan was 600 quests (EverQuest had about 1,200); an empty quest log in alpha "felt very broken", so WoW shipped with 2,600 quests; Burning Crusade 5,300; Wrath 7,650 — [Game Developer, GDC 2009 Kaplan](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- WoW: "completing quests must be the smart way to play"; Kaplan called XP and gold tuning "often a pillar of design that gets overlooked" — [Game Developer, GDC 2009 Kaplan](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- WoW combat target was about one minute per fight — [Game Developer, GDC 2009 Kaplan](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Old School RuneScape: Jagex designers hold a rule of not undermining players' accumulated effort (not invalidating old grinds); new skills (Sailing) are designed to expand progression and to work for non-combat "skillers"; nostalgia brings people back, new content keeps them — [Eurogamer interview via scour.ing](https://scour.ing/@hugonoss/p/https://www.eurogamer.net/old-school-runescape-interview-why-people-still-playing-25-years-later); [Sailing dev blog discussion (Reddit mirror)](https://teddit.bsalzberg.com/r/MMORPG/comments/1me4a58/osrs_sailing_development_blog_an_overview_on_why)
- OSRS: when Jagex asked players how they feel while playing, "relaxation" came up repeatedly — [Mein-MMO](https://mein-mmo.de/en/faszination-old-school-runescape,277090)
- OSRS through self-determination theory: it meets needs for autonomy, competence and relatedness, with rewards tied to time and skill — [Oxford Internet Institute video](https://www.oii.ox.ac.uk/news-events/videos/why-are-so-many-people-playing-runescape-again/)
- Albion Online: nearly every item is player-crafted from player-gathered resources; designers want as few developer-made items as possible; "you are what you wear" (gear defines skills, no classes); full loot only in red/black zones, safer blue/yellow zones — [ExitLag overview](https://www.exitlag.com/blog/albion-mmo-meaning/); [Mein-MMO on Albion black market](https://mein-mmo.de/en/albion-online-der-schwarzmarkt,149214/) (secondary/marketing sources)
- Albion criticism: mid-to-late game grind and hardcore nature are a barrier for casual players; concerns about economic balance — [GamePressure quoting Wccftech review](https://www.gamepressure.com/games/movie.asp?GRU=13795)
- Valheim: core loop described as non-linear progression — gather resources, build fortified settlements, craft stronger gear to summon and defeat each boss ("Forsaken"); each biome adds a food set raising health/stamina caps — [Supercraft Deep North guide](https://www.supercraft.host/article/valheim-deep-north-guide-2026/) (fan guide, not developer)
- Stardew Valley daily loop: wake, choose tasks, spend energy and time, gain rewards, sleep, repeat — [hamatti notes / review](https://notes.hamatti.org/Gaming/Video-games/Reviews/Stardew-Valley) (secondary)
- Stardew: "not one mechanic... five systems that feed each other, and the loop between them is the whole point" — [Summer Engine blog](https://www.summerengine.com/blog/make-a-game-like-stardew-valley.md) (SEO-style blog, weak)
- Stardew: the daily cycle means you cannot do everything in one day, which forces players to compartmentalise; villagers keep their own schedules, making the world feel alive — [PCGamesN on Stardew map design](https://www.pcgamesn.com/stardew-valley/stardew-valley-map-design)
- Stardew: early energy/time feel tight; later upgrades (sprinklers, better tools) make the same daily loop richer and more efficient — [urgametips review](https://urgametips.com/stardew-valley-review-why-it-became-a-forever-game/) (weak source)
- These loops are also called "compulsion loops" / "one more turn" — [Nintendo Life Soapbox](https://www.nintendolife.com/news/2021/03/soapbox_why_do_people_love_games_like_stardew_valley_and_animal_crossing)

### Inferences
- A common shape emerges: (a) a 30-90 second core action, (b) a session loop that turns its output into something (crafting, building, selling, quest hand-in), (c) a long arc that unlocks a new place or tier (Valheim biome, WoW zone, Stardew season). For a solo 1-40 build, three or four interlocking loops (combat, gathering/skills, crafting/homestead, quest story) are probably enough; more loops multiply content and balance cost.
- Stardew's "time limits force choice" and its "same loop gets richer through upgrades" pattern suit a homestead start area: tool and building upgrades make old chores faster rather than replacing them.
- OSRS's "never invalidate old effort" rule is a cheap safeguard for a solo dev: new tiers should add, not make earlier gathering/crafting worthless.
- Albion shows a fully player-driven economy needs a population; a single-player-first game cannot copy it directly, but can copy "most gear is crafted from gathered materials" so gathering stays relevant.

### Gaps
- No developer-authored breakdown found for Stardew's, Valheim's or Albion's loops; the citations above are commentary or fan guides.
- No primary Square Enix source on FFXIV's core loop (job system, gathering/crafting classes) was gathered in this pass.

## 2. Progression pacing: time-to-level, power curve, reward cadence, 1-40 benchmarks

### Takeaway
Classic MMO XP curves are steeply back-loaded: in WoW Classic levels 1-40 are only about 28% of the XP to 60, and early levels must come fast because first-day level gain was the single best predictor of whether Aion players stayed.

### Cited Findings
- WoW Classic cumulative XP: level 10 = 27,600; 20 = 167,200; 30 = 499,000; 40 = 1,154,400; 50 = 2,306,100; 60 = 4,084,700 — [Warcraft Tavern](https://warcrafttavern.com/wow-classic/guides/how-long-to-60)
- Derived from those figures (my arithmetic, assumes even XP per hour): 1-10 ≈ 0.7% of total XP, 10-20 ≈ 3.4%, 20-30 ≈ 8.1%, 30-40 ≈ 16%, 40-50 ≈ 28%, 50-60 ≈ 43.5%. At a 10-day (240 h) /played pace, 1-40 ≈ 68 h; 1-10 ≈ 1.6 h — [Warcraft Tavern data](https://warcrafttavern.com/wow-classic/guides/how-long-to-60)
- WoW Classic 1-60 /played: estimates range roughly 120-240+ hours; Icy Veins calls 10-14 days /played normal for a first-timer; fast runs around 4-5 days — [Icy Veins](https://www.icy-veins.com/wow-classic/leveling-guide); [Warcraft Tavern news](https://www.warcrafttavern.com/news/how-long-does-it-take-to-get-to-level-60-in-wow-classic-an-objective-look/) (some sources in this space sell boosting; numbers vary)
- Aion: gaining fewer than seven levels on the first day (about three hours of play) "means a very high chance to churn out"; the first 10 levels (about 10 hours) captured over half of early churners — [Game Developer, Predicting Churn](https://www.gamedeveloper.com/design/predicting-churn-data-mining-your-game)
- FFXIV in patch 5.3 (Aug 2020) compacted A Realm Reborn's main scenario, lowered quest requirements and adjusted XP to help newcomers get through and catch up; the early ARR quests were seen as less engaging than later content — [PCGamesN](https://www.pcgamesn.com/final-fantasy-xiv-a-realm-reborn/ff14-patch-53-quests); [PC Gamer](https://www.pcgamer.com/uk/final-fantasy-14s-main-story-is-getting-streamlined-in-its-summer-update)
- Curve shape guidance: a "modified power curve" — early levels fast, mid moderate, late long but not endless; a flat curve feels wrong because late levels feel as quick as early ones — [Abratabia, player progression](https://abratabia.com/game-economy/player-progression.php) (practitioner site)
- Levelling balances how fast power grows against content difficulty so players are neither ground down nor trivialised — [bugnet.io XP curve guide](https://bugnet.io/blog/how-to-design-an-rpgs-leveling-and-xp-curve)
- Power spikes paired with tension moments create pace (example: Hearthstone's turn-7 Flamestrike as a "step" in the power curve) — [Game Developer, How to create pace in multiplayer games](https://www.gamedeveloper.com/design/how-to-create-pace-in-multiplayer-games)
- XP growth multipliers of roughly 1.16-1.25x per level for mid-game pacing, 1.26-1.40x for steeper ARPG/MMO curves, as tuning starting points — [West Games XP calculator](https://west-games.com/exponential-xp-curve-calculator/) (weak source)
- Practitioner checklists suggest layered reward timescales (per action, per session, weekly, seasonal) and chapter difficulty that starts slightly below player power and ends in a boss 10-20% above — [openskillindex game-balancing](https://openskillindex.com/skills/absolutelyskilled-absolutelyskilled-game-balancing) (practitioner checklist, not authoritative)
- WoW collection quests use a rising drop chance (about 16%, 32%, 48%... to 100%) per kill to remove bad-luck streaks — [Game Developer, GDC 2009 Kaplan](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)

### Inferences
- A WoW-like 1-40 is a 50-70 hour single-player arc; that is far too much hand-built content for one developer. A solo 1-40 should target something closer to a 15-30 hour arc (an assumption, not a benchmark found), i.e. flatten the curve relative to WoW Classic.
- The Aion data argues for front-loading levels: the first session (about 3 hours) should deliver a large number of levels (roughly 5-8) and at least one new ability or tool unlock.
- Bad-luck protection (the rising drop chance) is cheap to implement and directly removes a known frustration.
- Reward cadence can be layered: something every fight (XP, loot), every 10-20 minutes (quest turn-in, level), every session (new ability, gear tier, homestead upgrade), every 5-10 levels (new zone/biome, boss).

### Gaps
- No primary time-to-level data for FFXIV 1-50 or RuneScape skill curves was collected.
- No authoritative, sourced reward-cadence benchmark (e.g. "a reward every N minutes") was found; the cadence figures above are inference.
- No source compared WoW retail's much faster modern levelling with Classic in hard numbers.

## 3. Quest design: avoiding "kill 10 rats", variety, hubs vs breadcrumbs, story delivery, WoW Classic vs retail, FFXIV MSQ

### Takeaway
Blizzard's own post-mortems say the failures are flow, travel, text and trust, not the kill/collect verbs themselves; Cataclysm's story-driven fix went too far into linearity, and FFXIV later cut padding from its long main story to keep newcomers going.

### Cited Findings
- Kaplan (GDC 2009) WoW quest mistakes: quest text capped at 511 characters and he wanted it lower ("stop writing books players won't read"); stacked quest givers with many quests should be simplified; the "Christmas tree" minimap effect at hubs lets players do quests in any order with no context, removing designer control (choice is fine if handled smartly) — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes); [The Register](https://www.theregister.com/2009/03/27/gdc09_jeffrey_kaplan_session)
- Kaplan: the mystery should never be in the action the player must perform — quests should end in a concrete task (kill a named enemy, get an item), otherwise players look up answers in chat or guides — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Kaplan: broken chains or unkillable targets erode trust; gimmick quests must be polished and fit the core game or they are "more fun for the designer than for the player" — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Kaplan: one chain ran four kill quests then four collection quests — bad flow; collection quests suffer from uneven creature density, too many of one item, too wide a variety, inventory cost, and lack of story payoff — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Kaplan took responsibility for "the worst quest in WoW", Green Hills of Stranglethorn (collect pages) — [The Register](https://www.theregister.com/2009/03/27/gdc09_jeffrey_kaplan_session); [Shacknews](https://www.shacknews.com/article/57889/lead-blizzard-dev-outlines-9)
- Kaplan: early quests sent players too far, which led to "breadcrumbing" quests that lead players to the next area — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Kaplan: designers must play their own game — "playtesting starts the minute somebody implements something" — [Game Developer](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Cataclysm (2010) remade all 46 old-world zones to new quest standards; lead quest designer Dave Kosak later said the zones "ended up being way too linear" — [Engadget, Cataclysm critical examination](https://www.engadget.com/2011-10-28-the-cataclysm-a-critical-examination.html); [Wikipedia](https://en.wikipedia.org/wiki/World_of_Warcraft:_Cataclysm)
- Tom Chilton (GDC 2011): original quest design lacked a top-down approach, bouncing players around the world; zones were revamped in priority order — [Engadget GDC 2011 Chilton](https://www.engadget.com/2011-03-02-gdc-2011-tom-chilton-discusses-cataclysm-design-talent-and-zon.html)
- Phasing began as a bug fix for a Blade's Edge quest; reviewers said Cataclysm over-relied on it (Mount Hyjal felt artificial) — [Gamebanshee interview](https://www.gamebanshee.com/kk3y3); [GameRevolution review](https://www.gamerevolution.com/review/49693-world-of-warcraft-cataclysm-review)
- Counter-view: Massively OP argued the all-or-nothing revamp was misguided and middle roads are better — [Massively OP](https://massivelyop.com/?p=29127)
- FFXIV: Heavensward's story was called slow-paced early with great moments; sidequests "aren't nearly as good as the main story questline"; critics noted narrow, "uncomfortably focused" field design — [GameRevolution review-in-progress](https://www.gamerevolution.com/originals/11258-ffxiv-heavensward-review-in-progress-day-5); [Massively OP, Heavensward complaints](https://massivelyop.com/2016/06/23/perfect-ten-complaints-about-final-fantasy-xivs-heavensward-one-year-later/)
- FFXIV 5.3 trimmed extra steps from quests (scenario writer Natsuko Ishikawa: paring back extra steps, especially in post-ARR questlines) and lowered requirements — [PC Gamer](https://www.pcgamer.com/uk/final-fantasy-14s-main-story-is-getting-streamlined-in-its-summer-update); [PCGamesN](https://www.pcgamesn.com/final-fantasy-xiv-a-realm-reborn/ff14-patch-53-quests)

### Inferences
- "Kill 10 rats" is not the enemy; bad flow is. Mix verbs within a chain (kill, gather, escort/deliver, use-item, discover a place, talk), keep collection counts small, place targets densely near each other, and give every chore a one-line story reason.
- Use a hybrid hub model: a small hub (3-5 quests at once, not a "Christmas tree"), then one breadcrumb quest leading to the next hub. This sits between Classic's scattered hubs and Cataclysm's over-linear chains.
- Keep quest text short (WoW's 511-character cap is a usable budget) and deliver story through places, events and a few strong set-pieces rather than walls of dialogue — FFXIV shows padding steps are what players and the developer themselves later cut.
- For a solo developer, a reusable quest template system (verb + target + count + place + reward + one line of text) is how to make volume affordable; WoW needed thousands of quests, so a solo 1-40 must lean on repeatable systems (gathering, homestead, bounties) to fill time between hand-made chains.

### Gaps
- No Blizzard source with hard data comparing Classic and retail quest completion or retention was found.
- No primary Square Enix design talk on MSQ structure was found; FFXIV findings are press and reviews.

## 4. Onboarding and the first hour: teaching without tutorials, the first 10 minutes

### Takeaway
The best-documented advice is to limit the interaction space at first, teach each mechanic at the moment it is needed through play rather than text, and remove early friction; MMO data shows the first session is where most players are won or lost.

### Cited Findings
- George Fan (Plants vs. Zombies, GDC 2012, as recalled by a writer): limiting the interaction space lets the player learn rules by observation without any text — [UX Collective, Lessons in onboarding from PvZ](https://uxdesign.cc/lessons-in-onboarding-from-plants-vs-zombies-d936d58c10c)
- Teach mechanics when they become relevant (visual cues, interactive prompts, guided first actions); progressive disclosure hides complexity until the player is ready — [Wayline, Tutorial UX for indie games](https://www.wayline.io/blog/tutorial-ux-indie-game-onboarding)
- Text tutorials do not work well; "knowledge must be kinesthetic, not theoretical" — [GDevelop blog](https://gdevelop.io/blog/improve-game-tutorials)
- Introducing five systems in the first two minutes is overwhelming, not teaching — [Wayline retrospective](https://www.wayline.io/blog/tutorials-onboarding-ux-retrospective) (practitioner opinion)
- Timing targets vary by source: one suggests teaching the primary loop in 60-90 seconds; another says no game should need more than 30 minutes before the player "gets started" — [Kompassify guide](https://kompassify.com/blog/video-game-onboarding-guide); [Game Wisdom, onboarding](https://game-wisdom.com/critical/onboarding) (opinions, not benchmarks)
- Aion: early exits often traced to specific friction points such as failing to learn how to teleport, the first mob encountered, and finding the Missions tab (author's playtest hypotheses, not data-proven) — [Game Developer, Predicting Churn](https://www.gamedeveloper.com/design/predicting-churn-data-mining-your-game)
- WoW: Blizzard invested in UI support — a robust quest log, "!" quest givers, instant progress feedback — because players kept re-opening the log to confirm progress — [Game Developer, GDC 2009 Kaplan](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- FFXIV trimmed ARR's early quests specifically to make the start less of a barrier for newcomers — [PCGamesN](https://www.pcgamesn.com/final-fantasy-xiv/story-skip)

### Inferences
- First 10 minutes: one place, one verb (move, then attack or gather), one immediate reward, one visible goal. Add the second system (e.g. crafting at the homestead) only after the first is used successfully.
- Clear UI feedback (quest marker, progress toast on every objective tick) is part of onboarding, not polish — Blizzard found its absence confused players.
- The first hour should hit several level-ups and one "this world is bigger" reveal (leaving the homestead for the forest) to cover the Aion first-session risk.
- Each friction point found in playtest (can't find X, doesn't know Y) should be logged and fixed early; Aion suggests such small failures cause quits.

### Gaps
- No primary GDC recording or slides on MMO onboarding were retrieved; PvZ is from a secondhand recollection.
- No hard data on first-10-minute retention for PC RPGs was found.

## 5. Retention: what brings players back, what kills engagement

### Takeaway
Research on MMO logs shows achievement (levels, items, kills) drives retention early and social ties drive it at the level cap; what kills engagement is early friction, slow first-session progress, mastered repetition, broken trust, and grind that walls off casual players.

### Cited Findings
- Koster: "over the long haul, there's only one thing that makes online games successful... retention", though getting players in the door matters too — [raphkoster.com](https://raphkoster.com/gaming/futuredev.shtml) (attribution via search summary)
- Study of 51,104 players: achievement features matter from the initial to advanced phases; social features become the strongest predictor of longevity once players reach the level cap; players tend to play alone early and become social later — [arXiv 1702.08005, Achievement and Friends](https://arxiv.org/pdf/1702.08005)
- EverQuest II: players with higher achievement (levels, award items, kills) and players with more teammates or in a guild are less likely to quit — [TU Wien, Why Players Leave EQ2](https://ec.tuwien.ac.at/node/9346)
- Aion: first-day level gain was the strongest churn signal; over 60 other metrics (race, class, deaths) were not decisive on their own — [Game Developer, Predicting Churn](https://www.gamedeveloper.com/design/predicting-churn-data-mining-your-game)
- Churn modelling has also been done on WoW data — [arXiv 2006.15735, Predicting Customer Churn in WoW](https://arxiv.org/pdf/2006.15735) (not read in full)
- Koster's pattern view: once a pattern is mastered and repetition gives nothing new, fun stops — [Zen of Design](https://zenofdesign.com/pattern-breaking-metapatterns-and-a-theory-of-fun)
- Broken quests erode player trust in designers — [Game Developer, GDC 2009 Kaplan](https://www.gamedeveloper.com/game-platforms/gdc-learning-from-i-world-of-warcraft-i-s-quest-design-mistakes)
- Albion's mid-to-late grind and hardcore nature were flagged as a barrier for casual players — [GamePressure quoting Wccftech](https://www.gamepressure.com/games/movie.asp?GRU=13795)
- OSRS: not invalidating old effort and new content (on top of nostalgia) keep players; players report "relaxation" as a key feeling — [Eurogamer via scour.ing](https://scour.ing/@hugonoss/p/https://www.eurogamer.net/old-school-runescape-interview-why-people-still-playing-25-years-later); [Mein-MMO](https://mein-mmo.de/en/faszination-old-school-runescape,277090)
- A secondhand citation of a 2007 study says about 70% of new EVE Online players quit within about a year — [search summary of retention sources](https://www.gamedeveloper.com/design/predicting-churn-data-mining-your-game) (secondhand; original not verified)

### Inferences
- For a single-player-first MMO-like, "social" retention can be partly substituted by NPC relationships, a homestead that grows, and a living-world feel (Stardew's villager schedules), but this is untested inference — the cited studies are on real multiplayer social ties.
- Achievement signals (levels, visible gear, titles, a collection log) are the main levers in levels 1-40, which matches the "achievement matters early" finding.
- To counter pattern mastery, each 5-10 level band should add a new twist to the core verb (new enemy behaviour, new gathering tool, new biome hazard) rather than only bigger numbers.
- Leave players a reason to return next session: an unfinished homestead upgrade, a crafting timer, a story cliffhanger, a next-zone tease.

### Gaps
- No direct study ranks causes of quitting in levels 1-10 of an MMO.
- No sourced evidence was found on retention in single-player-first "MMO-like" games specifically.
- Damion Schubert's and Raph Koster's own long-form retention essays were not read in full; quotes come via search summaries.
