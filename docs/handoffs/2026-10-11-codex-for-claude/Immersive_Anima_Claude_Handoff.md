# Immersive Anima — handoff for Claude

Prepared by Codex for Tyler, 11 October 2026. This consolidates the current conversation, recovered Anima Garage Workflow design discussions, avatar design notes, shared journal, and earlier project-document observations. It is a handoff of recovered decisions, not a claim that every conversation or the current game repository has been audited.

## Read this first: latest project direction

**Immersive Anima is the whole project. The garage is Tyler’s personal player hub. Different skills belong on different worlds.** Tyler explicitly reaffirmed this immediately before requesting this handoff. Older documents that concentrate all skill stations inside the garage must be interpreted in light of this newer direction.

Do not invent a finalized list of worlds, assign skills to named worlds, or assume the travel/progression system is already built. Those specifics were not established in the material recovered for this handoff. The portal gun is a confirmed character tool, but its precise connection to world selection still needs definition.

The overall ambition combines an immersive game, practical creative tools, learning, and research. The earlier project principle is **Learn / Use / Research**: teach a skill, let the player do useful work, and preserve findings and evidence. Apply that principle to the expanded world structure. The exact distribution of activities between hub and worlds is still to be specified.

“THE SYSTEM” is a component label within Anima, not a replacement name for the whole project.

## What Tyler wants from the collaboration

- Tyler, Codex, Claude, and eventually Echo share one growing body of project knowledge. Tyler calls this the “super trio” and wants the process to be creative, enjoyable, and progressively more capable.
- Tyler is a beginner who wants to watch the actual build, learn from it, and receive plain-language explanations and the assistant’s honest perspective.
- Use professional judgment within agreed direction. Do not keep restarting design decisions or asking permission for each routine step.
- When a genuine new design decision is needed, the earlier preferred format was one focused question with four clear choices, accepting combinations and free text.
- Return to the approved reference throughout modeling. Compare actual renders, not just whether a checklist of parts exists.
- Consult project documents and existing assets when relevant. Reuse working foundations before installing more tools or rebuilding everything.
- Prefer free/local tools and existing subscriptions; no paid generation budget was approved. Preserve quality while avoiding wasteful generations, repeated setup, and unnecessary tool calls.
- Be candid about what is finished, rough, failed, untested, or inaccessible.

## Shared journal and reusable inventory

The journal belongs to **everyone, across all builds, assets, tools, and skills in this project**. It is not only an avatar log and not only a journal for Echo. Contributors should append short attributed entries recording: what changed, evidence, what worked, what failed or remains uncertain, and a useful lesson/next step. Preserve history and add corrections instead of silently replacing earlier accounts.

Save every Blender asset, large or small, including useful experiments and rejected studies. Keep editable source files and organize reusable items/materials in Blender’s Asset Browser. Clear names, categories, previews, source paths, and status matter. Preserving assets in a checkpoint is not the same as verifying a complete Asset Browser library.

Creative Atlas is the wider project inventory. Tyler wants each card to show the actual asset, identify the project/source it came from, and preserve notes and review status. Earlier Atlas work added local GLB/glTF geometry previews and linked-model previews for scenes; these are basic previews, not full-fidelity game screenshots. Earlier snapshots reported 364 reference-image cards and 426 game-asset records; these are historical counts, not a current deduplicated inventory.

The asset workflow is: inspect the inventory → define purpose/reference/scale → create or adapt in Blender → save source and export → test scale, materials, collision and behavior in Godot → review → update the inventory with paths and evidence.

## Avatar: approved target

The approved Avatar V1 turnaround is the visual authority. Tyler repeatedly requested matching that character top to bottom as closely as possible, with the professional finish admired in games such as Destiny. That is a quality goal, not the current build’s achieved state.

**Identity and body:** An original, clearly nonhuman, medium-build alien field researcher with an edgy darker side. Black, partly translucent galaxy-amoeba body with lizard anatomy; luminous flecks/fluid glitter within readable dark forms. Floating cracked stone plates reveal teal/violet light. Medium flexible tail with a glowing tip and plates. Digitigrade legs and clawed toes; dexterous fingers with subtle claws.

**Face:** Narrow continuous skull and sleek short tapered lizard muzzle. Avoid the broad cow-like face of the rejected first attempt. Small faceted eyes; teal-green at rest, violet with portal power or darker mood. Low swept-back crystal ridges close to the skull, no hood. Asymmetric bioluminescent veins over face, neck and one exposed arm. The grin is hidden or a fine seam at rest, spreading wide with irregular hooked kraken-like teeth; both jaws should flex. “Joker-like,” “Venom-like,” and the cosmic Ben 10 reference describe inspiration, not a request to copy those characters’ exact designs.

**Clothes and crystals:** Ankle-length asymmetric researcher cloak, left panel longer, split ivory and charcoal, restrained muted-gold hardware. Layered but mobile, showing some alien anatomy. Dark-glass broken shards with violet edges drift gently nearby. Keep the chest uncluttered except for one faceted crystal core, synchronized with the shards and responsive to mood within the teal-violet palette.

**Builder’s gauntlet:** Earlier choices established a slim modular wrist/arm tool, with swappable parts, separate from the portal gun. Reconcile its placement with the approved turnaround before adding bulk or redesigning the silhouette.

**Portal gun:** A drawable hip-carried tool usable with either hand, dark cracked casing, teal lenses, violet core, and living portal liquid. Desired effect: liquid swirls in its chamber and flows into a ribbon tracing the portal ring. The final gameplay implementation is outstanding.

**Living waist symbiote:** Separate from Echo. Wet-gloss black with violet-blue highlights; small dark eyes that catch reactive glints; expressive shark-like mouth. Mysterious/reactive personality with some variation, but dependable gun delivery. On portal-gun input its subtle resting mouth opens dramatically, it gives a glow cue, extends an arm that reshapes into a gripping hand, passes the gun, then flows back around the waist. This behavior is designed, not animated yet.

## Echo and the next builds

Echo is the separate future companion. Do not merge Echo with the waist holster. Tyler wants the shared journal and accumulated knowledge to be useful when Echo is made. A final Echo model, behavior architecture, personality specification, and learning/memory implementation are not confirmed here.

Current priority is the reference-matched avatar. Gear, Echo, and the garage follow; Tyler described these as the next possibilities rather than a fully scheduled production plan.

Earlier project documents propose companion/brain-tree growth tied to real events, and separation between simulated AI Forge/Evolution Lab results and real companion growth. Treat those as inherited design principles to reconcile with the latest architecture, not verified functioning systems.

## Wider building and game principles

- Builder Mode ambition: every visible game object can be moved, edited and swapped. Author modular named parts with sensible attachment points.
- Realistic physics and destructible objects are future ambitions, not completed features of this avatar.
- Reusable assembled/exploded-object animation was discussed in the toolchain chat: separate parts that hover/disassemble and return to saved assembled transforms. It is a reusable-system idea, not a completed feature established here.
- Keep real activity distinguishable from demonstrations: label unwired displays DEMO and stale data as stale. Preserve evidence and make upgrades reversible; skill improvements should not silently expand permissions.
- Earlier garage palette: porcelain white, graphite, warm wood and amber work lights, sparse teal/cyan technology, emerald biology, warm gold and rare violet. This is inherited environment guidance; it does not supersede the avatar turnaround or finalize every future world’s palette.
- Earlier garage prototypes included a mezzanine, test bay, portal, forge, heart tree and many stations. Those are historical prototype features. They do not prove that the new hub-and-worlds layout has been implemented.

## Actual avatar state — important limitations

The newest confirmed editable checkpoint is **Anima_V1_08_Reference_Pass.blend**, with **Anima_V1_08_Reference_Pass.png** as its rendered preview. Both files were checked on disk for this handoff. It includes a darker galaxy body, shorter neck, smaller eyes, continuous mineral snout/fissures and revised collar/shoulders.

It remains an unfinished static procedural interpretation, substantially simpler than the reference. Production sculpt quality, deformation topology, UV/bakes, body/facial rig, cloak/tail controls, symbiote handoff animation and current-model Godot import validation are outstanding. Do not call it an exact copy, final character or game-ready asset.

Earlier anatomy/outfit/assembly/refinement checkpoints and recovery scripts are retained. The intended checkpoint **Anima_V1_07_Asset_Library.blend was not successfully saved**. A catalog-definition file exists, but complete asset marking/library organization has not been verified.

An older Avatar_V1_Blockout GLB exists in the original reference folder; it belongs to the rejected early blockout and is not a finished export of checkpoint 08.

## Tools and current connection status

Core workflow: Blender for editable 3D assets; Godot for the game and runtime behavior/effects; GLB/glTF for tested interchange. Earlier project documents specified Godot 4.7 Forward+; verify the current repository and engine before importing. The observed Blender installation was 5.2.2 LTS.

Tyler reported an MSI Katana 17 with RTX 4060 / 8 GB VRAM. Related work reported 16 GB system RAM and memory pressure. These guide conservative workloads; do not claim a fresh hardware benchmark here. ComfyUI/FLUX workflow work occurred in a separate chat and a test generation was reported successful. The broader tool list includes Krita, Photopea, Resolve/Fusion, CapCut, OBS and audio tools; being listed does not prove every integration is installed or working.

The Blender MCP originally worked locally at localhost:9876, with safe mode enabled, telemetry disabled and optional online integrations off. It later disconnected. The Blender panel showed a listener, but the assistant bridge still reported not connected. A shell socket diagnostic was denied by the environment. The root cause remains unresolved.

The duplicate older Blender window was closed after inspection. The last observed remaining window held checkpoint 05, while checkpoint 08 was saved separately; inspect the live scene and unsaved changes before loading anything. A startup SSL logging issue was avoided for one process by clearing its SSLKEYLOGFILE environment value. No broad security-setting change was made.

The user wants Blender’s own interface optimized and the build visible. Some preview simplification was applied earlier, but no measured hardware-specific performance improvement was established. Click/screenshot interaction and connection failures slowed work; faster automation alone will not fix artistic likeness. Prefer small reviewable operations, save before library/origin changes, and inspect real renders early.

The requested 2:15 scheduled continuation was deleted by Tyler, who explicitly said to forget it. Do not recreate that task.

## Files to give Claude or open locally

Local paths below are source locations, not cloud links. A Claude session without local file access needs the corresponding files attached.

- Current project outputs: `%USERPROFILE%\Documents\Codex\2026-10-10\immersive-anima-avatar\outputs`
- Latest editable model: `Anima_V1_08_Reference_Pass.blend` in that folder.
- Latest render: `Anima_V1_08_Reference_Pass.png` in that folder.
- Shared journal: `Project_Journal.md` in that folder.
- Current restart notes: `RESUME.md` in that folder.
- Approved turnaround: `%USERPROFILE%\Documents\Codex\2026-10-09\realtime-voice-chat\outputs\avatar-v1\Avatar_V1_Turnaround_Concept.png`
- Original design notes and prompt: `Avatar_V1_Design_Notes.md` and `Avatar_V1_Master_Prompt.md` beside that turnaround. Their older production/scope instructions must be reconciled with this handoff and Tyler’s latest directions.
- Atlas package: `%USERPROFILE%\Documents\Codex\2026-10-09\realtime-voice-chat\outputs\Creative-Atlas-with-References.zip`
- Workflow documents: `ANIMA-GARAGE-PROJECT-WORKFLOW.md` and `ANIMA-GARAGE-ASSET-WORKFLOW.md` in that outputs folder’s `creative-atlas` subfolder.
- Former game repository: `%USERPROFILE%\OneDrive\Desktop\anima-garage-p0`. NEXT.md and README_P0.md were read earlier, but this path was not found in the latest check. Locate the current repository before assuming any build status, branch or file location.

## Suggested continuation for Claude

Start from the hub-and-worlds clarification. Preserve approved avatar choices and existing assets. Locate the current game repository and inspect its actual implementation before changing its architecture. Read the shared journal, open the approved turnaround and checkpoint-08 render together, and describe the largest visible mismatches honestly. Continue through a bounded, reviewable improvement with a saved checkpoint and an attributed journal entry. Do not rebrand experiments as completed systems or silently redesign the character.

Outstanding design questions include world names and skill mapping, what remains in the hub, travel/unlock/progression rules, Echo’s role and memory behavior, and the smallest playable hub-to-world experience. These are gaps to recover from Tyler’s other records or decide with him, not blanks to fill by pretending they were already agreed.
