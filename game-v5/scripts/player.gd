extends CharacterBody3D
## v5 player. Body, weight and animation: the visual pilot's (UAL clips on the approved mannequin; Tyler 2026-10-29:
## "weight on the skeleton feels right and the slight animations"). Movement and camera: ported from v4.3
## scripts/player.gd (the v3 controller of 2026-10-11, carried forward unchanged since 2026-10-16; Tyler: "the movement
## from way back ... was amazing"), WoW-style:
## - the cursor stays free; LEFT-drag orbits the camera around you, RIGHT-drag turns you and the camera;
## - W/S forward/back (back is slower), A/D turn, or step sideways while right mouse is held; both buttons run forward;
## - Shift runs (held forward 1 s = sprint); Space jumps, and once more in the air (Oct 15 "double jump ... god feel");
## - mouse wheel zooms; smooth speed-up/slow-down (12/s on the ground, 3/s in the air); steps up ledges to 0.42 m.
## Clicks on people and things are interaction.gd's (a drag never counts). "-- --pilot-move" keeps the old pilot
## controller (fixed camera follow, move_toward 20/s, 4.6/7.0 m/s) for the look and speed evidence runs.
## Not ported yet: first person (C), auto-run, per-character speeds (avatar_controller), combat moves (forced_velocity).

## Speeds (Tyler 2026-10-29: WoW-style, "we used to have it so perfect"; tweak later). W runs like WoW's default; the
## numbers are the early versions' (v4.3 Warrior Orange record): W 4.2, Shift 6.8, Shift held forward 1 s 9.0, jump 4.6.
## Walk toggle (Numpad / or /): 1.6. Animation speed always follows the real speed (see STRIDE), so feet never slide.
const RUN_W := 4.2
const RUN := 6.8
const SPRINT := 9.0
const WALK := 1.6
const TURN_SPEED := 2.6
const JUMP := 4.6
## Ground speed each in-place clip shows at playback 1.0, MEASURED on the v5 mannequin (tests/measure_stride.gd,
## run 20261029-125641): Walk 1.04, Jog_Fwd 5.49, Sprint 8.04 m/s. Playback = speed / stride, clamped 0.55-1.6 (v4.3).
const STRIDE := {"ual1/Walk": 1.04, "ual1/Jog_Fwd": 5.49, "ual1/Sprint": 8.04}
## Camera (identical in Garage P0, the hub game and v4.3): over the right shoulder, parallel to the head, no look-at.
const EYE := 1.7
const ARM_OFFSET := Vector3(0.4, 0.1, 0.0)
const ARM_MARGIN := 0.15
const CAM_FOV := 75.0
const PITCH_LIMIT := 1.396        ## 80 degrees
const STEP_HEIGHT := 0.42
const BACKPEDAL := 0.55
const DRAG_START_PX := 4.0
const MOUSE_SENS := 0.0025
const ZOOM_MIN := 0.6     ## pilot camera only
const ZOOM_MAX := 1.6
const ARM_MIN := 1.5      ## early versions went to 1.2 then first person; v5 fades the body inside ~1.45 m (Tyler: "see through")
const ARM_MAX := 6.0

## Camera heading = facing + cam_off. Setting `yaw` from outside (spawns, tests, captures) turns the body too.
var facing := 0.0
var cam_off := 0.0
var yaw: float:
	get:
		return facing + cam_off
	set(v):
		facing = v
		cam_off = 0.0
var pitch := -.12
var zoom := 1.0
var arm_len := 2.8
var walk_mode := false
## The early camera and anim matching run in play and story tests; capture/perf runs (other user args) keep the pilot's.
var story_cam: bool = (OS.get_cmdline_user_args().is_empty() or OS.get_cmdline_user_args().has("--opening")) and not OS.get_cmdline_user_args().has("--pilot-move")
var anim_state := "idle"
var _air_time := 0.0
var _anim_left := 0.0
var camera: Camera3D
var dialogue_light: OmniLight3D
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
var combat_sword: Node3D
var combat_shield: Node3D
var combat_melee: Node
var combat_action := ""
var combat_elapsed := 0.0
var combat_duration := 0.0
const COMBAT_CLIPS := {"CL01_A01":"Sword_Regular_A", "CL01_A02":"Sword_Block", "CL01_A08":"Sword_Block", "CL01_A09":"Sword_Regular_B", "CL01_A10":"Idle_Rail_Call", "CL01_A03":"Sword_Dash"}
var camera_obstruction_resolutions=0
var minimum_camera_focus_distance=1000.0
var pilot_move := OS.get_cmdline_user_args().has("--pilot-move")
var gravity: float = float(ProjectSettings.get_setting("physics/3d/default_gravity", 9.8))
var air_jumps := 1
var _air_jumps_left := 0
var _jump_queued := false
var sprinting := false
var _run_held := 0.0
var steps_taken := 0
var ui_busy := Callable()        ## set by the story layer: () -> bool, true while a conversation or prompt is open
var _lmb := false
var _rmb := false
var _dragging := false
var _press_pos := Vector2.ZERO
var clip_walk := "ual1/Walk"
var clip_run := ""
var clip_air := ""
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
	visual=load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate();add_child(visual)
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
		clip_run=_first_clip(["ual1/Jog_Fwd","ual1/Jog_Fwd_Loop","ual1/Sprint","ual1/Sprint_Loop","ual1/Run"])
		clip_air=_first_clip(["ual1/Jump_Loop","ual1/Jump","ual1/Fall_Loop"])
		# The mannequin embeds the weapon-action clips; copy them to the active animator.
		for source in visual.find_children("*","AnimationPlayer",true,false):
			if source==animator:continue
			var combat_library := AnimationLibrary.new()
			for name in ["Sword_Regular_A","Sword_Regular_B","Sword_Block","Idle_Rail_Call","Sword_Dash","Sword_Idle"]:
				if source.has_animation(name):combat_library.add_animation(name,source.get_animation(name).duplicate(true))
			animator.add_animation_library("combat",combat_library)
			break
	_setup_combat_equipment()
	gathering_visual=load("res://scripts/gathering_visual.gd").new();visual.add_child(gathering_visual);gathering_visual.setup(self)
	camera=Camera3D.new();camera.fov=68;camera.near=.12;camera.far=210;add_child(camera);camera.current=true
	if story_cam:camera.fov=CAM_FOV;camera.near=.05
	dialogue_light=OmniLight3D.new();dialogue_light.light_color=Color(1.0,.78,.55);dialogue_light.light_energy=.55;dialogue_light.omni_range=4.0;dialogue_light.visible=false;camera.add_child(dialogue_light)
	# Click controls (Tyler 2026-10-29, canon ch39 WoW-style): the cursor stays free.
	if not automatic:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _setup_combat_equipment() -> void:
	if not rig:return
	var sword_socket := BoneAttachment3D.new();sword_socket.name="CombatRightHand";sword_socket.bone_name="RightHand";rig.add_child(sword_socket)
	combat_sword=load("res://assets/combat/kaykit_adventurers/sword_1handed.gltf").instantiate();combat_sword.name="STANDIN_KayKitSword";sword_socket.add_child(combat_sword)
	var index=rig.get_bone_rest(rig.find_bone("RightIndexProximal")).origin
	var little=rig.get_bone_rest(rig.find_bone("RightLittleProximal")).origin
	var middle=rig.get_bone_rest(rig.find_bone("RightMiddleProximal")).origin
	var shaft=(index-little).normalized();var forward=(middle-shaft*middle.dot(shaft)).normalized()
	# 2026-10-30: a straight-across hilt is a "hammer grip"; sword guides teach the hilt lying diagonally across the
	# palm ("handshake" grip; hroarr.com/how-do-you-grip-a-sword, swordfight.uk/?p=1382). Tilt the hilt 30 deg
	# toward the fingers so the blade angles forward-down instead of lying flat across the thigh. 30 deg is
	# provisional (no source gives a number); judged from the capture.
	shaft=(shaft*cos(deg_to_rad(30.0))+forward*sin(deg_to_rad(30.0))).normalized();forward=(forward-shaft*forward.dot(shaft)).normalized()
	combat_sword.basis=Basis(forward,shaft,forward.cross(shaft)).orthonormalized()
	combat_sword.scale=Vector3.ONE*.6
	combat_sword.position=middle.normalized()*.055 + shaft*.03
	var shield_socket := BoneAttachment3D.new();shield_socket.name="CombatLeftHand";shield_socket.bone_name="LeftHand";rig.add_child(shield_socket)
	combat_shield=load("res://assets/combat/kaykit_adventurers/shield_round.gltf").instantiate();combat_shield.name="STANDIN_KayKitShield";shield_socket.add_child(combat_shield)
	combat_shield.scale=Vector3.ONE*.8
	combat_shield.rotation.y=PI
	_fit_combat_grip.call_deferred()

var combat_grip
func _fit_combat_grip() -> void:
	if not rig or not animator or not animator.has_animation("combat/Sword_Idle"):return
	combat_grip=load("res://scripts/combat_grip_modifier.gd").new();combat_grip.name="CombatGrip";combat_grip.player=self
	rig.add_child(combat_grip);combat_grip.fit_combat(combat_sword)

func connect_combat(melee: Node) -> void:
	combat_melee=melee
	if not melee.action_committed.is_connected(_combat_committed):melee.action_committed.connect(_combat_committed)

func _combat_committed(ability: String) -> void:
	if not COMBAT_CLIPS.has(ability) or not animator:return
	var clip="combat/"+str(COMBAT_CLIPS[ability])
	if not animator.has_animation(clip):return
	combat_action=ability;combat_elapsed=0.0;combat_ready_until=Time.get_ticks_msec()/1000.0+COMBAT_READY_S
	combat_duration=float(combat_melee.TIMING[ability][1])
	if ability=="CL01_A03":
		var target: Node3D=combat_melee.target
		var distance=Vector2(target.global_position.x-global_position.x,target.global_position.z-global_position.z).length() if target else 0.0
		combat_duration=maxf((distance-combat_melee.CHARGE_STOP_M)/combat_melee.CHARGE_SPEED,.05)
	animator.get_animation(clip).loop_mode=Animation.LOOP_NONE
	animator.speed_scale=animator.get_animation(clip).length/maxf(combat_duration,.05)
	animator.play(clip,.08)

const COMBAT_READY_S := 6.0
var combat_ready_until := 0.0
func weapons_drawn() -> bool:
	if gathering_visual and gathering_visual.working:return false
	# The 6 s window only holds while something is still targeted; with no target the weapons go away at once
	# (the tour showed sword + shield drawn indoors right after a fight).
	var targeted: bool = combat_melee != null and combat_melee.get("target") != null and is_instance_valid(combat_melee.target) and (combat_melee.target as Node3D).global_position.distance_to(global_position) < 25.0
	return combat_action!="" or (targeted and Time.get_ticks_msec()/1000.0<combat_ready_until)

func _combat_step(delta: float) -> bool:
	if combat_action=="":return false
	if gathering_visual.working:
		combat_action="";return false
	combat_elapsed+=delta
	if combat_action=="CL01_A02" or combat_action=="CL01_A08":
		var deadline=float(combat_melee.guard_until if combat_action=="CL01_A02" else combat_melee.parry_until)
		if combat_melee.clock<=deadline:
			if combat_elapsed>=combat_duration*.5:animator.pause()
			return true
	elif combat_action=="CL01_A03":
		if not combat_melee.charge.is_empty():return true
	elif combat_elapsed<combat_duration:return true
	combat_action="";animator.speed_scale=1.0
	return false

func _first_clip(names: Array) -> String:
	for n in names:
		if animator.has_animation(n):return n
	return ""

func _busy() -> bool:
	return ui_busy.is_valid() and bool(ui_busy.call())

## Space is read here, before the dialogue sees it: a Space that continues a conversation never jumps.
## Button RELEASES are read here too: a click that interaction.gd uses is marked handled and would never reach
## _unhandled_input, leaving the button "held" and every later mouse move dragging the camera.
func _input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed and not event.echo and event.physical_keycode==KEY_SPACE and not automatic and not _busy():
		_jump_queued=true
	if event is InputEventMouseButton and not event.pressed and not automatic:
		if event.button_index==MOUSE_BUTTON_LEFT:_lmb=false
		elif event.button_index==MOUSE_BUTTON_RIGHT:_rmb=false
		else:return
		if not (_lmb or _rmb) and _dragging:
			_dragging=false;Input.mouse_mode=Input.MOUSE_MODE_VISIBLE;get_viewport().warp_mouse(_press_pos)

func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and event.pressed:
		if event.keycode==KEY_ESCAPE:release_mouse_buttons()
		if event.keycode==KEY_F6:_save_checkpoint()
		if event.keycode==KEY_F9:_load_checkpoint()
		if (event.keycode==KEY_KP_DIVIDE or event.keycode==KEY_SLASH) and not event.echo:walk_mode=not walk_mode
	if automatic:return
	if event is InputEventMouseButton:
		var mb:=event as InputEventMouseButton
		if mb.pressed and (mb.button_index==MOUSE_BUTTON_LEFT or mb.button_index==MOUSE_BUTTON_RIGHT) and not (_lmb or _rmb):
			_press_pos=mb.position
		match mb.button_index:
			MOUSE_BUTTON_LEFT:
				if mb.pressed:_lmb=true
			MOUSE_BUTTON_RIGHT:
				if mb.pressed:_rmb=true;facing+=cam_off;cam_off=0.0   # right mouse takes the camera's heading
			MOUSE_BUTTON_WHEEL_UP:
				if mb.pressed:zoom=clampf(zoom-.08,ZOOM_MIN,ZOOM_MAX);arm_len=clampf(arm_len-.3,ARM_MIN,ARM_MAX)
			MOUSE_BUTTON_WHEEL_DOWN:
				if mb.pressed:zoom=clampf(zoom+.08,ZOOM_MIN,ZOOM_MAX);arm_len=clampf(arm_len+.3,ARM_MIN,ARM_MAX)
	elif event is InputEventMouseMotion and (_lmb or _rmb):
		var m:=event as InputEventMouseMotion
		if not _dragging:
			if m.position.distance_to(_press_pos)<DRAG_START_PX:return
			_dragging=true;Input.mouse_mode=Input.MOUSE_MODE_CAPTURED
		if _rmb:facing-=m.relative.x*MOUSE_SENS
		else:cam_off-=m.relative.x*MOUSE_SENS
		pitch=clampf(pitch-m.relative.y*MOUSE_SENS,-PITCH_LIMIT,PITCH_LIMIT) if story_cam else clampf(pitch-m.relative.y*MOUSE_SENS,-.8,.45)

## Let go of held mouse buttons (Esc, a menu, focus lost).
func release_mouse_buttons() -> void:
	_lmb=false;_rmb=false;_dragging=false
	if not automatic:Input.mouse_mode=Input.MOUSE_MODE_VISIBLE

func _notification(what: int) -> void:
	if what==NOTIFICATION_APPLICATION_FOCUS_OUT:release_mouse_buttons()

func _physics_process(delta: float) -> void:
	physics_frames+=1
	if is_on_floor():feet_on_ground_frames+=1
	var direction=Vector3.ZERO
	var assist_speed=0.0
	var speed=RUN_W
	var player_driven=false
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
			if f.length()>.01:visual.rotation.y=atan2(f.x,f.z);facing=visual.rotation.y-PI;cam_off=0.0
	elif automatic and auto_index<auto_targets.size():
		var target=auto_targets[auto_index];var offset=target-global_position;offset.y=0
		if offset.length()<1.0:auto_index+=1
		else:direction=offset.normalized()
	elif automatic:done=true
	elif pilot_move:
		var x=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		var z=float(Input.is_physical_key_pressed(KEY_S))-float(Input.is_physical_key_pressed(KEY_W))
		direction=Vector3(x,0,z).rotated(Vector3.UP,yaw).normalized()
	else:
		player_driven=true
		var fwd=float(Input.is_physical_key_pressed(KEY_W))-float(Input.is_physical_key_pressed(KEY_S))
		var lr=float(Input.is_physical_key_pressed(KEY_D))-float(Input.is_physical_key_pressed(KEY_A))
		var side=0.0
		if _rmb:side=lr
		else:facing-=lr*TURN_SPEED*delta
		if _lmb and _rmb:fwd=1.0
		# moving brings the body round to where the camera looks (unless the left button is orbiting)
		if (absf(fwd)>.05 or absf(side)>.05) and not _lmb and absf(cam_off)>.001:
			var step=cam_off*(1.0-exp(-10.0*delta))
			facing+=step;cam_off-=step
			if absf(cam_off)<.01:facing+=cam_off;cam_off=0.0
		var input=Vector2(side,-fwd)
		if input.length()>1.0:input=input.normalized()
		direction=Vector3(input.x,0,input.y).rotated(Vector3.UP,facing)
		var run_key=Input.is_physical_key_pressed(KEY_SHIFT)
		_run_held=_run_held+delta if run_key and fwd>.5 else 0.0
		sprinting=_run_held>1.0
		speed=(SPRINT if sprinting else RUN) if run_key else (WALK if walk_mode else RUN_W)
		if fwd<0.0:speed*=BACKPEDAL
	if not player_driven:
		speed=7.0 if pilot_move and Input.is_physical_key_pressed(KEY_SHIFT) and not automatic else 4.6
	if assist_speed>0.0:speed=assist_speed
	if pilot_move or not player_driven:
		velocity.x=move_toward(velocity.x,direction.x*speed,delta*20)
		velocity.z=move_toward(velocity.z,direction.z*speed,delta*20)
		if not is_on_floor():velocity.y-=18*delta
		else:velocity.y=-.6
	else:
		if is_on_floor():
			_air_jumps_left=air_jumps
			if velocity.y<0.0:velocity.y=-.6
		else:
			velocity.y-=gravity*delta
		if _jump_queued:
			if is_on_floor():velocity.y=JUMP;anim_state="jump_start";_anim_left=.35;_play_once("ual1/Jump_Start",.35,1.6,.08)
			elif _air_jumps_left>0:_air_jumps_left-=1;velocity.y=JUMP*1.08
		var accel=12.0 if is_on_floor() else 3.0
		velocity.x=lerpf(velocity.x,direction.x*speed,clampf(accel*delta,0,1))
		velocity.z=lerpf(velocity.z,direction.z*speed,clampf(accel*delta,0,1))
	_jump_queued=false
	var was_on_floor=is_on_floor()
	move_and_slide()
	if player_driven and not pilot_move and was_on_floor and direction.length()>.1 and is_on_wall():_try_step_up(direction,delta,speed)
	var flat_speed=Vector2(velocity.x,velocity.z).length()
	moving=direction.length()>.1;phase+=delta*(8.0 if moving else 1.4)
	if player_driven and not pilot_move:
		visual.rotation.y=facing+PI   # the body turns with its heading, no lag (v4.3: the avatar is a child of the body)
	elif moving:visual.rotation.y=lerp_angle(visual.rotation.y,atan2(direction.x,direction.z),minf(delta*12,1))
	# 2026-10-30: weapons are drawn only while fighting (an ability running or within COMBAT_READY_S of the last one)
	# and sheathed (hidden) otherwise, like most action RPGs. The plain unarmed Idle held the sword sideways
	# through the thigh; while drawn, standing still plays the sword-authored Sword_Idle instead.
	var drawn=weapons_drawn()
	if combat_sword:combat_sword.visible=drawn
	if combat_shield:combat_shield.visible=drawn
	var combat_playing=_combat_step(delta) if combat_melee else false
	if animator and gathering_visual.working:animator.speed_scale=1.0   # work clips set their own speed
	if animator and not gathering_visual.working and not combat_playing and player_driven and story_cam:
		_animate(delta,flat_speed)
	elif animator and not gathering_visual.working and not combat_playing:
		var clip="ual1/Idle"
		if not is_on_floor() and clip_air!="" and player_driven:clip=clip_air
		elif moving or flat_speed>.6:clip=clip_run if (clip_run!="" and flat_speed>5.0) else clip_walk
		if animator.has_animation(clip) and animator.current_animation!=clip:
			animator.get_animation(clip).loop_mode=Animation.LOOP_LINEAR;animator.play(clip,.18)
	elif rig and not gathering_visual.working and not combat_playing:
		for i in rig.get_bone_count():
			var bone=rig.get_bone_name(i).to_lower();var angle=0.0
			var left=1.0 if "left" in bone or bone.ends_with("_l") else -1.0
			if "upperleg" in bone or "thigh" in bone:angle=sin(phase)*.36*left if moving else 0
			elif "lowerleg" in bone or "shin" in bone:angle=maxf(0,-sin(phase)*left)*.46 if moving else 0
			elif "upperarm" in bone:angle=-sin(phase)*.24*left if moving else .03*sin(phase)
			rig.set_bone_pose_rotation(i,bone_rest[i]*Quaternion(Vector3.RIGHT,angle))
	if story_cam:
		_shoulder_camera()
		return
	var back=(Vector3(0,1.9,4.4)*(1.0 if pilot_move else zoom)).rotated(Vector3.RIGHT,pitch).rotated(Vector3.UP,yaw)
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

## The early camera: a head at eye height turned by yaw and pitch; an arm at ARM_OFFSET (right shoulder) reaching
## arm_len straight back; the camera looks the way the head looks (no look-at). Something solid behind pulls it in
## (SpringArm3D behaviour, margin 0.15). The body fades only when the camera gets within 1.45 m of the head.
func _shoulder_camera() -> void:
	if _dialogue_camera():
		return
	camera.fov = CAM_FOV
	dialogue_light.visible = false
	var b:=Basis(Vector3.UP,yaw)*Basis(Vector3.RIGHT,pitch)
	var head:=global_position+Vector3(0,EYE,0)
	var pivot:=head+b*ARM_OFFSET
	var want:=pivot+b*Vector3(0,0,arm_len)
	var q:=PhysicsRayQueryParameters3D.create(pivot,want);q.exclude=[get_rid()];q.collision_mask=3
	var hit:=get_world_3d().direct_space_state.intersect_ray(q)
	var at:=want
	if not hit.is_empty():
		at=hit.position+(pivot-hit.position).normalized()*ARM_MARGIN;camera_obstruction_resolutions+=1
	camera.global_transform=Transform3D(b,at)
	reference_body_transparency=1.0-smoothstep(.72,1.45,at.distance_to(head))
	for mesh in visual_meshes:mesh.transparency=reference_body_transparency
	minimum_camera_focus_distance=minf(minimum_camera_focus_distance,at.distance_to(head))

## Local conversations face the active speaker; distant barks and non-person
## prompts retain the normal camera. The ray keeps the shoulder behind walls.
func _dialogue_camera() -> bool:
	if not _busy():
		return false
	var dialogue := get_tree().root.find_child("DialogueRunner", true, false)
	if dialogue == null or not dialogue.has_method("current_speaker"):
		return false
	var role := str(dialogue.call("current_speaker"))
	if role == "" or role == "PLAYER" or role == "JOURNAL":
		return false
	var speaker: Node3D = null
	for candidate in get_tree().get_nodes_in_group(&"campaign_interactable"):
		if candidate.get("role") == role and candidate is Node3D:
			if global_position.distance_to(candidate.global_position) < 4.0:
				speaker = candidate
				break
	if speaker == null:
		return false
	var forward := speaker.global_position - global_position
	forward.y = 0.0
	if forward.length_squared() < 0.01:
		return false
	forward = forward.normalized()
	var side := Vector3(-forward.z, 0, forward.x)
	var head := global_position + Vector3(0, EYE, 0)
	var desired := head - forward * 1.2 + side * 1.45
	var q := PhysicsRayQueryParameters3D.create(head, desired)
	q.exclude = [get_rid()]
	q.collision_mask = 3
	var hit := get_world_3d().direct_space_state.intersect_ray(q)
	if not hit.is_empty():
		desired = hit.position + (head - hit.position).normalized() * ARM_MARGIN
	camera.global_position = desired
	camera.look_at(speaker.global_position + Vector3(0, 1.25, 0), Vector3.UP)
	camera.fov = 52.0
	dialogue_light.position = Vector3(0, 0, -1.2)
	dialogue_light.visible = true
	reference_body_transparency = 1.0 - smoothstep(0.72, 1.45, desired.distance_to(head))
	for mesh in visual_meshes:
		mesh.transparency = reference_body_transparency
	return true

## Animation that follows the real speed (v4.3 avatar.gd set_motion, with the measured strides): idle, walk, jog or
## sprint by speed, playback = speed / stride (0.55-1.6), blend 0.22; jump = takeoff (0.35 s at 1.6x), air loop, fall
## after 0.25 s, landing (from 0.15 s at 1.4x, held 0.28 s unless already moving fast).
func _animate(delta: float, flat_speed: float) -> void:
	if not is_on_floor():
		_air_time+=delta
		if anim_state=="jump_start":
			_anim_left-=delta
			if _anim_left<=0.0:anim_state="jump";_play_loop("ual1/Jump",.2,1.0)
		elif anim_state!="jump" and anim_state!="fall" and _air_time>.25:
			anim_state="fall";_play_loop("ual1/Jump",.25,.8)
		return
	if anim_state in ["jump_start","jump","fall"]:
		_air_time=0.0;anim_state="land";_anim_left=.28
		_play_once("ual1/Jump_Land",.15,1.4,.06)
		return
	_air_time=0.0
	if anim_state=="land":
		_anim_left-=delta
		if _anim_left>0.0 and flat_speed<2.0:return
	var clip:="ual1/Idle"
	var rate:=1.0
	if flat_speed>.5:
		clip="ual1/Walk" if flat_speed<2.5 else ("ual1/Jog_Fwd" if flat_speed<7.6 else "ual1/Sprint")
		rate=clampf(flat_speed/float(STRIDE.get(clip,2.0)),.55,1.6)
	anim_state="move" if clip!="ual1/Idle" else "idle"
	if clip=="ual1/Idle" and weapons_drawn() and animator.has_animation("combat/Sword_Idle"):clip="combat/Sword_Idle"
	_play_loop(clip,.22,rate)

func _play_loop(clip: String, blend: float, rate: float) -> void:
	if not animator.has_animation(clip):return
	if animator.current_animation!=clip:
		animator.get_animation(clip).loop_mode=Animation.LOOP_LINEAR;animator.play(clip,blend)
	animator.speed_scale=rate

func _play_once(clip: String, from: float, rate: float, blend: float) -> void:
	if not animator or not animator.has_animation(clip):return
	animator.get_animation(clip).loop_mode=Animation.LOOP_NONE
	animator.play(clip,blend);animator.seek(from,true);animator.speed_scale=rate

## v4.3: climb a ledge up to STEP_HEIGHT: lift, move on, settle back down onto walkable ground.
func _try_step_up(dir: Vector3, delta: float, speed: float) -> void:
	var t:=global_transform
	var motion:=dir.normalized()*maxf(0.14,speed*delta*1.5)
	if test_move(t,Vector3.UP*STEP_HEIGHT):return
	var up_t:=t.translated(Vector3.UP*STEP_HEIGHT)
	if test_move(up_t,motion):return
	var fwd_t:=up_t.translated(motion)
	var col:=KinematicCollision3D.new()
	if test_move(fwd_t,Vector3.DOWN*(STEP_HEIGHT+0.06),col):
		if col.get_normal().y>=cos(floor_max_angle) and col.get_travel().length()>0.005:
			global_transform=fwd_t.translated(col.get_travel())
			velocity.y=0.0
			steps_taken+=1

func _save_checkpoint() -> void:
	var f=FileAccess.open("res://evidence/player_checkpoint.json",FileAccess.WRITE)
	if f:f.store_string(JSON.stringify({"pilot_only":true,"position":[position.x,position.y,position.z],"yaw":yaw,"pitch":pitch}));f.close()

func _load_checkpoint() -> void:
	if not FileAccess.file_exists("res://evidence/player_checkpoint.json"):return
	var d=JSON.parse_string(FileAccess.get_file_as_string("res://evidence/player_checkpoint.json"))
	position=Vector3(d.position[0],d.position[1],d.position[2]);yaw=d.yaw;pitch=d.pitch
