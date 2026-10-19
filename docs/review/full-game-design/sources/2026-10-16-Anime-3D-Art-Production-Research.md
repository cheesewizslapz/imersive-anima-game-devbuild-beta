# Making Immersive Anima's 3D Art Better

Research, limited asset audit, and production recommendations · 16 October 2026

## The actual problem and chosen direction

Tyler clarified that this request concerns **everything that needs 3D modeling, animation, materials, shaders, VFX, and visual integration**: mobs, bosses, characters, props, vegetation, buildings, and the world as a whole. It concerns the quality and finished appearance of the assets, rather than their narrative biographies.

Tyler selected **anime-inspired art: clean forms, controlled cel shading, and expressive animation**. That direction is established for this research. The precise proportions, reference assets, shadow treatment, outline treatment, and technical budgets below are recommendations to test. They are not automatically approved designs for every existing asset.

The practical recommendation is to develop **one small, finished visual benchmark in Godot**, with one representative creature, one environmental corner, one useful animation sequence, and one effect. Improve that combination until Tyler actually likes it. Use its source files, material rules, lighting, and review criteria to guide later production. Expanding the number of assets before that point risks reproducing the same problems.

This research changes no live game assets or settings. It adds documentation, a read-only inventory script, and isolated Blender preview renders. It does not establish that any inspected asset is now improved or approved.

## 1. What the sample actually showed

### Evidence boundaries

The inspection covered five current GLB exports, selected import/material/shader files, an older creature-building script, existing saved captures and comparison images, and four newly rendered source-material views. This is a sample, not an exhaustive asset audit. No new live Godot play session, animation playback test, profiler run, or exported-game test was performed.

New renders use Blender Cycles, a fixed neutral background, frame one, and studio lighting. They help inspect shape and source-material organization. They **do not reproduce the game's custom toon shader, runtime material overrides, world lighting, or animation controller**. The first lighting setup was reduced before saving the final previews. Existing screenshots may predate subsequent changes.

### Measured GLB facts

| Export inspected | Mesh-primitive triangles | Primitive surfaces | Material records | Image records | Primitives with UV0 | Embedded animation clips |
| --- | ---: | ---: | ---: | ---: | ---: | ---: |
| world_boss_dragon.glb | 132,580 | 11 | 7 | 0 | 0 | 8 |
| world_boss_demon.glb | 117,988 | 11 | 9 | 0 | 0 | 8 |
| ember_gator.glb | 72,112 | 6 | 5 | 0 | 0 | 7 |
| korvax.glb | 54,176 | 4 | 1 | 2 | 4 | 0 |
| warrior_orange.glb | 50,540 | 40 | 12 | 5 | 12 | 7 |

Counts sum the triangle-list primitives in each export; they are not frame-level draw calls or rendered scene totals. Instancing, LOD, shadows, runtime materials, and visibility can change runtime cost. Material records and surfaces are also different quantities. Korvax's missing embedded clips do not prove the game has no external animation route for him.

**Interpretation:** the selected bosses and gator are not simply tiny meshes awaiting more polygons. Their exports are using a different surface-data approach from the textured character samples. A textureless mesh can be excellent anime art; UVs and normal maps are not universal requirements. The question is whether the chosen approach provides enough deliberate control to achieve Anima's target.

Raw report and scripts: [inspection JSON](C:/LocalStudio/Docs/research/2026-10-16-3d-production/asset-inspection.json), [inventory script](C:/LocalStudio/Docs/research/2026-10-16-3d-production/inspect_assets.py), [preview renderer](C:/LocalStudio/Docs/research/2026-10-16-3d-production/render_samples.py).

### Observations and proposed diagnosis

| Evidence | Observed | Implication and next test |
| --- | --- | --- |
| Older creature contact sheet | Broad flat color, prominent bright eyes and glow, familiar animal bases with attached fantasy details | The existing set spans playful/toy-like interpretations. Determine which shape and tone Tyler wants to preserve before multiplying variants. This is an older preview, not proof of every current mob's appearance. |
| Local creature-builder source | Some creatures adapt kit animals through recoloring, attached geometry, and existing animation clips | This is a useful prototyping route. A finished creature still needs deliberate anatomy, integrated attachments, material treatment, and motion review. One script does not establish how every asset was built. |
| Korvax reference comparison | Broad identity is recognizable, but head planes, armor volumes, cloth shapes, and finish differ visibly between reference and model | Repeated small additions are not sufficient if the largest forms differ. Compare those forms explicitly before surface decoration. The pictured reference's approval status was not independently established. |
| New boss source renders | Strong simplified body masses, large horns/armor, repeated spikes, broad smooth surfaces | Evaluate intended menace, maturity, anatomy, and silhouette against a selected target. Studio-render softness is not the final cel-shaded appearance. |
| Saved tree overview and close view | Textured bark/rock coexist with broad faceted canopy forms and very simple graphic clouds | Different simplification/detail treatments need a coherent art direction. This is an aesthetic assessment of saved captures, not an instruction to remove all stylization. |
| Saved Warrior Orange portrait | Face/hair/outline areas show distracting angular shapes in this capture | Isolate base mesh, shading normals, outline pass, textures, pose, and runtime overrides before deciding which is responsible. A screenshot alone cannot diagnose the cause. |
| Warrior Orange import and material | Its skin is overridden with an external toon ShaderMaterial | The GLB's source material is not the whole runtime appearance. A better Blender render alone cannot verify a repair. |
| Shared toon shader | Uses albedo, optional vertex color, emission, banded lighting, and rim/specular helpers; its fragment sets roughness to 1 and metallic/specular to 0 | This is an intentional stylized shader, not a full PBR material. Plugging extra roughness or normal maps into the source asset will not automatically make this shader use them. Review shader inputs as part of the asset contract. |

Local paths and evidence are listed in section 12. These findings support a workflow diagnosis: shape, shading, movement, and world integration are being solved inconsistently. They do not justify discarding the entire library or rebuilding every asset.

## 2. What professional anime-style production teaches

### The model and shader must be designed together

Arc System Works' Junya Christopher Motomura describes *Guilty Gear Xrd* using specially prepared models, edited normals, chosen light/shadow colors, controllable outlines, and deliberately authored poses. The slides show how small normal differences can create unwanted cel-shadow patches. They also explain why a texture-heavy realistic workflow was not their character solution. [Creator's GDC 2015 slides, PDF pages 15–29](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf)

**Application, analysis:** Anima needs a predictable relationship between its geometry and shading. “Apply toon shader” is a starting experiment. The finished result requires testing what the shader does to the actual head, body, armor, and foliage as camera and light move.

The Xrd production circumstances differ from an open-world MMO. Its tightly authored views and per-character presentation allow choices that can fail under unrestricted player cameras, changing weather, crowds, and distant LODs. Borrow principles and test them under Anima's conditions; do not import its bone counts, camera-dependent deformations, or per-frame labor as mandatory targets.

### Start with proportion and readability

Riot's character-art material identifies proportion, likeness, anatomy, and readability at small on-screen sizes as central challenges in translating a design into 3D. [Riot: Character Art](https://www.riotgames.com/en/artedu/character-art)

**Application, analysis:** first ask whether the creature's head, body, limbs, and stance communicate the intended identity at gameplay distance. Fix those before adding spikes, cracks, straps, particles, or higher-resolution maps. A body built from smooth masses needs purposeful plane changes and joints; additional subdivisions do not make those decisions.

### Iterate across disciplines early

Riot's Illaoi development example connects narrative identity, concept art, movement studies, rough models, and playable experiments. Its goals and guardrails helped reject a functioning gameplay direction that expressed the wrong identity. [Riot's development article](https://www.riotgames.com/en/news/dev-illaoi-in-project-l)

**Application, analysis:** an Anima mob should have an understandable visual and movement idea before it becomes a polished collection of accessories. For an animal, determine how it stands, turns, supports weight, and attacks. For a machine, determine what articulates and where force comes from. Use a few relevant poses to test the design before expensive finish work.

### Style includes material response and lighting

Riot's VALORANT shader article explains deliberately adjusted lighting and material responses serving a defined balance of art, clarity, and performance. It is evidence that stylized rendering is a designed system, not a lack of technical work. [Riot: Shaders and Gameplay Clarity](https://www.riotgames.com/en/news/valorant-shaders-and-gameplay-clarity)

**Application, analysis:** define how Anima's skin, scales, metal, cloth, rock, wood, and magical energy look under the same world conditions. They can share a visual language while retaining distinct responses. A single all-purpose surface treatment can make everything feel like the same substance.

## 3. Establish a small anime art standard

The exact settings below are proposed starting tests, not automatic game-wide changes.

| Area | Proposed standard to prove |
| --- | --- |
| Shape language | Clean major forms; clear focal point; functional anatomy or construction; secondary detail supports the silhouette |
| Proportion | Deliberate stylization by asset family; cute, ordinary, threatening, and colossal forms remain distinguishable |
| Color | Controlled dominant/support/accent relationships; sufficient value separation; emissive accents have a hierarchy |
| Shadows | A small, intentional set of light/shadow regions; faces and important silhouettes remain readable |
| Lines | Outlines support shape without hiding eyes, joints, or small props; width behaves sensibly across distance |
| Surface detail | Painted or modeled where it contributes; restrained noise; avoid automatically covering everything in scratches or cracks |
| Motion | Strong poses, clear anticipation, purposeful timing, believable weight, readable recovery, stable contacts |
| VFX | One primary action reads first; secondary energy supports it; effects and gameplay timing agree |
| Environment | Compatible color/detail hierarchy; readable paths and landmarks; creatures separate from their surroundings |
| Performance | Validated at actual camera distances and representative population/effect density |

Create a compact reference board with distinct jobs: one or two references for rendering, anatomy/proportion, motion, environment, and effects. Record what each reference contributes. Using ten visually incompatible games without assigning those roles makes feedback ambiguous.

Keep a companion “avoid” strip: oversized uniform outlines, accidental shadow blotches, pasted-on detail, unrelated surface styles, floaty locomotion, rigid spell ribbons, and VFX that conceal enemies. These are proposed criteria derived from the sampled problems and selected direction.

A reference can define visual ambition without licensing its character, costume, animation, or mesh for reuse. Preserve provenance for source assets and derivative work.

## 4. Modeling creatures, bosses, and characters

### Design the body before the decoration

For each asset, specify its role, normal screen size, closest permitted view, representative pose, and three identity features. Compare front, side, three-quarter, and gameplay-distance views. A nice front view cannot hide a weak side profile.

Model the largest volumes first: torso/head relationship, limb lengths, stance, neck, pelvis, wings, tail, or mechanical chassis. Next resolve joints, muscle or structural transitions, eye socket and jaw relationships, armor fit, and cloth layering. Finish with controlled small details. Revisit the silhouette after posing.

For mobs, a shared fantasy trait should affect the body and movement coherently. Crystals have weight, attachment, and growth direction. A heavy horn affects the head and neck. A floating creature needs a convincing suspension and motion vocabulary. Randomly adding features can produce novelty without a unified design.

For bosses, reserve the strongest visual hierarchy: distinct head and silhouette, a readable focal region, large forms that hold up close, and secondary motion appropriate to scale. Enlarging an ordinary mob exposes weak anatomy, repetitive texture patterns, rig shortcomings, and collision problems. A boss-specific refinement pass is still needed when a base is reused.

### Choose the right modeling route

| Route | Good use | Required quality work |
| --- | --- | --- |
| Adapt a suitable existing rigged asset | Ordinary mobs, reusable humanoid foundations, a fast representative benchmark | Check anatomy/style/license; reshape deliberately; update weights and animation where proportions change |
| Bespoke sculpt/model | Important bosses, signature creatures, faces, hero architecture | Skilled form design, topology, shading, rig, textures or other surface controls, review |
| Modular kit | Buildings, armor components, props, ruins | Shared scale, joints, thickness, material rules, variation, and assembly logic |
| Procedural construction | Repeated architecture, roots/vines, rocks, controlled variation, distribution | Designed rules plus manual control of important silhouettes, joins, and composition |
| Generated image or generated 3D starting point | Exploration or a candidate base | Resolve unseen views, geometry, UVs, materials, rigging, deformation, license and integration; judge the actual output |

I have not tested a new 3D generation service here. No vendor is presented as a proven solution. The professional workflow must accommodate cleanup and rejection whatever tool creates the starting point.

### Animation topology matters; polygon count is not a style

Keep enough geometry to support silhouette and deformation where the camera reveals it. Place loops deliberately around bending and expressive regions. Hard armor can be rigidly attached where appropriate; soft tissues require deformation. Avoid adding uniform density to hidden or unchanging surfaces.

A high-resolution sculpt may help develop form and produce surface information. It is not a prerequisite for every clean anime prop. A lower-density model with authored shape and shading may serve the target better than a dense mesh with uncontrolled forms.

Before detailed finish, test a crouch, turn, stride, jaw opening, or wing motion as relevant. Fix collapsing shoulders, elbows, hips, wing roots, and necks while the asset is still easy to revise.

## 5. Cel shading, normals, outlines, and materials

### Diagnose the layer responsible

Use a controlled inspection sequence on a duplicate test asset:

1. Neutral untextured material: assess silhouette, planes, and geometric intersections.
2. Base color without outlines and extra effects: assess palette and texture mapping.
3. Toon light with a single controlled light: inspect shadow shapes while rotating asset and light independently.
4. Outline only: inspect disconnected pieces, thin geometry, internal cavities, hair, eyes, joints, and distance changes.
5. Complete material: compare all views with the same exposure and camera.
6. World integration: test representative daylight, shade, night, and nearby effects.

This makes changes attributable. If the outline is responsible, adding body geometry may leave the problem untouched. If anatomy is wrong, a shader change may only make it more visible.

### Give major material families deliberate behavior

Recommended experiments:

- Skin and creature faces: clean broad shadow regions, controlled eyes/mouth, minimal noisy microdetail.
- Hair/fur: authored masses and readable clumps; avoid making every strand compete with the silhouette.
- Armor and mechanical surfaces: purposeful edges and plane changes; restricted highlights can communicate hardness without realistic reflections everywhere.
- Cloth/leather: folds placed where construction, tension, and motion explain them; readable thickness and layering.
- Scales, shells, bark, and rock: larger designed features first; surface patterns follow form rather than concealing it.
- Magical components: keep the main shape legible with emission disabled; reserve the brightest accent for the intended focal point.

A shared shader family can expose these controls without requiring a unique shader for every object. An advanced face-shadow mask or special normal workflow is worth investigating only after a simpler solution is tested and falls short.

### Texture maps are tools, not a checklist for quality

Godot's standard materials distinguish normal, roughness, metallic, emission, and other inputs. Normal mapping changes lighting detail rather than silhouette, and its documented normal-map convention is OpenGL-style. These properties do not automatically exist in a custom toon shader. [Godot material documentation](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html)

Adobe documents baking as transferring mesh information into images; it can support texturing and surface-detail workflows. [Adobe: What is Baking](https://experienceleague.adobe.com/en/docs/substance-3d/bakers/getting-started/what-is-baking)

**Application:** use UVs where painted albedo, shadow masks, details, or other maps need them. Use vertex data or palette lookups where deliberately chosen. Validate channel assignments, texture color-space handling, padding, seams, tangents when required, and export behavior. Avoid baking noisy details that turn into unstable cel-shadow speckles.

A recent artist tutorial on Marmoset's site demonstrates that stylized work includes unlit, cel-shaded, and modified PBR approaches, with different uses of baked information. It supports choosing a consistent method rather than declaring one map set mandatory. [Stylized Texture Creation](https://marmoset.co/posts/stylized-texture-creation-with-marmoset-toolbag/)

## 6. Rigging and animation that feel finished

Riot's animation overview emphasizes strong poses, timing and spacing, and the technical work of blending and state transitions. [Riot: Character Animation](https://www.riotgames.com/en/artedu/character-animation)

For Anima, build a small set of reusable rig families where anatomy actually matches: humanoid, quadruped, winged creature, and articulated machine, for example. These are proposed families, not an approved inventory. Retargeting is a starting tool; different proportions and silhouettes still require review.

Use a motion brief with reference and key poses: rest/intent, anticipation, action, contact, follow-through, recovery. An attack should remain understandable in a flat silhouette with effects off. Test eye direction, body aim, foot or wing contacts, weapon grip, center of weight, and secondary parts.

Anime timing is not equivalent to lowering every clip's frame rate. Anima can use held or sharply timed poses for expression while keeping camera movement, input, navigation, and hit logic responsive. Selectively stepped animation is an artistic experiment that needs authored poses; indiscriminately skipping frames can look broken. Effects must follow the displayed motion.

Test transitions: idle to move, moving to attack, attack to movement, hit reaction, interrupted action, death, and spawn/reset. Loop boundaries and locomotion speed need review at several travel speeds. A beautiful isolated animation can still fail when the controller blends it incorrectly.

Godot's AnimationTree provides blending and root-motion handling, but the movement controller must use the resulting data appropriately. [Godot: Using AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html)

Minimum proof for the first creature: readable idle, movement with stable contacts, turn, one signature action, hit response, and defeat/recovery behavior appropriate to its role. The exact clip count is a production choice. Judge short in-engine clips and slow-motion transitions, not just a list of animation names.

## 7. VFX, combat presentation, and environmental motion

Riot describes VFX work as balancing satisfaction and restraint so an action or state remains understandable. [Riot: Visual Effects](https://www.riotgames.com/en/artedu/visual-effects)

Proposed Anima effects structure:

| Stage | What to communicate | Visual review |
| --- | --- | --- |
| Anticipation | Energy gathering, direction, danger, intent | Can the player read the impending action? |
| Action | The primary arc, projectile, burst, breath, or motion | Does its shape agree with the visible movement? |
| Contact | Where and when the action connects | Does the hit cue agree with gameplay? |
| Dissipation | Residual energy losing force | Does it end naturally without popping or concealing the next action? |

Build the primary shape first. Add secondary sparks, embers, dust, smoke, distortion, lights, and camera treatment only when they improve the result. Anime effects can use authored mesh shapes and painted flipbooks in addition to particles. Avoid treating particle count or bloom strength as a quality slider.

For weapon trails, evaluate curvature, continuity, direction changes, width, opacity, and how the trail begins and ends. For fire, vary shape and timing intentionally; review in motion against both bright and dark backgrounds. For water and waterfalls, study scale, flow continuity, landing/contact, foam, depth, and scene lighting rather than relying on a floating transparent plane alone.

Boss presentation combines the model, pose, animation, sound, camera, effect, and environment. A short entrance, weighty turn, clear wind-up, and precise impact can make a refined model feel substantial. The most important visual cues need to survive multiple players' effects and lower quality settings. Encounter design and lore changes remain outside this research's implementation scope.

Godot's performance guidance identifies costs and constraints around transparency, particles, lighting, instancing, and distance visibility. Effects should be profiled in crowded scenes, not only alone on a neutral background. [Godot: Optimizing 3D Performance](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html)

## 8. Environment assets and overall design

Riot's environment-art overview stresses communication, immersion, and prioritization across the assets occupying much of the screen. [Riot: Environment Art](https://www.riotgames.com/en/artedu/environment-art)

Anima's world needs the same visual hierarchy as its creatures, with an appropriate environment treatment rather than an identical shader on every surface. Establish the scale of rock planes, canopy masses, bark detail, architectural trim, painted texture detail, and line work. Let characters remain readable against those choices.

For buildings and props, develop a small modular kit with consistent dimensions, attachment logic, material treatment, and edge/trim language. Validate doors, stairs, ledges, and hand/foot scale against the player. Place seams and wear deliberately. A building assembled from modules can look intentional if the modules were designed together.

For trees and vegetation, model trunk taper, branch hierarchy, convincing joins, canopy silhouette, leaf-cluster scale, and ground contact. Procedural generation can produce families; important silhouettes and junctions still need editing. Review foliage under the chosen shadow/transparency method and at travel distance. More vines or leaves cannot repair an unconvincing structural composition on their own.

For terrain, review material scale, transitions, paths, rock exposure, water contact, and prop grounding. Keep macro-composition readable. Use mist, atmosphere, and color grouping to establish depth without washing away the focal subject.

The current saved tree images suggest a useful benchmark corner: wood, rock, leaf masses, water or energy, and a creature under the same lighting. This is a presentation-test suggestion; it does not authorize new map construction or contradict the story-dependent map scope.

## 9. Import, lighting, and performance are part of the art

Godot documents model orientation, triangulation, transform/rest-pose considerations, and why lighting is best evaluated in the destination engine. [Godot: Model Export Considerations](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html)

For every export, preserve the editable source and an explicit material contract. Check scale, skeleton rest pose, named clips, source normals, any required tangents, painted data, texture references, outline information, and runtime overrides. Do not repeatedly patch imported output while losing the source of those fixes.

Godot supports import settings and inherited scene workflows; material extraction or replacement changes what actually appears at runtime. [Godot: Import Configuration](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html)

Use a stable Godot review scene with known camera, exposure, lighting, background, and representative ground. Keep a neutral form check and the chosen anime presentation check. Change one variable at a time during diagnosis. Blender may supply excellent previews, but final appearance must pass the actual engine material and world conditions.

Set budgets by camera distance, simultaneous visible assets, target hardware, renderer, shadows, materials, animation, and effect coverage. Triangle counts alone cannot certify efficiency. For illustration, a 60 FPS target allows roughly 16.7 ms for the whole frame; that is not an adopted Anima target or an asset's personal allowance.

Godot's automatic mesh LOD is useful but can produce visible problems, including on skinned assets. Review silhouettes, shading, and deformation through transitions instead of assuming generated LODs are accepted. [Godot: Mesh LOD](https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html)

For mob populations, test a representative cluster and moving camera. For bosses, test close view, extreme pose, wings/tail, effects, and shadows. For foliage, examine overlapping transparent coverage and visible repetition. For buildings, examine material/surface count and culling opportunities. Preserve the best appearance at the distances where it matters.

## 10. A realistic production strategy for us

### What automation should carry

Use scripts and procedural tools for inventory, consistent scene setup, exports, naming, repeatable material assignment, render batches, mechanical geometry, controlled variation, LOD preparation, and automated checks. They are particularly valuable once an asset family has a successful reference implementation.

### Where the craft is still required

Creature anatomy, expressive faces, appealing proportions, intentional shadow design, pose quality, animation timing, and final composition require visual judgment and repeated corrections. A long script can generate substantial geometry without solving those problems. An AI concept image can suggest an excellent target while hiding unresolved geometry on the other side.

I can help inspect, prototype, automate, compare results, and revise the production process. I should demonstrate improvements through actual images and motion rather than promise that an untested script or a larger prompt will reliably deliver professional bespoke art. If a hero creature remains below target after a focused test, the practical alternatives include a better source asset or specialist modeling/animation work. That is a production decision, not a judgment about Tyler needing to become expert at every discipline.

### Best first investment

Finish one representative creature and its presentation before its variants. Test a small environment kit beside it. Establish reusable shaders and a rig/animation route. Then promote those into the production standard.

This can reuse existing compatible assets and the Studio Library. Buying software is not the first required step. Blender and Godot can test the proposed workflow; specialized tools may be useful if a specific bottleneck is demonstrated. No new service, asset purchase, or installation was performed here.

## 11. What “game ready” must mean

| Status | Evidence required |
| --- | --- |
| Concept candidate | Clear intended identity and appearance; unresolved views labeled |
| Shape benchmark | All important views and basic deformation match the intended design |
| Look benchmark | Intended shader/materials work at gameplay distance under controlled and world conditions |
| Motion benchmark | Required actions and transitions read correctly in engine |
| Technical pass | Import, scale, collision requirements, save/reload where relevant, LOD, references, and performance checked |
| Tyler accepted | Tyler likes the visible result for its intended game use |
| Production-ready family | A second related asset proves the process transfers without large special-case fixes |

Technical checks and visual acceptance are separate. A model importing without errors, possessing animations, or passing a collision test does not establish that it meets the desired art quality. Do not mark every asset final because its export script succeeded.

The companion [Visual Production Method](C:/LocalStudio/Docs/review/2026-10-16-Anima-Visual-Production-Method.md) turns this research into a working sequence, focused first brief, and concise checklists.

## 12. Evidence and source notes

External sources were accessed on 16 October 2026. This report uses the accessible creator documentation and written materials, not claims about videos that were not watched.

| Source | Access and purpose |
| --- | --- |
| [Arc System Works / Motomura GDC slides](https://www.ggxrd.com/Motomura_Junya_GuiltyGearXrd.pdf) | Slide text read and normal-editing comparison page inspected; anime production principles; historical fighting-game method, not an MMO recipe |
| [GDC session record](https://www.gdcvault.com/play/1022031/) | Confirms speaker/topic/year; full talk not watched |
| [Riot Character Art](https://www.riotgames.com/en/artedu/character-art) | Written overview/resources read; no video-completion claim |
| [Riot Illaoi development](https://www.riotgames.com/en/news/dev-illaoi-in-project-l) | Detailed written development example read; cross-discipline exploration and movement studies |
| [Riot Character Animation](https://www.riotgames.com/en/artedu/character-animation) | Written overview read; poses, timing, integration |
| [Riot Visual Effects](https://www.riotgames.com/en/artedu/visual-effects) | Written overview read; restraint and readable communication |
| [Riot Environment Art](https://www.riotgames.com/en/artedu/environment-art) | Written overview read; prioritization and gameplay communication |
| [Riot VALORANT shader article](https://www.riotgames.com/en/news/valorant-shaders-and-gameplay-clarity) | Relevant material/lighting sections read; technical art, clarity, performance |
| [Adobe baking explanation](https://experienceleague.adobe.com/en/docs/substance-3d/bakers/getting-started/what-is-baking) | Written explanation read; transfer of mesh data into images |
| [Marmoset stylized texturing article](https://marmoset.co/posts/stylized-texture-creation-with-marmoset-toolbag/) | Relevant article sections read; different valid stylized surface workflows; no claim to have tested the software |
| [Godot standard materials](https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html) | Relevant material and normal-map documentation read |
| [Godot model export](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/model_export_considerations.html) | Conventions and destination-engine evaluation |
| [Godot import configuration](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html) | Relevant import/material workflow documentation |
| [Godot AnimationTree](https://docs.godotengine.org/en/stable/tutorials/animation/animation_tree.html) | Blending/root-motion sections read |
| [Godot mesh LOD](https://docs.godotengine.org/en/stable/tutorials/3d/mesh_lod.html) | Automatic LOD behavior and limitations |
| [Godot performance](https://docs.godotengine.org/en/stable/tutorials/performance/optimizing_3d_performance.html) | Transparency, instancing, lighting, and visibility |

Some Blender Studio/manual pages returned payment/access errors, Valve's guide page exposed only an image, and an older Riot VFX guide redirected to a homepage. They were explored but are not presented as fully reviewed sources. The working recommendations rely on accessible materials instead. Godot's stable documentation may differ from this project's exact installed version; implementation must be checked against the installed build.

### Local evidence inspected

- [Existing asset workflow](C:/LocalStudio/Docs/workflows/ANIMA-GARAGE-ASSET-WORKFLOW.md): useful source-first, test-in-context, and catalog process; the new method supplies the more concrete visual criteria that it currently leaves broad.
- [Current project status](C:/LocalStudio/GameEngine/immersive-anima-v4.3/CURRENT_STATUS.md): context and claimed prior tests; not re-executed here.
- [Warrior skin material](C:/LocalStudio/GameEngine/immersive-anima-v4.3/look/anima_toon/warrior_orange_skin_toon.tres), [toon shader](C:/LocalStudio/GameEngine/immersive-anima-v4.3/look/anima_toon/toon.gdshader), [light helper](C:/LocalStudio/GameEngine/immersive-anima-v4.3/look/anima_toon/toon_light.gdshaderinc), and selected import settings.
- [Creature builder sample](C:/LocalStudio/GameEngine/immersive-anima-sources/2026-10-11/fauna_v3/src/build_creatures.py): limited source sample showing kit adaptation; not all current creatures' complete construction history.
- [Older creature contact sheet](C:/LocalStudio/GameEngine/immersive-anima-sources/2026-10-11/creatures/work/gpv/contact_sheet.png), [Korvax comparison](C:/LocalStudio/GameEngine/immersive-anima-sources/2026-10-11/char_korvax/previews/compare_r19.png), [saved Warrior portrait](C:/LocalStudio/GameEngine/immersive-anima-v4.3/captures/start/portrait_warrior_orange.png).
- [Saved tree overview](C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/tree-live-overview.png) and [island face view](C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/tree-live-islandface.png).
- Current source-material previews: [dragon](C:/LocalStudio/Docs/research/2026-10-16-3d-production/source-material-previews/world_boss_dragon.png), [demon](C:/LocalStudio/Docs/research/2026-10-16-3d-production/source-material-previews/world_boss_demon.png), [gator](C:/LocalStudio/Docs/research/2026-10-16-3d-production/source-material-previews/ember_gator.png), [Korvax](C:/LocalStudio/Docs/research/2026-10-16-3d-production/source-material-previews/korvax.png). Each saved PNG is 900 × 900.

Blender completed all four renders despite startup extension-registration warnings; the [render log](C:/LocalStudio/Docs/research/2026-10-16-3d-production/render-log.txt) is retained. No clean-startup claim, animation-quality sign-off, performance conclusion, or live-game visual approval follows from these renders.
