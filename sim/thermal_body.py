"""Owned passive heat exchange, not metabolism, thermoregulation or sensation.

The supplied native mass is divided into a core and explicit skin regions.
Constant supplied heat capacities/conductances, convection and gray-body
radiation define a deliberately reduced physical candidate. A fixed bath
or explicit static spatial scene is an external thermal reservoir, not an inference that air equals skin or
mean radiant temperature. No work/metabolic heat, sweating, gut enthalpy,
autonomic response, clothing, choice, neural signal or feeling is invented.

Stolwijk1971 NASA CR-1855 supports compartmental energy accounting, not human
calibration of this reduced model. No standard-man coefficients are copied.
Numerical integration and separate boundary-flux quadrature restart only
from the original physical state, never from observer-dependent increments.
Spatial replay follows actual canonical movement epochs, not inspected poses.
"""
from dataclasses import dataclass, fields, is_dataclass, replace
from fractions import Fraction
import math
import warnings

from scipy.integrate import IntegrationWarning, quad, solve_ivp

from body_mass import BodyMass
from affine_thermal_scene import AffineThermalScene
from performed_trajectory import (OwnedTrajectory, Pose, MotionEpoch,
                                  PausedMotion, StationaryEpoch)
from personal_experience import _reference, _time


class ThermalModelUnavailable(RuntimeError):
    pass


# SI-defined sigma = 2*pi**5*k_B**4/(15*h**3*c**2), rounded here to the stated
# decimal digits; this finite representation is not exact-real arithmetic or
# a tissue/body coefficient. NIST value:
# https://physics.nist.gov/cgi-bin/cuu/Value?sigma%7Csearch_for=stefan+boltzmann
STEFAN_BOLTZMANN_W_PER_M2_K4 = Fraction('5.670374419e-8')
_SOLVER_RTOL, _TEMPERATURE_ATOL = 1.e-11, 1.e-10
_QUADRATURE_ATOL_J, _QUADRATURE_RTOL = 1.e-7, 1.e-11


def _finite(value, *, positive=False, nonnegative=False):
    if type(value) not in (int, float):
        raise ValueError('An explicit finite physical number is required')
    try:
        value = float(value)
    except OverflowError as exc:
        raise ValueError('An explicit finite physical number is required') from exc
    if (not math.isfinite(value) or (positive and value <= 0)
            or (nonnegative and value < 0)):
        raise ValueError('A finite physical quantity in the stated domain is required')
    return value


def _mass(value):
    if type(value) not in (int, str, Fraction):
        raise ValueError('Explicit positive rational or decimal-string native mass is required')
    try:
        mass = Fraction(value)
        valid = mass > 0 and math.isfinite(float(mass))
    except (ValueError, ZeroDivisionError, OverflowError) as exc:
        raise ValueError('Explicit positive finite native mass is required') from exc
    if not valid:
        raise ValueError('Explicit positive finite native mass is required')
    return mass


def _resolved(value):
    try:
        result = float(value)
    except OverflowError as exc:
        raise ThermalModelUnavailable('Thermal quantities exceed represented numerical range') from exc
    if not math.isfinite(result) or (value != 0 and result == 0):
        raise ThermalModelUnavailable('Thermal quantities cannot be resolved; no zero or clipped transfer is supplied')
    return result


def _signature(value):
    return tuple(getattr(value, field) for field in value.__dataclass_fields__)


def _deep_signature(value):
    """Capture immutable values, including nested field/epoch contents."""
    if is_dataclass(value):
        return (type(value), tuple((field.name, _deep_signature(getattr(value, field.name)))
                                   for field in fields(value)))
    if type(value) is tuple:
        return (tuple, tuple(_deep_signature(item) for item in value))
    return (type(value), value)


def _checked_trajectory(value):
    """Revalidate typed epoch contents without retaining callbacks or views."""
    if type(value) is not OwnedTrajectory or type(value.epochs) is not tuple:
        raise ThermalModelUnavailable('A typed immutable separately owned thermal trajectory is required')
    try:
        epochs = []
        for epoch in value.epochs:
            if type(epoch) is MotionEpoch:
                epochs.append(replace(epoch))  # revalidates/copies the selected motor law
            elif type(epoch) is StationaryEpoch:
                pose = Pose(epoch.pose.x_m, epoch.pose.z_m, epoch.pose.heading_radians)
                paused = epoch.paused_motion
                if paused is not None:
                    if type(paused) is not PausedMotion:
                        raise ValueError('An actual typed paused motion is required')
                    paused = PausedMotion(paused.motion, paused.performed_seconds)
                epochs.append(replace(epoch, pose=pose, paused_motion=paused))
            else:
                raise ValueError('Unknown physical epoch')
        origin_pose = Pose(value.origin_pose.x_m, value.origin_pose.z_m, value.origin_pose.heading_radians)
        checked = replace(value, origin_pose=origin_pose, epochs=tuple(epochs))
    except (ValueError, TypeError, AttributeError, OverflowError) as exc:
        raise ThermalModelUnavailable('The spatial thermal trajectory is malformed or outside its physical domain') from exc
    if _deep_signature(checked) != _deep_signature(value):
        raise ThermalModelUnavailable('The spatial thermal trajectory no longer retains its validated representation')
    return value


@dataclass(frozen=True)
class ThermalSkinInitialization:
    site: str
    mass_kg: Fraction
    specific_heat_j_per_kg_k: float
    temperature_kelvin: float

    def __post_init__(self):
        _reference(self.site)
        object.__setattr__(self, 'mass_kg', _mass(self.mass_kg))
        for key in ('specific_heat_j_per_kg_k', 'temperature_kelvin'):
            object.__setattr__(self, key, _finite(getattr(self, key), positive=True))


@dataclass(frozen=True)
class ThermalBodyInitialization:
    core_mass_kg: Fraction
    core_specific_heat_j_per_kg_k: float
    core_temperature_kelvin: float
    skin_regions: tuple
    source_ref: str
    applicability: str

    def __post_init__(self):
        object.__setattr__(self, 'core_mass_kg', _mass(self.core_mass_kg))
        for key in ('core_specific_heat_j_per_kg_k', 'core_temperature_kelvin'):
            object.__setattr__(self, key, _finite(getattr(self, key), positive=True))
        regions = tuple(self.skin_regions)
        if (not regions or any(type(region) is not ThermalSkinInitialization for region in regions)
                or len({region.site for region in regions}) != len(regions)):
            raise ValueError('Distinct explicitly initialized skin regions are required')
        object.__setattr__(self, 'skin_regions', tuple(sorted(regions, key=lambda r: r.site)))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class SkinHeatExchange:
    site: str
    core_skin_conductance_w_per_k: float
    area_m2: float
    convective_heat_transfer_w_per_m2_k: float
    emissivity: float

    def __post_init__(self):
        _reference(self.site)
        object.__setattr__(self, 'area_m2', _finite(self.area_m2, positive=True))
        for key in ('core_skin_conductance_w_per_k', 'convective_heat_transfer_w_per_m2_k', 'emissivity'):
            object.__setattr__(self, key, _finite(getattr(self, key), nonnegative=True))
        if self.emissivity > 1:
            raise ValueError('Gray-body emissivity must be between zero and one')


@dataclass(frozen=True)
class PassiveThermalProfile:
    regions: tuple
    valid_for_seconds: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        regions = tuple(self.regions)
        if (not regions or any(type(region) is not SkinHeatExchange for region in regions)
                or len({region.site for region in regions}) != len(regions)):
            raise ValueError('Distinct explicitly supplied skin exchange boundaries are required')
        object.__setattr__(self, 'regions', tuple(sorted(regions, key=lambda r: r.site)))
        object.__setattr__(self, 'valid_for_seconds', _finite(self.valid_for_seconds, positive=True))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class ThermalEnvironment:
    air_temperature_kelvin: float
    radiant_temperature_kelvin: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for key in ('air_temperature_kelvin', 'radiant_temperature_kelvin'):
            object.__setattr__(self, key, _finite(getattr(self, key), positive=True))
        _reference(self.source_ref)
        _reference(self.applicability)


@dataclass(frozen=True)
class ThermalStateSnapshot:
    person: int
    at_seconds: float
    site: str
    local_skin_celsius: float
    mean_skin_celsius: float
    core_celsius: float
    skin_rate_celsius_per_second: float
    core_rate_celsius_per_second: float
    measurement_basis_ref: str


@dataclass(frozen=True)
class ThermalState:
    person: int
    at_seconds: float
    core_temperature_kelvin: float
    skin_temperatures_kelvin: tuple
    core_rate_kelvin_per_second: float
    skin_rates_kelvin_per_second: tuple
    stored_energy_change_j: Fraction
    environment_heat_into_body_j: float
    energy_residual_j: float
    energy_tolerance_j: float
    quadrature_error_estimate_j: float

    def snapshot(self, site, *, mean_skin_weights, measurement_basis_ref):
        """Backend measurement-protocol adapter, never automatic mind input.

        A supplied seven-site protocol is not an equal regional average or a
        geometric whole-skin integral. No missing site/weight is filled in.
        """
        _reference(site)
        _reference(measurement_basis_ref)
        temperatures, rates = dict(self.skin_temperatures_kelvin), dict(self.skin_rates_kelvin_per_second)
        if site not in temperatures:
            raise ValueError('The requested local skin site is not represented')
        weights, seen = [], set()
        for key, value in mean_skin_weights:
            if key not in temperatures or key in seen:
                raise ValueError('Distinct actually represented skin sites are required for the measurement protocol')
            seen.add(key)
            weights.append((key, _mass(value)))
        if not weights or sum((weight for _, weight in weights), Fraction(0)) != 1:
            raise ValueError('Explicit positive measurement weights must sum exactly to one')
        offset = Fraction('273.15')
        local = _resolved(Fraction(temperatures[site])-offset)
        mean = _resolved(sum((Fraction(temperatures[key])*weight for key, weight in weights), Fraction(0))-offset)
        core = _resolved(Fraction(self.core_temperature_kelvin)-offset)
        return ThermalStateSnapshot(self.person, self.at_seconds, site, local, mean, core,
                                    rates[site], self.core_rate_kelvin_per_second, measurement_basis_ref)


class ThermalBody:
    """A separately owned passive thermal partition of existing native mass."""
    def __init__(self, person, *, body_mass, initialization, profile, environment, now_seconds, trajectory=None):
        if type(person) is not int or type(body_mass) is not BodyMass or body_mass.person != person:
            raise ValueError('The original separately owned body-mass account is required')
        if (type(initialization) is not ThermalBodyInitialization or type(profile) is not PassiveThermalProfile
                or type(environment) not in (ThermalEnvironment, AffineThermalScene)):
            raise ValueError('Explicit thermal initialization, physical exchange profile and shared bath are required')
        now = _time(now_seconds)
        if now < body_mass.initialization.at_seconds:
            raise ValueError('Thermal initialization cannot precede the body-mass measurement')
        body_mass.check_body(body_mass.body)
        native = body_mass.initialization.other_initial_body_mass_kg
        if initialization.core_mass_kg+sum((r.mass_kg for r in initialization.skin_regions), Fraction(0)) != native:
            raise ThermalModelUnavailable('Thermal native mass portions must partition existing native body mass exactly; no new body mass is supplied')
        if tuple(r.site for r in initialization.skin_regions) != tuple(r.site for r in profile.regions):
            raise ValueError('Every initialized skin region needs its own matching physical exchange boundary')
        if type(environment) is ThermalEnvironment:
            if trajectory is not None:
                raise ValueError('A fixed bath does not imply a spatial trajectory')
        else:
            _checked_trajectory(trajectory)
            if (trajectory.person != person or trajectory.origin_seconds != Fraction(now)
                    or trajectory.committed_until_seconds != Fraction(now)
                    or len(trajectory.epochs) != 1
                    or type(trajectory.epochs[0]) is not StationaryEpoch
                    or trajectory.epochs[0].transition_kind != 'origin'):
                raise ThermalModelUnavailable('A spatial body must begin with its actual current stationary origin, not fabricated historical exposure')
        self.person, self.body_mass = person, body_mass
        self.initialization, self.profile, self.environment = initialization, profile, environment
        self.trajectory = trajectory
        self._committed_trajectory = trajectory
        self._trajectory_signature = _deep_signature(trajectory)
        self._scene_signature = _deep_signature(environment)
        self._original_air_field = environment.air_field if type(environment) is AffineThermalScene else None
        self._original_radiant_field = environment.radiant_field if type(environment) is AffineThermalScene else None
        self.origin_seconds = self.now_seconds = now
        self._owner, self._origin, self._native_mass = person, now, native
        self._original_body_mass, self._original_swallowed_body = body_mass, body_mass.body
        self._body_initialization = body_mass.initialization
        self._body_initial_signature, self._body_measurement_signature = _signature(body_mass.initialization), _signature(body_mass.initialization.measurement)
        self._original_initialization, self._original_profile, self._original_environment = initialization, profile, environment
        self._initial_signature, self._profile_signature, self._environment_signature = _signature(initialization), _signature(profile), _signature(environment)
        self._region_initial_signatures = tuple(_signature(r) for r in initialization.skin_regions)
        self._region_exchange_signatures = tuple(_signature(r) for r in profile.regions)
        self._capacities = (initialization.core_mass_kg*Fraction(initialization.core_specific_heat_j_per_kg_k),
                           *(r.mass_kg*Fraction(r.specific_heat_j_per_kg_k) for r in initialization.skin_regions))
        for capacity in self._capacities:
            if _resolved(capacity) <= 0:
                raise ThermalModelUnavailable('Positive thermal capacity must be numerically represented')
        self._initial_temperatures = (initialization.core_temperature_kelvin,
                                      *(r.temperature_kelvin for r in initialization.skin_regions))
        boundary = self._boundary_for(trajectory, Fraction(now)) if trajectory is not None else None
        self._state = self._state_for(now, self._initial_temperatures, 0., 0., boundary=boundary)
        self._committed_state, self._committed_signature = self._state, _signature(self._state)

    def check_body(self, expected_body_mass):
        required = ('_owner', '_origin', '_native_mass', '_original_body_mass', '_original_swallowed_body',
                    '_body_initialization', '_body_initial_signature', '_body_measurement_signature',
                    '_original_initialization', '_original_profile', '_original_environment', '_initial_signature',
                    '_profile_signature', '_environment_signature', '_region_initial_signatures',
                    '_region_exchange_signatures', '_capacities', '_initial_temperatures',
                    '_state', '_committed_state', '_committed_signature')
        if any(not hasattr(self, name) for name in required):
            raise ThermalModelUnavailable('Old/incomplete thermal state cannot inherit a fabricated physical initialization')
        if (type(self.person) is not int or self.person != self._owner or self.body_mass is not expected_body_mass
                or self.body_mass is not self._original_body_mass or type(self.body_mass) is not BodyMass
                or self.body_mass.person != self.person or self.body_mass.initialization is not self._body_initialization
                or _signature(self.body_mass.initialization) != self._body_initial_signature
                or _signature(self.body_mass.initialization.measurement) != self._body_measurement_signature
                or self.body_mass.initialization.other_initial_body_mass_kg != self._native_mass):
            raise ThermalModelUnavailable('Thermal state belongs to its original measured native body and owner')
        self.body_mass.check_body(self._original_swallowed_body)
        if (self.initialization is not self._original_initialization or self.profile is not self._original_profile
                or self.environment is not self._original_environment or _signature(self.initialization) != self._initial_signature
                or _signature(self.profile) != self._profile_signature or _signature(self.environment) != self._environment_signature
                or tuple(_signature(r) for r in self.initialization.skin_regions) != self._region_initial_signatures
                or tuple(_signature(r) for r in self.profile.regions) != self._region_exchange_signatures):
            raise ThermalModelUnavailable('Thermal initialization/profile/fixed environment changed outside a represented physical process')
        capacities = (self.initialization.core_mass_kg*Fraction(self.initialization.core_specific_heat_j_per_kg_k),
                      *(r.mass_kg*Fraction(r.specific_heat_j_per_kg_k) for r in self.initialization.skin_regions))
        temperatures = (self.initialization.core_temperature_kelvin,
                        *(r.temperature_kelvin for r in self.initialization.skin_regions))
        if self._capacities != capacities or self._initial_temperatures != temperatures:
            raise ThermalModelUnavailable('Derived thermal capacities or fixed-origin temperatures changed outside the represented initialization')
        if (self.origin_seconds != self._origin or type(self._state) is not ThermalState
                or self._state is not self._committed_state or _signature(self._state) != self._committed_signature
                or self._state.person != self.person or self._state.at_seconds != self.now_seconds):
            raise ThermalModelUnavailable('The committed thermal state or clock changed outside the represented process')

        if type(self.environment) is ThermalEnvironment:
            if getattr(self, 'trajectory', None) is not None:
                raise ThermalModelUnavailable('A fixed thermal bath cannot silently acquire spatial exposure')
        else:
            needed = ('trajectory', '_committed_trajectory', '_trajectory_signature',
                      '_scene_signature', '_original_air_field', '_original_radiant_field')
            if (any(not hasattr(self, name) for name in needed)
                    or type(self.environment) is not AffineThermalScene
                    or self.environment.air_field is not self._original_air_field
                    or self.environment.radiant_field is not self._original_radiant_field
                    or _deep_signature(self.environment) != self._scene_signature
                    or self.trajectory is not self._committed_trajectory
                    or _deep_signature(self.trajectory) != self._trajectory_signature):
                raise ThermalModelUnavailable('The original spatial scene or committed owned trajectory changed outside the represented process')
            _checked_trajectory(self.trajectory)
            if (self.trajectory.person != self.person
                    or self.trajectory.origin_seconds != Fraction(self.origin_seconds)
                    or self.trajectory.committed_until_seconds != Fraction(self.now_seconds)):
                raise ThermalModelUnavailable('Spatial thermal trajectory ownership and committed clock must agree')

    def _boundary_for(self, trajectory, at):
        pose = trajectory.pose_at(at)
        return self.environment.boundary_at(pose.x_m, pose.z_m)

    def _check_trajectory_extension(self, candidate, target):
        _checked_trajectory(candidate)
        original = self.trajectory
        if (candidate.person != self.person or candidate.origin_seconds != original.origin_seconds
                or candidate.origin_pose != original.origin_pose
                or candidate.source_ref != original.source_ref
                or candidate.applicability != original.applicability
                or candidate.committed_until_seconds != Fraction(target)
                or len(candidate.epochs) < len(original.epochs)):
            raise ThermalModelUnavailable('A thermal trajectory must retain its original owner/origin/source and the requested committed horizon')
        for before, after in zip(original.epochs[:-1], candidate.epochs):
            if _deep_signature(before) != _deep_signature(after):
                raise ThermalModelUnavailable('Already committed spatial exposure cannot be rewritten')
        before = original.epochs[-1]
        after = candidate.epochs[len(original.epochs)-1]
        before_law = tuple((f.name, _deep_signature(getattr(before, f.name)))
                           for f in fields(before) if f.name != 'end_seconds')
        after_law = tuple((f.name, _deep_signature(getattr(after, f.name)))
                          for f in fields(after) if f.name != 'end_seconds')
        if (type(before) is not type(after) or before_law != after_law
                or (after.end_seconds is not None and after.end_seconds < Fraction(self.now_seconds))
                or candidate.pose_at(Fraction(self.now_seconds)) != original.pose_at(Fraction(self.now_seconds))):
            raise ThermalModelUnavailable('The current physical epoch or already reached pose cannot be relabelled')
        # A straight chosen path and an in-place turn remain inside the
        # rectangle when their prefix endpoints do. Include the reached jump
        # endpoint as well; no extrapolated replacement bath is supplied.
        for piece in candidate.prefix(Fraction(target)):
            for elapsed in (Fraction(0), piece.end_seconds-piece.start_seconds):
                pose = piece.pose_after(elapsed)
                self.environment.boundary_at(pose.x_m, pose.z_m)
        self._boundary_for(candidate, Fraction(target))
        return candidate

    def _heat_inputs(self, temperatures, *, boundary=None):
        if any(not math.isfinite(float(t)) or t <= 0 for t in temperatures):
            raise ThermalModelUnavailable('The passive thermal candidate requires positive finite absolute temperatures')
        core = Fraction(float(temperatures[0]))
        incoming, external = [], []
        air, radiant = ((Fraction(self.environment.air_temperature_kelvin), Fraction(self.environment.radiant_temperature_kelvin))
                        if boundary is None else (boundary.air_kelvin_exact, boundary.radiant_kelvin_exact))
        for temperature, region in zip(temperatures[1:], self.profile.regions):
            skin = Fraction(float(temperature))
            internal = Fraction(region.core_skin_conductance_w_per_k)*(core-skin)
            convection = Fraction(region.convective_heat_transfer_w_per_m2_k)*Fraction(region.area_m2)*(air-skin)
            radiation = (Fraction(region.emissivity)*STEFAN_BOLTZMANN_W_PER_M2_K4*Fraction(region.area_m2)
                         *(radiant-skin)*(radiant+skin)*(radiant* radiant+skin*skin))
            incoming.append(internal+convection+radiation)
            external.append(convection+radiation)
        core_input = sum((out-inp for inp, out in zip(incoming, external)), Fraction(0))
        return (core_input, *incoming), sum(external, Fraction(0))

    def _rates(self, temperatures, *, boundary=None):
        powers, _ = self._heat_inputs(temperatures, boundary=boundary)
        return tuple(_resolved(power/capacity) for power, capacity in zip(powers, self._capacities))

    def _state_for(self, target, temperatures, environment_energy, quadrature_error, *, boundary=None, error_multiplier=1):
        rates = self._rates(temperatures, boundary=boundary)
        stored = sum((capacity*(Fraction(float(t))-Fraction(initial))
                      for capacity, t, initial in zip(self._capacities, temperatures, self._initial_temperatures)), Fraction(0))
        residual = _resolved(stored-Fraction(environment_energy))
        error_budget = math.fsum(_resolved(capacity)*(_TEMPERATURE_ATOL+_SOLVER_RTOL*max(abs(float(t)), abs(initial)))
                                for capacity, t, initial in zip(self._capacities, temperatures, self._initial_temperatures))
        tolerance = 16.*error_multiplier*error_budget+4.*quadrature_error
        if not math.isfinite(tolerance) or abs(residual) > tolerance:
            raise ThermalModelUnavailable('Independent boundary quadrature and body heat storage exceed the declared numerical error budget')
        sites = tuple(region.site for region in self.initialization.skin_regions)
        return ThermalState(self.person, target, float(temperatures[0]), tuple(zip(sites, map(float, temperatures[1:]))),
                            rates[0], tuple(zip(sites, rates[1:])), stored, environment_energy,
                            residual, tolerance, quadrature_error)

    def _spatial_pieces(self, candidate, target):
        """Only physical epochs and a declared kinematic kink split the solve."""
        pieces = []
        for piece in candidate.prefix(Fraction(target)):
            epoch = piece.epoch
            if type(epoch) is MotionEpoch and piece.mode == 'moving':
                work_end = epoch.start_seconds+Fraction(epoch.motion.duration_seconds)-epoch.base_performed_seconds
                if piece.start_seconds < work_end < piece.end_seconds:
                    # Late float completion may hold its requested endpoint
                    # before the absolute clock reaches the pinned event.
                    pieces.extend((replace(piece, end_seconds=work_end),
                                   replace(piece, start_seconds=work_end)))
                    continue
            pieces.append(piece)
        return tuple(pieces)

    def _piece_boundary(self, piece, u):
        value = float(u)
        if not math.isfinite(value) or not 0 <= value <= 1:
            raise ThermalModelUnavailable('Normalized thermal solver time exceeds the physical path slice')
        span = piece.end_seconds-piece.start_seconds
        elapsed = Fraction(value)*span
        epoch = piece.epoch
        if (value == 1 and type(epoch) is MotionEpoch and piece.mode == 'moving'
                and piece.end_seconds == epoch.completion_at_seconds
                and epoch.completion_rounding_seconds < 0):
            # Integrate the left limit, not a point-sized jump to the full
            # endpoint. The postcompletion state/rates use the reached pose.
            performed = min(Fraction(epoch.motion.duration_seconds),
                            epoch.base_performed_seconds+piece.end_seconds-epoch.start_seconds)
            pose = epoch.motion.pose(float(performed))
            return self.environment.boundary_at(*pose[:2])
        pose = piece.pose_after(elapsed)
        return self.environment.boundary_at(pose.x_m, pose.z_m)

    def _spatial_state(self, target, candidate):
        pieces = self._spatial_pieces(candidate, target)
        temperatures = self._initial_temperatures
        energy, errors = Fraction(0), []
        nonzero_rhs, represented_evolution = False, False
        low = min(*self._initial_temperatures,
                  float(self.environment.air_corner_extrema_kelvin[0]),
                  float(self.environment.radiant_corner_extrema_kelvin[0]))
        high = max(*self._initial_temperatures,
                   float(self.environment.air_corner_extrema_kelvin[1]),
                   float(self.environment.radiant_corner_extrema_kelvin[1]))
        try:
            for piece in pieces:
                span = piece.end_seconds-piece.start_seconds
                # Normalized time avoids rounding an exact slice span up and
                # querying outside it, or erasing substeps at late origins.
                def rhs(u, values):
                    nonlocal nonzero_rhs
                    boundary = self._piece_boundary(piece, u)
                    powers, _ = self._heat_inputs(values, boundary=boundary)
                    nonzero_rhs = nonzero_rhs or any(powers)
                    return tuple(_resolved(power*span/capacity)
                                 for power, capacity in zip(powers, self._capacities))
                solution = solve_ivp(rhs, (0., 1.), temperatures, method='DOP853',
                                     dense_output=True, rtol=_SOLVER_RTOL, atol=_TEMPERATURE_ATOL)
                if not solution.success:
                    raise ThermalModelUnavailable('The path-driven physical heat solution did not converge')
                represented_evolution = represented_evolution or any(
                    float(value) != initial for row, initial in zip(solution.y, self._initial_temperatures)
                    for value in row)
                temperatures = tuple(float(t) for t in solution.y[:, -1])
                if any(not math.isfinite(t) or not low <= t <= high for t in temperatures):
                    raise ThermalModelUnavailable('The path-driven passive heat solution exceeds physical temperature bounds; no clipping is supplied')
                with warnings.catch_warnings(record=True) as caught:
                    warnings.simplefilter('always', IntegrationWarning)
                    flux, error = quad(lambda u: _resolved(self._heat_inputs(solution.sol(u),
                        boundary=self._piece_boundary(piece, u))[1]*span),
                        0., 1., epsabs=_QUADRATURE_ATOL_J, epsrel=_QUADRATURE_RTOL)
                if caught or not math.isfinite(flux) or not math.isfinite(error) or error < 0:
                    raise ThermalModelUnavailable('Independent path-boundary heat quadrature did not resolve the physical slice')
                energy += Fraction(flux)
                errors.append(error)
            boundary = self._boundary_for(candidate, Fraction(target))
            if nonzero_rhs and not represented_evolution:
                raise ThermalModelUnavailable('Nonzero physical thermal evolution is below represented temperature resolution; no minimum heat pulse is supplied')
            # A return to initial temperatures can be genuine time-varying
            # cancellation. Unlike the constant-bath branch, do not assume it
            # proves unresolved positive evolution.
            return self._state_for(target, temperatures, _resolved(energy), math.fsum(errors),
                                   boundary=boundary, error_multiplier=max(1, len(pieces)))
        except (OverflowError, FloatingPointError) as exc:
            raise ThermalModelUnavailable('Spatial thermal evolution exceeds its represented numerical domain') from exc

    def check_interval(self, target_seconds, *, trajectory=None):
        """Pure fixed-origin state/flux solution; never an observation/action."""
        self.check_body(self.body_mass)
        target = _time(target_seconds)
        if target < self.now_seconds:
            raise ValueError('Thermal body time cannot move backwards')
        elapsed_exact = Fraction(target)-Fraction(self.origin_seconds)
        if elapsed_exact > Fraction(self.profile.valid_for_seconds):
            raise ThermalModelUnavailable('The passive thermal candidate is outside its supplied elapsed validity scope')
        if type(self.environment) is AffineThermalScene:
            candidate = self.trajectory if trajectory is None else trajectory
            self._check_trajectory_extension(candidate, target)
            if target == self.now_seconds:
                return self._state
            return self._spatial_state(target, candidate)
        if trajectory is not None:
            raise ThermalModelUnavailable('A fixed bath cannot silently accept path-driven exposure')
        if target == self.now_seconds:
            return self._state
        elapsed = _resolved(elapsed_exact)
        initial_rates = self._rates(self._initial_temperatures)
        if not any(initial_rates):
            return self._state_for(target, self._initial_temperatures, 0., 0.)
        try:
            solution = solve_ivp(lambda t, values: self._rates(values), (0., elapsed), self._initial_temperatures,
                                 method='DOP853', dense_output=True, rtol=_SOLVER_RTOL, atol=_TEMPERATURE_ATOL)
            if not solution.success:
                raise ThermalModelUnavailable('The fixed-origin physical heat solution did not converge')
            temperatures = tuple(float(t) for t in solution.y[:, -1])
            low = min(*self._initial_temperatures, self.environment.air_temperature_kelvin, self.environment.radiant_temperature_kelvin)
            high = max(*self._initial_temperatures, self.environment.air_temperature_kelvin, self.environment.radiant_temperature_kelvin)
            if any(not math.isfinite(t) or not low <= t <= high for t in temperatures):
                raise ThermalModelUnavailable('The represented passive heat solution exceeds its physical temperature bounds; no clipping is supplied')
            if temperatures == self._initial_temperatures:
                raise ThermalModelUnavailable('Positive thermal evolution is below represented temperature resolution; no minimum heat pulse is supplied')
            with warnings.catch_warnings(record=True) as caught:
                warnings.simplefilter('always', IntegrationWarning)
                environment_energy, error = quad(lambda t: _resolved(self._heat_inputs(solution.sol(t))[1]),
                    0., elapsed, epsabs=_QUADRATURE_ATOL_J, epsrel=_QUADRATURE_RTOL)
            if caught or not math.isfinite(environment_energy) or not math.isfinite(error) or error < 0:
                raise ThermalModelUnavailable('Independent environment heat quadrature did not resolve the physical interval')
            return self._state_for(target, temperatures, environment_energy, error)
        except (OverflowError, FloatingPointError) as exc:
            raise ThermalModelUnavailable('Thermal evolution exceeds its represented numerical domain') from exc

    def advance_to(self, target_seconds, *, trajectory=None):
        state = self.check_interval(target_seconds, trajectory=trajectory)
        if type(self.environment) is AffineThermalScene:
            candidate = self.trajectory if trajectory is None else trajectory
            self.trajectory = self._committed_trajectory = candidate
            self._trajectory_signature = _deep_signature(candidate)
        self._state, self.now_seconds = state, state.at_seconds
        self._committed_state, self._committed_signature = state, _signature(state)
        return state

    def replace_trajectory(self, candidate):
        """Install a checked actual same-time transition without resetting heat."""
        if type(self.environment) is not AffineThermalScene:
            raise ThermalModelUnavailable('Only an explicitly spatial body has a performed trajectory')
        self.check_interval(self.now_seconds, trajectory=candidate)
        self.trajectory = self._committed_trajectory = candidate
        self._trajectory_signature = _deep_signature(candidate)

    def audit_state(self):
        self.check_body(self.body_mass)
        state = self._state
        result = dict(person=self.person, now_seconds=self.now_seconds, origin_seconds=self.origin_seconds,
            native_mass_kg_exact=str(self._native_mass), core_mass_kg_exact=str(self.initialization.core_mass_kg),
            skin_mass_kg_exact={r.site: str(r.mass_kg) for r in self.initialization.skin_regions},
            capacity_j_per_k_exact=[str(value) for value in self._capacities],
            core_temperature_kelvin=state.core_temperature_kelvin,
            skin_temperatures_kelvin=dict(state.skin_temperatures_kelvin),
            core_rate_kelvin_per_second=state.core_rate_kelvin_per_second,
            skin_rates_kelvin_per_second=dict(state.skin_rates_kelvin_per_second),
            stored_energy_change_j_exact=str(state.stored_energy_change_j),
            environment_heat_into_body_j=state.environment_heat_into_body_j,
            energy_residual_j=state.energy_residual_j, energy_tolerance_j=state.energy_tolerance_j,
            quadrature_error_estimate_j=state.quadrature_error_estimate_j,
            initialization_source_ref=self.initialization.source_ref,
            initialization_applicability=self.initialization.applicability,
            profile_source_ref=self.profile.source_ref, profile_applicability=self.profile.applicability,
            environment_source_ref=self.environment.source_ref, environment_applicability=self.environment.applicability,
            passive_fixed_reservoir_only=type(self.environment) is ThermalEnvironment,
            gut_enthalpy_metabolic_work_heat_sweat_or_regulation_supplied=False,
            receptor_feeling_reward_or_choice_supplied=False)
        if type(self.environment) is AffineThermalScene:
            boundary = self._boundary_for(self.trajectory, Fraction(self.now_seconds))
            result.update(passive_static_spatial_reservoir_only=True,
                actual_position_m=(float(boundary.x_m), float(boundary.z_m)),
                air_temperature_kelvin=boundary.air_temperature_kelvin,
                radiant_temperature_kelvin=boundary.radiant_temperature_kelvin,
                trajectory_origin_seconds_exact=str(self.trajectory.origin_seconds),
                trajectory_committed_until_seconds_exact=str(self.trajectory.committed_until_seconds),
                trajectory_epoch_count=len(self.trajectory.epochs),
                trajectory_source_ref=self.trajectory.source_ref,
                trajectory_applicability=self.trajectory.applicability)
        return result
