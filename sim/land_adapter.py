"""The people-sim's map, backed by a Land v2 world (replaces the old prototype map world_big.py).

It offers the same things sim.py read from the old map (cell size, grid size, cell and position
conversion, food on the land, water distances, temperature by day, stone, clay, camp ground), but
every value now comes from the generated land:

  * Wild plant food: the land's edible crop per hectare per year (ecology.forage_kcal_ha_yr), with the
    biome's own year-to-year swing, ripening month by month with the growing degree days at that cell.
  * Small game and waterfowl: animals per km2 for each of those groups (ecology.game_capacity) times the
    edible energy of the animals that live in that biome, growing back at each group's sourced rate, only
    from animals that are there (no growth from nothing), and spreading slowly to neighbouring cells.
  * Big game (groups big_grazer and browser) is NOT a per-cell stock any more: it lives as moving herds
    (herds.py). This file only tells the herds how many animals of each species the land feeds per km2.
  * Fish: standing fish per hectare of water (ecology.fish_kg_ha) times the water in the cell.
  * Firewood: dead wood on the ground (ecology.fuel_t_ha), refilled by the yearly fall of wood.
  * Weather: the land's monthly temperatures, with the land's sourced year-to-year spread.

There is no global food scale factor. Food is counted in the sim's unit, the person-day
(sim_ledger kcal_per_person_day). Every number added here is in sim_ledger.py.
"""
import numpy as np
import operator
from numba import njit, prange

import sim_ledger as SL
from land.config import ANNUAL_DRAW_BLOCK_YEARS, WorldSpec
from land.world import build_world
from land import ledger as LL

YEAR = 365
WEATHER_YEARS = ANNUAL_DRAW_BLOCK_YEARS  # one cache block, never a physical repeating period
ANNUAL_ENVIRONMENT_SCHEME = "absolute-annual-blocks-v1"


class AnnualEnvironmentUnavailable(RuntimeError):
    pass
MONTH_DAYS = np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])
MONTH_START = np.concatenate([[0], np.cumsum(MONTH_DAYS)[:-1]])
MONTH_OF_DAY = np.repeat(np.arange(12), MONTH_DAYS)
MONTH_MID = MONTH_START + MONTH_DAYS / 2.0

SPECIES_KCAL = {
    "bison_antiquus_standin": "game.kcal.bison", "bison_resident": "game.kcal.bison",
    "caribou": "game.kcal.caribou", "woodland_caribou": "game.kcal.caribou", "elk": "game.kcal.elk",
    "pronghorn": "game.kcal.pronghorn", "deer": "game.kcal.deer", "mule_deer": "game.kcal.mule_deer",
    "moose": "game.kcal.moose", "snowshoe_hare_peak": "game.kcal.hare", "forest_grouse": "game.kcal.grouse",
    "ruffed_grouse": "game.kcal.grouse", "muskrat_max": "game.kcal.muskrat", "breeding_ducks": "game.kcal.duck",
    "savanna_herbivore_mix": "game.kcal.savanna_herbivore_mix", "dry_forest_ungulate_mix": "game.kcal.dry_forest_ungulate_mix",
    "wet_forest_ungulate_mix": "game.kcal.wet_forest_ungulate_mix", "forest_game_mix": "game.kcal.forest_game_mix",
    "dorcas_gazelle": "game.kcal.dorcas_gazelle",
}
# Fallback energy per animal for a group when its biome lists no species (the first species of the group).
GROUP_FALLBACK = {"big_grazer": "game.kcal.bison", "browser": "game.kcal.deer", "small_game": "game.kcal.hare",
                  "waterfowl": "game.kcal.duck"}
NO_CAMP_BIOMES = ("ocean", "lake", "ice", "bare_rock", "polar_desert")
HERD_GROUPS = tuple(SL.get("herd.groups"))    # big game: lives as herds (herds.py), not as a per-cell stock


@njit(cache=True, parallel=True, fastmath=True)
def _regrow(forage, fadd, fkeep, game, gK, gr, fish, fK, fr, wood, wK, wadd):
    """One day of regrowth for every cell, in one pass.

    forage: standing crop fades (fkeep) and today's ripening (fadd) is added.
    game, fish: logistic growth from the stock present; nothing grows where nothing is.
    wood: dead wood falls at the yearly rate up to the land's standing amount.
    """
    n = forage.shape[0]
    m = forage.shape[1]
    for i in prange(n):
        for j in range(m):
            forage[i, j] = forage[i, j] * fkeep + fadd[i, j]
            k = gK[i, j]
            if k > 0.0:
                g = game[i, j]
                g += g * gr[i, j] * (1.0 - g / k)
                game[i, j] = g if g > 0.0 else 0.0
            k = fK[i, j]
            if k > 0.0:
                f = fish[i, j]
                f += f * fr * (1.0 - f / k)
                fish[i, j] = f if f > 0.0 else 0.0
            w = wood[i, j] + wadd[i, j]
            wood[i, j] = w if w < wK[i, j] else wK[i, j]


@njit(cache=True, parallel=True, fastmath=True)
def _spread(game, gK, share):
    """Animals wander: each cell sends share/4 of its animals to each neighbour that can hold animals."""
    n = game.shape[0]
    m = game.shape[1]
    out = game.copy()
    for i in prange(n):
        for j in range(m):
            if gK[i, j] <= 0.0:
                continue
            g = game[i, j]
            s = g * share / 4.0
            if i > 0 and gK[i - 1, j] > 0.0:
                out[i, j] -= s
            if i < n - 1 and gK[i + 1, j] > 0.0:
                out[i, j] -= s
            if j > 0 and gK[i, j - 1] > 0.0:
                out[i, j] -= s
            if j < m - 1 and gK[i, j + 1] > 0.0:
                out[i, j] -= s
            # what arrives from each neighbour
            if i > 0 and gK[i - 1, j] > 0.0:
                out[i, j] += game[i - 1, j] * share / 4.0
            if i < n - 1 and gK[i + 1, j] > 0.0:
                out[i, j] += game[i + 1, j] * share / 4.0
            if j > 0 and gK[i, j - 1] > 0.0:
                out[i, j] += game[i, j - 1] * share / 4.0
            if j < m - 1 and gK[i, j + 1] > 0.0:
                out[i, j] += game[i, j + 1] * share / 4.0
    for i in prange(n):
        for j in range(m):
            game[i, j] = out[i, j] if out[i, j] > 0.0 else 0.0


class LandMap:
    """Everything the people-sim reads from the land, for one generated world."""

    def __init__(self, seed=1, size_m=220_000.0, years=200, world=None, log=print):
        self.spec = world.spec if world is not None else WorldSpec(seed=seed, size_m=size_m)
        self.land = world if world is not None else build_world(self.spec, log=log)
        w, sp = self.land, self.spec
        self.N = N = sp.N
        self.CELL = float(sp.cell_m)
        self.HALF = N * self.CELL / 2.0
        self.YEAR = YEAR
        cell_ha = self.CELL * self.CELL / 1e4
        cell_km2 = cell_ha / 100.0
        kpd = SL.get("kcal_per_person_day")
        eco, hyd, cli, geo = w.ecology, w.hydro, w.climate, w.geology
        names = eco.biome_names
        biome = eco.biome.astype(np.int32)
        self.biome = biome

        # ---------------- ground and water
        gy, gx = np.gradient(w.height.astype(np.float32), self.CELL)
        self.slope = np.degrees(np.arctan(np.hypot(gx, gy))).astype(np.float32)
        self.water_frac = hyd.water_frac.astype(np.float32)
        self.dist_fresh = hyd.dist_fresh_m.astype(np.float32)
        self.dist_water = hyd.dist_water_m.astype(np.float32)
        self.stagnant = (self.dist_water <= 0) & (self.dist_fresh > 0)
        self.temp_mean = cli.temp_mean_c.astype(np.float32)
        self.temp_month = cli.temp_month_c          # (12, N, N)
        self.temp_peak_doy = cli.temp_peak_doy
        self.snow_months = cli.snow_months
        ocean = hyd.ocean
        ice = w.ice_thickness > 0
        bad_biome = np.isin(biome, [names.index(b) for b in NO_CAMP_BIOMES if b in names])
        self.land_ok = ~ocean & ~ice
        self.habitable = (self.land_ok & ~bad_biome & (self.water_frac < SL.get("camp_max_water_frac"))
                          & (self.slope < SL.get("camp_max_slope_deg")))
        surf = geo.surface
        sn = list(geo.surface_names)
        sidx = lambda *ks: [sn.index(k) for k in ks if k in sn]  # noqa: E731
        self.stone = np.isin(surf, sidx("bare_rock", "outwash_gravel", "colluvium"))
        self.clay = np.isin(surf, sidx("lake_clay", "alluvium"))
        for d in geo.deposits:
            r, c = self.cell_of(d["x"], d["z"])
            if d["kind"] in ("flint", "chert", "quartzite", "obsidian", "building_stone", "quartzite_cobbles"):
                self.stone[r, c] = True
            if d["kind"] == "clay":
                self.clay[r, c] = True
        self.well_ok = (self.dist_water < 1200) & (self.slope < 15) & ~ice   # old rule, untagged (ledger csv)
        self.fertility = np.clip(eco.npp_g_m2_yr / SL.get("fertility_npp_ref"), 0, 1).astype(np.float32)
        self.farmed = np.zeros((N, N), np.float32)

        # ---------------- plant food: yearly crop in person-days per cell, ripening by degree days
        crop_pd = (eco.forage_kcal_ha_yr.astype(np.float64) * cell_ha / kpd)
        base = LL.get("clim_gdd_base_c")
        gdd_m = np.maximum(0.0, cli.temp_month_c.astype(np.float64) - base) * MONTH_DAYS[:, None, None]
        tot = gdd_m.sum(0)
        share = np.where(tot > 0, gdd_m / np.maximum(tot, 1e-9), 0.0)
        self._fadd_month = (crop_pd[None] * share / MONTH_DAYS[:, None, None]).astype(np.float32)
        self._fkeep = np.float32(1.0 - 1.0 / SL.get("forage_standing_days"))
        self.forage_crop_pd = crop_pd.astype(np.float32)

        # ---------------- game: edible energy on the hoof, person-days per cell
        sp_by_biome = eco.game_species
        gK = np.zeros((N, N), np.float64)
        gN = np.zeros((N, N), np.float64)
        grw = np.zeros((N, N), np.float64)
        for group, dens in eco.game_capacity.items():
            if group not in GROUP_FALLBACK:
                continue      # beaver colonies are counted per km of stream; not used in this test version
            if group in HERD_GROUPS:
                continue      # big game lives as moving herds (herds.py)
            lut = np.zeros(len(names))
            for bi, bname in enumerate(names):
                rows = [r for r in sp_by_biome.get(bname, []) if r[0] == group and r[1] in SPECIES_KCAL and r[2] > 0]
                if rows:
                    d = sum(r[2] for r in rows)
                    lut[bi] = sum(r[2] * SL.get(SPECIES_KCAL[r[1]]) for r in rows) / d
                else:
                    lut[bi] = SL.get(GROUP_FALLBACK[group])
            kcal_km2 = dens.astype(np.float64) * lut[biome]
            pd = kcal_km2 * cell_km2 / kpd
            gK += pd
            gN += dens.astype(np.float64) * cell_km2
            grw += pd * SL.get(f"game.r.{group}")
        self.game_cap = gK.astype(np.float32)
        # Representative whole catch in the existing mixed small-game stock (route B pending).
        self.game_item_pd = np.divide(gK, gN, out=np.zeros_like(gK), where=gN > 0).astype(np.float32)
        self._game_r = (np.where(gK > 0, grw / np.maximum(gK, 1e-12), 0.0) / YEAR).astype(np.float32)

        # ---------------- big game: which biome's animal list applies to each cell (for herds.py)
        self.game_biome = self._match_game_biome(eco, biome)

        # ---------------- fish
        fish_kg = eco.fish_kg_ha.astype(np.float64) * self.water_frac * cell_ha
        self.fish_cap = (fish_kg * SL.get("fish.edible_kcal_per_kg_round") / kpd).astype(np.float32)
        self._fish_r = np.float32(SL.get("fish.r") / YEAR)

        # ---------------- wood (sim units of one carry load)
        kgu = SL.get("wood.kg_per_unit")
        land_frac = 1.0 - self.water_frac
        self.wood_cap = (eco.fuel_t_ha * cell_ha * land_frac * 1000.0 / kgu).astype(np.float32)
        self._wood_add = (eco.fuel_input_t_ha_yr * cell_ha * land_frac * 1000.0 / kgu / YEAR).astype(np.float32)

        # ---------------- the living stocks start at the land's untouched levels
        self.forage = np.zeros((N, N), np.float32)
        self.game = self.game_cap.copy()
        self.fish = self.fish_cap.copy()
        self.wood = self.wood_cap.copy()
        # warm the plant stock up to its level on day 0 by running the year before (no people)
        # The requested run horizon is not an input to physical history.
        # Keep just one addressed block; load another when its year is needed.
        # `years` remains accepted for older callers, without sizing the draws.
        self._years = WEATHER_YEARS
        self._year_tables()
        self.year = 0
        self.new_year(0)
        for d in range(YEAR):
            self.forage *= self._fkeep
            self.forage += self._fadd_month[MONTH_OF_DAY[d]] * self._fyear

    @staticmethod
    def _match_game_biome(eco, biome):
        """For every cell, the biome whose animal list the land used there.

        Riparian cells keep their upland biome's animals (land ecology), and the land does not store the
        upland biome, so it is found by matching the cell's group densities against each biome's list.
        """
        names = eco.biome_names
        groups = [g for g in GROUP_FALLBACK]
        vecs = np.zeros((len(names), len(groups)))
        for bi, bname in enumerate(names):
            for row in eco.game_species.get(bname, []):
                if row[0] in groups:
                    vecs[bi, groups.index(row[0])] += row[2]
        cell = np.stack([eco.game_capacity[g].astype(np.float64) for g in groups], axis=-1)
        out = biome.astype(np.uint8).copy()
        own = vecs[biome]
        bad = ~np.all(np.isclose(cell, own, rtol=1e-4, atol=1e-6), axis=-1)
        if bad.any():
            sub = cell[bad]
            pick = np.full(len(sub), -1, np.int64)
            for bi in range(len(names)):
                hit = (pick < 0) & np.all(np.isclose(sub, vecs[bi], rtol=1e-4, atol=1e-6), axis=-1)
                pick[hit] = bi
            pick[pick < 0] = out[bad][pick < 0]
            out[bad] = pick.astype(np.uint8)
        return out

    def species_density(self, species):
        """Animals per km2 of one big-game species on every cell (float32 N x N), from the land's sourced
        density for the cell's game biome. Zero where the species does not live."""
        eco = self.land.ecology
        lut = np.zeros(len(eco.biome_names), np.float32)
        for bi, bname in enumerate(eco.biome_names):
            for row in eco.game_species.get(bname, []):
                if row[1] == species and row[0] in HERD_GROUPS:
                    lut[bi] += row[2]
        return lut[self.game_biome]

    def herd_species_present(self):
        """(species, group) pairs of big game that live somewhere on this map, in a fixed order."""
        eco = self.land.ecology
        present = set(np.unique(self.game_biome).tolist())
        found = {}
        for bi, bname in enumerate(eco.biome_names):
            if bi not in present:
                continue
            for row in eco.game_species.get(bname, []):
                if row[0] in HERD_GROUPS and row[2] > 0:
                    found[row[1]] = row[0]
        return [(sp, found[sp]) for sp in SL.HERD_SPECIES if sp in found]

    # ------------------------------------------------------------------ conversions
    def cell_of(self, x, z):
        c = int(np.clip((x + self.HALF) // self.CELL, 0, self.N - 1))
        r = int(np.clip((z + self.HALF) // self.CELL, 0, self.N - 1))
        return r, c

    def pos_of(self, r, c):
        return (c + 0.5) * self.CELL - self.HALF, (r + 0.5) * self.CELL - self.HALF

    # ------------------------------------------------------------------ years and weather
    def _year_tables(self, start_year=0):
        """Load one absolute block, without silently substituting calm weather."""
        n = WEATHER_YEARS
        if self.land.climate.year_noise.mode != "monthly":
            raise AnnualEnvironmentUnavailable("The land adapter has no daily-weather connection; monthly noise must not be silently replaced or double-counted")
        yd = self.land.climate.year_noise.draw_years(n, start_year=start_year)
        temp = np.asarray(yd["temp_anom_c"], np.float32)
        rain = np.asarray(yd["precip_mult"], np.float32)
        fm = self.land.ecology.forage_year_multiplier(self.spec, n, start_year=start_year)
        names = self.land.ecology.biome_names
        forage = np.stack([fm[nm] for nm in names], axis=1)
        if (temp.shape != (n, 12) or rain.shape != (n,) or forage.shape != (n, len(names))
                or not np.isfinite(temp).all() or not np.isfinite(rain).all() or not np.isfinite(forage).all()
                or (rain < 0).any() or (forage <= 0).any()):
            raise AnnualEnvironmentUnavailable("Annual source arrays are invalid; no replacement conditions are fabricated")
        # Install only after every source succeeds and passes its data checks.
        self.temp_anom, self.precip_mult, self.forage_mult = temp, rain, forage
        self._year_block_start = start_year
        self.annual_environment_scheme = ANNUAL_ENVIRONMENT_SCHEME
        self.weather_note = "land monthly YearNoise; absolute annual blocks v1 (not daily weather or changing climate)"

    def _require_annual_environment(self):
        if getattr(self, "annual_environment_scheme", None) != ANNUAL_ENVIRONMENT_SCHEME:
            raise AnnualEnvironmentUnavailable("This saved annual environment predates the history repair; no silent migration or replay of a different past is supported")
        if self.land.climate.year_noise.mode != "monthly":
            raise AnnualEnvironmentUnavailable("The land adapter has no daily-weather connection; cached monthly draws cannot substitute for it")

    def new_year(self, y):
        """Set this year's plant-crop swing (per biome) and weather."""
        self._require_annual_environment()
        try:
            if isinstance(y, (bool, np.bool_)):
                raise TypeError
            year = operator.index(y)
        except TypeError as exc:
            raise ValueError("Supply a nonnegative absolute integer year") from exc
        if year < 0:
            raise ValueError("Supply a nonnegative absolute integer year")
        start = year // WEATHER_YEARS * WEATHER_YEARS
        if start != self._year_block_start:
            self._year_tables(start)
        index = year-start
        self._fyear = self.forage_mult[index][self.biome].astype(np.float32)
        self.year, self._year_index = year, index

    def year_temp_anom(self, month):
        self._require_annual_environment()
        return float(self.temp_anom[self._year_index, month])

    def rain(self):
        self._require_annual_environment()
        return float(self.precip_mult[self._year_index])

    def temperature(self, r, c, doy, extra_anom=0.0):
        """Air temperature at a cell on a day of the year: monthly means joined by straight lines,
        plus this year's anomaly for the month."""
        d = doy % YEAR
        pos = d / (YEAR / 12.0) - 0.5          # month index, 0.0 = middle of January
        fl = int(np.floor(pos))
        i0, i1, f = fl % 12, (fl + 1) % 12, pos - fl
        t = float(self.temp_month[i0, r, c] * (1 - f) + self.temp_month[i1, r, c] * f)
        return t + self.year_temp_anom(int(MONTH_OF_DAY[d])) + extra_anom

    def season(self, r, c, doy):
        """0 spring, 1 summer, 2 autumn, 3 winter, from where today sits against the local warmest day
        (works in both hemispheres; a quarter year each)."""
        ph = (doy - float(self.temp_peak_doy[r, c]) + YEAR / 8.0) % YEAR
        return int((ph // (YEAR / 4.0) + 1) % 4)

    def is_winter(self, r, c, doy):
        """Cold season: this month's mean (with this year's anomaly) is below freezing."""
        m = int(MONTH_OF_DAY[doy % YEAR])
        return float(self.temp_month[m, r, c]) + self.year_temp_anom(m) < SL.get("winter_temp_c")

    # ------------------------------------------------------------------ the land living on
    def regrow(self, day):
        """One day: plants ripen and fade, animals and fish breed from what is left, wood falls."""
        self._require_annual_environment()
        doy = day % YEAR
        if doy == 0:
            self.new_year(day // YEAR)
        fadd = self._fadd_month[MONTH_OF_DAY[doy]] * self._fyear
        _regrow(self.forage, fadd, self._fkeep, self.game, self.game_cap, self._game_r,
                self.fish, self.fish_cap, self._fish_r, self.wood, self.wood_cap, self._wood_add)
        if day % 5 == 0:
            _spread(self.game, self.game_cap, np.float32(5 * SL.get("game.spread_per_day")))

    # ------------------------------------------------------------------ picture
    def picture(self, path, size_px=1024):
        """Render the Land v2 map picture (land/render.py) to a PNG and return the path. No title, legend or
        scale bar: the viewer draws its own, sharp at every zoom (decision, Oct 15)."""
        from land.render import render_map
        return render_map(self.land, path, size_px=size_px, furniture=False)
