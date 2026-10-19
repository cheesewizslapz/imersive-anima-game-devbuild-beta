from build_catalogs import ROOT, save, table
import build_catalogs
build_catalogs.WRITE_ENABLED=True

# Tuple: name, effect, coefficient, cooldown seconds, resource cost.
# Coefficients multiply the character's total attack rating; protection/healing
# coefficients use the same rating so every class can equip its ordinary gear.
classes={
'Warrior':('Resolve','Strength, deliberate commitment and protection',[
('Measured Blow','Strike one enemy within three metres and gain 12 Resolve.',1.0,0,0),
('Iron Guard','Raise a frontal guard for three seconds, reducing frontal damage by 45%.',0,12,20),
('Driving Charge','Rush up to twelve metres to a visible enemy; stop at collision and stagger ordinary targets.',1.3,14,20),
('Earthbreaker','A forward ground strike damages a six-metre cone and interrupts a channel.',1.8,18,30),
('Anima Surge','For eight seconds, gain 20% attack rating and immunity to ordinary knockback.',0,45,40),
('Hold the Line','Create a five-metre protection area for six seconds; allies take 20% less damage.',0,35,35),
('Mountain Answer','A committed overhead blow deals heavy damage; a blocked heavy attack empowers it by 25%.',3.0,60,50),
('Shield Turn','Parrying within the first half-second of guard counterstrikes the attacker.',0.8,8,10),
('Sweeping Reach','A wide weapon sweep damages nearby enemies without moving the player.',1.1,8,15),
('Rallying Call','Restore a small amount of health to self and nearby allies.',0.8,20,20),
('Hook and Haul','Pull an ordinary enemy four metres; large bosses instead suffer a brief damage mark.',0.7,14,15),
('Firm Footing','Plant a stance for five seconds, resisting displacement while still able to turn.',0,15,10),
('Armor Crack','A precise strike reduces the target armor by 10% for six seconds.',1.1,12,20),
('Rescue Rush','Move beside a visible ally within twelve metres and give both a short shield.',1.0,18,20),
('Aftershock','Earthbreaker leaves a second pulse after one second; enemies can leave its marked area.',0.8,18,15),
('Banner of Return','Place a banner that heals allies slowly for six seconds; not a respawn point.',1.2,30,30),
('Last Brace','Surviving a hit below 25% health creates a shield; cannot trigger more than once per minute.',1.5,60,0),
('Breaking Rhythm','A hit against an actively channeling target restores ten extra Resolve.',0.5,10,0),
('Iron Arc','Guard one additional nearby ally against a single frontal projectile.',0,20,20),
('Faultline','Send a narrow ground wave along fifteen metres, with a readable windup.',2.0,25,35)]),
'Ninja':('Focus','Precision, evasive motion and prepared openings',[
('Twin Fang','Two short strikes; the second gains 10 Focus if both hit the same target.',1.0,0,0),
('Smoke Step','Leave smoke and dash six metres; break ordinary enemy targeting for one second.',0,12,15),
('Chain Snare','Throw a tether twelve metres, interrupting a channel and rooting ordinary enemies for two seconds.',0.6,14,20),
('Meteor Dive','Leap to a grounded target within ten metres and land with a small impact.',1.8,18,25),
('Mirror Feint','Leave a non-damaging decoy that draws one ordinary attack.',0,25,25),
('Still Edge','For five seconds, precision hits ignore 15% armor; never bypass boss invulnerability.',0,35,35),
('Falling Constellation','A sequence of three visible strikes against one enemy; movement can cancel remaining hits.',3.0,60,50),
('Palm Reversal','Counter a close attack during a short timing window.',1.0,9,15),
('Thread Knife','A ranged knife marks a target for your next close strike.',0.7,8,10),
('Quiet Breath','Recover health while out of direct enemy focus for two seconds.',0.9,20,20),
('Shadow Crossing','Move through a nearby enemy position to its far side; walls remain solid.',0.5,14,15),
('Pinning Fan','Throw a cone of blades, slowing ordinary targets by 20% for three seconds.',1.0,14,20),
('Empty Scabbard','Interrupt a channel with a close feint and gain ten Focus.',0.5,12,10),
('Rescue Thread','Throw a line to an ally; both gain a short shield without forced movement.',0.9,20,20),
('Marked Silence','A marked enemy deals 10% less damage for five seconds; bosses retain necessary calls.',0,20,25),
('Smoke Circle','A ground smoke patch reduces enemy ranged accuracy for four seconds.',0,24,25),
('Cut the Binding','Remove a movement restraint from self or one nearby ally.',0,25,20),
('Returning Blade','A thrown blade returns along its path, hitting at most once in each direction.',1.4,16,20),
('Patient Opening','A well-timed dodge empowers the next strike within three seconds by 20%.',0,10,0),
('Moonfall Arc','Sweep a crescent through nearby targets; clear visual arc defines its reach.',2.0,24,35)]),
'Anima Weaver':('Flow','Directed Anima, layered control and readable spell shapes',[
('Tide Bolt','Launch a direct Anima projectile; a hit restores ten Flow.',1.0,0,0),
('Anima Barrier','A personal barrier absorbs damage for four seconds.',1.2,12,20),
('Ember Lance','A narrow twelve-metre line attack; cover blocks the lance.',1.4,12,20),
('Flow Arrest','Interrupt one channel and slow its ordinary caster for two seconds.',0.6,16,20),
('Convergence','Gather power for two seconds, then burst in a marked five-metre circle.',2.4,30,40),
('Refracting Shelter','A six-second allied dome reduces incoming projectile damage by 25%.',0,35,35),
('Horizon Fold','Compress a visible patch of existing Anima into a major burst; no portal or dimensional travel.',3.1,60,50),
('Frost Thread','A projectile slows a target by 25% for three seconds.',0.8,8,15),
('Resonant Step','Move five metres along a clear visible line; cannot pass through walls.',0,14,15),
('Mending Current','Restore health to self or one ally.',1.0,18,20),
('Grounding Pin','Anchor a small field that weakens incoming area damage by 10%.',0,18,20),
('Split Ray','Hit up to three visible targets in a narrow fan.',1.2,14,20),
('Return to Flow','Recover 25 Flow after a one-second vulnerable channel.',0,20,0),
('Counter Pattern','Reduce one incoming spell by 40% during a short reaction window.',0,18,15),
('Scorch Lattice','A marked ground grid damages enemies remaining in it for four seconds.',1.6,20,25),
('Tidal Lift','Briefly lift ordinary enemies; bosses instead lose five percent movement speed.',0.6,20,25),
('Shared Barrier','Extend half of a newly made barrier to a nearby ally.',0.6,20,20),
('Clear Circuit','Remove one harmful damage-over-time effect from a friendly target.',0,24,20),
('Refraction','Your next direct bolt can rebound once to a different enemy.',0.6,12,15),
('Quiet Center','A stationary channel restores health and Flow while reducing your outgoing damage to zero.',1.5,30,0)]),
'Ranger':('Focus','Range, terrain reading and deliberate monster hunting',[
('Field Shot','Aimed shot at a visible target; restore ten Focus on hit.',1.0,0,0),
('Sidestep Line','Reposition five metres and ready the next aimed shot.',0,12,10),
('Marked Prey','Mark one enemy and interrupt its active channel; your next four shots gain 10% damage.',0,16,15),
('Snare Line','Place a visible trap that roots an ordinary enemy for two seconds.',0.6,18,20),
('Piercing Volley','Fire through up to three lined-up enemies, stopping at solid cover.',2.0,25,30),
('Hunters Shelter','A six-second camp ward reduces incoming ranged damage by 20%.',0,35,30),
('Horizon Shot','A slow, clearly aimed attack at a visible weak point; cannot fire through world geometry.',3.2,60,50),
('Barbed Trail','A hit applies modest damage over four seconds, with a visible duration.',0.9,10,15),
('Close Quarters','A quick weapon strike pushes an ordinary attacker back.',0.8,8,10),
('Field Dressing','Restore health after one second of uninterrupted preparation.',1.0,18,20),
('Watchful Flare','Reveal camouflaged threats in a small area without revealing every map secret.',0,20,15),
('Disrupting Shot','Interrupt a visible channel.',0.7,14,15),
('Bounding Retreat','Jump backward along clear ground; no automatic leap from a cliff.',0,16,15),
('Split Aim','Two quick shots at separate marked enemies.',1.4,14,20),
('Tripwire','A short placed line staggers the first ordinary enemy crossing it.',0.8,18,20),
('Steady Hands','For five seconds aiming movement penalty is halved and recoil reduced.',0,24,20),
('Covering Fire','Suppress an enemy, reducing its outgoing damage by 10% for four seconds.',1.1,20,25),
('Trail Companion','Signal active companions to regroup and gain a small shield; does not summon a third.',0.8,24,20),
('Exposed Seam','A weak-point hit lowers target armor by 8% for four seconds.',0.8,14,20),
('Storm of Fletching','A marked volley covers a small area for three seconds.',2.0,30,35)]),
'Warden':('Resolve','Close protection, useful recovery and accountable force',[
('Oathstrike','A close strike restores twelve Resolve.',1.0,0,0),
('Interpose','Shield self or an ally within ten metres against incoming damage.',1.3,12,20),
('Restoring Pulse','Heal nearby allies and self in a four-metre circle.',1.0,16,25),
('Sanctuary','Create a six-second ground ward that reduces damage by 20%.',0,25,30),
('Judged Advance','Move to a visible target and interrupt its active channel.',1.2,18,25),
('Shared Burden','For six seconds, convert a quarter of protected allies incoming damage into a capped personal shield cost.',0,35,35),
('Unbroken Promise','A major ward shields the party and empowers your next close hit.',2.8,60,50),
('Shield Rim','Strike in a short arc and stagger ordinary foes.',1.0,10,15),
('Mending Hand','A focused single-target heal.',1.3,14,25),
('Clear Oath','Remove a movement restraint or one damage-over-time effect.',0,24,20),
('Courage Bell','Reduce fear-like control duration for nearby allies for five seconds.',0,24,20),
('Anchored Step','A controlled advance resists ordinary knockback.',0.7,14,15),
('Returning Light','A direct strike restores a small amount of health to the lowest-health nearby ally.',0.6,12,20),
('Holdfast','A personal guard reduces the next heavy hit by 40%.',0,16,20),
('Shelter Route','Place a short safe corridor reducing environmental damage by 15% for six seconds.',0,25,25),
('Quiet Vigil','Out of direct threat, channel a substantial self heal.',1.8,30,20),
('Rebuke','Interrupt a channel at close range and recover ten Resolve.',0.6,14,10),
('Stalwart Reach','Extend your next protection technique to a second nearby target.',0,20,20),
('Common Ground','A ward also grants 10% movement speed to retreating allies.',0,24,20),
('Dawns Edge','A committed strike deals additional damage against a staggered enemy.',2.0,25,35)]),
'Wildcaller':('Bloom','Living terrain, patient control and renewal without transformation reversal',[
('Thorn Dart','Direct thorn-shaped Anima strike restores ten Bloom.',1.0,0,0),
('Root Snare','Roots hold an ordinary enemy for two seconds.',0.6,12,15),
('Restoring Grove','A small ground patch heals allies over five seconds.',1.2,18,25),
('Predators Call','A projected cry weakens enemy outgoing damage by 10% for four seconds.',0,18,20),
('Thornburst','Burst thorns in a cone and interrupt channels.',1.8,20,30),
('Living Shelter','A temporary barrier grows around a marked patch for six seconds; it cannot block allies.',0,35,35),
('Crown of Renewal','A large pulse heals allies and damages nearby enemies; it does not undo permanent mutations.',2.5,60,50),
('Vine Step','A short clear-ground dash leaves a slow field behind.',0.5,14,15),
('Barkskin','Reduce incoming direct damage by 25% for four seconds.',0,16,20),
('Seed of Return','Place a heal that triggers when the target next takes significant damage.',1.0,18,20),
('Spore Veil','A marked patch weakens enemy ranged attacks by 15%.',0,20,20),
('Briar Lash','A mid-range strike briefly slows an enemy.',1.1,12,20),
('Clean Spring','Remove one damage-over-time effect from a friendly target.',0,24,20),
('Waking Roots','An existing snare pulses once more for damage, without extending hard control.',0.9,18,20),
('Canopy Shade','A six-second ward reduces elemental environmental damage by 15%.',0,25,25),
('Quiet Germination','Convert a one-second pause into 25 Bloom.',0,20,0),
('Thorn Guard','The next blocked hit returns modest damage, once per cast.',0.8,18,20),
('Shared Harvest','Your next single-target heal also heals you for half its amount.',0,24,20),
('Rooted Warning','Reveal nearby moving threats in foliage for five seconds.',0,20,15),
('Wild Crescendo','Several visible seed bursts strike a targeted area over three seconds.',2.0,30,35)]),
'Artificer':('Charge','Prepared devices, repairs and precise network disruption',[
('Arc Rivet','Fire a mechanical Anima bolt; hits restore ten Charge.',1.0,0,0),
('Deploy Sentry','Place a temporary stationary sentry for eight seconds; only one class sentry at a time.',1.4,16,25),
('Field Patch','A close repair pulse heals self or a friendly target; living targets receive a medical field, not mechanical conversion.',1.0,16,20),
('Disruptor Spike','Interrupt an enemy channel with a short-range device.',0.7,14,20),
('Overdrive','For eight seconds increase deployed device speed by 20%.',0,35,35),
('Shelter Assembly','Deploy a six-second shield emitter with a readable five-metre boundary.',0,35,35),
('Concord Engine','A major temporary assembly bursts damage and then folds away; not Mother or a new permanent companion.',3.0,60,50),
('Scout Mote','Send a short-lived scout along a visible path to mark threats; no new combat follower slot.',0,20,15),
('Spring Step','A five-metre clear-ground assisted dash.',0,14,15),
('Magnetic Snare','A marked pad slows ordinary enemies for three seconds.',0.6,14,20),
('Salvage Recall','Recover the class sentry early and regain half its remaining resource cost.',0,10,0),
('Pressure Burst','A cone burst knocks ordinary attackers away.',1.1,14,20),
('Grounding Rod','Reduce nearby incoming elemental damage by 15% for six seconds.',0,24,25),
('Safety Clasp','Remove one restraint from an ally and give a small shield.',0.7,24,20),
('Relay Bolt','Hit a target, then relay to one different nearby target.',1.4,16,20),
('Emergency Cell','Restore 25 Charge after a vulnerable one-second setup.',0,20,0),
('Tracer Rivet','Mark an enemy; allied hits reveal a weak-point indicator without bonus damage stacking.',0.7,16,15),
('Reinforced Housing','The next deployed device resists one ordinary interruption.',0,20,20),
('Rescue Winch','Brace a friendly character against knockback; never pull unwilling players.',0,22,20),
('Pressure Lattice','Place a visible ground grid that pulses over three seconds.',2.0,28,35)])}

abilities=[];nodes=[];classrows=[]
area_names={'Earthbreaker','Hold the Line','Sweeping Reach','Rallying Call','Aftershock','Banner of Return','Faultline','Meteor Dive','Pinning Fan','Smoke Circle','Moonfall Arc','Ember Lance','Convergence','Refracting Shelter','Horizon Fold','Grounding Pin','Scorch Lattice','Tidal Lift','Hunters Shelter','Watchful Flare','Trail Companion','Storm of Fletching','Restoring Pulse','Sanctuary','Shared Burden','Unbroken Promise','Shield Rim','Courage Bell','Shelter Route','Common Ground','Restoring Grove','Predators Call','Thornburst','Living Shelter','Crown of Renewal','Vine Step','Spore Veil','Waking Roots','Canopy Shade','Rooted Warning','Wild Crescendo','Deploy Sentry','Shelter Assembly','Concord Engine','Pressure Burst','Grounding Rod','Pressure Lattice'}
target_overrides={'Split Ray':3,'Refraction':2,'Shared Barrier':2,'Split Aim':2,'Piercing Volley':3,'Stalwart Reach':2,'Iron Arc':2,'Rescue Rush':2,'Rescue Thread':2,'Relay Bolt':2,'Returning Light':2,'Shared Harvest':2}
signature_levels=[1,5,10,20,35,60,80]
tree_levels=[2,4,8,12,16,24,30,40,50,65,70,85,90]
for ci,(name,(resource,identity,defs)) in enumerate(classes.items(),1):
    cid=f'CL{ci:02}'
    classrows.append(dict(id=cid,name=name,resource=resource,identity=identity,starting_health=100,resource_max=100,solo_capable=True))
    for j,(title,effect,power,cd,cost) in enumerate(defs):
        aid=f'{cid}_A{j+1:02}';signature=j<7
        level=signature_levels[j] if signature else tree_levels[j-7]
        abilities.append(dict(id=aid,class_id=cid,name=title,level=level,kind='signature' if signature else 'tree',effect=effect,coefficient=power,cooldown=cd,resource_cost=cost,base_reach_m=3 if name in ['Warrior','Ninja','Warden'] else 22,max_targets=target_overrides.get(title,5 if title in area_names else 1),target_shape='Use the explicit field/cone/line in effect text; no invisible splash' if title in area_names else 'Single target unless the effect explicitly names additional targets',rank_effect='+6% coefficient per rank after first; zero-coefficient techniques gain +0.25 seconds duration per rank, capped at +1 second',ranks=1 if signature else 5,point_cost=0 if signature else 1))
        if not signature:nodes.append(dict(id=f'{cid}_N{j-6:02}',class_id=cid,ability=aid,type='technique',level=level,max_ranks=5,prerequisite=None,effect='Learn technique at rank one, then apply the technique rank rule.'))
    for k,(label,effect) in enumerate([
        ('Deliberate Force','Increase damage/healing coefficient of one selected technique by 2% per rank.'),
        ('Efficient Pattern','Reduce selected technique resource cost by one per rank, minimum five; zero-cost basics unchanged.'),
        ('Ready Again','Reduce selected technique cooldown by 1% per rank, minimum one second; basic attacks unchanged.'),
        ('Steady Practice','Reduce incoming damage during that technique windup by 1% per rank.'),
        ('Clear Reach','Increase selected ranged technique reach by 1% per rank; melee gains 0.02 metres per rank.'),
        ('Shared Purpose','Increase selected protection/heal coefficient by 2% per rank; damaging techniques cannot receive this bonus.')],1):
        nodes.append(dict(id=f'{cid}_M{k:02}',class_id=cid,ability=None,type='improvement',level=10*k,max_ranks=5,prerequisite='One learned applicable technique',effect=effect))
    for k,(label,effect) in enumerate([
        ('First Promise','First signature survival technique additionally shields for 5% maximum health, once per thirty seconds.'),
        ('Second Promise','Signature interrupt refunds ten resource on a successfully interrupted enemy.'),
        ('Third Promise','Your signature field duration increases by one second; identical fields still use the strongest effect.'),
        ('Fourth Promise','Your basic attack gains 5% coefficient while below 25 resource.'),
        ('Last Promise','Final signature technique restores 5% maximum health after its full sequence completes.')],1):
        nodes.append(dict(id=f'{cid}_C{k:02}',class_id=cid,ability=None,type='capstone',level=[90,92,95,98,100][k-1],max_ranks=1,prerequisite='Forty invested class points',effect=effect))
save('classes',classrows);save('class_abilities',abilities);save('class_tree_nodes',nodes)
save('class_point_progression',[dict(level=l,grant=1 if l%2==0 else 0,cumulative=l//2) for l in range(1,101)])
text='# Classes and abilities\n\nSeven class identities remain available to every people. These are new design specifications, not claims that prototype animations or abilities already implement them. Existing Warrior/Ninja assets should be compared against these functions before replacement. Damage/healing coefficients, costs and cooldowns use [Game rules](01-Game-Rules.md). A successful support action earns combat XP and encounter credit.\n\n'
for c in classrows:
    text+=f'## {c["name"]}\n\n{c["identity"]}. Resource: {c["resource"]}.\n\n'
    text+=table(['Level','Technique','Effect','Power / recovery / cost'],[(a['level'],a['name'],a['effect'],f'{a["coefficient"]} / {a["cooldown"]}s / {a["resource_cost"]}') for a in abilities if a['class_id']==c['id']])+'\n\n'
text+='## Tree allocation\n\nEach class has thirteen five-rank technique nodes, six five-rank improvement nodes and five one-rank capstones. Together these offer 100 possible points against 50 earned, so a capped character chooses half the available investment. Seven signature techniques are free. Improvements apply to a selected eligible technique and can be reassigned with a free tree reset outside combat; switching classes still requires the paid trainer. The six improvements and five capstones have explicit effects in [tree data](data/class_tree_nodes.csv). Capstones require forty invested points, not an unchosen class specialization.\n\nReach, shape and maximum targets in each effect sentence override catalog defaults. Zero coefficient does not mean the action is ineffective: a ward or resource action uses its stated percentage, duration or resource amount. Applying the same shield replaces a weaker remainder rather than stacking unbounded layers. Over-time coefficients are total over the stated duration.\n'
(ROOT/'04-Classes-and-Abilities.md').write_text(text,encoding='utf-8')
print(f'{len(classrows)} classes, {len(abilities)} abilities, {len(nodes)} tree nodes')
