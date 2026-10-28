---
name: godot-test
description: Run or write automated checks for the game: headless Godot tests, physics-rate timing, isolated saves, logs.
---

# Godot tests
1. Tests live in `game/tests/`. Follow the pattern of existing tests there.
2. Run headless: `godot --headless --path game -s <test_script.gd>` (Godot path from studio_paths.cmd on Tyler's PC). Capture stdout and stderr to a log.
3. Use an isolated save folder and disabled autosave; never touch player saves.
4. Time behaviour in physics ticks, not wall-clock seconds. Test the full player route, not isolated points.
5. A pass needs the test's own success line, not just exit code 0. Read warnings; report shutdown leaks separately from failures.
6. Report: tests run, passed, failed, skipped, log path. Failures first.

**Research pointer:** For grips and tool contact, the validator checks and thresholds are in `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (validator section). Start with those; thresholds are PROVISIONAL (OPEN-QUESTIONS 23).
