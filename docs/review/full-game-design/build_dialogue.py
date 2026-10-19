from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in r.items()} for r in rows)

# One complete offer/return exchange for every retained side adventure.
side_lines='''I lent out a kettle. Apparently I have founded a public kitchen. Would you discover where it has gone?|There. Now I can make tea while explaining why I prefer my own company.
Those marks are older than the roof. The roof, as you may have noticed, has not made the better showing.|Leave the uneven mark in your copy. Someone made it by hand. That is part of what it says.
This letter has waited longer than its writer intended. Finding an address is not the same as demanding someone come home.|Then they have a place. I would rather know that than have a prettier story.
The reply is for someone who has rehearsed every possible answer. Go gently.|They read it twice. The second time they sat down. I think that is enough news for today.
Ketta says the fitting is wrong. Orla says it is being asked to do the wrong work. Will you look before they start another meeting?|A cart joint and a roof joint. We have spent an afternoon discovering they are different things.
One blank, two stubborn smiths and a useful load to carry. Let us see if the town survives the collaboration.|Put her mark beside mine. If it breaks, we can argue about whose name is nearer the crack.
I ordered two pies. Someone ordered a third and carefully forgot to say for whom.|Leave the plate. Do not make them come out and thank us for being hungry.
There is a chair missing from the arrangement. I would like to fix that without announcing why.|They came. Nobody made a speech. You will appreciate how rare that is in this town.
He remembers a fish the length of his boat. I remember the boat getting longer every time he speaks.|Those are the right marks. Now we can disagree about the size of something that actually exists.
Let us find it before the story grows another pair of fins.|Keep the drawing. The animal has enough responsibilities without becoming proof of everyone's honesty.
Something has been under the beds. The gardener would like a monster. I would prefer an answer.|Small feet. A warm hollow. It seems we have found a tenant with unfortunate manners.
The garden needs its roots and the animal needs somewhere dry. Surely the whole world is large enough for both.|That is a boundary I can explain. Now we may discover who respects it first.
Three readings disagree. Naturally the instrument is offended that I have questioned it.|The post moved. I shall be issuing the landscape a formal apology.
A correct number is pleasant. A route somebody can use would be better.|They walked it without asking me where the next marker was. I may retire on the achievement.
An axe frightens people more effectively than a repair receipt reassures them. Look at both before you decide.|Then let them hear what happened. The tool should not have to do all the explaining.
The work still needs finishing. An accusation has not shortened the beam.|He can accept the apology or not. The beam, at least, is no longer waiting for permission to be sound.
It is for a memorial, not a trophy. I need material that will take a name clearly.|Yes. That grain will hold the small marks. People always notice the large carving first.
The family has agreed to a place for it. Help me carry it without turning the arrival into a ceremony.|There. They can pass it on an ordinary day. I think that matters.
The parcel says what was promised. The people waiting for it remember something larger.|At least now we are arguing over the same sentence.
Let us agree what changes hands and what remains owed. An impressive promise does not fix a door.|The hinge works. They have exchanged names. I will count that as a successful journey.
I remember the bend in the path. I remember the plant beside the door. I cannot remember my friend's name.|You found the family. I was afraid asking would make the forgetting worse.
Someone still knows the song. I would like to hear how they sing it now.|That verse was not there before. Good. It means the song has had a life while I was away.
One wants the road back. One cannot face another ceiling of stone. Neither needs us to decide for them.|Two choices. Both sensible. I am trying to remember I am allowed one too.
They have picked the work. Now we can do something useful about the places.|The station has a keeper and the surface shop has a mason. We did not have to turn either into the other.
There is an old camp above the mist. You can see the ridge from here if you want the longer view.|Someone else slept there and looked this way. I like that about a good stopping place.
The cupboard is haunted, according to the inn. I suspect a haunting with very small hands.|Keep the latch closed. Let the story stay open. Tobin would never forgive a completely solved mystery.
The old marks lead to a workface nobody uses now. A family would like one thing brought back.|A small token. You would never know from its size how much room it left when it was missing.
Someone still tends that light. Ask what they need before deciding they need rescuing.|A new fitting and an hour of company. Not everything lost asks for a battle.
The prize has gone missing before the contest. We are in danger of having to compete for the pleasure of it.|A magnificent object. Especially now that nobody can agree who misplaced it.
They are making the journey on their own terms. Walk with them, but let them choose the pace.|They asked where the next traveler might rest. I think the road has properly opened now.
The boat is not a metaphor. It is a boat with a broken side. I could use another pair of eyes.|That fitting can be used. The rest we will replace when we can. Thank you for not calling all of it salvage.
The outlet is sound. I would like to know whether the boat remembers its profession.|A trip with something useful at the end. I had almost forgotten that was the idea.
There is a place on my map I do not often show people. I have found an account that may correct it.|It does not tell us everything. You did not pretend it did. I appreciate that.
The name is familiar. The address is not. Can we check it before I decide what that means?|I marked where they live. Not just where they disappeared from. It looks different already.
My guest is being exceptionally polite in entirely the wrong room. I think we have both misunderstood something.|Ah. An invitation to the dry table. We have been courteous across an entire lake.
The district is safe and the invitation is finally understood. Help me arrange the meal before we invent another custom.|The lid was meant to stay closed. Apart from that, I believe we have represented our households splendidly.
The recording stops before the verse they remember. I would like to know who decided that was the end.|Both versions have people in them. We should stop treating one as an error to remove.
There is room for another voice if we move the chairs. Apparently this is a musical problem as well as a household one.|Hear the join? Leave it. That is where they began singing together.
People call it an old archive room. The drain says it was a kitchen before anybody kept books here.|A room can have more than one honest history. Now let us find one use it can still have.
The names on the door are older than the shelves. We have been putting storage in front of people.|We moved the shelves. Strangely, there is still room for books.
I left a captain's service. Silence has allowed my family to believe I left them too.|That says what I can promise. No uniform, no oath I cannot keep. Just an answer.
They agreed to read it. That is not the same as agreeing with him. Shall we go?|The next letter has a place to go. He does not need me to write it for him.
That banner makes it look as though everyone at the table agreed. Several of them were not even asked.|We can meet under a roof. We do not need someone else's claim over it.
An invitation means little if the person has no way to arrive or no time to speak. Help me fix the practical parts.|There is an argument on the record. There is also an agreement we can use. I will take both.
Look at the small fitting beside the heavy one. Someone kept a useful idea and forgot the hand it came from.|There is ancestry in the shape. There is work in the later change. We can give credit for both.
We know whose marks belong on it. Now we can finish the machine instead of fighting over the empty plate.|It runs. All the names fit. An extraordinary feat of engineering and ordinary courtesy.
The dispatch says it left. The receipt does not say it arrived. The families remember the space between.|Keep those accounts together. A total that hides the missing cart is not a better total.
The statue has room for a fuller account. The families should see the words before anyone carves them.|The sacrifice remains. So does the failure that made it necessary. I will not ask for a simpler inscription.
I can carry my tools. I need a passage where they will not take them from me.|I kept thinking I had forgotten something. It was only the sound of someone following.
They offered work and a room. I would like to see both before I say yes.|A window. It was not a grand request. It feels grand from this side.
The face is unfinished because the memory is. There may be a reference the family is willing to share.|That little uneven line is right. Leave it before we make it more impressive and less true.
They chose the place for the carving. Help me set it where a person can stand beside it.|It can stay here without asking everyone who passes to be sad. I think that is what they wanted.
The route is safe enough for one careful return. They asked for a particular thing, not every reminder of home.|You brought what was asked for. Sometimes that is kinder than deciding what else someone should keep.
We have a place for the living to meet. I want to use it while they are still here to argue about the food.|I will keep the watch. Somebody else can decide who has oversalted the pot.
He is waving at his reflection. She thinks he is signaling through the glass. This could go on for some time.|A remarkably formal exchange between a man and himself. Do not tell Tobin until I have finished laughing.
There is a paper in those rooms that someone believes makes a crown. I would like it read before it becomes an army.|A family account is not a throne. I hear how disappointing that sounds to people who have only been offered neither.
It is a dragon. It is not our wounded ancestor. Do not let the stories make that distinction for you.|You went down ready to return. That was the first sound decision in the whole treasure business.
The wind has taken the mantle somewhere public. I would appreciate help before the public develops an opinion.|A splendid view from that ledge. I am going to claim that was why I sent you.
I am taking the road back. You may find it has remembered some of what we did.|Same bends. Different faces at the doors. That is a good sort of longer journey.
Before we put the next operation on a board, could we have breakfast without a map between us?|There. An ordinary morning. I would like us to remember we were preparing for more of those.
I found a worker's mark in a place our repair history calls untouched. We should check that.|They were here. They left us a limit they had learned the hard way. Put the name on the new record.
There is room if we move stores rather than people. Help me ask before anyone starts carrying beds out.|Nobody was made homeless to create shelter. Let us try to keep that as a standard.
The test worked when almost nobody was looking. That does not make it less useful to record.|Their result has a time and a name. The next crew can build on something real.
The ice kept an object better than our stories kept its owner. We should bring both accounts to the family.|They disagree. They are still sitting together. We need not repair that into one convenient memory.
He cannot make the long hunt now. Ask what he knows before asking what he can no longer do.|Those markers are his work. The people using them need not know how far he walked to make them useful.
This parcel is not important to the plan. It is important to the person waiting for it. I thought there might be time for both.|Delivered. No council, no battle. I recommend the occasional small success for one's nerves.
They have asked for one thing from the ash. We checked the ground. Go only as far as the marked safe return.|We can give the object back. We cannot give them the day before. Sit down a moment before you leave.
The chief promised a reserve. I would like the sacks to agree with the speech.|His mark is on the allocation now. If anyone takes it, they will have to explain it aloud.
Two families kept the same letter for different reasons. Neither has to vanish from its history.|Both names fit. It was the version of the story that had been too small.
Check the arrivals against the dispatch. I do not want another fine plan ending at a closed gate.|Every crew accounted for. I would like to leave the ledger open a little longer, just to look at it.
Their town is asked for supplies but never given a chair. Bring the chair, then make sure it comes with a voice.|They signed for what they can deliver. Nobody signed on their behalf. That is a beginning.
I have a room outside the house's protection. There is one person I would like to know how to find it.|The window faces the road. I do not think I will close the curtains tonight.
The light is still there. Come back when there is time to stand beside it without another order waiting.|We do not need to agree on a speech. We can leave the lamp burning.
An ordinary contract. A real danger and a fair payment. The world seems determined to remain a place for work.|There. Nobody has become a legend over it. A considerable relief to all concerned.
The landing is sound. The fish have changed. Help me with the net and we can discuss which fact pays better.|Water where it belongs. A boat with a use. If you need a quieter ending, come back tomorrow.
The pack keeps taking the same short path. Follow it to the den and leave the working road safe.|They have moved the next load themselves. That is the difference I was paying for.
My load did not simply evaporate. There was a cart, a route and somebody who expected to profit.|The material is marked. The route book says quarry. We have been paid for this job before we take another.
I want an assessment of the quarry, not another promise that anything abandoned must be treasure.|Then we know which part can be worked and which should be left. An honest answer has value too.
That animal is larger than anything we want near the rescue approach. Observe it first. Decide about the hunt later.|That individual will not threaten the route again. Do not let a trophy make the next one seem smaller.
That is lawful cargo going down an unlawful stair. Someone at the dock can name every crate.|The owners have their goods. The cistern has its own villains; it did not need to borrow ours.
The outlet is fixed. The lower cavity is a different job, and I intend to keep the reports clear about that.|Mark the boundary. The workers can use the safe route without believing the whole mountain has been tamed.
Those are working animals. Their keeper knows the harness marks. Help bring them out before someone sells the evidence.|The keeper has counted them. We need not turn a rescue into an auction.
The old inspection route has become somebody else's territory. Make the passage safe without blaming the tree for being alive.|The field book is ordinary. That is why it tells us who actually worked there.
We know when the animals move through. We also know which shelter is occupied. Stand the watch with us.|The shift is finished. The route is usable. You may go without promising to stand every watch forever.
They were paid for the work and charged to carry their own wages home. Find out who thought that was acceptable.|Their money is theirs again. Do not tell them they have been given a favor.
It is functioning, frightened by damaged signals and stranded. It is not salvage.|It found its return channel. Mother has one less unanswered light.
That crew calls it a toll. The workers call it their tools being held over a drop. Look at the passage yourself.|A usable exit. Not ownership of the mountain. That is enough for this job.
Something is moving beyond the work line. We need a warning point before anyone needs a hero.|Now people can choose whether to go farther. You can make the same choice when you are ready.
The cache is off the exposed trail. The large tracks are not a reason to abandon the people who still use it.|The goods are back. Mark the roost separately; that is another outing, not today's excuse to forget a delivery.
They took stores from a refuge and called it tribute. The residents can identify every marked sack.|Leave the stores with the people organizing this place. We have not come to replace one set of orders with another.
The galleries are not a secret archive. They are a maintenance route we have allowed to become dangerous.|The facsimile is interesting. The safe work route is useful. We can appreciate both without confusing them.
There is compatible salvage in the other wing. The restoration already works; this would let us help one more crew.|I have assigned it to their shield line. You will see where it went when they cross.
The main dispatch has a route. This secondary trail could give the refuge a reserve if we clear the raiders.|Those goods belong behind the line, with people who may need a quiet day after the battle.'''
lines=side_lines.splitlines();assert len(lines)==93,len(lines)
quests=json.loads((D/'side_quests.json').read_text(encoding='utf-8'))
conversations=[]
for q,raw in zip(quests,lines):
 offer,finish=raw.split('|')
 conversations.append(dict(id='DIA_'+q['id'],quest=q['id'],speaker=q['giver'],entry_condition='Local discovery and quest prerequisites met; no urgent rescue/battle conversation active.',offer=offer,choices=[dict(text='I can help.',result='Accept quest; show its concrete first objective.'),dict(text='I will come back.',result='No penalty or timer; remain available.')],return_condition='All stated objectives and proof accounted for',completion=finish,repeat_line='The work is recorded in your journal; no reward repeats.',early_discovery='Acknowledge already obtained legitimate evidence instead of making the player redo the trip.'))
save('side_conversations',conversations)

main_exchanges=[
('Before the first camp','Player','I wanted a road I had not walked before. I did not expect it to answer back.'),
('After the first clash','Bartle','Whatever made that noise, it has frightened the animal worse than me. I am willing to let her keep that distinction.'),
('At the gathering','Jory Fen','There is a place here if you want it. Elda says there will also be a job. She believes in balanced hospitality.'),
('At the barricade','Ketta','Look at the fastening. An animal can break a door. This was made to keep one shut.'),
('At the refuge','Nell','Count us first. Then ask me what happened. I have kept that order for days and I am not changing it now.'),
('Iven confronted','Elda Marsh','Your contract did not make those people yours to abandon. Their wages are secured. Your claim can wait for a hearing.'),
('Road open','Bartle','The best thing about a road opening is how quickly people stop admiring it and start getting somewhere.'),
('Basin result','Maren','The fall redirected the spring. That explains the heat below. The scale and the crossing marks are a different question. Let us not improve one answer until it becomes three lies.'),
('Stillwater repair','Pellow','The barrier has what it needs again. The creature is still changed. We can stop the harm without pretending it never happened.'),
('Archive reveal','Nimra','Look at the record before the strike. One presence. After it, two. The chaos did not make new gods. It divided the person who stood beside us.'),
('Mother answers','Mother Sentinel','Evacuation route seven. Report remaining persons.'),
('Date correction','Tilli','The war is over. Five hundred years have passed. You held the binding. We are here to help you understand what remains.'),
('Deep test','Brannoch','A small result, recorded clearly. I trust that more than a great solution nobody has tried.'),
('Western consent','Vesk','Show us a way to preserve him that does not ask another family to be patient beneath a falling roof.'),
('Fire-country consent','Mazka','The residents move first. If your plan survives that promise, we can discuss the rest.'),
('Asgard hearing','Hesta','These are copies of the order, the custody terms and the objections the house excluded. They are not a substitute for your decision. They are why you must make one.'),
('Jory chooses','Jory Fen','I know where Holt is. I also know who is behind that door. Help me get them out.'),
('Coalition dispatch','Elda Marsh','We have names, carts and places expecting them. This time we wait for the arrivals before congratulating ourselves.'),
('Mother deploys','Mother Sentinel','My children have the route. Stay inside their protection until the last wagon passes.'),
('Dragon coherence','Vesk','There. It looked at the shelter before it looked at us. Whatever the curse has made of him, someone is still choosing through it.'),
('Second half secured','Mazka','You kept the promise you brought here. Now keep it when the whole world is watching.'),
('Last rehearsal','Tilli','The stone did not become harmless. It took the separated chaos and changed. We leave it isolated. That is a successful test, not a cure for everything.'),
('Prison breaks','Mother Sentinel','Containment lost. Ashkarath is outside the seal. Protect the working. I am holding the approach.'),
('Ashkarath claims again','Ashkarath','I offered a world that would endure. You have spent centuries proving you cannot be trusted with one.'),
('Salarn reunited','Salarn','I can hear you. All of you. Keep going. I cannot finish this alone.'),
('Final opening','Mother Sentinel','His outer workings are broken. Salarn is holding the shaping. The opening is yours.'),
('After death','Salarn','It is over. The lives he claimed are their own. They always were.'),
('Homecoming','Nell','There is a place at the table. No speech unless you insist on ruining the meal.')]
save('main_scene_lines',[dict(id=f'SCENE_LINE{i:03}',scene=scene,speaker=speaker,line=line) for i,(scene,speaker,line) in enumerate(main_exchanges,1)])

ambient=[
('Ketta','Jory Fen','That brace is not level.','Neither is the wall. I have made them compatible.'),
('Orla','Ketta','You have priced the fitting like a royal heirloom.','Then I expect the cart to treat it with respect.'),
('Bartle','Jory Fen','A road is an opportunity wearing a great deal of mud.','You could have said the wagon needs unloading.'),
('Hal','Wenna','The fish have started ignoring the old bait.','The plants were never listening to your advice either.'),
('Old Tobin','Breon','The letter is not going to post itself.','I know. I had hoped it might at least finish itself.'),
('Maren','Sera','You left half this corner blank.','That is the half I could not see.'),
('Pellow','Ooli','Your guests have put the dry goods under water.','Then we must call them something else until they learn.'),
('Nimra','Tilli','Was the bypass tested?','Twice. I wrote down the first failure so the success would not look accidental.'),
('Brannoch','Ketta','I have promised three crews.','Then I shall greet three crews. Try not to send me a fourth promise instead.'),
('Vesk','Elder Skarra','The shelter windows are lit again.','I know. I have been counting them too.'),
('Mazka','Rusk','How many stores did the speech provide?','None. The signed allocation has been more generous.'),
('Hesta','Breon','The room has your name on the invitation.','For once that does not seem to mean I am being summoned.'),
('Mother Sentinel','Tilli','No active retreat on this channel.','Then you may listen to something else for a while.'),
('Bartle','Maren','I have a parcel with a perfectly ordinary address.','Put it on the map. I am making room for those.')]
save('ambient_exchanges',[dict(id=f'AMB{i:02}',speaker_a=a,speaker_b=b,line_a=c,line_b=d,cooldown_seconds=600,condition='Both speakers present; no higher-priority conversation; do not repeat on the same visit.') for i,(a,b,c,d) in enumerate(ambient,1)])
main_pairs='''Take something that will remind you why you left, not just what you left behind.|You have seen something enormous. You still need water, shelter and a road. Begin with those.
You look as though you have had a difficult night. I would offer a ride if the wagon had not formed its own opinion.|A fair share for the work. Come into town with me; I know who will pretend not to need another pair of hands.
We are trying to make a gathering happen before the weather makes a decision for us. There is room at the table.|You noticed who was missing. I need someone willing to ask a less convenient question about the road.
The marks will get you as far as the old work line. Beyond it, look before trusting the report.|That was fastened from outside. I will send the rescue support. Do not take another outing while we know where they are.
We counted this morning. I would like to give you the same number at the surface.|They are all here. Let me see the lamp before we discuss what it means.
I have ended his contract. Now we need to make the site safe enough that the order means something.|Count the workers. Secure the exit. Then, if you must, you may announce that the road is open.
The first convoy leaves in daylight. You have earned the chance to travel it without something falling on you.|This recommendation names work you did. The Guild can decide what to offer; you can decide what comes next.
The accounts disagree because they describe different things. Establish what happened and which routes remain unsafe.|The outlet explains the surge. Your report does not pretend it explains every mark. That makes it useful.
We have prepared a refuge. The district needs its regulated supply restored, and you should see the place we mean to keep.|Stay for the meal. The introduction to Nimra can wait until you have seen why people wanted to come home.
You brought observations from people who live downstream. Help us make the channel safe before asking it to tell us more.|The record and the witnesses agree: those are Salarn's divided soul. We have a possibility to test, not permission to promise a miracle.
He can call me whatever he likes. He does not get to decide those people have no place in their own street.|We have testimony, a hearing and a voice that can answer for itself. Mother has given us the next practical question.
We will go below with a crew and return with readings. I have heard enough brave accounts without receipts.|The engineers have names and departure orders. Their arrival will be your evidence that this promise is different.
We know the origin. We live with the damage. Show us how your plan intends to care about both.|Both communities have agreed to a tested approach. We have not agreed to be somebody else's acceptable loss.
I can show you the order. I cannot make a council act merely by laying it on a table.|Joint custody is recorded, inspectors have access and the immediate seizure has ended. Now we have to keep it true.
Put every commitment beside the people who can authorize it. Then choose one operation we can actually finish.|The crews arrived. The goods arrived. We can build on that without pretending every old quarrel has ended.
The circuit can support the next test. Mother must choose whether she is ready to make it.|She held the route and brought her young back. Record the cost as carefully as the success.
The refuge is ready. The restraints have been tested. I still want you to look at the people before the creature.|That was him, for a moment. Keep the soul safe and the displaced chaos away from ordinary water.
My residents are moving first. Your crews may use the route we have agreed. Keep that promise when the fighting begins.|The second half is preserved. Our people are still here. You may take both facts to the council.
Check what arrives, test what can fail and decide where we go if it does. Hope is not a substitute for that work.|The rehearsal is complete. Every station has an answer to a failure. We can begin without calling it certainty.
The prison is failing. Stay with the working; I am sending my children to the approach.|There is no retreat on this channel. Ashkarath is dead. Salarn is with us. Report the living.'''
mq=json.loads((D/'main_quests.json').read_text(encoding='utf-8'))
mp=main_pairs.splitlines();assert len(mp)==20
maincon=[]
for q,line in zip(mq,mp):
 offer,done=line.split('|');maincon.append(dict(id='DIA_'+q['id'],quest=q['id'],speaker=q['giver'],offer=offer,completion=done,choices=['Continue the agreed task','Ask the journal to recap the known evidence','Return when ready at a safe pause'],essential_truth=q['outcome'],knowledge_gate='No Salarn split identity before MQ10; after revelation acknowledge rather than re-hide it.',urgent_rule='Do not offer unrelated work during an active rescue or escaped-god battle.'))
save('main_conversations',maincon)
branches=[
dict(id='BR_KEEP',quest='MQ01',options=['letter','small tool','family token'],effect='Personal keepsake variant and a homecoming acknowledgment; equal power and progression.'),
dict(id='BR_FISH',quest='S10',options=['observe and document','lawful catch'],effect='Both produce verified catch evidence and the same story reward; only the catch yields a fish material.'),
dict(id='BR_GARDEN',quest='S12',options=['new shelter outside beds','protected gap beneath outer bed'],effect='Garden remains usable and the animal remains changed; select the visible boundary arrangement.'),
dict(id='BR_MEMORIAL',quest='S18',options=['private delivery','permitted public display'],effect='Recipient chooses permitted placement; acknowledge that choice without a hidden combat advantage.'),
dict(id='BR_WORK',quest='S24',options=['help station keeper first','help surface mason first'],effect='Both chosen livelihoods are completed; order changes the first return conversation.'),
dict(id='BR_BANNER',quest='S43',options=['remove unauthorized banner','replace with agreed local sign'],effect='No claim of unanimous political allegiance; the main hearing remains possible.'),
dict(id='BR_HOARD',quest='S57',options=['reconnoiter and return later','attempt the hunt now'],effect='Retreat remains valid; canonical death occurs only on successful first defeat.'),
dict(id='BR_JORY',quest='MQ11',options=['protect immediate victims','secure testimony after the incident'],effect='Both establish lawful evidence and help; neither forces allegiance to Corin\'s crown project.')]
save('quest_branches',branches)
text='# Quest conversations and scene lines\n\nThe following authored exchanges cover offers and returns for all ninety-three side stories. Accept and defer choices never impose a hidden timer. Main-scene lines and fourteen ambient exchanges follow. These are scripts for design review, not recorded voice performances. Full movement, camera and reactive bark coverage must be implemented with the associated quest stages.\n\n'
for q,c in zip(quests,conversations):
 text+=f'## {q["id"]} {q["name"]}\n\n**Offer:** “{c["offer"]}”\n\n**Player:** “I can help.” → accept, or “I will come back.” → leave available.\n\n**Return:** “{c["completion"]}”\n\n'
text+='## Main scenes\n\n'
for q,c in zip(mq,maincon):text+=f'### {q["id"]} {q["name"]}\n\n**Offer:** “{c["offer"]}”\n\n**Completion:** “{c["completion"]}”\n\n'
for scene,speaker,line in main_exchanges:text+=f'### {scene}\n\n**{speaker}:** “{line}”\n\n'
text+='## Ambient exchanges\n\n'
for a,b,c,d in ambient:text+=f'**{a}:** “{c}”\n\n**{b}:** “{d}”\n\n'
(R/'15-Quest-Conversations-and-Ambient-Life.md').write_text(text,encoding='utf-8')
print(f'{len(conversations)} conversations, {len(main_exchanges)} scene lines, {len(ambient)} exchanges')
