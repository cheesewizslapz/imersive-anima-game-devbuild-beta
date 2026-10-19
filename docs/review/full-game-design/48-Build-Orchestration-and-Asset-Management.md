# Build orchestration and asset management

This is the operating plan for finishing the approved creatures and then building the first playable adventure. The existing builder and current asset owners keep their work. Tyler approves the look and play experience; this review chat coordinates the queue and independently reviews deliveries; one build lead integrates them. Additional makers are assigned only when their work is ready and independently owned. This document does not launch workers or authorize the adventure while it remains on hold.

## Immediate assignments and scope

The October 18 production order is dragon and demon first. Their existing maker in Review Immersive Anima progress owns completion. This review chat takes the asset-manager and independent-review responsibilities for this small batch: track files, dependencies, evidence and corrections. There is no need to wait for a separate manager agent. Tyler gives final visual acceptance. The approved game design remains unchanged.

The adventure stays on hold until Tyler releases it. Creature production, corrective work and isolated creature testing continue within their authorized scope. A hold on the adventure does not pause the creature jobs. The creature-only follow-up is active every fifteen minutes; a scheduled check is not a guarantee of uninterrupted execution.

## Practical delivery order

| Stage | Owner and concrete work | Completion required before advancing |
| --- | --- | --- |
| Finish the two creatures | Existing maker preserves current sources, fixes deformation and reference mismatches, finishes materials, required animation and effects, and exports each creature | Editable sources, export, matching previews and observed Godot motion checks; independent review and Tyler's visual acceptance |
| Prove the game foundation after the hold is released | Build lead uses a separate test profile and rollback point; connects one real quest fact, reward and Warrior action to existing HUD and saving | Restart preserves progress and reward without duplication; supported actions and click/Tab targeting genuinely work |
| Build the whole opening in rough form | Build lead fits the approved route and safe graves, wires every home-to-inn beat, and uses clearly identified temporary assets where remaining opening assets are unavailable | A continuous home-to-inn playthrough reaches the saved town morning; reload, failure and recovery paths work |
| Finish the opening presentation | Assigned makers deliver only missing opening assets; build lead integrates accepted deliveries, approved forest coverage, creature clash, dialogue, sound and effects | Actual gameplay matches approved references, World Tree remains concealed, warnings are readable and representative performance is measured |
| Deliver the first playable candidate | Build lead exports an identified executable; this chat independently checks evidence and defects | The applicable original 24 and additional 18 closure cases have explicit results, supported class/origin/mode is stated, and blocking defects are closed |
| Player test and revise | Tyler plays; this chat consolidates feedback; build lead fixes the ordered list | Tyler accepts the opening experience before broader campaign expansion |

The rough opening stage implements the already approved story; it does not reopen story design. A complete working route is the first integration target before broad environment polish. Neither a model render nor an import report completes that target. First-playable acceptance is separate from full campaign beta acceptance.

## Daily queue and parallel work

Keep only the two existing creature jobs active now. After adventure authorization, begin with one integration lane and at most two independent asset jobs. Reduce concurrency if memory, GPU or integration capacity becomes the bottleneck. Render and generation jobs sharing the same GPU are scheduled around each other rather than launched indiscriminately. No new workers are launched by this plan.

Each job has one owner, a reference, a bounded deliverable, reserved source and export folders, dependencies, an acceptance check and a next action. Existing production_asset_register.csv and production_build_jobs.csv remain the registers; do not start a competing task list. Use separate staging folders or worktrees for independent makers. The build lead alone promotes deliveries into shared scenes, catalogs and saves. This review chat keeps correction requests attached to the same job and version.

For each delivery, the maker names the actual source/export paths and version, supplies a matching preview and test result, and lists unresolved defects. Review that snapshot while the maker continues an unrelated ready task. Fix only the affected delivery. Never overwrite approved geometry, reset unrelated acceptance results or send the maker back through an entire pipeline for a local correction.

## Continuation and escalation

A maker finishes the current task and takes the next ready task within the approved scope without waiting for a routine status reply. If a task cannot continue, record the precise blocker, preserved files and next action; continue any independent authorized work. The reviewer follows up on idle unfinished work, but does not duplicate a running task or bypass a pending approval. If an owner cannot continue, preserve its work and explicitly transfer ownership before another maker writes those files.

Request Tyler's input for a meaningful visual choice, a real design conflict, destructive action or approval the tools require. Routine repairs and implementation within the approved brief do not need another design interview. Report milestones as delivered work, observed checks, remaining defects and the next concrete result. Do not promise a completion time until a working pipeline and remaining task sizes have been measured.

## Roles and ownership

| Role | Owns | Does not do |
| --- | --- | --- |
| Tyler | Vision, meaningful visual approval, player acceptance | Chase every routine file or answer repeated settled questions |
| Design/build reviewer | Canon, brief consistency, completed-build review, prioritized issue ledger | Rewrite active makers' files or run a competing campaign implementation |
| Build lead | Shared game scenes/catalogs, save migration, integration, builds and rollback | Accept undocumented assets merely because they import |
| Asset manager | Register, exact briefs, source references, path/ID reservations, dependencies and delivery status | Create duplicate commissions for work already owned |
| Makers | Their assigned source/export/preview/check package | Edit shared integration files or another maker's active workspace |
| Independent QA | Reproducible checks and evidence against an identified build | Silently change design or mark untested cases passed |

One person or chat may fill several roles for small batches, but an asset's maker cannot be its only final reviewer. No permanent manager is currently running. Dispatch and later coordination use the approved chat workflow only when Tyler starts it.

## Work sequence

1. Freeze a reviewable design/package revision with its hash, accepted references and exceptions. Record current owners, including existing dragon/model work, before commissioning anything.
2. Build lead records a rollback point and implementation interfaces. Asset manager reserves stable requirement IDs, a job ID, output paths and the exact brief revision. Dependencies must be met before claiming work.
3. Prove one creature, one environment corner and one effect in the real game. Add a character/rig and audio pilot where their pipeline differs. Use those results to set measured budgets; do not mass-produce against an untested style or rig.
4. Makers work in isolated staging folders or managed worktrees. The shared game and main catalogs have one integration writer. Different makers may work concurrently only on independent owned paths.
5. Deliver editable source, engine export, textures/materials/animations/audio, file hashes, preview, technical check report and known deviations. A screenshot alone is not an asset delivery.
6. Technical review checks naming, dependencies, metre scale, transforms, materials, texture size/color space, rig/clip names, collision/hit regions, LOD, loop behavior and reimport. Visual review compares the actual approved reference and checks motion and gameplay camera distance.
7. Integrator imports accepted deliveries into a test build using wrappers/inherited scenes and retained import settings. Keep authored scene logic separate from replaceable generated source files. Attach the build revision to runtime checks before promoting the asset to runtime-verified.
8. Review a complete playable section together, then Tyler plays. Turn feedback into one ordered issue list and update the same design IDs. Expand in bounded batches serving the next playable chapter.

## Prevent interference while work is underway

Review frozen snapshots or delivered milestones. Minor polish notes wait in the job's review queue; they do not trigger repeated mid-task restarts. Interrupt only for a genuine blocking dependency, shared-file collision, corrupt output, major canon violation or failed agreed reference. Explain the problem and send one revision to the owner instead of editing behind them. If a worker disappears, preserve its files and transfer ownership explicitly; do not silently start two writers on the same task.

Design changes get a revision, an impact list and an effective milestone. The manager marks affected undelivered jobs, while unrelated work continues. Failed checks return the smallest affected delivery for correction. A rejected batch does not reset the whole campaign.

## Asset register and delivery states

[The asset register](data/production_asset_register.csv) starts every existing requirement as backlog with no invented source, owner or acceptance. Multiple material/gear variants may reference one verified mesh family. The manager records requirement and job IDs, source/export paths, reference revision, dependencies, hashes, technical and visual reviewers, defects, runtime evidence and accepted build.

The normal path is backlog → ready → claimed → working → delivered → technical review → visual review → accepted → integrated → runtime verified → released. Revision-requested, blocked and superseded are explicit alternate states. Each state change names its owner, reason and evidence. Delivery is not integration; integration is not gameplay approval.

[Twelve prepared jobs](data/production_build_jobs.csv) and their [individual briefs](production/briefs/BUILD_CONTRACT.json) cover interface freeze, opening environment/cast/mob/dragon/effects/audio, campaign wiring, independent review, player test, city blockout and later batch expansion. They are planned and unassigned, not running work. [Role records](data/build_workflow_roles.csv), [lifecycle](data/asset_lifecycle.csv), and [readiness gates](data/build_readiness_gates.csv) support the same workflow.

## Acceptance and reporting

At a real milestone report: what was delivered, what was checked in which build, what failed, who owns the next correction, and the useful next playable result. Do not issue repeated unchanged status messages. Show game captures and a small prioritized defect list. The opening must pass its twenty-four cases before being called a complete first adventure. The full campaign beta has a separate gate covering all main arcs, all classes/skills, personal/co-op saves, the whole-map access survey, ending/postwar state and measured performance.

Godot's [3D import documentation](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/index.html) and [import configuration](https://docs.godotengine.org/en/stable/tutorials/assets_pipeline/importing_3d_scenes/import_configuration.html) support the configurable import/inherited-scene separation used here. The project-specific roles, ownership rules and gates above are our workflow decisions, not claims that Godot supplies a production manager.

## Selected architectural references and shared interior method

The user chose Valyrian/Dragonstone influences, including book sources, and occupied mountain interiors. [Chapter 51](51-Dragonite-Valyrian-Architecture-References.md) records the references and original adaptation. [Chapter 52](52-Mountain-Interior-Production-Journal.md) records the shared Dragonite/dwarven interior workflow and unrun pilot checks; no technical method is called proven before gameplay verification.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
