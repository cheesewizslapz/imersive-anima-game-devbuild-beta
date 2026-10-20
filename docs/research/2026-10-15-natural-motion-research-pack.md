# Natural, flowing character motion: research pack (Oct 15, 2026)

Scope: how to make a character look natural in animation and flow naturally in play, applied to Warrior Orange's 15-move dual-katana set and the Godot 4.7.2 + Blender 5 pipeline. Research only; nothing was installed, downloaded or changed. Tags: [S] = from a source below, [I] = my inference, [NV] = not verified. Source quality is graded at the end; several hits were weak (student blogs, forum posts, auto-generated skill pages) and are only used for ideas, never for numbers.

## 1. Bottom line
1. "Natural" in a game is a balancing act, not a single goal. The more a motion shows weight (long wind-up, long settle), the less responsive it feels. The fix pros use is not to shorten everything; it is to keep the weight in the early and middle frames and let the player cancel the tail [S: gamedev.net responsiveness article, gameanim.com, Aztez analysis].
2. Most "fake" looks come from five things: no weight shift, everything stopping at once (no overlap), straight-line motion (no arcs), snapping between clips (bad transitions), and feet sliding on the ground [I, supported by S below].
3. Cheapest big win for Warrior Orange: cancel windows on the recovery tail, spring bones on the ponytail and cloth, and hit feel tuned per hit type. All three are code or setup work, not new animation.
4. Do not start with motion matching or a mocap purchase. A state machine with blend spaces, plus a few free clips for locomotion, covers a solo project for a long time [I].

## 2. Weight and body mechanics (what the eye reads as "real")
- Weight shift: when weight sits on one leg the hips rise and tilt toward that side, and the upper body leans against it to balance. Beginners forget hip rotation, and without it the character looks like it floats [S: university animation course page; student weight-shift notes].
- Power comes from the legs and hips first, arms last (matches Phase 0 of the combat roadmap) [I].
- Film yourself doing the move at slow speed and use it as reference; it gives timing and weight shift for free [S: student weight-shift notes; matches the project's own "real photos beat guessed anatomy" lesson].
- Arcs: natural limbs and blades travel on curved paths, so check each key path in Blender's motion path view and smooth it [S: several 12-principles summaries; course polish pages].

## 3. The principles that matter most for fighting
Defined in Thomas and Johnston's 1981 book, repeated by every source [S].
| Principle | Plain meaning | Fighting use | Warrior Orange use |
|---|---|---|---|
| Anticipation | A small opposite move before the main one | Wind-up that tells the player a hit is coming | Reach-back before X-slash (frames 7-15 already do this) |
| Follow-through | Loose parts keep moving after the body stops | Blade and cloth settle after a cut | Ponytail, skirt flaps, chain on Chain Snare |
| Overlapping action | Parts move at different rates by mass and distance from the core | Shoulder leads, hand lags, blade lags more | Offset arm and blade keys by 1-3 frames [I] |
| Slow in / slow out | Motion eases at the ends | Fast middle, soft ends | Dash moves like Emberstep |
| Timing and spacing | Frame count and gaps between poses | Fast hits = tight spacing | Twin Fang vs Cinder Cyclone feel |
| Staging and silhouette | One clear readable shape | Blades off the body outline | Same rule as the hero portrait research |
Follow-through is usually added after the main body motion is done [S: course page], so do it last.

## 4. Anatomy of a move (game side)
- Three parts: anticipation (lead-up), apex (the frames where the hit is meant to land), recoil/recovery (return to a ready pose) [S: gameanim.com]. Fighting-game vocabulary calls these startup, active and recovery.
- One analysed commercial example: about 6-7 frames of anticipation, about 10 frames of swing, about 5 frames with an active hit area, then the rest was follow-through and recovery, and the move felt sluggish because movement input could not cancel the tail. The suggested fix was an input flag that cancels the animation into movement once a chosen frame has passed [S: Aztez analysis; one game's frame counts, treat as an example not a rule].
- Short anticipation makes pick-up-and-play feel; some deliberate sluggishness gives weight. Pick the dose per move, not per game [S: gameanim.com].
- Cancelling is polarising in online play: players argue it creates unfair advantages and ties into connection delay [S, player opinion: forum threads]. [I] Flag if online play is ever planned: cancel rules must be decided before the move data grows.
- For Warrior Orange: every move row in moves.json should record startup, active, recovery frames plus a "cancel from" frame. [I]

## 5. Flow between moves: transitions and blending in Godot
- AnimationTree offers a state machine (states joined by one-way transitions), blend trees, 2D blend spaces and one-shot nodes. Transition types include immediate (blend into the new state's start) and sync (switch immediately but seek to the old state's playback position) [S: Godot docs, 4.3 page].
- Root motion: pick a root bone as the root motion track and read the movement from the tree through the API [S: Godot docs].
- Good flow habits [I, partly S: gamedev.net]:
  - Blend over a short time (a few frames) between related poses; give attacks a "safe blend" window where cancelling looks clean.
  - Build run-attacks relative to the run cycle so the speed matches.
  - Drive locomotion blends from the character's real velocity, not from input, so knockback and slopes look right [weak source].
  - Use one-shot nodes for attacks and hit reactions layered over locomotion.
- Open question: your game currently plays moves through custom code (player_combat.gd) with own_clips. Whether to move to AnimationTree is a decision, not a given (see sections 6 and 15).

## 6. Locomotion approaches
| Approach | Idea | Cost | Verdict for now |
|---|---|---|---|
| State machine + blend spaces | Clips joined by rules and blended by speed/direction | $0, built into Godot | Use this |
| Motion matching | Every frame, search a large clip database for the best-fitting pose | Needs a big clean database, root motion on every clip, extra tooling; Godot has no built-in one that I found [NV] | Not now |
| Hybrid | Locomotion by database, combat by explicit states | Highest | Only if the game grows a large locomotion set |
Sources: Unreal docs describe motion matching as a query-based alternative to state machines; the Unity package FAQ says it needs root motion, wants diverse data, and does not handle IK itself; one blog recommends keeping combat as explicit states [S, last one weak]. A packaged learned-motion-matching asset covers basic locomotion only [S: marketplace listing].

## 7. Feet, IK and look-at
- Foot sliding happens when the speed the body moves does not match the stride in the clip. Fixes: match movement speed to the clip, scale playback with speed, or warp the stride. Unreal has a built-in stride-warp node whose scale is locomotion speed divided by root motion speed [S: Unreal docs]. I did not find an equivalent built-in node in Godot [NV].
- Godot 4.6 brought IK back: TwoBoneIK3D and SplineIK3D, a limit-angular-velocity modifier, deterministic results, all as skeleton modifiers that run in a set order; look-at arrived in 4.4 and the old SkeletonIK3D is deprecated [S: Godot article, 4.4 snapshot notes]. The standard pattern is clip drives the body, IK corrects the contact points [weak S: blog]. Your 4.7.2 is newer than these, so confirm the node names in the editor [NV].
- Use cases here: planting feet on uneven ground (the world has hills), head/eyes turning toward a target, and keeping hands on weapon grips.

## 8. Secondary motion (cloth, hair, chains)
- SpringBoneSimulator3D wiggles bone chains for hair, cloth and tails and eases back to the original pose; each joint has stiffness, drag and gravity; collision shapes are separate nodes; branched (Y-shaped) chains are unsupported; a scaled skeleton behaves badly [S: Godot class docs, "latest" version page; confirm it exists unchanged in 4.7.2, NV].
- This covers the open items on your list: ponytail and cloth spring bones. [I] The skirt thigh-weight problem from the portrait work is separate: spring bones will not fix thighs clipping through the skirt; weights will.
- Chains (Chain Snare) are better as a short bone chain with tuned drag than a full physics rope for now [I].

## 9. Hit feel (what makes the move feel like it connected)
- A study of player comments on impact feel found hit-stop, sound that matches the hit, and camera control to be the strongest features among 19 studied [S: University of Washington paper; my access was snippets only, NV on exact method].
- Hit-stop: briefly pause the fighters' animation on contact, not necessarily the whole world [S: one blog]. Your build already freezes only the fighters and targets, which matches.
- Common advice: one hit is several small responses at once (sound, spark, brief freeze, flash, small shake, number) [weak S]. Overuse hides real impacts and can make players ill [weak S, but consistent across sources]; shake should decay smoothly rather than jitter.
- Check on your own build: the handoff says about 7 frames of freeze. If those are animation frames at 24 fps that is about 290 ms; if they are game frames at 60 fps it is about 120 ms. Sources I found cite 50-100 ms for heavy hits [weak S]. Needs a look at the code before judging. [NV]
- Your Reduce Motion setting should scale or disable shake and flash. [I] Worth checking it does.

## 10. Reference and free animation sources (do not download yet)
| Source | Terms as reported | Notes |
|---|---|---|
| Quaternius Universal Animation Library | CC0, retargetable [S: guide site, NV on the original page] | Your game already imports with a UAL-style bone map, so retargeting is likely easy [I, from the handoff] |
| CMU motion capture database | Site statement quoted by a third party: free for research and commercial use, no reselling of the raw data [S] | Raw, needs cleanup |
| Mixamo | Royalty-free for commercial use under Adobe terms, but reports describe ambiguity and an unmaintained service [S, mixed] | Read current terms first |
| Rokoko free clips | Free clips OK commercially per a guide [S] | Browsed inside their app |
| SFU, some other sets | Research or non-commercial licenses [S] | Avoid for shipping |
| MoCap Online (paid) | Royalty-free commercial license, packs from about $19.99 [vendor claim] | Vendor is selling; reports of its competitors are biased |
Any download needs your yes first, with filename, source and size.

## 11. Blender polish workflow
- Graph Editor is the main tool: shape curves into soft S-shapes, check spacing (bigger gaps = faster), fix arcs with motion paths [S: tutorial, course pages].
- Order: key poses, then timing, then breakdowns (extra poses that define arcs), then overlap and offset, then polish; keep a copy at the breakdown stage [S: course pages].
- Offset keys on the forearm and blade by a frame or two for overlap [I].
- Euler filter cleans rotation flips [S: course page].
- A paid add-on (GraphKit) automates overlap, arcs and tween sliders; optional, not needed to start [S: store page].

## 12. Root motion vs in-place (flow angle)
- In-place is simpler to blend and manage on arbitrary ground; root motion makes attacks match the distance covered, and a common split is in-place locomotion with root motion for attacks [S, mixed: forum opinion and a mocap vendor, who is biased toward selling root-motion clips].
- Your plan (in-place now, root travel recorded) is the safe version of this. Lock-in: keep the recorded travel in a consistent place (per-move data), so it can be switched on without re-keying. [I]

## 13. Flow checklist for the 15-move set (use per move)
1. Silhouette reads with the blades off the body outline.
2. Weight visibly on one leg at the hit frame; hips and shoulders twisted against each other.
3. Hand arcs are smooth in motion paths; no spikes in the Graph Editor.
4. Forearm and blade lag the shoulder by a frame or two.
5. Ponytail and cloth keep moving 6-12 frames after the body stops (game-side spring bones).
6. A cancel frame exists after the hit; moving or dodging from there looks clean.
7. Start and end poses match the combat idle so any move can chain.
8. Feet do not slide at the move's travel speed.
9. Hit feel: sound, freeze, shake match the hit's strength; Reduce Motion respected.
10. Watched at game speed, from the in-game camera, not only the Blender view.

## 14. Cheap vs expensive
| Choice | Cheap | Expensive |
|---|---|---|
| Move polish | Hand-key with IK rig, Graph Editor, overlap offsets ($0) | Paid pack or captured data ($20+ per pack, custom capture much more) |
| Locomotion | Free CC0/CMU clips + blend space | Motion matching tooling and a large clean database |
| Cloth and hair | Spring bone chains | Full cloth simulation per character (heavy) |
| Hit feel | Small tuned preset table | Third-party impact packs (paid, and you lose control) |
| Reference | Filming yourself, your own photos | Hired performer or capture session |

## 15. Lock-ins and future-proofing
- Frame rate (24 vs 30 fps) is still undecided; every clip and every frame count depends on it. Decide before the 15-move set is finished.
- Move data: add startup/active/recovery/cancel fields now; it costs little and every future weapon and enemy reuses it.
- Shared skeleton: all clips use the same 65-bone skeleton, which makes retargeted free clips and future characters cheap. Keep that.
- Online play: server-checked hit timing and cancel rules need frame data in data files, not buried in animation events. Do not build networking now.
- Do not overbuild: skip motion matching, skip a full cloth simulator, skip a custom blend editor.

## 16. Pushback
- A lot of "natural" advice is for film-style animation. In play, a move that is gorgeous but takes half a second to recover feels broken. Judge each move by feel in the game first.
- Several web sources here are blog posts or auto-generated pages with confident numbers and no evidence. I used them for ideas only.
- Smoother is not always better: heavy moves need hold and snap; light moves need speed. Variety beats uniform polish.

## 17. Questions for Tyler
1. 24 or 30 fps?
2. Should cancelling be free (movement cancels the tail) or limited (only after the hit)?
3. Is online play likely? That decides how strict cancel rules need to be.
4. Want me to check how many frames the current hit-freeze really is?

## 18. Glossary (plain English)
- Anticipation: a small opposite move before the main one.
- Follow-through: parts that keep moving after the body stops.
- Overlapping action: parts that move at different speeds, so they lag one another.
- Arc: the curved path a limb or blade follows.
- Breakdown: an extra pose between key poses that shapes the path.
- Blend / blend space: mixing two or more clips by a value such as speed.
- State machine: a diagram of animation states joined by rules.
- Root motion: movement stored in the clip that moves the character.
- IK (inverse kinematics): the game places a hand or foot and the limb bends to reach it.
- Hit-stop: a brief freeze on contact.
- Cancel window: frames where the player may interrupt a move.
- Spring bone: a bone chain that wobbles with inertia.
- Foot sliding: feet skating because ground speed and stride do not match.
- Motion matching: picking each frame's pose by searching a clip database.

## 19. Sources (read as search results only; no links were followed or opened)
Quality: A = official docs or primary; B = reasonable secondary; C = weak (student blog, forum post, vendor, auto-generated page).
- A: Godot AnimationTree docs (docs.godotengine.org, animation_tree pages)
- A: Godot SpringBoneSimulator3D class docs (docs.godotengine.org)
- A: Godot article "Inverse kinematics returns to Godot 4.6" (godotengine.org)
- A: Unreal Engine docs: Motion Matching; AnimNode StrideWarping (dev.epicgames.com, docs.unrealengine.com)
- A: Motion Matching for Unity FAQ and animation guide (readthedocs)
- A: CMU Graphics Lab mocap statement as quoted on an itch.io listing (mocap.cs.cmu.edu quoted by rancidmilk.itch.io)
- B: gameanim.com, "responsiveness" overview
- B: gamedev.net, "The challenge of having both responsiveness and naturalness in game animation"
- B: Aztez devlog, "The Amalur Problem"
- B: University of Washington, "What Features Influence Impact Feel?" (snippets only)
- B: University course pages on weight shift and breakdowns (courses.cs.washington.edu)
- B: GDC Vault listing for Mariel Cartwright's Animation Bootcamp talk (talk itself not watched; abstract only)
- C: Creative Bloq-derived and student 12-principles summaries (several university blogs)
- C: cg-wire follow-through article; BMCC course page
- C: Elder Scrolls Online forum threads (player opinion)
- C: Game feel articles (wayline.io, dev.to, eastondev, uhiyama-lab, claudeskills.info, playbooks.com skill pages)
- C: Mocap vendor pages (mocaponline.com) and guide site (cinevva) for licence summaries
- C: strayspark.studio blogs, claudepluginhub and skillselion pages
- C: Blender tutorial (animost.com), GraphKit store page (superhivemarket.com)

Not checked: Quaternius's own license page, Adobe's current Mixamo terms, whether SpringBoneSimulator3D and the IK nodes behave identically in 4.7.2, and every figure marked NV.

Neutrality and leak scan: clean. Game-building words only; no old-project words, secrets, addresses or key names. Quoted text is limited to paraphrase; no pasted source passages.
