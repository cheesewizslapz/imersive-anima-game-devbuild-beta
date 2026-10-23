extends SceneTree
## Nonstop-1 impact audio gate. Fires the real contact feedback three times per material (AXE = wood, PICK = stone)
## and reads the PilotWork bus through an AudioEffectCapture: plays per material, which clip pool each player holds,
## signal peak per material, and that M-mute blocks both. Needs a real audio driver (run rendered, not --headless).
## "-- --quiet-master" mutes the Master bus so nothing reaches the speakers (the capture sits on PilotWork).
## Usage: -- --audio-prefix <name>. Output: evidence/impact-audio-<name>.json. Not a listening verdict.
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var args=OS.get_cmdline_user_args()
	var prefix="check"
	if args.has("--audio-prefix"):prefix=args[args.find("--audio-prefix")+1]
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	scene.starter_resources.save_path="user://impact_audio_check_only.json"
	var actor=scene.player;actor.set_physics_process(false);scene.starter_resources.set_process(false)
	var fb=actor.gathering_visual.feedback
	fb.enable_audio_review()
	if args.has("--quiet-master"):AudioServer.set_bus_mute(0,true)
	var surface={"position":actor.global_position+Vector3(0,1.0,.6),"normal":Vector3(0,0,-1)}
	var report={"prefix":prefix,"driver":AudioServer.get_driver_name() if AudioServer.has_method("get_driver_name") else "","quiet_master":args.has("--quiet-master"),"materials":{}}
	for kind in ["AXE","PICK"]:
		var player=fb.sound_for(kind)
		var pool=[]
		if player and player.stream is AudioStreamRandomizer:
			for i in player.stream.streams_count:pool.append(player.stream.get_stream(i).resource_path)
		elif player and player.stream:pool.append(player.stream.resource_path)
		var plays_before=fb.material_plays.get(kind,0)
		fb.review_peak=0.0;fb.review_channels=0
		for n in 3:
			fb.emit_shards(surface,kind,9000+n)
			await create_timer(.45).timeout
		report.materials[kind]={"pool":pool,"plays":fb.material_plays.get(kind,0)-plays_before,"peak":fb.review_peak,"sampled_channels":fb.review_channels,"volume_db":player.volume_db if player else 0.0}
	var total_before=fb.sound_plays
	scene.audio_muted=true
	for kind in ["AXE","PICK"]:fb.emit_shards(surface,kind,9100)
	await create_timer(.2).timeout
	var mute_ok=fb.sound_plays==total_before and not fb.sound_for("AXE").playing and not fb.sound_for("PICK").playing
	scene.audio_muted=false
	report["mute_blocks_both"]=mute_ok
	var wood=report.materials.AXE;var stone=report.materials.PICK
	var stone_is_mining=stone.pool.size()>0 and stone.pool.all(func(p):return "impactMining" in p)
	var wood_has_no_mining=wood.pool.size()>0 and wood.pool.all(func(p):return not "impactMining" in p)
	report["passed"]=mute_ok and wood.plays==3 and stone.plays==3 and wood.peak>0 and stone.peak>0 and stone_is_mining and wood_has_no_mining
	report["boundary"]="Signal and routing only: each material plays its own clip pool and reaches the work bus. Not a listening, loudness or mix verdict."
	FileAccess.open("res://evidence/impact-audio-%s.json"%prefix,FileAccess.WRITE).store_string(JSON.stringify(report,"\t"))
	print("IMPACT_AUDIO passed=",report.passed," wood_plays=",wood.plays," wood_peak=",snappedf(wood.peak,.0001)," stone_plays=",stone.plays," stone_peak=",snappedf(stone.peak,.0001)," mute=",mute_ok)
	print("IMPACT_AUDIO_DONE prefix=",prefix)
	if args.has("--quiet-master"):AudioServer.set_bus_mute(0,false)
	scene._finish(0)
