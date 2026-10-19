from pathlib import Path
import json,csv,math,hashlib
R=Path(__file__).parent;D=R/'data';G=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
places={p['id']:p for p in load('placements')};world=json.loads((G/'data/world8k/layout_v2_world.json').read_text(encoding='utf-8'))
hubblocks=[b for b in world['blocks'] if b.get('group')=='hub_town']
layouts=[
('SET01','Old Crown Ford','P01','surface',0,['Gathering green','Elda civic room','Dena Marrs road-side inn','Ketta and Orla workshops','Public kitchen','Nell family home','Keeper shelter','River store','Small home plots'],'Warm practical timber, patched stone and shared covered space. The town is not a restored human capital.'),
('SET02','Lantern Depot','R02','surface and lower halls',0,['Supply yard','Public waystation','Rescue dispatch shelter','Contract hearing corner','Lower-hall entrance','Worker bunkroom'],'Reuse the outpost relationship; public work and earlier private extraction history remain distinguishable.'),
('SET03','Confluence','R03','surface',0,['Adventurers Guild','Civic hall','Old Tobins inn','Public market','Iria material exchange','Rovan equipment shop','Nessa enhancement counter','Dara quartermaster','Bank and trade board','Public craft courtyard','Practice yard','Class trainer gallery','Communal kitchen','Arrival stable','Worker meeting room'],'Fifteen functions map onto the existing hub blockout as drawing-board candidates, with several staff sharing a larger hall.'),
('SET04','Stillwater visitor district','R04','new submerged interior below existing landing',-30,['Dry arrival lock','Pellow household table','Wet cargo gallery','Luma dry stores','Public service square','Ooli performance alcove','Water regulation gallery','Visitor refuge','Household streets'],'Retain the existing surface/stilt-town layer, add the planned underwater homeland below it; no fake current bathymetry claim.'),
('SET05','Elven first-city and root streets','R05','grounded old city and inhabited tree volumes',0,['Public approach','Old courtyard kitchen','Nimra service court','Public history gallery','Oren and Saelin witness hall','Restricted operations archive','Public lift terminal','Market and work alcoves','Caretaker refuge'],'Old stone predates roots. Later branch homes connect through supported public routes; final joins follow the finished tree mesh.'),
('SET06','Sentinel cradle service ring','R06','new authored cavern',-35,['Upper service threshold','Tilli isolated terminal','Public commission alcove','Repair history wall','Cradle overlook','Lower regulation ring','Lilt partnership space','Controlled deployment exit'],'Multi-level void-glass interior remains local to the lair; no external PC or app data access.'),
('SET07','East Range civic interior','R07','new mountain interior',-25,['Gate reception','Brannoch commitments hall','Mixed ancestral workshop','Public forge market','Engineering record room','Crew dispatch floor','Safe lower lift','Small refuge windows'],'The huge gate is an entrance, not a town hall reassigned into a wall. Civic interiors are newly authored behind it.'),
('SET08','Western hold and refuge','R08','surface terraces',0,['Hold reception','Vesk route board','Skarra public memorial','Gem and carving work','Household stores','Public rest court','Western expedition depot'],'The lower hold remains at its existing landmark. Snow/ice encounters use a proposed localized cold upland pocket, not an invented claim that the current lowland marker is a snowy peak.'),
('SET09','Fire-country hold','R09','tepui and ash-country approaches',0,['Hold courtyard','Gorrum command room','Mazka refuge office','Rusk signed reserve','Nara workshop','Household market','Public stable','Outer-route dispatch'],'Keep the moved northern tepui hold. The old northeastern location remains a seal-watch post, not a second capital.'),
('SET10','Asgard inhabited terraces','R10','existing cliff-capital relationship',0,['Arrival terrace','Public market','Hesta independent office','House council hearing hall','Custody inspection room','Elin equipment arcade','Vara flight court','Gardens and laundry walk','Ordinary household stairs'],'Use successive inhabited terraces and public access before ceremonial rooms. Beauty and accountable authority coexist.'),
('SET11','Joint work camp','P09','surface preparation camp',0,['Dispatch board','Arrivals clerk','Crew shelter','Shared kitchen','Medical rest space','Protected tool stores','Rehearsal lane','Carrier access control'],'Practical cooperation answers the old failed convoy; final carriers are isolated elsewhere, not beside ordinary water.')]
blocks=[]
for sid,name,anchor,layer,dy,roles,purpose in layouts:
 p=places[anchor]
 for j,role in enumerate(roles):
  source=None
  if sid=='SET03':
   b=hubblocks[j];x,y,z=b['pos'];source=dict(group='hub_town',index=j,original_size=b['size'],note='Existing placeholder point, not approval to keep its dimensions or claim the role is already built.')
  else:
   angle=2*math.pi*j/len(roles);radius=44 if sid not in ['SET07','SET08','SET10'] else 64
   x=p['x']+math.cos(angle)*radius;y=(p['y'] or 0)+dy;z=p['z']+math.sin(angle)*radius
  large=any(w in role.lower() for w in ['guild','hall','archive','courtyard','market','cradle','kitchen','court'])
  blocks.append(dict(id=f'{sid}_BLOCK{j+1:02}',settlement=sid,name=role,anchor=anchor,x=round(x,2),y=round(y,2),z=round(z,2),size_m=[28,12,24] if large else [12,7,10],layer=layer,source_placeholder=source,authority='Designer blockout candidate',clearance='Twelve-metre public circulation corridor; actual slope, water, source geometry and adjacency checked before placement.',interior='A public approach, the named useful work area, a visible return and two ordinary-life props tied to its people.',purpose=purpose))
save('settlement_blocks',blocks)
save('settlements',[dict(id=s,name=n,anchor=a,layer=l,vertical_offset=d,functions=roles,purpose=p) for s,n,a,l,d,roles,p in layouts])
manifest=load('map_source_manifest');manifest.append(dict(path=str(G/'data/world8k/layout_v2_world.json'),sha256=hashlib.sha256((G/'data/world8k/layout_v2_world.json').read_bytes()).hexdigest()));save('map_source_manifest',manifest)
text='# Settlement services and spatial blockouts\n\nEleven settlement/workplace plans assign useful spaces, public circulation and ordinary life. These are design blockouts, not live construction. Confluence reuses the actual fifteen hub placeholder points as its starting board. Other new spaces use explicit local arrangements around existing/proposed anchors and separate interior layers. Footprints are requirements to fit, not a claim that all present blocks already match them.\n\n'
for sid,name,anchor,layer,dy,roles,purpose in layouts:
 text+=f'## {name}\n\nAnchor {anchor}; {layer}. {purpose}\n\n'
 for role in roles:text+='- '+role+'.\n'
 text+='\n'
text+='## Spatial verification before construction\n\nA role assigned to a placeholder point does not make that placeholder a finished building. Check street/door clearance, collision height, slopes, water, skyline and adjacent structures. Expand or reposition only the proposed design footprint when needed; preserve approved capital/tree/island landmarks. A castle wall is not silently converted into a shop interior. New caves, submerged districts and canopy rooms require authored geometry and approvals. The protected city volume must include all inhabited interiors and public entries, not merely a ground circle. Player platforms remain permitted elsewhere on the World Tree.\n\nSource-derived block points and proposed footprints are in [settlement blocks](data/settlement_blocks.csv). These make the review concrete while leaving runtime fit and beauty to an explicit blockout/art check.\n'
(R/'28-Settlements-and-Service-Blockouts.md').write_text(text,encoding='utf-8')
print(f'{len(layouts)} settlement plans, {len(blocks)} role footprints')
