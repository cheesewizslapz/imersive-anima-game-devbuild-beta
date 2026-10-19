"""Local licensed sound intake. No AI sound processing or external upload."""
from pathlib import Path
import shutil,json,hashlib,wave
root=Path('C:/LocalStudio/GameEngine/anima-visual-pilot')
bundle=Path('C:/LocalStudio/Audio/sonniss-gdc2026')
src=next((bundle/'Epic Stock Media - Synthesized Nature Loops and Sounds').glob('*Jungle Night*'))
dst=root/'assets/audio/forest_ambience.wav';dst.parent.mkdir(parents=True,exist_ok=True)
shutil.copy2(src,dst)
for name in ['_RULES.txt','Readme.txt','License - GDC Game Audio.pdf']:
    shutil.copy2(bundle/name,dst.parent/name)
with wave.open(str(src)) as w:duration=w.getnframes()/w.getframerate()
row=dict(source=str(src),destination=dst.relative_to(root).as_posix(),sha256=hashlib.sha256(src.read_bytes()).hexdigest(),bytes=src.stat().st_size,provenance='Sonniss GDC 2026 / Epic Stock Media; local licence/readme retained. Embedded project use; do not redistribute raw sounds separately; no AI sound tooling or training.',adaptation='Unchanged source copy. Runtime quiet playback/pitch/filter only; art pilot candidate, not listening acceptance.',duration_seconds=duration)
p=root/'source/asset-intake.json';data=json.loads(p.read_text())
if not any(r['destination']==row['destination'] for r in data['files']):data['files'].append(row)
p.write_text(json.dumps(data,indent=2),encoding='utf-8')
(root/'source/audio-intake.json').write_text(json.dumps(row,indent=2),encoding='utf-8')
print(json.dumps(row))
