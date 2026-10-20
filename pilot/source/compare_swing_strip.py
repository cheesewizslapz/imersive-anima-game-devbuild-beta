"""Checkpoint 32: side-by-side swing-strip sheets (row A over row B) per view, plus a keyframe sheet.
Usage: python -I source/compare_swing_strip.py <prefixA> <prefixB> <out-tag>. Root is this pilot folder."""
from pathlib import Path
import sys
from PIL import Image,ImageDraw
ROOT=Path(__file__).resolve().parents[1];D=ROOT/'evidence'/'swing-strip'
a,b,tag=sys.argv[1:4]
def load(p,v,i,w):
    im=Image.open(D/f'{p}_{v}_{i:02d}.png').convert('RGB');return im.resize((w,int(im.height*w/im.width)))
def sheet(frames,views,out,w):
    rows=[(p,v) for v in views for p in (a,b)]
    t=load(a,views[0],0,w);H=t.height
    img=Image.new('RGB',(w*len(frames),(H+18)*len(rows)),(20,20,20));dr=ImageDraw.Draw(img)
    for r,(p,v) in enumerate(rows):
        for c,i in enumerate(frames):
            img.paste(load(p,v,i,w),(c*w,r*(H+18)+18));dr.text((c*w+4,r*(H+18)+3),f'{p} {v} phase {i/12:.2f}',fill=(255,230,120))
    img.save(D/out,quality=88);print('wrote',D/out)
for v in ('side','rearq','frontq'):
    if (D/f'{a}_{v}_00.png').exists() and (D/f'{b}_{v}_00.png').exists():sheet(list(range(12)),[v],f'compare_{tag}_{v}.jpg',300)
sheet([2,3,4,5],['side','rearq'],f'keyframes_{tag}.jpg',480)
