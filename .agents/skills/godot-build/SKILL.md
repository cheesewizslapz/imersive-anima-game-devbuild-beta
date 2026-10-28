---
name: godot-build
description: Implement or change game code, scenes and data in Godot 4.7 (GDScript) following project conventions.
---

# Godot build
Conventions:
- GDScript with static types (`var speed: float = 5.0`, typed function arguments and returns).
- One responsibility per script; scenes compose small nodes. Communicate upward with signals, downward with method calls.
- Tunable numbers in Resources (`.tres`) or JSON under `game/data/`, never hard-coded.
- Autoloads only for true global services (save, settings, audio bus, events).
- Physics in `_physics_process`; never assume a frame rate. Use the project physics tick rate.
- Names: `snake_case` files and functions, `PascalCase` classes and nodes.
- Never edit `.godot/` or import files by hand.
Steps:
1. Read the spec. If there is none, run feature-spec first.
2. Find existing code that does something similar and follow it. List the files you will touch and everything that depends on them.
3. Make the smallest change that meets the spec; keep the old path switchable until the new one is proven.
4. Add or update a test (godot-test skill). Run it if Godot is available; otherwise mark untested.
5. Pull request with what changed, how tested, what is untested.

**Research pointer:** Before step 1: for weapons, sockets, grips or tools, read `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (sockets baked per hold class, BoneAttachment3D, markers for aim/spawn) and `studio/TASK-MAP.md`.
