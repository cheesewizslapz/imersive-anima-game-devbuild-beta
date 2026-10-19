# Items crafting and economy

All prices are copper; 10,000 copper equals one gold. Rarity and upgrade tier are item-instance fields, not separate duplicate catalog names. Generated material combinations are explicit recipe records, not random craft outcomes. All figures are the proposed initial balance.

[Item catalog](data/items.csv), [recipe catalog](data/recipes.csv), [enhancement catalog](data/enhancements.csv).

| Skill | Ten work families |
| --- | --- |
| Fishing | Uvren, Kelashi, Voruun, Ilveth, Shaelun, Naravai, Drovik, Zhurali, Eshorin, Auveth |
| Cooking | Uvren Stew, Soravel Wrap, Voruun Travel Pot, Oshal Broth, Omalu Feast, Thaelora Platter, Drovashi Hearth Pie, Zhavari Roast, Eshavel Supper, Aunali Homecoming Banquet |
| Mining | Veyrite Ore, Neralith Ore, Kharzite Ore, Osvyrite Ore, Ilyrith Ore, Shaerite Ore, Drovant Ore, Zhaurite Ore, Evarite Ore, Aunoryth Ore |
| Smithing | Veyrite, Neralith, Kharzite, Tempered Osvyrite, Ilyrith, Shaerite, Drovant, Zhaurite, Evarite, Aunoryth |
| Crafting | Teral, Orushan, Kharvel, Lysovar, Veshan, Aelvar, Druven, Zharal, Eshvar, Vaelun |
| Runecraft | Anchor Mark, Shelter Mark, Momentum Mark, Echo Mark, Tide Mark, Root Mark, Conduit Mark, Cinder Mark, Storm Mark, Concord Mark |
| Gemcutting | Aerul, Senovar, Vyrash, Ilyss, Norvane, Thaevin, Druvess, Zhaviel, Eshyra, Auroven |
| Woodcutting | Thaelun, Oruvai, Kharven, Lysari, Veshura, Aelvori, Druvak, Zharuun, Eshavai, Vaeloran |
| Firemaking | Thaelun Kindling, Oruvai Char, Kharven Charcoal, Lysari Kiln Fuel, Veshura Fuel Brick, Aelvori Resin Briquette, Druvak Kiln Fuel, Zharuun Heatstone, Eshavai Heater, Vaeloran Heatcell |
| Foraging | Velani, Soravel, Kireth, Oshal, Ylvora, Thaeril, Druvani, Zharessa, Eshali, Auvira |
| Alchemy | Mending Draught, Clearwater Tonic, Trail Salve, Mist Ward, Mire Antidote, Root Renewal, Deep Breath Flask, Ashguard Elixir, Stormsteady Cordial, Concord Draught |
| Farming | Nerali, Kelovar, Vashori, Ilyren, Omalu, Thaelora, Drovashi, Zhavari, Eshavel, Aunali |
| Hunting | Ruvashi Hide, Kelvran Hide, Kharusk Hide, Lysarel Pelt, Veshuk Scale, Aelkir Chitin, Druvok Plate, Zharal Leather, Esharu Flight Filament, Vaelkir Carapace |
| Relic Recovery | Wayfarer Fitting, Boundary Token, Survey Lens, Watchtower Plate, Drowned Memorial Tile, First City Shard, Vault Coupler, War Foundry Ring, Star Chamber Disc, Concord Archive Seal |
| Anima Tending | Oruvai Wick, Flow Baffle, Veyrite Regulator, Mist Condenser, Lake Valve, Root Conduit, Vault Governor, Ash Bypass, Sky Balancer, Concord Distributor |
| Agility | Bankside Footing, Reed Balance, Quarry Traverse, Mist Scramble, Causeway Passage, Canopy Passage, Vault Traverse, Ash Traverse, Cloud Crossing, Concord Route |
| Beastkeeping | Nerali Feed, Kelovar Feed, Trail Harness, Mist Comfort Kit, Lake Harness, Canopy Roost Kit, Deep Shelter Kit, Ash Cooling Kit, Cloud Saddle, Concord Care Kit |

## Upgrade recipe

Raising an existing item to tier T consumes `T+1` of the matching Smithing metal, `ceil(T/2)` Crafting assemblies and one relevant regional boss component. It requires Crafting level `1+10*(T-1)`, capped at 91 for T10, and the target character equip level in Game rules. The item cannot skip intermediate tiers. First-tier items require no upgrade component. Upgrading always succeeds and preserves attached enhancements. Regional boss components have a guaranteed choice token on every boss clear; exchange at a public quartermaster for that band's component, so a specific rare drop is never required.

## Catalog semantics

Mining produces ore and separately has a 20% rough-gem chance. Foraging patches yield herbs with a 25% matching seed chance. Fishing yields one fish per catch; marked ore and wood nodes yield three units per extraction, regrowing after five active-world minutes if nobody is within twenty metres. Hunting yields two hide units and one cooking-compatible protein; nonlethal sample contracts substitute proof. Relic records used as civic evidence have an immutable provenance entry and are not sellable quest objects. Tradeable relic fittings are ordinary workshop salvage. Crops continue toward maturity offline but never wither, and do not grant offline skill XP until harvested. Cooked meals supply 5% maximum health plus 0.5% per material band; potions restore 20% plus 1% per band. Neither replaces healer techniques.

Gem and rune effects apply only while installed, and identical named effects do not stack. Decoration utility does not grow invisibly merely because the material grade is higher; its increased cost is aesthetic choice. Every style is previewable before crafting. Recipe categories with identical function remain optional visual choices and must not be advertised as new mechanics.

## October 18: production revision incorporated

The canonical catalog now has 968 recipes with forging, prepared components, functional building ingredients, cuisine and utility brews. See [chapter 57](57-Consolidated-World-and-Production-Design.md) and [the source/recipe review](Crafting-World-Plan.html). Exact node requirements, guaranteed seed/crystal routes, all ten raw tiers, public stations and batch transactions are supplied. Values remain test baselines.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
