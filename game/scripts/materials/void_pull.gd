class_name VoidPull
extends Node
## Void glass pull (voidglass, Oct 12, 2026): as the player nears a void-glass object, raises its `pull` (0..1) so the
## galaxy inside swirls, zooms in and the surface ripples; drops it again as they leave.
## Add one as a child of the void-glass mesh (or of a parent holding several meshes: every GeometryInstance3D under
## that parent gets the pull). It writes the per-instance shader value, so the shared material is never duplicated.
## Cheap: far away it checks the distance 4 times a second and does nothing else; within `radius` it eases every frame.
## It also centres the vortex on each mesh's bounds and gives each mesh its own pattern seed. The material looks complete with pull = 0, so the script is optional.

@export var radius: float = 12.0         ## metres from the object's bounds where the pull starts
@export var full_at: float = 1.5         ## metres where the pull is full
@export var ease_speed: float = 2.5      ## how fast pull follows (per second)
@export var player_group: StringName = &"player"
@export var pattern_seed: int = -1        ## pattern shift so copies of one mesh differ; -1 = pick one from the node path

var base_pull: float = 0.0               ## a floor under the proximity pull (a room raises it for everything in it at once; voidroom, Oct 12)
var pull: float = 0.0                    ## current value (read-only outside)
var _targets: Array[GeometryInstance3D] = []
var _player: Node3D
var _idle_wait: float = 0.0


func _ready() -> void:
	refresh_targets()
	for g: GeometryInstance3D in _targets:
		g.set_instance_shader_parameter(&"vortex_centre", g.get_aabb().get_center())
		var sd := pattern_seed if pattern_seed >= 0 else absi(hash(str(g.get_path()))) % 997
		g.set_instance_shader_parameter(&"seed", float(sd))


## Collects the meshes this pull drives: the parent if it is a mesh, else every mesh under the parent.
func refresh_targets() -> void:
	_targets.clear()
	var host := get_parent()
	if host is GeometryInstance3D:
		_targets.append(host as GeometryInstance3D)
	elif host:
		for n: Node in host.find_children("*", "GeometryInstance3D", true, false):
			_targets.append(n as GeometryInstance3D)


## Distance from the player to the nearest point of the targets' bounds (inf when there is no player).
func player_distance() -> float:
	if not is_instance_valid(_player):
		_player = get_tree().get_first_node_in_group(player_group) as Node3D
		if _player == null:
			return INF
	var pos := _player.global_position
	var best := INF
	for g: GeometryInstance3D in _targets:
		if not is_instance_valid(g):
			continue
		var box: AABB = g.global_transform * g.get_aabb()
		var nearest := pos.clamp(box.position, box.end)
		best = minf(best, pos.distance_to(nearest))
	return best


## The pull a given distance asks for: 0 at `radius` and beyond, 1 at `full_at` and closer, smooth between.
func target_for(distance: float) -> float:
	if distance >= radius:
		return 0.0
	return 1.0 - smoothstep(full_at, radius, distance)


func _process(delta: float) -> void:
	if pull <= 0.0:
		_idle_wait -= delta
		if _idle_wait > 0.0:
			return
		_idle_wait = 0.25
	var goal := maxf(target_for(player_distance()), base_pull)
	if goal <= 0.0 and pull <= 0.0:
		return
	pull = move_toward(pull, goal, ease_speed * delta)
	if pull < 0.002 and goal <= 0.0:
		pull = 0.0
	for g: GeometryInstance3D in _targets:
		if is_instance_valid(g):
			g.set_instance_shader_parameter(&"pull", pull)
