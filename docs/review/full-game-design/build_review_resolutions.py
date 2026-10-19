"""Finish the latest review decisions inside the design package only."""
from pathlib import Path
import csv, json, math

R = Path(__file__).parent
D = R / 'data'

def load(name):
    return json.loads((D / (name + '.json')).read_text(encoding='utf-8'))

def save(name, rows):
    (D / (name + '.json')).write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding='utf-8')
    keys = list(dict.fromkeys(k for row in rows for k in row))
    with (D / (name + '.csv')).open('w', encoding='utf-8-sig', newline='') as f:
        writer = csv.DictWriter(f, fieldnames=keys)
        writer.writeheader()
        writer.writerows({k: json.dumps(v, ensure_ascii=False) if isinstance(v, (list, dict)) else v for k, v in row.items()} for row in rows)

def upsert(name, additions):
    old = load(name)
    ids = {row['id'] for row in additions}
    save(name, [row for row in old if row['id'] not in ids] + additions)

authority = 'User approved the direction; names, dialogue, route and numerical details are designer defaults for review and playtests.'
upsert('npcs', [
    dict(id='NPC_FLIGHT01', name='Talae Lorun', people='Elf', region='R05', role='Public aerie flightkeeper and riding instructor', goal='Make a new rider reliable enough for the households who depend on the island routes.', history='Once brought a loaded courier home through a storm and now teaches safe landing before speed.', relationships='Nimra directs travelers to her public service; Ishavel maintains the training route landing signals.', habit='Checks the mount first and the paperwork second; straightens a crooked wind pennant while listening.', authority=authority, postwar_state='The route is open. Today we are carrying roof fittings, not soldiers.'),
    dict(id='NPC_FLIGHT02', name='Ishavel Rin', people='Elf', region='R05', role='Island household courier and landing steward', goal='Keep small inhabited aeries connected without disturbing the nearby roosts.', history='Grew up between a public landing and a rain-fed garden, repairing basket straps before learning to ride.', relationships='Coordinates with Talae; borrows ordinary repair parts from the elven service court.', habit='Leaves one empty basket beside the landing so arrivals can set down a load before greeting anyone.', authority=authority, postwar_state='My neighbors are arguing over the supper again. A welcome sort of trouble.')
])

vendor = dict(id='VENDOR_FLIGHT_ELVEN', name='Talae\'s canopy aerie', actor='NPC_FLIGHT01', region='R05', stock_group='First-flight training and willing flying mounts', bands=[], restock='Permanent qualified purchase, no random rotation', rare_stock='None', buy_rate=.25, sell_rate=1, buyback_slots=10, buyback_minutes=60, access='Public to all seven peoples at level 65; no faction rank or Asgard visit required.', buyback_persistence='Use the existing sixty-minute persistent buyback rule for eligible ordinary sales.', quest_stock_rule='Show the flying mount before qualification with explicit unmet requirements; no payment is taken until all checks pass.')
upsert('vendors', [vendor])
stock = [row for row in load('vendor_stock') if row['id'] != 'VENDOR26_MOUNT07']
flight_stock = dict(id='VENDOR_FLIGHT_ELVEN_MOUNT07', vendor=vendor['id'], item='MOUNT07', price_copper=600000, stock='Permanent first-flight purchase path', required_item=None, required_count=0, requirement='Level 65, QFLY03 complete, Safe Flight training and substantial payment; no Champion requirement. License and mount may be bought together atomically.', acquisition_rule='MOUNT_ACQUIRE_FIRST_FLIGHT')
save('vendor_stock', [row for row in stock if row['id'] != flight_stock['id']] + [flight_stock])
licenses = load('licenses')
for row in licenses:
    if row['id'] == 'LICENSE_FLIGHT':
        row.update(trainer='NPC_FLIGHT01', quest='QFLY03', region='R05', effect='After island-to-island qualification at level 65, pay for Safe Flight training and the first willing Eshavorn. Public relay reaches the training aerie before ownership. Flight movement model remains a separate feel-test decision.')
save('licenses', licenses)
rules = load('mount_acquisition_rules')
for row in rules:
    row['quest_status'] = 'Detailed service quest authored in chapter 42; exact gold values remain test defaults.'
    row['quest_id'] = 'QRIDE01' if row['id'] == 'MOUNT_ACQUIRE_FIRST' else 'QFLY03'
    if row['id'] == 'MOUNT_ACQUIRE_FIRST_FLIGHT':
        row.update(vendor_id=vendor['id'], region='R05', prerequisite_quests=['QFLY01', 'QFLY02', 'QFLY03'], loan_grants_ownership=False, transaction='Validate level 65, personal QFLY03 completion, character license eligibility, funds, revision and account collection. Atomically deduct the displayed license-plus-mount total and grant each missing entitlement once; owned mount accounts pay only missing character training. A retry with the same purchase ID returns the original receipt.')
save('mount_acquisition_rules', rules)
for name in ['items', 'mounts']:
    rows = load(name)
    for row in rows:
        if row['id'] == 'MOUNT07':
            row['first_purchase_vendor'] = vendor['id']
            row['qualification_quest'] = 'QFLY03'
            if name == 'items':
                row['source'] = 'Elven public aerie first-flight purchase; Asgard faction counter is an alternate collection source.'
    save(name, rows)
shops = load('shop_experiences')
for row in shops:
    if row['vendor'] == 'VENDOR26':
        row['stock_rows'] = sum(s['vendor'] == row['vendor'] for s in load('vendor_stock'))
save('shop_experiences', shops)
upsert('shop_experiences', [dict(id='SHOP_VENDOR_FLIGHT_ELVEN', vendor=vendor['id'], actor='NPC_FLIGHT01', purpose='Teach safe travel, then sell a qualified willing mount without concealing the total cost.', display='Show level, three quest steps, license cost, mount cost, combined total and existing ownership independently.', example_item='MOUNT07', stock_rows=1, greeting='You can visit the islands before you own wings. Riding them yourself is another promise.', ordinary_life='A householder collects repaired straps while a willing mount waits under the canopy.', after_route_repair='Remember the completed supervised delivery; retain permanent qualification even if the player saves for the purchase later.', service_access='Public lift terminal and relay ticket reach the first aerie; a service clerk covers ordinary transactions during rest.', unavailable='Explain missing level, qualification or money; never require Champion or an Asgard visit.')])

quests = [
    dict(id='QRIDE01', name='A Road Shared', level=20, actor='NPC322', region='R01', prerequisites=[], main_gate=False, skill_gate=None, purpose='Qualify for a first ground mount through care, controlled handling and a short practical delivery.', reward_flag='ground_qualified', purchase_rule='MOUNT_ACQUIRE_FIRST'),
    dict(id='QRIDE02', name='Steady at Speed', level=45, actor='NPC322', region='R01', prerequisites=['QRIDE01'], main_gate=False, skill_gate=None, purpose='Teach faster ground handling with a safe braking and turning route.', reward_flag='advanced_handling_qualified', purchase_rule='LICENSE_ADVANCED'),
    dict(id='QFLY01', name='Where the Canopy Ends', level=65, actor='NPC_FLIGHT01', region='R05', prerequisites=[], main_gate=False, skill_gate=None, purpose='Meet the people living on the islands and reach training without already owning a flyer.', reward_flag='aerie_introduction_complete', purchase_rule=None),
    dict(id='QFLY02', name='A Willing Pair of Wings', level=65, actor='NPC_FLIGHT01', region='R05', prerequisites=['QFLY01'], main_gate=False, skill_gate=None, purpose='Learn takeoff, controlled travel, approach and safe landing on a supervised loaned mount.', reward_flag='flight_basics_complete', purchase_rule=None),
    dict(id='QFLY03', name='Between Living Shores', level=65, actor='NPC_FLIGHT02', region='R05', prerequisites=['QFLY02'], main_gate=False, skill_gate=None, purpose='Deliver household supplies between inhabited island landings and earn first-flight purchase eligibility.', reward_flag='flight_qualified', purchase_rule='MOUNT_ACQUIRE_FIRST_FLIGHT')
]
save('riding_quests', quests)
steps = {
 'QRIDE01': [
  ('Meet Nalo at the public stable', 'NPC322', 'Read the separate quest, training and mount costs before agreeing; no gold is taken.', 'Nalo: A saddle is easy to sell. A safe rider takes a little longer.'),
  ('Prepare a willing Varushi', 'NPC322', 'Check straps and offer supplied feed; Beastkeeping may add context but no level is required.', 'Nalo: Let it see your hand before you touch the fastening.'),
  ('Walk, turn and stop on the practice path', 'NPC322', 'Use a loaned mount, confirm a stop at the marked crossing and return safely; no racing timer.', 'Nalo: A clean stop matters more than a quick start.'),
  ('Return a small stable delivery', 'NPC322', 'Deliver and return; commit ground_qualified once. Quest gives eligibility, not a free mount.', 'Nalo: You have earned the offer. Come back when the price suits your purse.')],
 'QRIDE02': [
  ('Review advanced handling', 'NPC322', 'Show level 45 and the training price; public routes remain usable without this service.', 'Nalo: More speed means deciding sooner.'),
  ('Practice turns and braking', 'NPC322', 'Use the marked safe ground route with a loan if necessary; no damage to the animal or fee on a failed exercise.', 'Nalo: Settle the turn before you ask for speed.'),
  ('Finish the circuit and purchase training', 'NPC322', 'Set the qualification flag; Advanced Handling takes effect only after the displayed training payment commits.', 'Nalo: That is control. The license can wait if the coin must.')],
 'QFLY01': [
  ('Visit the elven public lift terminal', 'NPC_FLIGHT01', 'Level 65 public service; Nimra may introduce it, but archive completion and reputation are not prerequisites.', 'Talae: Those lights belong to kitchens as well as landing crews.'),
  ('Take the public relay to Silver Thread Pool', 'NPC_FLIGHT01', 'Quest-provided passage to ISLAND_12 requires no owned mount, flight license or expensive ticket.', 'Talae: Watch the falls on the way up. The air changes beside them.'),
  ('Meet Ishavel and the aerie household', 'NPC_FLIGHT02', 'Carry one supplied basket from landing to covered work porch; see meals, rain collectors and roof repairs.', 'Ishavel: Put it beside the empty basket. You can admire the view after your arms stop shaking.'),
  ('Prepare a willing Eshavorn', 'NPC_FLIGHT01', 'Observe its cue, check supplied harness and accept the supervised loan; no capture or hunting gate.', 'Talae: It is agreeing to carry you. Pay attention when it asks for room.')],
 'QFLY02': [
  ('Read the departure flags', 'NPC_FLIGHT01', 'Identify the open approach and landing shelf; practice in predictable weather without a stopwatch.', 'Talae: Choose where you will land before leaving the ground.'),
  ('Take off and settle on the near shelf', 'NPC_FLIGHT01', 'Local teaching space on ISLAND_12, final offset verified during blockout; show current bindings.', 'Talae: Easy. Give it space to settle.'),
  ('Make a short return approach', 'NPC_FLIGHT01', 'Align with visible pennants, reduce speed and land; teach the installed movement model without prescribing momentum or hover yet.', 'Talae: Look through the approach, not straight down at your feet.'),
  ('Demonstrate a safe abort', 'NPC_FLIGHT01', 'Return to the previous landing when a clear signal closes the approach; training rescue restores this exercise without a fee.', 'Talae: Turning back safely is part of knowing how to fly.')],
 'QFLY03': [
  ('Load supplies for the island households', 'NPC_FLIGHT02', 'Accept quest-supplied roof ties and flow seals; show three route stops and nearby wild-roost avoidance.', 'Ishavel: Roof ties for the first stop. Seals for the second. Neither household needs a hero arriving through the wall.'),
  ('Fly from Silver Thread Pool to A Measure of Storm', 'NPC_FLIGHT02', 'Follow ROUTE_FLIGHT01 to ISLAND_19; land and hand over the roof ties once.', 'Ishavel: They saw your approach. You have made someone put the kettle on.'),
  ('Continue to Surveyors Error', 'NPC_FLIGHT02', 'Follow ROUTE_FLIGHT02 to ISLAND_13, deliver seals and record a wind-marker correction; keep clear of the wild drake shelf.', 'Ishavel: The drakes keep their distance when we keep ours.'),
  ('Return to the aerie and qualify', 'NPC_FLIGHT01', 'ROUTE_FLIGHT03 returns to ISLAND_12. Release the loan, commit flight_qualified and show the paid purchase. Preserve qualification if funds are short.', 'Talae: You have carried something people needed, and brought both of you home. Now we can talk about your own mount.')]
}
stages = []
for q in quests:
    for i, (objective, actor, completion, line) in enumerate(steps[q['id']], 1):
        stages.append(dict(id=f"{q['id']}_S{i:02}", quest=q['id'], order=i, objective=objective, actor=actor, completion=completion, line=line, checkpoint=f"{q['id']}_S{i:02}_complete", retry='Retain completed deliveries and earlier lessons; loaned practice failures return to the last safe lesson landing. Ordinary combat death uses the gravesite rule.', group='Personal qualification; optional friends do not bypass the required handling actions.', loan_grants_ownership=False, authority=authority))
save('riding_quest_stages', stages)

islands = {row['id']: row for row in load('islands')}
landings = []
for iid, use, ecology in [
 ('ISLAND_12', 'Training aerie, covered household porch and public relay landing beside the existing pool activity.', 'Rain-fed garden and a small willing-mount shelter. Keep the existing pool and its investigation accessible.'),
 ('ISLAND_19', 'Wind-marker household and the supervised route\'s first delivery landing.', 'Roof work and weather observation support the existing storm-measure activity; no compulsory storm damage during lessons.'),
 ('ISLAND_13', 'Repair porch and second delivery landing beside the existing survey activity.', 'A separate wild-drake resting shelf is visible from the public approach; signs and route spacing teach respectful passage.')]:
    src = islands[iid]
    landings.append(dict(id='LANDING_'+iid, island=iid, name=src['name']+' aerie', source_anchor=dict(x=src['x'], y=src['y'], z=src['z']), use=use, ecology=ecology, local_landing_transform=None, collision_verified=False, placement_rule='Small new inhabited pocket at the existing island anchor; survey local surface and preserve original adventure. Do not move island geometry, Anima links or waterfall receivers.'))
save('flight_training_landings', landings)
routes = []
for i, (a,b) in enumerate([('ISLAND_12','ISLAND_19'), ('ISLAND_19','ISLAND_13'), ('ISLAND_13','ISLAND_12')], 1):
    aa,bb = islands[a],islands[b]
    routes.append(dict(id=f'ROUTE_FLIGHT{i:02}', start=a, end=b, horizontal_metres=round(math.hypot(aa['x']-bb['x'], aa['z']-bb['z'])), height_change_metres=round(bb['y']-aa['y']), type='New authored supervised flight corridor; not an installed vine or Anima link.', navigation_verified=False, purpose=['First household delivery','Second household delivery','Return and qualification'][i-1], reveal_rule='Local route markers reveal these known destinations only; no Asgard fly-through or endgame-island reward.', safety='Predictable practice weather; abort to a visible safe landing, no forced hostile drake battle.'))
save('flight_training_routes', routes)

death = [dict(id='PVE_DEATH', authority='User approved gravesites, retained physical body and equipment, 25% health, cleared active advantages and continuing cooldowns; reasonable difficulty.', respawn_health_fraction=.25, corpse_retrieval=False, retain_inventory=True, retain_equipment=True, retain_xp=True, currency_loss=0, repair_bill=0, active_beneficial_effects='Remove active buffs, food/drink bonuses, toggled auras, temporary shields, summoned combat effects and unconsumed combo advantages owned by the defeated character.', passive_effects='Retain learned tree nodes, equipment stats, socket choices and permanent race traits. Defeat clears active effects, not the character build.', cooldowns='Persist original server-ready timestamps. Death, reconnect and resurrection neither reset an existing cooldown to its full duration nor finish it early.', grave_choice='Select the nearest eligible safe gravesite by traversable return distance in the same world/instance layer. Exclude sealed routes, hostile platforms, unreachable islands and paths needing a mount the character cannot use. Break ties by stable ID.', recovery='Respawn outside combat at 25% maximum health. Draft: after eight safe seconds, ordinary rest heals ten percent maximum health per second. Attacking or taking damage interrupts rest. No food/profession/payment gate.', resource_recovery='Use the class\'s ordinary out-of-combat resource rules. Resource-building classes start at their normal idle value; long-cooldown resources receive no special death refund.', aura_reactivation='Do not automatically restore an old toggle or recast a buff on respawn. Player activates available abilities again; a newly valid nearby ally effect may apply normally.', temporary_detriments='Clear combat-only harmful effects and threat on physical relocation; permanent quest/world states remain.', encounter_reset='When the last active participant leaves or is defeated, reset the active encounter and temporary enemy damage. Preserve completed rescues, delivered quest objects, secured passages and committed rewards.', difficulty='Every main boss must remain solo-beatable without a 15–30-minute cooldown. Long cooldowns provide an advantage, not a mandatory retry wait.', pvp_scope='PvE recovery only; the approved PvP three-individual-item selection and killcam remain governed separately.')]
save('death_recovery_rules', death)
graves = []
for row in load('regions'):
    graves.append(dict(id='GRAVE_'+row['id'], region=row['id'], anchor=row['id'], name=row['name']+' waygrave', type='Regional candidate', exact_transform=None, collision_verified=False, respawn_health_fraction=.25, purpose='At least one safe regional return option; add further sites where a measured run exceeds the target.', return_target='Draft: 30–90 seconds to an ordinary failed fight, at most about two minutes for a remote optional threat. Measured from normal movement, not a mandatory purchased mount.', placement='Outside attack, aggro, water, falling and construction hazards; accessible to a novice without profession shortcuts. Installed coordinates are not claimed.', map_rule='Reveal the used grave and local return route only; do not disclose the whole map.'))
for row in load('dungeons'):
    graves.append(dict(id='GRAVE_'+row['id'], dungeon=row['id'], anchor=row['id'], name=row['name']+' sheltered waygrave', type='Instance candidate', exact_transform=None, collision_verified=False, respawn_health_fraction=.25, purpose='Use a physically placed safe memorial in the instance. Entrance is fallback; secured inner memorials shorten return once their passage is open.', return_target='Draft: 20–60 seconds to the active encounter; tune after blockout.', placement='Outside boss aggro and beyond any reset barrier; route remains open after player defeat.', map_rule='Preserve instance and quest progress; use the nearest eligible memorial on the accessible route.'))
save('gravesite_candidates', graves)

scaling = []
for row in load('regions'):
    scaling.append(dict(id='LEVELS_'+row['id'], region=row['id'], band=row['level'], policy='Authored regional levels; no automatic world-wide level matching.', ordinary_population='Each spawn archetype has an explicit level inside the region\'s band. Higher-level marked territories have their own advertised level; entering the region does not reroll enemies to the player.', revisit='Outleveled ordinary encounters stay weaker. Improved performance comes from player progression, builds and learned patterns.', group='Use the existing participant-count scaling at encounter start; do not replace the creature\'s level with the highest party member mid-fight.', story='Keep the existing supported story encounter range. Once an attempt starts, freeze level and participant scaling until the attempt ends.', reward='Use existing below-level XP adjustments and level-appropriate loot; harder optional variants declare their own reward band.', authority='User confirmed this regional progression was already intended. Numerical encounter tuning remains a playtest default.'))
save('world_level_policy', scaling)

cases = [
 ('DEATH01','Die with full bags and equipped enhancements','All item instances, socket choices and currency survive; health is 25% and no corpse recovery task appears.'),
 ('DEATH02','Die with an aura, meal and unspent combo proc','Temporary benefits disappear, passive build remains, no automatic aura restart occurs.'),
 ('DEATH03','Die ten minutes into a thirty-minute cooldown','Twenty minutes remain at death; recovery does not restart thirty minutes or grant readiness.'),
 ('DEATH04','Reconnect during cooldown and after a pending death','One death transaction is restored with the original cooldown deadlines and same inventory revision.'),
 ('DEATH05','Closest straight-line grave is across an impassable valley','Select the nearest traversably reachable eligible site, not an unreachable Euclidean candidate.'),
 ('DEATH06','Die on an island before owning flight','Use an eligible public-relay-connected grave and return route; never require the mount being unlocked.'),
 ('DEATH07','Die while allies still fight a boss','No duplicate loot, free boss-health reset or automatic teleport back into combat. Remaining allies continue the attempt.'),
 ('DEATH08','Whole party fails after rescuing a worker','Reset active hostile encounter, preserve the rescued person and opened escape route.'),
 ('DEATH09','Rest at a grave with no consumables and no healer','Ordinary safe recovery restores fight readiness; no potion or crafting gate.'),
 ('DEATH10','Main boss is retried with long cooldowns unavailable','Each class has a viable ordinary-gear route without waiting 15–30 minutes.'),
 ('FLIGHT01','Accept QFLY01 with no flyer or license','Public relay and loan provide the entire route without circular prerequisites.'),
 ('FLIGHT02','Complete all lessons with insufficient money','Qualification persists, ownership stays false and purchase shows the exact missing amount.'),
 ('FLIGHT03','Repeat purchase request after a connection loss','Same transaction returns one receipt, one deduction and one entitlement grant.'),
 ('FLIGHT04','Start training with two companions','Training instructor is not a third combat companion; helpers regroup using supported public travel.'),
 ('FLIGHT05','Fly the lesson route at level 65','No Asgard story requirement, forced hunt, high profession level or MQ20 island access.'),
 ('FLIGHT06','Abandon or relog during a lesson','Personal completed stages persist; loan ends safely at a landing and never becomes collection ownership.'),
 ('LEVEL01','Return to an early region after reaching level 80','Ordinary authored enemy levels remain fixed and feel easier.'),
 ('LEVEL02','A higher-level friend joins an active encounter','Do not rescale mid-hit; join and scale using existing checkpoint/attempt rules.'),
 ('LEVEL03','Replay a harder optional dungeon variant','Explicit difficulty and reward preview apply; no silent level change to the ordinary world.')
]
save('review_resolution_acceptance', [dict(id=i, setup=s, expected=e, execution='Design acceptance case; runtime execution awaits an approved build.') for i,s,e in cases])
save('review_runtime_contracts', [
 dict(id='MODEL_DEATH_RECOVERY', owner='character', fields={'death_event_id':'uuid', 'character_revision':'int>=0', 'world_instance_id':'uuid', 'grave_id':'catalog(gravesite_candidates)', 'respawn_transform':'surveyed Transform3D', 'health_fraction':'float=0.25 on spawn', 'cooldown_deadlines':'map(ability_id, server_timestamp)', 'cleared_status_instances':'uuid[]', 'committed_reward_receipts':'uuid[]'}, authority='Combat authority emits one resolved defeat event; UI cannot request inventory loss or create respawn rewards.', persistence='Commit death, status removals and relocation atomically; duplicate events return the same recovery record.', existing_ui=['health bar','action bar cooldowns','aura/status display','Map','system feedback']),
 dict(id='MODEL_RIDING_QUALIFICATION', owner='character', fields={'quest_id':'catalog(riding_quests)', 'completed_stage_ids':'set(catalog(riding_quest_stages))', 'qualification_flags':'set(string)', 'license_ids':'set(catalog(licenses))', 'revision':'int>=0'}, authority='Server observes actual handling and deliveries; the client can request interaction but cannot grant a completed stage.', persistence='Retain completed lessons after abandon, reconnect or insufficient funds; no repeat XP for the same completed stage.', existing_ui=['Quest Log','Map','mount collection']),
 dict(id='MODEL_TRAINING_LOAN', owner='character in lesson instance', fields={'loan_id':'uuid', 'mount_catalog_id':'MOUNT07 or MOUNT08', 'lesson_stage_id':'catalog(riding_quest_stages)', 'last_safe_landing':'surveyed Transform3D', 'active':'bool', 'grants_collection_ownership':'false'}, authority='Flightkeeper service issues a temporary mount entity usable only for the active lesson; no bag item is awarded.', persistence='On disconnect or abandon settle the character at the safe landing before releasing the loan. A resumed lesson issues at most one active loan.', existing_ui=['current mount controls','Quest Log','existing interaction prompt']),
 dict(id='COMMAND_QUALIFIED_MOUNT_PURCHASE', owner='existing vendor service', fields={'request_id':'uuid idempotency key', 'character_id':'uuid', 'expected_revision':'int>=0', 'vendor_id':'catalog(vendors)', 'mount_id':'catalog(mounts)', 'displayed_quote_id':'server-issued quote'}, authority='Validate nearby vendor, level, personal completed quest, required training, current price, funds and collection. Determine missing entitlements and commit one deduction plus one receipt.', persistence='On stale quote show revised total before accepting; on reconnect query the original receipt. Never consume money for a duplicate account-owned mount.', existing_ui=['current vendor window','mount collection','currency display','system feedback'])
])

# Reconcile retained prose so an old checkpoint shorthand cannot override the
# newly approved physical grave recovery. Source snapshots remain historical.
for filename, old_text, new_text in [
 ('17-Launch-Scope-and-Implementation-Order.md', 'standard mode uses ordinary PvE checkpoint recovery.', 'standard mode uses physical gravesite recovery at 25% health under chapter 43.'),
 ('09-Encounters-and-Loot.md', 'Failure returns to the current phase checkpoint, not a dead village.', 'Defeat respawns at the nearest eligible physical gravesite at 25% health. Return along the safe route; the secured phase and rescued village remain complete.'),
 ('09-Encounters-and-Loot.md', 'Death is irreversible in this chapter:', 'Ashkarath\'s death is irreversible in this chapter:')
]:
    p=R/filename
    p.write_text(p.read_text(encoding='utf-8').replace(old_text,new_text), encoding='utf-8')

travel = R/'26-Travel-Services-and-Ownership.md'
t = travel.read_text(encoding='utf-8').split('## First personal flight at sixty-five')[0]
t += '''## First personal flight at sixty-five

The elven hub now hosts the first-flight service. Talae Lorun operates its public aerie; Nimra can introduce it without being an archive prerequisite. Nalo retains ground services. Public relay reaches Silver Thread Pool before personal flight, and a supervised loan supports the training. Three service quests visit inhabited landings at Silver Thread Pool, A Measure of Storm and Surveyors Error. Completing them qualifies the purchase; the player still pays substantial saved money. The draft license and mount prices remain 100 and 60 gold, shown separately and together, and remain subject to economy playtests. Asgard stays at its existing level-74-to-79 first main visit. See [the complete island questline](42-Riding-and-First-Flight.md).
'''
travel.write_text(t, encoding='utf-8')
rules_path = R/'01-Game-Rules.md'
t = rules_path.read_text(encoding='utf-8')
old = 'PvE defeat respawns at the latest safe checkpoint with no XP, currency, gear, skill or durability loss. A solo player may recover at the entrance or retry the last checkpoint.'
new = 'PvE defeat physically respawns the character at the nearest eligible safe gravesite with 25% health, intact gear/items and no XP, currency, skill or durability loss. Active buffs, auras and temporary combat advantages clear; passive build choices remain. Original cooldown deadlines keep counting down. Safe ordinary rest supports recovery, and the accessible route back must remain reasonable. There is no corpse run. See chapter 43 for grave selection, instance failure and repeat-attempt contracts.'
assert old in t or new in t
t = t.replace(old, new)
rules_path.write_text(t, encoding='utf-8')

chapter = '''# Riding and first flight

This completes the approved mount direction as a concrete service questline. Ground riding opens at 20, faster ground riding at 45 and personal flight at 65. The first ground mount and first flying mount each require qualification and a substantial paid purchase. First flight returns to the elven hub; Asgard's main arrival stays at 74–79. Authored names, dialogue, route details and numerical prices are design defaults, not additional decisions demanded from Tyler.

## First ground mount

Nalo's A Road Shared begins at level 20. Prepare a willing Varushi, check the supplied harness, practice starting, turning and stopping, and take a short delivery out and back. The animal is a supervised loan. Qualification persists even if the player needs to save longer. The existing 12-gold training and 18-gold mount prices are initial economy values. Neither a Beastkeeping level nor a faction rank is required.

At 45, Steady at Speed teaches turning and braking before Advanced Handling is purchased. Show its existing draft 80-gold price before the exercise. Faster travel improves a route the player has already learned; it does not remove exploration or open mandatory new main-story gates.

## A real island community

The elven public terminal leads to Talae's flight service. Nimra may introduce the player, but archive revelations and reputation do not gate lessons. Public sky relay reaches the first aerie without personal flying. The training islands are existing installed objects; new inhabited pockets fit around their current activities. There are roof repairs, household baskets, rain collectors, covered porches, landing pennants and willing-mount shelter. Wild drakes keep a separate resting shelf. They are local wildlife, not Salarn's divine dragon or an automatic capture objective.

1. **Where the Canopy Ends:** take the public relay to Silver Thread Pool, meet Ishavel's household, help set down a supplied basket and prepare a willing Eshavorn with Talae.
2. **A Willing Pair of Wings:** use a supervised loan to learn departure signals, takeoff, approach, landing and choosing a safe abort. The exercise teaches the eventual controls; it does not settle steady versus momentum flight by accident.
3. **Between Living Shores:** carry supplied household materials from Silver Thread Pool to A Measure of Storm, onward to Surveyors Error, then home. Deliver roof ties and flow seals; observe a roost at a respectful distance. This is useful travel rather than a compulsory race or monster hunt.

The final return unlocks purchase eligibility. Display training and mount costs before confirmation; the draft total is 160 gold. An account-owned Eshavorn removes a duplicate mount purchase, not a character's personal level, qualification or license. Purchases validate and commit once. A loan never grants collection ownership. Insufficient funds preserve the completed quest.

## Access, retries and geography

The three routes are new design corridors, not installed vines or verified flight navigation. The source island XYZ, thirty natural links and waterfall receiver positions remain untouched. Local landing transforms require surface survey during blockout. No victory-only island is used, and the trip does not reveal Asgard early.

Practice uses predictable weather, readable pennants, safe recovery and no entry fee on failure. Completed deliveries and prior lessons persist. A practice abort returns to the last safe lesson landing; genuine combat defeat follows the normal gravesite rules. Friends may accompany the trip, but each rider performs their own qualification. Two active companions remain the limit; the instructor is a service actor. Public passage supports helper regrouping and any character who has yet to buy a flyer.

## Data and existing interface

Use the current Quest Log for offers and personal stage flags, Map for discovered terminals and route markers, mount collection for qualification/ownership/license, and vendor interaction for the paid transaction. Keep the existing HUD. No new currency, compulsory skill or parallel flight level is added.

- [Five service quests](data/riding_quests.csv) and [nineteen concrete stages with dialogue](data/riding_quest_stages.csv).
- [Three inhabited landing briefs](data/flight_training_landings.csv) and [three source-position route segments](data/flight_training_routes.csv).
- [Purchase rules](data/mount_acquisition_rules.csv), [license records](data/licenses.csv), and [acceptance cases](data/review_resolution_acceptance.csv).
- [Typed recovery, riding qualification, loan and purchase contracts](data/review_runtime_contracts.csv) bind these additions to existing windows and authoritative state.

## Reference use

Blizzard's [Dragonflight introduction](https://worldofwarcraft.blizzard.com/en-gb/news/23921901) provides an example of teaching world interaction and travel through play. Its [Major Factions overview](https://worldofwarcraft.blizzard.com/en-us/news/23823105) connects exploration, deliveries, craft and optional flying activities to lived-in communities. These are dated reference examples. Our level 65, substantial payment, three island households, public relay and qualification rules come from this project's decisions and authored design, not a claim to reproduce current WoW unlocks.
'''
(R/'42-Riding-and-First-Flight.md').write_text(chapter, encoding='utf-8')

chapter = '''# Defeat, gravesites and regional progression

Tyler approved physical respawn at the nearest gravesite, keeping the body, gear and items, at 25% health. Active combat advantages clear and cooldowns keep counting down. He also specified that the result must not be excessively difficult. Fixed regional progression was already intended and is preserved, not presented as a new decision.

## A failed attempt

Commit defeat once, preserve item-instance identities and account for any already committed reward. Remove temporary buffs, meals/drinks, active auras, shields, summons and unspent combo opportunities associated with the defeated character. Equipment attributes, gem choices, learned abilities and passive tree investments remain. There is no repair charge, item loss, corpse retrieval task or XP penalty in PvE. The separate approved PvP item-selection and killcam rules continue to govern PvP.

Choose a safe physical grave on the reachable return route and spawn at 25% maximum health. Nearby means traversable distance in the same world/instance layer, not the shortest line through a cliff. Exclude hazards, sealed story routes and access needing a mount or skill the player lacks. A still-undiscovered but eligible local grave may be used; reveal it locally, not the rest of the world. No spectral body run is added.

The player can heal using ordinary safe rest. Starting tuning: eight seconds without combat, then ten percent maximum health per second. These values are test defaults. No food, healer, Alchemy level or gold is required. Ordinary class resource recovery applies. Reapply available buffs and toggle an aura deliberately; do not silently restore the previous active combat state. Fresh valid effects from a living ally may apply normally.

Cooldowns use original server-ready timestamps. A thirty-minute ability used ten minutes before death has twenty minutes left at death. Respawning and reconnecting neither restart its full thirty minutes nor clear the remainder. Long abilities create an advantage, while every required boss remains solo-beatable with the regular kit. Defeat must never imply a compulsory half-hour wait.

## Return and encounter persistence

Plan ordinary return runs around 30–90 seconds, remote optional threats around at most two minutes, and instance returns around 20–60 seconds. These are blockout targets, not measured claims. Spread extra graves where real terrain exceeds the target. Grave exits must have no waiting enemy, lethal fall or mandatory bought shortcut. Safe grave space cannot be used as a ranged attack bunker.

An instance contains physical sheltered memorials at the entrance and secured inner routes. Choose the nearest eligible one; do not replace this with a free instant boss retry. Remaining allies can continue an active attempt. On a wipe or full retreat, reset the failed encounter's temporary damage and enemies while preserving rescued people, completed evidence, opened passages and committed deliveries. Boss participants and encounter scaling freeze for the attempt under existing group rules. A combat re-entry never duplicates a boss reward.

Public relays provide a route to island lesson areas before personal flight. A training abort uses its lesson safety recovery; ordinary combat death uses a supported grave with a public route back. Underwater and highland graves need supported air/shelter and an exit usable by every class. Final placements are survey work; [twenty-three candidate briefs](data/gravesite_candidates.csv) specify eleven regional and twelve dungeon requirements without fabricating installed positions.

## World levels

Ordinary regions retain their authored level bands and explicit creature levels. Early wilderness threats can be encountered before the player can defeat them and overcome on return. Outleveled ordinary enemies remain easier. Do not silently increase all wildlife to match the character, or change level halfway through a fight. Higher-level threat territories show their risk and have a bypass.

Preserve existing supported ranges for main-story encounters and the already documented participant-count scaling. Optional harder dungeon/hunt variants have a visible selection and reward preview; they do not overwrite the ordinary area's levels. Creature levels, equip requirements and loot bands remain distinct from rarity and upgrade tier. Existing below-level XP rules continue to apply.

## Existing HUD and persistence contract

Use current health, aura/status, cooldown/action-bar, Map, Quest Log and system-message areas. At respawn show 25% health, cleared temporary icons and unchanged cooldown deadlines. The local map identifies the grave and the known route back. Saved fields are death_event_id, character_revision, grave_id, instance_id, respawn_transform, health, original cooldown deadlines, persistent quest flags and committed reward receipts. This is authoritative gameplay state; a local demonstration UI action must not award a revive, item or quest credit.

[Death policy](data/death_recovery_rules.csv), [regional level policy](data/world_level_policy.csv) and [nineteen acceptance cases](data/review_resolution_acceptance.csv) make these decisions testable. Tests include full inventory, pending purchases, disconnect, party survivors, no mount, no consumables, retained rescues and unavailable long cooldowns.

## Reference boundary

Blizzard's [solo adventure overview](https://worldofwarcraft.blizzard.com/en-us/news/24137818/going-solo-in-world-of-warcraft-a-hero-s-journey) demonstrates separating solo access from optional difficulty tiers. Jagex's [Dragonwilds skill guide](https://runescapedragonwilds.help.jagex.com/hc/en-gb/articles/33769638026641-Skills-and-the-Skill-Tree) illustrates an inspectable skill table and progress. Our recovery penalties, fixed ordinary regions, class-level track, seventeen skills and existing HUD remain project rules. Neither reference supplies evidence that our draft cooldowns, run times or economy are balanced.
'''
(R/'43-Defeat-and-World-Progression.md').write_text(chapter, encoding='utf-8')

print(f'Review resolutions: {len(quests)} riding quests, {len(stages)} stages, {len(landings)} landings, {len(graves)} grave candidates and {len(cases)} acceptance cases.')
