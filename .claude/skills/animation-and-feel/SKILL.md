---
name: animation-and-feel
description: Design or tune character animation, combat moves, hit feedback, camera and controls so the game feels responsive.
---

# Animation and game feel
1. Break each move into anticipation, action (active frames) and recovery; record frame counts.
2. Player moves: responsiveness first (input buffer, cancel windows, coyote time). Enemy moves: readable wind-ups.
3. Hit feedback stack: hit-stop, camera shake, flash, particles, sound, rumble. Add in small layers; each one switchable.
4. Contacts: use real prop dimensions; check hand/weapon/target contact distance in the engine and report the worst case.
5. Hands: keep thumb opposition separate from finger curl; check grips from profile.
6. Camera: no clipping, readable during big attacks, lock-on framing.
7. Record before/after video or frame captures from the same camera.
8. Map every gather and craft action in the recipe tables to a named clip (or a documented reuse) before building; split upper and lower body so actions play over locomotion; use in-place clips with server-driven movement; fire hit, sound and effect events from markers, not fixed timings. Details: studio/PLAYBOOK.md section 16 (untested until a golden asset passes).
**Research pointer:** Before step 1: read the weapon/skill/tool report `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` (archetypes, timings, clip budget) and the TASK-MAP row; use OPEN-QUESTIONS 7-31 provisional defaults, labelled.
