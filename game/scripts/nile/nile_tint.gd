class_name NileTint
extends RefCounted
## Recolours one copy of a Sefarrun townsperson (nile_people agent, Oct 11, 2026).
## Every townsperson GLB has three tintable materials: cloth_main, cloth_accent and skin. After the anima import
## rules they are toon materials named cloth_main_toon, cloth_accent_toon and skin_toon (shader parameter "albedo").
## NileTint gives that copy its own tinted materials and leaves every other copy as it was.
##
##   NileTint.tint($Keeper2, {"cloth_main": Color("#d6337a"), "cloth_accent": Color("#9be04a"), "skin": Color("#86d7d0")})
##   NileTint.tint_palette($Keeper2, palette_dict_from_manifest)   # {"cloth_main": "#d6337a", ...} (hex strings)
##
## Copies that share a palette share the tinted materials (cached), so a crowd with 3 palettes per kind makes only
## 3 sets of materials per kind.

const TINTABLE: PackedStringArray = ["cloth_main", "cloth_accent", "skin"]
## Materials that follow another one: skin_shade (Sefri ear fins and cheek folds) is the skin darkened,
## skin_belly (Pallu bellies and chins) is the skin lightened.
const DERIVED := {"skin_shade": ["skin", -0.28], "skin_belly": ["skin", 0.6]}

static var _cache: Dictionary = {}


## colors: {"cloth_main": Color, "cloth_accent": Color, "skin": Color} (any subset). Returns how many surfaces changed.
static func tint(root: Node, colors: Dictionary) -> int:
	var changed := 0
	for n: Node in root.find_children("*", "MeshInstance3D", true, false):
		var mi := n as MeshInstance3D
		if mi.mesh == null:
			continue
		for i in mi.mesh.get_surface_count():
			var m: Material = mi.get_surface_override_material(i)
			if m == null:
				m = mi.mesh.surface_get_material(i)
			if m == null:
				continue
			var base := m.resource_name.trim_suffix("_toon")
			var c: Color
			if colors.has(base):
				c = colors[base]
			elif DERIVED.has(base) and colors.has(DERIVED[base][0]):
				var src: Color = colors[DERIVED[base][0]]
				var amt := float(DERIVED[base][1])
				c = src.darkened(-amt) if amt < 0.0 else src.lightened(amt)
			else:
				continue
			var key := "%d|%s" % [m.get_instance_id(), c.to_html()]
			var t: Material = _cache.get(key)
			if t == null:
				t = m.duplicate()
				t.resource_name = m.resource_name
				if t is ShaderMaterial:
					(t as ShaderMaterial).set_shader_parameter("albedo", c)
				elif t is BaseMaterial3D:
					(t as BaseMaterial3D).albedo_color = c
				_cache[key] = t
			mi.set_surface_override_material(i, t)
			changed += 1
	return changed


## palette: {"cloth_main": "#rrggbb", "cloth_accent": "#rrggbb", "skin": "#rrggbb"} as in manifest.json "palettes".
static func tint_palette(root: Node, palette: Dictionary) -> int:
	var colors := {}
	for k: String in palette:
		if TINTABLE.has(k):
			colors[k] = Color.html(str(palette[k]))
	return tint(root, colors)


## Forget the cached tinted materials (call when leaving the region).
static func clear_cache() -> void:
	_cache.clear()
