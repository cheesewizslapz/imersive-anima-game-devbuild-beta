"""Extend every class with optional auras, buffs and debuffs for build experiments."""
from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
    (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
    keys=list(dict.fromkeys(k for x in rows for k in x))
    with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
        w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
        for x in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in x.items()})

# name, kind, unlocked level, stat, magnitude (fraction), duration seconds, cost, cooldown
specs={
'CL01':[
 ('Marchers Resolve','aura',15,'outgoing damage',.04,0,0,0),
 ('Nearward Cadence','aura',45,'incoming direct damage',-.04,0,0,0),
 ('Gathered Courage','buff',55,'resource gain from successful class actions',.20,8,20,35),
 ('Unseaming Blow','debuff',95,'armor',-.08,6,25,24)],
'CL02':[
 ('Still Thread','aura',15,'cooldown recovery rate',.03,0,0,0),
 ('Veiled Company','aura',45,'incoming ranged damage',-.04,0,0,0),
 ('Borrowed Moment','buff',55,'outgoing damage after a successful dodge',.12,8,20,35),
 ('Frayed Pattern','debuff',95,'outgoing direct damage',-.08,6,25,24)],
'CL03':[
 ('Harmonic Flow','aura',15,'resource gain from successful class actions',.06,0,0,0),
 ('Prism Accord','aura',45,'incoming elemental damage',-.04,0,0,0),
 ('Gathering Spectrum','buff',55,'direct spell damage',.12,8,20,35),
 ('Pattern Unravel','debuff',95,'elemental resistance',-.08,6,25,24)],
'CL04':[
 ('Farwatch Rhythm','aura',15,'outgoing damage against this casters marked target',.04,0,0,0),
 ('Pathsense','aura',45,'movement speed',.04,0,0,0),
 ('Patient Release','buff',55,'next three aimed shot damage',.12,8,20,35),
 ('Faltering Pursuit','debuff',95,'movement speed',-.12,6,25,24)],
'CL05':[
 ('Held Promise','aura',15,'incoming direct damage',-.04,0,0,0),
 ('Kindled Vow','aura',45,'incoming healing',.05,0,0,0),
 ('Hands Unshaken','buff',55,'outgoing healing and shielding',.12,8,20,35),
 ('Weight of Witness','debuff',95,'outgoing direct damage',-.08,6,25,24)],
'CL06':[
 ('Thaelun Breath','aura',15,'outgoing healing',.04,0,0,0),
 ('Living Margin','aura',45,'harmful movement slow magnitude',-.08,0,0,0),
 ('Flourishing Interval','buff',55,'next three heal or thorn technique coefficients',.12,8,20,35),
 ('Clinging Remembrance','debuff',95,'outgoing direct damage',-.08,6,25,24)],
'CL07':[
 ('Linked Oscillation','aura',15,'cooldown recovery rate',.03,0,0,0),
 ('Tempered Circuit','aura',45,'incoming elemental damage',-.04,0,0,0),
 ('Reserve Routing','buff',55,'device and direct technique damage',.12,8,20,35),
 ('Fault Exposure','debuff',95,'armor',-.08,6,25,24)]}

classes=load('classes');base=[a for a in load('class_abilities') if a.get('extension')!='support_experiments']
nodes=[n for n in load('class_tree_nodes') if n.get('extension')!='support_experiments']
effects=[]
for c in classes:
    c['active_class_aura_limit']=1
    c['aura_switch']='May select a learned aura freely; aura changes replace the previous one, never multiply it.'
    c['support_reference']='35-Class-Builds-Buffs-and-Auras.md'
    for j,(name,kind,level,stat,value,duration,cost,cd) in enumerate(specs[c['id']],21):
        aid=f'{c["id"]}_A{j:02}';eid=f'EFFECT_{aid}'
        percent=round(abs(value)*100);direction='increase' if value>0 else 'reduce'
        if kind=='aura':
            effect=f'While selected, {direction} {stat} by {percent}% for self and eligible nearby party members and active companions within twelve metres. One selected class aura per caster.'
            target='self and eligible willing allies in a twelve-metre radius';stack='aura strongest same-stat source'
        elif kind=='buff':
            effect=f'For {duration} seconds, {direction} {stat} by {percent}%. Expires after its stated charges where applicable.'
            target='self';stack='refresh own duration; no magnitude stacking'
        else:
            boss=' Large bosses receive a 4% movement slow instead.' if stat=='movement speed' else ''
            effect=f'On a successful visible hit, {direction} the target {stat} by {percent}% for {duration} seconds.'+boss
            target='one visible hostile target';stack='strongest same-stat debuff; refresh own duration'
        base.append(dict(id=aid,class_id=c['id'],name=name,level=level,kind='tree',combat_kind=kind,effect=effect,coefficient=0,cooldown=cd,resource_cost=cost,base_reach_m=12 if kind!='buff' else 0,max_targets=1 if kind in ['buff','debuff'] else 8,target_shape=target,ranks=5,point_cost=1,rank_effect='+0.5 percentage points of the stated magnitude per additional rank; duration unchanged; same-stat cap still applies.',status_effects=[eid],extension='support_experiments',reference='35-Class-Builds-Buffs-and-Auras.md'))
        nodes.append(dict(id=f'{c["id"]}_N{j-7:02}',class_id=c['id'],ability=aid,type='technique',level=level,max_ranks=5,prerequisite=None,effect='Learn this optional support technique at rank one, then improve its stated magnitude.',extension='support_experiments'))
        effects.append(dict(id=eid,ability=aid,class_id=c['id'],name=name,kind=kind,stat=stat,rank_one_value=value,value_unit='fraction',rank_increment=.005,max_ranks=5,duration_seconds=duration,radius_m=12 if kind=='aura' else 0,target=target,max_targets=8 if kind=='aura' else 1,charges=3 if 'three' in stat else None,stacking=stack,dispel='Auras stop on deselect, caster defeat, class switch or leaving radius. Ordinary temporary buffs/debuffs can be removed by an explicitly eligible dispel.',refresh='Refresh to full listed duration without adding remaining time; duplicate packets do not add charges.',party='Benefits self when solo and owned active companions; party members opt in through party membership. Extra casters are not required for any content.',pvp='Same starting magnitude; hard-control resistance does not become immunity bypass. Tune PvP values separately only after tests.',readability='One status icon with source, magnitude and timer or aura state; affected ability tooltips show the actual modified value.',authority='Designer starting values for experimentation, not tested balance'))

# Existing signature support has explicit structured status contracts too.
existing=[
('CL01_A02','Iron Guard','buff','frontal incoming damage',-.45,3),
('CL01_A05','Anima Surge','buff','attack rating',.20,8),
('CL01_A06','Hold the Line','field','incoming damage',-.20,6),
('CL02_A06','Still Edge','buff','armor ignored by precision hits',.15,5),
('CL03_A06','Refracting Shelter','field','incoming projectile damage',-.25,6),
('CL04_A06','Hunters Shelter','field','incoming ranged damage',-.20,6),
('CL05_A04','Sanctuary','field','incoming damage',-.20,6),
('CL06_A04','Predators Call','debuff','outgoing damage',-.10,4),
('CL07_A05','Overdrive','buff','deployed device action speed',.20,8),
('CL07_A13','Grounding Rod','field','incoming elemental damage',-.15,6)]
for aid,name,kind,stat,value,duration in existing:
    a=next(a for a in base if a['id']==aid);eid='EFFECT_'+aid
    a['status_effects']=[eid];a['combat_kind']=kind
    effects.append(dict(id=eid,ability=aid,class_id=a['class_id'],name=name,kind=kind,stat=stat,rank_one_value=value,value_unit='fraction',rank_increment=0,max_ranks=a['ranks'],duration_seconds=duration,radius_m=5 if kind=='field' else 0,target=a['target_shape'],max_targets=a['max_targets'],stacking='Identical source refreshes; strongest identical field applies; common damage reduction soft cap governs combined categories.',refresh='Refresh, never add remaining time.',readability='Source icon and real timer; frontal guard shows its actual facing sector.',authority='Structured version of the existing class ability sentence'))
for a in base:
    if 'combat_kind' not in a:
        e=a['effect'].lower()
        a['combat_kind']='healing' if ('heal' in e or 'restore health' in e) else 'utility' if a['coefficient']==0 else 'attack and utility' if any(w in e for w in ['interrupt','slow','mark','shield','stagger','root']) else 'attack'
    a['learn_rule']='Granted free at the listed class level' if a['kind']=='signature' else 'Listed class level makes the tree node available; spend one class point to learn, and one for each further rank.'
    if a.get('extension')!='support_experiments' and a['coefficient']==0 and a['ranks']>1:
        a['rank_effect']='Each additional rank reduces this techniques listed cooldown by 2%, down to 92% of base at rank five; listed effect magnitude and duration stay unchanged.'
save('classes',classes);save('class_abilities',base);save('class_tree_nodes',nodes);save('status_effects',effects)
rules=[
dict(id='STATUS_RULE01',subject='Aura choice',rule='One class aura per caster. Both own auras can be learned, but selecting one replaces the other. Initial friendly recipient cap is eight including self; when full prioritize self, own active companions, then nearest party members. This is a tuning cap, not a required group size.'),
dict(id='STATUS_RULE02',subject='Same statistic',rule='For concurrent auras affecting the identical statistic, use the strongest eligible magnitude instead of multiplying by the number of casters. For identical debuffs, use the strongest while retaining independent source timers.'),
dict(id='STATUS_RULE03',subject='Cross-source caps',rule='Start with 35% total additive outgoing-damage bonus from temporary buffs/auras, 25% combined cooldown-recovery-rate bonus and 30% temporary movement bonus. Temporary damage reduction combines multiplicatively, with a 60% total reduction cap; active frontal guard may reach a separate 70% cap for its frontal window. These caps exclude baseline gear/level calculations and invulnerability is never implied.'),
dict(id='STATUS_RULE04',subject='No snapshot exploits',rule='Recalculate aura eligibility and current magnitude when range, party, class or source changes. A summoned device cannot permanently retain a buff that expired on its owner.'),
dict(id='STATUS_RULE05',subject='No negative costs',rule='Resource cost reduction never makes a paid action generate resource. Zero-cost basic generators retain their stated gain; support class XP requires a useful eligible action, not repeating buffs on healthy idle targets.'),
dict(id='STATUS_RULE06',subject='Build freedom',rule='Keep the current fifty-point budget at level one hundred. A free out-of-combat tree reset allows experimentation; switching class retains level and refunds points but still requires the expensive city trainer. Auras and support nodes are options, not separate subclasses or general-skill requirements.'),
dict(id='STATUS_RULE07',subject='Present useful information',rule='Tooltips expose base and current values, source, remaining duration, stacks/charges and why an action cannot apply. Buff/aura icons must not cover combat tells. Reduced-motion and reduced-flash presentation preserve timing cues.'),
dict(id='STATUS_RULE08',subject='Test comparisons',rule='Compare a build against the same class, level, gear, encounter seed, input aid and companion roster. Record survival, completion time, resource starvation, support contribution, aura uptime and enjoyable decisions. A faster dummy kill alone does not establish a best build.')]
save('status_rules',rules)
presets=[]
recipes=[
 ('exploration','Personal exploration',['N01','N03','N06','N14','N16','M01','M03','M05'],'N02','C05','N04'),
 ('protection','Protection and recovery',['N02','N05','N08','N10','N11','N15','M03','M04'],'N16','C01','N12'),
 ('support','Shared support',['N03','N07','N11','N12','N15','M02','M03','M06'],'N14','C03','N16')]
for c in classes:
    for tag,title,first,eighth,cap,last in recipes:
        allocation=[dict(node=c['id']+'_'+n,ranks=5) for n in first]
        allocation += [dict(node=c['id']+'_'+eighth,ranks=5),dict(node=c['id']+'_'+cap,ranks=1),dict(node=c['id']+'_'+last,ranks=4)]
        heal=next((a['id'] for a in base if a['class_id']==c['id'] and a['coefficient']>0 and 'heal' in a['effect'].lower()),None)
        cooldown=next(a['id'] for a in base if a['class_id']==c['id'] and a['cooldown']>0)
        targets={c['id']+'_M01':c['id']+'_A01',c['id']+'_M02':cooldown,c['id']+'_M03':cooldown,c['id']+'_M04':c['id']+'_A01',c['id']+'_M05':c['id']+'_A01'}
        if heal:targets[c['id']+'_M06']=heal
        presets.append(dict(id=c['id']+'_BUILD_'+tag.upper(),class_id=c['id'],name=c['name']+' — '+title,at_level=100,allocated_points=sum(n['ranks'] for n in allocation),allocation=allocation,improvement_targets={k:v for k,v in targets.items() if k in {a['node'] for a in allocation}},active_aura=c['id']+('_A21' if tag=='exploration' else '_A22'),purpose='An editable comparison build for tests, not a declared optimal build or locked specialization.',free_signatures=[a['id'] for a in base if a['class_id']==c['id'] and a['kind']=='signature']))
save('class_build_examples',presets)

doc='''# Class builds buffs and auras

Tyler requested buffs, auras and varied class building throughout levels one to one hundred, with rough starting balance that can be tested. All seven classes retain their original identities and gain four optional support techniques: two alternative auras, one active personal buff and one hostile debuff. Existing heals, fields, interrupts, movement and protection remain available.

## Progression and choice

Each class now has 24 techniques: seven free signatures and seventeen optional five-rank tree techniques. Six improvement nodes and five capstones remain. That offers 120 possible invested ranks against the existing 50 earned points at level one hundred. These are options across one class tree, not newly imposed subclasses. An available technique is not automatically learned until its point is spent. Free tree resets outside combat support experiments; the paid trainer still governs changing class.

The new support techniques unlock at levels 15, 45, 55 and 95. Level-one-to-one-hundred class records show their exact nodes alongside the other unlocks. Numerical values below are test baselines. Group support benefits the solo player and eligible active companions too.

## Status behavior

One learned class aura is selected at a time, with no upkeep and no forced periodic recast. Aura selection changes replace the old source. Initial friendly coverage is self plus eligible nearby party and active companions within twelve metres, with an eight-recipient tuning cap. Extra players are never required to complete content.

Identical aura statistics use the strongest source. Different effects can combine under explicit caps. Temporary damage, recovery, speed and mitigation caps, range exit, source death, refresh, dispel and class-switch behavior are defined in the [status rules](data/status_rules.csv). Repeated application never creates unlimited duration or charges. Cooldown recovery changes the rate of countdown rather than subtracting an unexplained number of seconds.

Tooltips show the actual changed numbers, timers and sources. No addon or memorized invisible trigger should be needed to understand a buff. Damage-over-time, healing and support still need useful-action credit, so standing safely and toggling an aura is not an XP farm.

'''
for c in classes:
    doc+='## '+c['name']+'\n\n'+c['identity']+'. Resource: '+c['resource']+'.\n\n'
    for a in [x for x in base if x['class_id']==c['id'] and x.get('extension')=='support_experiments']:
        doc+=f'- Level {a["level"]}, **{a["name"]}** ({a["combat_kind"]}): {a["effect"]} Cost {a["resource_cost"]}; cooldown {a["cooldown"]} seconds.\n'
    doc+='\n'
doc+='''## References and application

Blizzard's [class-design overview](https://worldofwarcraft.blizzard.com/en-us/news/21366970/developer-watercooler-battle-for-azeroth-class-design-overview) emphasizes distinctive class utility outside damage, healing and mitigation. Its [combat-interface discussion](https://worldofwarcraft.blizzard.com/en-us/news/24235745/developer-insight-combat-for-everyone-in-midnight) explains the value of understandable triggers and reducing excessive buff tracking. These inform our distinct support options and visible status rules; our names, coefficients, point budget and effects are original design choices rather than copied Warcraft values.

RuneScape's [skill guide](https://www.runescape.com/game-guide/skills) describes training associated actions to earn skill XP and unlock capability. Our seventeen-skill list and class-level track retain Tyler's separate design. Profession training is not a hidden requirement for these combat buffs.

Full technique data is in [class abilities](data/class_abilities.csv), [status effects](data/status_effects.csv), [tree nodes](data/class_tree_nodes.csv) and the [interactive skill book](Skill-Book.html). Source references support design principles, not claims that any proposed numbers are balanced.
'''
(R/'35-Class-Builds-Buffs-and-Auras.md').write_text(doc,encoding='utf-8')
core='# Classes and abilities\n\nSeven classes are available to every playable people. The following catalog includes signatures, optional tree techniques, buffs, auras, debuffs, healing, movement and utility. [Class builds and status rules](35-Class-Builds-Buffs-and-Auras.md) govern stacking and experimentation. The [interactive skill book](Skill-Book.html) joins these records to all one-hundred level entries and gear recipes.\n\n'
for c in classes:
    core+='## '+c['name']+'\n\n'+c['identity']+'. Resource: '+c['resource']+'.\n\n'
    for a in sorted((a for a in base if a['class_id']==c['id']),key=lambda a:(a['level'],a['id'])):
        core+=f'- Level {a["level"]}: **{a["name"]}**, {a["kind"]}, {a["combat_kind"]}. {a["effect"]} Coefficient {a["coefficient"]}; cooldown {a["cooldown"]} seconds; resource {a["resource_cost"]}; maximum ranks {a["ranks"]}.\n'
    core+='\n'
core+='## Tree investment and resets\n\nEach class offers seventeen five-rank technique nodes, six five-rank improvements and five single-rank capstones: 120 possible invested ranks against 50 earned points. Seven signature techniques are free at their levels. Optional techniques require learning their node, not only reaching its availability level. Three editable fifty-point test builds per class are retained in [build examples](data/class_build_examples.csv); they are comparison starting points, not promises of best balance. A free out-of-combat tree reset supports experiments; paid city-trainer class switching preserves overall level and refunds the tree.\n\nPositive coefficients multiply the appropriate attack/heal/shield rating; over-time coefficients are total for the whole listed duration. Zero coefficients use the stated percentages, resource amounts or utility. Original zero-coefficient optional techniques improve cooldown by two percent per additional rank instead of inventing duration on actions with no duration. New support ranks improve magnitude under the status caps.\n'
(R/'04-Classes-and-Abilities.md').write_text(core,encoding='utf-8')
rulesfile=R/'01-Game-Rules.md'
rules=rulesfile.read_text(encoding='utf-8').replace('thirteen tree techniques each support five ranks','seventeen tree techniques each support five ranks').replace('The tree offers 100 possible investments','The tree offers 120 possible investments')
rulesfile.write_text(rules,encoding='utf-8')
print(f'{len(base)} techniques, {len(nodes)} class tree nodes, {len(effects)} structured status contracts')
