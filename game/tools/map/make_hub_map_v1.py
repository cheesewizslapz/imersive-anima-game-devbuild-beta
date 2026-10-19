# Hub region map for the in-game M map (Claude, Oct 11, 2026): painted colours + toon hillshade + water + trails.
import json, math, numpy as np
from PIL import Image, ImageDraw, ImageFilter
R="/tmp/claude-0/-home-claude-anima-hub/34fa1130-0b7f-5ff9-884a-94a70e995f3e/scratchpad/build/world_data/out/region_hub/"
O="/tmp/claude-0/-home-claude-anima-hub/34fa1130-0b7f-5ff9-884a-94a70e995f3e/scratchpad/map/out/"
N=2048; F=4096//N
h=np.fromfile(R+"region_height_4096.r16",dtype="<u2").astype(np.float32).reshape(4096,4096)*0.01
col=np.asarray(Image.open(R+"region_colour_4096.png").convert("RGB")).astype(np.float32)/255.0
wm=np.asarray(Image.open(R+"region_water_mask_4096.png"))
meta=json.load(open(R+"region_meta.json"))
hs=h.reshape(N,F,N,F).mean(axis=(1,3)); cs=col.reshape(N,F,N,F,3).mean(axis=(1,3)); ws=wm.reshape(N,F,N,F).max(axis=(1,3))
# toon hillshade: light from the north-west, 3 soft bands
gy,gx=np.gradient(hs, 2.0*F/2)
ex=2.2
nx,nz,ny=-gx*ex,-gy*ex,np.ones_like(hs)
l=np.array([-0.6,0.55,-0.55]); l=l/np.linalg.norm(l)   # (x, up, z): from north-west, above
dot=(nx*l[0]+ny*l[1]+nz*l[2])/np.sqrt(nx*nx+ny*ny+nz*nz)
band=np.clip(dot,0,1)
band=np.where(band>0.82,1.0,np.where(band>0.55,0.86,0.68))
shade=Image.fromarray((band*255).astype(np.uint8)).filter(ImageFilter.GaussianBlur(0.8))
band=np.asarray(shade).astype(np.float32)/255.0
img=cs*band[...,None]*1.08
water=ws>0
wc=np.array([0.20,0.62,0.86]); deep=np.array([0.12,0.42,0.72])
img[water]=wc*0.9+deep*0.1
img=np.clip(img,0,1)
im=Image.fromarray((img*255).astype(np.uint8))
# shoreline ink
wimg=Image.fromarray((water*255).astype(np.uint8))
edge=np.asarray(wimg.filter(ImageFilter.FIND_EDGES)).astype(bool)
a=np.asarray(im).copy(); a[edge]=(30,60,110); im=Image.fromarray(a)
d=ImageDraw.Draw(im)
def px(x,z): return ((x+2048)/F,(z+2048)/F)
for name,t in meta["trails"].items():
    pts=[px(p[0],p[1]) for p in t["points"]]
    d.line(pts,fill=(70,45,30),width=5); d.line(pts,fill=(236,206,150),width=3)
# clearing and garage pad (region coords: clearing (0,0), garage pad x -17..17 z -42..-10)
cx,cz=px(0,0); d.ellipse([cx-12,cz-12,cx+12,cz+12],outline=(70,45,30),width=2,fill=(240,222,180))
g0=px(-17,-42); g1=px(17,-10); d.rounded_rectangle([g0[0],g0[1],g1[0],g1[1]],radius=4,fill=(110,140,90),outline=(40,50,40),width=2)
im.save(O+"hub_map.jpg",quality=88)
# places: Godot world coordinates (Godot z = region z + 26; Godot y = metres - 60)
def H(x,zg):  # terrain height (Godot y) at Godot x,z
    i=int(round(x+2048)); j=int(round(zg-26+2048)); return float(h[j,i]-60.0)
def wet(x,zg):
    i=int(round(x+2048)); j=int(round(zg-26+2048)); return bool(wm[max(0,j-3):j+4,max(0,i-3):i+4].max()>0)
def steep(x,zg):
    i=int(round(x+2048)); j=int(round(zg-26+2048)); p=h[j-2:j+3,i-2:i+3]; return float(p.max()-p.min())>1.6
def dry_near(x,z,toward=None,maxr=60):
    if not wet(x,z) and not steep(x,z): return (x,z)
    best=None
    for r in range(2,maxr,2):
        for k in range(0,360,15):
            a=math.radians(k); xx=x+r*math.cos(a); zz=z+r*math.sin(a)
            if not wet(xx,zz) and not steep(xx,zz):
                score=r if toward is None else r+0.02*math.hypot(xx-toward[0],zz-toward[1])
                if best is None or score<best[0]: best=(score,xx,zz)
        if best: return (best[1],best[2])
    return (x,z)
lake=meta["oxbow_lakes"][0]; lc=(lake["centre"][0],lake["centre"][1]+26); r0=lake["radius_m"]+24
dv=np.array([0-lc[0],26-lc[1]]); dv=dv/np.linalg.norm(dv)
lip=meta["waterfall"]["lip"]
places=[
 {"id":"garage","name":"Garage","note":"inside the big door","x":0.0,"y":0.05,"z":10.6,"look":[0,1,0],"interior":True},
 {"id":"loft","name":"Loft lounge","note":"up the spiral stair","x":-2.6,"y":4.05,"z":-7.6,"look":[-9.2,4.5,-11.2],"interior":True},
 {"id":"clearing","name":"Clearing","note":"in front of the garage","x":2.0,"z":40.0,"look":[-1,4.4,8]},
 {"id":"gazebo","name":"Gazebo & holotable","note":"E at the table","x":-6.0,"z":30.0,"look":[-14,1.6,25.6]},
 {"id":"glade","name":"Giant's glade","note":"the mossback lives here","x":28.0,"z":31.0,"look":[40,3,28]},
 {"id":"river","name":"River bank","note":"the alien Amazon","x":-540.0,"z":590.0,"look":[-660,-38,800]},
 {"id":"waterfall","name":"Waterfall","note":"plunge pool view","x":700.0,"z":-770.0,"look":[707,45,-905]},
 {"id":"falls_top","name":"Top of the falls","note":"plateau above the cliff","x":lip[0]-40.0,"z":lip[1]+26-30.0,"look":[0,0,26]},
 {"id":"lake","name":"Oxbow lake","note":"far west","x":float(lc[0]+dv[0]*r0),"z":float(lc[1]+dv[1]*r0),"look":[lc[0],-37,lc[1]]},
 {"id":"west_trail","name":"West trail end","note":"1.6 km trail from the clearing","x":-1518.3,"z":545.0,"look":[0,0,26]},
]
for p in places:
    if p.get("interior"): continue
    x,z=dry_near(p["x"],p["z"],toward=(0,26))
    p["x"]=round(float(x),1); p["z"]=round(float(z),1); p["ground_y"]=round(H(x,z),2)
    p["wet"]=wet(x,z); p["steep"]=steep(x,z)
out={"about":"Places for the hub's M map and fast travel (Claude, Oct 11, 2026). Godot world coordinates; y for outdoor places comes from Terrain3D at run time.",
     "map_image":"res://data/map/hub_map.jpg","map_size_m":4096,"map_origin_godot":[-2048.0,-2022.0],
     "meters_per_pixel":F,"places":places}
json.dump(out,open(O+"hub_places.json","w"),indent=1)
for p in places: print(p["id"],p["x"],p["z"],p.get("ground_y"),p.get("wet"),p.get("steep"))
