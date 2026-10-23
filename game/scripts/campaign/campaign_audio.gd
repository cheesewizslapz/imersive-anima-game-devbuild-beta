extends Node
## Campaign sound (build-1-40 audio pass 1, Claude, 2026-10-23, PROVISIONAL). One hub module, mounted from
## scripts/hub_main.gd _ready:  (load("res://scripts/campaign/campaign_audio.gd") as GDScript).call("mount", self)
## Sounds: res://assets/audio/campaign/*.ogg, studio-original, synthesised by tools/audio/synth_campaign_audio.py (no
## outside samples). Canon direction (ch11): each place has its own small vocabulary; an enemy's preparatory sound comes
## before its spatial impact; a sound supplements a visual cue, never replaces it; speech stays intelligible under music.
## What plays (only during an adventure, except button clicks):
##   - ambience: one looping bed per place, cross-faded by where the player is (homestead woodland day/night, Old Crown
##     Ford, the quarry road, the depot, Confluence, inside a dungeon); the R01 woodland or the upland wind elsewhere;
##   - music: a short cue per place now and then (never wall to wall: a gap of GAP_S after each play), the dungeon drone
##     inside, and the boss loop while a dungeon boss fights; music ducks while a conversation is open;
##   - enemy wind-ups and impacts (telegraph.gd and ambient_monster.gd call play_at), boss phase changes, landings and
##     deaths with camera shake (Reduce Motion is honoured by player.shake);
##   - quest accepted / completed, a reward taken, and a click on every button.
## Buses: ambience and effects on "Effects", music on "Music", clicks and quest chimes on "UI" (SettingsRegistry makes them).

const SELF_PATH := "res://scripts/campaign/campaign_audio.gd"
const NODE_NAME := "CampaignAudio"
const GROUP := &"campaign_audio"
const DIR := "res://assets/audio/campaign/"
const FADE_S := 2.5
const POLL_S := 0.5
const GAP_S := Vector2(50.0, 110.0)          ## silence after a place's music cue before it may play again
const BED_DB := -6.0
const MUSIC_DB := -10.0
const DUCK_DB := -8.0                         ## music under an open conversation
## Places: id -> [site ids tried in order, fallback world XZ, radius m, day bed, night bed, music]
const PLACES := {
	"home": [["OPEN_HOME", "SITE_OPEN_HOME"], Vector2(-1496.0, 904.0), 230.0, "amb_woodland_day", "amb_woodland_night", "mus_home"],
	"ford": [["SET01_BLOCK01", "SITE_OPEN_TOWN"], Vector2(-1080.0, 1190.0), 260.0, "amb_ford_town", "amb_woodland_night", "mus_ford"],
	"quarry": [["D01"], Vector2(1788.0, 1411.0), 260.0, "amb_uplands_quarry", "amb_uplands_quarry", "mus_uplands"],
	"depot": [["SET02_BLOCK02"], Vector2(2878.0, 2020.0), 280.0, "amb_depot", "amb_depot", "mus_uplands"],
	"confluence": [["SET03_BLOCK01"], Vector2.INF, 380.0, "amb_confluence", "amb_confluence", ""],
}

var place: String = ""                        ## current place id ("" = open country)
var bed_name: String = ""
var music_name: String = ""
var plays: Array[String] = []                 ## every one-shot played (tests): "name" or "name@3d"
var _bed: Array[AudioStreamPlayer] = []       ## two players for cross-fades
var _bed_i: int = 0
var _music: AudioStreamPlayer
var _streams: Dictionary = {}
var _centres: Dictionary = {}
var _poll: float = 0.0
var _gap: Dictionary = {}                     ## music cue -> seconds until it may play again
var _boss_drivers: Dictionary = {}            ## BossPhases node -> true (connected)
var _rng := RandomNumberGenerator.new()
var _connected: bool = false


static func mount(host: Node) -> Node:
	var have := host.get_node_or_null(NodePath(NODE_NAME))
	if have:
		return have
	var n := (load(SELF_PATH) as GDScript).new() as Node
	n.name = NODE_NAME
	host.add_child(n)
	return n


## The live module, or null (callers outside the campaign: no sound, nothing breaks).
static func find(tree: SceneTree) -> Node:
	return tree.get_first_node_in_group(GROUP) if tree else null


func _ready() -> void:
	add_to_group(GROUP)
	_rng.seed = 20261023
	for i: int in 2:
		var p := AudioStreamPlayer.new()
		p.bus = &"Effects"
		p.volume_db = -60.0
		add_child(p)
		_bed.append(p)
	_music = AudioStreamPlayer.new()
	_music.bus = &"Music"
	_music.volume_db = MUSIC_DB
	add_child(_music)
	_music.finished.connect(func() -> void: _gap[music_name] = _rng.randf_range(GAP_S.x, GAP_S.y); music_name = "")
	get_tree().node_added.connect(_on_node_added)
	for b: Node in get_tree().root.find_children("*", "BaseButton", true, false):
		_hook_button(b)


func stream(snd: String) -> AudioStream:
	if not _streams.has(snd):
		var p := DIR + snd + ".ogg"
		var s: AudioStream = load(p) as AudioStream if ResourceLoader.exists(p) else null
		if s is AudioStreamOggVorbis and (snd.begins_with("amb_") or snd.begins_with("mus_boss") or snd.begins_with("mus_dungeon") or snd.begins_with("spot_")):
			(s as AudioStreamOggVorbis).loop = true
		_streams[snd] = s
	return _streams[snd]


# --- one-shots ------------------------------------------------------------------------------------------------------------

## A 2D sound on a bus ("UI" for interface and quest chimes, "Effects" for stings).
func play(snd: String, bus: StringName = &"UI", db: float = 0.0) -> void:
	var s := stream(snd)
	if s == null:
		return
	var p := AudioStreamPlayer.new()
	p.stream = s
	p.bus = bus
	p.volume_db = db
	p.pitch_scale = _rng.randf_range(0.97, 1.03)
	add_child(p)
	p.play()
	p.finished.connect(p.queue_free)
	plays.append(snd)


## A positional sound at `pos` (or riding on `on` when given), effects bus, small pitch spread against repetition.
func play_at(snd: String, pos: Vector3, on: Node3D = null, db: float = 0.0, max_m: float = 60.0) -> void:
	var s := stream(snd)
	if s == null:
		return
	var p := AudioStreamPlayer3D.new()
	p.stream = s
	p.bus = &"Effects"
	p.volume_db = db
	p.max_distance = max_m
	p.unit_size = 6.0
	p.attenuation_filter_cutoff_hz = 6000.0
	p.pitch_scale = _rng.randf_range(0.94, 1.06)
	if on != null and is_instance_valid(on) and on.is_inside_tree():
		on.add_child(p)
	else:
		var scene := get_tree().current_scene
		(scene if scene else self).add_child(p)
		p.global_position = pos
	p.play()
	p.finished.connect(p.queue_free)
	plays.append(snd + "@3d")


## Enemy wind-up (telegraph.gd): the preparatory sound before the strike; heavy for long tells.
func windup(enemy: Node3D, seconds: float) -> void:
	if enemy == null or not _adventure():
		return
	play_at("windup_heavy" if seconds >= 1.1 else "windup_light", enemy.global_position, enemy, -2.0 if seconds >= 1.1 else -4.0)


## A landed enemy strike (ambient_monster.gd): the spatial impact, with a little shake on heavy ones.
func impact(at: Vector3, heavy: bool) -> void:
	if not _adventure():
		return
	play_at("impact_heavy" if heavy else "impact_light", at, null, 0.0 if heavy else -3.0)
	if heavy:
		_shake(0.35)


# --- buttons ----------------------------------------------------------------------------------------------------------------

func _on_node_added(n: Node) -> void:
	if n is BaseButton:
		_hook_button(n)


func _hook_button(b: Node) -> void:
	if b.has_meta(&"ca_click"):
		return
	b.set_meta(&"ca_click", true)
	(b as BaseButton).pressed.connect(func() -> void: play("ui_click", &"UI", -4.0))


# --- per frame ----------------------------------------------------------------------------------------------------------------

func _process(delta: float) -> void:
	for k: Variant in _gap.keys():
		_gap[k] = float(_gap[k]) - delta
	_poll += delta
	if _poll < POLL_S:
		return
	_poll = 0.0
	if not _adventure():
		_set_bed("")
		_set_music("")
		return
	_connect_campaign()
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p == null:
		return
	var night := _night()
	var dungeon := _dungeon()
	var want_bed := ""
	var want_music := ""
	if dungeon != null:
		place = "dungeon"
		want_bed = "amb_cave"
		var drv: Variant = dungeon.get("boss_driver")
		var boss_on := drv is Node and is_instance_valid(drv) and not bool((drv as Node).get("stopped"))
		if boss_on:
			var b: Variant = (drv as Node).get("boss")
			boss_on = b is Node3D and is_instance_valid(b) and bool((b as Node3D).call("is_alive")) and p.global_position.distance_to((b as Node3D).global_position) < 45.0
		if drv is Node and is_instance_valid(drv):
			_watch_boss(drv as Node)
		want_music = "mus_boss" if boss_on else "mus_dungeon"
	else:
		place = _place_at(p.global_position)
		if place != "":
			var row: Array = PLACES[place]
			want_bed = str(row[4] if night else row[3])
			want_music = str(row[5])
		else:
			want_bed = "amb_uplands_quarry" if p.global_position.x > 400.0 else ("amb_woodland_night" if night else "amb_woodland_day")
	_set_bed(want_bed)
	if want_music.begins_with("mus_boss") or want_music.begins_with("mus_dungeon"):
		_set_music(want_music)
	elif music_name.begins_with("mus_boss") or music_name.begins_with("mus_dungeon"):
		_set_music("")
	elif want_music != "" and music_name == "" and float(_gap.get(want_music, 0.0)) <= 0.0:
		_set_music(want_music)
	var talking := _talking()
	_music.volume_db = lerpf(_music.volume_db, MUSIC_DB + (DUCK_DB if talking else 0.0), 0.5)


func _talking() -> bool:
	var dr := get_node_or_null(^"/root/DialogueRunner")
	return dr != null and bool(dr.call("is_open"))


func _set_bed(snd: String) -> void:
	if snd == bed_name:
		return
	bed_name = snd
	var old := _bed[_bed_i]
	_bed_i = 1 - _bed_i
	var nw := _bed[_bed_i]
	var tw := create_tween().set_parallel(true)
	tw.tween_property(old, "volume_db", -60.0, FADE_S)
	if snd != "":
		nw.stream = stream(snd)
		nw.volume_db = -60.0
		nw.play(_rng.randf_range(0.0, 20.0))
		tw.tween_property(nw, "volume_db", BED_DB, FADE_S)
	tw.chain().tween_callback(func() -> void:
		if old.volume_db <= -59.0:
			old.stop())


func _set_music(snd: String) -> void:
	if snd == music_name:
		return
	if snd == "":
		var tw := create_tween()
		tw.tween_property(_music, "volume_db", -60.0, FADE_S)
		tw.tween_callback(func() -> void:
			_music.stop()
			_music.volume_db = MUSIC_DB)
		if music_name != "":
			_gap[music_name] = _rng.randf_range(GAP_S.x, GAP_S.y)
		music_name = ""
		return
	music_name = snd
	_music.stream = stream(snd)
	_music.volume_db = -30.0
	_music.play()
	create_tween().tween_property(_music, "volume_db", MUSIC_DB, FADE_S)


# --- where am I ---------------------------------------------------------------------------------------------------------------

func _place_at(at: Vector3) -> String:
	var best := ""
	var best_d := INF
	for id: String in PLACES.keys():
		var c: Variant = _centre(id)
		if not (c is Vector2):
			continue
		var d := Vector2(at.x, at.z).distance_to(c as Vector2)
		if d < float((PLACES[id] as Array)[2]) and d < best_d:
			best = id
			best_d = d
	return best


func _centre(id: String) -> Variant:
	if _centres.has(id):
		return _centres[id]
	var row: Array = PLACES[id]
	var qr := get_node_or_null(^"/root/QuestRunner")
	var c: Variant = null
	if qr:
		for s: Variant in row[0]:
			var v: Variant = qr.call("site_position", str(s))
			if v is Vector3:
				c = Vector2((v as Vector3).x, (v as Vector3).z)
				break
	if c == null and (row[1] as Vector2).is_finite():
		c = row[1]
	_centres[id] = c
	return c


func _night() -> bool:
	var scene := get_tree().current_scene
	var dn: Variant = scene.get("day_night") if scene else null
	return dn is Node and is_instance_valid(dn) and float((dn as Node).get("mood")) > 0.5


func _dungeon() -> Node3D:
	var hub := get_tree().current_scene.find_child("CampaignDungeons", false, false) if get_tree().current_scene else null
	var cur: Variant = hub.get("current") if hub else null
	return cur as Node3D if cur is Node3D and is_instance_valid(cur) and bool((cur as Node3D).get("active")) else null


func _adventure() -> bool:
	var c := get_node_or_null(^"/root/Campaign")
	return c != null and bool(c.call("is_active"))


# --- quests and bosses ----------------------------------------------------------------------------------------------------------

func _connect_campaign() -> void:
	if _connected:
		return
	var qr := get_node_or_null(^"/root/QuestRunner")
	if qr == null:
		return
	_connected = true
	qr.connect("quest_accepted", func(_q: String) -> void: play("quest_accept", &"UI", -3.0))
	qr.connect("quest_completed", func(_q: String) -> void: play("quest_complete", &"UI", -2.0))


func _watch_boss(drv: Node) -> void:
	if _boss_drivers.has(drv):
		return
	_boss_drivers[drv] = true
	drv.connect("phase_changed", func(i: int) -> void:
		if i > 0:   # phase 0 is the start
			play("boss_phase", &"Effects", -1.0)
			_shake(0.6))
	var b: Variant = drv.get("boss")
	if b is Node3D and (b as Node3D).has_signal("died"):
		(b as Node3D).connect("died", func(_t: Node) -> void: boss_down(b as Node3D))


## The boss falls (or yields): the long fall, a heavy shake and dust where it lands.
func boss_down(b: Node3D) -> void:
	play("boss_death", &"Effects", 0.0)
	_shake(0.8)
	if is_instance_valid(b):
		_dust(b.global_position, 1.4, 6.0)


## A boss lands from a lunge or charge (dungeon_instance BossPhases._lunge).
func boss_landed(at: Vector3) -> void:
	play_at("boss_land", at, null, 0.0, 80.0)
	_dust(at, 1.0, 4.5)
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	if p != null and p.global_position.distance_to(at) < 18.0:
		_shake(0.35)


func _shake(amount: float) -> void:
	var p := get_tree().get_first_node_in_group(&"player")
	if p != null and p.has_method("shake"):
		p.call("shake", amount)


func _dust(at: Vector3, strength: float, radius: float) -> void:
	var fx: Object = (load("res://scripts/combat/combat_fx.gd") as GDScript).new()
	fx.call("slam", get_tree(), at, strength, radius)
	plays.append("dust")
