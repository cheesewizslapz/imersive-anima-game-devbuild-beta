# Audio pass 1: campaign sound (build-1-40, 2026-10-23, Claude) — PROVISIONAL

**Why:** the game had 11 sound files (gathering only). The 1-40 campaign was silent: no ambience, music, enemy cues, boss moments or UI sounds. Canon ch11 asks for a small vocabulary per place, a preparatory enemy sound before a spatial impact, sound that supplements (never replaces) a visual cue, and speech intelligible under music.

**What:** a studio-original library synthesised from scratch (no samples, no licences): `game/tools/audio/synth_campaign_audio.py` -> `game/assets/audio/campaign/*.ogg` (26 files, ~3.5 MB). Loudness: beds -30 LUFS, music cues -26, boss loop -23, one-shots peak -1 to -6 dBFS.

| Group | Files | Where it plays |
|---|---|---|
| UI | ui_click, ui_confirm, ui_cancel | every button (hooked as it enters the tree), UI bus |
| Quest | quest_accept, quest_complete, reward_claim | QuestRunner signals, UI bus |
| Enemy | windup_light/heavy, impact_light/heavy | telegraph.gd (tell >= 1.1 s = heavy) and ambient_monster `_strike`, 3D, Effects bus |
| Boss | boss_phase, boss_land, boss_death | BossPhases.phase_changed, the lunge landing, the boss's `died`; camera shake (Reduce Motion honoured) and dust (combat_fx.slam) |
| Ambience | amb_woodland_day/night, amb_ford_town, amb_uplands_quarry, amb_depot, amb_cave, amb_confluence, spot_fire | cross-faded by place (homestead, Ford, quarry, depot, Confluence, dungeon; woodland or upland wind elsewhere), Effects bus |
| Music | mus_home, mus_ford, mus_uplands, mus_dungeon, mus_boss | a place cue once, then 50-110 s of silence; the drone in dungeons; the boss loop within 45 m of a fighting boss; ducks 8 dB under conversation |

**Not in this pass:** the hero's own sounds (out of scope); listening and mixing by ear (nobody has listened; headless Godot uses a dummy audio driver); per-material footsteps; occlusion and cave reverb buses; the canon character motifs (Maren, Mother, Salarn, Ashkarath: past level 40).

**Test:** `campaign_audio` job (wiring only).
**Switch:** remove the hub_main line to go back to silence; every hook is a no-op without the module.
