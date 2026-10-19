"""Read-only GLB inventory for a limited visual-production audit."""
import json, struct
from pathlib import Path

ROOT = Path(r'C:\LocalStudio\GameEngine\immersive-anima-v4.3')
OUT = Path(__file__).parent
FILES = [
    'assets/creatures_v4/world_boss_dragon.glb',
    'assets/creatures_v4/world_boss_demon.glb',
    'assets/creatures_v4/ember_gator.glb',
    'assets/characters/korvax/korvax.glb',
    'assets/characters/warrior_orange/warrior_orange.glb',
]
report=[]
for rel in FILES:
    path=ROOT/rel
    with path.open('rb') as f:
        magic,version,length=struct.unpack('<III',f.read(12))
        if magic != 0x46546c67 or version != 2:
            raise ValueError(str(path))
        size,kind=struct.unpack('<II',f.read(8))
        if kind != 0x4e4f534a:
            raise ValueError('First chunk is not JSON')
        doc=json.loads(f.read(size))
    primitives=[p for m in doc.get('meshes',[]) for p in m['primitives']]
    accessors=doc.get('accessors',[])
    triangles=0
    for p in primitives:
        if p.get('mode',4)==4:
            triangles+=accessors[p['indices']]['count']//3 if 'indices' in p else accessors[p['attributes']['POSITION']]['count']//3
    row=dict(path=str(path), bytes=path.stat().st_size, meshes=len(doc.get('meshes',[])),
             primitives=len(primitives), triangle_list_triangles=triangles,
             materials=len(doc.get('materials',[])), images=len(doc.get('images',[])),
             textures=len(doc.get('textures',[])), skins=len(doc.get('skins',[])),
             animation_count=len(doc.get('animations',[])),
             animation_names=[a.get('name','unnamed') for a in doc.get('animations',[])],
             primitives_with_uv0=sum('TEXCOORD_0' in p['attributes'] for p in primitives),
             primitives_with_normals=sum('NORMAL' in p['attributes'] for p in primitives),
             primitives_with_tangents=sum('TANGENT' in p['attributes'] for p in primitives),
             material_names=[m.get('name','unnamed') for m in doc.get('materials',[])],
             normal_mapped_materials=sum('normalTexture' in m for m in doc.get('materials',[])),
             basecolor_textured_materials=sum('baseColorTexture' in m.get('pbrMetallicRoughness',{}) for m in doc.get('materials',[])),
             image_uris=[i.get('uri','<embedded bufferView>') for i in doc.get('images',[])])
    report.append(row)
(OUT/'asset-inspection.json').write_text(json.dumps(report,indent=2),encoding='utf-8')
for r in report:
    print(Path(r['path']).name, {k:r[k] for k in ['triangle_list_triangles','primitives','materials','images','primitives_with_uv0','animation_count','normal_mapped_materials']})
