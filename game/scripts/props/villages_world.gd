extends Node3D
## Places every village from data/world8k/villages.json that has a centre (world-build, Oct 13 2026).
## Added by hub_main.gd. Each village: one Node3D at its centre (ground height from Terrain3D), turned by rot_y,
## pieces snapped to the ground one by one, hub plants cleared inside the fence. Villages without a centre are layouts only.
## Monster spawns keep out of villages too (ambient_life.gd reads the same file).

const VILLAGE := preload("res://scripts/props/village.gd")

var placed: Array[String] = []


func _ready() -> void:
	name = "Villages"
	_place.call_deferred()


func _place() -> void:
	var data: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/world8k/villages.json"))
	if not (data is Dictionary):
		push_warning("villages_world: villages.json missing or broken")
		return
	var td := _terrain_data()
	for v: Dictionary in (data as Dictionary).get("villages", []):
		var c: Variant = v.get("centre")
		if not (c is Array) or (c as Array).size() < 2:
			continue
		var x := float(c[0])
		var z := float(c[1])
		var y := 0.0
		if td:
			var h: Variant = td.call("get_height", Vector3(x, 0.0, z))
			if h != null and not is_nan(float(h)) and float(h) > -1000.0:
				y = float(h)
		var n := Node3D.new()
		n.set_script(VILLAGE)
		n.name = str(v.get("id"))
		n.set("village_id", str(v.get("id")))
		n.set("snap_to_ground", true)
		n.set("terrain_data", td)
		n.set("clear_plants", true)
		n.set("clear_radius_m", float(v.get("radius_m", 15.0)) + 1.0)
		n.position = Vector3(x, y, z)
		n.rotation_degrees.y = float(v.get("rot_y", 0.0))
		add_child(n)
		placed.append(str(v.get("id")))
	print("VILLAGES placed %d: %s" % [placed.size(), ", ".join(placed)])


func _terrain_data() -> Object:
	var root: Node = get_tree().current_scene if get_tree() else get_parent()
	if root == null:
		return null
	for t: Node in root.find_children("*", "Terrain3D", true, false):
		var d: Object = t.get("data")
		if d and d.has_method("get_height"):
			return d
	return null
