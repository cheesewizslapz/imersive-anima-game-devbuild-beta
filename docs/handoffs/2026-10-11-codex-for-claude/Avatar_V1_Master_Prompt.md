# Immersive Anima — Avatar V1 Master Prompt

Use this prompt as the saved design brief when continuing the avatar in a concept-art, image-to-3D, or Blender workflow. Attach the user's **Void Prism / Researcher** reference image when the tool supports reference images. That image is a style and silhouette reference, not an instruction to copy its exact character.

## Prompt

Design and build an original, game-ready alien field researcher for the Immersive Anima project. The character should feel elegant, strange, capable, and a little edgy, while remaining readable and modular. The Void Prism researcher reference is the main guide for the long layered field-researcher silhouette and violet-blue prism lighting. Do not reproduce its exact face, logos, weapon, or character.

The avatar has a medium build and an agile, clearly alien lizard/amoeba anatomy. Give it a narrow continuous skull-to-snout profile with a short sleek tapered lizard muzzle and flexible jaw. Avoid a broad blunt muzzle, horns, oversized round eyes, or shapes that read as a cow or frog. Use small faceted compound eyes, teal/green at rest, shifting toward violet with portal activity or the avatar's darker side. The head has low swept-back crystal ridges close to the skull, not protruding horns. Add asymmetric luminous vein markings over the face, neck, and one exposed arm. At rest, the Joker-like smile should be hidden or a fine seam; when opened, it can stretch wide to show irregular hooked kraken-like teeth.

The body should read as a black, partly translucent galaxy-amoeba with a liquid, glittering interior. Keep transparency controlled so the silhouette remains clear in a real-time game. Scatter a small number of internal star flecks. Add floating cracked stone plates over the body; their cracks glow teal at rest and can shift violet. Give the character digitigrade legs, clawed toes, dexterous hands with subtle claws, and a medium flexible tail with a few floating cracked plates and a glowing tip.

Clothe the avatar in an ankle-length asymmetrical field-researcher cloak with the left panel longer. Split the outer panels between ivory and charcoal, use muted gold only for small hardware, and leave the face uncovered (no hood). Keep one side/arm visible enough to show the alien markings. Float a few small dark-glass prismatic shards with violet edges around the character; they drift gently and stay close to the silhouette. Keep the chest uncluttered except for one faceted crystal core. The core synchronizes with the shards and changes brightness with mood, within the teal-violet palette.

At the waist, include a living symbiote holster inspired by the broad idea of Venom's organic, flexible alien biomass, but make the creature original. Do not use Venom's exact face, body proportions, logo, white spider emblem, or markings. The symbiote wraps around the waist, is wet-gloss black with violet-blue highlights, and has small dark eyes that catch a bright glint when it reacts. Its shark-like mouth is subtle at rest and opens wide for the handoff. One flexible arm reshapes into a gripping hand only when needed. When the player presses the portal-gun action, the symbiote flashes briefly, opens its mouth, reaches for the gun, and reliably passes it to the avatar; afterward it flows back around the waist. Keep this holster distinct from Echo, the separate companion character.

The portal gun is a compact, readable hip-carried prop with a dark cracked casing, teal lenses, a violet core, and visible live portal liquid. It can be drawn and used by either hand. Keep the character and all visible gear as separate, named, editable/swappable parts for the project's future Builder Mode.

## Asset and delivery requirements

- The user wants a guided, interactive build: ask one concrete design question at a time and provide exactly four clear answer options. Accept combinations if the user replies with multiple numbers.
- Show reviewable checkpoints. First approve silhouette and head, then body/materials, outfit, symbiote and gun, and final detail. Label blockouts honestly.
- Provide an editable Blender `.blend` source and a Godot-compatible `.glb`/glTF export, plus rendered previews and simple import instructions.
- Make the geometry genuinely custom and cohesive; do not assemble the character from obvious primitive spheres, cylinders, and flat rectangles as the final model.
- For a game-ready asset, include clean deformation topology/retopology, UVs/materials, an armature for body/tail/cloak/symbiote arm, and facial controls for the closed grin and wide kraken grin. Keep modular accessories independently selectable.
- Test the exported asset in the project's actual Godot 4.7 Forward+ project before calling the handoff complete. Godot should handle the portal-button input, handoff timing, shard drift, mood/portal color changes, and particle/shader effects.
- Conserve credits: use local tools and the supplied references where they suffice; spend image-generation or paid-tool credits only for a needed visual checkpoint.

## Approved decisions so far

- Primary visual reference: user's supplied **Void Prism / Researcher** image.
- No hood; fully visible face with low swept-back crystal ridges.
- Medium build; clearly alien; black translucent galaxy-amoeba/lizard body.
- Sleek short tapered lizard muzzle; flexible jaw; hidden-at-rest Joker-like grin that can spread wide; hooked kraken-like teeth.
- Small faceted eyes, teal/green at rest and violet with portal/darker-side activity.
- Asymmetric glowing vein markings; floating cracked stone plates; digitigrade feet and claws; flexible tail.
- Ankle-length split ivory/charcoal cloak, longer on avatar's left, restrained gold hardware.
- Dark-glass shards with violet edges drift gently around the character.
- Clean chest with a faceted core that syncs with shards and shifts brightness with mood.
- Wet-gloss black waist symbiote with violet-blue highlights; small dark eyes with reactive glints; shark-like expressive mouth; it opens wide and flashes for the gun handoff; arm reshapes into a gripping hand on button press.
- Portal gun is hip-carried, drawable, with dark cracked casing, teal lenses, violet core, and live portal liquid.
- Every visible game object should ultimately be moveable, editable, and swappable in Builder Mode.

## Current work state

The first Blender 5.2 procedural blockout was poor and the user rejected it as cow-like and visually bad. It contains a real editable `.blend` and a `.glb`, but it is not a professional character and has no finished sculpt, clean retopology, UV texture work, rig, or Godot validation. The user asked to pause modeling and research a better tool/pipeline before continuing. Keep the old files as an archived first attempt; do not build further from them unless the user approves that route.
