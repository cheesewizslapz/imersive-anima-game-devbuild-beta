"""World layer for the living-world simulation.

Builds a bare environment from the real Immersive Anima terrain (v8 heights
and water, 4 m grid). No towns, no structures: only land, water, climate and
the wild resources people can find on it.

Grid: 64 m cells, 128 x 128, covering x and z from -4096 to +4096 m.
Row index = z (south is +z), column index = x (east is +x).
"""
import numpy as np
from scipy import ndimage

TERRAIN = "/mnt/user-data/uploads/LocalStudio/GameEngine/_terrain_work/v8/"
CELL = 64                      # metres per cell
N = 8192 // CELL               # 128 cells a side
SWAMP_LEVEL = -57.8            # water level of the south-west swamp (water8k_meta.json)
YEAR = 365                 # real-length year; seasons are a quarter each
SEASON_SCALE = 1.0   # per-day regrowth kept as tuned; a 365-day year simply gives 3x the annual flow, matching 3x the annual eating
VOLCANO = (2930.0, -3180.0)    # west horn, the dormant volcano


def cell_of(x, z):
    """World metres -> (row, col)."""
    c = int(np.clip((x + 4096) // CELL, 0, N - 1))
    r = int(np.clip((z + 4096) // CELL, 0, N - 1))
    return r, c


def pos_of(r, c):
    """Cell centre in world metres -> (x, z)."""
    return (c + 0.5) * CELL - 4096, (r + 0.5) * CELL - 4096


class World:
    def __init__(self, seed=1):
        rng = np.random.default_rng(seed)
        h4 = np.load(TERRAIN + "final_4m.npy")
        w = np.load(TERRAIN + "water_4m.npz")
        k = CELL // 4

        def block(a, fn=np.mean):
            return fn(a.reshape(N, k, N, k), axis=(1, 3))

        self.height = block(h4)                       # metres
        self.h4 = h4
        # roughness: spread of height inside each cell (cliffs, broken ground)
        self.rough = block(h4, np.std)
        gy, gx = np.gradient(self.height, CELL)
        self.slope = np.degrees(np.arctan(np.hypot(gx, gy)))

        lake = block(w["lake"].astype(np.float32))
        chan = block(w["chan"].astype(np.float32))
        self.lake_frac = lake
        self.chan_frac = chan
        self.water_frac = np.clip(lake + chan, 0, 1)

        # Stagnant water: the swamp basin (low, flat, near swamp level, south-west).
        xs = (np.arange(N) + 0.5) * CELL - 4096
        X, Z = np.meshgrid(xs, xs)            # X[r,c] = x, Z[r,c] = z
        self.X, self.Z = X, Z
        near_swamp_level = self.height < SWAMP_LEVEL + 25
        sw = (X < -1000) & (Z > 800)
        self.stagnant = (near_swamp_level & sw & (self.water_frac > 0.05))

        # Fresh, drinkable water cells (rivers, creeks, lakes outside the swamp)
        fresh = (self.water_frac > 0.08) & ~self.stagnant
        any_water = self.water_frac > 0.08
        self.fresh = fresh
        self.any_water = any_water
        # distance (metres) from every cell to the nearest fresh / any water
        self.dist_fresh = ndimage.distance_transform_edt(~fresh) * CELL
        self.dist_water = ndimage.distance_transform_edt(~any_water) * CELL

        # ---------------- climate ----------------
        # Mean yearly temperature (deg C): a cold-winter northern-plains climate.
        # 3 C at sea level in the middle of the map, colder north and with height,
        # warm around the dormant volcano (geysers, hot springs).
        lat = -Z / 4096.0                                  # +1 = far north
        dv = np.hypot(X - VOLCANO[0], Z - VOLCANO[1])
        volcano_heat = 9.0 * np.exp(-(dv / 1400.0) ** 2)
        self.temp_mean = (3.0 - 6.5 * np.maximum(self.height, 0) / 1000.0
                          - 3.0 * lat + volcano_heat)
        self.season_amp = 19.0  # summer is mean + 19, winter is mean - 19 (prairie swing)

        # ---------------- living resources ----------------
        # Growth potential: warm enough, not too steep, wetter near water.
        warm = np.clip((self.temp_mean + 6) / 12.0, 0, 1)
        flat = np.clip(1 - self.slope / 35.0, 0, 1)
        wet = np.clip(1.2 - self.dist_water / 1500.0, 0.25, 1.2)
        land = 1 - np.clip(self.water_frac * 1.5, 0, 1)
        burnt = np.clip(1 - volcano_heat / 9.0 * 1.4, 0.15, 1)   # ash ground near the volcano
        self.fertility = warm * flat * wet * land * burnt
        # woodland: moderate height, wet enough, some slope fine
        self.wood_cap = np.clip(warm * wet * land * np.clip(1 - self.slope / 50, 0, 1) * 1.3, 0, 1) * 30.0
        self.forage_cap = self.fertility * 6.0          # person-days of plant food a cell can hold
        self.game_cap = np.clip(self.fertility * 0.8 + 0.2 * land * warm, 0, 1) * 3.0
        self.fish_cap = np.where(any_water, (lake * 6 + chan * 10) * (0.5 + 0.5 * warm), 0.0)
        # stone for tools: rough, sloped ground
        self.stone = (self.rough > 4) | (self.slope > 18)
        # clay: banks within 200 m of water on flat ground
        self.clay = (self.dist_water < 200) & (self.slope < 10) & ~any_water
        # groundwater shallow enough for a dug well: low ground within 1.2 km of water
        self.well_ok = (self.dist_water < 1200) & (self.slope < 15)

        noise = rng.uniform(0.85, 1.15, size=(N, N))
        self.forage = self.forage_cap * 0.6 * noise
        self.game = self.game_cap * 0.8 * noise
        self.fish = self.fish_cap * 0.8
        self.wood = self.wood_cap * 0.9 * noise
        self.farmed = np.zeros((N, N), dtype=np.float32)   # 0..1 share of a cell under fields

        self.habitable = (land > 0.5) & (self.slope < 20) & (self.temp_mean > -6)

    # ------------------------------------------------------------------
    def temperature(self, r, c, day_of_year, year_anom):
        """Air temperature at a cell on a given day (deg C)."""
        phase = np.cos(2 * np.pi * (day_of_year - 137) / YEAR)   # +1 midsummer, -1 midwinter
        return self.temp_mean[r, c] + self.season_amp * phase + year_anom

    def regrow(self, season, rain):
        """One day of regrowth. season: 0 spring,1 summer,2 autumn,3 winter."""
        g = (0.035, 0.045, 0.02, 0.0)[season] * rain * SEASON_SCALE
        self.forage += (self.forage_cap * (1 + 2 * self.farmed) - self.forage) * g
        self.game += (self.game * 0.006 * (1 - self.game / np.maximum(self.game_cap, 1e-6)) + 0.0004 * self.game_cap) * SEASON_SCALE
        np.minimum(self.game, self.game_cap, out=self.game)
        fish_g = 0.0 if season == 3 else 0.01
        self.fish += (self.fish * fish_g * (1 - self.fish / np.maximum(self.fish_cap, 1e-6)) + 0.0005 * self.fish_cap) * SEASON_SCALE
        np.minimum(self.fish, self.fish_cap, out=self.fish)
        self.wood += (self.wood_cap - self.wood) * 0.0008 * SEASON_SCALE   # forests regrow slowly (decades)

    def hillshade(self, size=1024):
        """Bare-map picture for the viewer: hillshade + height tint + water."""
        h = self.h4[::2048 // size, ::2048 // size].astype(np.float32)
        wl = np.load(TERRAIN + "water_4m.npz")
        water = (wl["lake"] | wl["chan"])[::2048 // size, ::2048 // size]
        gy, gx = np.gradient(h, 8192 / size)
        az, alt = np.radians(315), np.radians(40)
        slope = np.pi / 2 - np.arctan(np.hypot(gx, gy))
        aspect = np.arctan2(-gx, gy)
        shade = np.sin(alt) * np.sin(slope) + np.cos(alt) * np.cos(slope) * np.cos(az - aspect)
        shade = np.clip(shade, 0, 1)
        t = np.clip((h + 100) / 1300.0, 0, 1)
        # low green -> brown -> grey -> white peaks
        stops = np.array([[0.0, 74, 92, 58], [0.18, 98, 116, 70], [0.38, 128, 120, 86],
                          [0.6, 132, 126, 118], [0.8, 196, 196, 200], [1.0, 245, 245, 250]])
        rgb = np.stack([np.interp(t, stops[:, 0], stops[:, i]) for i in (1, 2, 3)], -1)
        rgb = rgb * (0.45 + 0.75 * shade[..., None])
        rgb[water] = [52, 96, 140]
        return np.clip(rgb, 0, 255).astype(np.uint8)
