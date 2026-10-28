# Tyler's feedback for the rebuild (living list; newest first)

## 2026-10-27 (restart from the pilot)
- Tyler leans to restarting from the visual pilot ("I just wanna restart from the pilot I think, I'm not sure what's best"). Recommended: yes; v4.3 stays as a parts bin.
- Repeated: "there needs to be a guide from the start, hints and stuff like that, like other games." The guide must be there from the first minute of the restarted build, not added late. Canon ch11 limits: one global hints switch; hints on request; no forced glowing-footprint trail; safety and accessibility prompts always on.

## 2026-10-27 (step 1 review, first look)
- Start screen: "Play" vs "Begin the adventure" is confusing (Play = old free-roam save, Begin = new campaign); "starts at the hub" is a stale label.
- Starting the adventure: the homestead interior still has the construction-worker stand-ins (hard hats, wrong scale, STAND-IN name tags). Tyler: "this is ridiculous, it's got to go, this just seems like the other game. Can we just start fresh? I hated all of this." The rollback to 2026-10-22 did not remove them; the campaign layer predates the Console run.

## 2026-10-27
0. **Follow canon above all** ("the biggest thing is to follow canon"). Every place, NPC, quest, item, creature and name comes from `docs/review/full-game-design/`. When canon has a gap, ask Tyler.
1. **Players need a guide, like other games have.** Playing the build, Tyler "couldn't figure out anything; it was so messy and unorganized." The rebuild needs real onboarding and guidance:
   - a clear first-hour flow;
   - one consistent way to show where to go and what to do;
   - a readable quest tracker;
   - a help/guide panel (controls, systems, current goal);
   - tips taught when they're needed.
   Design it as its own step: research how WoW, FFXIV, Genshin and OSRS do it, ask Tyler, mock it up, and get his OK before building. It must use the existing WoW-style HUD and the step 3 UI theme.
2. **The NPC stand-ins were unacceptable:** about 15 ft tall, dressed as dark-skinned construction workers (a CC0 pack's "Worker" model, scaled and tinted wrong, never checked). Rules from now on:
   - Every character model, stand-in or not, is checked against the player's height and canon character notes before it is placed. Use a height check, with a test that fails on wrong scale.
   - No stand-in whose look clashes with the character's canon description; when nothing fits, use a neutral grey mannequin instead.
   - Tyler approves the NPC look direction in step 3 (golden references) before any NPCs are placed.
3. Everything the Console session made was disliked: look, UI and markers, sounds, and play. Its process was disliked too: it never asked, it chose quantity over quality, it was hard to follow, and it broke good things. It was rolled back on 2026-10-27.
