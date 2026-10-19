"""Sim-only world: a big, believable landscape for the living-world simulation.

Separate from the playable game map. About 33 km square (1,075 km2) so ten
hunter-gatherer bands each get a realistic home range. Same attribute names as
world.py, so the sim runs on either one.

Layout (north is row 0, west is column 0), a cold-winter continental region in
the style of the northern Plains and foothills:
  * west: a mountain range with snow peaks, a dormant volcanic field to its south
  * foothills: forested hills, wetter on the windward side
  * centre: dry prairie in the rain shadow, dotted with ponds and sloughs
  * a trunk river fed by mountain water runs west to east into a big lake
  * north-east: cold, flat, wet ground: bog, marsh, boreal forest

Everything comes from simple physical rules, not painted by hand:
  height  = plains ramp + mountain range + volcano + hummocky glacial ground
  water   = depressions fill to lakes; rivers follow steepest descent; flow
            is weighted by runoff (rain minus evaporation), so dry land stays dry
  rain    = air moving east loses moisture as it climbs (rain shadow)
  climate = temperature falls with height; north is colder
  zones   = the seven research zones, from height, slope, wetness and distance
"""
import heapq

import numpy as np
from scipy import ndimage

CELL = 64                         # metres per cell
N = 512                           # cells a side -> 32.77 km
YEAR = 365
SEASON_SCALE = 1.0
HALF = N * CELL / 2.0
KM2 = (N * CELL / 1000.0) ** 2

# Zone codes (the seven zones from the ecosystem research doc)
PRAIRIE, RIVERLAKE, WETLAND, FOREST, HIGHLAND, VOLCANIC, SNOW = range(7)
ZONE_NAMES = ["Prairie", "River/Lake", "Wetland", "Forest hills", "Highlands", "Volcanic", "Snow peaks"]
ZONE_RGB = np.array([[196, 190, 120], [90, 150, 200], [96, 128, 96], [52, 104, 64],
                     [140, 128, 118], [150, 70, 50], [240, 244, 250]], dtype=np.float32)

# One global productivity scale on all wild food, calibrated against researched forager
# densities (see CALIBRATION in the handoff). It is a single dial, not per-region fudge.
ECO = 0.17


def cell_of(x, z):
    c = int(np.clip((x + HALF) // CELL, 0, N - 1))
    r = int(np.clip((z + HALF) // CELL, 0, N - 1))
    return r, c


def pos_of(r, c):
    return (c + 0.5) * CELL - HALF, (r + 0.5) * CELL - HALF


def _fbm(rng, octaves=6, base=64.0, gain=0.5):
    """Smooth fractal noise in [-1, 1]: blurred white noise, one blur size per octave."""
    out = np.zeros((N, N), np.float32)
    amp, tot = 1.0, 0.0
    sigma = base
    for _ in range(octaves):
        a = ndimage.gaussian_filter(rng.standard_normal((N, N)).astype(np.float32), sigma, mode="reflect")
        a /= (a.std() + 1e-9)
        out += amp * a
        tot += amp
        amp *= gain
        sigma = max(1.2, sigma / 2.0)
    out /= tot
    return np.clip(out / 2.2, -1, 1)


def _fill_depressions(h, eps=1e-3):
    """Priority-flood (Barnes): raise every pit up to the level of its lowest exit. Returns the
    filled surface; where it is above the original, water stands (a lake or pond)."""
    filled = np.full(h.shape, np.inf, dtype=np.float64)
    closed = np.zeros(h.shape, bool)
    heap = []
    for r in (0, N - 1):
        for c in range(N):
            heapq.heappush(heap, (h[r, c], r, c))
            filled[r, c] = h[r, c]
            closed[r, c] = True
    for c in (0, N - 1):
        for r in range(1, N - 1):
            heapq.heappush(heap, (h[r, c], r, c))
            filled[r, c] = h[r, c]
            closed[r, c] = True
    nb = ((-1, -1), (-1, 0), (-1, 1), (0, -1), (0, 1), (1, -1), (1, 0), (1, 1))
    hl = h.tolist()
    fl = filled.tolist()
    cl = closed.tolist()
    while heap:
        z, r, c = heapq.heappop(heap)
        for dr, dc in nb:
            rr, cc = r + dr, c + dc
            if 0 <= rr < N and 0 <= cc < N and not cl[rr][cc]:
                cl[rr][cc] = True
                nz = max(hl[rr][cc], z + eps)
                fl[rr][cc] = nz
                heapq.heappush(heap, (nz, rr, cc))
    return np.array(fl)


def _flow(filled):
    """D8 steepest-descent receiver for every cell (index into flat array; self for outlets)."""
    H = np.pad(filled, 1, constant_values=np.inf)
    best = np.zeros((N, N))
    rec = np.arange(N * N).reshape(N, N)
    idx = np.arange(N * N).reshape(N, N)
    for dr in (-1, 0, 1):
        for dc in (-1, 0, 1):
            if dr == 0 and dc == 0:
                continue
            nb = H[1 + dr:1 + dr + N, 1 + dc:1 + dc + N]
            drop = (filled - nb) / (CELL * (1.4142 if dr and dc else 1.0))
            better = drop > best
            best = np.where(better, drop, best)
            rec = np.where(better, idx + dr * N + dc, rec)
    return rec.ravel(), best


def _accumulate(filled, rec, weight):
    """Sum upstream weight down the flow network (order: highest first)."""
    order = np.argsort(-filled.ravel(), kind="stable")
    acc = weight.ravel().astype(np.float64).copy()
    rl = rec.tolist()
    al = acc.tolist()
    for i in order.tolist():
        j = rl[i]
        if j != i:
            al[j] += al[i]
    return np.array(al).reshape(N, N)


class World:
    def __init__(self, seed=1):
        rng = np.random.default_rng(seed * 7919 + 13)
        v, u = np.mgrid[0:N, 0:N].astype(np.float32) / N        # v: 0 north..1 south, u: 0 west..1 east
        km = CELL / 1000.0
        self.X = (u * N * CELL - HALF).astype(np.float32)
        self.Z = (v * N * CELL - HALF).astype(np.float32)

        # ---------------------------------------------------------------- height (metres a.s.l.)
        h = 700.0 - 240.0 * u + 25.0 * (v - 0.5)                     # plains ramp, falling to the east
        # mountain range: a curved axis down the west side
        axis_u = 0.10 + 0.07 * v + 0.025 * np.sin(v * 9.0 + 1.0)
        d_axis = (u - axis_u) * N * km                                # km east(+) / west(-) of the axis
        env_core = np.exp(-(d_axis / 4.2) ** 2)                       # the high range
        env_foot = np.exp(-(np.maximum(d_axis, 0) / 8.5) ** 2) * (d_axis > -3.0)   # foothills spread east
        n1 = _fbm(rng, 6, 40.0)
        ridged = (1.0 - np.abs(_fbm(rng, 5, 28.0) * 2.0)) ** 2        # sharp crests
        h += env_core * (420.0 + 1350.0 * ridged) + env_foot * (180.0 + 220.0 * n1)
        # a dormant volcano and its lava apron, south of the range's west side
        vc = (0.30, 0.78)
        dvx, dvz = (u - vc[0]) * N * km, (v - vc[1]) * N * km
        dv = np.hypot(dvx, dvz)
        cone = 620.0 * np.exp(-(dv / 2.4) ** 2) - 160.0 * np.exp(-(dv / 0.35) ** 2)   # crater
        apron = 70.0 * np.exp(-(dv / 5.0) ** 2) * (1 + 0.6 * _fbm(rng, 4, 8.0))
        h += cone + apron
        # glacial ground: low rolling hummocks and thousands of shallow pits on the plains
        plains = np.clip(1 - env_core * 1.6, 0, 1)
        h += plains * (14.0 * _fbm(rng, 5, 10.0) + 7.0 * _fbm(rng, 3, 3.0) + 20.0 * n1)
        # the big lake basin to the east, and a smaller one in the north-east bog country
        for (cu, cv, rad, dep) in ((0.86, 0.58, 3.6, 70.0), (0.74, 0.16, 2.0, 30.0)):
            dd = np.hypot((u - cu) * N * km, (v - cv) * N * km)
            h -= dep * np.exp(-(dd / rad) ** 2) * (1 + 0.4 * _fbm(rng, 3, 14.0))
        h = h.astype(np.float64)

        # ---------------------------------------------------------------- rain (mm / year), wind from the west
        up = np.maximum(0, np.diff(h, axis=1, prepend=h[:, :1]))              # climbing air
        up_s = ndimage.gaussian_filter(up, 2.0)
        precip = np.zeros((N, N))
        m = np.full(N, 800.0)                                                  # moisture arriving at the west edge
        tail = np.zeros(N)
        k = np.exp(-1.0 / 110.0)                                               # drizzle drifts ~7 km downwind
        for j in range(N):
            rain = np.minimum(m, 0.5 * up_s[:, j])
            tail = tail * k + rain * (1 - k)
            precip[:, j] = 290.0 + 7.0 * rain + 30.0 * tail
            m = np.clip(m - rain + 0.45, 5, 900)                               # slow recharge from land
        precip = ndimage.gaussian_filter(precip, 3.0)
        # moist hollows and the big lake add local rain; open dry uplands stay dry
        lake_air = ndimage.gaussian_filter(((h < 480)).astype(np.float32), 25.0)
        precip += 90.0 * lake_air
        self.precip = precip.astype(np.float32)

        # ---------------------------------------------------------------- temperature
        dvolc = np.hypot((u - vc[0]) * N * km, (v - vc[1]) * N * km)
        geotherm = 6.0 * np.exp(-(dvolc / 0.9) ** 2) + 3.0 * np.exp(-(dvolc / 2.6) ** 2)
        self._geotherm = geotherm
        self.season_amp = 18.0

        # ---------------------------------------------------------------- water, pass 1 then carve valleys
        def runoff_mm(hh):
            t = 3.5 - 5.0 * (hh - 700.0) / 1000.0 + 3.0 * (v - 0.5)
            pet = np.clip(400.0 + 28.0 * (t - 3.0), 160.0, 800.0)
            return np.clip(self.precip - 0.55 * pet, 8.0, None)               # a little always runs off

        filled = _fill_depressions(h)
        rec, slope_dir = _flow(filled)
        q_year = runoff_mm(h) / 1000.0 * (CELL * CELL)                         # m3 per cell per year
        acc = _accumulate(filled, rec, q_year)                                 # m3/yr
        qs = acc / 3.15e7                                                      # m3/s
        # stream-power carving: channels cut down in proportion to flow, valleys form
        cut = 9.0 * np.log1p(qs / 0.02)
        cut = ndimage.gaussian_filter(cut, 1.0)
        h = h - np.minimum(cut, 55.0)
        h = ndimage.gaussian_filter(h, 0.7)
        filled = _fill_depressions(h)
        # mountain basins silt up into flat valley floors (braided river flats) instead of staying huge lakes;
        # only small tarns survive up high
        dep0 = filled - h
        silt = (dep0 > 1.5) & (h > 900) & (dep0 > 14.0)
        silt = ndimage.binary_dilation(silt, iterations=2) & (dep0 > 0.3)
        h = np.where(silt, filled - 0.3, h)
        filled = _fill_depressions(h)
        rec, _ = _flow(filled)
        acc = _accumulate(filled, rec, runoff_mm(h) / 1000.0 * (CELL * CELL))
        qs = acc / 3.15e7
        self.height = h.astype(np.float32)
        depth = filled - h
        self.discharge = qs.astype(np.float32)

        # ---------------------------------------------------------------- slope, roughness
        gy, gx = np.gradient(h, CELL)
        self.slope = np.degrees(np.arctan(np.hypot(gx, gy))).astype(np.float32)
        self.rough = ndimage.generic_filter(h.astype(np.float32), np.std, size=3) if False else \
            np.sqrt(np.maximum(ndimage.uniform_filter(h ** 2, 3) - ndimage.uniform_filter(h, 3) ** 2, 0)).astype(np.float32)

        # ---------------------------------------------------------------- temperature field and growing conditions
        self.temp_mean = (3.5 - 5.0 * (h - 700.0) / 1000.0 + 3.0 * (v - 0.5) + geotherm).astype(np.float32)
        pet = np.clip(400.0 + 28.0 * (self.temp_mean - 3.0), 160.0, 800.0)
        wbal = self.precip - pet                                                # water balance, mm

        # ---------------------------------------------------------------- standing water
        lake_depth = np.where(depth > 0.4, depth, 0.0)
        lake = ndimage.binary_opening(lake_depth > 0, iterations=0) if False else (lake_depth > 0)
        # pits only a metre deep are sloughs (seasonal ponds); keep them as marsh ponds
        lake_frac = np.clip(lake.astype(np.float32), 0, 1)
        width_m = 3.0 * np.sqrt(np.maximum(qs, 0))                              # river width ~ sqrt(discharge)
        creek = (qs > 0.012) & ~lake
        chan_frac = np.where(creek, np.clip(np.maximum(width_m / CELL, 0.10), 0, 1), 0.0).astype(np.float32)
        self.lake_frac = lake_frac
        self.chan_frac = chan_frac
        self.water_frac = np.clip(lake_frac + chan_frac, 0, 1).astype(np.float32)
        self.is_river = creek
        self.is_lake = lake

        # ---------------------------------------------------------------- wet ground, zones
        wet_index = ndimage.gaussian_filter((np.log1p(qs) > np.log1p(0.15)).astype(np.float32), 2.5)
        flat = self.slope < 3.0
        cold_wet = (wbal > 40) & (self.temp_mean < 4.5)
        bogland = flat & (((depth > 0.15) & (wbal > -80)) | (cold_wet & (wet_index > 0.12)))
        bogland = ndimage.binary_closing(bogland, iterations=1)
        near_water = ndimage.distance_transform_edt(~(lake | creek)) * CELL
        floodplain = (near_water < 300) & (self.slope < 4) & (h < 1000)

        z = np.full((N, N), PRAIRIE, np.int8)
        forest_ok = (wbal > -10) | (self.precip > 440)
        # aspen parkland: groves cluster on moist ground beside creeks and ponds even in drier country
        grove = (wbal > -90) & (ndimage.gaussian_filter((creek | lake).astype(np.float32), 5.0) > 0.07) & (_fbm(rng, 4, 14.0) > -0.1)
        z[forest_ok | grove] = FOREST
        z[h > 1900] = HIGHLAND                                                  # above treeline: bare rock and meadow
        z[(self.slope > 28) & (h > 1100)] = HIGHLAND
        lab, nlab = ndimage.label(lake)
        sizes = np.bincount(lab.ravel(), minlength=nlab + 1)
        big_lake = lake & (sizes[lab] >= 60)
        small_pond = lake & ~big_lake
        pond_zone = ndimage.binary_dilation(small_pond, iterations=1)             # sloughs, potholes, marsh margins
        z[(bogland | pond_zone) & (h < 1100)] = WETLAND
        big_river = creek & (qs > 0.08)
        near_big = ndimage.distance_transform_edt(~(big_lake | big_river)) * CELL
        z[(near_big < 200) & (self.slope < 6) & (z != WETLAND)] = RIVERLAKE
        z[big_lake | big_river] = RIVERLAKE
        z[ndimage.binary_dilation(big_lake, iterations=1) & (z != SNOW)] = RIVERLAKE
        z[h > 2250] = SNOW
        volc = (dvolc < 4.2) & (h > 0) & ((dvolc < 2.4) | (_fbm(rng, 4, 9.0) > -0.05))
        z[volc] = VOLCANIC
        self.zone = z

        # fresh vs stagnant water: still ponds in bog country and slough chains are stagnant
        self.stagnant = (lake & (z == WETLAND)) | (lake & (lake_depth < 1.2) & (wbal < 40) & (self.precip < 480))
        self.stagnant |= ndimage.binary_dilation(lake & (z == WETLAND), iterations=1) & lake
        fresh = ((self.water_frac > 0.08) & ~self.stagnant)
        any_water = self.water_frac > 0.08
        self.fresh, self.any_water = fresh, any_water
        self.dist_fresh = (ndimage.distance_transform_edt(~fresh) * CELL).astype(np.float32)
        self.dist_water = (ndimage.distance_transform_edt(~any_water) * CELL).astype(np.float32)

        # ---------------------------------------------------------------- living resources (before the global ECO scale)
        warm = np.clip((self.temp_mean + 8) / 12.0, 0, 1)
        flatf = np.clip(1 - self.slope / 32.0, 0, 1)
        land = 1 - np.clip(self.water_frac * 1.5, 0, 1)
        moist_f = np.clip((self.precip - 220.0) / 380.0, 0.15, 1.0)            # plants need rain
        soil = np.select([z == PRAIRIE, z == FOREST, z == WETLAND, z == RIVERLAKE, z == VOLCANIC],
                         [1.0, 0.7, 0.45, 1.0, 0.25], 0.08)                     # black prairie earth is the richest
        # volcanic ash ground ages into good soil, but young lava apron is poor
        self.fertility = np.clip(warm * flatf * moist_f * land * soil, 0, 1).astype(np.float32)
        plantz = np.select([z == PRAIRIE, z == FOREST, z == WETLAND, z == RIVERLAKE, z == HIGHLAND, z == VOLCANIC],
                           [1.0, 1.15, 1.2, 1.4, 0.35, 0.15], 0.03)             # camas, turnip, berries, roots, rice
        gamez = np.select([z == PRAIRIE, z == FOREST, z == WETLAND, z == RIVERLAKE, z == HIGHLAND, z == VOLCANIC],
                          [1.5, 0.7, 0.65, 0.9, 0.35, 0.1], 0.1)                # bison, pronghorn vs elk, moose
        woodz = np.select([z == PRAIRIE, z == FOREST, z == WETLAND, z == RIVERLAKE, z == HIGHLAND, z == VOLCANIC],
                          [0.06, 1.0, 0.35, 0.3, 0.25, 0.08], 0.02)
        self.wood_cap = (np.clip(warm * moist_f * land * np.clip(1 - self.slope / 45, 0, 1), 0, 1) * 30.0 * woodz).astype(np.float32)
        self.forage_cap = (self.fertility * 6.0 * plantz * ECO).astype(np.float32)
        self.game_cap = (np.clip(self.fertility * 0.9 + 0.1 * land * warm, 0, 1) * 3.0 * gamez * ECO).astype(np.float32)
        fishy = np.where(lake, 8.0, np.where(creek, 5.0 * np.clip(width_m / 6.0, 0.4, 2.0), 0.0))
        self.fish_cap = (fishy * (0.5 + 0.5 * warm) * ECO).astype(np.float32)

        # ---------------------------------------------------------------- stone, clay, wells, resource layers
        self.stone = (self.rough > 4) | (self.slope > 18) | (z == VOLCANIC)
        self.clay = (self.dist_water < 200) & (self.slope < 10) & ~any_water | ((z == WETLAND) & ~lake)
        self.well_ok = (self.dist_water < 1200) & (self.slope < 15) & (z != SNOW)
        # named layers for later recipe chains (the sim does not read these yet)
        vgrain = _fbm(rng, 5, 12.0)
        self.res = dict(
            flint=((z == PRAIRIE) | (z == RIVERLAKE) | (z == HIGHLAND)) & (vgrain > 0.12) & (self.slope < 25),
            obsidian=(z == VOLCANIC) & (vgrain > -0.2),
            sulfur=(z == VOLCANIC) & (dvolc < 1.8),
            hot_springs=(geotherm > 4.0) & (self.slope < 12),
            bog_iron=(z == WETLAND) & (vgrain > 0.0),
            peat=(z == WETLAND),
            lignite=(z == PRAIRIE) & (vgrain < -0.35) & (self.slope > 4),
            salt_flat=(z == PRAIRIE) & lake & (self.precip < 420),
            salt_lick=((z == PRAIRIE) | (z == FOREST)) & (vgrain < -0.55),
            limestone=((z == FOREST) | (z == HIGHLAND)) & (_fbm(rng, 4, 20.0) > 0.25),
            copper=(z == HIGHLAND) & (_fbm(rng, 4, 16.0) > 0.35),
            iron_ore=((z == HIGHLAND) | (z == SNOW)) & (_fbm(rng, 4, 18.0) > 0.40),
            tin=(z == HIGHLAND) & (_fbm(rng, 4, 30.0) > 0.62) & (self.slope > 12),      # rare on purpose
            gold_placer=self.is_river & (h > 800) & (vgrain > 0.45),
            ochre=((z == PRAIRIE) | (z == HIGHLAND) | (z == VOLCANIC)) & (vgrain < -0.45),
        )

        noise = rng.uniform(0.85, 1.15, size=(N, N)).astype(np.float32)
        self.forage = self.forage_cap * 0.6 * noise
        self.game = self.game_cap * 0.8 * noise
        self.fish = self.fish_cap * 0.8
        self.wood = self.wood_cap * 0.9 * noise
        self.farmed = np.zeros((N, N), dtype=np.float32)
        self._inv_game = 1.0 / np.maximum(self.game_cap, 1e-6)
        self._inv_fish = 1.0 / np.maximum(self.fish_cap, 1e-6)

        self.habitable = (land > 0.5) & (self.slope < 20) & (self.temp_mean > -6) & (z != SNOW) & (z != WETLAND) & (z != VOLCANIC)

    # ------------------------------------------------------------------
    def temperature(self, r, c, day_of_year, year_anom):
        phase = np.cos(2 * np.pi * (day_of_year - 137) / YEAR)
        return self.temp_mean[r, c] + self.season_amp * phase + year_anom

    def regrow(self, season, rain):
        g = (0.035, 0.045, 0.02, 0.0)[season] * rain * SEASON_SCALE
        self.forage += (self.forage_cap * (1 + 2 * self.farmed) - self.forage) * g
        self.game += (self.game * 0.006 * (1 - self.game * self._inv_game) + 0.0004 * self.game_cap) * SEASON_SCALE
        np.minimum(self.game, self.game_cap, out=self.game)
        fish_g = 0.0 if season == 3 else 0.01
        self.fish += (self.fish * fish_g * (1 - self.fish * self._inv_fish) + 0.0005 * self.fish_cap) * SEASON_SCALE
        np.minimum(self.fish, self.fish_cap, out=self.fish)
        self.wood += (self.wood_cap - self.wood) * 0.0008 * SEASON_SCALE

    def hillshade(self, size=1024):
        """Picture for the viewer: hillshade tinted by zone, water in blue."""
        step = max(1, N // size)
        h = self.height[::step, ::step].astype(np.float32)
        zn = self.zone[::step, ::step]
        gy, gx = np.gradient(h, CELL * step)
        az, alt = np.radians(315), np.radians(42)
        slope = np.pi / 2 - np.arctan(np.hypot(gx, gy) * 2.2)
        aspect = np.arctan2(-gx, gy)
        shade = np.sin(alt) * np.sin(slope) + np.cos(alt) * np.cos(slope) * np.cos(az - aspect)
        shade = np.clip(0.35 + 0.65 * shade, 0.1, 1.0)
        rgb = ZONE_RGB[zn] * shade[..., None]
        wf = self.water_frac[::step, ::step]
        rgb = rgb * (1 - np.clip(wf * 2, 0, 1)[..., None]) + np.array([60, 120, 190]) * np.clip(wf * 2, 0, 1)[..., None] * shade[..., None]
        out = np.clip(rgb, 0, 255).astype(np.uint8)
        if out.shape[0] < size:       # upscale to the requested picture size
            k = size // out.shape[0]
            out = np.kron(out, np.ones((k, k, 1), np.uint8))
        return out
