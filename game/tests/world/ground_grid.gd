extends Node
## Ground grid (world-build, Oct 15, 2026): dumps live terrain heights over one area to captures/sweep/ground_grid.json,
## so pieces can be placed on real ground. Area and step are the constants below. Quits when done.
const AREA := Rect2(-3300, 1980, 300, 320)
const STEP := 4.0
const OUT := "res://captures/sweep/ground_grid.json"


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var hub: Node3D = (load("res://scenes/hub/hub_main.tscn") as PackedScene).instantiate()
	add_child(hub)
	for _i in 120:
		await get_tree().physics_frame
	var td: Object = null
	for t: Node in hub.find_children("*", "Terrain3D", true, false):
		td = t.get("data")
	var rows: Array = []
	var z := AREA.position.y
	while z <= AREA.end.y:
		var row: Array = []
		var x := AREA.position.x
		while x <= AREA.end.x:
			var h: Variant = td.call("get_height", Vector3(x, 0, z)) if td else null
			if h != null and not is_nan(float(h)):
				row.append(snappedf(float(h), 0.01))
			else:
				row.append(null)
			x += STEP
		rows.append(row)
		z += STEP
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	f.store_string(JSON.stringify({"x0": AREA.position.x, "z0": AREA.position.y, "step": STEP, "rows": rows}))
	f.close()
	print("GRID rows %d" % rows.size())
	get_tree().quit()
