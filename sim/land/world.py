"""Land v2: build one whole world from a seed.

Order: latitude -> terrain -> climate -> water -> geology -> ecology. Each stage reads only what the
stages before it made, and each draws from its own random stream, so the same seed always gives the
same world.
"""
from dataclasses import dataclass, field
import time

import numpy as np

from land.config import WorldSpec
from land.climate import pick_latitude, make_climate
from land.terrain import make_terrain, redraw_glaciers
from land.hydro import make_hydro
from land.geology import make_geology
from land.ecology import make_ecology


@dataclass
class LandWorld:
    spec: WorldSpec
    lat_deg: float
    terrain: object
    climate: object
    hydro: object
    geology: object
    ecology: object
    timings_s: dict = field(default_factory=dict)

    # ---- fields the renderer and the people-sim read directly
    @property
    def height(self):
        return self.terrain.height

    @property
    def ice_thickness(self):
        return self.terrain.ice_thickness

    @property
    def surface_height(self):
        """Ground, or the top of the ice where there is ice."""
        return self.terrain.height + self.terrain.ice_thickness

    @property
    def biome(self):
        return self.ecology.biome

    @property
    def biome_names(self):
        """Display names per biome id, for maps and legends (open water and ice are named so a legend
        that draws its own Sea / Lake / Ice entries can skip them)."""
        return self.ecology.biome_labels

    @property
    def biome_labels(self):
        return self.ecology.biome_labels

    @property
    def biome_ids(self):
        """Stable code names per biome id (the ledger's eco.* keys use these)."""
        return self.ecology.biome_names

    @property
    def water_frac(self):
        return self.hydro.water_frac

    @property
    def lake_depth(self):
        return self.hydro.lake_depth

    @property
    def temp_mean_c(self):
        return self.climate.temp_mean_c

    @property
    def precip_mm(self):
        return self.climate.precip_mm

    @property
    def bedrock(self):
        return self.geology.bedrock

    @property
    def surface(self):
        return self.geology.surface

    @property
    def deposits(self):
        return self.geology.deposits

    @property
    def river_lines(self):
        """Rivers as drawable dicts: xy (K,2) metres, width_m and q (discharge) per vertex."""
        return [dict(xy=r.xz, width_m=r.width_m, q=r.discharge_m3s, order=r.order,
                     in_lake=getattr(r, "in_lake", None), perennial=getattr(r, "perennial", True))
                for r in self.hydro.river_lines]

    def summary(self) -> dict:
        land = ~self.hydro.ocean
        names = self.ecology.biome_names
        counts = np.bincount(self.ecology.biome[land].ravel(), minlength=len(names)) / max(1, land.sum())
        return dict(
            seed=self.spec.seed, lat_deg=round(self.lat_deg, 2), size_km=self.spec.size_m / 1000,
            cell_m=self.spec.cell_m, N=self.spec.N,
            tectonic=self.terrain.setting.get("summary", self.terrain.setting.get("kind")),
            height_m=(float(np.percentile(self.height, 1)), float(np.percentile(self.height, 99))),
            ice_share=float((self.ice_thickness > 0).mean()),
            sea_share=float(self.hydro.ocean.mean()),
            rivers=len(self.hydro.river_lines), lakes=len(self.hydro.lakes),
            biggest_river_m3s=float(self.hydro.discharge_m3s[land].max()) if land.any() else 0.0,
            temp_mean_c=float(self.climate.temp_mean_c[land].mean()) if land.any() else None,
            precip_mm=float(self.climate.precip_mm[land].mean()) if land.any() else None,
            biomes={names[i]: round(float(c), 3) for i, c in enumerate(counts) if c > 0.005},
            deposits=_count([d["kind"] for d in self.geology.deposits]),
            timings_s={k: round(v, 1) for k, v in self.timings_s.items()},
        )


def _count(items):
    out = {}
    for k in items:
        out[k] = out.get(k, 0) + 1
    return out


def build_world(spec: WorldSpec, lat_deg: float | None = None, log=print) -> LandWorld:
    """Generate the whole world. Pass lat_deg to override the seed's latitude (for tests and checks)."""
    t = {}
    t0 = time.perf_counter()
    lat = pick_latitude(spec) if lat_deg is None else float(lat_deg)
    t["latitude"] = time.perf_counter() - t0

    s = time.perf_counter()
    terrain = make_terrain(spec, lat)
    t["terrain"] = time.perf_counter() - s
    log(f"terrain  {t['terrain']:.1f}s")

    s = time.perf_counter()
    sea = terrain.setting.get("sea_mask")
    sheet = terrain.setting.get("_sheet_ice_m")
    if sheet is not None:
        # glaciers from each place's own climate: climate with the ice sheet only (so mountain ice cannot make
        # its own cold), redraw the glaciers from it, then the final climate with all the ice
        st_tmp = dict(terrain.setting)
        st_tmp.pop("ice_thickness", None)
        clim0 = make_climate(spec, terrain.height + sheet, lat, st_tmp, ice_thickness=sheet, sea_mask=sea)
        terrain = redraw_glaciers(spec, terrain, clim0.temp_month_c, clim0.precip_mm)
        del clim0
    t["glaciers"] = time.perf_counter() - s
    s = time.perf_counter()
    climate = make_climate(spec, terrain.height + terrain.ice_thickness, lat, terrain.setting,
                           ice_thickness=terrain.ice_thickness, sea_mask=sea)
    t["climate"] = time.perf_counter() - s
    log(f"climate  {t['climate']:.1f}s")

    s = time.perf_counter()
    hydro = make_hydro(spec, terrain.height + terrain.ice_thickness, climate.precip_mm, climate.temp_mean_c,
                       temp_month_c=climate.temp_month_c, lat_deg=lat,
                       precip_month_mm=getattr(climate, "precip_month_mm", None))
    t["hydro"] = time.perf_counter() - s
    log(f"hydro    {t['hydro']:.1f}s")

    s = time.perf_counter()
    geology = make_geology(spec, terrain, hydro)
    t["geology"] = time.perf_counter() - s
    log(f"geology  {t['geology']:.1f}s")

    s = time.perf_counter()
    ecology = make_ecology(spec, climate, hydro, geology, terrain)
    t["ecology"] = time.perf_counter() - s
    log(f"ecology  {t['ecology']:.1f}s")

    t["total"] = time.perf_counter() - t0
    return LandWorld(spec, lat, terrain, climate, hydro, geology, ecology, t)
