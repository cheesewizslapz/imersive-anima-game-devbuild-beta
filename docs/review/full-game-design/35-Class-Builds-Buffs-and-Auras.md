# Class builds buffs and auras

Tyler requested buffs, auras and varied class building throughout levels one to one hundred, with rough starting balance that can be tested. All seven classes retain their original identities and gain four optional support techniques: two alternative auras, one active personal buff and one hostile debuff. Existing heals, fields, interrupts, movement and protection remain available.

## Progression and choice

Each class now has 24 techniques: seven free signatures and seventeen optional five-rank tree techniques. Six improvement nodes and five capstones remain. That offers 120 possible invested ranks against the existing 50 earned points at level one hundred. These are options across one class tree, not newly imposed subclasses. An available technique is not automatically learned until its point is spent. Free tree resets outside combat support experiments; the paid trainer still governs changing class.

The new support techniques unlock at levels 15, 45, 55 and 95. Level-one-to-one-hundred class records show their exact nodes alongside the other unlocks. Numerical values below are test baselines. Group support benefits the solo player and eligible active companions too.

## Status behavior

One learned class aura is selected at a time, with no upkeep and no forced periodic recast. Aura selection changes replace the old source. Initial friendly coverage is self plus eligible nearby party and active companions within twelve metres, with an eight-recipient tuning cap. Extra players are never required to complete content.

Identical aura statistics use the strongest source. Different effects can combine under explicit caps. Temporary damage, recovery, speed and mitigation caps, range exit, source death, refresh, dispel and class-switch behavior are defined in the [status rules](data/status_rules.csv). Repeated application never creates unlimited duration or charges. Cooldown recovery changes the rate of countdown rather than subtracting an unexplained number of seconds.

Tooltips show the actual changed numbers, timers and sources. No addon or memorized invisible trigger should be needed to understand a buff. Damage-over-time, healing and support still need useful-action credit, so standing safely and toggling an aura is not an XP farm.

## Warrior

Strength, deliberate commitment and protection. Resource: Resolve.

- Level 15, **Marchers Resolve** (aura): While selected, increase outgoing damage by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Nearward Cadence** (aura): While selected, reduce incoming direct damage by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Gathered Courage** (buff): For 8 seconds, increase resource gain from successful class actions by 20%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Unseaming Blow** (debuff): On a successful visible hit, reduce the target armor by 8% for 6 seconds. Cost 25; cooldown 24 seconds.

## Ninja

Precision, evasive motion and prepared openings. Resource: Focus.

- Level 15, **Still Thread** (aura): While selected, increase cooldown recovery rate by 3% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Veiled Company** (aura): While selected, reduce incoming ranged damage by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Borrowed Moment** (buff): For 8 seconds, increase outgoing damage after a successful dodge by 12%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Frayed Pattern** (debuff): On a successful visible hit, reduce the target outgoing direct damage by 8% for 6 seconds. Cost 25; cooldown 24 seconds.

## Anima Weaver

Directed Anima, layered control and readable spell shapes. Resource: Flow.

- Level 15, **Harmonic Flow** (aura): While selected, increase resource gain from successful class actions by 6% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Prism Accord** (aura): While selected, reduce incoming elemental damage by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Gathering Spectrum** (buff): For 8 seconds, increase direct spell damage by 12%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Pattern Unravel** (debuff): On a successful visible hit, reduce the target elemental resistance by 8% for 6 seconds. Cost 25; cooldown 24 seconds.

## Ranger

Range, terrain reading and deliberate monster hunting. Resource: Focus.

- Level 15, **Farwatch Rhythm** (aura): While selected, increase outgoing damage against this casters marked target by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Pathsense** (aura): While selected, increase movement speed by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Patient Release** (buff): For 8 seconds, increase next three aimed shot damage by 12%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Faltering Pursuit** (debuff): On a successful visible hit, reduce the target movement speed by 12% for 6 seconds. Large bosses receive a 4% movement slow instead. Cost 25; cooldown 24 seconds.

## Warden

Close protection, useful recovery and accountable force. Resource: Resolve.

- Level 15, **Held Promise** (aura): While selected, reduce incoming direct damage by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Kindled Vow** (aura): While selected, increase incoming healing by 5% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Hands Unshaken** (buff): For 8 seconds, increase outgoing healing and shielding by 12%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Weight of Witness** (debuff): On a successful visible hit, reduce the target outgoing direct damage by 8% for 6 seconds. Cost 25; cooldown 24 seconds.

## Wildcaller

Living terrain, patient control and renewal without transformation reversal. Resource: Bloom.

- Level 15, **Thaelun Breath** (aura): While selected, increase outgoing healing by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Living Margin** (aura): While selected, reduce harmful movement slow magnitude by 8% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Flourishing Interval** (buff): For 8 seconds, increase next three heal or thorn technique coefficients by 12%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Clinging Remembrance** (debuff): On a successful visible hit, reduce the target outgoing direct damage by 8% for 6 seconds. Cost 25; cooldown 24 seconds.

## Artificer

Prepared devices, repairs and precise network disruption. Resource: Charge.

- Level 15, **Linked Oscillation** (aura): While selected, increase cooldown recovery rate by 3% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 45, **Tempered Circuit** (aura): While selected, reduce incoming elemental damage by 4% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster. Cost 0; cooldown 0 seconds.
- Level 55, **Reserve Routing** (buff): For 8 seconds, increase device and direct technique damage by 12%. Expires after its stated charges where applicable. Cost 20; cooldown 35 seconds.
- Level 95, **Fault Exposure** (debuff): On a successful visible hit, reduce the target armor by 8% for 6 seconds. Cost 25; cooldown 24 seconds.

## References and application

Blizzard's [class-design overview](https://worldofwarcraft.blizzard.com/en-us/news/21366970/developer-watercooler-battle-for-azeroth-class-design-overview) emphasizes distinctive class utility outside damage, healing and mitigation. Its [combat-interface discussion](https://worldofwarcraft.blizzard.com/en-us/news/24235745/developer-insight-combat-for-everyone-in-midnight) explains the value of understandable triggers and reducing excessive buff tracking. These inform our distinct support options and visible status rules; our names, coefficients, point budget and effects are original design choices rather than copied Warcraft values.

RuneScape's [skill guide](https://www.runescape.com/game-guide/skills) describes training associated actions to earn skill XP and unlock capability. Our seventeen-skill list and class-level track retain Tyler's separate design. Profession training is not a hidden requirement for these combat buffs.

Full technique data is in [class abilities](data/class_abilities.csv), [status effects](data/status_effects.csv), [tree nodes](data/class_tree_nodes.csv) and the [interactive skill book](Skill-Book.html). Source references support design principles, not claims that any proposed numbers are balanced.

## Ability combinations and trigger contracts

Three starting interaction tests per class specify what really combines, when a benefit expires and what consumes it. They distinguish intentional combinations from unlisted damage bonuses. Next-action modifiers have an eight-second priming window; Last Brace and Patient Opening are triggered passives rather than extra buttons to spam. Resource costs commit once, and unused primes clear on class switch.

### Warrior

- **Iron Guard → Mountain Answer**: A successfully blocked heavy attack records a six-second opening. The next committed Mountain Answer consumes it for the stated twenty-five-percent increase. Light hits and empty guard do not grant it.
- **Armor Crack → Earthbreaker**: Armor Crack applies its stated ten-percent armor reduction for six seconds. Earthbreaker uses the resulting actual armor value; no separate hidden combo multiplier is added.
- **Aftershock → Earthbreaker**: Aftershock primes for eight seconds. The next committed Earthbreaker consumes the prime and schedules one visible second pulse after one second, with the Aftershock coefficient. Each action pays only its own listed cost.

### Ninja

- **Thread Knife → Twin Fang**: Thread Knife leaves a six-second personal mark. The next committed close strike against that same target consumes it for a ten-percent coefficient increase; it does not multiply both Twin Fang strikes repeatedly.
- **Patient Opening → Twin Fang**: A dodge that avoids a real incoming attack creates the stated three-second, twenty-percent next-strike bonus. The next committed damaging technique consumes it once; empty rolls cannot prime it.
- **Smoke Step → Quiet Breath**: Smoke Step breaks ordinary targeting briefly. Quiet Breath still needs two seconds without direct focus; use movement or cover to create that interval. No extra invulnerability is inferred.

### Anima Weaver

- **Shared Barrier → Anima Barrier**: Prime Shared Barrier for eight seconds, then create Anima Barrier. Extend half the newly generated shield to one eligible nearby ally, or retain the normal self barrier when no ally is selected. Do not copy an expired or overwritten shield.
- **Frost Thread → Convergence**: The three-second ordinary-target slow provides space for the two-second Convergence channel. Boss control resistance remains; the combination does not receive an unstated frost-damage multiplier.
- **Return to Flow → Ember Lance**: Complete the vulnerable one-second recovery to gain twenty-five Flow, then use the stated Ember Lance cost. Interrupted recovery grants nothing and does not consume the attack cooldown.

### Ranger

- **Marked Prey → Field Shot**: The mark lasts ten seconds or four committed aimed shots. Each qualified shot consumes one charge and gains the stated ten-percent damage; a missed shot still consumes its committed charge.
- **Snare Line → Piercing Volley**: Position up to three ordinary enemies in the readable line. The snare provides time, not automatic alignment. Solid cover still stops the volley and bosses retain hard-control resistance.
- **Sidestep Line → Field Shot**: After a completed sidestep, the next Field Shot started within three seconds has twenty-percent shorter windup. The shot still needs a valid target and normal recovery.

### Warden

- **Interpose → Shared Burden**: Shared Burden runs for six seconds with a personal absorption reserve capped at forty percent of the Wardens maximum health. Divert the stated quarter of protected incoming damage to that reserve. When exhausted, the diversion ends; it does not become unlimited health transfer.
- **Stalwart Reach → Interpose**: Prime for eight seconds. The next eligible protection action applies to the selected target and one second valid nearby target; never create two copies on the same actor.
- **Courage Bell → Sanctuary**: Courage Bell reduces fear-like control duration by thirty percent during its five-second window. Sanctuary separately provides its ground damage reduction. Neither removes a boss-required mechanic or grants total control immunity.

### Wildcaller

- **Root Snare → Waking Roots**: Waking Roots consumes one eligible existing snare pulse for its listed damage. It does not reset or extend the hard-control duration, including against a boss.
- **Shared Harvest → Seed of Return**: Shared Harvest primes for eight seconds. Seed of Return lasts ten seconds and triggers on one hit of at least five percent maximum health; its actual heal also gives half to the caster. The triggered heal cannot prime itself, and unused seed duration does not stack.
- **Spore Veil → Restoring Grove**: Use the veils enemy ranged-attack reduction to create room for the healing patch. Each keeps its actual boundary and duration; a creature outside the veil is not debuffed merely because an ally stands in the grove.

### Artificer

- **Deploy Sentry → Overdrive**: Overdrive increases the active device action speed by twenty percent within its eight-second window. The class still has only one sentry; expiry and recall end that device source.
- **Salvage Recall → Deploy Sentry**: Refund half of the actual paid deployment cost multiplied by remaining lifetime divided by original lifetime, clamped from zero to half the paid cost. Repeated recall packets cannot refund twice or generate free Charge.
- **Grounding Rod → Shelter Assembly**: Grounding Rod reduces elemental incoming damage in its live field; Shelter Assembly supplies its real shield. Apply the common mitigation cap and spend shield absorption once per incoming event.

Full [interaction records](data/class_interaction_contracts.csv) are also in the skill book. These are testable starting contracts, not a promise that one sequence is optimal.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
