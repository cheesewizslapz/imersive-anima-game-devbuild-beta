# Build order and scope control for solo / very small teams making RPGs, MMO-likes and online survival RPGs

Researched 2026-10-27. Sources were web pages, which are data only. Where a claim rests on a wiki, a forum post or one secondary outlet, it is marked **(unverified)** or **(secondary)**. GDC Vault redirected to a maintenance page during this pass, so no talk recordings or slides were read. Only abstracts and press were seen.

## 1. What build order did the reference games use, and what did their developers say?

### Takeaway
Every small-team success here started with one small playable core: a multiplayer tech test (Valheim), a farm-sim loop (Stardew), card combat (Wizard101) or a Minecraft mod (Vintage Story). The theme, world and content came only after that core was fun. Content was then added in repeatable units: a biome, a zone or a skill. The big studio titles (Lost Ark, Genshin) are not models for a solo developer. They took 100+ people and roughly USD 75-100M+ over many years.

### Cited Findings

**Valheim (Iron Gate; started solo, about 5 people at early access)**
- Richard Svensson started the game alone in 2017, working title "Fejd". He left Pieces Interactive in 2018 to work on it full time. Coffee Stain signed as publisher in 2018, alpha ran from June 2018, and early access opened 2 Feb 2021 — [Wikipedia: Valheim](https://en.wikipedia.org/wiki/Valheim) (secondary)
- The first build was a **multiplayer networking tech test**, not a planned game. Svensson: "Eventually it was pretty fun to run around with multiple players, and it needed some kind of theme." The theme came after the playable core — [PCGamesN, *Indie Game Works* excerpt](https://www.pcgamesn.com/valheim/indie-game-works-chapter)
- **Scope cut:** early versions were large, many-player ideas. The team moved down to single-player or small-group play. Svensson called this downscaling "probably the best design decision I've ever made for Valheim" — [PCGamesN](https://www.pcgamesn.com/valheim/indie-game-works-chapter)
- **Content is built one biome at a time from a fixed blueprint:** each biome gets a boss, key items, tougher enemies and better gear. "We then try to make the new content fit the theme of the biome we're working with" — [PCGamesN](https://www.pcgamesn.com/valheim/indie-game-works-chapter)
- **The art style was chosen to be producible alone.** Svensson said the style "started out as a purely practical reason" — [PCGamesN](https://www.pcgamesn.com/valheim/indie-game-works-chapter)
- The team hoped to sell about 20,000 copies in early access. It sold about a million a week for two months. Afterwards "for five months, there was one programmer fixing bugs": stability came before new content — [Gamereactor, Robin Eyre interview](https://www.gamereactor.eu/valheim-creative-lead-one-programmer-fixed-bugs-for-five-months-1590783/)
- Early access lasted about five years. Updates were Hearth & Home (Sep 2021), Mistlands (Dec 2022) and others, with 1.0 announced for 2026. The team was about 8 people by 1.0 — [GamesBeat 1.0 interview](https://gamesbeat.com/valheim-finally-hits-1-0-after-five-years-in-early-access-interview/); [Wikipedia](https://en.wikipedia.org/wiki/Valheim)
- GDC 2024 Independent Games Summit talk by Jonathan Smårs (lead engineer/designer), "Valheim: Vikings, Roadmaps & Buying a Horse During Early Access". It is a patch-by-patch account of development and of managing player expectations through a long early access. Only the abstract was read; the recording is members-only — [GDC schedule](https://schedule.gdconf.com/session/independent-games-summit-valheim-vikings-roadmaps-buying-a-horse-during-early-access/901757)

**Stardew Valley (Eric Barone, solo)**
- Barone's own words: the "bones" of the game "were pretty much there way back in 2012". The next roughly four years were "polishing". He called it "kind of like a big practice project" — [ConcernedApe, "Stardew Valley 1-year Anniversary", 26 Feb 2017](https://www.stardewvalley.net/?p=1095)
- During those years he redid nearly all the art several times, rewrote most of the soundtrack, went through "6 or 7 iterations" of portraits, enlarged the map, added JojaMart and the Community Center, and changed the crafting system and the mines — [same post](https://www.stardewvalley.net/?p=1095)
- **A cut feature:** a procedurally generated mine with destructible terrain and raft-crossable lakes worked technically but "just wasn't fun", so he dropped it — [same post](https://www.stardewvalley.net/?p=1095)
- Development took about 4.5 years to 1.0, and Barone spent it "in my own little bubble, working alone" — [same post](https://www.stardewvalley.net/?p=1095); [10-year retrospective coverage](https://www.cockatoo.com/content/stardew-valley-10-year-anniversary-video-retrospective-new-spouse-reveal) (secondary)
- He later said he had no proper backups, and a hardware failure nearly wiped out the game — [player.one](https://www.player.one/stardew-valley-was-nearly-canceled-after-eric-barones-hard-drive-failure-almost-erased-game-163612) (secondary; cites PC Gamer)

**RuneScape / Old School RuneScape (Gower brothers; Jagex)**
- DeviousMUD (1998-99) was Andrew Gower's isometric Java prototype. He wrote it once, rewrote it in 1999, ran a public beta for about a week, then withdrew it. A further rewrite with his brothers started in Oct 1999 and became the RuneScape beta on 4 Jan 2001 — [RuneScape Wiki: DeviousMUD](https://runescape.wiki/w/DeviousMUD); [RS Classic Wiki](https://classic.runescape.wiki/w/DeviousMUD) (user-edited; sources disagree on whether Paul and Ian Gower were involved from 1998)
- In short, the founders threw away **two whole prototypes** before the version that shipped. Each rewrite kept the core (a tile-based online RPG with skills) and changed the technology.
- **Old School RuneScape (2013)** relaunched from an August 2007 backup after a player vote. A former developer's account says the launch team was "maybe 3 or 4 people" and later grew to about 10 — [source thread](https://yall.theatl.social/post/12153674) **(unverified; forum account)**. Jagex's Mod MMG reported almost 450,000 votes; the former developer recalls a target of about 250,000 that was "just shy" — [Jagex news](https://secure.runescape.com/m=news/a-christmas-message-from-mod-mmg). The figures conflict.
- **Brighter Shores**, Gower's new MMO, began in 2016 on Fen Research's own Fenforge engine. It entered Steam early access in Nov 2024 with player trading, leaderboards, more side quests and PvP still listed as missing — [Wikipedia: Brighter Shores](https://en.wikipedia.org/wiki/Brighter_Shores); [RPG Site](https://rpgsite.net/news/16425-free-to-play-mmorpg-brighter-shores-launches-in-early-access-on-november-6); [Sportskeeda on PvP](https://sportskeeda.com/mmo/brighter-shores-pvp-multiplayer). Even a veteran MMO founder shipped the core loop first and left social systems for later.

**Project Gorgon (Elder Game, 2 people for most of development)**
- Eric Heimburg and Sandra Powers "prototyped a bunch of engines over the years… before finally deciding to 'go for it'". They worked 20-hour weeks from 2011, and Heimburg went full-time in early 2013 — MassivelyOP 2015 interview, quoted in [search excerpts of MassivelyOP](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/) (the page returned 403; text seen only in search snippets)
- **Deliberate engine limits:** the game is zone-based, not seamless ("like in EverQuest 2"), with "very limited instancing support". "We accepted these limitations with eyes wide open because it let us make certain other parts of our engine so much better" — same interview (snippet)
- Two Kickstarters failed (2012 and early 2015); a later 2015 Kickstarter succeeded. Beta began 22 Mar 2018. By 2023 income had "slowly dwindled… owing in part to the lack of new game content" and the team was out of money — [MassivelyOP](https://massivelyop.com/2023/11/12/mmo-week-in-review-how-to-help-project-gorgon-and-its-devs/); [Gamers Unchained](https://gamersunchained.com/news/when-project-gorgon-ran-out-of-money-players-rallied-to-raise-funds)
- Heimburg did not expect the team to grow "beyond eight or ten people max": the game "needs a small team and a lot of communication" — [MassivelyOP](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/) (snippet)
- Co-developer Sandra Powers died in January 2025 — [MassivelyOP obituary](https://massivelyop.com/2025/01/28/obituary-project-gorgon-developer-sandra-powers-has-passed-away/). This is the bus-factor risk of a two-person MMO.

**Vintage Story (Anego Studios; Tyron Madlener plus a small team)**
- It began as Vintagecraft, a Minecraft mod. After about a year on the mod, Madlener went standalone. Anego Studios was founded in Feb 2016 — [Wikipedia: Vintage Story](https://en.wikipedia.org/wiki/Vintage_Story); [VS wiki: Devs](https://wiki.vintagestory.at/index.php/Devs)
- The **first release, a month in, was "a very barebones, creative mode only voxel game"**. The public release followed on 27 Sep 2016, and survival systems were layered on afterwards. The core idea was proven in someone else's engine (Minecraft) before he wrote his own — [Wikipedia](https://en.wikipedia.org/wiki/Vintage_Story)
- Most of the programming was done by Madlener — [Wikipedia](https://en.wikipedia.org/wiki/Vintage_Story)

**Veloren (open-source Rust voxel RPG, volunteers)**
- It went through an **engine rewrite** around early 2019 and had about 100 contributors by 2020 — [GamingOnLinux interview 2020](https://www.gamingonlinux.com/2020/06/interviewed-veloren-an-upcoming-foss-multiplayer-voxel-rpg/page=1/)
- It is still described as "early stage… but playable" after years of work. A formal roadmap was drafted only around 2024 — [Veloren book](https://book.veloren.net/introduction/what-is-veloren.html); [GamingOnLinux 2024](https://www.gamingonlinux.com/2024/02/lots-of-exciting-updates-coming-to-the-free-open-source-rpg-veloren/page=1/). This is a warning sign: a volunteer project working without a scope document drifts for years.

**Wizard101 (KingsIsle; studio-sized)**
- One of the first things built was **a 2D prototype of the card combat**, "all 2D but it had all the cards and sound effects". Free-for-all PvP was prototyped ("a blast") but **left out of launch**, with an arena tournament system deferred to after release. The game "encourages grouping but doesn't require it" — [Massively/Engadget 2008 interview](https://www.engadget.com/2008-06-30-massively-interview-kingsisle-on-wizard101.html)
- Development took about three years from founding in 2005. The core staff came from the Shadowbane MMO team — [Engadget](https://www.engadget.com/2008-06-30-massively-interview-kingsisle-on-wizard101.html); [Game Developer Q&A](https://www.gamedeveloper.com/game-platforms/q-a-kingsisle-s-coleman-on-turning-tween-with-i-wizard101-i-)

**Albion Online (Sandbox Interactive; mid-size studio)**
- Development began in 2012 and the game launched in 2017. The team **strictly separated simulation (server game logic) from visualization (client)** from early on, for fairness across platforms and battles with hundreds of players. They finished mobile optimization before starting console work, and later split one global server into regional servers — [Unity case study](https://unity.com/cn/blog/albion-online-cross-platform-pvp-mmo-architecture) (only the Chinese, Spanish and French versions were seen in search; the English summary on gamedev.net could not be fetched)

**Lost Ark and Genshin Impact (large studios: context only)**
- Lost Ark took KRW 100 billion over 7 years. More than 150 staff had worked on it by 2014, three years in — [Smilegate newsroom](https://newsroom.smilegate.com/eng/Smilegate_Game_Development); [Korea Times 2014](https://www.koreatimes.co.kr/amp/business/companies/20141113/smilegate-vows-to-revitalize-online-game-sector)
- Genshin: by early 2021, 700 of miHoYo's 2,400 staff worked on the game — [Bloomberg](https://www.bloomberg.com/news/articles/2021-02-23/hit-game-genshin-impact-helps-chinese-studio-double-its-sales). The claim that it started in Jan 2017 with 120 people comes from one secondary article — [Cyprus Mail](https://cyprus-mail.com/2023/07/06/when-did-genshin-impact-come-out) **(unverified)**
- Genshin's technical director: the team kept two custom render pipelines (PC/console and mobile), "PBR-based stylized" lighting that is not fully energy-conserving and is tuned per material for art needs, and **a principle of avoiding excessive features and choosing practical, mature technologies** — [Unity Japan slides, Zhenzhong Yi](https://docswell.com/s/UnityJapan/KWRPQ5-210617-unity-dojo20211mihoyozhenzhongyi)
- GDC 2021: Haoyu Cai, "Genshin Impact: Crafting an Anime Style Open World", covering origins, anime style, character and stage design, and pipeline. Only the abstract was seen — [GDC news](https://www.gdconf.com/news/learn-about-making-genshin-impacts-open-world-gdc-2021)

### Inferences
- The common small-team order is: **(1) a playable core and tech test → (2) pick a theme and an art style that one person can produce → (3) a repeatable content unit (biome, zone, skill) with a fixed blueprint → (4) ship early (early access or beta) → (5) stability before new content after launch → (6) social and late-game systems last.**
- For Immersive Anima: Valheim's per-biome blueprint (boss + key items + tougher enemies + gear tier) maps directly onto building the 1-40 bands zone by zone.
- Rewrites and thrown-away prototypes (DeviousMUD twice, Gorgon's engine prototypes, Veloren's engine rewrite, Stardew's art redone several times) are normal. They are cheap when the core design is kept and only the technology or art changes.
- The big-studio anime open world (Genshin) sets the art bar, but its staffing is about 100x a solo developer's. The one lesson that transfers is the "practical, mature tech, no excessive features" rule.

### Gaps
- No transcripts were found for the Valheim GDC 2024 talk, the Genshin GDC 2021 talk or the Wizard101 docuseries. GDC Vault was in maintenance.
- No Albion Online GDC talk was found. The claim that it had one is unconfirmed.
- No primary statement was found on OSRS launch team size; only a forum account.
- No primary source was found on Lost Ark's build order (greybox versus content sequencing).
- The full 2015 Project Gorgon interview text could not be fetched (403); quotes come from search snippets.

## 2. What does "vertical slice" mean for an RPG, and when should world layout come before content?

### Takeaway
A vertical slice is a small, fully playable chunk at final quality, cutting through every system: movement, combat, a quest, UI, art and audio. Its opposite, the horizontal slice, makes the whole game roughly playable with greybox areas. A content-heavy RPG with a level 1-40 curve needs both: a vertical slice to prove quality and the pipeline, and a horizontal greybox of the whole route to prove pacing before mass content.

### Cited Findings
- Definition: "a fully-playable portion of a game that shows its developer's intended player experience". It uses **final quality assets**, which separates it from a prototype or MVP. It is traditionally done in pre-production — [Xsolla, "Funding 101: The Impact Of The Vertical Slice"](https://blog.webflow.xsolla.com/blog/funding-101-the-impact-of-the-vertical-slice)
- **The horizontal slice is "a complete orthogonal idea"**: all areas roughly playable but unfinished, "some sections may still be grayboxes" — [Game World Observer](https://gameworldobserver.com/?p=21895)
- Double Fine (Psychonauts 2) built a **"First Playable"** before the vertical slice: "an area of the game that we've built to test our new pipelines and workflows across all departments… our first big attempt to create a fully arted up, fully playable chunk of gameplay" — [Gematsu, Psychonauts 2 First Playable](https://gematsu.com/2017/10/psychonauts-2-first-playable-milestone-gameplay)
- One developer's slice scope: "the core game loop, meta progression systems, visual and audio styles" — [mipmap substack, Red Wastes](https://mipmap.substack.com/p/red-wastes-starting-development)
- The value of vertical slices "is somewhat debated", and they "require large amounts of content" early — [Game World Observer](https://gameworldobserver.com/?p=21895)
- Valheim's practice amounts to a horizontal-first approach: the procedural world gives the whole layout cheaply, and each biome is then filled to a fixed template — [PCGamesN](https://www.pcgamesn.com/valheim/indie-game-works-chapter)
- Stardew was the reverse: the whole skeleton existed in 2012 and the following years enlarged the map and added content and systems on top — [ConcernedApe 2017](https://www.stardewvalley.net/?p=1095)

### Inferences
- A practical order for an MMO-like RPG:
  1. **Feel prototype**: one character, camera, movement, one weapon and one enemy, in greybox.
  2. **First playable / pipeline test**: one small arted area, testing Blender → Godot, animation, UI and save. This is the Double Fine "First Playable".
  3. **Vertical slice**: about 15-30 minutes, levels 1-5 or the homestead plus forest, at target quality with quest, loot, gathering, sound and HUD.
  4. **Horizontal greybox of the whole 1-40 route**: every zone blocked out with travel times, level bands, boss spots and quest hubs as labelled stand-ins. Walk it end to end before mass content.
  5. **Content production** zone by zone from a fixed per-zone blueprint (the Valheim model).
  6. **Polish passes** across the whole route.
- World layout should come before mass content when the game has a level curve and travel. Pacing (time per level band, distance between hubs, gear tiers) can only be checked across the whole route, and fixing layout after content is built means redoing that content. Layout should come after the vertical slice, because the slice sets the real scale: run speed, camera distance and the cost to dress one area.
- This matches AGENTS.md rule 7, "rough first (labelled stand-ins), in playable stages".

### Gaps
- No primary GDC or postmortem source from an RPG studio was found that explicitly orders "greybox the whole world before content". The steps above are inferred from the practices cited. A targeted search of level-design talks (for example Bethesda's modular kits or the WoW zone blockout talks) would strengthen this.

## 3. Which solo or indie MMO attempts failed, and why?

### Takeaway
Small-team MMOs fail mainly from **funding running out before content can keep pace**, **overpromised scope**, and the **content treadmill**: players finish content faster than a small team can make it. Networking difficulty is mentioned less often in public postmortems than money and content.

### Cited Findings
- **Chronicles of Elyria** (Soulbound Studios) raised about USD 8M in crowdfunding. Development halted after about four years when funds ran out and all staff were laid off. This was March 2020 by my dating: a 2016 Kickstarter plus four years, and a lawsuit dismissed in 2022. A search summary said "March 2025", and mein-mmo mentions a halt "in 2025", so there may have been a second halt. **The date conflicts between sources.** It was followed by a backer lawsuit (dismissed in 2022) and continued solo "backend" work. In Oct 2026 Jeromy Walsh dissolved the studio — [GameSpace](https://gamespace.com/all-articles/news/chronicles-of-elyria-ends-development-after-4-years-8m-in-crowdfunding/); [Wikipedia](https://en.wikipedia.org/wiki/Chronicles_of_Elyria); [MassivelyOP](https://massivelyop.com/?p=613765). Lesson: a highly systemic, overpromised design (aging, dynasties, a living economy) plus crowdfunding money that ran out before any playable core.
- **Project Gorgon** survived, but income "dwindled… owing in part to the lack of new game content". That is the content treadmill hitting a two-person team, together with medical costs — [Gamers Unchained](https://gamersunchained.com/news/when-project-gorgon-ran-out-of-money-players-rallied-to-raise-funds); [mein-mmo](https://mein-mmo.de/en/a-popular-mmorpg-on-steam-has-sad-news-for-the-community,1221602)
- **Relic War** (solo, 5 years): the developer said the large scope made the game a maintenance burden for one person with a full-time job, and admitted taking on more than he could handle — [itch.io devlog, "5 years in retrospect"](https://violentcandlestudios.itch.io/relic-war/devlog/1127795/5-years-in-retrospect)
- **Thralnor** dropped MMO plans and went single-player, citing fierce competition "for a single developer". It also switched to a flat price with no microtransactions — [itch.io devlog, "A New Direction"](https://digipixelentertainment.itch.io/thralnor/devlog/711061/thralnor-a-new-direction)
- An ex-member of a failed MMO team cites lack of funds and feature creep — [Unity forum "MMO hell"](https://discussions.unity.com/t/mmo-hell/596971) (anecdotal)
- EverQuest Next, a large studio project, was cancelled after years of work on an over-ambitious design — [DEV Community](https://dev.to/dwightm/why-your-first-game-shouldnt-be-an-mmorpg-4d8k) (secondary opinion piece)
- Valheim's team expected 20,000 sales and got millions. Success alone forced five months of bug-fixing before any new content — [Gamereactor](https://www.gamereactor.eu/valheim-creative-lead-one-programmer-fixed-bugs-for-five-months-1590783/)
- Claims that "70% of indie devs blame scope", seen on Wayline and gtstu blogs, **could not be traced to a primary survey: treat as unverified** — [Wayline](https://www.wayline.io/blog/scope-creep-indie-games-avoiding-development-hell)

### Inferences
- An MMO's failure modes multiply: content cost (players consume faster than one person creates), ongoing server cost and operations, and community management. A single-player or co-op RPG has only the first.
- Systemic, emergent MMO promises (Elyria) fail harder than content-light, mechanically solid cores (Valheim, Gorgon's skill system).

### Gaps
- No detailed technical postmortem on networking failure in a solo MMO was found. Most public failure accounts are about money and scope.
- No reliable aggregate data was found on solo-MMO failure rates.

## 4. What scope rules do experienced solo devs recommend for MMO-likes?

### Takeaway
The evidence points to: **ship single-player or small co-op first, fake the MMO feel with simulated players, use zones rather than a seamless world, and build networking in from day one only if co-op is a real goal**. Retrofitting multiplayer is expensive. A server-authoritative split between simulation and visuals is what MMO-scale games (Albion) did early; solo hits (Valheim) used small-group, player-hosted play.

### Cited Findings
- **Downscale from many-player to small groups**: Valheim's "best design decision" — [PCGamesN](https://www.pcgamesn.com/valheim/indie-game-works-chapter)
- **The fake MMO works commercially:** Erenshor, a single-player "simulated MMO" built by one developer, uses AI "simplayers" with their own personalities. It sold nearly 10,000 copies in its first 24 hours of early access (14 Apr 2025) — [Game Developer press release](https://www.gamedeveloper.com/press-release/-simulated-mmorpg-erenshor-has-wildly-successful-launch-) (press release); [mein-mmo, citing PC Gamer](https://mein-mmo.de/solo-entwickler-mmo-mitspieler-doof-finden/). Raids were added later — [PC Gamer](https://www.pcgamer.com/games/mmo/raids-just-landed-in-solo-simulated-mmo-erenshor/)
- Erenshor's developer called it "a huge undertaking to rewrite a game into co-op" and was only "thinking out loud" about post-1.0 co-op — [inkl, summarising coverage](https://www.inkl.com/news/asked-about-adding-multiplayer-to-his-single-player-mmorpg-indie-dev-says-he-doesn-t-want-players-getting-co-op-fomo-the-solo-gamer-is-very-underrepresented) (secondary; page returned 403, text from snippet). Fans later added multiplayer themselves — [inkl headline](https://www.inkl.com/news/he-spent-years-making-the-single-player-mmo-he-dreamt-of-for-decades-it-blew-his-expectations-and-sales-goals-out-of-the-water-and-of-course-fans-added-multiplayer-to-it)
- MassivelyOP (Jul 2026) covers the Erenshor developer on retention problems, LLM use and the path to 1.0. Only the headline was seen — [MassivelyOP](https://massivelyop.com/2026/07/18/erenshors-solo-dev-discusses-retention-issues-the-use-of-llms-and-the-mmo-sims-path-to-1-0/)
- **Accept engine limits on purpose**: Gorgon chose zones and minimal instancing so the rest of its engine could be better — [MassivelyOP 2015](https://massivelyop.com/2015/08/07/heimburg-project-gorgon-is-the-most-ambitious-thing-ive-ever-attempted/) (snippet)
- **Separate simulation from visuals early** if you go online at scale (Albion) — [Unity case study](https://unity.com/cn/blog/albion-online-cross-platform-pvp-mmo-architecture)
- **Make grouping optional**: Wizard101 "encourages grouping but doesn't require it" and deferred free-for-all PvP — [Engadget 2008](https://www.engadget.com/2008-06-30-massively-interview-kingsisle-on-wizard101.html). A design essay argues for opt-in party play, solo instances with shared hubs, and dual-use levels to save cost — [Game Developer, Craig Ellsworth 2012](https://www.gamedeveloper.com/design/crafting-a-massively-single-player-online-experience)
- **Defer social features**: Brighter Shores launched early access without player trading or PvP — [Sportskeeda](https://sportskeeda.com/mmo/brighter-shores-pvp-multiplayer); [RPG Site](https://rpgsite.net/news/16425-free-to-play-mmorpg-brighter-shores-launches-in-early-access-on-november-6)
- **Choose art you can produce alone**: Valheim's style was chosen for practical reasons — [PCGamesN](https://www.pcgamesn.com/valheim/indie-game-works-chapter). Genshin's rule was "avoid excessive features; practical, mature tech" — [Unity Japan slides](https://docswell.com/s/UnityJapan/KWRPQ5-210617-unity-dojo20211mihoyozhenzhongyi)
- **Cut features that are not fun, even when they work**: Stardew's procedural mine — [ConcernedApe 2017](https://www.stardewvalley.net/?p=1095)
- **Keep backups.** Stardew nearly lost everything to a disk failure — [player.one](https://www.player.one/stardew-valley-was-nearly-canceled-after-eric-barones-hard-drive-failure-almost-erased-game-163612) (secondary)
- Forum advice to a solo developer wanting a RuneScape-like game: look at co-op survival (Don't Starve Together) or a Palworld-style shared hosted world instead — [Reddit snapshot](https://reddit.sentinel-team.org/posts/1pem6gq/snapshots/2025-12-05T06%3A10%3A43.544998Z) (anecdotal)

### Inferences
- A suggested scope ladder for Immersive Anima (solo developer plus AI agents, Godot 4, 1-40 first):
  1. **Single-player first**, with the game state split into "simulation" (stats, inventory, quests, combat resolution) and "presentation". This makes later co-op or a server possible without a rewrite, and costs little if done from the start.
  2. **Fake the MMO**: town hubs and zones populated by simulated adventurers (Erenshor-style), NPC parties and a world chat log. This gives the MMO feel without servers.
  3. **Zones, not a seamless world** (Gorgon, EQ2). This suits Godot scene streaming and the 8 GB VRAM target.
  4. **Optional small co-op later** (2-4 players, host-authoritative, Valheim-style) only after 1-40 is fun solo. Godot's high-level multiplayer API can support a listen server.
  5. **Server-authoritative MMO only if justified** by a trading economy, PvP or anti-cheat needs. That is a separate, funded project.
- Content-treadmill guard: a fixed per-zone blueprint (Valheim), reusable enemy and quest templates, and repeatable activities (gathering, crafting, bosses) rather than one-shot authored content.
- Any choice between these rungs that conflicts with canon (ch59 and the decision records) belongs in OPEN-QUESTIONS.md for Tyler. These are research recommendations, not decisions.

### Gaps
- No primary article by an experienced solo developer setting out a formal "single-player first, co-op later" rule set was found. The ladder above is synthesised from the cases cited.
- No Godot-specific evidence was found on retrofitting multiplayer onto a single-player RPG. The Godot multiplayer suggestion is untested here.
- Erenshor's later retention problems and its developer's use of LLMs were seen only as a headline, not read.
