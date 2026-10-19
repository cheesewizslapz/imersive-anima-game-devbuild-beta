# rui research report: Inventory, cube maps, UI and minimap (Oct 12, 2026)

Written by the helper "rui" for the world-build lead. **Propose-only:** nothing here is adopted until Tyler says yes. **Inspiration only:** I describe principles in my own words; no designs, names or text are copied from any game. **[inference]** marks my own reasoning; everything else points to a source. Costs are in *helper time* (S = under 1 hour, M = 1-3 hours, L = 3-6 hours); nothing here needs a paid service, a download or an install.

Companion files: `UI_MAP.md` (every screen, key clashes, gaps), `FINAL.md` (15-line summary), `PROGRESS.md`.

## The ten things to know first
1. **The game has two looks.** Only the character screen is look B. The HUD, pause, settings, save/load, controls, M map, travel panel and pickers are still teal glass. One theme file plus a kit of pieces fixes it (Part 3, chunk U1).
2. **All messages go through one single-line label** that a new message overwrites. Adventure skills (XP drops, level-ups, "New ability", pickups) will bury each other. A small notification queue is the cheapest big win (U2).
3. **`Shift+1/2/3` for bar swapping clashes with `Shift` = run** (you cannot press ability 1 while sprinting). Decide the bar-swap input before the skills card ships (UI_MAP, K1).
4. **There is no minimap, compass, target frame, tracker or buffs yet.** A round parchment minimap that reads the same data as the holo map is very doable: the places file is already shared (Part 3).
5. **The Bag's cards show a picture and a count, nothing else.** Name, rarity, a one-line description and where it came from, plus search and a "new" dot, are the cheap upgrades players ask for everywhere (Part 1).
6. **Cube maps are cheap if built from stacked slabs** (one slab per layer) and a shared "cut" material. They must wait for the 8 km caves and dungeons to exist (Part 2).
7. **Players want control over the HUD.** Auto-fading with no choice is a classic complaint; density settings, hold-to-reveal and an edit mode are the answer (Part 3).
8. **Settings players complain about most:** remapping, text size, colour-blindness and subtitles (Game Accessibility Guidelines). We already have remapping and text size.
9. **Key contexts.** The keybind file already has a `_context()` hook that always says "gameplay". Using it fixes most clashes without moving a single key.
10. **Never touch Tyler's real System skills** (the skills branch): the adventure-skills UI sits beside them, not on them.

---
# PART 1: INVENTORY

## 1.1 What the best games do, and what players say
| Topic | What players love | What players hate | Source |
|---|---|---|---|
| **Answering 3 questions fast** | Open the bag and know: do I own this, is this better, what can I throw away. | Having to scroll and compare in your head. | [Strayspark design article](https://www.strayspark.studio/blog/inventory-crafting-system-players-enjoy) (a studio's blog, so design advice rather than player data) |
| **Sort and filter** | Sort by type, value, recency; filters that stay set. Genshin grew from filtering by one stat to two, then added auto-lock plans, stars and "sort by newest". | Missing sorts. Space Engineers players ask for alphabetical, quantity, "stack all" and finer filters. Baldur's Gate 3 players report sort that sometimes fails and "sort by value" that uses the whole stack's value, not one item's. | [Space Engineers forum](https://support.keenswh.com/spaceengineers/pc/topic/inventory-list-needs-better-visuals-and-sorting), [NME on Genshin 2.5](https://www.nme.com/news/genshin-impact-update-2-5-will-make-looking-for-certain-artifacts-easier-3132534), [Sportskeeda on Genshin auto-lock](https://sportskeeda.com/esports/genshin-impact-showcases-artifact-auto-lock-filter-functions), [BG3 Steam thread](https://steamcommunity.com/app/1086940/discussions/0/3812913197994380537), [BG3 article](https://www.gfinityesports.com/article/why-baldurs-gate-3s-inventory-needs-a-simpler-system) |
| **List vs grid** | A list with strong sorting is the safe default; a grid is for games where fitting pieces together is the point. A hybrid (grid for equipment, list for the bag) is common. | Grid cursors are "painless on mouse, painful on gamepad". | [Strayspark](https://www.strayspark.studio/blog/inventory-crafting-system-players-enjoy) |
| **Stacking** | Automatic stacking, split and merge. | Stacks that merge in storage but behave differently in use (one forum report). | [Kingdom Come forum](https://forum.kingdomcomerpg.com/t/suggestions-to-improve-inventory-ui-and-other-general-suggestions/51046) |
| **Carry limits** | Slot limits suit action games; weight suits survival-style RPGs; unlimited only works when the inventory is not a real system. | Diablo IV's inventory "constantly filling", forcing trips to town, and too few stash tabs. Blizzard's stated reason was not storage but memory when other players' stashes load. | [80.lv](https://80.lv/articles/diablo-iv-dev-explains-the-game-s-limited-stash-tabs), [Full Cleared](https://fullcleared.com/news/heres-why-diablo-iv-has-so-few-stash-tabs/) |
| **Quick access** | Zelda's quick menu lets you drop things any time, sorts by "most used", and shows weapon-type icons. | The material carousel gets slow as the pile grows; a critic suggests pinning favourites to the front (this part is from a search summary of Digital Trends; I could not open that page). | [Nintendo Life](https://www.nintendolife.com/features/26-tweaks-that-make-zelda-tears-of-the-kingdom-better-than-botw?page=2) (opened), [Digital Trends](https://www.digitaltrends.com/gaming/3-zelda-tears-of-the-kingdom-nitpicks/) (search summary only) |
| **Loot filters and ground clutter** | Filters that hide junk, colour and sound for good drops (Path of Exile's filters let the player set colour, border, text size and a sound per rule). | Diablo IV launch-era complaints: piles of gear on the ground, no search across stash and bag, controller players cannot choose what to pick up. | [Path of Exile wiki guide](https://pathofexile.fandom.com/wiki/Guide:Item_filter_guide), [Icy Veins](https://wp-prod.icy-veins.com/is-it-finally-time-for-loot-filters-in-diablo-iv/), [Blizzard forum](https://us.forums.blizzard.com/en/d4/t/inventory-management-is-ridiculously-bad/70864) |
| **Bank and storage** | RuneScape's bank: placeholders that keep an item's slot when you take the last one, named tabs with a chosen icon (up to 15), presets that swap a whole loadout, search that does not reset when you deposit. | (Search and placeholder pain are what its updates fixed.) | [RuneScape dev blog](https://secure.runescape.com/m=news/bank-improvements--placeholders---dev-blog-1), [RS wiki](https://runescape.wiki/w/Update:Bank_Improvements_%26_Placeholders!_-_Dev_Blog) |
| **Collections** | RuneScape's collection log records each item **by the item itself**, not by where it dropped, so one item fills slots on several boss pages; slot counts unlock ranks. | Items found before the log existed were not recorded (so start recording on day one). | [OSRS wiki](https://oldschool.runescape.wiki/w/Collection_log) |
| **One bag view** | WoW added a combined backpack so one view covers all bags. | (Many bags = hunting.) | [Blizzard, Dragonflight HUD revamp](https://news.blizzard.com/en-us/article/23841481/world-of-warcraft-dragonflight-hud-and-ui-revamp) |
| **Loot feel** | The Diablo designers said they picked tier colours largely by feel, added grey for junk later, and that rings were hard to spot on the ground so the drop *sound* became the cue ("something cool has dropped"). They also admit identify scrolls (a second reveal) became a hassle. | Overwatch's team moved its rarity-coloured hint lights later because showing them too early "killed your anticipation" of the contents (a loot-box reveal, so it is an analogy for pickups, [inference]). | [Kotaku, Diablo designers](https://kotaku.com/why-video-game-loot-is-so-addictive-according-to-the-c-1846695147), [Kotaku, loot boxes](https://kotaku.com/why-opening-loot-boxes-feels-like-christmas-according-1793446800) |
| **Saved builds** | Genshin players want whole-set saves; the critique is that you still equip piece by piece. | | [Icy Veins](https://wp-prod.icy-veins.com/hoyoverse-disappoints-once-again-with-genshins-new-system/) |

**What I could not find:** player-research numbers (how many people use search vs sort), and a Resident Evil 4 case-inventory source (the search returned nothing on it). Claims about those would be [inference].

## 1.2 How this fits our Bag (as built) and look B
What exists now (read from `wk_char/proj`): the Bag is a tab on the character screen with 5 categories (All, Gear, Weapons, Materials, Keepsakes), a Sort button, a grid of picture cards with counts, drag onto gear slots, right-click equip / try on / drop, `Inventory` as the only owner of data, `rules.json` with `mode: "none"`, and drops from `drops.json` as bobbing pickups that last 2 minutes. There are 11 drop items in `items.json` (id, category, stack, picture, shape, colour: **no name, rarity, blurb or source**).

**[inference] Good fits already:** one bag per character (like WoW's combined view); data in one owner with a signal; the capacity rule in one file; the 5-column parchment grid is a *collectible* look, which suits a bag with no stats. **Gaps:** nothing tells you what an item is called; no search; no rarity; no "new" mark; one pickup toast line that gets overwritten; no way to keep things safe; no collection record.

## 1.3 Concrete upgrades to the Bag, in chunks
Order = best value first. Each chunk is small enough for one helper card. "Lock-in" = a choice that is costly to undo.

| Chunk | What | Size | Lock-in / watch for |
|---|---|---|---|
| **B1: Item card** | Name, rarity colour, one-line flavour, "from: ..." source, count, a "New" dot until seen. Shows in the floating gold-framed preview from the concept (`bag_B_1.png`) and on hover or focus. Add `name`, `rarity`, `blurb` (and optionally `source`) to `items.json`. | S | **Names are data, not code.** Keep text in the item record so translation and re-naming never touch the UI. |
| **B2: Search and sorts** | A search box; sorts: newest, name, rarity, category, "most used" (Zelda's favourite). Filters and sort are remembered per tab. Stable sorting: equal items keep a fixed order (avoid the BG3 sort-bug class); sort by value of **one** item, never of the stack. | S | None; pure UI state. Store the choice in settings, not in the save. |
| **B3: Favourites (star) and lock** | Star an item: it floats to the front, a star filter appears, and starred items are never dropped by accident or used up by crafting. | S | Saved as a flag in the per-copy `state` (it exists, empty). Keep it a flag, not a new list. |
| **B4: Loot feel** | Rarity tiers (plain, fine, rare, treasure: our own names), pickup glow and a short chime per tier (generated tones, no files needed), a magnet pull when you are close, grouped toast "+3 Ember scales". No coloured light *before* the item appears, and no screen-filling beams (anticipation lesson). A setting "pickup style: calm / lively". | M | `rarity` lives in the item record (B1). Sounds go through the UI bus; no sound is the default fallback. |
| **B5: Collection log** | A page (door: Bag tab button, key `J`) listing every item ever found, by source (monster kind, node kind, region), greyed until found, with a "found 3 of 12" line and soft cosmetic rewards at counts. Keyed **by item id** (the RuneScape approach) and recorded **from day one**. | M | Decide **per character or shared by the whole roster** before saving anything. I suggest shared (it is a "collection", and fits the shared stash below). Saved as a set of ids in an account-level save section. |
| **B6: Home stash (shared storage)** | A chest at the home clearing the whole roster shares: named tabs, same search and sort as the Bag, move by drag. Makes moving gear between characters easy. | M-L | Needs an account-level save section (not per character). Mirror rules for Mother Sentinel's save copy still apply. Add it only when the Bag starts to feel full. |
| **B7: Capacity** | When the bag is big enough to matter, flip `rules.json` to `slots` (a soft cap plus "pockets" upgrades) rather than weight. Add a "bag full" notice and a "tidy junk" button. Never silently refuse a pickup: leave it on the ground. | S | Already designed to switch without a rebuild. **Weight is the one I'd avoid** for a cosmetic-loot game. |
| **B8: Gamepad pass** | Focus navigation with bumpers switching category, one button to sort, one to star, a quick-drop on a button; an item ring (radial) for 6-8 favourite consumables later. | S-M | Use Godot focus neighbours, not a virtual cursor: Strayspark's warning about grid cursors. |

**Links to other work:** the skills card's gathered items (logs, fish, ore, herbs) land in the same Bag and need B1's names and B4's grouped toast; the planned crafting bench reads the Bag; Part 3's notification system carries the "+3 Ember scales" lines.

## 1.4 Concept prompts for the Bag family (look B; original designs only)
Use after the chunk's data exists. Each is for an image AI. They name no game or film.
1. *"A fantasy adventure game inventory screen, hand-painted anime style. Left: a tall heroic character in a sunny jungle clearing. Right: a big cream parchment panel with a thin gold filigree frame and small red jewels at the corners. Inside, a search bar at the top, pill-shaped category buttons, and a five-column grid of square item cards with thin gold frames. One card is selected and glows gold; a small floating card beside the character shows that item's name in elegant serif, a one-line description, and a small coloured rarity ribbon. A tiny red 'new' dot on two cards and a small gold star on one. 16:9, warm light, no text other than short labels."*
2. *"A hand-painted 'collection page' in an open book: cream parchment, red leather edge, gold corner ornaments. A grid of item silhouettes; found items are in full colour, missing ones are grey outlines with a question mark. A header ribbon says 'Found 18 of 40'. Anime adventure look, warm light, 16:9."*
3. *"A treasure chest storage screen in the same cream, gold and deep red look: a carved wooden chest in the clearing, an open parchment panel with three named tabs along the top (each with a small painted icon), a grid of items, and a drag arrow. 16:9."*
4. *"Pickup moment: a small glowing crystal drop on mossy ground in a sunny jungle, soft gold ring on the ground, a small rounded toast at the lower left that reads '+3 Ember scales' with a tiny item picture, anime cel-shaded, 16:9."*

---
# PART 2: THE 3D CUBE MAP (regions, holo table, dungeons)

**Status:** a research note now; building later as its own chunk. It needs the 8 km world's caves, tunnels and dungeons to exist as data first (the v4.0 stages). A viewer can be built earlier against **one hand-made test dungeon** (the queue's "start with ONE test dungeon").

## 2.1 How other games show layered and underground maps
| Pattern | Example and what it teaches | Source |
|---|---|---|
| **Layer toggle** | Elden Ring has a separate below-ground map; once you hold that region's map you flip between above and below with one button (R3 on a pad). Its newer spin-off flips with the d-pad. Simple, cheap, and players understood it. | [Attack of the Fanboy](https://attackofthefanboy.com/guides/elden-ring-how-to-get-to-the-siofra-river-area/), [PC Gamer](https://pcgamer.com/elden-ring-siofra-river-well-map-location), [Elden Ring wiki](https://eldenring.fandom.com/wiki/Nightreign_Map) |
| **Floor stepper plus rotate** | The 1996 Daggerfall automap (and its community remake) lets you rotate and tilt a 3D map, step the camera up or down by floor with stair buttons, and switch between top-down and side views; the guide recommends top-down as easier to read. Explored dungeon maps persist between visits. The original hid geometry on floors other than yours. | [UESP-linked guide](https://www.ludo.guide/guide/the-elder-scrolls-ii-daggerfall/vi-2-tips-on-navigating-dungeons-036), [Daggerfall Unity forum](https://forums.dfworkshop.net/viewtopic.php?p=1469) |
| **Cross-section and cut-out** | Tabletop mappers say a cross-section earns its place where passages sit at different heights, and suggest drawing the surface with a cut-out where the dungeon is, so the eye reads "this is beneath". | [ProFantasy forum](https://forum.profantasy.com/discussion/comment/47795) |
| **Warnings** | A Remnant player: the map only shows explored areas of the *same layer*, useless for finding unexplored ones on other layers; they ask for up/down buttons and for the map to reopen on the layer you stand on. An Old School RuneScape thread: pins on separate levels hide the overview, pins on one level become blurry. Dead Space's 3D holographic map "largely failed to aid player navigation", so a locator was added. | [Remnant thread](https://steamcommunity.com/app/617290/discussions/0/1633040337744184949), [OSRS wiki forum](https://oldschool.runescape.wiki/w/Forum:Getting_maps_on_a_higher_level), [Game Developer](https://www.gamedeveloper.com/design/game-ui-discoveries-what-players-want) |
| **Fog by discovery** | Genshin hides some waypoints inside fog until a nearby statue is touched; Daggerfall keeps explored parts. | [Genshin wiki, fog](https://genshin-impact.fandom.com/wiki/Fog) |

**What I could not find:** a shipped game with a spinnable, peel-able 3D cube for both a region and its dungeons (my searches returned tabletop tools and the games above). That means our cube is a design of our own, built from known parts. **[inference]**

## 2.2 Our design: one block, three places
**One builder, two skins.** A single "block viewer" builds the diorama from data; a material choice makes it either a **parchment-and-gold paper block** (look B: on the M map and on dungeon pages) or a **holo glow block** (on the holotable, matching the disc and globe). One code path, two looks. **[inference]**

| Where | What you see | Controls |
|---|---|---|
| **Region block** (M map, new tab beside Map and Planet) | A square block: land on top (the same height data as the holo disc), four side walls showing a cut face, and underneath the caves and tunnels as thin slabs; dungeon entrances glow. | Drag to spin, wheel zoom, up/down step through layers, "peel" lifts the top, click a pin to select, "you are here". |
| **Holo table** | The same block as a third mode: disc → globe → cube. | Space cycles the three (today it toggles two). |
| **Dungeon page** (opens from the dungeon entrance on the M map, or the map item at the door) | One block per dungeon with its floors stacked; pick a floor, peel floors off, or flatten to a top-down plan. | Floor strip like elevator buttons; opens on **your** floor (the Remnant fix); goal marker (the Dead Space fix). |

## 2.3 The cheapest Godot way (all **[inference]** built on documented features)
1. **Data first.** Reuse `HoloRegionData` (heights, water, places: already runtime-built for the disc) and add one new record per region and per dungeon: **a layers file**, e.g. `data/map/<region>_layers.json`, `data/dungeons/<id>.json`. Each layer: `id`, `kind` (surface / cave / tunnel / dungeon floor), `top_m` and `bottom_m` (metres below the surface at that spot), `cells` (a coarse grid of open/closed, 64x64 for a region layer, 32x32 for a dungeon floor), `links` (stairs, holes, doors between layers), `seen` (a bit per cell, saved per character), `version`. Never save meshes.
2. **Slabs, not clipping.** Build each layer as its own thin slab node (floor plane plus wall boxes from the cells, using one MultiMesh). Peeling = hide or lift a slab. This needs no clipping at all and is trivially cel-shaded.
3. **True cut-away as polish.** Godot's spatial shaders have **no built-in clip plane**, but the shading language has `discard` in the fragment function and gives world-space matrices ([shader docs](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/spatial_shader.html), [shading language](https://docs.godotengine.org/en/stable/tutorials/shaders/shader_reference/shading_language.html)). So a shared material that discards pixels on one side of a plane (a uniform you animate) gives a sliding cut; the cut face needs a second flat-coloured pass, which a community Godot plugin does the same way ([Godot forum](https://forum.godotengine.org/t/clipping-3d-material/106865), [Cut Off plugin](https://pixezy.itch.io/godot-cut-off-plugin)). Do slabs first; add the plane cut only if Tyler wants the "slice" look.
4. **Render it inside the UI** with a SubViewport that has its own 3D world (`own_world_3d`) shown in a container; set its update mode to render only when visible, so a closed map costs nothing ([viewports docs](https://docs.godotengine.org/en/stable/tutorials/rendering/viewports.html)). On the holotable it is a normal node instead, like the disc.
5. **Fog of war** = the `seen` bits: unseen layers draw as frosted outlines, seen cells in full paper colour; a cave is revealed as you walk it.
6. **Cost on the 4060.** The surface reuses the 320x320 holo heights; layers are a few thousand boxes; a 720p SubViewport only while open. I expect it to be light **(not measured; no cube exists yet)**.

## 2.4 Chunks
| Chunk | What | Size | Needs |
|---|---|---|---|
| **C0** | Write the layers schema (one page) and hand-make one test dungeon with 3 floors and one cave layer under the hub, to test the viewer. | S | nothing |
| **C1** | Block viewer (standalone scene): slabs, spin, zoom, floor strip, peel, you-are-here, goal marker, two skins. Preview pictures. | M | C0 |
| **C2** | Dungeon page: door or map item opens it, saves `seen`, opens on your floor. | S-M | C1, a dungeon |
| **C3** | Region block tab on the M map (surface from `HoloRegionData`, caves under it). | M | C1, 8 km caves |
| **C4** | Holotable third mode (Space cycles disc, globe, cube). | S | C1 |
| **C5** | Minimap switches layer when you go underground and shows "F2" or "-14 m" (Part 3). | S | C0 |
| **C6** (maybe) | True slice-plane cut and cut-face cap. | M | C1 |

**Lock-ins to watch:** (1) the **layers file format**, which every map reads, so give it a `version`; (2) one **depth convention** ("metres below the surface at that cell") used by cave generation, minimap and cube; (3) **dungeons use their own local coordinates plus one entrance link** into the world, so a dungeon can move without rewriting; (4) `seen` bits are per character and saved, so decide their size now (64x64 = 512 bytes per layer); (5) no baked meshes in saves.

## 2.5 Concept prompts for the cube maps (original designs, no named sources)
1. *"A hand-painted anime-adventure game map: a floating square block of jungle land, like a toy diorama cut open. On top, a green canopy valley with a river and a winding path; the four sides show cut earth in warm layers with glowing cave tunnels and one tall round chamber inside. A small gold compass rose below, parchment frame with gold filigree and red jewels around the whole screen, a small gold arrow marks 'you are here'. Soft sunny light, 16:9."*
2. *"A dungeon shown as five stacked stone floors floating apart like a cake pulled open, each floor a different mood (dry crypt, flooded hall, glowing mushroom cave, forge, deep chamber), one floor highlighted with a gold outline, a vertical strip of five round numbered buttons at the right, cream parchment panel edges. Anime cel-shaded, 16:9."*
3. *"A holographic table in a warm workshop, a small spinning cube of land floating above it in soft teal and gold light, underground caves glowing inside the cube, thin contour lines on the sides, tiny floating place labels. Anime cel-shaded, 16:9."*
4. *"Close-up of one dungeon floor on a cream parchment page: rooms in soft ink lines, explored rooms painted in colour, unexplored rooms as faint dotted outlines, a small red 'you are here' pin, a tiny key icon in one room. Hand-painted, 16:9."*

---
# PART 3: UI, HUD AND THE MINIMAP

Everything in this part is **reference only**: our UI is designed our own way, in look B (parchment, gold, deep red). Where I have no source, the line is marked **[inference]**.

## 3.1 What the research says
| Topic | Finding | Source |
|---|---|---|
| **Minimal vs dense** | A 2026 study of 30 recent award-nominated action and action-RPG games found HUDs getting more minimal over time, and in its player test (59 people) a more minimal-looking HUD went with higher expected immersion and stronger preference, while clarity depended mostly on familiarity. A 2018 study (Peacocke and colleagues) found in-world displays worked better for ammo and a normal HUD better for health. | [Uni Bonn record](https://bonndoc.ulb.uni-bonn.de/xmlui/handle/20.500.11811/14207) (seen through a search summary; the page itself blocked me); the 2018 study is also from a search summary, I did not open it |
| **Player control** | HUD parts that fade by themselves, out of the player's control, are a recorded complaint; a freely customizable interface makes a busy HUD easier to accept. | [Game Developer, "Game UI Discoveries"](https://www.gamedeveloper.com/design/game-ui-discoveries-what-players-want) (opened; 2010 article) |
| **Edit mode** | WoW's Edit Mode lets players move almost anything on the HUD, each part has its own options, layouts can be named, saved, copied and shared, and they follow your specialization. FFXIV stores 4 HUD layouts, and on a controller you pick a part with the D-pad, move it with the stick and cycle sizes with a button; holding Shift while dragging shows a snap grid. | [Blizzard](https://news.blizzard.com/en-us/article/23841481/world-of-warcraft-dragonflight-hud-and-ui-revamp) (opened), [WoW wiki](https://warcraft.wiki.gg/wiki/HUD), [FFXIV controller HUD guide](https://www.akhmorning.com/resources/controller-guide/customising-your-hud/), [FFXIV forum](https://forum.square-enix.com/ffxiv/threads/196315-Snapping-HUD-elements-to-each-other) (search summaries) |
| **Minimap: turn or fixed** | Personal taste. Many competitive players like it turning with them; others want north-up to match other maps; a north arrow can mislead when a level's "north" is arbitrary; one game's modders report rotation as the most-requested feature yet kept north-up as default; at least one big game offers a fixed option. | [The Spike](https://www.thespike.gg/valorant/maps/best-map-settings-in-valorant), [Zwift forum](https://forums.zwift.com/t/mini-map-display-change/537645), [Hytale mod](https://www.curseforge.com/hytale/mods/glymeraminimap/files/8462734), [Monster Hunter Wilds guide](https://lootlevelchill.com/guides/monster-hunter-wilds-how-to-fix-the-map-position/). Anecdotes, no controlled study. |
| **Minimap icons and tracking** | Genshin lets you place a pin, "navigate" to it, and it then acts like a quest marker on the minimap; its minimap shows small icons for things like nearby collectibles. WoW players built addons (GatherMate2 and others) to show herbs, ore and fishing spots on the minimap and map, which says the demand for gathering icons is real. Lost Ark has a key that opens an extended minimap overlay. | [GameWith](https://gamewith.net/genshin-impact/article/show/23504), [Pocket Tactics](https://www.pockettactics.com/genshin-impact/icons), [GatherMate2](https://www.wowace.com/projects/gathermate2-classic), [Fextralife](https://lostark.wiki.fextralife.com:443/Controls) |
| **Notifications** | Common patterns: a cap on how many show at once with the rest waiting, higher priority first, identical messages merged, older ones sliding up, hover pausing the countdown. These come from tool and asset descriptions, not player studies. | [Toastify-style tutorial](https://codefinity.com/fi/courses/v2/16e03902-c8cb-4324-b7a7-eb0cbd0e6742/1191a4cf-2502-43df-957c-66bc60ffbf3c/d1551cdb-1448-4d7a-8950-08771e484a6c), [Roblox toast listing](https://builtbybit.com/resources/polygon-toast-notification-system.115210/) (weak) |
| **Radial vs hotbar** | A radial menu suits a stick (every choice the same distance), keeps the screen clear, and works for roughly 4-8 choices; a hotbar holds more and gives fixed spots but takes permanent space; many games offer both. | [300mind.studio](https://300mind.studio/blog/radial-menus-in-game-design/), [Prototypr](https://blog.prototypr.io/putting-the-rad-back-in-radial-menus-66ea76a39acc) (blogs) |
| **Hub vs windows** | Only forum-level evidence: players find windows that branch off other windows a maze as systems pile up, and like related tasks grouped in one screen; tab buttons far from their content on big screens annoy. | [City of Heroes forum](https://forumarchive.cityofheroes.dev/topic/246218), [Minecraft feedback](https://feedback.minecraft.net/hc/en-us/community/posts/12804966945549/comments/12805323406349) |
| **Accessibility** | The four most-complained-about issues are remapping, text size, colour-blindness and subtitles; guidance includes not relying on colour alone, high contrast, and a readable default size. A typical UI scale slider runs 70-150%. | [Game Accessibility Guidelines](https://gameaccessibilityguidelines.com/basic/), [one studio's options page](https://support.dreamhaven.com/hc/en-us/articles/49916450913435-Accessibility-Features) |
| **UI sound** | Confirm goes up in pitch, cancel down, denied is flat and dull; hovers near-silent; keep to one sound family; it must stay pleasant at the hundredth repetition; the sound should land with the press, not after. No firm millisecond targets found. | [Bugnet](https://bugnet.io/blog/ui-sound-design-for-indie-games) (blog) |
| **Scaling in Godot** | `canvas_items` stretch mode renders UI at the target resolution; a user-facing scale option is recommended over changing the base size. **We already do this** (project on `canvas_items` / `expand`, 1920x1080 base, a `ui_scale` setting). | [Godot docs](https://docs.godotengine.org/en/4.4/tutorials/rendering/multiple_resolutions.html), `project.godot` |
| **Not found** | Gamers' view of Elden Ring's, Lost Ark's, GW2's and FFXIV's *minimap settings* (searches returned nothing usable); animation timing numbers; any study of fade-out HUDs. | |

## 3.2 HUD layout: our proposal [inference]
**Rule: show what you need now, keep the rest one press away, and let the player set the density.**
| Always on (small) | Fades or hides (the player can pin it) | On demand |
|---|---|---|
| Health and name chip (top left) · round minimap (top right) · ability bar (bottom centre) · interaction hint | Compass bar (shows when you move or turn, or pinned) · target frame (only with a target) · tracker (pinned places) · XP chip (after gaining XP) · stamina or aura bar (when below full) | Hold a key to reveal everything (suggest `H`, free today) · loot feed · event log · buffs |
**Density setting** (Settings → Interface): *Full / Calm / Minimal / Off (hold to reveal)*. Auto-fade is a **choice with a switch**, never forced (the 2010 complaint). Critical info is never colour-only (shape and text too). Photo mode and the creator tools (`Shift+F12`) already hide the HUD for a frame; **H** would hide it for good.

## 3.3 Our minimap, "ours but better" [inference unless a source is given]
**Look:** a round parchment disc with a gold rim and a small red jewel at north, built from the kit's medallion pieces so it matches the holo map's style; terrain painted in the same colours as the M map picture; a thin dark inner shadow.
**Data:** it must **read the same data as everything else**. Today the M map uses a painted picture plus `*_places.json` (type, tier, x/z); the holo map uses the same places plus live Terrain3D heights and water; the painted picture is 4096 px at 1 m per pixel for the hub, with a 2048 px "near" picture of 256 m around home (~8 px per metre). So **the minimap can crop and rotate the painted picture** (a shader, zero extra 3D rendering) and draw markers on top. I propose one small `MapData` facade (not a new system, just one place that answers: places, picture, heights, water, layers, discovered, danger rings) that the minimap, M map, holo map and cube all ask.
| Feature | How ours works |
|---|---|
| **Turning or fixed** | One setting. **Default north-up + the compass bar** (matches the M map and holo map, which are north-up; the evidence is only taste). Option: turns with the camera. "Reduce motion" forces fixed. |
| **Zoom** | 3 steps by wheel over it or +/- buttons (about 60 / 120 / 240 m radius). **Hold a key to open a big overlay** (Lost Ark has one; **[inference]** for us: the same key `M` tapped opens the M map, held peeks a larger minimap). |
| **Click-through** | Click it: the M map opens centred on you. |
| **Icons and filters** | Shape-coded and colour-coded (colour-blind safe). A small filter menu (a gear on the rim): places, creatures, gathering nodes **by skill** (woodcutting, fishing, mining, foraging), drops, tracked pin. Nodes you've never seen don't show (discovered only), which keeps exploring fun. WoW players needed addons for this; we ship it. |
| **Tracked target** | Pin a place or node on the M map: its icon rides the rim as an **edge arrow** when off-map, plus a marker on the compass bar. |
| **Safe dome ring** | The home safe zone (`drops.json`: centre `[0,0,26]`, radius 160 m) is drawn as a soft ring, so you know where drops and monsters stop. |
| **Fog of war** | Uses what exists: unlocked places (Waypoints autoload) and, underground, the `seen` bits from Part 2. Outdoors the painted picture is always visible (no fog), so the minimap is never a blank disc. |
| **Underground and dungeons** | Entering a cave or dungeon swaps the picture for the layer's flat plan, adds a depth chip ("-14 m" or "Floor 2") and a small up/down arrow where stairs link. |
| **Drops and nodes** | Pickups show as tiny sparkles that fade as their 2-minute life runs out; depleted nodes grey out and regrow on the map. |
| **Performance** | Markers drawn in one canvas item refreshed 5-10 times a second (the M map already reads live dots 4 times a second). Closed or hidden: no work. |

## 3.4 Every standard feature: what players love, what annoys them, how ours is better
Source marks: **S** = backed by a source above; **[inf]** = common player talk or my reasoning, no single source.
| Feature | Players love | Players dislike | Ours, better |
|---|---|---|---|
| **Minimap** | Local awareness; tracking pins (S: Genshin pins act as quest markers); resource icons (S: addon demand). | Cannot choose turning or fixed (S: anecdotes); clutter of icons [inf]; blank when it has no data [inf]. | Filters by skill, a safe-dome ring, edge arrows, underground layer, always painted (never blank). |
| **Compass bar** | Cheap heading plus tracked icons [inf]. | Too many icons crowd it [inf]. | Only pinned and nearby-landmark icons; fades when you stand still (setting). |
| **Quest / objective tracker** | Knowing what's next [inf]. | Filling the screen; tracking too many things [inf]. | "Pinned" list capped at 3, collapsible, each line has a place icon that rides the compass. We have no quests yet, so it starts as pinned places and tasks. |
| **Target frame** | Clear target info [inf]. | Large and always there. | Appears only with a target, shows kind, level needed for a node, health for a creature, distance; fades with the target. (Skills card has this planned.) |
| **Buffs and cooldowns** | Cooldown sweeps on the ability bar [inf]. | Tiny icons that nobody can read; tracking via addons [inf]. | Large enough icons by text-size setting; shape badges for good or bad; one tidy row. |
| **Ability bar** | Fixed spots, muscle memory; paged bars [inf]. | Spamming a key to swap bars (the skills card's own note on ESO players binding swap to a side button; I did not re-check ESO); the planned `Shift` clash (K1). | Instant swap, no cooldown (already planned), swap by arrows/side button; slot format ready for macros. |
| **Chat and log** | In a single-player game: a record of what happened [inf]. | Missed a message and cannot find it [inf]. | An **event log** (hold `H` or open from Record) holding every toast, so nothing is lost. No chat needed. |
| **Notifications** | Short, grouped, useful (S for patterns). | Spam, overwriting, covering the action (Part 3.6 rules). | Lanes, merging, priority, per-lane switches. |
| **Menu system** | One place for related things (S: forum-level). | A maze of windows branching off each other (S: City of Heroes thread); far-away tab buttons on big screens (S: Minecraft thread). | Two hubs (3.7). |
| **Radial / quick menu** | Fast on a stick (S). | Only 4-8 slots (S); learning curve. | Used for **favourites only**: 6 starred items or 6 chosen abilities, not as the main menu. |
| **HUD edit mode** | Moving things where I like (S: WoW, FFXIV). | Edit modes that can't be used on a controller (S: FFXIV added D-pad editing), no snapping. | Edit with mouse **and** pad; snap to a grid; 4 named layouts; copy a layout to text. |
| **Tooltips / item cards** | Compare at a glance (S: show differences, not raw numbers). | Hover-only information invisible to controller users (weak source: a design-patterns reference seen in a search summary). | Same card on hover, focus and select; one-line text from data. (Bag chunk B1.) |
| **Damage and XP numbers** | Feedback [inf]. | Screen-filling numbers [inf]. | XP drops merge into one rising number; damage numbers off by default (we have no stats shown). |
| **Interaction prompt** | Clear "E: chop" [inf]. | Two things at once and E picks the wrong one [inf]. | One prompt chooses the nearest; a small list when several are in reach (UI_MAP K4). |
| **Map (big)** | Fast travel, pins, search [inf]. | Separate map screens per layer (S: Remnant). | One map with Map / Planet / Block tabs and layers, opening on your layer. |

## 3.5 One look across every screen: a theme plus a kit of pieces
**Today (read from code):** `themes/menu_theme.gd` builds one `Theme` for the old menus (teal, violet, gold, dark glass, 20 px text at 1080p, a text-size setting, a high-contrast option, named variations such as `MenuPanel`, `SlotButton`, `TabButton`); `character_screen_style.gd` holds look B's colours and sizes for the character screen only; the M map and travel panel each carry their own colour constants; the kit is cut into `assets/ui/kit_b/*.png` and used as 9-slice frames, with the known flaw that **middle ornaments stretch on wide bars**.
**Proposal [inference]:**
- **One file** (`themes/look_b.gd`) builds the whole Theme from the kit and a short list of colour and size constants, and **replaces** the second set in `character_screen_style.gd`. The old theme stays switchable by a setting ("Interface look: Anime adventure / Classic glass") until every screen is proven, as the change-checklist asks.
- **The kit of pieces** (named variations): Panel, Card, CardSelected, Slot, SlotSelected, Bar (three-part, ornaments on top), Tab, TabSelected, PrimaryButton (the Play button), Medallion, Divider, **Toast**, **Tooltip/ItemCard**, ProgressBar (thin red), HudChip, **MinimapRim**. Split any middle ornament into its own picture.
- **Settings it must obey:** text size, high contrast, UI scale (all exist). High contrast = darker ink and a plain frame.
- **Text:** look B wants a serif. The game uses Godot's built-in font only. Godot has a `SystemFont` that picks a font already on the player's PC (so no download); I have **not verified** it on Tyler's setup, so it is a "test first" item. **[inference]**
- **World-space and hologram pieces keep their own glow** (holo disc, hologram cube skin): they are objects in the world, not menus. Tyler decides.
- **Motion and sound:** one `UiFx` helper with presets so every screen feels the same.

## 3.6 The notification system (the cheapest big win)
Today: `Hud.flash(text, seconds)` writes into **one label**, so a new message replaces the old one, and about ten scripts call it (combat, god mode, M map, avatar, inventory, hub, saving, waypoints, character roster, region shell), most with their own copy of the "find the Hud" code; the photo toast and the save indicator have their own separate pop-ups.
**Proposal [inference]:** one `Notify` autoload, `Notify.post(kind, text, {icon, key, priority, seconds})`, and lanes:
| Lane | Where | Behaviour |
|---|---|---|
| **System line** | top centre, one line | Saving, god mode, hints. Replaces in place (exactly today's behaviour). |
| **Loot feed** | lower left, up to 4 rows | "+3 Ember scales"; same `key` merges and re-times; fades in about 3 s. |
| **XP feed** | beside the XP chip | "Woodcutting +25" merges into one number. |
| **Big moments** | centre top, one at a time, queued | Level-up, new ability, new region. Waits until you've been out of combat for a moment. Skippable. |
| **Photo and record** | like a loot row, with a thumbnail | Replaces the separate photo toast. |
**Rules ("never spam"):** at most 4 visible; same key merges; the oldest low-priority is dropped when more than 8 wait; higher priority jumps the queue; reduce-motion removes slides; every lane has an on/off switch; **everything is also copied to the event log**, so nothing is lost. **Compatibility:** keep `Hud.flash` as a one-line shim that forwards to `Notify`, so nothing breaks while callers move over one by one.

## 3.7 One menu stack and two hubs [inference]
- **Keep one menu stack** (it exists: pause, settings, controls, save, load, character screen). Move the **M map, travel panel and pickers onto it** so `Esc`, pause and gamepad back behave the same everywhere, and key contexts work.
- **Two hubs, plus windows:** **I = "Me"** (Roster, Gear, Look, Record, Bag, Skills: already a hub) and **M = "World"** (Map, Planet, Block, Places/Waypoints, Collection, Photos). **Windows** for things you meet in the world (crafting bench, shop, stash) open with `E` and close with `Esc`. `O`, `B` and `J` are shortcuts that open the right hub on the right tab. This answers "a single hub vs separate windows" with a hub for management and windows for interaction.
- **Esc order:** close the top screen → clear a target → open pause (UI_MAP K3).

## 3.8 Sound and motion (no lag) [inference unless sourced]
- **Animation:** open about 140 ms (a small scale-up and fade), close about 100 ms, hover is an instant highlight, a menu can be used **while** it animates, and nothing waits for an animation to end. "Reduce motion" turns slides and scales into a plain fade. No hard timing numbers were found in sources; these are my starting values to tune by feel.
- **Sound (the UI bus already exists):** a short soft tick on hover (or none), a rising chime to confirm, a falling one to cancel, a dull thud for "can't". One sound family; made from generated tones (no downloads) and a "UI sounds" volume slider. Sounds land with the visual press.
- Everything goes through the `UiFx` helper so one change retunes the game.

## 3.9 Gamepad and radial [inference]
Every screen uses Godot focus (focus neighbours, bumpers switch tabs as the character screen already does). **The M map and planet view need pad support** (they have none today). A **radial quick menu** on a held button, for **6 favourites** (items and abilities), reads from the Bag's stars and the ability bar.

## 3.10 The UI plan in chunks
| Chunk | What | Size | Lock-in / watch for |
|---|---|---|---|
| **U0** | One-page decisions (free, before skills ships): bar-swap input (not `Shift+1-3`), Num Lock default, the `Esc` order, whether the M map joins look B, minimap default turn. | S (a talk) | Cheap now, costly after the skills card ships. |
| **U1: Notify** | `Notify` autoload with lanes and the shim; port the ~10 calling files one by one; test merge, cap and priority. | S-M | Keep `Hud.flash` working. |
| **U2: Look B theme** | `look_b.gd` from the kit; **Toast, ItemCard, HudChip** variations; move Pause, Settings, Save/Load, Controls, dialogs; switchable old theme; split wide-bar ornaments. | M | **One theme file.** Do not restyle nodes one by one. |
| **U3: HUD frame** | A HUD root of **registered pieces** (id, default anchor and offset, scale, visible, opacity): health chip, hint, notify lanes, ability bar slot, target frame slot, minimap slot, tracker, XP chip. Density setting and `H`. | M | **Every piece is registered from day one**, so edit mode later is just a screen over a list. Layout lives in settings, not saves. |
| **U4: MapData + minimap + compass** | The `MapData` facade; the round minimap (crop/rotate shader, markers, filters, ring); the compass bar; edge arrows; click-through. | M-L | One map data source for minimap, M map, holo, cube. |
| **U5: M map to look B, on the stack, World hub tabs, pad support** | Re-skin and re-home the M map; tabs Map / Planet / Places / Collection / Photos; add Block when Part 2 lands. | M-L | One menu stack. |
| **U6: Key contexts** | Use `_context()` in `keybinds.gd`; Controls screen shows contexts; move the holo, map and picker keys into it; fix K1-K8. | S-M | Actions, not keys (already true). |
| **U7: Radial and gamepad pass** | Radial quick ring; pad on the M map and pickers. | M | |
| **U8: HUD edit mode** (later) | Settings → Interface → Edit HUD: outlines, drag, grid snap, scale, per-piece options, 4 named layouts, copy-as-text, pad editing. | L | Depends on U3. |
| **U9: Accessibility pass** | Shape-coded icons, high-contrast check, text sizes across look B, captions option. | S-M | |
**Order I'd run them:** U0 → U1 → U2 → U3 → U4 → U6 → U5 → U7 → U8, with U9 folded into each.

**Lock-ins (the ones Tyler asked about, plus new ones):** one theme file; one menu stack; actions instead of keys (**already true**); and I'd add **one Notify API**, **one MapData source**, **registered HUD pieces**, **text and names in data not code**, and **no information in colour alone**.

## 3.11 Concept-prompt pack: the HUD in look B (original designs, no game names)
Base to prepend: *"Hand-painted anime adventure game screenshot, sunny jungle clearing, warm light, cream parchment panels with thin gold filigree frames and small red jewels, deep red accents, 16:9, no real-world logos."*
1. **Full HUD, exploring:** *"... a heroic character seen from behind; top left a small portrait chip with a red health bar and a name ribbon; top right a round parchment minimap with a gold rim and a tiny red jewel at north, little shape icons on it; top centre a slim parchment compass bar with three tiny icons; bottom centre ten gold-framed ability slots numbered 1 to 0 and three round gem buttons (red, blue, green) to their right; lower left a short feed of two small item rows; right edge a small three-line parchment list of pinned places."*
2. **Calm (minimal) HUD:** same scene with only a thin health ribbon, a tiny compass dot row and a faint ability bar at 50% opacity.
3. **Combat state:** a creature in front, a slim parchment target frame under the compass showing a name, a thin red health bar and a small distance number; the ability bar slightly brighter with one cooldown sweep.
4. **Minimap close-up:** *"... a round parchment minimap, gold rim, ornate north jewel, soft painted jungle terrain, a thin green ring for a safe area, a gold arrow for the player, small shaped icons (tree, fish, pickaxe, leaf, creature), an edge arrow pointing to an off-map pin, a small zoom plus and minus on the rim."*
5. **Underground minimap:** same disc with a stone-grey plan of corridors, a small chip reading '-14 m' and 'Floor 2', a small up arrow where stairs are.
6. **Notification sheet:** *"... a sheet showing four notifications: a small rounded loot row ('+3 Ember scales' with a tiny scale picture), a rising XP number, a wide ribbon banner 'Level 12' with a burst of gold light and a tiny icon, and a 'New ability' card with an unlocked icon."*
7. **Radial quick menu:** *"... a round parchment wheel with six wedge slots around the character, each holding a small item icon, a gold ring marking the selected wedge, soft blur behind."*
8. **HUD edit mode:** *"... the same HUD with dotted gold outlines and small name tags on each piece, a faint grid, corner handles on one selected piece, and a small parchment toolbar with 'Layout 1 / 2 / 3 / 4', 'Reset', 'Done'."*
9. **Item card and tooltip:** *"... a small parchment card floating beside an item: elegant serif name, a coloured rarity ribbon, one line of description, a line reading 'Found: Sparring Grounds', a small 'New' dot."*
10. **Interaction prompt list:** *"... three small parchment rows near a tree and a drop: a key glyph 'E' and 'Chop', 'Pick up', each row with a tiny icon, the nearest highlighted."*

---
# REFLECTION: what I checked and what I could not

## Re-checked against the real thing
- **Code facts** (read from `/home/claude/w/wk_char/proj`, which is v3.1 plus the charscreen round): the key defaults (decoded from `project.godot` and confirmed in `settings.gd`), the hard-coded keys in the map, holo, picker and god-mode scripts, the pause menu's items, the Settings categories, the character screen's five tabs, the single-label `Hud.flash` and its ~10 calling files, the item file (11 items, no name or rarity), `rules.json` (`mode: none`), the drop table's safe zone (centre `[0,0,26]`, radius 160 m), the map picture sizes (4096 px at 1 m per pixel; the near picture 2048 px for 256 m), the stretch settings and `ui_scale`, and that the M map, planet view and picker grid contain no gamepad code.
- **Pages I opened and read:** Blizzard's Dragonflight HUD post, 80.lv, Strayspark, Nintendo Life's "26 tweaks", both Kotaku loot articles, Game Developer's "Game UI Discoveries", and three Godot docs pages (spatial shader, shading language, viewports).
- **Not changed or run:** I did not run the game, take screenshots, or edit any project file.

## Seen only through search summaries (not opened page by page; treat as leads)
Space Engineers, Kingdom Come and BG3 forum threads; NME and Sportskeeda on Genshin; Icy Veins; RuneScape dev blog, wiki and collection log; the Path of Exile guide; FFXIV forum and controller guide; Game Accessibility Guidelines; the minimap threads (Zwift, The Spike, Hytale, Monster Hunter); GameWith and Pocket Tactics on Genshin; GatherMate2; the radial-menu blogs; the City of Heroes and Minecraft threads; Digital Trends on Zelda (the page returned empty); Daggerfall guides; the Elden Ring map guides; Bugnet on UI sound; the Uni Bonn HUD study (page blocked by a bot check); Remnant and OSRS map threads.

## Could not verify or find
- How Guild Wars 2, FFXIV, Lost Ark and WoW's *built-in* minimaps handle rotation, zoom and filters (searches returned nothing usable), and Genshin's minimap rotation.
- Any shipped game with a spinnable cube map for both region and dungeon; my cube design is original, built from known parts.
- Firm timing numbers for UI animation and sound, and any study of fade-out HUDs.
- That Godot's `SystemFont` works on Tyler's PC (untested), and the real GPU cost of the cube and minimap (nothing built yet).
- I did not read the later holo, gazebo and v3.2 merge folders line by line, so screens only added there may be missing from UI_MAP.md. The skills card and its results were **not** finished when I read them (`wk_skills` did not exist), so every skills-related row is "planned" or "building" by the card, not by the code.
- No page I fetched contained instructions aimed at me. (One returned a bot-check page, which I ignored.)

---
# WHAT TO BUILD FIRST

**First (zero art, about one helper session): U0 plus U1.**
1. **U0, a 10-minute decision with Tyler before the skills card ships:** move bar swap off `Shift+1/2/3` (the run key clash), pick the `Esc` order, and decide whether the M map joins look B. Cost: nothing; lock-in: the skills card hard-codes `Shift+1-3` otherwise and every saved bar and habit follows it.
2. **U1, the `Notify` autoload with a `Hud.flash` shim (size S-M, about 1-2 hours).** It is the cheapest real fix: the skills card is about to add XP drops, level-ups and "New ability", and today they would overwrite each other and the pickup line. The shim means the ~10 current callers keep working while they move over. Lock-in to watch: keep the event-log copy from day one so messages are never lost.

**Second: B1 + B2 (item card, name, rarity, search, sorts; size S each).** They need only data fields in `items.json` and a small UI change, and they make the Bag feel finished before the collection log and stash.

**Third: U2 (look B theme for the remaining screens, size M)** because it is the most visible change, then U3 and U4 (HUD frame, MapData, minimap).

**Wait for the 8 km caves and dungeons before the cube maps (Part 2),** but do C0 (the layers schema and one hand-made test dungeon) when the first test dungeon is built, so the viewer has something real to show.

**Lock-ins in one list:** the layers file format and depth convention; one theme file; one menu stack; one Notify API; one MapData source; registered HUD pieces; item and skill text in data; per-character vs shared collection and stash; no information in colour alone.

**Needs Tyler's yes before anything starts:** the whole list above (I only propose), plus these small questions: minimap default (north-up or turning); whether the M map moves to look B; collection log and stash shared across the roster or per character; whether to try a system serif font.
