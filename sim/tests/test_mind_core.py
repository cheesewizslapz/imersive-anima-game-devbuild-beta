"""mind_core on a toy world with no bodies, clocks or sim: the shape a game bot would use."""
import random

import pytest

from mind_core import CoreProfile, Instance, LearningCore


class ToyWorld:
    """A felt 'discomfort' that one option lowers a lot, one a little, one raises; one is sometimes refused."""
    def __init__(self, seed):
        self.rng = random.Random(seed)
        self.discomfort = 50.
        self.refuse_next = False

    def act(self, key):
        if key == 'locked' and self.rng.random() < 0.7:
            return 'refused'
        self.discomfort += {'good': -10., 'meh': -2., 'bad': +8., 'locked': -15.}[key]
        self.discomfort += self.rng.gauss(0., 1.)
        return 'done'

    def feel(self):
        return self.discomfort + self.rng.gauss(0., 0.5)


def run(seed, steps=60, **over):
    world = ToyWorld(seed)
    core = LearningCore(profile=CoreProfile(**over), option_keys=('good', 'meh', 'bad', 'locked'),
                        rng=random.Random(seed + 1))
    chosen = []
    for _ in range(steps):
        core.begin_opportunity()
        core.note_feeling(world.feel())
        key = core.choose()
        if key is None:
            continue
        chosen.append(key)
        if world.act(key) == 'refused':
            core.begin_opportunity()
            core.note_refusal(key, 'locked door')
    return core, chosen


def test_core_learns_the_relieving_option_without_being_told():
    core, chosen = run(1, steps=120, default_value=20.)   # curiosity above the best relief: explore everything first
    late = chosen[-20:]
    assert late.count('good') + late.count('locked') >= 14     # mostly the two relieving options
    assert 'bad' not in late[-10:]
    assert any(l.get('refused') == 'locked' for l in core.log)                       # refusals logged, not scored
    assert not any(i.option == 'locked' and i.outcome == 0. for i in core.instances)


def test_core_is_deterministic_per_seed_and_shares_nothing():
    a, ca = run(3); b, cb = run(3); c, cc = run(4)
    assert ca == cb and a.instances == b.instances and ca != cc
    assert a.rng is not b.rng


def test_core_refuses_bad_inputs_and_untried_options_get_only_curiosity():
    with pytest.raises(ValueError):
        LearningCore(profile=CoreProfile(), option_keys=('a', 'a'), rng=random.Random(0))
    with pytest.raises(ValueError):
        CoreProfile(mismatch_penalty=0.1)
    core = LearningCore(profile=CoreProfile(default_value=3.), option_keys=('x', 'y'), rng=random.Random(0))
    assert core.choose() is None            # nothing felt yet: nothing to choose on
    core.begin_opportunity(); core.note_feeling(10.)
    core.choose()
    assert core.log[-1]['values'] == {'x': 3., 'y': 3.}


def test_foresight_in_the_core_values_a_worse_then_better_sequence():
    core = LearningCore(profile=CoreProfile(foresight_steps=3, foresight_discount=0.7), option_keys=('a', 'b'),
                        rng=random.Random(0))
    core.feelings = [50., 62., 20., 18.]
    inst = Instance(50., 'a', -12., 1, 0)
    assert core.valued(inst) == pytest.approx(-12. + 0.7 * 42. + 0.49 * 2.)
