"""Connect selected work, finite materials, personal traces and the existing land.

Physical-integration diagnostic only. There is no chooser, sensory model,
metabolism, recipe award or new people mode here. Profiles/rates require an
explicit reference and have NO defaults. A reference is not empirical proof.
The current land's daily ecology and cell-sized resource abstraction remain.
"""
import dataclasses
from dataclasses import dataclass, field
from fractions import Fraction
import math

import numpy as np

from action_execution import Action, ElapsedClockUnavailable
from personal_experience import IndividualActions
from simulation_mode import NATURE
from material_composition import MaterialComposition
from plant_matter import PlantPartIdentity, PlantMatter, PlantMassStock, PlantMatterUnavailable, event_at

DAY_SECONDS = 86400.


def positive(value):
    value = float(value)
    if not math.isfinite(value) or value <= 0:
        raise ValueError("A positive finite physical quantity is required")
    return value


def nonnegative(value):
    value = float(value)
    if not math.isfinite(value) or value < 0:
        raise ValueError("A nonnegative finite quantity is required")
    return value


def reference(value):
    if not isinstance(value, str) or not value.strip():
        raise ValueError("A physical parameter needs an explicit source reference")
    return value


@dataclass(frozen=True)
class Material:
    key: str
    unit: str
    mass_kg_per_unit: float
    source_ref: str
    composition: MaterialComposition | None = None
    plant_part: PlantPartIdentity | None = None

    def __post_init__(self):
        for value in (self.key, self.unit, self.source_ref):
            reference(value)
        object.__setattr__(self, "mass_kg_per_unit", positive(self.mass_kg_per_unit))
        if self.composition is not None and type(self.composition) is not MaterialComposition:
            raise ValueError('A separately sourced wet-mass composition is required')
        if self.plant_part is not None and type(self.plant_part) is not PlantPartIdentity:
            raise ValueError('A separately sourced plant-part identity is required')


@dataclass(frozen=True)
class CollectionRate:
    units_per_second: float
    source_ref: str

    def __post_init__(self):
        object.__setattr__(self, "units_per_second", positive(self.units_per_second))
        reference(self.source_ref)


class LandStock:
    """An existing plant/fuel cell, never an invented stock or an animal kill.

Actual removals are read back from the array. Floating-point rounding may
not create carried material, overdraw a source or exceed requested removal.
"""

    def __init__(self, world, field_name, cell, material):
        if field_name not in ("forage", "wood"):
            raise ValueError("Animals/fish require their own encounter and removal processes")
        array = getattr(world, field_name)
        if array.ndim != 2 or array.dtype.kind != "f":
            raise ValueError("A two-dimensional floating-point source is required")
        self.world, self.field_name = world, field_name
        self.cell, self.material = tuple(cell), material
        r, c = self.cell
        if not (0 <= r < array.shape[0] and 0 <= c < array.shape[1]):
            raise ValueError("Source is outside the represented land")
        self.quantity  # validate without changing it

    @property
    def quantity(self):
        return nonnegative(getattr(self.world, self.field_name)[self.cell])

    def _remaining_after(self, requested):
        requested = nonnegative(requested)
        array = getattr(self.world, self.field_name)
        before = self.quantity
        desired = array.dtype.type(max(0., before - requested))
        if before - float(desired) > requested:
            desired = np.nextafter(desired, array.dtype.type(before))
        return desired

    def preview_debit(self, requested):
        """Pure numerical preview for joint physical preflight, not perception."""
        return self.quantity - float(self._remaining_after(requested))

    def debit(self, requested):
        desired = self._remaining_after(requested)
        array = getattr(self.world, self.field_name)
        before = self.quantity
        array[self.cell] = desired
        return before - self.quantity


@dataclass
class EmbodiedPerson:
    actions: IndividualActions
    cell: tuple
    carrying_capacity_kg: float
    body_source_ref: str
    # Empty means empty: registration grants neither food nor tools.
    inventory: dict = field(default_factory=dict)
    materials: dict = field(default_factory=dict)

    @property
    def load_kg(self):
        return math.fsum(amount * self.materials[key].mass_kg_per_unit
                         for key, amount in self.inventory.items())

    @property
    def load_exact_kg(self):
        """Represented physical mass; never a fact passed to a person's mind."""
        total = Fraction(0)
        for key, amount in self.inventory.items():
            if Fraction(amount) < 0:
                raise CarriedMassModelUnavailable('A represented carried quantity is negative')
            total += Fraction(amount)*Fraction(self.materials[key].mass_kg_per_unit)
        return total


@dataclass(frozen=True)
class Collection:
    source_key: str
    rate: CollectionRate
    choice_ref: str


class MotorUnavailable(RuntimeError):
    pass


class ConsciousInputUnavailable(RuntimeError):
    pass


class CarriedMassModelUnavailable(RuntimeError):
    """The represented cargo/profile is outside this physical diagnostic."""
    pass


def _dq(kg):
    """Quantise a water amount to a microlitre (mind-loop v1)."""
    return Fraction(max(0, int(round(float(kg) * 10 ** 6))), 10 ** 6)


class EmbodiedSession:
    """One shared elapsed timeline, with individual selected actions.

The old band-day dispatcher is never called. Finite stock competition is
resolved simultaneously from performed physical rates, not actor ordering.
Positions are cell contacts for this limited adapter; movement/vision are
not implicitly supplied. Resource outcomes are audit events, not beliefs.
"""

    def __init__(self, nature):
        if nature.mode != NATURE or nature.people or nature.bands or nature.travellers:
            raise ValueError("A people-free nature simulation is required")
        self.nature = nature
        self.now_seconds = nature.day * DAY_SECONDS
        self.people, self.sources, self.jobs = {}, {}, {}
        self.outcomes = []
        self.sleep_processes = {}
        self.motor_states, self.motions = {}, {}
        self.utterances = {}        # mind-loop v1 (Claude): person -> what is being said, delivered when the saying ends
        self._heard_counts = {}
        self.gifts = {}             # mind-loop v1 (Claude): person -> a handing-over in progress, done when it ends
        self.social_states = {}     # mind-loop v1 (Claude): person -> felt want for company (social_craving.py)
        self.water_bodies = {}      # mind-loop v1 (Claude): person -> conserved water account (water_body.py)
        self.drinks = {}            # person -> a drinking act in progress
        self._drowsy_flags = {}     # person -> drowsiness already announced this waking period
        self._drowsy_counts = {}
        self._received_counts = {}
        self.memory_processes = {}
        self._memory_drivers = {}
        self.learned_contexts, self._learned_context_bindings = {}, {}
        self.working_stores = {}
        self.comparison_processes = {}
        self.load_senses = {}
        self.load_signal_physics = None
        self.intake_bodies, self.ingestions = {}, {}
        self.gastric_boluses = {}
        self.body_masses = {}
        self.native_water = {}
        self.thermal_environment = None
        self.thermal_bodies, self.thermal_senses = {}, {}
        self.thermal_trajectories = {}
        self._thermal_actor_bindings, self._thermal_motion_bindings = {}, {}
        self.energy_bodies, self.hunger_senses = {}, {}
        self.wake_thresholds = {}   # person -> (lower Process-S level at which the body wakes, source_ref)
        self.sight_senses = {}

    # Mind-loop v1 (Claude, Oct 2026): the full object-graph ownership walk
    # costs 91% of run time and grows with history. 'every-step' keeps Codex's
    # behaviour exactly. 'checkpoints' runs the cheap clock/link checks every
    # step and the full walk only on audit_private_state() (called at
    # checkpoints and by tests). Neither mode changes any simulated result.
    private_state_mode = 'every-step'

    def __getstate__(self):
        # the motion-check memo is a pure cache (rebuilt on demand); it is no part of a checkpoint
        state = dict(self.__dict__)
        state.pop('_motion_checked', None)
        state.pop('_terrain_cache', None)
        return state

    def check_private_state(self, *, extra=(), force=False):
        from private_state import check_session_private_state
        self._check_shared_time()
        self._check_memory_driver_links()
        self._check_learned_contexts()
        self._check_body_masses()
        self._check_native_water()
        self._check_thermal_connections()
        if force or getattr(self, 'private_state_mode', 'every-step') == 'every-step':
            check_session_private_state(self, extra=extra)

    def audit_private_state(self, *, extra=()):
        """The full ownership walk, regardless of mode."""
        self.check_private_state(extra=extra, force=True)

    def _check_shared_time(self):
        """Public boundaries require one timeline before input or work commits.

        Internal interval commits advance their components in sequence without
        calling this boundary until the complete session clock is advanced.
        Static measurement/origin times and performed durations are excluded.
        """
        for entry in self.people.values():
            if entry.actions.clock.now_seconds != self.now_seconds:
                raise RuntimeError('Individual action and world clocks are out of sync at the private/action boundary')
            entry.actions.clock.check_state()
        for name, label in (
                ('sleep_processes', 'Bodily'), ('memory_processes', 'Cued-memory'),
                ('working_stores', 'Working-store'), ('load_senses', 'Load-sense'),
                ('gastric_boluses', 'Gastric'), ('comparison_processes', 'Comparison'),
                ('native_water', 'Native-water'), ('thermal_bodies', 'Thermal-body'),
                ('thermal_senses', 'Thermal-sense'), ('energy_bodies', 'Energy-body'), ('hunger_senses', 'Hunger-sense')):
            for process in getattr(self, name, {}).values():
                if process.now_seconds != self.now_seconds:
                    raise RuntimeError(f'{label} and world clocks are out of sync at the private/action boundary')

    def _check_body_masses(self):
        from body_mass import BodyMass, BodyMassUnavailable
        for person, account in getattr(self, 'body_masses', {}).items():
            if type(account) is not BodyMass or account.person != person or person not in self.people:
                raise BodyMassUnavailable('The represented body-mass account lost its individual owner')
            account.check_body(self.intake_bodies.get(person))

    def attach_body_mass(self, person, account):
        from body_mass import BodyMass
        if (person not in self.people or person in getattr(self, 'body_masses', {})
                or type(account) is not BodyMass or account.person != person
                or account.initialization.at_seconds != self.now_seconds):
            raise ValueError('A known individual needs one explicit current initial body measurement')
        account.check_body(self.intake_bodies.get(person))
        self.check_private_state(force=True, extra=((person, 'body-mass', account),))
        if not hasattr(self, 'body_masses'):
            self.body_masses = {}  # no account was invented for an older checkpoint
        self.body_masses[person] = account

    def _check_native_water(self):
        processes = getattr(self, 'native_water', {})
        if not processes:
            return
        from native_water import NativeWaterExchange, NativeWaterUnavailable
        for person, process in processes.items():
            if type(process) is not NativeWaterExchange or person not in self.people or process.person != person:
                raise NativeWaterUnavailable('The native-water process lost its individual owner')
            process.check_body(getattr(self, 'body_masses', {}).get(person))
            if process.now_seconds != self.now_seconds:
                raise NativeWaterUnavailable('Native-water and world clocks are out of sync at the private/action boundary')

    def attach_native_water(self, person, process):
        from native_water import NativeWaterExchange, NativeWaterUnavailable
        if person in getattr(self, 'thermal_bodies', {}):
            raise NativeWaterUnavailable('Joint changing-temperature/native-water transport is not connected; the isothermal process cannot silently coexist with a thermal body')
        if (person not in self.people or person in getattr(self, 'native_water', {})
                or type(process) is not NativeWaterExchange or process.person != person
                or process.now_seconds != self.now_seconds or process.origin_seconds != self.now_seconds):
            raise ValueError('One explicitly initialized native-water process needs the actual owner and current clock')
        process.check_body(getattr(self, 'body_masses', {}).get(person))
        process.check_interval(self.now_seconds)
        self.check_private_state(force=True, extra=((person, 'native-water', process),))
        if not hasattr(self, 'native_water'):
            self.native_water = {}  # older checkpoints receive no invented water
        self.native_water[person] = process

    def _check_thermal_registry_group(self, *, attaching=False):
        """Reject incomplete restored spatial maps before any installation.

        All three absent is the supported older no-spatial-history state.
        Partial groups are not a request to invent missing checkpoint maps.
        """
        names = ('thermal_trajectories', '_thermal_actor_bindings', '_thermal_motion_bindings')
        present = tuple(hasattr(self, name) for name in names)
        if not any(present) and not attaching:
            return
        base = tuple(getattr(self, name) for name in ('thermal_bodies', 'thermal_senses')
                     if hasattr(self, name))
        invalid = (any(type(value) is not dict for value in base)
                   or len({id(value) for value in base}) != len(base))
        if any(present):
            values = tuple(getattr(self, name, None) for name in names)
            invalid = (invalid or not all(present) or any(type(value) is not dict for value in values)
                       or len({id(value) for value in values}) != len(values)
                       or any(value is other for value in values for other in base))
        if invalid:
            from thermal_body import ThermalModelUnavailable
            raise ThermalModelUnavailable('Thermal registries require a complete distinct plain-dictionary spatial group; partial or aliased restored maps need explicit migration')

    def _check_thermal_connections(self):
        self._check_thermal_registry_group()
        bodies, senses = getattr(self, 'thermal_bodies', {}), getattr(self, 'thermal_senses', {})
        if (not bodies and not senses and not getattr(self, 'thermal_trajectories', {})
                and not getattr(self, '_thermal_actor_bindings', {})
                and not getattr(self, '_thermal_motion_bindings', {})):
            return
        from thermal_body import ThermalBody, ThermalModelUnavailable
        from thermal_sensation import ThermalSense
        spatial = {person for person, body in bodies.items() if getattr(body, 'trajectory', None) is not None}
        if (set(getattr(self, 'thermal_trajectories', {})) != spatial
                or set(getattr(self, '_thermal_actor_bindings', {})) != spatial
                or not set(getattr(self, '_thermal_motion_bindings', {})) <= spatial):
            raise ThermalModelUnavailable('Spatial body/path/actor registries lost their original ownership links')
        for person, body in bodies.items():
            if (type(body) is not ThermalBody or person not in self.people or body.person != person
                    or body.environment is not getattr(self, 'thermal_environment', None)
                    or person in getattr(self, 'native_water', {})):
                raise ThermalModelUnavailable('Thermal body ownership, shared physical boundary or supported joint model changed')
            body.check_body(getattr(self, 'body_masses', {}).get(person))
            if person in spatial:
                self._check_spatial_thermal_actor(person, body)
        for person, sense in senses.items():
            if type(sense) is not ThermalSense or sense.person != person or person not in bodies:
                raise ThermalModelUnavailable('A separately owned thermal receiver needs its actual connected body')
            sense.check_physical_snapshot(self._thermal_snapshot(person, bodies[person].check_interval(self.now_seconds)))

    def attach_thermal_environment(self, environment):
        """Explicit immutable physical boundary; no air/skin/radiant inference."""
        from thermal_body import ThermalEnvironment, ThermalModelUnavailable
        from affine_thermal_scene import AffineThermalScene
        if type(environment) not in (ThermalEnvironment, AffineThermalScene):
            raise ValueError('Supply an explicit thermal environment and applicability')
        self.check_private_state()
        current = getattr(self, 'thermal_environment', None)
        if current is not None and current is not environment:
            raise ThermalModelUnavailable('Changing thermal exposure needs a represented boundary episode; no silent reset is supported')
        self.thermal_environment = environment

    def attach_thermal_body(self, person, body):
        from thermal_body import ThermalBody, ThermalModelUnavailable
        self._check_thermal_registry_group(attaching=True)
        if (person not in self.people or person in getattr(self, 'thermal_bodies', {})
                or type(body) is not ThermalBody or body.person != person
                or body.now_seconds != self.now_seconds or body.origin_seconds != self.now_seconds):
            raise ValueError('One owned explicitly initialized thermal body needs the current shared clock')
        if body.environment is not getattr(self, 'thermal_environment', None):
            raise ThermalModelUnavailable('Attach the explicit shared thermal boundary before its body')
        if person in getattr(self, 'native_water', {}):
            raise ThermalModelUnavailable('Changing-temperature/native-water transport is not connected; no contradictory isothermal coupling is supplied')
        body.check_body(getattr(self, 'body_masses', {}).get(person))
        body.check_interval(self.now_seconds)
        path = getattr(body, 'trajectory', None)
        binding = None
        if path is not None:
            from performed_trajectory import OwnedTrajectory, Pose, StationaryEpoch
            entry, motor = self.people[person], self.motor_states.get(person)
            if (type(path) is not OwnedTrajectory or motor is None or entry.actions.clock.action is not None
                    or person in self.motions or path.person != person
                    or path.origin_seconds != Fraction(self.now_seconds)
                    or path.committed_until_seconds != Fraction(self.now_seconds)
                    or len(path.epochs) != 1 or type(path.epochs[0]) is not StationaryEpoch
                    or path.epochs[0].transition_kind != 'origin'
                    or path.origin_pose != Pose(motor.x_m, motor.z_m, motor.heading_radians)
                    or entry.cell != self.nature.world.cell_of(motor.x_m, motor.z_m)):
                raise ThermalModelUnavailable('Initialize spatial heat from the actual idle motor pose at its original body time; no prior path is fabricated')
            binding = (body, entry, entry.actions, entry.actions.clock, motor, motor.profile,
                       self._thermal_profile_signature(motor.profile))
        self.check_private_state(force=True, extra=((person, 'thermal-body', body),))
        if not hasattr(self, 'thermal_bodies'):
            self.thermal_bodies = {}
        self.thermal_bodies[person] = body
        if path is not None:
            if not hasattr(self, 'thermal_trajectories'):
                self.thermal_trajectories = {}
                self._thermal_actor_bindings, self._thermal_motion_bindings = {}, {}
            self.thermal_trajectories[person] = path
            self._thermal_actor_bindings[person] = binding

    @staticmethod
    def _thermal_profile_signature(profile):
        return (profile.horizontal_speed_m_s, profile.turning_radians_s,
                profile.max_path_grade, profile.max_load_kg, profile.source_ref, profile.applicability)

    @classmethod
    def _thermal_motion_signature(cls, motion):
        return (motion.key, motion.choice_ref, motion.start_x_m, motion.start_z_m,
                motion.start_heading_radians, motion.distance_m, motion.angle_radians,
                motion.duration_seconds, cls._thermal_profile_signature(motion.profile))

    def _check_spatial_thermal_actor(self, person, body):
        """Actual actor/path linkage, never a private map or memory input."""
        from thermal_body import ThermalModelUnavailable
        from performed_trajectory import OwnedTrajectory, Pose, MotionEpoch, StationaryEpoch
        from ground_motion import Motion
        path = getattr(self, 'thermal_trajectories', {}).get(person)
        entry, motor = self.people[person], self.motor_states.get(person)
        binding = getattr(self, '_thermal_actor_bindings', {}).get(person)
        if (type(path) is not OwnedTrajectory or path is not body.trajectory or path.person != person
                or path.origin_seconds != Fraction(body.origin_seconds)
                or path.committed_until_seconds != Fraction(self.now_seconds)
                or motor is None or type(binding) is not tuple or len(binding) != 7
                or any(a is not b for a, b in zip(binding[:5], (body, entry, entry.actions, entry.actions.clock, motor)))
                or motor.profile is not binding[5]
                or self._thermal_profile_signature(motor.profile) != binding[6]
                or path.pose_at(Fraction(self.now_seconds)) != Pose(motor.x_m, motor.z_m, motor.heading_radians)
                or entry.cell != self.nature.world.cell_of(motor.x_m, motor.z_m)):
            raise ThermalModelUnavailable('Spatial heat lost its original actor/motor/path identity, performed horizon or actual pose')
        motion, clock, tail = self.motions.get(person), entry.actions.clock, path.epochs[-1]
        retained = getattr(self, '_thermal_motion_bindings', {}).get(person)
        if motion is None:
            if (retained is not None or type(tail) is not StationaryEpoch or tail.paused_motion is not None
                    or (clock.action is not None and clock.action.key in ('walk-forward', 'turn'))):
                raise ThermalModelUnavailable('Spatial path has no matching actual stationary motor state')
            return
        if (type(motion) is not Motion or type(retained) is not tuple or len(retained) != 2
                or retained[0] is not motion or retained[1] != self._thermal_motion_signature(motion)
                or motion.profile is not motor.profile or clock.action is None
                or clock.action.key != motion.key or clock.action.choice_ref != motion.choice_ref
                or clock.action.duration_seconds != motion.duration_seconds
                or clock.action.process_ref != motion.profile.source_ref):
            raise ThermalModelUnavailable('Spatial trajectory lost the actual selected Motion identity or conditional law')
        if clock.paused:
            if (type(tail) is not StationaryEpoch or tail.paused_motion is None
                    or tail.paused_motion.motion != motion
                    or tail.paused_motion.performed_seconds != clock.performed_exact_seconds):
                raise ThermalModelUnavailable('Paused spatial path does not retain actual unfinished work')
        elif (type(tail) is not MotionEpoch or tail.motion != motion
                or tail.performed_at(Fraction(self.now_seconds)) != clock.performed_exact_seconds
                or tail.completion_at_seconds != Fraction(clock.completion_time)
                or tail.completion_rounding_seconds != clock.completion_rounding_seconds_exact):
            raise ThermalModelUnavailable('Running spatial path differs from canonical actual motion time')

    def _thermal_transition_ref(self, person, kind, path, motion):
        # This ordinal counts actual physical transitions, never observer cuts
        # or diagnostic progress records. The selected attempt remains stable.
        return f'thermal-path:{person}:{motion.choice_ref}:{kind}:{len(path.epochs)}'

    def _plan_thermal_transition(self, person, kind, *, motion=None):
        path = getattr(self, 'thermal_trajectories', {}).get(person)
        if path is None or (kind != 'start' and person not in self.motions):
            return None
        motion = self.motions[person] if motion is None else motion
        ref = self._thermal_transition_ref(person, kind, path, motion)
        candidate = (path.start_motion(motion, transition_ref=ref) if kind == 'start'
                     else getattr(path, kind)(transition_ref=ref))
        self.thermal_bodies[person].check_interval(self.now_seconds, trajectory=candidate)
        return candidate

    def _commit_thermal_transition(self, person, candidate):
        if candidate is not None:
            body = self.thermal_bodies[person]
            body.replace_trajectory(candidate)
            self.thermal_trajectories[person] = body.trajectory

    def check_thermal_transition(self, person, kind):
        """Pure all-intent preflight; never return backend path information."""
        if kind not in ('pause', 'resume', 'abandon'):
            raise ValueError('Only an explicit existing motion transition can be preflighted')
        self.check_private_state()
        self._plan_thermal_transition(person, kind)

    def _preview_thermal_trajectories(self, end, progress_plans):
        """Pure future physical prefixes from actual canonical work only."""
        from performed_trajectory import Pose
        from thermal_body import ThermalModelUnavailable
        candidates = {}
        for person, path in getattr(self, 'thermal_trajectories', {}).items():
            candidate = path.commit_through(end)
            motion, progress = self.motions.get(person), progress_plans[person]
            if motion is not None and progress is not None:
                if (progress.total_performed_exact_seconds != path.epochs[-1].performed_at(Fraction(end))
                        or candidate.pose_at(Fraction(end)) != Pose(*motion.pose(progress.total_performed_seconds))):
                    raise ThermalModelUnavailable('Prospective thermal path differs from actual canonical performed work')
                if progress.completed:
                    candidate = candidate.complete(transition_ref=self._thermal_transition_ref(
                        person, 'completion', candidate, motion))
            candidates[person] = candidate
        return candidates

    def _thermal_snapshot(self, person, state):
        sense = self.thermal_senses[person]
        return state.snapshot(sense.profile.site, mean_skin_weights=sense.mean_skin_weights,
                              measurement_basis_ref=sense.profile.measurement_basis_ref)

    def attach_thermal_sense(self, person, sense):
        from thermal_body import ThermalModelUnavailable
        from thermal_sensation import ThermalSense
        if (person not in self.people or person in getattr(self, 'thermal_senses', {})
                or type(sense) is not ThermalSense or sense.person != person
                or sense.now_seconds != self.now_seconds or sense.pending is not None):
            raise ValueError('One separately owned thermal receiver must be attached before selected attention')
        body = getattr(self, 'thermal_bodies', {}).get(person)
        if body is None:
            raise ThermalModelUnavailable('A thermal receiver needs its actual connected physical body')
        state = body.check_interval(self.now_seconds)
        snapshot = state.snapshot(sense.profile.site, mean_skin_weights=sense.mean_skin_weights,
                                  measurement_basis_ref=sense.profile.measurement_basis_ref)
        sense.check_physical_snapshot(snapshot)
        self.check_private_state(force=True, extra=((person, 'thermal-sense', sense),))
        if not hasattr(self, 'thermal_senses'):
            self.thermal_senses = {}
        self.thermal_senses[person] = sense

    def awake_thermal_sense(self, person):
        self.check_private_state()
        from thermal_body import ThermalModelUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable('Awake thermal attention cannot run during actual sleep')
        if person not in getattr(self, 'thermal_senses', {}):
            raise ThermalModelUnavailable('This individual thermal receiver is not connected')
        return self.thermal_senses[person]

    def represented_body_mass_kg(self, person):
        from body_mass import BodyMassUnavailable
        self.check_private_state()
        account = getattr(self, 'body_masses', {}).get(person)
        if account is None:
            raise BodyMassUnavailable('This individual body-mass account is not connected; no default weight is supplied')
        return account.mass_exact_kg

    def represented_moving_mass_kg(self, person):
        return self.represented_body_mass_kg(person) + self.people[person].load_exact_kg

    def attach_gastric_bolus(self, person, process):
        from gastric_liquid import GastricLiquidBolus
        from gastric_inflow import GastricLiquidFlow
        if person not in self.people or person in self.gastric_boluses:
            raise ValueError('A known individual without an existing gastric process is required')
        if (type(process) not in (GastricLiquidBolus, GastricLiquidFlow) or process.person != person
                or process.body is not self.intake_bodies.get(person)
                or process.now_seconds != self.now_seconds or person in self.ingestions):
            raise ValueError('Actual body ownership, an initial bolus and the shared elapsed clock must agree')
        if any(process is other or process.body is other.body for other in self.gastric_boluses.values()):
            raise ValueError('Individuals cannot share gastric material or a bodily process')
        process.check_interval(self.now_seconds)
        self.check_private_state(force=True, extra=((person, 'gastric', process),))
        self.gastric_boluses[person] = process

    def attach_intake_body(self, person, body):
        from oral_intake import SwallowedMatter
        if person not in self.people or person in self.intake_bodies:
            raise ValueError('A known individual without an existing intake compartment is required')
        if type(body) is not SwallowedMatter or body.person != person:
            raise ValueError('A separately owned swallowed-matter compartment is required')
        if any(body is other or body._units is other._units or body._materials is other._materials
               for other in self.intake_bodies.values()):
            raise ValueError('Individuals cannot share body-side swallowed material')
        self.check_private_state(force=True, extra=((person, 'swallowed-matter', body),))
        self.intake_bodies[person] = body

    def prepare_ingestion(self, person, material_key, *, profile, duration_seconds, choice_ref, basis=()):
        self.check_private_state()
        from oral_intake import Ingestion
        self.check_motor_available(person)
        if person not in self.intake_bodies:
            raise ValueError('No body-side ingestion process is connected')
        entry = self.people[person]
        if material_key not in entry.materials:
            raise ValueError('The selected carried material has no represented physical properties')
        if person in self.gastric_boluses:
            from gastric_inflow import GastricLiquidFlow
            from gastric_liquid import GastricModelUnavailable
            process = self.gastric_boluses[person]
            if type(process) is not GastricLiquidFlow:
                raise GastricModelUnavailable('Further ingestion needs a supported inflow/mixed-content model; this fixed bolus cannot silently reset or omit new material')
            process.check_ingestion_material(entry.materials[material_key])
        job = Ingestion.start(entry.materials[material_key], profile, choice_ref, entry.inventory.get(material_key, 0.))
        action = Action(person, 'ingest-carried', duration_seconds, choice_ref, profile.source_ref)
        entry.actions.check_selection(action, basis=basis)
        job.depletion_at(self.now_seconds)
        return job, action

    def start_ingestion(self, person, material_key, *, profile, duration_seconds, choice_ref, basis=()):
        job, action = self.prepare_ingestion(person, material_key, profile=profile,
            duration_seconds=duration_seconds, choice_ref=choice_ref, basis=basis)
        self.people[person].actions.select(action, basis=basis)
        self.ingestions[person] = job

    def attach_load_sense(self, person, process):
        from load_sensation import LoadSense
        if person not in self.people or person in self.load_senses:
            raise ValueError("A known individual without an existing load receiver is required")
        if not isinstance(process, LoadSense) or process.person != person or process.now_seconds != self.now_seconds:
            raise ValueError("Private sensory ownership and elapsed clocks must agree")
        if process.pending is not None:
            raise ValueError("Attach the receiver before starting an attended window")
        if any(process is other or process.rng is other.rng
               for other in (*self.memory_processes.values(), *self.load_senses.values())):
            raise ValueError("Private sensory state/random streams cannot be shared")
        if self.load_signal_physics is not None and process.physics.gravity_m_s2 != self.load_signal_physics.gravity_m_s2:
            raise ValueError("Receivers in one world cannot have different physical gravity")
        self.check_private_state(force=True, extra=((person, 'load-sense', process),))
        if self.load_signal_physics is None:
            self.load_signal_physics = process.physics
        self.load_senses[person] = process

    def attach_world_gravity(self, physics):
        """Explicit shared physical initialization; no default gravity or input."""
        from load_sensation import LoadSignalPhysics
        if type(physics) is not LoadSignalPhysics:
            raise ValueError('World gravity requires an explicit physical source and scope')
        self.check_private_state()
        current = getattr(self, 'load_signal_physics', None)
        if current is not None and current.gravity_m_s2 != physics.gravity_m_s2:
            raise ValueError('One world cannot have different physical gravity for different contacts/receivers')
        if current is None:
            self.load_signal_physics = physics

    def carried_contact_audit(self, person, *, contact, depth_m):
        """Read-only backend mechanics, not an observation or body command.

        Explicit contact geometry/load sharing is a conditional physical
        boundary supplied by the caller. It is not inferred or installed from
        inventory, and does not imply an autonomous hand/contact process.
        """
        from normal_contact import ContactModelUnavailable, StaticCircularContact
        self.check_private_state()
        if person not in self.people or type(contact) is not StaticCircularContact:
            raise ValueError('A known individual and explicit physical contact boundary are required')
        physics = getattr(self, 'load_signal_physics', None)
        if physics is None:
            raise ContactModelUnavailable('World gravity is not connected; no human/planet default is supplied')
        result = contact.audit_for_carried_mass(self.people[person].load_exact_kg,
            gravity_m_s2=physics.gravity_m_s2, depth_m=depth_m)
        return dict(person=person, at_seconds=self.now_seconds,
                    gravity_m_s2=physics.gravity_m_s2, gravity_source_ref=physics.source_ref,
                    gravity_applicability=physics.applicability, **result)

    def awake_load_sense(self, person):
        self.check_private_state()
        from load_sensation import SensationUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable("Awake attended sensing cannot run during actual sleep")
        if person not in self.load_senses:
            raise SensationUnavailable("This individual's carried-load receiver is not connected")
        return self.load_senses[person]

    def _memory_driver(self, person):
        """Pure exact-component/owner check, also safe inside interval commits.

        Do not recurse through shared-time checks: physical/cognitive clocks
        intentionally commit sequentially after whole-interval preflight.
        """
        from cued_memory import CuedMemory, MemoryOperationUnavailable
        process = self.memory_processes.get(person)
        binding = getattr(self, '_memory_drivers', {}).get(person)
        if (not isinstance(process, CuedMemory) or type(binding) is not tuple
                or len(binding) != 2 or binding[0] is not process):
            raise MemoryOperationUnavailable('Attached current private input and operations need the original component/engine driver; unsupported checkpoints require explicit trusted migration')
        process._check_engine_binding(person, binding[1])
        return binding[1]

    def _check_memory_driver_links(self):
        from cued_memory import MemoryOperationUnavailable
        registry = getattr(self, '_memory_drivers', {})
        if type(registry) is not dict or set(registry) != set(self.memory_processes):
            raise MemoryOperationUnavailable('Attached current private input and operations need a complete original engine-driver registry; unsupported checkpoints require explicit trusted migration')
        for person in self.memory_processes:
            self._memory_driver(person)

    def attach_memory_process(self, person, process):
        from cued_memory import CuedMemory
        if person not in self.people or person in self.memory_processes:
            raise ValueError("A known individual without an existing memory process is required")
        if not isinstance(process, CuedMemory) or process.person != person or process.now_seconds != self.now_seconds:
            raise ValueError("Private memory ownership and elapsed clocks must agree")
        if process.pending is not None:
            raise ValueError("Attach memory before requesting a cognitive operation")
        if any(process is other or process.rng is other.rng
               for other in (*self.memory_processes.values(), *self.load_senses.values())):
            raise ValueError("Private memory state/random streams cannot be shared")
        self.check_private_state(force=True, extra=((person, 'episodic-memory', process),))
        driver = object()  # opaque engine identity, never an individual RNG draw
        process._bind_engine_driver(driver)
        if not hasattr(self, '_memory_drivers'):
            self._memory_drivers = {}  # no prior attached memory was invented
        self._memory_drivers[person] = (process, driver)
        self.memory_processes[person] = process

    def awake_memory(self, person):
        self.check_private_state()
        from cued_memory import MemoryModelUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable("Awake memory operations cannot run during actual sleep")
        if person not in self.memory_processes:
            raise MemoryModelUnavailable("This individual's memory process is not connected")
        return self.memory_processes[person]

    def _check_learned_contexts(self):
        """Optional owned context has one original memory/receipt binding."""
        names = ('learned_contexts', '_learned_context_bindings')
        present = tuple(hasattr(self, name) for name in names)
        if not any(present):
            return  # older unattached checkpoints acquire no new state
        if (not all(present) or any(type(getattr(self, name)) is not dict for name in names)
                or self.learned_contexts is self._learned_context_bindings
                or set(self.learned_contexts) != set(self._learned_context_bindings)):
            raise ValueError('Learned context needs its complete original registry pair')
        if any(getattr(self, name) is value for name in names
               for other_name, value in vars(self).items()
               if other_name not in names and type(value) is dict):
            raise ValueError('Learned context registries cannot alias another engine registry')
        if not self.learned_contexts:
            return
        from dataclasses import asdict
        from learned_trace_context import LearnedTraceContext, signature
        for person, process in self.learned_contexts.items():
            binding = self._learned_context_bindings[person]
            if type(process) is not LearnedTraceContext or type(binding) is not tuple or len(binding) != 8:
                raise ValueError('An original individual learned-context binding is required')
            original, memory, context, profile, context_profile, memory_profile, driver, profiles = binding
            if (original is not process or memory is not self.memory_processes.get(person)
                    or process.memory is not memory or process.context is not context
                    or process.profile is not profile or context.profile is not context_profile
                    or memory.profile is not memory_profile or driver is not self._memory_driver(person)
                    or profiles != signature((asdict(profile), asdict(context_profile), asdict(memory_profile)))):
                raise ValueError('Original learned memory/context/profile/basis links changed')
            context._check_engine_binding(person, driver)
            process.check_state(_driver=driver)

    def attach_learned_context(self, person, *, context, profile):
        """Explicit conditional association model, never a default mind."""
        self.check_private_state()
        from dataclasses import asdict
        from learned_trace_context import LearnedTraceContext, signature
        from personal_context import PersonalContext
        if person not in self.people or person in getattr(self, 'learned_contexts', {}):
            raise ValueError('A known individual without an attached learned context is required')
        memory = self.awake_memory(person)
        if memory.pending is not None or type(context) is not PersonalContext or context.person != person:
            raise ValueError('Attach the owned context before selecting memory work')
        if getattr(context, '_engine_key', None) is not None or getattr(context, '_engine_owner', None) is not None:
            raise ValueError('Attach an unbound owned context once')
        driver = self._memory_driver(person)
        process = LearnedTraceContext(person, memory=memory, context=context, profile=profile, _driver=driver)
        process._source_signature()  # pure preattachment state; context is not bound yet
        context._receipt_source_signature()
        profiles = signature((asdict(profile), asdict(context.profile), asdict(memory.profile)))
        self.check_private_state(force=True, extra=((person, 'candidate-learned-context', process),))
        context._bind_engine_driver(driver)
        if not hasattr(self, 'learned_contexts'):
            self.learned_contexts, self._learned_context_bindings = {}, {}
        self.learned_contexts[person] = process
        self._learned_context_bindings[person] = (process, memory, context, profile, context.profile,
                                                memory.profile, driver, profiles)
        return process

    def attach_working_store(self, person, process):
        from working_memory import AssociativeWorkingStore
        if person not in self.people or person in self.working_stores:
            raise ValueError("A known individual without an existing working store is required")
        if not isinstance(process, AssociativeWorkingStore) or process.person != person or process.now_seconds != self.now_seconds:
            raise ValueError("Private working-store ownership and elapsed clocks must agree")
        if process.pending is not None:
            raise ValueError("Attach the working store before selecting an operation")
        if any(process is other or np.shares_memory(process._weights, other._weights)
               for other in self.working_stores.values()):
            raise ValueError("Individuals cannot share working-store weights")
        self.check_private_state(force=True, extra=((person, 'working-memory', process),))
        self.working_stores[person] = process

    def awake_working_store(self, person):
        self.check_private_state()
        from working_memory import WorkingMemoryUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable("Awake working-store operations cannot run during actual sleep")
        if person not in self.working_stores:
            raise WorkingMemoryUnavailable("This individual's working store is not connected")
        return self.working_stores[person]

    def attach_comparison_process(self, person, process):
        from perceptual_comparison import PerceptualComparison
        processes = getattr(self, 'comparison_processes', {})
        if person not in self.people or person in processes:
            raise ValueError('A known individual without an existing comparison process is required')
        if type(process) is not PerceptualComparison or process.person != person or process.now_seconds != self.now_seconds:
            raise ValueError('Private comparison ownership and elapsed clocks must agree')
        if process.pending is not None:
            raise ValueError('Attach comparison before selecting an operation')
        self.check_private_state(force=True, extra=((person, 'perceptual-comparison', process),))
        if not hasattr(self, 'comparison_processes'):
            self.comparison_processes = {}
        self.comparison_processes[person] = process

    def awake_comparison(self, person):
        self.check_private_state()
        from diffusion_passage import PassageUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable('Awake comparison cannot run during actual sleep')
        if person not in getattr(self, 'comparison_processes', {}):
            raise PassageUnavailable('This individual comparison process is not connected')
        return self.comparison_processes[person]

    def _interrupt_awake_processes_for_sleep(self, person, source_ref):
        thermal = getattr(self, 'thermal_senses', {}).get(person)
        if thermal is not None and thermal.pending is not None:
            thermal.cancel(source_ref=source_ref)
        comparison = getattr(self, 'comparison_processes', {}).get(person)
        if comparison is not None and comparison.pending is not None:
            comparison.cancel(source_ref=source_ref)
        memory = self.memory_processes.get(person)
        if memory is not None and memory.pending is not None:
            learned = getattr(self, 'learned_contexts', {}).get(person)
            (learned.cancel_memory if learned is not None else memory.cancel)(
                source_ref=source_ref, _driver=self._memory_driver(person))
        sense = self.load_senses.get(person)
        if sense is not None and sense.pending is not None:
            sense.cancel(source_ref=source_ref)
        hunger = getattr(self, 'hunger_senses', {}).get(person)
        if hunger is not None and hunger.pending is not None:
            event = hunger.cancel(source_ref=source_ref)
            # mind-loop v1 (Claude): the person learns, on waking, that its attention never completed
            # (an interrupted window is an experience of its own, not a reading)
            self.people[person].actions.experiences._append(
                f'hunger:{person}:{len(hunger.history)}', self.now_seconds, 'observation',
                hunger.profile.source_ref, event.started_at,
                dict(sensation='hunger', interrupted_by='sleep', request_ref=event.request_ref))
        sight = getattr(self, 'sight_senses', {}).get(person)
        if sight is not None and sight.pending is not None:
            event = sight.cancel(source_ref=source_ref)
            self.people[person].actions.experiences._append(
                f'sight:{person}:{len(sight.history)}', self.now_seconds, 'observation',
                sight.profile.source_ref, event.started_at,
                dict(sensation='sight', interrupted_by='sleep', request_ref=event.request_ref))
        store = self.working_stores.get(person)
        if store is not None and store.pending is not None:
            store.cancel(source_ref=source_ref)

    def _check_learned_sleep_interruption(self, person, source_ref):
        learned = getattr(self, 'learned_contexts', {}).get(person)
        if learned is not None and learned.memory.pending is not None:
            learned.check_cancel_memory(source_ref=source_ref, _driver=self._memory_driver(person))

    def attach_motor(self, person, *, profile, heading_radians):
        self.check_private_state()
        from ground_motion import MotorState, checked_straight_ground
        if person not in self.people or person in self.motor_states:
            raise ValueError("A known individual without an existing motor state is required")
        entry = self.people[person]
        if entry.actions.clock.action is not None:
            raise ValueError("Attach a motor state before selecting an action")
        x, z = self.nature.world.pos_of(*entry.cell)
        state = MotorState(x, z, heading_radians, profile)
        # Use actual represented cargo, not the rounded display/sensory value,
        # when validating the supplied conditional movement model's domain.
        checked_straight_ground(self.nature.world, (x, z), (x, z), profile=profile, load_kg=entry.load_exact_kg)
        self.motor_states[person] = state

    def prepare_motion(self, person, *, distance_m=0., angle_radians=0., choice_ref):
        self.check_private_state()
        from ground_motion import Motion, finite, checked_straight_ground
        self.check_motor_available(person)
        if person not in self.motor_states:
            raise ValueError("No physical motor process is connected for this individual")
        distance, angle = finite(distance_m), finite(angle_radians)
        if distance < 0 or (distance == 0) == (angle == 0):
            raise ValueError("Select a positive forward displacement or a nonzero turn, separately")
        state, entry = self.motor_states[person], self.people[person]
        if entry.cell != self.nature.world.cell_of(state.x_m, state.z_m):
            raise RuntimeError("Physical location was changed outside represented movement")
        reference(choice_ref)
        profile = state.profile
        duration = distance / profile.horizontal_speed_m_s if distance else abs(angle) / profile.turning_radians_s
        motion = Motion("walk-forward" if distance else "turn", choice_ref, state.x_m, state.z_m,
                        state.heading_radians, distance, angle, positive(duration), profile)
        x, z, _ = motion.pose(duration)
        checked_straight_ground(self.nature.world, (state.x_m, state.z_m), (x, z),
                                profile=profile, load_kg=entry.load_exact_kg)
        self._plan_thermal_transition(person, 'start', motion=motion)
        return motion

    def start_motion(self, person, *, distance_m=0., angle_radians=0., choice_ref, basis=()):
        motion = self.prepare_motion(person, distance_m=distance_m, angle_radians=angle_radians, choice_ref=choice_ref)
        candidate = self._plan_thermal_transition(person, 'start', motion=motion)
        self.people[person].actions.select(
            Action(person, motion.key, motion.duration_seconds, choice_ref, motion.profile.source_ref), basis=basis)
        self.motions[person] = motion
        if candidate is not None:
            self._thermal_motion_bindings[person] = (motion, self._thermal_motion_signature(motion))
            self._commit_thermal_transition(person, candidate)

    def _check_motions(self):
        from ground_motion import checked_straight_ground
        for person, motion in self.motions.items():
            entry, state = self.people[person], self.motor_states[person]
            clock = entry.actions.clock
            if clock.action is None or clock.action.choice_ref != motion.choice_ref:
                raise RuntimeError("Movement does not match the selected action")
            expected = motion.pose(clock.performed_seconds)
            if (state.x_m, state.z_m, state.heading_radians) != expected or entry.cell != self.nature.world.cell_of(*expected[:2]):
                raise RuntimeError("Body pose was changed outside represented movement")
            if not clock.paused:
                self.check_motor_available(person)
                # Mind-loop v1 (Claude, Oct 20): the remaining path is a sub-segment of the straight
                # line validated when the motion began, and the ground (water, ice, heights) changes
                # only at nature.step(); re-validate once per nature day per motion, not every interval
                # (with six walkers this check was most of a long run's time).
                stamp = (self.nature.day, motion.choice_ref, entry.load_exact_kg)
                checked = getattr(self, '_motion_checked', None)
                if checked is None:
                    checked = self._motion_checked = {}
                if checked.get(person) != stamp:
                    x, z, _ = motion.pose(motion.duration_seconds)
                    checked_straight_ground(self.nature.world, expected[:2], (x, z),
                                            profile=motion.profile, load_kg=entry.load_exact_kg)
                    checked[person] = stamp

    def _preview_physical_move(self, person, result, *, ordinal):
        """Pure canonical pose and recorder preflight; not a person's input.

        The global ordinal counts actual movement records in the same person
        insertion order as commit. Idle/paused/nonmovement actors contribute
        no record. No diagnostic endpoint grants awareness or new decisions.
        """
        motion = self.motions.get(person)
        if motion is None or result is None:
            return None
        entry = self.people[person]
        pose = motion.pose(result.total_performed_seconds)
        cell = self.nature.world.cell_of(*pose[:2])
        outcome = dict(person=person, choice_ref=motion.choice_ref, action=motion.key,
                       start_seconds=result.start_seconds, end_seconds=result.end_seconds,
                       x_m=pose[0], z_m=pose[1], heading_radians=pose[2],
                       physical_profile_ref=motion.profile.source_ref)
        arguments = (f"physical:{person}:{ordinal}", result.end_seconds,
                     "physical-outcome", motion.choice_ref, result.start_seconds, outcome)
        entry.actions.experiences.check_append(*arguments)
        return pose, cell, outcome, arguments

    def _move_performed(self, person, result):
        # Repeat the local pure check before changing pose/cell/outcomes, even
        # when a caller already preflighted the complete shared interval.
        plan = self._preview_physical_move(person, result, ordinal=len(self.outcomes)+1)
        if plan is None:
            return
        pose, cell, outcome, arguments = plan
        state, entry = self.motor_states[person], self.people[person]
        state.x_m, state.z_m, state.heading_radians = pose
        entry.cell = cell
        self.outcomes.append(outcome)
        entry.actions.experiences._append(*arguments)
        if result.completed:
            self.motions.pop(person)

    # ---- mind-loop v1 (Claude, Oct 2026): energy body and felt hunger ----
    def attach_energy_body(self, person, body):
        from energy_body import EnergyBody
        if person not in self.people or person in getattr(self, 'energy_bodies', {}):
            raise ValueError('A known individual without an existing energy body is required')
        if type(body) is not EnergyBody or body.person != person or body.now_seconds != self.now_seconds:
            raise ValueError('A separately owned energy body on the shared clock is required')
        if any(body is other for other in self.energy_bodies.values()):
            raise ValueError('Individuals cannot share an energy body')
        self.check_private_state(force=True, extra=((person, 'energy-body', body),))
        self.energy_bodies[person] = body

    def attach_hunger_sense(self, person, sense):
        from hunger_sense import HungerSense
        if person not in self.people or person in getattr(self, 'hunger_senses', {}):
            raise ValueError('A known individual without an existing hunger receiver is required')
        if type(sense) is not HungerSense or sense.person != person or sense.now_seconds != self.now_seconds or sense.pending is not None:
            raise ValueError('One separately owned hunger receiver on the shared clock is required')
        if person not in getattr(self, 'energy_bodies', {}):
            raise ValueError('A hunger receiver needs its actual connected energy body first')
        if any(sense is other or sense.rng is other.rng for other in self.hunger_senses.values()):
            raise ValueError('Individuals cannot share a hunger receiver')
        self.check_private_state(force=True, extra=((person, 'hunger-sense', sense),))
        self.hunger_senses[person] = sense

    def awake_hunger_sense(self, person):
        self.check_private_state()
        from hunger_sense import HungerSenseUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable('Awake hunger attention cannot run during actual sleep')
        if person not in getattr(self, 'hunger_senses', {}):
            raise HungerSenseUnavailable('This individual hunger receiver is not connected')
        return self.hunger_senses[person]

    def set_sleep_thresholds(self, person, thresholds):
        """Mind-loop v1 (Claude): two-process sleep regulation (Borbely 1982; Daan,
        Beersma & Borbely 1984). The body can fall asleep only when Process S has
        reached the upper threshold H(t), and wakes when S falls to the lower
        threshold L(t); both move with the time of day (Process C). Lying down is
        the person's choice; onset and waking are physiology. Not a schedule."""
        from sleep_physiology import SleepThresholds
        if person not in self.sleep_processes:
            raise ValueError("Sleep thresholds need this person's attached sleep process")
        if type(thresholds) is not SleepThresholds:
            raise ValueError('A sourced two-process threshold profile is required')
        self.wake_thresholds[person] = thresholds

    def can_fall_asleep(self, person):
        thresholds = self.wake_thresholds.get(person)
        process = self.sleep_processes.get(person)
        if thresholds is None or process is None or process.sleeping:
            return False
        return process.s >= thresholds.upper(self.now_seconds)

    # The two-process model starts sleep when S reaches H(t). Lying down is left to the
    # person between H and H + this margin; beyond it the body falls asleep on its own
    # (involuntary onset). ASSUMPTION: the margin (about 4-5 h past normal bedtime with
    # the reference kinetics); no sleep-deprivation data was sourced for it.
    INVOLUNTARY_SLEEP_MARGIN = 0.15

    def _involuntary_sleep_time(self, person, margin=None):
        """When S will reach H(t) + margin (default: the involuntary-onset margin; 0 = drowsiness)."""
        thresholds = self.wake_thresholds.get(person)
        process = self.sleep_processes.get(person)
        if thresholds is None or process is None or process.sleeping or self.is_dead(person):
            return None
        rise = process.kinetics.wake_rise_seconds
        margin = self.INVOLUNTARY_SLEEP_MARGIN if margin is None else margin
        limit = lambda t: thresholds.upper(t) + margin
        gap = lambda t: process.s + (1 - process.s) * -math.expm1(-(t - process.now_seconds) / rise) - limit(t)
        if gap(self.now_seconds) >= 0:
            return self.now_seconds
        if limit(self.now_seconds) >= 1.0 and gap(self.now_seconds + 86400.) < 0:
            return None
        step, a, b = 600., self.now_seconds, self.now_seconds + 600.
        while gap(b) < 0:
            a, b = b, b + step
            if b - self.now_seconds > 7 * 86400.:
                return None
        for _ in range(60):
            m = (a + b) / 2
            if gap(m) < 0:
                a = m
            else:
                b = m
        return b

    def _wake_time(self, person):
        """Earliest time S(t) falls to L(t) while asleep; None if not asleep."""
        thresholds = self.wake_thresholds.get(person)
        process = self.sleep_processes[person]
        if thresholds is None or not process.sleeping:
            return None
        decay = process.kinetics.sleep_decay_seconds
        lo, hi = self.now_seconds, self.now_seconds + decay * math.log(process.s / thresholds.lower_min())
        def gap(t):
            return process.s * math.exp(-(t - self.now_seconds) / decay) - thresholds.lower(t)
        if gap(lo) <= 0:
            return lo
        if gap(hi) > 1e-9:
            raise RuntimeError('Process S did not reach the lower threshold within its own decay bound')
        if gap(hi) > 0:
            return hi   # flat thresholds: the exact decay-law crossing, within float rounding
        # coarse scan to the first grid point at or below the threshold, then bisection
        step, a, b = 60., lo, min(lo + 60., hi)
        while gap(b) > 0:
            a, b = b, min(b + step, hi)
        for _ in range(60):
            m = (a + b) / 2
            if gap(m) > 0:
                a = m
            else:
                b = m
        return b

    def attach_social_craving(self, person, state):
        from social_craving import SocialCravingState
        if person not in self.people or person in self.social_states:
            raise ValueError('A known individual without an existing social state is required')
        if type(state) is not SocialCravingState or state.person != person or state.now_seconds != self.now_seconds:
            raise ValueError('One separately owned social state on the shared clock is required')
        if person not in self.motor_states:
            raise ValueError('Company needs the person\'s position: attach a motor state first')
        self.check_private_state(force=True, extra=((person, 'social-state', state),))
        self.social_states[person] = state

    def in_company(self, person):
        """Is another living person within this person's company distance right now?"""
        state = self.social_states[person]
        x0, z0, _ = self._pose_of(person)
        for other in self.people:
            if other == person or other not in self.motor_states or self.is_dead(other):
                continue
            x, z, _ = self._pose_of(other)
            if math.hypot(x - x0, z - z0) <= state.profile.company_m:
                return True
        return False

    def _planned_social_craving(self, person, end_seconds):
        """Pure preview of the felt craving at end_seconds (company as at the interval start)."""
        state = self.social_states.get(person)
        if state is None:
            return 0.
        return state.profile.after(state.craving_mm, end_seconds - state.now_seconds, self.in_company(person))

    def _planned_sleep_pressure(self, person, end_seconds):
        """Pure preview of Process S at end_seconds (same law as SleepHomeostat)."""
        process = self.sleep_processes.get(person)
        if process is None:
            return 0.
        dt = end_seconds - process.now_seconds
        if process.sleeping:
            return process.s * math.exp(-dt / process.kinetics.sleep_decay_seconds)
        return process.s + (1 - process.s) * -math.expm1(-dt / process.kinetics.wake_rise_seconds)

    def attach_sight_sense(self, person, sense):
        from sight_sense import SightSense
        if person not in self.people or person in getattr(self, 'sight_senses', {}):
            raise ValueError('A known individual without an existing sight receiver is required')
        if type(sense) is not SightSense or sense.person != person or sense.now_seconds != self.now_seconds or sense.pending is not None:
            raise ValueError('One separately owned sight receiver on the shared clock is required')
        if person not in self.motor_states:
            raise ValueError('Sight needs the person\'s pose: attach a motor state first')
        self.check_private_state(force=True, extra=((person, 'sight-sense', sense),))
        self.sight_senses[person] = sense

    def awake_sight_sense(self, person):
        self.check_private_state()
        from sight_sense import SightUnavailable
        if self.is_asleep(person):
            raise ConsciousInputUnavailable('Looking around cannot run during actual sleep')
        if person not in getattr(self, 'sight_senses', {}):
            raise SightUnavailable('This individual sight receiver is not connected')
        return self.sight_senses[person]

    def _things_in_world(self):
        """Backend list of (kind, x, z, kg, cell) for every bound stock; never delivered to a mind as is."""
        things = []
        for key, source in self.sources.items():
            x, z = self.nature.world.pos_of(*source.cell)
            kg = float(source.quantity) * source.material.mass_kg_per_unit
            things.append((source.material.key, x, z, kg, tuple(source.cell)))
        # surface water: every wet cell is a thing of kind 'water' (amount 'many'; never a volume)
        world = self.nature.world
        hydro = getattr(getattr(world, 'land', None), 'hydro', None)
        n = getattr(world, 'N', None)
        if hydro is not None and hasattr(hydro, 'water_frac') and n is not None:
            try:
                import numpy as np
                wet = np.argwhere(np.asarray(hydro.water_frac) > 0)
            except Exception:
                wet = []
            for r, c in wet:
                x, z = world.pos_of(int(r), int(c))
                things.append(('water', x, z, float('inf'), (int(r), int(c))))
        return things

    def _pose_of(self, person, progress_plans=None):
        """A person's pose now, or at the end of a planned interval (pure preview)."""
        motion = self.motions.get(person)
        plan = None if progress_plans is None else progress_plans.get(person)
        if motion is not None and plan is not None:
            return motion.pose(plan.performed_seconds)
        state = self.motor_states[person]
        return (state.x_m, state.z_m, state.heading_radians)

    def _people_in_world(self, person, progress_plans=None):
        """Backend list of other living people as (kind 'person', x, z, None, id); never delivered as is."""
        out = []
        for other in self.people:
            if other == person or other not in self.motor_states or self.is_dead(other):
                continue
            x, z, _ = self._pose_of(other, progress_plans)
            out.append(('person', x, z, None, other))
        return out

    def attach_eye(self, person, eye_profile, *, target_heights_m):
        """Mind-loop v1 (Claude, Oct 20): terrain line of sight for this person's looks.
        `target_heights_m` maps a thing's kind ('person', a material key, or '*' default) to the
        height above ground at which it is seen. Without an eye, looks are not screened by terrain."""
        from terrain_sight import EyeGeometry
        if type(eye_profile) is not EyeGeometry or person not in self.people:
            raise ValueError('A known person and an explicit eye geometry are required')
        heights = {str(k): float(v) for k, v in dict(target_heights_m).items()}
        if '*' not in heights or any(not math.isfinite(v) or v < 0 for v in heights.values()):
            raise ValueError('Target heights need a finite nonnegative default under "*"')
        if not hasattr(self, 'eyes'):
            self.eyes = {}
        self.eyes[person] = (eye_profile, heights)

    def _terrain(self):
        """The terrain model for this nature day (pure cache; rebuilt when the day changes)."""
        from terrain_sight import TerrainSight
        cached = getattr(self, '_terrain_cache', None)
        if cached is None or cached[0] != self.nature.day or cached[1] is not self.nature.world:
            cached = self._terrain_cache = (self.nature.day, self.nature.world,
                                            TerrainSight.from_land(self.nature.world, earth_radius_m=None))
        return cached[2]

    def _seen_by(self, person, pose=None, progress_plans=None):
        from sight_sense import visible_things
        pose = pose or self._pose_of(person)
        things = self._things_in_world() + self._people_in_world(person, progress_plans)
        eye = getattr(self, 'eyes', {}).get(person)
        if eye is not None:
            # terrain screening: only things with a geometrically clear line from the eye are seen
            from terrain_sight import SightPoint
            profile, heights = eye
            terrain = self._terrain()
            x0, z0 = pose[0], pose[1]
            observer = SightPoint(x0, z0, terrain.height_at(x0, z0) + profile.height_above_ground_m)
            clear = []
            for thing in things:
                kind, x, z = thing[0], thing[1], thing[2]
                if math.hypot(x - x0, z - z0) > self.sight_senses[person].profile.range_m:
                    continue                       # out of range anyway: no trace needed
                target = SightPoint(x, z, terrain.height_at(x, z) + heights.get(kind, heights['*']))
                if terrain.trace(observer, target).geometrically_clear:
                    clear.append(thing)
            things = clear
        return visible_things(self.sight_senses[person].profile, pose, things)

    def sources_at(self, cell):
        return [key for key, source in self.sources.items() if tuple(source.cell) == tuple(cell)]

    def is_dead(self, person):
        body = getattr(self, 'energy_bodies', {}).get(person)
        water = getattr(self, 'water_bodies', {}).get(person)
        return (body is not None and body.dead) or (water is not None and water.dead)

    # ---- water (mind-loop v1, Claude, Oct 20) ----------------------------------------------
    DRINK_KG_PER_S = 0.15 / 60.   # ESTIMATE: 1.46 L in 30 min when deprived (Adams 2020) is a session; a first drink is ~0.37 L in 2.5 min (Rolls 1980)
    OVERDRINK_KG = 0.3            # ASSUMPTION: water drunk beyond the deficit in one act, before the body stops

    def attach_water_body(self, person, body):
        from water_body import WaterBody
        if person not in self.people or person in self.water_bodies:
            raise ValueError('A known individual without an existing water body is required')
        if type(body) is not WaterBody or body.person != person or body.now_seconds != self.now_seconds:
            raise ValueError('One separately owned water body on the shared clock is required')
        self.check_private_state(force=True, extra=((person, 'water-body', body),))
        self.water_bodies[person] = body

    def water_within_reach(self, person):
        """Is there surface water in this person's cell or a neighbouring one (the shore is within the cell)?"""
        world = self.nature.world
        hydro = getattr(getattr(world, 'land', None), 'hydro', None)
        if hydro is None or not hasattr(hydro, 'water_frac'):
            return False
        r0, c0 = self.people[person].cell
        n = getattr(world, 'N', None)
        for dr in (-1, 0, 1):
            for dc in (-1, 0, 1):
                r, c = r0 + dr, c0 + dc
                if n is not None and not (0 <= r < n and 0 <= c < n):
                    continue
                try:
                    if hydro.water_frac[r, c] > 0:
                        return True
                except (IndexError, TypeError):
                    continue
        return False

    def check_drink(self, person, *, duration_seconds, choice_ref, basis=()):
        from action_execution import elapsed_deadline
        self.check_private_state()
        if person not in self.water_bodies:
            raise ValueError('No water body is connected')
        if person in self.drinks:
            raise ValueError('One drink at a time')
        action = Action(person, 'drink', duration_seconds, choice_ref, 'drinking')
        elapsed_deadline(self.now_seconds, duration_seconds)
        self.people[person].actions.check_selection(action, basis=basis)
        return action

    def start_drink(self, person, *, duration_seconds, choice_ref, basis=()):
        """Chosen drinking at the water's edge: water enters over the act, up to the deficit plus a little."""
        action = self.check_drink(person, duration_seconds=duration_seconds, choice_ref=choice_ref, basis=basis)
        self.people[person].actions.select(action, basis=basis)
        body = self.water_bodies[person]
        self.drinks[person] = dict(choice_ref=choice_ref, cap_kg=body.deficit_kg + Fraction(_dq(self.OVERDRINK_KG)),
                                   drunk_kg=Fraction(0))

    def _planned_drink(self, person, end):
        """Water this person will have drunk over the interval ending at `end` (pure preview)."""
        drink = self.drinks.get(person)
        if drink is None:
            return Fraction(0)
        clock = self.people[person].actions.clock
        if clock.action is None or clock.action.choice_ref != drink['choice_ref'] or clock.paused:
            return Fraction(0)
        dt = Fraction(end) - Fraction(self.now_seconds)
        amount = Fraction(_dq(self.DRINK_KG_PER_S * float(dt)))
        return max(Fraction(0), min(amount, drink['cap_kg'] - drink['drunk_kg']))


    def _activity_key(self, person):
        """The body's actual state over the coming interval; never a chosen plan."""
        if self.is_asleep(person):
            return 'asleep'
        clock = self.people[person].actions.clock
        if clock.action is not None and not clock.paused:
            key = clock.action.key
            if key == 'walk-forward':
                load = self.people[person].load_kg
                if load >= 6.4:
                    return 'walk-heavy-load'
                if load >= 2.3:
                    return 'walk-load'
            return key
        return 'idle'

    def attach_sleep_process(self, person, process):
        if person not in self.people or person in self.sleep_processes:
            raise ValueError("A known individual without an existing sleep process is required")
        if process.now_seconds != self.now_seconds:
            raise ValueError("Bodily and world clocks must agree")
        if any(process is other for other in self.sleep_processes.values()):
            raise ValueError("Bodily state cannot be shared between individuals")
        self.check_private_state(force=True, extra=((person, 'sleep-process', process),))
        clock = self.people[person].actions.clock
        candidate = (self._plan_thermal_transition(person, 'pause')
                     if process.sleeping and clock.action is not None and not clock.paused else None)
        if process.sleeping:
            self._check_learned_sleep_interruption(person, 'actual-sleep-at-profile-attachment')
        self.sleep_processes[person] = process
        if process.sleeping and clock.action is not None and not clock.paused:
            self.people[person].actions.pause()
            self._commit_thermal_transition(person, candidate)
        if process.sleeping:
            self._interrupt_awake_processes_for_sleep(person, "actual-sleep-at-profile-attachment")

    def check_motor_available(self, person):
        process = self.sleep_processes.get(person)
        if process is not None and process.sleeping:
            raise MotorUnavailable("The body is asleep; waking physiology is not implied by an intended action")

    def is_asleep(self, person):
        process = self.sleep_processes.get(person)
        return process is not None and process.sleeping

    def receive_observation(self, person, *, reference, source_ref, source_at, content):
        """Receiver/time checks, not a completed physical visibility/attention model."""
        self.check_private_state()
        if self.is_asleep(person):
            raise ConsciousInputUnavailable("An asleep body cannot be granted an awake observation")
        return self.people[person].actions.experiences.observe(
            recipient=person, reference=reference, at=self.now_seconds,
            source_ref=source_ref, source_at=source_at, content=content)

    def terrain_sight_line(self, person, target, *, eye_profile, earth_radius_m):
        """Backend geometry only; a clear line is not an observation or identification."""
        from terrain_sight import SightPoint, TerrainSight
        terrain = TerrainSight.from_land(self.nature.world, earth_radius_m=earth_radius_m)
        state = self.motor_states.get(person)
        x, z = ((state.x_m, state.z_m) if state is not None else self.nature.world.pos_of(*self.people[person].cell))
        observer = SightPoint(x, z, terrain.height_at(x, z) + eye_profile.height_above_ground_m)
        return terrain.trace(observer, target)

    def receive_report(self, person, *, speaker, reference, communication_ref, spoken_at, content, believed_speaker=None):
        self.check_private_state()
        if self.is_asleep(person):
            raise ConsciousInputUnavailable("An unheard report cannot become conscious knowledge during sleep")
        return self.people[person].actions.experiences.hear(
            recipient=person, speaker=speaker, reference=reference, at=self.now_seconds,
            communication_ref=communication_ref, spoken_at=spoken_at, content=content,
            believed_speaker=believed_speaker)

    def set_actual_sleep(self, person, sleeping, *, source_ref):
        self.check_private_state()
        process = self.sleep_processes[person]
        clock = self.people[person].actions.clock
        candidate = (self._plan_thermal_transition(person, 'pause')
                     if sleeping and clock.action is not None and not clock.paused else None)
        if sleeping:
            self._check_learned_sleep_interruption(person, source_ref)
        process.set_actual_sleep(sleeping, at_seconds=self.now_seconds, source_ref=source_ref)
        if sleeping:
            getattr(self, '_drowsy_flags', {}).pop(person, None)
        if sleeping and clock.action is not None and not clock.paused:
            self.people[person].actions.pause()
            self._commit_thermal_transition(person, candidate)
        if sleeping:
            self._interrupt_awake_processes_for_sleep(person, source_ref)
        # Waking does not choose to resume a task. Neither state assigns a job.

    def register(self, person, cell, *, carrying_capacity_kg, body_source_ref):
        self.check_private_state()
        if person in self.people:
            raise ValueError("Person is already registered")
        r, c = tuple(cell)
        if not (0 <= r < self.nature.N and 0 <= c < self.nature.N):
            raise ValueError("Person is outside the land")
        entry = EmbodiedPerson(IndividualActions(person, self.now_seconds), (r, c),
                               positive(carrying_capacity_kg), reference(body_source_ref))
        self.people[person] = entry
        return entry

    def bind_source(self, key, field_name, cell, material):
        reference(key)
        if key in self.sources:
            raise ValueError("Source key is already bound")
        for source in self.sources.values():
            if isinstance(source, PlantMassStock) and source.cell == tuple(cell):
                raise PlantMatterUnavailable('Legacy food/fuel and physical plant mass need an explicit reconciliation; do not count both')
            if source.field_name == field_name and source.cell == tuple(cell):
                raise ValueError("A physical stock may not be bound twice")
            if source.material.key == material.key and source.material != material:
                raise ValueError("A material key may not change its physical units or properties")
        source = LandStock(self.nature.world, field_name, cell, material)
        self.sources[key] = source
        return source

    def bind_plant_source(self, key, part_key):
        reference(key)
        if key in self.sources:
            raise ValueError('Source key is already bound')
        inventory = getattr(self.nature.world, 'plant_matter', None)
        if type(inventory) is not PlantMatter:
            raise PlantMatterUnavailable('No physical plant-part inventory is supplied by this world')
        if inventory.world is not self.nature.world:
            raise PlantMatterUnavailable('Physical plant matter belongs to a different world')
        source = inventory.source(part_key)
        if any(v >= self.nature.N for v in source.cell):
            raise ValueError('Plant part is outside the represented land')
        for other in self.sources.values():
            if isinstance(other, PlantMassStock):
                if other.inventory is inventory and other.key == part_key:
                    raise ValueError('A physical plant stock cannot be bound twice')
            elif other.cell == source.cell:
                raise PlantMatterUnavailable('Legacy food/fuel and physical plant mass need an explicit reconciliation; do not count both')
            if other.material.key == source.material.key and other.material != source.material:
                raise ValueError('A plant material key cannot change its physical identity')
        self.sources[key] = source
        return source

    def start_collection(self, person, source_key, *, duration_seconds, rate, choice_ref, basis=()):
        self.check_private_state()
        self.check_motor_available(person)
        entry, source = self.people[person], self.sources[source_key]
        if not isinstance(rate, CollectionRate):
            raise ValueError("Collection needs an explicit physical rate")
        if entry.cell != source.cell:
            raise ValueError("Collection requires actual presence at the source cell")
        # Rate is a physical-process input. It is never calculated from current
        # food targets, the calendar or a desired population/harvest outcome.
        action = Action(person, "collect", duration_seconds, choice_ref, rate.source_ref)
        entry.actions.select(action, basis=basis)
        entry.materials[source.material.key] = source.material
        self.jobs[person] = Collection(source_key, rate, choice_ref)

    def pause(self, person):
        self.check_private_state()
        candidate = self._plan_thermal_transition(person, 'pause')
        self.people[person].actions.pause()
        self._commit_thermal_transition(person, candidate)

    EARSHOT_M = 30.     # ASSUMPTION: a raised voice outdoors reaches this far (mind-loop v1, Claude)
    GIVE_REACH_M = 1.5  # ASSUMPTION: arm's length: how close another person must be to be handed something
    GIVE_PORTION_KG = 1.   # ASSUMPTION: one handing-over passes up to this much of what is carried

    def _receiver_for(self, giver):
        """The nearest other living person within reach, or None."""
        if giver not in self.motor_states:
            return None
        x0, z0, _ = self._pose_of(giver)
        best, best_d = None, self.GIVE_REACH_M
        for other in self.people:
            if other == giver or other not in self.motor_states or self.is_dead(other):
                continue
            x, z, _ = self._pose_of(other)
            d = math.hypot(x - x0, z - z0)
            if d <= best_d:
                best, best_d = other, d
        return best

    def give_refusal(self, giver):
        """Why a handing-over cannot begin now (a bodily 'can't'), or None."""
        entry = self.people[giver]
        if not any(Fraction(v) > 0 for v in entry.inventory.values()):
            return 'nothing-to-give'
        other = self._receiver_for(giver)
        if other is None:
            return 'nobody-here'
        if self.is_asleep(other):
            return 'they-are-asleep'
        clock = self.people[other].actions.clock
        if clock.action is not None and clock.action.key not in ('wait', 'talk') and not clock.paused:
            return 'they-are-busy'       # their hands or feet are occupied (collecting, eating, walking)
        if self.people[other].load_exact_kg >= Fraction(self.people[other].carrying_capacity_kg):
            return 'their-hands-full'
        return None

    def check_give(self, person, *, duration_seconds, choice_ref, basis=()):
        from action_execution import elapsed_deadline
        self.check_private_state()
        if person in self.gifts:
            raise ValueError('One handing-over at a time')
        action = Action(person, 'give', duration_seconds, choice_ref, 'handing-over')
        elapsed_deadline(self.now_seconds, duration_seconds)
        self.people[person].actions.check_selection(action, basis=basis)
        return action

    def start_give(self, person, *, duration_seconds, choice_ref, basis=()):
        """Chosen giving: the body spends the duration handing over; the material moves when it ends."""
        action = self.check_give(person, duration_seconds=duration_seconds, choice_ref=choice_ref, basis=basis)
        self.people[person].actions.select(action, basis=basis)
        self.gifts[person] = dict(choice_ref=choice_ref, started_at=self.now_seconds,
                                  ready_at=self.now_seconds + float(duration_seconds))

    def _deliver_gifts(self, end):
        """At the end of a handing-over, up to one portion moves from the giver's hands to the receiver's."""
        for giver, gift in list(self.gifts.items()):
            clock = self.people[giver].actions.clock
            if end >= gift['ready_at'] and not self.is_dead(giver):
                self.gifts.pop(giver)
                if self.give_refusal(giver) is not None:
                    continue                      # the moment passed (they left, fell asleep, got busy): nothing moves
                other = self._receiver_for(giver)
                entry, target = self.people[giver], self.people[other]
                key = next(k for k, v in entry.inventory.items() if Fraction(v) > 0)
                material = entry.materials[key]
                if key not in target.materials:
                    target.materials[key] = material
                per_unit = Fraction(material.mass_kg_per_unit)
                free = Fraction(target.carrying_capacity_kg) - target.load_exact_kg
                units = min(Fraction(entry.inventory[key]), Fraction(self.GIVE_PORTION_KG) / per_unit, free / per_unit)
                if units <= 0:
                    continue
                entry.inventory[key] = Fraction(entry.inventory[key]) - units
                target.inventory[key] = Fraction(target.inventory.get(key, 0)) + units
                outcome = dict(person=giver, choice_ref=gift['choice_ref'], action='give', to=other, material=key,
                               unit=material.unit, amount=float(units), exact_units=str(units),
                               start_seconds=gift['started_at'], end_seconds=end)
                self.outcomes.append(outcome)
                entry.actions.experiences._append(f'physical:{giver}:{len(self.outcomes)}', end, 'physical-outcome',
                                                  gift['choice_ref'], gift['started_at'], outcome)
                # the receiver feels something put into its hands: kind and a rough amount, never the figure
                n = self._received_counts[other] = self._received_counts.get(other, 0) + 1
                amount = 'some' if units * per_unit < Fraction(self.GIVE_PORTION_KG) else 'a handful'
                target.actions.experiences._append(
                    f'received:{other}:{n}', end, 'observation', gift['choice_ref'], end,
                    dict(sensation='received', kind=key, amount=amount))
            elif clock.action is None or clock.action.choice_ref != gift['choice_ref']:
                self.gifts.pop(giver)             # abandoned or ended early: nothing was handed over

    def listeners_of(self, speaker):
        """Other living people within earshot now (the speaker cannot tell who is awake)."""
        if speaker not in self.motor_states:
            return []
        x0, z0, _ = self._pose_of(speaker)
        out = []
        for other in self.people:
            if other == speaker or other not in self.motor_states or self.is_dead(other):
                continue
            x, z, _ = self._pose_of(other)
            if math.hypot(x - x0, z - z0) <= self.EARSHOT_M:
                out.append(other)
        return out

    def check_talk(self, person, *, duration_seconds, choice_ref, basis=()):
        from action_execution import elapsed_deadline
        self.check_private_state()
        if person in self.utterances:
            raise ValueError('One saying at a time')
        action = Action(person, 'talk', duration_seconds, choice_ref, 'speech')
        elapsed_deadline(self.now_seconds, duration_seconds)
        self.people[person].actions.check_selection(action, basis=basis)
        return action

    def start_talk(self, person, *, duration_seconds, told, choice_ref, basis=()):
        """Chosen speech: the body talks for the duration; the words reach listeners when it ends."""
        action = self.check_talk(person, duration_seconds=duration_seconds, choice_ref=choice_ref, basis=basis)
        self.people[person].actions.select(action, basis=basis)
        import json
        from personal_experience import _encode
        self.utterances[person] = dict(choice_ref=choice_ref, started_at=self.now_seconds,
                                       ready_at=self.now_seconds + float(duration_seconds),
                                       told=json.loads(_encode([dict(i) for i in told])))   # plain copy, no live objects

    def _deliver_speech(self, end):
        """At the end of a saying, whoever is awake and within earshot hears it as a report."""
        for speaker, saying in list(self.utterances.items()):
            clock = self.people[speaker].actions.clock
            if end >= saying['ready_at'] and not self.is_dead(speaker):
                sx, sz, sh = self._pose_of(speaker)
                for listener in self.listeners_of(speaker):
                    if self.is_asleep(listener):
                        continue   # an unheard saying never becomes knowledge
                    lx, lz, lh = self._pose_of(listener)
                    dx, dz = sx - lx, sz - lz
                    n = self._heard_counts[listener] = self._heard_counts.get(listener, 0) + 1
                    content = dict(said=saying['told'],
                                   speaker_bearing_radians=(math.atan2(dz, dx) - lh + math.pi) % math.tau - math.pi,
                                   speaker_distance_m=math.hypot(dx, dz),
                                   speaker_facing_radians=(sh - lh + math.pi) % math.tau - math.pi)
                    self.people[listener].actions.experiences.hear(
                        recipient=listener, speaker=speaker, reference=f'heard:{listener}:{n}', at=end,
                        communication_ref=saying['choice_ref'], spoken_at=saying['started_at'], content=content,
                        believed_speaker=None)
                self.utterances.pop(speaker)
            elif clock.action is None or clock.action.choice_ref != saying['choice_ref']:
                self.utterances.pop(speaker)    # abandoned or ended early: nothing was said

    def start_wait(self, person, *, duration_seconds, choice_ref, basis=()):
        # Chosen elapsed inaction, without assuming sleep, recovery or learning.
        self.check_private_state()
        self.people[person].actions.select(
            Action(person, "wait", duration_seconds, choice_ref, "elapsed-inaction"), basis=basis)

    def resume(self, person):
        self.check_private_state()
        self.check_motor_available(person)
        self.people[person].actions.clock.check_resume()
        candidate = self._plan_thermal_transition(person, 'resume')
        self.people[person].actions.resume()
        self._commit_thermal_transition(person, candidate)

    def abandon(self, person):
        self.check_private_state()
        candidate = self._plan_thermal_transition(person, 'abandon')
        result = self.people[person].actions.abandon()
        self.jobs.pop(person, None)
        self.motions.pop(person, None)
        self.ingestions.pop(person, None)
        self._commit_thermal_transition(person, candidate)
        if candidate is not None:
            self._thermal_motion_bindings.pop(person)
        return result

    def _rates(self):
        active = {}
        for person, job in sorted(self.jobs.items()):
            entry, source = self.people[person], self.sources[job.source_key]
            clock = entry.actions.clock
            if clock.action is None or clock.paused:
                continue
            self.check_motor_available(person)
            if entry.cell != source.cell:
                raise RuntimeError("An actor moved without a represented movement process")
            if clock.action.choice_ref != job.choice_ref:
                raise RuntimeError("The physical job does not match the selected action")
            free_mass = Fraction(entry.carrying_capacity_kg)-entry.load_exact_kg
            if free_mass < 0:
                raise CarriedMassModelUnavailable('Actual represented cargo exceeds the supplied carrying profile; rounded display mass cannot validate it')
            rate = job.rate.units_per_second if source.quantity > 0 and free_mass > 0 else 0.
            if rate and isinstance(source, PlantMassStock):
                event_at(self.now_seconds, source.quantity/Fraction(rate))
                event_at(self.now_seconds, free_mass/Fraction(rate))
            elif rate and (self.now_seconds + source.quantity / rate <= self.now_seconds
                         or self.now_seconds + free_mass / (source.material.mass_kg_per_unit * rate) <= self.now_seconds):
                # Numerical inability must not masquerade as a zero physical
                # collection rate or change what materials are available.
                raise ElapsedClockUnavailable("The elapsed clock cannot resolve this physical stock/load event; no zero yield or minimum work slice is fabricated")
            active[person] = rate
        return active

    def advance_to(self, target_seconds):
        self.check_private_state()
        from gastric_inflow import GastricLiquidFlow
        target = nonnegative(target_seconds)
        if target < self.now_seconds:
            raise ValueError("Time cannot move backwards")
        if self.nature.day != int(self.now_seconds // DAY_SECONDS):
            raise RuntimeError("Nature was advanced outside the shared action timeline")
        # The public boundary is a decision opportunity. Stop at the first
        # completion, depletion or full load; callers must decide what follows.
        # Daily nature boundaries are internal and grant no work allowance.
        while self.now_seconds < target:
            for source in self.sources.values():
                if isinstance(source, PlantMassStock) and (source.inventory is not getattr(self.nature.world, 'plant_matter', None)
                                                          or source.inventory.world is not self.nature.world):
                    raise PlantMatterUnavailable('World plant matter was replaced outside a represented biological transition')
            self._check_motions()
            rates = self._rates()
            nature_edge = (self.nature.day + 1) * DAY_SECONDS
            if nature_edge <= self.now_seconds:
                raise RuntimeError("Nature and action clocks are out of sync")
            end = min(target, nature_edge)
            opportunity = False
            event_times = []
            groups = {}
            active_ingestions = {}
            for person, job in self.ingestions.items():
                entry, clock = self.people[person], self.people[person].actions.clock
                if clock.action is None or clock.action.choice_ref != job.choice_ref:
                    raise RuntimeError('Ingestion does not match the selected action')
                if entry.materials.get(job.material.key) != job.material:
                    raise RuntimeError('Carried material properties changed outside ingestion')
                if clock.paused:
                    continue
                self.check_motor_available(person)
                depletion = job.depletion_at(self.now_seconds)
                if depletion is not None:
                    event_times.append(depletion)
                active_ingestions[person] = job
            for entry in self.people.values():
                clock = entry.actions.clock
                if clock.action is not None and not clock.paused:
                    event_times.append(clock.completion_time)
            for person, memory in self.memory_processes.items():
                if memory.now_seconds != self.now_seconds:
                    raise RuntimeError("Cognitive and world clocks are out of sync")
                memory.check_interval(self.now_seconds)
                if memory.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError("Actual sleep was changed outside the represented interruption path")
                    event_times.append(memory.pending.ready_at)
            for person, sense in self.load_senses.items():
                if sense.now_seconds != self.now_seconds:
                    raise RuntimeError("Sensory and world clocks are out of sync")
                load = self.people[person].load_kg
                sense.check_interval(self.now_seconds, load_before_kg=load, load_after_kg=load)
                if sense.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError("Actual sleep was changed outside the represented sensing interruption path")
                    event_times.append(sense.pending.ready_at)
            for person, store in self.working_stores.items():
                if store.now_seconds != self.now_seconds:
                    raise RuntimeError("Working-store and world clocks are out of sync")
                if store.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError("Actual sleep was changed outside the working-store interruption path")
                    event_times.append(store.pending.ready_at)
            for person, comparison in getattr(self, 'comparison_processes', {}).items():
                if comparison.now_seconds != self.now_seconds:
                    raise RuntimeError('Comparison and world clocks are out of sync')
                comparison.check_interval(self.now_seconds)
                if comparison.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError('Actual sleep changed outside the comparison interruption path')
                    event_times.append(comparison.pending.ready_at)
            for person, sense in getattr(self, 'thermal_senses', {}).items():
                sense.check_interval(self.now_seconds)
                if sense.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError('Actual sleep changed outside thermal-attention interruption')
                    event_times.append(sense.pending.ready_at)
            for person, sense in getattr(self, 'hunger_senses', {}).items():
                if sense.now_seconds != self.now_seconds:
                    raise RuntimeError('Hunger-sense and world clocks are out of sync')
                sense.check_interval(self.now_seconds)
                if sense.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError('Actual sleep changed outside hunger-attention interruption')
                    event_times.append(sense.pending.ready_at)
            for person, body in getattr(self, 'energy_bodies', {}).items():
                if body.now_seconds != self.now_seconds:
                    raise RuntimeError('Energy-body and world clocks are out of sync')
                if body.initial_lean_reserve_kcal > 0 and not body.dead:
                    # earliest possible death: all remaining fat + reserve at the current rate,
                    # ignoring energy still arriving from the gut (which can only delay it);
                    # the loop re-evaluates at that boundary, so the true time is found exactly
                    rate = body.profile.expenditure_kcal_per_second(self._activity_key(person))
                    remaining = float(body.store_kcal + body.lean_reserve_kcal)
                    if rate > 0 and remaining > 0:
                        event_times.append(self.now_seconds + remaining / rate)
            for person, body in self.water_bodies.items():
                if body.now_seconds != self.now_seconds:
                    raise RuntimeError('Water-body and world clocks are out of sync')
                if not body.dead:
                    rate = body.profile.net_loss_kg_per_second(self._activity_key(person))
                    remaining = float(body.lethal_deficit_kg() - body.deficit_kg)
                    if rate > 0 and remaining > 0:
                        event_times.append(self.now_seconds + remaining / rate)
                drink = self.drinks.get(person)
                if drink is not None and self._planned_drink(person, self.now_seconds + 1.) > 0:
                    # the moment the cap is reached is an event (drinking then yields nothing more)
                    left = float(drink['cap_kg'] - drink['drunk_kg'])
                    if left > 0:
                        event_times.append(self.now_seconds + left / self.DRINK_KG_PER_S)
            for person, sense in getattr(self, 'sight_senses', {}).items():
                sense.check_interval(self.now_seconds)
                if sense.pending is not None:
                    if self.is_asleep(person):
                        raise RuntimeError('Actual sleep changed outside sight interruption')
                    event_times.append(sense.pending.ready_at)
            for person in getattr(self, 'wake_thresholds', {}):
                wake_at = self._wake_time(person)
                if wake_at is not None and wake_at > self.now_seconds:
                    event_times.append(wake_at)
                drop_at = self._involuntary_sleep_time(person)
                if drop_at is not None and drop_at > self.now_seconds:
                    event_times.append(drop_at)
                # drowsiness: the moment sleep first becomes possible (S reaches H(t)) interrupts a running act
                if not self._drowsy_flags.get(person):
                    drowsy_at = self._involuntary_sleep_time(person, margin=0.)
                    if drowsy_at is not None and drowsy_at > self.now_seconds:
                        event_times.append(drowsy_at)
            for person, rate in rates.items():
                entry, job = self.people[person], self.jobs[person]
                clock = entry.actions.clock
                if rate > 0:
                    source = self.sources[job.source_key]
                    remaining_units = ((Fraction(entry.carrying_capacity_kg)-entry.load_exact_kg)
                                       / Fraction(source.material.mass_kg_per_unit))
                    event_times.append(event_at(self.now_seconds, remaining_units/Fraction(rate))
                        if isinstance(source, PlantMassStock) else self.now_seconds + remaining_units / rate)
                    groups.setdefault(job.source_key, []).append((person, rate))
            for key, members in groups.items():
                source = self.sources[key]
                event_times.append(event_at(self.now_seconds, source.quantity/sum((Fraction(r) for _, r in members), Fraction(0)))
                    if isinstance(source, PlantMassStock) else self.now_seconds + source.quantity/math.fsum(r for _, r in members))
            if event_times:
                event = min(event_times)
                if event <= end:
                    end, opportunity = event, True
            elapsed = end - self.now_seconds
            if elapsed <= 0:
                raise ElapsedClockUnavailable("The elapsed clock cannot resolve the next physical event; no stalled decision loop or minimum work slice is fabricated")
            plans, collection_mass_times = {}, {}
            for key, members in groups.items():
                source = self.sources[key]
                if isinstance(source, PlantMassStock):
                    dt = Fraction(end)-Fraction(self.now_seconds)
                    physical = source.plan_harvest(members, elapsed=dt,
                        free_mass={p: Fraction(self.people[p].carrying_capacity_kg)-self.people[p].load_exact_kg for p, _ in members})
                    desired, total = physical.allocations, physical.total
                    for person, added_mass_time in physical.added_mass_time:
                        collection_mass_times[person] = self.people[person].load_exact_kg*dt+added_mass_time
                else:
                    desired = [(p, r * elapsed) for p, r in members]
                    total = math.fsum(amount for _, amount in desired)
                plans[key] = desired, total
            next_physical_ordinal = len(self.outcomes)+1
            progress_plans = {}
            for person, entry in self.people.items():
                if entry.actions.clock.now_seconds != self.now_seconds:
                    raise RuntimeError("Individual and world clocks are out of sync")
                progress = entry.actions.check_interval(end)
                progress_plans[person] = progress
                if self._preview_physical_move(person, progress, ordinal=next_physical_ordinal) is not None:
                    next_physical_ordinal += 1
            for process in self.sleep_processes.values():
                if process.now_seconds != self.now_seconds:
                    raise RuntimeError("Bodily and world clocks are out of sync")
            for process in getattr(self, 'native_water', {}).values():
                if process.now_seconds != self.now_seconds:
                    raise RuntimeError('Native-water and world clocks are out of sync')
                process.check_interval(end)
            for person, process in self.gastric_boluses.items():
                if process.body is not self.intake_bodies.get(person) or process.now_seconds != self.now_seconds:
                    raise RuntimeError('Gastric body ownership and the shared clock must agree')
                if type(process) is not GastricLiquidFlow:
                    process.check_interval(end)
            for store in self.working_stores.values():
                store.check_interval(end)
            for person, comparison in getattr(self, 'comparison_processes', {}).items():
                event = comparison.preview_completion(end)
                if event is not None:
                    self.people[person].actions.experiences.check_append(
                        f"comparison:{person}:{len(comparison.history)+1}", event.end_at,
                        'cognitive-completion', comparison.profile.source_ref,
                        event.started_at, event.content)
            trajectory_plans = self._preview_thermal_trajectories(end, progress_plans)
            thermal_plans = {person: body.check_interval(end, trajectory=trajectory_plans[person])
                             if person in trajectory_plans else body.check_interval(end)
                             for person, body in getattr(self, 'thermal_bodies', {}).items()}
            for person, sense in getattr(self, 'thermal_senses', {}).items():
                event = sense.preview_completion(end, self._thermal_snapshot(person, thermal_plans[person]))
                if event is not None:
                    self.people[person].actions.experiences.check_append(
                        f'thermal:{person}:{len(sense.history)+1}', event.end_at, 'observation',
                        sense.profile.source_ref, event.started_at, event.content)
            # Cognitive completion and its recorder must both be admitted
            # before any actor/body/source advances. The selected private
            # trace stays inside the backend plan, never a mind message.
            memory_plans, memory_records, association_plans = {}, {}, {}
            for person, memory in self.memory_processes.items():
                plan = memory.preview_completion(end, _driver=self._memory_driver(person))
                memory_plans[person] = plan
                learned = getattr(self, 'learned_contexts', {}).get(person)
                if learned is not None:
                    association_plans[person] = learned.preview_completion(plan, _driver=self._memory_driver(person))
                event = plan.event
                if event is not None:
                    kind = 'recollection' if event.operation == 'recall' else 'cognitive-completion'
                    arguments = (f'cognition:{person}:{len(memory.history)+1}', event.end_at, kind,
                                 memory.profile.source_ref, event.started_at, event.content)
                    self.people[person].actions.experiences.check_append(*arguments)
                    memory_records[person] = arguments
            # Preview actual source rounding and receiving-inventory rounding
            # before any actor/body clock commits. Do not turn an unrepresentable
            # capacity intersection into extra cargo, reduced yield or a new rate.
            for key, (desired, total) in plans.items():
                source = self.sources[key]
                removed = source.preview_debit(min(total, source.quantity))
                scale = removed/total if total else 0.
                for person, amount in desired:
                    entry = self.people[person]
                    existing = entry.inventory.get(source.material.key, 0.)
                    actual = amount*scale
                    received = (Fraction(existing)+actual if isinstance(source, PlantMassStock)
                                else existing + (Fraction(actual) if type(existing) is Fraction else actual))
                    projected_mass = (entry.load_exact_kg
                        + (Fraction(received)-Fraction(existing))*Fraction(source.material.mass_kg_per_unit))
                    if projected_mass > Fraction(entry.carrying_capacity_kg):
                        raise CarriedMassModelUnavailable('The rounded stock/time intersection would exceed the physical carrying profile; no extra load or replacement rate is committed')
                    if person in collection_mass_times and person in self.load_senses:
                        predicted = math.fsum((received if k == source.material.key else units)*entry.materials[k].mass_kg_per_unit
                            for k, units in {**entry.inventory, source.material.key: received}.items())
                        self.load_senses[person].check_interval(end, load_before_kg=entry.load_kg,
                            load_after_kg=predicted, mass_time_kg_seconds=collection_mass_times[person])
            intake_plans = {}
            intake_mass_times = {}
            for person, job in active_ingestions.items():
                entry = self.people[person]
                plan = job.plan(carried_units=entry.inventory.get(job.material.key, 0.),
                                start_seconds=self.now_seconds, end_seconds=end)
                self.intake_bodies[person].check_transfer(job.material, plan[1])
                intake_plans[person] = plan
                dt = Fraction(end)-Fraction(self.now_seconds)
                other_mass = sum((Fraction(units)*Fraction(entry.materials[key].mass_kg_per_unit)
                                  for key, units in entry.inventory.items() if key != job.material.key), Fraction(0))
                integrated = job.cargo_mass_time(dt)+other_mass*dt
                intake_mass_times[person] = integrated
                sense = self.load_senses.get(person)
                if sense is not None:
                    predicted_load = math.fsum(float(plan[0].remaining_units)*job.material.mass_kg_per_unit
                        if key == job.material.key else units*entry.materials[key].mass_kg_per_unit
                        for key, units in entry.inventory.items())
                    sense.check_interval(end, load_before_kg=entry.load_kg, load_after_kg=predicted_load,
                                         mass_time_kg_seconds=integrated)
            energy_plans, energy_swallowed = {}, {}
            for person, body in getattr(self, 'energy_bodies', {}).items():
                energy_plans[person] = (body.check_interval(end, activity_key=self._activity_key(person))
                                        if not self.is_dead(person) else None)
                job_plan = intake_plans.get(person)
                energy_swallowed[person] = (body.check_swallow(job_plan[0].material, job_plan[1])
                                            if job_plan is not None else Fraction(0))
            water_plans, water_drunk, water_food = {}, {}, {}
            for person, body in self.water_bodies.items():
                dead = self.is_dead(person)
                water_plans[person] = body.check_interval(end, activity_key=self._activity_key(person)) if not dead else None
                water_drunk[person] = self._planned_drink(person, end) if not dead else Fraction(0)
                job_plan = intake_plans.get(person)
                water_food[person] = (body.check_food(job_plan[0].material, job_plan[1])
                                      if job_plan is not None and not dead else Fraction(0))
            # felt want for company over this interval: company as at its start (pure, from the social law)
            social_plans = {person: self._planned_social_craving(person, end) for person in self.social_states
                            if not self.is_dead(person)}
            hunger_events = {}
            for person, sense in getattr(self, 'hunger_senses', {}).items():
                body = self.energy_bodies[person]
                if self.is_dead(person):
                    continue
                snapshot = body.preview_snapshot(energy_plans[person], energy_swallowed[person])
                snapshot = dataclasses.replace(snapshot, sleep_pressure=self._planned_sleep_pressure(person, end),
                                               social_craving=self._planned_social_craving(person, end))
                water = self.water_bodies.get(person)
                if water is not None and not water.dead:
                    snapshot = dataclasses.replace(snapshot, water=water.preview_snapshot(
                        water_plans[person], water_drunk[person], water_food[person]))
                event = sense.preview_completion(end, snapshot)
                if event is not None:
                    self.people[person].actions.experiences.check_append(
                        f'hunger:{person}:{len(sense.history)+1}', event.end_at, 'observation',
                        sense.profile.source_ref, event.started_at, event.content)
                    hunger_events[person] = event
            sight_events = {}
            for person, sense in getattr(self, 'sight_senses', {}).items():
                if self.is_dead(person):
                    continue
                # the pose at the end of the interval, from the planned progress (pure preview)
                # (a paused walk has a motion but no progress: the person stands where it stopped)
                # (what is seen is computed only when the look actually completes at `end`: the line-of-sight
                # traces are the dearest thing in a long run, and an unfinished look needs none)
                ready = sense.pending is not None and end >= sense.pending.ready_at
                event = sense.preview_completion(end, self._seen_by(person, self._pose_of(person, progress_plans), progress_plans)
                                                 if ready else [])
                if event is not None:
                    self.people[person].actions.experiences.check_append(
                        f'sight:{person}:{len(sense.history)+1}', event.end_at, 'observation',
                        sense.profile.source_ref, event.started_at, event.content)
                    sight_events[person] = event
            gastric_plans = {}
            for person, process in self.gastric_boluses.items():
                if type(process) is GastricLiquidFlow:
                    job = active_ingestions.get(person)
                    if job is None:
                        gastric_plans[person] = process.plan_interval(end)
                    else:
                        rate = Fraction(job.profile.mass_kg_per_second)/Fraction(job.material.mass_kg_per_unit)
                        gastric_plans[person] = process.plan_interval(end, incoming_material=job.material,
                            incoming_units=intake_plans[person][1], units_per_second=rate)
            for person, entry in self.people.items():
                result = entry.actions.advance_to(end)
                self._move_performed(person, result)
            loads_before = {person: self.people[person].load_kg for person in self.load_senses}
            for process in self.sleep_processes.values():
                process.advance_to(end)
            for process in getattr(self, 'native_water', {}).values():
                process.advance_to(end)
            for person, body in getattr(self, 'thermal_bodies', {}).items():
                if person in trajectory_plans:
                    body.advance_to(end, trajectory=trajectory_plans[person])
                    self.thermal_trajectories[person] = body.trajectory
                    if person not in self.motions:
                        self._thermal_motion_bindings.pop(person, None)
                else:
                    body.advance_to(end)
            for person, sense in getattr(self, 'thermal_senses', {}).items():
                event = sense.advance_to(end, self._thermal_snapshot(person, thermal_plans[person]))
                if event is not None:
                    self.people[person].actions.experiences._append(
                        f'thermal:{person}:{len(sense.history)}', event.end_at, 'observation',
                        sense.profile.source_ref, event.started_at, event.content)
            for process in self.gastric_boluses.values():
                if type(process) is not GastricLiquidFlow:
                    process.advance_to(end)
            for person, memory in self.memory_processes.items():
                learned = getattr(self, 'learned_contexts', {}).get(person)
                event = (learned.commit_completion(association_plans[person], _driver=self._memory_driver(person))
                         if learned is not None else memory.commit_completion(memory_plans[person], _driver=self._memory_driver(person)))
                if event is not None:
                    self.people[person].actions.experiences._append(*memory_records[person])
            for person, comparison in getattr(self, 'comparison_processes', {}).items():
                event = comparison.advance_to(end)
                if event is not None:
                    self.people[person].actions.experiences._append(
                        f"comparison:{person}:{len(comparison.history)}", event.end_at, 'cognitive-completion',
                        comparison.profile.source_ref, event.started_at, event.content)
            for person, store in self.working_stores.items():
                event = store.advance_to(end)
                if event is not None:
                    kind = "recollection" if event.operation == "retrieve" else "cognitive-completion"
                    self.people[person].actions.experiences._append(
                        f"working:{person}:{len(store.history)}", event.end_at, kind,
                        store.profile.source_ref, event.started_at, event.content)
            for key, (desired, total) in plans.items():
                source = self.sources[key]
                removed = source.debit(min(total, source.quantity))
                scale = removed / total if total else 0.
                for person, amount in desired:
                    actual = amount * scale
                    entry, job = self.people[person], self.jobs[person]
                    existing = entry.inventory.get(source.material.key, 0.)
                    entry.inventory[source.material.key] = (Fraction(existing)+actual if isinstance(source, PlantMassStock)
                        else existing + (Fraction(actual) if type(existing) is Fraction else actual))
                    outcome = dict(person=person, choice_ref=job.choice_ref, source=key,
                                   material=source.material.key, unit=source.material.unit,
                                   amount=float(actual), start_seconds=self.now_seconds, end_seconds=end,
                                   physical_rate_ref=job.rate.source_ref)
                    if isinstance(source, PlantMassStock):
                        outcome['exact_removed_units'] = str(actual)
                    self.outcomes.append(outcome)
                    entry.actions.experiences._append(
                        f"physical:{person}:{len(self.outcomes)}", end, "physical-outcome",
                        job.choice_ref, self.now_seconds, outcome)
            for person, (job, removed) in intake_plans.items():
                entry = self.people[person]
                self.intake_bodies[person].accept(job.material, removed)
                entry.inventory[job.material.key] = job.remaining_units
                self.ingestions[person] = job
                if removed:
                    outcome = dict(person=person, choice_ref=job.choice_ref, action='ingest-carried',
                        material=job.material.key, amount=float(removed), unit=job.material.unit,
                        exact_removed_units=str(removed), start_seconds=self.now_seconds, end_seconds=end,
                        physical_profile_ref=job.profile.source_ref)
                    self.outcomes.append(outcome)
                    entry.actions.experiences._append(f'physical:{person}:{len(self.outcomes)}', end,
                        'physical-outcome', job.choice_ref, self.now_seconds, outcome)
            for person, plan in gastric_plans.items():
                self.gastric_boluses[person].commit(plan)
            for person, body in getattr(self, 'energy_bodies', {}).items():
                if self.is_dead(person):
                    body.now_seconds = end   # a dead body keeps the shared clock, nothing else
                    continue
                body.advance_to(end, activity_key=energy_plans[person].activity_key)
                job_plan = intake_plans.get(person)
                if job_plan is not None and job_plan[1]:
                    body.accept_swallowed(job_plan[0].material, job_plan[1])
                if body.dead:
                    # death: any running action, attention or sleep ends; nothing is assigned after
                    clock = self.people[person].actions.clock
                    if clock.action is not None:
                        self.people[person].actions.abandon()
                        self.jobs.pop(person, None); self.motions.pop(person, None); self.ingestions.pop(person, None)
                    sense = self.hunger_senses.get(person)
                    if sense is not None and sense.pending is not None:
                        sense.cancel(source_ref='death')
            for person, body in self.water_bodies.items():
                if water_plans[person] is None:      # dead at the interval's start
                    body.now_seconds = end
                    continue
                body.advance_to(end, activity_key=water_plans[person].activity_key)
                if water_drunk[person]:
                    body.accept_drink(water_drunk[person])
                    self.drinks[person]['drunk_kg'] += water_drunk[person]
                if water_food[person]:
                    body.accept_food(intake_plans[person][0].material, intake_plans[person][1])
                if body.dead:
                    clock = self.people[person].actions.clock
                    if clock.action is not None:
                        self.people[person].actions.abandon()
                        self.jobs.pop(person, None); self.motions.pop(person, None); self.ingestions.pop(person, None)
                    self.drinks.pop(person, None)
                    sense = getattr(self, 'hunger_senses', {}).get(person)
                    if sense is not None and sense.pending is not None:
                        sense.cancel(source_ref='death')
            for person in list(self.drinks):
                clock = self.people[person].actions.clock
                if clock.action is None or clock.action.choice_ref != self.drinks[person]['choice_ref']:
                    self.drinks.pop(person)      # the drinking act ended (or was abandoned)
            for person, sense in getattr(self, 'sight_senses', {}).items():
                if self.is_dead(person):
                    sense.now_seconds = end
                    continue
                ready = sense.pending is not None and end >= sense.pending.ready_at
                event = sense.advance_to(end, self._seen_by(person) if ready else [])
                if event is not None:
                    self.people[person].actions.experiences._append(
                        f'sight:{person}:{len(sense.history)}', event.end_at, 'observation',
                        sense.profile.source_ref, event.started_at, event.content)
            for person, sense in getattr(self, 'hunger_senses', {}).items():
                if self.is_dead(person):
                    sense.now_seconds = end
                    continue
                snapshot = self.energy_bodies[person].snapshot()
                process = self.sleep_processes.get(person)
                if process is not None:
                    snapshot = dataclasses.replace(snapshot, sleep_pressure=process.s)
                social = self.social_states.get(person)
                if social is not None:
                    snapshot = dataclasses.replace(snapshot, social_craving=social_plans[person])
                water = self.water_bodies.get(person)
                if water is not None:
                    snapshot = dataclasses.replace(snapshot, water=water.snapshot())
                event = sense.advance_to(end, snapshot)
                if event is not None:
                    self.people[person].actions.experiences._append(
                        f'hunger:{person}:{len(sense.history)}', event.end_at, 'observation',
                        sense.profile.source_ref, event.started_at, event.content)
            for person, sense in self.load_senses.items():
                event = sense.advance_to(end, load_before_kg=loads_before[person], load_after_kg=self.people[person].load_kg,
                                         mass_time_kg_seconds=intake_mass_times.get(person, collection_mass_times.get(person)))
                if event is not None:
                    self.people[person].actions.experiences._append(
                        f"sense:{person}:{len(sense.history)}", event.end_at, "observation",
                        sense.profile.source_ref, event.started_at, event.content)
            for person, craving in social_plans.items():
                state = self.social_states[person]
                state.craving_mm, state.now_seconds = craving, end
            for person, state in self.social_states.items():
                if self.is_dead(person):
                    state.now_seconds = end
            self.now_seconds = end
            if self.utterances:
                self._deliver_speech(end)
            if self.gifts:
                self._deliver_gifts(end)
            for person, thresholds in getattr(self, 'wake_thresholds', {}).items():
                process = self.sleep_processes[person]
                if process.sleeping and process.s <= thresholds.lower(self.now_seconds) * (1 + 1e-9):
                    self.set_actual_sleep(person, False, source_ref=thresholds.source_ref)
                    opportunity = True
                elif (not process.sleeping and not self.is_dead(person)
                      and process.s >= thresholds.upper(self.now_seconds) + self.INVOLUNTARY_SLEEP_MARGIN - 1e-9):
                    # the body falls asleep on its own; any running act is paused by the engine
                    self.set_actual_sleep(person, True, source_ref='involuntary-sleep-onset')
                    opportunity = True
                elif (not process.sleeping and not self.is_dead(person) and not self._drowsy_flags.get(person)
                      and process.s >= thresholds.upper(self.now_seconds) - 1e-9):
                    # Mind-loop v1 (Claude, Oct 20): drowsiness. Sleep has just become possible (S >= H(t)).
                    # A running act is paused by the body (the person stops what it is doing and will
                    # decide afresh: lie down, or carry on until the body drops off at H + margin).
                    # Once per waking period; the flag clears when the person actually sleeps.
                    self._drowsy_flags[person] = True
                    clock = self.people[person].actions.clock
                    if clock.action is not None and not clock.paused:
                        self.pause(person)
                        self.people[person].actions.experiences._append(
                            f'drowsy:{person}:{self._drowsy_counts.get(person, 0) + 1}', self.now_seconds, 'observation',
                            'drowsiness: S reached H(t) (two-process model)', self.now_seconds,
                            dict(sensation='drowsy', interrupted=clock.action.key))
                        self._drowsy_counts[person] = self._drowsy_counts.get(person, 0) + 1
                    opportunity = True
            for person in list(self.ingestions):
                if self.people[person].actions.clock.action is None:
                    self.ingestions.pop(person)
            for person in list(self.jobs):
                if self.people[person].actions.clock.action is None:
                    self.jobs.pop(person)
            if end == nature_edge:
                self.nature.step()
            if opportunity:
                return self.now_seconds
        return self.now_seconds
