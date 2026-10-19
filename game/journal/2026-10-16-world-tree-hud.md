# Creative work journal — World Tree grounding, islands and HUD (October 16, 2026)

## Gameplay and pass 17: climbing, player platforms and abundant spiral vines

### What I made

Added player climbing on tagged tree wood, connecting vines and island rock. Hold Z to grip, W/S to move vertically, A/D to traverse, Space to push off, release Z to let go. Clear ledges can be mantled. Weapons stow for the reused climbing animation; combat and abilities are gated while climbing or building.

U opens basic wooden platform placement, Enter places, Page Up rotates and Delete removes an aimed nearby platform. Placement follows a branch's slope and checks reach, support, overlap and protected volumes. Platforms attach to stable wood/island anchors and persist through version 5 saves. This is one starter platform, without a resource recipe or broader building set. Actual city protection will use its final footprint; no footprint or new city was invented while Tyler is story planning.

Tyler requested more bountiful regular and anima vines, interwoven throughout, with long spirals hanging below islands. Pass 17 adds 237 rooted spiral bundles: 474 natural strands and 237 slender anima companions. Their lengths, curl directions and widths vary. Nearby tree connections are more numerous and contain intertwined anima filaments. Moss and small face leaves remain attached to rock; these hanging shapes are vines, not dangling moss masses. The three waterfall positions, collision-centre metadata and existing flora-instance JSON match pass 16 byte for byte.

### Wins

The real player ascends actual live-tree wood using the mapped controls. A platform placed on a real sloping branch is captured by normal saving to an isolated slot, then reconstructed with walking collision. The placement tools open/close through the mapped input and their preview/instructions render in the live world. Final pass 17 GPU integration succeeds, including scene cleanup. Reviewed the full composition and a view beneath the eastern headwater island: the longer curls are visible, and the rock retains face-attached moss rather than hanging moss masses. This view also exposes distant terrain/sky-edge limitations; it is not a finished-map beauty shot.

### Flaws

The climbing pose reuses a ledge animation and needs sustained in-motion review. Representative climbing and placement tests do not establish access to all 31 islands. Only the three major waterfall heads are mapped; the remaining map-wide river/source network is unfinished. The tree silhouette, branch unions and abrupt moss patches on some wood remain art work. The new vines add geometry; this is not a full-map performance sign-off. City layout and its exact no-build footprint remain on hold for story planning. Editor imports exit successfully but sometimes report a safe-save error at shutdown; runtime verification remains necessary. Engine shutdown RID warnings persist.

### Lessons

Align platforms to the support normal before testing overlap, otherwise a level platform can cut into a sloping branch. SceneTree physics_frame fires before node physics callbacks; inspect input release after a completed tick, with a bounded wait. Use a separate random stream for added art so island placement, waterfalls and existing flora do not shift. Check triangle counts before installing richer geometry: the first spiral draft was unnecessarily heavy.

### Numbers and evidence

- Gameplay fixture checks: 15 passed (`tree-gameplay-test.log`), including mantle, support, protected-edge rejection, old-save migration and anchor-relative reconstruction.
- Live player GPU checks: 14 passed (`tree-gameplay-live-gpu.log`), including ascent, release, branch placement, normal isolated saving and mapped building-tool input.
- Final pass 17 world GPU integration: PASS (`pass17-world-gpu.log`), including island/branch collision, receiving-head alignment, chamber entry and no runtime/shader/scene-cleanup errors. Reviewed `tree-island-vine-spirals.png` and `tree-live-overview.png`. Existing engine shutdown warnings remain.
- Pass 17: main tree 527,476 triangles; installed island base 763,401 triangles, versus 550,217 in pass 16. The initial draft was 945,417; fewer segments and three intertwined strands retained abundance with less geometry.
- Source and Blender project: `C:/LocalStudio/Assets/original/props/world_tree_v4/pass17/`.
- Recovery: `_checkpoints_v43/before-tree-gameplay-20261016/` and `_checkpoints_v43/before-vines-pass17-20261016/`.
- No real player saves were used; tests isolate APPDATA, save paths and mirror output.

### Honest rating

Climbing and platform persistence now have a working first implementation with representative engine evidence. The wider traversal, construction and water brief remains incomplete. The latest vine art is installed and reviewed in Godot; near-player detail, motion and whole-map performance still need broader review before calling the composition settled.

### Next three

1. Review the richer vines at player scale and in motion; keep clear landing areas and judge performance during traversal.
2. Audit practical routes between tree branches and islands, including remote headwater islands; polish climbing motion where it looks awkward.
3. Connect the remaining island-fed water network to existing map rivers and source points. Keep city work on hold until Tyler's story direction is ready.

## Latest update: pass 16, combat transitions and crest removal

### What I made

Tree veins now use closely spaced surface hits, thinner radii and smooth curves. Root/limb veins are thinner; hanging light tendrils are fewer, shorter and tapered. Emission is lower so wood and foliage remain visible. Catalogue Forest Floor (Poly Haven record `30246608de87`, CC0 1.0) blends into the actual terrain around the roots; provenance is in `MAP_MATERIALS.md`.

All 31 islands now use their visible rock/moss mesh for collision, replacing sphere proxies. Waterfalls have transparent flowing streaks and foam. Their three mapped receiving heads retain their world elevation.

Warrior Orange action startup preserves the outgoing skeleton pose instead of forcing frame zero immediately. Guard eases to its exact held frame. Flame strips have curved rows and uneven heights, effects ease in/out, and rapid flicker is reduced.

The title bundles Kenney Future Narrow from the local catalogue, with its CC0 pack licence. Echo still builds/scans the lettering and returns beside the menu. Tyler rejected the ornate Anima crest: it is removed from the active title UI. The intro tracks real elapsed time, and reduced motion bypasses it. Build label is October 16.

Fixed HUD teardown casting freed old-UI references. The final world test now checks errors after scene cleanup as well as during play.

### Wins

The root view shows wood meeting the graded terrain without bright disconnected root-light strips. Headwater views show the fall reaching its receiving water. The title capture has Echo and the sci-fi wordmark with the crest gone. Reviewed relaxed idle, Emberstep and Cinder Cyclone captures; the fire has irregular tongues and curved edges.

### Flaws

This completes the current polish pass, not the entire World Tree gameplay brief. Climbing controls, reachable branch/island routes, persistent branch construction and the elven city no-build boundary remain. Only three major waterfall heads are mapped; the data still contains 197 creek/source points, so claiming the whole map is island-fed would be false. The canopy silhouette and some branch unions need more modelling. Fire remains strongly stylised and needs Tyler's in-motion desktop review.

### Lessons

An immediate animation seek can defeat blended pose continuity. Animation tests should wait for completion with a timeout instead of treating a rendered-frame count as a duration. Check HUD cleanup after freeing the world: the old test printed PASS before a teardown error occurred.

### Numbers and evidence

- Warrior Orange kit: 25 checks, 0 failures (`pass16-warrior-kit.log`).
- Idle/action-start/guard GPU check: PASS (`pass16-test_oct15_idle.log`).
- Title, crest absence, Echo and reduced-motion GPU check: PASS (`pass16-title-final.log`).
- World, island rays, two falling character capsules, entrance walking and shaders: PASS (`pass16-world-gpu.log`).
- Final scene-cleanup check: PASS (`pass16-final-cleanup.log`).
- All evidence is in the existing scratch folder. Real player saves were not used. Code checkpoint: `C:/LocalStudio/GameEngine/_checkpoints_v43/before-final-polish-20261016/`; pass 16 sources are in the asset archive.

### Honest rating

About 85% for this round's specific polish requests, pending Tyler's motion/visual review. Tree gameplay remains incomplete. This is a tested desktop checkpoint, not a finished-game claim.

### Next three

1. Build and test a player climbing route from the roots to representative lower/upper branches and islands.
2. Implement persistent branch building and enforce the final elven-city no-build boundary.
3. Connect the wider river/source network to island-fed headwaters and test receiving channels downstream.

## Later update: pass 15, no raised clearing and face-attached foliage

This update supersedes the earlier pass 14 placement notes below. Tyler repeated the direction: the tree belongs in the map ground without a hill built for it, and moss/foliage should lie close to rock faces while looking alive.

**Made:** lowered the old v3 clearing to a datum of 293.24, taken from the median of 32 surrounding-ground samples at radius 850 metres. Kept the chamber walkable and blended the outer clearing from radius 350 to 900 metres. Only lowering was allowed, so the edit did not raise low ground or riverbeds. Seven nearby props now snap to the edited ground. Low outer roots, their glow and glass fit that ground at runtime before structural collision is generated.

**Foliage:** pass 15 removes the remaining island underside foliage curtains and free-hanging roots from the island builder. Side leaves use actual rock normals to lie along the face, with small folds and the existing leaf-tip sway. Moss is supplied by the rock/moss surface material. The active island GLB is 29,212,204 bytes, down from pass 14's 32,480,892.

**Water correction:** lowering the parent tree previously also moved its island children. The old endpoint assertion reconstructed a desired height and missed this. The islands now preserve the export's world elevation independently of the trunk. The test uses the actual Islands transform and verifies all three mapped headwaters. The first corrected test exposed a deferred-placement timing issue; anchoring after the layout assigns the prop transform fixed it.

**Wins and evidence:** terrain comparison passes across seven changed region files: zero raised pixels, zero edits outside the 900-metre footprint, and no colour/control-map changes. Live character entrance traversal, island landing probes, headwater alignment and the GPU runtime/shader check pass. Evidence: `grounded-terrain-test.log`, `pass15-grounded-roots-gpu.log`, `tree-ground-profile.png` and `tree-live-islandface.png` in the existing scratch evidence folder.

**Flaws:** the terrain still needs material/vegetation blending, and the tree has bright cable-like growth above the grounded roots. Face foliage is now attached but patchy and sparse in some views. Performance varies by view; this is not a broad performance sign-off. The roots' runtime fitting preserves the existing vertex normals, so extreme close-up shading deserves further review. Climbing controls, construction and map-wide water continuity are still unfinished.

**Lesson:** grounding a parent prop must preserve independently mapped water endpoints. A test must inspect the transformed scene, not recompute the intended answer from layout values.

**Honest rating:** this specific ground/foliage correction is about 80%; the raised pad and hanging masses are addressed, while detailed natural blending is not final. No increase claimed for unfinished climbing/building systems.

**Next three:** finish ground material/vegetation transitions; replace the remaining bright cable-like tree growth with organic attached forms; validate island edge walking and climbing routes.

**Recovery:** original terrain regions and layout are in `C:/LocalStudio/GameEngine/_checkpoints_v43/before-grounded-terrain-20261016/`. The reproducible candidate generator is `tools/orc/ground_tree_clearing.gd`; it writes outside the live project. Pass 14 assets remain in the source asset archive.

## What I made

The active v4.3 build now places the World Tree at terrain elevation 316.6 instead of 322.72. The old height came from the v3 plaza/entrance arrangement. I changed the v4 entrance support into a shallow, invisible collision transition so the map terrain remains the visible ground. A live character crosses into the chamber and stays grounded.

The island art reached pass 14. Most islands had already been lowered and tightened; waterfall islands 28–30 are aligned above the mapped west tarn, central tarn and east snowmelt. Pass 14 widened their falling water, removed bulky hanging moss blobs and shortened some face vines. The rock/moss material now blends directly across island faces. The game now uses 31-island landing collision proxy data and holds the islands still so their landing surfaces and waterfall outlets stay aligned.

The game now presents only the newest ornate Layout A HUD. I removed the player-facing F7 layout cycle and old layout controls, migrated saved choices to A and verified the HUD in the live hub. The title scene already has Echo and the Anima emblem; further visual polish remains on the task list.

## Wins

- Ground profile confirmed the exact tree mismatch: terrain 316.6, model 322.72. The tree now meets the ground in engine screenshots.
- Live-world automated walking checks pass through the tree entrance and chamber. GPU test also reports no runtime or shader errors during the check.
- The broad hanging moss masses are gone from the newest island export, and the dark entrance support rectangle is no longer visible.
- The HUD test confirms only Layout A is exposed in the game.
- Landing probes hit the main island and all three headwater islands. The full hub GPU integration test still passes.
- Full trunk and branch structural collision now loads in the hub; headless and GPU integration tests pass.

## Flaws and honest limits

- The old v3 tree plaza is still a broad, flat terrain area. The prop is grounded, but the wider terrain has not yet been naturally graded into the roots.
- The island screenshot still has bright, cable-like vines and sparse rooted foliage in some areas. The waterfall and island composition needs another player-height art review.
- The three falls meet known high terrain water heads, but downstream rivers and lakes are not yet connected into a proven island-fed water system.
- The island collision is a conservative sphere proxy, so detailed edge walking needs review. Traversal routes are missing. The upper branches now collide, but player climbing controls, building persistence and the elven city's no-build boundary remain unfinished.
- Warrior Orange's standing idle passed the earlier correction, but combat animation/flame refinement needs player motion review. Title Echo/emblem polish is not final.

## Lessons

- Measure actual terrain in the live scene before placing a very large prop. The old v3 entrance height was inappropriate for the v4 tree.
- A collision support can remain invisible when the terrain already supplies the correct visible surface.
- Judge moss and foliage on island faces from a close Godot capture, not only by the Blender export. Reducing blobs helped, but exposed neon cables remain.
- The newly copied Claude design documents are accessible at `C:/LocalStudio/Docs/claude-ai-docs/`. Their locked lore identifies Salarn as the god who planted the tree roughly 1,000 years ago and the tree as the anima source; that supports Tyler's visual direction. The draft-lock still needs full reading before writing dialogue or quests.

## Numbers and evidence

- Tree elevation: 322.72 → 316.6 (6.12 metres lower).
- 31 islands; 3 waterfalls mapped to receiving high water heads.
- Pass 14 island base GLB: 32,480,892 bytes, down from pass 12's 33,700,268 bytes.
- Integration test: `C:/LocalStudio/GameEngine/_terrain_work/codex-tree-check/pass14-gpu.log`, PASS with zero failures; root, entrance and island-face screenshots alongside it.
- Backups: `C:/LocalStudio/GameEngine/_checkpoints_v43/before-pass14-20261016/` and `layout_v2_world.json.pre_ground_tree.bak`.

## Honest rating

Tree grounding and chamber access: 85% for this pass. Island art and playability: about 70%; the visual direction is clearer, but traversal, water continuity and art blending are not complete. Map-wide World Tree gameplay: below 60% until climbing, construction and water routes work.

## Next three

1. Refine island landing edges and create reachable player routes between them, then validate a real player landing and fall recovery.
2. Continue terrain grading, rooted island-face foliage and organic anima/vine shapes from live Godot views, using the Studio Library catalogue.
3. Add player climbing and buildable branch support with protected city placement rules; then finish downstream water links and combat/title visual polish for the desktop test.
