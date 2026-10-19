"""WoW-style targeting design overlay. Does not modify the game or its controls."""
from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  keys=list(dict.fromkeys(k for row in rows for k in row));w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
  for r in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()})
rules=[
 ('selection','Click or Tab selects a persistent unit. Looking elsewhere or hovering another unit does not replace it.'),
 ('click','Left-click a visible unit, nameplate or party frame to select it without starting a new attack. UI consumes its own clicks before world picking.'),
 ('right_click','A deliberate right-click on an attackable unit selects it and starts basic auto-attack. Right-clicking a friendly service uses its permitted interaction. Empty ground never chooses a nearby unit by cursor proximity.'),
 ('camera','Mouse drag controls the camera without retargeting or starting an attack. Selection never locks the camera or rotates the character automatically.'),
 ('tab','Tab cycles live, attackable, visible enemies in the forward search area; Shift+Tab reverses. Friendly people, resources, corpses and protected/non-attackable actors are excluded.'),
 ('cycle_order','Initial deterministic Anima tuning: forty metres, one-hundred-and-eighty-degree forward search, then nearest range, smallest screen-center angle and stable ID. Freeze the cycle order for one second of repeated presses; skip invalid candidates. These numbers/order are our defaults, not Blizzard published internals.'),
 ('neutral','Explicitly click an attackable neutral unit to target it; neutral units already engaged against the player/party can enter enemy cycling. Merely inspecting a neutral unit does not start combat.'),
 ('persistence','Range, camera orientation and temporary obstruction do not clear selection. Show out of range, wrong facing or blocked line of sight separately. Despawn, lost visibility entitlement, phase change or explicit clear removes an invalid reference.'),
 ('death','On target death stop auto-attack; keep a permitted corpse selection for loot. No automatic switch or attack on a fresh nearby enemy. Tab can deliberately select the next live eligible enemy.'),
 ('autoattack','Basic auto-attack repeats only while explicitly enabled, the player and target are alive and the current attack passes hostility, range, facing and sight checks. Use existing weapon/attack cadence and coefficients; it does not repeat class abilities, spend combo bonuses or generate free out-of-combat XP.'),
 ('invalid_autoattack','While the same target is temporarily unreachable, auto-attack can remain visibly armed but produces no hits and never auto-walks. Stop, clear target, death, class switch and encounter exit disarm it.'),
 ('abilities','Unit-target abilities address the explicit selected target, validated at commitment. Camera aiming is not needed to keep a spell on that target. Do not silently replace a blocked selection with another enemy.'),
 ('facing','Hostile attacks still require their authored facing/arc. Turn with movement or right-mouse steering. No automatic rotation, teleport, wall penetration or guaranteed hit during an enemy avoidance mechanic.'),
 ('geometry','Directional cones, lines, sweeps and ground areas retain actual geometric footprints and cover checks. Tab targeting never turns an area attack into a homing single-target attack.'),
 ('ground','Ground-target abilities show a placement preview at the cursor and confirm with left-click; Escape cancels it before clearing selection. Placement cannot change the selected enemy. An optional quick-ground-cast setting can be added without being the default.'),
 ('friendly','Party-frame click or friendly cycling chooses an ally. Eligible self-or-ally actions default to self if no valid friendly unit is selected; explicit ally-only actions fail clearly instead. Two companions remain independently commandable.'),
 ('focus','An optional focus frame stores a second unit for monitoring and explicitly bound focus casts. It never replaces selected target, auto-attacks by itself or reveals hidden/private state. Focus survives selection changes while its unit remains valid.'),
 ('frame','Target frame shows name, level, reaction, permitted health/resource, cast/interruptibility and relevant statuses. Add target-of-target and optional focus frames; an offscreen target has a frame but no misleading on-screen ring.'),
 ('mouseover','Mouseover inspection does not retarget. Optional mouseover casting requires explicit enablement and a compatible unit; when valid it takes precedence for that cast only. Default casting uses selection.'),
 ('optional_action_targeting','Modern WoW action targeting is a separate option. Default OFF here. If added later, explicit click/Tab selection always wins; do not recreate reticle-driven automatic switching as the default.'),
 ('interaction','Gathering, looting and talking use an independent contextual interaction action; they never enter the hostile Tab list. Interacting with a node does not overwrite a valid combat target.'),
 ('escape','Escape cancels a placement preview first, then closes the top modal, then clears selection/stops auto-attack, then opens the menu when nothing higher priority is active. Text input consumes typing and Tab focus navigation before world targeting.'),
 ('authority','Selection is player intent, not proof of a legal hit. Authority validates visibility entitlement, hostility/PvP permission, range, facing and geometry. Store generation-safe actor handles; stale references never resolve to a reused entity.'),
 ('cast_binding','A cast snapshots its intended target at commitment; later Tab presses do not redirect an already committed projectile. Before-commit target changes cancel and release a unit-target cast in the initial design. Secondary effects follow their own listed targeting rules.')]
save('targeting_rules',[dict(id='TARGET_'+k,rule=v,authority='User October 17: make targeting the same as World of Warcraft; exact Anima tuning and edge handling are authored defaults.') for k,v in rules])
bindings=[('select','Left mouse','Select unit/nameplate/frame; no new attack'),('enemy_next','Tab','Cycle eligible enemies forward'),('enemy_previous','Shift+Tab','Cycle eligible enemies backward'),('friendly_next','Ctrl+Tab','Cycle eligible friendly units forward'),('friendly_previous','Ctrl+Shift+Tab','Cycle eligible friendly units backward'),('self','F1','Select self'),('party','F2–F5','Select party member in stable displayed order'),('autoattack','T','Toggle basic auto-attack'),('last_hostile','G','Select last valid hostile'),('target_of_target','F','Select current targets target'),('nameplates','V','Toggle nameplates'),('context','Right mouse click','Start attack on enemy or permitted interaction with service/object'),('camera','Right mouse drag','Steer camera/character; never count drag release as attack click'),('clear','Escape','Resolve placement/modal/target/menu in priority order'),('focus','Player assigned','Set/clear focus or explicitly cast at focus'),('companions','Player assigned','Select or command either active helper without replacing party key slots')]
save('targeting_bindings',[dict(id='TARGET_BIND_'+k,input=v,action=a,rule='Remappable; resolve actual existing input conflicts visibly. F is target-of-target in the WoW preset; move any existing interact binding rather than activating both.') for k,v,a in bindings])

groups={
 'friendly':{'Rescue Rush','Rescue Thread','Cut the Binding','Mending Current','Clear Circuit','Interpose','Mending Hand','Clear Oath','Seed of Return','Clean Spring','Field Patch','Safety Clasp','Rescue Winch','Iron Arc'},
 'ground':{'Hold the Line','Banner of Return','Smoke Circle','Convergence','Refracting Shelter','Horizon Fold','Grounding Pin','Scorch Lattice','Snare Line','Hunters Shelter','Watchful Flare','Tripwire','Storm of Fletching','Sanctuary','Shelter Route','Restoring Grove','Living Shelter','Spore Veil','Canopy Shade','Wild Crescendo','Deploy Sentry','Shelter Assembly','Concord Engine','Magnetic Snare','Grounding Rod','Pressure Lattice','Scout Mote'},
 'directional':{'Earthbreaker','Sweeping Reach','Faultline','Pinning Fan','Moonfall Arc','Ember Lance','Split Ray','Piercing Volley','Shield Rim','Thornburst','Pressure Burst','Returning Blade'},
 'movement':{'Smoke Step','Resonant Step','Sidestep Line','Bounding Retreat','Anchored Step','Vine Step','Spring Step'},
 'self':{'Iron Guard','Anima Surge','Rallying Call','Firm Footing','Anima Barrier','Mirror Feint','Still Edge','Quiet Breath','Return to Flow','Counter Pattern','Quiet Center','Field Dressing','Steady Hands','Trail Companion','Restoring Pulse','Shared Burden','Unbroken Promise','Courage Bell','Holdfast','Quiet Vigil','Common Ground','Predators Call','Crown of Renewal','Barkskin','Quiet Germination','Thorn Guard','Rooted Warning','Overdrive','Salvage Recall','Emergency Cell'},
 'reactive_attacker':{'Shield Turn','Palm Reversal'}}
ally_only={'Rescue Rush','Rescue Thread','Rescue Winch','Safety Clasp','Iron Arc'}
abilities=load('class_abilities');byname={a['name']:a for a in abilities}
assert all(n in byname for names in groups.values() for n in names)
assert len([n for names in groups.values() for n in names])==len(set(n for names in groups.values() for n in names))
contracts=[]
for a in abilities:
 n=a['name'];mode=next((k for k,names in groups.items() if n in names),'selected_hostile')
 if a.get('combat_kind')=='aura':mode='self_aura'
 elif a.get('activation_mode')=='prime the next eligible action':mode='self_modifier'
 elif a.get('activation_mode')=='automatic triggered passive':mode='triggered_passive'
 fallback='none'
 if mode=='friendly':fallback='fail if no valid selected ally' if n in ally_only else 'self if no valid selected friendly'
 targeting=dict(mode=mode,default_fallback=fallback,source='Explicit per-technique Anima design; effect, costs and timing otherwise unchanged.',selection_changes='No automatic hostile retarget',range_and_geometry='Existing technique reach/shape and server validation apply',subtarget='Existing weak-point requirement remains where listed; selected unit does not grant weak-point success')
 a['targeting_policy']=targeting
 contracts.append(dict(id='TARGET_ABILITY_'+a['id'],ability_id=a['id'],class_id=a['class_id'],name=n,**targeting))
save('class_abilities',abilities);save('ability_targeting',contracts)
features=load('mechanics_coverage')
for f in features:
 if f['id']=='CO02':
  f['disposition']='User selected World of Warcraft style persistent click/Tab targeting on October 17; replaces earlier reticle-first proposal.'
  f['chapter']='39-WoW-Style-Targeting.md'
save('mechanics_coverage',features)
cases=[
 ('select_no_attack','Left-click a hostile while idle.','Its frame appears; health is unchanged and auto-attack remains off.'),
 ('tab_enemy_only','Put an enemy, friend, gather node and corpse within the same forward view.','Tab/Shift+Tab cycle only eligible enemies.'),
 ('reverse_cycle','Press Tab three times then Shift+Tab within the stable cycle.','Return to the previous valid entry without sorting jitter.'),
 ('blocked','Move a selected unit behind solid cover.','Keep selection; display obstruction and reject illegal hits.'),
 ('camera','Rotate the camera away and drag across another enemy.','Same selected actor; no new attack on drag release.'),
 ('empty_click','Right-click empty ground beside an enemy.','No proximity fallback selects or attacks that enemy.'),
 ('right_attack','Deliberately right-click an attackable hostile then move out of reach.','Auto-attack starts only when valid, visibly waits out of range and never auto-walks.'),
 ('death','Kill the selected enemy near another pack.','Auto-attack stops; corpse can be looted, no fresh pull.'),
 ('neutral','Left-click an unengaged attackable neutral.','Inspection alone does not aggro it; an explicit attack may.'),
 ('ui','Click an action icon, scroll list or type Tab in a text field.','UI processes it once; no world ray pick or hostile cycle.'),
 ('heal','Select a friendly party frame then heal; select enemy then use a self-eligible heal.','First heals the ally; second follows the explicit self fallback; an ally-only action fails without one.'),
 ('focus','Set focus A, select B and cast a normal attack.','Attack B; only an explicit focus binding addresses A.'),
 ('ground','Preview a ground spell then cancel with Escape.','Placement cancels without consuming cost or changing selected enemy.'),
 ('cast','Commit Tide Bolt at A then Tab to B.','Committed bolt remains assigned to A; no retargeted impact or extra resource spend.'),
 ('swap_before_commit','Begin a unit-target cast at A and deliberately select B before commitment.','Initial cast cancels before cost commitment; next input explicitly casts at B.'),
 ('pvp','Select a non-participating protected player and press attack.','Selection may inspect permitted information; no illegal damage.'),
 ('range3d','Select an aquatic actor above/below the player or across a wall.','Full 3D range, sight and effect footprint validate; no horizontal-distance-only bypass.'),
 ('rebind','Apply WoW preset while F already means interact.','Show conflict and move/unbind the old action; one input never performs both.'),
 ('combo','Prime Aftershock, select a unit, commit Earthbreaker then Tab.','Cone stays geometric; exactly one follow-up pulse at the committed footprint, no homing pulse.'),
 ('stale_actor','Despawn selected actor and reuse a network entity slot.','Generation-safe handle rejects reuse; no hit on the unrelated replacement.')]
save('targeting_acceptance',[dict(id='TARGET_TEST_'+k,scenario=s,expected=e,status='specified for implementation; no live game targeting test claimed') for k,s,e in cases])
refs=[dict(id='TARGET_REF_MANUAL',url='https://bnetcmsus-a.akamaihd.net/cms/template_resource/263A8NGR8HLZ1556919642368.pdf',source='Blizzard original World of Warcraft manual, interaction and keybinding sections',application='Click selection, contextual right-click, enemy/friendly cycles, self/party selection, attack and target-of-target input pattern.',limit='Historical control reference, not current exact target scoring or every retail option.'),dict(id='TARGET_REF_BASICS',url='https://worldofwarcraft.blizzard.com/en-us/news/20151231',source='Blizzard Basic Movement and Combat guide',application='Selected-unit combat, right-click auto-attack, action bar and friendly/self-cast pattern.',limit='Our classes, statistics and geometric abilities remain authored for Anima.'),dict(id='TARGET_REF_ACTION',url='https://worldofwarcraft.blizzard.com/en-gb/news/23876525',source='Blizzard Accessibility Updates in Dragonflight',application='Action targeting is optional and does not prevent explicit Tab selection; keep it disabled by default for this request.',limit='No claim that our deterministic cycle algorithm is identical to Blizzard internals.')]
save('targeting_references',refs)
new='WoW-style persistent click selection and Tab/Shift+Tab enemy cycling are the default. Selection does not lock the camera or disappear on temporary obstruction. Right-clicking an attackable unit starts basic auto-attack; friendly frames select allies. Range, facing, line of sight and actual area footprints validate each action independently of selection. The [targeting specification](39-WoW-Style-Targeting.md) supersedes the older reticle-first soft-aim and optional camera-lock proposal. Combat macros may combine UI selection and a single action request, never automate a timed rotation or unattended gathering.'
p=R/'13-Remaining-Systems-and-Content-Rules.md';t=p.read_text(encoding='utf-8');old='Soft aim favors a visible target near the reticle; hard lock-on is optional and breaks on blocked line of sight, death or deliberate retargeting. No ability hits a target through unbroken walls because its database ID is selected. Friendly support selection has an independent ally cycle. Combat macros may combine UI selection and a single action request, never automate a timed rotation or unattended gathering.'
if old in t:t=t.replace(old,new)
else:
 lines=t.splitlines();lines=[new if line.startswith('WoW-style persistent click selection') else line for line in lines];t='\n'.join(lines)+'\n'
p.write_text(t,encoding='utf-8')
p=R/'01-Game-Rules.md';t=p.read_text(encoding='utf-8').replace('Lock-on is optional.','WoW-style click selection and Tab cycling use a persistent unit target without a camera lock; see [targeting](39-WoW-Style-Targeting.md).');p.write_text(t,encoding='utf-8')
p=R/'04-Classes-and-Abilities.md';t=p.read_text(encoding='utf-8');marker='\n## Targeting policy\n';p.write_text(t.split(marker)[0]+marker+'\nEach technique has a linked [targeting mode](data/ability_targeting.csv). [WoW-style targeting](39-WoW-Style-Targeting.md) governs persistent click/Tab selection; ground shapes, directional attacks and friendly/self actions keep their explicitly assigned modes.\n',encoding='utf-8')
doc='''# World of Warcraft style targeting

Click selection and Tab cycling are the default combat targeting model, replacing the earlier reticle-first proposal. A selected unit stays selected while the player moves or looks around; it is not a camera lock. This follows the familiar World of Warcraft interaction pattern. Our exact search order, distances and edge handling below are implementation defaults for Anima, not a claim about Blizzards private algorithm.

The [original Blizzard manual](https://bnetcmsus-a.akamaihd.net/cms/template_resource/263A8NGR8HLZ1556919642368.pdf) documents mouse selection, contextual right-click and keybindings. Blizzards [combat guide](https://worldofwarcraft.blizzard.com/en-us/news/20151231) describes selected-target attacks. Its [accessibility article](https://worldofwarcraft.blizzard.com/en-gb/news/23876525) distinguishes optional action targeting from explicit Tab targeting. Keep dynamic action targeting off by default here.

## Player controls

'''
for _,key,action in bindings:doc+='- **'+key+'**: '+action+'.\n'
doc+='\nAll controls remain remappable. Friendly party frames and nameplates support direct selection. Keyboard self and party bindings follow the WoW preset, while our two active companions have their own explicit selection/command bindings. Input conflicts require a visible resolution, not two actions firing from one key. Controller bindings expose the same selected-target state without forcing a locked camera.\n\n## Selection and combat rules\n\n'
for k,v in rules:doc+='### '+k.replace('_',' ').capitalize()+'\n\n'+v+'\n\n'
doc+='''## Ability integration

All 168 class techniques have explicit [targeting records](data/ability_targeting.csv), joined to the same IDs as the class/skill book. Unit-target attacks use the selected hostile; appropriate heals use selected friendly or their specified self fallback. Area shapes, movement actions, ground placement, passives, reaction attacks, auras and next-action modifiers have separate modes. This preserves the chosen class effects while changing selection, not every other combat rule.

Selecting the unit is not a free weak-point hit. A weak-point technique still needs its authored exposed-vulnerability condition. Cones and lines use the actual footprint; target identity alone cannot hit through walls or around a corner. Auto-attack is the existing basic action at its normal cadence, not an automation of the action bars or a new passive damage budget.

## HUD and saved state

The selected-target frame has reaction, name, level, health, relevant effects and cast/interruptibility cues. A target-of-target frame helps identify who is under threat; an optional focus frame monitors a different unit without switching the main selection. Preserve the approved HUD art and editing behavior. Selected-unit rings/nameplates distinguish hover from selection and use non-color cues. Out-of-range or obstructed selection remains visible with a clear reason the action cannot fire.

Store selection, focus and auto-attack intent as separate session state. Rejoining or loading a save starts auto-attack off and revalidates all actor handles; never resume an unattended attack from a saved flag. The server validates every action and only projects permitted information. A failed or blocked attack never silently picks a different hostile.

## Build handoff

The current runtime inspection found cursor-proximity fallback, a mixed resource/enemy candidate list, forward-distance cycling and no reverse-cycle path in the inspected player-skills input section. The build must separate combat selection from interaction, add filtered forward/reverse cycling, route actual unit/nameplate clicks, retain selection across camera/obstruction changes, and wire auto-attack and the target frames to the same state. Inspect the current input map before rebinding. Keep all seven classes, two companions, movement/dodge and existing story outcomes.

This document changes the saved design; the agreed design is reviewed here before the build-chat implementation handoff. Do not describe the runtime targeting as converted by this documentation change.

## Acceptance cases

'''
for k,s,e in cases:doc+='- **'+s+'** '+e+'\n'
doc+='\nCatalogs: [rules](data/targeting_rules.csv), [bindings](data/targeting_bindings.csv), [ability modes](data/ability_targeting.csv), [acceptance cases](data/targeting_acceptance.csv) and [reference limits](data/targeting_references.csv).\n'
(R/'39-WoW-Style-Targeting.md').write_text(doc,encoding='utf-8')
print(f'WoW-style targeting: {len(rules)} rules, {len(bindings)} bindings, {len(contracts)} ability modes, {len(cases)} acceptance cases; live game untouched.')
