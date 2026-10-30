VARESH FOREST LOOK SPEC v1.1 (CR002, Brand-Jaw, forest version). 2026-10-30. UNTESTED. This replaces v1.

Status: this is an adversarial correction of v1. I re-read brief sections 1, 4 and 12 and DECISION-LOG lines 119–127. I opened and re-checked 7 source pages myself: PV, PT, GEK, WHI, ML, G3 and G5. The other quotes come from the earlier research passes and I have not re-checked them; they are marked "(not re-verified)". No files were edited and nothing was downloaded. Every number is a proposal. None counts as proven until it passes the 64 px silhouette check, brief section 12(d) and `studio/REVIEW-CHECKLIST.md`.

Labels used below:
- SOURCED: comes from a page that was opened and quoted.
- INFERRED: our own reasoning.

Note on coordinates: the section 12 numbers use the old block-out frame, where the nose tip is at y 0.575. Before any head work, measure the sculpt's nose tip, which points +Y with up +Z and the origin at the feet. Then re-anchor every head number as an offset back from that tip. The ratios in head lengths stay the same (L = 0.21 m).

---

**1. Creature pitch**

Varesh is a low, wedge-fronted pack hunter that looks grown from the R01/R02 forest floor.
- Its hairless hide is dark brown-grey bark, never black.
- Moss crust sits in the fissures. Short lichen tassels hang at the jaw angle, the elbows and the rump.
- A pack at rest between root buttresses should read as more roots.

The head is a small, square skull under a shovel-shaped plate of bark-covered bone. The plate overhangs small slit eyes that never glow. It holds one shuttered lens.

**One tell (house style: "One tell. No glow at rest.")** The two flankers peel out of the tree line. In a single 1.2 s event (MOVE2) the leader:
- drops its head,
- raises its back shingles,
- pins its ears,
- and opens the lens. Amber light runs along the seams of the brow and jaw.

Then it pounces. Every part of this is driven by one `tell` value, so it reads as one tell, not several. If the player hits the lens during the crouch, the light cuts out and the pounce breaks.

It takes Pandora's principles but none of its animals:
- Colour comes from the creature's job. Summers: "colors were driven by what roll the creature played" [G1] (not re-verified).
- Glow must mean something. Yap judged "if the glow made sense on the creature" [G3] (verified).
- Shapes are worked out from function. Page: "I tried to resolve it from a physics standpoint" [ML] (verified).
- Surface break-up keeps it from looking like a toy [G2/G4] (not re-verified).

Yap: "We were definitely not going for cute" [G3] (verified).

---

**2. Silhouette and anatomy change list (sculpt base, build order)**

Frame: nose +Y, up +Z, origin at the feet. Body about 1.1 m from nose to rump, shoulder about 0.60 m, tail extra (DECISION-LOG line 119). Steps 1–3 carry the most "not a hyena" value and add no triangles.

1. **Flatten the hyena slope.**
   - Raise the hip 0.04–0.06 m, so the back falls only about 0.05 m from withers to hip.
   - Get most of the rise from the hind metatarsus. That length counts inside step 3's 15% cap and is not added on top of it.
   - Keep some slope and the heavy forequarters. Tyler chose "hyena-heavy shoulders" (line 119), and a level back reads as a wolf.
   - Why: "relatively underdeveloped hindquarters" [SH] (not re-verified).

2. **Drop the head carriage.**
   - At rest the top of the brow plate sits 0.04–0.07 m below the withers (z about 0.53–0.56).
   - The tell must still show a clear further drop of about 25°, so the lens aims at the player. Do not set the rest pose so low that the canon "leader lowers its head" becomes invisible.

3. **Lengthen and thin the lower limbs.**
   - Lengthen the forearm and the cannon bones by 10–15% in total, capped at 15% to avoid a maned-wolf or deer read.
   - Thin the lower-leg girth by about 15%. Keep the girdle muscle.
   - Sources: "Increase in length of distal limb bones" [CUR]; "Digitigrades generally move more quickly" [DIG] (both quoted in the brief).

4. **Withers wedge and shoulder plates.**
   - Sharpen the top of the scapula into a ridge.
   - Add one plate per side over the scapula spine: 0.10 × 0.06 m, standing 0.010–0.015 m proud, with a recessed seam where it meets flesh.
   - The plates must not hinder the sliding-scapula rig (brief section 2). Skin them to the scapula bone.
   - Budget: about 150–250 triangles per side.
   - Canon: "Organic armor/flesh separation".

5. **Gaunt barrel, done mostly in the bake.**
   - Tuck the belly line up 0.03–0.04 m.
   - Ribs and hip points get 0.005–0.010 m relief in the normal map only.
   - Keep the shoulders and thighs full.
   - Source: "tight skin" [UL] (from brief section 12(b)).

6. **Dorsal bark shingles.**
   - 5 overlapping plates (cap 7) from the withers to mid-back: 0.05–0.06 m tall at the withers, tapering to 0.01 m by the loin.
   - Blunt, never spikes, never lit.
   - The leader raises them 15–25° on the tell, using 1–2 bones. Flankers stay flat.
   - Budget: about 400–600 triangles.
   - Source: piloerection makes "the animal appear larger" [PILO] (not re-verified).

7. **Feet.**
   - Toes 0.01 m longer.
   - Hooked dark claws: 0.025–0.030 m at the front, 0.020 m at the back.
   - One carpal spur per foreleg, 0.03 m long, angled back.
   - Four separate toes and no thumb or dewclaw-thumb, so nothing reads as the viperwolf's "primate-like paws" [PV] (verified).
   - Budget: about 300–400 triangles.

8. **Cheek plates.**
   - One per side over the zygoma: 0.06 × 0.03 m, standing 0.005 m proud, with 2 mm bevels.
   - They continue the brow plate's planes back to the jaw hinge.
   - Budget: about 100 triangles.

9. **Cheek and foreleg root feelers: CUT from v1.**
   - They sit too close to the Thanator, which keeps a "movable crest and quills" [ML] (verified).
   - They are close to "long soft whiskers" on the cute list.
   - They add a second moving tell and do not read at 64 px.
   - Replacement: 2 short, static, root-like spurs per side at the jaw angle, 0.03–0.04 m, swept back. They are part of the cheek-plate mesh and never move. About 40 triangles.

10. **Lichen tassels and skin flaps.**
    - 6–10 short pendent tassel cards, at most 0.05 m, in the style of Usnea lichen.
    - Place them at the jaw angle (not as a centred chin "goat beard"), the backs of the elbows and the rump edge.
    - Sculpt ragged dermal flaps along the jaw line and the belly edge.
    - The gecko's flaps scatter shadows, "making its outline practically invisible" [GEK] (verified).
    - Hairless is the newest Tyler decision (line 127), so the brief's ruff (line 119 and brief section 4) is dropped.
    - Keep them off the brow, the lens and the tail.
    - Budget: about 150–250 triangles.

11. **Tail (lowest priority; drop the extras if the 64 px silhouette clutters).**
    - Keep the blunt stiff tail: "stiff tail" [THY] (not re-verified).
    - Bark-skin texture only, no plates or shingles. Plates on the tail would echo the Thanator's "armored tail" [PT] (verified).
    - Slightly flattened underside so it reads as a rudder. No club and no stinger.
    - About 0 extra triangles.

12. **Head.** Follows section 3 of this spec.

**Triangle budget** (untested):
- Added parts: about 1.4–2.0k triangles.
- Head set: about 1.0–1.4k. This covers teeth (upper and lower rows as simple wedges), gums, eyes, lens, lid and ears.
- Body and jaw: about 6.6–7.6k.
- Total target 10k. Check it after the decimate or retopo bake.

---

**3. Head and Brand-Jaw, in forest terms**

Dimensions are from brief section 12, re-anchored to the sculpt's nose. L = 0.21 m, kept small because "a large head shape increased perceived cuteness" [BABY] (not re-verified).

- **Skull block.**
  - Square and flat-topped (superellipse 3.0), never a dome.
  - Sagittal ridge 0.6–1.0 cm high [SAG].
  - Bony cheek width 0.134 m; 0.155 m with masseter. This must be the widest point.
  - Depth 0.16 m.
  - Muzzle 0.084 m long, square-ended, convex in profile with no stop.
  - Flat nose pad 0.060 × 0.035 m, 3 mm proud.

- **Brow plate ("bone-bark shovel").**
  - Half-width 0.068 m at the front, narrowing to 0.045 m.
  - Front edge 2.5 cm thick, rear 1.2 cm.
  - Overhangs the eye sockets by 1.5–2.0 cm.
  - Flat top tilted 8–12° nose-down.
  - Downward V from the front, centre dipping 1.0–1.5 cm. Threat brows point "down and in" [PMC-V].
  - 2 mm bevels.
  - Surface: layered bark ridges with chipped edges, mostly free of moss.
  - It is a forward shield only. Never a ring of plates around the back of the skull, never quills, never moving. The Thanator's quills sprout from "each armor plate" around the skull [PT] (verified).

- **Lens ("heartwood lantern").**
  - A 2.2 cm disc in a notch on the plate's front underside, on the midline.
  - Faces 20° below forward.
  - The lid is plate material and closes flush, so at rest the head reads as a blank slab.
  - Model: flashlight fish shut their light organs off "using either a dark lid" [ANOM] (brief).
  - The wet membrane ring sits under the lid and shows only when the lid opens. At rest no glossy ring is visible that could catch light as a third eye or a fake glow.
  - The ring is the weak point.
  - All three pack members carry the lens; only the leader opens it.

- **Two-part jaw.**
  - Separate lower jaw hinged 0.72 L back from the nose.
  - Lower-jaw depth: 5.0 cm at the hinge, 4.2 cm under the carnassial, 2.2 cm at the chin.
  - The chin line is level or hooks down, never rising.
  - Gape limit 80° [THY]. No split jaw and no distensible jaw: the Thanator has "massive distensible jaws" [ML] (verified).
  - Mouth corner 4 cm behind the eye, sloping about 7° down. Upper lip overhangs by 0.5 cm.
  - A dark gum band 0.008–0.012 m tall, so stained teeth show slightly with the mouth shut.
  - Leader variant: one torn lip or one longer fang, as a small separate mesh piece so the UVs can stay mirrored. No asymmetric gape.

- **Eyes.**
  - Slits 1.6 × 0.5 cm, sunk 1.0–1.5 cm under the overhang.
  - Front end tilted 10–15° down, each facing about 30° off forward.
  - Dark and wet, never emissive.
  - **No eyeshine** (v1 had it as an option). The fear cue in the viperwolf script is "several pairs of reflective green EYES" [ML] (verified). In a dark scene, eyeshine also reads as glow at rest.

- **Ears ("bark blades").**
  - 7–8 cm long, at most 1.5 cm wide, 0.4 cm thick.
  - Root behind the plate, lying 15–25° off the head axis with at most 10° of lift.
  - Pinned fully flat on the tell.
  - Never rounded hyena ears, "rounded rather than pointed" [SH], and never upright triangles.

---

**4. Hide, material zones, palette and glow**

**Texture set.** One 2K set:
- albedo (with alpha for the cards),
- normal,
- a packed mask: R = AO, G = roughness, B = emission mask.

This needs a custom spatial ShaderMaterial in Godot 4.7, not StandardMaterial3D, for two reasons:
- StandardMaterial3D's ORM channel reads B as metallic.
- `instance uniform` only works in a shader.

**Draw calls.** Two surfaces sharing the same textures:
- an opaque body,
- an alpha-scissor surface for the tassel cards.

That means 2 draw calls per creature (INFERRED; measure in the performance check).

**Texel split:**
- head, brow and lens: 25%
- bark skin and legs: 45%
- plates: 20%
- mouth, teeth, eyes and cards: 10%

Mirror the body UVs left to right to save space.

**4A. Principles for the hide**
- Disruptive marks must "contact the outline" [DISR] (not re-verified).
- Countershading [CTR], with only a one-step value change.
- Moss sits in the grooves, as sloth algae does [SLO].
- Moss mask = AO/cavity [80B] × an up-facing gradient [80A]. Bake it into the texture, not world-projected, because the creature moves.
- Surface break-up is mandatory [G4] (not re-verified).
- Not Pandora's look: Pandora's fauna was "entirely devoid of hair" [ML] (verified), and the viperwolf is "Black-on-black SHAPES" based on "footage of minks" [ML] (verified). Varesh is also hairless, so its difference must come from a matte, mottled brown-grey bark surface with plates and moss. Never sleek, glossy or near-black. No large albedo area below about #241F1A apart from the eyes and mouth.

**4B. Material zones**
- **Z1 bone-bark plates** (brow, cheeks, shoulders, back):
  - roughness 0.75–0.85
  - layered ridges, darker chipped edges
  - thin moss crust on up-facing tops only; the brow mostly clean
- **Z2 bark skin:**
  - roughness 0.85–0.90
  - fissures along the body axis on the flanks and ringing the limbs
  - disruptive patches crossing the outline at the shoulder–foreleg joint, the haunch–thigh joint and the tail root
- **Z3 moss:**
  - roughness 0.95
  - flat, crusty normal detail, no rim or fuzz (a soft rim reads plush or cute)
  - heaviest along the spine, the top of the neck and the tops of the shoulders; none on the belly
- **Z4 lichen tassels and flaps:** pale grey-green cards plus sculpted flaps.
- **Z5 lens assembly:**
  - lid in Z1 material
  - membrane ring roughness 0.12–0.18, hidden at rest
  - lens core is glow zone G1
- **Z6 mouth:**
  - gums dark and wet, roughness 0.35
  - teeth stained, never white or black, roughness 0.4. The viperwolf has "a full set of black teeth" [PV] (verified).
- **Z7 eyes:** roughness 0.1, never emissive. With the gums, these are the only glossy surfaces seen at rest, and both sit in shadow.
- **Z8 belly:** one value step lighter and warmer than the back, still dark. No cream.

**4C. Palette** (INFERRED; check against the R01/R02 ground and fog in the engine)

Bark skin:
- deep #2B2620
- mid #463D33
- ridge #6B5F50

Plates:
- bone-bark #7A7263
- chip shadow #4E4740

Moss:
- groove #2F3B22
- lit #56682F
- tip #7C8A3E

Lichen:
- tassel #9AA58A
- crust spots #B6B89A

Other surfaces:
- belly #5A4F43
- membrane #2A2F2C
- gums #3A1E1E
- teeth #B9AE95
- eye #1A1410, iris #5A3E1C

Glow, on the tell only:
- lens #FFE7A3
- seams #F2B33D
- falloff #C9741E

Alternative glow: sulphur #E8F07A. Never cyan or teal.

Test against dusk fog #3E4A4F and sky #6F7E86. At rest the hide should sit at about 15–30% luminance.

**4D. Glow colour: open for Tyler.** The brief's "cold accent light" was the brief's own guess (brief section 4, "Shared ... INFERRED"), not a Tyler decision.
- For warm amber: it fits "Lantern Wolf", gives the strongest contrast against blue-green dusk, and stays away from Pandora cyan.
- Cost of amber: the World look has warm "lanterns" in the towns (line 114), so the tell could be mistaken for friendly light near the Ford.
- Sulphur avoids that confusion.

Add this to OPEN-QUESTIONS.

**4E. Glow-on-tell layout (leader only)**

Glow lines sit in recessed seams that read as dark crevices at rest. Keep the moss beside the seams, not in them, so the lit line reads clean.

Use no painted stripes. Cameron's starting idea for Pandora creatures was "a race car with racing stripes" [G5] (verified). That is Pandora's signature look, so avoiding it keeps Varesh original. (v1 wrongly called it a rejected look.)

Lit in v1:
- G1 lens core: the brightest point.
- G2 brow-plate rim seam around the lens.
- G3 jaw-hinge seams: one short line each side.
- G5 shoulder-front seams: two short lines per plate.

G4, the spine chain, is off by default and is an open point for Tyler. It is close to the rejected Spine-Lamp direction, and canon says "avoid generic glowing spikes everywhere".

Behaviour:
- `instance uniform float tell` (0–1) drives emission, shingle raise, ear pin and lid open together.
- Emission is **exactly 0** whenever `tell` = 0. Clamp it in the shader; "about 0" is not allowed.
- MOVE2 ramps over 1.2 s, MOVE3 over 1.8 s. Peak energy about 3–4.
- An interrupt sets 0 at once. Optional 0.2 s fade on recovery.
- Flankers are hard-locked to 0.
- Optional OmniLight3D at the lens: created or enabled only while `tell` > 0, no shadows, range about 2 m, one per leader.
- The glow never replaces the readable head-drop pose: "Neither glowing materials nor bloom substitute for readable form" [ch11].

Bark micro-detail: a tiling 512 px bark normal on UV2, masked, written into the custom shader. The StandardMaterial detail layer [GDT] shows the method. No triplanar on the skinned mesh, because it is likely to swim (INFERRED).

---

**5. Must-avoid list**

**Pandora copies**
- Six legs: viperwolf "six legs" [PV], thanator "six legs" [PT].
- An extra eye pair, or a glossy ring that reads as one at rest.
- Primate-like paws or thumbs: "primate-like paws" [PV], "Opposable thumbs" [ML].
- Neck or shoulder breath slits.
- A queue or neural braid.
- A split, triple or distensible jaw.
- Black teeth.
- Green eyes, reflective eyeshine, or several pairs of eyes in the dark.
- A sleek black-on-black, mink-like glossy body.
- A hyena-laugh call: the script gives the viperwolf "a hyena's psychotic LAUGH" [ML].
- Thanator features:
  - a ring of plates around the back of the skull,
  - quills of any kind,
  - a movable crest, feelers or flaps on the head,
  - an armoured or plated tail.
- Cyan or teal glow, and racing-stripe lines.

**Cute**
- A big or round head; a domed cranium.
- Big, round or exposed eyes.
- Round cheeks.
- An upturned mouth corner.
- Round or disc ears.
- Long or moving whiskers or feelers.
- Plush or fuzzy moss.
- A centred chin "beard".
- Curves as the main forms.
- Pastel or bright colours.

**Dog or wolf**
- A stop with upright triangle ears.
- A tapered snout.
- A level, balanced back.
- Short blunt claws.
- A cream belly.
- A fur ruff.

**Hyena**
- A steep back slope.
- Head held high.
- Rounded ears.
- A mane.
- Spots.
- A bulky round neck with no plates.
- The laugh.

**Generic fantasy beast**
- Glowing spikes.
- Any glow at rest.
- Glow on the flankers.
- More than 7 back plates.
- Plates beyond the brow, cheeks, shoulders and back.
- Glow on plate faces instead of in seams.
- A smooth single-colour hide.

---

**6. Reference images to open and show Tyler with the plan** (page links; capture or link the lead image; no downloads)

Forest camouflage and hide:
1. Mossy leaf-tailed gecko: https://en.wikipedia.org/wiki/Mossy_leaf-tailed_gecko
2. Markia hystrix: https://en.wikipedia.org/wiki/Markia_hystrix
3. Usnea: https://en.wikipedia.org/wiki/Usnea
4. Sloth: https://en.wikipedia.org/wiki/Sloth
5. Disruptive coloration: https://en.wikipedia.org/wiki/Disruptive_coloration

Anatomy and function:
6. Thylacine: https://en.wikipedia.org/wiki/Thylacine
7. Dhole: https://en.wikipedia.org/wiki/Dhole
8. Anomalopidae: https://en.wikipedia.org/wiki/Anomalopidae

Design method:
9. Monster Hunter World, Tobi-Kadachi: https://www.gameinformer.com/b/features/archive/2017/11/15/monster-hunter-world-bestiary-day-2-the-shocking-tobi-kadachi.aspx (not re-verified)
10. G2: https://gizmodo.com/the-genesis-of-avatar-and-avoiding-the-plastic-toy-fr-5464692
11. G1: https://gizmodo.com/27-avatar-questions-answered-by-the-movies-designers-5464478

"Not like this" boards:
12. Viperwolf: https://www.avatar.com/pandorapedia/viperwolf
13. Thanator: https://www.avatar.com/pandorapedia/thanator

Also show `docs/specs/rebuild/world-references/` (WORLD-LOOK.md).

---

**Sources key**

Gizmodo (Avatar designers):
- G1: https://gizmodo.com/27-avatar-questions-answered-by-the-movies-designers-5464478
- G2: https://gizmodo.com/the-genesis-of-avatar-and-avoiding-the-plastic-toy-fr-5464692
- G3: https://gizmodo.com/those-crazy-color-schemes-are-from-the-ocean-floor-an-5423086 (verified)
- G4: https://gizmodo.com/pandoras-creatures-were-partly-based-on-cars-5422677
- G5: https://gizmodo.com/5-designers-reveal-secrets-of-james-camerons-avatar-5420143 (verified)

Pandora pages:
- ML: https://monsterlegacy.net/2015/09/27/avatar-pandora-thanator-ikran-toruk-fauna/ (a fan compilation of art-book and script quotes; verified)
- PV: https://www.avatar.com/pandorapedia/viperwolf (verified)
- PT: https://www.avatar.com/pandorapedia/thanator (verified)

Animal anatomy and behaviour (Wikipedia):
- SH: https://en.wikipedia.org/wiki/Spotted_hyena
- THY: https://en.wikipedia.org/wiki/Thylacine
- DIG: https://en.wikipedia.org/wiki/Digitigrade
- CUR: https://en.wikipedia.org/wiki/Cursorial
- PILO: https://en.wikipedia.org/wiki/Piloerection
- WHI: https://en.wikipedia.org/wiki/Whiskers (verified; no longer used for a mechanic)
- ANOM: https://en.wikipedia.org/wiki/Anomalopidae
- SAG: https://en.wikipedia.org/wiki/Sagittal_crest
- BABY: https://en.wikipedia.org/wiki/Baby_schema

Camouflage (Wikipedia):
- DISR: https://en.wikipedia.org/wiki/Disruptive_coloration
- CTR: https://en.wikipedia.org/wiki/Countershading
- GEK: https://en.wikipedia.org/wiki/Mossy_leaf-tailed_gecko (verified)
- SLO: https://en.wikipedia.org/wiki/Sloth

Shape language and expression:
- UL: https://blogs.ulster.ac.uk/scottmoore/?p=2002
- PMC-V: https://pmc.ncbi.nlm.nih.gov/articles/PMC6097630

Texturing and engine:
- 80A: https://80.lv/articles/see-how-to-make-custom-moss-shader-burned-fire-decal-in-unreal-engine-5
- 80B: https://80.lv/articles/blending-moss-using-occlusion-with-substance-3d-painter-s-compare-mask/ (names the method only, no steps)
- GDT: https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html

Canon:
- ch11: canon chapter 11, line 37

**Source gaps**
- Fan wikis returned HTTP 402, and "Fauna of Avatar" on Wikipedia returned 404.
- No WoW or Diablo texturing page was opened.
- The custom shader route (instance uniform, B-channel emission, manual detail layer) has not been tested in Godot 4.7.
- The 2-draw-call estimate has not been measured.

**Open points for Tyler (OPEN-QUESTIONS candidates)**
1. Glow colour: amber or sulphur. Amber's cost is that it may be confused with friendly town lanterns.
2. G4 spine sweep (off by default).
3. Confirm the ruff is dropped. Line 119 named a "short ruff"; line 127, which is newer, says hairless.
4. Carried over: the level-6 S76 pack versus canon level 20, and the 0.8 s / 2 m S76 tell versus canon's 0.7 s / 4 m.

---

**CHANGES FROM v1**

1. Removed the unsourced quote "beautiful, dangerous". It is not on the G3 page; I checked. Kept "We were definitely not going for cute", which is on G3.
2. Fixed the racing-stripes claim. The quote is Cameron's starting idea for Pandora creatures, not a rejected look [G5]. The reason to avoid it is that it is Pandora's signature.
3. Cut the cheek feelers that swing forward, and the foreleg feelers. They are close to the Thanator's "movable crest and quills" [ML], they hit the cute-whisker rule, they make a second tell (house style allows one), and they cost rig work while staying invisible at 64 px. Replaced them with static jaw-angle root spurs.
4. Removed the tail shingles, and "tail" from the list of places plates may go. They conflicted with v1's own must-avoid item, the Thanator's "armored tail" [PT].
5. Removed the optional eyeshine. It is the viperwolf script's exact fear cue ("reflective green EYES" [ML]) and reads as glow at rest in the dark.
6. The membrane ring is now hidden under the lid at rest, so a glossy ring cannot read as a third eye or fake glow.
7. Glow at rest is now strict: emission clamped to exactly 0 when `tell` = 0, flankers hard-locked to 0, and the OmniLight enabled only during the tell. v1 said "about 0".
8. One `tell` value now drives the head drop, shingles, ear pin, lid and seams together, so they read as one tell, as house style requires. Shingles are leader only.
9. Added an anti-viperwolf rule for the hairless hide. Pandora fauna was "entirely devoid of hair", and the viperwolf is "Black-on-black" and mink-based [ML]. Varesh needs a matte brown-grey mottled surface with an albedo floor.
10. Moss rim and fuzz removed (plush and cute risk). Moss is kept out of the glow seams.
11. Lichen: no centred chin beard (goat or cute read). Fewer, shorter tassels (6–10, at most 0.05 m), and none on the tail.
12. Feet: explicitly four toes and no thumb, against the viperwolf's "primate-like paws" [PV] (verified).
13. Step 1 and step 3: the metatarsus lengthening is now counted inside the 15% cap instead of added on top of it.
14. Step 2: the rest head must leave room for a visible 25° drop on the tell.
15. Shoulder plates must follow the sliding scapula (brief section 2).
16. Engine feasibility:
    - The packed-mask B emission and `instance uniform` need a custom ShaderMaterial, since StandardMaterial ORM reads B as metallic.
    - The detail layer is reimplemented in that shader.
    - Two surfaces (opaque plus alpha scissor) make about 2 draw calls.
    - The texel split is rebalanced (skin 45%, plates 20%), with mirrored UVs.
    - The leader's torn lip or fang becomes a separate mesh piece to keep the mirroring.
17. Triangle budget now includes the teeth, gums, eyes, lid and ears (about 1.0–1.4k), which v1 left out.
18. Glow colour note fixed: "cold accent" was the brief's own inferred line, not a Tyler decision. Added the amber cost (confusion with friendly town lanterns from WORLD-LOOK).
19. The "only glossy surface" claim is corrected. The eyes and gums are glossy too, both in shadow.
20. Closed two source gaps with verified quotes: the viperwolf's dark mink-like body and the Thanator's movable quills, both from ML. The rest of the sources are labelled verified or not re-verified.
21. Added an open point on dropping the ruff (line 119 against the newer line 127), and carried over the S76 timing mismatch from brief section 1.