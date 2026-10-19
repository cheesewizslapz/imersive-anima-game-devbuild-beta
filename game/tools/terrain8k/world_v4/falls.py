import numpy as np, json
n=2048; P=n+2; C=4.0; O=-4096.0
par=np.load('parent4m.npy'); bed=np.load('bedcells4m.npy'); ch=np.load('chancells4m.npy'); A=np.load('acc4m.npy')*16
bedP=np.full(P*P,np.nan); bedP.reshape(P,P)[1:-1,1:-1]=bed
chP=np.zeros(P*P,bool); chP.reshape(P,P)[1:-1,1:-1]=ch
AP=np.zeros(P*P); AP.reshape(P,P)[1:-1,1:-1]=A
cells=np.nonzero(chP & (AP>150000))[0]          # streams with >0.15 km2 catchment
res=[]
for i in cells:
    j=i; d=0.0
    for _ in range(12):
        p=par[j]
        if p==j or p<0: break
        dy=abs(p//P-j//P); dx=abs(p%P-j%P); d+=C*(1.4142 if dx and dy else 1.0); j=p
    if d<1: continue
    drop=bedP[i]-bedP[j]
    if not np.isnan(drop) and drop>18 and drop/d>1.0:
        y,x=divmod(i,P); res.append((float(drop),float(O+(x-0.5)*C),float(O+(y-0.5)*C),float(AP[i])))
res.sort(reverse=True); kept=[]
for r in res:
    if all((r[1]-k[1])**2+(r[2]-k[2])**2>150**2 for k in kept): kept.append(r)
json.dump(kept,open('falls_v2_4m.json','w'))
print(len(kept)); 
for k in kept[:30]: print('drop %.0f m at (%.0f, %.0f), catchment %.2f km2'%(k[0],k[1],k[2],k[3]/1e6))
