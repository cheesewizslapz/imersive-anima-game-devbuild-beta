from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
items=load('items');recipes=load('recipes');stock=load('vendor_stock');vendors=load('vendors')
styles=['Bankside','Reed','Ironbark','Mist','Stillwater','Canopy','Vault','Ash','Cloud','Concord']
new=[]
for b in range(1,11):
 lv=(b-1)*10+1
 for form,category,value,source,use in [('Fiber','fiber',6*b*b,'Foraging stem harvest','Spin and weave into cloth; not a new skill tile.'),('Cloth','cloth',24*b*b,'Crafting textile category','Armor lining, garments, furniture and shelter cloth.'),('Leather','leather',20*b*b,'Crafting leatherwork category','Flexible armor, straps and furniture.'),('Elemental Arrow Bundle','special ammunition',30*b*b,'Crafting','Twenty shots convert 10% direct damage to the selected listed element; no damage multiplier and no stacking with another conversion.')]:
  iid=f'MAT_{b:02}_{form.upper().replace(" ","_")}'
  row=dict(id=iid,name=styles[b-1]+' '+form,category=category,equip_level=1,value_copper=value,source=source,use=use,material_band=b,stack=999 if category!='special ammunition' else 99,tradeable=True)
  if category=='special ammunition':row['effect']=dict(charges=20,conversion_percent=10,element_choice=['Tide','Cinder','Root','Storm'],extra_damage_multiplier=1.0,stacks_with_other_conversion=False)
  new.append(row)
 recipes.append(dict(id=f'REC_CLOTH_{b:02}',output=f'MAT_{b:02}_CLOTH',count=1,skill='SK05',skill_level=lv,station='bench',inputs={f'MAT_{b:02}_FIBER':3,f'M_FIREMAKING_{b:02}':1},seconds=10,xp=round(12+3*lv),failure_chance=0))
 recipes.append(dict(id=f'REC_LEATHER_{b:02}',output=f'MAT_{b:02}_LEATHER',count=2,skill='SK05',skill_level=lv,station='bench',inputs={f'M_HUNTING_{b:02}':3,f'M_FORAGING_{b:02}':1},seconds=10,xp=round(12+3*lv),failure_chance=0))
 recipes.append(dict(id=f'REC_AMMO_{b:02}',output=f'MAT_{b:02}_ELEMENTAL_ARROW_BUNDLE',count=1,skill='SK05',skill_level=lv,station='bench',inputs={f'M_CRAFTING_{b:02}':1,f'M_RUNECRAFT_{b:02}':1},seconds=8,xp=round(12+3*lv),failure_chance=0))
for rec in recipes:
 out=rec['output']
 if out.startswith('EQ_') and any(out.endswith('_'+x) for x in ['COAT','GLOVES','LEGGUARDS','MANTLE']):
  b=int(out.split('_')[1]);rec['inputs']={f'MAT_{b:02}_CLOTH':2,f'MAT_{b:02}_LEATHER':1,f'M_SMITHING_{b:02}':1}
 elif out.startswith('EQ_') and out.endswith('_BOOTS'):
  b=int(out.split('_')[1]);rec['inputs']={f'MAT_{b:02}_LEATHER':2,f'MAT_{b:02}_CLOTH':1,f'M_SMITHING_{b:02}':1}
 elif out.startswith('EQ_') and any(out.endswith('_'+x) for x in ['BOW','CROSSBOW','SHIELD']):
  b=int(out.split('_')[1]);rec['inputs']={f'M_WOODCUTTING_{b:02}':3,f'M_SMITHING_{b:02}':1,f'MAT_{b:02}_LEATHER':1}
 if rec['id']=='REC_METAL_02':rec['inputs']['M_MINING_01']=2
 if rec['id'] in ['REC_METAL_04','REC_METAL_06']:rec['inputs']['M_SMITHING_03']=1
 if rec['id'] in ['REC_FUEL_09','REC_FUEL_10']:
  b=int(rec['id'][-2:]);rec['inputs'][f'M_RUNECRAFT_{b:02}']=1
items+=new
weapons={'LONGSWORD':['Warrior','Ninja','Warden'],'GREATBLADE':['Warrior'],'TWIN_BLADES':['Ninja'],'GLAIVE':['Warrior','Ninja'],'BOW':['Ranger'],'CROSSBOW':['Ranger','Artificer'],'CHANNEL_STAFF':['Anima Weaver','Wildcaller'],'CHANNEL_FOCUS':['Anima Weaver'],'WARHAMMER':['Warrior','Warden'],'SHIELD':['Warrior','Warden'],'LIVING_FOCUS':['Wildcaller'],'DEVICE_BRACER':['Artificer']}
handling={'LONGSWORD':[1,1,1],'GREATBLADE':[2,1.35,1.25],'TWIN_BLADES':[2,1,0.9],'GLAIVE':[2,1.2,1.15],'BOW':[2,1.1,1],'CROSSBOW':[2,1.2,1.1],'CHANNEL_STAFF':[2,1.15,1],'CHANNEL_FOCUS':[1,1,1],'WARHAMMER':[1,1.1,1.1],'SHIELD':[1,0.4,1],'LIVING_FOCUS':[2,1.15,1],'DEVICE_BRACER':[1,1,1]}
save('weapon_profiles',[dict(id='FORM_'+form,name=form.replace('_',' ').title(),classes=weapons[form],hands=h[0],power_multiplier=h[1],basic_recovery_multiplier=h[2],offhand_power_fraction=0.15,range_m=3.5 if form=='GLAIVE' else 22 if form in ['BOW','CROSSBOW','CHANNEL_STAFF','CHANNEL_FOCUS','LIVING_FOCUS','DEVICE_BRACER'] else 3) for form,h in handling.items()])
for it in items:
 if it['category']=='weapon':
  form=it['id'].split('_',2)[-1] if it['id'].startswith('EQ_') else it['id'].removeprefix('SENTINEL_')
  it['allowed_classes']=weapons[form]
  it['weapon_profile']='FORM_'+form
  it['base_power']=round(it['base_power']*handling[form][1])
  if form=='SHIELD':it['armor']=10*it['material_band'];it['ordinary_guard_reduction_percent']=35
 elif it['category'] in ['armor','trinket','tool','enhancement']:it['allowed_classes']=['all']
 if it['category'] in ['weapon','armor']:it['affix_customization']='Choose eligible affixes freely within this rarity budget; no duplicate stat, no destructive reroll. Crafted outputs preview the choice; dropped defaults may be reselected from inventory.'
for v in vendors:
 if v['stock_group']=='materials':
  for it in new:
   if it['material_band'] in v['bands'] and it['category'] in ['fiber','cloth','leather']:
    stock.append(dict(id=v['id']+'_'+it['id'],vendor=v['id'],item=it['id'],price_copper=it['value_copper'],stock='unlimited common/catalog',required_item=None,required_count=0,requirement='Crafting skill for self-production; use is not class restricted.'))
mother=[i for i in items if i['id'].startswith('SENTINEL_')]
vendors.append(dict(id='VENDOR25',name='Mother network service',actor='NPC019',region='R06',stock_group='Sentinel patterns and commissions',bands=[7],restock='Earned permanent pattern catalog, not rotating rare power.',rare_stock='No random store rotation.',buy_rate=0.25,sell_rate=1.0,buyback_slots=10,buyback_minutes=60,access='Bounded network service complete; not necessarily full battle-body deployment.'))
for it in mother:stock.append(dict(id='VENDOR25_'+it['id'],vendor='VENDOR25',item=it['id'],price_copper=200000,stock='Earned commission',required_item=None,required_count=0,requirement='Network service after MQ12; pays supplied specialist materials/work, no repair bill.'))
# Resolve a source terminology collision: civic evidence remains protected;
# commodity salvage uses a facsimile rather than selling the unique archive seal.
for it in items:
 if it['id']=='M_RELIC_RECOVERY_10':it['name']='Concord Seal Facsimile';it['use']='Authorized restored replica used for display or fitting comparison; not an original quest record.'
save('items',items);save('recipes',recipes);save('vendors',vendors);save('vendor_stock',stock)
companions=load('companions')
numbers={'COMP01':dict(pack_stacks=5,collection_speed_fraction=0.6),'COMP02':dict(pack_stacks=3,collection_speed_fraction=0.6,visible_range_m=20),'COMP03':dict(heal_percent_owner_max_health=6,cooldown_seconds=20),'COMP04':dict(single_hit_reduction_percent=15,cooldown_seconds=20),'COMP05':dict(attack_coefficient_owner_rating=0.35,cooldown_seconds=20),'COMP06':dict(basic_coefficient=0.25,basic_recovery_seconds=2.5,interrupt_recovery_seconds=30),'COMP07':dict(shield_percent_owner_max_health=6,cooldown_seconds=20,basic_coefficient=0.25),'COMP08':dict(heal_percent_owner_max_health=8,duration_seconds=6,cooldown_seconds=25),'COMP09':dict(selected_heal_or_shield_percent=6,cooldown_seconds=20,scout_damage=0)}
for c in companions:c['numbers']=numbers[c['id']];c['health_fraction_owner']=0.65;c['armor_fraction_owner']=0.75
save('companions',companions)
# Reconcile per-level recipe lists after adding textile and ammunition work.
unlocks=load('skill_unlocks');by={}
for rec in recipes:by.setdefault((rec['skill'],rec['skill_level']),[]).append(rec['id'])
for u in unlocks:
 u['recipe_ids']=by.get((u['skill'],u['level']),[])
 u['unlock']=u['unlock'].split(' Recipes:')[0]
 if u['recipe_ids']:u['unlock']+=' Recipes: '+', '.join(u['recipe_ids'])+'.'
save('skill_unlocks',unlocks)
(R/'22-Material-Uses-and-Service-Economy.md').write_text('# Material uses and service economy\n\nThe base catalog now includes fiber, cloth, leather and optional elemental ammunition rather than pretending every garment is a metal-and-wood recipe. Foraging yields one same-band fiber from mature stem patches in addition to its herb output. Crafting textile and leatherwork remain recipe categories within Crafting, not extra skill tiles.\n\nA coat, gloves, legguards or mantle uses two cloth, one prepared leather and one metal. Boots use two leather, one cloth and one metal. Bows, crossbows and shields use three timber, one metal and one leather. Other weapon frames use their catalog components. Appearance can show cloth, plated or mixed construction while preserving the selected numerical item profile.\n\nBronze work additionally needs earlier copper. Tempered iron and quartzsteel retain one ironwork input. Advanced stored-heat fuel uses a prepared runic material as well as timber, connecting controlled Anima to kiln work. Earlier materials retain useful purposes without making every advanced recipe demand a trip to every region. Player trade, public merchants and commissions provide alternatives.\n\nAn elemental arrow bundle uses a Crafting assembly and a prepared rune material, yields twenty optional shots and converts ten percent of direct damage to a selected listed element. It adds no second damage multiplier and cannot stack with another conversion. The basic shot remains available without paid ammunition.\n\nMother\'s catalog provides eighteen earned Sentinel-pattern equipment forms. Their public commission costs twenty gold; self-crafting uses the listed components and skill. The pattern requires network service, not full battle deployment or killing a Little Sentinel. A limited communication terminal can handle the order while Mother\'s body remains unsafe. Component claims are exchanged, never sold as free stock.\n\nThe Concord Seal Facsimile is ordinary authorized salvage work. Unique civic records remain protected quest objects with provenance; the commodity name is not permission to sell original archives.\n',encoding='utf-8')
print(f'{len(items)} items; {len(recipes)} recipes; {len(vendors)} vendor services; {len(stock)} stock records')
