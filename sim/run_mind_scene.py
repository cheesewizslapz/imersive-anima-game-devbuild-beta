"""Run the mind-loop v1 scene and write a plain chronicle. Claude, Oct 2026.

    python run_mind_scene.py --people 2 --days 3 --seed 7

Writes out/mind-scene-<seed>-<days>d/chronicle.txt and trace.json. Nothing in
here steers anyone: the world is a patch of forage, the people have bodies,
feelings and memories, and what they do is theirs. Bodies and minds come from
sourced_profiles.py (owner-approved Oct 19); tags in constants_ledger.csv.
"""
import argparse, json, os, sys, time
sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(os.path.dirname(os.path.abspath(__file__)), 'tests'))

from embodied_actions import CollectionRate, EmbodiedSession, Material
from energy_body import EnergyBody, EnergyProfile, FoodEnergy
from hunger_sense import HungerSense, HungerSenseProfile
from individual_control import CollectionBinding, IndividualControl, IntakeBinding
from mind_ibl import IBLMind, MindProfile, Option
from oral_intake import IntakeProfile, SwallowedMatter
from test_ground_motion import Nature
import sourced_profiles as sp

ASSUMED = 'ASSUMPTION (no source): see packet section 63'


def build(people, seed, stock, foresight=3, discount=0.7):
    session = EmbodiedSession(Nature())
    session.private_state_mode = 'checkpoints'
    material = Material('wild-blueberries', 'kg', 1., 'USDA SR 167640 identity; 1 kg per unit')
    for p in people:
        session.register(p, (2, 3), carrying_capacity_kg=20., body_source_ref='carrying 20 kg: ' + ASSUMED)
    session.nature.world.forage[2, 3] = stock
    session.bind_source('patch', 'forage', (2, 3), material)
    control = IndividualControl(session)
    for p in people:
        sex = 'male' if p % 2 else 'female'            # alternate; no other difference is modelled
        store = sp.initial_store_kcal(sex)
        session.attach_energy_body(p, EnergyBody(p, profile=sp.energy_profile(sex), foods=sp.food_energy(),
                                                 initial_store_kcal=store, now_seconds=session.now_seconds))
        session.attach_hunger_sense(p, HungerSense(p, profile=sp.hunger_profile(sex), run_seed=seed,
                                                   now_seconds=session.now_seconds))
        session.attach_intake_body(p, SwallowedMatter(p))
        session.people[p].materials['wild-blueberries'] = material
        mind = IBLMind(p, profile=sp.mind_profile(curiosity=10., foresight_steps=foresight, foresight_discount=discount),
                       options=(Option('collect-1h', 'collect', 3600.), Option('collect-3h', 'collect', 10800.),
                                Option('eat-10min', 'eat', 600.), Option('eat-30min', 'eat', 1800.),
                                Option('wait-1h', 'wait', 3600.), Option('wait-4h', 'wait', 14400.)),
                       run_seed=seed + p)
        control.connect(p, mind,
                        collection_binding=CollectionBinding('patch', CollectionRate(1.0 / 3600., 'berry picking 1 kg/h: ' + ASSUMED)),
                        intake_binding=IntakeBinding('wild-blueberries', IntakeProfile(0.3 / 600., 'eating 0.3 kg per 10 min', ASSUMED)))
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
    a = ap.parse_args()
    people = tuple(range(1, a.people + 1))
    session, control = build(people, a.seed, a.stock, a.foresight, a.discount)
    out = os.path.join(os.path.dirname(os.path.abspath(__file__)), 'out', f'mind-scene-s{a.seed}-{a.people}p-{a.days:g}d-f{a.foresight}')
    os.makedirs(out, exist_ok=True)
    end = session.now_seconds + a.days * 86400.
    t0 = time.time(); audits = 0; samples = []
    next_audit = session.now_seconds + 86400.
    while session.now_seconds < end:
        control.choose_all()
        control.advance_to(end)
        if session.now_seconds >= next_audit:
            session.audit_private_state(); audits += 1; next_audit += 86400.
        samples.append({'t_h': round(session.now_seconds / 3600., 3),
                        **{f'p{p}': dict(store=round(float(session.energy_bodies[p].store_kcal), 1),
                                         gut=round(float(session.energy_bodies[p].gut_kcal), 1),
                                         felt=control.controllers[p].felt_hunger,
                                         load=round(session.people[p].load_kg, 3)) for p in people}})
    control.choose_all()
    session.audit_private_state(); audits += 1
    wall = time.time() - t0
    lines = [f'# Mind-loop v1 scene: {a.people} person(s), {a.days:g} days, seed {a.seed}, stock {a.stock} kg',
             f'# foresight {a.foresight} steps, discount {a.discount}; {len(control.decisions)} decisions, {wall:.1f} s wall, {audits} privacy audits, mode={session.private_state_mode}',
             '# Bodies/minds from sourced_profiles.py (tags in constants_ledger.csv). Nobody was steered.', '']
    for t, p, intent in control.decisions:
        kind = type(intent).__name__
        if kind == 'AttendHunger':
            continue
        d, h = divmod(t / 3600., 24.)
        m = control.controllers[p]
        lines.append(f'day {int(d)+1:>2} {h:5.2f}h  person {p}  felt-hunger {m.felt_hunger:6.2f}  -> {intent.choice_ref.split(":")[-1]}')
    for p in people:
        m = control.controllers[p]; b = session.energy_bodies[p]
        lines += ['', f'person {p}: {len(m.instances)} remembered episodes; energy audit {b.audit_state()}',
                  f'  patch left: {session.nature.world.forage[2,3]:.2f} kg; carried {session.people[p].load_kg:.2f} kg',
                  f'  energy residual (must be 0): {b.balance_residual(session.initial_stores[p])}']
        learned = {}
        for i in m.instances:
            learned.setdefault(i.option, []).append(i.outcome)
        for k, v in sorted(learned.items()):
            lines.append(f'  learned {k:11s}: {len(v):3d} tries, mean next-feeling relief {sum(v)/len(v):+.2f}, mean valued (with foresight) {sum(m._valued(i) for i in m.instances if i.option==k)/len(v):+.2f}')
    open(os.path.join(out, 'chronicle.txt'), 'w').write('\n'.join(lines) + '\n')
    json.dump(dict(args=vars(a), samples=samples, wall_seconds=wall,
                   logs={p: control.controllers[p].log for p in people}),
              open(os.path.join(out, 'trace.json'), 'w'))
    print('\n'.join(lines[:4] + lines[-12:]))
    print('written', out)


if __name__ == '__main__':
    main()
