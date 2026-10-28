# Reference pack: gathering tools, everyday gear, crafting stations, homestead props and item icons

Date: 2026-10-28. Status: researched, nothing built, nothing tested in our engine.
Look target: `docs/specs/rebuild/TARGET.md` (75% bold shapes with real light, 25% manly heroic anime appeal; readable play wins).
Rule for every reference below: it informs shape language, proportion and material only. We copy no design, mesh, texture, icon or name from any game, film or museum object. Each section repeats this where the risk is highest.

Labels: **QUOTE** = exact words from a page opened on 2026-10-28. **INFERRED** = my reading, not stated by a source. **OPINION** = an art call for Tyler to accept or reject.

---

## 1. Canon items this pack serves

All names below come from canon. Nothing here adds a new item.

**Tool belt (12 families)** — ch60 `60-Gathering-Tool-Belt-and-Input-Ownership.md`; `data/gathering_equipment_contract.json`; `data/items.csv` rows `TOOL_01_*` to `TOOL_10_*` (120 tool items).

| Family | Skill route (contract) |
|---|---|
| AXE | Woodcutting |
| PICK | Mining |
| FISHING_ROD | Fishing |
| FORAGE_SHEARS | Foraging |
| FIELD_KNIFE | Crafting, Hunting |
| FARMING_TROWEL | Farming |
| COOKING_KIT | Cooking, Alchemy |
| FIRE_KIT | Smithing, Firemaking |
| LAPIDARY_KIT | Gemcutting |
| INSCRIPTION_KIT | Runecraft |
| SURVEY_BRUSH | Relic Recovery |
| TENDING_GAUGE | Anima Tending |

**Tool tiers (material names, one per band)** — `data/items.csv`: Veyrite, Neralith, Kharzite, Tempered Osvyrite, Ilyrith, Shaerite, Drovant, Zhaurite, Evarite, Aunoryth. The pilot uses the Veyrite loan axe and pick (ch60).
Canon look notes: ch33 says "Veyrite belongs to the setting's native geology" and "is not automatically copper with a changed label"; Thaelun timber "has pale segmented trunks, layered fan leaves and flexible internal fibers".

**Utility slot: the field lantern** — ch19 `19-Mother-Sentinel-and-Living-Items.md`: "an old awakened survey lantern", "an old field instrument". It occupies the utility slot, lights route marks and talks a little.

**Packs and carrying** — ch13: 48 general bag slots, a 60-slot material pouch, a quest-object view (no bag items in canon). ch32: the opening includes "breakfast, packing, a keepsake"; "One parent adds something practical to the pack". ch25: "Player-owned material packs carried by helpers".

**Crafting stations** — `data/station_contracts.csv`: alembic, animal shelter, bench, cultivated bed, flow workstation, forge, hearth, inscription table, kiln, lapidary wheel. Safety rule: "Clear working footprint and reachable control".

**Homestead furniture and building pieces** — `data/items.csv` `BUILD_01_*` (Teral tier, level 1): Wall, Floor, Roof, Stair, Window, Door, Bed, Table, Chair, Storage Chest, Planter, Lamp, Anchor Platform, Workbench, Forge, Hearth, Kiln, Inscription Table, Lapidary Wheel, Alembic, Flow Workstation, Animal Shelter, Display Case, Lift Frame. Then 9 more tiers (Orushan, Kharvel, Lysovar, Veshan, Aelvar, Druven, Zharal, Eshvar, Vaelun) = 240 building items. Starter bench: "BUILD_01_WORKBENCH, Teral Workbench" (ch32). Assembly kits `M_CRAFTING_01..10` (Teral Assembly Kit first).

**Homestead and town scene props** — ch32 and ch44: family homestead, garden gate (`OPEN_HOME_GATE`), "a fallen washing line", "an abandoned delivery cart", stamped load, recovered delivery crate. ch11: "Old Crown Ford uses warm timber, cloth and practical patched stone."

**Item icons** — ch38: "Keep Layout A, void-glass materials, theme, icons, window structure". **Superseded:** Tyler dropped the void-glass look (DECISION-LOG 2026-10-27, line 39: new skin, same layout). ch11: gear shares "a scale and shading language" with characters; tooltips show rarity, tier, source.

**Gap: the "Teral traveller's kit".** Canon has no item by this name. "Teral" is the band-1 tier name for building pieces and the assembly kit. The only traveller's pack in canon is the farewell pack in ch32. See open question 1.

---

## 2. How the whole set should read (house rule for this pack)

OPINION, built from the quotes in sections 3 to 9:
- **One family = one silhouette.** Ten tiers share that silhouette and change material, trim and glow. A player should read "axe" at icon size before reading "Kharzite".
- **Big, chunky, heavy-handed.** Thick hafts, oversized heads, wide bevels. Tools held by a broad heroic body must not look like cutlery. This is the manly heroic side of TARGET (WoW and Diablo weight, not cute anime).
- **Real materials, simplified wear.** Wood grain, worn leather, forged metal with real light (the 75% B side). Wear is grouped into a few clear chips, not noise.
- **Alien woodland making.** Teral and Old Crown Ford objects are lashed, pegged and wrapped. Thaelun's pale segmented wood is the house timber, so tool hafts and furniture should show segment rings (INFERRED from ch33's trunk description).
- **Higher tiers gain Anima, not clutter.** Late tiers add inlaid crystal, faint glow lines and cleaner forged shapes. They never grow spikes that hide the family silhouette.

---

## 3. Gathering tools, family by family

### AXE (Woodcutting)
**Should read as:** a heavy felling axe that one strong person swings two-handed. Wide bit, short heavy poll, long curved haft.
**Real-world quotes:**
- Axe parts: "a head with a sharpened blade (also called a 'bit') attached to a handle (also called 'haft' or 'helve')" (Wikipedia, Axe).
- Felling geometry: "'cutting axes', which are used for felling, limbing, and bucking, have a shallow (acute) wedge angle" (Wikipedia, Axe).
- The bearded form: "It has a pronounced beard and finger notch to allow a 'choked' grip for precise control." (Wikipedia, Axe, carpenter's axe).
- A real toolkit set: the Mästermyr find "contained over 200 tools and blacksmith works or works in progress", including "One large broadaxe" (Wikipedia, Mästermyr chest).
**Stylised game reference:** 80.lv shows a hand-painted stylised axe "by Character Concept Artist Lipan Liu (Rock.D)" modelled in Maya and textured with "a combination of 3DCoat and Photoshop". Use it only to see how far a head can be enlarged; its painted finish is off-target for us (ch59 rejects the painted storybook finish).
**Links to look at:**
- https://en.wikipedia.org/wiki/Axe — the parts diagram and the photo row of axe types; compare felling axe and bearded axe head outlines.
- https://en.wikipedia.org/wiki/M%C3%A4stermyr_chest — photos of the Viking-age tool set: proof that a working kit has a family look.
- https://80.lv/articles/artist-explores-hand-painted-texturing-with-a-stylized-weapon-prop-made-in-3dcoat — how much the head can be enlarged against the haft.
**Shape, material, colour:** head about 1.3 to 1.5 times real size (OPINION; PROPOSAL, conflicts with DECISION-LOG 59/62 and OPEN-QUESTIONS 29; Tyler decides. DECISION-LOG says the model stays true to its data card and only icons widen, up to 1.4x); a short beard so it reads as "woodsman" not "war axe"; Thaelun haft with visible segment rings; leather wrap at the grip; Veyrite head with a dark forge scale and a bright ground edge.
**Avoid:** double-bit war axes (that is a weapon, not a tool); copying WoW or Diablo axe heads; thin camping hatchets.

### PICK (Mining)
**Should read as:** a long, heavy pick with one point and one flat blade, swung overhead.
**Quotes:** "has a pointed end on one side of its head and a broad flat 'axe' blade opposite."; "A normal pickaxe handle is made of ash or hickory wood" (Wikipedia, Pickaxe).
**Link:** https://en.wikipedia.org/wiki/Pickaxe — head photos; look at the curve of the spike and the mattock blade.
**Shape notes:** keep the axe and pick heads clearly different at icon size: axe = wide fan, pick = long thin crescent. Pick head heavier at the eye, slightly downswept tips. Stone dust in the crevices, not rust.
**Avoid:** double-spike picks at tier 1 (they read as weapons); exact copies of WoW's mining picks (WoW lists picks such as "Mining Pick" and "Hammer Pick" as profession gear; we take only the idea that a tool is visible gear).

### FISHING_ROD (Fishing)
**Should read as:** a long, simple pole rod with a line at the tip, no reel at tier 1. It suits the canon catch rule of "a timed tension release" (items.csv fish rows).
**Quotes:** "Only a rod, tenkara line and fly are necessary for tenkara fishing (no reel is used)."; "The rods normally range from 3.3 to 4.5 metres (11 to 15 ft) long."; "These rods were originally made of bamboo" (Wikipedia, Tenkara fishing).
**Link:** https://en.wikipedia.org/wiki/Tenkara_fishing — rod photos; look at the long taper and the bare tip.
**Shape notes:** Thaelun's segmented trunk is a natural bamboo stand-in (INFERRED). Segment rings, wrapped cord at the grip, a carved float. Higher tiers may add a simple wooden reel, then Anima-lit line guides (OPINION). Collapses to belt length when holstered (INFERRED need).
**Avoid:** modern carbon reels and chrome; a 4 m rod that clips through the camera (shorten to about 2.5 m in game, OPINION).

### FORAGE_SHEARS (Foraging)
**Should read as:** strong one-piece spring shears, the ancient kind, not office scissors.
**Quotes:** "some even have [spring] between the shanks to assist opening (especially for shears with straight handle)"; blade shears are listed as "for cutting an animal's fleece to harvest wool" (Wikipedia, Scissors).
**Related harvest tool:** the Japanese kama is "similar to a sickle or billhook" and enables "efficient cutting of crops" (Wikipedia, Kama).
**Links:** https://en.wikipedia.org/wiki/Scissors — gallery images of old iron shears and blade shears; https://en.wikipedia.org/wiki/Kama_(tool) — sickle profile, a possible higher-tier variant.
**Shape notes:** one bent band of metal with two wide leaf blades; big enough to read in one hand of a broad body. A cord loop at the bend.
**Avoid:** pivot scissors with finger rings (reads as tailoring, not wilderness).

### FIELD_KNIFE (Crafting, Hunting)
**Should read as:** a sturdy everyday belt knife in a sheath, clearly a tool, smaller than any combat dagger.
**Quotes:** "The flat grind makes the puukko a natural choice for slicing, cutting and whittling"; "The traditional material for the handle is curly (masur) birch."; "a sheath, which can usually be attached to a belt"; "an 'everyday knife' used for everything from hunting, fishing, and gardening" (Wikipedia, Puukko).
**Link:** https://en.wikipedia.org/wiki/Puukko — photos of blade, barrel handle and deep sheath.
**Shape notes:** barrel handle in segmented Thaelun, short straight-backed blade, deep leather sheath with a tie. Always worn on the belt; good "this person lives outdoors" signal.
**Avoid:** anything that reads as a kunai or combat dagger (Naruto feel belongs to weapons, not this tool).

### FARMING_TROWEL (Farming)
**Should read as:** a pointed digging blade with a chunky handle; can double as a root cutter.
**Quotes:** "a hand tool with a pointed, scoop-shaped metal blade and wooden, metal, or plastic handle"; "used for breaking up earth, digging small holes, especially for planting and weeding" (Wikipedia, Trowel). The hori hori: "The blade is made of concave-shaped carbon or stainless steel, making it ideal for digging and prying."; "one edge is serrated for cutting through roots and tough soil" (Wikipedia, Hori hori).
**Links:** https://en.wikipedia.org/wiki/Trowel ; https://en.wikipedia.org/wiki/Hori_hori — compare scoop trowel vs hori hori blade.
**Shape notes (OPINION):** take the hori hori route: a concave blade with one toothed edge reads tougher and more "frontier" than a garden scoop. Soil caked at the tip.
**Avoid:** plastic-handled garden-centre trowels.

### SURVEY_BRUSH (Relic Recovery)
**Should read as:** an archaeologist's kit: a stiff brush plus a small pointing trowel, tied together.
**Quote:** archaeology trowels "are used to scratch the strata in an excavation and allow the colors of the soil to be clear" (Wikipedia, Trowel).
**Shape notes (INFERRED):** canon names only a brush. A brush alone is tiny at play distance; a brush in a leather roll with a pointing trowel reads better. Flag in open question 4.
**Avoid:** paintbrush look.

### TENDING_GAUGE (Anima Tending)
**No real-world match.** Canon names the family only. INFERRED direction: a hand instrument with a crystal or dial that reacts to Anima, in the same "old field instrument" family as the ch19 survey lantern. Needs Tyler (open question 4). No references collected until he picks a direction, to avoid guessing.

### COOKING_KIT (Cooking, Alchemy)
**Should read as:** a nested camp set: lidded pot, pan, cup, spoon, strapped into one bundle.
**Quotes:** "A civilian mess kit usually contains at least a skillet, a kettle"; "Items are stored compactly by nesting them in other components." (Wikipedia, Mess kit). The camp oven "usually has three integral legs, a wire bail handle, and a slightly concave, rimmed lid", "so that coals from the cooking fire can be placed on top as well as below" (Wikipedia, Dutch oven).
**Links:** https://en.wikipedia.org/wiki/Mess_kit ; https://en.wikipedia.org/wiki/Dutch_oven — look at the legs, bail and rimmed lid; this silhouette reads "cooking" at any size.
**Shape notes:** a squat lidded pot with three short legs and a bail is the icon. When in use, a small tripod and pot appear at the fire. Dark seasoned metal, a wooden spoon tied to the side.
**Avoid:** modern aluminium shine (the article says kits are "typically constructed from aluminium"; ours is forged Veyrite).

### FIRE_KIT (Firemaking, Smithing)
**Should read as:** a small striker kit: steel, flint and tinder in a box or pouch.
**Quotes:** "A tinderbox, or patch box, is a container made of wood or metal containing flint, firesteel, and tinder"; tinder is "charred via pyrolysis to give it the low ignition temperature"; "The flint was sometimes chipped to provide a suitably sharp edge to obtain a spark" (Wikipedia, Tinderbox).
**Link:** https://en.wikipedia.org/wiki/Tinderbox — photos of boxes and C-shaped steels.
**Shape notes:** the C-shaped striker steel is the icon (one bold curved shape). A small pegged wooden box. Higher tiers: a crystal striker that throws coloured sparks (OPINION).
**Avoid:** matches or lighters.

### LAPIDARY_KIT (Gemcutting)
**Should read as:** a small cutting kit: a saw, grit pouches, a holding stick and a hand lap. The big lapidary wheel is a station, not the belt kit.
**Quotes:** "Cutting of harder stones is done with a diamond-edged saw."; "The grit material is typically diamond or, occasionally, corundum"; "Faceting requires equipment allowing for very precise adjustment of angle and location around the gemstone."; cabochons are "smooth-shaped gemstones without facets." (Wikipedia, Lapidary).
**Link:** https://en.wikipedia.org/wiki/Lapidary — photos of grinding wheels and faceting set-ups.
**Shape notes:** icon = a cut Aerul crystal held in a clamp or stick. Native crystal follows Anima lore, not Earth gem folklore (ch33).
**Avoid:** modern motorised gear on the belt kit ("Most modern lapidary work is done using motorized equipment" is a station-only idea for us).

### INSCRIPTION_KIT (Runecraft)
No real-world page opened for this family in this pass. INFERRED: stylus, ink pot, rolled hide. Gap noted for the next pass; it overlaps the rune and weapon reference packs.

---

## 4. The field lantern (utility slot)

**Should read as:** an old, sturdy field instrument that happens to be awake. Not a cute mascot.
**Quotes:** "Lanterns were usually made from a metal frame with several sides", "commonly with a hook or a hoop of metal on top"; panes "formerly were thin sheets of animal horn, or tinplate punched with holes or decorative patterns"; "animal horns were scraped thin and flattened to create a translucent window" (Wikipedia, Lantern). The Science Museum Group holds a "Lantern, tin-plate with horn reflectors", materials "iron, tin plate" and "windows, horn".
**Links:**
- https://en.wikipedia.org/wiki/Lantern — horn and pierced-tin lantern photos.
- https://collection.sciencemuseumgroup.org.uk/objects/co155085/lantern-tin-plate-with-horn-reflectors — real tin and horn construction.
**Shape notes:** a heavy frame with a top hoop; warm amber horn-like panes give soft, filtered light (fits the canopy light of TARGET C). Its "face" can be read from a cracked pane and a brass dial, with no added eyes (OPINION, keeps it an instrument). Survey markings around the base.
**Avoid:** glowing eyes or cartoon mouths; pumpkin or Disney-style living-object faces.
Note: Met Museum lantern record (https://www.metmuseum.org/art/collection/search/4739) was blocked (HTTP 429) and is not quoted here. Open it later.

---

## 5. Packs and carrying gear

**Should read as:** a working traveller's load: a frame or roll pack on the back, a hip satchel, tools hung where the hand can reach them.
**Quotes:** a haversack is "a bag with a single shoulder strap", "a sheet of canvas that folds around its contents (clothing, daily rations, and assorted personal items)", worn "with a haversack at his hip hanging from a shoulder strap" (Wikipedia, Haversack). The Mästermyr chest itself was "made of oak", "90 cm (35 in) long, 26 cm (10 in) wide and 24 cm (9.4 in) high" (Wikipedia): a real-world size for the Storage Chest and tool chest.
**Link:** https://en.wikipedia.org/wiki/Haversack — period photos of how the bag sits on the hip.
**Shape notes (OPINION):** the farewell pack (ch32) is a rolled bedroll plus a canvas satchel; the "something practical" from a parent can be a visible tied-on item. Keep it small: canon says the player silhouette must stay clear at max camera distance (ch11), so a giant backpack is out.
**Avoid:** modern hiking packs; packs that swallow the heroic shoulder line.

---

## 6. Crafting stations and the Teral workbench

**Bench.** "This is accomplished by making them heavy (Scandinavian and Roubo)"; "A woodworking vise holds work in its jaws, or compressed against a bench dog or holdfast."; tops are "solid hardwood, with tops laminated lengthwise" (Wikipedia, Workbench).
Link: https://en.wikipedia.org/wiki/Workbench_(woodworking) — photos of Roubo and Scandinavian benches; look at the thick top and big screw vise.
Shape notes: a very thick slab top of laminated Thaelun, splayed legs, one large wooden screw vise and a tool rack. The vise screw is the readable "this is a bench" shape.

**Forge.** "A forge is a type of hearth used for heating metals."; "Bellows or blower—a means for forcing air into the tuyere"; "The anvil serves as a workbench to the blacksmith" (Wikipedia, Forge).
Link: https://en.wikipedia.org/wiki/Forge — look at hearth, hood and bellows layout.
Shape notes: hearth plus hood plus bellows plus anvil as one footprint, so the canon "Clear working footprint" rule is met by design.

**Hearth, kiln, alembic, lapidary wheel, inscription table, cultivated bed, animal shelter, flow workstation.** Not separately researched in this pass. The forge and bench rules (one bold readable feature per station, clear footprint) apply. The flow workstation has no real-world analogue and needs Tyler (open question 6).

**Making real props, not generic ones.** Set decorator Ra Vincent on The Hobbit: "we don't have prop houses, but we have a lot of artisan glass blowers and furniture makers"; "all of the objects there were made specific to a specific design for that film"; "That wooden mug in the hand of a character in the film has to be intimately detailed and planned ahead of time." (Looper). Lesson (INFERRED): every Teral object should share one designed maker's language, planned ahead, not pulled from random kits.

---

## 7. Homestead props and furniture

**Avatar prop workflow (closest to our alien woodland).** Ubisoft's Matthew Grover on Avatar: Frontiers of Pandora props: "Normally things start with a basic grey block-out model that is the right shape and scale."; "considering materials, how it was made and how it will be used."; "Are we talking about a small bowl that the Na'vi have hand crafted or a large mechanical RDA structure?"; "I think carefully about making things look believable and functional so that they fit right into the world that is being created."; "I also look at many references as I go."
Link: https://www.ubisoft.com/en-gb/company/careers/locations/uk/news/5FWRBCekaVjJec13ZO7B3f/dev-spotlight-the-prop-art-of-avatar-frontiers-of-pandora-by-matthew-grover — look at the handmade bowls and lashed objects vs the hard machines.
Use: our homestead is the "hand crafted" side: lashed, carved, woven, worn by hands. Do not copy Na'vi patterns or forms.

**Stylised vs real.** 80.lv: "you exaggerate the shape of an object, you might enlarge it or remove a detail"; splinter detail "has been minimized and simplified in the stylized version to avoid the noisy feeling and to keep it clean."
Link: https://80.lv/articles/realistic-vs-stylized-technique-overview/ — the side-by-side stump comparison is the exact dial we want for furniture: real wood light, simplified chipping.

**Trim sheets for volume.** 80.lv medieval market: "For wooden pieces, I sculpted details in ZBrush, baked the normals, and created trimsheets". That scene aims at "a Ghibli-inspired look" with "visible brush strokes", which is off-target (ch59). Take only the trim-sheet method.
Link: https://80.lv/articles/medieval-market-a-detailed-guide-on-stylized-environment-art-in-unreal-engine — look at the trim layout and set-dressing density, not the colours.

**Scene props named in canon:** garden gate, washing line with cloth or board, delivery cart, stamped crate, family table set for breakfast, beds, storage chest, planter, lamp. Materials follow ch11 Old Crown Ford: "warm timber, cloth and practical patched stone".
**Bag End note:** Peter Jackson: "It felt as if you could open the circular green door of Bag End and find Bilbo Baggins inside." (Wikipedia, Bag End). The feeling we want for the homestead: lived in, owned, warm. No round doors or hobbit holes (that would be a copy).

---

## 8. Item icons

**Readability first.** Lorc's icon essay: "Readability before illustration."; "These icons are actually small illustrations."; on over-detailed icons, "they're just far too detailed and with far too little contrast."; at small size "they all become identical brown blurs."
Link: https://lorcblog.blogspot.com/2009/05/talking-about-icons.html — compare the clear and blurry examples.

**Rendered icon rules.** SS3D art guide: icons "should be recognizable, fit into the inventory square and visible on both light and dark background"; an outline helps, "it would make sense to choose the bright outline", because "a dark outline on the dark object does not help it's readability".
Link: https://ss3d.gitbook.io/art-guide/2d/ui-elements/icons

**Rim light.** 80.lv: rim light is "used to define the silhouette and separate the character from the background"; "It adds a clear edge highlight that improves readability, especially in darker setups".
Link: https://80.lv/articles/lighting-in-3d-art-why-it-matters-how-to-improve-it/

**Profession gear as visible items.** Warcraft Wiki: "Draconium Blacksmith's Hammer is a profession tool created with Dragon Isles Blacksmithing", slot "Blacksmithing Tool", with accessories such as "Smithing Apron". This confirms that a tool-slot system with its own icons is an established MMO pattern. We take only the pattern, never the art.
Link: https://warcraft.wiki.gg/wiki/Draconium_Blacksmith%27s_Hammer

**Icon recipe: superseded.** The old opinion here (bright thin outline on the void-glass slot) is replaced. The void-glass slot was dropped (DECISION-LOG line 39). The approved item-art recipe (DECISION-LOG line 62, the Neralith Longsword baseline) is: a Blender model true to its data card, rendered in Cycles on a transparent background, warm key light top-left and a cool rim; the icon may widen up to 1.4x; a per-size finish pass with a painted light-to-dark sweep, set-in material detail, cool rim, **dark outline** and glints; no grade colour baked in (the UI adds it). Tools use that recipe. Still useful from the old note: the family silhouette fills about 80% of the square, and 120 tool icons come from one camera rig, not 120 paintings (INFERRED).

---

## 9. How this fits the house style

- 75% B: real forged metal, wood and leather under real light; simplified wear; bold enlarged heads.
- 25% manly heroic: tools are thick and heavy enough for a broad heroic body. WoW and Diablo weight, never delicate or cute.
- C (alien woodland): Thaelun segmented wood, lashing and Anima-crystal inlay set the world apart from Earth tools.
- Readable play wins: one silhouette per family, visible at play distance and at icon size.
- Shared language: tools, furniture and stations reuse one trim sheet and one maker's detail set per tier (Teral, Orushan...), matching ch11's "scale and shading language".

## 10. Things Tyler may not be thinking about (INFERRED risks and savings)

1. **Volume.** Canon has 120 tool items and 240 building items. Ten unique models per family is not affordable. One mesh per family plus 10 material or trim swaps is (about 12 tool meshes, not 120).
2. **Where tools live on the body.** ch60 only says a temporary hand version appears and the combat weapon's look returns. Twelve tools all hung on the belt would bury the silhouette. Suggest: only the knife shows on the belt; others appear in hand when used.
3. **Grip sockets.** Each tool needs a hand socket and hold class. Use `docs/research/2026-10-19-weapon-skill-tool-handling-data.md` before modelling.
4. **Scale against the body.** The heroic body is large; real-size tools will look like toys. Set head size against the mannequin, not real measurements. PROPOSAL, conflicts with DECISION-LOG 59/62 and OPEN-QUESTIONS 29; Tyler decides.
5. **Station footprints.** Canon requires a clear working footprint. Block out each station in grey at true scale first (the Avatar workflow quote above), then check camera and collision.
6. **Existing assets.** ch59 notes a Studio Library with 16,732 catalogued rows. Check it for licensed tool and furniture meshes before building; log any use in `studio/ASSET-LICENCES.md`.
7. **Sound.** TARGET says tools carry the space. Each family needs a hit sound matched to its material tier; see `docs/research/2026-10-27-alien-world-sound-design.md`.
8. **Peoples.** Dragonite Ridge (ch50, ch51), the dwarven kingdom (ch53) and the Fishfolk (ch47) will need their own tool and furniture variants later. This pack covers only the Teral / Old Crown Ford maker look.

## 11. Open questions for Tyler

1. **"Teral traveller's kit"** is not in canon. Do you mean the farewell pack from the homestead (ch32), the Teral Assembly Kit, or a new starter bundle? A new item needs a canon decision.
2. **Tier looks.** Canon gives names (Veyrite to Aunoryth) but no colours or looks beyond Veyrite and Thaelun. Neralith is now decided by Tyler (blue-grey with dark veins, no glow; DECISION-LOG lines 58-62). A bands 1-5 palette proposal is in `2026-10-28-weapons.md` section 1.3. Do you want tools to share it?
3. **Tools on the body.** Show only the knife on the belt and others in hand when used, or show more?
4. **Tending gauge and survey brush.** No real-world model for the gauge. Should it share the field lantern's "old instrument" look? Should the survey brush be a brush-and-trowel roll?
5. **Icons.** Already decided by Tyler (DECISION-LOG lines 39 and 62): rendered 3D icons with the approved Neralith Longsword finish recipe and a dark outline; no void-glass slot. No question left.
6. **Flow workstation.** What should it look like? Canon names it with the "conductor" capability only.
7. **Field lantern face.** No eyes (an instrument with a cracked pane and dial), or a slight face?

## 12. Provisional budgets (INFERRED, untested)

Starting numbers only. They must pass a performance-check in our engine before they are real.
- Tool LOD0: 0.8k-1.5k triangles.
- Textures: one shared 2048 Teral trim sheet for wraps, rivets, lashing and wood trim.
- Metal is a band shader preset (one per band), never a dye channel.
- Dye masks go on cloth, leather and cord only.

## 13. Sources (all opened 2026-10-28)

Quoted:
- Wikipedia, Axe — https://en.wikipedia.org/wiki/Axe
- Wikipedia, Pickaxe — https://en.wikipedia.org/wiki/Pickaxe
- Wikipedia, Mästermyr chest — https://en.wikipedia.org/wiki/M%C3%A4stermyr_chest
- Wikipedia, Tenkara fishing — https://en.wikipedia.org/wiki/Tenkara_fishing
- Wikipedia, Scissors — https://en.wikipedia.org/wiki/Scissors
- Wikipedia, Kama (tool) — https://en.wikipedia.org/wiki/Kama_(tool)
- Wikipedia, Puukko — https://en.wikipedia.org/wiki/Puukko
- Wikipedia, Trowel — https://en.wikipedia.org/wiki/Trowel
- Wikipedia, Hori hori — https://en.wikipedia.org/wiki/Hori_hori
- Wikipedia, Mess kit — https://en.wikipedia.org/wiki/Mess_kit
- Wikipedia, Dutch oven — https://en.wikipedia.org/wiki/Dutch_oven
- Wikipedia, Tinderbox — https://en.wikipedia.org/wiki/Tinderbox
- Wikipedia, Lapidary — https://en.wikipedia.org/wiki/Lapidary
- Wikipedia, Lantern — https://en.wikipedia.org/wiki/Lantern
- Science Museum Group, Lantern, tin-plate with horn reflectors — https://collection.sciencemuseumgroup.org.uk/objects/co155085/lantern-tin-plate-with-horn-reflectors
- Wikipedia, Haversack — https://en.wikipedia.org/wiki/Haversack
- Wikipedia, Workbench (woodworking) — https://en.wikipedia.org/wiki/Workbench_(woodworking)
- Wikipedia, Forge — https://en.wikipedia.org/wiki/Forge
- Wikipedia, Bag End — https://en.wikipedia.org/wiki/Bag_End
- Looper, Ra Vincent on handmade Hobbit props — https://looper.com/191004/the-surprising-reason-why-every-prop-in-the-hobbit-was-handmade
- Ubisoft, Dev spotlight: the prop art of Avatar: Frontiers of Pandora (Matthew Grover) — https://www.ubisoft.com/en-gb/company/careers/locations/uk/news/5FWRBCekaVjJec13ZO7B3f/dev-spotlight-the-prop-art-of-avatar-frontiers-of-pandora-by-matthew-grover
- 80.lv, Realistic vs stylized technique overview — https://80.lv/articles/realistic-vs-stylized-technique-overview/
- 80.lv, Medieval market stylized environment guide — https://80.lv/articles/medieval-market-a-detailed-guide-on-stylized-environment-art-in-unreal-engine
- 80.lv, Stylized hand-painted axe prop — https://80.lv/articles/artist-explores-hand-painted-texturing-with-a-stylized-weapon-prop-made-in-3dcoat
- 80.lv, Lighting in 3D art — https://80.lv/articles/lighting-in-3d-art-why-it-matters-how-to-improve-it/
- Lorc, Talking about icons — https://lorcblog.blogspot.com/2009/05/talking-about-icons.html
- SS3D art guide, Icons — https://ss3d.gitbook.io/art-guide/2d/ui-elements/icons
- Warcraft Wiki, Draconium Blacksmith's Hammer — https://warcraft.wiki.gg/wiki/Draconium_Blacksmith%27s_Hammer

Tried, not quoted (blocked or failed): Met Museum lantern 4739 (HTTP 429), Detroit Institute of Arts horn lantern (HTTP 403), Wikipedia Fire striker, Shears and Backpack (fetch failed), Shacknews Samwise Didier article (no usable style quotes).

Canon files read: ch60, ch19, ch33, ch32, ch44, ch55, ch13, ch25, ch11, ch38, ch59; `data/gathering_equipment_contract.json`, `data/items.csv`, `data/station_contracts.csv`; `docs/specs/rebuild/TARGET.md`.
