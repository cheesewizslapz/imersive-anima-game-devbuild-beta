extends Node
## Game Photos (charscreen, Oct 12, 2026; Tyler asked for it directly). Autoload "GamePhotos", part of the "creator
## tools" setting (on by default).
##   F12 (action "photo")             a PNG of the game view
##   Shift+F12 ("photo_clean")        the same with the HUD hidden for that frame
##   F10 ("record_clip")              start / stop recording through Windows Game Bar (Win+Alt+R, pressed by the
##                                    PowerShell text file tools/capture/gamebar_toggle.ps1; nothing is installed).
##                                    While recording the HUD shows a red REC dot and a timer; when it stops, the
##                                    newest .mp4 in Videos\Captures is copied into the library once it stops growing.
##                                    Off Windows, or if the script can't run, a toast says so and nothing breaks.
## The library: the photos_folder setting (settings.cfg [creator] section), else C:\LocalStudio\GamePhotos\ when that path exists, else
## user://GamePhotos/ (photos\ and videos\ inside, a README.txt written once). Every photo or clip gets a .json beside
## it: time, version, region and nearest place, the character's name and body, position, time of day and tags.

signal photo_saved(path: String)
signal clip_saved(path: String)

const STUDIO_DIR := "C:/LocalStudio/GamePhotos/"
const PS1 := "res://tools/capture/gamebar_toggle.ps1"
const CLIP_STABLE_CHECKS := 3          ## the clip's size must stay the same this many polls in a row
const CLIP_POLL_S := 1.0
const CLIP_GIVE_UP_S := 120.0
const TOAST_S := 2.5
const README := """Immersive Anima - Game Photos
F12 takes a photo of the game, Shift+F12 a clean one without the HUD, F10 starts and stops a recording through Windows
Game Bar. photos\\ holds anima_photo_<time>.png, videos\\ holds anima_clip_<time>.mp4; each has a .json beside it
(time, game version, region and nearest place, character, position, time of day, tags).
The Studio Library can scan this folder: the tags (type:photo / type:clip, source:in-game, region:<id>) are in the .json.
"""

## The folder in use (tests point it at a scratch folder; "" = from the setting / the defaults).
var folder_override: String = ""
var recording: bool = false
var record_started_unix: float = 0.0
## Where Game Bar puts clips (tests point it at a fake folder).
var captures_dir: String = ""
var last_photo: String = ""
var last_clip: String = ""
var last_toast: String = ""

var _layer: CanvasLayer
var _rec: Label
var _toast: PanelContainer
var _toast_pic: TextureRect
var _toast_text: Label
var _toast_t: float = 0.0
var _clip_watch: Dictionary = {}       ## {"path", "size", "same", "left", "meta"} while a clip is being waited for


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	if captures_dir == "":
		var home := OS.get_environment("USERPROFILE")
		captures_dir = home.path_join("Videos").path_join("Captures") if home != "" else ""
	_make_overlay()


func enabled() -> bool:
	var reg := get_node_or_null(^"/root/SettingsRegistry")
	return reg == null or not bool(reg.call("has_setting", "creator_tools")) or bool(reg.call("get_value", "creator_tools"))


# --- the library ------------------------------------------------------------------------------------------------------

func library_dir() -> String:
	var d := folder_override
	if d == "":
		var reg := get_node_or_null(^"/root/SettingsRegistry")
		if reg:
			d = str((reg.call("get_section", "creator") as Dictionary).get("photos_folder", ""))
	if d == "":
		d = STUDIO_DIR if OS.get_name() == "Windows" and DirAccess.dir_exists_absolute("C:/LocalStudio") else "user://GamePhotos/"
	if not d.ends_with("/") and not d.ends_with("\\"):
		d += "/"
	return d


func _ensure_library() -> String:
	var d := library_dir()
	for sub: String in ["photos", "videos"]:
		DirAccess.make_dir_recursive_absolute(d.path_join(sub))
	var rd := d.path_join("README.txt")
	if not FileAccess.file_exists(rd):
		var f := FileAccess.open(rd, FileAccess.WRITE)
		if f:
			f.store_string(README)
			f.close()
	return d


static func stamp(unix: float) -> String:
	var bias := int(Time.get_time_zone_from_system().get("bias", 0)) * 60
	var t := Time.get_datetime_dict_from_unix_time(int(unix) + bias)
	return "%04d-%02d-%02d_%02d-%02d-%02d" % [t["year"], t["month"], t["day"], t["hour"], t["minute"], t["second"]]


## What every photo and clip carries in its .json.
func describe(kind: String, unix: float) -> Dictionary:
	var p := get_tree().get_first_node_in_group(&"player") as Node3D
	var wp := get_node_or_null(^"/root/Waypoints")
	var region := str(wp.call("current_region")) if wp else ""
	var pos := p.global_position if p else Vector3.ZERO
	var place := str(wp.call("nearest_place_name", region, pos)) if wp and p else ""
	var roster := get_node_or_null(^"/root/CharacterRoster")
	var c: Dictionary = roster.call("active") if roster else {}
	var ctl := p.get_node_or_null(^"avatar_controller") if p else null
	var night := 0.0
	if DisplayServer.get_name() != "headless":
		var v: Variant = RenderingServer.global_shader_parameter_get(&"night_amount")
		night = float(v) if v != null else 0.0
	var version := ""
	if FileAccess.file_exists("res://VERSION.txt"):
		version = FileAccess.get_file_as_string("res://VERSION.txt").strip_edges().split("\n")[0]
	return {"kind": kind, "time": Time.get_datetime_string_from_unix_time(int(unix), true), "unix": unix,
		"game": "Immersive Anima", "version": version, "region": region, "place": place,
		"character": str(c.get("name", "")), "body": str(ctl.get("current_id")) if ctl else str(c.get("body", "")),
		"position": [snappedf(pos.x, 0.01), snappedf(pos.y, 0.01), snappedf(pos.z, 0.01)],
		"time_of_day": "night" if night > 0.5 else "day", "night_amount": snappedf(night, 0.01),
		"tags": ["type:%s" % kind, "source:in-game", "region:%s" % region]}


# --- photos ------------------------------------------------------------------------------------------------------------

## Takes a photo of the game view (clean = HUD hidden for that frame). Returns the PNG path ("" when it failed).
func take_photo(clean: bool = false) -> String:
	if clean:
		_hud_visible(false)
	if DisplayServer.get_name() == "headless":
		await get_tree().process_frame   # no frames are drawn headless
	else:
		await RenderingServer.frame_post_draw
	var img: Image = null
	if DisplayServer.get_name() != "headless":
		var tex := get_viewport().get_texture()
		img = tex.get_image() if tex else null
	if clean:
		_hud_visible(true)
	if img == null or img.is_empty():
		_show_toast("Photo failed: no picture to save here", null)
		return ""
	return save_photo(img, clean)


## Saves `img` as a photo with its .json (also the headless path for tests). Returns the PNG path.
func save_photo(img: Image, clean: bool = false, source: String = "in-game") -> String:
	var d := _ensure_library()
	var now := Time.get_unix_time_from_system()
	var base := d.path_join("photos").path_join("anima_photo_" + stamp(now))
	var n := 2
	var path := base + ".png"
	while FileAccess.file_exists(path):
		path = "%s_%d.png" % [base, n]
		n += 1
	if img.save_png(path) != OK:
		_show_toast("Photo failed: can't write to %s" % d, null)
		return ""
	var meta := describe("photo", now)
	meta["hud_hidden"] = clean
	(meta["tags"] as Array)[1] = "source:" + source
	meta["size"] = [img.get_width(), img.get_height()]
	_write_json(path.get_basename() + ".json", meta)
	last_photo = path
	var thumb := img.duplicate() as Image
	thumb.resize(160, maxi(1, int(160.0 * img.get_height() / maxf(img.get_width(), 1.0))), Image.INTERPOLATE_BILINEAR)
	_show_toast("Photo saved", ImageTexture.create_from_image(thumb))
	photo_saved.emit(path)
	return path


func _write_json(path: String, data: Dictionary) -> void:
	var f := FileAccess.open(path, FileAccess.WRITE)
	if f:
		f.store_string(JSON.stringify(data, "\t"))
		f.close()


func _hud_visible(on: bool) -> void:
	var scene := get_tree().current_scene
	if scene == null:
		return
	for n: Node in scene.get_children():
		if n is CanvasLayer:
			(n as CanvasLayer).visible = on
	_layer.visible = on


# --- recording through Windows Game Bar ----------------------------------------------------------------------------------

## The command F10 runs: [program, args]. The script is written to user:// first so it also works from an export.
func record_command() -> Array:
	var text := FileAccess.get_file_as_string(PS1) if FileAccess.file_exists(PS1) else ""
	var dst := "user://capture/gamebar_toggle.ps1"
	if text != "":
		DirAccess.make_dir_recursive_absolute("user://capture")
		var f := FileAccess.open(dst, FileAccess.WRITE)
		if f:
			f.store_string(text)
			f.close()
	return ["powershell.exe", ["-NoProfile", "-NonInteractive", "-ExecutionPolicy", "Bypass", "-WindowStyle", "Hidden", "-File",
		ProjectSettings.globalize_path(dst)]]


## F10. Returns true when the Game Bar chord was sent.
func toggle_record() -> bool:
	if OS.get_name() != "Windows":
		_show_toast("Recording needs Windows Game Bar (Win+Alt+R)", null)
		return false
	var cmd := record_command()
	if OS.create_process(str(cmd[0]), cmd[1]) <= 0:
		_show_toast("Recording needs Windows Game Bar: the key script didn't run", null)
		return false
	recording = not recording
	if recording:
		record_started_unix = Time.get_unix_time_from_system()
	else:
		watch_for_clip(record_started_unix)
	_rec.visible = recording
	return true


## After a recording stops: waits for the newest .mp4 in captures_dir (newer than `since`) to stop growing, then copies it.
func watch_for_clip(since: float) -> void:
	_clip_watch = {"since": since, "path": "", "size": -1, "same": 0, "left": CLIP_GIVE_UP_S, "poll": 0.0,
		"meta": describe("clip", Time.get_unix_time_from_system())}


func _newest_clip(since: float) -> String:
	if captures_dir == "" or not DirAccess.dir_exists_absolute(captures_dir):
		return ""
	var best := ""
	var bt := since - 5.0
	for f: String in DirAccess.get_files_at(captures_dir):
		if not f.to_lower().ends_with(".mp4"):
			continue
		var p := captures_dir.path_join(f)
		var t := float(FileAccess.get_modified_time(p))
		if t >= bt:
			bt = t
			best = p
	return best


## One poll of the clip watcher (tests call it directly with a fake growing file). Returns the copied path when done.
func poll_clip() -> String:
	if _clip_watch.is_empty():
		return ""
	var w := _clip_watch
	var p := _newest_clip(float(w["since"]))
	if p == "":
		return ""
	var sz := FileAccess.get_size(p) if FileAccess.file_exists(p) else -1
	if p == str(w["path"]) and sz == int(w["size"]) and sz > 0:
		w["same"] = int(w["same"]) + 1
	else:
		w["path"] = p
		w["size"] = sz
		w["same"] = 0
	if int(w["same"]) < CLIP_STABLE_CHECKS:
		return ""
	var d := _ensure_library()
	var dst := d.path_join("videos").path_join("anima_clip_%s.mp4" % stamp(Time.get_unix_time_from_system()))
	if DirAccess.copy_absolute(p, dst) != OK:
		_show_toast("Couldn't copy the clip into %s" % d, null)
		_clip_watch = {}
		return ""
	var meta: Dictionary = w["meta"]
	meta["source_file"] = p.get_file()
	meta["bytes"] = sz
	_write_json(dst.get_basename() + ".json", meta)
	_clip_watch = {}
	last_clip = dst
	_show_toast("Clip saved to the Game Photos library", null)
	clip_saved.emit(dst)
	return dst


func is_watching_clip() -> bool:
	return not _clip_watch.is_empty()


func _process(delta: float) -> void:
	if _toast_t > 0.0:
		_toast_t -= delta
		_toast.modulate.a = clampf(_toast_t / 0.4, 0.0, 1.0)
		if _toast_t <= 0.0:
			_toast.visible = false
	if recording:
		_rec.text = "●  REC  %s" % _clock(Time.get_unix_time_from_system() - record_started_unix)
	if not _clip_watch.is_empty():
		_clip_watch["poll"] = float(_clip_watch["poll"]) - delta
		_clip_watch["left"] = float(_clip_watch["left"]) - delta
		if float(_clip_watch["left"]) <= 0.0:
			_clip_watch = {}
			_show_toast("No new clip found in %s" % captures_dir, null)
		elif float(_clip_watch["poll"]) <= 0.0:
			_clip_watch["poll"] = CLIP_POLL_S
			poll_clip()


static func _clock(s: float) -> String:
	var i := int(s)
	return "%02d:%02d" % [floori(i / 60.0), i % 60]


func _unhandled_input(event: InputEvent) -> void:
	if not enabled() or (event is InputEventKey and (event as InputEventKey).echo):
		return
	if event.is_action_pressed("photo_clean"):
		take_photo(true)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("photo"):
		take_photo(false)
		get_viewport().set_input_as_handled()
	elif event.is_action_pressed("record_clip"):
		toggle_record()
		get_viewport().set_input_as_handled()


# --- the overlay: REC dot and the toast ----------------------------------------------------------------------------------

func _make_overlay() -> void:
	_layer = CanvasLayer.new()
	_layer.layer = 96
	_layer.process_mode = Node.PROCESS_MODE_ALWAYS
	add_child(_layer)
	_rec = Label.new()
	_rec.visible = false
	_rec.position = Vector2(24, 20)
	_rec.add_theme_color_override("font_color", Color(1.0, 0.25, 0.25))
	_rec.add_theme_color_override("font_outline_color", Color(0.05, 0.02, 0.02))
	_rec.add_theme_constant_override("outline_size", 6)
	_rec.add_theme_font_size_override("font_size", 22)
	_layer.add_child(_rec)
	_toast = PanelContainer.new()
	_toast.visible = false
	_toast.anchor_left = 1.0
	_toast.anchor_right = 1.0
	_toast.offset_left = -340
	_toast.offset_right = -24
	_toast.offset_top = 24
	var sb := StyleBoxFlat.new()
	sb.bg_color = Color(0.05, 0.05, 0.08, 0.85)
	sb.set_corner_radius_all(8)
	sb.set_content_margin_all(10)
	_toast.add_theme_stylebox_override("panel", sb)
	_layer.add_child(_toast)
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 10)
	_toast.add_child(row)
	_toast_pic = TextureRect.new()
	_toast_pic.custom_minimum_size = Vector2(96, 54)
	_toast_pic.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	_toast_pic.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_CENTERED
	row.add_child(_toast_pic)
	_toast_text = Label.new()
	_toast_text.autowrap_mode = TextServer.AUTOWRAP_WORD_SMART
	_toast_text.custom_minimum_size = Vector2(190, 0)
	_toast_text.add_theme_font_size_override("font_size", 16)
	row.add_child(_toast_text)


func _show_toast(text: String, pic: Texture2D) -> void:
	last_toast = text
	_toast_text.text = text
	_toast_pic.texture = pic
	_toast_pic.visible = pic != null
	_toast.visible = true
	_toast.modulate.a = 1.0
	_toast_t = TOAST_S
