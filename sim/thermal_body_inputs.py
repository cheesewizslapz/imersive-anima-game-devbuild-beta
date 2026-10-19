"""Explicit owned skin measurements -> conditional local/overall thermal input.

Zhang et al. Part I Tables 1/2 supply regression coefficients, NOT tissue
properties, founder defaults, attention, comfort or a chooser. A declared
anatomical mapping cannot establish that a synthetic body is human-calibrated.
Part III's installed restricted branch still rejects neutral/mixed reports.
Backend previews do not advance physics or deliver any private mental input.
"""
from dataclasses import dataclass, fields

from thermal_body import ThermalBody
from thermal_response import SkinMeanBasis, ThermalResponseInput, ThermalResponseProfile
from overall_thermal_response import (SITES, SPACE, LocalThermalVote,
    LocalThermalFrame, high_same_sign_sensation, number, reference)

SOURCE = 'https://doi.org/10.1016/j.buildenv.2009.06.018'

# (C1 cold, K1 cold, C1 warm, K1 warm, C21 cooling, C22 warming, C3 core)
# Physical locations are the source thermocouple locations. Breathing-zone
# reports use CHEEK skin, not a fictitious airway-temperature compartment.
_ROWS = {
    'head': ('forehead', (.4,.2,3.9,.2,543.,90.,0.)),
    'face': ('cheek', (.15,.1,.7,.1,37.,105.,-2289.)),
    'breathing-zone': ('cheek', (.1,.2,.6,.2,68.,741.,0.)),
    'neck': ('front neck', (.4,.15,1.25,.15,173.,217.,0.)),
    'chest': ('upper left chest', (.35,.1,1.,.1,39.,136.,-2135.)),
    'back': ('upper left back', (.3,.1,1.,.1,88.,192.,-4054.)),
    'pelvis': ('front upper thigh', (.2,.15,.4,.15,75.,137.,-5053.)),
    'upper-arm': ('lateral side of upper arm', (.3,.1,.4,.1,156.,167.,0.)),
    'lower-arm': ('lateral side of lower arm', (.3,.1,.7,.1,144.,125.,0.)),
    'hand': ('back of hand', (.2,.15,.45,.15,19.,46.,0.)),
    'thigh': ('front upper thigh', (.2,.1,.3,.1,151.,263.,0.)),
    'lower-leg': ('shin', (.3,.1,.4,.1,206.,212.,0.)),
    'foot': ('top of foot', (.25,.15,.25,.15,109.,162.,0.)),
}


def _row(report_site):
    if report_site not in SITES:
        raise ValueError('An explicit supported anatomical report site is required')
    family = report_site.removeprefix('left-').removeprefix('right-')
    return _ROWS[family]


@dataclass(frozen=True)
class PublishedThermalSite:
    report_site: str
    physical_site: str
    measurement_location: str
    profile: ThermalResponseProfile

    def __post_init__(self):
        location, coefficients = _row(self.report_site)
        reference(self.physical_site)
        p = self.profile
        if (type(p) is not ThermalResponseProfile or p.site != self.physical_site
                or self.measurement_location != location or p.source_ref != SOURCE
                or tuple(getattr(p,k) for k in ('c1_cold','k1_cold','c1_warm','k1_warm',
                    'c2_cooling','c2_warming','c3_core')) != coefficients):
            raise ValueError('The declared physical mapping and published response row must match')
        # Validate even a record changed using unsupported Python mutation.
        ThermalResponseProfile(**{f.name:getattr(p,f.name) for f in fields(p)})


def published_site(*, report_site, physical_site, local_neutral_celsius,
                   mean_neutral_celsius, measurement_basis_ref, applicability):
    """No defaults: caller must provide the measured references and skin basis.

    Left/right coefficients share the published family row. This supplies
    neither empirical left/right equivalence beyond that model nor tissue mass.
    """
    location, coefficients = _row(report_site)
    profile = ThermalResponseProfile(physical_site, local_neutral_celsius,
        mean_neutral_celsius, *coefficients, SOURCE, applicability, measurement_basis_ref)
    return PublishedThermalSite(report_site, physical_site, location, profile)


def _signature(value):
    if type(value) is tuple:
        return tuple(_signature(item) for item in value)
    if hasattr(type(value), '__dataclass_fields__'):
        return (type(value), tuple((f.name,_signature(getattr(value,f.name))) for f in fields(value)))
    return (type(value),value)


class ThermalBodyInputs:
    """Original owned body -> all nineteen local predictions, with no delivery.

    Eighteen distinct physical measurements are required here: face and
    breathing-zone explicitly share cheek skin. Pelvis and thigh are not
    silently merged merely because source location descriptions coincide.
    The caller's mean-skin basis is separate from the nineteen report sites.
    """
    def __init__(self, person, *, body, bindings, mean_skin_basis, applicability):
        if type(person) is not int or type(body) is not ThermalBody or body.person != person:
            raise ValueError('Supply this individual and their actual thermal body')
        if type(bindings) is not tuple or type(mean_skin_basis) is not SkinMeanBasis:
            raise ValueError('Supply explicit immutable bindings and a measured skin basis')
        reference(applicability)
        self.person, self.body = person, body
        self.bindings, self.mean_skin_basis, self.applicability = bindings, mean_skin_basis, applicability
        self._owner, self._body, self._mass = person, body, body.body_mass
        self._bindings, self._basis = bindings, mean_skin_basis
        self._configuration = _signature((bindings,mean_skin_basis,applicability))
        self.check_configuration()

    def check_configuration(self):
        if (type(self.person) is not int or self.person != self._owner
                or self.body is not self._body or self.body.person != self.person
                or self.bindings is not self._bindings or self.mean_skin_basis is not self._basis
                or _signature((self.bindings,self.mean_skin_basis,self.applicability)) != self._configuration):
            raise ValueError('Original owner, body, measurement mapping and calibration must remain connected')
        self.body.check_body(self._mass)
        if (len(self.bindings) != len(SITES)
                or any(type(b) is not PublishedThermalSite for b in self.bindings)
                or {b.report_site for b in self.bindings} != set(SITES)):
            raise ValueError('Every declared report site must have exactly one explicit binding')
        physical = {r.site for r in self.body.initialization.skin_regions}
        by_report = {}
        for b in self.bindings:
            PublishedThermalSite(b.report_site,b.physical_site,b.measurement_location,b.profile)
            if b.physical_site not in physical or b.profile.measurement_basis_ref != self.mean_skin_basis.reference:
                raise ValueError('Missing actual skin measurement or incompatible declared mean basis')
            by_report[b.report_site] = b.physical_site
        if by_report['face'] != by_report['breathing-zone']:
            raise ValueError('The published breathing-zone model explicitly uses the cheek measurement')
        if len(set(by_report.values())) != len(SITES)-1:
            raise ValueError('Other report sites require distinct actual measurements, without invented substitutions')
        if any(site not in physical for site,_ in self.mean_skin_basis.weights):
            raise ValueError('Every declared mean-skin measurement must actually exist')
        SkinMeanBasis(**{f.name:getattr(self.mean_skin_basis,f.name) for f in fields(self.mean_skin_basis)})

    def preview_frame(self, at_seconds, *, request_ref):
        """Pure physical endpoint preview; not attention or an experienced report.

        Spatial bodies can preview only their actual committed trajectory.
        No caller-provided ThermalState or another person's snapshot is accepted.
        """
        self.check_configuration()
        at = number(at_seconds)
        reference(request_ref)
        state = self.body.check_interval(at)
        if state.person != self.person or state.at_seconds != at:
            raise ValueError('The actual owned endpoint must match the requested represented time')
        votes = []
        for b in self.bindings:
            snapshot = state.snapshot(b.physical_site, mean_skin_weights=self.mean_skin_basis.weights,
                measurement_basis_ref=self.mean_skin_basis.reference)
            inputs = ThermalResponseInput(snapshot.site,snapshot.local_skin_celsius,
                snapshot.mean_skin_celsius,snapshot.skin_rate_celsius_per_second,
                snapshot.core_rate_celsius_per_second,snapshot.measurement_basis_ref)
            raw = b.profile.predict(inputs)
            # Local dynamic predictions are never clipped into this report domain.
            votes.append(LocalThermalVote(self.person,at,b.report_site,raw,
                request_ref+':'+b.report_site,SPACE))
        return LocalThermalFrame(self.person,at,tuple(votes),self.mean_skin_basis.reference,
            SOURCE,self.applicability)

    def preview_overall(self, at_seconds, *, request_ref):
        return high_same_sign_sensation(self.preview_frame(at_seconds,request_ref=request_ref))
