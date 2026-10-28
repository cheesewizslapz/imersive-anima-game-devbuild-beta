# Gathering interaction and object info — research

Date: 2026-10-27. Status: researched, untested in our engine. Not canon until Tyler picks.
Asked by: Tyler, after the pilot playtest ("hold E for 10 s" felt slow, silent, unrewarding; nothing in the game says what anything is).

Labels: **SOURCED** = I opened the page and it says this. **INFERRED** = my reasoning, or a page I could not open. Many wikis (Fandom, wiki.gg for Valheim and New World, Albion wiki, GW2 wiki, Zelda wikis) blocked the fetch tool. Claims about those games are marked INFERRED unless another opened page backs them.

---

## 0. The short version

1. Every game studied tells you **what a thing is before you touch it**: a name, a skill need and a colour. Ours tells you nothing. This is the biggest gap. (SOURCED: OSRS menu, WoW node colours, FFXIV target info.)
2. Good gathering gives feedback **many times per gather**, not once at the end. A swing sound, a chip, a shake, a number. (SOURCED for Valheim swings and Genshin hits; juice research below.)
3. Research says feedback must be **tied to success** and **readable**. Big flashy effects that are not tied to results can lower motivation. (SOURCED: Kao et al. study, 1,699 players.)
4. Holding a button for a long time is an accessibility problem. Xbox guidelines say avoid it or offer a toggle. (SOURCED: XAG 107.)
5. Our canon numbers (10 s, 3 yield, 15 XP, 5 min renewal) can stay. We can **split the 10 s into 3 swings, one item each**. Same time, same yield, three reward moments instead of one. (INFERRED design.)

## 1. Canon limits (what any option must respect)

- **Ch60:** Use is a remappable action, E by default, "hold the Use action", "one finite yield per deliberate hold", no unattended harvesting. The equipped tool is chosen automatically; a missing or wrong tool explains what is missing. Moving, combat, an ability press or opening UI cancels. **Gathering never replaces the selected enemy/focus.** Canonical times, yields and XP "remain unchanged".
- **Ch11 HUD:** one global hints switch hides unsolicited guidance; interaction targets, accessibility prompts and safety info stay on. Hints can be requested by hand. No forced trail of glowing footprints. Level-up popup names the real unlock.
- **Ch59:** original world-native names, with readable functional labels. Starter data already has them: the starter tree is **Thaelun** (wood, band 1), the starter ore is **Veyrite Ore** (`native_resource_names.json`). Each already has a short description we can use as examine text.

**Two possible canon tensions (for Tyler, not resolved here):**
- Tyler's "click it, small menu, click Chop" is a click, not a hold. Ch60 says hold. Options B and C below keep a hold as one path. Option A replaces the hold with click-to-start. This needs Tyler's call and an `OPEN-QUESTIONS.md` row.
- "Too slow" vs canon's 10 s. Splitting into 3 swings keeps the 10 s total. Changing the 10 s itself is a canon change.

---

## 2. Options for Tyler (pick one)

All three share the same base, which I recommend in any case:
- **Hover nameplate** over any gatherable: world-native name + functional label + skill line, coloured by whether you can gather it.
- **Examine** on every object: one or two lines of world text, from the existing description field.
- **3 swings per gather** (about 3.3 s each). Each swing: sound, chip particles, small tree shake or ore crack, a short hit-stop, and "+1 Thaelun Wood" with an XP tick. The third swing adds the yield toast. Then the node shows a depleted state (stump, cracked rock) and a renewal timer on examine.
- **Field Notes** (a herbarium / mineral book) that fills in when you first examine or gather something.
- **Starter hints** from the homestead mentor, in a small guide box, all under the one hints switch.

### Option A — Select, then a small action card (closest to Tyler's words)

Left-click a tree or ore. It becomes the **work target** (a separate slot from the enemy target, so the enemy frame never changes). A small card appears near the HUD.

```
 ┌─────────────────────────────────────┐
 │ Thaelun                  [Tree] Lv 1│
 │ Young growth · gives Thaelun Wood   │
 │ Woodcutting 1 ✓   Axe: Veyrite Axe ✓│
 │ Yield 3 · about 10 s · 15 XP        │
 │                                     │
 │  [ Chop  (E) ]   [ Examine ]  [ × ] │
 └─────────────────────────────────────┘
```

Click **Chop** or press E once. The character walks up if needed and does 3 swings. Walking away, combat or any ability cancels (ch60). If the axe is missing, the Chop button is grey and reads "Needs an equipped Axe — open Tools".

- **Pros:** exactly what Tyler asked for. Very clear for new players. Works with mouse, and with a controller (card buttons take focus). No long hold (good for XAG 107). Shows all info before you commit.
- **Cons:** changes ch60's "hold" rule into "click to start" — needs Tyler's decision. One more click per gather. A card can clutter the screen in a dense forest. Needs a guard against "click Chop on ten trees" automation (one gather per Chop, as ch60 wants).

### Option B — OSRS style: left-click does the top action, right-click lists all

Hover shows the nameplate. **Left-click = default action (Chop).** **Right-click = a short list menu.** E still works as the Use key.

```
 Hover:   Thaelun  ·  Tree  ·  Woodcutting 1        (white = can gather)

 Right-click:
 ┌───────────────────────────┐
 │ Chop        Thaelun       │  ← default, same as left-click
 │ Examine     Thaelun       │
 │ Mark on map Thaelun       │
 │ Cancel                    │
 └───────────────────────────┘
 Examine → chat/info line:
 "Pale segmented trunks under broad fan leaves. The young growth bends; the old giants are left alone."
```

- **Pros:** fastest once learned. A proven pattern (OSRS has used it for decades). The list grows naturally (Examine, Mark, later Plant, Tap sap). Small on screen.
- **Cons:** right-click on the world is already "deliberate right-click on an enemy = auto-attack" in ch39/ch60, so the menu must only open on gatherables and scenery, never enemies. Hidden for players who never right-click (hints must teach it). Controller needs a different path (hold a face button to open the list).

### Option C — Keep the canon hold, add the info and feedback around it

No new menu. Look at or hover a node: a nameplate and a prompt appear. Hold E: 3 swings with feedback. Press a second key (or click the nameplate) for Examine.

```
            Thaelun   [Tree · Woodcutting 1]
            Hold  E  Chop      ·   I  Examine
          ┌─────────────────────────────┐
 swing 1  │███████▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒▒│  +1 Thaelun Wood  +5 XP
          └─────────────────────────────┘
```

Add a setting "Gathering: hold / press once (toggle)" for accessibility.

- **Pros:** no canon change at all. Cheapest to build on the current pilot. Fits ch60's input rules as written.
- **Cons:** does not give Tyler the menu he asked for. Still a hold (needs the toggle setting to meet XAG 107). Info is smaller and easier to miss.

### My recommendation

**Option A for the main interaction, plus Option B's right-click list as the "expert" route later.** Reason: Tyler asked for it in plain words, it fixes the "no info" problem best, and it removes the long hold. The cost is one canon change (hold → select + Chop), which Tyler must approve and log. If Tyler wants zero canon change right now, Option C with the shared base is the safe fallback. All three keep the canon 10 s / 3 yield / 15 XP / 5 min numbers.

---

## 3. How other games do it (comparison)

Format: game — how you start — time/swings — feedback — depletion — what makes it work.

- **Old School RuneScape** — Click the tree; right-click gives "Chop down" and "Examine". The top menu entry is the left-click default (SOURCED, Choose Option page). Rolls for a log every 4 ticks; chance depends on tree, level and axe (SOURCED). Examples: Oak about 27 s, Magic about 3 min 54 s per tree (SOURCED). Regular tree gives one log, then a stump; respawn timers e.g. Oak 8.4 s (SOURCED). Examine on a tree: "One of the most common trees in Gielinor." (SOURCED). Satisfying because each log is a small win, the menu names everything, and target names are colour-coded by type (SOURCED: scenery cyan, NPCs yellow, items orange).
- **World of Warcraft** — Right-click the herb or ore node (SOURCED). A short cast, then a loot window (SOURCED: "loot window opens", Mining page). Cast time not confirmed; one forum post says about 3.2 s (INFERRED, unverified). Node colour shows if you can gather and how likely a skill-up is: red can't, orange always, yellow probably, green probably not, gray never (SOURCED). Find Minerals shows nodes on the minimap (SOURCED). Since patch 3.0.8 one attempt takes everything; nodes despawn a minute after mining (SOURCED). Works because the tooltip answers "can I?" and "is it worth it?" before you click.
- **FFXIV** — Target a gathering point and you see which items it can give (SOURCED). You select one item from the list to gather; success is based on gathering rating; a node has a fixed number of attempts, used whether you succeed or fail (SOURCED). A gathering log records which places give which items (SOURCED). Abilities spend GP to boost yield or attempts (SOURCED). Works because you choose, and the chance is visible.
- **New World** — Equip the axe, walk to a tree, press E (SOURCED via search snippet of a guide; I could not open the page — treat as INFERRED). Tools must be equipped; higher tools gather faster (SOURCED, Fextralife). Gathering can unlock detecting nearby resources (SOURCED). Big trees have long respawns (INFERRED, snippet).
- **Albion Online** — Click the resource (INFERRED). Tool tier sets what you can gather; one tier above is much slower (SOURCED via Albion Database snippet / guide). Nodes have charges and refill over time (INFERRED from guide snippets). Gatherer gear raises yield (SOURCED, albionmarket guide). Works because tiers and risk zones make each node a choice.
- **Black Desert** — Each gather costs Energy, which regenerates 1 per 3 minutes (SOURCED). Each material needs a matching tool; tools lose durability (SOURCED). Example gather: milking takes about 16 s on average (SOURCED). Mastery raises drop amount and chance (SOURCED). Key used not confirmed (INFERRED: R).
- **Guild Wars 2** — Hold Ctrl to highlight nodes (SOURCED, Jerich guide). Tools are equipped by right-click; limited charges in the old guide (SOURCED, beta-era). Everyone can gather the same node; the refresh timer is personal (SOURCED). Works because there is no competition for nodes — like our canon "personal per-character depletion".
- **Valheim** — Swing the axe at the trunk; each hit that connects highlights the trunk (SOURCED, allthings.how). Too weak a tool gets a "too hard" message (SOURCED). The tree falls with physics and can hurt you; the log breaks into segments before dropping wood (SOURCED). Works because the falling tree is a spectacle and each swing visibly changes the tree.
- **Genshin Impact** — Hit a tree with a sword, claymore or polearm; bows and catalysts do nothing (SOURCED). About 3–5 wood per tree (SOURCED). Wood types have region names like Sandbearer, Yumemiru, Adhigama (SOURCED) — a good model for world-native but readable names ("Sandbearer Wood").

**Pattern across all nine (INFERRED):**
- Info first: name, skill need, colour (OSRS, WoW, FFXIV).
- Many small rewards beat one big wait: per-roll logs (OSRS), per-hit (Valheim, Genshin).
- Tool rules are explained, not silent: "too hard" (Valheim), red node (WoW).
- Depletion is visible: stump (OSRS), felled trunk (Valheim), node vanishes (WoW).

## 4. Object information

- **Examine text** (OSRS): almost anything can be examined; text goes to chat and does not change game state (SOURCED). Two trees can be told apart by examine text and minimap icon (SOURCED).
- **Colour-coded tooltips** (WoW): difficulty and reward chance in one colour (SOURCED).
- **Target info** (FFXIV): targeting a point lists its items (SOURCED).
- **Discovery book**: FFXIV's gathering log records places and items (SOURCED). Zelda's Hyrule Compendium fills in by photographing things (search snippets only; INFERRED).
- **Readable native names**: Genshin pairs an invented name with a plain noun ("Sandbearer Wood") (SOURCED list of names). Our version: **Thaelun** (name) + "Tree · Woodcutting 1" (functional label) + "gives Thaelun Wood". The old Earth label (River Willow) never appears in game (ch59).

**Proposed Field Notes entry (INFERRED design):**
```
 FIELD NOTES › Wood › Thaelun                     ★ discovered
 Pale segmented trunks under broad fan leaves.
 Skill: Woodcutting 1   Tool: Axe (any band)
 Gives: Thaelun Wood ×3 per gather · 15 XP
 Regrows: about 5 minutes (only the young growth is cut)
 Found: homestead edge, floodplain woods
 Used in: [recipes link]
```
Unknown things show "??? — examine or gather to learn more", which also feeds curiosity (see section 6).

## 5. Context menus and selection in 3D

- **List menus** (OSRS): default on top, action + coloured target name (SOURCED). Easy to extend.
- **Radial (pie) menus**: research summaries say pie menus are faster with fewer errors than lists in the 1988 Callahan study (search snippets only; the study page did not load — INFERRED). Better on a controller stick; worse for long lists.
- **Accessibility** (SOURCED, XAG 107): avoid long button holds; offer toggles; allow remapping of every control; update hints and tutorials to show the remapped key.
- **For us (INFERRED):** mouse = click to select, card or list for actions. Controller = auto-focus the nearest gatherable in front, face button to act, hold a button for a small radial (Chop / Examine / Mark). Show the bound key, not a hard-coded "E".

## 6. Reward feel (juice)

- Juice is layered animation and audio on top of working mechanics: easing, particles, short hit-pauses, clear loud gameplay sounds (SOURCED, Game Developer, Lovato).
- Build solid gameplay first; overused juice wastes time and annoys (SOURCED, same).
- Hit stop, sound coherence and camera control most strongly shape "impact feel"; missing any one hurts (SOURCED, arXiv 2208.06155).
- In a 1,699-player experiment, amplified feedback alone lowered motivation; feedback tied to success raised it; curiosity was the strongest enjoyment predictor (SOURCED, Kao et al.).

**What this means for us (INFERRED):**
- Every swing gets the same three: sound, chip particles, a 60–80 ms hit-stop. Keep it modest.
- The bigger moment is reserved for real success: the item lands (+1 icon flies to the bag), XP ticks, and on the 3rd swing a toast "Thaelun Wood ×3".
- Rare surprise: a small chance of a bonus item (like FFXIV's Gatherer's Boon) feeds curiosity. Needs Tyler and balance review; not canon yet.
- First-time discovery: "New entry in Field Notes" toast. Curiosity is the strongest driver in the study.

## 7. Guide and hints from the start (fits ch11)

- OSRS Tutorial Island: an instruction box top-left; if you get stuck, the next action is hinted after a short delay; a 2025 update added soft yellow highlights on key objects (SOURCED).
- **For us (INFERRED):** the homestead mentor gives the first axe and asks you to cut one Thaelun. A small guide box says "Click the Thaelun tree, then Chop." If idle for ~20 s, a soft outline appears on the nearest tree. All of this sits under the one global hints switch. No glowing footprint trail. A "?" button (or key) asks for a hint any time. Interaction outlines and safety warnings stay on even with hints off, as ch11 says.

## 8. Next steps (if Tyler picks)

1. Tyler picks A, B or C. Log the pick in `studio/DECISION-LOG.md`; if A or B, add the hold→click change to `OPEN-QUESTIONS.md` first.
2. Greybox in the pilot: nameplate + card/menu + 3-swing split + stump state, with stand-in sounds and particles. Labelled stand-ins.
3. Playtest with Tyler; tune swing length and hit-stop.
4. Field Notes and starter hints after the core feels right.

---

## Sources (pages actually opened)

- OSRS Wiki, Woodcutting — https://oldschool.runescape.wiki/w/Woodcutting
- OSRS Wiki, Examine — https://oldschool.runescape.wiki/w/Examine
- OSRS Wiki, Choose Option — https://oldschool.runescape.wiki/w/Choose_Option
- OSRS Wiki, Tree — https://oldschool.runescape.wiki/w/Tree
- OSRS Wiki, Tutorial Island — https://oldschool.runescape.wiki/w/Tutorial_Island
- Warcraft Wiki, Herbalism — https://warcraft.wiki.gg/wiki/Herbalism
- Warcraft Wiki, Mining — https://warcraft.wiki.gg/wiki/Mining
- Warcraft Wiki, Herb Gathering — https://warcraft.wiki.gg/wiki/Herb_Gathering
- FFXIV official Botanist guide — https://na.finalfantasyxiv.com/crafting_gathering_guide/botanist/
- Console Games Wiki, Gathering — https://ffxiv.consolegameswiki.com/wiki/Gathering
- Console Games Wiki, Mining — https://ffxiv.consolegameswiki.com/wiki/Mining
- New World Fextralife wiki, Gathering — https://newworld.wiki.fextralife.com/Gathering
- Albion Market, Gathering Guide — https://www.albionmarket.gg/guides/albion-gathering-guide
- Black Desert Foundry, Energy Guide — https://www.blackdesertfoundry.com/energy-guide
- Black Desert Foundry, Gathering Guide — https://www.blackdesertfoundry.com/gathering-guide/
- Gaiscioch, Jerich's GW2 Gathering guide — https://gaiscioch.com/lore/jerichs_guildwars_2_crafting_guide_part_4_gathering_explained_more_than_just_nodes.html
- All Things How, Valheim birch and oak — https://allthings.how/valheim-how-to-get-fine-wood-birch-and-oak-trees/
- GameWith, Genshin wood — https://gamewith.net/genshin-impact/article/show/28040
- Game Developer, Squeezing more juice out of your game design — https://www.gamedeveloper.com/design/squeezing-more-juice-out-of-your-game-design-
- Kao et al., How does juicy game feedback motivate? — https://spiral.imperial.ac.uk/entities/publication/253c32f5-d124-4a23-88b5-9aaaf114608d
- What Features Influence Impact Feel? (arXiv 2208.06155) — https://arxiv.org/abs/2208.06155v1
- Xbox Accessibility Guideline 107 (Input) — https://devdocs.xbox.com/build/game-principles/accessibility/xag-deep-dives/xag-107-input.md

Search-snippet only (not opened, used only for INFERRED lines): Albion Database, New World logging guides, WoW forum cast-time post, Callahan pie-menu study, Zelda Compendium pages.
