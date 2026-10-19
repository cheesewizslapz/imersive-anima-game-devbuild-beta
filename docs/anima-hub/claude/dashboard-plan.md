# Plan: Agent dashboard and linked sessions (medium job)

Status: DRAFT, waiting for Tyler's yes. Nothing installed or built.

1. Goal: see every running Claude Code session in one place, and let sessions pass notes to each other. Worked if: (a) `claude agents` shows 2+ sessions with live status, (b) one of our own mods shows a usage meter and activity row above the prompt, (c) two sessions exchange one message.
2. Brick: a small reusable "session dashboard" pack (rows for activity, context fullness, usage). Works for any project, not tied to one.
3. Unlocks: spend meter for every project; parallel work with a visible control panel; later, cloud Projects threads that keep running with the PC off.
4. Smallest first version: Phase A only = built-in Agent View, no install. Phase B = ONE self-written mod (activity + usage). Left out: marketplace mods, agent teams, anything that rewrites prompts or blocks tools.
5. Must-not-change: permission deny rules, system/security settings, other projects' files. No third-party mods. Mods only watch and draw, never block.
6. Steps:
   - A1. In the PC terminal, run `claude agents` (needs Claude Code v2.1.139+). Check: it opens a table.
   - A2. Start two small background sessions (`claude --bg "task"`). Check: both appear with status; each works in its own worktree.
   - A3. Read the cross-session messaging doc, then test one message between two sessions.
   - B1. Confirm Claude Code is v2.1.287+ (mods need it).
   - B2. Have Claude write one mod in a throwaway session; run `claude plugin validate` and read what it hooks into before keeping it.
   - B3. Keep it only if Tyler approves. Backup the config folder first.
7. Touch points: Claude Code version; desktop app Code tab vs terminal (mods run there, not in regular chat or phone app); Anima's design notes (no change); token spend (more sessions = more tokens).
8. Visuals: every row/number comes from a real event (tool call, usage data). No decorative "live" lights.
9. Likely failures: mods don't load in his setup; version too old; too many sessions burn tokens fast; two sessions edit the same files; a mod throws an error and hides the rows.
10. Cost and effort: Phase A about 20-40 minutes, $0 extra beyond normal usage. Phase B about 1-2 hours, roughly $0-5 in tokens. Medium-low confidence (features are about a week old).
11. Kill signals: Agent View doesn't show the sessions we care about; mods don't run on his setup; usage spikes; validate output shows calls we don't understand.
12. Next action: Tyler says yes to Phase A, then I hand over the exact commands labelled PC window.

Not checked: whether cross-session messaging needs a setting turned on; whether mods run in cloud sessions; his current Claude Code version.
