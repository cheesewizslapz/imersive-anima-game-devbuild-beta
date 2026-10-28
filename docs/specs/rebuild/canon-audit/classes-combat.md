# Canon audit: classes and combat

Area: classes, abilities, class trees, combat rules, enemy combat data.
Date: 2026-10-28. Read-only audit. No canon file was edited.
Canon = `docs/review/full-game-design/` chapters 00-60, `sources/` files dated 2026-10-16 or later, and `data/`. Newest dated Tyler decision wins.
Every finding below was checked a second time against the files. Overstated parts were cut.

Order: 6 major, then 18 minor. Nothing in this area is critical. The Warrior opening (levels 1-10) is fully specified by ch55 and `data/opening_warrior_action_contracts.csv`, so rebuild step 2 is not blocked.

---

## Major

### 1. The basic attack has three conflicting definitions
Type: contradiction. Severity: major. Needs Tyler.

What is wrong: Canon defines the basic attack in three ways. Ch55 says Warrior auto-attack repeats the level-1 signature (Measured Blow) every 1.5 s. Ch39 says auto-attack follows weapon cadence and does not repeat class abilities. Ch13 also defines a heavy attack (1 s, coefficient 1.6, cost 8) and a light-light-light string with a 1.2 third hit. Neither of those has a row in any ability data file. Ch55's "never alongside a second legacy light-hit event" quietly retires them. Ch55 is newest and most specific, so it governs the Warrior opening. Ch01 line 39 says basic attacks restore resource, so resource gain from auto-attack is intended. Still open: ch39's wording, the fate of the ch13 heavy and third hit, and what the other six classes auto-attack. Twin Fang, Tide Bolt, Field Shot, Oathstrike, Thorn Dart and Arc Rivet have no auto-attack rule. The ranged ones reach 22 m, which changes how auto-attack range works.

Evidence:
- `55-First-Playable-Design-Completion.md` line 91: "Auto-attack repeats this ability through the same 1.5 s cadence"
- `39-WoW-Style-Targeting.md` line 68: "it does not repeat class abilities"
- `13-Remaining-Systems-and-Content-Rules.md` line 13: "A heavy attack is a one-second committed version"
- `13` line 13: "A three-light sequence has an optional 1.2-coefficient third hit"
- `data/class_abilities.csv`: 168 rows, no basic, heavy or guard rows.

Suggested fix: Pick one model for all seven classes. Then either change ch39 line 68 to match ch55 or log ch55 as the exception. Add data rows for the universal verbs (light, heavy if kept, guard, dodge) with cost, timing, targeting and GCD rule.

Question for Tyler: Should auto-attack swing your weapon (WoW style) or repeat your level-1 class move, and do you want the ch13 combo string at all?

### 2. Resource behaviour for six classes is undefined
Type: gap. Severity: major.

What is wrong: Ch04 gives every class a basic-hit gain (10 or 12 per hit). Return to Flow and Quiet Germination each give 25. Nothing else is defined:
- the Weaver's passive Flow regeneration rate;
- the amounts for the non-attack gains ch01 names (Warrior blocks, Ninja evasion, Ranger repositioning, Warden protection, Wildcaller field actions, Artificer device recovery);
- start values for every class except Warrior (0);
- out-of-combat decay or regen, so it is unknown whether a Warrior keeps full Resolve between fights;
- the "normal idle value" and "ordinary out-of-combat resource rules" used by the death rules and ch43 line 11.
The 2026-10-16 mechanics inventory row CO04 also lists combat resources as unresolved.

Evidence:
- `01-Game-Rules.md` line 39: "Weaver recovers Flow over time with additional gains"
- `data/death_recovery_rules.csv`: "Resource-building classes start at their normal idle value"
- `data/opening_warrior_action_contracts.csv`: "Resolve starts at 0 ... No passive mana regeneration"

Suggested fix: Add a `class_resource` table to `data/` and ch04. Columns: start value, idle target, out-of-combat decay or regen per second, in-combat passive regen (Weaver), gain per named event (block, dodge-avoid, reposition, shield absorbed, device expiry). Label all values as provisional test values.

### 3. Status records cover only 38 effects; slows, roots, marks and wards have none
Type: gap. Severity: major.

What is wrong: `status_effects.csv` has 38 rows: the 28 A21-A24 support techniques plus 10 signatures. About 79 other abilities have timed slows, roots, armor drops, wards or marks with no status record. Examples: Armor Crack (CL01_A13), Chain Snare (CL02_A03), Pinning Fan (CL02_A12), Frost Thread (CL03_A08), Snare Line (CL04_A04), Root Snare (CL06_A02), Barkskin (CL06_A09). Their execution contracts have empty `status_ids` but still say to apply "the existing ... status contract", which does not exist. The general rules in `status_rules.csv` (RULE02 strongest identical debuff wins, RULE03 caps) do apply. What is missing is the per-effect record the HUD buff rows and tooltips bind to (duration, dispel, refresh, icon), and any crowd-control rule (see finding 17).
"Mark" also has no definition. Marked Prey marks one enemy, but Split Aim needs "separate marked enemies". Farwatch Rhythm keys off "this caster's marked target". The Ninja's Thread Knife and Marked Silence use a different mark. Spore Veil's "marked patch" is a third meaning.

Evidence:
- `35-Class-Builds-Buffs-and-Auras.md` line 15: "defined in the [status rules]"
- `data/status_effects.csv`: 38 rows only.
- `04-Classes-and-Abilities.md` line 101: Marked Prey marks one enemy.
- `04` line 107: Split Aim "Two quick shots at separate marked enemies"

Suggested fix: Generate a status record for every technique with a duration or ongoing effect. Define one shared mark status: owner, max marks per caster, how marks are used up. Then either reword Split Aim or let the Ranger hold two marks. Rename Spore Veil's "marked patch".

### 4. No enemy threat or aggro model, though several techniques depend on one
Type: gap. Severity: major.

What is wrong: Canon never says how enemies pick a target, when they switch, or how attention splits across the player and up to two companions. Smoke Step, Quiet Breath, Mirror Feint and Quiet Vigil all act on an unwritten "focus" or "threat" state. The ch39 target-of-target frame is meant to show "who is under threat", with no rule behind it. Inventory row CO06 left threat, tanking and taunts undecided. `data/mechanics_coverage.csv` marks CO06 "Addressed" and cites ch04, which has no threat rules, so that ledger row is wrong. Damage-reduction kits (Hold the Line, Shared Burden) and defender companions still work without threat. The gap is the enemy targeting rule and a definition of "focus".

Evidence:
- `04-Classes-and-Abilities.md` line 50: Mirror Feint "draws one ordinary attack"
- `04` line 42: Quiet Breath "out of direct enemy focus for two seconds"
- `04` line 140: Quiet Vigil "Out of direct threat"
- `sources/2026-10-16-Mechanics-and-Features-Inventory.md` line 48: CO06 threat left as proposal.
- Only aggro rule in canon: `39-WoW-Style-Targeting.md` line 154, "does not aggro it".

Suggested fix: Write a short enemy-targeting spec. Cover first aggro, switch rules, threat weight for damage, healing, shields and guard, how companions draw or avoid attention, and what "direct focus" means for Quiet Breath and Quiet Vigil. Then correct the CO06 coverage row.

### 5. Enemy attack data has no damage type, tier or interruptible flag
Type: gap. Severity: major.

What is wrong: `creature_attacks.csv` and the special-actor moves give only timing, coefficient, reach and prose. There is no damage type, so techniques keyed to incoming spells, projectiles, elements or areas (Counter Pattern, Refracting Shelter, Prism Accord and others) have nothing to act on. There is no interruptible or channel field, so the ch39 frame's "cast/interruptibility" cue has nothing to read. Interrupts and heavies do exist as designed ideas. Ch07 and `creatures.csv` name interruptible actions for four families. The Cistern Lieutenant's Loading Signal is interruptible. Story fights use interrupt windows (ch09 line 87, ch23 lines 75 and 93). Each family's third move at 2.2 matches ch09's 220% heavy. But all of this lives in prose or naming only. Most families and all wilderness and dungeon bosses name no interruptible action (D05's channel hazard is the only one).

Evidence:
- `data/creature_attacks.csv` header: "tell_seconds,active_seconds,recovery_seconds,damage_coefficient,reach_m"
- `04-Classes-and-Abilities.md` line 78: Counter Pattern "Reduce one incoming spell by 40%"
- `39-WoW-Style-Targeting.md` line 100: frame shows "cast/interruptibility"
- `data/dungeons.csv` boss_phases: no interruptible cast in D01-D16 except D05.

Suggested fix: Add `attack_tier` (light, signature, heavy), `damage_type` (physical, elemental, projectile, area, environment), `interruptible` and `channel_seconds` columns to `creature_attacks` and the boss and special-actor moves. Move the prose interrupts into these fields. Check that each family and boss has an interruptible action at a level where interrupts are unlocked (see finding 10).

### 6. Class tree improvements and capstones are identical across all seven classes
Type: build plan. Severity: major. Needs Tyler.

What is wrong: The 6 improvement nodes (M01-M06) and 5 capstones (C01-C05) are copied word for word for all seven classes in `data/class_tree_nodes.csv`. This produces real defects, not just weak numbers:
- CL02_C03 (Ninja) is a dead node. It extends "your signature field", but the Ninja has no signature field. Its level-60 signature, Still Edge, is a buff (ch04 line 55).
- C03 is unclear for Wildcaller and Artificer. Living Shelter and Shelter Assembly act like fields but are tagged utility.
- C01 "First signature survival technique" has no clear target for several classes.
Ch35 promises each class keeps its identity, and shared generic capstones do not support that. The small magnitudes (M02 -1 cost per rank, M05 +0.02 m per rank, -2% cooldown down to 92%) are labelled test baselines in ch35 and ch04. Treat them as a later balance pass, not a canon error.

Evidence:
- `data/class_tree_nodes.csv` C03 (same text x7): "Your signature field duration increases by one second"
- `class_tree_nodes` M05: "melee gains 0.02 metres per rank"
- `class_tree_nodes` M02: "Reduce selected technique resource cost by one per rank, minimum five"
- `data/class_abilities.csv` rank_effect: "down to 92% of base at rank five"

Suggested fix: Give each class its own capstones and its own C01 and C03 targets. At minimum, replace the Ninja C03 and decide whether utility shelters count as fields. Mark improvement magnitudes for retuning against +6% technique ranks.

Question for Tyler: Do you want each class to have its own big end-of-tree capstones, or keep the shared small ones as placeholders until playtests?

---

## Minor

### 7. Global cooldown is 0.8 s in ch01 but 1.5 s in ch55; OQ 11 says canon has neither
Type: contradiction. Severity: minor. Needs Tyler. Adds to open question 11.

What is wrong: Ch01 gives 0.8 s "global action recovery". Ch55 and the Warrior contract common rule give a 1.5 s offensive GCD from commit, with a 0.15 s input queue and no haste. Ch55 is newer and likely governs the first playable already. But ch01 was never updated, and nothing says whether 1.5 s applies to all classes or only to the Warrior opening. OPEN-QUESTIONS #11 says "Canon defines neither", which is wrong. Guard, Shield Turn, dodge and movement are explicitly off the GCD, so they are not a gap. Still undefined: whether heals (CL01_A10), aura toggles (CL01_A22), field techniques and consumables count as "offensive", and whether ch01's 0.8 s means a separate recovery for all actions.

Evidence:
- `01-Game-Rules.md` line 37: "Global action recovery is 0.8 seconds"
- `55-First-Playable-Design-Completion.md` line 98: "All offensive actions share the specified 1.5-second cadence"
- `OPEN-QUESTIONS.md` line 23 (#11): "Canon defines neither"
- `data/opening_warrior_action_contracts.csv` common_rule: "Offensive GCD is 1.5 s starting at commit"

Suggested fix: Correct OQ 11 to cite both values. Recommend 1.5 s game-wide for offensive actions. Retire ch01's 0.8 s or redefine it as non-offensive recovery. Add a one-line on/off-GCD list per action category: offensive, heal or shield, buff or aura, guard, dodge, field technique, consumable.

Question for Tyler: Global cooldown 0.8 s (snappier) or 1.5 s (WoW-classic pace), and do heals and buffs share it?

### 8. Ability reach and target-cap columns contradict the effect text
Type: data mismatch. Severity: minor.

What is wrong: In `class_abilities.csv`, `base_reach_m` is a weapon default (3 m melee, 22 m casters), not each ability's range. Many effect sentences give other numbers: Driving Charge 12 m, Chain Snare 12 m, Meteor Dive 10 m, Rescue Rush 12 m, Interpose 10 m, Faultline 15 m line, Earthbreaker 6 m cone, Ember Lance 12 m line. Field Patch and Disruptor Spike are short range but list 22. The targeting and execution contracts point back at these columns. The `target_shape` text does tell builders to use the effect text, and the Warrior opening has explicit numbers in ch55. So the first playable is not blocked. Every later Warrior ability and all six other classes lack reliable range, radius, cone and line numbers.

Evidence:
- `data/class_abilities.csv` CL01_A03: base_reach_m 3, "Rush up to twelve metres"
- `class_abilities` CL03_A03 Ember Lance: reach 22, "narrow twelve-metre line"
- `data/ability_execution_contracts.csv`: "Existing technique reach/shape and server validation apply"

Suggested fix: Before those abilities are built, regenerate reach and target counts from the effect sentences with one reviewed script, or add explicit range, radius, cone-angle and line-length columns. Label `base_reach_m` as a weapon default that effect text overrides.

### 9. Execution timing exists only for six Warrior actions
Type: build plan. Severity: minor. Needs Tyler.

What is wrong: Only the six level 1-10 Warrior actions have hit time, motion length, GCD and input queue. The other 162 abilities have coefficient, cooldown, cost and shape, but no hit time, cast length, windup or projectile speed. `ability_execution_contracts.csv` is one shared template across 168 rows. Ch55 says Warrior is certified first and other classes must pass on their own. The rebuild START-HERE lists "combat for 7 classes" as rough and unaccepted, but step 2 (Feel) does not say Warrior-first or mark the other six as uncertified.

Evidence:
- `data/ability_execution_contracts.csv`: 168 rows, one distinct resolution text.
- `55-First-Playable-Design-Completion.md` line 87: "Other class runners must pass independently"
- `docs/specs/rebuild/START-HERE-NEXT-SESSION.md` line 27: "combat for 7 classes"

Suggested fix: In rebuild step 2, state Warrior-first per ch55 and mark CL02-CL07 as uncertified stand-ins. Before each class is shown, add timing rows like the Warrior table for at least its level 1-20 kit.

Question for Tyler: Tune combat feel on the Warrior only first, then add the other six one at a time after you approve it?

### 10. Interrupt counters appear before some classes own an interrupt, and target moves that do not exist
Type: player experience. Severity: minor.

What is wrong: Four creature counters call for an interrupt: Varesh (CR002, level 20, R02 band 14-40), Zhessik, Ilkareth and Druvok. Warden and Wildcaller get their first true interrupt at level 35. Warrior, Weaver and Artificer get theirs at level 20. The rule "No mandatory interrupt before its class unlock" appears only on the opening scavenger encounter. Worse, there is nothing to interrupt. Every interrupt targets "a channel", but Varesh's moves are Testing Strike, Territorial Sweep and Committed Territorial Sweep, none a pounce or channel. The same counter text is pasted onto all three. Early control (Shield Rim stagger level 2, Root Snare level 5) does meet the ch01 "interrupt or equivalent control" promise.

Evidence:
- `04-Classes-and-Abilities.md` line 137: Warden "Level 35: Judged Advance ... interrupt"
- `04` line 166: Wildcaller "Level 35: Thornburst ... interrupt channels"
- `data/creatures.csv` CR002 (level 20): "interrupt the pounce"
- `data/opening_build_encounters.csv`: "No mandatory interrupt before its class unlock"

Suggested fix: Make the opening rule global. State that stagger, root or knockback satisfies an interrupt counter on ordinary enemies. Give each interrupt-countered creature a real channelled move, or reword the counter.

### 11. Creature attacks are one template, and enemy attack damage has no base
Type: data mismatch. Severity: minor.

What is wrong: All 72 rows in `creature_attacks.csv` (24 families x 3 moves) share the same timings, coefficients and reach (4, 14, 18 m). A small scavenger and a level-70 heavy animal both have a 14 m sweep. The tells meet ch01's minimums, but never vary by role. Enemy health has a working base (ch01's 100+24(L-1), already used in `opening_build_encounters.json`), but no chapter states it for enemies. Enemy attack damage has no base at all: "ordinary attack damage" is never defined, so `attack_multiplier` and the 0.8/1.6/2.2 coefficients multiply nothing. The boss multiplier clash is already open question 37.

Evidence:
- `data/creature_attacks.csv`: 24 copies each of (0.7, 0.25, 0.9, 0.8, 4), (1.2, 0.6, 1.6, 1.6, 14), (1.8, 0.9, 2.4, 2.2, 18).
- `data/creatures.csv` header: "health_multiplier,attack_multiplier" with no stated base.
- `01-Game-Rules.md` line 37: "ordinary enemies ... 0.7 seconds, mini-bosses 0.9"

Suggested fix: State enemy base health = ch01 base health at enemy level. Define ordinary enemy attack damage per level (for example tied to 12+4(L-1) or a share of player health). Write a separate attack set per family, with reach scaled to body size and role-specific tells, before balance tuning.

### 12. Shield and ward coefficients have no defined basis, and shields are tagged "attack"
Type: gap. Severity: minor.

What is wrong: Heals are defined (ch55: coefficient times current attack rating). Shields are not. No chapter says what Anima Barrier 1.2, Shared Barrier 0.6, Interpose 1.3, Unbroken Promise 2.8 or Last Brace multiply. The data tags shield techniques `combat_kind` "attack" or "attack and utility", from a keyword guess in `build_class_support.py` line 94. That is wrong and could block M06 (heal/protection bonus, "damaging techniques cannot") if code reads `combat_kind`.

Evidence:
- `04-Classes-and-Abilities.md` line 212: "multiply the appropriate attack/heal/shield rating"
- `04` line 70: Anima Barrier "signature, attack. A personal barrier absorbs damage"
- `data/class_tree_nodes.csv` M06: "damaging techniques cannot receive this bonus"

Suggested fix: Add one line to ch04 or ch55: absorb = coefficient x current attack rating, same as heals. Add a `protection` combat_kind, retag shields and wards, and regenerate. Make M06 eligibility depend on effect type, not `combat_kind`.

### 13. Mitigation layers have no defined order or overall floor
Type: gap. Severity: minor.

What is wrong: Canon has pieces but no single damage formula. It says temporary damage reduction multiplies under a 60% cap, frontal guard caps at 70%, a class guard replaces the shield's 35% guard, and shields absorb once per event under "the common mitigation cap". That cap is never defined. Missing: the order of type resistance (60% cap), armor (65% cap), guard, temporary reduction and shield absorb. Also missing: whether the universal 25% guard counts as temporary reduction or frontal guard, and an overall floor on damage taken. The 65% armor cap is reachable: fully stacked armor with affixes and Veil gems is about 63% at level 100, more against lower-level enemies.

Evidence:
- `01-Game-Rules.md` line 35: "capped at 65 percent against equal-level ordinary attacks"
- `data/status_rules.csv` STATUS_RULE03: "60% total reduction cap; active frontal guard ... 70%"
- `13-Remaining-Systems-and-Content-Rules.md` line 13: "Every class can guard at 25% damage reduction"
- `35-Class-Builds-Buffs-and-Auras.md` line 134: "the common mitigation cap" (undefined).

Suggested fix: Write one ordered pipeline: raw, type resistance, armor, guard, temporary reduction, shield absorb, with a single overall floor. Define "the common mitigation cap".

### 14. No PvE crowd-control limits; "large boss" and mid tiers are undefined
Type: gap. Severity: minor.

What is wrong: Diminishing returns exist only in the PvP profile. `status_rules.csv` caps buffs, damage reduction and movement, but not repeated control. Ch41 bans "unlimited stun chains" without a number. Each ability carries its own boss clause instead ("boss immune to displacement", "bosses retain hard-control resistance", "Large bosses receive a 4% movement slow"). Nothing says how much resistance, whether repeated roots and staggers on ordinary enemies lose effect, what a "large" boss is, or whether mini-boss or named-elite tiers exist. Ordinary vs boss can be read from encounter data. Waking Roots already says it does not extend control.

Evidence:
- `01-Game-Rules.md` line 99: PvP "hard control has diminishing duration 100/50/25"
- `41-Combat-Challenge-and-Monster-Hunts.md` line 30: "does not ... create unlimited stun chains"
- `04-Classes-and-Abilities.md` line 119: "Large bosses receive a 4% movement slow instead"

Suggested fix: Add one PvE control rule to `status_rules.csv`: per-target diminishing returns on stagger and root, a boss resistance value, and an immunity list per tier. Define the encounter tiers (ordinary, elite or mini-boss, boss, large boss) in encounter data.

### 15. Companions are missing from the death rules
Type: gap. Severity: minor.

What is wrong: The PvE death policy does not cover companions. Nothing says whether active companions return with the owner at the gravesite, at what health, or what "helped after danger" means (who helps, when, at what health, what if the owner leaves). Scaling is already settled: companions "are not additional players" (`opening_build_encounters.json` line 63, ch25 line 42).

Evidence:
- `01-Game-Rules.md` line 79: "A downed companion can be helped after danger"
- `data/death_recovery_rules.csv` PVE_DEATH: no companion field.

Suggested fix: Add a companion line to PVE_DEATH. Example default: companions return with the owner at 25% health; a downed companion stands up where it fell after the owner is out of combat for N seconds. Optionally copy "companions do not count as players" into ch01's scaling paragraph.

### 16. Class switching is impossible during levels 1-40
Type: player experience. Severity: minor. Needs Tyler.

What is wrong: The expensive switch fee is Tyler-approved and not a hole. But Tyler left trainer locations open, and the data then put all seven trainers in Confluence (R03, levels 40-45). So a player cannot change class at all in the levels 1-40 build scope, only reset their tree. No canon line says that lock-in is intended.

Evidence:
- `data/class_trainers.csv`: TRAINER01-07 location R03.
- `data/regions.csv` R03 Confluence: level [40, 45].
- `13-Remaining-Systems-and-Content-Rules.md` line 39: "Confluence adds class-switch specialists"

Suggested fix: Either confirm the lock-in, or allow one free early switch (for example before level 10 at the first town) or place one trainer in R01 or R02. Keep the fee.

Question for Tyler: Should a new player be able to change class before level 40, or is the first choice locked until Confluence?

### 17. Defeat rules cite 15-30-minute cooldown abilities that do not exist
Type: gap. Severity: minor. Needs Tyler (only if a long-cooldown tier is wanted).

What is wrong: Ch43, the death rules, DEATH03 and DEATH10, ch54 POWER06 and POWER09, and ch55 OPEN_CLOCK all use 15-30-minute "long cooldown" abilities as examples. No ability in canon has one. Class techniques top out at 60 s, field actions at 180 s, consumables at 60 s. The only long player timer is home return (15 minutes, ch13 line 69). The rules stay valid as guards, but test DEATH03 (a 30-minute ability) cannot run against real content.

Evidence:
- `43-Defeat-and-World-Progression.md` line 13: "A thirty-minute ability used ten minutes before death"
- `data/death_recovery_rules.csv`: "solo-beatable without a 15–30-minute cooldown"
- `data/class_abilities.csv`: maximum cooldown 60 s.

Suggested fix: Change DEATH03 to use home return (die 5 minutes into its 15-minute cooldown, 10 minutes remain), or mark it as a test fixture.

Question for Tyler: Do you want any 15-30-minute "big moment" powers, or was that just a safety example?

### 18. Field techniques have no stated activation home, and batch techniques repeat the job queue
Type: gap. Severity: minor.

What is wrong: Ch13's bars can hold any learned technique, so the bars are one possible home. But `skill_utility_actions.csv` calls activation only "a deliberate field/tool action", and ch40 lists the techniques only on the Professions page. Nothing says bar, station card or tool belt. Separately, the five batch techniques (Matched Blanks, Paired Inscription, Facet Pair, Twin Vessels, Shared Simmer) state no time, output or quality gain over the ten-job queue.

Evidence:
- `37-General-Skill-Field-Techniques.md` line 30: Matched Blanks "Prepare two identical stock batches together"
- `01-Game-Rules.md` line 67: "Queue length is ten jobs"
- `13-Remaining-Systems-and-Content-Rules.md` line 13: bars "hold selected learned techniques or consumables"

Suggested fix: State where field techniques are triggered (suggest the station/object card from OQ 43, with bar slots allowed). Either say "together" means the batches run in parallel and save time, or give each batch technique an effect the queue cannot give.

### 19. Ch13's armor "supported fit" is undefined, and the melee vs ranged trade-off is unmeasured
Type: build plan. Severity: minor. Needs Tyler.

What is wrong: Ch13 says combat armor "uses the class's supported fit". No data defines a per-class fit. Ch25 and `items.csv` make armor class-universal (allowed_classes "all", armor 12 per piece). Equal base health is intended canon. Melee does get something back: only Warrior and Warden use shields (armor 10, 35% guard), and their kits carry mitigation. But nothing models time-to-kill or incoming damage at 3 m against 22 m, so the trade-off is untested.

Evidence:
- `13-Remaining-Systems-and-Content-Rules.md` line 29: "uses the class's supported fit"
- `data/items.csv` EQ_01_COAT..MANTLE: allowed_classes ["all"], armor 12.
- `data/weapon_profiles.csv`: bow, crossbow, staff range 22 vs melee 3.

Suggested fix: Delete "supported fit" from ch13 or define it. Add a 3 m vs 22 m time-to-kill check to the balance pass.

Question for Tyler: Should Warriors and Wardens be physically tougher than ranged classes, or stay equal and differ only in abilities and shields?

### 20. Ch13's "utility blades" for Ranger and Artificer do not exist
Type: data mismatch. Severity: minor.

What is wrong: Ch13 gives the Ranger "a close utility blade" and the Artificer "utility blades". The ch25 weapon table and `weapon_profiles.csv` (12 forms) have no such form, and `items.csv` has no item. Side tuning note: with the 15% off-hand rule, the Device Bracer (about 9) loses to the Crossbow (about 12), and focus plus focus (about 10.35) loses to the Staff (about 11.5). The off-hand pairing question is already OQ 27 (Q21). A Utility Blade would give the bracer its missing partner.

Evidence:
- `13-Remaining-Systems-and-Content-Rules.md` line 29: "Ranger bows, crossbows and a close utility blade"
- `data/weapon_profiles.csv`: 12 forms, no blade for these classes.
- `data/items.csv`: EQ_01_DEVICE_BRACER pow 9 vs EQ_01_CROSSBOW pow 11.

Suggested fix: Add a Utility Blade form with item rows, or remove it from ch13. Resolve together with OQ 27.

### 21. Three level-95 debuffs repeat weaker earlier abilities
Type: build plan. Severity: minor.

What is wrong: STATUS_RULE02 says identical debuffs do not stack. Unseaming Blow (Warrior L95) is fully outclassed by Armor Crack (L24): both reach 10% armor for 6 s at max rank, but Armor Crack also deals damage and is cheaper and faster. Clinging Remembrance (Wildcaller L95) overlaps Predator's Call (L20), and Frayed Pattern (Ninja L95) overlaps Marked Silence (L40); each only adds 1-2 seconds on one target. Stat labels are inconsistent ("outgoing damage", "damage", "outgoing direct damage"). Armor Crack and Marked Silence have no status rows, so stacking is undefined in data.

Evidence:
- `04-Classes-and-Abilities.md` line 19: Armor Crack "reduces the target armor by 10% for six seconds"
- `04` line 32: Unseaming Blow "reduce the target armor by 8% for 6 seconds"
- `data/status_rules.csv` STATUS_RULE02: "For identical debuffs, use the strongest"

Suggested fix: Give each L95 node its own effect, or make it upgrade, extend or spread the earlier debuff. Normalise stat labels. Add the missing status rows (see finding 3).

### 22. Gathered Courage (Warrior L55) costs more Resolve than it returns
Type: build plan. Severity: minor.

What is wrong: Gathered Courage costs 20 Resolve and gives +20% resource gain for 8 s (22% at rank 5). At 1.5 s cadence that is about 4 more Measured Blows at 12 Resolve, so 48-60 Resolve, and the buff returns about 10-13. Net loss of roughly 7-10 per cast. Block gains have no number yet and could narrow the gap. Values are labelled untested and sit past level 40, so this is a tuning flag.

Evidence:
- `04-Classes-and-Abilities.md` line 25: "increase resource gain ... by 20% ... resource 20"
- `55-First-Playable-Design-Completion.md` line 91: Measured Blow "gains 12 Resolve once"

Suggested fix: Make it free, add a flat refund (for example +25 Resolve now), or turn it into "next N techniques cost 50% less". Check every level-55 buff against its window and the GCD.

### 23. The 21 example builds are templated and miss class identity
Type: build plan. Severity: minor.

What is wrong: The 21 builds (3 per class) were stamped from one node pattern with only the class prefix swapped. Every Protection build puts M04 ("reduce incoming damage during that technique windup") on the level-1 basic. Every Exploration build puts M05 (+0.02 m melee) on the basic, even for ranged classes. Canon already calls these comparison baselines, not identity builds. The Ranger Protection build uses Pathsense (movement) because the Ranger has no defensive aura.

Evidence:
- `data/class_build_examples.csv` CL01_BUILD_PROTECTION: {"CL01_M04": "CL01_A01"}
- `class_build_examples` CL04_BUILD_PROTECTION: active_aura CL04_A22 (Pathsense).
- `04-Classes-and-Abilities.md` line 210: "comparison starting points, not promises of best balance"

Suggested fix: When the tree is tuned, re-pick improvement targets per class and add one identity build per class (for example Warrior guard-counter, Ranger mark-hunter, Artificer device-tempo).

### 24. Dead "duration per rank" text in the ability catalogue
Type: data mismatch. Severity: minor.

What is wrong: 106 rows of `class_abilities.csv` carry the clause "zero-coefficient techniques gain +0.25 seconds duration per rank". None of those rows is a zero-coefficient technique with more than one rank, so the clause never fires. Every ranked zero-coefficient row already uses the ch04 cooldown rule or the support magnitude rule. The leftover text is a third rule ch04 says not to use, and a code generator could pick it up.

Evidence:
- `04-Classes-and-Abilities.md` line 212: "improve cooldown by two percent per additional rank instead of inventing duration"
- `data/class_abilities.csv` rank_effect (106 rows): "+0.25 seconds duration per rank"

Suggested fix: Trim those strings to "+6% coefficient per rank after first", or "single rank" for signatures.

---

## Coverage note

Read fully: ch01, ch04, ch34, ch35, ch37, ch39, ch41, ch43; OPEN-QUESTIONS.md (1-46); studio/DECISION-LOG.md; docs/specs/rebuild STEP1-REVIEW.md and tyler-feedback.md.
Data checked fully with scripts: classes, class_abilities (all 168 rows), class_tree_nodes (196), class_point_progression, class_build_examples (21), ability_targeting, ability_execution_contracts, status_effects (38), status_rules, death_recovery_rules, weapon_profiles, class_trainers, opening_warrior_action_contracts, creature_attacks, xp_curves against main_quests, items (EQ_01 and EQ_10 weapons and armor).
Read in part: ch13 (lines 13, 29, 39, 69), ch25 (lines 8-30), ch55 (lines 80-100), ch54 power checks, ch60 bindings, class_level_book (samples), creatures and dungeons (grep), regions R01-R04, targeting_bindings.
Grep only: ch07, ch09, ch18, ch36, ch38, ch40, ch57, ch59, skill_utility_actions, HUD projections.
Not read: Skill-Book.html, class_interaction_contracts in full, PvP and economy chapters beyond the lines cited.
Already-known items not repeated: OQ 33 (level-55 self-buff targeting), OQ 16 (level-95 debuff motion), OQ 2 (mount affordability), OQ 27 (focus and bracer hands), OQ 37 (boss multipliers). OQ 11 (GCD) is included because its premise is wrong.
