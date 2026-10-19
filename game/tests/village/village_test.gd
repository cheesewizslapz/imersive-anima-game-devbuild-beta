extends Node3D
## Village preview (world-build, Oct 13 2026): flat ground, the village_01 layout, three camera shots saved next to this script.

var _t := 0.0
var _shot := 0
var _busy := false
const CAMS := [[Vector3(26, 22, -30), Vector3(0, 0, 0)], [Vector3(0, 5, -27), Vector3(0, 2, 0)], [Vector3(-9, 2.2, 3), Vector3(6, 1.6, -3)]]


func _process(dt: float) -> void:
	_t += dt
	if not _busy and _shot < CAMS.size() and _t > 2.0 + 1.0 * _shot:
		_busy = true
		var cam: Camera3D = $Cam
		cam.position = CAMS[_shot][0]
		cam.look_at(CAMS[_shot][1])
		await RenderingServer.frame_post_draw
		await RenderingServer.frame_post_draw
		get_viewport().get_texture().get_image().save_png("res://tests/village/village_%d.png" % _shot)
		_shot += 1
		_busy = false
	if _t > 6.0:
		get_tree().quit()
