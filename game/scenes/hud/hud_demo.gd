extends Control
## The HUD demo (hud-build, Oct 14, 2026): the new HUD over a still picture of the game world, fed by fake state
## (data/hud/demo_state.json), so both layouts can be tried without loading the world. Open this scene and press
## F6 (Run Current Scene) in the editor. Keys: F7 switches Layout B / Layout A, F8 Edit Mode, 1-0 - = use the bar,
## G starts a fake fight (numbers, casts, loot), Esc stops a cast.
## The test (tests/hud/test_hud.gd) uses build() to take the screenshots.

const BACKDROP := "res://tests/village/flora_garage.png"
## The part of the picture without the old HUD in it (its bar, health line and corner text are cropped away).
const BACKDROP_REGION := Rect2(130, 60, 1546, 870)

var preset: String = "b"
var hud_layer: CanvasLayer
var _fight: Timer


static func backdrop() -> Control:
	var rect := TextureRect.new()
	rect.name = "Backdrop"
	rect.set_anchors_preset(Control.PRESET_FULL_RECT)
	rect.mouse_filter = Control.MOUSE_FILTER_IGNORE
	rect.expand_mode = TextureRect.EXPAND_IGNORE_SIZE
	rect.stretch_mode = TextureRect.STRETCH_KEEP_ASPECT_COVERED
	var tex: Texture2D = null
	if ResourceLoader.exists(BACKDROP):
		tex = load(BACKDROP) as Texture2D
	elif FileAccess.file_exists(BACKDROP):
		var img := Image.load_from_file(ProjectSettings.globalize_path(BACKDROP))
		if img:
			tex = ImageTexture.create_from_image(img)
	if tex:
		var at := AtlasTexture.new()
		at.atlas = tex
		at.region = BACKDROP_REGION
		rect.texture = at
	return rect


func _ready() -> void:
	set_anchors_preset(Control.PRESET_FULL_RECT)
	var args := OS.get_cmdline_user_args()
	for a: String in args:
		if a.begins_with("--hud-preset="):
			preset = a.trim_prefix("--hud-preset=")
	if HudService.preset in ["a", "b"]:
		preset = HudService.preset
	add_child(backdrop())
	UiState.load_demo()
	UiState.start_cast("player", "ember_bolt", 1.8, 0.9)
	HudService.set_preset(preset, false)
	hud_layer = HudService.make_hud(preset)
	add_child(hud_layer)
	_fight = Timer.new()
	_fight.wait_time = 1.4
	_fight.timeout.connect(_fight_step)
	add_child(_fight)


func _unhandled_input(event: InputEvent) -> void:
	if event is InputEventKey and (event as InputEventKey).pressed and not (event as InputEventKey).echo:
		var k := (event as InputEventKey).physical_keycode
		if k == KEY_F7:
			HudService.set_preset("a" if HudService.preset == "b" else "b", false)
			get_viewport().set_input_as_handled()
		elif k == KEY_G:
			if _fight.is_stopped():
				_fight.start()
				UiState.add_chat("system", "Fake fight started (G again to stop).")
			else:
				_fight.stop()
		elif k == KEY_ESCAPE:
			UiActions.request_stop_cast()


func _fight_step() -> void:
	var spells: Array[String] = ["quick_strike", "frost_lance", "cyclone_spin", "ember_bolt", "thorn_bind"]
	UiActions.request_cast(spells[randi() % spells.size()])
	if randf() < 0.3:
		UiState.push_combat(float(randi_range(8, 30)), "damage", "player")
		var me: Dictionary = UiState.unit("player")
		UiState.set_health("player", maxf(float(me.get("hp", 0.0)) - 25.0, 1.0), float(me.get("hp_max", 1.0)))
	var tu: Dictionary = UiState.unit("target")
	if not tu.is_empty() and float(tu.get("hp", 0.0)) <= 0.0:
		UiState.push_loot(["cosmic_chest", "moon_charm", "red_potion"][randi() % 3])
		UiState.set_health("target", float(tu.get("hp_max", 100.0)), float(tu.get("hp_max", 100.0)))
	var me2: Dictionary = UiState.unit("player")
	UiState.set_power("player", minf(float(me2.get("power", 0.0)) + 30.0, float(me2.get("power_max", 0.0))), float(me2.get("power_max", 0.0)))
