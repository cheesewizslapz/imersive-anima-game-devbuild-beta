"""Mind-loop v1 (Claude, Oct 2026): energy body, felt hunger, IBL chooser on the port.

All numbers here are SYNTHETIC fixtures so the mechanism can be checked;
none is a human calibration. Sourced values live in the scene/ledger only
after the owner approves them.
"""
import pickle

import pytest

from embodied_actions import EmbodiedSession, Material
from energy_body import EnergyBody, EnergyProfile, FoodEnergy, EnergyModelUnavailable
from hunger_sense import HungerSense, HungerSenseProfile, HungerSenseBusy
from individual_control import (AttendHunger, CancelHunger, CollectHere, CollectionBinding, EatCarried,
                                IndividualControl, IntakeBinding, MindView, Wait, DecisionPending)
from mind_ibl import IBLMind, MindProfile, Option
from oral_intake import IntakeProfile, SwallowedMatter
from test_cued_memory import FixtureChooser
from test_ground_motion import Nature
from embodied_actions import CollectionRate


def energy_profile(**over):
    base = dict(resting_kcal_per_day=1440., activity_met={'idle': 1., 'asleep': 1., 'collect': 3., 'wait': 1.,
                                                            'ingest-carried': 1.5},
                absorption_half_time_seconds=1800., source_ref='synthetic-energy', applicability='fixture only')
    base.update(over)
    return EnergyProfile(**base)


def foods():
    return FoodEnergy({'fixture': 1000.}, 'synthetic-food-energy')


def hunger_profile(noise=0.):
    return HungerSenseProfile(baseline_units=0., units_per_kcal_deficit=0.01, units_per_kcal_in_gut=0.02,
                              reference_store_kcal=2000., noise_units_sqrt_seconds=noise,
                              source_ref='synthetic-hunger', applicability='fixture only')


def mind_profile(**over):
    base = dict(decay=0.5, noise_scale=0.25, mismatch_penalty=-0.1, default_value=1.0, attention_seconds=5.,
                source_ref='synthetic-mind', applicability='fixture only')
    base.update(over)
    return MindProfile(**base)


OPTIONS = (Option('collect-1h', 'collect', 3600.), Option('eat-10min', 'eat', 600.), Option('wait-1h', 'wait', 3600.))


def scene(stock=100., people=(1, 2), store=1500., seed=7, hunger_noise=0.):
    session = EmbodiedSession(Nature())
    material = Material('fixture', 'unit', 1., 'synthetic-mass')
    for person in people:
        session.register(person, (2, 3), carrying_capacity_kg=100., body_source_ref='synthetic-body')
    session.nature.world.forage[2, 3] = stock
    session.bind_source('patch', 'forage', (2, 3), material)
    for person in people:
        session.attach_energy_body(person, EnergyBody(person, profile=energy_profile(), foods=foods(),
                                                      initial_store_kcal=store, now_seconds=session.now_seconds))
        session.attach_hunger_sense(person, HungerSense(person, profile=hunger_profile(hunger_noise),
                                                        run_seed=seed, now_seconds=session.now_seconds))
        session.attach_intake_body(person, SwallowedMatter(person))
        session.people[person].materials['fixture'] = material
    control = IndividualControl(session)
    return session, control, material


def bindings(material):
    return dict(collection_binding=CollectionBinding('patch', CollectionRate(1. / 3600., 'synthetic-rate')),
                intake_binding=IntakeBinding('fixture', IntakeProfile(0.5 / 600., 'synthetic-intake', 'fixture')))


# ---------------- energy body ----------------
def test_energy_is_conserved_and_only_leaves_by_activity():
    body = EnergyBody(1, profile=energy_profile(), foods=foods(), initial_store_kcal=1000., now_seconds=0.)
    body.advance_to(3600., activity_key='collect')          # 1440/24*3 = 180 kcal
    assert float(body.store_kcal) == pytest.approx(820.)
    body.accept_swallowed(Material('fixture', 'unit', 1., 's'), 0.5)   # 500 kcal into the gut
    assert float(body.gut_kcal) == 500. and float(body.store_kcal) == pytest.approx(820.)
    body.advance_to(3600. + 1800., activity_key='idle')     # one half-time: 250 absorbed, 30 spent
    assert float(body.gut_kcal) == pytest.approx(250.)
    assert float(body.store_kcal) == pytest.approx(820. + 250. - 30.)
    assert body.balance_residual(1000.) == 0


def test_empty_store_cannot_spend_and_records_starved_time():
    body = EnergyBody(1, profile=energy_profile(), foods=foods(), initial_store_kcal=30., now_seconds=0.)
    body.advance_to(3600., activity_key='idle')             # needs 60, has 30
    assert float(body.store_kcal) == 0. and float(body.starved_seconds) == pytest.approx(1800.)
    assert body.balance_residual(30.) == 0


def test_unknown_activity_or_food_is_refused_not_defaulted():
    body = EnergyBody(1, profile=energy_profile(), foods=foods(), initial_store_kcal=10., now_seconds=0.)
    with pytest.raises(EnergyModelUnavailable):
        body.advance_to(1., activity_key='swim')
    with pytest.raises(EnergyModelUnavailable):
        body.accept_swallowed(Material('rock', 'unit', 1., 's'), 1.)


# ---------------- hunger sense through the port ----------------
def test_attended_hunger_reaches_the_mind_as_a_private_observation_and_no_one_else():
    session, control, material = scene()
    first = FixtureChooser([AttendHunger(5., 'feel'), None])
    second = FixtureChooser([Wait(10000., 'remote')])
    control.connect(1, first, **bindings(material))
    control.connect(2, second)
    control.choose_all()
    assert control.advance_to(1000.) == 5.
    control.choose_all()
    msgs = [m for m in first.views[-1].messages if m.kind == 'observation']
    assert msgs and msgs[0].content['sensation'] == 'hunger'
    # store 1500 vs reference 2000 -> deficit 500 * 0.01 = 5.0 (energy spent in 5 s is negligible)
    assert msgs[0].content['reading'] == pytest.approx(5.0, abs=1e-3)
    assert msgs[0].reference.startswith('hunger:1:')
    assert all(m.kind != 'observation' for v in second.views for m in v.messages)


def test_eating_actually_lowers_felt_hunger_through_the_gut_and_nothing_is_created():
    session, control, material = scene()
    session.people[1].inventory['fixture'] = 1.0
    first = FixtureChooser([EatCarried(600., 'eat'), AttendHunger(5., 'feel'), None])
    control.connect(1, first, **bindings(material))
    control.connect(2, FixtureChooser([Wait(10000., 'remote')]))
    control.choose_all()
    control.advance_to(600.)
    control.choose_all()
    control.advance_to(605.)
    control.choose_all()
    reading = [m for m in first.views[-1].messages if m.kind == 'observation'][0].content['reading']
    body = session.energy_bodies[1]
    assert float(body.swallowed_total_kcal) == pytest.approx(500.)
    assert reading < 5.0                      # fullness lowered felt hunger
    assert body.balance_residual(1500.) == 0
    assert float(session.people[1].inventory['fixture']) == pytest.approx(0.5)


def test_hunger_window_is_busy_until_finished_and_cancel_leaves_no_percept():
    session, control, material = scene()
    first = FixtureChooser([AttendHunger(5., 'a'), CancelHunger('c'), None])
    control.connect(1, first, **bindings(material))
    control.connect(2, FixtureChooser([Wait(10000., 'remote')]))
    control.choose_all()
    control.request_decision(1, source_ref='interrupt')
    control.choose_all()
    assert not [m for m in first.views[-1].messages if m.kind == 'observation']
    assert session.hunger_senses[1].history[-1].completed is False
    with pytest.raises(HungerSenseBusy):
        session.hunger_senses[1].cancel(source_ref='again')


def test_hidden_stock_does_not_change_felt_hunger_or_energy():
    readings = []
    for stock in (10., 10000.):
        session, control, material = scene(stock=stock)
        first = FixtureChooser([AttendHunger(5., 'feel'), None])
        control.connect(1, first, **bindings(material))
        control.connect(2, FixtureChooser([Wait(10000., 'remote')]))
        control.choose_all(); control.advance_to(5.); control.choose_all()
        readings.append(([m.content for m in first.views[-1].messages], session.energy_bodies[1].audit_state()))
    assert readings[0] == readings[1]


# ---------------- the mind ----------------
def run_mind(days=3, seed=7, store=1500., stock=100., hunger_noise=0., profile=None):
    session, control, material = scene(stock=stock, people=(1,), store=store, seed=seed, hunger_noise=hunger_noise)
    mind = IBLMind(1, profile=profile or mind_profile(), options=OPTIONS, run_seed=seed)
    control.connect(1, mind, **bindings(material))
    end = session.now_seconds + days * 86400.
    steps = 0
    while session.now_seconds < end:
        control.choose_all()
        control.advance_to(end)
        steps += 1
        if steps > 100000:
            raise AssertionError('runaway loop')
    control.choose_all()
    return session, control, mind


def test_mind_runs_days_without_a_script_and_learns_from_felt_outcomes():
    session, control, mind = run_mind(days=3)
    chosen = [d[2] for d in control.decisions]
    kinds = {type(i).__name__ for i in chosen}
    assert 'AttendHunger' in kinds and kinds & {'CollectHere', 'EatCarried', 'Wait'}
    assert len(mind.instances) >= 10
    # it actually learned about eating: at least one eat episode has a stored outcome
    assert any(i.option == 'eat-10min' for i in mind.instances)
    assert session.energy_bodies[1].balance_residual(1500.) == 0


def test_no_rule_says_eat_when_hungry_the_mind_must_learn_it():
    """A mind that has never eaten rates eating only by its curiosity seed."""
    mind = IBLMind(1, profile=mind_profile(default_value=0.0), options=OPTIONS, run_seed=1)
    view = MindView(1, (), None, False)
    assert type(mind.choose(view)) is AttendHunger          # first it feels
    from individual_control import MindMessage
    from personal_experience import _encode
    obs = MindMessage('hunger:1:1', 'observation', _encode(dict(sensation='hunger', reading=50., request_ref='r')))
    intent = mind.choose(MindView(1, (obs,), None, False))
    assert mind.log[-1]['values'] == {'collect-1h': 0.0, 'eat-10min': 0.0, 'wait-1h': 0.0}
    assert intent is not None


def test_after_relief_eating_is_valued_more_than_waiting():
    mind = IBLMind(1, profile=mind_profile(noise_scale=0.01), options=OPTIONS, run_seed=1)
    from mind_ibl import Instance
    mind.opportunity = 10
    mind.instances += [Instance(50., 'eat-10min', 20., 5), Instance(50., 'wait-1h', -3., 6),
                       Instance(50., 'collect-1h', -2., 7)]
    mind.felt_hunger = 50.
    from individual_control import MindMessage
    from personal_experience import _encode
    obs = MindMessage('hunger:1:9', 'observation', _encode(dict(sensation='hunger', reading=50., request_ref='r')))
    intent = mind.choose(MindView(1, (obs,), None, False))
    assert type(intent) is EatCarried
    v = mind.log[-1]['values']
    assert v['eat-10min'] > v['wait-1h'] and v['eat-10min'] > v['collect-1h']


def test_same_seed_same_history_and_checkpoint_continuation_matches():
    a = run_mind(days=0.5, seed=3, hunger_noise=0.5)
    b = run_mind(days=0.5, seed=3, hunger_noise=0.5)
    assert [d[2] for d in a[1].decisions] == [d[2] for d in b[1].decisions]
    assert a[2].instances == b[2].instances
    c = run_mind(days=0.5, seed=4, hunger_noise=0.5)
    assert [d[2] for d in a[1].decisions] != [d[2] for d in c[1].decisions]
    # checkpoint halfway: restored branch continues identically
    session, control, material = scene(people=(1,), seed=3, hunger_noise=0.5)
    mind = IBLMind(1, profile=mind_profile(), options=OPTIONS, run_seed=3)
    control.connect(1, mind, **bindings(material))
    for _ in range(12):
        control.choose_all(); control.advance_to(session.now_seconds + 86400.)
    restored = pickle.loads(pickle.dumps(control))
    for branch in (control, restored):
        for _ in range(12):
            branch.choose_all(); branch.advance_to(branch.session.now_seconds + 86400.)
    assert control.decisions == restored.decisions
    assert mind.instances == restored.controllers[1].instances
    assert session.energy_bodies[1].audit_state() == restored.session.energy_bodies[1].audit_state()


def test_observer_queries_do_not_change_the_history():
    a = run_mind(days=0.5, seed=5)
    session, control, material = scene(people=(1,), seed=5)
    mind = IBLMind(1, profile=mind_profile(), options=OPTIONS, run_seed=5)
    control.connect(1, mind, **bindings(material))
    end = session.now_seconds + 43200.
    while session.now_seconds < end:
        control.choose_all()
        session.energy_bodies[1].snapshot(); session.energy_bodies[1].audit_state(); mind.audit_state()
        control.advance_to(end)
    control.choose_all()
    assert [d[2] for d in control.decisions] == [d[2] for d in a[1].decisions]


def test_two_minds_share_nothing():
    session, control, material = scene(people=(1, 2), seed=9)
    m1 = IBLMind(1, profile=mind_profile(), options=OPTIONS, run_seed=9)
    m2 = IBLMind(2, profile=mind_profile(), options=OPTIONS, run_seed=9)
    control.connect(1, m1, **bindings(material)); control.connect(2, m2, **bindings(material))
    end = session.now_seconds + 14400.
    while session.now_seconds < end:
        control.choose_all(); control.advance_to(end)
    assert m1.rng is not m2.rng and m1.instances is not m2.instances
    with pytest.raises(ValueError):
        m1.choose(MindView(2, (), None, False))
    shared = IBLMind(3, profile=mind_profile(), options=OPTIONS, run_seed=9)
    session3, control3, material3 = scene(people=(1, 2), seed=9)
    x = IBLMind(1, profile=mind_profile(), options=OPTIONS, run_seed=9)
    y = IBLMind(2, profile=mind_profile(), options=OPTIONS, run_seed=9)
    y.rng = x.rng
    control3.connect(1, x, **bindings(material3))
    with pytest.raises(ValueError, match='share'):
        control3.connect(2, y, **bindings(material3))


# ---------------- privacy walker at checkpoints (performance switch) ----------------
def run_mind_mode(mode, days=0.5, seed=11):
    session, control, material = scene(people=(1,), seed=seed)
    session.private_state_mode = mode
    mind = IBLMind(1, profile=mind_profile(), options=OPTIONS, run_seed=seed)
    control.connect(1, mind, **bindings(material))
    end = session.now_seconds + days * 86400.
    while session.now_seconds < end:
        control.choose_all(); control.advance_to(end)
    control.choose_all()
    session.audit_private_state()
    return session, control, mind


def test_checkpoint_mode_changes_no_result_and_audit_still_runs():
    a = run_mind_mode('every-step')
    b = run_mind_mode('checkpoints')
    assert [d[2] for d in a[1].decisions] == [d[2] for d in b[1].decisions]
    assert a[2].instances == b[2].instances
    assert a[0].energy_bodies[1].audit_state() == b[0].energy_bodies[1].audit_state()


def test_checkpoint_mode_audit_catches_a_leak_the_cheap_check_misses():
    session, control, material = scene(people=(1, 2), seed=2)
    session.private_state_mode = 'checkpoints'
    control.connect(1, FixtureChooser([Wait(10., 'a')]), **bindings(material))
    control.connect(2, FixtureChooser([Wait(10., 'b')]), **bindings(material))
    # alias private state behind the engine's back
    session.energy_bodies[2].history = session.energy_bodies[1].history
    control.choose_all()                         # cheap check: passes
    from private_state import SharedPersonalState
    with pytest.raises(SharedPersonalState):
        session.audit_private_state()           # full walk: caught


# ---------------- sourced profiles (owner-approved Oct 19) ----------------
def test_sourced_profiles_match_their_sources_and_run():
    import sourced_profiles as sp
    assert sp.henry_bmr_kcal_per_day('male', 70.) == pytest.approx(16.0 * 70 + 545)      # Henry 2005 Table 12
    assert sp.henry_bmr_kcal_per_day('female', 43.4) == pytest.approx(13.1 * 43.4 + 558)
    assert sp.initial_store_kcal('male') == pytest.approx(50.9 * 0.135 * 7700.)         # Pontzer 2012 x Hall 2008
    assert sp.food_energy().kcal_per_kg['wild-blueberries'] == 610.                      # USDA 167640: 61 kcal/100 g
    assert sp.ACTIVITY_MET['collect'] == 2.8 and sp.ACTIVITY_MET['ingest-carried'] == 1.5
    prof = sp.mind_profile(); assert prof.decay == 0.5 and prof.noise_scale == 0.25
    # every ledger row is tagged with one of the allowed tags
    assert all(r[3] in ('SOURCED', 'ESTIMATE', 'ARITHMETIC', 'ASSUMPTION') for r in sp.LEDGER_ROWS)
    body = EnergyBody(1, profile=sp.energy_profile('male'), foods=sp.food_energy(),
                      initial_store_kcal=sp.initial_store_kcal('male'), now_seconds=0.)
    body.advance_to(86400., activity_key='idle')
    assert float(body.spent_total_kcal) == pytest.approx(sp.henry_bmr_kcal_per_day('male', 50.9))


# ---------------- foresight over the person's own felt sequence ----------------
def test_foresight_lets_an_action_be_valued_by_what_followed_it():
    from mind_ibl import Instance
    near = IBLMind(1, profile=mind_profile(noise_scale=0.01), options=OPTIONS, run_seed=1)
    far = IBLMind(1, profile=mind_profile(noise_scale=0.01, foresight_steps=3, foresight_discount=0.7),
                  options=OPTIONS, run_seed=1)
    for mind in (near, far):
        mind.opportunity = 10
        mind.feelings = [50., 62., 20., 18.]          # collect: 50->62 (worse), then ate: 62->20, then 18
        mind.instances = [Instance(50., 'collect-1h', -12., 5, 0), Instance(50., 'wait-1h', -1., 6, -1)]
    assert near._valued(near.instances[0]) == -12.
    assert far._valued(far.instances[0]) == pytest.approx(-12. + 0.7 * 42. + 0.49 * 2.)
    assert near._blended('collect-1h', 50.)[0] < near._blended('wait-1h', 50.)[0]
    assert far._blended('collect-1h', 50.)[0] > far._blended('wait-1h', 50.)[0]


def test_foresight_off_is_exactly_v1():
    a = run_mind(days=0.5, seed=21)
    session, control, material = scene(people=(1,), seed=21)
    mind = IBLMind(1, profile=mind_profile(foresight_steps=3, foresight_discount=0.), options=OPTIONS, run_seed=21)
    control.connect(1, mind, **bindings(material))
    end = session.now_seconds + 43200.
    while session.now_seconds < end:
        control.choose_all(); control.advance_to(end)
    control.choose_all()
    assert [d[2] for d in control.decisions] == [d[2] for d in a[1].decisions]
