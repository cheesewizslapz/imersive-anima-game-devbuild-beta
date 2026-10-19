"""Smooth, resolution-independent wobble fields (sums of slanted sine waves with fixed random phases)."""
import numpy as np
def waves(X, Z, seed, wl_lo, wl_hi, k=6):
    r = np.random.default_rng(seed); out = 0.0
    for _ in range(k):
        wl = r.uniform(wl_lo, wl_hi); ang = r.uniform(0, np.pi); ph = r.uniform(0, 2 * np.pi)
        out = out + np.sin((X * np.cos(ang) + Z * np.sin(ang)) * 2 * np.pi / wl + ph)
    return out / np.sqrt(k / 2.0)          # roughly unit spread
def spine_warp(X, Z, amp=230.0):
    return X + amp * waves(X, Z, 101, 1100, 2600), Z + amp * waves(X, Z, 202, 1100, 2600)
