extends SceneTree
## Art registry and woodland set test (build-1-40 C5, Claude, 2026-10-20). Headless; touches no saves (paths redirected).
##  1. manifest: data/campaign/art_manifest.json loads; rows with files resolve; a missing file is "no art".
##  2. actors: StandIn.create() builds art for a role the manifest has (PROP_MARKET_STALL, BLD_OCF_INN, PROP_WAGON):
##     no STAND-IN label, meta art_track / accepted=false; buildings keep colliders, props lose them; a role with no art
##     (NPC001) and a broken art row both still get the labelled stand-in (fallback).
##  3. items: icons and pickup models land on item records; a bag pickup and a crafting station are dressed by the hub
##     module's node_added hook (stand-in shape and STAND-IN label hidden, art model in).
##  4. Tyler's woodland set: copied files match the Documents exports' sha256; items, level 10 and classes; weapon equip
##     wrappers (grip at origin, haft +Y); recipes on the family bench at Crafting 10; belt definitions; the D13 drop rule
##     (first clear by class, later 15% each); the source animation clips are not playing.
##  5. the gathering belt shows Tyler's hatchet and pickaxe: grip on the handle axis at the origin, haft +Y, strike point
##     on +X inside the model, handle radius measured by the grip modifier (the pilot hold validator cannot run here).
##  6. set dressing on a stub homestead host (same terrain sample, same frame): layer counts, every keep-clear rule,
##     shadows only on tall trees (<= 4 per 30 m cell), understory hidden past 60 m, no STAND-IN labels, accepted=false,
##     deterministic.
##   python -I tests/run_suite.py --job art_registry
const DIR := "user://art_registry_test"
const ArtRegistry := preload("res://scripts/campaign/art_registry.gd")
const StandIn := preload("res://scripts/campaign/standin_actor.gd")
const WoodlandSet := preload("res://scripts/campaign/woodland_set.gd")
const Dressing := preload("res://scripts/campaign/woodland_dressing.gd")
const CraftingStation := preload("res://scripts/campaign/crafting_station.gd")
const GatheringVisual := preload("res://scripts/gathering_motion/gathering_visual.gd")
const GripModifier := preload("res://scripts/gathering_motion/gathering_grip_modifier.gd")
const Gear := preload("res://scripts/character/gear.gd")
const EQUIPMENT := "res://data/homestead/gathering_equipment.json"
var fails := 0


## A homestead stand-in for the dressing: the real homestead terrain sample and frame, no geometry.
class StubHost extends Node3D:
	var heights: PackedFloat32Array
	var n: int = 321
	var ground_origin := Vector2(-140, -140)
	var path_points: Array[Vector2] = [Vector2(0, 8), Vector2(8, 14), Vector2(21, 17), Vector2(32, 26), Vector2(40, 37), Vector2(55, 45)]
	var water_exclusions: Array = []

	func _init() -> void:
		var cfg: Variant = JSON.parse_string(FileAccess.get_file_as_string("res://data/homestead/site.json"))
		if cfg is Dictionary:
			n = int((cfg as Dictionary).get("patch_size", 321))
			var po: Array = (cfg as Dictionary).get("patch_origin_local_xz", [-140, -140])
			ground_origin = Vector2(float(po[0]), float(po[1]))
		heights = FileAccess.get_file_as_bytes("res://data/homestead/terrain.f32").to_float32_array()

	func origin_world() -> Vector3:
		return Vector3(-1496.0, -14.354, 904.0)

	func height_at(x: float, z: float) -> float:
		if heights.size() < n * n:
			return 0.0
		var fx := clampf(x - ground_origin.x, 0, n - 1.001)
		var fz := clampf(z - ground_origin.y, 0, n - 1.001)
		var ix := int(fx)
		var iz := int(fz)
		var ax := fx - ix
		var az := fz - iz
		return lerpf(lerpf(heights[iz * n + ix], heights[iz * n + ix + 1], ax), lerpf(heights[(iz + 1) * n + ix], heights[(iz + 1) * n + ix + 1], ax), az)


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("ARTREG %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


func _info(what: String) -> void:
	print("ARTREG INFO  " + what)


func _isolate_saves() -> void:
	DirAccess.make_dir_recursive_absolute(ProjectSettings.globalize_path(DIR + "/saves"))
	var roster := root.get_node_or_null("CharacterRoster")
	if roster:
		roster.set("path", DIR + "/roster.json")
	var inv := root.get_node_or_null("Inventory")
	if inv:
		inv.set("path", DIR + "/inventory.json")
	var saves := root.get_node_or_null("SaveManager")
	if saves:
		saves.set("save_dir", DIR + "/saves/")
		saves.set("autosave_enabled", false)
	var mirror := root.get_node_or_null("SaveMirror")
	if mirror:
		mirror.set("folder_override", ProjectSettings.globalize_path(DIR + "/mirror/"))
	var photos := root.get_node_or_null("GamePhotos")
	if photos:
		photos.set("folder_override", ProjectSettings.globalize_path(DIR + "/photos/"))


func _run() -> void:
	await process_frame
	_isolate_saves()
	var t0 := Time.get_ticks_msec()
	_manifest()
	_actors()
	await _items_and_hooks()
	_woodland()
	_belt()
	await _dressing()
	_info("time_ms=%d" % (Time.get_ticks_msec() - t0))
	_finish()


# --- 1 ---------------------------------------------------------------------------------------------------------------------

func _manifest() -> void:
	var ids := ArtRegistry.ids()
	_check(ids.size() > 300, "art manifest loads", "%d ids" % ids.size())
	var with_files := 0
	var missing: Array[String] = []
	for id: Variant in ids:
		if ArtRegistry.has_art(str(id)):
			with_files += 1
		else:
			missing.append(str(id))
	_check(with_files == ids.size(), "every manifest row's runtime file exists", "%d / %d, missing %s" % [with_files, ids.size(), str(missing.slice(0, 5))])
	_check(ArtRegistry.variants("OPEN_ASSET_HOME").size() == 2 and str(ArtRegistry.row("OPEN_ASSET_HOME").get("runtime_path", "")).ends_with("HOUSE_A.gltf"),
		"a repeated id keeps its first row and lists the variants", str(ArtRegistry.variants("OPEN_ASSET_HOME").size()))
	_check(not ArtRegistry.has_art("NO_SUCH_ASSET") and ArtRegistry.instantiate("NO_SUCH_ASSET") == null, "an unknown id is no art (no crash)")
	_check(ArtRegistry.icon_path("TOOL_01_AXE") != "" and ArtRegistry.lod1_path("ENV_WL_TallVinePillar") != "" and ArtRegistry.lod1_path("ENV_WL_BellFlower") == "",
		"icon and LOD1 lookups")
	_check(ArtRegistry.set_dressing_proposals().size() >= 3, "set_dressing proposals load", str(ArtRegistry.set_dressing_proposals().size()))


# --- 2 ---------------------------------------------------------------------------------------------------------------------

func _actors() -> void:
	var holder := Node3D.new()
	root.add_child(holder)
	for role: String in ["PROP_MARKET_STALL", "BLD_OCF_INN", "PROP_WAGON"]:
		var a := StandIn.create(role)
		_check(a != null, role + " builds")
		if a == null:
			continue
		holder.add_child(a)
		var art := bool(a.get_meta(&"art_track", false))
		_check(art and str(a.get_meta(&"art_id", "")) == role and not bool(a.get_meta(&"accepted", true)),
			role + " uses the art-track model, accepted=false", "art=%s id=%s" % [art, a.get_meta(&"art_id", "")])
		_check(a.get_node_or_null("StandInLabel") == null and a.find_children("*", "Label3D", true, false).is_empty(), role + " has no STAND-IN label")
		var bodies := a.find_children("*", "CollisionObject3D", true, false).size()
		if role == "BLD_OCF_INN":
			_check(bodies > 0, "a building keeps its imported colliders", str(bodies))
		else:
			_check(bodies == 0, role + " (a prop) has no colliders", str(bodies))
		_check(int(a.call("triangle_count")) > 0, role + " has triangles", str(a.call("triangle_count")))
	var npc := StandIn.create("NPC001")
	_check(npc != null and npc.get_node_or_null("StandInLabel") != null and not bool(npc.get_meta(&"art_track", false)),
		"a role with no art keeps its labelled stand-in (NPC001)")
	if npc:
		holder.add_child(npc)
	var broken := StandIn.create_from_row(StandIn.binding("PROP_MARKET_STALL"), {"id": "PROP_MARKET_STALL", "runtime_path": "res://assets/art/none/missing.gltf"})
	_check(broken != null and broken.get_node_or_null("StandInLabel") != null and not bool(broken.get_meta(&"art_track", false)),
		"a missing art file falls back to the labelled stand-in")
	if broken:
		holder.add_child(broken)
	var forced := StandIn.create_from_row(StandIn.binding("PROP_MARKET_STALL"), {})
	_check(forced != null and forced.get_node_or_null("StandInLabel") != null, "create_from_row(row, {}) forces the stand-in")
	if forced:
		holder.add_child(forced)
	holder.queue_free()


# --- 3 ---------------------------------------------------------------------------------------------------------------------

func _items_and_hooks() -> void:
	var inv := root.get_node_or_null("Inventory")
	var host := StubHost.new()
	host.name = "StubHomestead"
	var dz := Dressing.new()
	dz.host = host
	var hub := Node3D.new()
	hub.name = "TestHub"
	root.add_child(hub)
	hub.add_child(host)
	hub.add_child(dz)   # _ready: item art + woodland register + hook; build deferred
	await process_frame
	await process_frame
	var pic := str((inv.call("item", "M_WOODCUTTING_01") as Dictionary).get("picture", "")) if inv else ""
	_check(pic == ArtRegistry.icon_path("M_WOODCUTTING_01") and pic != "", "item icon lands on the Inventory record", pic)
	var tex: Variant = inv.call("picture", {"id": "M_WOODCUTTING_01"}) if inv else null
	_check(tex is Texture2D, "Inventory.picture returns the icon texture")
	_check(str((inv.call("item", "TOOL_01_AXE") as Dictionary).get("art_model", "")) == ArtRegistry.model_path("TOOL_01_AXE"), "pickup model recorded on the item (art_model)")
	_check(ArtRegistry.apply_item_art() == 0, "apply_item_art is idempotent (never overwrites a set picture)")
	# a bag pickup and a crafting station added after the module: dressed by its node_added hook
	var pk: Node3D = (load("res://scripts/inventory/pickup.gd") as GDScript).new()
	pk.set("item_id", "M_WOODCUTTING_01")
	hub.add_child(pk)
	var st := CraftingStation.make("bench", "Family bench")
	hub.add_child(st)
	var axe_pk: Node3D = (load("res://scripts/inventory/pickup.gd") as GDScript).new()
	axe_pk.set("item_id", "EQ_WL_BATTLE_AXE")
	hub.add_child(axe_pk)
	await process_frame
	await process_frame
	var body := pk.get("_body") as Node3D
	var art := body.get_node_or_null("ArtModel") if body else null
	var prim_hidden := true
	if body:
		for c: Node in body.get_children():
			if c is MeshInstance3D and (c as MeshInstance3D).visible:
				prim_hidden = false
	_check(art != null and prim_hidden and str(pk.get_meta(&"art_id", "")) == "M_WOODCUTTING_01", "a bag pickup shows its art model (primitive hidden)")
	var ab := ArtRegistry._model_aabb(art as Node3D) if art else AABB()
	var side := maxf(ab.size.x, maxf(ab.size.y, ab.size.z)) * ((art as Node3D).scale.x if art else 0.0)
	_check(absf(side - ArtRegistry.PICKUP_SIZE) < 0.02, "pickup model sized to %.2f m" % ArtRegistry.PICKUP_SIZE, "%.3f" % side)
	var axe_body := axe_pk.get("_body") as Node3D
	_check(axe_body != null and axe_body.get_node_or_null("ArtModel") != null, "a woodland weapon pickup shows Tyler's model")
	var st_art := st.get_node_or_null("ArtModel")
	var label_hidden := true
	for c: Node in st.get_children():
		if c is Label3D and (c as Label3D).visible:
			label_hidden = false
	_check(st_art != null and label_hidden and str(st.get_meta(&"art_id", "")) == "BUILD_01_WORKBENCH" and st_art.find_children("*", "CollisionObject3D", true, false).is_empty(),
		"a crafting station shows BUILD_01_WORKBENCH, its STAND-IN label hidden, no collider")
	_check(int(dz.get("dressed")) >= 3, "the hub module dressed the new nodes through node_added", str(dz.get("dressed")))
	hub.set_meta(&"dz", dz)
	root.set_meta(&"test_hub", hub)


# --- 4 ---------------------------------------------------------------------------------------------------------------------

func _woodland() -> void:
	var d := WoodlandSet.data()
	var ex: Dictionary = (d.get("source", {}) as Dictionary).get("exports", {})
	var bad: Array[String] = []
	for f: Variant in ex.keys():
		var path := "res://assets/art/woodland_set/" + str(f)
		if FileAccess.get_sha256(path) != str(ex[f]):
			bad.append(str(f))
	_check(ex.size() == 4 and bad.is_empty(), "the four woodland files match the newest Documents exports (sha256)", str(bad))
	var inv := root.get_node_or_null("Inventory")
	for id: String in ["EQ_WL_BATTLE_AXE", "EQ_WL_CHAIN_BLADES", "TOOL_WL_AXE", "TOOL_WL_PICK"]:
		_check(inv != null and not (inv.call("item", id) as Dictionary).is_empty(), id + " is a Bag item")
	var ax: Dictionary = inv.call("item", "EQ_WL_BATTLE_AXE") if inv else {}
	var bl: Dictionary = inv.call("item", "EQ_WL_CHAIN_BLADES") if inv else {}
	_check(int(ax.get("equip_level", 0)) == 10 and int(bl.get("equip_level", 0)) == 10, "both weapons need level 10")
	_check((ax.get("allowed_classes", []) as Array) == ["Warrior"] and str(ax.get("weapon_profile", "")) == "FORM_GREATBLADE"
		and (bl.get("allowed_classes", []) as Array) == ["Ninja"] and str(bl.get("weapon_profile", "")) == "FORM_TWIN_BLADES",
		"battle-axe = Warrior Greatblade form, chain blades = Ninja Twin Blades form (canon weapon_profiles)")
	_check(str(ax.get("base_rarity", "")) == "C" and int(ax.get("base_power", 0)) == 20 and int(bl.get("base_power", 0)) == 15,
		"C rarity, band-2 canon stats (EQ_02 forms)")
	var no_ability := true
	for it: Variant in d.get("items", []):
		for k: Variant in (it as Dictionary).keys():
			if str(k).contains("abilit") or str(k).contains("skill_id"):
				no_ability = false
	_check(no_ability, "no abilities or skills on the woodland items (Tyler 2026-10-20)")
	for id: String in ["EQ_WL_BATTLE_AXE", "EQ_WL_CHAIN_BLADES"]:
		_check(Gear.is_canon(id) and Gear.has_3d(id), id + " is an equippable campaign item with a 3D model")
		var spec := Gear.weapon_spec(id, "right", 1.8)
		_check(str(spec.get("file", "")) == str(Gear.item(id).get("model", "")) and not bool(spec.get("standin", true)), id + " weapon_spec uses the wrapper, not a stand-in")
		var w := (load(str(Gear.item(id).get("model", ""))) as PackedScene).instantiate() as Node3D
		root.add_child(w)
		var box := ArtRegistry._model_aabb(w)
		_check(box.size.y > box.size.x and box.size.y > box.size.z and box.position.y < -0.05 and box.end.y > 0.5,
			id + " wrapper: haft along +Y, grip at the origin", str(box))
		var playing := false
		for ap: Node in w.find_children("*", "AnimationPlayer", true, false):
			if (ap as AnimationPlayer).is_playing():
				playing = true
		_check(not playing, id + ": the source animation clips are not playing")
		w.queue_free()
	# recipes
	var r := CraftingStation.recipe("REC_WL_AXE")
	var rp := CraftingStation.recipe("REC_WL_PICK")
	_check(str(r.get("station", "")) == "bench" and str(r.get("skill", "")) == "SK05" and int(r.get("skill_level", 0)) == 10
		and (r.get("outputs", {}) as Dictionary).has("TOOL_WL_AXE") and (rp.get("outputs", {}) as Dictionary).has("TOOL_WL_PICK"),
		"hatchet and pickaxe recipes: family bench, Crafting 10")
	_check((r.get("inputs", {}) as Dictionary).has("M_WOODCUTTING_01") and (r.get("inputs", {}) as Dictionary).has("M_MINING_01"),
		"recipes use start-area Thaelun wood and Veyrite ore")
	_check(CraftingStation.recipes_at("bench").has("REC_WL_AXE") and CraftingStation.recipe_count() == 477, "recipes in the bench book (475 canon + 2)", str(CraftingStation.recipe_count()))
	var pv := CraftingStation.preview("REC_WL_AXE")
	_check(not bool(pv.get("ok", true)) and str(pv.get("reason", "")) == "skill_level", "below Crafting 10 the recipe previews as locked", str(pv.get("reason", "")))
	var eq: Variant = JSON.parse_string(FileAccess.get_file_as_string(EQUIPMENT))
	var defs: Dictionary = (eq as Dictionary).get("definitions", {}) if eq is Dictionary else {}
	_check(defs.has("TOOL_WL_AXE") and defs.has("TOOL_WL_PICK") and str(defs["TOOL_WL_AXE"]["id"]).split("_", false, 2)[2] == "AXE"
		and str(defs["TOOL_WL_PICK"]["id"]).split("_", false, 2)[2] == "PICK", "the belt knows the hatchet (AXE) and pickaxe (PICK)")
	# D13 drop rule
	var rule := WoodlandSet.d13_rule()
	_check(not rule.is_empty(), "LOOT_D13 grant.woodland_set rule loads")
	var rng := RandomNumberGenerator.new()
	rng.seed = 7
	var w1: Array = WoodlandSet.roll_d13("CL01", true, rng)["items"]
	var n1: Array = WoodlandSet.roll_d13("CL02", true, rng)["items"]
	var o1: Array = WoodlandSet.roll_d13("CL04", true, rng)["items"]
	_check(w1.size() == 1 and str(w1[0]["id"]) == "EQ_WL_BATTLE_AXE" and n1.size() == 1 and str(n1[0]["id"]) == "EQ_WL_CHAIN_BLADES"
		and o1.size() == 1 and str(o1[0]["id"]) == "EQ_WL_BATTLE_AXE", "first clear: exactly one, class-matched (Warrior axe, Ninja blades, others axe)")
	_check(str((w1[0]["state"] as Dictionary).get("rarity", "")) == "C" and int((w1[0]["state"] as Dictionary).get("equip_level", 0)) == 10,
		"dropped weapons are rarity C, equip level 10")
	_check(str(WoodlandSet.roll_d13("CL01", true, rng)["flag"]) == "woodland_set_d13_first_clear", "first clear returns the flag to set")
	var counts := {"EQ_WL_BATTLE_AXE": 0, "EQ_WL_CHAIN_BLADES": 0}
	var trials := 4000
	for i: int in trials:
		for it: Variant in WoodlandSet.roll_d13("CL01", false, rng)["items"]:
			counts[str((it as Dictionary)["id"])] = int(counts[str((it as Dictionary)["id"])]) + 1
	var fa := float(counts["EQ_WL_BATTLE_AXE"]) / trials
	var fb := float(counts["EQ_WL_CHAIN_BLADES"]) / trials
	_check(absf(fa - 0.15) < 0.025 and absf(fb - 0.15) < 0.025, "later clears: 15% each", "%.3f / %.3f over %d" % [fa, fb, trials])
	var drops := root.get_node_or_null("Drops")
	if drops:
		var res: Dictionary = drops.call("roll_campaign", "LOOT_D13", {"rng": rng})
		_check(not res.has("error") and (res.get("items", []) as Array).size() > 0, "Drops.roll_campaign(LOOT_D13) still rolls the canon grant", str(res.get("items", [])).left(160))
		var wl_ids: Array[String] = []
		for it: Variant in res.get("items", []):
			if str((it as Dictionary).get("id", "")).begins_with("EQ_WL_"):
				wl_ids.append(str((it as Dictionary)["id"]))
		_check(wl_ids.is_empty() or wl_ids.size() == 1, "Drops.roll_campaign(LOOT_D13) without a class still gives at most one woodland weapon on a first clear", str(wl_ids))
		var warrior: Dictionary = drops.call("roll_campaign", "LOOT_D13", {"rng": rng, "class_id": "CL01"})
		var got: Array[String] = []
		for it: Variant in warrior.get("items", []):
			if str((it as Dictionary).get("id", "")).begins_with("EQ_WL_"):
				got.append(str((it as Dictionary)["id"]))
		_check(got == ["EQ_WL_BATTLE_AXE"] and (warrior.get("flags", []) as Array).has("woodland_set_d13_first_clear"),
			"Drops.roll_campaign(LOOT_D13) for a Warrior's first clear adds the woodland battle-axe and returns the first-clear flag", "%s / flags %s" % [str(got), str(warrior.get("flags", []))])


# --- 5 ---------------------------------------------------------------------------------------------------------------------

func _belt() -> void:
	for kind: String in ["AXE", "PICK"]:
		var b: Dictionary = GatheringVisual.belt_tool(kind)
		var node := b.get("node") as Node3D
		_check(str(b.get("source", "")) == "woodland" and node != null, kind + ": the belt builds Tyler's woodland tool", str(b.get("source", "")))
		if node == null:
			continue
		var tip: Vector3 = b.get("tip", Vector3.ZERO)
		var box := ArtRegistry._model_aabb(node)
		_check(box.size.y > box.size.x and box.size.y > box.size.z and box.position.y < -0.03, kind + ": haft along +Y with the grip above the butt", str(box))
		_check(tip.x > 0.15 and tip.length() > 0.35 and tip.length() < 0.6, kind + ": strike point on +X at a one-hand reach", str(tip))
		_check(box.grow(0.03).has_point(tip), kind + ": strike point lies on the model", str(tip))
		var m: Dictionary = GripModifier.measure_handle(node)
		var c: Vector3 = m.get("centre_tool", Vector3(9, 9, 9))
		var mc: Vector3 = m.get("measured_centre", Vector3(9, 9, 9))
		_check(int(m.get("vertices", 0)) > 50 and float(m.get("radius", 0.0)) > 0.012 and float(m.get("radius", 1.0)) < 0.035
			and c == Vector3.ZERO and absf(mc.x) < 0.02 and absf(mc.z) < 0.02, kind + ": grip at the origin on the handle axis (the grip fit's handle)",
			"fit radius %.3f (mesh incl. lashings %.3f) measured centre %s vertices %d" % [float(m.get("radius", 0.0)), float(m.get("measured_radius", 0.0)), mc, int(m.get("vertices", 0))])
		var legacy: Vector3 = GatheringVisual.CATALOGUE_TIPS[kind]
		_info("%s woodland tip %s vs catalogue %s; handle radius %.3f m (catalogue fit was tuned for a thinner shaft)" % [kind, tip, legacy, float(m.get("radius", 0.0))])
		node.free()
	_info("hold validator not run: it is a visual-pilot script (anima-visual-pilot/scripts/validate_holds.gd), not part of this game; on-body grip is checked by the gathering_rules job only for motion")


# --- 6 ---------------------------------------------------------------------------------------------------------------------

func _dressing() -> void:
	var hub := root.get_meta(&"test_hub") as Node3D
	var dz := hub.get_meta(&"dz") as Node3D
	var t0 := Time.get_ticks_msec()
	for _i: int in 4:
		await process_frame
	_check(bool(dz.get("built")), "set dressing built on the homestead host")
	var st: Dictionary = dz.get("stats")
	_info("dressing stats %s build_ms<=%d" % [str(st), Time.get_ticks_msec() - t0])
	_check(int(st.get("tall", 0)) >= 20 and int(st.get("mid", 0)) >= 60 and int(st.get("under", 0)) >= 250, "three forest layers placed",
		"tall %d mid %d under %d" % [int(st.get("tall", 0)), int(st.get("mid", 0)), int(st.get("under", 0))])
	_check(int(st.get("yard", 0)) >= 80 and int(st.get("breaks", 0)) >= 3 and int(st.get("glow", 0)) >= 6, "yard edges / flowers, sightline breaks and glowcaps placed",
		"yard %d breaks %d glow %d rocks %d mushrooms %d" % [int(st.get("yard", 0)), int(st.get("breaks", 0)), int(st.get("glow", 0)), int(st.get("rocks", 0)), int(st.get("mushrooms", 0))])
	var v: Array[String] = dz.call("violations")
	_check(v.is_empty(), "no piece breaks a keep-clear rule (house, door, paths, sites, gathering nodes, water)", str(v.slice(0, 4)))
	_check(int(st.get("shadow_casters_max_per_cell", 99)) <= 4, "at most 4 shadow casters per 30 m cell", str(st.get("shadow_casters_max_per_cell")))
	var root3 := dz.get_node_or_null("Dressing")
	var only_tall := true
	var under_ok := true
	var all_unaccepted := true
	var mmis := 0
	if root3:
		for c: Node in root3.get_children():
			if c is MultiMeshInstance3D:
				mmis += 1
				var g := c as MultiMeshInstance3D
				var layer := str(g.get_meta(&"layer", ""))
				if g.cast_shadow != GeometryInstance3D.SHADOW_CASTING_SETTING_OFF and layer != "tall":
					only_tall = false
				if layer == "under" and (g.visibility_range_end <= 0.0 or g.visibility_range_end > 60.0):
					under_ok = false
				if bool(g.get_meta(&"accepted", true)):
					all_unaccepted = false
	_check(only_tall, "only tall trees cast shadows")
	_check(under_ok, "understory hidden past 60 m")
	_check(all_unaccepted and mmis == int(st.get("groups", -1)), "every group is art-track accepted=false", "%d groups" % mmis)
	_check(root3 != null and root3.find_children("*", "Label3D", true, false).is_empty(), "no STAND-IN labels on art-track dressing")
	_check(mmis <= 1500, "draw groups within the provisional 1500 cap (multimesh per mesh per 30 m cell; most are hidden by visibility range)", str(mmis))
	# deterministic: a second build on the same host gives the same placements
	var dz2 := Dressing.new()
	dz2.host = hub.get_node("StubHomestead") as Node3D
	hub.add_child(dz2)
	for _i: int in 3:
		await process_frame
	var a: Dictionary = dz.get("placed")
	var b: Dictionary = dz2.get("placed")
	var same := a.size() == b.size()
	for k: Variant in a.keys():
		same = same and (a[k] as Array).size() == (b[k] as Array).size()
		if same and not (a[k] as Array).is_empty():
			same = same and ((a[k] as Array)[0] as Dictionary)["p"] == ((b[k] as Array)[0] as Dictionary)["p"]
	_check(same, "placement is deterministic (seed 20261020)")


func _finish() -> void:
	print("ARTREG RESULT %s (%d failed)" % ["PASS" if fails == 0 else "FAIL", fails])
	quit(0 if fails == 0 else 1)
