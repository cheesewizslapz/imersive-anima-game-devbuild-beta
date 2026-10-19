"""Close opening design decisions and assemble a build-ready design handoff.

Writes this package only. Runtime checks remain unrun and model sources remain owned
by the existing maker. Run after build_opening_handoff.py, before validation.
"""
from pathlib import Path
import json, csv, hashlib, math

R = Path(__file__).parent
D = R / 'data'

def load(name):
    return json.loads((D / (name + '.json')).read_text(encoding='utf-8'))

def save(name, rows):
    (D / (name + '.json')).write_text(json.dumps(rows, ensure_ascii=False, indent=2), encoding='utf-8')
    if isinstance(rows, list) and rows:
        columns = list(dict.fromkeys(k for row in rows for k in row))
        with (D / (name + '.csv')).open('w', encoding='utf-8-sig', newline='') as stream:
            writer = csv.DictWriter(stream, fieldnames=columns)
            writer.writeheader()
            for row in rows:
                writer.writerow({k: json.dumps(v, ensure_ascii=False) if isinstance(v, (dict, list)) else v for k, v in row.items()})

def section(path, heading, body):
    text = path.read_text(encoding='utf-8')
    text = text.split('\n## ' + heading)[0].rstrip()
    path.write_text(text + '\n\n## ' + heading + '\n\n' + body.strip() + '\n', encoding='utf-8')

beats = load('opening_build_beats')
rewards = {r['stage']:r for r in load('opening_build_rewards')}
scenes = {
    'OPEN01': ('ROLE_PARENT_A', 'Breakfast is still warm. Sit a moment, or finish your pack if you are ready.', 'Your pack is beside the door.', 'Sit a moment. There is no hurry.'),
    'OPEN02': ('ROLE_PARENT_A', 'Food, tools, and something warm. Check the pack before you go.', 'You have what we packed. Keep it close.', 'Let us see what is still missing.'),
    'OPEN03': ('ROLE_SISTER', 'The letter, the tool, or the token. Or leave them here; that is all right too.', 'I remember which you chose.', 'They will stay here until you decide.'),
    'OPEN04': ('ROLE_PARENT_B', 'Go and see it. The path home will still be here.', 'Back for something? Come in.', 'Say goodbye when you are ready.'),
    'OPEN05': ('PLAYER', 'Water there. Dry ground under that cover. This could do.', 'I know where the water and shelter are.', 'I should check both before settling here.'),
    'OPEN06': ('PLAYER', 'Something to eat before the light goes.', 'The meal is sorted.', 'I still have a way to eat without hunting.'),
    'OPEN07': ('PLAYER', 'I can rest here until evening.', 'The camp is ready.', 'I will settle in when I am ready.'),
    'OPEN08': ('JOURNAL', 'Falling branches. Reach the solid shelter.', 'The noise has passed. Wait for daylight.', 'The solid shelter is still there.'),
    'OPEN09': ('JOURNAL', 'My pack is here. The road is still open.', 'Everything I recovered is still mine.', 'Check the camp before leaving.'),
    'OPEN10': ('NPC001', 'Mind the bend. I have the animal; something is after the spilled food.', 'You stopped when we needed help. I remember.', 'Clear the approach when you are ready.'),
    'OPEN11': ('NPC001', 'Keep them away from this bay. We have room to move here.', 'The approach is clear.', 'We still have room by the wagon. Catch your breath.'),
    'OPEN12': ('NPC001', 'Three marked loads. Lamps, food, and fittings. Leave the loose scraps.', 'All three are accounted for.', 'The marks will tell you which loads are ours.'),
    'OPEN13': ('NPC001', 'Which goes on first: the lamps, the food, or the fittings?', 'All loaded. We kept your order.', 'Nothing is spoiling while you decide.'),
    'OPEN14': ('NPC001', 'Take the path ahead. I will bring the wagon to the next broad patch.', 'That is the road behind us.', 'I have stopped at the last safe bay. We can continue from there.'),
    'OPEN15': ('NPC003', 'Bartle! What have you done to that wheel?', 'Good to see you in the yard again.', 'Leave the wagon in the yard. I will be here.'),
    'OPEN16': ('NPC004', 'Tell me where the road was dangerous. Your supper can come first.', 'The road warning is written down.', 'We can leave the rest until you have eaten.'),
    'OPEN17': ('NPC323', 'There is food and a bed for you. Bartle has explained enough.', 'Welcome back. Your corner is free.', 'Your bed is still upstairs. Come back when you want to rest.'),
}

dialogue = []
for beat in beats:
    speaker, offer, repeat, resume = scenes[beat['id']]
    for state, line in [('offer', offer), ('repeat', repeat), ('resume', resume),
                        ('decline', resume), ('interrupted', 'Conversation paused.'),
                        ('party_ahead', 'You can help here without changing your own journey.'),
                        ('party_behind', 'Continue your own current objective to catch up.')]:
        actual_speaker = 'JOURNAL' if state in ('interrupted','party_ahead','party_behind') else speaker
        dialogue.append(dict(id=f"{beat['id']}_STATE_{state.upper()}", beat=beat['id'], state=state,
                             speaker=actual_speaker, line=line,
                             cursor='Existing authored exchange resumes at the next undelivered line; this is the short acknowledgement, not a replacement cutscene.',
                             completion='Never complete a beat, spend an item or grant XP from a subtitle alone.'))
save('opening_dialogue_states', dialogue)

# Exact event guards supplement, rather than replace, the approved seventeen beats.
details = {
    'OPEN01': ('breakfast conversation reaches its farewell or Ready to pack is selected', 'dialogue_branch=breakfast|brief', 'Standing up closes the exchange and retains its cursor; no reward is attached.'),
    'OPEN02': ('OPEN_PACK interaction and one selected loadout can be committed or placed in pending kit escrow', 'starter_receipt=character:run:starter; selected_class_id', 'Do not merge old roster inventory into the fresh campaign. Reopen the same pending kit instead of granting another.'),
    'OPEN03': ('keepsake enum is letter, tool, token or none', 'keepsake_choice; keepsake_instance_id or null', 'Dismissal is not none. Keep the choice prompt until the player explicitly chooses or declines. Keepsakes use personal quest storage if ordinary bags are full.'),
    'OPEN04': ('brief or full goodbye resolved and player crosses OPEN_HOME_GATE toward the trail', 'farewell_seen; home_departed', 'Crossing early offers Ready to leave? with a short farewell; packing and keepsake choice must finish first. Returning later never revokes departure.'),
    'OPEN05': ('both OPEN_CAMP_WATER and OPEN_CAMP_SHELTER inspected, in either order', 'camp_water_known; camp_shelter_known', 'Each inspection persists immediately. A trail-side shelter marker indicates the actual sheltered camp route; it is not the later damage-proof volume.'),
    'OPEN06': ('one supplied meal is consumed, cooking output is eaten, or the non-transferable packed-meal cache is used', 'meal_route=supplied|cooked|cache; meal_receipt', 'If ordinary food was lost or eaten early, the camp cache resolves this one meal once, with no item output, sale value, extra XP or repeatable buff. Optional hunting never gates progress.'),
    'OPEN07': ('prepared camp and player explicitly confirms Rest until evening while controls are available', 'evening_confirmed; time_segment=evening', 'Do not start the warning behind menus or during an unresolved transaction. No real-time wait for sunset.'),
    'OPEN08': ('three debris passes finish and player remains inside OPEN_CLASH_SAFE for the final uninterrupted four seconds', 'clash_phase; attempt_id; final_shelter_hold', 'After the three passes, wait for shelter without spawning more debris. Leaving during the last hold resets that four-second hold only. Death restarts this encounter at warning after explicit camp interaction.'),
    'OPEN09': ('damaged camp inspected and owned pack prop acknowledged', 'dawn_inspected; pack_recovered; time_segment=dawn', 'No second inventory grant. Any pending MQ01 gear remains claimable. Daylight transition can be skipped without skipping the recovery interaction.'),
    'OPEN10': ('Bartle offer explicitly accepted within range in the safe wagon bay', 'bartle_offer_accepted', 'Refusal closes the conversation; no chase starts until acceptance. Bartle and animal cannot be killed or captured.'),
    'OPEN11': ('A, B and C each have a committed defeated or retreated outcome', 'scavenger_resolutions[A,B,C]; encounter_attempt', 'Defeated or retreated members stay resolved across death/reload. Retreat requires health <=20%, successful travel to its escape boundary and no immediate reaggro. Only defeated members yield ordinary combat loot/XP, once each.'),
    'OPEN12': ('A, B and C cargo IDs are in personal quest escrow', 'cargo_ids[A,B,C]', 'Before this beat props can be inspected but not removed. Duplicate interaction returns the prior result. Never spawn cargo as sellable bags or shared exclusive pickups.'),
    'OPEN13': ('load choice is lamps, food or fittings and all three cargo entries exist', 'load_order; cargo_state=loaded', 'All loads are marked aboard atomically. Consume neither ordinary food nor materials. Cancel keeps the prompt open without choosing for the player.'),
    'OPEN14': ('player and wagon reach bay A then bay B, with stable leg flags', 'wagon_leg=0|1|2; safe_bay_id', 'Follow at 2.2 m/s; wait if player is more than 18 m ahead or behind. If blocked for 8 s, show Regroup wagon; reposition to the last reached safe bay only while off camera, out of combat and not occupied.'),
    'OPEN15': ('player enters trading-yard arrival volume after wagon leg B', 'ford_arrived; arrival_cursor', 'First three seconds emphasize local canopy with player camera control; market layer fades in over the next four. No giant World Tree skyline or late-capital exposition.'),
    'OPEN16': ('Ketta wheel exchange and brief or full Elda road response resolved', 'ketta_met; road_report=brief|full; inn_invitation_received', 'Bench and traveler talk optional. Ketta keeps inspecting the wagon if player walks away. No personal skill, faction or fee check on the inn invitation.'),
    'OPEN17': ('supper or short toast acknowledgement completed, then bed explicitly used', 'toast_seen; first_inn_rest; opening_slice_complete; time_segment=town_morning', 'Bed first offers the brief acknowledgement and then rest. Rest restores health and normal class resources but never resets cooldown deadlines or replays rewards. MQ03 is offered on morning, not automatically accepted or completed.'),
}
contracts=[]
for beat in beats:
    guard, fields, recovery = details[beat['id']]
    contracts.append(dict(id='CONTRACT_'+beat['id'], beat=beat['id'], event=beat['completion_event'],
                          requires_all=beat['requires_all'], acceptance_guard=guard,
                          persists=fields, failure_and_return=recovery,
                          stage_receipt=rewards[beat['stage']]['id'] if beat['completes_stage'] else None,
                          save='Immediate critical checkpoint, not a throttled periodic autosave; see OPEN_SAVE_CRITICAL.',
                          authority='Validate character/run/entity, active beat, range or trigger containment, and unique event before commit.'))
save('opening_event_contracts', contracts)
for beat in beats:
    beat['autosave']='Critical atomic campaign checkpoint: persist matching quest/inventory/economy revision immediately and acknowledge durable completion; autosave_soon periodic throttling is not sufficient. See OPEN_SAVE_CRITICAL.'
save('opening_build_beats',beats)
encounters=load('opening_build_encounters')
clash=next(e for e in encounters if e['id']=='OPEN_ENCOUNTER_CLASH')
clash['phases'][-1]['action']='After all three passes, wait without more damaging debris until the player enters shelter. Then run the final four-second safe hold; leaving resets this hold only. Final impact stays outside the shelter and clear corridor. Record success once.'
clash['timeline_reference']='opening_clash_timeline.json; its exact warning/hit times and bounded shelter wait govern the blockout.'
save('opening_build_encounters',encounters)

rules = [
 ('OPEN_SAVE_CRITICAL','Critical checkpoints','Add a campaign checkpoint write route using SaveManager save_slot/atomic SafeFile handling. autosave_soon currently drops requests inside its 60-second minimum gap; it cannot be the durability guarantee. Serialize campaign, inventory, economy, rewards and cooldown state at one revision. A successful acknowledgement follows durable write; failed writes remain visibly pending and retry without repeated grants.'),
 ('OPEN_SAVE_TRANSACTION','Atomic command result','Key each command by character UID, campaign run UUID and request UUID, with expected revision. Validate then stage the complete snapshot; commit it atomically before publishing completion. Duplicate requests return their stored result; stale unrelated requests are rejected with refresh. Unclaimed gear is an entitlement, not a lost output.'),
 ('OPEN_PROFILE','Fresh campaign without destroying character','Clone the selected character appearance and identity into a separate named campaign test profile with level 1, zero class XP/copper and level-one general skills. Preserve the original roster/save/gear unchanged. Never import the old high-level loadout into opening balance or overwrite it. Resume campaign does not reset these fields. If an older character lacks an origin identifier, choose that origin once through the existing character setup rather than guessing Human or changing the body.'),
 ('OPEN_SCHEMA','Versioned save fields','Use quests.campaign with schema_version=1, run_id, character_uid, world_instance_id, revision, content_revision, active_beat, flags, choices, dialogue_cursors, encounter, cargo, wagon, receipts, pending_rewards, time_segment, cooldown_ready_utc_ms, recovery and checkpoint_site. Pair it with matching-revision inventory/economy/player sections. Refuse a mixed revision; offer the verified backup.'),
 ('OPEN_CLOCK','Cooldown and scene clocks','Persist long cooldown deadlines in authoritative UTC milliseconds and convert to a local monotonic clock after loading. Offline time counts toward cooldown completion; client clock changes do not alter host deadlines. Scene elapsed time pauses while its owning solo scene is paused; an online world is not paused by one player menu. Clear transient attack timers before recreating an attempt.'),
 ('OPEN_SCENE_RESUME','Safe scene resume','Home/town exchanges resume their next undelivered line. Reload during clash restarts its warning from a safe camp-ready checkpoint with health, retained possessions and original cooldown deadlines; it never restores a mid-impact hitbox. Completed clash reloads at dawn. Camera/menu state is reconstructed and never persisted as locked input.'),
 ('OPEN_GRAVE_REST','Safe optional recovery','Respawn at the nearest safe eligible grave with 25% health. An optional eight-second uninterrupted Rest interaction heals to full, costs nothing and stops if damage/combat begins. It grants no XP, resource bonus, buff or cooldown reset. The return route remains available without resting.'),
 ('OPEN_PAUSE','Menus and threat','Before the clash, menus defer its start. During the active solo clash/combat, the pause menu freezes local simulation; bags and target panels do not grant immunity. Online, opening a menu does not stop threats; shelter and safe bays remain available. Focus loss must not leave held attack/guard input stuck.'),
 ('OPEN_LOOT','Roadside loot and retries','Only an individually defeated scavenger awards its ordinary material/drop roll and existing level-three combat XP entitlement once per campaign individual. Retreated members resolve the objective without corpse loot or kill XP. Reset unresolved actors only; no new attempt ID reissues an already committed individual reward.'),
 ('OPEN_COOP','Personal progress in a shared world','Keep one encounter authority per session and personal quest eligibility per character. Only opted-in eligible characters present at the objective earn its credit; helpers ahead receive no duplicate story reward. Cargo and keepsakes are personal. Late join reconstructs resolved actors and stage visibility. Host departure checkpoints and returns guests safely; no independent client writes to the authoritative economy. Solo release is labelled solo until this path passes.'),
 ('OPEN_UI','Existing HUD bindings','Preserve Layout A, 12 main +12 secondary slots, four stances and six companion commands. Commands target real owned abilities/items; disabled slots show level/point/resource/range/cooldown reasons. Health, class XP, quest flags, bags, focus and target frames read authority projections. Catalog tabs remain available; unimplemented actions must be visibly unavailable, never fake a successful effect.'),
 ('OPEN_SCOPE','First playable release scope','Current chosen Warrior and selected origin receive the first certification; all seven origin casts and seven starter definitions remain authored. Warrior abilities available through level 10 and the optional two recipes are the executable minimum. No mount, hunt, housing, guild, PvP or endgame completion is required to finish home-to-inn. These remain in the full design and are not advertised as tested here.'),
]
save('opening_system_contracts',[dict(id=i, name=n, rule=r, authority='Designer completion under user instruction; numerical starts are tunable') for i,n,r in rules])

actions=[]
mechanics={
 'CL01_A01': 'Single-target hit at 0.22 s, 0.65 s total motion, coefficient 1.0; successful hit gains 12 Resolve once. Auto-attack repeats this ability through the same 1.5 s cadence, never alongside a second legacy light-hit event.',
 'CL01_A02': 'Immediate self guard for 3 s; frontal 120-degree cone reduces direct damage by 45%. Cost 20 Resolve once; cooldown 12 s. This is a reduction, not complete immunity or a second overlapping shield.',
 'CL01_A03': 'At level 10, charge a visible selected hostile within 12 m along a swept unobstructed path, speed 12 m/s, stop 1.5 m from target or earlier collision. One coefficient-1.3 hit on contact and 0.5 s ordinary-enemy stagger; boss immune to displacement. Cost 20, cooldown 14 s. No hit through terrain or extra hits from each travel frame.',
 'CL01_A08': 'After learning the level-two node, activate a 0.5 s frontal guard window, independently of the level-five Iron Guard unlock. Cost 10, cooldown 8 s on commit. First eligible frontal melee hit is blocked and countered once at coefficient 0.8 if attacker remains within 3 m and visible. No eligible hit means no counter; never prime repeatedly until success.',
 'CL01_A09': 'After learning the level-four node, commit a 120-degree frontal sweep within 3 m at 0.35 s, 0.9 s motion, maximum five distinct enemies. Coefficient 1.1 each; cost 15, cooldown 8 s. Candidate set frozen at hit validation, not at target selection; do not damage through cover.',
 'CL01_A10': 'After learning the level-eight node, commit one self-centered 8 m healing pulse at 0.3 s for coefficient 0.8 of current attack rating. Self plus up to four eligible allies/active companions chosen by lowest health percentage then stable ID. Cost 20, cooldown 20 s; cannot revive, overheal into a shield or heal hostile units.'}
for ability in load('class_abilities'):
    if ability['id'] not in mechanics: continue
    actions.append(dict(id='OPEN_ACTION_'+ability['id'], ability=ability['id'], class_id='CL01',
                        level=ability['level'], learn_rule=ability['learn_rule'], cooldown_seconds=ability['cooldown'],
                        resource_cost=ability['resource_cost'], targeting=ability['targeting_policy']['mode'],
                        implementation=mechanics[ability['id']],
                        common_rule='Use the existing player animation/combat runner as a presenter, with one campaign-authority damage/heal event; disable duplicate legacy damage for that event. Offensive GCD is 1.5 s starting at commit, minimum input queue 0.15 s, no haste in this first calibration. Guard/Shield Turn use their own cooldown and interrupt an uncommitted attack; they cannot create overlapping paid actions. Movement and dodge remain available under their existing constraints.',
                        resource_rule='Resolve starts at 0, max 100. Measured Blow hit gain is the opening generator. No passive mana regeneration is substituted. Keep actual Resolve and pending reservations in authoritative state.',
                        magnitude_rule='Use current class_level_book attack rating, equipment and mitigation from the shared combat rules. Apply the existing +6% per invested rank after first once. No separate old move damage plus coefficient hit.',
                        source_mapping_status='Adapter specified; implementation and runner tests required'))
save('opening_warrior_action_contracts',actions)

# Exact reward menus stay within the already imported, class-usable starter gear.
pools=[]
for kit in load('opening_build_loadouts'):
    for quest in ['MQ01','MQ02']:
        pools.append(dict(id=f"OPEN_GEAR_{quest}_{kit['class_id']}", stage=quest+'_06', class_id=kit['class_id'],
                          item_ids=kit['gear'], rarity='C', tier=1, equip_level=1,
                          selection='Exactly one item, explicit choice; no auto-equip or auto-sell. Claim later is allowed. Changing class after earning the entitlement does not change the stored eligible pool.',
                          full_bag='Keep pending entitlement until capacity allows atomic issue. Currency and XP are not reissued on later item claim.'))
save('opening_reward_pools',pools)

# Local coordinates are blockout directions; terrain fit remains a construction check.
layout=[
 ('OPEN_PACK','SITE_OPEN_HOME',[2,0,1],'pack'),('OPEN_KEEPSAKE_SHELF','SITE_OPEN_HOME',[-2,0,1],'shelf'),
 ('OPEN_HOME_TABLE','SITE_OPEN_HOME',[0,0,-2],'family table'),('OPEN_HOME_GATE','SITE_OPEN_HOME',[0,0,8],'gate'),
 ('OPEN_CAMP_WATER','SITE_OPEN_TRAIL',[-4,0,0],'water inspection'),('OPEN_CAMP_SHELTER','SITE_OPEN_TRAIL',[4,0,0],'shelter route marker'),
 ('OPEN_CAMP_FIRE','SITE_OPEN_CAMP',[0,0,0],'hearth'),('OPEN_CAMP_SUPPLIES','SITE_OPEN_CAMP',[-2,0,1],'pack/cache'),
 ('OPEN_CLASH_SAFE','SITE_OPEN_CAMP',[12,0,-6],'roofed shelter; interior safe box 4 by 3 by 4 m'),
 ('OPEN_DEBRIS_A','SITE_OPEN_CAMP',[-9,0,-3],'impact one'),('OPEN_DEBRIS_B','SITE_OPEN_CAMP',[4,0,10],'impact two'),
 ('OPEN_DEBRIS_C','SITE_OPEN_CAMP',[-4,0,13],'impact three'),('OPEN_FINAL_IMPACT','SITE_OPEN_CAMP',[-12,0,16],'visual final impact outside route'),
 ('OPEN_WAGON','SITE_OPEN_ROAD',[-9,0,-8],'wagon bay'),('OPEN_BARTLE','SITE_OPEN_ROAD',[-8,0,-7],'Bartle'),
 ('OPEN_PACK_ANIMAL','SITE_OPEN_ROAD',[-12,0,-8],'safe animal'),('OPEN_SCAVENGER_A','SITE_OPEN_ROAD',[8,0,4],'first enemy'),
 ('OPEN_SCAVENGER_B','SITE_OPEN_ROAD',[11,0,1],'second wave'),('OPEN_SCAVENGER_C','SITE_OPEN_ROAD',[10,0,8],'second wave'),
 ('OPEN_CARGO_A','SITE_OPEN_ROAD',[2,0,0],'lamps'),('OPEN_CARGO_B','SITE_OPEN_ROAD',[5,0,-2],'food'),('OPEN_CARGO_C','SITE_OPEN_ROAD',[6,0,3],'fittings'),
 ('OPEN_WAGON_BAY_A','SITE_OPEN_ESCORT',[-12,0,-8],'safe road bay A'),('OPEN_WAGON_BAY_B','SITE_OPEN_ESCORT',[12,0,8],'safe road bay B'),
 ('OPEN_KETTA','SITE_OPEN_TOWN',[-3,0,2],'wheel inspection'),('OPEN_ELDA','SITE_OPEN_TOWN',[4,0,3],'road report'),
 ('OPEN_PUBLIC_BENCH','SITE_OPEN_TOWN',[7,0,-3],'public bench'),('OPEN_DENA','SITE_OPEN_INN',[0,0,0],'innkeeper'),
 ('OPEN_INN_TABLE','SITE_OPEN_INN',[3,0,2],'supper'),('OPEN_INN_BED','SITE_OPEN_INN',[-3,3,2],'upper room; public stairs required'),
]
site_rows={s['id']:s for s in load('opening_build_sites')}
def world_candidate(site):
    row=site_rows[site]
    return [row['source_xyz'][axis]+row['candidate_local_offset_metres'][n] for n,axis in enumerate(['x','y','z'])]
escort_root=world_candidate('SITE_OPEN_ESCORT')
town_root=world_candidate('SITE_OPEN_TOWN')
bay_b=[round(town_root[n]+[-6,0,-7][n]-escort_root[n],2) for n in range(3)]
layout=[(i,s,bay_b if i=='OPEN_WAGON_BAY_B' else p,
         'safe bay B at trading-yard entrance' if i=='OPEN_WAGON_BAY_B' else role) for i,s,p,role in layout]
save('opening_local_blocking',[dict(id=i, site=s, local_xyz=p, role=role, transform_verified=False,
      rule='Godot X/Z ground plane, Y up, metres; resolve site root then survey floor height. Rotate a site consistently to the fitted path. Do not bury these objects at the coarse root Y.') for i,s,p,role in layout])

timeline=[(0,'warning','Low canopy pressure and creature calls; retain player control, no tree panorama.'),
          (4,'warn_A','Show two-metre debris A footprint; distinct audio plus non-color visual cue.'),
          (6,'hit_A','Single authoritative hit volume; begin debris-passes phase.'),
          (8,'warn_B','Show debris B footprint.'),(10,'hit_B','Single B hit volume.'),
          (12,'warn_C','Show debris C footprint.'),(14,'hit_C','Single C hit volume.'),
          (18,'await_shelter','No further damaging debris. Hold at this phase until player reaches shelter.'),
          (None,'final_hold','Four continuous seconds inside safe volume; final impact remains outside shelter and clear corridor.'),
          (None,'dawn','Commit shelter success once, fade <=1.5 s, then dawn camp recovery. No unplayed history explanation.')]
save('opening_clash_timeline',[dict(id='CLASH_EVENT_'+str(n+1).zfill(2),seconds=t,event=e,direction=v,
                                  status='authored_not_runtime_tested') for n,(t,e,v) in enumerate(timeline)])

assets=load('opening_build_assets')
for asset in assets:
    role=asset['id'].removeprefix('OPEN_ASSET_')
    if role in ('DRAGON','DEMON'):
        record=next(x for x in load('beta_model_intake') if x['role']==role)
        asset['candidate_source_file']=record['path']
        asset['candidate_source_sha256']=record['sha256']
        asset['editable_source_file']=str(Path(record['path']).with_suffix('.blend'))
        asset['assignment_status']='Exact current study located; copy to staging and finish required production work before runtime acceptance'
        asset['production_file']=None
    asset['opening_delivery_required']=True
save('opening_build_assets',assets)

deliveries=[
 ('FAMILY','Four selected-origin relatives with readable faces, idle/talk/turn/walk clips, subtitles and home markers. Reuse compatible existing race bodies; no need to sculpt 28 unique actors for one chosen origin.'),
 ('HOME','Maintained kitchen/home facade, garden gate, furniture, pack and keepsake props; collision on floors/roof/stairs, no dark ruined-city styling.'),
 ('FOREST','One approved-v02 trail/camp treatment with huge native foliage, dense upper and hanging canopy, sun openings, collision only on traversable obstacles and distant-tree concealment.'),
 ('CAMP','Camp hearth, supplied meal/cache, pack, structural shelter, debris warnings and three impacts; shelter roof actually occludes the scene hazard and path stays clear.'),
 ('DRAGON','Use current cyan dragon source and exact mockup. For this opening deliver one readable fly pass, wingbeat, clash recoil and exit; final later boss move set is a separate milestone. Preserve source topology work and avoid dummy root motion through player shelter.'),
 ('DEMON','Use current forward-horn mask source. Opening deliver approach/clash recoil and exit plus a readable horn-energy build/release if used by this shot plan; beam attaches to HornBeamOrigin and never becomes an extra player damage source beyond authored debris.'),
 ('BARTLE','Bartle idle/talk/walk, safe recurring native pack animal and damaged wagon. Separate wheel repair pose and animal calm/idle; ground-following wagon collision must not block the public path.'),
 ('SCAVENGER','One native Ruvashi body reused for A/B/C with idle, threat/lunge tell, lunge, recovery, hit, retreat and death. One hit event per lunge; warning is readable from gameplay camera.'),
 ('TOWN','Ketta, Elda, Dena using compatible bodies, giant local trees, wheel yard, active public bench and warm occupied inn with reachable upstairs bed; no later capital skyline.'),
 ('GRAVE','Three ordinary local memorials with safe spawn marker, rest interaction, clear return path and no implication the living family died.'),
 ('SOUND','Required minimum: subtle forest/home/town loops, lunge call, debris warning/impact, dragon/demon calls, wheel and footstep sounds. Subtitle all required dialogue; do not wait for voice recording to play the opening.'),
]
save('opening_asset_deliveries',[dict(id='DELIVERY_'+role, asset='OPEN_ASSET_'+role, brief=brief,
      output='Editable source, GLB/wrapper scene as appropriate, textures/materials, animation event table, collision/LOD report, in-game capture and measured frame-time result.',
      owner='Existing maker retains current model work; asset manager reserves other files; one build lead integrates.',
      status='build_requirement_not_delivered') for role,brief in deliveries])

tests=[
 ('Commit two different beats less than 60 seconds apart, terminate and restart','Both survive; the critical checkpoint is not discarded by the periodic autosave throttle.'),
 ('Keep opening a modal menu before Rest until evening','No clash starts behind the menu; closing it restores controls without held input.'),
 ('Remain outside shelter beyond the three debris passes','No infinite impacts or forced instant death. Final phase waits for entry; four-second hold resets only if player leaves.'),
 ('Reload during warning, debris and final shelter hold','Safe camp-ready warning restart, no mid-impact hitbox, duplicate item, heal exploit or restarted cooldown deadline.'),
 ('Spend or discard ordinary food before camp','One bound packed-meal cache resolves the meal without tradeable output, free repeated Cooking XP or progression block.'),
 ('Press Measured Blow repeatedly while auto-attack runs','One 1.5-second offensive cadence and one authoritative hit; no simultaneous legacy damage or repeated Resolve gain.'),
 ('Learn Shield Turn at level two before Iron Guard exists','Its own half-second guard window works; one counter maximum, cost/cooldown apply on commit and no attacker means no counter.'),
 ('Move from facing enemy to facing away during Iron Guard','Only actual frontal 120-degree direct hits receive 45% reduction; rear hits do not inherit it.'),
 ('Invest every available rank choice through opening level range','Point budget, rank effect, tooltip and runner agree; no free tree unlocks; newly earned signature guard can be rebound to slots 11/12.'),
 ('Reduce one scavenger to retreat threshold, then reload after escape','Objective member remains resolved; no corpse loot or kill XP for retreat; other unresolved members remain fightable.'),
 ('Claim each final quest equipment option with full bags','Exactly one eligible class-pool C/T1 item is eventually issued; no reset of original quest currency/XP receipt.'),
 ('Block wagon and stand in its last safe bay','Regroup does not overlap the player, teleport on camera or drag them into hazards; resume from last completed bay.'),
 ('Use grave Rest with active damage, then try it safely','Damage cancels the eight-second interaction; safe completion heals without fee, XP, buff or cooldown reset.'),
 ('End first inn night before optional town conversations','Brief toast path works; ordinary morning and next hook persist, no forced profession or unrelated fee.'),
 ('Start fresh campaign using an existing high-level custom character','Appearance retained; separate test profile starts at level one with selected starter gear; original save and roster remain unchanged.'),
 ('Use study creatures in the opening clash at game camera distance','Required motion, materials, force and cues are present; both manifestations remain non-targets and the broad tree reveal stays hidden.'),
 ('Open all existing HUD tabs and activate an unimplemented catalog action','Current data/requirements show honestly; unsupported actions report unavailable rather than fake XP, damage or inventory.'),
 ('Interrupt a reward write with a disposable-save disk failure','No durable acknowledgement or duplicated entitlement; visible failure and backup/retry preserve a coherent revision.'),
]
save('opening_closure_acceptance',[dict(id='OPEN_EXTRA_'+str(n+1).zfill(2),setup=a,expected=b,status='not_run',build_id=None,evidence=None) for n,(a,b) in enumerate(tests)])
save('opening_release_contract',dict(
    id='OPEN_RELEASE', milestone='first_playable_opening',
    advertised_scope=dict(class_id='CL01',origin='chosen existing origin',mode='solo until co-op independently passes',end='saved town morning after Dena first rest'),
    required_base_cases=[t['id'] for t in load('opening_build_acceptance')],
    required_closure_cases=['OPEN_EXTRA_'+str(n+1).zfill(2) for n in range(len(tests))],
    variant_policy='Record per-origin/per-class/per-mode results. Case OPEN_TEST02 requires the advertised origin cast; other origins remain explicitly untested until exercised. Do not mark its all-origin variant as passed from one origin.',
    conditional_case='OPEN_TEST24 requires passing mixed-progress co-op evidence for a co-op release; a solo candidate records not_applicable with the explicit solo-only reason, not passed.',
    pass_policy='Every applicable scenario within the advertised scope passes on the same identified build. Unsupported variants stay visibly untested. No blocking defects, save loss or required-action failure. Record evidence links, executable path, content revision, hardware and known issues.',
    runtime_status='not_run',build_id=None,evidence=None))
gates=load('build_readiness_gates')
for gate in gates:
    if gate['id']=='GATE_FIRST_PLAY':
        gate['requires']=['All applicable original opening cases and 18 closure cases passed for advertised scope',
                          'Per-origin/class/mode coverage and explicit solo-only exception for co-op case 24',
                          'Playable identified build, save/reload/recovery evidence and no blocking defects']
save('build_readiness_gates',gates)

closures=[]
for rule in rules:
    closures.append(dict(id='DESIGN_CLOSED_'+rule[0], scope='first_playable_opening',status='closed_design',
                         resolution=rule[2], runtime_status='implementation_and_test_required'))
for ident,resolution in [('DIALOGUE','Seven state responses per approved beat plus original dialogue; no knowledge leaks or dialogue-triggered rewards.'),
                         ('BLOCKING','Thirty local actor/prop/hazard marks plus the seven site roots and three graves; exact terrain fit is a builder measurement, not an unresolved story decision.'),
                         ('WARRIOR','Six opening-range action contracts define hit timing, cadence, costs, counter use, charge geometry and healing.'),
                         ('GEAR','Fourteen precise class/stage reward menus stay within imported starter definitions and preserve existing budgets.'),
                         ('MODEL_INTAKE','Exact current dragon/demon study GLBs and editable sources are identified with hashes; production completion remains assigned to the maker.'),
                         ('DELIVERY','Eleven minimum asset briefs, eighteen extra game cases, save schema and a concise build message are attached.')]:
    closures.append(dict(id='DESIGN_CLOSED_'+ident, scope='first_playable_opening',status='closed_design',resolution=resolution,runtime_status='implementation_and_test_required'))
save('opening_design_closures',closures)

# Link the late authoring pass into the existing canonical handoff without changing beats.
section(R/'44-Opening-Adventure-Build-Handoff.md','Final opening design decisions',
        'The [final opening specification](55-First-Playable-Design-Completion.md) resolves interrupted scenes, critical save durability, the shelter wait, wagon recovery, food fallback, exact Warrior behavior and reward menus. Its more specific contracts govern those edge cases. [The build card](56-First-Playable-Ready-to-Build.md) is the single entry for queueing. The original seventeen beats and twelve stage budgets remain unchanged.')
section(R/'45-First-Playable-Build-Queue.md','Final build entry',
        'Use [the finished build card](56-First-Playable-Ready-to-Build.md). The opening design decisions are closed in chapter 55; remaining terrain fitting, asset construction, integration and game tests are build tasks. No complete-campaign beta is implied.')
handoff=R/'44-Opening-Adventure-Build-Handoff.md'
text=handoff.read_text(encoding='utf-8')
text=text.replace('The clash gives six seconds of warning, then three debris passes over twelve seconds, followed by a four-second shelter beat.', 'The clash gives six seconds of warning, then three debris passes over twelve seconds. After the passes, it waits without further damaging debris for the player to reach shelter, then runs the four-second shelter beat.')
handoff.write_text(text,encoding='utf-8')

ledger=load('design_gap_ledger')
for row in ledger:
    if row['id'] in ('GAP06','GAP07','GAP08','GAP09','GAP11'):
        row['opening_design_status']='closed; chapter 55 supplies actionable contracts'
        row['opening_runtime_status']='unrun; implementation/production/terrain checks remain'
save('design_gap_ledger',ledger)
board=R/'Production-Board.html'
if board.is_file():
    text=board.read_text(encoding='utf-8')
    start=text.index('const D=')+len('const D=')
    end=text.index(';let view',start)
    payload=json.loads(text[start:end])
    payload['gaps']=ledger
    payload['gates']=load('build_readiness_gates')
    text=text[:start]+json.dumps(payload,ensure_ascii=False).replace('</','<\\/')+text[end:]
    board.write_text(text,encoding='utf-8')

def table(headers,rows):
    clean=lambda value:str(value).replace('|',' / ').replace('\n',' ')
    return '\n'.join(['| '+' | '.join(headers)+' |','| '+' | '.join('---' for _ in headers)+' |']+['| '+' | '.join(clean(x) for x in row)+' |' for row in rows])

body='''# First playable design completion

The approved homestead-to-inn adventure is ready for implementation handoff. This specification closes the opening's remaining behavioral decisions; surveyed terrain transforms, finished assets and passing gameplay results are construction and verification tasks. It does not claim the full campaign beta is ready.

Use the existing character appearance, installed world, approved forest v02 and current HUD. The user reviews a complete opening, then later adventures build on those playtest results. Nothing here replaces Bartle's later market animal escape, the optional quarry, the continuous waystation rescue or the level-forty investigation.

New timings and edge-case defaults are designer completions under the user's instruction to finish the details. Keep them tunable without changing story facts, item IDs or reward receipts.

## State and transactions

'''
body+='\n\n'.join('### '+n+'\n\n'+r for _,n,r in rules)
body+='\n\n## Beat completion and recovery\n\n'+table(['Beat','Validated completion','Persisted detail','Return or failure'],[(b['beat'],b['acceptance_guard'],b['persists'],b['failure_and_return']) for b in contracts])
body+='\n\n## Dialogue coverage\n\nThe original forty-three lines remain the performed exchanges. Each of seventeen beats now also has explicit offer, repeat, resume, decline, interruption, party-ahead and party-behind text in [the state table](data/opening_dialogue_states.csv). Brief acknowledgements do not reissue a reward or claim knowledge the actor lacks. Cargo/load/keepsake choices retain their original unique lines. An interruption stores branch and next undelivered line; player movement never permanently locks a required conversation.\n'
body+='\n## Warrior execution through the opening range\n\nThe first session certifies Warrior. Six authored level-one-to-ten actions cover all potentially accessible signatures/tree choices; the player only owns those actually unlocked or purchased. [The action table](data/opening_warrior_action_contracts.csv) preserves costs, ranks and existing class identity. Other class runners must pass independently before the build advertises them.\n\n'+table(['Ability','Required execution'],[(a['ability'],a['implementation']) for a in actions])
body+='\n\nAll offensive actions share the specified 1.5-second cadence; a zero individual cooldown does not mean unlimited attacks per frame. Attack rating uses the class-level table (12 + 4 per level after first), then actual gear/mitigation. Resolve is the actual Warrior resource, starts at zero and caps at one hundred. Do not reuse an old demonstration mana bar or add old animated-move damage to the new authoritative hit. Shield Turn deliberately works before Iron Guard is learned.\n'
body+='\n## Rewards and optional workshop\n\nQuest stage XP remains 774 for MQ01 and 2,044 for MQ02; currency remains 12,000 and 16,000 copper. Only the stage receipts grant these totals. With no optional XP, 2,818 class XP reaches level eight using the existing curve, making the level-eight tree choice available without promising level ten. The three ordinary enemies add their existing separate combat XP only when defeated. Fourteen exact reward menus restrict each stage/class choice to its imported, usable starter weapon/armor IDs at C rarity, tier one, equip level one.\n\nOptional cooking consumes one M_FISHING_01 and two M_FARMING_01 over eight seconds, producing two M_COOKING_01 and fifteen Cooking XP. Optional bench assembly consumes two M_WOODCUTTING_01 and one M_SMITHING_01 over eight seconds, producing one M_CRAFTING_01 and fifteen Crafting XP. Reserve inputs, return them on pre-commit cancel and make output/XP one transaction. The personal workbench stays Crafting nine and is a truthful preview. The bound camp meal fallback prevents a food shortage from blocking the story without becoming a farmable resource.\n'
body+='\n## Local staging and clash timing\n\n'+table(['Object','Site','Local XYZ metres','Purpose'],layout)
body+='\n\nThe campsite starts at its hearth. Shelter center is about 13.4 metres away, within the sixteen-metre requirement. Keep a three-metre-wide walkable corridor from hearth to shelter; all damaging footprints and the final visual impact stay outside it. Warning footprints are two metres across. No new authored damage is attached to decorative wing pressure or beams in this opening. The safe wagon bay and animal are excluded from hostile navigation, attack volumes and target eligibility, even if a simple radial leash would include them. Wagon leg A runs from the road bay to bay A; leg B ends at bay B at the trading-yard entrance, not at an isolated middle-of-road marker. Fit the two continuous paths to the actual ground, including their downhill grade, before accepting navigation.\n\n'+table(['Time from start','Event','Direction'],[(t if t is not None else 'conditional',e,v) for t,e,v in timeline])
body+='\n\nEach impact registers at most once per target, with the existing 0.75-second shared debris-hit interval. Death uses the local grave; the three-pass sequence cannot strike the grave. Pause/dawn/resume clear obsolete hitboxes and emitters. The four-second final hold begins only when the player has reached shelter after the passes, so slower movement never creates an impossible timeout.\n'
body+='\n## Asset delivery\n\n'+table(['Role','Minimum opening delivery'],deliveries)
body+='\n\nThe exact two study paths and source hashes are saved in [the asset table](data/opening_build_assets.json). They are intake candidates with editable sources, not rigged final exports. Copy to reserved staging and finish the required motion/material/effect work without modifying the maker\'s original. A labeled temporary actor can unblock an internal systems check; user-facing visual acceptance still requires the approved designs and representative forest treatment.\n'
body+='\n## Tests and first release\n\nExecute the applicable scenarios in the original twenty-four opening cases plus [eighteen closure cases](data/opening_closure_acceptance.csv). [The release contract](data/opening_release_contract.json) requires per-origin/class/mode coverage. The chosen origin must pass its family test; other origins remain explicitly untested rather than receiving a false all-origin pass. A solo-first candidate records co-op case 24 as not applicable with a solo-only reason, never passed. Co-op and the full beta need their own evidence. Record build ID, chosen character/class/origin, exported executable, save snapshot, input steps, observed result and blocking defects. Art preview and catalog checks cannot pass these game cases.\n\nFor an opening candidate, crashes, corrupt/lost saves, blocked required steps, wrong rewards, nonfunctional supported actions, invisible damage and unsafe graves are blockers. Optional voice recording and later-campaign art can be listed as omitted. Keep cosmetic polish separate from missing required creature motion, readable warnings, the approved forest treatment and the ending at an ordinary town morning.\n'
(R/'55-First-Playable-Design-Completion.md').write_text(body,encoding='utf-8')

card='''# First playable ready to build

Build the approved first adventure: family woodland homestead, departure, forest and camp, dragon/demon clash survival, dawn recovery, Bartle's wagon and three scavengers, cargo, two road legs, Old Crown Ford welcome and first night at Dena's inn. Finish at a saved ordinary town morning with MQ03 available.

## Read first

1. [Opening sequence and dialogue](44-Opening-Adventure-Build-Handoff.md).
2. [Final decisions and edge cases](55-First-Playable-Design-Completion.md), which governs the detailed behavior.
3. [Existing HUD bindings](40-Existing-HUD-Data-Bindings.md), [WoW targeting](39-WoW-Style-Targeting.md) and [recovery](43-Defeat-and-World-Progression.md).

All opening design decisions needed to begin are supplied. Fitting candidate transforms, constructing assets and implementing/testing those contracts are the build work. Preserve current character/model work, the original saves, existing HUD layout and installed tree/island geometry. Current dragon and demon source versions are located in data/opening_build_assets.json with hashes; coordinate their intake with the existing maker rather than rebuilding or overwriting them.

## Implementation order

1. Create a separate campaign test profile using the selected appearance. Add versioned campaign state and a critical atomic save path. Prove one quest fact, one reward and one real combat action survive restart. The existing sixty-second autosave throttle must not drop quest checkpoint saves.
2. Import the minimal item/recipe definitions, exact reward pools and integer-copper adapter. Implement Warrior opening actions through real combat authority and persistent click/Tab/Shift+Tab/focus targeting. Preserve 12 main +12 secondary slots; eliminate demonstration-only success for supported actions.
3. Fit the seven site roots, thirty local markers and three safe graves. Survey water, floors, stairs, body/camera clearance and sightlines. Keep World Tree concealed and the wagon bay safe. No region rings, terrain/tree relocation or compulsory profession/party/mount gate.
4. Implement the seventeen beat events, state-specific dialogue, supplied-food fallback, bounded clash impacts/shelter hold, persistent individual scavenger outcomes, cargo escrow, wagon regroup, welcome and inn rest. Preserve twelve reward receipts and their exact budgets.
5. Integrate the current approved creature designs with the minimum required opening motion, materials, effects/audio and native Ruvashi. Prove the forest look and warnings from the gameplay camera. Track production omissions honestly; no screenshot or attachment marker counts as an executed ability.
6. Export an identified candidate and run the original opening cases plus the closure cases. Deliver a complete home-to-inn playthrough with save/reload/death evidence and a short known-issues list. Certify chosen Warrior/origin first, then additional runners and co-op independently.

## What to report back

At the first integration checkpoint: edited file list, build/source revision, save schema migration, one persisted quest/reward/action result, and blockers. At the first-playable delivery: executable path, content revision, supported class/origin/mode, save location, case results and captures, frame-time/hardware notes and remaining issues. Stop to resolve actual scope/canon conflicts or destructive migrations; routine implementation choices within these contracts need no new design interview.

This is the ready-to-queue design handoff. It does not record a dispatch or certify an already playable beta. Full campaign design remains in the main package; full campaign integration is a later milestone.
'''
(R/'56-First-Playable-Ready-to-Build.md').write_text(card,encoding='utf-8')
(R/'First-Playable-Message-for-Build-Chat.txt').write_text(card,encoding='utf-8')

manifest_files=['44-Opening-Adventure-Build-Handoff.md','55-First-Playable-Design-Completion.md','56-First-Playable-Ready-to-Build.md',
 'First-Playable-Message-for-Build-Chat.txt']+[f'data/{n}.json' for n in ['opening_event_contracts','opening_dialogue_states','opening_system_contracts','opening_warrior_action_contracts','opening_reward_pools','opening_local_blocking','opening_clash_timeline','opening_asset_deliveries','opening_closure_acceptance','opening_design_closures','opening_build_assets','opening_build_beats','opening_build_rewards','opening_build_acceptance','opening_content_subset','opening_build_encounters','opening_release_contract']]
manifest=[dict(id='HANDOFF_FILE_'+str(n+1).zfill(2),path=p,sha256=hashlib.sha256((R/p).read_bytes()).hexdigest(),bytes=(R/p).stat().st_size) for n,p in enumerate(manifest_files)]
save('opening_handoff_manifest',manifest)
print(json.dumps(dict(design_closures=len(closures),event_contracts=len(contracts),dialogue_states=len(dialogue),warrior_actions=len(actions),reward_pools=len(pools),local_marks=len(layout),extra_game_cases=len(tests),handoff_files=len(manifest),runtime_tested=False)))
