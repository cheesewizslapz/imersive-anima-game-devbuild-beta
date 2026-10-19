# Anima's Visual Production Method

16 October 2026 · Proposed working process for all 3D game art

**Chosen direction:** Tyler selected anime-inspired art with clean forms, controlled cel shading, and expressive animation. **Scope:** mobs, bosses, characters, architecture, props, vegetation, animation, materials, shaders, VFX, and their appearance together in Godot.

The [research and sample audit](C:/LocalStudio/Docs/review/2026-10-16-Anime-3D-Art-Production-Research.md) explains the evidence and sources. This document makes the next work concrete. It is not a claim that new finished assets have already been built.

For construction steps and required deliverables by asset family, use the [Production-Ready 3D Asset Build Guide](C:/LocalStudio/Docs/review/2026-10-16-Production-Ready-3D-Asset-Build-Guide.md). Its procedures still need representative in-engine validation before being treated as proven project recipes.

## The change we need

Produce one small example Tyler likes, preserve the exact process that achieved it, and use it to guide the next asset. Judge the visible result throughout production. Increase quantity after the process produces repeatable quality.

The existing asset workflow already calls for references, source preservation, and in-game testing. Its missing practical layer is a clear anime visual target, controlled comparisons, specific failure diagnosis, and explicit evidence that modeling, shading, animation, and effects work together.

## 1. Establish the first benchmark

Use one ordinary creature before tackling the signature world bosses. A common mob exposes the production problems while remaining small enough to finish and reuse.

**Recommended test candidate: the existing ember_gator.** This is a workflow suggestion, not a new creature design approval. It has a current mesh, skin, and seven embedded clips, so the test can concentrate on form quality, toon presentation, animation refinement, and export consistency instead of creating every dependency at once. Reject it as a base if its anatomy or rig cannot support the selected visual target economically.

Include a small detached test ground with a rock, vegetation, and one simple prop. This is a visual test fixture, not further map construction. Use existing compatible assets where available. Add one representative signature effect only after the creature reads clearly with it disabled.

**Success looks like:** a short Godot clip showing the creature idle, move, turn, perform an action, react, and settle, with a close view and a normal gameplay view. Its pose, shadow shapes, lines, color, ground contact, and effect feel like one intended anime design. Tyler can judge the actual result without imagining what the final version might become.

## 2. Work in this order

| Step | Work | Evidence before continuing |
| --- | --- | --- |
| 1. Define | Intended identity, reference roles, closest/normal viewing distances, key forms, movement, asset source | One compact illustrated brief; unresolved views and requirements labeled |
| 2. Explore | A few genuinely different proportion/silhouette options in cheap forms | Comparable front/side/three-quarter/gameplay views; select a direction before detail |
| 3. Resolve form | Anatomy/construction, joints, face, major surfaces and attachments | Neutral material views and a few relevant deformation poses |
| 4. Test the look early | Toon material, source normals, shadow regions, outline and palette | Godot comparisons with outlines/effects on and off; rotate light and camera |
| 5. Prepare production mesh | Topology, UVs or intentional alternative data, normals, source organization | Clean export and known shader data requirements |
| 6. Finish materials | Authored color/shadow/highlight/detail controls suited to anime direction | Matched close/gameplay views under representative lighting |
| 7. Refine motion | Strong action poses, timing, weight, contact and transitions | Short clips at normal speed and slowed inspection |
| 8. Add effects | Primary action shape, contact cue, restrained secondary effects and fade | Animation/VFX/gameplay timing agrees; subject remains visible |
| 9. Test integration | Runtime overrides, scale, collision needs, LOD, populations, lighting, performance | Godot test evidence and limitations recorded |
| 10. Accept and reuse | Tyler's visual feedback; preserve sources, settings, captures and reusable parts | Clear acceptance for intended use; prove transfer on a second related asset |

The steps loop. Early deformation and look tests prevent expensive late surprises. They are working review points, not a demand for permission after every technical operation. Bring Tyler concrete alternatives when a visible design decision needs his taste; handle routine reversible production work within the authorized task.

## 3. First creature brief, ready to use

```text
Asset: ember_gator benchmark candidate
Status: production test proposal; current game source unchanged
Purpose: prove a reusable anime creature pipeline in Godot

Preserve for initial comparison:
- Recognizable quadruped/reptile identity, existing source as baseline
- Existing source files and ability to compare before/after
- Gameplay and story facts until separately changed

Visual target:
- Clean, deliberate head/jaw and body forms
- Credible limb attachments, feet, tail and movement
- Readable hierarchy of large shapes and selected dorsal details
- Controlled light/shadow regions and stable, restrained outlines
- Color accents chosen for identity rather than maximum saturation

References to resolve before detailed remodeling:
- One primary proportion/anatomy reference
- One primary anime-rendering reference
- One movement reference that demonstrates weight and contact
- One gameplay-distance target image

Proof sequence:
- Neutral shape turnaround
- Toon turntable with moving camera and light
- Idle -> travel -> turn -> signature action -> recovery
- One contact/reaction and defeat/reset check as appropriate
- One representative effect, compared enabled/disabled
- Normal gameplay view with environment and a small creature cluster

Data contract:
- Source normals and shader inputs explicitly identified
- UVs/maps where needed; intentional vertex/palette route otherwise
- Consistent rest pose, scale, clip names, collision/interaction needs
- LOD and visible-cost measurements, not a guessed universal triangle cap

Do not call complete because:
- More spikes or geometry were added
- A beautiful concept image exists
- Blender renders look good while Godot is untested
- It imports, has clips, or passes automated mechanical tests

Acceptance:
- Tyler likes its actual in-game appearance and motion
- No known major failure hidden by a chosen view or effect
- Editable source and dependencies retained
- Limitations and next improvements recorded honestly
```

## 4. How this scales to everything else

| Asset family | Main craft work | Reuse after the benchmark |
| --- | --- | --- |
| Common mobs | Body identity, anatomy, gait, action readability, shader | Compatible rig family, materials, motion patterns, reviewed variants |
| Bosses | Signature silhouette, close-up forms, large joint movement, authored action, presence | Proven underlying pipeline plus a dedicated hero-quality pass |
| Humanoid characters | Proportions, face, hair, hands, clothing and equipment fit, expressions | Body/rig standards, facial/material conventions, clothing construction patterns |
| Props and weapons | Construction, silhouette, scale, gripping/contact, material hierarchy | Modular pieces, palette/material library, attachment conventions |
| Buildings | Modular dimensions, architectural language, proportion, trim and transitions | Coherent kits; assemblies tested at player scale |
| Trees/vegetation | Structural hierarchy, canopy/leaf masses, joins, motion, transparent coverage | Designed generators and controlled variants; hand-adjusted focal assets |
| Rocks/terrain | Macro shape, material scale, contact and transitions, readable composition | Reusable surface rules, placement/blending conventions |
| Animation | Poses, timing, weight, contact, transitions, expression | Compatible rigs, clips, controller conventions and review sequences |
| VFX | Primary shapes, timing, clarity, contact, fade, screen coverage | Effect templates and reusable textures/meshes with specific artistic tuning |
| Lighting/presentation | Value grouping, subject separation, atmosphere, stable comparison | Shared test setups and representative world-condition checks |

Use an existing licensed asset when it is a good foundation. Use bespoke work for a silhouette or performance that carries the game's identity. Use procedural construction where it makes controlled, useful variation. Assess the output of any generation tool through the same checks.

## 5. Diagnose problems before applying fixes

| What looks wrong | First comparison | Likely work to investigate |
| --- | --- | --- |
| Still feels like a toy | Neutral silhouette/profile against target | Proportions, stance, anatomy, form transitions; review whether the target itself is playful |
| Has detail but lacks identity | Remove detail and compare large shapes | Head/body relation, distinctive features, focal hierarchy |
| Black patches or harsh triangles | Neutral material, toon-only, outline-only | Normals, mesh intersections, outline geometry, threshold/light behavior, pose |
| Looks good in Blender, poor in game | Same asset/camera, material input/override audit | Shader, normals/tangents, texture handling, lights, exposure, runtime replacement |
| Everything looks like one material | Compare selected material families | Shape treatment and authored shadow/highlight controls, not merely more maps |
| Movement feels floaty | Effects off; inspect foot contacts and body path | Pose/timing, stride versus travel speed, controller/root-motion relationship |
| Attack feels weak | Silhouette playback without effects | Anticipation, action/contact timing, body weight, follow-through, response |
| Effect looks like a strip or pops | Frame-by-frame beginning/action/end | Geometry shape, temporal sampling, texture/mask, spawn/fade continuity |
| Environment feels assembled | Ground-level and gameplay-distance view | Shared proportion/detail rules, grounding, material scale, repeated joins |
| Quality collapses with crowds | Representative cluster with profiler | Surfaces/materials, skinning, LOD, shadows, transparency coverage, controller load |

These are investigation paths, not diagnoses proven from one screenshot. Preserve the working version and use comparable captures to establish whether a change helped.

## 6. Minimum review packet for a serious asset

- The intended reference and exact qualities being pursued.
- Front, side and three-quarter views; a silhouette or neutral-shaded comparison.
- Actual Godot close and gameplay-distance views with representative lighting.
- For moving assets: a short action/transition clip, including contacts and recovery.
- For effects: action with effect on/off and its anticipation/contact/fade timing.
- Technical data appropriate to the asset: surfaces, texture resources, rig/clip availability, LOD, population/performance test.
- Editable source, exports, materials, dependencies, provenance/license, known limitations.
- Tyler's visible feedback and status; technical tests recorded separately.

Screenshots should use stable cameras, framing, lighting, and exposure during comparisons. Cosmetic changes are evaluated at the same scale where the asset is used. Pretty staging should not conceal bad contacts, unseen back views, broken outlines, or poor transition frames.

## 7. Practical working limits

This work spans character art, environment art, rigging, animation, technical art, and VFX. Blender scripting can help substantially with assembly, procedural structures, export, and inspection. It does not make anatomy, appealing shapes, expressive poses, or artistic finishing automatic.

The most efficient response to a weak hero asset may be a better compatible base or specialist art work, rather than many more rounds of accessories and smoothing. Establish that with one focused benchmark before committing to a large production route. No purchase or external service is a prerequisite established by this research.

Use the approved story and existing game requirements as constraints. This art pass does not reopen working-locked quests, impose new boss outcomes, select combat rules, change progression, or authorize further map building.

**Recommended next production task:** make the first small creature-plus-presentation benchmark in a separate test scene, starting from the brief above. Its result should be something Tyler can watch and judge, followed by a second related asset that demonstrates the method can consistently reach the chosen standard.
