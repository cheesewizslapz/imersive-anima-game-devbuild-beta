"""Living-world simulation, thin slice v1, running on a Land v2 world (land_adapter.py).

Founders have the initial skills configured in CFG.dawn. Choices, learning and
social behaviour are partial models, with known shortcuts documented in the
autonomy audit; this build is not yet the full agreed autonomous simulation.

Time: one tick = one day. A year is 365 days (4 seasons of a quarter each).
Food is counted in person-days (1.0 = what one adult eats in a day).
"""
import math
from collections import defaultdict, deque

import numpy as np

from knowledge import CATALOG, NAMES, RATE
from land_adapter import LandMap, YEAR
from sim_rng import Streams
import sim_ledger as SL
import physics as ph
from herds import Herds
from hunting import expected_return
from foraging import ForageExperience, plan_trip
from action_time import DayTime
from simulation_mode import LEGACY, NATURE, require_mode

CFG = dict(
    bands=SL.get("bands"), band_min=SL.get("band_size")[0], band_max=SL.get("band_size")[1],
    radius_cells=ph.cells(ph.FORAGE_RADIUS_M),   # SOURCED daily foraging radius (physics.py)
    frame_every=6,            # days between recorded viewer frames
    herd_bins=40,             # viewer: herds are drawn merged into this many squares a side (drawing only)
    think_every=7,            # an untroubled person re-decides at most this often
    # Implemented starting skills. The agreed modern-human founders also need the
    # later decision sheet's starting skills and dogs; those gaps remain in the audit.
    dawn=("fire", "stone_tools", "spear", "cordage", "sewing", "shelter"),
)
POS_UNIT = 8     # metres per stored position step (Int16 holds +/-262 km); was raw metres, which overflowed past 32 km
TASKS = ("water", "forage", "hunt", "fish", "wood", "preserve", "build",
         "craft", "heal", "teach", "farm", "scout", "rest")
BRANCH = {"forage": "gathering", "hunt": "hunting", "fish": "fishing", "wood": "woodcraft",
          "preserve": "keeping", "build": "building", "craft": "making", "heal": "healing",
          "teach": "teaching", "farm": "farming", "scout": "wandering", "water": "hauling"}
SYL = ["ka", "lo", "mi", "ra", "to", "su", "ne", "va", "ri", "do", "an", "el", "or", "u",
       "ba", "ti", "sa", "ke", "mo", "li", "ga", "ze", "pa", "yu", "ha", "ro", "fen", "ash"]


def mkname(rng):
    n = rng.choice((2, 2, 3))
    s = "".join(rng.choice(SYL) for _ in range(n))
    return s.capitalize()


# ---------------------------------------------------------------------------
class Memory:
    """A private lifetime memory with a cue index (instant recall, no sifting).

    Deep store: up to 400 events. Each event carries tags; the index maps
    tag -> recent events, so recalling 'winter_hunger' is a direct jump.
    Strength fades with time; big events fade slower.
    """
    __slots__ = ("events", "index", "foraging")
    CAP = 400

    def __init__(self):
        self.events = deque(maxlen=self.CAP)
        self.index = defaultdict(lambda: deque(maxlen=24))
        self.foraging = deque(maxlen=SL.get("forage.memory_visits"))

    def add(self, day, tag, weight=1.0, who=None, where=None):
        ev = (day, tag, weight, who, where)
        self.events.append(ev)
        self.index[tag].append(ev)

    def recall(self, tag, day, half_life_years=6.0):
        """How strongly this cue lights up right now (0 = nothing)."""
        s = 0.0
        for d, _, w, _, _ in self.index.get(tag, ()):
            s += w * 0.5 ** ((day - d) / (half_life_years * YEAR))
        return s

    def about(self, tag):
        return list(self.index.get(tag, ()))


class Person:
    __slots__ = ("id", "name", "trek", "sex", "age", "alive", "band", "health", "reserve",
                 "thirst", "sick", "immune", "temper", "drive", "soul", "know", "mem",
                 "rel", "partner", "mother", "father", "kids", "anc", "task", "cell",
                 "next_think", "rep", "share_hist", "role", "born", "frail", "injured",
                 "unpaired_days", "label", "evac", "quar", "sick_t", "sick_len", "harm", "wcost", "forage_plan", "time")

    def __init__(self, pid, name, sex, age, band, temper, drive, day, mother=None, father=None):
        self.id, self.name, self.sex, self.age = pid, name, sex, age
        self.alive, self.band = True, band
        self.health, self.reserve, self.thirst = 1.0, 20.0, 0
        self.sick, self.immune = 0.0, -1
        self.temper = temper     # [bold, kind, greed, curious, patient]
        self.drive = drive       # [survive, continue]
        self.soul = defaultdict(float)
        self.know = {}           # discovery key -> proficiency 0..1
        self.mem = Memory()
        self.forage_plan = None
        self.rel = {}            # person id -> -1..1
        self.partner = None
        self.mother, self.father = mother, father
        self.kids = []
        self.anc = set()         # parents and grandparents (for kin checks)
        self.task, self.cell = "rest", None
        self.trek = None
        self.next_think = 0
        self.rep = 0.0
        self.share_hist = 0.5    # running average share of what they give to others
        self.role = None
        self.born = day
        self.frail = 0.0
        self.injured = 0
        self.unpaired_days = 0
        self.label = ""
        self.evac = False
        self.quar = False
        self.sick_t = 0
        self.sick_len = 0
        self.harm = None         # last thing that hurt them (for the cause of death)
        self.wcost = 0.0         # today's water travel, for diagnostics; time is the authoritative account
        self.time = DayTime(day)

    # temperament shortcuts
    @property
    def bold(self): return self.temper[0]
    @property
    def kind(self): return self.temper[1]
    @property
    def greed(self): return self.temper[2]
    @property
    def curious(self): return self.temper[3]
    @property
    def patient(self): return self.temper[4]

    def working(self):
        return self.age >= 10 and self.health > 0.25 and not self.injured

    def eat_need(self):
        return 0.4 if self.age < 5 else (0.7 if self.age < 12 else 1.0)


class Band:
    def __init__(self, bid, name, r, c, day, parent=None, hue=None):
        self.id, self.name = bid, name
        self.r, self.c = r, c
        self.members = []
        self.parent = parent
        self.hue = hue if hue is not None else (bid * 47) % 360
        self.founded = day
        self.alive = True
        self.common = {"fresh": 0.0, "pres": 0.0, "hides": 0.0, "wood": 10.0, "pots": 0.0, "clothes": 0.0}
        self.hstore = defaultdict(lambda: {"fresh": 0.0, "pres": 0.0})
        self.huts = 0.0
        self.has_pit = False
        self.has_well = False
        self.has_latrine = False
        self.fields = []           # (r, c) cells under fields
        self.leader = None
        self.council = []
        self.relations = defaultdict(float)
        self.contacts = set()
        self.quarantine = False
        self.evacuated = False
        self.outbreak_day = None
        self.outbreak_deaths = 0
        self.settled_days = 0
        self.water_mode = "river"
        self.sites = {}            # remembered camp sites (r,c) -> score, from scouts
        self.herd_seen = None      # herds the band has seen: arrays hid, day, x, z, meat, app, sp (newest per herd)
        self.kills = defaultdict(int)   # big animals killed, by species
        self.history = []
        self.medium = None
        self.trades = 0
        self.mismatch = 0
        self.births = 0
        self.dead = defaultdict(int)
        self.dest = None           # (r, c) while the band walks to a new camp
        self.walked_km = 0.0


# ---------------------------------------------------------------------------
class Sim:
    def __init__(self, seed=7, cfg=None, world=None, size_m=220_000.0, years=200, *, mode=None):
        """seed: the run seed (land and people). world: a ready LandMap to reuse (tests), else one is
        built from the seed at size_m metres a side. years: how many years of weather to pre-draw."""
        self.mode = require_mode(mode)
        self.cfg = dict(CFG, **(cfg or {}))
        if self.mode == NATURE:
            self.cfg["bands"] = 0
        self.seed = seed
        self.R = Streams(seed)          # one random stream per purpose (sim_rng.py)
        self.world = world if world is not None else LandMap(seed=seed, size_m=size_m, years=years)
        self.N, self.CELL = self.world.N, self.world.CELL
        # the run starts on a day of the year drawn from the seed (decision, Oct 15): some worlds open in
        # winter, some in summer, never chosen by hand; self.day counts calendar days, so day % YEAR stays
        # the day of the year everywhere
        self.start_day = int(self.R.np("start_day").integers(0, YEAR))
        self.day = self.start_day
        self.rain = self.world.rain()
        self.stats = defaultdict(int)   # running counts: births, moves, splits, arrivals
        self.travellers = []            # people walking between bands (no teleports)
        self.people = {}
        self.bands = []
        self.next_pid = 1
        self.events = []        # chronicle: (day, band id, kind, text)
        self.frames = []
        self.first_disc = {}    # discovery -> (day, band)
        self.deaths = defaultdict(int)
        R = self.cfg["radius_cells"]
        yy, xx = np.mgrid[-R:R + 1, -R:R + 1]
        m = (yy ** 2 + xx ** 2) <= R * R
        self.disk = (yy[m], xx[m])
        # big game lives as moving herds (herds.py, decision E1 route A); built before people arrive
        self.herds = Herds(self.world, self.R, self.start_day)
        self.herd_frames = []   # viewer: (day, herd markers) every frame
        self._seed_bands()

    # ------------------------------------------------------------------ setup
    def _rand_temper(self):
        return np.clip(self.R.np("people").normal(0.5, 0.18, 5), 0, 1)

    def _seed_bands(self):
        """Place the founding bands on dry, flat land with fresh water inside the daily foraging radius.

        Candidate cells are tried in a seeded random order; a band is placed only if its foraging
        range does not overlap another band's (2 x radius apart). The loop is bounded: if the map
        cannot hold all the bands, it says how many fit and carries on with those (spacing is never
        shrunk to squeeze more in).
        """
        if self.cfg["bands"] == 0:
            self.place_note = "No founding people requested."
            return
        w = self.world
        rng = self.R.placement
        R = self.cfg["radius_cells"]
        ok = w.habitable & (w.dist_fresh <= ph.FORAGE_RADIUS_M)
        rr, cc = np.nonzero(ok)
        placed = []
        if len(rr):
            order = self.R.np("placement").permutation(len(rr))[:SL.get("place_max_tries")]
            for i in order.tolist():
                r, c = int(rr[i]), int(cc[i])
                if all(math.hypot(r - a, c - b2) > 2 * R for a, b2 in placed):
                    placed.append((r, c))
                    if len(placed) >= self.cfg["bands"]:
                        break
        self.place_note = (f"placed {len(placed)} of {self.cfg['bands']} bands "
                           f"({len(rr)} candidate cells with fresh water within {ph.FORAGE_RADIUS_M / 1000:.2f} km)")
        if len(placed) < self.cfg["bands"]:
            self._event(None, "placement", "Only " + self.place_note + ": the map cannot hold more at this spacing")
        for i, (r, c) in enumerate(placed):
            b = Band(i, mkname(self.R.names), r, c, 0)
            self.bands.append(b)
            n = rng.randint(self.cfg["band_min"], self.cfg["band_max"])
            fat0 = self._fat_days(SL.get("start_fat_frac"))
            spread = SL.get("start_fat_spread")
            for _ in range(n):
                age = max(0.0, min(60.0, rng.gauss(22, 13)))
                p = self._new_person(b, rng.choice("FM"), age, self._rand_temper(), np.array([1.0, 1.0]))
                p.reserve = fat0 * p.eat_need() * rng.uniform(1 - spread, 1 + spread)
                for k in self.cfg["dawn"]:
                    p.know[k] = 1.0
            # founders: pair some adults (they arrive as families, not strangers)
            self._pair_up(b, initial=True)
            self._founder_families(b, rng)
            self._event(b, "found", f"{b.name}: a band of {n} people makes camp, with only the dawn skills")
            b.water_mode = self._water_mode(b)

    def _founder_families(self, b, rng):
        """Founders arrive as families (sim_ledger founder_families): each founding child gets a mother
        among the founding women old enough to be hers, and her partner as father. A child with no
        possible mother stays without parents."""
        lo, hi = SL.get("mother_age_gap")
        kids = [p for p in b.members if p.age < 14]
        for k in kids:
            moms = [q for q in b.members if q.sex == "F" and lo <= q.age - k.age <= hi and q.age >= 16]
            if not moms:
                continue
            m = rng.choice(moms)
            k.mother = m.id
            m.kids.append(k.id)
            k.anc = {m.id}
            if m.partner is not None:
                k.father = m.partner
                k.anc.add(m.partner)
                self.people[m.partner].kids.append(k.id)
            k.rel[m.id] = m.rel[k.id] = 0.9

    @staticmethod
    def _fat_days(frac):
        """Adult days of food energy in a body holding this share of its mass as fat (sim_ledger)."""
        return SL.get("adult_mass_kg") * frac * SL.get("fat_kcal_per_kg") / SL.get("kcal_per_person_day")

    def _new_person(self, band, sex, age, temper, drive, mother=None, father=None):
        p = Person(self.next_pid, mkname(self.R.names), sex, age, band, temper, drive, self.day, mother, father)
        self.next_pid += 1
        self.people[p.id] = p
        band.members.append(p)
        if mother:
            p.mother, p.father = mother.id, father.id
        return p

    # ------------------------------------------------------------------ helpers
    def _event(self, band, kind, text):
        self.events.append((self.day, band.id if band else -1, kind, text))

    def season(self):
        return min(3, (self.day % YEAR) * 4 // YEAR)

    def _water_mode(self, b):
        w = self.world
        if b.has_well:
            return "well"
        d = w.dist_fresh[b.r, b.c]
        ds = w.dist_water[b.r, b.c]
        if d <= 500:
            return "river"
        if ds <= 400 and w.stagnant[max(0, b.r - 6):b.r + 7, max(0, b.c - 6):b.c + 7].any():
            return "stagnant"
        if self._haul_trips(d) >= 1:
            return "fetch"
        return "rain"

    @staticmethod
    def _haul_trips(dist_m):
        """Round trips to fresh water one hauler can walk in a day's march (water container known at
        start, decision C4)."""
        return int(SL.get("water.march_km_day") * 1000.0 // max(1.0, 2.0 * dist_m))

    def _catch(self, b):
        rr, cc = self.disk[0] + b.r, self.disk[1] + b.c
        ok = (rr >= 0) & (rr < self.N) & (cc >= 0) & (cc < self.N)
        return rr[ok], cc[ok]

    def knows(self, b, key):
        return any(key in p.know for p in b.members if p.alive)

    def kin_r(self, a, b):
        """Rough relatedness: 0.5 parent/sibling, 0.125 cousin-level, 0 otherwise."""
        if a.id in (b.mother, b.father) or b.id in (a.mother, a.father):
            return 0.5
        if a.mother and a.mother == b.mother:
            return 0.5
        if a.anc & b.anc:
            return 0.125
        return 0.0

    # ------------------------------------------------------------------ main loop
    def step(self):
        """One day for the whole world: the land regrows, every band lives its day (in a fresh random
        order each day, so no band always eats first), travellers walk, contacts happen."""
        # Includes older loaded objects, which have no mode. Reject before mutation.
        mode = require_mode(getattr(self, "mode", None))
        if mode == NATURE and (self.people or self.bands or self.travellers):
            raise RuntimeError("Nature-only runs cannot contain people, bands or travellers")
        d = self.day
        doy = d % YEAR
        self.world.regrow(d)
        self.herds.day(d)
        if doy == 0:
            self.rain = self.world.rain()
            cold = min(self.world.year_temp_anom(m) for m in range(12))
            if cold < -2 * 1.2:
                self._event(None, "weather", f"Year {d // YEAR}: a hard year is coming ({cold:+.1f} C in its coldest-anomaly month)")
            if self.rain < 0.6:
                self._event(None, "weather", f"Year {d // YEAR}: drought, the land gives little")
        if mode == LEGACY:
            order = [b for b in self.bands if b.alive]
            self.R.order.shuffle(order)
            for b in order:
                self._band_day(b, doy)
            self._walk_travellers()
            if d % 10 == 0:
                self._contacts_and_encounters()
        if d % self.cfg["frame_every"] == 0:
            self._record()
        self.day += 1

    def _walk_travellers(self):
        """People walking alone to another band. They eat from their own body fat on the road."""
        keep = []
        for t in self.travellers:
            p = t["p"]
            p.reserve -= p.eat_need()
            if p.reserve <= 0:
                p.reserve = 0
                p.health -= 0.06
            p.age += 1 / YEAR
            if p.health <= 0:
                p.alive = False
                self.deaths["hunger on the road"] += 1
                self.stats["traveller_deaths"] += 1
                continue
            t["days"] -= 1
            if t["days"] > 0:
                keep.append(t)
                continue
            o = t["to"]
            if o.alive and o.members:
                o.members.append(p)
                p.band = o
                p.cell = None
                p.next_think = self.day
                self.stats["arrivals"] += 1
            else:
                p.alive = False
                self.deaths["alone, band gone"] += 1
        self.travellers = keep

    # ------------------------------------------------------------------ band day
    def _band_day(self, b, doy):
        w = self.world
        b.members = [p for p in b.members if p.alive]
        if not b.members:
            b.alive = False
            self._event(b, "extinct", f"{b.name} is gone. The last of them died.")
            return
        if b.dest is not None:
            self._walk_band(b)
        else:
            b.settled_days += 1
        season = w.season(b.r, b.c, doy)
        rr, cc = self._catch(b)
        avail = {
            "forage": float(w.forage[rr, cc].sum()),
            "game": float(w.game[rr, cc].sum()),
            "fish": float(w.fish[rr, cc].sum()),
            "wood": float(w.wood[rr, cc].sum()),
        }
        herd_idx, herd_biomass = self._herds_in_view(b)
        avail["herds"] = float(self.herds.meat_pd(herd_idx).sum()) if len(herd_idx) else 0.0
        temp = w.temperature(b.r, b.c, doy)
        people = b.members
        n = len(people)
        workers = [p for p in people if p.working() and not p.evac]
        stock_days = (sum(h["fresh"] + h["pres"] for h in b.hstore.values())
                      + b.common["fresh"] + b.common["pres"]) / max(1, n)
        pres_days = (sum(h["pres"] for h in b.hstore.values()) + b.common["pres"]) / max(1, n)
        sick_n = sum(1 for p in people if p.sick > 0)
        b.water_mode = self._water_mode(b)
        ctx = dict(avail=avail, temp=temp, n=n, stock=stock_days, pres=pres_days, season=season,
                   doy=doy, sick=sick_n, nworkers=max(1, len(workers)), rr=rr, cc=cc,
                   winter=w.is_winter(b.r, b.c, doy), herds=herd_idx)
        ctx["hunt_area_km2"] = len(rr) * self.CELL ** 2 / 1e6
        small_biomass = avail["game"] * SL.get("kcal_per_person_day") / SL.get("game.kcal_per_kg_live")
        ctx["hunt_E"] = expected_return(herd_biomass + small_biomass, ctx["hunt_area_km2"])
        ctx["night_risk"] = self._night_risk(b, temp, doy)
        # count of workers per task last time (crowding of a resource)
        load = defaultdict(int)
        for p in workers:
            load[p.task] += 1
        ctx["load"] = load

        # Decide first so today's hauling participation is known. Water trips
        # then consume today's time before other work, never tomorrow's time.
        for p in people:
            self._day_time(p)
        self.R.order.shuffle(workers)
        for p in workers:
            if self.day >= p.next_think or self._alarmed(p, ctx):
                self._decide(p, b, ctx)
        self._drink(b, ctx)
        for p in workers:
            self._work(p, b, ctx)
        for p in people:
            if p.injured:
                p.injured -= 1
        # 2. eat, drink, keep warm
        self._consume(b, ctx)
        # 3. sickness, outbreak response
        self._sickness(b, ctx)
        # 4. discovery and learning
        self._discover_and_learn(b, ctx)
        # 5. lifecycle
        self._lifecycle(b, ctx)
        # 6. band-level emergent politics, every 10 days
        if self.day % 10 == b.id % 10:
            self._leadership(b)
            self._consider_move(b, ctx)
            self._consider_split(b)
        if self.day % YEAR == b.id % YEAR:
            self._yearly(b)
        # storage rot
        # fresh food rots fast when warm and barely at all when frozen (physics, by actual air temperature)
        rot_f = 0.04 * min(1.0, max(0.075, (ctx["temp"] + 5) / 10))
        rot_p = 0.0012 / (4 if self.knows(b, "pemmican") else 1) / (2 if (b.has_pit and b.dest is None) else 1)
        for h in list(b.hstore.values()) + [b.common]:
            h["fresh"] *= (1 - rot_f)
            h["pres"] *= (1 - rot_p)

    def _alarmed(self, p, ctx):
        """Wake from 'couch mode' only when something changes."""
        return (p.reserve < 5 or p.thirst > 0 or ctx["sick"] > 0 and p.task != "heal" and p.kind > 0.6
                or ctx["doy"] % 30 == 0)

    # ------------------------------------------------------------------ deciding
    def _decide(self, p, b, ctx):
        """Utility thinking: score each option against own drive, needs and memory."""
        rng = self.R.decide
        surv, cont = p.drive
        n = ctx["n"]
        season = ctx["season"]
        mem = p.mem
        # how much food do I think we need before winter? (foresight + memory of past hunger)
        winter_fear = mem.recall("winter_hunger", self.day)
        target = 8 + 25 * p.patient + 30 * min(2.0, winter_fear)
        if season in (1, 2):   # summer, autumn: look ahead to winter
            target += 15 + 25 * p.patient
        kids = sum(1 for k in p.kids if self.people[k].alive and self.people[k].age < 12)
        food_urg = max(0.05, 1 - ctx["stock"] / max(1, target)) * (surv + 0.4 * cont * min(3, kids))
        if p.reserve < 6:
            food_urg += 1.0
        av, load = ctx["avail"], ctx["load"]
        tool = 1.2 if "stone_tools" in p.know else 1.0
        sk = lambda br: 1 + min(0.6, p.soul.get(br, 0) / 250.0)

        def per_worker(res, task):
            return av[res] / (load[task] + 1)

        s = {}
        # No live plant-stock read in the choice: personal returns or an uncertain
        # exploratory estimate. Other tasks' hidden-information gaps remain open.
        trip = self._plan_forage(p, b, ctx)
        s["forage"] = food_urg * (trip.expected_food if trip else 0.)
        winter = ctx["winter"]
        # One return estimate for all game; no fixed small-game payout to outbid real herds.
        s["hunt"] = food_urg * ctx["hunt_E"] * self._spear(p) * sk("hunting") * (0.7 + 0.6 * p.bold)
        fishm = (1.6 if "fish_net" in p.know else 1) * (1.3 if "boat" in p.know else 1) * (0.5 if winter else 1)
        s["fish"] = food_urg * min(3.0, per_worker("fish", "fish") / 20) * fishm * sk("fishing")
        # water hauling
        need_fetch = b.water_mode in ("fetch",)
        haulers = load["water"] - (1 if p.task == "water" else 0)   # the others already hauling
        if need_fetch:
            per = self._haul_trips(self.world.dist_fresh[b.r, b.c]) * SL.get("water.carry_l") / SL.get("water.drink_l_day")
            s["water"] = 2.5 * max(0, 1 - haulers * per / n) * surv
        else:
            s["water"] = 0.0
        if b.water_mode == "rain" and b.common["pots"] < n / 4 and "pottery" in p.know:
            s["craft"] = 1.5
        # wood for fire and building
        wood_days = b.common["wood"] / max(1, n / 5)
        if "fire" in p.know:
            need_w = 30 if season in (2, 3) else 10
            cold_fear = 1 + (2.5 * surv if (season in (2, 3) or ctx["temp"] < 2) else 0) + p.mem.recall("cold", self.day, 3)
            s["wood"] = max(0.05, 1 - wood_days / need_w) * 1.5 * tool * cold_fear / (1 + 0.15 * load["wood"])
            # a night that would bring hypothermia before dawn without a fire, and not enough wood for
            # tonight: fuel is weighed against the best food task by how many times over the night is
            # lethal (night length / hours to hypothermia; sim_ledger cold.*)
            if ctx["night_risk"] > 1:
                best_food = max(s.get("forage", 0), s.get("hunt", 0), s.get("fish", 0))
                s["wood"] = max(s["wood"], best_food * ctx["night_risk"] / (1 + 0.15 * load["wood"]))
        # keeping food for winter (only if drying is known)
        if "drying" in p.know and season in (1, 2):
            fresh = b.hstore[self._hid(p)]["fresh"] + b.common["fresh"]
            pres_target = (30 + 30 * min(2.0, winter_fear)) * (0.5 + p.patient)
            s["preserve"] = (max(0, 1 - ctx["pres"] / pres_target) * 2.0 * min(1, fresh / 10)) * (0.6 + p.patient)
        # building huts
        if "shelter" in p.know:
            hh = len({self._hid(q) for q in b.members})
            s["build"] = max(0, 1 - b.huts / max(1, hh)) * (1.4 if season in (2, 3) else 0.7)
        if "sewing" in p.know and (b.common["hides"] >= 2) and b.common["clothes"] < n:
            s["craft"] = max(s.get("craft", 0), 0.9 * (1.4 if season in (2, 3) else 0.6))
        # healing: kind people, or those with healing skill, tend the sick
        if ctx["sick"]:
            s["heal"] = min(1.5, ctx["sick"] / 3) * (0.4 + p.kind) * sk("healing") * (1.3 if "herbs" in p.know else 1)
        # teaching: patient elders with knowledge and young people around
        young = sum(1 for q in b.members if 8 <= q.age < 20)
        if p.age > 30 and young and len(p.know) >= 2:
            s["teach"] = 0.25 * p.patient * len(p.know) / 4 * min(1, young / 5) * sk("teaching")
        # farming
        if "planting" in p.know:
            s["farm"] = (0.8 if season in (0, 1) else 0.3) * (1.5 if b.settled_days > YEAR else 0.6) * sk("farming") * (1 + food_urg)
        # wandering to scout new land or other people: curious, unpaired, or restless
        lonely = 1 if (p.partner is None and p.age >= 16 and p.unpaired_days > 60) else 0
        starving = ctx["stock"] < 1 and p.reserve < 12
        s["scout"] = (0.08 * p.curious + 0.6 * lonely * cont + (0.5 if b.water_mode in ("rain", "stagnant") else 0)
                      + (0.8 * surv * (0.5 + p.curious) / (1 + load["scout"]) if starving else 0))
        s["rest"] = 0.05 + (1.0 - p.health)
        # personal leanings: the soul tree pulls people back to what they know
        tot = sum(p.soul.values()) + 1
        for t in s:
            br = BRANCH.get(t)
            if br:
                s[t] *= 1 + 0.5 * p.soul.get(br, 0) / tot
            s[t] *= rng.uniform(0.85, 1.15)
        best = max(s, key=s.get)
        # the body's thirst drive overrides every other plan (sim_ledger thirst_overrides)
        if p.thirst > 0 and s.get("water", 0) > 0:
            best = "water"
        load = ctx["load"]
        load[p.task] = max(0, load[p.task] - 1)
        load[best] += 1
        if best != p.task:
            p.cell = None
            p.trek = None
        p.task = best
        p.next_think = self.day + self.cfg["think_every"]

    def _hid(self, p):
        """Household id: a pair shares one; children eat with their mother."""
        if p.partner is not None:
            return min(p.id, p.partner)
        if p.age < 14 and p.mother and self.people[p.mother].alive and self.people[p.mother].band is p.band:
            return self._hid(self.people[p.mother])
        return p.id

    # ------------------------------------------------------------------ working
    def _day_time(self, p):
        if p.time.day != self.day:
            p.time = DayTime(self.day)
            p.wcost = 0.
        return p.time

    def _forage_capacity(self, p):
        fitness = (0.5 if p.age < 14 else (0.7 if p.age > 60 else 1.0)) * (0.5 + 0.5 * p.health)
        tool = 1.2 if "stone_tools" in p.know else 1.0
        skill = 1 + min(0.6, p.soul.get("gathering", 0) / 250.0)
        return SL.get("forage.person_days_per_worker_day") * tool * skill * fitness

    def _plan_forage(self, p, b, ctx):
        available = self._day_time(p).remaining
        old = p.forage_plan
        if (old is not None and old.day == self.day and old.camp == (b.r, b.c)
                and abs(old.travel_fraction + old.collect_fraction - available) < 1e-12):
            return old
        p.forage_plan = plan_trip(
            p.mem.foraging, day=self.day, camp=(b.r, b.c), rr=ctx["rr"], cc=ctx["cc"],
            cell_m=self.CELL, available=available, capacity=self._forage_capacity(p),
            travel_m_per_day=SL.get("forage.travel_m_per_day"), curiosity=p.curious, rng=self.R.forage)
        return p.forage_plan

    def _forage_day(self, p, b, ctx):
        trip = self._plan_forage(p, b, ctx)
        if trip is None:
            p.cell = None
            return
        p.cell = trip.cell
        budget = self._day_time(p)
        budget.spend("forage_travel", trip.travel_fraction)
        budget.spend("forage_collect", trip.collect_fraction)
        # World truth is consulted only after choosing and paying for the visit.
        got = self._take("forage", trip.cell, self._forage_capacity(p) * trip.collect_fraction)
        self._deposit(p, b, "fresh", got)
        p.mem.foraging.append(ForageExperience(trip, got))
        p.mem.add(self.day, "gathered_food" if got > 0 else "empty_forage", where=trip.cell)
        # Failed searching is practice too; merely assigning the task is not.
        p.soul["gathering"] += trip.collect_fraction
        if got < trip.expected_food:
            p.next_think = min(p.next_think, self.day + 1)

    def _work_cell(self, b, res, ctx):
        """Where a worker goes today: a spot in the band's range picked in proportion to what is there
        (people know their own range). The day's map of the range is made once per band per resource."""
        rr, cc = ctx["rr"], ctx["cc"]
        w = self.world
        arr = {"forage": w.forage, "game": w.game, "fish": w.fish, "wood": w.wood}.get(res)
        if arr is None:
            return (b.r, b.c)
        key = "cdf_" + res
        cdf = ctx.get(key)
        if cdf is None:
            cdf = ctx[key] = np.cumsum(arr[rr, cc], dtype=np.float64)
        if cdf[-1] <= 0:
            return (b.r, b.c)
        i = int(np.searchsorted(cdf, self.R.work.random() * cdf[-1], side="right"))
        i = min(i, len(cdf) - 1)
        return (int(rr[i]), int(cc[i]))

    def _take(self, res, cell, amount):
        """Take up to `amount` from cells around `cell` (5x5) and return what was got."""
        w = self.world
        arr = {"forage": w.forage, "game": w.game, "fish": w.fish, "wood": w.wood}[res]
        r, c = cell
        sl = arr[max(0, r - 2):r + 3, max(0, c - 2):c + 3]
        have = float(sl.sum())
        got = min(amount, have * 0.5)
        if have > 0:
            sl *= (1 - got / have)
        return got

    def _deposit(self, p, b, kind, amount):
        """Share-or-keep: the greed vs kindness choice, every time food comes in."""
        if amount <= 0:
            return
        g = p.greed
        trust = 0.0
        if b.leader and b.leader in p.rel:
            trust = p.rel[b.leader]
        f = min(1.0, max(0.0, 0.45 + 0.5 * (p.kind - g) + 0.2 * trust))
        b.common[kind] += amount * f
        b.hstore[self._hid(p)][kind] += amount * (1 - f)
        p.share_hist = 0.97 * p.share_hist + 0.03 * f

    def _work(self, p, b, ctx):
        t = p.task
        budget = self._day_time(p)
        if budget.remaining <= 0 or t == "water":
            # Water journeys and their practice are recorded by _drink.
            p.cell = None
            return
        if t == "forage":
            self._forage_day(p, b, ctx)
            return
        rng = self.R.work
        tool = 1.2 if "stone_tools" in p.know else 1.0
        eff = (0.5 if p.age < 14 else (0.7 if p.age > 60 else 1.0)) * (0.5 + 0.5 * p.health)
        work_time = budget.spend(t, budget.remaining)
        eff *= work_time
        br = BRANCH.get(t)
        sk = 1 + min(0.6, p.soul.get(br, 0) / 250.0) if br else 1
        season = ctx["season"]
        if t in ("hunt", "fish", "wood"):
            res = {"hunt": "game", "fish": "fish", "wood": "wood"}[t]
            # a new trip each day to wherever looks best in the range (a stripped patch is left behind)
            p.cell = self._work_cell(b, res, ctx)
            if t == "hunt":
                self._hunt_day(p, b, ctx, eff * sk)
                if rng.random() < 0.004 * (1.5 - p.bold) * (0.6 if "spear" in p.know else 1):
                    p.injured = 15
                    p.health -= 0.3
                    p.harm = "hunting injury"
                    p.mem.add(self.day, "hurt_hunting", 1.0)
            elif t == "fish":
                mult = (1.6 if "fish_net" in p.know else 1) * (1.3 if "boat" in p.know else 1) * (0.5 if ctx["winter"] else 1)
                got = self._take("fish", p.cell, 2.6 * mult * sk * eff)
                self._deposit(p, b, "fresh", got)
            else:
                got = self._take("wood", p.cell, 3.0 * tool * eff)
                b.common["wood"] += got
        elif t == "water":
            p.cell = None
        elif t == "preserve":
            # drying needs fire wood on hand (audit 35 row 20); pemmican no longer makes extra food (row 21)
            if b.common["wood"] >= 0.2:
                h = b.hstore[self._hid(p)]
                src = h if h["fresh"] >= 1 else b.common
                amt = min(src["fresh"], 4.0 * eff)
                src["fresh"] -= amt
                src["pres"] += amt * 0.8       # drying loses a little
                b.common["wood"] -= 0.2
        elif t == "build":
            if b.common["wood"] >= 1:
                b.common["wood"] -= 1
                b.huts += 0.1 * eff * sk
        elif t == "craft":
            if b.water_mode == "rain" and "pottery" in p.know:
                b.common["pots"] += 1.0 * eff
            elif b.common["hides"] >= 2 and "sewing" in p.know:
                b.common["hides"] -= 2
                b.common["clothes"] += 1
        elif t == "farm":
            if len(b.fields) < len([q for q in b.members if q.task == "farm"]) * 3:
                self._new_field(b)
        elif t == "heal":
            pass                      # healing effect applied in _sickness
        elif t == "teach":
            self._teach(p, b)
        elif t == "scout":
            self._scout(p, b, work_time)
        if br:
            p.soul[br] += work_time

    def _new_field(self, b):
        w = self.world
        best, bv = None, 0
        for _ in range(12):
            dr, dc = self.R.farm.randint(-6, 6), self.R.farm.randint(-6, 6)
            r, c = b.r + dr, b.c + dc
            if 0 <= r < self.N and 0 <= c < self.N and (r, c) not in b.fields and w.fertility[r, c] > bv and w.water_frac[r, c] < 0.2:
                best, bv = (r, c), w.fertility[r, c]
        if best and bv > 0.15:
            b.fields.append(best)
            w.farmed[best] = min(1.0, w.farmed[best] + 0.5)

    def _scout(self, p, b, work_time=1.):
        """A trek: walk out up to TREK_MAX_OUT_DAYS days (one march per day), then the same days back.
        The scout is away from foraging the whole time (that is the cost). Remembers good sites and
        meets any band whose foraging range they walk into."""
        w, rng = self.world, self.R.scout
        t = p.trek
        if t is None or p.cell is None:
            t = p.trek = dict(out=rng.randint(1, ph.TREK_MAX_OUT_DAYS), day=0, ang=rng.uniform(0, 2 * math.pi))
        t["day"] += work_time
        d, out = t["day"], t["out"]
        leg = d if d <= out else max(0, 2 * out - d)          # marches from camp
        step = ph.cells(ph.TREK_KM_PER_DAY * 1000)
        r = int(np.clip(b.r + math.sin(t["ang"]) * step * leg, 0, self.N - 1))
        c = int(np.clip(b.c + math.cos(t["ang"]) * step * leg, 0, self.N - 1))
        p.cell = (r, c)
        sx, sz = w.pos_of(r, c)
        self._remember_herds(b, self.herds.near(sx, sz, ph.FORAGE_RADIUS_M))     # what the scout sees
        self._forget_herds(b)
        if w.habitable[r, c]:
            score = self._site_score(r, c, b)
            b.sites[(r, c)] = score
            p.mem.add(self.day, "site", score, where=(r, c))
        for o in self.bands:
            if o is not b and o.alive and math.hypot(o.r - r, o.c - c) < self.cfg["radius_cells"] and o.id not in b.contacts:
                b.contacts.add(o.id)
                o.contacts.add(b.id)
                p.mem.add(self.day, "met_people", 1.0, who=o.id)
                self._event(b, "contact", f"{p.name} of {b.name} finds another people: {o.name}")
        if d >= 2 * out:                                       # back home
            p.trek = None
            p.cell = None
            p.next_think = self.day

    def _site_score(self, r, c, b=None):
        """How good a camp site looks: food in reach, water, warmth, crowding. Big game counts only as the
        band remembers it (sightings, staleness-weighted), never from the true herd positions."""
        w = self.world
        R = self.cfg["radius_cells"]
        sl = (slice(max(0, r - R), r + R + 1), slice(max(0, c - R), c + R + 1))
        herd_meat = 0.0
        if b is not None:
            x, z = w.pos_of(r, c)
            if (r, c) == (b.r, b.c):      # home: the herds in sight today
                herd_meat = float(self.herds.meat_pd(self.herds.near(x, z, ph.FORAGE_RADIUS_M)).sum())
            else:                         # elsewhere: what the band remembers
                herd_meat = self._remembered_herd_meat(b, x, z)
        food = w.forage[sl].sum() / 40 + (w.game[sl].sum() + herd_meat) / 20 + w.fish[sl].sum() / 15
        water = 1.0 if w.dist_fresh[r, c] <= 500 else (0.6 if w.dist_fresh[r, c] <= 2000 else 0.15)
        warmth = 1 + 0.05 * w.temp_mean[r, c]
        crowd = 1.0
        for o in self.bands:
            if o.alive:
                dd = math.hypot(o.r - r, o.c - c)
                if dd < 2 * R:
                    crowd *= 0.6 + 0.4 * dd / (2 * R)
        return food * water * warmth * crowd

    # ------------------------------------------------------------------ big game (herds.py)
    @staticmethod
    def _spear(p):
        """Kill chance factor for the hunter's weapon: 1 with the spear, else the hand-hunting ratio."""
        return 1.0 if "spear" in p.know else SL.get("hunt.no_spear_ratio")

    def _remember_herds(self, b, idx):
        """Put the herds `idx` (just seen) into the band's memory; the newest sighting of a herd replaces
        older ones."""
        if not len(idx):
            return
        H = self.herds
        new = dict(hid=H.hid[idx], day=np.full(len(idx), self.day, np.int64), x=H.x[idx], z=H.z[idx],
                   meat=H.meat_pd(idx).astype(np.float64), app=H.approach(idx), sp=H.sp[idx].astype(np.int64))
        old = b.herd_seen
        if old is not None and len(old["hid"]):
            stale = ~np.isin(old["hid"], new["hid"])
            new = {k: np.concatenate([new[k], old[k][stale]]) for k in new}
        b.herd_seen = new

    def _sighting_weight(self, mem):
        """How much each remembered sighting still counts (sim_ledger hunt.sighting_stale): in full until the
        herd could have walked out of the foraging radius, then by the share of where it could now be that
        lies inside it."""
        age = (self.day - mem["day"]).astype(np.float64)
        walk = np.maximum(age, 1e-9) * self.herds.sp_info.day_range[mem["sp"]]
        return np.where(age <= 0, 1.0, np.minimum(1.0, (ph.FORAGE_RADIUS_M / walk) ** 2))

    def _remembered_herd_meat(self, b, x, z):
        """Meat the band believes is on the hoof within the foraging radius of (x, z), from its memory of
        herds (scouts' and hunters' sightings, staleness-weighted)."""
        mem = b.herd_seen
        if mem is None or not len(mem["hid"]):
            return 0.0
        inr = (mem["x"] - x) ** 2 + (mem["z"] - z) ** 2 <= ph.FORAGE_RADIUS_M ** 2
        return float((mem["meat"][inr] * self._sighting_weight(mem)[inr]).sum())

    def _forget_herds(self, b):
        """Drop remembered sightings that no longer count (hunt.forget_weight)."""
        mem = b.herd_seen
        if mem is None or not len(mem["hid"]):
            return
        keep = self._sighting_weight(mem) >= SL.get("hunt.forget_weight")
        if not keep.all():
            b.herd_seen = {k: v[keep] for k, v in mem.items()}

    def _herds_in_view(self, b):
        """Nearby herds and approach-weighted live biomass expected from sightings.

        Remembered animals can motivate a search but cannot supply a kill.
        """
        x, z = self.world.pos_of(b.r, b.c)
        H = self.herds
        idx = H.near(x, z, ph.FORAGE_RADIUS_M)
        if len(idx):
            biomass = H.grown(idx) * H.sp_info.mass[H.sp[idx]] * H.approach(idx)
            return idx, float(biomass.sum())
        self._forget_herds(b)
        mem = b.herd_seen
        if mem is None or not len(mem["hid"]):
            return idx, 0.0
        inr = (mem["x"] - x) ** 2 + (mem["z"] - z) ** 2 <= ph.FORAGE_RADIUS_M ** 2
        sp = mem["sp"][inr]
        grown = mem["meat"][inr] / H.sp_info.meat_pd[sp]
        biomass = grown * H.sp_info.mass[sp] * mem["app"][inr] * self._sighting_weight(mem)[inr]
        return idx, float(biomass.sum())

    def _hunt_day(self, p, b, ctx, effort):
        """One shared hunt budget, Poisson catches, and only meat actually removed.

        Herd animals are individuals; small game is still a fractional energy stock.
        Its catches are whole local mean animals, never a free fractional meal.
        Re-read stocks for each hunter so earlier hunters cannot sell the same prey twice.
        """
        H, w = self.herds, self.world
        idx = ctx["herds"]
        rr, cc = ctx["rr"], ctx["cc"]
        stock = w.game[rr, cc].astype(np.float64)
        if "hunt_small_pools" not in ctx:
            ctx["hunt_small_pools"] = np.unique(w.game_item_pd[rr, cc].astype(np.float64), return_inverse=True)
        item, pool = ctx["hunt_small_pools"]
        have = np.bincount(pool, weights=stock, minlength=len(item))
        # Pool equal prey units across the catchment: a low density must not make each
        # sub-animal cell unhuntable. These are still stocks, not located individuals.
        count = np.floor(np.divide(have, item, out=np.zeros_like(have), where=item > 0)).astype(np.int64)
        small = count * item
        app = H.approach(idx)
        grown = H.grown(idx)
        mass = H.sp_info.mass[H.sp[idx]]
        mpa = H.sp_info.meat_pd[H.sp[idx]]
        meat = grown * mpa * app
        weights = np.concatenate((meat, small))
        total = float(weights.sum())
        self.stats["hunting_days"] += 1
        if total <= 0 or effort <= 0:
            return 0.0
        biomass = float((grown * mass * app).sum())
        biomass += float(small.sum()) * SL.get("kcal_per_person_day") / SL.get("game.kcal_per_kg_live")
        expected = expected_return(biomass, ctx["hunt_area_km2"], effort * self._spear(p))
        units = np.concatenate((mpa, item))
        lam = np.divide(expected * weights / total, units, out=np.zeros_like(weights), where=units > 0)
        catches = self.R.np("hunt_catches").poisson(lam)
        got = 0.0
        for j, h in enumerate(idx.tolist()):
            for _ in range(min(int(catches[j]), int(grown[j]))):
                meat_got, species = H.strike(h, 1.0, self.R.hunt_big)
                if meat_got > 0:
                    got += meat_got
                    b.common["hides"] += 1.0
                    b.kills[species] += 1
                    self.stats["big_kills"] += 1
                    p.cell = w.cell_of(H.x[h], H.z[h])
        # Count-stock stays in floating point until route B, but catches are integer animals.
        killed = np.minimum(catches[len(idx):], count)
        taken = killed * item
        fraction = np.divide(taken, have, out=np.zeros_like(taken), where=have > 0)
        after = np.maximum(0.0, stock * (1.0 - fraction[pool])).astype(w.game.dtype)
        # Credit the exact representable stock loss (float32 rounding must not create food).
        got_small = float((w.game[rr, cc].astype(np.float64) - after.astype(np.float64)).sum())
        w.game[rr, cc] = after
        got += got_small
        self.stats["small_kills"] += int(killed.sum())
        self.stats["hunting_food_pd"] += got
        if len(idx):
            self._remember_herds(b, idx)
        if got_small > 0:
            j = int(np.argmax(stock * fraction[pool]))
            p.cell = (int(rr[j]), int(cc[j]))
        if got > 0:
            self._deposit(p, b, "fresh", got)
            p.rep += 0.02
        return got

    def _teach(self, p, b):
        learners = [q for q in b.members if 6 <= q.age < 25 and q.alive]
        if not learners:
            return
        rng = self.R.learn
        q = rng.choice(learners)
        missing = [k for k in p.know if k not in q.know]
        if missing:
            k = rng.choice(missing)
            if rng.random() < 0.5 * (0.5 + p.patient):
                q.know[k] = min(1.0, p.know[k] * rng.uniform(0.75, 1.0))
                p.rep += 0.03
                q.rel[p.id] = min(1, q.rel.get(p.id, 0) + 0.05)

    # ------------------------------------------------------------------ needs
    def _consume(self, b, ctx):
        """Eat, drink, keep warm.

        Body fat (p.reserve, in adult days of energy) is the only energy store in a body. A person
        whose household has food eats their need and, when there is more and they are below the fat
        limit, up to a little more, which is laid down as fat. Short days draw fat down. Nothing is
        added from nowhere (decision D1 replaces the old free +0.5).
        """
        rng = self.R.body
        n = ctx["n"]
        temp = ctx["temp"]
        has_fire = self.knows(b, "fire")
        cook = 1.1 if has_fire else 1.0
        fat_max = self._fat_days(SL.get("max_fat_frac"))
        extra_f = SL.get("extra_eat_frac")
        eff_store = SL.get("fat_store_efficiency")
        # households eat first from their own stores, then from the common store
        hh = defaultdict(list)
        for p in b.members:
            hh[self._hid(p)].append(p)
        hungry = []
        for hid, mem in hh.items():
            need = sum(p.eat_need() for p in mem)
            room = sum(max(0.0, min(extra_f * p.eat_need(), (fat_max * p.eat_need() - p.reserve) / eff_store))
                       for p in mem)
            want = need + room
            st = b.hstore[hid]
            got = 0.0
            for src in (st, b.common):
                for kind in ("fresh", "pres"):
                    take = min(src[kind], want - got)
                    if take > 0:
                        src[kind] -= take
                        got += take
            got *= cook
            if got < need * 0.999:
                hungry.append((hid, mem, need - got))
            # split what was actually eaten (shares add up to the total, audit 35 row 15)
            if got >= need:
                spare = got - need
                for p in mem:
                    p_room = max(0.0, min(extra_f * p.eat_need(), (fat_max * p.eat_need() - p.reserve) / eff_store))
                    extra = spare * p_room / room if room > 0 else 0.0
                    p.reserve = min(fat_max * p.eat_need(), p.reserve + extra * eff_store)
            else:
                # parents give children a bigger share first (drive to continue)
                wts = [p.eat_need() * (1.3 if p.age < 12 else 0.85) for p in mem]
                tw = sum(wts)
                for p, wt in zip(mem, wts):
                    share = got * wt / tw if tw else 0.0
                    p.reserve += share - p.eat_need()
        # the need-and-surplus test: does someone with plenty help a hungry family?
        if hungry:
            self._need_and_surplus(b, hh, hungry, ctx)
        # Drinking and its time cost already happened before today's work.
        # warmth: fire, huts, clothes, huddling
        prot = 4.0 + (10 if has_fire and b.common["wood"] > 0 else 0)
        hh_n = max(1, len(hh))
        prot += 8 * min(1.0, b.huts / hh_n)
        prot += 10 * min(1.0, b.common["clothes"] / max(1, n))
        eff_t = temp + prot
        if has_fire and temp < 10:
            b.common["wood"] = max(0.0, b.common["wood"] - 0.6 * hh_n * (1.5 if temp < -10 else 1))
        cold = max(0.0, -eff_t) / 30.0
        for p in b.members:
            # body
            if p.reserve <= 0:
                p.reserve = 0
                p.health -= 0.06
                if ctx["winter"] or ctx["season"] == 3:
                    p.mem.add(self.day, "winter_hunger", 0.3)
                else:
                    p.mem.add(self.day, "hunger", 0.2)
            if p.thirst >= 1:
                p.health -= 0.3 * p.thirst / 2
            if cold > 0:
                frailty = 1.6 if (p.age < 5 or p.age > 60) else 1.0
                p.health -= cold * 0.12 * frailty
                p.harm = "cold"
                if self.day % 15 == 0:
                    p.mem.add(self.day, "cold", min(1.0, cold * 3))
            if p.reserve > 5 and p.thirst == 0 and cold == 0 and p.sick == 0:
                p.health = min(1.0, p.health + 0.03)

    def _can_walk(self, p):
        """Able to walk to water on their own (drinking is not work)."""
        return p.age >= SL.get("walk_min_age") and p.health > SL.get("walk_min_health") and not p.evac

    def _drink(self, b, ctx):
        """Everyone who can walk goes to fresh water and drinks; the time is charged to them. Those who
        cannot walk get water from haulers first, then from kin who carry it to them, the walking time
        charged to the carrier. Anyone left without water goes thirsty."""
        rng = self.R.body
        n = ctx["n"]
        mode = b.water_mode
        # This phase is performed once per band-day, before other work.
        if ctx.get("water_done"):
            return
        ctx["water_done"] = True
        ctx["water_deliveries"] = []
        for p in b.members:
            self._day_time(p)
        drank = set()
        if mode in ("river", "fetch"):
            dist = float(self.world.dist_fresh[b.r, b.c])
            trip = 2.0 * dist / (SL.get("water.march_km_day") * 1000.0)     # share of a day per round trip
            per_trip = SL.get("water.carry_l") / SL.get("water.drink_l_day")  # people one trip waters
            # A carrier can bring water back on their own drinking trip. Extra
            # trips must be paid in full; unused capacity can serve another person.
            carried = {}
            delivered = set()
            needy = []
            for p in b.members:
                if self._can_walk(p) and trip <= p.time.remaining:
                    p.wcost += p.time.spend("water_trip", trip)
                    drank.add(p.id)
                    carried[p.id] = per_trip
                else:
                    needy.append(p)
            haulers = [p for p in b.members if p.task == "water" and p.working()
                       and p.id in drank] if mode == "fetch" else []
            for p in needy:
                kin_ids = [p.mother, p.father, p.partner] + p.kids
                # Receiving a drink does not make someone a carrier. Only a
                # person who completed a trip has a carried-water allocation.
                kin = [q for q in b.members if q.id in kin_ids and q.id in carried]
                candidates = haulers + [q for q in kin if q not in haulers]
                candidates = [q for q in candidates if carried[q.id] >= 1 or trip <= q.time.remaining]
                if candidates:
                    carrier = min(candidates, key=lambda q: (carried[q.id] < 1, q.wcost))
                    if carried[carrier.id] < 1:
                        carrier.wcost += carrier.time.spend("water_haul", trip)
                        carried[carrier.id] += per_trip
                    carried[carrier.id] -= 1
                    drank.add(p.id)
                    delivered.add(carrier.id)
                    ctx["water_deliveries"].append((carrier.id, p.id, SL.get("water.drink_l_day")))
            for p in b.members:
                if p.id in delivered:
                    p.soul["hauling"] += p.wcost
        else:
            if mode == "rain":
                ok_frac = min(1.0, (b.common["pots"] * 4 * self.rain) / max(1, n)) * (0.0 if ctx["winter"] and ctx["temp"] < -5 else 1) + (0.35 if ctx["winter"] else 0.0)
            else:
                ok_frac = 1.0       # well or standing water at camp
            for p in b.members:
                if rng.random() < min(1.0, ok_frac):
                    drank.add(p.id)
        for p in b.members:
            if p.id in drank:
                p.thirst = 0
            else:
                p.thirst += 1
                if p.thirst == 2:
                    p.mem.add(self.day, "thirst", 1.0)

    def _night_risk(self, b, temp, doy):
        """How many times over a night without fire would bring a sleeping person to hypothermia.

        Heat lost through clothing and still air, A x (skin - air) / (0.155 x clo), minus sleeping
        metabolic heat; the body's heat store down to 35 C core sets the hours until hypothermia.
        Returns night hours / those hours (above 1 = lethal before dawn), or 0 when fire would not
        help (fire unknown) or tonight's wood is already on hand. Numbers in sim_ledger cold.*.
        """
        if temp >= 10 or not self.knows(b, "fire"):
            return 0.0
        hh_n = max(1, len({self._hid(p) for p in b.members}))
        if b.common["wood"] >= 0.6 * hh_n * (1.5 if temp < -10 else 1):
            return 0.0
        m, h = SL.get("adult_mass_kg"), SL.get("cold.height_m") * 100.0
        area = 0.007184 * m ** 0.425 * h ** 0.725                         # Du Bois body surface, m2
        clothed = min(1.0, b.common["clothes"] / max(1, len(b.members)))
        clo = clothed * SL.get("cold.clo_clothed") + (1 - clothed) * SL.get("cold.clo_unsewn") + SL.get("cold.clo_air")
        air = temp + 8 * min(1.0, b.huts / hh_n)                          # hut warmth: existing sim rule (untagged)
        loss = area * (SL.get("cold.skin_c") - air) / (SL.get("cold.clo_m2k_w") * clo)
        gain = SL.get("cold.sleep_met") * SL.get("cold.met_w_m2") * area
        deficit = loss - gain
        if deficit <= 0:
            return 0.0
        store_j = (SL.get("cold.core_c") - SL.get("cold.hypothermia_c")) * m * SL.get("cold.tissue_j_kg_k")
        hours = store_j / deficit / 3600.0
        lat = self.world.land.climate.lat_rows_deg[b.r]
        night = 24.0 - float(self.world.land.climate.daylength_h(doy % YEAR + 1, float(lat)))
        return night / hours

    def _need_and_surplus(self, b, hh, hungry, ctx):
        rng = self.R.share
        rich = []
        for hid, mem in hh.items():
            st = b.hstore[hid]
            have = st["fresh"] + st["pres"]
            need = sum(p.eat_need() for p in mem)
            if have > need * 10:
                rich.append((hid, mem, have - need * 10))
        if not rich:
            return
        for hid, mem, short in hungry:
            ghid, gmem, _initial_spare = rng.choice(rich)
            # Earlier gifts can use up this household's surplus. Never promise
            # food using a stock snapshot taken before those gifts.
            st = b.hstore[ghid]
            spare = max(0.0, st["fresh"] + st["pres"] - sum(q.eat_need() for q in gmem) * 10)
            if spare <= 0 or ghid == hid:
                continue
            giver = max(gmem, key=lambda q: q.age if q.age >= 14 else -1)
            if giver.age < 14:
                continue
            closeness = np.mean([giver.rel.get(q.id, 0) for q in mem])
            kid_in_need = any(q.age < 12 for q in mem)
            g = giver.greed
            p_give = 0.35 + 0.6 * giver.kind - 0.6 * g + 0.3 * closeness + 0.2 * kid_in_need
            st = b.hstore[ghid]
            if rng.random() < p_give:
                amt = min(spare * 0.5, short * 5)
                take_f = min(st["fresh"], amt)
                st["fresh"] -= take_f
                take_p = min(st["pres"], amt - take_f)
                st["pres"] -= take_p
                b.hstore[hid]["fresh"] += take_f
                b.hstore[hid]["pres"] += take_p
                giver.rep += 0.1
                giver.share_hist = 0.9 * giver.share_hist + 0.1
                for q in mem:
                    q.rel[giver.id] = min(1.0, q.rel.get(giver.id, 0) + 0.25)
                    q.mem.add(self.day, "helped_by", 1.0, who=giver.id)
            else:
                giver.rep -= 0.08
                giver.share_hist = 0.9 * giver.share_hist
                for q in mem:
                    q.rel[giver.id] = max(-1.0, q.rel.get(giver.id, 0) - 0.3)
                    q.mem.add(self.day, "refused_by", 1.0, who=giver.id)

    # ------------------------------------------------------------------ sickness
    def _sickness(self, b, ctx):
        rng = self.R.sickness
        w = self.world
        n = ctx["n"]
        bad_water = b.water_mode == "stagnant" and not (self.knows(b, "pottery") and self.knows(b, "fire"))
        hh = max(1, len({self._hid(p) for p in b.members}))
        crowd = max(0.0, (n - 25) / 25) * (0.4 if b.has_latrine else 1.0) * (0.7 if b.huts >= hh else 1.0)
        infectious = [p for p in b.members if p.sick > 0 and p.sick_t > 2 and not p.quar]
        k = len(infectious)
        healers = [p for p in b.members if p.task == "heal" and p.working()
                   and self._day_time(p).spent("heal") > 0]
        care_time = sum(p.time.spent("heal") for p in healers)
        care = min(1.0, care_time * 4 / max(1, ctx["sick"] or 1))
        herb = any("herbs" in h.know for h in healers)
        for p in b.members:
            if p.sick > 0:
                # an illness runs its course: rises, peaks, fades (most people recover)
                p.sick_t += 1
                sev = math.sin(math.pi * min(1.0, p.sick_t / p.sick_len))
                p.sick = max(0.01, sev)
                p.health -= 0.02 * sev
                weak = (2.0 if (p.reserve <= 0 or p.thirst) else 1.0) * (1.8 if (p.age < 5 or p.age > 60) else 1.0) * (1 + p.frail)
                die = 0.006 * sev * weak * (1 - 0.4 * care) * (0.6 if herb else 1)
                if rng.random() < die:
                    p.health = -1
                    p.mem.add(self.day, "sick_death", 1)
                if p.sick_t >= p.sick_len:
                    p.sick = 0
                    p.sick_t = 0
                    p.quar = False
                    p.immune = self.day + 2 * YEAR
                continue
            if p.immune > self.day:
                continue
            risk = 0.00008 + (0.002 if bad_water else 0) + 0.0003 * crowd
            risk += 0.002 if p.reserve <= 0 else 0
            risk += 0.0015 if p.thirst else 0
            if not p.evac and k:
                risk += 0.12 * k / n * (0.25 if b.quarantine else 1) * (1 + crowd)
            if rng.random() < risk:
                p.sick = 0.01
                p.sick_t = 0
                p.sick_len = rng.randint(8, 20)
        # plague doctors: those tending the quarantined catch it more
        if b.quarantine:
            for h in healers:
                if h.role == "plague_doctor" and h.immune < self.day and h.sick == 0 and rng.random() < 0.01:
                    h.sick, h.sick_t, h.sick_len = 0.01, 0, rng.randint(8, 20)
        self._outbreak_response(b, ctx)

    def _outbreak_response(self, b, ctx):
        """Noticing bubbles up from anyone; the leader (if any) decides."""
        rng = self.R.sickness
        n = ctx["n"]
        sick = [p for p in b.members if p.sick > 0]
        frac = len(sick) / max(1, n)
        if b.outbreak_day is None:
            if len(sick) >= 5 and frac >= 0.15:
                # does anyone notice that this is spreading, not just bad luck?
                for p in b.members:
                    if p.age >= 14 and rng.random() < 0.08 * (1 + p.soul.get("healing", 0) / 50 + p.patient):
                        b.outbreak_day = self.day
                        b.outbreak_deaths = 0
                        p.mem.add(self.day, "outbreak", 2.0)
                        lead = self.people.get(b.leader) if b.leader else None
                        if lead and lead.alive:
                            lead.mem.add(self.day, "outbreak", 2.0)
                        self._event(b, "outbreak", f"{p.name} sees people coughing blood in {b.name}. Sickness is spreading.")
                        break
            return
        lead = self.people.get(b.leader) if b.leader else None
        decider = lead if (lead and lead.alive) else max(b.members, key=lambda q: q.rep)
        # isolation / quarantine
        if not b.quarantine and "isolation" in decider.know and frac > 0.05:
            b.quarantine = True
            for p in sick:
                p.quar = True
            vols = sorted([q for q in b.members if q.working() and q.sick == 0],
                          key=lambda q: -(q.kind + q.bold - q.soul.get("healing", 0) / 100))
            top_healer = max(b.members, key=lambda q: q.soul.get("healing", 0))
            for v in vols[:max(1, len(sick) // 4)]:
                if v is top_healer and len(vols) > 1:
                    continue           # the skilled healer is protected
                v.role = "plague_doctor"
                v.task = "heal"
                v.next_think = self.day + 30
            self._event(b, "quarantine", f"{decider.name} orders the sick of {b.name} kept apart; volunteers tend them")
        if b.quarantine:
            for p in sick:
                p.quar = True
        # evacuation of the young and old
        if (not b.evacuated and "evacuation" in decider.know and frac > 0.15):
            b.evacuated = True
            for p in b.members:
                if (p.age < 12 or p.age > 60) and p.sick == 0:
                    p.evac = True
            self._event(b, "evacuate", f"{b.name} sends its children and elders away to a clean camp")
        # last resort: a cold, bold leader may kill the sick to save the rest
        if (b.outbreak_deaths > 0.25 * (n + b.outbreak_deaths) and decider.kind < 0.3 and decider.bold > 0.6
                and frac > 0.2 and rng.random() < 0.1):
            killed = 0
            for p in sick:
                p.health = -1
                p.alive = False
                killed += 1
                self.deaths["culled"] += 1
                for kid in [p.mother, p.father, p.partner] + p.kids:
                    q = self.people.get(kid)
                    if q and q.alive:
                        q.mem.add(self.day, "grief", 3.0, who=p.id)
                        q.rel[decider.id] = -1.0
            decider.rep -= 1.5
            self._event(b, "cull", f"{decider.name} has {killed} sick of {b.name} put to death to stop the plague. The band will not forget.")
        # over?
        if not sick and self.day - b.outbreak_day > 10:
            b.outbreak_day = None
            b.quarantine = False
            for p in b.members:
                p.quar = False
                if p.role == "plague_doctor":
                    p.role = None
            if b.evacuated:
                b.evacuated = False
                for p in b.members:
                    p.evac = False
                self._event(b, "return", f"An emissary brings {b.name}'s children and elders home")
            self._event(b, "outbreak_end", f"The sickness in {b.name} has passed ({b.outbreak_deaths} dead)")

    # ------------------------------------------------------------------ discovery
    def _materials(self, b, ctx):
        w = self.world
        rr, cc = ctx["rr"], ctx["cc"]
        av = ctx["avail"]
        return {
            "wood": av["wood"] > 50, "stone": bool(w.stone[rr, cc].any()),
            "forage": av["forage"] > 20, "water": av["fish"] > 5 or w.dist_water[b.r, b.c] < 1500,
            "game": av["game"] + av.get("herds", 0.0) > 10, "clay": bool(w.clay[rr, cc].any()),
            "well_ground": bool(w.well_ok[b.r, b.c]), "fertile": float(w.fertility[rr, cc].max()) > 0.4,
        }

    def _pressure(self, p, b, ctx, tag):
        m = p.mem
        d = self.day
        if tag == "cold":
            return 0.2 + m.recall("cold", d, 2) + max(0.0, (8 - ctx["temp"]) / 4)
        if tag == "hunger":
            return 0.3 + m.recall("hunger", d, 2) + m.recall("winter_hunger", d, 3)
        if tag == "winter_hunger":
            return 0.05 + 1.5 * m.recall("winter_hunger", d, 4) + (0.3 if ctx["season"] == 2 else 0)
        if tag == "thirst":
            return 0.1 + m.recall("thirst", d, 3) + (0.8 if b.water_mode in ("rain", "fetch", "stagnant") else 0)
        if tag == "spoil":
            return 0.1 + (0.6 if ctx["stock"] > 10 else 0)
        if tag == "sickness":
            return 0.1 + m.recall("sick_death", d, 4) + (0.5 if ctx["sick"] else 0)
        if tag == "outbreak":
            return 2 * m.recall("outbreak", d, 10)
        return 0.0

    def _discover_and_learn(self, b, ctx):
        rng = self.R.learn
        mats = None
        thinkers = [p for p in b.members if p.age >= 10 and p.next_think == self.day + self.cfg["think_every"]]
        for p in thinkers:
            for key, (name, pre, need, tag, base, _) in CATALOG.items():
                if key in p.know:
                    continue
                if any(q not in p.know for q in pre):
                    continue
                if mats is None:
                    mats = self._materials(b, ctx)
                if not all(mats[m] for m in need):
                    continue
                pr = self._pressure(p, b, ctx, tag)
                chance = RATE[key] * (0.4 + p.curious) * pr * self.cfg["think_every"]
                if rng.random() < chance:
                    p.know[key] = 1.0
                    p.rep += 0.3
                    p.mem.add(self.day, "discovery", 1.0, where=key)
                    first_band = not any(key in q.know for q in b.members if q is not p)
                    if key not in self.first_disc:
                        self.first_disc[key] = (self.day, b.id)
                        self._event(b, "discovery", f"{p.name} of {b.name} discovers {name.lower()} (first in the world)")
                    elif first_band:
                        self._event(b, "discovery", f"{p.name} of {b.name} works out {name.lower()}")
        # knowledge spreads by working beside each other (imperfectly)
        by_task = defaultdict(list)
        for p in b.members:
            if p.working():
                by_task[p.task].append(p)
        for group in by_task.values():
            if len(group) < 2:
                continue
            for _ in range(min(4, len(group))):
                a, c = rng.sample(group, 2)
                for k in list(a.know):
                    if k not in c.know and rng.random() < 0.03:
                        c.know[k] = a.know[k] * rng.uniform(0.6, 1.0)
        # living side by side: people pick things up by watching campmates
        if len(b.members) > 1:
            for a in rng.sample(b.members, min(6, len(b.members))):
                if a.know and a.age >= 10:
                    c = rng.choice(b.members)
                    if c is not a and c.age >= 6:
                        k = rng.choice(list(a.know))
                        if k not in c.know and rng.random() < 0.08:
                            c.know[k] = a.know[k] * rng.uniform(0.6, 1.0)
        # band infrastructure built by people who know how
        if not b.has_pit and self.knows(b, "storage_pit") and ctx["stock"] > 5:
            b.has_pit = True
        if not b.has_latrine and self.knows(b, "latrine"):
            b.has_latrine = True
        if b.dest is None and not b.has_well and self.knows(b, "well") and self.world.well_ok[b.r, b.c] and b.water_mode != "river":
            b.has_well = True
            self._event(b, "build", f"{b.name} digs a well")
        # fields yield at harvest
        if b.fields and ctx["doy"] == int(YEAR * 0.625):
            crop = sum(self.world.fertility[f] for f in b.fields) * 60 * self.rain
            b.common["pres"] += crop
            self._event(b, "harvest", f"{b.name} harvests {crop:.0f} days of grain from {len(b.fields)} fields")

    # ------------------------------------------------------------------ life cycle
    def _pair_up(self, b, initial=False):
        rng = self.R.pair
        singles = [p for p in b.members if p.alive and p.partner is None and 16 <= p.age <= 55]
        rng.shuffle(singles)
        for p in singles:
            if p.partner is not None:
                continue
            best, bs = None, -9
            for q in singles:
                if q is p or q.partner is not None or q.sex == p.sex:
                    continue
                r = self.kin_r(p, q)
                if r >= 0.5:
                    continue
                sim = 1 - np.abs(p.temper - q.temper).mean()
                s = p.rel.get(q.id, 0) + q.rel.get(p.id, 0) + sim - 2.5 * r - abs(p.age - q.age) / 20 + rng.random() * 0.5
                if s > bs:
                    best, bs = q, s
            if best and (initial or bs > 0.4 or p.unpaired_days > 90):
                p.partner, best.partner = best.id, p.id
                p.rel[best.id] = best.rel[p.id] = 0.6
                h1, h2 = b.hstore.pop(p.id, None), b.hstore.pop(best.id, None)
                hid = min(p.id, best.id)
                for h in (h1, h2):
                    if h:
                        for k in h:
                            b.hstore[hid][k] += h[k]

    def _lifecycle(self, b, ctx):
        rng = self.R.life
        for p in list(b.members):
            if not p.alive:
                continue
            p.age += 1 / YEAR
            if p.partner is None and p.age >= 16:
                p.unpaired_days += 1
            # base mortality by age (pre-modern), extra for frailty from inbreeding
            a = p.age
            if a < 1:
                hz = 0.15
            elif a < 5:
                hz = 0.04
            elif a < 15:
                hz = 0.008
            else:
                hz = 0.004 * math.exp(0.075 * (a - 20))
            hz *= (1 + 4 * p.frail)
            cause = None
            if rng.random() < hz / YEAR:
                cause = "age" if a > 45 else "accident or illness"
            if p.health <= 0:
                cause = ("sickness" if p.sick > 0 else "thirst" if p.thirst >= 2 else "hunger" if p.reserve <= 0
                         else (p.harm or "weakness"))
            if cause:
                self._die(p, b, cause)
        # partners lost
        for p in b.members:
            if p.partner is not None:
                q = self.people.get(p.partner)
                if not q or not q.alive:
                    p.partner = None
        if self.day % 5 == 0:
            self._pair_up(b)
        # births
        for p in b.members:
            if p.sex != "F" or p.partner is None or not (16 <= p.age <= 44) or p.evac:
                continue
            dad = self.people.get(p.partner)
            if not dad or not dad.alive or dad.band is not b:
                continue
            youngest = min((self.people[k].age for k in p.kids if self.people[k].alive), default=99)
            if youngest < 2.2:
                continue
            fed = min(1.0, p.reserve / 15)
            chance = (1 / (2.8 * YEAR)) * fed * p.health * (0.6 + 0.4 * p.drive[1])
            if rng.random() < chance:
                self._birth(p, dad, b)

    def _birth(self, mom, dad, b):
        rng = self.R.np("birth")
        # nature: blend of both parents plus a little drift
        temper = np.clip((mom.temper + dad.temper) / 2 + rng.normal(0, 0.09, 5), 0, 1)
        # the drive itself is inherited, and can drift down the generations
        drive = np.clip((mom.drive + dad.drive) / 2 + rng.normal(0, 0.04, 2), 0.2, 1.5)
        kid = self._new_person(b, self.R.life.choice("FM"), 0.0, temper, drive, mom, dad)
        kid.anc = {mom.id, dad.id}
        for par in (mom, dad):
            for g in (par.mother, par.father):
                if g:
                    kid.anc.add(g)
        r = self.kin_r(mom, dad)
        kid.frail = r                     # inbreeding makes children frailer
        # a newborn's fat comes from its mother's body (audit 35 row 14)
        born_fat = (SL.get("newborn_mass_kg") * SL.get("newborn_fat_frac") * SL.get("fat_kcal_per_kg")
                    / SL.get("kcal_per_person_day"))
        kid.reserve = born_fat
        mom.reserve -= born_fat
        mom.kids.append(kid.id)
        dad.kids.append(kid.id)
        mom.mem.add(self.day, "birth", 1.5, who=kid.id)
        dad.mem.add(self.day, "birth", 1.5, who=kid.id)
        kid.rel[mom.id] = kid.rel[dad.id] = 0.9
        b.births += 1
        self.stats["births"] += 1

    def _die(self, p, b, cause):
        p.alive = False
        self.deaths[cause] += 1
        b.dead[cause] += 1
        if b.outbreak_day is not None and cause == "sickness":
            b.outbreak_deaths += 1
        for kid in [p.mother, p.father, p.partner] + p.kids:
            q = self.people.get(kid)
            if q and q.alive:
                q.mem.add(self.day, "grief", 1.5, who=p.id)
        # what they knew dies with them unless someone else holds it
        for k in p.know:
            if not any(k in q.know for q in self.people.values() if q.alive and q is not p):
                self._event(b, "lost", f"With {p.name}'s death, the world forgets {NAMES[k].lower()}")
        if b.leader == p.id:
            b.leader = None
            self._event(b, "death", f"{p.name}, who led {b.name}, dies ({cause})")

    def _yearly(self, b):
        """Nurture: children drift toward what their parents actually do."""
        for p in b.members:
            if p.age < 15:
                parents = [self.people[x] for x in (p.mother, p.father) if x and self.people[x].alive]
                for par in parents:
                    # kindness and greed absorbed from watching how parents share
                    p.temper[1] += 0.05 * (par.share_hist - 0.5)
                    p.temper[2] -= 0.05 * (par.share_hist - 0.5)
                    p.temper[0] += 0.03 * (par.temper[0] - p.temper[0])
                    p.temper[4] += 0.03 * (par.temper[4] - p.temper[4])
                    # knowledge learned from parents
                    for k in par.know:
                        if k not in p.know and p.age > 6 and self.R.learn.random() < 0.35:
                            p.know[k] = par.know[k] * self.R.learn.uniform(0.7, 1.0)
                # grief and hard times shape them too
                if p.mem.recall("winter_hunger", self.day) > 1:
                    p.temper[4] += 0.02
                if p.mem.recall("grief", self.day) > 2:
                    p.temper[0] += 0.02
                np.clip(p.temper, 0, 1, out=p.temper)
            p.label = self._label(p)
        # record a yearly history row
        b.history.append((self.day // YEAR, len(b.members)))

    def _label(self, p):
        """Identity read from the soul tree and temperament (what a player would see)."""
        if p.age < 12:
            return "child"
        top = sorted(p.soul.items(), key=lambda kv: -kv[1])
        role = {"gathering": "Gatherer", "hunting": "Hunter", "fishing": "Fisher", "woodcraft": "Woodcutter",
                "keeping": "Keeper of stores", "building": "Builder", "making": "Maker", "healing": "Healer",
                "teaching": "Teacher", "farming": "Farmer", "wandering": "Wanderer", "hauling": "Water-carrier"}
        name = role.get(top[0][0], "Drifter") if top and top[0][1] > 20 else "Young one"
        traits = []
        if p.share_hist > 0.7:
            traits.append("generous")
        elif p.share_hist < 0.3:
            traits.append("grasping")
        if p.temper[0] > 0.78:
            traits.append("fearless")
        if p.temper[3] > 0.78:
            traits.append("curious")
        if p.temper[4] > 0.78:
            traits.append("far-sighted")
        if p.mem.recall("grief", self.day) > 3:
            traits.append("grieving")
        if p.age > 55 and len(p.know) >= 6:
            traits.append("elder")
        return (", ".join(traits) + " " if traits else "") + name

    # ------------------------------------------------------------------ politics
    def _leadership(self, b):
        """Leaders are never appointed: whoever the band listens to most."""
        adults = [p for p in b.members if p.age >= 18]
        if not adults:
            return
        for p in adults:
            # standing from what they've done: sharing, knowledge, age, being liked
            liked = np.mean([q.rel.get(p.id, 0) for q in b.members if q is not p]) if len(b.members) > 1 else 0
            p.rep = 0.995 * p.rep + 0.01 * len(p.know) + 0.005 * min(p.age, 60) / 10 + 0.05 * liked
        ranked = sorted(adults, key=lambda q: -q.rep)
        top = ranked[0]
        if len(ranked) > 1 and top.rep - ranked[1].rep < 0.05 and b.leader is None:
            return       # nobody stands out yet
        cur = self.people.get(b.leader) if b.leader else None
        if b.leader != top.id:
            old = cur
            b.leader = top.id
            kind = "elder" if len(b.members) < 40 else ("chief" if len(b.members) < 80 else "head of council")
            self._event(b, "leader", f"{top.name} ({top.label or 'adult'}) becomes the {kind} of {b.name}")
        b.council = [p.id for p in ranked[1:4]] if len(b.members) >= 60 else []

    def _consider_move(self, b, ctx):
        """The leader weighs moving camp: water, food, winter, crowding."""
        lead = self.people.get(b.leader) if b.leader else None
        if not lead or not lead.alive:
            lead = max(b.members, key=lambda q: q.rep)
        here = self._site_score(b.r, b.c, b)
        # staying put has value: huts, fields, a well
        here *= 1 + 0.15 * min(3, b.huts / 3) + 0.5 * min(1, len(b.fields) / 5) + (0.5 if b.has_well else 0)
        # (removed, audit 35 row 11: hungry leaders no longer "know" land nobody has walked; only
        # places scouts have seen are in b.sites)
        if not b.sites or b.dest is not None:
            return
        # A scout's report can be wrong or out of date. Remote world changes
        # cannot update that report without another observation.
        (r, c), s = max(b.sites.items(), key=lambda kv: kv[1])
        # the real price of the walk: young children, elders and the sick slow everyone, and
        # winter marching kills; the huts, fields and well left behind are already in `here`.
        dist_km = math.hypot(r - b.r, c - b.c) * self.CELL / 1000
        slow = sum(1 for q in b.members if q.age < 5 or q.age > 60 or q.sick) / max(1, len(b.members))
        # cost: days of walking lost out of a mean stay (physics.py), worse with the slow and in winter
        walk_days = dist_km / ph.BAND_MOVE_KM_PER_DAY
        s *= max(0.0, 1 - (walk_days / ph.MEAN_STAY_DAYS) * (1 + 3 * slow) * (1.6 if ctx["winter"] else 1.0))
        urgency = 1.0
        if b.water_mode in ("rain", "stagnant"):
            urgency = 1.6
        if ctx["stock"] < 2:
            urgency *= 1.3
        threshold = 1.35 + 0.6 * lead.patient - 0.3 * lead.bold
        if s * urgency > here * threshold and math.hypot(r - b.r, c - b.c) > ph.cells(ph.MIN_MOVE_M):
            self._event(b, "move", f"{lead.name} leads {b.name} {dist_km:.1f} km to new ground")
            self._leave_camp(b)
            b.dest = (r, c)
            b.sites.pop((r, c), None)
            self.stats["moves"] += 1

    def _leave_camp(self, b):
        """Breaking camp: huts, fields, well, pit and latrine stay where they were built (audit 35
        rows 26, 27). People carry what bodies can carry (not yet limited: see README)."""
        b.huts *= 0.3
        for f in b.fields:
            self.world.farmed[f] = max(0, self.world.farmed[f] - 0.5)
        b.fields = []
        b.has_well = False
        b.has_pit = False
        b.has_latrine = False
        b.settled_days = 0
        b.common["fresh"] *= 0.5
        b.common["wood"] *= 0.3
        for p in b.members:
            p.cell = None
            p.next_think = self.day

    def _walk_band(self, b):
        """One day of a band on the move at the sourced band pace (physics.BAND_MOVE_KM_PER_DAY).
        They forage around wherever they are tonight."""
        tr, tc = b.dest
        dist = math.hypot(tr - b.r, tc - b.c)
        step = ph.BAND_MOVE_KM_PER_DAY * 1000.0 / self.CELL
        if dist <= step:
            b.r, b.c = tr, tc
            b.dest = None
            self._event(b, "arrive", f"{b.name} reaches its new camp")
        else:
            b.r = int(round(b.r + (tr - b.r) * step / dist))
            b.c = int(round(b.c + (tc - b.c) * step / dist))
        b.walked_km += min(dist, step) * self.CELL / 1000.0
        for p in b.members:
            p.cell = None

    def _consider_split(self, b):
        """Bands split when they get too big to hold together, or over grudges."""
        n = len(b.members)
        if n < 40:
            return
        grudge = 0.0
        lead = self.people.get(b.leader) if b.leader else None
        if lead:
            vals = [q.rel.get(lead.id, 0) for q in b.members if q is not lead]
            grudge = -min(0.0, float(np.mean(vals)))
        pressure = max(0.0, (n - 90) / 60) + 2.0 * grudge
        if self.R.social.random() > pressure * 0.2:
            return
        # an ambitious, respected person who is not the leader takes their people
        cands = [p for p in b.members if p.age >= 20 and p.id != b.leader]
        if not cands:
            return
        founder = max(cands, key=lambda q: q.rep + q.bold - (q.rel.get(b.leader, 0) if b.leader else 0))
        # who goes: founder's household and kin, plus those who like them more than the leader
        going = set()
        for p in b.members:
            likes = p.rel.get(founder.id, 0) - (p.rel.get(b.leader, 0) if b.leader else 0)
            kin = founder.id in (p.mother, p.father, p.partner) or p.id in founder.kids or self.kin_r(p, founder) >= 0.5
            if p is founder or kin or likes > 0.15:
                going.add(p.id)
        # whole households move together
        for p in b.members:
            if p.partner in going or (p.age < 14 and (p.mother in going)):
                going.add(p.id)
        if len(going) < 12 or len(going) > n - 12:
            return
        site = None
        if b.sites:
            far = [(k, v) for k, v in b.sites.items() if math.hypot(k[0] - b.r, k[1] - b.c) > 2 * self.cfg["radius_cells"]]
            if far:
                site = max(far, key=lambda kv: kv[1])[0]
        if site is None:
            return
        # the new band starts where the old camp is and walks to its site (no teleport, audit 35 row 28)
        nb = Band(len(self.bands), mkname(self.R.names), b.r, b.c, self.day, parent=b.id,
                  hue=(b.hue + self.R.social.randint(25, 70)) % 360)
        # Founder supplies belong only to initial setup. A split transfers
        # existing goods; it cannot create another starter allotment.
        nb.common = {key: 0.0 for key in nb.common}
        nb.dest = site
        self.stats["splits"] += 1
        self.bands.append(nb)
        movers = [p for p in b.members if p.id in going]
        b.members = [p for p in b.members if p.id not in going]
        for p in movers:
            p.band = nb
            p.cell = None
            p.next_think = self.day
            nb.members.append(p)
            hid = self._hid(p)
            if hid in b.hstore:
                nb.hstore[hid] = b.hstore.pop(hid)
        share = len(movers) / n
        for k in b.common:
            moved = b.common[k] * share
            b.common[k] -= moved
            nb.common[k] += moved
        nb.contacts = set(b.contacts) | {b.id}
        b.contacts.add(nb.id)
        nb.relations[b.id] = b.relations[nb.id] = 0.3 - grudge
        why = "after a falling-out" if grudge > 0.15 else "because the band has grown too big"
        self._event(nb, "split", f"{founder.name} leads {len(movers)} people away from {b.name} {why}, founding {nb.name}")
        nb.leader = founder.id

    # ------------------------------------------------------------------ between bands
    def _contacts_and_encounters(self):
        rng = self.R.social
        live = [b for b in self.bands if b.alive and b.members]
        for i, a in enumerate(live):
            for o in live[i + 1:]:
                dist = math.hypot(a.r - o.r, a.c - o.c)
                reach = 2 * self.cfg["radius_cells"]      # foraging ranges overlap when camps are within 2 radii
                if dist > reach:
                    continue
                # overlapping ranges: people meet out in the land
                p_meet = 0.5 * (1 - dist / reach)
                if rng.random() > p_meet:
                    continue
                if o.id not in a.contacts:
                    a.contacts.add(o.id)
                    o.contacts.add(a.id)
                    self._event(a, "contact", f"People of {a.name} and {o.name} meet for the first time")
                self._encounter(a, o)
        # people without a partner may go and join a friendly band they know
        if self.day % 30 == 0:
            self._marriage_migration(live)
        # (removed, audit 35 row 2 and decision F2: a small band is no longer folded into a friendly
        # band by teleport. People still leave one by one by walking, below.)
        # raids by hungry, hostile bands
        if self.day % 20 == 0:
            for a in live:
                self._consider_raid(a, live)

    def _encounter(self, a, o):
        """Two people meet by the river. Who they are decides what happens."""
        rng = self.R.social
        pa = [p for p in a.members if p.working()]
        po = [p for p in o.members if p.working()]
        if not pa or not po:
            return
        x, y = rng.choice(pa), rng.choice(po)
        rel = a.relations[o.id]
        hunger_x = 1 if x.reserve < 8 else 0
        # x approaches: open and curious, or territorial
        hostile_x = x.bold * (1 - x.kind) + 0.4 * hunger_x - rel > 0.45
        hostile_y = y.bold * (1 - y.kind) + (0.3 if hostile_x else -0.1) - rel > 0.45
        if not hostile_x and not hostile_y:
            delta = 0.08
            x.rel[y.id] = min(1, x.rel.get(y.id, 0) + 0.3)
            y.rel[x.id] = min(1, y.rel.get(x.id, 0) + 0.3)
            x.mem.add(self.day, "friend_made", 0.5, who=y.id)
            y.mem.add(self.day, "friend_made", 0.5, who=x.id)
            self._barter(x, a, y, o)
            # knowledge passes between friends
            for k in list(x.know):
                if k not in y.know and rng.random() < 0.15:
                    y.know[k] = x.know[k] * rng.uniform(0.5, 0.9)
                    if not any(k in q.know for q in o.members if q is not y):
                        self._event(o, "learned", f"{y.name} of {o.name} learns {NAMES[k].lower()} from {x.name} of {a.name}")
            for k in list(y.know):
                if k not in x.know and rng.random() < 0.15:
                    x.know[k] = y.know[k] * rng.uniform(0.5, 0.9)
        elif hostile_x and hostile_y:
            delta = -0.2
            # a fight: the bolder, healthier one wins
            sx = x.bold + x.health + (0.3 if "spear" in x.know else 0) + rng.random()
            sy = y.bold + y.health + (0.3 if "spear" in y.know else 0) + rng.random()
            win, lose, wb, lb = (x, y, a, o) if sx > sy else (y, x, o, a)
            lose.injured = 20
            lose.health -= 0.4
            lose.harm = "fight"
            if rng.random() < 0.15:
                lose.health = -1
                lose.harm = "fight"
                self._event(wb, "killing", f"{win.name} of {wb.name} kills {lose.name} of {lb.name} in a fight over the land")
            taken = min(lb.common["fresh"], 5)
            lb.common["fresh"] -= taken
            wb.common["fresh"] += taken
            for q in lb.members:
                q.mem.add(self.day, "wronged_by_band", 1.0, who=wb.id)
        else:
            delta = -0.06
            (y if hostile_x else x).mem.add(self.day, "threatened", 0.5)
        a.relations[o.id] = max(-1, min(1, rel + delta))
        o.relations[a.id] = a.relations[o.id]
        if delta > 0 and a.relations[o.id] > 0.5 and not a.relations.get(("ally", o.id)):
            a.relations[("ally", o.id)] = 1
            self._event(a, "alliance", f"{a.name} and {o.name} are now friends: they share land and marry across")
        if delta < 0 and a.relations[o.id] < -0.5 and not a.relations.get(("feud", o.id)):
            a.relations[("feud", o.id)] = 1
            self._event(a, "feud", f"{a.name} and {o.name} are now enemies")

    def _barter(self, x, a, y, o):
        """Barter needs a double match: each must want what the other has spare."""
        def spare_and_want(b):
            n = max(1, len(b.members))
            have, want = set(), set()
            for g, per in (("fresh", 4), ("pres", 8), ("hides", 0.3), ("clothes", 1), ("pots", 0.3)):
                lvl = b.common[g] / n
                if lvl > per * 2:
                    have.add(g)
                elif lvl < per:
                    want.add(g)
            if b.medium:
                want.add(b.medium)      # a token people take just because others will
            return have, want
        ha, wa = spare_and_want(a)
        ho, wo = spare_and_want(o)
        give_a = ha & wo
        give_o = ho & wa
        if give_a and give_o:
            g1, g2 = self.R.social.choice(sorted(give_a)), self.R.social.choice(sorted(give_o))
            q1 = a.common[g1] * 0.1
            q2 = o.common[g2] * 0.1
            a.common[g1] -= q1; o.common[g1] += q1
            o.common[g2] -= q2; a.common[g2] += q2
            a.trades += 1; o.trades += 1
            for p, g in ((x, g2), (y, g1)):
                p.mem.add(self.day, "trade_good:" + g, 1.0)
            # a good that keeps getting accepted becomes something people hold to re-trade
            for b, p in ((a, x), (o, y)):
                counts = {g: p.mem.recall("trade_good:" + g, self.day, 3) for g in ("pres", "hides", "pots", "clothes")}
                g, v = max(counts.items(), key=lambda kv: kv[1])
                if v > 4 and b.medium != g:
                    b.medium = g
                    self._event(b, "money", f"In {b.name}, {g} starts being taken in trade by people who don't need it: something like money")
            if a.trades == 1:
                self._event(a, "trade", f"First trade: {a.name} swaps {g1} for {o.name}'s {g2}")
        else:
            a.mismatch += 1; o.mismatch += 1

    def _marriage_migration(self, live):
        """An unpaired adult may set out alone to a friendly band they know, to find a partner there.
        They walk at the trek pace (physics.TREK_KM_PER_DAY), living off their own fat on the way
        (no teleport, audit 35 row 3)."""
        rng = self.R.social
        for b in live:
            for p in list(b.members):
                if p.partner is None and p.age >= 17 and p.unpaired_days > 150 and b.contacts and p.alive:
                    friends = [o for o in live if o.id in b.contacts and b.relations[o.id] > -0.2 and o.members]
                    if not friends:
                        continue
                    if rng.random() < 0.3 * p.drive[1] * (0.5 + p.curious):
                        o = rng.choice(friends)
                        km = math.hypot(o.r - b.r, o.c - b.c) * self.CELL / 1000.0
                        days = max(1, int(math.ceil(km / ph.TREK_KM_PER_DAY)))
                        b.members.remove(p)
                        p.unpaired_days = 60
                        p.mem.add(self.day, "left_home", 2.0, where=b.id)
                        self.travellers.append(dict(p=p, to=o, days=days, frm=(b.r, b.c)))
                        self.stats["departures"] += 1
                        if rng.random() < 0.1:
                            self._event(o, "migrate", f"{p.name} leaves {b.name} on a {days}-day walk to find a partner among {o.name}")

    def _consider_raid(self, a, live):
        lead = self.people.get(a.leader) if a.leader else None
        if not lead or not lead.alive:
            return
        n = len(a.members)
        stock = (a.common["fresh"] + a.common["pres"]) / max(1, n)
        if stock > 3:
            return
        targets = [o for o in live if o is not a and o.id in a.contacts and a.relations[o.id] < -0.3
                   and math.hypot(o.r - a.r, o.c - a.c) < ph.cells(ph.TREK_KM_PER_DAY * 1000) and o.common["pres"] + o.common["fresh"] > 50]
        if not targets or self.R.social.random() > lead.bold * (1 - lead.kind) * lead.greed * 2:
            return
        o = max(targets, key=lambda t: t.common["pres"])
        fa = sum(1 for p in a.members if p.working() and p.age < 50)
        fo = sum(1 for p in o.members if p.working() and p.age < 50)
        win = self.R.social.random() < fa / max(1, fa + fo) * (1.2 if self.knows(a, "spear") else 1)
        dead_a = dead_o = 0
        for side, k in ((a, 0.05), (o, 0.05)):
            for p in side.members:
                if p.working() and self.R.social.random() < k:
                    p.health = -1
                    p.harm = "raid"
                    if side is a: dead_a += 1
                    else: dead_o += 1
        if win:
            loot = o.common["pres"] * 0.4 + o.common["fresh"] * 0.4
            o.common["pres"] *= 0.6; o.common["fresh"] *= 0.6
            a.common["pres"] += loot
            txt = f"{lead.name} leads a raid from {a.name} on {o.name} and carries off {loot:.0f} days of food"
        else:
            txt = f"{a.name}'s raid on {o.name} is driven off"
        self._event(a, "raid", txt + f" ({dead_a + dead_o} killed)")
        a.relations[o.id] = o.relations[a.id] = -1
        for p in o.members:
            p.mem.add(self.day, "raided_by", 2.0, who=a.id)

    # ------------------------------------------------------------------ recording
    def _record(self):
        """One viewer frame: every living person's real position and state.

        A person is drawn at the cell they are working (or at camp), with a small
        fixed offset of their own so the same person does not jump around.
        """
        pts = []
        for b in self.bands:
            if not b.alive:
                continue
            for p in b.members:
                if not p.alive:
                    continue
                away = p.cell is not None and p.task in ("forage", "hunt", "fish", "wood", "scout")
                r, c = p.cell if away else (b.r, b.c)
                x, z = self.world.pos_of(r, c)
                h = (p.id * 2654435761) & 0xFFFFFFFF
                spread = 28 if away else 22
                x += ((h & 0xFF) / 255 - 0.5) * 2 * spread
                z += (((h >> 8) & 0xFF) / 255 - 0.5) * 2 * spread
                if p.evac:
                    x += 450
                state = 3 if p.quar else (2 if p.sick > 0 else (1 if p.age < 12 else 0))
                pts.append((int(x / POS_UNIT), int(z / POS_UNIT), b.id, TASKS.index(p.task) if p.task in TASKS else 12, state))
        bands = []
        for b in self.bands:
            if not b.alive:
                continue
            n = len(b.members)
            x, z = self.world.pos_of(b.r, b.c)
            food = (sum(h["fresh"] + h["pres"] for h in b.hstore.values()) + b.common["fresh"] + b.common["pres"]) / max(1, n)
            lead = self.people.get(b.leader) if b.leader else None
            bands.append(dict(id=b.id, x=int(x), z=int(z), n=n, food=round(food, 1), huts=round(b.huts, 1),
                              water=b.water_mode, sick=sum(1 for p in b.members if p.sick > 0),
                              fields=len(b.fields), well=b.has_well, quar=b.quarantine, evac=b.evacuated,
                              leader=(lead.name if lead and lead.alive else None),
                              know=sum(1 << i for i, k in enumerate(CATALOG) if any(k in p.know for p in b.members)),
                              rel={int(k): round(v, 1) for k, v in b.relations.items() if isinstance(k, int) and abs(v) >= 0.3},
                              medium=b.medium))
        self.frames.append((self.day, pts, bands))
        self.herd_frames.append((self.day, self.herds.picture(bins=self.cfg["herd_bins"])))

    def snapshot_people(self, per_band=8):
        """The most notable people of each band right now (for the viewer's band panel)."""
        out = {}
        for b in self.bands:
            if not b.alive:
                continue
            ppl = sorted(b.members, key=lambda q: -(q.rep + (5 if q.id == b.leader else 0)))[:per_band]
            out[b.id] = [dict(name=q.name, age=int(q.age), sex=q.sex, label=q.label or self._label(q),
                              leader=(q.id == b.leader), knows=len(q.know), kids=len(q.kids),
                              share=round(q.share_hist, 2),
                              temper=[round(float(t), 2) for t in q.temper],
                              drive=[round(float(t), 2) for t in q.drive],
                              memories=self._top_memories(q)) for q in ppl]
        return out

    def _top_memories(self, q, k=3):
        words = {"winter_hunger": "starving through a winter", "hunger": "going hungry", "cold": "the bitter cold",
                 "thirst": "thirst", "grief": "losing someone close", "helped_by": "being helped when hungry",
                 "refused_by": "being refused food", "outbreak": "the plague", "birth": "a child being born",
                 "friend_made": "a friend from another band", "raided_by": "being raided", "discovery": "working something out",
                 "wronged_by_band": "a fight with outsiders", "left_home": "leaving home", "hurt_hunting": "being hurt hunting",
                 "met_people": "finding other people", "sick_death": "watching the sick die"}
        scores = {t: q.mem.recall(t, self.day) for t in words if t in q.mem.index}
        top = sorted(scores.items(), key=lambda kv: -kv[1])[:k]
        return [words[t] for t, v in top if v > 0.3]

    # ------------------------------------------------------------------ summary
    def population(self):
        """Everyone alive: in bands and on the road."""
        return (sum(len([p for p in b.members if p.alive]) for b in self.bands if b.alive)
                + sum(1 for t in self.travellers if t["p"].alive))
