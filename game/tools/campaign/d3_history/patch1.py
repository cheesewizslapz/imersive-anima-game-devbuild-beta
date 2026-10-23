import sys
p = sys.argv[1]
t = open(p, encoding='utf-8').read()
R = [
("'kill': 30.0, 'dungeon': 0.0, 'choose': 4.0}", "'kill': 30.0, 'dungeon': 40.0, 'choose': 4.0}"),
("m('MK_S01_BORROWERS', 'Three borrower doorsteps in the small home plots (one marker group).')\n", ""),
("""rec('S01', 1, obj('talk', ['ROLE_S01_BORROWER_A', 'ROLE_S01_BORROWER_B', 'ROLE_S01_BORROWER_C'], 3, 'SET01_BLOCK09'),
    title='Ask the three borrowers', dialogue=DIA('S01'), note='Canon names no borrowers; three household roles in the small home plots stand in.')""",
"""rec('S01', 1, obj('interact', ['OBJ_S01_BORROWER_A', 'OBJ_S01_BORROWER_B', 'OBJ_S01_BORROWER_C'], 3, 'SET01_BLOCK09', 4.0),
    title='Ask the three borrowers', dialogue=DIA('S01'), note='Canon names no borrowers; three stand-in households in the small home plots (count 3 is canon text).')"""),
("""rec('S07', 2, obj('talk', ['ROLE_S07_HOUSEHOLD'], 1, 'SET01_BLOCK09'), turn_in='ROLE_S07_HOUSEHOLD', title='Find the quiet household',
    note='Canon does not name the household; a role in the small home plots stands in. It is never named to the market.')""",
"""rec('S07', 2, obj('interact', ['OBJ_S07_HOUSEHOLD'], 1, 'SET01_BLOCK09', 4.0), title='Find the quiet household',
    note='Canon does not name the household; a stand-in in the small home plots. It is never named to the market.')"""),
("""rec('S08', 1, obj('deliver', ['OBJ_PIE'], 1, 'SET01_BLOCK09'), turn_in='ROLE_S07_HOUSEHOLD', title='Deliver the meal discreetly',
    dialogue=DIA('S08'), note='Reuses the S07 pie object as the meal; delivered to the household role.')""",
"""rec('S08', 1, obj('interact', ['OBJ_S07_HOUSEHOLD'], 1, 'SET01_BLOCK09', 4.0), title='Deliver the meal discreetly',
    dialogue=DIA('S08'), note='Handing the S07 meal to the stand-in household is one interaction (no canon NPC can receive it).')"""),
("""rec('S09', 1, obj('talk', ['NPC015', 'ROLE_S09_LOCAL_FISHER'], 2, 'SET01_BLOCK08'), title='Hear both catch accounts',
    dialogue=DIA('S09'), note='The local fisher has no canon NPC row; River store block chosen as the bank start.')""",
"""rec('S09', 1, obj('talk', ['NPC015'], 1, 'SET01_BLOCK08'), turn_in='NPC015', suffix='A', completes=False, title="Hear Pellow's account",
    dialogue=DIA('S09'), note='Split in two: Pellow (canon NPC) then the local fisher stand-in; River store block chosen as the bank start.')
rec('S09', 1, obj('interact', ['OBJ_S09_LOCAL_FISHER'], 1, 'SET01_BLOCK08', 4.0), suffix='B', title="Hear the fisher's account",
    note='The local fisher has no canon NPC row; a stand-in person.')"""),
("""rec('S10', 2, obj('choose', [b['id']], 1, 'P01', 25.0, b['options']), title='Document it or catch one',
    note='Choice uses canon BR_FISH options; a lawful catch yields its fish through the normal fishing rule, not a quest grant.')
rec('S10', 3, obj('talk', ['NPC015', 'ROLE_S09_LOCAL_FISHER'], 2, 'SET01_BLOCK08'), turn_in='NPC015', final=True,
    title='Share the account and a meal', dialogue=DIA('S10'), note='Shared meal is a talk with both witnesses.')""",
"""rec('S10', 2, obj('choose', ['MK_S10_HABITAT'], 1, 'P01', 25.0, b['options']), title='Document it or catch one',
    note='Choice uses the canon BR_FISH options at the habitat marker; a lawful catch yields its fish through the normal fishing rule, not a quest grant.',
    src_extra='quest_branches.json#BR_FISH')
rec('S10', 3, obj('interact', ['OBJ_S09_LOCAL_FISHER'], 1, 'SET01_BLOCK08', 4.0), suffix='A', completes=False, title='Bring the fisher the account',
    note='Split: the local fisher stand-in first, then Pellow closes.')
rec('S10', 3, obj('talk', ['NPC015'], 1, 'SET01_BLOCK08'), turn_in='NPC015', suffix='B', final=True,
    title='Share the account and a meal', dialogue=DIA('S10'), note='Shared meal closes with Pellow (giver).')"""),
("""rec('S11', 3, obj('talk', ['ROLE_S11_GARDENER'], 1, 'SET01_BLOCK09'), turn_in='NPC004', final=True,
    title='Explain it to the gardener', dialogue=DIA('S11'), note='The gardener has no canon NPC row; Elda (giver) closes the quest.')""",
"""rec('S11', 3, obj('interact', ['OBJ_S11_GARDENER'], 1, 'SET01_BLOCK09', 4.0), turn_in='NPC004', final=True,
    title='Explain it to the gardener', dialogue=DIA('S11'), note='The gardener is a stand-in person; Elda (giver) receives the result.')"""),
("""rec('S12', 2, obj('choose', [b['id']], 1, 'SET01_BLOCK09', 4.0, b['options']), title='Pick the arrangement',
    note='Keeping the creature unchanged is expressed through the canon BR_GARDEN choice; no option alters the animal.')
rec('S12', 3, obj('talk', ['ROLE_S11_GARDENER'], 1, 'SET01_BLOCK09'), turn_in='NPC004', final=True,
    title='Return to a usable garden', dialogue=DIA('S12'), note='Return visit is a talk with the gardener role; Elda closes.')""",
"""rec('S12', 2, obj('choose', ['OBJ_GARDEN_BOUNDARY'], 1, 'SET01_BLOCK09', 4.0, b['options']), title='Pick the arrangement',
    note='Keeping the creature unchanged is expressed through the canon BR_GARDEN choice; no option alters the animal.',
    src_extra='quest_branches.json#BR_GARDEN')
rec('S12', 3, obj('interact', ['OBJ_S11_GARDENER'], 1, 'SET01_BLOCK09', 4.0), turn_in='NPC004', final=True,
    title='Return to a usable garden', dialogue=DIA('S12'), note='Return visit to the gardener stand-in; Elda (giver) receives the result.')"""),
("""rec('S14', 3, obj('talk', ['ROLE_S14_WORKER'], 1, 'P01'), turn_in='NPC031', final=True, title='Watch a worker use it',
    dialogue=DIA('S14'), note='Watching is closed by a short talk with the worker after their walk; Pem closes.')""",
"""rec('S14', 3, obj('interact', ['OBJ_S14_WORKER'], 1, 'P01', 6.0), turn_in='NPC031', final=True, title='Watch a worker use it',
    dialogue=DIA('S14'), note='The worker stand-in walks the route; the record completes when the player meets them at the end. Pem receives.')"""),
("""rec('S15', 2, obj('talk', ['NPC207', 'ROLE_S15_WITNESS'], 2, 'SET01_BLOCK04'), title='Learn why it went to repair',
    note='Witness has no canon NPC row; a role stands in.')
rec('S15', 3, obj('talk', ['ROLE_S15_ACCUSER'], 1, 'P01'), turn_in='NPC207', final=True, title='Show the accuser the facts',
    dialogue=DIA('S15'), note='The accuser has no canon NPC row; Osk (giver) closes. No combat trial.')""",
"""rec('S15', 2, obj('talk', ['NPC207'], 1, 'SET01_BLOCK04'), turn_in='NPC207', suffix='A', completes=False, title="Hear Osk's reason",
    note='Split: Osk (canon NPC) then the witness stand-in.')
rec('S15', 2, obj('interact', ['OBJ_S15_WITNESS'], 1, 'SET01_BLOCK04', 4.0), suffix='B', title='Hear the witness',
    note='Witness has no canon NPC row; a stand-in person.')
rec('S15', 3, obj('interact', ['OBJ_S15_ACCUSER'], 1, 'P01', 4.0), turn_in='NPC207', final=True, title='Show the accuser the facts',
    dialogue=DIA('S15'), note='The accuser is a stand-in person; Osk (giver) receives. No combat trial.')"""),
("""rec('S16', 3, obj('talk', ['ROLE_S15_ACCUSER', 'NPC207'], 2, 'SET01_BLOCK01'), turn_in='NPC207', final=True,
    title='Let Osk answer the apology', dialogue=DIA('S16'), note='The apology is offered; Osk decides in dialogue (no forced forgiveness).')""",
"""rec('S16', 3, obj('interact', ['OBJ_S15_ACCUSER'], 1, 'SET01_BLOCK01', 4.0), suffix='A', completes=False, title='Bring the apology',
    note='The accuser stand-in offers the apology.')
rec('S16', 3, obj('talk', ['NPC207'], 1, 'SET01_BLOCK01'), turn_in='NPC207', suffix='B', final=True,
    title='Let Osk answer the apology', dialogue=DIA('S16'), note='Osk decides in dialogue (no forced forgiveness).')"""),
("""rec('S17', 3, obj('talk', ['ROLE_S18_RECIPIENT'], 1, 'P01'), turn_in='NPC208', final=True, title='Verify the recipient',
    dialogue=DIA('S17'), note='The recipient family has no canon NPC row; Sirin closes.')""",
"""rec('S17', 3, obj('interact', ['OBJ_S18_RECIPIENT'], 1, 'P01', 4.0), turn_in='NPC208', final=True, title='Verify the recipient',
    dialogue=DIA('S17'), note='The recipient family is a stand-in person; Sirin (giver) receives.')"""),
("""rec('S18', 2, obj('choose', [b['id']], 1, 'P01', 4.0, b['options']), turn_in='ROLE_S18_RECIPIENT', title='Ask where it may stand',
    note='The recipient chooses placement through canon BR_MEMORIAL.')""",
"""rec('S18', 2, obj('choose', ['OBJ_MEMORIAL', 'OBJ_S18_RECIPIENT'], 1, 'P01', 4.0, b['options']), title='Ask where it may stand',
    note='The recipient chooses placement through the canon BR_MEMORIAL options.', src_extra='quest_branches.json#BR_MEMORIAL')"""),
("""rec('S19', 2, obj('talk', ['ROLE_S19_RECIPIENT'], 1, 'SET01_BLOCK09'), title='Compare terms and expectation',
    note='The distrustful recipient has no canon NPC row; a role stands in.')""",
"""rec('S19', 2, obj('interact', ['OBJ_S19_RECIPIENT'], 1, 'SET01_BLOCK09', 4.0), title='Compare terms and expectation',
    note='The distrustful recipient has no canon NPC row; a stand-in person.')"""),
("""rec('S20', 1, obj('talk', ['NPC210', 'ROLE_S19_RECIPIENT'], 2, 'P01'), title='Agree the handover', dialogue=DIA('S20'),
    note='Agreement is a talk with both sides.')
rec('S20', 2, obj('deliver', ['OBJ_COURIER_PARCEL'], 1, 'SET01_BLOCK09'), turn_in='ROLE_S19_RECIPIENT', title='Deliver the useful item',
    note='The parcel object is reused as the useful item.')""",
"""rec('S20', 1, obj('talk', ['NPC210'], 1, 'P01'), turn_in='NPC210', suffix='A', completes=False, title='Agree terms with Tessa',
    dialogue=DIA('S20'), note='Split: Tessa (canon NPC) then the recipient stand-in.')
rec('S20', 1, obj('interact', ['OBJ_S19_RECIPIENT'], 1, 'SET01_BLOCK09', 4.0), suffix='B', title='Agree terms with the recipient',
    note='The recipient is a stand-in person.')
rec('S20', 2, obj('interact', ['OBJ_S19_RECIPIENT'], 1, 'SET01_BLOCK09', 4.0), title='Deliver the useful item',
    note='Handing over the parcel (OBJ_COURIER_PARCEL) to the recipient stand-in is one interaction.')"""),
("""rec('S22', 1, obj('talk', ['ROLE_S22_DESCENDANT'], 1, 'P01'), title='Find the living relative', dialogue=DIA('S22'),
    note='The descendant has no canon NPC row; arrives at P01 once road_open is set.')""",
"""rec('S22', 1, obj('interact', ['OBJ_S22_DESCENDANT'], 1, 'P01', 4.0), title='Find the living relative', dialogue=DIA('S22'),
    note='The descendant is a stand-in person who arrives at P01 once road_open is set.')"""),
("""rec('S22', 3, obj('talk', ['NPC209', 'ROLE_S22_DESCENDANT'], 2, 'P01'), turn_in='NPC209', final=True,
    title='Keep the connection, with consent', dialogue=DIA('S22'), note='Both agree in dialogue; no archive pass.')""",
"""rec('S22', 3, obj('talk', ['NPC209'], 1, 'P01'), turn_in='NPC209', final=True,
    title='Keep the connection, with consent', dialogue=DIA('S22'), note='Maelin and the descendant agree in one conversation; no archive pass.')"""),
("""rec('S24', 1, obj('choose', [b['id']], 1, 'P01', 4.0, b['options']), suffix='A', completes=False, title='Pick who to help first',
    dialogue=DIA('S24'), note='Canon BR_WORK only changes the first return conversation; both workspaces are still required.')""",
"""rec('S24', 1, obj('choose', ['NPC204', 'NPC205'], 1, 'P01', 4.0, b['options']), suffix='A', completes=False, title='Pick who to help first',
    dialogue=DIA('S24'), note='Canon BR_WORK options only change the first return conversation; both workspaces are still required.',
    src_extra='quest_branches.json#BR_WORK')"""),
("""rec('S29', 2, obj('talk', ['ROLE_S29_CONTESTANT_A', 'ROLE_S29_CONTESTANT_B'], 2, 'SET01_BLOCK01'), title='Trace the mix-up',
    note='Two competing accounts; contestants have no canon NPC rows.')""",
"""rec('S29', 2, obj('interact', ['OBJ_S29_CONTESTANT_A', 'OBJ_S29_CONTESTANT_B'], 2, 'SET01_BLOCK01', 4.0), title='Trace the mix-up',
    note='Two competing accounts from stand-in contestants (no canon NPC rows).')"""),
("""rec('S76', 3, obj('deliver', ['OBJ_S76_MARKED_SACK'], 1, 'P01'), turn_in='ROLE_S76_HERDER', suffix='A', completes=False,
    title='Return the marked sack', note='The herder has no canon NPC row; the sack goes back to them.')""",
"""rec('S76', 3, obj('interact', ['OBJ_S76_HERDER'], 1, 'P01', 4.0), suffix='A', completes=False,
    title='Return the marked sack', note='The sack (OBJ_S76_MARKED_SACK, collected at the den) goes back to the herder stand-in.')"""),
]
for a, b in R:
    n = t.count(a)
    assert n == 1, (n, a[:90])
    t = t.replace(a, b)
open(p, 'w', encoding='utf-8').write(t)
print('ok', len(R))
