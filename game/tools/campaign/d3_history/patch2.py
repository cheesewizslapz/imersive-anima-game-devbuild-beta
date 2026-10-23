import sys
p = sys.argv[1]
t = open(p, encoding='utf-8').read()
R = [
("rec('S76', 3, obj('interact', ['OBJ_S76_HERDER'], 1, 'P01', 4.0), suffix='A', completes=False,",
 "m('MK_S76_DEN', 'The pack den off the supply path.')\nrec('S76', 3, obj('collect', ['OBJ_S76_MARKED_SACK'], 1, 'P01'), suffix='A', completes=False,\n    title='Recover the marked sack', note='The sack waits in the den after the pack is cleared; stand-in object.')\nrec('S76', 3, obj('interact', ['OBJ_S76_HERDER'], 1, 'P01', 4.0), suffix='B', completes=False,"),
("rec('S76', 3, obj('talk', ['NPC004'], 1, 'P01'), turn_in='NPC004', suffix='B', final=True,",
 "rec('S76', 3, obj('talk', ['NPC004'], 1, 'P01'), turn_in='NPC004', suffix='C', final=True,"),
("            reqs.append(f'{pre}_3_complete')", "            reqs.append(f'{pre}_complete')"),
("""    if r['completes_stage']:
        g['flags'].insert(0, f"{r['stage']}_complete")
        prev_done[qid] = f"{r['stage']}_complete"
    else:
        g['flags'].insert(0, f"{r['id']}_done")
        prev_done[qid] = f"{r['id']}_done\"""",
"""    # Side stage ids (S01_1) have no canon checkpoint flag, so every record grants its step flag <record id>_done.
    g['flags'].insert(0, f"{r['id']}_done")
    prev_done[qid] = f"{r['id']}_done\""""),
("(ROLE_*, MK_*, OBJ_S*, ENC_*, HUM_*)", "(MK_*, OBJ_S*, ENC_*, HUM_*)"),
("""'pacing, not gates). ROLE_* are unnamed canon roles (borrowers, gardener, herder...) that have no npcs.json row. '""",
 """'pacing, not gates). Unnamed canon people (borrowers, gardener, herder...) have no npcs.json row and the checker '
             'accepts only canon NPC ids for talk/turn_in, so they are STAND-IN PERSON objects reached with interact. '"""),
("    return any(i.startswith(('ROLE_', 'MK_', 'OBJ_S', 'ENC_', 'HUM_')) for i in ids)",
 "    return any(i in PROV for i in ids)"),
]
for a, b in R:
    n = t.count(a)
    assert n == 1, (n, a[:90])
    t = t.replace(a, b)
open(p, 'w', encoding='utf-8').write(t)
print('ok', len(R))
