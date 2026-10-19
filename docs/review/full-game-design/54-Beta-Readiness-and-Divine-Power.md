# Beta readiness and dragon/demon power

Checked 2026-10-17T23:23:33.056781+00:00. **The game is not certified beta-ready.** The design handoff is prepared for review and build queueing. A complete opening and the whole campaign have separate gates. This audit edits no game files and dispatches nobody.

The user likes the new dragon and demon and wants them powerful. Preserve that visual authority and treat their attacks, animation, sound and environmental presence as a connected production task. Do not inflate early difficulty to imply power.

## Evidence checked now

- Compared all 11 previously inspected source files with the current game. 11 are unchanged. Existing findings therefore still apply to those files; this is not a claim to have executed every route or searched every alternate implementation.
- Read the current creature build journal and current build chat. The forward-horn revision and beam markers exist; the journal still reports no gameplay installation and unfinished rigging, materials, animation and beam effects.
- Inspected current study GLB JSON for mesh, skin and animation counts, recorded separately with hashes. These are candidate studies, not source-version assignments to the live game.
- 24 of 24 opening cases lack a passing result with build ID and evidence. Structural and browser checks concern design data and documentation viewers, not gameplay.

## Remaining release blockers

| ID | Work | Blocks | Owner role | Status |
| --- | --- | --- | --- | --- |
| BETA01 | Campaign save and reward persistence | first_playable | ROLE_LEAD | Open |
| BETA02 | Existing HUD and WoW targeting execute real actions | first_playable | ROLE_LEAD | Open |
| BETA03 | Items, crafting and money commit reliably | first_playable | ROLE_LEAD | Open |
| BETA04 | Approved gravesite recovery | first_playable | ROLE_LEAD | Open |
| BETA05 | Opening route, actors and cameras fit the actual map | first_playable | ROLE_LEAD | Open |
| BETA06 | Dragon and demon production intake | first_playable | ROLE_ASSETS | Open |
| BETA07 | Complete opening acceptance run | first_playable | ROLE_QA | Open |
| BETA08 | Complete campaign and all progression paths | full_campaign_beta | ROLE_LEAD | Open |
| BETA09 | Whole-world travel and settlement safety | full_campaign_beta | ROLE_LEAD | Open |
| BETA10 | Co-op and social transaction tests | full_campaign_beta | ROLE_QA | Open |
| BETA11 | Measured challenge and packaged-build reliability | full_campaign_beta | ROLE_QA | Open |
| BETA12 | State-aware dialogue and final encounter staging | full_campaign_beta | ROLE_REVIEW | Open |

Role names indicate required responsibility; they do not mean an agent is assigned or running. Close blockers only with evidence from an identified game build. If source hashes change, reinspect before carrying old findings forward.

### BETA01: Campaign save and reward persistence

OPEN_SOURCE_01 is freshly compared; quests were empty and no campaign restore was registered at inspection.

**Pass condition:** Versioned quest/checkpoint and reward receipts survive restart, duplicate interactions and migration of a copied existing save; no starter kit or reward duplication.

### BETA02: Existing HUD and WoW targeting execute real actions

OPEN_SOURCE_05/06 show ten-slot bridge and demonstration actions; design requires twelve main and twelve secondary slots.

**Pass condition:** Supported bound slots execute authoritative learned abilities; click/Tab/Shift+Tab/focus use live actors, range/LOS/death checks and real cooldown, health and XP state. Preserve the installed layout.

### BETA03: Items, crafting and money commit reliably

The real inventory catalog differs from HUD projections; add can fail and the currency needs an explicit compatible adapter.

**Pass condition:** Opening IDs load; full bags cannot lose rewards or block quest cargo; bench sample, sale and reward receipt commit once; currency migration preserves the original save.

### BETA04: Approved gravesite recovery

OPEN_SOURCE_08 still matches the full-health waypoint inspection.

**Pass condition:** Death physically places the character at a reachable safe grave at 25% health, preserves possessions, clears active advantages and preserves original cooldown deadlines through restart.

### BETA05: Opening route, actors and cameras fit the actual map

Atlas placements and shelter/grave positions are candidate design transforms, not collision surveys.

**Pass condition:** Walk home to inn with current character and companions; verify terrain, doors, shelter, graves, wagon, camera and no early World Tree reveal; no required flight, profession or party.

### BETA06: Dragon and demon production intake

Current model journal calls them unrigged and not installed; demon beam VFX still to build. GLB structure is separately recorded in beta_model_intake.

**Pass condition:** Assign current approved source versions; prove required clash animation, materials, effects, audio, collision separation and performance in the game. A static mesh preview is insufficient.

### BETA07: Complete opening acceptance run

24 opening game cases are recorded separately from design/browser checks.

**Pass condition:** All 24 cases have a named build, result and reproducible evidence; complete home-to-inn playthrough and restart with no crash, lost progress, duplicate grant or soft lock.

### BETA08: Complete campaign and all progression paths

GATE_CAMPAIGN remains not_run; catalog level rows do not demonstrate playable progression.

**Pass condition:** Every main arc and approved ending plays solo; all seven classes and seventeen skills have reachable 1-100 progression, valid unlocks and usable recipes; mounts, factions, companions and ownership function.

### BETA09: Whole-world travel and settlement safety

Lake depths, ridge defenses, city interiors, island access and final joins have unrun spatial checks.

**Pass condition:** Survey surface/water/interior routes, grave access, public island travel and companion recovery; confirm safe homes outside dragon damage and valid returns from both lake cities.

### BETA10: Co-op and social transaction tests

Party progress, reconnect, ownership and trade contracts exist but no current beta result is recorded here.

**Pass condition:** Supported multiplayer build passes mixed quest progress, host/guest restart, loot eligibility, trade atomicity, guild permissions, two-companion behavior and PvP item-count rules; no content requires grouping.

### BETA11: Measured challenge and packaged-build reliability

Prices, XP, cooldowns and attack values are tuning starts; no release performance report or campaign playthrough is present in this audit.

**Pass condition:** Record hardware, frame times, memory, load/save/reconnect and long-session results on an identified export; test solo class viability, defeat recovery, economy pace and powerful but fair bosses; no blocking defects.

### BETA12: State-aware dialogue and final encounter staging

Completion audit retains rare branches, interruption handling and exact spawn/camera/animation staging.

**Pass condition:** Every required scene handles first/repeat/interruption/resume/party states without knowledge leaks or reward duplication; essential dialogue and all required encounter events are authored and played through. Optional polish omissions are listed.

## Power without breaking the game

These requirements supplement the existing scene and combat contracts. They do not replace the approved user models, create an early boss-kill route or alter story outcomes. All ten require actual gameplay verification.

- **POWER01:** Preserve the supplied designs and the latest forward demon horns; inspect both in actual gameplay lighting and at gameplay distance.
- **POWER02:** Convey scale through body motion, wing pressure, sound, ground reaction and selective environmental damage. Do not substitute glare or constant camera shake for force; reduced-motion settings preserve the warning.
- **POWER03:** The opening clash is survival, not an early boss kill: both manifestations remain non-targets, with the existing 6/12/4-second phases, ten-percent debris damage and a reachable shelter.
- **POWER04:** Demon horn beam visuals originate at the named model attachment points. Telegraph, active sweep, damage volume and recovery must agree, including interrupted casts and skipped/reloaded scenes.
- **POWER05:** An authoritative attack instance controls damage. Define tick interval and target hit limits; duplicate visual emitters, both horn markers or extra colliders must not multiply damage accidentally.
- **POWER06:** Later fights test class knowledge, movement, interrupts, preparation and recovery with a viable solo route. No profession shortcut, rare side drop, companion, flight unlock or long cooldown is mandatory.
- **POWER07:** Dragonite homes and public paths are outside actual dragon attack/flight volumes. Height and a drawn exclusion circle alone do not certify safety.
- **POWER08:** Later soul operations reduce Chaos Hold and interrupt the curse; ordinary damage cannot accidentally kill a soul half or award a trophy corpse. Salarn reunites alive and permanent peoples remain.
- **POWER09:** Death or reload cannot leave an invisible beam, repeat damage timer, hostile attack at a grave, duplicated reward or incorrectly restarted long cooldown.
- **POWER10:** Prove attacks, warning visibility, audio and effects in motion on an identified build; capture worst-case frame times. Models having attachment markers is not completion of the associated ability.

## Build order and release decision

1. Implement one saved quest fact, one reward receipt and one real bound combat action through the existing HUD. Restart and prove all three. Use a separate copied test profile.
2. Complete the opening route and the approved recovery policy; fit the actual model/effect deliveries without overwriting their maker's sources.
3. Execute the [24 opening cases](data/opening_build_acceptance.json), applicable power checks, and a complete home-to-inn playthrough on a named export. Label the deliverable **first playable opening**, with supported class/origin and known issues.
4. Expand and verify all campaign regions, classes, skills, co-op, services and ending. Only then use the **full campaign beta** gate, accompanied by performance and known-issue reports.

Final voice acting, optional cinematic embellishment and distant scenery polish can be tracked as declared beta omissions. Crashes, save loss, broken mandatory objectives, unearned rewards, absent required abilities and unsafe recovery cannot. The approved look and story are not waived to make a readiness claim.

Data: [fresh source comparisons](data/beta_source_audit.json), [model intake](data/beta_model_intake.json), [blockers](data/beta_blockers.json), [power checks](data/divine_power_acceptance.json), [snapshot](data/beta_readiness_snapshot.json). This snapshot is dated evidence and must be refreshed after integration; it is not a live monitor.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
