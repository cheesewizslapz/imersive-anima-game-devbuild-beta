# Reference pass: creatures and monsters

Date: 2026-10-28. Status: researched, untested. Nothing here is built or approved. Tyler decides every look.

Look target: `docs/specs/rebuild/TARGET.md` (75% bold shapes and real light, 25% manly heroic anime appeal; readable play wins).

How to read this file:
- **SOURCED** = a page I opened and quote below. Quotes come from the page text as my page reader returned it. Re-check the wording on the page before printing a quote anywhere public.
- **INFERRED** = my own reasoning or opinion. Treat as a proposal, not a fact.
- **CANON** = from `docs/review/full-game-design/` (chapters and `data/`).
- Image references are links only. Nothing was downloaded.
- Every outside reference informs shape language and method. None is a design to copy.

---

## 1. Canon items this file serves

Canon creature rules that sit above every reference below:
- "Design native anatomy from this ecological role; former draft labels are migration references, not instructions to copy an Earth animal." (CANON, `data/creatures.csv`, `art_rule` column, every row)
- Ch33: each species "still needs a coherent final visual, anatomy and behavior contract fitted to its habitat", and that work "must not reintroduce Earth s[pecies names]". (CANON, `33-Native-Names-and-Materials.md` L27)
- Ch11: "A creature also needs readable weak-point locations and attack bounds." (CANON, `11-Interface-Art-Audio-and-Cinematics.md` L45)
- Ch11: finish quality bar is Tyler's Aion 2 screenshots for "creatures, equipment, mounts" and the whole world. (CANON, ch11 L9; images in `references/aion2-quality-user-reference-01.jpg` and `-02.jpg`)
- Ch07: the hostile humans are "encounter actors with motives, not biological monster families". (CANON, `07-Creatures-and-Companions.md` L3)
- Ch07: "Salarn's dragon/demon and Ashkarath are unique story encounters". (CANON, ch07 L3)
- Size: every creature row in `data/asset_requirements.csv` has a `scale_m`, the "Approximate longest body dimension or wingspan, not automatically standing height". Examples: Ilurin 0.6, Ruvashi 0.8, Varesh 1.1, Zhessik 1.5, Khorvask 4, Vharok 7, Tervuun 7, Druvoth 10, Omalvorn 12, Orvath 18 m. (CANON)
- Clip set: every creature row lists the same 12 clips: "idle, locomotion, turn, feed, warning, light, signature, committed attack, recovery, hit, retreat, down/death". (CANON, `data/asset_requirements.csv` `animation_set`)
- Size tiers (INFERRED from the canon sizes): **ordinary** about 0.6 to 1.5 m (Ilurin, Ruvashi, Varesh, Zhessik); **threatening** about 4 to 8 m (Khorvask, Oruveth, Zhesvara, Veyrusk, Druvok, Vareshan, Esharu, Osvarek, Vharok, Tervuun, Veshuk); **colossal** 10 m and up (Druvoth, Omalvorn, Vaelkir, Zharvak, Aelkora, Zharveth, Orvath, Esharuun), plus the story beings. Ilkareth (2 m) and Aelkir (3 m) sit between ordinary and threatening.
- Ch41 L21: "concentrating attacks on a part can expose a weakness, break armor, interrupt a capability or create a temporary opening." So **threatening and colossal** creatures need breakable parts in the model and rig (a separate mesh or state per part). (CANON + INFERRED)

Tyler decisions (newest, from `studio/DECISION-LOG.md`, 2026-10-27) that also apply:
- World facts every plant and creature answers to: deep shaded floor, long dusk and night, wet air, big pollinators.
- The forest gets a visible food chain. The tame Velluun and Ruvashi get "bigger, shaggier wild cousins".
- Velluun: domestic, non-combat, six legs, goat or sheep size, low wide body, shaggy green moss-fleece, stubby legs, translucent pink fan ears.
- 2026-10-20: "All existing mobs and fauna are placeholders"; creature visuals stay swappable stand-ins.

Canon names covered (all from `data/creatures.csv` unless marked):

| Group | Canon names | Regions |
|---|---|---|
| A. Home woodland | Ruvashi CR001, Tervuun CR021, Vharok CR005; Velluun (Tyler decision, no data record yet); mounts Tharuun MOUNT01, Varushi MOUNT08 (`data/mounts.csv`); companion Mossfoot (ch07) | R01, R02 |
| B. Pack hunters | Varesh CR002, Vareshan CR022 | R02 |
| C. Diggers and burrowers | Khorvask CR003, Oruveth CR004, Druvok CR013, Druvoth CR014; mount Kharuun MOUNT04 | R02, R07 |
| D. Heat and vent | Zhessik CR006, Zhesvara CR007, Osvarek CR023, Zharvak CR017, Zharveth CR018; mount Zharukai MOUNT06; companion Ashshell | R03, R09 |
| E. Water | Ilkareth CR008, Omalvorn CR009, Veshuk CR024, Ilurin CR025; mount Orushai MOUNT02; companion Pip of the Landing | R04 |
| F. Canopy arthropods | Aelkir CR010, Aelkora CR011; mount Aelruun MOUNT03 | R05 |
| G. Mineral armour | Veyrusk CR012 | R06 |
| H. Sky | Vaelkir CR015, Esharu CR019, Esharuun CR020; mounts Ilyvar MOUNT05, Eshavorn MOUNT07; companion Glasswing | R08, R10 |
| I. Wild dragon | Orvath CR016 ("Independent dragon unrelated to Salarn") | R08 |
| J. Story beings | Salarn's dragon fragment, Salarn's demon fragment, Salarn reunited, Ashkarath, hostile constructs, D11 Failed Assembly, Little Sentinels (allies) | **Opening (OPEN08 clash, MQ01_05)**, then R08, R09, R11 |
| K. Dungeon bosses | D01 Khorvask, D02 Oruveth, D04/D14 Zhesvara ("Quay Zhesvara"), D05 Omalvorn, D06 Aelkora, D07/D16 Veyrusk ("Seamwalker Collector"), D08 Druvoth, D09 Orvath, D10 Esharu, D12/D15 Zharvak ("Ashplate Crucible Keeper"), D13 "Rootwarden Ruvashi"; human or machine bosses D03 Smuggler Lieutenant, D11 Failed Assembly (`data/dungeons.csv`) | all |

Note on the topic brief: "Tharuun" is a mount (MOUNT01, "Broad-footed grazer; sure-footed and calm around wagons"), not a wild family. "Velluun" is in no canon data file yet; it is Tyler's 2026-10-27 decision and open question 44.

---

## 2. House method for every creature (from the sources)

These rules come from the opened pages. They apply to every group below.

**2.1 Start from the job and the food chain, not the look.** (SOURCED)
- Monster Hunter World director Yuya Tokuda, as reported: "When designing monsters, creating a solid ecosystem with the right food chain was the first step." (Inven Global lecture report)
- Monster Hunter Wilds, Tokuda: "If this monster exists in this place, how does the ecological pyramid work here?" (GamingBolt)
- Diablo IV team: "For me, everything starts with a goal." (Blizzard Quarterly Update, June 2021)
- Fit to us: canon already gives each family a diet, role and tell. That is the brief. Draw the body that does that job. This matches the canon art rule exactly.

**2.2 Use real anatomy underneath, invent the surface.** (SOURCED)
- Speculative evolution (Wikipedia) describes Dougal Dixon looking at "the different types of biomes on the planet and what adaptations animals living there have".
- On Avatar, "a team of experts ensured that the lifeforms were scientifically plausible" (Wikipedia, Speculative evolution).
- Monster Hunter's Kaname Fujioka: designs "often evolve around other living animals, such as cats and dogs", and staff used "motion capture to have people on-staff mimic the motions and movements of animals". (GameBanshee interview)
- Fit to us: pick a real body plan for how it moves and fights. Then change the surface, limb count, plates and glow so it reads as native. Never keep a real animal's face plus its coat pattern; that reads as "Earth animal in costume".

**2.3 Do not copy nature one to one, even nature.** (SOURCED)
- Avatar designer Neville Page avoided a direct butterfly pattern because "it would be too obvious: You're a Mountain Banshee with a monarch butterfly pattern." (Gizmodo)
- Page on raw realism: "If you literally took an Orca whale and made a mold of it and put it in gray primer, it would look toylike". (Gizmodo)
- Page on colour: "We didn't invent a whole new palette." (Gizmodo) The colours exist in nature; the mix is new.
- Fit to us: borrow a real colour family, then shift where it sits on the body.

**2.4 One clear silhouette at the game camera; detail for the close camera.** (SOURCED)
- Diablo IV: "We also need to look at our assets from two main focal points." "Our game camera and a closer full body size camera." "At the game camera we see a familiar silhouette." Up-close detail still reads "because of the clear shape and color grouping." (Blizzard, June 2021)
- Warcraft Rumble animator Carin Huurnink: "In one glance, you should be able to distinguish which unit you're dealing with and what action they're performing." "We try to achieve this by using clear silhouettes, exaggerated poses, and broad movements." Artists "ensure the different colors on a unit don't blend together". (Blizzard news)
- Team Fortress 2 (Valve paper, as summarised on the TF2 wiki): "The body proportions, weapons, and silhouette lines were explicitly designed to give each character a unique silhouette." Rim highlights help "quickly convey geometric information".
- Fit to us: test every creature as a flat black shape at our normal third-person distance. If two families blur together, change the big shape, not the texture.

**2.5 Every attack has a tell; bigger tell, bigger hit.** (SOURCED)
- Game Developer, "Enemy attacks and telegraphing": "We want to communicate exactly what the enemy is going to do so the player knows exactly what to do to avoid it." The tell is "a combination of animation, sound effects, voice-over, visual effects". "The effects don't have to be over the top and cartoony to work."
- Game Developer, "Adding weight... anticipation": "The enemy will rear back and give the player a tell". "The longer you anticipate and build up the action, the more powerful the implied action is expected to be." "Likewise, smaller anticipations mean smaller payoffs."
- Monster Hunter (Wikipedia): "Combat is centered around watching for a monster's tells prior to an attack".
- Fit to us: canon gives each family its tell. Build that tell into the anatomy (a plate that lifts, a seam that glows). Then add the sound (TARGET sound pillar 2: wind-up sound, then spatial hit).

**2.6 Weak points must look different.** (CANON + INFERRED)
- CANON ch11: readable weak-point locations. Canon counters already name them: "exposed shoulder" (Khorvask), "unplated flank" (Veyrusk), "cooling seams" (Osvarek), "after plates close" (Zharvak).
- INFERRED: make the weak point a different material from the armour (soft hide or open flesh against hard plate), and never hide it under VFX. Monster Hunter parts and drops follow the body: loot is "parts from the monster" (Wikipedia, Monster Hunter). Our Hunting materials should come from the part you see.

**2.7 Heroic tone for creatures.** (INFERRED, from TARGET.md)
- Hostile creatures read as heavy, dangerous and proud: big mass, long anticipation, weight shift. Diablo IV notes "Fur, bone, flesh, and blood are all visible and react to light correctly." Use real material response; keep gore low (canon creatures are animals with territory rules, and ordinary animals stop pursuit; they are not demons).
- No big cute eyes or round baby faces on hostile families. Domestic animals (Velluun, Ilurin, Pip) may be appealing, but stay grounded, never chibi.
- The anime 25% shows up in creatures as bold glow shapes, aura and power states on story beings (section J), not in cartoon faces.

---

## 3. Reference by group

### A. Home woodland: Ruvashi, Tervuun, Vharok, Velluun, Tharuun, Varushi, Mossfoot

**What it should read as.** The first animals the player sees. Calm, alive and alien. A food chain the player can watch: grazer, scavenger, a big territorial bull, and later a predator. (Tyler 2026-10-27; canon audit finding 2 says R01 has no predator yet.)

Canon facts:
- Ruvashi: "Root-fruit scavenger", eats "Roots, insects and dropped fruit". Tell: "Raised tail and a short bark before defending its nest." Old label Brushrunner. Level band 1, level 10. Tame version is Mossfoot. Boss variant "Rootwarden Ruvashi" (D13).
- Tervuun: "Massive woodland territorial animal", eats "Tubers and bark". Tell: "Broken saplings and fresh gouges warn before the arena." Counter: "sidestep the committed charge". Old label Bracken-Tusk. Level 30.
- Vharok (R02): "Great smoke-driven woodland animal", eats "Browse and tough bark". Tell: "Raised spines and a visible snort precede a sweep." Old label Briarback.
  - **Canon contradiction (for Tyler):** the story source calls it "a large plated forest predator" (`sources/2026-10-16-Opening-Story-Levels-One-to-Forty.md` L91), but `data/creatures.csv` CR005 gives it a browser's diet ("Browse and tough bark"). A predator and a browser need different heads, teeth and behaviour. Not resolved here.
- Tharuun mount: "Broad-footed grazer". Varushi mount: "ordinary sure-footed riding animal".

References:
- Cassowary (Wikipedia) https://en.wikipedia.org/wiki/Cassowary . Look at the head casque and the inner toe claw. Quote: "The inner (first) toe has a dagger-like claw"; "if provoked, they are capable of inflicting serious, even fatal, injuries"; diet includes "Fruit from at least 26 plant families". Use: a rainforest fruit-eater that is still dangerous near its nest. Good logic for Ruvashi (fruit scavenger with a nest defence). Do not copy the bird body or the blue neck.
- Ankylosaurus (Wikipedia) https://en.wikipedia.org/wiki/Ankylosaurus . Look at the low wide stance. Quote: "quadrupedal, with a broad, robust body"; tail club "capable of producing enough of an impact to break the bones of an assailant". Use: weight and stance for Tervuun's committed charge and Vharok's sweep. Do not copy the club tail or the skull.
- Avatar six-leg logic (Wikipedia, Pandora) https://en.wikipedia.org/wiki/Pandora_(Avatar) . Quote: animals "are primarily six-legged due to the moon's low gravity and high atmospheric density combination"; "species evolved a third pair of limbs" for traction. Use: Velluun already has six legs (Tyler). This is why six legs can make sense. Do not copy direhorse heads or the antennae.
- Avatar colour logic (Gizmodo) https://gizmodo.com/those-crazy-color-schemes-are-from-the-ocean-floor-an-5423086 . Look at how creature colours come from deep-sea life. Use for the dusk and night palette.
- Canon finish bar: `docs/review/full-game-design/references/aion2-quality-user-reference-01.jpg` and `-02.jpg` (creature and mount finish). Local files, already approved.

Shape, material, colour (INFERRED):
- Ruvashi: **small** (0.8 m longest dimension, `data/asset_requirements.csv`), quick, tail as the signal flag (the tell is the tail). Root-digging snout or forepaws. Moss and bark tones so it hides on the shaded floor; tail underside bright so the "raised tail" tell reads at distance.
- Wild Ruvashi cousin and wild Velluun cousin: same body plan, bigger and shaggier (Tyler). Change mass and coat length, keep the head shape so the player links them.
- Tervuun: the heavy bull of the forest. Low front, tall shoulder hump, tusks or bark-stripping plates. Gouges and broken saplings in the world before the arena (canon tell is environmental; level design must place it).
- Vharok: spines that lift (tell), a smoke trait from its name. Spines are the silhouette; keep them few and big.
- Velluun: low, wide, six stubby legs, green moss fleece, pink translucent fan ears (Tyler). The ears are a good "real light" moment: light shines through them at dusk.
- Tharuun and Varushi: broad feet, calm head carriage, strong neck for harness. Calm reads through low head and slow tail.

Animals the levels 1-40 story needs that have no look yet (CANON need, INFERRED notes):
- **Roadside Ruvashi variant.** Bartle's fight uses "three roadside Ruvashi at authored level three", an "explicit encounter variant" (`44-Opening-Adventure-Build-Handoff.md` L97). Same body as Ruvashi; a scrappier, hungrier read, not a new species.
- **Bartle's pack animal.** "Find Bartle holding a frightened pack animal beside a stranded wagon" (ch08 L22; ch32 L76). Canon does not name the species. Tharuun ("calm around wagons", MOUNT01) is a possible fit. Needs Tyler.
- **Opening hunt prey.** The source says "hunt the deer with the opening's established bow" (`sources/2026-10-16-Opening-Story-Levels-One-to-Forty.md` L39). "Deer" is an Earth name, which ch33 forbids. It needs a native name and body. Needs Tyler.
- **Altered young scavenger** (S11 levels 10-17, S12 levels 17-24; `data/side_quests.csv`). S12 says "The creatures altered body stays altered" (ch32 L307). So the shared "altered" visual sign (section 5, item 3) is needed before level 40, not only for Omalvorn and Aelkora.

Avoid:
- Earth faces (deer, boar, wolf, sheep) with a colour swap. Canon forbids it.
- Copying Pandora's direhorse or viperwolf heads. Use the six-leg reason, not their shapes.
- Making Tervuun look like Monster Hunter's big boar-type monsters (tusks plus mane plus charge). Pick one signature feature, not the full kit.

### B. Pack hunters: Varesh, Vareshan

**What it should read as.** The first real danger. A pack with one clear leader. Old labels "Lantern Wolf" and "Lantern Maw".

Canon facts:
- Varesh: "Pack hunter". Tell: "Two flankers separate while the leader lowers its head." Counter: "Face the leader, keep clear of the flank and interrupt the pounce."
- Vareshan: "Ravine pack dominant". Tell: "The pack pauses while the dominant animal lifts its muzzle."

References:
- Monster Hunter Wilds roster method (GamingBolt) https://gamingbolt.com/monster-hunter-wilds-director-explains-how-monster-rosters-are-decided . Tokuda: "We first consider what we want players to experience". Use: decide the pack fight feel first (flank pressure, leader read), then the body.
- Warcraft Rumble readability (Blizzard) https://news.blizzard.com/warcraftrumble/23923489 . Look at how each unit is told apart in one glance. Use: leader must differ from followers at a glance.
- Game Developer telegraphing https://gamedeveloper.com/design/enemy-attacks-and-telegraphing . Use for the "lowers its head" and "lifts its muzzle" tells.

Shape, material, colour (INFERRED):
- Leader and followers share a body but the leader has a bigger crest, mane or light organ. "Lantern" in the old label suggests a light organ; it is only a migration hint, not an instruction.
- A light organ fits the world facts (long dusk and night). It also gives the leader a readable marker in dark woods.
- The pounce needs a crouch and a clear rear-back (Game Developer anticipation rule).

Avoid:
- Plain wolves. Avoid copying viperwolves (Avatar) or WoW wolf shapes.
- Packs where all members look identical; the counter needs the leader.

### C. Diggers and burrowers: Khorvask, Oruveth, Druvok, Druvoth, Kharuun

**What it should read as.** Heavy, dusty, mineral animals. They belong to quarries, cisterns and deep galleries. The fights are about stone and space.

Canon facts:
- Khorvask: "Heavy territorial excavator". Tell: "Stone dust falls before a straight charge." Counter: "punish the exposed shoulder after collision." D01 Lantern Quarry boss.
- Oruveth: "Burrowing scavenger". Tell: "Bubbles and scraping mark its route beneath loose rubble." D02 boss.
- Druvok: "Deep animal displaced by work". Tell: "Dust leaks from a cracked gallery ceiling."
- Druvoth: "Huge lower-cavern territorial grazer". Tell: "Resonant horn pulse and scraping hooves." D08 boss.
- Kharuun mount: "Heavy climbing grazer".

References:
- Pangolin (Wikipedia) https://en.wikipedia.org/wiki/Pangolin . Look at the "large, hardened, overlapping, plate-like scales" and "powerful front claws to dig". Use: digging forelimbs and overlapping plates for Khorvask and Druvok. Do not copy the pangolin head or the rolling ball.
- Ankylosaurus (Wikipedia) https://en.wikipedia.org/wiki/Ankylosaurus . Low wide body, "very flat" osteoderms. Use: armour that leaves the shoulder open (the canon weak point).
- Monster Hunter ecology start (GameBanshee) https://www.gamebanshee.com/k4ak6 . Fujioka on starting from the area: "what kind of monsters would live there". Use: each digger is shaped by its rock (quarry, cistern, gallery).

Shape, material, colour (INFERRED):
- Khorvask: armoured head and back, soft shoulder joint. The shoulder flashes softer, warmer skin when it lifts after a collision.
- Oruveth: low, long, mostly hidden. Read it by rubble movement, then a surfaced head and feeding pose (the strike window).
- Druvoth: huge horn as its silhouette; horn resonance as the tell. Pale mineral fungus on its back from its diet.
- Shared material: dust, mineral crust, wet cave shine. Each one owns one colour accent so they do not blur.

Avoid:
- Generic "rock golem" looks. These are animals; they breathe, eat and have joints.
- Copying Monster Hunter's burrowing monsters.

### D. Heat and vent: Zhessik, Zhesvara, Osvarek, Zharvak, Zharveth, Zharukai, Ashshell

**What it should read as.** Animals built for steam and ash. Glow is their tell. Plates and seams that open and close.

Canon facts:
- Zhessik: "Heat-adapted scavenger". Tell: "Vents glow before the animal crosses a steam channel."
- Zhesvara: "Large territorial vent animal". Tell: "Steam briefly reverses at a marked outlet." Bosses D04 and D14 "Quay Zhesvara".
- Osvarek: "Mineral-plated crag animal". Tell: "Orange seams brighten before a head-first impact." Counter: "strike the cooling seams after a miss."
- Zharvak: "Great plated heat-country animal". Tell: "Plates open in sequence before venting." Old label "Ash Kilnback". Bosses D12 and D15 "Ashplate Crucible Keeper".
- Zharveth: "Old predatory ash animal", eats "Kilnback young". Tell: "Jaw glow and ground scraping before its rush."
- Ashshell companion: "A rescued young kilnback". So the Ashshell companion is a young Zharvak. Their shapes must match.

References:
- Diablo IV material rule (Blizzard) https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021 . "clear shape and color grouping" keeps detail readable. Use: group the glow seams into a few long lines, not many dots.
- Ankylosaurus plates (link above). Use: plate layout on Zharvak.
- Malzeno power state (Capcom) https://news.capcomusa.com/2022/11/30/the-making-of-malzeno-monster-hunter-rise-sunbreak . Aehwa Shin: "it turns darker when it changes shape". Use: a body colour change that marks a state. Ours runs the other way: seams brighten to mark the attack, then cool to mark the punish window.

Shape, material, colour (INFERRED):
- Zharvak: tall plate row along the back that opens in order (tell). The young (Ashshell) has the same row but stubby and closed.
- Osvarek: head-first ram. Seams run from head to shoulders, so the glow points at the attack direction.
- Zharveth: predator jaw, lower and longer than Zharvak. It hunts Zharvak young, so it must read as the predator next to them.
- Glow colour: see open question 3. In Fire Country everything is orange, so the threat glow may need its own value or colour.

Avoid:
- Lava golems or fire elementals. These are animals.
- Too much particle smoke. TARGET tie-breaker: VFX never bury a tell.

### E. Water: Ilkareth, Omalvorn, Veshuk, Ilurin, Orushai, Pip of the Landing

**What it should read as.** Reed and channel animals. The fights are about safe footing.

Canon facts:
- Ilkareth: "Aquatic ambush predator". Tell: "Reeds separate and surface rings widen."
- Omalvorn: "Permanently altered service-channel animal". Tell: "Plate ridges lift before the body turns." D05 boss. Old label "Junction Leviathan".
- Veshuk: "Large shallow-water predator". Tell: "A spreading crown of reeds betrays its approach." Old label "Mire Crown".
- Ilurin: "Domestic aquatic helper". Tell: "A raised fin and small retreat indicate it wants space." No combat.
- Orushai mount: "Amphibious long-bodied mount".

References:
- Avatar ocean colours (Gizmodo) https://gizmodo.com/those-crazy-color-schemes-are-from-the-ocean-floor-an-5423086 . Page: "Jim's been down at the bottom of the ocean, so he's seen the bizarre". Use: underwater colour families for water animals.
- Avatar aerodynamics (Gizmodo) https://gizmodo.com/pandoras-creatures-were-partly-based-on-cars-5422677 . Page: "in the automotive world, lines on a car are referred to as bone lines". Use: long clean "bone lines" on swimmers like Orushai and Omalvorn. Wayne Barlowe: "I was influenced by manta rays and skates".

Shape, material, colour (INFERRED):
- The tell is in the reeds and water. The creature body can stay hidden until the lunge. Reed and ripple effects need their own art and sound.
- Omalvorn is "permanently altered". It needs a visible sign of that change. See open question 4.
- Ilurin and Pip: soft, readable "wants space" body language (raised fin, step back). Appealing, not cute-chibi.

Avoid:
- Copying Avatar's tulkun or other sea creatures.
- Water that hides the tell. Keep ripples readable.

### F. Canopy arthropods: Aelkir, Aelkora, Aelruun

**What it should read as.** Big, alien, many-legged life of the World Tree canopy. The most "alien woodland" family. Scary through scale and legs, not gore.

Canon facts:
- Aelkir: "Arboreal arthropod", eats "Sap and canopy insects". Tell: "Forelegs lift and young retreat to a hollow."
- Aelkora: "Giant altered arthropod". Tell: "Branch vibration precedes a descending limb." Counter rule: "no fight on a physics-rope bridge." D06 boss. Old label "Rootwatch Colossus".
- Aelruun mount: "Light forest mount with branch-clearing antler silhouette, not flight."

References:
- Diablo IV spider read (Blizzard, June 2021 link above). "The spindly legs and back thorax instantly tell you what it is." Use: legs and body mass are the silhouette.
- Speculative evolution (Wikipedia) https://en.wikipedia.org/wiki/Speculative_evolution . Use: shape answers the canopy (grip, reach, sap feeding).

Shape, material, colour (INFERRED):
- Aelkir: forelegs that lift high as the tell; a guarded hollow with young (story reason to not fight there).
- Aelkora: legs come down from above. The player must see the leg before it lands (shadow plus branch shake). It is "altered", like Omalvorn.
- Big pollinators are a world fact. Some canopy arthropods could be pollinators. That ties them to the plants.

Avoid:
- Earth spiders or mantises with a reskin. Change limb count, joint direction or body segments.
- Hairy, gross detail at the game camera. Keep detail for close-ups.

### G. Mineral armour: Veyrusk

Canon facts: "Mineral-armored scavenger". Tell: "Transparent plates brighten along the charging shoulder." Counter: "attack the unplated flank after its turn." Old label "Glassback". Bosses D07 and D16 "Seamwalker Collector".

References: pangolin plates and ankylosaur plates (links above); Diablo IV "clear shape and color grouping".

Shape, material, colour (INFERRED): Clear, glassy plates over a dark body. The plates light up from inside along the charge side (tell). The flank has no plates and must look soft. Real-light test: glass plates need correct transmission and rim light at dusk.

Avoid: Crystal golems. Keep it an animal.

### H. Sky: Vaelkir, Esharu, Esharuun, Ilyvar, Eshavorn, Glasswing

**What it should read as.** Huge birds and storm flyers. Danger from above with a shadow and a cry.

Canon facts:
- Vaelkir: "Giant western hunting bird". Tell: "Shadow and a two-note cry precede the dive." Old label "Avalanche Roc".
- Esharu: "Gallery-nesting predator". Tell: "Feathers rise and crackle before a forward discharge." D10 boss.
- Esharuun: "Great sky predator feeding near a cascade". Tell: "The crest lights from rear to front before a sweep." Rule: "public access never requires personal flight."
- Ilyvar mount: "short wing display assists balance only." Eshavorn: "Large willing aerial mount" (level 65 flight).

References:
- Avatar banshee method (Gizmodo) https://gizmodo.com/pandoras-creatures-were-partly-based-on-cars-5422677 . Cameron wanted creatures "superslick and aerodynamic, and be like a race car with racing stripes". Page: "it's cool-looking form-wise, but it isn't organic yet". Use: start from flight function, then make it organic.
- Malzeno cape wings (Capcom link above). Aehwa Shin: "its wings were based on a cape". Use: a strong motif can shape wings. Ours should come from storm and cascade, not a vampire.

Shape, material, colour (INFERRED):
- Vaelkir: wide wings with a clear shadow shape on the ground (the tell). The two-note cry is part of its design.
- Esharu and Esharuun: crest and feathers carry the electrical tell, lit rear to front (canon). This is a strong anime-flavoured power look if the lighting is bold.
- Eshavorn (player flying mount) must not look like Esharuun (hostile). Different head and wing shape.

Avoid:
- Copying Avatar's banshee or great leonopteryx, WoW storm crows or gryphons, or Monster Hunter's flying wyverns.

### I. Wild dragon: Orvath

**What it should read as.** A real, wild, old dragon. An animal at the top of the food chain, not a god.

Canon facts: "Independent dragon unrelated to Salarn". Diet: "Large prey; treasure accumulation is learned territorial behavior". Tell: "A glowing throat and head turn identify a sweeping breath." Counter: "avoid the tail arc and strike after the breath." D09 "Hoard Below" boss. R08 Western Scars. R08 contract: "The dragon valley stays hostile until its own story outcome; no automatic tame dragon."

References:
- Smaug (Wikipedia) https://en.wikipedia.org/wiki/Smaug . Look at the film dragon's walking-on-wings stance. Quote: the design "was changed to the wyvern-like form" after the crew saw Benedict Cumberbatch perform "on all four limbs". Tolkien: "My armour is like tenfold shields, my teeth are swords, my claws spears". Use: a hoard dragon reads through huge mass, armour and a slow, proud head. Do not copy Smaug's head, horns or colour.
- Wyvern (Wikipedia) https://en.wikipedia.org/wiki/Wyvern . "a wyvern has two legs, whereas a dragon has four." Use: decide Orvath's limb plan on purpose, so it differs from Salarn's dragon.
- Monster Hunter food chain (Inven Global) https://www.invenglobal.com/monsterhunterworld/articles/6549/creating-a-dense-open-world-a-lecture-from-yuya-tokuda-the-director-for-monster-hunter-world . Rathalos "sits at the top of the food chain". Use: Orvath sits at the top of R08's chain. Do not copy Rathalos.

Shape, material, colour (INFERRED):
- Throat glow plus head turn is the breath tell. Make the throat a lit, soft-looking area. The tail arc needs a clear tail shape and length.
- It must not read as Salarn's dragon. See open question 1.

### J. Story beings: Salarn's dragon and demon, Salarn, Ashkarath, constructs

Canon facts:
- Salarn's divided soul is held in the dragon and the demon. "Dragon and demon cease as separate manifestations; their Anima joins into Salarn." (ch11 L87)
- "The new dragon must match Tylers supplied mockups exactly." (ch11 L95; `data/visual_authority_updates.csv` ART_DRAGON_OCT17)
- The demon starts "from his existing mythic orange-warrior mask and his Bleach-inspired direction". It must use Warrior Orange's actual `arm_warrior_skullmask` mesh (ch59 L55; ART_DEMON_OCT17).
- Tyler likes the current dragon and demon (ch59 L22). Creature owner: the local chat "Review Immersive Anima progress" (ch59 L55).
- Ashkarath: shapes Anima, crosses through rents, can "rebuild damaged forms". History scene: "immense structures hanging in a darkness that belonged to another place. Anima flickered through the opening like distant lightning." (`sources/2026-10-16-World-History-to-Game-Opening.md`) Canon gives **no body description** for him.
- Hostile constructs and swarm crews (ch09 L95). D11 "Failed Assembly". Healthy Little Sentinels stay allies (ch07).

What this file can do: the dragon and demon are Tyler's own designs. This file adds **no** references for their look. It only adds readability rules they must also pass (section 2: game camera silhouette, tells, weak points).

References for the anime and heroic power look (only for effects and states, not bodies):
- Malzeno state change (Capcom link above): a body that "briefly turns pitch-black when 'teleporting.'" Use: a clear state signal for Ashkarath's crossings. INFERRED.
- Solo Leveling (Wikipedia) https://en.wikipedia.org/wiki/Solo_Leveling . "when Gates started to open up around Earth again". Use: the feel of rifts as a threat. Ashkarath's "rents" are canon; the look is open. Do not copy Solo Leveling gates (blue portal disc).
- Diablo IV demon read (Blizzard link above). Use: grim detail that still reads "because of the clear shape and color grouping."

Avoid:
- Inventing a body for Ashkarath. Ask Tyler (open question 2).
- Copying Bleach's Hollow masks directly. The canon mask is Tyler's own mesh.
- Giving constructs Mother Sentinel's look. Little Sentinels are allies; failed machinery needs "a shown mechanical fault" (ch07).

### K. Dungeon bosses

Canon: each dungeon boss is a named or larger version of a family (table in section 1). Named variants: "Rootwarden Ruvashi" (D13), "Quay Zhesvara" (D14), "Ashplate Crucible Keeper" (D15), "Seamwalker Collector" (D16).

Method (INFERRED from section 2):
- Same body plan as the family, so the player's learned tells still work.
- One added feature only: scars, an older crest, mineral growth, a bigger version of the tell organ.
- Each boss arena should support its tell (dust from the ceiling, steam outlets, rock pillars). The arenas are level design, not creature art.

---

## 4. How this fits the house style

- **75% bold shapes and real light**: one big readable shape per family; real materials (wet hide, glassy plates, ash, moss fleece) that react correctly to dusk and canopy light. Translucent parts (Velluun ears, Veyrusk plates, glow seams) are where real light shows off.
- **25% manly heroic anime**: weight, power and proud stances on hostile animals; bold glow states and aura only on story beings and storm flyers. No cute hostile creatures.
- **Alien woodland**: every body answers the world facts (shade, long dusk, wet air, big pollinators). Six legs where it makes sense (Velluun already has them).
- **Readable play wins**: every tell from canon is built into the body and has a sound. Test at the game camera first, close-up second.
- **Originality**: real animals for function; outside games and films for method only. No head, coat or silhouette is copied from Avatar, Monster Hunter, WoW, Diablo, Tolkien films or anime.

Per-creature build check (proposal, INFERRED): before modelling, each creature brief lists (1) canon role, diet and tell, (2) one real-animal function reference, (3) one signature feature, (4) the weak-point material, (5) black-silhouette test against its neighbours at game camera, (6) what it must not look like.

---

## 5. Things you may not be thinking about (INFERRED)

1. **Two dragons in one region.** Orvath (wild) and Salarn's dragon fragment both sit in R08. Players will confuse them unless they differ in limb plan, head and colour.
2. **Glow means danger everywhere.** Many canon tells are glows (Zhessik, Osvarek, Veyrusk, Zharveth, Orvath, Esharuun). Pandora-style glowing flora and Velluun-type light at dusk could make "glow" stop meaning "attack". A rule is needed.
3. **"Altered" animals.** Omalvorn and Aelkora are "altered", and so is the young scavenger in S11/S12 (levels 10-24), so this sign is needed early. Canon says the curse does not reverse "permanent biological transformations". A shared visual sign for "altered by Anima or chaos" would help players and story.
4. **Companions must match their wild family.** Mossfoot is a Ruvashi; Ashshell is a young Zharvak ("kilnback"). The companion model and the wild model share a skeleton and head.
5. **Mount vs enemy.** Eshavorn (player mount) versus Esharuun (hostile); Tharuun and Varushi versus Tervuun. Mounts need a calm, saddled read so they never look like threats.
6. **Hunting materials from missing animals.** Kelvran, Kharusk, Lysarel and Zharal hides have no creature record (canon audit finding 1). That decides how many bodies we model.
7. **Rig sharing saves months.** Group families by skeleton (six-leg grazer, four-leg heavy, pack runner, big flyer, many-leg arthropod, swimmer). One rig per group, many bodies. This is a cost choice for Tyler.
   - **Minimum rig set for levels 1-40 (PROPOSAL, pending Tyler):** (1) light quadruped (Ruvashi, Varesh, pack animal, hunt prey); (2) heavy low quadruped (Vharok, Tervuun, Khorvask); (3) six-legged grazer (the Velluun line and its wild cousin); (4) bone-chain serpent (long bodies such as Oruveth); (5) humanoid (hostile humans, constructs). Each rig carries the 12 canon creature clips.
   - **Skeleton and clip donors:** the CC0 Quaternius animal packs already on the PC (Ultimate Animated Animals, Farm Animals; both `License.txt` say CC0 1.0). Use them as skeleton and clip donors only, never as finished bodies (canon art rule: no Earth animal copies). Log each pack in `studio/ASSET-LICENCES.md` first; only part of Ultimate Animated Animals is logged now, and Farm Animals is not.
   - **"Chaos creatures"** is not a canon creature family for levels 1-40. Chaos in canon goes into Salarn and into stone carriers (ch16), not into a monster family. Do not plan one.
8. **Sound is half of each tell.** TARGET pillar 2. Each family needs a wind-up sound in its brief.
9. **Children and young.** Several tells involve young (Aelkir, Zharvak young as Zharveth prey). They need small models too.

---

## 6. Open questions for Tyler

1. Orvath vs Salarn's dragon: should Orvath be four-legged with wings, or wyvern-style (two legs, wings), so it never looks like your dragon? (Need your dragon mockup's limb plan.)
2. Ashkarath has no body description in canon. Do you already have a look in mind, or should we research options for you?
3. Threat glow rule: should attack tells use one reserved glow colour or brightness that no plant or friendly light uses?
4. Is there one shared visual sign for "altered" animals (Omalvorn, Aelkora)?
5. Six legs: only some native animals (like Velluun), or a world-wide rule for native fauna?
6. Names for the wild Ruvashi cousin and the wild Velluun cousin? (Already in the canon audit; repeated because it decides models.)
7. Hunting hides: rename to existing creatures (cheap) or add four new animals (Kelvran, Kharusk, Lysarel, Zharal)? (Canon audit Q.)
8. Is it OK to plan one shared rig per body group (section 5, item 7)?

---

## 7. Sources (pages opened 2026-10-28)

1. Inven Global, "Creating a Dense Open World: a lecture from Yuya Tokuda": https://www.invenglobal.com/monsterhunterworld/articles/6549/creating-a-dense-open-world-a-lecture-from-yuya-tokuda-the-director-for-monster-hunter-world (quotes are the writer's report of the lecture)
2. GameBanshee, Monster Hunter: World interview, monster design: https://www.gamebanshee.com/k4ak6
3. Capcom USA, The making of Malzeno: https://news.capcomusa.com/2022/11/30/the-making-of-malzeno-monster-hunter-rise-sunbreak
4. GamingBolt, Monster Hunter Wilds director on monster rosters: https://gamingbolt.com/monster-hunter-wilds-director-explains-how-monster-rosters-are-decided
5. Blizzard, Diablo IV Quarterly Update June 2021: https://news.blizzard.com/en-us/article/23665024/diablo-iv-quarterly-updatejune-2021
6. Blizzard, Warcraft Rumble animation article: https://news.blizzard.com/warcraftrumble/23923489
7. Team Fortress Wiki, Illustrative Rendering in Team Fortress 2 (summary of the Valve paper): https://wiki.teamfortress.com/wiki/Illustrative_Rendering_in_Team_Fortress_2
8. Game Developer, Enemy attacks and telegraphing: https://gamedeveloper.com/design/enemy-attacks-and-telegraphing
9. Game Developer, Adding weight to your game design part 2, anticipation: https://www.gamedeveloper.com/design/adding-weight-to-your-game-design-part-2-anticipation
10. Gizmodo, Pandora's creatures were partly based on cars: https://gizmodo.com/pandoras-creatures-were-partly-based-on-cars-5422677
11. Gizmodo, Those crazy colour schemes are from the ocean floor: https://gizmodo.com/those-crazy-color-schemes-are-from-the-ocean-floor-an-5423086
12. Wikipedia, Pandora (Avatar): https://en.wikipedia.org/wiki/Pandora_(Avatar)
13. Wikipedia, Speculative evolution: https://en.wikipedia.org/wiki/Speculative_evolution
14. Wikipedia, Smaug: https://en.wikipedia.org/wiki/Smaug
15. Wikipedia, Wyvern: https://en.wikipedia.org/wiki/Wyvern
16. Wikipedia, Ankylosaurus: https://en.wikipedia.org/wiki/Ankylosaurus
17. Wikipedia, Pangolin: https://en.wikipedia.org/wiki/Pangolin
18. Wikipedia, Cassowary: https://en.wikipedia.org/wiki/Cassowary
19. Wikipedia, Monster Hunter: https://en.wikipedia.org/wiki/Monster_Hunter
20. Wikipedia, Solo Leveling: https://en.wikipedia.org/wiki/Solo_Leveling

Tried but blocked or unreadable: ArtStation Magazine (Terryl Whitlatch profile; domain blocked), Creative Bloq (blocked), GameSpot Diablo 4 art direction (fetch failed), Valve TF2 PDF (no PDF reader here), Kurama section of the Naruto character list (not reached). Gaps: no opened source on anime beast design (DBZ, Naruto, Jujutsu Kaisen, Slime) or WoW creature art direction; those influences are INFERRED here.

Canon files read: `07-Creatures-and-Companions.md`, `data/creatures.csv`, `data/native_creature_names.csv`, `data/mounts.csv`, `data/native_mount_names.csv`, `data/dungeons.csv`, `data/regions.csv`, `data/visual_authority_updates.csv`, `11-Interface-Art-Audio-and-Cinematics.md`, `33-Native-Names-and-Materials.md`, `59-Claude-Continuation-and-Visual-Pilot.md`, `sources/2026-10-16-Salarn-Returns-and-Ashkarath-Falls.md`. Also `studio/DECISION-LOG.md`, `OPEN-QUESTIONS.md` (44), `docs/specs/rebuild/canon-audit/creatures-dungeons.md`, `docs/research/2026-10-27-world-depth-terrain-alien-ecology.md`.
