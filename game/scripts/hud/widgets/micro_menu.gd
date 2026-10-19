extends PanelContainer
## The menu buttons (hud-build, Oct 14, 2026): a row of small gold-framed buttons that open the game's windows
## (character, bags, spellbook, skills, quests, map, menu). Each press is a request to UiActions; in the real game the
## bridge opens the windows that exist already (skill book, skills tab, character screen, pause menu); the others
## say in chat that they come in a later phase. Icons are existing project icons where one fits.

const ICONS := {
	"character": "res://assets/ui/icons/armour_b/winged_helm.png",
	"bags": "res://assets/ui/icons/items/pouch.png",
	"spellbook": "res://assets/ui/icons/items/scroll.png",
	"skills": "res://assets/ui/icons/skills/attack.png",
	"quests": "res://assets/ui/icons/items/key.png",
	"map": "res://assets/ui/icons/items/compass.png",
	"menu": "res://assets/ui/icons/items/lantern.png",
}
const LABELS := {"character": "Character", "bags": "Bags", "spellbook": "Spellbook", "skills": "Skills", "quests": "Quests", "map": "Map", "menu": "Game menu"}

var names: Array = []   ## window ids; "windows" (the default) = every menu window in data/hud/windows.json, in order
const WINDOWS_FILE := "res://data/hud/windows.json"
var _defs: Dictionary = {}


func setup(opts: Dictionary) -> void:
	var b: Variant = opts.get("buttons", "windows")
	if b is Array:
		names = b
	_load_defs(b is Array)


func _load_defs(keep_names: bool) -> void:
	var v: Variant = JSON.parse_string(FileAccess.get_file_as_string(WINDOWS_FILE)) if FileAccess.file_exists(WINDOWS_FILE) else null
	if not keep_names:
		names = []
	for d: Variant in ((v as Dictionary).get("windows", []) if v is Dictionary else []):
		var dd: Dictionary = d
		_defs[str(dd.get("id", ""))] = dd
		if not keep_names and bool(dd.get("menu", true)):
			names.append(str(dd.get("id", "")))


func _ready() -> void:
	theme_type_variation = "HudPanel"
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	if _defs.is_empty():
		_load_defs(not names.is_empty())
	var row := HBoxContainer.new()
	row.add_theme_constant_override("separation", 4)
	add_child(row)
	for n: Variant in names:
		var nm := str(n)
		var b := Button.new()
		b.name = nm
		b.theme_type_variation = "HudMicro"
		b.focus_mode = Control.FOCUS_NONE
		b.custom_minimum_size = Vector2(40, 40)
		var wd: Dictionary = _defs.get(nm, {})
		var key := str(wd.get("key", ""))
		b.tooltip_text = str(wd.get("title", LABELS.get(nm, nm.capitalize()))) + (" (%s)" % key if key != "" else "")
		var p := str(wd.get("icon", ICONS.get(nm, "")))
		if p != "" and ResourceLoader.exists(p):
			b.icon = load(p) as Texture2D
			b.expand_icon = true
			b.icon_alignment = HORIZONTAL_ALIGNMENT_CENTER
		else:
			b.text = nm.left(1).to_upper()
		b.pressed.connect(func() -> void: UiActions.request_open(nm))
		row.add_child(b)
