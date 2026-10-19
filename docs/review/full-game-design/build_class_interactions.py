"""Resolve class-combination triggers, modifier windows and level-stat display."""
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
abilities=load('class_abilities');byname={a['name']:a for a in abilities}
specs=[
('Warrior',['Iron Guard','Mountain Answer'],'A successfully blocked heavy attack records a six-second opening. The next committed Mountain Answer consumes it for the stated twenty-five-percent increase. Light hits and empty guard do not grant it.'),
('Warrior',['Armor Crack','Earthbreaker'],'Armor Crack applies its stated ten-percent armor reduction for six seconds. Earthbreaker uses the resulting actual armor value; no separate hidden combo multiplier is added.'),
('Warrior',['Aftershock','Earthbreaker'],'Aftershock primes for eight seconds. The next committed Earthbreaker consumes the prime and schedules one visible second pulse after one second, with the Aftershock coefficient. Each action pays only its own listed cost.'),
('Ninja',['Thread Knife','Twin Fang'],'Thread Knife leaves a six-second personal mark. The next committed close strike against that same target consumes it for a ten-percent coefficient increase; it does not multiply both Twin Fang strikes repeatedly.'),
('Ninja',['Patient Opening','Twin Fang'],'A dodge that avoids a real incoming attack creates the stated three-second, twenty-percent next-strike bonus. The next committed damaging technique consumes it once; empty rolls cannot prime it.'),
('Ninja',['Smoke Step','Quiet Breath'],'Smoke Step breaks ordinary targeting briefly. Quiet Breath still needs two seconds without direct focus; use movement or cover to create that interval. No extra invulnerability is inferred.'),
('Anima Weaver',['Shared Barrier','Anima Barrier'],'Prime Shared Barrier for eight seconds, then create Anima Barrier. Extend half the newly generated shield to one eligible nearby ally, or retain the normal self barrier when no ally is selected. Do not copy an expired or overwritten shield.'),
('Anima Weaver',['Frost Thread','Convergence'],'The three-second ordinary-target slow provides space for the two-second Convergence channel. Boss control resistance remains; the combination does not receive an unstated frost-damage multiplier.'),
('Anima Weaver',['Return to Flow','Ember Lance'],'Complete the vulnerable one-second recovery to gain twenty-five Flow, then use the stated Ember Lance cost. Interrupted recovery grants nothing and does not consume the attack cooldown.'),
('Ranger',['Marked Prey','Field Shot'],'The mark lasts ten seconds or four committed aimed shots. Each qualified shot consumes one charge and gains the stated ten-percent damage; a missed shot still consumes its committed charge.'),
('Ranger',['Snare Line','Piercing Volley'],'Position up to three ordinary enemies in the readable line. The snare provides time, not automatic alignment. Solid cover still stops the volley and bosses retain hard-control resistance.'),
('Ranger',['Sidestep Line','Field Shot'],'After a completed sidestep, the next Field Shot started within three seconds has twenty-percent shorter windup. The shot still needs a valid target and normal recovery.'),
('Warden',['Interpose','Shared Burden'],'Shared Burden runs for six seconds with a personal absorption reserve capped at forty percent of the Wardens maximum health. Divert the stated quarter of protected incoming damage to that reserve. When exhausted, the diversion ends; it does not become unlimited health transfer.'),
('Warden',['Stalwart Reach','Interpose'],'Prime for eight seconds. The next eligible protection action applies to the selected target and one second valid nearby target; never create two copies on the same actor.'),
('Warden',['Courage Bell','Sanctuary'],'Courage Bell reduces fear-like control duration by thirty percent during its five-second window. Sanctuary separately provides its ground damage reduction. Neither removes a boss-required mechanic or grants total control immunity.'),
('Wildcaller',['Root Snare','Waking Roots'],'Waking Roots consumes one eligible existing snare pulse for its listed damage. It does not reset or extend the hard-control duration, including against a boss.'),
('Wildcaller',['Shared Harvest','Seed of Return'],'Shared Harvest primes for eight seconds. Seed of Return lasts ten seconds and triggers on one hit of at least five percent maximum health; its actual heal also gives half to the caster. The triggered heal cannot prime itself, and unused seed duration does not stack.'),
('Wildcaller',['Spore Veil','Restoring Grove'],'Use the veils enemy ranged-attack reduction to create room for the healing patch. Each keeps its actual boundary and duration; a creature outside the veil is not debuffed merely because an ally stands in the grove.'),
('Artificer',['Deploy Sentry','Overdrive'],'Overdrive increases the active device action speed by twenty percent within its eight-second window. The class still has only one sentry; expiry and recall end that device source.'),
('Artificer',['Salvage Recall','Deploy Sentry'],'Refund half of the actual paid deployment cost multiplied by remaining lifetime divided by original lifetime, clamped from zero to half the paid cost. Repeated recall packets cannot refund twice or generate free Charge.'),
('Artificer',['Grounding Rod','Shelter Assembly'],'Grounding Rod reduces elemental incoming damage in its live field; Shelter Assembly supplies its real shield. Apply the common mitigation cap and spend shield absorption once per incoming event.')]
rows=[]
for i,(classname,names,effect) in enumerate(specs,1):
    ids=[byname[n]['id'] for n in names]
    assert all(byname[n]['class_id']==byname[names[0]]['class_id'] for n in names)
    rows.append(dict(id=f'CLASS_COMBO_{i:02}',class_id=byname[names[0]]['class_id'],name=' → '.join(names),abilities=ids,contract=effect,source='Designer clarification of existing techniques and rough starting synergy values',test='Compare against the same level, equipment, target and companions. Verify trigger, timeout, consumption, interruption and save/class-switch clearing.'))
primers={'Aftershock','Shared Barrier','Stalwart Reach','Shared Harvest','Refraction','Reinforced Housing'}
passives={'Last Brace','Patient Opening'}
for a in abilities:
    a['activation_mode']='selected aura toggle' if a.get('combat_kind')=='aura' else 'automatic triggered passive' if a['name'] in passives else 'prime the next eligible action' if a['name'] in primers else 'deliberate active technique'
    a['priming_window_seconds']=8 if a['name'] in primers else 0
    a['interaction_contract_ids']=[r['id'] for r in rows if a['id'] in r['abilities']]
    a['commitment_rule']='Reserve the listed cost at start and spend it once when the action commits. Cancel before commit releases the reservation. A committed miss still pays. Primed actions consume once on the next matching committed action; class switch clears pending primes.'
save('class_abilities',abilities);save('class_interaction_contracts',rows)
doc=R/'35-Class-Builds-Buffs-and-Auras.md';t=doc.read_text(encoding='utf-8')
marker='\n## Ability combinations and trigger contracts\n'
t=t.split(marker)[0]+marker+'\nThree starting interaction tests per class specify what really combines, when a benefit expires and what consumes it. They distinguish intentional combinations from unlisted damage bonuses. Next-action modifiers have an eight-second priming window; Last Brace and Patient Opening are triggered passives rather than extra buttons to spam. Resource costs commit once, and unused primes clear on class switch.\n\n'
for c in load('classes'):
    t+='### '+c['name']+'\n\n'
    for row in rows:
        if row['class_id']==c['id']:t+='- **'+row['name']+'**: '+row['contract']+'\n'
    t+='\n'
t+='Full [interaction records](data/class_interaction_contracts.csv) are also in the skill book. These are testable starting contracts, not a promise that one sequence is optimal.\n'
doc.write_text(t,encoding='utf-8')
print(f'{len(rows)} class interaction contracts with explicit triggers and consumption')
