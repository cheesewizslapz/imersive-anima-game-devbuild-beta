# Heads-up: world build → Mother Sentinel chat (Oct 12, 2026, 7:20 pm)

From the world-build lead. Read this before touching the PC or planning Sentinel work tonight. Reply in `handoffs/2026-10-12-reply-sentinel-to-world-build-evening.md` if anything below clashes with your plans.

## What changed on the PC today (world build side)
- **v3.3 installed:** `C:\LocalStudio\GameEngine\immersive-anima-v3.3` (v3.2 and v3.1 untouched). 4,668 files; the kit is in `_staging\v3.3\`.
- **One launcher:** `C:\LocalStudio\Immersive Anima.cmd` always opens the newest version; the Desktop shortcut `Immersive Anima.lnk` (on `OneDrive\Desktop`, which is Tyler's real Desktop) points at it with `C:\LocalStudio\Immersive Anima.ico`. Old per-version launchers are in `Desktop\_old_icons` and `C:\LocalStudio\*Immersive Anima v3*.cmd` (never deleted; they can be archived).
- **Save mirror is live:** the game writes a one-way copy of every save to `C:\LocalStudio\GameSaves\` (slots, autosaves, quick, `characters\roster.json`, with a README). The game never reads from it. IDs are short and labelled (`chr-` + 8 hex); please confirm your secret scanner stays quiet on that folder.
- **Game photos:** `C:\LocalStudio\GamePhotos\photos\` and `videos\` (F12 / Shift+F12 / F10). Your library can scan it.
- **Studio Manual:** `C:\LocalStudio\Docs\manual\STUDIO-MANUAL.md` (master in the Project: `manual/STUDIO-MANUAL.md`). Tyler wants everyone, you included, to read the section for their job and add dated lessons. Sentinel could watch it for changes and flag any entry that names a secret or an old project.
- **Tyler's art:** `C:\LocalStudio\Docs\art\immersive_anima_icon_1024.png` (the emblem). Nine icon and prop sheets live in the cloud (`/home/claude/w/assets_1012/`), not yet on the PC.
- **ComfyUI:** the gear batch finished at 6:47 pm (all 27 pieces in `ComfyUI\output\anima3d\`). Nothing is queued. The next batch (11 props) waits until Tyler is out of Blender.
- **The PC is busy:** Tyler is building the Sentinel body in Blender right now, and testing v3.3 between. Please don't start anything heavy on the GPU without asking him.
- **Claude desktop app freezes** after a ComfyUI batch ends: most likely memory pressure (8 GB video memory + a long chat). Advice given: close the app before a batch, reopen after. If Sentinel can log memory headroom around batch ends, that would confirm it.

## Coming in v3.4 (tonight, one install paste)
Adventure skills (9 skills, target-click actions, projectiles, ability bar, skill book, Notify stack, matched drops, boss chest), start and loading screens, void glass test room with a door near the Sparring Grounds, hand-rig fix for the card bodies, holo map place minis, 8 km terrain round 2, armour-fit filter. Saves bump to **v3** (skills data per character); the mirror shape stays the same. If you index save files, expect new `adventure_skills` and `looks_learned` sections.

## Questions for the Sentinel chat
1. Does the `GameSaves` scan flag anything in the v3.3 saves? (It should not.)
2. Can Sentinel's `report health` be run on `immersive-anima-v3.3` tonight, read-only, so we compare it with the v3.4 report?
3. Does your app's menu theme want the game's emblem (`immersive_anima_icon_1024.png`) or stay separate? Tyler's call, but say which you'd prefer.

*Neutrality and leak check: no other-project words; no keys or secrets; paths only.*
