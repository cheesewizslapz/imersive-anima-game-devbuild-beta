extends SceneTree
## Diagnostic (2026-10-29, Tyler's first play: flat dark-green screen, no 3D world, HUD overlap). Starts the game with
## the opening on (as Start-Game.cmd does), waits, saves screenshots, and lists every visible Control that covers more
## than half the screen, plus the active camera and the world's visibility. Measurement only; nothing is saved.
func _initialize() -> void:_run.call_deferred()
func _covering(n: Node, out: Array, vp: Vector2) -> void:
	if n is Control and n.is_visible_in_tree():
		var r: Rect2 = n.get_global_rect()
		if r.size.x * r.size.y > 0.5 * vp.x * vp.y:
			out.append("%s (%s) rect=%s modulate_a=%.2f self_a=%.2f" % [n.get_path(), n.get_class(), r, n.modulate.a, n.self_modulate.a])
	for c in n.get_children():_covering(c, out, vp)
func _run() -> void:
	var scene=load("res://pilot.tscn").instantiate();root.add_child(scene)
	var vp:=Vector2(root.size)
	for t in [3.0, 8.0]:
		var target=Time.get_ticks_msec()+int(t*1000)
		while Time.get_ticks_msec()<target:await process_frame
		await RenderingServer.frame_post_draw
		root.get_texture().get_image().save_png(ProjectSettings.globalize_path("res://evidence/diag_opening_%ds.png"%int(t)))
		var cov=[];_covering(root,cov,vp)
		var cam=root.get_camera_3d()
		print("DIAG t=",t," camera=",(cam.get_path() if cam else "NONE")," cam_pos=",(cam.global_position if cam else Vector3.ZERO)," world_visible=",(scene.world.visible if scene.get("world") else "?"))
		for c in cov:print("DIAG cover ",c)
	print("DIAG RESULT PASS")
	quit(0)
