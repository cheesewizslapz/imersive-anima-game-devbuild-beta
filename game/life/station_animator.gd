class_name StationAnimator
extends Node3D
## Brings the hub stations' moving parts to life (Claude, Oct 11, 2026). Add one as a child of a station's
## root (the imported GLB scene); it finds the parts by name and leaves alone whatever isn't there:
##   terminal_holo      spins slowly about its own up axis (faster for a moment after a celebration)
##   card_frame         drifts: bobs up and down (+-0.15 m) and slowly turns side to side
##   holotable_map /    the gazebo table: the globe spins; press E at the table to swap between the map
##   holotable_globe    and a big globe (it joins group "usable", like every usable thing for the Player)
##   progress_orb_01..  lights up to `level` (copies the lit and dim looks from the model's own orbs),
##   progress_fill      and the bright rail section stretches to the last lit orb
##   fan_blades         spins
##   anything in group "spin" (from the import tags) spins gently, anything in group "float" bobs.
## LifeDirector adds these automatically to every station root that has one of these parts.

signal level_changed(level: int)
signal view_toggled(globe: bool)

@export var holo_spin_speed: float = 0.6
@export var card_bob: float = 0.15
@export var card_bob_rate: float = 0.9
## Card turn: swings this many degrees each way (0 = turns all the way round, slowly).
@export var card_swing_degrees: float = 28.0
@export var card_turn_rate: float = 0.25
@export var globe_spin_speed: float = 0.5
@export var fan_spin_speed: float = 10.0
@export var other_spin_speed: float = 0.4
## The progress rail: how many orbs are lit (0..10). Setting it animates the change.
@export var level: int = -1:
	set(value):
		_set_level(value)
	get:
		return _level
## Press E at the holotable to swap map and globe.
@export var map_globe_toggle: bool = true
## How much bigger the globe gets when it takes over the table.
@export var globe_big_scale: float = 2.6

var holo: Node3D
var card: Node3D
var map: Node3D
var globe: Node3D
var fan: Node3D
var fill: Node3D
var orbs: Array[MeshInstance3D] = []
var showing_globe: bool = false
var clock: float = 0.0

var _level: int = -1
var _boost: float = 0.0
var _card_rest: Transform3D = Transform3D.IDENTITY
var _map_rest: Transform3D = Transform3D.IDENTITY
var _globe_rest: Transform3D = Transform3D.IDENTITY
var _fill_rest: Transform3D = Transform3D.IDENTITY
var _fill_len: float = 0.0
var _lit_mats: Array[Material] = []
var _dim_mats: Array[Material] = []
var _spinners: Array[Node3D] = []
var _floaters: Array[Node3D] = []
var _floater_rest: Array[Transform3D] = []
var _orb_pop: PackedFloat32Array = PackedFloat32Array()
var _orb_rest: Array[Transform3D] = []
var _view_tween: Tween
var _fill_tween: Tween
var _ready_done: bool = false
var _pending_level: int = -1


func _ready() -> void:
	var root := get_parent()
	holo = LifeUtil.find_part(root, "terminal_holo")
	card = LifeUtil.find_part(root, "card_frame")
	map = LifeUtil.find_part(root, "holotable_map")
	globe = LifeUtil.find_part(root, "holotable_globe")
	fan = LifeUtil.find_part(root, "fan_blades")
	fill = LifeUtil.find_part(root, "progress_fill")
	if card:
		_card_rest = card.transform
	if map:
		_map_rest = map.transform
	if globe:
		_globe_rest = globe.transform
	if fill:
		_fill_rest = fill.transform
	for n: Node in root.find_children("*", "Node3D", true, false):
		var n3 := n as Node3D
		if n3 == holo or n3 == card or n3 == globe or n3 == fan:
			continue
		if n3.is_in_group(&"spin"):
			_spinners.append(n3)
		elif n3.is_in_group(&"float"):
			_floaters.append(n3)
			_floater_rest.append(n3.transform)
	_collect_orbs(root)
	if map and globe and map_globe_toggle:
		add_to_group(&"usable")
	_ready_done = true
	var start := _pending_level if _pending_level >= 0 else _level
	if start < 0:
		start = _initial_level()
	_level = -1
	_set_level(start, false)


func _process(delta: float) -> void:
	step(delta)


## Advances the animation by `delta` seconds.
func step(delta: float) -> void:
	clock += delta
	_boost = maxf(_boost - delta * 0.5, 0.0)
	if holo:
		holo.rotate_object_local(Vector3.UP, holo_spin_speed * (1.0 + _boost * 6.0) * delta)
	if card:
		var bob := sin(clock * card_bob_rate) * card_bob
		var yaw := sin(clock * card_turn_rate) * deg_to_rad(card_swing_degrees) if card_swing_degrees > 0.0 else clock * card_turn_rate
		card.transform = Transform3D(_card_rest.basis.rotated(Vector3.UP, yaw), _card_rest.origin + Vector3.UP * bob)
	if globe and globe.visible:   # holo (Oct 12): the hologram hides the old globe; no need to spin it then
		globe.rotate_object_local(Vector3.UP, globe_spin_speed * (2.0 if showing_globe else 1.0) * delta)
	if fan:
		fan.rotate_object_local(Vector3.FORWARD, fan_spin_speed * delta)
	for s: Node3D in _spinners:
		s.rotate_object_local(Vector3.UP, other_spin_speed * delta)
	for i: int in _floaters.size():
		var r := _floater_rest[i]
		_floaters[i].transform = Transform3D(r.basis, r.origin + Vector3.UP * sin(clock * 0.9 + float(i)) * 0.08)
	for i: int in orbs.size():
		if _orb_pop[i] > 0.0:
			_orb_pop[i] = maxf(_orb_pop[i] - delta * 1.5, 0.0)
			var k := 1.0 + sin(_orb_pop[i] * PI) * 0.6
			orbs[i].transform = Transform3D(_orb_rest[i].basis.scaled_local(Vector3.ONE * k), _orb_rest[i].origin)


## Spins the hologram fast for a moment (the terminal's celebration calls this).
func boost(amount: float = 1.0) -> void:
	_boost = maxf(_boost, amount)


# --- the Player's E-to-use (group "usable") ---------------------------------------------------------------

func use() -> void:
	toggle_view()


func use_hint() -> String:
	return "E: show the map" if showing_globe else "E: show the globe"


func interact_position() -> Vector3:
	return map.global_position if map else global_position


## Swaps the holotable between the terrain map and a big spinning globe.
func toggle_view() -> void:
	if map == null or globe == null:
		return
	showing_globe = not showing_globe
	if _view_tween:
		_view_tween.kill()
	_view_tween = create_tween().set_parallel(true).set_trans(Tween.TRANS_BACK).set_ease(Tween.EASE_OUT)
	var big_globe := Transform3D(_globe_rest.basis.scaled_local(Vector3.ONE * globe_big_scale), _map_rest.origin + Vector3.UP * 0.45)
	var hidden_map := Transform3D(_map_rest.basis.scaled_local(Vector3.ONE * 0.01), _map_rest.origin)
	if showing_globe:
		_view_tween.tween_property(map, "transform", hidden_map, 0.35)
		_view_tween.tween_property(globe, "position", big_globe.origin, 0.6)
		_view_tween.tween_property(globe, "scale", _globe_rest.basis.get_scale() * globe_big_scale, 0.6)
	else:
		map.visible = true
		_view_tween.tween_property(map, "transform", _map_rest, 0.5)
		_view_tween.tween_property(globe, "position", _globe_rest.origin, 0.5)
		_view_tween.tween_property(globe, "scale", _globe_rest.basis.get_scale(), 0.5)
	view_toggled.emit(showing_globe)


# --- progress orbs ---------------------------------------------------------------------------------------

func _set_level(value: int, animate: bool = true) -> void:
	if not _ready_done:
		_pending_level = value
		_level = value
		return
	var v := clampi(value, 0, maxi(orbs.size(), 0)) if not orbs.is_empty() else maxi(value, 0)
	if v == _level:
		return
	var old := _level
	_level = v
	for i: int in orbs.size():
		var lit := i < v
		_apply_orb(orbs[i], lit)
		if animate and lit and i >= old and old >= 0:
			_orb_pop[i] = 1.0
	_stretch_fill(animate)
	level_changed.emit(v)


func _apply_orb(orb: MeshInstance3D, lit: bool) -> void:
	var mats := _lit_mats if lit else _dim_mats
	for s: int in mini(mats.size(), orb.mesh.get_surface_count() if orb.mesh else 0):
		if mats[s]:
			orb.set_surface_override_material(s, mats[s])


func _stretch_fill(animate: bool) -> void:
	if fill == null or _fill_len <= 0.0:
		return
	var length := 0.0
	if _level > 0 and _level <= orbs.size():
		length = (orbs[_level - 1].global_position - fill.global_position).dot(fill.global_transform.basis.x.normalized())
	var k := maxf(length / _fill_len, 0.0)
	fill.visible = true
	var goal := Transform3D(_fill_rest.basis.scaled_local(Vector3(maxf(k, 0.001), 1.0, 1.0)), _fill_rest.origin)
	if _fill_tween:
		_fill_tween.kill()
	if animate and is_inside_tree():
		_fill_tween = create_tween().set_trans(Tween.TRANS_SINE).set_ease(Tween.EASE_IN_OUT)
		_fill_tween.tween_property(fill, "transform", goal, 0.8)
		if k <= 0.0:
			_fill_tween.tween_callback(func() -> void: fill.visible = false)
	else:
		fill.transform = goal
		fill.visible = k > 0.0


func _collect_orbs(root: Node) -> void:
	var found: Array[MeshInstance3D] = []
	for n: Node in root.find_children("progress_orb_*", "MeshInstance3D", true, false):
		found.append(n as MeshInstance3D)
	found.sort_custom(func(a: MeshInstance3D, b: MeshInstance3D) -> bool: return _orb_index(a) < _orb_index(b))
	orbs = found
	_orb_pop.resize(orbs.size())
	_orb_rest.clear()
	for o: MeshInstance3D in orbs:
		_orb_rest.append(o.transform)
	if fill and fill is MeshInstance3D and (fill as MeshInstance3D).mesh:
		_fill_len = (fill as MeshInstance3D).get_aabb().size.x * fill.global_transform.basis.x.length()
	# the model ships some orbs lit and some dim: copy those two looks
	for o: MeshInstance3D in orbs:
		var mats := _surface_materials(o)
		if _reached(o) and _lit_mats.is_empty():
			_lit_mats = mats
		elif not _reached(o) and _dim_mats.is_empty():
			_dim_mats = mats
	if _lit_mats.is_empty() and not _dim_mats.is_empty():
		_lit_mats = _glow_copies(_dim_mats, 4.0)
	if _dim_mats.is_empty() and not _lit_mats.is_empty():
		_dim_mats = _glow_copies(_lit_mats, 0.15)


func _initial_level() -> int:
	var n := 0
	for o: MeshInstance3D in orbs:
		if _reached(o):
			n += 1
	return n


func _orb_index(o: Node) -> int:
	var e: Variant = o.get_meta(&"extras", {})
	if e is Dictionary and (e as Dictionary).has("index"):
		return int((e as Dictionary)["index"])
	return String(o.name).get_slice("_", 2).to_int()


func _reached(o: Node) -> bool:
	var e: Variant = o.get_meta(&"extras", {})
	if e is Dictionary and (e as Dictionary).has("reached"):
		return float((e as Dictionary)["reached"]) > 0.5
	return o.has_meta(&"reached") and bool(o.get_meta(&"reached"))


func _surface_materials(o: MeshInstance3D) -> Array[Material]:
	var out: Array[Material] = []
	if o.mesh == null:
		return out
	for s: int in o.mesh.get_surface_count():
		var m := o.get_surface_override_material(s)
		out.append(m if m else o.mesh.surface_get_material(s))
	return out


func _glow_copies(src: Array[Material], factor: float) -> Array[Material]:
	var out: Array[Material] = []
	for m: Material in src:
		if m == null:
			out.append(null)
			continue
		var c := m.duplicate() as Material
		LifeUtil.set_emission_energy(c, LifeUtil.emission_energy(m) * factor)
		out.append(c)
	return out
