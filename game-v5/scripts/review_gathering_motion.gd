extends SceneTree
func _initialize() -> void:
	_run.call_deferred()
func key(code: int,pressed: bool) -> void:
	var event=InputEventKey.new();event.physical_keycode=code;event.keycode=code;event.pressed=pressed;Input.parse_input_event(event)
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources;resources.save_path="user://gathering_motion_review_only.json"
	# Checkpoint 32: the fixed review spot sits outside the 0.56m axe stance band, so the assist would turn the
	# pinned player mid-action and the locked feet read as sliding. The step-in is covered by check_assist.gd.
	resources.assist_enabled=false
	resources.inventory={};resources.xp={"SK03":0,"SK08":0};resources.depleted={}
	for node in resources.nodes:resources._set_depleted(node,false)
	scene.player.automatic=true;scene.player.auto_targets=[];scene.player.visible=true
	var camera=Camera3D.new();root.add_child(camera);camera.current=true;camera.fov=55
	var cases=[]
	var visual=scene.player.gathering_visual
	visual.feedback.enable_audio_review()
	# Checkpoint 28: body probe is the last modifier, so foot positions are the rendered pose (read inside the chain).
	var probe=load("res://scripts/body_probe_modifier.gd").new();scene.player.rig.add_child(probe)
	var clip=scene.player.animator.get_animation(visual.WORK_CLIP)
	var seam_gap=0.0
	var seam_component_delta=0.0
	for track in clip.get_track_count():
		if clip.track_get_type(track)==Animation.TYPE_ROTATION_3D:
			seam_gap=maxf(seam_gap,clip.rotation_track_interpolate(track,0).angle_to(clip.rotation_track_interpolate(track,clip.length)))
			var first=clip.track_get_key_value(track,0);var last=clip.track_get_key_value(track,clip.track_get_key_count(track)-1)
			for axis in 4:seam_component_delta=maxf(seam_component_delta,absf(first[axis]-last[axis]))
	for index in [0,9]:
		var node=resources.nodes[index]
		scene.player.gathering_visual.contact_modifier.contact_samples=0
		scene.player.gathering_visual.contact_modifier.max_contact_error=0.0
		scene.player.gathering_visual.contact_modifier.reach_clamped_samples=0
		scene.player.gathering_visual.contact_modifier.arc_reach_clamped_samples=0
		var grip_min_gap=1.0;var grip_max_tip_gap=-1.0;var thumb_min_gap=1.0;var grip_frames=0
		probe.reset_feet();probe.recording=false;var actor_start=Vector3.INF;var actor_drift=0.0
		var max_progress=0.0;var blocks={};var cancels=0;var was_active=false
		if visual.body_modifier:visual.body_modifier.leg_clamped_samples=0;visual.body_modifier.max_foot_lock_error=0.0
		var p=node.root.position+Vector3(1.0,0,.2);p.y=scene.height_at(p.x,p.z)+.08
		scene.player.position=p;scene.player.velocity=Vector3.ZERO;scene.player.yaw=atan2(-1.0,-.2)+PI
		camera.global_position=p+Vector3(1.6,1.9,-3.2);camera.look_at(p+Vector3(-.5,1.1,0))
		await create_timer(.25).timeout;key(KEY_E,true)
		var samples=[];var stages=[.15,.35,.65];var started=Time.get_ticks_msec()
		while Time.get_ticks_msec()-started<30000:
			await process_frame
			var current_visual=scene.player.gathering_visual
			max_progress=maxf(max_progress,resources.progress)
			if resources.last_block!="":blocks[resources.last_block]=true
			if was_active and resources.active.is_empty() and resources.inventory.get(node.item,0)==0:cancels+=1
			was_active=not resources.active.is_empty()
			# Foot slide: world foot/toe drift while the swing is fully driven (contact modifier drive weight 1).
			probe.recording=current_visual.working and current_visual.contact_modifier.drive_weight>.99
			if probe.recording:
				if actor_start==Vector3.INF:actor_start=scene.player.global_position
				actor_drift=maxf(actor_drift,scene.player.global_position.distance_to(actor_start))
			if current_visual.working and current_visual.grip_modifier and current_visual.grip_modifier.weight>.99:
				var gaps=current_visual.grip_modifier.measure_gaps()
				if not gaps.is_empty():
					grip_frames+=1
					for finger in ["Index","Middle","Ring","Little"]:grip_min_gap=minf(grip_min_gap,gaps[finger].min_gap_m);grip_max_tip_gap=maxf(grip_max_tip_gap,gaps[finger].tip_gap_m)
					thumb_min_gap=minf(thumb_min_gap,gaps.Thumb.min_gap_m)
			if current_visual.working and samples.size()<3:
				var phase=fmod(visual.clock,1.45)/1.45
				if phase>=stages[samples.size()] and visual.clock<1.45:
					var image_name=("woodcutting" if index==0 else "mining")+"_motion_%d.png"%samples.size()
					await RenderingServer.frame_post_draw;root.get_texture().get_image().save_png("res://evidence/"+image_name)
					var head=visual.tool.to_global(Vector3(0,.5,0))
					samples.append({"image":image_name,"phase":phase,"head_world":[head.x,head.y,head.z],"rendered_hand_attachment_error_m":visual.socket.global_position.distance_to(visual.contact_modifier.rendered_hand_world.origin),"family":visual.family})
			if resources.depleted.has(node.id):break
		key(KEY_E,false);await process_frame;await process_frame
		cases.append({"node":node.id,"samples":samples,"max_rendered_attachment_error_m":samples.map(func(row):return row.rendered_hand_attachment_error_m).max(),"work_samples":scene.player.gathering_visual.samples,"attachment_samples":scene.player.gathering_visual.attachment_samples,"active_clip":scene.player.gathering_visual.WORK_CLIP,"handedness":"right hand only","contact_samples":scene.player.gathering_visual.contact_modifier.contact_samples,"contact_error_m":scene.player.gathering_visual.contact_modifier.max_contact_error,"reach_clamped_samples":scene.player.gathering_visual.contact_modifier.reach_clamped_samples,"arc_reach_clamped_samples":scene.player.gathering_visual.contact_modifier.arc_reach_clamped_samples,"grip_mode":scene.player.gathering_visual.grip_mode,"arc_mode":scene.player.gathering_visual.arc_mode,"grip_frames":grip_frames,"finger_min_gap_m":grip_min_gap,"finger_max_tip_gap_m":grip_max_tip_gap,"thumb_min_gap_m":thumb_min_gap,"body_mode":visual.body_mode,"foot_slide_m":probe.max_foot_slide,"foot_samples":probe.foot_samples,"actor_drift_while_driven_m":actor_drift,"leg_clamped_samples":visual.body_modifier.leg_clamped_samples if visual.body_modifier else 0,"foot_lock_error_m":visual.body_modifier.max_foot_lock_error if visual.body_modifier else 0.0,"tool_hidden_after_completion":not scene.player.gathering_visual.working and scene.player.gathering_visual.tools.values().all(func(n):return not n.visible),"idle_restored":scene.player.animator.current_animation=="ual1/Idle","yield":resources.inventory.get(node.item,0),"max_progress_s":max_progress,"blocks_seen":blocks.keys(),"cancels":cancels,"window_focused":DisplayServer.window_is_focused()})
	var plays_before_mute=visual.feedback.sound_plays
	key(KEY_M,true);await process_frame;key(KEY_M,false);await process_frame
	var muted=scene.audio_muted
	visual.feedback._play_contact_sound({"position":scene.player.position},"AXE",RandomNumberGenerator.new())
	await process_frame
	var mute_blocked_sound=muted and visual.feedback.sound_plays==plays_before_mute and not visual.feedback.wood_sound.playing
	key(KEY_M,true);await process_frame;key(KEY_M,false);await process_frame
	var passed=mute_blocked_sound and not scene.audio_muted and seam_component_delta<.00001 and seam_gap<.005 and visual.feedback.bursts>=2 and visual.feedback.sound_plays>=1 and visual.feedback.review_peak>0 and cases.all(func(c):return c.samples.size()==3 and c.attachment_samples>100 and c.handedness=="right hand only" and c.tool_hidden_after_completion and c.idle_restored and c.yield==3 and c.contact_samples>0 and c.contact_error_m<.08 and c.max_rendered_attachment_error_m<.01 and c.reach_clamped_samples==0 and (c.grip_mode!="fitted" or (c.grip_frames>100 and c.finger_min_gap_m>-.005 and c.finger_max_tip_gap_m<.01)) and (c.body_mode!="weight" or (c.foot_samples>100 and c.foot_slide_m<.005 and c.leg_clamped_samples==0)))
	FileAccess.open("res://evidence/render-gathering-motion.json",FileAccess.WRITE).store_string(JSON.stringify({"passed":passed,"loop_pose_gap_radians":seam_gap,"loop_key_component_delta":seam_component_delta,"feedback_bursts":visual.feedback.bursts,"work_audio_mute_verified":mute_blocked_sound,"wood_sound_plays":visual.feedback.sound_plays,"wood_sound_peak":visual.feedback.review_peak,"wood_sound_sampled_channels":visual.feedback.review_channels,"visual_acceptance":false,"cases":cases,"handedness":"single-handed","tool_lengths_m":{"AXE":.65,"PICK":.75},"grip_fit_acceptance":"Visual review required. Finger gaps are bone-axis samples against the measured handle cylinder minus an assumed 6.5mm finger radius, not skin-mesh contact.","coverage":"Actual Forward+ animated reference rig, smaller licensed catalogue tools and a local one-hand adaptation with planted idle legs/hips and free off-hand; right-arm contact correction and close-range work gating; contact measurements concern the collision surface, not perfect finger or bark contact with three phase captures each. Test-only inventory. Not final character/art/animation acceptance; no combat weapon asset swap implemented."},"\t"))
	DirAccess.remove_absolute(resources.save_path);print("GATHERING_MOTION passed=",passed);scene._finish(0 if passed else 1)
