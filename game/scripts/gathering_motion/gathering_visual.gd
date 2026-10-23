extends Node3D
@warning_ignore_start("untyped_declaration", "unused_variable", "unused_parameter", "shadowed_variable", "shadowed_variable_base_class", "shadowed_global_identifier", "integer_division", "narrowing_conversion", "confusable_local_declaration", "confusable_local_usage", "standalone_ternary", "incompatible_ternary", "return_value_discarded", "unsafe_property_access", "unsafe_method_access", "unsafe_call_argument", "unsafe_cast", "inference_on_variant", "unassigned_variable")
## Single-handed catalogue tools. The rejected two-hand study is retained in the pilot's source/.
## build-1-40 A3 (2026-10-20): ported from the woodland pilot (anima-visual-pilot/scripts/gathering_visual.gd, latest
## master: checkpoint 27-32 grip/arc/body/wrist and nonstop-1). Game changes:
##  - `actor` is the gathering actor adapter (scripts/gathering_motion/gathering_actor.gd) over the game Player and its
##    avatar (rig = avatar.skeleton, animator = avatar.anim); the work clip is registered with the avatar and played with
##    avatar.play_action, so the avatar's locomotion state machine does not override it; facing goes through actor.face.
##  - motion_ok: the full chain (hand socket, body / contact / grip modifiers) needs every bone in REQUIRED_BONES. A body
##    without them keeps the gathering rules and yields and plays the game's own chop clip instead (fallback, reported).
##  - review switches frozen at their defaults (grip fitted, arc tool_arcs, body weight, axe facing fixed).
##  - the contact feedback is made once by the actor (parented to the homestead) and handed in.
## build-1-40 C5 (2026-10-20, PROVISIONAL): the belt shows Tyler's woodland hatchet (GatherAxe) and pickaxe instead of the
## pilot's catalogue axe and pick (data/campaign/catalog/woodland_set.json "belt": source grip point -> origin, +Y up the
## haft, edge / point toward +X, scale 0.7 to the catalogue tools' length so the tuned work motion still fits). Their own
## materials are kept (no catalogue reskin). Each tool's strike point is tips[kind] (tip_for), which the contact modifier
## reads instead of its old fixed catalogue numbers. When a woodland file is missing the catalogue tool comes back.
var actor
var tool: Node3D
var family=""
var working=false
var clock=0.0
var samples=0
var cycles=0
var last_cycle=-1
var tools={}
var socket: BoneAttachment3D
var attachment_samples=0
var max_attachment_error=0.0
var active_clip=""
var contact_surface={}
var contact_modifier
var feedback
var action_serial=0
var grip_modifier
var grip_mode="fitted"
var arc_mode="tool_arcs"
var body_mode="weight"
var body_modifier
## false = this body lacks a bone the motion chain needs: the game's own work clip plays instead (see missing_bones).
var motion_ok=false
var missing_bones: Array[String]=[]
var fallback_clip=""
const WORK_CLIP="profession/OneHandWork"
const WORK_NAME="OneHandWork"
const CYCLE_S=1.45
const TOOL_PATHS={"AXE":"res://assets/gathering/tools/catalogue_axe_working.glb","PICK":"res://assets/gathering/tools/catalogue_pick_working.glb"}
const RESKIN="res://shaders/homestead/catalogue_tool_reskin.gdshader"
## C5: the catalogue tools' strike points (tool frame), used when a catalogue tool is on the belt.
const CATALOGUE_TIPS={"AXE":Vector3(.115,.44,0),"PICK":Vector3(.254,.50,0)}
const WoodlandSet := preload("res://scripts/campaign/woodland_set.gd")
## C5: kind -> strike point in the tool frame of the tool actually built; kind -> "woodland" / "catalogue".
var tips={}
var tool_sources={}
const REQUIRED_BONES: Array[String]=["Hips","Spine","Chest","UpperChest","Neck","Head","RightShoulder","RightUpperArm","RightLowerArm","RightHand",
	"LeftUpperArm","LeftUpperLeg","LeftLowerLeg","LeftFoot","RightUpperLeg","RightLowerLeg","RightFoot",
	"RightThumbMetacarpal","RightThumbProximal","RightThumbDistal","RightIndexProximal","RightIndexIntermediate","RightIndexDistal",
	"RightMiddleProximal","RightMiddleIntermediate","RightMiddleDistal","RightRingProximal","RightRingIntermediate","RightRingDistal",
	"RightLittleProximal","RightLittleIntermediate","RightLittleDistal"]
## The game's own work clips (data/skills/nodes.json "clips"), first one the body has wins (fallback only).
const FALLBACK_CLIPS=["TreeChopping_Loop","TreeChopping","Sword_Regular_C","Sword_Regular_A"]

func setup(work_actor, contact_feedback=null) -> void:
	actor=work_actor;feedback=contact_feedback
	missing_bones=[]
	if actor.rig==null:missing_bones=["(no skeleton)"]
	else:
		for b in REQUIRED_BONES:
			if actor.rig.find_bone(b)<0:missing_bones.append(b)
	motion_ok=missing_bones.is_empty() and actor.animator!=null and actor.animator.has_animation("ual1/Sword_Attack") and actor.animator.has_animation("ual1/Idle")
	if not motion_ok:
		for c in FALLBACK_CLIPS:
			if actor.has_clip(c):fallback_clip=c;break
		return
	_build_work_clip()
	actor.register_clip(WORK_NAME,WORK_CLIP)
	socket=BoneAttachment3D.new();socket.name="ProfessionRightHand";socket.bone_name="RightHand";actor.rig.add_child(socket)
	for kind in ["AXE","PICK"]:
		var built=belt_tool(kind)
		var root=built.node;root.visible=false;socket.add_child(root);tools[kind]=root;tips[kind]=built.tip;tool_sources[kind]=built.source
		for mesh in root.find_children("*","MeshInstance3D",true,false):
			mesh.layers=actor.avatar_layers()
			if built.source!="catalogue":continue
			for surface in mesh.mesh.get_surface_count():
				var old=mesh.get_active_material(surface)
				if old is StandardMaterial3D and old.albedo_texture:
					var material=ShaderMaterial.new();material.shader=load(RESKIN)
					material.set_shader_parameter("colour_map",old.albedo_texture)
					material.set_shader_parameter("surface_map",old.roughness_texture if old.roughness_texture else old.metallic_texture)
					material.set_shader_parameter("normal_map",old.normal_texture)
					mesh.set_surface_override_material(surface,material)
		_align_grip(root)
	# Order matters: animation -> body weight (hips/torso/legs) -> arm/wrist arc -> fingers.
	body_modifier=load("res://scripts/gathering_motion/gathering_body_modifier.gd").new();body_modifier.work=self;actor.rig.add_child(body_modifier)
	contact_modifier=load("res://scripts/gathering_motion/gathering_contact_modifier.gd").new();contact_modifier.work=self;actor.rig.add_child(contact_modifier)
	contact_modifier.arc_mode=arc_mode;contact_modifier.body=body_modifier
	grip_modifier=load("res://scripts/gathering_motion/gathering_grip_modifier.gd").new();grip_modifier.work=self;grip_modifier.grip_mode=grip_mode;actor.rig.add_child(grip_modifier)
	for kind in tools:grip_modifier.fit(tools[kind],kind,actor.animator,WORK_CLIP)

## C5: the in-hand tool for a family, outside the tree: {"node", "tip" (strike point, tool frame), "source"}.
## Tyler's woodland tool when its file exists (woodland_set.json "belt"), else the pilot catalogue tool.
static func belt_tool(kind: String) -> Dictionary:
	var fit: Dictionary=WoodlandSet.belt_fit(kind)
	if not fit.is_empty():
		var ps=load(str(fit.path)) as PackedScene
		var model=ps.instantiate() as Node3D if ps else null
		if model:
			for ap in model.find_children("*","AnimationPlayer",true,false):ap.autoplay="";ap.stop()
			var s=float(fit.get("scale",1.0));var basis=Basis(Vector3.UP,deg_to_rad(float(fit.get("yaw_deg",0.0))))
			var g=Vector3(float(fit.grip[0]),float(fit.grip[1]),float(fit.grip[2]));var t=Vector3(float(fit.tip[0]),float(fit.tip[1]),float(fit.tip[2]))
			model.transform=Transform3D(basis.scaled(Vector3.ONE*s),-(basis*(g*s)));model.name="Model"
			var root=Node3D.new();root.name="Woodland_"+kind;root.add_child(model)
			root.set_meta(&"art_id",str(fit.get("art_id","")));root.set_meta(&"accepted",false)
			# The wrapped haft's lashing knots would read as a 5-6 cm handle: the grip fit uses the bare shaft instead.
			if fit.has("handle_radius"):
				var raw: Dictionary=(load("res://scripts/gathering_motion/gathering_grip_modifier.gd") as GDScript).call("measure_handle",root)
				root.set_meta(&"handle",{"centre_tool":Vector3.ZERO,"radius":float(fit.handle_radius),"vertices":int(raw.get("vertices",0)),"measured_radius":float(raw.get("radius",0.0)),"measured_centre":raw.get("centre_tool",Vector3.ZERO)})
			return {"node":root,"tip":basis*((t-g)*s),"source":"woodland"}
	var root=load(TOOL_PATHS[kind]).instantiate();root.name="Veyrite_"+kind
	# Checkpoint 29: the catalogue axe's cutting edge is on model -X; the strike point and arc solve use tool +X,
	# so the axe mesh turns 180 deg about its shaft.
	if kind=="AXE":
		for child in root.get_children():
			if child is Node3D:child.transform=Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)*child.transform
	return {"node":root,"tip":CATALOGUE_TIPS[kind],"source":"catalogue"}

## C5: the strike point of the tool this visual built for `kind` (tool frame); catalogue numbers before setup.
func tip_for(kind: String) -> Vector3:
	return tips.get(kind,CATALOGUE_TIPS.get(kind,CATALOGUE_TIPS["PICK"]))

func _build_work_clip() -> void:
	if actor.animator.has_animation(WORK_CLIP):return
	# Local adaptation only: preserve the imported source library and its combat clips.
	# Planted idle legs/hips and free off-hand replace the rejected combat lunge.
	var source=actor.animator.get_animation("ual1/Sword_Attack")
	var idle=actor.animator.get_animation("ual1/Idle")
	var clip=source.duplicate(true)
	for track in clip.get_track_count():
		var path=clip.track_get_path(track)
		var bone=str(path).get_slice(":",1)
		var idle_track=idle.find_track(path,clip.track_get_type(track))
		if idle_track<0:continue
		var planted=bone=="Hips" or "Leg" in bone or "Foot" in bone or "Toes" in bone or bone.begins_with("Left")
		var body=bone in ["Chest","UpperChest","Neck","Head"]
		# Weight mode: the torso and working clavicle hold the idle pose; gathering_body_modifier.gd adds all torso motion.
		if body_mode=="weight" and bone in ["Spine","Chest","UpperChest","Neck","Head","RightShoulder"]:planted=true;body=false
		for key in clip.track_get_key_count(track):
			var time=clip.track_get_key_time(track,key)
			if clip.track_get_type(track)==Animation.TYPE_ROTATION_3D:
				var rest=idle.rotation_track_interpolate(idle_track,fmod(time,idle.length))
				if planted:clip.track_set_key_value(track,key,rest)
				elif body:clip.track_set_key_value(track,key,rest.slerp(clip.track_get_key_value(track,key),.28))
			elif planted and clip.track_get_type(track)==Animation.TYPE_POSITION_3D:
				clip.track_set_key_value(track,key,idle.position_track_interpolate(idle_track,0))
	# Return to precisely the first pose instead of snapping at the loop boundary.
	for track in clip.get_track_count():
		var first=clip.track_get_key_value(track,0)
		var start=clip.length*.78
		for key in clip.track_get_key_count(track):
			var time=clip.track_get_key_time(track,key)
			if time<start:continue
			var blend=smoothstep(start,clip.length,time)
			var value=clip.track_get_key_value(track,key)
			if value is Quaternion:clip.track_set_key_value(track,key,value.slerp(first,blend))
			elif value is Vector3:clip.track_set_key_value(track,key,value.lerp(first,blend))
		if clip.track_get_type(track) in [Animation.TYPE_ROTATION_3D,Animation.TYPE_POSITION_3D,Animation.TYPE_SCALE_3D]:clip.track_insert_key(track,clip.length,first)
	clip.loop_mode=Animation.LOOP_LINEAR
	var library=AnimationLibrary.new();library.add_animation("OneHandWork",clip)
	actor.animator.add_animation_library("profession",library)

func _align_grip(root: Node3D) -> void:
	var rig=actor.rig
	var index=rig.get_bone_rest(rig.find_bone("RightIndexProximal")).origin
	var little=rig.get_bone_rest(rig.find_bone("RightLittleProximal")).origin
	var middle=rig.get_bone_rest(rig.find_bone("RightMiddleProximal")).origin
	var shaft=(index-little).normalized()
	var forward=(middle-shaft*middle.dot(shaft)).normalized()
	root.basis=Basis(forward,shaft,forward.cross(shaft)).orthonormalized()
	root.position=middle.normalized()*.055

func stop() -> void:
	if not working:return
	working=false;active_clip="";contact_surface={}
	for node in tools.values():
		if is_instance_valid(node):node.visible=false
	if actor:actor.stop_work()

func update_work(delta: float,node: Dictionary,implement: Dictionary,surface: Dictionary={}) -> void:
	if node.is_empty() or implement.is_empty() or actor==null:return
	var kind=str(node.contract.tool_rule.required_family)
	if motion_ok and (not tools.has(kind) or not actor.animator.has_animation(WORK_CLIP)):return
	if not working:
		working=true;clock=0;last_cycle=-1;action_serial+=1
		if motion_ok:
			actor.animator.get_animation(WORK_CLIP).loop_mode=Animation.LOOP_LINEAR
			actor.start_work(WORK_NAME,actor.animator.get_animation(WORK_CLIP).length/CYCLE_S)
			active_clip=WORK_CLIP
		else:
			actor.start_work(fallback_clip,1.0)
			active_clip=fallback_clip
	family=kind;contact_surface=surface
	if motion_ok:
		tool=tools[kind]
		for key in tools:tools[key].visible=key==kind
	clock+=delta
	var direction=node.root.global_position-actor.global_position;direction.y=0
	actor.face(direction)
	var cycle=int(clock/CYCLE_S)
	if cycle!=last_cycle:
		cycles+=1;last_cycle=cycle
		# Fallback bodies have no contact modifier to time the strike: one debris burst per swing cycle.
		if not motion_ok and feedback and not surface.is_empty():feedback.emit_shards(surface,kind,action_serial*7919+cycle)
	if motion_ok:
		var right=actor.rig.find_bone("RightHand")
		var expected=actor.rig.global_transform*actor.rig.get_bone_global_pose(right)
		if socket:max_attachment_error=maxf(max_attachment_error,socket.global_position.distance_to(expected.origin));attachment_samples+=1
	samples+=1

## Frees the hand socket, tools and modifiers (the actor calls this before a rebuilt avatar gets a new visual).
func teardown() -> void:
	for n in [socket,body_modifier,contact_modifier,grip_modifier]:
		if n and is_instance_valid(n):n.queue_free()
	tools={};socket=null;body_modifier=null;contact_modifier=null;grip_modifier=null
