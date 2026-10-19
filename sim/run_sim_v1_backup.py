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


def year_row(s, y, prev_deaths, prev_stats, ev_from):
    """One year's summary as a dict (also used by the tests)."""
    deaths = {k: v - prev_deaths.get(k, 0) for k, v in s.deaths.items() if v - prev_deaths.get(k, 0)}
    kinds = Counter(k for _, _, k, _ in s.events[ev_from:])
    return dict(year=y, pop=s.population(), bands=sum(1 for b in s.bands if b.alive),
                births=s.stats["births"] - prev_stats.get("births", 0),
                deaths=dict(sorted(deaths.items())), discoveries=kinds.get("discovery", 0),
                first_in_world=sum(1 for d, _ in s.first_disc.values() if d // YEAR == y - 1),
                moves=s.stats["moves"] - prev_stats.get("moves", 0),
                splits=s.stats["splits"] - prev_stats.get("splits", 0),
                walkers=len(s.travellers))


def run(seed=1, years=5, size=32768.0, out="out", quiet=False, world=None, export_files=True):
    t0 = time.time()
    lines = []

    def say(msg):
        lines.append(msg)
        if not quiet:
            print(msg, flush=True)

    m = world or LandMap(seed=seed, size_m=size, years=years, log=lambda s: None)
    lw = m.land
    say(f"Land v2 seed {seed}: {m.N} x {m.N} cells of {m.CELL:.0f} m ({m.N * m.CELL / 1000:.1f} km), "
        f"latitude {lw.lat_deg:.1f}, built in {time.time() - t0:.1f}s; weather: {m.weather_note}")
    s = Sim(seed=seed, world=m, cfg=dict(frame_every=10))
    say(s.place_note)
    pop0 = s.population()
    say(f"start: {pop0} people in {len(s.bands)} bands")
    if pop0 == 0:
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
        if r["pop"] == 0:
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
    a = ap.parse_args()
    run(a.seed, a.years, a.size, a.out)
