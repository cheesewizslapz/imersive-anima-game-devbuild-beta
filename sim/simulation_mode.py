"""Prevent rejected people policies from masquerading as the autonomous build.

This is containment, not a replacement mind or a scientific certification.
"""


class AutonomyNotReady(RuntimeError):
    pass


LEGACY = "legacy-diagnostic"
NATURE = "nature-only"


def require_mode(mode):
    if mode not in (LEGACY, NATURE):
        raise AutonomyNotReady(
            "The autonomous people system is not ready. The old people system contains "
            "rejected schedules, work allowances and imposed discoveries/social choices. "
            "Use --nature-only for the existing ecology or --legacy-diagnostic explicitly "
            "for investigating the rejected model. Neither mode certifies realism."
        )
    return mode


def mode_note(mode):
    require_mode(mode)
    if mode == LEGACY:
        return "LEGACY DIAGNOSTIC: rejected people policies active; NOT an autonomous simulation."
    return "NATURE ONLY: no people or people policies; ecology remains under evidence review."
