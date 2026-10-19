"""Conditional source algebra/domain checks, not human calibration."""
from dataclasses import FrozenInstanceError,replace
from fractions import Fraction
import itertools
import math
import pickle
import random

import pytest

from overall_thermal_response import (LocalThermalVote,LocalThermalFrame,
    OverallThermalUnavailable,SITES,SPACE,SOURCE,high_same_sign_sensation)


def frame(changes=None,*,baseline=1.,person=1,time=10.):
    values=dict.fromkeys(SITES,baseline);values.update(changes or {})
    votes=tuple(LocalThermalVote(person,time,site,value,'explicit-report:'+site,SPACE) for site,value in values.items())
    return LocalThermalFrame(person,time,votes,'explicit-full19-site-basis',
        'synthetic-reported-values','Software fixture only; not generated human feelings')


@pytest.mark.parametrize('sign,expected',[(1,3.),(-1,-2.76)])
def test_original_equations_independent_exact_weighted_result(sign,expected):
    source=frame({'head':sign*4.,'face':sign*3.,'back':sign*2.},baseline=sign*1.)
    saved=pickle.dumps(source);result=high_same_sign_sensation(source)
    assert result.prediction==expected and result.source_ref==SOURCE
    assert result.person==1 and result.at_seconds==10. and pickle.dumps(source)==saved
    with pytest.raises(FrozenInstanceError):result.prediction=0


@pytest.mark.parametrize('family',['hand','foot'])
@pytest.mark.parametrize('sign',[1,-1])
def test_both_hands_or_feet_cannot_be_counted_as_two_extremes(family,sign):
    source=frame({'left-'+family:sign*4.,'right-'+family:sign*3.8,
                  'head':sign*3.,'face':sign*2.5},baseline=sign*1.)
    weights=(Fraction(1,2),Fraction(1,2)) if sign>0 else (Fraction(38,100),Fraction(62,100))
    assert high_same_sign_sensation(source).prediction==float(weights[0]*Fraction(sign*4.)+weights[1]*Fraction(sign*2.5))


@pytest.mark.parametrize('family',['upper-arm','lower-arm','thigh','lower-leg'])
def test_other_paired_sites_are_not_silently_collapsed(family):
    source=frame({'left-'+family:4.,'right-'+family:3.8,'head':3.})
    assert high_same_sign_sensation(source).prediction==3.5


@pytest.mark.parametrize('sign',[1,-1])
def test_exact_third_extreme_boundary_is_included(sign):
    source=frame({'head':sign*3.,'face':sign*2.5,'back':sign*2.},baseline=sign*.5)
    assert abs(high_same_sign_sensation(source).prediction)>=2
    changed=dict(head=sign*3.,face=sign*2.5,back=sign*math.nextafter(2.,0.))
    with pytest.raises(OverallThermalUnavailable):high_same_sign_sensation(frame(changed,baseline=sign*.5))


@pytest.mark.parametrize('baseline',[0.,.1,-.1,1.,-1.])
def test_neutral_gradual_or_missing_high_condition_has_no_fake_prediction(baseline):
    source=frame(baseline=baseline)
    with pytest.raises(OverallThermalUnavailable):high_same_sign_sensation(source)


@pytest.mark.parametrize('opposite',[0.,-.01,-1.,-3.])
def test_any_neutral_or_opposite_site_stays_outside_the_restricted_branch(opposite):
    source=frame({'head':4.,'face':3.,'back':2.,'left-hand':opposite})
    with pytest.raises(OverallThermalUnavailable):high_same_sign_sensation(source)


@pytest.mark.parametrize('count',[0,1,2,18])
def test_incomplete_body_cannot_be_filled_from_two_site_fixture(count):
    source=frame()
    with pytest.raises(OverallThermalUnavailable):replace(source,votes=source.votes[:count])


def test_duplicate_site_cannot_replace_missing_site():
    source=frame()
    with pytest.raises(OverallThermalUnavailable):replace(source,votes=(source.votes[0],)*19)


@pytest.mark.parametrize('fault',['owner','time','space','unknown-site','bool-owner','nan','infinite','outside-scale'])
def test_bad_reports_cannot_supply_phantom_body_input(fault):
    source=frame();vote=source.votes[0]
    changes={'owner':dict(person=2),'time':dict(at_seconds=9.),'space':dict(coordinate_space='body-temperature-celsius'),
        'unknown-site':dict(site='trunk'),'bool-owner':dict(person=True),'nan':dict(prediction=float('nan')),
        'infinite':dict(prediction=float('inf')),'outside-scale':dict(prediction=4.01)}[fault]
    with pytest.raises(ValueError):replace(source,votes=(replace(vote,**changes),*source.votes[1:]))


def test_permutation_and_checkpoint_do_not_change_prediction_or_group_count():
    source=frame({'left-hand':4.,'right-hand':3.9,'head':3.,'face':2.5})
    expected=high_same_sign_sensation(source)
    values=list(source.votes)
    for seed in range(12):
        random.Random(seed).shuffle(values)
        assert high_same_sign_sensation(replace(source,votes=tuple(values)))==expected
    restored=pickle.loads(pickle.dumps(source))
    assert high_same_sign_sensation(restored)==expected


def test_reading_the_same_frame_produces_no_context_memory_or_assigned_intent():
    source=frame({'head':4.,'face':3.,'back':2.})
    before=pickle.dumps(source)
    for _ in range(4):
        result=high_same_sign_sensation(source)
        assert set(result.__dataclass_fields__)=={'person','at_seconds','prediction','measurement_basis_ref','source_ref','applicability'}
    assert pickle.dumps(source)==before


def test_an_unrepresentable_integer_report_time_cannot_disguise_an_old_vote_as_current():
    source=frame(time=float(2**60))
    # The following integer is one second later, but rounds to the same float.
    with pytest.raises(ValueError):
        replace(source,votes=(replace(source.votes[0],at_seconds=2**60+1),*source.votes[1:]))


@pytest.mark.parametrize('bad_time',[True,-1.,float('nan'),float('inf'),10**10000,'10'],
    ids=['bool','negative','nan','infinite','huge-int','string'])
def test_bad_timestamps_are_not_normalized_into_current_reports(bad_time):
    with pytest.raises(ValueError):replace(frame().votes[0],at_seconds=bad_time)
