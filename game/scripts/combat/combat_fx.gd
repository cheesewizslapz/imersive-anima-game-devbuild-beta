extends RefCounted
## Combat feel for the player's hits (avatar helper, Oct 11, 2026): hit sparks, floating damage numbers, the
## ground slam, a tiny hit-stop and the weapon trail. Uses the armoury's scenes in res://assets/characters/fx/
## (hit_spark, ground_slam, weapon_trail: each with play(), stop(), set_strength(0..1)) when they exist,
## otherwise simple stand-ins drawn here.

const FX_DIR := "res://assets/characters/fx/"
const AVATAR_LAYER := 2
const ELEMENT_COLOURS: Dictionary = {"": Color(1.0, 0.9, 0.6), "storm": Color(0.35, 0.95, 1.0), "stone": Color(0.85, 0.6, 1.0),
	"holy": Color(1.0, 0.85, 0.35), "soul": Color(0.5, 0.6, 1.0), "fire": Color(1.0, 0.35, 0.06)}


func _scene(name: String) -> PackedScene:
	var p := FX_DIR + name + ".tscn"
	return load(p) as PackedScene if ResourceLoader.exists(p) else null


func _root(tree: SceneTree) -> Node:
	return tree.current_scene if tree.current_scene else tree.root


func spark(tree: SceneTree, pos: Vector3, element: String, kind: String) -> void:
	var ps := _scene("hit_spark")
	var col: Color = ELEMENT_COLOURS.get(element, ELEMENT_COLOURS[""])
	var fx: Node3D
	if ps:
		fx = ps.instantiate() as Node3D
		_root(tree).add_child(fx)
		fx.global_position = pos
		if fx.has_method("set_element"):
			fx.call("set_element", element)
		if fx.has_method("set_strength"):
			fx.call("set_strength", 1.0 if kind != "light" else 0.6)
		if fx.has_method("play"):
			fx.call("play")
		tree.create_timer(2.0).timeout.connect(fx.queue_free)
		return
	var mi := MeshInstance3D.new()
	var m := SphereMesh.new()
	m.radius = 0.18 if kind == "light" else 0.32
	m.height = m.radius * 2.0
	m.radial_segments = 12
	m.rings = 6
	mi.mesh = m
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = col
	mat.emission_enabled = true
	mat.emission = col
	mat.emission_energy_multiplier = 4.0
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root(tree).add_child(mi)
	mi.global_position = pos
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3.ONE * 2.6, 0.18)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.18)
	tw.chain().tween_callback(mi.queue_free)


## A floating damage number (Label3D) that rises and fades.
func number(tree: SceneTree, pos: Vector3, amount: float, kind: String) -> void:
	var l := Label3D.new()
	l.text = str(int(round(amount)))
	l.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	l.no_depth_test = true
	l.fixed_size = true
	l.pixel_size = 0.0016
	l.font_size = 40 if kind == "light" else 56
	l.outline_size = 10
	l.modulate = Color(1, 0.35, 0.3) if kind == "taken" else (Color(1, 0.95, 0.6) if kind == "light" else Color(1, 0.6, 0.2))
	l.outline_modulate = Color(0.05, 0.03, 0.08)
	_root(tree).add_child(l)
	l.global_position = pos + Vector3(randf_range(-0.3, 0.3), 0, randf_range(-0.3, 0.3))
	var tw := l.create_tween()
	tw.set_parallel(true)
	tw.tween_property(l, "global_position", l.global_position + Vector3.UP * 1.4, 0.9)
	tw.tween_property(l, "modulate:a", 0.0, 0.9).set_delay(0.35)
	tw.chain().tween_callback(l.queue_free)


func slam(tree: SceneTree, pos: Vector3, strength: float, radius: float) -> void:
	var ps := _scene("ground_slam")
	if ps:
		var fx := ps.instantiate() as Node3D
		_root(tree).add_child(fx)
		fx.global_position = pos
		if fx.has_method("set_strength"):
			fx.call("set_strength", clampf(strength, 0.0, 1.0))
		if fx.has_method("play"):
			fx.call("play")
		tree.create_timer(3.0).timeout.connect(fx.queue_free)
		return
	var mi := MeshInstance3D.new()
	var t := TorusMesh.new()
	t.inner_radius = 0.85
	t.outer_radius = 1.0
	t.rings = 48
	mi.mesh = t
	var mat := StandardMaterial3D.new()
	mat.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	mat.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	mat.albedo_color = Color(0.9, 0.8, 0.65, 0.9)
	mi.material_override = mat
	mi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_root(tree).add_child(mi)
	mi.global_position = pos + Vector3.UP * 0.1
	var tw := mi.create_tween()
	tw.set_parallel(true)
	tw.tween_property(mi, "scale", Vector3(radius, 1.0 + radius * 0.1, radius), 0.45)
	tw.tween_property(mat, "albedo_color:a", 0.0, 0.5)
	tw.chain().tween_callback(mi.queue_free)


## A tiny freeze on heavy hits (real-time timer, so it ends even while time is slowed).
func hit_stop(tree: SceneTree, seconds: float) -> void:
	if seconds <= 0.0 or Engine.time_scale < 0.99:
		return
	Engine.time_scale = 0.05
	tree.create_timer(seconds, true, false, true).timeout.connect(func() -> void: Engine.time_scale = 1.0)


## A trail behind each weapon for the length of a swing. Returns a node with tick() and finish().
func trail(tree: SceneTree, avatar: Node3D) -> Node3D:
	var holder: Node3D = load("res://scripts/combat/weapon_ribbon.gd").new()
	holder.name = "weapon_trail"
	holder.set("avatar", avatar)
	holder.set("trail_scene", _scene("weapon_trail"))
	_root(tree).add_child(holder)
	return holder
