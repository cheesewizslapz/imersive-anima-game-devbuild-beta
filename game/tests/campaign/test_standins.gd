extends SceneTree
## Stand-in bindings test (build-1-40 task D5, Claude, Oct 19, 2026). For every row of res://data/campaign/asset_bindings.json:
## the runtime model exists and instantiates through scenes/campaign/standin_actor.tscn; its bytes match source_sha256;
## the row is a labelled stand-in (standin:true, accepted:false, a "STAND-IN: " Label3D on the actor); skinned roles
## have a Skeleton3D; every expected clip resolves (case-insensitive canonical names); the triangle count is within
## tri_budget (budget_policy "warn" rows, the dragon and demon, only warn); idle/walk/run loop on stand-in copies of the
## animation libraries. Coverage is derived HERE from res://data/canon (creatures <= 40, R01-R03 NPCs, family cast, R01
## mounts, bosses of dungeons starting <= 40, opening_build_assets ids) and res://data/campaign (dungeon provisional actors,
## every actor id the stage scripts and dungeon runs name): each must be a row role, alias or asset group, or listed
## missing; every campaign-data actor id must resolve through standin_actor.binding(). No stand-in sits in the
## "combat_target" group. Touches no saves (paths redirected anyway). Fix round Oct 20, 2026.
##   python -I tests/run_suite.py --job standins
const BINDINGS := "res://data/campaign/asset_bindings.json"
const ACTOR := "res://scripts/campaign/standin_actor.gd"
const DIR := "user://standins_test"
const StandIn := preload("res://scripts/campaign/standin_actor.gd")
## Canon opening_build_assets.json ids (docs/review/full-game-design/data; that file is not copied into res://data/canon).
const OPEN_ASSET_IDS := ["OPEN_ASSET_FOREST", "OPEN_ASSET_FAMILY", "OPEN_ASSET_HOME", "OPEN_ASSET_CAMP", "OPEN_ASSET_DRAGON",
	"OPEN_ASSET_DEMON", "OPEN_ASSET_BARTLE", "OPEN_ASSET_SCAVENGER", "OPEN_ASSET_TOWN", "OPEN_ASSET_GRAVE", "OPEN_ASSET_SOUND"]
const ACTOR_ID_RE := "^(NPC\\d{3}|NPC_ORIGIN_[A-Z0-9_]+|ORIGIN_[A-Z_]+_(P1|P2|BROTHER|SISTER)|PROV_[A-Z_]+|ENEMY_[A-Z_]+|CR\\d{3}|MOUNT\\d{2})$"
var fails := 0
var warns := 0


func _initialize() -> void:
	_run.call_deferred()


func _check(ok: bool, what: String, detail: String = "") -> void:
	if not ok:
		fails += 1
	print("STANDIN %s  %s  %s" % ["PASS" if ok else "FAIL", what, detail])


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
	var f := FileAccess.open(BINDINGS, FileAccess.READ)
	_check(f != null, "bindings file opens", BINDINGS)
	if f == null:
		_finish()
		return
	var doc: Variant = JSON.parse_string(f.get_as_text())
	_check(doc is Dictionary, "bindings parse as a JSON object")
	if not doc is Dictionary:
		_finish()
		return
	var rows: Array = (doc as Dictionary).get("rows", [])
	var missing: Array = (doc as Dictionary).get("missing", [])
	var required: Array = (doc as Dictionary).get("required_roles", [])
	_check(rows.size() > 0, "bindings have rows", str(rows.size()))

	# --- coverage, derived from CANON in this test (not from the file's own rows), so a real 1-40 gap fails ---
	var bound := {}    # row roles
	var covers := {}   # row roles, aliases and asset groups
	var dup := PackedStringArray()
	for r: Variant in rows:
		var rd := r as Dictionary
		var id := str(rd.get("role", ""))
		if bound.has(id):
			dup.append(id)
		bound[id] = true
		covers[id] = true
		for al: Variant in rd.get("aliases", []):
			covers[str(al)] = true
		for g: Variant in rd.get("asset_groups", []):
			covers[str(g)] = true
	var listed_missing := {}
	for m: Variant in missing:
		listed_missing[str((m as Dictionary).get("role", ""))] = true
	var refs := _campaign_actor_refs()
	var canon_req := _canon_required(refs)
	_check(canon_req.size() >= 100, "canon-derived required set is non-trivial", str(canon_req.size()))
	var unbound := PackedStringArray()
	var missing_but_bound := PackedStringArray()
	for req: String in canon_req:
		if not covers.has(req) and not listed_missing.has(req):
			unbound.append(req)
	for k: Variant in listed_missing:
		if covers.has(str(k)):
			missing_but_bound.append(str(k))
	_check(unbound.is_empty(), "every canon 1-40 role is bound or listed missing", ", ".join(unbound))
	_check(missing_but_bound.is_empty(), "nothing is both bound and listed missing", ", ".join(missing_but_bound))
	var file_req := {}
	for q: Variant in required:
		file_req[str(q)] = true
	var not_in_file := PackedStringArray()
	for req: String in canon_req:
		if not file_req.has(req):
			not_in_file.append(req)
	_check(not_in_file.is_empty(), "the file's required_roles holds every canon-derived id", ", ".join(not_in_file))
	_check(dup.is_empty(), "no role is bound twice", ", ".join(dup))
	_check(not listed_missing.has("ENEMY_FAILED_ASSEMBLY") and not canon_req.has("ENEMY_FAILED_ASSEMBLY"),
		"D11 (levels 80-84) actor is outside 1-40")

	# --- every actor id the campaign data names resolves to a real row through standin_actor (roles or aliases) ---
	var unresolved_refs := PackedStringArray()
	for id: String in refs:
		if StandIn.binding(id).is_empty():
			unresolved_refs.append(id)
	_check(refs.size() > 20 and unresolved_refs.is_empty(), "campaign data actor ids resolve to bindings (%d ids)" % refs.size(), ", ".join(unresolved_refs))
	_check(str(StandIn.binding("NPC251").get("role", "")) == "FAMILY_ORIGIN_HUMAN_P1", "alias NPC251 -> FAMILY_ORIGIN_HUMAN_P1")
	_check(str(StandIn.binding("PROV_HOSTILE_SCAVENGER").get("role", "")) == "PROV_HOSTILE_SCAVENGER", "D02 hostile scavenger is bound")
	_check(str(StandIn.binding("ENEMY_CARGO_THIEF").get("role", "")) == "PROV_CARGO_THIEF", "old key ENEMY_CARGO_THIEF still resolves")
	_check(str(StandIn.family_binding("ORIGIN_ELF", "ROLE_SISTER").get("role", "")) == "FAMILY_ORIGIN_ELF_SISTER",
		"family_binding(ORIGIN_ELF, ROLE_SISTER)", str(StandIn.family_binding("ORIGIN_ELF", "ROLE_SISTER").get("role", "")))
	for g: String in ["OPEN_ASSET_FAMILY", "OPEN_ASSET_TOWN", "OPEN_ASSET_CAMP", "OPEN_ASSET_GRAVE", "OPEN_ASSET_BARTLE", "OPEN_ASSET_SCAVENGER"]:
		_check(StandIn.group_bindings(g).size() > 0, "asset group has rows: " + g, str(StandIn.group_bindings(g).size()))
	for k: String in ["FAMILY_ORIGIN_HUMAN_P1", "NPC001", "NPC003", "NPC004", "NPC323", "CR001", "CR002", "CR022",
			"OPEN_ASSET_DRAGON", "OPEN_ASSET_DEMON", "PROP_WAGON", "BARTLE_PACK_ANIMAL", "MOUNT08", "PROP_GRAVE",
			"PROP_CAMPFIRE", "PROP_TENT", "PROP_MARKET_STALL", "PROP_CART", "BLD_OCF_INN", "BLD_CONF_INN", "TOWNSFOLK_M_A"]:
		_check(bound.has(k), "role present: " + k)

	# --- per row ---
	var holder := Node3D.new()
	root.add_child(holder)
	var actor_script := load(ACTOR) as Script
	_check(actor_script != null, "standin_actor.gd loads")
	var scene := load("res://scenes/campaign/standin_actor.tscn") as PackedScene
	_check(scene != null, "standin_actor.tscn loads")
	if scene == null:
		_finish()
		return
	var hashes := {}   # runtime path -> sha256 (several roles share a model)
	var row_fails := 0
	for rv: Variant in rows:
		var r := rv as Dictionary
		var id := str(r.get("role", "?"))
		var before := fails
		var path := str(r.get("runtime_path", ""))
		var ok_exists := ResourceLoader.exists(path) and FileAccess.file_exists(path)
		_check(ok_exists, id + " model exists", path)
		_check(bool(r.get("standin", false)) and not bool(r.get("accepted", true)), id + " is a stand-in, not accepted")
		_check(str(r.get("label_text", "")).begins_with("STAND-IN: "), id + " label text", str(r.get("label_text", "")))
		_check(str(r.get("licence", "")) != "" and str(r.get("source_path", "")) != "", id + " has licence and source")
		if not ok_exists:
			row_fails += 1
			continue
		if not hashes.has(path):
			hashes[path] = FileAccess.get_sha256(path)
		_check(str(hashes[path]) == str(r.get("source_sha256", "")), id + " bytes match source_sha256")
		var a := scene.instantiate() as Node3D
		var built := bool(a.call("setup", r))
		_check(built, id + " instantiates through standin_actor")
		if not built:
			a.free()
			row_fails += 1
			continue
		holder.add_child(a)
		var lbl := a.get_node_or_null("StandInLabel") as Label3D
		_check(lbl != null and lbl.text == str(r.get("label_text", "")), id + " shows its STAND-IN label")
		if bool(r.get("skinned", false)):
			_check(a.call("skeleton") != null, id + " has a Skeleton3D")
		var clips: PackedStringArray = a.call("clip_names")
		var unresolved := PackedStringArray()
		var mapped := PackedStringArray()
		for c: Variant in r.get("expected_clips", []):
			var got := str(a.call("resolve_clip", str(c)))
			if got == "":
				unresolved.append(str(c))
			else:
				mapped.append("%s=%s" % [c, got])
		_check(unresolved.is_empty(), id + " expected clips resolve", ("missing " + ", ".join(unresolved) + " of " + ", ".join(clips)) if not unresolved.is_empty() else ", ".join(mapped))
		if not (r.get("expected_clips", []) as Array).is_empty():
			_check(str(a.call("play", "idle")) != "", id + " plays idle")
			var ap := a.get("anim") as AnimationPlayer
			for canonical: String in ["idle", "walk", "run"]:
				var lc := str(a.call("resolve_clip", canonical))
				if lc != "" and ap != null:
					_check(ap.get_animation(lc).loop_mode == Animation.LOOP_LINEAR, id + " " + canonical + " clip loops", lc)
			if id in ["NPC006", "CR002", "OPEN_ASSET_DRAGON"] and ap != null:
				# Loop modes live on stand-in copies; the imported model's own library is left untouched.
				var fresh := (load(path) as PackedScene).instantiate()
				var fap := StandIn._find_ap(fresh)
				_check(fap != null and fap.get_animation_library(&"") != ap.get_animation_library(&""), id + " imported animation library is not modified")
				fresh.free()
		if id == "NPC006":
			_check(str(a.call("resolve_clip", "run")) == "Run", "NPC006 Iven Rook runs with a plain Run clip", str(a.call("resolve_clip", "run")))
		var tris := int(a.call("triangle_count"))
		var budget := int(r.get("tri_budget", 0))
		if tris > budget and str(r.get("budget_policy", "fail")) == "warn":
			warns += 1
			print("STANDIN WARN  %s triangles %d over the %d budget (warn-only role)" % [id, tris, budget])
		else:
			_check(tris > 0 and tris <= budget, id + " triangles within budget", "%d / %d" % [tris, budget])
		_check(not a.is_in_group("combat_target") and not _any_in_group(a, "combat_target"), id + " is not a combat target")
		a.queue_free()
		await process_frame
		if fails > before:
			row_fails += 1
	print("STANDIN rows=%d bound_ok=%d missing_listed=%d warnings=%d time_ms=%d" % [rows.size(), rows.size() - row_fails, missing.size(), warns, Time.get_ticks_msec() - t0])
	_finish()


func _arr(path: String) -> Array:
	var v: Variant = _json(path)
	return v as Array if v is Array else []


func _json(path: String) -> Variant:
	var f := FileAccess.open(path, FileAccess.READ)
	if f == null:
		_check(false, "reads " + path)
		return null
	return JSON.parse_string(f.get_as_text())


## The 1-40 roles canon asks for: creatures at or below level 40; R01-R03 NPCs; the family cast (ids and actors);
## R01 mounts; boss creature/actor of every dungeon whose band starts at or below 40; the dungeon provisional actors;
## the opening_build_assets ids; plus every actor id the campaign data names.
func _canon_required(refs: PackedStringArray) -> PackedStringArray:
	var req := {}
	for c: Variant in _arr("res://data/canon/creatures.json"):
		if int((c as Dictionary).get("level", 999)) <= 40:
			req[str(c["id"])] = true
	for n: Variant in _arr("res://data/canon/npcs.json"):
		if str((n as Dictionary).get("region", "")) in ["R01", "R02", "R03"]:
			req[str(n["id"])] = true
	for r: Variant in _arr("res://data/canon/opening_family_cast.json"):
		req[str(r["id"])] = true
		req[str(r["actor"])] = true
	for m: Variant in _arr("res://data/canon/mounts.json"):
		if str((m as Dictionary).get("region", "")) == "R01":
			req[str(m["id"])] = true
	for d: Variant in _arr("res://data/canon/dungeons.json"):
		var dd := d as Dictionary
		if int((dd.get("levels", [999]) as Array)[0]) <= 40:
			for k: String in ["boss_creature", "boss_actor"]:
				if dd.get(k) != null and str(dd.get(k)) != "":
					req[str(dd[k])] = true
	var enc: Variant = _json("res://data/campaign/dungeon_encounters.json")
	if enc is Dictionary:
		for k: Variant in ((enc as Dictionary).get("provisional_actors", {}) as Dictionary):
			req[str(k)] = true
	for k: String in OPEN_ASSET_IDS:
		req[k] = true
	for k: String in refs:
		req[k] = true
	return PackedStringArray(req.keys())


## Actor-shaped ids (NPC, family, PROV_/ENEMY_, CR, MOUNT) used by the campaign stage scripts and dungeon encounters.
## Only the dungeon runs and the provisional-actor keys are read from dungeon_encounters.json (its catalog id lists name
## every creature in the game, which is not a 1-40 requirement).
func _campaign_actor_refs() -> PackedStringArray:
	var re := RegEx.create_from_string(ACTOR_ID_RE)
	var found := {}
	for p: String in ["res://data/campaign/stage_scripts_main.json", "res://data/campaign/stage_scripts_side.json"]:
		_collect_ids(_json(p), re, found)
	var enc: Variant = _json("res://data/campaign/dungeon_encounters.json")
	if enc is Dictionary:
		_collect_ids((enc as Dictionary).get("dungeons", {}), re, found)
		for k: Variant in ((enc as Dictionary).get("provisional_actors", {}) as Dictionary):
			found[str(k)] = true
	return PackedStringArray(found.keys())


func _collect_ids(v: Variant, re: RegEx, found: Dictionary) -> void:
	if v is String:
		if re.search(v as String) != null:
			found[v as String] = true
	elif v is Array:
		for x: Variant in v:
			_collect_ids(x, re, found)
	elif v is Dictionary:
		for k: Variant in v:
			_collect_ids(str(k), re, found)
			_collect_ids((v as Dictionary)[k], re, found)


func _any_in_group(n: Node, g: String) -> bool:
	if n.is_in_group(g):
		return true
	for c: Node in n.get_children():
		if _any_in_group(c, g):
			return true
	return false


func _finish() -> void:
	print("STANDIN RESULT %s (%d failed, %d warnings)" % ["PASS" if fails == 0 else "FAIL", fails, warns])
	quit(0 if fails == 0 else 1)
