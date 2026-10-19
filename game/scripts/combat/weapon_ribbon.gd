extends Node3D
## A weapon trail for one swing (avatar helper, Oct 11, 2026). With the armoury's weapon_trail.tscn it makes one per
## weapon, feeds it the grip-to-tip points each frame (add_points) and stops it at the end of the swing; without
## it, it draws a fading ribbon between each weapon's grip and tip from the last few frames (ImmediateMesh).

const POINTS := 14
var avatar: Node3D
var trail_scene: PackedScene
var _scenes: Array[Node] = []
var _hist: Array = []        ## per weapon: Array of [grip, tip] pairs, newest last
var _mesh: ImmediateMesh
var _mi: MeshInstance3D
var _fading: float = -1.0


func _ready() -> void:
	top_level = true
	if avatar == null:
		return
	var grips: Array = avatar.get("weapons")
	if trail_scene:
		var rec: Dictionary = avatar.get("record") if avatar.get("record") is Dictionary else {}
		var style := str(rec.get("trail_style", "flame" if str(rec.get("element", "")) == "fire" else ""))
		for _g: Variant in grips:
			var t := trail_scene.instantiate()
			if style != "" and "style" in t:
				t.set("style", style)   # before add_child: the trail builds its material in _ready
			add_child(t)
			if t is VisualInstance3D:
				(t as VisualInstance3D).layers = 1 << 1
			if t.has_method("play"):
				t.call("play")
			_scenes.append(t)
		return
	_mesh = ImmediateMesh.new()
	_mi = MeshInstance3D.new()
	_mi.mesh = _mesh
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	mat.cull_mode = BaseMaterial3D.CULL_DISABLED
	mat.vertex_color_use_as_albedo = true
	_mi.material_override = mat
	_mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_mi.layers = 1 << 1
	add_child(_mi)
	for _g: Variant in grips:
		_hist.append([])


func tick() -> void:
	if avatar == null or not is_instance_valid(avatar):
		return
	var grips: Array = avatar.get("weapons")
	if _mesh == null:
		for i: int in mini(grips.size(), _scenes.size()):
			if _scenes[i].has_method("add_points"):
				_scenes[i].call("add_points", avatar.call("weapon_base", i), avatar.call("weapon_tip", i))
		return
	for i: int in mini(grips.size(), _hist.size()):
		var h: Array = _hist[i]
		h.append([avatar.call("weapon_base", i), avatar.call("weapon_tip", i)])
		while h.size() > POINTS:
			h.pop_front()
	_draw(1.0)


func _draw(alpha: float) -> void:
	_mesh.clear_surfaces()
	var any := false
	for h: Array in _hist:
		if h.size() < 2:
			continue
		if not any:
			_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
			any = true
		else:
			# a degenerate join between strips
			_mesh.surface_set_color(Color(0, 0, 0, 0))
			_mesh.surface_add_vertex(h[0][0])
			_mesh.surface_add_vertex(h[0][0])
		for k: int in h.size():
			var a := float(k) / float(h.size() - 1) * alpha
			_mesh.surface_set_color(Color(0.55, 0.95, 1.0, a * 0.7))
			_mesh.surface_add_vertex(h[k][0])
			_mesh.surface_set_color(Color(1.0, 1.0, 1.0, a))
			_mesh.surface_add_vertex(h[k][1])
	if any:
		_mesh.surface_end()


func finish() -> void:
	for t: Node in _scenes:
		if is_instance_valid(t):
			if t.has_method("stop"):
				t.call("stop")
	if _mesh == null:
		_scenes.clear()
		_fading = 0.6   # let the armoury's ribbon fade out, then free the holder
		return
	_fading = 0.2


func _process(delta: float) -> void:
	if _fading < 0.0:
		return
	_fading -= delta
	if _fading <= 0.0:
		queue_free()
	elif _mesh == null:
		return
	elif _mesh:
		_draw(_fading / 0.2)
