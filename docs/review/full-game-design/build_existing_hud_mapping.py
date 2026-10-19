"""Map inspected, existing HUD surfaces to design data, without editing the game."""
from pathlib import Path
import json,csv,hashlib
R=Path(__file__).parent;D=R/'data';G=Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3')
def load(n):return json.loads((D/(n+'.json')).read_text(encoding='utf-8'))
def save(n,rows):
 (D/(n+'.json')).write_text(json.dumps(rows,ensure_ascii=False,indent=2),encoding='utf-8')
 with (D/(n+'.csv')).open('w',encoding='utf-8-sig',newline='') as f:
  keys=list(dict.fromkeys(k for r in rows for k in r));w=csv.DictWriter(f,fieldnames=keys);w.writeheader()
  for r in rows:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(dict,list)) else v for k,v in r.items()})
window_file=G/'data/hud/windows.json';layout_file=G/'data/hud/layouts/layout_a.json'
windows=json.loads(window_file.read_text(encoding='utf-8'));layout=json.loads(layout_file.read_text(encoding='utf-8'))
sourcepaths=['project.godot','data/hud/windows.json','data/hud/layouts/layout_a.json','data/hud/theme_tokens.json','scripts/hud/content_db.gd','scripts/hud/ui_state.gd','scripts/hud/ui_actions.gd','scripts/hud/game_bridge.gd','scripts/hud/hud_service.gd','scripts/hud/hud_root.gd','scripts/hud/window_pages.gd','scripts/hud/widgets/xp_bar.gd']
save('existing_hud_sources',[dict(id='HUD_SOURCE_'+str(i+1).zfill(2),path=str(G/p),relative_path=p,sha256=hashlib.sha256((G/p).read_bytes()).hexdigest(),role='Read-only inspection baseline; source may change in the build chat. Reinspect before implementation.') for i,p in enumerate(sourcepaths)])
bywindow={
 'character':(['items','class_equipment_index','class_level_book','equipment_affixes','enhancements','factions','faction_rewards'],['UI_character','UI_inventory','UI_factions'],'Use actual owned equipment and currencies; preserve Look & Roster and the rendered character. Reputation uses the five current ranks.'),
 'professions':(['skills','skill_level_book','skill_utility_actions','recipes','crafting_paths'],['UI_skills','UI_skill_detail','UI_craft'],'Replace legacy duplicate combat skills with the prominent class tile and seventeen universal skills. Keep the window frame; its obsolete Combat skills label becomes Class. Crafting is a functional recipe list, not a placeholder banner.'),
 'talents':(['classes','class_abilities','class_tree_nodes','class_build_examples','class_point_progression','ability_targeting','status_effects'],['UI_abilities','UI_tree','UI_loadouts'],'Fill Spellbook/Talents using the active class and earned points. Reuse the specialization card area for class/build overview; do not invent three mandatory specializations.'),
 'achievements':(['skill_mastery_rewards','main_quests','special_discoveries'],['UI_collections','UI_quests'],'Derive earned progress from real completion receipts. Feats show authored mastery and discovery achievements, not free power or false completions.'),
 'quests':(['main_quests','main_quest_stages','side_quests','main_conversations','native_resource_names','islands'],['UI_quests','UI_map','UI_dialogue'],'Use real stage facts, spoiler-safe recaps, witness evidence and discovered map sources. Current garage is not the campaign start.'),
 'housing':(['recipes','items','settlements','protected_design_zones'],['UI_housing','UI_craft'],'Use My Home for normal campaign housing; retain the personal garage as a separate owned addition. Populate recipes/decor and permission controls without rent, decay or upkeep bills.'),
 'guild':(['factions','faction_rewards','ui_models'],['UI_guild','UI_party'],'Render real members, configurable roles, invitations and open/private joining. Offline gives an honest connection state, not fabricated people.'),
 'group':(['dungeons','wilderness_bosses','local_contracts'],['UI_party','UI_defeat'],'Provide optional group browsing and declared PvP risk. Every campaign/dungeon entry still has solo access; listing is not a compulsory queue gate.'),
 'collections':(['mounts','companions','items','skill_mastery_rewards','special_discoveries'],['UI_collections','UI_companions','UI_character'],'Appearances/mounts/helpers come from real ownership and known sources. Toy Box shows only authored reusable utility objects; Heirlooms shows eligible keepsakes as cosmetic legacy records, not an invented XP/power system.'),
 'guide':(['dungeons','dungeon_rooms','creatures','main_quests','campaign_routes','special_discoveries'],['UI_quests','UI_map','UI_collections'],'Populate encounter journals, known regional journeys and actual discoveries. Gate sensitive lore by known facts; do not reveal Salarns identity before the archive.'),
 'shop':(['vendors','vendor_stock','shop_experiences'],['UI_vendor'],'Populate with known in-world vendor goods and ordinary-currency information. No real-money checkout or remote purchase bypass; purchase still requires the actual service/range/eligibility.'),
 'menu':(['ui_models','ui_screens'],['UI_settings','UI_save','UI_hud_edit'],'Use existing settings, controls, save/recovery and layout editing routes. Preserve user settings and window positions.'),
 'bags':(['items','enhancements','recipes'],['UI_inventory','UI_character','UI_enhance'],'All, Gear, Weapons, Materials and Keepsakes filter the same owned inventory. Catalog coverage does not grant every item, and locked quest objects cannot be sold or lost as ordinary PvP loot.')}
tabs=[]
for w in windows['windows']:
 catalogs,screens,rule=bywindow[w['id']]
 for t in w['tabs']:
  tabs.append(dict(id='HUD_TAB_'+w['id']+'_'+t['id'],window_id=w['id'],window_title=w['title'],tab_id=t['id'],existing_label=t['label'],existing_page=t['page'],inspected_status=t['status'],catalogs=catalogs,screen_ids=screens,population_rule=rule,content_owner='Catalog defines possible records; character/world state defines ownership, progress and availability.',action_route='Existing window_pages.gd -> UiActions -> authoritative game bridge; same HudService theme/window shell.',implementation_status='Design mapping prepared; inspected status retained without calling it complete.'))
save('existing_hud_tabs',tabs)
widget_routes={
 'unit_frame':('UiState.set_unit / set_health / set_power; unit_changed','classes,class_level_book','Character/target/focus session projections; no invented mana bar or health.'),
 'party_frames':('UiState.set_unit; unit_changed','classes,companions','Real party roster, two active companions and permissioned health. Extend existing list to party4 where needed; command-bar slots are not helper slots.'),
 'action_bar':('UiState.set_slot; bar_changed; UiActions.request_slot/request_bind','class_abilities,items','Learned actions and actual owned consumables; preserve installed slot counts.'),
 'cast_bar':('UiState.start_cast/end_cast; cast_started/cast_ended','class_abilities','Real commitment/cancel events and server timing; display does not perform the spell.'),
 'xp_bar':('UiState.set_xp; xp_changed','class_level_book,xp_curves','Overall class track. Current XP = cumulative XP minus current level threshold; max = XP to next. At 100 show level-cap state.'),
 'minimap':('UiState.set_minimap; minimap_changed','placements,islands,existing_roads','Known/discovered map projection, not the full omniscient design atlas.'),
 'quest_tracker':('UiState.set_quests; quests_changed','main_quests,main_quest_stages,side_quests','Only current tracked personal stages; completed rescue facts stay completed.'),
 'chat':('UiState.add_chat; chat_added','ui_models','Real chat/system notices with privacy, blocks and channel permissions.'),
 'micro_menu':('HudService.WINDOW_ACTIONS / windows.json','ui_screens','Existing window IDs, keys and icons continue opening the existing menu shells.'),
 'tooltip_spot':('UiContent.get_def; existing shared tooltip','items,class_abilities,recipes,status_effects','Definition plus current rank, item instance, effective stats and owned requirements.'),
 'error_text':('UiState.push_error; error_text','ui_commands','Specific blocked-action reason with recovery; never claim success before commit.'),
 'aura_row':('UiState.add_aura/remove_aura; auras_changed','status_effects,status_rules','Actual instance, source, magnitude, expiry and charges; one selected aura and shared stacking rules.'),
 'bag_bar':('UiState.set_bags; bags_changed','items','Owned bags/counts; inventory contents are not the full catalog.'),
 'loot_alert':('UiState.push_loot; loot_event','items,loot_tables','Granted reward receipt and pending delivery; no toast for a merely previewed drop.'),
 'combat_text':('UiState.push_combat; combat_event','class_abilities,status_effects','Actual acknowledged damage/heal/absorb event, not preview coefficients.'),
 'nameplates':('UiState units/screen_pos plus permissioned selection','creatures,npcs','Distinguish hover/selection, allow genuine click targeting, omit invisible unauthorized actors.')}
modules=[]
for key,m in layout['modules'].items():
 route,catalogs,rule=widget_routes[m['type']]
 modules.append(dict(id='HUD_MODULE_'+key,module_id=key,widget_type=m['type'],existing_options=m.get('options',{}),catalogs=catalogs.split(','),state_route=route,population_rule=rule,layout_rule='Keep installed anchor, offset, scale, visibility and user override; no redesign.'))
save('existing_hud_modules',modules)
features=load('mechanics_coverage')
for f in features:
 if f['id']=='CO07':
  f['disposition']='Preserve the installed HUD/UI and its bar capacities; earlier ten-slot draft does not remove existing controls.'
  f['chapter']='40-Existing-HUD-Data-Bindings.md'
save('mechanics_coverage',features)
routes=load('ui_feature_routes')
for f in routes:
 if f['source_feature_id']=='CO07':f['authority']='40-Existing-HUD-Data-Bindings.md';f['disposition']='Current existing HUD capacity supersedes earlier ten-slot draft.'
save('ui_feature_routes',routes)
classes={c['id']:c for c in load('classes')}
spells=[dict(id=a['id'],name=a['name'],school=classes[a['class_id']]['name'],cooldown=a['cooldown'],cost=dict(resource=classes[a['class_id']]['resource'],amount=a['resource_cost']),range=a['base_reach_m'],range_text=str(a['base_reach_m'])+' m; '+a['targeting_policy']['mode'],tooltip=a['effect'],unlock_level=a['level'],values=dict(coefficient=a['coefficient']),class_id=a['class_id'],activation_mode=a['activation_mode'],targeting=a['targeting_policy'],learn_rule=a['learn_rule'],icon='',icon_status='Bind an existing matching approved icon or supply a production icon; do not claim artwork assigned.',execution='Authoritative class runner required. Never use HUD demo _land for campaign results.') for a in load('class_abilities')]
save('hud_spell_projection',spells)
save('hud_item_projection',[dict(id=i['id'],name=i['name'],category=i['category'],tooltip=i['use'],value_copper=i['value_copper'],equip_level=i['equip_level'],stack=i['stack'],definition=i,ownership='Definition only; inventory quantity comes from owned ItemInstance state.',icon='',icon_status='Existing matching approved source or outstanding icon assignment.') for i in load('items')])
save('hud_aura_projection',[dict(id=e['id'],name=e['name'],kind='buff' if e['kind']!='debuff' else 'debuff',duration=e['duration_seconds'],tooltip=e['stat']+'; '+e['stacking'],definition=e,instance_source='Actual StatusInstance; definition is not an active or owned aura.') for e in load('status_effects')])
for filename in ['01-Game-Rules.md','13-Remaining-Systems-and-Content-Rules.md']:
 p=R/filename;t=p.read_text(encoding='utf-8').replace('Ten action slots hold selected class techniques or consumables.','The existing twelve-slot main and second action bars hold selected learned techniques or consumables; retain the four-slot stance and six-slot command bars. The earlier ten-slot design assumption does not shrink the existing HUD.')
 p.write_text(t,encoding='utf-8')
doc='''# Existing HUD data bindings

Use the HUD/UI that already exists in the game. Fill its current frames, windows, tabs, bars, filters and tooltips with the complete game definitions and real character progress. Preserve Layout A, its void-glass theme, icons, shader treatment, layout editing, window positions and established navigation. The HTML design viewers are references for content and behavior, not replacement game interfaces.

## Inspected foundation

The game has HudService, UiContent, UiState, UiActions, a game bridge, a window/page registry and reusable widgets. Layout A already includes player/target/focus frames, party frames, aura rows, both action bars, stance/pet bars, casts, XP, minimap, quests, bags, chat, loot and tooltips. The [inspection manifest](data/existing_hud_sources.csv) records exact source paths and hashes. The retained capture below is an existing screenshot, not a new runtime test or a proposed redesign.

![Existing in-game HUD capture](references/existing-hud-capture.png)

## What full means

Every supported menu can browse its relevant definitions, display current requirements, follow prerequisites, preview a result and issue the correct action through the game layer. The spellbook shows all techniques with learned/locked state; the skill book shows all hundred levels; Crafting shows exact ingredients, stations, batch quantities and dependencies; Talents shows actual earned/spent points; Character shows real gear, appearance and derived values.

Inventory shows only actual owned items. Collections can preview locked catalog entries but do not mark them acquired. A full catalog is not permission to grant every spell, item, rank or achievement. Offline social panels retain an honest connection state rather than inventing members. Existing toy/heirloom areas display only compatible authored utility/keepsake records; they do not introduce a new mandatory power system. Shop presents ordinary in-world vendors and their access conditions, not a paid store.

## Integration path

Keep UiContent as the definition lookup, UiState as the presentation projection, UiActions as player intent and game_bridge.gd as the connection to actual game authority. The new spell/item/aura projection files are staging data for that integration; they are not installed and must not be copied into a demo path and called functional gameplay.

The inspected content loader overwrites its source marker depending on the folder it reads. UiActions delegates only definitions marked as game to the existing runner; other spell definitions can use the local demonstration landing path. Therefore merely adding hundreds of JSON files would make buttons look populated without establishing real class execution. The build must register the full definitions with the authoritative runner, extend bridge routing for every gameplay action and disable demonstration mutation in real sessions. A tooltip, animation or cooldown is not proof that the actual target, inventory or quest changed correctly.

Map canonical IDs once and retain alias migration for existing saved bindings. Use the same definition in the spellbook, button, tooltip and gameplay runner. A missing runner produces an explicit unavailable result, never simulated campaign damage. Bind actual class resource instead of a zero-valued placeholder mana field, and overall class XP instead of the old fighting-style skill. Preserve UiState narrow update signals and the existing shared timer rather than creating a per-frame poll for every menu row.

## Existing capacity and old draft conflicts

Preserve twelve main slots, twelve secondary slots, four stance slots and six pet-command slots. The former ten-slot limit was an authored design assumption, not a reason to delete the existing controls. Old ten-slot saves retain their assignments and gain empty additional positions; no learned actions or owned objects are fabricated. Command slots operate the two approved helpers and never summon extra followers.

The old Combat skills content must become current class progression; duplicate Melee/Ranged/Spellcasting/Attack/Strength/Defense/Magic training tiles stay removed. The old three-specialization layout can show class/build information and the editable example presets without adding formal specializations. The housing tab presents personal campaign homes while the garage remains the users separate addition. Existing party frames must represent all four other members of a five-player party, plus the independent two-helper display where appropriate.

## Binding every existing window tab

'''
for row in tabs:
 doc+='### '+row['window_title']+' — '+row['existing_label']+'\n\n'+row['population_rule']+'\n\nData: '+', '.join('['+n.replace('_',' ')+'](data/'+n+'.csv)' for n in row['catalogs'])+'. Existing page: `'+row['existing_page']+'`; inspected status: `'+row['inspected_status']+'`.\n\n'
doc+='## Handoff and acceptance\n\nPopulate definitions, then wire real state and actions, then verify complete interactions within the existing windows. Check a level-one and level-one-hundred character in every class; locked/learned spells; class switching; one recipe from raw inputs through delivery; gear/modifier swaps; real quests and faction ranks; two helpers; optional parties; full inventory; disconnect/retry; and migration of existing bars/settings. Retain the original theme and layout files and compare player-height screenshots before and after. These are implementation instructions for review, not claims that changing this design has populated the running game.\n'
capture=G/'captures/void_ui/00_hud.png'
if capture.exists():(R/'references/existing-hud-capture.png').write_bytes(capture.read_bytes())
(R/'40-Existing-HUD-Data-Bindings.md').write_text(doc,encoding='utf-8')
print(f'Existing HUD mapped: {len(windows["windows"])} windows, {len(tabs)} tabs, {len(modules)} modules; staged {len(spells)} class definitions without changing game files.')
