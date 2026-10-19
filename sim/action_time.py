"""REJECTED legacy daily allowance; diagnostic people runner only.

Retained to reproduce the rejected stage, not as an approved action mechanism.
"""
from dataclasses import dataclass, field
import math


@dataclass
class DayTime:
    day: int
    entries: list = field(default_factory=list)

    @property
    def remaining(self):
        return max(0., 1. - sum(amount for _, amount in self.entries))

    def spent(self, action):
        return sum(amount for name, amount in self.entries if name == action)

    def spend(self, action, amount):
        amount = float(amount)
        if not math.isfinite(amount) or amount < 0:
            raise ValueError("Time must be finite and nonnegative")
        if amount > self.remaining + 1e-12:
            raise ValueError("Action exceeds the remaining work-day")
        amount = min(amount, self.remaining)
        if amount:
            self.entries.append((action, amount))
        return amount
