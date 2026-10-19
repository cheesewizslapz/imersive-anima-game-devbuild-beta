extends Node3D
## Head look (build lead, Oct 15 overnight; from the natural-motion research, section 7 "look-at"): the head turns
## toward the nearest living combat target in front of the body (within RANGE, inside FRONT_DEG), eased in and out,
## within angle limits, and lets go when nothing is there. Godot's LookAtModifier3D does the turning after the
## clip, so every animation keeps playing underneath. This node is the look target (top level, moved each frame).

const RANGE := 9.0
const FRONT_DEG := 115.0
const SCAN_EVERY := 0.2
const MAX_INFLUENCE := 0.8

var skeleton: Skeleton3D
var body: Node3D               ## the avatar (its basis says where the front is)
var look: LookAtModifier3D
var target: Node3D = null
var _scan := 0.0


func setup(sk: Skeleton3D, av: Node3D, head_bone: String) -> bool:
	skeleton = sk
	body = av
	if sk == null or sk.find_bone(head_bone) < 0:
		return false
	top_level = true
	look = LookAtModifier3D.new()
	look.name = "head_look"
	look.bone_name = head_bone
	look.forward_axis = SkeletonModifier3D.BONE_AXIS_PLUS_Z
	look.primary_rotation_axis = Vector3.AXIS_Y
	look.use_secondary_rotation = true
	look.use_angle_limitation = true
	look.symmetry_limitation = true
	look.primary_limit_angle = deg_to_rad(120.0)
	look.secondary_limit_angle = deg_to_rad(60.0)
	look.duration = 0.25
	look.influence = 0.0
	sk.add_child(look)
	look.target_node = look.get_path_to(self)
	return true


func _front() -> Vector3:
	var f := -body.global_basis.z   # the avatar walks toward -Z
	f.y = 0.0
	return f.normalized() if f.length() > 0.01 else Vector3.FORWARD


func _pick() -> Node3D:
	# only the player's own body looks around (not the Character screen's stage, unless a test asks)
	if body.get("_player") == null and not body.has_meta(&"head_look_always"):
		return null
	var best: Node3D = null
	var best_d := RANGE
	var me := body.global_position
	var fr := _front()
	for n: Node in get_tree().get_nodes_in_group(&"combat_target"):
		var t := n as Node3D
		if t == null or not t.is_inside_tree() or t == body:
			continue
		if t.has_method("is_alive") and not bool(t.call("is_alive")):
			continue
		var to := t.global_position - me
		to.y = 0.0
		var d := to.length()
		if d > best_d or d < 0.4:
			continue
		if rad_to_deg(fr.angle_to(to.normalized())) > FRONT_DEG * 0.5:
			continue
		best = t
		best_d = d
	return best


func _process(delta: float) -> void:
	if look == null or body == null:
		return
	_scan -= delta
	if _scan <= 0.0:
		_scan = SCAN_EVERY
		target = _pick()
	var want := 0.0
	if target and is_instance_valid(target):
		var h := 1.4
		if target.get("hit_radius") != null:
			h = clampf(float(target.get("hit_radius")) * 1.6, 0.6, 3.0)
		global_position = target.global_position + Vector3.UP * h
		want = MAX_INFLUENCE
	look.influence = move_toward(look.influence, want, delta * 2.5)
