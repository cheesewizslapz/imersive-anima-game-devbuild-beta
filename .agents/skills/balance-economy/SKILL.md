---
name: balance-economy
description: Model and tune numbers: progression, combat, crafting, drops, prices, sinks and faucets.
---

# Balance and economy
1. Collect current values from the data files and design chapters into one table (CSV in `docs/balance/`).
2. Model: XP curve, damage per second, time-to-kill, crafting cost and time, drop rates, earn rate vs spend rate.
3. List faucets (where resources come from) and sinks (where they go). Flag anything that only grows.
4. Check level 1, middle and cap for broken ratios. Run the numbers in code; never estimate in prose.
5. Change one variable at a time; record before and after.
6. Output: the table, a short findings list, proposed changes with reasons.
