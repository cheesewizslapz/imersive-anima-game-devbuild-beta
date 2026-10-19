#!/usr/bin/env python3
"""Bakes the 8 km habitat grid (wildlife, Oct 13, 2026): data/life/habitat_8k.json.
Same codes and flags as data/life/habitat.json (1 river, 2 lake, 3 stream, 4 pool, 10+biome dry; flags shore 4, trail 8,
steep 16, open 32, flat 64) but on an 8 m grid over the whole 8192 m world (x0 = z0 = -4096, 1024 x 1024 cells).
habitat_map.gd falls back to this where the old 4 m grid (hub, -2048..2047) has no cell.
Needs numpy and PIL. usage: python3 tools/wildlife/bake_habitat_8k.py"""
import json, zlib, base64, os, numpy as np
from PIL import Image
Image.MAX_IMAGE_PIXELS = None
R = os.path.join(os.path.dirname(__file__), '..', '..')
M = os.path.join(R, 'data/world8k/maps')
bio = np.array(Image.open(os.path.join(M, 'biome_8k_2048.png')))            # 4 m per px
hgt = np.array(Image.open(os.path.join(M, 'height_8k_2048_4cm.png'))).astype(np.float32) * 0.04
wm = np.array(Image.open(os.path.join(M, 'water_mask_8k_8192.png')))        # 1 m per px
N = 1024
bio8 = bio[::2, ::2]
# slope from the 4 m height, degrees
gy, gx = np.gradient(hgt, 4.0)
slope4 = np.degrees(np.arctan(np.hypot(gx, gy)))
# max slope of each 2x2 block of 4 m pixels (8 m cell)
s = slope4.reshape(N, 2, N, 2).max(axis=(1, 3))
# water: majority of the 8x8 pixel block, kind = most common non-zero value
blk = wm.reshape(N, 8, N, 8).transpose(0, 2, 1, 3).reshape(N, N, 64)
wet = (blk > 0).sum(axis=2)
kind = np.zeros((N, N), np.uint8)
for k in range(1, 6):
    kind = np.where(((blk == k).sum(axis=2) > 0) & (kind == 0) & (wet >= 32), k, kind)
wcode = np.array([0, 1, 2, 3, 4, 2], np.uint8)[kind]       # basin lake (5) -> lake
code = np.where(kind > 0, wcode, 10 + bio8).astype(np.uint8)
# a class that is water on the map but dry in the mask: mud reeds
code = np.where((kind == 0) & np.isin(bio8, [0, 1, 2, 18]), 10 + 4, code).astype(np.uint8)
dry = code >= 10
water = ~dry
# shore: dry cell touching water within 1 cell
wp = np.pad(water, 1)
near = np.zeros_like(water)
for dy in (-1, 0, 1):
    for dx in (-1, 0, 1):
        near |= wp[1 + dy:1 + dy + N, 1 + dx:1 + dx + N]
flags = np.zeros((N, N), np.uint8)
flags |= np.where(dry & near, 4, 0).astype(np.uint8)
flags |= np.where(dry & (bio8 == 11), 8, 0).astype(np.uint8)
flags |= np.where(dry & (s > 35), 16, 0).astype(np.uint8)
openish = np.isin(bio8, [3, 4, 10, 11, 12]) & (s < 12) & dry
flags |= np.where(openish, 32 | 64, 0).astype(np.uint8)
def pack(a): return base64.b64encode(zlib.compress(a.tobytes(), 9)).decode()
out = {"about": "8 km habitat grid for the ambient life spawner (wildlife, Oct 13, 2026); made by tools/wildlife/bake_habitat_8k.py. Cell (ci, cj) covers world x in [x0 + ci*cell_m, +cell_m), z likewise. Row-major (cj*cells+ci), zlib, base64. Codes and flags as habitat.json.",
       "cell_m": 8.0, "cells": N, "x0": -4096.0, "z0": -4096.0, "code_b64": pack(code), "flags_b64": pack(flags)}
json.dump(out, open(os.path.join(R, 'data/life/habitat_8k.json'), 'w'))
print('dry', dry.mean().round(3), 'steep', (flags & 16 > 0).mean().round(3), 'size KB', os.path.getsize(os.path.join(R, 'data/life/habitat_8k.json')) // 1024)
vals, cnt = np.unique(bio8[dry], return_counts=True)
print({int(v): round(float(c) / dry.sum(), 3) for v, c in zip(vals, cnt)})
