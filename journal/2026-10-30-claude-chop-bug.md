# 2026-10-30 — Tyler's chop bug report (Claude)

- Tyler (screenshot while playing): "axe goes into the tree" (the chop animation itself is fine) + the "15 m" objective edge arrow drawn over the gather card.
- Measured, not guessed: new test tests/measure_chop_reach.gd (+ jobs measure_chop_reach, measure_chop_reach_close in core). The plain TreeChopping blade reaches ~0.55 m past the feet; from the assist stance (0.56 m to the bark) it stops 3 cm short. Clicking Chop while standing closer started the chop in place, so the axe went inside the trunk.
- Fix: gathering_visual.gd eases the player back to the 0.56 m chop stance during the plain chop (PLAIN_CHOP_STANCE). Close-start case now ends 6 cm outside the bark (PASS); normal case 3 cm (PASS).
- Fix: opening_mq01.gd hides the objective edge arrow while the gather card is open or a gather runs.
- smoke, gather_card, mq01_flow PASS. Not yet played by Tyler.
