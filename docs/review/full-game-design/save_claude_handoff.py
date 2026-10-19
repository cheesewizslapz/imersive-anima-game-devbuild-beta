"""Freeze the current design and a read-only catalogue inventory for continuation."""
from pathlib import Path
import datetime,hashlib,json,sqlite3,zipfile,shutil

ROOT=Path(__file__).resolve().parent
DEST=ROOT/'production/claude-handoff/2026-10-18';DEST.mkdir(parents=True,exist_ok=True)
ARCHIVE=DEST/'Immersive-Anima-Final-Design-Draft-2026-10-18.zip'
if ARCHIVE.exists():raise SystemExit('Snapshot already exists. Use a new revision name to preserve this copy.')
def sha(p):return hashlib.sha256(p.read_bytes()).hexdigest()
catalogue=Path('C:/LocalStudio/Catalogue/data/catalogue.db')
c=sqlite3.connect(catalogue.as_uri()+'?mode=ro',uri=True)
index_path=DEST/'Catalogue-Inventory.jsonl'
count=0
with index_path.open('w',encoding='utf-8') as f:
    for id,data in c.execute('select id,data from items order by id'):
        item=json.loads(data);item.setdefault('id',id)
        f.write(json.dumps(item,ensure_ascii=False,separators=(',',':'))+'\n');count+=1
c.close()
snapshot=datetime.datetime.now(datetime.timezone.utc).isoformat()
source=ROOT/'59-Claude-Continuation-and-Visual-Pilot.md'
shutil.copy2(source,DEST/'START-HERE-Claude.md')
(DEST/'Prompt-for-Claude.txt').write_text('Continue Immersive Anima from this frozen design draft. Read START-HERE-Claude.md, then the numbered chapter 59 in the archive. The next approved milestone is a high-quality playable family woodland homestead and forest stretch, using and adapting our catalogue assets where suitable and creating original pieces where needed. Preserve the approved alien visual direction, latest terrain placement overrides, existing creature ownership and original saves. Prove the art in Godot gameplay before producing large asset batches or expanding the adventure. Use the saved files instead of reopening settled design decisions. Report actual outputs, evidence and remaining issues.\n',encoding='utf-8')
excluded=[];files=[]
for p in sorted(ROOT.rglob('*')):
    if not p.is_file():continue
    rel=p.relative_to(ROOT)
    if 'claude-handoff' in rel.parts:continue
    if p.suffix.lower() in ['.raw','.npy','.zip','.pyc','.import'] or '__pycache__' in rel.parts or '.git' in rel.parts:
        excluded.append(str(rel));continue
    files.append(p)
manifest=dict(created_utc=snapshot,design_revision='2026-10-18-consolidated-v1',terrain_revision='terrain-fit-installed-2026-10-18-v1',catalogue_items=count,
    scope='Complete saved design/documentation, current review viewers, scripts, canonical data and saved evidence. Asset binaries, game project and player saves remain in their original local paths.',
    exclusions='Regenerable installed geometry raw dumps and numpy caches, historical zip archives, Python/import caches and this handoff output directory. The installed terrain export manifest is included so a later local run can verify/regenerate the dump.',
    files=[dict(path=p.relative_to(ROOT).as_posix(),bytes=p.stat().st_size,sha256=sha(p)) for p in files],
    catalogue=dict(path='Catalogue-Inventory.jsonl',bytes=index_path.stat().st_size,sha256=sha(index_path),source=str(catalogue),access='read-only snapshot; live database not changed'),
    checks=dict(terrain=json.loads((ROOT/'production/terrain-fit/validation.json').read_text()),browser=json.loads((ROOT/'production/terrain-fit/browser-review.json').read_text())),
    excluded_paths=excluded)
(DEST/'Snapshot-Manifest.json').write_text(json.dumps(manifest,ensure_ascii=False,indent=2),encoding='utf-8')
with zipfile.ZipFile(ARCHIVE,'w',compression=zipfile.ZIP_DEFLATED,compresslevel=6) as z:
    for p in files:z.write(p,'Immersive-Anima-Design/'+p.relative_to(ROOT).as_posix())
    for p in [DEST/'START-HERE-Claude.md',DEST/'Prompt-for-Claude.txt',DEST/'Snapshot-Manifest.json',index_path]:z.write(p,p.name)
with zipfile.ZipFile(ARCHIVE) as z:
    assert z.testzip() is None,'Archive CRC failure'
    for row in manifest['files']:
        assert hashlib.sha256(z.read('Immersive-Anima-Design/'+row['path'])).hexdigest()==row['sha256'],row['path']
    assert hashlib.sha256(z.read('Catalogue-Inventory.jsonl')).hexdigest()==manifest['catalogue']['sha256']
receipt=dict(archive=str(ARCHIVE),bytes=ARCHIVE.stat().st_size,sha256=sha(ARCHIVE),design_files=len(files),catalogue_items=count,archive_crc='passed',every_design_file_hash='passed',catalogue_snapshot_hash='passed',created_utc=snapshot,dispatched=False)
(DEST/'Archive-Receipt.json').write_text(json.dumps(receipt,indent=2),encoding='utf-8')
print(json.dumps(receipt))
