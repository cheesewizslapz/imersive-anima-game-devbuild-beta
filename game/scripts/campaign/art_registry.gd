extends RefCounted
## Art registry (build-1-40 C5, Claude, 2026-10-20, PROVISIONAL). Reads the art track's manifest
## res://data/campaign/art_manifest.json and answers "is there real art for this id?" for every system that shows a
## stand-in today: story actors and props (standin_actor.gd create / create_from_row), buildings, crafting stations,
## bag pickups and item icons. A row whose runtime file exists replaces the stand-in; a missing or broken file keeps the
## stand-in (the fallback never goes away). Art is never accepted here: every node made from the manifest carries
## meta accepted=false and art_id, but no STAND-IN Label3D (Tyler, 2026-10-20: the label is only for stand-ins).
## Static and stateless apart from the parsed manifest cache, so tests and modules call it without an instance:
##   const ArtRegistry := preload("res://scripts/campaign/art_registry.gd")
## Manifest ids: an asset_bindings role (BLD_OCF_*, PROP_*), an item id of items_campaign (M_*, MAT_*, TOOL_*, BUILD_*),
## or a set-dressing ENV_* id. A repeated id (OPEN_ASSET_HOME has houses A and B) keeps its first row as the main one
## and lists the others in variants(id).

const MANIFEST := "res://data/campaign/art_manifest.json"
const PICKUP_SCRIPT := "res://scripts/inventory/pickup.gd"
const STATION_SCRIPT := "res://scripts/campaign/crafting_station.gd"
## Canon station kinds (recipes_campaign "stations") -> the art track's station model. "cultivated bed" has no model of
## its own: the planter box stands in for it (PROVISIONAL).
const STATION_ART := {
	"alembic": "BUILD_01_ALEMBIC", "animal shelter": "BUILD_01_ANIMAL_SHELTER", "bench": "BUILD_01_WORKBENCH",
	"cultivated bed": "BUILD_01_PLANTER", "flow workstation": "BUILD_01_FLOW_WORKSTATION", "forge": "BUILD_01_FORGE",
	"hearth": "BUILD_01_HEARTH", "inscription table": "BUILD_01_INSCRIPTION_TABLE", "kiln": "BUILD_01_KILN",
	"lapidary wheel": "BUILD_01_LAPIDARY_WHEEL",
}
## Kinds whose imported '-colonly' colliders are kept when an actor is made from them (they never move). Props such as
## Bartle's wagon move along routes and lose their colliders, so a route's ground ray never lands on its own body.
const STATIC_KINDS: Array[String] = ["building"]
## Largest side of a bag pickup model (m).
const PICKUP_SIZE := 0.38

static var _rows: Dictionary = {}       ## id -> first row
static var _variants: Dictionary = {}   ## id -> Array of every row with that id
static var _set_dressing: Array = []    ## the manifest's placement proposals
static var _loaded: bool = false
static var _exists: Dictionary = {}     ## res path -> bool (ResourceLoader.exists is not free)
## Woodland-set pickups and other non-manifest overrides: item id -> res path of a model (woodland_set.gd fills it).
static var extra_pickups: Dictionary = {}


static func load_manifest() -> Dictionary:
	if _loaded:
		return _rows
	_loaded = true
	if not FileAccess.file_exists(MANIFEST):
		push_warning("art_registry: no manifest at " + MANIFEST)
		return _rows
	var doc: Variant = JSON.parse_string(FileAccess.get_file_as_string(MANIFEST))
	if not (doc is Dictionary):
		push_warning("art_registry: manifest does not parse")
		return _rows
	for r: Variant in (doc as Dictionary).get("rows", []):
		if not (r is Dictionary):
			continue
		var id := str((r as Dictionary).get("id", ""))
		if id == "":
			continue
		if not _rows.has(id):
			_rows[id] = r
			_variants[id] = []
		(_variants[id] as Array).append(r)
	_set_dressing = (doc as Dictionary).get("set_dressing", []) if (doc as Dictionary).get("set_dressing") is Array else []
	return _rows


## Drops the cache (tests).
static func reset() -> void:
	_rows = {}
	_variants = {}
	_set_dressing = []
	_loaded = false
	_exists = {}


static func row(id: String) -> Dictionary:
	return load_manifest().get(id, {})


static func variants(id: String) -> Array:
	load_manifest()
	return _variants.get(id, [])


static func ids() -> Array:
	return load_manifest().keys()


static func set_dressing_proposals() -> Array:
	load_manifest()
	return _set_dressing


static func _file_ok(path: String) -> bool:
	if path == "":
		return false
	if not _exists.has(path):
		_exists[path] = ResourceLoader.exists(path)
	return bool(_exists[path])


## True when the manifest has a row for `id` and its runtime model is in the project.
static func has_art(id: String) -> bool:
	return _file_ok(str(row(id).get("runtime_path", "")))


static func model_path(id: String) -> String:
	var p := str(row(id).get("runtime_path", ""))
	return p if _file_ok(p) else ""


## The far LOD file (set-dressing trees, rocks, logs, arches), "" when the row has none.
static func lod1_path(id: String) -> String:
	var p: Variant = row(id).get("lod1_path")
	return str(p) if p != null and _file_ok(str(p)) else ""


static func icon_path(id: String) -> String:
	var p := str(row(id).get("icon_path", ""))
	return p if _file_ok(p) else ""


static func tri_count(id: String) -> int:
	return int(row(id).get("tri_count", 0))


## A new instance of the art model for `id` (null when there is none or it fails to load), tagged with art_id and
## accepted=false. strip_colliders removes the imported '-colonly' static bodies (moving or decorative uses).
static func instantiate(id: String, strip_colliders: bool = false) -> Node3D:
	return instantiate_path(model_path(id), id, strip_colliders)


static func instantiate_path(path: String, id: String, strip_colliders: bool = false) -> Node3D:
	if path == "" or not _file_ok(path):
		return null
	var ps := load(path) as PackedScene
	if ps == null:
		return null
	var n := ps.instantiate() as Node3D
	if n == null:
		return null
	if strip_colliders:
		_strip_colliders(n)
	tag(n, id)
	return n


static func tag(n: Node, id: String) -> void:
	n.set_meta(&"art_id", id)
	n.set_meta(&"art_track", true)
	n.set_meta(&"accepted", bool(row(id).get("accepted", false)))


static func _strip_colliders(n: Node) -> void:
	for c: Node in n.find_children("*", "CollisionObject3D", true, false):
		c.get_parent().remove_child(c)
		c.free()


# --- actors (standin_actor.gd) -----------------------------------------------------------------------------------------

## The manifest row that replaces a bindings row's stand-in, {} when none: the row's own role first, then its aliases.
## Only rows whose model file exists count, so a missing file keeps the stand-in.
static func actor_art(binding_row: Dictionary) -> Dictionary:
	if binding_row.is_empty():
		return {}
	var keys: Array = [str(binding_row.get("role", ""))]
	keys.append_array(binding_row.get("aliases", []))
	for k: Variant in keys:
		if has_art(str(k)):
			return row(str(k))
	return {}


## Whether an actor made from this manifest row keeps the imported colliders.
static func keeps_colliders(art_row: Dictionary) -> bool:
	return STATIC_KINDS.has(str(art_row.get("kind", "")))


# --- items: icons and pickups ------------------------------------------------------------------------------------------

## Fills the empty "picture" of every item record the manifest has an icon for (Inventory records and the Gear canon
## records, which are the same dictionaries the Bag, tooltips and paper doll read) and records the pickup model as
## "art_model". Never overwrites a picture that is already set. Returns how many records changed.
static func apply_item_art() -> int:
	var tree := Engine.get_main_loop() as SceneTree
	var inv: Node = tree.root.get_node_or_null(^"Inventory") if tree else null
	var stores: Array = []
	if inv:
		var loot: Variant = inv.get("_loot")
		if loot is Dictionary:
			stores.append(loot)
	var gear: GDScript = load("res://scripts/character/gear.gd") as GDScript
	if gear:
		var canon: Variant = gear.call("canon_items")
		if canon is Dictionary:
			stores.append(canon)
	var n := 0
	for id: Variant in load_manifest().keys():
		var ic := icon_path(str(id))
		var mp := model_path(str(id))
		for s: Variant in stores:
			var rec: Variant = (s as Dictionary).get(str(id))
			if not (rec is Dictionary):
				continue
			var d: Dictionary = rec
			var changed := false
			if ic != "" and str(d.get("picture", "")) == "":
				d["picture"] = ic
				changed = true
			if mp != "" and str(d.get("art_model", "")) == "":
				d["art_model"] = mp
				changed = true
			if changed:
				n += 1
	return n


## The model a bag pickup of this item should show ("" = keep the primitive shape).
static func pickup_model_path(item_id: String) -> String:
	if extra_pickups.has(item_id) and _file_ok(str(extra_pickups[item_id])):
		return str(extra_pickups[item_id])
	return model_path(item_id)


## Replaces a bag pickup's primitive shape (scripts/inventory/pickup.gd builds a sphere / prism in its _body) by the
## item's art model, scaled to PICKUP_SIZE. Keeps the glow light, the bob and turn, the pick body and every rule of the
## pickup. Returns true when art was put in.
static func dress_pickup(p: Node) -> bool:
	if p == null or not is_instance_valid(p) or p.has_meta(&"art_id"):
		return false
	var item_id := str(p.get("item_id"))
	var path := pickup_model_path(item_id)
	if path == "":
		return false
	var body := p.get("_body") as Node3D
	if body == null:
		return false
	var m := instantiate_path(path, item_id, true)
	if m == null:
		return false
	_hide_unanimate(m)
	m.name = "ArtModel"
	var box := _model_aabb(m)
	var side := maxf(box.size.x, maxf(box.size.y, box.size.z))
	var s := PICKUP_SIZE / side if side > 0.001 else 1.0
	m.scale = Vector3.ONE * s
	m.position = -box.get_center() * s
	for c: Node in body.get_children():
		if c is MeshInstance3D:
			(c as MeshInstance3D).visible = false
	body.add_child(m)
	for mi: Node in m.find_children("*", "GeometryInstance3D", true, false):
		(mi as GeometryInstance3D).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	tag(p, item_id)
	return true


# --- crafting stations ---------------------------------------------------------------------------------------------------

## Replaces a crafting station's stand-in box and its STAND-IN label (scripts/campaign/crafting_station.gd) by the art
## track's station model for its kind. The station's use, hint and grounding are untouched; the model's colliders are
## removed (the box had none, and the station's ground ray must not land on its own model).
static func dress_station(st: Node) -> bool:
	if st == null or not is_instance_valid(st) or st.has_meta(&"art_id"):
		return false
	var id := str(STATION_ART.get(str(st.get("kind")), ""))
	if id == "" or not has_art(id):
		return false
	var m := instantiate(id, true)
	if m == null:
		return false
	m.name = "ArtModel"
	for c: Node in st.get_children():
		if c is MeshInstance3D or c is Label3D:
			(c as Node3D).visible = false
	st.add_child(m)
	tag(st, id)
	return true


## Dresses `n` when it is a bag pickup or a crafting station (a node_added hook calls this deferred, after _ready).
static func dress_node(n: Node) -> bool:
	if n == null or not is_instance_valid(n):
		return false
	var s: Script = n.get_script() as Script
	if s == null:
		return false
	if s.resource_path == PICKUP_SCRIPT:
		return dress_pickup(n)
	if s.resource_path == STATION_SCRIPT:
		return dress_station(n)
	return false


## Cheap pre-filter for a node_added hook (true for the two script types dress_node handles).
static func wants(n: Node) -> bool:
	var s: Script = n.get_script() as Script
	return s != null and (s.resource_path == PICKUP_SCRIPT or s.resource_path == STATION_SCRIPT)


# --- helpers ---------------------------------------------------------------------------------------------------------------

## Stops any imported AnimationPlayer (Tyler's clips stay unused: no autoplay, no ability).
static func _hide_unanimate(n: Node) -> void:
	for ap: Node in n.find_children("*", "AnimationPlayer", true, false):
		(ap as AnimationPlayer).autoplay = ""
		(ap as AnimationPlayer).stop()


## Bounds of every mesh under `n`, in n's own space (n may be outside the tree).
static func _model_aabb(n: Node3D) -> AABB:
	var box := AABB()
	var first := true
	for mi: Node in n.find_children("*", "MeshInstance3D", true, false):
		var xf := Transform3D.IDENTITY
		var c: Node = mi
		while c != null and c != n:
			if c is Node3D:
				xf = (c as Node3D).transform * xf
			c = c.get_parent()
		var b := xf * (mi as MeshInstance3D).get_aabb()
		box = b if first else box.merge(b)
		first = false
	return box
