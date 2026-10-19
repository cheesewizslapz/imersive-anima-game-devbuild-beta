"""Independent acceptance of survey evidence, not game release acceptance."""
import json,math,hashlib,collections,html
from pathlib import Path
import numpy as np
ROOT=Path(__file__).resolve().parent;DATA=ROOT/'data';OUT=ROOT/'production/terrain-fit'
def read(n):return json.loads((DATA/(n+'.json')).read_text(encoding='utf-8'))
d=read('terrain_fit');by={r['id']:r for r in d['records']};checks=[];failures=[]
def check(ok,message):
    checks.append(message)
    if not ok:failures.append(message)
check(len(by)==len(d['records']),'Unique fitted IDs')
for name in ['opening_build_sites','opening_local_blocking','opening_grave_candidates','gravesite_candidates','settlement_blocks','resource_node_contracts']:
    for r in read(name):check(r['id'] in by,'Survey coverage '+r['id'])
check(len(d['envelopes'])==70,'All 11 regional, 12 settlement and 47 district envelopes surveyed')
for r in d['records']:
    check(not r['physics_verified'] and not r['navigation_verified'],'Evidence boundaries '+r['id'])
    if r['status']=='surface_fit':
        m=r['measurement'];check(m['wet_fraction']==0 and not m['terrain_hole'],'Dry unholed surface '+r['id'])
        check(abs(r['survey_xyz'][1]-m['ground_y'])<.01,'Installed height datum '+r['id'])
    if r['status']=='consolidated_source':
        replacement=by.get(r['replacement_id']);check(replacement and replacement['status'] in ['surface_fit','water_fit'],'Usable resource replacement '+r['id'])
        nodes={v['id']:v for v in read('resource_node_contracts')};a=nodes[r['id']];b=nodes[r['replacement_id']]
        check(all(a[k]==b[k] for k in ['output_item_id','gathering_skill','minimum_skill_level']),'Same resource unlock and output '+r['id'])
for r in read('opening_build_sites'):check(by[r['id']]['status']=='surface_fit','Opening ground fit '+r['id'])
opening_routes=[r for r in d['routes'] if r['category']=='opening']
check(len(opening_routes)==6 and all(r['status']=='heightfield_corridor' for r in opening_routes),'All six opening connections have terrain corridors')
returns=[r for r in d['routes'] if r['category']=='grave_return' and r['from_id'].startswith('OPEN')]
check(len(returns)==3 and all(r['status']=='heightfield_corridor' for r in returns),'All three opening grave returns have terrain corridors')
for r in d['routes']:
    if r['status']=='heightfield_corridor':
        points=r['points_xyz'];check(len(points)>1,'Nonempty terrain route '+r['id'])
        for a,b in zip(points,points[1:]):
            run=math.hypot(a[0]-b[0],a[2]-b[2]);check(run>0 and abs(a[1]-b[1])/run<=.401,'Terrain route grade '+r['id'])
    else:check(bool(r.get('construction_contract')),'Explicit crossing/vertical connection contract '+r['id'])
blocks={r['id']:r for r in read('settlement_blocks')}
for r in d['records']:
    if r['id'] not in blocks or r['status']!='engineered_floor_fit':continue
    b=blocks[r['id']]
    if r['id'].startswith(('SET04','SET12')):
        y=r['survey_xyz'][1];m=r['measurement'];deck=r['id'] in ['SET04_BLOCK01','SET12_BLOCK01','SET12_BLOCK02']
        check(y>=m['water_y']+2.99 if deck else y>=m['max_y']+.99 and y+b['size_m'][1]<=m['water_y']-2.99,'Water floor/headroom '+r['id'])
surface=[r for r in d['records'] if r['kind']=='building' and r['status'] in ['surface_fit','engineered_floor_fit']]
for i,a in enumerate(surface):
    for b in surface[i+1:]:
        if a['settlement']!=b['settlement']:continue
        pa,pb=a['survey_xyz'],b['survey_xyz'];sa=blocks[a['id']]['size_m'];sb=blocks[b['id']]['size_m']
        collide=abs(pa[0]-pb[0])<(sa[0]+sb[0])/2 and abs(pa[2]-pb[2])<(sa[2]+sb[2])/2 and not(pa[1]+sa[1]<=pb[1] or pb[1]+sb[1]<=pa[1])
        check(not collide,'Building envelopes separated '+a['id']+' '+b['id'])
for s in d['material_source_coverage']:check(s['status']!='unresolved_source','Material supply retained '+s['id'])
manifest=json.loads((OUT/'installed/manifest.json').read_text());game=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
for r in manifest['regions']:
    p=game/'world_data/region_data'/r['file'];check(hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256'],'Installed terrain unchanged '+r['file'])
for r in manifest['water']:
    p=game/r['mesh'].removeprefix('res://');check(hashlib.sha256(p.read_bytes()).hexdigest()==r['sha256'],'Installed water unchanged '+r['name'])
report=dict(checks=len(checks),failed=len(failures),failures=failures,evidence='Installed geometry-resource survey and data invariants. No game navigation, physics, art or player acceptance.',record_counts=d['counts'],route_counts=d['route_counts'])
(OUT/'validation.json').write_text(json.dumps(report,indent=2),encoding='utf-8')

payload=json.dumps(d,ensure_ascii=False).replace('</','<\\/')
page='''<!doctype html><html lang="en"><meta charset="utf-8"><meta name="viewport" content="width=device-width,initial-scale=1"><title>Terrain fitting review</title><style>body{margin:30px auto;max-width:1200px;padding:0 20px;background:#142421;color:#e8ecdc;font:16px/1.55 system-ui}a{color:#9be1d3}h1{line-height:1.15}.cards{display:flex;flex-wrap:wrap;gap:12px}.card,details{background:#203830;padding:16px;border:1px solid #527167;border-radius:8px;margin:12px 0}.card{flex:1;min-width:200px}input,select{padding:12px;margin:8px;background:#f0f2e7;color:#13251f;max-width:90%}pre{white-space:pre-wrap;overflow-wrap:anywhere;font-size:13px}summary{cursor:pointer}small{color:#becfc2}img{width:100%;border:1px solid #648577}.warning{color:#ffd48c}</style><h1>Terrain fitting · installed world survey</h1><p>Same geography. Corrected placement heights, dry footprints, lake-city floors and terrain corridors.</p><p><a href="World-Visual-Atlas.html#SITE_OPEN_INN">Open the interactive world map</a> · <a href="58-Installed-Terrain-Fitting.md">Builder handoff</a></p><div class="cards"><div class="card"><b>Opening</b><p>7 dry sites, 6 connecting corridors and 3 grave returns measured.</p></div><div class="card"><b>World preserved</b><p>64 installed terrain regions and 168 water meshes read without modification.</p></div><div class="card"><b>Evidence boundary</b><p>Geometry-resource survey. Final collision, navigation, doorways and player travel remain build checks.</p></div></div><p class="warning">A fitted floor can require a new deck, terrace or sealed chamber. A corridor passing the terrain survey is not a baked navmesh. No beta or playtest acceptance is implied.</p><div id="totals"></div><img src="production/terrain-fit/opening-survey.png" alt="Opening sites and corridors over measured terrain and water"><h2>Inspect every fit and remaining construction requirement</h2><input id="search" placeholder="Find inn, SET12, resource ID…" aria-label="Find terrain record"><select id="filter" aria-label="Survey status"><option value="">All statuses</option></select><div id="rows"></div><script>const D=__DATA__;const esc=v=>String(v??'').replace(/[&<>\"]/g,c=>({'&':'&amp;','<':'&lt;','>':'&gt;','\"':'&quot;'}[c]));const all=[...D.records,...D.routes.map(r=>({...r,kind:'route'}))];for(const s of [...new Set(all.map(r=>r.status))]){const o=document.createElement('option');o.value=s;o.textContent=s.replaceAll('_',' ');document.querySelector('#filter').append(o)}document.querySelector('#totals').innerHTML='<p>'+D.records.length+' surveyed records; '+D.envelopes.length+' envelopes; '+D.routes.length+' connections. '+D.material_source_coverage.length+' material-source contracts checked.</p>';function draw(){let q=document.querySelector('#search').value.toLowerCase(),f=document.querySelector('#filter').value;document.querySelector('#rows').innerHTML=all.filter(r=>(!f||r.status===f)&&(!q||JSON.stringify(r).toLowerCase().includes(q))).map(r=>'<details><summary>'+esc(r.id)+' · '+esc(r.status.replaceAll('_',' '))+'</summary><p><a href="World-Visual-Atlas.html#'+encodeURIComponent(r.kind==='route'?'TERRAIN_'+r.id:r.id)+'">View on map</a></p><pre>'+esc(JSON.stringify(r,null,2))+'</pre></details>').join('')}document.querySelector('#search').oninput=draw;document.querySelector('#filter').onchange=draw;draw();window.TERRAIN_REVIEW=D;</script></html>'''.replace('__DATA__',payload)
(ROOT/'Terrain-Fit-Review.html').write_text(page,encoding='utf-8')

# Data-derived scientific map: water and ground come from installed resources.
import matplotlib
matplotlib.use('Agg')
import matplotlib.pyplot as plt
H=np.load(OUT/'height.npy',mmap_mode='r');W=np.load(OUT/'water.npy')
x0,x1,z0,z1=-1570,-920,840,1410
terrain=H[z0+4096:z1+4096,x0+4096:x1+4096]
fig,ax=plt.subplots(figsize=(12,9));ax.imshow(terrain,extent=[x0,x1,z1,z0],cmap='gist_earth',vmin=-45,vmax=10)
water=W[(z0+4096)//4:(z1+4096)//4,(x0+4096)//4:(x1+4096)//4]
ground=H[(z0+4096)//4*4:(z1+4096)//4*4:4,(x0+4096)//4*4:(x1+4096)//4*4:4]
wet=np.where(np.isfinite(water)&(water>ground+.05),1,np.nan)
ax.imshow(wet,extent=[x0,x1,z1,z0],cmap='Blues',vmin=0,vmax=1,alpha=.7)
for r in d['routes']:
    if r['category']=='opening' or (r['category']=='grave_return' and r['from_id'].startswith('OPEN')):
        ps=r['points_xyz'];ax.plot([p[0] for p in ps],[p[2] for p in ps],color='#f8d777',lw=2)
for r in d['records']:
    if r['kind']=='opening':
        p=r['survey_xyz'];old=r['original_xyz'];ax.scatter(p[0],p[2],color='#baffdc',edgecolor='black',s=70,zorder=4);ax.annotate(r['id'].replace('SITE_OPEN_','').title(),(p[0],p[2]),xytext=(6,-12),textcoords='offset points',fontsize=10,color='white',bbox=dict(facecolor='#183328',alpha=.9,pad=3))
        if r['moved_m']>1:ax.plot([old[0],p[0]],[old[2],p[2]],'--',color='#ff8875');ax.scatter(old[0],old[2],marker='x',color='#ff8875',s=80)
    if r['kind']=='grave' and r['id'].startswith('OPEN'):
        p=r['survey_xyz'];ax.scatter(p[0],p[2],marker='s',color='#fff6bf',edgecolor='black',s=40)
ax.set_title('Opening terrain fit — installed heights and water\nYellow: terrain corridors · Red dashed: corrected wet placements · Squares: grave returns');ax.set_xlabel('World X (metres)');ax.set_ylabel('World Z (metres)');ax.set_xlim(x0,x1);ax.set_ylim(z1,z0);fig.tight_layout();fig.savefig(OUT/'opening-survey.png',dpi=150);plt.close(fig)
print(json.dumps(report))
if failures:raise SystemExit(1)
