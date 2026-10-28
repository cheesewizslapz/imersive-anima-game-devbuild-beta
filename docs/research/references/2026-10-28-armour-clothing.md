# Armour and clothing reference pack

Date: 2026-10-28. Status: research and references only. Nothing here is built or tested. Every "proposal" or "INFERRED" line is our own reasoning, not canon and not a quote. Tyler decides.

Look target: `docs/specs/rebuild/TARGET.md` (75% bold shapes and real light, 25% manly heroic anime appeal; readable play wins). Style mix from Tyler (2026-10-28): Dragon Ball Z, Solo Leveling, Naruto/Boruto, Jujutsu Kaisen, Reincarnated as a Slime, World of Warcraft, Diablo, Avatar, Lord of the Rings/The Hobbit. Not cute or feminine anime.

Rule for every reference below: it informs shape language, proportion, material and wear only. We never copy another game's or film's armour design one to one, and we never take names, emblems or assets.

---

## 1. Canon covered (what the references must serve)

All from `docs/review/full-game-design/`.

**Armour slots (ch13 line 29).** "Equipment slots are main hand, off hand, head, coat, gloves, legs, boots, mantle, two trinkets and one utility tool." So armour is six slots: Headguard, Coat, Gloves, Legguards, Boots, Mantle (`data/items.csv`, ids `EQ_01_HEADGUARD` to `EQ_10_MANTLE`). The Artificer's Device Bracer is a weapon, but it is worn on the forearm, so it touches the gloves region.

**Who can wear what (ch13 line 29, ch25 line 26, items.csv).** Every armour row has `allowed_classes: ["all"]`. Ch13: "Every class can wear any armor style through appearance, while its combat armor uses the class's supported fit." Ch25: "Race fit is a visual/rig concern, not a hidden restriction."

**No light / medium / heavy weight classes in canon.** Every Headguard, Coat and Legguards recipe uses the same mix: 3 plate, 2 cloth, 1 leather, made at the forge (`REC_EQ_xx_COAT` etc. in `data/recipes.csv`). Gloves, Boots and Mantle use 2 cloth, 2 leather, 1 fitting at the bench. Shields add plate and board. So canon has one armour line per slot per band. The "supported fit" per class is the only hook for a light/medium/heavy look. See open question Q1.

**Ten material bands and ten upgrade tiers, which are separate (ch01 lines 45-47, items.csv, `data/native_resource_names.csv`).** Tiers T1 to T10 need levels 1, 10, 20, 30, 40, 50, 60, 70, 85 and 100. The bands use the same level steps, which makes them easy to confuse. Canon: "Upgrade tier is separately T1 to T10" and "An item also has an equip level and a material family" (ch01 line 45). Below, "T1 Veyrite" means band 1. Metal stock per band, with the old placeholder name canon replaced (shown in brackets only as a colour hint):
- T1 Veyrite (River Copper / Copperwork)
- T2 Neralith (Hill Tin / Bronzework)
- T3 Kharzite (Red Iron / Ironwork)
- T4 Tempered Osvyrite (Blue Iron / Tempered Ironwork)
- T5 Ilyrith (Mire Silver / Silverwork)
- T6 Shaerite (Root Quartz / Quartzsteel)
- T7 Drovant (Deep Brass)
- T8 Zhaurite (Embersteel)
- T9 Evarite (Storm Nickel / Storm Alloy)
- T10 Aunoryth (Dawnstone / Dawn Alloy)

Cloth and leather per band: Teral, Orushan, Kharvel, Lysovar, Stillwater, Aelvar, Druven, Zharal, Eshvar, Vaelun. Hunted hide per band: Ruvashi Hide (Brush Hide), Kelvran Hide (Reed Hide), Kharusk Hide (Ironback Hide), Lysarel Pelt (Mist Pelt), Veshuk Scale (Mire Scale), Aelkir Chitin (Canopy Chitin), Druvok Plate (Deep Plate), Zharal Leather (Ash Leather), Esharu Flight Filament (Cloud Feather), Vaelkir Carapace (Dawn Carapace).

Canon warning (native_resource_names.csv): each stock "is not simply Earth metal under a renamed label". So the bracket names are hints, not rules. See Q4.

**Rarity (ch01 line 45, `data/rarity_rules.csv`).** D, C, B, A, S, Legendary. Rarity sets affix count (0, 1, 2, 3, 4, 4) and power multiplier (1.0 to 1.12). "Rarity controls affix budget and special-effect potential; tier represents development of that item. A D T5 weapon is possible." Ch11 line 61: "Do not encode rarity or threat only by color."

**Upgrade keeps the look (ch01 line 47).** "An upgrade preserves identity, dye, sockets and affix choices."

**Visible sockets (ch01 lines 49-51).** One enhancement slot at T2, two at T5, three at T8. "All equipment has dye channels, selectable visible components appropriate to its recipe and a cosmetic appearance collection. Appearance changes do not add stats." "Component names and silhouettes must match what is attached."

**Read and scale (ch11 line 41).** "The player silhouette remains clear at maximum normal camera distance. Race anatomy, clothes, hair and gear must share a scale and shading language."

**Bodies (ch13 line 7).** Two body bases per people, height within 10% of the race standard "so doors, mounted poses and clothing remain reliable". Clothing is not class-locked.

**Classes (`data/classes.csv`, ch01 line 33).** Warrior (impact and protection), Ninja (mobility and precision), Anima Weaver (shaping and control), Ranger (ranged positioning and tracking), Warden ("armored protection and recovery"), Wildcaller (living terrain and recovery), Artificer (prepared devices and disruption).

**Peoples (`data/peoples.csv`).** Human, Elf, Dwarf, Fish-folk, Dragonite (wings are "visual/short balance assists"), Orc ("descendants inherit pressure, not inevitable cruelty"), Asgardian (Old Discipline, runecraft, storm). Culture art direction already approved for buildings only: Dwarf = Rings of Power interior + Hobbit Erebor gate (ch53); Dragonite = Valyrian/Dragonstone (ch50-51); Fish-folk = Gungan city reference for architecture (ch47).

**Special sets.** Sentinel-pattern set, six armour pieces, level 70, base rarity A, from Mother's network service (ch19 line 23): "Their distinctive name and lattice details are exclusive to her work". Faction appearance sets: Sworn sells "an appearance set for twenty gold"; Exalted grants "a title, landmark ornament and cosmetic appearance" (ch01 line 95, ch13 line 49). Faction tabards are mentioned (ch01 line 95: "Representing an earned tabard").

**Hard canon limits on look.** Ch11 line 11 and line 95: do not replace the exact Warrior Orange mask; "do not infer a new player ancestry from a shared mask motif". Mother Sentinel must not become "a generic fantasy golem" (ch11 line 41).

---

## 2. Real armour history (the believable 75%)

These give us real construction to stylise. Bold shapes come from making the real parts bigger and simpler, not from inventing parts.

### 2.1 Padded cloth: the base layer for every class
- Wikipedia, Gambeson (https://en.wikipedia.org/wiki/Gambeson): a "padded defensive jacket" worn alone or with "mail or plate armour"; made by quilting into "padded cloth" from "layers of cotton, linen or wool".
- Royal Armouries, Mail (https://royalarmouries.org/collection/hundred-years-war/arms-and-armour/type/rac-narrative-1150.html): "A padded garment was often worn under the mail shirt to make it more comfortable and to act as a shock absorber."
- Use for: T1 Veyrite Coat and every light fit. The quilt lines give big readable stripes that light well.
- Shape: thick collar, quilted channels running down, slightly flared skirt at the hip. Puffy volume reads as strong, not soft, if the quilts are wide and straight.
- Avoid: thin quilting (noise at distance), pastel colours.

### 2.2 Mail: mid layer and sleeves
- Royal Armouries, Mail (same page): "A knee-length hauberk might be composed of between 28,000 to 50,000 links and take up to 100 days to construct." "A mail shirt could weigh about 13 kg (30 lbs) and even a suddenly unhorsed knight could quickly rise again, ready for combat."
- Wikipedia, Viking Age arms and armour (https://en.wikipedia.org/wiki/Viking_Age_arms_and_armour): "mail was very expensive in early medieval Europe, and would likely have been worn by men of status and wealth."
- Use for: visible sleeves, hems and skirts under plate from T2 up. It tells the player "this person has money and rank".
- Shape: never model rings. Use a normal map or a simple tiling pattern and a hard hem edge. INFERRED: at our camera distance a ring pattern turns into grey noise; a darker band with a bright edge reads better.

### 2.3 Brigandine and coat of plates: the "rivet" look for medium fit
- Wikipedia, Brigandine (https://en.wikipedia.org/wiki/Brigandine): "a garment typically made of heavy cloth, canvas, or leather" with "small oblong steel plates riveted to the fabric such that the fabric and rivets were present on the outside."
- Wikipedia, Plate armour (https://en.wikipedia.org/wiki/Plate_armour): full plate grew from the "coat of plates", "worn over mail suits during the 14th century."
- Use for: Ranger, Artificer, Ninja coats in the middle bands. The cloth stays the dye channel; rivet rows show the metal band colour.
- Shape: coloured cloth body with regular rivet rows. Big, evenly spaced rivets read at distance.

### 2.4 Full plate: the Warrior and Warden read
- Royal Armouries, Plate Armour (https://royalarmouries.org/collection/hundred-years-war/arms-and-armour/type/rac-narrative-1146): "a complete harness of plate armour for a man weighed about 60-70lbs and was not usually a problem." "A soldier in plate armour was still remarkably agile because the weight was distributed over the entire body." "Heat exhaustion through over-exertion was a problem."
- Wikipedia, Plate armour: a suit "would weigh around 15–25 kg (33–55 lb)," and the wearer could "jump, run and otherwise move freely." Named parts: "pauldrons with gardbraces to cover the armpits," "couters," "gauntlets," "poleyns, greaves, and sabatons," and "a cuirass (breastplate and backplate)." Also: "Full suits of Gothic and Milanese plate armour were worn on the battlefields of the Burgundian Wars."
- Why it matters for feel: heavy-fit characters can still roll and sprint. Real history supports fast heavy heroes. Show weight in the landings and the sound, not with slow movement.
- Shape: Gothic = fluted ridges and pointed edges (good for Diablo-like grim nobles, Asgardian and Dwarf lines). Milanese = smooth round surfaces (good for clean anime highlights on big shapes). INFERRED: Milanese-style smooth plates show anime rim light and specular best; save fluting for trim.

### 2.5 Pauldrons: the heroic shoulder
- Wikipedia, Pauldron (https://en.wikipedia.org/wiki/Pauldron): "a component of plate armor that evolved from spaulders in the 15th century"; "Pauldrons tend to be larger than spaulders, covering the armpit and sometimes parts of the back and chest"; on some suits "the pauldrons would be asymmetrical, with one pauldron covering less (for mobility)."
- Use for: the Mantle slot top (see Q2). Asymmetric shoulders are real history, so a big left pauldron and a smaller right one is believable and very heroic.
- WoW link: Samwise Didier on Warcraft's look, Shacknews (https://shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art): "It's been a lot of shoulder pads and a lot of work". (The article's text about his oversized shoulders, hands and feet is the writer's paraphrase, not his words.)
- Shape: shoulders are the biggest single shape on the heavy fit. Keep them clear of the head silhouette from behind (the camera mostly sees the back). INFERRED: WoW-scale pauldrons hide the face and hair from a three-quarter view; cap the top of the pauldron below the ear line so the anime head still reads.

### 2.6 Lamellar and Japanese armour: Ninja and some Weaver/Ranger looks
- Wikipedia, Lamellar armour (https://en.wikipedia.org/wiki/Lamellar_armour): "made from small rectangular plates (scales or lamellae) of iron, steel, leather"; "Lamellae can be made of metal, leather cuir bouilli, horn, stone, bone or more exotic substances"; "Lamellar armour is often associated with the samurai class of feudal Japan."
- Wikipedia, Japanese armour (https://en.wikipedia.org/wiki/Japanese_armour): plates "connected to each other by rivets and macramé cords (odoshi) made from leather and/or braided silk"; the cuirass "evolved into the more familiar style of body armour worn by the samurai known as the dō"; shoulder guards are "large rectangular shoulder protection made from iron and or leather plates"; helmets "made from iron or leather plates (from 3 to over 100 plates) riveted together"; the face guard is "an iron mask with an iron plate throat guard yodare-kake".
- Use for: Ninja medium/light fit. Laced rows give strong horizontal bands and a dye channel (the lacing). Canon chitin, horn and scale hides (Aelkir Chitin T6, Vaelkir Carapace T10) fit lamellar naturally, because real lamellae were made of horn and bone.
- Avoid: a literal samurai kit. Avoid face masks on the player that look like Warrior Orange's mask (ch11 canon limit).

### 2.7 Scale armour: Fish-folk and Dragonite
- Wikipedia, Scale armour (https://en.wikipedia.org/wiki/Scale_armour): "many individual small armour scales (plates) of various shapes", "arranged in overlapping rows resembling the scales of a fish/reptile or roofing tiles"; materials "included bronze, iron, steel, rawhide, leather".
- Use for: Fish-folk (wetland, water) and Dragonite (scaled people). T5 Veshuk Scale (Mire Scale) is the canon hide that makes scale coats.
- Shape: big scales on the chest and shoulders, small at joints. Scales point down so rain and the light both run off. INFERRED: a Dragonite wearing scale armour over scaled skin can lose its silhouette; use a different scale size and a cloth or metal border between skin and armour.

### 2.8 Norse-period gear: Asgardian (history, not myth)
- Wikipedia, Viking Age arms and armour: "Despite popular culture, there is no evidence that Vikings used horned helmets in battle"; the Gjermundbu helmet "has a "spectacle" guard around the eyes and nose which formed a sort of mask"; "It is likely that the average Viking fought whilst wearing ordinary clothing, with the shield as the only form of protection."
- Use for: Asgardian lines (runecraft, storm). Spectacle-guard helmets keep the eyes visible, which keeps anime eye appeal.
- Avoid: horned helmets and Marvel-style Asgard looks. Our Asgardians are a distinct people in canon, not the comic gods.

---

## 3. Game and film references (stylisation)

### 3.1 Diablo IV: grounded, believable, dark materials
- Blizzard, Diablo IV Quarterly Update March 2022 (https://news.blizzard.com/en-gb/article/23788294/diablo-iv-quarterly-updatemarch-2022): "The aim is for believability, not realism." "Believability comes through our use of materials". "The "old masters" pillar gives us a lens to filter our art through". Also "choosing where to add or remove detail to help the readability of the gameplay space".
- What we take: armour reads true because leather looks like leather and metal looks like metal. Detail is spent where the player looks.
- What we leave: Diablo's darkness. Our world is a lush violet-green woodland with filtered sun (TARGET.md). Grim plate in that light needs warmer cloth colours.
- Dye note (INFERRED, the GameSpot article on this was blocked, 403): split every armour texture into material masks (metal, leather, cloth, trim) so canon dye channels recolour only the right surfaces. This is the standard way to make dyes look believable.

### 3.2 World of Warcraft: modular body, shoulders, appearance collection
- Warcraft Wiki, Character model (https://warcraft.wiki.gg/wiki/Character_model): player models are "divided into pieces" that "can be toggled or swapped out"; "there are many items that replace a section of the model with an alternate, more armor-shaped version"; this "gives armor a less "painted on skin" look."
- Warcraft Wiki, Transmogrification (https://warcraft.wiki.gg/wiki/Transmogrification): players "replace the appearance of your armor and weapons with those of other items"; "You can only transmogrify armor items that are of your class's preferred armor class."
- Engadget, BlizzCon 2008 art panel notes (https://www.engadget.com/2008-10-10-notes-from-the-blizzcon-2008-art-panel.html): "one of the reasons starting Death Knight armor is colored like it is is to make it stand out against the Plaguelands." Also: "They also showed how they could change the look and feel of armor in simple ways".
- What we take: (a) mix of painted-on pieces (cheap) and mesh pieces (strong silhouette); (b) colour starter armour against its home region; (c) big shoulders as the class signature.
- Canon differs: WoW limits appearance by armour type. Our canon lets "Every class" wear "any armor style through appearance". Keep that.
- Lesson for T1: our starting area is green and violet woodland. INFERRED: T1 Veyrite copper and warm Teral cloth (orange, red, cream) stand out against it, the same way the Death Knight colours were chosen.

### 3.3 Lord of the Rings / The Hobbit (Weta): one culture, one armour logic
- PopMatters, "Making Cool Stuff the Weta Way" (https://www.popmatters.com/151918-making-cool-stuff-the-weta-way-2495911596.html), Daniel Falconer: the job "demands taking a broad view and developing a complete world on which a story plays out," and the team aimed for "reasons why things looked the way they did beyond a simple aesthetic choice."
- What we take: each people's armour comes from its history, materials and work. A Dwarf coat looks like a miner's coat made better. An Orc coat looks like hard country and pressure.
- Image leads (search result only, page blocked 403, not inspected): Weta Workshop Design Studio ArtStation galleries for The Two Towers (https://wetaworkshopdesignstudio.artstation.com/projects/GaNGx4) and The Return of the King (https://wetaworkshopdesignstudio.artstation.com/projects/182QKG). Look at how Rohan and Gondor differ in helmet profile and decoration while using the same body parts. Tyler should open these himself.

### 3.4 Anime heroic coats (the 25%)
- Wikipedia, Gakuran (https://en.wikipedia.org/wiki/Gakuran): "a uniform for junior high school and senior high school boys in Japan"; "a standing collar buttoning down from top-to-bottom"; "normally black, but some schools use navy blue"; "derived from the Prussian Waffenrock".
- Wikipedia, Haori (https://en.wikipedia.org/wiki/Haori): "A haori (羽織) is a traditional Japanese jacket worn over a kimono"; it resembles "a shortened kimono with no overlapping front panels."
- INFERRED (not checked on an official page): the Jujutsu Kaisen school uniform reads as a gakuran, and Solo Leveling's lead wears a long dark coat. I could not find an interview with the Solo Leveling character designer (Tomoko Sudo) about the coat. Treat both as Tyler's taste, not sourced design rules.
- What we take: the standing collar, a clean dark coat with one strong colour line, and a long open coat that flares when the hero turns. This is the anime silhouette on top of real armour: plate or lamellar on the torso, a coat or haori-like over-layer, and big gloves and boots.
- Use for: Anima Weaver (long open coat), Ninja (short haori-like over-layer), Warrior and Warden (high collars and a tabard-like coat front under the plate).
- Avoid: school-uniform copies, Naruto headbands or clan symbols, exact Jinwoo coat. Avoid tight, short, cute outfits.

### 3.5 Shape and mass for "manly heroic"
- INFERRED (from the sources above, no single page says this): big hands (gauntlets), big feet (boots), big shoulders, a narrow waist belt and a heavy chest line. This is the Warcraft proportion (Didier paraphrase above) and also the DBZ and Naruto adult hero proportion. It keeps the base body's anatomy readable through armour.
- Same coverage on both body bases. INFERRED: if one body base shows more skin under the same item, the set stops reading as armour and drifts toward the "cute or feminine" look Tyler rejected.

---

## 4. Per-slot notes

**Headguard (forge: plate, cloth, leather).**
- Reads as: protection that keeps the face and hair visible. Faces and hair are the anime 25% (TARGET.md).
- Refs: Gjermundbu spectacle guard (2.8), Japanese kabuto (2.6), open-faced plate helms (2.4).
- Shape: open face, brow ridge, cheek guards. Crests and plumes only above the head, not over the eyes.
- Avoid: closed visors as defaults; any mask that echoes Warrior Orange's mask.
- See Q3 (hide helmet).

**Coat (forge: plate, cloth, leather).** The largest piece, covering torso and upper arms.
- Reads as: the class and people at a glance.
- Refs: gambeson (2.1), brigandine (2.3), cuirass (2.4), dō (2.6), gakuran/haori layer (3.4).
- Shape: chest plate or laced panel over a cloth coat. Coat tails or skirts give the anime flare.
- Avoid: tails longer than mid-thigh until we have tested cloth bones (see section 6).

**Gloves (bench: cloth, leather, fitting).**
- Reads as: big strong hands.
- Refs: plate gauntlets (2.4).
- Shape: oversized cuffs. Note that canon makes gloves at the bench from cloth, leather and fittings, not plate, so metal is only in the fittings: knuckle plates and rivets.
- Artificer Device Bracer sits over the forearm. Keep the glove cuff short on the bracer arm so both read.

**Legguards (forge: plate, cloth, leather).**
- Reads as: a grounded stance.
- Refs: poleyns and greaves (2.4), mail skirts (2.2).
- Shape: knee cops are a strong heroic shape. Keep the hip area simple so coat tails do not clip.

**Boots (bench: cloth, leather, fitting).**
- Reads as: heavy, planted feet.
- Refs: sabatons (2.4).
- Shape: big toe caps and thick soles. For Fish-folk, see Q8.

**Mantle (bench: cloth, leather, fitting).**
- Reads as: the shoulder and back statement, either a pauldron, a cape or a shawl.
- Refs: pauldrons (2.5), WoW shoulders (3.2), haori (3.4).
- Shape: proposal is pauldron or shoulder cape plus a short back drape.
- Canon gap: the mantle is a textile and leather piece at the bench, but heroic pauldrons are plate. See Q2.

**Shield (Warrior and Warden off hand).** Canon adds "ten armor per material band". It should show the band's metal on the rim and boss so the tier reads at a glance.

---

## 5. Tier and rarity: how T1 to T10 and D to Legendary should read

### 5.1 Material band (the main look read)
The material band chosen at craft time sets the look: material and trim change on a shared base mesh (canon: "material/appearance variants may share base mesh", data/asset_requirements.csv line 865). A new mesh comes only where canon names a new authored form; proposal: about one new mesh every 3 bands (PROVISIONAL, pending Tyler). Upgrade tier never changes the mesh (see 5.2).
Proposal, INFERRED. Colours are hints from the replaced placeholder names. Canon says the metals are not Earth metals (Q4). Neralith is the exception: its look is a Tyler decision.
- **T1 Veyrite, level 1.** Warm copper fittings, quilted Teral cloth, Ruvashi brush hide. Village and homestead work clothes made into armour. Few plates.
- **T2 Neralith, level 10.** Darker polished blue-grey metal with a few bold dark stone veins, no glow (Tyler decision, DECISION-LOG 2026-10-28, lines 58-62). First riveted panels (brigandine). Reed hide.
- **T3 Kharzite, level 20.** Dark red-brown iron. First full breastplates and knee cops. Ironback hide.
- **T4 Tempered Osvyrite, level 30.** Blued steel. Articulated plates at the joints. Mist pelt trims.
- **T5 Ilyrith, level 40.** Silver. Scale coats (Mire Scale). This is the end of the 1-40 build scope, so it is the top look the first players will see.
- **T6 Shaerite, level 50.** Quartzsteel with clear quartz inlays. Canopy chitin lamellar.
- **T7 Drovant, level 60.** Deep brass. Heavy Dwarf-like plates. Deep Plate hide.
- **T8 Zhaurite, level 70.** Dark embersteel with a faint warm glow in the seams. Ash leather.
- **T9 Evarite, level 85.** Pale nickel with storm-blue accents. Cloud feather trims.
- **T10 Aunoryth, level 100.** Pale gold-white dawn alloy. Dawn carapace plates. The most heroic shapes.

Bands 1-5 palette to be re-balanced around the approved Neralith so no two bands read alike and no band uses Anima teal (Osvyrite blue-black and Ilyrith blue-green collide). Anima teal is a Tyler decision (DECISION-LOG 2026-10-27, HUD round 1), not a canon chapter. PROPOSAL (pending Tyler): Veyrite warm orange-tan, Neralith blue-grey with veins (approved), Kharzite charcoal with red undertone, Osvyrite dark gunmetal with straw-gold temper edges, Ilyrith pale silver with warm-grey ripples.

The read rule: each band adds roughly one more layer of metal and one more step of polish. T1 is mostly cloth. T10 is mostly sculpted plate. The silhouette grows (bigger shoulders, taller collar, longer coat) only at a band that gets a new mesh; the bands between change material and trim on the shared base mesh.

### 5.2 Upgrade within an item (canon: identity is kept)
Canon: "An upgrade preserves identity, dye, sockets and affix choices" (ch01 line 47). So a Veyrite Coat taken to T5 is still a Veyrite Coat, and upgrade tier never changes the mesh. Proposal: the canon enhancement slots are the visible upgrade marks. One socket appears at T2, two at T5 and three at T8, as set mounts on the chest, belt or pauldron. Canon already says "Component names and silhouettes must match what is attached" (ch01 lines 49-51). PROPOSAL (pending Tyler): every armour mesh ships with named empties `enh_1`, `enh_2` and `enh_3` at those mounts.

### 5.3 Rarity (D to Legendary)
**Superseded.** The ladder below bakes rarity trim, emissive and unique parts into the meshes. That contradicts DECISION-LOG 2026-10-28 lines 58 and 62: grade is per instance and no grade colour is baked in (the UI adds it). PROPOSAL (pending Tyler): rarity shows in the UI only (frame, grade pill, name colour), with an optional S/Legendary shader overlay later. Kept for history:

Canon: rarity is affix budget, not power tier, and must not be shown "only by color". Old proposal:
- **D and C:** the base mesh.
- **B and A:** an added trim line, such as an edge band or stitched border, in a rarity accent, plus the UI frame and label.
- **S:** that trim plus one emissive accent line.
- **Legendary:** a single unique visible component, such as a crest or chain, plus a slow emissive pulse.

No new full meshes per rarity. INFERRED: a full mesh per rarity would multiply the asset count by 6.

---

## 6. Modular armour on one base body (how to split regions)

Sources:
- Unreal docs, Working with Modular Characters (https://dev.epicgames.com/documentation/en-us/unreal-engine/working-with-modular-characters-in-unreal-engine): modular characters "construct a character at runtime using multiple Skeletal Mesh assets"; with the Leader Pose method you "add Feet, Legs, Hands and a Head as children"; "any child mesh object of the Leader Bone has to be a subset with the exact matching structure"; Leader Pose "reduces the performance cost of the character on the Game Thread, but it does not reduce the render cost"; "Without Skeletal Mesh Merge, each Component has its own draw call."
- Godot docs, MeshInstance3D (https://docs.godotengine.org/en/stable/classes/class_meshinstance3d.html): `skeleton` is the "NodePath to the Skeleton3D associated with the instance"; `skin` is "The Skin to be used by this instance."
- RPG Builder docs, Body Culling (https://blink.developerhub.io/rpg-builder/body-culling): "Body Culling in RPG Builder is used to hide parts of a modular character model when they are covered by armor."
- Warcraft Wiki, Character model (above): items "replace a section of the model".
- Our playbook `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md` section 4 already says: same base body, same skeleton, split into regions, each piece replaces a region.

Proposed region map. INFERRED, untested in our engine:
- **Head region (Headguard):** scalp and ears. Flags hide hair and ears under closed helmets. The face is never hidden by default.
- **Torso and upper arm region (Coat):** neck base to hips, shoulder to elbow.
- **Shoulder and back region (Mantle):** sits on top of the coat. It is an add-on with no body area to hide. Pauldrons are skinned to the clavicle and upper-arm bones. Add any capes later through cloth bones.
- **Forearm and hand region (Gloves):** elbow to fingertips. The Device Bracer attaches to the forearm on top.
- **Hip and leg region (Legguards):** hips to ankle.
- **Foot region (Boots):** ankle down.
- **Always on:** the head and face mesh, hair, and the body pieces not covered.

Build rules (from the playbook plus the sources):
- One Skeleton3D, every piece is a MeshInstance3D with the same skeleton path.
- Hide covered body regions instead of letting the body push through the armour.
- Every piece is modelled on the shared mannequin (`docs/research/2026-10-28-base-body-mannequin-sources.md`). That is the Human male body; other body families follow the Q7 fit plan (canon ch13 line 9 rules out one universal skeleton).
- Seams sit at the same edge loops on every piece: neck, shoulder, elbow, wrist, waist, knee, ankle.
- Draw calls: body, head, hair, 6 armour pieces and 2 weapons add up to about 11 draw calls per player, before materials. INFERRED: fine for the player, too many for crowds. Merge NPC outfits into one mesh at load. Unreal merges for this reason, as the quote above shows. In Godot this is untested; it needs a performance-check.
- Long coats and coat tails cross the legs region and will clip in run cycles. Research gap: test either bones in the coat tails or splitting the coat into panels before any long coat is approved.

---

## 7. Per-class looks ("supported fit")

Proposal, INFERRED. It uses the ch13 phrase "class's supported fit". The same item record gets a different visual cut per class.
- **Warrior: heavy fit.** Full cuirass, asymmetric big pauldron, open helm, high collar under the plate. Reads as "impact and protection". Refs 2.4, 2.5, 3.2.
- **Warden: heaviest fit.** Broad plate, shield-matching trim, a tabard front. Reads as calmer and more fortress-like than the Warrior. Refs 2.4, 3.3.
- **Ninja: light/medium fit.** Laced lamellar chest, short haori-like over-layer, wrapped forearms and shins, low profile. Refs 2.6, 3.4.
- **Ranger: medium fit.** Brigandine coat, hood or shoulder cape on the mantle, bracer on the bow arm. Hide and pelt bands show most here. Refs 2.3, 2.1.
- **Anima Weaver: light fit.** Long open anime coat with a standing collar, metal only at shoulders and belt, channel focus mounts. Refs 3.4, 2.1.
- **Wildcaller: light/medium fit.** Living-material look: chitin and carapace lamellar, bark-like leather. Canon hides fit this (Aelkir Chitin, Vaelkir Carapace). Refs 2.6, 2.7.
- **Artificer: medium fit.** Brigandine with tool loops, a heavy work apron front, and the Device Bracer as the hero piece. Refs 2.3.

Appearance rule (canon): any class may show any other fit's look through the appearance collection. Combat stats stay the same.

---

## 8. Per-people looks

Proposal, INFERRED. Each people uses the same slots, cut to its body and made from its own materials. This follows the Weta idea of "reasons why things looked the way they did".
- **Human (Free Town Assembly, First Hearth Country).** Practical, mixed and repaired. Gambeson, brigandine, some mail. Warm cloth colours.
- **Elf (forest civilisation, Rootkeepers likely).** Layered leaf-cut panels, smooth plate, long lines, canopy chitin. INFERRED: keep shoulders broad and lines strong so it stays heroic, not delicate.
- **Dwarf (Deepworker, Steady Frame; East Range).** Thick geometric plate echoing the approved Rings of Power and Erebor stonework (ch53), big belts and buckles, mining-tool motifs. Short height needs its own proportions (Q7).
- **Fish-folk (Waterborn, wetland; Stillwater).** Scale coats, sealed seams, low drag shapes, no long capes (they swim). Use T5 Stillwater cloth and Mire Scale.
- **Dragonite (Heatwise, Gem Tradition; western ridge).** Valyrian/Dragonstone-informed dark stone and metal shapes (ch51), gem settings (Gem Tradition), heat-proof layers. Wings need cut-outs in the Coat and Mantle (Q6).
- **Orc (Iron Nerve, Hard Country).** Heavy, rough, functional, hunting trophies and hide. Pressure, not cruelty: no skull piles or spikes for their own sake. A bigger frame needs its own fit (Q7).
- **Asgardian (Old Discipline, Storm Acclimation; Asgard Custodians).** Rune-traced plates and spectacle-guard helmets (2.8), storm-blue cloth, disciplined, clean shapes. No horns.

---

## 9. Special sets

- **Sentinel-pattern (level 70, A).** Built from Mother's "lattice details". Reads as Mother Sentinel's own technology: lattice plates, swarm-like segments that suggest her parts. Must match her established identity (ch11). Avoid a generic golem or sci-fi armour. Needs Tyler's Mother references before any design.
- **Faction appearance sets and tabards.** Seven factions (`data/factions.csv`), each a culture set at Sworn and an Exalted look. Tabards need a slot or a Coat component (Q5).

---

## 10. How this fits the house style

- **Bold shapes (75%):** real armour parts, made bigger and simpler: wide quilts, big rivets, large plates, asymmetric pauldrons. Believable materials do the work (Diablo IV: "Believability comes through our use of materials"). Every band has a clear metal colour and a hide.
- **Anime appeal (25%):** faces and hair stay visible, standing collars, long coats that flare, clean edge highlights on smooth plates. Manly proportions: big hands, feet and shoulders.
- **Alien woodland:** warm metals and cloth stand out against green and violet foliage. Ember, quartz and dawn bands later add their own glow.
- **Readable play wins:** silhouette first at the maximum normal camera distance (ch11). Detail goes where the player looks: back, shoulders and weapon arm. Rarity is never colour-only.
- **No copies:** every reference above sets shape language only.

---

## 11. Open questions for Tyler

Each needs a yes or a pick. They also go to `OPEN-QUESTIONS.md` when this is merged.

- **Q1. Light, medium and heavy.** Canon has one armour item per slot per band, worn by all classes, with "the class's supported fit".
  - A: one item, three visual cuts (heavy, medium, light) chosen by class. This is the recommendation. Costs 3 meshes per item, with no stat changes.
  - B: WoW-style separate cloth, leather, mail and plate items. Changes canon and quadruples items.
  - C: one look for everyone. Cheapest, but the classes look the same.
- **Q2. Where do big heroic shoulders live?** The Mantle is made at the bench from cloth and leather, the Coat at the forge from plate.
  - A: the Mantle carries the pauldrons and cape, with recipes left as they are. This is the recommendation, and the fittings become the metal.
  - B: pauldrons belong to the Coat and the Mantle is only a cape.
- **Q3. Helmets and anime faces.** Should players get a "hide headguard" toggle, and should headguards default to open-face?
- **Q4. Metal colours.** Is it OK to use the old placeholder names (copper, bronze, red iron, blue iron, silver, quartz, brass, embersteel, storm nickel, dawn) as colour hints for the ten bands? Canon says they are not Earth metals. Neralith is already decided (blue-grey with dark veins, not bronze); see the bands 1-5 proposal in 5.1.
- **Q5. Tabards.** Canon mentions "an earned tabard" but there is no tabard slot in the ch13 slot list. Is it a Coat component, a new cosmetic slot, or an emblem on the Mantle?
- **Q6. Dragonite wings vs Coat and Mantle.** Every coat, cape and mantle needs wing cut-outs or a Dragonite-only cut. Which one?
- **Q7. Per-people fitting cost.** 6 slots x 10 bands = 60 items, plus the Sentinel set = 66. Times 3 fits = 198. Times 7 peoples x 2 bodies, that could be up to 2,772 fitted meshes. Canon ch13 line 9: "Each people uses a race-specific compatible equipment skeleton and fit variants; do not force one universal skeleton onto every anatomy." It also allows "a soft fit warning and adapted visual". PROPOSAL (pending Tyler; INFERRED, untested):
  - Same 65 core bone names on every people, with a rest pose per body family.
  - 4 body families: human-base (Human, Elf, Asgardian, Fish-folk), Dwarf, Orc, Dragonite.
  - Full fits are authored on the Human male and female bodies, then wrapped by script to the other families. That wrap is canon's "adapted visual".
  - Hand-cut work only for Dwarf and for the Dragonite wing cut-outs.
  - Rig heights (`data/asset_requirements.csv` scale_m): Human 1.8 m, Fish-folk 1.8, Elf 1.9, Dragonite 2.0, Orc 2.05, Asgardian 2.1, Dwarf 1.4. The ±10% of ch13 line 7 applies within each people's own standard.
- **Q8. Fish-folk underwater.** Do capes and long coats hide or change shape while swimming?
- **Q9. Rarity visuals.** The trim / accent / unique-part ladder in 5.3 is superseded (DECISION-LOG 58/62). Is UI-only rarity OK, with an optional S/Legendary shader overlay later?
- **Q10. The upgrade look.** Is it OK that sockets (T2, T5, T8) are the only visible upgrade change, as canon "preserves identity"?
- **Q11. Which anime coats exactly?** Tyler, please name or send two or three frames you love (Solo Leveling coat, JJK uniform, DBZ gi, Naruto flak vest). I could not open official design sources for them.

### Where Tyler may not be thinking yet
- The asset count (Q7) is the biggest production risk in the whole armour plan.
- Long coats are the anime look, but they are the hardest thing to animate. They need a cloth or bone test before approval.
- Draw calls per character add up in towns. NPCs need merged outfits.
- Two body bases must keep the same coverage, or the look drifts away from "manly heroic".
- The Device Bracer and gloves share the forearm. Design them together.
- The levels 1-40 build only needs T1 to T5 (Veyrite to Ilyrith). Approve one golden armour piece (T1 Veyrite Coat, Warrior heavy fit, Human) first, as the playbook says, before any batch.

---

## 12. Provisional budgets (INFERRED, untested)

Starting numbers only. They must pass a performance-check in our engine before they are real.
- Armour LOD0: 1.5k-3.5k triangles per slot.
- Textures: one shared 2048 Teral trim sheet for rivets, stitching, buckles and edges.
- Metal is a band shader preset (one per band), never a dye channel.
- Dye masks go on cloth, leather and cord only.
- Enhancement empties `enh_1` to `enh_3` on every piece (5.2).

---

## 13. Sources

Opened and quoted:
1. Wikipedia, Plate armour: https://en.wikipedia.org/wiki/Plate_armour
2. Wikipedia, Gambeson: https://en.wikipedia.org/wiki/Gambeson
3. Wikipedia, Lamellar armour: https://en.wikipedia.org/wiki/Lamellar_armour
4. Wikipedia, Brigandine: https://en.wikipedia.org/wiki/Brigandine
5. Wikipedia, Japanese armour: https://en.wikipedia.org/wiki/Japanese_armour
6. Wikipedia, Pauldron: https://en.wikipedia.org/wiki/Pauldron
7. Wikipedia, Scale armour: https://en.wikipedia.org/wiki/Scale_armour
8. Wikipedia, Viking Age arms and armour: https://en.wikipedia.org/wiki/Viking_Age_arms_and_armour
9. Wikipedia, Gakuran: https://en.wikipedia.org/wiki/Gakuran
10. Wikipedia, Haori: https://en.wikipedia.org/wiki/Haori
11. Royal Armouries, Plate Armour (Hundred Years' War): https://royalarmouries.org/collection/hundred-years-war/arms-and-armour/type/rac-narrative-1146
12. Royal Armouries, Mail (Hundred Years' War): https://royalarmouries.org/collection/hundred-years-war/arms-and-armour/type/rac-narrative-1150.html
13. Blizzard, Diablo IV Quarterly Update March 2022: https://news.blizzard.com/en-gb/article/23788294/diablo-iv-quarterly-updatemarch-2022
14. Shacknews, Samwise Didier on Warcraft's art: https://shacknews.com/article/111727/samwise-didier-discusses-the-history-of-warcrafts-art
15. Engadget, BlizzCon 2008 art panel notes: https://www.engadget.com/2008-10-10-notes-from-the-blizzcon-2008-art-panel.html
16. Warcraft Wiki, Character model: https://warcraft.wiki.gg/wiki/Character_model
17. Warcraft Wiki, Transmogrification: https://warcraft.wiki.gg/wiki/Transmogrification
18. PopMatters, Making Cool Stuff the Weta Way: https://www.popmatters.com/151918-making-cool-stuff-the-weta-way-2495911596.html
19. Epic, Working with Modular Characters: https://dev.epicgames.com/documentation/en-us/unreal-engine/working-with-modular-characters-in-unreal-engine
20. Godot docs, MeshInstance3D: https://docs.godotengine.org/en/stable/classes/class_meshinstance3d.html
21. RPG Builder docs, Body Culling: https://blink.developerhub.io/rpg-builder/body-culling

Tried but not readable (no quotes taken from these):
- Met Museum, arms and armour misconceptions essay (429, too many requests)
- GameSpot, Diablo 4 art direction (403)
- PC Gamer, WoW armour art (blocked)
- Weta Workshop Design Studio ArtStation galleries (403). Listed in 3.3 as image leads for Tyler to open.

Images: no images were downloaded. The pages above are links. I read their text, not their pictures. Before using any of them as an image reference, Tyler should look at the photos on the Royal Armouries and Wikipedia pages himself.

Canon files used: ch01, ch03, ch11, ch13, ch19, ch22, ch25, ch46, ch47, ch50, ch51, ch53, and `data/items.csv`, `recipes.csv`, `rarity_rules.csv`, `classes.csv`, `class_equipment_index.csv`, `peoples.csv`, `native_resource_names.csv`, `factions.csv`, `race_city_visual_review_queue.csv`. Project docs: `docs/specs/rebuild/TARGET.md`, `docs/research/2026-10-19-MMORPG-Asset-Animation-Playbook.md`, `docs/research/2026-10-28-base-body-mannequin-sources.md`.
