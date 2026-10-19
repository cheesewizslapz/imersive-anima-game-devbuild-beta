# Interface art audio and cinematics

Tyler's October 17 direction combines expressive shapes and color with cinematic lighting, atmosphere, water, believable three-dimensional materials and enormous scale. After selecting both references, he clarified that he does not want everything painted like the illustrated swamp or looking out of a book. Use the swamp's scale, shapes and scenery selectively; the Avatar jungle is the stronger guide to immersive foliage, light and material presence. Clean expressive characters and natural materials must belong to the same lush, ancient, otherworldly world. Daylight may mix natural greens and earth colors with unfamiliar plants and colors. The exact rendering benchmark remains a visual review task; earlier cel-shading research is guidance rather than a mandate to make every surface equally graphic. Use the established [visual production method](sources/2026-10-16-Anima-Visual-Production-Method.md), [art research](sources/2026-10-16-Anime-3D-Art-Production-Research.md) and [asset build guide](sources/2026-10-16-Production-Ready-3D-Asset-Build-Guide.md).

## Visual rules

### Whole-game quality target, October 18

Tyler selected the polish visible in his supplied TikTok screenshots as the quality target for characters **and the entire world**: creatures, equipment, mounts, buildings/interiors, terrain, plants, water, animation, lighting and effects. The caption identifies Aion 2 mounts; the full linked clip was not accessible, so observations are limited to the supplied showcase stills. The [first reference](references/aion2-quality-user-reference-01.jpg) shows layered rocky surfaces and selective molten-looking fissures; the [second](references/aion2-quality-user-reference-02.jpg) shows a clearly formed flying creature with contrasting pale mane and darker body.

This selects the target finish while keeping the approved original designs, cinematic forest, cultural directions and retained geography. It does not replace the current dragon/demon assets, exact Warrior Orange mask or established lore. Older cel-shading research is not a requirement for flat or uniformly graphic surfaces. Detailed shape, deliberate material response, clean deformation, layered vegetation, dimensional architecture, controlled lighting and measured performance must work together.

The [quality benchmark contract](data/visual_quality_benchmark.json) specifies concrete construction and acceptance checks across asset families. Prove the method on one completed animated unit, a compact forest-to-village environment corner and one representative effect in Godot before batch production. Inspect neutral light and actual gameplay views, all-angle anatomy and movement, day/night appearance and measured rendering cost. A showcase screenshot, a Blender render or extra polygon count cannot establish the finished game's quality. This records the target and future proof milestone; it does not start adventure/map implementation.

### Visual review status, October 17

Tyler says the current map does not yet have the look he wants. The regional materials, silhouettes and lighting suggestions below are working art direction, not his approval of the present terrain or a finished visual specification. Layout coverage and successful technical checks do not establish that the map's aesthetics are right. The build chat, "Review Immersive Anima progress," supplied its visual handoff: living layered ecology, integrated growth, ancient natural forms and otherworldly light, with final whole-world geology, palettes, atmosphere and architecture still unresolved.

Before repeating an environment treatment across the map, review representative player-height and distant views for terrain forms, rock, ground blending, plant scale and density, water, architecture, palette and atmosphere. Compare them with the actual references, retain what Tyler likes, then propagate the approved treatment. Continue campaign feel testing in playable sections and test the complete journey later; there is no need to finish every region's art before discovering that an early quest or route needs revision.

### Opening woodland and the world reveal

Tyler approved the forest reference and clarified the experiential benchmark as Jake Sully moving through the jungle in Avatar: discovering its life at ground level, taking it in, then later seeing the great tree and the world's true scale. The working reference page is [Kinglor Forest on Avatar's official site](https://www.avatar.com/pandorapedia/kinglor-forest); the film description supplies the discovery rhythm. Approval covers that forest feeling and reveal progression, while the exact painterly/cinematic rendering sample still needs review. Our native protagonist can discover an unfamiliar part of their own world without borrowing Jake's arrival premise.

Build the visual progression around four experiences: enclosed immersion among giant growth; small close discoveries of unfamiliar life; intermittent light and openings that preserve the wider mystery; then an earned vista revealing the World Tree and a much larger world. These are environmental staging goals, not four newly locked quests. Give the player room to stop, look and explore instead of filling every discovery with mandatory narration. The forest's close detail must reward attention before the distant spectacle becomes visible.

Tyler then supplied the painterly West Studio forest and the Avatar jungle frame together and said a mix would be cool. The two actual screenshots and the qualities to combine are retained in [the approved forest blend](31-Approved-Forest-Visual-Blend.md). This selects the reference direction; a matching original scene and live rendering still need visual review.

He subsequently approved the overall look of the generated v01 forest concept and requested fuller high foliage, both denser overhead and hanging down. He then approved the v02 canopy refinement as the chosen forest visual target. Keep that cinematic material presence, colors, route and filtered sunlight when translating it into the game. Neither concept is an in-engine screenshot. The next visual discussion is the woodland-edge reveal and the appearance of the wider landscape.

The opening woodland already feels extraordinary: immense plants and ancient growth, mixed familiar and unfamiliar colors, layers of foliage, sunlight and shafts of light through the leaves. Its enclosure hides the World Tree and much of the wider map while the player travels on foot. Concealment creates discovery without making the forest uniformly dark or using a wall of fog as a substitute for vegetation and terrain.

Leaving the woodland into a later part of the journey produces a deliberately staged broad reveal. Tyler wants surprise at how much larger and stranger the world is than the player could previously see. The exact exit, level and vista composition remain to be designed on the actual map; this approval does not relocate the Tree or islands or expose every late capital at once. Reserve later destination reveals for their own earned arrivals.

Prototype the sightlines at player height, including gaps, climbs and the first dragon/demon clash camera. Test that none accidentally exposes the full Tree early. Use the actual canopy, foreground growth and landforms; keep the Tree's position and appearance consistent when it becomes visible. The player should be able to stop and look from the eventual vista. The current level-twenty ground-mount and level-eighty flight numbers remain draft progression values to check against discovery pacing, not new approvals made during this visual discussion.

The World Tree is grounded and monumental. Preserve the installed island positions, irregular rock masses, sagging links and measured receiver falls. Vines spiral, branch, taper and attach to surfaces. Anima travels in branching veins rather than straight neon wires. Flora grows from plausible attachment points. Keep moss from hovering as a flat card over rock and keep hard geometric rims out of the organic canopy language. Waterfalls have visible origin, fall, impact spray, receiving pool and downstream intent. Neither glowing materials nor bloom substitute for readable form.

Each region has a recognizable material, silhouette and light family. Old Crown Ford uses warm timber, cloth and practical patched stone. Confluence mixes goods and construction from several peoples without becoming seven disconnected theme parks. Stillwater uses layered older stone, wet organic surfaces and enclosure light; dry rooms contain real furniture and storage. The tree-city preserves older streets below later branches. Dwarven spaces show loads, joints, vents and work routes, with small ancestral fittings beside later heavy tools. The Foreign Quarter fuses impossible tall foreign forms through domestic human foundations. Western settlements use weathered pale stone and protected open views. Fire Country uses basalt, heat-cleared space, colorful cloth and inhabited refuges. Asgard uses long cliff silhouettes, stepped civic terraces and strange star records, with laundry and ordinary gardens among ceremonial forms.

The player silhouette remains clear at maximum normal camera distance. Race anatomy, clothes, hair and gear must share a scale and shading language. Weapon additions remain visible where sensible; the appearance collection may hide them without hiding their tooltip effects. Mother Sentinel retains the user's established identity and asset references. Her swarm motion divides around obstacles, converges on weak points and returns damaged young where possible. Do not redesign her into a generic fantasy golem or harmless support statue.

## Required asset record

Every shipped asset needs stable identity, source path, approved reference, dimensions and scale, pivot, material slots, collision, LOD or distance strategy, texture resolution, animation list, attachment points, author/provenance, import settings and runtime screenshot. A creature also needs readable weak-point locations and attack bounds. Architecture needs door clearance, stairs, navigation and modular seams. A waterfall needs receiving-water agreement. An icon needs its full-resolution source, transparent margin and small-size legibility. Check the existing Catalogue before making duplicate art; concept images do not replace mesh, rig, materials or collision.

For animated units, minimum clips are idle, walk, run, turn, hit, attack light, signature tell, signature release, recovery, downed/death and contextual interaction. Flying and aquatic families need dedicated movement and transitions, not a ground walk played underwater. Talking characters need facial/gesture support and a listening pose. Mother additionally needs deployment, protected brace, swarm dispatch, swarm recall, connection failure and recovery. Cinematic poses must be playable at the target camera and lighting.

## HUD and menus

The bottom HUD shows overall class XP, health, class resource, two dodge charges, action bar and two companion status cards. A player may pin any chosen general skill XP trackers, move them, resize them and hide them; the default layout suggests three without imposing that as a hard cap. The skill panel has one large class tile plus seventeen ordinary tiles. Each tile opens current XP, next unlock, known recipes and a small activity history; it never lists duplicate combat skills. A level-up popup names the actual useful unlock and links to its recipe or action.

Inventory provides equipment, materials, quest objects and appearances as views of one consistent record. Filters do not move ownership. Tooltips show equip level, rarity rank, upgrade tier, base attributes, affixes, enhancement slots, appearance and source. Comparison shows both absolute and changed values. Enhancement drag-and-drop previews the new result before an atomic swap; the removed addition returns intact. Insufficient space uses a visible pending reward tray, never silent destruction. Quest objects have a protected view but are not arbitrary inventory weight.

The crafting screen shows owned and missing inputs, all skill prerequisites, public/home station alternatives, output preview and XP. Nested recipes may be expanded one layer at a time; a material path remains inspectable. A shopping list can be pinned to the map. Buildings have owner, contributor and permissions panels; storage withdrawal is visibly separate from visiting and building. A missing support or protected-route conflict is shown in the placement preview, not after resources are consumed.

The quest journal separates main chapters, personal adventures, local work and discoveries. Show current purpose, known evidence, unresolved question and completed result. A witness ledger labels direct sight, inference and reported rumor. The map supports layers for story, resources, work, housing, discoveries, transit and public services. One global hints switch hides unsolicited guidance; accessibility prompts, interaction targets and critical safety information remain available. Exploration hints can be manually requested without a compulsory trail of glowing footprints.

Social screens include friends, party, guild, factions and chat. Show recruitment policy, permission preview and explicit storage access before inviting a helper. The PvP entry panel states the three-single-item loss rule and requires opt-in. A defeat view offers killcam, spectate and leave. Loot roll UI shows distribution mode before entry, eligibility reasons and a final audited result. Class switching previews retained level, refunded points, disabled old abilities, fee and the new tree before payment.

All screens have loading, empty, error, offline, full, insufficient currency and permission-denied states with concrete recovery. Keyboard focus is visible, navigation works without mouse hover, tooltips can be pinned and text supports 100–200% scaling. Do not encode rarity or threat only by color. Provide subtitles with speaker names, separate dialogue/music/effects volumes, camera shake reduction, reduced flash mode, hold/toggle interactions, remapping and controller equivalents. Save accessibility settings independently of a character.

## Audio direction

Give each homeland a small instrument and environmental vocabulary rather than a stereotype. Water, market tools, foliage, stone resonance and distant creatures carry navigation. Ordinary work and speech should be intelligible under music. Enemy signatures need a distinctive preparatory sound followed by a spatial impact. A sound cue supplements, never replaces, a visual cue. Use occlusion for underwater and interior transitions without muffling essential dialogue beyond comprehension.

Maren's motif begins as an unfinished quick phrase and gains a quieter answering phrase when the living address is added. Mother's theme combines measured mechanical rhythm with several small answering voices; avoid constant triumphant music while she is damaged. Salarn's motif appears as two distorted fragments early, recognizable as one melody only after the archive reveal. Ashkarath's motif suggests repeated broken architecture and unresolved weight. The reunion resolves the two fragments without erasing the world themes. The homecoming allows ordinary ambience to lead before a restrained musical return.

Ambient dialogue priority is cinematic → main story → nearby personal conversation → work exchange → companion remark → barks. Side conversations pause or suppress when higher priority begins. No five NPCs speak over an archive revelation. Return visits vary lines using recorded events, not random claims about deeds the player never performed.

## Cinematic sequence list

| Sequence | Purpose and staging | Player control and exit |
| --- | --- | --- |
| Departure | A household detail, a practical reason and a view of the road. | Walk and choose a keepsake; skip spoken recap without losing purpose. |
| First clash | Start with camp intimacy, then impossible scale across the sky and landscape. | Controlled shelter escape; the camera never demands a fight against a god. |
| Road celebration | Returning faces use the repaired route; no new attack cancels success. | Move among short optional conversations. |
| Regional city | Bartle's wagon opens onto busy streets, services and unfamiliar goods. | Keep walking; the Guild notice waits. |
| Stillwater descent | An ordinary lake opens into valleys, fauna and maintained dry districts. | Supported capsule/route; allow looking and later skipping the transit. |
| Tree-city arrival | Old stone below living branches, with actual inhabitants crossing layers. | Public route and optional canopy views; no forced advanced skill. |
| Archive | Independent records assemble the original battle, chaos strike and two forms. | Inspect exhibits in any local order; essential conclusion is summarized clearly. |
| Mother answers | A small isolated terminal asks an old evacuation question. | Let her finish before optional questions; no instantaneous army activation. |
| Asgard ascent | Several inhabited terraces build anticipation before the broad capital view. | Reachable route and looking pauses; fast travel only after first arrival. |
| Swarm deployment | Mother braces, sends coordinated young, takes damage and recalls survivors. | Player performs meaningful crew protection during the display. |
| Fragment rescues | Enormous fights reveal brief coherent personhood, with measurable costs. | Essential interactions have accessible windows and retry checkpoints. |
| Prison escape | The enemy becomes fully present outside the broken seal. | Immediate battlefield purpose; no courier detour during emergency. |
| Reunion | Dragon and demon cease as separate manifestations; their Anima joins into Salarn. | Player has kept the working alive; short reveal returns control quickly. |
| Final strike | The earned player action kills Ashkarath while allies sustain the opening. | Class-specific execution, accessible input, no NPC replacement blow. |
| Homecoming | Familiar places show ordinary work, specific gratitude and lasting scars. | Side stories and normal adventures remain available. |

Frame and camera timelines, final line performances, shot counts and animation assignments still require full scene production records. This sequence list is their authored direction, not a finished cinematic asset package.

## October 17 character visual references

The new dragon must match Tylers supplied mockups exactly. The demon redesign starts from his existing mythic orange-warrior mask and his Bleach-inspired direction, with further original mockups/models through his generating and build chats. The specific model and mask files have not been inspected here. Preserve the approved divine story and do not infer a new player ancestry from a shared mask motif. The [visual authority records](data/visual_authority_updates.csv) distinguish these user directions from verified source assets.

## Detailed interface contracts

The expanded [HUD and menu design](38-HUD-Menus-and-Interaction-Design.md) specifies character customization, action slots, build previews, skill tracking, combo windows, functional enhancement swaps and recovery behavior. Its [interface explorer](Interface-Review.html) links screen, model and command records while preserving the existing HUD as the visual starting point.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
