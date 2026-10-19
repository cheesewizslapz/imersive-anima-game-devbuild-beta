# Chosen ground movement connected to individual control

October 16, 2026. Whole autonomy rebuild: **not ready**. This is conditional physical integration, not a complete gait, travel or human-thinking model.

The new `ground_motion.py` connects an individual's chosen forward movement or turn to their physical pose and elapsed action clock. `individual_control.py` accepts those intents without choosing a destination, bearing, route, travel distance or alternative activity. Heading is actual body orientation supplied at attachment; the mind is not given compass knowledge, true world coordinates or a route map.

Movement changes position only as the selected action is performed. A pause, actual sleep or abandonment preserves the distance already covered. Waking does not restart walking. Subsequent movement begins from the actual partial position. A turn takes its own supplied elapsed rate; it does not teleport the body or pick a direction. Carried inventory stays with its carrier without creating or handing over goods. Collection still requires presence in its source cell.

Sight queries use that partial physical position, including before a resource-cell boundary is crossed. They deliver no automatic observations. Movement outcome coordinates remain in the audit; controller feedback says only that its own selected action finished, not what was seen, found, learned or successfully achieved.

## Physical domain and evidence boundary

No motor profile is assigned by default. Each supplied profile explicitly contains horizontal speed, turning rate, load and path-grade applicability, provenance and a scope description. Integration examples use **synthetic profiles**. A citation label alone is not evidence that such a rate transfers to a particular person or landscape. The load/grade domain bounds are limits of a supplied model's validity, not universal limits on what a human can attempt.

The backend checks all crossed represented cell intervals and the path grade on the bilinear surface. It does not find a better route or tell the person what lies ahead. Encountering water, ice, unrepresented ground, or conditions outside that profile's domain halts the diagnostic as a **missing physical model**. It does not secretly substitute a detour, record a remotely perceived obstacle, or teach an impassable-world belief. Real attempts in those conditions still require their own processes.

Speed here is a conditional horizontal kinematic input, not a walking preference or a work allowance. No metabolism, recovery, fatigue, injury, slips, body width, footwear, vegetation obstruction, snow, wading, swimming or climbing model has been supplied by this connection. The existing cell-level collection abstraction also remains a limitation. This path must not be advertised as unrestricted physical travel.

The earlier primary load-carriage formula is recorded in [section 15](15-MIND-AND-LOCOMOTION-EVIDENCE.md). It predicts gross energy expenditure under limited conditions, not the speed or route someone chooses. It has **not** been used to set a universal gait, force a rest schedule, or charge energy on top of an already counted baseline.

## Checks and remaining connection

Focused integration checks cover partial travel, interruption, actual arrival before collection, turning time, sleep interruption, separate individuals, carried-material conservation, actual generated land, private controller input, sight origin, checkpoint/partition consistency, and missing-domain failures without replanning or new knowledge. The first run exposed a test using an absolute target earlier than the generated world's initial day; the fixture target was corrected to the session's current time plus the interval. The failed XML is preserved.

**75 focused checks passed. The full suite passed 289 tests, 1 skipped, 2 existing warnings in 194.37 seconds.** Results and the exact tested source are recorded under `../out/autonomy-audit-2026-10-16/ground-motion/`. The real-land example preserves material accounting, matches checkpoint continuation, does not reconsider a remote individual, and delivers no new observations. Protected source hashes match. A fixture choosing commands is not a production human mind. Full physical sensing, learned motor control, private memory, deliberation, bodily consequences, social contact and making still need their own connected models before a normal autonomous population can run.
