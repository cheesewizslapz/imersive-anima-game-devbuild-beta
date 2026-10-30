# CMU 79-1 check — Codex, 2026-10-29

## Goal
Download only the two approved CMU files, check terms and rate, convert, measure chop motion, and give Claude a usable handoff.

## What was made
`docs/research/2026-10-29-cmu-79-1-check.md`, licence row, research index row, status line, temporary FK analysis script, and local BVH. Git left to Claude.

## Wins
Official ASF and AMC validated as text, 7,257 and 469,052 bytes; converter completed with 586 frames. FK measured two prominent downstrokes and hand separation.

## Fails
Converter's 120 fps header conflicts with CMU's 60 fps listing; resulting BVH timing is not safe to use as-is. Searched candidate seam has 0.473 m combined hand-position error; not clean. No independent AMC rate metadata or visual impact proof.

## What went right (process)
Checked official listing, file headers, terms and script before interpreting timings; retained uncertainty about rate and unrecorded prop.

## What went wrong (process)
Official CMU web reader timed out intermittently, although official file download succeeded. Initial research-index write failed; corrected and checked the row.

## Tools and tricks
Plain Python converter; temporary Python FK using its ASF conventions, NumPy and SciPy smoothing; official CMU subject listing and terms.

## Lessons
A capture listing and hard-coded converter rate can conflict; verify input timing and distinguish listing from file-embedded metadata. No general playbook change needed.

## Numbers
Measured: 586 frames, two prominent strokes, hand separation 0.068–0.185 m and 0.106–0.201 m during strokes; listed 60 fps yields 9.750 s first-to-last span. Other measurements and assumptions are in the report.

## Untested / open
AMC sample rate is inferred from official listing, not encoded in header; fix BVH header before use. No Godot import, animation, prop, grip, target, actual contact or clean loop validated. Rate, timing and trajectory need visual confirmation.

Research index rows used: two-handed chop step 2, CMU chop routes, gathering animation methods and weapon/skill/tool handling data. Read the step 2 and chop routes reports and relevant task-map/index rows; added CMU check row. This task did not build a game animation.

## Honest rating
7/10 for the requested check: source files, conversion and numerical evidence complete; seamless loop, visual suitability and independently verified AMC rate remain open.
