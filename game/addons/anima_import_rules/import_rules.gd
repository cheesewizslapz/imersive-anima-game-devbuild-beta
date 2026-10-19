@tool
extends EditorScenePostImportPlugin
## Anima import rules (Claude, Oct 11, 2026).
## Runs on every 3D model as Godot imports it and applies the studio's tags, which come from Blender
## custom properties (Object Properties > Custom Properties, exported with Include > Custom Properties).
## A model with no tags imports exactly as before, so kits of any style stay as they are: material-name rules
## (toon_..., leaf_...) only run in files that carry at least one Anima tag (fixed Oct 11 after review).
## The tag list is in README.md next to this file.

const TOON_MATERIAL := "res://look/anima_toon/toon_default.tres"
const FOLIAGE_MATERIAL := "res://look/anima_toon/toon_foliage_default.tres"
const LAYER_PLAYER := 2
const LAYER_REACTORS := 4
const LAYER_NAMES := {"world": 1, "player": 2, "creatures": 3, "reactors": 4}
## Tags that mark a file as ours (tagged in Blender or made by the piece factory). Generic words that another
## tool might also write (group, shadow, gi, radius) don't count on their own.
const ANIMA_MARKERS := ["look", "outline", "outline_normals", "sway", "react", "view_distance", "view_fade",
	"collision_layer", "assembly_id", "part_id"]


func _get_import_options(_path: String) -> void:
	add_import_option("anima/apply_rules", true)        # untick in the Import dock to skip a file
	add_import_option("anima/toon_whole_file", false)   # tick to give a whole kit file the toon look


func _post_process(scene: Node) -> void:
	if not get_option_value("anima/apply_rules"):
		return
	var toon_all: bool = get_option_value("anima/toon_whole_file")
	var nodes := _walk(scene)
	var ours := _is_ours(nodes)
	var cache := {}
	for node: Node in nodes:
		var tags := _tags(node)
		if tags.has("group"):
			for g: String in str(tags["group"]).split(",", false):
				node.add_to_group(StringName(g.strip_edges()), true)
		if node is GeometryInstance3D:
			_geometry_rules(node, tags)
		if node is MeshInstance3D:
			_toon_rules(node, tags, cache, toon_all, ours)
		if tags.has("collision_layer"):
			_set_layer(node, _layer_bits(tags["collision_layer"]))
		if tags.has("react") and node is Node3D:
			_add_react_zone(node, tags, scene)


# --- tags -------------------------------------------------------------------------------------------

func _tags(node: Node) -> Dictionary:
	# Object custom properties land on the node, mesh-data ones on the mesh; the node wins on clashes.
	var out := {}
	if node is MeshInstance3D and node.mesh and node.mesh.has_meta("extras") and node.mesh.get_meta("extras") is Dictionary:
		out.merge(node.mesh.get_meta("extras"), true)
	if node.has_meta("extras") and node.get_meta("extras") is Dictionary:
		out.merge(node.get_meta("extras"), true)
	return out


func _is_ours(nodes: Array) -> bool:
	# True when any node or mesh in the file carries an Anima tag. Untagged files (outside kits) never change.
	for node: Node in nodes:
		var tags := _tags(node)
		for k: String in ANIMA_MARKERS:
			if tags.has(k):
				return true
	return false


func _truthy(v: Variant) -> bool:
	if v is String:
		return not (v.to_lower() in ["", "0", "false", "no", "off"])
	return bool(v)


# --- view distance, lighting, shadows ---------------------------------------------------------------

func _geometry_rules(gi: GeometryInstance3D, tags: Dictionary) -> void:
	if tags.has("view_distance"):
		var d := float(tags["view_distance"])
		if d > 0.0:
			gi.visibility_range_end = d
			gi.visibility_range_end_margin = maxf(1.0, d * 0.1)   # gap that stops flicker at the edge
			gi.visibility_range_fade_mode = GeometryInstance3D.VISIBILITY_RANGE_FADE_SELF if _truthy(tags.get("view_fade", false)) else GeometryInstance3D.VISIBILITY_RANGE_FADE_DISABLED
	if tags.has("gi"):
		match str(tags["gi"]).to_lower():
			"off", "disabled":
				gi.gi_mode = GeometryInstance3D.GI_MODE_DISABLED
			"static":
				gi.gi_mode = GeometryInstance3D.GI_MODE_STATIC
			"dynamic":
				gi.gi_mode = GeometryInstance3D.GI_MODE_DYNAMIC
	if tags.has("shadow") and not _truthy(tags["shadow"]):
		gi.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


# --- toon look (opt-in) -----------------------------------------------------------------------------

func _toon_rules(mi: MeshInstance3D, tags: Dictionary, cache: Dictionary, toon_all: bool, ours: bool) -> void:
	if mi.mesh == null:
		return
	var look := str(tags.get("look", "")).to_lower()
	var tagged := look == "toon"
	var foliage := look == "foliage"
	var hang_tag := str(tags.get("sway", "")).to_lower() == "hang"
	var box := mi.mesh.get_aabb()
	for i in mi.mesh.get_surface_count():
		var src := mi.get_surface_override_material(i)
		if src == null:
			src = mi.mesh.surface_get_material(i)
		var mat_name := src.resource_name if src != null else ""
		# Material names count only in our own files, and only lowercase toon_ / leaf_ (our naming), so a kit's
		# "Toon_Skin" or "leafsDark" stays as it was.
		var named_toon := ours and mat_name.begins_with("toon_")
		var named_leaf := ours and mat_name.begins_with("leaf_")
		if foliage or named_leaf:
			var hang := hang_tag or mat_name.begins_with("leaf_hang_")
			var fkey := ["foliage", src, box.position.y, box.size.y, hang]
			if not cache.has(fkey):
				cache[fkey] = _make_foliage(src, box, hang)
			mi.set_surface_override_material(i, cache[fkey])
			continue
		if not (toon_all or tagged or named_toon):
			continue
		if _see_through(src):
			continue   # glass and cut-outs keep their own material: the toon shader is opaque
		var key := [src, str(tags.get("outline", "")), str(tags.get("outline_normals", ""))]
		if not cache.has(key):
			cache[key] = _make_toon(src, tags)
		mi.set_surface_override_material(i, cache[key])   # on this piece only; a shared mesh stays as it was


func _see_through(src: Material) -> bool:
	return src is BaseMaterial3D and (src as BaseMaterial3D).transparency != BaseMaterial3D.TRANSPARENCY_DISABLED


func _make_toon(src: Material, tags: Dictionary) -> ShaderMaterial:
	var base: ShaderMaterial = load(TOON_MATERIAL)
	var m: ShaderMaterial = base.duplicate()
	m.resource_name = (src.resource_name if src else "piece") + "_toon"
	if src is BaseMaterial3D:
		var b := src as BaseMaterial3D
		m.set_shader_parameter("albedo", b.albedo_color)
		if b.albedo_texture:
			m.set_shader_parameter("albedo_texture", b.albedo_texture)
		if b.vertex_color_use_as_albedo:
			m.set_shader_parameter("use_vertex_color", true)
		if b.emission_enabled:
			m.set_shader_parameter("emission", b.emission)
			m.set_shader_parameter("emission_energy", b.emission_energy_multiplier)
			if b.emission_texture:
				m.set_shader_parameter("emission_texture", b.emission_texture)
	# Ink outline: on by default; tag outline = 0 / false turns it off, a number sets its width in pixels.
	if tags.has("outline") and not _truthy(tags["outline"]):
		m.next_pass = null
	elif tags.has("outline") or tags.has("outline_normals"):
		var o: ShaderMaterial = base.next_pass.duplicate()
		var px := str(tags.get("outline", "")).to_float()
		if px > 0.0:
			o.set_shader_parameter("outline_px", px)
		match str(tags.get("outline_normals", "")).to_lower():
			"smoothed":
				o.set_shader_parameter("normal_source", 1)
			"centre", "center":
				o.set_shader_parameter("normal_source", 2)
		m.next_pass = o
	return m


func _make_foliage(src: Material, box: AABB, hang: bool) -> ShaderMaterial:
	# Cut-out leaves that sway in the shared wind; the base of the plant (lowest point) stays still,
	# or for a hanging plant (tag sway = hang, or a material named leaf_hang_...) the top stays still.
	var m: ShaderMaterial = (load(FOLIAGE_MATERIAL) as ShaderMaterial).duplicate()
	m.resource_name = (src.resource_name if src else "plant") + "_foliage"
	m.set_shader_parameter("plant_base", box.position.y)
	m.set_shader_parameter("plant_height", maxf(box.size.y, 0.1))
	m.set_shader_parameter("sway_hang", hang)
	if src is BaseMaterial3D:
		var b := src as BaseMaterial3D
		m.set_shader_parameter("albedo", b.albedo_color)
		m.set_shader_parameter("albedo_texture", b.albedo_texture)   # null = plain colour card
	return m


# --- collision layers and reaction zones ------------------------------------------------------------

func _layer_bits(v: Variant) -> int:
	var s := str(v).to_lower()
	var n: int = LAYER_NAMES.get(s, s.to_int())
	return 1 << (clampi(n, 1, 32) - 1)


func _set_layer(node: Node, bits: int) -> void:
	# A collision-only stand-in (-colonly, -convcolonly) is the body itself. With -col the tag sits on the mesh
	# and Godot puts the body under it, so the tag also reaches bodies directly below (unless they have their own).
	if node is CollisionObject3D:
		(node as CollisionObject3D).collision_layer = bits
		return
	for c: Node in node.get_children():
		if c is CollisionObject3D and not (c is Area3D) and not _tags(c).has("collision_layer"):
			(c as CollisionObject3D).collision_layer = bits


func _add_react_zone(node: Node3D, tags: Dictionary, scene: Node) -> void:
	# An invisible bubble the player can walk into (the proximity-trigger idea). It only listens for the
	# player layer, so walls and props never set it off. What it says or does is attached later.
	var zone := Area3D.new()
	zone.name = "ReactZone"
	zone.collision_layer = 1 << (LAYER_REACTORS - 1)
	zone.collision_mask = 1 << (LAYER_PLAYER - 1)
	zone.monitoring = true
	zone.monitorable = false
	zone.set_meta("react", str(tags["react"]))
	zone.add_to_group(&"reactors", true)
	var shape := CollisionShape3D.new()
	shape.name = "Bubble"
	var sphere := SphereShape3D.new()
	sphere.radius = float(tags.get("radius", 2.0))
	shape.shape = sphere
	zone.add_child(shape)
	node.add_child(zone)
	zone.owner = scene
	shape.owner = scene


func _walk(n: Node) -> Array:
	var out: Array = [n]
	for c: Node in n.get_children():
		out.append_array(_walk(c))
	return out
