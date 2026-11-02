# Varesh facial surface restoration

Question: can the existing detailed face be restored without another cut-and-cap head or ear operation?

The prior transplant, blank-head Grab and source ear-slice routes failed visually. This experiment uses **surface projection onto the existing closed sculpt**, a different operation: no plane-cut transplant, no ear deletion and no invented primitive head. Existing Pigcraft source only; no new download or asset adoption.

## Sources opened 2026-10-31

- [Blender Shrinkwrap manual](https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/shrinkwrap.html): "The vertex group to control whether and how much each vertex is displaced to its target position." The manual describes nearest-surface and target-normal projection; projection modes have different limitations. Source was fetched and read directly after the web-reader failed.
- [Blender Lattice manual](https://docs.blender.org/manual/en/latest/modeling/modifiers/deform/lattice.html): "Like all modifiers, it is non-destructive." A limited vertex group and cage can preserve editable source geometry during broad proportion changes. Source fetched and read directly.
- Existing PC reference: licensed Pigcraft original face and sculpt5 body; original close-up and previous failure captures reopened. Thylacine source also inspected: cat-like features make it a poor target for this test.

## Procedure and checks

1. Load copies of the clean original PLY and sculpt5. Reproduce the saved neck transformation chain from the handoff on the reference only; verify alignment in side and three-quarter renders before projection. Do not assume the notes exactly reproduce every previous edit.
2. Restrict projection to the face, fade over a transition band; protect the ear-removal area, neck and whole body. Preserve topology. Reject large/unexplained movement or a sharp transition.
3. Inspect mouth, eyelids, nostrils and cheek in close-up. A closed mesh alone is insufficient: folds, pinches or softened expression fail.
4. If successful, add the already-specified separate Brand-Jaw plates, shutter and swept ears, then review the whole grey silhouette. Any broad adjustment uses a saved, inspectable cage. Do not add color to hide weak form.
5. At most two evaluated candidates. If both fail, stop this route and report the blocker. Rigging and game import follow a convincing reviewed grey model, never an attractive screenshot alone.

All proposed operation settings and fit choices are technical experiments, not new canon. No game result or visual success is claimed here.

## First candidate review

Projection restored visible nostrils, eyes and mouth on the retained body, but recovered an unwanted ear-root crater. Numerical checks passed (no protected movement; no nonmanifold edges), which did not catch that anatomical failure. The manual's vertex-group description and independent preflight identify the cause: the receiver mask does not restrict the target surface that can be hit. Second candidate restricts the reference to a facial patch and fades the receiver away from the ear/scalp. The reference-only patch is not joined to the creature. This is the one correction on this route, not approval to repeat it indefinitely.

The second projection no longer showed ear remnants. Independent visual review called it conditional progress: eye rims, mouth corner and transition roughness still need work. No protected vertices moved; maximum face displacement 8.34 mm. This is suitable for a reversible plate-placement experiment, not a completed face or rig.

## Plate-placement review

First assembly failed: the brow plane and flat cheek faces intersect the convex anatomy between their sampled boundary points. The shoulder plates and dorsal shingles also read as flat manufactured panels. Reopened side images locate the eye around Y .66 and nose around Y .70 in the source pose; reusing assumed old blockout landmarks places the brow too far back. The source muzzle is too short relative to the specified 0.084 m muzzle.

The one corrective assembly uses an inspectable lattice to move the eye/skull region back while holding the nose location, compresses the excessive skull depth toward the specified range, checks the entire brow footprint, and constructs curved scutes from interior surface samples. These coordinates are provisional technical fitting values, not owner design decisions. Test the lattice coordinate mapping before relying on these values. The assembly remains unapproved and must stop after a second failed visual review.
