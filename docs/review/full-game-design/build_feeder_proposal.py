from pathlib import Path
import json,csv,math,hashlib
R=Path(__file__).parent;D=R/'data';G=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3');P=Path('C:/LocalStudio/Assets/original/props/world_tree_v4/pass22')
plan=json.loads((G/'assets/world_tree_v4/island_layout_plan.json').read_text(encoding='utf-8'));roots=json.loads((P/'aerial_root_repairs.json').read_text(encoding='utf-8'));yaw=math.radians(plan['tree']['yaw_degrees'])
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in r.items()} for r in rows)
def world(v):
 bx,by,bz=v
 return [plan['tree']['x']+math.cos(yaw)*bx-math.sin(yaw)*by,bz+322.72,plan['tree']['z']-math.sin(yaw)*bx-math.cos(yaw)*by]
feeders=[]
for k,(rootindex,islandid,name) in enumerate([(21,'ISLAND_06','Northern canopy feed'),(9,'ISLAND_09','Central canopy feed'),(20,'ISLAND_29','Southern canopy feed')],1):
 start=world(roots[rootindex]['top']);i=next(i for i in plan['islands'] if i['id']==islandid);end=[i['x'],i['y']+20,i['z']]
 dx=end[0]-start[0];dz=end[2]-start[2];length=max(1,math.hypot(dx,dz));px=-dz/length;pz=dx/length
 points=[]
 for n in range(25):
  t=n/24;bend=140*math.sin(2*math.pi*t)*math.sin(math.pi*t)
  points.append([round(start[0]+dx*t+px*bend,2),round(start[1]+(end[1]-start[1])*t-100*math.sin(math.pi*t),2),round(start[2]+dz*t+pz*bend,2)])
 feeders.append(dict(id=f'FEED{k:02}',name=name,source_pass=22,source_anchor_index=rootindex,source_anchor_blender=roots[rootindex]['top'],source_anchor_godot=[round(v,2) for v in start],island=islandid,termination_design_godot=end,points_godot=points,root_radius_m=[6,3],ordinary_and_anima=True,visual='Irregular braided living roots with surface-hugging branching veins, forks, moss and attached growth; never a straight neon cable.',function='Carries existing Anima and real water/sap from the tree into the installed island network.',status='New designer route proposal. Not present in installed geometry, not a verified branch join or collision path.',inspection='Confirm source attachment on the actual pass22 mesh and island surface termination; reroute only the proposed curve if needed, never move installed islands.'))
save('proposed_tree_feeders',feeders)
save('feeder_source_manifest',[dict(path=str(p),sha256=hashlib.sha256(p.read_bytes()).hexdigest()) for p in [P/'aerial_root_repairs.json',P/'build_tree_v4.py']])
text='''# Tree island circulation and proposed feeders

The map builder confirmed that pass22 is installed and waiting for Tyler's next instruction. The installed island plan has thirty island-to-island edges and no exported tree-feed edge. Absence of that geometry does not cancel the accepted lore that World Tree growth and veins feed the island network. It also does not establish an invisible substitute mechanism. The current package therefore separates the installed state from a new visible feeder proposal.

## Existing source and coordinates

The proposed attachment candidates come from actual pass22 aerial-root repair tops. They are not invented points labeled as existing branches. The conversion uses the inverse of `world_to_blender` in the pass22 generator: world X/Z use the recorded tree translation and yaw, while Blender Z converts through the generator's explicit 322.72 export datum. That datum is not confused with the recorded ground-level tree centre at Y293.24. These are source-derived candidates; a top point still requires visual inspection before a new root can be grafted there.

## Proposed physical connection

Three curved, forked, ordinary-and-Anima root feeders reach existing ISLAND_06, ISLAND_09 and ISLAND_29. They supply redundancy into the already connected thirty-edge island graph. The sidecar data contains twenty-five sampled Godot XYZ points per proposed route, with a broad organic bend and gravity sag. None is a straight cable, none modifies an island XYZ and none is copied into the installed plan.

Use a six-to-three-metre taper as a blockout starting point, then break uniformity with smaller branches, moss, rooted plants and vein subdivision. The join must appear grown from actual tissue and wrap the receiving surface. The data's destination is an approach above the cluster centre, not a claim that a surface vertex exists there. The artist finds the real contact while preserving the approved rock arrangement. Feeder roots may support inspected optional climbing or maintenance pockets, but public sky transit still supplies every island and no essential quest requires an unverified vine walk.

## Why the islands float

New baseline lore completion: Anima-rich mineral structures acquire a stable buoyant relationship to the world's field. The island's mineral lattice holds that changed condition; the living network regulates and replenishes it. A single cut vine does not instantly drop an entire player settlement or undo a permanent geological change. Loss of regulated flow can still create pressure, leaks and ecological danger. Any major island movement would be an authored future event, not an ordinary griefing tool or routine decay mechanic.

The tree moves existing water through its living circulation, while rainfall and condensation replenish local pools. The feeders carry water/sap and Anima to island holding beds; measured falls deliver mixed water and Anima to their actual receivers below. This is transport and circulation, not creation of unlimited matter or a new walk-through dimensional gateway. The visual game does not claim to simulate the planet's entire hydrology particle by particle. Local service questions use measured pressure, safe bypasses and observable receiving conditions.

## Implementation gate

This is a design proposal for Tyler's review. The current builder has finished only the authorized refinement and is waiting. Do not append these curves to the live project or start city work because this file exists. After approval, inspect the three source joins, fit receiving contacts, check silhouette/collision, survey pressure/receiver paths and update the installed plan through the controlled map workflow. If a join fails, change the proposed growth curve, not the approved island positions.

Data: [proposed feeder paths](data/proposed_tree_feeders.csv), [source hashes](data/feeder_source_manifest.csv). The installed thirty links and fifteen receivers remain in their separate preserved catalogs.
'''
(R/'27-Tree-Island-Circulation-and-Feeder-Proposal.md').write_text(text,encoding='utf-8')
print('Three source-derived feeder proposals; no installed geometry changed')
