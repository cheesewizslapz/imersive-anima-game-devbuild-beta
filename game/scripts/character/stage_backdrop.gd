extends Node
## The Character screen's backdrop (charscreen, Oct 12, 2026), chosen per character on the Look tab:
##   "world"   the live world: a camera of its own slowly orbits the spot where the player stands, so the real hub
##             shows behind the stage (the world itself is paused like the pause menu: nothing can hurt the player;
##             shader motion such as water and wind keeps going). The player's own body is hidden meanwhile.
##   "home"    the picture of the character's home world (the map's own region picture), drifting slowly
##   "photo"   the newest Game Photos picture, drifting the same way (falls back to "home" when there is none)
##   "random"  one of the above, picked each time the screen opens
## stop() puts the camera and the body back.

const MODES: Array[String] = ["world", "home", "photo", "random"]
const RADIUS_PER_M := 3.2
const MIN_RADIUS := 7.0
const HEIGHT_PER_M := 0.9
const ORBIT_SPEED := 0.05      ## rad/s
const DRIFT_SCALE := 1.12
const DRIFT_SPEED := 0.035

const Style := preload("res://scripts/character/character_screen_style.gd")

static var _home_cache: Dictionary = {}
var mode: String = ""            ## the mode showing now (random resolved)
var cam: Camera3D
var pic: TextureRect             ## the screen's full-screen picture (scenes/ui/character_screen.tscn: BackdropPic)
var _old_cam: Camera3D
var _slot: Node3D
var _player: Node3D
var _centre: Vector3
var _radius: float = 8.0
var _height: float = 2.0
var _angle: float = 0.0
var _angle0: float = 0.0
var _sway: float = 0.0           ## > 0: the camera sways this far around its start angle instead of circling (a set spot)
var _t: float = 0.0
var _stone_mat: Object = null      ## merge v3.4: the terrain material whose clearing stone is hidden while the stage shows
var _stone_was: float = -1.0


## Shows `want` for a character whose home world is `home_region`.
func start(player: Node3D, body_height: float, want: String = "world", home_region: String = "hub") -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	stop()
	_player = player
	var m := want if MODES.has(want) else "world"
	if m == "random":
		var pool: Array[String] = ["world", "home"]
		if photo_texture() != null:
			pool.append("photo")
		m = pool[randi() % pool.size()]
	if m == "photo" and photo_texture() == null:
		m = "home"
	if m == "home" and home_texture(home_region) == null:
		m = "world"
	mode = m
	if m == "world":
		fallback_texture = home_texture(home_region)
		_start_world(player, body_height)
	elif pic:
		pic.texture = home_texture(home_region) if m == "home" else photo_texture()
		pic.visible = true
		pic.pivot_offset = pic.size * 0.5


func _start_world(player: Node3D, body_height: float) -> void:
	if player == null or not player.is_inside_tree():
		return
	_old_cam = player.get_viewport().get_camera_3d()
	_slot = player.get("avatar_slot") as Node3D
	if _slot:
		_slot.visible = false
	_centre = player.global_position + Vector3.UP * body_height * 0.5
	_radius = maxf(body_height * RADIUS_PER_M, MIN_RADIUS)
	_height = body_height * HEIGHT_PER_M
	_angle = player.global_rotation.y
	_sway = 0.0
	# in the hub the stage stands in a sunny clearing with flowers and trees in view, not on the garage floor
	var scene := player.get_tree().current_scene
	var spot: Array = Style.STAGE_SPOTS.get(scene.scene_file_path.get_file().get_basename(), []) if scene else []
	if spot.size() >= 3:
		var ctl := player.get_node_or_null(^"avatar_controller")
		var at := Vector3(float(spot[0]), 0.0, float(spot[1]))
		if ctl and ctl.has_method("ground_at"):
			at = ctl.call("ground_at", at)
		_centre = at + Vector3.UP * body_height * 0.5
		_angle = float(spot[2])
		_sway = Style.STAGE_SWAY
	_angle0 = _angle
	# v4.0 (bugs40, run 3): with every plant streamed in, the set spot can have no clear view at all (a boulder and
	# trees in every direction). Spots around it are tried too (the stage character draws in its own layer, so only
	# the world view moves); if none is clear, the caller shows the home picture instead.
	var centres: Array[Vector3] = [_centre]
	var ctl0 := player.get_node_or_null(^"avatar_controller")
	for ring: float in SPOT_RINGS:
		for k: int in 8:
			var at := _centre + Vector3(cos(k * TAU / 8.0), 0.0, sin(k * TAU / 8.0)) * ring - Vector3.UP * body_height * 0.5
			if ctl0 and ctl0.has_method("ground_at"):
				at = ctl0.call("ground_at", at)
			centres.append(at + Vector3.UP * body_height * 0.5)
	_hide_stone(scene)
	_clear_view(scene, body_height, centres)
	if view_blockers > 0 and fallback_texture != null and pic:
		view_note += "; no clear view: the home picture instead"
		_restore_stone()
		if _slot:
			_slot.visible = true
		mode = "home"
		pic.texture = fallback_texture
		pic.visible = true
		pic.pivot_offset = pic.size * 0.5
		return
	cam = Camera3D.new()
	cam.name = "stage_backdrop_cam"
	cam.fov = CAM_FOV
	cam.process_mode = Node.PROCESS_MODE_ALWAYS
	player.get_tree().current_scene.add_child(cam)
	_place()
	cam.make_current()


## The home world's picture: the map's region picture (data/map/<region>_places.json "map_image").
static func home_texture(region: String) -> Texture2D:
	var p := "res://data/map/%s_places.json" % region
	if not FileAccess.file_exists(p):
		return null
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(p))
	var img := str((v as Dictionary).get("map_image", "")) if v is Dictionary else ""
	if img == "":
		return null
	if not _home_cache.has(img):
		# the map reads its pictures as files too (they are not imported); kept once loaded
		var im := Image.load_from_file(img) if FileAccess.file_exists(img) else null
		_home_cache[img] = ImageTexture.create_from_image(im) if im and not im.is_empty() else null
	return _home_cache[img]


## The newest picture in the Game Photos library (null when there is none).
func photo_texture() -> Texture2D:
	var gp := get_node_or_null(^"/root/GamePhotos")
	if gp == null:
		return null
	var d := str(gp.call("library_dir")).path_join("photos")
	if not DirAccess.dir_exists_absolute(d):
		return null
	var best := ""
	var bt := -1
	for f: String in DirAccess.get_files_at(d):
		if f.ends_with(".png"):
			var t := FileAccess.get_modified_time(d.path_join(f))
			if t > bt:
				bt = t
				best = d.path_join(f)
	if best == "":
		return null
	var img := Image.load_from_file(best)
	return ImageTexture.create_from_image(img) if img and not img.is_empty() else null


func _process(delta: float) -> void:
	_t += delta
	if cam and is_instance_valid(cam):
		if _sway > 0.0:
			_angle = _angle0 + sin(_t * ORBIT_SPEED * 2.0) * _sway
		else:
			_angle += delta * ORBIT_SPEED
		_place()
	elif pic and pic.visible:
		pic.pivot_offset = pic.size * 0.5
		pic.scale = Vector2.ONE * (DRIFT_SCALE + 0.03 * sin(_t * DRIFT_SPEED * 6.0))
		pic.position = Vector2(sin(_t * DRIFT_SPEED), cos(_t * DRIFT_SPEED * 0.7)) * pic.size * 0.02


## v4.0 (bugs40): trees, lamps and houses standing between the backdrop camera and the stage (or right where the
## character stands) drew behind the character and seemed to cut through it. Before the camera starts, every
## camera angle around the spot (and closer distances) is checked against the real scene geometry, and the first
## view whose whole sway is clear is used; if none is clear, the one with the fewest pieces in the way.
const CAM_FOV := 55.0
const STAGE_BAND := 0.42        ## the stage's share of the half-screen width, each side of the centre
const BEHIND_M := 2.5           ## things up to this far behind the character still count (they stand "in" it)
const LOW_M := 0.45             ## ground cover lower than this (grass, flowers, pebbles) never counts
var view_blockers: int = -1     ## pieces in the way for the view in use (tests read it; -1 = not checked)
var view_note: String = ""


const SPOT_RINGS: Array[float] = [7.0, 14.0]   ## v4.0: other stage spots tried, this far around the set one
var fallback_texture: Texture2D = null          ## the home picture, used when no live view is clear


func _clear_view(scene: Node, body_height: float, centres: Array[Vector3] = []) -> void:
	if scene == null:
		return
	var t0 := Time.get_ticks_msec()
	if centres.is_empty():
		centres = [_centre]
	var reach := _radius + BEHIND_M + 2.0
	var geo := _geometry(scene, _centre, reach + (SPOT_RINGS.back() as float))
	var best := [1 << 30, _angle0, _radius, _sway, _centre]
	for c: Vector3 in centres:
		_centre = c
		_clear_view_at(geo, body_height, best)
		if int(best[0]) == 0:
			break
	_centre = best[4]
	view_blockers = int(best[0])
	_angle0 = float(best[1])
	_angle = _angle0
	_radius = float(best[2])
	_sway = float(best[3])
	view_note = "angle %.2f, %.1f m, sway %.2f, %d in the way (spot %d of %d, %d ms, %d pieces near)" % [_angle0, _radius, _sway, view_blockers,
		centres.find(_centre) + 1, centres.size(), Time.get_ticks_msec() - t0, geo.size()]


func _clear_view_at(geo: Array, body_height: float, best: Array) -> void:
	var r0 := _radius
	var sway0 := _sway
	var angle_set := _angle0
	for rf: float in [1.0, 0.8, 0.65]:
		for k: int in 12:
			# the set angle first, then 30, -30, 60, -60 ... degrees around it
			var a0 := angle_set + float(floori((k + 1) / 2.0)) * (TAU / 12.0) * (1.0 if k % 2 == 1 else -1.0)
			var r := maxf(r0 * rf, body_height * 2.2)
			for sw: float in ([sway0, sway0 * 0.5, 0.0] if sway0 > 0.0 else [0.0]):
				var worst := 0
				for f: float in ([-1.0, -0.5, 0.0, 0.5, 1.0] if sw > 0.0 else [0.0]):
					worst = maxi(worst, blockers_for(geo, _cam_at(a0 + f * sw, r), _centre, body_height, r).size())
				if worst < int(best[0]):
					best.assign([worst, a0, r, sw, _centre])
				if worst == 0:
					return


func _cam_at(angle: float, radius: float) -> Vector3:
	return _centre + Vector3(sin(angle), 0.0, cos(angle)) * -radius + Vector3.UP * _height


## Every visible piece of the scene near `centre` as world boxes: [[AABB, node path], ...] (MultiMesh plants one box
## per plant). Skips the player, the terrain and anything with no size.
static func _geometry(scene: Node, centre: Vector3, reach: float) -> Array:
	var out: Array = []
	var zone := AABB(centre - Vector3(reach, 60.0, reach), Vector3(reach * 2.0, 120.0, reach * 2.0))
	# v4.0 (bugs40, run 3): with the camera inside the garage, InteriorCull hides every outdoor group (plants, props,
	# herds); they show again as soon as the stage camera is outside, so they count. Shown for the scan, then put back.
	var ic := scene.get_node_or_null(^"Garage/InteriorCull")
	var was_culled := ic != null and bool(ic.get("culled"))
	if was_culled:
		ic.call("_apply", false)
	for n: Node in scene.find_children("*", "GeometryInstance3D", true, false):
		var gi := n as GeometryInstance3D
		if not gi.is_visible_in_tree() or gi.is_in_group(&"player") or _under_player(gi):
			continue
		if gi is MultiMeshInstance3D:
			var mm := (gi as MultiMeshInstance3D).multimesh
			if mm == null or mm.mesh == null or mm.instance_count == 0:
				continue
			var whole := gi.global_transform * mm.get_aabb()
			if not whole.intersects(zone):
				continue
			var m_box := mm.mesh.get_aabb()
			var shown := mm.visible_instance_count if mm.visible_instance_count >= 0 else mm.instance_count
			for i: int in shown:
				var b := gi.global_transform * mm.get_instance_transform(i) * m_box
				if b.intersects(zone):
					out.append([b, str(gi.name)])
		elif gi is VisualInstance3D:
			var b := gi.global_transform * (gi as VisualInstance3D).get_aabb()
			if b.size.length() > 0.01 and b.size.length() < 200.0 and b.intersects(zone):
				out.append([b, str(gi.name)])
	if was_culled:
		ic.call("_apply", true)
	return out


static func _under_player(n: Node) -> bool:
	var p := n.get_parent()
	while p:
		if p.is_in_group(&"player"):
			return true
		p = p.get_parent()
	return false


## The pieces of `geo` that stand between a camera at `eye` and the stage (or inside it): in front of the camera,
## no further than the character plus BEHIND_M, taller than ground cover, and inside the stage's band of the view.
static func blockers_for(geo: Array, eye: Vector3, centre: Vector3, body_height: float, radius: float) -> Array:
	var basis := Transform3D.IDENTITY.looking_at(centre - eye, Vector3.UP).basis
	var to_cam := Transform3D(basis, eye).affine_inverse()
	var tan_h := tan(deg_to_rad(CAM_FOV) * 0.5) * (4.0 / 3.0)   # the narrowest window counted (a wider one shows more)
	var ground := centre.y - body_height * 0.5
	var out: Array = []
	for e: Array in geo:
		var b: AABB = e[0]
		if b.end.y < ground + LOW_M or b.position.y > ground + body_height * 1.25:
			continue
		var lo := Vector3(INF, INF, INF)
		var hi := -lo
		for c: int in 8:
			var q := to_cam * b.get_endpoint(c)
			lo = lo.min(q)
			hi = hi.max(q)
		var near := -hi.z   # camera space looks down -z
		var far := -lo.z
		if far < 0.2 or near > radius + BEHIND_M:
			continue
		var d := maxf(near, 0.3)
		if hi.x / (d * tan_h) < -STAGE_BAND or lo.x / (d * tan_h) > STAGE_BAND:
			continue
		out.append(e)
	return out


func _place() -> void:
	cam.global_position = _centre + Vector3(sin(_angle), 0.0, cos(_angle)) * -_radius + Vector3.UP * _height
	cam.look_at(_centre, Vector3.UP)


## merge v3.4 (Oct 12): the hub clearing's cracked cream stone (a terrain paint, TerrainParams "clearing_strength")
## read as a white disc under the character on the stage; it is turned off while the live world is the backdrop.
func _hide_stone(scene: Node) -> void:
	var tp: Node = scene.find_child("TerrainParams", true, false) if scene else null
	if tp == null or not (tp.get("params") as Dictionary).has("clearing_strength"):
		return
	var t: Node = tp.get_node_or_null(tp.get("terrain_path") as NodePath)
	var mat: Object = t.get("material") if t else null
	if mat == null or not mat.has_method("set_shader_param"):
		return
	_stone_mat = mat
	_stone_was = float((tp.get("params") as Dictionary)["clearing_strength"])
	mat.call("set_shader_param", "clearing_strength", 0.0)


func stone_hidden() -> bool:
	return _stone_mat != null


func stop() -> void:
	_restore_stone()
	if _slot and is_instance_valid(_slot):
		_slot.visible = true
	_slot = null
	if cam and is_instance_valid(cam):
		cam.queue_free()
	cam = null
	if _old_cam and is_instance_valid(_old_cam):
		_old_cam.make_current()
	_old_cam = null
	if pic:
		pic.visible = false


func _restore_stone() -> void:
	if _stone_mat and is_instance_valid(_stone_mat):
		_stone_mat.call("set_shader_param", "clearing_strength", _stone_was)
	_stone_mat = null


func _exit_tree() -> void:
	stop()
