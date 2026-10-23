extends Node
## Class combat authority (build-1-40 B5, 2026-10-20, PROVISIONAL). One node, made by AdventureSkills as its child
## "CombatAuthority" (AdventureSkills.combat()). While an adventure profile is active it is the ONLY source of class
## damage, healing and shields for the player: every class technique of CL01-CL07 up to level 40 (98 rows of
## res://data/campaign/catalog/class_abilities.json, read-only) runs here as one campaign-authority event.
## The player's own combat runner (player_combat.gd) only presents (animation, numbers); its legacy F/R hits, the
## V/X projectiles and the legacy kit deal nothing in an adventure.
##
## Canon used (docs/review/full-game-design): class_level_book (health 100 + 24/level, attack rating 12 + 4/level,
## resource max 100, one class point at every even level), ch01 (resources, trainer switch: keeps level, refunds
## every point, fee 20 + 2*L gold), ch35 (one aura per caster, 8 s priming window, primes clear on class switch),
## opening_warrior_action_contracts (1.5 s offensive GCD at commit, 0.15 s input queue, Resolve starts at 0, +6% per
## invested rank after the first, one event identity per cast), ability_execution_contracts (reserve the cost at the
## start, spend once at commit, a committed miss still pays, cancel before commit releases the reservation, keep
## cooldown deadlines).
##
## The 98 techniques run through a small set of generic effect types (RUN below): strike, multi, cone, line, ground
## (instant area or a timed field), self_buff, debuff, debuff_area, heal, shield, rescue, cleanse, dash, charge,
## summon, recall, aura, reactive and prime; any of them can be wrapped in a channel ("channel" seconds).
## PROVISIONAL numbers canon does not give (all logged in the B5 report): melee classes' ground fields sit on the
## caster; friendly range 30 m; ranged tool reach (Thread Knife 15 m, Disruptor Spike 8 m); Twin Fang is two hits at
## half the coefficient each; damage-over-time and heal-over-time rows spread the coefficient over 1 s ticks; the
## sentry fires the coefficient once per 2 s (first shot after 1 s); Flow starts full and recovers 4 per second, the
## other resources start at 0 and only rise from hits; Armor Crack makes the target take 10% more campaign damage.
## Clock: deadlines are Unix milliseconds (cooldown_ready_utc_ms, saved in the class record); tests move the clock
## with advance(ms).

signal ability_used(id: String, result: Dictionary)
signal ability_hit(target: Node, hit: Dictionary)
signal resource_changed(value: float, max_value: float)
signal class_changed(class_id: String)

const ABILITIES := "res://data/campaign/catalog/class_abilities.json"
const VENDORS := "res://data/campaign/catalog/vendors_campaign.json"
const GCD_S := 1.5
const QUEUE_S := 0.15
const RANK_STEP := 0.06
const PRIME_S := 8.0
const HP_BASE := 100.0
const HP_PER_LEVEL := 24.0
const ATTACK_BASE := 12.0
const ATTACK_PER_LEVEL := 4.0
const COPPER_PER_GOLD := 10000
const FRIENDLY_RANGE := 30.0
const EVENTS_MAX := 200
## Resources that recover by themselves (per second) and where each class's resource starts (PROVISIONAL).
const RESOURCE_START := {"Resolve": 0.0, "Focus": 0.0, "Flow": 100.0, "Bloom": 0.0, "Charge": 0.0}
const RESOURCE_REGEN := {"Flow": 4.0}

## Runner of each technique (id -> spec). Common keys: t (effect type), gain (resource on a successful hit), reach
## (range override, m), radius / angle / length / width (area), dur (status seconds), mods (status modifiers),
## gcd (false = off the offensive GCD), channel (seconds before it resolves), interrupt, stagger, knock, pull, root,
## slow (status seconds), ticks (spread the coefficient over N ticks of 1 s), status (a named status on the target).
const RUN := {
	# CL01 Warrior (Resolve)
	"CL01_A01": {"t": "strike", "gain": 12.0},
	"CL01_A02": {"t": "self_buff", "dur": 3.0, "mods": {"frontal_cut": 0.45}, "gcd": false},
	"CL01_A03": {"t": "charge", "reach": 12.0, "stagger": 0.5},
	"CL01_A04": {"t": "cone", "radius": 6.0, "angle": 90.0, "interrupt": true},
	"CL01_A05": {"t": "self_buff", "dur": 8.0, "mods": {"attack_pct": 0.2, "knock_immune": 1.0}},
	"CL01_A08": {"t": "reactive", "window": 0.5, "reach": 3.0, "frontal": true, "gcd": false},
	"CL01_A09": {"t": "cone", "radius": 3.0, "angle": 120.0},
	"CL01_A10": {"t": "heal", "radius": 8.0, "allies": 4},
	"CL01_A11": {"t": "strike", "pull": 4.0},
	"CL01_A12": {"t": "self_buff", "dur": 5.0, "mods": {"knock_immune": 1.0}},
	"CL01_A13": {"t": "strike", "dur": 6.0, "mods": {"taken_pct": 0.1}},
	"CL01_A14": {"t": "rescue", "reach": 12.0, "move": true, "dur": 4.0},
	"CL01_A15": {"t": "prime", "primes": "CL01_A04", "delay": 1.0},
	"CL01_A21": {"t": "aura", "mods": {"damage_pct": 0.04}},
	# CL02 Ninja (Focus)
	"CL02_A01": {"t": "strike", "hits": 2, "gain": 10.0},
	"CL02_A02": {"t": "dash", "dist": 6.0, "radius": 4.0, "dur": 1.0, "mods": {"lose_target": 1.0}},
	"CL02_A03": {"t": "strike", "reach": 12.0, "interrupt": true, "root": 2.0},
	"CL02_A04": {"t": "charge", "reach": 10.0, "radius": 3.0},
	"CL02_A05": {"t": "summon", "kind": "decoy", "dur": 6.0},
	"CL02_A08": {"t": "reactive", "window": 0.5, "reach": 3.0, "frontal": false, "gcd": false},
	"CL02_A09": {"t": "strike", "reach": 15.0, "dur": 10.0, "mods": {"mark_bonus": 0.15}},
	"CL02_A10": {"t": "heal", "channel": 2.0},
	"CL02_A11": {"t": "charge", "reach": 8.0, "cross": true},
	"CL02_A12": {"t": "cone", "radius": 8.0, "angle": 60.0, "slow": 3.0, "slow_pct": 0.2},
	"CL02_A13": {"t": "strike", "interrupt": true, "gain": 10.0},
	"CL02_A14": {"t": "rescue", "reach": 20.0, "move": false, "dur": 4.0},
	"CL02_A15": {"t": "debuff", "dur": 5.0, "mods": {"outgoing_pct": -0.1}},
	"CL02_A21": {"t": "aura", "mods": {"cdr_pct": 0.03}},
	# CL03 Anima Weaver (Flow)
	"CL03_A01": {"t": "strike", "gain": 10.0},
	"CL03_A02": {"t": "shield", "self": true, "dur": 4.0},
	"CL03_A03": {"t": "line", "length": 12.0, "width": 1.5},
	"CL03_A04": {"t": "strike", "interrupt": true, "slow": 2.0, "slow_pct": 0.3},
	"CL03_A05": {"t": "ground", "radius": 5.0, "channel": 2.0},
	"CL03_A08": {"t": "strike", "slow": 3.0, "slow_pct": 0.25},
	"CL03_A09": {"t": "dash", "dist": 5.0},
	"CL03_A10": {"t": "heal"},
	"CL03_A11": {"t": "ground", "radius": 4.0, "field": "ward", "dur": 6.0, "mods": {"area_taken_pct": -0.1}},
	"CL03_A12": {"t": "cone", "radius": 22.0, "angle": 30.0},
	"CL03_A13": {"t": "self_buff", "channel": 1.0, "restore": 25.0, "dur": 0.0, "mods": {}},
	"CL03_A14": {"t": "self_buff", "dur": 2.0, "mods": {"spell_cut": 0.4}, "gcd": false},
	"CL03_A15": {"t": "ground", "radius": 4.0, "field": "dot", "dur": 4.0, "ticks": 4},
	"CL03_A21": {"t": "aura", "mods": {"gain_pct": 0.06}},
	# CL04 Ranger (Focus)
	"CL04_A01": {"t": "strike", "gain": 10.0},
	"CL04_A02": {"t": "dash", "dist": 5.0, "side": true},
	"CL04_A03": {"t": "debuff", "interrupt": true, "dur": 15.0, "mods": {"prey_bonus": 0.1, "charges": 4.0}},
	"CL04_A04": {"t": "ground", "radius": 2.0, "field": "trap", "dur": 20.0, "root": 2.0},
	"CL04_A05": {"t": "line", "length": 22.0, "width": 1.5},
	"CL04_A08": {"t": "strike", "ticks": 4},
	"CL04_A09": {"t": "strike", "reach": 3.0, "knock": 3.0},
	"CL04_A10": {"t": "heal", "channel": 1.0},
	"CL04_A11": {"t": "ground", "radius": 8.0, "dur": 6.0, "mods": {"revealed": 1.0}},
	"CL04_A12": {"t": "strike", "interrupt": true},
	"CL04_A13": {"t": "dash", "dist": 6.0, "back": true},
	"CL04_A14": {"t": "multi", "chain": 22.0},
	"CL04_A15": {"t": "ground", "radius": 2.0, "field": "trap", "dur": 20.0, "stagger": 0.5},
	"CL04_A21": {"t": "aura", "mods": {"prey_aura_pct": 0.04}},
	# CL05 Warden (Resolve)
	"CL05_A01": {"t": "strike", "gain": 12.0},
	"CL05_A02": {"t": "shield", "reach": 10.0, "dur": 4.0},
	"CL05_A03": {"t": "heal", "radius": 4.0, "allies": 4},
	"CL05_A04": {"t": "ground", "radius": 4.0, "field": "ward", "dur": 6.0, "at_self": true, "mods": {"taken_pct": -0.2}},
	"CL05_A05": {"t": "charge", "reach": 12.0, "interrupt": true},
	"CL05_A08": {"t": "cone", "radius": 3.0, "angle": 120.0, "stagger": 0.5},
	"CL05_A09": {"t": "heal"},
	"CL05_A10": {"t": "cleanse"},
	"CL05_A11": {"t": "self_buff", "dur": 5.0, "mods": {"fear_cut": 0.5}},
	"CL05_A12": {"t": "charge", "reach": 8.0, "dist": 4.0, "dur": 1.0, "mods": {"knock_immune": 1.0}},
	"CL05_A13": {"t": "strike", "heal_lowest": true},
	"CL05_A14": {"t": "self_buff", "dur": 10.0, "mods": {"heavy_cut": 0.4}, "gcd": false},
	"CL05_A15": {"t": "ground", "radius": 3.0, "field": "ward", "dur": 6.0, "at_self": true, "mods": {"env_taken_pct": -0.15}},
	"CL05_A21": {"t": "aura", "mods": {"taken_pct": -0.04}},
	# CL06 Wildcaller (Bloom)
	"CL06_A01": {"t": "strike", "gain": 10.0},
	"CL06_A02": {"t": "strike", "root": 2.0},
	"CL06_A03": {"t": "ground", "radius": 4.0, "field": "hot", "dur": 5.0, "ticks": 5},
	"CL06_A04": {"t": "debuff_area", "radius": 10.0, "dur": 4.0, "mods": {"outgoing_pct": -0.1}},
	"CL06_A05": {"t": "cone", "radius": 8.0, "angle": 90.0, "interrupt": true},
	"CL06_A08": {"t": "dash", "dist": 5.0, "radius": 3.0, "hit_start": true, "slow": 4.0, "slow_pct": 0.3},
	"CL06_A09": {"t": "self_buff", "dur": 4.0, "mods": {"direct_cut": 0.25}},
	"CL06_A10": {"t": "heal", "seed": true, "dur": 15.0},
	"CL06_A11": {"t": "ground", "radius": 4.0, "field": "debuff", "dur": 6.0, "mods": {"ranged_out_pct": -0.15}},
	"CL06_A12": {"t": "strike", "slow": 2.0, "slow_pct": 0.3},
	"CL06_A13": {"t": "cleanse"},
	"CL06_A14": {"t": "strike", "rooted_pulse": 8.0},
	"CL06_A15": {"t": "ground", "radius": 5.0, "field": "ward", "dur": 6.0, "mods": {"env_taken_pct": -0.15}},
	"CL06_A21": {"t": "aura", "mods": {"heal_pct": 0.04}},
	# CL07 Artificer (Charge)
	"CL07_A01": {"t": "strike", "gain": 10.0},
	"CL07_A02": {"t": "summon", "kind": "sentry", "dur": 8.0, "every": 2.0, "first": 1.0},
	"CL07_A03": {"t": "heal", "reach": 8.0},
	"CL07_A04": {"t": "strike", "reach": 8.0, "interrupt": true},
	"CL07_A05": {"t": "self_buff", "dur": 8.0, "mods": {"device_pct": 0.2}},
	"CL07_A08": {"t": "summon", "kind": "mote", "dur": 5.0, "radius": 10.0},
	"CL07_A09": {"t": "dash", "dist": 5.0},
	"CL07_A10": {"t": "ground", "radius": 3.0, "dur": 3.0, "slow": 3.0, "slow_pct": 0.3},
	"CL07_A11": {"t": "recall", "refund": 0.5},
	"CL07_A12": {"t": "cone", "radius": 6.0, "angle": 90.0, "knock": 4.0},
	"CL07_A13": {"t": "ground", "radius": 5.0, "field": "ward", "dur": 6.0, "at_self": true, "mods": {"env_taken_pct": -0.15}},
	"CL07_A14": {"t": "rescue", "reach": 20.0, "move": false, "dur": 4.0, "cleanse": true},
	"CL07_A15": {"t": "multi", "chain": 8.0},
	"CL07_A21": {"t": "aura", "mods": {"cdr_pct": 0.03}},
}

## The node acting (tests set a stand-in); null = the player (group "player").
var caster: Node3D = null
## Test clock: milliseconds added to the wall clock (advance()).
var clock_offset_ms: int = 0
## Tests set 0 to check exact costs; the PROVISIONAL Flow recovery otherwise.
var regen_scale: float = 1.0
var classes: Dictionary = {}       ## CL01.. -> {name, resource, resource_max, starting_health, abilities[]}
var abilities: Dictionary = {}     ## CL01_A01 -> catalog row
var trainer_rows: Array = []
var events: Array = []             ## the newest EVENTS_MAX events (damage/heal/shield/status/move/...)
var casts: int = 0

var _gcd_until: int = 0
var _queued: Dictionary = {}       ## {id, target(WeakRef), at}
var _channel: Dictionary = {}      ## {id, end, reserved, target(WeakRef), point, from}
var _reserved: float = 0.0
var _scheduled: Array = []         ## [{at, fn: Callable}]
var _fields: Array = []            ## [{id, kind, pos, radius, until, next, tick_s, amount, mods, done}]
var _summons: Array = []           ## [{id, kind, node(WeakRef), until, next, every, amount, cost}]
var _primes: Dictionary = {}       ## primed ability id -> {until, by, rank}
var _reactive: Dictionary = {}     ## {id, until, coef}
var _shields: Dictionary = {}      ## node instance id -> [{amount, until, by}]
var _status: Dictionary = {}       ## node instance id -> {status id -> {until, mods, by}}
var _status_nodes: Dictionary = {} ## node instance id -> WeakRef
var _seeds: Dictionary = {}        ## node instance id -> {amount, until}
var _regen_ms: int = 0


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_PAUSABLE
	var d := _json(ABILITIES)
	classes = d.get("classes", {}) if d.get("classes") is Dictionary else {}
	for a: Variant in d.get("abilities", []):
		if a is Dictionary:
			abilities[str((a as Dictionary)["id"])] = a
	var v := _json(VENDORS)
	trainer_rows = v.get("trainers", []) if v.get("trainers") is Array else []
	_connect_later.call_deferred()


static func _json(p: String) -> Dictionary:
	if not FileAccess.file_exists(p):
		return {}
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	return v if v is Dictionary else {}


func _connect_later() -> void:
	var camp := _camp()
	if camp:
		if camp.has_method("register_command"):
			camp.call("register_command", &"class_change", _cmd_class_change)
		if camp.has_signal("profile_entered") and not camp.is_connected("profile_entered", _on_profile_entered):
			camp.connect("profile_entered", _on_profile_entered)
	var ads := _ads()
	if ads and ads.has_signal("class_level_up") and not ads.is_connected("class_level_up", _on_class_level_up):
		ads.connect("class_level_up", _on_class_level_up)


func _process(_delta: float) -> void:
	if active():
		tick()


# --- status and numbers ----------------------------------------------------------------------------------------------

func active() -> bool:
	var camp := _camp()
	return camp != null and bool(camp.call("is_active"))


func now_ms() -> int:
	return int(Time.get_unix_time_from_system() * 1000.0) + clock_offset_ms


## Tests: moves the clock forward and runs everything that fell due.
func advance(ms: int) -> void:
	clock_offset_ms += ms
	tick()


func _ads() -> Node:
	return get_node_or_null(^"/root/AdventureSkills")


func _camp() -> Node:
	return get_node_or_null(^"/root/Campaign")


func _uid() -> String:
	var camp := _camp()
	var u := str(camp.call("character_uid")) if camp and active() else ""
	if u == "":
		var ads := _ads()
		u = str(ads.call("active_uid")) if ads else "local"
	return u


func _crec() -> Dictionary:
	var ads := _ads()
	return ads.call("class_record", _uid()) if ads else {}


func class_id() -> String:
	return str(_crec().get("class_id", ""))


func class_info(cid: String = "") -> Dictionary:
	var c := cid if cid != "" else class_id()
	return classes.get(c, {}) if classes.get(c) is Dictionary else {}


func level() -> int:
	var ads := _ads()
	return maxi(int(ads.call("class_level", _uid())), 1) if ads else 1


## Canon class_level_book: base attack rating and maximum health of a class level (the same for all seven classes).
func attack_rating(lv: int = -1) -> float:
	var l := lv if lv > 0 else level()
	return ATTACK_BASE + ATTACK_PER_LEVEL * float(l - 1)


func max_health(lv: int = -1) -> float:
	var l := lv if lv > 0 else level()
	return HP_BASE + HP_PER_LEVEL * float(l - 1)


func ability(id: String) -> Dictionary:
	return abilities.get(id, {}) if abilities.get(id) is Dictionary else {}


func runner(id: String) -> Dictionary:
	return RUN.get(id, {}) if RUN.get(id) is Dictionary else {}


func resource_name() -> String:
	return str(class_info().get("resource", "Resolve"))


func resource_max() -> float:
	return float(class_info().get("resource_max", 100))


func resource() -> float:
	var c := _crec()
	if not c.has("resource"):
		c["resource"] = float(RESOURCE_START.get(resource_name(), 0.0))
	return float(c["resource"])


func set_resource(v: float) -> void:
	_crec()["resource"] = clampf(v, 0.0, resource_max())
	resource_changed.emit(resource(), resource_max())


func _gain(base: float) -> float:
	if base <= 0.0:
		return 0.0
	var before := resource()
	set_resource(before + base * (1.0 + _aura_mod("gain_pct")))
	return resource() - before


# --- class points and learning ----------------------------------------------------------------------------------------

## One class point at every even level (canon class_point_progression).
func points_total(lv: int = -1) -> int:
	var l := lv if lv > 0 else level()
	return floori(l / 2.0)


func ranks() -> Dictionary:
	var c := _crec()
	if not (c.get("ranks") is Dictionary):
		c["ranks"] = {}
	return c["ranks"]


func rank(id: String) -> int:
	var ab := ability(id)
	if ab.is_empty() or str(ab.get("class_id", "")) != class_id():
		return 0
	if str(ab.get("kind", "")) == "signature":
		return 1 if level() >= int(ab.get("level", 1)) else 0
	return int(ranks().get(id, 0))


func points_spent() -> int:
	var n := 0
	for k: String in ranks().keys():
		n += int(ranks()[k])
	return n


func points_free() -> int:
	return maxi(points_total() - points_spent(), 0)


## Learned (a tree rank bought) or granted (a signature at its level), for the current class only.
func knows(id: String) -> bool:
	return rank(id) >= 1


## The tree node is open at this level (not yet learned).
func available(id: String) -> bool:
	var ab := ability(id)
	return not ab.is_empty() and str(ab.get("class_id", "")) == class_id() and str(ab.get("kind", "")) == "tree" \
		and level() >= int(ab.get("level", 1))


## Spends one class point on a tree technique (one more rank). {"ok", "reason", "rank", "points_free"}.
func learn(id: String) -> Dictionary:
	if not active():
		return {"ok": false, "reason": "no_campaign"}
	var ab := ability(id)
	if ab.is_empty() or str(ab.get("class_id", "")) != class_id():
		return {"ok": false, "reason": "other_class"}
	if str(ab.get("kind", "")) != "tree":
		return {"ok": false, "reason": "signature"}
	if level() < int(ab.get("level", 1)):
		return {"ok": false, "reason": "level"}
	if rank(id) >= int(ab.get("ranks", 1)):
		return {"ok": false, "reason": "max_rank"}
	if points_free() <= 0:
		return {"ok": false, "reason": "no_points"}
	ranks()[id] = rank(id) + 1
	_touched()
	sync_bar()
	return {"ok": true, "reason": "", "rank": rank(id), "points_free": points_free()}


## Every technique of the current class the character can use now, in catalog order.
func known_abilities() -> Array[String]:
	var out: Array[String] = []
	for id: Variant in class_info().get("abilities", []):
		if knows(str(id)):
			out.append(str(id))
	return out


## Every technique open at this level (signatures granted, tree nodes available or learned).
func unlocked_abilities() -> Array[String]:
	var out: Array[String] = []
	for id: Variant in class_info().get("abilities", []):
		var ab := ability(str(id))
		if level() >= int(ab.get("level", 999)):
			out.append(str(id))
	return out


func sync_bar() -> void:
	var ads := _ads()
	if ads and ads.has_method("campaign_bar_sync") and active():
		ads.call("campaign_bar_sync", _uid())


func _touched() -> void:
	var ads := _ads()
	if ads and ads.has_method("_touched"):
		ads.call("_touched", _uid())


# --- cooldowns and the GCD --------------------------------------------------------------------------------------------

func _cooldowns() -> Dictionary:
	var c := _crec()
	if not (c.get("cooldown_ready_utc_ms") is Dictionary):
		c["cooldown_ready_utc_ms"] = {}
	return c["cooldown_ready_utc_ms"]


func ready_at(id: String) -> int:
	return int(_cooldowns().get(id, 0))


func cooldown_left(id: String) -> float:
	return maxf(float(ready_at(id) - now_ms()) / 1000.0, 0.0)


func gcd_left() -> float:
	return maxf(float(_gcd_until - now_ms()) / 1000.0, 0.0)


## Public (build-1-40 C0, for the HUD bridge): true when ability `id` triggers the global cooldown.
func uses_gcd(id: String) -> bool:
	return _on_gcd(id)


## Public (build-1-40 C0): ability `id`'s reach in metres.
func range_of(id: String) -> float:
	return _range(id)


## Public (build-1-40 C0): a copy of the running channel {id, end, reserved, target, point, from} ({} when none).
func channel_info() -> Dictionary:
	return _channel.duplicate()


func _on_gcd(id: String) -> bool:
	var ab := ability(id)
	if str(ab.get("activation_mode", "")) == "selected aura toggle":
		return false
	return bool(runner(id).get("gcd", true))


func _cooldown_ms(id: String) -> int:
	var cd := float(ability(id).get("cooldown_s", 0))
	return int(round(cd * 1000.0 / (1.0 + _aura_mod("cdr_pct"))))


# --- targets ----------------------------------------------------------------------------------------------------------

func caster_node() -> Node3D:
	if caster != null and is_instance_valid(caster):
		return caster
	return get_tree().get_first_node_in_group(&"player") as Node3D if is_inside_tree() else null


func _hp_host(n: Node) -> Node:
	if n == null:
		return null
	var cmb := n.get_node_or_null(^"combat")
	return cmb if cmb else n


func _alive(n: Node) -> bool:
	if n == null or not is_instance_valid(n):
		return false
	if n.has_method("is_alive"):
		return bool(n.call("is_alive"))
	var h := _hp_host(n)
	if h != n and h.has_method("is_alive"):
		return bool(h.call("is_alive"))
	return h.get("hp") == null or float(h.get("hp")) > 0.0


func is_hostile(n: Node) -> bool:
	return n != null and is_instance_valid(n) and n is Node3D and n != caster_node() and n.is_in_group(&"combat_target") \
		and n.has_method("take_hit") and not n.is_in_group(&"campaign_ally") and _alive(n)


func is_friendly(n: Node) -> bool:
	return n != null and is_instance_valid(n) and n is Node3D and (n == caster_node() or n.is_in_group(&"campaign_ally")) and _alive(n)


## The player's selected target (player_skills.target) when it is hostile.
func selected() -> Node3D:
	var c := caster_node()
	var sk := c.get_node_or_null(^"skills") if c else null
	var t: Variant = sk.get("target") if sk else null
	return t as Node3D if t is Node3D and is_hostile(t as Node3D) else null


func _hostiles() -> Array[Node3D]:
	var out: Array[Node3D] = []
	if not is_inside_tree():
		return out
	for n: Node in get_tree().get_nodes_in_group(&"combat_target"):
		if is_hostile(n):
			out.append(n as Node3D)
	return out


func _allies() -> Array[Node3D]:
	var out: Array[Node3D] = []
	var c := caster_node()
	if c and _alive(c):
		out.append(c)
	if is_inside_tree():
		for n: Node in get_tree().get_nodes_in_group(&"campaign_ally"):
			if n != c and is_friendly(n):
				out.append(n as Node3D)
	return out


static func _radius_of(n: Node) -> float:
	var r: Variant = n.get("hit_radius")
	return float(r) if r != null else 0.5


func _flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


func _facing() -> Vector3:
	var c := caster_node()
	if c == null:
		return Vector3.FORWARD
	var f := _flat(-c.global_transform.basis.z)
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


func _dist(a: Node3D, b: Node3D) -> float:
	return _flat(b.global_position - a.global_position).length()


func _in_reach(t: Node3D, reach: float) -> bool:
	var c := caster_node()
	return c != null and _dist(c, t) <= reach + _radius_of(t)


func _range(id: String) -> float:
	var sp := runner(id)
	if sp.has("reach"):
		return float(sp["reach"])
	var mode := str((ability(id).get("targeting", {}) as Dictionary).get("mode", ""))
	if mode == "friendly":
		return FRIENDLY_RANGE
	return float(ability(id).get("range_m", 3))


# --- using a technique -------------------------------------------------------------------------------------------------

## Why `id` cannot run now ("" = it can). target: an explicit target (null = the selected one / self).
func can_use(id: String, target: Node3D = null) -> String:
	if not active():
		return "no_campaign"
	var ab := ability(id)
	if ab.is_empty() or runner(id).is_empty():
		return "unknown"
	if str(ab.get("class_id", "")) != class_id():
		return "other_class"
	if not knows(id):
		return "locked"
	var c := caster_node()
	if c == null or not _alive(c):
		return "dead"
	if not _channel.is_empty():
		return "channeling"
	if _on_gcd(id) and gcd_left() > 0.0:
		return "gcd"
	if cooldown_left(id) > 0.0:
		return "cooldown"
	if resource() - _reserved < float(ab.get("cost", 0)) - 0.0001:
		return "resource"
	var mode := str((ab.get("targeting", {}) as Dictionary).get("mode", ""))
	if mode == "selected_hostile":
		var t := target if target != null else selected()
		if t == null or not is_hostile(t):
			return "no_target"
		if not _in_reach(t, _range(id)):
			return "out_of_range"
	elif mode == "friendly":
		var f := target if target != null and is_friendly(target) else c
		if not _in_reach(f, _range(id)):
			return "out_of_range"
	return ""


## Runs a class technique: validate, reserve, commit (cost once, cooldown deadline, GCD), then resolve as one
## campaign event. An ability asked for in the last 0.15 s of the GCD is queued and fires when the GCD ends.
## {"ok", "reason", "id", "cast", "cost", "commit_ms", "ready_at_ms", "events", "queued", "channel"}.
func use(id: String, target: Node3D = null) -> Dictionary:
	var why := can_use(id, target)
	if why == "gcd" and gcd_left() <= QUEUE_S + 0.0001:
		_queued = {"id": id, "target": weakref(target) if target else null, "at": now_ms()}
		return {"ok": true, "queued": true, "id": id, "reason": ""}
	if why != "":
		return {"ok": false, "reason": why, "id": id}
	var ab := ability(id)
	var sp := runner(id)
	var cost := float(ab.get("cost", 0))
	casts += 1
	var cast := "%s#%d" % [id, casts]
	var ctx := {"id": id, "cast": cast, "events": [], "n": 0, "target": _resolve_target(id, target)}
	if _on_gcd(id):
		_gcd_until = now_ms() + int(GCD_S * 1000.0)
	_present(sp)
	if float(sp.get("channel", 0.0)) > 0.0:
		_reserved += cost
		var c := caster_node()
		_channel = {"id": id, "cast": cast, "end": now_ms() + int(float(sp["channel"]) * 1000.0), "reserved": cost,
			"ctx": ctx, "from": c.global_position if c else Vector3.ZERO}
		_event(ctx, "channel", null, float(sp["channel"]))
		var out := {"ok": true, "reason": "", "id": id, "cast": cast, "cost": cost, "channel": true, "commit_ms": -1,
			"ready_at_ms": ready_at(id), "events": ctx["events"], "queued": false}
		ability_used.emit(id, out)
		return out
	var commit := _commit(id, cost)
	_resolve(id, ctx)
	var res := {"ok": true, "reason": "", "id": id, "cast": cast, "cost": cost, "channel": false, "commit_ms": commit,
		"ready_at_ms": ready_at(id), "events": ctx["events"], "queued": false}
	ability_used.emit(id, res)
	return res


## Cancels a channel before it commits: the reservation is released, nothing is spent, no cooldown starts.
func cancel_channel() -> bool:
	if _channel.is_empty():
		return false
	_reserved = maxf(_reserved - float(_channel.get("reserved", 0.0)), 0.0)
	_channel = {}
	return true


func channeling() -> String:
	return str(_channel.get("id", ""))


func _commit(id: String, cost: float) -> int:
	var t := now_ms()
	if cost > 0.0:
		set_resource(resource() - cost)
	var cd := _cooldown_ms(id)
	_cooldowns()[id] = t + cd if cd > 0 else 0
	var cmb := _hp_host(caster_node())
	if cmb and cmb.has_method("mark_combat"):
		cmb.call("mark_combat")
	return t


func _resolve_target(id: String, target: Node3D) -> Node3D:
	var mode := str((ability(id).get("targeting", {}) as Dictionary).get("mode", ""))
	if mode == "friendly":
		return target if target != null and is_friendly(target) else caster_node()
	if mode in ["self", "self_aura", "self_modifier"] and str(runner(id).get("t", "")) in ["heal", "shield", "self_buff", "aura", "prime"]:
		return caster_node()
	if target != null and is_hostile(target):
		return target
	return selected()


func _present(sp: Dictionary) -> void:
	var cmb := _hp_host(caster_node())
	if cmb == null or not cmb.has_method("present"):
		return
	var t := str(sp.get("t", ""))
	if t in ["cone", "charge", "ground", "line"]:
		cmb.call("present", "heavy")
	elif t in ["strike", "multi"]:
		cmb.call("present", "light")


## The auto-attack (player_combat.light in an adventure): the class's level-1 technique on the selected target,
## through the same GCD (canon: "Auto-attack repeats this ability through the same 1.5 s cadence").
func auto_attack() -> bool:
	for id: Variant in class_info().get("abilities", []):
		var ab := ability(str(id))
		if int(ab.get("level", 0)) == 1 and str(ab.get("kind", "")) == "signature":
			return bool(use(str(id)).get("ok", false))
	return false


func _resolve(id: String, ctx: Dictionary) -> void:
	var sp := runner(id)
	match str(sp.get("t", "")):
		"strike":
			_do_strike(id, sp, ctx)
		"multi":
			_do_multi(id, sp, ctx)
		"cone":
			_do_cone(id, sp, ctx, caster_node().global_position, _facing())
		"line":
			_do_line(id, sp, ctx)
		"ground":
			_do_ground(id, sp, ctx)
		"self_buff":
			_do_self_buff(id, sp, ctx)
		"debuff":
			_do_debuff(id, sp, ctx)
		"debuff_area":
			for h: Node3D in _hostiles():
				if _dist(caster_node(), h) <= float(sp.get("radius", 10.0)) + _radius_of(h):
					_add_status(h, id, float(sp.get("dur", 4.0)), sp.get("mods", {}), ctx)
		"heal":
			_do_heal(id, sp, ctx)
		"shield":
			var who: Node3D = ctx["target"]
			if bool(sp.get("self", false)) or who == null:
				who = caster_node()
			_add_shield(who, _scaled(id, 1.0) * (1.0 + _aura_mod("heal_pct")), float(sp.get("dur", 4.0)), ctx)
		"rescue":
			_do_rescue(id, sp, ctx)
		"cleanse":
			_cleanse(ctx["target"], ctx)
		"dash":
			_do_dash(id, sp, ctx)
		"charge":
			_do_charge(id, sp, ctx)
		"summon":
			_do_summon(id, sp, ctx)
		"recall":
			_do_recall(id, sp, ctx)
		"aura":
			_do_aura(id, ctx)
		"reactive":
			_reactive = {"id": id, "until": now_ms() + int(float(sp.get("window", 0.5)) * 1000.0)}
			_event(ctx, "window", caster_node(), float(sp.get("window", 0.5)))
		"prime":
			_primes[str(sp["primes"])] = {"until": now_ms() + int(PRIME_S * 1000.0), "by": id}
			_event(ctx, "prime", caster_node(), PRIME_S)


# --- damage and the effect types --------------------------------------------------------------------------------------

func rank_mult(id: String) -> float:
	return 1.0 + RANK_STEP * float(maxi(rank(id) - 1, 0))


## attack rating x coefficient x invested-rank bonus x the caster's own buffs (no target modifiers).
func _scaled(id: String, share: float) -> float:
	var atk := attack_rating() * (1.0 + _self_mod("attack_pct"))
	return atk * float(ability(id).get("coefficient", 0.0)) * share * rank_mult(id)


## Outgoing damage of `id` against `t`, with the aura, marks and the target's own statuses (marks are consumed).
func _outgoing(id: String, share: float, t: Node3D) -> float:
	var mult := 1.0 + _aura_mod("damage_pct") + _status_sum(t, "taken_pct")
	var marks: Dictionary = _status.get(t.get_instance_id(), {})
	for sid: String in marks.keys():
		var st: Dictionary = marks[sid]
		var mods: Dictionary = st.get("mods", {})
		if mods.has("mark_bonus") and str(ability(id).get("class_id", "")) == "CL02" and float(ability(id).get("range_m", 3)) <= 3.0 \
				and id != str(st.get("by", "")):
			mult += float(mods["mark_bonus"])
			marks.erase(sid)
		elif mods.has("prey_bonus"):
			mult += float(mods["prey_bonus"]) + _aura_mod("prey_aura_pct")
			st["charges"] = int(st.get("charges", int(mods.get("charges", 1)))) - 1
			if int(st["charges"]) <= 0:
				marks.erase(sid)
	return _scaled(id, share) * maxf(mult, 0.0)


func _deal(t: Node3D, amount: float, id: String, ctx: Dictionary, sp: Dictionary) -> bool:
	if t == null or not is_hostile(t) or amount <= 0.0:
		return false
	var c := caster_node()
	ctx["n"] = int(ctx["n"]) + 1
	var dir := _flat(t.global_position - c.global_position).normalized() if c else Vector3.FORWARD
	var hit := {"amount": amount, "kind": "ability", "ability": id, "source": c, "point": t.global_position + Vector3.UP,
		"dir": dir, "knockback": float(sp.get("knock", 0.0)), "stagger": float(sp.get("stagger", 0.0)), "element": "",
		"campaign_event": "%s:%d" % [str(ctx["cast"]), int(ctx["n"])]}
	t.call("take_hit", hit)
	_event(ctx, "damage", t, amount)
	ability_hit.emit(t, hit)
	var cmb := _hp_host(c)
	if cmb and cmb.has_method("show_number"):
		cmb.call("show_number", t.global_position + Vector3.UP * 1.4, amount, "light")
	if bool(sp.get("interrupt", false)):
		_interrupt(t, ctx)
	if float(sp.get("root", 0.0)) > 0.0:
		_add_status(t, id + ":root", float(sp["root"]), {"root": 1.0}, ctx)
	if float(sp.get("slow", 0.0)) > 0.0:
		_add_status(t, id + ":slow", float(sp["slow"]), {"slow": float(sp.get("slow_pct", 0.25))}, ctx)
	if float(sp.get("pull", 0.0)) > 0.0 and c:
		if _is_boss(t):
			_add_status(t, id + ":mark", 4.0, {"taken_pct": 0.1}, ctx)
		else:
			var gap := _dist(c, t)
			var move := minf(float(sp["pull"]), maxf(gap - 1.5, 0.0))
			t.global_position -= dir * move
			_event(ctx, "pull", t, move)
	return true


static func _is_boss(t: Node) -> bool:
	return bool(t.get("is_boss")) if t.get("is_boss") != null else t.has_meta(&"boss")


func _interrupt(t: Node3D, ctx: Dictionary) -> void:
	if t.has_method("interrupt"):
		t.call("interrupt")
	_add_status(t, "interrupted", 0.5, {"interrupted": 1.0}, ctx)


func _do_strike(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var t: Node3D = ctx["target"]
	var hits := maxi(int(sp.get("hits", 1)), 1)
	var ticks := int(sp.get("ticks", 0))
	if ticks > 0:   # damage over time: the coefficient spread over 1 s ticks
		_add_status(t, id + ":dot", float(ticks), {"dot": 1.0}, ctx)
		for i: int in ticks:
			var tw: WeakRef = weakref(t)
			var amt := _outgoing(id, 1.0 / float(ticks), t)
			_later((i + 1) * 1000, func() -> void:
				var tt: Node3D = tw.get_ref() as Node3D
				if tt and _has_status(tt, id + ":dot"):
					_deal(tt, amt, id, ctx, {}))
		return
	var landed := 0
	for i: int in hits:
		if _deal(t, _outgoing(id, 1.0 / float(hits), t), id, ctx, sp if i == hits - 1 else {}):
			landed += 1
	if landed == hits:
		_event(ctx, "gain", caster_node(), _gain(float(sp.get("gain", 0.0))))
	if sp.has("mods") and landed > 0:
		_add_status(t, id, float(sp.get("dur", 6.0)), sp["mods"], ctx)
	if bool(sp.get("heal_lowest", false)) and landed > 0:
		var low: Node3D = null
		for a: Node3D in _allies():
			if low == null or _hp_frac(a) < _hp_frac(low):
				low = a
		_heal(low, _scaled(id, 1.0) * (1.0 + _aura_mod("heal_pct")), ctx)
	if float(sp.get("rooted_pulse", 0.0)) > 0.0:   # Waking Roots: the snares this caster holds pulse once more
		for h: Node3D in _hostiles():
			if h != t and _dist(t, h) <= float(sp["rooted_pulse"]) and _status_sum(h, "root") > 0.0:
				_deal(h, _outgoing(id, 1.0, h), id, ctx, {})


func _do_multi(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var t: Node3D = ctx["target"]
	var cap := maxi(int(ability(id).get("max_targets", 2)), 1)
	var hit: Array[Node3D] = [t]
	_deal(t, _outgoing(id, 1.0, t), id, ctx, sp)
	var others := _hostiles()
	others.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(t, a) < _dist(t, b))
	for h: Node3D in others:
		if hit.size() >= cap:
			break
		if not hit.has(h) and _dist(t, h) <= float(sp.get("chain", 8.0)):
			hit.append(h)
			_deal(h, _outgoing(id, 1.0, h), id, ctx, sp)


func _do_cone(id: String, sp: Dictionary, ctx: Dictionary, from: Vector3, fwd: Vector3) -> void:
	var cap := maxi(int(ability(id).get("max_targets", 5)), 1)
	var got: Array[Node3D] = []
	for h: Node3D in _hostiles():
		var to := _flat(h.global_position - from)
		if to.length() > float(sp.get("radius", 3.0)) + _radius_of(h):
			continue
		if to.length() > 0.05 and rad_to_deg(fwd.angle_to(to.normalized())) > float(sp.get("angle", 90.0)) * 0.5:
			continue
		got.append(h)
	got.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _flat(a.global_position - from).length() < _flat(b.global_position - from).length())
	for i: int in mini(got.size(), cap):
		_deal(got[i], _outgoing(id, 1.0, got[i]), id, ctx, sp)
	# Aftershock (a prime on this technique): a second pulse in the same place one second later
	var pr: Dictionary = _primes.get(id, {})
	if not pr.is_empty() and int(pr.get("until", 0)) >= now_ms():
		_primes.erase(id)
		var by := str(pr["by"])
		var bsp := sp.duplicate()
		bsp.erase("interrupt")
		_event(ctx, "primed", caster_node(), float(runner(by).get("delay", 1.0)))
		var pctx := {"id": by, "cast": str(ctx["cast"]) + "+" + by, "events": ctx["events"], "n": 0, "target": null}
		_later(int(float(runner(by).get("delay", 1.0)) * 1000.0), func() -> void:
			var cnt := 0
			for h: Node3D in _hostiles():
				var to := _flat(h.global_position - from)
				if cnt < cap and to.length() <= float(bsp.get("radius", 3.0)) + _radius_of(h) and (to.length() <= 0.05 or rad_to_deg(fwd.angle_to(to.normalized())) <= float(bsp.get("angle", 90.0)) * 0.5):
					cnt += 1
					_deal(h, _outgoing(by, 1.0, h), by, pctx, {}))


func _do_line(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var c := caster_node()
	var fwd := _facing()
	var cap := maxi(int(ability(id).get("max_targets", 3)), 1)
	var got: Array[Node3D] = []
	for h: Node3D in _hostiles():
		var to := _flat(h.global_position - c.global_position)
		var along := to.dot(fwd)
		var side := (to - fwd * along).length()
		if along >= 0.0 and along <= float(sp.get("length", 12.0)) + _radius_of(h) and side <= float(sp.get("width", 1.5)) * 0.5 + _radius_of(h):
			got.append(h)
	got.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _dist(c, a) < _dist(c, b))
	for i: int in mini(got.size(), cap):
		_deal(got[i], _outgoing(id, 1.0, got[i]), id, ctx, sp)


func _ground_point(id: String, sp: Dictionary, ctx: Dictionary) -> Vector3:
	var c := caster_node()
	if bool(sp.get("at_self", false)):
		return c.global_position
	var t: Node3D = ctx["target"]
	if t and is_hostile(t) and _in_reach(t, _range(id)):
		return t.global_position
	return c.global_position + _facing() * minf(_range(id), 6.0)


func _do_ground(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var p := _ground_point(id, sp, ctx)
	var kind := str(sp.get("field", ""))
	var r := float(sp.get("radius", 3.0))
	if kind == "":   # an instant area: damage (if any) and statuses on the hostiles inside now
		var cap := maxi(int(ability(id).get("max_targets", 5)), 1)
		var n := 0
		for h: Node3D in _hostiles():
			if n >= cap or _flat(h.global_position - p).length() > r + _radius_of(h):
				continue
			n += 1
			if float(ability(id).get("coefficient", 0.0)) > 0.0:
				_deal(h, _outgoing(id, 1.0, h), id, ctx, sp)
			elif sp.has("mods"):
				_add_status(h, id, float(sp.get("dur", 4.0)), sp["mods"], ctx)
		_event(ctx, "area", null, r)
		return
	var ticks := maxi(int(sp.get("ticks", 0)), 0)
	var f := {"id": id, "kind": kind, "pos": p, "radius": r, "until": now_ms() + int(float(sp.get("dur", 4.0)) * 1000.0),
		"next": now_ms() + 1000, "mods": sp.get("mods", {}), "ctx": ctx, "sp": sp,
		"amount": _scaled(id, 1.0 / float(ticks)) if ticks > 0 else 0.0}
	_fields.append(f)
	_event(ctx, "field", null, float(sp.get("dur", 4.0)))
	if kind == "trap":
		_tick_field(f, now_ms())


func _do_self_buff(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var c := caster_node()
	if float(sp.get("restore", 0.0)) > 0.0:
		_event(ctx, "gain", c, _gain(float(sp["restore"])))
	if float(sp.get("dur", 0.0)) > 0.0:
		_add_status(c, id, float(sp["dur"]), sp.get("mods", {}), ctx)


func _do_debuff(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var t: Node3D = ctx["target"]
	if t == null:
		return
	if bool(sp.get("interrupt", false)):
		_interrupt(t, ctx)
	_add_status(t, id, float(sp.get("dur", 5.0)), sp.get("mods", {}), ctx)


func _do_heal(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var amount := _scaled(id, 1.0) * (1.0 + _aura_mod("heal_pct"))
	if bool(sp.get("seed", false)):
		var t: Node3D = ctx["target"]
		_seeds[t.get_instance_id()] = {"amount": amount, "until": now_ms() + int(float(sp.get("dur", 15.0)) * 1000.0), "ctx": ctx}
		_status_nodes[t.get_instance_id()] = weakref(t)
		_event(ctx, "seed", t, amount)
		return
	if float(sp.get("radius", 0.0)) > 0.0:
		var who: Array[Node3D] = []
		for a: Node3D in _allies():
			if _dist(caster_node(), a) <= float(sp["radius"]):
				who.append(a)
		who.sort_custom(func(a: Node3D, b: Node3D) -> bool: return _hp_frac(a) < _hp_frac(b))
		for i: int in mini(who.size(), int(sp.get("allies", 4)) + 1):
			_heal(who[i], amount, ctx)
		return
	_heal(ctx["target"], amount, ctx)


func _do_rescue(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var c := caster_node()
	var ally: Node3D = ctx["target"]
	if bool(sp.get("move", false)) and ally and ally != c:
		var dir := _flat(ally.global_position - c.global_position)
		if dir.length() > 1.5:
			_move_caster(ally.global_position - dir.normalized() * 1.2, ctx)
	var amount := _scaled(id, 1.0) * (1.0 + _aura_mod("heal_pct"))
	_add_shield(c, amount, float(sp.get("dur", 4.0)), ctx)
	if ally and ally != c:
		_add_shield(ally, amount, float(sp.get("dur", 4.0)), ctx)
	if bool(sp.get("cleanse", false)):
		_cleanse(ally if ally else c, ctx)


func _do_dash(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var c := caster_node()
	var from := c.global_position
	var dir := _facing()
	if bool(sp.get("back", false)):
		dir = -dir
	elif bool(sp.get("side", false)):
		dir = dir.cross(Vector3.UP).normalized()
	if bool(sp.get("hit_start", false)):   # Vine Step: the field it leaves behind hits and slows once
		for h: Node3D in _hostiles():
			if _flat(h.global_position - from).length() <= float(sp.get("radius", 3.0)) + _radius_of(h):
				_deal(h, _outgoing(id, 1.0, h), id, ctx, sp)
	elif sp.has("mods"):
		for h: Node3D in _hostiles():
			if _flat(h.global_position - from).length() <= float(sp.get("radius", 4.0)) + _radius_of(h):
				_add_status(h, id, float(sp.get("dur", 1.0)), sp["mods"], ctx)
	_move_caster(from + dir * float(sp.get("dist", 5.0)), ctx)


func _do_charge(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var c := caster_node()
	var t: Node3D = ctx["target"]
	if t != null and not _in_reach(t, float(sp.get("reach", 8.0))):
		t = null
	if t == null:   # Anchored Step with nothing selected (or too far): a short advance
		_move_caster(c.global_position + _facing() * float(sp.get("dist", 4.0)), ctx)
		if sp.has("mods"):
			_add_status(c, id, float(sp.get("dur", 1.0)), sp["mods"], ctx)
		return
	var dir := _flat(t.global_position - c.global_position)
	dir = dir.normalized() if dir.length() > 0.01 else _facing()
	var stop := t.global_position + dir * (_radius_of(t) + 1.0) if bool(sp.get("cross", false)) else t.global_position - dir * (_radius_of(t) + 1.0)
	var delay := _move_caster(stop, ctx)
	if sp.has("mods"):
		_add_status(c, id, float(sp.get("dur", 1.0)), sp["mods"], ctx)
	var hit := func() -> void:
		if float(sp.get("radius", 0.0)) > 0.0:   # Meteor Dive: a small impact around the landing
			var cap := maxi(int(ability(id).get("max_targets", 5)), 1)
			var n := 0
			for h: Node3D in _hostiles():
				if n < cap and _flat(h.global_position - t.global_position).length() <= float(sp["radius"]) + _radius_of(h):
					n += 1
					_deal(h, _outgoing(id, 1.0, h), id, ctx, sp)
		else:
			_deal(t, _outgoing(id, 1.0, t), id, ctx, sp)
	if delay <= 0:
		hit.call()
	else:
		_later(delay, hit)


func _do_summon(id: String, sp: Dictionary, ctx: Dictionary) -> void:
	var kind := str(sp.get("kind", ""))
	var c := caster_node()
	var p := _ground_point(id, sp, ctx) if kind == "mote" else c.global_position + _facing() * 1.5
	if kind == "sentry":   # one class sentry at a time
		for s: Dictionary in _summons.duplicate():
			if str(s["kind"]) == "sentry":
				_end_summon(s)
	var node := _standin(kind, p)
	var sm := {"id": id, "kind": kind, "node": weakref(node) if node else null, "pos": p, "start": now_ms(),
		"until": now_ms() + int(float(sp.get("dur", 6.0)) * 1000.0), "cost": float(ability(id).get("cost", 0)), "ctx": ctx}
	if kind == "sentry":
		sm["next"] = now_ms() + int(float(sp.get("first", 1.0)) * 1000.0)
		sm["every"] = float(sp.get("every", 2.0))
	elif kind == "mote":
		for h: Node3D in _hostiles():
			if _flat(h.global_position - p).length() <= float(sp.get("radius", 10.0)) + _radius_of(h):
				_add_status(h, id, 6.0, {"revealed": 1.0}, ctx)
	_summons.append(sm)
	_event(ctx, "summon", node, float(sp.get("dur", 6.0)))


func _do_recall(_id: String, sp: Dictionary, ctx: Dictionary) -> void:
	for s: Dictionary in _summons.duplicate():
		if str(s["kind"]) == "sentry":
			var total := maxf(float(int(s["until"]) - int(s["start"])), 1.0)
			var left := clampf(float(int(s["until"]) - now_ms()) / total, 0.0, 1.0)
			_event(ctx, "gain", caster_node(), _gain(float(s["cost"]) * left * float(sp.get("refund", 0.5))))
			_end_summon(s)
			return
	_event(ctx, "recall", caster_node(), 0.0)


## One selected class aura per caster: using it again turns it off; a different one replaces it.
func _do_aura(id: String, ctx: Dictionary) -> void:
	var c := _crec()
	if str(c.get("aura", "")) == id:
		c["aura"] = ""
		_event(ctx, "aura_off", caster_node(), 0.0)
	else:
		c["aura"] = id
		_event(ctx, "aura_on", caster_node(), 0.0)


func aura() -> String:
	return str(_crec().get("aura", ""))


func _aura_mod(key: String) -> float:
	var a := aura()
	if a == "" or not knows(a):
		return 0.0
	return float((runner(a).get("mods", {}) as Dictionary).get(key, 0.0))


# --- movement -----------------------------------------------------------------------------------------------------------

## Moves the caster (a swept, collision-limited push for the player; a plain move for a stand-in). The ms it takes.
func _move_caster(to: Vector3, ctx: Dictionary) -> int:
	var c := caster_node()
	var from := c.global_position
	var target := Vector3(to.x, from.y, to.z)
	if c is CharacterBody3D and c.get("forced_velocity") != null and c.is_inside_tree():
		var space := c.get_world_3d().direct_space_state
		var q := PhysicsRayQueryParameters3D.create(from + Vector3.UP * 0.8, target + Vector3.UP * 0.8)
		q.exclude = [(c as CharacterBody3D).get_rid()]
		q.collision_mask = (c as CharacterBody3D).collision_mask
		var hit := space.intersect_ray(q)
		if not hit.is_empty():   # walls stay solid: stop short of the first collision
			var hp: Vector3 = hit["position"]
			target = from + _flat(hp - from) - _flat(hp - from).normalized() * 0.5
		var v := _flat(target - from)
		var secs := clampf(v.length() / 12.0, 0.05, 1.0)
		c.set("forced_velocity", v / secs)
		c.set("forced_left", secs)
		_event(ctx, "move", c, v.length())
		return int(secs * 1000.0)
	c.global_position = target
	_event(ctx, "move", c, _flat(target - from).length())
	return 0


# --- health, shields, statuses ----------------------------------------------------------------------------------------

func _hp_frac(n: Node3D) -> float:
	var h := _hp_host(n)
	if h == null or h.get("hp") == null:
		return 1.0
	return float(h.get("hp")) / maxf(float(h.get("max_hp")) if h.get("max_hp") != null else 1.0, 1.0)


func _heal(n: Node3D, amount: float, ctx: Dictionary) -> float:
	if n == null or amount <= 0.0 or not _alive(n):
		return 0.0
	var h := _hp_host(n)
	var got := 0.0
	if h.has_method("campaign_heal"):
		got = float(h.call("campaign_heal", amount))
	elif h.get("hp") != null:
		var hp := float(h.get("hp"))
		var mx := float(h.get("max_hp")) if h.get("max_hp") != null else hp + amount
		got = clampf(amount, 0.0, maxf(mx - hp, 0.0))
		h.set("hp", hp + got)
	_event(ctx, "heal", n, amount)
	return got


func _add_shield(n: Node3D, amount: float, dur: float, ctx: Dictionary) -> void:
	if n == null:
		return
	var k := n.get_instance_id()
	if not _shields.has(k):
		_shields[k] = []
	(_shields[k] as Array).append({"amount": amount, "until": now_ms() + int(dur * 1000.0), "by": str(ctx["id"])})
	_status_nodes[k] = weakref(n)
	_event(ctx, "shield", n, amount)


func shield_total(n: Node3D) -> float:
	var t := 0.0
	if n == null:
		return t
	for s: Dictionary in _shields.get(n.get_instance_id(), []):
		if int(s["until"]) > now_ms():
			t += float(s["amount"])
	return t


func _add_status(n: Node3D, sid: String, dur: float, mods: Variant, ctx: Dictionary) -> void:
	if n == null or dur <= 0.0:
		return
	var k := n.get_instance_id()
	if not _status.has(k):
		_status[k] = {}
	var md: Dictionary = (mods as Dictionary).duplicate() if mods is Dictionary else {}
	(_status[k] as Dictionary)[sid] = {"until": now_ms() + int(dur * 1000.0), "mods": md, "by": str(ctx.get("id", "")),
		"charges": int(md.get("charges", 1))}
	_status_nodes[k] = weakref(n)
	_publish_status(n)
	_event(ctx, "status:" + sid, n, dur)


func has_status(n: Node3D, sid: String) -> bool:
	return _has_status(n, sid)


func _has_status(n: Node3D, sid: String) -> bool:
	if n == null:
		return false
	var st: Dictionary = (_status.get(n.get_instance_id(), {}) as Dictionary).get(sid, {})
	return not st.is_empty() and int(st["until"]) > now_ms()


func _status_sum(n: Node3D, key: String) -> float:
	var t := 0.0
	if n == null:
		return t
	var all: Dictionary = _status.get(n.get_instance_id(), {})
	for sid: String in all.keys():
		var st: Dictionary = all[sid]
		if int(st["until"]) > now_ms():
			t += float((st["mods"] as Dictionary).get(key, 0.0))
	return t


func _self_mod(key: String) -> float:
	return _status_sum(caster_node(), key)


## Other systems (creature AI, B4) read node.get_meta("campaign_status") = {status id: {until_ms, mods}}.
func _publish_status(n: Node3D) -> void:
	var out := {}
	var all: Dictionary = _status.get(n.get_instance_id(), {})
	for sid: String in all.keys():
		var st: Dictionary = all[sid]
		if int(st["until"]) > now_ms():
			out[sid] = {"until_ms": int(st["until"]), "mods": st["mods"]}
	n.set_meta(&"campaign_status", out)


func _cleanse(n: Node3D, ctx: Dictionary) -> void:
	if n == null:
		return
	var all: Dictionary = _status.get(n.get_instance_id(), {})
	for sid: String in all.keys():
		var mods: Dictionary = (all[sid] as Dictionary)["mods"]
		if mods.has("root") or mods.has("slow") or mods.has("dot"):
			all.erase(sid)
			_publish_status(n)
			_event(ctx, "cleanse", n, 1.0)
			return
	_event(ctx, "cleanse", n, 0.0)


## Damage arriving at the player in an adventure (player_combat.take_hit): reactive windows, guards, shields, wards,
## auras and the attacker's own weakening statuses. Returns what is left to take.
func incoming(hit: Dictionary, amount: float) -> float:
	var c := caster_node()
	if c == null or amount <= 0.0:
		return amount
	var src: Variant = hit.get("source")
	var src3: Node3D = src as Node3D if src is Node3D and is_instance_valid(src) else null
	var frontal := true
	if src3:
		var to := _flat(src3.global_position - c.global_position)
		frontal = to.length() < 0.05 or rad_to_deg(_facing().angle_to(to.normalized())) <= 60.0
	var spell := str(hit.get("kind", "")) in ["spell", "projectile", "magic"]
	var a := amount
	# a reactive window (Shield Turn, Palm Reversal): the first eligible close hit is blocked and countered once
	if not _reactive.is_empty() and int(_reactive["until"]) >= now_ms() and src3 and not spell:
		var rid := str(_reactive["id"])
		var rsp := runner(rid)
		if _dist(c, src3) <= float(rsp.get("reach", 3.0)) + _radius_of(src3) and (frontal or not bool(rsp.get("frontal", true))):
			_reactive = {}
			var ctx := {"id": rid, "cast": "%s#counter%d" % [rid, casts], "events": [], "n": 0, "target": src3}
			_event(ctx, "block", c, a)
			if is_hostile(src3):
				_deal(src3, _outgoing(rid, 1.0, src3), rid, ctx, {})
			return 0.0
	if src3:
		a *= maxf(1.0 + _status_sum(src3, "outgoing_pct") + (_status_sum(src3, "ranged_out_pct") if spell else 0.0), 0.0)
	if frontal:
		a *= 1.0 - _self_mod("frontal_cut")
	a *= 1.0 - _self_mod("direct_cut")
	a *= maxf(1.0 + _aura_mod("taken_pct") + _ward_mod(c, "taken_pct") + _self_mod("taken_pct"), 0.0)
	if bool(hit.get("area", false)):
		a *= maxf(1.0 + _ward_mod(c, "area_taken_pct"), 0.0)
	if str(hit.get("element", "")) != "" and not hit.has("source"):
		a *= maxf(1.0 + _ward_mod(c, "env_taken_pct"), 0.0)
	if spell and _consume_status(c, "spell_cut"):
		a *= 1.0 - 0.4
	if a >= max_health() * 0.1 and _consume_status(c, "heavy_cut"):
		a *= 1.0 - 0.4
	# shields absorb what is left
	for s: Dictionary in _shields.get(c.get_instance_id(), []):
		if a <= 0.0:
			break
		if int(s["until"]) > now_ms() and float(s["amount"]) > 0.0:
			var take := minf(float(s["amount"]), a)
			s["amount"] = float(s["amount"]) - take
			a -= take
	# Seed of Return: the next significant hit triggers the stored heal
	var sd: Dictionary = _seeds.get(c.get_instance_id(), {})
	if not sd.is_empty() and int(sd["until"]) >= now_ms() and a >= max_health() * 0.1:
		_seeds.erase(c.get_instance_id())
		var hctx: Dictionary = sd["ctx"]
		_later(0, func() -> void: _heal(c, float(sd["amount"]), hctx))
	return maxf(a, 0.0)


func knock_immune() -> bool:
	return _self_mod("knock_immune") > 0.0


func _consume_status(n: Node3D, key: String) -> bool:
	var all: Dictionary = _status.get(n.get_instance_id(), {})
	for sid: String in all.keys():
		var st: Dictionary = all[sid]
		if int(st["until"]) > now_ms() and (st["mods"] as Dictionary).has(key):
			all.erase(sid)
			return true
	return false


func _ward_mod(n: Node3D, key: String) -> float:
	var t := 0.0
	for f: Dictionary in _fields:
		if str(f["kind"]) == "ward" and int(f["until"]) > now_ms() and _flat(n.global_position - (f["pos"] as Vector3)).length() <= float(f["radius"]):
			t += float((f["mods"] as Dictionary).get(key, 0.0))
	return t


# --- the clock -----------------------------------------------------------------------------------------------------------

func _later(ms: int, fn: Callable) -> void:
	_scheduled.append({"at": now_ms() + ms, "fn": fn})


## Runs everything due: resource recovery, the channel, scheduled hits, fields, summons, the queued technique.
func tick() -> void:
	var t := now_ms()
	if not active():
		_regen_ms = t
		return
	if _regen_ms == 0:
		_regen_ms = t
	var reg := float(RESOURCE_REGEN.get(resource_name(), 0.0)) * regen_scale
	if reg > 0.0 and t > _regen_ms and resource() < resource_max():
		set_resource(resource() + reg * float(t - _regen_ms) / 1000.0)
	_regen_ms = t
	if not _channel.is_empty() and int(_channel["end"]) <= t:
		var ch := _channel
		_channel = {}
		_reserved = maxf(_reserved - float(ch["reserved"]), 0.0)
		var cid := str(ch["id"])
		_commit(cid, float(ch["reserved"]))
		var ctx: Dictionary = ch["ctx"]
		ctx["commit_ms"] = t
		_resolve(cid, ctx)
		ability_used.emit(cid, {"ok": true, "id": cid, "cast": ch["cast"], "commit_ms": t, "ready_at_ms": ready_at(cid), "events": ctx["events"]})
	var due: Array = []
	for sc: Dictionary in _scheduled:
		if int(sc["at"]) <= t:
			due.append(sc)
	for sc: Dictionary in due:
		_scheduled.erase(sc)
		(sc["fn"] as Callable).call()
	for f: Dictionary in _fields.duplicate():
		_tick_field(f, t)
	for s: Dictionary in _summons.duplicate():
		_tick_summon(s, t)
	for k: int in _status.keys():
		var all: Dictionary = _status[k]
		var gone := false
		for sid: String in all.keys():
			if int((all[sid] as Dictionary)["until"]) <= t:
				all.erase(sid)
				gone = true
		var wr: WeakRef = _status_nodes.get(k)
		var n: Node3D = wr.get_ref() as Node3D if wr else null
		if gone and n:
			_publish_status(n)
		if all.is_empty():
			_status.erase(k)
	if not _queued.is_empty() and gcd_left() <= 0.0:
		var q := _queued
		_queued = {}
		var wt: WeakRef = q.get("target")
		use(str(q["id"]), wt.get_ref() as Node3D if wt else null)


func _tick_field(f: Dictionary, t: int) -> void:
	if int(f["until"]) <= t or bool(f.get("done", false)):
		_fields.erase(f)
		return
	var kind := str(f["kind"])
	var id := str(f["id"])
	var ctx: Dictionary = f["ctx"]
	var sp: Dictionary = f["sp"]
	var p: Vector3 = f["pos"]
	if kind == "trap":   # the first ordinary hostile inside: damage, root or stagger, then the trap is spent
		for h: Node3D in _hostiles():
			if _flat(h.global_position - p).length() <= float(f["radius"]) + _radius_of(h):
				_deal(h, _outgoing(id, 1.0, h), id, ctx, sp)
				f["done"] = true
				_fields.erase(f)
				return
		return
	if t < int(f["next"]):
		return
	f["next"] = int(f["next"]) + 1000
	match kind:
		"dot":
			for h: Node3D in _hostiles():
				if _flat(h.global_position - p).length() <= float(f["radius"]) + _radius_of(h):
					_deal(h, float(f["amount"]) * (1.0 + _aura_mod("damage_pct") + _status_sum(h, "taken_pct")), id, ctx, {})
		"hot":
			for a: Node3D in _allies():
				if _flat(a.global_position - p).length() <= float(f["radius"]):
					_heal(a, float(f["amount"]) * (1.0 + _aura_mod("heal_pct")), ctx)
		"debuff":
			for h: Node3D in _hostiles():
				if _flat(h.global_position - p).length() <= float(f["radius"]) + _radius_of(h):
					_add_status(h, id, 1.5, f["mods"], ctx)


func _tick_summon(s: Dictionary, t: int) -> void:
	var wr: WeakRef = s.get("node")
	var node: Node3D = wr.get_ref() as Node3D if wr else null
	if int(s["until"]) <= t:
		_end_summon(s)
		return
	if str(s["kind"]) != "sentry" or t < int(s["next"]):
		return
	s["next"] = int(s["next"]) + int(float(s["every"]) * 1000.0 / (1.0 + _self_mod("device_pct")))
	var p: Vector3 = node.global_position if node else s["pos"]
	var best: Node3D = null
	for h: Node3D in _hostiles():
		var d := _flat(h.global_position - p).length()
		if d <= 22.0 and (best == null or d < _flat(best.global_position - p).length()):
			best = h
	if best:
		_deal(best, _outgoing(str(s["id"]), 1.0, best), str(s["id"]), s["ctx"], {})


func _end_summon(s: Dictionary) -> void:
	_summons.erase(s)
	var wr: WeakRef = s.get("node")
	var node: Node = wr.get_ref() as Node if wr else null
	if node:
		node.queue_free()


func summons(kind: String = "") -> int:
	var n := 0
	for s: Dictionary in _summons:
		if kind == "" or str(s["kind"]) == kind:
			n += 1
	return n


## A labelled stand-in for a class summon (sentry, decoy, scout mote); STAND-IN label per the build's asset rule.
func _standin(kind: String, p: Vector3) -> Node3D:
	var c := caster_node()
	var host: Node = c.get_parent() if c and c.get_parent() else (get_tree().current_scene if get_tree().current_scene else get_tree().root)
	var n := Node3D.new()
	n.name = "ClassSummon_" + kind
	n.set_meta(&"campaign_owned", true)
	if kind == "decoy":
		n.add_to_group(&"campaign_decoy")
	var mi := MeshInstance3D.new()
	if kind == "sentry":
		var cyl := CylinderMesh.new()
		cyl.top_radius = 0.25
		cyl.bottom_radius = 0.35
		cyl.height = 1.1
		mi.mesh = cyl
	else:
		var sph := SphereMesh.new()
		sph.radius = 0.3
		sph.height = 0.6
		mi.mesh = sph
	mi.position = Vector3.UP * 0.6
	n.add_child(mi)
	var lb := Label3D.new()
	lb.text = "STAND-IN: class %s" % kind
	lb.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	lb.position = Vector3.UP * 1.6
	lb.pixel_size = 0.004
	n.add_child(lb)
	host.add_child(n)
	n.global_position = p
	return n


func _event(ctx: Dictionary, kind: String, n: Node, amount: float) -> void:
	var e := {"cast": str(ctx.get("cast", "")), "ability": str(ctx.get("id", "")), "kind": kind,
		"target": str(n.name) if n else "", "amount": amount, "at": now_ms()}
	(ctx["events"] as Array).append(e)
	events.append(e)
	while events.size() > EVENTS_MAX:
		events.pop_front()


# --- defeat, class change and trainers ----------------------------------------------------------------------------------

## Clears transient combat state (death or class switch): primes, the channel, the queue, fields, summons, statuses,
## shields and windows. Cooldown deadlines are kept.
func clear_transient() -> void:
	cancel_channel()
	_queued = {}
	_primes = {}
	_reactive = {}
	_scheduled = []
	_fields = []
	for s: Dictionary in _summons.duplicate():
		_end_summon(s)
	_shields = {}
	_seeds = {}
	for k: int in _status.keys():
		var wr: WeakRef = _status_nodes.get(k)
		var n: Node = wr.get_ref() as Node if wr else null
		if n:
			n.set_meta(&"campaign_status", {})
	_status = {}
	_status_nodes = {}
	_gcd_until = 0


## The seven trainers (vendors_campaign.trainers) with the class each one teaches.
func trainers() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	for r: Variant in trainer_rows:
		var d: Dictionary = (r as Dictionary).duplicate()
		d["class_id"] = ""
		for cid: String in classes.keys():
			if str((classes[cid] as Dictionary).get("name", "")) == str(d.get("class_name", "")):
				d["class_id"] = cid
		out.append(d)
	return out


## Canon ch01: switching at a city trainer costs 20 + 2*L gold (copper: x10000).
func class_change_fee(lv: int = -1) -> int:
	var l := lv if lv > 0 else level()
	return (20 + 2 * l) * COPPER_PER_GOLD


## The class choices a new adventure or a trainer offers: [{class_id, name, resource}].
func class_choices() -> Array[Dictionary]:
	var out: Array[Dictionary] = []
	var ids: Array = classes.keys()
	ids.sort()
	for cid: Variant in ids:
		var ci: Dictionary = classes[cid]
		out.append({"class_id": str(cid), "name": str(ci.get("name", "")), "resource": str(ci.get("resource", ""))})
	return out


## Switches class at a trainer: keeps level and XP, refunds every point, clears the aura, primes and transient state,
## starts the new resource, pays the fee in copper (once, by receipt), and records the change through Campaign.submit.
## opts {"free": true} skips the trainer and fee (the opening class choice; tests). {"ok", "reason", "class_id", "fee"}.
func change_class(new_class: String, trainer_id: String = "", opts: Dictionary = {}) -> Dictionary:
	if not active():
		return {"ok": false, "reason": "no_campaign"}
	if not classes.has(new_class):
		return {"ok": false, "reason": "unknown_class"}
	if new_class == class_id():
		return {"ok": false, "reason": "same_class"}
	var is_free := bool(opts.get("free", false))
	var fee := 0 if is_free else class_change_fee()
	var eco := get_node_or_null(^"/root/Economy")
	var camp := _camp()
	var crec := _crec()
	var n_changes := int(crec.get("changes", 0)) + 1
	var receipt := "class_change:%s:%d" % [str(camp.call("run_id")), n_changes]
	if not is_free:
		var trow: Dictionary = {}
		for t: Dictionary in trainers():
			if str(t.get("id", "")) == trainer_id:
				trow = t
		if trow.is_empty():
			return {"ok": false, "reason": "no_trainer"}
		if str(trow.get("class_id", "")) != new_class:
			return {"ok": false, "reason": "wrong_trainer"}
		if eco == null or int(eco.call("copper", _uid())) < fee:
			return {"ok": false, "reason": "copper", "fee": fee}
		if (eco.call("spend_copper", receipt, fee, _uid()) as Dictionary).is_empty():
			return {"ok": false, "reason": "copper", "fee": fee}
	var old := class_id()
	clear_transient()
	var ads := _ads()
	ads.call("set_class", new_class, _uid())
	crec = _crec()
	crec["ranks"] = {}
	crec["aura"] = ""
	crec["changes"] = n_changes
	crec["resource"] = float(RESOURCE_START.get(str(class_info(new_class).get("resource", "")), 0.0))
	sync_bar()   # before the submit: its checkpoint must already hold the new class's bar
	var r: Dictionary = camp.call("submit_now", receipt, {"type": "class_change", "class_id": new_class, "from": old,
		"trainer": trainer_id, "fee_copper": fee, "level": level()})
	_touched()
	class_changed.emit(new_class)
	var cmb := _hp_host(caster_node())
	if cmb and cmb.has_method("apply_campaign_stats"):
		cmb.call("apply_campaign_stats")
	return {"ok": true, "reason": "", "class_id": new_class, "from": old, "fee": fee, "receipt": receipt,
		"revision": int(r.get("revision", -1)), "recorded": bool(r.get("ok", false))}


## Campaign command "class_change" (registered with Campaign.register_command): the run's class_id.
func _cmd_class_change(staged: Dictionary, c: Dictionary) -> Dictionary:
	var cid := str(c.get("class_id", ""))
	if not classes.has(cid):
		return {"ok": false, "reason": "unknown_class"}
	staged["class_id"] = cid
	return {"ok": true, "class_id": cid}


func _on_profile_entered(_n: String) -> void:
	clear_transient()
	_sync_later.call_deferred()


func _sync_later() -> void:
	sync_bar()
	var cmb := _hp_host(caster_node())
	if cmb and cmb.has_method("apply_campaign_stats"):
		cmb.call("apply_campaign_stats")


func _on_class_level_up(_lv: int, uid: String) -> void:
	if not active() or uid != _uid():
		return
	sync_bar()
	var cmb := _hp_host(caster_node())
	if cmb and cmb.has_method("apply_campaign_stats"):
		cmb.call("apply_campaign_stats")
