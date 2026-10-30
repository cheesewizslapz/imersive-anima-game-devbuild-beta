extends SceneTree
const Lib=preload("res://tests/opening_test_lib.gd")
const Cap=preload("res://tests/capture_lib.gd")
class Dummy extends Node3D:
	var id="test_target";var display_name="Test target";var hp=9999;var max_hp=9999;var level=10;var state="idle"
	func targetable():return true
	func take_hit(amount,_attacker):return amount
	func stagger(_duration):pass
func _initialize():_run.call_deferred()
func _run():
	var L=Lib.new(self,"WARRIORPIC")
	if not await L.load_scene():_finish(L);return
	await L.choose_origin_first()
	var p=L.player();var m=L.melee();var cp=L.campaign().class_progress
	cp.xp=cp.xp_for_level(10)
	for node in m.node_of.values():L.campaign().state.choices["learned:"+str(node)]=true
	var tree=L.scene.starter_resources.nodes[0].root
	var at=tree.global_position+Vector3(2,0,2)
	at.y=L.scene.height_at(at.x,at.z)+.1
	p.global_position=at;p.velocity=Vector3.ZERO
	p.set_physics_process(false);m.set_physics_process(false)
	for node in L.scene.find_children("*","Node",true,false):
		if node.get_script() and node.get_script().resource_path=="res://scripts/world/opening_mq01.gd":node.set_process(false)
	for layer in L.scene.find_children("*","CanvasLayer",true,false):layer.visible=false
	for label in L.scene.find_children("*","Label3D",true,false):label.visible=false
	var target=Dummy.new();L.scene.add_child(target);target.global_position=p.global_position+Vector3(0,0,2);m.select(target)
	var cam=Camera3D.new();root.add_child(cam);cam.fov=40;cam.near=.05;cam.current=true
	var look=p.global_position+Vector3.UP*.95
	cam.global_position=look+Vector3(-2.25,.4,2.25);cam.look_at(look)
	var cap=Cap.new();cap.precise=false
	cap.clear_line(cam,AABB(p.global_position+Vector3(-.7,0,-.7),Vector3(1.4,2.1,1.4)),[p])
	var ids=["CL01_A01","CL01_A08","CL01_A09","CL01_A02","CL01_A10","CL01_A03"]
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://evidence/warrior_l10"))
	for row in ids.size():
		var ability=ids[row]
		cam.fov=50 if ability=="CL01_A10" else 44
		cam.global_position=look+Vector3(2.25 if ability in ["CL01_A02","CL01_A08"] else -2.25,.4,2.25);cam.look_at(look)
		m.pending={};m.charge={};m.cooldowns={};m.gcd_ready=0.;cp.resource=100
		var result=m.try_use(ability)
		if not L.check(bool(result.ok),"commit "+ability+" "+str(result)):continue
		var clip=p.animator.current_animation;var length=p.animator.get_animation(clip).length
		for col in 3:
			var phase=[.02,.50,.98][col]
			if ability in ["CL01_A02","CL01_A08"] and col>0:phase=.5
			p.combat_ready_until=1e12;p.combat_sword.visible=true;p.combat_shield.visible=true  # weapons drawn as in a real fight (2026-10-30 sheathe rule)
			p.animator.stop();p.animator.play(clip,0.0);p.animator.seek(length*phase,true);p.animator.pause()
			for i in 4:await process_frame
			await RenderingServer.frame_post_draw
			root.get_texture().get_image().save_png("res://evidence/warrior_l10/%d_%d.png"%[row,col])
	_finish(L)
func _finish(L):
	print("WARRIORPIC RESULT ","PASS" if L.fails.is_empty() else "FAIL")
	quit(0 if L.fails.is_empty() else 1)
