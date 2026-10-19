# Decision memo: the 11 open design contradictions — 2026-10-19

Author: lead designer agent. Status: **awaiting Tyler**. Nothing below is decided until Tyler says so.
Skill used: `.claude/skills/decision-memo`. One combined memo instead of eleven files, to keep cost low; split it if you prefer.

## Headline finding
Most of the 11 are **not open in the newest documents**. In 8 of them, a later dated Tyler decision already exists, and the "contradiction" is old proposals (mostly Claude Proposal B, `docs/claude-ai-docs/Claudes_Deep_Build_levels_1_to_100.md`) that were never marked as superseded. For those, the cheap fix is: Tyler confirms → we label the old text "superseded" → the item closes. Three items (9 avatar, 10 loot, 11 dragon/demon) have a real choice in them.

Plain-English terms: **canon** = the official current version of the story/rules. **Superseded** = replaced by a newer decision; kept only as history.

## Files read
`AGENTS.md`, `STATUS.md`, `OPEN-QUESTIONS.md`, `studio/LESSONS.md`, `studio/QUICK-CONTEXT.md`, `studio/DECISION-LOG.md`; design chapters 00, 10, 13, 36, 49, 59; `sources/2026-10-16-Mechanics-Review-Decisions.md`, `sources/2026-10-16-Mechanics-and-Features-Inventory.md`. Other quotes come from GitHub code-search snippets (file named on each line); those files were not read in full.

---

## 1. Class roster
- **Old:** six classes, each with three specialisations: Warrior, Ninja, Mage, Ranger, Warden, Wildcaller (Proposal B §5; Inventory CH07: "Proposal. The full eighteen-spec commitment has not been selected").
- **Newer:** "Tyler liked the seven explained class concepts … Warrior, Ninja, Anima Weaver, Ranger, Warden, Wildcaller and Artificer … This supersedes … Claude's older six-class/eighteen-spec roster" (Mechanics-Review-Decisions, *Starting class lineup*). Chapters 36 and 59 both use seven classes.
- **Options:** A) confirm seven (no cost; the design data already uses seven). B) go back to six plus 18 specialisations (rewrites 168 techniques and 196 tree nodes; large cost).
- **Recommend A.** It is already your latest word, and all the design data is built on it. I'd change my mind only if you want specialisations back, and those could be added on top of seven later.

## 2. Skill count: 9 vs 14 vs 17
- **9:** the prototype game data, `game/data/skills/adventure_skills.json` (Woodcutting, Fishing, Mining, Foraging, Attack, Strength, Defence, Magic, Ranged) (Inventory PR03: "not the final balance").
- **14:** Proposal B's profession list (Inventory §5: "a useful review menu, not a settled launch roster").
- **17:** the class-and-skills base lock, `sources/2026-10-16-Class-and-Skills-Base-Lock.md` (Inventory header: "supersedes older roster"; ch. 36: "All seventeen general skills have one hundred level entries").
- **Options:** A) confirm 17 for design. The live game's 9 become a known gap that gets migrated when skills are built. B) cut to fewer skills for the first playable only, keeping 17 as the target.
- **Recommend A, with B as a build-order choice.** The pilot only needs gathering skills now. **Lock-in risk:** the game's 1–99 curve and its combat skills (Attack, Strength, etc.) don't match the design's class level plus 1–100 general skills. Migrating save data later is a real cost, so record this gap in `game/` before skills get any deeper.

## 3. Level cap: 100 vs 200
- **200:** Proposal B: "a level cap of 200, built in from day one" (`Claudes_Deep_Build_levels_1_to_100.md` §1).
- **100:** Inventory PR01: "A proposal's level-200 cap is not adopted." Chapter 59: "progression through level 100."
- **Options:** A) cap at 100 for Arc One; store XP in a number type wide enough for a later raise (cheap insurance). B) cap at 200 now (needs content and balance for 100 levels that have no story).
- **Recommend A.** **Lock-in note:** archived research (`docs-archive/research/2026-10-12-mmorpg-build-research.md`) warns that the old draft XP curve overflows a 32-bit whole number near level 200, so any future raise must use 64-bit storage or a gentler curve.

## 4. Companion rules
- **Older:** a one-active-companion recommendation (named as replaced in Mechanics-Review-Decisions).
- **Newer:** "Tyler approved **up to two active companions at once**" (Mechanics-Review-Decisions, *Companion capacity*). Chapters 13 and 36 match ("Two active companions … Skill work does not secretly add a third follower"; mounts don't count as a third).
- **Apparent conflict that isn't one:** chapter 17 builds the first slice with "one companion". That is a build-order choice, not a rule.
- **Recommend:** confirm two active companions, and label chapter 17's "one companion" as first-slice scope only.

## 5. Weapon gems
- **Older:** "Higher-tier armour sockets and gems; weapon decorations … whether decorations are cosmetic or functional need decisions" (Inventory EQ04, from the 2026-10-13 draft lock).
- **Newer:** "anything added to a weapon, including gems … should improve gameplay … His inclusion of gems supersedes treating the older armour-gems/weapon-decorations distinction as a blanket prohibition … Installed additions are reusable" (Mechanics-Review-Decisions, *Equipment customization*). Chapter 36 matches.
- **Recommend:** confirm functional, freely swappable weapon gems. **Balance risk to watch:** free swapping plus fusion (ch. 13) can let players stack the best gems with no cost to changing. Chapter 13 already caps fusion at "stronger value, not the sum". Check gems the same way in the first balance pass.

## 6. Investigation gate: level 20 vs 40
- **20:** `sources/2026-10-16-Arc-One-Story-Recommendation.md`: "A paid investigation around level twenty."
- **40:** Story-Continuity-Audit: "This supersedes the earlier level-twenty investigation start." The level-40 start is repeated in chapters 01, 08, 25 and 41 and in `build_campaign.py` ("the job starts at forty, not twenty").
- **Knock-on effect already found:** Inventory conflict #4 notes that the old plan, where the level-20 investigation paid for your first mount, no longer works. Mount affordability needs another money source.
- **Recommend:** confirm 40. Add "first-mount affordability at level 20" as its own open question if it isn't solved already. I didn't check the economy chapters.

## 7. Peace length: 100 vs 500 years
- **100:** older text, e.g. a helper prompt that lists "the hundred years of peace" as locked lore (`sim/chat-and-docs/helper-reports/2026-10-14T0953-ae78a5a2.md`).
- **500:** `docs/claude-ai-docs/2026-10-13_Draft_Lock_Session.md`: "about 500 years ago, not 100 … read five hundred years". Also World-Timeline, Story-Continuity-Review and Narrative Recommendations.
- **Recommend:** confirm 500. A text search for leftover "hundred years of peace" wording is a cheap cleanup task.

## 8. Ending
- **Old (Proposal B):** "at level 100 helps reseal the volcano. Whether Salarn can ever be made whole is left open."
- **Current:** "Ashkarath escapes fully, Salarn's soul halves reunite and break free of chaos, Mother and the coalition create the opening, and the player delivers the killing strike" (ch. 36, "The chosen ending is unchanged"). The same ending appears in World-Timeline and the Inventory header.
- **Open sub-question (real):** Inventory QU12 and conflict #12 ask how a dead final villain fits with repeatable content and players at different chapters in a shared world. That isn't settled.
- **Recommend:** confirm the killing-strike ending. Open a new, narrower question about how the ending is presented in a shared world (options: per-player story phases, or a world-wide event).

## 9. Avatar: alien vs orange warrior (a real choice)
- **Alien:** "The approved Avatar V1 turnaround is the visual authority" (`docs/handoffs/2026-10-11-codex-for-claude/Immersive_Anima_Claude_Handoff.md`). That is an alien field researcher with a symbiote holster and a portal gun (`Avatar_V1_Master_Prompt.md`). It belongs to the older garage/hub era.
- **Orange warrior:** "The orange Warrior remains Tyler's personal character and benchmark" (ch. 13). "His orange warrior remains his personal character rather than the universal starting template" (Mechanics-Review-Decisions, CH01). The live game ships `warrior_orange` assets.
- **What still needs settling:** which reference the **pilot's representative character** should match. Chapter 59 asks for "one representative character", and the pilot currently uses a grey reference body. Also whether Avatar V1 still has any role.
- **Options:**
  - A) The orange warrior is the pilot character and quality benchmark; Avatar V1 is retired to history. Cheapest: assets and animations already exist in `game/`.
  - B) Make a fresh representative of a playable people (e.g. a human from the creator presets). Closer to what players will actually see, but a new character costs real art time.
  - C) Bring Avatar V1 back as an owner-only hub character. Out of current scope.
- **Recommend A for the pilot.** It reuses rigged, animated work and matches your own "benchmark" wording. Plan B for when the character creator gets built. I'd change my mind if the warrior's proportions don't fit the pilot's doors and furniture scale. Measure that in Godot; untested.

## 10. Loot baseline reference (partly a real choice)
- **WoW:** "Tyler asked to look at World of Warcraft's loot distribution and copy its approach … personal allocation for dungeon/public PvE, group Need/appearance/Greed/Pass rolls for organized raid-format …" (Mechanics-Review-Decisions, *Open-world and social foundation*).
- **Diablo IV:** "Keep rarity, tier and equip level visually distinct. Use a small readable affix vocabulary" (ch. 10). An affix is a bonus stat line on an item.
- **Older:** six loot tiers, pity at 40/90 rolls, mimic chests (`docs-archive/research/2026-10-12-world-look-and-dungeons.md`). Pity means a guaranteed good drop after many bad ones.
- **Assessment:** WoW and Diablo IV answer different questions. WoW covers **who gets** a drop; Diablo IV covers **what an item is**. They don't actually conflict. The 2026-10-12 tiers and pity are archived and conflict with neither until adopted.
- **Options:** A) adopt the split: WoW for distribution, Diablo IV for item structure, and the pity rule as an optional proposal. B) choose a single reference for everything.
- **Recommend A.** Separately, decide whether bad-luck protection (pity) is wanted.

## 11. Dragon and demon sources (real; two parts)
**a) Models.**
- Chapter 36: the dragon "must preserve the user's supplied mockup"; the demon "begins from the existing mask and … Bleach inspiration"; source files "were not inspected".
- Chapter 59: "The demon must use Warrior Orange's actual `arm_warrior_skullmask` mesh; invented replacement horns were rejected."
- `publish_review.py` (ch. 54 status text): both current study exports "have no skins or animation clips".
- Assessment: the sources mostly agree on direction. The gap is that no document names the authoritative source file for each creature, and the current exports aren't game-ready.

**b) Lore of the peoples tied to them.**
- Chapter 59: "Dragonites: Anima-transformed elves … not its biological offspring."
- History draft: "Dragonites and orcs emerge through the respective releases"; orcs come from "a cruel human warband caught in the demon-side release."
- Proposal C: "two warrior clans sworn to guard Salarn's shrines."
- These disagree about who the Dragonites were before the split (elves, or a shrine-guard clan), and whether that matters for orcs.

**Options:**
- a) Name one source file per creature in a tracked register. This is cheap paperwork, but needs Tyler or the creature-chat owner to point at the files.
- b1) Adopt chapter 59: Dragonites were elves, orcs a human warband. Proposal C is superseded.
- b2) Adopt Proposal C's clans.
- b3) Mix them: elven shrine-guards.

**Recommend a) plus b1.** Chapter 59 is the newest handoff and agrees with the history draft. Proposal C was never approved. Ancestry drives character-creator bodies and dialogue, so settle this before either is built.

---

## What Tyler needs to do
Reply per item: **confirm** (I mark the old text superseded), **choose** (give the letter), or **discuss**. Suggested shortcut: "confirm 1–8, choose 9A, 10A, 11 a+b1".

## After Tyler decides (not done yet)
- One line per decision in `studio/DECISION-LOG.md`.
- Superseded notes added at the top of the old sources (Proposal B, Arc-One recommendation, etc.). These are notes, not deletions.
- Each item removed from `OPEN-QUESTIONS.md`. New narrower questions added: first-mount affordability (from 6), the ending in a shared world (from 8), and the skill-data migration in `game/` (from 2).
