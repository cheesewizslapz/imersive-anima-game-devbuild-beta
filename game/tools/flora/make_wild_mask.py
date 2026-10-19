"""Wild flora mask for the whole 8 km map (world-build, Oct 13 2026).
Writes data/world8k/maps/wild_mask_1024.bin: 1024 x 1024 cells (8 m each, row 0 = north, world x/z from -4096),
4 bytes per cell: R tree density, G undergrowth density, B rock density (0..255, from scatter_8k_4096.png),
A biome id (biome_8k_2048.png). Water cells (water_mask_8k_8192.png) get R = G = B = 0.
Read at runtime by scripts/flora/wild_flora.gd. Re-run after the scatter, biome or water maps change."""
import os, numpy as np
from PIL import Image
ROOT = os.path.dirname(os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
M = os.path.join(ROOT, 'data', 'world8k', 'maps')
sc = np.array(Image.open(os.path.join(M, 'scatter_8k_4096.png')).convert('RGB')).astype(np.float32)
sc = sc.reshape(1024, 4, 1024, 4, 3).mean(axis=(1, 3))
bi = np.array(Image.open(os.path.join(M, 'biome_8k_2048.png')))[::2, ::2]
wm = np.array(Image.open(os.path.join(M, 'water_mask_8k_8192.png'))).reshape(1024, 8, 1024, 8).max(axis=(1, 3))
out = np.zeros((1024, 1024, 4), np.uint8)
out[..., :3] = np.clip(sc, 0, 255).astype(np.uint8)
out[..., 3] = bi.astype(np.uint8)
out[wm > 0, :3] = 0
out[np.isin(bi, [0, 1, 2, 16, 18]), :3] = 0
open(os.path.join(M, 'wild_mask_1024.bin'), 'wb').write(out.tobytes())
print('ok', out.shape, out[..., 1].mean(), np.bincount(bi.ravel())[:19])
