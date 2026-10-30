"""Post-process the suite's staged opening tour; no Godot or player data access."""
import json, re, shutil, time
from pathlib import Path
from PIL import Image, ImageChops, ImageDraw, ImageFont, ImageStat

ROOT = Path(__file__).resolve().parents[1]
BASE = ROOT / 'evidence' / 'tour'
DOC = Path(r'C:\LocalStudio\imersive-anima-game-devbuild-beta\.claude\worktrees\docs-decisions-review-c02ea7\docs\specs\rebuild\tour\tour_latest.jpg')
THRESHOLD = 0.08

def approve():
    runs = sorted((p for p in BASE.iterdir() if p.is_dir() and p.name != 'golden' and (p / 'capture.json').exists()), key=lambda p:p.name)
    if not runs: raise SystemExit('No complete tour run to approve')
    source = runs[-1]
    data = json.loads((source / 'capture.json').read_text(encoding='utf-8'))
    if len(data.get('shots', [])) != 12: raise SystemExit('Latest tour is incomplete; not approved')
    for shot in data['shots']:
        if not (source / (shot['name'] + '.png')).is_file(): raise SystemExit('Latest tour has missing images; not approved')
    golden = BASE / 'golden'
    if golden.exists() and any(golden.iterdir()):
        backup = Path(r'C:\LocalStudio\Backups\codex-2026-10-30') / ('tour-golden-' + time.strftime('%Y%m%d-%H%M%S'))
        shutil.copytree(golden, backup)
    golden.mkdir(parents=True, exist_ok=True)
    for old in golden.glob('*.png'): old.unlink()
    for shot in data['shots']: shutil.copy2(source / (shot['name'] + '.png'), golden)
    (golden / 'source.txt').write_text('Approved from ' + source.name + '\n', encoding='utf-8')
    print('Approved golden from', source)

def process(run, log):
    run = Path(run); golden = BASE / 'golden'
    problems = []
    try: data = json.loads((run / 'capture.json').read_text(encoding='utf-8'))
    except (OSError, ValueError) as e:
        (run / 'report.txt').write_text('FAIL: capture metadata missing or invalid: ' + str(e) + '\n' + log, encoding='utf-8')
        return False
    rows = data.get('shots', [])
    if len(rows) != 12: problems.append('Expected 12 shots; got ' + str(len(rows)))
    problems.extend(data.get('failures', []))
    errors = [line for line in log.splitlines() if re.search(r'\b(?:ERROR|Parse Error|Compile Error)\b', line, re.I)]
    problems.extend('Godot log: ' + e for e in errors)
    first = not golden.exists() or not list(golden.glob('*.png'))
    if first and len(rows) == 12 and not problems and all((run / (r['name'] + '.png')).is_file() for r in rows):
        golden.mkdir(parents=True, exist_ok=True)
        for row in rows:
            src = run / (row['name'] + '.png')
            if src.is_file(): shutil.copy2(src, golden)
        (golden / 'source.txt').write_text('Initial automatic baseline from ' + run.name + '; requires visual review.\n', encoding='utf-8')
    tiles = []
    lines = ['Opening screenshot tour: ' + run.name, 'Initial automatic golden created; visual approval pending.' if first else 'Compared against golden: ' + str(golden), 'Score: mean RGB difference after 160x90 resize and 8/255 noise allowance; threshold %.3f.' % THRESHOLD, 'Staged teleports and animation pose; not a human playthrough. Ford has stand-ins; the source inn is a work in progress.', '']
    for row in rows:
        name = row['name']; flags = []; path = run / (name + '.png'); ref = golden / path.name
        if not path.is_file():
            problems.append(name + ': missing image')
            tiles.append((name + ' MISSING', Image.new('RGB', (400,216), (0,0,0)), True))
            lines.append('FLAG ' + name + ': missing image')
            continue
        im = Image.open(path).convert('RGB'); small = im.resize((160,90), Image.Resampling.LANCZOS)
        lum = ImageStat.Stat(small.convert('L'))
        mean, std = lum.mean[0], lum.stddev[0]
        if mean < 10 or mean > 245 or std < 5: flags.append('black/white/empty frame (mean %.1f std %.1f)' % (mean,std))
        vis = row.get('player', {})
        if row.get('player_expected') and (vis.get('mask_px',0) < 50 or vis.get('visible_px',0) < 35 or vis.get('fraction',0) < .15): flags.append('player missing or obscured (mask %s visible %s fraction %.2f)' % (vis.get('mask_px',0),vis.get('visible_px',0),vis.get('fraction',0)))
        if name == '08_warrior_ability':
            for item in ('combat_sword', 'combat_shield'):
                v = row.get('equipment', {}).get(item, {})
                if v.get('mask_px', 0) < 20 or v.get('visible_px', 0) < 12 or v.get('fraction', 0) < .1:
                    flags.append(item + ' missing or obscured')
        score = None
        if ref.exists():
            other = Image.open(ref).convert('RGB').resize((160,90), Image.Resampling.LANCZOS)
            diff = ImageChops.difference(small, other).point(lambda x: max(0,x-8))
            score = sum(ImageStat.Stat(diff).mean)/3/255
            if score > THRESHOLD: flags.append('difference %.4f > %.3f' % (score,THRESHOLD))
        else: flags.append('golden image missing')
        if flags: problems.append(name + ': ' + '; '.join(flags))
        lines.append(('%s %s score=%s player=%.2f %s' % ('FLAG' if flags else 'OK  ', name, '%.4f' % score if score is not None else 'missing', vis.get('fraction',0), '; '.join(flags))).strip())
        tiles.append((name, im, bool(flags)))
    lines += ['', 'Global flags:'] + (problems or ['none'])
    (run / 'report.txt').write_text('\n'.join(lines)+'\n', encoding='utf-8')
    w,h = 400,250; sheet = Image.new('RGB',(w*3,h*4),(22,22,22)); draw=ImageDraw.Draw(sheet)
    for i,(name,im,flag) in enumerate(tiles):
        x=(i%3)*w; y=(i//3)*h
        im.thumbnail((w-12,h-34), Image.Resampling.LANCZOS)
        sheet.paste(im,(x+6,y+25)); draw.text((x+8,y+5),name,fill='white')
        if flag: draw.rectangle((x+1,y+1,x+w-2,y+h-2),outline='red',width=5)
    DOC.parent.mkdir(parents=True, exist_ok=True); sheet.save(DOC, 'JPEG', quality=80, optimize=True)
    print('TOUR report:', run / 'report.txt', 'flags:', len(problems), 'contact sheet:', DOC)
    return not problems
