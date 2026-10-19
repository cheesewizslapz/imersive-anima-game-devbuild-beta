from sim import Sim, YEAR
import numpy as np
s=Sim(seed=7)
for d in range(YEAR*2):
    s.step()
    if d%30==0:
        live=[b for b in s.bands if b.alive]
        st=[ (len(b.members), round(b.common['fresh']+b.common['pres']+sum(h['fresh']+h['pres'] for h in b.hstore.values()))) for b in live[:4]]
        print(d, s.season(), s.population(), st, dict(s.deaths))
    if s.population()==0: break
