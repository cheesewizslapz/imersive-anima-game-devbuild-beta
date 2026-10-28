# Living Human World Sim

The current, cleaned-up version of Tyler's Living World simulation (folder renamed and pruned Oct 27, 2026).

**Goal in one line:** a world built from real evidence, where people perceive, remember, learn and choose for themselves, and nothing steers the outcome. (Full wording: `MAIN-GOAL.md`.)

## Read these, in this order
1. `HISTORY.md` - the whole story: what we did, what we found, what broke, where it stands.
2. `REFERENCES.md` - map of every document kept here, plus the outside sources.
3. `MAIN-GOAL.md` - the agreed direction (Oct 16). It outranks every older plan.
4. `research-packet-2026-10-16/00-START-HERE.md` then `WORK-STATUS.md` - the detailed written record.

## Where things are
| Folder / file | What it is |
|---|---|
| `*.py` in this folder | The simulation code (kept flat on purpose: every file imports its neighbours by name). |
| `land/` | The generated-world code (terrain, water, climate, geology, ecology). |
| `tests/`, `land/tests/`, `pytest.ini` | The checks. Last full run on record: 1,791 passed, 1 optional skip, 0 failed (Oct 20). |
| `data/` | Offline food-record data used by `food_evidence.py`. |
| `designs/`, `research2/` | Design notes and research briefs. |
| `research-packet-2026-10-16/` | Numbered evidence sections 00-63, `WORK-STATUS.md`, `RESEARCH-IDEAS-FOR-LATER.md`. |
| `chat-and-docs/` | Chat summary, readable transcript, helper reports, recovered project docs. |
| `out/reference-run-seed21-30days/` | The one kept sample run: six people, 30 days. Open `viewer.html` in a browser. |
| `out/regions/` | A map picture. |

## To run it
See `README-run.md`. The sanctioned way to watch people is `run_mind_scene.py`. Normal "people" runs of the older sim are deliberately blocked until the rebuild is finished.

To re-check everything is healthy, from this folder in PowerShell: `python -m pytest` (needs numpy, scipy, scikit-image, numba, pytest).
