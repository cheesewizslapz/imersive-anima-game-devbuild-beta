# Study the anime, then film yourself

**The best-supported, cheapest route is to treat anime and movie scenes as private study material only, then build your own animation from your own recorded performance (phone video) and hand-keyed poses in Blender, stepped "on twos" for the anime snap.** The notes found no evidence that video-to-motion AI works on anime footage; the only related data point is that off-the-shelf pose finders lost accuracy on drawn characters, and the vendor guides read want a single, full-body, static-camera, uncut shot, which anime scenes rarely provide ([arXiv 2108.01819](https://ar5iv.labs.arxiv.org/html/2108.01819); [Uthana comparison](https://uthana.com/resources/best-ai-motion-capture-tools)). "Expect poor results" is therefore an inference, not a tested finding. The look itself comes mostly from timing and posing choices (held poses, no smooth in-betweening, exaggerated proportions), not from realistic motion data ([Motomura GDC 2015 transcript](https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20Ball%20FighterZ.en.dfxp)), so extracting realism from footage solves the wrong problem. On the legal side, copying frames, tracing or extracting data from commercial footage is the risky end, and uploading it to a cloud mocap tool can mean warranting rights you do not have. This is general information, not legal advice. The first experiment costs nothing: one jab or sword slash, filmed on your phone, posed in Blender, exported as GLB, and played in Godot with a hit event.

## How to read this report

Statements with a link are **sourced facts** from the research notes. Anything tagged **(Inference)** is the report's judgement; cost labels (cheap/medium/expensive) are the report's estimates. Several official pages (Godot 4.7 docs, Blender manual) returned only navigation text, so some details come from mirrors, forums or vendor guides; those are flagged. Tools are **candidates only, not install recommendations**.

| Term | Plain English |
|---|---|
| Rig / skeleton | The bone structure inside a 3D character that you pose to animate it |
| Rest pose / T-pose | The pose the skeleton is built in; T-pose has arms straight out. Retargeting assumes both sides agree on it |
| Hitbox / hurtbox | Invisible shapes: a hitbox is the zone that deals damage, a hurtbox is the zone that can be hit |
| Deform bones | The bones that actually move the mesh; control and helper bones are left out of the game export |
| Baking | Turning live-calculated animation (modifiers, constraints) into plain keyframes; it overwrites the live setup |
| SMPL | A standard body model used by many research motion tools; its licence limits commercial use |
| CC0 / NC | CC0 means public domain, free for any use; NC (non-commercial) means no commercial use |
| Retargeting | Re-fitting an animation made for one skeleton onto another ([Godot docs mirror](https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt)) |
| IK | Inverse kinematics: you place a hand or foot and the arm or leg bends to follow |
| Root motion | The animation itself moves the character forward; the alternative is "in-place" with code doing the moving |
| BVH / FBX / GLB | Animation and model file types. BVH is motion only; FBX is the common studio format; GLB is the single-file glTF Godot reads well |
| NLA | Blender's Nonlinear Animation editor: clips stacked like a video timeline |
| Hit-stop | A brief freeze of attacker and defender when a hit lands, so it feels heavy |
| On twos | One new pose every second frame, the traditional anime pace |
| Mocap | Motion capture: recording real human movement as animation data |

## Menu of workflows and tools

### Core workflows

| Workflow | Plain English | Cost (estimate) | Anime quality | Free/paid | Main risks |
|---|---|---|---|---|---|
| **Reference + hand-keyed in Blender** | Play a video beside Blender, pose 5-8 key poses yourself, add in-betweens, step on twos | Cheap (your time) | Highest: matches how Arc System Works hand-posed Xrd/FighterZ | Free | Slow; video-in-viewport steps unverified (see Gaps) |
| **Self-recorded phone video as reference** | Film yourself doing the move, use it as the pose guide | Cheap | High | Free | Needs space and a decent clip; you must fix it by hand |
| **Self-recorded video through AI mocap** | Upload your clip to a tool that outputs bones | Cheap to medium | Unproven for stylised poses; needs hand exaggeration | Free tiers, then paid | Cleanup time; vendor terms |
| **Asset packs / licensed libraries** | Retarget ready-made clips for walking, idle, etc. | Cheap | Low for attacks, fine for locomotion (Inference) | Free to cheap | Licence details; most clips look "realistic" |
| **AI on commercial anime footage** | Feed a scene to a video-to-motion tool | Looks cheap, hidden cost high | Unverified, likely poor (Inference) | Varies | Legal and terms exposure; see below |

The Blender stepped-animation technique has two sourced variants: push the finished animation into an NLA strip and add a Stepped Interpolation modifier, which affects every channel and stays editable ([Noggi](https://noggi.substack.com/p/tips-to-supercharge-your-3d-anime)); or add Stepped F-Curve modifiers per curve and bake to twos only at final polish, because baking is destructive ([Blender DevTalk](https://devtalk.blender.org/t/action-baking-to-support-animating-on-2s/17912)). A free GPL add-on, Stop Motion Style Animator, holds poses on set intervals without deleting keys, but it targets claymation looks, not specifically anime ([Blender Extensions](https://extensions.blender.org/add-ons/stop-motion-style-animator/)). Blender 5.0 also made Copy Global Transform built-in, useful for pinning a sword hand to a prop ([Blender 5.0 notes](https://developer.blender.org/docs/release_notes/5.0/animation_rigging/)).

### Video-to-motion AI and markerless mocap (candidates)

Prices are as read on the notes' pages and may have changed.

| Tool | Cost | Output | Notes and risks |
|---|---|---|---|
| DeepMotion Animate 3D | Free 60 s/month, **personal non-commercial only** ([Toolradar](https://toolradar.com/tools/deepmotion/pricing)) | FBX, BVH, MP4, GLB for custom characters ([Uthana](https://uthana.com/resources/best-ai-motion-capture-tools)) | Terms: it claims ownership of generated animations and licenses them to you; paid plans bar retargeting animations to another character and selling them ([terms](https://www.deepmotion.com/terms-of-use)) |
| Rokoko Video (Vision 3.0) | Free 30 s/month, FBX only; Basic from $10/mo annual adds BVH and retargeting ([Rokoko](https://www.rokoko.com/products/video)) | FBX, BVH | Occlusion and out-of-frame limbs track poorly; single performer |
| Plask | Free 15 s/day; $18/mo annual for 10 min ([pricing](https://plask.ai/pricing)) | FBX, GLB, BVH | Terms grant a perpetual, irrevocable, sublicensable licence to your uploads and processing "through machine learning" ([terms](https://plask.ai/docs/100002)) |
| Move One (iPhone) | $18/mo for 60 credits; free 30 one-time credits ([Move AI](https://docs.move.ai/knowledge/move-one-pricing)) | Not stated | Terms unread |
| Uthana Video-to-Motion | $0.05 per input second, no subscription ([Uthana](https://uthana.com/resources/best-ai-motion-capture-tools)) | FBX, GLB, BVH | Vendor-authored comparison; wants one performer, static camera, one shot |
| Meshcapade MoCapade | Pricing not stated ([Meshcapade](https://meshcapade.com/animation)) | FBX, GLB | Built on SMPL |
| QuickMagic, Cartwheel | $14.90/mo; $0.05/credit extra ([Uthana](https://uthana.com/resources/best-ai-motion-capture-tools)) | FBX/BVH | Terms unread |
| FreeMoCap (open source) | Free, AGPL; 2-4 webcams plus calibration ([Menon Lab](https://themenonlab.blog/blog/freemocap-open-source-motion-capture)) | BVH, CSV, Blender | Setup effort; not real time |
| WHAM, GVHMR pipelines (open source) | Free, GPU needed; WHAM code is "for research purposes" ([arXiv](https://arxiv.org/html/2312.07531v2)) | SMPL parameters | SMPL-X licence covers non-commercial research, education or artistic projects; commercial use needs a separate licence ([SMPL-X](https://smpl-x.is.tue.mpg.de/modellicense.html)) |
| Rokoko Create (text to motion) | Free; Studio Starter up to five FBX clips/month ([CG Channel](https://www.cgchannel.com/2026/04/rokoko-create-generates-full-body-animations-for-free/)) | FBX | Ownership terms not stated; AI output copyright unsettled |

**Cost ranking (Inference):** free tiers cover a few test clips; real use hits paywalls fast. Pay-as-you-go ($0.05/s) is likely cheapest for small amounts, and open-source is free but carries licensing friction. **Expect every AI result to need hand cleanup**: foot sliding, jitter, root drift and pops are the documented failure checks ([Uthana](https://uthana.com/resources/best-ai-motion-capture-tools)), with fixes such as holding feet on low-velocity frames, Smooth Keys (which dulls fast moves if overused) and Clean Keyframes ([Mocap Online](https://mocaponline.com/blogs/mocap-news/blender-motion-capture-guide)).

### Asset packs and libraries

| Source | Terms as read | Caveat |
|---|---|---|
| Quaternius Universal Animation Library | CC0, commercial OK; universal humanoid rig for Godot ([Quaternius](https://quaternius.com/packs/universalanimationlibrary.html)) | .blend tier is paid |
| Kenney | CC0 on the Platformer Kit page; commercial wording not explicit ([Kenney](https://kenney.nl/assets/platformer-kit)) | Verify per pack |
| Mixamo | Free for commercial games; no raw redistribution; no ML training ([Adobe FAQ, 2022](https://community.adobe.com/questions-696/mixamo-faq-licensing-royalties-ownership-eula-and-tos-589400)) | A third party reads Adobe terms more narrowly ([MocapOnline](https://mocaponline.com/blogs/mocap-news/free-motion-capture-animations-guide)); unresolved |
| CMU mocap database | "No license fee" ([MocapOnline](https://mocaponline.com/blogs/mocap-news/free-motion-capture-animations-guide)); CMU says "free motions which you can download and use" ([CMU](http://mocap.cs.cmu.edu/info.php)) | No formal licence text found; save the page at download |
| Rokoko free library | "Licensed for use in commercial projects" (2020) ([CG Channel](https://www.cgchannel.com/2020/03/get-150-free-mocap-moves-from-rokokos-motion-library)) | Redistribution not stated |
| Fab | Usable beyond Unreal; no resale of assets alone ([Fab CLA](https://www.fab.com/cla)) | Check pre-Fab purchases |

**Fit (Inference):** these shine for walk, run, idle, jump and hit reactions. They rarely give exaggerated anime attack poses, so the signature moves are the part to hand-key.

### Rigging and retargeting aids (candidates)

| Aid | What it does | Cost | Notes |
|---|---|---|---|
| Rigify | Control-rig generator bundled with Blender | Free | Many control bones; export deform bones only ([Cinevva](https://app.cinevva.com/guides/blender-5-for-game-artists)) |
| Auto-Rig Pro | Rig, remap and export tool | Lite $25, Full $50 ([Superhive](https://superhivemarket.com/products/auto-rig-pro)) | Page claims Godot compliance but names only Unreal/Unity under Full |
| Game Rig Tools | Extracts a deform rig, bulk-bakes actions | Not stated | Godot listed ([docs](https://game-rig-tools-documentation.readthedocs.io/en/latest/pages/Addon_Overview.html)) |
| Godot BoneMap + SkeletonProfileHumanoid | Maps your bones to a standard humanoid so animations are shared | Free | Assumes T-pose, facing +Z, English bone names ([docs mirror](https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt)) |
| Cascadeur | Free version suggested by one forum poster | Unverified | Licence unchecked ([forum](https://forum.godotengine.org/t/3d-character-animation-workflow/105583)) |

Godot cannot share animations between skeletons just by matching bone names, because tracks are stored as bone paths with their own rest transforms; retargeting is the fix ([docs mirror](https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt)). A community Mixamo workflow reported it "will work with nearly any animation, so long as the skeletons are similar" and struggles with custom skeletons ([forum](https://forum.godotengine.org/t/3d-character-animation-workflow/105583)); that is one user's report.

### Anime-timing techniques

| Technique | Sourced detail | Cost (estimate) |
|---|---|---|
| Stepped/held poses | Arc System Works used "stepped keys" and "held keys", declined computer interpolation, and treated each pose "as a still drawing" ([Motomura](https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20Ball%20FighterZ.en.dfxp)) | Cheap; biggest payoff |
| Exaggerated proportions and perspective | Deliberate warping "for emphasis" (same transcript) | Cheap tech, costs animator time |
| Toon ramp, coloured shadows, rim light | Two or three tones, coloured not black shadows ([Inven Global](https://www.invenglobal.com/articles/22927/natural-toon-shading-techniques-from-a-dungeon-fighter-technical-artist-at-neople)); Godot ramp-shader example ([Godot Shaders](https://godotshaders.com/?p=2477)) | Cheap |
| Hit-stop | Both fighters freeze on contact; stronger hits freeze longer with a cap; hurtboxes stay fixed during the freeze ([Source Gaming](https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/)); SF2's roughly 10-frame freeze is the only figure given ([Critpoints](https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/)) | Cheap |
| Impact frames | Short flash sprite or post-process (inversion, contrast, radial shockwave); community forum source ([Realtime VFX](https://realtimevfx.com/t/easy-impact-frames-for-unreal-engine-and-unity/30252)) | Cheap to medium |
| Hit sparks, speed lines | Animated 2D textures (Motomura transcript) | Cheap |
| Smear frames | Only a vague mention of "stretched-out solid shapes" in Xrd; no implementation source | Unknown |
| Camera shake | No citable source | Unknown |

**(Inference)** Freezing the AnimationPlayer's speed for N frames on both characters gives hit-stop; a 1-4 frame full-screen overlay gives an impact frame. Keep gameplay event timing on a fixed frame grid so events do not land between held poses.

### How animation plugs into action gameplay

Treat each attack as a timeline: **startup** (wind-up), **active** (hitbox live), **recovery** (cooldown), with a **cancel window** after which another action may interrupt. These definitions are general knowledge; no vocabulary source was retrieved. The sourced parts: cancel windows can be pre-hit, post-hit or any time, and the choice shapes feel ([Game Developer](https://www.gamedeveloper.com/pc/combat-canceled-i-god-of-war-i-action-game-design)); an input buffer stores a command until a window opens ([same](https://www.gamedeveloper.com/pc/combat-canceled-i-god-of-war-i-action-game-design)); Godot method-call tracks on AnimationPlayer fire functions at a frame, so keep them small and heavy logic out ([uhiyama-lab](https://uhiyama-lab.com/en/notes/godot/animation-player-advanced/)); and an interrupted attack never reaches its "hitbox off" track, so disable the hitbox in code when entering knockback ([Godot Forum](https://forum.godotengine.org/t/how-to-solve-the-problem-that-the-attack-box-is-not-destroyed-when-the-characters-attack-animation-is-interrupted-by-being-hit/128490)). Root motion in Godot uses AnimationTree's Root Motion Track and returns zero if the track is not a 3D position track ([Godot Forum](https://forum.godotengine.org/t/how-to-use-root-motion-to-make-a-3d-character-move-in-godot-4/1489)).

**(Inference)** Keep a small table per move (startup/active/recovery frames, damage, hit-stop frames, cancel-from frame, buffer window) and let the clip carry only the events, so tuning never needs re-keying. Cross-reference: the earlier report "Always something to do activity ideas" (Menu 4, combat variety) covers how many distinct moves or enemies you may want; each extra move multiplies animation work, which is why hand-keying fewer, stronger moves is the sensible budget.

Motion matching (picking mocap poses per frame, as in Ubisoft Toronto's For Honor lineage) needs large mocap libraries ([GameAnim](https://www.gameanim.com/?p=14043)); Guilty Gear Strive's animation is "handcrafted by specialists" ([Unreal Engine](https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay)). **(Inference)** A solo dev should skip motion matching; use library clips for locomotion and hand-key attacks.

## Where the "record scenes to recreate their animations" idea is weak

1. **It optimises the wrong thing.** Anime motion is often deliberately unrealistic and sparse (few drawings, long holds, distorted anatomy). Tools solve for realistic human motion. A 3D result from a clip would need exaggeration and re-timing by hand anyway (Inference).
2. **The tools' own input rules exclude anime scenes.** One visible performer, full body, static camera, single shot, little occlusion ([Uthana](https://uthana.com/resources/best-ai-motion-capture-tools)). Cuts, camera moves and smears break all of those (Inference). Illustration-trained pose models beat off-the-shelf ones on pose-accuracy scores (OKS@50, higher is better: 0.8982 vs 0.4922 and 0.7584) because drawn proportions "deviate widely from the standard human form" ([arXiv](https://ar5iv.labs.arxiv.org/html/2108.01819)); those were 2D still-image results, not 3D video.
3. **The legal and terms exposure is highest on exactly this path** (below).
4. **It does not give you a style of your own.** Copied sequences make a recognisable derivative; original moves with your own timing are far less likely to (Inference).

**Better route:** use scenes to study timing, silhouette and pose logic through notes and thumbnail sketches; then film yourself or an acting friend doing a generic version, and hand-key the exaggeration. You own the performance, avoid uploading third-party footage, and get the held-pose look that characterises much anime and Arc System Works' 3D fighters.

## A cheapest-first ladder, with a one-move first experiment

### The ladder (Inference; mostly synthesis from sourced parts)

| Rung | What | Cost | Unlocks |
|---|---|---|---|
| 1 | Own phone reference + hand-keyed + stepped, free Blender rig | Free | Proves the full loop |
| 2 | Add toon shading, hit-stop, hit spark, one impact frame | Free | The anime feel in-game |
| 3 | Library clips (Quaternius first) retargeted for locomotion | Free | Idle/walk/run without keying |
| 4 | One free AI-mocap tier on your own footage, only if hand-posing is the bottleneck | Free, then ~$10-18/mo | Faster blocking; expect cleanup |
| 5 | Paid rig tool (Auto-Rig Pro $25-50) if rigging or retargeting becomes the pain | Medium | Smoother remapping and export |
| 6 | Commission hero moves; get assignment in writing | Expensive | Polish |

### First experiment: one jab or sword slash

1. **Fix the skeleton first.** One humanoid with standard bone names, T-pose rest, transforms applied, 1 unit = 1 metre. *Check:* Godot's BoneMap auto-maps with no magenta (wrongly mapped) bones ([docs mirror](https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt)).
2. **Film yourself for 10 seconds,** side and front, on a phone. Pick 5 key poses.
3. **Pose in Blender** at 24 or 30 fps: keys, then 2-3 breakdowns, hold the impact pose 2-4 frames, exaggerate the extremes, then step on twos via the NLA modifier or a constant-key bake. *Check:* the pose read at a glance in a still frame.
4. **Name it as its own single-slot action,** `Sword_Slash_01`, and export one GLB with deform bones only, +Y up, no Draco, Actions mode ([Cinevva checklist](https://app.cinevva.com/guides/blender-to-godot-export-checklist), a vendor guide). *Check:* no drifting limbs, correct scale.
5. **Import to Godot** as an AnimationLibrary with FPS matching Blender. *Check:* duration equals Blender's, no hand or foot pop.
6. **Add a method-track event at the hit frame** (hitbox on), and one to turn it off, plus a hit-stop freeze and a spark. Keep it in place (no root motion). *Check:* interrupt the slash mid-swing; the hitbox must switch off by code.
7. **Keep a dated inspiration log** (what you studied, not what you copied).

### Staged expansion (Inference)
Second move and an idle loop (add the root-motion decision), a second character through the same BoneMap to test reuse, AnimationTree blending, then optional paid tools or asset packs.

## Lock-ins, rebuild risks and when to prepare

| Decision | Why it locks | Prepare now or later? |
|---|---|---|
| Skeleton hierarchy and bone names | Retargeting, BoneMap and any pack depend on them | **Now** (cheap: a day) |
| Rest pose (T vs A) and bone orientation | Godot's humanoid profile assumes T-pose; Blender glTFs carry an "Edit Bone Orientation" rotation ([docs mirror](https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt)) | **Now** |
| Scale and units | 1 unit = 1 m; centimetre setups export 100x large ([Cinevva](https://app.cinevva.com/guides/blender-to-godot-export-checklist)) | **Now** |
| Root bone vs Hips; in-place vs root motion | Changes how every clip moves the character | Decide by the second move |
| Frame rate | Godot import FPS should match Blender; above 30 usually gains little per the checklist, though one vendor suggests 60 for fast fighting moves ([MoCap Online](https://mocaponline.com/blogs/mocap-news/motion-capture-godot-guide), vendor marketing) | Pick before keying; moderate cost later |
| Action names | Become animation names in code and trees | Convention now, cheap |
| Export settings | Deform-only, Actions vs NLA mode; Blender 4.4+ slotted actions change merging ([Cinevva](https://app.cinevva.com/guides/blender-5-for-game-artists)) | Test once now |
| Rigify head mesh parented to a control bone | Face drifted when exported deform-only ([forum](https://forum.godotengine.org/t/3d-drifting-bones/71654)) | Avoid now |

**Cheap to change later:** step size, timing, poses, which clips live in which library. **Keep it simple (Inference):** do not build a data-driven combo graph, motion matching or custom tooling yet; the Game Developer piece's roughly 4,000 cancel branches for God of War II shows how that balloons. Do not pre-buy a paid rig tool or design for a hypothetical second engine. Matching Mixamo-compatible humanoid bone names is the one cheap future-proofing step worth taking because it keeps retargeting open. **Future possibilities:** AI mocap may improve on stylised characters (no evidence yet), text-to-motion for placeholders, and a second playable character through the shared BoneMap.

## Legal, ethical and safety guardrails (general information, not legal advice)

**Jurisdictions differ, and the notes could not retrieve a government page** (the copyright.gov fair-use fetch errored and no CIPO page was retrieved); the Canadian points rely on a law-firm explainer, a university guide and a law-firm case note. Consult a lawyer before shipping anything borderline.

### Canadian points as sourced

| Point | Source |
|---|---|
| Fair dealing needs a listed purpose (research, private study, education, parody, satire, criticism, review, news reporting) **and** fairness; it is not the same as US fair use | [Substance Law](https://substancelaw.ca/what-is-fair-use/) |
| Six fairness factors (purpose, character, amount, alternatives, nature of work, market effect); no safe percentage | [Substance Law](https://substancelaw.ca/what-is-fair-use/); [Royal Roads](https://libguides.royalroads.ca/copyrightbasics/fairdealing) |
| Commercial use is not automatically excluded but may weigh against fairness; "no infringement intended" notes carry little weight | [Substance Law](https://substancelaw.ca/what-is-fair-use/) |
| Section 41.1 of the Copyright Act prohibits circumventing technological protection measures (digital locks); its listed exceptions do not include general fair dealing | [Justice Laws](https://laws-lois.justice.gc.ca/eng/acts/C-42/page-13.html) |
| Federal Court (Blacklock's, 2024 FC 829) held fair dealing can still apply where a lock is involved, but noted illegitimately obtained access may differ and did not address contract or terms-of-service remedies; a 2015 Ontario Small Claims decision went the other way | [Smart & Biggar](https://www.smartbiggar.ca/insights/publication/fair-dealing-may-override-prohibitions-on-technological-protection-measure-circumvention) |
| University "10% excerpt" rules are institutional teaching guidelines, not law | [Royal Roads](https://libguides.royalroads.ca/copyrightbasics/fairdealing) |

**(Inference)** Private study plausibly covers watching and taking notes. It is much weaker once derived animation ships in a commercial game, because market effect and "alternatives" (original or licensed mocap exists) weigh against. This is reasoning from the factors, not a ruling. Streaming-service terms and digital locks are a separate layer from copyright, so recording a protected stream carries independent risk; this report gives no method for getting around protections. Study only footage you may legitimately watch, using notes and sketches; otherwise skip it.

### Choreography and recognisable material
In the US, individual steps, short routines and ordinary or athletic movements are generally unprotected, while substantially developed routines by skilled performers may be protected; the Fortnite emote suits produced no merits ruling ([ABA](https://www.americanbar.org/groups/litigation/resources/newsletters/intellectual-property/copyright-lawsuits-over-choreography-against-creators-fortnite/)). Rules vary by country; the Hogan Lovells survey does not mention Canada ([Hogan Lovells](https://hlc.com/en/publications/its-complicated-fortnite-dances-again-and-copyright-protection-for-choreography-around-the-globe)). Legality of training AI on anime film frames was called "ambiguous" ([Pro Video Coalition](https://www.provideocoalition.com/live-action-to-anime-with-corridor-digital/)). No case law on reference footage to game animation, or on tracing, was found.

| Safer (Inference) | Riskier (Inference) |
|---|---|
| Original characters and moves | Recognisable characters, names or signature sequences |
| Watching and sketching timing notes | Tracing, rotoscoping or shipping frames |
| Your own recorded performance | Extracting motion data from commercial footage |
| Generic moves (jab, slash, dodge) | Reproducing a distinctive routine move-for-move |
| A dated inspiration log | Treating an "unattributed free anime animation" pack as clean |

### Cloud tool terms and data uploads
Only Plask's and DeepMotion's terms were read. Plask: you warrant you hold the rights to uploads and are solely responsible; the vendor gets a perpetual, irrevocable, sublicensable licence ([terms](https://plask.ai/docs/100002)). DeepMotion: you grant broad processing rights including machine learning, it owns the generated animations and licenses them to you ([terms](https://www.deepmotion.com/terms-of-use)). Terms for Rokoko, Move AI, Meshcapade, Uthana, QuickMagic, Cartwheel and Reallusion were not read. **(Inference)** Uploading commercial footage places a copy on a vendor's servers and requires a warranty you probably cannot honestly give, and a vendor cannot grant output rights you never had. Upload only your own footage, check each tool's current terms for training and deletion, and avoid SMPL-based open-source pipelines in a commercial game without a commercial licence and legal advice.

### Licensing checklist (Inference, synthesis; Cinevva practices [here](https://app.cinevva.com/guides/game-asset-licenses))
1. Commercial use allowed? Reject non-commercial (NC) licences.
2. Attribution needed? Keep a CREDITS file and per-asset log (name, URL, licence and version, date, author, edits).
3. Can you ship or publish raw files? Mixamo and Fab restrict this; a public Godot repo may breach it.
4. Engine limits? Fab allows other engines.
5. AI clauses: banned from ML training (Mixamo, Synty)? Does a cloud tool's licence cover commercial output?
6. ShareAlike terms on modified clips?
7. Provenance: can the seller prove they made it? Treat ripped or unattributed "anime" animations as risky.
8. No commercial footage in the capture pipeline.
9. Save the licence page or PDF at download time.
10. Lawyer review before launch for anything borderline.
11. Commissioned animators: get a written assignment or licence (general rule, unverified for Canada).

AI-generated motion may not be copyrightable and carries vendor terms ([terms.law](https://terms.law/FAQ/ai-tools/ai-generated-content-copyright-faq.html), secondary); hand-key on top for hero moves.

## What could not be verified (gaps)

| Gap | Effect |
|---|---|
| No test of any video-to-motion tool on anime or stylised footage; "expect poor results" is inference | Run your own small test on your own footage if curious |
| MediaPipe Blender add-ons, VIBE, 4D-Humans, MotionBERT, phone apps (other than Move One) not verified; Blendcap and Cascadeur Mocap (Alpha) found but not opened | Treat as unknown |
| Genshin, Honkai, Wuthering Waves, Blue Protocol animation pipelines: no usable detail (the Wuthering Waves interview had no animation or mocap content) | Do not assume how they split mocap and hand-keying |
| Smear frame and camera shake implementation: no source; CG Wire smear article unread | Prototype and test |
| Frame-rate and hold ratios for Strive and others; modern hit-stop counts | Only SF2's roughly 10 frames is sourced |
| Video as a reference in Blender: only the `BackgroundImage` API type was found, no UI steps ([Blender API](https://docs.blender.org/api/blender_python_api_current/bpy.types.BackgroundImage.html)) | Test in-app |
| Official Godot 4.7 and Blender manual pages returned only navigation text; import options, root motion and retargeting come from a 4.5 docs mirror, a class-reference mirror, forums and vendor guides | Names and defaults may differ in 4.7 ([4.7.1 notes](https://godotengine.org/article/maintenance-release-godot-4-7-1/) show no glTF fixes in the subset displayed) |
| Whether stepped modifiers survive glTF export; Blender 5.x sampling defaults; whether Godot's importer still lacks an NLA-tracks option | Test in the first experiment |
| Rig tools: Auto-Rig Pro latest version and Godot support by tier; Game Rig Tools licence; Cascadeur licence | Check pages |
| CMU, Kenney and Mixamo licence uncertainty (Mixamo FAQ from 2022; conflicting reading) | Save current terms |
| Unread terms for most cloud tools; data retention for all vendors | Read before uploading |
| Prices from third-party or vendor-authored comparisons may have changed | Re-check |
| US DMCA 1201, streaming-service terms, Japanese law and rights-holder enforcement not researched | Lawyer |
| Kotaku and Amara quotes were summarised by an intermediate tool | Re-verify before quoting |

## Conclusion

The research reframes the question: the expensive, risky part of "recreate scenes" is the extraction, while the cheaper, lower-risk part (studying timing and posing) is what mostly produces the anime feel. Because much of the feel lives in held poses, exaggeration and hit-stop, a solo developer's most valuable asset is a short, repeatable loop (reference, pose, step, export, event, hit-stop) proven on one move, not a bigger tool budget.

Two decisions deserve care now: fix the skeleton, rest pose, scale and naming before keying the first clip, and keep third-party footage out of any cloud or open-source pipeline. Everything else, including AI mocap, paid rigs and commissioned hero moves, can wait until a measured bottleneck justifies it.

## Questions to help you pick

1. Is the game mostly combat, or is combat one of several loops? (This sets how many hand-keyed moves you need.)
2. How many distinct attack moves do you need for the first playable, and are you willing to hand-key that many?
3. Are you comfortable filming yourself, or would you prefer a friend or a commissioned performer?
4. Do you want Mixamo-compatible bone names to keep pack retargeting open, or a fully custom rig?
5. Is 30 fps enough for you, or do you want 60 for fast moves?
6. Is it worth trying one free AI-mocap clip of your own footage to see whether it saves time, or would you rather skip AI entirely?
7. Will the game's repo or any mod support expose raw animation files, which would change which assets are safe?
8. Do you plan to sell commercially, so that Mixamo's current terms, SMPL licensing and cloud-tool commercial tiers must be checked first?

## Sources

- Motomura GDC 2015 transcript: https://amara.org/subtitles/bDmpkclvfB5I/en/1/download/The%20Animation%20of%20Guilty%20Gear%20Xrd%20%20Dragon%20Ball%20FighterZ.en.dfxp
- Kotaku breakdown: https://kotaku.com/breaking-down-the-animation-of-guilty-gear-and-dragonba-1836849279
- Unreal Engine Strive interview: https://www.unrealengine.com/developer-interviews/how-guilty-gear--strive--hits-an-ultra-combo-with-groundbreaking-visuals-and-gameplay
- Inven Global toon shading: https://www.invenglobal.com/articles/22927/natural-toon-shading-techniques-from-a-dungeon-fighter-technical-artist-at-neople
- Noggi, 3D anime tips: https://noggi.substack.com/p/tips-to-supercharge-your-3d-anime
- Blender DevTalk on twos: https://devtalk.blender.org/t/action-baking-to-support-animating-on-2s/17912
- Stop Motion Style Animator: https://extensions.blender.org/add-ons/stop-motion-style-animator/
- Blender 5.0 animation notes: https://developer.blender.org/docs/release_notes/5.0/animation_rigging/
- Blender API BackgroundImage: https://docs.blender.org/api/blender_python_api_current/bpy.types.BackgroundImage.html
- Realtime VFX impact frames: https://realtimevfx.com/t/easy-impact-frames-for-unreal-engine-and-unity/30252
- Source Gaming on hit-stop: https://sourcegaming.info/2015/11/11/thoughts-on-hitstop-sakurais-famitsu-column-vol-490-1/
- Critpoints hitstop: https://critpoints.net/2017/05/17/hitstophitfreezehitlaghitpausehitshit/
- Game Developer, Combat Canceled: https://www.gamedeveloper.com/pc/combat-canceled-i-god-of-war-i-action-game-design
- Godot Forum input buffer: https://forum.godotengine.org/t/where-to-start-when-making-an-input-buffer-system/141330
- uhiyama-lab AnimationPlayer: https://uhiyama-lab.com/en/notes/godot/animation-player-advanced/
- Godot Forum hitbox interrupted: https://forum.godotengine.org/t/how-to-solve-the-problem-that-the-attack-box-is-not-destroyed-when-the-characters-attack-animation-is-interrupted-by-being-hit/128490
- Godot Forum root motion: https://forum.godotengine.org/t/how-to-use-root-motion-to-make-a-3d-character-move-in-godot-4/1489
- Godot Forum character workflow: https://forum.godotengine.org/t/3d-character-animation-workflow/105583
- Godot Forum drifting bones: https://forum.godotengine.org/t/3d-drifting-bones/71654
- Godot retargeting docs (4.5 mirror): https://docs.godotengine.org/it/4.5/_sources/tutorials/assets_pipeline/retargeting_3d_skeletons.rst.txt
- Godot 4.7.1: https://godotengine.org/article/maintenance-release-godot-4-7-1/
- Godot Shaders toon: https://godotshaders.com/?p=2477
- GameAnim motion matching: https://www.gameanim.com/?p=14043
- Cinevva Blender to Godot checklist: https://app.cinevva.com/guides/blender-to-godot-export-checklist
- Cinevva Blender 5 guide: https://app.cinevva.com/guides/blender-5-for-game-artists
- Cinevva licences guide: https://app.cinevva.com/guides/game-asset-licenses
- MoCap Online Godot guide: https://mocaponline.com/blogs/mocap-news/motion-capture-godot-guide
- MoCap Online Blender guide: https://mocaponline.com/blogs/mocap-news/blender-motion-capture-guide
- MoCap Online free mocap guide: https://mocaponline.com/blogs/mocap-news/free-motion-capture-animations-guide
- Auto-Rig Pro: https://superhivemarket.com/products/auto-rig-pro
- Game Rig Tools: https://game-rig-tools-documentation.readthedocs.io/en/latest/pages/Addon_Overview.html
- Toolradar DeepMotion: https://toolradar.com/tools/deepmotion/pricing
- DeepMotion terms: https://www.deepmotion.com/terms-of-use
- Uthana comparison: https://uthana.com/resources/best-ai-motion-capture-tools
- Rokoko Video: https://www.rokoko.com/products/video
- Plask pricing: https://plask.ai/pricing
- Plask terms: https://plask.ai/docs/100002
- Move AI pricing: https://docs.move.ai/knowledge/move-one-pricing
- Meshcapade: https://meshcapade.com/animation
- FreeMoCap (Menon Lab): https://themenonlab.blog/blog/freemocap-open-source-motion-capture
- WHAM: https://arxiv.org/html/2312.07531v2
- SMPL-X licence: https://smpl-x.is.tue.mpg.de/modellicense.html
- Illustrated-character pose paper: https://ar5iv.labs.arxiv.org/html/2108.01819
- Rokoko Create: https://www.cgchannel.com/2026/04/rokoko-create-generates-full-body-animations-for-free/
- Rokoko free library: https://www.cgchannel.com/2020/03/get-150-free-mocap-moves-from-rokokos-motion-library
- Quaternius UAL: https://quaternius.com/packs/universalanimationlibrary.html
- Kenney Platformer Kit: https://kenney.nl/assets/platformer-kit
- Mixamo FAQ: https://community.adobe.com/questions-696/mixamo-faq-licensing-royalties-ownership-eula-and-tos-589400
- CMU mocap info: http://mocap.cs.cmu.edu/info.php
- Fab CLA: https://www.fab.com/cla
- Substance Law fair use: https://substancelaw.ca/what-is-fair-use/
- Royal Roads fair dealing: https://libguides.royalroads.ca/copyrightbasics/fairdealing
- Justice Laws Copyright Act: https://laws-lois.justice.gc.ca/eng/acts/C-42/page-13.html
- Smart & Biggar Blacklock's: https://www.smartbiggar.ca/insights/publication/fair-dealing-may-override-prohibitions-on-technological-protection-measure-circumvention
- ABA choreography: https://www.americanbar.org/groups/litigation/resources/newsletters/intellectual-property/copyright-lawsuits-over-choreography-against-creators-fortnite/
- Hogan Lovells: https://hlc.com/en/publications/its-complicated-fortnite-dances-again-and-copyright-protection-for-choreography-around-the-globe
- Pro Video Coalition: https://www.provideocoalition.com/live-action-to-anime-with-corridor-digital/
- terms.law AI content FAQ: https://terms.law/FAQ/ai-tools/ai-generated-content-copyright-faq.html
