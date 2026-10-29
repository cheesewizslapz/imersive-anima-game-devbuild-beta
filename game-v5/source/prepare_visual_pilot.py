"""Local-only intake into an isolated Godot art pilot. Original sources stay untouched."""
from pathlib import Path
import json,hashlib,shutil,sqlite3,datetime
import numpy as np

STUDIO=Path('C:/LocalStudio'); DESIGN=STUDIO/'Docs/review/full-game-design'
PILOT=STUDIO/'GameEngine/anima-visual-pilot'
for folder in ['assets/catalogue','assets/native','assets/materials','assets/character','data','scripts','shaders','evidence','source']:(PILOT/folder).mkdir(parents=True,exist_ok=True)
manifest=[]
def copy(src,dst,source,adaptation):
    src=Path(src);dst=PILOT/dst;dst.parent.mkdir(parents=True,exist_ok=True);shutil.copy2(src,dst)
    manifest.append(dict(source=str(src),destination=dst.relative_to(PILOT).as_posix(),sha256=hashlib.sha256(dst.read_bytes()).hexdigest(),bytes=dst.stat().st_size,provenance=source,adaptation=adaptation))
third=STUDIO/'Assets/THIRDPARTY/polyhaven'
for name in ['island_tree_02','fern_02','coast_land_rocks_02','dining_table','Barrel_02']:
    folder=third/'models'/name
    if not folder.exists():continue
    for p in folder.rglob('*'):
        if p.is_file() and p.suffix.lower() in ['.gltf','.bin','.jpg','.png','.json','.txt']:
            copy(p,Path('assets/catalogue')/name/p.relative_to(folder),'Poly Haven CC0; local SOURCES.md retained','Copy for pilot. Native tree/fern silhouette, scale and palette adapted in wrapper; originals unchanged.')
for name in ['forest_floor','forest_ground_04','bark_brown_02','dark_wood','brown_mud_leaves_01','brown_planks_03']:
    folder=third/'textures'/name
    for p in folder.glob('*.jpg'):copy(p,Path('assets/materials')/name/p.name,'Poly Haven CC0','Physically based source texture, shared material palette and consistent metre scale.')
copy(third/'SOURCES.md','source/Poly-Haven-SOURCES.md','Local licence/source ledger','Unmodified provenance copy')
game=STUDIO/'GameEngine/immersive-anima-v4.3'
for name in ['plant_broadleaf','plant_broadleaf_tall','flower_trumpet','fern_giant_blue','curtain_vines','curtain_hanging_moss']:
    for p in (game/'assets/flora').glob(name+'*'):
        if p.suffix in ['.glb','.png']:copy(p,Path('assets/native')/p.name,'Existing Immersive Anima original flora','Pilot material and scale review; not certified approved final foliage')
for p in (game/'assets/characters/standin').glob('*'):
    if p.suffix in ['.glb','.txt']:copy(p,Path('assets/character')/p.name,'Quaternius Universal Base Characters FREE / CC0 local licence','Scale/motion reference only; not final character artwork')
for name in ['ual1_lib.res','license_ual1.txt','ual_bone_map.tres']:
    copy(game/'assets/characters/ual'/name,Path('assets/character')/name,'Existing Quaternius shared animation library / local CC0 licence','Pilot locomotion; preserve the bone-map retarget import settings.')
source_import=(game/'assets/characters/standin/standin_body.glb.import').read_text()
dest_import=PILOT/'assets/character/standin_body.glb.import'
prefix=dest_import.read_text().split('[params]')[0] if dest_import.exists() else source_import.split('[params]')[0]
settings=source_import[source_import.index('[params]'):].replace('res://assets/characters/ual/ual_bone_map.tres','res://assets/character/ual_bone_map.tres')
prefix=prefix.replace('res://assets/characters/standin/standin_body.glb','res://assets/character/standin_body.glb')
dest_import.write_text(prefix+settings)
(PILOT/'source/.gdignore').touch();(PILOT/'evidence/.gdignore').touch()
H=np.load(DESIGN/'production/terrain-fit/height.npy',mmap_mode='r')
origin=[-1496.0,-14.354,904.0]
x0,z0=-1636,764;n=321
patch=np.asarray(H[z0+4096:z0+4096+n,x0+4096:x0+4096+n],dtype='<f4')-origin[1]
patch.tofile(PILOT/'data/terrain.f32')
fits=json.loads((DESIGN/'data/terrain_fit.json').read_text(encoding='utf-8'))
sites=[r for r in fits['records'] if r['id'] in ['SITE_OPEN_HOME','SITE_OPEN_TRAIL']]
exclusions=[dict(id=r['id'],local_xz=[r['survey_xyz'][0]-origin[0],r['survey_xyz'][2]-origin[2]],radius=35) for r in fits['records'] if r['id'].startswith('SITE_OPEN_') and r['id'] not in ['SITE_OPEN_HOME','SITE_OPEN_TRAIL']]
(PILOT/'data/pilot.json').write_text(json.dumps(dict(origin_world_xyz=origin,patch_origin_local_xz=[x0-origin[0],z0-origin[2]],patch_size=n,spacing_m=1,sites=sites,source_revision=fits['revision'],future_scene_exclusions=exclusions,scope='Extended measured backdrop only; original home and trail locations unchanged.'),indent=2),encoding='utf-8')
(PILOT/'source/asset-intake.json').write_text(json.dumps(dict(created_utc=datetime.datetime.now(datetime.timezone.utc).isoformat(),files=manifest,catalogue_path_note='Database paths containing Assets/third_party resolve to the actual Assets/THIRDPARTY folder on this workstation; no database edits made.',quality_status='Candidate intake, not visual acceptance'),indent=2),encoding='utf-8')
shutil.copy2(__file__,PILOT/'source/prepare_visual_pilot.py')
print(json.dumps(dict(project=str(PILOT),intake_files=len(manifest),megabytes=round(sum(r['bytes'] for r in manifest)/1e6,1),terrain_samples=n*n)))
