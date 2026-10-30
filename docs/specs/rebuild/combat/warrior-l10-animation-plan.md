# Warrior level 10: ready-made clip picks

Status: provisional visual studies, not approved animation or gameplay changes. Full measured inventory: [warrior-l10-clip-inventory.md](warrior-l10-clip-inventory.md); contact sheet: [warrior_l10_clip_picks.jpg](warrior_l10_clip_picks.jpg).
Opening loadout is longsword AND shield. Sheet uses a crude temporary longsword mesh, no shield; the grip, combat weapon and shield are not implemented. The wide render and several crouches fall short of the requested ~70% body height. Sheet percentages are samples, not verified impact frames.

| Ability (motion) | Candidate (source duration) | Backup | Speed / hit frame | Why / caveat |
|---|---|---|---|---|
| L1 Measured Blow (QS) | Sword_Regular_A (0.417 s) | Sword_Attack (1.500 s) | 0.641x to fill 0.65 s; event 0.22 s corresponds to source 0.141 s ? frame 3.4 at 24 fps | Short sword attack; visual contact at that frame is **unverified**. Backup needs 2.31x for total; neither event sync nor recovery is proven. |
| L2 Shield Turn (PC) | Sword_Block (1.208 s) | Shield_OneShot (0.833 s) | No fixed counter frame: block for 0.5 s, counter only on actual hit. 6.04x to fit current 0.2 s presenter is unsuitable. | Defensive pose only; no conditional counter in the clip. Separate triggered counter and shield fit needed. |
| L4 Sweeping Reach (WS) | Sword_Regular_B (0.500 s) | Sword_Regular_Combo (3.000 s) | 0.556x to fill 0.9 s; event 0.35 s corresponds to source 0.194 s ? frame 4.7 at 24 fps | Sword swing candidate, but the 120? planted sweep and frame of actual contact are unverified. Backup requires selecting a segment or 3.33x; no segment validated. |
| L5 Iron Guard (GB) | Sword_Block (1.208 s) | Idle_Shield (2.500 s loop) | Immediate effect; no hit. 6.04x for current 0.2 s presenter is unsuitable; hold a guard pose instead. | Defensive start only; 3 s frontal guard requires hold/exit and shield fitting. |
| L8 Rallying Call (SH) | Idle_Rail_Call (2.500 s) | Yes (2.500 s) | 4.17x to fill current 0.6 s presenter; pulse 0.3 s maps to source 1.25 s/frame 30. | **No decent confirmed shout clip**: these are gestures, not a verified heroic call. SH remains OPEN in canon; choose direction before implementation. |
| L10 Driving Charge (RC) | Sword_Dash (1.542 s) | Shield_Dash (1.083 s) | Variable: hit on contact, no fixed hit frame or fixed total duration in canon. | Forward burst candidate only; travel distance, foot sliding, shield and contact must be tested with gameplay-driven movement. |

Speeds are source duration divided by target duration: below 1 slows down. Source-frame numbers are mathematical event positions, **not** observed contact frames; actual motion impact and timing need frame-by-frame review. Full-length speed fitting alone can miss the canon event. Offensive GCD is 1.5 s; don't stretch guards, charge, or the GCD to hide mismatch.

## Built and missing
- `scripts/combat/player_melee.gd` has six slot/effect paths, unlock checks, Resolve, cooldowns, auto-attack and GCD. A10 currently heals self only; damage uses provisional attack rating without gear/mitigation. Canon and tests remain the authority for remaining gaps.
- `action_committed` is emitted but has no subscriber in game scripts; player locomotion chooses idle/walk/jog and no ability-specific animation is triggered. A01 currently has **no wired strike clip**. UAL1 `Sword_Attack` is used by gathering code, not this ability.
- `scripts/player.gd` instantiates v5 and UAL1 but creates no equipped combat sword or shield mesh. Opening gear records do not establish visible weapon attachment. Source packs UAL1/2 are licence logged; mannequin embeds both.
- Need real weapon/shield assets and grips; event-synchronised animation presenter with independent parry/counter and variable charge; visual verification in motion; then integration tests through `python -I tests/run_suite.py`. No new motion should be hand-built.

## Tyler decisions
1. Rallying Call: choose a heroic sword-raised signal, an unarmed shout gesture, or source another ready-made clip. Recommendation: source another clip; existing gesture is weak.
2. Shield Turn and Iron Guard: opening kit already includes a shield. Confirm shield shown in hand in combat and whether guard may also work with other supported weapons; the abilities list those weapons, so do not silently require a shield.
3. Review the sword grip, sweep direction and charge in motion before approving the choices. The sheet is a pose survey, not proof of impact timing or gameplay feel.
