extends Node
## Real-world boss test: loads the real hub, teleports the player near each boss zone, waits for the spawner to
## place the boss, then reports its position / ground / scale and takes a screenshot from a free camera.
const Hab := preload("res://scripts/ambient/habitat_map.gd")
var _cam: Camera3D

func _ready() -> void:
	_run()

func _find_boss(life: Node3D, zid: String) -> Node3D:
	for k: Variant in (life.get("monsters") as Dictionary).keys():
		if str(k).begins_with(zid):
			return (life.get("monsters") as Dictionary)[k]
	return null

func _run() -> void:
	await get_tree().process_frame
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.1)
	add_child(hub)
	for _i in 90:
		await get_tree().physics_frame
	var life := hub.get_node_or_null(^"AmbientLife") as Node3D
	print("BWORLD life=", life != null)
	if life == null:
		get_tree().quit()
		return
	var hab: RefCounted = life.get("hab")
	var player: Node3D = hub.get_node("Player")
	_cam = Camera3D.new()
	_cam.far = 1500.0
	hub.add_child(_cam)
	for zid: String in ["w8_boss_dragon", "w8_boss_demon"]:
		var z: Dictionary = hab.call("find_zone", zid)
		var zc := Hab.v3(z["centre"])
		print("BWORLD zone ", zid, " centre=", zc, " radius=", z.get("radius"), " kinds=", z.get("kinds"), " slots=", z.get("slots"))
		var spot := zc + Vector3(110.0, 0.0, 0.0)
		var y: float = hab.call("ground_y", spot.x, spot.z)
		life.set("use_focus", true)
		life.set("focus", Vector3(spot.x, y, spot.z))
		var boss: Node3D = null
		for f in 900:
			await get_tree().process_frame
			player.global_position = Vector3(spot.x, y + 1.0, spot.z)
			if f % 20 == 0:
				boss = _find_boss(life, zid)
				if boss:
					break
		if boss == null:
			print("BWORLD NO BOSS spawned for ", zid, " stats=", life.call("stats"))
			continue
		var gy: float = hab.call("ground_y", boss.global_position.x, boss.global_position.z)
		print("BWORLD boss ", zid, " kind=", boss.get("kind"), " pos=", boss.global_position, " ground=", gy, " level=", boss.get("level"), " state=", boss.get("state"))
		for i in 2:
			for _j in 90:
				await get_tree().process_frame
				player.global_position = Vector3(spot.x, y + 1.0, spot.z)
			var bp := boss.global_position
			var dir := Vector3(0.6, 0.0, 0.8)
			_cam.global_position = bp + dir * 120.0 + Vector3(0, 45, 0)
			_cam.look_at(bp + Vector3(0, 20, 0))
			_cam.current = true
			await get_tree().process_frame
			await get_tree().process_frame
			get_viewport().get_texture().get_image().save_png(ProjectSettings.globalize_path("res://tests/boss_fx/world_%s_%d.png" % [zid, i]))
			print("BWORLD shot ", zid, " ", i, " bosspos=", boss.global_position, " state=", boss.get("state"))
	print("BWORLD DONE")
	get_tree().quit()
