"""Run the simulation and print a yearly summary. Usage: python3 run.py [years] [seed]"""
import sys
import time
import pickle
from collections import Counter

from sim import Sim, YEAR


def main(years=20, seed=7, quiet=False, save=None, cfg=None):
    s = Sim(seed=seed, cfg=cfg)
    t = time.time()
    seen = 0
    for y in range(years):
        for _ in range(YEAR):
            s.step()
        live = [b for b in s.bands if b.alive]
        pop = s.population()
        if not quiet:
            kinds = Counter(k for d, _, k, _ in s.events[seen:])
            seen = len(s.events)
            know = Counter(k for b in live for p in b.members for k in p.know)
            print(f"y{y+1:3d} pop {pop:5d} bands {len(live):3d} | "
                  + " ".join(f"{b.name[:6]}:{len(b.members)}" for b in live[:14])
                  + f" | ev {dict(kinds)} | {time.time()-t:.0f}s")
        if pop == 0:
            break
    if save:
        with open(save, "wb") as f:
            pickle.dump(s, f)
    return s


if __name__ == "__main__":
    years = int(sys.argv[1]) if len(sys.argv) > 1 else 20
    seed = int(sys.argv[2]) if len(sys.argv) > 2 else 7
    s = main(years, seed)
    print("deaths", dict(s.deaths))
    print("first discoveries", {k: v[0] // YEAR for k, v in s.first_disc.items()})
