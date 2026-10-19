# Raw research notes for report 4: Reference footage to game animation

Unedited notes from the research helpers, saved so the sources and extra findings are kept. The polished report is `research/2026-10-11-game-design-4-footage-to-animation.md`. Treat everything here as notes, not conclusions.


---

## NOTES FILE: anime_style_animation_craft.md

# Anime-Style 3D Animation Craft and Plugging Animation into Action-Game Systems

(Researcher note: about 25 tool calls. Several requested games, namely Genshin, Honkai Star Rail/Impact, Wuthering Waves and Blue Protocol, returned NO usable developer-talk detail. See Gaps. Statements marked "general knowledge" are unsourced and should be verified or labelled as such by the writer.)

## Which specific techniques create the 2D-anime feel in 3D, and which are cheapest for a solo dev?

### Takeaway
The best-documented source (Arc System Works' Junya Motomura, GDC 2015, covering Guilty Gear Xrd and Dragon Ball FighterZ) says the look comes from hand-posed, held key poses with no smooth computer in-betweening, deliberately distorted proportions and perspective, per-character custom lighting, and 2D-texture effects. The cheapest wins for a solo dev are stepped (held) animation, a toon-ramp shader with coloured shadows, and hit effects/hit-stop. Nothing found was Godot-specific except the GodotCon 2025 abstract and the toon-shader example.

### Cited Findings
- The Motomura talk transcript describes limited animation as "using as few drawings per second as you possibly can" and holding on a single drawing "for as long as possible". Its drawing-count challenge: "Sure, you can make this action look great with 10 drawings" then "How about 6?" and "we can only afford 3." — [Amara transcript of "The Animation of Guilty Gear Xrd & Dragon Ball FighterZ"](https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20Ball%20FighterZ.en.dfxp)
- Guilty Gear animators used "stepped keys" and "held keys" to choose how long each pose lingers. They held body parts still while animating secondary parts (hair, clothing). Dragon Ball FighterZ holds poses longer than Xrd, "for seconds at a time". — same transcript
- Animators avoided computer interpolation ("NO. Stop it.") and treated each pose "as a still drawing", with deliberate imperfection added to keyframes. Rigs reportedly had "sometimes over 500" joints, and a character could be swapped to a different model for a specific pose or shot. — same transcript (summarised by a fetch tool, not read in full; treat exact wording as approximate)
- Animators deliberately warped proportions and exaggerated perspective "for emphasis or dynamic appeal". — same transcript
- Speed lines and hit effects are "animated 2D textures". FighterZ leans on "classic old school speed lines", while Guilty Gear uses "smooth, stretched-out solid shapes" (a smear-like device). — same transcript
- Xrd had independent custom lighting per character, affecting only that character. Later versions added scene-based lighting. — same transcript
- ArcSys built 3D models of each character first as pose reference for pixel artists (BlazBlue era), and emulates anime "limited animation". Effects on attacks help create a hand-drawn feel. Kotaku is summarising Daniel Floyd's video, which draws on the talk, so this is secondary. — [Kotaku](https://kotaku.com/breaking-down-the-animation-of-guilty-gear-and-dragonba-1836849279)
- The official GDC 2015 talk page says Xrd runs on Unreal Engine 3 and covers art and programming R&D including shaders and rendering. — [Arc System Works](https://www.arcsystemworks.com/guilty-gear-xrd-art-talk-at-game-developers-conference-2015/); talk listing on [GDC Vault](https://gdcvault.com/play/1022031/GuiltyGearXrd-s-Art-Style-The) (title "GuiltyGearXrd's Art Style: The X Factor Between 2D and 3D")
- Guilty Gear Strive (Unreal Engine interview): the team reused toon shading from earlier titles. Gradients are computed to hold up in extreme poses. Artists can override light/shade per body part (hands, legs, weapons) even if not physically accurate. Colours are tuned per stage. Animation is handcrafted by specialists, with facial animation conveying emotion rather than a simplified face. The aim is a distinct Guilty Gear style, not an imitation of hand-drawn anime. — [Unreal Engine developer interview](https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay)
- Dungeon & Fighter (Neople) toon-shading talk, concrete recipe: limit texture detail so shading resolves to two or three tones. Use coloured shadows rather than black, with a separate shade texture per part (face, hair, clothing). Keep shadows off the base textures. Use hand-crafted normal maps for facial shadows so they hold at different angles. Use line detail in hair/collars. Use ID channels (specular/metallic) to drive post-process lines and localized 2D-style shadows. Keep line thickness consistent through distance calibration. — [Inven Global](https://www.invenglobal.com/articles/22927/natural-toon-shading-techniques-from-a-dungeon-fighter-technical-artist-at-neople)
- Blender stepped-animation workflow: finish the animation, push it to an NLA strip, and add a Stepped Interpolation modifier to hold every channel. This is editable later and avoids per-curve edits. Traditional anime is often animated every second frame "sometimes even less". — [noggi substack, "tips to supercharge your 3d anime"](https://noggi.substack.com/p/tips-to-supercharge-your-3d-anime)
- Stepped (step-mode) animation lets animators judge pose timing; spline mode can soften snappy motion, so animators switch between the two. — [CG Wire](https://blog.cg-wire.com/stepped-animation)
- Impact frames in real-time engines are done either as a white/inverted flash sprite (with colour and opacity animated twice) or as a post-process material with radial shockwave, inversion, contrast and LUT controls. A "quantize" option created blocky, stepped lines described as a "Sakuga" look. This is a community Unreal/Unity VFX forum thread, not a studio source. — [Realtime VFX forum](https://realtimevfx.com/t/easy-impact-frames-for-unreal-engine-and-unity/30252)
- GodotCon Boston 2025 talk by "Jesse (CoderNunk)", "Making Stylized 3D Games in Godot", uses Guilty Gear as the main reference. It starts in Blender (topology, poly count, normal editing, UVs, vertex colours) and then rebuilds a toon shader, outlines, lighting and jiggle physics in Godot 4. Abstract only; I did not see the talk. — [GodotCon US 2025](https://talks.godotengine.org/godotcon-us-2025/talk/RUXBCQ/)
- A Godot community toon shader (Genshin-inspired) uses a diffuse-light value to look up a ramp texture, plus a rim highlight driven by view angle. The example page's code has no outline pass. — [Godot Shaders](https://godotshaders.com/?p=2477)

### Inferences
- Cheapest-to-implement, ranked by payoff per effort (my judgement, not sourced): (1) stepped/held key poses in Blender via the NLA stepped modifier, where the cost is almost free and the payoff is large; (2) toon ramp + coloured shadows + rim light; (3) hit-stop plus a hit-spark texture; (4) exaggerated poses/perspective, which costs animator time but no tech; (5) impact frames as a 2-3 frame full-screen flash overlay; (6) outlines, which are easy via inverted hull or post-process but need care.
- The Motomura talk implies the "anime feel" is mostly animation timing and posing decisions, not rendering. A solo dev gets more from posing discipline than from shader polish.
- Strive's interview suggests part-by-part shading overrides and per-pose tuning are what a studio adds on top of a basic toon shader. A solo dev could skip these initially.

### Gaps
- No primary source found on Strive's exact frame rates (e.g., "animates on 2s/3s at 60 fps"), pose-to-pose specifics, or camera cuts in super moves. The Unreal interview did not cover them.
- Smear frames and deformation: only a vague mention (stretched solid shapes in Xrd). No technical source on how smears are built (e.g., swapped smear meshes, vertex deformation, shape keys). An unfetched result exists on smear frames generally ([CG Wire smear article](https://blog.cg-wire.com/smear-frames/)), but I did not read it.
- No sources found for Genshin Impact, Honkai Star Rail/Impact, Blue Protocol or Wuthering Waves animation pipelines (frame rates, mocap vs hand-key, camera). The Wuthering Waves Epic interview contained no animation or mocap detail. Searches returned only reviews, fan shader recreations, or unrelated pages. These would need a dedicated pass (CEDEC/GDC archives, Chinese dev blogs).
- Camera shake and dramatic angles: no citable game-specific source retrieved.
- The Kotaku and Amara fetch results were summarised by an intermediate tool; exact quotes should be re-verified against the transcript if used verbatim.

## How do developers talk about frame timing, hold frames, smears and impact frames, and how are they implemented technically?

### Takeaway
Developers describe timing as a count of drawings/poses and how long each is held, not as a frame rate. Hit-stop (also hit-pause, hitlag, hitfreeze) is a deliberate freeze on contact. Impact frames are short high-contrast flashes, typically a sprite or post-process. Technical details come from forums and community sources.

### Cited Findings
- Motomura talk frames limited animation as a drawing-count budget and a hold-length decision, and uses "stepped keys" and "held keys" as the working terms. — [Amara transcript](https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20Ball%20FighterZ.en.dfxp)
- Hitstop is a brief freeze of both attacker and defender when a hit lands. It makes strikes feel heavier. Attacker and defender freeze the same length. Stronger attacks usually freeze longer, with a cap. Projectiles get less. Sakurai gives no frame counts. — [Source Gaming translation of Sakurai's Famitsu column](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- During hitstop in Smash, characters vibrate (horizontal on ground, vertical in air), vibration scales with camera distance and fades over the freeze, and hurtboxes stay fixed so detection stays consistent. Damage poses transition over four frames. — same source
- Hitstop makes the hit read as connected, gives players frames to register it, and a frozen limb suggests resistance. Without it hits feel weaker. Street Fighter 2's roughly 10-frame freeze is the only figure given. Cancels take effect after hitstop ends. — [Critpoints](https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/)
- Impact-frame implementation: sprite flash or post-process material (inversion, contrast, radial shockwave, LUTs) with timing driven by animating colour/opacity curves. — [Realtime VFX forum](https://realtimevfx.com/t/easy-impact-frames-for-unreal-engine-and-unity/30252)
- Smash-style secondary feel: many small additions combine to make each impact feel stronger (Sakurai's overall point). — Source Gaming above

### Inferences
- A solo dev can implement hitstop by freezing the AnimationPlayer speed (for example setting the speed scale to 0 for N frames) on both characters, then adding a small position shake. Not sourced; this is a plain design suggestion.
- Impact frames are visually just a 1-4 frame full-screen swap or overlay, so they fit a CanvasLayer/ColorRect or screen-shader pass.

### Gaps
- No primary-source frame counts for modern anime action games (Genshin/HSR hitstop lengths).
- No talk found about pose-to-pose holds with "ones on key poses, twos/threes elsewhere" as a documented ratio.
- Smear frame implementation unsourced.

## How should an attack animation be structured (frame data, events) so it works in gameplay?

### Takeaway
Treat an attack as a timeline with phases (startup, active, recovery), with events that turn hitboxes on/off and open cancel windows. Cancel and buffering rules shape feel. In Godot, method-call tracks on the AnimationPlayer are the standard way to fire these events.

### Cited Findings
- Cancel windows can be partial (pre-hit or post-hit) or complete (any time). Example: a 60-frame move with hit frames 15-20 and a cancel window of frames 0-21 buffered, 21-60 instant. A cancel is "the ability to end one animation early by beginning another animation", driven by inputs moving through animation-tree branches. Cancel rules shape feel: post-hit-only cancels teach "watch before you attack" (Devil May Cry), Ninja Gaiden allows no pre-hit cancels, and God of War allows many (about 4,000 cancel branches for Kratos in God of War II). — [Game Developer, "Combat Canceled: God of War & Action Game Design"](https://www.gamedeveloper.com/pc/combat-canceled-i-god-of-war-i-action-game-design)
- Input buffer (stores the command and runs it when the window opens) versus instant (runs immediately if the window is open). A buffered input can be overwritten by a later command before the window opens. — same source
- Godot input-buffer patterns from a community thread: a single timer for one action, a timestamped ring buffer for several, a countdown-based `BufferedAction` with push/try_consume/tick/flush, tolerance-based timing (roughly 36-200 ms was one poster's range), combo cancelling on landed hit with rules about which attack can cancel into which, and not buffering held inputs. — [Godot Forum](https://forum.godotengine.org/t/where-to-start-when-making-an-input-buffer-system/141330)
- AnimationPlayer as a timeline for hitboxes, sound, camera and state changes. Method call tracks call a node function at a frame. Keep these small and keep heavy logic (damage calculations) out. Enable the hitbox at the moment of contact and disable at the end of the swing. Connect `animation_finished` to reset state. A RESET animation does not restore anything by itself. AnimationTree handles blending between idle/walk/run/jump and AnimationPlayer holds the clips. — [uhiyama-lab, Advanced AnimationPlayer Techniques](https://uhiyama-lab.com/en/notes/godot/animation-player-advanced/)
- Pitfall: if an attack animation is interrupted (e.g., by getting hit), the track that disables the hitbox never runs, and the hitbox stays active. The recommended fix is to disable it manually in code when entering the knockback state. — [Godot Forum](https://forum.godotengine.org/t/how-to-solve-the-problem-that-the-attack-box-is-not-destroyed-when-the-characters-attack-animation-is-interrupted-by-being-hit/128490) (poster used Area2D; same logic applies to Area3D)
- Hitstop interaction with cancels: in SF2, cancels land after the hitstop ends, keeping combos consistent. — [Critpoints](https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/)

### Inferences (plain-English structure, general knowledge, not from a single source)
- Startup = wind-up before anything can hurt. Active = frames when the hitbox is live. Recovery = the cooldown before the character can act again. Hitbox = shape that deals damage. Hurtbox = shape that can be damaged. Cancel window = a stretch of frames in which another action may interrupt, usually after the hit. Root motion = the animation itself moves the character. In-place = the animation stays put and code moves the character. I did not find a sourced explanation of root motion vs in-place in this pass.
- A solo-dev attack record could be a small table: name, startup/active/recovery frames, damage, hitstop frames, cancel-from frame, buffer window. The animation clip carries events (hitbox on/off, cancel-open, sound, VFX), and the table carries the numbers, so tuning does not need re-keying. Judgement, not sourced.
- Cheap vs expensive: cheap route is one AnimationPlayer per character with method-call tracks and a simple state script. Medium is AnimationTree with a state machine for locomotion plus code-driven attack states. Expensive is a data-driven combo graph and custom editor tooling, which the Game Developer piece's 4,000-branch example shows can balloon.

### Gaps
- No Godot 4.7-specific documentation read (I fetched only community write-ups). Official Godot docs on AnimationTree state machines, root motion (`RootMotionView`, `get_root_motion_position`) and hitbox patterns should be fetched in a follow-up.
- No source on startup/active/recovery vocabulary was retrieved (the Dustloop frame-chart pages appeared in search but were not fetched).
- Animation blending specifics for combat (cross-fade durations) unsourced.

## Motion-matching versus hand-keyed, and how developers combine hand-keyed with mocap

### Takeaway
Hand-keyed is the evidenced route for the anime fighting-game look. Motion matching has a documented success in Ubisoft's work, but source detail was thin and it relies on large mocap libraries, so it is likely a poor fit for a solo dev's stylised holds.

### Cited Findings
- Ubisoft Toronto's motion matching (For Honor lineage) was built on mocap by animation director Kristjan Zadziuk and programmer Michael Buttner. Reaction/stumble actions are captured separately and interject the main movement system. A "dance cards" approach organises the mocap. The author (a reviewer) judged it visually ahead of what traditional methods would produce in months, which is one person's impression. — [GameAnim, Motion Matching Explained(ish)](https://www.gameanim.com/?p=14043)
- Arc System Works' approach was hand-keyed with no interpolation shortcuts (see above); the transcript did not mention mocap. — [Amara transcript](https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20Ball%20FighterZ.en.dfxp)
- Strive's animation is "handcrafted by specialists rather than generated or simplified". — [Unreal Engine interview](https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay)
- Wuthering Waves: Kuro says it worked on multi-part skeletal actions, targeting algorithm and effect updates. The article says nothing about mocap. — [Epic Games Store news](https://store.epicgames.com/news/wuthering-waves-interview-kuro-games-launch-struggles-future-plans)

### Inferences
- Motion matching picks poses from a mocap library each frame. This favours realistic locomotion, which is the opposite of held, stylised anime poses. Reasonable for walking and running, but not for attack poses. (General knowledge about the technique, not directly sourced here.)
- A cheap hybrid for a solo dev: use mocap or asset-pack clips for locomotion and hand-key (or heavily edit) attacks, using the stepped modifier for the anime feel.

### Gaps
- No source found on how Genshin, HSR, Wuthering Waves or Blue Protocol split mocap and hand-keyed work.
- The GameAnim page did not explain the matching mechanism or weaknesses. Other results (Simon Clavet's GDC "Motion Matching and The Road to Next-Gen Animation", [Game Developer 2016 roundup](https://gamedeveloper.com/programming/most-inspiring-game-animation-tech-talks-of-2016)) appeared but were not read.

## What cheap shortcuts give the biggest "looks like anime" payoff?

### Takeaway
Ranked for a Godot + Blender solo dev: stepped/held poses, toon ramp with coloured shadows, hit-stop with hit-spark textures and flash frames, and extreme poses with distorted proportions. Nothing here needs a custom engine.

### Cited Findings
- NLA Stepped Interpolation modifier in Blender: one modifier, editable timing. — [noggi substack](https://noggi.substack.com/p/tips-to-supercharge-your-3d-anime)
- Limit shading to two or three tones with coloured shadows. — [Inven Global](https://www.invenglobal.com/articles/22927/natural-toon-shading-techniques-from-a-dungeon-fighter-technical-artist-at-neople)
- Ramp-texture toon shader with rim light in Godot as a starting point. — [Godot Shaders](https://godotshaders.com/?p=2477)
- Hitstop. — [Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)
- Animated 2D textures for speed lines/hit effects. — [Amara transcript](https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20ball%20FighterZ.en.dfxp)
- Sprite or post-process impact flash. — [Realtime VFX forum](https://realtimevfx.com/t/easy-impact-frames-for-unreal-engine-and-unity/30252)

### Inferences
- Caveat for stepped animation in a game: stepping a clip makes it look held, but gameplay timing (hitbox events) should stay on a fixed frame grid so events do not land between held poses. Unsourced design advice.
- Cost trade-off: all the above are free (no paid assets or APIs). Outlines and custom post-process impact frames are the first things that cost real time.

### Gaps
- Smear frames (cheap versions such as swapping in a stretched mesh for 1-2 frames) have no retrieved implementation source.
- Camera cuts and super-move cinematics: no source retrieved.


---

## NOTES FILE: blender_godot_workflows_pipeline.md

# Manual and hybrid reference-animation workflows in Blender and Godot, and keeping animations reusable

Scope note: ~28 tool calls. Official Godot docs pages (docs.godotengine.org) returned only navigation text via fetch; the retargeting doc was readable only through its .rst source mirror (4.5 docs, Italian-locale mirror, English text). Several "guide" sources (Cinevva, MoCap Online) are vendor/third-party pages, not official; flagged below. Nothing here is a recommendation to install; add-ons are candidates only.

## Q1. What is the cheapest reliable way to get good anime-style animations from reference video?

### Takeaway
The cheapest route is zero-cost: film yourself (or any footage) as reference only, play it beside/behind the Blender viewport, hand-key a few strong poses, then "step" the result (animate on twos) so it reads as anime. Sources confirm the stepping tools and the Godot-side reuse tooling; I found no source-backed step-by-step for putting video in the Blender viewport (see Gaps).

### Cited Findings
- Traditional anime is "only animated every second frame" (on twos), sometimes less; one 3D-anime tip article does this in Blender by pushing the animation into an NLA strip and adding a Stepped Interpolation strip modifier (N panel > Modifiers). The modifier affects every animated channel in that strip, and can be edited later without redoing work. (NLA = Nonlinear Animation editor, Blender's clip-stacking editor, like a video timeline for actions.) — [Noggi, tips to supercharge your 3D anime](https://noggi.substack.com/p/tips-to-supercharge-your-3d-anime)
- Alternative: add a Stepped F-Curve modifier to each curve (default step 2.0, plus offset) to switch non-destructively between smooth and stepped; Jason Schleifer says he bakes to 2s only at final polish. Baking is destructive; stash the old action first. A "keyframe holder" bone can mix 1s, 2s and 3s; baked keys use Constant interpolation. — [Blender DevTalk: Action baking to support animating on 2s](https://devtalk.blender.org/t/action-baking-to-support-animating-on-2s/17912)
- Candidate add-on: Stop Motion Style Animator holds poses on set frame intervals (twos/threes) without deleting keys, with phase offset/stagger, jitter, a reset, and 3D onion skinning. GPL-3.0-or-later, Blender 5.0+, v0.3.2 dated 1 Aug 2026, first published 22 Feb 2026. Aimed at claymation/cut-out looks, not specifically anime. — [Blender Extensions](https://extensions.blender.org/add-ons/stop-motion-style-animator/)
- Blender 5.0 adds a built-in "Jump Time by Delta" operator (Ctrl+Left/Right Arrow) and playback controls in all animation editors; useful for stepping through reference frame by frame. — [Blender 5.0 animation & rigging notes](https://developer.blender.org/docs/release_notes/5.0/animation_rigging/)
- Blender 5.0 makes Copy Global Transform a built-in (was an add-on); it copies/pastes world-space transforms (handy for pinning a sword hand to a prop or fixing a weapon path). — [Blender 5.0 animation & rigging notes](https://developer.blender.org/docs/release_notes/5.0/animation_rigging/)
- Blender has a Python-API type for camera/viewport background images (`BackgroundImage`), i.e. images/movie clips can be set as background; I did not retrieve the manual page describing the UI steps. — [Blender API: BackgroundImage](https://docs.blender.org/api/blender_python_api_current/bpy.types.BackgroundImage.html)
- A forum suggestion for keyframe animation with a free tool: Cascadeur (has a free version). Licence terms not verified. — [Godot forum: 3D character animation workflow](https://forum.godotengine.org/t/3d-character-animation-workflow/105583)

### Inferences
- Pipeline for one move: film phone video at 30/60 fps -> pick 5-8 key frames -> pose those on your rig -> add breakdowns (poses between keys) -> stepped on twos for anime snap -> exaggerate and hold the impact frame. This is standard animation practice (general knowledge, not confirmed by a fetched source here).
- "Reference, not extraction" avoids needing mocap/AI tools or their licences; cost is your time only.
- Stepping at the NLA strip level is the least destructive way, but note it can interact with export (see Q2: baking/sampling).

### Gaps
- No source-backed step-by-step for loading video as a camera/viewport background or reference Empty (frame offset, sync) and no confirmed Blender 5.x UI paths. Treat as unverified; test in-app.
- Rotoscoping/pose-matching specifics, key-breakdown-inbetween workflow, and holds/ones/threes timing numbers: no authoritative source found; only the "twos" statement above.
- Whether Stepped modifiers are baked into glTF export correctly (sampling) not confirmed.
- Free phone-video-to-pose tools were out of scope (other researchers) and not covered.

## Q2. What does the Blender -> GLB -> Godot animation path look like and where does it break?

### Takeaway
Export one GLB with deform bones only, Y-up, applied transforms and a clean rest pose; each action becomes a Godot animation. It breaks at: unapplied transforms/rest pose, scale (units), looping, root motion, frame rate/FPS, NLA vs Actions export mode, and Rigify-style control/deform mix-ups.

### Cited Findings
- Export checklist (third-party guide): one .glb, +Y Up, Apply Modifiers, no Draco compression (Godot can't open Draco glTF), "Export Deformation Bones only", "Reset pose bones between actions", Animation mode = Actions with each action stashed/active; each stashed action becomes a Godot animation; apply all transforms (Ctrl-A) on mesh and armature before rigging/animating; export from rest pose; name looping clips with `loop`/`cycle`. — [Cinevva: Blender to Godot export checklist](https://app.cinevva.com/guides/blender-to-godot-export-checklist) (vendor guide; not official)
- Scale: 1 unit = 1 metre in both; Blender's Unit Scale display setting doesn't change exported values (centimetre setups export 100x large); fix by applying scale or Godot "Apply Root Scale." — [Cinevva checklist](https://app.cinevva.com/guides/blender-to-godot-export-checklist)
- Set Godot import FPS to match the Blender frame rate; going above 30 FPS usually gains little (per the checklist); enabling "Set all glTF Animation starting at 0" if clips start at frame 1. — [Cinevva checklist](https://app.cinevva.com/guides/blender-to-godot-export-checklist)
- Godot importer `fps` option: frame rate used to bake animation curves into linearly interpolated points; matching your 3D software is recommended, higher = precise but bigger. Also `trimming`, `remove_immutable_tracks`, and `rest_pose` (adds a RESET animation). Source is an older dev-commit class reference mirror, not confirmed current for 4.7. — [ResourceImporterScene.xml (mirror)](https://git.objectionable.solutions/Sara/behaviour-tree-test/raw/commit/bea47d877bd36bb33d22c7c8f7a070200af3bdc5/doc/classes/ResourceImporterScene.xml)
- Looping/repeat problem: a Blender animation repeated 9 times via NLA did not repeat in Godot 4.3; exporting glTF manually with Animation Mode = NLA Tracks (instead of default Actions) preserved it; Godot's importer doesn't expose this option. — [Godot forum: keep animation repetitions](https://forum.godotengine.org/t/how-to-keep-animation-repetitions-when-importing-blender-file-to-godot/103675)
- Blender 5.2 LTS note (third-party): glTF exporter now merges tracks by action (using slots) instead of by track name, controlled by the Merge Animation setting; Blender 4.4 introduced slotted actions. — [Cinevva: Blender 5 for game artists](https://app.cinevva.com/guides/blender-5-for-game-artists); [Cinevva checklist](https://app.cinevva.com/guides/blender-to-godot-export-checklist) says "Blender 4.4 changed track merging to follow the action"
- Rigify gotcha: head mesh parented to the Rigify head control bone instead of the deform bone, with export set to deform-only, made the face drift in Godot; fix = parent to the deform bone, re-export. — [Godot forum: 3D drifting bones](https://forum.godotengine.org/t/3d-drifting-bones/71654)
- Root motion (movement baked into the root bone, so the engine moves the character from the animation): in Godot set AnimationTree's Root Motion Track to the root bone path; use `get_root_motion_position()`; it returns zero if the track isn't a 3D position track; verify at runtime. — [Godot forum: root motion in Godot 4](https://forum.godotengine.org/t/how-to-use-root-motion-to-make-a-3d-character-move-in-godot-4/1489)
- Another vendor guide: root motion output is a per-frame position delta (divide by delta for velocity for `move_and_slide()`); 30 fps is standard, 60 fps for fast fighting moves; fix orientation with Root Scale/Apply Root Transform or a -90 deg parent. — [MoCap Online Godot guide](https://mocaponline.com/blogs/mocap-news/motion-capture-godot-guide) (vendor marketing; check against official docs)
- Godot 4.7.1 maintenance release dated 14 July 2026 lists no glTF/import fixes in the displayed subset (one animation fix about animation folding config). — [Godot 4.7.1](https://godotengine.org/article/maintenance-release-godot-4-7-1/)

### Inferences
- Because Blender 5.x exports by action/slot, build each move as its own single-slot action (e.g. `Sword_Slash_01`) with a fake user or NLA stash so it is exported; verify once with a test export.
- Stepped (twos) animation will need either baked constant keys or verifying exporter sampling; test in the single-slash experiment.
- Root motion for a jab/slash: keep in-place at first (simplest), add root motion later.

### Gaps
- Official Godot import docs (4.7) and Blender glTF manual page could not be read via fetch (nav text only); import-option details are from mirrors/third parties.
- Exact current Godot 4.7 import-option names/defaults not confirmed.
- Frame-rate export behaviour for Blender 5.x (fps/sampling defaults) not confirmed.
- Whether Godot's "NLA Tracks" lacking in importer is still true in 4.7: not confirmed.

## Q3. What rig/skeleton decisions must be made first to avoid a rebuild?

### Takeaway
Pick one humanoid skeleton (standard bone names, T- or A-pose rest, applied transforms, 1 unit = 1 m, forward axis) before animating anything, and map it through Godot's SkeletonProfileHumanoid BoneMap. Rest pose and bone names are the expensive lock-ins.

### Cited Findings
- Godot stores bone animation as Transform tracks with NodePaths to bones, so "you can't share animations between multiple Skeletons just by using the same bone names"; bones can have different rest transforms. Retargeting (re-fitting an animation made for one skeleton to another) is done with BoneMap + SkeletonProfile in the Advanced Import Retarget section. — [Godot retargeting 3D skeletons (rst source, 4.5 mirror)](https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt); official 4.7 page exists at [docs.godotengine.org/en/4.7](https://docs.godotengine.org/en/4.7/tutorials/assets_pipeline/retargeting_3d_skeletons.html) but body text could not be fetched (nav text only)
- Same doc: SkeletonProfileHumanoid reference pose assumes T-pose, facing +Z, no node transform on the Skeleton, +Y parent-to-child, auto-mapping by pattern matching English bone names. Options: Apply Node Transform; Normalize Position Tracks (scales root motion by hip height as `motion_scale`); Overwrite Axis ("most important" for sharing, but can ruin intentional rests); Fix Silhouette (for A-pose models; has `filter` and `base_height_adjustment`). Track removal options: Except Bone Transform, Unimportant Positions, Unmapped Bones; Bone Renamer (Rename Bones, Unique Node). Magenta/colored mapping buttons mean wrong mapping. — same rst source above
- Blender glTFs usually carry an "Edit Bone Orientation" rest rotation (Maya may not). — same rst source
- Community Mixamo workflow (Godot 4.4): rename bones with Mixamo naming, keep Hips (drop a separate Root for FBX), T-pose, export GLB, set animation files to import as AnimationLibrary, one saved BoneMap with SkeletonProfileHumanoid shared across files, inherited scene for character, load libraries into AnimationPlayer; "will work with nearly any animation, so long as the skeletons are similar." Mixamo "has problems with custom skeletons." — [Godot forum: 3D character animation workflow](https://forum.godotengine.org/t/3d-character-animation-workflow/105583) (single community user)
- Rig tool candidates (information only, not recommendations):
  - Rigify: control-rig generator bundled with Blender; per the third-party guide it remains a control-rig generator with no new skinning in 5.x. Rigify output has many control bones, so game export needs deform-only export. — [Cinevva Blender 5 guide](https://app.cinevva.com/guides/blender-5-for-game-artists)
  - Auto-Rig Pro (Superhive/Blender Market page): Lite $25 (core), Full $50 (adds Smart, Remap, FBX/GLTF export); supports Blender 2.93 to 5.2; page claims export complies with Unity, Unreal, Godot but Full description names only Unreal/Unity; GPL listed, "multiple licenses"; 12 months updates in price. Latest version/date not stated on page. — [Superhive: Auto-Rig Pro](https://superhivemarket.com/products/auto-rig-pro)
  - Game Rig Tools: extracts a deform "Game Rig" from a control rig and bulk-bakes actions; Rigify supported; Godot listed among working engines; licence and Blender version not stated. — [GRT docs](https://game-rig-tools-documentation.readthedocs.io/en/latest/pages/Addon_Overview.html)
- Blender 5.x animation/rig changes: bone hide/select stored per pose bone (armature instances) in 5.0; new Geometry Attribute constraint; legacy (2.93-era) pose library conversion operators removed (convert in 4.5 first). — [Blender 5.0 notes](https://developer.blender.org/docs/release_notes/5.0/animation_rigging/); [Cinevva Blender 5 guide](https://app.cinevva.com/guides/blender-5-for-game-artists)
- Slotted actions (one action holds animation for multiple "things"/slots) since 4.4; 5.0 removed legacy `action.fcurves`/`groups` API; the layer data model exists but is not exposed in UI as of 5.2 (per third-party guide). Pose assets may carry slots; manual advises single-slot actions for generic poses. — [Cinevva Blender 5 guide](https://app.cinevva.com/guides/blender-5-for-game-artists); official manual page [Actions](https://docs.blender.org/manual/en/dev/animation/actions.html) not readable via fetch
- Godot 4.7 stable existed (RC3 June 2026; 4.7.1 on 14 July 2026). — [Godot 4.7 RC3](https://godotengine.org/article/release-candidate-godot-4-7-rc-3/); [4.7.1](https://godotengine.org/article/maintenance-release-godot-4-7-1/)

### Inferences
- Lock-ins (expensive to change later): skeleton hierarchy and bone names; rest pose (T vs A) and bone roll/orientation; applied scale and unit (1 u = 1 m); facing axis; whether there is a root bone separate from Hips (affects root motion); frame rate and stepped baking convention; action naming (becomes animation names in code, AnimationTree, events); export settings (deform-only, Actions mode); one shared BoneMap/SkeletonProfile resource.
- Cheap to change: stepping amount, timing, poses, add/remove keys, which clips are in which AnimationLibrary.
- Using SkeletonProfileHumanoid and Mixamo-compatible bone names keeps a path open to asset packs/Mixamo-style clips (retargeting).

### Gaps
- Pose library/asset browser current manual (5.x) and NLA specifics not retrieved from official pages.
- Godot AnimationPlayer/AnimationLibrary/AnimationTree/animation events (method tracks) official 4.7 docs not fetched; descriptions above come from forum/vendor pages only.
- Auto-Rig Pro latest version/date; Godot compat of Lite vs Full; Rigify current status in 5.x official notes.
- Cascadeur licence and Godot export not verified; Mixamo current availability/licence not verified in this pass.

## Cost-ordered pipeline ladder, smallest first experiment, expansion path (synthesised; mostly inference)

### Takeaway
Start with free reference + hand-keying a single slash on a Mixamo-style humanoid, prove the export-to-Godot loop, then expand.

### Cited Findings
- (See above for sourced tool details.) Auto-Rig Pro $25/$50 — [Superhive](https://superhivemarket.com/products/auto-rig-pro); Stop Motion Style Animator free GPL — [Extensions](https://extensions.blender.org/add-ons/stop-motion-style-animator/).

### Inferences
- Ladder: (1) reference + hand-keyed, free Blender + Rigify/own rig; (2) self-recorded phone video as reference, free tools; (3) paid rig/animation add-ons (Auto-Rig Pro ~$25-50 as example); (4) asset packs/mocap retargeted via BoneMap.
- First experiment, "one jab or sword slash" (steps and checks):
  1. Fix skeleton/rest pose/scale (1 u = 1 m, apply transforms). Check: Godot BoneMap auto-maps with no magenta bones.
  2. Film 10 s of the move on phone (side + front), pick 5 key poses.
  3. Pose keys on 24 or 30 fps timeline; add 2-3 breakdowns; hold impact 2-4 frames; step on twos via NLA modifier or constant-key bake.
  4. Name action `Sword_Slash_01` as its own single-slot action; export GLB (deform-only, Actions mode). Check: no drifting limbs, scale correct.
  5. In Godot import as AnimationLibrary, set FPS matching Blender; play in AnimationPlayer. Check: frame count/duration equals Blender, no foot/hand pop, loops as intended.
  6. Add a method track event at the hit frame (feature to verify in current docs; not sourced).
- Expansion: second move (idle/walk loop, adds root motion decision), second character through BoneMap to test reuse, AnimationTree blending, then optional paid rig tool or asset packs.

### Gaps
- Not confirmed for Godot 4.7 / Blender 5.x: UI paths for video backgrounds, official pose library/NLA behaviour, method-track events, import defaults, stepped-key export sampling. Test in-app.


---

## NOTES FILE: legal_guardrails_and_licensed_alternatives.md

# Legal guardrails for reference footage in game animation, and licensed alternatives

NOTE: General information only, not legal advice. Researched 2026-10-11. Items marked (UNCONFIRMED) were not verified against a primary source. Several fetches returned summaries of pages, not full licence text; always read the live licence before shipping.

## 1. What is generally safe vs risky when recreating animation from commercial footage (copyright, fair use / Canadian fair dealing, choreography, rotoscoping)?

### Takeaway
Watching footage privately to study timing and pose is the low-risk end; copying specific frames, tracing/rotoscoping, extracting data from the footage, or shipping recognisable characters/signature sequences is the high-risk end. Courts have barely tested "reference footage" for games; the strongest public guidance is about choreography (individual steps and short routines are weakly protected, distinctive developed routines may be protected) and about Canadian fair dealing (narrow list of purposes plus a six-factor fairness test; commercial use is not excluded but weighs against).

### Cited Findings
- Canada: fair dealing needs (1) a listed purpose (research, private study, education, parody, satire, criticism, review, news reporting) and (2) fairness in the circumstances; US "fair use" is a different, broader test, and a use that is fair in the US is not automatically permitted in Canada — [Substance Law](https://substancelaw.ca/what-is-fair-use/)
- Six CCH fairness factors: purpose, character, amount, alternatives, nature of the work, effect on the market; no safe percentage; factors weighed together — [Substance Law](https://substancelaw.ca/what-is-fair-use/); [Royal Roads University](https://libguides.royalroads.ca/copyrightbasics/fairdealing)
- Commercial use is not automatically excluded from Canadian fair dealing, but commercial motivation may weigh against fairness; "no infringement intended" disclaimers carry little legal weight; permission/licence is generally safer for commercial use — [Substance Law](https://substancelaw.ca/what-is-fair-use/)
- University "10% short excerpt" rules are institutional guidelines only, not law, and apply to teaching copying — [Royal Roads University](https://libguides.royalroads.ca/copyrightbasics/fairdealing)
- US: choreographic works are protectable, but individual steps, short routines, social dances, ordinary/athletic movements and yoga poses generally are not; Bikram's Yoga v. Evolation Yoga (9th Cir. 2015) held a 26-pose sequence unprotectable; protection more plausible for substantially developed routines performed by skilled performers — [ABA Litigation (IP newsletter)](https://www.americanbar.org/groups/litigation/resources/newsletters/intellectual-property/copyright-lawsuits-over-choreography-against-creators-fortnite/)
- Fortnite emote suits against Epic (2018 onward): US Copyright Office refused registration for "Milly Rock" and "Carlton"; plaintiffs withdrew after Fourth Estate (registration needed before suing); no merits ruling; Epic reportedly settled one claim (Electro Shuffle) — [ABA](https://www.americanbar.org/groups/litigation/resources/newsletters/intellectual-property/copyright-lawsuits-over-choreography-against-creators-fortnite/); further coverage: [TechCrunch on Hanagami suit](https://techcrunch.com/2023/11/06/fortnite-dance-moves-lawsuit-hanagami/)
- Choreography law varies by country: US requires fixation and registration before suit; EU protects "author's own intellectual creation" without registration, single moves possibly protectable but unsettled; Germany protects even unfixed works; France requires fixation; many Asian jurisdictions protect choreography but not ideas/style. Hanagami's suit targets a 4-count segment of a registered routine. Article does not mention Canada — [Hogan Lovells](https://hlc.com/en/publications/its-complicated-fortnite-dances-again-and-copyright-protection-for-choreography-around-the-globe)
- Video-game emotes risk most when they copy a distinctive, registered routine; common moves are less likely to infringe (US view) — [Hogan Lovells](https://hlc.com/en/publications/its-complicated-fortnite-dances-again-and-copyright-protection-for-choreography-around-the-globe)
- Trend in AI/anime pipelines: a Pro Video Coalition piece notes the legality of training on frames from an anime film (Corridor Digital / Vampire Hunter D) is "ambiguous"; author separates style from direct copying and notes ethical issues remain — [Pro Video Coalition](https://www.provideocoalition.com/live-action-to-anime-with-corridor-digital/)
- Searches for a reputable legal explainer specifically on rotoscoping/reference-footage-to-game-animation returned only craft articles with no legal analysis (the rotoscoping section of the Pro Video Coalition piece has none).

### Inferences
- Plain-English split: ideas, style, general poses and everyday movement (a sword swing, a run cycle) are not owned; a specific expressive sequence (a famous anime fight cut, a signature dance) with a recognisable character, or traced/extracted frames, can be a copy or derivative work. Drawing on the choreography cases, a short generic move is low risk and a long distinctive routine reproduced move-for-move is higher risk.
- Private study as a fair dealing purpose plausibly covers watching and taking notes; it is much weaker once the output (animation data) ships in a commercial game, because factor 6 (market effect) and "alternatives" (licensed/original mocap exists) weigh against. This is reasoning from the factors, not a cited ruling.
- Safe-practice list (synthesis, not from one source): original characters and moves; footage as private reference only (watch, sketch, annotate timing, then animate from your own performance or licensed data); do not ship footage, frames, traced curves or data extracted from the footage; do not use recognisable characters, names, or signature moves; keep a dated sources/inspiration log; get a lawyer before a commercial release if you copy any distinctive sequence.

### Gaps
- No primary-source (US Copyright Office, CIPO) page on fair use/fair dealing was successfully retrieved; the copyright.gov fair-use fetch errored. Canadian points rely on a law-firm and university explainers.
- No case law found on "reference footage to game animation" or on tracing/rotoscoping as derivative work; no authoritative statement on Canadian treatment of choreography.
- Anime-industry (Japanese rights-holder) enforcement posture and Japanese law not researched.

## 2. Terms-of-service, DRM and data-upload issues (screen-recording streams, cloud AI mocap)

### Takeaway
Streaming services' terms and DRM are a separate legal layer from copyright: even where private study could be fair dealing, circumventing protection measures or breaching terms can create independent liability. Cloud AI mocap tools typically require you to warrant you own what you upload and grant the vendor broad licences; uploading someone else's footage shifts liability to you.

### Cited Findings
- Canada's Copyright Act s. 41.1 prohibits circumventing technological protection measures (TPMs) and offering tools/services for that; exceptions listed (personal info, security testing, perceptual disabilities, broadcasters' ephemeral copies etc.) do not include a general fair-dealing exception — [Justice Laws Website excerpt](https://laws-lois.justice.gc.ca/eng/acts/C-42/page-13.html)
- Federal Court in Blacklock's Reporter v. Canada (2024 FC 829) held fair dealing can still apply where a TPM is involved ("If there is fair dealing, there is no infringement"), but noted illegitimately obtained access may differ and did not address contract/terms-of-service remedies; a 2015 Ontario Small Claims decision went the other way; author suggests rights-holders use contracts/ToS — [Smart & Biggar](https://www.smartbiggar.ca/insights/publication/fair-dealing-may-override-prohibitions-on-technological-protection-measure-circumvention)
- Platform removal/enforcement is separate from copyright law — [Substance Law](https://substancelaw.ca/what-is-fair-use/)
- Plask (AI video mocap) ToS (updated April 5, 2023): perpetual, irrevocable, sublicensable, worldwide licence to your User Content; licence to "process User IP through machine learning" (word "training" not used, Privacy Policy not reviewed); you retain ownership of User IP; you represent you have all rights in uploads, infringement is prohibited, you are solely responsible; DMCA process and repeat-infringer termination; commercial-plan users get a licence to Plask IP within their videos — [Plask Terms](https://plask.ai/docs/100002)
- Reallusion AI Service EULA, Move AI, DeepMotion, Rokoko terms appeared in search results (Reallusion: https://www.reallusion.com/Content/EULA/AI-Service.htm) but I did not read their content; not verified.
- Rokoko Create (April 2026): model "trained on Rokoko's own proprietary animation library" of mocap recordings; article does not say whether user prompts/exports are used for training — [CG Channel](https://www.cgchannel.com/2026/04/rokoko-create-generates-full-body-animations-for-free/)

### Inferences
- Screen-recording a DRM-protected stream is risky on two fronts: streaming-service ToS (typically forbid recording) and, where DRM/TPM is bypassed, anti-circumvention law (Canada s. 41.1; US DMCA 1201 is a separate regime, not researched here). Safer: take notes/sketches while watching, or use legitimately obtained discs/files you may study privately, or skip footage entirely. No circumvention methods given here.
- Uploading commercial footage to a cloud mocap tool adds a third-party copy of someone else's work on a vendor's servers under a broad licence, plus a warranty you likely cannot honestly give. Use your own recorded footage for cloud tools, or run local/offline tools.
- Resulting animation data derived from copyrighted footage may itself be tainted regardless of the tool's output-ownership clause (a vendor can only give you what you have rights to).

### Gaps
- Full ToS of Move AI, DeepMotion, Rokoko Studio, Reallusion not read; training-on-uploads clauses unverified for those. Check each tool's current terms and any "opt out of training" setting.
- US DMCA s.1201 and specific streaming-service ToS (Netflix, Crunchyroll etc.) not retrieved.

## 3. Safest licensed or free animation sources for a commercial-capable solo game (and their licence terms)

### Takeaway
CC0 packs (Quaternius, Kenney) are the cleanest; Mixamo is free for commercial games but cannot be redistributed raw and cannot be used to train ML; CMU mocap is described as free to use but its licence text should be saved at download time; Fab/Epic assets are not limited to Unreal under the current Fab licence; text-to-motion tools have unsettled copyright/ownership and vendor-specific terms.

### Cited Findings
- Quaternius Universal Animation Library: CC0, "free to use in personal, educational and commercial projects"; universal humanoid rig for Unreal, Godot, Unity, retargeting-ready; OBJ/FBX/glTF in Standard/Pro tiers, .blend source tier paid; source kits include a Godot implementation — [Quaternius page](https://quaternius.com/packs/universalanimationlibrary.html); also listed in the Godot store: https://store.godotengine.org/asset/quaternius/universal-animation-library/ (listing seen in search, not read)
- Another Quaternius pack (Animated Mech Pack) is CC0 "free to use in personal and commercial projects" — [OpenGameArt](https://opengameart.org/node/126992)
- Kenney Platformer Kit: CC0; page does not explicitly state commercial use or attribution requirement; donations optional — [Kenney](https://kenney.nl/assets/platformer-kit)
- Mixamo FAQ (Sept 29, 2022 version, may be out of date): free, "no licensing or royalty fees, for unlimited commercial or non commercial use"; Adobe retains rights to its content; cannot distribute raw character/animation files to non-team members; allowed in video games and DLC; not allowed in "Blueprints, templates, or asset packages for video game engines" that redistribute raw files; "The only research application Mixamo content can't be used in is training machine-learning models" — [Adobe Community Mixamo FAQ](https://community.adobe.com/questions-696/mixamo-faq-licensing-royalties-ownership-eula-and-tos-589400)
- A third-party blog says some read Adobe terms as limiting to personal/non-commercial/internal use and recommends reading current Adobe terms before shipping — [MocapOnline](https://mocaponline.com/blogs/mocap-news/free-motion-capture-animations-guide) (secondary, conflicts with Adobe FAQ above; unresolved)
- CMU Graphics Lab Motion Capture Database: "has no license fee"; described as permissive but predating modern open-source conventions; used commercially; recommends checking current CMU terms — [MocapOnline](https://mocaponline.com/blogs/mocap-news/free-motion-capture-animations-guide). CMU's own info page only says "free motions which you can download and use" — [CMU info page](http://mocap.cs.cmu.edu/info.php). Converted FBX version exists: https://data.4tu.nl/datasets/0448aab2-3332-449f-a8e2-d208cb58c7df (licence not read).
- Rokoko free Motion Library moves: "licensed for use in commercial projects" (2020 article; redistribution not stated) — [CG Channel](https://www.cgchannel.com/2020/03/get-150-free-mocap-moves-from-rokokos-motion-library)
- Rokoko Create (April 2026): free text-to-motion; export needs Rokoko Studio; Studio Starter free with up to five text-to-motion FBX clips per month; paid plans from $120/year; licence/ownership terms not stated in article — [CG Channel](https://www.cgchannel.com/2026/04/rokoko-create-generates-full-body-animations-for-free/)
- Fab (Epic marketplace) Content Licence Agreement: assets usable "with any compatible tools (usage is not limited to Unreal Engine)"; may commercially distribute projects including assets; may not resell or give away assets on their own; share with collaborators on same project; Standard licence Personal/Professional tiers grant the same rights; generative-AI training not mentioned on page — [Fab CLA](https://www.fab.com/cla)
- Unity Asset Store EULA: searched but not retrieved; (UNCONFIRMED) older Epic Marketplace content bought before Fab may have different terms (forum threads in results, unread).
- Sketchfab: Store closed, can no longer buy/sell models; downloadable models found via Downloadable filter — [Sketchfab help](https://help.sketchfab.com/en/articles/16152221-choosing-your-model-s-license); licence-type detail not retrieved. Licence filters article: https://sketchfab.com/blogs/community/refine-downloadable-model-searches-with-new-license-filters (unread)
- Generic licence meanings for games: CC0 no credit needed; CC-BY needs credit/licence link/change note; CC-BY-SA modified assets must stay SA; CC-BY-NC is non-commercial only (avoid for any monetised game); royalty-free packs usually forbid raw redistribution; avoid "Editorial Only"; Synty prohibits use in generative-AI training sets; CGTrader marks some models "No AI" — [Cinevva guide](https://app.cinevva.com/guides/game-asset-licenses) (secondary source)
- Godot Asset Library: submission docs and "About" pages found in search (https://docs.godotengine.org/en/stable/community/asset_library/what_is_assetlib.html) but not read; I did not verify per-asset licence requirements. (UNCONFIRMED) Each listing declares its own licence; check per asset.
- AI-generated content: US Copyright Office requires human authorship, purely AI-generated material not registrable; platform terms may assign outputs but this doesn't create copyright; Canada generally applies a similar human-authorship idea but less specifically addressed — [terms.law FAQ](https://terms.law/FAQ/ai-tools/ai-generated-content-copyright-faq.html) (secondary source)

### Inferences
- For a solo Godot/Blender anime game, a low-risk stack: Quaternius CC0 humanoid library (retargets in Godot) as base locomotion; Mixamo for gap-filling (ship only baked into your game, never as a raw redistributable pack, never feed it to ML training); CMU data (save licence page and download date); your own phone/webcam mocap for signature moves; commission an animator for hero moves.
- Self-recorded mocap (phone or webcam through a tool you have rights to use) gives you outright ownership of the performance; the main caution is the tool's terms for the output and any cloud upload clause. Not separately sourced.
- Hiring/commissioning animators: get a written work-for-hire/assignment or licence (in Canada, a freelancer owns copyright unless assigned in writing — general rule, not sourced here, UNCONFIRMED).
- AI text-to-motion output: possibly not copyrightable (little exclusivity), and may carry vendor licence limits; fine for prototyping, treat as unsettled for hero content. Edit/hand-key on top to add human authorship.

### Gaps
- Itch.io pack licences vary per page (nothing retrieved); Blender Studio / Blender asset licences (Blender Studio is typically CC-BY or CC0 per project) not verified; Unity Asset Store EULA engine restrictions not retrieved; Mixamo current (2026) Adobe terms not retrieved; Kenney commercial-use wording (his site generally says commercial OK, not confirmed here); DeepMotion/Move AI output terms; Rokoko Library current licence text.

## 4. Licensing checklist for animation assets

### Takeaway
Record, per asset, the licence name and version, source URL, date, and what it allows on five axes before it enters the project.

### Cited Findings
- Practices from the Cinevva guide: check each asset's own licence page, prefer CC0, exclude CC-BY-NC from monetised projects, keep credit lines (creator, licence version, link, changes), check redistribution/seat limits for royalty-free, avoid editorial-only, archive licence text and files since links change, keep a credits file even for CC0, replace unclear-licence assets — [Cinevva](https://app.cinevva.com/guides/game-asset-licenses)
- Mixamo: no raw redistribution; no ML training — [Adobe Mixamo FAQ](https://community.adobe.com/questions-696/mixamo-faq-licensing-royalties-ownership-eula-and-tos-589400)
- Fab: no resale/giveaway of assets on their own — [Fab CLA](https://www.fab.com/cla)

### Inferences (checklist, synthesis)
1. Commercial use allowed? (reject NC)
2. Attribution needed? Keep a CREDITS file and a per-asset log (name, URL, licence + version, date, author, modifications).
3. Redistribution: does the licence stop you shipping raw animation/rig files (e.g. moddable game, open repo, asset-pack DLC)? If your Godot project is public on GitHub, raw Mixamo/paid files may break the licence.
4. Engine/tool restrictions: check whether asset is usable outside its source engine (Fab: yes per CLA; confirm others).
5. AI clauses: is the asset barred from ML training (Mixamo, Synty, some CGTrader)? Are you uploading it to a cloud AI tool whose terms grant the vendor rights? Does an AI tool's output licence permit commercial use?
6. Derivatives: ShareAlike (SA) terms on modified animations.
7. Provenance: can the seller prove they made it (no ripped game/anime motions)? Treat unattributed "free anime animations" as risky.
8. Your own footage: no commercial footage in the capture pipeline; keep dated notes of inspirations.
9. Save a copy of the licence text/page (screenshot or PDF) at download time.
10. Get a lawyer's review before launch if anything is borderline.

### Gaps
- Not legal advice; this checklist is a synthesis, not a published standard.


---

## NOTES FILE: video_to_motion_tools.md

# Video-to-3D-motion AI and markerless mocap tools (for a solo Blender -> GLB -> Godot dev)

Research date: 2026-10-11. Budget limits meant ~26 tool calls; several vendor pages were only readable via summarizing fetches, and many candidates were not individually verified (see Gaps). Nothing here is an install recommendation; these are candidates only.

## Which tools are real, current, usable by a solo dev, and what do they cost?

### Takeaway
Cloud video-to-mocap services (DeepMotion, Rokoko Vision/Video, Plask, Move One, Meshcapade MoCapade, Uthana, QuickMagic, Cartwheel) all appear live as of Aug-Oct 2026, mostly with small free tiers (15-60 s) and paid tiers of roughly $10-50/month. Open-source options (FreeMoCap, WHAM, GVHMR-based pipelines) are free but need multi-webcam setup or a GPU and have research-only licensing caveats.

### Cited Findings
- DeepMotion Animate 3D: Freemium $0 with 60 animation-seconds/month, no credit card, personal non-commercial use only; commercial use needs a paid plan; 1 credit = 1 second, face or hand tracking adds 0.5 credit each; Studio plan price not readable on the page — [Toolradar DeepMotion pricing](https://toolradar.com/tools/deepmotion/pricing)
- DeepMotion outputs listed as FBX, BVH, MP4, GLB (GLB only for custom-character workflows); monthly credits do not roll over; API/SDK by inquiry — [Uthana comparison, "as of August 2026" (vendor-authored, competitor)](https://uthana.com/resources/best-ai-motion-capture-tools)
- Rokoko Vision (now "Rokoko Video"/Vision 3.0, via Rokoko Create): Starter free forever, 30 s processing/month, FBX only; Basic $10/mo annual or $12/mo monthly, 600 s/month, adds BVH, custom character import and retargeting — [Rokoko product page](https://www.rokoko.com/products/video)
- Rokoko Vision 3.0 uses a single-camera AI solver; dual-camera feature being sunset; webcam live capture removed; no finger tracking at launch; occluded limbs or performers out of frame track poorly; page says no convincing AI tool captures more than one performer at once; GLB not mentioned — [Rokoko product page](https://www.rokoko.com/products/video)
- Rokoko tier prices from the Uthana comparison: Basic $12 ($10 annual), Plus $28 ($20 annual), Pro $70 ($50 annual); BVH on Basic, CSV on Pro — [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools) (slightly inconsistent with the Rokoko page's export-by-tier claims only in that Rokoko page doesn't list Plus/Pro; treat as unverified secondary)
- Plask: Free plan 15 s of capture per day, 1 GB storage; Standard $18/mo billed annually, 10 min/month; Pro $50/mo billed annually, 1 hr/month; all plans list full body + hand capture, multi-person capture, export FBX/GLB/BVH — [Plask pricing](https://plask.ai/pricing)
- Move One (Move AI single-camera iPhone app): Starter $18/mo 60 credits, Standard $48/mo 180, Plus $225/mo 240, Advanced $490/mo 700; free = 30 one-time credits, 30 s recordings; paid 60 s recordings; Gen 1 costs 1 credit per person-second, Gen 2 costs 2; output formats not stated on that page — [Move AI docs](https://docs.move.ai/knowledge/move-one-pricing)
- Meshcapade MoCapade: "one camera, no tripod" video to rigged character; outputs FBX and GLB (SMPL named only as underlying tech); pricing, free tier, multi-person, camera-motion, and Blender add-on not stated on the page — [Meshcapade animation page](https://meshcapade.com/animation)
- Uthana Video-to-Motion 2.0/2.1: $0.05 per input second, no subscription for new customers; outputs FBX, GLB, BVH; guidance: one visible performer, full body in frame, static camera, single continuous shot, limited occlusion; multi-person and moving cameras outside current guidance — [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools)
- Cartwheel: 1 credit per person per second, extra credits $0.05; BVH for captured motion, FBX for retargeted — [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools)
- QuickMagic: Basic $14.90/mo ($11.90 annual), 200 credits; free = 50 coins, 30 s clip limit, FBX; paid formats include BVH, Unity Animation, Mixamo, etc. — [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools)
- FreeMoCap: AGPL open source; standard USB webcams (2 works, 3-4 better for occlusion), synchronized overlapping views, calibration takes learning, post-process (not real time); outputs BVH, CSV, Blender-compatible formats; published Feb 19, 2026 — [Menon Lab blog](https://themenonlab.blog/blog/freemocap-open-source-motion-capture)
- A FreeMoCap Blender add-on exists on PyPI (ajc27-freemocap-blender-addon, versions up to 0.2.15 listed) — [PyPI listing](https://pypi.python.org/project/ajc27-freemocap-blender-addon/0.2.15/) (existence from search result only; not opened)
- WHAM (CVPR 2024): monocular video -> SMPL pose/shape + world-space root + foot-contact probability; uses ViTPose 2D keypoints and camera angular velocity from SLAM (DPVO/DROID-SLAM) or gyro; ~9 fps online, ~50 fps batch; code "available for research purposes" — [WHAM arXiv v2](https://arxiv.org/html/2312.07531v2)
- Mixamo LLM Mocap (open-source pipeline, Aug 30 2026): GVHMR -> SMPL-X landmarks -> retarget to Mixamo rig, foot planting and QA in Blender via Blender MCP; locked camera, T-pose at start/end, ~8 GB VRAM, Blender 5.1+, ~5 GB checkpoints, free SMPL-X registration; license not stated — [Menon Lab blog](https://themenonlab.blog/blog/mixamo-llm-mocap-video-to-3d-animation/)
- Blendcap (Blender performance capture add-on) and Cascadeur's "Mocap (Alpha)" appeared in search results but were not opened — [Blendcap docs](https://superhivemarket.com/products/blendcap/docs), [Cascadeur mocap help](https://cascadeur.com/help/category/203)

### Inferences
- For a solo dev prototyping, free tiers (Rokoko 30 s, DeepMotion 60 s, Plask 15 s/day) are enough to test a few short clips; production use will hit paywalls quickly. Cheapest per-second path appears to be pay-as-you-go (Uthana $0.05/s) or open-source on a local GPU, but the latter carries licensing friction (below).
- Free tiers are tied to non-commercial use at DeepMotion; anything shipped in a commercial game needs a paid plan.

### Gaps
- Not verified: MediaPipe-based Blender add-ons specifically, VIBE, 4D-Humans/HMR 2.0, MotionBERT current status, Blender add-ons that import pose results beyond FreeMoCap (searches did not return usable pages within budget).
- Plask's pricing page was readable but Plask ownership/availability beyond that was not checked; one search result suggested a "new premium plan" article (80.lv) of unknown date.
- Move AI output formats, Meshcapade pricing, and Uthana free tier not confirmed.
- Phone/webcam live mocap apps (other than Move One) not researched.

## How well do they work on fast anime-style action and drawn/stylized characters vs live-action?

### Takeaway
I found no vendor claiming support for anime or drawn footage, and the only direct evidence says off-the-shelf human pose estimators degrade on illustrations. Practical expectation: video-to-mocap tools are built and tested on photoreal humans; animated footage is unverified at best, and fast action, camera cuts, and moving cameras are documented weak spots.

### Cited Findings
- On an illustrated-character dataset, off-the-shelf Mask R-CNN reached OKS@50 of 0.7584 and OpenPose 0.4922; a model trained on illustration data reached 0.8982; wrists and ankles scored lowest; the authors note illustrated proportions "deviate widely from the standard human form"; the dataset is 4,000 images, single-character focus, multi-character left to future work — [Transfer Learning for Pose Estimation of Illustrated Characters (arXiv 2108.01819)](https://ar5iv.labs.arxiv.org/html/2108.01819)
- Note: those are 2D keypoint results on still drawings, not 3D motion from video. No benchmark found of 3D SMPL video reconstruction (WHAM, GVHMR, etc.) on anime footage.
- Vendor input guidance across tools requires one visible full-body performer, static camera, single continuous shot (Uthana); locked camera and clean background (Mixamo LLM Mocap); Rokoko says occlusion and out-of-frame limbs track poorly and results depend on background, lighting, camera distance — [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools), [Mixamo LLM Mocap](https://themenonlab.blog/blog/mixamo-llm-mocap-video-to-3d-animation/), [Rokoko](https://www.rokoko.com/products/video)
- WHAM limits: generalizes poorly outside AMASS-like motions, assumes full body in view, only foot contact modeled (hands/body contacts can float or slide), fails on skateboards/bikes — [WHAM arXiv](https://arxiv.org/html/2312.07531v2)
- Mixamo LLM Mocap says it accepts "filmed or AI-generated" video but does not say anything about animated/stylized footage — [Mixamo LLM Mocap](https://themenonlab.blog/blog/mixamo-llm-mocap-video-to-3d-animation/)
- A source quoted in the Uthana comparison notes monocular video cannot directly capture depth or hidden limbs, so every system infers; suggested checks: foot sliding, ground penetration, jitter, root drift, errors in turns/jumps/self-contact/occlusion. The authors state they ran no controlled quality test — [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools)

### Inferences
- Anime action (exaggerated poses, smears/motion-blur frames, held key poses with few in-betweens at low frame rate, cuts, dynamic cameras, big heads/limbs) violates nearly every vendor input guideline, so expect poor or unusable output from automatic tools. Self-recording a human performing the move (or reference acting) and using the anime clip only as visual reference is the lower-risk path for a game developer.
- Retargeted stylized proportions add a second error source (see retargeting below).

### Gaps
- No tested comparison (video, user report, or paper) of DeepMotion/Rokoko/WHAM/GVHMR on anime or 3D-CG cartoon footage was found. Statement above is inference from the 2D illustration paper and vendor input constraints.
- Searches for anime-targeted video-to-3D-motion tools returned nothing relevant (Uthana/QuickMagic results were general-purpose). Not confirmed that any such tool exists.

## Formats and fit with a Blender -> GLB -> Godot pipeline; cleanup and retargeting

### Takeaway
Most services export FBX and/or BVH, several also GLB (Plask, Uthana, MoCapade, DeepMotion for custom characters). Open-source research tools output SMPL parameters and need conversion. Expect to import into Blender, retarget onto your own rig, fix feet and jitter by hand, then export GLB to Godot.

### Cited Findings
- Output formats by tool: Plask FBX/GLB/BVH; Uthana FBX/GLB/BVH; Meshcapade FBX/GLB; DeepMotion FBX/BVH/MP4/GLB(custom char); Rokoko FBX free, BVH paid; FreeMoCap BVH/CSV/Blender; WHAM/GVHMR SMPL(-X) — sources as cited above.
- Cleanup tips in Blender: for foot sliding, find low-velocity contact frames and hold the foot position in the Graph Editor, or bake to FK and add IK constraints for contact; for jitter use Smooth Keys (Shift+O) but over-smoothing dulls fast moves; fix loop seams manually; Pose > Clean Keyframes at 0.001 after baking — [Mocap Online Blender guide](https://mocaponline.com/blogs/mocap-news/blender-motion-capture-guide) (guide covers general FBX/BVH mocap, not AI video specifically)
- Retargeting: Auto-Rig Pro (~$40 per that guide) maps source to target armature and bakes; manual Copy Rotation constraints work but are tedious; align T-pose vs A-pose rest poses and fix scale/axis first (e.g., 0.01 scale for CMU BVH); match Blender frame rate to engine before baking — [Mocap Online Blender guide](https://mocaponline.com/blogs/mocap-news/blender-motion-capture-guide)
- Mixamo LLM Mocap's pipeline itself includes automated QA for exploded bones, hip pops, foot skate, root drift, plus foot planting, and notes Mixamo bodies are thicker than humans so retargeted close choreography may collide — [Mixamo LLM Mocap](https://themenonlab.blog/blog/mixamo-llm-mocap-video-to-3d-animation/)
- Rokoko Basic adds custom-character import and retargeting in its own tool — [Rokoko](https://www.rokoko.com/products/video)
- DeepMotion terms (paid plans): retargeting animations to a different character and selling them is prohibited; distribution of your own works as binaries only — [DeepMotion Terms of Use](https://www.deepmotion.com/terms-of-use)

### Inferences
- Godot imports GLB animations directly, so tools that output GLB or FBX/BVH -> Blender -> GLB fit; the extra work is rig mapping (stylized anime rigs with different proportions/extra bones such as hair/cloth) and per-clip cleanup. Budget manual cleanup time per clip rather than assuming drop-in output. (Godot-side import details were not researched.)

### Gaps
- No Godot-specific source (e.g., Godot 4.x animation retargeting/BoneMap workflow) was fetched. No tutorial on cleaning up AI video mocap specifically (vs suit/optical mocap) was found; the cleanup guide cited is generic.
- Actual measured cleanup time/quality per tool not found.

## Terms of service and data-upload implications

### Takeaway
Only DeepMotion's terms were read in full-ish: you keep ownership of uploads but grant a broad license to process them (including ML processing and "improving the Site and services"), while DeepMotion claims ownership of generated animations and licenses them to you. Other vendors' terms were not retrieved. Footage you upload (e.g., a film or anime clip) must be something you have the rights to upload.

### Cited Findings
- DeepMotion: users solely responsible for uploaded content; "We do not claim any ownership to any of it"; users grant non-exclusive, royalty-free, worldwide licenses to access, review, use, copy, modify, create derivatives, analyze; allowed uses include processing through machine learning models and processing "for the sole purpose of improving the Site and services"; terms do not explicitly mention training AI models; DeepMotion states it owns the "Products" (animations, models, renderings) and they are "licensed, not sold"; Freemium = revocable non-commercial license, paid = perpetual non-exclusive commercial license with no sublicensing/resale/standalone asset sale — [DeepMotion Terms of Use](https://www.deepmotion.com/terms-of-use)
- SMPL-X model license: covers academic/non-commercial scientific research, education, or artistic projects; commercial use requires a separate license via Meshcapade / Max-Planck Innovation; no use to train models for commercial purposes; no redistribution — [SMPL-X license](https://smpl-x.is.tue.mpg.de/modellicense.html)
- WHAM code is "available for research purposes" — [WHAM arXiv](https://arxiv.org/html/2312.07531v2)
- FreeMoCap is AGPL; maintainers open to other terms for commercial use — [Menon Lab blog](https://themenonlab.blog/blog/freemocap-open-source-motion-capture)
- Move AI: the developer policies page lists a Terms of Use (EULA for API services), Acceptable Use Policy, and Privacy Policy but contents were not retrievable — [Move AI developer policies](https://developers.move.ai/policies)
- Rokoko: product page links "Studio, Preview and Vision - Terms of Use" but does not describe upload handling — [Rokoko](https://www.rokoko.com/products/video)
- Meshcapade: page links ToS/Privacy without summary — [Meshcapade](https://meshcapade.com/animation)

### Inferences
- The SMPL-family license is a likely blocker for using WHAM/GVHMR/4D-Humans-style pipelines in a commercial game unless the output motion is treated separately from the model; whether exported joint rotations count as a derivative is a legal question not answered in the sources. Anyone planning to ship should obtain legal advice or a commercial SMPL license.
- Uploading third-party anime or film footage to a cloud service: you warrant rights to the content under typical terms (DeepMotion makes the user solely responsible). Deriving animation from copyrighted footage may raise separate copyright questions; not researched.

### Gaps
- ToS upload/training clauses for Rokoko, Move AI, Plask, Meshcapade, Uthana, QuickMagic, Cartwheel were not read. A dedicated search for Move AI terms returned only unrelated results.
- Data retention/deletion policies for all vendors unverified.
