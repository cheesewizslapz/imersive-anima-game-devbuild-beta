"""Run the mind-loop v1 scene and write a plain chronicle. Claude, Oct 2026.

    python run_mind_scene.py --people 2 --days 3 --seed 7

Writes out/mind-scene-<seed>-<days>d/chronicle.txt and trace.json. Nothing in
here steers anyone: the world is a patch of forage, the people have bodies,
feelings and memories, and what they do is theirs. Bodies and minds come from
sourced_profiles.py (owner-approved Oct 19); tags in constants_ledger.csv.
"""
import argparse
import itertools, json, os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'tests'))

from embodied_actions import CollectionRate, EmbodiedSession, Material
from plant_matter import InitialPlantPart, PlantMatter, PlantPartIdentity
from energy_body import EnergyBody, EnergyProfile, FoodEnergy
from hunger_sense import HungerSense, HungerSenseProfile
from individual_control import CollectionBinding, IndividualControl, IntakeBinding
from mind_ibl import IBLMind, MindProfile, Option
from oral_intake import IntakeProfile, SwallowedMatter
from sleep_physiology import SleepHomeostat
from test_ground_motion import Nature
from ground_motion import MotorProfile
from sight_sense import SightProfile, SightSense
from types import SimpleNamespace
import numpy as np


class OpenGround:
    """A dry, open map: N x N cells of CELL metres (scene fixture; no terrain sourced).
    `hills` > 0 adds smooth bumps of that height (m) drawn from `seed` (scene fixture, not a surveyed landscape)."""
    def __init__(self, n=9, cell=20., hills=0., seed=0, ponds=0):
        self.N, self.CELL, self.HALF = n, cell, n * cell / 2.
        self.forage = np.zeros((n, n))
        water = np.zeros((n, n))
        if ponds > 1:
            from sim_rng import Stream
            draw = Stream(seed, 'scene:ponds')
            placed = 1                       # the first pond sits by home (placed by the scene builder)
            while placed < ponds:
                r, c = draw.randint(1, n - 2), draw.randint(1, n - 2)
                if water[r, c] == 0 and (r, c) not in ((n // 2, n // 2), (n // 2, n // 2 + 1)):
                    water[r, c] = 1.; placed += 1
        height = np.zeros((n, n))
        if hills:
            from sim_rng import Stream
            draw = Stream(seed, 'scene:hills')
            rows, cols = np.mgrid[0:n, 0:n]
            for _ in range(max(2, n // 4)):
                r0, c0, w = draw.uniform(0, n - 1), draw.uniform(0, n - 1), draw.uniform(n / 8., n / 4.)
                height += hills * np.exp(-((rows - r0) ** 2 + (cols - c0) ** 2) / (2 * w * w))
        self.land = SimpleNamespace(surface_height=height, ice_thickness=np.zeros((n, n)),
                                    hydro=SimpleNamespace(water_frac=water))

    def pos_of(self, r, c):
        return (c + .5) * self.CELL - self.HALF, (r + .5) * self.CELL - self.HALF

    def cell_of(self, x, z):
        return int((z + self.HALF) // self.CELL), int((x + self.HALF) // self.CELL)


class OpenNature:
    mode = Nature.mode

    def __init__(self, n=9, cell=20., hills=0., seed=0, ponds=0):
        self.world, self.day, self.people, self.bands, self.travellers = OpenGround(n, cell, hills, seed, ponds), 0, {}, [], []
        self.N = self.world.N

    def step(self):
        self.day += 1
import sourced_profiles as sp

ASSUMED = 'ASSUMPTION (no source): see packet section 63'


def build(people, seed, stock, foresight=3, discount=0.7, walking=True, sight_m=None, map_cells=9, patches=2, hills=0.,
          food_kinds=1, ponds=0):
    """`map_cells` x `map_cells` cells of 20 m; `patches` berry patches (2 = the fixed west/east pair,
    more = extra patches at cells drawn from the scene seed, never from a person's own stream)."""
    nature = OpenNature(map_cells, hills=hills, seed=seed, ponds=ponds) if walking else Nature()
    # Exact plant-mass stock (Codex, section 33): wild blueberries as a named part in kg.
    identity = PlantPartIdentity('Vaccinium (wild blueberries, raw; USDA SR 167640)', 'fruit', 'raw',
                                 'USDA SR Legacy 167640', 'identity of the retained record; not a field survey')
    material = Material('wild-blueberries', 'kg', 1., 'USDA SR 167640 identity; 1 kg per unit', None, identity)
    # other foods (energy per kg in sourced_profiles.FOOD_KCAL_PER_KG, USDA); collection and eating rates are
    # the same ASSUMPTION for every kind (digging a root is not slower here: not sourced)
    foods = [material,
             Material('bush-cranberries', 'kg', 1., 'USDA SR 169804 identity; 1 kg per unit', None,
                      PlantPartIdentity('Viburnum (bush cranberries, raw; USDA SR 169804)', 'fruit', 'raw',
                                        'USDA SR Legacy 169804', 'identity of the retained record; not a field survey')),
             Material('prairie-turnip', 'kg', 1., 'USDA SR 169818 identity; 1 kg per unit', None,
                      PlantPartIdentity('Psoralea esculenta (prairie turnip, raw; USDA SR 169818)', 'root', 'raw',
                                        'USDA SR Legacy 169818', 'identity of the retained record; not a field survey'))]
    if walking:
        n = map_cells
        west, east = (2 * n // 9, 1 * n // 9), (6 * n // 9, 7 * n // 9)
        home = (n // 2, n // 2)
        if ponds:
            # camps sit by water (Marlowe 2010, The Hadza: camps are placed near a water source); the
            # first pond is drawn next to home rather than home being drawn next to a pond
            share_cell = (home[0], home[1] + 1)
            nature.world.land.hydro.water_frac[share_cell] = 1.
        share = [0.6, 0.4] + [1.] * max(0, patches - 2)
        total_share = sum(share[:patches])
        cells = [west, east]
        if patches > 2:
            from sim_rng import Stream
            draw = Stream(seed, 'scene:patches')
            taken = {west, east, home} | ({tuple(int(v) for v in rc) for rc in np.argwhere(nature.world.land.hydro.water_frac > 0)} if walking else set())
            while len(cells) < patches:
                cell = (draw.randint(0, n - 1), draw.randint(0, n - 1))
                if cell not in taken:
                    taken.add(cell); cells.append(cell)
        names = ['berries-west', 'berries-east'] + [f'patch-{i}' for i in range(3, patches + 1)]
        kinds = [foods[i % max(1, min(food_kinds, len(foods)))] for i in range(patches)]
        parts = tuple(InitialPlantPart(name, cell, kinds[i], str(stock * share[i] / total_share),
                                       'scene initial stock: ' + ASSUMED, 'finite patch fixture; no growth, loss or spoilage modelled')
                      for i, (name, cell) in enumerate(zip(names[:patches], cells[:patches])))
    else:
        parts = (InitialPlantPart('berries', (2, 3), material, str(stock), 'scene initial stock: ' + ASSUMED,
                                  'finite patch fixture; no growth, loss or spoilage modelled'),)
        home = (2, 3)
    nature.world.plant_matter = PlantMatter(parts, world=nature.world, source_ref='scene initial stock: ' + ASSUMED,
                                            applicability='finite patch fixture')
    session = EmbodiedSession(nature)
    session.private_state_mode = 'checkpoints'
    for p in people:
        session.register(p, home, carrying_capacity_kg=20., body_source_ref='carrying 20 kg: ' + ASSUMED)
    for part in parts:
        session.bind_plant_source(part.key, part.key)
    patch_key = parts[0].key if not walking else '*'
    control = IndividualControl(session)
    for p in people:
        sex = 'male' if p % 2 else 'female'            # alternate; no other difference is modelled
        store = sp.initial_store_kcal(sex)
        session.attach_energy_body(p, EnergyBody(p, profile=sp.energy_profile(sex), foods=sp.food_energy(),
                                                 initial_store_kcal=store, now_seconds=session.now_seconds,
                                                 lean_reserve_kcal=sp.lean_reserve_kcal(sex)))
        hunger = sp.hunger_profile(sex)
        if walking:
            import dataclasses
            hunger = dataclasses.replace(hunger, craving_units=1.)      # the want for company is felt in the same window
        if walking and ponds:
            hunger = dataclasses.replace(hunger, thirst_base_mm=sp.THIRST_BASE_MM,
                                         thirst_mm_per_percent_body_water=sp.THIRST_MM_PER_PERCENT_BODY_WATER,
                                         thirst_relief_mm_per_kg=sp.THIRST_RELIEF_MM_PER_KG)
        session.attach_hunger_sense(p, HungerSense(p, profile=hunger, run_seed=seed, now_seconds=session.now_seconds))
        session.attach_intake_body(p, SwallowedMatter(p))
        if walking:
            session.attach_motor(p, profile=MotorProfile(sp.WALK_SPEED_M_S, sp.TURN_RADIANS_S, 1.0, 20.,
                                                         'walk 1.0 m/s (Compendium 17152 band), turn/grade ' + ASSUMED,
                                                         'flat open ground'),
                                 heading_radians=0.)
            session.attach_sight_sense(p, SightSense(p, profile=SightProfile(sight_m or sp.SIGHT_RANGE_M, sp.SIGHT_FEW_BELOW_KG,
                                                                             'sight: ' + ASSUMED, 'open flat ground, daylight'),
                                                     now_seconds=session.now_seconds))
            from terrain_sight import EyeGeometry
            session.attach_eye(p, EyeGeometry(sp.EYE_HEIGHT_M, 'eye height: ' + sp.EYE_HEIGHT_NOTE),
                               target_heights_m={'person': sp.TARGET_HEIGHT_PERSON_M, '*': sp.TARGET_HEIGHT_PLANT_M})
            from social_craving import SocialCravingState
            social = sp.social_profile()
            session.attach_social_craving(p, SocialCravingState(p, social, social.base_mm, session.now_seconds))
        session.attach_sleep_process(p, SleepHomeostat(kinetics=sp.SLEEP_KINETICS(), initial_s=sp.INITIAL_S_JUST_WOKEN,
                                                       sleeping=False, now_seconds=session.now_seconds))
        session.set_sleep_thresholds(p, sp.sleep_thresholds())
        for food in foods[:max(1, food_kinds)]:
            session.people[p].materials[food.key] = food
        profile = sp.mind_profile(curiosity=10., foresight_steps=foresight, foresight_discount=discount,
                                  look_seconds=5. if walking else 0.)
        if walking and sight_m:
            import dataclasses
            profile = dataclasses.replace(profile, sight_m=float(sight_m))   # what this person believes it can see
        if walking and ponds:
            from water_body import WaterBody
            session.attach_water_body(p, WaterBody(p, profile=sp.water_profile(sex), foods=sp.food_water(),
                                                   now_seconds=session.now_seconds,
                                                   recent_half_time_seconds=sp.THIRST_RELIEF_HALF_TIME_S))
        mind = IBLMind(p, profile=profile,
                       options=(Option('collect-1h', 'collect', 3600.), Option('collect-3h', 'collect', 10800.),
                                Option('eat-10min', 'eat', 600.), Option('eat-30min', 'eat', 1800.),
                                Option('wait-1h', 'wait', 3600.), Option('wait-4h', 'wait', 14400.),
                                Option('sleep', 'sleep', 0.))
                               + ((Option('tell', 'tell', sp.TELL_SECONDS), Option('wander', 'wander', sp.WANDER_M),
                                  Option('give', 'give', sp.GIVE_SECONDS), Option('approach', 'approach', 0.)) if walking else ())
                               + ((Option('drink', 'drink', sp.DRINK_SECONDS),) if walking and ponds else ()),
                       run_seed=seed + p)
        control.connect(p, mind,
                        collection_binding=CollectionBinding(patch_key, CollectionRate(1.0 / 3600., 'berry picking 1 kg/h: ' + ASSUMED)),
                        intake_binding=IntakeBinding('*' if walking else 'wild-blueberries',
                                                     IntakeProfile(0.3 / 600., 'eating 0.3 kg per 10 min', ASSUMED)))
        session.initial_stores = getattr(session, 'initial_stores', {}); session.initial_stores[p] = store
    return session, control


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument('--people', type=int, default=1)
    ap.add_argument('--days', type=float, default=2.)
    ap.add_argument('--seed', type=int, default=7)
    ap.add_argument('--stock', type=float, default=200.)
    ap.add_argument('--foresight', type=int, default=3, help='felt steps an action is judged over (1 = next feeling only)')
    ap.add_argument('--discount', type=float, default=0.7)
    ap.add_argument('--no-walk', action='store_true', help='single patch at the feet, no sight or legs (the earlier scene)')
    ap.add_argument('--sight', type=float, default=None, help='sight range in metres (default from sourced_profiles)')
    ap.add_argument('--map', type=int, default=9, help='map side in 20 m cells (default 9 = 180 m)')
    ap.add_argument('--patches', type=int, default=2, help='berry patches (2 = fixed pair; more are drawn from the scene seed)')
    ap.add_argument('--foods', type=int, default=1, help='kinds of food across the patches: 1 blueberries, 2 + bush cranberries, 3 + prairie turnip (USDA energies)')
    ap.add_argument('--ponds', type=int, default=0, help='wet cells (surface water) drawn from the scene seed; with ponds people have water bodies and thirst')
    ap.add_argument('--hills', type=float, default=0., help='height of smooth hills in metres (0 = flat); drawn from the scene seed')
    ap.add_argument('--budget', type=float, default=None, help='wall-clock seconds to run before saving a checkpoint and stopping')
    ap.add_argument('--resume', action='store_true', help='continue the same scene from its checkpoint.pkl')
    a = ap.parse_args()
    people = tuple(range(1, a.people + 1))
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out',
                       f'mind-scene-s{a.seed}-{a.people}p-{a.days:g}d-f{a.foresight}' + ('' if a.no_walk else '-walk') + (f'-sight{a.sight:g}' if a.sight else '') + (f'-map{a.map}' if a.map != 9 else '') + (f'-{a.patches}patches' if a.patches != 2 else '') + (f'-hills{a.hills:g}' if a.hills else '') + (f'-{a.foods}foods' if a.foods > 1 else '') + (f'-{a.ponds}ponds' if a.ponds else ''))
    os.makedirs(out, exist_ok=True)
    checkpoint = os.path.join(out, 'checkpoint.pkl')
    t0 = time.time()
    if a.resume:
        import pickle
        with open(checkpoint, 'rb') as f:
            saved = pickle.load(f)
        session, control, samples, felt_at, audits, next_audit, end, wall_before = saved
        print(f'resumed at day {(session.now_seconds / 86400.):.2f} after {wall_before:.0f} s of earlier wall time')
    else:
        session, control = build(people, a.seed, a.stock, a.foresight, a.discount, walking=not a.no_walk, sight_m=a.sight,
                                 map_cells=a.map, patches=a.patches, hills=a.hills, food_kinds=a.foods, ponds=a.ponds)
        end = session.now_seconds + a.days * 86400.
        audits = 0; samples = []; wall_before = 0.
        next_audit = session.now_seconds + 86400.
        felt_at = []            # felt reading at the moment of each decision (the final value would be a lie)

    def choose_all():
        n = len(control.decisions)
        control.choose_all()
        felt_at.extend(control.controllers[p].felt_hunger for _, p, _ in control.decisions[n:])
    while session.now_seconds < end:
        if all(session.is_dead(p) for p in people):
            break
        if a.budget is not None and time.time() - t0 > a.budget:
            import pickle
            with open(checkpoint + '.tmp', 'wb') as f:      # atomic: a cut-off write never replaces a good checkpoint
                pickle.dump((session, control, samples, felt_at, audits, next_audit, end, wall_before + time.time() - t0), f)
            os.replace(checkpoint + '.tmp', checkpoint)
            print(f'budget spent at day {(session.now_seconds / 86400.):.2f}; checkpoint saved, rerun with --resume')
            return
        choose_all()
        # A refused intent leaves that person undecided at the same instant; let
        # them choose again (bounded) before time moves. Nothing is assigned.
        for _ in range(8):
            # a refusal recorded at this instant is among the last few records (the log is append-only)
            if not any(r.kind == 'own-action-refused' and r.reference not in control.delivered[p]
                       for p in people
                       for r in itertools.islice(reversed(session.people[p].actions.experiences._records.values()), 8)):
                break
            choose_all()
        control.advance_to(end)
        if session.now_seconds >= next_audit:
            session.audit_private_state(); audits += 1; next_audit += 86400.
        samples.append({'t_h': round(session.now_seconds / 3600., 3),
                        'stock': [round(float(src.quantity) * src.material.mass_kg_per_unit, 2) for src in session.sources.values()],
                        **{f'p{p}': dict(store=round(float(session.energy_bodies[p].store_kcal), 1),
                                         gut=round(float(session.energy_bodies[p].gut_kcal), 1),
                                         felt=control.controllers[p].felt_hunger,
                                         sit=[round(v, 1) for v in control.controllers[p].situation] if isinstance(control.controllers[p].situation, tuple) else None,
                                         asleep=session.is_asleep(p), s=round(session.sleep_processes[p].s, 3),
                                         cell=list(session.people[p].cell),
                                         xz=[round(session.motor_states[p].x_m, 2), round(session.motor_states[p].z_m, 2)] if p in session.motor_states else None,
                                         act=(session.people[p].actions.clock.action.key if session.people[p].actions.clock.action else None),
                                         dead=session.is_dead(p),
                                         water=round(float(session.water_bodies[p].deficit_kg), 3) if p in session.water_bodies else None,
                                         load=round(session.people[p].load_kg, 3)) for p in people}})
    choose_all()
    session.audit_private_state(); audits += 1
    wall = wall_before + time.time() - t0
    if os.path.exists(checkpoint):
        os.remove(checkpoint)
    lines = [f'# Mind-loop v1 scene: {a.people} person(s), {a.days:g} days, seed {a.seed}, stock {a.stock} kg',
             f'# foresight {a.foresight} steps, discount {a.discount}; {len(control.decisions)} decisions, {wall:.1f} s wall, {audits} privacy audits, mode={session.private_state_mode}',
             '# Bodies/minds from sourced_profiles.py (tags in constants_ledger.csv). Nobody was steered.', '']
    assert len(felt_at) == len(control.decisions)
    for (t, p, intent), felt in zip(control.decisions, felt_at):
        kind = type(intent).__name__
        if kind == 'AttendHunger':
            continue
        if kind == 'GoToSleep':
            sleeps = control.sleep_log = getattr(control, 'sleep_log', 0) + 1
        d, h = divmod(t / 3600., 24.)
        shown = '  (none)' if felt is None else f'{felt:8.2f}'
        lines.append(f'day {int(d)+1:>2} {h:5.2f}h  person {p}  felt {shown}  -> {intent.choice_ref.split(":")[-1]}')
    for p in people:
        m = control.controllers[p]; b = session.energy_bodies[p]
        slept_h = sum(1 for x in samples if x[f'p{p}']['asleep']) and None
        events = session.sleep_processes[p].state_events
        nights = sum(1 for _, asleep, _ in events if asleep)
        wb = session.water_bodies.get(p)
        if b.dead:
            fate = f'DIED (starved) day {b.dead_at_seconds/86400.+1:.1f}'
        elif wb is not None and wb.dead:
            fate = f'DIED (thirst) day {wb.dead_at_seconds/86400.+1:.1f}'
        else:
            fate = 'alive'
        heard = [k for k, pl in m.places.items() if pl.get('source') == 'heard']
        lines += ['', f'person {p}: {fate}; {len(m.instances)} remembered episodes; chose sleep {nights} times; '
                      f'heard {m.heard} sayings; places first known by hearsay: {heard}; received {m.received} handfuls; energy audit {b.audit_state()}',
                  '  patches left: ' + ', '.join(f'{k} {float(s.quantity):.1f} kg' for k, s in session.sources.items())
                  + f'; carried {session.people[p].load_kg:.2f} kg; at cell {session.people[p].cell}',
                  f'  energy residual (must be 0): {b.balance_residual(session.initial_stores[p])}']
        learned = {}
        for i in m.instances:
            learned.setdefault(i.option, []).append(i.outcome)
        for k, v in sorted(learned.items()):
            lines.append(f'  learned {k:11s}: {len(v):3d} tries, mean next-feeling relief {sum(v)/len(v):+.2f}, mean valued (with foresight) {sum(m._valued(i) for i in m.instances if i.option==k)/len(v):+.2f}')
    open(os.path.join(out, 'chronicle.txt'), 'w').write('\n'.join(lines) + '\n')
    world = session.nature.world
    scene = dict(cell_m=getattr(world, 'CELL', None), n=getattr(world, 'N', None),
                 heights=(world.land.surface_height.tolist() if hasattr(world, 'land') and hasattr(world.land, 'surface_height') and hasattr(world.land.surface_height, 'tolist') else None),
                 patches=[dict(key=k, xz=list(world.pos_of(*src.cell)), kind=src.material.key) for k, src in session.sources.items()],
                 water=[list(world.pos_of(int(r), int(c))) for r, c in np.argwhere(world.land.hydro.water_frac > 0)] if hasattr(world, 'land') else [],
                 people=list(people))
    decisions = [dict(t_h=round(t / 3600., 4), p=p, kind=type(i).__name__, ref=i.choice_ref.split(':', 3)[-1] if i.choice_ref.count(':') >= 3 else i.choice_ref)
                 for t, p, i in control.decisions if type(i).__name__ not in ('AttendHunger', 'LookAround')]
    outcomes = [dict(o) for o in session.outcomes if o.get('action') == 'give']
    json.dump(dict(args=vars(a), scene=scene, samples=samples, decisions=decisions, gifts=outcomes, wall_seconds=wall,
                   logs={p: control.controllers[p].log for p in people}),
              open(os.path.join(out, 'trace.json'), 'w'))
    print('\n'.join(lines[:4] + lines[-12:]))
    print('written', out)


if __name__ == '__main__':
    main()
