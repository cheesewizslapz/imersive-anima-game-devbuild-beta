"""Containment is checked separately from correctness of legacy behaviours."""
from types import SimpleNamespace

import pytest

from sim import Sim
from run_sim import run
from simulation_mode import AutonomyNotReady, NATURE


def test_default_people_run_rejected_before_world_or_output(tmp_path, monkeypatch):
    def unexpected(*args, **kwargs):
        pytest.fail("World building should not start before checking the mode")
    monkeypatch.setattr("sim.LandMap", unexpected)
    monkeypatch.setattr("run_sim.LandMap", unexpected)
    with pytest.raises(AutonomyNotReady):
        Sim()
    with pytest.raises(AutonomyNotReady):
        run(out=str(tmp_path / "must-not-exist"))
    assert not (tmp_path / "must-not-exist").exists()


def test_older_loaded_run_cannot_step_silently():
    s = Sim.__new__(Sim)
    with pytest.raises(AutonomyNotReady):
        s.step()


def test_zero_bands_does_not_seed_one_accidental_band():
    s = Sim.__new__(Sim)
    s.cfg = {"bands": 0}
    s._seed_bands()  # needs no world access
    assert "No founding people" in s.place_note


@pytest.mark.parametrize("field", ["people", "bands", "travellers"])
def test_nature_mode_rejects_people_before_mutation(field):
    s = Sim.__new__(Sim)
    s.mode = NATURE
    s.people, s.bands, s.travellers = {}, [], []
    setattr(s, field, [object()])
    with pytest.raises(RuntimeError, match="cannot contain"):
        s.step()


def test_nature_mode_does_not_call_people_policies():
    calls = []
    s = Sim.__new__(Sim)
    s.mode, s.day = NATURE, 10
    s.people, s.bands, s.travellers = {}, [], []
    s.cfg = {"frame_every": 6}
    s.world = SimpleNamespace(regrow=lambda d: calls.append(("land", d)))
    s.herds = SimpleNamespace(day=lambda d: calls.append(("herds", d)))
    def unexpected(*args):
        pytest.fail("Nature-only run called a people policy")
    s._band_day = s._walk_travellers = s._contacts_and_encounters = unexpected
    s.step()
    assert calls == [("land", 10), ("herds", 10)] and s.day == 11
