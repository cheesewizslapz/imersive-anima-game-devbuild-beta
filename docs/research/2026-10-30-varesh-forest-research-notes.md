=== pandora ===
Research return: how Avatar's creature designers made Pandoran predators read as part of the forest, for Varesh (CR002)

Every quote below comes from a page I opened. The Avatar fandom wiki pages for Viperwolf and Thanator returned HTTP 402, so nothing here comes from them. I found no source that gives the viperwolf's full design story. Two things are the page writer's words, not a named designer's: the viperwolf script lines on monsterlegacy, and the claim on Gizmodo's "27 questions" page that the Thanator is based on a panther. I downloaded nothing and edited no files.

## Sources opened
1. https://gizmodo.com/27-avatar-questions-answered-by-the-movies-designers-5464478
2. https://gizmodo.com/the-genesis-of-avatar-and-avoiding-the-plastic-toy-fr-5464692
3. https://gizmodo.com/those-crazy-color-schemes-are-from-the-ocean-floor-an-5423086
4. https://gizmodo.com/pandoras-creatures-were-partly-based-on-cars-5422677
5. https://gizmodo.com/5-designers-reveal-secrets-of-james-camerons-avatar-5420143
6. https://monsterlegacy.net/2015/09/27/avatar-pandora-thanator-ikran-toruk-fauna/ (fan compilation of art-book and script quotes)
7. https://www.avatar.com/pandorapedia/viperwolf
8. https://www.avatar.com/pandorapedia/thanator
9. https://blog.playstation.com/?p=387127 (Frontiers of Pandora creature team)
10. https://gamedeveloper.com/design/avatar-frontiers-of-pandora-explores-the-unseen-lands-of-james-camerons-sci-fi-epic (I saw this quote in a search result only, so it is weak evidence)

## Principles we may use

**P1. Colour and markings come from the animal's job in the ecosystem, and they work as camouflage first.**
- Tully Summers [1]: "The overall colors were driven by what roll the creature played in the eco system."
- Summers [1]: "Viper wolves are nocturnal pack hunters," and "Even their colorful skin could be considered camouflage when seen against the vibrant alien jungle."
- For Varesh: a dark bark and moss base is the right call for a predator that hunts under the canopy. The markings should break up its outline against our trees. They should not decorate it.

**P2. Glow only where it makes sense, and keep it rare.**
- Daphne Yap [3] judged the patterns by "if the glow made sense on the creature."
- Robert Stromberg [2] warned that glow "can look really bad, really fast," and that "the scare is that it's going to look like a black-light Elvis painting." He also described testing "layers of diffusion, amounts of glow, intensity of color, color combination."
- For Varesh: this backs Tyler's "glow only on attack" rule. Use one emissive channel, keep it dim by default, and ramp it up only for the leader's pounce tell. That keeps the glow meaningful, so it never becomes a black-light poster. Test glow strength in our forest lighting, as they did.

**P3. Use colours and patterns real animals have, but never lift one animal's pattern whole.**
- Neville Page [3]: "We didn't invent a whole new palette," and the colours "exist on animals today."
- Page [3] warned against direct lifts: "it would be too obvious: You're a Mountain Banshee with a monarch butterfly pattern."
- For Varesh: take patterns from real bark-mimic and lichen-mimic animals (for example moss-like geckos and moth bark camouflage) and blend them. No single recognisable animal pattern.

**P4. Surface break-up is what stops a creature looking like a toy.**
- Yuri Bartoli [2]: "The challenge was to make brightly colored creatures that didn't feel like plastic toys." He pointed to "a subtle break up in the live frog that makes all the difference."
- Page [4]: without skin texture, "it would look toylike."
- Wayne Barlowe [1] described "vivid markings and almost amphibian-like body textures."
- For Varesh: a hairless hide needs fine break-up in the texture: pores, scale and plate seams, and moss in the crevices. That has to carry in the 2K texture set and the baked normal map, because a 10k-triangle mesh cannot hold it as geometry. A smooth, single-colour hide will look like plastic.

**P5. Build the anatomy from physics and real biology.**
- Page [6]: "Rather than drawing shapes, I tried to resolve it from a physics standpoint."
- Bartoli [2] kept "several books on animal anatomy, biology and vertebrate morphology around."
- The Frontiers of Pandora team [9]: "Anatomy and function of animals rely heavily on real-life Earth references."
- For Varesh: every odd feature (brow plate, lens, two-part jaw) needs a believable job and a believable muscle and bone layout. This matches our no-guessing rule.

**P6. Hairlessness makes it read as alien.**
- Monsterlegacy [6] (and Tully Summers [1]) say Pandora's creatures went hairless to "accentuate the creatures' other-worldliness."
- For Varesh: the current hairless sculpt is the right base. Moss and lichen growth can stand in for fur, which also makes it look grown from the forest.

**P7. Threat displays: parts that flare or open as a warning.**
- Bartoli [1]: "The Thanator as well has skin flaps that flare out."
- For Varesh: our version of this principle is the leader's lens opening as it drops its head. We do not use flaps.

**P8. Build the senses around the place it hunts.**
- Frontiers of Pandora [9]: creatures have "unique detection abilities" suited to their regions. The Echo Stalker "is a blind animal using echo-location to hunt."
- For Varesh: the lens plays this role, a sense organ that only matters at the moment of the strike.

**P9. Fear comes from a dark, liquid outline and from eyeshine, not from glow.**
- The viperwolf script [6]: "Black-on-black SHAPES which seem to flow like liquid," with "several pairs of reflective green EYES."
- The Pandorapedia viperwolf page [7]: it "hugs the ground or clings to a tree branch."
- Barlowe [4]: the Thanator is "that dynamic apex predator that we see so frighteningly real on the screen."
- For Varesh: the fear comes from a low, dark outline that is hard to separate from the trees, a ground-hugging stalk, and believable reality. Our eyes stay non-glowing, as decided. A faint eyeshine (reflection only, not glow) would be a cheap, real-animal fear cue, but adding it is Tyler's call.

**P10. "Beautiful, dangerous."**
- Magnus Jansén [10]: "Pandora is a beautiful, dangerous place."
- Yap [3]: "We were definitely not going for cute."

## Signature features we must avoid copying

**Pandora-wide rules** [1][6]: "six legs, an extra passive eye, four digits, threat displays, decoupled breath intakes," plus the "queue" (the neural braid).
- Keep Varesh four-legged.
- No extra passive eye pair. Our single lens sits on the brow plate and is lidded, but it must not read as a second pair of eyes.
- No four-digit Pandora hands, and no thumbs on the legs. The viperwolf has "Opposable thumbs on the first two pairs of limbs" [6] and "primate-like paws" [7].
- No breathing holes on the neck or shoulders. Bartoli [1] called them "decoupled breath intakes."
- No queue or neural braid tendril.

**Viperwolf:**
- Six legs, primate-like paws, a running-and-climbing gait ("run like a dog and climb like a monkey" [6]).
- "a full set of black teeth" [7]. Our teeth must not be black.
- Several pairs of green eyes [6].
- A sleek, mink-like body (the team looked at "footage of minks" [6]).
- **Sound warning:** the script gives the viperwolf "a hideous sound, like a hyena's psychotic LAUGH" [6]. Because Varesh started from a hyena base, its audio must not use a hyena laugh, or it will read as a viperwolf.

**Thanator:**
- "a black six-limbed panther from Hell, with an armored head and massive distensible jaws" [6].
- "its crest of ten sensory quills" on "each armor plate encircling the back of its skull" [8].
- "the movable crest and quills" [6].
- An armoured, venomous tail ("its armored tail" [8]; "a venomous, striking tail" [6]).
- A "Dunkleosteus-inspired head" [6].
- **Risk for Varesh:** our shovel brow plate must stay a forward brow shield. It must not grow into a ring of plates around the back of the skull, sprout quills, or flare. The new blunt, stiff tail must have no armoured club or stinger. The two-part jaw should open like a real heavy-jawed predator's, not stretch wide like the Thanator's distensible jaw.

**The Banshee's overall look:** "superslick and aerodynamic, and be like a race car with racing stripes" [4][5]. Avoid hard-edged racing-stripe glow lines. Our pounce-tell markings should follow the bark grain and the muscle groups, and look like they grew there, not like paint.

## How this maps onto Brand-Jaw
- **Hide:** a dark, wet bark base with lichen and moss in the folds and seams. The break-up lives in the texture and normal map, so it costs no triangles.
- **Glow:** one emissive mask that is near zero at rest. Only the leader ramps it up: the lens light plus a few marking lines along the jaw seam and the brow plate. These lines follow the anatomy, not stripes.
- **Outline:** a low, front-heavy stalking pose. Keep the hyena sloping back, but break up the hyena read with the brow plate, a deeper jaw, and moss fringes in place of a mane.
- **Untested:** all of these are principles only. None has been checked in our engine or against the review checklist.

=== camo ===
Varesh hide and material spec, 2026-10-30, for a dusk woodland. Every page below was opened, and each carries a short quote. Where a page did not support a claim, I say so. Everything is untested.

## A. Sources (opened, quoted)
1. https://en.wikipedia.org/wiki/Disruptive_coloration: a disruptive pattern works by "breaking up the outlines of an animal". The marks must "contact the outline so as to break it up". "The leopard" is "a disruptively camouflaged (and countershaded) predator."
2. https://en.wikipedia.org/wiki/Countershading (Thayer's law): "Animals are painted by Nature darkest on those parts which tend to be most lighted by the sky's light". It works by "'painting out' the self-shadowing". It is "the basis of camouflage in both predators and prey."
3. https://en.wikipedia.org/wiki/Crypsis: "a light belly to a darker back". It also lists "background matching, disruptive coloration, reduction of shadow".
4. https://en.wikipedia.org/wiki/Mossy_leaf-tailed_gecko: "grayish brown to black or greenish brown". Its markings are "meant to resemble tree bark", down "to the lichens and moss found on the bark". Its dermal flaps "scatter shadows" and leave the outline "practically invisible".
5. https://en.wikipedia.org/wiki/Sloth: "grooved hair that is host to symbiotic green algae". "The fur hosts symbiotic algae, which provide camouflage."
6. https://en.wikipedia.org/wiki/Markia_hystrix (lichen katydid): its colours and patterns "closely resemble the Usnea lichen", and it is "highly spiny".
7. https://en.wikipedia.org/wiki/Usnea: the lichen runs "from pale green to yellow-green, grey-green" and grows "like leafless mini-shrubs or tassels", "erect or pendent".
8. https://www.gameinformer.com/b/features/archive/2017/11/15/monster-hunter-world-bestiary-day-2-the-shocking-tobi-kadachi.aspx (Fujioka, Capcom): monsters should "flow organically from the areas they live in". Tobi-Kadachi was made to "utilize these trees in its attack style".
9. https://en.wikipedia.org/wiki/Machines_(Horizon): Guerrilla "avoided overloading the machines with blinking lights and colours during combat". Copying real animals directly was "scrapped for looking unnatural".
10. https://en.wikipedia.org/wiki/Pandora_(Avatar): the glow is based on "dinoflagellates, that briefly glow when agitated", and "Some species of plants light up when interacted with."
11. https://en.wikipedia.org/wiki/Bioluminescence: "The glowing esca is dangled or waved about to lure". Oplophoridae shrimp glow as "a way of startling the predator". Fish "control their light with the help of their nervous system."
12. https://80.lv/articles/see-how-to-make-custom-moss-shader-burned-fire-decal-in-unreal-engine-5: moss is projected "on the world position's Z-axis".
13. https://80.lv/articles/blending-moss-using-occlusion-with-substance-3d-painter-s-compare-mask/: moss is blended "based on ambient occlusion". The page names the method but gives no steps.
14. https://docs.godotengine.org/en/stable/tutorials/3d/standard_material_3d.html: emission "is added to the resulting final image and is not affected by other lighting". "The detail mask is a black and white image used to control where the blending takes place". Triplanar can run in "world space or object space".

Gaps:
- No opened page covered WoW or Diablo forest-beast texturing, or a Capcom page on forest colour. The Sunbreak art-director interview returned 404. Those points are not sourced.
- Section 2 of the brief already holds the flashlight-fish "dark lid" source (Anomalopidae).

## B. Design principles taken (marked INFERRED where they are ours)
- P1. It grows out of its forest (8): the hide copies the R01/R02 trunk base, which is bark, moss and beard lichen. It does not copy an animal. It ambushes from between roots and trunks, and the flankers break out of the tree line.
- P2. Blend sources and hide the Earth animal (9): bark from pine and oak plates, flaps from the gecko, moss in grooves from the sloth, tassels from the katydid. No single source is copied.
- P3. Light only when triggered (10, 11, 9): Pandora's rule is that the glow comes from action, like agitated dinoflagellates. Ours: the glow is a nerve-driven signal used only as the pounce tell, so there is no glow at rest. This keeps HOUSE-STYLE's "one tell".
- P4. The rest pose is camouflaged and the attack is legible. The disruptive pattern sits on the body and legs. The brow plate and lens area stay clean and high-contrast, so the leader's head reads the moment it lights (INFERRED, from 1 and the readability rule).
- P5. Not Pandora:
  - No cyan or teal glow and no stripe "racing" patterns.
  - No neck slits, split jaw or extra limbs.
  - The glow is warm amber ("Lantern Wolf") and runs in recessed seams, not painted stripes (INFERRED).

## C. Material zones (one 2K set: albedo, normal, packed mask)
Z1. Brow plate and back plates (bone-bark):
- Matte, weathered bone grown over with bark-like layered ridges and irregular bark-plate edges. No clean chitin.
- Roughness 0.75–0.85.
- Plate edges are darker and chipped. Plate tops carry a thin moss crust (P1, source 12: up-facing only).
- The brow plate stays mostly clean of moss so the lens frame reads (P4).

Z2. Bark skin (hairless body between the plates):
- Deep fissured bark relief in the normal map. The fissures run along the body axis on the flanks and around the limbs on the legs.
- Roughness 0.85–0.9.
- Disruptive dark and mid patches cross the outline at the shoulder–foreleg joint, the haunch–thigh joint and the tail root. Per source 1, the marks must touch the silhouette edge.

Z3. Moss and algae:
- Moss sits in the fissure grooves and plate crevices, the way algae sits in sloth fur grooves (5). Placement mask = AO/cavity (13) multiplied by an up-facing gradient (12, 2).
- Moss is heaviest along the spine, the top of the neck and the tops of the shoulders, and fades to none on the belly.
- Roughness 0.95, plus Godot rim set low (about 0.3) for a soft fuzz.
- The gradient is baked into the texture, not world-projected, because the creature moves.

Z4. Lichen tassels and dermal fringes:
- These are 8–12 alpha-card tassels of pendent Usnea-like lichen (7) on the chin and jaw angle, the backs of the elbows, the rump edge and the tail tip. About 150–250 triangles in all.
- Together with ragged skin flaps sculpted along the jawline and the belly edge, they "scatter shadows" (4) and soften the outline at rest.
- Keep them off the brow and lens.

Z5. Lens assembly (brow, centre):
- The lid is Z1 material and closes flush, so at rest the head is a blank plate.
- The membrane ring around the lens is wet, glossy and dark (roughness 0.12–0.18). This is the weak point and the only glossy surface on the body, so it reads as soft and hittable.
- The lens core is the glow source (zone G1).

Z6. Mouth:
- Gums and inner jaw are dark and wet (roughness 0.35). Teeth are stained, never white (roughness 0.4).
- The two-part jaw hinge seam is a recessed groove that carries glow line G3.

Z7. Eyes: small, deep-set, under the brow overhang. Dark and wet (roughness 0.1) and never emissive, so the lens stays the only light.

Z8. Belly (countershading, source 2):
- One value step lighter and warmer than the back, but still dark.
- No white or cream belly, which reads as a dog or deer (INFERRED).

## D. Dusk woodland palette (our picks, INFERRED; check them against the R01/R02 ground and fog in-engine)
Bark skin:
- Deep #2B2620
- Mid #463D33
- Ridge highlight #6B5F50

Plates:
- Bone-bark #7A7263
- Plate edge and chip shadow #4E4740

Moss:
- Deep groove #2F3B22
- Lit #56682F
- Tip highlight #7C8A3E

Lichen:
- Tassel #9AA58A
- Crust spots on plates #B6B89A, small and sparse

Other surfaces:
- Belly (countershade) #5A4F43
- Lens membrane ring at rest #2A2F2C, gloss
- Gums #3A1E1E
- Teeth #B9AE95
- Eye #1A1410, with a faint iris #5A3E1C that is not emissive

Glow (tell only):
- Lens core #FFE7A3
- Seam lines #F2B33D
- Falloff and edge #C9741E

Reference values for testing:
- Dusk fog #3E4A4F
- Sky #6F7E86
- At rest the hide sits at about 10–30% luminance, darker than the fog, so it reads as a shape inside the trees, not against them.
- Warm amber against blue-green dusk is the strongest contrast available and does not use the Pandora cyan.
- Alternative if Tyler wants it colder: a pale sulphur #E8F07A. Avoid cyan and teal.

## E. Hidden glow markings (only the leader, only on the tell)
All markings sit in recessed grooves (seams between plates, the jaw hinge, bark fissures). At rest a groove reads as a dark crevice filled with moss. Lit, it becomes a line. There are no painted stripes on the surface.
- G1. The lens core opens with the lid and is the brightest point.
- G2. The brow-plate rim seam is a ring that frames the lens and is seen face-on by the player being stared down.
- G3. Jaw-hinge seams: one short line on each side from the jaw corner toward the eye, which frames the mouth on the lunge.
- G4. Spine seam chain: the grooves between the back plates, from the tail root forward over the shoulders to the brow. Over the MOVE2 tell (1.2 s) it lights in sequence from tail to head, so the light "pours" into the lens just as the lid opens. Players who watch from the side see this sweep.
- G5. Shoulder-front seams are two short lines on the front of each shoulder plate. They are visible from the front during the crouch and mark the launch.

Not lit:
- The flanks, legs, belly and flankers stay dark. Flankers carry the same mesh and mask with the emission value fixed at 0, as the tell rule requires.
- The lights cut out at once if the pounce is interrupted. This gives clear feedback (INFERRED, from 11 "startling").
- Optional: a dim 0.2 s afterglow fade on recovery.

## F. Godot 4.7 build notes (untested)
- Pack the mask texture as R = AO, G = roughness, B = emission mask, using a small spatial ShaderMaterial because metallic is unused. The albedo alpha stays free for the tassel cards, or the cards get their own small material.
- Emission colour = #F2B33D × mask × uniform `tell` (0–1). Per-creature control uses an `instance uniform float tell` driven by the AI or AnimationPlayer:
  - MOVE2: ramp 0 → 1 over 1.2 s with the G4 sweep as a mask-gradient threshold. A second mask channel or vertex colour encodes the tail-to-head position.
  - MOVE3: 1.8 s.
  - Peak emission energy about 3–4.
  - Glow is a bonus and must never replace the readable head-drop pose (canon chapter 11).
- Add a small OmniLight3D at the lens, on only during the tell, with no shadows and a range of about 2 m, so the light falls on nearby roots. This makes the tell read in the world. Watch the cost with packs.
- Bark micro-detail: use the Godot Detail layer on UV2, a tiling 512 bark normal masked by the moss and plate mask (14). Do not use triplanar on this skinned mesh: in object space it is computed from vertex positions and is likely to swim during animation (risk, INFERRED).
- UV budget on the single 2K: head, brow and lens get about 25% of the texel space, plates about 30%, bark skin and legs about 35%, mouth and cards about 10%.

## G. Review checks for the lookdev pass
1. At rest at 15 m, against a R01 trunk-base background at dusk, the creature should be hard to find: no bright pixel and no clean outline.
2. During the tell at 15 m, the leader's head and lens should be the brightest thing on screen, and the flankers should be identifiable only by their movement.
3. At game camera height it must not read as a wolf or hyena (silhouette plus head), and nothing on it should be cyan, striped or split-jawed.
4. Close-up at 1 m: the moss sits in the grooves (not as a flat green tint), the plate edges are chipped, and the membrane is the only wet surface.

The canon and decision context comes from `C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\docs\research\2026-10-30-varesh-model.md` (sections 1, 4A, 12) and `C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\studio\DECISION-LOG.md` (the 2026-10-30 "forest predator, Pandora-inspired" entry). No repo files were edited.

=== scary ===
Ranked sculpt and part changes for Varesh (fear shape language, forest-grown, original)

Frame: the cleaned hyena sculpt, with nose +Y, up +Z and the origin at the feet. It is about 1.1 m from nose to rump and about 0.60 m at the shoulder, and the tail is extra. All sizes are in metres. Every number is a proposal, INFERRED from the sources unless marked SOURCED, and untested until it passes the 64 px silhouette check and the review checklist. Nothing in the repo or Blender was touched.

Overall rule behind the ranking: the hyena read is carried mostly by the steep sloping back, the bulky neck and the round ears. Fear and the "forest-grown" look come from three things: tight skin over a visible structure, angular plates that look like bark, and light that appears only as a signal. Each change below either removes a hyena signal or adds one of those three.

**1. Lower the head carriage and re-angle the neck (highest value, cheap)**
- Where and how much: rotate the neck root down 10-15° so the top of the brow plate sits 0.04-0.07 below the withers at rest, about z 0.53-0.56 against withers about 0.60. The head points forward like an arrowhead, not up.
- Why it is scary: it is a stalking posture, and it makes the canon tell (the leader drops its head further) read as an escalation.
- Risk: a low, flat body also reads as submission (wolf page, brief section 2). Change 4 counters this by keeping the withers high and wedge-shaped. Dog risk is low. Triangle cost is zero.
- Source: https://en.wikipedia.org/wiki/Spotted_hyena says that in an assertive attack "the head is held high with the ears cocked". Varesh deliberately does the opposite, which also breaks the hyena read.

**2. Flatten the hyena slope and lengthen the lower hind leg**
- Where and how much: raise the hip 0.04-0.06 so the back drops only about 0.05 from withers to hip, instead of the hyena's steep fall. Get the height by lengthening the hind metatarsus (hock to toe) by 0.03-0.04, not the thigh.
- Why it is scary: it removes the strongest hyena silhouette signal (Tyler: "hyenas arnt woodland creatures") and gives a coiled, ready-to-spring hind leg.
- Risk: levelling too far reads as a dog or wolf. Keep the front-heavy mass and some slope. Triangle cost is zero.
- Source: https://en.wikipedia.org/wiki/Spotted_hyena: "relatively underdeveloped hindquarters". This is the trait to soften.

**3. Long, sinewy lower limbs, with bulk kept at the girdles**
- Where and how much: lengthen the forearm and cannon (metacarpus and metatarsus) by 10-15%, and thin the lower-leg girth by about 15%. Keep the shoulder and thigh muscle masses as they are.
- Why it is scary: long, thin, tendon-taut legs under heavy shoulders read as fast and unnatural, the spidery menace.
- Risk: pushed too far it reads as a deer or maned wolf, which is spindly and slightly comic. Cap it at 15%. Triangle cost is zero.
- Sources:
  - https://en.wikipedia.org/wiki/Maned_wolf: "long legs allow the animal to see above grasses and other vegetation". This is the functional reason long legs suit undergrowth.
  - https://en.wikipedia.org/wiki/Digitigrade: "Digitigrades generally move more quickly than other animals."

**4. A wedge at the withers, with an exposed bone or plate point at the shoulder**
- Where and how much: sharpen the top of the scapula into a ridge. Add a separate shoulder plate over the scapula spine, about 0.10 × 0.06, standing 0.01-0.015 proud. It works as matte bark-bone armour with a seam where it meets the flesh.
- Why it is scary: angular hard planes read as weapons and armour. Canon asks for "organic armor/flesh separation".
- Risk: it gets busy if plates spread everywhere. Keep plates to the brow, cheeks, shoulders and back ridge only. Cost is about 150-250 triangles per side.
- Source: https://blogs.ulster.ac.uk/scottmoore/?p=2002: "sharp, triangular shape language has been used and repeated throughout to unify the design, evoke a sense of fear".

**5. Gaunt read through the ribs, hips and loin (mostly in the bake)**
- Where and how much: tuck the belly line up 0.03-0.04 behind the ribcage. Sculpt the last 4-5 ribs and the hip points (tuber coxae and ischium) to 0.005-0.01 relief, and carry them into the normal map, not the low-poly mesh.
- Why it is scary: a hungry, lean predator, with tight skin over structure.
- Risk: it can read as sick or emaciated rather than strong. Keep the shoulders and thighs full and limit ribs to the rear barrel. Cost is about 0 triangles, since it lives in the normal map.
- Source: https://blogs.ulster.ac.uk/scottmoore/?p=2002: the skin was "wrapped... tightly around the body to emphasise the underlying exaggerated structure".

**6. Dorsal bark-plate ridge, which the leader raises on the tell**
- Where and how much: 5-7 overlapping plates from the withers to mid-back. They are 0.05-0.06 tall at the withers and taper to 0.01 by the loin, with the tip of each plate overlapping the next. They are separate solids, unlit, in bark texture. The leader's tell rotates them up 15-25° with one or two bones.
- Why it is scary: it enlarges the profile at the moment of threat, and it looks like it grew from the forest (bark shingles, not spikes).
- Risk: it borders on the rejected Spine-Lamp direction and canon's "avoid generic glowing spikes everywhere". So never light the plates, keep them blunt and overlapping, and keep the count at 7 or fewer. Cost is about 400-600 triangles.
- Sources:
  - https://en.wikipedia.org/wiki/Piloerection: "the erect hairs make the animal appear larger, in order to intimidate enemies".
  - https://en.wikipedia.org/wiki/Maned_wolf: the mane is used "to enlarge the wolf's profile when threatened".
  - https://en.wikipedia.org/wiki/Spotted_hyena: "lengthened into a forward facing crest". This is the base's own crest, turned into plates.

**7. Digitigrade feet with long, exposed, hooked claws and a carpal spur**
- Where and how much:
  - Lengthen the toes by 0.01.
  - Give the front claws 0.025-0.03 of exposed dark keratin, hooked and never retracted. The hind claws are 0.02.
  - Add one bony spur, 0.03 long, on the back of each forearm at the wrist (carpal pad area), angled back.
- Why it is scary: visible weapons are the clearest predator cue, and the spur breaks the dog-paw read.
- Risk: short blunt claws read as a dog; claws that are too long read as a cat. The spur is an original part, not taken from Pandora. Cost is about 300-400 triangles.
- Source: https://en.wikipedia.org/wiki/Digitigrade: "Digitigrade animals walk on their distal and intermediate phalanges".

**8. Root-like sensory feelers on the cheeks and wrists (the forest tie)**
- Where and how much:
  - Each cheek: 3-4 stiff tapered feelers rooted below and behind the eye, 0.08-0.12 long, swept back along the jaw, coloured like dark lichen or root.
  - Each foreleg: 2 short feelers, 0.03-0.04, just above the paw.
  - On the leader's tell, the cheek feelers swing forward. That is a second shape cue that costs no glow.
- Why it is scary: the animal senses you in the dark undergrowth, and the feelers read as roots grown into the face.
- Risks:
  - **Pandora copy:** the thanator's head quills are the nearest Pandora feature. That is my recollection only; no opened page covers it. Keep the feelers thin, few and rooted on the cheek, never a crown.
  - **Too busy:** at 10k triangles they must be 2-3 alpha cards per side.
  - **Cute:** long soft whiskers read as a cat. Keep them stiff and short.
  - Cost is about 50-100 triangles.
- Source: https://en.wikipedia.org/wiki/Whiskers: "Whiskers bend forward as the cat pounces". The page also notes "vibrissae on the underside of the leg just above the paws".

**9. Deep two-part jaw, with the mouth line run far back and a hard tooth band (already in spec, now pushed further)**
- Where and how much: follow section 12, with the hinge at y 0.424 and an 80° gape. Add a dark band of gum, or exposed jawbone, 0.008-0.012 tall along the upper lip edge, so the teeth show slightly even when the mouth is closed.
- Why it is scary: the huge gape is the attack read, and visible teeth at rest.
- On asymmetric gape: I recommend no asymmetric geometry. It breaks functional plausibility, makes the rig harder and reads as injury rather than strength. If wanted, give only the leader a torn lip or one longer fang as a texture or small mesh variant. That also helps "isolate the alpha".
- Risk: if the gape opens toward 120°, it moves toward the viperwolf's jaw. Keep the two-part jaw with no split. Cost is about 200 triangles for the teeth.
- Source: https://en.wikipedia.org/wiki/Thylacine: "could open its jaws to an unusual extent: up to 80 degrees".

**10. Exposed cheek bone plates, matching the brow plate**
- Where and how much: one plate per side over the cheek arch (zygoma), 0.06 × 0.03, standing 0.005 proud, with 2 mm bevels. It continues the brow plate's flat planes back toward the jaw hinge.
- Why it is scary: a skull-like head with bone breaking through the skin. It keeps the cheeks as the widest point (spec) without round flesh.
- Risk: a round cheek bulge reads as cute. Plates prevent that. Cost is about 100 triangles.
- Source: https://blogs.ulster.ac.uk/scottmoore/?p=2002: "subtly exaggerate the body anatomy to make the creature feel more primal and insidious".

**11. Hide that blends into the forest, with glow only along the plate seams, lit only on the tell (texture, not sculpt)**
- Where:
  - Matte bark-umber plates with moss and lichen filling the recesses and seams.
  - Slate-grey tight skin between the plates, with broken-up blotches rather than flat colour.
  - Thin light lines are allowed only along the seams of the brow, shoulder and back plates. They stay dark at rest and run toward the lens on the leader's pounce.
- Why it is scary: you cannot see it until it signals. The light is a warning and a startle signal, not decoration.
- Risks:
  - **Pandora copy:** the fan-wiki descriptions of the viperwolf give it hairless, dark, burnished skin. That is a secondary source, read through search, not an opened page. So keep Varesh matte with bark texture, never glossy black.
  - **Busy or tacky:** glow on more than the seams.
  - Cost is about 0 triangles, using the shared 2K texture and an emission mask.
- Sources:
  - https://en.wikipedia.org/wiki/Bioluminescence: Oplophoridae shrimp "use their bioluminescence as a way of startling the predator". The page also mentions an "esca... to lure small animals to within striking distance".
  - https://gizmodo.com/the-genesis-of-avatar-and-avoiding-the-plastic-toy-fr-5464692: Bartoli found "there is a subtle break up in the live frog that makes all the difference". Stromberg warned that glow "can look really bad, really fast".
  - https://gizmodo.com/5-designers-reveal-secrets-of-james-camerons-avatar-5420143: "we didn't invent these colors. They exist on animals today."

**12. Plates on the stiff tail (lowest priority)**
- Where and how much: on the existing blunt tail, 3-4 bark shingles on the upper surface, 0.02 high, and a slightly flattened underside so it reads as a rudder.
- Why it is scary: it continues the dorsal line and adds weight to the rear silhouette.
- Risk: it adds to the busy count. Drop it if the 64 px silhouette clutters. Cost is about 150 triangles.
- Source: https://en.wikipedia.org/wiki/Thylacine: "The animal had a stiff tail".

**Triangle budget:** the parts above add roughly 1.5-2.2k triangles. That leaves about 7.8-8.5k for the body, head, jaw and brow-lens assembly inside the 10k target. Untested.

**Pandora principles used, and which features stay off-limits**
- Principles used:
  - **Plausible function first.** Neville Page: "I always ask the 'how' and the 'why'" (https://artcenter.edu/connect/dot-magazine/articles/concept-designer-neville-page-on-critiques-directors-and-gaboon-vipers.html).
  - **Avoid a fake look.** Pandora's designers were "trying to create strange creatures without having them look too fake" (https://gizmodo.com/they-built-pandora-the-ultimate-guide-to-avatars-desig-5564580).
  - **Light as signal.** Glow works because of "how deep-sea fish communicate", per the Genesis article.
- Off-limits:
  - six legs: "it has 6 legs" (https://ziggyknowsdisney.com/pandora-viper-wolf-navi-river-journey/)
  - a split jaw
  - neck breathing slits
  - a glossy black hairless skin
  - a crown of head quills

**Pages that could not be opened:**
- Viperwolf fan wikis (HTTP 402)
- the Creative Bloq 15 creature tips (text truncated)
- the CG Master Academy shape blog (404)
- the Wikipedia "Fauna of Avatar" page (404)

The viperwolf skin claim therefore rests on search results only.

**Repo files read:**
- C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\docs\research\2026-10-30-varesh-model.md (sections 1-4, 12)
- C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\studio\DECISION-LOG.md (2026-10-30 Pandora entry)