extends SceneTree
const Lib=preload("res://tests/opening_test_lib.gd")
func _initialize():_run.call_deferred()
func _run():
	var L=Lib.new(self,"GRIPBASE")
	if not await L.load_scene():quit(1);return
	await L.choose_origin_first()
	var p=L.player();p.set_physics_process(false)
	for layer in L.scene.find_children("*","CanvasLayer",true,false):layer.visible=false
	for label in L.scene.find_children("*","Label3D",true,false):label.visible=false
	p.combat_sword.visible=true;p.combat_shield.visible=true
	var cam=Camera3D.new();root.add_child(cam);cam.current=true;cam.fov=35;cam.near=.01
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/warrior_grip_baseline"))
	for pose in [["idle","combat/Sword_Idle",0.0],["swing","combat/Sword_Regular_A",0.5]]:
		p.animator.stop();p.animator.play(pose[1],0);p.animator.seek(p.animator.get_animation(pose[1]).length*pose[2],true);p.animator.pause()
		for i in 5:await process_frame
		for side in ["Right","Left"]:
			var hand=p.rig.global_transform*p.rig.get_bone_global_pose(p.rig.find_bone(side+"Hand"))
			var center=hand.origin
			cam.global_position=center+hand.basis.orthonormalized()*Vector3(.18,.13,.28)
			cam.look_at(center,Vector3.UP)
			for i in 5:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://evidence/warrior_grip_baseline/%s_%s.png"%[pose[0],side.to_lower()])
	print("GRIPBASE RESULT PASS")
	quit()
