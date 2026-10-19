# World look and dungeons: research report (rworld, Oct 12, 2026, evening)

For Tyler's game **Immersive Anima** (Godot 4.7.2, cel-shaded anime look, laptop RTX 4060 with 8 GB). Two parts: **Part 1, the world look** (what the Lord of the Rings films did, and how it turns into rules for our 8 km world) and **Part 2, dungeons** (what makes them feel alive, the data kit, the first test dungeon, the loot curve).

**How to read the marks:** every fact from the web has a link. **[inference]** is my own reasoning. Everything is **inspiration only**: principles in my own words, no names, shapes or text copied. Nothing here is adopted until Tyler says yes. Two pictures sit in `pictures/` (`test_dungeon_layout.png`, `loot_curve.png`).

## Bottom line (read this if nothing else)

1. **The films got their look by making the land and the buildings agree.** Real mountains, valleys and forests were picked for each place, buildings grew out of the local material and shape, and every place had its own light. That's cheap to copy in a game: one palette, one light mood and one building language per region, set before building.
2. **Distance is made from layers, not detail.** Big physical models ("bigatures") and painted or photographed backdrops carried the sense of vastness. For us that means fog, mist in valleys and 2-3 value bands (near dark and warm, far light and cool), plus landmarks. It costs almost nothing on the 4060.
3. **The Rings of Power dungeon look comes down to four rules:** the mountain matters more than the architecture; one strong light falls off into darkness; every culture has its own kind of lamp; and scale is shown with small "anchors" (a plant that reaches a knee, a tiny lamp, a figure on a bridge).
4. **Good dungeons are a shape you can remember plus a loop and a shortcut**, with calm after tension, light as a resource, and life that has a food source. All of it fits in data.
5. **Our kit:** rooms are small data pieces on a 4 m grid with sockets, spawn slots and light slots; a dungeon is a list of placed pieces plus tables (creatures, people, boss, loot). Grottos, tunnels and dungeons are three sizes of the same thing.
6. **First test dungeon: `dungeon_02_door`** (NE foothills, 109 m up, 2.8 km from the garage). 2 floors, about 14 pieces, one boss, 5 chests. Plan and checks are in Part 2. **Loot respects Tyler's "no random gear" rule:** prizes are materials, keepsakes, cosmetics and recipe pages. Gear rarity waits for chunk I and his yes.

---

# PART 1: THE WORLD LOOK

## 1.1 What the films did, and what we take from it

| # | What they did (source) | The principle, in our words | What we do |
|---|---|---|---|
| 1 | Jackson wanted to avoid the "softness" of all-digital worlds and built the world physically, using digital work to hide seams ([ASC, Fellowship](https://theasc.com/article/lord-of-the-rings-fellowship-of-the-rings-vfx/)) | Start from something solid and believable; add magic on top | Build landforms with real-looking relief first (done in stage 1); add glow and fantasy only where it marks something real |
| 2 | Backdrop photos came from a photographer who shot sunrises, sunsets and vistas across New Zealand; Tolkien described places at their most striking time of day ([ASC](https://theasc.com/article/lord-of-the-rings-fellowship-of-the-rings-vfx/)) | Show each place at its best hour; light is the mood | Give each region a "signature hour" (home = low gold sun, plateau = pale dawn mist, range = hard backlight) and make the sky, fog and sun colour match it |
| 3 | Real landscapes stood in for places: a volcano for two different regions, a former minefield desert for a gate; the aim was "historical authority", not fantasy ([Wikipedia, production](https://en.wikipedia.org/wiki/Production_of_The_Lord_of_the_Rings_film_series)) | Pick terrain that already feels like the place | Match each region's terrain shape to its mood before dressing it (cliff bands for the range, flat wide water for the floodplain) |
| 4 | About 70 big miniatures (sources say 68 or 72), built at 1/12 to 1/166 scale, with rock cast from a real coastline ([ASC](https://theasc.com/article/lord-of-the-rings-fellowship-of-the-rings-vfx/), [Wikipedia](https://en.wikipedia.org/wiki/Production_of_The_Lord_of_the_Rings_film_series)) | Real rock shapes look right at any size | Use real-looking erosion and ledges in terrain; copy the "shape language" of one real landform per region [inference] |
| 5 | Hobbiton was built almost a year early and 5,000 m³ of earth was moved so it would look grown-in ([Wikipedia](https://en.wikipedia.org/wiki/Production_of_The_Lord_of_the_Rings_film_series)); costumes were faded and dirtied to look lived in | Places look lived in because they were there before the camera | The home clearing needs age: worn paths, moss on stone, plants already growing on the garage and gazebo |
| 6 | Each culture had its own visual language: leaves and flowers for one, geometry for another, horse and sun motifs for a third ([Wikipedia](https://en.wikipedia.org/wiki/Production_of_The_Lord_of_the_Rings_film_series)) | Buildings grow out of a people's land and material | One shape motif and one material per region (see 1.3) |
| 7 | Concept art came first: the lead artists joined in Nov 1997, paintings were shown in story conferences, and storyboards followed ([Wikipedia](https://en.wikipedia.org/wiki/Production_of_The_Lord_of_the_Rings_film_series)) | Paint the place, then build it | Our concept-first way already matches; Tyler's reference pictures come first (see PROMPTS.md) |
| 8 | Previs (rough planning shots) was heavy, about three hours per film, and a chase was planned at 140 shots then cut to 80 ([ASC](https://theasc.com/article/lord-of-the-rings-fellowship-of-the-rings-vfx/)) | Plan the journey before building it | Plan the "walk" across regions (a route with set-piece views) before filling stages 2-3 |
| 9 | Forced perspective did 60-70% of the size-difference shots in camera ([ASC](https://theasc.com/article/lord-of-the-rings-fellowship-of-the-rings-vfx/)) | Cheap tricks beat expensive ones when the camera is fixed | For the 8 m giant: scale anchors near him (see 1.4) |
| 10 | Lighting was decided per place: a soft overhead light with slivers of hard sun for the forest ("spooky but not scary"), strong moonlight with hot backlight for the night battle ([ASC, Two Towers](https://theasc.com/article/a-fellowship-in-trouble-lord-of-the-rings-the-two-towers/)) | One motivating light source per scene, with a clear direction | One sun direction per region mood; backlight for the range; low fill in forest |
| 11 | Mist weakened the sun in one marsh and a slight magenta tint made it feel unnatural; one kingdom's colour was drained as its king weakened ([ASC, Two Towers](https://theasc.com/article/a-fellowship-in-trouble-lord-of-the-rings-the-two-towers/)) | **Colour tells the story:** unnatural tint = wrong place, drained colour = decline | Violet-crack zones get a magenta-violet tint and lower saturation; healthy zones stay saturated |
| 12 | The grade removed the red wash in the blacks, kept key production colours and slightly softened blacks to keep shadow detail ([ASC, Two Towers](https://theasc.com/article/a-fellowship-in-trouble-lord-of-the-rings-the-two-towers/)) | Clean blacks, protect the signature colours | Keep shadows tinted (not grey), keep each region's 2-3 signature colours safe from the grade |

**What I could not confirm (be honest):** a place-by-place colour chart for the films (warm green homely, cold blue eerie, golden elegant). The pages gave faction **costume** colours, the marsh tint, the desaturated kingdom, and the cool night battle, but not a grade chart for every land. The "warm homely / cool eerie / gold elegant" idea is the common reading and a good rule for us, but it's **[inference]**, not sourced.

## 1.2 Colour and light: our region palettes

Pick **one warm and one cool value band, plus 2-3 signature colours, per region**. Keep the world saturated (our monsters rule "fierce comes from contrast, not grey mud" already says so) and let **fog colour** do the cooling, not a grey grade.

| Region type (what exists in the 8 km world) | Mood | Signature hour and light | Palette (from the game's own biome colours) | Fog and sky |
|---|---|---|---|---|
| **Home clearing and glowcanopy jungle** | homely, grown-in, safe | low gold sun through canopy gaps, warm shadows | warm green, sand (clearing `#f0e3b2`), trail brown | thin warm haze, shafts near the clearing |
| **Floodplain and river** (Lumen River, sandbars, oxbow, SW lake) | wide, calm, mirror-still | dawn or late afternoon, long reflections | teal water, peach sandbars, reed olive | low mist on the water, clear above it |
| **Veilstep plateau mistwood** | eerie, quiet | pale dawn, sun weak behind mist | lilac-grey, bone white, violet slit-glow | thick low mist, magenta cast at night |
| **NE range, snow caps, pass, tepuis** | monumental | hard backlight, long shadows | blue-grey rock, white snow, ember accents | clear air up close, blue layered ridgelines far |
| **Cliffs, scree, grotto mouths** | threshold to somewhere else | side light that dies a few metres inside | mossy grey-green, dark openings | cooler, damper air at the mouth |
| **Other regions (Sefarrun, Skyspine, Hollowmaw)** | each its own culture | gold hour for the city, cold clear for the snow, red-violet for the canyon | gold salt-stone, ice blue, schist violet | from their existing builds |

## 1.3 Inspiration brief per region type (what to borrow, in our words)

- **Home (homely).** Borrow "grown-in": the oldest things (garage, gazebo, trail) get the most moss, wear and plants; new things are clean. Round, soft shapes near home, sharper shapes the further out. Light: warm, low, many small pools of light at dusk.
- **River (calm).** Borrow "the water is the road": a long calm line that leads the eye to the next landmark, with reflections doubling every landmark. Keep one clear sightline down the river at the start of each reach.
- **Plateau (eerie).** Borrow the marsh lesson: mist weakens the sun, a faint wrong-colour tint says "not safe". Things appear slowly out of mist (the strider turning its head is this idea).
- **Range (monumental).** Borrow the miniature lesson: real rock logic (strata, ledges, shattered ridges) and layered ridgelines, each ridge a lighter and cooler band than the one in front. A single hard-lit peak is the landmark.
- **Grotto and tunnel mouths (threshold).** Borrow framing: the mouth is an arch you see through, light falls off fast, and the first metres inside are the darkest transition. Sound changes before light does.
- **Built places (Sefarrun-type).** Borrow "culture = land + material": the buildings use the stone and shapes of their own land, and each culture has its own lamp colour (see Part 2).

## 1.4 Rules for the next 8 km stages

**Water (stage 2)**
1. **Colour by reach,** not one blue: clear teal where fast, green-gold in still oxbows and the lake, peach edges on sandbars.
2. **Every waterfall and rapid gets mist** (a soft low cone, not volumetric fog) so it is visible from far.
3. **River = the visual road.** At every bend, a landmark sits in the view downstream.
4. **Join the ring's river ends** to the new river (the terrain report says they are 0.6 km and 1.8 km off): a river that ends in a wall breaks the "real land" illusion.

**Flora spread (stage 3)**
1. **Tended to wild:** density and age by distance from home (cared-for and open near the clearing, thicker and tangled farther out).
2. **One tree silhouette per region** so the plant shape tells you where you are from a distance, not only the colour.
3. **View corridors:** leave open slots along rivers, ridges and trails so landmarks stay visible; a forest everywhere hides the world you built.
4. **Scale anchors:** put small plants and rocks at knee height near trails and doors; the films used plants at knee or shoulder height to show how big a person is ([VFX Voice](https://vfxvoice.com/the-second-age-dawns-on-a-grand-scale-for-the-lord-of-the-rings-the-rings-of-power/)). It helps the 8 m Gorran too.
5. **Cost:** use batched plants (MultiMesh) with a visibility range and a cheap far swap (Godot docs below).

**Home clearing and safe zone**
1. **Edge feathering:** the keep-free 250 m should fade from tended to wild over about 100 m, not stop at a line [inference].
2. **A lit landmark** at home (the garage glow) visible from the dome edge at night, like the lit waypoints other games use.
3. **Warm light at home, cooler outside** (fog colour shift at the dome edge), so crossing the border is felt even before the chime.

**Landmarks**
1. **Every region gets one silhouette** you can name in one word and see from 1-2 km.
2. **The triangle rule:** a big triangular mass is the far landmark, medium ones hide or reveal routes, small ones frame the path ([Source Gaming, on a CEDEC talk](https://sourcegaming.info/2017/11/25/holism-breath-of-the-wilds-golden-triangles/); secondhand, details unchecked).
3. **At any open spot, you should see 1 landmark and up to 3** [inference]. Check with a visibility test from the trail points.
4. **Night:** a landmark must also read at night (a light, a glow line), which a well-known open-world game also considered for its waypoints (same source).
5. **Pull, then payoff:** a landmark you can see from 1 km, reach in 10 minutes, and find something worthwhile at.

**Distance and fog**
1. **Ridgelines separate with valley mist,** not with more detail: height fog pooling in valleys, depth fog lighter and cooler with distance.
2. **Fog colour = horizon sky colour** at each hour, so the fall-off looks natural.
3. **Keep the far world mid-value, not pale.** The terrain report says distant mountains look pale through the 50% depth fog; use less depth density plus the height fog, and keep a cool darker band for the far range [inference].

## 1.5 Godot techniques on the RTX 4060 (cel-shaded)

| Technique | What it does | Cost on the 4060 | Note |
|---|---|---|---|
| **Depth fog + height fog** in Environment | Distance fade and valley mist | Almost free | Height fog applies "below a height regardless of distance"; both have curves ([environment docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/environment_and_post_processing.rst)) |
| **Aerial perspective / sun scatter** (fog toward sky colour, toward the sun) | The natural horizon look | Almost free | Per docs, aerial perspective tints fog toward the sky colour; sun scatter tints toward the light ([same](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/environment_and_post_processing.rst)) |
| **Sky gradient** (ProceduralSkyMaterial) or a painted sky (sky shader) | Mood per hour | Low | Compute painted art once in the cubemap pass (from the project's Oct 11 note, `research/2026-10-11-blender-godot-deep-tricks-round2.md`; not re-read here) |
| **Per-region mood swap** | Tween one Environment's fog colour, sky colour, ambient, saturation as the player crosses a region edge | Almost free [inference] | The docs describe priority (camera > world environment) but not runtime swapping, so tween the values of one Environment rather than swapping resources, and test |
| **Adjustments:** brightness, contrast, saturation, or a small colour LUT | Per-region grade (cool, magenta, drained) | Low; keep the LUT small | Applied after tonemapping; keep LUT resolution low ([docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/environment_and_post_processing.rst)) |
| **Volumetric fog in pockets** (FogVolume) | Real light shafts and mist near the player | Medium; cost rises with volume size and depth; Forward+ only | Range is finite, so combine with normal fog; set unneeded lights' fog energy to 0 ([volumetric fog docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/volumetric_fog.rst)) |
| **Fake god rays** (additive cone or plane meshes) | Cheap light shafts anywhere | Low (watch overdraw) [inference] | Fine for far shafts; use volumetric only near the player |
| **Visibility ranges** (swap detail for a flat impostor or merged mesh at distance) | Distant flora and set pieces | Saves draw calls | Hysteresis margins stop flicker; "Disabled" fade is the fastest; alpha fades force transparency ([docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/visibility_ranges.rst)) |
| **Far backdrop** (the existing `backdrop_hub8k`) | Mountains past the playable edge | Already built | Keep it cooler and darker than the near range |
| **Cel recipe** from the project notes | Flat colour that lasts | n/a | Tonemap Linear, SSAO/SSIL/SSR off, fog off or lightly tinted, glow low; hull outlines on characters and props only (same project note, not re-read here) |

**Limits:** no source gave millisecond numbers for these on a 4060. Cost words above are qualitative. The only real check is the F3 frame time from Tyler's GPU run (stage 1b); put every effect behind a setting so it can be switched off.

## 1.6 Known weak points (from the terrain report) and how this report answers them

| Weak point | Answer |
|---|---|
| The range reads as one smooth massif | Layered value bands and valley mist (1.4); three named peak silhouettes; cliff-band material (terrain agent) |
| Distant mountains look pale through 50% depth fog | Less depth density, more height fog, a cooler darker far band (1.4) |
| Only OpenGL renders here, no real GPU numbers | Keep effects switchable; Tyler's stage 1b run gives the numbers |

---

# PART 2: DUNGEONS

**Scope (Tyler):** start with **one** test dungeon; the kit is built so more dungeons are data plus pieces. The world already marks **2 dungeon doors, 5 tunnel systems (2 mouths each) and 14 grottos** ([`proj/data/caves/mouths.json`](file:///home/claude/w/wk_terrain/proj/data/caves/mouths.json)).

## 2.1 Dungeon look rules (the Rings of Power halls, as principles)

The show's underground halls are the look Tyler wants. These are the lessons, in our words, with how each becomes a rule for a cel-shaded dungeon.

| # | What they did (source) | Rule for us |
|---|---|---|
| 1 | The production designer wanted the mountain to feel more important than the architecture; the dwarf halls are built to "bring out the beauty within the stone" ([VFX Voice](https://vfxvoice.com/the-second-age-dawns-on-a-grand-scale-for-the-lord-of-the-rings-the-rings-of-power/), [AWN](https://www.awn.com/vfxworld/massive-creative-fellowship-behind-lord-rings-rings-power)). Interview coverage in the search results says the rooms are mostly bare rock with the architecture growing out of it (page not opened, so treat as reported) | **Rock first.** Walls are cave rock with carving as bands, pillars and thresholds, not wallpaper. One carved feature per room, never every surface |
| 2 | Concept art of the mines used single-source light falling off into darkness, like old painted scenes ([ASC](https://theasc.com/articles/forging-realms-rings-of-power)) | **One key light per room, with a dark falloff.** Two or three value bands, and let corners go nearly black |
| 3 | Every culture had its own lamp: open flame for the dwarves, seeded glass for the elves, torches only for orcs, oil lanterns for another people ([ASC](https://theasc.com/articles/forging-realms-rings-of-power)) | **A lamp language per faction.** Each dungeon people has one light colour and one lamp shape, so you know who made a place from its light |
| 4 | The Khazad-dûm set was a single huge volume layered vertically, with cascading waterfalls and a modular kit for dwellings ([Wētā FX](https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power)); an interior waterfall was staged to suggest a fall through many levels ([VFX Voice](https://vfxvoice.com/the-second-age-dawns-on-a-grand-scale-for-the-lord-of-the-rings-the-rings-of-power/)) | **A vertical void** in the middle of each big dungeon: a shaft you see across, with bridges, ledges and a waterfall or lightfall through it. Modular pieces for the homes around it |
| 5 | Scale was kept readable with "scale anchors" (plants at knee height, depth-of-field, atmosphere) because rock and trees make scale hard to read ([AWN](https://www.awn.com/vfxworld/massive-creative-fellowship-behind-lord-rings-rings-power)) | **Anchors in every big room:** a door, a stair, a knee-high plant, a tiny lamp, Echo's orb. Haze in the far end of big halls |
| 6 | The team wanted sets nearly fully in camera, opening into wide vistas only at key story moments ([AWN](https://www.awn.com/vfxworld/massive-creative-fellowship-behind-lord-rings-rings-power)) | **Tight, tight, reveal.** Corridors and small rooms, then the void. Don't show the big room until the player is meant to see it |
| 7 | A candle wall of 192 individually controlled flames, about 6.5 m high, was a set piece ([VFX Voice](https://vfxvoice.com/the-second-age-dawns-on-a-grand-scale-for-the-lord-of-the-rings-the-rings-of-power/)) | **One "lamp wall" per dungeon:** many small emissive points that pulse at random (cheap; no real lights) |
| 8 | A real cave was photographed in the dark with flashlights as the base for the underground look ([VFX Voice](https://vfxvoice.com/the-second-age-dawns-on-a-grand-scale-for-the-lord-of-the-rings-the-rings-of-power/)) | **Start from real cave geometry** (strata, collapses, flowstone), then carve |
| 9 | Practical lanterns near the actors lit the tunnel; overexposed lamps were restored later so they still lit the scene ([ASC](https://theasc.com/articles/forging-realms-rings-of-power)) | **Lamps are lights.** Where a lamp shows, it is the source. No glow without a real source (matches the project's no-neon rule) |
| 10 | No source I found described how glowing materials (mithril) were made | **Glowing ore:** emissive veins on one shared material per colour, glow marking something real (a mining node, a lamp, a crystal). Glow intensity 0.3-0.5, glow levels 1-3 and emission energy 2-5 are the starting recipe in the project's Oct 11 note `research/2026-10-11-blender-godot-deep-tricks-round2.md` (not re-read here) |

Also from the cave-horror film *The Descent*: light came only from what the characters carry; the colour started white and slid toward green and red as they went deeper, then returned to white at the end; the deepest blacks were kept so you can't tell what hides in the corners ([ASC](https://theasc.com/articles/the-descent-creepy-crawlers)). For us: **each dungeon has a colour journey** (entrance light → deep colour → the way out is bright again).

### Making it work cel-shaded on the 4060

| Need | How | Cost / risk |
|---|---|---|
| Flat banded light | `diffuse_toon` or the project's toon shader; flat ambient colour per room; 1 key + a few fills | Low |
| Many lamps | Real lights only near you: distance fade on each, shadows on the nearest few, spot over omni; static lamps as emissive only or baked ([lights docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/lights_and_shadows.rst)). Forward+ default: 512 clustered elements; 88 shadowed positional lights in the atlas; omni shadows cost more than spot | Medium; pick a budget (suggest ≤ 12 live lights near the player [inference]) |
| Global light | Start with **no GI**: flat ambient plus lights suits cel. If needed: baked LightmapGI for authored halls (cost paid at bake time, fewer light leaks, but baking is editor-only so it can't suit levels built at run time) vs SDFGI (works at run time, leaks cut with its occlusion option) ([GI docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/global_illumination/introduction_to_global_illumination.rst)) | Lock-in: baking ties a layout to its bake |
| Mist and shafts | Local FogVolume per big room (volumetric fog: Forward+, finite range, cost grows with volume size); additive cones for far shafts ([docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/volumetric_fog.rst)) | Medium; use only in 1-2 rooms |
| Many rooms on screen | Occlusion culling with baked occluders: best for interiors of many smaller rooms; add walls to break sightlines; don't move occluders ([docs](https://raw.githubusercontent.com/godotengine/godot-docs/master/tutorials/3d/occlusion_culling.rst)) | Low-medium; good fit for pieces |
| Outlines | Hull outline on characters and props; none on rock | Low |
| Threshold | Tween the Environment (ambient, fog colour, saturation) over the first 6-10 m inside the mouth [inference] | Almost free |

**Unmeasured:** none of these has real millisecond numbers on the 4060. The test dungeon is where we measure.

## 2.2 Principles: how dungeons hold together and feel alive

Each row: the idea, a game example, a film example, a real-life example, and what we do.

| # | Principle | Game | Film | Real life | What we do |
|---|---|---|---|---|---|
| 1 | **One shape you can remember** (a hub, a void) | A Zelda-era analysis praises hub-and-spoke rooms you return to repeatedly because they build a mental map ([Zelda Dungeon, on Mark Brown's series](https://www.zeldadungeon.net/check-out-this-video-exploring-the-zelda-series-puzzle-box-dungeons/)) | The dwarf realm is one enormous vertical volume ([Wētā FX](https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power)) | A huge underground city with a central well about 55 m deep, up to 18 levels, uses sorted by depth: living above, storage below ([Wikipedia, Derinkuyu](https://en.wikipedia.org/wiki/Derinkuyu_underground_city); figures vary by source) | Every dungeon has one **hub void** and 2-4 spokes |
| 2 | **Loops and shortcuts** | Dark Souls-style worlds stay connected through shortcuts that cut past cleared ground; checkpoints should sit near shortcuts and not be so far apart that progress feels erased ([Game Developer](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-one-)) | n/a | The city's levels connect by hallways with stone doors that open from the inside, plus about 50 air shafts ([Wikipedia](https://en.wikipedia.org/wiki/Derinkuyu_underground_city)) | Each dungeon has at least one loop and a **one-way shortcut door** you open from the far side; a rest/save point just before the boss |
| 3 | **Keys and gates stay inside the dungeon** | Zelda small keys are tied to their own dungeon, which keeps each one self-contained; skippable key items were an early flaw ([Zelda Dungeon summary](https://www.zeldadungeon.net/?p=27509)) | n/a | Doors that only the inside can open decide who gets in | Gates reference ids local to the dungeon; any ability gate (glide, dash) lists its fallback |
| 4 | **A guaranteed path, with side rooms** | Spelunky builds each level on a 4×4 grid from hand-made room templates, with a guaranteed route from entrance to exit; treasure and monsters are placed afterwards by chance, with treasure favouring walled-in spaces and enemies avoiding cramped ones ([GameDev.net](https://gamedev.net/blogs/entry/2249558-the-full-spelunky-on-spelunky-xbla), [search summary of a GMTK video](https://amara.org/subtitles/p6MHlmreohsY/en-gb/1/download/How%20and%20Why%20Spelunky%20Makes%20its%20Own%20Levels%20%20Game%20Makers%20Toolkit.en-gb.txt)) | n/a | n/a | Our pieces carry **slots** (loot, spawn, node, npc, prop); the dungeon file picks what fills them. A check proves the path is walkable |
| 5 | **Pace: tension, then calm** | One critic found a famous dungeon crawl had constant danger with little relief, and stacked threats (poison, curses, minions) felt cheap ([Game Developer](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-one-)) | Wide vistas open only at key moments ([AWN](https://www.awn.com/vfxworld/massive-creative-fellowship-behind-lord-rings-rings-power)); a cave horror's light slides from white toward red and green ([ASC](https://theasc.com/articles/the-descent-creepy-crawlers)) | Caves alternate squeezes and chambers [inference] | Beat sheet per dungeon: threshold (calm) → tight (tense) → reveal (awe) → fight → **quiet cut** (camp, shrine) → boss |
| 6 | **Light as a resource and a mood** | A horror game drains the player's sanity in the dark and restores it in light, and the player can't fight back ([Shacknews review](https://shacknews.com/article/65701/amnesia-the-dark-descent-review)) | A cave film limits light to what the cast carries ([ASC](https://theasc.com/articles/the-descent-creepy-crawlers)), and review coverage says the sources dwindle as things get worse | Explorers rely on headlamps; the film crew photographed a real cave with flashlights ([VFX Voice](https://vfxvoice.com/the-second-age-dawns-on-a-grand-scale-for-the-lord-of-the-rings-the-rings-of-power/)) | Dark is a **tool**, not damage: dark rooms hide creatures and chests, the player's lamp (or Echo's orb) has a radius. No sanity bar |
| 7 | **Glimpse before you meet** | Reviews note the monsters are felt through sound and screen-edge views ([Shacknews](https://shacknews.com/article/65701/amnesia-the-dark-descent-review)) | Deepest blacks kept so you can't tell what hides in the corners ([ASC](https://theasc.com/articles/the-descent-creepy-crawlers)) | n/a | A creature is **heard, then seen across the void, then met**; claw marks and drips come before it. Sound before light |
| 8 | **Life with a food source** | S.T.A.L.K.E.R. simulates characters within about 150 m in full and everything farther in a simplified "offline" way ([Game Developer](https://www.gamedeveloper.com/design/a-life-an-insight-into-ambitious-ai)); Monster Hunter: World previews showed creatures that could be lured into fighting each other ([Game Revolution](https://www.gamerevolution.com/features/336811-monster-hunter-worlds-living-ecosystem-creates-unexpected-gameplay-e3-2017-preview)) | n/a | A sealed Romanian cave runs on bacteria that eat sulphur gases, feeding snails, centipedes and spiders, with 50+ species ([Discover Wildlife](https://www.discoverwildlife.com/news/environment/movile-cave)); most caves instead import energy via floods, bats and crickets, with fungus feeding small animals and cavefish near the top ([Cave Conservation](https://caveconservation.com/cave-wildlife/), [thesis](https://digital.library.txstate.edu/handle/10877/2514)) | **Ecosystem table:** every species names what it eats; every dungeon names its **energy source** (inflow water, bats from the surface door, glow-moss). Far-away creatures are just timers (the "offline" idea) |
| 9 | **Beauty that is also a trap** | n/a | n/a | Glow-worm larvae shine a steady blue light to lure insects into sticky threads; the glowing stage lasts about 300-350 days ([Wikipedia](https://en.wikipedia.org/wiki/Arachnocampa_luminosa), [Science Learning Hub](https://www.sciencelearn.org.nz/resources/2417-glow-worms)) | A glow ceiling over a lake: pretty, and the threads or lure creatures live there |
| 10 | **People who live there** | A famous side-scroller's town hub starts almost empty and comes alive as you find its inhabitants ([Fextralife wiki](https://hollowknight.wiki.fextralife.com/Dirtmouth)) | The dwarf realm was built as a populated, living place ([Wētā FX](https://www.wetafx.co.nz/articles/our-work-on-the-rings-of-power)) | A salt mine has about 2,500 chambers, an underground lake you can row on, and chapels the miners carved from salt ([Britannica via search](https://britannica.com/print/article/643273), [Wikipedia](https://en.wikipedia.org/wiki/Wieliczka_Salt_Mine)) | **People layer:** a lamp hall of homes, a shrine, a trader's alcove; states **thriving, abandoned, ruined**. The test dungeon uses *abandoned* (no NPCs needed) with 3-5 story props |
| 11 | **Light from the sky** | n/a | n/a | The world's largest cave passage has roof collapses (dolines) that let in sun and rain, a jungle on its floor and its own thin clouds ([Vietnam Tourism](https://www.vietnam.travel/things-to-do/son-doong-cave-subterranean-marvel-looks-out-world); size figures differ by source) | A **skylight room** with plants and mist: the one bright, green room in a dark dungeon |
| 12 | **Bosses: tells, room to move, phases that change the room** | Guides say attacks need clear animation or sound cues and an arena designed for the fight, and phases can change the arena itself ([Wayline](https://www.wayline.io/blog/crafting-legendary-boss-battles), general advice); a critic of a famous game found a boss in a cramped space with minions unfair ([Game Developer](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-one-)) | n/a | n/a | Reuse the existing boss rules (B0, L5) and add a **lair** that tells you about the boss first (see 2.3). Arena = a wide ring with pillars, never a corridor |
| 13 | **Chests you can trust, mostly** | The chest monster started in a tabletop game as a trap for greedy explorers; a good one is fair, with a tell ([PC Gamer](https://www.pcgamer.com/the-murderous-history-of-mimics), [AV Club](https://avclub.com/the-four-habits-of-highly-effective-mimics-1798247722)); in a famous action game a mimic sits askew or its chain lies the wrong way | n/a | n/a | About 1 chest in 8 is a mimic, always with a visible tell, and it pays one tier up |
| 14 | **Danger needs a matching reward** | A critic found enemies that were dangerous but gave few rewards felt punishing, not worthwhile ([Game Developer](https://www.gamedeveloper.com/design/cutting-through-the-fog-of-dark-souls-part-one-)) | n/a | n/a | The loot tier of a room follows its threat (the ring tier already in the monsters plan) |

## 2.3 The dungeon kit (data, not code)

**Goal:** a new dungeon = new data files plus a few new pieces. Everything below reuses the lock-ins already in the monsters plan: stable text ids (L6), structures stored as records in a list (L2), the attack-record shape (L3), the boss record (L5), the hunt log (L9), and the safe-zone records (L1).

### The rooms: pieces on a grid
- **Grid:** 4 m cells, one height step of 4 m **[inference]**. The dome and construction chunk (G) should use the same grid so one snap system serves both.
- **A piece** (`pieces/<id>.json`):

```json
{
  "id": "hall_hub_void_a", "kind": "room", "grid_m": 4,
  "cells": [[0,0],[1,0],[2,0],[0,1],[1,1],[2,1],[0,2],[1,2],[2,2]], "height_cells": 4,
  "sockets": [{"id": "s1", "cell": [1,0], "dir": "N", "type": "door_wide"},
              {"id": "s2", "cell": [2,1], "dir": "E", "type": "door_small"}],
  "slots": {
    "light": [{"id": "key", "pos": [6,10,6], "type": "skylight_shaft"}],
    "spawn": [{"id": "m1", "pos": [4,0,4], "family": "cave", "role": "predator"}],
    "loot":  [{"id": "c1", "pos": [10,0,2], "tier_floor": "fine"}],
    "node":  [{"id": "n1", "pos": [2,0,10], "kind": "ore"}],
    "npc":   [], "story": [{"id": "p1", "pos": [3,0,3], "kind": "bedroll"}]
  },
  "tags": ["vertical", "wet", "dark"], "scene": "res://dungeon/pieces/hall_hub_void_a.glb", "tri_est": 9000
}
```
- **Sockets** say what may join what (a wide door only meets a wide door or a ramp). A check refuses any open socket without a cap.
- **Slots** say where life goes; the dungeon file fills them.

### The dungeon file (`dungeons/<id>.json`)
```json
{
  "id": "dungeon_02", "door": "dungeon_02_door", "tier": 2,
  "floors": [{"index": 1, "y_m": 0}, {"index": 2, "y_m": -8}],
  "theme": {"palette": "carved_amber", "lamp_language": "open_flame_amber",
            "ambient": "#2a2420", "fog": {"colour": "#4a3d33", "density": 0.01}, "sound_bed": "deep_drip_hum"},
  "pieces": [{"id": "p01", "piece": "threshold_a", "pos": [0,0,0], "rot": 0, "floor": 1}],
  "links": [{"from": "p01.s1", "to": "p02.s1", "kind": "door"},
            {"from": "p09.s3", "to": "p02.s4", "kind": "shortcut", "one_way": true, "opens_from": "p09"}],
  "ecosystem": "eco_dungeon_02", "people": "people_dungeon_02",
  "boss": "boss_dungeon_02", "loot": "loot_dungeon_02", "secrets": ["p05.alcove"]
}
```
The dungeon's floors and piece cells are exactly what the cube map needs to draw a spinning, peel-able model (see 2.6).

### Ecosystem table (`ecosystems/<id>.json`)
- **Energy sources:** `{id, kind: inflow_water | surface_door | bats | glow_moss | chemical_vent}`. A check fails if a species has nothing it can eat.
- **Species:** `{id, role: producer | grazer | predator | scavenger | apex, eats: [..], lair_tag, active: day | night | always, territory_m, count: [min,max], family}` using the existing monster family ids where they fit (`cave` is a new family).
- **Cycles:** `{id, kind: glow_pulse | water_level | fungus_bloom, period_s}`; glow-moss pulses and water levels are cheap shader or timer changes, **not** simulations.
- **Day and night underground:** creatures keep the *surface* clock via the door (bats leave at dusk and return at dawn), so time still matters below ground. [inference, the real-life energy-import idea above]
- **Far creatures** are timers only (the "offline" idea); only those within about 100 m animate (matches the monsters plan's range).

### The people layer (`people/<id>.json`)
`{settlements: [{id, piece, state: thriving | abandoned | ruined, residents: [{npc_id, home, routine}], shrine, trader, story_props: [3 to 5]}]}`. **Abandoned homes tell a story** with 3-5 props placed to be read in order (a half-packed bag, a lamp left lit, a barricade inside the door). No NPC code is needed for *abandoned*, so the test dungeon can have people without the NPC chunk.

### Boss template (`bosses/<id>.json`)
Use the monsters plan's boss record (L5) and add:
```json
"lair": {"arena_piece": "arena_ring_a",
         "tells": ["claw marks on pillars (p07)", "bone pile near the door", "a fresh nest in the side alcove"],
         "arena_changes": [{"below": 0.5, "change": "floor_cracks_glow"}],
         "rest_point_before": true, "first_clear_keepsake": "keepsake_dungeon_02"}
```
Rules: three tells before the door, a wide ring for the fight, and the second phase changes the room.

### Loot tables (`loot/<id>.json`)
See 2.5. Same format for chests, nodes, mimics and bosses, so adding a dungeon is adding a file.

### Underground adventure skills
**Ore, herb and fungus nodes are the same node records** as the surface ones from chunk B: `{id, kind, tier, respawn_s, table}`. A piece's `node` slot places one. Nothing new in code.

## 2.4 Three sizes of one kit

| Size | In our world | Pieces | Contents | Build effort |
|---|---|---|---|---|
| **Grotto** | 14 | 1 "pocket" piece (3 variants) | 1 node cluster, 1 small creature, 1 tiny story prop, 1 chest in 1 grotto in 3 | Tiny: data only after the first |
| **Tunnel system** | 5 (2 mouths each) | 4-8 (corridors, bends, one junction, one chamber) | A through-route between its two mouths (a shortcut under a ridge), a node vein, one patrol creature, a camp-sized story | Small |
| **Dungeon** | 2 | 14-40 over 2-3 floors | Hub void, loop, shortcut, ecosystem, people, boss, secrets, a loot table | Medium to large |

**Piece library, proposed first set (about 22 pieces, [inference]):** 2 thresholds, 6 corridor, bend and junction pieces, 3 small rooms, 3 big (hub void, arena, lamp hall), 3 pockets, 2 stairs or shafts, 2 settlement alcoves, 1 skylight room. The two dungeons, 5 tunnels and 14 grottos can all be built from it with different dressing.

## 2.5 The first test dungeon

**Pick: `dungeon_02_door`** at world (2178, 109.5, -1754), 2.8 km from the garage, in the NE foothills, opening toward 281° (west-ish). Reasons:
- It is the nearer of the two (the other, `dungeon_01_door` at (3098, 25, 2220), is 3.8 km out).
- It sits on dry stone foothills, which suits the **carved-hall look** (rock first, one lamp colour). `dungeon_01` sits low near water, so it can later be the **wet, glow-worm dungeon**: a different look from the same kit, a good proof that "more dungeons = data".
- It was moved in round 2 of the terrain, so check it still sits on a cliff cell before the cut.

**Cheapest way to enter:** build the dungeon as **its own scene** and enter it through a doorway at the mouth (fade and place the player at the threshold), instead of cutting a seamless hole in the terrain. That avoids terrain holes, makes baking and streaming simple, and the later tunnels can use the seamless route if wanted. **[inference]** The terrain report says holes are cut in stage 6, so this saves that dependency for the test.

**The plan** (see `pictures/test_dungeon_layout.png`): 2 floors, about 14 pieces:
- **A Threshold:** daylight fades over 6-10 m; the first sounds change here.
- **B Hub void:** open to both floors, with a bridge, a viewpoint and a pool below.
- **C Lamp hall:** abandoned homes, 2 chests, 3-5 story props.
- **D Fungus gallery:** ore and herb nodes, one predator den, glow-moss; the loop to C.
- **E Secret alcove:** real prize behind a secret door.
- **F Stair with a glow-worm ceiling:** the "beauty and trap" room.
- **G Quiet cut:** camp, shrine, rest and save.
- **H Boss arena:** wide ring, 2 phases, a stand-in body (the plan's B1 humanoid-rig boss at its size).
- **I Store-room:** one mimic chest with a tell.
- **Totals:** 5 chests (1 of them behind the secret door, 1 a mimic), 2 nodes, 1 boss with a first-clear keepsake, 1 loop and 1 shortcut: about 15-16 loot rolls per run.

**Pass/fail checks (written the way the project does them):**
1. Piece sockets all match; no open socket without a cap.
2. A walkable route exists from the threshold to the boss, and the graph has a loop; the shortcut opens only from the far side.
3. Every slot refers to a real species, node kind, loot table and prop.
4. Every species can reach an energy source.
5. A loot simulation of 10,000 rolls matches the table within tolerance, and pity never passes its hard cap.
6. Save and load: opened chests, node timers, boss state, rest point and pity counter all return.
7. Every glowing material has a real source (lamp, node, crystal), listed automatically.
8. The exit puts the player back at the door.
9. Frame time at the hub void is written down (60+ fps target; the real number from Tyler's laptop).
10. **Tyler plays 20 minutes** and answers: did the hub void read at first sight; did the shortcut feel earned; did the lair tell him something about the boss; was any room boring.

**Build in steps, each with its own gate:**
- **G0 Greybox:** boxes, the loop, data files, checks 1-3 and 8. No art, no creatures.
- **G1 Light:** one key light per room, lamp language, fog and threshold fade, check 7 and 9.
- **G2 Life:** creatures, abandoned people, the boss stand-in, checks 4 and 10.
- **G3 Loot:** tables, pity, chests, the mimic, checks 5-6.

**Rough cost (helper time, [inference], modelled on the monsters plan's estimates):** the kit loader and checks 2-3 h; greybox pieces 2 h; light and look 2-3 h; life 2 h; loot 1-2 h; total about **9-12 helper hours** and about 30 minutes of Tyler. No money spent (all local). Image-to-3D for dressed pieces is a separate, optional cost.

**What it needs first:** chunk A's drops and Bag; the monsters plan's attack kit (S4) and a stand-in boss (S6); chunk B's nodes. If those aren't ready, G0 and G1 can still run.

## 2.6 Loot: from insane to bad

**The rule that comes first:** the project's "no random gear" rule stands (the monsters plan uses fixed materials and trophies, and chunk I waits for Tyler to lift "no names or stats yet"). So this loot curve covers **materials, keepsakes, cosmetics, recipe pages, secrets and jokes**. When Tyler lifts the rule, a gear tier slots into the same table.

**What other games do:**
- **Named bands:** one big online game's wiki labels drops by chance: always (1/1), common (1/2 to 1/25), uncommon (1/26 to 1/99), rare (1/100 to 1/999), very rare (1/1000 or rarer) ([OSRS wiki](https://oldschool.runescape.wiki/w/Template:DropsLine/doc)).
- **Weighted tables:** designers roll against a table, often 3 to 7 tiers, which lets them re-balance a whole tier at once (a vendor glossary and blog pages in the search results, e.g. [track360](https://track360.io/glossary/pity-system); weak sources).
- **Dry streaks feel broken**, so a **pity counter** raises the chance after misses (soft pity) or guarantees the item at a limit (hard pity); an example is a 5% boss drop guaranteed within 30 kills ([track360](https://track360.io/glossary/pity-system); a vendor-style glossary, so treat the numbers as illustrative).
- **Junk with a joke:** one big online game's grey items are only for selling, and many carry flavour text ([Warcraft Wiki](https://warcraft.wiki.gg/wiki/Poor), [MassivelyOP](https://massivelyop.com/?p=542003)). We go further: junk has a use.
- **Mimics** and **danger-reward matching** are in the principles table.

**Our starting curve** (all numbers live in the loot file; see `pictures/loot_curve.png`):

| Tier | Chance per roll | One roll in about | Contents (no random gear) | Example feel |
|---|---|---|---|---|
| **scrap** | 38% | 2.6 | funny junk that has a use: burnable for a camp fire, grindable into pigment for the card maker, or fed to Echo for a banter line | "a suspiciously warm pebble" (placeholder) |
| **plain** | 36% | 2.8 | common materials: logs, ore, herbs | the daily bread |
| **fine** | 18% | 5.6 | better materials, dye colours, recipe-page fragments | a reason to open the next chest |
| **rare** | 6% | 17 | cosmetic parts, a companion skin, a pose, a photo backdrop, a named material | worth a photo |
| **prize** | 1.8% (with pity: about 1 in 40) | 56 | keepsakes: a placeable lamp for home, a trophy, a gold entry in the collection log | tell a friend |
| **jackpot** | 0.2% | 500 | a one-of-a-kind keepsake, or a **map secret** (reveals a hidden region or grotto on the M and cube maps) | the moment you remember |

**Where rolls come from:**
- **Chest:** 2 rolls. **Secret chest:** 3 rolls, never below *fine*, plus a lore note.
- **Mimic:** after the kill, 3 rolls one tier up (a fair trade for a tell you may have missed).
- **Boss:** a guaranteed *fine*, 3 rolls, and a **fixed first-clear keepsake** (a set drop, so everyone gets one memorable thing and nobody is shut out by luck).
- **Nodes:** their own small tables (plain and fine materials only).
- **Dungeon tier** shifts the weights up a notch per tier (tier 2 gives the numbers above, tier 0 and 1 less, tier 3 more).

**What it feels like (my own calculation, not a source):** a 16-roll run gives on average about 6 scrap, 6 plain, 3 fine, 1 rare, 0.3 prize and 0.03 jackpot. About 1 run in 4 shows a prize. With the pity rule (soft after 40 dry rolls, hard at 90) the wait averages about 40 rolls (a simulation of mine: 99% of waits end by roll 90), against a 99th-percentile wait of about 250 rolls with no pity. The jackpot has no pity, but every dungeon's first-clear keepsake means nobody leaves empty-handed.

**Keep out of the Bag clutter:** scrap stacks into one pile per kind, and a "use all scrap" button feeds the burn, grind or Echo uses. (Bag research is a separate report; this only asks that scrap not become inventory spam.)

**Jackpot moment:** a short sound sting, the glow of a lamp, Echo reacts, and the collection log marks it. No flashing screen and no spending of any kind: pity is there to protect players from bad luck, not to sell anything.

## 2.7 How it plugs into the rest

| System | Link |
|---|---|
| **Cube map (item 3)** | The dungeon file's `floors` and piece `cells` give each floor's footprint; the cube peels floors off one at a time and draws the cave layer under the holo map's height data. Needs no extra data beyond what the kit already stores |
| **Bag and drops (chunk A)** | Loot tables return item **definition ids**; drops go through the same pickup path as monster drops |
| **Crafting and collection log (chunk C)** | Scrap, fine materials and recipe pages feed the bench; every first-time item is logged; "gold" entries are prizes |
| **Adventure skills (chunk B)** | Underground ore, herb and fungus use the same node records; mining and foraging XP as on the surface |
| **Echo (chunk F)** | Echo's orb is the scale anchor and light radius, points to nodes and loot, and reacts to jackpots and mimic tells (banter rules apply) |
| **Dome and construction (chunk G)** | Same 4 m grid and placement records; a rest point may extend a small ward like a camp |
| **Monsters and bosses plan** | Attack records, telegraph kit and boss record are reused; the lair and the loot tables are the only additions |

## 2.8 Costs and lock-ins to watch

| Lock-in | Why it matters | Safe choice |
|---|---|---|
| **Grid size (4 m)** | Every piece snaps to it; changing later means re-making pieces | Decide now, share with chunk G |
| **Socket types and slot format** | All pieces and dungeons use them | Freeze the first version; only add optional fields |
| **Doorway scene vs seamless terrain hole** | Seamless adds terrain cuts, LOD pop and streaming | Doorway for the test; seamless later for tunnels if wanted |
| **Baked light** | A bake ties a layout to its bake | Skip GI at first; bake only finished dungeons |
| **Stable text ids** | Saves, the collection log and the map refer to them | Already a lock-in (L6) |
| **One loot-table format** | Chests, nodes, mimics, bosses all use it | One format from the start |
| **No random gear** | Tyler's rule | Tiers hold non-gear items; a gear tier needs his yes |
| **Honest glow** | No emissive without a real source | Checked by the automatic list (check 7) |
| **Light budget** | Many lamps cost frame time | A small live-light budget, the rest emissive or baked |
| **Save state** | Chests, nodes, boss, rest point, pity counter | Save them in the same save file as the rest (a small record each) |

## 2.9 Questions for Tyler (recommended answers first)

1. **Test dungeon:** `dungeon_02_door` (dry carved hall), entered through a doorway scene? *Recommended: yes.*
2. **Dungeon 1 later:** the wet glow-worm dungeon on the same kit? *Recommended: yes, as the second proof.*
3. **Loot tiers:** the six tiers above with no gear, scrap with a use, a map-secret jackpot? *Recommended: yes.*
4. **Pity:** soft after 40 dry rolls and hard at 90 on the prize tier, saved per character? *Recommended: yes.*
5. **Mimic:** 1 in 8 chests, always with a tell? *Recommended: yes.*
6. **People in the test dungeon:** abandoned homes with story props only (no NPCs yet)? *Recommended: yes.*
7. **Grid:** 4 m for dungeons, and the same for the dome's build mode? *Recommended: yes.*

## 2.10 What I could not verify

- **Costs on the 4060:** no source has frame times for fog, lights or occlusion on this card. All "cost" words are qualitative; the test dungeon and Tyler's F3 numbers settle them.
- **Rings of Power glowing materials:** no page I read describes how mithril or glowing stone was made. Our "glowing ore" rule is our own.
- **Per-region film colour charts:** not found (see 1.1). Sourced colour facts are the costume colours, the marsh tint, the drained kingdom, the cool night battle and the grade changes in the Two Towers article.
- **Rivendell and Lothlórien lighting:** the pages I read don't cover them.
- **Zelda "triangle rule" details:** secondhand through a translation of a Japanese talk; not checked against the slides.
- **Hollow Knight and Dark Souls claims:** the Dark Souls points come from one critic's opinion piece and one search summary; the Dirtmouth point is from a fan wiki. Treat as examples, not as developer statements.
- **Game boss design:** the sources were general guides. The Game Maker's Toolkit boss episodes were not readable.
- **Alien (1979):** results covered who designed what and the used-industrial sets, not lighting or corridor dread, so I did not use it for rules.
- **Real caves:** Naica's crystal cave and the Paris catacombs returned nothing. Figures for Derinkuyu and Son Doong differ between sources, so I used no exact sizes.
- **The 4 m grid, the piece counts, the beat sheet, the loot numbers, helper-hour costs and light budgets** are my own proposals, labelled [inference] or "proposal".
- **Pity numbers:** from my own 200,000-roll simulation of the rule described, not from a game's data.
- **Source quality:** several game-design pages are blogs, reviews, vendor glossaries or fan wikis (marked above); none is a developer postmortem.
- **Page safety:** none of the pages tried to give me instructions.

## What to build first

**The cheapest, highest-value step: G0 of the test dungeon, plus the region mood swap.**

1. **G0 greybox of `dungeon_02` (about 4-5 helper hours with the kit loader and checks 1-3 and 8).** Grey boxes, the loop, the shortcut, the hub void, entered through a doorway, with the piece and dungeon data files frozen at version 1. Tyler walks it for 10 minutes. This proves the kit, the shape and the pacing before any art or creatures. **Lock-ins to watch:** the grid, the socket and slot format, and the doorway-versus-seamless choice.
2. **In the same week, the per-region mood swap (about 1 helper hour).** One Environment whose fog, sky and ambient colour tween as you cross a region edge, using the palette table in 1.2. It costs almost nothing, and it is the biggest visible change for the 8 km world before water and plants arrive. **Lock-in to watch:** put every effect behind a setting until Tyler's GPU check gives real numbers.
3. **Tyler's side: make the concept pictures in `PROMPTS.md` (8 pictures, 4 batches),** so G1 (light and look) and the region moods are matched to a picture instead of guessed.
