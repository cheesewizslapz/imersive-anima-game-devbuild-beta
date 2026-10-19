# Economy: MUST RESEARCH (flagged by Tyler, Oct 14, 7:08 pm)

**Tyler:** "do we have a economy build or anything on that for the game if not flag it as must research"

## What exists today (checked in v4.1, not guessed)
- **Currency:** autoload `Economy` (scripts/economy/economy.gd, Oct 13).
  - One currency, placeholder name "shards".
  - Stored per character, with the last 50 receipts, pity counters and first clears.
  - The Character window's Currency tab shows it (340 shards on Warrior Orange).
- **Drops:** autoload `Drops`, with data in data/economy/drops.json.
  - Kills and chests pay out by rarity tier, with a pity counter.
  - The Shatterwarden has a first-clear prize.
- **Vendors:** autoload `Vendors`, with data in data/economy/vendors.json.
  - 2 stub vendors (gloop_scrapper, madam_odds), 8 items each.
  - Buy and sell prices are worked out from base values.
  - **There is no shop screen.**
- **Items and scrap:** data/economy/items.json and scrap_uses.json.

## Research already in the project (partial, Oct 11 to 12)
- research/2026-10-11-game-design-1-mmorpg-systems.md: market styles, sinks, inflation controls, item-as-currency, real-money loops.
- research/2026-10-11-game-design-5-town-trade-world.md: shops, caravans, fees, fences.
- research/2026-10-12-mmorpg-build-research.md:
  - faucet and sink rule, 30/60/90-day currency model, "start tight and loosen"
  - for a small friends server: vendor prices, direct trade and 1 or 2 sinks, no auction house
- The living-world sim research (Oct 14) touches food, trade and settlements, but not the player economy.

## What's missing: the research to do
1. **A full faucet and sink list:** every way currency and items enter the game (kills, chests, gathering, quests) and every way they leave (repair, crafting, upgrades, travel, cosmetics, housing).
2. **One currency or several.** Shards only, or shards plus a premium or reputation currency? This is the hardest choice to reverse (lock-in).
3. **Pricing and balance:** a model over 30, 60 and 90 days for casual, regular and heavy players.
4. **Shops:** the vendor screen in void glass, NPC shops per settlement (tied to the living-world sim), restocks and demand.
5. **Trade between players and an auction house**, for when multiplayer comes. The earlier research says to skip the auction house for a small server.
6. **Crafting and professions as a sink**, tied to the Professions window and the crafting bench.
7. **Shop window and real money:** it's a layout only. **No payments of any kind without Tyler's say-so.**
8. **Anti-abuse,** if the game ever goes online: bots and real-money trading.

**Status:** flagged. Nothing gets built until Tyler says go.

Scan: no trading or old-project words (game "trade" here means in-game trade between players); no secrets, addresses or key names.
