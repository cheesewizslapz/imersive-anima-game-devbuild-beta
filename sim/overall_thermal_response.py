"""Conditional Part-III high-sensation law, not comfort or an attention policy.

Zhang et al., DOI10.1016/j.buildenv.2009.06.020, section4.1.1 Eq1/2.
Only complete same-sign19-site frames with three distinct counted extremes
outside the neutral region are supported. No gradual/opposite branch is
guessed; no missing site is replaced by neutral or a nearby skin temperature.
The source model concerns sedentary thermal reports, not general emotion.
The owned multi-site adapter can supply explicit physical endpoint inputs;
this supplies no production mind. Values are sensation coordinates, not C.
"""
from dataclasses import dataclass
from fractions import Fraction
import math


SOURCE = 'doi:10.1016/j.buildenv.2009.06.020:section4.1.1:equations1-2'
SPACE = 'zhang-local-thermal-sensation-v1'
SITES = ('head','face','breathing-zone','neck','chest','back','pelvis',
    'left-upper-arm','right-upper-arm','left-lower-arm','right-lower-arm',
    'left-hand','right-hand','left-thigh','right-thigh','left-lower-leg',
    'right-lower-leg','left-foot','right-foot')


class OverallThermalUnavailable(ValueError):
    pass


def reference(value):
    if type(value) is not str or not value.strip():
        raise ValueError('An explicit nonempty provenance/coordinate reference is required')
    return value


def number(value):
    if type(value) not in (int,float):
        raise ValueError('A finite reported sensation coordinate is required')
    try:
        converted=float(value)
    except OverflowError as exc:
        raise ValueError('The declared numerical value is not representable') from exc
    if not math.isfinite(converted) or (type(value) is int and int(converted)!=value):
        raise ValueError('Do not silently round a distinct reported value or timestamp into this one')
    return converted


@dataclass(frozen=True)
class LocalThermalVote:
    person: int
    at_seconds: float
    site: str
    prediction: float
    report_ref: str
    coordinate_space: str

    def __post_init__(self):
        if type(self.person) is not int:
            raise ValueError('Supply the actual individual owner')
        at=number(self.at_seconds)
        if at<0 or self.site not in SITES or self.coordinate_space!=SPACE:
            raise ValueError('The declared local site, coordinate and nonnegative time are required')
        value=number(self.prediction)
        if not -4<=value<=4:
            raise OverallThermalUnavailable('Outside the declared reported9-point sensation domain; do not clip')
        reference(self.report_ref)
        object.__setattr__(self,'at_seconds',at)
        object.__setattr__(self,'prediction',value)


@dataclass(frozen=True)
class LocalThermalFrame:
    person: int
    at_seconds: float
    votes: tuple
    measurement_basis_ref: str
    source_ref: str
    applicability: str

    def __post_init__(self):
        if type(self.person) is not int:
            raise ValueError('A single individual is required')
        at=number(self.at_seconds)
        votes=tuple(self.votes)
        if at<0 or any(type(vote) is not LocalThermalVote for vote in votes):
            raise ValueError('Supply actual typed contemporaneous local reports')
        if len(votes)!=len(SITES) or {vote.site for vote in votes}!=set(SITES):
            raise OverallThermalUnavailable('All19 declared sites are required exactly once; missing parts remain missing')
        if any(vote.person!=self.person or vote.at_seconds!=at for vote in votes):
            raise ValueError('Reports cannot pool individuals or substitute old reports for present input')
        for value in (self.measurement_basis_ref,self.source_ref,self.applicability):reference(value)
        object.__setattr__(self,'at_seconds',at)
        object.__setattr__(self,'votes',tuple(sorted(votes,key=lambda vote:vote.site)))


@dataclass(frozen=True)
class OverallThermalPrediction:
    person: int
    at_seconds: float
    prediction: float
    measurement_basis_ref: str
    source_ref: str
    applicability: str


def high_same_sign_sensation(frame):
    """Pure restricted source law; no time advance, selection, RNG or learning.

    Both hands/feet supply just one extreme each; paired arms/legs remain
    separate. The report's full19-site basis is not the existing7-site mean
    skin-temperature basis. Labels alone do not verify a measured human basis.
    """
    if type(frame) is not LocalThermalFrame:
        raise ValueError('A complete explicit local-sensation frame is required')
    # Revalidate source fields even for unsupported externally edited records.
    LocalThermalFrame(frame.person,frame.at_seconds,frame.votes,
                      frame.measurement_basis_ref,frame.source_ref,frame.applicability)
    for vote in frame.votes:
        LocalThermalVote(vote.person,vote.at_seconds,vote.site,vote.prediction,
                         vote.report_ref,vote.coordinate_space)
    warm=all(vote.prediction>0 for vote in frame.votes)
    cold=all(vote.prediction<0 for vote in frame.votes)
    if not (warm or cold):
        raise OverallThermalUnavailable('This restricted branch supplies no neutral, mixed-sign or opposite-sensation prediction')
    ranked=sorted(frame.votes,key=lambda vote:((-vote.prediction if warm else vote.prediction),vote.site))
    counted=[];groups=set()
    for vote in ranked:
        group='hand' if vote.site in ('left-hand','right-hand') else 'foot' if vote.site in ('left-foot','right-foot') else vote.site
        if group not in groups:
            counted.append(vote.prediction);groups.add(group)
        if len(counted)==3:break
    extreme,third=counted[0],counted[2]
    if (warm and third<2) or (cold and third>-2):
        raise OverallThermalUnavailable('Third counted extreme needs the unimplemented gradual branch; no invented average')
    weights=(Fraction(1,2),Fraction(1,2)) if warm else (Fraction(38,100),Fraction(62,100))
    result=float(weights[0]*Fraction(extreme)+weights[1]*Fraction(third))
    return OverallThermalPrediction(frame.person,frame.at_seconds,result,frame.measurement_basis_ref,SOURCE,
        'Restricted complete same-sign high-sensation sedentary-report model; not comfort, emotion, task rank or human calibration')
