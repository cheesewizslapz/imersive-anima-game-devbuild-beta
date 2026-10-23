extends Node3D
## Labelled stand-in actor (build-1-40 task D5, Claude, Oct 19, 2026). Instances the model a row of
## res://data/campaign/asset_bindings.json names, scales/tints it, and floats a "STAND-IN: <name>" Label3D above it so a
## screenshot can never pass as accepted art. Clip names are mapped case-insensitively onto six canonical names
## (idle / walk / run / attack / hit / death), so Quaternius "Idle", "RecieveHit", "Gallop" and v4.3 "idle-loop" all resolve.
## Never put this node (or its model) in the "combat_target" group: the clash dragon/demon must stay non-targets.
## build-1-40 C5 (2026-10-20, PROVISIONAL): create() / create_from_row() first ask the art registry
## (scripts/campaign/art_registry.gd, data/campaign/art_manifest.json) for real art with the role's id (or an alias):
## when the file exists the actor is built from it by setup_art() (real size, no tint, no STAND-IN label; meta
## art_track=true, art_id, accepted=false), else, or when the art fails to load, the stand-in below is built as before.
## setup(row) itself always builds the stand-in (the stand-in contract test calls it directly).

const ArtRegistry := preload("res://scripts/campaign/art_registry.gd")
const BINDINGS := "res://data/campaign/asset_bindings.json"
const SCENE := "res://scenes/campaign/standin_actor.tscn"

## Canonical clip -> accepted source names, best first (compared lowercase, after the "Armature|" prefix and "-loop" are stripped).
const SYNONYMS := {
	"idle": ["idle", "idle_neutral", "idle_2", "ready", "jump_idle"],
	"walk": ["walk", "walking"],
	"run": ["run", "running", "gallop", "sprint"],
	"attack": ["attack", "bite", "overhead_strike", "swordslash", "sword_slash", "punch", "attack_headbutt", "attack_kick", "weapon", "strike"],
	"hit": ["hit", "hitreact", "hit_react", "recievehit", "receivehit", "idle_hitreact1", "idle_hitreact2", "gethit"],
	"death": ["death", "die", "dead", "defeat"],
}
## Used by play() only when a role lacks the clip (resolve_clip() never falls back).
const FALLBACK := {"run": "walk", "attack": "idle", "hit": "idle", "death": "idle"}
const LOOPING := ["idle", "walk", "run"]

@export var role_id: String = ""

var row: Dictionary = {}
var model: Node3D = null
var label: Label3D = null
var anim: AnimationPlayer = null

static var _rows: Dictionary = {}     # role or alias -> row (cached; a row's own role wins over another row's alias)
static var _groups: Dictionary = {}   # asset group (OPEN_ASSET_*) -> Array of rows
static var _libs: Dictionary = {}     # runtime_path -> {library name: AnimationLibrary with stand-in loop modes}


static func load_bindings() -> Dictionary:
	if not _rows.is_empty():
		return _rows
	var f := FileAccess.open(BINDINGS, FileAccess.READ)
	if f == null:
		push_error("standin_actor: cannot open " + BINDINGS)
		return _rows
	var doc: Variant = JSON.parse_string(f.get_as_text())
	if doc is Dictionary:
		var rows: Array = (doc as Dictionary).get("rows", [])
		for r: Variant in rows:
			if r is Dictionary:
				_rows[str((r as Dictionary).get("role", ""))] = r
		for r: Variant in rows:
			if not r is Dictionary:
				continue
			for al: Variant in (r as Dictionary).get("aliases", []):
				if not _rows.has(str(al)):
					_rows[str(al)] = r
			for g: Variant in (r as Dictionary).get("asset_groups", []):
				if not _groups.has(str(g)):
					_groups[str(g)] = []
				(_groups[str(g)] as Array).append(r)
	return _rows


## The row for a role id or any alias the row lists (canon actor ids such as NPC251, NPC_ORIGIN_*, ORIGIN_*_P1,
## the dungeon PROV_* actors). Empty when nothing is bound.
static func binding(role: String) -> Dictionary:
	return load_bindings().get(role, {})


## The family row for a chosen origin and a family role ("ORIGIN_HUMAN", "ROLE_PARENT_A"), as stage scripts name them.
static func family_binding(origin: String, family_role: String) -> Dictionary:
	return binding(origin + ":" + family_role)


## Every row in an opening asset group (OPEN_ASSET_TOWN, OPEN_ASSET_CAMP, ...).
static func group_bindings(group: String) -> Array:
	load_bindings()
	return _groups.get(group, [])


## A ready actor for `role` (not yet in the tree), or null when the role or its model is missing.
static func create(role: String) -> Node3D:
	return create_from_row(binding(role))


## A ready actor built from one bindings row (B3: story NPCs and family members pass the row they resolved), or null.
## C5: real art from the art manifest wins when its file exists (`art` = null looks it up; {} forces the stand-in; a
## manifest row uses that row). If the art cannot be built the stand-in is built instead.
static func create_from_row(r: Dictionary, art: Variant = null) -> Node3D:
	if r.is_empty():
		return null
	var ps := load(SCENE) as PackedScene
	if ps == null:
		return null
	var a := ps.instantiate() as Node3D
	var art_row: Dictionary = (art as Dictionary) if art is Dictionary else ArtRegistry.actor_art(r)
	if not art_row.is_empty() and bool(a.call("setup_art", r, art_row)):
		return a
	if not a.call("setup", r):
		a.free()
		return null
	return a


## C5: builds the actor from the art track's model for a bindings row. Returns false (and leaves the node empty) when
## the art file is missing or does not load, so the caller can build the stand-in instead.
func setup_art(r: Dictionary, art_row: Dictionary) -> bool:
	var id := str(art_row.get("id", ""))
	var m := ArtRegistry.instantiate_path(str(art_row.get("runtime_path", "")), id, not ArtRegistry.keeps_colliders(art_row))
	if m == null:
		return false
	row = r
	role_id = str(r.get("role", role_id))
	name = "Art_" + role_id
	if model:
		model.free()
	model = m
	model.name = "Model"
	add_child(model)   # real size, origin at the feet: the stand-in scale and tint do not apply
	anim = _find_ap(model)
	if anim != null:
		_use_stand_in_libraries(str(art_row.get("runtime_path", "")))
	label = null
	set_meta(&"standin", false)
	set_meta(&"art_track", true)
	set_meta(&"art_id", id)
	set_meta(&"accepted", bool(art_row.get("accepted", false)))
	return true


## The family row for an origin, falling back to the human household when that origin has no row for the role
## (build-1-40 B3, PROVISIONAL: every origin in asset_bindings has all four roles today).
static func family_binding_or_default(origin: String, family_role: String, default_origin: String = "ORIGIN_HUMAN") -> Dictionary:
	var r := family_binding(origin, family_role)
	return r if not r.is_empty() else family_binding(default_origin, family_role)


## Turns the idle/walk loop on for a moving stand-in (B3 route steering). Returns the clip played ("" when none).
func set_moving(on: bool) -> String:
	var want := "walk" if on else "idle"
	if anim != null and anim.is_playing():
		var cur := String(anim.current_animation)
		if cur != "" and cur == resolve_clip(want):
			return cur
	return play(want)


func _ready() -> void:
	if model == null and role_id != "":
		var r := binding(role_id)
		var art_row := ArtRegistry.actor_art(r)
		if art_row.is_empty() or not setup_art(r, art_row):
			setup(r)


## Builds the actor from one bindings row. Returns false when the row is empty or its model cannot load.
func setup(r: Dictionary) -> bool:
	if r.is_empty():
		return false
	row = r
	role_id = str(r.get("role", role_id))
	name = "StandIn_" + role_id
	var path := str(r.get("runtime_path", ""))
	var ps: PackedScene = (load(path) as PackedScene) if ResourceLoader.exists(path) else null
	if ps == null:
		push_warning("standin_actor: missing model for %s: %s" % [role_id, path])
		return false
	if model:
		model.free()
	model = ps.instantiate() as Node3D
	if model == null:
		return false
	model.name = "Model"
	var s := float(r.get("scale", 1.0))
	model.scale = Vector3.ONE * s
	add_child(model)
	if r.has("tint"):
		_tint(model, r["tint"])
	anim = _find_ap(model)
	_use_stand_in_libraries(path)
	_add_label(str(r.get("label_text", "STAND-IN: " + str(r.get("name", role_id)))))
	set_meta(&"standin", true)
	set_meta(&"accepted", bool(r.get("accepted", false)))
	return true


## Source clip name for a canonical clip ("idle", "walk", ...), "" when this model has none.
## Matching is case-insensitive; exact synonyms win over a name that merely contains the word.
func resolve_clip(canonical: String) -> String:
	if anim == null:
		return ""
	var want := canonical.to_lower()
	var names := clip_names()
	var keys: Dictionary = {}   # cleaned lowercase -> real name (first wins)
	for n: String in names:
		var k := _clean(n)
		if not keys.has(k):
			keys[k] = n
	for syn: Variant in SYNONYMS.get(want, [want]):
		if keys.has(str(syn)):
			return keys[str(syn)]
	for k: Variant in keys:
		if str(k).contains(want):
			return keys[k]
	return ""


## Plays a canonical clip (falls back run->walk, attack/hit/death->idle when the role lacks it). Returns the clip played.
func play(canonical: String, blend: float = 0.2) -> String:
	var c := resolve_clip(canonical)
	if c == "" and FALLBACK.has(canonical):
		c = resolve_clip(FALLBACK[canonical])
	if c == "":
		return ""
	anim.play(c, blend)   # loop modes were set once in setup, on stand-in copies of the libraries
	return c


## Swaps the model's animation libraries for copies whose idle/walk/run clips loop and attack/hit/death clips do not.
## Copies are cached per model path and shared by stand-in actors only: the imported resource (which other systems,
## such as ambient_monster.gd, may also use) is never modified. Only clips whose loop mode changes are duplicated.
func _use_stand_in_libraries(path: String) -> void:
	if anim == null:
		return
	if not _libs.has(path):
		var want := {}   # full clip name -> loop mode
		for canonical: String in ["attack", "hit", "death"]:
			var c := resolve_clip(canonical)
			if c != "":
				want[c] = Animation.LOOP_NONE
		for canonical: String in LOOPING:   # looping wins when one clip serves both
			var c := resolve_clip(canonical)
			if c != "":
				want[c] = Animation.LOOP_LINEAR
		var prepared := {}
		for ln: StringName in anim.get_animation_library_list():
			var src := anim.get_animation_library(ln)
			var lib := AnimationLibrary.new()
			for an: StringName in src.get_animation_list():
				var a := src.get_animation(an)
				var full := String(an) if String(ln) == "" else String(ln) + "/" + String(an)
				if want.has(full) and a.loop_mode != int(want[full]):
					a = a.duplicate() as Animation
					a.loop_mode = int(want[full]) as Animation.LoopMode
				lib.add_animation(an, a)
			prepared[ln] = lib
		_libs[path] = prepared
	var libs: Dictionary = _libs[path]
	for ln: Variant in libs:
		if anim.has_animation_library(ln):
			anim.remove_animation_library(ln)
		anim.add_animation_library(ln, libs[ln])


func clip_names() -> PackedStringArray:
	var out := PackedStringArray()
	if anim == null:
		return out
	for lib: StringName in anim.get_animation_library_list():
		for n: StringName in anim.get_animation_library(lib).get_animation_list():
			out.append(String(n) if String(lib) == "" else String(lib) + "/" + String(n))
	return out


func skeleton() -> Skeleton3D:
	return _find_type(model, "Skeleton3D") as Skeleton3D if model else null


## Triangles of every mesh under the model (base LOD, index count / 3).
func triangle_count() -> int:
	var t := 0
	for mi: Node in _all(model, "MeshInstance3D"):
		var m := (mi as MeshInstance3D).mesh
		if m == null:
			continue
		if m is ArrayMesh:
			var am := m as ArrayMesh
			for i in am.get_surface_count():
				var n := am.surface_get_array_index_len(i)
				t += int((n if n > 0 else am.surface_get_array_len(i)) / 3.0)
		else:
			t += int(m.get_faces().size() / 3.0)
	return t


# ---------------------------------------------------------------------------------------------------------------------

static func _clean(n: String) -> String:
	var k := n.to_lower()
	if k.contains("/"):
		k = k.get_slice("/", k.get_slice_count("/") - 1)
	if k.contains("|"):
		k = k.get_slice("|", k.get_slice_count("|") - 1)
	return k.trim_suffix("-loop").trim_suffix("_loop")


func _add_label(text: String) -> void:
	label = Label3D.new()
	label.name = "StandInLabel"
	label.text = text
	label.billboard = BaseMaterial3D.BILLBOARD_ENABLED
	label.no_depth_test = true
	label.fixed_size = false
	label.pixel_size = 0.004
	label.font_size = 48
	label.outline_size = 12
	label.modulate = Color(1.0, 0.85, 0.2)
	label.outline_modulate = Color(0, 0, 0, 0.9)
	var top := 2.0
	var box := _aabb(model)
	if box.size != Vector3.ZERO:
		top = box.end.y
	label.position = Vector3(0, top + 0.35, 0)
	add_child(label)


## Model-space bounds of every mesh (in this node's space).
func _aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi: Node in _all(n, "MeshInstance3D"):
		var vi := mi as VisualInstance3D
		var xf := global_transform.affine_inverse() * vi.global_transform if is_inside_tree() else _rel_xf(vi)
		var b := xf * vi.get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box


func _rel_xf(n: Node3D) -> Transform3D:
	var xf := Transform3D.IDENTITY
	var c: Node = n
	while c != null and c != self:
		if c is Node3D:
			xf = (c as Node3D).transform * xf
		c = c.get_parent()
	return xf


func _tint(n: Node, tint: Variant) -> void:
	var col := Color.WHITE
	if tint is Array and (tint as Array).size() >= 3:
		var t := tint as Array
		col = Color(float(t[0]), float(t[1]), float(t[2]), float(t[3]) if t.size() > 3 else 1.0)
	for mi: Node in _all(n, "MeshInstance3D"):
		var m := mi as MeshInstance3D
		if m.mesh == null:
			continue
		for i in m.mesh.get_surface_count():
			var src := m.get_active_material(i)
			if src is BaseMaterial3D:
				var d := (src as BaseMaterial3D).duplicate() as BaseMaterial3D
				d.albedo_color = d.albedo_color * col
				m.set_surface_override_material(i, d)


static func _find_ap(n: Node) -> AnimationPlayer:
	return _find_type(n, "AnimationPlayer") as AnimationPlayer


static func _find_type(n: Node, cls: String) -> Node:
	if n == null:
		return null
	if n.is_class(cls):
		return n
	for c: Node in n.get_children():
		var f := _find_type(c, cls)
		if f:
			return f
	return null


static func _all(n: Node, cls: String) -> Array:
	var out: Array = []
	_collect(n, cls, out)
	return out


static func _collect(n: Node, cls: String, out: Array) -> void:
	if n == null:
		return
	if n.is_class(cls):
		out.append(n)
	for c: Node in n.get_children():
		_collect(c, cls, out)
