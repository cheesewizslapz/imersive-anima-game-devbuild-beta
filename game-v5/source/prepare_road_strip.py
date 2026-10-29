"""First-playable S3 (2026-10-29): cut the STAND-IN road strip height field from the canon terrain fit.

The installed pilot patch (data/terrain.f32) covers local -140..180 m on both axes; the opening's ROAD, ESCORT,
TOWN and INN sites lie past it. This writes a separate height field for local x 180..500, z 100..380 (1 m spacing),
cut from the same canon height.npy with the same origin as source/prepare_visual_pilot.py, so the two meet on the
same samples at x = 180. The pilot patch and its files are not touched.

Usage (from the game folder): python -I source/prepare_road_strip.py <path to canon production/terrain-fit/height.npy>
Writes data/road_strip.f32 (little-endian float32, row-major z then x) and data/road_strip.json.
"""
import json
import sys
from pathlib import Path

import numpy as np

ORIGIN = [-1496.0, -14.354, 904.0]   # same as data/pilot.json origin_world_xyz
X0, Z0 = 180, 100                   # local metres
W, D = 321, 281                     # samples (x 180..500, z 100..380)
HALF = 4096                         # height.npy index of world 0 (as prepare_visual_pilot.py)


def main() -> int:
    src = Path(sys.argv[1])
    game = Path(__file__).resolve().parent.parent
    pilot = json.loads((game / 'data/pilot.json').read_text(encoding='utf-8'))
    assert pilot['origin_world_xyz'] == ORIGIN, 'pilot origin changed; re-check the strip cut'
    h = np.load(src, mmap_mode='r')
    wx0 = int(X0 + ORIGIN[0]) + HALF
    wz0 = int(Z0 + ORIGIN[2]) + HALF
    cut = np.asarray(h[wz0:wz0 + D, wx0:wx0 + W], dtype='<f4') - np.float32(ORIGIN[1])
    assert cut.shape == (D, W) and np.isfinite(cut).all()
    # Seam check: column 0 of the strip must equal the pilot patch's last column (x = 180) on the shared rows.
    patch = np.fromfile(game / 'data/terrain.f32', dtype='<f4').reshape(pilot['patch_size'], pilot['patch_size'])
    px0, pz0 = pilot['patch_origin_local_xz']
    shared = range(Z0 - int(pz0), pilot['patch_size'])
    seam = max(abs(float(patch[r, -1]) - float(cut[r - (Z0 - int(pz0)), X0 - int(px0) - (pilot['patch_size'] - 1)])) for r in shared)
    cut.tofile(game / 'data/road_strip.f32')
    (game / 'data/road_strip.json').write_text(json.dumps({
        'note': 'STAND-IN road strip for first-playable S3. Cut from canon production/terrain-fit/height.npy, same origin as data/pilot.json. PROVISIONAL ground until Tyler decides on re-cutting the main patch.',
        'origin_local_xz': [X0, Z0], 'width': W, 'depth': D, 'spacing_m': 1,
        'min_y': float(cut.min()), 'max_y': float(cut.max()), 'seam_max_diff_m': seam}, indent=1), encoding='utf-8')
    print('road strip', cut.shape, 'y', float(cut.min()), float(cut.max()), 'seam', seam)
    return 0


if __name__ == '__main__':
    raise SystemExit(main())
