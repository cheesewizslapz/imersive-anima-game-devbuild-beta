"""Class-independent field techniques for all seventeen general skills."""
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

# Each tuple defines a distinct visible work action rather than another combat class.
specs={
'Fishing':[
 ('Current Window','Reveal up to three active native fishing pockets within twelve metres for fifteen seconds; no new pocket is spawned.'),
 ('Stillwater Cast','For the next valid cast within twenty seconds, reduce current-driven drift by twenty percent; catch rarity is unchanged.'),
 ('Shoal Turn','Guide fish already in one active pocket toward the reachable casting edge for fifteen seconds; do not generate fish or bypass the required equipment.')],
'Cooking':[
 ('Even Ember','Steady the next recipe batch for a ten percent reduction in its work time; full ingredients are still required.'),
 ('Savor Reading','Compare three unlocked native ingredient alternatives at the hearth and identify the next dish they can actually make; no recipe or ingredient is created.'),
 ('Shared Simmer','Prepare up to three selected batches in one attended sequence; reserve all ingredients first and award only the completed batches.')],
'Mining':[
 ('Vein Listening','Reveal up to three permitted nearby deposit faces within twelve metres, using outline and shape as well as color.'),
 ('Fracture Pin','Prepare one existing deposit for a fifteen percent reduction in the next extraction work time; no bonus rarity or duplicated yield.'),
 ('Measured Break','Work up to three adjacent eligible deposits within eight metres in one attended sequence, stopping for threats and respecting remaining yield.')],
'Smithing':[
 ('Heat Memory','Hold the chosen native stocks working heat for the next batch, reducing its work time by ten percent.'),
 ('Matched Blanks','Prepare two identical stock batches together; consume both complete input lists and retain each actual output count.'),
 ('Resonant Hammering','Attend up to three selected forge batches in sequence with a fifteen percent work-time reduction; recipes and materials remain mandatory.')],
'Crafting':[
 ('Joining Sight','Show alignment and load-contact outlines for up to three adjacent proposed building pieces for fifteen seconds. Ordinary placement preview remains available to everyone.'),
 ('Held Assembly','Assemble up to three adjacent selected pieces as one attended job after reserving every required component and checking ownership permissions.'),
 ('Pattern Bench','Complete up to five queued identical small-component batches in one attended bench sequence; stop if the player leaves or threat interrupts the work.')],
'Runecraft':[
 ('Quiet Trace','Steady the next eligible inscription for a ten percent work-time reduction; the chosen effect and required blank remain unchanged.'),
 ('Paired Inscription','Prepare two identical rune batches with both full input lists reserved; no free copied rune.'),
 ('Resonance Reading','Test up to three unlocked runes against one selected equipment preview, showing valid effects and stacking conflicts without consuming or duplicating them.')],
'Gemcutting':[
 ('Inner Light','Reveal the useful internal cut planes of the selected native crystal, reducing the next cut work time by ten percent.'),
 ('Facet Pair','Cut two matching crystal batches in one attended sequence; reserve both rough inputs and retain normal output counts.'),
 ('Prism Trial','Preview up to three owned cut crystals in a selected gear loadout and expose real stat changes. Free ordinary swapping remains available before this skill unlock.')],
'Woodcutting':[
 ('Grain Whisper','Identify up to three mature permitted harvest stems within twelve metres; do not mark civic supports or World Tree growth.'),
 ('Set the Fall','Prepare one eligible stem so its next timber recovery takes fifteen percent less work time. No bonus log is spawned.'),
 ('Woven Harvest','Work up to three nearby permitted mature stems within eight metres in one attended sequence, accounting for each stems remaining yield.')],
'Firemaking':[
 ('Ember Hold','Steady the next prepared fuel batch for a ten percent reduction in its work time; consume the complete normal ingredient list.'),
 ('Clean Draft','Stabilize one owned or permitted hearth for twenty seconds, reducing eligible cooking or smithing work time by ten percent. Same-stat work bonuses use the strongest source.'),
 ('Bounded Flame','Prepare up to three selected fuel batches together or safely contain one explicitly designated service-task fire; never extinguish a scripted threat from outside its encounter rules.')],
'Foraging':[
 ('Growth Reading','Reveal up to three mature usable native growths within twelve metres with species-identifying cues; no automatic rare plant creation.'),
 ('Gentle Separation','Harvest one existing mature patch with a fifteen percent reduction in work time while leaving its regrowth state intact.'),
 ('Gathering Weave','Collect up to three reachable mature patches in one attended sequence, with individual yield and ownership checks.')],
'Alchemy':[
 ('Clear Reaction','Steady the next valid mixture and reduce its work time by ten percent; its fixed output and input list stay unchanged.'),
 ('Twin Vessels','Prepare two identical recipe batches together, reserving all ingredients and recording their outputs independently.'),
 ('Extract Reading','Compare up to three unlocked brew results using the owned extracts, showing their actual buff categories and stacking conflicts before crafting.')],
'Farming':[
 ('Root Listening','Show the actual moisture and maturity of up to six owned nearby planted beds for fifteen seconds; these values are not otherwise concealed from normal inspection.'),
 ('Water Thread','Water up to three adjacent permitted beds from one valid water connection, using the same total supply as individual tending.'),
 ('Seasoned Hands','Harvest and replant up to six mature owned beds in an attended sequence, reserving real seed stock and leaving unready beds intact.')],
'Hunting':[
 ('Track Impression','Highlight up to three recent lawful spoor marks within twelve metres, showing direction without revealing every animal on the map.'),
 ('Quiet Approach','For fifteen seconds, reduce ordinary animals awareness distance by fifteen percent outside combat. No invisibility, boss reset or effect on unwilling players.'),
 ('Field Accounting','Process up to three reachable legitimate carcass/sample claims in an attended sequence; mark each resolved claim so reconnecting cannot duplicate it.')],
'Relic Recovery':[
 ('Context Echo','Reveal up to three reachable traces at the selected survey site, with ordinary corroborating evidence retained in the record.'),
 ('Steady Lift','Reduce one already-braced permitted recovery stages work time by fifteen percent; no telekinetic removal of an unsupported historical structure.'),
 ('Layered Record','Document up to three exposed finds together, retaining each context, permission, custodian and completion state.')],
'Anima Tending':[
 ('Flow Listening','Show direction and actual pressure at up to three accessible fittings within twelve metres, without changing circulation.'),
 ('Quiet Bypass','Hold one pre-authorized isolated bypass steady for twenty seconds during a repair. Does not open unknown gates or reverse a mutation.'),
 ('Balanced Working','Attend up to three isolated maintenance tasks in one sequence after their safety checks and materials are met. Stop when a task reports an unsafe feed.')],
'Agility':[
 ('Footing Sense','Mark the next three valid footholds on the selected optional practice route for fifteen seconds; no new wall-climbing ability or hidden main-path requirement.'),
 ('Bough Poise','After the elven climbing introduction, hold one valid climbing rest for ten extra seconds. Before that introduction, use this as a ten-second balance rest on a supported practice beam.'),
 ('Route Echo','Show the last safe checkpoint and next three valid route markers on the current practice course; it does not teleport the player or reveal the World Tree through foliage.')],
'Beastkeeping':[
 ('Patient Greeting','For fifteen seconds, reduce the approach stress of one eligible willing nonhostile animal. It cannot tame a hostile boss or override ownership.'),
 ('Shared Routine','Attend the next legitimate care steps for both active companions together, reserving each animals required supplies and respecting unmet needs.'),
 ('Homeward Cue','Ask one owned, willing noncombat companion to return along a verified safe nearby path to its designated shelter. No autonomous off-map economy, instant teleport or extra active companion slot.')]
}
rows=[]
for skill in load('skills'):
    for j,((name,effect),level,cd) in enumerate(zip(specs[skill['name']],[15,40,75],[45,90,180]),1):
        rows.append(dict(id=skill['id']+f'_UTILITY_{j:02}',skill=skill['id'],name=name,level=level,effect=effect,cooldown_seconds=cd,resource_cost='No class combat resource cost. Required task ingredients, water, seeds or recipe components are reserved and consumed normally.',learn_rule='Automatically available at this general skill level; no class point or profession specialization purchase.',activation='A deliberate field/tool action. Skills may be represented with restrained Anima effects where lore supports it; normal manual actions remain useful.',interrupt='Interrupt before commitment returns reserved materials; completed sub-results remain committed once. Cannot continue unattended through combat.',xp_rule='No XP for activating the utility itself. Legitimate completed harvests/tasks/batches use the normal skill record once.',speed_cap='Use the strongest same-stat work bonus; total ordinary practice/work speed benefit is capped at thirty percent.',reference='37-General-Skill-Field-Techniques.md'))
save('skill_utility_actions',rows)
unlocks=load('skill_unlocks')
for u in unlocks:
    u['utility_ids']=[a['id'] for a in rows if a['skill']==u['skill'] and a['level']==u['level']]
save('skill_unlocks',unlocks)
doc='''# General skill field techniques

Dragonwilds is a reference for useful skill actions that change how the player interacts with the world. These 51 original field techniques add three milestones to every existing general skill at levels 15, 40 and 75. They do not add another combat skill, class specialization or separate point currency. The ordinary skill loop, recipes and native resources remain the foundation.

Every class can use these techniques after training the relevant general skill. Cooldowns start at 45, 90 and 180 seconds for the three milestones. They do not consume a class combat resource, but recipe inputs, seeds, water and lawful harvest capacity remain real requirements. Utility activation itself awards no XP. Completed work uses normal skill XP once. Boundaries, source ownership, material reservation and interruption rules prevent duplication or free off-screen production.

Movement techniques retain the agreed later elven climbing introduction. Observation does not reveal the hidden World Tree through terrain. Preparing native wood does not permit cutting the World Tree. Batch tools do not become autonomous NPC simulation.

'''
for skill in load('skills'):
    doc+='## '+skill['name']+'\n\n'
    for a in [a for a in rows if a['skill']==skill['id']]:doc+=f'- Level {a["level"]}: **{a["name"]}**. {a["effect"]} Cooldown {a["cooldown_seconds"]} seconds.\n'
    doc+='\n'
doc+='''## Reference and interpretation

Jagex's [Dragonwilds magic guide](https://runescapedragonwilds.help.jagex.com/hc/en-gb/articles/33785973124497-Using-Magic) describes viewing locked and unlocked spells, their casting information and cooldowns, and inspecting progression through the Skills tab. Its [roadmap discussion](https://dragonwilds.runescape.com/news/kuldras-saga-the-roadmap-update) describes skill actions and traversal challenges as ways to change interaction rather than offering only statistical increments. Our application is the linked skill book and original field-technique milestones, not its rune list, exact spells or survival rules.

These are numerical starting designs for feel tests. The [skill book](Skill-Book.html) displays them alongside all one hundred levels, all recipe requirements and ordinary action rules. Effects that compare owned items are conveniences; ordinary tooltips, ingredient lists and unrestricted gem swapping remain available before these unlocks.
'''
(R/'37-General-Skill-Field-Techniques.md').write_text(doc,encoding='utf-8')
print(f'{len(rows)} general-skill field techniques across seventeen skills')
