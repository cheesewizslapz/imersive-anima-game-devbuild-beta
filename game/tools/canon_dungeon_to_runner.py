"""Canon dungeons -> DungeonRunner data (build-1-40, task D4-dungeons, 2026-10-19). PROVISIONAL layer.

Reads the canon design data (read-only) and writes:
  res://data/dungeons/canon/<ID>.json        one file per dungeon, in the schema scripts/dungeon/dungeon_runner.gd reads
                                              (rooms {id,c,s,y,h,sockets,slots}, edges {id,a,b,kind,path}, creatures, boss)
  res://data/campaign/dungeon_encounters.json per room: creature ids, counts, level, boss and attack timeline

Dungeons: every dungeons.json row whose level band starts below 40 (D13, D01, D02, D03). D14 [40,45] and D04 are out.

Usage (from anywhere):  python -I tools/canon_dungeon_to_runner.py [--canon <folder with dungeons.json ...>] [--check] [--encounters-only]
  --canon  canon data folder. Default: res://data/canon if it holds the files, else the design repo next to GameEngine
           (<LocalStudio>/imersive-anima-game-devbuild-beta/docs/review/full-game-design/data).
  --check  convert in memory and compare with the files on disk; exit 1 if they differ (no writes).

What is canon and what is ours (every provisional value carries "provisional": true or a note):
  canon:  room ids, names, centres, sizes, heights, interaction text, connections and requires_clear, dungeon band,
          checkpoints list, boss creature, D13 typed encounters and boss timeline, creature moves, lieutenant moves,
          loot table ids, entrance and grave survey points (terrain_fit.json).
  ours:   room overlap fixes (D13 only), socket sides and passage routes, slot positions, ordinary encounter levels,
          humanoid stand-in actors, D01-D03 encounter counts (canon gives prose), boss HP and damage multiplier choice.
Formulas (ch01 line 35): HP = 100 + 24*(L-1), attack = 12 + 4*(L-1). Group scaling (ch01 line 89) is applied at
runtime, not here: health x(1 + 0.65*(players-1)), damage x(1 + 0.08*(players-1)) capped at x2.
"""
import argparse, hashlib, json, math, sys
from pathlib import Path

ROOT = Path(__file__).resolve().parents[1]
OUT_DIR = ROOT / 'data' / 'dungeons' / 'canon'
OUT_ENC = ROOT / 'data' / 'campaign' / 'dungeon_encounters.json'
REVISION = 'build-1-40 D4 2026-10-19 (provisional)'
FILES = ['dungeons.json', 'dungeon_rooms.json', 'dungeon_room_connections.json', 'creatures.json',
         'creature_attacks.json', 'special_encounter_actors.json', 'loot_tables.json', 'terrain_fit.json']

ROOM_GAP = 6.0          # min metres between two rooms' outlines (canon entry width); closer rooms are pushed apart
WALL_MARGIN = 4.0       # an opening's centre stays this far from a wall's end (half of a 6 m opening + 1 m)
SOCKET_SPACING = 8.0    # two openings on one wall are at least this far apart
PASSAGE_CLEAR = 3.5     # passages keep this far from rooms they do not join (half a 6 m passage + wall)
U_DETOUR = 8.0          # how far a U-shaped passage runs outside the rooms
SLOT_INSET = 2.5        # slots stay this far inside a room's walls

SIDES = {'E': (1, 0), 'W': (-1, 0), 'N': (0, -1), 'S': (0, 1)}   # x east, z south (north is -z), as in the runner

# --- provisional actors (canon names them only in prose; replace when canon adds stat rows) -----------------------------
PROVISIONAL_ACTORS = {
    'PROV_CARGO_THIEF': {'name': 'Cargo thief', 'body': 'humanoid', 'canon_text': 'Specific cargo thieves (D01; ch18 Sorting Yard: two thieves)'},
    'PROV_HOSTILE_SCAVENGER': {'name': 'Hostile scavenger', 'body': 'animal', 'canon_text': 'Hostile scavengers (D02 minor threats; species not named)'},
    'PROV_SMUGGLING_WATCH': {'name': 'Smuggling watch', 'body': 'humanoid', 'canon_text': 'Smuggling watch and lieutenant (D03); lookout in Store Shell; Loading Signal calls two ordinary reinforcements'},
}
# B0-data (2026-10-20): one HUM_* id per canon-less enemy lives in res://data/campaign/humanoid_enemies.json; the PROV_*
# ids above stay as its aliases (the runner files and stand-in bindings use them).
HUMANOID_IDS = {'PROV_CARGO_THIEF': 'HUM_CARGO_THIEF', 'PROV_HOSTILE_SCAVENGER': 'HUM_HOSTILE_SCAVENGER',
                'PROV_SMUGGLING_WATCH': 'HUM_SMUGGLING_WATCH'}
BODY = {   # runner fields canon does not give (speed m/s, aggro m, hit radius, height, scale, colour)
    'animal': {'speed': 4.6, 'aggro': 12.0, 'hit_radius': 0.8, 'height': 1.1, 'scale': 0.9, 'colour': [0.55, 0.5, 0.38]},
    'humanoid': {'speed': 3.8, 'aggro': 14.0, 'hit_radius': 0.6, 'height': 1.8, 'scale': 1.0, 'colour': [0.45, 0.42, 0.5]},
    'boss_animal': {'speed': 3.2, 'aggro': 40.0, 'hit_radius': 2.6, 'height': 3.2, 'scale': 2.2, 'colour': [0.6, 0.48, 0.35]},
    'boss_humanoid': {'speed': 3.8, 'aggro': 30.0, 'hit_radius': 0.7, 'height': 1.9, 'scale': 1.1, 'colour': [0.5, 0.35, 0.3]},
}

# --- D01-D03 room encounters: canon is prose, these counts are ours (D13 comes from its typed 'encounter' rows) -------
PROSE_ENCOUNTERS = {
    'D01_ROOM01': [{'creature': 'PROV_CARGO_THIEF', 'packs': 1, 'pack_size': 2, 'basis': 'canon prose: fighting two thieves'}],
    'D01_ROOM02': [],
    'D01_ROOM04': [],
    'D02_ROOM01': [],
    'D02_ROOM02': [{'creature': 'PROV_HOSTILE_SCAVENGER', 'packs': 2, 'pack_size': 2,
                    'basis': 'canon prose: clear packs in two separated work bays; pack size 2 copied from D13 typed rows'}],
    'D02_ROOM04': [{'creature': 'PROV_HOSTILE_SCAVENGER', 'packs': 2, 'pack_size': 2, 'objective': 'hold', 'waves': True,
                    'basis': 'canon prose: hold work pauses while crew makes the exit usable; two waves of two are ours'}],
    'D03_ROOM01': [{'creature': 'PROV_SMUGGLING_WATCH', 'packs': 1, 'pack_size': 1, 'role': 'lookout',
                    'basis': 'canon prose: confront a lookout'}],
    'D03_ROOM02': [{'creature': 'PROV_SMUGGLING_WATCH', 'packs': 1, 'pack_size': 3, 'basis': 'canon prose: clear specific smugglers; count 3 is ours'},
                   {'creature': 'CR002', 'packs': 1, 'pack_size': 2, 'optional': True,
                    'basis': 'canon prose: an unrelated cistern pack uses a side bay; species CR002 Varesh (R02 pack hunter) is ours'}],
    'D03_ROOM04': [],
}
PHASE2_PRESSURE = {
    'D01': {'type': 'route_pressure', 'text': 'Falling dust marks a second charge lane; both lateral escape lanes stay open.'},
    'D02': {'type': 'route_pressure', 'text': 'A second burrow route opens under loose rubble; stable slabs stay safe.'},
}


def sha(p: Path) -> str:
    return hashlib.sha256(p.read_bytes()).hexdigest()


def load(folder: Path, name: str):
    return json.loads((folder / name).read_text(encoding='utf-8'))


def find_canon(arg):
    cands = [Path(arg)] if arg else [ROOT / 'data' / 'canon',
                                     ROOT.parents[1] / 'imersive-anima-game-devbuild-beta' / 'docs' / 'review' / 'full-game-design' / 'data']
    for c in cands:
        if all((c / f).exists() for f in FILES):
            return c
    sys.exit('canon data not found; pass --canon <folder>')


def base_hp(lv): return 100 + 24 * (lv - 1)
def base_atk(lv): return 12 + 4 * (lv - 1)
def r2(v): return round(float(v), 3)


# --- layout -------------------------------------------------------------------------------------------------------------
class Room:
    def __init__(self, row):
        self.id = row['id']
        self.row = row
        lc, sz = row['local_center'], row['size_m']
        self.cx, self.cz, self.y = float(lc[0]), float(lc[2]), float(lc[1])
        self.sx, self.h, self.sz = float(sz[0]), float(sz[1]), float(sz[2])
        self.sockets = []          # {id, side, off}
        self.adjusted = None

    @property
    def rect(self):
        return (self.cx - self.sx / 2, self.cz - self.sz / 2, self.cx + self.sx / 2, self.cz + self.sz / 2)

    def wall_len(self, side):
        return self.sz if side in 'EW' else self.sx

    def socket_pos(self, side, off):
        x0, z0, x1, z1 = self.rect
        return {'E': (x1, self.cz + off), 'W': (x0, self.cz + off), 'N': (self.cx + off, z0), 'S': (self.cx + off, z1)}[side]


def rects_close(a, b, gap):
    return a[0] < b[2] + gap and b[0] < a[2] + gap and a[1] < b[3] + gap and b[1] < a[3] + gap


def separate(rooms):
    """Push later rooms out of earlier ones (canon D13 offsets overlap; canon calls them local topology only)."""
    placed = []
    for r in rooms:
        orig = (r.cx, r.cz)
        for _ in range(64):
            hit = next((p for p in placed if rects_close(r.rect, p.rect, ROOM_GAP)), None)
            if hit is None:
                break
            a, b = r.rect, hit.rect
            dx = (b[2] + ROOM_GAP - a[0]) if r.cx >= hit.cx else -(a[2] - (b[0] - ROOM_GAP))
            dz = (b[3] + ROOM_GAP - a[1]) if r.cz >= hit.cz else -(a[3] - (b[1] - ROOM_GAP))
            if abs(dx) <= abs(dz):
                r.cx += dx
            else:
                r.cz += dz
        if (r.cx, r.cz) != orig:
            r.adjusted = {'canon_local_center_xz': [orig[0], orig[1]], 'used_xz': [r.cx, r.cz], 'provisional': True,
                          'reason': 'canon offsets overlap another room or leave under %.0f m; pushed apart on the shorter axis' % ROOM_GAP}
        placed.append(r)


def seg_hits_rect(p, q, rect, pad):
    x0, z0, x1, z1 = rect[0] - pad, rect[1] - pad, rect[2] + pad, rect[3] + pad
    lo_x, hi_x, lo_z, hi_z = min(p[0], q[0]), max(p[0], q[0]), min(p[1], q[1]), max(p[1], q[1])
    e = 1e-6
    if abs(p[0] - q[0]) < e:   # along z
        return x0 + e < p[0] < x1 - e and max(lo_z, z0) < min(hi_z, z1) - e
    return z0 + e < p[1] < z1 - e and max(lo_x, x0) < min(hi_x, x1) - e


def boxes_overlap(p, q, s, t, pad):
    a = (min(p[0], q[0]) - pad, min(p[1], q[1]) - pad, max(p[0], q[0]) + pad, max(p[1], q[1]) + pad)
    b = (min(s[0], t[0]), min(s[1], t[1]), max(s[0], t[0]), max(s[1], t[1]))
    return a[0] <= b[2] and b[0] <= a[2] and a[1] <= b[3] and b[1] <= a[3]


def pick_off(room, side, target_xz):
    half = room.wall_len(side) / 2 - WALL_MARGIN
    if half < 0:
        return None
    along = (target_xz[1] - room.cz) if side in 'EW' else (target_xz[0] - room.cx)
    base = max(-half, min(half, along))
    used = [s['off'] for s in room.sockets if s['side'] == side]
    for k in range(0, 40):
        for sgn in ((1,) if k == 0 else (1, -1)):
            off = round(base + sgn * k * 2.0)
            if -half <= off <= half and all(abs(off - u) >= SOCKET_SPACING for u in used):
                return float(off)
    return None


def route(a, b, side_a, side_b, off_a, off_b):
    pa, pb = a.socket_pos(side_a, off_a), b.socket_pos(side_b, off_b)
    oa, ob = SIDES[side_a], SIDES[side_b]
    pts = None
    if oa[0] == -ob[0] and oa[1] == -ob[1]:                        # facing walls: straight or Z
        gap = (pb[0] - pa[0]) * oa[0] + (pb[1] - pa[1]) * oa[1]
        if gap < 2.0:
            return None
        if oa[0] != 0:
            mx = (pa[0] + pb[0]) / 2
            pts = [pa, (mx, pa[1]), (mx, pb[1]), pb]
        else:
            mz = (pa[1] + pb[1]) / 2
            pts = [pa, (pa[0], mz), (pb[0], mz), pb]
    elif oa == ob:                                                  # same side: U around the outside
        if oa[0] != 0:
            lx = (max(pa[0], pb[0]) if oa[0] > 0 else min(pa[0], pb[0])) + oa[0] * U_DETOUR
            pts = [pa, (lx, pa[1]), (lx, pb[1]), pb]
        else:
            lz = (max(pa[1], pb[1]) if oa[1] > 0 else min(pa[1], pb[1])) + oa[1] * U_DETOUR
            pts = [pa, (pa[0], lz), (pb[0], lz), pb]
    else:                                                           # perpendicular: L
        corner = (pa[0], pb[1]) if oa[0] == 0 else (pb[0], pa[1])
        d1 = (corner[0] - pa[0]) * oa[0] + (corner[1] - pa[1]) * oa[1]
        d2 = (corner[0] - pb[0]) * ob[0] + (corner[1] - pb[1]) * ob[1]
        if d1 < 2.0 or d2 < 2.0:
            return None
        pts = [pa, corner, pb]
    out = []
    for p in pts:
        p = (r2(p[0]), r2(p[1]))
        if not out or out[-1] != p:
            out.append(p)
    i = 1
    while i < len(out) - 1:   # drop collinear middle points
        a, b, c = out[i - 1], out[i], out[i + 1]
        if (a[0] == b[0] == c[0]) or (a[1] == b[1] == c[1]):
            out.pop(i)
        else:
            i += 1
    return out


def path_ok(pts, a, b, rooms, segs):
    for i in range(1, len(pts)):
        p, q = pts[i - 1], pts[i]
        for r in rooms:
            pad = -0.1 if r in (a, b) else PASSAGE_CLEAR
            if seg_hits_rect(p, q, r.rect, pad):
                return False
        for s, t in segs:
            if boxes_overlap(p, q, s, t, PASSAGE_CLEAR):
                return False
    return True


def connect(a, b, rooms, segs, n):
    best = None
    for sa in 'EWNS':
        for sb in 'EWNS':
            off_a = pick_off(a, sa, (b.cx, b.cz))
            off_b = pick_off(b, sb, (a.cx, a.cz))
            if off_a is None or off_b is None:
                continue
            pts = route(a, b, sa, sb, off_a, off_b)
            if pts is None or not path_ok(pts, a, b, rooms, segs):
                continue
            length = sum(abs(pts[i][0] - pts[i - 1][0]) + abs(pts[i][1] - pts[i - 1][1]) for i in range(1, len(pts)))
            score = length + 4.0 * (len(pts) - 2)
            if best is None or score < best[0]:
                best = (score, sa, sb, off_a, off_b, pts)
    if best is None:
        sys.exit('no passage route for %s -> %s' % (a.id, b.id))
    _, sa, sb, off_a, off_b, pts = best
    ida = add_socket(a, sa, off_a)
    idb = add_socket(b, sb, off_b)
    for i in range(1, len(pts)):
        segs.append((pts[i - 1], pts[i]))
    return ida, idb, pts


def add_socket(room, side, off):
    n = sum(1 for s in room.sockets if s['side'] == side)
    sid = side if n == 0 else '%s%d' % (side, n + 1)
    room.sockets.append({'id': sid, 'side': side, 'off': off})
    return sid


# --- encounter maths ------------------------------------------------------------------------------------------------------
def moves_for(cid, attacks, lv, atk_mult):
    out = []
    for m in attacks:
        if m['creature'] != cid:
            continue
        out.append({'id': m['id'], 'name': m['name'], 'tell_s': m['tell_seconds'], 'active_s': m['active_seconds'],
                    'recover_s': m['recovery_seconds'], 'reach_m': m['reach_m'], 'coefficient': m['damage_coefficient'],
                    'damage': int(round(base_atk(lv) * atk_mult * m['damage_coefficient'])), 'warning': m['warning'],
                    'counter': m['counter']})
    return out


def template_moves(attacks, label, lv, atk_mult):
    """Stand-in moves: canon creature_attacks share one numeric template across all 24 creatures (MOVE1-3)."""
    ref = moves_for('CR001', attacks, lv, atk_mult)
    names = ['Testing Strike', 'Pressing Attack', 'Committed Attack']
    for i, m in enumerate(ref):
        m['id'] = '%s_MOVE%d' % (label, i + 1)
        m['name'] = names[i]
        m['warning'] = 'Stand-in: shared canon move template (creature_attacks MOVE%d numbers).' % (i + 1)
        m['counter'] = 'Stand-in: step out of the shown reach during the tell.'
        m['provisional'] = True
    return ref


def runner_creature(label, cid, lv, hp_mult, atk_mult, moves, body, drop):
    light = moves[0]
    d = {'label': label, 'canon_id': cid, 'level': lv, 'hp': int(round(base_hp(lv) * hp_mult)),
         'reach': light['reach_m'], 'damage': light['damage'], 'windup': light['tell_s'], 'recover': light['recover_s'],
         'drop': drop, 'xp': 0, 'moves': moves, 'hp_multiplier': hp_mult, 'attack_multiplier': atk_mult,
         'leash_note': 'Ordinary animals stop pursuit twenty metres beyond the visible territory boundary (creatures.json retreat).'}
    d.update(BODY[body])
    return d


# --- conversion -----------------------------------------------------------------------------------------------------------
def convert(canon: Path):
    dungeons = load(canon, 'dungeons.json')
    rooms_all = load(canon, 'dungeon_rooms.json')
    conns_all = load(canon, 'dungeon_room_connections.json')
    creatures = {c['id']: c for c in load(canon, 'creatures.json')}
    attacks = load(canon, 'creature_attacks.json')
    specials = {s['id']: s for s in load(canon, 'special_encounter_actors.json')}
    loot = {l['id']: l for l in load(canon, 'loot_tables.json')}
    tf = {r['id']: r for r in load(canon, 'terrain_fit.json')['records'] if isinstance(r, dict) and 'id' in r}
    sources = {f: sha(canon / f) for f in FILES}

    picked = [d for d in dungeons if d['levels'][0] < 40]
    picked.sort(key=lambda d: d['levels'][0])
    out_files = {}
    enc = {'id': 'dungeon_encounters', 'revision': REVISION, 'provisional': True,
           'note': 'Per-room encounters for the canon dungeons below level 40, written by tools/canon_dungeon_to_runner.py. '
                   'Canon-typed values are marked basis "canon"; everything else is a provisional default to tune in playtest.',
           'canon_sources_sha256': sources,
           'formulas': {'hp': '100 + 24*(L-1) times the health multiplier', 'attack': '(12 + 4*(L-1)) * attack multiplier * move coefficient',
                        'group_scaling': 'runtime: health x(1 + 0.65*(players-1)); damage x(1 + 0.08*(players-1)) capped at x2 (ch01 line 89)',
                        'ordinary_level': 'PROVISIONAL: midpoint of the dungeon band, rounded down (world_level_policy: explicit level inside the band)',
                        'boss_level': 'PROVISIONAL: creature catalog level clamped to [ordinary level, band top]; band top when the boss has no catalog level'},
           'boss_multiplier_ambiguity': {
               'status': 'OPEN (report to OPEN-QUESTIONS); PROVISIONAL choice applied',
               'conflict': 'dungeons.json boss_health_multiplier 12 / boss_damage_multiplier 1.4 (D01, D02) versus creatures.json '
                           'health_multiplier 8 / attack_multiplier 1.2 for the same bosses CR003 and CR004: 50% more boss HP.',
               'applied': 'creature catalog values where the boss has a boss-class catalog row (multiplier above 2): D01 CR003, D02 CR004. '
                          'D13 uses the dungeon values (10 / 1.3): CR001\'s catalog row (2 / 1.2) is the ordinary family and the D13 boss is a '
                          'larger variant. D03 uses the dungeon values (12 / 1.4): the lieutenant has no catalog row.'},
           'canon_creature_ids': sorted(creatures), 'canon_special_actor_ids': sorted(specials),
           'provisional_actors': {}, 'dungeons': {}}

    for d in picked:
        did = d['id']
        lo, hi = d['levels']
        ord_lv = (lo + hi) // 2
        rows = [r for r in rooms_all if r['dungeon'] == did]
        conns = [c for c in conns_all if c['dungeon'] == did]
        rooms = [Room(r) for r in rows]
        by_id = {r.id: r for r in rooms}
        separate(rooms)

        # main path and the boss room
        boss_room = next((r for r in rows if (r.get('encounter') or {}).get('boss')), None)
        if boss_room is None:
            # D01-D03: the room whose interaction names the boss fight (third room in all three)
            name = (creatures.get(d.get('boss_creature') or '', {}).get('name') or '').lower()
            boss_room = next((r for r in rows if (name and name in r['interaction'].lower()) or 'lieutenant' in r['interaction'].lower()), rows[2])
        boss_rid = boss_room['id']
        start_rid = rows[0]['id']
        fwd = {}
        for c in conns:
            fwd.setdefault(c['origin'], []).append(c)
        # main path = BFS start -> boss over edges without requires_clear
        prev, queue = {start_rid: None}, [start_rid]
        while queue:
            cur = queue.pop(0)
            for c in fwd.get(cur, []):
                if c.get('requires_clear') or c['destination'] in prev:
                    continue
                prev[c['destination']] = cur
                queue.append(c['destination'])
        main_path, cur = [], boss_rid
        while cur is not None:
            main_path.insert(0, cur)
            cur = prev.get(cur)
        pre_boss_rid = main_path[-2]
        mid_rid = main_path[1] if len(main_path) > 2 else main_path[-2]
        # exit: D13's public exit is the entrance room via the clear-triggered shortcut; D01-D03 end in the last room
        shortcut = next((c for c in conns if c.get('requires_clear')), None)
        exit_rid = start_rid if shortcut and shortcut['destination'] == start_rid else rows[-1]['id']

        # passages
        segs, edges = [], []
        for c in conns:
            a, b = by_id[c['origin']], by_id[c['destination']]
            sa, sb, pts = connect(a, b, rooms, segs, len(edges))
            e = {'id': c['id'], 'a': '%s.%s' % (a.id, sa), 'b': '%s.%s' % (b.id, sb), 'kind': 'open',
                 'path': [[p[0], p[1]] for p in pts], 'width_m': c['width_m'], 'return_route': c['return_route']}
            if c['destination'] == boss_rid:
                e['boss_door'] = True
            if c.get('requires_clear'):
                e.update({'kind': 'oneway', 'open_from': a.id, 'requires_clear': True,
                          'hint_near': 'Sealed from the far side. It opens once the brood chamber is clear.'})
            if 'geometry_status' in c:
                e['canon_geometry_status'] = c['geometry_status']
            edges.append(e)

        # slots
        def sock(room, sid):
            s = next(s for s in room.sockets if s['id'] == sid)
            return s

        def inward_from(room, sid, depth, lateral=0.0):
            s = sock(room, sid)
            ox, oz = SIDES[s['side']]
            px, pz = room.socket_pos(s['side'], s['off'])
            x, z = px - ox * depth + (oz != 0) * lateral, pz - oz * depth + (ox != 0) * lateral
            return clamp_in(room, x - room.cx, z - room.cz)

        def clamp_in(room, ax, az):
            hx, hz = room.sx / 2 - SLOT_INSET, room.sz / 2 - SLOT_INSET
            return [r2(max(-hx, min(hx, ax))), r2(max(-hz, min(hz, az)))]

        def socket_to(room_id, other_id):
            for e in edges:
                ra, sa = e['a'].split('.')
                rb, sb = e['b'].split('.')
                if ra == room_id and rb == other_id:
                    return sa
                if rb == room_id and ra == other_id:
                    return sb
            return None

        slots = {r.id: [] for r in rooms}
        start = by_id[start_rid]
        first_out = socket_to(start_rid, main_path[1])
        fo = sock(start, first_out)
        # the entrance sits on the wall opposite the first passage
        opp = {'E': 'W', 'W': 'E', 'N': 'S', 'S': 'N'}[fo['side']]
        ox, oz = SIDES[opp]
        ent_at = clamp_in(start, ox * (start.sx / 2), oz * (start.sz / 2))
        spawn_at = clamp_in(start, ent_at[0] - ox * 2.5, ent_at[1] - oz * 2.5)
        face = (-ox, -oz)
        yaw = round(math.degrees(math.atan2(-face[0], -face[1])), 1)
        slots[start_rid].append({'id': '%s_entrance' % did, 'type': 'entrance', 'at': ent_at,
                                 'world_anchor': 'entrance', 'text': 'Way out to the surface.'})
        slots[start_rid].append({'id': '%s_cp_entrance' % did, 'type': 'rest', 'checkpoint': 'entrance',
                                 'at': clamp_in(start, spawn_at[0] + (oz != 0) * 3.0, spawn_at[1] + (ox != 0) * 3.0)})
        mid = by_id[mid_rid]
        mid_in = socket_to(mid_rid, main_path[main_path.index(mid_rid) - 1])
        slots[mid_rid].append({'id': '%s_cp_mid' % did, 'type': 'rest', 'checkpoint': 'secured mid-route',
                               'at': inward_from(mid, mid_in, 4.0, 3.0)})
        pre = by_id[pre_boss_rid]
        pre_out = socket_to(pre_boss_rid, boss_rid)
        slots[pre_boss_rid].append({'id': '%s_cp_pre_boss' % did, 'type': 'rest', 'checkpoint': 'pre-boss',
                                    'at': inward_from(pre, pre_out, 4.0, -3.0),
                                    'text': 'Boss-room entry shows the retreat and checkpoint rule (ch18 acceptance).'})
        ex = by_id[exit_rid]
        if exit_rid == start_rid:
            exit_slot = {'id': '%s_exit' % did, 'type': 'exit', 'at': clamp_in(ex, ent_at[0] + (oz != 0) * 5.0, ent_at[1] + (ox != 0) * 5.0),
                         'requires': 'boss_clear', 'via_edge': shortcut['id'], 'text': rows[0]['interaction'].strip()}
        else:
            back = socket_to(exit_rid, main_path[-1]) or ex.sockets[0]['id']
            s = sock(ex, back)
            sx_, sz_ = SIDES[s['side']]
            exit_slot = {'id': '%s_exit' % did, 'type': 'exit', 'at': clamp_in(ex, -sx_ * ex.sx / 2, -sz_ * ex.sz / 2),
                         'requires': 'boss_clear', 'returns_to': 'entrance', 'text': ex.row['interaction'].strip()}
        slots[exit_rid].append(exit_slot)
        if shortcut:
            br = by_id[shortcut['origin']]
            sid = next(e for e in edges if e['id'] == shortcut['id'])['a'].split('.')[1]
            slots[br.id].append({'id': '%s_shortcut_lever' % did, 'type': 'lever', 'at': inward_from(br, sid, 3.0, 3.0),
                                 'opens': shortcut['id'], 'requires_clear': True,
                                 'text': 'The return shortcut. It opens once this room is clear.'})
        for r in rooms:
            slots[r.id].append({'id': '%s_objective' % r.id, 'type': 'objective', 'at': clamp_in(r, -r.sx * 0.15, r.sz * 0.3),
                                'text': r.row['interaction'].strip(), 'landmark': r.row['visual_landmark'],
                                'optional': bool(r.row.get('optional'))})

        # encounters
        creatures_out, boss_out, enc_rooms = {}, {}, {}
        body_of = lambda cid: PROVISIONAL_ACTORS[cid]['body'] if cid in PROVISIONAL_ACTORS else 'animal'

        def ensure_creature(cid, lv):
            if cid in creatures_out:
                return creatures_out[cid]
            if cid in creatures:
                c = creatures[cid]
                mv = moves_for(cid, attacks, lv, c['attack_multiplier'])
                creatures_out[cid] = runner_creature(c['name'], cid, lv, c['health_multiplier'], c['attack_multiplier'], mv, 'animal', 'normal_enemy')
            else:
                p = PROVISIONAL_ACTORS[cid]
                mv = template_moves(attacks, cid, lv, 1.0)
                creatures_out[cid] = runner_creature('STAND-IN: ' + p['name'], cid, lv, 1.0, 1.0, mv, p['body'], 'normal_enemy')
                creatures_out[cid]['provisional'] = True
                enc['provisional_actors'][cid] = dict(p, level_rule='ordinary level of the dungeon', hp_multiplier=1.0,
                                                      attack_multiplier=1.0, moves='shared canon move template (creature_attacks MOVE1-3)',
                                                      humanoid_id=HUMANOID_IDS[cid],
                                                      stats='res://data/campaign/humanoid_enemies.json enemies.' + HUMANOID_IDS[cid])
            return creatures_out[cid]

        for r in rooms:
            row = r.row
            groups = []
            if 'encounter' in row:
                t = row['encounter']
                if t.get('ordinary_packs', 0) > 0:
                    groups.append({'creature': t['family'], 'packs': t['ordinary_packs'], 'pack_size': t['pack_size'], 'basis': 'canon typed encounter'})
            else:
                groups = [dict(g) for g in PROSE_ENCOUNTERS.get(r.id, [])]
            room_enc = {'name': row['name'], 'optional': bool(row.get('optional')), 'encounters': [], 'boss': None}
            n = 0
            for gi, g in enumerate(groups):
                cr = ensure_creature(g['creature'], ord_lv)
                count = g['packs'] * g['pack_size']
                e = {'creature': g['creature'], 'name': cr['label'], 'count': count, 'packs': g['packs'], 'pack_size': g['pack_size'],
                     'level': ord_lv, 'hp': cr['hp'], 'optional': bool(g.get('optional')), 'basis': g['basis'],
                     'provisional': g['basis'] != 'canon typed encounter' or g['creature'] in PROVISIONAL_ACTORS,
                     'timeline': {'moves': cr['moves'], 'selection': 'No repeated heavy move without one other action; no lethal unavoidable overlap.'}}
                for k in ('objective', 'role', 'waves'):
                    if k in g:
                        e[k] = g[k]
                room_enc['encounters'].append(e)
                # place packs across the room's long axis, members 2 m apart
                long_x = r.sx >= r.sz
                for p in range(g['packs']):
                    f = ((p + 1) / (g['packs'] + 1) - 0.5) * 0.7
                    lat = (0.25 if gi % 2 == 0 else -0.25)
                    for m in range(g['pack_size']):
                        dx, dz = (f * r.sx, lat * r.sz) if long_x else (lat * r.sx, f * r.sz)
                        mo = (m - (g['pack_size'] - 1) / 2) * 2.0
                        at = clamp_in(r, dx + (0 if long_x else mo), dz + (mo if long_x else 0))
                        n += 1
                        s = {'id': '%s_c%d' % (r.id, n), 'type': 'creature', 'kind': g['creature'], 'at': at, 'leash': 8,
                             'pack': '%s_p%d_%d' % (r.id, gi + 1, p + 1), 'level': ord_lv}
                        if g.get('optional'):
                            s['optional'] = True
                        if g.get('waves'):
                            s['wave'] = p + 1
                        slots[r.id].append(s)
            if r.id == boss_rid:
                b = build_boss(d, creatures, specials, attacks, ord_lv, ensure_creature)
                boss_out[b['id']] = b['runner']
                room_enc['boss'] = b['encounter']
                slots[r.id].append({'id': '%s_boss' % did, 'type': 'boss', 'boss': b['id'], 'at': clamp_in(r, r.sx * 0.15, 0.0)})
            enc_rooms[r.id] = room_enc

        # runner file
        out_rooms = []
        for r in rooms:
            kind = 'threshold' if r.id == start_rid else 'boss' if r.id == boss_rid else 'side' if r.row.get('optional') else \
                'exit' if r.id == exit_rid else 'hall'
            rd = {'id': r.id, 'name': r.row['name'], 'kind': kind, 'c': [r2(r.cx), r2(r.cz)], 's': [r.sx, r.sz], 'y': r.y, 'h': r.h,
                  'mat': 'room', 'optional': bool(r.row.get('optional')), 'sockets': r.sockets, 'slots': slots[r.id],
                  'canon': {'local_center': r.row['local_center'], 'size_m': r.row['size_m'], 'entry_width_m': r.row['entry_width_m'],
                            'minimum_combat_clearance_m': r.row['minimum_combat_clearance_m'], 'continuity_detail': r.row['continuity_detail'],
                            'light': r.row['light'], 'layer': r.row['layer']}}
            if r.adjusted:
                rd['layout_adjusted'] = r.adjusted
            out_rooms.append(rd)
        anchor = tf.get(did, {})
        grave = tf.get('GRAVE_' + did, {})
        lt = loot.get('LOOT_' + did)
        data = {
            'id': did, 'name': d['name'], 'revision': REVISION, 'provisional': True,
            'note': 'Canon dungeon %s converted for scripts/dungeon/dungeon_runner.gd by tools/canon_dungeon_to_runner.py. Coordinates are '
                    'metres in the dungeon\'s own local frame (x east, z south, y up); a room\'s y is its floor (PROVISIONAL reading of canon '
                    'local_center y). Passages are routed by the tool; canon gives topology only. Encounters: '
                    'res://data/campaign/dungeon_encounters.json.' % did,
            'canon': {'levels': d['levels'], 'region': d.get('region', 'R02'), 'sequence': d['sequence'], 'minor_threats': d['minor_threats'],
                      'first_teach': d['first_teach'], 'optional_depth': d['optional_depth'], 'reset': d['reset'], 'loot': d['loot'],
                      'replay': d['replay'], 'entry': d.get('entry', ''), 'solo': d['solo'], 'party': d['party'],
                      'checkpoints': d['checkpoints'], 'boss_health_multiplier': d['boss_health_multiplier'],
                      'boss_damage_multiplier': d['boss_damage_multiplier'], 'sources_sha256': sources},
            'world_anchor': {'entrance_survey_xyz': anchor.get('survey_xyz'), 'entrance_status': anchor.get('status'),
                             'grave_id': 'GRAVE_' + did, 'grave_survey_xyz': grave.get('survey_xyz'),
                             'note': 'terrain_fit.json survey; the portal, interior roof and collision are separate blockout gates.'},
            'grid': 4.0,
            'spawn': {'room': start_rid, 'at': spawn_at, 'yaw_deg': yaw},
            'start_room': start_rid, 'boss_room': boss_rid, 'boss_id': next(iter(boss_out)),
            'entrance': {'room': start_rid, 'slot': '%s_entrance' % did},
            'exit': {'room': exit_rid, 'slot': exit_slot['id'], 'requires': 'boss_clear'},
            'checkpoints': [{'id': 'entrance', 'room': start_rid, 'slot': '%s_cp_entrance' % did},
                            {'id': 'secured mid-route', 'room': mid_rid, 'slot': '%s_cp_mid' % did},
                            {'id': 'pre-boss', 'room': pre_boss_rid, 'slot': '%s_cp_pre_boss' % did}],
            'main_path': main_path,
            'tiers': ['common', 'uncommon', 'rare', 'epic', 'legendary'],
            'fall': {'cost_fraction': 0.05, 'below_floor': 3.5, 'hard_floor_y': min(r.y for r in rooms) - 30.0, 'probe': 1.0},
            'lights': {'max_live': 12, 'refresh_s': 0.25},
            'lamp': {'color': [1.0, 0.72, 0.35], 'energy': 1.1, 'range': 7.5},
            'keys': {},
            'rooms': out_rooms, 'edges': edges,
            'creatures': creatures_out, 'boss': boss_out,
            'loot': {('LOOT_' + did): lt} if lt else {},
            'encounters_file': 'res://data/campaign/dungeon_encounters.json',
        }
        out_files[did] = data
        enc['dungeons'][did] = {'name': d['name'], 'levels': d['levels'], 'ordinary_level': ord_lv, 'boss_room': boss_rid,
                                'runner_file': 'res://data/dungeons/canon/%s.json' % did, 'rooms': enc_rooms}
    return out_files, enc


def build_boss(d, creatures, specials, attacks, ord_lv, ensure_creature):
    did = d['id']
    lo, hi = d['levels']
    sel = 'No repeated heavy move without one other action; no lethal unavoidable overlap.'
    if d.get('boss_creature'):
        cid = d['boss_creature']
        c = creatures[cid]
        lv = max(ord_lv, min(hi, c['level']))
        boss_class = c['health_multiplier'] > 2
        hm, am = (c['health_multiplier'], c['attack_multiplier']) if boss_class else (d['boss_health_multiplier'], d['boss_damage_multiplier'])
        src = 'creatures.json (PROVISIONAL; dungeons.json says %s / %s)' % (d['boss_health_multiplier'], d['boss_damage_multiplier']) if boss_class \
            else 'dungeons.json (creature row %s / %s is the ordinary family)' % (c['health_multiplier'], c['attack_multiplier'])
        mv = moves_for(cid, attacks, lv, am)
        name = d.get('boss_name') or c['name']
        light = mv[0]
        if did == 'D13':
            # canon-typed timeline (dungeons.json first_teach / boss_phases)
            rush = {'id': 'D13_ROOT_RUSH', 'name': 'Root Rush', 'tell_s': 1.8, 'active_s': 0.6, 'recover_s': 2.5, 'reach_m': 12,
                    'lane_width_m': 3, 'coefficient': 1.6, 'damage': int(round(base_atk(lv) * am * 1.6)),
                    'warning': 'Root dust rises and the head lowers.', 'counter': 'Sidestep, guard or use the outer refuge.',
                    'provisional_fields': ['active_s', 'coefficient']}
            ensure_creature('CR001', ord_lv)
            phases = [
                {'from': 1.0, 'to': 0.65, 'moves': [light, rush], 'basis': 'canon'},
                {'from': 0.65, 'to': 0.30, 'moves': [light, rush], 'adds': {'creature': 'CR001', 'every_s': 25, 'cap': 2, 'name': 'juvenile'}, 'basis': 'canon'},
                {'from': 0.30, 'to': 0.0, 'moves': [light, dict(rush, id='D13_DOUBLE_RUSH', name='Double Root Rush', repeats=2, repeat_gap_s=1.5)],
                 'adds': {'creature': 'CR001', 'every_s': 25, 'cap': 2, 'name': 'juvenile'}, 'basis': 'canon', 'rule': 'No unavoidable overlap.'},
            ]
        else:
            sig, com = mv[1], mv[2]
            phases = [
                {'from': 1.0, 'to': 0.65, 'moves': [light, sig], 'basis': 'canon', 'response': d['boss_phases'][0].get('response', c['counter'])},
                {'from': 0.65, 'to': 0.30, 'moves': [light, sig], 'pressure': dict(PHASE2_PRESSURE.get(did, {}), provisional=True),
                 'basis': 'canon objective; pressure detail provisional', 'canon_objective': d['boss_phases'][1]['objective']},
                {'from': 0.30, 'to': 0.0, 'moves': [light, com], 'gap_s': [0.8, 1.4], 'basis': 'canon (creature_attacks: committed version below 30%); gap provisional',
                 'canon_objective': d['boss_phases'][2]['objective']},
            ]
        body = 'boss_animal'
    else:
        cid = d['boss_actor']
        s = specials[cid]
        lv = hi
        hm, am = d['boss_health_multiplier'], d['boss_damage_multiplier']
        src = 'dungeons.json (no catalog row for %s)' % cid
        name = s['name']
        mv = []
        for i, m in enumerate(s['moves']):
            mv.append({'id': '%s_MOVE%d' % (cid, i + 1), 'name': m['name'], 'tell_s': m['tell'], 'active_s': 0.5, 'recover_s': m['recovery'],
                       'reach_m': [4, 0, 8][i], 'coefficient': m['power'], 'damage': int(round(base_atk(lv) * am * m['power'])),
                       'counter': m['counter'], 'provisional_fields': ['active_s', 'reach_m']})
        mv[1]['reinforcements'] = {'creature': 'PROV_SMUGGLING_WATCH', 'count': 2}
        ensure_creature('PROV_SMUGGLING_WATCH', ord_lv)
        phases = [
            {'from': 1.0, 'to': 0.65, 'moves': [mv[0]], 'basis': 'special_encounter_actors'},
            {'from': 0.65, 'to': 0.30, 'moves': [mv[0], mv[1]], 'basis': 'special_encounter_actors; phase split provisional'},
            {'from': 0.30, 'to': 0.10, 'moves': [mv[0], mv[1], mv[2]], 'basis': 'special_encounter_actors; phase split provisional'},
        ]
        light = mv[0]
        body = 'boss_humanoid'
    hp = int(round(base_hp(lv) * hm))
    runner = {'label': name, 'canon_id': cid, 'level': lv, 'hp': hp, 'hp_multiplier': hm, 'damage_multiplier': am,
              'multiplier_source': src, 'reach': light['reach_m'], 'damage': light['damage'], 'windup': light['tell_s'],
              'recover': light['recover_s'], 'phases': phases, 'selection': sel, 'drop': 'LOOT_' + did, 'xp': 0,
              'phase_thresholds': [p['to'] for p in phases[:-1]]}
    runner.update(BODY[body])
    if d.get('boss_actor'):
        runner['ends_at'] = 0.10
        runner['end'] = 'surrender'
        runner['end_text'] = specials[cid]['surrender']
        runner['canon_phase_text_ignored'] = 'dungeons.json D03 boss_phases response is CR022 Vareshan\'s counter (copy error); lieutenant moves used.'
    encounter = {'creature': cid, 'name': name, 'count': 1, 'level': lv, 'hp': hp, 'hp_multiplier': hm, 'damage_multiplier': am,
                 'multiplier_source': src, 'provisional_multiplier': True, 'timeline': {'phases': phases, 'selection': sel},
                 'loot_table': 'LOOT_' + did}
    if d.get('boss_actor'):
        encounter['end'] = 'surrender at 10% health'
    return {'id': cid, 'runner': runner, 'encounter': encounter}


def dumps(o):
    return json.dumps(o, indent=1, ensure_ascii=False) + '\n'


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--canon')
    ap.add_argument('--check', action='store_true')
    ap.add_argument('--encounters-only', action='store_true', help='write only data/campaign/dungeon_encounters.json')
    x = ap.parse_args()
    canon = find_canon(x.canon)
    files, enc = convert(canon)
    targets = {OUT_DIR / ('%s.json' % k): dumps(v) for k, v in files.items()}
    targets[OUT_ENC] = dumps(enc)
    if x.encounters_only:
        targets = {OUT_ENC: targets[OUT_ENC]}
    if x.check:
        bad = [str(p) for p, t in targets.items() if not p.exists() or p.read_text(encoding='utf-8') != t]
        print('CHECK', 'OK' if not bad else 'DIFFERS: ' + ', '.join(bad))
        sys.exit(1 if bad else 0)
    for p, t in targets.items():
        p.parent.mkdir(parents=True, exist_ok=True)
        p.write_text(t, encoding='utf-8', newline='\n')
        print('wrote', p.relative_to(ROOT).as_posix(), len(t), 'bytes')
    for did, dd in files.items():
        adj = [r['id'] for r in dd['rooms'] if 'layout_adjusted' in r]
        print(did, dd['name'], 'rooms', len(dd['rooms']), 'edges', len(dd['edges']), 'boss', dd['boss_id'],
              'creatures', sorted(dd['creatures']), 'adjusted', adj)


if __name__ == '__main__':
    main()
