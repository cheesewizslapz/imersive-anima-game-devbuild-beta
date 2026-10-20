# Tyler's woodland weapon set (made 2026-10-19 evening) — wire in as start-area gear (~level 10)
Source: `%USERPROFILE%\Documents\Anima_WoodlandSet_v9.blend` (latest). Use the newest export of each:
- `Anima_WoodlandBattleAxe_v7.glb`: battle-axe (Warrior; two-hand or Greatblade-family form per canon ch25; check weapon_profiles)
- `Anima_WoodlandGatherAxe_v7.glb`: gathering axe (Woodcutting tool tier, start area). Tyler also mentioned a "hatchet": confirm whether it is in the .blend or whether this is it.
- `Anima_WoodlandPickaxe_v7.glb`: gathering pick (Mining tool tier, start area)
- `Anima_WoodlandRogueChainBlades_v9.glb`: chained daggers / Twin Blades (Ninja/rogue form; check canon class weapon forms)
Plan (next build stage, owner B0-data / item wiring):
1. Copy into `res://assets/art/woodland_set/` and leave the originals in Documents untouched.
2. Fit the provisional axis rule and markers (`docs/specs/2026-10-19-weapon-marker-socket-format.md`).
3. Add catalog rows as level ~10 start-area gear and tools (C rarity; stats from canon weapon_profiles and tool tiers).
4. Bind them in `art_manifest.json` with accepted:false, check grips with the hold validator, and replace the pilot's catalogue axe and pick on the gathering belt.
Studio original (Tyler), no outside licence.

**Tyler, 2026-10-20: do NOT add abilities, skills or combat changes for these weapons.** Some files carry animations. Keep their clips untouched and unused for now. They go in as equippable items and gathering tools only, with the existing class abilities unchanged. Combat for them gets discussed after Tyler plays.
