# S25, S26, S76 stand-ins — work spec, 2026-10-30

Status: NOT IMPLEMENTED. S25 giver timing requires Tyler's choice; see OPEN-QUESTIONS. Sources: side_quests.csv, creatures.csv, chapters 32, 44 and 55, first-playable plan, decisions digest and review checklist.

## Player goal and loop
Find an old camp, solve a mundane cupboard nuisance without violence, and make a supply path usable again. Each is optional local exploration with a distinct short payoff.

## Rules and feedback
Offer S25 from NPC001 in the pre-clash route only after resolving the recorded timing conflict; notice the detour, reach it on ordinary footing, inspect the camp and take its cache. S26: NPC323 at the inn, after the first inn night; inspect cupboard, follow signs, relocate the fleeing animal without combat. S76: NPC004 at Old Crown Ford, level 8–12; follow herder tracks, defeat a dangerous pack off the supply path, recover its marked sack and show the herder using the road. Preserve the quests' authored level bands. World targets use mouse clicks; E is reserved for dialogue. Supply visible objective markers, concise stage text, distinct giver dialogue and a clear completion acknowledgement.

## Numbers and persistence
Use the exact canon completion-level class-XP formula, 15 + 2L silver, and three local common materials; grant once through persistent receipts. Levels and pack size need explicit test fixtures; catalog Ruvashi is level 10, while the MQ02 roadside encounter is a level-3 authored variant. Save accepted state and each completed objective in campaign checkpoints. Reload must restore all remaining objectives, the living animal state and each pack defeat without double payment or reset exploits.

## Dependencies and tests
Existing quest runner, campaign state, dialogue and click interaction, opening sites, inn and Ford, existing mannequin and scavenger stand-ins. Add a core side_quests_flow covering offers, every stage, completion-level rewards, duplicates and mid-quest reloads; separately prove actual on-screen clicks, E-dialogue behavior, spatial reachability and markers. Run smoke, core, MQ01, MQ02 and playthrough through the suite. Capture each giver and a stage for every quest; inspect enlarged frames for clipping, marker/HUD overlap and readability. Human play is needed for timing and fun.

## Cheap route, risks and cut list
Reuse owned props and existing actors; this is provisional stand-in work, not approved art. Avoid new art and unrelated story changes. The two quest systems must coexist without replacing MQ progression; no undocumented XP bonus or new canon fact is authorized. Existing E-to-start-dialogue input is missing and an attempted repair failed its test and was rolled back. Its diagnostic must be fixed before claiming the dialogue requirement passes.

## Open questions
S25's giver timing and the remaining class-XP shortfall are recorded in OPEN-QUESTIONS. No additional XP option has been selected.
