"""Engine ownership checks for private state; no thinking or decision policy.

Inspect current object references, not saved process-local IDs. Mutable state
may be connected within one person, but cannot silently belong to two people.
Immutable profiles/content can be shared. Python callbacks remain trusted:
this does not sandbox globals, closures, external services or arbitrary code.
"""
from dataclasses import fields, is_dataclass
from fractions import Fraction
from types import MemberDescriptorType, MethodType, ModuleType

import numpy as np


class SharedPersonalState(ValueError):
    pass


def assert_private_roots(roots):
    """Pure alias/array-overlap preflight over explicitly represented roots.

No audit contents, RNG draws, memory edits or perception are produced. This
checks ownership, not whether a thinking model is empirically justified.
"""
    owners, visited, arrays = {}, set(), []

    def check_array(person, path, value):
        for other_person, other_path, other in arrays:
            if person != other_person and np.shares_memory(value, other):
                raise SharedPersonalState(f'Individuals {other_person} and {person} share private array storage at {other_path} / {path}')
        arrays.append((person, path, value))

    def visit(person, path, value):
        # Subclasses can carry writable instance attributes even when their
        # scalar/container base is immutable. Structured NumPy scalars can
        # themselves be writable views, including object-valued fields.
        if (value is None or type(value) in (str, bytes, int, float, complex, bool, Fraction, range)
                or isinstance(value, (np.dtype, type, ModuleType))):
            return
        if (isinstance(value, np.generic) and not isinstance(value, np.void)
                and not value.dtype.hasobject and type(value) is value.dtype.type):
            return
        key = (person, id(value))
        if key in visited:
            return
        visited.add(key)
        if isinstance(value, MethodType):
            visit(person, path+'.bound-owner', value.__self__)
            return
        # An undecorated subclass inherits dataclass metadata but can acquire
        # ordinary writable attributes. Only an explicitly frozen class gets
        # the immutable-profile exception.
        parameters = type(value).__dict__.get('__dataclass_params__')
        frozen = is_dataclass(value) and parameters is not None and parameters.frozen
        immutable_container = type(value) in (tuple, frozenset)
        if not frozen and not immutable_container:
            previous = owners.get(id(value))
            if previous is not None and previous[0] != person:
                raise SharedPersonalState(f'Individuals {previous[0]} and {person} share mutable private state at {previous[1]} / {path}')
            owners[id(value)] = (person, path)
        if isinstance(value, np.ndarray):
            check_array(person, path, value)
            if value.dtype.hasobject:
                for i, item in enumerate(value.flat):
                    visit(person, f'{path}.item[{i}]', item)
        elif isinstance(value, np.void):
            # asarray preserves the record's backing storage for overlap
            # checking; copying it would conceal an alias to another array.
            check_array(person, path+'.record-view', np.asarray(value))
            if value.dtype.hasobject:
                for name in value.dtype.names or ():
                    visit(person, path+'.field['+name+']', value[name])
        elif isinstance(value, np.random.Generator):
            visit(person, path+'.bit-generator', value.bit_generator)
        elif isinstance(value, dict):
            for i, (k, item) in enumerate(value.items()):
                visit(person, f'{path}.key[{i}]', k)
                visit(person, f'{path}.value[{i}]', item)
        elif isinstance(value, (list, tuple, set, frozenset)):
            for i, item in enumerate(value):
                visit(person, f'{path}.item[{i}]', item)
        if hasattr(value, '__dict__'):
            if frozen:
                for name, item in vars(value).items():
                    visit(person, path+'.'+name, item)
            else:
                # The storage dictionary can itself be shared even when all
                # present attribute values are immutable.
                visit(person, path+'.__dict__', vars(value))
        if is_dataclass(value):
            for field in fields(value):
                visit(person, path+'.'+field.name, getattr(value, field.name))
        # Slots and __dict__ can coexist. Inspect each declaring descriptor,
        # including private-name mangling and shadowed inherited slots, without
        # invoking an unrelated property or fabricating an unset slot value.
        for cls in type(value).__mro__:
            slots = cls.__dict__.get('__slots__', ())
            for name in (slots,) if isinstance(slots, str) else slots:
                if name in ('__dict__', '__weakref__'):
                    continue
                stem = cls.__name__.lstrip('_')
                actual = '_'+stem+name if stem and name.startswith('__') and not name.endswith('__') else name
                descriptor = cls.__dict__.get(actual)
                if isinstance(descriptor, MemberDescriptorType):
                    try:
                        item = descriptor.__get__(value, type(value))
                    except AttributeError:
                        continue
                    visit(person, path+'.'+cls.__name__+'.'+actual, item)

    for person, path, value in roots:
        if type(person) is not int or not isinstance(path, str):
            raise ValueError('Private roots require individual owners and engine labels')
        visit(person, path, value)


def check_session_private_state(session, *, extra=()):
    roots = []
    for name in ('people', 'sleep_processes', 'motor_states', 'memory_processes', 'learned_contexts',
                 'working_stores', 'load_senses', 'comparison_processes', 'intake_bodies', 'gastric_boluses', 'body_masses', 'native_water',
                 'thermal_bodies', 'thermal_senses', 'energy_bodies', 'hunger_senses', 'social_states', 'water_bodies',
                 'ingestions', 'motions', 'jobs'):
        roots.extend((person, name, state) for person, state in getattr(session, name, {}).items())
    assert_private_roots((*roots, *extra))
