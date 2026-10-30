# Ford v5 ? 2026-10-30

## What was made
Live game only: `scripts/world/standin_actor.gd`, `story_npc.gd`, `camp_ford_art.gd`, `opening_ford.gd`; copied owned Poly Haven bench and KayKit sack into `assets/adapted/ford_props/`. Eight story people use the approved mannequin, one UAL Idle AnimationPlayer each, individual muted tints and face the player when used. Three Ford stalls each have three containers, four produce instances per container, a crate, a sack and shadowless fill light. Existing wagon, post and fence materials were darkened. The public bench uses the scanned bench at the same marker. Interactions and the inn box remain in place. No camp art was edited.

## Wins
MQ01 and MQ02 flow and core passed on the final art. Close-ups show the body and more readable produce; the scanned bench is recognizable. The before/after pictures are actual captures, same viewpoints. Tour fixture now suppresses the hover ring, which it had accidentally allowed to reappear. The reviewed gather-card and dialogue HUD images show no world text on the panels.

## Flaws
- Family mannequins are dark in the home interior, all share the same muscular, uncostumed body, and are stand-ins, not finished character art.
- The staged inn shot has the player in front of Dena. A real family conversation (`ford-v5/real_dialogue.png`) also shows a dark speaker partly blocked by the player; huge stand-in labels and objective markers crowd the view. The tour dialogue is only a journal line. Dialogue framing does not pass visual review.
- Stall counters and awnings remain simple and stylized; sacks are small stylized KayKit pieces, and produce contact and visibility at every angle, under every awning, have not been fully established. Fill lights have no physical fixture and night lighting was not assessed.
- The wagon is very dark in shadow. Ground contact, path clearance, door approaches and every piece in motion have not been checked by a human walk. The inn remains a box by instruction, for the next task.
- Existing Godot warnings remain; no 4060 GPU frame-time benchmark was taken. Automated staged movement is not continuous human play. No visual golden promoted.

## Pictures
`docs/specs/rebuild/ford/ford_v5.jpg` is 1600 x 2250, 1,142,329 bytes; left before and right after, rows arrival, street, one stall, Ketta, family. No labels. Full 1600 x 900 originals and pre-edit code backups are in `C:/LocalStudio/Backups/codex-2026-10-30/ford-v5/`. The capture stages a camera, hides HUD, labels and hover ring; it is not a player walk. The family image is dark and the street views cannot prove every support contact.

## Lessons
Review NPC lighting indoors as well as in sun; a darker tint can erase the silhouette. A staged journal dialogue cannot establish NPC camera framing. Place and inspect each food item against the actual bowl rather than infer its contact from a single angle. Never promote a tour golden from the automated flag count alone.

## Numbers
Three stalls; nine containers; 36 produce instances; three crates and three sacks at stalls; three shadowless fill lights. Mannequin idle uses one AnimationPlayer per person by construction; performance and triangles not measured. New sources: Poly Haven painted_wooden_bench and KayKit Medieval Hexagon Pack sack, CC0; recorded in `studio/ASSET-LICENCES.md`.

## Honest rating
Progress, about 75% of the requested outcome versus v4's estimated 60%; this is a subjective estimate, not art approval. NPCs and stalls are substantially more recognizable; interior readability, speaker framing and physical contact still need proof.

## Next
1. Review real family and Dena conversations, lighting and idle motion in play; correct framing and dark silhouettes.
2. Walk all three stalls at five metres and close range, check produce contact, sacks, doorway clearance, wagon and night lighting.
3. Measure GPU frame time at Ford with the people, produce and lights; resolve existing warnings and revisit golden only after review.

## STATUS
Live for Claude review; incomplete visual acceptance. Inn is the next task. No git was used.

## Final checks
- Final core `20261030-055636`: 18/18, including smoke, MQ01, MQ02, HUD smoke and capture_tour. Tour automated flags 0; full-size home, inn, gather-card and dialogue reviewed, plus the contact sheet. No golden approved. Tour HUD fixture disables hover processing during capture, so it does not test live hover overlap.
- Final run `20261030-055836`: 3/3 including import, staged playthrough and `ford_v5_people`. The focused test checks one AnimationPlayer, playing looping UAL Idle for every family and town NPC, time advancement, and tested parent facing the player on use. It does not establish attractive motion or loop seams by visual inspection. The real dialogue screenshot reveals poor framing and label/marker crowding; no world-label overlap on the dialogue panel was apparent in that frame.
