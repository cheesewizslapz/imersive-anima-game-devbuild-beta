class_name LifeUtil
extends RefCounted
## Small shared helpers for the "signs of life" pieces (Claude, Oct 11, 2026).
## Everything here is static: call LifeUtil.night_amount(get_tree()) and so on.

## Physics layer numbers (Project Settings > Layer Names > 3D Physics).
const LAYER_WORLD := 1
const LAYER_PLAYER := 2
const LAYER_CREATURES := 3
const LAYER_REACTORS := 4

## Every pet, bot, creature and visitor joins this group, with its kind in meta "life_kind",
## so triggers can notice each other ("a bot passing a pet says something").
const ACTOR_GROUP := &"life_actor"


## Set this (0..1) to force the night factor when the scene has no day/night node (-1 = not forced).
static var night_fallback: float = -1.0


## Night factor 0 (day) .. 1 (night). Reads the first node in group "day_night" (its `night_amount`, or
## `mood` on the older DayNight). Without one it is day (or night_fallback). It never reads the shader
## global back: outside the editor that stalls the renderer. Cheap enough to call a few times a second.
static func night_amount(tree: SceneTree) -> float:
	if tree == null:
		return 0.0
	var dn: Node = tree.get_first_node_in_group(&"day_night")
	if dn != null:
		var v: Variant = dn.get(&"night_amount")
		if v == null:
			v = dn.get(&"mood")
		if v is float or v is int:
			return clampf(float(v), 0.0, 1.0)
	return clampf(night_fallback, 0.0, 1.0) if night_fallback >= 0.0 else 0.0


## The player: the first node in group "player" (the garage Player adds itself there).
static func player(tree: SceneTree) -> Node3D:
	if tree == null:
		return null
	return tree.get_first_node_in_group(&"player") as Node3D


static func flat(v: Vector3) -> Vector3:
	return Vector3(v.x, 0.0, v.z)


static func flat_distance(a: Vector3, b: Vector3) -> float:
	return Vector2(a.x - b.x, a.z - b.z).length()


## Heading (rotation.y) that points a model along `dir`. Pieces from Blender face -Y there, which is +Z in Godot.
static func yaw_for(dir: Vector3, faces_plus_z: bool = true) -> float:
	return atan2(dir.x, dir.z) if faces_plus_z else atan2(-dir.x, -dir.z)


## Ray straight down: the ground height under `pos`, looking from `up` metres above to `down` metres below.
## Returns NAN when there is nothing there (or the node is not in a world yet).
static func ground_height(node: Node3D, pos: Vector3, up: float, down: float, mask: int, exclude: Array[RID] = []) -> float:
	var hit := ray(node, pos + Vector3.UP * up, pos - Vector3.UP * down, mask, exclude)
	if hit.is_empty():
		return NAN
	var p: Vector3 = hit["position"]
	return p.y


## One physics ray (bodies only, not trigger areas). Empty when nothing is hit.
static func ray(node: Node3D, from: Vector3, to: Vector3, mask: int, exclude: Array[RID] = []) -> Dictionary:
	if node == null or not node.is_inside_tree() or mask == 0:
		return {}
	var space := node.get_world_3d().direct_space_state
	if space == null:
		return {}
	var q := PhysicsRayQueryParameters3D.create(from, to, mask, exclude)
	q.collide_with_areas = false
	return space.intersect_ray(q)


## The physics bodies inside `root`, so a creature's own rays can skip them.
static func own_rids(root: Node) -> Array[RID]:
	var out: Array[RID] = []
	if root is CollisionObject3D:
		out.append((root as CollisionObject3D).get_rid())
	for c: Node in root.get_children():
		out.append_array(own_rids(c))
	return out


## Joins the shared actor group with a kind, so others can recognise it.
static func register_actor(node: Node, kind: String) -> void:
	node.set_meta(&"life_kind", kind)
	node.add_to_group(ACTOR_GROUP)


static func kind_of(node: Node) -> String:
	if node == null:
		return ""
	return str(node.get_meta(&"life_kind", ""))


## The ProximityTrigger directly under `node`, if it has one.
static func trigger_of(node: Node) -> ProximityTrigger:
	if node == null:
		return null
	for c: Node in node.get_children():
		if c is ProximityTrigger:
			return c as ProximityTrigger
	return null


## First descendant called `part` (exact name, then a name that starts with it, e.g. "terminal_holo2").
static func find_part(root: Node, part: String) -> Node3D:
	if root == null:
		return null
	var exact := root.find_child(part, true, false) as Node3D
	if exact:
		return exact
	return root.find_child(part + "*", true, false) as Node3D


## Highest point (world Y) of the meshes under `root`, looking `depth` levels down; NAN when it has none.
static func visual_top(root: Node, depth: int = 4) -> float:
	var top := -INF
	for mi: MeshInstance3D in meshes_under(root, depth):
		if mi.mesh == null:
			continue
		var box := mi.global_transform * mi.get_aabb()
		top = maxf(top, box.end.y)
	return top if top > -INF else NAN


static func meshes_under(root: Node, depth: int) -> Array[MeshInstance3D]:
	var out: Array[MeshInstance3D] = []
	if root is MeshInstance3D:
		out.append(root as MeshInstance3D)
	if depth > 0:
		for c: Node in root.get_children():
			if c is SpeechBubble:
				continue
			out.append_array(meshes_under(c, depth - 1))
	return out


# --- animation ---------------------------------------------------------------------------------------

static func find_animation_player(root: Node) -> AnimationPlayer:
	if root is AnimationPlayer:
		return root as AnimationPlayer
	for c: Node in root.get_children():
		var ap := find_animation_player(c)
		if ap:
			return ap
	return null


## Best animation for a list of wishes: exact names first ("idle-loop"), then any animation whose name
## contains the wish without its -loop ending ("Armature|Idle_Loop" matches "idle"). "" when none fits.
static func best_animation(ap: AnimationPlayer, wanted: PackedStringArray) -> String:
	if ap == null:
		return ""
	for w: String in wanted:
		if ap.has_animation(w):
			return w
	var all := ap.get_animation_list()
	for w: String in wanted:
		var key := w.to_lower().replace("-loop", "").replace("_loop", "")
		for a: String in all:
			if a.to_lower().contains(key):
				return a
	return ""


## Plays the best match (looping it), unless it is already playing. Returns the name, or "".
static func play_best(ap: AnimationPlayer, wanted: PackedStringArray, blend: float = 0.25) -> String:
	var anim_name := best_animation(ap, wanted)
	if anim_name == "":
		return ""
	if ap.current_animation != anim_name or not ap.is_playing():
		var a := ap.get_animation(anim_name)
		if a and a.loop_mode == Animation.LOOP_NONE:
			a.loop_mode = Animation.LOOP_LINEAR
		ap.play(anim_name, blend)
	return anim_name


# --- glow --------------------------------------------------------------------------------------------

## Gives a mesh its own copies of its materials (so changing its glow never touches other pieces that
## share them) and returns them, one per surface (null where a surface has none).
static func own_materials(mi: MeshInstance3D) -> Array[Material]:
	var out: Array[Material] = []
	if mi == null or mi.mesh == null:
		return out
	if mi.material_override:
		if not mi.material_override.has_meta(&"life_owned"):
			mi.material_override = mi.material_override.duplicate()
			mi.material_override.set_meta(&"life_owned", true)
		out.append(mi.material_override)
		return out
	for i: int in mi.mesh.get_surface_count():
		var m: Material = mi.get_surface_override_material(i)
		if m == null:
			m = mi.mesh.surface_get_material(i)
		if m == null:
			out.append(null)
			continue
		if not m.has_meta(&"life_owned"):
			m = m.duplicate()
			m.set_meta(&"life_owned", true)
			mi.set_surface_override_material(i, m)
		out.append(m)
	return out


## Glow strength of a material: the toon shader's `emission_energy`, or a standard material's multiplier.
static func emission_energy(m: Material) -> float:
	if m is ShaderMaterial:
		var v: Variant = (m as ShaderMaterial).get_shader_parameter(&"emission_energy")
		return float(v) if v != null else 1.0
	if m is BaseMaterial3D:
		return (m as BaseMaterial3D).emission_energy_multiplier
	return 1.0


static func set_emission_energy(m: Material, energy: float) -> void:
	if m is ShaderMaterial:
		(m as ShaderMaterial).set_shader_parameter(&"emission_energy", energy)
	elif m is BaseMaterial3D:
		(m as BaseMaterial3D).emission_energy_multiplier = energy


## A plain glowing material for placeholder and effect meshes (energy above 1 blooms in the anime look).
static func glow_material(color: Color, energy: float = 2.0, transparent: bool = false) -> StandardMaterial3D:
	var m := StandardMaterial3D.new()
	m.albedo_color = Color(color.r * 0.4, color.g * 0.4, color.b * 0.4, color.a)
	m.roughness = 1.0
	m.emission_enabled = true
	m.emission = color
	m.emission_energy_multiplier = energy
	if transparent:
		m.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
		m.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
		m.cull_mode = BaseMaterial3D.CULL_DISABLED
		m.no_depth_test = false
	return m
