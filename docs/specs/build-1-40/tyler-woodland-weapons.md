# Tyler's woodland weapon set (made 2026-10-19 evening) — wire in as start-area gear (~level 10)
Source: `%USERPROFILE%\Documents\Anima_WoodlandSet_v9.blend` (latest). Use the newest export of each:
- `Anima_WoodlandBattleAxe_v7.glb`: battle-axe (Warrior; two-hand or Greatblade-family form per canon ch25; check weapon_profiles)
- `Anima_WoodlandGatherAxe_v7.glb`: gathering axe (Woodcutting tool tier, start area). Tyler confirmed: this IS the hatchet for chopping trees.
- `Anima_WoodlandPickaxe_v7.glb`: gathering pick (Mining tool tier, start area)
- `Anima_WoodlandRogueChainBlades_v9.glb`: chained daggers / Twin Blades (Ninja/rogue form; check canon class weapon forms)
Plan (next build stage, owner B0-data / item wiring):
1. Copy into `res://assets/art/woodland_set/` and leave the originals in Documents untouched.
2. Fit the provisional axis rule and markers (`docs/specs/2026-10-19-weapon-marker-socket-format.md`).
3. Add catalog rows as level ~10 start-area gear and tools (C rarity; stats from canon weapon_profiles and tool tiers).
4. Bind them in `art_manifest.json` with accepted:false, check grips with the hold validator, and replace the pilot's catalogue axe and pick on the gathering belt.
Studio original (Tyler), no outside licence.

**Tyler, 2026-10-20: do NOT add abilities, skills or combat changes for these weapons.** Some files carry animations. Keep their clips untouched and unused for now. They go in as equippable items and gathering tools only, with the existing class abilities unchanged. Combat for them gets discussed after Tyler plays.

**Tyler, 2026-10-20: how players get them.**
- The gathering tools (hatchet = GatherAxe, pickaxe) are **crafted**, unlocking at level 10. PROVISIONAL: the requirement is Crafting skill 10, and the recipe uses the start-area materials (Thaelun wood, Veyrite ore). Change it if canon names another skill.
- The weapons (battle-axe, chain blades) have a **level 10 requirement** and are **found**: a drop from a start-area enemy or boss (PROVISIONAL: the D13 Rootshelter Grotto boss or the Bartle scavenger leader) and/or a quest reward (PROVISIONAL: an MQ03 or start-area side quest, inside the quest's existing reward budget).
- Log the exact sources chosen in OPEN-QUESTIONS for Tyler to confirm when he plays.

**Tyler, 2026-10-20: the weapons are a BOSS DROP from D13 Rootshelter Grotto (boss CR001 Rootwarden Ruvashi, level 11, dungeon band 8-15).** PROVISIONAL drop rule:
- The first clear guarantees one of the two, matched to the player's class (Warrior: battle-axe; Ninja/rogue: chain blades; other classes get the one their weapon forms allow).
- Later clears: 15% chance each.
- Both require level 10.
- Add them to LOOT_D13 and record the rule in OPEN-QUESTIONS.
Difficulty note for Tyler's playtest (paper maths, untested):
- Boss: 3,400 HP (x10 multiplier; canon is ambiguous between x12 and x8). Testing Strike 54 dmg (4 m, 0.7 s tell). Root Rush 108 dmg (12 m lane, 1.8 s tell).
- A level-10 Warrior has ~316 HP and 48 attack, so the fight runs about 60-90 s.
- Each Testing Strike takes ~17% HP and a Root Rush ~34%, so the fight is winnable solo only by stepping out of the tells. Expect it to be tight. Tune it from Tyler's playtest; the main knob is the boss HP multiplier.
