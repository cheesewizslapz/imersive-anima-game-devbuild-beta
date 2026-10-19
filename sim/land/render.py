"""Map pictures for Land v2.

`render_map(world, path, size_px=2048, theme="light")` paints a finished shaded-relief map in the
manner of good atlas cartography: soft multi-direction hillshade, ambient occlusion in valleys, a
cross-blend of biome colour and height (hypsometric) tint, a little atmospheric lift on high ground,
a river network drawn from the river vectors in stream hierarchy, lakes with a crisp shore and depth
tint, the ice sheet with faint crevasses, and a sea with a gentle depth (bathymetric) tint and a light
coastal glow. Then a title, legend, scale bar, north arrow and edge ticks. `theme="dark"` is a night
variant.

Sizes and views:
  * `size_px=2048` (screen, the default) or `size_px="print"` / `render_print(...)` for 4096 px.
  * `render_zoom(world, path, centre_xz_m, width_km)` paints a close-up of one part of the map.
    Everything (relief, line weights, river widths) is computed for the zoomed scale, so a river
    is drawn at its true width once that is wider than the minimum visible line.

`render_layers(world, outdir)` writes plain diagnostic pictures (with colour bars and units) for
every field the world has: height, temperature, precipitation, biome, bedrock, surface, deposits.

Numbers here are pure styling (colours, light angles, line weights, layout) and live in the STYLE /
PALETTE / RELIEF tables. Numbers that decide what the map shows from the world's fields (the local
relief layer, vegetation mottling, riparian corridor width, what counts as wet ground) are in
land/ledger_render.py with a tag and source. Cartographic conventions used, with their sources:
  * Light from the north-west, azimuth 315 deg, altitude 45 deg: Imhof, "Cartographic Relief
    Presentation" (1965; ESRI Press 2007), ch. 7.
  * Multi-directional hillshade (several weighted suns so no slope goes black): Mark (1992), USGS
    Open-File Report 92-422.
  * Vertical exaggeration capped at 5x (see RELIEF below): regional-scale shaded relief is normally
    exaggerated 1-5x. More than that turns small height noise on flat land into false hills, which
    is the "wormy plains" artefact. Patterson, "Shaded relief: ideas and techniques",
    https://shadedrelief.com/shaded_relief/ ; Jenny (2001) "An interactive approach to analytical
    relief shading", Cartographica 38(1-2).
  * Cross-blended hypsometric tints (land-cover colour in the lowlands giving way to height colour
    on high ground): Patterson & Jenny (2011), Cartographic Perspectives 69,
    https://doi.org/10.14714/CP69.20 .
  * Local-relief layer (a separately exaggerated high-pass of the height) so terraces, levees and
    swells of 5-20 m still show on plains: Patterson, "Resolution bumping"; Kennelly & Stewart 2014.
  * Vegetation mottling from canopy density, productivity, distance to water and surface geology,
    in the land-cover tints of Natural Earth II (Patterson); riparian corridors as wide as the
    meander belt (Williams 1986); marsh dashes for wet ground (USGS / Swisstopo marsh symbol).
  * Rivers tapered by size and drawn smallest first so main stems sit on top, with a pale casing
    on major rivers: standard topographic practice (e.g. Swisstopo / Natural Earth river styling).
"""
from __future__ import annotations

import math
import os
from dataclasses import dataclass

import numpy as np
from PIL import Image, ImageDraw, ImageFilter, ImageFont
from scipy import ndimage

from land.ledger import get

M_PER_KM = 1000.0
SCREEN_PX = 2048
PRINT_PX = 4096

# ----------------------------------------------------------------------------- palette and style
# Biome colours, matched to biome names by keyword (first match wins; underscores read as spaces).
# Muted natural tones in the manner of Natural Earth / Tom Patterson. All land colours sit in a narrow
# lightness band (about L* 55-85) so the hillshade, not the tint, carries the landform; neighbours
# also differ in lightness so the map still reads for colour-blind viewers.
PALETTE = {
    #  keyword               light        dark (night variant)
    "ice":               ("#eef3f6", "#c3cfd9"),
    "polar desert":      ("#d8d6cb", "#666760"),
    "tundra":            ("#b9bca0", "#5c6353"),
    "alpine":            ("#b9b2a2", "#69645a"),
    "bare rock":         ("#b4ab9d", "#67625a"),
    "boreal":            ("#71896a", "#334636"),
    "taiga":             ("#71896a", "#334636"),
    "temperate rainforest": ("#6b8e6b", "#2f4a35"),
    "tropical rainforest": ("#5f8a5f", "#2a462f"),
    "rainforest":        ("#5f8a5f", "#2a462f"),
    "temperate forest":  ("#87a072", "#43563a"),
    "deciduous":         ("#87a072", "#43563a"),
    "tropical seasonal": ("#88a368", "#455a35"),
    "tropical":          ("#5f8a5f", "#2a462f"),
    "riparian":          ("#8fa978", "#47593d"),
    "wetland":           ("#92a996", "#41574c"),
    "marsh":             ("#92a996", "#41574c"),
    "bog":               ("#92a996", "#41574c"),
    "savanna":           ("#c8bc86", "#6b6242"),
    "woodland":          ("#adad80", "#5a5c40"),
    "shrub":             ("#b4ad82", "#5f5b42"),
    "grassland":         ("#cbc795", "#696945"),
    "steppe":            ("#cbc795", "#696945"),
    "prairie":           ("#cbc795", "#696945"),
    "cold desert":       ("#d3caab", "#6c6551"),
    "desert":            ("#dfcfa2", "#746844"),
    "forest":            ("#7f9868", "#3f5437"),
    "water":             ("#a8c6d6", "#1d3346"),
    "lake":              ("#a8c6d6", "#1d3346"),
    "ocean":             ("#a8c6d6", "#1d3346"),
}
FALLBACK_BIOME = ("#b9b48e", "#5f5d4a")
# Biome names that are water or ice: drawn from the water / ice layers, never as a land tint entry.
WATER_ICE_BIOMES = ("ocean", "sea", "lake", "water", "ice", "ice sheet", "glacier")

# Default biome ids -> names, used when the world does not supply `biome_names`.
DEFAULT_BIOME_NAMES = {
    0: "Ice sheet", 1: "Tundra", 2: "Boreal forest", 3: "Temperate grassland",
    4: "Temperate forest", 5: "Temperate rainforest", 6: "Shrubland", 7: "Cold desert",
    8: "Hot desert", 9: "Savanna", 10: "Tropical seasonal forest", 11: "Tropical rainforest",
    12: "Alpine", 13: "Wetland", 14: "Water",
}

# Hypsometric (height) tint, metres above sea level -> colour. It is cross-blended with the biome
# colour (weight in RELIEF): the lowlands keep their land-cover colour, high ground fades through
# warm stone to pale rock and snow, as on classic atlas maps.
HYPSO = {
    "light": [(0, "#c3c79f"), (500, "#cbc9a1"), (1000, "#d2c7a0"), (1600, "#cdb99b"),
              (2300, "#c3b6a7"), (3000, "#d6d3ce"), (3800, "#f1f1ef"), (6000, "#ffffff")],
    "dark":  [(0, "#4b5341"), (500, "#525644"), (1000, "#5a5643"), (1600, "#5d5545"),
              (2300, "#5f5a54"), (3000, "#6f6d6a"), (3800, "#8c8d90"), (6000, "#aeb0b4")],
}

RELIEF = dict(
    # Vertical exaggeration: aim for the 98th-percentile slope to read at TARGET deg, never below 1x
    # and never above VE_MAX (cartographic rationale in the module docstring).
    target_slope_deg=35.0, ve_max=5.0,
    # Generalisation (Swiss style): a broad, smoothed surface draws the big forms, a fine one adds
    # texture. Widths in metres so the look is the same at every output size and zoom.
    broad_m=380.0, fine_m=90.0, broad_w=0.62,
    # Ambient occlusion from real (not exaggerated) relief: a hollow AO_REF_M deep gets full shadow,
    # so flat plains get almost none and mountain valleys get plenty. Window radii in metres.
    ao_ref_m=90.0, ao_windows_m=((500.0, 0.45), (1500.0, 0.35), (4500.0, 0.20)),
    # Hypsometric cross-blend: weight of the height tint rises from LOW to LOW+RISE over these heights.
    hyp_low=0.10, hyp_rise=0.78, hyp_from_m=900.0, hyp_to_m=3200.0,
    # Relative lightness: within one map, higher ground is a touch lighter (a classic hypsometric cue).
    # Amplitude is scaled down when the whole map spans little height, so a flat map stays flat.
    rel_light=0.06, rel_full_range_m=600.0,
    # Atmospheric lift on high ground: blend toward a pale sky tone, 0 below FROM, LIFT at TO.
    lift_from_m=1400.0, lift_to_m=4200.0, lift=0.16,
    # Swiss-style contrast: relief shading a little stronger on high ground.
    contrast_low=0.88, contrast_high=1.18,
)

STYLE = {
    "light": dict(
        sea_ramp=[(0.0, "#cfe4ec"), (0.25, "#b5d3e1"), (0.6, "#97bbd3"), (1.0, "#7ba3c2")],
        coast_glow="#eef6f6", coast_glow_strength=0.32, coast_line="#5b86a3",
        lake_ramp=[(0.0, "#a9cde1"), (0.45, "#8ab7d4"), (1.0, "#5f93bf")],
        lake_line="#4d7d9e", lake_glow="#d6eaf2",
        stream="#4f87ba", river="#22629f", casing="#f6f7f1", casing_alpha=0.78,
        ice_hi="#fbfdff", ice_lo="#cfdeea", crevasse="#9fb8cc", ice_line="#8eaac0",
        shadow_tint="#34405e", highlight_tint="#fff8e6", sky="#eef2f3",
        moist_tint="#55735f", riparian_tint="#5f8657", wet_tint="#5b7a74", wet_hatch="#3f5a58",
        poor_tint="#cfc9a3",
        panel="#fbfaf6", panel_alpha=228, ink="#2b2f33", ink_soft="#6a6f73", rule="#c9c6bc",
        frame="#2b2f33", vignette=0.08,
        relief_strength=1.25, ao_strength=0.7, base_light=1.0, gamma=1.0,
    ),
    "dark": dict(
        sea_ramp=[(0.0, "#1f3d53"), (0.3, "#183449"), (0.65, "#12293d"), (1.0, "#0d2032")],
        coast_glow="#3b6c8a", coast_glow_strength=0.30, coast_line="#5ea2c7",
        lake_ramp=[(0.0, "#24506c"), (0.45, "#173a54"), (1.0, "#0c2436")],
        lake_line="#6fb3d6", lake_glow="#2f5f7c",
        stream="#4a8fbd", river="#8fd8f6", casing="#0b141c", casing_alpha=0.70,
        ice_hi="#cfdbe6", ice_lo="#71889c", crevasse="#5d7488", ice_line="#9bb7cc",
        shadow_tint="#05070d", highlight_tint="#d9e6ff", sky="#8e9cab",
        moist_tint="#1f3a30", riparian_tint="#2f5a33", wet_tint="#1e3b3a", wet_hatch="#0f2423",
        poor_tint="#6a6749",
        panel="#11161c", panel_alpha=214, ink="#e7ebee", ink_soft="#98a3ab", rule="#3a434c",
        frame="#d0d6db", vignette=0.24,
        relief_strength=1.35, ao_strength=0.8, base_light=1.06, gamma=1.0,
    ),
}

# Rivers: minimum visible line width in pixels at the 2048 px screen size (scaled with picture size),
# tapering from the smallest stream to the largest river by log discharge. A river is drawn at
# max(true width, minimum), so once its real width is the wider of the two it is shown true to scale.
RIVER = dict(min_px_small=0.75, min_px_big=2.8, shore_overlap_px=2.0, casing_px=0.85, casing_from_rel=0.45,
             colour_gamma=0.65)

# Lighting: four sun directions (degrees clockwise from north) with weights, sun altitude in degrees.
# The north-west light carries most weight (Imhof); the others fill shadows (Mark 1992).
LIGHTS = [(315, 0.50), (270, 0.18), (360, 0.18), (225, 0.14)]
SUN_ALT = 45.0

FONT_DIR = "/usr/share/fonts/opentype/inter"


# ----------------------------------------------------------------------------- small helpers
def _rgb(hexstr):
    h = hexstr.lstrip("#")
    return np.array([int(h[i:i + 2], 16) for i in (0, 2, 4)], np.float32) / 255.0


def _font(size, weight="Regular", display=False):
    name = f"{'InterDisplay' if display else 'Inter'}-{weight}.otf"
    try:
        return ImageFont.truetype(os.path.join(FONT_DIR, name), int(size))
    except OSError:
        try:
            return ImageFont.truetype("DejaVuSans.ttf", int(size))
        except OSError:
            return ImageFont.load_default()


def _get(world, name):
    """Find a field on the world or on one of its sub-objects (climate, geology, ...)."""
    if hasattr(world, name):
        return getattr(world, name)
    for sub in ("climate", "terrain", "hydro", "geology", "ecology"):
        obj = getattr(world, sub, None)
        if obj is not None and hasattr(obj, name):
            return getattr(obj, name)
    return None


@dataclass(frozen=True)
class View:
    """The part of the world a picture shows: top-left corner (x0 east, z0 south, metres from the map
    centre), side length in metres, and picture size in pixels. The whole map is one View."""
    x0: float
    z0: float
    width_m: float
    size: int

    @property
    def m_per_px(self):
        return self.width_m / self.size


def _full_view(spec, size):
    half = spec.half_m
    return View(-half, -half, 2.0 * half, int(size))


def _sample(a, spec, view, order=1):
    """Resample a world grid (N x N, cell centres) onto the view's pixel centres. Edges clamp."""
    a = np.asarray(a, np.float32)
    n0, n1 = a.shape
    cell = spec.N * spec.cell_m / n0          # grids are always the full map; allow coarser copies
    half = spec.half_m
    p = (np.arange(view.size, dtype=np.float64) + 0.5) * view.m_per_px
    c = ((view.x0 + p + half) / cell - 0.5).astype(np.float32)
    r = ((view.z0 + p + half) / cell - 0.5).astype(np.float32)
    if view.x0 <= -half + 1e-6 and view.z0 <= -half + 1e-6 and abs(view.width_m - 2 * half) < 1e-3 \
            and view.size == n0 == n1:
        return a.copy()
    out = np.empty((view.size, view.size), np.float32)
    step = 256                                  # row blocks keep the coordinate arrays small
    for i in range(0, view.size, step):
        rr = np.broadcast_to(r[i:i + step, None], (len(r[i:i + step]), view.size))
        cc = np.broadcast_to(c[None, :], rr.shape)
        out[i:i + step] = ndimage.map_coordinates(a, [rr, cc], order=order, mode="nearest")
    return out


def _resize(a, size, order=1):
    """Resample a grid to size x size over its whole extent (cell-centred, edges clamped)."""
    a = np.asarray(a, np.float32)
    if a.shape[0] == size and a.shape[1] == size:
        return a.copy()
    n0, n1 = a.shape
    r = (np.arange(size, dtype=np.float32) + 0.5) * n0 / size - 0.5
    c = (np.arange(size, dtype=np.float32) + 0.5) * n1 / size - 0.5
    rr, cc = np.meshgrid(r, c, indexing="ij")
    return ndimage.map_coordinates(a, [rr, cc], order=order, mode="nearest").astype(np.float32)


def _smoothstep(e0, e1, x):
    t = np.clip((x - e0) / (e1 - e0), 0.0, 1.0)
    return t * t * (3 - 2 * t)


def _edge_alpha(field, level=0.0):
    """Anti-aliased coverage of field > level, one pixel wide, from the local gradient."""
    gy, gx = np.gradient(field)
    g = np.maximum(np.hypot(gx, gy), 1e-6)
    return np.clip(0.5 + (field - level) / g, 0.0, 1.0).astype(np.float32)


def _mask_alpha(mask_native, spec, view):
    """Anti-aliased picture coverage of a cell mask, with the cell staircase rounded off."""
    m = ndimage.gaussian_filter(mask_native.astype(np.float32), 0.8)
    return _edge_alpha(_sample(m, spec, view, order=3), 0.5)


def _ramp(values, stops):
    """Piecewise-linear colour ramp; stops = [(value, '#hex'), ...] sorted by value."""
    xs = np.array([s[0] for s in stops], np.float32)
    cs = np.stack([_rgb(s[1]) for s in stops])
    out = np.empty(values.shape + (3,), np.float32)
    for k in range(3):
        out[..., k] = np.interp(values, xs, cs[:, k])
    return out


def _mix(a, b, t):
    t = t[..., None] if np.ndim(t) == a.ndim - 1 else t
    return a + (b - a) * t


def _hillshade(h, px_m, az_deg, alt_deg):
    """Lambertian hillshade, 0..1. Rows run north to south, so 'up' in the image is north."""
    gy, gx = np.gradient(np.asarray(h, np.float32), np.float32(px_m))
    az = math.radians(az_deg)
    alt = math.radians(alt_deg)
    lx, ly, lz = math.sin(az) * math.cos(alt), -math.cos(az) * math.cos(alt), math.sin(alt)
    norm = np.sqrt(gx * gx + gy * gy + 1.0)
    return np.clip((-gx * lx - gy * ly + lz) / norm, 0.0, 1.0)


def _auto_exaggeration(h, px_m):
    """Vertical exaggeration for the shading.

    Aim: the 98th-percentile slope on the picture reads at about RELIEF['target_slope_deg'], so
    gentle uplands still show their form. Capped at RELIEF['ve_max'] (5x): regional atlas relief is
    exaggerated 1-5x (Patterson; Jenny 2001). Beyond that, a plain with a few metres of height noise
    turns into busy false bumps ("wormy" plains), which misstates the land. Never below 1x.
    """
    gy, gx = np.gradient(h, px_m)
    s = np.hypot(gx, gy)
    p = float(np.quantile(s, 0.98)) if s.size else 0.0
    if p <= 1e-6:
        return 1.0
    return float(np.clip(math.tan(math.radians(RELIEF["target_slope_deg"])) / p, 1.0, RELIEF["ve_max"]))


# ----------------------------------------------------------------------------- relief
def _blur(a, sigma):
    """Gaussian blur; large blurs run on a reduced copy (same look, a fraction of the time)."""
    f = int(sigma // 6)
    if f < 2:
        return ndimage.gaussian_filter(a, sigma)
    small = a[: a.shape[0] // f * f, : a.shape[1] // f * f]
    small = small.reshape(small.shape[0] // f, f, small.shape[1] // f, f).mean((1, 3))
    small = ndimage.gaussian_filter(small, sigma / f)
    return ndimage.zoom(small, (a.shape[0] / small.shape[0], a.shape[1] / small.shape[1]), order=1)


def _local_relief(h, px_m):
    """Shade of the local relief: height minus its mean over render.relief.local_window_m.

    This is the layer that makes a plain readable. The main shading exaggerates the whole surface at most
    5x, so a 10 m terrace on a flat plain stays invisible; the high-pass residual keeps only such local
    forms (terraces, levees, swells, kettles) and is exaggerated on its own until the slope most ground has (its
    render.relief.local_slope_quantile quantile) reads at render.relief.local_target_slope_deg (capped at render.relief.local_ve_max). Residuals under
    render.relief.local_floor_m are flattened so grid rounding noise is not amplified. Returns
    (shade 0..1, exaggeration used). Ledger: land/ledger_render.py.
    """
    win = max(get("render.relief.local_window_m") / px_m, 1.0)
    local = h - _blur(h, win)
    floor = np.float32(get("render.relief.local_floor_m"))
    local = np.sign(local) * np.maximum(np.abs(local) - floor, 0.0)
    local = ndimage.gaussian_filter(local, max(RELIEF["fine_m"] / px_m, 0.6))
    gy, gx = np.gradient(local, px_m)
    slope = np.hypot(gx, gy)
    has = slope > 1e-7                       # only ground that has local relief sets the exaggeration
    p = float(np.quantile(slope[has], get("render.relief.local_slope_quantile"))) if has.any() else 0.0
    if p <= 1e-7:
        return np.full_like(h, math.sin(math.radians(SUN_ALT))), 1.0
    ve = float(np.clip(math.tan(math.radians(get("render.relief.local_target_slope_deg"))) / p, 1.0,
                       get("render.relief.local_ve_max")))
    local *= np.float32(ve)
    shade = np.zeros_like(h)
    for az, w in LIGHTS:
        shade += w * _hillshade(local, px_m, az, SUN_ALT)
    return shade.astype(np.float32), ve


def _relief(h, px_m, with_ao=True, with_local=True):
    """Swiss-style generalised multi-direction hillshade and ambient occlusion.

    Returns (shade, ao, ve): shade 0..1 where flat ground = sin(sun altitude); ao <= 1, lower in
    hollows; ve = (main exaggeration, local-layer exaggeration). The hillshade blends a smoothed surface
    (big forms, drawn boldly) with a detailed one (texture), as Swiss cartographers did by hand, and, with
    `with_local`, a separately exaggerated local-relief layer so low-relief ground still shows its form.
    """
    h = np.asarray(h, np.float32)
    ve = _auto_exaggeration(h, px_m)
    hz = h * np.float32(ve)
    broad = ndimage.gaussian_filter(hz, max(RELIEF["broad_m"] / px_m, 1.5))
    fine = ndimage.gaussian_filter(hz, max(RELIEF["fine_m"] / px_m, 0.6))
    wb = RELIEF["broad_w"]
    shade = np.zeros_like(h)
    for az, w in LIGHTS:
        shade += w * (wb * _hillshade(broad, px_m, az, SUN_ALT) + (1 - wb) * _hillshade(fine, px_m, az, SUN_ALT))
    if with_local:
        local_shade, ve_local = _local_relief(h, px_m)
        wl = get("render.relief.local_weight")
        shade = (1.0 - wl) * shade + wl * local_shade
    else:
        ve_local = 1.0
    ve = (ve, ve_local)
    ao = np.ones_like(h)
    if not with_ao:
        return shade.astype(np.float32), ao, ve
    for radius_m, w in RELIEF["ao_windows_m"]:
        d = h - _blur(h, max(radius_m / px_m, 1.0))          # real metres below the neighbourhood
        ao -= w * np.clip(-d / RELIEF["ao_ref_m"], 0, 1.4) * 0.35
    return shade.astype(np.float32), np.clip(ao, 0.45, 1.0).astype(np.float32), ve


# ----------------------------------------------------------------------------- biomes and labels
def _biome_names(world):
    names = _get(world, "biome_names")
    if names is None:
        return dict(DEFAULT_BIOME_NAMES)
    if isinstance(names, dict):
        return {int(k): str(v) for k, v in names.items()}
    return {i: str(v) for i, v in enumerate(names)}


def _norm(name):
    return str(name).replace("_", " ").replace("-", " ").strip().lower()


_SMALL_WORDS = {"and", "or", "of", "the", "in", "on", "with"}


def _title_case(name):
    words = _norm(name).split()
    return " ".join(w if (k and w in _SMALL_WORDS) else w[:1].upper() + w[1:] for k, w in enumerate(words))


def _display_names(world, names):
    """id -> clean display name. Uses ecology's `biome_labels` when present (a dict keyed by id or by
    raw name, or a sequence aligned with the ids); otherwise title case without underscores."""
    labels = _get(world, "biome_labels")
    out = {}
    for i, raw in names.items():
        lab = None
        if isinstance(labels, dict):
            lab = labels.get(i, labels.get(raw))
        elif isinstance(labels, (list, tuple)) and 0 <= i < len(labels):
            lab = labels[i]
        out[i] = str(lab) if lab else _title_case(raw)
    return out


def _is_water_or_ice(name):
    return _norm(name) in WATER_ICE_BIOMES


def _biome_colour(name, theme):
    low = _norm(name)
    for key, cols in PALETTE.items():
        if key in low:
            return cols[0 if theme == "light" else 1]
    return FALLBACK_BIOME[0 if theme == "light" else 1]


def _biome_lut(world, biome, theme):
    names = _biome_names(world)
    ids = np.unique(biome)
    lut_len = int(max(ids.max() if ids.size else 0, max(names) if names else 0)) + 1
    lut = np.tile(_rgb(FALLBACK_BIOME[0 if theme == "light" else 1]), (lut_len, 1))
    for i in range(lut_len):
        if i in names:
            lut[i] = _rgb(_biome_colour(names[i], theme))
    return lut, names


def _land_colour_native(biome, lut, names, theme):
    """Biome colour per cell. Water/ice biome cells borrow the colour of the nearest land biome, so a
    lake or sea edge never shows a strip of 'water' tint on the land side of the shoreline."""
    wet = np.zeros(len(lut), bool)
    for i, nm in names.items():
        if i < len(wet) and _is_water_or_ice(nm):
            wet[i] = True
    b = np.clip(biome, 0, len(lut) - 1)
    wet_cells = wet[b]
    if wet_cells.any() and (~wet_cells).any():
        _, (ri, ci) = ndimage.distance_transform_edt(wet_cells, return_indices=True)
        b = b[ri, ci]
    return lut[b]


# ----------------------------------------------------------------------------- rivers
def _chaikin(xy, cols, iterations=2):
    """Corner-cutting smoothing (Chaikin 1974) so grid-stepped river lines bend naturally.

    End points are kept, so tributaries still meet their main stem. `cols` are per-vertex values
    (width, discharge) carried along by the same weights.
    """
    for _ in range(iterations):
        if len(xy) < 3:
            break
        a, b = xy[:-1], xy[1:]
        q = np.empty((2 * len(a), 2))
        q[0::2] = 0.75 * a + 0.25 * b
        q[1::2] = 0.25 * a + 0.75 * b
        new_cols = []
        for c in cols:
            ca, cb = c[:-1], c[1:]
            nc = np.empty(2 * len(ca))
            nc[0::2] = 0.75 * ca + 0.25 * cb
            nc[1::2] = 0.25 * ca + 0.75 * cb
            new_cols.append(np.concatenate([[c[0]], nc, [c[-1]]]))
        xy = np.vstack([xy[:1], q, xy[-1:]])
        cols = new_cols
    return xy, cols


def _split_by_lake(lines, part):
    """Cut each river polyline into pieces on land or in a lake crossing (RiverLine.in_lake).

    part "land" keeps the dry reaches, "lake" keeps the crossings, "all" keeps everything. Each piece
    reaches one vertex into its neighbour so the pieces join without a gap."""
    if part == "all":
        return lines
    want = (part == "lake")
    out = []
    for r in lines:
        fl = r.get("in_lake")
        if fl is None or len(fl) != len(r["xy"]):
            if not want:
                out.append(r)
            continue
        fl = np.asarray(fl, bool)
        n = len(fl)
        a = 0
        for k in range(1, n + 1):
            if k == n or fl[k] != fl[a]:
                if fl[a] == want:
                    lo, hi = max(a - 1, 0), min(k + 1, n)
                    out.append({**r, "xy": np.asarray(r["xy"])[lo:hi], "width_m": np.asarray(r["width_m"])[lo:hi],
                                "q": np.asarray(r["q"])[lo:hi], "in_lake": None})
                a = k
    return out


def _dash_runs(pts, dash, gap):
    """Cut one polyline (page pixels) into dash pieces of `dash` px separated by `gap` px."""
    p = np.asarray(pts, np.float64)
    if len(p) < 2:
        return []
    d = p[1:] - p[:-1]
    seg = np.hypot(d[:, 0], d[:, 1])
    cum = np.concatenate([[0.0], np.cumsum(seg)])
    period = dash + gap
    pieces, s = [], 0.0
    while s < cum[-1]:
        e = min(s + dash, cum[-1])
        piece = []
        for t in (s, e):
            k = int(np.searchsorted(cum, t, side="right") - 1)
            k = min(max(k, 0), len(seg) - 1)
            f = 0.0 if seg[k] <= 0 else (t - cum[k]) / seg[k]
            piece.append((p[k] + d[k] * f).tolist())
        inner = (cum > s) & (cum < e)
        mid = [tuple(v) for v in p[inner]]
        pieces.append([tuple(piece[0])] + mid + [tuple(piece[1])])
        s += period
    return pieces


def _draw_rivers(river_lines, view, st, part="all"):
    """Rasterise the river network. Returns (casing_alpha, fill_rgb, fill_alpha), all float 0..1.

    * Width: max(true width at this scale, a minimum visible width that tapers with log discharge).
    * Colour: from the light 'stream' blue to the dark saturated 'river' blue with discharge.
    * Hierarchy: casings first (all rivers), then fills from the smallest stream up, so main stems
      paint over their tributaries and confluences read cleanly.
    * Super-sampled 3x (2x above 2048 px) and box-filtered: anti-aliased lines, sub-pixel widths.
    """
    size = view.size
    z = np.zeros((size, size), np.float32)
    lines = [r for r in river_lines if len(r["xy"]) >= 2 and len(r["q"])]
    if not lines:
        return z, np.zeros((size, size, 3), np.float32), z, 0.0
    qmax_all = max(float(np.max(r["q"])) for r in lines)
    lines = [r for r in _split_by_lake(lines, part) if len(r["xy"]) >= 2]
    if not lines:
        return z, np.zeros((size, size, 3), np.float32), z, qmax_all
    ss = 3 if size <= SCREEN_PX else 2
    u = size / SCREEN_PX
    qmax = max(qmax_all, 1e-6)
    lq_max = math.log10(qmax + 1.0)
    scale = ss / view.m_per_px
    S = size * ss
    cas = Image.new("L", (S, S), 0)
    cov = Image.new("L", (S, S), 0)
    col = Image.new("RGB", (S, S), (0, 0, 0))
    dc, dv, dl = ImageDraw.Draw(cas), ImageDraw.Draw(cov), ImageDraw.Draw(col)
    c_small, c_big = _rgb(st["stream"]), _rgb(st["river"])
    x1, z1 = view.x0 + view.width_m, view.z0 + view.width_m
    order = sorted(range(len(lines)), key=lambda i: (float(np.max(lines[i]["q"])), lines[i].get("order", 0)))
    runs = []
    for i in order:
        r = lines[i]
        xy = np.asarray(r["xy"], np.float64)
        pad = float(np.max(r["width_m"])) + 4 * view.m_per_px
        if (xy[:, 0].max() < view.x0 - pad or xy[:, 0].min() > x1 + pad or
                xy[:, 1].max() < view.z0 - pad or xy[:, 1].min() > z1 + pad):
            continue
        if len(xy) >= 5:   # soften the one-cell D8 staircase; end points stay put so the network joins
            sm = xy.copy()
            sm[1:-1] = 0.25 * xy[:-2] + 0.5 * xy[1:-1] + 0.25 * xy[2:]
            xy = sm
        xy, (wm, q) = _chaikin(xy, [np.asarray(r["width_m"], np.float64), np.asarray(r["q"], np.float64)])
        px = (xy[:, 0] - view.x0) * scale
        py = (xy[:, 1] - view.z0) * scale
        rel = np.clip(np.log10(np.maximum(q, 0) + 1.0) / lq_max, 0, 1) if lq_max > 0 else np.ones_like(q)
        w_min = (RIVER["min_px_small"] + (RIVER["min_px_big"] - RIVER["min_px_small"]) * rel) * u
        w_px = np.maximum(wm / view.m_per_px, w_min) * ss
        wq = np.maximum(np.round(w_px).astype(int), 1)
        seasonal = not bool(r.get("perennial", True))
        # a stream that runs dry part of the year is drawn broken, the usual map sign for an intermittent
        # watercourse; dash and gap are fixed on the page, not on the ground
        start = 0
        for k in range(1, len(xy) + 1):
            if k == len(xy) or wq[k] != wq[start]:
                end = min(k + 1, len(xy))
                pts = list(zip(px[start:end], py[start:end]))
                if len(pts) >= 2:
                    rl = float(np.mean(rel[start:end]))
                    if seasonal:
                        pts = _dash_runs(pts, get("render.river.dash_px") * u * ss, get("render.river.gap_px") * u * ss)
                    runs.append((pts, int(wq[start]), rl, seasonal))
                start = k

    def _line(draw, pts, width, fill):
        # exact-width quads plus a round disc on every vertex: clean round joins and caps at any
        # width (Pillow's wide lines and 'curve' joints leave notches and beads on dense polylines)
        if width <= 2:
            draw.line(pts, fill=fill, width=width)
            return
        p = np.asarray(pts, np.float64)
        d = p[1:] - p[:-1]
        ln = np.maximum(np.hypot(d[:, 0], d[:, 1]), 1e-9)
        nx, ny = -d[:, 1] / ln * (width / 2.0), d[:, 0] / ln * (width / 2.0)
        for k in range(len(d)):        # each segment as an exact-width quad
            a, b = p[k], p[k + 1]
            draw.polygon([(a[0] + nx[k], a[1] + ny[k]), (b[0] + nx[k], b[1] + ny[k]),
                          (b[0] - nx[k], b[1] - ny[k]), (a[0] - nx[k], a[1] - ny[k])], fill=fill)
        rad = width / 2.0
        for (x0, y0) in pts:           # round joins and caps
            draw.ellipse((x0 - rad, y0 - rad, x0 + rad, y0 + rad), fill=fill)

    # casings under everything (major rivers only: on small streams a casing is just clutter)
    c_extra = int(round(2 * RIVER["casing_px"] * u * ss))
    for pts, width, rl, seasonal in runs:
        if rl >= RIVER["casing_from_rel"]:
            a = int(255 * _smoothstep(RIVER["casing_from_rel"], RIVER["casing_from_rel"] + 0.2, rl))
            for seg in (pts if seasonal else [pts]):
                _line(dc, seg, width + c_extra, a)
    for pts, width, rl, seasonal in runs:
        t = rl ** RIVER["colour_gamma"]
        c = tuple(int(255 * v + 0.5) for v in (c_small + (c_big - c_small) * t))
        if seasonal:
            for seg in pts:
                _line(dl, seg, width, c)
                _line(dv, seg, width, 255)
        else:
            _line(dl, pts, width, c)
            _line(dv, pts, width, 255)
    cas = np.asarray(cas.resize((size, size), Image.BOX), np.float32) / 255.0
    cov_a = np.asarray(cov.resize((size, size), Image.BOX), np.float32) / 255.0
    rgb = np.asarray(col.resize((size, size), Image.BOX), np.float32) / 255.0
    rgb = rgb / np.maximum(cov_a, 1e-4)[..., None]          # un-premultiply (background was black)
    return cas, np.clip(rgb, 0, 1), cov_a, qmax


# ----------------------------------------------------------------------------- ice texture
def _crevasses(ice_surface, mask, size, seed, k_scale=1.0):
    """Faint crevasse dashes running across the ice flow, strongest on steep ice and near margins."""
    gen = np.random.default_rng(seed)   # presentation-only noise, fixed by the world seed
    noise = gen.standard_normal((size, size)).astype(np.float32)
    k = max(size / 2048.0, 0.4) * k_scale
    along_x = ndimage.gaussian_filter(noise, (0.6 * k, 3.5 * k))
    along_y = ndimage.gaussian_filter(noise, (3.5 * k, 0.6 * k))
    along_x /= along_x.std() + 1e-6
    along_y /= along_y.std() + 1e-6
    gy, gx = np.gradient(ndimage.gaussian_filter(ice_surface, 6.0 * k))
    mag = np.hypot(gx, gy) + 1e-6
    wx = (np.abs(gy) / mag) ** 2
    streak = wx * along_x + (1 - wx) * along_y
    lines = np.clip((np.abs(streak) - 1.8) * 1.4, 0, 1)
    patch = ndimage.gaussian_filter(gen.standard_normal((size, size)).astype(np.float32), 18 * k)
    patch = np.clip(patch / (patch.std() + 1e-6), 0, 1)
    inside = mask > 0.5
    steep = mag / (np.quantile(mag[inside], 0.85) + 1e-6) if inside.any() else mag * 0
    margin = np.exp(-ndimage.distance_transform_edt(inside) / (size * 0.025))
    strength = np.clip(0.6 * np.clip(steep, 0, 1.5) + 0.6 * margin, 0, 1) * patch
    return (lines * strength * mask).astype(np.float32)


def _sea_mask(world, height, lake_depth):
    """Open sea. Uses the world's own `ocean` mask when it has one (hydro: sea joined to the map
    edge); otherwise cells below sea level, not lake, joined to the map edge."""
    oc = _get(world, "ocean")
    if oc is not None and np.shape(oc) == np.shape(height):
        return np.asarray(oc, bool)
    below = (height < 0) & (lake_depth <= 0)
    if not below.any():
        return below
    lab, _ = ndimage.label(below)
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    edge = edge[edge > 0]
    return np.isin(lab, edge)


def _inside_smooth(values, mask, sigma):
    """Gaussian smoothing of `values` using only cells inside `mask` (normalised convolution)."""
    m = mask.astype(np.float32)
    num = ndimage.gaussian_filter(values * m, sigma)
    den = ndimage.gaussian_filter(m, sigma)
    return np.where(den > 1e-4, num / np.maximum(den, 1e-4), 0).astype(np.float32)


def _shoreline(a):
    """A crisp ~1 px line on the outer edge of a coverage layer."""
    edge = np.clip(a * (1 - a) * 4.0, 0, 1)
    return np.maximum(edge, ndimage.maximum_filter(edge, 2) * 0.45)


# ----------------------------------------------------------------------------- ground texture
def _surface_codes(world):
    """Surface class name -> code from the world's own class list (geology.surface_names)."""
    names = _get(world, "surface_names")
    if names is None:
        return {}
    if isinstance(names, dict):
        return {str(v): int(k) for k, v in names.items()}
    return {str(nm): i for i, nm in enumerate(names)}


def _corridor_alpha(river_lines, view, u):
    """Coverage 0..1 of the riparian corridor: each river drawn as wide as its meander belt
    (Williams 1986, render.riparian.*), feathered at the edge. Returns zeros when there are no rivers."""
    size = view.size
    lines = [r for r in river_lines if len(r["xy"]) >= 2]
    if not lines:
        return np.zeros((size, size), np.float32)
    mult, ex = get("render.riparian.belt_width_mult"), get("render.riparian.belt_width_exp")
    w_min = get("render.riparian.min_px") * u
    img = Image.new("L", (size, size), 0)
    d = ImageDraw.Draw(img)
    x1, z1 = view.x0 + view.width_m, view.z0 + view.width_m
    for r in lines:
        xy = np.asarray(r["xy"], np.float64)
        wm = np.asarray(r["width_m"], np.float64)
        belt = mult * np.power(np.maximum(wm, 0.0), ex)
        pad = float(belt.max()) + 4 * view.m_per_px
        if (xy[:, 0].max() < view.x0 - pad or xy[:, 0].min() > x1 + pad or
                xy[:, 1].max() < view.z0 - pad or xy[:, 1].min() > z1 + pad):
            continue
        px = (xy[:, 0] - view.x0) / view.m_per_px
        py = (xy[:, 1] - view.z0) / view.m_per_px
        wpx = np.maximum(np.round(np.maximum(belt / view.m_per_px, w_min)).astype(int), 1)
        start = 0
        for k in range(1, len(xy) + 1):
            if k == len(xy) or wpx[k] != wpx[start]:
                end = min(k + 1, len(xy))
                pts = list(zip(px[start:end], py[start:end]))
                if len(pts) >= 2:
                    d.line(pts, fill=255, width=int(wpx[start]), joint="curve")
                start = k
    a = np.asarray(img, np.float32) / 255.0
    return ndimage.gaussian_filter(a, max(1.2 * u, 0.8)).astype(np.float32)


def _ground_texture(world, land, biome, names, height, spec, view, st, u):
    """Mottle the land colour from the world's own fields so flat country still reads.

    In order: canopy density (tree_cover) darkens; poor ground (low npp within its biome) pales; ground
    near water takes a moist tint; the surface geology class shifts the tint (alluvium, lake clay, outwash,
    dunes, peat, rock); riparian corridors as wide as each river's meander belt tint toward floodplain
    wood; wet ground (flat, beside fresh water, or lake-clay plain) takes a dark tone with marsh dashes.
    Every strength and threshold is in land/ledger_render.py. Fields the world lacks are skipped.
    Returns (land colour, wet-ground alpha, riparian-corridor alpha).
    """
    size = view.size
    zeros = np.zeros((size, size), np.float32)
    water_ice = np.zeros(biome.shape, bool)
    for i, nm in names.items():
        if _is_water_or_ice(nm):
            water_ice |= biome == i
    dry_n = ~water_ice
    dry = _sample(dry_n.astype(np.float32), spec, view, order=1)

    tc = _get(world, "tree_cover")
    if tc is not None and np.shape(tc) == biome.shape:
        t = _sample(np.nan_to_num(np.asarray(tc, np.float32)), spec, view, order=1)
        land = land * (1.0 - get("render.veg.cover_darken") * np.clip(t, 0, 1))[..., None]

    npp = _get(world, "npp_g_m2_yr")
    if npp is not None and np.shape(npp) == biome.shape:
        npp = np.nan_to_num(np.asarray(npp, np.float32))
        norm = np.ones(biome.shape, np.float32)
        for i in np.unique(biome[dry_n]):
            m = (biome == i) & dry_n
            if m.sum() < 16:
                continue
            lo, hi = np.quantile(npp[m], [0.10, 0.90])
            if hi - lo > 1e-6:
                norm[m] = np.clip((npp[m] - lo) / (hi - lo), 0, 1)
        poor = (1.0 - _sample(norm, spec, view, order=1)) * dry * get("render.veg.npp_lighten")
        land = _mix(land, np.broadcast_to(_rgb(st["poor_tint"]), land.shape), poor)

    dw = _get(world, "dist_water_m")
    if dw is not None and np.shape(dw) == biome.shape:
        rng_m = get("render.veg.moisture_range_m")
        moist = 1.0 - np.clip(np.nan_to_num(np.asarray(dw, np.float32), posinf=rng_m) / rng_m, 0, 1)
        moist = _sample(moist, spec, view, order=1) * dry * get("render.veg.moisture_strength")
        land = _mix(land, np.broadcast_to(_rgb(st["moist_tint"]), land.shape), moist)

    surf = _get(world, "surface")
    codes = _surface_codes(world)
    lake_clay_n = np.zeros(biome.shape, bool)
    if surf is not None and np.shape(surf) == biome.shape and codes:
        surf = np.asarray(surf)
        tints = get("render.surface.tints")
        dark_mult = get("render.surface.dark_mult") if st is STYLE["dark"] else 1.0
        for name, code in codes.items():
            spec_t = tints.get(name)
            m = surf == code
            if name == "lake_clay":
                lake_clay_n = m
            if spec_t is None or not m.any():
                continue
            colour, w = spec_t
            a = _sample(ndimage.gaussian_filter((m & dry_n).astype(np.float32), 0.8), spec, view, order=1)
            land = _mix(land, np.broadcast_to(_rgb(colour) * dark_mult, land.shape), np.clip(a, 0, 1) * w)

    rip_a = _corridor_alpha(list(getattr(world, "river_lines", []) or []), view, u) * dry
    if rip_a.max() > 0:
        # a corridor of floodplain wood only where trees grow: the cell has canopy, or ecology already
        # calls it riparian; above the treeline and on polar desert the river runs through bare ground
        able = np.zeros(biome.shape, bool)
        for i, nm in names.items():
            if "riparian" in _norm(nm):
                able |= biome == i
        if tc is not None and np.shape(tc) == biome.shape:
            able |= np.nan_to_num(np.asarray(tc, np.float32)) > 0.0
        rip_a = rip_a * np.clip(_sample(ndimage.gaussian_filter(able.astype(np.float32), 1.0), spec, view, order=1)
                                * 1.25, 0, 1)
    if rip_a.max() > 0:
        land = _mix(land, np.broadcast_to(_rgb(st["riparian_tint"]), land.shape),
                    rip_a * get("render.riparian.strength"))

    wet_a = zeros
    df = _get(world, "dist_fresh_m")
    if df is not None and np.shape(df) == biome.shape:
        gy, gx = np.gradient(np.asarray(height, np.float32), np.float32(spec.cell_m))
        flat = np.hypot(gx, gy) <= get("render.wet.slope_max")
        near = np.nan_to_num(np.asarray(df, np.float32), posinf=1e9) <= get("render.wet.dist_fresh_max_m")
        wet_n = flat & dry_n & (near | (lake_clay_n if get("render.wet.lake_clay_counts") else False))
        if wet_n.any():
            wet_a = _sample(ndimage.gaussian_filter(wet_n.astype(np.float32), 1.0), spec, view, order=1)
            wet_a = np.clip(wet_a * 1.25, 0, 1) * dry
            land = _mix(land, np.broadcast_to(_rgb(st["wet_tint"]), land.shape), wet_a * get("render.wet.strength"))
            period = max(get("render.wet.hatch_period_px") * u, 2.0)
            yy, xx = np.ogrid[0:size, 0:size]
            row = np.floor(yy / period)
            in_row = (yy - row * period) < max(period / 3.0, 1.0)
            dash = ((xx + row * period) % (2.0 * period)) < period
            hatch = (in_row & dash).astype(np.float32) * _smoothstep(0.35, 0.65, wet_a)
            land = _mix(land, np.broadcast_to(_rgb(st["wet_hatch"]), land.shape),
                        hatch * get("render.wet.hatch_strength"))
    return land, wet_a, rip_a


# ----------------------------------------------------------------------------- main map
def _compose(world, view, theme):
    """Paint the map body (no furniture) for one view. Returns float RGB 0..1 and legend info."""
    st = STYLE[theme]
    spec = world.spec
    size = view.size
    m_per_px = view.m_per_px
    u = size / SCREEN_PX

    height = np.nan_to_num(np.asarray(world.height, np.float32))
    ice_t = np.nan_to_num(np.asarray(world.ice_thickness, np.float32))
    lake_d = np.nan_to_num(np.asarray(world.lake_depth, np.float32))
    biome = np.asarray(world.biome).astype(np.int32)
    sea_n = _sea_mask(world, height, lake_d)
    lake_n = (lake_d > 0) & ~sea_n & (ice_t <= 0)
    # a lake no bigger than the river's own channel is a widening of the river (hydro flags it); the
    # river line already covers it, so it gets no separate fill or shoreline, which otherwise shows as
    # a string of beads along the stream
    lake_id = _get(world, "lake_id")
    lakes = _get(world, "lakes")
    if lake_id is not None and lakes:
        widening = np.array([bool(getattr(L, "channel_widening", False)) for L in lakes] + [False], bool)
        lid = np.asarray(lake_id)
        lake_n &= ~widening[np.where(lid >= 0, lid, len(lakes))]
    ice_n = ice_t > 0

    h = _sample(height, spec, view, order=3)
    shade, ao, ve = _relief(h, m_per_px)
    flat = math.sin(math.radians(SUN_ALT))

    # --- land colour: biome tint cross-blended with the height tint
    lut, names = _biome_lut(world, biome, theme)
    bcol_native = _land_colour_native(biome, lut, names, theme)
    bcol = np.stack([_sample(ndimage.gaussian_filter(bcol_native[..., k], 0.8), spec, view, order=1)
                     for k in range(3)], -1)
    hyp = _ramp(h, HYPSO[theme])
    w_h = RELIEF["hyp_low"] + RELIEF["hyp_rise"] * _smoothstep(RELIEF["hyp_from_m"], RELIEF["hyp_to_m"], h)
    land = _mix(bcol, hyp, w_h)
    del bcol, hyp
    land, wet_a, rip_a = _ground_texture(world, land, biome, names, height, spec, view, st, u)
    # relative lightness: higher ground a touch lighter, scaled down on maps with little relief
    dry = ~(sea_n | lake_n)
    if dry.any():
        lo, hi = (float(v) for v in np.quantile(height[dry], [0.02, 0.98]))
        span = max(hi - lo, 1.0)
        amp = RELIEF["rel_light"] * min(1.0, span / RELIEF["rel_full_range_m"])
        land *= (1.0 + amp * (2.0 * np.clip((h - lo) / span, 0, 1) - 1.0))[..., None]
    # atmospheric lift: high ground fades a little toward a pale sky tone
    land = _mix(land, np.broadcast_to(_rgb(st["sky"]), land.shape),
                RELIEF["lift"] * _smoothstep(RELIEF["lift_from_m"], RELIEF["lift_to_m"], h))

    # --- light the land: cool tinted shadow, warm lift on lit slopes, ambient occlusion
    strength = st["relief_strength"] * (RELIEF["contrast_low"] + (RELIEF["contrast_high"] - RELIEF["contrast_low"])
                                        * _smoothstep(500.0, 3000.0, h))
    d = (shade - flat) / flat * strength
    dark = np.clip(-d, 0, 1)[..., None]
    lit = np.clip(d, 0, 1)[..., None]
    land = land * (1 - 0.62 * dark) + _rgb(st["shadow_tint"]) * (0.62 * 0.35) * dark
    land = land + (_rgb(st["highlight_tint"]) - land) * (0.42 * lit)
    land *= (1 - st["ao_strength"] * (1 - ao))[..., None]
    land *= st["base_light"]
    img = land
    del dark, lit, d

    # --- ice sheet
    ice_a = _mask_alpha(ice_n, spec, view) if ice_n.any() else np.zeros((size, size), np.float32)
    if ice_a.max() > 0:
        ice_px = _sample(ice_t, spec, view, order=1)
        thick = _smoothstep(0, max(float(np.quantile(ice_t[ice_n], 0.9)), 1.0), ice_px)
        ice_col = _mix(np.broadcast_to(_rgb(st["ice_lo"]), img.shape),
                       np.broadcast_to(_rgb(st["ice_hi"]), img.shape), 0.45 + 0.55 * thick)
        ishade, _, _ = _relief(ndimage.gaussian_filter(h + ice_px, max(250.0 / m_per_px, 1.0)), m_per_px,
                               with_ao=False, with_local=False)
        di = (ishade - flat) / flat
        ice_col = ice_col * (1 - 0.45 * np.clip(-di, 0, 1))[..., None]
        ice_col = ice_col + (1 - ice_col) * (0.35 * np.clip(di, 0, 1))[..., None]
        crev = _crevasses(h + ice_px, ice_a, size, int(spec.seed) * 7919 + 11)
        ice_col = _mix(ice_col, np.broadcast_to(_rgb(st["crevasse"]), img.shape), 0.9 * crev)
        img = _mix(img, ice_col, ice_a)
        del ice_col, ishade, di, crev

    # --- sea: depth tint on a log scale (shelf detail without a flat deep), faint sea-floor relief,
    #     a light glow hugging the coast
    if sea_n.any():
        region = _sample(sea_n.astype(np.float32), spec, view, order=1) > 0.01
        sea_a = _edge_alpha(-h, 0.0) * region
    else:
        sea_a = np.zeros((size, size), np.float32)
    if sea_a.max() > 0:
        depth = np.clip(-h, 0, None)
        # tint from a sea-floor depth smoothed inside the sea (SEA_SMOOTH_M), so small-scale floor
        # roughness does not mottle the water; the coast keeps its true shallow depth
        sm = _sample(_inside_smooth(np.clip(-height, 0, None), sea_n, SEA_SMOOTH_M / spec.cell_m),
                     spec, view, order=1)
        nd = -height[sea_n]
        dmax = max(float(np.quantile(nd, 0.98)), 100.0)
        t = np.log1p(np.minimum(sm, depth + 30.0) / 15.0) / math.log1p(dmax / 15.0)
        sea = _ramp(np.clip(t, 0, 1), st["sea_ramp"])
        bshade, _, _ = _relief(ndimage.gaussian_filter(-depth, max(600.0 / m_per_px, 1.0)), m_per_px,
                               with_ao=False, with_local=False)
        sea *= (1 + 0.05 * np.clip((bshade - flat) / flat, -1, 1))[..., None]
        dist = ndimage.distance_transform_edt(sea_a > 0.5)
        glow = np.exp(-dist / (14.0 * u)) * st["coast_glow_strength"]
        sea = _mix(sea, np.broadcast_to(_rgb(st["coast_glow"]), sea.shape), glow)
        img = _mix(img, sea, sea_a)
        del sea, bshade, dist, glow, depth, sm

    # --- river reaches that cross a lake go UNDER the lake fill: a lake narrower than the line reads as
    # a widening of the river, a big lake hides the line (hydro RiverLine.in_lake)
    lcas, lcol, lcov, _q = _draw_rivers(list(getattr(world, "river_lines", []) or []), view, st, part="lake")
    if lcov.max() > 0:
        img = _mix(img, np.broadcast_to(_rgb(st["casing"]), img.shape), lcas * st["casing_alpha"] * (1 - ice_a))
        img = _mix(img, lcol, lcov * (1 - ice_a))
    del lcas, lcol, lcov

    # --- lakes: depth tint (smoothed inside each lake so the bed reads as a basin), soft inner glow
    lake_a = _mask_alpha(lake_n, spec, view) if lake_n.any() else np.zeros((size, size), np.float32)
    lake_a = lake_a * (1 - sea_a)
    if lake_a.max() > 0:
        ld = _sample(_inside_smooth(lake_d, lake_n, LAKE_SMOOTH_M / spec.cell_m), spec, view, order=1)
        lmax = max(float(np.quantile(lake_d[lake_n], 0.95)), 3.0)
        lake = _ramp(np.sqrt(np.clip(ld / lmax, 0, 1)), st["lake_ramp"])
        distl = ndimage.distance_transform_edt(lake_a > 0.5)
        lake = _mix(lake, np.broadcast_to(_rgb(st["lake_glow"]), lake.shape),
                    np.exp(-distl / max(3.0 * u, 1.2)) * 0.30)
        img = _mix(img, lake, lake_a)
        del lake, distl, ld

    # --- shorelines: thin crisp lines on the water and ice edges
    for a, colr, wt in ((sea_a, st["coast_line"], 0.70), (lake_a, st["lake_line"], 0.85),
                        (ice_a, st["ice_line"], 0.60)):
        if a.max() > 0:
            img = _mix(img, np.broadcast_to(_rgb(colr), img.shape), wt * _shoreline(a))

    # --- rivers on top, clipped at the sea, lakes and the ice edge
    cas, rcol, rcov, qmax = _draw_rivers(list(getattr(world, "river_lines", []) or []), view, st, part="land")
    if rcov.max() > 0:
        # clip against slightly eroded water, so a river runs on through lake cells narrower than
        # its own line (channel widenings) instead of breaking into beads, and meets each shore
        k = 2 * max(1, int(round(RIVER["shore_overlap_px"] * u))) + 1
        keep = (1 - ndimage.minimum_filter(sea_a, k)) * (1 - ice_a) * (1 - ndimage.minimum_filter(lake_a, k))
        img = _mix(img, np.broadcast_to(_rgb(st["casing"]), img.shape), cas * st["casing_alpha"] * keep)
        img = _mix(img, rcol, rcov * keep)
    del cas, rcol, rcov

    # --- vignette for depth
    yy, xx = np.ogrid[0:size, 0:size]
    rr = np.sqrt(((xx + 0.5) / size - 0.5) ** 2 + ((yy + 0.5) / size - 0.5) ** 2) * 1.2
    img = img * (1 - st["vignette"] * _smoothstep(0.25, 0.75, rr))[..., None].astype(np.float32)

    # --- legend entries: everything with an area, ordered by share of the picture
    disp = _display_names(world, names)
    bpx = _sample(biome.astype(np.float32), spec, view, order=0).astype(np.int32)
    land_px = (sea_a < 0.5) & (lake_a < 0.5) & (ice_a < 0.5)
    areas = {}
    ids, counts = np.unique(bpx[land_px], return_counts=True)
    for i, c in zip(ids, counts):
        nm = names.get(int(i), f"biome {int(i)}")
        if _is_water_or_ice(nm):
            continue
        key = disp.get(int(i), _title_case(nm))
        if key not in areas:
            areas[key] = [0, ("fill", tuple(int(255 * v) for v in lut[int(i)]))]
        areas[key][0] += int(c)
    for label, a, swatch in (("Sea", sea_a, _ramp(np.array([0.45]), st["sea_ramp"])[0]),
                             ("Lake", lake_a, _ramp(np.array([0.45]), st["lake_ramp"])[0]),
                             ("Ice sheet", ice_a, _rgb(st["ice_hi"]))):
        n = int((a >= 0.5).sum())
        if n:
            areas[label] = [n, ("fill", tuple(int(255 * v) for v in swatch))]
    for label, a, swatch in (("Wet ground", wet_a, 0.6 * _rgb(st["wet_tint"]) + 0.4 * _rgb(st["wet_hatch"])),
                             ("Riparian corridor", rip_a, _rgb(st["riparian_tint"]))):
        n = int((a * land_px >= 0.5).sum())
        if n and label not in areas:
            areas[label] = [n, ("fill", tuple(int(255 * v) for v in swatch))]
    total = float(size * size)
    entries = [(kind, colr, label) for label, (n, (kind, colr)) in
               sorted(areas.items(), key=lambda kv: -kv[1][0]) if n / total >= 0.004][:LEGEND_MAX_AREAS]
    has_seasonal = any(not r.get("perennial", True) for r in (getattr(world, "river_lines", []) or []))
    info = dict(entries=entries, has_river=qmax > 0, has_seasonal=has_seasonal, ve=ve[0], ve_local=ve[1],
                m_per_px=m_per_px)
    return np.clip(img, 0, 1), info


LEGEND_MAX_AREAS = 8
SEA_SMOOTH_M = 900.0     # smoothing radius for the sea depth tint, metres
LAKE_SMOOTH_M = 400.0    # same for lake beds: shows the basin shape, not bed roughness


# ----------------------------------------------------------------------------- furniture
def _nice_length_km(max_km):
    for v in (1000, 500, 200, 100, 50, 20, 10, 5, 2, 1, 0.5, 0.2, 0.1, 0.05, 0.02, 0.01):
        if v <= max_km:
            return v
    return 0.01


def _panel(overlay, box, st, radius):
    d = ImageDraw.Draw(overlay)
    c = tuple(int(255 * v) for v in _rgb(st["panel"])) + (st["panel_alpha"],)
    d.rounded_rectangle(box, radius=radius, fill=c)


def _hexa(hexstr, a=255):
    return tuple(int(255 * v) for v in _rgb(hexstr)) + (a,)


def _latitude_text(lat):
    if lat is None:
        return None
    lat = float(lat)
    return f"{abs(lat):.1f}° {'N' if lat >= 0 else 'S'}"


def _era_text(ka):
    years = int(round(float(ka) * 1000))
    return f"{years:,} years ago" if years > 0 else "present day"


def _fmt_km(v):
    return f"{v:g}"


def _furniture(base, world, info, theme, view):
    """Title block, legend, scale bar, north arrow and edge ticks drawn over the map."""
    st = STYLE[theme]
    size = base.size[0]
    u = size / SCREEN_PX                   # layout unit: everything scales with picture size
    pad = int(36 * u)
    overlay = Image.new("RGBA", base.size, (0, 0, 0, 0))
    ink, soft = _hexa(st["ink"]), _hexa(st["ink_soft"])
    spec = world.spec
    full = _full_view(spec, size)
    is_full = abs(view.width_m - full.width_m) < 1.0 and abs(view.x0 - full.x0) < 1.0 and abs(view.z0 - full.z0) < 1.0
    map_km = view.width_m / M_PER_KM

    # --- title block (top-left)
    f_title = _font(54 * u, "SemiBold", display=True)
    f_sub = _font(24 * u, "Regular")
    f_tiny = _font(17 * u, "Medium")
    lat = _latitude_text(_get(world, "lat_deg"))
    if is_full:
        extent = f"{map_km:.0f} × {map_km:.0f} km"
        kicker = "LAND V2  ·  GENERATED REGION"
    else:
        cx = (view.x0 + view.width_m / 2) / M_PER_KM
        cz = (view.z0 + view.width_m / 2) / M_PER_KM
        extent = f"{map_km:g} km detail at {abs(cx):.0f} km {'E' if cx >= 0 else 'W'}, " \
                 f"{abs(cz):.0f} km {'S' if cz >= 0 else 'N'} of centre"
        kicker = "LAND V2  ·  DETAIL VIEW"
    sub = "   ·   ".join(p for p in (lat, _era_text(getattr(spec, "start_ka", 12.0)), extent) if p)
    title = f"Seed {spec.seed}"
    d = ImageDraw.Draw(overlay)
    tw = max(d.textlength(title, font=f_title), d.textlength(sub, font=f_sub), d.textlength(kicker, font=f_tiny))
    box = (pad, pad, pad + int(tw + 56 * u), pad + int(150 * u))
    panels = [box]

    # --- legend (bottom-left)
    entries = list(info["entries"])
    if info["has_river"]:
        entries.append(("river", tuple(int(255 * v) for v in _rgb(st["river"])), "River and stream"))
    if info.get("has_seasonal"):
        entries.append(("seasonal", tuple(int(255 * v) for v in _rgb(st["stream"])), "Stream dry part of the year"))
    f_leg = _font(19 * u, "Regular")
    f_head = _font(16 * u, "SemiBold")
    row = int(30 * u)
    sw = int(30 * u)
    lw = max([d.textlength(e[2], font=f_leg) for e in entries] + [d.textlength("LEGEND", font=f_head)])
    lh = int(48 * u) + row * len(entries)
    lbox = (pad, size - pad - lh - int(16 * u), pad + int(sw + lw + 64 * u), size - pad)
    panels.append(lbox)

    # --- scale bar + north arrow (bottom-right)
    km_per_px = map_km / size
    bar_km = _nice_length_km(map_km * 0.26)
    bar_px = bar_km / km_per_px
    sbox_w = int(bar_px + 150 * u)
    sbox = (size - pad - sbox_w, size - pad - int(118 * u), size - pad, size - pad)
    panels.append(sbox)

    # frosted panels: blur the map under each panel, then lay the tinted panel on top
    blurred = base.filter(ImageFilter.GaussianBlur(radius=max(6 * u, 2)))
    mask = Image.new("L", base.size, 0)
    md = ImageDraw.Draw(mask)
    for b in panels:
        md.rounded_rectangle(b, radius=int(14 * u), fill=255)
    base = Image.composite(blurred, base, mask)
    for b in panels:
        _panel(overlay, b, st, int(14 * u))
    d = ImageDraw.Draw(overlay)

    # title text
    x0, y0 = box[0] + int(28 * u), box[1] + int(22 * u)
    d.text((x0, y0), kicker, font=f_tiny, fill=soft)
    d.text((x0, y0 + int(26 * u)), title, font=f_title, fill=ink)
    d.text((x0, y0 + int(92 * u)), sub, font=f_sub, fill=soft)

    # legend text
    x0, y0 = lbox[0] + int(24 * u), lbox[1] + int(20 * u)
    d.text((x0, y0), "LEGEND", font=f_head, fill=soft)
    y = y0 + int(32 * u)
    for kind, col, label in entries:
        cy = y + row // 2
        if kind == "fill":
            d.rounded_rectangle((x0, cy - int(9 * u), x0 + sw, cy + int(9 * u)), radius=int(4 * u),
                                fill=col + (255,), outline=_hexa(st["rule"]), width=max(1, int(u)))
        elif kind == "seasonal":   # broken line swatch
            for k in range(3):
                xa = x0 + sw * (k / 3.0)
                d.line((xa, cy, xa + sw * 0.22, cy), fill=col + (255,), width=max(1, int(2.0 * u)))
        else:   # tapered river swatch: thin stream widening to a main river
            c_small = tuple(int(255 * v) for v in _rgb(st["stream"]))
            w0, w1 = 1.0 * u, 5.0 * u
            pts_top = [(x0 + sw * t, cy - (w0 + (w1 - w0) * t) / 2) for t in np.linspace(0, 1, 12)]
            pts_bot = [(x0 + sw * t, cy + (w0 + (w1 - w0) * t) / 2) for t in np.linspace(1, 0, 12)]
            d.polygon(pts_top + pts_bot, fill=col + (255,))
            d.line((x0, cy, x0 + sw * 0.35, cy), fill=c_small + (255,), width=max(1, int(1.2 * u)))
        d.text((x0 + sw + int(14 * u), cy), label, font=f_leg, fill=ink, anchor="lm")
        y += row

    # scale bar: alternating segments
    bx0 = sbox[0] + int(24 * u)
    by = sbox[1] + int(66 * u)
    segs = 4
    seg = bar_px / segs
    bh = int(10 * u)
    for k in range(segs):
        fill = ink if k % 2 == 0 else _hexa(st["panel"])
        d.rectangle((bx0 + k * seg, by, bx0 + (k + 1) * seg, by + bh), fill=fill, outline=ink,
                    width=max(1, int(1.5 * u)))
    f_sc = _font(17 * u, "Medium")
    for k, v in ((0, 0), (segs // 2, bar_km / 2), (segs, bar_km)):
        d.text((bx0 + k * seg, by - int(8 * u)), _fmt_km(v), font=f_sc, fill=ink, anchor="mb")
    d.text((bx0 + bar_px + int(10 * u), by + bh // 2), "km", font=f_sc, fill=soft, anchor="lm")
    d.text((bx0, by + bh + int(14 * u)),
           (f"1 px ≈ {info['m_per_px']:.0f} m" if info['m_per_px'] >= 10 else f"1 px ≈ {info['m_per_px']:.1f} m")
           + f"   ·   relief ×{info['ve']:.1f}, local ×{info.get('ve_local', 1.0):.0f}",
           font=_font(14 * u, "Regular"), fill=soft, anchor="lt")

    # north arrow (right of the scale bar)
    ax = sbox[2] - int(42 * u)
    ay = sbox[1] + int(30 * u)
    L = int(46 * u)
    W = int(13 * u)
    d.polygon([(ax, ay), (ax - W, ay + L), (ax, ay + L - int(12 * u))], fill=ink)
    d.polygon([(ax, ay), (ax + W, ay + L), (ax, ay + L - int(12 * u))], fill=_hexa(st["panel"]),
              outline=ink, width=max(1, int(1.5 * u)))
    d.text((ax, ay - int(4 * u)), "N", font=_font(20 * u, "Bold"), fill=ink, anchor="mb")

    # edge ticks on a world grid (km from the map's west / north edge), longer every fifth
    tick_km = _nice_length_km(map_km / 8)
    fr = _hexa(st["frame"], 200)
    half_km = spec.half_m / M_PER_KM
    w = max(1, int(1.5 * u))
    ox = view.x0 / M_PER_KM + half_km
    oz = view.z0 / M_PER_KM + half_km
    for off, horiz in ((ox, True), (oz, False)):
        k = int(math.floor(off / tick_km)) + 1
        while True:
            p = (k * tick_km - off) / km_per_px
            if p >= size - 1:
                break
            if p > 1:
                tl = int((14 if k % 5 == 0 else 8) * u)
                if horiz:
                    d.line((p, 0, p, tl), fill=fr, width=w)
                    d.line((p, size - 1, p, size - 1 - tl), fill=fr, width=w)
                else:
                    d.line((0, p, tl, p), fill=fr, width=w)
                    d.line((size - 1, p, size - 1 - tl, p), fill=fr, width=w)
            k += 1
    d.rectangle((0, 0, size - 1, size - 1), outline=fr, width=max(2, int(3 * u)))

    return Image.alpha_composite(base.convert("RGBA"), overlay).convert("RGB")


def _to_8bit(img, seed, gamma):
    """Float RGB -> 8-bit with a light triangular dither, which removes banding in smooth gradients
    (sea depth, lake depth, vignette). The dither noise is fixed by the seed: same seed, same picture."""
    gen = np.random.default_rng(int(seed) * 104729 + 5)
    n = (gen.random(img.shape[:2], dtype=np.float32) + gen.random(img.shape[:2], dtype=np.float32) - 1.0)
    out = np.clip(img, 0, 1) ** gamma * 255.0 + n[..., None]
    return np.clip(out + 0.5, 0, 255).astype(np.uint8)


def _size(size_px):
    if isinstance(size_px, str):
        key = size_px.lower()
        if key == "print":
            return PRINT_PX
        if key == "screen":
            return SCREEN_PX
        raise ValueError("size_px must be a number, 'screen' or 'print'")
    return int(size_px)


def _paint(world, path, view, theme, furniture=True):
    if theme not in STYLE:
        raise ValueError(f"theme must be one of {sorted(STYLE)}")
    img, info = _compose(world, view, theme)
    arr = _to_8bit(img, world.spec.seed, STYLE[theme]["gamma"])
    del img
    out = Image.fromarray(arr, "RGB")
    if furniture:
        out = _furniture(out, world, info, theme, view)
    else:
        # a clean base map: the legend it would have drawn goes beside the PNG as JSON, so a viewer can
        # draw the same key itself
        import json
        key = [dict(kind=k, rgb=list(c), label=lab) for k, c, lab in info["entries"]]
        if info.get("has_river"):
            key.append(dict(kind="river", rgb=[int(255 * v) for v in _rgb(STYLE[theme]["river"])], label="River and stream"))
        if info.get("has_seasonal"):
            key.append(dict(kind="seasonal", rgb=[int(255 * v) for v in _rgb(STYLE[theme]["stream"])],
                            label="Stream dry part of the year"))
        with open(os.path.splitext(path)[0] + ".legend.json", "w", encoding="utf-8") as f:
            json.dump(dict(legend=key, m_per_px=info["m_per_px"]), f)
    os.makedirs(os.path.dirname(os.path.abspath(path)), exist_ok=True)
    out.save(path, optimize=False, compress_level=6)
    return path


def render_map(world, path, size_px=SCREEN_PX, theme="light", furniture=True):
    """Paint the finished map of `world` to a PNG at `path`.

    size_px: pixels per side, or "screen" (2048) or "print" (4096). theme: "light" or "dark".
    `world` must have: height, biome, water_frac, lake_depth, ice_thickness, river_lines, spec.
    Optional: lat_deg (or climate.lat_deg) for the title, biome_names / biome_labels for the legend,
    ocean (sea mask). furniture=False leaves out the title, legend, scale bar, north arrow and edge ticks
    (a clean base map for a viewer that draws its own). Returns the path.
    """
    return _paint(world, path, _full_view(world.spec, _size(size_px)), theme, furniture)


def render_print(world, path, theme="light"):
    """The whole map at print size (4096 px). Line weights and type scale with the picture."""
    return render_map(world, path, PRINT_PX, theme)


def render_zoom(world, path, centre_xz_m, width_km, size_px=SCREEN_PX, theme="light"):
    """A close-up: a square `width_km` across, centred on (x east, z south) metres from the map
    centre. The window is kept inside the map. Relief, rivers (true width once wider than the minimum
    line) and the scale bar are all computed for the zoomed scale. Returns the path."""
    spec = world.spec
    half = spec.half_m
    w = float(width_km) * M_PER_KM
    if not (w > 0):
        raise ValueError("width_km must be positive")
    w = min(w, 2 * half)
    cx = float(np.clip(centre_xz_m[0], -half + w / 2, half - w / 2))
    cz = float(np.clip(centre_xz_m[1], -half + w / 2, half - w / 2))
    view = View(cx - w / 2, cz - w / 2, w, _size(size_px))
    return _paint(world, path, view, theme)


# ----------------------------------------------------------------------------- diagnostic layers
_LAYER_SPECS = [
    # field name, title, units, colormap
    ("height", "Height", "m above sea level", "terrain"),
    ("temp_mean_c", "Mean annual temperature", "°C", "RdYlBu_r"),
    ("precip_mm", "Annual precipitation", "mm / year", "YlGnBu"),
    ("lake_depth", "Lake depth", "m", "Blues"),
    ("ice_thickness", "Ice thickness", "m", "PuBu"),
    ("growing_degree_days", "Growing degree days", "°C days", "YlOrBr"),
    ("npp_g_m2_yr", "Net primary productivity", "g / m² / year", "Greens"),
    ("soil_depth_m", "Soil depth", "m", "copper"),
]
_CATEGORY_SPECS = [
    ("biome", "Biome", "biome_names"),
    ("bedrock", "Bedrock", "bedrock_names"),
    ("surface", "Surface deposit", "surface_names"),
    ("tectonic", "Tectonic setting", "tectonic_names"),
    ("glacial", "Glacial landform", "glacial_names"),
]


def render_layers(world, outdir):
    """Write one diagnostic PNG per field the world has, each with a colour bar or key and units.

    Returns the list of written file paths. Missing fields are skipped quietly.
    """
    import matplotlib
    matplotlib.use("Agg")
    import matplotlib.pyplot as plt
    from matplotlib.colors import ListedColormap, BoundaryNorm
    from matplotlib.patches import Patch

    os.makedirs(outdir, exist_ok=True)
    spec = world.spec
    half_km = spec.half_m / M_PER_KM
    extent = (-half_km, half_km, half_km, -half_km)   # x east, z south (row 0 = north = top)
    written = []
    h = _get(world, "height")
    hs = None
    if h is not None:
        hz = np.asarray(h, np.float32)
        hs, _, _ = _relief(hz, spec.cell_m)

    def _finish(fig, ax, name, title):
        ax.set_title(title, fontsize=12, loc="left")
        ax.set_xlabel("km east of centre")
        ax.set_ylabel("km south of centre (north is up)")
        p = os.path.join(outdir, f"{name}.png")
        fig.savefig(p, dpi=110, bbox_inches="tight")
        plt.close(fig)
        written.append(p)

    for name, title, units, cmap in _LAYER_SPECS:
        a = _get(world, name)
        if a is None or np.ndim(a) != 2:
            continue
        a = np.asarray(a, np.float32)
        fig, ax = plt.subplots(figsize=(8, 7))
        finite = a[np.isfinite(a)]
        vmin, vmax = (np.quantile(finite, 0.005), np.quantile(finite, 0.995)) if finite.size else (0, 1)
        if vmax <= vmin:
            vmax = vmin + 1
        if name == "height" and vmin < 0 < vmax:
            from matplotlib.colors import TwoSlopeNorm   # sea level sits exactly at the coast colour
            im = ax.imshow(a, cmap=cmap, norm=TwoSlopeNorm(0.0, vmin, vmax), extent=extent,
                           interpolation="nearest")
        else:
            im = ax.imshow(a, cmap=cmap, vmin=vmin, vmax=vmax, extent=extent, interpolation="nearest")
        if hs is not None:
            ax.imshow(hs, cmap="gray", alpha=0.25, extent=extent, interpolation="bilinear")
        cb = fig.colorbar(im, ax=ax, shrink=0.85)
        cb.set_label(units)
        _finish(fig, ax, name, f"{title} ({units})  ·  min {finite.min():.4g}, max {finite.max():.4g}"
                if finite.size else title)

    for name, title, names_attr in _CATEGORY_SPECS:
        a = _get(world, name)
        if a is None or np.ndim(a) != 2:
            continue
        a = np.asarray(a).astype(np.int32)
        names = _get(world, names_attr)
        if names is None and name == "biome":
            names = _biome_names(world)
        if isinstance(names, (list, tuple)):
            names = dict(enumerate(names))
        names = names or {}
        ids = np.unique(a)
        if name == "biome":
            cols = [tuple(_rgb(_biome_colour(names.get(int(i), ""), "light"))) for i in ids]
        else:
            cm = plt.get_cmap("tab20", max(len(ids), 1))
            cols = [cm(k)[:3] for k in range(len(ids))]
        idx = np.searchsorted(ids, a)
        fig, ax = plt.subplots(figsize=(8, 7))
        ax.imshow(idx, cmap=ListedColormap(cols), norm=BoundaryNorm(np.arange(len(ids) + 1) - 0.5, len(ids)),
                  extent=extent, interpolation="nearest")
        if hs is not None:
            ax.imshow(hs, cmap="gray", alpha=0.25, extent=extent, interpolation="bilinear")
        counts = np.bincount(idx.ravel(), minlength=len(ids)) / idx.size
        handles = [Patch(color=cols[k], label=f"{int(i)} {names.get(int(i), '')}  ({100 * counts[k]:.1f}%)")
                   for k, i in enumerate(ids)]
        ax.legend(handles=handles, loc="upper left", bbox_to_anchor=(1.01, 1), fontsize=8,
                  title="class (share of map)", frameon=False)
        _finish(fig, ax, name, f"{title} (class id)")

    deps = _get(world, "deposits")
    if deps is not None:
        fig, ax = plt.subplots(figsize=(8, 7))
        if hs is not None:
            ax.imshow(hs, cmap="gray", extent=extent, interpolation="bilinear")
        kinds = sorted({str(dd.get("kind", "?")) for dd in deps})
        cm = plt.get_cmap("tab10" if len(kinds) <= 10 else "tab20", max(len(kinds), 1))
        for k, kind in enumerate(kinds):
            pts = [dd for dd in deps if str(dd.get("kind", "?")) == kind]
            xs = [dd["x"] / M_PER_KM for dd in pts]
            zs = [dd["z"] / M_PER_KM for dd in pts]
            ax.scatter(xs, zs, s=22, color=cm(k), edgecolor="black", linewidth=0.4,
                       label=f"{kind} ({len(pts)})")
        ax.set_xlim(-half_km, half_km)
        ax.set_ylim(half_km, -half_km)
        ax.legend(loc="upper left", bbox_to_anchor=(1.01, 1), fontsize=8, title="deposit kind (count)",
                  frameon=False)
        _finish(fig, ax, "deposits", f"Deposits ({len(deps)} sites, positions in km)")
    return written


def main(argv=None):
    """Command line: python3 -m land.render SEED [OUTDIR] [--print] [--dark]
    [--zoom X_KM Z_KM WIDTH_KM]. Builds the world for SEED and writes the picture(s)."""
    import argparse
    from land.config import WorldSpec
    from land.world import build_world
    ap = argparse.ArgumentParser(description=main.__doc__)
    ap.add_argument("seed", type=int)
    ap.add_argument("outdir", nargs="?", default="out")
    ap.add_argument("--print", dest="print_size", action="store_true", help="4096 px print size")
    ap.add_argument("--dark", action="store_true")
    ap.add_argument("--zoom", nargs=3, type=float, metavar=("X_KM", "Z_KM", "WIDTH_KM"),
                    help="close-up centred X km east, Z km south of centre, WIDTH km across")
    a = ap.parse_args(argv)
    w = build_world(WorldSpec(seed=a.seed))
    theme = "dark" if a.dark else "light"
    size = PRINT_PX if a.print_size else SCREEN_PX
    tag = f"{a.seed}{'_print' if a.print_size else ''}{'_dark' if a.dark else ''}"
    if a.zoom:
        x, z, wk = a.zoom
        p = render_zoom(w, f"{a.outdir}/zoom_{tag}_{x:g}_{z:g}_{wk:g}km.png", (x * M_PER_KM, z * M_PER_KM), wk,
                        size, theme)
    else:
        p = render_map(w, f"{a.outdir}/world_{tag}.png", size, theme)
    print(p)


if __name__ == "__main__":
    main()
