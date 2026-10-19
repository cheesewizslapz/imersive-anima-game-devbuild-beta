from collections import Counter
import sim as S
from sim import Sim, YEAR
log=[]
orig=Sim._die
def die(self,p,b,cause):
    log.append((self.day,b.id,cause,round(p.age,1),round(p.reserve,1),p.thirst,round(p.sick,2),p.sick_t,round(p.health,2),p.task))
    orig(self,p,b,cause)
Sim._die=die
s=Sim(seed=7)
for d in range(90): s.step()
print(Counter((c) for _,bi,c,*r in log))
for row in log[:40]: print(row)
