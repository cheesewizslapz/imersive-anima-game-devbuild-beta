extends Node
## Opening MQ01 director (first-playable S2, 2026-10-29): breakfast to dawn, beats OPEN01-OPEN09, on the current
## terrain with labelled stand-ins. Added by one hook line in pilot.gd after the campaign hook. It also owns the shared
## opening pieces S3 reuses: the OpeningHUD layer, QuestRunner, DialogueRunner, Interaction and the 7 site roots with
## their 30 markers (opening_sites.gd).
## Off whenever the pilot runs with user arguments (captures, verify walks, perf A/B, GPU timer), unless "--opening"
## is given, so the approved look and speed evidence never sees a stand-in. A plain launch or a test runs it.
##
## Beat rules (plan S2, canon 44/55):
## - OPEN01 talk to the family at breakfast (the 5-line exchange) or tell the pack "Ready to pack".
## - OPEN02 the pack grants the class starter kit ONCE (receipt <char>:<run>:OPEN02_KIT, same batch as the beat).
## - OPEN03 the shelf prompt: letter / tool / token / leave them here. Closing the prompt is NOT "leave them here".
## - OPEN04 MQ01_01 commits only when the player actually walks out across the gate line (z 8 at HOME, |x| < 6)
##   between two physics frames while OPEN04 is active; a teleport or load across it does not count.
## - OPEN05 water and shelter markers on the trail (each saved separately).
## - OPEN06 food: set aside supplied food (when the bag has M_COOKING_01) or the camp cache's meal, always offered.
## - OPEN07 an explicit "Rest until evening" choice; closing or "Not yet" waits. Then a quiet 4 s (PROVISIONAL) by
##   the fire, never counted while a conversation or prompt is open.
## - OPEN08 the clash (55:143-156, opening_clash_timeline.json): warnings 4/8/12 s, hits 6/10/14 s on 2 m footprints,
##   10 % max HP per hit, each impact once per target, 0.75 s shared debris interval; from 18 s it waits for the
##   player in the 4x3x4 m safe box, then 4 continuous seconds there; fade <= 1.5 s to dawn. STANDIN_DRAGON and
##   STANDIN_DEMON have no collision and are in no target group.
## - OPEN09 recovering the pack sets a flag only (no second kit); then "Take the road" pays MQ01_06 (134 XP, 12,000 c,
##   the C equipment choice from the canon pool; claim now or keep it pending) and MQ02 is OFFERED, not accepted.
## Player HP lives here (PROVISIONAL): max = class max health, saved in recovery.hp. S3 (2026-10-29): when
## OpeningMQ02 sets `graves`, debris damage goes through graves.hurt(); a defeat respawns at the nearest grave
## (25 % health) and resets only the clash attempt, which restarts at its warning after an explicit use of the fire.

const QuestRunnerScript := preload("res://scripts/quest/quest_runner.gd")
const DialogueRunnerScript := preload("res://scripts/quest/dialogue_runner.gd")
const InteractionScript := preload("res://scripts/quest/interaction.gd")
const OpeningSites := preload("res://scripts/world/opening_sites.gd")
const StandIn := preload("res://scripts/world/standin_actor.gd")
const StoryNpc := preload("res://scripts/world/story_npc.gd")
const LOADOUTS := "res://data/campaign/opening_build_loadouts.json"
const CLASH := "res://data/campaign/opening_clash_timeline.json"
const FAMILY_ROLES: Array[String] = ["ROLE_PARENT_A", "ROLE_PARENT_B", "ROLE_BROTHER", "ROLE_SISTER"]
const FAMILY_SPOTS := {"ROLE_PARENT_A": Vector2(-1.1, -3.0), "ROLE_PARENT_B": Vector2(1.1, -3.0), "ROLE_BROTHER": Vector2(-1.3, -1.0), "ROLE_SISTER": Vector2(1.3, -1.0)}
## Tyler 2026-10-29: four peoples open at the start; the account-wide unlock of the other three is not built yet.
const STARTING_ORIGINS: Array[String] = ["ORIGIN_HUMAN", "ORIGIN_ELF", "ORIGIN_DWARF", "ORIGIN_FISH_FOLK"]
const GATE_Z := 8.0
const GATE_HALF_WIDTH := 6.0
const QUIET_S := 4.0
const FADE_S := 1.5
const KEEPSAKES := [{"id": "letter", "text": "Take the family letter"}, {"id": "tool", "text": "Take the small tool"},
	{"id": "token", "text": "Take the family token"}, {"id": "none", "text": "Leave them here"}]

var active: bool = false
var host: Node = null
var campaign: Node = null
var quest: Node = null
var dialogue: Node = null
var interaction: Node = null
var sites: RefCounted = null
var layer: CanvasLayer = null
var objective_label: Label = null
var toast_label: Label = null
var fade_rect: ColorRect = null
var family: Node3D = null
var npcs: Dictionary = {}           ## role -> story_npc
var props: Dictionary = {}          ## id -> Node3D (stand-in visuals)
var hp: int = 100
var max_hp: int = 100
var clash: ClashDirector = null
var quiet_left: float = -1.0
var fade_left: float = 0.0
var toast_left: float = 0.0
var last_z: float = NAN
var gate_hint_shown: bool = false
var log_lines: Array[String] = []   ## what happened (tests read it)
var graves: Node = null             ## S3 graves.gd (set by OpeningMQ02), or null


func _init() -> void:
	name = "OpeningMQ01"


static func wanted() -> bool:
	var args := OS.get_cmdline_user_args()
	return args.is_empty() or args.has("--opening")


func setup(pilot: Node) -> void:
	host = pilot
	campaign = pilot.get_node_or_null(^"CampaignState")
	if not wanted() or campaign == null or pilot.get("world") == null:
		set_process(false)
		set_physics_process(false)
		return
	active = true
	_hide_pilot_hud.call_deferred(pilot)   # story mode only (review 2026-10-29: was before the wanted() check)
	layer = CanvasLayer.new()
	layer.name = "OpeningHUD"
	add_child(layer)
	quest = QuestRunnerScript.new()
	add_child(quest)
	quest.call("setup", campaign)
	dialogue = DialogueRunnerScript.new()
	add_child(dialogue)
	dialogue.call("setup", campaign, layer)
	interaction = InteractionScript.new()
	add_child(interaction)
	interaction.call("setup", pilot, dialogue, layer)
	if pilot.get("player") != null:   # a Space that continues a line never jumps (player.gd)
		pilot.player.set("ui_busy", func() -> bool: return bool(dialogue.call("busy")))
	sites = OpeningSites.new().build(pilot, pilot.world)
	_hud()
	max_hp = int(campaign.class_progress.max_health())
	hp = clampi(int((campaign.state.get("recovery", {}) as Dictionary).get("hp", max_hp)), 1, max_hp)
	_build_home()
	_build_trail()
	_build_camp()
	quest.connect("beat_changed", _on_beat)
	_place_player()
	if origin() == "":
		_ask_origin.call_deferred()
	else:
		_build_family()
	_on_beat(beat())
	get_tree().create_timer(3.0).timeout.connect(_offer_pending_on_load)
	if beat() == "OPEN08":
		_start_clash()   # a resumed clash replays only its own attempt


# --- small helpers ------------------------------------------------------------------------------------------------

func beat() -> String:
	return str(quest.call("active_beat"))


func origin() -> String:
	return str(dialogue.call("origin"))


func player() -> Node3D:
	return host.get("player") as Node3D


func note(text: String) -> void:
	log_lines.append(text)
	if toast_label != null:
		toast_label.text = text
		toast_left = 4.0


func _report(type: String, target: String, extra: Array = []) -> Dictionary:
	var r: Dictionary = quest.call("report", type, target, extra)
	if not bool(r.get("ok", false)):
		note("Not now (%s)." % str(r.get("reason", "?")))
	return r


func _interactable(id: String, kind: String, label: String, at: Vector3, use: Callable, avail: Callable = Callable()) -> Node3D:
	var it: Node3D = InteractionScript.Interactable.new(id, kind, label)
	it.position = at
	it.set("on_use", use)
	it.set("available", avail)
	host.world.add_child(it)
	return it


func _prop(id: String, text: String, size: Vector3, at: Vector3, colour: Color = Color(0.4, 0.33, 0.24)) -> Node3D:
	var p := StandIn.box(id, text, size, colour)
	p.position = at
	host.world.add_child(p)
	props[id] = p
	return p


func _beat_is(ids: Array) -> Callable:
	return func() -> bool: return ids.has(beat())


# --- HUD ----------------------------------------------------------------------------------------------------------

func _hud() -> void:
	var panel := PanelContainer.new()
	panel.name = "STANDIN_Objective"
	panel.anchor_left = 1.0
	panel.anchor_right = 1.0
	panel.offset_left = -430
	panel.offset_right = -20
	panel.offset_top = 20
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.04, 0.05, 0.06, 0.78)
	sb.set_content_margin_all(12)
	sb.set_corner_radius_all(4)
	panel.add_theme_stylebox_override("panel", sb)
	layer.add_child(panel)
	objective_label = Label.new()
	objective_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	objective_label.custom_minimum_size = Vector2(380, 0)
	objective_label.add_theme_font_size_override("font_size", 16)
	panel.add_child(objective_label)
	toast_label = Label.new()
	toast_label.name = "Toast"
	toast_label.anchor_left = 0.5
	toast_label.anchor_right = 0.5
	toast_label.offset_left = -360
	toast_label.offset_right = 360
	toast_label.offset_top = 70
	toast_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	toast_label.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	toast_label.add_theme_font_size_override("font_size", 19)
	toast_label.add_theme_constant_override("outline_size", 5)
	toast_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
	layer.add_child(toast_label)
	fade_rect = ColorRect.new()
	fade_rect.color = Color(0, 0, 0, 0)
	fade_rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	fade_rect.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	layer.add_child(fade_rect)


func _refresh_hud() -> void:
	var t: Dictionary = quest.call("tracker")
	var cp: Node = campaign.class_progress
	var txt := "%s\n%s" % [str(t.title), str(t.text)]
	if str(t.get("count", "")) != "":
		txt += "  (%s)" % str(t["count"])
	txt += "\n\nHP %d / %d  ·  Level %d  ·  XP %d  ·  %s" % [hp, max_hp, int(cp.level()), int(cp.xp), str(campaign.wallet.format(int(campaign.wallet.copper)))]
	if str(quest.call("quest_state", "MQ02")) == "offered":
		txt += "\nOffered: MQ02 (find the wagon on the road)"
	objective_label.text = txt


# --- building -----------------------------------------------------------------------------------------------------

func _ask_origin() -> void:
	var seen: Dictionary = {}
	var opts: Array = []
	for r: Variant in dialogue.get("cast"):
		if not STARTING_ORIGINS.has(str(r.origin)):
			continue   # Dragonite, Orc, Asgardian unlock account-wide once any character reaches their area (Asgard ~L74)
		if not seen.has(str(r.origin)):
			seen[str(r.origin)] = true
			opts.append({"id": str(r.origin), "text": str(r.people)})
	dialogue.call("prompt", "STAND-IN character origin: which people is your family? (PROVISIONAL until character creation exists)", opts,
		_on_origin_chosen, _on_origin_closed)


func _on_origin_chosen(o: String) -> void:
	campaign.submit_now("origin:" + o, {"type": "choice", "key": "origin", "value": o})
	_build_family()
	note("Your family is waiting at breakfast.")


func _on_origin_closed() -> void:
	get_tree().create_timer(1.5).timeout.connect(_reask_origin)


## Codex review 2026-10-29 (#34 finding 1): if another window is open when the retry fires, try again later instead
## of giving up for the session (the family is only built after the origin is chosen).
func _reask_origin() -> void:
	if origin() != "":
		return
	if bool(dialogue.call("busy")):
		get_tree().create_timer(1.5).timeout.connect(_reask_origin)
	else:
		_ask_origin()


func _build_family() -> void:
	if family != null:
		return
	family = Node3D.new()
	family.name = "STANDIN_FAMILY"
	host.world.add_child(family)
	var cloth := {"ROLE_PARENT_A": Color(0.30, 0.26, 0.20), "ROLE_PARENT_B": Color(0.24, 0.27, 0.30), "ROLE_BROTHER": Color(0.33, 0.24, 0.18), "ROLE_SISTER": Color(0.26, 0.30, 0.24)}
	for role: String in FAMILY_ROLES:
		var npc: Node3D = StoryNpc.new()
		var nm := str(dialogue.call("speaker_name", role))
		npc.call("configure", role, nm, 1.85 if role.begins_with("ROLE_PARENT") else 1.78, cloth[role])
		var s: Vector2 = FAMILY_SPOTS[role]
		npc.position = Vector3(s.x, sites.call("ground", s.x, s.y), s.y)
		npc.rotation.y = 0.0 if s.y < -2.0 else PI
		var r := role
		npc.set("on_use", func(_p: Node3D) -> void: _talk_family(r))
		family.add_child(npc)
		npcs[role] = npc


func _build_home() -> void:
	_prop("OPEN_PACK", "travel pack", Vector3(0.55, 0.6, 0.35), sites.call("pos", "OPEN_PACK"), Color(0.36, 0.28, 0.18))
	_interactable("OPEN_PACK", "interact", "the travel pack", sites.call("pos", "OPEN_PACK"), func(_p: Node3D) -> void: _use_pack())
	_prop("OPEN_KEEPSAKE_SHELF", "keepsake shelf", Vector3(0.9, 1.2, 0.3), sites.call("pos", "OPEN_KEEPSAKE_SHELF"), Color(0.33, 0.25, 0.17))
	_interactable("OPEN_KEEPSAKE_SHELF", "choose", "the keepsake shelf", sites.call("pos", "OPEN_KEEPSAKE_SHELF"), func(_p: Node3D) -> void: _use_shelf())
	var g: Vector3 = sites.call("pos", "OPEN_HOME_GATE")
	var gate := Node3D.new()
	gate.name = "STANDIN_GATE"
	gate.position = g
	host.world.add_child(gate)
	for x: float in [-1.4, 1.4]:
		var post := StandIn.box("GatePost", "", Vector3(0.14, 1.3, 0.14), Color(0.3, 0.24, 0.17))
		post.get_node("STANDIN_Label").queue_free()
		post.position = Vector3(x, 0, 0)
		gate.add_child(post)
	StandIn.label(gate, "garden gate", 1.8)


func _build_trail() -> void:
	for id: String in ["OPEN_CAMP_WATER", "OPEN_CAMP_SHELTER"]:
		var nm := "water" if id == "OPEN_CAMP_WATER" else "dry shelter"
		_prop(id, nm + " marker", Vector3(0.3, 0.9, 0.3), sites.call("pos", id), Color(0.25, 0.32, 0.36) if id == "OPEN_CAMP_WATER" else Color(0.35, 0.3, 0.22))
		var tid := id
		_interactable(id, "interact", "the " + nm, sites.call("pos", id), func(_p: Node3D) -> void: _report("interact", tid),
			func() -> bool: return beat() == "OPEN05" and not (quest.call("done_targets", "OPEN05") as Array).has(tid))


func _build_camp() -> void:
	var camp := Node3D.new()
	camp.name = "STANDIN_CAMP"
	host.world.add_child(camp)
	load("res://scripts/world/camp_ford_art.gd").new().setup(host, sites).camp()
	var fire: Vector3 = sites.call("pos", "OPEN_CAMP_FIRE")
	_interactable("OPEN_CAMP_FIRE", "rest", "the fire", fire, func(_p: Node3D) -> void: _use_fire(),
		func() -> bool: return beat() == "OPEN07" or (beat() == "OPEN08" and clash == null and quiet_left < 0.0))
	var sup: Vector3 = sites.call("pos", "OPEN_CAMP_SUPPLIES")
	_interactable("OPEN_CAMP_SUPPLIES", "interact", "the camp supplies", sup, func(_p: Node3D) -> void: _use_supplies(), _beat_is(["OPEN06", "OPEN09"]))
	# The roofed shelter: four posts and a roof over the 4x3x4 m safe box (visual only, no collision).
	var safe: Vector3 = sites.call("pos", "OPEN_CLASH_SAFE")
	var shelter := Node3D.new()
	shelter.name = "STANDIN_SHELTER"
	shelter.position = safe
	host.world.add_child(shelter)
	var safe_ring := StandIn.ring(4.0, Color(0.4, 0.75, 1.0, 0.25))
	safe_ring.name = "STANDIN_SafeZone"
	safe_ring.visible = false
	shelter.add_child(safe_ring)
	props["SAFE_RING"] = safe_ring
	for d: String in ["OPEN_DEBRIS_A", "OPEN_DEBRIS_B", "OPEN_DEBRIS_C", "OPEN_FINAL_IMPACT"]:
		var ring := StandIn.ring(2.0, Color(1.0, 0.35, 0.1, 0.55))
		ring.name = "STANDIN_Footprint_" + d
		ring.position = sites.call("pos", d) + Vector3(0, 0.05, 0)
		ring.visible = false
		camp.add_child(ring)
		props["RING_" + d] = ring
		StandIn.label(ring, "DEBRIS (keep clear)", 1.0)
	# The two manifestations: high above the camp, no collision, in no group, never a target.
	for m: Array in [["STANDIN_DRAGON", "vast winged shape", Vector3(-30, 45, -20), Color(0.55, 0.42, 0.2)], ["STANDIN_DEMON", "vast dark shape", Vector3(25, 50, 10), Color(0.16, 0.1, 0.14)]]:
		var shape := StandIn.box("tmp", str(m[1]), Vector3(14, 4, 26), m[3])
		shape.name = str(m[0])
		shape.position = fire + (m[2] as Vector3)
		shape.visible = false
		camp.add_child(shape)
		props[str(m[0])] = shape


func _place_player() -> void:
	var p := player()
	if p == null:
		return
	var site := str(campaign.state.get("checkpoint_site", "SITE_OPEN_HOME"))
	var at := Vector3.ZERO
	match site:
		"SITE_OPEN_HOME":
			at = Vector3(0, 0, 2.2) if not campaign.flag("home_departed") else Vector3(0, 0, 10)
		"SITE_OPEN_TRAIL":
			at = sites.call("pos", "SITE_OPEN_TRAIL") + Vector3(0, 0, 3)
		"SITE_OPEN_CAMP":
			at = sites.call("pos", "OPEN_CAMP_FIRE") + Vector3(0, 0, 3)
		_:
			return   # S3 sites place the player themselves
	at.y = float(sites.call("ground", at.x, at.z)) + 0.1
	p.global_position = at
	p.velocity = Vector3.ZERO
	p.set("yaw", PI)


# --- beat handlers ------------------------------------------------------------------------------------------------

func _talk_family(role: String) -> void:
	var b := beat()
	if campaign.flag("home_departed"):
		for r: Variant in dialogue.call("exchange", "OPEN04", "return"):
			dialogue.call("bark", str(r.speaker), str(r.line))
			return
	if b == "OPEN01":
		# Codex #34 finding 2: the breakfast talk saves "done" just before the quest report; if the game stopped in
		# between, a later talk only repeats. A finished talk now reports again (the report is idempotent per target).
		if bool((dialogue.call("cursor", "OPEN01") as Dictionary).get("done", false)):
			dialogue.call("talk", "OPEN01")
			_report("talk", role)
		else:
			dialogue.call("talk", "OPEN01", _report.bind("talk", role))
	elif b in ["OPEN02", "OPEN03", "OPEN04"]:
		dialogue.call("talk", b)


func _use_pack() -> void:
	match beat():
		"OPEN01":
			dialogue.call("prompt", "Your pack is half ready.", [{"id": "ready", "text": "Ready to pack"}, {"id": "later", "text": "Not yet"}], _on_ready_choice)
		"OPEN02":
			var r := _report("interact", "OPEN_PACK", [kit_command()])
			if bool(r.get("ok", false)):
				var names: Array = []
				var cp: Node = campaign.class_progress
				for it: Variant in kit_items():
					names.append("%s x%d" % [str(it.id), int(it.count)])
				dialogue.call("bark", "JOURNAL", "Packed: %s.  Ability ready: %s." % [", ".join(names), ", ".join(cp.signatures(1))])
		_:
			# Review 2026-10-29: a closed reward choice said "claim it later" but nothing offered it again. The pack does.
			var st := _pending_reward_stage()
			if st != "":
				offer_reward_fresh(st)
			else:
				dialogue.call("bark", "JOURNAL", "The pack is already packed and on your back.")


## The class starter kit (opening_build_loadouts.json): gear at its rarity plus the common items, one receipt.
func _on_ready_choice(o: String) -> void:
	if o == "ready":
		_report("talk", "OPEN_PACK")


func kit_items() -> Array:
	var cls := str(campaign.state.get("class_id", "CL01"))
	for r: Variant in QuestRunnerScript._json(LOADOUTS):
		if str(r.class_id) == cls:
			var out: Array = []
			for g: Variant in r.gear:
				out.append({"id": str(g), "count": 1, "state": {"rarity": str(r.rarity), "tier": int(r.upgrade_tier), "equip_level": int(r.equip_level)}})
			for k: Variant in r.common_items:
				out.append({"id": str(k), "count": int(r.common_items[k])})
			return out
	return []


func kit_receipt() -> String:
	return str(campaign.receipt_key("OPEN02_KIT"))


func kit_command() -> Dictionary:
	return {"type": "grant", "receipt": kit_receipt(), "items": kit_items()}


func _use_shelf() -> void:
	if beat() != "OPEN03":
		var k := str((campaign.state.get("choices", {}) as Dictionary).get("keepsake", ""))
		var rep: Dictionary = dialogue.call("state_line", "OPEN03", "repeat" if k != "" else "offer")
		dialogue.call("bark", str(rep.get("speaker", "JOURNAL")), str(rep.get("line", "")))
		return
	dialogue.call("prompt", "The letter, the small tool or the family token. Or leave them here.", KEEPSAKES,
		_on_keepsake, _on_keepsake_closed, "ROLE_SISTER")


func _on_keepsake(o: String) -> void:
	var r := _report("choose", "OPEN_KEEPSAKE_SHELF", [{"type": "choice", "key": "keepsake", "value": o}])
	if bool(r.get("ok", false)):
		for l: Variant in dialogue.call("exchange", "OPEN03", "keepsake:" + o):
			dialogue.call("bark", str(l.speaker), str(l.line))
			break


func _on_keepsake_closed() -> void:
	note("Nothing chosen. The shelf will wait.")


func _use_supplies() -> void:
	if beat() == "OPEN06":
		var opts: Array = []
		if int(campaign.inventory.count("M_COOKING_01")) > 0:
			opts.append({"id": "supplied", "text": "Set aside your supplied food for tonight"})
		opts.append({"id": "cache", "text": "Take the meal from the camp cache"})
		dialogue.call("prompt", "Sort out food for the evening.", opts, _on_food)
	elif beat() == "OPEN09":
		if not campaign.flag("OPEN09_pack_found"):
			campaign.submit_now("open09:pack", {"type": "flag", "flag": "OPEN09_pack_found", "value": true})
			var j: Array = dialogue.call("exchange", "OPEN09", "first")
			dialogue.call("bark", "JOURNAL", str(j[0].line) if not j.is_empty() else "I reached shelter.", _offer_road)
		else:
			_offer_road()


func _on_food(o: String) -> void:
	_report("choose", "OPEN_CAMP_SUPPLIES", [{"type": "choice", "key": "camp_food", "value": o}])


func _offer_road() -> void:
	dialogue.call("prompt", "Your pack is recovered. Everything you packed is still yours.", [{"id": "road", "text": "Take the road toward help"}, {"id": "stay", "text": "Not yet"}], _on_road)


func _on_road(o: String) -> void:
	if o != "road":
		return
	var r := _report("collect", "OPEN_CAMP_SUPPLIES", [{"type": "flag", "flag": "pack_recovered", "value": true}])
	if bool(r.get("completed", false)):
		note("MQ01 complete. MQ02 offered: someone on the road may need help.")
		offer_reward_fresh("MQ01_06")


## On load: a reminder only (a pop-up here could land mid-fight). The choice opens from the travel pack or after
## sleeping in the inn bed (review 2026-10-29: "claim later" had no way back).
func _offer_pending_on_load() -> void:
	if _pending_reward_stage() != "":
		note("You have an unclaimed equipment reward: click your travel pack, or sleep at the inn, to choose it.")


## Offers the first unclaimed equipment choice, if any (the inn bed calls this after sleeping).
func offer_pending_reward() -> void:
	var st := _pending_reward_stage()
	if st != "":
		offer_reward_fresh(st)


## The first stage whose equipment choice is still unclaimed, or "".
func _pending_reward_stage(skip: Array = []) -> String:
	for st: String in ["MQ01_06", "MQ02_06"]:
		if not skip.has(st) and not (campaign.pending_choice(str(campaign.receipt_key(st))) as Dictionary).is_empty():
			return st
	return ""


## The C equipment choice of a stage: claim now, or close and keep it pending (claim later is allowed).
func _offer_reward(stage: String) -> void:
	var key := str(campaign.receipt_key(stage))
	if (campaign.pending_choice(key) as Dictionary).is_empty():
		return
	var opts: Array = []
	for id: Variant in campaign.choice_pool(stage):
		opts.append({"id": str(id), "text": "%s (C, tier 1)" % str(id)})
	dialogue.call("prompt", "Choose one piece of equipment (%s)." % stage.substr(0, 4), opts, _on_reward.bind(stage, key), _on_reward_closed.bind(stage))


var _closed_round: Array = []   ## rewards closed since the player last asked (never re-offered by the chain)


## Starts a fresh round of reward offers (quest completion, the pack, the inn bed).
func offer_reward_fresh(stage: String) -> void:
	_closed_round = []
	_offer_reward(stage)


## Codex #36 finding 8: with two unclaimed rewards, choosing or closing one now goes on to the next (never back to
## the one just closed, so closing never loops).
func _on_reward(o: String, stage: String, key: String) -> void:
	campaign.submit_now("claim:" + stage, {"type": "claim", "receipt": key, "item": o})
	_offer_next_reward.call_deferred([stage])


func _on_reward_closed(stage: String) -> void:
	note("Reward kept. Click your travel pack or sleep at the inn to choose it later.")
	_closed_round.append(stage)
	_offer_next_reward.call_deferred([stage])


func _offer_next_reward(skip: Array) -> void:
	var st := _pending_reward_stage(skip + _closed_round)
	if st != "" and not bool(dialogue.call("busy")):
		_offer_reward(st)


func _use_fire() -> void:
	if beat() == "OPEN08":
		dialogue.call("prompt", "The sky is still restless. Face the night again?", [{"id": "again", "text": "Ready"}, {"id": "wait", "text": "Not yet"}],
			_on_fire_again)
		return
	dialogue.call("prompt", "The camp is ready. Rest until evening?", [{"id": "rest", "text": "Rest until evening"}, {"id": "wait", "text": "Not yet"}], _on_fire)


func _on_fire_again(o: String) -> void:
	if o == "again" and beat() == "OPEN08" and clash == null:
		_start_clash()


func _on_fire(o: String) -> void:
	if o != "rest":
		return
	var r := _report("rest", "OPEN_CAMP_FIRE", [{"type": "time", "segment": "camp_evening"}])
	if bool(r.get("completed", false)):
		_set_night(true)
		quiet_left = QUIET_S
		for l: Variant in dialogue.call("exchange", "OPEN07", "optional"):
			dialogue.call("bark", str(l.speaker), str(l.line))


func _set_night(on: bool) -> void:
	if host.get("night_mode") != null and bool(host.get("night_mode")) != on and host.has_method("_apply_time"):
		host.set("night_mode", on)
		host.call("_apply_time")


func _on_beat(_b: String) -> void:
	if props.has("SAFE_RING"):
		(props["SAFE_RING"] as Node3D).visible = beat() == "OPEN08"


# --- the clash ----------------------------------------------------------------------------------------------------

func _start_clash() -> void:
	clash = ClashDirector.new(QuestRunnerScript._json(CLASH), {
		"A": sites.call("pos", "OPEN_DEBRIS_A"), "B": sites.call("pos", "OPEN_DEBRIS_B"), "C": sites.call("pos", "OPEN_DEBRIS_C")})
	_set_night(true)
	for id: String in ["STANDIN_DRAGON", "STANDIN_DEMON", "SAFE_RING"]:
		(props[id] as Node3D).visible = true
	note("Something enormous is moving above the canopy. Get to the solid shelter.")
	log_lines.append("clash:start")


func _clash_step(delta: float) -> void:
	var p := player()
	for ev: Dictionary in clash.step(delta, p.global_position, bool(sites.call("in_safe_box", p.global_position))):
		var e := str(ev.event)
		log_lines.append("clash:%s@%.2f" % [e, clash.t])
		if e.begins_with("warn_"):
			(props["RING_OPEN_DEBRIS_" + e.substr(5)] as Node3D).visible = true
			note("DEBRIS INCOMING - get clear of the marked ground!")
		elif e.begins_with("hit_"):
			(props["RING_OPEN_DEBRIS_" + e.substr(4)] as Node3D).visible = false
		elif e == "damage":
			note("Struck by debris! (-%d HP)" % int(ceil(max_hp * ClashDirector.DAMAGE_FRACTION)))
			if graves != null:
				graves.call("hurt", int(ceil(max_hp * ClashDirector.DAMAGE_FRACTION)), null)
				if clash == null:
					return
				continue
			hp = maxi(hp - int(ceil(max_hp * ClashDirector.DAMAGE_FRACTION)), 0)
			if hp <= 0:
				# PROVISIONAL until S3 graves: the attempt restarts from the hearth at 25 % HP.
				hp = maxi(int(max_hp * 0.25), 1)
				p.global_position = sites.call("pos", "OPEN_CAMP_FIRE") + Vector3(0, 0.1, 2)
				clash = null
				_start_clash()
				return
		elif e == "await_shelter":
			note("The debris has stopped. Reach the shelter and stay inside.")
		elif e == "final_hold":
			(props["RING_OPEN_FINAL_IMPACT"] as Node3D).visible = true
		elif e == "dawn":
			clash = null
			fade_left = FADE_S
			for id: String in ["STANDIN_DRAGON", "STANDIN_DEMON", "SAFE_RING", "RING_OPEN_FINAL_IMPACT"]:
				(props[id] as Node3D).visible = false
			_report("survive", "OPEN_CLASH_SAFE", [{"type": "time", "segment": "camp_dawn"}, {"type": "set", "section": "recovery", "key": "hp", "value": hp}])
			_set_night(false)
			note("Dawn. The camp is damaged. Find your pack.")
			return


## S3: graves.defeated. During the clash only its active attempt resets (55:72 OPEN08); it restarts at the warning
## after an explicit use of the camp fire. Starter items, camp state and completed stages are kept.
func _on_player_defeated(_grave: String) -> void:
	if beat() != "OPEN08":
		return
	clash = null
	quiet_left = -1.0
	for id: String in ["STANDIN_DRAGON", "STANDIN_DEMON", "RING_OPEN_FINAL_IMPACT", "RING_OPEN_DEBRIS_A", "RING_OPEN_DEBRIS_B", "RING_OPEN_DEBRIS_C"]:
		(props[id] as Node3D).visible = false
	log_lines.append("clash:reset")
	note("You wake at the waygrave. Return to the camp fire when you are ready to face the night again.")


func _physics_process(delta: float) -> void:
	if not active:
		return
	var p := player()
	if p == null:
		return
	# OPEN04: the stage commits only on an actual crossing of the gate line, outward, between two physics frames
	# (a jump of a metre or more, a teleport or a load, is not a crossing).
	var z := p.global_position.z
	if beat() == "OPEN04" and bool(quest.call("requires_ok", "OPEN04")) and not is_nan(last_z):
		if last_z < GATE_Z and z >= GATE_Z and z - last_z < 1.0 and absf(p.global_position.x) < GATE_HALF_WIDTH:
			var r := _report("goto", "OPEN_HOME_GATE")
			if bool(r.get("completed", false)):
				note("You leave the garden. The path runs north-east to the trail.")
	# Codex #34 finding 3: dialogue does not stop walking, so a player can already be past the gate when OPEN04 starts.
	# The beat needs an outward crossing (canon), so say so instead of leaving them walking on with nothing happening.
	if beat() == "OPEN04" and z >= GATE_Z + 1.5 and not gate_hint_shown:
		gate_hint_shown = true
		note("Step back inside the garden gate, then walk out through it to set off.")
	elif z < GATE_Z:
		gate_hint_shown = false
	last_z = z
	if quiet_left >= 0.0 and beat() == "OPEN08" and clash == null and not bool(dialogue.call("busy")):
		quiet_left -= delta
		if quiet_left < 0.0:
			_start_clash()
	if clash != null:
		_clash_step(delta)


## Objective markers (2026-10-29, "you can't do anything"): a gold arrow over every target of the active beat that is
## not done yet, seen through walls, so the first thing on screen says where to go. Targets are the beat's objective
## ids (opening_beat_objectives.json): an Interactable with that id, else a site marker of that id. MQ02 beats work too.
var markers: Array[Label3D] = []
var marker_tick: float = 0.0


func _update_markers() -> void:
	var b := beat()
	var want: Array[Vector3] = []
	var done: Array = quest.call("done_targets", b)
	var by_id: Dictionary = {}
	for n: Node in get_tree().get_nodes_in_group(InteractionScript.GROUP):
		by_id[str(n.get("id"))] = n
	for t: Variant in (quest.call("objective", b) as Dictionary).get("targets", []):
		var id := str(t)
		if done.has(id):
			continue
		var it: Node3D = by_id.get(id) as Node3D
		if it != null:
			if it.is_visible_in_tree() and bool(it.call("is_available")):
				want.append(it.global_position + Vector3(0, 2.6 if bool(it.get("chest")) else 1.7, 0))
		else:
			var at: Vector3 = sites.call("pos", id)
			if at != Vector3.ZERO:
				want.append(at + Vector3(0, 2.2, 0))
	# 2026-10-30: active side quests add their next point (scripts/quest/side_quest.gd marker_points).
	for n: Node in get_tree().get_nodes_in_group(&"side_quest"):
		for p: Vector3 in n.call("marker_points"):
			want.append(p)
	while markers.size() < want.size():
		var m := Label3D.new()
		m.name = "ObjectiveMarker"
		m.text = "▼"
		m.font_size = 96
		m.pixel_size = 0.004
		m.outline_size = 14
		m.modulate = Color(1.0, 0.8, 0.25)
		m.outline_modulate = Color(0, 0, 0, 0.85)
		m.billboard = BaseMaterial3D.BILLBOARD_ENABLED
		m.no_depth_test = true
		m.fixed_size = false
		host.world.add_child(m)
		markers.append(m)
	# 2026-10-30 (Tyler's screenshot: "18 m / 15 m" markers drawn over the gather card): the objective markers draw
	# on top of everything (no depth test), so they hide while the gather card is open or a gather runs.
	var sr_card = host.get("starter_resources")
	var card_open: bool = sr_card != null and sr_card.get("card") is CanvasItem and sr_card.card.visible
	var gathering: bool = player() != null and player().get("gathering_visual") != null and player().gathering_visual.working
	for i: int in markers.size():
		markers[i].visible = i < want.size() and not card_open and not gathering
		if i < want.size():
			markers[i].global_position = want[i] + Vector3(0, 0.12 * sin(Time.get_ticks_msec() * 0.004), 0)
			# Far targets (the wagon is ~180 m off) grow with distance so the arrow stays readable.
			var d := markers[i].global_position.distance_to(player().global_position) if player() != null else 0.0
			markers[i].scale = Vector3.ONE * maxf(1.0, d / 12.0)
			markers[i].text = "▼" if d < 15.0 else "▼\n%d m" % int(d)
	_edge_pointer(want)


## Tyler's play 2026-10-29 ("where's camp supplies?"): the arrow was behind the camera. When no objective target is
## on screen, an arrow sits at the screen edge pointing toward the nearest one, with its distance.
var edge_label: Label = null


func _edge_pointer(want: Array[Vector3]) -> void:
	if edge_label == null:
		edge_label = Label.new()
		edge_label.name = "ObjectiveEdgeArrow"
		edge_label.add_theme_font_size_override("font_size", 22)
		edge_label.add_theme_constant_override("outline_size", 6)
		edge_label.add_theme_color_override("font_outline_color", Color(0, 0, 0, 0.9))
		edge_label.add_theme_color_override("font_color", Color(1.0, 0.8, 0.25))
		edge_label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
		edge_label.mouse_filter = Control.MOUSE_FILTER_IGNORE
		layer.add_child(edge_label)
	var p := player()
	var cam: Camera3D = p.get("camera") as Camera3D if p != null else null
	edge_label.visible = false
	if cam == null or want.is_empty() or bool(dialogue.call("busy")):
		return
	# 2026-10-30 (Tyler's screenshot: "15 m" drawn over the gather card): no edge arrow while the gather card is
	# open or a gather is running; it returns as soon as the card closes.
	var sr = host.get("starter_resources")
	var card = sr.get("card") if sr != null else null
	if (card is CanvasItem and card.visible) or (p.get("gathering_visual") != null and p.gathering_visual.working):
		return
	var rect := get_viewport().get_visible_rect()
	var best := Vector3.ZERO
	var best_d := INF
	for w: Vector3 in want:
		var on := not cam.is_position_behind(w) and rect.grow(-40).has_point(cam.unproject_position(w))
		if on:
			return   # a target is already on screen: its own arrow is enough
		var d := w.distance_to(p.global_position)
		if d < best_d:
			best_d = d
			best = w
	# Direction to the target in screen terms: from the camera's view, flattened (x right, y down).
	var local := cam.global_transform.basis.inverse() * (best - cam.global_position)
	var dir := Vector2(local.x, -local.y if local.z < 0.0 else local.y)
	if local.z >= 0.0:
		dir.y = absf(dir.y) + absf(local.z)   # behind: point down/back
	if dir.length() < 0.001:
		dir = Vector2(0, 1)
	dir = dir.normalized()
	var centre := rect.size * 0.5
	var reach := minf(rect.size.x * 0.5 - 90.0, rect.size.y * 0.5 - 70.0)
	var arrows := ["→", "↘", "↓", "↙", "←", "↖", "↑", "↗"]
	var idx := int(round(fposmod(dir.angle(), TAU) / (TAU / 8.0))) % 8
	edge_label.text = "%s\n%d m" % [arrows[idx], int(best_d)]
	edge_label.size = Vector2(120, 60)
	edge_label.position = centre + dir * reach - edge_label.size * 0.5
	edge_label.visible = true


func _process(delta: float) -> void:
	if not active:
		return
	_refresh_hud()
	marker_tick -= delta
	if marker_tick <= 0.0:
		marker_tick = 0.0
		_update_markers()
	if toast_left > 0.0:
		toast_left -= delta
		if toast_left <= 0.0:
			toast_label.text = ""
	if fade_left > 0.0:
		fade_left -= delta
		var k := fade_left / FADE_S
		fade_rect.color.a = 1.0 - absf(k * 2.0 - 1.0)
	else:
		fade_rect.color.a = 0.0


## The OPEN08 clash timeline (55:143-156) as a pure step function, so tests can drive it with chosen positions.
class ClashDirector extends RefCounted:
	const DAMAGE_FRACTION := 0.10
	const SHARED_INTERVAL_S := 0.75
	const HIT_WINDOW_S := 0.3          ## how long one hit volume stays live (PROVISIONAL; canon: a single volume)
	const FOOTPRINT_RADIUS := 1.0      ## 2 m across
	const HOLD_S := 4.0
	var t: float = 0.0
	var timeline: Array = []           ## [{seconds, event}] with seconds
	var centres: Dictionary = {}       ## "A" -> Vector3
	var fired: Dictionary = {}
	var hit_open: Dictionary = {}      ## "A" -> window end time
	var hit_done: Dictionary = {}      ## "A" -> true once it struck the player
	var last_hit_t: float = -100.0
	var await_t: float = -1.0
	var hold: float = 0.0
	var hold_started_t: float = -1.0
	var finished: bool = false

	func _init(rows: Array, p_centres: Dictionary) -> void:
		for r: Variant in rows:
			if r.seconds != null and str(r.seconds) != "":
				timeline.append({"seconds": float(r.seconds), "event": str(r.event)})
		centres = p_centres

	## Advances dt with the player at p (in_safe = inside the safe box). Returns the events of this step.
	func step(dt: float, p: Vector3, in_safe: bool) -> Array[Dictionary]:
		var out: Array[Dictionary] = []
		if finished:
			return out
		t += dt
		for row: Dictionary in timeline:
			var e := str(row.event)
			if not fired.has(e) and t >= float(row.seconds):
				fired[e] = true
				out.append({"event": e})
				if e.begins_with("hit_"):
					hit_open[e.substr(4)] = t + HIT_WINDOW_S
				if e == "await_shelter":
					await_t = t
		for k: String in hit_open.keys():
			if t > float(hit_open[k]):
				hit_open.erase(k)
				continue
			var c: Vector3 = centres.get(k, Vector3(1e9, 0, 0))
			if not hit_done.has(k) and Vector2(p.x - c.x, p.z - c.z).length() <= FOOTPRINT_RADIUS and t - last_hit_t >= SHARED_INTERVAL_S:
				hit_done[k] = true
				last_hit_t = t
				out.append({"event": "damage", "impact": k})
		if await_t >= 0.0:
			if in_safe:
				if hold <= 0.0:
					hold_started_t = t
					out.append({"event": "final_hold"})
				hold += dt
				if hold >= HOLD_S:
					finished = true
					out.append({"event": "dawn"})
			else:
				hold = 0.0
		return out


## Tyler's first play (2026-10-29): the old pilot help panel and tool-belt text sat under the new HUD. In story mode
## they are hidden (the "Tools / profession gear" button stays). Capture and verify runs never reach here.
func _hide_pilot_hud(pilot: Node) -> void:
	var hl = pilot.get("hud_label")
	if hl is Control:
		var box: Control = hl.get_parent() if hl.get_parent() is PanelContainer else hl
		box.visible = false
	var sr = pilot.get("starter_resources")
	if sr != null:
		var tl = sr.get("label")
		if tl is Control:
			var tbox: Control = tl.get_parent() if tl.get_parent() is PanelContainer else tl
			tbox.visible = false
