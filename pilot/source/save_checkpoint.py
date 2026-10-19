"""Seal a local, reviewable pilot checkpoint and update the existing job register."""
from pathlib import Path
import json,hashlib,datetime,csv,shutil,zipfile,argparse
parser=argparse.ArgumentParser()
parser.add_argument('--revision',required=True,type=int)
revision=parser.parse_args().revision
assert revision>1,'Existing checkpoint 01 is immutable'
REV=f'{revision:02d}'
ROOT=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
DESIGN=Path('C:/LocalStudio/Docs/review/full-game-design')
work=json.loads((ROOT/'source/checkpoint-work.json').read_text())
assert work['revision']==revision,'Set checkpoint-work.json for the current milestone first'
OUT=Path(f'C:/LocalStudio/Backups/woodland-pilot-2026-10-18-checkpoint-{REV}')
archive=OUT/f'Woodland-Pilot-Checkpoint-{REV}.zip'
mirror=Path(f'C:/LocalStudio/Assets/original/woodland-pilot/2026-10-18/checkpoint-{REV}')
if archive.exists() or mirror.exists():raise SystemExit('Checkpoint already exists; choose a new revision before changing registers.')
OUT.mkdir(parents=True,exist_ok=True)
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
def dump(p,v):p.write_text(json.dumps(v,ensure_ascii=False,indent=2),encoding='utf-8')
shutil.copy2(DESIGN/'production/prepare_visual_pilot.py',ROOT/'source/prepare_visual_pilot.py')
intake=json.loads((ROOT/'source/asset-intake.json').read_text())
extras=[]
for name in ['ual1_lib.res','license_ual1.txt','ual_bone_map.tres']:
    extras.append((Path('C:/LocalStudio/GameEngine/immersive-anima-v4.3/assets/characters/ual')/name,ROOT/'assets/character'/name,'Existing CC0 animation library/retarget map'))
for p in (ROOT/'assets/materials/forest_ground_04').glob('*.jpg'):
    extras.append((Path('C:/LocalStudio/Assets/THIRDPARTY/polyhaven/textures/forest_ground_04')/p.name,p,'Poly Haven CC0 / source ledger retained'))
known={r['destination'] for r in intake['files']}
for src,dst,provenance in extras:
    rel=dst.relative_to(ROOT).as_posix()
    if rel not in known:intake['files'].append(dict(source=str(src),destination=rel,sha256=sha(dst),bytes=dst.stat().st_size,provenance=provenance,adaptation='Read-only source copy; retargeted and reviewed in isolated pilot.'))
unchanged=all(sha(Path(r['source']))==r['sha256'] for r in intake['files'])
assert unchanged,'An intake source changed; review before sealing'
intake['original_sources_unchanged_at_checkpoint']=True;dump(ROOT/'source/asset-intake.json',intake)
job_path=DESIGN/'data/production_build_jobs.json';jobs=json.loads(job_path.read_text())
job=next(r for r in jobs if r['id']=='ASSET_OPEN_ENV')
job.update(status='working',assigned_chat='01a14fa0-4478-7370-a1fe-ea83d8a6c2a6',dispatch_authorized=True,brief_revision=2,
    staging_directory=str(ROOT),allowed_writes=[str(ROOT/'**')],
    purpose='Authorized isolated homestead/forest art pilot. Wider game integration remains gated by BUILD_CONTRACT.',
    progress_note=f"Checkpoint {REV}: {work['summary']}",
    evidence=[str(ROOT/'evidence/physics-interior-and-trail.json'),str(ROOT/'evidence/render-capture.json')])
if '59-Claude-Continuation-and-Visual-Pilot.md' not in job['documents']:job['documents'].append('59-Claude-Continuation-and-Visual-Pilot.md')
dump(job_path,jobs)
fields=list(dict.fromkeys(k for r in jobs for k in r))
with (DESIGN/'data/production_build_jobs.csv').open('w',encoding='utf-8-sig',newline='') as f:
    w=csv.DictWriter(f,fieldnames=fields);w.writeheader()
    for r in jobs:w.writerow({k:json.dumps(v,ensure_ascii=False) if isinstance(v,(list,dict,bool)) else v for k,v in r.items()})
time=datetime.datetime.now(datetime.timezone.utc).isoformat()
checkpoint=dict(id=f'woodland-pilot-checkpoint-{REV}',saved_utc=time,project=str(ROOT),state='working art pilot; not visual acceptance',
    workflow_job='ASSET_OPEN_ENV',original_sources_unchanged=True,milestone=work,
    physics=json.loads((ROOT/'evidence/physics-interior-and-trail.json').read_text()),
    capture=json.loads((ROOT/'evidence/render-capture.json').read_text()),
    night_capture=json.loads((ROOT/'evidence/render-night-capture.json').read_text()),
    detail_capture=json.loads((ROOT/'evidence/render-details-capture.json').read_text()),
    circuit=json.loads((ROOT/'evidence/physics-house-and-return-circuit.json').read_text()),
    native_capture=json.loads((ROOT/'evidence/render-native-capture.json').read_text()),
    rock_imports=json.loads((ROOT/'evidence/rock-import-inspection.json').read_text()),
    forest_ecology=json.loads((ROOT/'evidence/render-forest-ecology.json').read_text()),
    table_day=json.loads((ROOT/'evidence/render-table-contact-day.json').read_text()),
    table_night=json.loads((ROOT/'evidence/render-table-contact-night.json').read_text()),
    camera_review=json.loads((ROOT/'evidence/render-camera-obstructions.json').read_text()),
    rendered_walk=json.loads((ROOT/'evidence/rendered-house-trail-walk.json').read_text()),
    native_ground=json.loads((ROOT/'evidence/render-native-ground-capture.json').read_text()),
    native_motion=json.loads((ROOT/'evidence/render-native-motion.json').read_text()),
    native_import=json.loads((ROOT/'evidence/native-import-inspection.json').read_text()),
    errors_log_bytes=(ROOT/'evidence/capture-errors.log').stat().st_size,
    next='Review CLAUDE-RESUME.md; inspect backdrop gaps, canopy variety, native species, terrain contact and material quality before expanding.',
    full_design_handoff=str(DESIGN/'production/claude-handoff/2026-10-18/Immersive-Anima-Final-Design-Draft-2026-10-18.zip'))
assert checkpoint['physics']['passed'] and checkpoint['physics']['pilot_position_save_restore']
assert checkpoint['capture']['passed'] and checkpoint['night_capture']['passed']
assert checkpoint['detail_capture']['passed'] and (ROOT/'evidence/detail-errors.log').stat().st_size==0
assert checkpoint['native_capture']['passed'] and (ROOT/'evidence/native-errors.log').stat().st_size==0
assert checkpoint['native_import']['asset_sha256']==sha(ROOT/'assets/adapted/thaelun_native_specimen.glb')
assert checkpoint['rock_imports']['passed'] and len(checkpoint['rock_imports']['assets'])==7
for asset in checkpoint['rock_imports']['assets']:assert asset['sha256']==sha(ROOT/asset['path'].replace('res://',''))
assert checkpoint['forest_ecology']['passed'] and (ROOT/'evidence/ecology-errors.log').stat().st_size==0
for table_report in [checkpoint['table_day'],checkpoint['table_night']]:
    assert table_report['passed'] and len(table_report['table_contact'])==4
    assert all(abs(v['new_base_y']-v['surface_y']-.002)<.00001 for v in table_report['table_contact'])
assert (ROOT/'evidence/table-day-errors.log').stat().st_size==0 and (ROOT/'evidence/table-night-errors.log').stat().st_size==0
assert checkpoint['camera_review']['passed'] and all(c['passed'] for c in checkpoint['camera_review']['camera_cases'])
assert (ROOT/'evidence/camera-review-14-errors.log').stat().st_size==0
assert checkpoint['rendered_walk']['passed'] and checkpoint['rendered_walk']['route_targets_reached']==17 and checkpoint['rendered_walk']['pilot_position_save_restore']
assert (ROOT/'evidence/rendered-walk-errors.log').stat().st_size==0
assert checkpoint['native_ground']['passed'] and (ROOT/'evidence/native-ground-errors.log').stat().st_size==0
assert checkpoint['native_motion']['passed'] and len(checkpoint['native_motion']['camera_samples'])==5
assert (ROOT/'evidence/native-motion-errors.log').stat().st_size==0
assert all(r['generated_lods'] for r in checkpoint['native_import']['surfaces'])
fans=next(r for r in checkpoint['native_import']['surfaces'] if 'Fans' in r['mesh'])
assert fans['colored_vertices']==fans['vertices'] and fans['vertices']>0
assert checkpoint['circuit']['passed'] and checkpoint['circuit']['route_targets_reached']==17 and checkpoint['circuit']['pilot_position_save_restore']
audio=checkpoint['capture']['audio']
assert audio['playing'] and audio['sampled_channels']>1000 and audio['output_peak']>0
assert audio['loop_wrapped'] and audio['mute_key_toggles']==2 and audio['volume_range_db'][0]<-65,'Run rendered --capture --audio-proof before sealing'
assert (ROOT/'evidence/night-errors.log').stat().st_size==0,'Night runtime error log not empty'
assert checkpoint['errors_log_bytes']==0,'Runtime error log not empty'
if revision>=20:
    for key,name in [('starter_resources','starter-resource-verification'),('starter_resource_fit','starter-resource-fit'),('gathering_input','render-gathering-input'),('starter_capture','render-starter-resources')]:
        report=json.loads((ROOT/'evidence'/f'{name}.json').read_text(encoding='utf-8'))
        assert report['passed'],name
        checkpoint[key]=report
    for name in ['starter-tests','starter-fit','gathering-input','starter-capture','resource-circuit']:
        assert (ROOT/'evidence'/f'{name}-errors.log').stat().st_size==0,name
    for mesh in checkpoint['starter_resource_fit']['imported_surfaces']:
        assert mesh['sha256']==sha(ROOT/mesh['asset'].replace('res://',''))
    canonical=json.loads((ROOT/'data/starter_resources.json').read_text(encoding='utf-8'))
    assert all(sha(Path(row['path']))==row['sha256'] for row in canonical['references'])

if revision>=21:
    gathering=checkpoint['gathering_input']
    assert gathering['ability_keys_reached_unhandled_combat_probe'] and gathering['combat_cancel_requires_release'] and gathering['equipment_unchanged_by_combat_keys']
    assert gathering['tool_panel_visible_at_capture'] and gathering['gear_panel_equip_roundtrip']
    assert all(row['camera_distance_to_resource']<4 for row in gathering['cases'])
    assert len(checkpoint['starter_resources']['checks'])>=38
    gear=json.loads((ROOT/'data/gathering_equipment.json').read_text(encoding='utf-8'))
    assert sha(Path(gear['source']['path']))==gear['source']['sha256']
    bindings=json.loads((ROOT/'source/input-binding-audit.json').read_text(encoding='utf-8'))
    assert bindings['main_1_to_0_verified'] and bindings['use_default_E_verified'] and not bindings['secondary_shift_chord_conflicts_in_inspected_defaults']
    checkpoint['gathering_equipment_source']=gear['source']
    checkpoint['input_contract']=json.loads((ROOT/'data/input_contract.json').read_text(encoding='utf-8'))

if revision>=22:
    motion=json.loads((ROOT/'evidence/render-gathering-motion.json').read_text(encoding='utf-8'))
    assert motion['passed'] and len(motion['cases'])==2
    assert all(case['yield']==3 and case['tool_hidden_after_completion'] and case['idle_restored'] for case in motion['cases'])
    if revision==22:assert all(case['max_grip_error_m']<.05 for case in motion['cases'])
    if revision>=23:
        assert motion['handedness']=='single-handed' and motion['visual_acceptance'] is False
        assert all(case['active_clip']=='profession/OneHandWork' and case['handedness']=='right hand only' for case in motion['cases'])
        checkpoint['carried_forward_evidence']='Terrain, traversal, audio and environmental evidence retained from checkpoint 22; current refreshed coverage is recorded in milestone.coverage.'
    assert (ROOT/'evidence/gathering-motion-errors.log').stat().st_size==0
    assert len(checkpoint['starter_resources']['checks'])>=40
    if revision>=24:
        assert len(checkpoint['starter_resources']['checks'])>=41
        assert motion['loop_key_component_delta']<.00001 and motion['feedback_bursts']>=2
        assert all(case['contact_error_m']<.08 and case['reach_clamped_samples']==0 for case in motion['cases'])
    if revision>=25:
        assert motion['work_audio_mute_verified'] and motion['wood_sound_peak']>0 and motion['wood_sound_plays']>=1
        assert all(case['max_rendered_attachment_error_m']<.01 for case in motion['cases'])
        assert checkpoint['starter_capture']['resource_rosettes_lowered']==6
        checkpoint['carried_forward_evidence']='Current walk/save, day/night and gathering refresh is recorded in milestone.coverage. Earlier native-tree, table and deliberate camera inspections retain their original scope.'
    if revision>=26:
        sweep=json.loads((ROOT/'evidence/gathering-approach-sweep.json').read_text(encoding='utf-8'))
        assert sweep['passed'] and sweep['approaches_sampled']==130
        checkpoint['gathering_approach_sweep']=sweep
    checkpoint['gathering_motion']=motion

dump(ROOT/'checkpoint-status.json',checkpoint)
files=[]
for p in sorted(ROOT.rglob('*')):
    if not p.is_file() or any(v in p.relative_to(ROOT).parts for v in ['.godot','userdata','__pycache__']):continue
    if p.name=='checkpoint-manifest.json':continue
    files.append(p)
manifest=[dict(path=p.relative_to(ROOT).as_posix(),bytes=p.stat().st_size,sha256=sha(p)) for p in files]
dump(ROOT/'checkpoint-manifest.json',dict(id=checkpoint['id'],files=manifest))
# Pin the newly authored/adapted source files in the studio's original-art tree.
mirror.mkdir(parents=True,exist_ok=True)
for p in files:
    rel=p.relative_to(ROOT)
    if rel.parts[0] not in ['scripts','shaders','source']:continue
    dest=mirror/rel;dest.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(p,dest)
shutil.copy2(ROOT/'checkpoint-manifest.json',mirror/'pilot-checkpoint-manifest.json')
with zipfile.ZipFile(archive,'w',zipfile.ZIP_DEFLATED,compresslevel=1) as z:
    for p in files+[ROOT/'checkpoint-manifest.json']:z.write(p,'anima-visual-pilot/'+p.relative_to(ROOT).as_posix())
with zipfile.ZipFile(archive) as z:
    assert z.testzip() is None
    for r in manifest:assert hashlib.sha256(z.read('anima-visual-pilot/'+r['path'])).hexdigest()==r['sha256']
receipt=dict(archive=str(archive),bytes=archive.stat().st_size,sha256=sha(archive),files=len(manifest),verified='All archived source/evidence hashes and CRC passed',source_mirror=str(mirror),checkpoint=checkpoint['id'])
dump(OUT/'Archive-Receipt.json',receipt)
continuation=DESIGN/'production/claude-handoff/2026-10-18'
shutil.copy2(ROOT/'CLAUDE-RESUME.md',continuation/'PILOT-CONTINUATION.md')
dump(continuation/'Pilot-Checkpoint-Receipt.json',receipt)
dump(DESIGN/'production/visual-pilot-checkpoint.json',checkpoint)
with (DESIGN/'WORK-STATUS.md').open('a',encoding='utf-8') as f:
    f.write(f"\n\n## Authorized woodland visual pilot — checkpoint {REV}\n\n{work['summary']}\n\n{work['coverage']}\n\nContinue from `C:\\LocalStudio\\GameEngine\\anima-visual-pilot\\CLAUDE-RESUME.md`. Wider adventure implementation has not begun. Verified checkpoint: {archive}.\n")

print(json.dumps(receipt))
