# Immersive Anima: where everything stands (Oct 12, 2026, about 12:15 am)

**Bottom line:** v3 of the game is on the PC and playable; about 60 assets from Tyler's reference sheets are cut out and queued for the picture-to-3D pipeline (tools built and tested); Mother Sentinel v1 is built and has run three times; the big planning sit-down is still owed. Read this page first, then open only the doc you need.

This is the categorized map Tyler asked for ("save, organize, categorize... lots has gone on in like 10 different chats"). Status words: **Done** = checked against the real thing; **Built** = exists, not fully checked; **Open** = waiting on Tyler.

## 1. The game (world-build chat)
| Item | Status | Where |
|---|---|---|
| v3 on the PC: Korvax and Gorran, combat (F/R/Ctrl/Q), Sparring Grounds, life across the 4 km, 4 worlds, map v2, god mode | Done (4,150 files checked; 13 suites, 349 checks) | `C:\LocalStudio\GameEngine\immersive-anima-v3`, launcher **Play Immersive Anima v3**; v1 and v2 kept as backups in a desktop folder |
| Roaming monsters around home (104 zones, up to 8 alive, 45–90 s respawn) | Done (v3.0.3 patch, tests pass) | `data/life/*.json` |
| Map places for the sparring ring, monster zones and camps | Done (v3.0.1) | `data/map/hub_places.json` |
| Build sources backup (every script, .blend, note, compare sheet: 3,593 files) | Done (29 parts checked) | `C:\LocalStudio\_staging\sources-2026-10-11` (unpack later into `GameEngine\immersive-anima-sources`) |
| Menus v1: pause, settings (~25), save/load (5 slots + quicksave + autosave), saved locations, keybinds, version label | Building (helper) | `research/2026-10-11-menus-settings-saves-keybinds.md` is the design; 10 defaults chosen by Claude, all data values |
| Planet view on the M map (zoom out to the globe, click a world) | Building (helper) | |
| Picker grid: ~40 characters selectable at the card station | Built (tests pass in its copy; merge pending) | |
| Hub name (not "Anima Hub") | **Open:** Tyler picks (10 ideas offered: Hearthrift, The Riftworks, The Seam, Wayhome, Tinker's Rift, Junction Zero, Driftyard, Kindle Clearing, Basecamp Null, The Crossing) | |
| Monsters, bosses, home dome, base defence | **Open:** plan doc being written for the sit-down; nothing goes in until approved | `$B/plan_monsters/PLAN.md` (cloud) |
| WoW-style combat feel | Researching (helper): mechanics + engineering plan | |
| Saved locations research (Tyler's reminder) | Folded into menus v1 (waypoints) | |

## 2. Characters and assets (this chat + Classes & races chat)
| Item | Status |
|---|---|
| Korvax and Gorran hand-built (19 and 17 card-compare rounds) | Done, in v3; close, not exact |
| Hunyuan3D-2mv shape model (4.93 GB) | Done: downloaded, fingerprint and file-type checked |
| Reference sheets: 22 sheets = 32 characters + 27 items (weapons, gear, gadgets, mounts) | Done: filed and cut out (68 + 108 views, matching scales, 2x sharpened) |
| Pipeline tools: judge (ranks shapes against the picture), paint-and-rig (projects the picture onto the shape, fits the shared skeleton), weapon-fit (orients at the grip, paints, record) | Done, each tested on a stand-in |
| Card-painted Korvax and Gorran (current shapes, card pixels) | Building (helper) |
| GPU batch (shape step on Tyler's card, ~2 min per asset) | **Open:** needs ComfyUI started on the PC ("comfy's up") |
| Rule: every asset is cosmetic-but-working, no names or stats until a final revision | Tyler, Oct 11 |
| Later cards: Aldric, Malrec, Kael, plus the rest of the 25 | In the sheets batch |
| Classes/species, base building, words-to-items, movement gear, Forge Panel mock-up | Researched, undecided (ONGOING doc `ideas/2026-10-11-characters-and-creation.md`) |

## 3. Game design (MMORPG chat)
Six research reports (MMO systems, crafting bones, always-something-to-do, footage-to-animation, town and trade world, talking weapons + roadmap) with a START HERE map: `research/2026-10-11-game-design-START-HERE.md`. **Open:** 5 big picks (camera, number of living items, voice, cast size, world runs while away).

## 4. Studio and tools
| Item | Status |
|---|---|
| Studio Library (~15,500 assets, hologram look) | Done (Asset library chat) |
| Observatory (dashboard of every chat and helper) | Done; rows and events logged by every session |
| Friend's studio blueprint (repo + 370-page PDF) | Done; **Open:** publish publicly or not |
| Mother Sentinel v1 (watcher) | Built and run 3 times read-only; **Open:** second folder, local Git yes/no, noisy version check, schedule stays OFF; one possible real key found in an old saved transcript (Tyler to check and rotate) |
| Image models lighter than FLUX, or training our own | Researched tonight (7 notes); report being written |
| Hunyuan settings and licence; rigging route | Researched tonight (`$B/research_hy`, `$B/research_rig`, cloud) |

## 5. Side research
Octopus edit-layer brief (waiting on "go" for Step 0); System leveling + Echo foundation v3.29 (3 small items open).

## 6. Anima hub server
On hold since Oct 9: Codex review gap on #21, P10 review, alarms and keys setup (`handoffs/2026-10-09-attention-list.md`).

## Open decisions, one list
1. Hub name. 2. Monster/boss/dome plan approval (after the plan doc). 3. Menus v1 defaults (10 questions in the menus report; Claude's defaults in use). 4. Game design's 5 picks. 5. Publish the friend blueprint? 6. Mother Sentinel: second folder, Git, schedule. 7. Octopus Step 0 go. 8. The possible live key in the saved transcript. 9. GPU batch timing.

## Rules that stood tonight
No junk in the game: plan, then test. Every asset cosmetic-but-working until the final revision. Nothing opens on the PC without saying so first. Helpers run as background sessions (chat messages can't cancel them), on Opus at max effort while the weekly usage resets Oct 12 at 5 pm.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets (the possible key is named by file only, never printed).*
