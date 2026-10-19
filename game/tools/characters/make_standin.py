# make_standin.py: the stand-in character body (avatar helper, Oct 11, 2026).
# Turns the shared base body (Superhero_Male_FullBody.gltf + .bin, CC0, on the shared UAL skeleton) into one
# clean GLB for the game: no textures (the .gltf points at PNGs that are not shipped), flat colours, and the
# Anima tags (look="toon", gi="off") so the import rules give it the toon look. The avatar tints the skin per
# character from its record until the real model exists.
# usage: python3 -I make_standin.py <Superhero_Male_FullBody.gltf> <out.glb>
import json, struct, sys, os

src, out = sys.argv[1], sys.argv[2]
g = json.load(open(src))
bin_path = os.path.join(os.path.dirname(src), g["buffers"][0]["uri"])
blob = open(bin_path, "rb").read()

for k in ("images", "textures", "samplers"):
    g.pop(k, None)
for k in ("extensionsUsed", "extensionsRequired"):
    if k in g:
        g[k] = [e for e in g[k] if e != "KHR_texture_transform" and e != "KHR_materials_emissive_strength"]
        if not g[k]:
            g.pop(k)
colours = {"MI_Superhero_Male": ("toon_skin", [0.82, 0.82, 0.82, 1.0]),
           "MI_Hair_1": ("toon_brow", [0.12, 0.10, 0.10, 1.0]),
           "MI_Eyes": ("toon_eyes", [0.95, 0.95, 0.92, 1.0])}
for m in g.get("materials", []):
    name, col = colours.get(m.get("name"), ("toon_part", [0.7, 0.7, 0.7, 1.0]))
    m.clear()
    m["name"] = name
    m["pbrMetallicRoughness"] = {"baseColorFactor": col, "metallicFactor": 0.0, "roughnessFactor": 1.0}
for n in g["nodes"]:
    if "mesh" in n:
        thin = n.get("name") in ("Eyebrows", "Eyes")
        n["extras"] = {"look": "toon", "gi": "off"}
        if thin:
            n["extras"]["outline"] = 0
g["buffers"] = [{"byteLength": len(blob)}]
js = json.dumps(g, separators=(",", ":")).encode()
js += b" " * ((4 - len(js) % 4) % 4)
blob += b"\0" * ((4 - len(blob) % 4) % 4)
total = 12 + 8 + len(js) + 8 + len(blob)
with open(out, "wb") as f:
    f.write(struct.pack("<III", 0x46546C67, 2, total))
    f.write(struct.pack("<II", len(js), 0x4E4F534A)); f.write(js)
    f.write(struct.pack("<II", len(blob), 0x004E4942)); f.write(blob)
print("standin written", out, total, "bytes")
