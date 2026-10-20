"""Contact sheet of icons for review: python -I sheet.py <out.png> <cols> <cell> <png> [png ...]
Each icon is shown on a mid-grey slot and at 48 px (in-HUD size) in its corner."""
import sys
from PIL import Image, ImageDraw
out, cols, cell = sys.argv[1], int(sys.argv[2]), int(sys.argv[3])
fs = sys.argv[4:]
rows = (len(fs) + cols - 1) // cols
W = Image.new("RGBA", (cols * cell, rows * (cell + 14)), (52, 56, 64, 255))
d = ImageDraw.Draw(W)
for i, f in enumerate(fs):
    im = Image.open(f).convert("RGBA")
    x = (i % cols) * cell; y = (i // cols) * (cell + 14)
    W.alpha_composite(im.resize((cell, cell), Image.LANCZOS), (x, y))
    sm = im.resize((48, 48), Image.LANCZOS)
    d.rectangle([x + cell - 52, y + cell - 52, x + cell - 2, y + cell - 2], fill=(24, 26, 30, 255))
    W.alpha_composite(sm, (x + cell - 51, y + cell - 51))
    d.text((x + 3, y + cell + 1), f.replace("\\", "/").split("/")[-1].replace("T_ICON_", "").replace(".png", "")[:26], fill=(220, 220, 220, 255))
W.save(out)
print("SHEET_DONE", len(fs))
