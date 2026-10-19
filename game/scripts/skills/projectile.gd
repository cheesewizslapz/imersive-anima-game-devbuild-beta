extends Node3D
## A real physics projectile (skills helper, Oct 12, 2026): the magic bolt and the thrown shots of the ability bar.
## Every number is in data/projectiles/projectiles.json (speed, gravity, lifetime, radius, damage). It flies on a
## ballistic arc: launched at a fixed speed with the angle solved by solve_launch() so it reaches the aimed point when
## it can (otherwise it flies at 45 degrees and falls short); thrown shots use ~9.8 m/s^2, magic bolts much less.
## Each step it sweeps the segment it moved: the world (physics layer 1: terrain, trunks, walls) stops it (a thrown
## shot sticks for a moment, a bolt bursts), and any live node in group "combat_target" whose hit radius the segment
## passes is hit through the combat contract (take_hit). Damage and XP land on impact, not on firing.

signal impacted(what: String, at: Vector3)

const WORLD_MASK := 1
const STUCK_S := 3.0

var data: Dictionary = {}
var pid: String = ""
var skill: String = ""
var shooter: Node3D
var colour: Color = Color(1, 0.8, 0.3)
var velocity: Vector3 = Vector3.ZERO
var aimed_at: Node3D
var age: float = 0.0
var done: bool = false
var hit_target: Node = null           ## what it hit (a combat target), if any
var hit_terrain: bool = false
var damage_dealt: float = 0.0
var launch_point: Vector3
var path: PackedVector3Array = PackedVector3Array()   ## sampled positions (tests read the arc)
var _body: Node3D
var _stuck_left: float = 0.0


## The launch velocity that reaches `to` from `from` at `speed` under `gravity` (the low arc). Out of range: 45 degrees.
static func solve_launch(from: Vector3, to: Vector3, speed: float, gravity: float) -> Vector3:
	var d := to - from
	var flat := Vector2(d.x, d.z)
	var x := flat.length()
	if gravity < 0.0001 or x < 0.01:
		return d.normalized() * speed if d.length() > 0.001 else Vector3.FORWARD * speed
	var y := d.y
	var v2 := speed * speed
	var disc := v2 * v2 - gravity * (gravity * x * x + 2.0 * y * v2)
	var angle: float
	if disc >= 0.0:
		angle = atan2(v2 - sqrt(disc), gravity * x)   # the low arc that lands on the target
	else:
		# Out of reach (Tyler, Oct 14: "throw as far as it can"): the angle that carries furthest toward a target this
		# far above or below, instead of a fixed 45 degree moon-shot. tan(a) = v / sqrt(v^2 - 2 g y), capped at 70 degrees.
		angle = minf(atan(speed / sqrt(maxf(v2 - 2.0 * gravity * y, 0.01))), deg_to_rad(70.0))
	var h := flat / x
	return Vector3(h.x * cos(angle), sin(angle), h.y * cos(angle)) * speed


## Whether a target at `to` can be reached from `from` at this speed and gravity.
static func in_range(from: Vector3, to: Vector3, speed: float, gravity: float) -> bool:
	var d := to - from
	var x := Vector2(d.x, d.z).length()
	if gravity < 0.0001:
		return true
	var v2 := speed * speed
	return v2 * v2 - gravity * (gravity * x * x + 2.0 * d.y * v2) >= 0.0


func _ready() -> void:
	name = "projectile_" + pid
	launch_point = global_position
	path.append(global_position)
	_body = _make_body()
	add_child(_body)


func _make_body() -> Node3D:
	var root := Node3D.new()
	var size := float(data.get("size", 0.2))
	var mat := StandardMaterial3D.new()
	mat.albedo_color = colour
	mat.emission_enabled = true
	mat.emission = colour
	mat.emission_energy_multiplier = 3.0
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	match str(data.get("look", "bolt")):
		"bolt":
			var core := MeshInstance3D.new()
			var s := SphereMesh.new()
			s.radius = size
			s.height = size * 2.0
			core.mesh = s
			var white := mat.duplicate() as StandardMaterial3D
			white.albedo_color = colour.lightened(0.6)
			core.material_override = white
			root.add_child(core)
			var glow := MeshInstance3D.new()
			var g := SphereMesh.new()
			g.radius = size * 1.8
			g.height = size * 3.6
			glow.mesh = g
			var gm := mat.duplicate() as StandardMaterial3D
			gm.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
			gm.albedo_color = Color(colour, 0.35)
			glow.material_override = gm
			root.add_child(glow)
			var trail := CPUParticles3D.new()
			trail.amount = 28
			trail.lifetime = 0.35
			trail.local_coords = false
			trail.gravity = Vector3.ZERO
			trail.initial_velocity_min = 0.1
			trail.initial_velocity_max = 0.4
			trail.scale_amount_min = 0.5
			trail.scale_amount_max = 1.0
			var tm := SphereMesh.new()
			tm.radius = size * 0.45
			tm.height = size * 0.9
			trail.mesh = tm
			trail.material_override = gm
			root.add_child(trail)
			var light := OmniLight3D.new()
			light.light_color = colour
			light.omni_range = 3.0
			light.light_energy = 1.5
			root.add_child(light)
		"star":
			for i: int in 2:
				var blade := MeshInstance3D.new()
				var b := PrismMesh.new()
				b.size = Vector3(size * 0.7, size * 2.4, size * 0.12)
				blade.mesh = b
				blade.material_override = mat
				blade.rotation_degrees = Vector3(90, 0, 90 * i)
				root.add_child(blade)
				var blade2 := MeshInstance3D.new()
				blade2.mesh = b
				blade2.material_override = mat
				blade2.rotation_degrees = Vector3(-90, 0, 90 * i)
				root.add_child(blade2)
		_:
			var knife := MeshInstance3D.new()
			var k := PrismMesh.new()
			k.size = Vector3(size * 0.5, size * 2.2, size * 0.1)
			knife.mesh = k
			knife.material_override = mat
			knife.rotation_degrees.x = -90.0
			root.add_child(knife)
	return root


func _physics_process(delta: float) -> void:
	if done:
		_stuck_left -= delta
		if _stuck_left <= 0.0:
			queue_free()
		return
	age += delta
	if age > float(data.get("lifetime", 4.0)):
		_finish("expired", global_position)
		return
	var from := global_position
	velocity.y -= float(data.get("gravity", 9.8)) * delta
	var to := from + velocity * delta
	# creatures first (they have no physics shapes: the combat contract is distance based)
	var t := _target_on_segment(from, to)
	var space := get_world_3d().direct_space_state
	var q := PhysicsRayQueryParameters3D.create(from, to, WORLD_MASK)
	if shooter is CollisionObject3D:
		q.exclude = [(shooter as CollisionObject3D).get_rid()]
	var wh := space.intersect_ray(q)
	if t and (wh.is_empty() or from.distance_to(t.global_position) <= from.distance_to(wh["position"]) + float(t.get("hit_radius") if t.get("hit_radius") != null else 0.5)):
		_hit(t, from, to)
		return
	if not wh.is_empty():
		global_position = wh["position"]
		path.append(global_position)
		hit_terrain = true
		_finish("world", global_position)
		return
	global_position = to
	if path.size() < 600:
		path.append(to)
	if velocity.length() > 0.1:
		look_at(global_position + velocity, Vector3.UP if absf(velocity.normalized().y) < 0.98 else Vector3.RIGHT)
	if str(data.get("look", "")) == "star":
		_body.rotate_object_local(Vector3.FORWARD, delta * 22.0)


func _target_on_segment(a: Vector3, b: Vector3) -> Node3D:
	var best: Node3D = null
	var best_t := INF
	for n: Node in get_tree().get_nodes_in_group(&"combat_target"):
		var n3 := n as Node3D
		if n3 == null or n3 == shooter or not n.has_method("take_hit"):
			continue
		if n.has_method("is_alive") and not bool(n.call("is_alive")):
			continue
		var r := (float(n3.get("hit_radius")) if n3.get("hit_radius") != null else 0.5) + float(data.get("radius", 0.2))
		# the target is a vertical capsule: its foot point up to ~2 m
		var c0 := n3.global_position + Vector3.UP * 0.2
		var c1 := n3.global_position + Vector3.UP * maxf(1.8, r * 2.0)
		var d := _seg_seg_dist(a, b, c0, c1)
		if d.x <= r and d.y < best_t:
			best_t = d.y
			best = n3
	return best


## Closest distance between segments ab and cd, and the parameter along ab (x = distance, y = t on ab).
static func _seg_seg_dist(a: Vector3, b: Vector3, c: Vector3, d: Vector3) -> Vector2:
	var pts := Geometry3D.get_closest_points_between_segments(a, b, c, d)
	var p: Vector3 = pts[0]
	var t := 0.0
	var ab := b - a
	if ab.length_squared() > 0.0:
		t = clampf((p - a).dot(ab) / ab.length_squared(), 0.0, 1.0)
	return Vector2((pts[0] as Vector3).distance_to(pts[1]), t)


func _hit(t: Node3D, from: Vector3, to: Vector3) -> void:
	var ads := get_node_or_null(^"/root/AdventureSkills")
	var amount := float(data.get("damage", 10.0)) * (float(ads.call("projectile_damage_mult", skill)) if ads else 1.0)
	var dir := (to - from).normalized()
	var point := Geometry3D.get_closest_point_to_segment(t.global_position + Vector3.UP * 1.0, from, to)
	global_position = point
	path.append(point)
	var hit := {"amount": amount, "kind": skill if skill != "" else "ranged", "element": "", "source": shooter, "point": point,
		"dir": Vector3(dir.x, 0, dir.z).normalized(), "knockback": 1.5, "stagger": 0.2}
	t.call("take_hit", hit)
	hit_target = t
	damage_dealt = amount
	if ads:
		ads.call("on_projectile_damage", skill, amount)
	var fx: Object = load("res://scripts/combat/combat_fx.gd").new()
	fx.call("spark", get_tree(), point, "", "light")
	fx.call("number", get_tree(), point + Vector3.UP * 0.4, amount, "light")
	_finish("target", point)


func _finish(what: String, at: Vector3) -> void:
	done = true
	impacted.emit(what, at)
	if str(data.get("look", "")) == "bolt" or what == "target" or what == "expired":
		_burst(at)
		_body.visible = false
		_stuck_left = 0.6
	else:
		_stuck_left = STUCK_S   # a thrown shot sticks in the ground or the trunk for a moment


func _burst(at: Vector3) -> void:
	var p := CPUParticles3D.new()
	p.one_shot = true
	p.amount = 20
	p.lifetime = 0.45
	p.explosiveness = 1.0
	p.spread = 180.0
	p.initial_velocity_min = 2.0
	p.initial_velocity_max = 4.5
	p.gravity = Vector3.ZERO
	var s := SphereMesh.new()
	s.radius = 0.05
	s.height = 0.1
	p.mesh = s
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	m.emission_enabled = true
	m.emission = colour
	m.emission_energy_multiplier = 3.0
	m.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	p.material_override = m
	p.top_level = true
	add_child(p)
	p.global_position = at
	p.emitting = true


## How high the path rose above the straight line from launch to where it ended (the arc; tests: thrown vs bolt).
func arc_height() -> float:
	if path.size() < 2:
		return 0.0
	var a := path[0]
	var b := path[path.size() - 1]
	var flat := Vector2(b.x - a.x, b.z - a.z).length()
	var top := 0.0
	for q: Vector3 in path:
		var f := Vector2(q.x - a.x, q.z - a.z).length() / maxf(flat, 0.001)
		top = maxf(top, q.y - lerpf(a.y, b.y, clampf(f, 0.0, 1.0)))
	return top


## The highest point above the launch point.
func max_rise() -> float:
	var top := -INF
	for q: Vector3 in path:
		top = maxf(top, q.y)
	return top - launch_point.y
