# World of Warcraft loot reference for Immersive Anima

16 October 2026. Tyler asked to look at World of Warcraft's loot system and use it as the model for cooperative PvE rewards. This records a planning baseline, not an implemented loot system.

## Reference chosen

Use the documented modern WoW approach as the default reference, rather than silently mixing it with Classic's older leader-selectable loot modes. Tyler did not specify an edition. This is a stated working interpretation of his request, not a claim that he chose an edition explicitly.

Blizzard's published material establishes personal-loot and group-roll systems, raid roll eligibility checks, appearance rolls and trading between eligible participants. The broad dungeon-personal/raid-group split also appears in a Blizzard Support excerpt quoted on its official customer-support forum. The direct support address currently redirects to a general help page in this browsing session, so that quoted excerpt is corroboration rather than independently verified current support text. Several primary references are historical patch documents; this review does not certify every detail of the latest live patch.

## Adopted working baseline

| Activity | Immersive Anima baseline |
| --- | --- |
| Solo PvE | Loot belongs to the player according to the encounter's drop table. A group is never required to obtain the reward. |
| Cooperative dungeons | Personal allocation: the game assigns eligible drops to individual players rather than having everyone race to take a corpse's contents. This does not mean a guaranteed gear item for every player on every boss. |
| Raid-format or major organized group encounters, when played as a group | Group rolls on shared gear: Need, appearance/Transmog, Greed or Pass. Need has priority over appearance rolls, which have priority over Greed; Pass declines. Random rolls resolve competition within the applicable priority group. The raid format must also remain soloable under Tyler's broader rule. |
| Ordinary public-world encounters | Personal eligible-player allocation as the adaptation default. Participation and reward formulas still need design; this is not a claim that every WoW outdoor activity has identical current rules. |
| Awarded group loot | Support handing appropriate items to another eligible participant. Exact tradability and time limits are still to design; do not silently import binding restrictions. |
| PvP | Tyler's existing rule stays separate: the killer chooses up to three single items, not stacks, from the defeated player's death box. |

Need eligibility should recognize useful gear and avoid unnecessary duplicate or already-learned-recipe claims. Adapt the checks to Immersive Anima's classes, equipment and customization rules; do not import WoW-specific class equipment bans by default. Slot compatibility and eligibility details remain to design.

## Scope boundaries

- This request concerns loot distribution. It does not approve a copy of WoW's encounter access, mandatory group sizes, weekly lockouts, reward caps, item binding or economy.
- Every encounter remains playable alone or with other players. Guild membership remains optional.
- Companions are not extra human participants for personal-loot allocation; any gatherer-companion resource system is a separate design topic. This is a consistency rule for the adaptation, not a studied WoW claim.
- The group-roll system does not settle public tagging, party quest credit, contribution thresholds, disconnect handling or late arrival. Those need their own rules.
- No exact drop percentages, trade timers, loot volumes, difficulty rewards or pity system were fixed by this review.

## Sources checked

1. [Blizzard: Warbands Preview](https://worldofwarcraft.blizzard.com/en-gb/news/24061008/the-war-within-warbands-preview). Publisher guidance explains raid Group Loot appearance rolls and priority for collecting appearances. Published in 2024; not a newly issued 2026 rulebook.
2. [Blizzard: Dragonflight 10.0.5 notes](https://worldofwarcraft.blizzard.com/en-us/news/23892227/updated-january-24-dragonflight-1005-content-update-notes). Publisher notes describe Need restrictions for owned tokens, learned recipes and duplicate weapons. Historical 2023 patch reference.
3. [Blizzard: Embers of Neltharion notes](https://worldofwarcraft.blizzard.com/en-gb/news/23935248/dragonflight-embers-of-neltharion-content-update-notes-now-live). Publisher notes introduce Transmog priority above Greed and discuss eligible-player loot trading. Its numeric trade duration is not automatically adopted here.
4. [Blizzard developer explanation of personal loot](https://worldofwarcraft.blizzard.com/en-us/news/4736886/dev-watercooler-mists-of-pandaria-looting-explained). Historical explanation of personal allocation and shared Need/Greed rolls; useful for the underlying distinction, not current activity assignments.
5. [Official customer-support forum containing a Blizzard Support excerpt](https://us.forums.blizzard.com/en/wow/t/was-ninjad-griefed-not-sure-where-to-even-report/2110050). The embedded support text states personal dungeon loot and raid group loot. The surrounding player opinions are not used as authoritative design facts.
6. [Linked Blizzard Support article](https://us.support.blizzard.com/en/article/244579). In this check the direct route exposed a generic help page rather than the full article. No claim of full direct verification is made.

The game rules above are an adaptation of these documented mechanisms to Tyler's already-approved game direction. No game source was changed or playtested.
