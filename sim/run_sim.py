"""Run the people-sim on a Land v2 world and save a log, the viewer JSON and the viewer page.

Usage:
  python3 run_sim.py --seed 1 --years 5 --size 32768      (test size, 256 cells a side)
  python3 run_sim.py --seed 1 --years 5 --size 220000     (full map, 1719 cells a side)
Outputs go to out/ (or --out): run_<seed>_<size>.log, .json and .html.
"""
import argparse
import os
import sys
import time
from collections import Counter

sys.path.insert(0, os.path.dirname(os.path.abspath(__file__)))

from land_adapter import LandMap  # noqa: E402
from sim import Sim, YEAR  # noqa: E402
from simulation_mode import LEGACY, NATURE, require_mode, mode_note  # noqa: E402


def year_row(s, y, prev_deaths, prev_stats, ev_from):
    """One year's summary as a dict (also used by the tests)."""
    deaths = {k: v - prev_deaths.get(k, 0) for k, v in s.deaths.items() if v - prev_deaths.get(k, 0)}
    kinds = Counter(k for _, _, k, _ in s.events[ev_from:])
    H = s.herds
    s.stats["herd_killed"] = int(H.killed.sum())
    s.stats["herd_starved"] = int(H.starved.sum())
    s.stats["herd_born"] = int(H.born.sum())
    kt = H.kind_totals()
    herds = dict(herds=H.herd_count(), animals=kt["grazer"] + kt["browser"], grazers=kt["grazer"],
                 browsers=kt["browser"],
                 killed=s.stats["herd_killed"] - prev_stats.get("herd_killed", 0),
                 starved=s.stats["herd_starved"] - prev_stats.get("herd_starved", 0),
                 born=s.stats["herd_born"] - prev_stats.get("herd_born", 0))
    return dict(year=y, pop=s.population(), bands=sum(1 for b in s.bands if b.alive),
                births=s.stats["births"] - prev_stats.get("births", 0),
                deaths=dict(sorted(deaths.items())), discoveries=kinds.get("discovery", 0),
                first_in_world=sum(1 for d, _ in s.first_disc.values() if (d - s.start_day) // YEAR == y - 1),
                moves=s.stats["moves"] - prev_stats.get("moves", 0),
                splits=s.stats["splits"] - prev_stats.get("splits", 0),
                walkers=len(s.travellers), herd=herds,
                hunting={k: s.stats[k] - prev_stats.get(k, 0)
                         for k in ("hunting_days", "big_kills", "small_kills", "hunting_food_pd")})


def run(seed=1, years=5, size=32768.0, out="out", quiet=False, world=None, export_files=True, *, mode=None):
    require_mode(mode)  # fail before building a map or creating output
    t0 = time.time()
    lines = []

    def say(msg):
        lines.append(msg)
        if not quiet:
            print(msg, flush=True)

    say(mode_note(mode))
    m = world or LandMap(seed=seed, size_m=size, years=years, log=lambda s: None)
    lw = m.land
    say(f"Land v2 seed {seed}: {m.N} x {m.N} cells of {m.CELL:.0f} m ({m.N * m.CELL / 1000:.1f} km), "
        f"latitude {lw.lat_deg:.1f}, built in {time.time() - t0:.1f}s; weather: {m.weather_note}")
    s = Sim(seed=seed, world=m, cfg=dict(frame_every=10), mode=mode)
    say(s.place_note)
    pop0 = s.population()
    say(f"start: {pop0} people in {len(s.bands)} bands, day {s.start_day + 1} of the year (drawn from the seed)")
    H = s.herds
    say(f"herds at start: {H.herd_count()} herds, animals by species {H.start_animals}")
    for line in H.sp_info.describe():
        say("  " + line)
    if getattr(H, "unplaced", None):
        say(f"  not placed (no ground with water in reach): {H.unplaced}")
    if pop0 == 0 and mode != NATURE:
        say("no camp ground on this map (open dry land with fresh water within the foraging radius); nothing to run")
        years = 0
    rows, snaps = [], {}
    prev_d, prev_s, ev = {}, {}, 0
    t1 = time.time()
    for y in range(1, years + 1):
        for _ in range(YEAR):
            s.step()
        snaps[s.day] = s.snapshot_people(per_band=6)
        r = year_row(s, y, prev_d, prev_s, ev)
        rows.append(r)
        prev_d, prev_s, ev = dict(s.deaths), dict(s.stats), len(s.events)
        say(f"year {y}: pop {r['pop']}, bands {r['bands']}, births {r['births']}, deaths {r['deaths']}, "
            f"discoveries {r['discoveries']} (first in world {r['first_in_world']}), moves {r['moves']}, "
            f"splits {r['splits']}, walking {r['walkers']}  [{time.time() - t1:.0f}s]")
        hr = r["herd"]
        ht = r["hunting"]
        say(f"  hunting: {ht['hunting_days']} worker-days, {ht['big_kills']} herd animals, "
            f"{ht['small_kills']} small stock animals, {ht['hunting_food_pd']:.1f} person-days of meat")
        say(f"  herds: {hr['herds']} herds, {hr['animals']} animals ({hr['grazers']} grazers, {hr['browsers']} "
            f"browsers); this year born {hr['born']}, killed by people {hr['killed']}, starved {hr['starved']}; "
            f"by species {H.totals()}")
        say(f"  herd travel this year, median and 90th percentile km from where each herd stood (CHECK against "
            f"herd.migration_check_km): {H.travel_report()}")
        if r["pop"] == 0 and mode != NATURE:
            say("everyone is dead")
            break
    say(f"total deaths by cause: {dict(sorted(s.deaths.items()))}")
    say(f"sim time {time.time() - t1:.1f}s for {len(rows)} years")
    if export_files:
        os.makedirs(out, exist_ok=True)
        stem = os.path.join(out, f"run_{seed}_{int(size)}")
        with open(stem + ".log", "w", encoding="utf-8") as f:
            f.write("\n".join(lines) + "\n\nCHRONICLE\n")
            for d, bid, k, txt in s.events:
                f.write(f"y{d // YEAR + 1} d{d % YEAR:03d} [{k}] {txt}\n")
        if rows:
            from export import export, build_html
            export(s, snaps, len(rows), stem + ".json", log=rows)
            build_html(stem + ".json", stem + ".html")
        print(f"wrote {stem}.log" + (", .json, .html" if rows else ""), flush=True)
    return s, rows


if __name__ == "__main__":
    ap = argparse.ArgumentParser(description=__doc__.splitlines()[0])
    ap.add_argument("--seed", type=int, default=1)
    ap.add_argument("--years", type=int, default=5)
    ap.add_argument("--size", type=float, default=32768.0, help="map side in metres (32768 test, 220000 full)")
    ap.add_argument("--out", default="out")
    modes = ap.add_mutually_exclusive_group(required=True)
    modes.add_argument("--nature-only", action="store_true", help="existing ecology without people; still under review")
    modes.add_argument("--legacy-diagnostic", action="store_true", help="explicitly run rejected people policies for diagnosis")
    a = ap.parse_args()
    run(a.seed, a.years, a.size, a.out, mode=NATURE if a.nature_only else LEGACY)
