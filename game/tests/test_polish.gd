extends SceneTree
## Hub polish checks (hub_polish, Oct 11, 2026). Headless:
##   godot --headless --debug --fixed-fps 60 --path . --script res://tests/test_polish.gd
## Prints POLISH lines and ends with RESULT PASS or RESULT FAIL.
##  1. the polish plants exist and found their rows (pebbles, stones, reeds, sandbars, lily pads...)
##  2. the clearing's cracked stone is on in the terrain material
##  3. the waterfall has its mist and foam ring
##  4. build-1-40 A1: the garage is gone, and with it the bot dock, the cleaner bots and the interior culler
##     (their old checks 4 and 5 are retired with the garage)

const SCENE := "res://scenes/hub/hub_main.tscn"
var checks: Array = []


func _initialize() -> void:
	_run.call_deferred()


func _check(name: String, ok: bool, note: String = "") -> void:
	checks.append([name, ok, note])


func _run() -> void:
	var t0 := Time.get_ticks_msec()
	var hub := (load(SCENE) as PackedScene).instantiate() as Node3D
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	for _i in 10:
		await physics_frame

	# 1. plants
	var pol := hub.get_node_or_null(^"Flora/Polish")
	var kinds := {}
	var with_rows := 0
	var chunks := 0
	if pol:
		for sg: Node in pol.get_children():
			for c: Node in sg.get_children():
				chunks += 1
				if int(c.get("instance_total")) > 0:
					with_rows += 1
					kinds[String(sg.name)] = true
	var want := ["polish_pebbles", "polish_stones", "polish_reeds", "polish_sandbar", "polish_lily_pads", "moss_tuft"]
	var missing := want.filter(func(k: String) -> bool: return not kinds.has(k))
	_check("polish plants built (pebbles, stones, reeds, sandbars, lily pads, rim moss)", pol != null and missing.is_empty() and with_rows > chunks * 0.9,
		"%d chunks, %d with plants; missing %s" % [chunks, with_rows, missing])

	# 2. clearing stone (set on the live terrain material by Terrain/TerrainParams when the game starts)
	var tp := hub.get_node_or_null(^"Terrain/TerrainParams")
	var terr := hub.get_node_or_null(^"Terrain/Terrain3D")
	var mat: Object = terr.get("material") if terr else null
	var live: Variant = mat.call("get_shader_param", "clearing_strength") if mat else null
	var want_on := tp != null and float((tp.get("params") as Dictionary).get("clearing_strength", 0.0)) > 0.99 and int(tp.get("applied")) >= 1
	_check("clearing stone switched on for the terrain", want_on and (live == null or float(live) > 0.99),
		"applied %s, live value %s (headless runs have no live terrain material)" % [tp.get("applied") if tp else "-", str(live)])

	# 3. waterfall
	var splash := hub.get_node_or_null(^"Terrain/Water/WaterfallSplash")
	var ok_splash := splash != null and splash.get_node_or_null(^"Mist") != null and splash.get_node_or_null(^"FoamRing") != null
	_check("waterfall mist and foam ring", ok_splash, str(splash.global_position) if splash else "none")

	# 4. build-1-40 A1 (2026-10-19): the garage is removed, so the bot dock, the cleaner bots and the interior culler
	# checks are retired (the pre-build-1-40 backup has them). What stays: the garage and its culler are really gone.
	_check("the garage, its bot dock, bots and interior culler are gone", hub.get_node_or_null(^"Garage") == null
		and hub.get_node_or_null(^"Life/Bots") == null and hub.find_children("*", "InteriorCull", true, false).is_empty())
	_finish(t0)


func _finish(t0: int) -> void:
	var passed := 0
	for c: Array in checks:
		if c[1]:
			passed += 1
		print("POLISH %s  %s  %s" % ["PASS" if c[1] else "FAIL", c[0], c[2]])
	var ok := passed == checks.size()
	print("POLISH %d/%d checks passed in %.1f s; RESULT %s" % [passed, checks.size(), float(Time.get_ticks_msec() - t0) / 1000.0, "PASS" if ok else "FAIL"])
	quit(0 if ok else 1)
