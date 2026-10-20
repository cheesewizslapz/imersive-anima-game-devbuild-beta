# The plan we already have: from the pilot to level 40
2026-10-19. Summary of canon (no new design). Sources: ch59 (newest, 18 Oct) line 105 and "Quality gate"; ch56 (six build steps); ch44/45 (build queue OPEN01-17, OPEN_TASK01-11); ch48 (workflow); ch55 (rewards, contract); ch17 and ch12 (order after the first playable); COMPLETION-AUDIT; `data/opening_release_contract.json`, `data/opening_content_subset.csv`, `data/main_quests.csv`. Read by six parallel readers; numbers below are theirs, spot-checked where marked.

## The order (canon)
1. **Woodland pilot** (homestead/forest, gathering). Built through checkpoint 32 + nonstop-1. *Here now.*
2. **Tyler's visual review** of the pilot: accept it or call it "good enough" (ch59 "Quality gate": expand only after this).
3. **Asset-family batches**, then **home-to-inn integration = the first playable** (ch56 steps 1-6, ch44 OPEN_TASK01-11):
   homestead -> departure -> forest camp -> survive the dragon/demon clash -> dawn recovery -> Bartle's wagon vs 3 level-3 Ruvashi -> cargo -> two road legs -> Old Crown Ford (Ketta, Elda) -> first night at Dena's inn -> saved town morning, MQ03 offered.
   MQ01 + MQ02, 17 beats, Warrior (CL01) + one origin, solo. 2,818 class XP = about **level 8**. Acceptance: 24 + 18 cases (`opening_release_contract.json`, all `not_run`).
4. **Exported playable acceptance**, then player feedback (ch59 line 105).
5. **"Expand toward forty"** (ch44): finish the 1-40 region one dungeon at a time (ch17 para 2; ch12 steps 2-4: D01-type dungeon, crafting loop, home piece, companion, rescue, road reopening, Confluence vendors + Guild investigation, the level-40 city and basin job). The MQ07 floor rule tops class XP up to 40 at the end of the arc, so the main path alone reaches 40.

## The one gate
Canon keeps the adventure build on Tyler's hold: ch56 header, ch57 line 3, 00-START-HERE line 3, AGENTS.md rule 7. ch59 lifted it **only for the pilot**. COMPLETION-AUDIT para 4 names the release: Tyler "authorize[s] the existing build lead to use chapters 44/55/56 and the chapter 48 workflow". Once released, ch59 line 107 says ask Tyler only for a real design conflict, so routine fixes do not stop him.

## What exists today (built, not paper)
- **Pilot:** `Start-Pilot.cmd` (master `C:\LocalStudio\GameEngine\anima-visual-pilot`). Walk, gather wood and ore, F6/F9 position save. No combat, no quests.
- **v4.3 sandbox:** `C:\LocalStudio\Play Immersive Anima.cmd` (the repo `game/` is an identical copy). Character creation, hub, combat, 9 RuneScape-style skills to 99. None of the canon story exists in it: 0 files mention Bartle or Confluence, the quest tracker is demo-only, saves write `"quests": {}`, and `game/scripts/campaign/` is empty. A campaign store was started and parked at `GameEngine\_terrain_work\opening_deferred\campaign_store.gd`.
- The design data is ready: 418 files in `docs/review/full-game-design/data/`, none imported into `game/`.

## Agents can fix without stopping Tyler, once the hold is released (ch44/55/56 already specify these)
- Campaign save state: versioned `quests.campaign`, atomic critical saves that bypass the 60 s autosave throttle (`save_manager.gd`), a separate test profile that starts at the woodland home and keeps old saves. Reuse the parked `campaign_store.gd`.
- Quest and stage runner from `main_quests.csv` and the opening CSVs (beats, dialogue states, clash timeline, scavengers, cargo, wagon).
- Overall class level and XP (`xp_curves.csv`) alongside the existing skills; Warrior A01-A03 and A08-A10 plus Resolve from `opening_warrior_action_contracts.csv`.
- HUD: route slots 11-12 and the second bar to real abilities; remove the demo `_land` path; show disabled reasons.
- Grave respawn at 25% HP instead of full HP at a waypoint (`player_combat.gd _wake`); integer-copper adapter over shards; import the opening item subset.
- Fresh test run of the v4.3 suite (last evidence is 17 Oct), plus the 24 + 18 opening cases written as godot tests.
- Pilot: GPU fix (shadow casters; 26.5 -> 13.7 ms with shadows off), seal checkpoint 32 + nonstop-1 after the rendered gates.

## Decisions only Tyler makes (most have provisional defaults already)
1. **Release the hold** for the first playable (and call the pilot good enough). *Blocks everything above.*
2. Character for the first run (OQ 5): canon's memo recommends the orange warrior.
3. Dragon and demon sources for the clash (OQ 4); his 17 Oct instruction put the creatures before story work (`game/journal/2026-10-17-reference-creatures.md`). Rough, labelled stand-ins would unblock the beat.
4. Progression model: canon's class level plus 17 skills replaces or wraps the v4.3 nine skills (OQ 1 migration).
5. First-mount affordability (OQ 2), needed before level 20 riding.

## Records found stale (fixed here or flagged)
- STATUS.md "Builds" said pilot checkpoint 27; fixed in this pass.
- 00-START-HERE's chapter index stops at 58 (ch59/60 missing). It is a PC-owned doc, so it was flagged, not edited.
- `build_readiness_gates.csv` still shows GATE_PILOT `not_run`.
