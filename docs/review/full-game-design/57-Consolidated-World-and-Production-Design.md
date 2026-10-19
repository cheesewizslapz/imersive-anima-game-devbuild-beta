# Consolidated world and production design

Revision **2026-10-18-consolidated-v1**. Design changes only; adventure/map implementation stays on hold for Tyler's review. No workers are dispatched.

## Changed content

- 1145 items and 968 recipes. Metal forging, prepared grips/plates, textile and leather work, carpentry, stone, ceramics, glass, cuisine and utility brews have literal material chains.
- 736 named gathering candidates, 130 guaranteed raw-source contracts across ten tiers, and six retired incompatible water candidates linked to real Stillwater sources.
- Sixteen dungeons and sixty-four rooms; eleven distinct regional life, ecology, optional event, service, source-access and return contracts.
- Seventeen skills have 170 band contracts alongside all 1,700 level rows. Seven classes retain 168 techniques, 700 level rows and their buffs, auras and combos, now joined to execution contracts.
- All 113 quests have offer, active, interruption, mixed-party, pending reward, return and postwar rules. Existing dialogue wins; a neutral topic menu handles unvoiced incidental states without invented lore.

## Settled rules

The existing geography, revised cities, family/Bartle opening, original lore, 12+12 HUD, WoW targeting and approved art remain. No ring/grid template, mandatory profession story gate, destructive crafting RNG or repair bill is introduced.

A node has one fixed output/tier. Seed heads and crystal pockets are separately named guaranteed operations, alongside optional bonus rolls. Basic tools can collect any tier the player's skill permits; better tools shorten work within the existing speed cap. Public stations and supplied practice access prevent ownership loops. Only recipe-listed fuel and containers are consumed.

Ordinary vendor purchases are backed by vendor_stock. Vendor resale is capped by both the existing quarter-value rule and the new conservative raw-cost cap. Player market prices remain player chosen under the existing successful-sale fee. Every batch uses CRAFT_TRANSACTION_V1: reserve, commit once, retain completed output, return uncommitted ingredients and preserve overflow.

D07 remains a remote southern entrance. After MQ11 clearance, supervised transit links its secured terminal to the R06 public inspection platform. D16 is an optional spur, with free return and no flight gate. This is not a continuous invented tunnel. D11 and Mother's later access retain MQ16. D04's level-42 outer route remains separate from the later dwarven capital interior.

## Review and production

[World atlas](World-Visual-Atlas.html), [full catalog review](Design-Review.html), [skill book](Skill-Book.html), [crafting/world review](Crafting-World-Plan.html).

The JSON/CSV catalogs are canonical. rebuild_package.py renders them and runs design checks; it no longer replays historical generators that restore old layouts. A pre-revision ZIP preserves the source baseline. Stable IDs and browser review-note keys remain.

After Tyler reviews this version, use chapters 44/55/56 and the production workflow in chapter 48. One build lead integrates; asset management reserves references, IDs, paths and dependencies; makers work in isolated staging; independent review checks delivered versions before player testing. No current creature sources or game files were changed here.

The opening still requires its original 24 plus 18 closure cases with honest class/origin/mode coverage. A first opening candidate is not a full campaign beta. Preserve saves, latest creatures, installed tree/islands and current HUD layout.

Exact terrain, doors, water depth, camera and animation staging, measured combat/economy pace, performance/network behavior, actual executable testing and player acceptance remain build evidence. Two document/catalog passes cannot certify those. Rare bespoke spoken variants remain polish because explicit fallback behavior now exists.

## Research and authority

RuneScape informs action-based skill progression; WoW informs profession and class utility; Dragonwilds informs readable preparation paths; Valheim informs functional material/station chains; Guild Wars 2 informs bounded events with consequences. Their source links and limits remain in crafting_world_plan.references. Original names and approved rules win over reference games. No full book or inaccessible video is represented as newly read.

## Added contracts

resource_node_contracts, material_acquisition, resource_retirements, station_contracts, craft_transaction_contract, consumable_contracts, regional_content_contracts, regional_event_contracts, skill_band_contracts, quest_recovery_contracts, ability_execution_contracts, geography_resolution and consolidation_asset_requirements join the existing catalogs.

<!-- TERRAIN_FIT_START -->
## Installed terrain survey

Read [chapter 58](58-Installed-Terrain-Fitting.md) and the [interactive terrain review](Terrain-Fit-Review.html) before using placement coordinates. `data/terrain_fit.json` supplies measured design transforms, replacement resource references and construction requirements. The opening has seven dry sites, six terrain corridors and three grave returns. The world survey retains explicit bridge, stair, lift and layered-interior construction gates. Physics, final navigation and player acceptance remain unverified; game implementation has not been dispatched.
<!-- TERRAIN_FIT_END -->
