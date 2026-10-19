from sim import Sim, YEAR
from collections import Counter
s=Sim(seed=7)
b=s.bands[2]
for d in range(YEAR):
    s.step()
    if d%30==0 and b.alive:
        rr,cc=b.r,b.c
        w=s.world; R=23
        sl=(slice(max(0,rr-R),rr+R+1),slice(max(0,cc-R),cc+R+1))
        t=Counter(p.task for p in b.members if p.working())
        print(d,s.season(),len(b.members),"forage %.0f game %.0f fish %.0f wood %.0f"%(w.forage[sl].sum(),w.game[sl].sum(),w.fish[sl].sum(),w.wood[sl].sum()),dict(t),"fresh %.0f pres %.0f"%(b.common['fresh'],b.common['pres']))
