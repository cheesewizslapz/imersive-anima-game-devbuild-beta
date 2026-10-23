extends Node
## The Loader (start, Oct 12, 2026). Autoload "Loader": the one place every load goes through (launch now, region
## travel now, dungeons later). It owns the loading screen (scenes/ui/loading_screen.tscn) and loads scenes with
## ResourceLoader.load_threaded_request / load_threaded_get_status, so the bar shows how much is really loaded.
##   await Loader.change_scene(path, opts)   loading screen up, load, switch scene, wait until it has settled, screen away
##   await Loader.start_game({"slot": id})   launch / load a save: the right scene (hub or the save's region), the
##                                           character, the saved spot; or {"uid": uid} a character from the roster
##                                           (their newest save is a "slot"; none: the hub's own spawn)
##   Loader.request(path)                    starts the threaded load now (the travel portal does this under its swirl)
##   await Loader.load_packed(path)          waits for it: the PackedScene, or null. A threaded load that fails is
##                                           retried as a plain load (logged once per path in `fallback_log`)
##   Loader.show_screen(opts) / await Loader.hide_screen(fade)   for a caller that changes the scene itself (the portal)
##   Loader.set_progress(v) / Loader.say(text)
## opts: {"title", "caption", "lore"} words for the screen; "instant": no fade-in; "hold_controls": false when the
## caller already holds the player still; "after_ready": Callable(scene), awaited once the new scene stands.
## While the screen shows the player cannot move, use things or be hurt (controls off, a short invulnerable window
## renewed every frame), and keys and clicks go nowhere. The screen stays at least MIN_SHOW_S so it never flashes.

signal progress_changed(value: float)
signal shown
signal hidden
signal scene_ready(path: String)

const SCREEN := "res://scenes/ui/loading_screen.tscn"
const START_SCENE := "res://scenes/ui/start_screen.tscn"
const HUB_SCENE := "res://scenes/hub/hub_main.tscn"
const MIN_SHOW_S := 0.6
const FADE_IN_S := 0.25
const FADE_OUT_S := 0.35
const LOAD_TIMEOUT_S := 120.0
const SETTLE_TIMEOUT_S := 12.0
const SKIP_FLAG := "--skip-start"
const SKIP_PROJECT_SETTING := "anima/start/skip_start_screen"

## The screen (built on first use).
var screen: CanvasLayer
## 0..1 of the load in progress (never goes down while a screen is up).
var progress: float = 0.0
var showing: bool = false
var busy: bool = false
var min_show_s: float = MIN_SHOW_S
## One line per path whose threaded load failed and fell back to a plain load.
var fallback_log: Array[String] = []
## Tests: paths whose threaded load is treated as failed.
var simulate_threaded_failure: PackedStringArray = []
## Seconds the screen was up the last time (tests).
var last_shown_seconds: float = 0.0

var _shown_t: float = 0.0             ## game seconds the screen has been up (timers run on game time too)
var _fading_out: bool = false
var _hold_controls: bool = true
var _frozen: Dictionary = {}          ## player instance id -> true (we turned its controls off)
var _requested: Dictionary = {}       ## path -> true while a threaded request is ours
var _logged: Dictionary = {}


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	get_tree().node_added.connect(_on_node_added)


## True when the game should go straight into the hub (the --skip-start flag, the project setting, or the player's
## "Skip the start screen" setting).
func skip_start_requested() -> bool:
	if SKIP_FLAG in OS.get_cmdline_args() or SKIP_FLAG in OS.get_cmdline_user_args():
		return true
	if bool(ProjectSettings.get_setting(SKIP_PROJECT_SETTING, false)):
		return true
	var reg: Node = get_node_or_null(^"/root/SettingsRegistry")
	return reg != null and bool(reg.call("has_setting", "skip_start_screen")) and bool(reg.call("get_value", "skip_start_screen"))


# --- the screen -----------------------------------------------------------------------------------------------------

func _ensure_screen() -> void:
	if screen and is_instance_valid(screen):
		return
	screen = (load(SCREEN) as PackedScene).instantiate() as CanvasLayer
	add_child(screen)


func is_showing() -> bool:
	return showing


## The words for a trip to a region: {"title", "caption", "lore"} (the region's name and one line about its place).
func destination_opts(region_id: String, from_region: String = "") -> Dictionary:
	var info := AnimaTravel.region_info(region_id)
	var lore := str(info.get("description", ""))
	return {"title": str(info.get("name", region_id.capitalize())),
		"caption": "Returning home to" if region_id == "hub" and from_region != "" else "Travelling to", "lore": lore}


## Puts the screen up (fade-in unless opts.instant). Await it to wait for the fade.
func show_screen(opts: Dictionary = {}) -> void:
	_ensure_screen()
	_hold_controls = bool(opts.get("hold_controls", true))
	screen.call("setup", opts)
	progress = 0.0
	progress_changed.emit(0.0)
	_shown_t = 0.0
	_fading_out = false
	showing = true
	var fade := 0.0 if bool(opts.get("instant", false)) else FADE_IN_S
	screen.call("fade_to", 1.0, fade)
	_guard_players()
	shown.emit()
	if fade > 0.0:
		await get_tree().create_timer(fade).timeout


## Takes the screen away once it has been up MIN_SHOW_S (then fades it out). The player is released as the fade starts.
func hide_screen(fade: float = FADE_OUT_S) -> void:
	if not showing:
		return
	var left := min_show_s - _shown_t
	if left > 0.0:
		await get_tree().create_timer(left).timeout
	_fading_out = true
	_release_players()
	# Oct 14 evening: going out, the loading screen may run Echo's grab (the void swirl); it says how long that takes
	var took: Variant = screen.call("fade_to", 0.0, fade)
	var wait := maxf(fade, float(took) if (took is float or took is int) else fade)
	if wait > 0.0:
		await get_tree().create_timer(wait).timeout
	last_shown_seconds = _shown_t
	showing = false
	_fading_out = false
	hidden.emit()


## Only moves forward while a screen is up.
func set_progress(v: float) -> void:
	var nv := clampf(v, 0.0, 1.0)
	if nv <= progress and nv < 1.0:
		return
	progress = nv
	if screen and is_instance_valid(screen):
		screen.call("set_progress", nv)
	progress_changed.emit(nv)


## Replaces the screen's one line of lore (a failure note, a status).
func say(text: String) -> void:
	if screen and is_instance_valid(screen):
		var l := screen.get("lore_label") as Label
		l.text = text
		l.visible = text != ""


# --- loading --------------------------------------------------------------------------------------------------------

## Starts a threaded load of a scene now. OK, or an error code when the request itself could not start.
func request(path: String) -> Error:
	if simulate_threaded_failure.has(path):
		return ERR_CANT_OPEN
	var err := ResourceLoader.load_threaded_request(path, "PackedScene")
	if err == OK:
		_requested[path] = true
	return err


## Waits for a scene (starting the threaded load if nobody has) and returns it; null when it cannot be loaded at all.
## Drives the bar from 0 to ~0.85 with the loader's own progress.
func load_packed(path: String) -> PackedScene:
	if not ResourceLoader.exists(path):
		print("Loader: no such scene %s" % path)
		return null
	var err: Error = OK if _requested.has(path) else request(path)
	var res: Resource = null
	if err == OK:
		var t0 := Time.get_ticks_msec()
		var prog: Array = []
		while true:
			var st := ResourceLoader.load_threaded_get_status(path, prog)
			if not prog.is_empty():
				set_progress(float(prog[0]) * 0.85)
			if st == ResourceLoader.THREAD_LOAD_LOADED:
				res = ResourceLoader.load_threaded_get(path)
				break
			if st == ResourceLoader.THREAD_LOAD_FAILED or st == ResourceLoader.THREAD_LOAD_INVALID_RESOURCE \
					or float(Time.get_ticks_msec() - t0) / 1000.0 > LOAD_TIMEOUT_S:
				break
			await get_tree().process_frame
	_requested.erase(path)
	if res == null:
		res = _plain_load(path)
	set_progress(0.85)
	return res as PackedScene


func _plain_load(path: String) -> Resource:
	if not _logged.has(path):
		_logged[path] = true
		var line := "Loader: the threaded load of %s failed; loading it plainly instead" % path
		fallback_log.append(line)
		print(line)
	return ResourceLoader.load(path, "PackedScene")


## Loading screen up, scene loaded, switched, settled, screen away. False when the scene could not be loaded.
func change_scene(path: String, opts: Dictionary = {}) -> bool:
	if busy:
		return false
	busy = true
	await show_screen(opts)
	var ps := await load_packed(path)
	if ps == null:
		say("That place could not be loaded.")
		await get_tree().create_timer(1.2).timeout
		await hide_screen()
		busy = false
		return false
	var tree := get_tree()
	tree.paused = false   # a menu left open must not freeze the next scene
	var cerr := tree.change_scene_to_packed(ps)
	if cerr != OK:
		say("The scene change failed.")
		await tree.create_timer(1.2).timeout
		await hide_screen()
		busy = false
		return false
	set_progress(0.9)
	await tree.scene_changed
	_guard_players()
	var scene := tree.current_scene
	await _settle(scene, opts.get("after_ready", Callable()) as Callable)
	set_progress(1.0)
	await hide_screen()
	busy = false
	scene_ready.emit(path)
	return true


## Two frames, the scene's own bake if it has one, the caller's step, then the player standing on the ground.
func _settle(scene: Node, after: Callable) -> void:
	var tree := get_tree()
	await tree.process_frame
	await tree.process_frame
	var t0 := Time.get_ticks_msec()
	while is_instance_valid(scene) and scene.get("bake_finished") == false \
			and float(Time.get_ticks_msec() - t0) / 1000.0 < SETTLE_TIMEOUT_S:
		set_progress(0.9 + 0.05 * minf(float(Time.get_ticks_msec() - t0) / 3000.0, 1.0))
		await tree.process_frame
	set_progress(0.96)
	if after.is_valid():
		await after.call(scene)
	t0 = Time.get_ticks_msec()
	while AnimaTravel.arrival != null and is_instance_valid(AnimaTravel.arrival) and not AnimaTravel.arrival.done \
			and float(Time.get_ticks_msec() - t0) / 1000.0 < SETTLE_TIMEOUT_S:
		await tree.process_frame
	await tree.process_frame
	await tree.process_frame


# --- starting a game ------------------------------------------------------------------------------------------------

## The newest save made as this roster character ("" when there is none). Reads saves only through SaveManager.
## build-1-40 B7: a save that would be refused is skipped and the next newest one is taken, so Continue never lands
## on a refusal (see refused_save).
func latest_slot_of(uid: String) -> String:
	var found: Array = []
	for id: String in SaveManager.all_ids():
		var m: Dictionary = SaveManager.slot_info(id)
		if m.is_empty() or m.has("damaged") or str(m.get("roster_uid", "")) != uid:
			continue
		found.append([float(m.get("saved_unix", 0.0)), id])
	found.sort_custom(func(a: Array, b: Array) -> bool: return float(a[0]) > float(b[0]))
	for f: Array in found:
		if refused_save(str(f[1])) == "":
			return str(f[1])
	return ""


## build-1-40 B7: why a save would not load as itself ("" = it loads): unreadable; SaveManager refuses its campaign
## section at another revision than the sections it paid into; or Campaign.load_state would refuse its campaign
## (another schema, no run, outside an adventure profile, or another adventure's run).
func refused_save(id: String) -> String:
	var r: Dictionary = SaveManager.read_save(id)
	if r.is_empty():
		return "unreadable"
	var data: Dictionary = r["data"]
	var mixed := str(SaveManager.campaign_mismatch(data))
	if mixed != "":
		return mixed
	var q: Variant = data.get("quests", {})
	var cs: Variant = (q as Dictionary).get("campaign", {}) if q is Dictionary else {}
	if not (cs is Dictionary) or (cs as Dictionary).is_empty():
		return ""
	var c: Dictionary = cs
	var camp: Node = get_node_or_null(^"/root/Campaign")
	if camp == null or not bool(camp.call("is_active")):
		return "an adventure save outside its profile"
	var schema: Variant = (camp.get_script() as Script).get_script_constant_map().get("SCHEMA_VERSION", 1)
	if int(c.get("schema_version", -1)) != int(schema) or str(c.get("run_id", "")) == "" or str(c.get("character_uid", "")) == "":
		return "another campaign schema"
	var info: Dictionary = camp.call("profile_info", str(camp.get("profile")))
	if str(info.get("run_id", "")) != "" and str(info.get("run_id", "")) != str(c["run_id"]):
		return "another adventure"
	return ""


## Launches the game from the start screen: opts {"slot": id} loads that save (into the hub or the region it was made
## in); opts {"uid": uid} plays that roster character at their newest save, or at the hub's own spawn without one.
## build-1-40 A2: opts "profile": enter that adventure profile first (its own roster and saves; the newest save of its
## character is the slot); without "profile" any entered profile is left (legacy play). opts "spawn": a spawn id of
## the region (AnimaTravelPoints spawn_points, e.g. "opening_home") used when there is no slot to load; the player is
## put there through TravelArrival, and the loading screen stays up until they stand on the ground.
func start_game(opts: Dictionary) -> bool:
	var slot := str(opts.get("slot", ""))
	var uid := str(opts.get("uid", ""))
	var spawn := str(opts.get("spawn", ""))
	var camp: Node = get_node_or_null(^"/root/Campaign")
	if camp:
		var prof := str(opts.get("profile", ""))
		if prof != "":
			if not bool(camp.call("enter_profile", prof)):
				return false
			if uid == "":
				uid = str(camp.call("character_uid"))
		elif bool(camp.call("is_active")):
			camp.call("leave_profile")
	if slot == "" and uid != "":
		slot = latest_slot_of(uid)
	var region := "hub"
	if slot != "":
		var r: Dictionary = SaveManager.read_save(slot)
		if r.is_empty():
			return false
		region = str(((r["data"] as Dictionary)["player"] as Dictionary).get("region_id", "hub"))
		if uid == "":
			uid = str(((r["data"] as Dictionary)["meta"] as Dictionary).get("roster_uid", ""))
	if not AnimaTravelPoints.has_region(region):
		region = "hub"
	var ros: Node = get_node_or_null(^"/root/CharacterRoster")
	if uid != "" and ros and not (ros.call("get_character", uid) as Dictionary).is_empty():
		ros.call("switch_to", uid)
	var words := destination_opts(region)
	words["caption"] = "Loading"
	var after := func(scene: Node) -> void:
		if slot != "":
			SaveManager.load_slot(slot)
			await get_tree().process_frame
		elif spawn != "":
			var p := get_tree().get_first_node_in_group(&"player") as CharacterBody3D
			if p:
				TravelArrival.place(p, AnimaTravelPoints.arrival_transform(region, spawn), scene if scene else self)
			await get_tree().process_frame
	words["after_ready"] = after
	# the scene change would make SaveManager autosave "entered the hub" a moment later, and that autosave would
	# overwrite the oldest real one with a fresh start: SaveManager skips exactly one region autosave when this is set
	SaveManager.skip_next_autosave(true)
	var ok := await change_scene(AnimaTravelPoints.scene_path(region), words)
	if not ok:
		SaveManager.skip_next_autosave(false)
	return ok


# --- keeping the player safe while it shows -------------------------------------------------------------------------

func _process(delta: float) -> void:
	if showing:
		_shown_t += delta
		if not _fading_out:
			_guard_players()


## A new scene's player and its combat node are guarded the moment they join the tree, not a frame later.
func _on_node_added(n: Node) -> void:
	if not showing or _fading_out:
		return
	if n.name == &"combat":
		_protect(n)
	elif n is CharacterBody3D and n.is_in_group(&"player"):
		_guard_players.call_deferred()


func _input(event: InputEvent) -> void:
	if showing and not _fading_out and (event is InputEventKey or event is InputEventJoypadButton or event is InputEventMouseButton \
			or event is InputEventJoypadMotion or event is InputEventMouseMotion):
		get_viewport().set_input_as_handled()


## Every frame while the screen is up: no walking or use keys, and no damage (an invulnerable window that lasts a
## moment past the fade).
func _guard_players() -> void:
	# keys reach the last child of the root first: stay last so a scene added after us cannot act before our _input
	var root := get_tree().root
	if root.get_child(root.get_child_count() - 1) != self:
		root.move_child(self, root.get_child_count() - 1)
	for n: Node in get_tree().get_nodes_in_group(&"player"):
		if not (n is CharacterBody3D):
			continue
		if _hold_controls and "controls_enabled" in n and bool(n.get("controls_enabled")):
			_frozen[n.get_instance_id()] = true
			n.set("controls_enabled", false)
			if n.has_method("release_mouse_buttons"):
				n.call("release_mouse_buttons")
		var cmb := n.get_node_or_null(^"combat")
		if cmb:
			_protect(cmb)


## An invulnerable window on the player's combat node that always reaches a moment past now.
func _protect(cmb: Node) -> void:
	if cmb.get("_invuln_until") != null and cmb.get("_clock") != null:
		cmb.set("_invuln_until", maxf(float(cmb.get("_invuln_until")), float(cmb.get("_clock")) + 0.6))


func _release_players() -> void:
	for id: int in _frozen:
		var n := instance_from_id(id)
		if n != null and is_instance_valid(n) and "controls_enabled" in n:
			n.set("controls_enabled", true)
	_frozen.clear()
