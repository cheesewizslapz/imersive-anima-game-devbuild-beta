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
from individual_control import (AttendHunger, CancelHunger, CollectHere, CollectionBinding, EatCarried, GoToSleep,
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
def run_mind(days=3, seed=7, store=1500., stock=100., hunger_noise=0., profile=None, mode='checkpoints'):
    session, control, material = scene(stock=stock, people=(1,), store=store, seed=seed, hunger_noise=hunger_noise)
    session.private_state_mode = mode   # the every-step/checkpoints equivalence has its own test below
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


# ---------------- fullness discomfort ----------------
def test_fullness_discomfort_rises_only_above_a_comfortable_load_and_v1_profiles_feel_none():
    from energy_body import EnergySnapshot
    full = HungerSenseProfile(baseline_units=70., units_per_kcal_deficit=0., units_per_kcal_in_gut=0.05,
                              reference_store_kcal=1000., noise_units_sqrt_seconds=0.,
                              source_ref='s', applicability='a', comfortable_gut_kcal=900., units_per_kcal_over_full=0.1)
    assert full.discomfort(EnergySnapshot(1000., 800., 0.)) == 0.
    assert full.discomfort(EnergySnapshot(1000., 1400., 0.)) == pytest.approx(50.)
    assert hunger_profile().discomfort(EnergySnapshot(1000., 1e6, 0.)) == 0.   # v1 profile: no fullness sense
    # through the port: the same attention window reports both, and an over-full person feels worse overall
    session, control, material = scene(people=(1,))
    session.hunger_senses[1].profile = full
    session.energy_bodies[1].gut_kcal = session.energy_bodies[1].gut_kcal + 1400
    first = FixtureChooser([AttendHunger(5., 'feel'), None])
    control.connect(1, first, **bindings(material))
    control.choose_all(); control.advance_to(5.); control.choose_all()
    obs = [m for m in first.views[-1].messages if m.kind == 'observation'][0].content
    assert obs['reading'] == pytest.approx(70. - 0.05 * 1400., abs=0.5) and obs['discomfort'] == pytest.approx(50., abs=0.5)
    mind = IBLMind(1, profile=mind_profile(), options=OPTIONS, run_seed=1)
    mind.choose(MindView(1, (), None, False))
    from individual_control import MindMessage
    from personal_experience import _encode
    mind.choose(MindView(1, (MindMessage('hunger:1:1', 'observation', _encode(obs)),), None, False))
    assert mind.felt_hunger == pytest.approx(obs['reading'] + obs['discomfort'])


def test_collecting_with_exactly_full_hands_gathers_nothing():
    """With the exact plant stock, a full load is exactly full, so a chosen collect
    simply gathers nothing (a real failed attempt). Sub-resolution space remains
    the engine's refusal, per tests/test_carried_mass_precision.py."""
    from fractions import Fraction
    session, control, material = scene(people=(1,))
    session.people[1].inventory['fixture'] = Fraction(100)
    first = FixtureChooser([CollectHere(3600., 'try'), None])
    control.connect(1, first, **bindings(material))
    control.choose_all()
    assert control.advance_to(3600.) == 3600.
    assert session.people[1].inventory['fixture'] == Fraction(100)
    assert session.nature.world.forage[2, 3] == 100.
    control.choose_all()
    assert any(m.kind == 'own-action-finished' for m in first.views[-1].messages)

def test_a_vas_hunger_profile_floors_at_zero_so_stuffed_is_not_rewarded():
    import sourced_profiles as sp
    from energy_body import EnergySnapshot
    prof = sp.hunger_profile('female')
    assert prof.drive(EnergySnapshot(prof.reference_store_kcal, 0., 0.)) == 70.
    assert prof.drive(EnergySnapshot(prof.reference_store_kcal, 5000., 0., 3000.)) == 0.
    assert prof.discomfort(EnergySnapshot(prof.reference_store_kcal, 5000., 0.)) == pytest.approx(410.)


def test_hands_nearly_full_gives_a_bodily_refusal_the_mind_learns_from_instead_of_a_crash():
    from fractions import Fraction
    session, control, material = scene(people=(1,))
    session.people[1].inventory['fixture'] = Fraction(100) - Fraction(1, 10**300)
    mind = IBLMind(1, profile=mind_profile(noise_scale=0.01), options=OPTIONS, run_seed=4)
    from mind_ibl import Instance
    mind.instances = [Instance(50., 'collect-1h', 30., 1, -1)]   # it believes gathering is great
    control.connect(1, mind, **bindings(material))
    control.choose_all(); control.advance_to(5.)          # attends to hunger
    intents = control.choose_all()                         # wants to collect -> refused at the same instant -> chooses again
    refused = [r for r in session.people[1].actions.experiences.records if r.kind == 'own-action-refused']
    assert len(refused) == 1 and refused[0].content['reason'] == 'hands-full'
    assert intents[1] is not None and type(intents[1]) is not CollectHere
    assert not any(i.option == 'collect-1h' and i.outcome == 0. for i in mind.instances)   # a can't is not an outcome
    assert any(l.get('refused') == 'collect-1h' for l in mind.log)
    assert session.people[1].inventory['fixture'] == Fraction(100) - Fraction(1, 10**300)


# ---------------- tiredness and chosen sleep ----------------
def sleepy_scene(seed=5):
    from sleep_physiology import SleepHomeostat, adult_laboratory_reference
    session, control, material = scene(people=(1,), seed=seed)
    session.attach_sleep_process(1, SleepHomeostat(kinetics=adult_laboratory_reference(), initial_s=0.6,
                                                   sleeping=False, now_seconds=session.now_seconds))
    from sleep_physiology import SleepThresholds
    # flat thresholds (amplitude 0) so the first test can check the exact decay law
    session.set_sleep_thresholds(1, SleepThresholds(0.5, 0.093, 0., 86400., 4 * 3600., 7 * 3600., 'test', 'flat'))
    session.hunger_senses[1].profile = HungerSenseProfile(
        baseline_units=0., units_per_kcal_deficit=0., units_per_kcal_in_gut=0., reference_store_kcal=1000.,
        noise_units_sqrt_seconds=0., source_ref='s', applicability='a', tiredness_units_per_s=100.)
    return session, control, material


def test_lying_down_sleeps_until_the_body_wakes_at_its_lower_threshold_and_energy_counts_sleep():
    import math
    session, control, material = sleepy_scene()
    first = FixtureChooser([AttendHunger(5., 'feel'), GoToSleep('lie-down'), AttendHunger(5., 'feel-2'), None])
    control.connect(1, first, **bindings(material))
    control.choose_all(); control.advance_to(5.); control.choose_all()
    obs = [m for m in first.views[-1].messages if m.kind == 'observation'][0].content
    assert obs['tiredness'] == pytest.approx(60., abs=0.1)
    control.choose_all()                                   # GoToSleep
    assert session.is_asleep(1)
    s_at_onset = session.sleep_processes[1].s              # rose a little during the 5 s awake window
    expected_wake = 5. + 4.2 * 3600 * math.log(s_at_onset / 0.093)
    t = control.advance_to(10 * 86400.)
    assert t == pytest.approx(expected_wake, rel=1e-9)
    assert not session.is_asleep(1)
    assert session.energy_bodies[1].history[-1][1] == 'asleep'
    control.choose_all(); control.advance_to(t + 5.); control.choose_all()
    obs = [m for m in first.views[-1].messages if m.kind == 'observation'][-1].content
    assert obs['tiredness'] == pytest.approx(9.3, abs=0.2)


def test_a_mind_with_a_sleep_option_sleeps_on_its_own_and_wakes_by_physiology():
    session, control, material = sleepy_scene(seed=8)
    opts = OPTIONS + (Option('sleep', 'sleep', 0.),)
    mind = IBLMind(1, profile=mind_profile(foresight_steps=3, foresight_discount=0.7), options=opts, run_seed=8)
    control.connect(1, mind, **bindings(material))
    end = session.now_seconds + 3 * 86400.
    while session.now_seconds < end:
        control.choose_all()
        for _ in range(8):
            if not any(r.kind == 'own-action-refused' and r.reference not in control.delivered[1]
                       for r in session.people[1].actions.experiences.records):
                break
            control.choose_all()
        control.advance_to(end)
    events = session.sleep_processes[1].state_events
    assert any(asleep for _, asleep, _ in events) and any(not asleep for _, asleep, _ in events)
    assert all(ref.startswith('mind:') for _, asleep, ref in events if asleep)     # every sleep was chosen
    assert all(not ref.startswith('mind:') for _, asleep, ref in events if not asleep)  # every waking was the body
    assert any(i.option == 'sleep' for i in mind.instances)


def test_just_woken_body_refuses_to_fall_asleep_again_until_pressure_builds():
    session, control, material = sleepy_scene(seed=3)
    session.sleep_processes[1].s = 0.3                     # awake a while, but below the upper threshold 0.5
    first = FixtureChooser([AttendHunger(5., 'feel'), GoToSleep('again'), AttendHunger(5., 'feel-2'), None])
    control.connect(1, first, **bindings(material))
    control.choose_all(); control.advance_to(5.)
    intents = control.choose_all()                         # the fixture asks to lie down -> refused -> next fixture intent
    assert not session.is_asleep(1) and type(intents[1]) is AttendHunger
    refused = [r for r in session.people[1].actions.experiences.records if r.kind == 'own-action-refused']
    assert refused and refused[0].content['reason'] == 'not-sleepy'
    session.sleep_processes[1].s = 0.55                    # pressure above the upper threshold
    assert session.can_fall_asleep(1)


def test_view_cursor_matches_a_full_rescan_and_energy_fractions_stay_small():
    session, control, mind = run_mind(days=0.5, seed=13)
    entry = session.people[1]
    full = [r.reference for r in entry.actions.experiences.records
            if r.reference not in control.delivered[1] and r.received_at <= session.now_seconds
            and (r.kind in ("observation", "report", "recollection", "cognitive-completion", "own-action-refused")
                 or (r.kind == "performed-action" and r.content["completed"]))]
    assert [m.reference for m in control.view(1).messages] == full
    body = session.energy_bodies[1]
    assert body.balance_residual(1500.) == 0
    assert max(body.store_kcal.denominator, body.gut_kcal.denominator, body.recent_kcal.denominator) <= 10 ** 9


def test_starvation_draws_the_lean_reserve_then_kills_and_a_dead_person_decides_nothing():
    session, control, material = scene(people=(1, 2), store=100.)
    body = session.energy_bodies[1]
    body.lean_reserve_kcal = body.initial_lean_reserve_kcal = __import__('fractions').Fraction(50)
    first = FixtureChooser([Wait(10 * 86400., 'long-wait')])
    second = FixtureChooser([Wait(10 * 86400., 'other')])
    control.connect(1, first, **bindings(material)); control.connect(2, second)
    control.choose_all()
    t = control.advance_to(10 * 86400.)            # death is an event on the shared clock
    assert body.dead and body.lean_reserve_kcal == 0 and body.store_kcal == 0
    assert t == pytest.approx(2.5 * 3600., rel=1e-9)            # 150 kcal at 60 kcal/h idle
    assert body.dead_at_seconds == pytest.approx(2.5 * 3600., rel=1e-9)
    assert body.balance_residual(100.) == 0
    assert session.is_dead(1) and not session.is_dead(2)
    control.choose_all()
    assert len(first.views) == 1                    # never asked again
    assert session.people[1].actions.clock.action is None


def test_a_body_kept_awake_too_long_falls_asleep_on_its_own():
    session, control, material = sleepy_scene(seed=2)          # flat thresholds H=0.5, L=0.093; S starts 0.6
    first = FixtureChooser([Wait(5 * 86400., 'stubborn')])     # the person never chooses to sleep
    control.connect(1, first, **bindings(material))
    control.choose_all()
    t = control.advance_to(5 * 86400.)
    assert session.is_asleep(1)
    assert session.sleep_processes[1].s == pytest.approx(0.65, abs=1e-6)     # H + margin 0.15
    assert session.sleep_processes[1].state_events[-1][2] == 'involuntary-sleep-onset'
    assert session.people[1].actions.clock.paused                            # the wait was paused, not erased


# ---------------- seeing and walking ----------------
def test_looking_reports_only_what_is_in_range_with_rough_amounts_and_walking_reaches_the_place():
    import math
    import run_mind_scene as r
    from individual_control import LookAround, Turn, WalkForward
    session, control = r.build((1,), 3, 200., walking=True)
    mind = control.controllers[1]
    control.controllers[1] = FixtureChooser([LookAround(5., 'look'), None])
    control.choose_all(); control.advance_to(5.); control.choose_all()
    first = control.controllers[1]
    seen = [m for m in first.views[-1].messages if m.kind == 'observation'][0].content['seen']
    assert {s['kind'] for s in seen} == {'wild-blueberries'} and len(seen) == 2
    assert all(s['amount'] in ('few', 'many') and 0 < s['distance_m'] <= 120. for s in seen)
    assert 'quantity' not in seen[0] and 'kg' not in seen[0]            # rough words, never the stock
    assert 'place' not in seen[0] and 'x' not in seen[0]                # bearing and distance only, never world cells
    # the patches sit in cells (2,1) and (6,7); the sighting with the larger bearing from home (4,4) is the north-west one
    # turn then walk, as the mind's goto program would, and arrive in that cell
    nearest = seen[0]
    control.controllers[1] = FixtureChooser([Turn(nearest['bearing_radians'], 't'), WalkForward(nearest['distance_m'], 'w'), None])
    control.request_decision(1, source_ref='test-nudge')
    control.choose_all(); control.advance_to(10 * 3600.); control.choose_all(); control.advance_to(10 * 3600.)
    assert tuple(session.people[1].cell) in {(2, 1), (6, 7)}
    assert session.sources_at(session.people[1].cell)                      # stood on a patch
    assert session.energy_bodies[1].history[-1][1] in ('walk-forward', 'walk-load')


def test_sight_range_hides_far_places_and_collect_anywhere_needs_something_underfoot():
    import run_mind_scene as r
    from individual_control import LookAround
    session, control = r.build((1,), 3, 200., walking=True)
    session.sight_senses[1].profile = __import__('sight_sense').SightProfile(30., 20., 's', 'a')   # 30 m: nothing in view from home
    control.controllers[1] = FixtureChooser([LookAround(5., 'look'), CollectHere(60., 'c'), None])
    control.choose_all(); control.advance_to(5.)
    intents = control.choose_all()
    first = control.controllers[1]
    assert [m for m in first.views[-2].messages if m.kind == 'observation'][0].content['seen'] == []
    refused = [r for r in session.people[1].actions.experiences.records if r.kind == 'own-action-refused']
    assert refused and refused[-1].content['reason'] == 'nothing-here'


def test_minds_with_legs_find_a_patch_eat_sleep_and_nothing_is_created():
    import run_mind_scene as r
    session, control = r.build((1, 2), 7, 200., 3, 0.7, walking=True)
    end = session.now_seconds + 3 * 86400.
    while session.now_seconds < end:
        control.choose_all(); control.advance_to(end)
    cells = {tuple(session.people[p].cell) for p in (1, 2)}
    assert cells & {(2, 1), (6, 7)}                                   # somebody walked to a patch
    taken = sum(float(p.wet_mass_kg) for p in session.nature.world.plant_matter._definitions.values()) \
        - sum(float(s.quantity) for s in session.sources.values())
    assert taken > 0
    for p in (1, 2):
        b = session.energy_bodies[p]
        assert b.balance_residual(session.initial_stores[p]) == 0
        assert any(asleep for _, asleep, _ in session.sleep_processes[p].state_events)
    session.audit_private_state()


# ---------------- the cognitive map ----------------
def test_map_is_private_dead_reckoning_that_matches_the_body_when_nothing_was_abandoned():
    import math
    import run_mind_scene as r
    session, control = r.build((1,), 3, 200., 3, 0.7, walking=True)
    mind = control.controllers[1]
    assert mind.map_pose == (0., 0., 0.) and mind.places == {}
    m0 = session.motor_states[1]
    wx0, wz0, wh0 = m0.x_m, m0.z_m, m0.heading_radians
    end = session.now_seconds + 86400.
    while session.now_seconds < end:
        control.choose_all(); control.advance_to(end)
    assert sorted(mind.places) == ['wild-blueberries#1', 'wild-blueberries#2']      # both patches remembered
    assert any(k.startswith('goto:') for k in mind.option_keys)
    walked = [e for e in mind.log if e.get('chose', '').startswith('goto:')]
    assert walked                                                                    # it did walk somewhere
    if not any('abandoned' in e for e in mind.log):
        # own frame -> world: rotate by the starting heading and shift by the starting spot
        def to_world(x, z):
            return (wx0 + math.cos(wh0) * x - math.sin(wh0) * z, wz0 + math.sin(wh0) * x + math.cos(wh0) * z)
        m = session.motor_states[1]
        px, pz = to_world(*mind.map_pose[:2])
        assert math.isclose(px, m.x_m, abs_tol=1e-6) and math.isclose(pz, m.z_m, abs_tol=1e-6)
        assert math.isclose((mind.map_pose[2] + wh0) % math.tau, m.heading_radians % math.tau, abs_tol=1e-6)
        truth = {(round(x, 6), round(z, 6)) for _, x, z, _, _ in session._things_in_world()}
        for place in mind.places.values():
            x, z = to_world(place['x'], place['z'])
            assert any(math.isclose(x, tx, abs_tol=1e-6) and math.isclose(z, tz, abs_tol=1e-6) for tx, tz in truth)
    # the map itself never holds world coordinates (its origin is wherever the person started)
    assert mind.map_pose != (wx0, wz0, wh0) or (wx0, wz0, wh0) == (0., 0., 0.)


def test_sightings_merge_into_the_same_place_and_a_missing_place_is_believed_gone():
    import math
    import sourced_profiles as sp
    from mind_ibl import IBLMind, Option
    mind = IBLMind(1, profile=sp.mind_profile(look_seconds=5.), options=[Option('wait', 'wait', 60.)], run_seed=1)
    mind._see([dict(kind='berries', bearing_radians=0., distance_m=30., amount='many')])
    mind._see([dict(kind='berries', bearing_radians=0.05, distance_m=31., amount='few')])     # ~1.5 m off: same place
    assert list(mind.places) == ['berries#1'] and mind.places['berries#1']['amount'] == 'few'
    mind._see([dict(kind='berries', bearing_radians=math.pi / 2, distance_m=30., amount='many')])  # elsewhere: new place
    assert sorted(mind.places) == ['berries#1', 'berries#2']
    assert mind.places['berries#1']['amount'] == 'none'   # in believed sight range (120 m) but not seen: gone
    assert 'goto:berries#1' in mind._unreachable_gotos() and 'goto:berries#2' not in mind._unreachable_gotos()
    # dead reckoning: a turn then a walk moves the private pose, and the remembered place keeps its map spot
    mind._apply_move(('turn', math.pi / 2)); mind._apply_move(('walk', 10.))
    x, z, h = mind.map_pose
    assert math.isclose(x, 0., abs_tol=1e-9) and math.isclose(z, 10.) and math.isclose(h, math.pi / 2)
    bearing, distance = mind._heading_to(mind.places['berries#2'])
    assert math.isclose(distance, 20.) and abs(bearing) < 1e-9
    # an abandoned walk is credited with half (ASSUMPTION), so the map can honestly be wrong
    mind._apply_move(('walk', 10.), 0.5)
    assert math.isclose(mind.map_pose[1], 15.)
    assert mind.audit_state()['map_pose'] == (0., 15., round(math.pi / 2, 3))


def test_a_refusal_is_remembered_as_own_bodily_knowledge_until_the_body_changes():
    import json
    import sourced_profiles as sp
    from individual_control import MindMessage, MindView
    from mind_ibl import IBLMind, Option
    mind = IBLMind(1, profile=sp.mind_profile(), run_seed=1,
                   options=[Option('eat', 'eat', 600.), Option('collect', 'collect', 3600.), Option('wait', 'wait', 60.)])
    def view(*messages, action=None):
        return MindView(1, tuple(messages), action, False)
    def msg(ref, kind, content):
        return MindMessage(ref, kind, json.dumps(content))
    hunger = lambda n, mm: msg(f'h{n}', 'observation', {'sensation': 'hunger', 'reading': mm})
    assert type(mind.choose(view())).__name__ == 'AttendHunger'
    # the body says there is nothing to eat: 'eat' stays off the table across later feelings...
    mind.felt = 80.
    mind.choose(view(msg('r1', 'own-action-refused', {'choice_ref': 'mind:1:9:eat', 'reason': 'nothing-to-eat'})))
    assert mind.known_cant == {'eat': 'nothing-to-eat'}
    for n in range(4):
        mind.choose(view(hunger(n, 80. + n)))
        assert 'eat' in mind.known_cant and mind.log[-1].get('chose') != 'eat'
    # ...until a collect of its own finishes (hands may hold something now)
    ref = next(r for r, k in mind._issued.items() if k == 'collect') if 'collect' in mind._issued.values() else None
    if ref is None:
        mind._issued['mind:1:77:collect'] = 'collect'; ref = 'mind:1:77:collect'
    mind.choose(view(msg('f1', 'own-action-finished', {'action': 'collect', 'choice_ref': ref})))
    assert 'eat' not in mind.known_cant
    # 'not-sleepy' outlasts fresh feelings until felt tiredness has risen by NOT_SLEEPY_RISE_MM
    tired = lambda n, mm, t: msg(f't{n}', 'observation', {'sensation': 'hunger', 'reading': mm, 'tiredness': t})
    mind.choose(view(tired(1, 70., 20.)))
    mind.choose(view(msg('r2', 'own-action-refused', {'choice_ref': 'mind:1:9:sleep', 'reason': 'not-sleepy'})))
    assert mind.known_cant.get('sleep') == 'not-sleepy' and mind._not_sleepy_at == 20.
    mind.choose(view(tired(2, 70., 23.)))
    assert mind.known_cant.get('sleep') == 'not-sleepy'
    mind.choose(view(tired(3, 70., 26.)))
    assert 'sleep' not in mind.known_cant and mind._not_sleepy_at is None


def test_situation_components_keep_hungry_and_stuffed_apart():
    """Two situations with the same felt total but opposite components retrieve different memories."""
    from mind_core import CoreProfile, LearningCore, situation_distance
    from sim_rng import Stream
    assert situation_distance((70., 0., 0.), (0., 70., 0.)) == 140. / 3 and situation_distance(70., 0.) == 70.   # mean per component
    assert situation_distance((70., 0., 0.), 70.) == 0.     # a plain number is a felt total
    core = LearningCore(profile=CoreProfile(mismatch_penalty=-1.5, default_value=0.), option_keys=['eat', 'wait'],
                        rng=Stream(1, 'test'))
    hungry, stuffed = (70., 0., 0.), (0., 70., 0.)
    # eating while hungry relieved a lot; eating while stuffed made it worse; waiting was flat both times
    for situation, after in ((hungry, 20.), (stuffed, 120.)):
        core.begin_opportunity(); core.note_feeling(70., situation); core.choose(exclude=['wait'])
        core.begin_opportunity(); core.note_feeling(after, situation)
    for situation in (hungry, stuffed):
        core.begin_opportunity(); core.note_feeling(70., situation); core.choose(exclude=['eat'])
        core.begin_opportunity(); core.note_feeling(70., situation)
    core.begin_opportunity(); core.note_feeling(70., hungry)
    assert core.blended('eat', hungry)[0] > 30. > core.blended('wait', hungry)[0]     # when hungry: eat
    core.begin_opportunity(); core.note_feeling(70., stuffed)
    assert core.blended('eat', stuffed)[0] < -30. < core.blended('wait', stuffed)[0]  # when stuffed: not eat
    assert core.audit_state()['situation'] == stuffed


# ---------------- other people and speech ----------------
def test_other_people_are_seen_as_persons_not_places_and_a_saying_reaches_only_awake_people_in_earshot():
    import math
    import run_mind_scene as r
    from individual_control import LookAround, TellSeen
    session, control = r.build((1, 2, 3), 3, 200., walking=True)
    # person 3 stands far away (out of earshot), person 2 beside person 1
    m3 = session.motor_states[3]; m3.x_m += 60.; session.people[3].cell = session.nature.world.cell_of(m3.x_m, m3.z_m)
    control.controllers[1] = FixtureChooser([LookAround(5., 'look1'), Wait(1e5, 'w1')])
    control.controllers[2] = FixtureChooser([Wait(1e5, 'w2')])
    control.controllers[3] = FixtureChooser([Wait(1e5, 'w3')])
    control.choose_all(); control.advance_to(5.); control.choose_all()
    seen = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0].content['seen']
    people = [s for s in seen if s['kind'] == 'person']
    assert len(people) == 2 and all(s['amount'] == 'one' and 'id' not in s and 'place' not in s for s in people)
    assert sorted(round(s['distance_m']) for s in people) == [0, 60]
    # person 1 says "berries, that way": heard by 2 (beside), not by 3 (60 m), not by a sleeper
    told = [dict(kind='wild-blueberries', amount='many', bearing_radians=0.3, distance_m=50.)]
    session.abandon(1)
    control.controllers[1] = FixtureChooser([TellSeen(60., 'say', told=told), Wait(1e5, 'w1b')])
    control.request_decision(1, source_ref='test')
    control.choose_all(); control.advance_to(100.); control.choose_all()
    heard2 = [m for m in control.controllers[2].views[-1].messages if m.kind == 'report']
    heard3 = [m for m in control.controllers[3].views[-1].messages if m.kind == 'report']
    assert len(heard2) == 1 and heard3 == []
    c = heard2[0].content
    assert c['said'] == told and c['speaker_distance_m'] < 1e-6 and heard2[0].speaker is None   # recognition not modelled
    assert session.energy_bodies[1].history[-1][1] == 'talk' or any(h[1] == 'talk' for h in session.energy_bodies[1].history)
    assert session.utterances == {}
    # a sleeping listener does not hear
    session.set_actual_sleep(2, True, source_ref='test')
    session.abandon(1)
    control.controllers[1] = FixtureChooser([TellSeen(60., 'say2', told=told), Wait(1e5, 'w1c')])
    control.request_decision(1, source_ref='test2')
    control.choose_all(); control.advance_to(200.)
    session.set_actual_sleep(2, False, source_ref='test')
    control.choose_all()
    assert [m for m in control.controllers[2].views[-1].messages if m.kind == 'report'] == []
    # nobody near: the body says so (person 1 alone far away)
    m1 = session.motor_states[1]; m1.x_m -= 60.; session.people[1].cell = session.nature.world.cell_of(m1.x_m, m1.z_m)
    session.abandon(1)
    control.controllers[1] = FixtureChooser([TellSeen(60., 'say3', told=told), Wait(1e5, 'w1d')])
    control.request_decision(1, source_ref='test3')
    control.choose_all()
    refused = [r for r in session.people[1].actions.experiences.records if r.kind == 'own-action-refused']
    assert refused and refused[-1].content['reason'] == 'nobody-near'


def test_a_place_known_only_by_hearsay_is_placed_on_the_listeners_own_map_and_can_be_walked_to():
    import math
    import run_mind_scene as r
    from individual_control import LookAround, TellSeen
    from sight_sense import SightProfile
    session, control = r.build((1, 2), 3, 200., walking=True)
    # person 2 is short-sighted (30 m): from home it sees no patch, only person 1
    session.sight_senses[2].profile = SightProfile(30., 20., 's', 'a')
    mind1, mind2 = control.controllers[1], control.controllers[2]
    # turn person 2 so the frames differ, then both look
    session.motor_states[2].heading_radians = 2.0
    control.controllers[1] = FixtureChooser([LookAround(5., 'l1'), Wait(1e5, 'w1')])
    control.controllers[2] = FixtureChooser([LookAround(5., 'l2'), Wait(1e5, 'w2')])
    control.choose_all(); control.advance_to(5.); control.choose_all()
    v1 = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0]
    v2 = [m for m in control.controllers[2].views[-1].messages if m.kind == 'observation'][0]
    mind1.choose(__import__('individual_control').MindView(1, (v1,), None, False))
    mind2.choose(__import__('individual_control').MindView(2, (v2,), None, False))
    assert sorted(mind1.places) == ['wild-blueberries#1', 'wild-blueberries#2'] and mind2.places == {}
    assert mind2.people_in_view == 1
    # person 1 tells; person 2 hears and places both patches on ITS map
    from mind_ibl import Option
    say = mind1._intent(Option('tell', 'tell', 60.))
    assert len(say.told) == 2
    session.abandon(1)
    control.controllers[1] = FixtureChooser([say, Wait(1e5, 'w1b')])
    control.request_decision(1, source_ref='t')
    control.choose_all(); control.advance_to(100.); control.choose_all()
    heard = [m for m in control.controllers[2].views[-1].messages if m.kind == 'report']
    assert len(heard) == 1
    mind2.choose(__import__('individual_control').MindView(2, tuple(heard), None, False))
    assert mind2.heard == 1 and sorted(mind2.places) == ['wild-blueberries#1', 'wild-blueberries#2']
    assert all(p['source'] == 'heard' for p in mind2.places.values())
    assert all(k in mind2.option_keys for k in ('goto:wild-blueberries#1', 'goto:wild-blueberries#2'))
    # the heard places land on the real patches once mapped back through person 2's own start pose
    m2 = session.motor_states[2]
    wx0, wz0, wh0 = m2.x_m, m2.z_m, 2.0
    truth = {(x, z) for _, x, z, _, _ in session._things_in_world()}
    for p in mind2.places.values():
        x = wx0 + math.cos(wh0) * p['x'] - math.sin(wh0) * p['z']
        z = wz0 + math.sin(wh0) * p['x'] + math.cos(wh0) * p['z']
        assert any(math.isclose(x, tx, abs_tol=1e-6) and math.isclose(z, tz, abs_tol=1e-6) for tx, tz in truth)
    # and person 2 can walk there by its own map and stand on berries it never saw
    walk = mind2._intent(Option('goto:wild-blueberries#1', 'goto', 0.))
    session.abandon(2)
    control.controllers[2] = FixtureChooser([walk] + mind2.program + [Wait(1e5, 'w2b')])
    mind2.program = []
    control.request_decision(2, source_ref='w')
    for _ in range(3):
        control.choose_all(); control.advance_to(session.now_seconds + 600.)
    assert session.sources_at(session.people[2].cell)


def test_hearing_part_way_through_a_walk_uses_the_sensed_position_along_it():
    import math
    import sourced_profiles as sp
    from individual_control import MindView
    from mind_ibl import IBLMind, Option
    mind = IBLMind(1, profile=sp.mind_profile(look_seconds=5.), options=[Option('wait', 'wait', 60.)], run_seed=1)
    mind._moves['mind:1:1:goto:x'] = ('walk', 100.)          # walking 100 m along heading 0
    view = MindView(1, (), 'walk-forward', False, 0.25)       # a quarter of the way
    assert mind._pose_now(view) == (25., 0., 0.)
    # a speaker 10 m dead ahead, facing the same way, says "berries 30 m ahead": the berries are at x = 65
    mind._hear(dict(said=[dict(kind='berries', amount='many', bearing_radians=0., distance_m=30.)],
                    speaker_bearing_radians=0., speaker_distance_m=10., speaker_facing_radians=0.), view)
    p = mind.places['berries#1']
    assert math.isclose(p['x'], 65.) and math.isclose(p['z'], 0., abs_tol=1e-9) and p['source'] == 'heard'
    assert mind.map_pose == (0., 0., 0.)                      # the walk itself is only credited when it finishes


def test_handing_over_moves_exactly_one_portion_between_hands_and_the_receiver_feels_it():
    from fractions import Fraction
    import run_mind_scene as r
    from individual_control import GiveCarried
    session, control = r.build((1, 2), 3, 200., walking=True)
    # nothing in hand: the body says so
    control.controllers[1] = FixtureChooser([GiveCarried(30., 'g0'), Wait(1e5, 'w1')])
    control.controllers[2] = FixtureChooser([Wait(1e5, 'w2')])
    control.choose_all()
    refused = [x for x in session.people[1].actions.experiences.records if x.kind == 'own-action-refused']
    assert refused[-1].content['reason'] == 'nothing-to-give'
    # put berries in person 1's hands the honest way: stand on the west patch and collect
    for p in (1, 2):
        st = session.motor_states[p]; st.x_m, st.z_m = session.nature.world.pos_of(2, 1); session.people[p].cell = (2, 1)
    session.abandon(1)
    control.controllers[1] = FixtureChooser([CollectHere(7200., 'c1'), Wait(1e5, 'w1b')])
    control.request_decision(1, source_ref='t')
    control.choose_all(); control.advance_to(session.now_seconds + 7300.); control.choose_all()
    had = Fraction(session.people[1].inventory['wild-blueberries'])
    assert had > 1
    # the receiver is busy collecting: refused; idle: one kilogram moves, exactly
    session.abandon(2)
    control.controllers[2] = FixtureChooser([CollectHere(3600., 'c2'), Wait(1e5, 'w2b')])
    control.request_decision(2, source_ref='t2')
    control.choose_all()
    session.abandon(1)
    control.controllers[1] = FixtureChooser([GiveCarried(30., 'g1'), Wait(1e5, 'w1c')])
    control.request_decision(1, source_ref='t3')
    control.choose_all()
    refused = [x for x in session.people[1].actions.experiences.records if x.kind == 'own-action-refused']
    assert refused[-1].content['reason'] == 'they-are-busy'
    session.abandon(2); session.abandon(1)
    control.controllers[2] = FixtureChooser([Wait(1e5, 'w2c')])
    control.controllers[1] = FixtureChooser([GiveCarried(30., 'g2'), Wait(1e5, 'w1d')])
    control.request_decision(1, source_ref='t4'); control.request_decision(2, source_ref='t5')
    control.choose_all(); control.advance_to(session.now_seconds + 60.); control.choose_all()
    per_unit = Fraction(session.people[1].materials['wild-blueberries'].mass_kg_per_unit)
    moved = Fraction(1) / per_unit
    assert Fraction(session.people[1].inventory['wild-blueberries']) == had - moved
    assert Fraction(session.people[2].inventory['wild-blueberries']) == moved
    assert session.outcomes[-1]['action'] == 'give' and session.outcomes[-1]['to'] == 2 and session.gifts == {}
    felt = [m for m in control.controllers[2].views[-1].messages
            if m.kind == 'observation' and m.content.get('sensation') == 'received']
    assert len(felt) == 1 and felt[0].content['kind'] == 'wild-blueberries' and 'amount' in felt[0].content
    assert 'kg' not in felt[0].content and 'units' not in felt[0].content
    # the real mind: a received handful reopens eating after a 'nothing-to-eat'
    from mind_ibl import IBLMind, Option
    import sourced_profiles as sp
    mind = IBLMind(2, profile=sp.mind_profile(), options=[Option('eat', 'eat', 600.), Option('wait', 'wait', 60.)], run_seed=2)
    mind.known_cant['eat'] = 'nothing-to-eat'
    mind.choose(__import__('individual_control').MindView(2, tuple(felt), None, False))
    assert 'eat' not in mind.known_cant and mind.received == 1
    # out of reach: nobody here
    st = session.motor_states[2]; st.x_m += 5.
    session.abandon(1)
    control.controllers[1] = FixtureChooser([GiveCarried(30., 'g3'), Wait(1e5, 'w1e')])
    control.request_decision(1, source_ref='t6')
    control.choose_all()
    refused = [x for x in session.people[1].actions.experiences.records if x.kind == 'own-action-refused']
    assert refused[-1].content['reason'] == 'nobody-here'
    session.audit_private_state()


# ---------------- the want for company ----------------
def test_social_craving_rises_alone_eases_in_company_and_is_felt_in_the_same_window():
    import math
    import run_mind_scene as r
    import sourced_profiles as sp
    from individual_control import AttendHunger
    law = sp.social_profile()
    assert math.isclose(law.after(10., 10 * 3600., False), 66.4)          # Tomova 2020: 66.4 mm after 10 h alone
    assert law.after(10., 100 * 3600., False) == 100.                      # the scale ends at 100
    assert math.isclose(law.after(66.4, 3600., True), 10. + 56.4 / 2.)     # in company the excess halves per hour
    session, control = r.build((1, 2), 3, 200., walking=True)
    # person 2 far away: person 1 is alone; after 5 h its felt craving is about 38 mm (noise aside)
    st = session.motor_states[2]; st.x_m += 50.; session.people[2].cell = session.nature.world.cell_of(st.x_m, st.z_m)
    assert not session.in_company(1)
    control.controllers[1] = FixtureChooser([Wait(5 * 3600., 'w1'), AttendHunger(5., 'a1'), Wait(1e5, 'w1b')])
    control.controllers[2] = FixtureChooser([Wait(1e5, 'w2')])
    control.choose_all(); control.advance_to(5 * 3600.); control.choose_all(); control.advance_to(5 * 3600. + 5.); control.choose_all()
    obs = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'
           and m.content.get('sensation') == 'hunger'][-1].content
    assert 'craving' in obs and 0. <= obs['craving'] <= 100.
    assert math.isclose(session.social_states[1].craving_mm, law.after(10., 5 * 3600. + 5., False))
    assert abs(obs['craving'] - session.social_states[1].craving_mm) < 60.      # noisy reading of the felt state
    # person 2 walks up: company; the craving eases from then on
    st.x_m -= 48.; session.people[2].cell = session.nature.world.cell_of(st.x_m, st.z_m)
    assert session.in_company(1)
    before = session.social_states[1].craving_mm
    control.advance_to(7 * 3600.)
    assert session.social_states[1].craving_mm < before
    session.audit_private_state()


def test_approach_walks_up_to_the_nearest_person_seen_and_stops_at_arms_length():
    import math
    import run_mind_scene as r
    from individual_control import LookAround, MindView
    from mind_ibl import IBLMind, Option
    session, control = r.build((1, 2), 3, 200., walking=True)
    st = session.motor_states[2]; st.x_m += 40.; session.people[2].cell = session.nature.world.cell_of(st.x_m, st.z_m)
    mind1 = control.controllers[1]
    control.controllers[1] = FixtureChooser([LookAround(5., 'l1'), Wait(1e5, 'w1')])
    control.controllers[2] = FixtureChooser([Wait(1e5, 'w2')])
    control.choose_all(); control.advance_to(5.); control.choose_all()
    look = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0]
    mind1.choose(MindView(1, (look,), None, False))
    assert mind1.people_seen and math.isclose(mind1.people_seen[0][1], 40.)
    intent = mind1._intent(Option('approach', 'approach', 0.))
    session.abandon(1)
    control.controllers[1] = FixtureChooser([intent] + mind1.program + [Wait(1e5, 'w1b')])
    mind1.program = []
    control.request_decision(1, source_ref='t')
    for _ in range(3):
        control.choose_all(); control.advance_to(session.now_seconds + 120.)
    a, b = session.motor_states[1], session.motor_states[2]
    assert math.isclose(math.hypot(a.x_m - b.x_m, a.z_m - b.z_m), 1.5, abs_tol=1e-6)
    assert session.in_company(1) and session.in_company(2)
    # nobody seen: the option is not usable until someone is
    mind1.people_seen = []
    assert mind1._intent(Option('approach', 'approach', 0.)) is None


def test_a_lone_bad_memory_fades_and_curiosity_returns_when_a_prior_activation_is_set():
    from mind_core import CoreProfile, LearningCore
    from sim_rng import Stream
    core = LearningCore(profile=CoreProfile(noise_scale=0.01, default_value=10., prior_activation=-1.5),
                        option_keys=['try', 'wait'], rng=Stream(1, 'prior'))
    core.begin_opportunity(); core.note_feeling(50.); core.choose(exclude=['wait'])
    core.begin_opportunity(); core.note_feeling(80.)                      # trying once felt bad: outcome -30
    fresh = core.blended('try', 50.)[0]
    assert fresh < -20.                                                   # the bad memory dominates while fresh
    for _ in range(40):
        core.begin_opportunity(); core.note_feeling(80.)
    faded = core.blended('try', 50.)[0]
    assert faded > fresh and faded > 0.                                   # ...and curiosity returns as it fades
    plain = LearningCore(profile=CoreProfile(noise_scale=0.01, default_value=10.), option_keys=['try'], rng=Stream(1, 'p'))
    plain.begin_opportunity(); plain.note_feeling(50.); plain.choose()
    plain.begin_opportunity(); plain.note_feeling(80.)
    for _ in range(40):
        plain.begin_opportunity(); plain.note_feeling(80.)
    assert plain.blended('try', 50.)[0] == -30.                           # without a prior, one memory is forever


def test_drowsiness_pauses_a_long_act_once_per_waking_period_and_the_mind_may_then_lie_down():
    import run_mind_scene as r
    session, control = r.build((1,), 3, 200., walking=True)
    control.controllers[1] = FixtureChooser([Wait(20 * 3600., 'long-wait')])
    th, pr = session.wake_thresholds[1], session.sleep_processes[1]
    control.choose_all()
    # time runs; at the moment S reaches H(t) the wait is paused and a 'drowsy' observation is recorded
    control.advance_to(session.now_seconds + 20 * 3600.)
    clock = session.people[1].actions.clock
    assert clock.paused and clock.action.key == 'wait'
    assert pr.s >= th.upper(session.now_seconds) - 1e-6 and not session.is_asleep(1)
    drowsy = [x for x in session.people[1].actions.experiences.records if x.kind == 'observation'
              and x.content.get('sensation') == 'drowsy']
    assert len(drowsy) == 1 and drowsy[0].content['interrupted'] == 'wait'
    # the real mind, handed that view, lets the paused act go and (not sleepy no more) can choose sleep
    from mind_ibl import IBLMind, Option
    import sourced_profiles as sp
    mind = IBLMind(1, profile=sp.mind_profile(), options=[Option('sleep', 'sleep', 0.), Option('wait', 'wait', 60.)], run_seed=1)
    mind.known_cant['sleep'] = 'not-sleepy'; mind.felt = 50.
    view = control.view(1)
    intent = mind.choose(view)
    assert type(intent).__name__ == 'Abandon' and intent.reconsider and 'sleep' not in mind.known_cant
    # no second drowsiness nudge until the person has actually slept
    session.abandon(1)
    control.controllers[1] = FixtureChooser([Wait(3 * 3600., 'again'), Wait(1e5, 'w')])
    control.request_decision(1, source_ref='t')
    control.choose_all(); control.advance_to(session.now_seconds + 3 * 3600. + 10.)
    assert len([x for x in session.people[1].actions.experiences.records if x.kind == 'observation'
                and x.content.get('sensation') == 'drowsy']) == 1


def test_a_ridge_hides_a_patch_from_a_look_until_the_person_climbs_it():
    import numpy as np
    import run_mind_scene as r
    from individual_control import LookAround
    session, control = r.build((1,), 3, 200., walking=True)
    # a 30 m ridge along column 2 of the 9x9 map stands between home (4,4) and the west patch (2,1)
    heights = session.nature.world.land.surface_height
    heights[:, 2] = 30.
    session._terrain_cache = None
    control.controllers[1] = FixtureChooser([LookAround(5., 'look'), Wait(1e5, 'w')])
    control.choose_all(); control.advance_to(5.); control.choose_all()
    seen = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0].content['seen']
    assert len(seen) == 1                                      # the east patch only
    # standing on the ridge, both patches are in view
    st = session.motor_states[1]; st.x_m, st.z_m = session.nature.world.pos_of(4, 2); session.people[1].cell = (4, 2)
    session.abandon(1)
    control.controllers[1] = FixtureChooser([LookAround(5., 'look2'), Wait(1e5, 'w2')])
    control.request_decision(1, source_ref='t')
    control.choose_all(); control.advance_to(session.now_seconds + 5.); control.choose_all()
    seen = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0].content['seen']
    assert len(seen) == 2
    # without an eye attached, looks are not screened (the earlier flat-scene behaviour)
    session.eyes.pop(1)
    st.x_m, st.z_m = session.nature.world.pos_of(4, 4); session.people[1].cell = (4, 4)
    session.abandon(1)
    control.controllers[1] = FixtureChooser([LookAround(5., 'look3'), Wait(1e5, 'w3')])
    control.request_decision(1, source_ref='t2')
    control.choose_all(); control.advance_to(session.now_seconds + 5.); control.choose_all()
    seen = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0].content['seen']
    assert len(seen) == 2


def test_eating_whatever_is_carried_covers_more_than_one_food_with_usda_energies():
    from fractions import Fraction
    import run_mind_scene as r
    import sourced_profiles as sp
    session, control = r.build((1,), 3, 300., walking=True, map_cells=9, patches=3, food_kinds=3)
    kinds = {src.material.key for src in session.sources.values()}
    assert kinds == {'wild-blueberries', 'bush-cranberries', 'prairie-turnip'}
    turnip = next(src for src in session.sources.values() if src.material.key == 'prairie-turnip')
    st = session.motor_states[1]; st.x_m, st.z_m = session.nature.world.pos_of(*turnip.cell); session.people[1].cell = tuple(turnip.cell)
    control.controllers[1] = FixtureChooser([CollectHere(3600., 'c'), EatCarried(600., 'e'), Wait(1e5, 'w')])
    control.choose_all(); control.advance_to(session.now_seconds + 3700.); control.choose_all()
    had = Fraction(session.people[1].inventory['prairie-turnip'])
    assert had > 0 and 'wild-blueberries' not in {k for k, v in session.people[1].inventory.items() if v}
    body = session.energy_bodies[1]
    before = float(body.audit_state()['swallowed_total_kcal'])
    control.advance_to(session.now_seconds + 700.); control.choose_all()
    eaten = had - Fraction(session.people[1].inventory['prairie-turnip'])
    assert eaten > 0
    swallowed = float(body.audit_state()['swallowed_total_kcal']) - before
    assert abs(swallowed - float(eaten) * sp.FOOD_KCAL_PER_KG['prairie-turnip']) < 1e-6   # 1560 kcal/kg, not the berry figure
    assert session.outcomes[-1]['material'] == 'prairie-turnip'
    session.audit_private_state()


# ---------------- water and thirst ----------------
def test_water_body_loses_fills_passes_and_dies_with_an_exact_ledger():
    import math
    from fractions import Fraction
    import sourced_profiles as sp
    from water_body import WaterBody
    from embodied_actions import Material
    body = WaterBody(1, profile=sp.water_profile('male'), foods=sp.food_water(), now_seconds=0.)
    assert math.isclose(body.profile.body_water_kg, 50.9 * 0.6)
    body.advance_to(86400., activity_key='idle')                          # a day at rest: 1.5 - 0.4 = 1.1 kg
    assert math.isclose(float(body.deficit_kg), 1.1, abs_tol=1e-6)
    body.advance_to(86400. + 3600., activity_key='walk-forward')          # an hour walking at 2.8 MET: +0.27 kg sweat
    assert math.isclose(float(body.deficit_kg), 1.1 + 1.1 / 24 + 0.15 * 1.8, abs_tol=1e-6)
    before = float(body.deficit_kg)
    berries = Material('wild-blueberries', 'kg', 1., 'fixture')
    body.accept_food(berries, Fraction(1))                                # 1 kg of berries carries 0.855 kg water
    assert math.isclose(float(body.deficit_kg), before - 0.855, abs_tol=1e-6)
    body.accept_drink(5.)                                                 # more than the deficit: the rest passes
    assert body.deficit_kg == 0 and float(body.passed_total_kg) > 0 and float(body.recent_drink_kg) == 5.
    assert body.balance_residual() == 0
    for day in range(2, 9):
        body.advance_to(day * 86400., activity_key='idle')
    assert body.dead and body.dead_at_seconds is not None                 # 15 % of body water (4.58 kg) at 1.1 kg/day: day 5-6
    assert 5 * 86400. < body.dead_at_seconds <= 6 * 86400.      # (recorded at the end of the day-long interval here)
    assert body.balance_residual() == 0


def test_thirst_is_felt_water_is_seen_and_a_person_can_walk_to_the_shore_and_drink():
    import math
    import run_mind_scene as r
    from individual_control import DrinkHere, LookAround, MindView, WalkForward
    from mind_ibl import Option
    session, control = r.build((1,), 3, 200., walking=True, map_cells=9, ponds=1)
    pond = [tuple(int(v) for v in rc) for rc in __import__('numpy').argwhere(session.nature.world.land.hydro.water_frac > 0)]
    assert len(pond) == 1 and 1 in session.water_bodies
    # stand well away from the pond
    far = max([(1, 1), (1, 7), (7, 1), (7, 7)], key=lambda rc: abs(rc[0] - pond[0][0]) + abs(rc[1] - pond[0][1]))
    st = session.motor_states[1]; st.x_m, st.z_m = session.nature.world.pos_of(*far); session.people[1].cell = far
    # eight hours without drinking (before drowsiness can interrupt): the deficit grows, and a drink
    # away from water is a bodily refusal
    control.controllers[1] = FixtureChooser([Wait(8 * 3600., 'w'), DrinkHere(300., 'dry'), Wait(1e5, 'w2')])
    control.choose_all(); control.advance_to(8 * 3600.); control.choose_all()
    refused = [x for x in session.people[1].actions.experiences.records if x.kind == 'own-action-refused']
    assert refused and refused[-1].content['reason'] == 'no-water-here'   # home is not beside the pond
    assert float(session.water_bodies[1].deficit_kg) > 0.3
    # the real mind: look, remember the water as a place, walk to the shore (not into the water), drink
    mind = r.build((1,), 3, 200., walking=True, map_cells=9, ponds=1)[1].controllers[1]
    session.abandon(1)
    control.controllers[1] = FixtureChooser([LookAround(5., 'look'), Wait(1e5, 'w3')])
    control.request_decision(1, source_ref='t')
    control.choose_all(); control.advance_to(session.now_seconds + 5.); control.choose_all()
    look = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation'][0]
    assert any(t['kind'] == 'water' and t['amount'] == 'many' for t in look.content['seen'])
    mind.choose(MindView(1, (look,), None, False))
    assert 'water#1' in mind.places and 'goto:water#1' in mind.option_keys
    walk = mind._intent(Option('goto:water#1', 'goto', 0.))
    session.abandon(1)
    control.controllers[1] = FixtureChooser([walk] + mind.program + [Wait(1e5, 'w4')])
    mind.program = []
    control.request_decision(1, source_ref='t2')
    for _ in range(3):
        control.choose_all(); control.advance_to(session.now_seconds + 600.)
    assert tuple(session.people[1].cell) != pond[0] and session.water_within_reach(1)
    deficit = float(session.water_bodies[1].deficit_kg)
    session.abandon(1)
    control.controllers[1] = FixtureChooser([DrinkHere(300., 'drink'), Wait(1e5, 'w5')])
    control.request_decision(1, source_ref='t3')
    end = session.now_seconds + 400.
    while session.now_seconds < end:
        control.choose_all(); control.advance_to(end)
    body = session.water_bodies[1]
    assert float(body.deficit_kg) < deficit and float(body.drunk_total_kg) > 0.5 and session.drinks == {}
    assert body.balance_residual() == 0
    # walking straight into the pond is a bodily refusal, not a crash
    px, pz = session.nature.world.pos_of(*pond[0])
    st = session.motor_states[1]
    d = math.hypot(px - st.x_m, pz - st.z_m)
    st.heading_radians = math.atan2(pz - st.z_m, px - st.x_m)
    session.abandon(1)
    control.controllers[1] = FixtureChooser([WalkForward(d, 'into'), Wait(1e5, 'w6')])
    control.request_decision(1, source_ref='t4')
    control.choose_all()
    refused = [x for x in session.people[1].actions.experiences.records if x.kind == 'own-action-refused']
    assert refused[-1].content['reason'] == 'no-way-through'
    session.audit_private_state()


def test_a_death_by_thirst_ends_everything_for_that_person_and_the_world_goes_on():
    import run_mind_scene as r
    session, control = r.build((1, 2), 3, 200., walking=True, map_cells=9, ponds=1)
    # person 1 never drinks: waits in long stretches far from water (drowsiness pauses are let go by the fixture)
    far = (1, 1)
    st = session.motor_states[1]; st.x_m, st.z_m = session.nature.world.pos_of(*far); session.people[1].cell = far
    class Waiter:
        def __init__(self): self.n = 0
        def choose(self, view):
            from individual_control import Abandon
            if view.current_action is not None:
                return Abandon(f'a{self.n}', reconsider=True) if view.paused else None
            self.n += 1
            return Wait(4 * 3600., f'w{self.n}')
    control.controllers[1] = Waiter(); control.controllers[2] = Waiter()
    end = session.now_seconds + 12 * 86400.
    while session.now_seconds < end and not session.is_dead(1):
        control.choose_all(); control.advance_to(end)
    assert session.is_dead(1) and session.water_bodies[1].dead and not session.energy_bodies[1].dead
    died = session.water_bodies[1].dead_at_seconds
    assert 4 * 86400. < died < 8 * 86400.
    assert session.people[1].actions.clock.action is None            # whatever ran, ended
    # the world and the other person go on; the dead body keeps the shared clock and spends nothing
    before = float(session.energy_bodies[1].spent_total_kcal)
    control.choose_all(); control.advance_to(session.now_seconds + 3600.)
    assert float(session.energy_bodies[1].spent_total_kcal) == before
    assert session.energy_bodies[1].now_seconds == session.now_seconds == session.water_bodies[1].now_seconds
    assert session.water_bodies[1].balance_residual() == 0
    session.audit_private_state()


def test_a_walk_toward_unseen_water_stops_at_the_shore_and_the_map_learns_the_real_distance():
    import math
    import numpy as np
    import run_mind_scene as r
    from individual_control import WalkForward, MindView
    from sight_sense import SightProfile
    session, control = r.build((1,), 3, 200., walking=True, map_cells=9, ponds=0)
    # a pond three cells east of home, beyond a 30 m sight
    home = session.people[1].cell
    wet = (home[0], home[1] + 3)
    session.nature.world.land.hydro.water_frac[wet] = 1.
    session.sight_senses[1].profile = SightProfile(30., 20., 's', 'a')
    mind = control.controllers[1]
    st = session.motor_states[1]; st.heading_radians = 0.   # east is +x = +column
    walk = WalkForward(75., 'east')
    mind._moves['east'] = ('walk', 75.)
    control.controllers[1] = FixtureChooser([walk, Wait(1e5, 'w')])
    control.choose_all()
    assert session.people[1].actions.clock.action.key == 'walk-forward'
    control.advance_to(session.now_seconds + 200.); control.choose_all()
    moved = math.hypot(st.x_m - session.nature.world.pos_of(*home)[0], 0.)
    assert 45. < moved < 50.                                  # the pond's edge is 50 m away; stopped a metre short
    assert tuple(session.people[1].cell) != wet and session.water_within_reach(1)
    finished = [m for m in control.controllers[1].views[-1].messages if m.kind == 'own-action-finished']
    assert finished and math.isclose(finished[0].content['distance_m'], moved, rel_tol=1e-9)
    mind.choose(MindView(1, tuple(finished), None, False))
    assert math.isclose(mind.map_pose[0], moved, rel_tol=1e-9)   # the map credits the real distance, not the planned 75


def test_an_attention_window_cut_short_by_sleep_is_told_to_the_mind_which_attends_again():
    import run_mind_scene as r
    from individual_control import AttendHunger, LookAround, MindView
    session, control = r.build((1,), 3, 200., walking=True)
    mind = control.controllers[1]
    control.controllers[1] = FixtureChooser([AttendHunger(5., 'a'), Wait(1e5, 'w')])
    control.choose_all(); control.advance_to(2.)
    session.set_actual_sleep(1, True, source_ref='test-sleep')          # asleep mid-window
    assert session.hunger_senses[1].pending is None
    session.set_actual_sleep(1, False, source_ref='test-wake')
    control.choose_all()
    msgs = [m for m in control.controllers[1].views[-1].messages if m.kind == 'observation']
    assert msgs and msgs[0].content.get('interrupted_by') == 'sleep' and 'reading' not in msgs[0].content
    mind.awaiting_feeling = True; mind.program = []
    intent = mind.choose(MindView(1, tuple(msgs), None, False))
    assert type(intent).__name__ in ('LookAround', 'AttendHunger') and mind.awaiting_feeling   # attends afresh
