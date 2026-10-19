from pathlib import Path
from collections import Counter
import json,csv
from PIL import Image
R=Path(__file__).parent;D=R/'data';G=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
biomes=json.loads((G/'data/world8k/biome_legend_8k.json').read_text(encoding='utf-8'))['biomes'];bn={b['id']:b['key'] for b in biomes}
im=Image.open(G/'data/world8k/maps/biome_8k_2048.png')
cells=load('surface_coverage');bands={'R01':[1,2],'R02':[2,3,4],'R03':[4,5],'R04':[5,6],'R05':[5,6],'R06':[6,7],'R07':[7],'R08':[7,8,9],'R09':[8,9,10],'R10':[8,9],'R11':[9,10]}
rules={'Fishing':{0,1,2,18},'Mining':{8,9,15,17},'Woodcutting':{5,6,7,14},'Foraging':{4,5,6,12,13,14},'Hunting':{5,6,7,12,14,16,17},'Relic Recovery':{10,11,15}}
patches=[]
for cell in cells:
 x0=round((cell['x_min']+4096)/4);z0=round((cell['z_min']+4096)/4)
 crop=im.crop((x0,z0,x0+256,z0+256));hist=crop.histogram();top=sorted([(i,n) for i,n in enumerate(hist) if n],key=lambda r:r[1],reverse=True)
 cell['biomes']=[dict(id=i,key=bn.get(i,'unknown'),share_percent=round(n/65536*100,2)) for i,n in top]
 cell['resource_bands']=sorted(set([1]+bands[cell['region']]))
 for skill,allowed in rules.items():
  candidates=[]
  for iz in range(24,256,48):
   for ix in range(24,256,48):
    biome=im.getpixel((x0+ix,z0+iz))
    if biome in allowed:
     wx=cell['x_min']+ix*4;wz=cell['z_min']+iz*4
     if wx*wx+wz*wz<250**2:continue
     if (wx+1859)**2+(wz+1220)**2<420**2:continue
     candidates.append((wx,wz,biome))
  for k,(wx,wz,biome) in enumerate(candidates[:3],1):
     patches.append(dict(id=f'{cell["id"]}_{skill.upper().replace(" ","_")}_{k}',cell=cell['id'],skill=skill,x=wx,z=wz,biome=bn[biome],material_bands=sorted(set([1]+bands[cell['region']])),patch_radius_m=18 if skill!='Hunting' else 70,placement_status='Biome-backed candidate, requires live slope/collision/water inspection.',yield_rule='Personal credit. Common low-band and local-band nodes are separate visible objects within the patch, never the same object changing grade for each player.'))
save('surface_coverage',cells);save('resource_patches',patches)
creatures=load('creatures');spawns=[]
for cell in cells:
 for c in [c for c in creatures if c['region']==cell['region']][:3]:
  spawns.append(dict(id=cell['id']+'_'+c['id'],cell=cell['id'],creature=c['id'],type='habitat candidate',active_packs=2,pack_size=[3,5],exclusions=['protected home','public road lane','active boss space','occupied player claim','quest refuge'],respawn='Five minutes after area is empty; never inside eighty metres of active players.',distant='Persist habitat state, reduce representation; autonomous ecology is a future integration, not claimed here.'))
save('habitat_plan',spawns)
(R/'21-Resource-and-Habitat-Placement.md').write_text('# Resource and habitat placement\n\nThe surface plan now samples the actual 2048-pixel biome-class image, not the colored overview by eye. Each square-kilometre cell records its biome shares. Candidate resource patches use compatible sampled ground and exclude the origin keep-free area and proposed city core. The output is a placement design, not verified slope, collision or water level.\n\n[Biome-backed resource candidates](data/resource_patches.csv), [cell composition and intent](data/surface_coverage.csv), [habitat candidates](data/habitat_plan.csv), [installed islands](data/islands.csv).\n\nWater activities are placed only on sampled river, lake, pool or basin classes. Mining uses rock/scree/summit/tepui classes; managed timber uses wooded classes; forage uses living ground; hunting uses habitat; ordinary relic surveying uses permitted work/ruin approaches. A cell lacking a suitable class does not receive a fake resource merely to fill a checklist. Farming and processing occur at licensed beds and stations. Current material-band coverage reaches ten through the late Fire Country and seal regions.\n\nThree candidates per compatible activity per cell form an inspectable initial list. Final placement should cluster resources along readable local terrain and preserve the sixty-percent quiet/habitat share. Do not spawn them at uniform intervals simply because a survey sampled a grid. Each approved patch later records its final height, footprint, route visibility and screenshot.\n',encoding='utf-8')
print(f'{len(patches)} biome-backed patch candidates, {len(spawns)} habitat records')
