extends Node
## Life systems test suite (Claude, Oct 11, 2026). Run it through run_tests.gd, which also fails the run on
## any script error or warning from res://life. Most tests step the pieces by hand with a fixed time step
## (fast, and the same result every run); a few run real physics frames to prove the physics side
## (ReactZone signals, the navigation mesh, real imported stations).

const DT := 1.0 / 60.0
const REQUIRED_KINDS: PackedStringArray = ["terminal", "card", "gear_rack", "quest_board", "holotable", "skill_tree", "trophy_shelf", "workbench", "pet", "cleaner_bot", "mop_bot", "creature", "npc", "door"]

var quick: bool = false
var results: Array[Dictionary] = []
var book: SayingsBook
var world: Node3D
var events: Array[Dictionary] = []


func run_all() -> void:
	book = SayingsBook.new()
	book.load_file(SayingsBook.DEFAULT_PATH)
	book.persist_visits = false
	SayingsBook.set_shared(book)
	LifeEvents.bus().happened.connect(_on_life_event)
	var tests: Array[Callable] = [
		test_sayings_data, test_pick_no_repeats_and_rare, test_bubble_and_budget,
		test_trigger_cooldown_while_walking, test_trigger_fires_from_physics_zone, test_zone_fix,
		test_door_coming_home, test_bot_meets_pet, test_wanderer_stays_home, test_wanderer_sleeps_at_night,
		test_animation_names, test_herd, test_cleaner_bot_charges, test_cleaner_bot_navmesh,
		test_night_life, test_station_animator, test_terminal_heartbeat, test_day_night_controller,
		test_pet, test_flyer, test_real_stations, test_demo_scene,
	]
	for t: Callable in tests:
		book.rng.seed = 4242
		book.reset_history()
		book.reset_visits()
		book.active_bubbles = 0
		book.max_active_bubbles = 1000
		events.clear()
		var started := Time.get_ticks_msec()
		await t.call()
		print("LIFE   ran %s in %d ms" % [t.get_method(), Time.get_ticks_msec() - started])
		await _clear_world()
	LifeEvents.bus().happened.disconnect(_on_life_event)


# --- the tests ------------------------------------------------------------------------------------------

func test_sayings_data() -> void:
	var problems := PackedStringArray()
	for k: String in REQUIRED_KINDS:
		var n := book.lines(k).size()
		if n < 8 or n > 15:
			problems.append("%s has %d everyday lines" % [k, n])
		if book.lines(k, "rare").is_empty():
			problems.append("%s has no rare line" % k)
	var total := 0
	for k: String in book.kinds:
		var entry: Dictionary = book.kinds[k]
		var seen := {}
		for pool_name: String in entry:
			var pool: Variant = entry[pool_name]
			var lists: Array = []
			if pool is Array:
				lists.append(pool)
			elif pool is Dictionary:
				for sub: String in pool:
					lists.append((pool as Dictionary)[sub])
					if pool_name == "meets" and not book.kinds.has(sub):
						problems.append("%s meets unknown kind %s" % [k, sub])
			for l: Array in lists:
				for s: Variant in l:
					var line := str(s)
					total += 1
					if seen.has(line):
						problems.append("%s repeats '%s'" % [k, line])
					seen[line] = true
					if line.length() > 80 or line.strip_edges() == "":
						problems.append("%s line too long or empty: '%s'" % [k, line])
					for c: int in line.length():
						var u := line.unicode_at(c)
						if u < 32 or u > 126:
							problems.append("%s line has a non-ASCII character: '%s'" % [k, line])
							break
	_check("sayings.json: 14 kinds, 8-15 everyday lines each, rare lines, clean text", problems.is_empty(), "%d lines in %d kinds %s" % [total, book.kinds.size(), problems])
	await get_tree().process_frame


func test_pick_no_repeats_and_rare() -> void:
	var rare := 0
	var night_lines := 0
	var repeats := 0
	var last := ""
	var picks := 4000
	for i: int in picks:
		var r := book.pick("terminal", {"night": 1.0 if i % 2 == 0 else 0.0})
		var text := str(r["text"])
		if text == last:
			repeats += 1
		last = text
		if bool(r["rare"]):
			rare += 1
		if str(r["pool"]) == "night":
			night_lines += 1
	var rate := float(rare) / float(picks)
	var fv := book.pick("terminal", {"first_visit": true})
	var ev := book.pick("cleaner_bot", {"event": "bump"})
	var meet := book.pick("cleaner_bot", {"meets": "pet"})
	var ok := repeats == 0 and rate > 0.025 and rate < 0.08 and night_lines > 100 and str(fv["pool"]) == "first_visit" and str(ev["pool"]) == "events/bump" and str(meet["pool"]) == "meets/pet"
	_check("picking: no immediate repeats, ~5% rare, day/night, first visit, events, meets", ok, "repeats=%d rare=%.1f%% night=%d first='%s' bump='%s' meet='%s'" % [repeats, rate * 100.0, night_lines, fv["text"], ev["text"], meet["text"]])
	await get_tree().process_frame


func test_bubble_and_budget() -> void:
	await _new_world()
	var b := SpeechBubble.new()
	world.add_child(b)
	b.say("Hello there, this is a fairly long line so it wraps onto two lines.", 1.0)
	var shown := b.visible and b.showing and b.label.text.begins_with("Hello")
	var quad := (b.backing.mesh as QuadMesh).size
	await get_tree().create_timer(0.4).timeout
	var popped := (b.get_node("Float") as Node3D).scale.x > 0.9
	var finished := [false]
	b.finished.connect(func() -> void: finished[0] = true)
	await get_tree().create_timer(1.0).timeout
	var gone := not b.visible and bool(finished[0])
	# budget: only one bubble at a time when max_active_bubbles = 1
	book.max_active_bubbles = 1
	book.active_bubbles = 0
	var a1 := _host_trigger("terminal", Vector3(0, 0, 0))
	var a2 := _host_trigger("card", Vector3(10, 0, 0))
	var s1 := a1.try_say()
	var s2 := a2.try_say()
	var held := book.active_bubbles
	a1.bubble.hide_now()
	var s3 := a2.try_say()
	var ok := shown and quad.x > 0.5 and quad.y > 0.2 and popped and gone and s1 and not s2 and held == 1 and s3
	_check("speech bubble pops in, wraps, fades; bubble budget caps chatter", ok, "shown=%s quad=%s popped=%s gone=%s budget %s/%s/%s" % [shown, quad, popped, gone, s1, s2, s3])


func test_trigger_cooldown_while_walking() -> void:
	await _new_world()
	var p := _player(Vector3(0, 0, 10))
	var t := _host_trigger("terminal", Vector3.ZERO)
	t.radius = 2.5
	t.cooldown = 6.0
	t.first_visit_lines = false
	t.set_process(false)
	var said: Array[Dictionary] = []
	t.spoke.connect(func(_k: String, text: String, pool: String) -> void: said.append({"t": t.clock, "text": text, "pool": pool}))
	var enters := [0]
	t.player_entered.connect(func(_x: ProximityTrigger) -> void: enters[0] += 1)
	# the player strolls in and out of the bubble every 2 s for 3 minutes
	var time := 0.0
	while time < 240.0:
		var phase := fposmod(time, 4.0)
		p.global_position = Vector3(0, 0, 1.0 if phase < 2.0 else 6.0)
		t.step(0.05)
		time += 0.05
	var min_gap := INF
	var repeats := 0
	for i: int in range(1, said.size()):
		min_gap = minf(min_gap, float(said[i]["t"]) - float(said[i - 1]["t"]))
		if said[i]["text"] == said[i - 1]["text"]:
			repeats += 1
	var ok := said.size() >= 20 and int(enters[0]) > said.size() and min_gap >= 6.0 - 0.001 and repeats == 0
	_check("trigger: fires on walking in, respects its 6 s cooldown, never repeats a line", ok, "walk-ins=%d lines=%d smallest gap=%.2f s repeats=%d" % [enters[0], said.size(), min_gap, repeats])


func test_trigger_fires_from_physics_zone() -> void:
	await _new_world()
	var p := _player(Vector3(0, 0, 12))
	p.set_physics_process(false)
	var mesh := _mesh_node(world, "card_pedestal", BoxMesh.new(), Vector3(0, 0, 0))
	var zone := _react_zone(mesh, "card", 2.0)
	var director := LifeDirector.new()
	world.add_child(director)
	await get_tree().process_frame
	await get_tree().process_frame
	var t := LifeUtil.trigger_of(zone)
	var made := t != null and t.kind == "card" and is_equal_approx(t.radius, 2.0)
	if t:
		t.poll_interval = 1000.0   # turn the distance check off: only the physics signal can notice the player
	await get_tree().create_timer(0.3).timeout
	var quiet := t != null and t.said_count == 0
	for i: int in 40:
		p.global_position = Vector3(0, 0, 12.0 - float(i) * 0.3)
		await get_tree().physics_frame
	await get_tree().process_frame
	var spoke := t != null and t.said_count >= 1 and t.inside
	_check("LifeDirector wires a ReactZone; the zone's physics signal (player on layer 2) makes it speak", made and quiet and spoke, "made=%s quiet before=%s spoke=%s line='%s'" % [made, quiet, spoke, t.last_text if t else ""])


func test_zone_fix() -> void:
	await _new_world()
	# a station built in hub coordinates: node at the origin, its mesh far away (like the skill tree)
	var far_mesh := _offset_box(Vector3(8, 6, 0.4), Vector3(0, 7, -12.9))
	var mi := _mesh_node(world, "skill_tree_panel", far_mesh, Vector3.ZERO)
	var zone := _react_zone(mi, "skill_tree", 3.0)
	var t := ProximityTrigger.new()
	zone.add_child(t)
	await get_tree().process_frame
	var z := zone.global_position
	var ok := absf(z.z + 12.9) < 0.05 and absf(z.y - 4.0) < 0.05 and absf(z.x) < 0.05 and t.kind == "skill_tree"
	# a normal station keeps its zone where it is
	var mi2 := _mesh_node(world, "terminal_console", BoxMesh.new(), Vector3(5, 0, 5))
	var zone2 := _react_zone(mi2, "terminal", 3.0)
	zone2.add_child(ProximityTrigger.new())
	await get_tree().process_frame
	var kept := zone2.global_position.is_equal_approx(Vector3(5, 0, 5))
	_check("trigger moves a ReactZone that sits far from its station (skill tree), leaves others alone", ok and kept, "moved to %s, other kept=%s" % [z, kept])


func test_door_coming_home() -> void:
	await _new_world()
	var p := _player(Vector3(0, 0, 16))
	var door := _host_trigger("door", Vector3(0, 0, 10))
	door.radius = 2.0
	door.set_process(false)
	var homes := func() -> int: return _count_events(&"home")
	# 1) walk in from outside: home event + a door line
	for i: int in 80:
		p.global_position = Vector3(0, 0, 16.0 - float(i) * 0.12)
		door.step(0.05)
	var a: int = homes.call()
	var line := door.last_text
	# 2) walk out, then 3) step back in from the inside side: no new event
	door.cooldown = 0.0
	for i: int in 80:
		p.global_position = Vector3(0, 0, 6.4 + float(i) * 0.12)
		door.step(0.05)
	p.global_position = Vector3(0, 0, 4)
	door.step(0.2)
	for i: int in 30:
		p.global_position = Vector3(0, 0, 4.0 + float(i) * 0.15)
		door.step(0.05)
	var b: int = homes.call()
	var ok := a == 1 and b == 1 and line != "" and door.door_mode
	_check("door: coming in from outside sends 'home' and says welcome; going out or inside moves don't", ok, "home events %d then %d, line='%s'" % [a, b, line])


func test_bot_meets_pet() -> void:
	await _new_world()
	var bot := _actor("cleaner_bot", Vector3(0, 0, 0))
	var pet := _actor("pet", Vector3(1.0, 0, 0))
	var tb := _actor_trigger(bot, "cleaner_bot")
	var tp := _actor_trigger(pet, "pet")
	var said: Array[String] = []
	tb.spoke.connect(func(_k: String, text: String, pool: String) -> void: said.append("bot %s: %s" % [pool, text]))
	tp.spoke.connect(func(_k: String, text: String, pool: String) -> void: said.append("pet %s: %s" % [pool, text]))
	for i: int in 60:
		tb.step(0.05)
		tp.step(0.05)
	var bot_pool := tb.last_pool
	var pet_pool := tp.last_pool
	var ok := said.size() >= 2 and bot_pool.begins_with("meets/") and pet_pool.begins_with("meets/")
	_check("reactions to each other: a bot passing a pet says something, the pet answers", ok, str(said))


func test_wanderer_stays_home() -> void:
	await _new_world()
	_box_body(world, Vector3(1, 1, 3), Vector3(1.5, 0.5, 0))    # obstacles to walk around
	_box_body(world, Vector3(3, 1, 1), Vector3(-1, 0.5, -2))
	var p := _player(Vector3(0, 0, 20))
	p.set_physics_process(false)
	await get_tree().physics_frame
	var ws: Array[Wanderer] = []
	for i: int in 3:
		var w := Wanderer.new()
		w.name = "critter_%d" % i
		w.rng_seed = 100 + i
		w.home_radius = 4.0
		w.flee_radius = 2.5
		w.walk_speed = 1.4
		w.idle_time = Vector2(0.3, 1.5)
		w.nap_chance = 0.1
		w.nap_time = Vector2(1, 3)
		w.auto_trigger = false
		w.position = Vector3(float(i) - 1.0, 0.5, 1.0)
		w.add_child(_sphere_visual(0.2))
		world.add_child(w)
		w.set_physics_process(false)
		ws.append(w)
	var max_out := 0.0
	var travelled := 0.0
	var states := {}
	var last: Array[Vector3] = []
	for w: Wanderer in ws:
		last.append(w.global_position)
	var sim := 0.0
	while sim < 90.0:
		# the player wanders through the herd now and then, to make them flee
		var a := sim * 0.35
		p.global_position = Vector3(cos(a) * 3.0, 0, sin(a) * 3.0) if fposmod(sim, 30.0) > 15.0 else Vector3(0, 0, 20)
		for i: int in ws.size():
			var w := ws[i]
			w.step(DT)
			max_out = maxf(max_out, LifeUtil.flat_distance(w.global_position, w.home))
			travelled += w.global_position.distance_to(last[i])
			last[i] = w.global_position
			states[w.state_name()] = true
		sim += DT
	var on_floor := absf(ws[0].global_position.y) < 0.1
	var ok := max_out <= 4.0 + 0.001 and travelled > 20.0 and states.has("wander") and states.has("flee") and states.has("idle") and states.has("sleep") and on_floor
	_check("wanderers stay within their home radius (4 m) while wandering, fleeing, napping", ok, "furthest %.2f m, walked %.0f m, states %s, ground y %.2f" % [max_out, travelled, states.keys(), ws[0].global_position.y])


func test_wanderer_sleeps_at_night() -> void:
	await _new_world()
	var dn := _day_night()
	dn.snap_to(1.0)
	var w := Wanderer.new()
	w.rng_seed = 7
	w.auto_trigger = false
	w.add_child(_sphere_visual(0.2))
	world.add_child(w)
	w.set_physics_process(false)
	for i: int in 120:
		w.step(DT)
	var asleep := w.state == Wanderer.State.SLEEP and w.sleeping_for_night
	dn.snap_to(0.0)
	for i: int in 120:
		w.step(DT)
	var awake := w.state != Wanderer.State.SLEEP
	_check("wanderers sleep at night and wake at day", asleep and awake, "asleep=%s awake=%s (%s)" % [asleep, awake, w.state_name()])


func test_animation_names() -> void:
	await _new_world()
	var ap := AnimationPlayer.new()
	var lib := AnimationLibrary.new()
	for n: String in ["Armature|Idle_Loop", "Armature|Walk", "sleep-loop", "Dance"]:
		var a := Animation.new()
		a.length = 1.0
		lib.add_animation(StringName(n), a)
	ap.add_animation_library(&"", lib)
	var idle := LifeUtil.best_animation(ap, PackedStringArray(["idle-loop", "idle"]))
	var walk := LifeUtil.best_animation(ap, PackedStringArray(["walk-loop", "walk"]))
	var sleep := LifeUtil.best_animation(ap, PackedStringArray(["sleep-loop", "sleep"]))
	var none := LifeUtil.best_animation(ap, PackedStringArray(["swim-loop", "swim"]))
	# a wanderer with it plays the right one per state
	var w := Wanderer.new()
	w.auto_trigger = false
	w.rng_seed = 3
	w.add_child(_sphere_visual(0.2))
	w.add_child(ap)
	world.add_child(w)
	w.set_physics_process(false)
	w.step(DT)
	var playing_idle := ap.current_animation
	w.go_to(Vector3(3, 0, 0))
	w.step(DT)
	var playing_walk := ap.current_animation
	var ok := idle == "Armature|Idle_Loop" and walk == "Armature|Walk" and sleep == "sleep-loop" and none == "" and playing_idle == idle and playing_walk == walk
	_check("animations by name with fallbacks (idle-loop -> Armature|Idle_Loop, none -> code motion)", ok, "idle=%s walk=%s sleep=%s none='%s' played %s then %s" % [idle, walk, sleep, none, playing_idle, playing_walk])


func test_herd() -> void:
	await _new_world()
	var p := _player(Vector3(0, 0, 30))
	p.set_physics_process(false)
	var h := HerdManager.new()
	h.count = 60
	h.use_multimesh = true
	var m := SphereMesh.new()
	m.radius = 0.05
	m.height = 0.1
	h.critter_mesh = m
	h.area_radius = 5.0
	h.think_per_frame = 6
	h.rng_seed = 11
	h.position = Vector3(0, 0, 0)
	world.add_child(h)
	h.set_physics_process(false)
	var start := h.positions()
	var max_out := 0.0
	for i: int in 1800:
		if i == 1200:
			p.global_position = Vector3(0, 0, 0)   # the player walks into the middle
		h.step(DT)
		for q: Vector3 in h.positions():
			max_out = maxf(max_out, Vector2(q.x, q.z).length())
	var moved := 0.0
	var now := h.positions()
	for i: int in now.size():
		moved += now[i].distance_to(start[i])
	var near := 0
	for q: Vector3 in now:
		if Vector2(q.x, q.z).length() < 1.5:
			near += 1
	# node mode
	var scene := _pack_critter_scene()
	var h2 := HerdManager.new()
	h2.count = 8
	h2.critter_scene = scene
	h2.area_radius = 3.0
	h2.rng_seed = 12
	h2.position = Vector3(10, 0, 10)
	world.add_child(h2)
	h2.set_physics_process(false)
	for i: int in 600:
		h2.step(DT)
	var max2 := 0.0
	for n: Node3D in h2.nodes:
		max2 = maxf(max2, LifeUtil.flat_distance(n.global_position, h2.global_position))
	var ok := h.multimesh_instance != null and h.multimesh_instance.multimesh.instance_count == 60 and max_out <= 5.001 and moved > 30.0 and near <= 2 and h2.nodes.size() == 8 and max2 <= 3.001
	_check("herd: 60 critters in one MultiMesh stay in their circle, wander, scatter from the player; node mode too", ok, "furthest %.2f m, moved %.0f m total, %d left near the player, node mode %d critters furthest %.2f m" % [max_out, moved, near, h2.nodes.size(), max2])


func test_cleaner_bot_charges() -> void:
	await _new_world()
	_box_body(world, Vector3(0.4, 1.0, 4.0), Vector3(2.0, 0.5, 0.0))   # a wall between the bot and its spots
	var dock := Marker3D.new()
	dock.position = Vector3(-4, 0, -4)
	world.add_child(dock)
	var bot := _bot("cleaner_bot", Vector3(-1, 0, 0))
	bot.dock = dock
	bot.dirty_spots = [Vector3(4, 0, 0), Vector3(4, 0, 1.5), Vector3(-2, 0, 3)]
	bot.start_battery = 0.6
	bot.drain_drive = 0.02
	bot.drain_clean = 0.03
	bot.stuck_chance = 0.5
	bot.rng_seed = 5
	world.add_child(bot)
	bot.set_physics_process(false)
	await get_tree().physics_frame
	var seen := {}
	var docked_at := -1.0
	var docked_dist := INF
	var min_battery := 1.0
	var sim := 0.0
	var brush_turn := 0.0
	var brush := bot.brush
	while sim < 240.0:
		var before := brush.rotation.y
		bot.step(DT)
		brush_turn += absf(wrapf(brush.rotation.y - before, -PI, PI))
		seen[bot.state_name()] = true
		min_battery = minf(min_battery, bot.battery)
		if bot.state == CleanerBot.State.CHARGE and docked_at < 0.0:
			docked_at = sim
			docked_dist = LifeUtil.flat_distance(bot.global_position, dock.global_position)
		if docked_at > 0.0 and bot.cleans >= 1 and bot.battery > 0.99 and bot.state != CleanerBot.State.CHARGE:
			break
		sim += DT
	var recharged := bot.battery > 0.99
	var ok := docked_at > 0.0 and docked_dist < 0.5 and recharged and bot.cleans >= 1 and bot.bumps >= 1 and bot.stucks >= 1 and seen.has("clean") and seen.has("return") and brush_turn > 10.0
	_check("cleaner bot: cleans, bumps and backs up, gets stuck and wiggles, returns to its dock and charges", ok, "states %s; cleans=%d bumps=%d stuck=%d; docked at %.0f s (%.2f m from pad); lowest battery %.2f; recharged=%s" % [seen.keys(), bot.cleans, bot.bumps, bot.stucks, docked_at, docked_dist, min_battery, recharged])


func test_cleaner_bot_navmesh() -> void:
	await _new_world()
	var region := NavigationRegion3D.new()
	var nm := NavigationMesh.new()
	nm.vertices = PackedVector3Array([Vector3(-10, 0, -10), Vector3(10, 0, -10), Vector3(10, 0, 10), Vector3(-10, 0, 10)])
	nm.add_polygon(PackedInt32Array([0, 1, 2, 3]))
	region.navigation_mesh = nm
	world.add_child(region)
	for i: int in 6:
		await get_tree().physics_frame
	var bot := _bot("mop_bot", Vector3(-3, 0, -3))
	bot.dock_position = Vector3(-3, 0, -4)
	bot.dirty_spots = [Vector3(5, 0, 5)]
	bot.start_battery = 1.0
	bot.stuck_chance = 0.0
	bot.rng_seed = 9
	world.add_child(bot)
	bot.set_physics_process(false)
	await get_tree().physics_frame
	var used_nav := false
	var cleaned := false
	for i: int in 1800:
		bot.step(DT)
		used_nav = used_nav or (bot.agent != null and bot.state == CleanerBot.State.DRIVE)
		if bot.state == CleanerBot.State.CLEAN:
			cleaned = true
			break
	var d := LifeUtil.flat_distance(bot.global_position, Vector3(5, 0, 5))
	_check("cleaner bot follows a navigation mesh with NavigationAgent3D when the level has one", used_nav and cleaned and d < 0.6, "nav agent=%s reached spot=%s (%.2f m)" % [used_nav, cleaned, d])


func test_night_life() -> void:
	await _new_world()
	var p := _player(Vector3(0, 0, 0))
	p.set_physics_process(false)
	var dn := _day_night()
	dn.snap_to(0.0)
	var nl := NightLife.new()
	nl.scenes = [_pack_critter_scene(true)]
	nl.count = 8
	nl.spawn_rate = 20.0
	nl.area_size = Vector3(20, 0, 20)
	nl.min_player_distance = 3.0
	nl.rng_seed = 21
	world.add_child(nl)
	nl.set_process(false)
	_step_n(nl, 120)
	var day_count := nl.active_count()
	dn.snap_to(1.0)
	_step_n(nl, 180)
	var night_count := nl.active_count()
	var background := true
	var far_enough := true
	for c: Node3D in nl.critters:
		for b: Node in c.find_children("*", "CollisionObject3D", true, false):
			if (b as CollisionObject3D).collision_layer != 0:
				background = false
		if c.global_position.distance_to(p.global_position) < 3.0 - 1.3:
			far_enough = false
	dn.snap_to(0.0)
	_step_n(nl, 180)
	await get_tree().process_frame
	var after := nl.active_count()
	var left := 0
	for c: Node in nl.get_children():
		if not c.is_queued_for_deletion():
			left += 1
	var ok := day_count == 0 and night_count == 8 and background and far_enough and after == 0 and left == 0 and _count_events(&"night") == 2
	_check("night life: spawns at night (background only, away from the player), all gone by day", ok, "day=%d night=%d background=%s away=%s after dawn=%d nodes left=%d" % [day_count, night_count, background, far_enough, after, left])


func test_station_animator() -> void:
	await _new_world()
	var root := _fake_station(world)
	var anim := StationAnimator.new()
	root.add_child(anim)
	await get_tree().process_frame
	anim.set_process(false)
	var holo: Node3D = root.get_node("terminal_holo")
	var card: Node3D = root.get_node("card_frame")
	var card_rest_y := card.position.y
	var holo_b := holo.basis
	var card_min := INF
	var card_max := -INF
	var yaw_max := 0.0
	for i: int in 600:
		anim.step(DT)
		card_min = minf(card_min, card.position.y)
		card_max = maxf(card_max, card.position.y)
		yaw_max = maxf(yaw_max, absf(card.rotation.y))
	var spun := not holo.basis.is_equal_approx(holo_b)
	var bob_ok := card_max - card_rest_y <= 0.1501 and card_rest_y - card_min <= 0.1501 and card_max - card_min > 0.2
	var usable := anim.is_in_group(&"usable") and anim.use_hint() != ""
	anim.use()
	await get_tree().create_timer(0.8).timeout
	var globe_big := anim.showing_globe and (root.get_node("holotable_globe") as Node3D).scale.x > 0.5 * anim.globe_big_scale * 0.9
	var start_level := anim.level
	anim.level = 6
	await get_tree().create_timer(1.0).timeout
	var lit_ok := true
	for i: int in anim.orbs.size():
		var m := anim.orbs[i].get_surface_override_material(0)
		var e := LifeUtil.emission_energy(m) if m else 0.0
		if (i < 6) != (e > 2.0):
			lit_ok = false
	var fill: Node3D = root.get_node("progress_fill")
	var fill_ok := absf(fill.scale.x - 6.6 / 3.0) < 0.05   # orb 6 is 6.6 m along a 3.0 m fill
	var ok := spun and bob_ok and yaw_max > 0.3 and usable and globe_big and start_level == 3 and lit_ok and fill_ok
	_check("station animator: holo spins, card bobs +-0.15 m and turns, E swaps map/globe, orbs light to the level", ok, "spun=%s bob %.3f..%.3f yaw %.2f usable=%s globe=%s level %d->6 lit=%s fill x%.2f" % [spun, card_min - card_rest_y, card_max - card_rest_y, yaw_max, usable, globe_big, start_level, lit_ok, fill.scale.x])


func test_terminal_heartbeat() -> void:
	await _new_world()
	var root := Node3D.new()
	root.name = "station_terminal"
	world.add_child(root)
	var glow_mat := StandardMaterial3D.new()
	glow_mat.emission_enabled = true
	glow_mat.emission_energy_multiplier = 2.0
	var glow := _mesh_node(root, "terminal_glow", TorusMesh.new(), Vector3(0, 1, 0))
	glow.material_override = glow_mat
	var hb := TerminalHeartbeat.new()
	root.add_child(hb)
	await get_tree().process_frame
	hb.set_process(false)
	var lo := INF
	var hi := -INF
	for i: int in 300:
		hb.step(DT)
		var e := LifeUtil.emission_energy(glow.material_override)
		lo = minf(lo, e)
		hi = maxf(hi, e)
	var shared_untouched := is_equal_approx(glow_mat.emission_energy_multiplier, 2.0)
	hb.celebrate()
	hb.step(DT)
	var flash := LifeUtil.emission_energy(glow.material_override)
	var rings := 0
	for c: Node in hb.get_children():
		if String(c.name).contains("CelebrationRing"):
			rings += 1
	var ok := hi > lo * 1.15 and flash > hi * 1.5 and rings == 3 and hb.sparkles.emitting and _count_events(&"celebrate") == 1 and shared_untouched
	_check("terminal heartbeat: calm double pulse; celebrate() flashes, rises 3 rings, bursts sparkles", ok, "calm %.2f..%.2f, flash %.2f, rings %d, sparkles %s, own materials %s" % [lo, hi, flash, rings, hb.sparkles.emitting, shared_untouched])


func test_day_night_controller() -> void:
	await _new_world()
	var we := WorldEnvironment.new()
	var env := Environment.new()
	var sky := Sky.new()
	var sm := ProceduralSkyMaterial.new()
	sky.sky_material = sm
	env.sky = sky
	env.background_mode = Environment.BG_SKY
	we.environment = env
	world.add_child(we)
	var sun := DirectionalLight3D.new()
	sun.name = "Sun"
	world.add_child(sun)
	var dn := DayNightController.new()
	dn.name = "DayNight"
	dn.sun_path = NodePath("../Sun")
	dn.environment_path = NodePath("../" + String(we.name))
	dn.transition_seconds = 3.0
	world.add_child(dn)
	dn.set_process(false)
	dn.snap_to(0.0)
	var day_sun := sun.light_color
	var day_top := sm.sky_top_color
	dn.snap_to(1.0)
	var night_sun := sun.light_color
	var night_top := sm.sky_top_color
	var as_night := LifeUtil.night_amount(get_tree())
	# N flips back to day, smoothly
	var key := InputEventKey.new()
	key.physical_keycode = KEY_N
	key.pressed = true
	get_viewport().push_input(key)
	var release := key.duplicate() as InputEventKey
	release.pressed = false
	get_viewport().push_input(release)
	var mid := -1.0
	for i: int in 300:
		dn.step(DT)
		if i == 30:
			mid = dn.mood
	var end := dn.mood
	var api := dn.has_signal("mood_changed") and dn.has_method("set_manual") and dn.has_method("setup") and DayNightController.clock_mood() >= 0.0 and dn.phase_name() == "day" and dn.is_in_group(&"day_night")
	var warm := day_sun.r > day_sun.b and night_sun.b > night_sun.r and night_top.get_luminance() < day_top.get_luminance()
	var ok := warm and as_night > 0.99 and mid > 0.1 and mid < 0.9 and end < 0.01 and api
	_check("day/night: warm day, violet-blue night, N flips smoothly, old DayNight API, night_amount", ok, "day sun %s, night sun %s, night=%.2f, half a second after N mood=%.2f, after 5 s %.3f, api=%s" % [day_sun, night_sun, as_night, mid, end, api])


func test_pet() -> void:
	await _new_world()
	var dn := _day_night()
	dn.snap_to(0.0)
	var p := _player(Vector3(5, 0, 0))
	p.set_physics_process(false)
	var bed := Node3D.new()
	bed.name = "prop_pet_bed"
	bed.position = Vector3(-6, 0, -6)
	world.add_child(bed)
	_box_body(world, Vector3(2, 0.45, 0.8), Vector3(4, 0.225, 6))   # the bench
	var perch := Marker3D.new()
	perch.position = Vector3(4, 0.45, 6)
	perch.add_to_group(&"pet_perch")
	world.add_child(perch)
	var door := _host_trigger("door", Vector3(0, 0, 10))
	door.radius = 2.0
	door.set_process(false)
	var pet := Pet.new()
	pet.rng_seed = 31
	pet.home_radius = 14.0
	pet.perch_chance = 0.0
	pet.add_child(_sphere_visual(0.25))
	world.add_child(pet)
	pet.set_physics_process(false)
	await get_tree().physics_frame
	var pt := pet.trigger
	pt.set_process(false)
	# a) loosely follows: average distance over the last stretch
	var sum := 0.0
	var n := 0
	for i: int in 1800:
		_pet_step(pet, door)
		if i > 1200:
			sum += LifeUtil.flat_distance(pet.global_position, p.global_position)
			n += 1
	var avg := sum / float(n)
	# b) greets at the door: the player walks in from outside
	pet.global_position = Vector3(-8, 0, -4)
	var greeted := false
	for i: int in 900:
		var z := maxf(14.0 - float(i) * 0.03, 7.0)
		p.global_position = Vector3(0, 0, z)
		_pet_step(pet, door)
		if pt.last_pool == "events/greet":
			greeted = true
	var at_door := LifeUtil.flat_distance(pet.global_position, Vector3(0, 0, 10 - pet.door_inside_offset))
	# c) sleeps in its bed at night
	dn.snap_to(1.0)
	for i: int in 1500:
		_pet_step(pet, door)
	var in_bed := pet.state == Wanderer.State.SLEEP and LifeUtil.flat_distance(pet.global_position, bed.global_position) < 0.3
	# d) by day, with the player idle, sits on the bench sometimes
	dn.snap_to(0.0)
	pet.perch_chance = 1.0
	pet.follow_chance = 0.0
	var sat := false
	p.global_position = Vector3(3, 0, 4)
	for i: int in 2400:
		p.set(&"idle_time", 30.0)
		_pet_step(pet, door)
		if pet.state == Wanderer.State.SIT and pet.global_position.y > 0.35:
			sat = true
			break
	var ok := avg < 4.5 and greeted and at_door < 1.0 and in_bed and sat
	_check("pet: follows loosely, greets you at the door, sleeps in its bed at night, sits on the bench", ok, "avg distance %.2f m; greeted=%s (%.2f m from the door spot); in bed=%s; sat=%s" % [avg, greeted, at_door, in_bed, sat])


func test_flyer() -> void:
	await _new_world()
	var f := Flyer.new()
	f.position = Vector3(0, 3, 0)
	f.volume_size = Vector3(6, 2, 6)
	f.rng_seed = 17
	var bell := _sphere_visual(0.3)
	bell.name = "bell"
	f.add_child(bell)
	var parent: Node3D = f
	for k: int in 4:
		var seg := Node3D.new()
		seg.name = "tentacle_%d" % k
		seg.position = Vector3(0, -0.15, 0)
		parent.add_child(seg)
		parent = seg
	world.add_child(f)
	f.set_process(false)
	var seg0: Node3D = f.get_node("tentacle_0")
	var rest := seg0.basis
	var inside := true
	var max_turn := 0.0
	var last_v := Vector3.ZERO
	var swayed := false
	for i: int in 3600:
		f.step(DT)
		var d := f.global_position - Vector3(0, 3, 0)
		if absf(d.x) > 3.01 or absf(d.z) > 3.01 or absf(d.y) > 1.0 + f.bob_amount + 0.01:
			inside = false
		if last_v.length() > 0.05 and f.velocity.length() > 0.05:
			max_turn = maxf(max_turn, last_v.angle_to(f.velocity))
		last_v = f.velocity
		if not seg0.basis.is_equal_approx(rest):
			swayed = true
	var ok := inside and max_turn < 0.2 and swayed
	_check("flyer: drifts on smooth curves inside its box, bobs, tentacles sway", ok, "inside=%s sharpest turn per frame %.3f rad, swayed=%s" % [inside, max_turn, swayed])


## Uses the hub's real station models if the project has them (the hub_stations hand-back), else skips.
func test_real_stations() -> void:
	var files := {}
	_find_files("res://", ["station_terminal.glb", "station_card.glb", "gazebo_holotable.glb", "station_progress_rail.glb", "station_skill_tree.glb", "station_bot_dock.glb"], files, 0)
	if files.size() < 6:
		_check("real hub stations wire up (SKIPPED: station GLBs not found in this project)", true, "found %s" % [files.keys()])
		return
	await _new_world()
	var roots := {}
	for f: String in files:
		var inst := (load(str(files[f])) as PackedScene).instantiate() as Node3D
		world.add_child(inst)
		roots[f] = inst
	# placed like the hub manifest: skill tree and rail at the hub origin, the others at their spots (Godot = x, z, -y)
	(roots["station_terminal.glb"] as Node3D).position = Vector3(0, -0.9, 1)
	(roots["station_card.glb"] as Node3D).position = Vector3(7, 0, -3.5)
	(roots["gazebo_holotable.glb"] as Node3D).position = Vector3(-16, 0, 38)   # gazebo v2 (Oct 12)
	(roots["gazebo_holotable.glb"] as Node3D).rotation_degrees = Vector3(0, 126.87, 0)
	(roots["station_bot_dock.glb"] as Node3D).position = Vector3(-8.04, 0, -11.48)
	var director := LifeDirector.new()
	world.add_child(director)
	var bot := _bot("cleaner_bot", Vector3(-8, 0, -9))
	world.add_child(bot)
	bot.set_physics_process(false)
	await get_tree().process_frame
	await get_tree().process_frame
	var kinds := PackedStringArray()
	for z: Node in get_tree().get_nodes_in_group(&"reactors"):
		var t := LifeUtil.trigger_of(z)
		if t:
			kinds.append(t.kind)
	kinds.sort()
	var term: Node3D = roots["station_terminal.glb"]
	var has_beat := false
	var anim_count := 0
	for r: Node3D in roots.values():
		for c: Node in r.get_children():
			if c is StationAnimator:
				anim_count += 1
			if c is TerminalHeartbeat and r == term:
				has_beat = true
	var skill_zone := (roots["station_skill_tree.glb"] as Node).find_child("ReactZone", true, false) as Node3D
	var skill_ok := skill_zone != null and skill_zone.global_position.z < -12.0 and skill_zone.global_position.y > 3.9
	var rail: Node3D = roots["station_progress_rail.glb"]
	var rail_anim: StationAnimator = null
	for c: Node in rail.get_children():
		if c is StationAnimator:
			rail_anim = c as StationAnimator
	var lvl0 := rail_anim.level if rail_anim else -1
	if rail_anim:
		rail_anim.level = 7
	var orbs_ok := rail_anim != null and rail_anim.orbs.size() == 10
	if orbs_ok:
		# orb 7 now wears the lit look and orb 8 the dim one: at least one surface differs
		var differs := false
		var o7 := rail_anim.orbs[6]
		var o8 := rail_anim.orbs[7]
		for s: int in o7.mesh.get_surface_count():
			if o7.get_surface_override_material(s) != o8.get_surface_override_material(s):
				differs = true
		orbs_ok = differs
	var gaz_anim: StationAnimator = null
	for c: Node in (roots["gazebo_holotable.glb"] as Node).get_children():
		if c is StationAnimator:
			gaz_anim = c as StationAnimator
	var toggled := false
	if gaz_anim:
		gaz_anim.use()
		toggled = gaz_anim.showing_globe
	var pad := Vector3(-9.4, 0.17, -11.65)
	var dock_ok := bot.dock_point.distance_to(pad) < 0.05
	var want := PackedStringArray(["bot_dock", "card", "holotable", "skill_tree", "terminal"])
	var ok := kinds == want and has_beat and anim_count == 4 and skill_ok and lvl0 == 3 and orbs_ok and toggled and dock_ok
	_check("real hub stations: triggers on every zone, animators, terminal heartbeat, skill-tree zone fix, orbs, holotable E, bot dock pads", ok, "kinds %s; animators %d; heartbeat %s; skill zone %s; rail level %d; orbs ok %s; globe %s; bot dock %s" % [kinds, anim_count, has_beat, skill_zone.global_position if skill_zone else Vector3.ZERO, lvl0, orbs_ok, toggled, bot.dock_point])


## The whole demo scene, played at 4x speed: everything wired the way the README says works together.
func test_demo_scene() -> void:
	if quick:
		_check("demo scene plays (SKIPPED with --quick)", true, "")
		return
	await _new_world()
	var demo := (load("res://life/life_demo.tscn") as PackedScene).instantiate() as Node3D
	demo.set("auto_flip_seconds", 0.0)
	world.add_child(demo)
	var dn := demo.get_node("DayNight") as DayNightController
	dn.snap_to(0.0)
	var bot := demo.get_node("Life/cleaner_bot") as Node3D
	var jelly := demo.get_node("Life/jelly_0") as Node3D
	var bot0 := bot.global_position
	var jelly0 := jelly.global_position
	Engine.time_scale = 4.0
	# v4.0 (bugs40): the farthest each one got during the wait, not where it ends (the bot may be back on its dock at
	# the end, and slow frames under load let less physics happen per timer second); this failed now and then
	var timer := get_tree().create_timer(44.0)   # game seconds (11 real seconds)
	var bot_far := 0.0
	var jelly_far := 0.0
	while timer.time_left > 0.0:
		await get_tree().process_frame
		bot_far = maxf(bot_far, bot.global_position.distance_to(bot0))
		jelly_far = maxf(jelly_far, jelly.global_position.distance_to(jelly0))
	var walker := demo.get_node("Player") as DemoWalker
	var rail := demo.get_node("Stations/station_progress_rail/StationAnimator") as StationAnimator
	var director := demo.get_node("LifeDirector") as LifeDirector
	var spoke := 0
	var greets := 0
	for e: Dictionary in events:
		if e["what"] == &"spoke":
			spoke += 1
	for t: Node in demo.find_children("*", "Node3D", true, false):
		if t is ProximityTrigger and (t as ProximityTrigger).kind == "pet" and (t as ProximityTrigger).said_count > 0:
			greets += 1
	var walked := walker.index >= 4 or walker.laps > 0
	var moved := bot_far > 1.0 and jelly_far > 0.5
	dn.snap_to(1.0)
	await get_tree().create_timer(8.0).timeout
	var crawlies := (demo.get_node("Life/NightLife") as NightLife).active_count()
	Engine.time_scale = 1.0
	var ok := walked and rail != null and rail.level == 4 and director.triggers_made == 9 and _count_events(&"home") >= 1 and _count_events(&"celebrate") >= 1 and spoke >= 4 and moved and crawlies >= 5
	_check("demo scene: walker loop, door greeting, terminal celebration + rail level, bots, jellies, night life", ok, "waypoint %d, rail level %s, triggers %d, home %d, celebrate %d, lines %d (pet spoke: %s), moved %s, crawlies %d" % [walker.index, rail.level if rail else -1, director.triggers_made, _count_events(&"home"), _count_events(&"celebrate"), spoke, greets > 0, moved, crawlies])


# --- helpers -------------------------------------------------------------------------------------------

func _check(test_name: String, ok: bool, note: String) -> void:
	results.append({"name": test_name, "ok": ok, "note": note})
	print("LIFE   %s %s | %s" % ["ok  " if ok else "FAIL", test_name, note])


func _on_life_event(what: StringName, _source: Node, _data: Dictionary) -> void:
	events.append({"what": what})


func _count_events(what: StringName) -> int:
	var n := 0
	for e: Dictionary in events:
		if e["what"] == what:
			n += 1
	return n


func _new_world() -> void:
	await _clear_world()
	world = Node3D.new()
	world.name = "World"
	add_child(world)
	_box_body(world, Vector3(60, 0.2, 60), Vector3(0, -0.1, 0))
	await get_tree().physics_frame
	await get_tree().physics_frame


func _clear_world() -> void:
	if world and is_instance_valid(world):
		world.queue_free()
		world = null
		await get_tree().process_frame
		await get_tree().physics_frame


func _box_body(parent: Node, size: Vector3, pos: Vector3) -> StaticBody3D:
	var b := StaticBody3D.new()
	b.position = pos
	var cs := CollisionShape3D.new()
	var bs := BoxShape3D.new()
	bs.size = size
	cs.shape = bs
	b.add_child(cs)
	parent.add_child(b)
	return b


func _player(pos: Vector3) -> DemoWalker:
	var p := DemoWalker.new()
	p.name = "Player"
	p.running = false
	p.position = pos
	world.add_child(p)
	return p


func _host_trigger(kind: String, pos: Vector3) -> ProximityTrigger:
	var host := Node3D.new()
	host.position = pos
	world.add_child(host)
	var t := ProximityTrigger.new()
	t.kind = kind
	host.add_child(t)
	return t


func _actor(kind: String, pos: Vector3) -> Node3D:
	var a := Node3D.new()
	a.name = kind
	a.position = pos
	world.add_child(a)
	LifeUtil.register_actor(a, kind)
	return a


func _actor_trigger(actor: Node3D, kind: String) -> ProximityTrigger:
	var t := ProximityTrigger.new()
	t.kind = kind
	t.listen_groups = PackedStringArray([String(LifeUtil.ACTOR_GROUP)])
	actor.add_child(t)
	t.set_process(false)
	return t


func _bot(kind: String, pos: Vector3) -> CleanerBot:
	var bot := CleanerBot.new()
	bot.kind = kind
	bot.position = pos
	var body := _mesh_node(bot, "body", CylinderMesh.new(), Vector3(0, 0.15, 0))
	body.scale = Vector3(0.6, 0.25, 0.6)
	var brush := Node3D.new()
	brush.name = "brush"
	bot.add_child(brush)
	return bot


func _mesh_node(parent: Node, node_name: String, mesh: Mesh, pos: Vector3) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = node_name
	mi.mesh = mesh
	mi.position = pos
	parent.add_child(mi)
	return mi


func _sphere_visual(r: float) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = "visual"
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	mi.mesh = s
	mi.position = Vector3(0, r, 0)
	return mi


## The ReactZone exactly as the import rules build it.
func _react_zone(parent: Node3D, kind: String, radius: float) -> Area3D:
	var zone := Area3D.new()
	zone.name = "ReactZone"
	zone.collision_layer = 1 << (LifeUtil.LAYER_REACTORS - 1)
	zone.collision_mask = 1 << (LifeUtil.LAYER_PLAYER - 1)
	zone.monitorable = false
	zone.set_meta(&"react", kind)
	zone.add_to_group(&"reactors", true)
	var cs := CollisionShape3D.new()
	cs.name = "Bubble"
	var sp := SphereShape3D.new()
	sp.radius = radius
	cs.shape = sp
	zone.add_child(cs)
	parent.add_child(zone)
	return zone


## A box mesh whose geometry sits away from its node's origin (like pieces built in hub coordinates).
func _offset_box(size: Vector3, centre: Vector3) -> ArrayMesh:
	var box := BoxMesh.new()
	box.size = size
	var st := SurfaceTool.new()
	st.append_from(box, 0, Transform3D(Basis.IDENTITY, centre))
	return st.commit()


func _day_night() -> DayNightController:
	var dn := DayNightController.new()
	dn.name = "DayNight"
	world.add_child(dn)
	dn.set_process(false)
	return dn


func _step_n(n: Node, frames: int) -> void:
	for i: int in frames:
		n.call("step", DT)


func _pet_step(pet: Pet, door: ProximityTrigger) -> void:
	door.step(DT)
	pet.step(DT)
	pet.trigger.step(DT)


func _pack_critter_scene(with_body: bool = false) -> PackedScene:
	var root := Node3D.new()
	root.name = "Critter"
	var mi := _sphere_visual(0.06)
	root.add_child(mi)
	mi.owner = root
	if with_body:
		var b := StaticBody3D.new()
		b.name = "Body"
		var cs := CollisionShape3D.new()
		cs.shape = SphereShape3D.new()
		b.add_child(cs)
		root.add_child(b)
		b.owner = root
		cs.owner = root
	var ps := PackedScene.new()
	ps.pack(root)
	root.free()
	return ps


## A placeholder station root with every moving part StationAnimator knows.
func _fake_station(parent: Node) -> Node3D:
	var root := Node3D.new()
	root.name = "station_fake"
	parent.add_child(root)
	_mesh_node(root, "terminal_holo", SphereMesh.new(), Vector3(0, 2.35, 0))
	_mesh_node(root, "card_frame", BoxMesh.new(), Vector3(3, 2.8, 0))
	_mesh_node(root, "holotable_map", BoxMesh.new(), Vector3(-3, 1.4, 0))
	var globe := _mesh_node(root, "holotable_globe", SphereMesh.new(), Vector3(-2.2, 1.7, 0))
	globe.scale = Vector3.ONE * 0.5
	var fill_mesh := _offset_box(Vector3(3.0, 0.05, 0.05), Vector3(1.5, 0, 0))   # origin at its start, runs +X
	_mesh_node(root, "progress_fill", fill_mesh, Vector3(-6, 4.4, -6))
	for i: int in 10:
		var s := SphereMesh.new()
		s.radius = 0.12
		s.height = 0.24
		var m := StandardMaterial3D.new()
		m.emission_enabled = true
		m.emission_energy_multiplier = 4.0 if i < 3 else 0.3
		s.material = m
		var orb := _mesh_node(root, "progress_orb_%02d" % (i + 1), s, Vector3(-6 + 0.6 + 1.2 * i, 4.8, -6))
		orb.set_meta(&"extras", {"index": float(i + 1), "reached": 1.0 if i < 3 else 0.0})
	return root


func _find_files(dir_path: String, names: Array, out: Dictionary, depth: int) -> void:
	if depth > 6:
		return
	var d := DirAccess.open(dir_path)
	if d == null:
		return
	for f: String in d.get_files():
		if names.has(f) and not out.has(f):
			out[f] = dir_path.path_join(f)
	for sub: String in d.get_directories():
		if sub.begins_with("."):
			continue
		_find_files(dir_path.path_join(sub), names, out, depth + 1)
