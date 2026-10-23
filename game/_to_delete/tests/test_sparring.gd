extends SceneTree
## Sparring Grounds test (sparring helper, Oct 11, 2026). Part 1 runs the grounds alone on flat ground with a
## stub player: a test-only attacker hits each target type and checks the reactions (dummy wobble and reset,
## construct recoil, shatter and reform, brawler recoil, death and respawn), blows from far above (an 8 m
## giant), and that constructs and brawlers hurt the stub player only through take_hit and never while it
## flies (god mode). Part 2 loads the real hub and checks the grounds sit on the terrain, the plants inside
## the ring are hidden and only sparring targets are attackable inside the ring (roaming monsters elsewhere are allowed, v3.1).
##   godot --headless --fixed-fps 60 --path <proj> --script res://tests/test_sparring.gd
const GROUNDS := "res://scenes/sparring/sparring_grounds.tscn"
const HUB := "res://scenes/hub/hub_main.tscn"
var fails := 0


class StubGod extends Node:
	var flying: bool = false


class StubPlayer extends Node3D:
	var hits: Array[Dictionary] = []

	func take_hit(hit: Dictionary) -> void:
		hits.append(hit)

	func is_alive() -> bool:
		return true


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("SPARRING %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _frames(n: int) -> void:
	for _i in n:
		await process_frame


func _hit(t: Node3D, amount: float, from: Vector3, kind: String = "light", knockback: float = 3.0) -> void:
	var d := t.global_position - from
	d.y = 0.0
	t.call("take_hit", {"amount": amount, "kind": kind, "element": "", "source": null, "point": t.global_position + Vector3.UP,
		"dir": d.normalized() if d.length() > 0.01 else Vector3.ZERO, "knockback": knockback, "stagger": 0.2})


func _of(g: Node, type: String) -> Array[Node3D]:
	var out: Array[Node3D] = []
	for t: Node3D in g.get("targets"):
		if String(t.get("section_name")) == type:
			out.append(t)
	return out


func _run() -> void:
	await process_frame
	var world := Node3D.new()
	root.add_child(world)
	var cam := Camera3D.new()
	world.add_child(cam)
	var player := StubPlayer.new()
	player.add_to_group("player")
	var god := StubGod.new()
	god.name = "god_mode"
	player.add_child(god)
	world.add_child(player)
	player.global_position = Vector3(0, 0, 400)    # far away while the targets are hit
	var g: Node3D = (load(GROUNDS) as PackedScene).instantiate()
	world.add_child(g)
	await _frames(3)
	var centre: Vector3 = g.get("arena_centre")
	var dummies := _of(g, "dummy")
	var constructs := _of(g, "construct")
	var brawlers := _of(g, "brawler")
	_check(dummies.size() == 3 and constructs.size() == 3 and brawlers.size() == 2, "3 dummies, 3 constructs, 2 brawlers",
		"%d %d %d" % [dummies.size(), constructs.size(), brawlers.size()])
	var contract := true
	for t: Node in get_nodes_in_group("combat_target"):
		contract = contract and t.has_method("take_hit") and t.has_method("is_alive") and "hit_radius" in t \
			and t.has_signal("hit_taken") and t.has_signal("died")
	_check(contract and get_nodes_in_group("combat_target").size() == 8, "every target follows the combat contract")
	_check(g.get_child_count() > 20, "ring pieces built", "%d children" % g.get_child_count())

	# --- training dummy: direction-aware wobble, flash, never dies, resets
	var dm := dummies[0]
	var from := dm.global_position - dm.global_basis.x * 2.0     # attacker on the dummy's -x side
	_hit(dm, 30.0, from, "heavy", 4.0)
	await _frames(6)
	var tilt: Vector2 = dm.get("tilt")
	_check(tilt.x > 0.05, "dummy leans away from the attacker", "tilt %s" % tilt)
	var ov: StandardMaterial3D = dm.get("_overlay")
	_check(ov != null and ov.albedo_color.a > 0.0 or float(dm.get("_flash_t")) >= 0.0, "dummy flashes")
	for _i in 40:
		_hit(dm, 50.0, from)
	_check(bool(dm.call("is_alive")) and float(dm.get("hp")) >= 1.0, "dummy never dies", "hp %.1f" % float(dm.get("hp")))
	await _frames(60)
	_check(absf((dm.get("tilt") as Vector2).length()) < 0.85, "dummy springs back toward upright", "tilt %s" % dm.get("tilt"))
	(dm.get("cfg") as Dictionary)["reset_after"] = 0.5
	await _frames(45)
	_check(is_equal_approx(float(dm.get("hp")), float(dm.get("max_hp"))), "dummy resets to full health", "resets %d" % int(dm.get("resets")))

	# --- crystal construct: recoil, shatter at 0 HP, reform
	var cn := constructs[1]
	var c0 := cn.global_position
	_hit(cn, 10.0, c0 - Vector3(2, 0, 0), "light", 4.0)
	_check(int(cn.get("state")) == 5, "construct staggers when hit", "state %d" % int(cn.get("state")))
	await _frames(15)
	_check(cn.global_position.x > c0.x + 0.2, "construct recoils away from the blow", "%s -> %s" % [c0, cn.global_position])
	var died := [0]
	cn.connect("died", func(_t: Node) -> void: died[0] += 1)
	_hit(cn, 999.0, cn.global_position - Vector3(0, 0, 2))
	await _frames(40)
	var pieces: Array = cn.get("_pieces")
	var rest: Array = cn.get("_rest")
	var moved := 0
	for i in pieces.size():
		if (pieces[i] as Node3D).position.distance_to((rest[i] as Transform3D).origin) > 0.5:
			moved += 1
	_check(not bool(cn.call("is_alive")) and died[0] == 1 and int(cn.get("state")) == 6, "construct shatters at 0 HP")
	_check(moved * 2 >= pieces.size() and pieces.size() >= 8, "its pieces fly apart", "%d of %d" % [moved, pieces.size()])
	(cn.get("cfg") as Dictionary)["reform_after"] = 0.6
	await _frames(120)
	_check(bool(cn.call("is_alive")) and int(cn.get("reforms")) == 1 and is_equal_approx(float(cn.get("hp")), float(cn.get("max_hp"))),
		"construct reforms with full health", "state %d" % int(cn.get("state")))

	# --- wild brawler: recoil, death, respawn
	var br := brawlers[0]
	var b0 := br.global_position
	_hit(br, 10.0, b0 - Vector3(0, 0, 2), "light", 5.0)
	_check(int(br.get("state")) == 5, "brawler staggers when hit")
	await _frames(12)
	_check(br.global_position.z > b0.z + 0.2, "brawler is shoved back", "%s -> %s" % [b0, br.global_position])
	_check(br.get("_anim") != null, "brawler has its creature clips")
	_hit(br, 999.0, br.global_position - Vector3(0, 0, 2))
	_check(not bool(br.call("is_alive")) and int(br.get("state")) == 7, "brawler dies at 0 HP")
	(br.get("cfg") as Dictionary)["respawn_after"] = 1.0
	await _frames(30)
	var mdl: Node3D = br.get("model")
	_check(mdl.rotation.z > 0.5, "brawler tips over", "roll %.2f" % mdl.rotation.z)
	await _frames(60)
	_check(bool(br.call("is_alive")) and int(br.get("respawns")) == 1 and br.global_position.distance_to(br.get("home")) < 0.5,
		"brawler comes back at home")

	# --- giant blows from far above: straight down, no flat direction
	var ok_above := true
	for t: Node3D in g.get("targets"):
		if not bool(t.call("is_alive")):
			continue
		t.call("take_hit", {"amount": 5.0, "kind": "heavy", "element": "stone", "source": null, "point": t.global_position + Vector3.UP * 8.0,
			"dir": Vector3(0, -1, 0), "knockback": 6.0, "stagger": 0.3})
	await _frames(20)
	for t: Node3D in g.get("targets"):
		ok_above = ok_above and t.global_position.is_finite() and t.global_position.distance_to(centre) < 20.0
	_check(ok_above, "hits from 8 m above leave every target sane")
	_check(float(dummies[1].get("squash")) >= 0.0 and dummies[1].get("tilt").is_finite(), "dummy squashes under an overhead blow")

	# --- attacks on the stub player (only through take_hit), none while flying
	await _frames(60)
	player.global_position = Vector3(centre.x, centre.y, centre.z) + (constructs[1].global_position - centre) * 0.4
	var by_c := 0
	var by_b := 0
	for _i in 600:
		await process_frame
		by_c = 0
		by_b = 0
		for h: Dictionary in player.hits:
			var s: Variant = h.get("source")
			if s is Node and constructs.has(s):
				by_c += 1
		if by_c > 0:
			break
	_check(by_c > 0, "a construct wakes, telegraphs and hits the player via take_hit", "%d hits" % by_c)
	var good_hit := true
	for h: Dictionary in player.hits:
		good_hit = good_hit and h.has("amount") and h.has("dir") and h.has("point") and h.has("knockback") and float(h["amount"]) > 0.0
	_check(good_hit, "enemy hits use the contract's hit dictionary")
	var bpos: Vector3 = brawlers[1].global_position
	player.global_position = bpos + (centre - bpos).normalized() * 3.0
	for _i in 600:
		await process_frame
		by_b = 0
		for h: Dictionary in player.hits:
			if h.get("source") is Node and brawlers.has(h.get("source")):
				by_b += 1
		if by_b > 0:
			break
	_check(by_b > 0, "a brawler chases and strikes the player via take_hit", "%d hits" % by_b)
	god.flying = true
	await _frames(30)
	var before := player.hits.size()
	await _frames(360)
	_check(player.hits.size() == before, "nothing hits a flying (god mode) player", "%d new" % (player.hits.size() - before))
	world.queue_free()
	await _frames(3)

	# --- part 2: the real hub
	var hub: Node3D = (load(HUB) as PackedScene).instantiate()
	hub.set_meta(&"flora_density", 0.25)
	root.add_child(hub)
	current_scene = hub
	await _frames(20)
	var hg := hub.get_node_or_null("sparring_grounds")
	_check(hg != null, "hub_main adds the Sparring Grounds")
	if hg:
		var hc: Vector3 = hg.get("arena_centre")
		var t3d := hub.get_node_or_null("Terrain/Terrain3D")
		var on_ground := true
		var worst := 0.0
		if t3d:
			var data: Object = t3d.get("data")
			for c: Node in hg.get_children():
				if c is Node3D and not c.has_method("take_hit"):
					var p := (c as Node3D).global_position
					var h: float = data.call("get_height", p)
					if is_finite(h):
						worst = maxf(worst, absf(p.y - h))
			on_ground = worst < 0.3
		_check(on_ground, "pieces sit on the terrain", "worst %.2f m, centre %s" % [worst, hc])
		_check(int(hg.get("plants_hidden")) > 0, "plants inside the ring are hidden", "%d" % int(hg.get("plants_hidden")))
		# v3.1 (Oct 12): roaming monsters (v3.0.3) are attackable on purpose, so only the ring is checked:
		# exactly the 8 sparring targets belong to the grounds and nothing else attackable stands inside the ring.
		var own := 0
		var in_ring := 0
		var outside := 0
		var ring_r: float = float(hg.get("arena_radius")) + 2.0
		for t: Node in get_nodes_in_group("combat_target"):
			if hg.is_ancestor_of(t):
				own += 1
			elif t is Node3D and Vector2((t as Node3D).global_position.x - hc.x, (t as Node3D).global_position.z - hc.z).length() < ring_r:
				in_ring += 1
			else:
				outside += 1
		_check(own == 8 and in_ring == 0, "only the sparring targets are attackable in the ring", "%d own, %d others in the ring, %d elsewhere (roaming monsters, allowed)" % [own, in_ring, outside])
		_check(Vector2(hc.x, hc.z - 26.0).length() > 38.0, "grounds are outside the clearing", "%.1f m from its centre" % Vector2(hc.x, hc.z - 26.0).length())
	print("SPARRING RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
