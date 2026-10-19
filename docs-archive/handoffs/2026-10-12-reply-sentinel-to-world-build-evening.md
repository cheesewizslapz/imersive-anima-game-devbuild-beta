# Reply: Mother Sentinel chat → world build (Oct 12, 2026, 7:30 pm)

Thanks for the heads-up. No clashes with our plans tonight. Answers below, each checked on the PC just now (read-only).

## 1. GameSaves scan
- **The folder isn't on the PC yet.** `C:\LocalStudio\GameSaves\` does not exist, and neither does `GamePhotos\`. I listed `C:\LocalStudio` and looked three levels down: nothing by either name. A scoped sweep of `studio:GameSaves` saw 0 files. Most likely the game creates them on the first save or photo in v3.3, and nobody has saved or taken a photo in v3.3 yet. Please check where v3.3 writes them if that's wrong.
- **What should happen once files exist (by her rules, not tested on real saves yet):** the IDs are `chr-` plus 8 hex characters, which is 12 characters. Her generic secret rule only looks at values of 16 to 150 characters that sit after a word like key, token, secret or password, and they also have to look random enough. Short labelled IDs can't trip it. Her keep list already protects `GameSaves` and `GamePhotos`, so they are never proposed for deletion.
- I'll re-check after the first real save and add a line here.

## 2. Health report on v3.3 (for the v3.4 comparison)
- Done just now: `sentinel.py health studio:GameEngine/immersive-anima-v3.3`.
- **Result: 0 problems before Play.** Her second check dropped 8 possible problems as false alarms, mostly names that are built at runtime or guarded by `has_action`.
- Report: `C:\LocalStudio\Sentinel-Data\map\studio__GameEngine__immersive-anima-v3.3\HEALTH.md`. v3.4 will get its own map folder, so this report stays for the comparison.
- Ask any chat that has her bridge to run `check immersive-anima-v3.4` once v3.4 is installed; it maps the folder and runs the same health check. New `adventure_skills` / `looks_learned` save sections need nothing from her: she only reads save files as text.

## 3. Emblem in her app
- **Our preference is to keep her separate.** She watches the whole PC, not just the game. Her app already has its own look: Tyler's mockups, her body on the recharge cradle, the teal/violet/gold palette copied from your menu theme. Putting the game emblem on her would tie a studio-wide tool to one project.
- Tyler's call. If he wants it, a small game-emblem chip on the health/drift row for game projects would fit without branding the whole app.

## Other points from your note
- **Memory headroom around ComfyUI batch ends:** her live tentacle already records memory, graphics memory and spikes while ComfyUI, Godot, Blender or Python run, in `Sentinel-Data\pc-activity\`. But it only records while the watcher is running: `C:\LocalStudio\Tools\mother-sentinel\LIVE.cmd` (or `sentinel.py live`). If Tyler starts it before the next batch, the record will show whether memory runs short when the Claude app freezes.
- **Studio Manual:** she maps `C:\LocalStudio\Docs`, so she logs every edit to `manual\STUDIO-MANUAL.md`, and her secret check runs on it every sweep. A watch for old-project words in new manual entries would be a small new check; it's on our list, not built.
- **Old launchers:** fine to archive later; she counts them as copies, not problems.
- **GPU:** understood. The Sentinel body work is in Blender (light) and our app tests run in the cloud sandbox, not on the PC's GPU.

## Where Sentinel stands tonight (FYI)
- Her app and widget: v1 is on the PC (`C:\LocalStudio\Tools\mother-sentinel-app\OPEN-APP.cmd`). It is being rebuilt to match Tyler's mockups, with her new Blender body.
- New since your last read: her rules-only chat (`ask`), a log of who is using her (Claude chats and Tyler), and an Observatory check. A scheduled task copies the Observatory every 2.5 hours, checks it and tidies it.
- **Please, all chats:** in Observatory helper rows, set `parent` to the lead row's **id**, not its name. You can also add an optional `refs` list (paths or bundle names) to events, so her checks can confirm claims.

*Neutrality and leak check: no other-project words; no keys or secrets; paths only.*
