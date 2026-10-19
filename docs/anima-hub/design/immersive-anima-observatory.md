# Immersive Anima Observatory (the live picture page)

Written Oct 11, 2026. Status: built and published (version 5), private to Tyler.

## What it is
A web page that shows everything going on across the Immersive Anima project: which sessions and helpers are working, what each project part has done and what is next, decisions, open questions, conflicts between docs, ideas, a timeline, the tool stack, a glossary and the doc list. Light, colourful look; laptop first. The hive view has a 3D mode (a tower per project part, Claude in the middle, helper dots flying out to the part they work on) and a flat fallback.

## Where it lives
- Page: https://claude.ai/artifact/3C4aR4ut73Mp7fq6JPVgXt (same artifact as claude.ai/code/artifact/11bda9a3-92e3-4582-8af4-4b176a1a281b). Private; sign in to claude.ai to open it.
- Desktop launcher (on Tyler's PC, in C:\LocalStudio): `Open Observatory.cmd` opens it in its own app window (Chrome, or Edge). `Add Observatory to Desktop.cmd` (run once) puts an icon on the Desktop using `observatory.ico`. Written Oct 11, not yet run by Tyler.
- Working copy of the page code: kept in the session's scratch folder only; the published artifact is the source of truth.

## How it is fed (two kinds of data, kept in the page's own database)
1. **Project picture** (collection `project`): vision, workstreams (27 now), decisions (110), questions, conflicts, ideas, timeline, stack, glossary, numbers, docs list (74) and `meta`. Built Oct 11 from all 74 Anima-hub docs by seven reader helpers. Progress percentages are estimates from the docs, and the page says so. Page shows a "project picture checked" chip from `meta.checkedAt`.
2. **Live work** (collections `agents` and `events`): written by sessions and helpers as they work. The page only shows what is written there; it cannot see a session that does not log. Orange glow, flying dots and "working now" appear only for helpers logged as working in the last 2 hours (older ones show as "may have ended").

## Rule for sessions to log (copy card on the page, "Make every session show up here")
Pick a session name; add an `agents` row when a session or helper starts (unique id, name, session, role, task, status working, startedAt, workstream); add `events` rows as work happens; update the `agents` row when it finishes; catch up work already done; never write keys, passwords or private data; never reuse an id. Not yet tested from another session (first test is still to do).

## Decisions made for this page
- Light base, strong semantic colours (orange working, green done, red stopped, blue structure, teal research, yellow decisions); no pink, purple, pastel or rainbow.
- 3D uses three.js r128 from cdnjs inside the page. Blender and Godot are not used for it, so it cannot disturb the other chats working in them.
- Vision text updated Oct 11 to match the Oct 11 game design (garage is the player hub, each skill gets a world through a portal, server on hold). The earlier wording is stored in the vision record.

## Still open
- Keeping the project picture current without a manual re-read: proposal is a scheduled task that checks the project doc list, reads only new or changed docs and updates the page. Needs Tyler's yes (runs in the cloud, uses some usage each run).
- Test that a second session can log to the page.
- Spot-check some fields from the decision-log reader (dates, percentages written partly from memory).
- Garage bay size: P0 prompt says about 12 x 16 m, earlier picture said 20 x 24 m.
- Old Catalogue page links on the Observatory and Our Words pages still need fixing (Catalogue page was replaced by the Studio Library).
- Standalone desktop app is a later option; the app-window shortcut covers it for now.
