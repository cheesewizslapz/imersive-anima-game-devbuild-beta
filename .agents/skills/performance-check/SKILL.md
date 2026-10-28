---
name: performance-check
description: Measure frame time, memory, draw calls and triangle counts against the RTX 4060 budget before and after changes.
---

# Performance check
Budget (starting point): 16.6 ms frame (60 fps), GPU under 12 ms in busy scenes, VRAM under 6 GB, a few thousand draw calls at most.
1. Fixed camera path or fixed views; warm up before measuring (e.g. 120 frames).
2. Record frame time average and worst, GPU time, VRAM, draw calls, primitives (Godot monitors/profiler).
3. Same measurement before and after the change. Report the difference.
4. Fixes in order: cut overdraw/transparency, LOD and visibility ranges, MultiMesh batching, shared materials, occlusion, shadow distance, texture sizes.
5. State clearly: local observation on one machine, not a guaranteed FPS.

**Research pointer:** For animation or gathering work also read `docs/research/2026-10-19-mmorpg-gathering-animation-methods.md` (cost ladder) and `studio/TASK-MAP.md`.
