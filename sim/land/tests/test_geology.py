"""Tests for land/geology.py against a synthetic terrain (upstream modules are not needed)."""
from dataclasses import dataclass, field
import time

import numpy as np
import pytest
from scipy import ndimage

from land.config import WorldSpec, coords
from land import geology as G
from land.ledger import L


@dataclass
class FakeTerrain:
    height: np.ndarray
    tectonic: np.ndarray
    glacial: np.ndarray
    ice_thickness: np.ndarray
    setting: dict = field(default_factory=dict)


@dataclass
class FakeHydro:
    river_lines: list
    lake_terminal: np.ndarray
    water_frac: np.ndarray
    lake_depth: np.ndarray


def fake_terrain(spec: WorldSpec, seed: int = 0) -> FakeTerrain:
    """Every tectonic class and every glacial class present, mountains in the fold belt, a sea corner."""
    n = spec.N
    g = np.random.default_rng(seed)          # test fixture only; the module never uses this
    X, Z = coords(spec)
    r = spec.half_m
    noise = sum(ndimage.gaussian_filter(g.standard_normal((n, n)), s) * s for s in (2, 6, 18))
    noise = (noise / noise.std()).astype(np.float32)
    tect = np.full((n, n), G.T_PLATFORM, np.int16)
    tect[: n // 3, : n // 3] = G.T_SHIELD
    tect[: n // 3, n // 3: 2 * n // 3] = G.T_FOLD
    tect[: n // 3, 2 * n // 3:] = G.T_VOLCANIC
    tect[n // 3: 2 * n // 3, 2 * n // 3:] = G.T_RIFT
    h = 300 + 60 * noise
    fold = tect == G.T_FOLD
    h[fold] += 2500 * np.exp(-((X[fold] / r) ** 2) * 8) + 400 * noise[fold]
    vol = tect == G.T_VOLCANIC
    h[vol] += 900 + 300 * noise[vol]
    h[tect == G.T_RIFT] -= 150
    h[(X > 0.7 * r) & (Z > 0.7 * r)] = -40.0                  # a sea corner
    glac = np.zeros((n, n), np.int16)
    south = slice(n // 2, n)
    band = np.linspace(0, 6, n, endpoint=False).astype(np.int16)[None, :].repeat(n - n // 2, 0)
    glac[south] = np.clip(band, 1, 6)[:, :]
    ice = np.where(glac == 6, 200.0, 0.0).astype(np.float32)
    return FakeTerrain(h.astype(np.float32), tect, glac, ice, {})


def fake_hydro(spec: WorldSpec, terrain: FakeTerrain) -> FakeHydro:
    n, r = spec.N, spec.half_m
    xs = np.linspace(-0.9 * r, 0.5 * r, 60)
    zs = 0.6 * r + 0.05 * r * np.sin(xs / r * 6)
    q = np.linspace(2.0, 40.0, 60)
    w = 3.0 * q ** 0.5
    lines = [dict(xz=np.c_[xs, zs], discharge_m3s=q, width_m=w),
             np.c_[np.full(20, -0.2 * r), np.linspace(0.1 * r, 0.9 * r, 20), np.full(20, 5.0), np.full(20, 8.0)]]
    term = np.zeros((n, n), bool)
    term[n // 2 + 5: n // 2 + 12, 10:20] = True
    wf = np.zeros((n, n), np.float32)
    wf[term] = 1.0
    wf[ndimage.binary_dilation(term) & ~term] = 0.5
    return FakeHydro(lines, term, wf, np.where(term, 2.0, 0.0).astype(np.float32))


SPEC = WorldSpec(seed=7, size_m=32768, cell_m=128)


@pytest.fixture(scope="module")
def world():
    t = fake_terrain(SPEC)
    hy = fake_hydro(SPEC, t)
    t0 = time.perf_counter()
    geo = G.make_geology(SPEC, t, hy)
    return t, hy, geo, time.perf_counter() - t0


def test_shapes_types_and_finite(world):
    t, hy, geo, _ = world
    n = SPEC.N
    for a in (geo.bedrock, geo.surface, geo.soil_depth_m, geo.drift_m):
        assert a.shape == (n, n)
    assert geo.bedrock.dtype == np.uint8 and geo.surface.dtype == np.uint8
    assert geo.soil_depth_m.dtype == np.float32 and geo.drift_m.dtype == np.float32
    assert np.isfinite(geo.soil_depth_m).all() and np.isfinite(geo.drift_m).all()
    assert geo.bedrock.max() < len(G.ROCKS) and geo.surface.max() < len(G.SURFACES)


def test_physical_ranges(world):
    t, hy, geo, _ = world
    assert (geo.soil_depth_m >= 0).all() and geo.soil_depth_m.max() < 20
    assert (geo.drift_m >= 0).all() and geo.drift_m.max() <= 300 + 1e-3
    assert (geo.soil_depth_m[geo.surface == G.S["bare_rock"]] == 0).all()
    assert (geo.surface[t.glacial == 6] == G.S["glacier_ice"]).all()


def test_runs_fast_small(world):
    assert world[3] < 10.0


def test_determinism():
    t = fake_terrain(SPEC)
    hy = fake_hydro(SPEC, t)
    a = G.make_geology(SPEC, t, hy)
    b = G.make_geology(SPEC, t, hy)
    assert np.array_equal(a.bedrock, b.bedrock) and np.array_equal(a.surface, b.surface)
    assert np.array_equal(a.soil_depth_m, b.soil_depth_m)
    assert a.deposits == b.deposits
    c = G.make_geology(WorldSpec(seed=8, size_m=32768, cell_m=128), t, hy)
    assert not np.array_equal(a.bedrock, c.bedrock)


def test_no_hydro_ok():
    t = fake_terrain(SPEC)
    geo = G.make_geology(SPEC, t, None)
    assert not any(d["kind"] == "mussel_bed" for d in geo.deposits)
    assert not any(d.get("form") == "playa_crust" for d in geo.deposits)
    assert (geo.surface != G.S["alluvium"]).all()


def test_bedrock_follows_tectonics(world):
    t, hy, geo, _ = world
    shield = geo.bedrock[t.tectonic == G.T_SHIELD]
    assert set(np.unique(shield)) <= {G.R["granite"], G.R["gneiss"]}
    volc = set(np.unique(geo.bedrock[t.tectonic == G.T_VOLCANIC]))
    assert volc & {G.R["basalt"], G.R["andesite"], G.R["rhyolite"]}
    # the fake volcanic field touches the fold belt, so it is an arc: andesite-dominated
    assert geo.story["volcanic_fields"][0]["context"] == "arc"
    fold = set(np.unique(geo.bedrock[t.tectonic == G.T_FOLD]))
    assert fold & {G.R["slate"], G.R["schist"], G.R["quartzite"], G.R["marble"], G.R["gneiss"]}, \
        "high fold-belt ground should expose metamorphic rock"
    rift = set(np.unique(geo.bedrock[t.tectonic == G.T_RIFT]))
    assert rift <= {G.R["basalt"], G.R["rift_sediment"], G.R["granite"], G.R["gneiss"]}


def test_surface_follows_glacial(world):
    t, hy, geo, _ = world
    s, g = geo.surface, t.glacial
    land = t.height >= 0
    assert (s[(g == G.G_LAKE) & land] != G.S["till"]).all()
    assert (np.isin(s[(g == G.G_LAKE) & land],
                    [G.S["lake_clay"], G.S["alluvium"], G.S["colluvium"], G.S["bare_rock"]])).all()
    assert (s[(g == G.G_NONE) & land] != G.S["till"]).all()
    assert (s == G.S["alluvium"]).any(), "river lines should lay alluvium"


def test_deposit_records_and_rules(world):
    t, hy, geo, _ = world
    need = {"kind", "x", "z", "depth_m", "size", "quality", "host", "rule"}
    half = SPEC.half_m
    for d in geo.deposits:
        assert need <= d.keys()
        assert -half <= d["x"] <= half and -half <= d["z"] <= half
        assert d["depth_m"] >= 0 and 0 <= d["quality"] <= 1 and d["size"] > 0
        assert d["rule"]
        if d["kind"] == "salt":
            assert d["salt_kind"] in ("sulfate", "chloride", "carbonate")
    # location-rule checks: each deposit sits on its host
    n, cell = SPEC.N, SPEC.cell_m
    def rc(d):
        return (min(int((d["z"] + half) // cell), n - 1), min(int((d["x"] + half) // cell), n - 1))
    for d in geo.deposits:
        r, c = rc(d)
        if d["kind"] == "chert":
            assert geo.bedrock[r, c] in (G.R["limestone"], G.R["chalk"])
        if d["kind"] == "obsidian":
            assert geo.bedrock[r, c] == G.R["rhyolite"] and d["age_ma"] < 23
        if d["kind"] == "tin":
            assert geo.bedrock[r, c] == G.R["granite"]
        if d["kind"] == "native_copper":
            assert geo.bedrock[r, c] == G.R["basalt"]
    assert any(d.get("form") == "playa_crust" for d in geo.deposits)


def test_obsidian_never_without_rhyolite():
    t = fake_terrain(SPEC)
    t.tectonic[t.tectonic == G.T_VOLCANIC] = G.T_SHIELD
    geo = G.make_geology(SPEC, t, None)
    assert not any(d["kind"] == "obsidian" for d in geo.deposits)


def test_ledger_entries_tagged():
    geo_keys = [k for k in L if k.startswith("geo_")]
    assert len(geo_keys) > 40
    for k in geo_keys:
        e = L[k]
        assert e.tag in ("SOURCED", "ESTIMATE", "ASSUMPTION") and e.source
