extends Node3D
## Single-handed catalogue tools. The rejected two-hand study is retained in source/.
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
## Checkpoint 27 switches. "legacy" / "sword_clip" restore the checkpoint-26 grip and arc exactly.
var grip_mode="fitted"
var arc_mode="tool_arcs"
## Checkpoint 28 switch. "weight" adds code-driven hips/torso weight and planted-foot leg IK; "arm_only" is checkpoint 27 exactly.
var body_mode="weight"
var body_modifier
const WORK_CLIP="profession/OneHandWork"
## 2026-10-29 (Tyler: "just get a working animation"): the axe plays the plain UAL TreeChopping clip that ships
## inside mannequin_grey.glb, with the code arc/body/grip modifiers switched off while it plays.
## "-- --chop-legacy" restores the code-posed chop on OneHandWork.
const CHOP_CLIP="chop/TreeChopping"
var plain_chop=false
const PLAIN_CHOP_STANCE=.56

func setup(player) -> void:
	actor=player
	# Review switch: run with "-- --grip-legacy" to restore the checkpoint-26 grip and sword-clip arc.
	if OS.get_cmdline_user_args().has("--grip-legacy"):grip_mode="legacy";arc_mode="sword_clip";body_mode="arm_only"
	# Review switch: run with "-- --body-legacy" to restore the checkpoint-27 body (sword-clip torso at 28%, no weight shift).
	if OS.get_cmdline_user_args().has("--body-legacy"):body_mode="arm_only"
	if actor and actor.animator:
		_build_work_clip()
		if not OS.get_cmdline_user_args().has("--chop-legacy"):_add_plain_chop()
	var parent: Node3D=self
	if actor and actor.rig:
		socket=BoneAttachment3D.new();socket.name="ProfessionRightHand";socket.bone_name="RightHand";actor.rig.add_child(socket);parent=socket
	for kind in ["AXE","PICK"]:
		var path="res://assets/adapted/catalogue_"+("axe" if kind=="AXE" else "pick")+"_working.glb"
		var root=load(path).instantiate();root.name="Veyrite_"+kind;parent.add_child(root);root.visible=false;tools[kind]=root
		# Checkpoint 29: the catalogue axe's cutting edge (thin, tall curved bit) is on model -X; the strike point and
		# arc solve use tool +X, so the back of the head was hitting the tree. Turn the axe mesh 180 deg about its shaft.
		# Run with "-- --axe-facing-legacy" to restore the checkpoint-28 (backwards) facing for comparison.
		if kind=="AXE" and not OS.get_cmdline_user_args().has("--axe-facing-legacy"):
			for child in root.get_children():
				if child is Node3D:child.transform=Transform3D(Basis(Vector3.UP,PI),Vector3.ZERO)*child.transform
		for mesh in root.find_children("*","MeshInstance3D",true,false):
			for surface in mesh.mesh.get_surface_count():
				var old=mesh.get_active_material(surface)
				if old is StandardMaterial3D and old.albedo_texture:
					var material=ShaderMaterial.new();material.shader=load("res://shaders/catalogue_tool_reskin.gdshader")
					material.set_shader_parameter("colour_map",old.albedo_texture)
					material.set_shader_parameter("surface_map",old.roughness_texture if old.roughness_texture else old.metallic_texture)
					material.set_shader_parameter("normal_map",old.normal_texture)
					mesh.set_surface_override_material(surface,material)
		if actor and actor.rig:_align_grip(root)
	if actor and actor.rig:
		# Order matters: animation -> body weight (hips/torso/legs) -> arm/wrist arc -> fingers.
		if body_mode=="weight":
			body_modifier=load("res://scripts/gathering_body_modifier.gd").new();body_modifier.work=self;actor.rig.add_child(body_modifier)
		contact_modifier=load("res://scripts/gathering_contact_modifier.gd").new();contact_modifier.work=self;actor.rig.add_child(contact_modifier)
		contact_modifier.arc_mode=arc_mode;contact_modifier.body=body_modifier
		# Added after the contact modifier so it runs after it: animation -> arm/wrist arc -> fingers.
		grip_modifier=load("res://scripts/gathering_grip_modifier.gd").new();grip_modifier.work=self;grip_modifier.grip_mode=grip_mode;actor.rig.add_child(grip_modifier)
		if grip_mode=="fitted":
			for kind in tools:grip_modifier.fit(tools[kind],kind,actor.animator,WORK_CLIP)
		feedback=load("res://scripts/gathering_contact_feedback.gd").new();actor.get_parent().add_child(feedback)

func _build_work_clip() -> void:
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

func _add_plain_chop() -> void:
	# The body glb carries its own AnimationPlayer with the same root (the visual), so its track paths fit ours.
	for player in actor.visual.find_children("*","AnimationPlayer",true,false):
		if player==actor.animator or not player.has_animation("TreeChopping"):continue
		var clip=player.get_animation("TreeChopping").duplicate(true);clip.loop_mode=Animation.LOOP_LINEAR
		var library=AnimationLibrary.new();library.add_animation("TreeChopping",clip)
		actor.animator.add_animation_library("chop",library)
		return

func _set_code_pose(on: bool) -> void:
	for modifier in [contact_modifier,body_modifier,grip_modifier]:
		if modifier:modifier.active=on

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
	if plain_chop:plain_chop=false;_set_code_pose(true)
	for node in tools.values():node.visible=false
	if actor.animator:actor.animator.play("ual1/Idle",.15)

func update_work(delta: float,node: Dictionary,implement: Dictionary,surface: Dictionary={}) -> void:
	if node.is_empty() or implement.is_empty() or not actor.rig or not actor.animator:return
	var kind=str(node.contract.tool_rule.required_family)
	if not tools.has(kind) or not actor.animator.has_animation(WORK_CLIP):return
	if not working:
		working=true;clock=0;last_cycle=-1;action_serial+=1
		active_clip=CHOP_CLIP if kind=="AXE" and actor.animator.has_animation(CHOP_CLIP) else WORK_CLIP
		plain_chop=active_clip==CHOP_CLIP;_set_code_pose(not plain_chop)
		actor.animator.get_animation(active_clip).loop_mode=Animation.LOOP_LINEAR
		actor.animator.play(active_clip,.12,actor.animator.get_animation(active_clip).length/1.45)
	family=kind;tool=tools[kind];contact_surface=surface
	for key in tools:tools[key].visible=key==kind
	clock+=delta
	var direction=node.root.global_position-actor.global_position;direction.y=0
	actor.visual.rotation.y=atan2(direction.x,direction.z)
	# 2026-10-30 (Tyler: "axe goes into the tree"): the plain clip's blade reaches ~0.55 m past the feet
	# (tests/measure_chop_reach.gd: at 0.56 m from the bark it stops 3 cm short). Starting the chop from closer put
	# the axe inside the trunk, so ease the player back to the chop stance (same 0.56 m as ASSIST_STANCE).
	if plain_chop and surface.has("position"):
		var away=actor.global_position-surface.position;away.y=0
		var deficit=PLAIN_CHOP_STANCE-away.length()
		if deficit>.01 and away.length()>.001:actor.global_position+=away.normalized()*minf(deficit,delta*1.5)
	var right=actor.rig.find_bone("RightHand")
	var expected=actor.rig.global_transform*actor.rig.get_bone_global_pose(right)
	if socket:max_attachment_error=maxf(max_attachment_error,socket.global_position.distance_to(expected.origin));attachment_samples+=1
	var cycle=int(clock/1.45)
	if cycle!=last_cycle:cycles+=1;last_cycle=cycle
	samples+=1
