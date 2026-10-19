import time, numpy as np
t=time.time()
import world_big as W
w=W.World(7)
print("built in %.1fs"%(time.time()-t))
N=W.N
print("height min/max", w.height.min(), w.height.max())
print("precip min/mean/max", w.precip.min(), w.precip.mean(), w.precip.max())
print("temp_mean min/mean/max", w.temp_mean.min(), w.temp_mean.mean(), w.temp_mean.max())
for i,n in enumerate(W.ZONE_NAMES): print(f"{n:13s} {(w.zone==i).mean()*100:5.1f}%  habitable {(w.habitable&(w.zone==i)).sum()}")
print("lake %.2f%% river %.2f%%"%(w.is_lake.mean()*100, w.is_river.mean()*100), "stagnant %.2f%%"%(w.stagnant.mean()*100))
print("max discharge m3/s", w.discharge.max())
for k,v in w.res.items(): print("res",k,int(v.sum()))
print("habitable %.0f%%"%(w.habitable.mean()*100))
print("fertility mean prairie", w.fertility[w.zone==0].mean(), "forest", w.fertility[w.zone==3].mean())
from PIL import Image
Image.fromarray(w.hillshade(512)).resize((1024,1024)).save("wb_map.png")
