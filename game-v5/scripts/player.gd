extends CharacterBody3D

var yaw := 0.0
var pitch := -.12
var camera: Camera3D
var visual: Node3D
var rig: Skeleton3D
var phase := 0.0
var moving := false
var visual_meshes: Array[MeshInstance3D]=[]
var reference_body_transparency=0.0
var auto_targets: Array = []
var auto_index := 0
var automatic := false
var feet_on_ground_frames := 0
var physics_frames := 0
var done := false
var bone_rest: Dictionary = {}
var gathering_visual
var animator: AnimationPlayer
var camera_obstruction_resolutions=0
var minimum_camera_focus_distance=1000.0
## Checkpoint 31 assisted approach: starter_resources asks for a short step to the chopping stance; any movement
## key cancels it. While it is active the work timer waits ("settling"), so it never grants work by itself.
var assist_active:=false
var assist_target=null
var assist_face:=Vector3.ZERO
var assist_started_ms:=0
func assist_to(stand: Vector3,face_point: Vector3) -> void:
	assist_target=stand;assist_face=face_point;assist_active=true;assist_started_ms=Time.get_ticks_msec()
func assist_cancel() -> void:
	assist_target=null;assist_active=false

func _ready() -> void:
	var shape=CapsuleShape3D.new();shape.radius=.34;shape.height=1.8
	var col=CollisionShape3D.new();col.shape=shape;col.position.y=.9;add_child(col)
	floor_max_angle=deg_to_rad(43);floor_snap_length=.5
	visual=load("res://assets/character/standin_body.glb").instantiate();add_child(visual)
	visual.name="ScaleAndMotionReference"
	for mesh in visual.find_children("*","MeshInstance3D",true,false):visual_meshes.append(mesh)
	for node in visual.find_children("*","Skeleton3D",true,false):rig=node;break
	if rig:
		for i in rig.get_bone_count():bone_rest[i]=rig.get_bone_pose_rotation(i)
	if ResourceLoader.exists("res://assets/character/ual1_lib.res"):
		animator=AnimationPlayer.new();visual.add_child(animator);animator.root_node=animator.get_path_to(visual)
		var library=load("res://assets/character/ual1_lib.res").duplicate(true)
		animator.add_animation_library("ual1",library)
		if animator.has_animation("ual1/Idle"):animator.play("ual1/Idle")
	gathering_visual=load("res://scripts/gathering_visual.gd").new();visual.add_child(gathering_visual);gathering_visual.setup(self)
	camera=Camera3D.new();camera.fov=68;camera.near=.12;camera.far=210;add_child(camera);camera.current=true
	# Click controls (Tyler 2026-10-29, canon ch39 WoW-style): the cursor stays free; hold right mouse to look.
	if not automatic:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

var look_cursor:=Vector2.ZERO
func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventMouseMotion and Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:
		yaw-=event.relative.x*.0025;pitch=clampf(pitch-event.relative.y*.0025,-.8,.45)
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE
		if event.keycode==KEY_F6:_save_checkpoint()
		if event.keycode==KEY_F9:_load_checkpoint()
	# Right mouse held = camera look; on release the cursor comes back where it was (interaction.gd tells a click
	# from a drag, so letting go after turning never uses anything).
	if event is InputEventMouseButton and event.button_index==MOUSE_BUTTON_RIGHT and not automatic:
		if event.pressed:look_cursor=get_viewport().get_mouse_position();Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		elif Input.mouse_mode==Input.MOUSE_MODE_CAPTURED:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;Input.warp_mouse(look_cursor)

func _physics_process(delta: float) -> void:
	physics_frames+=1
	if is_on_floor():feet_on_ground_frames+=1
	var direction=Vector3.ZERO
	var assist_speed=0.0
	if assist_target!=null and automatic and auto_index<auto_targets.size():assist_cancel()
	if assist_target!=null and not automatic:
		if Input.is_physical_key_pressed(KEY_W) or Input.is_physical_key_pressed(KEY_A) or Input.is_physical_key_pressed(KEY_S) or Input.is_physical_key_pressed(KEY_D):assist_cancel()
	if assist_target!=null and Time.get_ticks_msec()-assist_started_ms>1200:assist_cancel() # blocked: give up, never stall work
	if assist_target!=null:
		var to=assist_target-global_position;to.y=0
		if to.length()>.03:direction=to.normalized();assist_speed=clampf(to.length()*6.0,.5,2.5)
		else:
			assist_cancel();velocity.x=0;velocity.z=0
			var f=assist_face-global_position;f.y=0
			if f.length()>.01:visual.rotation.y=atan2(f.x,f.z)
	elif automatic and auto_index<auto_targets.size():
		var target=auto_targets[auto_index];var offset=target-global_position;offset.y=0
		if offset.length()<1.0:auto_index+=1
		else:direction=offset.normalized()
	elif automatic:done=true
	else:
		var x=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		var z=float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
		direction=Vector3(x,0,z).rotated(Vector3.UP,yaw).normalized()
	var speed=7.0 if Input.is_physical_key_pressed(KEY_SHIFT) and not automatic else 4.6
	if assist_speed>0.0:speed=assist_speed
	velocity.x=move_toward(velocity.x,direction.x*speed,delta*20)
	velocity.z=move_toward(velocity.z,direction.z*speed,delta*20)
	if not is_on_floor():velocity.y-=18*delta
	else:velocity.y=-.6
	move_and_slide()
	moving=direction.length()>.1;phase+=delta*(8.0 if moving else 1.4)
	if moving:visual.rotation.y=lerp_angle(visual.rotation.y,atan2(direction.x,direction.z),minf(delta*12,1))
	if animator and not gathering_visual.working:
		var clip="ual1/Walk" if moving else "ual1/Idle"
		if animator.has_animation(clip) and animator.current_animation!=clip:
			animator.get_animation(clip).loop_mode=Animation.LOOP_LINEAR;animator.play(clip,.18)
	elif rig and not gathering_visual.working:
		for i in rig.get_bone_count():
			var bone=rig.get_bone_name(i).to_lower();var angle=0.0
			var left=1.0 if "left" in bone or bone.ends_with("_l") else -1.0
			if "upperleg" in bone or "thigh" in bone:angle=sin(phase)*.36*left if moving else 0
			elif "lowerleg" in bone or "shin" in bone:angle=maxf(0,-sin(phase)*left)*.46 if moving else 0
			elif "upperarm" in bone:angle=-sin(phase)*.24*left if moving else .03*sin(phase)
			rig.set_bone_pose_rotation(i,bone_rest[i]*Quaternion(Vector3.RIGHT,angle))
	var back=Vector3(0,1.9,4.4).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
	var focus=global_position+Vector3(0,1.35,0)
	var desired=global_position+back
	var query=PhysicsRayQueryParameters3D.create(focus,desired);query.exclude=[get_rid()]
	var hit=get_world_3d().direct_space_state.intersect_ray(query)
	if not hit.is_empty():
		desired=hit.position+(focus-hit.position).normalized()*.25;camera_obstruction_resolutions+=1
	reference_body_transparency=1.0-smoothstep(.72,1.45,desired.distance_to(focus))
	for mesh in visual_meshes:mesh.transparency=reference_body_transparency
	camera.global_position=desired;camera.look_at(focus)
	minimum_camera_focus_distance=minf(minimum_camera_focus_distance,desired.distance_to(focus))

func _save_checkpoint() -> void:
	var f=FileAccess.open("res://evidence/player_checkpoint.json",FileAccess.WRITE)
	if f:f.store_string(JSON.stringify({"pilot_only":true,"position":[position.x,position.y,position.z],"yaw":yaw,"pitch":pitch}));f.close()

func _load_checkpoint() -> void:
	if not FileAccess.file_exists("res://evidence/player_checkpoint.json"):return
	var d=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/player_checkpoint.json"))
	position=Vector3(d.position[0],d.position[1],d.position[2]);yaw=d.yaw;pitch=d.pitch
