"""Synthetic instance-layout privacy counterexamples, not a human mind."""
import copy
from dataclasses import dataclass
import pickle

import numpy as np
import pytest

from individual_control import IndividualControl
from private_state import SharedPersonalState, assert_private_roots
from test_private_state import scene


class DictionaryBase:
    pass


class Hybrid(DictionaryBase):
    __slots__ = ('memory',)


class SlotBase:
    __slots__ = ('memory',)


class InheritedSlot(SlotBase):
    pass


class PrivateSlot:
    __slots__ = ('__memory',)


class ShadowedSlot(SlotBase):
    __slots__ = ('memory',)


class TupleState(tuple):
    pass


class ListState(list):
    pass


class TextState(str):
    pass


@dataclass(frozen=True)
class FrozenProfile:
    source: str


class MutableProfileChild(FrozenProfile):
    pass


@dataclass(frozen=True, slots=True)
class FrozenSlotProfile:
    source: str


class HybridChooser(DictionaryBase):
    __slots__ = ('private_history',)

    def __init__(self, history):
        self.private_history = history

    def choose(self, view):
        return None


def roots(first,second):
    return [(1,'one',first),(2,'two',second)]


@pytest.mark.parametrize('layout',['hybrid','inherited','private','shadowed'])
def test_independent_instances_cannot_hide_shared_memory_in_a_slot(layout):
    shared=[]
    if layout=='hybrid':
        first,second=Hybrid(),Hybrid()
        first.memory=second.memory=shared
    elif layout=='inherited':
        first,second=InheritedSlot(),InheritedSlot()
        first.memory=second.memory=shared
    elif layout=='private':
        first,second=PrivateSlot(),PrivateSlot()
        first._PrivateSlot__memory=second._PrivateSlot__memory=shared
    else:
        first,second=ShadowedSlot(),ShadowedSlot()
        SlotBase.memory.__set__(first,shared)
        SlotBase.memory.__set__(second,shared)
        first.memory=[]
        second.memory=[]
    with pytest.raises(SharedPersonalState):
        assert_private_roots(roots(first,second))


def test_shared_instance_dictionary_is_private_state_even_with_immutable_values():
    first,second=DictionaryBase(),DictionaryBase()
    first.last_impression='first-person-only'
    second.__dict__=first.__dict__
    with pytest.raises(SharedPersonalState):
        assert_private_roots(roots(first,second))


@pytest.mark.parametrize('factory',[TupleState,ListState,TextState])
def test_container_and_scalar_subclasses_do_not_hide_private_instance_attributes(factory):
    first,second=factory(),factory()
    first.memory=second.memory=[]
    with pytest.raises(SharedPersonalState):
        assert_private_roots(roots(first,second))


def test_undecorated_subclass_of_frozen_dataclass_can_still_be_mutable():
    shared=MutableProfileChild('synthetic')
    shared.impression='first-only'
    with pytest.raises(SharedPersonalState):
        assert_private_roots(roots(shared,shared))


def test_numpy_structured_scalar_cannot_hide_shared_object_state():
    first,second=np.zeros((),dtype=[('memory',object)]),np.zeros((),dtype=[('memory',object)])
    shared=[]
    first['memory'][()]=second['memory'][()]=shared
    with pytest.raises(SharedPersonalState):
        assert_private_roots(roots(first[()],second[()]))


def test_numpy_structured_scalar_overlapping_other_person_array_is_rejected():
    array=np.zeros(2,dtype=[('value','f8')])
    with pytest.raises(SharedPersonalState):
        assert_private_roots(roots(array,array[0]))


def test_controller_attachment_rejects_hybrid_slot_alias_before_commit():
    control=IndividualControl(scene())
    first,second=HybridChooser([]),HybridChooser([])
    second.private_history=first.private_history
    control.connect(1,first)
    before=pickle.dumps(control)
    with pytest.raises(SharedPersonalState):
        control.connect(2,second)
    assert pickle.dumps(control)==before and 2 not in control.controllers


def test_restored_controller_rejects_late_hybrid_slot_alias_before_private_view():
    control=IndividualControl(scene())
    control.connect(1,HybridChooser([]))
    control.connect(2,HybridChooser([]))
    restored=pickle.loads(pickle.dumps(control))
    restored.controllers[2].private_history=restored.controllers[1].private_history
    before=pickle.dumps(restored)
    with pytest.raises(SharedPersonalState):
        restored.view(2)
    assert pickle.dumps(restored)==before


def test_distinct_individual_instance_state_and_immutable_profiles_stay_allowed():
    profile,slot_profile=FrozenProfile('synthetic'),FrozenSlotProfile('synthetic')
    first,second=HybridChooser([]),HybridChooser([])
    for item in (first,second):
        item.profile=profile
        item.slot_profile=slot_profile
        item.private_history.append({'self':item,'state':np.zeros((),dtype=[('value','f8')])[()]})
    before=pickle.dumps((first,second))
    assert_private_roots(roots(first,second))
    assert pickle.dumps((first,second))==before


def test_duplicate_references_and_cycle_within_one_person_are_allowed():
    item=HybridChooser([])
    item.private_history.append(item)
    assert_private_roots([(1,'first',item),(1,'same-person-second-root',item)])


def test_separate_attribute_dictionaries_with_equal_values_are_allowed():
    first,second=DictionaryBase(),DictionaryBase()
    first.value=second.value='same independently held impression'
    assert first.__dict__ is not second.__dict__
    assert_private_roots(roots(first,second))


def test_uninitialized_slots_are_not_fabricated_by_inspection():
    first,second=Hybrid(),Hybrid()
    assert_private_roots(roots(first,second))
    assert not hasattr(first,'memory') and not hasattr(second,'memory')


def test_independently_copied_structured_object_state_is_allowed():
    first=np.zeros((),dtype=[('memory',object)])
    first['memory'][()]=['own impression']
    second=copy.deepcopy(first)
    assert_private_roots(roots(first[()],second[()]))
