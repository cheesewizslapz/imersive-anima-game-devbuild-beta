# Actual carried matter and the movement connection

October 16, 2026, America/Regina. A numerical repair to the existing conditional movement model, not a new human choice policy or a complete body model.

## What was wrong

Collection and ingestion already retain exact represented material amounts. However, three movement checks used a rounded cargo total. That could make an amount outside the supplied movement model's range appear to be inside it. The issue occurred when attaching the motor model, selecting walking or turning, and checking an active movement before advancing time.

Eight regression cases reproduced the false approval with the original implementation. They cover a rounded mass-times-quantity product and an exact remainder smaller than floating-point display precision. The original implementation, the new regression cases and their failing XML are preserved under `out/autonomy-audit-2026-10-16/motor-load-precision/`.

## What changed

Those three checks now receive the person's actual represented cargo mass. No speed, carrying profile, source rate, biological value, task priority or schedule was changed. No tolerance, minimum cargo amount or clipped transfer was added. A supplied profile's load range describes where this limited physical model applies; exceeding it stops the diagnostic as a missing model. It must not become a person deciding they cannot move, an invisible obstacle, a new work allowance or remote information about their surroundings.

The new regression cases stop before any session mutation. A separate case keeps movement exactly at the supplied boundary available, including interruption, resume and saving/restoring. Exact accounting of the represented inputs is not a claim that measured human capability or food mass is known with infinite precision.

## What is connected and checked

The final 103-file source and the same four food-data/manifest files were frozen before validation. The focused checks passed **143 tests**. The complete suite passed **566 tests, one optional performance test skipped, two existing warnings, in 196.28 seconds**. The two warnings remain the earlier NumPy/scikit-image deprecation and all-NaN terrain-test slice.

A fresh generated-terrain trace connects the existing finite plant-part store to collection, actual cargo, selected ingestion, retained swallowed water/uncharacterized matter, private load signals, working/episodic reconstruction and a separately selected two-metre movement. The initial stock, plant identity, physical/cognitive profiles and commands are synthetic. Initial matter is 7.25 kg; 3.25 kg remains in the plant store, 2 kg is carried and 2 kg remains swallowed. Whole-material and represented constituent residuals are exactly zero. Swallowed matter does not disappear when the person moves.

Mid-movement saving/restoring and different observation intervals preserve final pose, actual performed movement time, exact matter, private memory/working-store state and world ownership. Per-call physical audit segments naturally differ when calls are split; those distinct records are retained, not rounded or rewritten to make lists match. The second individual receives no automatic message; this is not a complete hearing or social-perception test.

The first recording helper incorrectly assumed the seeded nature world began at elapsed zero. A later helper assertion incorrectly required identical per-call audit segmentation. Both original helpers and the fixture corrections are retained separately. These were recording-fixture corrections; the tested production source did not change after the full suite.

## What this does not supply

The movement model still uses explicit conditional kinematics. It does not yet calculate total body-weight forces, digestive transfers, energy use, hunger, impairment or a complete locomotion model. The load signal concerns carried material; it is not automatically a signal about the contents of the body. Retained swallowed food is not absorbed energy or hydration.

Living plant populations, growth, phenology, harvesting damage, mortality and regeneration remain missing. The finite stock must not refill on a timer or acquire a sustainable-take quota. The latest evidence limitations remain in section 34.

The production individual mind, complete attention/affect/motivation/deliberation, actual communication, social participation and making remain unfinished. Scripted integration commands do not satisfy the one-person experience-to-choice milestone. Each person's soul tree remains private. **Normal people runs remain blocked; the whole autonomy rebuild is not ready for review.**

The historical master and the named stable-copy source baseline match their saved hashes. No new research file or software was downloaded in this stage.
