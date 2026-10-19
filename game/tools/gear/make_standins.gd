extends SceneTree
## Builds the plain stand-in weapons (merge v3.4, Oct 12, 2026): assets/gear/standins/<kind>.tscn for sword, axe,
## hammer, bow, staff, shield and gauntlet. A held item that has no 3D model yet shows the stand-in of its kind
## (data/gear/items.json "kind"), so picking a new weapon always changes what is in the hand.
## The item axis rule (research r_attach REPORT §3.1): the origin is the grip, +Y runs up the haft to the head, +Z is
## the front (the edge, the face of a shield), the flats are on +-X. Sizes are for a 2.05 m body (Gear scales them).
##   godot --headless --path . --script res://tools/gear/make_standins.gd

const TOON := "res://look/anima_toon/toon_default.tres"
const OUT := "res://assets/gear/standins/%s.tscn"
const STEEL := Color(0.64, 0.68, 0.74)
const EDGE := Color(0.86, 0.89, 0.92)
const DARK := Color(0.2, 0.15, 0.13)
const WOOD := Color(0.46, 0.3, 0.17)
const GOLD := Color(0.86, 0.66, 0.26)


func _initialize() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path("res://assets/gear/standins"))
	for k: String in ["sword", "axe", "hammer", "bow", "staff", "shield", "gauntlet"]:
		_save(k, call("_" + k) as Node3D)
	print("STANDINS done")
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
	c.radial_segments = 12
	return c


func _box(s: Vector3) -> BoxMesh:
	var b := BoxMesh.new()
	b.size = s
	return b


func _ball(r: float) -> SphereMesh:
	var s := SphereMesh.new()
	s.radius = r
	s.height = r * 2.0
	s.radial_segments = 12
	s.rings = 6
	return s


func _prism(s: Vector3) -> PrismMesh:
	var p := PrismMesh.new()
	p.size = s
	return p


func _root(kind: String) -> Node3D:
	var r := Node3D.new()
	r.name = "standin_" + kind
	r.set_meta(&"standin_kind", kind)
	return r


func _sword() -> Node3D:
	var r := _root("sword")
	_part(r, "pommel", _ball(0.034), Vector3(0, -0.12, 0), Vector3.ZERO, GOLD)
	_part(r, "grip", _cyl(0.021, 0.023, 0.21), Vector3(0, 0.0, 0), Vector3.ZERO, DARK)
	_part(r, "guard", _box(Vector3(0.05, 0.04, 0.26)), Vector3(0, 0.125, 0), Vector3.ZERO, GOLD)
	_part(r, "blade", _box(Vector3(0.022, 0.76, 0.075)), Vector3(0, 0.525, 0), Vector3.ZERO, STEEL)
	_part(r, "blade_edge", _box(Vector3(0.012, 0.76, 0.018)), Vector3(0, 0.525, 0.044), Vector3.ZERO, EDGE)
	_part(r, "tip", _prism(Vector3(0.093, 0.13, 0.022)), Vector3(0, 0.968, 0.009), Vector3(0, 90, 0), STEEL)
	return r


func _axe() -> Node3D:
	var r := _root("axe")
	_part(r, "haft", _cyl(0.022, 0.026, 0.86), Vector3(0, 0.25, 0), Vector3.ZERO, WOOD)
	_part(r, "wrap", _cyl(0.03, 0.03, 0.18), Vector3(0, 0.0, 0), Vector3.ZERO, DARK)
	_part(r, "cap", _ball(0.03), Vector3(0, 0.69, 0), Vector3.ZERO, GOLD)
	_part(r, "head_block", _box(Vector3(0.06, 0.13, 0.09)), Vector3(0, 0.58, 0.01), Vector3.ZERO, STEEL)
	_part(r, "head_blade", _box(Vector3(0.026, 0.24, 0.13)), Vector3(0, 0.58, 0.12), Vector3.ZERO, STEEL)
	_part(r, "head_edge", _box(Vector3(0.012, 0.28, 0.026)), Vector3(0, 0.58, 0.195), Vector3.ZERO, EDGE)
	_part(r, "head_back", _box(Vector3(0.05, 0.07, 0.06)), Vector3(0, 0.58, -0.07), Vector3.ZERO, STEEL)
	return r


func _hammer() -> Node3D:
	var r := _root("hammer")
	_part(r, "haft", _cyl(0.024, 0.028, 0.78), Vector3(0, 0.22, 0), Vector3.ZERO, WOOD)
	_part(r, "wrap", _cyl(0.032, 0.032, 0.18), Vector3(0, 0.0, 0), Vector3.ZERO, DARK)
	_part(r, "pommel", _ball(0.035), Vector3(0, -0.18, 0), Vector3.ZERO, GOLD)
	_part(r, "head", _box(Vector3(0.15, 0.16, 0.3)), Vector3(0, 0.66, 0), Vector3.ZERO, STEEL)
	_part(r, "head_band", _box(Vector3(0.158, 0.045, 0.308)), Vector3(0, 0.66, 0), Vector3.ZERO, GOLD)
	_part(r, "face_front", _box(Vector3(0.12, 0.13, 0.02)), Vector3(0, 0.66, 0.158), Vector3.ZERO, EDGE)
	return r


func _bow() -> Node3D:
	var r := _root("bow")
	_part(r, "grip", _cyl(0.03, 0.03, 0.15), Vector3(0, 0, 0), Vector3.ZERO, DARK)
	_part(r, "limb_upper", _box(Vector3(0.032, 0.56, 0.04)), Vector3(0, 0.3, -0.045), Vector3(-14, 0, 0), WOOD)
	_part(r, "limb_lower", _box(Vector3(0.032, 0.56, 0.04)), Vector3(0, -0.3, -0.045), Vector3(14, 0, 0), WOOD)
	_part(r, "tip_upper", _ball(0.022), Vector3(0, 0.57, -0.112), Vector3.ZERO, GOLD)
	_part(r, "tip_lower", _ball(0.022), Vector3(0, -0.57, -0.112), Vector3.ZERO, GOLD)
	_part(r, "string", _cyl(0.004, 0.004, 1.14), Vector3(0, 0, -0.112), Vector3.ZERO, EDGE)
	return r


func _staff() -> Node3D:
	var r := _root("staff")
	_part(r, "pole", _cyl(0.021, 0.025, 1.62), Vector3(0, 0.33, 0), Vector3.ZERO, WOOD)
	_part(r, "wrap", _cyl(0.029, 0.029, 0.2), Vector3(0, 0.0, 0), Vector3.ZERO, DARK)
	_part(r, "foot", _cyl(0.028, 0.018, 0.08), Vector3(0, -0.5, 0), Vector3.ZERO, GOLD)
	_part(r, "collar", _cyl(0.04, 0.03, 0.06), Vector3(0, 1.15, 0), Vector3.ZERO, GOLD)
	_part(r, "orb", _ball(0.07), Vector3(0, 1.24, 0), Vector3.ZERO, Color(0.35, 0.82, 0.86))
	return r


func _shield() -> Node3D:
	var r := _root("shield")
	_part(r, "handle", _box(Vector3(0.04, 0.16, 0.035)), Vector3(0, 0, 0.02), Vector3.ZERO, DARK)
	_part(r, "rim", _cyl(0.34, 0.34, 0.03), Vector3(0, 0, 0.05), Vector3(90, 0, 0), GOLD)
	_part(r, "face", _cyl(0.31, 0.31, 0.045), Vector3(0, 0, 0.06), Vector3(90, 0, 0), STEEL)
	_part(r, "boss", _ball(0.075), Vector3(0, 0, 0.085), Vector3.ZERO, GOLD)
	return r


func _gauntlet() -> Node3D:
	var r := _root("gauntlet")
	_part(r, "fist", _box(Vector3(0.12, 0.15, 0.13)), Vector3(0, 0.02, 0), Vector3.ZERO, STEEL)
	_part(r, "knuckles", _box(Vector3(0.13, 0.045, 0.05)), Vector3(0, 0.07, 0.06), Vector3.ZERO, GOLD)
	_part(r, "cuff", _cyl(0.07, 0.06, 0.17), Vector3(0, -0.13, 0), Vector3.ZERO, DARK)
	_part(r, "cuff_band", _cyl(0.074, 0.074, 0.03), Vector3(0, -0.06, 0), Vector3.ZERO, GOLD)
	return r


func _save(kind: String, model: Node3D) -> void:
	var ps := PackedScene.new()
	ps.pack(model)
	var err := ResourceSaver.save(ps, OUT % kind)
	print("STANDINS %s %s" % [kind, "ok" if err == OK else "error %d" % err])
	model.free()
