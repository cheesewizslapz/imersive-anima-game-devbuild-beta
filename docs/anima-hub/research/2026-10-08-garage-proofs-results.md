# Results: garage proofs (glass, day/night) · Oct 8, 2026, about 11:15 am

Written by Claude (studio chat) for Tyler. Plan: ideas/2026-10-08-garage-proofs-plan.md. Tyler's go by voice about 10:30 to 10:39 am ("go ahead and do that"; build now, look tonight). Delivered: **anima-garage-phase0b.zip** (35 files, 14 MB) plus two screenshots in chat. C$0 spent, nothing installed on Tyler's PC, no helpers.

## Bottom line
- **Glass (proof a): fixed and working in Godot.** Our own model confirmed the research: Godot imported the orb glass as opaque (transparency off, refraction off). With the recipe's new `material_kinds`, Godot now builds its own glass: 103 surfaces swapped, orbs and capsules see-through with refraction and a bright edge. Three tiers (full, cheap, off) on the G key.
- **Day/night bake swap (proof b): ready to test, not yet proven.** Godot has no script command for baking (it's an editor button), and my workspace has no graphics card, so Tyler bakes two sets on the laptop (about 2 minutes, steps in README_PHASE0B.txt), then presses N to watch the swap.
- **Speed (proposal 3): measuring tools in place.** FPS and frame time on screen; G (glass tier), F (night fog) and B (baked vs live, in the test corner) let Tyler compare.

## Done (how checked)
| Item | How checked |
|---|---|
| `material_kinds` in recipe (schema_version 2), written by build_garage.py | Rebuilt room (1,794 objects); recipe read back |
| material_kinds.gd: glass_clear, glass_tinted, glass_roof, holo_panel, wet_puddle; tiers full/cheap/off | Headless Godot: 103 swapped; orb = transparent + refraction (full), no refraction (cheap), original (off) |
| Garage scene: G and F keys, frame time, status line, night volumetric fog, start camera tilted up | Headless checks; software-rendered screenshots (Compatibility renderer) |
| Test corner (50 pieces) built from the garage parts, lightmap UVs generated at import | Headless: 50 of 50 meshes have UV2 and static GI |
| Bake rig switch (editor), two bake nodes with their own files (day.lmbake, night.lmbake), runtime swap on N, B baked vs live, honest panel ("NOT BAKED" until baked) | Headless: N swaps data and rig, B switches lights to live; screenshot day and night (live) |
| **Added ~midday: third lighting mode.** B now cycles 1 BAKED → 2 SPLIT (bake + live jar fire that flickers and capsule glow; accent lights set to bake mode Disabled so nothing is lit twice) → 3 FULL LIVE (no bake, all lights live, SDFGI on). HUD names the mode. README notes SDFGI's cost in a small corner can mislead. Expected winner: SPLIT | Headless, day and night: each mode sets accents (off/on/on), SDFGI (off/off/on), light bake modes (static/static/dynamic) and HUD name correctly; B×3 returns to mode 1; N and G still work; no script errors; repeated after a fresh unzip |
| Package | Fresh unzip, import from scratch, both scenes load (garage 103 glass, 12 lamps; corner 5 glass) |
| Word scan, leak scan | Clean: no other-project words, no addresses, keys or names |

## Not done / not checked
- **The bake swap itself.** Needs Tyler's two bakes. Assumed, not verified: the editor writes each bake to the preset file (day.lmbake, night.lmbake) without asking; README covers the case where a save box appears.
- **Anything on the laptop:** Forward+ look (reflections, fog, refraction quality), real FPS, bake time. My screenshots use Godot's lighter renderer on the CPU (FPS 1 there means nothing).
- Orb cores look paler in Godot than in the Blender renders (orange reads near white); hologram pit blows out white by day. Phase 1 lighting jobs.
- Proposals 4 to 16: not discussed or adopted.

## What went differently from the plan
- The handoff said nothing had been built; the Phase 0 mockup had been built at about 3:50 am, so the proofs were added to it as phase0b instead of a separate project.
- A software renderer (llvmpipe on a virtual screen) let me take Godot screenshots here, which the plan didn't expect.

## Follow-ups for Tyler (tonight)
1. Run the garage (F5): glass look, FPS day and night, G and F comparisons.
2. Bake the test corner twice, run it (F6), press N: does the light swap cleanly? FPS in each of the 3 lighting modes (B), day and night.
3. Send screenshots and numbers. Then: proposals 4 to 16, one at a time.

## Laptop test, about 3:40 to 4:15 pm (Tyler)
- **Set up:** the garage project now lives at %USERPROFILE%\Anima\anima-garage-phase0b (outside OneDrive; this chat can read and edit it). Imported in Godot 4.7.2, Forward+.
- **Speed, measured by Tyler:** day about 158 FPS (6.3 ms). Night 190 at lowest, 280 to 300 while flying around. Fog and the light switch made no visible difference to FPS; glass is the only setting that moved the numbers (exact per-tier figures not recorded). Verdict: plenty of headroom; the 30 FPS kill signal is far away.
- **Look:** real sun shadows and see-through glass work. Night glows burned to white, so main.gd got a "tamed" light setting (glowing parts about a third as strong, white glows tinted warm, softer bloom, dimmer night lamps) with an L key to compare; backup kept as main.gd.bak-before-tame; headless check passed (26 glowing materials). **Tyler: tamed is a lot better.**
- **Rule (Tyler, Phase 1):** effects are per-object, not global. Glow only on things that truly give off light or energy (holo projections, active capsule cores, power indicators); plain lamps, screens and trim stay crisp. Each prop carries its own look and effects as part of its Catalogue record.
- Still to do in Phase 1: day window and garage door blow out to white; the room reads as one brown-beige tone.

## Lines to merge (records)
For decisions/decision-log.md:
- 2026-10-08 ~4:00 pm · - · Garage lights: the tamed glow setting replaces the original; Phase 1 rule: effects are per-object, glow only on things that truly emit, each prop's look and effects live in its Catalogue record. · Tyler · laptop test, voice
- 2026-10-08 ~10:39 am · - · Garage proofs started on Tyler's voice go: research proposals 1 (glass as a named material kind in the recipe, built by Godot), 2 (glass and day/night bake-swap proofs) and 3 (on-screen FPS, Tyler reads it on the laptop) are adopted for testing; proposals 4 to 16 not yet decided. Delivered as anima-garage-phase0b. · Tyler · studio chat (voice); ideas/2026-10-08-garage-proofs-plan.md
For claude/status-ledger.md history:
- About 10:40 to 11:15 am: garage proofs built (studio chat). Glass swap working in Godot (103 surfaces; proved Godot imports Blender glass as opaque); day/night bake-swap test corner ready for Tyler to bake on the laptop; FPS, glass tier and fog switches added; phase0b zip tested from a fresh unzip. Results: research/2026-10-08-garage-proofs-results.md.

*Used: one session, about 35 minutes of work, C$0.*
