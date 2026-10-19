from build_catalogs import ROOT, DATA, REVIEW, save, table
import build_catalogs
build_catalogs.WRITE_ENABLED=True
import json,re

# Six playable stages per approved headline arc. Semicolons separate actions,
# not six new headline quests. The final stages preserve the approved outcome.
arcs=[
('A Fire of Your Own',1,5,'R01','Bartle','Leave home with an ordinary personal reason; choose a keepsake and hear a short family farewell|Follow a usable path to a first camp and inspect its water and shelter|Take a modest local hunt or supplied-food alternative without an XP grind|Prepare camp and enjoy a quiet view before the sky changes|Survive the dragon-demon clash by reaching marked solid shelter; never fight either manifestation|At dawn assess damage, recover personal supplies and choose the road toward help','The impossible creatures are a personal memory, not identified as Salarn.'),
('The Road Without Lanterns',5,10,'R01','Bartle','Find Bartle holding a frightened pack animal beside a stranded wagon|Secure the immediate approach from a small hostile scavenger group|Recover three marked cargo pieces from reachable ground; the animal is already safe|Choose which repaired load goes first while Bartle explains who actually needs it|Bring the wagon through two secure stages rather than following a slow escort for miles|Arrive at Old Crown Ford, receive fair payment and meet Elda through useful work','Bartle becomes a recurring friend; no automatic chosen-one commission.'),
('A Place at the Table',10,17,'R01','Elda Marsh','Help Elda choose a practical gathering space and notice an unclaimed place|Meet Jory and Ketta while they disagree about a shelter joint|Test two actual parts under a visible load; let both craftspeople contribute|Take a local paid excursion or use public supplies to complete the gathering preparation|Share the meal with optional short conversations and learn why Nell is absent|Read Iven\'s account beside the waiting family\'s dates; accept a careful inquiry','The town matters before its workers become an objective.'),
('Beyond the Warning Stones',17,24,'R02','Ketta','Plan an outing from town while optional local branches remain safe to take|Follow work marks and compare a warning stone with the route map|Clear a territorial pack from a broad approach with a visible retreat path|Establish an outer camp with Ketta\'s crew and inspect the abandoned tools|Observe heavy-animal damage but discover the lower entrance was barricaded from outside|Report the actionable rescue lead and dispatch supplied rescue support without optional detours','An animal does not explain the barricade; the rescue starts only once a route is known.'),
('Beneath the Watchtower',24,31,'R02','Nell','Enter the lower halls and secure a stable return threshold|Move through hostile work passages while a supported crew braces the approach|Confront Cistern Maw where its burrowing threatens the route|Reach Nell\'s refuge, count survivors and learn her safe passage marks|Open the practical escape while Nell leads people and workers hold braces|Return the crew to their families before opening optional older meeting-hall exploration','Rescue completed; Iven\'s abandonment is evidenced; inactive gateway remains inactive.'),
('The Last Lantern',31,38,'R02','Elda Marsh','Compare Nell\'s account with Iven\'s contract and revoke his control lawfully|Gather a supported depot team with clear assignments and public supplies|Fight Iven\'s paid enforcers on the work approach; allow surrender|Deal with the smoke and fire while Jory leads people toward a usable exit|Draw Briarback away from trapped workers and defeat or drive it from the escape corridor|Secure the depot and account for every dispatched worker before announcing the road open','Iven loses the site; no new divine conspiracy is invented.'),
('A Road with Your Name',38,40,'R01','Bartle','Walk the reopened road with the first scheduled convoy in safe conditions|See workers use repaired spaces and choose optional individual follow-ups|Attend a gathering with the people actually helped; missing side quests do not erase the victory|Receive a useful equipment choice and a Guild recommendation for completed work|Travel with Bartle toward the regional city and see the scale increase gradually|Enter Confluence, gain time to explore shops and services, then notice the Guild\'s paid investigation','The regional arc has its own ending; the job starts at forty, not twenty.'),
('Someone Has to Look',40,45,'R03','Maren','Take the Guild contract and record what it asks: causes, affected routes and remaining risk|Walk Hal\'s landing, Wenna\'s curved crop boundary and Tobin\'s bird-fall site; distinguish testimony from rumor|Compare Sera\'s lookout bearing and timing to establish the upland basin|Meet Maren cooperatively and combine downstream accounts with her close observations|Secure Steamcut\'s work approach and defeat the territorial scavenger while workers reach the outlet|Help remove the rockfall diversion and verify normal downstream temperature before carrying the next lead','Hal\'s surge has a physical explanation; scale and crossing traces suggest a clash, not identities.'),
('Beneath the Still Water',45,51,'R04','Pellow','Meet Pellow at the surface landing and use the supported visitor route|Enjoy the concealed city and its ordinary work before accepting the district task|Compare catchment records and help move stores to an already prepared refuge|Traverse the Drowned Causeway past older human foundations and a later war memorial|Confront the altered junction animal and protect the crew restoring regulated circulation|Visit the safe district, share a meal and receive a documented introduction to Nimra','The enclosure is reliable again; transformed ecology remains transformed.'),
('The Roots of the Oath',51,60,'R05','Nimra','Follow the public approach and recognize that old streets predate the tree|Help Nimra measure the blocked channel and establish a safe bypass|Secure a caretaker work route without promising a cure for the altered resident|Compare water records, field evidence and public historical exhibits|Attend accountable archive sponsorship with independent evidence rather than a reputation quota|Examine the sealing record and discover one soul split into dragon and demon by Ashkarath\'s chaos strike','The identity reveal occurs around sixty; restoration is a testable possibility, not a proven miracle.'),
('A Place in Their Own Country',60,65,'R03','Jory Fen','Return to familiar Confluence and notice seizures and displacement without erasing ordinary life|Witness Holt\'s coercion of Jory and help protect people immediately affected|Gather testimony and support a public hearing while Elda and Corin disagree over authority|Obtain resident permission and follow old repair records through the Foreign Quarter|Help Tilli secure a regulated communication circuit and protect a functioning Little Sentinel|Hear Mother\'s evacuation question, supply the date and learn why deep engineering records matter','Human representation gains a concrete foothold; Mother\'s full combat body remains dormant.'),
('The Debt Under the Mountain',65,70,'R07','Brannoch','Arrive at the Great Gate, meet living workshops and record promised crews|Descend the loading floor with a supported expedition and confront a specific extortion gang|Reach the engineering archive through displaced deep creatures; Snig remains optional|Hold the network work boundary against the great lower-route terror|Perform a small isolated interruption test on hostile shaping, recording both failure limits and success|Return with verified readings and see Brannoch dispatch actual engineers to the next job','The kill opening and restoration method gain early evidence, not a late artifact.'),
('The Names Beneath the Scars',70,74,'R08','Vesk','Visit Vesk\'s settlement and hear both Skarra\'s reverence and residents\' safety needs|Secure a western route and observe the dragon protecting something briefly before the curse reasserts|Travel to the current Fire Country hold and see ordinary life alongside martial power|Work with Mazka to protect a refuge while Gorrum demands a force-first solution|Observe the demon\'s response to a controlled signal, with a safe retreat if it fails|Return both independent observations and secure local consent for future nonlethal soul operations','Dragonites and orcs retain agency; neither homeland exists merely to supply a key.'),
('The City Above the Storm',74,79,'R10','Hesta','Ascend through inhabited lower terraces and enjoy the long-awaited capital|Meet Hesta and verify copies of the seizure order with named witnesses|Bring human residents, dwarf engineers and Asgardian custodians to an authorized hearing|Protect lawful inspectors after Varrek\'s retainers attempt an unauthorized removal|Confront Holt and keep workers safe while Jory chooses protection over revenge|Record joint instrument custody, enforce immediate withdrawal and establish Hesta\'s independent role','Documents matter because authorities and crews act on them; the whole war does not vanish overnight.'),
('The Promises We Can Keep',79,80,'R03','Elda Marsh','Present verified findings to people empowered to commit their own crews|Record instrument custody, resident consent, supply amounts and safe-work limits|Test one protected convoy route and fix a concrete dispatch problem|Lead the first joint relief operation with parallel solo-compatible assignments|Confirm supplies and crews actually arrive instead of accepting stamped promises|Take a quiet interval with recurring friends before the final chapter begins','A provisional operational coalition exists; player choices still matter within it.'),
('The Guardian Stands',80,84,'R06','Tilli','Bring the coalition\'s specialists to Mother\'s cradle with consent and clear stop conditions|Secure the Children\'s Forge connections against salvage intruders|Protect repair crews through hazardous work halls and isolate the independent failed assembly|Test low power, then ask Mother to choose the first controlled deployment|Help her swarms shield a working crew and strike a real threat in coordinated waves|Recover damaged units, record costs and confirm she can support fragment operations','Mother returns as intelligent combat partner, not an invulnerable solution or a loot dispenser.'),
('The Western Fragment',84,89,'R08','Vesk','Return to the known western community and verify refuge readiness|Secure observation points and place tested restraints with local crews|Fight through the dangerous approach while Mother holds the work boundary|Confront the dragon form, interrupt the chaos windows and preserve the soul within|Divert separated chaos into prepared nonliving carriers and observe a brief coherent response|Secure the protected half and keep residents informed of the operation\'s actual limits','The dragon confrontation is an enormous rescue; no dragon corpse or permanent biological reversal.'),
('The Fire Country',89,94,'R09','Mazka','Confirm Mazka\'s refuge decisions and protect the ash-country crew route|Clear the Ashen Spillway barricade and defeat its great plated kilnback|Inspect an outer station while the demon moves elsewhere; never abandon an announced drowning timer|Confront the demon with Mother and local support, interrupting the curse without destroying the soul|Repeat the measured carrier test and secure the second protected half|Show both sets of results to the coalition and commit to a rehearsed reunion working','Second soul half is preserved; Gorrum\'s fighters and residents have meaningful protective roles.'),
('The Last Working',94,97,'R11','Mother Sentinel','Bring both protected positions into the coordinated network without merging them prematurely|Inspect restraint stations, supply reserves and the isolated chaos-carrier chamber|Run a safe sample test proving separated chaos remains dangerous in nonliving stone|Rehearse a solo-compatible failed-station response and a retreat contingency|Prepare Mother\'s disruption teams using observed defense-rebuilding limits|Confirm actual crew arrivals and allow final ordinary visits before committing to the sustained operation','No essential technique is invented while the prison is already collapsing.'),
('The Battle at the Broken Seal',97,100,'R11','Mother Sentinel','Hold the approach as the damaged prison fails despite the coalition\'s contingency work|Fight the fully escaped Ashkarath while allies protect the two soul positions|Keep the coordinated working alive through an attacked station and complete chaos separation|Witness the two halves join into Salarn as the separate dragon and demon forms dissolve into reunited Anima|Lead the disruption of Ashkarath\'s rebuilding defenses while exhausted Salarn contests shaping and escape|Use your earned class power for the decisive killing strike, verify death, then return for a real homecoming','Ashkarath dies, Salarn lives whole, Mother survives with costs, and the world keeps its permanent scars.')]

npcs=json.loads((DATA/'npcs.json').read_text(encoding='utf-8'))
actorids={n['name']:n['id'] for n in npcs}
quests=[];stages=[]
for i,(name,lo,hi,region,giver,actions,result) in enumerate(arcs,1):
    qid=f'MQ{i:02}';steps=actions.split('|')
    quests.append(dict(id=qid,name=name,levels=[lo,hi],region=region,giver=actorids[giver],prerequisite=f'MQ{i-1:02}' if i>1 else None,source='Whole-Campaign-Quest-Refinement plus latest spoken ending',outcome=result,stages=[f'{qid}_{j:02}' for j in range(1,7)],first_clear_reward='A equip-level item choice' if hi in [40,60,80,100] else 'C equip-level item choice',class_xp=sum(round(180+35*l+4*l*l) for l in range(lo,hi))*0.65,repeat='Explicit challenge replay without duplicate first-clear reward',essential_skill_requirement=None))
    for j,action in enumerate(steps,1):
        stages.append(dict(id=f'{qid}_{j:02}',quest=qid,objective=action,entry=f'{qid}_{j-1:02}_complete' if j>1 else 'quest accepted',completion='Record authoritative objective success once; affected actors and supplied objects accounted for.',failure='Reset only the active encounter or work attempt to its safe entry checkpoint; keep prior evidence and completed stages.',co_op='Same-stage participants may opt into credit; solo uses supplied allies for parallel work.',urgency='continuous rescue/battle; suppress optional invitations' if (i in [5,6,17,18,20] and j in [3,4,5]) else 'local safe pause',world_consequence=result if j==6 else 'Local progress only; do not announce the final chapter outcome.',dialogue_actor=actorids[giver]))
save('main_quests',quests);save('main_quest_stages',stages)

audit=(REVIEW/'2026-10-16-Side-Quest-Refinement-Audit.md').read_text(encoding='utf-8-sig')
side=[]
for match in re.finditer(r'^\| S(\d+) ([^|]+)\| ([^|]+)\|',audit,re.M):
    num=int(match[1]);side.append(dict(number=num,name=match[2].strip(),activity=match[3].strip()))
revision=(REVIEW/'2026-10-16-Whole-Campaign-Quest-Refinement.md').read_text(encoding='utf-8-sig')
for m in re.finditer(r'### S(\d+) ([^\n]+)\n\n(.*?)(?=\n##|\Z)',revision,re.S):
    side.append(dict(number=int(m[1]),name=m[2].strip(),activity=m[3].strip()))
assert len(side)==93 and len(set(s['number'] for s in side))==93

# Specific actions expand the existing activity refinements. A paired second
# quest depends on its first; standalone work never gates the main campaign.
side_actions=[
('Gale','R01','Ask three nearby borrowers about the kettle; compare their accounts without accusing a thief; return the actual kettle from the last household'),
('Gale','R02','Inspect exposed inscription marks; set a supplied cover with Gale; copy the readable marks and leave the source intact'),
('Elda Marsh','R01','Read the permitted address and forwarding mark; ask Bartle which route still serves it; arrange delivery to the living household'),
('Bartle','R01','Receive the reply with permission; deliver during the next ordinary return; let the writer choose continued distance or contact'),
('Ketta','R01','Inspect Ketta and Orla\'s replacement parts; test each under its intended load; show why the mismatch is a use problem'),
('Orla','R01','Bring a supplied blank to the shared bench; help finish a fitting both makers accept; place both marks on the completed repair'),
('Jory Fen','R01','Compare the extra order with the gathering list; discover the quietly included household; obtain a supplied or self-cooked meal without public exposure'),
('Jory Fen','R01','Deliver the meal discreetly; make space at the next table; return to see the household included without a gratitude speech'),
('Pellow','R01','Walk the bank with both catch accounts; compare fish signs at three nearby places; identify the unusual animal without making either fisher foolish'),
('Pellow','R01','Find the animal at its actual habitat; document it or catch one lawful specimen; share the account and a meal'),
('Elda Marsh','R01','Inspect damaged beds and sheltered tracks; observe the young scavenger; show the gardener that it is not the dangerous vermin contract'),
('Elda Marsh','R01','Build a supplied garden boundary and safe alternate shelter; keep the creature\'s changed body unchanged; return to a usable garden'),
('Pem','R01','Compare the instrument against bell, bank and old post; discover which marker moved; realign the tool using a verified baseline'),
('Pem','R01','Walk the corrected route; place three supplied visible markers; watch a worker use the route without a lecture'),
('Orla','R01','Inspect the damaged tool and witness route; establish why the orc carried it to repair; present the concrete account to the accuser'),
('Orla','R01','Accompany the traveler to the practical job; help finish its ordinary purpose; allow a voluntary apology without forcing forgiveness'),
('Vesk','R01','Hear the traveling craftsperson\'s memorial commission; collect the supplied or personally gathered material; verify the intended recipient'),
('Vesk','R01','Inspect the finished piece; ask where it may be displayed; include the recipient\'s name and leave the grief private'),
('Breon','R01','Inspect the courier\'s actual parcel; compare the recipient\'s expectation with written terms; trace the disrupted delivery route'),
('Breon','R01','Agree a specific handover both accept; deliver the useful item; show the courier keeping a modest promise'),
('Leth','R01','Follow an old traveler\'s remembered path; compare a household object with an ordinary record; identify the friend\'s family without a lore quiz'),
('Leth','R01','Find the living relative after the road opens; hear their version of the song; preserve the relationship with consent'),
('Nell','R01','Hear two rescued workers\' different wishes; inspect surface and station work options; record the choices without another rescue'),
('Nell','R01','Help prepare each chosen workspace; deliver supported supplies; return later to see both livelihoods continuing'),
('Bartle','R01','Notice a visible detour above mist; reach it using ordinary footing; inspect the earlier camp and take a modest cache'),
('Old Tobin','R01','Inspect the supposedly haunted cupboard; follow small physical signs; relocate the clever animal without a fight'),
('Ketta','R02','Follow old working marks at Lantern Quarry; clear a bounded dangerous workface; recover a named personal token beside its context'),
('Elda Marsh','R01','Follow the maintained light; meet its living keeper; help replace a practical lamp fitting without a supernatural twist'),
('Jory Fen','R01','Inspect the empty trophy stand; trace its modest mix-up; return the prize and enter the optional contest'),
('Nell','R01','Accompany a worker\'s first safe return along the reopened road; let them choose a stopping place; finish without another ambush'),
('Hal','R03','Inspect hull and remaining fittings; recover reachable marked gear; agree which losses cannot be repaired today'),
('Hal','R03','Return after outlet safety is confirmed; help launch the first useful trip; see the improved landing without erasing ecological scars'),
('Maren','R03','Ask about an accessible note on her private map; check one living contact; accept that the first account remains incomplete'),
('Maren','R03','Verify the survivor\'s current address; arrange contact on their terms; add a living destination to Maren\'s map'),
('Pellow','R04','Compare the visitor\'s invitation with the hosts\' actual arrangement; find the dry meeting room; rescue only the misunderstanding'),
('Pellow','R04','Wait until district safety is secured; arrange a meal both households understand; let a minor storage mishap remain funny'),
('Ooli','R04','Listen to the permitted shell recording; ask the second household about the omission; compare both versions without declaring a universal spell'),
('Ooli','R04','Arrange a credited shared performance; include the second singer\'s verse; leave the song audible on later visits'),
('Leth','R05','Walk an old public courtyard; identify pre-root stone and later additions; find the former room\'s practical purpose'),
('Leth','R05','Compare household records and door marks; agree how to name earlier residents; reopen the space for its current use'),
('Breon','R03','Verify a former retainer\'s personal account; check his family address; help compose an answer without promising renewed service'),
('Hesta','R10','Arrange a permitted family meeting; deliver Breon\'s account; let relatives disagree without requiring military submission'),
('Jory Fen','R03','Inspect who authorized a meeting banner; hear the organizers\' differing positions; remove a false claim of unanimous support'),
('Elda Marsh','R03','Prepare a practical meeting table and agenda; ensure invited voices can actually attend; leave a specific civic agreement'),
('Ketta','R07','Compare small and large fittings on the same apparatus; check gnome and dwarf records; identify shared development rather than a winner'),
('Tilli','R07','Complete a supported workshop task; attach accurate maker credit; show the machine used by the current crew'),
('Brannoch','R07','Compare dispatch, receipt and family account; preserve the original ledger location; establish which promised delivery never arrived'),
('Brannoch','R07','Bring the fuller account to affected families; agree a visible memorial correction; keep sacrifice and failure together'),
('Snig','R07','Hear the worker\'s request privately; protect his chosen departure route; let him carry his own tools'),
('Snig','R07','Inspect the offered refuge and work; help set up a modest room; return to a window with useful light'),
('Vesk','R08','Find an accessible family reference for an unfinished carving; compare two remembered details; let the maker choose the final face'),
('Vesk','R08','Help place the finished sculpture with permission; hear a family\'s response; leave the object as remembrance rather than a combat buff'),
('Mazka','R09','After evacuation, assess a safe return route; recover one named ordinary possession; bring it to the living family'),
('Mazka','R09','Prepare a peaceful gathering; hear Mazka choose a continuing duty; keep the dead from becoming a reward currency'),
('Pellow','R04','Observe gestures across a glass enclosure; compare what each person can see; resolve the comic misunderstanding without magic'),
('Corin Ashby','R06','Inspect a claimant\'s rooms and ordinary ancestry document; clear the specific hostile occupants; show why a paper does not grant a throne'),
('Vesk','R08','Reconnoiter the independent hoard dragon\'s approach; confront it or withdraw until ready; recover treasure with a safe return'),
('Hesta','R10','Trace the lost mantle along normal terraces; recover it from a reachable service ledge; let the owner keep a little embarrassment'),
('Bartle','R01','Travel the improved return route; recognize the places changed by earlier work; let familiar people name specific deeds'),
('Maren','R03','Choose a quiet breakfast before sustained operations; speak about one ordinary future; leave without inventing a deadline'),
('Tilli','R06','Inspect an earlier repair worksite; compare a worker\'s mark with the recovered record; add accurate credit to the active crew log'),
('Elda Marsh','R03','Inspect available refuge rooms; move useful stores with residents\' permission; make space without compulsory displacement'),
('Tilli','R06','Join a bounded safe rehearsal; record the overlooked crew\'s successful result; keep essential combat instructions on the main path'),
('Vesk','R08','Approach the damaged ice shelter; deal with local wildlife if needed; return an ordinary object and compare community memories'),
('Vesk','R08','Help an injured hunter choose a continuing role; set supported observation markers; show their contribution without a miraculous cure'),
('Bartle','R08','Carry a modest parcel during a safe western travel window; meet its living recipient; finish the personal purpose without a new crisis'),
('Mazka','R09','After the ash evacuation, assess a reachable area; retrieve the named possession; return to a resident making a new home'),
('Rusk','R09','Check the refuge reserve and signed allocation; confront the discrepancy with the quartermaster; enforce the chief\'s concrete supply promise'),
('Leth','R05','Compare two family accounts across ancestry; ask permission to preserve both; place both names on the letter record'),
('Brannoch','R11','Compare dispatch lists with arriving crews; resolve a real missing cart report; close the ledger only after arrival'),
('Elda Marsh','R11','Arrange a place for an excluded town delegate; confirm they can authorize their own commitment; give the seat actual work'),
('Hesta','R10','Settle a personal contact outside house protection; arrange a continuing address; help establish her independent room'),
('Nell','R01','Return after victory; light the actual maintained lamp; remember the people who survived and those already established as lost'),
('Bartle','R01','Take an ordinary postwar protection contract; hunt a real local threat; return to normal payment and conversation'),
('Hal','R03','Revisit the repaired landing; help with ordinary equipment work; see safe circulation and changed fish coexisting'),
('Elda Marsh','R01','Follow the herder\'s tracks; defeat the dangerous pack off the supply path; recover the marked sack and see the path used'),
('Ketta','R01','Find the abandoned delivery cart; fight the specific theft camp; return the identifiable load and quarry route record'),
('Ketta','R02','Enter Lantern Quarry; overcome its dangerous occupants and Mauler; return a work crate and personal marker with an honest reuse assessment'),
('Ketta','R02','Observe the heavy animal\'s territory from safety; choose when ready to take the Bracken-Tusk hunt; report that individual threat removed'),
('Bartle','R02','Trace identified lawful cargo to the Underford Cistern; confront the smugglers; return goods with evidence of ownership'),
('Maren','R03','Wait until the outlet is working; explore Steamcut\'s optional lower cavity; defeat Vent Matriarch and mark a safe work boundary'),
('Pellow','R04','Reach the optional cargo gallery; confront a specific poaching crew; return the working animals with the keeper\'s help'),
('Nimra','R05','Clear the occupied observation approach; inspect its abandoned instrument court; return the field record and leave a usable route'),
('Nimra','R05','Inspect the watch approaches; defend the occupied shelter during known wildlife movement; finish the shift with the route still safe'),
('Jory Fen','R03','Verify extortion of lawful workers; protect their chosen route; optionally recover marked wages from the armed camp'),
('Tilli','R06','Find the stranded functioning Little Sentinel; clear hostile scavengers; protect its reconnection and return it to Mother\'s network'),
('Snig','R07','Confront the specific passage gang; recover seized work equipment; open a limited usable exit without assigning collective guilt'),
('Brannoch','R07','Observe the deep animal beyond the current boundary; establish the Hollowhorn warning point; return later for the optional hunt'),
('Vesk','R08','Recover the missing cargo cache; fight lesser territorial predators; mark the optional Avalanche Roc territory for a later hunt'),
('Mazka','R09','Hear residents identify seized stores; fight the marauder camp; return supplies to residents organizing their own defense'),
('Hesta','R10','Assess Stormward Galleries; clear gallery predators; return an optional record facsimile and practical route assessment'),
('Tilli','R06','Reach the optional Children\'s Forge wing; protect workers and useful units; assign marked salvage to a concrete support task'),
('Rusk','R11','Before commitment, inspect the secondary supply trail; clear raiders and recover extra relief goods; send reserves to a named refuge')]
assert len(side_actions)==93
sidequests=[]
for s,(giver,region,actions) in zip(sorted(side,key=lambda s:s['number']),side_actions):
    n=s['number'];qid=f'S{n:02}'
    pair=n<=24 and n%2==0 or 32<=n<=54 and n%2==0
    if n<=30:band=[5,40]
    elif n<=60:band=[40,80]
    elif n<=75:band=[80,100]
    else:band=[8,97]
    sidequests.append(dict(id=qid,name=s['name'],region=region,giver=actorids[giver],prerequisite=f'S{n-1:02}' if pair else None,levels=band,stages=actions.split('; '),source_activity=s['activity'],urgency='Safe pause outside the current main rescue/battle',skill_gate=None,repeat='Once per character; related local work may repeat as another incident',reward=dict(class_xp='0.18 of one level at completion level',silver='15 + 2*completion level',materials='Three units of the current local common material; meaningful personal keepsake where explicitly stated'),failure='No timer failure; retry local action without losing earlier evidence.',persistence='Later visits acknowledge the recorded result; no automatic failure when leaving a region.'))
save('side_quests',sidequests)
text='# Campaign quest cards\n\nThe accepted twenty headline arcs remain the spine. Each now has six active stages, with checkpoints and distinct outcomes. These are 120 stages, not 120 additional main quests. Ninety-three existing side stories retain their identities and gain explicit action sequences. Every essential clue and ending requirement remains on the main path.\n\n'
for q in quests:
    text+=f'## {q["id"]} {q["name"]}\n\nLevel {q["levels"][0]}–{q["levels"][1]}, {q["region"]}.\n\n'
    for s in stages:
        if s['quest']==q['id']:text+=f'- {s["objective"]}.\n'
    text+=f'\nLasting result: {q["outcome"]}\n\n'
text+='## Side adventures\n\n'
for s in sidequests:
    text+=f'### {s["id"]} {s["name"]}\n\n{s["region"]}; prerequisite: {s["prerequisite"] or "local discovery"}.\n\n'
    for a in s['stages']:text+=f'- {a[0].upper()+a[1:]}.\n'
    text+='\n'
text+='## Stage behavior\n\nQuest objects and evidence commit on the server. Interacting twice cannot duplicate an item or reward. Disconnecting retains the latest completed stage. A failed rescue attempt resets its active encounter, not a canonically completed rescue. Once a person is safe, repeat dialogue does not put them back in danger. Parties can opt into the same-stage credit without overwriting their own later progress. Optional main-region jobs remain available after departure and celebration; S93 changes to ordinary relief after the final operation instead of demanding a detour during escape.\n\n## XP pacing budget\n\nMain arcs target 65% of the class XP needed across their stated level interval. Combat, exploration and chosen side work supply the remainder. This is a budget, not a requirement to complete all optional stories or farm a particular contract. If a player naturally reaches the next milestone early, allow progress; level labels guide rewards and difficulty rather than a hard road gate. A player choosing mostly main content needs a coherent density of encounters on that route. The first playable slice must measure actual gains before calling this curve sufficient.\n'
(ROOT/'08-Campaign-and-Side-Quests.md').write_text(text,encoding='utf-8')
print(f'{len(quests)} main arcs; {len(stages)} stages; {len(sidequests)} side cards')
