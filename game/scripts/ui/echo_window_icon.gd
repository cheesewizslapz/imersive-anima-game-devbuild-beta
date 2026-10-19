extends Node
## Echo as the game window's taskbar icon, animated (build lead, Oct 15, 2026; Tyler: "change the desktop icon to
## echo and have it animated"). Windows can't animate a desktop shortcut's icon, so the shortcut has a still Echo
## (C:\LocalStudio\Immersive Anima.ico) and, while the game runs, this cycles her 24-frame loop (shards orbiting, a
## bob, one blink) on the window icon. Frames: res://assets/ui/echo_icon/echo_win_00..23.png (rendered in Blender
## from the real echo_orb model). Costs one small icon update 8 times a second; does nothing headless.

const DIR := "res://assets/ui/echo_icon/echo_win_%02d.png"
const FRAMES := 24
const FPS := 8.0

var _imgs: Array[Image] = []
var _t := 0.0
var _i := -1


func _ready() -> void:
	if DisplayServer.get_name() == "headless":
		set_process(false)
		return
	for k in FRAMES:
		var p := DIR % k
		var img: Image = null
		if ResourceLoader.exists(p):
			var tex := load(p) as Texture2D
			img = tex.get_image() if tex else null
		elif FileAccess.file_exists(p):
			img = Image.load_from_file(ProjectSettings.globalize_path(p))
		if img and not img.is_empty():
			_imgs.append(img)
	if _imgs.is_empty():
		set_process(false)


func _process(delta: float) -> void:
	_t += delta
	var i := int(_t * FPS) % _imgs.size()
	if i != _i:
		_i = i
		DisplayServer.set_icon(_imgs[i])
