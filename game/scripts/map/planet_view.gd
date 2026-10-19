extends Control
## The planet view of the M map (planet_map helper, Oct 11, 2026).
## The M map (scripts/world_map_ui.gd) opens it when you zoom out past a region's whole map (or press PLANET VIEW,
## or P): the region picture shrinks into its pin and the whole planet opens around it, drawn flat (the same
## equirectangular picture the travel screen's globe uses), with
##  - a pin for every region in AnimaTravelPoints.list_regions() (name, alien name, lat / long); yours pulses gold
##  - great-circle routes from where you are to every other region, with the distance
##  - faint dots for the planet's other places (planet_view/textures/places.json), their names on hover
##  - a small turning globe (the travel screen's planet shader) and the row of worlds, the ones still to come too
## Click a pin: travel there (the map's travel_to_region: the same portal as the holotable).
## Wheel in on your own pin (or off the pins), or click your pin: back into the region map.
## Wheel in on another region's pin: a closer look at that region's map picture (data/map/<id>_places.json) with
## its TRAVEL button; wheel out goes back to the planet. A region with no map picture flies you back to this map.
## Data: res://data/map/planet.json (planets, pin layout, colours). A new region or planet is a record, no code.
## Built in code. Hidden, it does no work (it processes only while visible).

signal back_requested   ## the fly into your own pin has ended: the map shows the region again

const DATA_PATH := "res://data/map/planet.json"
const GLOBE_SHADER := "res://scenes/travel/planet_card.gdshader"
const INK := Color(0.02, 0.03, 0.08)
const TEAL := Color(0.25, 0.94, 0.85)
const GOLD := Color(1.0, 0.83, 0.42)
const VIOLET := Color(0.71, 0.36, 1.0)
const PALE := Color(0.8, 0.88, 1.0)
const TYPE_COLOUR := {
	"home": Color(0.71, 0.36, 1.0), "pad": Color(0.25, 0.94, 0.85), "plaza": Color(0.98, 0.72, 0.45),
	"landmark": Color(1.0, 0.58, 0.62), "view": Color(0.62, 0.86, 1.0), "water": Color(0.36, 0.7, 1.0),
	"falls": Color(0.82, 0.97, 1.0), "trail": Color(0.93, 0.82, 0.6), "creature": Color(0.62, 0.95, 0.45),
}
const HEADER_H := 74.0
const FOOTER_H := 150.0


## A region's map picture being read off the main thread (it holds the result until the view takes it).
class PictureJob extends RefCounted:
	var path: String = ""
	var img: Image = null

	func run() -> void:
		var im := Image.load_from_file(path)
		if im == null or im.is_empty():
			return
		if im.get_width() > 1024:   # a closer look needs no more than this (the hub's picture is 4096 px)
			im.resize(1024, maxi(1, int(1024.0 * float(im.get_height()) / float(im.get_width()))), Image.INTERPOLATE_BILINEAR)
		im.generate_mipmaps()
		img = im


var map: Node                          ## the M map (world_map_ui.gd) that owns this view
var here: String = ""                  ## the region the player is in
var data: Dictionary = {}              ## planet.json
var planet: Dictionary = {}            ## the planet shown: one record of planet.json "planets"
var planet_id: String = ""
var worlds: Array[Dictionary] = []     ## every planet record, in order (the row at the bottom)
var pins: Array[Dictionary] = []       ## one per region on this planet: id, name, alien_name, sub, lat, lon, uv, here, home, colour, label
var places: Array[Dictionary] = []     ## the planet's other places (faint dots): name, kind, text, uv
## What clicking a pin (or a closer look's TRAVEL button) calls with the region id: the map's travel_to_region.
## Tests swap in a stub.
var travel_func: Callable

var _font: Font
var _tex: Texture2D
var _tex_path: String = ""
var _globe: ColorRect
var _globe_mat: ShaderMaterial
var _btn_travel: Button
var _btn_back: Button
var _arcs: Array[Dictionary] = []
var _stars := PackedVector3Array()     ## x, y as a share of the view, z = size
var _clock: float = 0.0
var _spin: float = 0.0
var _hover: int = -1
var _hover_place: int = -1
var _hover_world: int = -1
var _focus: int = -1                   ## pin being flown into or out of (-1: none)
var _then: int = -1                    ## pin to fly into next, once back on the planet (after a picture that failed)
var _t: float = 0.0                    ## 0 = the whole planet, 1 = inside the focus pin's picture
var _t_goal: float = 0.0
var _mode: String = "planet"           ## "planet", or "peek" (a closer look at another region's map)
var _peeks: Dictionary = {}            ## region id -> {"job", "task", "tex", "data", "failed"}
var _pressed: bool = false
var _press := Vector2.ZERO
var _note: String = ""
var _note_time: float = 0.0
var _fly_seconds: float = 0.45
var _fly_zoom: float = 5.0
var _pin_r: float = 11.0
var _pulse_seconds: float = 1.6
var _samples: int = 56
var _style: Dictionary = {}


func _ready() -> void:
	set_process(is_visible_in_tree())


func _notification(what: int) -> void:
	if what == NOTIFICATION_VISIBILITY_CHANGED:
		set_process(is_visible_in_tree())
	elif what == NOTIFICATION_RESIZED:
		_layout()
	elif what == NOTIFICATION_PREDELETE:
		for id: String in _peeks:   # never leave a picture being read for a view that is gone
			var task := int((_peeks[id] as Dictionary).get("task", -1))
			if task >= 0:
				WorkerThreadPool.wait_for_task_completion(task)


## Called once by the map after adding this view: reads planet.json and the regions, builds the globe and buttons.
func setup(owner_map: Node) -> void:
	map = owner_map
	here = str(map.get("region_id")) if map else ""
	if map and map.has_method(&"travel_to_region"):
		travel_func = Callable(map, &"travel_to_region")
	_font = ThemeDB.fallback_font
	clip_contents = true
	mouse_filter = Control.MOUSE_FILTER_STOP
	texture_filter = CanvasItem.TEXTURE_FILTER_LINEAR_WITH_MIPMAPS
	_load_data()
	_make_stars()
	_build_children()
	if not show_planet(_here_world()):
		show_planet(_first_world())
	_layout()


# ----------------------------------------------------------------------------------------- data
func _load_data() -> void:
	data = {}
	if FileAccess.file_exists(DATA_PATH):
		var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(DATA_PATH))
		if d is Dictionary:
			data = d
	else:
		push_warning("planet view: no planet data at %s" % DATA_PATH)
	worlds.clear()
	for w: Variant in data.get("planets", []):
		if w is Dictionary and str((w as Dictionary).get("id", "")) != "":
			worlds.append(w as Dictionary)
	if worlds.is_empty():   # no data: the planet the travel screen shows, so the view still works
		worlds.append({"id": "anima", "name": "ANIMA", "enabled": true, "show_places": true,
			"image": "res://planet_view/textures/planet_colour_4096x2048.png",
			"places_file": "res://planet_view/textures/places.json"})
	_style = data.get("pin_style", {})
	var fly: Dictionary = data.get("fly", {})
	_fly_seconds = maxf(0.05, float(fly.get("seconds", 0.45)))
	_fly_zoom = maxf(1.0, float(fly.get("zoom", 5.0)))
	_pin_r = float(_style.get("pin_radius", 11.0))
	_pulse_seconds = maxf(0.2, float(_style.get("pulse_seconds", 1.6)))
	_samples = clampi(int((data.get("arcs", {}) as Dictionary).get("samples", 56)), 8, 256)


func _colour(key: String, fallback: Color) -> Color:
	return Color.from_string(str(_style.get(key, "")), fallback)


func _first_world() -> String:
	for w: Dictionary in worlds:
		if bool(w.get("enabled", false)):
			return str(w["id"])
	return str(worlds[0]["id"])


## The planet a region sits on: its planet record's "world" key (none = the first planet of planet.json).
func _world_of(r: Dictionary) -> String:
	var pr: Dictionary = r.get("planet", {})
	return str(pr.get("world", str(worlds[0]["id"])))


func _here_world() -> String:
	return _world_of(AnimaTravelPoints.get_region(here)) if AnimaTravelPoints.has_region(here) else _first_world()


## Show one planet of planet.json by id: its picture, its regions' pins and its places. False if it can't be shown.
func show_planet(id: String) -> bool:
	for w: Dictionary in worlds:
		if str(w.get("id", "")) == id and bool(w.get("enabled", false)) and str(w.get("image", "")) != "":
			planet = w
			planet_id = id
			_build_pins()
			_load_places()
			_start_texture(str(w["image"]))
			_aim_globe()
			close_now()
			queue_redraw()
			return true
	return false


func _build_pins() -> void:
	pins.clear()
	var layout: Dictionary = planet.get("pins", {})
	for r: Dictionary in AnimaTravelPoints.list_regions():
		var pr: Dictionary = r.get("planet", {})
		if _world_of(r) != planet_id or not pr.has("lat") or not pr.has("lon"):
			continue
		var id := str(r.get("id", ""))
		var lay: Dictionary = layout.get(id, {})
		var lat := float(pr["lat"])
		var lon := float(pr["lon"])
		var is_home := bool(lay.get("home", id == "hub"))
		var col := _colour("region", TEAL)
		if id == here:
			col = _colour("here", GOLD)
		elif is_home:
			col = _colour("home", VIOLET)
		var alien := str(r.get("alien_name", ""))
		var sub := str(lay.get("sub", ""))
		if sub == "" and alien.contains("(") and alien.ends_with(")"):
			sub = alien.substr(alien.rfind("(") + 1).trim_suffix(")")   # the land it stands in, e.g. "Coral Salt Dunes"
		pins.append({"id": id, "name": str(r.get("name", id)), "alien_name": alien, "sub": sub, "lat": lat, "lon": lon,
			"uv": lat_lon_to_uv(lat, lon), "here": id == here, "home": is_home, "colour": col,
			"label": str(lay.get("label", "right"))})
	_build_arcs()


## Latitude / longitude in degrees -> share of the planet picture (equirectangular: lon -180..180 left to right,
## lat 90..-90 top to bottom), the convention of planet_view/world_map.gd and places.json "uv".
static func lat_lon_to_uv(lat_deg: float, lon_deg: float) -> Vector2:
	return Vector2(fposmod(lon_deg + 180.0, 360.0) / 360.0, clampf((90.0 - lat_deg) / 180.0, 0.0, 1.0))


## Unit direction on the globe (AnimaGlobe.lat_lon_to_dir convention).
static func _dir(lat_deg: float, lon_deg: float) -> Vector3:
	var la := deg_to_rad(lat_deg)
	var lo := deg_to_rad(lon_deg)
	return Vector3(cos(la) * sin(lo), sin(la), cos(la) * cos(lo))


static func _dir_uv(d: Vector3) -> Vector2:
	var n := d.normalized()
	return lat_lon_to_uv(rad_to_deg(asin(clampf(n.y, -1.0, 1.0))), rad_to_deg(atan2(n.x, n.z)))


## Great-circle routes from your pin to every other pin, as shares of the picture (split where they cross its edge).
func _build_arcs() -> void:
	_arcs.clear()
	var hp := here_pin()
	if hp < 0:
		return
	var a := _dir(float(pins[hp]["lat"]), float(pins[hp]["lon"]))
	var radius_km := float(planet.get("radius_km", 6371.0))
	for i in pins.size():
		if i == hp:
			continue
		var b := _dir(float(pins[i]["lat"]), float(pins[i]["lon"]))
		var parts: Array[PackedVector2Array] = []
		var cur := PackedVector2Array()
		var all := PackedVector2Array()
		for k in _samples + 1:
			var q := _dir_uv(a.slerp(b, float(k) / float(_samples)))
			if not cur.is_empty() and absf(q.x - cur[cur.size() - 1].x) > 0.5:
				if cur.size() >= 2:
					parts.append(cur)
				cur = PackedVector2Array()
			cur.append(q)
			all.append(q)
		if cur.size() >= 2:
			parts.append(cur)
		_arcs.append({"to": i, "parts": parts, "all": all, "km": a.angle_to(b) * radius_km})


func _load_places() -> void:
	places.clear()
	var path := str(planet.get("places_file", ""))
	if not bool(planet.get("show_places", true)) or path == "" or not FileAccess.file_exists(path):
		return
	var js: Variant = JSON.parse_string(FileAccess.get_file_as_string(path))
	if not js is Dictionary:
		return
	var taken := {}
	for r: Dictionary in AnimaTravelPoints.list_regions():
		taken[str(r.get("place_id", ""))] = true
	for p: Variant in (js as Dictionary).get("places", []):
		if not p is Dictionary:
			continue
		var pd := p as Dictionary
		if taken.has(str(pd.get("id", ""))) or not pd.has("lat") or not pd.has("lon"):
			continue
		places.append({"name": str(pd.get("alien_name", pd.get("id", ""))), "kind": str(pd.get("kind", "settlement")),
			"text": str(pd.get("description", "")), "uv": lat_lon_to_uv(float(pd["lat"]), float(pd["lon"]))})


func _start_texture(path: String) -> void:
	_tex = null
	_tex_path = ""
	if path == "" or not ResourceLoader.exists(path):
		push_warning("planet view: no planet picture at %s" % path)
		return
	if ResourceLoader.has_cached(path):
		_tex = load(path) as Texture2D
		_on_texture()
		return
	_tex_path = path   # read off the main thread; the grid and the pins draw meanwhile
	if ResourceLoader.load_threaded_request(path, "Texture2D") != OK:
		_tex_path = ""
		_tex = load(path) as Texture2D
		_on_texture()


func _poll_texture() -> void:
	if _tex != null or _tex_path == "":
		return
	var st := ResourceLoader.load_threaded_get_status(_tex_path)
	if st == ResourceLoader.THREAD_LOAD_LOADED:
		_tex = ResourceLoader.load_threaded_get(_tex_path) as Texture2D
		_tex_path = ""
		_on_texture()
	elif st != ResourceLoader.THREAD_LOAD_IN_PROGRESS:
		push_warning("planet view: could not read %s" % _tex_path)
		_tex_path = ""


func _on_texture() -> void:
	if _globe_mat and _tex:
		_globe_mat.set_shader_parameter("colour_map", _tex)


## Start reading another region's map picture (data/map/<id>_places.json). False if that region has none.
func _peek_start(id: String) -> bool:
	if _peeks.has(id):
		return not bool((_peeks[id] as Dictionary).get("failed", false))
	var path := "res://data/map/%s_places.json" % id
	var d: Variant = JSON.parse_string(FileAccess.get_file_as_string(path)) if FileAccess.file_exists(path) else null
	if not d is Dictionary or str((d as Dictionary).get("map_image", "")) == "":
		_peeks[id] = {"failed": true}
		return false
	var job := PictureJob.new()
	job.path = str((d as Dictionary)["map_image"])
	var task := WorkerThreadPool.add_task(job.run, false, "planet view: the %s map picture" % id)
	_peeks[id] = {"job": job, "task": task, "data": d, "tex": null, "failed": false}
	return true


func _poll_peeks() -> void:
	for id: String in _peeks:
		var pk: Dictionary = _peeks[id]
		var task := int(pk.get("task", -1))
		if task < 0 or not WorkerThreadPool.is_task_completed(task):
			continue
		WorkerThreadPool.wait_for_task_completion(task)
		pk["task"] = -1
		var job := pk.get("job") as PictureJob
		if job and job.img:
			pk["tex"] = ImageTexture.create_from_image(job.img)
			job.img = null
		else:
			pk["failed"] = true


# ----------------------------------------------------------------------------------------- building
func _make_stars() -> void:
	var rng := RandomNumberGenerator.new()
	rng.seed = 20261011
	_stars.resize(140)
	for k in 140:
		_stars[k] = Vector3(rng.randf(), rng.randf(), rng.randf_range(0.6, 1.8))


func _build_children() -> void:
	_globe = ColorRect.new()
	_globe.name = "Globe"
	_globe.mouse_filter = Control.MOUSE_FILTER_IGNORE
	_globe.size = Vector2(124, 124)
	_globe.visible = false
	if ResourceLoader.exists(GLOBE_SHADER):   # the travel screen's planet, drawn as a sphere in 2D
		_globe_mat = ShaderMaterial.new()
		_globe_mat.shader = load(GLOBE_SHADER) as Shader
		_globe_mat.set_shader_parameter("marker_colour", _colour("here", GOLD))
		_globe.material = _globe_mat
	add_child(_globe)
	_btn_travel = _button("", TEAL)
	_btn_travel.name = "TravelThere"
	_btn_travel.pressed.connect(func() -> void:
		if _focus >= 0:
			_go(str(pins[_focus]["id"])))
	add_child(_btn_travel)
	_btn_back = _button("◀  BACK TO THE PLANET", PALE)
	_btn_back.name = "BackToPlanet"
	_btn_back.pressed.connect(zoom_out)
	add_child(_btn_back)
	_show_buttons(false)


func _button(text: String, col: Color) -> Button:
	var b := Button.new()
	b.text = text
	b.focus_mode = Control.FOCUS_NONE
	b.add_theme_font_size_override("font_size", 17)
	var nb := StyleBoxFlat.new()
	nb.bg_color = Color(0.07, 0.1, 0.18, 0.95)
	nb.border_color = col
	nb.set_border_width_all(2)
	nb.set_corner_radius_all(8)
	nb.set_content_margin_all(9)
	nb.content_margin_left = 18
	nb.content_margin_right = 18
	var hb := nb.duplicate() as StyleBoxFlat
	hb.bg_color = Color(0.16, 0.42, 0.45, 0.98)
	b.add_theme_stylebox_override("normal", nb)
	b.add_theme_stylebox_override("hover", hb)
	b.add_theme_stylebox_override("pressed", hb)
	b.add_theme_stylebox_override("focus", nb)
	b.add_theme_color_override("font_color", col.lightened(0.25))
	b.add_theme_color_override("font_hover_color", Color.WHITE)
	return b


func _layout() -> void:
	if _globe == null or _btn_travel == null or _btn_back == null:
		return
	var sz := size
	_globe.position = Vector2(sz.x - 140.0, sz.y - 138.0)
	_globe.size = Vector2(124, 124)
	var wt := _btn_travel.get_combined_minimum_size()
	var wb := _btn_back.get_combined_minimum_size()
	var x0 := (sz.x - wt.x - 14.0 - wb.x) * 0.5
	_btn_travel.size = wt
	_btn_back.size = wb
	_btn_travel.position = Vector2(x0, sz.y - 66.0)
	_btn_back.position = Vector2(x0 + wt.x + 14.0, sz.y - 66.0)


func _aim_globe() -> void:
	if _globe_mat == null:
		return
	var hp := here_pin()
	_globe_mat.set_shader_parameter("centre_lat", deg_to_rad(float(pins[hp]["lat"])) if hp >= 0 else 0.0)
	_globe_mat.set_shader_parameter("centre_lon", deg_to_rad(float(pins[hp]["lon"])) if hp >= 0 else 0.0)
	_on_texture()


func _show_buttons(on: bool) -> void:
	if _btn_travel == null:
		return
	if on and _focus >= 0:
		_btn_travel.text = "➜  TRAVEL TO %s" % str(pins[_focus]["name"]).to_upper()
	_btn_travel.visible = on
	_btn_back.visible = on
	_layout()


# ----------------------------------------------------------------------------------------- state (the map and tests use these)
## The map calls this as the view appears: the region picture shrinks into your pin and the planet opens around it.
func open_from_region() -> void:
	if planet_id != _here_world():
		show_planet(_here_world())
	close_now()
	_hover = -1
	_hover_place = -1
	_hover_world = -1
	var hp := here_pin()
	if hp >= 0 and _pin_texture(hp) != null:
		_focus = hp
		_t = 1.0
	set_process(is_visible_in_tree())
	queue_redraw()


## The map calls this when it leaves the planet view or closes: the plain planet again, nothing flying.
func close_now() -> void:
	_focus = -1
	_then = -1
	_t = 0.0
	_t_goal = 0.0
	_mode = "planet"
	_pressed = false
	_show_buttons(false)


## Wheel in: on another region's pin, a closer look at its map picture; on your own pin or off the pins, back
## into this region's map. A region with no picture also flies back into this map (the hub's map, in the hub).
func zoom_into(i: int) -> void:
	if _mode != "planet":
		return
	if _focus >= 0:   # already flying (the opening): carry on inward
		_t_goal = 1.0
		return
	var hp := here_pin()
	var target := i
	if target < 0 or target >= pins.size() or target == hp or not _peek_start(str(pins[target]["id"])):
		target = hp
	if target < 0 or _pin_texture(target) == null and bool(pins[target]["here"]):
		back_requested.emit()   # nothing to fly into: straight back to the map
		return
	_focus = target
	_t_goal = 1.0


## Wheel out: from a closer look (or a fly in) back to the whole planet.
func zoom_out() -> void:
	if _focus < 0:
		return
	_t_goal = 0.0
	_then = -1
	_mode = "planet"
	_show_buttons(false)


func here_pin() -> int:
	for i in pins.size():
		if bool(pins[i]["here"]):
			return i
	return -1


func pin_index(id: String) -> int:
	for i in pins.size():
		if str(pins[i]["id"]) == id:
			return i
	return -1


func pin_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for p: Dictionary in pins:
		out.append(str(p["id"]))
	return out


## Where a pin's point is in this view now (far away if there is no such pin).
func pin_screen(id: String) -> Vector2:
	var i := pin_index(id)
	return _uv_to_screen(pins[i]["uv"] as Vector2) if i >= 0 else Vector2(-1e6, -1e6)


func view_mode() -> String:
	return _mode


func is_animating() -> bool:
	return _focus >= 0 and _t != _t_goal


func focus_id() -> String:
	return str(pins[_focus]["id"]) if _focus >= 0 else ""


## How far the pulse ring of your pin has grown (0..1, round and round).
func pulse() -> float:
	return fmod(_clock / _pulse_seconds, 1.0)


func arc_count() -> int:
	return _arcs.size()


func arc_km(id: String) -> float:
	var i := pin_index(id)
	for a: Dictionary in _arcs:
		if int(a["to"]) == i:
			return float(a["km"])
	return -1.0


func texture_loaded() -> bool:
	return _tex != null


func peek_texture(id: String) -> Texture2D:
	return (_peeks.get(id, {}) as Dictionary).get("tex") as Texture2D


func world_ids() -> PackedStringArray:
	var out := PackedStringArray()
	for w: Dictionary in worlds:
		out.append(str(w.get("id", "")))
	return out


func _go(id: String) -> void:
	if not travel_func.is_valid():
		return
	var ok: Variant = travel_func.call(id)
	if ok is bool and not bool(ok):
		var i := pin_index(id)
		_note = "Can't travel to %s right now" % (str(pins[i]["name"]) if i >= 0 else id)
		_note_time = 2.5


# ----------------------------------------------------------------------------------------- frame
func _process(delta: float) -> void:
	_clock += delta
	_spin = fmod(_spin + delta * 0.3, TAU)
	if _globe_mat:
		_globe_mat.set_shader_parameter("spin", _spin)
	_poll_texture()
	_poll_peeks()
	_step_fly(delta)
	if _globe:
		var calm := 1.0 - smoothstep(0.0, 0.35, _e())
		_globe.visible = _tex != null and _globe_mat != null and calm > 0.05
		_globe.modulate.a = calm
	if _note_time > 0.0:
		_note_time -= delta
	queue_redraw()


func _step_fly(delta: float) -> void:
	if _focus < 0:
		return
	var goal := _t_goal
	if goal > _t and not bool(pins[_focus]["here"]):
		var pk: Dictionary = _peeks.get(str(pins[_focus]["id"]), {})
		if bool(pk.get("failed", true)):
			_note = "No map picture of %s yet: back to this map" % str(pins[_focus]["name"])
			_note_time = 2.5
			_then = here_pin()
			_t_goal = 0.0
			goal = 0.0
		elif pk.get("tex") == null:
			goal = minf(goal, 0.8)   # wait short of the picture until it has been read
	if _t != goal:
		_t = move_toward(_t, goal, delta / _fly_seconds)
	if _t >= 1.0 and _t_goal >= 1.0:
		if bool(pins[_focus]["here"]):
			back_requested.emit()   # the map takes over (and calls close_now)
			if _focus >= 0 and _t >= 1.0:
				close_now()   # nobody took over: stay on the planet
		elif _mode != "peek":
			_mode = "peek"
			_show_buttons(true)
	elif _t <= 0.0 and _t_goal <= 0.0:
		_focus = -1
		_mode = "planet"
		if _then >= 0:
			_focus = _then
			_then = -1
			_t_goal = 1.0


func _e() -> float:
	return smoothstep(0.0, 1.0, _t) if _focus >= 0 else 0.0


func _map_rect() -> Rect2:
	var sz := size
	var room := Vector2(sz.x - 40.0, sz.y - HEADER_H - FOOTER_H)
	var w := maxf(64.0, minf(room.x, room.y * 2.0))
	var h := w * 0.5
	return Rect2(Vector2((sz.x - w) * 0.5, HEADER_H + maxf(0.0, (room.y - h) * 0.5)), Vector2(w, h))


## Share of the planet picture -> point in this view, with the fly toward the focus pin applied.
func _uv_to_screen(uv: Vector2) -> Vector2:
	var r := _map_rect()
	var base := r.position + uv * r.size
	if _focus < 0 or _t <= 0.0:
		return base
	var e := _e()
	var pb := r.position + (pins[_focus]["uv"] as Vector2) * r.size
	return pb.lerp(size * 0.5, e) + (base - pb) * lerpf(1.0, _fly_zoom, e)


## The focus pin's picture: a dot at the pin that grows to fill the view exactly as the region map shows it.
func _focus_rect() -> Rect2:
	var full := minf(size.x, size.y) * 0.96
	var side := lerpf(_pin_r * 2.4, full, _e())
	var c := _uv_to_screen(pins[_focus]["uv"] as Vector2)
	return Rect2(c - Vector2(side, side) * 0.5, Vector2(side, side))


func _pin_texture(i: int) -> Texture2D:
	if i < 0:
		return null
	if bool(pins[i]["here"]):
		return (map.get("map_tex") as Texture2D) if map else null
	return peek_texture(str(pins[i]["id"]))


# ----------------------------------------------------------------------------------------- mouse
func _gui_input(event: InputEvent) -> void:
	if event is InputEventMouseButton:
		var mb := event as InputEventMouseButton
		if mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_UP:
			zoom_into(_pin_at(mb.position))
			accept_event()
		elif mb.pressed and mb.button_index == MOUSE_BUTTON_WHEEL_DOWN:
			zoom_out()
			accept_event()
		elif mb.button_index == MOUSE_BUTTON_LEFT:
			if mb.pressed:
				_pressed = true
				_press = mb.position
			elif _pressed:
				_pressed = false
				if mb.position.distance_to(_press) < 8.0:
					_click(mb.position)
			accept_event()
	elif event is InputEventMouseMotion:
		_update_hover((event as InputEventMouseMotion).position)


func _click(at: Vector2) -> void:
	if _mode != "planet" or _focus >= 0:
		return
	var i := _pin_at(at)
	if i >= 0:
		if bool(pins[i]["here"]):
			zoom_into(i)   # your own pin: back into the region map
		else:
			_go(str(pins[i]["id"]))
		return
	var k := _world_at(at)
	if k >= 0:
		var wd := worlds[k]
		var wid := str(wd.get("id", ""))
		if wid == planet_id or bool(wd.get("enabled", false)) and show_planet(wid):
			return
		_note = "%s is not open yet" % str(wd.get("name", wid)).capitalize()
		_note_time = 2.5


func _update_hover(at: Vector2) -> void:
	var hp := -1
	var hpl := -1
	var hw := -1
	if _mode == "planet" and _focus < 0:
		hp = _pin_at(at)
		if hp < 0:
			hw = _world_at(at)
			if hw < 0:
				hpl = _place_at(at)
	if hp >= 0 and hp != _hover and not bool(pins[hp]["here"]):
		_peek_start(str(pins[hp]["id"]))   # read its picture now, so a wheel in on it is quick
	_hover = hp
	_hover_place = hpl
	_hover_world = hw


func _pin_at(at: Vector2) -> int:
	var best := -1
	var bd := 0.0
	for i in pins.size():
		var s := _uv_to_screen(pins[i]["uv"] as Vector2)
		var d := minf(at.distance_to(s + Vector2(0.0, -_pin_r * 1.9)) - _pin_r - 5.0, at.distance_to(s) - 9.0)
		if d < bd:
			bd = d
			best = i
	return best


func _place_at(at: Vector2) -> int:
	var best := -1
	var bd := 8.0
	for i in places.size():
		var d := at.distance_to(_uv_to_screen(places[i]["uv"] as Vector2))
		if d < bd:
			bd = d
			best = i
	return best


func _world_pos(k: int) -> Vector2:
	return Vector2(40.0 + float(k) * 96.0, size.y - FOOTER_H + 70.0)


func _world_at(at: Vector2) -> int:
	for k in worlds.size():
		if at.distance_to(_world_pos(k)) < 24.0:
			return k
	return -1


# ----------------------------------------------------------------------------------------- drawing
func _draw() -> void:
	var sz := size
	var e := _e()
	var calm := 1.0 - smoothstep(0.0, 0.35, e)   # what fades as you fly in: names, dots, routes, header, footer
	draw_rect(Rect2(Vector2.ZERO, sz), Color(0.03, 0.045, 0.09))
	_draw_stars(sz)
	_draw_planet(e)
	_draw_grid(calm)
	_draw_places(calm)
	_draw_arcs(calm)
	_draw_pins(calm)
	_draw_legend(calm)
	if _focus >= 0 and e > 0.0:
		_draw_focus(e)
	_draw_header(sz, calm)
	_draw_footer(sz, calm)
	if _mode == "peek" and _focus >= 0 and _t >= 1.0:
		_draw_peek(sz)
	_draw_hover_card(sz)
	if _note_time > 0.0 and _note != "":
		var a := clampf(_note_time / 0.5, 0.0, 1.0)
		_text_centred(_note, Vector2(sz.x * 0.5, HEADER_H + 34.0), 19, Color(GOLD.r, GOLD.g, GOLD.b, a), a)


func _draw_stars(sz: Vector2) -> void:
	for k in _stars.size():
		var st := _stars[k]
		var tw := 0.55 + 0.45 * sin(_clock * (0.7 + st.z) + float(k))
		draw_circle(Vector2(st.x * sz.x, st.y * sz.y), st.z * 0.6, Color(0.8, 0.88, 1.0, 0.16 + 0.3 * tw))


func _draw_planet(e: float) -> void:
	var a := _uv_to_screen(Vector2.ZERO)
	var r := Rect2(a, _uv_to_screen(Vector2.ONE) - a)
	var dim := 1.0 - 0.55 * smoothstep(0.45, 1.0, e)
	draw_rect(r.grow(9.0), Color(TEAL.r, TEAL.g, TEAL.b, 0.08 * dim))
	draw_rect(r.grow(3.0), INK)
	if _tex:
		draw_texture_rect(_tex, r, false, Color(dim, dim, dim, 1.0))
	else:
		draw_rect(r, Color(0.09, 0.16, 0.36))
		_text_centred("charting the planet...", r.get_center(), 18, Color(1, 1, 1, 0.85))
	draw_rect(r, Color(TEAL.r, TEAL.g, TEAL.b, 0.55 * dim), false, 1.5)


func _draw_grid(calm: float) -> void:
	if calm <= 0.01:
		return
	for k in 11:   # meridians every 30 degrees
		var u := float(k + 1) / 12.0
		draw_line(_uv_to_screen(Vector2(u, 0.0)), _uv_to_screen(Vector2(u, 1.0)), Color(1, 1, 1, 0.07 * calm), 1.0)
	for k in 5:    # parallels every 30 degrees, the equator brighter
		var v := float(k + 1) / 6.0
		draw_line(_uv_to_screen(Vector2(0.0, v)), _uv_to_screen(Vector2(1.0, v)), Color(1, 1, 1, (0.2 if k == 2 else 0.07) * calm), 1.0)


func _draw_places(calm: float) -> void:
	if calm <= 0.01:
		return
	var sc := _colour("settlement", TEAL)
	var wc := _colour("natural_wonder", Color(1.0, 0.72, 0.3))
	for i in places.size():
		var p: Dictionary = places[i]
		var s := _uv_to_screen(p["uv"] as Vector2)
		var hot := i == _hover_place
		var col := wc if str(p["kind"]) == "natural_wonder" else sc
		draw_circle(s, 5.5 if hot else 3.9, Color(INK.r, INK.g, INK.b, 0.85 * calm))
		draw_circle(s, 4.0 if hot else 2.6, Color(col.r, col.g, col.b, (1.0 if hot else 0.8) * calm))


func _draw_arcs(calm: float) -> void:
	if calm <= 0.01 or _arcs.is_empty():
		return
	var cfg: Dictionary = data.get("arcs", {})
	var base := Color.from_string(str(cfg.get("colour", "")), TEAL)
	var show_km := bool(cfg.get("show_distance", true))
	for arc: Dictionary in _arcs:
		var to := int(arc["to"])
		var hot := to == _hover
		var col := GOLD if hot else base
		for part: PackedVector2Array in arc["parts"]:
			var pts := PackedVector2Array()
			for q: Vector2 in part:
				pts.append(_uv_to_screen(q))
			draw_polyline(pts, Color(col.r, col.g, col.b, 0.16 * calm), 7.0 if hot else 5.0, true)
			draw_polyline(pts, Color(col.r, col.g, col.b, 0.92 * calm), 2.4 if hot else 1.7, true)
		# a spark running along the route, from you to there
		var all: PackedVector2Array = arc["all"]
		var f := fmod(_clock * 0.2 + float(to) * 0.31, 1.0) * float(all.size() - 1)
		var k := mini(int(f), all.size() - 2)
		if absf(all[k].x - all[k + 1].x) < 0.5:
			var sp := _uv_to_screen(all[k].lerp(all[k + 1], f - float(k)))
			draw_circle(sp, 5.0, Color(col.r, col.g, col.b, 0.35 * calm))
			draw_circle(sp, 2.5, Color(1, 1, 1, 0.95 * calm))
		if show_km:
			var mid := _uv_to_screen(all[all.size() >> 1])
			_text(_km(float(arc["km"])), mid + Vector2(8.0, -7.0), 13 if hot else 12, Color(col.r, col.g, col.b, calm) if hot else Color(PALE.r, PALE.g, PALE.b, 0.95 * calm), calm)


func _draw_pins(calm: float) -> void:
	var order: Array[int] = []   # the others first, yours on top
	for i in pins.size():
		if not bool(pins[i]["here"]):
			order.append(i)
	if here_pin() >= 0:
		order.append(here_pin())
	for i: int in order:
		_draw_pin(i, calm)


func _draw_pin(i: int, calm: float) -> void:
	var p: Dictionary = pins[i]
	var s := _uv_to_screen(p["uv"] as Vector2)
	var hot := i == _hover
	var mine := bool(p["here"])
	var col: Color = p["colour"]
	var r := _pin_r * (1.22 if hot else 1.0)
	var vis := maxf(calm, 0.35)   # pins stay while flying
	if mine:   # two rings pulse out of your pin, round and round
		for k in 2:
			var ph := fmod(_clock / _pulse_seconds + float(k) * 0.5, 1.0)
			draw_arc(s, r * (0.7 + ph * 2.9), 0.0, TAU, 40, Color(col.r, col.g, col.b, (1.0 - ph) * 0.9 * vis), 2.5, true)
	var head := s + Vector2(0.0, -r * 1.9)
	draw_set_transform(s, 0.0, Vector2(1.0, 0.38))   # ground shadow
	draw_circle(Vector2.ZERO, r * 0.8, Color(0, 0, 0, 0.45 * vis))
	draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
	var ink := Color(INK.r, INK.g, INK.b, vis)
	var fill := Color(col.r, col.g, col.b, vis)
	draw_colored_polygon(PackedVector2Array([s + Vector2(0.0, 2.5), head + Vector2(-r - 2.3, 0.0), head + Vector2(r + 2.3, 0.0)]), ink)
	draw_circle(head, r + 2.5, ink)
	draw_colored_polygon(PackedVector2Array([s + Vector2(0.0, -1.6), head + Vector2(-r * 0.86, r * 0.12), head + Vector2(r * 0.86, r * 0.12)]), fill)
	draw_circle(head, r, fill)
	draw_circle(head, r * 0.4, ink if mine else Color(1, 1, 1, 0.95 * vis))
	if calm <= 0.02:
		return
	var nm := str(p["name"])
	var sub := "YOU ARE HERE" if mine else str(p["sub"])
	var fs := 17 if hot or mine else 15
	var wide := maxf(_font.get_string_size(nm, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x, _font.get_string_size(sub, HORIZONTAL_ALIGNMENT_LEFT, -1, 12).x)
	var at := head + Vector2(r + 8.0, 4.0)
	match str(p["label"]):
		"left":
			at = head + Vector2(-r - 8.0 - wide, 4.0)
		"below":
			at = s + Vector2(-wide * 0.5, 22.0)
		"above":
			at = head + Vector2(-wide * 0.5, -r - 24.0)
	_text(nm, at, fs, Color(GOLD.r, GOLD.g, GOLD.b, calm) if hot or mine else Color(1, 1, 1, calm), calm)
	_text(sub, at + Vector2(0.0, 16.0), 12, Color(GOLD.r, GOLD.g, GOLD.b, calm) if mine else Color(PALE.r, PALE.g, PALE.b, 0.92 * calm), calm)


func _draw_legend(calm: float) -> void:
	if calm <= 0.01:
		return
	var r := _map_rect()
	var o := r.position + Vector2(10.0, r.size.y - 112.0)
	var box := Rect2(o, Vector2(196.0, 102.0))
	draw_rect(box, Color(0.05, 0.06, 0.1, 0.78 * calm))
	draw_rect(box, Color(TEAL.r, TEAL.g, TEAL.b, 0.5 * calm), false, 1.0)
	var rows := [[_colour("here", GOLD), "you are here"], [_colour("home", VIOLET), "home (the hub)"],
		[_colour("region", TEAL), "a region: click to travel"]]
	var y := o.y + 20.0
	for row: Array in rows:
		var c: Color = row[0]
		draw_circle(Vector2(o.x + 16.0, y - 4.0), 6.5, Color(INK.r, INK.g, INK.b, calm))
		draw_circle(Vector2(o.x + 16.0, y - 4.0), 5.0, Color(c.r, c.g, c.b, calm))
		_text(str(row[1]), Vector2(o.x + 30.0, y), 12, Color(1, 1, 1, calm), calm)
		y += 19.0
	var wc := _colour("natural_wonder", Color(1.0, 0.72, 0.3))
	draw_circle(Vector2(o.x + 12.0, y - 4.0), 2.6, Color(TEAL.r, TEAL.g, TEAL.b, calm))
	draw_circle(Vector2(o.x + 20.0, y - 4.0), 2.6, Color(wc.r, wc.g, wc.b, calm))
	_text("towns and wonders", Vector2(o.x + 30.0, y), 12, Color(1, 1, 1, calm), calm)
	y += 19.0
	draw_line(Vector2(o.x + 8.0, y - 4.0), Vector2(o.x + 24.0, y - 4.0), Color(TEAL.r, TEAL.g, TEAL.b, calm), 2.0)
	_text("route from you, distance", Vector2(o.x + 30.0, y), 12, Color(1, 1, 1, calm), calm)


func _draw_focus(e: float) -> void:
	var r := _focus_rect()
	var tex := _pin_texture(_focus)
	var a := smoothstep(0.12, 0.7, e)
	draw_rect(r.grow(4.0), Color(INK.r, INK.g, INK.b, a))
	if tex:
		draw_texture_rect(tex, r, false, Color(1, 1, 1, a))
	else:
		draw_rect(r, Color(0.06, 0.1, 0.12, a))
		if e > 0.6:
			_text_centred("charting %s..." % str(pins[_focus]["name"]), r.get_center(), 18, Color(1, 1, 1, a), a)
	draw_rect(r, Color(TEAL.r, TEAL.g, TEAL.b, 0.7 * a), false, 2.0)


## A closer look at another region: its map picture with its main places and names, and where it is from you.
func _draw_peek(sz: Vector2) -> void:
	var id := str(pins[_focus]["id"])
	var d: Dictionary = (_peeks.get(id, {}) as Dictionary).get("data", {})
	var r := _focus_rect()
	var o: Array = d.get("map_origin_godot", [-2048.0, -2048.0])
	var span := maxf(1.0, float(d.get("meters_per_pixel", 2.0)) * float(d.get("map_px", 2048)))
	for l: Dictionary in d.get("labels", []):   # the big region name is in the heading, so only the areas and waters
		if int(l.get("tier", 0)) > 0 or not ["area", "water"].has(str(l.get("kind", ""))):
			continue
		var s := r.position + Vector2((float(l["x"]) - float(o[0])) / span, (float(l["z"]) - float(o[1])) / span) * r.size
		_text_centred(str(l["text"]), s, 15, Color(1.0, 0.95, 0.82, 0.92))
	# its main places, the ones too close to tell apart drawn as one (like the region map does)
	var groups: Array[Array] = []
	var sums: Array[Vector2] = []
	for p: Dictionary in d.get("places", []):
		if int(p.get("tier", 0)) > 0:
			continue
		var s := r.position + Vector2((float(p["x"]) - float(o[0])) / span, (float(p["z"]) - float(o[1])) / span) * r.size
		var joined := false
		for g in groups.size():
			if (sums[g] / float(groups[g].size())).distance_to(s) < 26.0:
				groups[g].append(p)
				sums[g] += s
				joined = true
				break
		if not joined:
			groups.append([p])
			sums.append(s)
	for g in groups.size():
		var s := sums[g] / float(groups[g].size())
		var first: Dictionary = groups[g][0]
		if groups[g].size() == 1:
			var col: Color = TYPE_COLOUR.get(str(first.get("type", "")), TEAL)
			draw_circle(s, 9.5, INK)
			draw_circle(s, 7.0, col)
			draw_circle(s, 2.6, INK)
			_text(str(first.get("name", "")), s + Vector2(14.0, 5.0), 14, Color.WHITE)
		else:
			draw_circle(s, 13.0, INK)
			draw_circle(s, 10.5, TEAL)
			_text_centred(str(groups[g].size()), s, 12, INK)
			_text("%s + %d more" % [str(first.get("name", "")), groups[g].size() - 1], s + Vector2(17.0, 5.0), 14, Color.WHITE)
	var panel := Rect2(Vector2(sz.x * 0.5 - 310.0, 12.0), Vector2(620.0, 82.0))
	draw_rect(panel, Color(0.05, 0.07, 0.13, 0.92))
	draw_rect(panel, Color(TEAL.r, TEAL.g, TEAL.b, 0.75), false, 1.5)
	_text_centred(str(pins[_focus]["name"]).to_upper(), Vector2(sz.x * 0.5, 40.0), 26, GOLD)
	_text_centred(str(pins[_focus]["alien_name"]), Vector2(sz.x * 0.5, 62.0), 14, PALE)
	var hp := here_pin()
	var far := "%s from %s" % [_km(arc_km(id)), str(pins[hp]["name"])] if hp >= 0 else _lat_lon_text(float(pins[_focus]["lat"]), float(pins[_focus]["lon"]))
	_text_centred("%s  ·  a look from afar: travel there to walk it  ·  wheel out: the planet" % far, Vector2(sz.x * 0.5, 83.0), 12, TEAL)


func _draw_header(sz: Vector2, calm: float) -> void:
	if calm <= 0.01:
		return
	_text(str(planet.get("name", "PLANET")), Vector2(22.0, 40.0), 30, Color(TEAL.r, TEAL.g, TEAL.b, calm), calm)
	var others := pins.size() - (1 if here_pin() >= 0 else 0)
	_text("%s  ·  %d region%s to travel to" % [str(planet.get("subtitle", "")), others, "" if others == 1 else "s"],
		Vector2(22.0, 62.0), 14, Color(PALE.r, PALE.g, PALE.b, calm), calm)
	var hp := here_pin()
	if hp >= 0:
		_text_right("YOU ARE HERE:  %s" % str(pins[hp]["name"]), Vector2(sz.x - 22.0, 40.0), 16, Color(GOLD.r, GOLD.g, GOLD.b, calm), calm)
		_text_right(_lat_lon_text(float(pins[hp]["lat"]), float(pins[hp]["lon"])), Vector2(sz.x - 22.0, 60.0), 12, Color(PALE.r, PALE.g, PALE.b, calm), calm)


func _draw_footer(sz: Vector2, calm: float) -> void:
	if calm <= 0.01:
		return
	var y0 := sz.y - FOOTER_H
	_text("WORLDS", Vector2(20.0, y0 + 32.0), 13, Color(GOLD.r, GOLD.g, GOLD.b, calm), calm)
	for k in worlds.size():
		var w := worlds[k]
		var c := _world_pos(k)
		var col := Color.from_string(str(w.get("colour", "")), TEAL)
		var open := bool(w.get("enabled", false))
		var cur := str(w.get("id", "")) == planet_id
		var a := calm * (1.0 if open else 0.6)
		if bool(w.get("rings", false)):   # a ring behind ...
			draw_set_transform(c, -0.35, Vector2(1.0, 0.3))
			draw_arc(Vector2.ZERO, 27.0, PI, TAU, 24, Color(col.r, col.g, col.b, 0.8 * a), 3.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		draw_circle(c, 17.0 if k == _hover_world else 15.5, Color(INK.r, INK.g, INK.b, calm))
		draw_circle(c, 13.5, Color(col.r * 0.5, col.g * 0.5, col.b * 0.5, a))
		draw_circle(c + Vector2(-3.5, -3.5), 9.0, Color(col.r, col.g, col.b, a))
		if bool(w.get("rings", false)):   # ... and in front
			draw_set_transform(c, -0.35, Vector2(1.0, 0.3))
			draw_arc(Vector2.ZERO, 27.0, 0.0, PI, 24, Color(col.r, col.g, col.b, a), 3.0, true)
			draw_set_transform(Vector2.ZERO, 0.0, Vector2.ONE)
		if cur:
			draw_arc(c, 21.0, 0.0, TAU, 40, Color(GOLD.r, GOLD.g, GOLD.b, calm), 2.0, true)
		_text_centred(str(w.get("name", "")), c + Vector2(0.0, 38.0), 12, Color(1, 1, 1, a), calm)
		_text_centred("you are here" if cur else ("open" if open else "not yet open"), c + Vector2(0.0, 52.0), 11,
			Color(GOLD.r, GOLD.g, GOLD.b, calm) if cur else Color(PALE.r, PALE.g, PALE.b, 0.85 * a), calm)
	_text("click a pin: travel there  ·  wheel in on a pin: a closer look  ·  wheel in on yours, or P: back to the map",
		Vector2(20.0, sz.y - 12.0), 12, Color(0.75, 0.8, 0.9, calm), calm)
	if _tex:
		_text_right(str(planet.get("name", "")), Vector2(sz.x - 150.0, sz.y - 84.0), 15, Color(TEAL.r, TEAL.g, TEAL.b, calm), calm)
		_text_right("turning", Vector2(sz.x - 150.0, sz.y - 66.0), 12, Color(PALE.r, PALE.g, PALE.b, calm), calm)


func _draw_hover_card(sz: Vector2) -> void:
	if _mode != "planet" or _focus >= 0:
		return
	var lines: Array[Array] = []   # [text, font size, colour]
	var at := Vector2.ZERO
	if _hover >= 0:
		var p := pins[_hover]
		at = _uv_to_screen(p["uv"] as Vector2) + Vector2(0.0, -_pin_r * 1.9)
		lines.append([str(p["name"]), 19, GOLD if bool(p["here"]) else Color.WHITE])
		lines.append([str(p["alien_name"]), 13, PALE])
		lines.append([_lat_lon_text(float(p["lat"]), float(p["lon"])), 12, PALE])
		if bool(p["here"]):
			lines.append(["You are here  ·  wheel in, or click: back to the map", 12, GOLD])
		else:
			var hp := here_pin()
			if hp >= 0:
				lines.append(["%s from %s  ·  click to travel there" % [_km(arc_km(str(p["id"]))), str(pins[hp]["name"])], 12, TEAL])
			else:
				lines.append(["click to travel there", 12, TEAL])
			lines.append(["wheel in on it for a closer look at its map", 12, PALE])
	elif _hover_place >= 0:
		var p := places[_hover_place]
		at = _uv_to_screen(p["uv"] as Vector2)
		lines.append([str(p["name"]), 17, Color.WHITE])
		lines.append(["Natural wonder" if str(p["kind"]) == "natural_wonder" else "Settlement", 12, _colour(str(p["kind"]), TEAL)])
		for ln: String in _wrap(str(p["text"]), 54):
			lines.append([ln, 12, PALE])
		lines.append(["not a region you can walk yet", 11, Color(0.6, 0.66, 0.78)])
	elif _hover_world >= 0:
		var w := worlds[_hover_world]
		at = _world_pos(_hover_world)
		lines.append([str(w.get("name", "")), 17, Color.WHITE])
		lines.append([str(w.get("subtitle", "")), 12, PALE])
		if str(w.get("id", "")) == planet_id:
			lines.append(["the world you are on", 12, GOLD])
		elif not bool(w.get("enabled", false)):
			lines.append([str(w.get("note", "Not open yet.")), 12, Color(0.75, 0.8, 0.9)])
	if lines.is_empty():
		return
	var wide := 0.0
	var tall := 12.0
	for ln: Array in lines:
		wide = maxf(wide, _font.get_string_size(str(ln[0]), HORIZONTAL_ALIGNMENT_LEFT, -1, int(ln[1])).x)
		tall += float(int(ln[1]) + 6)
	wide += 28.0
	var pos := at + Vector2(24.0, -tall * 0.5)
	if pos.x + wide > sz.x - 8.0:
		pos.x = at.x - 24.0 - wide
	pos.x = clampf(pos.x, 8.0, maxf(8.0, sz.x - wide - 8.0))
	pos.y = clampf(pos.y, 8.0, maxf(8.0, sz.y - tall - 8.0))
	var box := Rect2(pos, Vector2(wide, tall))
	draw_rect(box, Color(0.05, 0.07, 0.13, 0.95))
	draw_rect(box, Color(TEAL.r, TEAL.g, TEAL.b, 0.85), false, 1.5)
	var y := pos.y + 6.0
	for ln: Array in lines:
		y += float(int(ln[1]) + 2)
		_text(str(ln[0]), Vector2(pos.x + 14.0, y), int(ln[1]), ln[2] as Color)
		y += 4.0


static func _wrap(t: String, chars: int) -> PackedStringArray:
	var out := PackedStringArray()
	var cur := ""
	for word: String in t.split(" ", false):
		if cur != "" and cur.length() + 1 + word.length() > chars:
			out.append(cur)
			cur = word
		else:
			cur = word if cur == "" else cur + " " + word
	if cur != "":
		out.append(cur)
	return out


static func _km(v: float) -> String:
	var s := str(roundi(v))
	var out := ""
	var n := 0
	for k in range(s.length() - 1, -1, -1):
		out = s[k] + out
		n += 1
		if n % 3 == 0 and k > 0:
			out = "," + out
	return out + " km"


static func _lat_lon_text(lat: float, lon: float) -> String:
	return "%.2f° %s, %.2f° %s" % [absf(lat), "N" if lat >= 0.0 else "S", absf(lon), "E" if lon >= 0.0 else "W"]


func _text(t: String, at: Vector2, fs: int, c: Color, alpha: float = 1.0) -> void:
	draw_string_outline(_font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, 4, Color(0.02, 0.03, 0.06, 0.95 * alpha))
	draw_string(_font, at, t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs, c)


func _text_centred(t: String, at: Vector2, fs: int, c: Color, alpha: float = 1.0) -> void:
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_text(t, at + Vector2(-w * 0.5, float(fs) * 0.35), fs, c, alpha)


func _text_right(t: String, at: Vector2, fs: int, c: Color, alpha: float = 1.0) -> void:
	var w := _font.get_string_size(t, HORIZONTAL_ALIGNMENT_LEFT, -1, fs).x
	_text(t, at - Vector2(w, 0.0), fs, c, alpha)
