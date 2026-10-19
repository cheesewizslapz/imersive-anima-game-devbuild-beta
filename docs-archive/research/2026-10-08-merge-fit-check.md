# Merge and fit check: garage, The System, Echo and the wider hub · v1 · Oct 8, 2026

Written by Claude (Project chat) at about 10:30 pm on Oct 8, at Tyler's ask ("the consistency pass on the garage and System itself, then the merge… what can be built in where, what lines up… in a very broad spectrum"). Two fresh helpers who wrote none of tonight's changes did the work. One read the foundation cold for contradictions. The other read the foundation against the one-plan draft, the garage build plan, the studio-garage doc, the hologram doc, the proofs, round 4, the deep research, the catalogue plan, the Anima map, the immersive doc and the master design. **Rule (Tyler):** the merge checks fit; it does not re-open decisions. C$0.

**Update (about 11 pm):** Tyler made all 18 decisions in section 2 by voice at about 10:40 pm; they are saved in foundation v3.27 (see its records lines), with three items left open there (manual mood dial as override, the walk-up usage record, and whether deploying an AI piece "at the right level" locks a feature). The one-plan draft was folded to v2 from foundation v3.28. Section 2 below is kept as the record of the recommendations.

**Already done:** foundation v3.25 saved tonight's round 4 decisions. v3.26 applied every consistency fix that changes no decision (stale lines, wording, old records tagged as superseded). Everything below that would change what a decision means waits for Tyler.

Words used: **recipe** = the plain data file listing what sits where in the room. **Kit** = the snap-together pieces the garage is built from. **Master design (MD)** = design/anima-master-design-v2-frozen-2026-10-03.md, the hub server's design with an 11-step build order.

---

## 1. Bottom line

1. **Almost everything fits.** The real problem is drift: the foundation (v3.26) is newest and wins, but the garage build plan, the studio-garage doc and the one-plan draft still describe an older garage (one fixed model, baked light, editing tool late, a one-button day/night switch, no Echo, no seeds).
2. **Your next step fits cleanly:** garage P0 = one kit room plus a small outdoor patch you can walk around in, nothing wired up, then a short lesson. It mostly reworks the Godot project already built in the garage proofs, and the queued lighting test rides along with it.
3. **The biggest open question across the whole project:** how The System relates to the master design's Genius Ladder and Academy (both claim to be "the one progression engine", and the Genius Ladder still has streak shields and show-named levels). Decision 1 below.
4. **Biggest gap for builders:** where The System's and Echo's records live (laptop or server) and how the garage will read real hub events later.
5. **Cheapest future-proofing:** version control on the garage folder before the first model goes in; stable IDs in the recipe; start Echo's "first memories" log now.

---

## 2. Decisions for Tyler (one at a time; none applied)

Most important first. Each has the options and a recommendation.

1. **The System vs the Genius Ladder and Academy (MD section 13).** Recommendation: The System's XP engine *is* the hub's one progression engine; the Genius Ladder's decision-quality score becomes one track inside it; Academy lessons become quests; the show-named level names and streak shields are retired (they break originals-only and no-streaks). The master design is frozen, so this goes in its live copy.
2. **Do any real tools still unlock with level?** v3.26 reworded section 6 to "technique quests and taught techniques unlock as the basics are earned; the real tools stay usable from level 1 (item 18)". Confirm that reading. Same question for the garage tool wall ("empty hooks show what's locked"): recommendation, hooks fill as he *learns* a tool, never to grant access. Also: does "deploy an AI piece into Anima at the right level" lock a real feature?
3. **What unlocks the pieces Claude builds now?** Sealed pieces unlock "only by earned skill levels", but unlock-phase pieces come from his main level on the progress track. Recommendation: "unlock only through levels he earned: a skill level, or his main level on the progress track."
4. **Dropping a quest takes back gear, but every collected look stays forever.** Recommendation: the redemption cost *locks* one earned piece on the rack (still in his collection, not wearable) until the redemption quest; say whether it's the look, the perk or both.
5. **Who judges.** "Tyler is the judge, top rung included" vs "he doesn't grade his own quests" and "no AI judge" for rank. Recommendation: grading stays inside Anima (tests, Echo, Claude grade quests); Tyler's own say decides only the top creative rung; rank comes from his builder profile.
6. **Hidden "???" upgrade branches vs "everything viewable".** Recommendation: every designed branch is visible (sealed ones behind glass with progress); "???" only marks branches not designed yet.
7. **Echo counting skipped chore days.** It's a streak in all but name. Recommendation: Echo can notice a chore left undone ("dishes piling up") and rib him; no day count is kept or shown.
8. **Centre of the room.** The shell decision put a hologram pit in the centre; tonight's call is table first, pit later. Recommendation: the centre ring holds the planning table now, with the pit's footprint reserved under it.
9. **Day/night: real clock or by feel?** Recommendation (already in the one-plan draft): the clock sets a default lean; he can turn the dial any time; where the light, blended and grimy zones sit never changes.
10. **The mockup order.** Three different "first" steps exist. Recommendation: file merge, then the design session, whose output is the full interior mockup (ChatGPT flat mockups feed it); garage P0 (the kit room) is a walk-around test space, not the final look.
11. **Builder rank.** Used but never defined (pieces have ranks; does Tyler have one?). Needs one line.
12. **Perk "pairs".** Pairs of what, and does a rank stay with the look, the perk or the piece? Needs one line each.
13. **Admin override and sealed pieces.** Can an override unseal gear? Recommendation: no; overrides fix mistakes, never grant unlocks (matches "no shortcuts").
14. **Silent usage log on display.** Recommendation: add "a record he visits; never reacts or draws attention; no day-in-a-row count."
15. **Life bar XP.** The one-plan draft says Life is "not for XP"; the foundation (newer) says it earns XP. The foundation wins; just confirm the low-pressure intent stays.
16. **To-do board ticks.** Recommendation (from the draft): XP only when the task is a System quest and has been checked.
17. **Engine split (low urgency).** The master design builds the hub's map view in 2D and said Godot was "off the table", to revisit once a 3D world is planned. Recommendation: Godot is the 3D garage and world engine; record the revisit.
18. **Not yet discussed from round 4:** item 9 (bench learning rules: optional "guess first", "lift the hood", machine splits earn no XP), catalogue licence tags (mostly covered by the catalogue's existing licence field; add a "no-train" value), the merge map's "blended" colour and behaviour test.

---

## 3. Fit map (where each piece lives and plugs in)

| Piece | Owner doc | Depends on | Feeds | Master design link |
|---|---|---|---|---|
| Garage kit and placement tool | Foundation section 11 (newest); build plan Phases 0 and 3 are older | Blender, Godot, the recipe, kit sizes, a wall rule (open: round 4 A2-1) | Everything in the room, the hologram table, wipe-and-redraw, the open world, Blender and Godot quests | Not in the 11 steps; follows MD section 17's "build 3D-ready" rule |
| Lighting | Foundation section 11 (SDFGI plus the VoxelGI test) | The kit room, the laptop's graphics card, glow only on real emitters | The bench's hidden light, the day/night dial, the mood braid | "No neon" from MD section 17 |
| Hologram bench, table, pit | Hologram idea doc plus foundation v3.25 | The recipe, kit pieces built as parts, the Catalogue | Proof on the bench, the real-life tech bar, painter mode, the image brain | The image brain later needs the laptop model (MD step 8b) |
| Seeds and trees table | Foundation section 11 | Quest, skill and progress data; shared camera handling; a spot in the room (open) | Stuck state, gold mending, plateau trail, interest levels | Sits beside the Academy skill tree (decision 1) |
| Character card and inventory | Foundation section 6 | Avatar v1, Echo's body v1, Catalogue sections, kind tags, rank ladder | Try-on, sealed rack, perk swaps | None |
| Garage Catalogue | Reference catalogue plan (the private board page) | Its page and data, exported as JSON; later the hub's asset tables and the librarian | Glass rack, inventory, try-on, licences, training filters, first-build versions | MD step 3 (the librarian; the database row is the truth) |
| Echo: body | Foundation section 5 | The living-brain look (MD step 8a page), Godot | Card, panels, check-ins, "go fetch" | MD step 8a; two engines (gap 9) |
| Echo: memory | Foundation section 5 | A small database file on the laptop, overnight graphics card time | Mood guesser, "What Echo knows about me", grading, callback quests | A connected second brain beside MD steps 2 to 3 |
| Echo: mood | Foundation section 4 | Activity history, check-in answers, privacy panel | Interest levels, pushes, wall vs frustration | None |
| The System: quests, XP, skills | Foundation sections 1 to 4 and 6 | The event record, grading, starting profile, Catalogue | Panels, seeds, activity page, gear, Echo's reactions | **Overlaps MD step 8c** (decision 1) |
| Activity page and event record | Foundation section 6 plus round 4 Job B | One event record | Daily summary, Logbook object, props lighting on real events | Repeats MD section 3's event stream; hub events exist from MD step 2 |
| AI Forge breeding tank and merge map | Foundation section 2 plus round 4 section 4 | Python on the laptop (toolbox already installed), not the garage | Tank prop later, Forge XP, models put to work | MD's Evolution Lab and its gate: Forge-built models enter Anima through that gate |
| Open world | Foundation section 11 | Kit, recipe, walking, later chunk loading | Portal, test worlds, game mode, living range | None; matches the immersive vision |
| Life bar | Foundation section 2 | Echo checking photos (needs an image-reading model), a phone upload path | Pit stops, keepsakes | MD step 6's phone capture could be the upload path |

---

## 4. Suggested build order

**Phase 1: Garage P0 (kit), Tyler's next step.**
- One plain kit bay with a tall roof, a few placeholder blocks, a roll-up door, and one ground chunk outside.
- A first-person walker that can't pass through walls (round 4 rungs G3 and G4).
- The SDFGI vs VoxelGI test run in the real room.
- Nothing wired up; a DEMO tag on screen.
- Reuse the garage proofs' Godot project, glass loader and tamed lights.
- Before the first model goes in: put the folder under Git with Git LFS (version control plus big-file storage).
- Name it "Garage P0 (kit)" so it isn't confused with the old garage Phase 0 or the hub's P0 safety checklist.
- *Cheapest proof:* the proofs project already has SDFGI as lighting mode 3; run it in the full room first.

**Phase 1b: short lesson, straight after.** Round 4's first 5 steps: a 2 m tile in Blender, GDScript lessons 1 to 5, a Godot scene with a light switch, export the tile, walk on his own tile in the outdoor patch. Log what he does as the first seed events. *Cheapest proof:* one quest card with its success target and XP written down by hand, no System code.

**Phase 2: avatar v1 and Echo v1, side by side.**
- Avatar: a stand-in built by Claude, scaled to the 2 m grid, with a standard humanoid skeleton (bone names other tools recognise), as a T-pose GLB. Tyler's own avatar stays a later Blender rung.
- Echo: body only, the living-brain look under a see-through skin, idle and "resting above his head" states only, nothing faked. *Cheapest proof:* a glowing, breathing shape from Godot particles or a mesh.

**Any time alongside, laptop only, C$0:** Echo's memory speed test (100,000 practice events, about an afternoon); the NEAT crossover experiment and a 2D merge map; the Day Sheet done by hand.

**Phase 3: placement tool v1 and the look.** Mouse ray, grid snap, green/red ghost, undo, saved to the recipe (rungs G6 and G7 as the done test). Kit pieces one at a time. The design session and the full interior mockup (decision 10). Mood braid laid out by eye; day accent picked live.

**Phase 4: hologram table v0 and System v0, side by side.** Table: draws the recipe small, plus the hidden light (*cheapest proof:* a second camera on the recipe at 1:20). System: event record file, quest and XP data, one floating panel, skill board, three still seeds, Catalogue fields, the character card (*cheapest proof:* data files and one panel before any seed sprouts).

**Phase 5: Echo talks.** Text chat on a free model, writing to its diary; "What Echo knows about me" and the privacy panel; grading of work tests can't check. Gate: the speed test passed.

**Phase 6: wired props and the Forge in the room.** Props light only on real events (needs MD steps 2 to 4 and a read path into the garage); Logbook object; weekly scan; Forge station with the NEAT tank; gear, sealed rack, perks.

**Phase 7: later.** Portal and a test world, the pit, exploded parts, painter mode, Life bar photos, Echo's voice, the mood module, the land generator, game mode.

**Separate track:** the hub server's build steps keep their own track and credit; nothing above touches them.

---

## 5. Drift between docs (wording fixes for the fold; foundation wins)

Newest first: foundation v3.26 > round 4 > one-plan draft (built from foundation v3.3) > proofs results > garage build plan > studio-garage (Oct 7) > immersive (Oct 7) > master design (frozen Oct 7).

1. **Lighting:** build plan and draft say baked; foundation says live (SDFGI) with the VoxelGI test; baked only for a finished showpiece.
2. **Build mode:** build plan says a move-and-rotate gizmo in Phase 3; foundation says our own placement tool early. Fix: placement tool v1 (grid snap, ghost, undo) early; gizmo, locks and editor panels in v2. Claude builds v1; Tyler rebuilds it as rungs G6 and G7.
3. **Day/night:** build plan's one-button switch vs the foundation's dial and braid. Fix: the dial shifts the lean; zone placement never changes (clock vs feel is decision 9).
4. **Garage height:** studio-garage's tall glass-roof bay with mezzanine vs a 3 m kit storey. Fix: the tall bay is two kit storeys (about 6 m) open to a glass roof, with the mezzanine as a partial upper floor; tuned by eye.
5. **Fixed model vs kit:** the Phase 0 blockout (1,794 objects) becomes the reference; the garage is rebuilt as kit pieces from P0.
6. **Centre of the room:** decision 8.
7. **Echo:** the build plan and draft have an unnamed companion; copy the foundation's Echo in.
8. **Avatar timing:** studio-garage says later, built by Tyler; fix: a Claude stand-in v1 for the seed, Tyler's own build later.
9. **Three seeds:** missing from the build plan, studio-garage and draft; the draft's chalkboard and orbs overlap the quest-tree seed. Fix: the seeds table is the home of the three trees; the chalkboard and orbs link to it.
10. **Skill cap:** the draft says "a level out of a cap"; foundation says no cap.
11. **Life bar XP:** decision 15.
12. **Tool unlocks:** decision 2.
13. **To-do board XP:** decision 16.
14. **"Studio first, System later"** (Oct 7) vs one whole (Oct 8). Fix: System places are designed into the mockup from the start; features switch on later.
15. **Genius Ladder:** decision 1.
16. **Engine split:** decision 17.
17. **Old status lines:** studio-garage "nothing built yet" and three.js/PixiJS lines; build plan "waiting for Tyler's look" (he tested it Oct 8 afternoon); Catalogue counts of 154, 158 and 168 in different places.
18. **Echo's tone:** "starts a bit whiny" vs "never needy, never guilts". Fix: early Echo is limited and a little clumsy, never needy or guilt-tripping.

---

## 6. What the one-plan draft needs folded in (after the decisions above)

- Point to foundation v3.26, not v3.3.
- New section 11: kit, flow, kit sizes; SDFGI with caveat and test; placement tool; ley lines, block skeleton, wipe-and-redraw; the seed and Echo's birth; open world (garage first, generator, cartoon-chaos tone, living range, game mode); weekly scan; quest tree as the brake; three seeds and their looks.
- Section 0: concepts locked, looks open until the design session.
- Section 2 (places): seeds table zone; centre per decision 8; hidden bench light; Logbook and usage-log objects; gear rack with sealed pieces fully shown; in-garage browser.
- Section 3 (rules): no outside judges; only Echo watches; the XP rules.
- Section 4 (System): no cap and plain sum; leveling shape; plate, daily batch, pick-one slot, stretch quest, success target; interest levels; house rules, callback quests, proof on the bench, Stuck state, gold mending, hardened branches, plateau trail, monthly check, points-off view; Life bar; rank ladder and builder profile; progress track; all gear rules from items 18 to 20 and round 4; card and inventory; activity page and parked streaks; AI Forge rules.
- Echo section: name, body, roaming, two brains and routing, everyday go-to, speaks up, text then voice, memory and speed test, steadiness, safety, mood guesser, "What Echo knows about me", privacy panel, check-ins, browser gate, feelings never a hook, no usage flagging, outside tech news.
- Phases: apply drift fixes 1, 2, 5, 6, 7, 8; replace Step M's "how" with section 11's flow; add Garage P0 (kit) plus the outdoor patch as the next step.
- Open items: decisions not yet made from section 2 above.

---

## 7. Gaps a builder would hit

1. Where System and Echo data lives (laptop file or server event stream), one event format for both, and how Godot reads hub events (read-only feed over the private network?).
2. Which model runs Echo v1 and grades work at C$0 (laptop model, a free cloud tier, or Tyler's Claude plan by hand); photo checking needs an image-reading model.
3. Wall and origin rule for kit pieces (round 4 A2-1), needed before the second piece.
4. Recipe v3: stable prop IDs, kit-piece references, a lock flag, a version number, a wrapper scene per piece (A2-2).
5. Walking: controller and camera spec, eye height, switching between top-down and walking views.
6. Outdoor patch: size and what's on it.
7. Where the seeds table, skill board, quest board and gear rack sit in the room.
8. Catalogue fields: unlock status (locked / sealed / unlocked), kind tags, a "no-train" licence value, new zone tags, a built-and-unlocked section.
9. Echo's body in two engines (the living-brain page is web, Echo is in Godot): shared data or two renderers?
10. The first quest list for the P0 lesson (round 4's ladder rungs are ready).

---

## 8. Future-proofing (cheap now, expensive later)

| Choice | Now | Later if skipped |
|---|---|---|
| Git and Git LFS on the garage folder, lowercase file names | About 15 minutes | Re-adding every big file; name bugs after export |
| Recipe v3 with stable IDs, version and lock flag | One change while the room is small | Rewriting every saved layout |
| One event-record format for Echo's diary, the activity page and the hub; start a seed log now | Write the fields down once | Echo's first memories lost; two diaries drift |
| Kit origin and wall rule before piece 2 | One decision | Seams and re-making every piece |
| Avatar with a standard humanoid skeleton | Name the bones right | Re-rigging; losing ready-made animations |
| Echo's body stored as data (points and links) | Small | Building the brain look twice |
| Catalogue fields while items are few | About 20 minutes | Hand-tagging hundreds of items; licence mistakes |
| Reduce-motion and text-size switches | Small | Retrofitting every panel |

**Don't build yet:** chunk loading, multiplayer, live AI tools driving Blender or Godot, XP numbers, the walk-in pit, photo-into-parts, the hub map engine decision.

---

## 9. Consistency pass: what was applied in v3.26 (wording only)

Stale "queued/waiting" lines updated (hologram research, merge map, pacing numbers, memory mechanics, Echo routing, seed looks, activity page, perk research, panel frequency, next research); mood and check-ins worded as Echo's; tool unlocks reworded to item 18 (decision 2 confirms); "every rank equippable" now "once unlocked"; card slots now "gear and extras he has built or unlocked, never try-on items"; hardware milestones are "big unlocks along the track" (the track has no top); raw mood notes fade "into the archive" (the diary is never deleted); the Stuck state names a branch on the skill-tree seed; section 8 marked done; the hologram as the only cool light now says "table (later the pit)"; old records tagged as superseded; one old record's word "crypto" removed (word scan otherwise clean).

**Not done here:** merging the dated lines into decisions/decision-log.md (its home is moving to the GitHub repo; do it there with a line-level edit), the one-plan draft fold (waits on section 2's decisions), and reading the full decision log, status ledger and Our Words.

*C$0. Nothing installed, bought or built.*
