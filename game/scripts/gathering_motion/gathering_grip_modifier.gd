extends SkeletonModifier3D
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## build-1-40 A3 (2026-10-20): ported from the woodland pilot (anima-visual-pilot/scripts/gathering_grip_modifier.gd, latest master incl.
## nonstop-1). The pilot's review command-line switches are frozen at their defaults (no OS.get_cmdline_user_args),
## and the pilot code style (untyped) is kept, so its typing warnings are silenced for this file only.

## Checkpoint 27 right-hand grip. Runs after the animation and after gathering_contact_modifier.gd.
## Four fingers close joint-by-joint until each phalanx meets the measured tool handle; the thumb is
## solved separately on its own opposing path (it is never driven by the finger curl). Hand-relative
## poses are solved once per tool because the tool is rigid in the hand. Set grip_mode="legacy" to keep
## the imported clip's fist and the checkpoint-26 tool placement.
var work
var grip_mode="fitted"
var poses={}        # family -> {bone_index: Quaternion}
var handles={}      # family -> {"centre":Vector3,"axis":Vector3,"radius":float} in hand space
var palm_normal=Vector3.ZERO
var weight=0.0
var applied_samples=0
const FINGER_RADIUS=.0065 # tuned against the rendered reference mesh (checkpoint 27 hand close-ups)
const FINGERS=["Index","Middle","Ring","Little"]
const LIMITS=[1.75,1.9,1.25]

func _bone(rig: Skeleton3D,name: String) -> int:return rig.find_bone("Right"+name)

static func measure_handle(root: Node3D) -> Dictionary:
	# build-1-40 C5: a tool whose handle is wrapped (Tyler's woodland hatchet / pickaxe: lashing knots bulge out of the
	# shaft) states its bare-shaft handle on the root (meta "handle": centre_tool, radius, vertices), so the fingers close
	# on the shaft and not on the widest knot. Tools without the meta are measured as before.
	if root.has_meta(&"handle"):
		return root.get_meta(&"handle")
	# Handle cross-section from the real imported mesh, below the head (tool-local Y is the shaft).
	var rows=[]
	for mesh in root.find_children("*","MeshInstance3D",true,false):
		var t=Transform3D.IDENTITY;var n: Node=mesh
		while n and n!=root:
			if n is Node3D:t=n.transform*t
			n=n.get_parent()
		for s in mesh.mesh.get_surface_count():
			for v in mesh.mesh.surface_get_arrays(s)[Mesh.ARRAY_VERTEX]:
				var p=t*v
				if p.y>-.11 and p.y<.22 and absf(p.x)<.06:rows.append(p)
	var mn=Vector2(9,9);var mx=Vector2(-9,-9)
	for p in rows:mn=Vector2(minf(mn.x,p.x),minf(mn.y,p.z));mx=Vector2(maxf(mx.x,p.x),maxf(mx.y,p.z))
	var half=(mx-mn)*.5
	return {"centre_tool":Vector3((mn.x+mx.x)*.5,0,(mn.y+mx.y)*.5),"radius":(half.x+half.y)*.5,"vertices":rows.size()}

func _palm_side(rig: Skeleton3D,animator: AnimationPlayer,clip_name: String,u: Vector3,d: Vector3) -> Vector3:
	var n0=u.cross(d).normalized()
	var clip=animator.get_animation(clip_name) if animator and animator.has_animation(clip_name) else null
	var chain=[_bone(rig,"MiddleProximal"),_bone(rig,"MiddleIntermediate"),_bone(rig,"MiddleDistal")]
	var rest_tip=_chain_tip(rig,chain,[])
	var qs=[]
	if clip:
		for b in chain:
			var found=-1
			for tr in clip.get_track_count():
				if clip.track_get_type(tr)==Animation.TYPE_ROTATION_3D and str(clip.track_get_path(tr)).ends_with(":"+rig.get_bone_name(b)):found=tr
			if found<0:qs=[];break
			qs.append(clip.rotation_track_interpolate(found,0.0))
	if qs.size()==3:
		var curled=_chain_tip(rig,chain,qs)
		return n0 if (curled-rest_tip).dot(n0)>=0 else -n0
	# Fallback: the thumb base sits on the palm side.
	var thumb=rig.get_bone_rest(_bone(rig,"ThumbMetacarpal")).origin
	return n0 if thumb.dot(n0)>=0 else -n0

func _chain_tip(rig: Skeleton3D,chain: Array,qs: Array) -> Vector3:
	var t=Transform3D.IDENTITY
	for i in chain.size():
		var rest=rig.get_bone_rest(chain[i])
		t=t*Transform3D(Basis(qs[i]) if qs.size()>i else rest.basis,rest.origin)
	return t*(rig.get_bone_rest(chain[chain.size()-1]).origin.normalized()*.022)

func _axis_distance(p: Vector3,h: Dictionary) -> float:
	var v=p-h.centre;return (v-h.axis*v.dot(h.axis)).length()

func fit(root: Node3D,family: String,animator: AnimationPlayer,clip_name: String) -> void:
	var rig=get_skeleton()
	var index=rig.get_bone_rest(_bone(rig,"IndexProximal")).origin
	var little=rig.get_bone_rest(_bone(rig,"LittleProximal")).origin
	var knuckles=Vector3.ZERO
	for f in FINGERS:knuckles+=rig.get_bone_rest(_bone(rig,f+"Proximal")).origin
	knuckles/=4.0
	var u=root.basis.y.normalized()
	var d=(knuckles-u*knuckles.dot(u)).normalized()
	palm_normal=_palm_side(rig,animator,clip_name,u,d)
	var m=measure_handle(root)
	var R=m.radius+FINGER_RADIUS
	var chains={}
	for f in FINGERS:
		var rest_b=[];var offs=[];var basis=Basis.IDENTITY
		for name in [f+"Proximal",f+"Intermediate",f+"Distal"]:
			var r=rig.get_bone_rest(_bone(rig,name));basis=basis*r.basis;rest_b.append(basis);offs.append(r.origin)
		chains[f]={"bones":[_bone(rig,f+"Proximal"),_bone(rig,f+"Intermediate"),_bone(rig,f+"Distal")],"rest_b":rest_b,"offs":offs,"tip":offs[2].normalized()*.022,"sign":_flex_sign(rest_b,offs,u)}
	# Natural power-grip proportions; the handle centre (in the plane across the shaft) is solved so the
	# phalanges lie on the measured handle surface without entering it or the palm.
	var best={"cost":1e9}
	var k=.55
	while k<=1.75:
		var pts2=[]
		for f in FINGERS:
			var c=chains[f]
			var pts=_finger_points(_curl(k),c.rest_b,c.offs,c.tip,u,c.sign)
			for i in range(2,pts.size()):pts2.append(Vector2(pts[i].dot(d),pts[i].dot(palm_normal)))
		var step=.003;var centre2=Vector2.ZERO;var found={"cost":1e9}
		for pass_index in 2:
			var span=12 if pass_index==0 else 4
			var base=Vector2(knuckles.dot(d)-.02,knuckles.dot(palm_normal)+.03) if pass_index==0 else found.c
			for i in range(-span,span+1):
				for j in range(-span,span+1):
					var c2=base+Vector2(i,j)*step
					if c2.y-knuckles.dot(palm_normal)<m.radius+.007:continue
					var cost=0.0
					for q in pts2:
						var e=(q-c2).length()-R
						cost+=e*e*(9.0 if e<0 else 1.0)
					if cost<found.cost:found={"cost":cost,"c":c2}
			step=.00075
		if found.cost<best.cost:best={"cost":found.cost,"k":k,"c":found.c}
		k+=.05
	var centre=u*knuckles.dot(u)+d*best.c.x+palm_normal*best.c.y
	root.position=centre-root.basis*m.centre_tool
	var h={"centre":centre,"axis":u,"radius":m.radius,"vertices":m.vertices,"curl_scale":best.k,"fit_cost":best.cost}
	handles[family]=h
	var pose={}
	for f in FINGERS:pose.merge(_close_finger(chains[f],h,best.k,f),true)
	pose.merge(_oppose_thumb(rig,h,u,d),true)
	poses[family]=pose

func _curl(k: float) -> Array:return [k*1.0,minf(k*1.1,LIMITS[1]),minf(k*.65,LIMITS[2])]

func _flex_sign(rest_b: Array,offs: Array,axis: Vector3) -> float:
	var tip=offs[2].normalized()*.022
	var plus=_finger_points([.25,0,0],rest_b,offs,tip,axis,1.0);var minus=_finger_points([-.25,0,0],rest_b,offs,tip,axis,1.0)
	return 1.0 if plus[plus.size()-1].dot(palm_normal)>=minus[minus.size()-1].dot(palm_normal) else -1.0

func _close_finger(c: Dictionary,h: Dictionary,k: float,name: String) -> Dictionary:
	# Per finger: adjust its own curl scale around the shared fit for its length, never entering the handle.
	var R=h.radius+FINGER_RADIUS;var best_k=k;var best_cost=1e9
	var kf=k-.4
	while kf<=k+.4:
		var pts=_finger_points(_curl(kf),c.rest_b,c.offs,c.tip,h.axis,c.sign);var cost=0.0
		for i in range(2,pts.size()):
			var e=_axis_distance(pts[i],h)-R;cost+=e*e*(25.0 if e<0 else 1.0)
		if cost<best_cost:best_cost=cost;best_k=kf
		kf+=.01
	var angles=_curl(best_k)
	var model=_finger_points(angles,c.rest_b,c.offs,c.tip,h.axis,c.sign)
	var gaps=[]
	for i in range(2,model.size()):gaps.append(_axis_distance(model[i],h)-R)
	finger_fit[name]={"sign":c.sign,"angles_deg":angles.map(func(x):return rad_to_deg(x)),"model_min_gap_m":gaps.min(),"model_max_gap_m":gaps.max(),"model_tip_gap_m":gaps[gaps.size()-1]}
	var out={};var cum=0.0;var prev=Basis.IDENTITY
	for i in 3:
		cum+=angles[i]*c.sign
		var g=Basis(h.axis,cum)*c.rest_b[i]
		out[c.bones[i]]=(prev.inverse()*g).orthonormalized().get_rotation_quaternion();prev=g
	return out

func _finger_points(angles: Array,rest_b: Array,offs: Array,tip_local: Vector3,axis: Vector3,sign: float) -> Array:
	var pts=[];var origin=offs[0];var cum=0.0
	for i in 3:
		cum+=angles[i]*sign
		var g=Basis(axis,cum)*rest_b[i]
		var seg=g*(offs[i+1] if i<2 else tip_local)
		for k in 4:pts.append(origin+seg*((k+1)/4.0))
		origin+=seg
	return pts

func _thumb_points(rig: Skeleton3D,p: Vector3,d: Vector3,u: Vector3) -> Dictionary:
	var mc=_bone(rig,"ThumbMetacarpal");var px=_bone(rig,"ThumbProximal");var ds=_bone(rig,"ThumbDistal")
	var r0=rig.get_bone_rest(mc);var r1=rig.get_bone_rest(px);var r2=rig.get_bone_rest(ds)
	var g0=Basis(d,p.x)*Basis(u,p.y)*r0.basis
	var j1=r0.origin+g0*r1.origin
	var rest1=g0*r1.basis
	var bend=(rest1*r2.origin).normalized().cross(palm_normal).normalized()
	if bend.length()<.5:bend=u
	var g1=Basis(bend,p.z)*rest1
	var j2=j1+g1*r2.origin
	var g2=Basis(bend,p.z*.9)*g1*r2.basis
	var tip=j2+g2*(r2.origin.normalized()*.022)
	var pts=[]
	for k in 4:pts.append(j1.lerp(j2,(k+1)/4.0));pts.append(j2.lerp(tip,(k+1)/4.0))
	return {"tip":tip,"pts":pts,"bases":[g0,g1,g2],"bones":[mc,px,ds]}

func _oppose_thumb(rig: Skeleton3D,h: Dictionary,u: Vector3,d: Vector3) -> Dictionary:
	# Opposition: the thumb wraps from the index side over the far face of the handle and rests on
	# the curled index/middle fingers. Its own 3-parameter search, independent of finger flexion.
	var target=h.centre+palm_normal*(h.radius+.013)-d*.008+u*.012
	var best=Vector3.ZERO;var best_cost=1e9
	var step=.2;var centre=Vector3.ZERO
	for pass_index in 2:
		var span=6 if pass_index==0 else 3
		for i in range(-span,span+1):
			for j in range(-span,span+1):
				for k in range(-span,span+1):
					var p=centre+Vector3(i,j,k)*step
					var t=_thumb_points(rig,p,d,u)
					var cost=t.tip.distance_to(target)
					for q in t.pts:cost+=maxf(0,h.radius+FINGER_RADIUS-_axis_distance(q,h))*6
					cost+=.004*(absf(p.x)+absf(p.y)+absf(p.z))
					if cost<best_cost:best_cost=cost;best=p
		centre=best;step=.05
	var t=_thumb_points(rig,best,d,u)
	var out={};var prev=Basis.IDENTITY
	for i in 3:out[t.bones[i]]=(prev.inverse()*t.bases[i]).orthonormalized().get_rotation_quaternion();prev=t.bases[i]
	thumb_fit={"params":[best.x,best.y,best.z],"tip_to_target_m":t.tip.distance_to(target)}
	return out
var thumb_fit={}
var finger_fit={}

var last_gaps={}
func measure_gaps() -> Dictionary:
	# Godot restores modifier output after the frame, so the gap is measured inside the modifier (see _measure).
	return last_gaps

func _measure() -> Dictionary:
	# Final modified pose, hand space: distance from each phalanx sample to the handle surface minus finger radius.
	var rig=get_skeleton();var family=work.family if work else ""
	if not handles.has(family):return {}
	var h=handles[family];var hand=_bone(rig,"Hand")
	var inv=rig.get_bone_global_pose(hand).affine_inverse()
	var out={}
	for f in FINGERS+["Thumb"]:
		var names=["ThumbMetacarpal","ThumbProximal","ThumbDistal"] if f=="Thumb" else [f+"Proximal",f+"Intermediate",f+"Distal"]
		var pts=[]
		for i in 3:
			var g=inv*rig.get_bone_global_pose(_bone(rig,names[i]))
			var end=(inv*rig.get_bone_global_pose(_bone(rig,names[i+1]))).origin if i<2 else g*(rig.get_bone_rest(_bone(rig,names[2])).origin.normalized()*.022)
			if f=="Thumb" and i==0:continue
			for k in 4:pts.append(g.origin.lerp(end,(k+1)/4.0))
		var gaps=pts.map(func(p):return _axis_distance(p,h)-h.radius-FINGER_RADIUS)
		out[f]={"tip_gap_m":gaps[gaps.size()-1],"min_gap_m":gaps.min()}
	return out

func _process_modification_with_delta(delta: float) -> void:
	if grip_mode!="fitted" or not work:return
	var target=1.0 if work.working and poses.has(work.family) else 0.0
	weight=move_toward(weight,target,delta/.12) if delta>0 else target
	if work.working and delta<=0:weight=target
	if weight<=.001 or not poses.has(work.family):return
	var rig=get_skeleton()
	for bone in poses[work.family]:
		rig.set_bone_pose_rotation(bone,rig.get_bone_pose_rotation(bone).slerp(poses[work.family][bone],weight))
	applied_samples+=1
	last_gaps=_measure()
