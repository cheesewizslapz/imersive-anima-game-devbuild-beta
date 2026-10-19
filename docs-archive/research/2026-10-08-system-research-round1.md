# The System: how great games level you up (Research round 1, Oct 8, 2026)

*What this is:* research notes from 10 lanes, pulled together for The System, Anima's levelling and learning layer. Tyler levels up by really learning and building inside a 3D garage studio. **Nothing here is adopted.** Every recommendation is a PROPOSAL for Tyler to accept, change or turn down. Weak evidence is marked as weak. The report recommends no neon look and no copying of any game's names, wording, layouts or art.

---

## 1. Bottom line

1. Most of the starting ideas hold up. The 4+1 batch, the three-step help ladder, earned gear, no streaks and no money all match what the best games do and what motivation research found.
2. Three ideas need changing. Difficulty should follow his *recent results* and The System should say so out loud, not adjust silently. Big-milestone treats should be mostly project upgrades plus some surprises, not a fixed "level 20 = X" list. The companion's nudges must inform him, never pressure him.
3. The model to borrow is RuneScape's shape (many skill bars, one public curve, a fast start, a lasting trophy at mastery), plus Deep Rock Galactic's rule that nothing ever expires.
4. The biggest risk is not addiction. It is Tyler quietly making quests easier to get the XP. Who checks a quest is the most important open decision.
5. The art direction works with "same room, two lighting skins" and no neon. The cheapest proof is a grey-box room baked in both moods.

---

## 2. Top 15 things to borrow (ranked)

1. **PROPOSAL (Lane 10, Hooks):** every XP award comes with a "why it counted" line naming the skill shown. This turns points into feedback rather than pay (praise that informs raised motivation, d = +0.33) ([Deci, Koestner & Ryan 2001](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)).
2. **PROPOSAL (Lane 3, Seasons):** nothing ever expires. Unfinished quests go back to a pool and old tracks can be reopened, as in Deep Rock Galactic's promise that missed items "will not be lost" ([DRG Season 01 FAQ](https://www.deeprockgalactic.com/season01-faq)).
3. **PROPOSAL (Lane 1, XP curves):** one XP bar per real skill plus a "total level", on a curve whose formula is published so Tyler can predict "how far to go" (RuneScape) ([OSRS Wiki: Experience](https://oldschool.runescape.wiki/w/Experience)).
4. **PROPOSAL (Lane 1 and Lane 10):** help-ladder "earn-back". A walkthrough pays less now, and a later solo redo pays the missing XP, so asking for help is never a dead end ([Baker, CMU](https://www.cs.cmu.edu/~rsbaker/gaming.html)).
5. **PROPOSAL (Lane 6, Interface):** "the room holds the state, the card holds the moment". Quest board, gear wall and terminal are objects in the garage. Pop-up cards only announce a change, and they wait for a natural pause while he is working ([Iqbal & Bailey 2008](https://www.interruptions.net/literature/Iqbal-CHI08.pdf)).
6. **PROPOSAL (Lane 7, Companion):** a "speak or stay quiet" gate. A cheap rules layer decides when the companion talks (priority, cooldown, focus mode), and the AI only words the line. This is also the cost saver ([Valve dynamic dialogue](https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/)).
7. **PROPOSAL (Lane 2 and Lane 10):** "echo quests" that come back around 3 days, 2 weeks and 2 months later and ask him to rebuild something from memory. Spaced practice and self-testing are both rated "high utility" ([Dunlosky et al. 2013](https://scholars.duke.edu/publication/954654)).
8. **PROPOSAL (Lane 8, Level-up):** a ladder of celebration sizes (small / unlock / tier / mastery), with a lasting trophy object at mastery, the way RuneScape scales from a normal jingle up to the 99 moment ([OSRS Wiki: Skill mastery](https://oldschool.runescape.wiki/w/Skill_mastery)).
9. **PROPOSAL (Lane 2, Quests):** the stretch quest is optional, opens after the easy ones, pays clearly more, and failing it costs nothing (like Deep Rock Galactic's Elite run) ([DRG Wiki: Deep Dive](https://deeprockgalactic.wiki.gg/wiki/Deep_Dive)).
10. **PROPOSAL (Lane 2, Quests):** difficulty changes are visible and explained, aiming for roughly 85% success over a week. No hidden adjustment ([Hamlet paper](https://users.cs.northwestern.edu/~hunicke/pubs/Hamlet.pdf); [85% rule](https://news.arizona.edu/news/learning-optimized-when-we-fail-15-time)).
11. **PROPOSAL (Lane 4, Gear):** the workshop grows as he grows. The garage gains visible tools and stations as he levels, the way Valheim's workbench gains a level with each extension ([Shacknews](https://shacknews.com/article/123510/how-to-upgrade-the-workbench-valheim)).
12. **PROPOSAL (Lane 4, Gear):** the "sealed rack". A piece he builds sits on display, sealed, until he reaches its level, then unveils. No game found does exactly this, so it is original to Anima ([Warcraft Wiki: Transmogrification](https://warcraft.wiki.gg/wiki/Transmogrification) shows the nearest pattern, looks gated by level).
13. **PROPOSAL (Lane 7, Companion):** grounded memory only, with a "What I remember" page he can read, edit or delete. This counters AI characters inventing memories ([Park et al. 2023](https://arxiv.org/pdf/2304.03442)).
14. **PROPOSAL (Lane 5, Character card):** a help-ladder trend line per skill. A growing "solo" share is the signature stat of the card, and it shows real logged events only ([UESP Skyrim:Skills](https://en.uesp.net/wiki/Skyrim:Skills) for the learn-by-doing basis).
15. **PROPOSAL (Lane 9, Art):** "same bones, two skins". Day and night share one layout. Only light, palette, a switchable grime layer and a few night-only props change ([80.lv on Cyberpunk lighting](https://80.lv/articles/creating-lighting-and-environments-for-cyberpunk-2077/)).

---

## 3. Foundation check (starting ideas)

| Starting idea | Verdict | Reason (cited) |
|---|---|---|
| Difficulty follows level | **CHANGE** | Level is a slow number. Difficulty should follow his *recent success rate* (step up near 100% for a week, step down below about 70%), and The System should say why. Hidden **dynamic difficulty adjustment** (DDA: the game quietly changing how hard things are) "breaks belief" when noticed ([Hamlet](https://users.cs.northwestern.edu/~hunicke/pubs/Hamlet.pdf)). Player choice of difficulty with honest rewards works in Deep Rock Galactic ([Ludo guide](https://www.ludo.guide/guide/deep-rock-galactic/getting-started/hazard-levels-difficulty-scaling), third-party). The 70% and 85% thresholds are guesses. |
| Quest batches: mostly simple + one stretch (e.g. 4+1) | **KEEP, small change** | 4 is the daily batch size in both Genshin ([Genshin Wiki](https://genshin-impact.fandom.com/wiki/Commissions)) and WoW emissaries ([Blizzard Watch](https://blizzardwatch.com/2016/04/13/legion-world-quest-details/)). No developer explains *why* 4, so it is convention, not proof. Change: the "simple" quests should be self-testing (rebuild from memory), not re-reading, which is "low utility" ([Dunlosky](https://scholars.duke.edu/publication/954654)). Option: let batches last about 3 days instead of 1, as WoW did. |
| Three-step XP help ladder, help always earns | **KEEP, with earn-back** | Students who click through hints straight to the answer learn significantly less ([Baker](https://www.cs.cmu.edu/~rsbaker/gaming.html)), so the ladder is well founded. Add a solo redo that earns back the gap, and keep level-gate quests solo. The 100/60/30 split is a starting guess (Lane 1). |
| Hand-made backbone + adaptive picks | **KEEP** | RuneScape's achievement diaries (areas × 4 tiers, free order inside a tier) are the best-proven long backbone ([OSRS Wiki](https://oldschool.runescape.wiki/w/Achievement_Diary)). Destiny replaced loose tasks with a path that leads to a reward ([Kotaku](https://kotaku.com/destiny-2-final-shape-bounty-changes-1851470573)). Copy the *shape* at a smaller size (492 tasks is too many). |
| Starting profile = Tyler's self-rating + Claude's read, then measured by quest results | **OPEN (weak evidence)** | No lane studied this directly. Indirect support: a difficulty is only "desirable" if the learner has the background to succeed ([Bjork & Bjork 2011](https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/04/EBjork_RBjork_2011.pdf)), so a rough starting placement matters. Path of Exile starts each class at a different spot on one shared map ([Ludo guide](https://www.ludo.guide/guide/path-of-exile/characters-builds/the-passive-skill-tree)). Proposal: treat the merged profile as a first guess only and let about 2 weeks of quest results override it. |
| Companion is the soul (knows him, hints, light trash talk, keeps him posted) | **KEEP, change the nudges** | Pressuring praise flips negative (d = −0.44, against +0.66 when it informs) ([Deci et al.](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)). Companion apps that guilt-trip at goodbye drive up engagement but leave users angry or creeped out ([Harvard Gazette](https://news.harvard.edu/gazette/story/2025/09/i-exist-solely-for-you-remember/)). Trash talk should aim at situations or at the companion itself (Portal 2 softened constant cruelty) ([Prima Games](https://primagames.com/news/portal-2-lets-make-caddyshack-1352805)). No timed "come back" pings. |
| Pop-up card feel | **KEEP, with timing rules** | Notifications held until a natural pause lowered frustration ([Iqbal & Bailey](https://www.interruptions.net/literature/Iqbal-CHI08.pdf)). Cards stay at least 6 seconds and are never the only place important info lives ([Dialtone](https://dialtone.dialpad.com/components/toast.html)). Use one card system: Persona's custom screen per menu is "really annoying" to build ([Push Square](https://www.pushsquare.com/news/2024/10/making-metaphor-refantazio-personas-immaculate-menus-is-really-annoying-says-director)). |
| Rewards: gear he builds and unlocks at level, hub customization, builder rank | **KEEP, watch** | Gear that *shows* skill informs him. If gear becomes the reason to do quests, it turns into a reward paid on completion, which undermines motivation (d = −0.44) ([Deci et al.](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)). No randomness: random top gear breaks "earned by skill" ([Gamever](https://gamever.io/knowledge-base/rune-or-dragon-the-two-gear-tiers-arriving-with-dragonwilds-10)). |
| Treats and real project upgrades at big milestones | **CHANGE** | A "do X, get Y" tangible reward announced in advance is the most undermining kind (d = −0.36). Surprise rewards showed no harm (d = 0.01) ([Deci et al.](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf)). Proposal: mostly project upgrades that serve the learning, plus some unannounced ones. Lane 3 suggested choosing treats in advance as goals, which conflicts with this. Tyler decides. |
| No money payouts | **KEEP** | Same evidence as above. |
| Two garages: clean futuristic day, grimy futuristic night forge, no neon look, at most one neon sign | **KEEP** | Grime can come from materials and human clutter rather than glow ([80.lv Deus Ex](https://80.lv/articles/deus-ex-mankind-divided-building-prague-city-hub/); [D&AD](https://www.dandad.org/work/annual-2021/behind-the-work/inside-the-visual-effects-that-created-a-dystopian-near-future-london)). One layout in both moods keeps it recognisable. Much of the art evidence is weak (see Lane 9). |
| Already decided: no streaks, no guilt | **KEEP** | After a *broken* streak is shown, people do the behaviour less, especially when they blame themselves ([Silverman & Barasch 2023](https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb/full)). Note: the Lane 1 and Lane 5 notes still mentioned streaks. That was dropped from this report because it conflicts with the decision. |
| Already decided: XP only for checked work | **KEEP; who checks is OPEN** | XP tied to proof is informational. "Gaming the system" predicts less learning ([Baker](https://www.cs.cmu.edu/~rsbaker/gaming.html)). |
| Already decided: game-playing XP capped weekly | **KEEP** | Stops grinding from becoming a path to levels. **Grinding** means repeating something for a long time just to fill a bar ([Zagal et al. 2013](https://gup.ub.gu.se/file/101018)). |
| Already decided: original only | **KEEP** | Every lane borrowed patterns only. |

---

## 4. Per lane

### Lane 1: XP curves
**XP** (experience points) are points that fill a bar. A **curve** is the rule for how much each next level costs.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Old School RuneScape | Separate 1-99 bars per skill. Levels 1-50 are under 1% of the XP to 99, and level 92 is halfway | Skill bars + total level, a public formula, a celebrated halfway mark, a useful mastery trophy | Pure repetition as the XP source. The top band is far too long for a beginner | [OSRS Wiki](https://oldschool.runescape.wiki/w/Experience) |
| World of Warcraft | "Rested" bonus builds while you're away. Cut max level 120 → 50 so each level means more | Bonus on return, never a penalty. No empty levels | Long stretches with nothing new | [Warcraft Wiki: Rest](https://warcraft.wiki.gg/wiki/Rest); [Level squish](https://warcraft.wiki.gg/wiki/Level_squish) |
| Monster Hunter World | Rank gives no stat boost. It gates which quests you can take | Rank = what you can do; "prove it" gates | Gates with no hint on how to pass | [RPG Site](https://rpgsite.net/feature/6697-monster-hunter-world-hunter-rank-guide-how-hunter-rank-works-and-what-it-means-to-you) |
| Habitica | Hard tasks pay about 2x easy; tasks you keep avoiding pay more | Difficulty-scaled XP; "the thing you avoid is worth more" | Losing levels and gear for missed days | [Habitica Wiki](https://habitica.fandom.com/wiki/Experience_Points) |
| Destiny 2 (warning) | In 2017 it hid an XP slowdown while the screen still showed full gains | Always show the true number | Hidden limits | [GameRevolution](https://www.gamerevolution.com/news/357717-destiny-2-xp-throttled-bungie-youd-buy-bright-engrams) |

**Fit for Anima.** RuneScape's shape fits a studio where several real skills grow at once. Lane 1 sketched a gentler curve (level cap about 50, cost doubling every 10 levels instead of every 7, so each level costs about 7% more than the last). It is a design guess to tune once we know how much XP a typical quest pays. A "fresh mind" return bonus fits the no-guilt rule. Never take XP away.

### Lane 2: Quest design
**Flow** is the absorbed state you get when the challenge matches your skill. **Desirable difficulty** means struggle that slows practice down but makes learning stick.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| RuneScape achievement diaries | 12 areas × 4 tiers, free order inside a tier, visible rewards that upgrade | Milestone backbone: areas × tiers, each tier changes the garage | 492 tasks; trophies that become "debts" when new content arrives | [OSRS Wiki](https://oldschool.runescape.wiki/w/Achievement_Diary) |
| Deep Rock Galactic | Player-picked difficulty pays more. The weekly Elite run opens after the Regular | Optional, unlocked, better-paid stretch | Making the hard route the only way to a key reward | [DRG Wiki](https://deeprockgalactic.wiki.gg/wiki/Deep_Dive) |
| WoW Legion emissaries | 4 quests picked from a menu; each lasts 3 days and up to 3 stack | Choice + 3-day carry-over | A huge menu can freeze a beginner | [Blizzard Watch](https://blizzardwatch.com/2016/04/13/legion-world-quest-details/) |
| Genshin Impact | Exactly 4 daily tasks plus a bonus for finishing all 4 | Small fixed size; a finish-the-set bonus | No choice, no carry-over, no stretch | [Genshin Wiki](https://genshin-impact.fandom.com/wiki/Commissions) |
| Habitica | "Start with few tasks," self-rated difficulty | Start small and grow; an escape hatch for "blocked, not lazy" | Punishing missed days | [Habitica Wiki](https://habitica.fandom.com/wiki/Establishing_Your_Goals) |

**Fit for Anima.** 4+1 lines up with real games, and 80% comfortable tasks is close to the "85% success" lab finding. That finding comes from simple two-choice tasks, so treat it as weak for 3D or code. Options: a "3 easy + 1 stretch + 1 pick-from-3" batch, batches that last 3 days, and a "stuck" button that splits a quest into a smaller first step with a worked example instead of failing it.

### Lane 3: Battle passes and seasons
A **battle pass** is a numbered track of rewards that fills as you play during a **season** (a fixed stretch of time with its own theme). **FOMO** (fear of missing out) is the worry that a reward will be gone for good.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Deep Rock Galactic | Free 100-level pass at about 1 hour per level; unclaimed items return | Real-hour pacing; "nothing missed is gone" | Its admitted "sense of urgency" | [DRG FAQ](https://www.deeprockgalactic.com/season01-faq) |
| Halo Infinite | Passes never expire; you pick which pass your progress goes to; tiers cut 100 → 50 | Choose your active track; fewer, richer tiers | Pay-to-skip tiers | [EGM](https://egmnow.com/halo-infinites-multiplayer-battle-passes-never-expire-can-be-purchased-any-time/); [Halo Waypoint](https://www.halowaypoint.com/news/battle-pass-operations-season-5) |
| RuneScape Leagues | Task board graded Easy to Master (10 to 400 points); pick one of about three perks at each tier; points carry across leagues | Graded task board; pick-one-of-three at milestones (unpicked ones stay available later) | Leaderboard-only, never-again trophies | [OSRS Wiki: League](https://oldschool.runescape.wiki/w/League) |
| Destiny 2 | Since 2021, weekly challenges stay open until the season ends | Weekly drops that pile up instead of expiring | Making old gear useless | [GamingBolt](https://gamingbolt.com/destiny-2-seasonal-challenges-replacing-weekly-bounties-in-season-13) |
| Fortnite (mostly a warning) | Strong season themes; set goals pay far more than idle play | Themed refreshes; goals pay more | Short seasons, exclusive rewards, a pass that pays for the next pass | [esports.gg](https://esports.gg/guides/fortnite/how-fortnite-battle-pass-works/) |

**Fit for Anima.** Seasons themed by skill area ("electronics season"), about 30-50 tiers each, never expiring. A new season starts when Tyler chooses, not by the calendar. The season track resets; rank, gear and skills never do. The only peer-reviewed FOMO paper found is about loot boxes, not battle passes ([AIS eLibrary](https://aisel.aisnet.org/wi2024/49)), so the harm evidence for passes is indirect.

### Lane 4: Gear and crafting
**Transmog** means keeping an item's power but showing a different look you've unlocked. A **gear treadmill** is when each new tier makes the old one useless.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Monster Hunter World | Gear made from what you beat; visible upgrade tree with "???" branches; downgrades refund materials | Visible tree with hidden nodes; refunds so experimenting is safe | Repeat grinding for parts | [Accelerated Ideas](https://www.accelerated-ideas.com/news/monster-hunter-world-weapon-and-armour-upgrade-guide.aspx) |
| Valheim | The workbench levels up as you add extensions; upgrade costs fully shown | The garage grows as he grows; no dice | Little way to show gear off (not confirmed) | [Shacknews](https://shacknews.com/article/123510/how-to-upgrade-the-workbench-valheim); [Valheim Wiki](https://valheim.fandom.com/wiki/Crafting) |
| RuneScape: Dragonwilds | Crafting itself earns skill XP; a cosmetic trophy at level 99 | "Making things is the training"; a mastery trophy per skill | Top tier only from random boss drops | [Dragonwilds Wiki](https://dragonwilds.runescape.wiki/w/Artisan/Level_up_table) |
| World of Warcraft | Every look collected forever; looks gated by level; saved outfits | A never-worthless collection | Fees for changing looks (cut 50% after complaints) | [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Transmogrification) |
| Diablo IV | 12 upgrade ranks with a big jump every 4th | Small steps plus a big visible jump | Random drops and stat rerolls | [Prima Games](https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained) |

**Fit for Anima.** "Build it first, then earn the level to wear it" is not something these games do, so the sealed rack is original. Craft tiers could be set by technique (basic shapes → sculpt + texture → effects → rigged and animated). Keep "first attempt" versions next to improved ones. Zero randomness. Everything runs locally at no cost.

### Lane 5: Character card
A **paper doll** is the screen with the character in the middle and gear slots around it.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Skyrim | Skills grow by doing them, and that growth raises your level | Skill level from logged work; rank = sum of skills | Unusual counters and perks you can't undo | [UESP](https://en.uesp.net/wiki/Skyrim:Skills) |
| WoW (pane + Armory) | In-game panel plus a public web page with achievements and an activity feed | A read-only "record book" page with recent activity | Walls of stats | [Armory updates](https://warcraft.wiki.gg/wiki/Armory_updates) |
| Destiny 2 | Rank earned through objectives that teach the game; titles with a repeat-mastery count | Earned title under the name; a count mark instead of resets | Seasonal partial rank resets | [PCGamesN](https://www.pcgamesn.com/destiny-2/guardian-ranks); [Destinypedia](https://www.destinypedia.com/Triumph) |
| Diablo IV | Paper doll with a short stat column; full stats behind one button | "Short list first" | Many tiny stat tiles | [PureDiablo](https://www.purediablo.com/diablo4/Inventory) |
| Cyberpunk 2077 2.0 | Redesigned to fewer perks with bigger impact; free re-plan | Fewer, bigger unlocks | Two overlapping progress tracks | [GamerGuides](https://www.gamerguides.com/cyberpunk-2077/guide/introduction/guide-information/perk-changes-in-cyberpunk-2-0-how-perks-work-in-patch-2-0) |

**Fit for Anima.** Avatar and companion at the centre, slots filled only with gear he built (empty ones show what unlocks them), and 4-6 headline numbers. The Lane 5 notes listed a streak among the headline numbers; that is dropped because of the no-streaks rule. The help-ladder trend is the stat no game has. Baldur's Gate 3's sheet could not be checked.

### Lane 6: Interface and pop-up cards
**Diegetic** UI is part of the world (a gauge on a bench). **Non-diegetic** UI is only for you (an overlay). A **toast** is a small message that slides in and leaves on its own. A **breakpoint** is a natural pause in work (a save, a test run).

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Dead Space | Whole interface in the world (health along the spine, holograms) | Status lives on objects in the room | Real controller button names on in-world screens broke immersion | [Fagerholt & Lorentzon](https://publications.lib.chalmers.se/records/fulltext/111921.pdf) |
| Watch Dogs 2 | The character's phone is the menu; the skill tree is an app | One owned device on the bench for progression screens | 16+ apps; a look based on a real brand | [Watch Dogs Wiki](https://watchdogs.fandom.com/wiki/Smartphone) (fan wiki) |
| Persona 5 | Menus with big personality and high-contrast text | Pop-up as a reward moment, in our own style | A custom-built screen for every menu | [SegaBits](https://segabits.com/?p=54918) |
| Death Stranding | Press to scan; hazards briefly outlined | A "pulse" that highlights what's new | Outlines that fade too fast | [Shacknews](https://www.shacknews.com/article/114845/how-to-use-the-odradek-in-death-stranding) |
| Cyberpunk 2077 | 3D mission briefings; calm beige upgrade menu | Brief a quest with a small 3D preview | Red glitchy neon clutter | [HUDs and GUIs](https://www.hudsandguis.com/home/2019/cyberpunk-2077) (pre-release) |

**Fit for Anima.** Anima is a calm personal room, which favours in-world UI. Anything long or precise (lessons, code) stays flat and readable. The System can speak in overlay cards because the fiction can frame it as a presence only Tyler perceives, the "system window" idea from LitRPG novels ([TV Tropes](https://tvtropes.org/pmwiki/pmwiki.php/Main/LitRpg)). Hold small cards for the next save or run (about 89 seconds on average in the study). Roll several into one summary card.

### Lane 7: Companion
A **bark** is a short one-off reaction line. A **cooldown** is the minimum wait before a line can play again. A **dark pattern** is a design trick that works against the user.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Hades | 22,000+ lines that rarely repeat and notice what you did | Line pool + play-once + conditions + priority | Hand-writing at that scale | [GDC Vault](https://gdcvault.com/play/1026975/Breathing-Life-into-Greek-Myth); [GameSpot](https://gamespot.com/articles/hades-writer-explains-script-philosophy-after-player-discovers-incredible-detail/1100-6482650/) |
| God of War (2018), Mimir | Stories only in calm moments; cut off politely, resumed later with a recap | Park-and-resume thoughts; quiet during focus | Monologues during work | [VICE](https://vice.com/en/article/god-of-war-smartly-fixes-the-very-bad-way-most-games-handle-dialogue) |
| Portal 2 | Constant cruelty softened; a well-meaning sidekick "in way over his head" | Affectionate teasing; the companion is the butt of jokes too | Trash talk that lands as real criticism | [Prima Games](https://primagames.com/news/portal-2-lets-make-caddyshack-1352805) |
| Cyberpunk 2077, Johnny | Relationship arc from abrasive to liked | Familiarity grows with shared history | Starting abrasive | [80.lv](https://80.lv/articles/cdpr-deliberately-made-johnny-silverhand-horrible-to-prevent-player-bias/) |
| Destiny, Ghost | A small floating helper (closest shape to Anima's) | The floating-helper role | Flat, information-only lines | [VICE Waypoint](https://waypoint.vice.com/en/article/qvvqkb/actually-peter-dinklage-was-good-in-destiny) |

**Fit for Anima.** Use rules on the outside and AI on the inside, so most moments need no paid AI call. Teasing on a dial Tyler sets (off / light / spicy). Memory only from logged records, and the companion says openly that it is an AI with a memory log (as Park et al. recommend). Heavy chatbot use has been *linked* (not proven to cause) loneliness ([Engadget](https://engadget.com/ai/joint-studies-from-openai-and-mit-found-links-between-loneliness-and-chatgpt-use-193537421.html)), which is one more reason to keep the companion pointed at building, not at keeping him in the app.

### Lane 8: The level-up moment
**Juice** is extra sound, light and motion layered onto an action so it feels bigger. **Permanence** means leaving a lasting trace.

| Game | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Peggle | One defining climax per level; the simple placeholder beat the fancy effects | Lean-in, then one polished payoff | A climax for every small event | [Wikipedia](https://en.wikipedia.org/wiki/Peggle) |
| RuneScape | Escalation ladder: normal jingle, separate "unlock" jingle, special 99 moment, wearable trophy, upgrades when more masteries stack | Tiers, permanence, a different sound for "unlocked" | Public broadcasts; copying capes or jingles | [OSRS Jingles](https://oldschool.runescape.wiki/w/Jingles); [RS Wiki](https://runescape.wiki/w/Level_99) |
| World of Warcraft | The short "ding" that never stops play | One signature sound of Anima's own | Copying its sound | [Wowpedia](https://wowpedia.fandom.com/wiki/Ding) |
| Persona 5 | Rank-ups arrive at the end of a scene and show what unlocked | Hold for a pause; show what you can now do | Long unskippable screens | [Megami Tensei Wiki](https://megamitensei.fandom.com/wiki/Confidant) |
| Diablo IV | Moves to a second, slower board after the main levels | A second layer after the early climb | Level-ups so frequent they become wallpaper | [GameSpot](https://Gamespot.Com/articles/diablo-4-paragon-board-glyphs-guide/1100-6514819/) |

**Fit for Anima.** "Medium and high levels of juiciness outperformed extreme levels" ([game-feel survey](https://arxiv.org/pdf/2011.09201)), so small levels stay small (1-2 seconds, a light strip, a soft tone). Mastery becomes a room event: lights dim, light builds toward a wall, and an original trophy materializes and stays. It waits for a natural pause, can be skipped, uses sunlight by day and lamps by night, and never neon.

### Lane 9: Art direction (day and night garage)
A **practical light** is a lamp you can see in the scene. **Kelvin (K)** measures how warm or cold light looks (about 2700K is warm bulb light, about 5500K is noon sun). A **baked lightmap** is lighting worked out ahead of time: cheap to run, but fixed.

| Reference | What it does best | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Blade Runner 2049 (film) | Each room built around one strong light idea (water patterns on the walls) | One motivated light; slow-moving light patterns | Cold emptiness; recreating iconic shots | [ASC](https://theasc.com/article/roger-deakins-asc-bsc-blade-runner-2049-discussion/) |
| Deus Ex: Mankind Divided | Grime as a mask-blended dirt layer; old-meets-new | Switchable grime material | Ad-covered facades | [80.lv](https://80.lv/articles/deus-ex-mankind-divided-building-prague-city-hub/) |
| Cyberpunk 2077 (interiors) | Contrast and gradients; grate shadows; cosy apartments; works across a 24-hour cycle | Grate shadows as grime; fewer props where shadows are busy | Neon streets | [80.lv](https://80.lv/articles/creating-lighting-and-environments-for-cyberpunk-2077/) |
| Watch Dogs: Legion | Grime from posters, graffiti, everyday detail | Lived-in human clutter, not glow | Its neon signage | [D&AD](https://www.dandad.org/work/annual-2021/behind-the-work/inside-the-visual-effects-that-created-a-dystopian-near-future-london) |
| Dragonwilds (day kit) | Semi-realistic, simplified detail; trim sheets; dirt and wetness functions | Kit-based build in Blender; a wetness layer for night | Ruined fantasy setting | [Room 8](https://room8group.com/cases/runescape-dragonwilds-bringing-ashenfall-to-life/) |
| Mass Effect, Normandy (day) | A recognisable home base, "austere and functional" | Clean panels with a few warm accents | Cramped corridors | [Cook & Becker](https://www.cookandbecker.com/en/artwork/313/normandy-mass-effect-bioware.html) |

**Fit for Anima.** **Evidence is weak here.** The Subnautica, Death Stranding, No Man's Sky and Watch Dogs 2 day looks come from general knowledge, not sources. Proposed day: sun about 5500K through the glass roof, matte off-white panels, one accent colour, dust in sunbeams. Proposed night: warm work lamps (2700-3200K), sodium orange over the forge, the hologram pit as the only cool light, a wet floor, steam, and one sign at most. In Godot, volumetric fog and screen-space reflections need the Forward+ renderer ([Godot docs](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/volumetric_fog.rst)). Baked light is fully static ([Godot docs](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/global_illumination/using_lightmap_gi.rst)), so the plan is two bakes, one per mood. Swapping them while the game runs is untested.

### Lane 10: Healthy vs manipulative hooks
**Self-determination theory** says motivation lasts when people feel **autonomy** (my choice), **competence** (I'm improving) and **relatedness** (connected to someone). The **overjustification effect** is losing interest because a reward became the reason. **Effect size d**: about 0.2 is small, 0.5 medium, 0.8 large.

| Pattern / study | What it shows | What to borrow | What to avoid | Source |
|---|---|---|---|---|
| Ryan, Rigby & Przybylski 2006 | Competence and autonomy each predicted enjoyment and wanting to play again | Say what skill improved; real choice of quests and tracks | n/a | [PDF](https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf) |
| Deci, Koestner & Ryan 2001 (128 experiments) | Informing praise +0.33; expected tangible rewards −0.36; pressuring tone −0.44; surprise rewards 0.01 | "Why it counted" lines; a surprise drawer | "Do X, get Y" treats; "you should" tone | [PDF](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf) |
| Dunlosky et al. 2013; Bjork & Bjork 2011 | Self-testing and spacing are high utility; performance during practice is a poor guide to learning | Echo quests; stretch quests | Re-reading as "easy" quests | [Dunlosky](https://scholars.duke.edu/publication/954654); [Bjork](https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/04/EBjork_RBjork_2011.pdf) |
| Zagal, Björk & Lewis 2013 | Named game dark patterns: playing by appointment, grinding, pay-to-skip | — | Timed "come back" pings; spending a treat to skip learning | [PDF](https://gup.ub.gu.se/file/101018) |
| Loot boxes (UK government 2022) | Steady link with problem gambling; cause not proven | — | Any random, pull-to-win reward | [GOV.UK](https://www.gov.uk/government/calls-for-evidence/loot-boxes-in-video-games-call-for-evidence/outcome/government-response-to-the-call-for-evidence-on-loot-boxes-in-video-games) |
| Hanus 2015 classroom study | A leaderboard plus badges lowered motivation and exam scores over 16 weeks (one study) | — | Bolted-on badges and comparison | [Abstract](https://osu.academia.edu/MichaelHanus) |

**Fit for Anima.** The game layer reliably helps learning a bit: knowledge effect g = 0.49, which held up in the stronger studies. The motivation effect (g = 0.36) was less stable ([Sailer & Homner 2020](https://opus.bibliothek.uni-augsburg.de/opus4/frontdoor/index/index/docId/109056)). So "almost addicting" is the shakier promise. Solo-user guards: Tyler writes a quest's done-condition before starting and it is then locked ("grade-lock"); a second checker confirms; a "drift alarm" flags when stretch quests have quietly become easy; and a monthly "would I do this without XP?" check.

---

## 5. Catalogue pointers (look only, copy nothing)

| Lane | Game | Scene or screen | Where to find it | Page address |
|---|---|---|---|---|
| 1 | Old School RuneScape | Skills tab, 24 bars + total level | Skills page | https://oldschool.runescape.wiki/w/Skills |
| 1 | Old School RuneScape | XP table and formula | Experience page | https://oldschool.runescape.wiki/w/Experience |
| 1 | World of Warcraft | Rested XP bar | Rest page | https://warcraft.wiki.gg/wiki/Rest |
| 1 | World of Warcraft | Choose-your-zone levelling | Chromie Time page | https://warcraft.wiki.gg/wiki/Chromie_Time |
| 1 | Monster Hunter World | Rank-gated quests | Hunter Rank guide | https://rpgsite.net/feature/6697-monster-hunter-world-hunter-rank-guide-how-hunter-rank-works-and-what-it-means-to-you |
| 1 | Habitica | Task colour = XP value | Experience Points page | https://habitica.fandom.com/wiki/Experience_Points |
| 2 | Old School RuneScape | Achievement diary tiers and rewards | Wiki | https://oldschool.runescape.wiki/w/Achievement_Diary |
| 2 | Old School RuneScape | Quest cape requirements | Wiki | https://oldschool.runescape.wiki/w/Quest_point_cape |
| 2 | Deep Rock Galactic | Deep Dive stages, Regular vs Elite | Wiki | https://deeprockgalactic.wiki.gg/wiki/Deep_Dive |
| 2 | Deep Rock Galactic | Hazard level selection | Ludo guide | https://www.ludo.guide/guide/deep-rock-galactic/getting-started/hazard-levels-difficulty-scaling |
| 2 | World of Warcraft | Legion world quest map and emissaries | Blizzard Watch | https://blizzardwatch.com/2016/04/13/legion-world-quest-details/ |
| 2 | Genshin Impact | Daily commissions list | Wiki | https://genshin-impact.fandom.com/wiki/Commissions |
| 2 | Destiny 2 | Pathfinder chain teaser | Sportskeeda | https://www.sportskeeda.com/mmo/news-destiny-2-the-final-shape-replace-bounties-new-system-called-pathfinder |
| 3 | Deep Rock Galactic | Pass level track and cosmetic tree | Season 01 FAQ | https://www.deeprockgalactic.com/season01-faq |
| 3 | Halo Infinite | 20-tier and 50-tier tracks | Halo Waypoint | https://www.halowaypoint.com/news/battle-pass-operations-season-5 |
| 3 | Halo Infinite | Operation pass screens | Halopedia | https://www.halopedia.org/Operation_(Halo_Infinite) |
| 3 | Old School RuneScape | League task list, perk tier picks | Wiki | https://oldschool.runescape.wiki/w/League |
| 3 | RuneScape 3 | League perk tiers and reward shop | Official news | https://secure.runescape.com/m=news/what-is-leagues |
| 3 | Destiny 2 | Seasonal challenges tab | GamingBolt | https://gamingbolt.com/destiny-2-seasonal-challenges-replacing-weekly-bounties-in-season-13 |
| 3 | Fortnite | Battle pass track (study as a warning) | esports.gg | https://esports.gg/guides/fortnite/how-fortnite-battle-pass-works/ |
| 4 | Monster Hunter World | Weapon tree with "???" branches | Upgrade guide | https://www.accelerated-ideas.com/news/monster-hunter-world-weapon-and-armour-upgrade-guide.aspx |
| 4 | Monster Hunter World: Iceborne | Layered armor screen | Twinfinite | https://twinfinite.net/guides/monster-hunter-world-iceborne-how-to-forge-layered-armor/ |
| 4 | Valheim | Workbench with extensions | Shacknews | https://shacknews.com/article/123510/how-to-upgrade-the-workbench-valheim |
| 4 | RuneScape: Dragonwilds | Artisan level table incl. 99 trophy | Wiki | https://dragonwilds.runescape.wiki/w/Artisan/Level_up_table |
| 4 | World of Warcraft | Appearance collection and outfits | Wiki | https://warcraft.wiki.gg/wiki/Transmogrification |
| 4 | Diablo IV | Wardrobe, dyes, "unlocks new look" tag | esports.gg | https://esports.gg/guides/diablo-4/how-the-transmogrification-system-works-in-diablo-4 |
| 4 | Diablo IV | 12 upgrade ranks | Prima Games | https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained |
| 4 | The Forge (Roblox) | Crafting station and tiers | Guide | https://www.ofzenandcomputing.com/the-forge-roblox-weapons-guide |
| 5 | Diablo IV | Paper doll with stat column | PureDiablo | https://www.purediablo.com/diablo4/Inventory |
| 5 | Diablo IV | Paragon board | GameSpot | https://www.gamespot.com/articles/diablo-4-is-getting-a-new-endgame-progression-system-in-the-paragon-board/1100-6499141/ |
| 5 | Cyberpunk 2077 | 2.0 perk trees and thresholds | GamerGuides | https://www.gamerguides.com/cyberpunk-2077/guide/introduction/guide-information/perk-changes-in-cyberpunk-2-0-how-perks-work-in-patch-2-0 |
| 5 | Cyberpunk 2077 | Web build planner | cyberpunk.net | https://www.cyberpunk.net/en/news/48958/build-planner-craft-your-cyberpunk-2077-and-phantom-liberty-builds |
| 5 | Skyrim | Skills menu and perk constellations | UESP | https://en.uesp.net/wiki/Skyrim:Skills |
| 5 | World of Warcraft | Character pane, titles | Wowpedia | https://wowpedia.fandom.com/wiki/Character_info |
| 5 | World of Warcraft | Armory history (activity feed) | Wiki | https://warcraft.wiki.gg/wiki/Armory_updates |
| 5 | Destiny 2 | Guardian Ranks / Journey page | PCGamesN | https://www.pcgamesn.com/destiny-2/guardian-ranks |
| 5 | Destiny 2 | Titles and gilding | Destinypedia | https://www.destinypedia.com/Triumph |
| 6 | Dead Space | Spine health tube, hologram pickups | Thesis, sec. 6.2.2 | https://publications.lib.chalmers.se/records/fulltext/111921.pdf |
| 6 | Dead Space | GDC 2013 UI talk | Game Developer | https://gamedeveloper.com/design/video-designing-i-dead-space-i-s-immersive-user-interface |
| 6 | Dead Space 2 | Suit-mounted health meter | HUDs and GUIs | https://www.hudsandguis.com/home/2012/08/22/dead-space-2-diegetic-interface-design |
| 6 | Watch Dogs 2 | Phone home screen, skill-tree app | Fan wiki | https://watchdogs.fandom.com/wiki/Smartphone |
| 6 | Watch Dogs (1) | In-world hack icons | HUDs and GUIs | https://www.hudsandguis.com/home/2013/07/24/watchdogs-hacking-ui |
| 6 | Cyberpunk 2077 | 3D briefing; beige upgrade menu | HUDs and GUIs | https://www.hudsandguis.com/home/2019/cyberpunk-2077 |
| 6 | Death Stranding | Scanner sweep | Shacknews | https://www.shacknews.com/article/114845/how-to-use-the-odradek-in-death-stranding |
| 6 | Persona 5 | Main / pause / shop menus | Game UI Database (browse by hand) | https://www.gameuidatabase.com/ |
| 7 | Hades | House conversations; GDC talk | GDC Vault | https://gdcvault.com/play/1026975/Breathing-Life-into-Greek-Myth |
| 7 | God of War (2018) | Boat story interrupt and resume | VICE | https://vice.com/en/article/god-of-war-smartly-fixes-the-very-bad-way-most-games-handle-dialogue |
| 7 | Left 4 Dead and other Valve games | Rule-matched barks talk | GDC Vault | https://gdcvault.com/play/1015317/AI-driven-Dynamic-Dialog-through |
| 7 | Portal 2 | Writing interview | Prima Games | https://primagames.com/news/portal-2-lets-make-caddyshack-1352805 |
| 7 | Generative Agents (paper) | Memory-stream diagram | arXiv | https://arxiv.org/pdf/2304.03442 |
| 8 | Peggle | Final-peg zoom and climax | Wikipedia | https://en.wikipedia.org/wiki/Peggle |
| 8 | Old School RuneScape | 99 fireworks, max-total display | Wiki | https://oldschool.runescape.wiki/w/Skill_mastery |
| 8 | RuneScape 3 | 99 fireworks, trophy emotes | Wiki | https://runescape.wiki/w/Level_99 |
| 8 | Old School RuneScape | Normal vs unlock jingles | Wiki | https://oldschool.runescape.wiki/w/Jingles |
| 8 | Art of Screenshake | Effect-by-effect before/after | Devlog | https://dkliao.itch.io/the-art-of-screenshake-recreation/devlog/451576/quick-breakdown-of-all-the-effects |
| 9 | Blade Runner 2049 | Wallace's office water caustics (night) | ASC | https://theasc.com/articles/deakins-blade-runner-2049 |
| 9 | Blade Runner 2049 | Moving light in windowless rooms (night) | ASC discussion | https://theasc.com/article/roger-deakins-asc-bsc-blade-runner-2049-discussion/ |
| 9 | Deus Ex: Mankind Divided | Prague old district at night | 80.lv | https://80.lv/articles/deus-ex-mankind-divided-building-prague-city-hub/ |
| 9 | Cyberpunk 2077 | Grate shadows, apartments (night) | 80.lv | https://80.lv/articles/creating-lighting-and-environments-for-cyberpunk-2077/ |
| 9 | Watch Dogs: Legion | "Tipping Point" trailer grime (night) | D&AD | https://www.dandad.org/work/annual-2021/behind-the-work/inside-the-visual-effects-that-created-a-dystopian-near-future-london |
| 9 | Watch Dogs: Legion | Key art | Take Off Studios | https://takeoffstudios.com/portfolio/watch-dogs-legion-key-art-and-packaging/ |
| 9 | Mass Effect | Normandy concept art (day) | Cook & Becker | https://www.cookandbecker.com/en/artwork/313/normandy-mass-effect-bioware.html |
| 9 | No Man's Sky | Sci-fi book-cover palette (day) | Push Square | https://www.pushsquare.com/news/2016/07/these_alternate_no_mans_sky_ps4_covers_look_just_like_classic_sci-fi_books |
| 9 | RuneScape: Dragonwilds | Modular semi-real buildings (day) | Room 8 | https://room8group.com/cases/runescape-dragonwilds-bringing-ashenfall-to-life/ |
| 9 | Subnautica | Habitat interiors (day, unverified) | Official site | https://unknownworlds.com/subnautica/?p=106 |
| 9 | Godot 4 | Volumetric fog reference | Godot docs | https://docs.godotengine.org/en/stable/tutorials/3d/volumetric_fog.html |
| 9 | Godot 4 | LightmapGI bake modes | Godot docs | https://docs.godotengine.org/en/stable/tutorials/3d/global_illumination/using_lightmap_gi.html |
| 9 | Ledger Realms | Official site (art not readable) | Home page | https://www.ledgerealms.com/ |

---

## 6. Questions for Tyler

**Lane 10 and 1: proof and XP (most important)**
1. Who checks a quest: you, the companion/Claude, or an automatic test (or a mix)?
2. Help ladder: does "less XP now, full XP when you redo it solo later" feel fair, or like a penalty?
3. Which 3-5 skills get their own bar at launch?
4. How long should the first big milestone take: a week or a month? (This sets the curve.)

**Lane 2: quests**
5. Should batches last 1 day or about 3 days?
6. A pick-one slot in each batch, or should The System pick everything so you just start?
7. When difficulty changes, should The System tell you, or ask you first?

**Lane 3: seasons and treats**
8. Seasons on a calendar (for rhythm) or starting when you choose (zero pressure)?
9. Treats: chosen in advance as goals, or mostly project upgrades plus surprises?

**Lane 7: companion**
10. How spicy can the trash talk get, and which topics are off-limits?
11. Should the companion ever start a conversation, or only react and answer?
12. Should it remember everything, or only what you mark, with a "forget this" button?
13. Voice or text bubbles?

**Lane 4: gear**
14. Should gear be purely a trophy, or also *do* something in Anima?
15. Can you preview a sealed piece (in a mirror, say) before you earn it?
16. Which "The Forge" did you mean, and can you send the Ledger Realms trailer or game link?

**Lane 6 and 8: cards and level-ups**
17. While you code, is it OK for The System to stay silent until you save or run (errors still break through)?
18. Should big milestones play right away, or wait until you next walk in or end a session?
19. What should the mastery trophy be: a plaque, an object tied to the skill, or a hologram that turns solid?

**Lane 5: character card**
20. Should the card be a flat panel or a real spot in the garage, and private or shareable?

**Lane 9: art**
21. Day accent colour (teal, sunflower yellow, other), and should the mood switch be instant (cheaper) or a slow dusk?
22. Which single neon sign, if any, and what should it show?

---

## 7. Not confirmed / not covered

- **Ledger Realms** could only be confirmed as a crypto token project ([FXEmpire](https://www.fxempire.com/crypto/ledger-realms/profile)), not as a game with art we can study. Tyler needs to send the trailer or game he meant. "The Forge" could be a Roblox game or Ledger Realms' planned "Forge Arena". Not confirmed which.
- **Game UI Database** blocks automated reading, so no screen pages or filters could be pulled from it. Browse it by hand.
- **Godot bake swap:** switching between two baked lighting setups while the game runs is untested. The docs only confirm that bakes are static.
- **Starting profile** (self-rating + Claude's read): no lane researched this directly. The verdict above rests on indirect evidence.
- **Why batch size 4:** no developer source explains it. The 85% success rule comes from simple lab tasks; its fit for 3D or code is untested.
- **Help-ladder percentages, curve formula, rest bonus size, toast timings:** design guesses, not tested.
- **Art references:** the day looks of Subnautica, Death Stranding, No Man's Sky and the Watch Dogs 2 hideouts, the Blade Runner colour details, the Deus Ex black-and-gold palette and all kelvin values are general knowledge, not sourced this round.
- **Path of Exile** exact penalties and league thresholds: official wiki blocked; only a boosting-service page was readable (weak).
- **Persona 5, WoW and Diablo IV level-up visuals and sounds; Baldur's Gate 3 character sheet:** no source read.
- **Battle-pass FOMO harm:** the only peer-reviewed paper found covers loot boxes, not passes.
- **Duolingo streak numbers** are company data showing correlation, not proof that streaks cause completion.
- **Companion dependency:** no study found on AI tutors and dependency. The guidance is inferred from motivation research and dark-pattern work. The Hades mechanics come from a secondary article summarising interviews.
- **Flow conditions:** only a secondary summary read. **Sunk-cost** manipulation in games: no source found.
- **Self-graded quests:** no direct study. The "goalpost moving" risk is inferred from gaming-the-system research.
- **Conflict between lanes:** Lane 3 suggests choosing treats in advance; Lane 10 evidence says announced tangible rewards undermine motivation. Left for Tyler.

---

## 8. Sources

**XP, quests, seasons**
- OSRS Wiki: [Experience](https://oldschool.runescape.wiki/w/Experience), [Cape of Accomplishment](https://oldschool.runescape.wiki/w/Cape_of_Accomplishment), [Achievement Diary](https://oldschool.runescape.wiki/w/Achievement_Diary), [Quest point cape](https://oldschool.runescape.wiki/w/Quest_point_cape), [League](https://oldschool.runescape.wiki/w/League), [Skill mastery](https://oldschool.runescape.wiki/w/Skill_mastery), [Jingles](https://oldschool.runescape.wiki/w/Jingles)
- RuneScape Wiki: [Experience](https://runescape.wiki/w/Experience), [Level 99](https://runescape.wiki/w/Level_99); [RuneScape: What is Leagues](https://secure.runescape.com/m=news/what-is-leagues)
- Warcraft Wiki: [Rest](https://warcraft.wiki.gg/wiki/Rest), [Level squish](https://warcraft.wiki.gg/wiki/Level_squish), [Chromie Time](https://warcraft.wiki.gg/wiki/Chromie_Time), [Transmogrification](https://warcraft.wiki.gg/wiki/Transmogrification), [Armory updates](https://warcraft.wiki.gg/wiki/Armory_updates); [Wowpedia: Character info](https://wowpedia.fandom.com/wiki/Character_info); [Wowpedia: Ding](https://wowpedia.fandom.com/wiki/Ding)
- [RPG Site: MHW Hunter Rank](https://rpgsite.net/feature/6697-monster-hunter-world-hunter-rank-guide-how-hunter-rank-works-and-what-it-means-to-you); [MMOGah PoE](https://www.mmogah.com/news/poe/path-of-exile-will-dying-influence-your-losses-in-experience-points); [PoE forum](https://www.pathofexile.com/forum/view-thread/1217342)
- [GameRevolution: Destiny 2 XP throttle](https://www.gamerevolution.com/news/357717-destiny-2-xp-throttled-bungie-youd-buy-bright-engrams); [Kotaku](https://kotaku.com/destiny-2-final-shape-bounty-changes-1851470573); [Sportskeeda](https://www.sportskeeda.com/mmo/news-destiny-2-the-final-shape-replace-bounties-new-system-called-pathfinder); [GamingBolt](https://gamingbolt.com/destiny-2-seasonal-challenges-replacing-weekly-bounties-in-season-13); [Destructoid](https://vip-develop.destructoid.com/?p=263720); [Gfinity](https://www.gfinityesports.com/article/destiny-2-drops-seasonal-paywalls-starting-with-the-edge-of-fate)
- [Duolingo: streaks](https://blog.duolingo.com/how-streaks-keep-duolingo-learners-committed-to-their-language-goals/); [Duolingo: streak habit](https://blog.duolingo.com/how-duolingo-streak-builds-habit)
- Habitica Wiki: [Experience Points](https://habitica.fandom.com/wiki/Experience_Points), [Death Mechanics](https://habitica.fandom.com/wiki/Death_Mechanics), [Establishing Your Goals](https://habitica.fandom.com/wiki/Establishing_Your_Goals)
- [DRG Wiki: Deep Dive](https://deeprockgalactic.wiki.gg/wiki/Deep_Dive); [Ludo: DRG hazard](https://www.ludo.guide/guide/deep-rock-galactic/getting-started/hazard-levels-difficulty-scaling); [DRG Season 01 FAQ](https://www.deeprockgalactic.com/season01-faq); [GamingOnLinux DRG 2024](https://www.gamingonlinux.com/2024/06/deep-rock-galactic-has-a-huge-new-season-coming-and-you-can-replay-old-seasons/page=1/)
- [Blizzard Watch: Legion world quests](https://blizzardwatch.com/2016/04/13/legion-world-quest-details/); [Genshin Wiki: Commissions](https://genshin-impact.fandom.com/wiki/Commissions); [Codashop](https://news.codashop.com/sg/?p=15563)
- [EGM: Halo passes](https://egmnow.com/halo-infinites-multiplayer-battle-passes-never-expire-can-be-purchased-any-time/); [Halo Waypoint](https://www.halowaypoint.com/news/battle-pass-operations-season-5); [esports.gg Fortnite](https://esports.gg/guides/fortnite/how-fortnite-battle-pass-works/); [Neonsect (weak)](https://neonsect.com/path-of-exile/path-of-exile-league-challenges/); [Dot Esports](https://dotesports.com/general/guides/why-battle-passes-are-so-successful); [Wetterling et al. 2024](https://aisel.aisnet.org/wi2024/49)

**Gear, card, interface, level-up**
- [RPG Site MHW armor](https://www.rpgsite.net/feature/6641-monster-hunter-world-armor-guide-every-armor-set-armor-skills-list-forging-upgrading-and-more); [Accelerated Ideas](https://www.accelerated-ideas.com/news/monster-hunter-world-weapon-and-armour-upgrade-guide.aspx); [Twinfinite](https://twinfinite.net/guides/monster-hunter-world-iceborne-how-to-forge-layered-armor/); [Shacknews Valheim](https://shacknews.com/article/123510/how-to-upgrade-the-workbench-valheim); [Valheim Wiki](https://valheim.fandom.com/wiki/Crafting)
- Dragonwilds Wiki: [Skills](https://dragonwilds.runescape.wiki/w/Skills), [Artisan](https://dragonwilds.runescape.wiki/w/Artisan), [Artisan table](https://dragonwilds.runescape.wiki/w/Artisan/Level_up_table); [Gamever](https://gamever.io/knowledge-base/rune-or-dragon-the-two-gear-tiers-arriving-with-dragonwilds-10); [XGamingServer](https://xgamingserver.com/blog/?p=23234)
- [esports.gg Diablo IV transmog](https://esports.gg/guides/diablo-4/how-the-transmogrification-system-works-in-diablo-4); [Prima Games](https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained); [PureDiablo](https://www.purediablo.com/diablo4/Inventory); [GameSpot Paragon](https://www.gamespot.com/articles/diablo-4-is-getting-a-new-endgame-progression-system-in-the-paragon-board/1100-6499141/); [GameSpot Paragon guide](https://Gamespot.Com/articles/diablo-4-paragon-board-glyphs-guide/1100-6514819/); [TechRaptor](https://techraptor.net/gaming/news/first-diablo-4-quarterly-update-details-ui-changes-controller-support-and-more)
- [FXEmpire: Ledger Realms](https://www.fxempire.com/crypto/ledger-realms/profile); [ledgerealms.com](https://www.ledgerealms.com/); [The Forge (Roblox) guide](https://www.ofzenandcomputing.com/the-forge-roblox-weapons-guide)
- [UESP Skyrim](https://en.uesp.net/wiki/Skyrim:Skills); [SlashGear](https://www.slashgear.com/blizzard-updates-wow-armory-2824548/); [Dot Esports WoW](https://dotesports.com/wow/news/best-sites-to-look-up-your-world-of-warcraft-character); [PCGamesN](https://www.pcgamesn.com/destiny-2/guardian-ranks); [Destinypedia](https://www.destinypedia.com/Triumph); [CD PROJEKT RED planner](https://www.cyberpunk.net/en/news/48958/build-planner-craft-your-cyberpunk-2077-and-phantom-liberty-builds); [GamerGuides](https://www.gamerguides.com/cyberpunk-2077/guide/introduction/guide-information/perk-changes-in-cyberpunk-2-0-how-perks-work-in-patch-2-0); [Ludo PoE tree](https://www.ludo.guide/guide/path-of-exile/characters-builds/the-passive-skill-tree); [bg3.wiki](https://bg3.wiki/wiki/Equipment); [Game Developer: Destiny UI](https://www.gamedeveloper.com/design/what-to-steal-from-destiny-s-ui)
- [Fagerholt & Lorentzon 2009](https://publications.lib.chalmers.se/records/fulltext/111921.pdf); [Andrews 2010](https://www.gamedeveloper.com/design/game-ui-discoveries-what-players-want); [Dead Space GDC 2013](https://gamedeveloper.com/design/video-designing-i-dead-space-i-s-immersive-user-interface); [HUDs and GUIs: Dead Space 2](https://www.hudsandguis.com/home/2012/08/22/dead-space-2-diegetic-interface-design); [Watch Dogs](https://www.hudsandguis.com/home/2013/07/24/watchdogs-hacking-ui); [Cyberpunk](https://www.hudsandguis.com/home/2019/cyberpunk-2077); [Watch Dogs Wiki](https://watchdogs.fandom.com/wiki/Smartphone); [Push Square](https://www.pushsquare.com/news/2024/10/making-metaphor-refantazio-personas-immaculate-menus-is-really-annoying-says-director); [SegaBits](https://segabits.com/?p=54918); [Shacknews Odradek](https://www.shacknews.com/article/114845/how-to-use-the-odradek-in-death-stranding); [Iqbal & Bailey 2008](https://www.interruptions.net/literature/Iqbal-CHI08.pdf); [Dialtone toast](https://dialtone.dialpad.com/components/toast.html); [TV Tropes LitRPG](https://tvtropes.org/pmwiki/pmwiki.php/Main/LitRpg); [Game UI Database](https://www.gameuidatabase.com/)
- [Wikipedia: Peggle](https://en.wikipedia.org/wiki/Peggle); [Megami Tensei Wiki](https://megamitensei.fandom.com/wiki/Confidant); [Game-feel survey](https://arxiv.org/pdf/2011.09201); [Juicy enough?](https://gamedeveloper.com/design/video-is-your-game-juicy-enough-); [Juicy, a useful term](https://gamedeveloper.com/design/juicy-a-useful-game-design-term-); [Screenshake recreation](https://dkliao.itch.io/the-art-of-screenshake-recreation/devlog/451576/quick-breakdown-of-all-the-effects); [Liz England on Swink](https://lizengland.com/blog/review-game-feel-by-steve-swink/); [Wayline](https://www.wayline.io/learn/game-feel/1)

**Companion, art, motivation research**
- [GDC Vault: Hades](https://gdcvault.com/play/1026975/Breathing-Life-into-Greek-Myth); [Game Developer: Hades dialogue](https://gamedeveloper.com/audio/dive-into-the-dialogue-of-i-hades-i-at-gdc-2021); [DTF](https://dtf.ru/gamedev/280662); [GameSpot](https://gamespot.com/articles/hades-writer-explains-script-philosophy-after-player-discovers-incredible-detail/1100-6482650/); [ScreenHub](https://www.screenhub.com.au/news-article/features/digital/jini-maxwell/hades-greg-kasavin-breaks-down-supergiants-unique-approach-to-narrative-262459); [VICE: God of War](https://vice.com/en/article/god-of-war-smartly-fixes-the-very-bad-way-most-games-handle-dialogue); [DualShockers](https://www.dualshockers.com/god-of-war-boat-750-lines-dialogue/); [Prima: Portal 2](https://primagames.com/news/portal-2-lets-make-caddyshack-1352805); [80.lv: Johnny](https://80.lv/articles/cdpr-deliberately-made-johnny-silverhand-horrible-to-prevent-player-bias/); [VICE Waypoint](https://waypoint.vice.com/en/article/qvvqkb/actually-peter-dinklage-was-good-in-destiny); [Emily Short](https://emshort.blog/2012/03/16/gdc-2012-talk-on-dynamic-dialogue/); [GDC Vault: Valve](https://gdcvault.com/play/1015317/AI-driven-Dynamic-Dialog-through); [Nerdbot (opinion)](https://nerdbot.com/2026/09/25/a-good-game-hint-knows-when-to-stop-talking/); [Park et al. 2023](https://arxiv.org/pdf/2304.03442); [Landwehr et al. 2023](https://preview.aclanthology.org/naacl24-info/2023.inlg-main.17); [Harvard Gazette](https://news.harvard.edu/gazette/story/2025/09/i-exist-solely-for-you-remember/); [De Freitas et al.](https://arxiv.org/pdf/2508.19258); [Engadget](https://engadget.com/ai/joint-studies-from-openai-and-mit-found-links-between-loneliness-and-chatgpt-use-193537421.html)
- [ASC archive](https://theasc.com/articles/deakins-blade-runner-2049); [ASC discussion](https://theasc.com/article/roger-deakins-asc-bsc-blade-runner-2049-discussion/); [80.lv Deus Ex](https://80.lv/articles/deus-ex-mankind-divided-building-prague-city-hub/); [80.lv Cyberpunk lighting](https://80.lv/articles/creating-lighting-and-environments-for-cyberpunk-2077/); [D&AD](https://www.dandad.org/work/annual-2021/behind-the-work/inside-the-visual-effects-that-created-a-dystopian-near-future-london); [Room 8](https://room8group.com/cases/runescape-dragonwilds-bringing-ashenfall-to-life/); [Jagex](https://www.jagex.com/news/jagex-announces-new-open-world-survival-game-runescape-dragonwilds); [Cook & Becker](https://www.cookandbecker.com/en/artwork/313/normandy-mass-effect-bioware.html); Godot docs: [fog](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/volumetric_fog.rst), [LightmapGI](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/global_illumination/using_lightmap_gi.rst), [environment](https://github.com/godotengine/godot-docs/blob/master/tutorials/3d/environment_and_post_processing.rst)
- [Ryan, Rigby & Przybylski 2006](https://www.rochester.edu/warner/lida/wp-content/uploads/2022/11/02bfe513dd59366750000000.pdf); [Deci, Koestner & Ryan 2001](https://www.selfdeterminationtheory.org/SDT/documents/2001_DeciKoestnerRyan.pdf); [Sailer & Homner 2020](https://opus.bibliothek.uni-augsburg.de/opus4/frontdoor/index/index/docId/109056); [summary page](https://gamification-research.org/2019/08/does-gamification-of-learning-work/); [Dunlosky et al. 2013](https://scholars.duke.edu/publication/954654); [Bjork & Bjork 2011](https://bjorklab.psych.ucla.edu/wp-content/uploads/sites/13/2016/04/EBjork_RBjork_2011.pdf); [Structural Learning](https://structural-learning.com/post/desirable-difficulties); [Zagal, Björk & Lewis 2013](https://gup.ub.gu.se/file/101018); [deceptive.design](https://www.deceptive.design/articles/dark-patterns-in-the-design-of-games); [Silverman & Barasch 2023](https://udspace.udel.edu/items/42ce576b-8e1f-429a-8541-e29e48dbcfbb/full); [UK Gov loot boxes 2022](https://www.gov.uk/government/calls-for-evidence/loot-boxes-in-video-games-call-for-evidence/outcome/government-response-to-the-call-for-evidence-on-loot-boxes-in-video-games); [Zendle & Cairns](https://committees.parliament.uk/writtenevidence/98535/html/); [Hanus](https://osu.academia.edu/MichaelHanus); [Baker, CMU](https://www.cs.cmu.edu/~rsbaker/gaming.html); [Hamlet DDA](https://users.cs.northwestern.edu/~hunicke/pubs/Hamlet.pdf); [U of Arizona 85% rule](https://news.arizona.edu/news/learning-optimized-when-we-fail-15-time); [Wilson et al. 2019](https://ideas.repec.org/a/nat/natcom/v10y2019i1d10.1038_s41467-019-12552-4.html); [flow summary (weak)](https://blog.linkingyourthinking.com/notes/conditions-of-flow)
