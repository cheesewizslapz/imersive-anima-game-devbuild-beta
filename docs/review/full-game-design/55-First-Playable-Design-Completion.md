# First playable design completion

The approved homestead-to-inn adventure is ready for implementation handoff. This specification closes the opening's remaining behavioral decisions; surveyed terrain transforms, finished assets and passing gameplay results are construction and verification tasks. It does not claim the full campaign beta is ready.

Use the existing character appearance, installed world, approved forest v02 and current HUD. The user reviews a complete opening, then later adventures build on those playtest results. Nothing here replaces Bartle's later market animal escape, the optional quarry, the continuous waystation rescue or the level-forty investigation.

New timings and edge-case defaults are designer completions under the user's instruction to finish the details. Keep them tunable without changing story facts, item IDs or reward receipts.

## State and transactions

### Critical checkpoints

Add a campaign checkpoint write route using SaveManager save_slot/atomic SafeFile handling. autosave_soon currently drops requests inside its 60-second minimum gap; it cannot be the durability guarantee. Serialize campaign, inventory, economy, rewards and cooldown state at one revision. A successful acknowledgement follows durable write; failed writes remain visibly pending and retry without repeated grants.

### Atomic command result

Key each command by character UID, campaign run UUID and request UUID, with expected revision. Validate then stage the complete snapshot; commit it atomically before publishing completion. Duplicate requests return their stored result; stale unrelated requests are rejected with refresh. Unclaimed gear is an entitlement, not a lost output.

### Fresh campaign without destroying character

Clone the selected character appearance and identity into a separate named campaign test profile with level 1, zero class XP/copper and level-one general skills. Preserve the original roster/save/gear unchanged. Never import the old high-level loadout into opening balance or overwrite it. Resume campaign does not reset these fields. If an older character lacks an origin identifier, choose that origin once through the existing character setup rather than guessing Human or changing the body.

### Versioned save fields

Use quests.campaign with schema_version=1, run_id, character_uid, world_instance_id, revision, content_revision, active_beat, flags, choices, dialogue_cursors, encounter, cargo, wagon, receipts, pending_rewards, time_segment, cooldown_ready_utc_ms, recovery and checkpoint_site. Pair it with matching-revision inventory/economy/player sections. Refuse a mixed revision; offer the verified backup.

### Cooldown and scene clocks

Persist long cooldown deadlines in authoritative UTC milliseconds and convert to a local monotonic clock after loading. Offline time counts toward cooldown completion; client clock changes do not alter host deadlines. Scene elapsed time pauses while its owning solo scene is paused; an online world is not paused by one player menu. Clear transient attack timers before recreating an attempt.

### Safe scene resume

Home/town exchanges resume their next undelivered line. Reload during clash restarts its warning from a safe camp-ready checkpoint with health, retained possessions and original cooldown deadlines; it never restores a mid-impact hitbox. Completed clash reloads at dawn. Camera/menu state is reconstructed and never persisted as locked input.

### Safe optional recovery

Respawn at the nearest safe eligible grave with 25% health. An optional eight-second uninterrupted Rest interaction heals to full, costs nothing and stops if damage/combat begins. It grants no XP, resource bonus, buff or cooldown reset. The return route remains available without resting.

### Menus and threat

Before the clash, menus defer its start. During the active solo clash/combat, the pause menu freezes local simulation; bags and target panels do not grant immunity. Online, opening a menu does not stop threats; shelter and safe bays remain available. Focus loss must not leave held attack/guard input stuck.

### Roadside loot and retries

Only an individually defeated scavenger awards its ordinary material/drop roll and existing level-three combat XP entitlement once per campaign individual. Retreated members resolve the objective without corpse loot or kill XP. Reset unresolved actors only; no new attempt ID reissues an already committed individual reward.

### Personal progress in a shared world

Keep one encounter authority per session and personal quest eligibility per character. Only opted-in eligible characters present at the objective earn its credit; helpers ahead receive no duplicate story reward. Cargo and keepsakes are personal. Late join reconstructs resolved actors and stage visibility. Host departure checkpoints and returns guests safely; no independent client writes to the authoritative economy. Solo release is labelled solo until this path passes.

### Existing HUD bindings

Preserve Layout A, 12 main +12 secondary slots, four stances and six companion commands. Commands target real owned abilities/items; disabled slots show level/point/resource/range/cooldown reasons. Health, class XP, quest flags, bags, focus and target frames read authority projections. Catalog tabs remain available; unimplemented actions must be visibly unavailable, never fake a successful effect.

### First playable release scope

Current chosen Warrior and selected origin receive the first certification; all seven origin casts and seven starter definitions remain authored. Warrior abilities available through level 10 and the optional two recipes are the executable minimum. No mount, hunt, housing, guild, PvP or endgame completion is required to finish home-to-inn. These remain in the full design and are not advertised as tested here.

## Beat completion and recovery

| Beat | Validated completion | Persisted detail | Return or failure |
| --- | --- | --- | --- |
| OPEN01 | breakfast conversation reaches its farewell or Ready to pack is selected | dialogue_branch=breakfast / brief | Standing up closes the exchange and retains its cursor; no reward is attached. |
| OPEN02 | OPEN_PACK interaction and one selected loadout can be committed or placed in pending kit escrow | starter_receipt=character:run:starter; selected_class_id | Do not merge old roster inventory into the fresh campaign. Reopen the same pending kit instead of granting another. |
| OPEN03 | keepsake enum is letter, tool, token or none | keepsake_choice; keepsake_instance_id or null | Dismissal is not none. Keep the choice prompt until the player explicitly chooses or declines. Keepsakes use personal quest storage if ordinary bags are full. |
| OPEN04 | brief or full goodbye resolved and player crosses OPEN_HOME_GATE toward the trail | farewell_seen; home_departed | Crossing early offers Ready to leave? with a short farewell; packing and keepsake choice must finish first. Returning later never revokes departure. |
| OPEN05 | both OPEN_CAMP_WATER and OPEN_CAMP_SHELTER inspected, in either order | camp_water_known; camp_shelter_known | Each inspection persists immediately. A trail-side shelter marker indicates the actual sheltered camp route; it is not the later damage-proof volume. |
| OPEN06 | one supplied meal is consumed, cooking output is eaten, or the non-transferable packed-meal cache is used | meal_route=supplied / cooked / cache; meal_receipt | If ordinary food was lost or eaten early, the camp cache resolves this one meal once, with no item output, sale value, extra XP or repeatable buff. Optional hunting never gates progress. |
| OPEN07 | prepared camp and player explicitly confirms Rest until evening while controls are available | evening_confirmed; time_segment=evening | Do not start the warning behind menus or during an unresolved transaction. No real-time wait for sunset. |
| OPEN08 | three debris passes finish and player remains inside OPEN_CLASH_SAFE for the final uninterrupted four seconds | clash_phase; attempt_id; final_shelter_hold | After the three passes, wait for shelter without spawning more debris. Leaving during the last hold resets that four-second hold only. Death restarts this encounter at warning after explicit camp interaction. |
| OPEN09 | damaged camp inspected and owned pack prop acknowledged | dawn_inspected; pack_recovered; time_segment=dawn | No second inventory grant. Any pending MQ01 gear remains claimable. Daylight transition can be skipped without skipping the recovery interaction. |
| OPEN10 | Bartle offer explicitly accepted within range in the safe wagon bay | bartle_offer_accepted | Refusal closes the conversation; no chase starts until acceptance. Bartle and animal cannot be killed or captured. |
| OPEN11 | A, B and C each have a committed defeated or retreated outcome | scavenger_resolutions[A,B,C]; encounter_attempt | Defeated or retreated members stay resolved across death/reload. Retreat requires health <=20%, successful travel to its escape boundary and no immediate reaggro. Only defeated members yield ordinary combat loot/XP, once each. |
| OPEN12 | A, B and C cargo IDs are in personal quest escrow | cargo_ids[A,B,C] | Before this beat props can be inspected but not removed. Duplicate interaction returns the prior result. Never spawn cargo as sellable bags or shared exclusive pickups. |
| OPEN13 | load choice is lamps, food or fittings and all three cargo entries exist | load_order; cargo_state=loaded | All loads are marked aboard atomically. Consume neither ordinary food nor materials. Cancel keeps the prompt open without choosing for the player. |
| OPEN14 | player and wagon reach bay A then bay B, with stable leg flags | wagon_leg=0 / 1 / 2; safe_bay_id | Follow at 2.2 m/s; wait if player is more than 18 m ahead or behind. If blocked for 8 s, show Regroup wagon; reposition to the last reached safe bay only while off camera, out of combat and not occupied. |
| OPEN15 | player enters trading-yard arrival volume after wagon leg B | ford_arrived; arrival_cursor | First three seconds emphasize local canopy with player camera control; market layer fades in over the next four. No giant World Tree skyline or late-capital exposition. |
| OPEN16 | Ketta wheel exchange and brief or full Elda road response resolved | ketta_met; road_report=brief / full; inn_invitation_received | Bench and traveler talk optional. Ketta keeps inspecting the wagon if player walks away. No personal skill, faction or fee check on the inn invitation. |
| OPEN17 | supper or short toast acknowledgement completed, then bed explicitly used | toast_seen; first_inn_rest; opening_slice_complete; time_segment=town_morning | Bed first offers the brief acknowledgement and then rest. Rest restores health and normal class resources but never resets cooldown deadlines or replays rewards. MQ03 is offered on morning, not automatically accepted or completed. |

## Dialogue coverage

The original forty-three lines remain the performed exchanges. Each of seventeen beats now also has explicit offer, repeat, resume, decline, interruption, party-ahead and party-behind text in [the state table](data/opening_dialogue_states.csv). Brief acknowledgements do not reissue a reward or claim knowledge the actor lacks. Cargo/load/keepsake choices retain their original unique lines. An interruption stores branch and next undelivered line; player movement never permanently locks a required conversation.

## Warrior execution through the opening range

The first session certifies Warrior. Six authored level-one-to-ten actions cover all potentially accessible signatures/tree choices; the player only owns those actually unlocked or purchased. [The action table](data/opening_warrior_action_contracts.csv) preserves costs, ranks and existing class identity. Other class runners must pass independently before the build advertises them.

| Ability | Required execution |
| --- | --- |
| CL01_A01 | Single-target hit at 0.22 s, 0.65 s total motion, coefficient 1.0; successful hit gains 12 Resolve once. Auto-attack repeats this ability through the same 1.5 s cadence, never alongside a second legacy light-hit event. |
| CL01_A02 | Immediate self guard for 3 s; frontal 120-degree cone reduces direct damage by 45%. Cost 20 Resolve once; cooldown 12 s. This is a reduction, not complete immunity or a second overlapping shield. |
| CL01_A03 | At level 10, charge a visible selected hostile within 12 m along a swept unobstructed path, speed 12 m/s, stop 1.5 m from target or earlier collision. One coefficient-1.3 hit on contact and 0.5 s ordinary-enemy stagger; boss immune to displacement. Cost 20, cooldown 14 s. No hit through terrain or extra hits from each travel frame. |
| CL01_A08 | After learning the level-two node, activate a 0.5 s frontal guard window, independently of the level-five Iron Guard unlock. Cost 10, cooldown 8 s on commit. First eligible frontal melee hit is blocked and countered once at coefficient 0.8 if attacker remains within 3 m and visible. No eligible hit means no counter; never prime repeatedly until success. |
| CL01_A09 | After learning the level-four node, commit a 120-degree frontal sweep within 3 m at 0.35 s, 0.9 s motion, maximum five distinct enemies. Coefficient 1.1 each; cost 15, cooldown 8 s. Candidate set frozen at hit validation, not at target selection; do not damage through cover. |
| CL01_A10 | After learning the level-eight node, commit one self-centered 8 m healing pulse at 0.3 s for coefficient 0.8 of current attack rating. Self plus up to four eligible allies/active companions chosen by lowest health percentage then stable ID. Cost 20, cooldown 20 s; cannot revive, overheal into a shield or heal hostile units. |

All offensive actions share the specified 1.5-second cadence; a zero individual cooldown does not mean unlimited attacks per frame. Attack rating uses the class-level table (12 + 4 per level after first), then actual gear/mitigation. Resolve is the actual Warrior resource, starts at zero and caps at one hundred. Do not reuse an old demonstration mana bar or add old animated-move damage to the new authoritative hit. Shield Turn deliberately works before Iron Guard is learned.

## Rewards and optional workshop

Quest stage XP remains 774 for MQ01 and 2,044 for MQ02; currency remains 12,000 and 16,000 copper. Only the stage receipts grant these totals. With no optional XP, 2,818 class XP reaches level eight using the existing curve, making the level-eight tree choice available without promising level ten. The three ordinary enemies add their existing separate combat XP only when defeated. Fourteen exact reward menus restrict each stage/class choice to its imported, usable starter weapon/armor IDs at C rarity, tier one, equip level one.

Optional cooking consumes one M_FISHING_01 and two M_FARMING_01 over eight seconds, producing two M_COOKING_01 and fifteen Cooking XP. Optional bench assembly consumes two M_WOODCUTTING_01 and one M_SMITHING_01 over eight seconds, producing one M_CRAFTING_01 and fifteen Crafting XP. Reserve inputs, return them on pre-commit cancel and make output/XP one transaction. The personal workbench stays Crafting nine and is a truthful preview. The bound camp meal fallback prevents a food shortage from blocking the story without becoming a farmable resource.

## Local staging and clash timing

| Object | Site | Local XYZ metres | Purpose |
| --- | --- | --- | --- |
| OPEN_PACK | SITE_OPEN_HOME | [2, 0, 1] | pack |
| OPEN_KEEPSAKE_SHELF | SITE_OPEN_HOME | [-2, 0, 1] | shelf |
| OPEN_HOME_TABLE | SITE_OPEN_HOME | [0, 0, -2] | family table |
| OPEN_HOME_GATE | SITE_OPEN_HOME | [0, 0, 8] | gate |
| OPEN_CAMP_WATER | SITE_OPEN_TRAIL | [-4, 0, 0] | water inspection |
| OPEN_CAMP_SHELTER | SITE_OPEN_TRAIL | [4, 0, 0] | shelter route marker |
| OPEN_CAMP_FIRE | SITE_OPEN_CAMP | [0, 0, 0] | hearth |
| OPEN_CAMP_SUPPLIES | SITE_OPEN_CAMP | [-2, 0, 1] | pack/cache |
| OPEN_CLASH_SAFE | SITE_OPEN_CAMP | [12, 0, -6] | roofed shelter; interior safe box 4 by 3 by 4 m |
| OPEN_DEBRIS_A | SITE_OPEN_CAMP | [-9, 0, -3] | impact one |
| OPEN_DEBRIS_B | SITE_OPEN_CAMP | [4, 0, 10] | impact two |
| OPEN_DEBRIS_C | SITE_OPEN_CAMP | [-4, 0, 13] | impact three |
| OPEN_FINAL_IMPACT | SITE_OPEN_CAMP | [-12, 0, 16] | visual final impact outside route |
| OPEN_WAGON | SITE_OPEN_ROAD | [-9, 0, -8] | wagon bay |
| OPEN_BARTLE | SITE_OPEN_ROAD | [-8, 0, -7] | Bartle |
| OPEN_PACK_ANIMAL | SITE_OPEN_ROAD | [-12, 0, -8] | safe animal |
| OPEN_SCAVENGER_A | SITE_OPEN_ROAD | [8, 0, 4] | first enemy |
| OPEN_SCAVENGER_B | SITE_OPEN_ROAD | [11, 0, 1] | second wave |
| OPEN_SCAVENGER_C | SITE_OPEN_ROAD | [10, 0, 8] | second wave |
| OPEN_CARGO_A | SITE_OPEN_ROAD | [2, 0, 0] | lamps |
| OPEN_CARGO_B | SITE_OPEN_ROAD | [5, 0, -2] | food |
| OPEN_CARGO_C | SITE_OPEN_ROAD | [6, 0, 3] | fittings |
| OPEN_WAGON_BAY_A | SITE_OPEN_ESCORT | [-12, 0, -8] | safe road bay A |
| OPEN_WAGON_BAY_B | SITE_OPEN_ESCORT | [95, -24.87, 64] | safe bay B at trading-yard entrance |
| OPEN_KETTA | SITE_OPEN_TOWN | [-3, 0, 2] | wheel inspection |
| OPEN_ELDA | SITE_OPEN_TOWN | [4, 0, 3] | road report |
| OPEN_PUBLIC_BENCH | SITE_OPEN_TOWN | [7, 0, -3] | public bench |
| OPEN_DENA | SITE_OPEN_INN | [0, 0, 0] | innkeeper |
| OPEN_INN_TABLE | SITE_OPEN_INN | [3, 0, 2] | supper |
| OPEN_INN_BED | SITE_OPEN_INN | [-3, 3, 2] | upper room; public stairs required |

The campsite starts at its hearth. Shelter center is about 13.4 metres away, within the sixteen-metre requirement. Keep a three-metre-wide walkable corridor from hearth to shelter; all damaging footprints and the final visual impact stay outside it. Warning footprints are two metres across. No new authored damage is attached to decorative wing pressure or beams in this opening. The safe wagon bay and animal are excluded from hostile navigation, attack volumes and target eligibility, even if a simple radial leash would include them. Wagon leg A runs from the road bay to bay A; leg B ends at bay B at the trading-yard entrance, not at an isolated middle-of-road marker. Fit the two continuous paths to the actual ground, including their downhill grade, before accepting navigation.

| Time from start | Event | Direction |
| --- | --- | --- |
| 0 | warning | Low canopy pressure and creature calls; retain player control, no tree panorama. |
| 4 | warn_A | Show two-metre debris A footprint; distinct audio plus non-color visual cue. |
| 6 | hit_A | Single authoritative hit volume; begin debris-passes phase. |
| 8 | warn_B | Show debris B footprint. |
| 10 | hit_B | Single B hit volume. |
| 12 | warn_C | Show debris C footprint. |
| 14 | hit_C | Single C hit volume. |
| 18 | await_shelter | No further damaging debris. Hold at this phase until player reaches shelter. |
| conditional | final_hold | Four continuous seconds inside safe volume; final impact remains outside shelter and clear corridor. |
| conditional | dawn | Commit shelter success once, fade <=1.5 s, then dawn camp recovery. No unplayed history explanation. |

Each impact registers at most once per target, with the existing 0.75-second shared debris-hit interval. Death uses the local grave; the three-pass sequence cannot strike the grave. Pause/dawn/resume clear obsolete hitboxes and emitters. The four-second final hold begins only when the player has reached shelter after the passes, so slower movement never creates an impossible timeout.

## Asset delivery

| Role | Minimum opening delivery |
| --- | --- |
| FAMILY | Four selected-origin relatives with readable faces, idle/talk/turn/walk clips, subtitles and home markers. Reuse compatible existing race bodies; no need to sculpt 28 unique actors for one chosen origin. |
| HOME | Maintained kitchen/home facade, garden gate, furniture, pack and keepsake props; collision on floors/roof/stairs, no dark ruined-city styling. |
| FOREST | One approved-v02 trail/camp treatment with huge native foliage, dense upper and hanging canopy, sun openings, collision only on traversable obstacles and distant-tree concealment. |
| CAMP | Camp hearth, supplied meal/cache, pack, structural shelter, debris warnings and three impacts; shelter roof actually occludes the scene hazard and path stays clear. |
| DRAGON | Use current cyan dragon source and exact mockup. For this opening deliver one readable fly pass, wingbeat, clash recoil and exit; final later boss move set is a separate milestone. Preserve source topology work and avoid dummy root motion through player shelter. |
| DEMON | Use current forward-horn mask source. Opening deliver approach/clash recoil and exit plus a readable horn-energy build/release if used by this shot plan; beam attaches to HornBeamOrigin and never becomes an extra player damage source beyond authored debris. |
| BARTLE | Bartle idle/talk/walk, safe recurring native pack animal and damaged wagon. Separate wheel repair pose and animal calm/idle; ground-following wagon collision must not block the public path. |
| SCAVENGER | One native Ruvashi body reused for A/B/C with idle, threat/lunge tell, lunge, recovery, hit, retreat and death. One hit event per lunge; warning is readable from gameplay camera. |
| TOWN | Ketta, Elda, Dena using compatible bodies, giant local trees, wheel yard, active public bench and warm occupied inn with reachable upstairs bed; no later capital skyline. |
| GRAVE | Three ordinary local memorials with safe spawn marker, rest interaction, clear return path and no implication the living family died. |
| SOUND | Required minimum: subtle forest/home/town loops, lunge call, debris warning/impact, dragon/demon calls, wheel and footstep sounds. Subtitle all required dialogue; do not wait for voice recording to play the opening. |

The exact two study paths and source hashes are saved in [the asset table](data/opening_build_assets.json). They are intake candidates with editable sources, not rigged final exports. Copy to reserved staging and finish the required motion/material/effect work without modifying the maker's original. A labeled temporary actor can unblock an internal systems check; user-facing visual acceptance still requires the approved designs and representative forest treatment.

## Tests and first release

Execute the applicable scenarios in the original twenty-four opening cases plus [eighteen closure cases](data/opening_closure_acceptance.csv). [The release contract](data/opening_release_contract.json) requires per-origin/class/mode coverage. The chosen origin must pass its family test; other origins remain explicitly untested rather than receiving a false all-origin pass. A solo-first candidate records co-op case 24 as not applicable with a solo-only reason, never passed. Co-op and the full beta need their own evidence. Record build ID, chosen character/class/origin, exported executable, save snapshot, input steps, observed result and blocking defects. Art preview and catalog checks cannot pass these game cases.

For an opening candidate, crashes, corrupt/lost saves, blocked required steps, wrong rewards, nonfunctional supported actions, invisible damage and unsafe graves are blockers. Optional voice recording and later-campaign art can be listed as omitted. Keep cosmetic polish separate from missing required creature motion, readable warnings, the approved forest treatment and the ending at an ordinary town morning.

<!-- CONSOLIDATION_V1_START -->
## Current catalog revision

[Chapter 57](57-Consolidated-World-and-Production-Design.md) governs the October 18 resource, recipe, dungeon, regional-life and recovery additions. Earlier counts and authoring-queue statements are historical where those catalogs supersede them. Gameplay acceptance remains separate and unchanged.
<!-- CONSOLIDATION_V1_END -->
