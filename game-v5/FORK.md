# Immersive Anima v5: the rebuild master

Forked on 2026-10-28 from the visual pilot (`C:\LocalStudio\GameEngine\anima-visual-pilot`) at sealed revision 31
plus the gated but unsealed revision 32 (wrist work), as Tyler chose (DECISION-LOG 2026-10-28).

- Lean copy: assets, data, scripts, shaders, source and project files (520 files, 582 MB). Not copied: the Godot
  cache (`.godot`, rebuilt on import), review captures (`evidence/`) and temp files (`userdata/`); they stay in the pilot.
- The pilot stays as the approved reference and is not changed.
- v4.3 (`immersive-anima-v4.3`) is a parts bin: its systems are ported here one at a time.
- Scripts in `source/` now resolve their own project folder; originals are in `_fork-backup/`.
- Launch with `Start-Game.cmd`; headless import with `Import-Game.cmd`. Godot runs only through
  `python -I tests/run_suite.py` or with Tyler's OK.
- GitHub: synced to the repo folder `game-v5/` by `Sync-To-GitHub.cmd`.
