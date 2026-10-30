extends Node
## Opening MQ02 director (first-playable S3, 2026-10-29): Bartle, the scavengers, cargo, the two-leg escort, the Ford
## yard and the inn bed (beats OPEN10-OPEN17), with labelled stand-ins. Added by one hook line in pilot.gd after the
## MQ01 hook; it reuses OpeningMQ01's HUD layer, QuestRunner, DialogueRunner, Interaction, sites and player HP.
## Off whenever OpeningMQ01 is off (captures, perf runs), so the approved look never sees the road strip or a stand-in.
##
## Ground: the STANDIN road strip (standin_road_strip.gd) past the pilot patch; sites re-placed on it (set_strip).
## Beat rules (canon 44, 55:60-80, 55:108-139):
## - OPEN10 Bartle's exchange, then an explicit accept; "Not now" closes with the decline line, no chase starts.
## - OPEN11 waves [A], then [B, C] 3 s after A resolves. Defeat or a completed retreat (C, PROVISIONAL authored
##   retreat) resolves a member once, persisted in quests.campaign.encounter. Only a defeat pays kill XP
##   (PROVISIONAL 20 + 5 x level = 35, receipt <char>:<run>:KILL_<id>, once ever). Player defeat resets unresolved only.
## - OPEN12 the three marked cargo pieces go into quest escrow (quests.campaign.cargo), never into bag slots; before
##   OPEN12 they can be inspected but not removed.
## - OPEN13 lamps / food / fittings first; closing the prompt chooses nothing; all three are marked loaded at once.
## - OPEN14 the wagon follows its two legs at 2.2 m/s and waits while the player is more than 18 m away; after 8 s
##   blocked "Regroup wagon" (G) moves it to the last reached safe bay, only while it is off camera and no hostile is
##   active. Leg flags: quests.campaign.wagon {leg, safe_bay_id}.
## - OPEN15 entering the yard (18 m, PROVISIONAL) after leg B: 3 s canopy emphasis (camera stays with the player),
##   then the market layer fades in over 4 s (STANDIN: no licensed market loop yet, a silent player is ramped).
## - OPEN16 Ketta and Elda (road report brief / full); the bench is optional.
## - OPEN17 supper toast (Dena, the table, or the bed's brief acknowledgement), then the bed explicitly: health full,
##   Resolve back to its resting value 0 (PROVISIONAL: Warrior Resolve "starts at zero"), cooldown deadlines kept;
##   MQ02_06 pays 684 XP, 16,000 c and the C choice; MQ03 is offered, never accepted automatically.

const StandIn := preload("res://scripts/world/standin_actor.gd")
const StoryNpc := preload("res://scripts/world/story_npc.gd")
const RouteFollowerScript := preload("res://scripts/world/route_follower.gd")
const InteractionScript := preload("res://scripts/quest/interaction.gd")
const RoadStrip := preload("res://scripts/world/standin_road_strip.gd")
const Ford := preload("res://scripts/world/opening_ford.gd")
const GravesScript := preload("res://scripts/world/graves.gd")
const MeleeScript := preload("res://scripts/combat/player_melee.gd")
const CreatureScript := preload("res://scripts/combat/creature.gd")
const Adapter := preload("res://scripts/combat/canon_creature_adapter.gd")
const MQ02_BEATS: Array[String] = ["OPEN10", "OPEN11", "OPEN12", "OPEN13", "OPEN14", "OPEN15", "OPEN16", "OPEN17"]
const SCAVENGERS: Array[String] = ["OPEN_SCAVENGER_A", "OPEN_SCAVENGER_B", "OPEN_SCAVENGER_C"]
const RETREATING := "OPEN_SCAVENGER_C"      ## PROVISIONAL: the one authored retreat
const WAKE_M := 14.0                          ## PROVISIONAL: a wave wakes when the player is this close
const CARGO := {"OPEN_CARGO_A": {"id": "CARGO_LAMP_STOCK", "text": "lamp stock"}, "OPEN_CARGO_B": {"id": "CARGO_FOOD_PARCEL", "text": "food parcel"},
	"OPEN_CARGO_C": {"id": "CARGO_WORKSHOP_FITTINGS", "text": "workshop fittings"}}   ## PROVISIONAL letter mapping (canon order)
const LOADS := [{"id": "lamps", "text": "The lamp stock first"}, {"id": "food", "text": "The food parcel first"}, {"id": "fittings", "text": "The workshop fittings first"}]
const WAGON_SPEED := 2.2
const WAGON_WAIT_M := 18.0
const REGROUP_AFTER_S := 8.0
const BAY_PAUSE_S := 2.0                      ## PROVISIONAL: stop at bay A before leg B
const ARRIVAL_M := 18.0
const CANOPY_S := 3.0
const MARKET_FADE_S := 4.0
const NO_GO_M := 6.0

var active: bool = false
var host: Node = null
var op: Node = null                  ## OpeningMQ01
var campaign: Node = null
var quest: Node = null
var dialogue: Node = null
var sites: RefCounted = null
var strip: RefCounted = null
var ford: RefCounted = null
var graves: Node = null
var melee: Node = null
var caravan: Node3D = null
var wagon_route: Node = null
var npcs: Dictionary = {}            ## NPC001 (Bartle), OPEN_KETTA, OPEN_ELDA, OPEN_DENA -> story_npc
var creatures: Dictionary = {}       ## id -> creature
var cargo_props: Dictionary = {}
var market: AudioStreamPlayer = null
var hud: Label = null
var side_s25: Node = null
var sides: Array = []                ## side quests (scripts/quest/side_quest.gd), in offer priority order
var last_beat: String = ""
var wave_armed_t: float = -1.0       ## clock when wave 2 was armed (A resolved)
var clock: float = 0.0
var blocked_t: float = 0.0
var bay_pause: float = -1.0
var regroup_available: bool = false
var arrival_t: float = -1.0
var market_level: float = 0.0
var log_lines: Array[String] = []


func _init() -> void:
	name = "OpeningMQ02"


func setup(pilot: Node) -> void:
	host = pilot
	op = pilot.get_node_or_null(^"OpeningMQ01")
	if op == null or not bool(op.get("active")):
		set_process(false)
		set_physics_process(false)
		return
	active = true
	campaign = op.get("campaign")
	quest = op.get("quest")
	dialogue = op.get("dialogue")
	sites = op.get("sites")
	strip = RoadStrip.new().load_data(float(pilot.call("height_at", 180.0, 180.0)))
	strip.call("build", pilot.world)
	sites.call("set_strip", strip)
	ford = Ford.new().build(pilot, sites)
	melee = MeleeScript.new()
	graves = GravesScript.new()
	add_child(melee)
	add_child(graves)
	melee.call("setup", pilot, campaign, graves)
	pilot.player.call("connect_combat", melee)
	graves.call("setup", pilot, op, melee)
	op.set("graves", graves)
	graves.connect("defeated", _on_defeated)
	if op.has_method("_on_player_defeated"):
		graves.connect("defeated", Callable(op, "_on_player_defeated"))
	campaign.class_progress.connect("class_level_up", _on_level_up)
	_sync_max_hp()
	_build_caravan()
	_build_cargo()
	_build_creatures()
	_build_town_people()
	_build_side_quests()
	_build_travel_sign()
	_build_hud()
	market = AudioStreamPlayer.new()
	market.name = "STANDIN_MarketLayer"
	market.volume_db = -60.0
	add_child(market)
	_place_player()
	_enter_beat(beat())


# --- helpers ------------------------------------------------------------------------------------------------------

func beat() -> String:
	return str(quest.call("active_beat"))


func player() -> Node3D:
	return host.get("player") as Node3D


func note(t: String) -> void:
	log_lines.append(t)
	op.call("note", t)


func pos(id: String) -> Vector3:
	return sites.call("pos", id)


func ground_at(x: float, z: float) -> float:
	return float(sites.call("ground", x, z))


func on_ground(p: Vector3) -> Vector3:
	return Vector3(p.x, ground_at(p.x, p.z), p.z)


func _report(type: String, target: String, extra: Array = []) -> Dictionary:
	return op.call("_report", type, target, extra)


func _section(name_: String) -> Dictionary:
	var s: Variant = campaign.state.get(name_, {})
	return s if s is Dictionary else {}


func _say(rows: Array, on_done: Callable = Callable()) -> void:
	if rows.is_empty():
		if on_done.is_valid():
			on_done.call()
		return
	var rest := rows.slice(1)
	dialogue.call("bark", str(rows[0].speaker), str(rows[0].line), func() -> void: _say(rest, on_done))


func _lines(b: String, condition: String, speaker: String = "") -> Array:
	var out: Array = []
	for r: Variant in dialogue.call("exchange", b, condition):
		if speaker == "" or str(r.speaker) == speaker:
			out.append(r)
	return out


func _state_bark(b: String, st: String) -> void:
	var r: Dictionary = dialogue.call("state_line", b, st)
	if not r.is_empty():
		dialogue.call("bark", str(r.speaker), str(r.line))


func _interactable(id: String, kind: String, label: String, at: Vector3, use: Callable, avail: Callable = Callable()) -> Node3D:
	var it: Node3D = InteractionScript.Interactable.new(id, kind, label)
	it.position = at
	it.set("on_use", use)
	it.set("available", avail)
	host.world.add_child(it)
	return it


func _npc(key: String, role: String, at: Vector3, cloth: Color, use: Callable, parent: Node3D = null) -> Node3D:
	var n: Node3D = StoryNpc.new()
	n.call("configure", role, str(dialogue.call("speaker_name", role)), 1.86, cloth)
	n.set("on_use", func(_p: Node3D) -> void: use.call())
	(parent if parent != null else host.world).add_child(n)
	if parent != null:
		n.position = at
	else:
		n.global_position = at
	npcs[key] = n
	return n


# --- building -----------------------------------------------------------------------------------------------------

func _build_caravan() -> void:
	caravan = Node3D.new()
	caravan.name = "STANDIN_CARAVAN"
	host.world.add_child(caravan)
	var wagon := StandIn.box("WAGON", "Bartle's wagon (damaged wheel)", Vector3(1.8, 1.5, 3.4), Color(0.4, 0.31, 0.2))
	caravan.add_child(wagon)
	var animal := StandIn.box("PACK_ANIMAL", "pack animal (species not yet chosen)", Vector3(0.8, 1.4, 1.9), Color(0.33, 0.29, 0.24))
	animal.position = pos("OPEN_PACK_ANIMAL") - pos("OPEN_WAGON")
	caravan.add_child(animal)
	_npc("NPC001", "NPC001", pos("OPEN_BARTLE") - pos("OPEN_WAGON"), Color(0.34, 0.28, 0.2), _talk_bartle, caravan)
	wagon_route = RouteFollowerScript.new()
	wagon_route.name = "WagonRoute"
	caravan.add_child(wagon_route)
	wagon_route.call("setup", caravan)
	wagon_route.connect("arrived", _on_wagon_arrived)
	_place_caravan()


func _place_caravan() -> void:
	var leg := int(_section("wagon").get("leg", 0))
	var at := pos("OPEN_WAGON")
	if leg == 1:
		at = pos("OPEN_WAGON_BAY_A")
	elif leg >= 2:
		at = pos("OPEN_WAGON_BAY_B")
	if campaign.flag("ford_arrived"):
		at = pos("OPEN_KETTA") + Vector3(-5, 0, 0)
	caravan.global_position = on_ground(at)


func _build_cargo() -> void:
	for id: String in CARGO:
		var p := StandIn.box(id, "marked cargo: " + str(CARGO[id].text), Vector3(0.7, 0.55, 0.5), Color(0.45, 0.36, 0.22))
		p.position = pos(id)
		host.world.add_child(p)
		cargo_props[id] = p
		p.visible = not _section("cargo").has(id)
		var cid := id
		_interactable(id, "collect", "the marked " + str(CARGO[id].text), pos(id), func(_p: Node3D) -> void: _use_cargo(cid),
			func() -> bool: return not _section("cargo").has(cid))


func _build_creatures() -> void:
	var bay := pos("OPEN_WAGON")
	for id: String in SCAVENGERS:
		var c: Node3D = CreatureScript.new()
		c.call("configure", Adapter.scavenger(id), pos(id), "scavenger " + id.substr(id.length() - 1))
		host.world.add_child(c)
		c.set("player", player())
		c.set("ground", ground_at)
		c.set("hurt_player", func(n: int, src: Node3D) -> int: return int(graves.call("hurt", n, src)))
		c.set("no_go_centre", bay)
		c.set("no_go_radius", NO_GO_M)
		c.set("retreats", id == RETREATING)
		var away := pos(id) - bay
		away.y = 0
		c.set("escape_point", on_ground(pos(id) + away.normalized() * 25.0))
		c.visible = false
		c.connect("resolved", _on_creature_resolved)
		var done := str(_section("encounter").get(id, ""))
		if done != "":
			c.set("outcome", done)
			c.remove_from_group(CreatureScript.GROUP)
		creatures[id] = c


func _build_town_people() -> void:
	_npc("OPEN_KETTA", "NPC003", pos("OPEN_KETTA"), Color(0.3, 0.26, 0.22), _talk_ketta)
	_npc("OPEN_ELDA", "NPC004", pos("OPEN_ELDA"), Color(0.26, 0.27, 0.3), _talk_elda)
	_npc("OPEN_DENA", "NPC323", pos("OPEN_DENA") + Vector3(0, 0.54, 0), Color(0.32, 0.25, 0.22), _talk_dena)
	_interactable("OPEN_PUBLIC_BENCH", "interact", "the public bench", pos("OPEN_PUBLIC_BENCH"), func(_p: Node3D) -> void: _say(_lines("OPEN16", "bench:inspect")))
	_interactable("OPEN_INN_TABLE", "interact", "the supper table", pos("OPEN_INN_TABLE"), func(_p: Node3D) -> void: _toast(Callable()),
		func() -> bool: return beat() == "OPEN17" and not campaign.flag("toast_seen"))
	_interactable("OPEN_INN_BED", "rest", "the bed", pos("OPEN_INN_BED"), func(_p: Node3D) -> void: _use_bed())


func _build_travel_sign() -> void:
	var at := on_ground(pos("OPEN_CAMP_FIRE") + Vector3(10, 0, 4))
	var s := StandIn.box("ROAD_SIGN", "road east (travel fade, stand-in)", Vector3(0.2, 1.8, 0.2), Color(0.35, 0.28, 0.2))
	s.position = at
	host.world.add_child(s)
	_interactable("STANDIN_ROAD_SIGN", "interact", "the road east (stand-in travel)", at, func(_p: Node3D) -> void: travel_to_road(),
		func() -> bool: return ["OPEN10", "OPEN11", "OPEN12", "OPEN13"].has(beat()))


func _build_hud() -> void:
	hud = Label.new()
	hud.name = "STANDIN_CombatHUD"
	hud.anchor_top = 1.0
	hud.anchor_bottom = 1.0
	hud.offset_left = 20
	hud.offset_top = -110
	hud.offset_right = 1100
	hud.offset_bottom = -12
	hud.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	hud.add_theme_font_size_override("font_size", 15)
	hud.add_theme_constant_override("outline_size", 4)
	hud.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	(op.get("layer") as CanvasLayer).add_child(hud)


func _place_player() -> void:
	var p := player()
	var site := str(campaign.state.get("checkpoint_site", ""))
	var at := Vector3.INF
	match site:
		"SITE_OPEN_ROAD":
			at = pos("SITE_OPEN_ROAD") + Vector3(-4, 0, -2)
		"SITE_OPEN_ESCORT":
			at = caravan.global_position + Vector3(0, 0, 4)
		"SITE_OPEN_TOWN":
			at = pos("SITE_OPEN_TOWN") + Vector3(0, 0, 6)
		"SITE_OPEN_INN":
			at = pos("OPEN_DENA") + Vector3(2, 0, 0)
	if at == Vector3.INF or p == null:
		return
	at.y = (float(sites.get("inn_floor_y")) if site == "SITE_OPEN_INN" else ground_at(at.x, at.z)) + 0.15
	p.global_position = at
	p.velocity = Vector3.ZERO


## A level-up raises maximum health only; current health is not topped up (no canon rule for that, so no heal).
func _sync_max_hp() -> void:
	var m := int(campaign.class_progress.max_health())
	if m != int(op.get("max_hp")):
		op.set("max_hp", m)
		op.set("hp", clampi(int(op.get("hp")), 1, m))


func _on_level_up(lv: int) -> void:
	_sync_max_hp()
	note("Level %d. Health %d, attack rating %d." % [lv, int(op.get("max_hp")), int(campaign.class_progress.attack_rating())])


# --- beats --------------------------------------------------------------------------------------------------------

func _enter_beat(b: String) -> void:
	last_beat = b
	log_lines.append("beat:" + b)
	if b == "OPEN11":
		for id: String in SCAVENGERS:
			(creatures[id] as Node3D).call("reset_unresolved")
		wave_armed_t = clock if str(_section("encounter").get("OPEN_SCAVENGER_A", "")) != "" else -1.0
	elif b == "OPEN14":
		blocked_t = 0.0
		_start_leg()
	elif b == "OPEN15" or b == "OPEN16" or b == "OPEN17" or b == "OPEN_DONE":
		_place_caravan()


## 2026-10-30 side quests (docs/research/2026-10-30-side-quest-flow.md): S25 Bartle, S26 Dena, S76 Elda, and the
## provisional skill quests (Dena firewood, Ketta ore). Ford-side gathering nodes stand by the pasture road.
const FORD_NODES := [
	{"id": "FORD_THAELUN_01", "item": "M_WOODCUTTING_01", "xz": [397, 203], "variant": 1, "yaw": 0.4, "scale": 0.92},
	{"id": "FORD_THAELUN_02", "item": "M_WOODCUTTING_01", "xz": [392, 213], "variant": 2, "yaw": 1.9, "scale": 0.86},
	{"id": "FORD_THAELUN_03", "item": "M_WOODCUTTING_01", "xz": [427, 210], "variant": 3, "yaw": 3.1, "scale": 0.95},
	{"id": "FORD_VEYRITE_01", "item": "M_MINING_01", "xz": [388, 177], "variant": 2, "yaw": 0.0, "scale": 1.3},
	{"id": "FORD_VEYRITE_02", "item": "M_MINING_01", "xz": [393, 169], "variant": 4, "yaw": 1.2, "scale": 1.2},
]

func _build_side_quests() -> void:
	var sr: Node = host.get("starter_resources")
	if sr != null and sr.has_method("add_nodes"):
		sr.call("add_nodes", FORD_NODES, strip)
	var gather: GDScript = load("res://scripts/world/side_gather.gd")
	side_s25 = load("res://scripts/world/side_s25.gd").new()
	for q: Node in [side_s25, load("res://scripts/world/side_s26.gd").new(), load("res://scripts/world/side_s76.gd").new(),
			gather.call("firewood"), gather.call("ore")]:
		add_child(q)
		q.call("setup", self)
		sides.append(q)


## The giver's side quests get the conversation first, except during that giver's own main beats.
func _side_talk(key: String) -> bool:
	for q: Node in sides:
		if str(q.get("giver")) == key and bool(q.call("talk")):
			return true
	return false


func _talk_bartle() -> void:
	# Help, load choice and escort keep priority; the detour is offered and closed at safe pauses.
	if beat() in ["OPEN12", "OPEN15", "OPEN16", "OPEN17", "OPEN_DONE"] and _side_talk("NPC001"):
		return
	match beat():
		"OPEN10":
			if bool((dialogue.call("cursor", "OPEN10") as Dictionary).get("done", false)):
				_offer_help()
			else:
				dialogue.call("talk", "OPEN10", _offer_help)
		"OPEN13":
			dialogue.call("prompt", str((dialogue.call("state_line", "OPEN13", "offer") as Dictionary).get("line", "Which load goes first?")),
				LOADS, _on_load, func() -> void: note("Nothing chosen. Bartle waits for you to decide."), "NPC001")
		"OPEN11", "OPEN12", "OPEN14":
			_state_bark(beat(), "offer")
		_:
			_state_bark("OPEN10", "repeat")


func _offer_help() -> void:
	dialogue.call("prompt", "Help Bartle clear the approach?", [{"id": "accept", "text": "I will clear the bend"}, {"id": "decline", "text": "Not now"}],
		_on_help, Callable(), "NPC001")


func _on_help(o: String) -> void:
	if o != "accept":
		_state_bark("OPEN10", "decline")
		return
	var r := _report("talk", "NPC001", [{"type": "flag", "flag": "bartle_offer_accepted", "value": true}])
	if bool(r.get("completed", false)):
		_state_bark("OPEN11", "offer")


func _use_cargo(id: String) -> void:
	if beat() != "OPEN12":
		note("Marked %s. Bartle's mark is on the side. Leave it until the approach is safe." % str(CARGO[id].text))
		return
	var r := _report("collect", id, [{"type": "set", "section": "cargo", "key": id, "value": {"id": str(CARGO[id].id), "state": "escrow"}}])
	if bool(r.get("ok", false)) and not bool(r.get("duplicate", false)):
		(cargo_props[id] as Node3D).visible = false
		_say(_lines("OPEN12", "cargo:three" if bool(r.get("completed", false)) else "cargo:one"))


func _on_load(o: String) -> void:
	var cmds: Array = [{"type": "choice", "key": "load_order", "value": o}]
	for id: String in CARGO:
		var e: Dictionary = (_section("cargo").get(id, {}) as Dictionary).duplicate()
		e["state"] = "loaded"
		cmds.append({"type": "set", "section": "cargo", "key": id, "value": e})
	var r := _report("choose", "OPEN_BARTLE", cmds)
	if bool(r.get("completed", false)):
		_say(_lines("OPEN13", "load:" + o), func() -> void: _state_bark("OPEN14", "offer"))


# --- the scavenger encounter ----------------------------------------------------------------------------------------

func _encounter_step() -> void:
	var p := player()
	var a: Node3D = creatures["OPEN_SCAVENGER_A"]
	if str(a.get("outcome")) == "" and str(a.get("state")) == "dormant" and p.global_position.distance_to(a.get("home")) <= WAKE_M:
		a.call("wake")
		note("A scavenger breaks from the brush at the bend!")
		log_lines.append("wave:1@%.2f" % clock)
	if wave_armed_t >= 0.0 and clock - wave_armed_t >= Adapter.REGROUP_S:
		var woke := false
		for id: String in ["OPEN_SCAVENGER_B", "OPEN_SCAVENGER_C"]:
			var c: Node3D = creatures[id]
			if str(c.get("outcome")) == "" and str(c.get("state")) == "dormant" and p.global_position.distance_to(c.get("home")) <= WAKE_M + 6.0:
				c.call("wake")
				c.call("take_hit", 0, p)   # wakes straight into pursuit
				woke = true
		if woke:
			note("Two more come out of the brush!")
			log_lines.append("wave:2@%.2f" % clock)


func _on_creature_resolved(c: Node3D, outcome: String) -> void:
	var id := str(c.get("id"))
	var cmds: Array = [{"type": "set", "section": "encounter", "key": id, "value": outcome}]
	if outcome == "defeated":
		cmds.append({"type": "grant", "receipt": str(campaign.receipt_key("KILL_" + id)), "class_xp": kill_xp(int(c.get("level")))})
	var r := _report("kill", id, cmds)
	log_lines.append("resolved:%s:%s ok=%s" % [id, outcome, str(r.get("ok", false))])
	note(("Scavenger driven off." if outcome == "retreated" else "Scavenger defeated."))
	if id == "OPEN_SCAVENGER_A":
		wave_armed_t = clock
	if bool(r.get("completed", false)):
		_say(_lines("OPEN11", "approach_safe"))


## PROVISIONAL (plan canon gap 1): ordinary kill XP = 20 + 5 x creature level, once per defeated individual.
static func kill_xp(level: int) -> int:
	return 20 + 5 * level


func _on_defeated(_g: String) -> void:
	if beat() == "OPEN11":
		for id: String in SCAVENGERS:
			(creatures[id] as Node3D).call("reset_unresolved")
		if str(_section("encounter").get("OPEN_SCAVENGER_A", "")) != "":
			wave_armed_t = clock
		log_lines.append("encounter:reset@%.2f" % clock)


# --- the escort -----------------------------------------------------------------------------------------------------

func _leg_points(leg: int) -> PackedVector3Array:
	var a: Vector3 = caravan.global_position
	var b := pos("OPEN_WAGON_BAY_A") if leg == 0 else pos("OPEN_WAGON_BAY_B")
	var pts := PackedVector3Array()
	var n := maxi(int(Vector2(b.x - a.x, b.z - a.z).length() / 3.0), 1)
	for i: int in range(1, n + 1):
		var t := float(i) / n
		var p := a.lerp(b, t)
		pts.append(on_ground(p))
	return pts


func _start_leg() -> void:
	var leg := int(_section("wagon").get("leg", 0))
	if leg >= 2:
		return
	wagon_route.call("follow", _leg_points(leg), WAGON_SPEED)
	log_lines.append("leg_start:%d@%.2f" % [leg, clock])


func _on_wagon_arrived() -> void:
	if beat() != "OPEN14":
		return
	var leg := int(_section("wagon").get("leg", 0))
	var bay := "OPEN_WAGON_BAY_A" if leg == 0 else "OPEN_WAGON_BAY_B"
	var r := _report("escort", bay, [{"type": "set", "section": "wagon", "key": "leg", "value": leg + 1}, {"type": "set", "section": "wagon", "key": "safe_bay_id", "value": bay}])
	log_lines.append("leg_done:%d@%.2f ok=%s" % [leg, clock, str(r.get("ok", false))])
	if leg == 0:
		_say(_lines("OPEN14", "leg_a"))
		bay_pause = BAY_PAUSE_S
	else:
		_say(_lines("OPEN14", "leg_b"))
		note("The trading yard is just ahead. Walk in under the big trees.")


func _escort_step(delta: float) -> void:
	var leg := int(_section("wagon").get("leg", 0))
	if leg >= 2:
		return
	if bay_pause >= 0.0:
		bay_pause -= delta
		if bay_pause < 0.0:
			_start_leg()
		return
	var far := Vector2(player().global_position.x - caravan.global_position.x, player().global_position.z - caravan.global_position.z).length() > WAGON_WAIT_M
	wagon_route.set("paused", far)
	if far and bool(wagon_route.get("active")):
		blocked_t += delta
		if blocked_t >= REGROUP_AFTER_S and not regroup_available:
			regroup_available = true
			log_lines.append("regroup_offer@%.2f" % clock)
			note("The wagon is waiting. Regroup wagon: press G.")
	else:
		blocked_t = 0.0
		regroup_available = false


func on_camera(p: Vector3) -> bool:
	var cam := get_viewport().get_camera_3d() if get_viewport() != null else null
	return cam != null and cam.is_position_in_frustum(p + Vector3(0, 1, 0))


func hostile_active() -> bool:
	for c: Variant in creatures.values():
		if bool((c as Node3D).call("alive")):
			return true
	return false


## Regroup wagon: back to the last reached safe bay, only while off camera and out of combat. Returns why not.
func regroup() -> Dictionary:
	if not regroup_available:
		return {"ok": false, "reason": "not_blocked"}
	if on_camera(caravan.global_position):
		return {"ok": false, "reason": "on_camera"}
	if hostile_active():
		return {"ok": false, "reason": "in_combat"}
	var leg := int(_section("wagon").get("leg", 0))
	caravan.global_position = on_ground(pos("OPEN_WAGON") if leg == 0 else pos("OPEN_WAGON_BAY_A"))
	regroup_available = false
	blocked_t = 0.0
	_start_leg()
	_state_bark("OPEN14", "decline")
	log_lines.append("regrouped:%d@%.2f" % [leg, clock])
	return {"ok": true}


# --- the Ford and the inn -------------------------------------------------------------------------------------------

func _arrival_step(delta: float) -> void:
	if beat() == "OPEN15" and bool(quest.call("requires_ok", "OPEN15")):
		var t := pos("SITE_OPEN_TOWN")
		if Vector2(player().global_position.x - t.x, player().global_position.z - t.z).length() <= ARRIVAL_M:
			var r := _report("goto", "SITE_OPEN_TOWN", [{"type": "choice", "key": "arrival_cursor", "value": "canopy"}])
			if bool(r.get("completed", false)):
				arrival_t = 0.0
				_place_caravan()
				log_lines.append("arrival:canopy@%.2f" % clock)
				note("Old Crown Ford. The trees here are giants.")
	if arrival_t < 0.0:
		return
	arrival_t += delta
	if arrival_t >= CANOPY_S:
		var k := clampf((arrival_t - CANOPY_S) / MARKET_FADE_S, 0.0, 1.0)
		if market_level <= 0.0 and k > 0.0:
			log_lines.append("arrival:market_start@%.2f" % clock)
			_say(_lines("OPEN15", "first"))
		market_level = k
		market.volume_db = lerpf(-60.0, -6.0, k)
		if k >= 1.0:
			arrival_t = -1.0
			log_lines.append("arrival:market_full@%.2f" % clock)
			campaign.submit_now("arrival:done", {"type": "choice", "key": "arrival_cursor", "value": "done"})


func _talk_ketta() -> void:
	if beat() != "OPEN16" and _side_talk("OPEN_KETTA"):
		return
	if beat() == "OPEN16":
		_say(_lines("OPEN16", "first", "NPC003"), _ketta_done)
	else:
		_say(_lines("OPEN15", "first", "NPC003"))


func _talk_elda() -> void:
	if beat() != "OPEN16" and _side_talk("OPEN_ELDA"):
		return
	if beat() != "OPEN16":
		_say(_lines("OPEN16", "first", "NPC004"))
		return
	_say(_lines("OPEN16", "first", "NPC004"), _ask_report)


func _ketta_done() -> void:
	_report("talk", "OPEN_KETTA", [{"type": "flag", "flag": "ketta_met", "value": true}])
	_after_town_talk()


func _ask_report() -> void:
	dialogue.call("prompt", "What do you tell Elda?", [{"id": "describe", "text": "Describe what you saw above the camp"}, {"id": "brief", "text": "Keep it brief for now"}],
		_on_report, note.bind("Elda will listen when you are ready."), "NPC004")


func _on_report(o: String) -> void:
	var r := _report("talk", "OPEN_ELDA", [{"type": "choice", "key": "road_report", "value": "full" if o == "describe" else "brief"}])
	if bool(r.get("ok", false)):
		_say(_lines("OPEN16", "clash:" + o), _after_town_talk)


func _after_town_talk() -> void:
	if beat() == "OPEN17":
		dialogue.call("bark", "NPC001", "Dena's inn is just past the yard. Supper first; she will not hear otherwise.")


func _talk_dena() -> void:
	if beat() != "OPEN17" and _side_talk("OPEN_DENA"):
		return
	if beat() == "OPEN17":
		_say(_lines("OPEN17", "first"), _toast.bind(Callable()))
	elif beat() == "OPEN_DONE":
		_say(_lines("OPEN17", "repeat"))
	else:
		_state_bark("OPEN17", "offer")


## The supper toast (or its brief acknowledgement). Sets toast_seen once.
func _toast(then: Callable) -> void:
	dialogue.call("prompt", "Bartle raises his cup at the supper table.", [{"id": "toast", "text": "Share the toast"}, {"id": "brief", "text": "A brief nod"}],
		_on_toast.bind(then), Callable(), "NPC001")


func _on_toast(o: String, then: Callable) -> void:
	campaign.submit_now("toast:" + o, {"type": "batch", "commands": [{"type": "flag", "flag": "toast_seen", "value": true}, {"type": "choice", "key": "toast", "value": o}]})
	if o == "toast":
		_say(_lines("OPEN17", "toast") + _lines("OPEN17", "toast:accept"), then)
	elif then.is_valid():
		then.call()


func _use_bed() -> void:
	if beat() != "OPEN17":
		_say(_lines("OPEN17", "repeat") if beat() == "OPEN_DONE" else [{"speaker": "JOURNAL", "line": "Not tonight. There is still the road to finish."}])
		return
	if not campaign.flag("toast_seen"):
		_toast(_offer_rest)
	else:
		_offer_rest()


func _offer_rest() -> void:
	dialogue.call("prompt", str((_lines("OPEN17", "bed") + [{"line": "Sleep until morning?"}])[0].line), [{"id": "rest", "text": "Sleep until morning"}, {"id": "wait", "text": "Not yet"}], _on_rest, Callable(), "NPC323")


func _on_rest(o: String) -> void:
	if o != "rest":
		return
	var full := int(op.get("max_hp"))
	var r := _report("rest", "OPEN_INN_BED", [{"type": "time", "segment": "town_morning"}, {"type": "set", "section": "recovery", "key": "hp", "value": full}])
	if not bool(r.get("completed", false)):
		return
	rest_restore()
	_say(_lines("OPEN17", "rest") + _lines("OPEN17", "morning"), _morning)


func _morning() -> void:
	note("MQ02 complete. MQ03 is offered: ask around the yard when you are ready.")
	if not (campaign.pending_choice(str(campaign.receipt_key("MQ02_06"))) as Dictionary).is_empty():
		op.call("offer_reward_fresh", "MQ02_06")
	else:
		op.call("offer_pending_reward")   # an MQ01 choice closed earlier comes back here (review 2026-10-29)


## Rest: health to full and Resolve to its resting value; cooldown deadlines are NOT touched.
func rest_restore() -> void:
	op.set("hp", int(op.get("max_hp")))
	campaign.class_progress.set("resource", 0)
	log_lines.append("rest@%.2f" % clock)


func travel_to_road() -> void:
	op.set("fade_left", 1.5)
	var at := pos("SITE_OPEN_ROAD") + Vector3(-14, 0, -2)
	at.y = ground_at(at.x, at.z) + 0.15
	player().global_position = at
	player().velocity = Vector3.ZERO
	note("STAND-IN travel: you follow the road east to a bend where a wagon has stopped.")


# --- loop -----------------------------------------------------------------------------------------------------------

func _unhandled_input(event: InputEvent) -> void:
	if active and event is InputEventKey and event.pressed and not event.echo and (event as InputEventKey).physical_keycode == KEY_G:
		var r := regroup()
		if not bool(r.ok) and regroup_available:
			note("Can't regroup now (%s)." % str(r.reason))


func _physics_process(delta: float) -> void:
	if not active:
		return
	clock += delta
	var b := beat()
	if b != last_beat:
		_enter_beat(b)
	match b:
		"OPEN11":
			_encounter_step()
		"OPEN14":
			_escort_step(delta)
	_arrival_step(delta)


func _process(_delta: float) -> void:
	if not active or hud == null:
		return
	var cp: Node = campaign.class_progress
	var parts: Array[String] = []
	for i: int in 6:
		var st: Dictionary = melee.call("slot_state", i)
		var nm := str(MeleeScript.NAMES.get(str(st.ability), "-"))
		if not bool(st.available):
			parts.append("[%d %s: locked]" % [i + 1, nm])
		elif float(st.cooldown) > 0.0 or float(st.gcd) > 0.0:
			parts.append("[%d %s %.1fs]" % [i + 1, nm, maxf(float(st.cooldown), float(st.gcd))])
		else:
			parts.append("[%d %s]" % [i + 1, nm])
	var t: Node3D = melee.get("target")
	var tt := "none (Tab / left-click)"
	if bool(melee.call("target_valid")):
		tt = "%s %d/%d" % [str(t.get("display_name")), int(t.get("hp")), int(t.get("max_hp"))]
	var txt := "STAND-IN combat HUD   Resolve %d/%d   Target: %s   Auto-attack: %s (T / right-click)   Points free: %d (N)\n%s" % [
		int(cp.resource), int(cp.resource_max()), tt, "on" if bool(melee.get("auto_attack")) else "off",
		int(melee.call("points_total")) - int(melee.call("points_spent")), "  ".join(parts)]
	if regroup_available:
		txt += "\nRegroup wagon: press G"
	if str(quest.call("quest_state", "MQ03")) == "offered":
		txt += "\nOffered: MQ03 (not accepted)"
	hud.text = txt
