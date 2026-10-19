"""Water on the land: lakes, flow routing, river discharge and true-width river lines.

What this module does, in order:
  1. Water balance per cell. Runoff = precipitation - actual evaporation. With only annual mean temperature
     (the contract inputs) it uses Turc (1954); if monthly temperatures and latitude are given it uses
     Thornthwaite (1948) potential evaporation with the Budyko (1974) curve. Lakes lose open-water evaporation.
  2. Depression filling by Priority-Flood (Barnes, Lehman & Mulla 2014, "improved" variant with a pit queue),
     seeded from the map edge and from the sea. Every pit is first filled to its spill level.
  3. Flow routing: each cell sends its water to the steepest-downhill neighbour on the filled surface; flats and
     lake surfaces follow the flood order, so every cell drains to the edge, the sea, or a closed lake.
  4. Closed lakes: if a full lake would evaporate more than flows into it, it has no outflow. It is shrunk to
     the size where evaporation balances inflow (Langbein 1961) and marked salty. A lake that cannot hold any
     water at all is kept as a dry salt flat (playa) record.
  5. Discharge (mean annual m3/s) and drainage area by accumulating runoff down the network.
  6. River lines: channels that pass the HydroRIVERS rule (catchment >= 10 km2 or flow >= 0.1 m3/s) become
     polylines in metres. Each vertex is moved across the valley to the parabola-fitted valley bottom
     (sub-cell), the line is rounded with corner cutting, and every vertex carries discharge, width, depth and
     velocity from downstream hydraulic geometry (w = a Q^b, d = c Q^f; v from continuity).
     A river that runs into a lake with an outlet does not stop at the shore: the line continues across the
     lake along the deepest route (least-cost path over the lake bed, cost = distance / depth) to the outlet
     and joins the reach that leaves the lake, so a river is one continuous line even where it passes
     through a chain of small lakes. Lake cells along the crossing carry the lake's outflow.
  7. water_frac per cell (river width x length in the cell / cell area, lakes and sea = 1),
     dist_water_m and dist_fresh_m (fresh excludes the sea and salty closed lakes).

All loops over cells run in numba. Nothing is random. Every hand-set number comes from land/ledger.py.
"""
from __future__ import annotations

from dataclasses import dataclass, field

import math

import numpy as np
from numba import njit
from scipy import ndimage

from land import ledger
from land.config import WorldSpec

SECONDS_PER_YEAR = 365.25 * 86400.0          # unit conversion (Julian year)
SECONDS_PER_MONTH = SECONDS_PER_YEAR / 12.0  # unit conversion (mean month)
M2_PER_KM2 = 1.0e6                            # unit conversion
MONTH_DAYS = np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31], dtype=np.float64)   # calendar

# D8 neighbour offsets (row, col); index k is the code stored in flow_code.
_DR = np.array([-1, -1, -1, 0, 0, 1, 1, 1], dtype=np.int64)
_DC = np.array([-1, 0, 1, -1, 1, -1, 0, 1], dtype=np.int64)
_DL = np.array([np.sqrt(2.0), 1.0, np.sqrt(2.0), 1.0, 1.0, np.sqrt(2.0), 1.0, np.sqrt(2.0)])

# Sink codes stored in `sink_kind` for cells whose receiver is -1.
SINK_NONE, SINK_EDGE, SINK_SEA, SINK_CLOSED_LAKE = 0, 1, 2, 3


# ======================================================================================== data classes
@dataclass
class Lake:
    """One lake (or dry salt flat). Positions are metres from the map centre (x east, z south)."""
    id: int
    level_m: float               # water surface height above sea level
    area_m2: float
    volume_m3: float
    max_depth_m: float
    n_cells: int
    centroid_xz: tuple           # (x, z) of the water cells, or of the basin bottom for a playa
    outlet_xz: tuple | None      # where water leaves (spill point); None for a closed lake
    terminal: bool               # True: no outflow, evaporation balances inflow
    salty: bool                  # closed lakes collect salt (Langbein 1961)
    playa: bool                  # True: basin too dry to hold standing water; a salt flat
    inflow_m3s: float            # water arriving from the land around it (mean annual)
    lake_evap_m3s: float         # evaporation from the lake surface
    lake_precip_m3s: float       # rain and snow falling on the lake surface
    outflow_m3s: float
    n_crossings: int = 0         # mapped rivers that enter this lake and are drawn on across it to the outlet
    channel_widening: bool = False   # True: no bigger than the river's own channel (see ledger
                                 # hydro_channel_widening_*); a widening of the river, not a lake in its own right


@dataclass
class RiverLine:
    """One river reach between a source, a confluence, a lake, the sea or the map edge.

    xz is (K, 2) float32 metres. The per-vertex arrays have length K. A reach that flows into another river
    ends exactly on that river's line, so the network joins up when drawn. A reach that flows into a lake with
    an outlet keeps going across the lake (vertices with in_lake True) and ends on the first vertex of the
    reach leaving the lake, with ends_in "river"; so consecutive vertices are never farther apart than one
    cell diagonal and the river can be drawn as one unbroken line. ends_in "lake" is now only used when the
    lake's outflow is too small to be a mapped river (the line then ends at the outlet, inside the lake).
    """
    xz: np.ndarray
    discharge_m3s: np.ndarray
    width_m: np.ndarray
    depth_m: np.ndarray
    velocity_ms: np.ndarray
    order: int                   # Strahler stream order of the reach
    ends_in: str                 # "river", "lake", "sea", "edge" or "closed_lake"
    length_m: float
    in_lake: np.ndarray = None   # bool (K,): vertex lies on a lake crossing (draw it under the lake fill)
    n_lakes_crossed: int = 0     # how many lakes this reach crosses on its way to its end
    perennial: bool = True       # False: the driest month's flow at the reach head drops below the mapped-river
                                 # threshold, so the bed runs dry part of the year (a wash or winterbourne)


@dataclass
class Hydro:
    """Everything the water module makes for one world.

    River lines and lakes: `river_lines` holds one RiverLine per reach. Where a river enters a lake that has
    an outlet, the reach continues across the lake (RiverLine.in_lake marks those vertices) and ends on the
    reach leaving the lake, so the drawable network is continuous through lakes; a renderer that clips rivers
    at the lake fill still gets a clean shore-to-shore line. Lake.n_crossings counts the rivers drawn across
    each lake and Lake.channel_widening flags lakes no bigger than the river's own channel. Lakes never
    include the sea (`ocean`). The older fields (river_lines, water_frac, dist_water_m, dist_fresh_m) keep
    their meaning.
    """
    filled: np.ndarray           # float32 m: Priority-Flood surface (every pit filled to its spill level)
    water_level: np.ndarray      # float32 m: actual water surface where there is water, else ground height
    lake_depth: np.ndarray       # float32 m: standing water depth (0 on land)
    lake_id: np.ndarray          # int32: index into `lakes` for water cells, -1 elsewhere
    basin_id: np.ndarray         # int32: lake record whose full basin (to spill level) holds the cell, -1 if none
    ocean: np.ndarray            # bool: sea connected to the map edge (height < 0)
    flow_dir: np.ndarray         # int32 (N, N): receiver flat index (row * N + col); -1 = water leaves here
    flow_code: np.ndarray        # int8 (N, N): D8 code 0..7 when the receiver is a neighbour; -1 otherwise
    sink_kind: np.ndarray        # int8: for flow_dir == -1 cells: 1 map edge, 2 sea, 3 closed lake/playa
    pet_mm: np.ndarray           # float32 mm/yr potential (open-water) evaporation
    aet_mm: np.ndarray           # float32 mm/yr actual evaporation from land
    runoff_mm: np.ndarray        # float32 mm/yr water yield (land: P - E >= 0; lakes: P - E_lake, may be < 0)
    discharge_m3s: np.ndarray    # float32 mean annual flow through the cell (lakes: the lake's outflow)
    q_low_m3s: np.ndarray | None  # float32 driest-month flow through the cell, or None without monthly rain
    drainage_area_km2: np.ndarray  # float32 upstream area including the cell
    river_cell: np.ndarray       # bool: cells on a mapped river (HydroRIVERS rule)
    river_lines: list            # list[RiverLine]
    lakes: list                  # list[Lake]
    water_frac: np.ndarray       # float32 0..1 share of the cell covered by water
    dist_water_m: np.ndarray     # float32 distance to any water (river, lake, sea)
    dist_fresh_m: np.ndarray     # float32 distance to fresh water (excludes sea and salty closed lakes)
    et_method: str
    timings_s: dict = field(default_factory=dict)


# ======================================================================================== water balance
def turc_annual(precip_mm, temp_c):
    """Turc (1954): actual evaporation from annual P and T; also returns L, the evaporating power, which is
    the limit of E for unlimited water and so is used as open-water (lake) evaporation."""
    g = ledger.get
    T = temp_c.astype(np.float64)
    L = g("hydro_turc_L0") + g("hydro_turc_L1") * T + g("hydro_turc_L3") * T ** 3
    L = np.maximum(L, 0.0)                    # the cubic goes negative below about -9 C: no evaporating power
    P = np.maximum(precip_mm.astype(np.float64), 0.0)
    with np.errstate(divide="ignore", invalid="ignore"):
        ratio = np.where(L > 0, P / np.where(L > 0, L, 1.0), np.inf)
        E = np.where(L > 0, P / np.sqrt(g("hydro_turc_c") + ratio ** 2), 0.0)
    E = np.minimum(E, P)                      # Turc's formula is invalid (E > P) when P/L < 0.316
    return E, L


def daylength_month_h(lat_deg):
    """Mean daylight hours for each month at a latitude (FAO-56 eq. 24, 25, 34), averaged over its days."""
    a, b = ledger.get("hydro_fao56_declination")
    phi = np.radians(lat_deg)
    J = np.arange(1, 366, dtype=np.float64)
    delta = a * np.sin(2.0 * np.pi * J / 365.0 - b)
    x = np.clip(-np.tan(phi) * np.tan(delta), -1.0, 1.0)      # clip handles polar day and polar night
    N = 24.0 / np.pi * np.arccos(x)
    edges = np.concatenate([[0], np.cumsum(MONTH_DAYS).astype(int)])
    return np.array([N[edges[m]:edges[m + 1]].mean() for m in range(12)])


def thornthwaite_pet(temp_month_c, lat_deg, monthly=False):
    """Thornthwaite (1948) potential evaporation, mm/yr, from 12 monthly mean temperatures (12, N, N).

    monthly=True returns the 12 monthly totals (12, N, N) in mm/month instead of the annual sum."""
    g = ledger.get
    Tm = np.asarray(temp_month_c, dtype=np.float64)
    Tp = np.maximum(Tm, 0.0)
    I = ((Tp / 5.0) ** g("hydro_thw_heat_exp")).sum(axis=0)
    a = g("hydro_thw_a3") * I ** 3 + g("hydro_thw_a2") * I ** 2 + g("hydro_thw_a1") * I + g("hydro_thw_a0")
    Nh = daylength_month_h(lat_deg)
    hot = g("hydro_thw_hot_c")
    h0, h1, h2 = g("hydro_thw_hot_coef")
    Is = np.where(I > 0, I, 1.0)
    pet = np.zeros(Tm.shape[1:], dtype=np.float64)
    months = np.zeros(Tm.shape, dtype=np.float32) if monthly else None
    for m in range(12):
        T = Tm[m]
        base = g("hydro_thw_base_mm") * (10.0 * np.maximum(T, 0.0) / Is) ** a
        base = np.where(T >= hot, h0 + h1 * T + h2 * T ** 2, base)
        base = np.where((T <= 0.0) | (I <= 0), 0.0, base)
        pm = base * (Nh[m] / 12.0) * (MONTH_DAYS[m] / 30.0)
        pet += pm
        if monthly:
            months[m] = pm
    return months if monthly else pet


def low_flow_runoff(precip_month_mm, pet_month_mm, runoff_mm):
    """Driest-month water yield per cell, mm/month, from the monthly balance and a baseflow store.

    Each month's direct yield is max(P - PET, 0), rescaled so the year adds up to the annual Budyko runoff
    (the annual balance stays the one already used for discharge). The yield feeds a linear groundwater
    store that drains with the sourced recession constant (Beck et al. 2013), run round the year until it
    repeats, so a wet season keeps streams running some way into the dry one. Returns the smallest monthly
    outflow (12, N, N stays internal)."""
    P = np.asarray(precip_month_mm, np.float64)
    E = np.asarray(pet_month_mm, np.float64)
    direct = np.maximum(P - E, 0.0)
    tot = direct.sum(axis=0)
    # where every month is in deficit (dry country) the annual Budyko runoff still exists: storms run off
    # before they can evaporate, so the yield follows the rain through the year instead
    dry = tot <= 0
    if dry.any():
        ptot = P.sum(axis=0)
        direct = np.where(dry[None], P * np.where(ptot > 0, 1.0 / np.where(ptot > 0, ptot, 1.0), 0.0)[None], direct)
        tot = np.where(dry, 1.0, tot)
    scale = np.where(tot > 0, np.asarray(runoff_mm, np.float64) / np.where(tot > 0, tot, 1.0), 0.0)
    direct *= scale[None]
    k_day = ledger.get("hydro_baseflow_recession_days")
    store = np.zeros(tot.shape, np.float64)
    out = np.zeros(direct.shape, np.float64)
    for cycle in range(int(ledger.get("hydro_baseflow_spinup_years")) + 1):
        for m in range(12):
            f = 1.0 - math.exp(-MONTH_DAYS[m] / k_day)
            store += direct[m]
            out[m] = store * f
            store -= out[m]
    return out.min(axis=0).astype(np.float32)


def budyko_aet(precip_mm, pet_mm):
    """Budyko (1974) curve: actual evaporation from P and PET, no fitted parameter."""
    P = np.maximum(precip_mm.astype(np.float64), 0.0)
    with np.errstate(divide="ignore", invalid="ignore", over="ignore"):
        phi = np.where(P > 0, pet_mm / np.where(P > 0, P, 1.0), np.inf)
        inv = np.where(phi > 0, 1.0 / np.where(phi > 0, phi, 1.0), np.inf)
        frac = np.sqrt(np.where(phi > 0, phi * np.tanh(inv) * (1.0 - np.exp(-phi)), 0.0))
    E = np.where(np.isfinite(phi), frac * P, 0.0)
    return np.minimum(np.minimum(E, P), pet_mm)


# ======================================================================================== numba core
@njit(cache=True)
def _heap_push(keys, seqs, vals, size, k, s, v):
    i = size
    keys[i] = k
    seqs[i] = s
    vals[i] = v
    while i > 0:
        p = (i - 1) >> 1
        if keys[p] < keys[i] or (keys[p] == keys[i] and seqs[p] < seqs[i]):
            break
        keys[p], keys[i] = keys[i], keys[p]
        seqs[p], seqs[i] = seqs[i], seqs[p]
        vals[p], vals[i] = vals[i], vals[p]
        i = p
    return size + 1


@njit(cache=True)
def _heap_pop(keys, seqs, vals, size):
    v = vals[0]
    size -= 1
    keys[0] = keys[size]
    seqs[0] = seqs[size]
    vals[0] = vals[size]
    i = 0
    while True:
        l = 2 * i + 1
        if l >= size:
            break
        m = l
        r = l + 1
        if r < size and (keys[r] < keys[l] or (keys[r] == keys[l] and seqs[r] < seqs[l])):
            m = r
        if keys[i] < keys[m] or (keys[i] == keys[m] and seqs[i] < seqs[m]):
            break
        keys[m], keys[i] = keys[i], keys[m]
        seqs[m], seqs[i] = seqs[i], seqs[m]
        vals[m], vals[i] = vals[i], vals[m]
        i = m
    return v, size


@njit(cache=True)
def _priority_flood(h, ocean, n):
    """Barnes et al. 2014 Priority-Flood (improved, with a FIFO pit queue). Seeds: map edge and sea.

    Returns filled surface, flood parent (the cell each cell was reached from; -1 for seeds), the pop order
    and each cell's rank in it. Filled values never decrease along the pop order, so a receiver that was
    popped earlier is always a valid downstream cell (no loops).
    """
    tot = n * n
    filled = np.empty(tot, np.float32)
    parent = np.full(tot, -1, np.int32)
    closed = np.zeros(tot, np.bool_)
    order = np.empty(tot, np.int32)
    rank = np.empty(tot, np.int32)
    keys = np.empty(tot, np.float32)
    seqs = np.empty(tot, np.int32)
    vals = np.empty(tot, np.int32)
    pit = np.empty(tot, np.int32)
    size = 0
    seq = 0
    for i in range(tot):
        r = i // n
        c = i - r * n
        if ocean[i] or r == 0 or c == 0 or r == n - 1 or c == n - 1:
            filled[i] = 0.0 if ocean[i] else h[i]
            closed[i] = True
            size = _heap_push(keys, seqs, vals, size, filled[i], seq, i)
            seq += 1
    ph = 0
    pt = 0
    rk = 0
    while size > 0 or ph < pt:
        if ph < pt:
            c0 = pit[ph]
            ph += 1
        else:
            c0, size = _heap_pop(keys, seqs, vals, size)
        order[rk] = c0
        rank[c0] = rk
        rk += 1
        r0 = c0 // n
        cc0 = c0 - r0 * n
        for k in range(8):
            rr = r0 + _DR[k]
            cc = cc0 + _DC[k]
            if rr < 0 or cc < 0 or rr >= n or cc >= n:
                continue
            j = rr * n + cc
            if closed[j]:
                continue
            closed[j] = True
            parent[j] = c0
            if h[j] <= filled[c0]:
                filled[j] = filled[c0]
                pit[pt] = j
                pt += 1
            else:
                filled[j] = h[j]
                size = _heap_push(keys, seqs, vals, size, filled[j], seq, j)
                seq += 1
    return filled, parent, order, rank


@njit(cache=True)
def _receivers_pass1(filled, parent, rank, lake_lab, lake_outlet, n, cell_m):
    """Steepest descent on the filled surface among neighbours already flooded; flats follow the flood tree;
    every lake cell drains to its lake's outlet, and the outlet to the spill cell."""
    tot = n * n
    rec = np.full(tot, -1, np.int32)
    for i in range(tot):
        if parent[i] < 0:
            continue                                   # edge or sea seed
        L = lake_lab[i]
        if L >= 0:
            o = lake_outlet[L]
            rec[i] = parent[i] if i == o else o
            continue
        r0 = i // n
        c0 = i - r0 * n
        best = 0.0
        bj = -1
        for k in range(8):
            rr = r0 + _DR[k]
            cc = c0 + _DC[k]
            if rr < 0 or cc < 0 or rr >= n or cc >= n:
                continue
            j = rr * n + cc
            if rank[j] >= rank[i]:
                continue
            drop = (filled[i] - filled[j]) / (_DL[k] * cell_m)
            if drop > best:
                best = drop
                bj = j
        rec[i] = bj if bj >= 0 else parent[i]
    return rec


@njit(cache=True)
def _accumulate_pass1(order, rec, own, lake_lab, lake_outlet_flag):
    """Sum flow downstream in reverse flood order. At a lake outlet a negative total (evaporation beats
    inflow) marks the lake closed; nothing leaves it. Returns the flow arriving at each outlet."""
    tot = order.shape[0]
    acc = own.astype(np.float64)
    out_total = np.zeros(lake_outlet_flag.shape[0], np.float64)
    for k in range(tot - 1, -1, -1):
        i = order[k]
        a = acc[i]
        L = lake_lab[i]
        if L >= 0 and lake_outlet_flag[L] == i:
            out_total[L] = a
            if a < 0.0:
                a = 0.0
        j = rec[i]
        if j >= 0:
            acc[j] += a
    return out_total


@njit(cache=True)
def _shrink_closed_lakes(h, lake_lab, closed_flag, budget, cost, n, cell_m):
    """Grow each closed lake from its lowest cell like rising water (local flood) until evaporation from the
    lake equals the water reaching it. budget[L] = inflow from outside + runoff of the whole dry basin;
    cost[i] = extra loss when cell i turns from land into lake (open-water minus land evaporation, as flow).

    Returns: wet mask, lake level, basin-bottom cell, local flood rank and local parent for every basin cell.
    """
    tot = n * n
    nl = closed_flag.shape[0]
    bottom = np.full(nl, -1, np.int32)
    for i in range(tot):
        L = lake_lab[i]
        if L >= 0 and closed_flag[L]:
            b = bottom[L]
            if b < 0 or h[i] < h[b] or (h[i] == h[b] and i < b):
                bottom[L] = i
    keys = np.empty(tot, np.float32)
    seqs = np.empty(tot, np.int32)
    vals = np.empty(tot, np.int32)
    seen = np.zeros(tot, np.bool_)
    lrank = np.full(tot, -1, np.int32)
    lpar = np.full(tot, -1, np.int32)
    wet = np.zeros(tot, np.bool_)
    level = np.full(nl, np.nan, np.float64)
    f = budget.copy()
    done = np.zeros(nl, np.bool_)
    nwet = np.zeros(nl, np.int64)
    size = 0
    seq = 0
    for L in range(nl):
        if closed_flag[L] and bottom[L] >= 0:
            b = bottom[L]
            seen[b] = True
            size = _heap_push(keys, seqs, vals, size, h[b], seq, b)
            seq += 1
            level[L] = h[b]                  # a playa keeps its bottom height as "level" (no water)
    rk = 0
    while size > 0:
        i, size = _heap_pop(keys, seqs, vals, size)
        L = lake_lab[i]
        lrank[i] = rk
        rk += 1
        if not done[L]:
            c = cost[i]
            if f[L] - c >= 0.0:
                f[L] -= c
                wet[i] = True
                nwet[L] += 1
                if h[i] > level[L]:
                    level[L] = h[i]
            else:
                # partial cell: raise the level by the share of this cell's loss the remaining water covers
                if nwet[L] > 0 and h[i] > level[L] and c > 0.0:
                    level[L] = level[L] + (h[i] - level[L]) * (f[L] / c)
                done[L] = True
        r0 = i // n
        c0 = i - r0 * n
        for k in range(8):
            rr = r0 + _DR[k]
            cc = c0 + _DC[k]
            if rr < 0 or cc < 0 or rr >= n or cc >= n:
                continue
            j = rr * n + cc
            if seen[j] or lake_lab[j] != L:
                continue
            seen[j] = True
            lpar[j] = i
            size = _heap_push(keys, seqs, vals, size, h[j], seq, j)
            seq += 1
    return wet, level, bottom, lrank, lpar


@njit(cache=True)
def _reroute_closed(h, rec, lake_lab, closed_flag, wet, bottom, lrank, lpar, n, cell_m):
    """Inside closed basins: water cells drain to the basin bottom (a sink); dry basin cells run steepest
    downhill on the real ground among cells nearer the bottom in the local flood, else along the local tree."""
    tot = n * n
    for i in range(tot):
        L = lake_lab[i]
        if L < 0 or not closed_flag[L]:
            continue
        b = bottom[L]
        if i == b:
            rec[i] = -1
            continue
        if wet[i]:
            rec[i] = b
            continue
        r0 = i // n
        c0 = i - r0 * n
        best = 0.0
        bj = -1
        for k in range(8):
            rr = r0 + _DR[k]
            cc = c0 + _DC[k]
            if rr < 0 or cc < 0 or rr >= n or cc >= n:
                continue
            j = rr * n + cc
            if lake_lab[j] != L or lrank[j] < 0 or lrank[j] >= lrank[i]:
                continue
            drop = (h[i] - h[j]) / (_DL[k] * cell_m)
            if drop > best:
                best = drop
                bj = j
        rec[i] = bj if bj >= 0 else lpar[i]
    return rec


@njit(cache=True)
def _topo_accumulate(rec, own, area_own, clamp_at):
    """Kahn topological order (sources first) and flow accumulation. clamp_at[i] True: flow leaving i is
    floored at zero (lake outlets). area_own counts cells (int). Returns accumulated flow (float64), upstream
    cell count and the order."""
    tot = rec.shape[0]
    indeg = np.zeros(tot, np.int32)
    for i in range(tot):
        j = rec[i]
        if j >= 0:
            indeg[j] += 1
    order = np.empty(tot, np.int32)
    head = 0
    tail = 0
    for i in range(tot):
        if indeg[i] == 0:
            order[tail] = i
            tail += 1
    acc = own.astype(np.float64)
    area = area_own.astype(np.int32)
    while head < tail:
        i = order[head]
        head += 1
        j = rec[i]
        if j >= 0:
            a = acc[i]
            if clamp_at[i] and a < 0.0:
                a = 0.0
            acc[j] += a
            area[j] += area[i]
            indeg[j] -= 1
            if indeg[j] == 0:
                order[tail] = j
                tail += 1
    return acc, area, order[:tail]


@njit(cache=True)
def _strahler(order, rec, is_river):
    tot = rec.shape[0]
    so = np.zeros(tot, np.int16)
    mx = np.zeros(tot, np.int16)
    cnt = np.zeros(tot, np.int16)
    for k in range(order.shape[0]):
        i = order[k]
        if not is_river[i]:
            continue
        if mx[i] == 0:
            so[i] = 1
        elif cnt[i] >= 2:
            so[i] = mx[i] + 1
        else:
            so[i] = mx[i]
        j = rec[i]
        if j >= 0 and is_river[j]:
            if so[i] > mx[j]:
                mx[j] = so[i]
                cnt[j] = 1
            elif so[i] == mx[j]:
                cnt[j] += 1
    return so


@njit(cache=True)
def _trace_reaches(order, rec, is_river, n):
    """Cut the river network into reaches. Returns flat cell list, offsets, and for each reach the cell it
    flows into (-1 if none) so the line can end on the next river, lake or sea."""
    tot = rec.shape[0]
    nup = np.zeros(tot, np.int8)
    nriv = 0
    for i in range(tot):
        if is_river[i]:
            nriv += 1
            j = rec[i]
            if j >= 0 and is_river[j] and nup[j] < 2:
                nup[j] += 1
    cells = np.empty(nriv, np.int32)
    offs = np.empty(nriv + 1, np.int64)
    endc = np.empty(nriv, np.int32)
    m = 0
    nr = 0
    offs[0] = 0
    for k in range(order.shape[0]):
        s = order[k]
        if not is_river[s] or nup[s] == 1:
            continue
        i = s
        while True:
            cells[m] = i
            m += 1
            j = rec[i]
            if j < 0 or not is_river[j]:
                endc[nr] = j
                break
            if nup[j] != 1:                      # confluence: the downstream reach starts there
                endc[nr] = j
                break
            i = j
        nr += 1
        offs[nr] = m
    return cells[:m], offs[:nr + 1], endc[:nr]


@njit(cache=True)
def _thalweg_xz(cells, rec, h, n, cell_m, half_m):
    """Sub-cell position of the channel in each river cell. Across the flow direction, a parabola through the
    three ground heights puts the valley bottom at t = (hA - hB) / (2 (hA - 2 hc + hB)) neighbour spacings
    from the cell centre (only where the cross-section is valley-shaped; clipped to half a spacing)."""
    tot = n * n
    px = np.zeros(tot, np.float32)
    pz = np.zeros(tot, np.float32)
    for p in range(cells.shape[0]):
        i = cells[p]
        r0 = i // n
        c0 = i - r0 * n
        x = (c0 + 0.5) * cell_m - half_m
        z = (r0 + 0.5) * cell_m - half_m
        j = rec[i]
        if j >= 0:
            rj = j // n
            cj = j - rj * n
            dr = rj - r0
            dc = cj - c0
            if abs(dr) <= 1 and abs(dc) <= 1:
                pr = -dc                       # perpendicular step (rows, cols)
                pc = dr
                ra = r0 + pr
                ca = c0 + pc
                rb = r0 - pr
                cb = c0 - pc
                if 0 <= ra < n and 0 <= ca < n and 0 <= rb < n and 0 <= cb < n:
                    hA = h[ra * n + ca]
                    hB = h[rb * n + cb]
                    den = hA - 2.0 * h[i] + hB
                    if den > 0.0:
                        t = 0.5 * (hA - hB) / den
                        if t > 0.5:
                            t = 0.5
                        if t < -0.5:
                            t = -0.5
                        x += t * pc * cell_m
                        z += t * pr * cell_m
        px[i] = x
        pz[i] = z
    return px, pz


@njit(cache=True)
def _lake_paths(wet, lake_lab, closed_flag, outlet, depth, dfloor, n, cell_m):
    """Deepest route to the outlet for every cell of every lake that has one.

    One Dijkstra search grown from all outlets at once over the wet cells, never leaving a lake. The cost of
    a step is its length divided by (mean depth of the two cells + the lake's own channel depth dfloor), so
    the route hugs the deep water and a bed no deeper than the river channel is treated as plain channel.
    Returns pred: the next cell towards the outlet (-1 at the outlet and off the lakes).
    """
    tot = n * n
    nwet = 0
    for i in range(tot):
        if wet[i] and not closed_flag[lake_lab[i]]:
            nwet += 1
    cap = 8 * nwet + 1
    keys = np.empty(cap, np.float32)
    seqs = np.empty(cap, np.int32)
    vals = np.empty(cap, np.int32)
    dist = np.full(tot, np.inf, np.float64)
    pred = np.full(tot, -1, np.int32)
    done = np.zeros(tot, np.bool_)
    size = 0
    seq = 0
    for L in range(outlet.shape[0]):
        o = outlet[L]
        if o >= 0 and not closed_flag[L] and wet[o]:
            dist[o] = 0.0
            size = _heap_push(keys, seqs, vals, size, np.float32(0.0), seq, o)
            seq += 1
    while size > 0:
        i, size = _heap_pop(keys, seqs, vals, size)
        if done[i]:
            continue
        done[i] = True
        L = lake_lab[i]
        r0 = i // n
        c0 = i - r0 * n
        for k in range(8):
            rr = r0 + _DR[k]
            cc = c0 + _DC[k]
            if rr < 0 or cc < 0 or rr >= n or cc >= n:
                continue
            j = rr * n + cc
            if done[j] or not wet[j] or lake_lab[j] != L:
                continue
            c = dist[i] + _DL[k] * cell_m / (0.5 * (depth[i] + depth[j]) + dfloor[L])
            if c < dist[j]:
                dist[j] = c
                pred[j] = i
                size = _heap_push(keys, seqs, vals, size, np.float32(c), seq, j)
                seq += 1
    return pred


@njit(cache=True)
def _walk_crossing(e, pred, lake_lab, outlet, rec, wet, closed_cell, is_river, is_start, px, pz, q,
                   n, cell_m, half_m, fill, xs, zs, qs, fs, v, ncross):
    """Follow the lake crossing from inlet cell e: lake cells along the deepest route to the outlet, on
    through any lake the outlet pours straight into, then the first vertex of the reach that leaves. With
    fill False only counts. Returns (new vertex count, end kind: 0 river, 1 lake)."""
    i = e
    kind = 1
    crossed = 0
    while True:
        if fill:
            r0 = i // n
            c0 = i - r0 * n
            xs[v] = (c0 + 0.5) * cell_m - half_m
            zs[v] = (r0 + 0.5) * cell_m - half_m
            qs[v] = q[i]
            fs[v] = 1.0
        v += 1
        L = lake_lab[i]
        if i == outlet[L]:
            crossed += 1
            if fill:
                ncross[L] += 1
            s = rec[i]
            if s < 0:
                break
            if wet[s] and not closed_cell[s]:
                i = s                                  # the outlet pours straight into the next lake
                continue
            if is_river[s]:
                if fill:
                    if is_start[s]:                    # the leaving reach starts on the shore midpoint
                        r0 = i // n
                        c0 = i - r0 * n
                        xs[v] = 0.5 * (px[s] + (c0 + 0.5) * cell_m - half_m)
                        zs[v] = 0.5 * (pz[s] + (r0 + 0.5) * cell_m - half_m)
                    else:                              # s is mid-reach: end on its own vertex
                        xs[v] = px[s]
                        zs[v] = pz[s]
                    qs[v] = q[s]
                    fs[v] = 0.0
                v += 1
                kind = 0
            break
        i = pred[i]
        if i < 0:
            break
    return v, kind, crossed


@njit(cache=True)
def _build_vertices(cells, offs, endc, from_lake, px, pz, q, n, cell_m, half_m, lake_wet, ocean_m,
                    pred, lake_lab, outlet, rec, closed_cell, is_river, nlakes):
    """Vertex list per reach. A reach leaving a lake starts on the shore; a reach ending in the sea or a
    closed lake stops on the shore; a reach ending in a lake with an outlet crosses the lake and ends on the
    reach that leaves it; a reach ending in a river ends exactly on that river's vertex; a reach leaving the
    map runs to the edge. Also returns per-vertex lake flags, the end kind per reach (0 river, 1 lake, 2 sea,
    3 edge, 4 closed lake), lakes crossed per reach and crossings per lake."""
    nr = offs.shape[0] - 1
    tot = n * n
    is_start = np.zeros(tot, np.bool_)
    for rI in range(nr):
        is_start[cells[offs[rI]]] = True
    dummy = np.empty(1, np.float64)
    ncross = np.zeros(nlakes, np.int32)
    extra = 0
    for rI in range(nr):
        e = endc[rI]
        if e >= 0 and lake_wet[e] and not closed_cell[e]:
            cnt, _, _ = _walk_crossing(e, pred, lake_lab, outlet, rec, lake_wet, closed_cell, is_river,
                                    is_start, px, pz, q, n, cell_m, half_m, False, dummy, dummy, dummy, dummy,
                                    0, ncross)
            extra += cnt
    tot_v = cells.shape[0] + 2 * nr + extra
    xs = np.empty(tot_v, np.float64)
    zs = np.empty(tot_v, np.float64)
    qs = np.empty(tot_v, np.float64)
    fs = np.zeros(tot_v, np.float64)
    voff = np.empty(nr + 1, np.int64)
    ekind = np.empty(nr, np.int8)
    ncrossed = np.zeros(nr, np.int32)
    voff[0] = 0
    v = 0
    for rI in range(nr):
        s = cells[offs[rI]]
        lk = from_lake[s]
        if lk >= 0:
            rl = lk // n
            cl = lk - rl * n
            xs[v] = 0.5 * (px[s] + (cl + 0.5) * cell_m - half_m)
            zs[v] = 0.5 * (pz[s] + (rl + 0.5) * cell_m - half_m)
            qs[v] = q[s]
            v += 1
        for p in range(offs[rI], offs[rI + 1]):
            i = cells[p]
            xs[v] = px[i]
            zs[v] = pz[i]
            qs[v] = q[i]
            v += 1
        e = endc[rI]
        last = cells[offs[rI + 1] - 1]
        if e >= 0:
            re = e // n
            ce = e - re * n
            if lake_wet[e] or ocean_m[e]:
                xs[v] = 0.5 * ((ce + 0.5) * cell_m - half_m + px[last])
                zs[v] = 0.5 * ((re + 0.5) * cell_m - half_m + pz[last])
                qs[v] = q[last]
                v += 1
                if ocean_m[e]:
                    ekind[rI] = 2
                elif closed_cell[e]:
                    ekind[rI] = 4
                else:
                    v, kd, nc = _walk_crossing(e, pred, lake_lab, outlet, rec, lake_wet, closed_cell, is_river,
                                               is_start, px, pz, q, n, cell_m, half_m, True, xs, zs, qs, fs,
                                               v, ncross)
                    ekind[rI] = kd
                    ncrossed[rI] = nc
            else:
                xs[v] = px[e]
                zs[v] = pz[e]
                qs[v] = q[last]
                v += 1
                ekind[rI] = 0
        else:
            ekind[rI] = 4 if closed_cell[last] else 3
            lr = last // n
            lc = last - lr * n
            ex = 0.0
            ez = 0.0
            if lc == 0:
                ex = -0.5
            elif lc == n - 1:
                ex = 0.5
            if lr == 0:
                ez = -0.5
            elif lr == n - 1:
                ez = 0.5
            if ex != 0.0 or ez != 0.0:
                xs[v] = (lc + 0.5 + ex) * cell_m - half_m
                zs[v] = (lr + 0.5 + ez) * cell_m - half_m
                qs[v] = q[last]
                v += 1
        voff[rI + 1] = v
    return xs[:v], zs[:v], qs[:v], fs[:v], voff, ekind, ncrossed, ncross


@njit(cache=True)
def _chaikin(xs, zs, qs, fs, voff, passes):
    """Corner cutting with fixed end points; the flow value and the lake flag are carried with the same
    weights (a flag of 0.5 or more after rounding means the vertex is on a lake crossing)."""
    for _ in range(passes):
        nr = voff.shape[0] - 1
        nv = 0
        for rI in range(nr):
            k = voff[rI + 1] - voff[rI]
            nv += (2 * (k - 1) if k > 2 else k)
        nx = np.empty(nv, np.float64)
        nz = np.empty(nv, np.float64)
        nq = np.empty(nv, np.float64)
        nf = np.empty(nv, np.float64)
        no = np.empty(nr + 1, np.int64)
        no[0] = 0
        w = 0
        for rI in range(nr):
            a = voff[rI]
            b = voff[rI + 1]
            k = b - a
            if k <= 2:
                for p in range(a, b):
                    nx[w] = xs[p]
                    nz[w] = zs[p]
                    nq[w] = qs[p]
                    nf[w] = fs[p]
                    w += 1
            else:
                nx[w] = xs[a]
                nz[w] = zs[a]
                nq[w] = qs[a]
                nf[w] = fs[a]
                w += 1
                for p in range(a, b - 1):
                    if p > a:
                        nx[w] = 0.75 * xs[p] + 0.25 * xs[p + 1]
                        nz[w] = 0.75 * zs[p] + 0.25 * zs[p + 1]
                        nq[w] = 0.75 * qs[p] + 0.25 * qs[p + 1]
                        nf[w] = 0.75 * fs[p] + 0.25 * fs[p + 1]
                        w += 1
                    if p < b - 2:
                        nx[w] = 0.25 * xs[p] + 0.75 * xs[p + 1]
                        nz[w] = 0.25 * zs[p] + 0.75 * zs[p + 1]
                        nq[w] = 0.25 * qs[p] + 0.75 * qs[p + 1]
                        nf[w] = 0.25 * fs[p] + 0.75 * fs[p + 1]
                        w += 1
                nx[w] = xs[b - 1]
                nz[w] = zs[b - 1]
                nq[w] = qs[b - 1]
                nf[w] = fs[b - 1]
                w += 1
            no[rI + 1] = w
        xs = nx[:w]
        zs = nz[:w]
        qs = nq[:w]
        fs = nf[:w]
        voff = no
    return xs, zs, qs, fs, voff


@njit(cache=True)
def _rasterize_rivers(xs, zs, ws, voff, n, cell_m, half_m):
    """Water area per cell from the river lines. A segment narrower than a cell adds width x length to the
    cell holding its midpoint; a wider one covers every cell whose centre lies within half a width of it
    (with a one-cell soft edge), taking the larger share where segments overlap."""
    area = np.zeros(n * n, np.float32)
    cover = np.zeros(n * n, np.float32)
    nr = voff.shape[0] - 1
    for rI in range(nr):
        for p in range(voff[rI], voff[rI + 1] - 1):
            x0 = xs[p]
            z0 = zs[p]
            x1 = xs[p + 1]
            z1 = zs[p + 1]
            w = 0.5 * (ws[p] + ws[p + 1])
            dx = x1 - x0
            dz = z1 - z0
            seg = np.sqrt(dx * dx + dz * dz)
            if seg <= 0.0:
                continue
            if w <= cell_m:
                cx = int(np.floor((0.5 * (x0 + x1) + half_m) / cell_m))
                cz = int(np.floor((0.5 * (z0 + z1) + half_m) / cell_m))
                if 0 <= cx < n and 0 <= cz < n:
                    area[cz * n + cx] += w * seg
            else:
                hw = 0.5 * w
                xmin = min(x0, x1) - hw - cell_m
                xmax = max(x0, x1) + hw + cell_m
                zmin = min(z0, z1) - hw - cell_m
                zmax = max(z0, z1) + hw + cell_m
                c_lo = max(0, int(np.floor((xmin + half_m) / cell_m)))
                c_hi = min(n - 1, int(np.floor((xmax + half_m) / cell_m)))
                r_lo = max(0, int(np.floor((zmin + half_m) / cell_m)))
                r_hi = min(n - 1, int(np.floor((zmax + half_m) / cell_m)))
                for rr in range(r_lo, r_hi + 1):
                    pz = (rr + 0.5) * cell_m - half_m
                    for cc in range(c_lo, c_hi + 1):
                        px = (cc + 0.5) * cell_m - half_m
                        t = ((px - x0) * dx + (pz - z0) * dz) / (seg * seg)
                        if t < 0.0:
                            t = 0.0
                        elif t > 1.0:
                            t = 1.0
                        ex = x0 + t * dx - px
                        ez = z0 + t * dz - pz
                        d = np.sqrt(ex * ex + ez * ez)
                        f = (hw - d) / cell_m + 0.5
                        if f > 1.0:
                            f = 1.0
                        if f > cover[rr * n + cc]:
                            cover[rr * n + cc] = f
    out = np.empty(n * n, np.float32)
    ca = cell_m * cell_m
    for i in range(n * n):
        a = area[i] / ca
        out[i] = a if a > cover[i] else cover[i]
        if out[i] > 1.0:
            out[i] = 1.0
    return out


# ======================================================================================== helpers
def hydraulic_geometry(q_m3s):
    """Downstream hydraulic geometry: width = a Q^b, depth = c Q^f (Moody & Troutman 2002 global fit, Leopold
    & Maddock 1953 form); mean velocity from continuity v = Q / (w d)."""
    g = ledger.get
    q = np.maximum(np.asarray(q_m3s, dtype=np.float64), 0.0)
    w = g("hydro_hg_width_a") * q ** g("hydro_hg_width_b")
    d = g("hydro_hg_depth_c") * q ** g("hydro_hg_depth_f")
    with np.errstate(divide="ignore", invalid="ignore"):
        v = np.where(w * d > 0, q / np.where(w * d > 0, w * d, 1.0), 0.0)
    return w, d, v


def river_migration_rate_m_yr(width_m, vegetated_banks):
    """Design 31 decade tick: outward bend migration (Greenberg & Ganti 2024). Provided for the living map;
    not applied in S2."""
    a, b = ledger.get("hydro_migr_veg") if vegetated_banks else ledger.get("hydro_migr_bare")
    return a * np.asarray(width_m, dtype=np.float64) ** b


def migrate_rivers(hydro: Hydro, years: float, vegetated_banks=None) -> Hydro:
    """Hook for slow meander migration (design 31, 3.7). Switched off in S2 by the ledger flag
    `hydro_migration_enabled`; returns the input unchanged. Avulsion is never applied (`hydro_avulsion_enabled`,
    decision E4). The future version moves each reach's vertices outward at river_migration_rate_m_yr along the
    local bend normal, cuts off loops closer than one width into oxbow lakes, and re-rasterises water_frac."""
    if not ledger.get("hydro_migration_enabled"):
        return hydro
    raise NotImplementedError("meander migration is designed (design 31) but not built in S2")


def _ocean_mask(height):
    """Sea: cells below sea level that connect to the map edge (8-connected)."""
    below = height < 0.0
    if not below.any():
        return np.zeros_like(below)
    lab, nlab = ndimage.label(below, structure=np.ones((3, 3), bool))
    edge = np.unique(np.concatenate([lab[0], lab[-1], lab[:, 0], lab[:, -1]]))
    edge = edge[edge > 0]
    return np.isin(lab, edge)


# ======================================================================================== main entry
def make_hydro(spec: WorldSpec, height, precip_mm, temp_mean_c, temp_month_c=None, lat_deg=None,
               precip_month_mm=None) -> Hydro:
    """Build lakes, flow, discharge, river lines and water distances for one world.

    height: (N, N) m above sea level. precip_mm: (N, N) annual precipitation. temp_mean_c: (N, N) annual mean
    air temperature. Optional temp_month_c (12, N, N) with lat_deg switches evaporation from Turc (annual) to
    Thornthwaite + Budyko (monthly), which captures seasonality. Optional precip_month_mm (12, N, N) adds
    the dry-season flow (q_low_m3s) and the perennial flag on every reach.
    """
    import time
    t0 = time.perf_counter()
    tm = {}
    n = spec.N
    tot = n * n
    cell = float(spec.cell_m)
    ca = cell * cell
    half = spec.half_m
    hgt = np.ascontiguousarray(height, dtype=np.float32)
    assert hgt.shape == (n, n), (hgt.shape, n)
    hf = hgt.ravel()
    P = np.ascontiguousarray(precip_mm, dtype=np.float32)

    # ---- 1. water balance (mm/yr), then as flow per cell (m3/s)
    pet_month = None
    if temp_month_c is not None and lat_deg is not None:
        pet_month = thornthwaite_pet(temp_month_c, lat_deg, monthly=True)
        pet = pet_month.sum(axis=0)
        aet = budyko_aet(P, pet)
        method = "Thornthwaite PET + Budyko curve"
    else:
        aet, pet = turc_annual(P, np.asarray(temp_mean_c))
        method = "Turc 1954 (annual)"
    pet = pet.astype(np.float32).ravel()
    aet = aet.astype(np.float32).ravel()
    Pf = P.ravel()
    to_flow = ca / 1000.0 / SECONDS_PER_YEAR                      # mm/yr over one cell -> m3/s
    land_q = ((Pf - aet) * to_flow).astype(np.float32)            # >= 0
    lake_q = ((Pf - pet) * to_flow).astype(np.float32)            # open water, may be < 0
    low_q = None
    if pet_month is not None and precip_month_mm is not None:
        low_mm = low_flow_runoff(precip_month_mm, pet_month, (Pf - aet).reshape(n, n))
        low_q = (low_mm.ravel() * (ca / 1000.0 / SECONDS_PER_MONTH)).astype(np.float32)   # driest month, m3/s
    tm["water_balance"] = time.perf_counter() - t0

    # ---- 2. depression filling
    t1 = time.perf_counter()
    ocean = _ocean_mask(hgt)
    oc = ocean.ravel()
    filled, parent, order, rank = _priority_flood(hf, oc, n)
    # Basins are where the filled surface stands above the ground. The sea is seeded at level 0 so its cells
    # also satisfy that; they are the sea, not lakes, and are kept out of the lake records.
    lab, nl = ndimage.label(((filled > hf) & ~oc).reshape(n, n), structure=np.ones((3, 3), bool))
    lake_lab = (lab.ravel() - 1).astype(np.int32)                 # basin index, -1 = not in a basin
    del lab
    in_basin = lake_lab >= 0
    bidx = np.nonzero(in_basin)[0].astype(np.int32)
    blab = lake_lab[bidx]
    tm["fill"] = time.perf_counter() - t1

    # ---- 3. routing (pass 1: every basin full to its spill level)
    t1 = time.perf_counter()
    outlet = np.full(nl, -1, np.int32)
    if nl:
        srt = np.lexsort((rank[bidx], blab))
        first = np.ones(srt.shape[0], bool)
        first[1:] = blab[srt][1:] != blab[srt][:-1]
        outlet[blab[srt][first]] = bidx[srt][first]
        del srt, first
    rec = _receivers_pass1(filled, parent, rank, lake_lab, outlet, n, cell)
    del parent, rank
    own = np.where(in_basin, lake_q, land_q)
    out_total = _accumulate_pass1(order, rec, own, lake_lab, outlet)
    del order
    closed = out_total < 0.0
    tm["route"] = time.perf_counter() - t1

    # ---- 4. closed lakes: shrink to evaporation balance (Langbein 1961)
    t1 = time.perf_counter()
    sum_lake = np.bincount(blab, weights=lake_q[bidx], minlength=nl)
    sum_land = np.bincount(blab, weights=land_q[bidx], minlength=nl)
    inflow_ext = out_total - sum_lake                             # water reaching each basin from outside
    budget = inflow_ext + sum_land
    cost = land_q - lake_q                                        # >= 0: open water loses more than land
    wet_c, level_c, bottom, lrank, lpar = _shrink_closed_lakes(hf, lake_lab, closed, budget, cost, n, cell)
    rec = _reroute_closed(hf, rec, lake_lab, closed, wet_c, bottom, lrank, lpar, n, cell)
    del lrank, lpar, cost
    closed_cell = np.zeros(tot, bool)
    closed_cell[bidx] = closed[blab]
    wet = np.where(closed_cell, wet_c, in_basin)
    del wet_c
    tm["closed_lakes"] = time.perf_counter() - t1

    # ---- 5. discharge (pass 2 with the final lakes)
    t1 = time.perf_counter()
    np.copyto(own, np.where(wet, lake_q, land_q))
    clamp = np.zeros(tot, bool)
    clamp[outlet[outlet >= 0]] = True
    clamp[bottom[bottom >= 0]] = True
    acc, ncell_up, topo = _topo_accumulate(rec, own, np.ones(tot, np.int8), clamp)
    q = np.maximum(acc, 0.0).astype(np.float32)
    # dry-season flow: the driest month's yield routed the same way (lake cells lose the driest month's
    # share of their evaporation deficit), so a river fed by wet uplands stays perennial through dry country
    q_low = None
    if low_q is not None:
        lake_low = np.minimum(lake_q, 0.0) / 12.0 + np.maximum(low_q, 0.0)
        np.copyto(own, np.where(wet, lake_low, low_q))
        acc_low, _, _ = _topo_accumulate(rec, own, np.ones(tot, np.int8), clamp)
        q_low = np.maximum(acc_low, 0.0).astype(np.float32)
        del acc_low
    del own, clamp
    outflow_at_outlet = np.where(outlet >= 0, acc[np.maximum(outlet, 0)], 0.0)
    del acc
    area_km2 = (ncell_up * (ca / M2_PER_KM2)).astype(np.float32)
    del ncell_up

    lakes = []
    lake_id = np.full(tot, -1, np.int32)
    depth = np.zeros(tot, np.float32)
    level_arr = np.zeros(nl)
    if nl:
        full_level = np.zeros(nl)
        full_level[blab] = filled[bidx]                           # basins are flat at their spill level
        level_arr = np.where(closed, level_c, full_level)
        widx = bidx[wet[bidx]]
        wlab = lake_lab[widx]
        lake_id[widx] = wlab
        depth[widx] = np.maximum(level_arr[wlab] - hf[widx], 0.0)
        ncell = np.bincount(wlab, minlength=nl)
        vol = np.bincount(wlab, weights=depth[widx], minlength=nl) * ca
        maxd = np.zeros(nl)
        np.maximum.at(maxd, wlab, depth[widx])
        evap = np.bincount(wlab, weights=pet[widx] * to_flow, minlength=nl)
        prec = np.bincount(wlab, weights=Pf[widx] * to_flow, minlength=nl)
        cx = np.bincount(wlab, weights=widx % n, minlength=nl)
        cz = np.bincount(wlab, weights=widx // n, minlength=nl)
        saline = bool(ledger.get("hydro_closed_lake_is_saline"))
        for L in range(nl):
            k = int(ncell[L])
            if k:
                cxz = ((cx[L] / k + 0.5) * cell - half, (cz[L] / k + 0.5) * cell - half)
            else:
                b = int(bottom[L])
                cxz = ((b % n + 0.5) * cell - half, (b // n + 0.5) * cell - half)
            if closed[L]:
                oxz, outflow = None, 0.0
                inflow = float(max(inflow_ext[L], 0.0))
            else:
                o = int(outlet[L])
                oxz = ((o % n + 0.5) * cell - half, (o // n + 0.5) * cell - half)
                outflow = float(max(outflow_at_outlet[L], 0.0))
                inflow = float(max(outflow - (prec[L] - evap[L]), 0.0))
            lakes.append(Lake(id=L, level_m=float(level_arr[L]), area_m2=float(k * ca), volume_m3=float(vol[L]),
                              max_depth_m=float(maxd[L]), n_cells=k, centroid_xz=cxz, outlet_xz=oxz,
                              terminal=bool(closed[L]), salty=bool(closed[L]) and saline,
                              playa=bool(closed[L] and k == 0), inflow_m3s=inflow, lake_evap_m3s=float(evap[L]),
                              lake_precip_m3s=float(prec[L]), outflow_m3s=outflow))
        outq = np.array([lk.outflow_m3s for lk in lakes], np.float32)
        q[widx] = outq[wlab]                                      # lake cells report the lake's outflow
    tm["discharge"] = time.perf_counter() - t1

    # ---- 6. rivers
    t1 = time.perf_counter()
    is_river = (~wet) & (~oc) & ((area_km2 >= ledger.get("hydro_river_min_area_km2"))
                                 | (q >= ledger.get("hydro_river_min_q_m3s")))
    so = _strahler(topo, rec, is_river)
    cells, offs, endc = _trace_reaches(topo, rec, is_river, n)
    del topo
    from_lake = np.full(tot, -1, np.int32)
    wi = np.nonzero(wet & (rec >= 0))[0]
    wi = wi[~wet[rec[wi]]]
    from_lake[rec[wi]] = wi
    px, pz = _thalweg_xz(cells, rec, hf, n, cell, half)
    # deepest route across every lake with an outlet, floored at the channel depth of the lake's outflow
    out_q = np.array([lk.outflow_m3s for lk in lakes], np.float64) if nl else np.zeros(0)
    _, dfloor, _ = hydraulic_geometry(out_q)
    pred = _lake_paths(wet, lake_lab, closed, outlet, depth, dfloor.astype(np.float64), n, cell)
    xs, zs, qs, fs, voff, ekind, ncrossed, ncross = _build_vertices(
        cells, offs, endc, from_lake, px, pz, q, n, cell, half, wet, oc,
        pred, lake_lab, outlet, rec, closed_cell, is_river, nl)
    del px, pz, from_lake, pred
    xs, zs, qs, fs, voff = _chaikin(xs, zs, qs, fs, voff, int(ledger.get("hydro_chaikin_passes")))
    ws, ds, vs = hydraulic_geometry(qs)
    kinds = ("river", "lake", "sea", "edge", "closed_lake")
    q_min_river = float(ledger.get("hydro_river_min_q_m3s"))
    river_lines = []
    for rI in range(voff.shape[0] - 1):
        a, b = voff[rI], voff[rI + 1]
        xz = np.stack([xs[a:b], zs[a:b]], axis=1).astype(np.float32)
        seg = float(np.sqrt((np.diff(xz.astype(np.float64), axis=0) ** 2).sum(axis=1)).sum())
        river_lines.append(RiverLine(xz=xz, discharge_m3s=qs[a:b].astype(np.float32),
                                     width_m=ws[a:b].astype(np.float32), depth_m=ds[a:b].astype(np.float32),
                                     velocity_ms=vs[a:b].astype(np.float32), order=int(so[cells[offs[rI]]]),
                                     ends_in=kinds[int(ekind[rI])], length_m=seg,
                                     in_lake=fs[a:b] >= 0.5, n_lakes_crossed=int(ncrossed[rI]),
                                     perennial=(True if q_low is None else
                                                bool(q_low[cells[offs[rI]]] >= q_min_river))))
    del so, fs
    # lake records: rivers drawn across, and lakes no bigger than the river's own channel
    if nl:
        wcell, dcell, _ = hydraulic_geometry(out_q)
        k_area = float(ledger.get("hydro_channel_widening_area_widths2"))
        for L, lk in enumerate(lakes):
            lk.n_crossings = int(ncross[L])
            lk.channel_widening = bool((not lk.terminal) and lk.n_cells > 0 and lk.outflow_m3s > 0.0 and
                                       (lk.area_m2 <= k_area * wcell[L] ** 2 or lk.max_depth_m <= dcell[L]))
    tm["rivers"] = time.perf_counter() - t1

    # ---- 7. water share and distances
    t1 = time.perf_counter()
    wf = _rasterize_rivers(xs, zs, ws, voff, n, cell, half)
    wf[wet | oc] = 1.0
    wf2 = wf.reshape(n, n)
    any_water = wf2 > 0
    salty = oc.copy()
    if nl:
        salty_lake = np.array([lk.salty for lk in lakes], bool)
        salty[widx] |= salty_lake[wlab]
    fresh = any_water & ~salty.reshape(n, n)
    del salty
    # With no water on the map at all, the nearest water is farther than anything on the map: the map
    # diagonal is used as that bound (a geometric limit, not a tuned value).
    far = float(np.hypot(n * cell, n * cell))
    dist_water = (ndimage.distance_transform_edt(~any_water, sampling=cell).astype(np.float32)
                  if any_water.any() else np.full((n, n), far, np.float32))
    dist_fresh = (ndimage.distance_transform_edt(~fresh, sampling=cell).astype(np.float32)
                  if fresh.any() else np.full((n, n), far, np.float32))
    tm["water_frac_dist"] = time.perf_counter() - t1

    # ---- outputs: D8 codes and sink kinds
    code = np.full(tot, -1, np.int8)
    ii = np.nonzero(rec >= 0)[0]
    dr = rec[ii] // n - ii // n
    dc = rec[ii] % n - ii % n
    adj = (np.abs(dr) <= 1) & (np.abs(dc) <= 1)
    table = np.full(9, -1, np.int8)
    for k in range(8):
        table[(_DR[k] + 1) * 3 + (_DC[k] + 1)] = k
    code[ii[adj]] = table[(dr[adj] + 1) * 3 + (dc[adj] + 1)]
    del ii, dr, dc, adj
    sink = np.zeros((n, n), np.int8)
    nos = (rec < 0).reshape(n, n)
    edge = np.zeros((n, n), bool)
    edge[0, :] = edge[-1, :] = edge[:, 0] = edge[:, -1] = True
    sink[nos & edge] = SINK_EDGE
    sink[nos & ocean] = SINK_SEA
    sink[nos & closed_cell.reshape(n, n)] = SINK_CLOSED_LAKE

    water_level = hf.copy()
    if nl:
        water_level[widx] = level_arr[wlab]
    water_level[oc] = np.maximum(hf[oc], 0.0)
    runoff = np.where(wet, Pf - pet, Pf - aet).astype(np.float32)
    tm["total"] = time.perf_counter() - t0

    r2 = lambda a: a.reshape(n, n)  # noqa: E731
    return Hydro(
        filled=r2(filled), water_level=r2(water_level), lake_depth=r2(depth), lake_id=r2(lake_id),
        basin_id=r2(lake_lab), ocean=ocean, flow_dir=r2(rec), flow_code=r2(code), sink_kind=sink,
        pet_mm=r2(pet), aet_mm=r2(aet), runoff_mm=r2(runoff), discharge_m3s=r2(q),
        q_low_m3s=None if q_low is None else r2(q_low), drainage_area_km2=r2(area_km2),
        river_cell=r2(is_river), river_lines=river_lines, lakes=lakes, water_frac=wf2, dist_water_m=dist_water,
        dist_fresh_m=dist_fresh, et_method=method, timings_s=tm)
