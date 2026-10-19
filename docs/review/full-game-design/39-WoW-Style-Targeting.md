# World of Warcraft style targeting

Click selection and Tab cycling are the default combat targeting model, replacing the earlier reticle-first proposal. A selected unit stays selected while the player moves or looks around; it is not a camera lock. This follows the familiar World of Warcraft interaction pattern. Our exact search order, distances and edge handling below are implementation defaults for Anima, not a claim about Blizzards private algorithm.

The [original Blizzard manual](https://bnetcmsus-a.akamaihd.net/cms/template_resource/263A8NGR8HLZ1556919642368.pdf) documents mouse selection, contextual right-click and keybindings. Blizzards [combat guide](https://worldofwarcraft.blizzard.com/en-us/news/20151231) describes selected-target attacks. Its [accessibility article](https://worldofwarcraft.blizzard.com/en-gb/news/23876525) distinguishes optional action targeting from explicit Tab targeting. Keep dynamic action targeting off by default here.

## Player controls

- **Left mouse**: Select unit/nameplate/frame; no new attack.
- **Tab**: Cycle eligible enemies forward.
- **Shift+Tab**: Cycle eligible enemies backward.
- **Ctrl+Tab**: Cycle eligible friendly units forward.
- **Ctrl+Shift+Tab**: Cycle eligible friendly units backward.
- **F1**: Select self.
- **F2–F5**: Select party member in stable displayed order.
- **T**: Toggle basic auto-attack.
- **G**: Select last valid hostile.
- **F**: Select current targets target.
- **V**: Toggle nameplates.
- **Right mouse click**: Start attack on enemy or permitted interaction with service/object.
- **Right mouse drag**: Steer camera/character; never count drag release as attack click.
- **Escape**: Resolve placement/modal/target/menu in priority order.
- **Player assigned**: Set/clear focus or explicitly cast at focus.
- **Player assigned**: Select or command either active helper without replacing party key slots.

All controls remain remappable. Friendly party frames and nameplates support direct selection. Keyboard self and party bindings follow the WoW preset, while our two active companions have their own explicit selection/command bindings. Input conflicts require a visible resolution, not two actions firing from one key. Controller bindings expose the same selected-target state without forcing a locked camera.

## Selection and combat rules

### Selection

Click or Tab selects a persistent unit. Looking elsewhere or hovering another unit does not replace it.

### Click

Left-click a visible unit, nameplate or party frame to select it without starting a new attack. UI consumes its own clicks before world picking.

### Right click

A deliberate right-click on an attackable unit selects it and starts basic auto-attack. Right-clicking a friendly service uses its permitted interaction. Empty ground never chooses a nearby unit by cursor proximity.

### Camera

Mouse drag controls the camera without retargeting or starting an attack. Selection never locks the camera or rotates the character automatically.

### Tab

Tab cycles live, attackable, visible enemies in the forward search area; Shift+Tab reverses. Friendly people, resources, corpses and protected/non-attackable actors are excluded.

### Cycle order

Initial deterministic Anima tuning: forty metres, one-hundred-and-eighty-degree forward search, then nearest range, smallest screen-center angle and stable ID. Freeze the cycle order for one second of repeated presses; skip invalid candidates. These numbers/order are our defaults, not Blizzard published internals.

### Neutral

Explicitly click an attackable neutral unit to target it; neutral units already engaged against the player/party can enter enemy cycling. Merely inspecting a neutral unit does not start combat.

### Persistence

Range, camera orientation and temporary obstruction do not clear selection. Show out of range, wrong facing or blocked line of sight separately. Despawn, lost visibility entitlement, phase change or explicit clear removes an invalid reference.

### Death

On target death stop auto-attack; keep a permitted corpse selection for loot. No automatic switch or attack on a fresh nearby enemy. Tab can deliberately select the next live eligible enemy.

### Autoattack

Basic auto-attack repeats only while explicitly enabled, the player and target are alive and the current attack passes hostility, range, facing and sight checks. Use existing weapon/attack cadence and coefficients; it does not repeat class abilities, spend combo bonuses or generate free out-of-combat XP.

### Invalid autoattack

While the same target is temporarily unreachable, auto-attack can remain visibly armed but produces no hits and never auto-walks. Stop, clear target, death, class switch and encounter exit disarm it.

### Abilities

Unit-target abilities address the explicit selected target, validated at commitment. Camera aiming is not needed to keep a spell on that target. Do not silently replace a blocked selection with another enemy.

### Facing

Hostile attacks still require their authored facing/arc. Turn with movement or right-mouse steering. No automatic rotation, teleport, wall penetration or guaranteed hit during an enemy avoidance mechanic.

### Geometry

Directional cones, lines, sweeps and ground areas retain actual geometric footprints and cover checks. Tab targeting never turns an area attack into a homing single-target attack.

### Ground

Ground-target abilities show a placement preview at the cursor and confirm with left-click; Escape cancels it before clearing selection. Placement cannot change the selected enemy. An optional quick-ground-cast setting can be added without being the default.

### Friendly

Party-frame click or friendly cycling chooses an ally. Eligible self-or-ally actions default to self if no valid friendly unit is selected; explicit ally-only actions fail clearly instead. Two companions remain independently commandable.

### Focus

An optional focus frame stores a second unit for monitoring and explicitly bound focus casts. It never replaces selected target, auto-attacks by itself or reveals hidden/private state. Focus survives selection changes while its unit remains valid.

### Frame

Target frame shows name, level, reaction, permitted health/resource, cast/interruptibility and relevant statuses. Add target-of-target and optional focus frames; an offscreen target has a frame but no misleading on-screen ring.

### Mouseover

Mouseover inspection does not retarget. Optional mouseover casting requires explicit enablement and a compatible unit; when valid it takes precedence for that cast only. Default casting uses selection.

### Optional action targeting

Modern WoW action targeting is a separate option. Default OFF here. If added later, explicit click/Tab selection always wins; do not recreate reticle-driven automatic switching as the default.

### Interaction

Gathering, looting and talking use an independent contextual interaction action; they never enter the hostile Tab list. Interacting with a node does not overwrite a valid combat target.

### Escape

Escape cancels a placement preview first, then closes the top modal, then clears selection/stops auto-attack, then opens the menu when nothing higher priority is active. Text input consumes typing and Tab focus navigation before world targeting.

### Authority

Selection is player intent, not proof of a legal hit. Authority validates visibility entitlement, hostility/PvP permission, range, facing and geometry. Store generation-safe actor handles; stale references never resolve to a reused entity.

### Cast binding

A cast snapshots its intended target at commitment; later Tab presses do not redirect an already committed projectile. Before-commit target changes cancel and release a unit-target cast in the initial design. Secondary effects follow their own listed targeting rules.

## Ability integration

All 168 class techniques have explicit [targeting records](data/ability_targeting.csv), joined to the same IDs as the class/skill book. Unit-target attacks use the selected hostile; appropriate heals use selected friendly or their specified self fallback. Area shapes, movement actions, ground placement, passives, reaction attacks, auras and next-action modifiers have separate modes. This preserves the chosen class effects while changing selection, not every other combat rule.

Selecting the unit is not a free weak-point hit. A weak-point technique still needs its authored exposed-vulnerability condition. Cones and lines use the actual footprint; target identity alone cannot hit through walls or around a corner. Auto-attack is the existing basic action at its normal cadence, not an automation of the action bars or a new passive damage budget.

## HUD and saved state

The selected-target frame has reaction, name, level, health, relevant effects and cast/interruptibility cues. A target-of-target frame helps identify who is under threat; an optional focus frame monitors a different unit without switching the main selection. Preserve the approved HUD art and editing behavior. Selected-unit rings/nameplates distinguish hover from selection and use non-color cues. Out-of-range or obstructed selection remains visible with a clear reason the action cannot fire.

Store selection, focus and auto-attack intent as separate session state. Rejoining or loading a save starts auto-attack off and revalidates all actor handles; never resume an unattended attack from a saved flag. The server validates every action and only projects permitted information. A failed or blocked attack never silently picks a different hostile.

## Build handoff

The current runtime inspection found cursor-proximity fallback, a mixed resource/enemy candidate list, forward-distance cycling and no reverse-cycle path in the inspected player-skills input section. The build must separate combat selection from interaction, add filtered forward/reverse cycling, route actual unit/nameplate clicks, retain selection across camera/obstruction changes, and wire auto-attack and the target frames to the same state. Inspect the current input map before rebinding. Keep all seven classes, two companions, movement/dodge and existing story outcomes.

This document changes the saved design; the agreed design is reviewed here before the build-chat implementation handoff. Do not describe the runtime targeting as converted by this documentation change.

## Acceptance cases

- **Left-click a hostile while idle.** Its frame appears; health is unchanged and auto-attack remains off.
- **Put an enemy, friend, gather node and corpse within the same forward view.** Tab/Shift+Tab cycle only eligible enemies.
- **Press Tab three times then Shift+Tab within the stable cycle.** Return to the previous valid entry without sorting jitter.
- **Move a selected unit behind solid cover.** Keep selection; display obstruction and reject illegal hits.
- **Rotate the camera away and drag across another enemy.** Same selected actor; no new attack on drag release.
- **Right-click empty ground beside an enemy.** No proximity fallback selects or attacks that enemy.
- **Deliberately right-click an attackable hostile then move out of reach.** Auto-attack starts only when valid, visibly waits out of range and never auto-walks.
- **Kill the selected enemy near another pack.** Auto-attack stops; corpse can be looted, no fresh pull.
- **Left-click an unengaged attackable neutral.** Inspection alone does not aggro it; an explicit attack may.
- **Click an action icon, scroll list or type Tab in a text field.** UI processes it once; no world ray pick or hostile cycle.
- **Select a friendly party frame then heal; select enemy then use a self-eligible heal.** First heals the ally; second follows the explicit self fallback; an ally-only action fails without one.
- **Set focus A, select B and cast a normal attack.** Attack B; only an explicit focus binding addresses A.
- **Preview a ground spell then cancel with Escape.** Placement cancels without consuming cost or changing selected enemy.
- **Commit Tide Bolt at A then Tab to B.** Committed bolt remains assigned to A; no retargeted impact or extra resource spend.
- **Begin a unit-target cast at A and deliberately select B before commitment.** Initial cast cancels before cost commitment; next input explicitly casts at B.
- **Select a non-participating protected player and press attack.** Selection may inspect permitted information; no illegal damage.
- **Select an aquatic actor above/below the player or across a wall.** Full 3D range, sight and effect footprint validate; no horizontal-distance-only bypass.
- **Apply WoW preset while F already means interact.** Show conflict and move/unbind the old action; one input never performs both.
- **Prime Aftershock, select a unit, commit Earthbreaker then Tab.** Cone stays geometric; exactly one follow-up pulse at the committed footprint, no homing pulse.
- **Despawn selected actor and reuse a network entity slot.** Generation-safe handle rejects reuse; no hit on the unrelated replacement.

Catalogs: [rules](data/targeting_rules.csv), [bindings](data/targeting_bindings.csv), [ability modes](data/ability_targeting.csv), [acceptance cases](data/targeting_acceptance.csv) and [reference limits](data/targeting_references.csv).

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
