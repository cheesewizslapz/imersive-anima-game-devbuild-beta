"""D5-standins: copy CC0 stand-in packs into v4.3 and write res://data/campaign/asset_bindings.json.
Run: python -I tools/campaign/build_standin_bindings.py  (idempotent; copies only, never moves or edits sources)."""
import hashlib, json, os, re, shutil, struct, sys
from pathlib import Path

# --- glTF/GLB header reader (tris, skins, clips, external files) ---
def load(p):
    b=open(p,'rb').read()
    if p.lower().endswith('.glb'):
        n=struct.unpack_from('<I',b,12)[0]; return json.loads(b[20:20+n])
    return json.loads(b)
def info(p):
    j=load(p)
    tris=0
    acc=j.get('accessors',[])
    for m in j.get('meshes',[]):
        for pr in m['primitives']:
            if 'indices' in pr: tris+=acc[pr['indices']]['count']//3
            else: tris+=acc[pr['attributes']['POSITION']]['count']//3
    ext=[b.get('uri') for b in j.get('buffers',[]) if b.get('uri') and not b['uri'].startswith('data:')]
    ext+=[i.get('uri') for i in j.get('images',[]) if i.get('uri') and not i['uri'].startswith('data:')]
    return dict(size=os.path.getsize(p),tris=tris,skins=len(j.get('skins',[])),anims=[a.get('name') for a in j.get('animations',[])],ext=ext)

class gl:  # namespace kept from the scratch version
    info = staticmethod(info)


# Roots: the game is this script's project; the studio asset library and the canon repo data come from the environment
# (STUDIO_ASSETS_ROOT, CANON_DATA_ROOT) or default to their usual places beside the GameEngine folder. No machine paths are
# written into the JSON: pack sources are stored as "Assets/<path below the asset library root>".
GAME = Path(__file__).resolve().parents[2]
ASSETS = Path(os.environ.get('STUDIO_ASSETS_ROOT') or (GAME.parents[1] / 'Assets'))
CANON_REPO = Path(os.environ.get('CANON_DATA_ROOT') or (GAME.parents[1] / 'imersive-anima-game-devbuild-beta' / 'docs' / 'review' / 'full-game-design' / 'data'))
CANON = GAME / 'data' / 'canon'   # verbatim canon copies inside the game (read-only)
TP = ASSETS / 'THIRDPARTY'
RB = ASSETS / 'original' / 'reference_builds' / '2026-10-17' / 'multiview'
DEST = GAME / 'assets' / 'campaign' / 'standins'


def rel_source(p):
    """'Assets/...' relative to the studio asset library root (no drive or user path in the JSON)."""
    return 'Assets/' + Path(p).resolve().relative_to(ASSETS.resolve()).as_posix()

PACKS = {
 'quaternius_animated_character': dict(src=TP/'quaternius/ultimatedanimatedcharacter/glTF', lic=TP/'quaternius/ultimatedanimatedcharacter/License.txt',
     licence='CC0 1.0 (Quaternius, Ultimate Animated Character pack)'),
 'quaternius_animated_animals': dict(src=TP/'quaternius/ultimateanimatedanimals/glTF', lic=TP/'quaternius/ultimateanimatedanimals/License.txt',
     licence='CC0 1.0 (Quaternius, Ultimate Animated Animals pack)'),
 'quaternius_monsters': dict(src=TP/'quaternius/ultimatemonsters/Big/glTF', lic=TP/'quaternius/ultimatemonsters/License.txt',
     licence='CC0 1.0 (Quaternius, Ultimate Monsters pack, Big set)'),
 'quaternius_medieval_village': dict(src=TP/'quaternius/medievalvillagemegakit/glTF', lic=TP/'quaternius/medievalvillagemegakit/License_Standard.txt',
     licence='CC0 1.0 (Quaternius, Medieval Village MegaKit, free/standard edition)'),
 'kenney_fantasy_town': dict(src=TP/'kenney/fantasy-town-kit/Models/GLB format', lic=TP/'kenney/fantasy-town-kit/License.txt',
     licence='CC0 1.0 (Kenney, Fantasy Town Kit 2.0)'),
 'kenney_graveyard': dict(src=TP/'kenney/graveyard-kit/Models/GLB format', lic=TP/'kenney/graveyard-kit/License.txt',
     licence='CC0 1.0 (Kenney, Graveyard Kit 5.0)'),
 'kenney_nature': dict(src=TP/'kenney/nature-kit/Models/GLTF format', lic=TP/'kenney/nature-kit/License.txt',
     licence='CC0 1.0 (Kenney, Nature Kit 2.1)'),
 'kaykit_medieval_hexagon': dict(src=TP/'kaykit/medieval_hexagon_pack/Assets/gltf/buildings/green', lic=TP/'kaykit/medieval_hexagon_pack/LICENSE.txt',
     licence='CC0 1.0 (Kay Lousberg, KayKit Medieval Hexagon Pack 1.0)'),
 'boss_study': dict(src=None, lic=None,
     licence='Original studio work (Tyler); AI-assisted multi-view study (Hunyuan via ComfyUI) - Steam AI disclosure needed if shown to players'),
}
V43_LICENCE = 'Original v4.3 creature/NPC (studio-built on a Quaternius CC0 rig; fauna_v3 / nile manifests)'

def sha(p):
    h = hashlib.sha256()
    with open(p, 'rb') as f:
        for b in iter(lambda: f.read(1 << 20), b''): h.update(b)
    return h.hexdigest()

copied = set()
def copy_pack_file(pack, name, src_override=None):
    """Copy one model (and the .bin / textures it references) into standins/<pack>/. Returns (res_path, src_path)."""
    pk = PACKS[pack]
    src = Path(src_override) if src_override else pk['src'] / name
    dd = DEST / pack; dd.mkdir(parents=True, exist_ok=True)
    if pk['lic'] and (pack, 'LIC') not in copied:
        shutil.copy2(pk['lic'], dd / pk['lic'].name); copied.add((pack, 'LIC'))
    if (pack, name) not in copied:
        shutil.copy2(src, dd / src.name); copied.add((pack, name))
        for uri in gl.info(str(src))['ext']:
            s = src.parent / uri
            if not s.exists():  # KayKit keeps the atlas one folder up in Textures/
                s = TP / 'kaykit/medieval_hexagon_pack/Textures' / Path(uri).name
            t = dd / uri; t.parent.mkdir(parents=True, exist_ok=True)
            if not t.exists(): shutil.copy2(s, t)
    return 'res://assets/campaign/standins/%s/%s' % (pack, src.name), src

FULL = ['idle', 'walk', 'run', 'attack', 'hit', 'death']
rows, missing = [], []

def add(role, name, kind, canon_ref, pack, file, budget, clips=None, scale=1.0, tint=None, note='', policy='fail', src_override=None,
        aliases=(), groups=()):
    if pack == 'v43':
        runtime = 'res://' + file
        src_abs = GAME / file
        source, licence = runtime, V43_LICENCE
    else:
        runtime, src_abs = copy_pack_file(pack, file, src_override)
        source = rel_source(src_abs)
        licence = PACKS[pack]['licence']
    inf = gl.info(str(src_abs))
    r = dict(role=role, aliases=list(aliases), asset_groups=list(groups), name=name, kind=kind, canon_ref=canon_ref, runtime_path=runtime, source_path=source,
             source_sha256=sha(src_abs), licence=licence, pack=pack, standin=True, label_text='STAND-IN: ' + name,
             accepted=False, expected_clips=list(clips if clips is not None else []), tri_budget=budget,
             budget_policy=policy, skinned=inf['skins'] > 0, source_tris=inf['tris'], scale=scale)
    if tint: r['tint'] = tint
    if note: r['note'] = note
    rows.append(r)

# ---------- humanoid body table (people x frame) ----------
QC = 'quaternius_animated_character'
BODY = {
 ('Human', 'M'): (QC, 'Worker_Male.gltf', 1.0), ('Human', 'F'): (QC, 'Worker_Female.gltf', 1.0),
 ('Human', 'OM'): (QC, 'OldClassy_Male.gltf', 1.0), ('Human', 'OF'): (QC, 'OldClassy_Female.gltf', 1.0),
 ('Elf', 'M'): (QC, 'Elf.gltf', 1.05), ('Elf', 'F'): (QC, 'Elf.gltf', 1.0),
 ('Dwarf', 'M'): (QC, 'Viking_Male.gltf', 0.85), ('Dwarf', 'F'): (QC, 'Viking_Female.gltf', 0.85),
 ('Gnome', 'M'): (QC, 'Goblin_Male.gltf', 0.7), ('Gnome', 'F'): (QC, 'Goblin_Female.gltf', 0.7),
 ('Asgardian', 'M'): (QC, 'Knight_Golden_Male.gltf', 1.1), ('Asgardian', 'F'): (QC, 'Knight_Golden_Female.gltf', 1.1),
 ('Orc', 'M'): ('quaternius_monsters', 'Orc.gltf', 1.0), ('Orc', 'F'): ('quaternius_monsters', 'Orc.gltf', 0.95),
 ('Dragonite', 'M'): ('quaternius_monsters', 'Dino.gltf', 1.0), ('Dragonite', 'F'): ('quaternius_monsters', 'Dino.gltf', 0.95),
 ('Fish-folk', 'M'): ('v43', 'assets/nile/people/nile_fisher.glb', 1.0), ('Fish-folk', 'F'): ('v43', 'assets/nile/people/nile_fisher.glb', 0.95),
 ('Fish-folk', 'OM'): ('v43', 'assets/nile/people/nile_elder.glb', 1.0),
}
def body(people, frame):
    return BODY.get((people, frame)) or BODY[(people, frame[-1])]
def clips_for(pack, file):
    if pack == 'v43' and 'nile_' in file:
        return ['idle', 'walk'] + (['run'] if 'child' in file else [])
    return FULL

# Body frame per NPC: a stand-in guess from the name/role (canon gives no pronoun field). Not canon.
FRAME = {'NPC001': 'M', 'NPC002': 'M', 'NPC003': 'F', 'NPC004': 'OF', 'NPC005': 'OM', 'NPC006': 'M', 'NPC007': 'F', 'NPC009': 'M',
 'NPC010': 'M', 'NPC011': 'F', 'NPC012': 'OM', 'NPC013': 'F', 'NPC014': 'F', 'NPC015': 'M', 'NPC020': 'M', 'NPC029': 'M', 'NPC030': 'F',
 'NPC031': 'M', 'NPC101': 'F', 'NPC103': 'F', 'NPC105': 'F', 'NPC106': 'M', 'NPC107': 'F', 'NPC108': 'F', 'NPC151': 'M', 'NPC152': 'F',
 'NPC153': 'M', 'NPC154': 'F', 'NPC155': 'F', 'NPC156': 'M', 'NPC157': 'M', 'NPC203': 'OF', 'NPC204': 'M', 'NPC205': 'F', 'NPC206': 'F',
 'NPC207': 'M', 'NPC208': 'F', 'NPC209': 'F', 'NPC210': 'F', 'NPC212': 'F', 'NPC322': 'M', 'NPC323': 'F'}
SPECIAL = {'NPC323': (QC, 'Chef_Female.gltf', 1.0),   # Dena Marr, innkeeper
           'NPC012': (QC, 'Chef_Male.gltf', 1.0),     # Old Tobin, barkeep
           'NPC014': (QC, 'Cowboy_Female.gltf', 1.0), # Maren, investigator
           'NPC009': (QC, 'Suit_Male.gltf', 1.0),     # Reeve Calloway, civic official
           'NPC006': (QC, 'Casual_Male.gltf', 1.0),   # Iven Rook, salvage contractor (Casual_Bald has only Run_Carry)
           'NPC152': (QC, 'Ninja_Female.gltf', 1.0),  # Suri Vale, Ninja trainer
           'NPC151': (QC, 'Knight_Male.gltf', 1.0),   # Hale Bracer, Warrior trainer
           'NPC153': (QC, 'Wizard.gltf', 1.1)}        # Evin Fold, Anima Weaver trainer

npcs = json.load(open(CANON / 'npcs.json', encoding='utf-8'))
fam = json.load(open(CANON / 'opening_family_cast.json', encoding='utf-8'))
fam_actor = {r['actor'] for r in fam}
NPC_BUDGET, BEAST_BUDGET, MOUNT_BUDGET, PROP_BUDGET, BUILDING_BUDGET, HERO_BUDGET = 20000, 30000, 20000, 5000, 15000, 60000

# Family: 7 origins x 4 roles (opening_family_cast.json)
for r in fam:
    fr = {'ROLE_PARENT_A': 'M', 'ROLE_PARENT_B': 'F', 'ROLE_BROTHER': 'M', 'ROLE_SISTER': 'F'}[r['role']]
    pk, f, sc = body(r['people'], fr)
    if r['role'] in ('ROLE_BROTHER', 'ROLE_SISTER'): sc = round(sc * 0.94, 3)
    # Aliases: the canon family-cast id, the canon actor id (NPC251 / NPC_ORIGIN_*) and "<origin>:<family role>" so stage
    # scripts that name ROLE_PARENT_A etc. resolve once the player's origin is known (standin_actor.family_binding()).
    add('FAMILY_' + r['id'], r['name'], 'family', r['id'] + ' / ' + r['actor'], pk, f, NPC_BUDGET, clips_for(pk, f), sc,
        note='Body frame per family role is a stand-in guess; canon gives no pronoun or age.',
        aliases=[r['id'], r['actor'], r['origin'] + ':' + r['role']], groups=['OPEN_ASSET_FAMILY'])

# Named NPCs on the 1-40 route: every R01-R03 NPC plus every NPC the campaign stage scripts name (NPC015 Pellow, R04)
ID_RE = re.compile(r'"(NPC\d{3}|NPC_ORIGIN_[A-Z0-9_]+)"')
staged = set()
for fn in ('stage_scripts_main.json', 'stage_scripts_side.json'):
    p = GAME / 'data' / 'campaign' / fn
    if p.exists():
        staged |= set(ID_RE.findall(p.read_text(encoding='utf-8')))
route = [n for n in npcs if (n['region'] in ('R01', 'R02', 'R03') or n['id'] in staged) and n['id'] not in fam_actor]
for n in route:
    pk, f, sc = SPECIAL.get(n['id']) or body(n['people'], FRAME.get(n['id'], 'M'))
    add(n['id'], n['name'], 'npc', n['id'] + ' (' + n['people'] + ', ' + n['region'] + ')', pk, f, NPC_BUDGET, clips_for(pk, f), sc,
        tint=[0.8, 0.8, 0.85, 1.0] if n['id'] == 'NPC006' else None,
        note='Body frame chosen from name/role, not canon.' if n['id'] not in SPECIAL else 'Outfit chosen to suggest the role.',
        groups=['OPEN_ASSET_BARTLE'] if n['id'] == 'NPC001' else ())

# Townsfolk crowd and human enemies on the route
for rid, nm, f in [('TOWNSFOLK_M_A', 'Townsman', 'Casual_Male.gltf'), ('TOWNSFOLK_F_A', 'Townswoman', 'Casual_Female.gltf'),
                   ('TOWNSFOLK_M_B', 'Townsman', 'Casual2_Male.gltf'), ('TOWNSFOLK_F_B', 'Townswoman', 'Casual2_Female.gltf'),
                   ('TOWNSFOLK_ELDER_M', 'Town elder', 'OldClassy_Male.gltf'), ('TOWNSFOLK_ELDER_F', 'Town elder', 'OldClassy_Female.gltf'),
                   ('TOWNSFOLK_WORKER_M', 'Worker', 'Worker_Male.gltf'), ('TOWNSFOLK_WORKER_F', 'Worker', 'Worker_Female.gltf')]:
    add(rid, nm, 'townsfolk', 'settlements.json SET01-SET03 crowd', QC, f, NPC_BUDGET, FULL)
# Role ids match the provisional actors in data/campaign/dungeon_encounters.json (D4); the old ENEMY_* keys stay as aliases.
# B0-data (2026-10-20): the one id per canon-less enemy is HUM_* (data/campaign/humanoid_enemies.json); it is an alias here
# so the PROV_* role names the tests and dungeon files use stay unchanged.
add('PROV_CARGO_THIEF', 'Cargo thief', 'enemy', 'dungeons.json D01 minor_threats; dungeon_encounters PROV_CARGO_THIEF', QC, 'Ninja_Sand.gltf', NPC_BUDGET, FULL,
    aliases=['ENEMY_CARGO_THIEF', 'HUM_CARGO_THIEF'])
add('PROV_SMUGGLING_WATCH', 'Smuggling watch', 'enemy', 'dungeons.json D03 minor_threats; dungeon_encounters PROV_SMUGGLING_WATCH', QC, 'Pirate_Male.gltf', NPC_BUDGET, FULL,
    aliases=['ENEMY_SMUGGLER_WATCH', 'HUM_SMUGGLING_WATCH'])
add('PROV_HOSTILE_SCAVENGER', 'Hostile scavenger', 'enemy', 'dungeons.json D02 minor_threats (levels 24-31); dungeon_encounters PROV_HOSTILE_SCAVENGER (animal, species not named)',
    'quaternius_animated_animals', 'Fox.gltf', 30000, FULL, 1.0, [0.6, 0.55, 0.5, 1.0],
    note='Smaller, darker cousin of the CR004 Oruveth stand-in; canon names no species. Earth anatomy - stand-in only.',
    aliases=['HUM_HOSTILE_SCAVENGER'])
add('HUM_IVEN_ENFORCER', "Iven's enforcer", 'enemy', "MQ06_03 Iven's paid enforcers (ch08, ch32); humanoid_enemies HUM_IVEN_ENFORCER", QC, 'Knight_Male.gltf',
    NPC_BUDGET, FULL, 1.0, [0.62, 0.58, 0.55, 1.0], note='Hired guard look, darkened so it does not read as NPC151. Canon gives no look - stand-in only.')
add('ENEMY_SMUGGLER_LIEUTENANT', 'Cistern Lieutenant', 'enemy', 'special_encounter_actors.json ENEMY_SMUGGLER_LIEUTENANT (D03)', QC, 'Pirate_Female.gltf', NPC_BUDGET, FULL, 1.1)

# Creatures up to level 40 (creatures.json level <= 40)
QA, QM = 'quaternius_animated_animals', 'quaternius_monsters'
CRE = {
 'CR001': ('v43', 'assets/creatures_v3/monster_shardfang.glb', 0.6, [0.85, 0.7, 0.55, 1.0], 'Scout recommendation: shardfang (Quaternius CC0 Wolf rig) at ~0.6, tinted.'),
 'CR002': (QA, 'Wolf.gltf', 1.25, None, 'Pack hunter; Quaternius Wolf. Canon art rule: native anatomy, not an Earth animal - stand-in only.'),
 'CR022': ('v43', 'assets/creatures_v3/monster_shardfang.glb', 1.15, [0.7, 0.75, 1.0, 1.0], 'Pack dominant (W02 boss); shardfang full scale, blue tint.'),
 'CR003': (QM, 'Yeti.gltf', 1.6, [0.7, 0.6, 0.5, 1.0], 'Heavy excavator, D01 boss.'),
 'CR004': (QA, 'Fox.gltf', 1.4, [0.55, 0.5, 0.45, 1.0], 'Burrowing scavenger, D02 boss.'),
 'CR005': (QA, 'Bull.gltf', 1.8, [0.45, 0.45, 0.45, 1.0], 'Great smoke-driven woodland animal.'),
 'CR006': (QM, 'Monkroose.gltf', 1.2, [1.0, 0.65, 0.45, 1.0], 'Heat-adapted scavenger (R03).'),
 'CR021': ('v43', 'assets/creatures_v3/monster_bramblejaw.glb', 0.6, None, 'Massive woodland territorial animal (W01 boss).'),
 'CR025': (QM, 'Frog.gltf', 0.6, [0.6, 0.85, 1.0, 1.0], 'Domestic aquatic helper (R04, level 1).'),
 'CR007': (QM, 'Yeti.gltf', 2.0, [1.0, 0.5, 0.35, 1.0], 'Large territorial vent animal; D14 Countercurrent Vault boss (dungeon band 40-45 opens at level 40).'),
}
# Required creatures: catalog level <= 40, plus the boss of every dungeon whose band starts at or below level 40.
dungeons = json.load(open(CANON / 'dungeons.json', encoding='utf-8'))
dungeon_bosses = {d['boss_creature'] for d in dungeons if d['levels'][0] <= 40 and d.get('boss_creature')}
for c in json.load(open(CANON / 'creatures.json', encoding='utf-8')):
    if c['level'] > 40 and c['id'] not in dungeon_bosses: continue
    if c['id'] not in CRE:
        missing.append(dict(role=c['id'], name=c['name'], reason='no stand-in chosen')); continue
    pk, f, sc, tint, note = CRE[c['id']]
    add(c['id'], c['name'], 'creature', '%s (%s, level %d, %s)' % (c['id'], c['region'], c['level'], c['role']), pk, f, BEAST_BUDGET, FULL, sc, tint, note,
        groups=['OPEN_ASSET_SCAVENGER'] if c['id'] == 'CR001' else ())

# Opening animals, mounts and the clash pair
add('BARTLE_PACK_ANIMAL', "Bartle's pack animal", 'animal', 'opening_build_assets OPEN_ASSET_BARTLE (old/native pack animal; species not named in canon)', QA, 'Donkey.gltf', MOUNT_BUDGET, FULL, 1.0,
    note='Canon gives no species; MOUNT01 Tharuun is the nearest match (inference).', groups=['OPEN_ASSET_BARTLE'])
add('WAGON_OX', 'Draught ox', 'animal', 'wagon draught animal (no canon id)', QA, 'Bull.gltf', MOUNT_BUDGET, FULL, 1.0)
add('MOUNT08', 'Varushi', 'mount', 'mounts.json MOUNT08 (R01, licence level 20)', QA, 'Horse.gltf', MOUNT_BUDGET, FULL, 1.0)
add('MOUNT01', 'Tharuun', 'mount', 'mounts.json MOUNT01 (R01, licence level 20)', 'v43', 'assets/creatures/beast_crystalhorn.glb', MOUNT_BUDGET, ['idle', 'walk', 'run'], 0.6,
    note='Scout recommendation: native-looking grazer (CC0 Triceratops base). No attack/hit/death clips.')
add('OPEN_ASSET_DRAGON', 'Cyan bone dragon', 'boss', 'opening_build_assets OPEN_ASSET_DRAGON (clash, non-target)', 'boss_study', 'cyan_bone_dragon.glb', HERO_BUDGET, FULL, 1.0,
    note='COPY of production_refinement (Oct 18); canon names the unrigged wing_repair_study file (OQ 4). Non-target in the clash.', policy='warn',
    src_override=RB / 'cyan_bone_dragon/production_refinement/cyan_bone_dragon.glb')
add('OPEN_ASSET_DEMON', 'Horned hollow demon', 'boss', 'opening_build_assets OPEN_ASSET_DEMON (clash, non-target)', 'boss_study', 'horned_hollow.glb', HERO_BUDGET, FULL, 1.0,
    note='COPY of production_refinement (Oct 18); canon names the unrigged forward_horns_study file (OQ 4). Non-target in the clash.', policy='warn',
    src_override=RB / 'horned_hollow/production_refinement/horned_hollow.glb')
for sub, nm in [('cyan_bone_dragon', 'cyan_bone_dragon'), ('horned_hollow', 'horned_hollow')]:
    shutil.copy2(RB / sub / 'production_refinement/animation_manifest.json', DEST / 'boss_study' / (nm + '_animation_manifest.json'))
# Provenance beside the boss copies (they have no third-party licence file).
NL = chr(10)
_boss = [r for r in rows if r['pack'] == 'boss_study']
(DEST / 'boss_study' / 'PROVENANCE.txt').write_text(
    'boss_study - provenance (build-1-40 D5, written by tools/campaign/build_standin_bindings.py)' + NL + NL
    + 'Owner: Tyler (original studio work). Not third-party; no CC0 or other outside licence applies.' + NL
    + 'Made with AI assistance: Hunyuan multi-view image-to-3D through ComfyUI, then rigged and animated in the studio.' + NL
    + 'If these models (or anything derived from them) are shown to players, the Steam AI-content disclosure must cover them.' + NL
    + 'These are COPIES. The sources under the studio asset library were only read, never edited:' + NL
    + ''.join('  %s  <-  %s%s      sha256 %s%s' % (Path(r['runtime_path']).name, r['source_path'], NL, r['source_sha256'], NL) for r in _boss)
    + 'The *_animation_manifest.json files are copies of the manifests beside each source.' + NL
    + 'Status: labelled stand-ins, accepted:false. Canon opening_build_assets still names the unrigged study files (OPEN-QUESTIONS OQ 4).' + NL,
    encoding='utf-8')

# Props: wagon, carts, stalls, graves, camp
KT, KG, KN, QV, KK = 'kenney_fantasy_town', 'kenney_graveyard', 'kenney_nature', 'quaternius_medieval_village', 'kaykit_medieval_hexagon'
for rid, nm, ref, pk, f, sc in [
    ('PROP_WAGON', "Bartle's wagon", 'opening_build_assets OPEN_ASSET_BARTLE', QV, 'Prop_Wagon.gltf', 1.0),
    ('PROP_CART', 'Hand cart', 'road carts', KT, 'cart.glb', 2.0),
    ('PROP_CART_HIGH', 'Loaded cart', 'road carts', KT, 'cart-high.glb', 2.0),
    ('PROP_MARKET_STALL', 'Market stall', 'SET03 Public market', KT, 'stall.glb', 2.0),
    ('PROP_MARKET_STALL_GREEN', 'Market stall', 'SET03 Public market', KT, 'stall-green.glb', 2.0),
    ('PROP_MARKET_STALL_RED', 'Market stall', 'SET03 Public market', KT, 'stall-red.glb', 2.0),
    ('PROP_GRAVE', 'Family grave', 'opening_build_assets OPEN_ASSET_GRAVE', KG, 'grave.glb', 1.5),
    ('PROP_GRAVESTONE', 'Gravestone', 'opening_build_assets OPEN_ASSET_GRAVE', KG, 'gravestone-round.glb', 1.5),
    ('PROP_GRAVE_MARKER_WOOD', 'Wooden grave marker', 'opening_build_assets OPEN_ASSET_GRAVE', KG, 'cross-wood.glb', 1.5),
    ('PROP_CAMPFIRE', 'Campfire', 'opening_build_assets OPEN_ASSET_CAMP', KN, 'campfire_stones.glb', 2.0),
    ('PROP_CAMPFIRE_LOGS', 'Campfire', 'opening_build_assets OPEN_ASSET_CAMP', KN, 'campfire_logs.glb', 2.0),
    ('PROP_TENT', 'Tent', 'opening_build_assets OPEN_ASSET_CAMP', KN, 'tent_detailedOpen.glb', 2.5),
    ('PROP_TENT_CLOSED', 'Tent', 'opening_build_assets OPEN_ASSET_CAMP', KN, 'tent_detailedClosed.glb', 2.5),
    ('PROP_TENT_SMALL', 'Small tent', 'opening_build_assets OPEN_ASSET_CAMP', KN, 'tent_smallOpen.glb', 2.5)]:
    grp = {'PROP_WAGON': 'OPEN_ASSET_BARTLE'}.get(rid) or ('OPEN_ASSET_TOWN' if rid.startswith(('PROP_CART', 'PROP_MARKET')) else
          'OPEN_ASSET_GRAVE' if rid.startswith('PROP_GRAVE') else 'OPEN_ASSET_CAMP')
    add(rid, nm, 'prop', ref, pk, f, PROP_BUDGET, [], sc, groups=[grp], aliases=['OPEN_WAGON'] if rid == 'PROP_WAGON' else ())   # stage scripts escort OPEN_WAGON

# Buildings: Old Crown Ford (SET01), Lantern Depot (SET02), Confluence (SET03, the level-40 city)
for rid, nm, ref, f in [
    ('BLD_OCF_INN', "Dena Marr's road-side inn", 'SET01 Old Crown Ford', 'building_tavern_green.gltf'),
    ('BLD_OCF_CIVIC_ROOM', "Elda's civic room", 'SET01 Old Crown Ford', 'building_church_green.gltf'),
    ('BLD_OCF_WORKSHOP', 'Ketta and Orla workshops', 'SET01 Old Crown Ford', 'building_blacksmith_green.gltf'),
    ('BLD_OCF_HOME', 'Ford home', 'SET01 Old Crown Ford', 'building_home_A_green.gltf'),
    ('BLD_OCF_HOME_B', 'Ford home', 'SET01 Old Crown Ford', 'building_home_B_green.gltf'),
    ('BLD_OCF_RIVER_STORE', 'River store', 'SET01 Old Crown Ford', 'building_market_green.gltf'),
    ('BLD_OCF_WELL', 'Village well', 'SET01 Old Crown Ford', 'building_well_green.gltf'),
    ('BLD_DEPOT_WAYSTATION', 'Lantern Depot waystation', 'SET02 Lantern Depot', 'building_barracks_green.gltf'),
    ('BLD_DEPOT_SUPPLY_YARD', 'Lantern Depot supply yard', 'SET02 Lantern Depot', 'building_lumbermill_green.gltf'),
    ('BLD_CONF_GUILD', 'Adventurers Guild', 'SET03 Confluence', 'building_castle_green.gltf'),
    ('BLD_CONF_CIVIC_HALL', 'Confluence civic hall', 'SET03 Confluence', 'building_church_green.gltf'),
    ('BLD_CONF_INN', "Old Tobin's inn", 'SET03 Confluence', 'building_tavern_green.gltf'),
    ('BLD_CONF_MARKET', 'Public market hall', 'SET03 Confluence', 'building_market_green.gltf'),
    ('BLD_CONF_SHOP', 'Equipment shop', 'SET03 Confluence', 'building_blacksmith_green.gltf'),
    ('BLD_CONF_TRAINER_GALLERY', 'Class trainer gallery', 'SET03 Confluence', 'building_archeryrange_green.gltf'),
    ('BLD_CONF_STABLE', 'Arrival stable', 'SET03 Confluence', 'building_windmill_green.gltf'),
    ('BLD_CONF_HOME', 'Confluence home', 'SET03 Confluence', 'building_home_B_green.gltf'),
    ('BLD_CONF_TOWER', 'Watch tower', 'SET03 Confluence', 'building_tower_A_green.gltf')]:
    add(rid, nm, 'building', ref, KK, f, BUILDING_BUDGET, [], 4.0, note='KayKit hex-tile building; scale is a first guess.',
        groups=['OPEN_ASSET_TOWN'] if rid.startswith('BLD_OCF_') else ())

missing += [
 dict(role='OPEN_ASSET_HOME', name='Family homestead', reason='Built procedurally by the pilot (pilot.gd _homestead); not a model file. Pilot-port task owns it.'),
 dict(role='OPEN_ASSET_FOREST', name='Woodland forest', reason='Pilot forest assets; pilot-port task owns it.'),
 dict(role='OPEN_ASSET_SOUND', name='Opening sound', reason='Audio, out of scope for model stand-ins (no Sonniss).'),
]

# required_roles comes from CANON, not from the rows (tests/campaign/test_standins.gd derives the same set independently from
# res://data/canon + res://data/campaign and checks each id is a role, an alias, an asset group or listed missing).
# Out of range on purpose: ENEMY_FAILED_ASSEMBLY (D11, levels 80-84) and MOUNT02-MOUNT07 (regions R04-R10).
req = set()
req |= {c['id'] for c in json.load(open(CANON / 'creatures.json', encoding='utf-8')) if c['level'] <= 40}
req |= {n['id'] for n in npcs if n['region'] in ('R01', 'R02', 'R03')} | staged
req |= {r['id'] for r in fam} | {r['actor'] for r in fam}
req |= {m['id'] for m in json.load(open(CANON / 'mounts.json', encoding='utf-8')) if m['region'] == 'R01'}
for d in dungeons:
    if d['levels'][0] <= 40:
        req |= {x for x in (d.get('boss_creature'), d.get('boss_actor')) if x}
enc = json.load(open(GAME / 'data' / 'campaign' / 'dungeon_encounters.json', encoding='utf-8'))
req |= set(enc.get('provisional_actors', {}).keys())
oba = CANON_REPO / 'opening_build_assets.json'
OPEN_ASSETS = [a['id'] for a in json.load(open(oba, encoding='utf-8'))] if oba.exists() else []
req |= set(OPEN_ASSETS)
covered = {r['role'] for r in rows} | {a for r in rows for a in r['aliases']} | {g for r in rows for g in r['asset_groups']} | {m['role'] for m in missing}
gaps = sorted(req - covered)
for g in gaps:
    missing.append(dict(role=g, name=g, reason='required by canon; no stand-in chosen'))
required = sorted(req)
doc = dict(
 about='Campaign-wide stand-in bindings for levels 1-40 (build-1-40 task D5). Every row is a labelled STAND-IN, accepted:false; '
       'none passes an exact-reference visual review (canon ch44 line 133). Body/outfit choices for NPCs are guesses, not canon. '
       'source_path: "Assets/..." is relative to the studio asset library root (generator env STUDIO_ASSETS_ROOT); "res://..." is inside this project. '
       'required_roles is derived from canon (creatures <= level 40, R01-R03 NPCs and stage-script NPCs, family cast, R01 mounts, bosses of dungeons '
       'starting at or below level 40, dungeon_encounters provisional actors, opening_build_assets ids). A required id is covered by a row role, '
       'a row alias (canon actor id) or a row asset_group (OPEN_ASSET_* groups of several rows). '
       'Fields: role, aliases, asset_groups, name, kind, canon_ref, runtime_path, source_path, source_sha256 (sha256 of the source = the copied runtime file), licence, pack, '
       'standin, label_text, accepted, expected_clips (canonical lowercase names resolved by scripts/campaign/standin_actor.gd), tri_budget, '
       'budget_policy (fail|warn), skinned, source_tris, scale, tint (optional), note.',
 version=2, provisional=True, generated='2026-10-20', required_roles=required, rows=rows, missing=missing)
out = GAME / 'data' / 'campaign' / 'asset_bindings.json'
out.parent.mkdir(parents=True, exist_ok=True)
out.write_text(json.dumps(doc, indent=1, ensure_ascii=False), encoding='utf-8')
big = [p for p in DEST.rglob('*') if p.is_file() and p.stat().st_size > 50 * 1024 * 1024]
print('rows', len(rows), 'missing', len(missing), 'required', len(required), 'gaps', gaps, 'copied files', sum(1 for p in DEST.rglob('*') if p.is_file()),
      'MB', round(sum(p.stat().st_size for p in DEST.rglob('*') if p.is_file()) / 1e6, 1), 'over50MB', big)
