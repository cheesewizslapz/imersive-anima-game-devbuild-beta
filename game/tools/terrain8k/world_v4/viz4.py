import numpy as np, json, sys
from PIL import Image, ImageDraw
from scipy import ndimage as ndi
Image.MAX_IMAGE_PIXELS=None
S='4m'; C=4.0; n=2048
Hc=np.load('Hc%s.npy'%S); ch=np.load('chan%s.npy'%S); lake=np.load('lake%s.npy'%S); A=np.load('accchan%s.npy'%S)*C*C   # catchment m2 on the curved channels
def hyp(a):
    gy,gx=np.gradient(a,C); sl=np.arctan(np.hypot(gx,gy)*1.5); asp=np.arctan2(-gx,gy)
    return np.clip(np.sin(np.radians(42))*np.cos(sl)+np.cos(np.radians(42))*np.sin(sl)*np.cos(np.radians(315)-asp),0,1)
asl=Hc+60; t_=np.clip(asl/700,0,1)
stops=np.array([[70,125,70],[120,150,80],[170,160,110],[150,125,100],[240,240,245]],float); x=t_*4; i=np.minimum(x.astype(int),3); f=(x-i)[...,None]
c=(stops[i]*(1-f)+stops[i+1]*f)*(0.4+0.8*hyp(Hc)[...,None])
U='/mnt/user-data/uploads/GameEngine/'
sw=np.array(Image.open(U+'immersive-anima-v4.3/data/world8k/maps/water_mask_8k_8192.png')).reshape(n,4,n,4).__eq__(5).mean(axis=(1,3))>0.5
W=np.array([40,110,210.])
c[lake|sw]=c[lake|sw]*0.25+W*0.75
for thr,rad in ((57600,0),(256000,1),(1.28e6,2),(5.1e6,3)):
    m=ch&(A>=thr)
    if rad: m=ndi.binary_dilation(m,iterations=rad)
    c[m]=W
img=Image.fromarray(np.clip(c,0,255).astype(np.uint8)); d=ImageDraw.Draw(img)
falls=[f for f in json.load(open('falls_v2_4m.json')) if -4040<f[1]<4040 and -4040<f[2]<4040]
kept=falls
for dr,x,z,a in kept:
    X=(x+4096)/C; Z=(z+4096)/C; r=6+min(dr,300)/14; d.ellipse([X-r,Z-r,X+r,Z+r],outline=(255,255,255),width=4)
for nm,x,z,col in (('tree',-1859,-1220,(255,40,40)),('dragon',-3380,-760,(40,120,255)),('garage',0,0,(255,255,0))):
    X=(x+4096)/C; Z=(z+4096)/C; d.ellipse([X-9,Z-9,X+9,Z+9],outline=col,width=4); d.text((X+12,Z-6),nm,fill=col)
img.save('hydro4_full.png'); img.resize((1400,1400),Image.LANCZOS).save(sys.argv[1])
img.crop((1300,0,2048,900)).save('hydro4_ne_crop.png')
print('falls drawn',len(kept))
