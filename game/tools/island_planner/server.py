"""Local-only placement planner. Saves drafts; never changes the running game."""
from http.server import ThreadingHTTPServer, BaseHTTPRequestHandler
from pathlib import Path
import json, math, os, tempfile, argparse

HERE = Path(__file__).resolve().parent
DRAFT = HERE / 'island-layout-draft.json'
LIMIT = 300_000

def validate(data):
    source = json.loads((HERE / 'scene.json').read_text(encoding='utf-8'))
    expected = {p['id'] for p in source['islands']}
    if not isinstance(data, dict) or data.get('version') != 1:
        raise ValueError('Unsupported layout format')
    islands = data.get('islands')
    if not isinstance(islands, list) or len(islands) != len(expected):
        raise ValueError('The draft must contain all 31 islands')
    ids = []
    clean = []
    for p in islands:
        if not isinstance(p, dict) or p.get('id') not in expected:
            raise ValueError('Unknown island')
        ids.append(p['id'])
        q = {'id': p['id']}
        for axis in ('x', 'y', 'z'):
            value = p.get(axis)
            if type(value) not in (int, float) or not math.isfinite(value):
                raise ValueError('Coordinates must be finite numbers')
            if not (-12000 <= value <= 12000) or (axis == 'y' and value < -500):
                raise ValueError('Coordinate outside planner limits')
            q[axis] = round(value, 1)
        q['note'] = str(p.get('note', ''))[:1000]
        clean.append(q)
    if set(ids) != expected or len(set(ids)) != len(ids):
        raise ValueError('Missing or duplicate island')
    edges = data.get('connections', [])
    if not isinstance(edges, list) or len(edges) > 150:
        raise ValueError('Too many vine connections')
    connections, seen = [], set()
    for edge in edges:
        if not isinstance(edge, dict): raise ValueError('Invalid connection')
        a, b = edge.get('from'), edge.get('to')
        if a not in expected or b not in expected or a == b:
            raise ValueError('Invalid vine endpoint')
        key = tuple(sorted((a, b)))
        if key in seen: continue
        seen.add(key)
        connections.append({'from': a, 'to': b, 'kind': 'natural_and_anima'})
    buffer = data.get('tree_clearance', 1500)
    if type(buffer) not in (int, float) or not math.isfinite(buffer) or not 300 <= buffer <= 4000:
        raise ValueError('Tree clearance must be 300–4000 metres')
    return {'version': 1, 'status': 'draft_for_review', 'coordinate_system': source['coordinate_system'],
            'source_snapshot': source['generated_at'], 'tree_clearance': buffer,
            'islands': clean, 'connections': connections,
            'art_direction': 'Richer otherworldly plant growth and glow; interwoven natural/anima vines. Islands away from tree. No city building until story is ready.'}

class Handler(BaseHTTPRequestHandler):
    def reply(self, status, data, kind='application/json'):
        raw = data if isinstance(data, bytes) else json.dumps(data).encode()
        self.send_response(status)
        self.send_header('Content-Type', kind + '; charset=utf-8')
        self.send_header('Content-Length', str(len(raw)))
        self.send_header('Cache-Control', 'no-store')
        self.send_header('X-Content-Type-Options', 'nosniff')
        self.end_headers()
        self.wfile.write(raw)

    def do_GET(self):
        if self.path in ('/', '/index.html'):
            return self.reply(200, (HERE / 'index.html').read_bytes(), 'text/html')
        if self.path == '/api/scene':
            return self.reply(200, (HERE / 'scene.json').read_bytes())
        if self.path == '/api/draft':
            return self.reply(200, json.loads(DRAFT.read_text()) if DRAFT.exists() else None)
        self.reply(404, {'error': 'Not found'})

    def do_POST(self):
        if self.path != '/api/draft': return self.reply(404, {'error': 'Not found'})
        # Reject browser requests originating from another website.
        origin = self.headers.get('Origin')
        if origin and origin != 'http://' + self.headers.get('Host', ''):
            return self.reply(403, {'error': 'Local planner requests only'})
        try:
            size = int(self.headers.get('Content-Length', '0'))
            if not 0 < size <= LIMIT: raise ValueError('Invalid request size')
            clean = validate(json.loads(self.rfile.read(size)))
            if DRAFT.exists(): (HERE / 'island-layout-draft.previous.json').write_bytes(DRAFT.read_bytes())
            fd, name = tempfile.mkstemp(prefix='draft-', suffix='.tmp', dir=HERE)
            try:
                with os.fdopen(fd, 'w', encoding='utf-8') as f: json.dump(clean, f, indent=2)
                os.replace(name, DRAFT)
            finally:
                if os.path.exists(name): os.unlink(name)
            self.reply(200, {'ok': True, 'path': str(DRAFT)})
        except (ValueError, TypeError, KeyError) as exc:
            self.reply(400, {'error': str(exc)})

if __name__ == '__main__':
    parser = argparse.ArgumentParser()
    parser.add_argument('--port', type=int, default=8765)
    args = parser.parse_args()
    print(f'Island planner: http://127.0.0.1:{args.port}', flush=True)
    ThreadingHTTPServer(('127.0.0.1', args.port), Handler).serve_forever()
