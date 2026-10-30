extends SceneTree
## Preliminary probe only: (0,1,0) is an assumed hand-local point, not an attached sword tip.
## PASS means the clips were sampled; it does not validate the speeds or impact frames.

func _initialize() -> void:
	_run.call_deferred()

func _run() -> void:
	var body: Node3D = load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate()
	root.add_child(body)
	var rig: Skeleton3D = body.find_children("*", "Skeleton3D", true, false)[0]
	var ap: AnimationPlayer = body.find_children("*", "AnimationPlayer", true, false)[0]
	var hand := rig.find_bone("RightHand")
	if hand < 0:
		print("TIP RESULT FAIL: RightHand missing")
		quit(1)
		return
	for clip: String in ["Sword_Regular_A", "Sword_Regular_B", "Sword_Dash"]:
		if not ap.has_animation(clip):
			print("TIP RESULT FAIL: missing ", clip)
			quit(1)
			return
		ap.play(clip)
		var length := ap.get_animation(clip).length
		var n := int(ceil(length * 240.0))
		var dt := length / n
		var prev := Vector3.ZERO
		var best := 0.0
		var best_time := 0.0
		for i: int in n + 1:
			ap.seek(i * dt, true)
			var p: Vector3 = rig.global_transform * (rig.get_bone_global_pose(hand) * Vector3(0, 1.0, 0))
			if i > 0:
				var speed := p.distance_to(prev) / dt
				if speed > best:
					best = speed
					best_time = (i - 0.5) * dt
			prev = p
		print("TIP %s length=%.4f peak=%.4f speed=%.3f tip local=(0,1,0)" % [clip, length, best_time, best])
	print("TIP RESULT PASS")
	quit(0)
