"""Read-only live-source audit; writes only the design package. Never runs game tests."""
from pathlib import Path
import json, hashlib, struct, csv
from datetime import datetime, timezone

R = Path(__file__).parent
D = R / 'data'
ASSETS = Path('C:/LocalStudio/Assets/original/reference_builds/2026-10-17')
NOW = datetime.now(timezone.utc).isoformat()

def load(name):
    return json.loads((D / (name + '.json')).read_text(encoding='utf-8'))

def sha(path):
    return hashlib.sha256(path.read_bytes()).hexdigest()

def save(name, rows):
    (D / (name + '.json')).write_text(json.dumps(rows, indent=2), encoding='utf-8')
    if isinstance(rows, list) and rows:
        columns = list(dict.fromkeys(k for row in rows for k in row))
        with (D / (name + '.csv')).open('w', encoding='utf-8', newline='') as stream:
            writer = csv.DictWriter(stream, fieldnames=columns)
            writer.writeheader()
            for row in rows:
                writer.writerow({k: json.dumps(v) if isinstance(v, (dict, list)) else v for k, v in row.items()})

sources = []
for old in load('opening_build_sources'):
    path = Path(old['path'])
    current = sha(path) if path.is_file() else None
    same = current == old['sha256']
    sources.append(dict(id='BETA_' + old['id'], path=str(path), checked_utc=NOW,
                        prior_sha256=old['sha256'], current_sha256=current,
                        comparison='unchanged' if same else 'changed_requires_reinspection',
                        prior_finding=old['finding'],
                        finding_status='Still applicable to this inspected file' if same else 'Do not reuse prior conclusion without reinspection',
                        evidence_kind='File comparison, not execution or a whole-project absence proof'))
save('beta_source_audit', sources)

model_status = ASSETS / 'BUILD_STATUS.md'
model_records = []
for ident, folder in [('DRAGON', 'cyan_bone_dragon/wing_repair_study'), ('DEMON', 'horned_hollow/forward_horns_study')]:
    directory = ASSETS / 'multiview' / folder
    for path in sorted(directory.glob('*.glb')):
        raw = path.read_bytes()
        assert raw[:4] == b'glTF' and struct.unpack_from('<I', raw, 4)[0] == 2
        length, kind = struct.unpack_from('<II', raw, 12)
        assert kind == 0x4e4f534a
        doc = json.loads(raw[20:20 + length])
        model_records.append(dict(id='BETA_MODEL_' + ident + '_' + str(len(model_records) + 1),
                                  role=ident, path=str(path), sha256=hashlib.sha256(raw).hexdigest(),
                                  checked_utc=NOW, mesh_count=len(doc.get('meshes', [])),
                                  skin_count=len(doc.get('skins', [])), animation_count=len(doc.get('animations', [])),
                                  user_feedback='User says the new dragon and demon look amazing and are powerful',
                                  runtime_status='Not certified; visual praise does not establish gameplay acceptance'))
save('beta_model_intake', model_records)

def blocker(ident, name, owner, milestone, evidence, close):
    return dict(id=ident, name=name, owner_role=owner, blocks=milestone, status='open',
                evidence=evidence, close_when=close, build_id=None, runtime_evidence=None)

blockers = [
    blocker('BETA01', 'Campaign save and reward persistence', 'ROLE_LEAD', 'first_playable',
            'OPEN_SOURCE_01 is freshly compared; quests were empty and no campaign restore was registered at inspection.',
            'Versioned quest/checkpoint and reward receipts survive restart, duplicate interactions and migration of a copied existing save; no starter kit or reward duplication.'),
    blocker('BETA02', 'Existing HUD and WoW targeting execute real actions', 'ROLE_LEAD', 'first_playable',
            'OPEN_SOURCE_05/06 show ten-slot bridge and demonstration actions; design requires twelve main and twelve secondary slots.',
            'Supported bound slots execute authoritative learned abilities; click/Tab/Shift+Tab/focus use live actors, range/LOS/death checks and real cooldown, health and XP state. Preserve the installed layout.'),
    blocker('BETA03', 'Items, crafting and money commit reliably', 'ROLE_LEAD', 'first_playable',
            'The real inventory catalog differs from HUD projections; add can fail and the currency needs an explicit compatible adapter.',
            'Opening IDs load; full bags cannot lose rewards or block quest cargo; bench sample, sale and reward receipt commit once; currency migration preserves the original save.'),
    blocker('BETA04', 'Approved gravesite recovery', 'ROLE_LEAD', 'first_playable',
            'OPEN_SOURCE_08 still matches the full-health waypoint inspection.',
            'Death physically places the character at a reachable safe grave at 25% health, preserves possessions, clears active advantages and preserves original cooldown deadlines through restart.'),
    blocker('BETA05', 'Opening route, actors and cameras fit the actual map', 'ROLE_LEAD', 'first_playable',
            'Atlas placements and shelter/grave positions are candidate design transforms, not collision surveys.',
            'Walk home to inn with current character and companions; verify terrain, doors, shelter, graves, wagon, camera and no early World Tree reveal; no required flight, profession or party.'),
    blocker('BETA06', 'Dragon and demon production intake', 'ROLE_ASSETS', 'first_playable',
            'Current model journal calls them unrigged and not installed; demon beam VFX still to build. GLB structure is separately recorded in beta_model_intake.',
            'Assign current approved source versions; prove required clash animation, materials, effects, audio, collision separation and performance in the game. A static mesh preview is insufficient.'),
    blocker('BETA07', 'Complete opening acceptance run', 'ROLE_QA', 'first_playable',
            '24 opening game cases are recorded separately from design/browser checks.',
            'All 24 cases have a named build, result and reproducible evidence; complete home-to-inn playthrough and restart with no crash, lost progress, duplicate grant or soft lock.'),
    blocker('BETA08', 'Complete campaign and all progression paths', 'ROLE_LEAD', 'full_campaign_beta',
            'GATE_CAMPAIGN remains not_run; catalog level rows do not demonstrate playable progression.',
            'Every main arc and approved ending plays solo; all seven classes and seventeen skills have reachable 1-100 progression, valid unlocks and usable recipes; mounts, factions, companions and ownership function.'),
    blocker('BETA09', 'Whole-world travel and settlement safety', 'ROLE_LEAD', 'full_campaign_beta',
            'Lake depths, ridge defenses, city interiors, island access and final joins have unrun spatial checks.',
            'Survey surface/water/interior routes, grave access, public island travel and companion recovery; confirm safe homes outside dragon damage and valid returns from both lake cities.'),
    blocker('BETA10', 'Co-op and social transaction tests', 'ROLE_QA', 'full_campaign_beta',
            'Party progress, reconnect, ownership and trade contracts exist but no current beta result is recorded here.',
            'Supported multiplayer build passes mixed quest progress, host/guest restart, loot eligibility, trade atomicity, guild permissions, two-companion behavior and PvP item-count rules; no content requires grouping.'),
    blocker('BETA11', 'Measured challenge and packaged-build reliability', 'ROLE_QA', 'full_campaign_beta',
            'Prices, XP, cooldowns and attack values are tuning starts; no release performance report or campaign playthrough is present in this audit.',
            'Record hardware, frame times, memory, load/save/reconnect and long-session results on an identified export; test solo class viability, defeat recovery, economy pace and powerful but fair bosses; no blocking defects.'),
    blocker('BETA12', 'State-aware dialogue and final encounter staging', 'ROLE_REVIEW', 'full_campaign_beta',
            'Completion audit retains rare branches, interruption handling and exact spawn/camera/animation staging.',
            'Every required scene handles first/repeat/interruption/resume/party states without knowledge leaks or reward duplication; essential dialogue and all required encounter events are authored and played through. Optional polish omissions are listed.'),
]
save('beta_blockers', blockers)

power = [
    ('POWER01', 'Preserve the supplied designs and the latest forward demon horns; inspect both in actual gameplay lighting and at gameplay distance.'),
    ('POWER02', 'Convey scale through body motion, wing pressure, sound, ground reaction and selective environmental damage. Do not substitute glare or constant camera shake for force; reduced-motion settings preserve the warning.'),
    ('POWER03', 'The opening clash is survival, not an early boss kill: both manifestations remain non-targets, with the existing 6/12/4-second phases, ten-percent debris damage and a reachable shelter.'),
    ('POWER04', 'Demon horn beam visuals originate at the named model attachment points. Telegraph, active sweep, damage volume and recovery must agree, including interrupted casts and skipped/reloaded scenes.'),
    ('POWER05', 'An authoritative attack instance controls damage. Define tick interval and target hit limits; duplicate visual emitters, both horn markers or extra colliders must not multiply damage accidentally.'),
    ('POWER06', 'Later fights test class knowledge, movement, interrupts, preparation and recovery with a viable solo route. No profession shortcut, rare side drop, companion, flight unlock or long cooldown is mandatory.'),
    ('POWER07', 'Dragonite homes and public paths are outside actual dragon attack/flight volumes. Height and a drawn exclusion circle alone do not certify safety.'),
    ('POWER08', 'Later soul operations reduce Chaos Hold and interrupt the curse; ordinary damage cannot accidentally kill a soul half or award a trophy corpse. Salarn reunites alive and permanent peoples remain.'),
    ('POWER09', 'Death or reload cannot leave an invisible beam, repeat damage timer, hostile attack at a grave, duplicated reward or incorrectly restarted long cooldown.'),
    ('POWER10', 'Prove attacks, warning visibility, audio and effects in motion on an identified build; capture worst-case frame times. Models having attachment markers is not completion of the associated ability.'),
]
save('divine_power_acceptance', [dict(id=i, requirement=r, status='not_run', build_id=None, evidence=None) for i, r in power])

tests = load('opening_build_acceptance')
unrun = [t['id'] for t in tests if t.get('status') != 'passed' or not t.get('build_id') or not t.get('evidence')]
snapshot = dict(checked_utc=NOW, verdict='NOT_READY_FOR_BETA',
                design_handoff='Prepared for user review and queueing; remaining details explicit',
                first_playable='Blocked pending integration and evidence', full_campaign_beta='Not certified',
                unchanged_inspected_sources=sum(s['comparison']=='unchanged' for s in sources),
                inspected_sources=len(sources), opening_cases_without_passing_evidence=unrun,
                open_blocker_ids=[b['id'] for b in blockers],
                asset_journal=dict(path=str(model_status), sha256=sha(model_status) if model_status.is_file() else None),
                runtime_tests_run_by_this_audit=False, game_files_written=False,
                builder_dispatched=False, scope='Fresh source and recorded-evidence audit, not execution of the game')
save('beta_readiness_snapshot', snapshot)

rows = '\n'.join('| {id} | {name} | {blocks} | {owner_role} | Open |'.format(**b) for b in blockers)
details = '\n\n'.join('### ' + b['id'] + ': ' + b['name'] + '\n\n' + b['evidence'] + '\n\n**Pass condition:** ' + b['close_when'] for b in blockers)
power_text = '\n'.join('- **' + i + ':** ' + r for i, r in power)
text = f'''# Beta readiness and dragon/demon power

Checked {NOW}. **The game is not certified beta-ready.** The design handoff is prepared for review and build queueing. A complete opening and the whole campaign have separate gates. This audit edits no game files and dispatches nobody.

The user likes the new dragon and demon and wants them powerful. Preserve that visual authority and treat their attacks, animation, sound and environmental presence as a connected production task. Do not inflate early difficulty to imply power.

## Evidence checked now

- Compared all {len(sources)} previously inspected source files with the current game. {sum(s['comparison']=='unchanged' for s in sources)} are unchanged. Existing findings therefore still apply to those files; this is not a claim to have executed every route or searched every alternate implementation.
- Read the current creature build journal and current build chat. The forward-horn revision and beam markers exist; the journal still reports no gameplay installation and unfinished rigging, materials, animation and beam effects.
- Inspected current study GLB JSON for mesh, skin and animation counts, recorded separately with hashes. These are candidate studies, not source-version assignments to the live game.
- {len(unrun)} of {len(tests)} opening cases lack a passing result with build ID and evidence. Structural and browser checks concern design data and documentation viewers, not gameplay.

## Remaining release blockers

| ID | Work | Blocks | Owner role | Status |
| --- | --- | --- | --- | --- |
{rows}

Role names indicate required responsibility; they do not mean an agent is assigned or running. Close blockers only with evidence from an identified game build. If source hashes change, reinspect before carrying old findings forward.

{details}

## Power without breaking the game

These requirements supplement the existing scene and combat contracts. They do not replace the approved user models, create an early boss-kill route or alter story outcomes. All ten require actual gameplay verification.

{power_text}

## Build order and release decision

1. Implement one saved quest fact, one reward receipt and one real bound combat action through the existing HUD. Restart and prove all three. Use a separate copied test profile.
2. Complete the opening route and the approved recovery policy; fit the actual model/effect deliveries without overwriting their maker's sources.
3. Execute the [24 opening cases](data/opening_build_acceptance.json), applicable power checks, and a complete home-to-inn playthrough on a named export. Label the deliverable **first playable opening**, with supported class/origin and known issues.
4. Expand and verify all campaign regions, classes, skills, co-op, services and ending. Only then use the **full campaign beta** gate, accompanied by performance and known-issue reports.

Final voice acting, optional cinematic embellishment and distant scenery polish can be tracked as declared beta omissions. Crashes, save loss, broken mandatory objectives, unearned rewards, absent required abilities and unsafe recovery cannot. The approved look and story are not waived to make a readiness claim.

Data: [fresh source comparisons](data/beta_source_audit.json), [model intake](data/beta_model_intake.json), [blockers](data/beta_blockers.json), [power checks](data/divine_power_acceptance.json), [snapshot](data/beta_readiness_snapshot.json). This snapshot is dated evidence and must be refreshed after integration; it is not a live monitor.
'''
(R / '54-Beta-Readiness-and-Divine-Power.md').write_text(text, encoding='utf-8')
print(json.dumps(dict(verdict=snapshot['verdict'], compared_sources=len(sources), model_exports=len(model_records), open_blockers=len(blockers), opening_cases_without_evidence=len(unrun))))
