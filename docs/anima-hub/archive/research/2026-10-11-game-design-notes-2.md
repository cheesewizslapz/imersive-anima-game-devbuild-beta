# Raw research notes for report 2: Elaborate crafting system bones

Unedited notes from the research helpers, saved so the sources and extra findings are kept. The polished report is `research/2026-10-11-game-design-2-crafting-bones.md`. Treat everything here as notes, not conclusions.


---

## NOTES FILE: crafting_data_architecture_godot.md

# Crafting system "bones": data architecture and Godot implementation

Research status: ~27 tool calls. Background file skimmed (/home/claude/research_notes/MMORPG systems and feature ideas/gapfill_anime_indie_godot.md); it is about anime MMO design and Palia/Genshin crafting-adjacent features, not data architecture, so nothing was reused. Not installed anything; plugins are LIST ONLY. The official Godot docs pages for 4.7 (exporting PCKs) returned navigation only, and the official multiplayer docs were not obtained. Anything resting on a secondary source (Godot 4.7 release content comes only from cinevva.com) is flagged.

## 1. What is the smallest data model that supports many crafting styles, and how do the entities relate?

### Takeaway
Evidence from engine-agnostic discussions and shipped systems (Minecraft data packs, Evennia contrib) converges on one shape: entities are defined by tags plus quantified properties, recipes query tags/properties instead of naming items, and everything is referenced by stable IDs. The user's proposed entities (Item, Material, Property/Trait, Recipe, Station, Process, Quality, Profession) can all be expressed as a few record types with tag sets; only Recipe, Station and Process need to be distinct "verbs".

### Cited Findings
- Entities as "bags of tags": an object is defined by its tags, tags can be a set of other tags (inheritance-like reuse), tags can be added/removed at runtime (smelting removes "Ore", leaves "Iron"), and recipes match on tag sets so any ingredient with matching tags qualifies; output properties can derive from the materials used. Definitions live in data files (JSON/CSV/XML). — [GameDev.net thread "Designing a data driven crafting system using tags"](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/)
- Same thread: use stable IDs (e.g. UUIDs) not strings as tag keys because "strings will break as soon as you need to rename a tag"; hide raw IDs behind a CRUD editor tool; use quantified key/value pairs ("3 wood") rather than sets (a set dedups and loses quantity); a recipe may have several outcome sets (minimum to craft, yield when consumed, yield when broken down). Open problems named there: undefined rules for merging properties when ingredients conflict (e.g. two durability values), and ambiguous recipe templates mixing tag lists and single tags. A participant notes it closely resembles data-only components in ECS. — [GameDev.net thread](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/)
- Evennia (text-game framework) crafting contrib models "ingredient(s) + tool(s) + recipe -> object(s)": consumables are used up, tools are required but not destroyed; inputs are matched by tags (default categories `crafting_material` and `crafting_tool`), so a "bayonet" can stand in for a knife; recipes have `tool_tags`, `consumable_tags`, `output_prototypes` (a recipe can produce more than one output); lifecycle hooks `pre_craft` (validate) -> `craft` (spawn outputs; place for skill checks/randomness) -> `post_craft` (messages, delete consumables, always runs); a recipe can choose whether failed crafts consume ingredients. The page does not describe a separate quality property and states no licence. — [Evennia crafting contrib docs](https://www.evennia.com/docs/2.x/Contribs/Contrib-Crafting.html)
- Minecraft (Forge docs): most vanilla recipes are JSON, so a data pack (not a code mod) is enough to add a recipe; recipes have namespaced IDs (`examplemod:example_recipe`); recipe `type` (crafting, smelting, stonecutting) selects the matching logic via a RecipeManager; results may be a full stack object with count and NBT data; recipes can load conditionally (e.g. if another mod is present); ingredient types can check tag data. — [Forge docs: Recipes](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)
- Unity ScriptableObject equivalent: ItemData asset (name, icon, stackable, max stack), Recipe asset (array of {item reference, quantity}, result item/quantity) with `CanCraft`/`Craft`, inventory as `Dictionary<ItemData,int>`, thin CraftingManager. Pitfalls flagged: wrong inspector quantities, large recipe sets unmanageable in the inspector (custom editor suggested), full inventories blocking crafts. The article does not discuss IDs or save stability (items keyed by asset reference), and omits stack-limit and space checks. — [Wayline: Robust Crafting in Unity with Scriptable Objects](https://www.wayline.io/blog/robust-crafting-unity-scriptable-objects)

### Inferences
- Minimal entity set (my synthesis, not from one source): 
  - `ItemDef` (id, display keys, tags[], props{key:number}, stack rules). A "Material" is just an ItemDef (or a separate MaterialDef) carrying tags like `metal`, `wood` and props like `hardness`, `purity`; do not make Material a separate code class.
  - `TagDef` / `PropDef` (id, kind, optional parent tag, merge rule: sum/max/min/avg/weighted-by-quantity) — the merge rule answers the "conflicting durability" gap the forum thread left open.
  - `RecipeDef` (id, type/process id, inputs[{tag-or-item query, qty, min props}], tools[{tag}], station tag, outputs[{item/template, qty, property-derivation rules}], optional byproducts, optional required skill/profession level, unlock condition).
  - `StationDef` = tags + slots (a station is just an entity offering a tag like `forge`, `workbench`). `ProcessDef` = a named verb with rules (smelt, assemble, brew, disassemble) that selects which code resolver runs; keep to a small fixed list of resolvers, extend by data.
  - `Quality` = a numeric property on the produced item instance plus a tier-threshold table, not a class. `Profession` = a tag/skill id plus XP curve data that recipes reference as a requirement.
- Items need two layers: static definition (read-only data) and instance state (durability, rolled stats, quality, inherited traits, count). This split is what makes trait inheritance and stat stacks possible later without touching definitions.
- Trait inheritance (my synthesis): store on the instance an array of `{trait_id, source_ids, magnitude}` and compute final stats by applying an ordered modifier stack (base -> additive -> multiplicative -> override/clamp), computed on demand rather than baked, so patches to a trait definition fix old items. No source in this research documents a shipped trait-inheritance schema; treat as design recommendation.

### Gaps
- No primary source found describing quality/profession data schemas in a shipped game; Evennia's page omits quality. Property-merge rules are an open design question in the cited thread.

## 2. Resources vs JSON vs a database: which is cheapest now and easiest to migrate later?

### Takeaway
Godot custom Resources (.tres) are cheapest to start (typed exports, editor inspector, nested resources, zero parsing code) but carry two real lock-ins: path/UID-based identity and script-execution risk when loading untrusted files. JSON/CSV is the best mod and migration format. A pragmatic hybrid: author definitions as Resources (or CSV via an editor table plugin), give every definition its own stable string ID field, and keep a build step/loader abstraction so the source format can change.

### Cited Findings
- Save-format comparison (secondary source): custom Resource is the smallest code and keeps Godot types (Vector2, Color) as-is; JSON needs manual conversion and restores all numbers as floats (ints need `int()` after load); `.res` binary tamper-resists better than `.tres`. — [uhiyama-lab: Save/Load - JSON, ConfigFile, Custom Resources](https://uhiyama-lab.com/en/notes/godot/save-load-system/)
- GDQuest recommends Resources with `ResourceSaver.save()`/`ResourceLoader.load()` (use `CACHE_MODE_IGNORE` for fresh data); calls JSON better suited to web requests or exchanging data with external apps. — [GDQuest save game guide](https://gdquest.com/library/save_game_godot4)
- Item-data-as-Resource pattern in a three-layer design (Resource data / Autoload logic / Control view), where "the item's file path serves as its unique ID" — i.e. identity is tied to file location. — [uhiyama-lab: Inventory System](https://uhiyama-lab.com/en/notes/godot/inventory-system/)
- GLoot (inventory addon) defines reusable item prototypes in JSON with inheritance between prototypes ("prototrees"), and serializes inventories to dictionaries — a precedent for JSON item definitions inside Godot. — [GLoot on GitHub](https://github.com/peter-kish/gloot)
- Editor table tools exist to treat folders of Resources as spreadsheets and import/export CSV (Resources as Sheets) or hold databases of Resource tables with auto-generated row IDs and load-time validation of duplicate/missing IDs (Godot Resource Database). — [Resources as Sheets](https://github.com/don-tnowe/godot-resources-as-sheets-plugin), [Godot Resource Database](https://store.godotengine.org/asset/iffy/godot-resource-database/)
- Godot 4.6 added a feature to patch PCKs with delta encoding so patches can include only changed parts of resources; 4.6 also lets the editor manually resolve indirect missing dependencies caused by moved/renamed files. — [Godot 4.6 release page](https://godotengine.org/releases/4.6/)
- Unity-style relational approach for contrast: Minecraft stores recipes as JSON keyed by namespaced IDs. — [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)

### Inferences
- Ranking by cost-now / cost-later (my judgement): (1) Resources + explicit `id` field: cheapest now, moderate migration (write a one-off exporter that walks the folder to JSON). (2) JSON/CSV files + a loader that builds typed in-memory objects: slightly more code now, easiest to mod/migrate/diff, loses inspector convenience (an editor table plugin or small custom tool restores it). (3) SQLite/embedded DB: not worth it for a solo game at start; the in-memory dictionary-by-ID registry already behaves like a table.
- Best "start small, expand" design: put a `DefRegistry` autoload between game code and the storage format (`get_item(id)`, `find_recipes(query)`). Only the registry knows whether data came from .tres, JSON or a mod pack. That one indirection costs about an hour now and avoids a rebuild later.
- Cost-aware note (user preference): all candidate formats are free; the real cost is dev time. CSV for bulk numeric tables (balancing) and Resources for rich entries (icons, scenes) is cheap and common.

### Gaps
- No benchmark found for load time of many .tres vs JSON in Godot 4; likely irrelevant under a few thousand definitions but unverified.

## 3. Stable IDs, UIDs and lock-ins (what choices lock you in, and what preparing costs)

### Takeaway
Never use file path, node name, array index, or display name as the game-level ID. Use a short lowercase namespaced string (e.g. `base:iron_ingot`) stored as a field in the definition and in every save/recipe reference. Godot's own UIDs protect editor references from file moves but are not a substitute for a gameplay ID.

### Cited Findings
- Godot 4.4 added `.uid` sidecar files for scripts and shaders (e.g. `some_file.gd.uid`); references survive moves if the `.uid` moves with the file; `.uid` files should be committed to version control (not git-ignored) or UID references break on clone and fall back to paths, which can resolve to the wrong resource; re-save all scenes/resources after upgrading to 4.4. — [Godot blog: UID changes in 4.4](https://godotengine.org/article/uid-changes-coming-to-godot-4-4/)
- Godot 4.5: Ctrl-drag a resource into a script to preload by UID instead of path; new `duplicate_deep()` on Resource/Array/Dictionary (previously `duplicate(true)` did not reliably copy subresources inside Arrays/Dictionaries); "Paste as Unique" option in the resource picker; GDScript `@abstract` classes/methods and variadic arguments. — [Godot 4.5 release page](https://godotengine.org/releases/4.5/)
- Godot 4.6: unique node IDs that persist through renames/moves, stored in scene files (run Project > Tools > Upgrade Project Files); the page does not discuss resource UIDs directly. — [Godot 4.6 release page](https://godotengine.org/releases/4.6/)
- The tags thread recommends stable IDs over strings for tag keys and a tool to hide them; a recipe-editing UI that writes IDs avoids misspellings. — [GameDev.net thread](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/)
- Namespaced IDs are the Minecraft convention (`modid:name`), which also gives mods collision-free names. — [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)
- Shared-resource pitfall: an exported Resource default is one object shared by all scene instances (ten enemies sharing one stats resource all took damage); fixes are Local to Scene, `duplicate()` in `_ready()`, or keeping Resources read-only templates with changing values stored on the node/instance. — [Bugnet: Resource default shared across instances](https://bugnet.io/blog/how-to-fix-godot-resource-default-shared-across-instances)

### Inferences
Lock-ins ranked by (cost to prepare now) vs (cost to fix later):
| Lock-in | Prepare now | Fix later |
|---|---|---|
| Hard-coded item names/ID strings in scripts (`if item.name == "Iron"`) | Near zero: query by tag/prop or const ID table | High: grep every script, saves break |
| Unstable IDs (path, display name, index) | ~1 field + validator | Very high: every save, recipe, quest reference needs a remap table |
| Per-item scripts (one .gd per item) | Zero: use effect IDs + data params | High: logic scattered across files |
| Stats baked into scenes (mesh scenes holding damage numbers) | Low: scene holds visuals only; stats in definition | Medium-high: re-author every scene |
| No save version field | One int | Medium: must guess old formats |
| Mutating shared Resources at runtime | Separate def vs instance state | Medium: hard-to-find bugs |
| Crafting logic in UI code | Put in one `craft(request)` function | Medium |
| Localised display names used as keys | Use `name_key` | Medium |
- Cost of preparing now is small (days at most); cost of fixing unstable IDs after players have saves is the largest.
- Rule for renames: keep an `aliases`/`renamed_from` map in data so old saves migrate by ID.

### Gaps
- Did not verify whether Godot's UID system exposes a stable ID for custom Resource subclass instances without a file (it does not appear to; sub-resources have internal IDs only in the file). Check docs for 4.7.

## 4. Tags, properties, modifier stacks, and inheritance (Godot implementation specifics)

### Takeaway
No Godot-specific source defines a canonical stat-stack schema; the approach is general game architecture. Godot-specific facts to rely on: typed `@export` arrays/dictionaries on Resources, Resource-subclass registration via `class_name`, and the shared-state caveat.

### Cited Findings
- GLoot items get properties from prototypes and can inherit between prototypes; supports grid, weight and item-count constraints; serializes to dictionaries; v3.0 on master is not backwards compatible with 2.x (a version-churn risk for addon-based data). — [GLoot](https://github.com/peter-kish/gloot)
- Tags set approach and quantity loss in sets; property merge undefined — see Section 1. — [GameDev.net thread](https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/)
- Evennia: output prototypes are dict-defined and can inherit/reference existing prototype keys; skill checks/randomness belong in the craft step. — [Evennia docs](https://www.evennia.com/docs/2.x/Contribs/Contrib-Crafting.html)

### Inferences
- Suggested Godot shapes (design recommendation, no source): `ItemDef extends Resource` with `@export var id: StringName`, `@export var tags: Array[StringName]`, `@export var props: Dictionary` (StringName -> float; typed dictionaries are available in 4.4+ per general knowledge, verify in 4.7 docs). `ItemInstance` is a plain `RefCounted` or dictionary: `{def_id, qty, props_override, traits[], quality, uid}` serialised to JSON-safe dict for saves.
- Modifier stack: `Modifier {stat, op, value, source_id, priority}`; `StatBlock.get(stat)` = fold over sorted modifiers. Remove by `source_id` (equip/unequip/buff expiry). Store sources, not results, in saves.
- Tag hierarchy: store `parent` in TagDef and expand at load time into flat sets so queries are set-intersections.

### Gaps
- No tested Godot code was run; all code shapes are untested suggestions. Typed-dictionary details should be checked against the 4.7 GDScript reference.

## 5. Save-data versioning and migration; Resource security

### Takeaway
Put `save_version` in the save root from day one, save by definition ID (not Resource path), and migrate with explicit step functions. Prefer JSON/`store_var` (no object serialization) for saves, or a safe loader, because loading .tres from untrusted sources can run embedded scripts.

### Cited Findings
- Add a `save_version` field from the start and write migration logic at load; ConfigFile supplies defaults for keys missing in old files. — [uhiyama-lab save/load](https://uhiyama-lab.com/en/notes/godot/save-load-system/)
- GDQuest: keep old Resource classes as schemas for old saves, load old saves, copy data into new instances, then save to new files. — [GDQuest](https://gdquest.com/library/save_game_godot4)
- Security: text .tres files can embed GDScript that runs on `ResourceLoader.load`, so a shared save could execute code; safe-loader addons screen embedded scripts (the author describes the approach as blacklist-based and not guaranteed to stop all attacks); `FileAccess.store_var()/get_var()` disable object serialization by default; encryption keys shipped in the build only deter casual editing. — [derkork/godot-safe-resource-loader](https://github.com/derkork/godot-safe-resource-loader), [GDQuest](https://gdquest.com/library/save_game_godot4), [uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/save-load-system/)
- Minecraft-style recipe unlock tracked by recipe ID (`recipe_unlocked` advancement trigger) — saves "known recipes" as ID lists. — [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)

### Inferences
- Save shape: `{save_version, content_version, items:[{def:"base:iron_ingot", qty, props}], known_recipes:[ids], ...}`. On load, unknown IDs are kept in a "missing" list (not silently dropped) so removing a mod or content doesn't destroy data.
- Cheapest safe path: JSON saves (human-readable, diffable, mod/tool friendly) plus Resources only for shipped, trusted definitions.

### Gaps
- Official Godot docs on `ResourceLoader` security/save games were not fetched; whether Godot 4.5-4.7 changed untrusted-resource loading behaviour is unverified. Check docs for 4.7.

## 6. Inventory and crafting UI patterns in Godot

### Takeaway
Use a three-layer split (data Resources, one logic singleton owning state, Control views that redraw on a signal), and implement drag-and-drop with Control's three virtual methods. Never let UI mutate state directly.

### Cited Findings
- Three-layer inventory: Resource item data; Autoload InventoryManager holding a Dictionary keyed by item ID with all changes through it; UI GridContainer connected to `inventory_changed` and redraws; slot click calls `use_item(id)`; `item_used(item)` signal lets sound/healing systems listen. Principles listed: single source of truth, loose coupling, event-driven updates. — [uhiyama-lab: Inventory System](https://uhiyama-lab.com/en/notes/godot/inventory-system/)
- Drag and drop in Godot 4: `_get_drag_data(at_position)` (source; returns data or null), `_can_drop_data(at_position, data)` (called continuously while hovering, keep cheap), `_drop_data(at_position, data)`; `set_drag_preview(control)` for the icon; no drop callback fires on a control that rejects the drop (use the preview's `tree_exiting` to detect end of drag); `force_drag()` from `_drop_data` should be `call_deferred`; global helpers `gui_is_dragging`, `gui_get_drag_data`, `gui_is_drag_successful`, and `NOTIFICATION_DRAG_BEGIN/END`. — [DEV: Godot 4.x drag and drop](https://dev.to/pdeveloper/godot-4x-drag-and-drop-5g13)
- Godot 4.7 notes (secondary source, not verified in official notes): Control nodes can be transformed for UI animation. — [Cinevva: Godot 4.7 released](https://app.cinevva.com/news/2026-06-19-godot-4-7-released)
- Unity equivalent flags: confirmation step, full-inventory warnings, custom editor for large recipe sets. — [Wayline](https://www.wayline.io/blog/robust-crafting-unity-scriptable-objects)

### Inferences
- A crafting panel should call only `CraftingService.preview(recipe_id, inputs)` (returns predicted outputs and reasons for failure) and `CraftingService.request(...)` (see Section 8). Previews let the UI show tag/property matches without duplicating rules.
- Grid inventories: GLoot ships grid/weight constraints and UI controls if the user later decides to adopt rather than build.

### Gaps
- The official Godot Control drag-and-drop doc page was not fetched (search returned a dev.to article and doc XML mirrors); verify signatures in the 4.7 class reference.

## 7. Events/signals to connect crafting to quests and achievements; Godot addon candidates

### Takeaway
Emit one generic "game event" from the crafting service (e.g. `crafted(recipe_id, outputs, station_id)`) on an event bus autoload and let quests/achievements subscribe; conditions in quests reference IDs/tags from data. Existing quest addons use polling or query signals against game state.

### Cited Findings
- Signals decouple layers: logic announces, UI/other systems react without the logic knowing who listens. — [uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/inventory-system/)
- Questify (graph quest editor) emits query signals that the game answers, polls conditions on an interval or via `Questify.update_quests()`, injects parameters into condition values, and can serialize quest state; signals for quest start, objective added/completed, quest completed. — [Questify on GitHub](https://github.com/TheWalruzz/godot-questify)
- Minecraft ties recipe unlocking to an advancement trigger keyed by recipe ID — a data-driven link between crafting and progression. — [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)
- Godot 4.6 hides signals whose names start with an underscore from autocomplete/docs. — [Godot 4.6 release page](https://godotengine.org/releases/4.6/)

### Inferences
- Event payload should be IDs and numbers only (JSON-serializable), so the same event can later cross the network or be logged for achievements. Quest conditions then read "crafted any item with tag `weapon` ≥ 3 times", not "crafted Iron Sword".

### Gaps
- No source found comparing event-bus patterns specifically for Godot crafting; the above is design guidance.

## 8. Single-player-first but multiplayer-ready; mod friendliness

### Takeaway
Funnel every state-changing action through one command function that takes (actor_id, command dict) and returns a result; in single-player it runs locally, in multiplayer the same function runs on the server. Keep definitions and saves as plain data so mods can add content without code.

### Cited Findings
- Forum advice on server-authoritative RPCs in Godot: use the default `authority` RPC mode for server-to-all calls and `any_peer` for client input that the server verifies; `call_local` for critical server actions, `call_remote` for client-facing effects; reliable for critical actions, unreliable for frequent ones; always specify RPC arguments explicitly. Poster notes tension between "trust the client" (from Roblox experience) and strict authority; the thread gives no concrete validation checks. — [Godot forum thread on RPC and server authority](https://forum.godotengine.org/t/im-trying-to-understand-the-logic-and-use-cases-of-rpcs-in-relation-to-server-authoritative-gameplay-on-a-dedicated-server/86218)
- Godot 4.5 and 4.6 release pages do not mention networking/multiplayer changes. — [4.5](https://godotengine.org/releases/4.5/), [4.6](https://godotengine.org/releases/4.6/)
- Modding in Minecraft works because recipes are JSON in data packs with namespaced IDs and conditional loading. — [Forge docs](https://docs.minecraftforge.net/en/latest/resources/server/recipes/)
- Godot has a documented "Exporting packs, patches, and mods" page (versions 4.5, 4.6, 4.7 exist), but its body was not retrievable here (fetch returned navigation only). — [Godot docs: exporting PCKs (4.7)](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_pcks.html)
- Godot 4.6 delta-encoded patch PCKs. — [4.6 release page](https://godotengine.org/releases/4.6/)
- Safe-loading concern also applies to mods: safe-resource-loader's author says it can help prevent cheating in multiplayer games and screens embedded scripts. — [derkork/godot-safe-resource-loader](https://github.com/derkork/godot-safe-resource-loader)

### Inferences
- Command pattern sketch (design, untested): `func execute(cmd: Dictionary) -> Dictionary` with `{type:"craft", actor, recipe_id, station_id, input_refs}`; validate (known IDs, actor owns inputs, station in range, unlocked) -> mutate state -> emit events -> return result. UI only builds the dict. Multiplayer later: client sends via `@rpc("any_peer","call_remote","reliable")` to the server, which calls the same function and replicates results. Randomness (quality rolls) must use a server-side RNG with the seed stored in the command result.
- Never trust Resource-based mod content as code-free: if mods are wanted, accept JSON/CSV data (inert) and treat PCK/Resource packs as trusted-only content, since .tres/.pck can carry scripts.
- Single-player cost of this discipline: small (one extra function boundary); retrofit cost is large because UI and game objects tend to mutate state directly.

### Gaps
- Official Godot high-level multiplayer docs content was not obtained (earlier researchers also hit navigation-only). No confirmed 4.7 multiplayer changes found; the 4.7 article from Cinevva does not mention any. Check the official 4.7 changelog/migration guide before relying on `MultiplayerSynchronizer`/`MultiplayerSpawner` behaviour.
- Mod PCK security details (`load_resource_pack`, replace_files) not retrieved.

## 9. Plugin/asset candidates (LIST ONLY, not recommendations)

| Name | Category | Licence | Godot version stated | URL |
|---|---|---|---|---|
| GLoot (Universal Inventory System) | inventory, grid/weight constraints, JSON item prototypes | MIT | 4.4 and newer (v3.0 on master breaks 2.x) | https://github.com/peter-kish/gloot |
| Dialogue Manager (Nathan Hoad) | dialogue | MIT | v4: Godot 4.6+; v3.10: 4.4-4.5; v3.3: 4.3 | https://github.com/nathanhoad/godot_dialogue_manager |
| Dialogic 2 | dialogue / visual novel / characters | MIT (example font Roboto under Apache 2.0) | at least 4.5; project says Alpha/Beta stages | https://github.com/dialogic-godot/dialogic |
| Questify | graph quest editor | MIT | "Godot 4"; bundled translation plugin 4.4+; exact range not stated | https://github.com/TheWalruzz/godot-questify |
| Resources as Sheets (don-tnowe) | database editor, CSV import/export | MIT | "Godot 4" | https://github.com/don-tnowe/godot-resources-as-sheets-plugin |
| Godot Resource Database (iffy) | database editor, tables with generated IDs and validation | MIT | minimum 4.4 stated; compatibility list unclear | https://store.godotengine.org/asset/iffy/godot-resource-database/ |
| Godot Safe Resource Loader (derkork) | security, load untrusted resources | MIT | not stated on page | https://github.com/derkork/godot-safe-resource-loader |
| Expresso Inventory System | inventory | not checked | not checked | listed in search: https://docsearch.algolia.com/mcp/docs/repo/expressobits/inventory-system |
| Modular inventory (alvlp) | inventory | not checked | not checked | https://alvlp.codeberg.page/modular-inventory/ |
| Antipixel Inventory System | inventory | not checked | not checked | https://antipixel-games.itch.io/antipixel-inventory-system-godot |
| EasyBag | inventory | not checked | not checked | https://store.godotengine.org/asset/newderfolder/easybag/ |

Notes: Godot 4.7 reportedly replaced the in-editor Asset Library with a new Asset Store (secondary source: [Cinevva](https://app.cinevva.com/news/2026-06-19-godot-4-7-released)); store.godotengine.org URLs in results are consistent with that. Licences and version claims above come from each project's page as summarized by fetch; re-check on the repo before use. Did not find a dedicated, well-known crafting-recipe addon for Godot 4 in this pass (gap).

## 10. What can be verified about Godot features vs what to check for 4.7

### Takeaway
Verified from official release pages: 4.4 UID sidecars, 4.5 `duplicate_deep()`/`@abstract`/variadic/UID preload, 4.6 unique node IDs and delta patch PCKs. For 4.7, only a secondary news article was found; it lists rendering/editor/web/input changes and states no specific breaking changes, and says nothing on Resources/UIDs/multiplayer.

### Cited Findings
- Godot 4.7 stable shipped June 19, 2026 (1,265+ fixes, 309 contributors); includes new Asset Store, AreaLight3D, HDR output, MeshLibrary editor, Control transforms; "API stability promise has held since 4.5". Nothing on Resources/GDScript/UIDs/multiplayer. — [Cinevva](https://app.cinevva.com/news/2026-06-19-godot-4-7-released) (secondary source; official 4.7 page not fetched)
- A 4.7.2 maintenance release exists (search listing only, content not read). — [GameDev.net news](https://gamedev.net/news/5172-godot-engine-472-stable-released/)
- Official docs URLs exist for 4.7, e.g. exporting packs; bodies were not retrievable via fetch. — [docs 4.7 exporting PCKs](https://docs.godotengine.org/en/4.7/tutorials/export/exporting_pcks.html)
- ResourceUID class docs exist for 4.5 and 4.6. — [ResourceUID 4.6](https://docs.godotengine.org/en/4.6/classes/class_resourceuid.html)

### Inferences
- Checklist to verify in official 4.7 docs/changelog before committing: (a) typed Dictionary syntax and `@export` behaviour; (b) `ResourceLoader` behaviour with untrusted .tres; (c) `Resource.duplicate_deep()` semantics; (d) `.uid` handling for custom Resources and `ResourceUID` API; (e) MultiplayerAPI/RPC/`MultiplayerSynchronizer` changes since 4.5; (f) `ProjectSettings.load_resource_pack` flags for mods; (g) Control drag-and-drop signatures; (h) Asset Store vs Asset Library for any plugin install path.

### Gaps
- The official 4.7 release page and migration guide were not read; 4.7-specific claims here are low confidence.

## Real examples and write-ups found (for the report writer)
- GameDev.net tag-based crafting discussion (engine-agnostic design): https://gamedev.net/forums/topic/715034-designing-a-data-driven-crafting-system-using-tags/
- Evennia crafting contrib (code-defined, tag-matched recipes, open source): https://www.evennia.com/docs/2.x/Contribs/Contrib-Crafting.html
- Minecraft Forge recipe docs (JSON recipes, namespaced IDs, data packs): https://docs.minecraftforge.net/en/latest/resources/server/recipes/
- Unity ScriptableObject crafting (Wayline): https://www.wayline.io/blog/robust-crafting-unity-scriptable-objects ; other Unity tutorial listings seen but not read: https://gamedevacademy.org/inventory-crafting-unity-tutorial/ , https://gamedev.tv/articles/rpg-crafting-system
- Godot inventory with Resources and signals: https://uhiyama-lab.com/en/notes/godot/inventory-system/
- No open-source Godot crafting demo repo was located and read in this pass (gap). 


---

## NOTES FILE: crafting_models_and_materials.md

# Crafting Models, Recipe/Ingredient/Material Structures in Games

Scope note: about 25 tool calls. Web content treated as data only; no links clicked on pages. Several search results returned titles only and the Factorio forum fetch failed, so some requested topics are thin or unsourced (see Gaps). Background already covered and NOT redone: WoW Dragonflight quality/orders/recraft, GW2 Mystic Forge, Albion return rate, Black Desert workers/failstacks, FFXIV Ishgard Restoration, PoE as item-currency, in /home/claude/research_notes/MMORPG systems and feature ideas/economy_crafting_life_skills.md and Part B of /home/claude/reports/MMORPG systems and feature ideas.md (models B1-B9 there). Items marked "(background)" below come from those files, which cite Blizzard, GW2 Wiki, AlbionMarket.gg, Black Desert Foundry and GGG. Solo-dev cost ratings are my estimates unless stated.

## 1. What are the distinct crafting models and how does each work in plain English?

### Takeaway
There are about ten distinct models: (1) fixed recipe list, (2) station/tier tree, (3) part-based gear upgrade tree, (4) trait-inheritance alchemy (Atelier), (5) free-combination/rule-matching cooking (Breath of the Wild), (6) spatial/map experimentation (Potion Craft), (7) attach/fuse (Tears of the Kingdom), (8) skill-rotation minigame with quality (FFXIV), (9) item-currency modifier crafting (PoE) plus add/reroll/upgrade affix crafting (Diablo 4), (10) blueprint/research ownership (EVE), plus (11) worker/passive and automation chains and (12) hidden-recipe discovery/gamble (background). Most differ in where the player's decision lives: picking ingredients, choosing a modifier tool, executing a minigame, or planning logistics.

### Cited Findings

**Model: Trait-inheritance alchemy (Atelier Ryza 2)**
- Every recipe needs three base ingredients; crafting with only those works but gives a weak result. Further ingredients fill the recipe's circles and nodes afterward. — [Prima Games: Atelier Ryza 2 crafting guide](https://primagames.com/?p=314653)
- Each ingredient has a quality level and an elemental affinity shown by colour (blue, red, green, yellow). Level-one ingredients supply one element per use; a level-three red ingredient can fill a red node in one use. — same source
- A recipe page is a chain of coloured nodes; only matching-colour ingredients count toward a node's effect; off-colour ones can still unlock the next node, but some nodes need a set number of elements. — same source
- Each synthesis has an ingredient cap; higher-level ingredients use fewer slots; gems can rebuild the cap. — same source
- Each ingredient raises item quality; skill-tree nodes can push quality to 999+; higher quality improves equipment parameters and raises the maximum level a trait can reach. — same source
- An item can hold up to three traits; adding one needs enough matching elemental ingredients in a trait node; trait slots start locked and are unlocked via rebuilding; to get a specific trait, use ingredients that already carry it. Equipment traits boost stats; usable-item traits give temporary battle effects. — same source
- Loops: recipe morph (following nodes turns a recipe into another and unlocks it), gathering loop (better tools gather better ingredients), rebuild loop (gems unlock cap and trait slots). — same source
- Other Atelier-series pages came up in search (Sophie, Firis, Yumia, Ayesha) but were not fetched; I can only vouch for Ryza 2 specifics. — [search results only](https://steamcommunity.com/app/527270/discussions/0/2425614539585240207)

**Model: Open combination with rule-matching (Breath of the Wild cooking)**
- Up to five Materials go into a pot. Results are Meals, Elixirs (need a critter plus a monster part), Fairy Tonics, Dubious Food (invalid combos) or Rock-Hard Food. — [Zelda Wiki: Cooking in BotW](https://zeldawiki.wiki/wiki/Cooking_in_Breath_of_the_Wild)
- Recipes are checked in priority order; each unique material counts once; some recipes need specific ingredients, others accept any in a category. — same source
- Effects stack by points: materials add points toward an effect level and thresholds raise the level; mixing effect categories removes all added effects. — same source
- Critical bonus: each unique material gives a base 5% chance of one bonus (extra life, longer duration, stronger effect); Dragon Parts and Star Fragments give 100%; only one bonus per dish. Monster Extract replaces crits with a random change and sets duration to 1, 10 or 30 minutes. — same source
- Sell price is total ingredient value times a multiplier from 1.5 (one ingredient) to 2.8 (five). — same source
- A Tears of the Kingdom cooking page also exists (not fetched). — [search result](https://zeldawiki.wiki/wiki/Cooking_in_Tears_of_the_Kingdom)

**Model: Spatial / map experimentation (Potion Craft)**
- Every potion starts at the centre of an Alchemy Map; each ingredient moves the brew along a path; grinding in a mortar extends reach; boiling locks in the current effect; hazard zones (skull areas) ruin the potion if you stay too long; discovered recipes save to a recipe book. — [HackerNoon review of Potion Craft](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- The reviewer calls it simple, satisfying and easy to understand; design intent is the reviewer's reading, not a developer statement. — same source

**Model: Attach / fuse (Tears of the Kingdom)**
- Fuse attaches objects to weapons, shields and arrows. Each material adds a Fuse Attack Power value; weapon-on-weapon fusing combines attack additively and usually raises range; gems on a weapon turn it into a Fire/Ice/Thunder rod; arrows take materials like Fire Fruit or Bomb Flowers. — [Nintendo Wire: Basics of Fusing](https://nintendowire.com/guides/the-legend-of-zelda-tears-of-the-kingdom/basics-of-fusing/)
- A fused weapon tends to break before its base weapon; a fused object can be destroyed from the menu to free the base. — same source

**Model: Station tier tree (Valheim)**
- A Workbench is upgraded by building extension pieces within its radius, each level unlocking recipes: L1 workbench (10 Wood, needs roof); L2 Chopping Block (10 Wood, 10 Flint); L3 Tanning Rack (hides, leather scraps); L4 Adze (needs a Forge nearby; Fine Wood, Bronze); L5 Tool Shelf (Iron, Obsidian from the Mountain biome; unlocks equipment upgrades). Higher benches also let you upgrade and repair gear. — [GameSpot: Valheim Workbench Upgrades](https://gamespot.com/articles/valheim-workbench-upgrades-how-to-enhance-your-crafting-station-to-level-5/1100-6488182/)
- Note how the station tier is gated by biome materials, tying crafting progress to exploration. (Observation from the same page: Obsidian only in the Mountain biome.)

**Model: Part-based gear upgrade tree (Monster Hunter Wilds)**
- Weapons are forged at a smithy from 14 weapon-category trees; base weapons sit on the left; upgrades are nodes to the right; forging an upgrade replaces the weapon it is based on; costs are Zenny plus monster parts/materials; the full list is visible once you have at least one required resource; a wishlist notifies you when you can afford an upgrade. — [Prima Games: MH Wilds weapons](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)
- That page does not cover armour, decorations or melding; those were not retrieved. Search results listing armour upgrade guides: [Sportskeeda](https://www.sportskeeda.com/esports/monster-hunter-wilds-how-upgrade-armor) (not fetched).

**Model: Skill-rotation minigame with HQ quality (FFXIV)**
- Craft has Progress (finish when full), Quality (raises HQ chance; for collectables it becomes a score), Durability (each action normally costs 10; hits 0 and the craft breaks unless progress completes that step) and CP (spent per skill). — [Icy Veins: FFXIV Crafting Basics](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv)
- HQ items give more experience, sell for more and have higher stats; HQ materials can be chosen as inputs to start with more quality; Trial Synthesis lets players test rotations without risking materials. — same source
- Typical rotation: build progress, restore durability, stack Inner Quiet while raising quality, spend stacks on Byregot's Blessing, finish. — same source

**Model: Modifier / currency crafting (Path of Exile) and affix crafting (Diablo 4)**
- PoE actions: Transmutation (normal to magic, 1-2 mods), Alteration (reroll magic mods), Augmentation (add mod to magic), Alchemy (normal to rare, 3-6 mods), Scouring (remove all mods), Regal (magic to rare plus a mod), Chaos (reroll a rare), Annulment (remove one random mod), Exalted (add one mod to a rare), Divine (reroll mod values). — [Maxroll: PoE crafting resources](https://maxroll.gg/poe/resources/crafting-resources)
- PoE layers: essences (guarantee one mod), a crafting bench (fixed-cost specific mods, including meta mods that lock prefixes/suffixes), Delve fossils (boost chance of tagged mods tenfold and block other tags), Harvest (guaranteed tag reforges), Vaal Orb corruption (one random permanent outcome, can brick the item), and a free external planner, Craft of Exile. — same source
- Item-currency philosophy and sink effects: (background) [GGG Dev Diary](https://pathofexile.com/forum/view-thread/55102)
- Diablo 4 Tempering: at a Blacksmith, reusable Temper Manuals (drop from almost any source) add one affix at a time from a category; most items take affixes from one category, Ancestral items from two; affixes can be rerolled up to a limit. Masterworking: late-game upgrade of existing affixes through 12 ranks, every fourth rank a large boost; costs gold, common materials and a Pit item. Details are from a Season 4 PTR description and may have changed. — [Prima Games: D4 Tempering and Masterworking](https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained)

**Model: Blueprint ownership and research (EVE Online)**
- A blueprint plus materials builds an item. A Blueprint Original (BPO) has unlimited runs; a Blueprint Copy (BPC) has a fixed number of runs and can be sold only by contract. — [EVE University Wiki: Blueprint](https://wiki.eveuniversity.org/Blueprint)
- Material Efficiency (ME) cuts materials, Time Efficiency (TE) cuts time; both start at 0% on a new T1 BPO and are raised by research; a copy keeps the original's ME/TE. — same source
- Copying makes BPCs without consuming the original. Invention makes higher-tier (T2) items from a BPC; each attempt uses one run whether it succeeds or fails; invention is the only route for T2 manufacturing (T2 BPOs are extremely rare). — same source

**Models covered in background (see existing notes):** quality-from-skill-vs-difficulty (WoW), commission orders, recraft, hidden-recipe Mystic Forge gamble, return-rate refining with regional bonus and focus (Albion), worker passive production (Black Desert), community-goal turn-ins (FFXIV), failstack enhancement (BDO).

### Inferences
- Taxonomy for a decision table: (A) lookup recipes, (B) tiered stations, (C) loot-part trees, (D) property inheritance, (E) free combination with rule matching, (F) spatial experimentation, (G) attach/socket, (H) minigame-to-quality, (I) modifier/reroll currencies, (J) blueprint/research, (K) idle workers, (L) automation chains, (M) hidden discovery. Atelier, BotW and Potion Craft are all "ingredient properties decide the result" but differ in how much the player sees before committing.
- Stated "decision locations": Atelier = which ingredients carry which traits; BotW = which category mix; Potion Craft = path through space; ToTK = what you carry into a fight; FFXIV = execution under CP/durability constraints; PoE/D4 = which tool and when to stop (risk); EVE = long-term asset planning.

### Gaps
- No fetched source for Factorio design principles (forum fetch failed) or Satisfactory/automation chains.
- No fetched source for Minecraft/Terraria crafting stations.
- Black Desert/Fantasy Life/Palia material-property inheritance beyond the Palia cooking page was not found; Palia page did not explain star quality or buffs.
- Fantasy Life i was searched, but no usable page was fetched.

## 2. For each model: best games, why players like it, data volume, solo-dev cost

### Takeaway
Cheapest, highest-leverage options for a solo dev are fixed recipes plus station tiers, a small property/trait system (Atelier-lite) and rule-matching cooking. Expensive in content are part-based gear trees (one unique monster per tree) and modifier-pool systems (hundreds of affixes). Minigames cost engineering, not content.

### Cited Findings
- Monster Hunter content burden: 14 weapon trees each with branching nodes needing monster-specific parts; the game shows a wishlist and hides requirement lists until you have found at least one needed resource. — [Prima Games](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)
- PoE crafting needs a large mod pool with tags (fossils target tags; Harvest reforges by tag), tiered currencies and a bench of recipes, and the community relies on an external simulator (Craft of Exile). — [Maxroll](https://maxroll.gg/poe/resources/crafting-resources)
- Atelier needs per-ingredient data: a level, an element colour, and carried traits; per-recipe data: base ingredients, node chain, element requirements. — [Prima Games](https://primagames.com/?p=314653)
- BotW cooking needs only category/priority rules and per-material effect points rather than a recipe per outcome; each dish's value follows a formula (ingredient values x count multiplier). — [Zelda Wiki](https://zeldawiki.wiki/wiki/Cooking_in_Breath_of_the_Wild)
- Valheim food: three food slots, each food with its own digest time; food raises max health, max stamina and passive regen; each biome has a tier of food; recipes unlock automatically when ingredients are found. — [Corrosion Hour: Valheim food](https://www.corrosionhour.com/how-does-food-work-in-valheim/)
- Palia cooking: recipes must be learned (shop, world, quests), then a timed multi-step minigame (chopping, stirring, flipping, rolling, baking); failing the timer gives Ruined Food; players on the same plot get the same quality and quantity. — [Palia Wiki: Cooking](https://palia.wiki.gg/wiki/Cooking)

### Inferences (solo-dev cost and data volume; my estimates)
| Model | Best examples | Why players like it | Data volume | Solo cost |
|---|---|---|---|---|
| Fixed recipe list | Valheim, most RPGs | Clear goals, wish-lists | 1 row per item | Very low |
| Station/tier tree | Valheim workbench | Physical base growth, exploration-gated progress | 1 row per station tier | Low |
| Part-based gear tree | Monster Hunter | Hunt-to-craft loop, bosses become shopping lists | Tree per weapon class x monster parts | Medium-high (content) |
| Trait inheritance | Atelier Ryza 2 | Deep min-max, every item feels authored by you | Ingredient table + trait list + recipe nodes | Medium (UI heavy) |
| Rule-matching cooking | BotW/TotK | Experiment feels inventive; few recipes yield many outcomes | Category rules + effect tags | Low-medium |
| Map experimentation | Potion Craft | Tactile, instantly readable | Ingredient vectors + map regions | Medium (art/UI) |
| Fuse/attach | ToTK | Emergent play with world objects | Value per material; special cases | Medium |
| Minigame to quality | FFXIV, Palia | Skill expression | Few skill actions + formulas | Medium (balance) |
| Modifier currencies | PoE, D4 | Gambler/planner depth, long-tail endgame | Large affix pool, tags, weights | High (balance/testing) |
| Blueprint/research | EVE | Long-term investment | Research tiers | Medium; mostly multiplayer value |
| Idle workers | Black Desert | World works while away | Formulas only | Low |
| Hidden discovery | GW2 Mystic Forge | Discovery thrill | Lookup table | Low (hints needed) |

### Gaps
- No postmortem-quality source on development effort for any of these systems; costs above are judgement.

## 3. Which models combine well and layer onto a minimal core without a rebuild?

### Takeaway
A sturdy minimal core is: item = base ID + a small list of properties (quality number + up to N tags/traits), recipes = data rows with ingredient slots (specific or category). Everything else is a layer reading or writing those properties: station tiers gate recipes, cooking rules read ingredient tags, enhancement/recraft rewrites traits, workers just execute a recipe over time.

### Cited Findings
- Atelier layers on top of a basic recipe: three base ingredients suffice, extra ingredients add quality and traits on top, and traits upgrade through rebuild unlocks — a layered "optional depth" structure. — [Prima Games](https://primagames.com/?p=314653)
- WoW layered recrafting, crafting orders and optional reagents onto the older profession system (background). — [Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions)
- Diablo 4 layered Tempering and Masterworking in a later season on top of affix-bearing items. — [Prima Games](https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained)
- PoE: base-modifying and mod-modifying tools stack in order (bench, essences, fossils, Harvest), each editing the same item. — [Maxroll](https://maxroll.gg/poe/resources/crafting-resources)
- ToTK fuse works as a second layer on existing weapons and keeps the base item separate (removable). — [Nintendo Wire](https://nintendowire.com/guides/the-legend-of-zelda-tears-of-the-kingdom/basics-of-fusing/)
- Valheim ties station levels to later materials from new biomes, allowing station tiers to be added without changing recipes. — [GameSpot](https://gamespot.com/articles/valheim-workbench-upgrades-how-to-enhance-your-crafting-station-to-level-5/1100-6488182/)

### Inferences
- Design the item data model first (these are hard to retrofit): quality as a number, traits as a list with source, crafting history, stack key. Later features that need it: recraft, fuse, enhancement, cooking buffs, trait inheritance.
- Good combinations: station tiers + fixed recipes (core); + quality number from ingredient quality (WoW-lite/Atelier-lite); + trait inheritance with a cap of 2-3 slots; + cooking as tag rules feeding buffs (Valheim-style three-slot food limits stacking); + idle workers running ordinary recipes; + hidden discovery for a few special recipes (journal hints).
- Poor combinations without care: PoE-style modifier gambling plus trait inheritance (two randomness sources fighting over the same item); part-based monster trees plus procedural loot (both want to own gear identity); deep minigames plus workers (minigame cannot run unattended; give workers a fixed average quality).
- Models that can be bolted on later: recraft, fuse, workers, discovery lookups, food buffs. Hard to retrofit: item property schema, tier ladder values, hidden-vs-listed recipe visibility (background).

### Gaps
- Automation chains (Factorio-style) and procedural item generation (Borderlands-style, roguelike loot) were not sourced in this session; recommend a follow-up fetch.

## Source list
- [Prima Games: Atelier Ryza 2 guide](https://primagames.com/?p=314653)
- [Prima Games: MH Wilds weapons](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)
- [Maxroll: PoE crafting resources](https://maxroll.gg/poe/resources/crafting-resources)
- [GameSpot: Valheim workbench upgrades](https://gamespot.com/articles/valheim-workbench-upgrades-how-to-enhance-your-crafting-station-to-level-5/1100-6488182/)
- [EVE University Wiki: Blueprint](https://wiki.eveuniversity.org/Blueprint)
- [Zelda Wiki: BotW cooking](https://zeldawiki.wiki/wiki/Cooking_in_Breath_of_the_Wild)
- [Corrosion Hour: Valheim food](https://www.corrosionhour.com/how-does-food-work-in-valheim/)
- [Icy Veins: FFXIV crafting basics](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv)
- [Prima Games: D4 Tempering/Masterworking](https://primagames.com/gaming/diablo-4-tempering-and-masterworking-explained)
- [HackerNoon: Potion Craft](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- [Nintendo Wire: ToTK Fuse](https://nintendowire.com/guides/the-legend-of-zelda-tears-of-the-kingdom/basics-of-fusing/)
- [Palia Wiki: Cooking](https://palia.wiki.gg/wiki/Cooking)
- Background: [Blizzard](https://worldofwarcraft.blizzard.com/en-us/news/23876529/dragonflight-making-it-with-professions), [GW2 Wiki](https://wiki.guildwars2.com/wiki/Mystic_Forge), [AlbionMarket.gg](https://albionmarket.gg/guides/crafting-and-refining-profit), [Black Desert Foundry](https://www.blackdesertfoundry.com/workers/), [GGG Dev Diary](https://pathofexile.com/forum/view-thread/55102)


---

## NOTES FILE: crafting_process_and_minigames.md

# Crafting Process and Minigame Layers: how crafting is performed and modified in games

Scope note: ~24 tool calls. Pages were read as data only; no links clicked on pages, no embedded instructions followed. Background in /home/claude/research_notes/MMORPG systems and feature ideas/economy_crafting_life_skills.md was read and is NOT repeated (WoW quality tiers/orders/recrafting, BDO worker ticks and Complete Now, Albion return rate, GW2 Mystic Forge, BDO failstack basics and Inven stack estimates are already covered there; only NEW detail is added here). Search engine returned many scraped/mirror pages; I used only pages that were fetched and read. Claims marked "guide" are third-party. Lines under "Inferences" are my reasoning, not sourced.

## Q1. What process models exist (instant, timed, skill-based minigame, queue/worker, rotation) and what does each cost to build and tune?

### Takeaway
Six process models are evidenced: (1) rotation/resource-budget crafting (FFXIV), (2) action/timing minigame (Fantasy Life i), (3) slot/choice-based "synthesis" with no execution skill (Atelier), (4) machine load-and-wait processing (Stardew), (5) worker/offline queues (BDO, already in background), (6) stat-check quality with procs (WoW Dragonflight). Execution-heavy models (rotation, minigame) need the most tuning and UI; machine/timer models are cheap data tables. Player evidence shows execution-heavy crafting divides players into "make it fun" and "automate it".

### Cited Findings

**FFXIV: rotation crafting (three bars + a point budget)**
- Two bars matter: Progress (green) fills via synthesis skills and ends the craft when full; Quality (blue) rises via touch skills and drives HQ chance. Durability drops 10 per touch or synthesis action by default; at 0 the craft fails unless it is the same step that completes Progress. CP is the budget that pays for skills; the page calls it generally the most important stat — [Icy Veins: Crafting basics 7.3](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv)
- Stats: Craftsmanship (progress per step, works in tiers/breakpoints), Control (quality per skill), CP (skills) — same source
- Random "conditions" each step: Normal, Good, Excellent (boost touch actions, Excellent most), Poor (weakens touch; per the page only appears after Excellent). Some skills require Good/Excellent. "Observe" does nothing for one step purely to re-roll condition — [Icy Veins: Crafting basics](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv); [Icy Veins: Skills guide](https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv). (The pages do not list the other condition variants the live game has; not verified here.)
- Buff/combo vocabulary: Inner Quiet stacks up to 10 from touch actions and raises later quality; Byregot's Blessing spends the stacks; Great Strides buffs only the first quality skill used (3 steps); Innovation quality buff 4 steps; Veneration progress buff 4 steps; Waste Not halves durability loss for 4 steps (Waste Not II: 8); Master's Mend restores 30 durability; Muscle Memory and Reflect are first-step-only openers (Reflect costs 6 CP and starts with 2 Inner Quiet); Final Appraisal stops the craft from finishing early; Trained Eye lets overleveled crafts finish in two buttons while HQ — [Icy Veins: Skills guide](https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv)
- Collectables turn quality into a numeric "collectability" score used for NPC turn-in rewards instead of HQ%; Specialist "souls" (up to 3 equipped, bought with scrips) give flat stats, e.g. Soul of the Blacksmith +20 Craftmanship, +20 Control, +15 CP — [Icy Veins: Crafting basics](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv)
- Player reaction (old forum thread, 8 pages, no dev reply captured on page 1): OP argues crafting "should either be interactive or automated"; proposes an automated bulk mode with 50% failure offset by a purchasable manual; others call leveling "how long you can keep pressing a key"; a poster wants HQ to reward skilled play rather than dice/gear; others say results feel luck-driven — [FFXIV Forum: Crafting needs to be fun or needs to be automated](https://forum.square-enix.com/ffxiv/threads/29438-Crafting-needs-to-be-fun-or-needs-to-be-automated.) (single thread, dated; opinion)

**Fantasy Life i: timing/action minigame with party support**
- Five crafting Lives (Alchemist, Artist, Blacksmith, Carpenter, Tailor on the guide page); each craft has three activities; you fill a completion gauge to 100% within a set number of turns; finishing in fewer turns improves quality — [GamerGuides: Crafting system explained](https://www.gamerguides.com/fantasy-life-i-the-girl-who-steals-time/guide/getting-started/introduction/crafting-system-explained)
- Each turn lists tasks; a timer depletes and faster completion fills more gauge; you move between stations. Input types: plain press, hold (green-highlighted tasks), rapid tap to fill a bar, rotate analog stick. Blacksmith example: hammering (press/tap), heating (hold), quenching in water (hold) — same source
- Support stat instead of skipping: up to two same-Life Buddies assist; first adds half its crafting stat, second one-fourth (two Buddies at 400 add 300); Buddies can be equipped with tools; buddy skills unlock with relationship — same source
- Stations: each guild has a table for its Life; non-guild tables let you make anything — same source
- Page does NOT cover: other Lives' minigames, quality formula beyond turn count, automation.

**Atelier Ryza 3: slot-based synthesis, no execution test**
- Each item has at least three slots (Effects, Traits, Quality); placing the correct material unlocks adjacent slots (described as working "like a skill tree"); effects need materials of the matching element; materials pass traits to the product; rare Super Traits are saved for important items; an extra Recipe slot can yield a different item; an Auto-Add option fills slots for the best result — [GINX: Atelier Ryza 3 synthesis explained](https://www.ginx.tv/en/atelier-ryza-3-synthesis-system-explained)
- Page does not cover failure, recipe discovery, or cost/effect-level math.

**Stardew Valley: machine load-and-wait**
- A processing machine takes one loaded input and converts it after a set time (unlike Bee House which self-produces). Times: Keg wine ~6.25 days (10,000 min), beer ~1.1 days, mead 10 h, coffee 2 h; Preserves Jar pickles/jelly 2-3 days, caviar 4 days. Time passes faster overnight in clock terms (hours are 60 min from 6AM-2AM, 100 min from 2-6AM) — [Stardew Valley Wiki: Artisan Goods](https://stardewvalleywiki.com/Artisan_Goods)
- Quality inheritance is selective: most goods ignore input quality; Loom wool quality changes chance of 2 cloth (silver 10%, gold 50%, iridium 100%); Large Milk always gives gold cheese — same source
- Passive profession multiplier: Artisan gives +40% sell price on most processed goods — same source
- Cask aging as a second timed layer that upgrades quality tiers: wine silver at 14 days (x1.25), gold at 28 (x1.5), iridium at 56 (x2); cheese silver 3 days, gold 7, iridium 14 — same source

**WoW Dragonflight: stat-check quality with procs (no execution)**
- Higher-quality reagents can raise skill substantially (guide example: +100 skill from Bronze to Gold reagents); a Finishing Reagent (Illustrious Insight) adds +30 skill; Inspiration only helps when recipe difficulty exceeds your skill; Multicraft does not apply to crafted gear (consumables/reagents only); the guide flags the UI as "a bit daunting" and Profession Knowledge as almost entirely weekly-gated — [Wow-Professions: Dragonflight crafting overview](https://www.wow-professions.com/guides/dragonflight-crafting-system-overview) (third-party guide; Concentration and Patron orders not on that page)
- Official description of quality tiers, procs, crafting orders and recrafting is in the existing background note (Blizzard blog); not repeated.

**Process-system cost opinion**
- A 2018-era design column argues crafting works as core or as side system but should not displace exploration/discovery; praises tactile and experimental crafting (Minecraft grid, Prey's load-and-operate machines); criticizes dull busywork loops and flatpack-style recipe following — [Bit-Tech: Developers! Here's how to fix your stupid crafting system](https://bit-tech.net/features/gaming/developers-heres-how-to-fix-your-stupid-crafting-system/1) (opinion column)

### Inferences
- Build/tune cost ranking (my judgment): instant < machine-timer (Stardew) < worker/offline queue (timestamps + caps) < stat-check quality with procs < slot/choice synthesis (needs authored materials with traits/elements) < rotation (needs a skill library, conditions, a solver-proof balance pass) < real-time action minigame (animation, input, accessibility, per-Life variants).
- Rotation systems are the hardest to balance because players run solvers/macros; FFXIV's ecosystem of calculators (several appear in search results) is a sign that optimal play is solved quickly. A solo game should expect the same unless depth is shallow.
- Fantasy Life's "Buddy adds half/quarter of stat" is a neat way to let non-skilled players still reach quality via companion stats — a small formula.
- Atelier-style slot synthesis gives the choice depth of a rotation without twitch or macro problems and works well with a controller or 3D UI.

### Gaps
- No official FFXIV dev statement or HQ% formula was retrieved; condition list is incomplete on fetched pages.
- Black Desert's cooking/alchemy "mass craft" and any action-crafting minigame were not retrieved. Rhythm-style crafting examples (e.g., Rune Factory-type or Dragon Quest Builders-type) were not sourced. Palia crafting detail was not retrievable (wiki page covered tools only).
- No dev postmortem or GDC talk on crafting minigame tuning cost was found.

## Q2. How do games handle failure and risk without frustrating players? (failure, proc, pity, material loss)

### Takeaway
Games soften random failure with: separating "fail the craft" from "lose the item" (durability-gated stopping, FFXIV craft breaks only at 0 durability), guaranteed pity (Lost Ark Artisan's Energy, BDO failstacks), safe-enhance zones, player-chosen risk-vs-durability trade-offs (BDO Grunil), reroll resources (Diablo 4 temper rolls) and making failure itself productive (stack building).

### Cited Findings
- FFXIV craft failure is bounded by the durability bar and can be pre-empted with Final Appraisal, Waste Not and Master's Mend; the final-step exception means completing Progress on the last durability point still succeeds — [Icy Veins: Crafting basics](https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv); [Skills guide](https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv)
- BDO safe/forced enhance bands: Tuvala armor safe to +5; Green Grade armor safe to +5 and forced to +7; Boss armor safe to +5, forced to +8; Tuvala weapons safe to +7; fishing rods/floats forced to +9 and +10; Tuvala PRI to TRI is 100% — [Black Desert Foundry: Gear upgrading and failstacking](https://www.blackdesertfoundry.com/upgrading-gearfailstacking-guide)
- BDO failstack stop points are tier-specific: e.g. Green Grade armor PRI at 12+ (max 25), DUO at 18+ (35), TRI at 28+ (45), TET at 40+ (90), PEN at 60+; Fallen God armor TRI at 160+ (max 250), TET 260+ (max 315), PEN 300+; Blackstar weapons PEN at 200+. Cron Stones (protective material) recommended for TRI and above on expensive gear. Frozen Tides Black Stone enhances to PEN with 100% chance. Failstacks can also be obtained by grinding or buying specific items — same source
- BDO failure costs: failed attempts reduce durability (max loss depends on level); items below 20% durability cannot be enhanced and are restored at the Forge or with a Memory Fragment; accessories can be destroyed (Ogre Ring example); Duo-or-higher gear can lose enhancement levels; Grunil lets the player choose between a lower-success/lower-durability-loss mode (recommended for stack building) and a higher-success/higher-durability-loss mode; Valks's Cry adds up to 10 stacks on top; stack numbers on this article are player estimates ("no concrete data on the precise impact of stacks") — [Inven Global: BDO enhancement stacks](https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing) (note: Inven page says stacks reset on low-level success; Foundry page gives per-tier stop points; the two pages do not give exact odds)
- Lost Ark honing pity: each failure fills a hidden Artisan's Energy gauge; at 100% the next attempt is guaranteed; juice items speed gauge fill without changing displayed base rate; honing books and a daily-growing bonus add fixed percentages; materials are consumed on every attempt; weapon costs climb faster than armor; per-failure increment and cap are not given in the article — [PlayNews: Lost Ark honing 1650+ (July 2026)](https://www.playnews.gg/en/guides/lost-ark-honing-1650-the-complete-strategy-to-hone-your-t4-gear-without-wasting-materials-july-2026) (third-party guide; figures not stated, some claims unsourced)
- Diablo 4 tempering: Rare items get 1 temper roll; Legendary/Ancestral get 3 rolls plus 1 per Greater Affix; once spent the affix locks; Scroll of Restoration restores 1 roll (unlimited purchase/farm); player picks the exact affix from a Temper Manual; Greater Affixes cannot be tempered in; no failure chance is described, the risk is spending rolls and materials — [Icy Veins: Diablo 4 Tempering guide (Season 15 label)](https://www.icy-veins.com/d4/guides/tempering-guide) (page internally inconsistent on "infinite" vs capped rerolls)
- Stardew's artisan machines have no failure at all; the risk is opportunity cost (time, which input to commit) — [Stardew Valley Wiki](https://stardewvalleywiki.com/Artisan_Goods)
- WoW Dragonflight keeps failure low (skill vs difficulty), uses procs for upside rather than failure for downside — see existing Blizzard-sourced background.
- Breath of the Wild durability: players hoard strong weapons for fear of breaking; critic frames durability as signalling and encouraging improvisation but causing "needlessly frustrating" play when no crafting/repair offsets it — [Unwinnable: Badly Damaged](https://unwinnable.com/2017/04/27/weapon-durability-in-breath-of-the-wild/) (opinion)

### Inferences
- Common frustration-reducers (pattern across the above): (a) pity counter, (b) safe floor tier, (c) failure that loses a cheap resource not the item, (d) player-selected risk, (e) paid insurance material (Cron Stones), (f) deterministic target selection (D4 manual) leaving randomness only in resources. A solo game can ship (a)+(b)+(c) with one counter and one flag.
- Hidden pity (Lost Ark) vs visible pity (a shown meter) is a trust trade-off; an observable meter is easier to tune and explain, particularly for new players, but I found no source comparing them.
- BDO's failstack layer demonstrates how a pity system grows into a meta-economy (stack building on cheap gear), costing player cognitive load.

### Gaps
- Exact BDO per-failure gain and base odds, Lost Ark base rates/pity increments, D4 masterworking rank math, and any dev statements on why they chose pity were not retrieved.
- No source on FFXIV's Quick Synthesis failure rate or on Atelier-style failure.

## Q3. How do upgrade/enchant/socket/dismantle systems work, and what keeps them from breaking the economy?

### Takeaway
Upgrade layers either consume the old item (Palia tool tiers, GW2 forge), spend a capped reroll resource (Diablo 4), or convert gold/materials with risk (BDO, Lost Ark). Economy protection comes from consumption on every attempt, caps on rerolls, bound/limited resources, durability costs and tiered stop points; dismantling and recycling is mostly covered by existing background (OSRS item sink, GW2 forge) and was thinly sourced here.

### Cited Findings
- Palia tools: 4 tiers (Makeshift, Standard, Fine, Exquisite) upgraded in ascending order at the Worktable; each upgrade consumes the previous tool; recipes bought at the Guild Store at skill level 3/6/9; ingredients scale (20 Sapwood Planks + 5 Copper Bars; 10 Heartwood + 5 Iron; 5 Flow-Infused Planks + 5 Palium Bars); gold prices 200/1,500/3,000; higher tiers gate content (Standard axe cuts medium trees, Fine cuts large, Fine pick mines Palium) — [Palia Wiki: Tools](https://palia.wiki.gg/wiki/Tools)
- Palia durability: non-Makeshift tools lose durability; repair costs gold or Repair Kits scaled to damage; repair at Blacksmith, Stables or housing Repair Stations; at full depletion the tool downgrades one tier and must be re-upgraded — same source
- Diablo 4 tempering costs by item tier: Rare 25 Common Salvage + 5 Veiled Crystal; Legendary 15 Veiled Crystal + 5 Legendary Salvage; Ancestral 25 Legendary Salvage + 25 Forgotten Soul; Masterworking unlocks at the Blacksmith after Torment 1; Scrolls of Restoration come from the Dark Citadel or Infernal Hordes — [Icy Veins: Diablo 4 Tempering guide](https://www.icy-veins.com/d4/guides/tempering-guide)
- Atelier Ryza 3: traits transfer from ingredients to product (a "socket-like" inheritance), Super Traits are rare — [GINX](https://www.ginx.tv/en/atelier-ryza-3-synthesis-system-explained)
- Lost Ark: weapon honing costs climb faster than armor; consumption on every attempt; pity bounds the worst case ("budget the worst case up to pity") — [PlayNews](https://www.playnews.gg/en/guides/lost-ark-honing-1650-the-complete-strategy-to-hone-your-t4-gear-without-wasting-materials-july-2026)
- Stardew aging: Cask upgrades quality tiers over time, a pure time sink with no failure — [Stardew Valley Wiki](https://stardewvalleywiki.com/Artisan_Goods)
- Existing background covers: WoW recrafting (optional reagents destroyed on swap), GW2 Mystic Forge as lossy conversion sink, OSRS tax-funded item sink, BDO durability/failstacks — see economy_crafting_life_skills.md.

### Inferences
- Economy guardrails visible in the data: (1) every attempt consumes something; (2) player-chosen result (D4 manual) paired with a capped number of changes; (3) tiered stop points so cheap gear absorbs risk; (4) tool tier downgrade on zero durability (Palia) gives a repair sink without destroying the item; (5) upgrade recipes gated by skill level and bought from a vendor, which is a gold sink and pacing gate.
- Socketing, gem, and reforge systems: I did not retrieve a source on a specific game (D3/D4 sockets, Dark Souls reinforcement, MapleStory starforce). Not claimed.
- For a solo game with no trade, most economy risk is "too rich", so costs should scale to expected income; this is my reasoning.

### Gaps
- No sourced dismantle/salvage details beyond Diablo 4's salvage materials as costs; no data on recycling yield percentages.
- Socketing, enchant-slot, reforging (WoW legacy, Dark Souls, Monster Hunter decorations) not retrieved.

## Q4. Which process layers can be added later onto an instant-craft core without a rebuild? Plus stations, queues and automation trade-offs.

### Takeaway
Layers that wrap an unchanged "recipe in, item out" function are cheap to add late: timers, stations as requirement flags, durability, upgrade tiers, quality tiers keyed to an input score, and worker queues. Layers that change what the recipe IS (slot synthesis, rotations) need data redesign earlier. Evidence for retrofits: WoW Dragonflight added quality, specialization, recrafting and orders onto an existing profession system (existing background).

### Cited Findings
- Stations as a gate: Valheim's workbench costs 10 wood, needs a hammer, and must be built under a roof inside an enclosed area to craft; wiki page did not cover extension stations or upgrade levels — [Valheim Wiki: Workbench](https://valheim.fandom.com/wiki/Workbench)
- Fantasy Life i: guild tables for each Life, non-guild tables allow all — [GamerGuides](https://www.gamerguides.com/fantasy-life-i-the-girl-who-steals-time/guide/getting-started/introduction/crafting-system-explained)
- Palia: tool tier gates which resources can be harvested; upgrades at Worktable; housing plot includes Repair Stations — [Palia Wiki: Tools](https://palia.wiki.gg/wiki/Tools)
- Stardew: timers are per machine; players choose what to load; time compresses overnight — [Stardew Valley Wiki](https://stardewvalleywiki.com/Artisan_Goods)
- BDO workers (timers 5/10 min ticks, Complete Now silver costs, 1 worker per town) — existing background (Black Desert Foundry).
- FFXIV: crafting automation was a player ask (50% failure auto-mode idea); the game solved bulk crafting largely through player macros and shortcuts like Trained Eye (two buttons for overleveled crafts) — [Forum thread](https://forum.square-enix.com/ffxiv/threads/29438-Crafting-needs-to-be-fun-or-needs-to-be-automated.); [Skills guide](https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv)
- Fantasy Life i exposes no skip (not found on page) but offers Buddy stat support; FFXIV exposes Trained Eye and collectables; Stardew has no minigame at all — sources above.

### Inferences
- Layers ranked by retrofit cost (my judgment), lowest first: durability and repair; station requirement flags; craft timers and a single queue; quality tier from (skill + ingredient quality) vs difficulty; tool/gear upgrade tiers; worker/offline crafting; per-item "craft result" with traits inherited from ingredients (needs item instances rather than stacks); rotation/minigame (add as optional "craft by hand for bonus, or auto-craft at baseline" without touching recipes).
- Design-for-later hooks to put in the instant core: items as instances with a quality float and trait list; recipes with a difficulty value and a station tag; craft function taking (recipe, inputs, crafter_stats) and returning (item, quality, byproducts); timestamps for completion; an event log of consumed/produced items. Then a minigame only changes crafter_stats/quality input.
- Automation vs hands-on: all sources show a skill-gated "quality" lane and a baseline lane (auto/skip) to avoid forcing minigames on bulk crafting. FFXIV's fan complaint (grind of repeated synthesis) is the cautionary example; Stardew's no-minigame, timer-only approach is the low-friction pole.
- Time-skipping for currency (BDO Complete Now) reads as monetization in a live game; in a solo game the same hook can be a free optional "wait" action or a consumable.

### Gaps
- No postmortem confirming which layers a studio retrofitted at what cost beyond the WoW blog.
- Adjacent-station bonuses (stations boosting each other) and station upgrade levels: only Valheim shelter requirement and Palia tool tiers were sourced; Valheim extension mechanics, Rune Factory, Minecraft smithing, and Skyrim workbench perks were not retrieved.
- Crafting queue UIs (batch queue, repeat counts) not sourced beyond BDO worker timers in the background.
- Rhythm/timing crafting (beyond Fantasy Life i), Dragon Quest Builders, Monster Hunter Wilds sharpness/repair (search result found but not fetched), Dave the Diver and similar were not covered.

## Source list
- https://www.icy-veins.com/ffxiv/crafting-basics-in-ffxiv
- https://icy-veins.com/ffxiv/crafting-skills-guide-for-ffxiv
- https://forum.square-enix.com/ffxiv/threads/29438-Crafting-needs-to-be-fun-or-needs-to-be-automated.
- https://www.gamerguides.com/fantasy-life-i-the-girl-who-steals-time/guide/getting-started/introduction/crafting-system-explained
- https://www.ginx.tv/en/atelier-ryza-3-synthesis-system-explained
- https://stardewvalleywiki.com/Artisan_Goods
- https://www.wow-professions.com/guides/dragonflight-crafting-system-overview
- https://www.blackdesertfoundry.com/upgrading-gearfailstacking-guide
- https://www.invenglobal.com/articles/1871/bdo-guide-how-to-maximize-enhancement-stacks-the-upside-of-failing
- https://www.playnews.gg/en/guides/lost-ark-honing-1650-the-complete-strategy-to-hone-your-t4-gear-without-wasting-materials-july-2026
- https://www.icy-veins.com/d4/guides/tempering-guide
- https://palia.wiki.gg/wiki/Tools
- https://valheim.fandom.com/wiki/Workbench
- https://unwinnable.com/2017/04/27/weapon-durability-in-breath-of-the-wild/
- https://bit-tech.net/features/gaming/developers-heres-how-to-fix-your-stupid-crafting-system/1


---

## NOTES FILE: crafting_progression_and_loop.md

# Crafting Progression and How It Connects to a Game's Loop and Economy

Scope note: ~24 tool calls. Existing background (economy_crafting_life_skills.md) was read and is NOT repeated: WoW Dragonflight quality/orders/recraft basics, GW2 Mystic Forge, Albion return rate, BDO workers/failstacks, Ishgard Restoration, Market Board/OSRS GE sinks, PoE currency orbs. This file adds new material. Search results mostly returned links only, so claims come from pages fetched and read as data. Not fetched or failed: OSRS Smithing from skill page directly (used Ironman guide instead), Palia wiki beyond decor, Steam/forum posts, any GDC talk. "Inferences" are my reasoning, not citations.

## 1. What loops make crafting meaningful rather than a side chore (crafted vs dropped gear, crafted-only items, commissions)?

### Takeaway
Crafting feels meaningful when its outputs are the thing the rest of the game asks for: monster-part weapons (Monster Hunter), player-made-everything gear (Albion), station-gated tiers that pull you to harder biomes (Valheim), or tool questlines that rival endgame gear (FFXIV Splendorous). It feels like a chore when the output is cosmetic-only or when the only incentive is a number going up.

### Cited Findings
- Monster Hunter Wilds: at the smithy you pick one of 14 weapon categories; base weapons sit left in a tree and upgrades are nodes to the right; forging an upgrade replaces the weapon it attaches to; upgrades cost Zenny plus monster parts; a Wishlist feature notifies you when you have enough resources for a chosen item — [Prima Games](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)
- Monster Hunter Wilds Artian weapons (High Rank): unlocked after the Low Rank story and defeating a Tempered Monster; Tempered monsters drop four part types (Blade, Tube, Disc, Device) at Rarities 6-8; each weapon needs three parts; the dominant part type sets element/status (three of a kind is strongest, mixing gives raw damage); each part adds Attack or Affinity; five upgrade levels need special ore (from quests, mining, Festival Shares, Item Trading, or breaking down other Artian weapons); level 5 unlocks a random stat boost set; the Smelting Forge turns monster parts into upgrade materials. The source calls Artian weapons some of the best general-purpose endgame weapons, but some Rarity 8 gear still outperforms them — [Loot Level Chill](https://lootlevelchill.com/guides/monster-hunter-wilds-artian-weapons-how-to-craft-and-upgrade/)
- Valheim: crafting stations are upgraded by building physical add-on pieces within about 2 m of the station; levels unlock higher-tier recipes; Workbench 4 upgrades, Forge 6 (several need Swamp iron), Black Forge 5 (Mistlands), Galdr Table 4 (Mistlands; Refined Eitr, rarer trophies), Cauldron 6 (later pieces need Ashlands resources), Artisan Table 1 (Artisan Press needs a Majestic Carapace from the Mistlands Queen); the station needs a roof and roughly 70% cover. The source notes upgrades requiring harder-biome materials mean planning around exploration — [allthings.how](https://allthings.how/valheim-1-0-how-to-get-every-crafting-station-upgrade/)
- Albion: "Everything ... from armor to potions—is crafted by players"; because gear is player-made and full-loot PvP destroys it in Black zones, losses remove goods others made, so demand for crafters is constant — [ExitLag](https://www.exitlag.com/blog/albion-mmo-meaning/) (third-party summary; Albion's official page not fetched)
- FFXIV Splendorous (Crystalline) tool stage: upgrading to a Crystalline Tool gives stats the guide says "compete with endgame gear"; crafters need 90 Adaptive Components per class (about 30 collectable crafts at top tier, ~1,500 white scrips of materials); miners/botanists need 210 collectables plus 210 hidden Adaptive Crystals; fishers catch two specific fish. Crafters and gatherers both turn collectables into the same component currency — [Icy Veins](https://www.icy-veins.com/ffxiv/splendorous-tools-stage-two) (guide notes an internal inconsistency on fisher counts)
- FFXIV Specialist system: specialist recipes are found only in Master Recipe books, their items are cosmetic only, and they usually get replaced by newer recipes after one or two major patches, at which point they no longer require specialization — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Specialist_System)
- WoW crafting orders aim to "enable crafters to make soulbound, useful gear" for players at all levels (dev Drough quoted in a January 2023 discussion); players said crafters outfit characters for the content they want, and the system made professions more social — [Warcraft Tavern](https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future)
- Potion Craft: customers arrive with problems (a guard needing healing); optional extra requirements pay more; reputation decides which clients come; you can haggle through a sliding-bar mini-game; chapters unlock ingredients, potion bases and shop upgrades; goal is the Philosopher's Stone — [HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)

### Inferences
- Common pattern: a crafted item is a trophy of a prior action (a kill, a biome crossed, a quest). MH and Valheim bind crafting to "I did a thing, here is the receipt." Albion binds it to "the world consumes the output." FFXIV Splendorous binds it to "a long goal that needs both crafters and gatherers."
- Cosmetic-only crafting (FFXIV specialist recipes) is a safe lane for extra crafting content: it feeds the crafting loop without breaking combat balance (my reasoning).
- For a solo game, a Wishlist/track-this-recipe feature (MH) is cheap and removes the "what do I farm" friction.

### Gaps
- No sourced quantitative evidence (surveys, telemetry) that crafted-vs-dropped balance increases retention; evidence is descriptive only.
- Diablo 4 / PoE crafting-vs-drop balance not covered here (see existing notes).

## 2. How do games interlock gathering and crafting without trivializing either, and how do material sources work (nodes, drops, farming, fishing, monster parts, dismantling)?

### Takeaway
Games interlock the two by (a) making one skill's output the other's input (OSRS Smithing needs Mining and feeds Fletching/Ranged/Magic), (b) gating crafting-station tiers behind gathering in dangerous places (Valheim), (c) letting several gathering types feed one shared currency (FFXIV components), and (d) offering dismantling so spare gear becomes materials (FFXIV desynthesis, GW2 salvage, MH Artian breakdown). Trivialization is controlled by daily/weekly randomized supply (Potion Craft garden), caps on first-craft knowledge, and risk in dismantling.

### Cited Findings
- OSRS Smithing (ironman guide): early levels come mainly from quests (Knight's Sword, Elemental Workshop) that require Mining, Crafting and Magic levels; levels 15-40 via iron dart tips; 40-99 via gold at the Blast Furnace (efficient but costly); Giants' Foundry slower but cheaper; Hastae at 75-99 need 99 Fishing; Zalcano is a 70+ source of ore/bars. Smithing outputs feed Fletching, Ranged (darts, cannonballs), Slayer (lure) and Magic (platebodies high-alched for coins). Coins from Thieving/Agility can buy ore, reducing mining need — [OSRS Wiki: Ironman Guide/Smithing](https://oldschool.runescape.wiki/w/Ironman_Guide/Smithing)
- Palia: furniture is crafted at a Worktable and placed on the Housing Plot; ingredients come from other skills (wood from Foraging, ores from Mining, hides from Hunting); recipes come from vendors/guild stores, quests, or Inspiration; sets unlock by Furniture Making level with gold price (Log Cabin L1 quest, Homestead L2 25 gold, Kilima/Ranch House L3 50, Industrial L4 100, Capital Chic L5 200, Ravenwood L6 300, Bellflower L7 500, Moonstruck L8 750); at level 10 you join the Guild and take weekly challenges paying medals for exclusive decor — [Palia Wiki: Furniture Making](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)
- Palia bundles: four constellations of four bundles each gate a major questline; items include fish needing specific bait, night-only creatures, oysters containing pearls, and recipes that require gardening skill or villager friendship level (Trout Dinner needs Einar friendship 3) — [TechRaptor](https://techraptor.net/gaming/guides/palia-bundles-guide) (reward details not stated on the page)
- Potion Craft: the garden yields a random ingredient set each in-game day; traveling merchants sell herbs, mushrooms, crystals — [HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- FFXIV desynthesis: unlocked by quest "Gone to Pieces" at level 30; each crafter class has its own desynth skill that rises with successful breakdowns (low-level items give fewer points, none past a threshold); skill above item level gives more/varied/HQ materials; since 5.2 skill no longer affects success chance; it is the only source of some special items (Demimateria); failure often yields low-value Fine Sand; since 7.4 you can choose NQ-only results; achievements go up to 10,000 items ("The Disassembler") — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Desynthesis)
- GW2 (original Guild Wars) Salvage: kits turn most armor/weapons into crafting materials (item always destroyed); rare crafted materials yield their common versions (Bolt of Linen gives Plant Fibers); extracting upgrades carries a base 50% chance of destroying the item; Perfect kits never destroy but give no materials; Treasure Hunter/Wisdom title ranks each add 3% to keep-chance up to 92%; starter, quest, unique and PvP items generally cannot be salvaged — [Guild Wars Wiki: Salvage](https://wiki.guildwars.com/wiki/Salvage) (this is Guild Wars 1; the wiki URL is wiki.guildwars.com, not GW2)
- WoW Dragonflight knowledge points: first-time craft or gather of each recipe gives 1 point only up to the number of recipes in the profession; one-time sources include masters (5 crafting / 10 gathering), treasures (3 each, from skill 25) and Artisan's Consortium tokens (10-15, needs rep and Artisan's Mettle); weekly sources include profession quests (2-3 points), Draconic Treatises (1), profession drops (up to 4 per week crafting), monthly Darkmoon quests (3), random Dragon Shards of Knowledge (1) — [Blizzard Watch](https://blizzardwatch.com/2023/05/23/profession-knowledge-points/)
- Black Desert Life Skill Mastery (KR June 2018 build, may be outdated): mastery raises rewards from life skills and sets batch-processing size; example mastery 2 allows 10 materials and mastery 500 allows 35; levels plus stones alone cannot reach max, so special gear is needed — [Inven Global](https://www.invenglobal.com/articles/5485/life-skill-mastery-and-new-life-skill-gear-added-in-kr). Its 2019 PC release promised "higher and more valuable rewards" from gathering and fishing and more productivity through mass processing — [MassivelyOP](https://massivelyop.com/2019/09/04/life-skill-mastery-is-live-for-black-desert-pc-as-ps4-gets-the-dark-knight-and-musa/)
- Albion: overfarmed resources flood supply and lower prices; gathering feeds local and global markets — [ExitLag](https://www.exitlag.com/blog/albion-mmo-meaning/)

### Inferences
- OSRS shows the "web" pattern: every crafting skill has a quest or secondary skill dependency, so gathering never becomes a separate hobby (my reading of the source).
- Valheim-style "station tier needs rare biome material" is the cheapest way to tie crafting to exploration: only needs a recipe table with a requirement field.
- Dismantling is a three-way design lever: it recycles excess loot (faucet of materials), recovers rare components (reward), and with a failure/destroy chance it is a sink (GW1 50% destroy; FFXIV Fine Sand). Pity-free probability sinks annoy players; cap-able safety kits (GW1 Perfect kit) let players pay to remove variance.
- Randomized daily supply (Potion Craft) forces adaptation without giving a farming route to trivialise; it is cheap in a single-player game (seeded random per day).

### Gaps
- No verified numbers on drop rates or node respawn timers for any game (not retrieved).
- OSRS and RuneScape 3 skill-level curves and node depletion not sourced.
- Stardew Valley crafting/artisan goods loop not retrieved (searched with Palia; no usable page).

## 3. What progression structures (levels, specializations, mastery) exist and what do they cost to design?

### Takeaway
Observed structures: pure levels with unlocks (Palia Furniture Making L1-10 plus guild; OSRS), knowledge-point specialization (WoW Dragonflight), job-stone-like specialist slots (FFXIV), hidden pity/mastery stats (BDO Life Skill Mastery), and tiered station upgrades (Valheim). The costlier the system is to understand, the more it needs external trackers, which Dragonflight shows.

### Cited Findings
- WoW Dragonflight totals of knowledge points by profession: Blacksmithing 800, Leatherworking 750, Inscription 680, Jewelcrafting 630, Tailoring 630, Enchanting 565, Engineering 525, Herbalism 520, Alchemy 510, Mining 455, Skinning 400. Reviewer said professions were "much more interesting" but "much harder to level," sources are hard to track (a third-party tracker is recommended), and crafting alone runs out quickly because first-craft bonuses are capped — [Blizzard Watch](https://blizzardwatch.com/2023/05/23/profession-knowledge-points/)
- FFXIV Specialist: unlock at level 55 via quest "Beloved of the Builder," which gives three Souls of the Crafter; only three crafters can be specialists at once; the soul gives +20 Craftsmanship, +20 Control, +15 CP (the wiki calls this minor); unique actions Careful Observation (L55), Heart and Soul (L86), Quick Innovation (L96) each cost one Crafter's Delineation; changing specialization costs a soul exchange — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Specialist_System). Icy Veins adds that you can switch up to three times a week and extra souls cost 480 purple scrips (conflicting emphasis on switch limits; wiki page does not state a weekly limit) — [Icy Veins](https://icy-veins.com/ffxiv/crafting-specialists-for-ffxiv)
- Albion Destiny Board: "every action counts toward advancing your skills"; early specialization in one weapon/armor path raises item power; Tomes of Insight boost fame progression — [ExitLag](https://www.exitlag.com/blog/albion-mmo-meaning/)
- Palia Furniture Making: set unlocks tied to levels 1-8, induction at level 10, weekly guild challenges for medals — [Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)
- Potion Craft: XP buys perks for map exploration or potion profitability; chapters unlock ingredients, bases and shop upgrades — [HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- Valheim station upgrades are build-pieces rather than a menu: levels are physical, 4/6/5/4/6/1 upgrade counts per station — [allthings.how](https://allthings.how/valheim-1-0-how-to-get-every-crafting-station-upgrade/)

### Inferences (design cost ranking, my estimate)
- Cheapest: level to unlock table (Palia), station tiers with requirement lists (Valheim), skill-vs-difficulty quality roll.
- Medium: specialist slots with small stat plus one unique action (FFXIV): needs UI, a swap cost, and per-recipe tagging.
- Most expensive: knowledge-point trees with many weekly sources (Dragonflight): needs content in every zone, trackers, and recurring reset logic; for a solo dev the equivalent would be a single "mastery" meter fed by firsts and discoveries only, avoiding weekly cadence.
- Cautionary: a cap on first-craft points made the player base look elsewhere (Blizzard Watch), i.e. the design must have a source that is repeatable by playing normally.

### Gaps
- No Wowhead/Blizzard text describing the actual tree structure (search returned only spec-build links; not fetched).
- No XP-curve data for FFXIV crafters, OSRS or BDO life skills.

## 4. Commissions, requests, and NPC orders: how do they work and where do they fit?

### Takeaway
Order boards turn crafting into service with demand supplied by others. WoW's version has real problems in practice (public orders filled instantly, no way to guarantee the result, poor matchmaking). NPC/quest-driven requests (Palia bundles, Potion Craft customers, Ishgard collectables, OSRS quests) provide demand without players and are the better fit for single-player.

### Cited Findings
- WoW orders: players place orders at a designated NPC in Valdrakken, Dornogal or Silvermoon City; crafters complete them at their profession's station; types are public, guild, personal; optional reagents and commission — [Warcraft Wiki](https://warcraft.wiki.gg/wiki/Crafting_orders)
- Reported problems (Jan 2023 dev discussion): public orders are quick/low effort and fill almost instantly; customers can receive subpar quality after paying for expensive reagents; on guild/personal orders you cannot know the exact result because quality depends on inspiration (handled by handshake deals); trade chat is the main matchmaking and "by no means ideal." Proposed fixes: more public orders, better matchmaking, Artisan's Mettle guaranteeing higher quality — [Warcraft Tavern](https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future)
- Dragonflight knowledge sources include Azley's profession quests that require crafting orders, i.e. orders also feed specialization progress — [Blizzard Watch](https://blizzardwatch.com/2023/05/23/profession-knowledge-points/)
- Potion Craft customer requests with optional ingredient restrictions (extra pay) and reputation gating — [HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- Palia: bundles are collection requests gating questlines; some recipe availability requires villager friendship — [TechRaptor](https://techraptor.net/gaming/guides/palia-bundles-guide)
- Palia guild weekly challenges pay Furniture Making Medals for exclusive decor — [Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)
- Ishgard Restoration collectable turn-ins (details in existing notes) and FFXIV Splendorous component turn-ins use the same "turn in to an NPC at a quality threshold" mechanic — [Icy Veins](https://www.icy-veins.com/ffxiv/splendorous-tools-stage-two)

### Inferences
- An NPC order board is a generator: pick a recipe the player knows, add a constraint (min quality, forbidden ingredient), a deadline-free reward, reputation effect. Potion Craft shows no time limit works fine.
- Guaranteed-quality requests (Artisan's Mettle idea) matter: players dislike paying for variance on commissions; deterministic or visible quality inputs reduce disputes (my reading of the Warcraft Tavern complaints).

### Gaps
- Patron-order details (reagents provided, reward tables) were not available on the wiki page fetched.
- Stardew Valley special orders and Palia request rewards not retrieved.

## 5. Sinks, faucets and inflation control specific to crafting (taxes, durability, failure, recrafting costs)

### Takeaway
Beyond what is in the earlier notes, the new examples are: dismantling with destroy-chance (GW1, FFXIV), enhancement via special ore sourced from breaking down items (MH Artian), money-for-time skip fees on batch processing, and tier-scaled station costs.

### Cited Findings
- GW1 Salvage: base 50% chance to destroy item when extracting upgrades; Perfect kits remove destruction; kits are bought or crafted — [Guild Wars Wiki](https://wiki.guildwars.com/wiki/Salvage)
- FFXIV desynthesis: failure yields Fine Sand; the item is consumed — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Desynthesis)
- MH Artian weapons: breaking down duplicate Artian weapons gives ore for reinforcement; Smelting Forge converts monster parts to upgrade materials; ore also comes from Item Trading/Festival Shares — [Loot Level Chill](https://lootlevelchill.com/guides/monster-hunter-wilds-artian-weapons-how-to-craft-and-upgrade/)
- Palia furniture sets cost gold for the first recipe (25 to 750 gold) before material costs — [Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)
- BDO KR mastery gear: market price about 1 billion silver, 10-20 times the marketplace maximum, so the source advised crafting instead; gear enhancement uses Black Crystals (no failstack changes) — [Inven Global](https://www.invenglobal.com/articles/5485/life-skill-mastery-and-new-life-skill-gear-added-in-kr)
- FFXIV: extra Souls of the Crafter cost 480 purple scrips (scrip as capped currency sink) — [Icy Veins](https://icy-veins.com/ffxiv/crafting-specialists-for-ffxiv)
- OSRS ironman: Blast Furnace gold smelting is "efficient but costly," i.e. XP methods are priced so the fast route consumes resources — [OSRS Wiki](https://oldschool.runescape.wiki/w/Ironman_Guide/Smithing)

### Inferences
- In a solo game the main resource sinks that matter are materials, station-upgrade costs, recipe purchases (Palia gold-per-recipe-set ladder) and repair; item-destruction chance on dismantle is the lightest way to keep loot from piling up.
- Using one currency for recipes and a scarce, capped token for rare things (FFXIV scrips) prevents gold flood from buying everything.

### Gaps
- No verified sink numbers for WoW repair, GW2 tax or EVE (already flagged in earlier notes).

## 6. Shops, markets, collections/codex/recipe discovery, and connections to combat, housing, exploration, quests

### Takeaway
Recipe acquisition itself is a progression layer: vendors (Palia), quests, discovery experimentation (Potion Craft, GW2 forge), master recipe books (FFXIV), station tiers (Valheim). Crafting connects outward to combat (MH part-weapons, Valheim stations, Dragonflight stat-selected gear), housing (Palia decor), exploration (Valheim rare biome parts) and quests (OSRS, Palia bundles).

### Cited Findings
- Potion Craft: experimenting reveals effects; successful recipes are saved to a recipe book for rebrewing with custom bottle/label/name/notes; failure zones waste ingredients — [HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- Palia recipe sources: general vendors or Guild Store, quests, or Inspiration — [Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)
- FFXIV: specialist recipes appear only in Master Recipe books and are marked in the Crafting Log — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Specialist_System); desynthesis achievements and its special item (Demimateria) tie into collection — [FFXIV Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/Desynthesis)
- Dragonflight: +1 knowledge for each new recipe crafted (up to recipe count) rewards filling the recipe log — [Blizzard Watch](https://blizzardwatch.com/2023/05/23/profession-knowledge-points/)
- Valheim stations require shelter and are placed in the base, so crafting is tied to home-building; exploration of Mistlands/Ashlands is required for top upgrades — [allthings.how](https://allthings.how/valheim-1-0-how-to-get-every-crafting-station-upgrade/)
- MH Wishlist notifications and the tree view show what parts you still need — [Prima Games](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)
- OSRS shows crafting output feeding combat training (darts, cannonballs, alchemy for coins) — [OSRS Wiki](https://oldschool.runescape.wiki/w/Ironman_Guide/Smithing)
- Albion: Black-zone full loot makes gear and transport runs risky; faction transport through PvP zones — [ExitLag](https://www.exitlag.com/blog/albion-mmo-meaning/)

### Inferences
- A codex that auto-lists "known recipe, missing ingredient" entries combines MH's wishlist with Potion Craft's discovery. Cost: one table and one UI screen.
- Housing/decor crafting (Palia) is the standard cosmetic sink: unlocks ladder by level and gold, uses gathered materials, with no combat balance impact.

### Gaps
- Explicit codex/discovery-log design analyses (GDC or dev posts) were not found.
- No retrieved data on shop price dynamics in single-player games.

## 7. What would a single-player or small co-op version look like, and what scales into an expensive server economy?

### Takeaway
Local-only: recipe tables, station tiers, level-gated recipe vendors, NPC order generator, daily randomized supply, dismantling with destroy chance, specialist/mastery slots, reputation-gated clients, collectable turn-ins to a town meter. Server-bound: player order boards with matchmaking, global markets, cross-player resource flooding (Albion), weekly reset knowledge economies, trading.

### Cited Findings
- Potion Craft is a single-player game with the full loop of customers, reputation, haggling and chapters — [HackerNoon](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
- WoW orders matchmaking depended on trade chat and guild social structure, which requires a live player population — [Warcraft Tavern](https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future)
- Albion's supply flooding and risk of loss exist only because all players share markets and zones — [ExitLag](https://www.exitlag.com/blog/albion-mmo-meaning/)
- Palia (cozy multiplayer) keeps recipes, guild challenges and decor tied to levels and gold rather than a free market, per its wiki — [Palia Wiki](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)

### Inferences
- Minimum viable crafting spine for a solo dev (my suggestion): gathered materials from regions with tiered danger, station tiers gated by one rare material per region, recipes bought/earned/discovered, quality from skill vs difficulty, NPC order board with optional constraints, dismantle for partial materials, cosmetic housing sink, a codex with wishlist, and one mastery meter. Everything is data tables plus a few UI screens.
- Expensive server items to avoid: auction house, shared guild orders, weekly knowledge caps, live balancing.

### Gaps
- No Godot-specific or solo-dev postmortem sources.

## Source list
- [Blizzard Watch: Dragonflight knowledge points](https://blizzardwatch.com/2023/05/23/profession-knowledge-points/)
- [Warcraft Tavern: Crafting order pros/cons](https://www.warcrafttavern.com/wow/news/dragonflights-crafting-order-system-pros-cons-the-future)
- [Warcraft Wiki: Crafting orders](https://warcraft.wiki.gg/wiki/Crafting_orders)
- [FFXIV Wiki: Specialist System](https://ffxiv.consolegameswiki.com/wiki/Specialist_System)
- [FFXIV Wiki: Desynthesis](https://ffxiv.consolegameswiki.com/wiki/Desynthesis)
- [Icy Veins: Crafting Specialists](https://icy-veins.com/ffxiv/crafting-specialists-for-ffxiv)
- [Icy Veins: Splendorous Tools Stage Two](https://www.icy-veins.com/ffxiv/splendorous-tools-stage-two)
- [Prima Games: MH Wilds weapons](https://primagames.com/tips/how-to-craft-and-upgrade-weapons-in-monster-hunter-wilds)
- [Loot Level Chill: MH Wilds Artian](https://lootlevelchill.com/guides/monster-hunter-wilds-artian-weapons-how-to-craft-and-upgrade/)
- [allthings.how: Valheim station upgrades](https://allthings.how/valheim-1-0-how-to-get-every-crafting-station-upgrade/)
- [Palia Wiki: Furniture Making](https://palia.wiki.gg/wiki/Guide:Crafting_Decor)
- [TechRaptor: Palia bundles](https://techraptor.net/gaming/guides/palia-bundles-guide)
- [OSRS Wiki: Ironman Guide/Smithing](https://oldschool.runescape.wiki/w/Ironman_Guide/Smithing)
- [Guild Wars Wiki: Salvage](https://wiki.guildwars.com/wiki/Salvage)
- [ExitLag: Albion](https://www.exitlag.com/blog/albion-mmo-meaning/)
- [Inven Global: BDO Life Skill Mastery](https://www.invenglobal.com/articles/5485/life-skill-mastery-and-new-life-skill-gear-added-in-kr)
- [MassivelyOP: BDO Life Skill Mastery live](https://massivelyop.com/2019/09/04/life-skill-mastery-is-live-for-black-desert-pc-as-ps4-gets-the-dark-knight-and-musa/)
- [HackerNoon: Potion Craft](https://hackernoon.com/a-look-at-potion-craft-an-alchemist-simulator)
