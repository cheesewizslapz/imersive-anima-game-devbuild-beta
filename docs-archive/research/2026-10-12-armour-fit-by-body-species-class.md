# Armour that fits the character: research and proposed rules (rfit, Oct 12, 2026)

**Tyler's ask (5:39 pm):** armour should be character-specific. A saved character only gets gear for their gender, race, class, or anything else that matters. Make it accurate and fun.
**Status:** research and proposals only. Nothing in the game was edited. Nothing here is adopted until Tyler says yes.

**Tags used:** **[S]** = a source I read (link given). **[S-snippet]** = from a search-result summary, page not opened (so weaker). **[inference]** = my own reasoning, no source tested it.

---

## 0. The short answer (read this if nothing else)

1. **Separate three questions that games usually blur together.**
   - *Which cut does it look right in?* (the body-shape question, today's "male/female")
   - *Which body can physically wear it?* (tails, horns, claws, size)
   - *Who may use it?* (class, or one named hero)
   The games that feel good keep these apart. The ones that annoy players mix them, so a cosmetic question becomes a "you can't" wall.
2. **Name the shape question "cut", not gender.** Baldur's Gate 3 and Cyberpunk 2077 both moved to "body type" and kept gender identity as a separate, voice-and-pronoun choice. Monster Hunter Wilds dropped its armour gender lock in the same spirit. Our data can hold `fem` / `masc` / `neutral` as *cuts* and never touch pronouns.
3. **Hard locks should be rare and physical.** The best-liked systems lock looks only when a body truly cannot wear a piece, or when a set belongs to one hero or one people. "You are the wrong class for this look" is the lock players resent most. Where we have a class idea, use it to *filter and favour* (smart loot, "For you" tab), not to forbid.
4. **Never make 32 versions of every piece.** The cheapest working pattern is a few *body plans* (about 5 for our roster), one shell-style fit per plan, and a separate male/female art version only for pieces whose shape really changes (chest, legs). Helmets, gloves, boots, capes and rings stay unisex.
5. **The Gear tab shows what the character can wear. The Bag shows everything.** An item for someone else gets a small "For Valka" tag and two buttons: *Send to stash* and *Learn its look* (turns it into an appearance unlock). Nothing is ever just refused or destroyed.
6. **First build costs nothing on the GPU:** do the data fields, character tags, filter and "why not" messages using the pictures we already have (chunk R1 in §4).

---

## 1. What I found in the local files (checked, not assumed)

| Thing | What is really there |
|---|---|
| Character records (`wk_char/proj/data/characters/*.json`) | **No `species` or `class` field exists yet.** Fields are `title`, `tags` (`playable`, `hero`), `height_m`, `weapons`, `stats`, `element` and so on. Korvax = "Lizard warrior, axe berserker", 2.05 m. Gorran = "Giant, raid colossus", 8.0 m. Drak is 1.9 m. So the tags I propose in §3.2 are all **new**. |
| Cut-outs (`xa/build/cutouts`) | 32 bodies, drawn on team sheets. Wide spread: slim long-legged people, armoured bruisers, lizard folk with tails (Razh, Szyra, Krekk have visible tails in their side views), a frog (Pip), a crab (Keg), a moth (Bellwether), a jellyfish-haired mage (Luma), a dwarf-like mage (Borin). **Most are drawn already wearing armour.** |
| Gear data (`data/gear/items.json`, `slots.json`) | 30 item records: 9 main hand, 3 off hand, 4 feet, 3 back, 3 movement, 4 trinket, 2 chest, 1 hands, 1 head. `fit` is `{}` on all. Slots: head, chest, hands, legs, feet, back, 2 hands, movement, 2 trinkets. **There is no shoulder, waist or wrist slot.** |
| `gear.gd` | Weapons with a 3D file attach to the hand bone and are sized by `grip.made_for_height_m`. Armour is "picture only, 3D later". `fits()` only checks "item slot is accepted by this slot". Nothing checks the character. |
| Tyler's new art (`assets_1012/icons/armour_b`, 9 pieces) | cosmic chest (spiky, flowing, feminine-leaning cut), ember gauntlet, feather mantle, leaf pauldron, leather bracer, star ring, trail boots, wanderer sash, winged helm. **Three of the nine (pauldron, sash, bracer) have no slot** in `slots.json`. The mantle is a "back" piece or a shoulder piece: needs a decision. |
| Fit tools (`hy_fit`, `weapons_fit`) | Paints a Hunyuan3D shape from the cut-out pictures, rigs it to the shared 65-bone skeleton, ~80 s per body on the test stand-in. The weapon fit tool already attaches pieces to bones and scales by size. **No armour-shell fitting exists.** |

**Implication [inference]:** because the 32 bodies are painted *wearing* armour, "swap the armour" cannot mean "replace the armour that's baked into the body texture" without a plan. §3 gives one.

---

## 2. Findings from games

### 2.1 Gender and body type

| Game | What it does | How it's made | What players say | Source |
|---|---|---|---|---|
| **Guild Wars 2** | Each armour set comes in light, medium and heavy. Galleries are listed **per race and per gender**, with separate models. Looks stay the same across weights apart from small details. | Separate models per race/gender; the community wiki is the main record. | A Steam thread asks why medium and light classes can't wear heavy skins and notes it is purely visual. | [GW2 Armor set](https://wiki.guildwars2.com/wiki/Armor_set), [Wardrobe](https://wiki.guildwars2.com/wiki/Wardrobe) (skins must match your armour class), [Steam thread](https://steamcommunity.com/app/1284210/discussions/0/3789254504557306691) [S-snippet] |
| **Baldur's Gate 3** | Body type is its own choice: **four options** for elves, drow, half-elves, humans and tieflings, **two** for all other races. It can't be changed later. Gender identity is a separate option that only changes how people address you. | One body-type number per character; armour meshes exist per body type (mod authors say not every race and type gets every armour correction). | Mod authors release outfits "for body type 1" first and "body type 2" separately: players clearly feel the split. | [BG3 wiki: character creation](https://bg3.wiki/wiki/Character_creation), [Nexus mod](https://www.nexusmods.com/baldursgate3/mods/6977) [S-snippet] |
| **Cyberpunk 2077** | Dropped "male or female" for a body type; voice picked separately. | Not stated. | A reviewer found it incomplete (a stubble rule still tied to one model). | [Checkpoint Gaming](https://checkpointgaming.net/news/2019/08/cyberpunk-2077-lets-you-choose-body-type-not-gender/) [S-snippet] (page itself blocked, 403) |
| **Monster Hunter Wilds** | Armour is **no longer gender-locked**: any hunter can craft the male or female version of any set, or mix pieces. The two versions have identical stats. A cosmetic "layered armour" lets you show any set over your stats. | Two art versions per piece (so art cost stays doubled), unlocked separately. | Presented as freer self-expression; Capcom's own reason isn't quoted. | [Shacknews](https://www.shacknews.com/article/141079/monster-hunter-wilds-genderlock-armor), [GamingBolt](https://gamingbolt.com/monster-hunter-wilds-director-confirms-layered-armor-no-pay-to-win-elements/amp) [S-snippet] |
| **Dragon Age: The Veilguard** | BioWare said "all armor and clothing options will scale and mesh to any body type" (a pre-release claim). | Automatic scale-and-mesh. | Not checked against the shipped game. | [VGC preview](https://www.videogameschronicle.com/features/preview-dragon-age-the-veilguard-could-be-bioware-back-at-its-best) [S] |
| **Dragon's Dogma 2** | Armour bends to the body's size; no separate male/female models. | One mesh that warps. | Heavy armour can look distorted on very muscular builds. | [Laptop Mag](https://laptopmag.com/gaming/i-hate-dragons-dogma-2s-character-creator-and-its-not-for-the-reason-you-think) [S-snippet] |
| **Elden Ring** | Any class wears any armour, and one shape serves both sexes. | One shape; the class picks only your starting kit. | Players say "fashion" is the main reason to choose pieces. | [Acoup](https://acoup.blog/2022/04/08/fireside-friday-april-8-2022/), Steam threads [S-snippet]. No FromSoftware statement found. |

**How the two main methods work (practitioners, not a studio source):**
- *Separate meshes per piece*, each tied to a bone: the usual way for swappable gear; the pain is testing every combination, which "is why a lot of games opt to do material swaps" ([Polycount](https://polycount.com/discussion/comment/1296033)) [S-snippet].
- *Shape keys* (blend shapes, sliders that bend a mesh): clothing needs **its own** shape keys matching the body, or it breaks when the body changes ([Godot Forums](https://godotforums.org/d/29008-3d-character-creator-ingame-workflow/21)) [S-snippet]. One jMonkeyEngine developer found that swapping deformable armour only works when both pieces have similar dimensions ([jME hub](https://hub.jmonkeyengine.org/t/how-to-change-a-mesh-through-an-another-but-leave-the-same-attachment-to-bones/48362)) [S-snippet].
- **[inference]** We already have a third option those posts don't cover: every body has the same 65-bone skeleton, scaled per body. A piece fitted once can be *re-skinned* onto another body from the same skeleton cheaply. That is the core of §3.

**Players and "bikini armour":**
- Evidence is mostly forums and opinion, no big survey. A small self-selected PickFu poll: the least sexualised option won, picked by 93.8% of female and 48.8% of male voters ([PickFu](https://pickfu.com/blog/sexualization-in-games)) [S-snippet].
- A Guild Wars feedback proposal asks for an **optional, off-by-default personal filter** because tastes split into camps ([GW wiki feedback](https://wiki.guildwars.com/wiki/Feedback:User/Talduras/Solving_the_Armor_Aesthetics_Divide)) [S-snippet]. A WoW forum thread has female players asking for *more* revealing options, and replies note tastes differ ([Blizzard forums](https://us.forums.blizzard.com/en/wow/t/bikini-armor/2267346)) [S-snippet].
- Lords of the Fallen 2 added full-coverage female sets after requests; an opinion piece says reception was positive, with no data ([Two Average Gamers](https://www.twoaveragegamers.com/lords-of-the-fallen-2s-new-armor-sets-show-what-fan-feedback-actually-looks-like/)) [S]. A commenter notes revealing armour is a long-standing, successful standard in Korean MMOs [S-snippet].
- **Reading:** nobody is asking for *one* answer. The pattern that works: both cuts exist, any player can wear either, and nobody is forced into one look. That matches the "cut, not gender" rule.

### 2.2 Race and species fit

| Case | What happens | Source |
|---|---|---|
| **FFXIV Viera and Hrothgar (big ears, lion faces)** | The developers made a large amount of headgear **unusable** for both races at launch (2019) to avoid clipping. It remained unfixed years later. Producer Yoshida: "We are working hard to change the specifications of Viera and Hrothgar's head equipment, so please wait!" Players want the whole wardrobe. | [Inverse](https://www.inverse.com/gaming/final-fantasy-xiv-viera-and-hrothgar-headgear-fix-is-long-overdue) [S] |
| **FFXIV shared models** | Forum users describe gear models grouped by height and build (one says five groups, another says three models per piece); the accounts disagree. Tails and horns clip through many outfits; Lalafell (very small) arms clip. | [Square Enix forum](https://forum.square-enix.com/ffxiv/threads/354862-I-understand-clipping-exist-but-in-sets-too-Read-on) [S-snippet, community, conflicting] |
| **WoW transmog on odd bodies** | Mechagnomes can't transmog feet, wrists or hands. Dracthyr (dragon people) can transmog only shoulders, belt and weapons in their normal form (forum players guess the second "visage" form exists to dodge adapting gear to their skeleton). Hooved or pawed races can transmog boots, but the boot is usually clipped to show the foot. | [Warcraft Wiki: transmogrification](https://warcraft.wiki.gg/wiki/Transmogrification) [S] (page flags itself as outdated); [Blizzard forum](https://us.forums.blizzard.com/en/wow/t/dracthyr-and-beating-a-dead-horse/2111263) [S-snippet] |
| **Morrowind and Skyrim beast races** | Morrowind: beast races couldn't wear boots or helmets (forum explanation: head and leg shape). Skyrim mods show the fix pattern: three versions of one helmet and chest, one for each beast race and one for everyone else. | [Steam](https://steamcommunity.com/app/22320/discussions/0/133261907134154255), [Lunar Guard mod](https://www.nexusmods.com/skyrim/mods/16976) [S-snippet] |
| **WoW heritage armour** | One cosmetic set **unique to each race**, earned at level 50 by a short racial quest line, wearable on any armour type, unlocked for the whole account. Dracthyr are the only race without one. | [Warcraft Wiki: heritage armor](https://warcraft.wiki.gg/wiki/Heritage_armor) [S] |
| **GW2 cultural armour** | Race-restricted sets (nine per race). Any character can *buy* another race's pieces but may not be able to equip them. | [GW2 Racial armor](https://wiki.guildwars2.com/wiki/Racial_armor) [S] |
| **Hiding helmets** | BG3 has three settings per helm: Show / Hide during dialogue / Hide. A hidden helm still gives its benefits. WoW makes hiding free. | [GGRecon](https://ggrecon.com/guides/baldurs-gate-3-hide-helmet) [S-snippet]; WoW wiki above [S] |

**Lessons:**
- **Blocking a whole body from a piece is the thing players grumble about longest** (Viera years later; Dracthyr forum megathreads). [inference from the sources above]. If a body can't wear a piece, give it *its own alternative* instead of nothing.
- Per-race meshes are the highest-quality route and the highest-cost one: mod authors and fan lists show the work piling up.
- **"Hides" rules are small and cheap when written as data.** Hair, ear tips, horn tips and tail base are four switches per piece. I found no source that states a general rule like "helmets hide hair but not horns"; that rule is our own design **[inference]**.

### 2.3 Class restrictions

| Model | Examples | Feels good | Feels bad |
|---|---|---|---|
| **Weight classes (cloth, leather, mail, plate) as a hard rule** | WoW: you can only transmog armour of your class's armour type ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Transmogrification) [S]). GW2: a skin must match your profession's armour class ([GW2 Wardrobe](https://wiki.guildwars2.com/wiki/Wardrobe) [S]). | Clear class fantasy at a glance. | Looks locked for no physical reason; players ask why. |
| **Anyone wears anything** | Elden Ring (class sets your start only) [S-snippet]. | Pure fashion, no dead loot. | Class identity must come from somewhere else. |
| **Loot filtered for your class** | Diablo 3 "Smart Loot": takes your class into account and stops items rolling stats useless to your class; the community wiki says about 85% of drops are usable for you (a forum post) / 15% for a random other class (the wiki). Not official numbers. Goal stated by Kevin Martens: make the best way to play the most fun way. | Loot is for you; fewer dead drops. | Blizzard never published exact rates ([Diablo Wiki: Loot 2.0](https://diablo.fandom.com/wiki/Loot_2.0), [GameWatcher](https://www.gamewatcher.com/2013-30-08-diablo-iii-s-new-loot-system-to-cut-the-legs-out-from-the-auction-house)) [S-snippet] |
| **Appearance unlock from gear you can't use** | WoW: right-click or vendor an item your class can't use to collect its look. Diablo 4: you get a new look by **salvaging** gear; shop looks work on all your characters of that class. | Dead loot becomes collection progress. | Fees in some games (WoW once cut transmog costs 50% after complaints, per the Oct 8 research doc). |
| **FFXIV glamour (patch 7.4, Dec 2025)** | "Removed all restrictions on gear except weapons and race/gender-specific gear." Plates (saved outfits) cap at 20. | Free looks. | Race/gender-specific gear still locks. |

Sources: [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Transmogrification) [S], [FFXIV Glamour](https://ffxiv.consolegameswiki.com/wiki/Glamour) [S], [Diablo 4 transmog](https://www.gamerevolution.com/guides/940793-diablo-4-unlock-transmog-change-armor-weapon-looks) [S-snippet].

**Reading:** the trend over time is to move *looks* out of class rules (FFXIV 7.4, MH Wilds layered armour) and keep class on the numbers and the loot filter. We have no numbers yet, so class today means "filter and favour".

### 2.4 Appearance systems that keep it fun

- **GW2 Wardrobe:** each skin unlocks once per account, usable by every character; saved looks are "templates"; dyes colour any non-weapon gear. Giving an item away does not unlock its skin, which pushes players to keep and use. [S]
- **FFXIV:** Glamour Dresser holds 800 items; plates (outfits) cap at 20; each stored item costs a "prism" (a crafting item). Fee design is a *sink*; we don't need it. [S]
- **WoW:** 20 saved outfits per character; hiding any slot is free; the dressing room can save looks you haven't unlocked yet. [S]
- **MH Wilds:** layered armour is cosmetic-only, unlocked by crafting the piece. [S-snippet]
- **Ours:** 3 outfits per character already exist. **[inference]** Keep outfits per character, but make the *collection of looks* shared by the roster (one record keyed by appearance id), like GW2 and the Bag research (collection log is account-wide).
- **Smart loot (see 2.3).** Fixed loot is simpler to test; smart loot is kinder. §3.5 proposes a middle road.

### 2.5 Character-specific gear

| Game | How it works | What it does for feel | Source |
|---|---|---|---|
| **Genshin** | Outfits are cosmetics only for one specific character; signature weapons are built around one character's motif and play style. | The piece *is* the character. | [Fextralife](https://genshinimpact.wiki.fextralife.com/Outfits), [Sportskeeda](https://sportskeeda.com/esports/genshin-impact-2-1-brings-signature-weapons-baal-kokomi-stats-leaks-explained) [S-snippet, one is a leak article] |
| **Tower of Fantasy** | "Simulacra" are an identity layer with signature weapons, no stats. | A cosmetic character layer. | Oct 11 research doc (Pocket Tactics) |
| **Dota 2 / TF2** | Sets are per hero or class; TF2 hats were designed to disturb each class's silhouette as little as possible and can be mixed if their slots don't overlap. | Looks match the character's shape on purpose. | [Liquipedia](https://liquipedia.net/dota2/Equipment), [TechRaptor](https://techraptor.net/gaming/opinions/when-it-comes-to-cosmetics-hero-shooters-can-learn-from-team-fortress-2) [S-snippet] |
| **WoW heritage armour** | One set per people, earned through that people's own story. | Pride in who you are. | [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Heritage_armor) [S] |

---

## 3. Our rules, proposed

### 3.1 The shape of the system (plain words)

Think of gear as **three layers**:

1. **Props:** a helm, rings, bracers, a cape, boots on a clawed foot. Rigid pieces tied to a bone. They work on every body with scaling. Cheapest.
2. **Shells:** chest and legs. A piece made once for a *reference body* of a **body plan**, then re-skinned to the other bodies of that plan (and scaled for size). This is where male/female art versions come in.
3. **Paint:** colour, pattern and glow laid on the body texture (like GW2 dyes). For bodies that can't take a shell (jelly, crab, moth), paint plus props are their armour.

**[inference]** The existing fit tool (silhouette, paint from pictures, rig on the shared skeleton) can make the shell once per plan; the weapon tool already handles props. The shell re-skin is the new bit and the main unknown (see the risk under chunk R2 in §4).

### 3.2 Character tags (new, on each record in `data/characters/*.json`)

```json
"fit": {
  "cut": "fem",                 // fem | masc | neutral   (the shape of chest/legs art, never pronouns)
  "body_plan": "slim_biped",    // see list below
  "species": "lizardfolk",      // free word; used for race sets and the wear rules
  "class": "berserker",         // free word; used for "For you" filter and set bonuses later
  "size_class": "large",        // tiny | small | medium | large | giant
  "has": ["tail", "horns", "claws"]   // physical features; items can "need" or "avoid" these
}
```

Body plans I suggest from the roster pictures (**my reading of the thumbnails; Tyler should confirm each**):

| `body_plan` | Examples (from thumbnails) | Armour approach |
|---|---|---|
| `slim_biped` | Ilya, Sable, Nyra, Valka, Zara, Yara, Nox, Selka, Jori, Mira, Vesper | Full shells, `fem`/`masc` art versions |
| `heavy_biped` | Drak, Grum, Rusk, Kael | Full shells, broad shoulders; `neutral` or one `masc` version |
| `tailed_digitigrade` | Korvax, Razh, Szyra, Krekk, Rook | Shells with a **tail gap** and claw-boot variant; tail never hidden |
| `squat` | Pip (frog), Keg (crab), Borin, Bellwether (moth) | Props + paint only at first; shell later |
| `giant` | Gorran (8 m) | Uses `heavy_biped` shells scaled about 4.4x (8.0 / 1.8 [inference]) |

"No armour body": jelly, crab shell and similar get a **look** for chest and legs from paint only. This is the equivalent of WoW's "can't transmog this slot", but we should say so kindly and give them a replacement (a charm hung at the belt).

### 3.3 Item `fit` field (new, on each record in `items.json`)

Keep it small. Anything missing means "no rule".

```json
"fit": {
  "layer": "shell",                 // prop | shell | paint
  "cuts": ["fem", "masc"],          // which cut art exists; omit = one art for all
  "variants": {                     // one entry per art version; keys are cut, or plan:<name>
    "fem":  { "picture": "res://assets/gear/pictures/cosmic_chest_fem.png",  "model": "" },
    "masc": { "picture": "res://assets/gear/pictures/cosmic_chest_masc.png", "model": "" },
    "plan:tailed_digitigrade": { "picture": "...", "model": "" }
  },
  "plans": ["slim_biped", "heavy_biped", "tailed_digitigrade"],   // body plans it can be worn by; omit = all
  "species": [],                    // restrict to species; omit = any
  "class":   [],                    // "meant for"; shows in For-you filter; omit = anyone
  "class_lock": false,              // true only if Tyler says classes really forbid
  "exclusive_to": "",               // a character id; a signature piece for that one only
  "needs":  ["tail_gap"],           // features the piece must make room for
  "avoids": [],                     // features that clip (e.g. "horns" on a snug helm)
  "hides":  ["hair_top"],           // body parts the piece hides: hair_top, ear_tips, horn_tips, tail_base, hands, boots
  "weight": "light"                 // cloth | light | heavy: a looks tag for filters and sets, not a lock
}
```

How a fit is decided (one order, always the same, shown to the player in plain words):

1. `exclusive_to` set and not this character → **"Made for Valka"**.
2. `species` set and not this one → **"Only for lizardfolk"**.
3. `plans` set and the character's plan isn't there → **"Doesn't fit this body yet"**.
4. `class_lock` true and the class isn't listed → **"Class piece: berserker"**.
5. Otherwise it fits. Pick the art: exact `cut` → `plan:<plan>` → default. If the exact cut is missing, show the other cut *and say so* (a small "other cut" mark), never block. That is the Monster Hunter Wilds / FFXIV 7.4 direction: cut is cosmetic and free.

### 3.4 How the screens show gear you can't wear

| Place | Rule | Why |
|---|---|---|
| **Gear tab** (paper doll slot list) | Shows **only what this character can wear**, plus a "Show all" switch that dims the rest with the reason line from §3.3. | Tyler's ask: "you only get" your own. Dimmed-with-reason fixes the Viera/Dracthyr problem where players can't tell *why* a piece is missing. |
| **Bag** | Everything, always. Not-for-this-character items get a small chip with the owner's face or the reason, and a right-click: **Send to stash** (shared), **Learn its look**, **Keep**. | Nothing vanishes. Matches the Bag research (never silently refuse). |
| **Learn its look** | Converts the piece into a collection entry (an appearance unlock), keyed by appearance id, shared by the roster, with a small chime and a "Looks found" count. The item is consumed. | The WoW/Diablo 4/GW2 pattern: dead loot becomes progress. |
| **Hidden entirely** | Never. Locked heroes' signature pieces appear as a dark silhouette in the collection log with "Made for ___". | Hint without spoiling. |
| **Wrong-cut art** | Allowed, shows a tiny "other cut" mark. | Keeps free choice (the MH Wilds lesson). |

### 3.5 How drops pick a variant

Proposed default (two small rules, no number guesswork beyond one dial):

1. A drop first chooses an **item** from the pool, weighted toward items the **active character** can wear (`fit` rules above). Suggest **about 85% active character / 15% any roster member**, which mirrors Diablo's reported ratio [S-snippet; the exact figures aren't official]. The dial lives in `rules.json`.
2. Then it picks the **art variant by that character's cut and plan**. The Bag stores *one item id*, not one per cut. The look is chosen at wear time. So a chest dropped by a `fem` hero can still be worn by a `masc` hero in their cut.
3. Fixed loot (a boss's named drop) skips step 1 and always drops as written.
4. Rolled-for-someone-else drops land in the shared stash, tagged with the owner.

Fixed-only loot is simpler to test. Smart loot is kinder and is worth the extra half-day since the filter already exists for the Gear tab. Tyler can start with fixed and flip the dial later without a rebuild.

---

## 4. The smallest test (chunk)

**Chunk R1 (no GPU):** prove the rules with pictures only.
- Add the `fit` block to 4 characters and `fit` to ~10 existing items (the 9 armour_b pieces plus one).
- Gear tab filter, "Show all" with reasons, Bag chip, "Send to stash", "Learn its look" (the item turns into a collection entry).
- Pass/fail list: (a) each of the 4 characters sees a different Gear list; (b) every hidden item has a printed reason; (c) a missing cut art falls back instead of blocking; (d) smart loot over 200 test drops lands about 85/15 for the active character; (e) saves and reloads.
- **Cost:** about a day of helper time **[inference]**. **GPU runs: 0.**

**Chunk R2 (3D, 5 shape runs):** 2 cuts × 3 pieces on 4 bodies.
- Bodies (they already have models): Korvax (tailed, 2.05 m), Gorran (giant, 8 m), Drak (heavy), Valka (slim).
- Pieces and runs: chest × 2 cuts = 2; helm = 1 (uses `hides` and `avoids: horns`); boots = 1 plain + 1 claw variant = 2. **Total 5 shape runs + 5 fits**, then 3 pieces × 4 bodies = 12 re-skin fits that need no new GPU run.
- Per-run time on 8 GB isn't measured here. Outside reports: about 45 s on an RTX 3070 8 GB shape-only, and about 600 s on a 3060 (third-party, Oct 11 doc), so plan **5–50 minutes of GPU in total**.
- Pass/fail: chest sits on all 4 without poking through (Gorran by scale only); the helm hides hair but shows horns on the horned body; claw boots don't clip Korvax's feet; the tail is never covered.
- **Biggest risk:** the shell re-skin is not built yet (the main unknown); if it fails, fall back to props + paint for chests (same data shape, so no data rebuild).

**Not recommended yet:** all 32 bodies, per-species meshes, dyes.

---

## 5. Costs and lock-ins

| Choice | Cost now | Cost later | Forces a rebuild if wrong? |
|---|---|---|---|
| Add `fit` blocks and character tags (§3.2–3.3) | ~1 day incl. tests | Same size, but every item gets re-keyed by hand and every drop table changes | **Low now, high later.** Do it before the 27+ pieces are 3D. |
| `cut` as `fem/masc/neutral` | none | Renaming a field in 30–200 records is easy | No. But keep gender identity and pronouns **out** of this field (BG3 lesson). |
| Variants keyed by **cut and plan** (not by species) | none | Per-species keys explode: 32 bodies × pieces | **Yes** if keyed per species: don't. |
| Separate **item** from **appearance** id | tiny | Retrofitting a wardrobe is painful (GW2/FFXIV lessons in the MMO systems doc) | **Yes.** Do this one now. |
| Shell vs prop vs paint layers | tiny | A piece made as a rigid prop can't wrap a body | Medium. Decide a piece's layer *before* you generate it. |
| Hard class locks | none | Removing them later is easy; adding them later annoys | No. Default to soft. |
| No shoulder/waist/wrist slots | tiny | Adding slots later means old saves need a migration | Medium. Decide whether pauldron, sash and bracer are new slots or live under `chest`/`hands`/`back`. |
| Outfits (3 per character) | none | Fine | No. Outfits store appearance ids, not item ids. |

**Where I'd stay simple:** no per-race meshes, no shape-key sliders, no fees, no dyes yet.

---

## 6. Fun ideas (propose only)

1. **A set that changes look per species.** One named set (like WoW heritage armour, but one item): a lizard wears scales-and-bone trim, a slim biped wears cloth-and-metal trim, the giant wears a plate. Same name, same icon, three looks. Costs 3 variants once, pays back every time it drops. [inspired by 2.2/2.5]
2. **A signature piece per hero.** Each character has one `exclusive_to` piece, found through their own quest line. It shows as a dark silhouette in the collection log until found. (Genshin-style personal outfit idea, no stats.)
3. **"Looks found" collection with milestone rewards.** Learning a look from loot you can't use adds to a shared count; at 10/25/50 looks you unlock a new outfit slot or a dye. Dead loot becomes progress. [WoW/Diablo 4/GW2 pattern]
4. **"Wear it your way" photo-mode button.** Preview any piece on any character in the Look tab (greyed ones show the "other cut"/"doesn't fit" ghost), then *Learn* if you want to keep it. Cheap because the turntable exists.
5. **Species flourishes instead of "can't wear".** A body that can't take boots gets a **claw guard** that auto-appears in that slot; a horned body gets **horn caps** in the helm slot. The restriction becomes a bonus piece, which is the exact fix players asked for in the Viera/Dracthyr cases. [inference]

---

## 7. Concept prompts (for ChatGPT image making)

The look of Tyler's art (from the nine armour_b pictures): a single item floating centre frame as a painterly, highly detailed anime fantasy illustration; gold filigree trim; one jewel or glowing core; a soft blurred coloured backdrop with sparkles or bokeh; a warm rim light; square 1:1. These prompts name no game or film.

**Prompt 1: Cosmic chest, feminine cut** (the original reads feminine-leaning; this keeps its soul and adds a clear waist)
> A single piece of fantasy chest armour floating in the centre of a square frame, no wearer, painterly high-detail anime illustration. A **fitted, feminine cut**: a curved bust shaping, a narrow waist, flared hips with flowing dark violet fabric tails, and elegant swept-back gold filigree spikes at the shoulders. Black metal with gold trim and a glowing magenta-and-blue nebula core set in the chest. Behind it, a swirling purple and blue galaxy with sparkles and a soft blurred glow. Rich, saturated colours, warm gold rim light, crisp edges. 1:1, no text, no logo, no hands or body.

**Prompt 2: Cosmic chest, masculine cut** (same design family, broader frame)
> The same style of fantasy chest armour floating alone in a square frame, painterly high-detail anime illustration, but a **broad masculine cut**: a wide barrel chest, heavy layered pauldron plates with taller gold spikes, a straight boxy waist, a thick segmented belt and short armoured skirt plates instead of long flowing tails. Black metal with gold trim and a glowing magenta-and-blue nebula core in the chest, a swirling purple and blue galaxy behind it with sparkles and a soft glow. Same palette and lighting as a matching feminine version. 1:1, no text, no logo, no wearer.

**Prompt 3: Trail boots, plain humanoid foot** (a body-type version for people with human-style feet)
> A pair of rugged brown leather adventurer boots standing on a rocky trail, painterly high-detail anime illustration, floating slightly in a square frame. Mid-calf height, three gold-buckle straps, a folded cuff at the top, worn scuffed toe caps, stitched seams. Warm golden-hour mountains blurred behind, soft dust motes. Gold rim light. A **flat-footed, human-shaped** last. 1:1, no text, no logo, no person.

**Prompt 4: Trail boots, clawed digitigrade version** (a body-type version for lizard folk who stand on their toes)
> The same style of rugged brown leather boots, painterly high-detail anime illustration, designed for a **clawed, digitigrade foot (a reptile or bird-like leg that stands on its toes)**. Show a pair: a raised, reverse-bend ankle, a long shin guard with the same three gold-buckle straps, and **open toe tips with two or three sharp curved claws poking out**, a stitched heel guard high on the back of the ankle. Same warm golden-hour mountain backdrop, dust motes and gold rim light as the standard boots. 1:1, no text, no logo, no person.

---

## 8. What I couldn't verify

- Opened and read in full: the FFXIV Inverse article, the MassivelyOP Yoshida interview (it says nothing on gear fit), the GW2 Racial armor and Wardrobe pages, the Warcraft Wiki transmog and heritage pages, the FFXIV Glamour page, the BG3 wiki character page, the Shacknews MH Wilds piece, the VGC Veilguard preview, and the Lords of the Fallen 2 opinion piece. Everything marked **[S-snippet]** comes from a search-result summary only.
- **Blocked or empty:** the Checkpoint Gaming page (403), UESP ESO outfits (403), Fandom's Diablo Smart Loot page (402), the Veilguard Acoup post (the fit section isn't in it).
- **Not found at all:** any studio source for how FFXIV or WoW actually build per-race gear; an official Elden Ring reason for unrestricted armour; any Hunyuan time measured on *this* laptop; player data on how often people use "hide helmet" or transmog.
- **Conflicts:** FFXIV model-group accounts (five groups vs three models) disagree; the Diablo 85/15 figures come from a community wiki and a forum post, not Blizzard; the warcraft wiki page for transmog flags itself as outdated; MH Wilds symbol colours differ between two sources (irrelevant to us).
- **GW2 "asura and charr use one gender"** came from a search summary, not an opened page.
- **My own guesses [inference]:** the five body plans and which character belongs to each (from thumbnails only; the cut-outs README warns the front views are 3/4 poses); the giant scale of 4.4×; the GPU totals; "about a day" for chunk R1; that a shell re-skin from one reference body works on another with the same skeleton.
- **Web safety:** no page tried to give me instructions. No downloads, no accounts, no links followed.

## What to build first

**Chunk R1 (no GPU, about a day):** put the tag block on 4 characters and the `fit` block on the 9 armour_b pieces plus a few existing ones, then build the filter, the reason lines, "Send to stash" and "Learn its look". It proves Tyler's rule ("you only get your own") on pictures only, and it fixes the data shape while there are only ~30 items and 4–8 characters.

**Lock-ins to watch:**
1. Keep **item id** and **appearance id** separate from the start.
2. Key variants by **cut and body plan, never by species**.
3. Decide each piece's layer (prop, shell or paint) before it is generated.
4. Settle shoulder, waist and wrist slots (or fold them into chest/hands/back) before the 3D runs.
5. Keep gender identity and pronouns out of the `cut` field.

**Questions for Tyler (so I don't guess):**
- Soft class (filter and favour) or hard class (lock the look)? I recommend soft.
- Should wrong-cut wearing be allowed, with an "other cut" mark? I recommend yes.
- Which `cut` and `body_plan` does each of the first 4 characters get? (I won't assign cuts from art alone.)
- Is a signature piece per hero wanted, and who gets the first one?
