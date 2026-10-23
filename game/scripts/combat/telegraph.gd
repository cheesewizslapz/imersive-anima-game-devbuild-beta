extends Node3D
## Attack warning (build lead, Oct 15 overnight; plans/2026-10-15-creatures-fights-sound-plan.md, "telegraph every
## attack"): while an enemy winds up, a "!" glows over its head and a ring on the ground closes in to the moment the
## strike lands. One danger colour for every enemy (DANGER; a placeholder until Tyler picks the game's danger accent).
## Frees itself when the wind-up time is over. No flashing, so it is the same with Reduce Motion on.

const DANGER := Color(0.62, 0.25, 1.0)   # violet (Tyler, Oct 15)

var life := 0.6
var reach := 2.4
var _t := 0.0
var _ring: MeshInstance3D
var _mark: Label3D
var _mat: StandardMaterial3D


## Shows a warning on `enemy` for `seconds`; `reach` is how far the strike goes, `head` how high its head is.
static func on(enemy: Node3D, seconds: float, reach_m: float, head: float) -> Node3D:
	if enemy == null or not enemy.is_inside_tree():
		return null
	var old := enemy.get_node_or_null(^"telegraph")
	if old:
		old.queue_free()
	var t := Node3D.new()
	t.set_script(load("res://scripts/combat/telegraph.gd"))
	t.name = "telegraph"
	t.set("life", maxf(seconds, 0.15))
	t.set("reach", maxf(reach_m, 0.8))
	enemy.add_child(t)
	t.call("_build", head)
	# build-1-40 audio pass 1 (2026-10-23): the preparatory sound that goes with the visual warning (campaign only)
	var ca: Node = enemy.get_tree().get_first_node_in_group(&"campaign_audio")
	if ca != null:
		ca.call("windup", enemy, seconds)
	return t


func _build(head: float) -> void:
	top_level = true
	global_position = (get_parent() as Node3D).global_position
	_mat = StandardMaterial3D.new()
	_mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_mat.albedo_color = Color(DANGER, 0.0)
	_mat.no_depth_test = false
	_mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	var tm := TorusMesh.new()
	tm.inner_radius = 0.9
	tm.outer_radius = 1.0
	tm.rings = 32
	tm.ring_segments = 4
	_ring = MeshInstance3D.new()
	_ring.mesh = tm
	_ring.material_override = _mat
	_ring.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_ring.position.y = 0.06
	add_child(_ring)
	_mark = Label3D.new()
	_mark.text = "!"
	_mark.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	_mark.font_size = 96
	_mark.pixel_size = 0.006
	_mark.outline_size = 18
	_mark.modulate = DANGER
	_mark.outline_modulate = Color(0.08, 0.02, 0.04)
	_mark.no_depth_test = true
	_mark.position.y = head + 0.45
	add_child(_mark)


func _process(delta: float) -> void:
	_t += delta
	var p := get_parent() as Node3D
	if p and p.is_inside_tree():
		global_position = p.global_position
	var k := clampf(_t / life, 0.0, 1.0)
	# the ring starts wide and faint and closes to the strike reach, brightest at the hit
	var r := lerpf(reach * 1.8, reach, k * k)
	_ring.scale = Vector3(r, 1.0, r)
	_mat.albedo_color = Color(DANGER, lerpf(0.15, 0.85, k))
	_mark.scale = Vector3.ONE * lerpf(0.7, 1.15, k)
	if _t >= life:
		queue_free()
