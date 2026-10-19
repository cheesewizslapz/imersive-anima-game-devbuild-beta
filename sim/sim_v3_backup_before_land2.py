"""Living-world simulation, thin slice v1.

Founding principle: the only thing seeded into the first people is one drive,
"survive and continue" (stay alive, carry your line on). They are born with
human faculties (memory, emotion, bounded reason, speech, bonds) and know
nothing. Everything else (fire, huts, trade, leaders, sharing or hoarding,
quarantine, farming) has to be discovered or grow out of pressure.

Time: one tick = one day. A year is 365 days (4 seasons of a quarter each).
Food is counted in person-days (1.0 = what one adult eats in a day).
"""
import math
import random
from collections import defaultdict, deque

import numpy as np

from knowledge import CATALOG, NAMES, RATE
from world_big import World, N, CELL, cell_of, pos_of, YEAR
import physics as ph

CFG = dict(
    bands=10, band_min=30, band_max=50,
    radius_cells=ph.cells(ph.FORAGE_RADIUS_M),   # SOURCED daily foraging radius (physics.py)
    greed_dial=1.0,           # global multiplier on greed (the tunable dial)
    frame_every=6,            # days between recorded viewer frames
    think_every=7,            # an untroubled person re-decides at most this often
    # Where the climb starts: a bare Neanderthal baseline (Oct 14 decision): fire, stone tools, a
    # fire-hardened spear, hide clothing and pole-and-hide shelter. Cord is included because sewing
    # needs it in the catalog (twisted-fibre cord is documented for Neanderthals). Set to () for a blank start.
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
    __slots__ = ("events", "index")
    CAP = 400

    def __init__(self):
        self.events = deque(maxlen=self.CAP)
        self.index = defaultdict(lambda: deque(maxlen=24))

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
                 "unpaired_days", "label", "evac", "quar", "sick_t", "sick_len")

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
        self.history = []
        self.medium = None
        self.trades = 0
        self.mismatch = 0
        self.births = 0
        self.dead = defaultdict(int)


# ---------------------------------------------------------------------------
class Sim:
    def __init__(self, seed=7, cfg=None):
        self.cfg = dict(CFG, **(cfg or {}))
        self.rng = random.Random(seed)
        self.nrng = np.random.default_rng(seed)
        self.world = World(seed)
        self.day = 0
        self.year_anom = 0.0
        self.rain = 1.0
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
        self._seed_bands()

    # ------------------------------------------------------------------ setup
    def _rand_temper(self):
        return np.clip(self.nrng.normal(0.5, 0.18, 5), 0, 1)

    def _seed_bands(self):
        w, rng = self.world, self.rng
        cand = list(zip(*np.nonzero(w.habitable)))
        placed = []
        while len(placed) < self.cfg["bands"]:
            r, c = rng.choice(cand)
            # catchments may not overlap at the start (2 x foraging radius); nothing else is forced
            if all(math.hypot(r - a, c - b) > 2 * self.cfg["radius_cells"] for a, b in placed):
                placed.append((r, c))
        for i, (r, c) in enumerate(placed):
            b = Band(i, mkname(rng), r, c, 0)
            self.bands.append(b)
            n = rng.randint(self.cfg["band_min"], self.cfg["band_max"])
            for _ in range(n):
                age = max(0.0, min(60.0, rng.gauss(22, 13)))
                p = self._new_person(b, rng.choice("FM"), age, self._rand_temper(), np.array([1.0, 1.0]))
                p.reserve = rng.uniform(12, 25)
                for k in self.cfg["dawn"]:
                    p.know[k] = 1.0
            # founders: pair some adults (they arrive as families, not strangers)
            self._pair_up(b, initial=True)
            self._event(b, "found", f"{b.name}: a band of {n} people makes camp, knowing nothing")
            b.water_mode = self._water_mode(b)

    def _new_person(self, band, sex, age, temper, drive, mother=None, father=None):
        p = Person(self.next_pid, mkname(self.rng), sex, age, band, temper, drive, self.day, mother, father)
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
        if d <= 2000:
            return "fetch"
        return "rain"

    def _catch(self, b):
        rr, cc = self.disk[0] + b.r, self.disk[1] + b.c
        ok = (rr >= 0) & (rr < N) & (cc >= 0) & (cc < N)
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
        d = self.day
        doy = d % YEAR
        if doy == 0:
            self.year_anom = self.rng.gauss(0, 3.5)          # hard or mild winter
            self.rain = max(0.35, min(1.4, self.rng.gauss(1.0, 0.25)))  # drought years
            if self.year_anom < -5:
                self._event(None, "weather", f"Year {d // YEAR}: a brutal winter is coming ({self.year_anom:+.0f} C)")
            if self.rain < 0.6:
                self._event(None, "weather", f"Year {d // YEAR}: drought, the land gives little")
        season = self.season()
        self.world.regrow(season, self.rain)
        for b in self.bands:
            if b.alive:
                self._band_day(b, season, doy)
        if d % 10 == 0:
            self._contacts_and_encounters()
        if d % self.cfg["frame_every"] == 0:
            self._record()
        self.day += 1

    # ------------------------------------------------------------------ band day
    def _band_day(self, b, season, doy):
        w, rng = self.world, self.rng
        b.members = [p for p in b.members if p.alive]
        if not b.members:
            b.alive = False
            self._event(b, "extinct", f"{b.name} is gone. The last of them died.")
            return
        b.settled_days += 1
        rr, cc = self._catch(b)
        avail = {
            "forage": float(w.forage[rr, cc].sum()),
            "game": float(w.game[rr, cc].sum()),
            "fish": float(w.fish[rr, cc].sum()),
            "wood": float(w.wood[rr, cc].sum()),
        }
        temp = w.temperature(b.r, b.c, doy, self.year_anom)
        people = b.members
        n = len(people)
        workers = [p for p in people if p.working() and not p.evac]
        stock_days = (sum(h["fresh"] + h["pres"] for h in b.hstore.values())
                      + b.common["fresh"] + b.common["pres"]) / max(1, n)
        pres_days = (sum(h["pres"] for h in b.hstore.values()) + b.common["pres"]) / max(1, n)
        sick_n = sum(1 for p in people if p.sick > 0)
        b.water_mode = self._water_mode(b)
        ctx = dict(avail=avail, temp=temp, n=n, stock=stock_days, pres=pres_days, season=season,
                   doy=doy, sick=sick_n, nworkers=max(1, len(workers)), rr=rr, cc=cc)
        # count of workers per task last time (crowding of a resource)
        load = defaultdict(int)
        for p in workers:
            load[p.task] += 1
        ctx["load"] = load

        # 1. everyone decides (lazily) and works
        for p in workers:
            if self.day >= p.next_think or self._alarmed(p, ctx):
                self._decide(p, b, ctx)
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
        if self.day % YEAR == b.id:
            self._yearly(b)
        # storage rot
        # fresh food rots fast when warm and barely at all when frozen (physics, by actual air temperature)
        rot_f = 0.04 * min(1.0, max(0.075, (ctx["temp"] + 5) / 10))
        rot_p = 0.0012 / (4 if self.knows(b, "pemmican") else 1) / (2 if b.has_pit else 1)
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
        rng = self.rng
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
        # gathering plants: nothing grows in winter
        s["forage"] = food_urg * min(3.0, per_worker("forage", "forage") / 40) * tool * sk("gathering") * (0.1 if season == 3 else 1)
        hunt_mult = (1.4 if "spear" in p.know else 1) * (0.8 if (season == 3 and "snares" in p.know) else (0.55 if season == 3 else 1))
        s["hunt"] = food_urg * min(3.5, per_worker("game", "hunt") / 30) * hunt_mult * sk("hunting") * (0.7 + 0.6 * p.bold)
        fishm = (1.6 if "fish_net" in p.know else 1) * (1.3 if "boat" in p.know else 1) * (0.5 if season == 3 else 1)
        s["fish"] = food_urg * min(3.0, per_worker("fish", "fish") / 20) * fishm * sk("fishing")
        # water hauling
        need_fetch = b.water_mode in ("fetch",)
        haulers = load["water"]
        s["water"] = (2.5 * max(0, 1 - haulers * 10 / n) * surv) if need_fetch else 0.0
        if b.water_mode == "rain" and b.common["pots"] < n / 4 and "pottery" in p.know:
            s["craft"] = 1.5
        # wood for fire and building
        wood_days = b.common["wood"] / max(1, n / 5)
        if "fire" in p.know:
            need_w = 30 if season in (2, 3) else 10
            cold_fear = 1 + (2.5 * surv if (season in (2, 3) or ctx["temp"] < 2) else 0) + p.mem.recall("cold", self.day, 3)
            s["wood"] = max(0.05, 1 - wood_days / need_w) * 1.5 * tool * cold_fear / (1 + 0.15 * load["wood"])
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
    def _work_cell(self, b, res, ctx):
        rr, cc = ctx["rr"], ctx["cc"]
        w = self.world
        arr = {"forage": w.forage, "game": w.game, "fish": w.fish, "wood": w.wood}.get(res)
        if arr is None:
            return (b.r, b.c)
        vals = arr[rr, cc]
        if vals.sum() <= 0:
            return (b.r, b.c)
        i = self.nrng.choice(len(vals), p=vals / vals.sum())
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
        g = p.greed * self.cfg["greed_dial"]
        trust = 0.0
        if b.leader and b.leader in p.rel:
            trust = p.rel[b.leader]
        f = min(1.0, max(0.0, 0.45 + 0.5 * (p.kind - g) + 0.2 * trust))
        b.common[kind] += amount * f
        b.hstore[self._hid(p)][kind] += amount * (1 - f)
        p.share_hist = 0.97 * p.share_hist + 0.03 * f

    def _work(self, p, b, ctx):
        t = p.task
        rng = self.rng
        tool = 1.2 if "stone_tools" in p.know else 1.0
        eff = (0.5 if p.age < 14 else (0.7 if p.age > 60 else 1.0)) * (0.5 + 0.5 * p.health)
        br = BRANCH.get(t)
        if br:
            p.soul[br] += 1
        sk = 1 + min(0.6, p.soul.get(br, 0) / 250.0) if br else 1
        season = ctx["season"]
        if t in ("forage", "hunt", "fish", "wood"):
            res = {"forage": "forage", "hunt": "game", "fish": "fish", "wood": "wood"}[t]
            if p.cell is None:
                p.cell = self._work_cell(b, res, ctx)
            if t == "forage":
                got = self._take("forage", p.cell, 3.4 * tool * sk * eff * (0.1 if season == 3 else 1))
                self._deposit(p, b, "fresh", got)
            elif t == "hunt":
                mult = (1.4 if "spear" in p.know else 1) * (0.8 if (season == 3 and "snares" in p.know) else (0.55 if season == 3 else 1))
                if rng.random() < 0.45 * mult * sk:
                    got = self._take("game", p.cell, 8.0 * eff)
                    self._deposit(p, b, "fresh", got)
                    b.common["hides"] += 0.3 * (got > 1)
                    p.rep += 0.02
                if rng.random() < 0.004 * (1.5 - p.bold) * (0.6 if "spear" in p.know else 1):
                    p.injured = 15
                    p.health -= 0.3
                    p.mem.add(self.day, "hurt_hunting", 1.0)
            elif t == "fish":
                mult = (1.6 if "fish_net" in p.know else 1) * (1.3 if "boat" in p.know else 1) * (0.5 if season == 3 else 1)
                got = self._take("fish", p.cell, 2.6 * mult * sk * eff)
                self._deposit(p, b, "fresh", got)
            else:
                got = self._take("wood", p.cell, 3.0 * tool * eff)
                b.common["wood"] += got
        elif t == "water":
            p.cell = None
        elif t == "preserve":
            h = b.hstore[self._hid(p)]
            src = h if h["fresh"] >= 1 else b.common
            amt = min(src["fresh"], 4.0 * eff)
            src["fresh"] -= amt
            gain = 1.25 if "pemmican" in p.know else 1.0
            src["pres"] += amt * 0.8 * gain       # drying loses a little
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
            self._scout(p, b)

    def _new_field(self, b):
        w = self.world
        best, bv = None, 0
        for _ in range(12):
            dr, dc = self.rng.randint(-6, 6), self.rng.randint(-6, 6)
            r, c = b.r + dr, b.c + dc
            if 0 <= r < N and 0 <= c < N and (r, c) not in b.fields and w.fertility[r, c] > bv and w.water_frac[r, c] < 0.2:
                best, bv = (r, c), w.fertility[r, c]
        if best and bv > 0.15:
            b.fields.append(best)
            w.farmed[best] = min(1.0, w.farmed[best] + 0.5)

    def _scout(self, p, b):
        """A trek: walk out up to TREK_MAX_OUT_DAYS days (one march per day), then the same days back.
        The scout is away from foraging the whole time (that is the cost). Remembers good sites and
        meets any band whose foraging range they walk into."""
        w, rng = self.world, self.rng
        t = p.trek
        if t is None or p.cell is None:
            t = p.trek = dict(out=rng.randint(1, ph.TREK_MAX_OUT_DAYS), day=0, ang=rng.uniform(0, 2 * math.pi))
        t["day"] += 1
        d, out = t["day"], t["out"]
        leg = d if d <= out else max(0, 2 * out - d)          # marches from camp
        step = ph.cells(ph.TREK_KM_PER_DAY * 1000)
        r = int(np.clip(b.r + math.sin(t["ang"]) * step * leg, 0, N - 1))
        c = int(np.clip(b.c + math.cos(t["ang"]) * step * leg, 0, N - 1))
        p.cell = (r, c)
        if w.habitable[r, c]:
            score = self._site_score(r, c)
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

    def _site_score(self, r, c):
        w = self.world
        R = self.cfg["radius_cells"]
        sl = (slice(max(0, r - R), r + R + 1), slice(max(0, c - R), c + R + 1))
        food = w.forage[sl].sum() / 40 + w.game[sl].sum() / 20 + w.fish[sl].sum() / 15
        water = 1.0 if w.dist_fresh[r, c] <= 500 else (0.6 if w.dist_fresh[r, c] <= 2000 else 0.15)
        warmth = 1 + 0.05 * w.temp_mean[r, c]
        crowd = 1.0
        for o in self.bands:
            if o.alive:
                dd = math.hypot(o.r - r, o.c - c)
                if dd < 2 * R:
                    crowd *= 0.6 + 0.4 * dd / (2 * R)
        return food * water * warmth * crowd

    def _teach(self, p, b):
        learners = [q for q in b.members if 6 <= q.age < 25 and q.alive]
        if not learners:
            return
        q = self.rng.choice(learners)
        missing = [k for k in p.know if k not in q.know]
        if missing:
            k = self.rng.choice(missing)
            if self.rng.random() < 0.5 * (0.5 + p.patient):
                q.know[k] = min(1.0, p.know[k] * self.rng.uniform(0.75, 1.0))
                p.rep += 0.03
                q.rel[p.id] = min(1, q.rel.get(p.id, 0) + 0.05)

    # ------------------------------------------------------------------ needs
    def _consume(self, b, ctx):
        rng = self.rng
        n = ctx["n"]
        temp = ctx["temp"]
        has_fire = self.knows(b, "fire")
        cook = 1.1 if has_fire else 1.0
        # households eat first from their own stores, then from the common store
        hh = defaultdict(list)
        for p in b.members:
            hh[self._hid(p)].append(p)
        hungry = []
        for hid, mem in hh.items():
            need = sum(p.eat_need() for p in mem)
            st = b.hstore[hid]
            got = 0.0
            for kind in ("fresh", "pres"):
                take = min(st[kind], need - got)
                st[kind] -= take
                got += take
            for kind in ("fresh", "pres"):
                take = min(b.common[kind], need - got)
                b.common[kind] -= take
                got += take
            got *= cook
            frac = got / need if need else 1
            if frac < 0.999:
                hungry.append((hid, mem, need - got))
            # parents give their share to children first (drive to continue)
            for p in mem:
                if frac >= 0.999:
                    share = p.eat_need()
                else:
                    share = p.eat_need() * min(1.0, frac * (1.3 if p.age < 12 else 0.85))
                need_p = p.eat_need()
                p.reserve = min(30.0, p.reserve + (share - need_p) + (0.5 if share >= need_p else 0))
        # the need-and-surplus test: does someone with plenty help a hungry family?
        if hungry:
            self._need_and_surplus(b, hh, hungry, ctx)
        # water
        mode = b.water_mode
        if mode == "fetch":
            haulers = sum(1 for p in b.members if p.task == "water" and p.working())
            dist = self.world.dist_fresh[b.r, b.c]
            cover = haulers * (14 if dist < 1200 else 8)
            ok_frac = min(1.0, cover / max(1, n))
        elif mode == "rain":
            ok_frac = min(1.0, (b.common["pots"] * 4 * self.rain) / max(1, n)) * (0.0 if ctx["season"] == 3 and temp < -5 else 1) + (0.35 if ctx["season"] == 3 else 0.1)
            ok_frac = min(1.0, ok_frac)
        else:
            ok_frac = 1.0
        for p in b.members:
            if rng.random() < ok_frac:
                p.thirst = 0
            else:
                p.thirst += 1
                if p.thirst == 2:
                    p.mem.add(self.day, "thirst", 1.0)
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
                if ctx["season"] == 3:
                    p.mem.add(self.day, "winter_hunger", 0.3)
                else:
                    p.mem.add(self.day, "hunger", 0.2)
            if p.thirst >= 1:
                p.health -= 0.3 * p.thirst / 2
            if cold > 0:
                frailty = 1.6 if (p.age < 5 or p.age > 60) else 1.0
                p.health -= cold * 0.12 * frailty
                if self.day % 15 == 0:
                    p.mem.add(self.day, "cold", min(1.0, cold * 3))
            if p.reserve > 5 and p.thirst == 0 and cold == 0 and p.sick == 0:
                p.health = min(1.0, p.health + 0.03)

    def _need_and_surplus(self, b, hh, hungry, ctx):
        rng = self.rng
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
            ghid, gmem, spare = rng.choice(rich)
            giver = max(gmem, key=lambda q: q.age if q.age >= 14 else -1)
            if giver.age < 14:
                continue
            closeness = np.mean([giver.rel.get(q.id, 0) for q in mem])
            kid_in_need = any(q.age < 12 for q in mem)
            g = giver.greed * self.cfg["greed_dial"]
            p_give = 0.35 + 0.6 * giver.kind - 0.6 * g + 0.3 * closeness + 0.2 * kid_in_need
            # bounded reason: if the band shrinks, my own survival is at risk too
            p_give += 0.2 * giver.patient * (1 if ctx["n"] < 25 else 0)
            st = b.hstore[ghid]
            if rng.random() < p_give:
                amt = min(spare * 0.5, short * 5)
                take_f = min(st["fresh"], amt)
                st["fresh"] -= take_f
                st["pres"] -= min(st["pres"], amt - take_f)
                b.hstore[hid]["fresh"] += amt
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
        rng = self.rng
        w = self.world
        n = ctx["n"]
        bad_water = b.water_mode == "stagnant" and not (self.knows(b, "pottery") and self.knows(b, "fire"))
        hh = max(1, len({self._hid(p) for p in b.members}))
        crowd = max(0.0, (n - 25) / 25) * (0.4 if b.has_latrine else 1.0) * (0.7 if b.huts >= hh else 1.0)
        infectious = [p for p in b.members if p.sick > 0 and p.sick_t > 2 and not p.quar]
        k = len(infectious)
        healers = [p for p in b.members if p.task == "heal" and p.working()]
        care = min(1.0, len(healers) * 4 / max(1, ctx["sick"] or 1))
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
        rng = self.rng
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
            moved = b.common["pres"] * 0.3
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
            "game": av["game"] > 10, "clay": bool(w.clay[rr, cc].any()),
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
        rng = self.rng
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
        if not b.has_well and self.knows(b, "well") and self.world.well_ok[b.r, b.c] and b.water_mode != "river":
            b.has_well = True
            self._event(b, "build", f"{b.name} digs a well")
        # fields yield at harvest
        if b.fields and ctx["doy"] == int(YEAR * 0.625):
            crop = sum(self.world.fertility[f] for f in b.fields) * 60 * self.rain
            b.common["pres"] += crop
            self._event(b, "harvest", f"{b.name} harvests {crop:.0f} days of grain from {len(b.fields)} fields")

    # ------------------------------------------------------------------ life cycle
    def _pair_up(self, b, initial=False):
        rng = self.rng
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
        rng = self.rng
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
                cause = "sickness" if p.sick > 0 else ("thirst" if p.thirst >= 2 else ("cold" if p.reserve > 0 else "hunger"))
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
        rng = self.nrng
        # nature: blend of both parents plus a little drift
        temper = np.clip((mom.temper + dad.temper) / 2 + rng.normal(0, 0.09, 5), 0, 1)
        # the drive itself is inherited, and can drift down the generations
        drive = np.clip((mom.drive + dad.drive) / 2 + rng.normal(0, 0.04, 2), 0.2, 1.5)
        kid = self._new_person(b, self.rng.choice("FM"), 0.0, temper, drive, mom, dad)
        kid.anc = {mom.id, dad.id}
        for par in (mom, dad):
            for g in (par.mother, par.father):
                if g:
                    kid.anc.add(g)
        r = self.kin_r(mom, dad)
        kid.frail = r                     # inbreeding makes children frailer
        kid.reserve = 10
        mom.kids.append(kid.id)
        dad.kids.append(kid.id)
        mom.mem.add(self.day, "birth", 1.5, who=kid.id)
        dad.mem.add(self.day, "birth", 1.5, who=kid.id)
        kid.rel[mom.id] = kid.rel[dad.id] = 0.9
        b.births += 1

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
                        if k not in p.know and p.age > 6 and self.rng.random() < 0.35:
                            p.know[k] = par.know[k] * self.rng.uniform(0.7, 1.0)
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
        here = self._site_score(b.r, b.c)
        # staying put has value: huts, fields, a well
        here *= 1 + 0.15 * min(3, b.huts / 3) + 0.5 * min(1, len(b.fields) / 5) + (0.5 if b.has_well else 0)
        if ctx["stock"] < 1 and self.rng.random() < 0.5:
            # hungry people know the land they have walked: look over it for something better
            for _ in range(8):
                L = ph.cells(ph.RESIDENTIAL_SEARCH_M)
                rr = int(np.clip(b.r + self.rng.randint(-L, L), 0, N - 1))
                cc = int(np.clip(b.c + self.rng.randint(-L, L), 0, N - 1))
                if self.world.habitable[rr, cc]:
                    b.sites[(rr, cc)] = self._site_score(rr, cc)
        if not b.sites:
            return
        # Scores remembered from scouting go stale (a spot looks rich until people live off it), which
        # was the root cause of camps flipping back and forth. Re-score the best few remembered
        # spots as they are today, and judge the one that still looks best.
        top_sites = sorted(b.sites.items(), key=lambda kv: -kv[1])[:4]
        fresh = {}
        for (rr_, cc_), _old in top_sites:
            fresh[(rr_, cc_)] = self._site_score(rr_, cc_)
            b.sites[(rr_, cc_)] = fresh[(rr_, cc_)]
        (r, c), s = max(fresh.items(), key=lambda kv: kv[1])
        # the real price of the walk: young children, elders and the sick slow everyone, and
        # winter marching kills; the huts, fields and well left behind are already in `here`.
        dist_km = math.hypot(r - b.r, c - b.c) * CELL / 1000
        slow = sum(1 for q in b.members if q.age < 5 or q.age > 60 or q.sick) / max(1, len(b.members))
        # cost: days of walking lost out of a mean stay (physics.py), worse with the slow and in winter
        walk_days = dist_km / ph.BAND_MOVE_KM_PER_DAY
        s *= max(0.0, 1 - (walk_days / ph.MEAN_STAY_DAYS) * (1 + 3 * slow) * (1.6 if self.season() == 3 else 1.0))
        urgency = 1.0
        if b.water_mode in ("rain", "stagnant"):
            urgency = 1.6
        if ctx["stock"] < 2:
            urgency *= 1.3
        emergency = b.water_mode in ("rain", "stagnant") or ctx["stock"] < 1
        threshold = 1.35 + 0.6 * lead.patient - 0.3 * lead.bold
        if s * urgency > here * threshold and math.hypot(r - b.r, c - b.c) > ph.cells(ph.MIN_MOVE_M):
            dist_km = math.hypot(r - b.r, c - b.c) * CELL / 1000
            self._event(b, "move", f"{lead.name} leads {b.name} {dist_km:.1f} km to new ground")
            b.r, b.c = r, c
            b.huts *= 0.3
            for f in b.fields:
                self.world.farmed[f] = max(0, self.world.farmed[f] - 0.5)
            b.fields = []
            b.has_well = False
            b.settled_days = 0
            b.common["fresh"] *= 0.5
            b.common["wood"] *= 0.3
            b.sites.pop((r, c), None)
            for p in b.members:
                p.cell = None
                p.next_think = self.day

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
        if self.rng.random() > pressure * 0.2:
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
        nb = Band(len(self.bands), mkname(self.rng), site[0], site[1], self.day, parent=b.id,
                  hue=(b.hue + self.rng.randint(25, 70)) % 360)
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
        rng = self.rng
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
        # a band too small to last joins friends (survive and continue)
        if self.day % 30 == 15:
            for a in live:
                if 0 < len(a.members) < 10 and a.contacts:
                    friends = [o for o in live if o is not a and o.id in a.contacts and a.relations[o.id] > -0.2 and len(o.members) >= 10]
                    if friends:
                        o = min(friends, key=lambda t: math.hypot(t.r - a.r, t.c - a.c))
                        for p in a.members:
                            p.band = o
                            p.cell = None
                            p.mem.add(self.day, "left_home", 2.0, where=a.id)
                            o.members.append(p)
                        for k in a.common:
                            o.common[k] += a.common[k]
                        for hid, h in a.hstore.items():
                            o.hstore[hid] = h
                        self._event(o, "merge", f"The last {len(a.members)} of {a.name} join {o.name}")
                        a.members = []
                        a.alive = False
        # raids by hungry, hostile bands
        if self.day % 20 == 0:
            for a in live:
                self._consider_raid(a, live)

    def _encounter(self, a, o):
        """Two people meet by the river. Who they are decides what happens."""
        rng = self.rng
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
            if rng.random() < 0.15:
                lose.health = -1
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
            g1, g2 = self.rng.choice(sorted(give_a)), self.rng.choice(sorted(give_o))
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
        rng = self.rng
        for b in live:
            for p in list(b.members):
                if p.partner is None and p.age >= 17 and p.unpaired_days > 150 and b.contacts:
                    friends = [o for o in live if o.id in b.contacts and b.relations[o.id] > -0.2 and o.members]
                    if not friends:
                        continue
                    if rng.random() < 0.3 * p.drive[1] * (0.5 + p.curious):
                        o = rng.choice(friends)
                        b.members.remove(p)
                        o.members.append(p)
                        p.band = o
                        p.cell = None
                        p.unpaired_days = 60
                        p.mem.add(self.day, "left_home", 2.0, where=b.id)
                        if rng.random() < 0.1:
                            self._event(o, "migrate", f"{p.name} leaves {b.name} to find a partner among {o.name}")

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
        if not targets or self.rng.random() > lead.bold * (1 - lead.kind) * lead.greed * 2:
            return
        o = max(targets, key=lambda t: t.common["pres"])
        fa = sum(1 for p in a.members if p.working() and p.age < 50)
        fo = sum(1 for p in o.members if p.working() and p.age < 50)
        win = self.rng.random() < fa / max(1, fa + fo) * (1.2 if self.knows(a, "spear") else 1)
        dead_a = dead_o = 0
        for side, k in ((a, 0.05), (o, 0.05)):
            for p in side.members:
                if p.working() and self.rng.random() < k:
                    p.health = -1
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
                x, z = pos_of(r, c)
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
            x, z = pos_of(b.r, b.c)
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
        return sum(len([p for p in b.members if p.alive]) for b in self.bands if b.alive)
