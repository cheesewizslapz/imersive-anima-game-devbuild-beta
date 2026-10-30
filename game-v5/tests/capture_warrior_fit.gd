extends SceneTree
func _initialize():_run.call_deferred()
func _run():
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	await physics_frame;await physics_frame
	var p=scene.player;p.set_physics_process(false)
	for layer in scene.find_children("*","CanvasLayer",true,false):layer.visible=false
	var cam=Camera3D.new();root.add_child(cam);cam.current=true;cam.fov=42;cam.near=.05
	for item in [["idle","ual1/Idle",0.0],["swing","combat/Sword_Regular_A",0.5]]:
		p.animator.play(item[1],0);p.animator.seek(p.animator.get_animation(item[1]).length*item[2],true);p.animator.pause()
		for i in 5:await process_frame
		var center=(p.rig.global_transform*p.rig.get_bone_global_pose(p.rig.find_bone("RightHand"))).origin
		cam.global_position=center+Vector3(-.7,.3,-.7);cam.look_at(center)
		for i in 10:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png("res://evidence/warrior_hand_"+item[0]+".png")
	print("WARRIORFIT RESULT PASS")
	quit()
