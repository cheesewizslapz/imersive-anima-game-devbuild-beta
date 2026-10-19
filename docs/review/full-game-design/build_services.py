from build_catalogs import ROOT,DATA,goods,item,recipe,items,recipes,skillids,save,table
import build_catalogs
build_catalogs.WRITE_ENABLED=True
import json

# This module extends, rather than edits, the prototype economy.
newitems=[]
for b in range(1,11):
    lv=(b-1)*10+1
    for name in ['Pick','Axe','Fishing Rod','Field Knife','Forage Shears','Survey Brush','Tending Gauge','Farming Trowel','Fire Kit','Cooking Kit','Lapidary Kit','Inscription Kit']:
        iid=f'TOOL_{b:02}_{name.upper().replace(" ","_")}'
        item(iid,f'{b:02} grade {name}','tool',1,50*b*b,'Crafting','Owned tool-belt implement; +2% action speed per band after first, within global cap.',material_band=b,stack=1,tradeable=True)
        recipe('REC_'+iid,iid,skillids['Crafting'],lv,'bench',{goods['Smithing',b]:1,goods['Woodcutting',b]:1},10)
    item(f'BOSS_COMPONENT_{b:02}',f'Band {b} Regional Working Component','upgrade component',1,100*b*b,'Any eligible local boss clear','One guaranteed choice-token exchange per clear; used by upgrades.',material_band=b,stack=999,tradeable=True)
    item(f'BOSS_TOKEN_{b:02}',f'Band {b} Working Claim','boss claim',1,0,'Any eligible local boss clear','Exchange for one same-band component at any public quartermaster.',material_band=b,stack=999,tradeable=False)
    item(f'TRINKET_{b:02}',f'{["Bankside","Reed","Quarry","Mist","Stillwater","Canopy","Vault","Ash","Cloud","Concord"][b-1]} Survey Keepsake','trinket',max(1,b*10),90*b*b,'Relic Recovery or local quartermaster','Gain a 3% maximum-health shield for three seconds after assisting an ally, once per thirty seconds; duplicate keepsakes do not stack.',material_band=b,stack=1,tradeable='until equipped')
    recipe(f'REC_TRINKET_{b:02}',f'TRINKET_{b:02}',skillids['Relic Recovery'],lv,'bench',{goods['Relic Recovery',b]:1,goods['Crafting',b]:1},12)

mounts=[('Hearthhorn','R01','ground',20,'Broad-footed grazer; sure-footed and calm around wagons.'),('Reedskimmer','R04','aquatic',20,'Amphibious long-bodied mount with a stable surface harness.'),('Canopy Hart','R05','ground',20,'Light forest mount with branch-clearing antler silhouette, not flight.'),('Basalt Ram','R07','ground',20,'Heavy climbing grazer bred around broad mountain trails.'),('Glasswing Courser','R08','ground',20,'Strong terrestrial mount whose short wing display assists balance only.'),('Ashstrider','R09','ground',20,'Heat-country runner with protected feet and a shaded saddle.'),('Cloudwing','R10','flying',65,'Large willing aerial mount; flight qualification quest, substantial payment and flight license required.')]
for i,(name,reg,kind,level,desc) in enumerate(mounts,1):
    item(f'MOUNT{i:02}',name,'mount',level,600000,'Faction Champion purchase',desc,material_band=None,stack=1,tradeable=False)
save('items',items);save('recipes',recipes)

stockgroups={
'field supplies':['meal','brew','tool','seed'],
'materials':['ore','metal','timber','herb','fuel','hide','rough gem','gem','assembly','conductor'],
'equipment':['armor','weapon','trinket'],
'enhancements':['enhancement'],
'quartermaster':['boss claim','upgrade component'],
'mounts':['mount']}
roster=[
('Sella Reed','R01','field supplies','Keeps a ledger of meals owed after the last flood.','Wants visitors to leave with enough food rather than an impressive receipt.'),
('Orla','R01','equipment','Uses repaired fittings to explain price and purpose.','Keeps Ketta\'s rival methods visible beside her own work.'),
('Deme Vale','R02','field supplies','A former wagon runner who marks safe water on every invoice.','Wants the reopened depot to become steady work rather than another heroic emergency.'),
('Ketta','R02','materials','Sells sound components with visible maker marks.','Refuses to call a flawed part a bargain.'),
('Iria Fen','R03','materials','Built a business matching surplus timber with workshops that could use it.','Checks provenance before buying salvage from occupied homes.'),
('Rovan Pike','R03','equipment','Retired from caravan guard work after a hand injury.','Lets new fighters test a loan weapon before choosing an expensive one.'),
('Nessa Coil','R03','enhancements','A gnome lapidary whose first successful cut still sits under the counter.','Explains slot effects without claiming every purchase is a necessity.'),
('Dara Bell','R03','quartermaster','Once counted a relief shipment twice and now asks for signed receipts.','Keeps token exchanges independent of political allegiance.'),
('Luma','R04','field supplies','Maintains separate wet and dry stores after a visitor ruined a whole spice chest.','Wants guests to enjoy a meal without being embarrassed about the air they need.'),
('Pira Deepwake','R04','materials','Knows which surface crates survive underwater storage.','Keeps regulation fittings available for ordinary households.'),
('Eren Moss','R05','materials','Works a managed grove where only marked timber and fallen growth are harvested.','Protects living civic branches while providing usable wood.'),
('Sava Leafline','R05','enhancements','An elven inscriber who signs both successful and failed field tests.','Won\'t sell a mark with a claim it cannot demonstrate.'),
('Miri Ashby','R06','field supplies','Runs a free-town cooperative unrelated to Corin\'s claimed authority.','Keeps worker prices public so no patron can buy silence.'),
('Bram Holl','R06','quartermaster','A repair descendant who inherited a crate of carefully labeled failures.','Sees safe limits as part of good engineering.'),
('Dessa Flint','R07','materials','Her family adapted small ancestral tools for later heavy work.','Keeps gnome credit on the workshop records.'),
('Torren Basalt','R07','equipment','Uses a worn sample coat to demonstrate coverage before ornament.','Wants visitors to understand why a joint matters.'),
('Ysel Glassmark','R08','enhancements','Carves small memorials between gemstone commissions.','Keeps family art separate from claims about divine blood.'),
('Venn Frostline','R08','field supplies','Stocked the western refuge through three closures.','Checks the return route before selling another expedition pack.'),
('Rusk','R09','quartermaster','Maintains duplicate store counts for Mazka\'s refuges.','Promises food in sacks rather than speeches.'),
('Nara Ashstep','R09','materials','A former warband smith who chose refuge work.','Wants her tools remembered for the roofs they hold.'),
('Elin Storn','R10','equipment','A distant house relative who built a shop instead of taking a retainer post.','Sells to inspected visitors without requiring a loyalty oath.'),
('Vara Cloudline','R10','mounts','A flight keeper who trains patience before speed.','Requires a safe landing demonstration without making a mount a compulsory story key.'),
('Toma Receipt','R11','quartermaster','A human clerk whose family kept one of Taren\'s unfulfilled petitions.','Closes dispatch records only when the crew is counted at arrival.'),
('Sael Rootwater','R11','field supplies','An elven field cook who learned ash-country diets from the residents.','Keeps the work camp fed without turning every meal into a ceremony.')]
npcs=json.loads((DATA/'npcs.json').read_text(encoding='utf-8'));dialogue=json.loads((DATA/'dialogue_lines.json').read_text(encoding='utf-8'));names={n['name']:n['id'] for n in npcs}
bands={'R01':[1,2],'R02':[2,3,4],'R03':[4,5],'R04':[5,6],'R05':[5,6],'R06':[6,7],'R07':[7],'R08':[7,8,9],'R09':[8,9,10],'R10':[8,9],'R11':[9,10]}
vendors=[];stock=[]
for i,(name,region,group,history,goal) in enumerate(roster,1):
    if name not in names:
        nid=f'NPC{100+i:03}';names[name]=nid
        people={'Nessa Coil':'Gnome','Luma':'Fish-folk','Pira Deepwake':'Fish-folk','Eren Moss':'Elf','Sava Leafline':'Elf','Dessa Flint':'Dwarf','Torren Basalt':'Dwarf','Ysel Glassmark':'Dragonite','Venn Frostline':'Dragonite','Nara Ashstep':'Orc','Elin Storn':'Asgardian','Vara Cloudline':'Asgardian','Sael Rootwater':'Elf'}.get(name,'Human')
        npcs.append(dict(id=nid,name=name,people=people,region=region,role=group+' merchant',goal=goal,history=history,relationships='Customers, neighboring work crews and local civic custodians',habit='Keeps an example of the work beside the price list.',authority='designer supporting character',postwar_state='Keeps the shop and acknowledges the region\'s actual completed work.'))
        greetings={'Sella Reed':'Eat first if you need to. I keep a second column for that.','Deme Vale':'Safe water is marked on the back. It is worth more than the packaging.','Iria Fen':'Tell me which home it came from before you tell me what it is worth.','Rovan Pike':'Try the balance on the practice target. An expensive mistake is still a mistake.','Nessa Coil':'That first cut is mine. The ones for sale are considerably better.','Dara Bell':'One claim, one component, one receipt. I like a count that agrees with itself.','Luma':'Wet gifts on the left. Dry gifts on the right. We learned that arrangement the costly way.','Pira Deepwake':'The crate matters almost as much as what you put in it down here.','Eren Moss':'Marked timber and fallen growth. Leave the branches holding up a home.','Sava Leafline':'Ask me what the mark does. Then ask me what it cannot do.','Miri Ashby':'Our prices are public. Our gratitude is not for sale.','Bram Holl':'A failed test with a careful label can save the next crew.','Dessa Flint':'Small hands made that first fitting. We kept their names on it.','Torren Basalt':'Lift the sample. Feel the joint. You may admire the ornament afterward.','Ysel Glassmark':'Some work is for wearing. Some is for remembering. I ask before I begin.','Venn Frostline':'Which way are you coming back? That decides what goes in the pack.','Nara Ashstep':'This hammer used to follow a warband. I prefer the sound of roofs being finished.','Elin Storn':'The price is the price. You need not tell me which house you favor.','Vara Cloudline':'Speed is the easy lesson. Show me a landing you can walk away from.','Toma Receipt':'I have the departure list. I am waiting for the arrival list.','Sael Rootwater':'Tell me what your crew eats at home. We can start there.'}
        dialogue.extend([dict(id=f'{nid}_greeting',speaker=nid,state='first_meeting',line=greetings[name],interruptible=True,repeat_after_seconds=300,priority='service'),dict(id=f'{nid}_trade',speaker=nid,state='shop_open',line='The price is marked. You can inspect the work before you decide.',interruptible=True,repeat_after_seconds=300,priority='service')])
    vid=f'VENDOR{i:02}';nid=names[name]
    vendors.append(dict(id=vid,name=name,actor=nid,region=region,stock_group=group,bands=bands[region],restock='Ordinary stock is unlimited at catalog price; no scarcity gate on required work.',rare_stock='No timed rare-power rotation; earned faction appearances and mounts use fixed catalogs.',buy_rate=0.25,sell_rate=1.0,buyback_slots=10,buyback_minutes=60,access='Public service; reputation changes discount, not essential access.'))
    for it in items:
        eligible=it['category'] in stockgroups[group] and it['category']!='boss claim' and (it.get('material_band') in bands[region] or it['category']=='mount' and mounts[int(it['id'][-2:])-1][1]==region)
        if eligible:
            stock.append(dict(id=vid+'_'+it['id'],vendor=vid,item=it['id'],price_copper=0 if group=='quartermaster' else it['value_copper'],stock='claim exchange' if group=='quartermaster' else 'unlimited common/catalog',required_item=f'BOSS_TOKEN_{it["material_band"]:02}' if group=='quartermaster' else None,required_count=1 if group=='quartermaster' else 0,requirement='matching riding license and Champion faction rank' if it['category']=='mount' else 'equip/skill requirements apply to use, not purchase'))

trainers=[
('Hale Bracer','Warrior','Taught caravan guards to hold a retreat rather than chase a boast.'),
('Suri Vale','Ninja','Former courier whose careful preparations matter more than her dramatic reputation.'),
('Evin Fold','Anima Weaver','A field shaper who keeps failed circuit samples to teach bounded power.'),
('Rella Thorn','Ranger','Knows local animal ranges and refuses hunts that put another settlement at risk.'),
('Tess Ward','Warden','Learned protection while managing a public shelter, not from a divine mandate.'),
('Amel Root','Wildcaller','Works with changed ecosystems without offering impossible cures.'),
('Pellit Brass','Artificer','A gnome device builder who judges success by a safe crew coming home.')]
for i,(name,cl,history) in enumerate(trainers,1):
    nid=f'NPC{150+i:03}';names[name]=nid
    npcs.append(dict(id=nid,name=name,people=['Human','Human','Asgardian','Elf','Human','Elf','Gnome'][i-1],region='R03',role=cl+' specialist trainer',goal='Teach a usable fighting style and explain the paid switch without hiding its consequences.',history=history,relationships='Public practice yard colleagues; accepts every playable people.',habit='Demonstrates the recovery after a technique, not only its impact.',authority='designer supporting character',postwar_state='Keeps the practice yard open to ordinary adventurers.'))
    dialogue.extend([dict(id=f'{nid}_preview',speaker=nid,state='class_switch_preview',line=f'You keep your level. Your old class techniques stop here, every tree point returns, and the {cl} tree becomes yours. Look at the fee before we begin.',interruptible=False,repeat_after_seconds=0,priority='service'),dict(id=f'{nid}_practice',speaker=nid,state='practice',line=history+' Try it on the target, then we can talk about what felt wrong.',interruptible=True,repeat_after_seconds=300,priority='service')])
save('npcs',npcs);save('dialogue_lines',dialogue);save('vendors',vendors);save('vendor_stock',stock)
save('class_trainers',[dict(id=f'TRAINER{i:02}',actor=names[name],class_name=cl,location='R03',fee_gold='20 + 2 * overall level',retains_level=True,refund='all points',loan_weapon=True) for i,(name,cl,h) in enumerate(trainers,1)])
save('mounts',[dict(id=f'MOUNT{i:02}',name=n,region=r,type=t,license_level=l,description=d,price_gold=60,account_collection=True,combat=False) for i,(n,r,t,l,d) in enumerate(mounts,1)])
factions=[];reward=[]
for i,(name,reg) in enumerate([('Free Town Assembly','R01'),('Stillwater Stewardship','R04'),('Rootkeepers','R05'),('East Range Compact','R07'),('Western Watch','R08'),('Ash Refuge Concord','R09'),('Asgard Custodians','R10')],1):
    fid=f'FAC{i:02}';factions.append(dict(id=fid,name=name,region=reg,rank_thresholds={'Initiate':0,'Sworn':1000,'Enforcer':3000,'Champion':7000,'Exalted':12000},main_gate=False))
    for rank,benefit,cost in [('Initiate','Public work, services and representative tabard',0),('Sworn','Regional appearance and decorative recipe set',20),('Enforcer','C gear catalog and a nonessential service entrance',0),('Champion',f'MOUNT{i:02} plus regional home ornament catalog',60),('Exalted','Title and landmark ornament recipe',0)]:
        reward.append(dict(id=f'{fid}_{rank}',faction=fid,rank=rank,reward=benefit,price_gold=cost,gear_power='Comparable to other content at the equip level; no essential exclusive combat power.'))
save('factions',factions);save('faction_rewards',reward)
(ROOT/'14-Vendors-Factions-and-Services.md').write_text('# Vendors factions and services\n\nTwenty-four vendor services have explicit actors, regions, material bands and inventories. Ordinary goods are available without timed stock pressure. A common-material merchant is not a magical source of every rare boss item. Boss claims exchange at quartermasters; they are not sold for gold. The roster includes traveling or temporary work-site service appearances for existing people, not multiple clones.\n\n'+table(['Vendor','Region','Service','Reason to visit'],[(n,r,g,goal) for n,r,g,h,goal in roster])+'\n\n[Full stock and prices](data/vendor_stock.csv), [vendor behavior](data/vendors.csv), [class specialists](data/class_trainers.csv), [factions](data/factions.csv), [rank purchases](data/faction_rewards.csv) and [mount catalog](data/mounts.csv).\n\nPublic general-skill instruction is provided through the relevant station and its local custodian; no additional paid trainer gate exists for each of the seventeen skills. A recipe unlock explains its use directly. Basic tools are free as a first roll and have owned upgrade variants.\n\nA vendor refuses a quest object and explains its intended recipient. If inventory is full, selling remains available and a purchase can be directed to the pending tray with explicit notice. Disconnecting during confirmation either commits the complete transaction once or leaves both inventories unchanged. Regional shops acknowledge repaired routes with stable new common supplies; they do not claim a unique dead boss has returned.\n',encoding='utf-8')
print(f'{len(items)} items; {len(recipes)} recipes; {len(npcs)} actors; {len(vendors)} services; {len(stock)} stock rows')
