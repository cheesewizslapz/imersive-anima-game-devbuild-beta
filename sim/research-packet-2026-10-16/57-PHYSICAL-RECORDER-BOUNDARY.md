# Movement records reject conflicts before anyone moves

October 17, 2026, America/Regina. **This closes the reproduced physical-movement archive collision. The whole autonomy rebuild remains unfinished; normal people runs remain blocked.**

An inconsistent restored `physical:` entry could previously reject after an actor's clock, pose and outcome list had already advanced, leaving the world clock behind. Sixteen original failing cases and eight passing controls were preserved against the earlier 139-source snapshot in `out/autonomy-audit-2026-10-17/motion-time-boundary/physical-recorder-review/`. Every original test/helper function remains unchanged in the installed regression file; added cases are not relabelled as original failures.

Before any actor moves, the session now previews the same canonical motion, cell, outcome and archive record that commit will use. It checks actors in actual commit order, assigning the existing global movement ordinal only to actors that actually make movement progress. Paused, idle and nonmovement actors consume no movement ordinal. A conflict on a later mover therefore leaves the entire session unchanged, including earlier movers. The local movement helper repeats its own pure check before pose, cell or outcome writes. Identical preexisting output is still idempotent.

**300 focused checks passed; the full working-copy suite passed 1267 tests, 1 optional performance skip, 2 existing warnings in 227.77 seconds.** The source was frozen before both final suites: 140 source files (138 Python and two HTML), four data files and one test configuration. Only `embodied_actions.py` changes; one regression file is added; 138 prior source files remain unchanged. The focused development run passed 86 checks. Snapshot archives, original-failure links, XML/console output, source hashes and a read-only checker are in `out/autonomy-audit-2026-10-17/physical-recorder-boundary/`.

The connected example verifies first/later-mover conflicts after checkpoint restore, unchanged whole-session bytes on rejection, exact archive replay, canonical poses and actual private completion messages across different checking intervals. A separate present-thermal-input to imperfect working reconstruction to selected episodic encoding and actual later recall example still survives checkpoint continuation. Those commands are diagnostic fixtures, not a production human chooser.

This is scoped output validation, not a general transaction or a Python sandbox. Diagnostic physical records can still reflect actual engine intervals; they are not automatically a person's perception or memory. Other physiological/cognitive recorder paths and private mutation contracts require their own checks. Finite timestamp and motor geometry limits remain. Old active-clock and attached-memory checkpoint migration is not supplied.

| State | Meaning |
| --- | --- |
| Working | Action and physical-movement record preflight, canonical movement/completion input and checkpoint continuation within the tested scope. |
| Staged only | Independent air/radiant spatial fields and an immutable performed-trajectory primitive; neither is installed or coupled to body heat by this repair. |
| Next physical connection | Actual performed movement must change exposure along its path, retaining the original thermal integration origin and energy accounting. |
| Missing in the mind | Applicable body/sensory calibration, separate comfort and affect, learned context, production private attention, motivation and deliberation. |

Current thermal bodies still exchange heat with a fixed externally maintained bath. Walking changes pose but does not yet change that exposure. A spatial field must not become a hidden map in a person's head, a warming instruction or a reward chosen by us. Wider body, nature, social interaction, making and long-history work remains unfinished. No outcome target, human task, work allowance, priority table or invention timetable is added here.

Named historical-master and stable-source hashes remain unchanged; these are two named checks, not a whole stable-tree census. Recovered originals and the agreed goal were not edited. Earlier records remain historical to their snapshots.
