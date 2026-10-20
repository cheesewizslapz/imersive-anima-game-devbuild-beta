"""Checkpoint 28: legacy-vs-before pixel equivalence and before|after side-by-side JPEGs (body review).
Usage: python -I source/compare_body_review.py   (run from anywhere; root is this pilot folder)."""
from pathlib import Path
import json
from PIL import Image,ImageChops,ImageStat,ImageDraw
ROOT=Path(__file__).resolve().parents[1];D=ROOT/'evidence/body-review';C=D/'compare';C.mkdir(exist_ok=True)
before=json.loads((ROOT/'evidence/body-review-before.json').read_text(encoding='utf-8'))
after={r['image'].replace('after_',''):r for r in json.loads((ROOT/'evidence/body-review-after.json').read_text(encoding='utf-8'))['shots']}
legacy={r['image'].replace('legacy_',''):r for r in json.loads((ROOT/'evidence/body-review-legacy.json').read_text(encoding='utf-8'))['shots']}
rows=[];worst=0.0;worst_numeric=0.0
for b in before['shots']:
    key=b['image'].replace('before_','')
    ib=Image.open(D/b['image']).convert('RGB');il=Image.open(D/('legacy_'+key)).convert('RGB');ia=Image.open(D/('after_'+key)).convert('RGB')
    diff=sum(ImageStat.Stat(ImageChops.difference(ib,il)).mean)/3;worst=max(worst,diff)
    l=legacy[key]
    for k in ['upper_arm_elevation_torso_deg','elbow_above_shoulder_m']:worst_numeric=max(worst_numeric,abs(l['body'][k]-b['body'][k])*(1 if k.endswith('deg') else 100))
    rows.append({'key':key,'legacy_mean_abs_diff':diff,'head_height_before':b['head_height_above_feet'],'head_height_after':after[key]['head_height_above_feet'],
        'elev_torso_before':b['body']['upper_arm_elevation_torso_deg'],'elev_torso_after':after[key]['body']['upper_arm_elevation_torso_deg'],
        'elbow_up_before':b['body']['elbow_above_shoulder_m'],'elbow_up_after':after[key]['body']['elbow_above_shoulder_m'],
        'contact_after':after[key]['contact_error_m'],'contact_before':b['contact_error_m'],'reach_clamped_after':after[key]['reach_clamped_samples'],'arc_reach_clamped_after':after[key]['arc_reach_clamped_samples']})
    w,h=ib.size;sheet=Image.new('RGB',(w*2,h));sheet.paste(ib,(0,0));sheet.paste(ia,(w,0));d=ImageDraw.Draw(sheet)
    for x,t in [(10,'BEFORE checkpoint 27 (arm only)'),(w+10,'AFTER checkpoint 28 (hip/torso weight)')]:d.rectangle([x-4,6,x+330,30],fill=(0,0,0));d.text((x,12),t+'  '+key[:-4],fill=(255,255,255))
    sheet.resize((w,h//2)).save(C/('compare_'+key.replace('.png','.jpg')),quality=88)
passed=worst<6.0 and worst_numeric<.01
out={'passed':passed,'max_mean_abs_diff':worst,'max_numeric_body_diff':worst_numeric,'pairs':len(rows),'rows':rows,
     'boundary':'Legacy (--body-legacy) vs pristine checkpoint-27 BEFORE, same frozen cameras; pixel mean difference per image (0-255) plus probe numbers.'}
(ROOT/'evidence/body-review-legacy-equivalence.json').write_text(json.dumps(out,indent=2),encoding='utf-8')
print('BODY_COMPARE passed',passed,'max_mean_abs_diff',round(worst,3),'numeric',worst_numeric,'pairs',len(rows))
