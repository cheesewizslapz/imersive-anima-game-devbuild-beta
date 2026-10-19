---
name: greybox-prototype
description: Build a rough playable test of a mechanic, room or encounter with placeholder shapes to prove it is fun and clear before any art.
---

# Greybox prototype
1. State the one question the prototype answers (e.g. "is the dodge timing readable?").
2. Build in a separate test scene under `game/scenes/prototypes/<topic>/`. Plain shapes, one colour per meaning (walkable, climbable, danger, goal).
3. Use real player controls, camera and physics rate. Put tunable numbers in an exported variable or data file.
4. Run it. Record what happened, not what you hoped. Capture before/after from the same camera.
5. Verdict: keep, change, or cut. Nothing from the prototype goes into the real game without a spec.
6. Journal entry with the answer to the question.
