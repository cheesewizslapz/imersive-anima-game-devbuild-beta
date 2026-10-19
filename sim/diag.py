import sys
from sim import Sim, YEAR
from world import pos_of
s=Sim(seed=int(sys.argv[2]) if len(sys.argv)>2 else 7)
for y in range(int(sys.argv[1])):
    for _ in range(YEAR): s.step()
    print(f"--- year {y+1} pop {s.population()}")
    for b in s.bands:
        if not b.alive: continue
        n=len(b.members); x,z=pos_of(b.r,b.c)
        rr,cc=s._catch(b); w=s.world
        print(f"{b.name[:8]:8} n{n:3d} b{b.births:3d} d{dict(b.dead)} water:{b.water_mode:8} T{w.temp_mean[b.r,b.c]:5.1f} "
              f"forage{w.forage[rr,cc].sum():6.0f} game{w.game[rr,cc].sum():5.0f} fish{w.fish[rr,cc].sum():5.0f} "
              f"stock{(b.common['fresh']+b.common['pres']+sum(h['fresh']+h['pres'] for h in b.hstore.values()))/max(1,n):5.1f} huts{b.huts:4.1f} wood{b.common['wood']:5.0f} know{len(set(k for p in b.members for k in p.know))}")
        b.births=0; b.dead.clear()
