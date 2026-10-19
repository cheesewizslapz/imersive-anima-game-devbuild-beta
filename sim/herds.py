"""Big game as real moving herds (decision E1, route A, Oct 15).

Every big-game animal on the map (land groups big_grazer and browser) belongs to a herd. A herd has a
species, a position in metres, counts by class (calves, yearlings, adult females, adult males), body
condition (fat), fear, a remembered place where it was attacked, and a small memory of the best feeding
place it has found in each month of the year. Herds are stored as plain numpy arrays (one entry per herd),
so hundreds of thousands of herds stay fast.

The land and the herds:
  * Food grows on every feeding block (8 x 8 land cells, about 1 km square), month by month with the
    growing degree days. A block grows, per year, the food the land's sourced density of animals eats
    divided by the share of forage wild herbivores eat (herd.use_fraction), spread by the land's NPP.
  * A block gives up at most 1/30 of its standing food a day, shared by the mouths standing on it, so
    intake falls smoothly as ground is grazed down (herd.graze_down_days).

A herd's step (every herd.step_days days, staggered by herd id; the day after a hunter alarms it):
  1. Fear fades for the days since its last step.
  2. It looks in eight directions, alternately one day's walk and sqrt(days since last step) days' walk
     away (how far a day-by-day wander drifts), and along the way toward the place it remembers as best
     for this month (up to the full days' walk). It scores each by food per mouth (counting every herd
     already standing there), how much of that food a frightened herd can eat (fear costs feeding time,
     less under trees) and the place it was attacked, and walks to the best. A content herd (full fat,
     ate its fill, not afraid, no better place remembered for the month) stays without looking. Migration is never
     scripted.
  3. It eats the days since its last step from the block it stands on: its need, plus up to as much again
     to refill its fat. A herd that cannot eat its need burns fat; when the fat is gone, animals starve.
     That is the only density limit.
On the first day of each month: deaths by class at sourced survival rates, births in the birth season
(from adult females only, scaled by body condition, never above the species' r_max), and herds join or
split toward the sourced group sizes for the season.

People hunt herds through `near`, `meat_pd` and `strike` (see sim.py). A kill removes a real animal.
Every number is in sim_ledger.py. All randomness comes from the sim's own streams, one per purpose.
"""
import math

import numpy as np
from numba import njit, prange

import physics as ph
import sim_ledger as SL

YEAR = 365
MONTH_DAYS = np.array([31, 28, 31, 30, 31, 30, 31, 31, 30, 31, 30, 31])
MONTH_START = np.concatenate([[0], np.cumsum(MONTH_DAYS)[:-1]])
MONTH_OF_DAY = np.repeat(np.arange(12), MONTH_DAYS)
CLASSES = ("calves", "yearlings", "adult females", "adult males")
GROUPS = ("big_grazer", "browser")
KIND = {"big_grazer": "grazer", "browser": "browser"}


# ---------------------------------------------------------------------------------------- species table
def _births_for_r_max(r_max, surv, seasonal):
    """Calves per adult female per year that make a herd in full condition grow at exactly r_max.

    Runs the same monthly class model the herds use (deterministic expected numbers) and bisects on
    the birth number. Returns (births, class shares in each month of the year at the steady growth)."""
    target = math.exp(r_max)
    sm = np.array(surv, dtype=np.float64) ** (1.0 / 12.0)

    def run(b, years=60):
        n = np.array([0.0, 0.0, 50.0, 50.0])
        shares = np.zeros((12, 4))
        tot_prev = None
        lam = 1.0
        for y in range(years):
            for m in range(12):
                if seasonal:
                    if m == 0:
                        n[2] += n[1] / 2
                        n[3] += n[1] / 2
                        n[1] = n[0]
                        n[0] = n[2] * b
                else:
                    a1, a2 = n[0] / 12, n[1] / 12
                    n[0] -= a1
                    n[1] += a1 - a2
                    n[2] += a2 / 2
                    n[3] += a2 / 2
                    n[0] += n[2] * b / 12
                n *= sm
                if y == years - 1:
                    shares[m] = n / max(n.sum(), 1e-12)
            tot = n.sum()
            if tot_prev is not None:
                lam = tot / tot_prev
            tot_prev = tot
            n *= 100.0 / tot          # keep numbers in range; growth is read from the ratio
            tot_prev = 100.0
        return lam, shares

    lo, hi = 0.0, 6.0
    for _ in range(60):
        mid = (lo + hi) / 2
        if run(mid)[0] < target:
            lo = mid
        else:
            hi = mid
    b = (lo + hi) / 2
    return b, run(b)[1]


class Species:
    """Per-species numbers for the species present on this map, as arrays indexed by species number."""

    def __init__(self, present):
        self.names = [s for s, _ in present]
        self.group = np.array([GROUPS.index(g) for _, g in present], np.int8)
        S = len(self.names)
        self.mass = np.array([SL.get(f"herd.{s}.mass_kg") for s in self.names], np.float64)
        self.m75 = self.mass ** SL.get("herd.kleiber_exp")
        self.r_max = np.array([SL.get(f"herd.{s}.r_max") for s in self.names])
        self.surv = np.array([SL.get(f"herd.{s}.surv") for s in self.names], np.float64).reshape(S, 4)
        self.gsize = np.array([SL.get(f"herd.{s}.group") for s in self.names], np.float64).reshape(S, 4)
        asea = set(SL.get("herd.aseasonal_species"))
        self.seasonal = np.array([s not in asea for s in self.names], np.bool_)
        loners = set(SL.get("herd.local_species"))
        self.local = np.array([s in loners for s in self.names], np.bool_)
        self.home_km2 = np.array([SL.get(f"herd.{s}.home_range_km2") if s in loners else 0.0 for s in self.names])
        pred_on = bool(SL.get("herd.predation_on"))
        self.pred = (np.array([SL.get(f"herd.{s}.predation") for s in self.names], np.float64).reshape(S, 4)
                     if pred_on else np.zeros((S, 4)))
        self.births = np.zeros(S)
        self.shares = np.zeros((S, 12, 4))
        for i in range(S):
            self.births[i], self.shares[i] = _births_for_r_max(self.r_max[i], self.surv[i], self.seasonal[i])
        self.day_range = (SL.get("herd.elk_day_range_m")
                          * (self.mass / SL.get("herd.elk.mass_kg")) ** SL.get("herd.day_range_mass_exp"))
        basal = SL.get("herd.kleiber_basal_kcal") * SL.get("herd.field_metabolic_multiple")
        self.reserve_days = (SL.get("herd.fat_frac") * self.mass * SL.get("fat_kcal_per_kg")
                             / (basal * self.m75))
        from land_adapter import SPECIES_KCAL
        self.kcal = np.array([SL.get(SPECIES_KCAL[s]) for s in self.names])
        self.meat_pd = self.kcal / SL.get("kcal_per_person_day")      # person-days of meat per grown animal

    def describe(self):
        """One line per species for the run log: the derived births and the ranges."""
        out = []
        for i, s in enumerate(self.names):
            out.append(f"{s}: {'local populations, home range ' + format(self.home_km2[i], '.1f') + ' km2' if self.local[i] else 'herds'}"
                       f", r_max {self.r_max[i]:.3f}, births {self.births[i]:.2f} per adult female a year "
                       f"({'birth season' if self.seasonal[i] else 'all year'}), day range "
                       f"{self.day_range[i] / 1000:.2f} km, fat lasts {self.reserve_days[i]:.0f} days, "
                       f"predation a year (calf, adult) {self.pred[i, 0]:.3f}, {self.pred[i, 2]:.3f}")
        return out




# ---------------------------------------------------------------------------------------- numba kernels
@njit(cache=True, inline="always")
def _vig(fear, cover, v_lo, v_hi, cov_ratio):
    """Share of time a herd spends watching, given its fear and the tree cover around it (Ciuti 2012)."""
    return (v_lo + (v_hi - v_lo) * fear) * (1.0 - (1.0 - cov_ratio) * cover)


@njit(cache=True, inline="always")
def _want(fear, cover, cov_ratio, feed_loss):
    """Share of its full need a herd eats when food is there: fear costs feeding time, up to feed_loss at
    full fear in the open, less under trees (the extra watching shrinks with cover, Ciuti 2012)."""
    return 1.0 - feed_loss * fear * (1.0 - (1.0 - cov_ratio) * cover)


@njit(cache=True, error_model="numpy")
def _due_order(cand, off, alert, x, HALF, SW_M, nstrips, start, order):
    """The herds that step today, grouped by map strip (columns SW_M metres wide). `cand` holds today's
    stagger slot (in place order, since herds are kept sorted by place) followed by herds a hunter alarmed;
    the walk through the slot starts at a seeded place `off`, so no herd always goes first. A herd listed
    twice steps once. Returns how many step."""
    n = cand.shape[0]
    start[:] = 0
    isw = 1.0 / SW_M
    for k in range(n):
        h = cand[k]
        st = min(nstrips - 1, max(0, int((x[h] + HALF) * isw)))
        start[st + 1] += 1
    for i in range(nstrips):
        start[i + 1] += start[i]
    fill = start[:-1].copy()
    for k in range(n):
        kk = k + off
        if kk >= n:
            kk -= n
        h = cand[kk]
        st = min(nstrips - 1, max(0, int((x[h] + HALF) * isw)))
        order[fill[st]] = h
        fill[st] += 1
    return n


@njit(cache=True, inline="always")
def _fp_sum(S, occ, g, b, rb, NB):
    """Food and mouths over a feeding ground: the blocks whose centres lie within rb blocks of block b
    (always b itself). Returns (food, mouths, blocks)."""
    br = b // NB
    bc = b - br * NB
    R = int(rb)
    r2 = rb * rb
    fs = 0.0
    fo = 0.0
    k = 0
    for i in range(max(0, br - R), min(NB - 1, br + R) + 1):
        di = i - br
        for j in range(max(0, bc - R), min(NB - 1, bc + R) + 1):
            dj = j - bc
            if di * di + dj * dj <= r2 or (di == 0 and dj == 0):
                q = i * NB + j
                fs += S[g, q]
                fo += occ[g, q]
                k += 1
    return fs, fo, k


@njit(cache=True, inline="always")
def _fp_add(occ, g, b, rb, NB, amount):
    """Spread `amount` of daily need evenly over the blocks of a feeding ground (negative removes it)."""
    br = b // NB
    bc = b - br * NB
    R = int(rb)
    r2 = rb * rb
    k = 0
    for i in range(max(0, br - R), min(NB - 1, br + R) + 1):
        di = i - br
        for j in range(max(0, bc - R), min(NB - 1, bc + R) + 1):
            dj = j - bc
            if di * di + dj * dj <= r2 or (di == 0 and dj == 0):
                k += 1
    a = amount / k
    for i in range(max(0, br - R), min(NB - 1, br + R) + 1):
        di = i - br
        for j in range(max(0, bc - R), min(NB - 1, bc + R) + 1):
            dj = j - bc
            if di * di + dj * dj <= r2 or (di == 0 and dj == 0):
                q = i * NB + j
                v = occ[g, q] + a
                occ[g, q] = v if v > 0.0 else 0.0


@njit(cache=True)
def _occ_build(blk, sp, grp_of, nd_on, rad, BLK, NB, occ):
    """The daily need standing on each block: every herd's need spread over its feeding ground."""
    occ[:] = 0.0
    for h in range(blk.shape[0]):
        if nd_on[h] > 0.0:
            _fp_add(occ, grp_of[sp[h]], blk[h], rad[h] / BLK, NB, nd_on[h])


@njit(cache=True)
def _occ_change(idx, delta, blk, sp, grp_of, rad, BLK, NB, occ):
    """Add delta[i] of daily need to the feeding ground of herd idx[i] (negative removes it)."""
    for i in range(idx.shape[0]):
        h = idx[i]
        _fp_add(occ, grp_of[sp[h]], blk[h], rad[h] / BLK, NB, delta[i])


@njit(cache=True, parallel=True, error_model="numpy")
def _step(phase, sstart, order, d, month, K, x, z, blk, sp, nd_on, rad, fear, dang, dx, dz, alert, last_step,
          cond, unmet, mem_blk, mem_val, x_year, z_year, far_year, fear_keep, S, occ, cover, water_ok,
          NB, BLK, HALF, grp_of, day_range, reserve, v_lo, v_hi, cov_ratio, move_fear, flee_r, graze_days,
          cosd, sind, feed_loss, fat_intake, fed):
    """One step for every herd due today: fear fades, the herd walks to the best place in reach, then eats
    the days since its last step over its feeding ground and burns or stores fat.

    A herd feeds over a ground of radius rad[h] around its centre (herd.footprint_rule): `occ` holds every
    herd's daily need spread over its ground, so a herd sees crowding, and food per mouth = food on the
    ground / need standing on it. Strips of the map run three at a time apart (phase 0, 1, 2) and are wider
    than a full step plus the widest ground, so two strips worked at once never touch the same block;
    inside a strip herds go in a fixed order, so the result never depends on thread timing."""
    lim = HALF - 1.0
    ib = 1.0 / BLK
    nstrips = sstart.shape[0] - 1
    nph = (nstrips - phase + 2) // 3
    for j in prange(nph):
        st = phase + 3 * j
        for k0 in range(sstart[st], sstart[st + 1]):
            h = order[k0]
            if last_step[h] == d:
                continue                                    # already stepped today
            e = d - last_step[h]
            last_step[h] = d
            alert[h] = False
            unmet[h] = 0.0
            kp = fear_keep ** e
            fear[h] *= kp
            dang[h] *= kp
            s = sp[h]
            g = grp_of[s]
            nd = nd_on[h]
            if nd <= 0.0:
                continue
            rb = rad[h] * ib
            fr = fear[h]
            dg = dang[h]
            walk = e if e < K else K
            d1 = day_range[s] * (1.0 + move_fear * fr)
            x0 = x[h]
            z0 = z[h]
            b0 = blk[h]
            mb = mem_blk[h, month]
            best_x = x0
            best_z = z0
            best_b = b0
            best = -1.0
            rot = (h * 7 + month) & 7
            far = d1 * math.sqrt(walk)
            ncand = 10
            # a content herd (full fat, ate its fill last step, not afraid) stays unless it remembers a better
            # place for this month (herd.content_stays, marginal value theorem)
            if cond[h] >= 1.0 and fr < 0.01 and dg < 0.01 and fed[h]:
                fs, fo, kk0 = _fp_sum(S, occ, g, b0, rb, NB)
                here = fs / fo if fo > 0.0 else 0.0
                if mb == b0 or mem_val[h, month] <= here:
                    ncand = 0
            for k in range(ncand):
                if k == 0:
                    tx = x0
                    tz = z0
                elif k <= 8:
                    kk = ((k - 1) + rot) & 7
                    r = d1 if (k & 1) == 1 else far
                    tx = x0 + r * cosd[kk]
                    tz = z0 + r * sind[kk]
                else:
                    if mb < 0 or mb == b0:
                        continue
                    cx = ((mb - (mb // NB) * NB) + 0.5) * BLK - HALF
                    cz = ((mb // NB) + 0.5) * BLK - HALF
                    dd = math.sqrt((cx - x0) * (cx - x0) + (cz - z0) * (cz - z0))
                    reach = d1 * walk
                    f = 1.0 if dd <= reach else reach / dd
                    tx = x0 + (cx - x0) * f
                    tz = z0 + (cz - z0) * f
                tx = min(lim, max(-lim, tx))
                tz = min(lim, max(-lim, tz))
                bc = min(NB - 1, max(0, int((tx + HALF) * ib)))
                br = min(NB - 1, max(0, int((tz + HALF) * ib)))
                b = br * NB + bc
                if k == ncand - 1 and b != mb:
                    # not there yet: the remembered place is judged by what the herd found there before
                    sc = mem_val[h, month]
                elif not water_ok[b]:
                    sc = 0.0
                else:
                    fs, fo, kk0 = _fp_sum(S, occ, g, b, rb, NB)
                    if b != b0:
                        fo += nd
                    sc = fs / fo * _want(fr, cover[b], cov_ratio, feed_loss) if fo > 0.0 else 0.0
                if dg > 0.0 and sc > 0.0:
                    ddx = tx - dx[h]
                    ddz = tz - dz[h]
                    if ddx * ddx + ddz * ddz < flee_r * flee_r:
                        sc *= (1.0 - dg)
                if sc > best:
                    best = sc
                    best_x = tx
                    best_z = tz
                    best_b = b
            if best_b != b0:
                _fp_add(occ, g, b0, rb, NB, -nd)
                _fp_add(occ, g, best_b, rb, NB, nd)
                blk[h] = best_b
            x[h] = best_x
            z[h] = best_z
            b = best_b
            # eat the days since the last step over the feeding ground: each block gives up at most
            # 1/graze_days of its standing food a day, shared by the need standing on it; this herd's need
            # stands evenly on its blocks
            want = _want(fr, cover[b], cov_ratio, feed_loss)
            rd = reserve[s]
            cap = want * fat_intake                          # at most this many needs a day (fat refill, fear)
            br0 = b // NB
            bc0 = b - br0 * NB
            R = int(rb)
            r2 = rb * rb
            kfp = 0
            for i in range(max(0, br0 - R), min(NB - 1, br0 + R) + 1):
                for jj in range(max(0, bc0 - R), min(NB - 1, bc0 + R) + 1):
                    if (i - br0) * (i - br0) + (jj - bc0) * (jj - bc0) <= r2 or (i == br0 and jj == bc0):
                        kfp += 1
            per = nd / kfp                                   # this herd's need on each of its blocks
            want_total = 0.0
            food = 0.0
            mouths = 0.0
            for i in range(max(0, br0 - R), min(NB - 1, br0 + R) + 1):
                for jj in range(max(0, bc0 - R), min(NB - 1, bc0 + R) + 1):
                    if (i - br0) * (i - br0) + (jj - bc0) * (jj - bc0) <= r2 or (i == br0 and jj == bc0):
                        q = i * NB + jj
                        food += S[g, q]
                        mouths += occ[g, q]
                        give = S[g, q] / (graze_days * occ[g, q]) if occ[g, q] > 0.0 else 0.0
                        want_total += per * (give if give < cap else cap)
            eat_goal = e * want_total
            room = e * nd + (1.0 - cond[h]) * rd * nd       # no eating past full fat
            sc_eat = room / eat_goal if eat_goal > room else 1.0
            eat = 0.0
            for i in range(max(0, br0 - R), min(NB - 1, br0 + R) + 1):
                for jj in range(max(0, bc0 - R), min(NB - 1, bc0 + R) + 1):
                    if (i - br0) * (i - br0) + (jj - bc0) * (jj - bc0) <= r2 or (i == br0 and jj == bc0):
                        q = i * NB + jj
                        give = S[g, q] / (graze_days * occ[g, q]) if occ[g, q] > 0.0 else 0.0
                        a = e * per * (give if give < cap else cap) * sc_eat
                        if a > S[g, q]:
                            a = S[g, q]
                        S[g, q] -= a
                        eat += a
            fed[h] = eat >= e * nd * (1.0 - 1e-9)
            # remember this place for this month if it is the best found so far (scored as when walking)
            val = food / mouths * want if mouths > 0.0 else 0.0
            if dg > 0.0:
                ddx = best_x - dx[h]
                ddz = best_z - dz[h]
                if ddx * ddx + ddz * ddz < flee_r * flee_r:
                    val *= (1.0 - dg)
            if mb == b or val > mem_val[h, month]:
                mem_blk[h, month] = b
                mem_val[h, month] = val
            # fat: what was eaten above need goes to fat, a shortfall burns it; past empty it is unmet need
            c = cond[h] + (eat / nd - e) / rd
            if c > 1.0:
                c = 1.0
            if c < 0.0:
                unmet[h] = -c * rd
                c = 0.0
            cond[h] = c
            ddx = best_x - x_year[h]
            ddz = best_z - z_year[h]
            fy = math.sqrt(ddx * ddx + ddz * ddz)
            if fy > far_year[h]:
                far_year[h] = fy


@njit(cache=True)
def _index(blk, nblocks, start, order):
    """Counting sort of herds by block: herds in block b are order[start[b]:start[b + 1]]."""
    start[:] = 0
    for h in range(blk.shape[0]):
        if blk[h] >= 0:
            start[blk[h] + 1] += 1
    for b in range(nblocks):
        start[b + 1] += start[b]
    fill = start[:-1].copy()
    for h in range(blk.shape[0]):
        b = blk[h]
        if b >= 0:
            order[fill[b]] = h
            fill[b] += 1


@njit(cache=True)
def _near(x, z, start, order, NB, BLK, HALF, px, pz, radius, out):
    """Herds within `radius` metres of (px, pz). Writes indices to out, returns how many."""
    n = 0
    c0 = max(0, int((px - radius + HALF) // BLK))
    c1 = min(NB - 1, int((px + radius + HALF) // BLK))
    r0 = max(0, int((pz - radius + HALF) // BLK))
    r1 = min(NB - 1, int((pz + radius + HALF) // BLK))
    r2 = radius * radius
    for r in range(r0, r1 + 1):
        for c in range(c0, c1 + 1):
            b = r * NB + c
            for k in range(start[b], start[b + 1]):
                h = order[k]
                ddx = x[h] - px
                ddz = z[h] - pz
                if ddx * ddx + ddz * ddz <= r2:
                    out[n] = h
                    n += 1
    return n


@njit(cache=True)
def _merge(order, sp, blk, n, cond, fear, dang, dx, dz, alert, mem_blk, mem_val, merge_size, alive):
    """Herds of one species in one block join, in a fixed order, while the joined herd stays at or below
    the merge size for the season (merge_size per herd). The joined herd keeps the better memory for each
    month, the higher fear and the fresher danger."""
    a = -1
    for k in range(order.shape[0]):
        h = order[k]
        if not alive[h]:
            continue
        if a >= 0 and sp[h] == sp[a] and blk[h] == blk[a]:
            na = n[a, 0] + n[a, 1] + n[a, 2] + n[a, 3]
            nh = n[h, 0] + n[h, 1] + n[h, 2] + n[h, 3]
            if na + nh <= merge_size[a]:
                tot = na + nh
                cond[a] = (cond[a] * na + cond[h] * nh) / tot if tot > 0 else cond[a]
                if fear[h] > fear[a]:
                    fear[a] = fear[h]
                if dang[h] > dang[a]:
                    dang[a] = dang[h]
                    dx[a] = dx[h]
                    dz[a] = dz[h]
                if alert[h]:
                    alert[a] = True
                for m in range(12):
                    if mem_val[h, m] > mem_val[a, m]:
                        mem_val[a, m] = mem_val[h, m]
                        mem_blk[a, m] = mem_blk[h, m]
                for c in range(4):
                    n[a, c] += n[h, c]
                    n[h, c] = 0
                alive[h] = False
                continue
        a = h


@njit(cache=True, error_model="numpy", inline="always")
def _binom(n, p):
    """An exact binomial draw (n trials, chance p) by walking up the distribution from one uniform number:
    fast when n x p is small, as for monthly deaths in a herd; numba's own sampler otherwise."""
    if n <= 0 or p <= 0.0:
        return 0
    if p >= 1.0:
        return n
    if n * p > 10.0:
        return np.random.binomial(n, p)
    q = 1.0 - p
    prob = q ** n
    cdf = prob
    u = np.random.random()
    k = 0
    r = p / q
    while u > cdf and k < n:
        prob *= (n - k) / (k + 1.0) * r
        k += 1
        cdf += prob
    return k


@njit(cache=True, error_model="numpy")
def _life(seed, d, m, n, sp, cond, blk, last_birth, born, died, preyed, surv_m, pred_m, births, seasonal,
          birth_month, gap):
    """First day of a month, every herd: deaths by class at the month's share of yearly survival at full
    condition, then deaths to predators at the month's share of the yearly predation rate (pred_m); in the birth month (seasonal species) yearlings grow up, calves become yearlings and adult
    females give birth in proportion to body condition; all-year breeders do a twelfth of that each month.
    Uses numba's own generator, seeded from the sim's herd_life stream for this month."""
    np.random.seed(seed)
    for h in range(n.shape[0]):
        if n[h, 0] + n[h, 1] + n[h, 2] + n[h, 3] == 0:
            continue
        s = sp[h]
        for c in range(4):
            if n[h, c] > 0:
                k = _binom(n[h, c], 1.0 - surv_m[s, c])
                n[h, c] -= k
                died[s] += k
            if n[h, c] > 0 and pred_m[s, c] > 0.0:
                k = _binom(n[h, c], pred_m[s, c])
                n[h, c] -= k
                preyed[s] += k
        b = births[s] * cond[h]
        if seasonal[s]:
            if birth_month[blk[h]] != m or last_birth[h] > d - gap:
                continue
            y = n[h, 1]
            yf = _binom(y, 0.5)
            n[h, 2] += yf
            n[h, 3] += y - yf
            n[h, 1] = n[h, 0]
            last_birth[h] = d
            n[h, 0] = 0
        else:
            a1 = _binom(n[h, 0], 1.0 / 12.0)
            a2 = _binom(n[h, 1], 1.0 / 12.0)
            yf = _binom(a2, 0.5)
            n[h, 0] -= a1
            n[h, 1] += a1 - a2
            n[h, 2] += yf
            n[h, 3] += a2 - yf
            b = b / 12.0
        af = n[h, 2]
        if af > 0 and b > 0.0:
            nb = _binom(af, b if b < 1.0 else 1.0)
            if b > 1.0:
                nb += _binom(af, b - 1.0 if b < 2.0 else 1.0)
            n[h, 0] += nb
            born[s] += nb


@njit(cache=True)
def _picture(x, z, n, kind, HALF, bins, cnt, sx, sz):
    """Animals per (kind, square) and their count-weighted mean position, for drawing."""
    span = 2.0 * HALF / bins
    cnt[:] = 0.0
    sx[:] = 0.0
    sz[:] = 0.0
    for h in range(x.shape[0]):
        c = n[h, 0] + n[h, 1] + n[h, 2] + n[h, 3]
        if c <= 0:
            continue
        bx = min(bins - 1, max(0, int((x[h] + HALF) / span)))
        bz = min(bins - 1, max(0, int((z[h] + HALF) / span)))
        k = (kind[h] * bins + bz) * bins + bx
        cnt[k] += c
        sx[k] += c * x[h]
        sz[k] += c * z[h]


# ---------------------------------------------------------------------------------------- herds
class Herds:
    """All big-game herds on one map, as arrays (one entry per herd)."""

    FIELDS = ("hid", "sp", "x", "z", "blk", "rad", "n", "nd_on", "cond", "fed", "fear", "dang", "dx", "dz", "alert", "last_step",
              "mem_blk", "mem_val", "last_birth", "x_year", "z_year", "far_year", "detail")

    def __init__(self, world, streams, start_day):
        self.world = w = world
        self.R = streams
        self.N, self.CELL, self.HALF = w.N, w.CELL, w.HALF
        k = int(SL.get("herd.block_cells"))
        self.BLK = k * self.CELL
        self.NB = NB = -(-self.N // k)
        self.nblocks = NB * NB
        self.sp_info = spi = Species(w.herd_species_present())
        S = len(spi.names)
        self.v_lo, self.v_hi = SL.get("herd.vigilance_unhunted"), SL.get("herd.vigilance_hunted")
        self.cov_ratio = SL.get("herd.cover_vigilance_ratio")
        self.move_fear = SL.get("herd.fear_move_ratio") - 1.0
        self.feed_loss = SL.get("herd.fear_feed_loss")
        self.fat_intake = SL.get("herd.fat_refill_intake")
        self.fear_keep = 0.5 ** (1.0 / SL.get("herd.fear_half_life_days"))
        self.flee_r = ph.FORAGE_RADIUS_M
        self.K = int(SL.get("herd.step_days"))
        self.calf_need = SL.get("herd.calf_need")

        # ---------------- blocks: food supply, cover, water, temperature, birth month
        pad = NB * k - self.N

        def blocks(a, how="mean"):
            a = np.pad(a.astype(np.float64), ((0, pad), (0, pad)), constant_values=np.nan)
            a = a.reshape(NB, k, NB, k)
            return (np.nanmean(a, axis=(1, 3)) if how == "mean" else np.nansum(a, axis=(1, 3))).ravel()

        cell_km2 = (self.CELL / 1000.0) ** 2
        eco = w.land.ecology
        self.cover = blocks(eco.tree_cover).astype(np.float64)
        near_water = (w.dist_fresh <= SL.get("herd.water_max_m")) & w.land_ok
        self.water_ok = blocks(near_water.astype(np.float64)) > 0.0
        tm = w.temp_month.astype(np.float64)
        self.temp_blk = np.stack([blocks(tm[m]) for m in range(12)])
        self.winter_blk = self.temp_blk < SL.get("winter_temp_c")
        peak = blocks(w.temp_peak_doy.astype(np.float64))
        bdoy = (peak - SL.get("herd.birth_offset_days")) % YEAR
        self.birth_month = MONTH_OF_DAY[np.clip(bdoy.astype(int), 0, YEAR - 1)].astype(np.int8)
        from land import ledger as LL
        gdd = np.maximum(0.0, tm - LL.get("clim_gdd_base_c")) * MONTH_DAYS[:, None, None]
        gtot = gdd.sum(0)
        share = np.where(gtot > 0, gdd / np.maximum(gtot, 1e-9), 0.0)
        self.grow_share = np.stack([blocks(share[m]) for m in range(12)])          # (12, blocks)
        # within one game biome, food follows the land's plant growth (NPP): a cell's share of the biome's
        # animals is its NPP over the biome's mean NPP (herd.food_follows_npp); the biome total is unchanged
        npp = eco.npp_g_m2_yr.astype(np.float64)
        gb = w.game_biome.astype(np.int64)
        nb = int(gb.max()) + 1
        mean_npp = np.bincount(gb.ravel(), weights=npp.ravel(), minlength=nb) / np.maximum(
            np.bincount(gb.ravel(), minlength=nb), 1)
        self.npp_rel = np.where(mean_npp[gb] > 0, npp / np.maximum(mean_npp[gb], 1e-12), 0.0)
        # need_obs: what the land's own density of animals eats a day (kg^0.75-animal-days, annual mean);
        # prod: what the ground grows for them, need_obs / the share of forage wild herbivores eat
        self.need_obs = np.zeros((2, self.nblocks))
        dens = {}
        for i, s in enumerate(spi.names):
            d = w.species_density(s).astype(np.float64) * self.npp_rel
            dens[s] = d
            self.need_obs[spi.group[i]] += blocks(d * cell_km2, "sum") * spi.m75[i]
        self.need_obs = np.nan_to_num(self.need_obs)
        # each species' land density where it lives (animals per km2): a herd ranges over the area that holds
        # its animals at this density (herd.footprint_rule)
        self.dens_mean = np.array([float(dens[s][dens[s] > 0].mean()) if (dens[s] > 0).any() else 1.0
                                   for s in spi.names])
        self.prod = self.need_obs / SL.get("herd.use_fraction")
        self.graze_days = SL.get("herd.graze_down_days")
        self.cap = self.prod * YEAR * SL.get("herd.food_standing_cap_years")
        self.S = self._start_food(start_day)
        self.occ = np.zeros((2, self.nblocks))        # full daily need of the herds standing on each block
        # strips for the parallel step: wider than a full step (step_days walks at full fear) plus the widest
        # feeding ground (set in _new_order)
        self.max_step = (float(spi.day_range.max()) if S else self.BLK) * (1.0 + self.move_fear) * self.K
        self._set_strips(0.0)
        ang = np.arange(8) * (math.pi / 4.0)
        self.cosd, self.sind = np.cos(ang), np.sin(ang)

        # ---------------- starting herds
        self.next_id = 0
        self._place(dens, start_day, cell_km2)
        self.start_animals = self.totals()
        self.killed = np.zeros(S, np.int64)            # animals killed by people, per species (running)
        self.starved = np.zeros(S, np.int64)
        self.born = np.zeros(S, np.int64)
        self.died = np.zeros(S, np.int64)              # natural deaths (old age, illness, accidents)
        self.preyed = np.zeros(S, np.int64)            # killed by predators (background rate, herd.predation_on)
        self.start = np.zeros(self.nblocks + 1, np.int64)
        self.order = np.zeros(0, np.int64)
        self._buf = np.zeros(0, np.int64)
        self._index_day = None
        self.day_no = start_day
        self._sort_by_place()
        self._new_order()

    # ------------------------------------------------------------------ setup
    def _set_strips(self, rad_max):
        sw = max(1, int(math.ceil((self.max_step + rad_max) / self.BLK)) + 2)
        self.SW_M = sw * self.BLK
        self.nstrips = -(-self.NB // sw)
        self.sstart = np.zeros(self.nstrips + 1, np.int64)

    def _start_food(self, start_day):
        """Food on the start day: two years of growth eaten by animals spread evenly at the land's density,
        under the same grazing-down limit the herds live by."""
        S = np.zeros_like(self.prod)
        for d in range(start_day - 2 * YEAR, start_day):
            m = MONTH_OF_DAY[d % YEAR]
            S += self.prod * YEAR * self.grow_share[m] / MONTH_DAYS[m]
            np.minimum(S, self.cap, out=S)
            S -= np.minimum(S / self.graze_days, self.need_obs)
        return S

    def _blk_of(self, x, z):
        bc = np.clip(((x + self.HALF) // self.BLK).astype(np.int64), 0, self.NB - 1)
        br = np.clip(((z + self.HALF) // self.BLK).astype(np.int64), 0, self.NB - 1)
        return br * self.NB + bc

    def _place(self, dens, start_day, cell_km2):
        """Starting herds: each species' animals = the land's density over the area it covers, split
        into herds of the season's group size, placed by the seeded generator in cells it can live in."""
        g = self.R.np("herd_place")
        spi = self.sp_info
        w = self.world
        m0 = MONTH_OF_DAY[start_day % YEAR]
        ok = ((w.dist_fresh <= SL.get("herd.water_max_m")) & w.land_ok).ravel()
        cols = {f: [] for f in ("sp", "x", "z", "n")}
        self.unplaced = {}
        for i, s in enumerate(spi.names):
            d = dens[s].ravel().astype(np.float64)
            total = int(round(d.sum() * cell_km2))         # the biome totals are kept by the NPP weighting
            wgt = d * ok
            if total <= 0:
                continue
            if wgt.sum() <= 0:
                self.unplaced[s] = total
                continue
            p = wgt / wgt.sum()
            placed = 0
            while placed < total:
                per = (self.dens_mean[i] * spi.home_km2[i]) if spi.local[i] else spi.gsize[i, 0]
                guess = max(16, int((total - placed) / max(1.0, per) * 1.3) + 16)
                cells = g.choice(len(p), size=guess, p=p)
                r, c = cells // self.N, cells % self.N
                blk = (r // int(SL.get("herd.block_cells"))) * self.NB + c // int(SL.get("herd.block_cells"))
                winter = self.winter_blk[m0, blk]
                if spi.local[i]:
                    mean = d[cells] * spi.home_km2[i]      # the animals living in one home range there
                else:
                    mean = np.where(winter, spi.gsize[i, 2], spi.gsize[i, 0])
                size = 1 + g.poisson(np.maximum(mean - 1.0, 0.0))
                cum = placed + np.cumsum(size)
                keep = np.searchsorted(cum, total, side="left") + 1
                keep = min(keep, len(size))
                size = size[:keep]
                cells = cells[:keep]
                blk = blk[:keep]
                if placed + size.sum() > total:
                    size[-1] -= placed + size.sum() - total
                r, c = cells // self.N, cells % self.N
                x = (c + g.random(keep)) * self.CELL - self.HALF
                z = (r + g.random(keep)) * self.CELL - self.HALF
                since = (m0 - self.birth_month[blk]) % 12 if spi.seasonal[i] else np.zeros(keep, np.int64)
                shares = spi.shares[i, since]                       # class mix at this point of the year
                n = np.zeros((keep, 4), np.int64)
                left = size.astype(np.int64)
                rest = np.ones(keep)
                for cl in range(3):
                    pc = np.clip(shares[:, cl] / np.maximum(rest, 1e-12), 0.0, 1.0)
                    n[:, cl] = g.binomial(left, pc)
                    left -= n[:, cl]
                    rest -= shares[:, cl]
                n[:, 3] = left
                cols["sp"].append(np.full(keep, i, np.int16))
                cols["x"].append(x)
                cols["z"].append(z)
                cols["n"].append(n)
                placed += int(size.sum())
        H = sum(len(a) for a in cols["sp"])
        self.hid = np.arange(H, dtype=np.int64)
        self.next_id = H
        self.sp = np.concatenate(cols["sp"]) if H else np.zeros(0, np.int16)
        self.x = np.concatenate(cols["x"]) if H else np.zeros(0)
        self.z = np.concatenate(cols["z"]) if H else np.zeros(0)
        self.blk = self._blk_of(self.x, self.z)
        self.rad = np.zeros(H)
        self.n = np.concatenate(cols["n"]).astype(np.int32) if H else np.zeros((0, 4), np.int32)
        self.nd_on = np.zeros(H)
        self.cond = np.full(H, SL.get("herd.start_condition"), np.float64)
        self.fed = np.zeros(H, np.bool_)               # ate its full need at its last step
        self.fear = np.zeros(H)
        self.dang = np.zeros(H)
        self.dx = np.zeros(H)
        self.dz = np.zeros(H)
        self.alert = np.zeros(H, np.bool_)
        self.last_step = np.full(H, start_day - 1, np.int64)
        self.mem_blk = np.repeat(self.blk[:, None], 12, axis=1).astype(np.int32)
        self.mem_val = np.zeros((H, 12), np.float32)
        self.last_birth = np.full(H, start_day - YEAR, np.int64)
        self.x_year, self.z_year = self.x.copy(), self.z.copy()
        self.far_year = np.zeros(H)
        self.detail = np.full(H, -1, np.int64)        # reserved: seed of a later zoomed-in individual view

    # ------------------------------------------------------------------ queries
    def totals(self):
        """Animals per species right now (dict, all species present on the map)."""
        tot = np.bincount(self.sp, weights=self.n.sum(1), minlength=len(self.sp_info.names))
        return {s: int(tot[i]) for i, s in enumerate(self.sp_info.names)}

    def kind_totals(self):
        """Animals per kind (grazer, browser) right now."""
        t = self.totals()
        out = {"grazer": 0, "browser": 0}
        for i, s in enumerate(self.sp_info.names):
            out[KIND[GROUPS[self.sp_info.group[i]]]] += t[s]
        return out

    def herd_count(self):
        return int(len(self.hid))

    def vigilance(self, h):
        """Share of time herd h spends watching right now (sourced end points, cover and fear)."""
        b = self.blk[h]
        return (self.v_lo + (self.v_hi - self.v_lo) * self.fear[h]) * (1 - (1 - self.cov_ratio) * self.cover[b])

    def near(self, px, pz, radius):
        """Indices of herds within `radius` metres of (px, pz) right now."""
        if self._index_day != self.day_no:
            H = len(self.hid)
            if len(self.order) < H:
                self.order = np.zeros(H, np.int64)
                self._buf = np.zeros(H, np.int64)
            _index(self.blk, self.nblocks, self.start, self.order)
            self._index_day = self.day_no
        k = _near(self.x, self.z, self.start, self.order, self.NB, self.BLK, self.HALF,
                  float(px), float(pz), float(radius), self._buf)
        return self._buf[:k].copy()

    def grown(self, idx):
        """Grown animals (yearlings and adults) in each herd of idx."""
        return self.n[idx, 1:].sum(1)

    def meat_pd(self, idx):
        """Person-days of meat on the grown animals of each herd in idx."""
        return self.grown(idx) * self.sp_info.meat_pd[self.sp[idx]]

    def approach(self, idx):
        """How easy each herd is to get close to: its feeding share (1 - vigilance) / (1 - unhunted)."""
        b = self.blk[idx]
        v = (self.v_lo + (self.v_hi - self.v_lo) * self.fear[idx]) * (1 - (1 - self.cov_ratio) * self.cover[b])
        return (1 - v) / (1 - self.v_lo)

    def strike(self, h, p_kill, rnd):
        """One hunter-day against herd h. rnd: the hunter's stream. Returns (person-days of meat, species
        name) on a kill, else (0, None). A kill, or a stalk the herd notices (chance = its vigilance), puts
        the herd at full fear, makes it remember the place, and makes it step (flee) tomorrow."""
        v = self.vigilance(h)
        if rnd.random() < p_kill:
            g = self.n[h, 1:].astype(np.float64)
            if g.sum() <= 0:
                return 0.0, None
            u = rnd.random() * g.sum()
            c = min(3, 1 + int(np.searchsorted(np.cumsum(g), u, side="right")))
            while self.n[h, c] <= 0:
                c = 1 + (c % 3)
            self._remove(h, c, 1)
            self.killed[self.sp[h]] += 1
            self._alarm(h, SL.get("herd.fear_on_kill"))
            return float(self.sp_info.meat_pd[self.sp[h]]), self.sp_info.names[self.sp[h]]
        if rnd.random() < v:
            self._alarm(h, SL.get("herd.fear_on_kill"))
        return 0.0, None

    def _remove(self, h, c, k):
        """Take k animals of class c out of herd h, and their food need off the ground they stand on."""
        self.n[h, c] -= k
        dn = min(self.nd_on[h], k * self.sp_info.m75[self.sp[h]] * self.calf_need)
        _occ_change(np.array([h], np.int64), np.array([-dn]), self.blk, self.sp, self.sp_info.group, self.rad,
                    self.BLK, self.NB, self.occ)
        self.nd_on[h] -= dn

    def _alarm(self, h, level):
        """A hunt frightens the animals the hunter met. In a herd that is the whole herd. A local population
        stands for many loners, so only the share met (the species' usual group, herd.local_fear_share) is
        alarmed: fear there is the share of its animals that are frightened."""
        spi = self.sp_info
        s_ = self.sp[h]
        if spi.local[s_]:
            share = min(1.0, spi.gsize[s_, 0] / max(1, int(self.n[h].sum())))
            self.fear[h] = min(1.0, self.fear[h] + level * share)
            self.dang[h] = min(1.0, self.dang[h] + level * share)
        else:
            self.fear[h] = max(self.fear[h], level)
            self.dang[h] = max(self.dang[h], level)
        self.dx[h], self.dz[h] = self.x[h], self.z[h]
        self.alert[h] = True
        self.alarmed.append(int(h))

    # ------------------------------------------------------------------ the day
    def day(self, d):
        """One day: food grows on every block; on the first of the month herds live, die, give birth, join
        and split; then every herd due today steps (walks, eats the days since its last step, starves if
        food and fat are both gone)."""
        self.day_no = d
        doy = d % YEAR
        m = int(MONTH_OF_DAY[doy])
        self.S += self.prod * YEAR * self.grow_share[m] / MONTH_DAYS[m]
        np.minimum(self.S, self.cap, out=self.S)
        if doy == MONTH_START[m]:
            self._month(d, m)
        H = len(self.hid)
        if not H:
            return
        spi = self.sp_info
        sl = d % self.K
        cand = self.by_slot[self.slot_start[sl]:self.slot_start[sl + 1]]
        if self.alarmed:
            cand = np.concatenate([cand, np.array(sorted(set(self.alarmed)), np.int64)])
            self.alarmed = []
        if not len(cand):
            return
        if len(self.walk_order) < len(cand):
            self.walk_order = np.zeros(len(cand), np.int64)
        off = int(self.R.np("herd_order").integers(len(cand)))
        nd = _due_order(cand, off, self.alert, self.x, self.HALF, self.SW_M, self.nstrips,
                        self.sstart, self.walk_order)
        if not nd:
            return
        for phase in range(3):
            _step(phase, self.sstart, self.walk_order, d, m, self.K, self.x, self.z, self.blk, self.sp, self.nd_on, self.rad,
                  self.fear, self.dang, self.dx, self.dz, self.alert, self.last_step, self.cond, self.unmet_a,
                  self.mem_blk, self.mem_val, self.x_year, self.z_year, self.far_year, self.fear_keep, self.S,
                  self.occ, self.cover, self.water_ok, self.NB, self.BLK, self.HALF, spi.group, spi.day_range,
                  spi.reserve_days, self.v_lo, self.v_hi, self.cov_ratio, self.move_fear, self.flee_r,
                  self.graze_days, self.cosd, self.sind, self.feed_loss, self.fat_intake, self.fed)
        self._starve(self.walk_order[:nd], m)

    def _starve(self, idx, m):
        """Herds with no fat left lose animals: each animal's chance of starving over the step is the
        unmet share of need summed over the step's days, divided by the days in the month
        (herd.starvation_rule)."""
        i = np.unique(idx[self.unmet_a[idx] > 0.0])
        if not len(i):
            return
        g = self.R.np("herd_starve")
        p = np.minimum(1.0, self.unmet_a[i] / MONTH_DAYS[m])
        dead = g.binomial(self.n[i], p[:, None]).astype(np.int32)
        self.unmet_a[i] = 0.0
        if not dead.any():
            return
        self.n[i] -= dead
        np.add.at(self.starved, self.sp[i], dead.sum(1))
        new_nd = self.n[i].sum(1) * self.sp_info.m75[self.sp[i]] * self.calf_need
        _occ_change(i.astype(np.int64), new_nd - self.nd_on[i], self.blk, self.sp, self.sp_info.group, self.rad,
                    self.BLK, self.NB, self.occ)
        self.nd_on[i] = new_nd

    def _month(self, d, m):
        """First day of a month: sort the herds by place (dropping empty ones), deaths, births and growing
        up, then herds join or split toward the season's group sizes."""
        if m % 3 == 0:
            self._sort_by_place()                 # every third month: back in place order, empty herds dropped
        if not len(self.hid):
            return
        spi = self.sp_info
        seed = int(self.R.np("herd_life").integers(2 ** 31 - 1))
        _life(seed, d, m, self.n, self.sp, self.cond, self.blk, self.last_birth, self.born, self.died, self.preyed,
              spi.surv ** (1.0 / 12.0), 1.0 - (1.0 - spi.pred) ** (1.0 / 12.0), spi.births, spi.seasonal,
              self.birth_month, YEAR - 60)
        self._join_split(m)

    def _sort_by_place(self):
        """Put the herd arrays in order of place (map strip, feeding block, species, id) and drop herds with
        no animals left. Each day's walk then reads memory in order, and herds that may join sit side by side.
        Herd numbers (indices) change here; a herd's lasting name is its id (hid)."""
        H = len(self.hid)
        if not H:
            return
        strip = np.clip(((self.x + self.HALF) / self.SW_M).astype(np.int64), 0, self.nstrips - 1)
        key = ((strip * self.nblocks + self.blk.astype(np.int64)) * 64 + self.sp.astype(np.int64)) * (1 << 30) + self.hid
        order = np.argsort(key)                         # the key is unique (it ends in the herd id)
        order = order[self.n[order].sum(1) > 0]
        for f in self.FIELDS:
            setattr(self, f, getattr(self, f)[order])

    def _join_split(self, m):
        """Herds join up to the season's merge size and split above its split size (sourced or borrowed).
        Joined-away herds keep zero animals until the next place sort (every third month) drops them."""
        spi = self.sp_info
        blk = self.blk
        winter = self.winter_blk[m, blk]
        merge_size = np.where(winter, spi.gsize[self.sp, 2], spi.gsize[self.sp, 0])
        split_size = np.where(winter, spi.gsize[self.sp, 3], spi.gsize[self.sp, 1])
        loc = spi.local[self.sp]                     # local populations stand for a home range: no joining or splitting
        merge_size = np.where(loc, 0.0, merge_size)
        split_size = np.where(loc, np.inf, split_size)
        alive = self.n.sum(1) > 0
        mkey = (blk.astype(np.int64) * 64 + self.sp.astype(np.int64)) * (1 << 30) + self.hid
        _merge(np.argsort(mkey), self.sp, blk, self.n, self.cond, self.fear, self.dang, self.dx, self.dz,
               self.alert, self.mem_blk, self.mem_val, merge_size, alive)
        # splits: a herd above the split size divides in two (a fair coin per animal), again while a piece
        # is still too big; all new pieces are added in one go
        g = self.R.np("herd_split")
        src_all, n_all = [], []
        big = np.nonzero(self.n.sum(1) > split_size)[0]
        if len(big):
            half = g.binomial(self.n[big], 0.5).astype(np.int32)
            self.n[big] -= half
            todo_src, todo_n = big, half
            big = big[self.n[big].sum(1) > split_size[big]]
            while len(big) or len(todo_src):
                src_all.append(todo_src)
                n_all.append(todo_n)
                new_src, new_n = [], []
                if len(big):                      # parents still too big
                    h2 = g.binomial(self.n[big], 0.5).astype(np.int32)
                    self.n[big] -= h2
                    new_src.append(big)
                    new_n.append(h2)
                    big = big[self.n[big].sum(1) > split_size[big]]
                pn = n_all[-1]
                ps = src_all[-1]
                over = pn.sum(1) > split_size[ps]
                if over.any():                    # pieces still too big
                    h3 = g.binomial(pn[over], 0.5).astype(np.int32)
                    pn[over] -= h3
                    new_src.append(ps[over])
                    new_n.append(h3)
                todo_src = np.concatenate(new_src) if new_src else np.zeros(0, np.int64)
                todo_n = np.concatenate(new_n) if new_n else np.zeros((0, 4), np.int32)
                if not len(todo_src) and not len(big):
                    break
            src = np.concatenate(src_all)
            nn = np.concatenate(n_all)
            k = len(src)
            for f in self.FIELDS:
                a = getattr(self, f)
                if f == "n":
                    add = nn
                elif f == "hid":
                    add = np.arange(self.next_id, self.next_id + k, dtype=np.int64)
                else:
                    add = a[src]
                setattr(self, f, np.concatenate([a, add]))
            self.next_id += k
        self._new_order()

    def _new_order(self):
        """Recount every herd's food need and the need standing on each block, list the herds of each stagger
        slot, and size the daily work arrays (after any change in which herds exist)."""
        H = len(self.hid)
        spi = self.sp_info
        self.nd_on = self.n.sum(1) * spi.m75[self.sp] * self.calf_need if H else np.zeros(0)
        # feeding ground: a local population uses one home range; a herd ranges over the area that holds its
        # animals at its species' land density (herd.footprint_rule); never less than one block
        if H:
            cnt = self.n.sum(1).astype(np.float64)
            area_m2 = np.where(spi.local[self.sp], spi.home_km2[self.sp], cnt / self.dens_mean[self.sp]) * 1e6
            self.rad = np.sqrt(np.maximum(area_m2, self.BLK * self.BLK) / math.pi)
            self._set_strips(float(self.rad.max()))
        self.occ = np.zeros((2, self.nblocks))
        if H:
            _occ_build(self.blk, self.sp, spi.group, self.nd_on, self.rad, self.BLK, self.NB, self.occ)
        self.slot = (self.hid % self.K).astype(np.int16)
        self.by_slot = np.argsort(self.slot, kind="stable")          # place order kept inside each slot
        self.slot_start = np.searchsorted(self.slot[self.by_slot], np.arange(self.K + 1))
        self.alarmed = np.nonzero(self.alert)[0].tolist()            # alarms survive re-sorting
        self.unmet_a = np.zeros(H)
        self.walk_order = np.zeros(H, np.int64)
        self._by_hid = None
        self._index_day = None

    def index_of(self, hids):
        """Today's array index of each herd id in `hids` (-1 for a herd that no longer exists)."""
        hids = np.asarray(hids, np.int64)
        if not len(self.hid):
            return np.full(len(hids), -1, np.int64)
        if self._by_hid is None:
            self._by_hid = np.argsort(self.hid)
        srt = self.hid[self._by_hid]
        pos = np.minimum(np.searchsorted(srt, hids), len(srt) - 1)
        return np.where(srt[pos] == hids, self._by_hid[pos], -1)

    def travel_report(self):
        """CHECK, not a target: for each species, the median and the 90th percentile of how far herds got
        from where they stood at the start of this record (km), then start a new record."""
        out = {}
        for i, s in enumerate(self.sp_info.names):
            f = self.far_year[(self.sp == i) & (self.n.sum(1) > 0)] / 1000.0
            if len(f):
                out[s] = (round(float(np.median(f)), 1), round(float(np.percentile(f, 90)), 1))
        self.far_year[:] = 0.0
        self.x_year, self.z_year = self.x.copy(), self.z.copy()
        return out

    # ------------------------------------------------------------------ viewer
    def picture(self, bins=64):
        """Herds merged into a bins x bins map grid for drawing: rows of count-weighted mean x, z, animal
        count and kind (0 grazer, 1 browser) for each occupied square."""
        if not len(self.hid):
            return np.zeros((0, 4), np.float64)
        nkey = 2 * bins * bins
        cnt, sx, sz = np.zeros(nkey), np.zeros(nkey), np.zeros(nkey)
        _picture(self.x, self.z, self.n, self.sp_info.group[self.sp].astype(np.int64), self.HALF, bins, cnt, sx, sz)
        k = np.nonzero(cnt > 0)[0]
        return np.stack([sx[k] / cnt[k], sz[k] / cnt[k], cnt[k], k // (bins * bins)], axis=1)
