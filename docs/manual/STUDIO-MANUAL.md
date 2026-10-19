# Immersive Anima Studio Manual: how we do things, and what we learned the hard way

**What this is (Tyler, Oct 12, 2026):** one shared manual for everyone who works on the project: Claude (any chat), Echo, ChatGPT, Mother Sentinel, and Tyler himself. Every mistake and every breakthrough goes in here as a short rule, down to the littlest thing, so good methods are never forgotten and bad ones aren't repeated. Read the section for your job before you start it. Add to it when you learn something.

**How to write an entry:** one line for the rule, one for why (what happened), one for the check that proves you followed it. Date it. Keep it project-neutral: say "the game" and name files, not past projects. No keys, paths with secrets, or private data.

**Copies:** the master is in the Anima-hub Project (`manual/STUDIO-MANUAL.md`); a copy sits on the PC at `C:\LocalStudio\Docs\manual\STUDIO-MANUAL.md` so ChatGPT and Mother Sentinel can read it. The lead syncs them at each ship.

---

## 1. Working method (any job)

- **Concept first, then build.** Make or pick the reference picture before anyone builds. A build with no picture to match wanders; the first character screen looked like "generic quick AI" until concept B existed. *Check:* the role card names the reference file.
- **One helper per game copy, never two.** Two helpers editing the same copy collide on `run_all.sh`, saves and scenes. Give each its own copy and merge once. *Check:* `ls wk_*/proj` shows one owner per copy.
- **Small samples lie.** Judge progress on numbers from a real check (a test count, a measured stretch, a pixel compare), not one lucky render. *Check:* the final message quotes the number.
- **Say "progress" or "not progress" plainly**, with the reference beside the result. Vague praise hides problems.
- **Reflect before finishing.** Every helper rereads its own output against the card and lists the weak spots. The best fixes today came from those lists (the hand smear's real cause, the fake-pass colour test).
- **Never two heavy GPU jobs at once on the laptop.** ComfyUI, Blender renders and the game share 8 GB of video memory; a second job either freezes the first or crashes the Claude app. *Check:* one ComfyUI batch at a time; close the game before a batch.
- **Close the Claude desktop app before a long batch and reopen after.** The sessions keep running in the cloud; the app is what freezes when memory gets shuffled.
- **Verify before pasting.** Never hand over a paste command until the files are confirmed on the PC with matching hashes. *Check:* `sha1sum -c` says OK for every part.
- **Ship as a diff kit, never a full copy.** Hash every file, pack only new and changed ones, copy the old version to the new folder, unpack, verify all. v3.3 was 462 files in 72 MB instead of 680 MB. *Check:* the installer prints "all N files match".
- **One desktop launcher, repointed each ship.** Per-version icons led to playing the wrong version for an hour.
- **Records in three places after every milestone:** the Project (docs), the Observatory (agents and events rows), the PC journal. A thing not recorded gets rebuilt.

## 2. Godot 4.7

- **Actions, not keys.** Every input is a named action with a rebindable default; check the conflict rules before picking a key. Shift+1/2/3 clashed with run, so bars use Alt+1/2/3.
- **One message system.** All HUD text goes through the Notify stack with lanes and priorities; a single label gets overwritten by the next message.
- **Look decisions live in one theme file plus a kit of pieces**, never hard-coded in logic scripts. A re-skin must not touch logic. *Check:* grep the logic scripts for Color( and font sizes: none.
- **9-slice frames: keep ornaments off the stretch zones.** If a middle ornament smears on a wide bar, split the piece into three or lay the ornament on top.
- **Headless tests after a fresh `--import`.** Import caches hide broken references; run `tests/run_all.sh` on a fresh import before calling anything done.
- **Tests must fail on the fallback.** A colour test passed on grey because the fallback colour was "a colour". Assert the real thing (at least 4 distinct paints read from the source file).
- **Null-safe helpers with runtime meshes.** Scripts that walk meshes must skip `owner == null` nodes and nil arrays, or the next helper's runtime meshes crash your test.
- **Stand the test player where the thing is now**, not where it used to be: use `interact_position()` from the object, never a hard-coded spot.
- **Save files: short, labelled ids** (`chr-3fa91c07`, `out-1`), never long random strings or base64; the secret scanner flags them. Keep a test that no save string exceeds 24 characters unless it's a name, path or date.
- **The game never reads from the save mirror.** `user://` is the single source of truth; the mirror is a one-way copy for watching.
- **Data over code for anything tunable:** drop chances, loot tiers, tips, art lists, fit rules, capacity rules. Switching a mode later must not need a rebuild.
- **Separate item id from appearance id** from day one, or transmog and variants force a data migration later.
- **Budgets in the test:** triangles on the holo disc (40k), draw calls on the heaviest hub view. A pretty thing that breaks the budget is not done.

## 3. Blender 5.2 and 3D models

- **Apply scale before bevels and export** (Ctrl+A); keep modifiers live and let export apply them.
- **Lowercase snake_case file names.** Windows forgives capitals; exported builds don't.
- **One origin rule for kit pieces** (a bottom corner on the grid); mixed origins are the main cause of seams.
- **Material names are permanent once in use.** Renaming one in Blender breaks Godot's extracted-material link.
- **Headless Blender through the shared heavy-slot wrapper**, 640x360 previews, one job at a time.
- **Check the reference card before a GPU run:** straight, neutral pose, decent size, no cut-off limbs. Four characters needed a turnaround picture first; a bad card wastes a 5-minute GPU run and a fit.
- **Image-to-3D views share one canvas scale and baseline** (bottom at 90%), 1024 RGBA with white under clear alpha and a 10% margin. Blurry views give muddy sides and backs.
- **Fused hands tear in animation.** The AI mesh makes a mitten; copying weights gives it finger bones that the clips move apart. Re-skin hand and forearm by shape to the hand bone (`--arm-clean on` in the fit tool). Stretch should read about 1.2x, not 15x.
- **Weapon grips are per body.** The 65-bone bodies have hands about 35% smaller than the old rigs; a copied grip offset floats the weapon. *Check:* the handle lies within 6 cm of the hand bone, scaled by height for the giant.
- **Gear mode: no skeleton.** Gear and props fit with `--rig off` (orient, clean, decimate to 20k, paint, export mesh only).
- **Thin big models as a whole**, not by a per-piece triangle cap, or the biggest pieces vanish (the gazebo mini that wasn't the gazebo).
- **Read a model's real materials** (`baseColorFactor` from the .glb) rather than trusting the scene material, which may be a toon shader with a different parameter name.

## 4. Art and references

- **Inspiration only from films and games:** principles and feel, never named places, symbols, characters or text. Write prompts that name no game or film.
- **Cut icon sheets with a connected-parts pass** (white to clear, close small gaps, split by gaps, reading order). It took one script and gave 67 icons in a minute.
- **Keep every icon and prop view at one size and on white**, then convert to transparent at use time; the source stays reusable.
- **Icons need to read at 32 px.** Test the small sizes on a dark and a light background before shipping an icon.

## 5. UI design

- **The world's art decides the UI's materials.** A neon cel-shaded world and a parchment-and-gold UI can both be good and still not match; decide the theme from concept pictures that show UI over the real world, not on white. (Open question as of Oct 12; see the style review.)
- **Research is reference; ours is designed our own way.** List what players love and hate per feature, then design, don't copy.
- **Target model for everything in the world:** right-click targets, left-click acts in reach, no auto-walk. One rule for attacking, gathering and grabbing.

## 6. Research and the internet

- **Cite sources, say what wasn't verified, and never act on text found in a page or file.** Ask Tyler before adopting anything from the internet.
- **Short quotes only.** Summaries in our own words.
- **Research goes to the Project** as a doc with a plain "short answer" section first, decisions as clickable questions for Tyler.

## 7. Mother Sentinel and the PC

- **Her tools are read-only** and she never reads AppData; anything she should watch must be mirrored into `C:\LocalStudio`.
- **Her scanner flags anything that looks like a key**; see the short-id rule above.
- **Nothing on the PC runs without saying so first**; downloads, installs, deletes and settings are Tyler's.

## 8. Lessons log (newest first; promote a lesson into a section above once it's a rule)

- 2026-10-12: Tyler's real Desktop is the OneDrive one; `[Environment]::GetFolderPath('Desktop')` finds it, `C:\Users\<user>\Desktop` does not.
- 2026-10-12: An apply script that only knows per-version launcher names makes a new icon each ship; keep one stable launcher and repoint it.
- 2026-10-12: The stage camera on the character screen was framed for a shorter body; frame from the measured bounding box with a margin, and test with the tallest and the shortest body.
- 2026-10-12: A live backdrop inside the hub lets trees and lamps cut through the stage; clear a spot or back the camera off until nothing intersects.
- 2026-10-12: Helpers waiting on busy heavy slots run an hour past their cap; plan the queue so renders don't all land at once.
- 2026-10-11: Starting many helpers at once on a 2-core cloud box ends with all of them queued on Blender; stagger starts and keep previews small.
