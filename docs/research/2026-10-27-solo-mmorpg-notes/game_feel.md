# Game Feel for 3D Third-Person Action RPGs (movement, camera, combat, gathering, Godot 4)

Researched 2026-10-27. All numbers below are starting points from cited sources; none have been tested in our engine. Sources are mostly engine docs, wikis, translated columns and tutorial blogs; primary GDC talks (Nesky, Jonasson/Purho, Sakurai's video) were found but their full content could not be fetched, so their specifics are listed under Gaps rather than guessed.

## Character movement: acceleration, turning, coyote time, buffering, jumps, slopes

### Takeaway
No industry-standard numbers exist; tutorials cluster around ~0.1 s for both coyote time and jump buffer, and movement "feel" comes mostly from the acceleration/friction pair (high/high = responsive; low accel + high friction = precise but sluggish). Swink's framework treats responsiveness as the core of game feel, but offers few hard metrics.

### Cited Findings
- Coyote time is commonly ~0.06–0.12 s after walking off a ledge; Godot sample code uses 0.1 s; a Godot recipe counts 6 frames instead — [BugNet: coyote time and input buffering explained](https://bugnet.io/blog/coyote-time-and-input-buffering-explained); [KidsCanCode Godot 4 recipe](https://kidscancode.org/godot_recipes/4.x/2d/coyote_time/index.html); [uhiyama-lab Godot jump feel](https://uhiyama-lab.com/en/notes/godot/jump-feel-coyote-time-buffer/)
- Jump buffer values vary more: ~0.1–0.15 s in Godot tutorials/skill docs; a Godot forum answer offers 100–300 ms as a tunable range with 200 ms as an example — [uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/jump-feel-coyote-time-buffer/); [Godot forum](https://forum.godotengine.org/t/need-help-to-make-jump-buffering-and-coyote-jumping/73876). These are tutorial-grade sources, not shipped-game data.
- Common advice: keep coyote and buffer windows short enough not to create accidental double jumps — [GameMaker: Flynn advanced jump mechanics](https://gamemaker.io/en/blog/flynn-advanced-jump-mechanics)
- Movement tuning by acceleration + friction: instant velocity "feels weightless"; high acceleration + high friction gives responsiveness; much lower acceleration with high friction gives precision ("slow starts and sudden stops"); keeping the same ratio at low absolute values felt "terrible" — the ratio alone doesn't determine feel — [Game Developer: Game Feel Tips III](https://www.gamedeveloper.com/design/game-feel-tips-iii-more-on-smooth-movement)
- Swink defines game feel as "realtime control of virtual objects in a simulated space, with interactions emphasised by polish"; the book's chapters are input, response, context, polish, metaphor, rules, with Mario and Mario 64 case studies — [Wikipedia: Game feel](https://en.wikipedia.org/wiki/Game_feel)
- Swink on Mario 64: moving Mario is what you spend most time doing, so movement is the core; the thumbstick maps closely to Mario's turning — [Game Developer: Game Feel, the Secret Ingredient](https://www.gamedeveloper.com/design/game-feel-the-secret-ingredient)
- A reviewer notes Swink's book offers only a handful of "hard" metrics; most are intuition-based — [Liz England blog](https://lizengland.com/blog/wp-json/wp/v2/posts/1812)
- Slopes in Godot: `floor_max_angle` defaults to ~45° (0.785 rad); `floor_snap_length` defaults to 0.1; non-zero snap is needed for constant speed down slopes; snap is not applied while moving along `up_direction`, so jumps/knockback can leave the floor — [Godot 4.2 CharacterBody3D docs](https://docs.godotengine.org/en/4.2/classes/class_characterbody3d.html); [Godot 4.1 docs](https://docs.godotengine.org/en/4.1/classes/class_characterbody3d.html)

### Inferences
- For a 3D action MMO (not a precision platformer), start coyote ~0.1 s and jump buffer ~0.1–0.15 s, and tune by playtest; these windows also generalise to an "action input buffer" for attacks/dodges.
- Use the "responsive" profile (high accel, high friction) as the default for an anime action game; reserve low acceleration for heavy states (carrying, gathering, heavy armour) as a deliberate contrast.
- Turn speed: Mario 64-style direct stick-to-facing mapping suggests fast (near-instant) facing changes with a short blend, not slow tank-turning.

### Gaps
- No sourced numeric acceleration/deceleration times or turn rates (deg/s) for shipped action RPGs (Genshin, MH, Lost Ark, BDO) were found.
- No sourced jump-arc data (apex height, rise vs fall gravity ratio) for 3D action RPGs; "faster fall than rise" is common advice but I did not fetch a citable source for a number.
- Swink's specific measured values (e.g. response thresholds) could not be retrieved from the book.

## Third-person camera: distance, lag, collision, FOV, lock-on, MMO cameras

### Takeaway
Spring-arm cameras with a modest positional lag are the norm; MMOs let players zoom far (WoW retail caps at 39 yards), while action games (Monster Hunter) lean on optional lock-on/focus modes. Cameras "are most noticeable when they fail" (Nesky). Hard FOV numbers were not found.

### Cited Findings
- John Nesky (thatgamecompany, Journey) gave "50 Game Camera Mistakes" at GDC 2014; key framing: "Cameras are most noticeable when they fail." Full talk is free on GDC YouTube / [GDC Vault](https://gdcvault.com/play/1021262/50-Camera) — [Game Developer write-up](https://www.gamedeveloper.com/design/video-50-common-game-camera-mistakes----and-how-to-fix-them)
- Unreal spring arm: lag speed lower = more lag, 0 = instant; max lag distance caps how far the target can trail; without lag the arm tracks with zero delay, "accurate, but the motion looks stiff" — [Unreal SpringArmComponent docs](https://docs.unrealengine.com/4.27/en-US/PythonAPI/class/SpringArmComponent.html); [uhiyama-lab UE5 spring arm guide](https://uhiyama-lab.com/en/notes/ue/camera-spring-arm-guide/)
- Low lag speed makes the camera noticeably drag behind a sprinting character; fix by raising lag speed — [BugNet: Unreal spring arm feels laggy](https://bugnet.io/blog/how-to-fix-unreal-spring-arm-camera-lag-feels-laggy)
- Arm length starting point: 300–400 Unreal units (~3–4 m); UE Third Person template uses 400, class default 300 — [uhiyama-lab UE5 guide](https://uhiyama-lab.com/en/notes/ue/camera-spring-arm-guide/)
- WoW retail: max camera distance = 15 yd × `cameraDistanceMaxZoomFactor` (range 1–2.6, default 1.9 → 28.5 yd), hard-capped at 39 yd; Classic allows factor 4.0 but caps at 50 yd — [Warcraft Wiki CVar cameraDistanceMaxZoomFactor](https://warcraft.wiki.gg/wiki/CVar_cameraDistanceMaxZoomFactor)
- WoW Legion beta's reduction of max camera distance caused a player outcry — [Mein-MMO](https://mein-mmo.de/en/wow-legion-players-outcry-camera-distance-will-be-reduced,90706/)
- Monster Hunter World was the first mainline MH with lock-on; modes are Target (camera re-centres on tap), Focus (default, auto-tracks) and Do Not Target; players note the series is designed around manual camera management — [Twinfinite MHW lock-on](https://twinfinite.net/guides/monster-hunter-world-lock-onto-targets-how/); [Steam discussion](https://steamcommunity.com/app/582010/discussions/0/2931238448343758629)
- MH Wilds: Focus camera reduces manual camera movement; if the camera is moved too far from the target, focus stops targeting — [GameWith MH Wilds](https://gamewith.net/monster-hunter-wilds/52610)
- Genshin Impact shipped without lock-on; developer said targeting is "mostly proximity and directional focused"; critics say combat feels clunkier for it — [SVG](https://www.svg.com/257183/the-one-feature-genshin-impact-desperately-needs/?mode=gn)
- Soft-lock definition: camera attempts to face the current target; character moves freely but actions are directed at the target — [Nexus Mods Valheim soft-lock mod](https://www.nexusmods.com/valheim/mods/1197)
- Camera position in Godot should be interpolated; one Godot 4.4 user removed Camera3D jitter warnings by moving camera rotation into `_physics_process`, reporting "dead smooth" results even at a 10 Hz tick — [Godot forum: Camera3D interpolation](https://forum.godotengine.org/t/camera3d-interpolation-jitter-fix/129269)
- Godot community fix for stair-step camera bobbing: smooth only the camera's Y via an intermediate node — [BugNet](https://bugnet.io/blog/fix-godot-characterbody3d-stairs-climbing-stuck)

### Inferences
- Offer two camera layers: MMO-style free orbit with scroll zoom (default ~3–5 m, max roughly WoW-like 25–40 m for exploration) and an action combat layer with soft-target (Genshin-style proximity/direction) plus an optional hard lock-on toggle (MH Target/Focus style).
- Use light positional lag (high lag speed) and little or no rotational lag on mouse look — mouse-look lag reads as input latency.
- Smooth vertical camera motion separately from horizontal to hide stairs/slope snapping.

### Gaps
- No sourced FOV values for third-person action games or MMOs were found (common practice ~60–75° vertical is unverified here).
- The full list of Nesky's 50 mistakes was not retrievable (only Russian translations on Habr exist in text form; not fetched).
- No citable camera specs found for FFXIV, Lost Ark, Black Desert or Genshin (distances, lag, collision behaviour).
- No sourced guidance on camera collision probe size or pull-in/recover speeds.

## Combat responsiveness: cancels, hit-stop, reactions, telegraphs, GCD vs action, latency

### Takeaway
Hit-stop scales with damage but is capped, applies equally to attacker and victim, and is paired with decaying vibration (Sakurai). Tab-target MMOs build responsiveness through queueing/animation locks (FFXIV ~0.7 s oGCD lock inside a 2.5 s GCD). Players report noticing latency below ~100 ms; 60 ms can already hurt fast-game performance.

### Cited Findings
- Sakurai (Famitsu column, fan translation): attacker and victim freeze for the same time; more damage → longer hit-stop; per-attack modifiers (Marth tipper adds, blade edge reduces); projectiles get less; electric attacks get more; hard cap regardless of damage; not extended further because third parties can act during freezes — [Source Gaming translation](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Sakurai: during hit-stop, victims vibrate (horizontal on ground, vertical in air to avoid clipping feet); hurtboxes stay fixed while visuals vibrate; vibration amplitude decays over the freeze; vibration is stronger when the camera is far; attackers vibrate slightly and creep at tiny speed — [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Dynasty Warriors uses little hit-stop because attacks hit many enemies at once; hit-stop is less common in 3D fighters — [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Sakurai calls hit-stop vital for feeling impact, in every genre; his YouTube channel has "Eight Hit Stop Techniques" — [Nintendo Wire](https://nintendowire.com/news/2022/12/12/this-week-in-sakurai-12-5-12-11-fine-tuning-hit-stop-and-cheating-the-system/)
- Street Fighter 2 hit-stop: roughly 10 frames freezing both characters; cancels input during hit-stop take effect when it ends, keeping combo timing consistent — [critpoints.net](https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/)
- Smash hitlag formula scales with damage, with electric ×1.5 — [SmashWiki: Hitlag](https://www.ssbwiki.com/Hitlag)
- Academic: an IEICE 2023 study sought optimal hit-stop duration in 3D action games; a 2024 SciTePress paper tested 0.0–0.7 s for comfort/feel — [IEICE](https://ken.ieice.org/ken/paper/20230315OCSt/eng/); [SciTePress 2024](https://www.scitepress.org/Papers/2024/124614/124614.pdf) (results not extracted)
- FFXIV: oGCD animation lock ~0.7–0.75 s (community measurement); 2.5 s GCD fits two oGCD weaves with ~0.25 s latency slack; only one action can be queued — [Icy Veins](https://www.icy-veins.com/ffxiv/healer-combat-mechanics); [Square Enix forum](https://forum.square-enix.com/ffxiv/showthread.php?p=4807674); [Console Games Wiki](https://ffxiv.consolegameswiki.com/wiki/UserWiki:FreezyLemon). Community, not official.
- Latency perception: survey respondents noticed latency down to ~85 ms; every genre's average minimum noticeable latency was under 100 ms; tolerance averaged ~600 ms (self-reported) — [WPI tech report 20-02](https://ftp.cs.wpi.edu/pub/techreports/pdf/20-02.pdf)
- 60 ms latency can noticeably reduce performance and experience in fast-paced games — [Eg et al. 2018 (Marburg)](https://www.uni-marburg.de/en/irtg1901/study-program/seminars/eg-et-al-2018-2.pdf)
- The "100 ms" threshold is a developer conjecture with no hard data behind it — [AnandTech](https://at-web1.www.anandtech.com/show/2803/2)
- Juice (Jonasson & Purho, 2012): tweening/easing, colour, screen flash, screen shake, hit animation, knockback, camera lerp, particles; guides recommend short shake (0.1–0.3 s) scaled to impact, with motion-sickness caution — [rpgplayground research](https://rpgplayground.com/research-making-a-juicy-game/); [slashskill guide](https://www.slashskill.com/game-feel-and-juice-the-complete-guide-to-making-your-game-satisfying/)
- Counterpoint: "Don't Juice It or Lose It" argues excess polish can hurt immersion — [Game Developer](https://gamedeveloper.com/design/squeezing-more-juice-out-of-your-game-design-)

### Inferences
- Hit-stop starting point: light hits ~3–5 frames (50–80 ms), heavy ~8–12 frames, with a global cap; reduce for multi-target AoE hits (Dynasty Warriors lesson). This is inference from SF2's ~10 frames and Sakurai's principles, not a sourced table.
- Buffer attack/dodge input during hit-stop and recovery, and release it at the first cancel frame (SF2 pattern) — gives consistent combos without demanding frame-perfect inputs.
- Keep local input-to-visible-response under ~100 ms end-to-end (ideally <60 ms for dodge/attack start); in a networked MMO, start animations client-side and reconcile, so server latency does not land in the felt input path.
- A hybrid (action combat + cooldown skills) should use FFXIV-style single-slot queueing for skills plus short animation locks, rather than a long global lock.

### Gaps
- No sourced cancel-window frame data for Genshin, MH, Lost Ark or BDO.
- Telegraph timing (wind-up durations, decal fill times) for MMO bosses — not found.
- Hit-reaction design (flinch/stagger tiers, poise) — not sourced beyond Sakurai's 4-frame flinch-to-hurt transition.
- Results of the IEICE/SciTePress hit-stop studies were not extracted.

## Gathering and life-skill feel

### Takeaway
Little rigorous analysis exists. What sources agree on: clear, immediate per-swing feedback (flourish animations, floating numbers against the node), and if there is a minigame it must reward skill rather than add delay — FFXIV's original gathering minigame drew complaints for being slow and pointless.

### Cited Findings
- FFXIV 1.0 gathering used a hot/cold moving-selector minigame on main nodes; secondary nodes skipped it and used random chance — [Final Fantasy Wiki](https://finalfantasy.fandom.com/wiki/File:FFXIV_Gathering_Depth.png)
- FFXIV players asked for gathering to be less tedious than "several minutes per node" and to remove the "pointless" minigame or replace it with one that rewards skill — [Square Enix forum](https://forum.square-enix.com/ffxiv/showthread.php?p=531196); [Square Enix forum](https://forum.square-enix.com/ffxiv/showthread.php?p=439903)
- A design lead said a harvesting prototype was much more fun to "run around and harvest", with pacing from flourish animations and fly text showing damage against the node — [Massively OP interview](https://massivelyop.com/?p=132240)
- Ashes of Creation reportedly awards XP per successful input within a single gathering attempt — [Sequel substack](https://sequelgg.substack.com/p/ashes-of-creation-a-new-era-for-mmorpgs?r=slkix)
- No Rest for the Wicked players gave feedback on its timed resource-gathering minigame — [NRftW forum](https://forum.norestforthewicked.com/t/feedback-about-resource-gathering-minigame/21609)

### Inferences
- Treat each gathering strike like a weak combat hit: small hit-stop, particle burst, sound, node shake and a floating yield number. This reuses the combat feel pipeline cheaply.
- Prefer a short rhythmic tap (timed "sweet spot" per swing) or a brief hold under ~2–3 s per node over long holds; make the skill element raise yield/quality, never just pass/fail gating.
- Rhythm: sound cadence per strike plus a distinct "node depleted" sound gives closure.

### Gaps
- No sourced numbers for gather durations, hits-per-node or sound design for WoW, BDO, Lost Ark, Genshin or New World.
- No developer post-mortem on gathering feel was found.

## Godot 4 specifics: CharacterBody3D, SpringArm3D, physics tick vs render interpolation, AnimationTree

### Takeaway
Turn on physics interpolation (3D support returned in 4.4), move everything—including the camera and animation-driven transforms—in `_physics_process`, and call `reset_physics_interpolation()` after teleports. CharacterBody3D has no built-in stair stepping; floor snap and max angle need tuning.

### Cited Findings
- Enable at Project Settings > Physics > Common > Physics Interpolation; test by dropping Physics Ticks per Second to ~10 to expose problems — [Godot docs: Using physics interpolation (4.x source)](https://godot-es.readthedocs.io/es/4.x/_sources/tutorials/physics/interpolation/using_physics_interpolation.rst.txt)
- "You should be moving and performing game logic on your objects within `_physics_process`"; setting interpolated transforms outside the tick causes jitter that may not show on your own machine; tweens, animations, navigation and parent movement also count — [Godot docs](https://godot-es.readthedocs.io/es/4.x/_sources/tutorials/physics/interpolation/using_physics_interpolation.rst.txt)
- Teleports: set transform, then `reset_physics_interpolation()` (standing start); for a moving start, set the next-tick transform right after the reset; wrong order causes "streaking" — [Godot docs](https://godot-es.readthedocs.io/es/4.x/_sources/tutorials/physics/interpolation/using_physics_interpolation.rst.txt)
- Tick rate guidance: 10–30 Hz cheaper but adds input delay; 30–60 Hz good for complex scenes and first-person; 60+ for fast physics/racing — [Godot docs](https://godot-es.readthedocs.io/es/4.x/_sources/tutorials/physics/interpolation/using_physics_interpolation.rst.txt)
- Animation blend values set in `_process()` can glitch and may need manual interpolation; 3D debug collision shapes do not interpolate and appear ahead of the mesh — [Godot docs](https://godot-es.readthedocs.io/es/4.x/_sources/tutorials/physics/interpolation/using_physics_interpolation.rst.txt)
- Cameras may need custom interpolation — [Godot docs](https://godot-es.readthedocs.io/es/4.x/_sources/tutorials/physics/interpolation/using_physics_interpolation.rst.txt); one user fixed Camera3D jitter warnings by moving camera rotation into `_physics_process` — [Godot forum](https://forum.godotengine.org/t/camera3d-interpolation-jitter-fix/129269)
- 3D physics interpolation was re-added in Godot 4.4; in 4.3 the setting existed but did nothing for 3D — [itch.io devlog](https://itch.io/devlog/947108/less-freezing-better-physics-and-godot-45.amp); [Godot forum 4.3](https://forum.godotengine.org/t/physics-interpolation-not-working-godot-4-3/93982). (A third source claimed 4.3 support; treated as wrong.)
- CharacterBody3D defaults: `floor_max_angle` 45°, `floor_snap_length` 0.1; snap not applied when moving along up direction — [Godot 4.2 docs](https://docs.godotengine.org/en/4.2/classes/class_characterbody3d.html)
- No built-in step climbing; per-step colliders cause repeated drop/land events; fixes: larger snap, ramp colliders over stairs, or raycast step-up — [BugNet stairs](https://bugnet.io/blog/fix-godot-character-body-3d-floor-snap-on-stairs); [BugNet stuck](https://bugnet.io/blog/fix-godot-characterbody3d-stairs-climbing-stuck). Their numbers (snap 0.3–0.5, angle 45–55°) conflict and are unbenchmarked.
- Reduce/disable snap while rising to avoid air jitter — [BugNet](https://bugnet.io/blog/fix-godot-charactree-body3d-snap-causes-air-jitter)
- SpringArm3D third-person setup (arm as child of player, Camera3D under arm) — [uhiyama-lab Godot CharacterBody3D tutorial](https://uhiyama-lab.com/en/notes/godot/characterbody3d-movement/)
- Godot hit-stop tutorial approach: slow time only at moment of impact — [uhiyama-lab Godot hitstop](https://uhiyama-lab.com/en/notes/godot/hit-feedback-hitstop/)

### Inferences
- With Jolt and interpolation on, a 60 Hz physics tick is a sensible default for an action game (input latency matters); render runs uncapped/vsync and interpolates.
- Implement hit-stop per-entity (pause AnimationTree/velocity on attacker and victim) rather than `Engine.time_scale`, so MMO-world simulation, UI and other players are not frozen.
- Read mouse input in `_unhandled_input` but apply camera yaw/pitch on the physics tick (or use custom camera interpolation) to avoid interpolation warnings and jitter.

### Gaps
- The official Godot docs domain (docs.godotengine.org) blocked direct fetch; SpringArm3D and AnimationTree pages were not read directly. No sourced pitfalls for SpringArm3D (margin, collision mask excluding the player) or AnimationTree (root motion with CharacterBody3D, state machine travel/cancel timing) are included.
- Godot 4.7-specific changes were not checked; findings are from 4.1–4.6 era docs.
