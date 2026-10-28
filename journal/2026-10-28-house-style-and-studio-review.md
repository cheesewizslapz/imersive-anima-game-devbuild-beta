# 2026-10-28 — House style "Heartwood Heroic" and the full studio review

Agent: Claude Code (Opus 5.5). Branch: claude/mannequin-weights-review.

## Asked
- Tyler: merge his references (DBZ, Solo Leveling, Naruto/Boruto, JJK, Slime, WoW, Diablo, Avatar, LOTR/Hobbit) into one style and "stay on that path the entire build while following our canon".
- Tyler: "go over everything again and make sure nothing was missed and its all doable for us", then "use more agents and more experts pretend we are a actually 400 man gaming studio".

## Done so far
- Saved the house-style proposal to `docs/specs/rebuild/HOUSE-STYLE.md` (checked for personal paths: clean). Linked it from TARGET.md, added a RESEARCH-INDEX row and a DECISION-LOG entry. Commit 5829167.
- Tyler decision: the names Dragonite and Asgardian stay ("we have no pokemon and mythology isnt copy right"). Logged, and the reference README question is marked decided. Commit 4b716ee.
- Started a studio review, read-only, with 16 reviewers.
  - Three cross-checks: canon coverage, doable-for-us, and consistency with citation spot-checks.
  - Thirteen department leads: art director, character art, tech art/rigging, animation, environment, lighting/rendering, VFX, hard surface, creatures, UI/UX, lead game designer, production, world/narrative, performance/QA.

## Results
- All 17 reports came back; the conclusions are in `docs/specs/rebuild/STUDIO-REVIEW-2026-10-28.md`.
- Before writing anything, I checked these claims in the files and all held:
  - canon rig heights in `data/asset_requirements.csv`;
  - Neralith colour against DECISION-LOG 58-62;
  - the GCD contradiction (ch01:37 vs the warrior contracts csv; canon-audit Q96);
  - the level-1 Warrior kit;
  - House Storn is Asgardian (NPC023);
  - the dragon formed in "cold and chaotic light";
  - "smooth head" vs "keep the sculpted face";
  - the thigh target being wider than the hips.
- HOUSE-STYLE: 38 verified fixes, then sections 10-14 (world, render and budgets, creatures, interface, shape/value/gates), drafted by a workflow.
- A second check found about 30 more problems in the merged guide: CANON labels on Tyler decisions, loose citations, and new sections contradicting old lines. One agent applied them to the single file. I chose the band wording myself: a material change on a shared base mesh (canon data line 865), and an upgrade never changes the mesh.
- Reference library errata, applied by 3 agents with separate file ownership:
  - gear: 10 fixes;
  - peoples: 14 fixes;
  - classes, feel, VFX, creatures: 12 groups.
  - Two leftover "one shared skeleton" lines were fixed by hand.
- OPEN-QUESTIONS: item 11 corrected; items 57-62 added. STATUS, DECISION-LOG (provisional defaults and the homestead correction), RESEARCH-INDEX and START-HERE updated.

## Tyler's answers (2026-10-28)
- Tyler took the recommended option on all 18 review decisions (logged in DECISION-LOG, and marked DECIDED in STUDIO-REVIEW and in the house-style labels).
- The CMU download came with a condition: "as long as its safe". Plan: its own empty folder, text-format files only, licence logged first.
- CC0 head: research 2-3 options and show Tyler before downloading.
- Next: the v5 performance pass.

## Honest notes
- **My mistake:** I briefed some reviewers that "the homestead is the only home the player builds". The record says it is the story home and players can also build anywhere (DECISION-LOG line 51). The consistency reviewer caught it. No file kept that wording, and a correction is logged.
- **Count:** I told Tyler 16 reviewers. There were 17 (3 cross-checks + 14 leads).
- **Status:** Tyler confirmed the review decisions. The house style stays a proposal until he approves the in-engine style frame. Lighting and the face-shading order are still Claude's provisional defaults.
- **Untested:** nothing was built or run. Every number is INFERRED or provisional.
- **Performance:** the base is about 2x over its GPU budget (26.5 ms against 12 ms), and that comes first.
- **Agent count:** well past the 25 Tyler first set, after he asked for "more agents and more experts". 17 reviewers, 8 workflow agents for fixes and sections, 3 final checkers, 1 fixer.

## Research used
`docs/research/references/` (all 12 + README), `docs/research/2026-10-28-mannequin-bends-mass-style.md`, `docs/research/2026-10-29-mannequin-weights-reshape-anatomy.md`, `docs/research/2026-10-27-world-depth-terrain-alien-ecology.md`, `docs/specs/2026-10-19-pilot-gpu-budget-plan.md`.
