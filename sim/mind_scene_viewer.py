"""Build a self-contained HTML viewer for one mind-scene run (Claude, Oct 20, 2026).

    python mind_scene_viewer.py out/mind-scene-.../trace.json [viewer.html]

What it shows is only what the run recorded: the map (heights, patches with their
remaining stock), each person's actual position and act at every recorded moment,
their felt components (hunger, fullness, tiredness, want for company), sayings,
handing-overs and sleep as they happened. Nothing is interpolated or invented:
between two recorded moments a person is drawn where the record last put them.
Plain diagnostic styling; the owner's style brief decides the look later.
"""
import json
import os
import sys

MAX_FRAMES = 12000   # recorded moments kept in the page (thinned evenly above this)

TEMPLATE = r"""<!doctype html>
<html><head><meta charset="utf-8"><title>Mind scene viewer</title>
<style>
 body{margin:0;font:13px/1.4 system-ui,sans-serif;background:#f4f1ea;color:#222;display:flex;height:100vh}
 #map{flex:1;position:relative;background:#e9e4d8}
 canvas{display:block;width:100%;height:100%}
 #side{width:340px;overflow:auto;border-left:1px solid #c9c2b4;background:#fbfaf7;padding:10px 12px}
 #bar{position:absolute;left:0;right:0;bottom:0;background:rgba(251,250,247,.92);padding:8px 12px;border-top:1px solid #c9c2b4;display:flex;gap:10px;align-items:center}
 input[type=range]{flex:1}
 .p{border:1px solid #d8d2c6;border-radius:6px;padding:6px 8px;margin:6px 0;background:#fff}
 .p b{display:inline-block;width:14px;height:14px;border-radius:50%;vertical-align:middle;margin-right:6px}
 .m{display:flex;gap:4px;align-items:center;font-size:11px;margin:2px 0}
 .m span{width:60px;color:#555}.m i{flex:1;height:7px;background:#eee;border-radius:3px;position:relative;display:block}
 .m i u{position:absolute;left:0;top:0;bottom:0;border-radius:3px;background:#8a6}
 #log{font-size:11px;white-space:pre-wrap;max-height:30vh;overflow:auto;background:#fff;border:1px solid #d8d2c6;padding:6px;border-radius:6px}
 h3{margin:8px 0 4px;font-size:13px}
 small{color:#666}
</style></head><body>
<div id="map"><canvas id="c"></canvas>
 <div id="bar"><button id="play">play</button><input id="t" type="range" min="0" value="0" step="1"><span id="clock"></span>
 <label><input id="trails" type="checkbox" checked> trails</label></div></div>
<div id="side"><h3 id="title"></h3><small id="sub"></small><div id="people"></div><h3>what just happened</h3><div id="log"></div></div>
<script>
const D = __DATA__;
const S = D.samples, scene = D.scene, N = scene.n, CELL = scene.cell_m, HALF = N*CELL/2;
const colors = ['#c0392b','#2471a3','#1e8449','#b7950b','#7d3c98','#d35400','#117a65','#5d6d7e'];
const cv = document.getElementById('c'), ctx = cv.getContext('2d');
const slider = document.getElementById('t'); slider.max = S.length-1;
let i = 0, playing = false;
document.getElementById('title').textContent = `${scene.people.length} people, ${D.args.days} days, seed ${D.args.seed}`;
document.getElementById('sub').textContent = `${N}x${N} cells of ${CELL} m; ${scene.patches.length} patches; ${S.length} recorded moments`;
const dec = D.decisions, gifts = D.gifts;
let hmin = 0, hmax = 1;
if (scene.heights){ hmin = Math.min(...scene.heights.flat()); hmax = Math.max(...scene.heights.flat()); }
function fit(){ const r = cv.parentElement.getBoundingClientRect(); cv.width = r.width; cv.height = r.height - 44; }
function sx(x){ return (x + HALF) / (N*CELL) * Math.min(cv.width, cv.height); }
function sz(z){ return (z + HALF) / (N*CELL) * Math.min(cv.width, cv.height); }
function clock(t){ const h = (t + 7) % 24, d = Math.floor((t + 7) / 24) + 1; return `day ${d}  ${String(Math.floor(h)).padStart(2,'0')}:${String(Math.floor((h%1)*60)).padStart(2,'0')}`; }
function draw(){
  const s = S[i]; const L = Math.min(cv.width, cv.height);
  ctx.clearRect(0,0,cv.width,cv.height);
  const cs = L / N;
  for (let r=0;r<N;r++) for (let c=0;c<N;c++){
    let shade = 0.0; if (scene.heights && hmax > hmin) shade = (scene.heights[r][c]-hmin)/(hmax-hmin);
    const g = Math.round(225 - shade*110); ctx.fillStyle = `rgb(${g+10},${g+5},${g-20})`; ctx.fillRect(c*cs, r*cs, cs+0.5, cs+0.5);
  }
  (scene.water || []).forEach(w => { ctx.fillStyle = 'rgba(40,90,170,.55)'; ctx.fillRect(sx(w[0]) - cs/2, sz(w[1]) - cs/2, cs, cs); });
  scene.patches.forEach((p, k) => {
    const kg = s.stock ? s.stock[k] : 0; const rad = 3 + Math.sqrt(Math.max(kg,0)) * 0.6;
    ctx.beginPath(); ctx.arc(sx(p.xz[0]), sz(p.xz[1]), rad, 0, 7); ctx.fillStyle = kg > 0 ? 'rgba(90,40,120,.55)' : 'rgba(90,40,120,.15)'; ctx.fill();
    ctx.fillStyle = '#333'; ctx.font = '10px sans-serif'; ctx.fillText(`${p.key} ${kg.toFixed(0)} kg`, sx(p.xz[0]) + rad + 2, sz(p.xz[1]) + 3);
  });
  if (document.getElementById('trails').checked){
    scene.people.forEach((p, k) => {
      ctx.beginPath(); ctx.strokeStyle = colors[k % colors.length] + '66'; ctx.lineWidth = 1;
      for (let j = Math.max(0, i-400); j <= i; j++){ const q = S[j]['p'+p]; if (!q.xz) continue; if (j === Math.max(0,i-400)) ctx.moveTo(sx(q.xz[0]), sz(q.xz[1])); else ctx.lineTo(sx(q.xz[0]), sz(q.xz[1])); }
      ctx.stroke();
    });
  }
  const t = s.t_h;
  gifts.forEach(g => { if (g.end_seconds/3600 <= t && g.end_seconds/3600 > t - 0.5){ const a = S[i]['p'+g.person], b = S[i]['p'+g.to]; if (a.xz && b.xz){ ctx.beginPath(); ctx.moveTo(sx(a.xz[0]), sz(a.xz[1])); ctx.lineTo(sx(b.xz[0]), sz(b.xz[1])); ctx.strokeStyle = '#1e8449'; ctx.lineWidth = 2; ctx.stroke(); } } });
  scene.people.forEach((p, k) => {
    const q = s['p'+p]; if (!q.xz) return; const x = sx(q.xz[0]), z = sz(q.xz[1]);
    ctx.beginPath(); ctx.arc(x, z, q.dead ? 5 : 6, 0, 7); ctx.fillStyle = q.dead ? '#888' : colors[k % colors.length]; ctx.fill();
    if (q.asleep){ ctx.fillStyle = '#222'; ctx.font = '11px sans-serif'; ctx.fillText('z', x + 7, z - 6); }
    ctx.fillStyle = '#111'; ctx.font = 'bold 11px sans-serif'; ctx.fillText(String(p), x - 3, z + 4);
    const said = dec.find(d => d.p === p && d.kind === 'TellSeen' && d.t_h <= t && d.t_h > t - 0.1);
    if (said){ ctx.fillStyle = '#fff'; ctx.strokeStyle = '#555'; ctx.beginPath(); ctx.ellipse(x + 18, z - 14, 16, 9, 0, 0, 7); ctx.fill(); ctx.stroke(); ctx.fillStyle = '#333'; ctx.font = '9px sans-serif'; ctx.fillText('berries…', x + 6, z - 11); }
  });
  document.getElementById('clock').textContent = clock(t);
  const pe = document.getElementById('people'); pe.innerHTML = '';
  scene.people.forEach((p, k) => {
    const q = s['p'+p]; const sit = q.sit || [];
    const names = ['hunger','fullness','tired','company','thirst'];
    let bars = names.map((n, j) => sit[j] === undefined ? '' : `<div class="m"><span>${n}</span><i><u style="width:${Math.min(100, Math.max(0, sit[j]))}%"></u></i>${sit[j].toFixed(0)}</div>`).join('');
    pe.innerHTML += `<div class="p"><b style="background:${colors[k%colors.length]}"></b>person ${p} — ${q.dead ? 'dead' : (q.asleep ? 'asleep' : (q.act || 'deciding'))}<br>${bars}<div class="m"><span>store</span>${q.store.toFixed(0)} kcal &nbsp; <span>carrying</span>${q.load.toFixed(1)} kg${q.water !== null && q.water !== undefined ? ` &nbsp; <span>water short</span>${q.water.toFixed(2)} kg` : ''}</div></div>`;
  });
  const recent = dec.filter(d => d.t_h <= t && d.t_h > t - 2).slice(-14).map(d => `${clock(d.t_h)}  person ${d.p}: ${d.ref}`);
  document.getElementById('log').textContent = recent.join('\n');
}
slider.oninput = () => { i = +slider.value; draw(); };
document.getElementById('play').onclick = () => { playing = !playing; document.getElementById('play').textContent = playing ? 'pause' : 'play'; if (playing) step(); };
function step(){ if (!playing) return; i = Math.min(S.length-1, i+1); slider.value = i; draw(); if (i < S.length-1) setTimeout(step, 40); else playing = false; }
window.onresize = () => { fit(); draw(); };
fit(); draw();
</script></body></html>
"""


def build(trace_path, out_path=None):
    with open(trace_path) as f:
        data = json.load(f)
    if not data.get('scene') or not data['scene'].get('n'):
        raise SystemExit('This trace has no scene geometry (made before the viewer); rerun the scene to get one')
    samples = data['samples']
    if len(samples) > MAX_FRAMES:
        # thin to at most MAX_FRAMES recorded moments (every k-th, first and last kept): a month of six
        # people is 50,000 moments and a 77 MB page; the thinned page shows the same days at coarser steps
        k = -(-len(samples) // MAX_FRAMES)
        samples = samples[::k] + ([samples[-1]] if (len(samples) - 1) % k else [])
    data = dict(args=data['args'], scene=data['scene'], samples=samples,
                decisions=data.get('decisions', []), gifts=data.get('gifts', []))
    out_path = out_path or os.path.join(os.path.dirname(trace_path), 'viewer.html')
    html = TEMPLATE.replace('__DATA__', json.dumps(data, separators=(',', ':')))
    with open(out_path, 'w') as f:
        f.write(html)
    print('wrote', out_path, round(os.path.getsize(out_path) / 1e6, 2), 'MB')
    return out_path


if __name__ == '__main__':
    build(sys.argv[1], sys.argv[2] if len(sys.argv) > 2 else None)
