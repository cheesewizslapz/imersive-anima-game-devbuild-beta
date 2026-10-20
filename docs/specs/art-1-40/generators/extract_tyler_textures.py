# Run on a COPY of Tyler's Anima_WoodlandSet_v9.blend (never the original).
# Saves the packed/generated textures as PNG so the art-track kit matches his look.
import bpy, sys, os
out = sys.argv[sys.argv.index("--") + 1]
os.makedirs(out, exist_ok=True)
want = ["T_Bark_Color", "T_Bark_Normal_F", "T_Fiber_Color", "T_Fiber_Normal", "T_Heartwood_Color",
        "T_Leaf2_Color", "T_Leaf_Normal_F", "T_Moss2_Color", "T_Moss2_Normal", "T_Vine2_Color",
        "T_GABlade2_Color", "T_GABlade2_Emit", "T_GABlade2_Normal", "T_PKSpike_Color", "T_PKSpike_Normal", "T_PKSpike_Emit"]
for name in want:
    im = bpy.data.images.get(name)
    if im is None:
        print("MISSING", name); continue
    im2 = im.copy()
    im2.filepath_raw = os.path.join(out, name + ".png")
    im2.file_format = "PNG"
    try:
        im2.save()
        print("SAVED", name, list(im.size))
    except Exception as e:
        # generated images without pixels in file: save_render fallback
        im.save_render(os.path.join(out, name + ".png"))
        print("SAVED_RENDER", name, e)
print("EXTRACT_DONE")
