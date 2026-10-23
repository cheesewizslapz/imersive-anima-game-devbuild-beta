extends Node3D
## Sparring Grounds (sparring helper, Oct 11, 2026): a ring of mossy standing stones and crystal posts near the
## hub clearing where the player can hit training dummies, crystal constructs and two wild brawlers.
## Everything is read from data/sparring/grounds.json (layout) and targets.json (numbers). On start it sets each
## piece on the terrain, gives the solid pieces simple colliders, lights the torches (short-range omni lights)
## and hides the plants that grew inside the ring (their MultiMesh instances and trunk colliders only; the plant
## files are untouched). hub_main.gd adds it with one line; it also runs alone (tests, previews) on flat ground.

const SData := preload("res://scripts/sparring/sparring_data.gd")
const SCRIPTS := {
	"dummy": "res://scripts/sparring/training_dummy.gd",
	"construct": "res://scripts/sparring/crystal_construct.gd",
	"brawler": "res://scripts/sparring/wild_brawler.gd",
}

var arena_centre := Vector3.ZERO
var arena_radius: float = 14.5
var targets: Array[Node3D] = []
var plants_hidden: int = 0
var _terrain_data: Object = null
var _lights: Array[OmniLight3D] = []
var _light_energy: float = 1.6
var _flicker: float = 0.12
var _clock: float = 0.0


func _ready() -> void:
	name = "sparring_grounds"
	var g := SData.grounds()
	var c: Array = g.get("centre", [0.0, 0.0, 0.0])
	arena_centre = Vector3(float(c[0]), float(c[1]), float(c[2]))
	arena_radius = float(g.get("ring_radius", 14.5))
	_find_terrain()
	arena_centre.y = ground_height(arena_centre.x, arena_centre.z, arena_centre.y)
	global_position = arena_centre
	var e: Array = g.get("entrance_toward", [0.0, 0.0, 0.0])
	var to_e := Vector3(float(e[0]), 0.0, float(e[2])) - arena_centre
	to_e.y = 0.0
	var base_yaw := atan2(to_e.x, to_e.z) if to_e.length() > 0.01 else 0.0
	var tl: Dictionary = g.get("torch_light", {})
	_light_energy = float(tl.get("energy", 1.6))
	_flicker = float(tl.get("flicker", 0.12))
	for p: Dictionary in g.get("pieces", []):
		_place_piece(p, base_yaw, tl)
	for t: Dictionary in g.get("targets", []):
		_place_target(t, base_yaw)
	# Oct 15 overnight (build lead): the Trial of Flame ring, 3 m in from the centre toward the entrance
	var trial: Node3D = (load("res://scripts/sparring/trial_of_flame.gd") as GDScript).new()
	add_child(trial)
	trial.global_position = spot(0.0, 3.0, base_yaw)
	if bool(g.get("clear_plants", true)):
		_clear_plants.call_deferred(float(g.get("clear_radius", arena_radius + 1.0)))


## A spot at angle a (degrees from the entrance direction) and r metres from the centre, on the ground.
func spot(a_deg: float, r: float, base_yaw: float) -> Vector3:
	var yaw := base_yaw + deg_to_rad(a_deg)
	var x := arena_centre.x + sin(yaw) * r
	var z := arena_centre.z + cos(yaw) * r
	return Vector3(x, ground_height(x, z, arena_centre.y), z)


func _find_terrain() -> void:
	var t := get_tree().root.find_child("Terrain3D", true, false)
	if t and "data" in t:
		_terrain_data = t.get("data")


## Ground height at (x, z): the Terrain3D data when there is a terrain, else `fallback` (flat).
func ground_height(x: float, z: float, fallback: float) -> float:
	if _terrain_data and _terrain_data.has_method("get_height"):
		var h: float = _terrain_data.call("get_height", Vector3(x, 0.0, z))
		if is_finite(h) and absf(h) < 5000.0:
			return h
	return fallback


func _yaw_for(p: Dictionary, at: Vector3) -> float:
	var f: Variant = p.get("face", "centre")
	var to_c := arena_centre - at
	if f is String and f == "centre":
		return atan2(to_c.x, to_c.z)
	if f is String and f == "out":
		return atan2(-to_c.x, -to_c.z)
	return deg_to_rad(float(f))


func _place_piece(p: Dictionary, base_yaw: float, tl: Dictionary) -> void:
	var path := "res://assets/sparring/%s.glb" % String(p.get("piece", ""))
	if not ResourceLoader.exists(path):
		push_warning("Sparring: missing piece %s" % path)
		return
	var at := spot(float(p.get("a", 0.0)), float(p.get("r", 0.0)), base_yaw)
	var holder := Node3D.new()
	holder.name = "%s_%d" % [String(p.get("piece", "")), get_child_count()]
	add_child(holder)
	holder.global_position = at - Vector3.UP * 0.08
	holder.rotation.y = _yaw_for(p, at)
	holder.add_child((load(path) as PackedScene).instantiate())
	var shape: Shape3D = null
	var mid := 1.0
	if p.has("col"):
		var cyl := CylinderShape3D.new()
		cyl.radius = float(p["col"][0])
		cyl.height = float(p["col"][1])
		mid = cyl.height * 0.5
		shape = cyl
	elif p.has("col_box"):
		var box := BoxShape3D.new()
		box.size = Vector3(float(p["col_box"][0]), float(p["col_box"][1]), float(p["col_box"][2]))
		mid = box.size.y * 0.5
		shape = box
	if shape:
		var body := StaticBody3D.new()
		var cs := CollisionShape3D.new()
		cs.shape = shape
		cs.position.y = mid
		body.add_child(cs)
		holder.add_child(body)
	if p.has("label"):
		var lab := Label3D.new()
		lab.text = String(p["label"])
		lab.font_size = 96
		lab.outline_size = 18
		lab.pixel_size = 0.0042
		lab.modulate = Color(1.0, 0.93, 0.7)
		lab.outline_modulate = Color(0.12, 0.09, 0.16)
		lab.position = Vector3(0.0, float(p.get("label_y", 1.95)), 0.26)
		lab.double_sided = false
		holder.add_child(lab)
	if bool(p.get("light", false)):
		var l := OmniLight3D.new()
		l.light_color = SData.colour(tl.get("colour"), Color(1.0, 0.72, 0.36))
		l.light_energy = _light_energy
		l.omni_range = float(tl.get("range", 7.5))
		l.shadow_enabled = false
		l.position.y = 2.05
		holder.add_child(l)
		_lights.append(l)


func _place_target(t: Dictionary, base_yaw: float) -> void:
	var ttype := String(t.get("type", ""))
	if not SCRIPTS.has(ttype):
		return
	var at := spot(float(t.get("a", 0.0)), float(t.get("r", 0.0)), base_yaw)
	var n := Node3D.new()
	n.set_script(load(SCRIPTS[ttype]))
	n.name = String(t.get("id", ttype))
	n.set("section_name", ttype)
	n.set("kind", String(t.get("kind", "")))
	n.set("grounds", self)
	n.set("home", at)
	add_child(n)
	n.global_position = at
	var to_c := arena_centre - at
	n.rotation.y = atan2(to_c.x, to_c.z)
	targets.append(n)


## Hide the hub plants inside the ring: shrink their MultiMesh instances to nothing and switch off their
## trunk colliders. Only this run is changed; the plant data files stay as they are.
func _clear_plants(radius: float) -> void:
	var hub := get_parent()
	if hub == null:
		return
	for n: Node in hub.find_children("*", "MultiMeshInstance3D", true, false):
		if not ("data_file" in n) or n.is_ancestor_of(self):
			continue
		var mmi := n as MultiMeshInstance3D
		var mm := mmi.multimesh
		if mm == null or mm.instance_count == 0:
			continue
		var xf := mmi.global_transform
		var near := xf.origin - arena_centre
		near.y = 0.0
		if near.length() > 200.0:
			continue
		var body: Variant = n.get("_body")
		var shapes := 0
		if body is RID and (body as RID).is_valid():
			shapes = PhysicsServer3D.body_get_shape_count(body)
		for i in mm.instance_count:
			var it := mm.get_instance_transform(i)
			var w := xf * it.origin
			if Vector2(w.x - arena_centre.x, w.z - arena_centre.z).length() < radius:
				mm.set_instance_transform(i, Transform3D(it.basis.scaled(Vector3.ONE * 0.0001), it.origin))
				plants_hidden += 1
				if i < shapes:
					PhysicsServer3D.body_set_shape_disabled(body, i, true)
	if plants_hidden > 0:
		print("SPARRING grounds at %s: hid %d plants inside the ring" % [arena_centre, plants_hidden])


func _process(delta: float) -> void:
	_clock += delta
	for i in _lights.size():
		_lights[i].light_energy = _light_energy * (1.0 + _flicker * sin(_clock * (9.0 + i * 1.7)) * sin(_clock * (3.1 + i)))
