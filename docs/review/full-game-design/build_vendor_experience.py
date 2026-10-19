from pathlib import Path
import json,csv
R=Path(__file__).parent;D=R/'data'
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 keys=list(dict.fromkeys(k for r in rows for k in r))
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  w=csv.DictWriter(f,fieldnames=keys);w.writeheader();w.writerows({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict)) else v for k,v in r.items()} for r in rows)
vendors=load('vendors');stock=load('vendor_stock');npcs={n['id']:n for n in load('npcs')};items={i['id']:i for i in load('items')}
cards=[]
for v in vendors:
 n=npcs[v['actor']];goods=[s for s in stock if s['vendor']==v['id']]
 v['buyback_persistence']='Ten most recent sales, exactly sixty real minutes from each sale, surviving logout and reconnect; exact sold instance and exact proceeds.'
 v['quest_stock_rule']='Common supplies are individual permanent catalogs, not one shared last unit. Required story supplies never wait for player market stock.'
 cards.append(dict(id='SHOP_'+v['id'],vendor=v['id'],actor=v['actor'],purpose=n['goal'],display='Show item, unit and total price, owned amount, use requirement and comparison before confirmation. Quantity starts at one.',example_item=goods[0]['item'] if goods else None,stock_rows=len(goods),greeting=n['goal'],ordinary_life=n['habit'],after_route_repair='Recognize the completed local route work once, then show dependable ordinary supplies; no daily power rotation.',service_access='Night service bell or authorized clerk handles sales while the named person rests; no duplicate character at another simultaneous stall.',unavailable='Show the exact missing rank, license, quest or item requirement; do not hide the catalog or charge currency.'))
save('vendors',vendors);save('shop_experiences',cards)
rules=[
('BUY','Purchase','Reserve currency and destination, validate the current quote and requirement, then commit one transfer under an idempotency key. A stale quote opens a new preview rather than silently charging more.'),
('SELL','Sale','Sell only the selected quantity. Favorite/equipped/custom items require explicit confirmation; protected quest objects are refused. Bound personal gear may be sold if its catalog permits but never becomes public stock.'),
('BUYBACK','Buyback','Restore the exact sold instance for exactly the amount paid to the player, preserving tier, rarity, affixes, fusion provenance and attachments. Buying it back does not apply a new reputation discount. Never duplicate appearance grants.'),
('FULL','Full inventory','Keep selling available. Before a purchase, show destination slots or the protected pending tray. A pending purchase cannot be equipped or transferred twice.'),
('EXCHANGE','Earned exchange','Boss claims are spent only for their declared same-band component; neither claims nor a free claim-generating recipe is sold. Main-story equipment power does not rely on a rare drop.'),
('CUSTOM','Customization','Gems, runes and decorations remain freely swappable and reusable from the equipment view. A merchant is an optional acquisition source, never a required paid swapping service.'),
('MARKET','Player market','Twenty active sell listings or funded buy orders combined per character. Seventy-two-hour duration, free creation/cancellation, three-percent successful-sale fee paid by seller. Show per-unit and full-stack totals. Expired items/escrow return to collection without loss.'),
('MATCH','Order matching','For fungible commodities choose the best price then earliest timestamp. Never fill above a buyer limit or below a seller limit. Return unused escrow immediately. Customized equipment is a specific instance listing, never silently substituted by a similar rarity.'),
('TRADE','Direct trade','Both sides preview final exact items and amounts; either change invalidates both confirmations. No fee. Never transfer a protected identity or original evidence object.'),
('DISCONNECT','Interrupted transaction','A confirmed idempotent operation commits once or not at all. Reconnect reads its receipt; it never reruns the payment as a new purchase.'),
('FRACTION','Price rounding','Round the buyer total upward to whole copper after discount. Round ordinary vendor proceeds downward. Successful market fee is floor(total copper times 0.03), minimum zero. Never use floating-point currency in implementation.'),
('DEMAND','Economy boundary','Permanent NPC catalogs are an authored service abstraction. The future autonomous NPC simulation must not remove dependable story supplies; physical inventory simulation is not claimed implemented here.')]
save('commerce_rules',[dict(id='COMMERCE_'+i,name=n,rule=r) for i,n,r in rules])
sources=[dict(id='VENDOR_RESEARCH01',title='Blizzard Shadowlands 9.2.7 update notes',url='https://worldofwarcraft.blizzard.com/en-us/news/23833174',date='2022-08-16',evidence='Historical official example of pooling commodity listings while separating equipment.',application='Use fungible commodity offers and exact customized equipment instances; one accessible market network in this design, not a claim to copy all current WoW rules.'),dict(id='VENDOR_RESEARCH02',title='Blizzard Auction House Companion developer explanation',url='https://worldofwarcraft.blizzard.com/en-us/news/23837376',date='2022-08-16',evidence='Historical developer account of query abuse, performance pressure and phased service rollout.',application='Paginated server searches, rate limits, receipts and narrow validated transactions. Does not imply the old Companion app is current or that Anima needs a companion commerce app.')]
save('commerce_research',sources)
doc='''# Shops, trading and the player experience

These rules complete the vendor gap as a designer proposal. A shop is a recognizable working place with a person, useful stock and a reason to return. It does not replace finding materials, earning a rare boss reward or developing a profession. Existing gameplay locks still govern: no repair bills, freely interchangeable reusable additions, all content soloable, all general skills open and no mandatory faction allegiance.

## A first visit

Sella greets you at the field-supply counter rather than beginning a tutorial speech. The shop shows useful food, starter implements and basic supplies beside your own count. Clicking an item previews its purpose, any use level, quantity and full price. A second action confirms. You can compare Rovan's weapon with the equipped frame while seeing its tier and rarity separately. A red requirement explains exactly what is missing; it never lets you pay for an unusable license by accident.

Nalo's stable provides the ordinary level-twenty ground-mount route. Faction counters provide the seven optional cultural mounts. Mother's earned commissions are network services, not bills to repair combat damage. Local first-family supply counters mean a level-seventy character can begin an unused skill without traveling home simply to buy a basic implement. Higher local grades, rare finds and visual traditions still give travel purpose.

## Stock, people and time

Common stock is permanent and individually accessible; another player's bulk purchase cannot empty a needed shop. Earned catalogs clearly show the work/rank that opens them. There is no random timed rotation of rare combat power. Faction discounts apply only where that faction operates; public essentials do not require membership. Bartle's optional traveling appearances follow the Ford, depot and Confluence route as available road access develops. His next stop appears in the journal; permanent counters carry essential equivalents. His presence adds conversation and local goods rather than an appointment a player can miss forever.

The named merchant can eat, sleep and talk with others. A service bell or authorized clerk handles a late purchase; the same person is not cloned across stalls. Nearby ordinary chatter pauses during important quest speech. A completed repair changes a small display or supply arrangement and prompts one acknowledgment, rather than making every greeting a recap of the player saving the world.

## Selling and undoing a mistake

Only the selected quantity sells. Favorite, equipped and customized equipment receives an explicit preview. Original civic records, quest evidence, a companion's identity and protected keepsakes are refused with a useful explanation. The ten most recent sold instances remain buyable for sixty real minutes after each sale, including through logout. Buyback charges exactly the proceeds originally received and restores the same instance, attachments and provenance. It never applies a second discount. This precise rule replaces the earlier ambiguous logout/one-hour wording.

Common vendor sale price is the catalog value; ordinary vendor purchase proceeds are one quarter. A faction discount can reach eight percent. Processing may earn a profit because it takes real work and skill; that is legitimate craft income, distinct from buying and instantly reselling an unchanged item for more. Crop income includes its actual growth time and care. No repair sink is introduced to correct inflation. Test income against travel, homes, class changes and optional collections, then tune those numbers from actual play.

## Trading with players

The market uses twenty combined active listings/orders per character, seventy-two-hour offers, free cancellation and a three-percent fee only on completed sales. Direct two-person trade remains free. Every screen shows unit and whole-order prices; a last observed price is labeled historical, never a guaranteed buyer. Commodities match best price then time. Custom equipment is sold as its exact displayed instance, including provenance and its attached additions. Claims and protected story evidence cannot be listed. A full inventory sends a confirmed delivery to the protected collection tray. No item or currency is lost because a listing expires or the server disconnects.

Friends, small guilds and solo players use the same services. Guild permissions govern shared stores; buying a guild item never silently permits withdrawing everything. Public story supplies and ordinary self-earned materials remain alternatives to an empty player market. Account ownership is explicit and does not create copies of a character's inventory.

## Research and adaptation

Blizzard's historical 9.2.7 notes distinguish pooled commodity listings from specific equipment markets. That supports separating fungible material orders from exact customized instances here; our market network and fee are new Anima design choices. [Official update notes](https://worldofwarcraft.blizzard.com/en-us/news/23833174).

Blizzard's 2022 developer explanation also describes query abuse and server pressure around an earlier remote market. Our application is paginated searches, bounded requests and validated receipts, with no promise of a separate shopping app. This is a historical engineering lesson, not a statement that those old app features remain available today. [Official developer explanation](https://worldofwarcraft.blizzard.com/en-us/news/23837376).

## Review data

The [shop cards](data/shop_experiences.csv) bind each counter to an actual actor, motive and stock. [Commerce rules](data/commerce_rules.csv) specify failure, currency and ownership behavior. Prices and quantities are in the [full stock catalog](data/vendor_stock.csv). None of this has been economy-playtested or implemented.
'''
(R/'29-Shops-and-Player-Trade.md').write_text(doc,encoding='utf-8')
p=R/'13-Remaining-Systems-and-Content-Rules.md';s=p.read_text(encoding='utf-8');s=s.replace('until logout or one hour, whichever is later','for sixty real minutes after each sale, persisting through logout');p.write_text(s,encoding='utf-8')
p=R/'14-Vendors-Factions-and-Services.md';s=p.read_text(encoding='utf-8');s=s.replace('Twenty-four vendor services','Thirty-three vendor services');s+='\n\n## Added services and storefront experience\n\nThe basic stable, Mother network commissions and seven faction counters complete this roster. The full current thirty-three-counter list, including all eight mounts, is authoritative in the linked data. See [shops and player trade](29-Shops-and-Player-Trade.md) for visits, restocking, buyback, orders and interrupted transactions.\n\n| Counter | Actor | Region | Stock records |\n| --- | --- | --- | --- |\n'
for v in vendors:
 if v['id'] in ['VENDOR25','VENDOR26'] or v['id'].startswith('VENDOR_FAC'):s+=f'| {v["name"]} | {npcs[v["actor"]]["name"]} | {v["region"]} | {sum(s["vendor"]==v["id"] for s in stock)} |\n'
p.write_text(s,encoding='utf-8')
print(f'{len(cards)} storefront experiences and {len(rules)} commerce rules')
