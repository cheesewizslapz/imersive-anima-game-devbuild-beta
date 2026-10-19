import sys
from collections import Counter
from sim import Sim, YEAR
s=Sim(seed=7)
b=s.bands[2]
prev=None
for d in range(240):
    s.step()
    if d%15==14:
        n=len(b.members)
        tasks=Counter(p.task for p in b.members if p.working())
        nw=sum(1 for p in b.members if p.working())
        res=sum(p.reserve for p in b.members)/max(1,n); hl=sum(p.health for p in b.members)/max(1,n)
        print(d, s.season(), n, 'workers',nw, dict(tasks), f"res{res:.1f} health{hl:.2f} common{ {k:round(v) for k,v in b.common.items()} } know{Counter(k for p in b.members for k in p.know)}")
