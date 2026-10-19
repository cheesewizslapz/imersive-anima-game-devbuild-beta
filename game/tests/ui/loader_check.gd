extends Node
## Loader check (world-build, Oct 14, 2026): the parts of tests/test_start_screen.gd that touch the new loading
## screen, as a scene (that test runs with --script, which the PC's runner here can't start). A real trip through
## the Loader to tests/start_probe.tscn with the full grab and again with reduce motion; checks the bar only moves
## forward from 0 to 1, the screen shows once and is gone afterwards, the grab's length is waited for, the probe scene
## is the one playing, and the tip and art lists still load. Writes res://tests/ui/loader_check_results.txt.
const PROBE := "res://tests/start_probe.tscn"
const OUT := "res://tests/ui/loader_check_results.txt"
var lines: Array[String] = []
var fails := 0


func check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	var l := "%s  %s%s" % ["PASS" if ok else "FAIL", what, ("  (" + detail + ")") if detail != "" else ""]
	lines.append(l)
	print("LCHECK ", l)


func _ready() -> void:
	_run.call_deferred()


func _run() -> void:
	var tree := get_tree()
	# this checker must outlive the scene changes: a stand-in becomes the "current scene" that the Loader replaces
	var stand := Node.new()
	stand.name = "StandIn"
	tree.root.add_child(stand)
	tree.current_scene = stand
	var loader: Node = get_node("/root/Loader")
	for mode: int in [1, 0]:
		var samples: Array[float] = []
		var cb := func(v: float) -> void: samples.append(v)
		loader.connect("progress_changed", cb)
		var shown := [0]
		var cb2 := func() -> void: shown[0] += 1
		loader.connect("shown", cb2)
		loader.call("_ensure_screen")
		var screen: Node = loader.get("screen")
		screen.set("motion_override", mode)
		var t0 := Time.get_ticks_msec()
		var ok: bool = await loader.call("change_scene", PROBE, {"title": "Probe", "caption": "Loading", "lore": "A test place."})
		var took := float(Time.get_ticks_msec() - t0) / 1000.0
		var mono := true
		for i in range(1, samples.size()):
			if samples[i] < samples[i - 1] - 0.0001:
				mono = false
		var tag := "full swirl" if mode == 1 else "reduce motion"
		check(ok, "[%s] the loader switched scene" % tag)
		check(samples.size() >= 3 and samples[0] == 0.0 and absf(samples[-1] - 1.0) < 0.0001 and mono, "[%s] the bar goes 0 -> 1 and never back" % tag, "%d samples" % samples.size())
		check(not bool(loader.get("showing")) and shown[0] == 1, "[%s] the screen showed once and is gone" % tag)
		check(not bool(screen.get("visible")) and not bool(screen.get("grabbing")), "[%s] the loading screen and the swirl are hidden afterwards" % tag)
		check(took >= (1.8 if mode == 1 else 1.5), "[%s] the Loader waited for the grab before saying it was done" % tag, "%.2f s" % took)
		check(tree.current_scene != null and tree.current_scene.name == "StartProbe", "[%s] the probe scene is playing" % tag, str(tree.current_scene.name) if tree.current_scene else "none")
		check((screen.get("tips") as Array).size() >= 12 and (screen.get("art") as Array).size() >= 8, "[%s] tips and art still load" % tag)
		check(screen.get("echo") != null and (screen.get("echo") as Node).get("root3d") != null, "[%s] Echo's model loaded" % tag)
		loader.disconnect("progress_changed", cb)
		loader.disconnect("shown", cb2)
	var f := FileAccess.open(OUT, FileAccess.WRITE)
	if f:
		f.store_string("Loader check, %s\n\n%s\n\nRESULT %s\n" % [Time.get_datetime_string_from_system(), "\n".join(lines), "PASS" if fails == 0 else "FAIL"])
	print("LCHECK RESULT ", "PASS" if fails == 0 else "FAIL", " ", fails, " failed")
	tree.quit()
