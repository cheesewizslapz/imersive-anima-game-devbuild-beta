# HUD menus and interaction design

The existing in-game HUD and menus are the implementation surface. Populate their frames, tabs, bars and tooltips with the completed catalogs and actual character state. Keep Layout A, void-glass materials, theme, icons, window structure and player layout customization. The large class tile and freely chosen skill trackers fit inside that established interface. [Existing HUD data bindings](40-Existing-HUD-Data-Bindings.md) maps the inspected game files and every current tab to its data and actions.

These are design contracts for review before the build handoff. The linked interface explorer is a documentation viewer, not a working game HUD. Exact ability values and recipe inputs come from the existing catalogs, so changing a record does not require maintaining a second incompatible version in a tooltip.

## The adventure display

The existing bottom bar carries overall class XP and level. Retain the installed twelve-slot main bar, twelve-slot second bar, four-slot stance bar and six-slot pet-command bar. These are interface capacities, not extra companions or automatic grants of learned techniques. Health, real class resource and two dodge charges remain readable. Two companion cards expose health, assigned role and commands. WoW-style selected-target, target-of-target and optional focus frames expose permitted data. Selection persists through camera turns, obstruction and range loss; those prevent illegal attacks rather than clearing selection. See [targeting](39-WoW-Style-Targeting.md).

Players can move, resize, anchor, hide and restore widgets. They can pin any of the seventeen skill XP trackers; three is a suggested starting layout, never a limit. Changes remain a preview until saved, with undo and reset for the selected widget. Resolution changes clamp displaced controls into the safe area without deleting their settings. Longer tracker lists can be arranged or scrolled without losing selected skills.

An action slot shows its binding, actual resource cost, cooldown, remaining charges and a concise unavailable reason. Cast progress distinguishes preparation, commitment and recovery. Visual prediction never grants a hit, resource or reward before the authoritative result. Damage numbers are optional and do not replace readable enemy tells.

## Character appearance and equipment

Character creation chooses one of seven peoples and any class, then supported body, face, hair, markings and colors. Rotate and zoom the character, undo an individual change, compare with the previous selection and reset a section. The supplied personal Warrior and future dragon/demon references remain separate visual authorities; no generic creation preset overwrites them.

The character screen combines a rendered equipment preview with named slots and derived statistics. Expanding a statistic shows its base value, weapon contribution, eligible additions and temporary effects. Armor contributes mitigation rather than being counted again as weapon attack power. A comparison names what is gained and lost, including abilities or effects, rather than relying on a green arrow alone.

Appearance editing and gameplay equipment are separate views. A cosmetic selection never silently changes an affix, tier or class. Unsupported sliders or unavailable source meshes are not invented as completed customization options: they require the corresponding rig/asset specification before shipping.

## Abilities trees and presets

The existing spellbook separates learned, learnable and locked techniques. Inspect a locked action to see its exact level and tree requirement. A technique card shows effect, target, range, resource, timing, charges, status source and stacking behavior. Assign a learned action to a compatible existing bar slot by drag or keyboard/controller selection; move and swap bindings without dropping an item or triggering a cast. Preserve existing bar capacity instead of shrinking it to the earlier ten-slot design assumption.

Tree edits are a preview. The interface shows earned, spent and unspent points, prerequisites and actual affected numbers. Apply validates the complete allocation together; an invalid rank highlights the unmet condition and retains the prior active build. Saving an example or preset does not spend points. Loading a bar preset leaves missing actions visibly empty and explains how to learn them; it does not purchase nodes automatically. Any ordinary tree-reallocation fee not already specified remains absent rather than being invented by the interface.

The city class trainer previews the chosen class, retained overall level/XP, refund of all earned tree points, the substantial stated fee and the old abilities that will turn off. One confirmed transaction changes class, clears old auras and combo opportunities, gives the new tree and preserves all general-skill progress. Incompatible equipment returns intact to owned storage or pending delivery. Failure leaves money, class, points and items unchanged.

## Combo feedback and status clarity

The combo design issue was incomplete triggering and consumption rules. The explicit interaction records now define eligibility, target, timeout and single-use behavior. The HUD reads those same records; it must not create extra hidden combo bonuses.

For example, Aftershock primes the next eligible Earthbreaker for eight seconds. Show a named opportunity with its countdown and eligible action highlighted by shape as well as color. Committing Earthbreaker consumes that window once and schedules exactly one visible second pulse one second later. A duplicate input cannot consume again, add another pulse or spend resources twice. If the window expires unused, explain expiry without pretending a hit occurred. The other twenty interaction records use their own actual conditions and timings.

Buffs, debuffs and auras show source, actual magnitude, remaining duration and dispel category. Identical-stat auras use their strongest source; inspecting a weaker overlapping aura explains why it is not adding another full bonus. One selected class aura per caster can be replaced without maintaining a row of compulsory recasts. Timers use authoritative expiry and do not extend when the panel closes or the client clock changes.

## Skills crafting and customization

The large class block opens the class level book; seventeen ordinary tiles open independent general-skill books. Every entry shows current XP, next actual unlock, all hundred level rows and action history. Search and level filters preserve their state when following an ingredient and returning. Pinning a skill changes only the HUD tracker, not XP or advancement.

Recipes show owned, reserved and missing quantities separately, all required skills, station access, output count, time, XP and batch count. Expand ingredients into preparation steps and the all-raw shopping list without counting shared components twice. Buying or commissioning components is a supported alternative. The first Teral Workbench uses a family or public bench, so acquiring a personal station never depends on already owning one. A queue has ten jobs; cancellation before output commitment releases the reservation. A completed job and its XP share one receipt.

Gems, runes and decorations are functional and freely interchangeable. Preview the full before/after effect, then swap once. Removed additions return intact even if a pending delivery is needed; the interface adds no station requirement, fee, destruction or swap cooldown. Slot compatibility and owned quantity still apply. Building uses the same material/recipe network and checks ownership, collision, support and protected public routes in the preview before payment.

The creation workshop translates a written idea into authored components and a valid recipe. It shows which requested properties are supported and allows adjustment of material, appearance and permitted effects. It never interprets a sentence as permission to generate arbitrary stats, free resources or an unimplemented mesh.

## Social travel and rewards

Friends, parties and guilds are optional. Guild creation and management expose name, emblem, members, open/invite-only recruitment and the masters configurable ranks and permissions, with a one-hundred-member limit. Visiting, building, station use and withdrawing storage are visibly separate rights. Main content has no mandatory group requirement.

Vendors show exact prices and eligibility before buying; trade shows both versioned offers and clears both confirmations on any change. Boss rewards distinguish guaranteed useful materials/base equipment from rare rolls. The declared personal/group distribution mode and eligibility are visible before entry. Full bags use pending delivery, not deletion. PvP risk explicitly states up to three single eligible item units; defeat offers the correct recovery, killcam, spectator and exit choices without repair bills.

Travel menus show only permitted destinations, actual fare/licence and visited status. Maps, minimaps, collection previews and journal art preserve the early concealed World Tree and later identity reveal. People and evidence screens distinguish witnessed facts, inference and reported rumor, and remember actual completed rescues on return.

## Data authority and persistence

Definitions retain stable IDs for classes, techniques, nodes, materials, recipes and actors. Runtime records reference these IDs rather than copying names as keys. Definition version and entity revision are distinct: a content update changes the definition version; an inventory mutation advances the instance revision. Save migration validates a copy before replacing a previous good snapshot.

Every world mutation carries an authenticated actor, unique request ID, expected entity revisions and payload. Validation checks ownership, skill, level, range and permissions as appropriate. The result is committed, rejected or explicitly pending; repeating an ID returns its original receipt. UI reservations cannot be used as final rewards. An expired quote or stale item revision asks the player to review refreshed values before spending.

UI preferences belong to the account; personal progression belongs to the character; public encounter and building state belongs to the world. A personal save restore cannot reverse a completed shared trade. Party projections omit unreached narrative facts, and future autonomous NPCs do not read the entire private quest database as personal knowledge.

## Access and recovery

Every screen defines loading, ready, empty, locked, validation-error, stale, offline and permission-denied behavior. Preserve the selected record and text input when a recoverable action fails. Close returns focus to the invoking control. Keyboard/controller navigation has visible focus and a reliable back route; no interaction requires hover alone. Text scales from 100 to 200 percent, statuses have non-color cues, subtitles name speakers, and reduced flash/camera shake settings remain independent of the character save.

The global hints switch removes unsolicited coaching. Players can still explicitly request directions, inspect controls and receive critical safety information. Online photo mode does not pause other players; danger restores essential combat feedback immediately. Interface tests must cover full inventories, disconnects at commitment, duplicate requests, changed permissions, expired combo windows, missing assets and repeated resolution changes.

## Screen and data records

The interface has 36 screen contracts, 26 data models, 45 command contracts and 49 implementation acceptance cases. All 129 source feature dispositions link to an interface route or a visibly superseded/future boundary. Route coverage does not claim that every old proposal is approved.

Open [the interface explorer](Interface-Review.html), [screen records](data/ui_screens.csv), [typed model records](data/ui_models.json), [nested field types](data/ui_value_types.json), [commands](data/ui_commands.csv), [typed command payloads](data/ui_command_payloads.json), [feature routes](data/ui_feature_routes.csv) and [acceptance cases](data/ui_acceptance_cases.csv). Internal objective/craft-completion events are authority-only, not client buttons that grant completion. Use [the class and skill book](Skill-Book.html) for exact current ability, gear and recipe content.

### Character roster

Select a character, create a native inhabitant or inspect recovery snapshots.

Controls: Create, Continue, Rename preview, Recovery.

Recovery: No characters: create. Invalid save: offer last verified snapshot without overwriting the original.

### Character creation

Choose one of seven peoples and any of seven classes; rotate, zoom and compare appearance before confirming.

Controls: People, Class, Face, Body, Hair, Colors, Markings, Name, Undo, Reset section, Create.

Recovery: Missing asset option is visibly unavailable. Do not substitute a default silently or change the existing personal Warrior.

### Adventure HUD

Fill the existing Layout A frames and action bars with character, target, focus, class XP, quest, status and companion data. Preserve installed bar capacities and player customization.

Controls: Actions, Target, Open panels, Companion commands, Status inspection.

Recovery: No selection hides target details. An obstructed or out-of-range selection remains visible with its failed-action reason. Dead/casting actions explain unavailability without hiding the bar.

### Targeting and camera settings

Use WoW-style persistent click/Tab selection, reverse cycle, party/self selection, target-of-target and optional focus. Selection never locks the camera.

Controls: Select, Tab next, Shift+Tab previous, Self, Party member, Focus, Target of target, Auto-attack toggle, Nameplates, Rebind.

Recovery: No valid target produces a clear message; do not select a random nearby node or hostile. Right-mouse camera drag never attacks on release.

### HUD editor

Move, resize, anchor and show or hide widgets while preserving the approved game UI as the visual starting point.

Controls: Drag, Scale, Anchor, Pin skill, Unpin, Undo, Reset selected, Restore layout, Save.

Recovery: Offscreen widgets move into the safe area. Escape restores last applied layout; reset needs a preview, not accidental erasure.

### Character and equipment

Inspect rendered appearance, class level, gear slots, derived stats and sources.

Controls: Rotate, Compare, Equip, Unequip, Appearance, Inspect stat.

Recovery: An occupied or full slot explains where the displaced item will go; pending delivery prevents destruction.

### Abilities and spells

Browse learned, available-to-learn and locked techniques with rank, resource, timing, target and effects.

Controls: Search, Filter, Inspect, Assign slot, Unbind, Open prerequisite.

Recovery: Locked technique can be inspected and cannot be activated. Show missing level or node rather than a generic lock.

### Class tree

Preview point allocation and affected abilities before applying one validated build.

Controls: Invest, Remove preview rank, Undo, Compare, Save preset, Load preset, Apply.

Recovery: Over-budget or unmet prerequisite highlights the responsible nodes. Unspent points are allowed. No invented respec price.

### Action bars and build presets

Fill the installed bars with learned actions and save presets independently of actual point investment; preserve twelve-slot main and second bars.

Controls: Assign, Move, Swap, Clear, Rename, Copy, Apply preset.

Recovery: Loading a preset reports missing techniques and leaves those slots empty. It never spends points without explicit build application.

### Skills panel

One prominent class block and seventeen skill tiles open exact level progression and requirements.

Controls: Open tile, Pin XP, Search unlock, Track activity.

Recovery: Level one still shows future unlocks. Never add Attack, Strength, Melee, Ranged or Magic progression tiles.

### Skill detail and level book

View all hundred levels, useful actions, recipes, tools, requirements and known material sources.

Controls: Level filter, Search, Expand recipe, Inspect ingredient, Pin tracker, Pin materials.

Recovery: No new named unlock at a level is described as continued proficiency; do not invent a reward to fill the row.

### Buffs auras and combo windows

Inspect active effects with source, magnitude, duration and whether the next eligible action consumes them.

Controls: Inspect effect, Select aura, Cancel own aura, Pin tooltip.

Recovery: Expired or consumed combo disappears on acknowledgement. Pending animation does not create a second charge or hidden bonus.

### Inventory and storage

Filter equipment, materials, quest items and appearances without changing underlying ownership.

Controls: Search, Sort, Split, Move, Equip, Compare, Inspect, Open pending rewards.

Recovery: Insufficient space, locked trade reservations and protected quest objects each have distinct explanations.

### Gems runes and decorations

Preview functional additions and final stats, then freely interchange them with removed additions intact.

Controls: Select slot, Select addition, Compare, Swap, Remove, Undo preview.

Recovery: No station requirement, swap fee, cooldown or destruction. Incompatible slot explains allowed types; full return storage uses pending delivery.

### Crafting and processing

Inspect exact recipe, all inputs and skills, station alternatives, output, time, XP and quantity.

Controls: Search, Filter, Expand inputs, Choose quantity, Preview, Queue, Cancel.

Recovery: Unavailable station links a known public alternative. Missing resources can be bought or commissioned; main quests do not require every profession.

### Creation workshop

Describe a desired item, map it to authored parts, preview permitted shapes and effects, then craft valid catalog output.

Controls: Describe, Choose parts, Material, Color, Rotate preview, Validate, Craft, Save creation.

Recovery: Unsupported request offers nearest authored options. Text never grants arbitrary power, free materials or unknown recipes.

### Quest journal and witness ledger

Review main chapters, personal adventures, local work, discoveries, known evidence and completed outcomes.

Controls: Filter, Track, Recap, Inspect witness, Navigate known site, Replay summary.

Recovery: Essential clues stay on the main path. Unknown causes remain questions, and rumors never become confirmed facts by UI wording.

### World and local map

Use known routes and optional story, services, resources, housing and discovery layers.

Controls: Pan, Zoom, Layer, Pin, Share selected pin, Remove, Inspect travel.

Recovery: Unvisited areas retain uncertainty. Fog, minimap, world preview and pins must not spoil the early World Tree reveal.

### Conversation and people

Speak, listen and inspect relevant relationships without losing the current quest or higher-priority speech.

Controls: Reply, Ask optional question, Subtitles, Skip completed line, Leave safely.

Recovery: Interruptible work pauses; urgent main dialogue suppresses background chatter. Return lines match actual rescue and family facts.

### Companion roster and commands

Choose up to two active helpers, inspect story and role, and issue clear commands.

Controls: Activate, Dismiss, Follow, Hold, Focus, Assist, Interact, Retreat, Role priority.

Recovery: Third activation asks which slot to replace. Full helper pack is visible and goods return safely; a downed helper is not sold a resurrection.

### Mounts appearances and discoveries

Inspect ownership, source, licence, variants and cosmetic achievements.

Controls: Search, Filter, Preview, Favorite, Summon, Inspect source.

Recovery: Unknown lore remains hidden. A locked mount explains its licence or acquisition without treating it as purchased.

### Vendors services and receipts

Compare stock, actual price, requirements and available quantities; buy or sell with an exact receipt.

Controls: Buy quantity, Sell quantity, Compare, Service preview, Confirm, Inspect receipt.

Recovery: Insufficient funds, stock changes, bound item and sell prohibition have separate feedback. No repair service is introduced.

### Direct player trade

Offer exact items and currency, inspect both sides and confirm the same version.

Controls: Offer, Remove, Inspect, Confirm, Cancel.

Recovery: Any changed offer removes both confirmations. Disconnect releases uncommitted reservations; retries cannot duplicate exchange.

### Markets mail and commissions

List or commission valid work, inspect fees and duration, then claim delivered items or returned stock.

Controls: List, Search, Inspect, Bid or buy, Commission, Claim, Cancel eligible listing.

Recovery: Fee and expiry are shown before acceptance. Failed delivery remains pending. Locked quest items cannot enter a listing.

### Boss rewards and group rolls

Show guaranteed materials and base equipment, separate rare results, distribution mode and eligibility.

Controls: Inspect, Need, Appearance, Greed, Pass, Claim, Roll history.

Recovery: Mode is visible before entry. A timeout passes a group roll, not deletion of already-owned guaranteed rewards.

### Friends party and group finder

Invite voluntarily, see each persons role and safe chapter status, and play solo when desired.

Controls: Invite, Accept, Decline, Leave, Promote, Mute, Block, Report.

Recovery: Declining does not block any campaign content. Mixed-progress members see spoiler-safe progress summaries.

### Guild identity membership and policy

Create or join an optional guild, configure roles, recruitment, chat and storage permissions.

Controls: Create, Join, Invite, Roles, Permissions, Recruitment, Emblem, Leave, Transfer master.

Recovery: At one hundred members joining fails clearly. Master transfer needs recipient acceptance; withdrawal rights are never implied by membership.

### Faction ranks and rewards

Inspect separate faction standing, the five approved ranks and exact reward requirements.

Controls: Choose faction, Inspect rank, Preview gear, Preview mount, Purchase.

Recovery: Initiate, Sworn, Enforcer, Champion and Exalted remain separate for each faction. A preview grants nothing.

### Housing placement and shared permissions

Preview a piece, its real cost, support and protected spaces; place only with permission.

Controls: Select recipe, Snap toggle, Move, Rotate, Preview, Place, Move piece, Remove, Permissions.

Recovery: Red preview explains support, collision, protection or ownership cause. No decay or recurring repair bill; removal follows credited-material rules.

### Mounts waypoints and inn binding

Inspect visited destinations, current binding, licence and actual fare before moving.

Controls: Bind inn, Choose visited waypoint, Preview fare, Confirm, Summon mount.

Recovery: Unvisited waypoint cannot teleport. Interrupted transit retains transaction outcome and returns to a safe approved endpoint.

### City class trainer

Preview new class, retained level and XP, full point refund, fee and disabled old abilities.

Controls: Choose class, Inspect fee, Compare, Confirm switch, Allocate new points.

Recovery: Insufficient funds leaves everything intact. Success clears old effects and primes, preserves general skills and returns incompatible equipped gear intact.

### Defeat recovery and PvP results

Choose the correct PvE recovery or PvP killcam, spectator and exit flow.

Controls: Revive checkpoint, Killcam, Spectate, Leave, Inspect loss receipt.

Recovery: PvP entry discloses up to three individual items, not stacks. Protected items stay excluded; no repair bill is added.

### Settings accessibility and input

Change bindings, text scale, subtitles, camera comfort, sound, privacy and global hints.

Controls: Rebind, Resolve conflict, Scale, Preview, Apply, Revert, Reset section.

Recovery: A failed device binding retains a usable back control. Settings persist independently of character and recover after resolution changes.

### Save recovery and migration

Inspect verified snapshots and migration preview before continuing or restoring eligible personal state.

Controls: Save, Continue, Inspect snapshot, Preview migration, Restore copy.

Recovery: Corrupt snapshot is not overwritten. Shared trade and ownership receipts remain authoritative after personal recovery.

### Photo mode and emotes

Compose camera, pose, framing and collectible presentation with original character appearance.

Controls: Frame, Hide HUD, Pose, Emote, Capture, Exit.

Recovery: Online world does not pause; danger returns combat UI immediately. Missing pose is disabled rather than substituted silently.

### Practice and build comparison

Test a chosen build on resettable targets and inspect effects without granting economic rewards.

Controls: Target, Wave, Reset, Meter, Compare same gear, Exit.

Recovery: Practice reset clears combat windows and cannot be used to grant loot, XP, permanent currencies or field cooldown resets.

## Review and build sequence

Review this behavior alongside the existing HUD visuals, then hand the agreed contracts and data to the build chat. Build the first complete adventure with character, action bar, skill book, inventory, recipe and quest flows; test the player experience before propagating the interface across every region. Final animation, art-fit measurements, controller focus and server transactions need verification in that build.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->


Profession tool slots and conflict-free gathering input are specified in [chapter 60](60-Gathering-Tool-Belt-and-Input-Ownership.md). This supersedes the isolated pilot's temporary 1/2 tool shortcuts; preserve the main combat HUD and player bindings.
