# Immersive Anima: hub page

**Open this first.** One short map of the whole project: what it is, and where everything lives. Started Oct 11, 2026. Every doc below has **one job**; when something changes, it goes in the doc that owns it, never a new file with a new name.

**Immersive Anima** is a game that grows as a living map of everything Tyler learns and builds: a player hub (the garage) on its own planet, a world for each skill reached by portal, growing a little every day toward an infinite open world. Full picture: the game design doc.

## 1. The main docs (one owner each)

| Doc | Owns | On the PC (`C:\LocalStudio\Docs\`) | In the Project |
|---|---|---|---|
| **Hub page** (this) | The map | `immersive-anima-hub.md` | `design/immersive-anima-hub.md` |
| **Game design** | What the game is, its rules, decisions, open questions | `immersive-anima-game-design.md` | `design/immersive-anima-game-design.md` |
| **Studio plan** | How things get built: make loop, kits plus the piece factory, the game plan steps, the catalogue intake | `immersive-anima-studio-plan.md` | `ideas/2026-10-11-immersive-anima-studio-plan.md` |
| **Next list** | What's next, in order | (Project only) | `handoffs/2026-10-10-next-list.md` |
| **Status ledger** | What happened when (history) | (Project only) | `claude/status-ledger.md` |
| **Shared journal** | Everyone's build notes (Tyler, Claude, Codex, later Echo) | `%USERPROFILE%\Documents\Codex\2026-10-10\immersive-anima-avatar\outputs\Project_Journal.md` | (PC only) |

Copies on the PC and in the Project use the same names. If they ever differ, the newer date wins and the other is updated the same day.

## 2. Live pages and apps

| Page | What it's for |
|---|---|
| **Studio Library** (app on the PC: desktop icon "Studio Library", or `C:\LocalStudio\Catalogue\Start-Library.cmd`) | **The one merged catalogue.** Every free part, surface, sky, sound, reference and garage file in one searchable list (about 15,500 cards, Oct 11). How to use it: `C:\LocalStudio\Catalogue\README.md` |
| **Observatory** https://claude.ai/artifact/3C4aR4ut73Mp7fq6JPVgXt | The whole project at a glance, plus every helper Claude runs |
| **Our Words** https://claude.ai/artifact/3HpwuD2P6N13DatxRTM6xL | The agreed word for each thing |
| ~~Garage Catalogue~~ | **Deleted Oct 11** (Tyler). All 404 records were checked present in the Studio Library first (382 with pictures, 22 web links), with their tags. |

## 3. Folders on the PC (`C:\LocalStudio`)

| Folder | What's in it |
|---|---|
| `Docs\` | The main docs above; `handoffs\` (handoffs between chats); `workflows\` (Codex's drafts, superseded by the studio plan) |
| `Catalogue\` | The Studio Library app: `README.md` (how to use, how new things get in), `scan.py`, its data and previews in `data\` |
| `GameEngine\immersive-anima` | **The game** (Godot 4.7, open it and press F5): the hub garage, its jungle and clearing, creatures and NPCs, the planet views, region 2's terrain. First full draft built Oct 11 for Tyler's look check; write-up in `Docs\handoffs\2026-10-11-overnight-hub-build-handoff.md` |
| `GameEngine\anima-garage` | The garage build in Godot (Garage P0: a test bed and parts source, not the design) |
| `3DWorkspace\` | `avatar-v1` (avatar checkpoints), `piece-factory` (recipe → 3D piece) |
| `Assets\` | Free parts in `third_party\<creator>`, with `ASSET_RULES.md` and `ASSET_LICENSES.csv`; download tools in `_tools\` |
| `Audio\` | Sound library (Sonniss: no AI training) |
| `ArtReferences\` | Concept art, reference PDFs, catalogue picture sets |
| `ComfyUI_windows_portable_nvidia\` | The image tool (FLUX; its pictures are non-commercial) |
| `Tools\` | Checked add-ons for Blender and Godot, with `TOOLS.md` (version, source, hash, licence, test, install steps) |
| `VideoProduction\`, `Fonts\`, `Installers\` | As named |
| `_to_delete\` | Old copies waiting for Tyler to empty |

Map of the folder: `C:\LocalStudio\README.txt`.

## 4. Work going on elsewhere

| Where | What |
|---|---|
| **Asset chat** (Claude) | **Done Oct 11:** free kits downloaded and scanned (Kenney, Quaternius, KayKit, Poly Haven, ambientCG; about 66 GB) and the Studio Library built. Left for Tyler: let the Library's preview maker finish the last ~2,000 model previews |
| **Codex** | Built the avatar start and Creative Atlas. Its files: `%USERPROFILE%\Documents\Codex\` (latest: `2026-10-10\immersive-anima-avatar\outputs`). Creative Atlas is retired as a catalogue: all 426 of its records are in the Studio Library |
| **Server side** (Anima's brain and backups) | Paused since Oct 9. Records: status ledger, `handoffs/2026-10-09-attention-list.md` |

## 5. Older docs: what they are now

They stay as history and detail. **The game design doc wins** where they disagree.

| Doc | Now |
|---|---|
| Master Design v2 (rev 680) | Anima's brain and server design. Not the game. |
| `2026-10-08-system-leveling-foundation.md` (and its copy in `ideas/`) | The System's full rules. Still holds, except the System living inside the garage. Two copies to merge. |
| `ideas/2026-10-07-immersive-anima.md`, `ideas/2026-10-07-studio-garage.md`, `ideas/2026-10-08-garage-build-plan.md` and the garage research docs | Earlier garage and world ideas. History; the hub replaced the garage-holds-everything plan. |
| Codex workflow drafts (`Docs\workflows\`) | Folded into the studio plan. One line in them is outdated (Godot and 3D are approved). |
| `ideas/2026-10-07-reference-catalogue-plan.md` | The base the merged catalogue built on. Replaced by the Studio Library. |
| Garage Catalogue page (deleted Oct 11) and Creative Atlas | Both live on inside the Studio Library. Garage Catalogue tags are kept on each card under "Old garage labels". |
| Decision log | Stops around Oct 8; tonight's decisions are in the game design doc. |

## 6. House rules for files

1. One doc owns each thing. Change it there.
2. No new file for a change; only for a genuinely new thing, and it gets a line on this page.
3. Old or replaced files move to `_archive` or `_to_delete`; nothing is deleted without Tyler.
4. Names: lowercase with dashes, dated when they're a snapshot (`2026-10-11-...`).
5. Claude says which doc a decision lands in, and flags two docs that disagree instead of leaving them.

*Neutrality and leak check: no other-project words; no keys, addresses or secrets.*
