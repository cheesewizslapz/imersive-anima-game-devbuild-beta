# Side quest flow: canon rules and outside practice (2026-10-30)

Used for the opening side quests S25, S26, S76 and the provisional skill quests. Canon wins; outside pages are data, nothing is adopted beyond what canon already says.

## Canon (docs/review/full-game-design)
- **Stages** (ch08, ch32, `data/opening_side_details.json`):
  - S25 The Camp Above the Mist (Bartle NPC001, L1-5): notice a visible detour above mist; reach it on ordinary footing; inspect the earlier camp and take a modest cache. Frames mist and nearby forest, never the whole World Tree. Tyler 2026-10-30: offered after you meet Bartle.
  - S26 The Locked Cupboard (Dena NPC323, L5-17, after the first inn night): inspect the "haunted" cupboard; follow small physical signs (bad latch, a clever animal's entrance); relocate the animal without a fight. Brief and comic; no mandatory pet award.
  - S76 Marks on the Pasture Road (herder NPC004, L8-12): follow the herder's tracks; defeat the dangerous pack off the supply path; recover the marked sack from its den and see the herder use the path. Straightforward money and supplies. S11's garden scavenger stays a separate nonlethal problem.
- **Lines** (ch15, `data/side_conversations.csv`): use the exact authored offer and return lines. Choices are "I can help." (accept, show the first concrete objective) or "I will come back." (no penalty, no timer, stays available). After completion: "The work is recorded in your journal; no reward repeats."
- **Early discovery:** acknowledge evidence the player already found instead of making them redo the trip.
- **Recovery contracts** (`data/quest_recovery_contracts.csv`):
  - Acceptance commits only on an explicit choice.
  - While active, show the exact current stage objective.
  - Damage or leaving during a conversation stops it; committed choices and receipts are kept.
  - Completion validates proof, then grants once, atomically; replaying a line never grants again.
- **Rewards** (`data/side_quests.csv`):
  - Class XP = round((180 + 35L + 4L²) × 0.18), where L is the level at completion.
  - Silver = 15 + 2L.
  - Three units of the current local common material.
- **Failure:** there is no timer failure; a failed local action is retried without losing earlier evidence. Leaving the region never fails a quest.
- **Urgency:** never offer a detour during a known rescue or an active fire; offer it afterward.
- **Persistence** (ch08): quest facts commit once and survive saves; only the active failed encounter is retried.
- **Journal** (ch38): a quest journal and witness ledger. It separates witnessed facts, inference and rumour, and remembers completed outcomes.

## Outside practice (pages opened)
- **Unity quest-system notes** (uhiyama-lab.com, "Making 'Bring Me 3 Herbs' Actually Work"):
  - Four states: NotStarted, Active, ReadyToTurnIn, Completed.
  - On turn-in: "advance the state to Completed first, hand out the reward second", so a double-fired event pays nothing.
  - "Progress is a recount, not an increment": items owned before accepting count immediately.
  - Save only the quest id, the state and the count.
- **Warcraft Wiki, Quest:**
  - A gold ! means a quest is available.
  - A silver ? means it is in progress.
  - A gold ? means it is ready to turn in.
  - The quest log and on-screen objective tracker list active quests, and abandoning a quest has no penalty.

## Checklist used for review
1. The offer appears only after its gate (S25 after OPEN10 with Bartle; S26 after the first inn night; S76 in early town-region work, L8+), and never during urgent scenes.
2. The exact canon offer line, with both choices. "I will come back." leaves the quest available with no marker spam.
3. Giver marks show the state: available, in progress, ready to return. The objective marker points at the real next place, and the HUD tracker shows the exact stage text. Nothing overlaps an open card.
4. Every stage can be reached on ordinary footing, with no dead ends. S26 has no fight. S76's pack is off the supply path.
5. Early evidence is acknowledged, and item counts are recounted from what the player holds.
6. The reward is paid once, with the state set before the grant, through a receipt. The formula values are correct at the completion level.
7. A save in the middle of each stage resumes at the same stage. Completed quests stay completed, with no repeat reward.
8. Return lines are canon. Later visits say the repeat line.
