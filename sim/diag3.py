import sys
from collections import Counter
from sim import Sim, YEAR
s=Sim(seed=7)
bi=int(sys.argv[1]); b=s.bands[bi]
for d in range(int(sys.argv[2]) if len(sys.argv)>2 else 240):
    s.step()
    if d%6==5 and b.alive:
        n=len(b.members); doy=d%YEAR
        T=s.world.temperature(b.r,b.c,doy,s.year_anom)
        tasks=Counter(p.task for p in b.members if p.working())
        res=sum(p.reserve for p in b.members)/max(1,n); hl=sum(p.health for p in b.members)/max(1,n)
        st=(b.common['fresh']+b.common['pres']+sum(h['fresh']+h['pres'] for h in b.hstore.values()))
        print(d, s.season(), n, f"T{T:5.1f} res{res:4.1f} hp{hl:.2f} stock{st:5.0f} wood{b.common['wood']:4.0f} huts{b.huts:3.1f} sick{sum(1 for p in b.members if p.sick>0)} thirst{sum(1 for p in b.members if p.thirst)}", dict(tasks.most_common(5)))
