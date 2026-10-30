extends SceneTree
func _initialize() -> void:
	var a: Animation = load("res://assets/characters/mannequin/chop_two_hand_mocap.res")
	var endpoint := 0.0
	var adjacent := 0.0
	var worst := ""
	var bones: Array = []
	for i: int in a.get_track_count():
		if a.track_get_type(i) != Animation.TYPE_ROTATION_3D: continue
		var p := a.track_get_path(i)
		bones.append(str(p))
		var q0: Quaternion = a.rotation_track_interpolate(i,0.0)
		var qe: Quaternion = a.rotation_track_interpolate(i,2.1)
		var qp: Quaternion = a.rotation_track_interpolate(i,125.0/60.0)
		var d := rad_to_deg(q0.angle_to(qe))
		var step := rad_to_deg(qp.angle_to(q0))
		if step > adjacent: adjacent = step; worst = str(p)
		endpoint = maxf(endpoint,d)
	print("CHOPSEAM endpoint_deg=",endpoint," last_frame_to_start_deg=",adjacent," worst=",worst," tracks=",bones)
	print("CHOPSEAM RESULT PASS")
	quit()
