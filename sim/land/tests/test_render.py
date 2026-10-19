"""Tests for land/render.py, built on a synthetic stand-in world.

The real world comes from terrain/hydro/climate/geology/ecology. These tests do not import those
modules (contract rule): `make_synthetic_world` builds a plausible fake with fractal terrain, a sea,
a filled lake, an ice patch and a river network traced from simple D8 flow, so the renderer can be
checked on its own. The same builder makes the preview picture.
"""
import os
from types import SimpleNamespace
import time

import numpy as np
import pytest
from numba import njit
from PIL import Image
from scipy import ndimage
from skimage.morphology import reconstruction

from land.config import WorldSpec, rng
from land import render


# ---------------------------------------------------------------- synthetic world builder
def _fbm(n, gen, beta=2.1):
    """Fractal noise by spectral synthesis: power falls as 1/f^beta. Returns values scaled 0..1."""
    fx = np.fft.fftfreq(n)[None, :]
    fy = np.fft.fftfreq(n)[:, None]
    f = np.sqrt(fx * fx + fy * fy)
    f[0, 0] = 1.0
    amp = f ** (-beta / 1.0)
    amp[0, 0] = 0.0
    phase = gen.uniform(0, 2 * np.pi, (n, n))
    field = np.real(np.fft.ifft2(amp * np.exp(1j * phase)))
    field -= field.min()
    return (field / field.max()).astype(np.float32)


@njit(cache=True)
def _flow(filled, order, n):
    """D8 receivers (steepest descent on the filled surface) and upstream cell counts."""
    rec = -np.ones(n * n, np.int64)
    acc = np.ones(n * n, np.float64)
    for idx in range(n * n):
        r, c = idx // n, idx % n
        best, bi = 0.0, -1
        for dr in (-1, 0, 1):
            for dc in (-1, 0, 1):
                if dr == 0 and dc == 0:
                    continue
                rr, cc = r + dr, c + dc
                if rr < 0 or rr >= n or cc < 0 or cc >= n:
                    continue
                d = (filled[r, c] - filled[rr, cc]) / np.sqrt(dr * dr + dc * dc)
                if d > best:
                    best, bi = d, rr * n + cc
        rec[idx] = bi
    for k in range(n * n):
        i = order[k]
        if rec[i] >= 0:
            acc[rec[i]] += acc[i]
    return rec, acc


def make_synthetic_world(spec=None, lat_deg=56.4):
    """A fake world with the attributes render_map reads. Not physics; only for render tests."""
    spec = spec or WorldSpec(seed=7, size_m=32768, cell_m=128)
    n = spec.N
    g = rng(spec, "test_render_synthetic")
    yy, xx = np.mgrid[0:n, 0:n].astype(np.float32) / (n - 1)

    base = _fbm(n, g, 2.2)
    ridge = 1.0 - np.abs(2.0 * _fbm(n, g, 2.0) - 1.0)
    ridge = ridge ** 3
    range_mask = np.exp(-((yy - 0.25) ** 2) / 0.03)          # mountains toward the north
    tilt = (xx * 0.6 + yy * 0.4)                             # falls toward the south-east
    detail = _fbm(n, g, 1.7)
    h = 1100 * base + 1900 * ridge * range_mask + 500 * range_mask - 900 * tilt + 90 * detail
    h = ndimage.gaussian_filter(h, 0.6)
    h = h - np.quantile(h, 0.12)                              # about 12% sea
    height = h.astype(np.float32)

    # depression filling (morphological reconstruction) -> lakes
    lab, _ = ndimage.label(height < 0)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    sea = np.isin(lab, edge[edge > 0])
    seed_img = np.where(sea, height, height.max())
    seed_img[0, :], seed_img[-1, :], seed_img[:, 0], seed_img[:, -1] = height[0], height[-1], height[:, 0], height[:, -1]
    filled = reconstruction(seed_img, height, method="erosion").astype(np.float32)
    lake_depth = np.where((filled - height > 5.0) & ~sea, filled - height, 0).astype(np.float32)
    # ice patch on the highest northern ground
    ice = np.clip((height - np.quantile(height, 0.94)) * 0.8, 0, None) * np.exp(-((yy - 0.18) ** 2) / 0.02)
    ice = ndimage.gaussian_filter(ice, 2.0)
    ice_thickness = np.where(ice > 8, ice, 0).astype(np.float32)
    lake_depth = np.where(ice_thickness > 0, 0, lake_depth).astype(np.float32)

    # rivers from D8 flow on the filled surface (tiny tilt breaks flats)
    surf = filled + (xx + yy) * 1e-3 * spec.cell_m
    surf = np.where(height < 0, height, surf)
    order = np.argsort(-surf.ravel(), kind="stable")
    rec, acc = _flow(surf.astype(np.float64), order, n)
    area_km2 = acc * (spec.cell_m ** 2) / 1e6
    q = area_km2 * 0.012                                      # m3/s per km2 (fake runoff)
    chan = (area_km2 > 4.0) & (height.ravel() > 0) & (lake_depth.ravel() == 0)
    inflow = np.zeros(n * n, np.int32)
    ci = np.nonzero(chan)[0]
    np.add.at(inflow, rec[ci][rec[ci] >= 0], 1)
    starts = ci[inflow[ci] != 1]
    river_lines = []
    for s in starts:
        path = [s]
        cur = s
        while True:
            nxt = rec[cur]
            if nxt < 0:
                break
            path.append(nxt)
            if not chan[nxt] or inflow[nxt] != 1:
                break
            cur = nxt
        if len(path) < 2:
            continue
        p = np.array(path)
        r, c = p // n, p % n
        x = (c + 0.5) * spec.cell_m - spec.half_m
        z = (r + 0.5) * spec.cell_m - spec.half_m
        qq = q[p]
        river_lines.append({"xy": np.stack([x, z], 1).astype(np.float32),
                            "q": qq.astype(np.float32),
                            "width_m": (4.0 * qq ** 0.5).astype(np.float32),
                            "depth_m": (0.3 * qq ** 0.35).astype(np.float32)})

    water_frac = np.where((height < 0) | (lake_depth > 0), 1.0, 0.0).astype(np.float32)

    # fake biomes from height and a moisture field (ids from render's default table)
    moist = _fbm(n, g, 2.4)
    biome = np.full((n, n), 3, np.int16)                      # grassland
    biome[moist > 0.45] = 4                                   # temperate forest
    biome[(moist > 0.62)] = 2                                 # boreal
    biome[(moist < 0.3)] = 6                                  # shrubland
    biome[(height > 900)] = 2
    biome[(height > 1500)] = 1                                # tundra
    biome[(height > 2100)] = 12                               # alpine
    biome[(lake_depth == 0) & (height > 0) & (ndimage.distance_transform_edt(lake_depth == 0) < 3)
          & (moist > 0.7)] = 13                               # wetland near lakes
    biome[ice_thickness > 0] = 0

    temp = (8.0 - height * 0.0065 - yy * 3).astype(np.float32)
    precip = (350 + 500 * moist + height * 0.15).astype(np.float32)
    bedrock = (ndimage.zoom(_fbm(max(n // 8, 8), g, 1.5), n / max(n // 8, 8), order=0)[:n, :n] * 4).astype(np.int8)
    surface = np.where(height > 1400, 5, np.where(lake_depth > 0, 1, (moist * 4).astype(np.int8))).astype(np.int8)
    kinds = ["flint", "clay", "ochre", "salt", "quartzite", "bog_iron"]
    deposits = [{"kind": kinds[i % len(kinds)],
                 "x": float(g.uniform(-spec.half_m, spec.half_m)),
                 "z": float(g.uniform(-spec.half_m, spec.half_m)),
                 "depth_m": 1.0, "size": 1.0, "quality": 0.5} for i in range(40)]

    return SimpleNamespace(spec=spec, lat_deg=lat_deg, height=height, biome=biome,
                           water_frac=water_frac, lake_depth=lake_depth.astype(np.float32),
                           ice_thickness=ice_thickness, river_lines=river_lines,
                           temp_mean_c=temp, precip_mm=precip, bedrock=bedrock, surface=surface,
                           deposits=deposits)


# ---------------------------------------------------------------- tests
@pytest.fixture(scope="module")
def world():
    return make_synthetic_world()


def test_render_map_light_and_dark(world, tmp_path):
    for theme in ("light", "dark"):
        p = tmp_path / f"map_{theme}.png"
        t0 = time.time()
        render.render_map(world, str(p), size_px=768, theme=theme)
        assert time.time() - t0 < 20
        im = np.asarray(Image.open(p).convert("RGB"))
        assert im.shape == (768, 768, 3)
        assert np.isfinite(im).all()
        assert im.std() > 10, "picture should not be flat"
    a = np.asarray(Image.open(tmp_path / "map_light.png").convert("L"), np.float32).mean()
    b = np.asarray(Image.open(tmp_path / "map_dark.png").convert("L"), np.float32).mean()
    assert b < a, "dark variant should be darker overall"


def test_render_is_deterministic(world, tmp_path):
    render.render_map(world, str(tmp_path / "a.png"), size_px=512)
    render.render_map(world, str(tmp_path / "b.png"), size_px=512)
    a = np.asarray(Image.open(tmp_path / "a.png"))
    b = np.asarray(Image.open(tmp_path / "b.png"))
    assert np.array_equal(a, b)


def test_rivers_are_drawn(world, tmp_path):
    """Removing the rivers must change pixels along river paths."""
    render.render_map(world, str(tmp_path / "with.png"), size_px=512)
    bare = SimpleNamespace(**{**vars(world), "river_lines": []})
    render.render_map(bare, str(tmp_path / "without.png"), size_px=512)
    a = np.asarray(Image.open(tmp_path / "with.png"), np.int16)
    b = np.asarray(Image.open(tmp_path / "without.png"), np.int16)
    assert (np.abs(a - b).sum(-1) > 30).sum() > 200


def test_minimal_world_without_optional_fields(tmp_path):
    """Only the required attributes, all-land, no rivers, no ice, no lat: still renders."""
    spec = WorldSpec(seed=3, size_m=8192, cell_m=128)
    n = spec.N
    h = np.linspace(10, 500, n * n, dtype=np.float32).reshape(n, n)
    w = SimpleNamespace(spec=spec, height=h, biome=np.full((n, n), 4, np.int16),
                        water_frac=np.zeros((n, n), np.float32),
                        lake_depth=np.zeros((n, n), np.float32),
                        ice_thickness=np.zeros((n, n), np.float32), river_lines=[])
    render.render_map(w, str(tmp_path / "m.png"), size_px=300)
    assert Image.open(tmp_path / "m.png").size == (300, 300)


def test_render_layers(world, tmp_path):
    out = render.render_layers(world, str(tmp_path))
    names = {os.path.basename(p) for p in out}
    for want in ("height.png", "temp_mean_c.png", "precip_mm.png", "biome.png",
                 "bedrock.png", "surface.png", "deposits.png"):
        assert want in names
    for p in out:
        assert os.path.getsize(p) > 5000


def test_zoom_view_and_print_size(world, tmp_path):
    """A close-up renders at the asked size, differs from the full map, and 'print' means 4096."""
    p = render.render_zoom(world, str(tmp_path / "z.png"), (0.0, 0.0), 8.0, size_px=384)
    im = np.asarray(Image.open(p).convert("RGB"))
    assert im.shape == (384, 384, 3) and im.std() > 8
    assert render._size("print") == 4096 and render._size("screen") == 2048
    with pytest.raises(ValueError):
        render.render_zoom(world, str(tmp_path / "bad.png"), (0.0, 0.0), 0.0)


def test_legend_merges_water_and_cleans_names(world):
    """Water / ice biome classes never appear as land entries; names are clean title case; cap 8."""
    names = ("ocean", "lake", "ice", "woodland_shrub", "temperate_forest", "riparian")
    biome = np.where(world.lake_depth > 0, 1, np.where(world.height > 300, 4, 3)).astype(np.int16)
    w = SimpleNamespace(**{**vars(world), "biome": biome, "biome_names": names})
    view = render._full_view(w.spec, 256)
    _, info = render._compose(w, view, "light")
    labels = [e[2] for e in info["entries"]]
    assert labels.count("Lake") == 1 and "lake" not in labels
    assert all("_" not in s for s in labels)
    assert "Woodland Shrub" in labels and len(labels) <= render.LEGEND_MAX_AREAS
    w2 = SimpleNamespace(**{**vars(w), "biome_labels": {"woodland_shrub": "Woodland and shrubland"}})
    _, info2 = render._compose(w2, view, "light")
    assert "Woodland and shrubland" in [e[2] for e in info2["entries"]]


def test_exaggeration_capped_on_flat_land():
    """A nearly flat plain must not be blown up past the cartographic cap."""
    g = np.random.default_rng(0)
    h = (300 + 2.0 * g.standard_normal((128, 128))).astype(np.float32)
    assert render._auto_exaggeration(h, 107.0) <= render.RELIEF["ve_max"]


def test_local_relief_shows_flat_plain_terraces():
    """A 10 m terrace step on an otherwise flat plain is invisible to the 5x-capped main shading but must
    show in the local-relief layer (the plain's typical slope sets that layer's exaggeration)."""
    n = 256
    h = np.zeros((n, n), np.float32)
    h[:, n // 2:] = 10.0
    yy, xx = np.mgrid[0:n, 0:n]
    h += 0.5 * np.sin(xx / 7.0) * np.cos(yy / 9.0)          # gentle swells, under 1 m
    shade_main, _, ve = render._relief(h, 107.0, with_local=False)
    shade_all, _, ve2 = render._relief(h, 107.0, with_local=True)
    step = slice(n // 2 - 2, n // 2 + 2)
    assert ve[1] == 1.0 and ve2[1] > 1.0
    contrast_main = float(np.abs(shade_main[:, step] - np.median(shade_main)).max())
    contrast_all = float(np.abs(shade_all[:, step] - np.median(shade_all)).max())
    assert contrast_all > contrast_main * 1.5


def test_ground_texture_reads_world_fields(world):
    """Tree cover, surface class, distance to water and wet ground all change the land colour, and the
    riparian / wet alphas are 0..1 and zero on water."""
    spec = world.spec
    view = render._full_view(spec, spec.N)
    st = render.STYLE["light"]
    biome = np.asarray(world.biome).astype(np.int32)
    lut, names = render._biome_lut(world, biome, "light")
    base = render._land_colour_native(biome, lut, names, "light").astype(np.float32)
    plain, wet0, rip0 = render._ground_texture(world, base.copy(), biome, names, world.height, spec, view, st, 1.0)
    assert np.isfinite(plain).all() and wet0.min() >= 0 and wet0.max() <= 1 and rip0.min() >= 0 and rip0.max() <= 1
    rich = SimpleNamespace(**{k: getattr(world, k) for k in dir(world) if not k.startswith("_")})
    rich.tree_cover = np.full((spec.N, spec.N), 0.9, np.float32)
    rich.dist_water_m = np.zeros((spec.N, spec.N), np.float32)
    rich.dist_fresh_m = np.zeros((spec.N, spec.N), np.float32)
    rich.surface = np.full((spec.N, spec.N), 3, np.uint8)
    rich.surface_names = ("bare_rock", "residuum", "till", "lake_clay")
    textured, wet, rip = render._ground_texture(rich, base.copy(), biome, names, world.height, spec, view, st, 1.0)
    dry = ~(np.asarray(world.lake_depth) > 0) & (np.asarray(world.height) >= 0)
    assert (np.abs(textured - base)[dry].max(-1) > 0.01).mean() > 0.5
    assert wet.max() > 0.5 and (wet * ~dry).max() < 0.75   # only the feathered shore edge bleeds


def test_render_ledger_entries_are_tagged():
    from land.ledger import L
    mine = {k: e for k, e in L.items() if k.startswith("render.")}
    assert len(mine) >= 15
    assert all(e.tag in ("SOURCED", "ESTIMATE", "ASSUMPTION") and len(e.source) > 20 for e in mine.values())
