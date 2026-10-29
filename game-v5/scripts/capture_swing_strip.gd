extends SceneTree
## Checkpoint 30 review: a 12-frame strip of one full axe chop cycle from a side camera and a front-quarter
## camera, so the arm path can be judged as motion, not single poses. Usage: -- --strip-prefix <name>.
## Rendered Forward+, HUD hidden, test-only state (no saves, no rewards). Output: evidence/swing-strip/.
func _initialize() -> void:_run.call_deferred()
func _run() -> void:
	var prefix="before"
	var args=OS.get_cmdline_user_args()
	if args.has("--strip-prefix"):prefix=args[args.find("--strip-prefix")+1]
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var resources=scene.starter_resources;resources.save_path="user://swing_strip_only.json"
	scene.audio_muted=true
	for layer in scene.find_children("*","CanvasLayer",true,false):layer.visible=false
	var actor=scene.player;actor.automatic=true;actor.auto_targets=[]
	actor.set_physics_process(false);resources.set_process(false)
	var work=actor.gathering_visual
	var node=resources.nodes.filter(func(n):return n.id=="PILOT_THAELUN_03")[0]
	var a=.3;var dir=Vector3(cos(a),0,sin(a))
	var p=node.root.position+dir*.85;p.y=scene.height_at(p.x,p.z)+.02
	actor.position=p
	var surface=resources._working_surface(node,p)
	if args.has("--strip-stance"):
		# Checkpoint 31+: stand where the assisted approach parks the player (0.82m, 0.56m from checkpoint 32).
		var d=p-surface.position;d.y=0;p=surface.position+d.normalized()*resources.assist_stance_for(node);p.y=scene.height_at(p.x,p.z)+.02
		actor.position=p;surface=resources._working_surface(node,p)
	work.stop();work.update_work(0,node,resources._tool_for(node),surface)
	var clip=actor.animator.get_animation(work.WORK_CLIP)
	actor.animator.play(work.WORK_CLIP,0.0);actor.animator.advance(.2);actor.animator.speed_scale=0
	var camera=Camera3D.new();root.add_child(camera);camera.current=true
	var f=node.root.global_position-p;f.y=0;f=f.normalized();var s=f.cross(Vector3.UP).normalized()
	var views={"side":[p+f*.35+s*3.0+Vector3.UP*1.25,p+f*.35+Vector3.UP*1.2,48.0],"frontq":[p+f*2.4-s*1.6+Vector3.UP*1.5,p+Vector3.UP*1.2,48.0]}
	# Checkpoint 32: behind the working shoulder, looking past it at the hand and the face (the front-quarter view is
	# blocked by the trunk at impact).
	views["rearq"]=[p-f*1.5+s*1.3+Vector3.UP*1.75,p+f*.45+Vector3.UP*1.1,44.0]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/swing-strip"))
	var rows=[]
	for i in 12:
		var phase=i/12.0
		work.clock=1.45*phase
		actor.animator.seek(clip.length*phase,true)
		for k in 4:await process_frame
		for view in views:
			camera.fov=views[view][2];camera.near=.1;camera.global_position=views[view][0];camera.look_at(views[view][1])
			for k in 6:await process_frame
			await RenderingServer.frame_post_draw
			var name="%s_%s_%02d.png"%[prefix,view,i]
			root.get_texture().get_image().save_png("res://evidence/swing-strip/"+name)
			rows.append({"image":name,"phase":phase,"view":view})
	FileAccess.open("res://evidence/swing-strip-%s.json"%prefix,FileAccess.WRITE).store_string(JSON.stringify({"prefix":prefix,"approach":[p.x,p.y,p.z],"rows":rows},"\t"))
	print("SWING_STRIP_DONE prefix=",prefix," frames=",rows.size())
	scene._finish(0)
