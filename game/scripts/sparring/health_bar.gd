extends Node3D
## Sparring Grounds health bar (sparring helper, Oct 11, 2026): a small two-quad bar that floats over a target,
## shows only while the target is damaged (and alive), turns to face the camera, and hides a few seconds after
## the last hit. Sizes and colours come from data/sparring/targets.json "health_bar".

const SData := preload("res://scripts/sparring/sparring_data.gd")

var fraction: float = 1.0
var _back: MeshInstance3D
var _fill: MeshInstance3D
var _fill_mat: StandardMaterial3D
var _width: float = 1.1
var _since: float = 0.0
var _hide_after: float = 5.0
var _ok_col := Color(0.43, 1.0, 0.54)
var _low_col := Color(1.0, 0.35, 0.29)


func _ready() -> void:
	var c := SData.section("health_bar")
	_width = float(c.get("width", 1.1))
	var h := float(c.get("height", 0.12))
	_hide_after = float(c.get("hide_after", 5.0))
	_ok_col = SData.colour(c.get("fill"), _ok_col)
	_low_col = SData.colour(c.get("low"), _low_col)
	_back = _quad(Vector2(_width + 0.06, h + 0.06), SData.colour(c.get("back"), Color(0.1, 0.11, 0.16)), 10)
	_fill_mat = null
	_fill = _quad(Vector2(_width, h), _ok_col, 11)
	_fill_mat = _fill.material_override as StandardMaterial3D
	_fill.position.z = 0.005
	visible = false


func _quad(size: Vector2, col: Color, prio: int) -> MeshInstance3D:
	var m := MeshInstance3D.new()
	var q := QuadMesh.new()
	q.size = size
	m.mesh = q
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.albedo_color = col
	mat.no_depth_test = true
	mat.render_priority = prio
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	m.material_override = mat
	m.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(m)
	return m


## Show the bar at this share of health (0..1). Full or dead hides it.
func set_fraction(f: float, alive: bool = true) -> void:
	fraction = clampf(f, 0.0, 1.0)
	_since = 0.0
	visible = alive and fraction < 0.999
	if _fill:
		_fill.scale.x = maxf(fraction, 0.001)
		_fill.position.x = -_width * 0.5 * (1.0 - fraction)
		if _fill_mat:
			_fill_mat.albedo_color = _low_col.lerp(_ok_col, clampf(fraction * 1.6, 0.0, 1.0))


func _process(delta: float) -> void:
	if not visible:
		return
	_since += delta
	if _since > _hide_after:
		visible = false
		return
	var cam := get_viewport().get_camera_3d()
	if cam:
		var to_cam := cam.global_position - global_position
		to_cam.y = 0.0
		if to_cam.length() > 0.01:
			global_basis = Basis.looking_at(-to_cam.normalized(), Vector3.UP)
