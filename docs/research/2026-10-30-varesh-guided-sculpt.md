# Varesh guided sculpt: brush placement and isolation

The first guided Grab strokes produced a bulge on the cheek instead of a longer muzzle. The output failed close-up review and is not a game asset. A vertex-index comparison confirmed the stroke moved a small region on the side of the face, so a successful operator result alone was misleading.

[Blender's 5.2 sculpt brush manual](https://docs.blender.org/manual/en/5.2/sculpt_paint/sculpting/brushes/brushes.html), opened 2026-10-30, describes Grab 2D as using a projected falloff for broader forms; Grab Silhouette affects surfaces facing sideways to the view. This suggests trying a wider projected Grab on the actual front of the muzzle, instead of pulling the cheek. That is a testable proposal, not proof it will yield good anatomy.

The disposable hidden windowed Blender test did produce measurable movement without taking over the user's screen. The previous background process crashed on a similar probe; do not reuse that background approach. The second guided attempt started from the original protected sculpt and was reviewed in multiple views: the cheek bulge was avoided, but the head remained blank and blunt. It failed the design review. No rig, topology, animation or game integration is proven here.

## Source-face route

Both guided blank-head attempts failed visual review, so this route switched to the already-licensed original animal surface. The first mask-slice test preserved eyes and mouth but cut only the tops of the ears, leaving obvious flat caps; it still looked like a hyena, not Varesh. The original source render was examined from side, front and top, and mesh points in the visible ear region were measured before a revised mask. The [Blender sculpt masking manual](https://docs.blender.org/manual/en/latest/sculpt_paint/sculpting/introduction/visibility_masking_face_sets.html), opened in the prior research pass, describes masks as restricting sculpt operations. A mask does not prove an anatomical boundary or a believable cap. The revised test left large faceted side patches and remained visibly hyena-like: second failure, so stop this route. No new source was downloaded.
