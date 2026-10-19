extends SceneTree
## Builds the gathering tools' toon models (skills helper, Oct 12, 2026): assets/skills/tools/{axe,pickaxe,rod,sickle}.tscn.
## The handle runs along +Y from the grip (the hand holds the origin), the working end points toward +Z, like the
## avatar's stand-in weapons. Parts named "head*" take the tier colour (data/skills/tools.json). Run:
##   godot --headless --path . --script res://tools/skills/make_tools.gd

const TOON := "res://look/anima_toon/toon_default.tres"
const OUT := "res://assets/skills/tools/%s.tscn"
const WOOD := Color(0.5, 0.3, 0.16)
const WRAP := Color(0.35, 0.16, 0.1)
const METAL := Color(0.72, 0.45, 0.2)


func _init() -> void:
	_save("axe", _axe())
	_save("pickaxe", _pickaxe())
	_save("rod", _rod())
	_save("sickle", _sickle())
	print("TOOLS done")
	quit()


func _mat(c: Color) -> Material:
	var base: Material = load(TOON)
	var m := base.duplicate() as Material
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter("albedo", c)
	return m


func _part(holder: Node3D, nm: String, mesh: Mesh, at: Vector3, rot: Vector3, c: Color) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = nm
	mi.mesh = mesh
	mi.position = at
	mi.rotation_degrees = rot
	mi.material_override = _mat(c)
	holder.add_child(mi)
	mi.owner = holder
	return mi


func _cyl(r_top: float, r_bot: float, h: float) -> CylinderMesh:
	var c := CylinderMesh.new()
	c.top_radius = r_top
	c.bottom_radius = r_bot
	c.height = h
	c.radial_segments = 10
	return c


func _box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


func _prism(s: Vector3) -> PrismMesh:
	var p := PrismMesh.new()
	p.size = s
	return p


func _axe() -> Node3D:
	var r := Node3D.new()
	r.name = "axe"
	_part(r, "handle", _cyl(0.022, 0.026, 0.78), Vector3(0, 0.27, 0), Vector3.ZERO, WOOD)
	_part(r, "wrap", _cyl(0.03, 0.03, 0.16), Vector3(0, -0.02, 0), Vector3.ZERO, WRAP)
	_part(r, "head_block", _box(Vector3(0.06, 0.12, 0.1)), Vector3(0, 0.58, 0.02), Vector3.ZERO, METAL)
	_part(r, "head_blade", _prism(Vector3(0.2, 0.16, 0.035)), Vector3(0, 0.58, 0.13), Vector3(90, 0, 0), METAL)
	_part(r, "head_poll", _box(Vector3(0.05, 0.07, 0.06)), Vector3(0, 0.58, -0.06), Vector3.ZERO, METAL)
	return r


func _pickaxe() -> Node3D:
	var r := Node3D.new()
	r.name = "pickaxe"
	_part(r, "handle", _cyl(0.022, 0.026, 0.8), Vector3(0, 0.28, 0), Vector3.ZERO, WOOD)
	_part(r, "wrap", _cyl(0.03, 0.03, 0.16), Vector3(0, -0.02, 0), Vector3.ZERO, WRAP)
	_part(r, "head_centre", _box(Vector3(0.07, 0.08, 0.09)), Vector3(0, 0.62, 0), Vector3.ZERO, METAL)
	_part(r, "head_spike_f", _prism(Vector3(0.06, 0.3, 0.05)), Vector3(0, 0.6, 0.18), Vector3(100, 0, 0), METAL)
	_part(r, "head_spike_b", _prism(Vector3(0.06, 0.24, 0.05)), Vector3(0, 0.6, -0.15), Vector3(-100, 0, 0), METAL)
	return r


func _rod() -> Node3D:
	var r := Node3D.new()
	r.name = "rod"
	_part(r, "grip", _cyl(0.026, 0.03, 0.3), Vector3(0, 0.0, 0), Vector3.ZERO, WRAP)
	_part(r, "pole", _cyl(0.008, 0.02, 1.5), Vector3(0, 0.88, 0.06), Vector3(4, 0, 0), WOOD)
	_part(r, "head_reel", _cyl(0.045, 0.045, 0.04), Vector3(0.0, 0.17, 0.05), Vector3(0, 0, 90), METAL)
	_part(r, "head_tip", _cyl(0.012, 0.012, 0.04), Vector3(0, 1.62, 0.11), Vector3.ZERO, METAL)
	_part(r, "line", _cyl(0.003, 0.003, 0.9), Vector3(0, 1.17, 0.12), Vector3.ZERO, Color(0.95, 0.95, 0.9))
	_part(r, "bobber", SphereMesh.new(), Vector3(0, 0.72, 0.12), Vector3.ZERO, Color(0.95, 0.25, 0.2)).scale = Vector3.ONE * 0.06
	return r


func _sickle() -> Node3D:
	var r := Node3D.new()
	r.name = "sickle"
	_part(r, "handle", _cyl(0.022, 0.026, 0.32), Vector3(0, 0.06, 0), Vector3.ZERO, WOOD)
	for i: int in 5:
		var a := deg_to_rad(-20.0 + i * 40.0)
		var p := Vector3(0, 0.26 + sin(a) * 0.13, 0.05 + cos(a) * 0.13)
		_part(r, "head_seg%d" % i, _box(Vector3(0.012, 0.05, 0.11)), p, Vector3(rad_to_deg(-a), 0, 0), METAL)
	return r


func _save(id: String, model: Node3D) -> void:
	var ps := PackedScene.new()
	ps.pack(model)
	var err := ResourceSaver.save(ps, OUT % id)
	print("TOOLS %s %s" % [id, "ok" if err == OK else "error %d" % err])
	model.free()
