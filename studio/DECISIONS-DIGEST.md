# Decisions digest Ã¢â‚¬â€ read before EVERY step (Tyler, 2026-10-29)
One page of what Tyler has decided, current as of 2026-10-29 evening. Source of truth is `studio/DECISION-LOG.md` (line numbers in brackets); canon is `docs/review/full-game-design/`. Update this page whenever a decision lands. If something here is unclear for the step you are on, **ask Tyler** (tap questions); never guess.

## How we work (rules Tyler set)
- **Offscreen Blender work (2026-10-31):** Tyler rejected the slow click-by-click head exercise. Use direct operations and rendered image review where supported; the desktop exercise does not resume by default. The saved study still fails anatomy, and faster observation is not creature acceptance. See `journal/2026-10-31-codex-offscreen-review.md`.
- **Fun first:** ~20 min of fun Warrior play, homestead to level 10, is the target; Tyler plays each chunk and gives 3 notes, fixed first. Board: studio/PROGRESS-BOARD.md. **Two tries, then switch route.** Review every build with studio/REVIEW-CHECKLIST.md. [2026-10-30]
- **Research broadly before every step** (how studios/games do it, real pages quoted, our RESEARCH-INDEX rows first). No trial and error; a failed attempt = stop, research, ask. [65, AGENTS rule 9, 2026-10-29 "research every step"]
- **Reflect and ask when unsure.** One small step, show Tyler (pictures where the subject is clearly visible), he approves. Keep his side to quick taps; don't re-ask settled things.
- Feel work (movement, jump, camera, animation): old vs new side by side, one change at a time; Tyler judges by playing. Four same-day attempts failed on 2026-10-29.
- Build council / small council (3 seats) reviews a build step before Tyler sees it. [42, 56]
- Records every task: journal, STATUS line, DECISION-LOG. Branch + PR; Tyler merges; sync with `Tools\Sync-To-GitHub.cmd`. A PR that is merged takes no later commits: new work = new branch.
- **Work together with Codex on everything** (Tyler, 2026-10-29), still under these rules, refs and decisions. [102]
- Ask before GPU-heavy runs when Tyler may be training. Godot only through `python -I tests/run_suite.py`.

## Look references (Tyler)
- **World target (2026-10-30):** docs/specs/rebuild/world-references/ (15 images + WORLD-LOOK.md): giant trees with timber homes, waterfalls, rivers, bridges, floating islands, warm-lit windows, banners, lanterns, lush glowing flora. Use for every world build.
- **Manly, heroic only:** Dragon Ball Z, Solo Leveling, Naruto/Boruto (adults), Jujutsu Kaisen, Reincarnated as a Slime, World of Warcraft, Diablo, Avatar (Pandora + Last Airbender), LOTR/Hobbit. **Never cute/feminine anime. Star Resonance is dropped; never open its folder.** [78]
- Target: 75% bold shapes + real light, 25% heroic anime appeal, alien ancient woodland; forest v02 is the detail bar; readable play wins. [TARGET.md, 43]
- House style "Heartwood Heroic" is a proposal until one in-engine style frame is approved. Solo Leveling leads hero faces. [79, 84]
- HUD: Layout A, Teral theme, near-black panels with warm edge, classic grade colours; tooltip = Diablo banner + WoW lines; item icon baseline = Neralith Longsword recipe. [39, 50, 56-62]

## Controls and feel (current)
- **Click to use things. E is ONLY for dialogue.** No E for gathering or world use. Hover ring + name; right-drag never clicks. [94, 98]
- Movement: the "1 PM" controller Tyler called "a lot better" (over-the-shoulder camera, W runs 4.2, Shift 6.8, sprint 9.0, speed-matched clips). The P0 switch [97] was rolled back (journal part 8). Double jump is in this version against canon ch13:19 Ã¢â‚¬â€ Tyler to decide (OPEN-QUESTIONS 71). Feet still slide ~1/3 (measured).
- Next priority after gathering: fast, clean fighting animations. [96]
- Combat timing: 1.5 s offensive GCD; heavy weapons slower and harder. [83]

## Gathering (current)
- Click tree/ore -> card (name, needs, yield) -> click Chop; 3 swings, a reward each; moving/combat/abilities cancel; tool picked automatically. [32, 98]
- **Woodcutting XP 15 per swing = 45 per tree.** Stopping a chop **loses progress** (ch60). Hints switch is F1. Frame keepsake = family token. [49]
- Two-handed gathering axe; first golden clip = two-handed chop with CMU 79-1 timing. [33, 35, 68]
- Chop (approved 2026-10-29): plain UAL TreeChopping clip, one-handed, code arcs off; player wears mannequin v5. Stump from the real tree is liked; cut face to go darker and easier to spot. Two-handed parked. [102-106]

## World and story
- Start area 150 x 150 m in zones; whole map reshaped over time (Tree + islands kept); first camp 1-1.5 km from the farm; World Tree faintly visible from start; islands visible from level 1. [47, 53]
- Farm animals: tame Ruvashi, Tharuun, Velluun (six legs, moss fleece). World facts: deep shade, long dusk, wet air, big pollinators. Instrument: hollow-wood chimes. [33, 34, 38]
- Starting peoples: Human, Elf, Dwarf, Fish-folk; Dragonite, Orc, Asgardian unlock account-wide on reaching their area. Names Dragonite/Asgardian stay. [95, 80]
- Level and story are separate tracks; story unlocks regions; story quests scale. Solo first, server-ready; PvP duels only at launch. [48, 51, 52]

## Characters and assets
- Mannequin v5 approved (Quaternius Superhero_Male base, 8 heads, 67 bones). Open: arm lumps, shoulder collapse in the chop, knee 0.754. Weights first; helper bones only after two failed measured passes, Tyler approves each bone. [69-76, 93]
- 4 body families, one shared animation set; female base ~1.68 m athletic warrior. Orange warrior: ask Tyler for his references first. [84, 67]
- Every asset follows PLAYBOOK section 17; outside assets logged in ASSET-LICENCES first; CMU mocap allowed (no resale of the data). [36, 35, 84]
- Performance budget: 60 fps at 1080p (12 ms GPU on the laptop 4060). [46, 83]
