import numpy as np, itertools, sys
M={'protan':np.array([[0.152286,1.052583,-0.204868],[0.114503,0.786281,0.099216],[-0.003882,-0.048116,1.051998]]),
   'deutan':np.array([[0.367322,0.860646,-0.227968],[0.280085,0.672501,0.047413],[-0.011820,0.042940,0.968881]]),
   'tritan':np.array([[1.255528,-0.076749,-0.178779],[-0.078411,0.930809,0.147602],[0.004733,0.691367,0.303900]])}
def lin(c): c=np.array(c)/255; return np.where(c<=.04045,c/12.92,((c+.055)/1.055)**2.4)
def srgb(l): l=np.clip(l,0,1); return np.where(l<=.0031308,l*12.92,1.055*l**(1/2.4)-.055)
def lab(rgb):
    l=lin(rgb); X=np.array([[0.4124,0.3576,0.1805],[0.2126,0.7152,0.0722],[0.0193,0.1192,0.9505]])@l
    X=X/np.array([0.95047,1,1.08883]); f=np.where(X>0.008856,np.cbrt(X),7.787*X+16/116)
    return np.array([116*f[1]-16,500*(f[0]-f[1]),200*(f[1]-f[2])])
def hx(h): h=h.lstrip('#'); return [int(h[i:i+2],16) for i in (0,2,4)]
def sim(rgb,k): return srgb(M[k]@lin(rgb))*255
pal=dict(a.split('=') for a in sys.argv[1].split(','))
pairs=[p.split('/') for p in sys.argv[2].split(',')]
for a,b in pairs:
    row=[f'{a:>9}/{b:<9}']
    for k in ['normal','protan','deutan','tritan']:
        ca,cb=hx(pal[a]),hx(pal[b])
        if k!='normal': ca,cb=sim(ca,k),sim(cb,k)
        row.append(f'{k[:3]} {np.linalg.norm(lab(ca)-lab(cb)):5.1f}')
    print('  '.join(row))
