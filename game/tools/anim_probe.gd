extends SceneTree
## Which tracks the attack clip drives on the hand and fingers (charpolish, Oct 12, 2026).
func _initialize() -> void:
	for lib_path: String in ["res://assets/characters/ual/ual1_lib.res", "res://assets/characters/ual/ual2_lib.res"]:
		var lib: AnimationLibrary = load(lib_path)
		for clip: String in ["Sword_Regular_A", "Idle", "Walk"]:
			if not lib.has_animation(clip):
				continue
			var a := lib.get_animation(clip)
			var pos := 0
			var rot := 0
			var sc := 0
			var hand_pos: Array = []
			for i: int in a.get_track_count():
				var p := str(a.track_get_path(i))
				var t := a.track_get_type(i)
				if t == Animation.TYPE_POSITION_3D:
					pos += 1
					if p.contains("Hand") or p.contains("Index") or p.contains("Thumb") or p.contains("Middle") or p.contains("Ring") or p.contains("Little"):
						hand_pos.append(p.get_slice(":", 1))
				elif t == Animation.TYPE_ROTATION_3D:
					rot += 1
				elif t == Animation.TYPE_SCALE_3D:
					sc += 1
			print("ANIM ", lib_path.get_file(), " ", clip, " len=", a.length, " pos=", pos, " rot=", rot, " scale=", sc, " hand/finger position tracks=", hand_pos.size(), " ", hand_pos.slice(0, 6))
	quit(0)
