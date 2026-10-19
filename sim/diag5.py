import sys, time
from collections import Counter
from sim import Sim, YEAR
yrs=int(sys.argv[1]); seed=int(sys.argv[2])
s=Sim(seed=seed); t=time.time()
for y in range(yrs):
    for _ in range(YEAR): s.step()
    if (y+1)%10==0 or y==0:
        live=[b for b in s.bands if b.alive]
        print(f"y{y+1} pop {s.population()} bands {len(live)} {time.time()-t:.0f}s", flush=True)
ev=Counter(k for d,_,k,_ in s.events)
print("events",dict(ev))
print("per band-year: leader changes %.2f moves %.2f"%(ev['leader']/ (yrs*10), ev['move']/(yrs*10)))
print("first disc",{k:v[0]//YEAR for k,v in s.first_disc.items()})
print("deaths",dict(s.deaths))
