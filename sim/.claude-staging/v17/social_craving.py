"""Social craving: a felt want for company that rises when alone and eases in company.

Built by Claude (Oct 20, 2026) for mind-loop v1. Evidence: Tomova et al. 2020,
Nature Neuroscience 23:1597 (40 adults): after 10 h without social contact,
self-reported social craving on a 0-100 VAS averaged 66.4 (SD 24.5), and
loneliness, discomfort and dislike rose while happiness fell (all P < 0.001);
after 10 h of fasting, food craving averaged 80.3 and hunger rose the same way.
That is the DIRECTION (sourced) and one magnitude point (66 mm at 10 h). The
starting level, the linear rise and the recovery rate in company are
ASSUMPTIONS stated in the profile; "company" means another living person within
`company_m` (experience-sampling studies code "with others" as sharing the
place: Hoppmann/Buecker-type DRM/ESM designs rate loneliness lower with others
present, r about -0.13 to -0.18).

This is a feeling, not a rule: nothing here makes a person seek anyone. The
mind learns, if it does, that company relieves it, like it learns that food
relieves hunger.
"""
from dataclasses import dataclass
import math

from personal_experience import _reference


@dataclass(frozen=True)
class SocialCravingProfile:
    base_mm: float                   # level in steady company
    rise_mm_per_s: float             # rise while alone (linear, capped at the scale)
    recovery_half_time_s: float      # in company, the excess above base halves in this time
    company_m: float                 # another living person within this distance = company
    scale_max: float
    source_ref: str
    applicability: str

    def __post_init__(self):
        for name in ('base_mm', 'rise_mm_per_s', 'recovery_half_time_s', 'company_m', 'scale_max'):
            value = float(getattr(self, name))
            if not math.isfinite(value) or value < 0:
                raise ValueError(f'{name} must be finite and nonnegative')
            object.__setattr__(self, name, value)
        if self.recovery_half_time_s <= 0 or self.company_m <= 0:
            raise ValueError('Recovery time and company distance must be positive')
        _reference(self.source_ref)
        _reference(self.applicability)

    def after(self, craving_mm, dt_seconds, in_company):
        """Pure law: the felt craving after dt seconds alone or in company."""
        dt = float(dt_seconds)
        if dt < 0:
            raise ValueError('Time cannot move backwards')
        if in_company:
            excess = craving_mm - self.base_mm
            return self.base_mm + excess * math.exp(-math.log(2.) * dt / self.recovery_half_time_s)
        return min(self.scale_max, craving_mm + self.rise_mm_per_s * dt)


@dataclass
class SocialCravingState:
    person: int
    profile: SocialCravingProfile
    craving_mm: float
    now_seconds: float
