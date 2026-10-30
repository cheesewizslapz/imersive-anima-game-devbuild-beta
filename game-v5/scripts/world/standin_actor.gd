extends RefCounted
## Stand-in bodies and props (first-playable S2, 2026-10-29). Replaces v4.3 scripts/campaign/standin_actor.gd (which
## loaded glTF bindings) with plain labelled primitives, because the opening has no approved character art yet.
## Every node made here is named STANDIN_<id> and carries a Label3D reading "STAND-IN: <name>", so nobody mistakes
## it for final art. People are an upright, broad-shouldered block figure (heroic proportions, no cute shapes):
## 1.85 m tall by default, shoulders about 0.56 m wide, muted cloth colours. No collision (stand-ins never block).

const LABEL_OFFSET := 0.45


static func _mat(colour: Color) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = colour
	m.roughness = 0.9
	return m


static func _part(parent: Node3D, mesh: Mesh, pos: Vector3, colour: Color, part_name: String) -> MeshInstance3D:
	var mi := MeshInstance3D.new()
	mi.name = part_name
	mi.mesh = mesh
	mi.position = pos
	mi.material_override = _mat(colour)
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	parent.add_child(mi)
	return mi


static func label(parent: Node3D, text: String, height: float) -> Label3D:
	var l := Label3D.new()
	l.name = "STANDIN_Label"
	l.text = "STAND-IN: " + text
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.pixel_size = 0.004
	l.font_size = 40
	l.outline_size = 10
	l.modulate = Color(1.0, 0.86, 0.5)
	l.outline_modulate = Color(0, 0, 0, 0.9)
	l.visibility_range_end = 45.0
	l.position = Vector3(0, height, 0)
	parent.add_child(l)
	return l


## A labelled, animated placeholder using the same approved body and idle as the player.
static func person(id: String, text: String, height: float = 1.85, cloth: Color = Color(0.32, 0.27, 0.22)) -> Node3D:
	var root := Node3D.new()
	root.name = "STANDIN_" + id
	var visual: Node3D = load("res://assets/characters/mannequin/mannequin_grey.glb").instantiate()
	root.add_child(visual)
	visual.scale = Vector3.ONE * (height / 1.85)
	for old in visual.find_children("*", "AnimationPlayer", true, false): old.free()
	for mesh in visual.find_children("*", "MeshInstance3D", true, false):
		var mat := StandardMaterial3D.new()
		mat.albedo_color = cloth
		mat.roughness = 1.0
		mesh.material_override = mat
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var animator := AnimationPlayer.new()
	animator.name = "IdleAnimator"
	visual.add_child(animator)
	animator.root_node = animator.get_path_to(visual)
	var source: AnimationLibrary = load("res://assets/character/ual1_lib.res")
	var library := AnimationLibrary.new()
	var idle: Animation = source.get_animation("Idle").duplicate(true)
	idle.loop_mode = Animation.LOOP_LINEAR
	library.add_animation("Idle", idle)
	animator.add_animation_library("ual1", library)
	animator.play("ual1/Idle")
	label(root, text, height + LABEL_OFFSET)
	return root


## A plain box prop (pack, shelf, crate, wagon ...). Its base sits at the root.
static func box(id: String, text: String, size: Vector3, colour: Color = Color(0.4, 0.33, 0.24)) -> Node3D:
	var root := Node3D.new()
	root.name = "STANDIN_" + id
	var m := BoxMesh.new()
	m.size = size
	_part(root, m, Vector3(0, size.y * 0.5, 0), colour, "Shape")
	label(root, text, size.y + LABEL_OFFSET)
	return root


## A flat ground ring (warning footprints, safe volumes). Not a label: the caller names it.
static func ring(diameter: float, colour: Color) -> MeshInstance3D:
	var m := CylinderMesh.new()
	m.top_radius = diameter * 0.5
	m.bottom_radius = diameter * 0.5
	m.height = 0.04
	var mi := MeshInstance3D.new()
	mi.mesh = m
	var mat := _mat(colour)
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return mi
